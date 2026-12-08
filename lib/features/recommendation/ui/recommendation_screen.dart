import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../data/demo_recommendation_service.dart';
import '../models/recipe.dart';
import '../data/recommendation_service.dart';
import '../recommendation_controller.dart';
import 'cooldown_retry_button.dart';
import 'recipe_detail_screen.dart';
import 'package:cooking/l10n/l10n.dart';

class RecommendationScreen extends StatefulWidget {
  const RecommendationScreen({
    super.key,
    required this.controller,
    this.onEditContext,
    this.onCooked,
  });

  /// Owned and disposed by the parent so this screen can live inside a team tab.
  final RecommendationController controller;
  final Future<void> Function()? onEditContext;

  /// 레시피 아래 [오늘 이걸로 만들었어요] (도원 추가, 2026-12-03). 없으면 버튼이 없다.
  final CookedCallback? onCooked;
  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  final noteController = TextEditingController();
  RecommendationController get c => widget.controller;
  @override
  void initState() {
    super.initState();
    c.loadContext();
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<void> edit() async {
    await widget.onEditContext?.call();
    if (mounted) await c.loadContext();
  }

  // FreshPlate 디자인(2026-12-07, PDF 7·14·15쪽): 넓으면 왼쪽 [내 재료·조건·추천받기] 카드,
  // 오른쪽 결과(또는 불러오는 중·실패). 좁으면 위아래로.
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (context, _) => LayoutBuilder(
      builder: (context, box) {
        final wide = AppTheme.isWide(context);
        final twoCols = AppTheme.twoColumns(box);
        final Widget body;
        if (c.phase == RecommendationPhase.loadingContext) {
          body = const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (c.contextError != null) {
          body = _message(
            Icons.storage_outlined,
            tr.recCheckSaved,
            c.contextError!,
            action: OutlinedButton(
              onPressed: c.loadContext,
              child: Text(tr.commonReload),
            ),
          );
        } else if (twoCols) {
          body = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 33, child: _requestPanel()),
              const SizedBox(width: 34),
              Expanded(
                flex: 77,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _result(wide: true),
                ),
              ),
            ],
          );
        } else {
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _requestPanel(),
              const SizedBox(height: 24),
              ..._result(wide: false),
            ],
          );
        }
        return Scaffold(
          body: SafeArea(
            child: ListView(
              key: const Key('recommendation-scroll'),
              padding: EdgeInsets.fromLTRB(
                wide ? 36 : 16,
                wide ? 20 : 12,
                wide ? 36 : 16,
                32,
              ),
              children: [
                if (c.service.isDemo) ...[
                  _demoBanner(),
                  const SizedBox(height: 12),
                ],
                PageHeader(
                  title: tr.recTitle,
                  subtitle: tr.recHeroBody,
                  trailing: widget.onEditContext == null
                      ? null
                      : IconButton(
                          tooltip: tr.recManageContext,
                          onPressed: c.isBusy ? null : edit,
                          icon: const Icon(Icons.tune_rounded),
                        ),
                ),
                body,
              ],
            ),
          ),
        );
      },
    ),
  );

  Widget _demoBanner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: AppTheme.greenSoft,
      borderRadius: BorderRadius.circular(AppTheme.radius),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            tr.recDemoBadge,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
        PopupMenuButton<DemoScenario>(
          tooltip: tr.recDemoMenu,
          enabled: !c.isBusy,
          onSelected: (scenario) {
            (c.service as DemoRecommendationService).scenario = scenario;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(tr.recDemoChanged)));
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: DemoScenario.success,
              child: Text(tr.recDemoSuccess),
            ),
            PopupMenuItem(
              value: DemoScenario.empty,
              child: Text(tr.recDemoEmpty),
            ),
            PopupMenuItem(
              value: DemoScenario.networkError,
              child: Text(tr.recDemoNetwork),
            ),
            PopupMenuItem(
              value: DemoScenario.timeout,
              child: Text(tr.recDemoTimeout),
            ),
            PopupMenuItem(
              value: DemoScenario.malformed,
              child: Text(tr.recDemoMalformed),
            ),
          ],
          icon: const Icon(Icons.science_outlined, size: 20),
        ),
      ],
    ),
  );

  /// 왼쪽 카드: 내 재료 목록, 설문 요약, 시간·인분, 요청 메모, [추천받기], [재료 바꾸기].
  Widget _requestPanel() {
    final data = c.contextData!;
    final survey = data.survey;
    const muted = TextStyle(fontSize: 13, color: AppTheme.muted, height: 1.6);
    return SectionCard(
      title: tr.recFridge(data.ingredients.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.ingredients.isEmpty)
            Text(tr.recNoIngredients, style: muted)
          else
            for (final item in data.ingredients)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  trValue(item.name),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Text(
            survey == null
                ? tr.recNoSurvey
                : '${survey.diet.split(', ').map(trValue).join(', ')} · ${trValue(survey.spiceLevel)} · ${trValue(survey.skillLevel)}',
            style: muted,
          ),
          if (survey != null) ...[
            Text(
              tr.recAllergies(
                survey.allergies.isEmpty
                    ? tr.recNone
                    : survey.allergies.map(trValue).join(', '),
              ),
              style: muted,
            ),
            if (survey.dislikes.isNotEmpty)
              Text(
                tr.recDislikes(survey.dislikes.map(trValue).join(', ')),
                style: muted,
              ),
          ],
          const SizedBox(height: 20),
          _options(),
          const SizedBox(height: 16),
          TextField(
            controller: noteController,
            enabled: !c.isBusy,
            maxLength: 500,
            minLines: 1,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: tr.recNoteLabel,
              hintText: tr.recNoteHint,
              counterText: '',
            ),
          ),
          const SizedBox(height: 14),
          if (!c.service.isDemo)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                tr.recPrivacy,
                style: const TextStyle(fontSize: 12, color: AppTheme.muted),
              ),
            ),
          FilledButton(
            key: const Key('recommend-button'),
            onPressed: c.isBusy || c.inputIssue != null
                ? null
                : () => c.recommend(note: noteController.text),
            child: Text(
              c.phase == RecommendationPhase.requesting
                  ? tr.recPreparing
                  : tr.recAsk,
            ),
          ),
          if (c.inputIssue != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                c.inputIssue!,
                style: const TextStyle(color: AppTheme.danger, fontSize: 13),
              ),
            ),
          if (widget.onEditContext != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: c.isBusy ? null : edit,
              child: Text(tr.recManage),
            ),
          ],
        ],
      ),
    );
  }

  Widget _options() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        tr.recTimeQuestion,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: ({10, 20, 30, 45, c.maxMinutes}.toList()..sort())
            .map(
              (minutes) => ChoiceChip(
                label: Text(tr.recMinutes(minutes)),
                selected: c.maxMinutes == minutes,
                showCheckmark: false,
                onSelected: c.isBusy
                    ? null
                    : (_) => c.setOptions(minutes: minutes),
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 12),
      // 화면 전체가 아니라 카드 안의 너비를 보고 질문과 조절 버튼을 배치한다.
      LayoutBuilder(
        builder: (context, constraints) {
          final question = Text(
            tr.recServingsQuestion,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          );
          final controls = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: tr.recFewer,
                onPressed: c.isBusy || c.servings <= 1
                    ? null
                    : () => c.setOptions(people: c.servings - 1),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Flexible(
                child: Text(
                  tr.recServings(c.servings),
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: tr.recMore,
                onPressed: c.isBusy || c.servings >= 6
                    ? null
                    : () => c.setOptions(people: c.servings + 1),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          );
          if (constraints.maxWidth < 320) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [question, const SizedBox(height: 8), controls],
            );
          }
          return Row(
            children: [
              Expanded(child: question),
              controls,
            ],
          );
        },
      ),
    ],
  );

  List<Widget> _result({required bool wide}) {
    switch (c.phase) {
      case RecommendationPhase.requesting:
        return [
          Semantics(
            liveRegion: true,
            child: _message(
              null,
              tr.recLoadingTitle,
              tr.recLoadingBody,
              tall: wide,
              top: const Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              ),
            ),
          ),
        ];
      case RecommendationPhase.failure:
        final f = c.failure;
        if (f == null) return [];
        return [
          _message(
            null,
            tr.recErrorTitle,
            f.message,
            tall: wide,
            // 429(사용하는 사람이 많음)면 사람마다 다른 시간을 센 뒤 다시 시도 (2026-12-02).
            action: f.retryable
                ? CooldownRetryButton(
                    key: const Key('retry-button'),
                    seconds: f.kind == RecommendationFailureKind.rateLimit
                        ? rateLimitWaitSeconds()
                        : 0,
                    label: tr.commonRetry,
                    onPressed: c.retry,
                  )
                : null,
          ),
        ];
      case RecommendationPhase.empty:
        return [
          _message(
            Icons.search_off_outlined,
            tr.recEmptyTitle,
            tr.recEmptyBody,
            tall: wide,
          ),
        ];
      case RecommendationPhase.success:
        return [
          Text(
            tr.recResultsTitle(c.recipes.length),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            tr.recMissingNote,
            style: const TextStyle(color: AppTheme.muted, fontSize: 13),
          ),
          const SizedBox(height: 16),
          ...c.recipes.map(_recipeCard),
          // 지금 보이는 메뉴는 기록에 들어가 있어서, 다시 요청하면 다른 메뉴가 나온다.
          Align(
            alignment: wide ? Alignment.centerRight : Alignment.center,
            child: SizedBox(
              width: wide ? 236 : double.infinity,
              child: OutlinedButton(
                key: const Key('recommend-another'),
                onPressed: c.isBusy ? null : c.recommendAnother,
                child: Text(tr.recAnother),
              ),
            ),
          ),
        ];
      case RecommendationPhase.ready:
        // 아직 추천 전: 오른쪽 칸에 안내 (넓은 화면만).
        return [
          if (wide)
            _message(
              Icons.restaurant_menu_outlined,
              tr.recHeroTitle,
              tr.recHeroBody,
              tall: true,
            ),
        ];
      case RecommendationPhase.loadingContext:
        return [];
    }
  }

  void _open(Recipe recipe) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          RecipeDetailScreen(recipe: recipe, onCooked: widget.onCooked),
    ),
  );

  /// 결과 카드: 이름, 시간·인분·난이도, 이유, 살 재료, [레시피 보기] (디자인 7쪽).
  Widget _recipeCard(Recipe recipe) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('recipe-${recipe.id}'),
        onTap: () => _open(recipe),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recipe.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                tr.recipeMeta(
                  recipe.minutes,
                  recipe.servings,
                  trValue(recipe.difficulty),
                ),
                style: const TextStyle(fontSize: 14, color: AppTheme.muted),
              ),
              const SizedBox(height: 16),
              Text(recipe.reason, style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      recipe.missingIngredients.isNotEmpty
                          ? tr.recMissing(
                              recipe.missingIngredients
                                  .map((e) => trValue(e.name))
                                  .join(', '),
                            )
                          : tr.recAllOwned,
                      style: TextStyle(
                        fontSize: 13,
                        color: recipe.missingIngredients.isNotEmpty
                            ? AppTheme.muted
                            : AppTheme.green,
                      ),
                    ),
                  ),
                  // 예상 금액 표시는 2026-12-02 도원 결정으로 뺐다(가게마다 가격이 달라서).
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 175,
                    child: OutlinedButton(
                      onPressed: () => _open(recipe),
                      child: Text(tr.recViewRecipe.replaceAll('→', '').trim()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );

  /// 결과 칸의 안내 카드(불러오는 중·실패·빈 결과·추천 전). 넓은 화면에선 키가 크고 가운데 정렬.
  Widget _message(
    IconData? icon,
    String title,
    String body, {
    Widget? action,
    Widget? top,
    bool tall = false,
  }) => Card(
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: tall ? 520 : 0),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ?top,
            if (icon != null) ...[
              Icon(icon, size: 40, color: AppTheme.muted),
              const SizedBox(height: 16),
            ],
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.muted, height: 1.6),
            ),
            if (action != null) ...[
              const SizedBox(height: 28),
              SizedBox(width: 320, child: action),
            ],
            if (action != null && widget.onEditContext != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: 320,
                child: OutlinedButton(
                  onPressed: c.isBusy ? null : edit,
                  child: Text(tr.recManage),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
