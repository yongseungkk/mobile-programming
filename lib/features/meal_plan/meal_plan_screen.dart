/// 일주일 식단 화면 1단계: ① 며칠 ② 메인 재료 ③ 요리 고르기 (2026-12-02).
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:cooking/l10n/l10n.dart';

import '../recommendation/data/recommendation_service.dart';
import '../recommendation/ui/cooldown_retry_button.dart';
import '../recommendation/ui/recipe_detail_screen.dart';
import 'main_ingredients.dart';
import 'meal_plan_controller.dart';
import 'meal_plan_models.dart';

const _green = Color(0xff21634e);
const _brown = Color(0xff8d4d24);

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key, required this.controller, this.onCooked});
  final MealPlanController controller;

  /// 레시피 아래 [오늘 이걸로 만들었어요] (4단계, 2026-12-03). 없으면 버튼이 없다.
  final CookedCallback? onCooked;

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  final _custom = TextEditingController();

  MealPlanController get c => widget.controller;

  @override
  void dispose() {
    _custom.dispose();
    _customBought.dispose();
    super.dispose();
  }

  String _groupName(MainGroup group) => switch (group) {
    MainGroup.meat => tr.planGroupMeat,
    MainGroup.seafood => tr.planGroupSeafood,
    MainGroup.eggBean => tr.planGroupEggBean,
    MainGroup.convenience => tr.planGroupConvenience,
    MainGroup.noodle => tr.planGroupNoodle,
    MainGroup.vegetable => tr.planGroupVegetable,
  };

  void _addCustom() {
    c.addCustomMain(_custom.text);
    _custom.clear();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) => switch (c.phase) {
      MealPlanPhase.loading => const Center(child: CircularProgressIndicator()),
      MealPlanPhase.loadError => _Message(
        text: tr.recErrServer,
        action: tr.commonRetry,
        onTap: c.load,
      ),
      _ =>
        c.inputIssue != null
            ? _Message(text: c.inputIssue!)
            : c.phase == MealPlanPhase.choosing
            ? _choosing(context)
            : c.phase == MealPlanPhase.shopping
            ? _shoppingView(context)
            : _setup(context),
    },
  );

  Widget _setup(BuildContext context) {
    final budget = c.survey?.budgetPerWeekKrw;
    final requesting = c.phase == MealPlanPhase.requesting;
    final byGroup = <MainGroup, List<MainIngredient>>{};
    for (final m in c.available) {
      byGroup.putIfAbsent(m.group, () => []).add(m);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // ① 며칠
        Text(tr.planDaysTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (var d = 1; d <= 7; d++)
              ChoiceChip(
                key: Key('days-$d'),
                label: Text(tr.planDaysValue(d)),
                selected: c.days == d,
                onSelected: requesting ? null : (_) => c.setDays(d),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          tr.planMealsThisWeek(c.mealsThisWeek),
          style: const TextStyle(color: _green),
        ),
        if (budget != null)
          Text(
            tr.planBudget(NumberFormat.decimalPattern('ko').format(budget)),
            style: const TextStyle(fontSize: 13, color: _brown),
          ),
        const Divider(height: 28),
        // ② 메인 재료
        Text(tr.planMainsTitle, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(tr.planMainsHelp, style: const TextStyle(fontSize: 13)),
        for (final entry in byGroup.entries) ...[
          const SizedBox(height: 10),
          Text(
            _groupName(entry.key),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final m in entry.value) _mainChip(m.name, requesting),
            ],
          ),
        ],
        if (c.customMains.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final name in c.customMains) _mainChip(name, requesting),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('main-custom'),
                controller: _custom,
                maxLength: 30,
                enabled: !requesting,
                decoration: InputDecoration(
                  hintText: tr.planCustomHint,
                  counterText: '',
                ),
                onSubmitted: (_) => _addCustom(),
              ),
            ),
            TextButton(
              onPressed: requesting ? null : _addCustom,
              child: Text(tr.planAdd),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (c.phase == MealPlanPhase.failed && c.failure != null) ...[
          Text(
            c.failure!.message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          // 429(사용하는 사람이 많음)면 사람마다 다른 시간을 센 뒤 다시 시도.
          if (c.failure!.kind == RecommendationFailureKind.rateLimit)
            Align(
              alignment: Alignment.centerLeft,
              child: CooldownRetryButton(
                key: ValueKey(c.failure),
                seconds: rateLimitWaitSeconds(),
                label: tr.commonRetry,
                onPressed: c.requestPlan,
              ),
            ),
          const SizedBox(height: 8),
        ],
        // 429 대기 중에는 아래 요청 버튼도 막는다(대기 버튼이 대신한다).
        if (!(c.phase == MealPlanPhase.failed &&
            c.failure?.kind == RecommendationFailureKind.rateLimit))
          FilledButton(
            key: const Key('meal-plan-request'),
            onPressed: c.canRequest ? c.requestPlan : null,
            child: requesting
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 10),
                      Flexible(child: Text(tr.planRequesting)),
                    ],
                  )
                : Text(tr.planRequest),
          ),
      ],
    );
  }

  Widget _mainChip(String name, bool requesting) {
    final inFridge = isInFridge(name, c.fridgeNames);
    return FilterChip(
      key: Key('main-$name'),
      label: Text(
        inFridge ? '${trValue(name)} · ${tr.planInFridge}' : trValue(name),
      ),
      selected: c.isMainSelected(name),
      onSelected: requesting ? null : (_) => c.toggleMain(name),
    );
  }

  Widget _choosing(BuildContext context) {
    final groups = c.dishesByMain;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Text(
                tr.planChooseTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (c.service.isDemo)
                Text(
                  tr.planDemoNote,
                  style: const TextStyle(fontSize: 12, color: _brown),
                ),
              if (groups.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(tr.planEmpty),
                ),
              for (final entry in groups.entries) ...[
                const SizedBox(height: 12),
                Text(
                  trValue(entry.key),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _green,
                  ),
                ),
                for (final dish in entry.value) _dishTile(dish),
              ],
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: c.reselect,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(tr.planReselect),
                ),
              ),
            ],
          ),
        ),
        Material(
          elevation: 4,
          child: Padding(
            key: const Key('meal-plan-summary'),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    tr.planSummary(c.selectedCount, c.mealsThisWeek),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const Key('open-shopping'),
                  onPressed: c.canOpenShopping ? c.openShopping : null,
                  child: Text(tr.planShoppingOpen),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openRecipe(PlanDish dish) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final recipe = await c.recipeFor(dish.id);
      if (!mounted) return;
      if (recipe == null) {
        messenger?.showSnackBar(SnackBar(content: Text(tr.planRecipeNone)));
        return;
      }
      await navigator.push<void>(
        MaterialPageRoute(
          builder: (_) =>
              RecipeDetailScreen(recipe: recipe, onCooked: widget.onCooked),
        ),
      );
    } on RecommendationFailure catch (failure) {
      messenger?.showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  // ---- 2단계: 장보기 목록·산 것 체크·냉장고 넣기 ----
  final _customBought = TextEditingController();

  void _addCustomBought() {
    c.addCustomBought(_customBought.text);
    _customBought.clear();
  }

  Future<void> _putInFridge() async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final result = await c.putInFridge();
    if (result != null) {
      messenger?.showSnackBar(
        SnackBar(content: Text(tr.planPutDone(result.added, result.checked))),
      );
    }
  }

  Widget _shoppingView(BuildContext context) {
    final items = c.shoppingItems;
    final budget = c.survey?.budgetPerWeekKrw;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Text(
                tr.planShoppingTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (budget != null)
                Text(
                  tr.planBudget(
                    NumberFormat.decimalPattern('ko').format(budget),
                  ),
                  style: const TextStyle(fontSize: 13, color: _brown),
                ),
              const SizedBox(height: 4),
              Text(tr.planShoppingHelp, style: const TextStyle(fontSize: 13)),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(tr.planShoppingEmpty),
                ),
              for (final item in items)
                _CheckRow(
                  key: Key('buy-${item.name}'),
                  value: c.isBought(item.name),
                  onToggle: () => c.toggleBought(item.name),
                  title: Text(
                    trValue(item.name),
                    style: TextStyle(
                      fontWeight: item.isMain
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    item.uses.map((u) => '${u.dish} ${u.quantity}').join(' · '),
                    style: const TextStyle(fontSize: 12),
                  ),
                  action: TextButton(
                    key: Key('at-home-${item.name}'),
                    onPressed: () => c.toggleAtHome(item.name),
                    child: Text(tr.planAtHome),
                  ),
                ),
              for (final name in c.customBought)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: true,
                  onChanged: (_) => c.removeCustomBought(name),
                  title: Text(name),
                ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const Key('bought-custom'),
                      controller: _customBought,
                      maxLength: 30,
                      decoration: InputDecoration(
                        hintText: tr.planCustomBoughtHint,
                        counterText: '',
                      ),
                      onSubmitted: (_) => _addCustomBought(),
                    ),
                  ),
                  TextButton(
                    onPressed: _addCustomBought,
                    child: Text(tr.planAdd),
                  ),
                ],
              ),
              if (c.staples.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  tr.planStaplesNote(c.staples.map(trValue).join(', ')),
                  style: const TextStyle(fontSize: 12),
                ),
              ],
              if (c.atHomeNames.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  tr.planAtHomeSection,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                for (final name in c.atHomeNames)
                  Row(
                    children: [
                      Expanded(child: Text(trValue(name))),
                      TextButton(
                        onPressed: () => c.toggleAtHome(name),
                        child: Text(tr.planUndo),
                      ),
                    ],
                  ),
              ],
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: c.backToDishes,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(tr.planBackToDishes),
                ),
              ),
            ],
          ),
        ),
        Material(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('put-in-fridge'),
                onPressed:
                    c.addToFridge != null &&
                        c.boughtCount > 0 &&
                        !c.puttingInFridge
                    ? _putInFridge
                    : null,
                child: Text(tr.planPutInFridge(c.boughtCount)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dishTile(PlanDish dish) {
    final buy = dish.toBuy;
    return _CheckRow(
      key: Key('dish-${dish.id}'),
      value: c.isSelected(dish.id),
      onToggle: () => c.toggleDish(dish.id),
      title: Text('${dish.title} · ${tr.recMinutes(dish.minutes)}'),
      subtitle: Text(
        '${dish.reason}\n${buy.isEmpty ? tr.planNothingToBuy : tr.planToBuy(buy.map((i) => trValue(i.name)).join(', '))}',
        style: const TextStyle(fontSize: 12),
      ),
      // 3단계: 이 요리 하나의 조리법을 받아 레시피 화면으로 (2026-12-02).
      action: c.loadingRecipeId == dish.id
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : IconButton(
              key: Key('recipe-${dish.id}'),
              tooltip: tr.planRecipe,
              icon: const Icon(Icons.menu_book_outlined),
              onPressed: c.loadingRecipeId == null
                  ? () => _openRecipe(dish)
                  : null,
            ),
    );
  }
}

/// 체크 상자 + 글(눌러도 체크) + 따로 누르는 버튼.
/// CheckboxListTile에 버튼을 넣으면 화면 읽기·웹에서 한 덩어리 체크 상자로 합쳐져
/// 버튼을 따로 누를 수 없어서(2026-12-02 웹 확인) 나눠 만든다.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    super.key,
    required this.value,
    required this.onToggle,
    required this.title,
    this.subtitle,
    this.action,
  });

  final bool value;
  final VoidCallback onToggle;
  final Widget title;
  final Widget? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Checkbox(value: value, onChanged: (_) => onToggle()),
      Expanded(
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title, if (subtitle != null) subtitle!],
            ),
          ),
        ),
      ),
      if (action != null) action!,
    ],
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action, this.onTap});
  final String text;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onTap, child: Text(action!)),
          ],
        ],
      ),
    ),
  );
}
