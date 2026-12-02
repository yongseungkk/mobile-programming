/// 두 기기에서 고친 서버 JSON을 합친다 (2026-12-02).
///
/// [base]: 이 기기가 마지막으로 알던 내용, [mine]: 지금 저장하려는 내용,
/// [theirs]: 지금 서버에 있는 내용(다른 기기가 바꿨을 수 있음).
///
/// - 한쪽만 바뀐 값은 바뀐 쪽을 쓴다.
/// - 맵은 키별로, `id`가 있는 맵 목록(식재료)은 항목별로, 글자 목록(최근 메뉴)은
///   추가·삭제를 합친다.
/// - 같은 값을 둘 다 바꿨거나 한쪽은 지우고 다른 쪽은 고쳤으면 [mine]을 따른다.
Map<String, dynamic> mergeJson(
  Map<String, dynamic> base,
  Map<String, dynamic> mine,
  Map<String, dynamic> theirs,
) => _mergeMaps(base, mine, theirs);

/// 키가 없거나 항목이 지워진 상태.
const Object _missing = _Missing();

class _Missing {
  const _Missing();
}

Object? _merge(Object? base, Object? mine, Object? theirs) {
  if (jsonEquals(mine, base)) return theirs;
  if (jsonEquals(theirs, base) || jsonEquals(mine, theirs)) return mine;
  if (mine is Map && theirs is Map) {
    return _mergeMaps(base is Map ? base : const {}, mine, theirs);
  }
  if (mine is List && theirs is List) {
    final baseList = base is List ? base : const [];
    if (_isIdList(mine) && _isIdList(theirs) && _isIdList(baseList)) {
      return _mergeById(baseList, mine, theirs);
    }
    if (_isScalarList(mine) && _isScalarList(theirs)) {
      return _mergeScalars(baseList, mine, theirs);
    }
  }
  return mine;
}

Map<String, dynamic> _mergeMaps(Map base, Map mine, Map theirs) {
  final result = <String, dynamic>{};
  for (final key in {...mine.keys, ...theirs.keys, ...base.keys}) {
    final value = _merge(
      base.containsKey(key) ? base[key] : _missing,
      mine.containsKey(key) ? mine[key] : _missing,
      theirs.containsKey(key) ? theirs[key] : _missing,
    );
    if (!identical(value, _missing)) result[key as String] = value;
  }
  return result;
}

bool _isIdList(List list) =>
    list.every((e) => e is Map && e['id'] is String);

bool _isScalarList(List list) => list.every((e) => e is! Map && e is! List);

List<Object?> _mergeById(List base, List mine, List theirs) {
  Map<String, Object?> byId(List list) => {
    for (final e in list) (e as Map)['id'] as String: e,
  };
  final b = byId(base), m = byId(mine), t = byId(theirs);
  final result = <Object?>[];
  // 이 기기 순서를 따르고, 다른 기기에만 있는 항목은 뒤에 붙인다.
  for (final id in {...m.keys, ...t.keys, ...b.keys}) {
    final value = _merge(
      b.containsKey(id) ? b[id] : _missing,
      m.containsKey(id) ? m[id] : _missing,
      t.containsKey(id) ? t[id] : _missing,
    );
    if (!identical(value, _missing)) result.add(value);
  }
  return result;
}

List<Object?> _mergeScalars(List base, List mine, List theirs) {
  final removedByMine = base.where((e) => !mine.contains(e)).toSet();
  final removedByTheirs = base.where((e) => !theirs.contains(e)).toSet();
  final result = <Object?>[];
  for (final e in [
    ...mine.where((e) => !removedByTheirs.contains(e)),
    ...theirs.where((e) => !mine.contains(e) && !removedByMine.contains(e)),
  ]) {
    if (!result.contains(e)) result.add(e);
  }
  return result;
}

/// JSON 값 비교. 맵 키 순서는 따지지 않는다(서버 jsonb는 키 순서를 바꾼다).
bool jsonEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !jsonEquals(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!jsonEquals(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is num && b is num) return a == b;
  return a == b;
}
