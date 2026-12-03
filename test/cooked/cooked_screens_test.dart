// 4단계 화면: 레시피 아래 [오늘 이걸로 만들었어요], 마이페이지 "요리한 메뉴"·내가 만든 요리 목록 (2026-12-03).
import 'package:cooking/app.dart';
import 'package:cooking/features/cooked/cooked.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'package:cooking/features/my_page/my_page.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:cooking/features/recommendation/ui/recipe_detail_screen.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import '../support/fakes.dart';
import '../support/settle.dart';
import 'cooked_dish_test.dart' show MemoryCookedDishRepository;

const _recipe = Recipe(
  id: 'r1',
  title: '제육볶음',
  summary: '맛있어요',
  reason: '냉장고 재료',
  minutes: 20,
  servings: 1,
  difficulty: '초보',
  ingredients: [RecipeIngredient(name: '돼지고기', quantity: '300g')],
  steps: ['볶아요.'],
  tips: [],
);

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

  Widget host(Widget child) => MaterialApp(
    localizationsDelegates: appLocalizationsDelegates,
    supportedLocales: supportedAppLocales,
    locale: const Locale('ko'),
    home: child,
  );

  testWidgets('기록 기능이 연결되면 레시피 아래 버튼이 있고, 누르면 저장 후 "저장했어요"로 바뀐다', (
    tester,
  ) async {
    final saved = <Recipe>[];
    await tester.pumpWidget(
      host(
        RecipeDetailScreen(
          recipe: _recipe,
          onCooked: (r) async {
            saved.add(r);
            return null;
          },
        ),
      ),
    );
    final button = find.byKey(const Key('cooked-button'));
    await tester.scrollUntilVisible(
      button,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(tr.cookedButton), findsOneWidget);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(saved.single.title, '제육볶음');
    // 버튼 글자가 바뀐다(아래 알림에도 같은 문구가 한 번 더 뜬다).
    expect(
      find.descendant(of: button, matching: find.text(tr.cookedDone)),
      findsOneWidget,
    );
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(saved.length, 1); // 한 번 저장하면 다시 눌러도 또 저장하지 않는다
  });

  testWidgets('기록 기능이 없으면(저장된 요리 보기 등) 버튼이 없다', (tester) async {
    await tester.pumpWidget(host(const RecipeDetailScreen(recipe: _recipe)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('cooked-button')), findsNothing);
  });

  testWidgets('마이페이지 "요리한 메뉴"에 개수가 보이고, 누르면 목록·검색·저장된 레시피가 열린다', (
    tester,
  ) async {
    final repo = MemoryCookedDishRepository();
    final c = CookedDishController(repo, clock: () => DateTime(2026, 12, 3));
    await c.load();
    await c.add(_recipe);
    await c.add(
      const Recipe(
        id: 'r2',
        title: '두부조림',
        summary: '',
        reason: '',
        minutes: 15,
        servings: 1,
        difficulty: '초보',
        ingredients: [RecipeIngredient(name: '두부', quantity: '1모')],
        steps: ['졸여요.'],
        tips: [],
      ),
    );
    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      host(
        HomeShell(
          user: testUser,
          authRepository: auth,
          postRepository: FakePostRepository(),
          myPageRepository: _MemoryMyPage(),
          cookedDishRepository: repo,
          initialTab: HomeTab.myPage,
        ),
      ),
    );
    await settleWithRealAsync(tester);
    final stat = find.byKey(const Key('stat-cooked'));
    expect(find.descendant(of: stat, matching: find.text('2')), findsOneWidget);
    await tester.tap(stat);
    await settleWithRealAsync(tester);
    expect(find.text(tr.cookedListTitle), findsOneWidget);
    expect(find.text('제육볶음'), findsOneWidget);
    expect(find.text('두부조림'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('cooked-search')), '두부');
    await settleWithRealAsync(tester);
    expect(find.text('제육볶음'), findsNothing);
    await tester.tap(find.text('두부조림'));
    await settleWithRealAsync(tester);
    expect(find.byType(RecipeDetailScreen), findsOneWidget);
    expect(find.textContaining('졸여요.'), findsWidgets);
    expect(find.byKey(const Key('cooked-button')), findsNothing);
  });
}
