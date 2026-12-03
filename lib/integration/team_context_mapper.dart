import '../features/ingredients/ingredient.dart';
import '../features/my_page/my_page.dart';
import '../features/recommendation/recommendation.dart';

/// 용승 식재료 + 경환 설문 → 찬범 추천 입력(CookingContext)으로 바꾼다.
///
/// - 식재료: 체크한(보유) 재료만 보낸다. 용승 화면에는 수량이 없어 [unknownQuantity]로 보낸다.
/// - 설문: 경환 설문 답을 모두 찬범 형식으로 옮긴다. 서버 한도를 넘는 값은 보내지 않거나 잘라서 보낸다.
/// - 값은 한국어로 보낸다(저장값과 같은 언어). 화면에서는 trValue()로 번역한다.
CookingContext buildCookingContext({
  required List<Ingredient> ingredients,
  required FoodSurvey? survey,
}) => CookingContext(
  ingredients: List.unmodifiable(
    ingredients
        .where((item) => item.selected)
        // 추천 서버는 재료를 최대 40개까지 받는다.
        .take(maxRecommendationIngredients)
        .map(
          (item) => PantryIngredient(
            id: item.id,
            name: item.name,
            quantity: unknownQuantity,
          ),
        ),
  ),
  survey: survey == null || survey.isEmpty ? null : toCookingSurvey(survey),
);

const maxRecommendationIngredients = 40;
const unknownQuantity = '수량 미입력';

/// 설문에 매운맛 질문이 없어서 쓰는 값.
const noSpicePreference = '상관없음';

CookingSurvey toCookingSurvey(FoodSurvey survey) => CookingSurvey(
  allergies: survey.allergens,
  dislikes: survey.foodsToAvoid,
  preferredCuisines: [for (final cuisine in survey.cuisines) cuisine.label],
  diet: survey.dietaryGoals.isEmpty
      ? '제한 없음'
      : survey.dietaryGoals.map((goal) => goal.label).join(', '),
  spiceLevel: noSpicePreference,
  skillLevel: skillLevelFor(survey.cookingSkill),
  ageYears:
      survey.ageYears != null &&
          survey.ageYears! >= 0 &&
          survey.ageYears! <= CookingSurvey.maxAgeYears
      ? survey.ageYears
      : null,
  gender: survey.gender?.label,
  // 서버는 목록 하나에 40개, 항목 하나에 300자까지 받는다.
  favoriteDishes: [
    for (final dish in survey.favoriteDishes.take(40))
      dish.length > 300 ? dish.substring(0, 300) : dish,
  ],
  budgetPerWeekKrw:
      survey.budgetPerWeekKrw != null &&
          survey.budgetPerWeekKrw! >= 0 &&
          survey.budgetPerWeekKrw! <= CookingSurvey.maxBudgetKrw
      ? survey.budgetPerWeekKrw
      : null,
  adventurousness: survey.foodAdventurousness,
  homeMeals: [for (final meal in survey.homeMeals) meal.label],
  healthNote: survey.healthNote.length > CookingSurvey.maxHealthNoteLength
      ? survey.healthNote.substring(0, CookingSurvey.maxHealthNoteLength)
      : survey.healthNote,
);

/// 요리 능력 1~10점 → 찬범 형식의 세 단계. 답이 없으면 가장 쉬운 '초보'로 본다.
String skillLevelFor(int? score) {
  if (score == null || score <= 3) return '초보';
  if (score <= 7) return '보통';
  return '익숙함';
}
