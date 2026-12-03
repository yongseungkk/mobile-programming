import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../cooked/cooked_dish.dart';
import '../cooked/cooked_dish_repository.dart';
import '../ingredients/ingredient.dart';
import '../meal_plan/saved_meal_plan.dart';
import '../ingredients/ingredient_repository.dart';
import '../my_page/my_page_data.dart';
import '../my_page/my_page_repository.dart';
import '../recommendation/data/recommendation_history.dart';
import 'synced_value.dart';
import 'user_data_remote.dart';

/// 기기 간 연동 저장소 (2026-12-01). 기존 기기 저장소(용승·경환·도원 것)를 사본으로 두고
/// 서버(Supabase)와 맞춘다. 화면·컨트롤러는 그대로 같은 인터페이스를 쓴다.

/// 용승 식재료.
class SyncedIngredientRepository implements IngredientRepository {
  SyncedIngredientRepository({
    required String userId,
    required IngredientRepository local,
    required UserDataRemote remote,
  }) : _synced = SyncedValue<IngredientSnapshot>(
         userId: userId,
         kind: UserDataKind.ingredients,
         remote: remote,
         readLocal: local.load,
         writeLocal: local.save,
         toRemote: (value, _) async => value.toJson(),
         fromRemote: (data) async => IngredientSnapshot.fromJson(data),
       );

  final SyncedValue<IngredientSnapshot> _synced;

  @override
  Future<IngredientSnapshot?> load() => _synced.load();

  @override
  Future<void> save(IngredientSnapshot snapshot) => _synced.save(snapshot);
}

/// 내가 만든 요리 기록 (일주일 식단 4단계, 2026-12-03). 기록마다 id가 있어 두 기기에서 따로 더해도 합쳐진다.
class SyncedCookedDishRepository implements CookedDishRepository {
  SyncedCookedDishRepository({
    required String userId,
    required CookedDishRepository local,
    required UserDataRemote remote,
  }) : _synced = SyncedValue<CookedDishBook>(
         userId: userId,
         kind: UserDataKind.cookedDishes,
         remote: remote,
         // 빈 기록은 "없음"으로 본다(빈 목록을 서버로 옮기지 않게).
         readLocal: () async {
           final book = await local.load();
           return book == null || book.items.isEmpty ? null : book;
         },
         writeLocal: local.save,
         toRemote: (book, _) async => book.toJson(),
         fromRemote: (data) async => CookedDishBook.fromJson(data),
       );

  final SyncedValue<CookedDishBook> _synced;

  @override
  Future<CookedDishBook?> load() => _synced.load();

  @override
  Future<void> save(CookedDishBook book) => _synced.save(book);
}

/// 이번 주 식단 (2026-12-03). 지금 식단과 최근 식단들을 기기와 서버에 둔다.
class SyncedMealPlanRepository implements MealPlanRepository {
  SyncedMealPlanRepository({
    required String userId,
    required MealPlanRepository local,
    required UserDataRemote remote,
  }) : _synced = SyncedValue<MealPlanBook>(
         userId: userId,
         kind: UserDataKind.mealPlans,
         remote: remote,
         readLocal: () async {
           final book = await local.load();
           return book == null || book.plans.isEmpty ? null : book;
         },
         writeLocal: local.save,
         toRemote: (book, _) async => book.toJson(),
         fromRemote: (data) async => MealPlanBook.fromJson(data),
       );

  final SyncedValue<MealPlanBook> _synced;

  @override
  Future<MealPlanBook?> load() => _synced.load();

  @override
  Future<void> save(MealPlanBook book) => _synced.save(book);
}

/// 도원 최근 추천 메뉴.
class SyncedRecommendationHistory implements RecommendationHistory {
  SyncedRecommendationHistory({
    required String userId,
    required RecommendationHistory local,
    required UserDataRemote remote,
  }) : _synced = SyncedValue<List<String>>(
         userId: userId,
         kind: UserDataKind.recentRecipes,
         remote: remote,
         // 빈 기록은 "없음"으로 본다(빈 목록을 서버로 옮기지 않게).
         readLocal: () async {
           final titles = await local.load();
           return titles.isEmpty ? null : titles;
         },
         writeLocal: local.save,
         toRemote: (titles, _) async => {'titles': titles},
         fromRemote: (data) async {
           final titles = data['titles'];
           if (titles is! List) throw const FormatException('titles');
           return mergeRecentTitles(const [], titles.whereType<String>());
         },
       );

  final SyncedValue<List<String>> _synced;

  @override
  Future<List<String>> load() async => await _synced.load() ?? const [];

  @override
  Future<void> save(List<String> titles) => _synced.save(titles);
}

/// 경환 마이페이지(설문·소개·프로필 사진).
/// 사진은 서버 JSON에 넣지 않고 사진 저장소에 따로 올린다(`<계정ID>/profile.png`).
class SyncedMyPageRepository implements MyPageRepository {
  SyncedMyPageRepository({
    required this.userId,
    required MyPageRepository local,
    required UserDataRemote remote,
  }) : _local = local,
       _remote = remote {
    _synced = SyncedValue<MyPageData>(
      userId: userId,
      kind: UserDataKind.myPage,
      remote: remote,
      readLocal: _readLocal,
      writeLocal: local.save,
      toRemote: _toRemote,
      fromRemote: _fromRemote,
    );
  }

  final String userId;
  final MyPageRepository _local;
  final UserDataRemote _remote;
  late final SyncedValue<MyPageData> _synced;

  /// 이번 저장 직전에 기기에 있던 사진(바뀌었는지 비교용).
  Uint8List? _previousPhoto;

  String get photoPath => '$userId/profile.png';

  static final String _defaultJson = jsonEncode(const MyPageData().toJson());

  /// 아무것도 저장한 적 없는 기본값이면 "없음"으로 본다.
  Future<MyPageData?> _readLocal() async {
    final data = await _local.load();
    return jsonEncode(data.toJson()) == _defaultJson ? null : data;
  }

  Future<Map<String, dynamic>> _toRemote(
    MyPageData value,
    bool fullSync,
  ) async {
    final json = jsonDecode(jsonEncode(value.toJson())) as Map<String, dynamic>;
    final profile = json['profile'] as Map<String, dynamic>;
    profile.remove('photoBase64');
    final photo = value.profile.photoBytes;
    if (photo != null) {
      if (fullSync || !listEquals(photo, _previousPhoto)) {
        await _remote.uploadPhoto(photo);
      }
      profile['photoPath'] = photoPath;
    } else if (fullSync || _previousPhoto != null) {
      // 사진을 지웠다. 서버 사진 지우기는 실패해도 데이터 저장은 진행한다.
      try {
        await _remote.deletePhoto();
      } catch (_) {}
    }
    return json;
  }

  Future<MyPageData> _fromRemote(Map<String, dynamic> data) async {
    final json = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
    final profile = json['profile'];
    if (profile is Map<String, dynamic>) {
      final hasPhoto = profile.remove('photoPath') is String;
      if (hasPhoto) {
        Uint8List? bytes;
        try {
          bytes = await _remote.downloadPhoto();
        } catch (_) {
          bytes = (await _local.load()).profile.photoBytes;
        }
        if (bytes != null) profile['photoBase64'] = base64Encode(bytes);
      }
    }
    return MyPageData.fromJson(json);
  }

  @override
  Future<MyPageData> load() async => await _synced.load() ?? const MyPageData();

  @override
  Future<void> save(MyPageData data) async {
    _previousPhoto = (await _local.load()).profile.photoBytes;
    await _synced.save(data);
  }
}
