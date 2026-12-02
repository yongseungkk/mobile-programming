import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cooking/app.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'support/fakes.dart';

void main() {
  late FakeAuthRepository auth;
  late FakePostRepository posts;
  setUp(() {
    auth = FakeAuthRepository(user: testUser);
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

  testWidgets('Android back from detail returns to community', (tester) async {
    posts.seed();
    await open(tester);
    await tester.tap(find.text('두부로 만든 한 끼'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('우리의 부엌'), findsOneWidget);
    expect(find.text('요리 이야기'), findsNothing);
  });
  testWidgets(
    'Android back honors dirty editor and closes only the discard dialog',
    (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('new-post')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('post-title')), '저장 전 제목');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('작성을 그만둘까요?'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('작성을 그만둘까요?'), findsNothing);
      expect(find.text('저장 전 제목'), findsOneWidget);
    },
  );
  testWidgets(
    'transient auth stream errors preserve drafts but explicit logout clears them',
    (tester) async {
      await open(tester);
      await tester.tap(find.byKey(const Key('new-post')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('post-title')),
        '네트워크 오류에도 남는 제목',
      );
      auth.changes.addError(Exception('temporary refresh network error'));
      await tester.pumpAndSettle();
      expect(find.text('네트워크 오류에도 남는 제목'), findsOneWidget);
      expect(find.byKey(const Key('auth-submit')), findsNothing);
      auth.setUser(null);
      await tester.pumpAndSettle();
      expect(find.text('네트워크 오류에도 남는 제목'), findsNothing);
      expect(find.byKey(const Key('auth-submit')), findsOneWidget);
    },
  );
  testWidgets('retry of a failed refresh replaces the stale first page', (
    tester,
  ) async {
    posts.seed();
    await open(tester);
    posts.listError = '새로고침 실패';
    final refreshed = tester
        .state<RefreshIndicatorState>(find.byType(RefreshIndicator))
        .show();
    await tester.pumpAndSettle();
    await refreshed;
    await tester.pumpAndSettle();
    // 하단 탭 막대 때문에 화면이 짧아져 목록 끝의 오류 안내를 보려면 먼저 내려야 한다.
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('새로고침 실패'), findsOneWidget);
    posts.listError = null;
    posts.posts.clear();
    posts.seed(title: '새로 올라온 한 끼');
    await tester.tap(find.byKey(const Key('retry-posts')));
    await tester.pumpAndSettle();
    expect(find.text('새로 올라온 한 끼'), findsOneWidget);
    expect(find.text('두부로 만든 한 끼'), findsNothing);
  });
}
