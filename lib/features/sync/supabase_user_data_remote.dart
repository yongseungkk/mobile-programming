import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'user_data_remote.dart';

/// Supabase 표 `user_app_data`와 사진 저장소 `community-images`를 쓰는 서버 저장소 (2026-12-01).
/// 표는 supabase/user-app-data-2026-12-01.sql로 만든다. 권한 규칙상 본인 데이터만 보인다.
class SupabaseUserDataRemote implements UserDataRemote {
  SupabaseUserDataRemote(this.client);

  final SupabaseClient client;
  static const table = 'user_app_data';
  static const bucket = 'community-images';

  String get _userId {
    final id = client.auth.currentUser?.id;
    if (id == null) throw StateError('로그인하지 않았어요.');
    return id;
  }

  String get _photoPath => '$_userId/profile.png';

  @override
  Future<Map<String, dynamic>?> load(String kind) async {
    final row = await client
        .from(table)
        .select('data')
        .eq('user_id', _userId)
        .eq('kind', kind)
        .maybeSingle();
    if (row == null) return null;
    final data = row['data'];
    if (data is! Map) throw const FormatException('user_app_data.data');
    return Map<String, dynamic>.from(data);
  }

  @override
  Future<void> save(String kind, Map<String, dynamic> data) =>
      client.from(table).upsert({
        'user_id': _userId,
        'kind': kind,
        'data': data,
      }, onConflict: 'user_id,kind');

  @override
  Future<void> uploadPhoto(Uint8List png) => client.storage
      .from(bucket)
      .uploadBinary(
        _photoPath,
        png,
        fileOptions: const FileOptions(upsert: true, contentType: 'image/png'),
      );

  @override
  Future<Uint8List?> downloadPhoto() async {
    try {
      return await client.storage.from(bucket).download(_photoPath);
    } on StorageException catch (e) {
      final notFound =
          e.statusCode == '404' ||
          e.message.toLowerCase().contains('not found');
      if (notFound) return null;
      rethrow;
    }
  }

  @override
  Future<void> deletePhoto() =>
      client.storage.from(bucket).remove([_photoPath]);
}
