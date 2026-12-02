import 'package:flutter/foundation.dart';

import 'ingredient.dart';
import 'ingredient_repository.dart';
import 'package:cooking/l10n/l10n.dart';

class IngredientController extends ChangeNotifier {
  IngredientController(
    this.repository, {
    this.defaults = defaultIngredientNames,
  });
  final IngredientRepository repository;
  final List<String> defaults;
  IngredientSnapshot _snapshot = IngredientSnapshot(
    items: [],
    seenDefaults: {},
  );
  bool busy = false;
  bool ready = false;
  String? error;
  bool _disposed = false;
  int _sequence = 0;

  List<Ingredient> get items => _snapshot.items;
  List<String> get selectedNames =>
      List.unmodifiable(items.where((e) => e.selected).map((e) => e.name));

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  Future<void> initialize() async {
    if (busy || ready) return;
    busy = true;
    error = null;
    _emit();
    try {
      final stored = await repository.load();
      final next = [...?stored?.items];
      final seen = {...?stored?.seenDefaults};
      for (final name in defaults) {
        final key = ingredientKey(name);
        if (key.isEmpty || !seen.add(key)) continue;
        if (!next.any((e) => ingredientKey(e.name) == key)) {
          next.add(Ingredient(id: 'default:$key', name: displayName(name)));
        }
      }
      final merged = IngredientSnapshot(items: next, seenDefaults: seen);
      if (stored == null || seen.length != stored.seenDefaults.length) {
        await repository.save(merged);
      }
      _snapshot = merged;
      ready = true;
    } catch (_) {
      error = tr.ingLoadError;
    } finally {
      busy = false;
      _emit();
    }
  }

  String? _validate(String name, {String? excluding}) {
    final key = ingredientKey(name);
    if (key.isEmpty) return tr.ingNameRequired;
    if (name.runes.length > 50) return tr.ingNameTooLong;
    if (items.any((e) => e.id != excluding && ingredientKey(e.name) == key)) {
      return tr.ingDuplicate;
    }
    return null;
  }

  Future<String?> _commit(List<Ingredient> next) async {
    if (busy || !ready) return tr.ingNotReady;
    busy = true;
    error = null;
    _emit();
    try {
      final candidate = IngredientSnapshot(
        items: next,
        seenDefaults: _snapshot.seenDefaults,
      );
      await repository.save(candidate);
      _snapshot = candidate;
      return null;
    } catch (_) {
      error = tr.ingSaveError;
      return error;
    } finally {
      busy = false;
      _emit();
    }
  }

  /// null이면 저장 성공, 문자열이면 화면에 표시할 오류 메시지야.
  /// 쉼표(`,` `，` `、`)로 적으면 여러 재료를 한 번에 추가한다(도원 추가, 2026-12-02).
  /// 이미 있거나 비어 있는 이름은 건너뛰고, 하나도 추가할 게 없으면 첫 오류를 돌려준다.
  Future<String?> add(String input) async {
    final parts = input.split(RegExp(r'[,，、]'));
    final added = <Ingredient>[];
    final seen = <String>{};
    String? firstError;
    for (final part in parts) {
      final name = displayName(part);
      if (parts.length > 1 && ingredientKey(name).isEmpty) continue;
      final validation =
          _validate(name) ??
          (seen.add(ingredientKey(name)) ? null : tr.ingDuplicate);
      if (validation != null) {
        firstError ??= validation;
        continue;
      }
      added.add(
        Ingredient(
          id: 'custom:${DateTime.now().microsecondsSinceEpoch}:${_sequence++}',
          name: name,
          selected: true,
        ),
      );
    }
    if (added.isEmpty) return firstError ?? tr.ingNameRequired;
    return _commit([...items, ...added]);
  }

  Future<String?> rename(String id, String input) async {
    if (!items.any((e) => e.id == id)) return tr.ingNotFound;
    final name = displayName(input);
    final validation = _validate(name, excluding: id);
    if (validation != null) return validation;
    return _commit(
      items.map((e) => e.id == id ? e.copyWith(name: name) : e).toList(),
    );
  }

  Future<String?> select(String id, bool selected) async {
    if (!items.any((e) => e.id == id)) return tr.ingNotFound;
    return _commit(
      items
          .map((e) => e.id == id ? e.copyWith(selected: selected) : e)
          .toList(),
    );
  }

  /// 분류를 바꾼다. [category]가 null이면 자동 분류로 돌아간다. (도원 추가)
  Future<String?> setCategory(String id, String? category) async {
    if (!items.any((e) => e.id == id)) return tr.ingNotFound;
    return _commit(
      items
          .map((e) => e.id == id ? e.copyWith(category: () => category) : e)
          .toList(),
    );
  }

  Future<String?> delete(String id) async {
    if (!items.any((e) => e.id == id)) return tr.ingNotFound;
    return _commit(items.where((e) => e.id != id).toList());
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
