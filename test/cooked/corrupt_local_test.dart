// 2026-12-03 검토: 기기 사본이 깨져 있으면 없는 것으로 보고(서버에서 다시 받게), 덮어쓰지 않는다.
import 'package:cooking/features/cooked/cooked.dart';
import 'package:cooking/features/meal_plan/meal_plan.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

class _BrokenRepository implements CookedDishRepository {
  int saves = 0;
  @override
  Future<CookedDishBook?> load() async => throw const FormatException('broken');
  @override
  Future<void> save(CookedDishBook book) async => saves++;
}

void main() {
  setUp(() {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
  });

  test('깨진 기기 사본(만든 요리·식단)은 null로 읽는다', () async {
    final prefs = SharedPreferencesAsync();
    await prefs.setString('cooked_dishes.v1.u1', '{broken');
    await prefs.setString('meal_plans.v1.u1', '[1,2');
    expect(await LocalCookedDishRepository('u1').load(), isNull);
    expect(await LocalMealPlanRepository('u1').load(), isNull);
  });

  test('기록을 못 불러온 상태에서는 새 기록으로 덮어쓰지 않는다', () async {
    final repo = _BrokenRepository();
    final c = CookedDishController(repo);
    await c.load();
    const recipe = Recipe(
      id: 'r', title: '제육볶음', summary: '', reason: '', minutes: 10, servings: 1, difficulty: '초보',
      ingredients: [RecipeIngredient(name: '돼지고기', quantity: '300g')], steps: ['볶아요.'], tips: [],
    );
    expect(await c.add(recipe), isNotNull);
    expect(repo.saves, 0);
  });
}
