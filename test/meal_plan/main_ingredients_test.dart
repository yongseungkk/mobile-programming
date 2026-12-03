// 일주일 식단 ② 메인 재료 목록과 숨김 규칙 (2026-12-02, 설계 v2 3장).
import 'package:cooking/features/meal_plan/main_ingredients.dart';
import 'package:cooking/features/recommendation/models/cooking_context.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> names(Iterable<MainIngredient> list) => [for (final m in list) m.name];

void main() {
  test('목록은 6묶음, 이름이 겹치지 않는다', () {
    expect(MainGroup.values.length, 6);
    final all = names(mainIngredients);
    expect(all.length, all.toSet().length);
    expect(all, containsAll(['돼지고기', '두부', '냉동만두', '파스타면', '감자']));
    for (final group in MainGroup.values) {
      expect(mainIngredients.where((m) => m.group == group), isNotEmpty, reason: group.name);
    }
  });

  test('설문이 없으면 모두 보인다', () {
    expect(availableMainIngredients(null).length, mainIngredients.length);
  });

  test('대두 알레르기면 두부를 숨긴다 (관련 식품까지)', () {
    final shown = names(availableMainIngredients(CookingSurvey(allergies: const ['대두'])));
    expect(shown, isNot(contains('두부')));
    expect(shown, contains('돼지고기'));
  });

  test('밀 알레르기면 라면·파스타면·소면·냉동만두·어묵을 숨긴다', () {
    final shown = names(availableMainIngredients(CookingSurvey(allergies: const ['밀'])));
    for (final hidden in ['라면', '파스타면', '소면', '냉동만두', '어묵']) {
      expect(shown, isNot(contains(hidden)), reason: hidden);
    }
    expect(shown, contains('감자'));
  });

  test('돼지고기 알레르기면 햄·만두처럼 돼지고기가 든 재료도 숨긴다', () {
    final shown = names(availableMainIngredients(CookingSurvey(allergies: const ['돼지고기'])));
    for (final hidden in ['돼지고기', '삼겹살', '햄', '냉동만두']) {
      expect(shown, isNot(contains(hidden)), reason: hidden);
    }
  });

  test('싫어하는 재료는 숨긴다', () {
    final shown = names(availableMainIngredients(CookingSurvey(dislikes: const ['오징어'])));
    expect(shown, isNot(contains('오징어')));
  });

  test('채식이면 고기·해산물·고기가 든 가공품을 숨기고, 비건이면 달걀도 숨긴다', () {
    final veg = names(availableMainIngredients(CookingSurvey(diet: '채식 위주')));
    for (final hidden in ['돼지고기', '닭가슴살', '고등어', '참치캔', '햄', '냉동만두', '어묵']) {
      expect(veg, isNot(contains(hidden)), reason: hidden);
    }
    expect(veg, containsAll(['두부', '달걀', '감자']));
    final vegan = names(availableMainIngredients(CookingSurvey(diet: '비건')));
    expect(vegan, isNot(contains('달걀')));
  });

  test('냉장고에 있는 재료인지 이름으로 알려 준다 (띄어쓰기 무시)', () {
    expect(isInFridge('돼지고기', ['돼지 고기', '양파']), isTrue);
    expect(isInFridge('두부', ['양파']), isFalse);
  });
}
