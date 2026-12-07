import 'package:cooking/app.dart';
import 'package:cooking/features/community/post.dart';
import 'package:cooking/features/community/saved_posts_page.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'package:cooking/features/my_page/my_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fakes.dart';
import 'support/settle.dart';

class _MemoryMyPageRepository implements MyPageRepository {
  MyPageData data = MyPageData();
  @override
  Future<MyPageData> load() async => data;
  @override
  Future<void> save(MyPageData next) async => data = next;
}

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

  Future<void> openPost(WidgetTester tester) async {
    posts.seed(owner: 'user-b');
    await tester.pumpWidget(
      MyApp(
        authRepository: auth,
        postRepository: posts,
        initialTab: HomeTab.community,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('두부로 만든 한 끼'));
    await tester.pumpAndSettle();
  }

  testWidgets('좋아요를 누르면 숫자가 오르고 다시 누르면 내려간다', (tester) async {
    await openPost(tester);
    expect(find.text('좋아요 0'), findsOneWidget);
    // 남의 글에는 '이웃의 한 끼' 표시
    expect(find.text('이웃의 한 끼'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('post-like')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('post-like')));
    await tester.pumpAndSettle();
    expect(find.text('좋아요 1'), findsOneWidget);
    expect(posts.liked, {'post-a'});
    await tester.tap(find.byKey(const Key('post-like')));
    await tester.pumpAndSettle();
    expect(find.text('좋아요 0'), findsOneWidget);
    expect(posts.liked, isEmpty);
  });

  testWidgets('즐겨찾기를 누르면 담기고 안내가 뜬다', (tester) async {
    await openPost(tester);
    await tester.tap(find.byKey(const Key('post-bookmark')));
    await tester.pumpAndSettle();
    expect(posts.bookmarks, ['post-a']);
    expect(find.text('즐겨찾기에 담았어요.'), findsOneWidget);
    expect(find.byTooltip('즐겨찾기 해제'), findsOneWidget);
  });

  testWidgets('댓글을 쓰고, 내 댓글만 확인 후 지울 수 있다', (tester) async {
    posts.commentList.add(
      PostComment(
        id: 'other',
        postId: 'post-a',
        userId: 'user-b',
        authorName: '이웃',
        body: '맛있겠어요',
        createdAt: DateTime.utc(2026, 11, 16),
      ),
    );
    await openPost(tester);
    expect(find.text('댓글 1'), findsOneWidget);
    // 남의 댓글에는 삭제 버튼이 없다.
    expect(find.byKey(const Key('comment-delete-other')), findsNothing);

    // 빈 댓글은 보내지 않는다.
    await tester.ensureVisible(find.byKey(const Key('comment-send')));
    // 2026-12-07 디자인: 글 화면이 길어져 스크롤 뒤 다시 그려야 버튼 위치가 맞다.
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('comment-send')));
    await tester.pumpAndSettle();
    expect(posts.commentList.length, 1);
    // 오류 문구가 잘리지 않고 한 줄로 따로 보인다.
    expect(find.byKey(const Key('comment-error')), findsOneWidget);
    expect(find.text('댓글을 입력해 주세요.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('comment-input')),
      ' 저도 해 볼게요 ',
    );
    await tester.tap(find.byKey(const Key('comment-send')));
    await tester.pumpAndSettle();
    expect(find.text('댓글 2'), findsOneWidget);
    expect(find.text('저도 해 볼게요'), findsOneWidget);

    final mine = find.byKey(const Key('comment-delete-comment-1'));
    await tester.ensureVisible(mine);
    await tester.tap(mine);
    await tester.pumpAndSettle();
    expect(find.text('댓글을 지울까요?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('comment-delete-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('저도 해 볼게요'), findsNothing);
    expect(find.text('댓글 1'), findsOneWidget);
  });

  test('사진 형식은 파일 앞부분으로 알아낸다', () {
    expect(PostImage.detectExtension([0xFF, 0xD8, 0xFF, 0xE0]), 'jpg');
    expect(
      PostImage.detectExtension([0x89, 0x50, 0x4E, 0x47, 13, 10, 26, 10]),
      'png',
    );
    expect(PostImage.detectExtension('RIFF....WEBPVP8 '.codeUnits), 'webp');
    expect(PostImage.detectExtension('GIF89a'.codeUnits), isNull);
  });

  testWidgets('마이페이지 이름은 계정 이름이고, 바꾸면 계정 이름도 바뀐다', (tester) async {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    SharedPreferences.setMockInitialValues({});

    posts.seed();
    posts.bookmarks.add('post-a');
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: const [Locale('ko'), Locale('en')],
        locale: const Locale('ko'),
        home: HomeShell(
          user: testUser,
          authRepository: auth,
          postRepository: posts,
          myPageRepository: _MemoryMyPageRepository(),
          initialTab: HomeTab.myPage,
        ),
      ),
    );
    await settleWithRealAsync(tester);

    // 기본 닉네임(자취요리왕) 대신 계정 이름이 보인다.
    expect(find.text(testUser.displayName), findsOneWidget);
    expect(find.text('자취요리왕'), findsNothing);
    // 즐겨찾기한 글 = 1, 내가 쓴 글 = 1
    expect(find.text('1'), findsNWidgets(2));

    await tester.tap(find.text('프로필 수정'));
    await settleWithRealAsync(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, testUser.displayName),
      '새이름',
    );
    await tester.tap(find.text('프로필 저장'));
    await settleWithRealAsync(tester);
    expect(auth.renameCalls, 1);
    expect(auth.currentUser!.displayName, '새이름');
    expect(find.text('새이름'), findsOneWidget);

    // 즐겨찾기한 글을 누르면 즐겨찾기 목록이 열린다.
    // 2026-12-07 디자인: 숫자 칸이 계정·취향 카드 아래로 내려가 화면 밖에 있을 수 있다.
    await tester.ensureVisible(find.text('즐겨찾기한 글'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('즐겨찾기한 글'));
    await settleWithRealAsync(tester);
    expect(find.byType(SavedPostsPage), findsOneWidget);
    expect(find.text('두부로 만든 한 끼'), findsOneWidget);
  });
}
