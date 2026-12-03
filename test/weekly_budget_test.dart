// 한 끼 카드에서 가격을 빼고, 설문 예산을 "일주일 장보기 예산"으로 바꿈 (2026-12-02 도원 결정).
import 'package:cooking/features/my_page/my_page.dart';
import 'package:cooking/features/recommendation/data/context_repository.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:cooking/features/recommendation/recommendation_controller.dart';
import 'package:cooking/features/recommendation/ui/recommendation_screen.dart';
import 'package:cooking/integration/team_context_mapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

class _CapturingService extends RecommendationService {
  RecommendationRequest? last;

  @override
  bool get isDemo => false;

  @override
  Future<List<Recipe>> recommend(RecommendationRequest request) async {
    last = request;
    return [
      Recipe(
        id: 'r1',
        title: '대파 달걀볶음',
        summary: '요약',
        reason: '이유',
        minutes: 10,
        servings: 1,
        difficulty: '쉬움',
        ingredients: const [
          RecipeIngredient(name: '달걀', quantity: '2개', pantryId: 'egg'),
          RecipeIngredient(name: '대파', quantity: '1/4대', packShare: 0.25),
        ],
        steps: const ['충분히 익혀요.'],
        tips: const [],
      ),
    ];
  }
}

void main() {
  test('설문의 예산은 일주일 장보기 예산으로 저장·전달된다', () {
    final survey = FoodSurvey(budgetPerWeekKrw: 30000);
    expect(survey.toJson()['budgetPerWeekKrw'], 30000);
    expect(survey.toJson().containsKey('budgetPerMealKrw'), isFalse);
    expect(FoodSurvey.fromJson(survey.toJson()).budgetPerWeekKrw, 30000);

    final request = toCookingSurvey(survey).toJson();
    expect(request['budgetPerWeekKrw'], 30000);
    expect(request.containsKey('budgetPerMealKrw'), isFalse);
  });

  test('예전에 저장한 한 끼 예산은 일주일 예산으로 옮기지 않는다', () {
    final old = FoodSurvey.fromJson({'budgetPerMealKrw': 8000});
    expect(old.budgetPerWeekKrw, isNull);
    expect(old.isEmpty, isTrue);
  });

  testWidgets('한 끼 카드에 금액을 보여 주지 않고, 요청에 장보기 단위 표를 보내지 않는다', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _CapturingService();
    final c = RecommendationController(
      repository: CallbackContextRepository(() async => sampleContext(testDate)),
      service: service,
      clock: () => testDate,
    );
    await tester.pumpWidget(MaterialApp(home: RecommendationScreen(controller: c)));
    await tester.pumpAndSettle();
    final button = find.byKey(const Key('recommend-button'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(c.phase, RecommendationPhase.success);
    expect(service.last!.toJson().containsKey('packSizes'), isFalse);
    await tester.scrollUntilVisible(
      find.byKey(const Key('recipe-r1')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('cost-r1')), findsNothing);
    expect(find.textContaining('장보기 약'), findsNothing);
    expect(find.textContaining('예산'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
}
