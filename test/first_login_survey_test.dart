// 첫 로그인 때 설문이 비어 있으면 설문 화면을 바로 띄운다 (2026-12-02).
import 'package:cooking/app.dart';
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

class _MemoryMyPageRepository implements MyPageRepository {
  _MemoryMyPageRepository(this.data);
  MyPageData data;
  bool fail = false;
  @override
  Future<MyPageData> load() async {
    if (fail) throw StateError('offline');
    return data;
  }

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
    MyPageRepository myPage, {
    bool ask = true,
  }) async {
    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        locale: const Locale('ko'),
        home: HomeShell(
          user: testUser,
          authRepository: auth,
          postRepository: FakePostRepository(),
          myPageRepository: myPage,
          askSurveyOnFirstLogin: ask,
        ),
      ),
    );
    await settleWithRealAsync(tester);
  }

  testWidgets('설문이 비어 있으면 홈 위에 설문 화면을 띄운다', (tester) async {
    await openHome(tester, _MemoryMyPageRepository(const MyPageData()));
    expect(find.byType(FoodSurveyScreen), findsOneWidget);
  });

  // 2026-12-02 도원 결정: 첫 로그인 설문은 필수. 건너뛸 수 없다.
  testWidgets('필수: 뒤로 버튼이 없고, 시스템 뒤로가기로도 닫히지 않는다', (tester) async {
    await openHome(tester, _MemoryMyPageRepository(const MyPageData()));
    expect(find.byType(FoodSurveyScreen), findsOneWidget);
    final backLabel = MaterialLocalizations.of(
      tester.element(find.byType(FoodSurveyScreen)),
    ).backButtonTooltip;
    expect(find.byTooltip(backLabel), findsNothing);
    expect(find.text(tr.surveyRequiredIntro), findsOneWidget);

    // 안드로이드 뒤로가기와 같은 동작.
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    await navigator.maybePop();
    await settleWithRealAsync(tester);
    expect(find.byType(FoodSurveyScreen), findsOneWidget);
  });

  testWidgets('저장하지 않고 앱을 다시 열면 설문이 다시 뜬다', (tester) async {
    final repo = _MemoryMyPageRepository(const MyPageData());
    await openHome(tester, repo);
    expect(find.byType(FoodSurveyScreen), findsOneWidget);

    // 앱을 다시 연 것처럼 홈을 새로 만든다.
    await tester.pumpWidget(const SizedBox());
    await openHome(tester, repo);
    expect(find.byType(FoodSurveyScreen), findsOneWidget);
  });

  testWidgets('답 없이 저장하면 막히고, 답하고 저장하면 닫히며 다시 열어도 안 뜬다', (
    tester,
  ) async {
    final repo = _MemoryMyPageRepository(const MyPageData());
    await openHome(tester, repo);

    await tester.tap(find.text(tr.surveySave));
    await settleWithRealAsync(tester);
    expect(find.text(tr.surveyNeedAnswer), findsOneWidget);
    expect(find.byType(FoodSurveyScreen), findsOneWidget);

    final cuisine = find.text(trValue(Cuisine.values.first.label));
    await tester.ensureVisible(cuisine);
    await tester.pump();
    await tester.tap(cuisine);
    await tester.pump();
    await tester.tap(find.text(tr.surveySave));
    await settleWithRealAsync(tester);
    expect(find.byType(FoodSurveyScreen), findsNothing);
    expect(repo.data.survey?.isEmpty, isFalse);

    await tester.pumpWidget(const SizedBox());
    await openHome(tester, repo);
    expect(find.byType(FoodSurveyScreen), findsNothing);
  });

  testWidgets('마이페이지에서 여는 설문은 지금처럼 뒤로 갈 수 있다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) =>
                    FoodSurveyScreen(initial: null, onSave: (_) async {}),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final backLabel = MaterialLocalizations.of(
      tester.element(find.byType(FoodSurveyScreen)),
    ).backButtonTooltip;
    expect(find.byTooltip(backLabel), findsOneWidget);
    expect(find.text(tr.surveyRequiredIntro), findsNothing);
  });

  testWidgets('설문 답이 이미 있으면 띄우지 않는다', (tester) async {
    await openHome(
      tester,
      _MemoryMyPageRepository(MyPageData(survey: FoodSurvey(cookingSkill: 3))),
    );
    expect(find.byType(FoodSurveyScreen), findsNothing);
  });

  testWidgets('마이페이지를 못 불러오면 띄우지 않는다', (tester) async {
    await openHome(
      tester,
      _MemoryMyPageRepository(const MyPageData())..fail = true,
    );
    expect(find.byType(FoodSurveyScreen), findsNothing);
  });

  testWidgets('기능을 끄면(기본값) 띄우지 않는다', (tester) async {
    await openHome(tester, _MemoryMyPageRepository(const MyPageData()), ask: false);
    expect(find.byType(FoodSurveyScreen), findsNothing);
  });
}
