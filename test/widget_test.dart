// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:cooking/app.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'support/fakes.dart';

void main() {
  testWidgets('a restored session opens community immediately', (tester) async {
    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MyApp(
        authRepository: auth,
        postRepository: FakePostRepository(),
        initialTab: HomeTab.community,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('우리의 부엌'), findsOneWidget);
    expect(find.text('로그인'), findsNothing);
  });
}
