// 일주일 식단 2단계: 장보기 목록 계산과 산 것 냉장고 넣기 (2026-12-02).
import 'package:cooking/features/ingredients/ingredient_controller.dart';
import 'package:cooking/features/meal_plan/meal_plan.dart';
import 'package:cooking/features/recommendation/models/cooking_context.dart';
import 'package:cooking/features/recommendation/models/recipe.dart';
import 'package:cooking/integration/fridge_adder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ingredients/ingredient_page_test.dart' show MemoryRepository;

PlanDish _dish(String id, String title, String main, List<PlanIngredient> items) => PlanDish(
  id: id,
  title: title,
  main: main,
  reason: '이유',
  minutes: 20,
  ingredients: items,
);

final _jeyuk = _dish('d1', '제육볶음', '돼지고기', const [
  PlanIngredient(name: '돼지고기', quantity: '300g'),
  PlanIngredient(name: '양파', quantity: '1/2개', pantryId: 'onion'),
  PlanIngredient(name: '간장', quantity: '2큰술'),
  PlanIngredient(name: '고추장', quantity: '1큰술'),
]);
final _stew = _dish('d2', '돼지고기 김치찌개', '돼지고기', const [
  PlanIngredient(name: '돼지 고기', quantity: '200g'),
  PlanIngredient(name: '대파', quantity: '1대'),
  PlanIngredient(name: '김치', quantity: '1컵'),
  PlanIngredient(name: '물', quantity: '500ml'),
]);
final _tofu = _dish('d3', '두부조림', '두부', const [
  PlanIngredient(name: '두부', quantity: '1모'),
  PlanIngredient(name: '대파', quantity: '1/2대'),
]);

CookingContext _context() => CookingContext(
  ingredients: const [
    PantryIngredient(id: 'onion', name: '양파', quantity: '1개'),
    PantryIngredient(id: 'kimchi', name: '김치', quantity: '500g'),
  ],
  survey: CookingSurvey(),
);

void main() {
  test('같은 재료는 한 줄에 요리별 쓰는 양, 냉장고·기본 양념은 빼고, 메인 재료가 먼저', () {
    final list = buildShoppingList([_jeyuk, _stew, _tofu], fridgeNames: const ['양파', '김치']);
    expect(list.items.map((i) => i.name), ['돼지고기', '두부', '고추장', '대파']);
    final pork = list.items.first;
    expect(pork.isMain, isTrue);
    expect(pork.uses.map((u) => '${u.dish} ${u.quantity}'), ['제육볶음 300g', '돼지고기 김치찌개 200g']);
    expect(list.items.last.uses.length, 2); // 대파: 김치찌개 1대, 두부조림 1/2대
    expect(list.staples, ['간장']); // 물은 알리지 않는다
  });

  test('고른 요리가 없으면 빈 목록', () {
    final list = buildShoppingList(const [], fridgeNames: const []);
    expect(list.items, isEmpty);
    expect(list.staples, isEmpty);
  });

  test('산 재료를 냉장고에 넣는다: 없으면 추가(체크), 있으면 체크만 켠다', () async {
    final c = IngredientController(MemoryRepository());
    await c.initialize();
    expect(await c.add('양파'), isNull);
    final onion = c.items.firstWhere((e) => e.name == '양파');
    await c.select(onion.id, false);
    final before = c.items.length;

    final result = await addNamesToFridge(c, const ['돼지고기', ' 양파 ', '대파, 쪽파', '돼지 고기']);
    expect(result.added, 2); // 돼지고기, '대파 쪽파'(쉼표는 공백으로)
    expect(result.checked, 1); // 양파
    expect(c.items.length, before + 2);
    expect(c.items.firstWhere((e) => e.name == '양파').selected, isTrue);
    expect(c.items.where((e) => e.name == '돼지고기').single.selected, isTrue);
    c.dispose();
  });

  testWidgetsShopping();

  group('컨트롤러 장보기 단계', () {
    Future<(MealPlanController, List<List<String>>)> ready() async {
      final calls = <List<String>>[];
      final c = MealPlanController(
        loadContext: () async => _context(),
        service: _ListService([_jeyuk, _stew, _tofu]),
        clock: () => DateTime(2026, 12, 3),
        addToFridge: (names) async {
          calls.add(names);
          return (added: names.length, checked: 0);
        },
      );
      await c.load();
      c.toggleMain('돼지고기');
      c.toggleMain('두부');
      await c.requestPlan();
      return (c, calls);
    }

    test('요리를 골라야 장보기로 가고, [집에 있어요]로 빼고 되돌릴 수 있다', () async {
      final (c, _) = await ready();
      expect(c.canOpenShopping, isFalse);
      c.toggleDish('d1');
      c.toggleDish('d3');
      c.openShopping();
      expect(c.phase, MealPlanPhase.shopping);
      expect(c.shoppingItems.map((i) => i.name), ['돼지고기', '두부', '고추장', '대파']);
      c.toggleAtHome('고추장');
      expect(c.shoppingItems.map((i) => i.name), isNot(contains('고추장')));
      expect(c.atHomeNames, ['고추장']);
      c.toggleAtHome('고추장');
      expect(c.shoppingItems.map((i) => i.name), contains('고추장'));
      c.backToDishes();
      expect(c.phase, MealPlanPhase.choosing);
      c.dispose();
    });

    test('산 것만 냉장고에 넣고(직접 추가 포함), 넣은 뒤 체크를 비운다', () async {
      final (c, calls) = await ready();
      c.toggleDish('d1');
      c.openShopping();
      c.toggleBought('돼지고기');
      c.addCustomBought('  콩나물 ');
      c.addCustomBought('');
      expect(c.boughtCount, 2);
      final result = await c.putInFridge();
      expect(calls.single, ['돼지고기', '콩나물']);
      expect(result?.added, 2);
      expect(c.boughtCount, 0);
      expect(c.customBought, isEmpty);
      c.dispose();
    });
  });
}

testWidgetsShopping() => testWidgets('화면: 요리 고르기 → 장보기 목록 → 집에 있어요 → 산 것 체크 → 냉장고에 넣기', (tester) async {
  tester.view.physicalSize = const Size(420, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final put = <List<String>>[];
  final c = MealPlanController(
    loadContext: () async => _context(),
    service: _ListService([_jeyuk, _stew, _tofu]),
    clock: () => DateTime(2026, 12, 3),
    addToFridge: (names) async {
      put.add(names);
      return (added: names.length, checked: 0);
    },
  );
  await c.load();
  c.toggleMain('돼지고기');
  await c.requestPlan();
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: MealPlanScreen(controller: c))));
  await tester.pumpAndSettle();
  final open = find.byKey(const Key('open-shopping'));
  expect(tester.widget<FilledButton>(open).onPressed, isNull); // 아직 고른 요리 없음
  await tester.tap(find.byKey(const Key('dish-d1')));
  await tester.pump();
  await tester.tap(open);
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('buy-돼지고기')), findsOneWidget);
  expect(find.textContaining('제육볶음 300g'), findsOneWidget);
  expect(find.textContaining('간장'), findsOneWidget); // 기본 양념 안내
  await tester.tap(find.byKey(const Key('at-home-고추장')));
  await tester.pump();
  expect(find.byKey(const Key('buy-고추장')), findsNothing);
  final fridge = find.byKey(const Key('put-in-fridge'));
  expect(tester.widget<FilledButton>(fridge).onPressed, isNull); // 아직 산 것 없음
  await tester.tap(find.byKey(const Key('buy-돼지고기')));
  await tester.pump();
  await tester.tap(fridge);
  await tester.pumpAndSettle();
  expect(put.single, ['돼지고기']);
  expect(find.byType(SnackBar), findsOneWidget);
  c.dispose();
});

class _ListService implements MealPlanService {
  _ListService(this.dishes);
  final List<PlanDish> dishes;
  @override
  bool get isDemo => false;
  @override
  Future<List<PlanDish>> plan(Map<String, dynamic> body) async => dishes;
  @override
  Future<List<Recipe>> recipeFor(RecommendationRequest request) async => const [];

  @override
  void dispose() {}
}
