import 'package:flutter/material.dart';

import 'ingredient.dart';
import 'ingredient_category.dart';
import 'ingredient_controller.dart';
import 'package:cooking/l10n/l10n.dart';

class IngredientPage extends StatefulWidget {
  const IngredientPage({super.key, required this.controller});
  final IngredientController controller;
  @override
  State<IngredientPage> createState() => _IngredientPageState();
}

class _IngredientPageState extends State<IngredientPage> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  bool _selectedOnly = false;
  IngredientController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    controller.initialize();
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _add() async {
    final result = await controller.add(_input.text);
    if (!mounted) return;
    if (result == null) {
      _input.clear();
      _focus.requestFocus();
    }
    _message(result ?? tr.ingAdded);
  }

  Future<void> _edit(Ingredient item) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(controller: controller, item: item),
    );
    if (result != null) _message(result);
  }

  Future<void> _delete(Ingredient item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.ingDeleteTitle),
        content: Text(tr.ingDeleteBody(trValue(item.name))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final result = await controller.delete(item.id);
    _message(result ?? tr.ingDeleted);
  }

  Future<void> _changeCategory(Ingredient item) async {
    final current = IngredientCategory.fromName(item.category);
    final guessed = guessCategory(item.name);
    // 다이얼로그 결과: 'auto'면 자동 분류로, 그 밖에는 분류 이름.
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(tr.ingCategoryTitle(trValue(item.name))),
        children: [
          ListTile(
            key: const Key('category-auto'),
            leading: Icon(
              current == null ? Icons.check : Icons.auto_awesome_outlined,
            ),
            title: Text(tr.ingCategoryAuto(guessed.label)),
            onTap: () => Navigator.pop(context, 'auto'),
          ),
          for (final category in IngredientCategory.values)
            ListTile(
              key: Key('category-pick-${category.name}'),
              leading: Icon(
                current == category ? Icons.check : Icons.label_outline,
              ),
              title: Text(category.label),
              onTap: () => Navigator.pop(context, category.name),
            ),
        ],
      ),
    );
    if (picked == null || !mounted) return;
    final result = await controller.setCategory(
      item.id,
      picked == 'auto' ? null : picked,
    );
    _message(result ?? tr.ingCategoryChanged);
  }

  Widget _itemCard(Ingredient item, bool enabled) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Card(
        child: Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                key: ValueKey(item.id),
                value: item.selected,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(trValue(item.name)),
                onChanged: enabled
                    ? (value) async {
                        final result = await controller.select(
                          item.id,
                          value ?? false,
                        );
                        if (result != null) {
                          _message(result);
                        }
                      }
                    : null,
              ),
            ),
            PopupMenuButton<String>(
              enabled: enabled,
              tooltip: tr.ingManage(trValue(item.name)),
              onSelected: (action) {
                if (action == 'edit') {
                  _edit(item);
                } else if (action == 'category') {
                  _changeCategory(item);
                } else {
                  _delete(item);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(tr.ingRename)),
                PopupMenuItem(
                  value: 'category',
                  child: Text(tr.ingChangeCategory),
                ),
                PopupMenuItem(value: 'delete', child: Text(tr.ingRemove)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final visible = controller.items
          .where((e) => !_selectedOnly || e.selected)
          .toList();
      final enabled = controller.ready && !controller.busy;
      return Scaffold(
        appBar: AppBar(title: Text(tr.ingTitle)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: !controller.ready
                  ? Center(
                      child: controller.busy
                          ? const CircularProgressIndicator()
                          : Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(controller.error ?? tr.ingPreparing),
                                  const SizedBox(height: 16),
                                  FilledButton(
                                    onPressed: controller.initialize,
                                    child: Text(tr.commonRetry),
                                  ),
                                ],
                              ),
                            ),
                    )
                  : CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  tr.ingHeading,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(tr.ingIntro),
                                const SizedBox(height: 24),
                                TextField(
                                  key: const Key('ingredientInput'),
                                  controller: _input,
                                  focusNode: _focus,
                                  enabled: enabled,
                                  maxLength: 50,
                                  textInputAction: TextInputAction.done,
                                  decoration: InputDecoration(
                                    labelText: tr.ingInputLabel,
                                    hintText: tr.ingInputHint,
                                    border: OutlineInputBorder(),
                                  ),
                                  onSubmitted: (_) => _add(),
                                ),
                                FilledButton.icon(
                                  onPressed: enabled ? _add : null,
                                  icon: const Icon(Icons.add),
                                  label: Text(tr.ingAdd),
                                ),
                                const SizedBox(height: 16),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    FilterChip(
                                      label: Text(
                                        tr.ingTotal(controller.items.length),
                                      ),
                                      selected: !_selectedOnly,
                                      onSelected: (_) =>
                                          setState(() => _selectedOnly = false),
                                    ),
                                    FilterChip(
                                      label: Text(
                                        tr.ingOwned(
                                          controller.selectedNames.length,
                                        ),
                                      ),
                                      selected: _selectedOnly,
                                      onSelected: (_) =>
                                          setState(() => _selectedOnly = true),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    controller.busy
                                        ? tr.ingSaving
                                        : controller.error ?? tr.ingSaved,
                                    style: TextStyle(
                                      color: controller.error == null
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                          : Theme.of(context).colorScheme.error,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (visible.isEmpty)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Text(
                                _selectedOnly ? tr.ingNoneChecked : tr.ingEmpty,
                              ),
                            ),
                          ),
                        // 분류별로 묶어서 보여 준다 (도원 추가, 2026-11-30)
                        for (final category in IngredientCategory.values)
                          if (visible.any(
                            (e) => categoryOf(e) == category,
                          )) ...[
                            SliverToBoxAdapter(
                              child: Padding(
                                key: ValueKey('category-${category.name}'),
                                padding: const EdgeInsets.fromLTRB(
                                  24,
                                  16,
                                  24,
                                  6,
                                ),
                                child: Text(
                                  '${category.label} · ${visible.where((e) => categoryOf(e) == category).length}',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                            ),
                            SliverList.list(
                              children: [
                                for (final item in visible.where(
                                  (e) => categoryOf(e) == category,
                                ))
                                  _itemCard(item, enabled),
                              ],
                            ),
                          ],
                        const SliverToBoxAdapter(child: SizedBox(height: 32)),
                      ],
                    ),
            ),
          ),
        ),
      );
    },
  );
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.controller, required this.item});
  final IngredientController controller;
  final Ingredient item;
  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _text = TextEditingController(text: widget.item.name);
  String? _error;
  bool _saving = false;
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.controller.rename(widget.item.id, _text.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, tr.ingRenamed);
    } else {
      setState(() {
        _saving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: Text(tr.ingRenameTitle),
      content: TextField(
        controller: _text,
        autofocus: true,
        enabled: !_saving,
        maxLength: 50,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: tr.ingNameLabel,
          errorText: _error,
          errorMaxLines: 4,
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(tr.commonCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? tr.commonSaving : tr.commonSave),
        ),
      ],
    ),
  );
}
