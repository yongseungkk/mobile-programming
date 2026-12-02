import 'dart:convert';

class AppConfig {
  const AppConfig({
    required this.url,
    required this.publishableKey,
    this.authRedirectUrl,
  });

  const AppConfig.fromEnvironment()
    : url = const String.fromEnvironment(
        'SUPABASE_URL',
        defaultValue: 'https://xtjjkzgocegdecoxxoan.supabase.co',
      ),
      // 받자마자 `flutter run`으로 실행되도록 팀 프로젝트의 공개(publishable) 키를 기본값으로 둔다
      // (2026-12-02). 이 키는 앱에 들어가는 공개용이고, 데이터는 서버 RLS가 지킨다.
      // 비밀 키(sb_secret_...)·OpenRouter 키는 절대 여기에 넣지 않는다.
      publishableKey = const String.fromEnvironment(
        'SUPABASE_PUBLISHABLE_KEY',
        defaultValue: 'sb_publishable_9zJcYWCa49wJ4-g5UdVKBw_zrg1UTv3',
      ),
      authRedirectUrl = const String.fromEnvironment(
        'AUTH_REDIRECT_URL',
        defaultValue: 'io.mope.cooking://auth-callback/',
      );

  final String url;
  final String publishableKey;
  final String? authRedirectUrl;

  bool get isValid {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return false;
    if (publishableKey.startsWith('sb_publishable_')) return true;
    // Legacy public anon JWTs remain supported; privileged JWTs are refused.
    try {
      final payload =
          jsonDecode(
                utf8.decode(
                  base64Url.decode(
                    base64Url.normalize(publishableKey.split('.')[1]),
                  ),
                ),
              )
              as Map<String, dynamic>;
      return payload['role'] == 'anon';
    } catch (_) {
      return false;
    }
  }
}
