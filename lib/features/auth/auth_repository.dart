class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
  });
  final String id;
  final String email;
  final String displayName;
}

abstract interface class AuthRepository {
  AppUser? get currentUser;
  Stream<AppUser?> get authStateChanges;
  Future<void> signIn({required String email, required String password});

  /// True only when Supabase returns a signed-in session.
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  });
  Future<void> resendSignup(String email);
  Future<void> signOut();

  /// 계정 이름(닉네임)을 바꾼다. 마이페이지 프로필 수정에서 부른다.
  /// 바꾼 뒤의 사용자 정보를 돌려준다. 이미 쓴 글·댓글의 이름은 그대로다.
  Future<AppUser> updateDisplayName(String displayName);

  /// 지금 로그인 세션의 토큰. 추천 서버가 로그인한 사용자인지 확인할 때 쓴다.
  /// 로그인하지 않았거나 세션을 새로 받지 못하면 null.
  Future<String?> accessToken();
}
