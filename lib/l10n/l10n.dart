import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// 앱이 지원하는 언어. 언어를 고른 적이 없으면 [defaultLocaleCode]로 시작한다.
const supportedAppLocales = [Locale('ko'), Locale('en')];

/// 지금 고른 언어. 설정 화면에서 바꾸면 앱 전체가 다시 그려진다.
final ValueNotifier<Locale> appLocale = ValueNotifier(const Locale('ko'));

/// 지금 언어의 문장 모음. 화면뿐 아니라 검증·오류 문구처럼 위젯 밖에서도 쓴다.
AppLocalizations get tr => lookupAppLocalizations(appLocale.value);

bool get isEnglish => appLocale.value.languageCode == 'en';

const _localeKey = 'app.locale.v1';

/// 언어를 고른 적이 없을 때의 시작 언어 (2026-12-02: 데모 태블릿이 영어 기반이라 영어).
/// 개발용 웹 미리보기는 `--dart-define=DEFAULT_LOCALE=ko`로 한국어로 본다.
const defaultLocaleCode = String.fromEnvironment(
  'DEFAULT_LOCALE',
  defaultValue: 'en',
);

/// 앱 시작 때 저장한 언어를 불러온다. 고른 적이 없으면 [defaultLocaleCode].
/// 저장소를 못 열면 한국어로 둔다.
Future<void> loadSavedLocale() async {
  try {
    final saved = (await SharedPreferences.getInstance()).getString(_localeKey);
    final code = saved ?? defaultLocaleCode;
    if (code == 'ko' || code == 'en') appLocale.value = Locale(code);
  } catch (_) {
    // 저장소를 못 열어도 앱은 한국어로 계속 쓴다.
  }
}

/// 언어를 바꾸고 기기에 저장한다.
Future<void> setAppLocale(Locale locale) async {
  appLocale.value = locale;
  try {
    await (await SharedPreferences.getInstance()).setString(
      _localeKey,
      locale.languageCode,
    );
  } catch (_) {
    // 저장에 실패해도 이번 실행에서는 바뀐 언어를 쓴다.
  }
}

/// 한국어로 저장되는 값(설문 선택지, 재료 이름, 난이도 등)을 화면에 보일 때만 번역한다.
/// 모르는 값(사용자가 직접 쓴 글)은 그대로 보여 준다.
String trValue(String stored) =>
    isEnglish ? (_storedValueEn[stored.trim()] ?? stored) : stored;

const _storedValueEn = {
  // 경환 설문 선택지
  '남성': 'Male',
  '여성': 'Female',
  '기타': 'Other',
  '한식': 'Korean',
  '양식': 'Western',
  '중식': 'Chinese',
  '일식': 'Japanese',
  '동남아 요리': 'Southeast Asian',
  '덜 짜게': 'Less salt',
  '당류 줄이기': 'Less sugar',
  '기름기 적게': 'Less oil',
  '단백질 위주': 'High protein',
  '채식 위주': 'Mostly vegetarian',
  '아침': 'Breakfast',
  '점심': 'Lunch',
  '저녁': 'Dinner',
  // 찬범 추천 설정 값
  '제한 없음': 'No restrictions',
  '채식': 'Vegetarian',
  '비건': 'Vegan',
  '순한 맛': 'Mild',
  '보통': 'Medium',
  '매운 맛': 'Spicy',
  '초보': 'Beginner',
  '익숙함': 'Experienced',
  '쉬움': 'Easy',
  // 식재료·설문 연결(team_context_mapper.dart)에서 쓰는 값
  '수량 미입력': 'Amount not entered',
  '상관없음': 'No preference',
  '어려움': 'Hard',
  // 기본·예시 재료 이름
  '소금': 'Salt',
  '당근': 'Carrot',
  '설탕': 'Sugar',
  '무': 'Radish',
  '달걀': 'Egg',
  '밥': 'Rice',
  '양파': 'Onion',
  '두부': 'Tofu',
  '식용유': 'Cooking oil',
  '물': 'Water',
  '4개': '4',
  '2공기': '2 bowls',
  '1개': '1',
  '1모': '1 block',
  '오늘도 맛있는 자취생활!': 'Another tasty day of cooking for one!',
  // 2026-12-03 새 기본 재료·메인 재료 22개·자주 나오는 부재료 (영어 태블릿 데모)
  '간장': 'Soy sauce',
  '후추': 'Black pepper',
  '돼지고기': 'Pork',
  '삼겹살': 'Pork belly',
  '소고기': 'Beef',
  '닭고기': 'Chicken',
  '닭가슴살': 'Chicken breast',
  '냉동 새우': 'Frozen shrimp',
  '오징어': 'Squid',
  '고등어': 'Mackerel',
  '참치캔': 'Canned tuna',
  '어묵': 'Fish cake',
  '냉동만두': 'Frozen dumplings',
  '햄': 'Ham',
  '김치': 'Kimchi',
  '라면': 'Ramen',
  '파스타면': 'Pasta',
  '소면': 'Thin noodles',
  '떡볶이 떡': 'Rice cakes',
  '감자': 'Potato',
  '애호박': 'Zucchini',
  '새송이버섯': 'King oyster mushroom',
  '대파': 'Green onion',
  '마늘': 'Garlic',
  '다진 마늘': 'Minced garlic',
  '고추장': 'Gochujang',
  '된장': 'Doenjang',
  '고춧가루': 'Chili flakes',
  '참기름': 'Sesame oil',
  '국간장': 'Soup soy sauce',
  '깨': 'Sesame seeds',
};
