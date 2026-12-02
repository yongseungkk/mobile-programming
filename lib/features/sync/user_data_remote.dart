import 'dart:typed_data';

/// 계정별 앱 데이터를 서버(Supabase)에 저장하는 곳 (2026-12-01).
///
/// 종류(kind): `ingredients`, `my_page`, `recent_recipes`.
/// 프로필 사진은 JSON에 넣지 않고 따로 올린다.
abstract interface class UserDataRemote {
  /// 저장된 JSON. 아직 없으면 null. 서버에 못 닿으면 예외.
  Future<Map<String, dynamic>?> load(String kind);
  Future<void> save(String kind, Map<String, dynamic> data);

  Future<void> uploadPhoto(Uint8List png);

  /// 저장된 프로필 사진. 없으면 null.
  Future<Uint8List?> downloadPhoto();
  Future<void> deletePhoto();
}

/// 서버 데이터 종류 이름.
abstract final class UserDataKind {
  static const ingredients = 'ingredients';
  static const myPage = 'my_page';
  static const recentRecipes = 'recent_recipes';
}
