// 일주일 식단 4단계: 만든 요리 기록 (2026-12-03).
import 'dart:convert';
import 'package:cooking/features/cooked/cooked.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:flutter_test/flutter_test.dart';

Recipe _recipe(String title, {List<String> steps = const ['볶아요.']}) => Recipe(
  id: 'r-$title',
  title: title,
  summary: '맛있어요',
  reason: '냉장고 재료',
  minutes: 20,
  servings: 1,
  difficulty: '초보',
  ingredients: const [
    RecipeIngredient(name: '돼지고기', quantity: '300g', pantryId: 'p1'),
    RecipeIngredient(name: '양파', quantity: '1/2개'),
  ],
  steps: steps,
  tips: const ['센 불'],
);

class MemoryCookedDishRepository implements CookedDishRepository {
  CookedDishBook? data;
  bool failSave = false;
  @override
  Future<CookedDishBook?> load() async => data;
  @override
  Future<void> save(CookedDishBook book) async {
    if (failSave) throw StateError('save failed');
    data = book;
  }
}

void main() {
  final day = DateTime(2026, 12, 3, 19, 30);

  test('레시피를 그대로 저장하고 다시 레시피로 펼친다', () {
    final dish = CookedDish.fromRecipe(
      _recipe('제육볶음'),
      id: 'c1',
      cookedAt: day,
    );
    final back = CookedDish.fromJson(dish.toJson());
    expect(back.title, '제육볶음');
    expect(back.cookedAt, day);
    final recipe = back.toRecipe();
    expect(recipe.title, '제육볶음');
    expect(recipe.steps, ['볶아요.']);
    expect(recipe.tips, ['센 불']);
    expect(recipe.ingredients.map((i) => '${i.name} ${i.quantity}'), [
      '돼지고기 300g',
      '양파 1/2개',
    ]);
    expect(recipe.minutes, 20);
  });

  test('기록장은 최신이 앞이고 최대 100개까지만 남긴다', () {
    var book = const CookedDishBook(items: []);
    for (var i = 0; i < 105; i++) {
      book = book.adding(
        CookedDish.fromRecipe(_recipe('요리$i'), id: 'c$i', cookedAt: day),
      );
    }
    expect(book.items.length, CookedDishBook.maxItems);
    expect(book.items.first.title, '요리104');
    expect(
      CookedDishBook.fromJson(book.toJson()).items.length,
      CookedDishBook.maxItems,
    );
  });

  test('컨트롤러: 저장하면 개수가 늘고, 이름으로 찾는다(띄어쓰기·대소문자 무시)', () async {
    final repo = MemoryCookedDishRepository();
    final c = CookedDishController(repo, clock: () => day);
    await c.load();
    expect(c.count, 0);
    expect(await c.add(_recipe('돼지고기 김치찌개')), isNull);
    expect(await c.add(_recipe('제육볶음')), isNull);
    expect(c.count, 2);
    expect(repo.data!.items.first.title, '제육볶음');
    expect(c.search('김치 찌개').map((d) => d.title), ['돼지고기 김치찌개']);
    expect(c.search('  ').length, 2);
    expect(c.search('라면'), isEmpty);
  });

  test('컨트롤러: 저장에 실패하면 오류 문구를 돌려주고 목록은 그대로', () async {
    final repo = MemoryCookedDishRepository()..failSave = true;
    final c = CookedDishController(repo, clock: () => day);
    await c.load();
    expect(await c.add(_recipe('제육볶음')), isNotNull);
    expect(c.count, 0);
  });

  test('서버 한 줄 한도(200KB) 안에 들도록 오래된 기록부터 뺀다 (2026-12-03 검토)', () {
    var book = const CookedDishBook(items: []);
    final longSteps = [for (var i = 0; i < 20; i++) '가' * 200];
    for (var i = 0; i < 100; i++) {
      book = book.adding(
        CookedDish.fromRecipe(
          _recipe('요리$i', steps: longSteps),
          id: 'c$i',
          cookedAt: day.add(Duration(minutes: i)),
        ),
      );
    }
    final bytes = utf8.encode(jsonEncode(book.toJson())).length;
    expect(bytes, lessThanOrEqualTo(CookedDishBook.maxBytes));
    expect(book.items.first.title, '요리99'); // 최신은 남는다
    expect(book.items.length, lessThan(100));
  });

  test('두 기기에서 합쳐져 순서가 섞여도 만든 날짜 최신순으로 읽는다', () {
    final older = CookedDish.fromRecipe(_recipe('어제 요리'), id: 'a', cookedAt: day.subtract(const Duration(days: 1)));
    final newer = CookedDish.fromRecipe(_recipe('오늘 요리'), id: 'b', cookedAt: day);
    final book = CookedDishBook.fromJson({
      'items': [older.toJson(), newer.toJson()],
    });
    expect(book.items.map((d) => d.title), ['오늘 요리', '어제 요리']);
  });
}
