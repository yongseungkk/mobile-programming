import 'package:cooking/features/sync/synced_value.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fake_user_data_remote.dart';

/// 기기 사본 흉내: 문자열 목록 하나.
class _Local {
  List<String>? value;
}

SyncedValue<List<String>> _synced(
  FakeUserDataRemote remote,
  _Local local, {
  String userId = 'user-a',
}) => SyncedValue<List<String>>(
  userId: userId,
  kind: 'recent_recipes',
  remote: remote,
  readLocal: () async => local.value,
  writeLocal: (v) async => local.value = v,
  toRemote: (v, _) async => {'titles': v},
  fromRemote: (m) async => List<String>.from(m['titles'] as List),
);

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('서버에 있으면 서버 내용을 쓰고 기기 사본도 바꾼다', () async {
    final remote = FakeUserDataRemote()
      ..rows['recent_recipes'] = {
        'titles': ['서버 메뉴'],
      };
    final local = _Local()..value = ['옛 기기 메뉴'];
    expect(await _synced(remote, local).load(), ['서버 메뉴']);
    expect(local.value, ['서버 메뉴']);
  });

  test('서버가 비어 있고 기기에 있으면 기기 내용을 서버로 옮긴다', () async {
    final remote = FakeUserDataRemote();
    final local = _Local()..value = ['기기 메뉴'];
    expect(await _synced(remote, local).load(), ['기기 메뉴']);
    expect(remote.rows['recent_recipes'], {
      'titles': ['기기 메뉴'],
    });
  });

  test('둘 다 없으면 null', () async {
    expect(await _synced(FakeUserDataRemote(), _Local()).load(), isNull);
  });

  test('서버에 못 닿으면 기기 사본을 쓴다', () async {
    final remote = FakeUserDataRemote()..failing = true;
    final local = _Local()..value = ['기기 메뉴'];
    expect(await _synced(remote, local).load(), ['기기 메뉴']);
  });

  test('오프라인 저장은 다음 불러오기 때 먼저 올라가고 서버 옛 값이 덮지 않는다', () async {
    final remote = FakeUserDataRemote()
      ..rows['recent_recipes'] = {
        'titles': ['서버 옛 메뉴'],
      };
    final local = _Local();
    final synced = _synced(remote, local);
    remote.failing = true;
    await synced.save(['오프라인에서 고친 메뉴']);
    expect(local.value, ['오프라인에서 고친 메뉴']);
    remote.failing = false;
    expect(await synced.load(), ['오프라인에서 고친 메뉴']);
    expect(remote.rows['recent_recipes'], {
      'titles': ['오프라인에서 고친 메뉴'],
    });
    // 대기 표시가 지워져서 다음에는 서버 내용을 다시 따른다.
    remote.rows['recent_recipes'] = {
      'titles': ['다른 기기 메뉴'],
    };
    expect(await synced.load(), ['다른 기기 메뉴']);
  });

  test('깨진 서버 내용이면 기기 사본을 쓴다', () async {
    final remote = FakeUserDataRemote()
      ..rows['recent_recipes'] = {'titles': 'not-a-list'};
    final local = _Local()..value = ['기기 메뉴'];
    expect(await _synced(remote, local).load(), ['기기 메뉴']);
  });

  test('대기 표시는 계정별이다', () async {
    final remote = FakeUserDataRemote()..failing = true;
    await _synced(remote, _Local(), userId: 'user-a').save(['A 메뉴']);
    remote
      ..failing = false
      ..rows['recent_recipes'] = {
        'titles': ['서버 메뉴'],
      };
    final localB = _Local()..value = ['B 기기 메뉴'];
    // B에게는 A의 대기 표시가 없으므로 서버 내용을 따른다.
    expect(await _synced(remote, localB, userId: 'user-b').load(), ['서버 메뉴']);
    expect(
      await SharedPreferencesAsync().getBool(
        'sync.pending.recent_recipes.user-a',
      ),
      isTrue,
    );
  });

  test('정상 저장은 서버에 바로 올라간다', () async {
    final remote = FakeUserDataRemote();
    final local = _Local();
    await _synced(remote, local).save(['새 메뉴']);
    expect(remote.rows['recent_recipes'], {
      'titles': ['새 메뉴'],
    });
    expect(local.value, ['새 메뉴']);
  });

  test('두 기기가 따로 고치면 저장할 때 서버 내용과 합친다', () async {
    final remote = FakeUserDataRemote()
      ..rows['recent_recipes'] = {
        'titles': ['김치찌개'],
      };
    final phone = _Local();
    final laptop = _Local();
    final phoneSync = _synced(remote, phone);
    final laptopSync = _synced(remote, laptop);
    expect(await phoneSync.load(), ['김치찌개']);
    expect(await laptopSync.load(), ['김치찌개']);

    // 노트북이 먼저 저장하고, 폰은 다시 불러오지 않은 채 저장한다.
    await laptopSync.save(['카레', '김치찌개']);
    await phoneSync.save(['라면', '김치찌개']);

    expect(remote.rows['recent_recipes'], {
      'titles': ['라면', '김치찌개', '카레'],
    });
    expect(phone.value, ['라면', '김치찌개', '카레']);

    // 폰이 이어서 또 저장해도 노트북의 '카레'를 되돌리지 않는다.
    await phoneSync.save(['볶음밥', '라면', '김치찌개']);
    expect(remote.rows['recent_recipes'], {
      'titles': ['볶음밥', '라면', '김치찌개', '카레'],
    });
  });

  test('저장 전 서버 확인이 실패해도 저장은 진행한다', () async {
    final remote = FakeUserDataRemote()
      ..rows['recent_recipes'] = {
        'titles': ['김치찌개'],
      };
    final local = _Local();
    final sync = _synced(remote, local);
    await sync.load();
    remote.failLoads = true;
    await sync.save(['라면']);
    expect(remote.rows['recent_recipes'], {
      'titles': ['라면'],
    });
  });
}
