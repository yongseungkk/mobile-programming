import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'core/app_config.dart';
import 'core/app_theme.dart';
import 'features/auth/supabase_auth_repository.dart';
import 'features/community/supabase_post_repository.dart';
import 'features/sync/supabase_user_data_remote.dart';
import 'l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 지난번에 고른 언어(한국어/English)를 먼저 불러온다.
  await loadSavedLocale();
  runApp(const _Bootstrap());
}

class _Bootstrap extends StatefulWidget {
  const _Bootstrap();
  @override
  State<_Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<_Bootstrap> {
  late Future<void> _initialization;
  static const _config = AppConfig.fromEnvironment();
  @override
  void initState() {
    super.initState();
    _initialization = _initialize();
  }

  Future<void> _initialize() async {
    if (!_config.isValid) {
      throw StateError('Missing public Supabase configuration');
    }
    await Supabase.initialize(
      url: _config.url,
      publishableKey: _config.publishableKey,
      postgrestOptions: const PostgrestClientOptions(
        requestTimeout: Duration(seconds: 15),
        retryCount: 1,
      ),
      debug: false,
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _initialization,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.done &&
          !snapshot.hasError) {
        final client = Supabase.instance.client;
        final redirect = _config.authRedirectUrl;
        return MyApp(
          authRepository: SupabaseAuthRepository(
            client,
            emailRedirectTo: redirect == null || redirect.isEmpty
                ? null
                : redirect,
          ),
          postRepository: SupabasePostRepository(client),
          // 식재료·마이페이지·최근 추천 메뉴를 계정별로 서버에도 저장한다(기기 간 연동).
          userDataRemote: SupabaseUserDataRemote(client),
          // 가입 후 첫 로그인 때 설문을 바로 띄운다(2026-12-02).
          askSurveyOnFirstLogin: true,
        );
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: appLocale.value,
        supportedLocales: supportedAppLocales,
        localizationsDelegates: appLocalizationsDelegates,
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CookingBrand(),
                      const SizedBox(height: 40),
                      if (!snapshot.hasError) ...[
                        const CircularProgressIndicator(),
                        const SizedBox(height: 24),
                        Text(tr.bootOpening),
                      ] else ...[
                        const Icon(
                          Icons.cloud_off_outlined,
                          size: 48,
                          color: AppTheme.green,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          tr.bootOfflineTitle,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(tr.commonTryLater, textAlign: TextAlign.center),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: () => setState(() {
                            _initialization = _initialize();
                          }),
                          child: Text(tr.commonRetry),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
