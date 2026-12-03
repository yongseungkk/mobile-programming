import 'package:flutter/foundation.dart';

import '../../l10n/l10n.dart';
import '../recommendation/models/recipe.dart';
import 'cooked_dish.dart';
import 'cooked_dish_repository.dart';

/// 만든 요리 기록을 불러오고, 레시피 화면의 [오늘 이걸로 만들었어요]로 더하고, 이름으로 찾는다.
class CookedDishController extends ChangeNotifier {
  CookedDishController(this._repository, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final CookedDishRepository _repository;
  final DateTime Function() _clock;
  CookedDishBook _book = const CookedDishBook(items: []);
  bool loaded = false;
  Object? loadError;
  bool _disposed = false;
  int _sequence = 0;
  Future<void>? _loading;

  List<CookedDish> get items => _book.items;

  /// 마이페이지 "요리한 메뉴" 숫자.
  int get count => _book.items.length;

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    try {
      _book = await _repository.load() ?? const CookedDishBook(items: []);
      loadError = null;
    } catch (error) {
      loadError = error;
    }
    loaded = true;
    _emit();
  }

  /// 레시피를 오늘 만든 요리로 저장한다. null이면 성공, 문자열이면 화면에 보일 오류.
  Future<String?> add(Recipe recipe) async {
    await load();
    if (loadError != null) {
      // 기존 기록을 못 불러온 채 저장하면 기록이 새 것 하나로 덮인다. 한 번 더 불러 보고 안 되면 멈춘다.
      _loading = null;
      await load();
      if (loadError != null) return tr.cookedSaveError;
    }
    final now = _clock();
    final next = _book.adding(
      CookedDish.fromRecipe(
        recipe,
        id: 'cooked:${now.microsecondsSinceEpoch}:${_sequence++}',
        cookedAt: now,
      ),
    );
    try {
      await _repository.save(next);
    } catch (_) {
      return tr.cookedSaveError;
    }
    _book = next;
    _emit();
    return null;
  }

  /// 공유한 글 번호를 그 기록에 남긴다(5단계). null이면 성공, 문자열이면 오류 문구.
  Future<String?> attachPost(String dishId, String postId) async {
    final next = CookedDishBook(
      items: List.unmodifiable([
        for (final d in _book.items) d.id == dishId ? d.withPost(postId) : d,
      ]),
    );
    try {
      await _repository.save(next);
    } catch (_) {
      return tr.cookedSaveError;
    }
    _book = next;
    _emit();
    return null;
  }

  /// 이름으로 찾는다(띄어쓰기·대소문자 무시). 빈 검색어면 전부.
  List<CookedDish> search(String query) {
    final key = _key(query);
    if (key.isEmpty) return items;
    return items
        .where((d) => _key(d.title).contains(key))
        .toList(growable: false);
  }

  static String _key(String s) =>
      s.replaceAll(RegExp(r'\s+'), '').toLowerCase();

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
