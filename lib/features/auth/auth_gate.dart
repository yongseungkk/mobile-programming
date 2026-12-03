import 'dart:async';
import 'package:flutter/material.dart';
import 'auth_repository.dart';
import 'auth_page.dart';
import '../community/post_repository.dart';
import '../home/home_shell.dart';
import '../sync/user_data_remote.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.authRepository,
    required this.postRepository,
    this.initialTab = HomeTab.ingredients,
    this.userDataRemote,
    this.askSurveyOnFirstLogin = false,
  });
  final AuthRepository authRepository;
  final PostRepository postRepository;
  final HomeTab initialTab;
  final UserDataRemote? userDataRemote;

  /// 첫 로그인 설문 띄우기(HomeShell로 넘김).
  final bool askSurveyOnFirstLogin;
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late AppUser? _user;
  StreamSubscription<AppUser?>? _subscription;
  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    final source = widget.authRepository;
    _user = source.currentUser;
    _subscription = source.authStateChanges.listen(
      (user) {
        if (mounted && identical(widget.authRepository, source)) {
          setState(() {
            _user = user;
          });
        }
      },
      onError: (Object error) {
        // A retryable token-refresh error does not revoke the SDK session.
        // Preserve open drafts; only an actual null-user event signs out.
      },
    );
  }

  @override
  void didUpdateWidget(covariant AuthGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.authRepository, widget.authRepository)) {
      _subscription?.cancel();
      _listen();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) return AuthPage(repository: widget.authRepository);
    return _SignedInStack(
      key: ValueKey(user.id),
      user: user,
      authRepository: widget.authRepository,
      postRepository: widget.postRepository,
      initialTab: widget.initialTab,
      userDataRemote: widget.userDataRemote,
      askSurveyOnFirstLogin: widget.askSurveyOnFirstLogin,
    );
  }
}

class _SignedInStack extends StatefulWidget {
  const _SignedInStack({
    super.key,
    required this.user,
    required this.authRepository,
    required this.postRepository,
    required this.initialTab,
    this.userDataRemote,
    this.askSurveyOnFirstLogin = false,
  });
  final AppUser user;
  final AuthRepository authRepository;
  final PostRepository postRepository;
  final HomeTab initialTab;
  final UserDataRemote? userDataRemote;
  final bool askSurveyOnFirstLogin;
  @override
  State<_SignedInStack> createState() => _SignedInStackState();
}

class _SignedInStackState extends State<_SignedInStack> {
  final _navigator = GlobalKey<NavigatorState>();
  @override
  Widget build(BuildContext context) => NavigatorPopHandler<void>(
    onPopWithResult: (_) {
      _navigator.currentState?.maybePop();
    },
    child: Navigator(
      key: _navigator,
      onGenerateRoute: (_) => MaterialPageRoute<void>(
        builder: (_) => HomeShell(
          user: widget.user,
          authRepository: widget.authRepository,
          postRepository: widget.postRepository,
          initialTab: widget.initialTab,
          userDataRemote: widget.userDataRemote,
          askSurveyOnFirstLogin: widget.askSurveyOnFirstLogin,
        ),
      ),
    ),
  );
}
