/// 일주일 식단 요청 (2026-12-02). 실제 서버는 한 끼 추천과 같은 Supabase 함수(mode: meal_plan).
library;

import 'dart:async';

import 'package:cooking/l10n/l10n.dart';

import '../recommendation/data/recommendation_service.dart';
import '../recommendation/models/cooking_context.dart';
import '../recommendation/models/recipe.dart';
import 'meal_plan_models.dart';

abstract class MealPlanService {
  bool get isDemo;
  Future<List<PlanDish>> plan(Map<String, dynamic> body);

  /// 고른 요리 하나의 조리법 (3단계, 요청에 targetTitle).
  Future<List<Recipe>> recipeFor(RecommendationRequest request);
  void dispose();
}

class HttpMealPlanService implements MealPlanService {
  HttpMealPlanService(this.http);

  /// 한 끼 추천과 같은 서버·토큰·오류 처리를 쓴다. 닫는 것은 만든 쪽이 한다.
  final HttpRecommendationService http;

  @override
  bool get isDemo => false;

  @override
  Future<List<PlanDish>> plan(Map<String, dynamic> body) async {
    final json = await http.postJson(body);
    try {
      return parsePlanDishes(json);
    } on FormatException {
      throw RecommendationFailure(RecommendationFailureKind.invalidResponse, tr.recErrUnreadable);
    }
  }

  @override
  Future<List<Recipe>> recipeFor(RecommendationRequest request) => http.recommend(request);

  @override
  void dispose() {}
}

/// API 없이 화면을 볼 때(데모 모드·테스트) 쓰는 예시 식단. 화면에 "예시 식단"이라고 표시한다.
class DemoMealPlanService implements MealPlanService {
  DemoMealPlanService({this.delay = const Duration(milliseconds: 600)});
  final Duration delay;

  static const _examples = {
    '돼지고기': ['제육볶음', '돼지고기 김치찌개'],
    '삼겹살': ['삼겹살 구이', '삼겹살 김치볶음밥'],
    '소고기': ['소고기무국', '소고기 덮밥'],
    '닭고기': ['닭볶음탕', '닭갈비'],
    '닭가슴살': ['닭가슴살 샐러드', '닭가슴살 볶음밥'],
    '두부': ['두부조림', '된장찌개'],
    '달걀': ['달걀말이', '달걀국'],
    '냉동만두': ['만두국', '군만두'],
    '라면': ['감자라면', '라볶이'],
    '파스타면': ['토마토 파스타', '알리오 올리오'],
    '감자': ['감자조림', '감자채볶음'],
  };

  @override
  bool get isDemo => true;

  @override
  Future<List<PlanDish>> plan(Map<String, dynamic> body) async {
    await Future<void>.delayed(delay);
    final mains = [for (final m in body['mains'] as List) m as String];
    var n = 0;
    return [
      for (final main in mains)
        for (final title in _examples[main] ?? ['$main 볶음'])
          PlanDish(
            id: 'demo-${n++}',
            title: title,
            main: main,
            reason: tr.planDemoNote,
            minutes: 20,
            ingredients: [
              PlanIngredient(name: main, quantity: '1회분'),
              const PlanIngredient(name: '양파', quantity: '1/2개'),
            ],
          ),
    ];
  }

  @override
  Future<List<Recipe>> recipeFor(RecommendationRequest request) async {
    await Future<void>.delayed(delay);
    final title = request.targetTitle ?? tr.planDemoNote;
    return [
      Recipe(
        id: 'demo-recipe',
        title: title,
        summary: tr.planDemoNote,
        reason: tr.planDemoNote,
        minutes: 20,
        servings: request.servings,
        difficulty: '쉬움',
        ingredients: [
          for (final item in request.targetIngredients)
            RecipeIngredient(name: item.split(' ').first, quantity: item.split(' ').skip(1).join(' ').trim().isEmpty ? '적당량' : item.split(' ').skip(1).join(' ')),
          if (request.targetIngredients.isEmpty) const RecipeIngredient(name: '양파', quantity: '1/2개'),
        ],
        steps: const ['재료를 손질해요.', '중불에서 충분히 익혀요.', '간을 보고 그릇에 담아요.'],
        tips: const [],
      ),
    ];
  }

  @override
  void dispose() {}
}
