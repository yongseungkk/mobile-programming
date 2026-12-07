import 'package:flutter/material.dart';
import '../../../core/app_theme.dart';
import '../models/recipe.dart';
import 'package:cooking/l10n/l10n.dart';

/// [오늘 이걸로 만들었어요]를 눌렀을 때 부르는 함수. null이면 저장 성공, 문자열이면 오류 문구.
typedef CookedCallback = Future<String?> Function(Recipe recipe);

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    this.onCooked,
    this.showPantryStatus = true,
  });
  final Recipe recipe;

  /// 있으면 레시피 아래 [오늘 이걸로 만들었어요] 버튼을 보여 준다 (일주일 식단 4단계, 도원 추가 2026-12-03).
  final CookedCallback? onCooked;

  /// false면 재료의 "냉장고에 있음/사야 함" 표시를 숨긴다(저장된 요리 다시 보기).
  final bool showPantryStatus;
  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> completed = {};
  bool _saving = false;
  bool _cooked = false;

  Future<void> _markCooked() async {
    final onCooked = widget.onCooked;
    if (onCooked == null || _saving || _cooked) return;
    setState(() => _saving = true);
    final error = await onCooked(widget.recipe);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _cooked = error == null;
    });
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error ?? tr.cookedDone)));
  }

  // FreshPlate 디자인(2026-12-07, PDF 8쪽): 뒤로·요리 이름·시간 머리, 왼쪽 재료 카드, 오른쪽 만드는 법 카드.
  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    final wide = AppTheme.isWide(context);
    final missing = r.ingredients.where((i) => i.pantryId == null).length;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            wide ? 36 : 16,
            wide ? 28 : 12,
            wide ? 36 : 16,
            32,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 48),
              child: Text(
                tr.recipeDetailTitle,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.green,
                ),
              ),
            ),
            PageHeader(
              title: r.title,
              subtitle: tr.recipeMeta(
                r.minutes,
                r.servings,
                trValue(r.difficulty),
              ),
              onBack: () => Navigator.of(context).maybePop(),
            ),
            if (r.summary.trim().isNotEmpty) ...[
              Text(
                r.summary,
                style: const TextStyle(fontSize: 15, height: 1.6),
              ),
              const SizedBox(height: 20),
            ],
            WideSplit(
              leftFlex: 37,
              rightFlex: 73,
              left: _ingredientsCard(r, missing),
              right: _stepsCard(r),
            ),
          ],
        ),
      ),
    );
  }

  /// 재료 카드: 이름 — 양(오른쪽 회색), 줄마다 선. 냉장고에 없는 재료는 "사야 해요" 표시.
  Widget _ingredientsCard(Recipe r, int missing) => SectionCard(
    title: tr.recipeIngredients,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final i in r.ingredients)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.line)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trValue(i.name),
                        style: const TextStyle(fontSize: 16),
                      ),
                      if (widget.showPantryStatus) ...[
                        const SizedBox(height: 2),
                        Text(
                          i.pantryId == null
                              ? tr.recipeNeedToBuy
                              : tr.recipeOwnedCheckQty,
                          style: TextStyle(
                            fontSize: 12,
                            color: i.pantryId == null
                                ? AppTheme.danger
                                : AppTheme.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  i.quantity,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 14),
                ),
              ],
            ),
          ),
        if (widget.showPantryStatus && missing == 0) ...[
          const SizedBox(height: 24),
          Text(
            tr.recAllOwned,
            style: const TextStyle(color: AppTheme.green, fontSize: 13),
          ),
        ],
      ],
    ),
  );

  /// 만드는 법 카드: 진행 막대, 단계 체크, 팁, [오늘 이걸로 만들었어요], 알레르기 안내.
  Widget _stepsCard(Recipe r) => SectionCard(
    title: tr.recipeSteps,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: completed.length / r.steps.length,
          minHeight: 6,
          color: AppTheme.green,
          backgroundColor: AppTheme.greenSoft,
        ),
        const SizedBox(height: 8),
        Text(
          tr.recipeProgress(completed.length, r.steps.length),
          style: const TextStyle(color: AppTheme.muted, fontSize: 13),
        ),
        const SizedBox(height: 8),
        ...r.steps.asMap().entries.map(
          (e) => CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: completed.contains(e.key),
            title: Text(
              '${e.key + 1}. ${e.value}',
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            onChanged: (checked) => setState(() {
              checked == true ? completed.add(e.key) : completed.remove(e.key);
            }),
          ),
        ),
        if (completed.length == r.steps.length)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              tr.recipeDone,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: AppTheme.green,
              ),
            ),
          ),
        if (r.tips.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(
            tr.recipeTips,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          ...r.tips.map(
            (t) => Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('• $t', style: const TextStyle(height: 1.5)),
            ),
          ),
        ],
        if (widget.onCooked != null) ...[
          const SizedBox(height: 28),
          FilledButton.icon(
            key: const Key('cooked-button'),
            onPressed: _saving || _cooked ? null : _markCooked,
            icon: Icon(_cooked ? Icons.check : Icons.restaurant_rounded),
            label: Text(_cooked ? tr.cookedDone : tr.cookedButton),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          tr.recipeAllergyWarning,
          style: const TextStyle(fontSize: 12, color: AppTheme.muted),
        ),
      ],
    ),
  );
}
