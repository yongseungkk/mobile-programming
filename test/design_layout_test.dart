// FreshPlate 디자인 적용 (2026-12-07, 용승 디자인 PDF). 앱 이름은 SolCook(솔쿡)으로 바꿈(도원, 2026-12-07).
// 넓은 화면(태블릿 가로)은 왼쪽 세로 메뉴, 좁은 화면은 아래 탭.
import 'package:cooking/app.dart';
import 'package:cooking/core/app_theme.dart';
import 'package:cooking/features/auth/auth_page.dart';
import 'package:cooking/features/community/community_page.dart';
import 'package:cooking/features/home/home_shell.dart';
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
  MyPageData data = MyPageData(survey: FoodSurvey(cookingSkill: 3));
  @override
  Future<MyPageData> load() async => data;
  @override
  Future<void> save(MyPageData next) async => data = next;
}

void main() {
  setUp(() {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> openHome(
    WidgetTester tester,
    Size size, {
    FakePostRepository? posts,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        locale: const Locale('en'),
        home: HomeShell(
          user: testUser,
          authRepository: auth,
          postRepository: posts ?? FakePostRepository(),
          myPageRepository: _MemoryMyPage(),
        ),
      ),
    );
    await settleWithRealAsync(tester);
  }

  testWidgets('가로: 글을 열어도 왼쪽 메뉴가 남고, 뒤로가기는 글만 닫는다', (tester) async {
    final posts = FakePostRepository()..seed();
    await openHome(tester, const Size(1280, 800), posts: posts);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('side-nav')),
        matching: find.text(tr.navCommunity),
      ),
    );
    await settleWithRealAsync(tester);
    await tester.tap(find.text('두부로 만든 한 끼'));
    await settleWithRealAsync(tester);
    expect(find.byKey(const Key('side-nav')), findsOneWidget);
    expect(find.byType(CommunityPage), findsNothing); // 글 화면이 위에 있다
    // 안드로이드 뒤로가기
    await tester.binding.handlePopRoute();
    await settleWithRealAsync(tester);
    expect(find.byType(CommunityPage), findsOneWidget);
    expect(find.byKey(const Key('side-nav')), findsOneWidget);
  });

  test('앱 이름과 기본 색이 디자인과 같다', () {
    appLocale.value = const Locale('en');
    expect(tr.appTitle, 'SolCook');
    appLocale.value = const Locale('ko');
    expect(tr.appTitle, 'SolCook');
    expect(AppTheme.light.colorScheme.primary, const Color(0xFF3F8159));
    expect(AppTheme.light.scaffoldBackgroundColor, const Color(0xFFF6F6F6));
  });

  testWidgets('태블릿 가로(1280×800): 왼쪽 세로 메뉴, 아래 탭 없음, 메뉴로 화면 이동', (
    tester,
  ) async {
    await openHome(tester, const Size(1280, 800));
    expect(find.byKey(const Key('side-nav')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('side-nav')),
        matching: find.text('SolCook'),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('side-nav')),
        matching: find.text(tr.navCommunity),
      ),
    );
    await settleWithRealAsync(tester);
    expect(find.byType(CommunityPage), findsOneWidget);
  });

  testWidgets('로그인: 가운데 카드, [아직 계정이 없나요?]+[회원가입], 가입은 [취소]+[계정 만들기]', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    appLocale.value = const Locale('en');
    final auth = FakeAuthRepository();
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        locale: const Locale('en'),
        home: AuthPage(repository: auth),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-card')), findsOneWidget);
    expect(find.text('SolCook'), findsOneWidget);
    expect(find.text(tr.authNoAccount), findsOneWidget);
    // 카드는 화면 가운데 근처에 있다.
    final card = tester.getRect(find.byKey(const Key('auth-card')));
    expect((card.center.dx - 640).abs(), lessThan(40));

    await tester.tap(find.byKey(const Key('auth-mode')));
    await tester.pumpAndSettle();
    expect(find.text(tr.authCreateAccount), findsOneWidget);
    expect(find.text(tr.commonCancel), findsOneWidget);
    await tester.ensureVisible(find.text(tr.commonCancel));
    await tester.tap(find.text(tr.commonCancel));
    await tester.pumpAndSettle();
    expect(find.text(tr.authNoAccount), findsOneWidget);
  });

  testWidgets('재료(가로): 오른쪽 [고른 재료] 칸에 체크한 재료, [메뉴 추천받기]로 추천 탭', (
    tester,
  ) async {
    await openHome(tester, const Size(1280, 800));
    final panel = find.byKey(const Key('selected-panel'));
    expect(panel, findsOneWidget);
    expect(
      find.descendant(of: panel, matching: find.text(tr.ingSelectedTitle)),
      findsOneWidget,
    );
    // 기본 양념은 처음에 체크돼 있지 않다 → 하나 체크하면 오른쪽 칸에 나온다.
    expect(
      find.descendant(of: panel, matching: find.text(tr.ingNoneSelected)),
      findsOneWidget,
    );
    await tester.tap(find.byType(CheckboxListTile).first);
    await settleWithRealAsync(tester);
    expect(
      find.descendant(of: panel, matching: find.text(tr.ingSelectedCount(1))),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: panel, matching: find.text(tr.ingGetRecipes)),
    );
    await settleWithRealAsync(tester);
    final rail = find.byKey(const Key('side-nav'));
    final selected = tester.widget<Semantics>(
      find
          .ancestor(
            of: find.descendant(of: rail, matching: find.text(tr.navRecommend)),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(selected.properties.selected, isTrue);
  });

  testWidgets('마이페이지(가로): 계정·취향 카드가 나란히, 아래 [로그아웃]이 로그아웃한다', (
    tester,
  ) async {
    final posts = FakePostRepository();
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    appLocale.value = const Locale('en');
    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        home: HomeShell(
          user: testUser,
          authRepository: auth,
          postRepository: posts,
          myPageRepository: _MemoryMyPage(),
          initialTab: HomeTab.myPage,
        ),
      ),
    );
    await settleWithRealAsync(tester);
    final account = find.byKey(const Key('my-account-card'));
    final prefs = find.byKey(const Key('my-preferences-card'));
    expect(account, findsOneWidget);
    expect(prefs, findsOneWidget);
    expect(
      tester.getRect(account).top,
      moreOrLessEquals(tester.getRect(prefs).top, epsilon: 1),
    );
    expect(
      find.descendant(of: prefs, matching: find.text(tr.myCookingLevel)),
      findsOneWidget,
    );
    final logout = find.byKey(const Key('my-logout'));
    await tester.ensureVisible(logout);
    await tester.pumpAndSettle();
    await tester.tap(logout);
    await settleWithRealAsync(tester);
    expect(auth.currentUser, isNull);
  });

  testWidgets('좁은 화면(400×800): 지금처럼 아래 탭', (tester) async {
    await openHome(tester, const Size(400, 800));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const Key('side-nav')), findsNothing);
    expect(find.byKey(const Key('selected-panel')), findsNothing);
  });
}
