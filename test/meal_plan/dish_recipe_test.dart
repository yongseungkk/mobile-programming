// 일주일 식단 3단계: 고른 요리 하나의 조리법 받기 (targetTitle, 2026-12-02).
import 'package:cooking/features/meal_plan/meal_plan.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:cooking/features/recommendation/ui/recipe_detail_screen.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _jeyuk = PlanDish(
  id: 'd1',
  title: '제육볶음',
  main: '돼지고기',
  reason: '이유',
  minutes: 25,
  ingredients: [
    PlanIngredient(name: '돼지고기', quantity: '300g'),
    PlanIngredient(name: '양파', quantity: '1/2개', pantryId: 'onion'),
  ],
);

Recipe _recipe(String title, {String? pantryId}) => Recipe(
  id: 'r1',
  title: title,
  summary: '요약',
  reason: '이유',
  minutes: 25,
  servings: 1,
  difficulty: '쉬움',
  ingredients: [RecipeIngredient(name: '돼지고기', quantity: '300g', pantryId: pantryId)],
  steps: const ['충분히 익혀요.'],
  tips: const [],
);

class _Service implements MealPlanService {
  final requests = <RecommendationRequest>[];
  @override
  bool get isDemo => false;
  @override
  Future<List<PlanDish>> plan(Map<String, dynamic> body) async => const [_jeyuk];
  @override
  Future<List<Recipe>> recipeFor(RecommendationRequest request) async {
    requests.add(request);
    return [_recipe(request.targetTitle!)];
  }

  @override
  void dispose() {}
}

CookingContext _context() => CookingContext(
  ingredients: const [PantryIngredient(id: 'onion', name: '양파', quantity: '1개')],
  survey: CookingSurvey(),
);

void main() {
  test('요청에 고른 요리 이름과 식단 재료를 담는다', () {
    final request = RecommendationRequest(
      ingredients: const [],
      survey: CookingSurvey(),
      maxMinutes: 30,
      servings: 1,
      today: DateTime(2026, 12, 3),
      targetTitle: '제육볶음',
      targetIngredients: const ['돼지고기 300g'],
    );
    final json = request.toJson();
    expect(json['targetTitle'], '제육볶음');
    expect(json['targetIngredients'], ['돼지고기 300g']);
    // 평소 한 끼 요청에는 넣지 않는다.
    final plain = RecommendationRequest(
      ingredients: const [],
      survey: CookingSurvey(),
      maxMinutes: 30,
      servings: 1,
      today: DateTime(2026, 12, 3),
    ).toJson();
    expect(plain.containsKey('targetTitle'), isFalse);
  });

  test('고른 요리 조리법은 가진 재료를 안 써도 읽힌다(평소 한 끼는 거절)', () {
    RecommendationRequest req({String? target}) => RecommendationRequest(
      ingredients: const [PantryIngredient(id: 'onion', name: '양파', quantity: '1개')],
      survey: CookingSurvey(),
      maxMinutes: 30,
      servings: 1,
      today: DateTime(2026, 12, 3),
      targetTitle: target,
    );
    final json = {
      'recipes': [_recipeJson('제육볶음')],
    };
    expect(parseRecipes(json, req(target: '제육볶음')).single.title, '제육볶음');
    expect(() => parseRecipes(json, req()), throwsFormatException);
  });

  test('컨트롤러: 요리별로 한 번만 받고, 다시 누르면 받은 조리법을 쓴다', () async {
    final service = _Service();
    final c = MealPlanController(
      loadContext: () async => _context(),
      service: service,
      clock: () => DateTime(2026, 12, 3),
    );
    await c.load();
    c.toggleMain('돼지고기');
    await c.requestPlan();
    final first = await c.recipeFor('d1');
    expect(first?.title, '제육볶음');
    final request = service.requests.single;
    expect(request.targetTitle, '제육볶음');
    expect(request.targetIngredients, ['돼지고기 300g', '양파 1/2개']);
    expect(request.avoidTitles, isEmpty);
    expect(request.ingredients.single.name, '양파');
    await c.recipeFor('d1');
    expect(service.requests.length, 1);
    expect(c.loadingRecipeId, isNull);
    c.dispose();
  });

  testWidgets('요리 카드의 [조리법]을 누르면 레시피 화면이 열린다', (tester) async {
    tester.view.physicalSize = const Size(420, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final c = MealPlanController(
      loadContext: () async => _context(),
      service: _Service(),
      clock: () => DateTime(2026, 12, 3),
    );
    await c.load();
    c.toggleMain('돼지고기');
    await c.requestPlan();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: MealPlanScreen(controller: c))));
    await tester.pumpAndSettle();
    // [조리법 보기]가 체크 상자에 합쳐지지 않고 따로 누를 수 있는 버튼이어야 한다(2026-12-02 웹에서 발견).
    final semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byKey(const Key('recipe-d1'))),
      containsSemantics(isButton: true, hasTapAction: true, hasCheckedState: false, tooltip: tr.planRecipe),
    );
    semantics.dispose();
    await tester.tap(find.byKey(const Key('recipe-d1')));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeDetailScreen), findsOneWidget);
    expect(find.text('제육볶음'), findsWidgets);
    c.dispose();
  });
}

Map<String, dynamic> _recipeJson(String title) => {
  'id': 'r1',
  'title': title,
  'summary': '요약',
  'reason': '이유',
  'minutes': 25,
  'servings': 1,
  'difficulty': '쉬움',
  'ingredients': [
    {'name': '돼지고기', 'quantity': '300g', 'pantryId': null},
  ],
  'steps': ['충분히 익혀요.'],
  'tips': [],
};
