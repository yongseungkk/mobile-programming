import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/failures.dart';
import '../../core/validators.dart';
import 'auth_repository.dart';
import '../../l10n/l10n.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this.client, {this.emailRedirectTo});
  final SupabaseClient client;
  final String? emailRedirectTo;

  AppUser? _user(User? user) {
    if (user == null) return null;
    final name = user.userMetadata?['display_name'];
    return AppUser(
      id: user.id,
      email: user.email ?? '',
      displayName: name is String && name.trim().isNotEmpty
          ? name.trim()
          : '요리하는 이웃',
    );
  }

  @override
  AppUser? get currentUser => _user(client.auth.currentUser);

  @override
  Stream<AppUser?> get authStateChanges =>
      client.auth.onAuthStateChange.map((state) => _user(state.session?.user));

  @override
  Future<void> signIn({required String email, required String password}) =>
      guard(() async {
        final error =
            Validators.email(email) ??
            Validators.password(password, signingUp: false);
        if (error != null) throw AppFailure(error);
        await client.auth.signInWithPassword(
          email: email.trim(),
          password: password,
        );
      });

  @override
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) => guard(() async {
    final error =
        Validators.email(email) ??
        Validators.password(password, signingUp: true) ??
        Validators.displayName(displayName);
    if (error != null) throw AppFailure(error);
    final response = await client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'display_name': displayName.trim()},
      emailRedirectTo: emailRedirectTo,
    );
    return response.session != null;
  });

  @override
  Future<void> resendSignup(String email) => guard(() async {
    await client.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
      emailRedirectTo: emailRedirectTo,
    );
  });

  @override
  Future<void> signOut() => guard(() async {
    await client.auth.signOut(scope: SignOutScope.local);
  });

  @override
  Future<AppUser> updateDisplayName(String displayName) => guard(() async {
    final error = Validators.displayName(displayName);
    if (error != null) throw AppFailure(error);
    final response = await client.auth.updateUser(
      UserAttributes(data: {'display_name': displayName.trim()}),
    );
    final user = _user(response.user);
    if (user == null) throw AppFailure(tr.errLoginRequired);
    return user;
  });

  @override
  Future<String?> accessToken() async {
    final session = client.auth.currentSession;
    if (session == null) return null;
    if (!session.isExpired) return session.accessToken;
    // 오래 켜 둬서 만료됐으면 한 번 새로 받는다. 실패하면 서버가 401로 알려 준다.
    try {
      return (await client.auth.refreshSession()).session?.accessToken;
    } catch (_) {
      return null;
    }
  }
}
