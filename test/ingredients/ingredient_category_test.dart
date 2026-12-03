import 'package:cooking/features/ingredients/ingredient.dart';
import 'package:cooking/features/ingredients/ingredient_category.dart';
import 'package:cooking/features/ingredients/ingredient_controller.dart';
import 'package:cooking/features/ingredients/ingredient_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ingredient_page_test.dart' show MemoryRepository;

/// 식재료 분류 (도원 추가, 2026-11-30)
void main() {
  test('이름으로 분류를 짐작한다', () {
    final cases = {
      '소금': IngredientCategory.seasoning,
      '설탕': IngredientCategory.seasoning,
      '고추장': IngredientCategory.seasoning, // '고추'보다 긴 단어가 이긴다
      '당근': IngredientCategory.vegetable,
      '무': IngredientCategory.vegetable,
      '배추': IngredientCategory.vegetable, // '배'(과일)가 아니라 채소
      '사과': IngredientCategory.fruit,
      '돼지고기 앞다리': IngredientCategory.meat,
      '새우': IngredientCategory.seafood,
      '계란': IngredientCategory.eggDairy,
      '라면': IngredientCategory.grainNoodle,
      '파스타': IngredientCategory.grainNoodle, // '파'(채소)가 아니라 면
      '김치': IngredientCategory.processed, // '김'(해산물)이 아니라 가공식품
      '두부': IngredientCategory.processed,
      '처음보는재료': IngredientCategory.other,
    };
    cases.forEach((name, expected) {
      expect(guessCategory(name), expected, reason: name);
    });
  });

  test('고른 분류가 저장되고, 예전 데이터(분류 없음)도 읽힌다', () async {
    final repo = MemoryRepository();
    final c = IngredientController(repo);
    await c.initialize();
    final salt = c.items.firstWhere((e) => e.name == '소금');
    expect(categoryOf(salt), IngredientCategory.seasoning);
    // 예전 형식에는 category가 없다
    expect(salt.toJson().containsKey('category'), isFalse);

    expect(await c.setCategory(salt.id, IngredientCategory.other.name), isNull);
    final restarted = IngredientController(repo);
    await restarted.initialize();
    final reloaded = restarted.items.firstWhere((e) => e.name == '소금');
    expect(reloaded.category, 'other');
    expect(categoryOf(reloaded), IngredientCategory.other);

    // 자동으로 되돌리기
    expect(await restarted.setCategory(reloaded.id, null), isNull);
    expect(
      categoryOf(restarted.items.firstWhere((e) => e.name == '소금')),
      IngredientCategory.seasoning,
    );

    // 모르는 분류 값은 자동 분류로 돌아간다
    final odd = Ingredient.fromJson({
      'id': 'x',
      'name': '당근',
      'selected': false,
      'category': 'nope',
    });
    expect(categoryOf(odd), IngredientCategory.vegetable);
  });

  testWidgets('목록을 분류별로 묶어 보여 주고, 메뉴에서 분류를 바꾼다', (tester) async {
    final c = IngredientController(MemoryRepository());
    await tester.pumpWidget(MaterialApp(home: IngredientPage(controller: c)));
    await tester.pumpAndSettle();
    // 기본 재료: 소금·설탕·간장·식용유·후추 → 모두 조미료·양념
    expect(find.text('조미료·양념 · 5'), findsOneWidget);
    expect(find.text('채소 · 2'), findsNothing);

    await tester.tap(find.byTooltip('소금 관리'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('분류 바꾸기'));
    await tester.pumpAndSettle();
    expect(find.text('소금 분류'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('category-pick-other')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('category-pick-other')));
    await tester.pumpAndSettle();

    expect(find.text('조미료·양념 · 4'), findsOneWidget);
    // '기타'는 맨 아래 묶음이라 내려가서 확인한다.
    await tester.scrollUntilVisible(
      find.text('기타 · 1'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('기타 · 1'), findsOneWidget);
    expect(find.text('분류를 바꾸고 저장했어요.'), findsOneWidget);
  });
}
