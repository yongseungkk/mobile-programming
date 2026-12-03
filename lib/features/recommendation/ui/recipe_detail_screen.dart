import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    return Scaffold(
      appBar: AppBar(title: Text(tr.recipeDetailTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Icon(
                  Icons.ramen_dining_rounded,
                  size: 72,
                  color: Color(0xff21634e),
                ),
                const SizedBox(height: 20),
                Text(
                  r.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tr.recipeMeta(r.minutes, r.servings, trValue(r.difficulty)),
                ),
                const SizedBox(height: 16),
                Text(r.summary),
                const SizedBox(height: 24),
                _heading(context, tr.recipeIngredients),
                ...r.ingredients.map(
                  (i) => widget.showPantryStatus
                      ? ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            i.pantryId == null
                                ? Icons.shopping_bag_outlined
                                : Icons.check_circle_outline,
                            color: i.pantryId == null
                                ? Colors.deepOrange
                                : const Color(0xff21634e),
                          ),
                          title: Text(trValue(i.name)),
                          subtitle: Text(
                            '${i.quantity} · ${i.pantryId == null ? tr.recipeNeedToBuy : tr.recipeOwnedCheckQty}',
                          ),
                        )
                      : ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.circle, size: 8),
                          title: Text(trValue(i.name)),
                          subtitle: Text(i.quantity),
                        ),
                ),
                const SizedBox(height: 24),
                _heading(context, tr.recipeSteps),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: completed.length / r.steps.length,
                  minHeight: 6,
                ),
                const SizedBox(height: 8),
                Text(tr.recipeProgress(completed.length, r.steps.length)),
                ...r.steps.asMap().entries.map(
                  (e) => CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: completed.contains(e.key),
                    title: Text('${e.key + 1}. ${e.value}'),
                    onChanged: (checked) => setState(() {
                      checked == true
                          ? completed.add(e.key)
                          : completed.remove(e.key);
                    }),
                  ),
                ),
                if (completed.length == r.steps.length)
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      tr.recipeDone,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                if (r.tips.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _heading(context, tr.recipeTips),
                  ...r.tips.map(
                    (t) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('• $t'),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (widget.onCooked != null) ...[
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    key: const Key('cooked-button'),
                    onPressed: _saving || _cooked ? null : _markCooked,
                    icon: Icon(
                      _cooked ? Icons.check : Icons.restaurant_rounded,
                    ),
                    label: Text(_cooked ? tr.cookedDone : tr.cookedButton),
                  ),
                ],
                const SizedBox(height: 24),
                Text(
                  tr.recipeAllergyWarning,
                  style: TextStyle(fontSize: 12, color: Color(0xff5d6962)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, String text) => Text(
    text,
    style: Theme.of(
      context,
    ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
  );
}
