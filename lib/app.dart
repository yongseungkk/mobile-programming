import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/app_theme.dart';
import 'features/auth/auth_gate.dart';
import 'features/auth/auth_repository.dart';
import 'features/community/post_repository.dart';
import 'features/home/home_shell.dart';
import 'features/sync/user_data_remote.dart';
import 'l10n/l10n.dart';

/// MaterialApp에 넣는 번역 설정. 시작 화면(main.dart)과 앱 본체가 함께 쓴다.
const appLocalizationsDelegates = <LocalizationsDelegate<Object>>[
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.authRepository,
    required this.postRepository,
    this.initialTab = HomeTab.ingredients,
    this.userDataRemote,
    this.askSurveyOnFirstLogin = false,
  });
  final AuthRepository authRepository;
  final PostRepository postRepository;

  /// 기기 간 연동 서버. null이면 기기에만 저장한다(데모·테스트).
  final UserDataRemote? userDataRemote;

  /// 로그인 뒤 처음 보일 탭. 테스트에서 특정 탭을 바로 열 때 쓴다.
  final HomeTab initialTab;

  /// 첫 로그인 때 설문이 비어 있으면 설문 화면을 띄운다(실제 앱에서만 켬).
  final bool askSurveyOnFirstLogin;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale>(
    valueListenable: appLocale,
    builder: (context, locale, _) => MaterialApp(
      onGenerateTitle: (_) => tr.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: appLocalizationsDelegates,
      builder: (context, child) => RebuildOnLocaleChange(child: child!),
      home: AuthGate(
        authRepository: authRepository,
        postRepository: postRepository,
        initialTab: initialTab,
        userDataRemote: userDataRemote,
        askSurveyOnFirstLogin: askSurveyOnFirstLogin,
      ),
    ),
  );
}

/// 언어를 바꾸면 열려 있는 모든 화면을 다시 그린다.
/// 화면 글자는 전역 `tr`에서 가져오므로, 상태(입력 중인 글, 열린 탭)는 그대로 두고
/// 그리기만 다시 한다.
class RebuildOnLocaleChange extends StatefulWidget {
  const RebuildOnLocaleChange({super.key, required this.child});
  final Widget child;
  @override
  State<RebuildOnLocaleChange> createState() => _RebuildOnLocaleChangeState();
}

class _RebuildOnLocaleChangeState extends State<RebuildOnLocaleChange> {
  @override
  void initState() {
    super.initState();
    appLocale.addListener(_rebuildAll);
  }

  @override
  void dispose() {
    appLocale.removeListener(_rebuildAll);
    super.dispose();
  }

  void _rebuildAll() {
    if (!mounted) return;
    void mark(Element element) {
      element.markNeedsBuild();
      element.visitChildren(mark);
    }

    (context as Element).visitChildren(mark);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
