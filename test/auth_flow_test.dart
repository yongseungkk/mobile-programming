import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cooking/app.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'support/fakes.dart';

void main() {
  late FakeAuthRepository auth;
  late FakePostRepository posts;
  setUp(() {
    auth = FakeAuthRepository();
    posts = FakePostRepository();
  });
  tearDown(() async {
    await auth.changes.close();
  });
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MyApp(
        authRepository: auth,
        postRepository: posts,
        initialTab: HomeTab.community,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> credentials(WidgetTester tester) async {
    await tester.enterText(find.byKey(const Key('email')), 'cook@example.com');
    await tester.enterText(find.byKey(const Key('password')), 'password123');
  }

  testWidgets('empty form rejects submit without attempting login', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pump();
    // 2026-12-02 아이디 가입으로 바뀌어 첫 칸 안내가 아이디로 바뀜.
    expect(find.text('아이디를 입력해 주세요.'), findsOneWidget);
    expect(auth.loginCalls, 0);
  });
  testWidgets('login failure is visible and retry signs in', (tester) async {
    auth.loginError = '아이디(또는 이메일)와 비밀번호를 확인해 주세요.';
    await open(tester);
    await credentials(tester);
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.text('아이디(또는 이메일)와 비밀번호를 확인해 주세요.'), findsOneWidget);
    auth.loginError = null;
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.text('우리의 부엌'), findsOneWidget);
  });
  testWidgets(
    'confirmation-required signup stays signed out and offers login',
    (tester) async {
      await open(tester);
      // 2026-12-07 디자인: 카드가 길어져 [회원가입] 버튼이 화면 아래에 있다.
      await tester.ensureVisible(find.byKey(const Key('auth-mode')));
      await tester.tap(find.byKey(const Key('auth-mode')));
      await tester.pumpAndSettle();
      await credentials(tester);
      await tester.enterText(find.byKey(const Key('display-name')), '도원');
      await tester.enterText(
        find.byKey(const Key('password-confirm')),
        'password123',
      );
      await tester.ensureVisible(find.byKey(const Key('auth-submit')));
      await tester.tap(find.byKey(const Key('auth-submit')));
      await tester.pumpAndSettle();
      expect(find.text('인증 메일을 확인해 주세요'), findsOneWidget);
      expect(find.text('우리의 부엌'), findsNothing);
      expect(auth.currentUser, isNull);
    },
  );
  testWidgets('busy login cannot be submitted twice', (tester) async {
    auth.loginWait = Completer<void>();
    await open(tester);
    await credentials(tester);
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pump();
    expect(auth.loginCalls, 1);
    auth.loginWait!.complete();
    await tester.pumpAndSettle();
    expect(find.text('우리의 부엌'), findsOneWidget);
  });
  testWidgets('expired session removes an open detail route', (tester) async {
    auth.setUser(testUser);
    posts.seed();
    await open(tester);
    await tester.tap(find.text('두부로 만든 한 끼'));
    await tester.pumpAndSettle();
    auth.setUser(null);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-submit')), findsOneWidget);
    expect(find.text('두부로 만든 한 끼'), findsNothing);
    expect(find.text('수정'), findsNothing);
  });
  testWidgets('signup scrolls on narrow screens with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester);
    await tester.ensureVisible(find.byKey(const Key('auth-mode')));
    await tester.tap(find.byKey(const Key('auth-mode')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('display-name')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('auth-submit')));
    expect(tester.takeException(), isNull);
  });
}
