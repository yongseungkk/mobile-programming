import 'package:cooking/app.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'package:cooking/features/ingredients/ingredient.dart';
import 'package:cooking/features/my_page/my_page.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:cooking/integration/team_context_mapper.dart';
import 'package:cooking/integration/team_recommendation_tab.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fakes.dart';
import 'support/settle.dart';

/// 마이페이지 저장소 대신 쓰는 메모리 저장소.
class _MemoryMyPageRepository implements MyPageRepository {
  _MemoryMyPageRepository(this.data);
  MyPageData data;
  @override
  Future<MyPageData> load() async => data;
  @override
  Future<void> save(MyPageData next) async => data = next;
}

void main() {
  group('식재료·설문 → 추천 입력 변환', () {
    test('체크한 재료만, 수량은 미입력으로 보낸다', () {
      final context = buildCookingContext(
        ingredients: const [
          Ingredient(id: 'a', name: '두부', selected: true),
          Ingredient(id: 'b', name: '당근'),
        ],
        survey: null,
      );
      expect(context.ingredients.map((e) => e.name), ['두부']);
      expect(context.ingredients.single.id, 'a');
      expect(context.ingredients.single.quantity, unknownQuantity);
      expect(context.survey, isNull);
    });

    test('빈 설문은 설문 없음으로 본다', () {
      final context = buildCookingContext(
        ingredients: const [],
        survey: FoodSurvey(),
      );
      expect(context.survey, isNull);
    });

    test('경환 설문을 찬범 형식으로 옮긴다', () {
      final survey = toCookingSurvey(
        FoodSurvey(
          cuisines: const [Cuisine.korean, Cuisine.japanese],
          cookingSkill: 8,
          dietaryGoals: const [DietaryGoal.lessSalt, DietaryGoal.highProtein],
          allergens: const ['땅콩'],
          foodsToAvoid: const ['고수'],
        ),
      );
      expect(survey.allergies, ['땅콩']);
      expect(survey.dislikes, ['고수']);
      expect(survey.preferredCuisines, ['한식', '일식']);
      expect(survey.diet, '덜 짜게, 단백질 위주');
      expect(survey.spiceLevel, noSpicePreference);
      expect(survey.skillLevel, '익숙함');
      // 찬범 서버가 받는 형식(JSON)으로도 그대로 바뀐다.
      expect(survey.toJson()['allergies'], ['땅콩']);
    });

    test('나이·성별·좋아하는 음식·예산·모험 성향·건강 메모도 보낸다', () {
      final survey = toCookingSurvey(
        FoodSurvey(
          ageYears: 22,
          gender: SurveyGender.female,
          favoriteDishes: const ['제육볶음', '마라탕'],
          budgetPerWeekKrw: 30000,
          foodAdventurousness: 7,
          healthNote: '매운 음식은 속이 불편해요.',
        ),
      );
      final json = survey.toJson();
      expect(json['ageYears'], 22);
      expect(json['gender'], '여성');
      expect(json['favoriteDishes'], ['제육볶음', '마라탕']);
      expect(json['budgetPerWeekKrw'], 30000);
      expect(json['adventurousness'], 7);
      expect(json['healthNote'], '매운 음식은 속이 불편해요.');
      // 저장했다 다시 읽어도 같다.
      expect(CookingSurvey.fromJson(json).toJson(), json);
    });

    test('답하지 않은 선택 항목은 JSON에 넣지 않는다', () {
      final json = toCookingSurvey(
        FoodSurvey(allergens: const ['땅콩']),
      ).toJson();
      for (final key in [
        'ageYears',
        'gender',
        'favoriteDishes',
        'budgetPerWeekKrw',
        'adventurousness',
        'healthNote',
      ]) {
        expect(json.containsKey(key), isFalse, reason: key);
      }
      // 예전 형식(선택 항목 없음)도 그대로 읽힌다.
      expect(CookingSurvey.fromJson(json).healthNote, '');
    });

    test('서버 한도를 넘는 값은 보내지 않거나 잘라서 보낸다', () {
      final survey = toCookingSurvey(
        FoodSurvey(budgetPerWeekKrw: 2000000, healthNote: '가' * 600),
      );
      expect(survey.budgetPerWeekKrw, isNull);
      expect(survey.healthNote.length, CookingSurvey.maxHealthNoteLength);
    });

    test('요리 능력 점수 → 세 단계', () {
      expect(skillLevelFor(null), '초보');
      expect(skillLevelFor(3), '초보');
      expect(skillLevelFor(4), '보통');
      expect(skillLevelFor(7), '보통');
      expect(skillLevelFor(10), '익숙함');
    });

    test('재료는 서버 한도 40개까지만 보낸다', () {
      final context = buildCookingContext(
        ingredients: [
          for (var i = 0; i < 45; i++)
            Ingredient(id: '$i', name: '재료$i', selected: true),
        ],
        survey: null,
      );
      expect(context.ingredients.length, maxRecommendationIngredients);
    });
  });

  testWidgets('식재료 탭에서 체크한 재료와 마이페이지 설문이 추천 탭에 보인다', (tester) async {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    SharedPreferences.setMockInitialValues({});

    final myPage = _MemoryMyPageRepository(
      MyPageData(
        survey: FoodSurvey(
          cookingSkill: 5,
          allergens: const ['땅콩'],
          cuisines: const [Cuisine.korean],
        ),
      ),
    );
    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        locale: const Locale('ko'),
        home: HomeShell(
          user: testUser,
          authRepository: auth,
          postRepository: FakePostRepository(),
          myPageRepository: myPage,
        ),
      ),
    );
    await settleWithRealAsync(tester);

    // 용승 기본 재료 '소금'을 체크한다.
    await tester.tap(find.byKey(const ValueKey('default:소금')));
    await settleWithRealAsync(tester);

    await tester.tap(find.text('메뉴 추천'));
    await settleWithRealAsync(tester);
    expect(find.text('내 냉장고 · 1가지'), findsOneWidget);
    expect(find.text('소금'), findsWidgets);
    expect(find.text('제한 없음 · 상관없음 · 보통'), findsOneWidget);
    expect(find.text('알레르기: 땅콩'), findsOneWidget);

    // 재료를 하나 더 체크하고 돌아오면 추천 탭이 새 입력으로 다시 불러온다.
    await tester.tap(find.text('식재료'));
    await settleWithRealAsync(tester);
    // 분류 제목이 생겨 목록이 길어졌으니 후추까지 내려간다.
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('default:후추')),
      200,
      // 탭마다 스크롤 영역이 있으니 지금 보이는 식재료 탭 것을 쓴다.
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    // 2026-12-07 디자인: 줄이 아래 탭에 반쯤 가려질 수 있어 완전히 보이게 한다.
    await tester.ensureVisible(find.byKey(const ValueKey('default:후추')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('default:후추')));
    await settleWithRealAsync(tester);
    await tester.tap(find.text('메뉴 추천'));
    await settleWithRealAsync(tester);
    expect(find.text('내 냉장고 · 2가지'), findsOneWidget);
  });

  testWidgets('API 모드면 추천 탭이 로그인 토큰을 받는다', (tester) async {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    SharedPreferences.setMockInitialValues({});
    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        locale: const Locale('ko'),
        home: HomeShell(
          user: testUser,
          authRepository: auth,
          postRepository: FakePostRepository(),
          myPageRepository: _MemoryMyPageRepository(const MyPageData()),
          recommendationEndpoint: Uri.parse(
            'https://x.supabase.co/functions/v1/recommendations',
          ),
        ),
      ),
    );
    await settleWithRealAsync(tester);
    await tester.tap(find.text('메뉴 추천'));
    await settleWithRealAsync(tester);
    final tab = tester.widget<TeamRecommendationTab>(
      find.byType(TeamRecommendationTab),
    );
    expect(tab.getAccessToken, isNotNull);
    expect(await tab.getAccessToken!(), 'test-token');
  });
}
