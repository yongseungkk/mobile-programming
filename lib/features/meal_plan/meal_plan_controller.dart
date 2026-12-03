/// 일주일 식단 1단계 흐름: ① 며칠 ② 메인 재료 ③ AI 요리 제안·고르기 (2026-12-02).
/// 고른 식단·장보기 상태는 [repository]에 저장하고, 다시 열면 돌아온다(2026-12-03).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:cooking/l10n/l10n.dart';

import '../recommendation/data/recommendation_service.dart';
import '../recommendation/models/cooking_context.dart';
import '../recommendation/models/recipe.dart';
import 'main_ingredients.dart';
import 'meal_plan_models.dart';
import 'meal_plan_service.dart';
import 'saved_meal_plan.dart';
import 'shopping.dart';

enum MealPlanPhase {
  loading,
  loadError,
  ready,
  requesting,
  choosing,
  failed,
  shopping,
}

/// 장 본 재료를 냉장고(식재료 탭)에 넣는 함수. 결과는 (새로 추가한 수, 체크만 켠 수).
typedef AddToFridge =
    Future<({int added, int checked})> Function(List<String> names);

class MealPlanController extends ChangeNotifier {
  MealPlanController({
    required this.loadContext,
    required this.service,
    DateTime Function()? clock,
    this.addToFridge,
    this.repository,
  }) : clock = clock ?? DateTime.now;

  final Future<CookingContext> Function() loadContext;
  final MealPlanService service;
  final DateTime Function() clock;

  /// 없으면(테스트·미리보기) [냉장고에 넣기]를 막는다.
  final AddToFridge? addToFridge;

  /// 식단 저장소(2026-12-03). 없으면(테스트·미리보기) 저장하지 않는다.
  final MealPlanRepository? repository;

  // ---- 저장·복원 ----
  MealPlanBook _book = const MealPlanBook(plans: []);
  bool _restored = false;
  DateTime? _createdAt;
  bool _nextIsNew = false;
  Timer? _saveTimer;
  Future<void> _saving = Future.value();

  /// 아직 안 쓴 저장을 바로 쓰고, 쓰기가 끝날 때까지 기다린다(테스트·앱 종료 전).
  Future<void> get saving {
    if (_saveTimer?.isActive ?? false) {
      _saveTimer!.cancel();
      _writeNow();
    }
    return _saving;
  }

  /// 처음 열 때 저장된 지금 식단을 되살린다. 이미 고른 것이 있으면 덮지 않는다.
  Future<void> _restore() async {
    final repo = repository;
    if (repo == null || _restored) return;
    try {
      _book = await repo.load() ?? const MealPlanBook(plans: []);
    } catch (_) {
      // 못 불러오면 새 식단으로 시작한다(저장은 계속 시도).
    }
    _restored = true;
    final plan = _book.plans.firstOrNull;
    if (plan == null || _mains.isNotEmpty || dishes.isNotEmpty) return;
    _createdAt = plan.createdAt;
    days = plan.days;
    _mains
      ..clear()
      ..addAll(plan.mains);
    customMains
      ..clear()
      ..addAll(plan.customMains);
    dishes = plan.dishes;
    final ids = {for (final d in dishes) d.id};
    _selected
      ..clear()
      ..addAll(plan.selected.where(ids.contains));
    _atHome
      ..clear()
      ..addAll(plan.atHome);
    _bought
      ..clear()
      ..addAll(plan.bought);
    customBought
      ..clear()
      ..addAll(plan.customBought);
    phase = dishes.isEmpty
        ? MealPlanPhase.ready
        : plan.shopping && _selected.isNotEmpty
        ? MealPlanPhase.shopping
        : MealPlanPhase.choosing;
  }

  /// 바뀐 상태를 잠시 모았다가(0.8초) 한 번에 저장한다. 서버 요청을 줄이려는 것.
  void _scheduleSave() {
    if (repository == null || !_restored) return;
    if (phase == MealPlanPhase.loading || phase == MealPlanPhase.loadError)
      return;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 800), _writeNow);
  }

  void _writeNow() {
    final repo = repository;
    if (repo == null) return;
    final asNew = _nextIsNew;
    _nextIsNew = false;
    if (asNew || _createdAt == null) _createdAt = clock();
    final plan = SavedMealPlan(
      createdAt: _createdAt!,
      days: days,
      mains: List.of(_mains),
      customMains: List.of(customMains),
      dishes: dishes,
      selected: [
        for (final d in dishes)
          if (_selected.contains(d.id)) d.id,
      ],
      atHome: List.of(_atHome),
      bought: List.of(_bought),
      customBought: List.of(customBought),
      shopping: phase == MealPlanPhase.shopping,
    );
    final older = _book.plans;
    // 새로 받은 식단이면 예전 식단을 뒤로 밀고, 아니면 지금 식단을 고쳐 쓴다.
    final keepOld = asNew && older.isNotEmpty && older.first.dishes.isNotEmpty;
    _book = MealPlanBook(
      plans: List.unmodifiable(
        [
          plan,
          ...(keepOld ? older : older.skip(1)),
        ].take(MealPlanBook.maxPlans),
      ),
    );
    final book = _book;
    _saving = _saving.then((_) async {
      try {
        await repo.save(book);
      } catch (_) {
        // 저장에 실패해도 화면 상태는 그대로 쓴다. 다음 변경 때 다시 저장한다.
      }
    });
  }

  /// 추천 탭에서 '이번 주 식단'을 열어 둔 상태인지. 탭이 다시 만들어져도 기억한다 (2단계).
  bool open = false;

  /// 한 번이라도 불러왔는지(탭이 다시 만들어질 때 다시 부르지 않게).
  bool loadedOnce = false;

  MealPlanPhase phase = MealPlanPhase.loading;
  CookingContext? contextData;
  int days = 5;

  /// 고른 메인 재료 (고른 순서).
  final List<String> _mains = [];
  List<String> get mains => List.unmodifiable(_mains);

  /// 목록에 없어서 직접 넣은 메인 재료.
  final List<String> customMains = [];

  List<PlanDish> dishes = const [];
  final Set<String> _selected = {};
  RecommendationFailure? failure;
  bool _disposed = false;

  CookingSurvey? get survey => contextData?.survey;

  /// 설문에 맞춰 보여 줄 메인 재료 (알레르기·싫어하는 재료·채식 숨김).
  List<MainIngredient> get available => availableMainIngredients(survey);

  /// 냉장고(식재료 탭에서 체크한 재료) 이름.
  List<String> get fridgeNames => [
    for (final i in contextData?.ingredients ?? const <PantryIngredient>[])
      i.name,
  ];

  int get mealsThisWeek => mealsPerWeek(survey, days);

  String? get inputIssue {
    if (contextData == null) return tr.recLoadFirst;
    if (survey == null) return tr.recNeedSurvey;
    return null;
  }

  bool get canRequest =>
      inputIssue == null &&
      _mains.isNotEmpty &&
      phase != MealPlanPhase.requesting;

  bool isMainSelected(String name) => _mains.contains(name);
  bool isSelected(String dishId) => _selected.contains(dishId);
  int get selectedCount => _selected.length;

  /// 메인 재료별로 묶은 요리 (고른 재료 순서, 요리가 없는 재료는 뺀다).
  Map<String, List<PlanDish>> get dishesByMain => {
    for (final main in _mains)
      if (dishes.any((d) => d.main == main))
        main: [
          for (final d in dishes)
            if (d.main == main) d,
        ],
  };

  Future<void> load() async {
    loadedOnce = true;
    phase = MealPlanPhase.loading;
    _notify();
    try {
      contextData = await loadContext();
      phase = MealPlanPhase.ready;
      await _restore();
    } catch (_) {
      phase = MealPlanPhase.loadError;
    }
    _notify();
  }

  // ---- 3단계: 고른 요리 하나의 조리법 (2026-12-02) ----
  final Map<String, Recipe> _recipes = {};

  /// 조리법을 받는 중인 요리 id (화면에서 그 카드만 기다림 표시).
  String? loadingRecipeId;

  /// 요리 하나의 조리법을 받는다. 한 번 받은 요리는 다시 AI를 부르지 않는다.
  /// 실패하면 [RecommendationFailure]를 던지고, 서버가 알레르기 등으로 빼서 없으면 null.
  Future<Recipe?> recipeFor(String dishId) async {
    final cached = _recipes[dishId];
    if (cached != null) return cached;
    final dish = dishes.where((d) => d.id == dishId).firstOrNull;
    final context = contextData;
    if (dish == null || context?.survey == null || loadingRecipeId != null)
      return null;
    loadingRecipeId = dishId;
    _notify();
    try {
      final survey = context!.survey!;
      final today = clock();
      final request = RecommendationRequest(
        ingredients: [
          for (final i in context.ingredients)
            if (!i.isExpired(today)) i,
        ].take(40).toList(),
        survey: survey,
        maxMinutes: dish.minutes > survey.maxMinutes
            ? dish.minutes
            : survey.maxMinutes,
        servings: survey.servings,
        today: today,
        language: appLocale.value.languageCode,
        targetTitle: dish.title,
        targetIngredients: [
          for (final i in dish.ingredients.take(30)) '${i.name} ${i.quantity}',
        ],
      );
      final recipe = (await service.recipeFor(request)).firstOrNull;
      if (recipe != null) _recipes[dishId] = recipe;
      return recipe;
    } finally {
      loadingRecipeId = null;
      _notify();
    }
  }

  // ---- 2단계: 장보기·산 것 냉장고 넣기 (2026-12-02) ----
  final Set<String> _atHome = {};
  final Set<String> _bought = {};

  /// 목록에 없지만 산 재료(직접 입력).
  final List<String> customBought = [];
  bool puttingInFridge = false;

  /// 냉장고에 넣을 때마다 1씩 는다. 한 끼 추천 화면이 재료를 다시 불러올지 판단한다.
  int fridgeVersion = 0;

  List<PlanDish> get selectedDishes => [
    for (final d in dishes)
      if (_selected.contains(d.id)) d,
  ];
  bool get canOpenShopping =>
      phase == MealPlanPhase.choosing && _selected.isNotEmpty;

  ShoppingList get _shopping =>
      buildShoppingList(selectedDishes, fridgeNames: fridgeNames);

  /// 사야 할 재료 ([집에 있어요]로 뺀 것 제외).
  List<ShoppingItem> get shoppingItems => [
    for (final i in _shopping.items)
      if (!_atHome.contains(i.key)) i,
  ];

  /// [집에 있어요]로 뺀 재료 이름(되돌릴 수 있게 보여 준다).
  List<String> get atHomeNames => [
    for (final i in _shopping.items)
      if (_atHome.contains(i.key)) i.name,
  ];

  /// 집에 있다고 보고 뺀 기본 양념.
  List<String> get staples => _shopping.staples;

  bool isBought(String name) => _bought.contains(shoppingKey(name));
  int get boughtCount =>
      shoppingItems.where((i) => _bought.contains(i.key)).length +
      customBought.length;

  void openShopping() {
    if (!canOpenShopping) return;
    phase = MealPlanPhase.shopping;
    _notify();
  }

  void backToDishes() {
    phase = MealPlanPhase.choosing;
    _notify();
  }

  void toggleAtHome(String name) {
    final key = shoppingKey(name);
    if (!_atHome.remove(key)) {
      _atHome.add(key);
      _bought.remove(key);
    }
    _notify();
  }

  void toggleBought(String name) {
    final key = shoppingKey(name);
    if (!_bought.remove(key)) _bought.add(key);
    _notify();
  }

  /// 목록에 없지만 산 재료를 넣는다. 빈 값·30자 넘는 값·이미 있는 값은 무시.
  void addCustomBought(String raw) {
    final name = raw.trim();
    if (name.isEmpty || name.length > 30) return;
    if (customBought.any((n) => shoppingKey(n) == shoppingKey(name))) return;
    customBought.add(name);
    _notify();
  }

  void removeCustomBought(String name) {
    customBought.remove(name);
    _notify();
  }

  /// 체크한 산 재료와 직접 넣은 재료를 냉장고에 넣고, 체크를 비운 뒤 재료·설문을 다시 불러온다.
  Future<({int added, int checked})?> putInFridge() async {
    final add = addToFridge;
    if (add == null || puttingInFridge || boughtCount == 0) return null;
    final names = [
      for (final i in shoppingItems)
        if (_bought.contains(i.key)) i.name,
      ...customBought,
    ];
    puttingInFridge = true;
    _notify();
    try {
      final result = await add(names);
      fridgeVersion++;
      _bought.clear();
      customBought.clear();
      // 냉장고가 바뀌었으니 다시 불러온다(장보기 목록에서 산 재료가 빠진다).
      try {
        contextData = await loadContext();
      } catch (_) {
        // 다시 못 불러와도 넣은 것은 저장됐다. 목록은 다음에 열 때 맞춰진다.
      }
      return result;
    } finally {
      puttingInFridge = false;
      _notify();
    }
  }

  void setDays(int value) {
    days = value.clamp(1, 7);
    _notify();
  }

  void toggleMain(String name) {
    if (!_mains.remove(name)) _mains.add(name);
    _notify();
  }

  /// 직접 입력한 메인 재료를 넣고 고른다. 빈 값·30자 넘는 값·이미 있는 값은 무시한다.
  void addCustomMain(String raw) {
    final name = raw.trim();
    if (name.isEmpty || name.length > 30) return;
    final known =
        available.any((m) => m.name == name) || customMains.contains(name);
    if (!known) customMains.add(name);
    if (!_mains.contains(name) && _mains.length < 10) _mains.add(name);
    _notify();
  }

  Future<void> requestPlan() async {
    if (!canRequest) return;
    phase = MealPlanPhase.requesting;
    failure = null;
    _notify();
    try {
      final body = buildMealPlanBody(
        context: contextData!,
        mains: List.of(_mains),
        days: days,
        today: clock(),
        language: appLocale.value.languageCode,
      );
      dishes = await service.plan(body);
      _selected.clear();
      _atHome.clear();
      _bought.clear();
      customBought.clear();
      _recipes.clear();
      _nextIsNew = true;
      phase = MealPlanPhase.choosing;
    } on RecommendationFailure catch (error) {
      failure = error;
      phase = MealPlanPhase.failed;
    } catch (_) {
      failure = RecommendationFailure(
        RecommendationFailureKind.server,
        tr.recErrServer,
      );
      phase = MealPlanPhase.failed;
    }
    _notify();
  }

  /// 결과를 지우고 재료 고르기로 돌아간다(고른 재료는 그대로).
  void reselect() {
    dishes = const [];
    _selected.clear();
    failure = null;
    phase = MealPlanPhase.ready;
    // 받았던 식단은 지난 식단으로 남기고, 새로 고르는 식단은 새 칸에 저장한다.
    _nextIsNew = true;
    _notify();
  }

  void toggleDish(String dishId) {
    if (!_selected.remove(dishId)) _selected.add(dishId);
    _notify();
  }

  void _notify() {
    _scheduleSave();
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    // 아직 안 쓴 저장이 있으면 지금 쓴다.
    if (_saveTimer?.isActive ?? false) {
      _saveTimer!.cancel();
      _writeNow();
    }
    _disposed = true;
    super.dispose();
  }
}
