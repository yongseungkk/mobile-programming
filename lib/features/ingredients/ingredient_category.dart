import 'package:cooking/l10n/l10n.dart';

import 'ingredient.dart';

/// 식재료 분류. 목록은 이 순서대로 묶어서 보여 준다. (도원 추가, 2026-11-30)
enum IngredientCategory {
  seasoning,
  vegetable,
  fruit,
  meat,
  seafood,
  eggDairy,
  grainNoodle,
  processed,
  other;

  String get label => switch (this) {
    seasoning => tr.ingCategorySeasoning,
    vegetable => tr.ingCategoryVegetable,
    fruit => tr.ingCategoryFruit,
    meat => tr.ingCategoryMeat,
    seafood => tr.ingCategorySeafood,
    eggDairy => tr.ingCategoryEggDairy,
    grainNoodle => tr.ingCategoryGrainNoodle,
    processed => tr.ingCategoryProcessed,
    other => tr.ingCategoryOther,
  };

  /// 저장된 값('seasoning' 등)을 분류로. 모르는 값이면 null.
  static IngredientCategory? fromName(Object? value) {
    for (final category in values) {
      if (category.name == value) return category;
    }
    return null;
  }
}

/// 자동 분류 사전. 띄어쓰기를 뺀 이름에 이 단어가 들어 있으면 그 분류로 본다.
/// 여러 단어가 맞으면 더 긴 단어를 따른다(예: '고추장'은 '고추'보다 길어 조미료).
const Map<IngredientCategory, List<String>> _dictionary = {
  IngredientCategory.seasoning: [
    '소금',
    '설탕',
    '간장',
    '된장',
    '고추장',
    '쌈장',
    '고춧가루',
    '후추',
    '식초',
    '참기름',
    '들기름',
    '식용유',
    '올리브유',
    '버터',
    '마요네즈',
    '케첩',
    '케찹',
    '굴소스',
    '맛술',
    '미림',
    '물엿',
    '올리고당',
    '꿀',
    '다시다',
    '액젓',
    '멸치액젓',
    '소스',
    '머스타드',
    '와사비',
    '카레가루',
    '깨',
    '참깨',
    '전분',
    '밀가루',
    '부침가루',
    '튀김가루',
    '빵가루',
    '조미료',
    '양념',
  ],
  IngredientCategory.vegetable: [
    '당근',
    '무',
    '양파',
    '대파',
    '쪽파',
    '파',
    '마늘',
    '생강',
    '감자',
    '고구마',
    '배추',
    '양배추',
    '상추',
    '깻잎',
    '시금치',
    '콩나물',
    '숙주',
    '애호박',
    '호박',
    '오이',
    '가지',
    '고추',
    '청양고추',
    '피망',
    '파프리카',
    '브로콜리',
    '버섯',
    '표고버섯',
    '팽이버섯',
    '새송이',
    '양송이',
    '부추',
    '미나리',
    '셀러리',
    '토마토',
    '방울토마토',
    '옥수수',
    '연근',
    '우엉',
    '아스파라거스',
    '양상추',
    '케일',
  ],
  IngredientCategory.fruit: [
    '사과',
    '배',
    '바나나',
    '딸기',
    '포도',
    '귤',
    '오렌지',
    '레몬',
    '라임',
    '키위',
    '수박',
    '참외',
    '복숭아',
    '블루베리',
    '망고',
    '파인애플',
    '아보카도',
    '감',
  ],
  IngredientCategory.meat: [
    '고기',
    '소고기',
    '쇠고기',
    '돼지고기',
    '닭고기',
    '닭',
    '닭가슴살',
    '닭다리',
    '삼겹살',
    '목살',
    '앞다리',
    '등심',
    '안심',
    '갈비',
    '다짐육',
    '오리고기',
    '양고기',
  ],
  IngredientCategory.seafood: [
    '새우',
    '오징어',
    '문어',
    '낙지',
    '쭈꾸미',
    '주꾸미',
    '조개',
    '바지락',
    '홍합',
    '굴',
    '전복',
    '게',
    '꽃게',
    '고등어',
    '연어',
    '참치',
    '갈치',
    '명태',
    '동태',
    '멸치',
    '미역',
    '다시마',
    '김',
    '어묵',
    '생선',
  ],
  IngredientCategory.eggDairy: [
    '달걀',
    '계란',
    '메추리알',
    '우유',
    '치즈',
    '요거트',
    '요구르트',
    '생크림',
    '휘핑크림',
    '두유',
  ],
  IngredientCategory.grainNoodle: [
    '쌀',
    '밥',
    '현미',
    '찹쌀',
    '라면',
    '국수',
    '소면',
    '우동',
    '파스타',
    '스파게티',
    '당면',
    '쫄면',
    '냉면',
    '떡',
    '떡국떡',
    '떡볶이떡',
    '빵',
    '식빵',
    '또띠아',
    '시리얼',
    '오트밀',
    '만두피',
    '면',
  ],
  IngredientCategory.processed: [
    '햄',
    '스팸',
    '소시지',
    '베이컨',
    '참치캔',
    '통조림',
    '두부',
    '유부',
    '맛살',
    '김치',
    '단무지',
    '만두',
    '냉동',
    '너겟',
    '돈가스',
  ],
};

/// 이름으로 분류를 짐작한다. 사전에 없으면 '기타'.
IngredientCategory guessCategory(String name) {
  final key = ingredientKey(name);
  if (key.isEmpty) return IngredientCategory.other;
  IngredientCategory? best;
  var bestLength = 0;
  _dictionary.forEach((category, words) {
    for (final word in words) {
      // 정확히 같으면 바로 그 분류, 아니면 더 긴 단어가 들어 있는 쪽.
      final length = key == word ? word.length + 100 : word.length;
      if ((key == word || key.contains(word)) && length > bestLength) {
        best = category;
        bestLength = length;
      }
    }
  });
  return best ?? IngredientCategory.other;
}

/// 사용자가 고른 분류가 있으면 그것, 없으면 자동 분류.
IngredientCategory categoryOf(Ingredient item) =>
    IngredientCategory.fromName(item.category) ?? guessCategory(item.name);
