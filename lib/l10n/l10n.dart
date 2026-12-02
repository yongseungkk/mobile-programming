import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// 앱이 지원하는 언어. 첫 실행은 한국어.
const supportedAppLocales = [Locale('ko'), Locale('en')];

/// 지금 고른 언어. 설정 화면에서 바꾸면 앱 전체가 다시 그려진다.
final ValueNotifier<Locale> appLocale = ValueNotifier(const Locale('ko'));

/// 지금 언어의 문장 모음. 화면뿐 아니라 검증·오류 문구처럼 위젯 밖에서도 쓴다.
AppLocalizations get tr => lookupAppLocalizations(appLocale.value);

bool get isEnglish => appLocale.value.languageCode == 'en';

const _localeKey = 'app.locale.v1';

/// 앱 시작 때 저장한 언어를 불러온다. 실패하면 한국어로 둔다.
Future<void> loadSavedLocale() async {
  try {
    final code = (await SharedPreferences.getInstance()).getString(_localeKey);
    if (code == 'ko' || code == 'en') appLocale.value = Locale(code!);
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
};
