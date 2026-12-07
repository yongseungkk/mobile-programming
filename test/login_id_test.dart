// 아이디·비밀번호 가입 (2026-12-02). 아이디는 내부에서 <아이디>@cooking.demo 이메일로 바꿔 쓴다.
import 'package:cooking/app.dart';
import 'package:cooking/features/auth/login_id.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fakes.dart';

void main() {
  group('아이디 → 내부 이메일', () {
    test('대소문자·앞뒤 공백을 정리해 같은 아이디는 같은 이메일이 된다', () {
      expect(loginIdToEmail(' Dowon_01 '), 'dowon_01@cooking.demo');
      expect(loginIdToEmail('dowon_01'), 'dowon_01@cooking.demo');
    });
    test('@가 있으면 이메일로 그대로 쓴다', () {
      expect(loginIdToEmail(' cook@example.com '), 'cook@example.com');
    });
    test('규칙에 맞지 않는 아이디는 null', () {
      expect(loginIdToEmail('abc'), isNull); // 4자 미만
      expect(loginIdToEmail('a' * 21), isNull); // 20자 초과
      expect(loginIdToEmail('도원이다'), isNull); // 한글
      expect(loginIdToEmail('do won'), isNull); // 공백
      expect(loginIdToEmail('do-won'), isNull); // 허용 안 된 기호
    });
    test('화면에는 아이디만 보인다', () {
      expect(displayLoginId('dowon_01@cooking.demo'), 'dowon_01');
      expect(displayLoginId('cook@example.com'), 'cook@example.com');
    });
    test('입력 검사 문구', () {
      expect(validateLoginId(''), tr.validateIdRequired);
      expect(validateLoginId('ab'), tr.validateIdInvalid);
      expect(validateLoginId('dowon_01'), isNull);
      expect(validateLoginId('not-an-email@'), tr.validateEmailInvalid);
    });
  });

  group('로그인 화면', () {
    late FakeAuthRepository auth;
    setUp(() {
      final original = SharedPreferencesAsyncPlatform.instance;
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
      SharedPreferences.setMockInitialValues({});
      auth = FakeAuthRepository();
      addTearDown(auth.changes.close);
    });

    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(
        MyApp(
          authRepository: auth,
          postRepository: FakePostRepository(),
          initialTab: HomeTab.community,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('아이디로 로그인하면 내부 이메일로 바꿔 보낸다', (tester) async {
      await open(tester);
      await tester.enterText(find.byKey(const Key('email')), 'Dowon_01');
      await tester.enterText(find.byKey(const Key('password')), 'password123');
      await tester.tap(find.byKey(const Key('auth-submit')));
      await tester.pumpAndSettle();
      expect(auth.lastEmail, 'dowon_01@cooking.demo');
    });

    Future<void> signupWith(WidgetTester tester, String id) async {
      // 2026-12-07 디자인: 카드가 길어져 [회원가입] 버튼이 화면 아래에 있다.
      await tester.ensureVisible(find.byKey(const Key('auth-mode')));
      await tester.tap(find.byKey(const Key('auth-mode')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('display-name')), '도원');
      await tester.enterText(find.byKey(const Key('email')), id);
      await tester.enterText(find.byKey(const Key('password')), 'password123');
      await tester.enterText(
        find.byKey(const Key('password-confirm')),
        'password123',
      );
      await tester.ensureVisible(find.byKey(const Key('auth-submit')));
      await tester.tap(find.byKey(const Key('auth-submit')));
      await tester.pumpAndSettle();
    }

    testWidgets('이미 있는 아이디로 가입하면 아이디 중복으로 안내한다', (tester) async {
      auth.confirmEmail = false;
      auth.signupError = tr.errUserExists;
      await open(tester);
      await signupWith(tester, 'dowon_01');
      expect(find.text(tr.authIdTaken), findsOneWidget);
    });

    testWidgets('아이디 가입인데 서버가 메일 확인을 요구하면 확인 메일 화면 대신 안내한다', (
      tester,
    ) async {
      auth.confirmEmail = true;
      await open(tester);
      await signupWith(tester, 'dowon_01');
      expect(find.text(tr.authIdNeedsNoConfirm), findsOneWidget);
    });

    testWidgets('가입 화면에 비밀번호는 찾을 수 없다고 알린다', (tester) async {
      await open(tester);
      await tester.ensureVisible(find.byKey(const Key('auth-mode')));
      await tester.tap(find.byKey(const Key('auth-mode')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(tr.authPasswordNoRecovery));
      expect(find.text(tr.authPasswordNoRecovery), findsOneWidget);
    });

    testWidgets('아이디 기억하기를 켜고 로그인하면 다음에 아이디가 채워져 있다', (tester) async {
      await open(tester);
      await tester.enterText(find.byKey(const Key('email')), 'dowon_01');
      await tester.enterText(find.byKey(const Key('password')), 'password123');
      await tester.tap(find.byKey(const Key('remember-id')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('auth-submit')));
      await tester.pumpAndSettle();

      // 로그아웃 후 다시 연 로그인 화면
      auth.setUser(null);
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      final field = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('email')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller!.text, 'dowon_01');
    });
  });
}
