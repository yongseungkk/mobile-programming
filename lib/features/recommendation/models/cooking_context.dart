/// Team integration contract.
/// 유통기한(expiresOn)은 2026-12-03에 뺐다. 예전에 저장된 값이 있어도 읽을 때 버린다.
class PantryIngredient {
  const PantryIngredient({
    required this.id,
    required this.name,
    required this.quantity,
  });
  final String id;
  final String name;
  final String quantity;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'quantity': quantity};
  factory PantryIngredient.fromJson(Map<String, dynamic> j) => PantryIngredient(
    id: requiredText(j['id'], 'id'),
    name: requiredText(j['name'], 'name'),
    quantity: requiredText(j['quantity'], 'quantity'),
  );
}

class CookingSurvey {
  const CookingSurvey({
    this.allergies = const [],
    this.dislikes = const [],
    this.preferredCuisines = const ['한식'],
    this.diet = '제한 없음',
    this.spiceLevel = '순한 맛',
    this.skillLevel = '초보',
    this.maxMinutes = 20,
    this.servings = 1,
    this.ageYears,
    this.gender,
    this.favoriteDishes = const [],
    this.budgetPerWeekKrw,
    this.adventurousness,
    this.healthNote = '',
    this.homeMeals = const [],
  });
  final List<String> allergies, dislikes, preferredCuisines;
  final String diet, spiceLevel, skillLevel;
  final int maxMinutes, servings;

  // 아래는 경환 마이페이지 설문에서 오는 선택 항목. 답이 없으면 JSON에 넣지 않는다.
  /// 만 나이 (0~130)
  final int? ageYears;

  /// 성별 (설문 선택지 그대로, 예: '여성')
  final String? gender;

  /// 평소 좋아하는 음식
  final List<String> favoriteDishes;

  /// 일주일 장보기 예산(원, 0~1,000,000). 2026-12-02 한 끼 예산에서 바뀜, AI 참고값.
  final int? budgetPerWeekKrw;

  /// 음식 모험 성향 (1 대중적 ~ 10 특이한 조합)
  final int? adventurousness;

  /// 건강 관련 메모 (500자 이내)
  final String healthNote;

  /// 평소 집에서 해 먹는 끼니 (예: ['점심', '저녁'])
  final List<String> homeMeals;

  static const maxAgeYears = 130;
  static const maxBudgetKrw = 1000000;
  static const maxHealthNoteLength = 500;

  Map<String, dynamic> toJson() => {
    'allergies': allergies,
    'dislikes': dislikes,
    'preferredCuisines': preferredCuisines,
    'diet': diet,
    'spiceLevel': spiceLevel,
    'skillLevel': skillLevel,
    'maxMinutes': maxMinutes,
    'servings': servings,
    if (ageYears != null) 'ageYears': ageYears,
    if (gender != null) 'gender': gender,
    if (favoriteDishes.isNotEmpty) 'favoriteDishes': favoriteDishes,
    if (budgetPerWeekKrw != null) 'budgetPerWeekKrw': budgetPerWeekKrw,
    if (adventurousness != null) 'adventurousness': adventurousness,
    if (healthNote.isNotEmpty) 'healthNote': healthNote,
    if (homeMeals.isNotEmpty) 'homeMeals': homeMeals,
  };
  factory CookingSurvey.fromJson(Map<String, dynamic> j) => CookingSurvey(
    allergies: textList(j['allergies']),
    dislikes: textList(j['dislikes']),
    preferredCuisines: textList(j['preferredCuisines']),
    diet: requiredText(j['diet'], 'diet'),
    spiceLevel: requiredText(j['spiceLevel'], 'spiceLevel'),
    skillLevel: requiredText(j['skillLevel'], 'skillLevel'),
    maxMinutes: boundedInt(j['maxMinutes'], 5, 120),
    servings: boundedInt(j['servings'], 1, 6),
    ageYears: j['ageYears'] == null
        ? null
        : boundedInt(j['ageYears'], 0, maxAgeYears),
    gender: j['gender'] == null ? null : requiredText(j['gender'], 'gender'),
    favoriteDishes: j['favoriteDishes'] == null
        ? const []
        : textList(j['favoriteDishes']),
    budgetPerWeekKrw: j['budgetPerWeekKrw'] == null
        ? null
        : boundedInt(j['budgetPerWeekKrw'], 0, maxBudgetKrw),
    adventurousness: j['adventurousness'] == null
        ? null
        : boundedInt(j['adventurousness'], 1, 10),
    healthNote: j['healthNote'] == null
        ? ''
        : optionalText(j['healthNote'], 'healthNote', maxHealthNoteLength),
    homeMeals: j['homeMeals'] == null ? const [] : textList(j['homeMeals']),
  );
}

class CookingContext {
  const CookingContext({required this.ingredients, required this.survey});
  final List<PantryIngredient> ingredients;
  final CookingSurvey? survey;
  Map<String, dynamic> toJson() => {
    'ingredients': ingredients.map((e) => e.toJson()).toList(),
    'survey': survey?.toJson(),
  };
  factory CookingContext.fromJson(Map<String, dynamic> j) {
    if (j['ingredients'] is! List) {
      throw const FormatException('Missing ingredients');
    }
    final ingredients = (j['ingredients'] as List)
        .map(
          (e) => PantryIngredient.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
    if (ingredients.map((e) => e.id).toSet().length != ingredients.length) {
      throw const FormatException('Duplicate ingredient ids');
    }
    return CookingContext(
      ingredients: List.unmodifiable(ingredients),
      survey: j['survey'] == null
          ? null
          : CookingSurvey.fromJson(
              Map<String, dynamic>.from(j['survey'] as Map),
            ),
    );
  }
}

class RecommendationRequest {
  const RecommendationRequest({
    required this.ingredients,
    required this.survey,
    required this.maxMinutes,
    required this.servings,
    required this.today,
    this.note = '',
    this.language = 'ko',
    this.avoidTitles = const [],
    this.packSizes = const {},
    this.targetTitle,
    this.targetIngredients = const [],
  });
  final List<PantryIngredient> ingredients;
  final CookingSurvey survey;
  final int maxMinutes, servings;
  final DateTime today;
  final String note;

  /// 답변 언어. 'ko' 또는 'en'. 설정 화면에서 고른 언어를 넣는다.
  final String language;

  /// 최근에 추천한 메뉴 이름. 같은 메뉴를 다시 추천하지 않게 함께 보낸다.
  final List<String> avoidTitles;

  /// 가격표의 장보기 단위 (재료 이름 → '1kg' 등). LLM이 부족한 재료의 쓰는 비율(packShare)을
  /// 이 단위 기준으로 답하게 한다.
  final Map<String, String> packSizes;

  /// 일주일 식단에서 고른 요리 이름. 있으면 서버가 이 요리 하나의 조리법을 이 이름 그대로 만든다 (2026-12-02).
  final String? targetTitle;

  /// 식단에서 정한 그 요리의 재료("이름 양"). targetTitle과 함께만 쓴다.
  final List<String> targetIngredients;
  Map<String, dynamic> toJson() => {
    'ingredients': ingredients.map((e) => e.toJson()).toList(),
    'survey': survey.toJson(),
    'maxMinutes': maxMinutes,
    'servings': servings,
    'today':
        '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}',
    'note': note.trim(),
    'language': language,
    if (avoidTitles.isNotEmpty) 'avoidTitles': avoidTitles,
    if (packSizes.isNotEmpty) 'packSizes': packSizes,
    if (targetTitle != null) 'targetTitle': targetTitle,
    if (targetTitle != null && targetIngredients.isNotEmpty)
      'targetIngredients': targetIngredients,
  };
}

String requiredText(dynamic value, String field) {
  if (value is! String || value.trim().isEmpty || value.length > 2000) {
    throw FormatException('Invalid $field');
  }
  return value.trim();
}

String optionalText(dynamic value, String field, int maxLength) {
  if (value is! String || value.length > maxLength) {
    throw FormatException('Invalid $field');
  }
  return value.trim();
}

List<String> textList(dynamic value) {
  if (value is! List || value.length > 40) {
    throw const FormatException('Invalid text list');
  }
  return List.unmodifiable(value.map((e) => requiredText(e, 'list item')));
}

int boundedInt(dynamic value, int min, int max) {
  if (value is! int || value < min || value > max) {
    throw const FormatException('Invalid number');
  }
  return value;
}
