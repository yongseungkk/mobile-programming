// 일주일 식단 5단계: 만든 요리를 커뮤니티에 공유 (2026-12-03).
import 'package:cooking/app.dart';
import 'package:cooking/features/community/post_editor_page.dart';
import 'package:cooking/features/cooked/cooked.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import 'cooked_dish_test.dart' show MemoryCookedDishRepository;

const _recipe = Recipe(
  id: 'r1',
  title: '제육볶음',
  summary: '매콤한 돼지고기 볶음',
  reason: '',
  minutes: 20,
  servings: 1,
  difficulty: '초보',
  ingredients: [
    RecipeIngredient(name: '돼지고기', quantity: '300g'),
    RecipeIngredient(name: '양파', quantity: '1/2개'),
  ],
  steps: ['고기를 볶아요.', '양념을 넣어요.'],
  tips: [],
);

void main() {
  final day = DateTime(2026, 12, 3, 19);

  test('공유 글: 제목은 요리 이름, 본문은 요약·재료·순서', () {
    final dish = CookedDish.fromRecipe(_recipe, id: 'c1', cookedAt: day);
    final text = shareTextFor(dish);
    expect(text.title, tr.shareTitle('제육볶음'));
    expect(text.body, contains('매콤한 돼지고기 볶음'));
    expect(text.body, contains('- 돼지고기 300g'));
    expect(text.body, contains('- 양파 1/2개'));
    expect(text.body, contains('1. 고기를 볶아요.'));
    expect(text.body, contains('2. 양념을 넣어요.'));
  });

  test('공유 글은 글자 제한(제목 80자, 본문 5000자) 안으로 줄인다', () {
    final long = Recipe(
      id: 'r',
      title: '아' * 120,
      summary: '',
      reason: '',
      minutes: 10,
      servings: 1,
      difficulty: '초보',
      ingredients: const [RecipeIngredient(name: '물', quantity: '1컵')],
      steps: [for (var i = 0; i < 40; i++) '가' * 200],
      tips: const [],
    );
    final text = shareTextFor(
      CookedDish.fromRecipe(long, id: 'c', cookedAt: day),
    );
    expect(text.title.runes.length, lessThanOrEqualTo(80));
    expect(text.body.runes.length, lessThanOrEqualTo(5000));
  });

  test('공유한 글 번호를 기록에 남기고 저장한다', () async {
    final repo = MemoryCookedDishRepository();
    final c = CookedDishController(repo, clock: () => day);
    await c.load();
    await c.add(_recipe);
    final id = c.items.first.id;
    expect(await c.attachPost(id, 'post-1'), isNull);
    expect(c.items.first.postId, 'post-1');
    expect(repo.data!.items.first.postId, 'post-1');
  });

  testWidgets('공유 권유 → [공유하기] → 채워진 글쓰기 → 올리면 기록에 글 번호', (tester) async {
    final repo = MemoryCookedDishRepository();
    final c = CookedDishController(repo, clock: () => day);
    await c.load();
    await c.add(_recipe);
    final dish = c.items.first;
    final posts = FakePostRepository();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                offerShare(context, dish: dish, posts: posts, cooked: c),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    expect(find.text(tr.shareAsk), findsOneWidget);
    await tester.tap(find.text(tr.shareYes));
    await tester.pumpAndSettle();
    expect(find.byType(PostEditorPage), findsOneWidget);
    final title = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('post-title')),
        matching: find.byType(TextField),
      ),
    );
    expect(title.controller!.text, tr.shareTitle('제육볶음'));
    // 본문이 길어 버튼이 화면 아래에 있다.
    await tester.ensureVisible(find.byKey(const Key('save-post')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-post')));
    await tester.pumpAndSettle();
    expect(posts.posts.single.title, tr.shareTitle('제육볶음'));
    expect(c.items.first.postId, posts.posts.single.id);
  });

  testWidgets('공유 권유에서 [나중에]면 글쓰기를 열지 않는다', (tester) async {
    final repo = MemoryCookedDishRepository();
    final c = CookedDishController(repo, clock: () => day);
    await c.load();
    await c.add(_recipe);
    final posts = FakePostRepository();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => offerShare(
              context,
              dish: c.items.first,
              posts: posts,
              cooked: c,
            ),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tr.shareLater));
    await tester.pumpAndSettle();
    expect(find.byType(PostEditorPage), findsNothing);
    expect(posts.posts, isEmpty);
    expect(c.items.first.postId, isNull);
  });

  testWidgets('내가 만든 요리 목록: 공유한 요리는 표시, 안 한 요리는 [공유하기] 버튼', (tester) async {
    final repo = MemoryCookedDishRepository();
    final c = CookedDishController(repo, clock: () => day);
    await c.load();
    await c.add(_recipe);
    await c.add(const Recipe(
      id: 'r2', title: '두부조림', summary: '', reason: '', minutes: 15, servings: 1, difficulty: '초보',
      ingredients: [RecipeIngredient(name: '두부', quantity: '1모')], steps: ['졸여요.'], tips: [],
    ));
    final jeyuk = c.items.firstWhere((d) => d.title == '제육볶음');
    final tofu = c.items.firstWhere((d) => d.title == '두부조림');
    await c.attachPost(jeyuk.id, 'post-9');
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: supportedAppLocales,
      locale: const Locale('ko'),
      home: CookedDishesPage(controller: c, posts: FakePostRepository()),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining(tr.cookedShared), findsOneWidget);
    expect(find.byKey(Key('cooked-share-${jeyuk.id}')), findsNothing);
    await tester.tap(find.byKey(Key('cooked-share-${tofu.id}')));
    await tester.pumpAndSettle();
    expect(find.byType(PostEditorPage), findsOneWidget); // 목록에서는 묻지 않고 바로 글쓰기
  });
}
