import 'package:cooking/features/ingredients/ingredient_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ingredient_page_test.dart' show MemoryRepository;

/// 쉼표로 여러 재료를 한 번에 추가 (도원 추가, 2026-12-02)
void main() {
  Future<IngredientController> ready() async {
    final c = IngredientController(MemoryRepository());
    await c.initialize();
    return c;
  }

  List<String> names(IngredientController c) =>
      c.items.map((e) => e.name).toList();

  test('쉼표로 적으면 재료를 따로따로 추가하고 체크한다', () async {
    final c = await ready();
    expect(await c.add('양파, 마늘'), isNull);
    expect(names(c), containsAll(['양파', '마늘']));
    expect(names(c), isNot(contains('양파, 마늘')));
    expect(
      c.items.where((e) => e.name == '양파' || e.name == '마늘').every(
        (e) => e.selected,
      ),
      isTrue,
    );
  });

  test('전각 쉼표·가운뎃점·빈 칸도 나누고, 이미 있는 재료는 건너뛴다', () async {
    final c = await ready();
    final before = c.items.length;
    expect(await c.add('양파，소금、,, 마늘 '), isNull);
    expect(c.items.length, before + 2);
    expect(names(c).where((n) => n == '소금').length, 1);
  });

  test('같은 재료를 한 번에 두 번 적어도 하나만 추가한다', () async {
    final c = await ready();
    final before = c.items.length;
    expect(await c.add('양파, 양파'), isNull);
    expect(c.items.length, before + 1);
  });

  test('전부 이미 있거나 비어 있으면 오류를 돌려주고 아무것도 안 바꾼다', () async {
    final c = await ready();
    final before = names(c);
    expect(await c.add('소금, 설탕'), isNotNull);
    expect(await c.add(' , ,'), isNotNull);
    expect(names(c), before);
  });

  test('쉼표가 없으면 예전처럼 한 개를 추가한다', () async {
    final c = await ready();
    expect(await c.add('돼지고기 앞다리'), isNull);
    expect(names(c), contains('돼지고기 앞다리'));
  });
}
