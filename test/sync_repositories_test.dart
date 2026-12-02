import 'dart:typed_data';

import 'package:cooking/features/ingredients/ingredient.dart';
import 'package:cooking/features/ingredients/ingredient_repository.dart';
import 'package:cooking/features/my_page/my_page.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:cooking/features/sync/synced_repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fake_user_data_remote.dart';

class _MemoryIngredients implements IngredientRepository {
  IngredientSnapshot? value;
  @override
  Future<IngredientSnapshot?> load() async => value;
  @override
  Future<void> save(IngredientSnapshot snapshot) async => value = snapshot;
}

class _MemoryMyPage implements MyPageRepository {
  MyPageData value = const MyPageData();
  @override
  Future<MyPageData> load() async => value;
  @override
  Future<void> save(MyPageData data) async => value = data;
}

IngredientSnapshot _snapshot(String name) => IngredientSnapshot(
  items: [Ingredient(id: 'i-$name', name: name, selected: true)],
  seenDefaults: const {},
);

final _png = Uint8List.fromList(List.generate(64, (i) => i));

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('식재료: 한 기기에서 저장하면 다른 기기에서 같은 목록', () async {
    final remote = FakeUserDataRemote();
    final phone = SyncedIngredientRepository(
      userId: 'u1',
      local: _MemoryIngredients(),
      remote: remote,
    );
    await phone.save(_snapshot('달걀'));
    final laptopLocal = _MemoryIngredients();
    final laptop = SyncedIngredientRepository(
      userId: 'u1',
      local: laptopLocal,
      remote: remote,
    );
    final loaded = await laptop.load();
    expect(loaded!.items.single.name, '달걀');
    expect(laptopLocal.value!.items.single.name, '달걀');
  });

  test('최근 메뉴: 왕복, 기기에 없으면 빈 목록', () async {
    final remote = FakeUserDataRemote();
    final a = SyncedRecommendationHistory(
      userId: 'u1',
      local: MemoryRecommendationHistory(),
      remote: remote,
    );
    expect(await a.load(), isEmpty);
    expect(remote.rows, isEmpty, reason: '빈 기록은 서버에 올리지 않는다');
    await a.save(['라면 달걀국', '김치볶음밥']);
    final b = SyncedRecommendationHistory(
      userId: 'u1',
      local: MemoryRecommendationHistory(),
      remote: remote,
    );
    expect(await b.load(), ['라면 달걀국', '김치볶음밥']);
  });

  test('마이페이지: 사진은 따로 올리고 서버 JSON에는 경로만', () async {
    final remote = FakeUserDataRemote();
    final phone = SyncedMyPageRepository(
      userId: 'u1',
      local: _MemoryMyPage(),
      remote: remote,
    );
    await phone.save(
      MyPageData(
        profile: UserProfile(nickname: '도원', bio: '안녕', photoBytes: _png),
        survey: FoodSurvey(allergens: const ['땅콩']),
      ),
    );
    final profile = remote.rows['my_page']!['profile'] as Map;
    expect(profile.containsKey('photoBase64'), isFalse);
    expect(profile['photoPath'], 'u1/profile.png');
    expect(remote.photo, _png);
    expect(remote.photoUploads, 1);

    // 사진이 그대로면 설문만 고칠 때 다시 올리지 않는다.
    final current = await phone.load();
    await phone.save(
      MyPageData(
        profile: current.profile,
        survey: FoodSurvey(allergens: const ['새우']),
      ),
    );
    expect(remote.photoUploads, 1);

    final laptop = SyncedMyPageRepository(
      userId: 'u1',
      local: _MemoryMyPage(),
      remote: remote,
    );
    final onLaptop = await laptop.load();
    expect(onLaptop.profile.nickname, '도원');
    expect(onLaptop.profile.photoBytes, _png);
    expect(onLaptop.survey!.allergens, ['새우']);
  });

  test('마이페이지: 사진을 지우면 다른 기기에서도 없음', () async {
    final remote = FakeUserDataRemote();
    final phone = SyncedMyPageRepository(
      userId: 'u1',
      local: _MemoryMyPage(),
      remote: remote,
    );
    await phone.save(MyPageData(profile: UserProfile(photoBytes: _png)));
    await phone.save(const MyPageData(profile: UserProfile(nickname: '도원')));
    expect(remote.photo, isNull);
    expect(
      (remote.rows['my_page']!['profile'] as Map).containsKey('photoPath'),
      isFalse,
    );
    final laptop = SyncedMyPageRepository(
      userId: 'u1',
      local: _MemoryMyPage(),
      remote: remote,
    );
    expect((await laptop.load()).profile.photoBytes, isNull);
  });

  test('마이페이지: 기본값뿐인 기기는 서버로 옮기지 않고, 사진 받기 실패면 기기 사진', () async {
    final remote = FakeUserDataRemote();
    final fresh = SyncedMyPageRepository(
      userId: 'u1',
      local: _MemoryMyPage(),
      remote: remote,
    );
    final loaded = await fresh.load();
    expect(loaded.profile.nickname, const UserProfile().nickname);
    expect(remote.rows, isEmpty);

    // 기존 기기 데이터(사진 포함)는 처음 열 때 서버로 옮긴다.
    final oldLocal = _MemoryMyPage()
      ..value = MyPageData(profile: UserProfile(photoBytes: _png));
    final old = SyncedMyPageRepository(
      userId: 'u1',
      local: oldLocal,
      remote: remote,
    );
    expect((await old.load()).profile.photoBytes, _png);
    expect(remote.photo, _png);
    expect(remote.rows['my_page'], isNotNull);
  });
}
