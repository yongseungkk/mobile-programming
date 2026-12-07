import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fixtures.dart';

/// 같은 메뉴 반복 추천 방지 (도원 추가, 2026-11-30)
void main() {
  Recipe recipe(String title) => Recipe(
    id: title,
    title: title,
    summary: '요약',
    reason: '이유',
    minutes: 10,
    servings: 1,
    difficulty: '쉬움',
    ingredients: const [
      RecipeIngredient(name: '달걀', quantity: '2개', pantryId: 'egg'),
    ],
    steps: const ['충분히 익혀요.'],
    tips: const [],
  );

  RecommendationController controllerFor(
    ScriptedService service, {
    RecommendationHistory? history,
  }) => RecommendationController(
    repository: CallbackContextRepository(() async => sampleContext(testDate)),
    service: service,
    clock: () => testDate,
    history: history,
  );

  test('추천받은 메뉴를 다음 요청의 피할 메뉴로 보낸다', () async {
    final service = ScriptedService([
      [recipe('달걀볶음밥'), recipe('두부부침')],
      [recipe('달걀국')],
    ]);
    final c = controllerFor(service);
    await c.loadContext();
    await c.recommend();
    expect(service.requests.first.avoidTitles, isEmpty);
    expect(service.requests.first.toJson().containsKey('avoidTitles'), isFalse);

    await c.recommendAnother();
    expect(service.requests.last.avoidTitles, ['달걀볶음밥', '두부부침']);
    expect(service.requests.last.toJson()['avoidTitles'], [
      '달걀볶음밥',
      '두부부침',
    ]);
    expect(c.recentTitles, ['달걀국', '달걀볶음밥', '두부부침']);
    c.dispose();
  });

  test('서버가 최근 메뉴를 다시 내면 앱에서 빼고, 전부 겹치면 그대로 보여 준다', () async {
    final service = ScriptedService([
      [recipe('달걀볶음밥')],
      [recipe('달걀 볶음밥'), recipe('달걀국')], // 띄어쓰기만 다른 같은 메뉴
      [recipe('달걀볶음밥')],
    ]);
    final c = controllerFor(service);
    await c.loadContext();
    await c.recommend();
    await c.recommendAnother();
    expect(c.recipes.map((e) => e.title), ['달걀국']);
    await c.recommendAnother();
    expect(c.phase, RecommendationPhase.success);
    expect(c.recipes.map((e) => e.title), ['달걀볶음밥']);
    c.dispose();
  });

  test('기록은 최신 순으로 최대 15개, 같은 이름은 한 번만', () {
    final many = List.generate(20, (i) => '메뉴$i');
    final merged = mergeRecentTitles(const ['메뉴 3', '옛 메뉴'], many);
    expect(merged.length, RecommendationHistory.maxTitles);
    expect(merged.first, '메뉴0');
    expect(merged.where((e) => recipeTitleKey(e) == '메뉴3').length, 1);
  });

  test('기록은 계정별로 기기에 남는다', () async {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);

    final first = controllerFor(
      ScriptedService([
        [recipe('달걀볶음밥')],
      ]),
      history: LocalRecommendationHistory('user-a'),
    );
    await first.loadContext();
    await first.recommend();
    first.dispose();

    final service = ScriptedService([
      [recipe('달걀국')],
    ]);
    final again = controllerFor(
      service,
      history: LocalRecommendationHistory('user-a'),
    );
    await again.loadContext();
    await again.recommend();
    expect(service.requests.single.avoidTitles, ['달걀볶음밥']);
    again.dispose();

    final otherUser = LocalRecommendationHistory('user-b');
    expect(await otherUser.load(), isEmpty);
  });

  test('기록을 못 읽거나 못 써도 추천은 된다', () async {
    final c = controllerFor(
      ScriptedService([
        [recipe('달걀국')],
      ]),
      history: BrokenHistory(),
    );
    await c.loadContext();
    await c.recommend();
    expect(c.phase, RecommendationPhase.success);
    c.dispose();
  });

  testWidgets('결과 아래 "다른 메뉴 보기"로 새 메뉴를 받는다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = ScriptedService([
      [recipe('달걀볶음밥')],
      [recipe('달걀국')],
    ]);
    final c = controllerFor(service);
    await tester.pumpWidget(MaterialApp(home: RecommendationScreen(controller: c)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('recommend-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('recommend-button')));
    await tester.pumpAndSettle();
    expect(c.recipes.map((e) => e.title), ['달걀볶음밥']);

    // 결과 카드 아래에 있어서 내려가서 누른다.
    final another = find.byKey(const Key('recommend-another'));
    await tester.scrollUntilVisible(
      another,
      300,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    await tester.pumpAndSettle();
    expect(find.text('다른 메뉴 보기'), findsOneWidget);
    await tester.tap(another);
    await tester.pumpAndSettle();
    expect(c.recipes.map((e) => e.title), ['달걀국']);
    expect(service.requests.last.avoidTitles, ['달걀볶음밥']);
    c.dispose();
  });
}

/// 정해 둔 결과를 차례로 돌려주고, 받은 요청을 기록한다.
class ScriptedService extends RecommendationService {
  ScriptedService(this.answers);
  final List<List<Recipe>> answers;
  final requests = <RecommendationRequest>[];
  @override
  bool get isDemo => true;
  @override
  Future<List<Recipe>> recommend(RecommendationRequest request) async {
    requests.add(request);
    return answers[requests.length - 1];
  }
}

class BrokenHistory implements RecommendationHistory {
  @override
  Future<List<String>> load() async => throw StateError('읽기 실패');
  @override
  Future<void> save(List<String> titles) async => throw StateError('쓰기 실패');
}
