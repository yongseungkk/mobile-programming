import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:cooking/features/recommendation/ui/recipe_cost_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

/// 부족한 재료 예상 금액 (도원 추가, 2026-11-30)
void main() {
  Recipe recipeWith(List<RecipeIngredient> missing) => Recipe(
    id: 'r',
    title: '대파 달걀볶음',
    summary: '요약',
    reason: '이유',
    minutes: 10,
    servings: 1,
    difficulty: '쉬움',
    ingredients: [
      const RecipeIngredient(name: '달걀', quantity: '2개', pantryId: 'egg'),
      ...missing,
    ],
    steps: const ['충분히 익혀요.'],
    tips: const [],
  );

  test('가격표는 정확한 이름·끝나는 이름만 맞추고 비슷한 다른 재료는 안 맞춘다', () {
    expect(priceFor('대파')!.label, '1kg');
    expect(priceFor('다진 마늘')!.label, '200g');
    expect(priceFor('배추'), isNot(same(priceFor('배'))));
    for (final name in ['고추장', '김치', '파스타', '쌀국수', '돼지고기', '두부']) {
      expect(priceFor(name), isNull, reason: name);
    }
    // KAMIS 2026-11-27: 대파 1kg 전통시장 2,593 / 유통업체 2,744
    expect(priceFor('대파')!.low, 2590);
    expect(priceFor('대파')!.high, 2740);
    expect(packSizes['대파'], '1kg');
  });

  test('장보기는 통째로, 한 끼 몫은 쓰는 만큼 계산하고 남는 양을 알려 준다', () {
    final cost = estimateCost(
      recipeWith(const [
        RecipeIngredient(name: '대파', quantity: '1/4대', packShare: 0.25),
        RecipeIngredient(name: '양파', quantity: '1개', packShare: 0.5),
        RecipeIngredient(name: '감자', quantity: '많이'), // 비율 모름
        RecipeIngredient(name: '돼지고기', quantity: '200g', packShare: 0.3),
      ]),
    );
    // 대파 2590~2740, 양파 1630~2330, 감자 3260~3360 → 장보기 7480~8430
    expect(cost.buyLow, 2590 + 1630 + 3260);
    expect(cost.buyHigh, 2740 + 2330 + 3360);
    // 한 끼 몫: 대파 1/4 + 양파 1/2 = 647.5+815 ~ 685+1165
    expect(cost.mealLow, 1460);
    expect(cost.mealHigh, 1850);
    expect(cost.unknownShare, 1);
    expect(cost.unpriced, ['돼지고기']);
    expect(cost.leftovers.map((e) => '${e.name} ${e.percent}'), [
      '대파 75',
      '양파 50',
    ]);
    // 가진 재료(달걀)는 넣지 않는다.
  });

  test('물·기본 양념은 금액에서 빼고 따로 알린다 (실제 테스트: 소금 약간 → 5kg 값)', () {
    final cost = estimateCost(
      recipeWith(const [
        RecipeIngredient(name: '식용유', quantity: '1큰술'),
        RecipeIngredient(name: '소금', quantity: '약간'),
        RecipeIngredient(name: '물', quantity: '500ml'),
      ]),
    );
    expect(cost.hasPrice, isFalse);
    expect(cost.buyHigh, 0);
    expect(cost.staples, ['식용유', '소금']);
    expect(cost.unpriced, isEmpty);
    expect(priceFor('소금'), isNull);
  });

  test('1보다 큰 비율이면 여러 개 산다', () {
    final cost = estimateCost(
      recipeWith(const [
        RecipeIngredient(name: '대파', quantity: '1.5kg', packShare: 1.5),
      ]),
    );
    expect(cost.buyLow, 2590 * 2);
    expect(cost.leftovers.single.percent, 50);
  });

  test('예산 비교', () {
    final cost = estimateCost(
      recipeWith(const [
        RecipeIngredient(name: '대파', quantity: '1/4대', packShare: 0.25),
      ]),
    ); // 한 끼 몫 650~690
    expect(cost.fitsBudget(null), isNull);
    expect(cost.fitsBudget(1000), BudgetFit.within);
    expect(cost.fitsBudget(670), BudgetFit.maybeOver);
    expect(cost.fitsBudget(500), BudgetFit.over);
  });

  test('응답의 packShare를 읽고, 이상한 값은 버린다', () {
    RecipeIngredient read(Object? share) => RecipeIngredient.fromJson({
      'name': '대파',
      'quantity': '1대',
      'pantryId': null,
      'packShare': share,
    });
    expect(read(0.25).packShare, 0.25);
    expect(read(2).packShare, 2.0);
    expect(read(null).packShare, isNull);
    expect(read(0).packShare, isNull);
    expect(read(99).packShare, isNull);
    expect(read('0.5').packShare, isNull);
    // 예전 서버 응답(packShare 없음)도 읽힌다.
    expect(parseRecipes(responseFixture(), requestFixture()), isNotEmpty);
  });

  test('요청에 장보기 단위 표를 보낸다', () {
    final request = RecommendationRequest(
      ingredients: requestFixture().ingredients,
      survey: requestFixture().survey,
      maxMinutes: 20,
      servings: 1,
      today: testDate,
      packSizes: packSizes,
    );
    expect((request.toJson()['packSizes'] as Map)['양파'], '1kg');
  });

  testWidgets('카드에 금액·예산·남는 재료·가격 없는 재료를 보여 준다', (tester) async {
    final cost = estimateCost(
      recipeWith(const [
        RecipeIngredient(name: '대파', quantity: '1/4대', packShare: 0.25),
        RecipeIngredient(name: '두부', quantity: '1모', packShare: 1),
      ]),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Material(child: RecipeCostView(cost: cost, budget: 500)),
      ),
    );
    expect(find.text('장보기 약 2,590~2,740원'), findsOneWidget);
    expect(find.text('이번 한 끼 몫 약 650~690원'), findsOneWidget);
    expect(find.text('한 끼 예산 500원을 넘어요.'), findsOneWidget);
    expect(find.text('남는 재료: 대파 1kg 중 약 75%'), findsOneWidget);
    expect(find.text('가격 정보 없음: 두부'), findsOneWidget);
  });
}
