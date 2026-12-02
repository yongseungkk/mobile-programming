import 'package:shared_preferences/shared_preferences.dart';

import 'json_merge.dart';
import 'user_data_remote.dart';

/// 기기 사본 + 서버를 맞추는 규칙 하나 (2026-12-01).
///
/// - 불러오기: 서버에 있으면 서버 내용(기기 사본도 갱신). 서버에 없고 기기에 있으면
///   기기 내용을 서버로 옮김. 서버에 못 닿거나 서버 내용이 깨졌으면 기기 사본.
/// - 저장: 기기 사본 먼저, 그다음 서버. 서버 저장이 실패하면 "아직 못 올림" 표시를 남기고,
///   다음 불러오기 때 서버보다 기기 내용을 먼저 올린다(오프라인 수정이 덮이지 않게).
/// - 두 기기에서 동시에 고치면(2026-12-02 바뀜): 저장 직전에 서버 내용을 다시 읽어,
///   이 기기가 마지막으로 알던 내용과 비교해 양쪽 변경을 합친다([mergeJson]).
///   같은 값을 둘 다 바꿨을 때만 지금 저장하는 쪽이 이긴다.
class SyncedValue<T> {
  SyncedValue({
    required this.userId,
    required this.kind,
    required this.remote,
    required this.readLocal,
    required this.writeLocal,
    required this.toRemote,
    required this.fromRemote,
    SharedPreferencesAsync? preferences,
  }) : _preferences = preferences ?? SharedPreferencesAsync();

  final String userId;
  final String kind;
  final UserDataRemote remote;
  final Future<T?> Function() readLocal;
  final Future<void> Function(T value) writeLocal;

  /// 서버에 보낼 JSON. [fullSync]가 true면 처음 옮기기·재시도처럼
  /// 서버가 무엇을 가졌는지 모르는 경우다(예: 사진도 다시 올리기).
  final Future<Map<String, dynamic>> Function(T value, bool fullSync) toRemote;
  final Future<T> Function(Map<String, dynamic> data) fromRemote;
  final SharedPreferencesAsync _preferences;

  /// 이 기기(화면)가 마지막으로 알던 서버 JSON. 합치기의 기준.
  /// 모르면(서버에 못 닿았거나 대기 중 올리기) null → 합치지 않고 이 기기 내용을 쓴다.
  Map<String, dynamic>? _base;

  String get _pendingKey => 'sync.pending.$kind.$userId';

  Future<bool> _isPending() async =>
      (await _preferences.getBool(_pendingKey)) ?? false;

  Future<void> _setPending(bool value) => value
      ? _preferences.setBool(_pendingKey, true)
      : _preferences.remove(_pendingKey);

  /// 서버에 올리기. 성공하면 true.
  Future<bool> _push(T value, {required bool fullSync}) async {
    try {
      final mine = await toRemote(value, fullSync);
      var data = mine;
      final base = _base;
      if (base != null) {
        final merged = await _mergeWithServer(base, mine);
        if (merged != null) {
          data = merged;
          // 다른 기기 변경이 섞였으면 기기 사본도 합친 내용으로 맞춘다.
          await writeLocal(await fromRemote(merged));
        }
      }
      await remote.save(kind, data);
      // 화면은 아직 [value]를 들고 있으므로 다음 비교 기준도 [value]다.
      _base = mine;
      await _setPending(false);
      return true;
    } catch (_) {
      await _setPending(true);
      return false;
    }
  }

  /// 서버가 [base] 이후에 바뀌었으면 합친 JSON, 아니면 null.
  /// 서버 확인이 실패하면 합치지 않는다(null) — 저장 자체는 막지 않는다.
  Future<Map<String, dynamic>?> _mergeWithServer(
    Map<String, dynamic> base,
    Map<String, dynamic> mine,
  ) async {
    final Map<String, dynamic>? theirs;
    try {
      theirs = await remote.load(kind);
    } catch (_) {
      return null;
    }
    if (theirs == null || jsonEquals(theirs, base)) return null;
    return mergeJson(base, mine, theirs);
  }

  Future<T?> load() async {
    if (await _isPending()) {
      final local = await readLocal();
      if (local == null) {
        await _setPending(false);
      } else {
        await _push(local, fullSync: true);
        return local;
      }
    }
    final Map<String, dynamic>? data;
    try {
      data = await remote.load(kind);
    } catch (_) {
      return readLocal();
    }
    if (data == null) {
      final local = await readLocal();
      if (local != null) await _push(local, fullSync: true);
      return local;
    }
    final T value;
    try {
      value = await fromRemote(data);
    } catch (_) {
      return readLocal();
    }
    await writeLocal(value);
    _base = data;
    return value;
  }

  Future<void> save(T value) async {
    await writeLocal(value);
    await _push(value, fullSync: false);
  }
}
