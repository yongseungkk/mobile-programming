import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

import 'ingredient.dart';
import 'ingredient_category.dart';
import 'ingredient_controller.dart';
import 'package:cooking/l10n/l10n.dart';

class IngredientPage extends StatefulWidget {
  const IngredientPage({
    super.key,
    required this.controller,
    this.onGetRecipes,
  });
  final IngredientController controller;

  /// 오른쪽 [메뉴 추천받기]를 누르면 부른다(홈에서 추천 탭으로 이동, 2026-12-07 디자인).
  final VoidCallback? onGetRecipes;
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
            style: FilledButton.styleFrom(backgroundColor: AppTheme.danger),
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

  /// 목록 한 줄: 체크박스 + 이름 + ⋮ 메뉴, 아래 얇은 선 (디자인 4쪽).
  Widget _itemRow(Ingredient item, bool enabled) => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppTheme.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: CheckboxListTile(
            key: ValueKey(item.id),
            value: item.selected,
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: const EdgeInsets.symmetric(horizontal: 6),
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
          icon: const Icon(Icons.more_vert, color: AppTheme.muted),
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
            PopupMenuItem(value: 'category', child: Text(tr.ingChangeCategory)),
            PopupMenuItem(value: 'delete', child: Text(tr.ingRemove)),
          ],
        ),
      ],
    ),
  );

  /// [전체 n] / [보유 n] 두 칸 (디자인의 All / Selected 버튼).
  Widget _filterButton(String label, bool selected, VoidCallback onTap) =>
      SizedBox(
        height: 42,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(120, 42),
            backgroundColor: selected ? AppTheme.greenSoft : Colors.white,
            foregroundColor: selected ? AppTheme.green : AppTheme.muted,
            side: BorderSide(color: selected ? AppTheme.green : AppTheme.line),
            textStyle: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
          child: Semantics(selected: selected, child: Text(label)),
        ),
      );

  /// 왼쪽: 재료 추가, 전체/보유, 분류별 목록 카드, 저장 상태.
  Widget _listColumn(List<Ingredient> visible, bool enabled) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        tr.ingInputLabel,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
      const SizedBox(height: 10),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              key: const Key('ingredientInput'),
              controller: _input,
              focusNode: _focus,
              enabled: enabled,
              maxLength: 50,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: tr.ingInputHint,
                counterText: '',
              ),
              onSubmitted: (_) => _add(),
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 180,
            child: FilledButton(
              onPressed: enabled ? _add : null,
              child: Text(tr.ingAdd),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          _filterButton(
            tr.ingTotal(controller.items.length),
            !_selectedOnly,
            () => setState(() => _selectedOnly = false),
          ),
          _filterButton(
            tr.ingOwned(controller.selectedNames.length),
            _selectedOnly,
            () => setState(() => _selectedOnly = true),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: visible.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 72),
                  child: Text(
                    _selectedOnly ? tr.ingNoneChecked : tr.ingEmpty,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.muted),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 분류별로 묶어서 보여 준다 (도원 추가, 2026-11-30)
                    for (final category in IngredientCategory.values)
                      if (visible.any((e) => categoryOf(e) == category)) ...[
                        Padding(
                          key: ValueKey('category-${category.name}'),
                          padding: const EdgeInsets.fromLTRB(6, 14, 6, 4),
                          child: Text(
                            '${category.label} · ${visible.where((e) => categoryOf(e) == category).length}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.muted,
                            ),
                          ),
                        ),
                        for (final item in visible.where(
                          (e) => categoryOf(e) == category,
                        ))
                          _itemRow(item, enabled),
                      ],
                  ],
                ),
        ),
      ),
      const SizedBox(height: 14),
      Semantics(
        liveRegion: true,
        child: Text(
          controller.busy ? tr.ingSaving : controller.error ?? tr.ingSaved,
          style: TextStyle(
            fontSize: 13,
            color: controller.error == null
                ? AppTheme.muted
                : Theme.of(context).colorScheme.error,
          ),
        ),
      ),
    ],
  );

  /// 오른쪽: 고른 재료, 개수, [메뉴 추천받기] (디자인 4쪽, 넓은 화면만).
  Widget _selectedPanel() {
    final names = controller.selectedNames;
    return Column(
      key: const Key('selected-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: tr.ingSelectedTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (names.isEmpty)
                Text(
                  tr.ingNoneSelected,
                  style: const TextStyle(color: AppTheme.muted),
                )
              else
                for (final name in names)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      trValue(name),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 16),
              Text(
                tr.ingSelectedCount(names.length),
                style: const TextStyle(color: AppTheme.muted, fontSize: 13),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: names.isEmpty || widget.onGetRecipes == null
                    ? null
                    : widget.onGetRecipes,
                child: Text(tr.ingGetRecipes),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '${tr.ingCheckedNote}\n${tr.ingAutoSaveNote}',
          style: const TextStyle(
            color: AppTheme.muted,
            fontSize: 13,
            height: 1.8,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => LayoutBuilder(
      builder: (context, box) {
        final visible = controller.items
            .where((e) => !_selectedOnly || e.selected)
            .toList();
        final enabled = controller.ready && !controller.busy;
        final wide = AppTheme.isWide(context);
        final twoCols = AppTheme.twoColumns(box);
        return Scaffold(
          body: SafeArea(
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
                : ListView(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 36 : 16,
                      wide ? 28 : 16,
                      wide ? 36 : 16,
                      32,
                    ),
                    children: [
                      PageHeader(title: tr.ingTitle, subtitle: tr.ingHeading),
                      if (twoCols)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 74,
                              child: _listColumn(visible, enabled),
                            ),
                            const SizedBox(width: 34),
                            Expanded(flex: 35, child: _selectedPanel()),
                          ],
                        )
                      else ...[
                        _listColumn(visible, enabled),
                        // 옆 메뉴가 있는 태블릿인데 폭이 모자라 1단이면, 고른 재료·레시피 받기 칸을 아래에 둔다 (2026-12-08).
                        if (wide) ...[
                          const SizedBox(height: 24),
                          _selectedPanel(),
                        ],
                      ],
                    ],
                  ),
          ),
        );
      },
    ),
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
