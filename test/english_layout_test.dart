// 영어로 시작하는 데모 태블릿 대비: 12-07 새 디자인의 모든 탭을 영어로 띄워
// 글자 넘침(overflow)·오류가 없는지 본다. 태블릿 가로·세로, 휴대폰 크기 (2026-12-07).
import 'package:cooking/app.dart';
import 'package:cooking/core/app_theme.dart';
import 'package:cooking/features/auth/auth_page.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'package:cooking/features/my_page/food_survey_screen.dart';
import 'package:cooking/features/my_page/my_page.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fakes.dart';
import 'support/settle.dart';

class _MemoryMyPage implements MyPageRepository {
  MyPageData data = MyPageData(
    survey: FoodSurvey(
      cookingSkill: 3,
      homeMeals: const [HomeMeal.dinner],
      budgetPerWeekKrw: 30000,
      allergens: const ['대두'],
    ),
  );
  @override
  Future<MyPageData> load() async => data;
  @override
  Future<void> save(MyPageData next) async => data = next;
}

const _sizes = {
  '태블릿 가로': Size(1280, 800),
  '태블릿 세로': Size(800, 1280),
  '휴대폰': Size(360, 780),
  // 데모 태블릿 Lenovo Tab M8(1280×800 화면)을 앱이 쓰는 크기로 셈한 값(약 1.33배)
  'Tab M8 가로': Size(960, 600),
  'Tab M8 세로': Size(600, 960),
  // 실제 데모 태블릿 Lenovo TB301FU(800×1280, 240dpi = 1.5배)에서 상태바·내비게이션 바를 뺀 앱 크기 (2026-12-08 adb 확인)
  'TB301FU 가로': Size(853, 488),
  'TB301FU 세로': Size(533, 797),
};

void main() {
  setUp(() {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    SharedPreferences.setMockInitialValues({});
    appLocale.value = const Locale('en');
  });
  tearDown(() => appLocale.value = const Locale('ko'));

  void useSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  MaterialApp app(Widget home) => MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: supportedAppLocales,
    locale: const Locale('en'),
    home: home,
  );

  Future<void> openTab(WidgetTester tester, String label) async {
    // 넓으면 왼쪽 메뉴, 좁으면 아래 탭. 어느 쪽이든 마지막에 그려진 같은 이름을 누른다.
    await tester.tap(find.text(label).last);
    await settleWithRealAsync(tester);
  }

  for (final entry in _sizes.entries) {
    testWidgets('영어 · ${entry.key}: 모든 탭과 식단 화면이 넘치지 않는다', (tester) async {
      useSize(tester, entry.value);
      final auth = FakeAuthRepository(user: testUser);
      addTearDown(auth.changes.close);
      await tester.pumpWidget(
        app(
          HomeShell(
            user: testUser,
            authRepository: auth,
            postRepository: FakePostRepository()..seed(),
            myPageRepository: _MemoryMyPage(),
          ),
        ),
      );
      await settleWithRealAsync(tester);
      expect(tester.takeException(), isNull, reason: 'Ingredients');
      expect(find.text(tr.navIngredients), findsWidgets);

      await openTab(tester, tr.navRecommend);
      expect(tester.takeException(), isNull, reason: 'Meal ideas');
      // 2026-12-08 실기기(TB301FU 853×488): 메뉴를 뺀 실제 폭이 좁은데도 2단으로 나눠
      // "Ser/ves/1"이 세 줄로 쪼개지고 버튼 글자가 잘림 → 화면이 실제로 받은 폭으로 1단/2단을 정한다.
      expect(tester.getSize(find.text(tr.recServings(1))).height, lessThan(30), reason: 'Serves 1 한 줄');
      expect(tester.getSize(find.byKey(const Key('recommend-button'))).width, greaterThanOrEqualTo(200), reason: '추천 버튼 폭');
      // 카드가 좁아져도 인원수 버튼을 누르고 값을 읽을 수 있어야 한다.
      await tester.ensureVisible(find.byTooltip(tr.recMore));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(tr.recMore));
      await settleWithRealAsync(tester);
      expect(find.text(tr.recServings(2)), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '인원수 늘리기');
      await tester.tap(find.byTooltip(tr.recFewer));
      await settleWithRealAsync(tester);
      expect(find.text(tr.recServings(1)), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '인원수 줄이기');
      await tester.ensureVisible(find.byKey(const Key('mode-meal-plan')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mode-meal-plan')));
      await settleWithRealAsync(tester);
      expect(tester.takeException(), isNull, reason: 'This week');
      // 대두 알레르기라 두부는 숨겨지고, 메인 재료 이름이 영어로 보인다.
      expect(find.text(tr.planMainsTitle), findsOneWidget);
      expect(find.textContaining('돼지고기'), findsNothing);

      await openTab(tester, tr.navCommunity);
      expect(tester.takeException(), isNull, reason: 'Community');
      // 표(제목·작성자·날짜·좋아요)는 목록이 실제로 받은 폭이 넉넉할 때만. TB301FU 가로에서 제목이 잘리고
      // 댓글 수와 작성자가 "1이경환"처럼 붙어 보였음 (2026-12-08) → 좁으면 한 줄짜리 목록.
      expect(find.text(tr.communityColAuthor), entry.value.width >= 1280 ? findsOneWidget : findsNothing, reason: '표/목록');

      await openTab(tester, tr.navMyPage);
      expect(tester.takeException(), isNull, reason: 'My page');
    });

    testWidgets('영어 · ${entry.key}: 로그인·가입·설문 화면이 넘치지 않는다', (tester) async {
      useSize(tester, entry.value);
      final auth = FakeAuthRepository();
      addTearDown(auth.changes.close);
      await tester.pumpWidget(app(AuthPage(repository: auth)));
      await settleWithRealAsync(tester);
      expect(tester.takeException(), isNull, reason: 'Log in');
      // 로그인 화면의 "No account yet?"도 한 줄(휴대폰에서 3줄로 쪼개졌던 것, 2026-12-07 웹 확인).
      expect(
        tester.getSize(find.text(tr.authNoAccount)).height,
        lessThan(30),
        reason: 'No account yet? 한 줄',
      );

      // 가입 화면: 버튼 글자가 줄바꿈 없이 한 줄로 보여야 한다(휴대폰에서 "Ca/nce/l"로 쪼개졌던 것, 2026-12-07 웹 확인).
      await tester.ensureVisible(find.byKey(const Key('auth-mode')));
      await tester.tap(find.byKey(const Key('auth-mode')));
      await settleWithRealAsync(tester);
      expect(tester.takeException(), isNull, reason: 'Sign up');
      final cancel = find.descendant(
        of: find.byKey(const Key('auth-mode')),
        matching: find.text(tr.commonCancel),
      );
      final create = find.descendant(
        of: find.byKey(const Key('auth-submit')),
        matching: find.text(tr.authCreateAccount),
      );
      expect(tester.getSize(cancel).height, lessThan(30), reason: 'Cancel 한 줄');
      // 휴대폰처럼 좁으면 [Create account] 위, [Cancel] 아래로 쌓인다. 넓으면 나란히.
      // (테스트 글꼴은 글자가 실제보다 넓어서 'Create account' 줄 수는 웹 화면으로 확인)
      final stacked =
          tester.getTopLeft(cancel).dy > tester.getBottomLeft(create).dy;
      expect(stacked, entry.value.width < 500, reason: '좁으면 쌓기');

      await tester.pumpWidget(
        app(
          FoodSurveyScreen(
            initial: null,
            onSave: (_) async {},
            mandatory: true,
          ),
        ),
      );
      await settleWithRealAsync(tester);
      expect(tester.takeException(), isNull, reason: 'Survey');
      expect(find.text(tr.surveyRequiredIntro), findsOneWidget);
    });
  }
}
