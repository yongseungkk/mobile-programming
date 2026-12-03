/// 일주일 식단 ④ 장보기 목록 (2026-12-02, 설계 v2 4장 2단계).
/// 가격·양 합계는 계산하지 않는다(단위가 제각각이라 요리별 쓰는 양을 그대로 보여 준다).
library;

import '../recommendation/models/recipe_cost.dart' show isStaple;
import 'meal_plan_models.dart';

/// 이름 비교용: 띄어쓰기·대소문자 무시.
String shoppingKey(String name) => name.toLowerCase().replaceAll(RegExp(r'\s+'), '');

class ShoppingUse {
  const ShoppingUse(this.dish, this.quantity);
  final String dish, quantity;
}

class ShoppingItem {
  ShoppingItem(this.name, {required this.isMain});

  /// 처음 나온 이름 그대로.
  final String name;

  /// 고른 메인 재료인지(목록 맨 앞에 둔다).
  final bool isMain;
  final List<ShoppingUse> uses = [];

  String get key => shoppingKey(name);
}

class ShoppingList {
  const ShoppingList({required this.items, required this.staples});

  /// 사야 할 재료 (메인 재료 먼저, 그다음 처음 나온 순서).
  final List<ShoppingItem> items;

  /// 집에 있다고 보고 뺀 기본 양념 이름 (물은 넣지 않는다).
  final List<String> staples;
}

/// 고른 요리에 필요한데 냉장고에 없는 재료를 합친다.
/// 냉장고에 있다는 것은 pantryId가 있거나, 냉장고 재료 이름과 같은 것(띄어쓰기 무시).
ShoppingList buildShoppingList(List<PlanDish> dishes, {required Iterable<String> fridgeNames}) {
  final fridge = {for (final name in fridgeNames) shoppingKey(name)};
  final mains = {for (final d in dishes) shoppingKey(d.main)};
  final byKey = <String, ShoppingItem>{};
  final staples = <String>[];
  final stapleKeys = <String>{};
  for (final dish in dishes) {
    for (final ingredient in dish.ingredients) {
      final key = shoppingKey(ingredient.name);
      if (key.isEmpty || ingredient.owned || fridge.contains(key)) continue;
      if (isStaple(ingredient.name)) {
        if (key != '물' && stapleKeys.add(key)) staples.add(ingredient.name.trim());
        continue;
      }
      byKey
          .putIfAbsent(key, () => ShoppingItem(ingredient.name.trim(), isMain: mains.contains(key)))
          .uses
          .add(ShoppingUse(dish.title, ingredient.quantity));
    }
  }
  final items = byKey.values.toList();
  // 메인 재료를 앞으로(같은 묶음 안에서는 처음 나온 순서 유지).
  final ordered = [...items.where((i) => i.isMain), ...items.where((i) => !i.isMain)];
  return ShoppingList(items: List.unmodifiable(ordered), staples: List.unmodifiable(staples));
}
