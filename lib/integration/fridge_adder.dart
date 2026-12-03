/// 일주일 식단 ⑤ 장 본 재료를 식재료 탭(냉장고)에 넣는다 (도원 추가, 2026-12-02).
/// 용승 식재료 컨트롤러의 기존 기능(add·select)만 부르고 그 코드는 바꾸지 않는다.
library;

import '../features/ingredients/ingredient.dart';
import '../features/ingredients/ingredient_controller.dart';

typedef FridgeAddResult = ({int added, int checked});

/// 같은 이름(띄어쓰기·대소문자 무시)이 이미 있으면 체크만 켜고, 없으면 체크된 상태로 추가한다.
/// 이름 안의 쉼표는 공백으로 바꾼다(식재료 탭은 쉼표를 여러 재료로 나누기 때문).
Future<FridgeAddResult> addNamesToFridge(IngredientController controller, Iterable<String> names) async {
  var added = 0;
  var checked = 0;
  final done = <String>{};
  for (final raw in names) {
    final name = displayName(raw.replaceAll(RegExp(r'[,，、]'), ' '));
    final key = ingredientKey(name);
    if (key.isEmpty || !done.add(key)) continue;
    final existing = controller.items.where((e) => ingredientKey(e.name) == key).firstOrNull;
    if (existing != null) {
      if (!existing.selected && await controller.select(existing.id, true) == null) checked++;
      continue;
    }
    if (await controller.add(name) == null) added++;
  }
  return (added: added, checked: checked);
}
