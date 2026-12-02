import 'package:cooking/app.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'package:cooking/core/validators.dart';
import 'package:cooking/features/settings/settings_page.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fakes.dart';

/// 설정 화면에서 언어를 바꾸면 앱 전체 글자가 바뀌고, 고른 언어가 기기에 저장된다.
void main() {
  tearDown(() => appLocale.value = const Locale('ko'));

  Future<void> pumpFrames(WidgetTester tester) async {
    // 마이페이지는 테스트에서 계속 움직여 pumpAndSettle이 끝나지 않으므로 몇 프레임만 넘긴다.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('마이페이지 설정에서 English를 고르면 화면이 영어로 바뀐다', (tester) async {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    SharedPreferences.setMockInitialValues({});

    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MyApp(authRepository: auth, postRepository: FakePostRepository()),
    );
    await tester.pumpAndSettle();
    expect(find.text('나의 식재료'), findsOneWidget);

    await tester.tap(find.text('마이페이지'));
    await pumpFrames(tester);
    await tester.tap(find.byTooltip('설정'));
    await pumpFrames(tester);
    expect(find.byType(SettingsPage), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-en')));
    await pumpFrames(tester);

    // 설정 화면과 그 뒤의 하단 탭이 상태를 잃지 않고 영어로 다시 그려진다.
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('app.locale.v1'),
      'en',
    );

    await tester.pageBack();
    await pumpFrames(tester);
    expect(find.text('My page'), findsWidgets);
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Community'), findsOneWidget);

    await tester.tap(find.text('Ingredients'));
    await pumpFrames(tester);
    expect(find.text('My ingredients'), findsOneWidget);
    // 저장된 기본 재료 이름은 한국어 그대로 두고 화면에서만 번역한다.
    expect(find.text('Salt'), findsWidgets);
  });

  testWidgets('설정에서 로그아웃을 확인하면 로그인 화면으로 돌아간다', (tester) async {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    SharedPreferences.setMockInitialValues({});

    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MyApp(
        authRepository: auth,
        postRepository: FakePostRepository(),
        initialTab: HomeTab.myPage,
      ),
    );
    await pumpFrames(tester);
    await tester.tap(find.byTooltip('설정'));
    await pumpFrames(tester);
    expect(find.text('${testUser.displayName}님으로 로그인 중'), findsOneWidget);

    // 취소하면 설정 화면에 그대로 남는다.
    await tester.tap(find.byKey(const Key('settings-logout')));
    await pumpFrames(tester);
    expect(find.text('로그아웃할까요?'), findsOneWidget);
    await tester.tap(find.text('취소'));
    await pumpFrames(tester);
    expect(find.byType(SettingsPage), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings-logout')));
    await pumpFrames(tester);
    await tester.tap(find.byKey(const Key('settings-logout-confirm')));
    await pumpFrames(tester);
    expect(find.byType(SettingsPage), findsNothing);
    expect(find.byKey(const Key('auth-submit')), findsOneWidget);
  });

  test('검증 문구도 고른 언어를 따른다', () {
    expect(Validators.email(''), '이메일을 입력해 주세요.');
    expect(Validators.title(''), '제목을 입력해 주세요.');
    appLocale.value = const Locale('en');
    expect(Validators.email(''), 'Please enter your email.');
    expect(Validators.title(''), 'Title is required.');
    expect(trValue('비건'), 'Vegan');
    expect(trValue('직접 쓴 재료'), '직접 쓴 재료');
  });
}
