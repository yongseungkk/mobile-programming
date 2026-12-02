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

  testWidgets('user can create, edit and confirm deletion of their post', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('new-post')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('post-title')), '맛있는 두부');
    await tester.enterText(find.byKey(const Key('post-body')), '두부를 구웠어요.');
    await tester.ensureVisible(find.byKey(const Key('save-post')));
    await tester.tap(find.byKey(const Key('save-post')));
    await tester.pumpAndSettle();
    expect(find.text('맛있는 두부'), findsOneWidget);
    await tester.tap(find.text('맛있는 두부'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-post')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('post-title')), '더 맛있는 두부');
    await tester.ensureVisible(find.byKey(const Key('save-post')));
    await tester.tap(find.byKey(const Key('save-post')));
    await tester.pumpAndSettle();
    expect(find.text('더 맛있는 두부'), findsOneWidget);
    await tester.tap(find.byKey(const Key('delete-post')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제하기'));
    await tester.pumpAndSettle();
    expect(find.text('더 맛있는 두부'), findsNothing);
    expect(find.text('첫 이야기를 들려주세요'), findsOneWidget);
  });
  testWidgets('another author never gets edit and delete controls', (
    tester,
  ) async {
    posts.seed(owner: 'user-b');
    await open(tester);
    await tester.tap(find.text('두부로 만든 한 끼'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit-post')), findsNothing);
    expect(find.byKey(const Key('delete-post')), findsNothing);
  });
  testWidgets('load failure can be retried without losing the session', (
    tester,
  ) async {
    posts.listError = '연결을 확인해 주세요.';
    await open(tester);
    expect(find.text('연결을 확인해 주세요.'), findsOneWidget);
    posts.listError = null;
    posts.seed();
    await tester.tap(find.byKey(const Key('retry-posts')));
    await tester.pumpAndSettle();
    expect(find.text('두부로 만든 한 끼'), findsOneWidget);
  });
  testWidgets('failed edit retains typed content for retry', (tester) async {
    posts.seed();
    await open(tester);
    await tester.tap(find.text('두부로 만든 한 끼'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-post')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('post-title')), '사라지면 안 되는 제목');
    posts.saveError = '저장하지 못했어요.';
    await tester.ensureVisible(find.byKey(const Key('save-post')));
    await tester.tap(find.byKey(const Key('save-post')));
    await tester.pumpAndSettle();
    expect(find.text('저장하지 못했어요.'), findsOneWidget);
    expect(find.text('사라지면 안 되는 제목'), findsOneWidget);
  });
  testWidgets('one busy submit creates only one post', (tester) async {
    posts.saveWait = Completer<void>();
    await open(tester);
    await tester.tap(find.byKey(const Key('new-post')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('post-title')), '제목');
    await tester.enterText(find.byKey(const Key('post-body')), '내용');
    await tester.ensureVisible(find.byKey(const Key('save-post')));
    await tester.tap(find.byKey(const Key('save-post')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('save-post')));
    await tester.tap(find.byKey(const Key('save-post')));
    await tester.pump();
    expect(posts.createCalls, 1);
    posts.saveWait!.complete();
    await tester.pumpAndSettle();
    expect(find.text('제목'), findsOneWidget);
  });
  testWidgets('pagination loads a subsequent page', (tester) async {
    for (var i = 0; i < 21; i++) {
      posts.seed(id: 'post-$i', title: '한 끼 $i');
    }
    await open(tester);
    expect(find.text('한 끼 20'), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const Key('load-more')),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('load-more')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('한 끼 20'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('한 끼 20'), findsOneWidget);
  });
}
