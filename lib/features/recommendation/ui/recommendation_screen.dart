import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.soup_kitchen_outlined),
            SizedBox(width: 8),
            Text(tr.recTitle),
          ],
        ),
        actions: [
          if (widget.onEditContext != null)
            IconButton(
              tooltip: tr.recManageContext,
              onPressed: c.isBusy ? null : edit,
              icon: const Icon(Icons.tune_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              key: const Key('recommendation-scroll'),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                if (c.service.isDemo) _demoBanner(),
                const SizedBox(height: 18),
                Text(
                  tr.recHeroTitle,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  tr.recHeroBody,
                  style: TextStyle(color: Color(0xff65756b)),
                ),
                const SizedBox(height: 24),
                if (c.phase == RecommendationPhase.loadingContext)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (c.contextError != null)
                  _message(
                    Icons.storage_outlined,
                    tr.recCheckSaved,
                    c.contextError!,
                    action: TextButton(
                      onPressed: c.loadContext,
                      child: Text(tr.commonReload),
                    ),
                  )
                else ...[
                  _contextCard(),
                  const SizedBox(height: 24),
                  _options(),
                  const SizedBox(height: 18),
                  TextField(
                    controller: noteController,
                    enabled: !c.isBusy,
                    maxLength: 500,
                    minLines: 1,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: tr.recNoteLabel,
                      hintText: tr.recNoteHint,
                      prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!c.service.isDemo)
                    Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Text(
                        tr.recPrivacy,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xff65756b),
                        ),
                      ),
                    ),
                  FilledButton.icon(
                    key: const Key('recommend-button'),
                    onPressed: c.isBusy || c.inputIssue != null
                        ? null
                        : () => c.recommend(note: noteController.text),
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        c.phase == RecommendationPhase.requesting
                            ? tr.recPreparing
                            : tr.recAsk,
                      ),
                    ),
                  ),
                  if (c.inputIssue != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        c.inputIssue!,
                        style: const TextStyle(color: Color(0xff8d4d24)),
                      ),
                    ),
                  const SizedBox(height: 28),
                  ..._result(),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _demoBanner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xffe5eee6),
      borderRadius: BorderRadius.circular(12),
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

  Widget _contextCard() {
    final data = c.contextData!;
    final survey = data.survey;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.kitchen_outlined, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tr.recFridge(data.ingredients.length),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (widget.onEditContext != null)
                  TextButton(
                    onPressed: c.isBusy ? null : edit,
                    child: Text(tr.recManage),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (data.ingredients.isEmpty)
              Text(tr.recNoIngredients)
            else
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: data.ingredients.map((item) {
                  final days = item.daysLeft(c.clock());
                  final expiry = days == null
                      ? ''
                      : days < 0
                      ? tr.recExpired
                      : days == 0
                      ? tr.recExpiresToday
                      : days <= 3
                      ? ' · D-$days'
                      : '';
                  return Chip(
                    backgroundColor: days != null && days <= 3
                        ? const Color(0xffffeddf)
                        : const Color(0xffeff3ee),
                    side: BorderSide.none,
                    label: Text(
                      '${trValue(item.name)}$expiry',
                      style: const TextStyle(fontSize: 12),
                    ),
                  );
                }).toList(),
              ),
            if (c.expiredCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  tr.recExpiredExcluded(c.expiredCount),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xff8d4d24),
                  ),
                ),
              ),
            const Divider(height: 28),
            Text(
              survey == null
                  ? tr.recNoSurvey
                  : '${survey.diet.split(', ').map(trValue).join(', ')} · ${trValue(survey.spiceLevel)} · ${trValue(survey.skillLevel)}',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            if (survey != null) ...[
              const SizedBox(height: 6),
              Text(
                tr.recAllergies(
                  survey.allergies.isEmpty
                      ? tr.recNone
                      : survey.allergies.map(trValue).join(', '),
                ),
                style: const TextStyle(fontSize: 12, color: Color(0xff65756b)),
              ),
              if (survey.dislikes.isNotEmpty)
                Text(
                  tr.recDislikes(survey.dislikes.map(trValue).join(', ')),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xff65756b),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _options() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        tr.recTimeQuestion,
        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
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
                onSelected: c.isBusy
                    ? null
                    : (_) => c.setOptions(minutes: minutes),
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: Text(
              tr.recServingsQuestion,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          IconButton(
            tooltip: tr.recFewer,
            onPressed: c.isBusy || c.servings <= 1
                ? null
                : () => c.setOptions(people: c.servings - 1),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          Text(tr.recServings(c.servings)),
          IconButton(
            tooltip: tr.recMore,
            onPressed: c.isBusy || c.servings >= 6
                ? null
                : () => c.setOptions(people: c.servings + 1),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    ],
  );
  List<Widget> _result() {
    switch (c.phase) {
      case RecommendationPhase.requesting:
        return [
          Semantics(
            liveRegion: true,
            child: _message(
              Icons.soup_kitchen_outlined,
              tr.recLoadingTitle,
              tr.recLoadingBody,
              action: const Padding(
                padding: EdgeInsets.all(12),
                child: CircularProgressIndicator(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(
            2,
            (_) => Container(
              height: 90,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xffe8ede7),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ];
      case RecommendationPhase.failure:
        final f = c.failure;
        if (f == null) return [];
        return [
          _message(
            Icons.cloud_off_outlined,
            tr.recErrorTitle,
            f.message,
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
          ),
        ];
      case RecommendationPhase.success:
        return [
          Text(
            tr.recResultsTitle(c.recipes.length),
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            tr.recMissingNote,
            style: TextStyle(color: Color(0xff65756b), fontSize: 13),
          ),
          const SizedBox(height: 16),
          ...c.recipes.asMap().entries.map((e) => _recipeCard(e.value, e.key)),
          // 지금 보이는 메뉴는 기록에 들어가 있어서, 다시 요청하면 다른 메뉴가 나온다.
          OutlinedButton.icon(
            key: const Key('recommend-another'),
            onPressed: c.isBusy ? null : c.recommendAnother,
            icon: const Icon(Icons.shuffle),
            label: Text(tr.recAnother),
          ),
        ];
      case RecommendationPhase.ready:
      case RecommendationPhase.loadingContext:
        return [];
    }
  }

  Widget _recipeCard(Recipe recipe, int index) => Card(
    margin: const EdgeInsets.only(bottom: 16),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      key: Key('recipe-${recipe.id}'),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              RecipeDetailScreen(recipe: recipe, onCooked: widget.onCooked),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: [
                      const Color(0xffffead4),
                      const Color(0xffe3eddb),
                      const Color(0xfff7e3df),
                    ][index % 3],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    [
                      Icons.rice_bowl_outlined,
                      Icons.restaurant_outlined,
                      Icons.ramen_dining_outlined,
                    ][index % 3],
                    color: const Color(0xff475b42),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        tr.recipeMeta(
                          recipe.minutes,
                          recipe.servings,
                          trValue(recipe.difficulty),
                        ),
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xff65756b),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(recipe.reason),
            const SizedBox(height: 12),
            if (recipe.missingIngredients.isNotEmpty)
              Text(
                tr.recMissing(
                  recipe.missingIngredients
                      .map((e) => trValue(e.name))
                      .join(', '),
                ),
                style: const TextStyle(fontSize: 12, color: Color(0xff8d4d24)),
              )
            else
              Text(
                tr.recAllOwned,
                style: TextStyle(fontSize: 12, color: Color(0xff21634e)),
              ),
            // 예상 금액 표시는 2026-12-02 도원 결정으로 뺐다(가게마다 가격이 달라서).
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                tr.recViewRecipe,
                style: TextStyle(
                  color: Color(0xff21634e),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  Widget _message(IconData icon, String title, String body, {Widget? action}) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(icon, size: 40, color: const Color(0xff65756b)),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                body,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xff65756b)),
              ),
              if (action != null) ...[const SizedBox(height: 14), action],
            ],
          ),
        ),
      );
}
