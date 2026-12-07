import 'package:flutter/material.dart';
import 'package:cooking/l10n/l10n.dart';
import '../core/app_theme.dart';
import '../features/meal_plan/meal_plan.dart';
import '../features/recommendation/recommendation.dart';
import '../features/recommendation/ui/recipe_detail_screen.dart'
    show CookedCallback;

/// 추천 탭에서 보여 줄 화면. (2026-12-02 '이번 주 식단' 추가)
enum RecommendationMode { oneMeal, weekPlan }

class TeamRecommendationTab extends StatefulWidget {
  const TeamRecommendationTab({
    super.key,
    required this.loadSavedContext,
    required this.openPantryAndSurvey,
    this.apiEndpoint,
    this.getAccessToken,
    this.history,
    this.mealPlan,
    this.onCooked,
  });

  final Future<CookingContext> Function() loadSavedContext;
  final Future<void> Function() openPantryAndSurvey;
  final Uri? apiEndpoint;
  final Future<String?> Function()? getAccessToken;

  /// 최근 추천 메뉴 기록 (계정별). 없으면 앱을 끌 때까지만 기억한다.
  final RecommendationHistory? history;

  /// 일주일 식단 상태. 홈이 넘기면 이 탭이 다시 만들어져도(재료가 바뀌면 홈이 새로 만듦) 그대로 남는다.
  /// 없으면(테스트) 이 탭이 직접 만든다.
  final MealPlanController? mealPlan;

  /// 레시피 아래 [오늘 이걸로 만들었어요]를 누르면 부른다(4단계). 없으면 버튼을 안 보여 준다.
  final CookedCallback? onCooked;

  @override
  State<TeamRecommendationTab> createState() => _TeamRecommendationTabState();
}

class _TeamRecommendationTabState extends State<TeamRecommendationTab> {
  late final RecommendationService service;
  late final RecommendationController controller;
  MealPlanService? _ownMealPlanService;
  MealPlanController? _ownMealPlan;
  late final MealPlanController mealPlan;
  late RecommendationMode _mode;
  late int _seenFridgeVersion;

  @override
  void initState() {
    super.initState();
    final endpoint = widget.apiEndpoint;
    final http = endpoint == null
        ? null
        : HttpRecommendationService(
            endpoint: endpoint,
            getAccessToken: widget.getAccessToken,
          );
    service = http ?? DemoRecommendationService();
    controller = RecommendationController(
      repository: CallbackContextRepository(() => widget.loadSavedContext()),
      service: service,
      history: widget.history,
    );
    // 일주일 식단은 같은 서버(mode: meal_plan)를 쓴다. API가 없으면 예시 식단.
    final given = widget.mealPlan;
    if (given != null) {
      mealPlan = given;
    } else {
      _ownMealPlanService = http == null
          ? DemoMealPlanService()
          : HttpMealPlanService(http);
      mealPlan = _ownMealPlan = MealPlanController(
        loadContext: () => widget.loadSavedContext(),
        service: _ownMealPlanService!,
      );
    }
    _mode = mealPlan.open
        ? RecommendationMode.weekPlan
        : RecommendationMode.oneMeal;
    _seenFridgeVersion = mealPlan.fridgeVersion;
  }

  void _setMode(RecommendationMode mode) {
    setState(() => _mode = mode);
    mealPlan.open = mode == RecommendationMode.weekPlan;
    // 식단 화면은 처음 열 때 재료·설문을 불러온다.
    if (mealPlan.open && !mealPlan.loadedOnce) mealPlan.load();
    // 식단에서 냉장고에 재료를 넣었으면 한 끼 추천도 새 재료로 다시 불러온다.
    if (!mealPlan.open && mealPlan.fridgeVersion != _seenFridgeVersion) {
      _seenFridgeVersion = mealPlan.fridgeVersion;
      controller.loadContext();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    _ownMealPlan?.dispose();
    _ownMealPlanService?.dispose();
    service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SafeArea(
        bottom: false,
        child: Padding(
          // 2026-12-07 디자인: 넓은 화면은 화면 여백(36)에 맞춰 왼쪽에 작게.
          padding: AppTheme.isWide(context)
              ? const EdgeInsets.fromLTRB(36, 20, 36, 0)
              : const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: AppTheme.isWide(context) ? 320 : double.infinity,
              child: SegmentedButton<RecommendationMode>(
                segments: [
                  ButtonSegment(
                    value: RecommendationMode.oneMeal,
                    label: Text(
                      tr.planModeOneMeal,
                      key: const Key('mode-one-meal'),
                    ),
                  ),
                  ButtonSegment(
                    value: RecommendationMode.weekPlan,
                    label: Text(
                      tr.planModeWeek,
                      key: const Key('mode-meal-plan'),
                    ),
                  ),
                ],
                selected: {_mode},
                showSelectedIcon: false,
                onSelectionChanged: (selection) => _setMode(selection.first),
              ),
            ),
          ),
        ),
      ),
      Expanded(
        child: _mode == RecommendationMode.oneMeal
            ? RecommendationScreen(
                controller: controller,
                onEditContext: () => widget.openPantryAndSurvey(),
                onCooked: widget.onCooked,
              )
            : MealPlanScreen(controller: mealPlan, onCooked: widget.onCooked),
      ),
    ],
  );
}
