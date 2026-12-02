import 'dart:typed_data';

import 'package:cooking/features/sync/user_data_remote.dart';

/// 메모리 서버. failing이면 모든 요청이 실패한다(오프라인 흉내).
class FakeUserDataRemote implements UserDataRemote {
  final rows = <String, Map<String, dynamic>>{};
  Uint8List? photo;
  bool failing = false;

  /// 불러오기만 실패(저장 전 서버 확인 실패 흉내).
  bool failLoads = false;
  int saves = 0;
  int photoUploads = 0;

  void _check() {
    if (failing) throw Exception('offline');
  }

  @override
  Future<Map<String, dynamic>?> load(String kind) async {
    _check();
    if (failLoads) throw Exception('load failed');
    return rows[kind];
  }

  @override
  Future<void> save(String kind, Map<String, dynamic> data) async {
    _check();
    saves++;
    rows[kind] = Map<String, dynamic>.from(data);
  }

  @override
  Future<void> uploadPhoto(Uint8List png) async {
    _check();
    photoUploads++;
    photo = png;
  }

  @override
  Future<Uint8List?> downloadPhoto() async {
    _check();
    return photo;
  }

  @override
  Future<void> deletePhoto() async {
    _check();
    photo = null;
  }
}
