/// 이번 주 식단 저장 (2026-12-03). 앱을 다시 열어도 고른 식단·장보기 상태가 남게 한다.
/// 최근 [MealPlanBook.maxPlans]개를 남기고(지금 식단이 맨 앞), 조리법은 저장하지 않는다(열 때 다시 받음).
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'meal_plan_models.dart';

class SavedMealPlan {
  const SavedMealPlan({
    required this.createdAt,
    required this.days,
    required this.mains,
    required this.customMains,
    required this.dishes,
    required this.selected,
    required this.atHome,
    required this.bought,
    required this.customBought,
    required this.shopping,
  });

  factory SavedMealPlan.fromJson(Map<String, dynamic> json) {
    List<String> texts(Object? v) => v is List
        ? [
            for (final e in v)
              if (e is String) e,
          ]
        : const [];
    final days = json['days'];
    return SavedMealPlan(
      createdAt: DateTime.parse(json['createdAt'] as String),
      days: days is int ? days.clamp(1, 7) : 5,
      mains: texts(json['mains']),
      customMains: texts(json['customMains']),
      dishes: parsePlanDishes({'dishes': json['dishes'] ?? const []}),
      selected: texts(json['selected']),
      atHome: texts(json['atHome']),
      bought: texts(json['bought']),
      customBought: texts(json['customBought']),
      shopping: json['shopping'] == true,
    );
  }

  final DateTime createdAt;
  final int days;
  final List<String> mains, customMains;
  final List<PlanDish> dishes;

  /// 고른 요리 id.
  final List<String> selected;

  /// [집에 있어요]로 뺀 재료·산 것으로 체크한 재료(장보기 이름 키).
  final List<String> atHome, bought;
  final List<String> customBought;

  /// 장보기 목록 화면에 있었는지.
  final bool shopping;

  Map<String, dynamic> toJson() => {
    'createdAt': createdAt.toIso8601String(),
    'days': days,
    'mains': mains,
    'customMains': customMains,
    'dishes': [for (final d in dishes) planDishToJson(d)],
    'selected': selected,
    'atHome': atHome,
    'bought': bought,
    'customBought': customBought,
    'shopping': shopping,
  };
}

/// [parsePlanDishes]가 다시 읽을 수 있는 모양.
Map<String, dynamic> planDishToJson(PlanDish d) => {
  'id': d.id,
  'title': d.title,
  'main': d.main,
  'reason': d.reason,
  'minutes': d.minutes,
  'ingredients': [
    for (final i in d.ingredients)
      {'name': i.name, 'quantity': i.quantity, 'pantryId': i.pantryId},
  ],
};

/// 계정의 저장된 식단들. 맨 앞이 지금 식단.
class MealPlanBook {
  const MealPlanBook({required this.plans});

  factory MealPlanBook.fromJson(Map<String, dynamic> json) {
    final raw = json['plans'];
    if (raw is! List) throw const FormatException('plans');
    final plans = <SavedMealPlan>[];
    for (final e in raw) {
      try {
        if (e is Map)
          plans.add(SavedMealPlan.fromJson(Map<String, dynamic>.from(e)));
      } on FormatException {
        // 깨진 식단 하나만 건너뛴다.
      } on TypeError {
        // 깨진 식단 하나만 건너뛴다.
      }
    }
    return MealPlanBook(plans: List.unmodifiable(plans.take(maxPlans)));
  }

  /// 남길 식단 수 (설계 v2: 최근 8개).
  static const maxPlans = 8;

  final List<SavedMealPlan> plans;

  Map<String, dynamic> toJson() => {
    'version': 1,
    'plans': [for (final p in plans) p.toJson()],
  };
}

/// 식단 저장소. 기기 저장(아래)을 서버 연동(SyncedMealPlanRepository)이 감싼다.
abstract interface class MealPlanRepository {
  Future<MealPlanBook?> load();
  Future<void> save(MealPlanBook book);
}

/// 기기 저장. 계정마다 따로(`meal_plans.v1.<계정ID>`).
class LocalMealPlanRepository implements MealPlanRepository {
  LocalMealPlanRepository(String userId, {SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync(),
      _key = 'meal_plans.v1.${Uri.encodeComponent(userId)}';

  final SharedPreferencesAsync _preferences;
  final String _key;

  @override
  Future<MealPlanBook?> load() async {
    final raw = await _preferences.getString(_key);
    if (raw == null) return null;
    try {
      return MealPlanBook.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null; // 깨진 기기 사본은 없는 것으로 본다(서버에서 다시 받는다, 2026-12-03 검토).
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> save(MealPlanBook book) =>
      _preferences.setString(_key, jsonEncode(book.toJson()));
}
