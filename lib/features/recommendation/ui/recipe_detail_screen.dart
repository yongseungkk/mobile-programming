import 'package:flutter/material.dart';
import '../models/recipe.dart';
import 'package:cooking/l10n/l10n.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipe});
  final Recipe recipe;
  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> completed = {};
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
                  (i) => ListTile(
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
