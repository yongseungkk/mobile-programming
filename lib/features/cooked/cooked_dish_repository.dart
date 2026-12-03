import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'cooked_dish.dart';

/// 만든 요리 기록 저장소. 기기 저장(아래)을 서버 연동(SyncedCookedDishRepository)이 감싼다.
abstract interface class CookedDishRepository {
  Future<CookedDishBook?> load();
  Future<void> save(CookedDishBook book);
}

/// 기기 저장. 계정마다 따로(`cooked_dishes.v1.<계정ID>`).
class LocalCookedDishRepository implements CookedDishRepository {
  LocalCookedDishRepository(
    String userId, {
    SharedPreferencesAsync? preferences,
  }) : _preferences = preferences ?? SharedPreferencesAsync(),
       _key = 'cooked_dishes.v1.${Uri.encodeComponent(userId)}';

  final SharedPreferencesAsync _preferences;
  final String _key;

  @override
  Future<CookedDishBook?> load() async {
    final raw = await _preferences.getString(_key);
    if (raw == null) return null;
    try {
      return CookedDishBook.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null; // 깨진 기기 사본은 없는 것으로 본다(서버에서 다시 받는다, 2026-12-03 검토).
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> save(CookedDishBook book) =>
      _preferences.setString(_key, jsonEncode(book.toJson()));
}
