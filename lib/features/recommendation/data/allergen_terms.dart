/// 알레르기 → 그 성분이 들어간 흔한 식품 이름 (Claude 정리, 2026-12-01).
///
/// 식약처 알레르기 유발물질 표시 대상 품목을 참고해 한국 가정 요리에 자주 나오는 이름을 모았다.
/// 레시피 재료 이름에 아래 단어가 들어 있으면(띄어쓰기 무시) 그 레시피를 뺀다.
/// 완전한 알레르기 판별기가 아니다. 앱 화면의 "원재료를 확인하세요" 안내는 그대로 둔다.
///
/// 서버(tools/recommendation/server.py의 ALLERGEN_TERMS)에 같은 목록이 있고,
/// 서버 테스트가 두 목록이 같은지 확인한다. 고칠 때는 둘 다 고친다.
library;

const Map<String, List<String>> allergenTerms = {
  '달걀': ['달걀', '계란', '메추리알', '마요네즈', '에그', '지단'],
  '우유': ['우유', '치즈', '버터', '크림', '요거트', '요구르트', '연유', '분유'],
  '메밀': ['메밀'],
  '땅콩': ['땅콩', '피넛'],
  '대두': [
    '대두',
    '콩',
    '두부',
    '두유',
    '간장',
    '된장',
    '고추장',
    '쌈장',
    '청국장',
    '춘장',
    '유부',
    '비지',
    '낫토',
    '메주',
  ],
  '밀': [
    '밀',
    '부침가루',
    '튀김가루',
    '빵',
    '국수',
    '라면',
    '우동',
    '소면',
    '수제비',
    '만두',
    '파스타',
    '스파게티',
    '간장',
    '고추장',
    '춘장',
    '짜장',
  ],
  '고등어': ['고등어'],
  '게': ['게', '크래미'],
  '새우': ['새우'],
  '갑각류': ['새우', '게', '크래미', '가재', '랍스터'],
  '돼지고기': ['돼지', '삼겹살', '목살', '앞다리살', '베이컨', '햄', '소시지', '스팸', '족발'],
  '복숭아': ['복숭아'],
  '토마토': ['토마토', '케첩', '케찹'],
  '호두': ['호두'],
  '닭고기': ['닭', '치킨'],
  '쇠고기': ['쇠고기', '소고기', '차돌', '우삼겹', '사골', '한우', '양지', '사태'],
  '오징어': ['오징어'],
  '조개류': ['조개', '굴', '전복', '홍합', '바지락', '꼬막', '가리비', '재첩', '대합'],
  '잣': ['잣'],
  '참깨': ['깨', '참기름'],
  '생선': [
    '생선',
    '멸치',
    '액젓',
    '고등어',
    '참치',
    '연어',
    '어묵',
    '꽁치',
    '갈치',
    '명태',
    '북어',
    '황태',
    '동태',
    '대구',
    '피시소스',
  ],
};

/// 사용자가 다르게 적는 이름 → [allergenTerms]의 키.
const Map<String, String> allergenAliases = {
  '계란': '달걀',
  '난류': '달걀',
  '알류': '달걀',
  '유제품': '우유',
  '콩': '대두',
  '밀가루': '밀',
  '꽃게': '게',
  '돼지': '돼지고기',
  '닭': '닭고기',
  '소고기': '쇠고기',
  '조개': '조개류',
  '어패류': '조개류',
  '깨': '참깨',
  '어류': '생선',
};

String _key(String value) => value.toLowerCase().replaceAll(RegExp(r'\s+'), '');

/// 알레르기 이름에 해당하는 관련 식품 (AI 안내문에 함께 보낸다). 모르는 알레르기는 빈 목록.
List<String> relatedAllergenFoods(Iterable<String> allergies) {
  final foods = <String>{};
  for (final allergy in allergies) {
    final key = _key(allergy);
    final list = allergenTerms[allergenAliases[key] ?? key];
    if (list != null) foods.addAll(list);
  }
  return foods.toList()..sort();
}

/// 레시피에서 빼야 할 단어들: 알레르기·싫어하는 재료 이름 자체 + 알레르기 관련 식품.
Set<String> excludedTerms({
  Iterable<String> allergies = const [],
  Iterable<String> dislikes = const [],
}) => {
  for (final word in [...allergies, ...dislikes]) _key(word),
  for (final food in relatedAllergenFoods(allergies)) _key(food),
}..remove('');

/// 재료 이름 중 하나라도 [terms]의 단어를 포함하면 true.
bool hasExcluded(Iterable<String> ingredientNames, Set<String> terms) {
  final names = ingredientNames.map(_key).toList();
  return terms.any((term) => names.any((name) => name.contains(term)));
}
