import 'package:flutter_test/flutter_test.dart';
import 'package:cooking/features/recommendation/data/allergen_terms.dart';

void main() {
  test('soy allergy also excludes tofu, soy sauce and bean paste', () {
    final terms = excludedTerms(allergies: ['대두'], dislikes: []);
    expect(hasExcluded(['두부', '달걀'], terms), isTrue);
    expect(hasExcluded(['양조 간장'], terms), isTrue);
    expect(hasExcluded(['된장'], terms), isTrue);
    expect(hasExcluded(['콩나물'], terms), isTrue);
    expect(hasExcluded(['달걀', '대파', '식용유', '소금'], terms), isFalse);
  });

  test('aliases and spacing map to the same allergen', () {
    expect(hasExcluded(['마요네즈'], excludedTerms(allergies: ['계란'])), isTrue);
    expect(hasExcluded(['새우젓'], excludedTerms(allergies: ['갑각류'])), isTrue);
    expect(hasExcluded(['굴소스'], excludedTerms(allergies: ['조개 류'])), isTrue);
    expect(hasExcluded(['참기름'], excludedTerms(allergies: ['참깨'])), isTrue);
  });

  test('unknown allergy and dislikes still match by their own name', () {
    final terms = excludedTerms(allergies: ['키위'], dislikes: ['오이']);
    expect(hasExcluded(['골드 키위'], terms), isTrue);
    expect(hasExcluded(['오이'], terms), isTrue);
    // 싫어하는 재료는 관련 식품으로 넓히지 않는다 (안전 문제가 아니라서).
    expect(hasExcluded(['두부'], excludedTerms(dislikes: ['대두'])), isFalse);
  });

  test('related ingredient list is given for the AI prompt', () {
    expect(relatedAllergenFoods(['대두']), containsAll(['두부', '간장', '된장']));
    expect(relatedAllergenFoods(['키위']), isEmpty);
  });
}
