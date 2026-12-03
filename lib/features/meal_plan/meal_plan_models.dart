/// 일주일 식단의 요리 후보와 요청 내용 (2026-12-02, 설계 v2 4장 1단계).
library;

import '../recommendation/models/cooking_context.dart';

class PlanIngredient {
  const PlanIngredient({required this.name, required this.quantity, this.pantryId});

  final String name, quantity;

  /// 냉장고 재료 번호. null이면 사야 하는 재료(메인 재료 포함).
  final String? pantryId;

  bool get owned => pantryId != null;
}

class PlanDish {
  const PlanDish({
    required this.id,
    required this.title,
    required this.main,
    required this.reason,
    required this.minutes,
    required this.ingredients,
  });

  final String id, title, main, reason;
  final int minutes;
  final List<PlanIngredient> ingredients;

  /// 사야 하는 재료 (냉장고에 없는 것).
  List<PlanIngredient> get toBuy => [for (final i in ingredients) if (!i.owned) i];
}

String _text(Object? value) {
  if (value is! String || value.trim().isEmpty || value.length > 300) {
    throw const FormatException('invalid text');
  }
  return value.trim();
}

/// 서버 응답 `{"dishes": [...]}`을 읽는다. 형식이 틀린 요리는 건너뛰고(서버도 거르지만 한 번 더),
/// `dishes` 목록 자체가 없으면 FormatException.
List<PlanDish> parsePlanDishes(Map<String, dynamic> json) {
  final raw = json['dishes'];
  if (raw is! List) throw const FormatException('missing dishes');
  final dishes = <PlanDish>[];
  for (final item in raw) {
    try {
      if (item is! Map) throw const FormatException('invalid dish');
      final minutes = item['minutes'];
      final ingredients = item['ingredients'];
      if (minutes is! int || minutes < 1 || minutes > 120) throw const FormatException('minutes');
      if (ingredients is! List || ingredients.isEmpty) throw const FormatException('ingredients');
      dishes.add(PlanDish(
        id: _text(item['id']),
        title: _text(item['title']),
        main: _text(item['main']),
        reason: _text(item['reason']),
        minutes: minutes,
        ingredients: List.unmodifiable([
          for (final i in ingredients)
            if (i is Map)
              PlanIngredient(
                name: _text(i['name']),
                quantity: _text(i['quantity']),
                pantryId: i['pantryId'] is String ? i['pantryId'] as String : null,
              ),
        ]),
      ));
    } on FormatException {
      continue;
    } on TypeError {
      continue;
    }
  }
  return List.unmodifiable(dishes);
}

/// 이번 주 집밥 끼니 수 = 며칠 × 하루 집밥 끼니(설문, 고르지 않았으면 1끼).
int mealsPerWeek(CookingSurvey? survey, int days) {
  final perDay = survey == null || survey.homeMeals.isEmpty ? 1 : survey.homeMeals.length;
  return days * perDay;
}

/// 추천 서버에 보낼 식단 요청. 한 끼 추천 요청 형식에 식단 값만 더한다(서버 logic.ts validateRequest).
Map<String, dynamic> buildMealPlanBody({
  required CookingContext context,
  required List<String> mains,
  required int days,
  required DateTime today,
  required String language,
}) {
  final survey = context.survey!;
  final fridge = [
    for (final i in context.ingredients)
      if (!i.isExpired(today)) i,
  ];
  final base = RecommendationRequest(
    ingredients: fridge.take(40).toList(),
    survey: survey,
    maxMinutes: survey.maxMinutes,
    servings: survey.servings,
    today: today,
    language: language,
  ).toJson();
  return {
    ...base,
    'mode': 'meal_plan',
    'mains': mains,
    'days': days,
    'mealsPerWeek': mealsPerWeek(survey, days).clamp(1, 21),
  };
}
