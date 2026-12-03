import '../data/allergen_terms.dart';
import 'cooking_context.dart';

class RecipeIngredient {
  const RecipeIngredient({
    required this.name,
    required this.quantity,
    this.pantryId,
    this.packShare,
  });
  final String name, quantity;

  /// Null explicitly means the user needs to prepare/buy this ingredient.
  final String? pantryId;

  /// 장보기 단위(가격표 packSizes) 중 이 레시피가 쓰는 비율. 0.25 = 4분의 1.
  /// 1보다 크면 여러 개가 필요하다. 모르면 null. (도원 추가, 2026-11-30)
  final double? packShare;

  /// LLM이 범위를 벗어난 비율을 주면 버린다(레시피 전체를 거절하지 않는다).
  static double? _share(Object? value) =>
      value is num && value > 0 && value <= 10 ? value.toDouble() : null;

  factory RecipeIngredient.fromJson(Map<String, dynamic> j) => RecipeIngredient(
    name: requiredText(j['name'], 'ingredient name'),
    quantity: requiredText(j['quantity'], 'ingredient quantity'),
    pantryId: j['pantryId'] == null
        ? null
        : requiredText(j['pantryId'], 'pantryId'),
    packShare: _share(j['packShare']),
  );
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.summary,
    required this.reason,
    required this.minutes,
    required this.servings,
    required this.difficulty,
    required this.ingredients,
    required this.steps,
    required this.tips,
  });
  final String id, title, summary, reason, difficulty;
  final int minutes, servings;
  final List<RecipeIngredient> ingredients;
  final List<String> steps, tips;
  Iterable<RecipeIngredient> get missingIngredients =>
      ingredients.where((i) => i.pantryId == null);
  factory Recipe.fromJson(Map<String, dynamic> j) {
    final items = j['ingredients'];
    final steps = textList(j['steps']);
    if (items is! List ||
        items.isEmpty ||
        items.length > 30 ||
        steps.isEmpty ||
        steps.length > 20) {
      throw const FormatException('Invalid recipe structure');
    }
    return Recipe(
      id: requiredText(j['id'], 'recipe id'),
      title: requiredText(j['title'], 'title'),
      summary: requiredText(j['summary'], 'summary'),
      reason: requiredText(j['reason'], 'reason'),
      difficulty: requiredText(j['difficulty'], 'difficulty'),
      minutes: boundedInt(j['minutes'], 1, 120),
      servings: boundedInt(j['servings'], 1, 6),
      ingredients: List.unmodifiable(
        items.map(
          (e) => RecipeIngredient.fromJson(Map<String, dynamic>.from(e as Map)),
        ),
      ),
      steps: steps,
      tips: textList(j['tips']),
    );
  }
}

List<Recipe> parseRecipes(
  Map<String, dynamic> json,
  RecommendationRequest request,
) {
  final raw = json['recipes'];
  if (raw is! List || raw.length > 3) {
    throw const FormatException('Expected at most 3 recipes');
  }
  final recipes = raw
      .map((e) => Recipe.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
  final pantry = {for (final item in request.ingredients) item.id: item};
  if (recipes.map((e) => e.id).toSet().length != recipes.length) {
    throw const FormatException('Duplicate recipe ids');
  }
  for (final recipe in recipes) {
    if (recipe.minutes > request.maxMinutes ||
        recipe.servings != request.servings ||
        // 식단에서 고른 요리(targetTitle)는 장을 안 봤을 수 있어 가진 재료가 없어도 된다 (2026-12-02).
        (request.targetTitle == null &&
            !recipe.ingredients.any((e) => e.pantryId != null)) ||
        recipe.ingredients.any(
          (e) =>
              e.pantryId != null &&
              (!pantry.containsKey(e.pantryId) ||
                  pantry[e.pantryId]!.name != e.name),
        )) {
      throw const FormatException('Recipe contradicts supplied conditions');
    }
  }
  // 알레르기(관련 식품 포함)·싫어하는 재료가 들어간 레시피는 뺀다. 나머지는 그대로 보여 준다.
  // 이름으로만 거르는 마지막 방어선이라 완전한 알레르기 판별이 아니다.
  final excluded = excludedTerms(
    allergies: request.survey.allergies,
    dislikes: request.survey.dislikes,
  );
  return List.unmodifiable(
    recipes.where(
      (recipe) => !hasExcluded(recipe.ingredients.map((e) => e.name), excluded),
    ),
  );
}
