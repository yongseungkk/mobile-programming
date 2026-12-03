import 'package:flutter/material.dart';

import '../../core/failures.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import '../auth/login_id.dart';

/// 설정 화면. 마이페이지 오른쪽 위 설정 버튼으로 연다.
/// - 언어: 한국어 / English
/// - 계정: 로그아웃 (커뮤니티 탭 위 로그아웃 버튼과 같은 동작)
class SettingsPage extends StatefulWidget {
  const SettingsPage({
    super.key,
    required this.user,
    required this.authRepository,
  });

  final AppUser user;
  final AuthRepository authRepository;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    if (_signingOut) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.settingsLogoutConfirmTitle),
        content: Text(tr.settingsLogoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.commonCancel),
          ),
          FilledButton(
            key: const Key('settings-logout-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.commonLogout),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _signingOut = true);
    try {
      // 로그아웃되면 AuthGate가 이 화면을 닫고 로그인 화면을 보여 준다.
      await widget.authRepository.signOut();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failureMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  Widget _sectionTitle(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr.settingsTitle)),
    body: ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, current, _) => ListView(
        children: [
          _sectionTitle(context, tr.settingsLanguage),
          for (final (locale, label) in [
            (const Locale('ko'), '한국어'),
            (const Locale('en'), 'English'),
          ])
            ListTile(
              key: Key('language-${locale.languageCode}'),
              title: Text(label),
              trailing: current.languageCode == locale.languageCode
                  ? const Icon(Icons.check)
                  : null,
              selected: current.languageCode == locale.languageCode,
              onTap: () => setAppLocale(locale),
            ),
          const Divider(height: 32),
          _sectionTitle(context, tr.settingsAccount),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(tr.settingsSignedInAs(widget.user.displayName)),
            subtitle: Text(displayLoginId(widget.user.email)),
          ),
          ListTile(
            key: const Key('settings-logout'),
            leading: const Icon(Icons.logout),
            title: Text(_signingOut ? tr.settingsLoggingOut : tr.commonLogout),
            enabled: !_signingOut,
            onTap: _signOut,
          ),
        ],
      ),
    ),
  );
}
