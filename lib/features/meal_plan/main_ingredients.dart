/// 일주일 식단 ② 메인 재료 목록 (2026-12-02, 설계 v2 3장).
///
/// 한 끼의 중심이 되고, 여러 요리에 쓰이고, 자취생이 실제로 사는 재료만 둔다.
/// 양파·대파·양념 같은 부재료는 여기 없고, 요리가 정해진 뒤 장보기에 더해진다.
/// 목록은 Claude가 고른 초안이다(도원 확인 필요). 가격·장보기 단위는 넣지 않는다.
library;

import '../recommendation/data/allergen_terms.dart';
import '../recommendation/models/cooking_context.dart';

enum MainGroup { meat, seafood, eggBean, convenience, noodle, vegetable }

class MainIngredient {
  const MainIngredient(
    this.name,
    this.group, {
    this.contains = const [],
    this.hasMeat = false,
  });

  /// 화면·저장에 쓰는 이름 (한국어, 화면에서만 번역).
  final String name;
  final MainGroup group;

  /// 이름에 드러나지 않지만 흔히 들어 있는 재료. 알레르기 숨김에 쓴다(예: 냉동만두 → 돼지고기·밀).
  final List<String> contains;

  /// 고기·해산물이 들어 있어 채식이면 숨긴다(고기·해산물 묶음은 자동으로 true).
  final bool hasMeat;

  bool get isMeatLike =>
      hasMeat || group == MainGroup.meat || group == MainGroup.seafood;
}

const mainIngredients = <MainIngredient>[
  // 고기
  MainIngredient('돼지고기', MainGroup.meat),
  MainIngredient('삼겹살', MainGroup.meat, contains: ['돼지고기']),
  MainIngredient('소고기', MainGroup.meat),
  MainIngredient('닭고기', MainGroup.meat),
  MainIngredient('닭가슴살', MainGroup.meat, contains: ['닭고기']),
  // 해산물
  MainIngredient('냉동 새우', MainGroup.seafood),
  MainIngredient('오징어', MainGroup.seafood),
  MainIngredient('고등어', MainGroup.seafood),
  MainIngredient('참치캔', MainGroup.seafood, contains: ['생선']),
  MainIngredient('어묵', MainGroup.seafood, contains: ['생선', '밀']),
  // 달걀·콩
  MainIngredient('달걀', MainGroup.eggBean),
  MainIngredient('두부', MainGroup.eggBean),
  // 간편
  MainIngredient('냉동만두', MainGroup.convenience,
      contains: ['돼지고기', '밀'], hasMeat: true),
  MainIngredient('햄', MainGroup.convenience, contains: ['돼지고기'], hasMeat: true),
  MainIngredient('김치', MainGroup.convenience, contains: ['액젓']),
  // 면·떡
  MainIngredient('라면', MainGroup.noodle, contains: ['밀']),
  MainIngredient('파스타면', MainGroup.noodle, contains: ['밀']),
  MainIngredient('소면', MainGroup.noodle, contains: ['밀']),
  MainIngredient('떡볶이 떡', MainGroup.noodle),
  // 채소 메인
  MainIngredient('감자', MainGroup.vegetable),
  MainIngredient('애호박', MainGroup.vegetable),
  MainIngredient('새송이버섯', MainGroup.vegetable),
];

/// 설문에 맞춰 보여 줄 메인 재료. 알레르기(관련 식품 포함)·싫어하는 재료가 이름이나
/// [MainIngredient.contains]에 걸리면 숨기고, 채식이면 고기류를, 비건이면 달걀도 숨긴다.
List<MainIngredient> availableMainIngredients(CookingSurvey? survey) {
  if (survey == null) return mainIngredients;
  final terms = excludedTerms(
    allergies: survey.allergies,
    dislikes: survey.dislikes,
  );
  final diet = survey.diet;
  final vegan = diet.contains('비건');
  final vegetarian = vegan || diet.contains('채식');
  return [
    for (final main in mainIngredients)
      if (!hasExcluded([main.name, ...main.contains], terms) &&
          !(vegetarian && main.isMeatLike) &&
          !(vegan && main.name == '달걀'))
        main,
  ];
}

String _key(String value) => value.replaceAll(RegExp(r'\s+'), '');

/// 이 메인 재료가 냉장고(식재료 탭에서 체크한 재료)에 이미 있는지. 띄어쓰기는 무시한다.
bool isInFridge(String mainName, Iterable<String> fridgeNames) {
  final key = _key(mainName);
  return fridgeNames.any((name) => _key(name) == key);
}
