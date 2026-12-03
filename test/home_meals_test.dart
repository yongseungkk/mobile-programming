// 1차 설문에 "집에서 해 먹는 끼니"(아침·점심·저녁) 추가 (2026-12-02, 일주일 식단 1단계).
import 'package:cooking/app.dart';
import 'package:cooking/features/my_page/food_survey_screen.dart';
import 'package:cooking/features/my_page/my_page.dart';
import 'package:cooking/integration/team_context_mapper.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('집밥 끼니를 저장·복원하고 추천 요청에 보낸다', () {
    final survey = FoodSurvey(homeMeals: const [HomeMeal.dinner, HomeMeal.lunch]);
    expect(survey.isEmpty, isFalse);
    // 순서는 아침·점심·저녁 순으로 정리된다.
    expect(survey.toJson()['homeMeals'], ['lunch', 'dinner']);
    expect(FoodSurvey.fromJson(survey.toJson()).homeMeals, [
      HomeMeal.lunch,
      HomeMeal.dinner,
    ]);
    expect(survey.toRecommendationContext()['home_meals'], ['점심', '저녁']);
    expect(toCookingSurvey(survey).toJson()['homeMeals'], ['점심', '저녁']);
    expect(survey.mealsPerDay, 2);
  });

  test('끼니를 고르지 않으면 JSON에 넣지 않고 하루 1끼로 본다', () {
    final survey = FoodSurvey(cookingSkill: 3);
    expect(survey.toJson()['homeMeals'], isEmpty);
    expect(toCookingSurvey(survey).toJson().containsKey('homeMeals'), isFalse);
    expect(survey.mealsPerDay, 1);
    // 예전 저장 데이터(homeMeals 없음)도 읽힌다.
    expect(FoodSurvey.fromJson({'cookingSkill': 3}).homeMeals, isEmpty);
  });

  testWidgets('설문 화면에서 끼니를 골라 저장한다', (tester) async {
    tester.view.physicalSize = const Size(400, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    FoodSurvey? saved;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => FoodSurveyScreen(
                  initial: null,
                  onSave: (survey) async => saved = survey,
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(tr.surveyHomeMeals), findsOneWidget);
    await tester.tap(find.text('저녁'));
    await tester.pump();
    await tester.tap(find.text(tr.surveySave));
    await tester.pumpAndSettle();
    expect(saved?.homeMeals, [HomeMeal.dinner]);
  });
}
