import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';

/// 최근에 추천받은 메뉴 이름 기록. 같은 메뉴가 반복해서 나오지 않게
/// 다음 요청에 "피할 메뉴"로 함께 보낸다. (도원 추가, 2026-11-30)
abstract class RecommendationHistory {
  /// 기억해 두는 최대 개수 (최신 순).
  static const maxTitles = 15;

  Future<List<String>> load();
  Future<void> save(List<String> titles);
}

/// 메뉴 이름을 비교할 때 쓰는 형태 (띄어쓰기·대소문자 무시).
String recipeTitleKey(String title) =>
    title.toLowerCase().replaceAll(RegExp(r'\s+'), '');

/// 새로 받은 메뉴를 기록 맨 앞에 넣고, 겹치는 이름은 하나만 남기고, 최대 개수로 자른다.
List<String> mergeRecentTitles(List<String> recent, Iterable<String> added) {
  final result = <String>[];
  final seen = <String>{};
  for (final title in [...added, ...recent]) {
    final key = recipeTitleKey(title);
    if (key.isEmpty || !seen.add(key)) continue;
    result.add(title.trim());
    if (result.length == RecommendationHistory.maxTitles) break;
  }
  return result;
}

/// 최근에 추천한 메뉴를 결과에서 뺀다. 서버가 규칙을 어겨도 앱에서 한 번 더 거른다.
/// 다 빠지면 아무것도 못 보여 주니, 그때는 반복되더라도 원래 결과를 그대로 둔다.
List<Recipe> withoutRecentRecipes(List<Recipe> recipes, List<String> recent) {
  final avoid = recent.map(recipeTitleKey).toSet();
  final fresh = recipes
      .where((e) => !avoid.contains(recipeTitleKey(e.title)))
      .toList();
  return fresh.isEmpty ? recipes : fresh;
}

/// 앱을 끄면 사라지는 기록 (테스트·데모용 기본값).
class MemoryRecommendationHistory implements RecommendationHistory {
  List<String> _titles = const [];

  @override
  Future<List<String>> load() async => _titles;

  @override
  Future<void> save(List<String> titles) async => _titles = List.of(titles);
}

/// 기기에 계정별로 저장하는 기록.
class LocalRecommendationHistory implements RecommendationHistory {
  LocalRecommendationHistory(this.userId, {SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final String userId;
  final SharedPreferencesAsync _preferences;

  String get storageKey => 'jachwi_hanki.recent_recipes.$userId';

  @override
  Future<List<String>> load() async {
    final raw = await _preferences.getString(storageKey);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const [];
      return mergeRecentTitles(const [], list.whereType<String>());
    } on FormatException {
      return const [];
    }
  }

  @override
  Future<void> save(List<String> titles) =>
      _preferences.setString(storageKey, jsonEncode(titles));
}
