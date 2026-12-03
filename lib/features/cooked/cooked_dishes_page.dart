import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../community/post_repository.dart';
import '../recommendation/ui/recipe_detail_screen.dart';
import 'cooked_dish_controller.dart';
import 'cooked_share.dart';

/// 마이페이지 → "요리한 메뉴" → 내가 만든 요리 목록. 이름으로 찾고, 누르면 저장된 레시피 그대로.
class CookedDishesPage extends StatefulWidget {
  const CookedDishesPage({super.key, required this.controller, this.posts});
  final CookedDishController controller;

  /// 있으면 아직 공유 안 한 요리에 [공유하기] 버튼을 보여 준다(5단계).
  final PostRepository? posts;

  @override
  State<CookedDishesPage> createState() => _CookedDishesPageState();
}

class _CookedDishesPageState extends State<CookedDishesPage> {
  final _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.controller.load();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  String _date(DateTime d) =>
      '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr.cookedListTitle)),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final c = widget.controller;
          final shown = c.search(_query.text);
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                key: const Key('cooked-search'),
                controller: _query,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: tr.cookedSearchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 16),
              if (!c.loaded)
                const Center(child: CircularProgressIndicator())
              else if (c.items.isEmpty)
                Text(tr.cookedEmpty)
              else if (shown.isEmpty)
                Text(tr.cookedNoMatch)
              else
                for (final dish in shown)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.restaurant_rounded),
                    title: Text(dish.title),
                    subtitle: Text(
                      dish.postId == null
                          ? tr.cookedOn(_date(dish.cookedAt))
                          : '${tr.cookedOn(_date(dish.cookedAt))} · ${tr.cookedShared}',
                    ),
                    trailing: dish.postId == null && widget.posts != null
                        ? IconButton(
                            key: Key('cooked-share-${dish.id}'),
                            tooltip: tr.shareYes,
                            icon: const Icon(Icons.ios_share_rounded),
                            onPressed: () => offerShare(
                              context,
                              dish: dish,
                              posts: widget.posts!,
                              cooked: c,
                              ask: false,
                            ),
                          )
                        : const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RecipeDetailScreen(
                          recipe: dish.toRecipe(),
                          showPantryStatus: false,
                        ),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    ),
  );
}
