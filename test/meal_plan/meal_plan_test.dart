// 일주일 식단 1단계: ① 며칠 ② 메인 재료 ③ AI 요리 제안·고르기 (2026-12-02, 설계 v2 4장).
import 'dart:convert';

import 'package:cooking/features/meal_plan/meal_plan.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:cooking/integration/team_recommendation_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _today = DateTime(2026, 12, 3);

CookingContext _context({List<String> homeMeals = const ['점심', '저녁'], bool survey = true}) =>
    CookingContext(
      ingredients: const [
        PantryIngredient(id: 'egg', name: '달걀', quantity: '4개'),
        PantryIngredient(id: 'onion', name: '양파', quantity: '1개'),
      ],
      survey: survey ? CookingSurvey(homeMeals: homeMeals, budgetPerWeekKrw: 30000) : null,
    );

Map<String, dynamic> _dishJson(String id, String title, String main, {String? pantryId}) => {
  'id': id,
  'title': title,
  'main': main,
  'reason': '이번 주에 잘 맞아요',
  'minutes': 20,
  'ingredients': [
    {'name': main, 'quantity': '300g', 'pantryId': null},
    {'name': '양파', 'quantity': '1/2개', 'pantryId': pantryId},
  ],
};

class _FakePlanService implements MealPlanService {
  Map<String, dynamic>? lastBody;
  Object? error;

  @override
  bool get isDemo => false;

  @override
  Future<List<PlanDish>> plan(Map<String, dynamic> body) async {
    lastBody = body;
    if (error != null) throw error!;
    return parsePlanDishes({
      'dishes': [
        _dishJson('d1', '제육볶음', '돼지고기', pantryId: 'onion'),
        _dishJson('d2', '돼지고기 김치찌개', '돼지고기'),
        _dishJson('d3', '두부조림', '두부'),
      ],
    });
  }

  @override
  Future<List<Recipe>> recipeFor(RecommendationRequest request) async => const [];

  @override
  void dispose() {}
}

void main() {
  test('AI 응답을 읽고, 형식이 틀린 요리는 건너뛴다', () {
    final dishes = parsePlanDishes({
      'dishes': [
        _dishJson('d1', '제육볶음', '돼지고기', pantryId: 'onion'),
        {'id': 'bad', 'title': ''},
        'not a map',
      ],
    });
    expect(dishes.length, 1);
    final dish = dishes.single;
    expect(dish.title, '제육볶음');
    expect(dish.main, '돼지고기');
    expect(dish.toBuy.map((i) => i.name), ['돼지고기']);
    expect(dish.ingredients.last.owned, isTrue);
    expect(() => parsePlanDishes({'recipes': []}), throwsFormatException);
  });

  test('요청에 모드·메인 재료·며칠·이번 주 끼니 수(며칠 × 하루 끼니)를 담는다', () {
    final body = buildMealPlanBody(
      context: _context(),
      mains: const ['돼지고기', '두부'],
      days: 5,
      today: _today,
      language: 'ko',
    );
    expect(body['mode'], 'meal_plan');
    expect(body['mains'], ['돼지고기', '두부']);
    expect(body['days'], 5);
    expect(body['mealsPerWeek'], 10);
    expect(body['today'], '2026-12-03');
    expect((body['ingredients'] as List).length, 2);
    expect((body['survey'] as Map)['budgetPerWeekKrw'], 30000);
    // 끼니를 고르지 않았으면 하루 1끼로 계산한다.
    expect(mealsPerWeek(_context(homeMeals: const []).survey, 4), 4);
  });

  test('서버로 보내고(postJson) 429는 "사용하는 사람이 많아요" 실패로 알린다', () async {
    late Map<String, dynamic> sent;
    var status = 200;
    final service = HttpRecommendationService(
      endpoint: Uri.parse('https://example.test/rec'),
      client: MockClient((request) async {
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode(status == 200 ? {'dishes': []} : {'error': 'ai_provider_error'}),
          status,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    final out = await service.postJson({'mode': 'meal_plan'});
    expect(sent['mode'], 'meal_plan');
    expect(out['dishes'], isEmpty);
    status = 429;
    await expectLater(
      service.postJson({'mode': 'meal_plan'}),
      throwsA(isA<RecommendationFailure>().having(
        (f) => f.kind,
        'kind',
        RecommendationFailureKind.rateLimit,
      )),
    );
  });

  test('흐름: 메인 재료를 골라야 요청되고, 요리를 메인 재료별로 묶어 고른다', () async {
    final service = _FakePlanService();
    final c = MealPlanController(
      loadContext: () async => _context(),
      service: service,
      clock: () => _today,
    );
    await c.load();
    expect(c.canRequest, isFalse);
    expect(c.mealsThisWeek, 2 * c.days);
    c.setDays(4);
    c.toggleMain('돼지고기');
    c.toggleMain('두부');
    expect(c.canRequest, isTrue);
    await c.requestPlan();
    expect(c.phase, MealPlanPhase.choosing);
    expect(service.lastBody!['mains'], ['돼지고기', '두부']);
    expect(service.lastBody!['days'], 4);
    expect(c.dishesByMain.keys, ['돼지고기', '두부']);
    expect(c.dishesByMain['돼지고기']!.length, 2);
    c.toggleDish('d1');
    c.toggleDish('d3');
    expect(c.selectedCount, 2);
    c.toggleDish('d1');
    expect(c.selectedCount, 1);
    c.dispose();
  });

  test('설문이 없으면 시작할 수 없다고 알린다', () async {
    final c = MealPlanController(
      loadContext: () async => _context(survey: false),
      service: _FakePlanService(),
      clock: () => _today,
    );
    await c.load();
    expect(c.inputIssue, isNotNull);
    c.toggleMain('돼지고기');
    expect(c.canRequest, isFalse);
    c.dispose();
  });

  test('실패하면 실패를 보여 주고 다시 시도할 수 있다', () async {
    final service = _FakePlanService()
      ..error = const RecommendationFailure(RecommendationFailureKind.rateLimit, 'busy');
    final c = MealPlanController(
      loadContext: () async => _context(),
      service: service,
      clock: () => _today,
    );
    await c.load();
    c.toggleMain('돼지고기');
    await c.requestPlan();
    expect(c.phase, MealPlanPhase.failed);
    expect(c.failure?.kind, RecommendationFailureKind.rateLimit);
    service.error = null;
    await c.requestPlan();
    expect(c.phase, MealPlanPhase.choosing);
    c.dispose();
  });

  testWidgets('추천 탭에서 [이번 주 식단]으로 바꿔 재료를 고르고 요리를 체크한다', (tester) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TeamRecommendationTab(
            loadSavedContext: () async => _context(),
            openPantryAndSurvey: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mode-meal-plan')));
    await tester.pumpAndSettle();
    expect(find.byType(MealPlanScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('main-돼지고기')));
    await tester.pump();
    final request = find.byKey(const Key('meal-plan-request'));
    await tester.ensureVisible(request);
    await tester.tap(request);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final first = find.byType(Checkbox).first;
    await tester.ensureVisible(first);
    await tester.tap(first);
    await tester.pump();
    expect(find.byKey(const Key('meal-plan-summary')), findsOneWidget);
    expect(tester.takeException(), isNull);
    // 다시 [오늘 한 끼]로 돌아갈 수 있다.
    await tester.tap(find.byKey(const Key('mode-one-meal')));
    await tester.pumpAndSettle();
    expect(find.byType(RecommendationScreen), findsOneWidget);
  });
}
