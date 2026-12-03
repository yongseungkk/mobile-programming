// 언어를 고른 적이 없으면 영어로 시작한다 (2026-12-02, 데모 태블릿이 영어 기반).
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() => appLocale.value = const Locale('ko'));

  test('기본 시작 언어는 영어', () => expect(defaultLocaleCode, 'en'));

  test('고른 언어가 없으면 영어로 시작한다', () async {
    SharedPreferences.setMockInitialValues({});
    await loadSavedLocale();
    expect(appLocale.value, const Locale('en'));
  });

  test('한국어를 고른 적이 있으면 한국어로 시작한다', () async {
    SharedPreferences.setMockInitialValues({'app.locale.v1': 'ko'});
    appLocale.value = const Locale('en');
    await loadSavedLocale();
    expect(appLocale.value, const Locale('ko'));
  });
}
