// 이번 주 식단 저장·복원 (2026-12-03). 앱을 다시 열어도 고른 식단·장보기 상태가 남는다.
import 'package:cooking/features/meal_plan/meal_plan.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 12, 3);

CookingContext _context() => CookingContext(
  ingredients: const [
    PantryIngredient(id: 'onion', name: '양파', quantity: '1개'),
  ],
  survey: CookingSurvey(),
);

Map<String, dynamic> _dish(String id, String title, String main) => {
  'id': id,
  'title': title,
  'main': main,
  'reason': '좋아요',
  'minutes': 20,
  'ingredients': [
    {'name': main, 'quantity': '300g', 'pantryId': null},
    {'name': '대파', 'quantity': '1대', 'pantryId': null},
  ],
};

class _Service implements MealPlanService {
  int calls = 0;
  @override
  bool get isDemo => false;
  @override
  Future<List<PlanDish>> plan(Map<String, dynamic> body) async {
    calls++;
    return parsePlanDishes({
      'dishes': [_dish('d1', '제육볶음', '돼지고기'), _dish('d2', '두부조림', '두부')],
    });
  }

  @override
  Future<List<Recipe>> recipeFor(RecommendationRequest request) async =>
      const [];
  @override
  void dispose() {}
}

class MemoryMealPlanRepository implements MealPlanRepository {
  MealPlanBook? data;
  bool fail = false;
  @override
  Future<MealPlanBook?> load() async => data;
  @override
  Future<void> save(MealPlanBook book) async {
    if (fail) throw StateError('save failed');
    data = book;
  }
}

MealPlanController _controller(
  MemoryMealPlanRepository repo,
  _Service service,
) => MealPlanController(
  loadContext: () async => _context(),
  service: service,
  clock: () => _today,
  repository: repo,
);

void main() {
  test('저장한 식단은 JSON으로 그대로 오간다', () {
    final plan = SavedMealPlan(
      createdAt: _today,
      days: 4,
      mains: const ['돼지고기', '두부'],
      customMains: const ['순대'],
      dishes: parsePlanDishes({
        'dishes': [_dish('d1', '제육볶음', '돼지고기')],
      }),
      selected: const ['d1'],
      atHome: const ['대파'],
      bought: const ['돼지고기'],
      customBought: const ['콜라'],
      shopping: true,
    );
    final back = SavedMealPlan.fromJson(plan.toJson());
    expect(back.days, 4);
    expect(back.mains, ['돼지고기', '두부']);
    expect(back.customMains, ['순대']);
    expect(back.dishes.single.title, '제육볶음');
    expect(back.dishes.single.ingredients.first.quantity, '300g');
    expect(back.selected, ['d1']);
    expect(back.atHome, ['대파']);
    expect(back.bought, ['돼지고기']);
    expect(back.customBought, ['콜라']);
    expect(back.shopping, isTrue);
    expect(back.createdAt, _today);
  });

  test('고른 식단·장보기 상태를 저장하고, 앱을 다시 열면(새 컨트롤러) 그대로 돌아온다', () async {
    final repo = MemoryMealPlanRepository();
    final service = _Service();
    final first = _controller(repo, service);
    await first.load();
    first.setDays(4);
    first.toggleMain('돼지고기');
    first.toggleMain('두부');
    await first.requestPlan();
    first.toggleDish('d1');
    first.toggleDish('d2');
    first.openShopping();
    first.toggleAtHome('대파');
    first.toggleBought('돼지고기');
    first.addCustomBought('콜라');
    await first.saving;

    final again = _controller(repo, service);
    await again.load();
    expect(service.calls, 1); // 다시 열 때 AI를 부르지 않는다
    expect(again.days, 4);
    expect(again.mains, ['돼지고기', '두부']);
    expect(again.dishes.map((d) => d.title), ['제육볶음', '두부조림']);
    expect(again.isSelected('d1') && again.isSelected('d2'), isTrue);
    expect(again.phase, MealPlanPhase.shopping);
    expect(again.atHomeNames, ['대파']);
    expect(again.isBought('돼지고기'), isTrue);
    expect(again.customBought, ['콜라']);
  });

  test('요리를 아직 안 받았으면 며칠·메인 재료만 돌아오고 고르기 화면(ready)', () async {
    final repo = MemoryMealPlanRepository();
    final first = _controller(repo, _Service());
    await first.load();
    first.toggleMain('두부');
    await first.saving;
    final again = _controller(repo, _Service());
    await again.load();
    expect(again.mains, ['두부']);
    expect(again.phase, MealPlanPhase.ready);
  });

  test('새로 식단을 받으면 예전 식단은 뒤로 밀려 최대 8개까지 남는다', () async {
    final repo = MemoryMealPlanRepository();
    final c = _controller(repo, _Service());
    await c.load();
    c.toggleMain('돼지고기');
    for (var i = 0; i < 10; i++) {
      await c.requestPlan();
      await c.saving; // 저장은 0.8초씩 모았다가 쓰므로 사람처럼 사이를 둔다
      c.reselect();
      await c.saving;
    }
    await c.requestPlan();
    await c.saving;
    expect(repo.data!.plans.length, MealPlanBook.maxPlans);
    expect(repo.data!.plans.first.dishes, isNotEmpty);
    // [재료 다시 고르기]를 해도 받았던 식단은 지난 식단으로 남는다.
    expect(repo.data!.plans.every((p) => p.dishes.isNotEmpty), isTrue);
  });

  test('저장에 실패해도 화면 상태는 그대로 쓴다', () async {
    final repo = MemoryMealPlanRepository()..fail = true;
    final c = _controller(repo, _Service());
    await c.load();
    c.toggleMain('돼지고기');
    await c.requestPlan();
    await c.saving;
    expect(c.dishes.length, 2);
    expect(c.phase, MealPlanPhase.choosing);
  });
}
