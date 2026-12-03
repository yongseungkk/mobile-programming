import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/app_theme.dart';
import '../../core/failures.dart';
import '../../core/text_limits.dart';
import '../../core/validators.dart';
import 'auth_repository.dart';
import 'login_id.dart';
import 'package:cooking/l10n/l10n.dart';

/// "아이디 기억하기"로 남겨 둔 아이디(기기 저장, 2026-12-02). 비밀번호는 저장하지 않는다.
const rememberedLoginIdKey = 'auth.remembered_id';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.repository});
  final AuthRepository repository;
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _name = TextEditingController();
  bool _signup = false;
  bool _busy = false;
  bool _obscure = true;
  String? _error;
  String? _confirmationEmail;
  String? _notice;
  bool _rememberId = false;

  @override
  void initState() {
    super.initState();
    _loadRememberedId();
  }

  Future<void> _loadRememberedId() async {
    try {
      final id = await SharedPreferencesAsync().getString(rememberedLoginIdKey);
      if (id == null || id.isEmpty || !mounted) return;
      setState(() {
        _rememberId = true;
        if (_email.text.isEmpty) _email.text = id;
      });
    } catch (_) {
      // 못 불러와도 로그인은 그대로 할 수 있다.
    }
  }

  /// 로그인·가입에 성공했을 때 아이디 기억하기 설정대로 저장하거나 지운다.
  Future<void> _saveRememberedId(String input) async {
    try {
      final preferences = SharedPreferencesAsync();
      if (_rememberId) {
        await preferences.setString(rememberedLoginIdKey, input.trim());
      } else {
        await preferences.remove(rememberedLoginIdKey);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    // 아이디로 적었으면 내부 이메일(<아이디>@cooking.demo)로 바꿔 보낸다.
    final input = _email.text;
    final usingId = !input.contains('@');
    final email = loginIdToEmail(input) ?? input;
    try {
      if (_signup) {
        final signedIn = await widget.repository.signUp(
          email: email,
          password: _password.text,
          displayName: _name.text,
        );
        if (signedIn) {
          await _saveRememberedId(input);
        } else if (mounted && usingId) {
          // 아이디 계정은 실제 메일이 없어서 확인 메일을 받을 수 없다.
          setState(() => _error = tr.authIdNeedsNoConfirm);
        } else if (mounted) {
          setState(() {
            _confirmationEmail = email.trim();
          });
          _password.clear();
          _confirm.clear();
        }
      } else {
        await widget.repository.signIn(
          email: email,
          password: _password.text,
        );
        await _saveRememberedId(input);
      }
    } catch (error) {
      if (mounted) {
        final message = failureMessage(error);
        setState(() {
          _error = _signup && usingId && message == tr.errUserExists
              ? tr.authIdTaken
              : message;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  Future<void> _resend() async {
    if (_busy || _confirmationEmail == null) return;
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    try {
      await widget.repository.resendSignup(_confirmationEmail!);
      if (mounted) {
        setState(() {
          _notice = tr.authResent;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = failureMessage(error);
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  void _toggle() {
    if (_busy) return;
    setState(() {
      _signup = !_signup;
      _error = null;
      _notice = null;
    });
    _form.currentState?.reset();
    _password.clear();
    _confirm.clear();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 48 : 24,
              vertical: 28,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CookingBrand(),
                    const SizedBox(height: 36),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Expanded(child: _Welcome()),
                          const SizedBox(width: 64),
                          SizedBox(width: 430, child: _card()),
                        ],
                      )
                    else
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: _card(),
                        ),
                      ),
                    const SizedBox(height: 32),
                    Center(
                      child: Text(
                        tr.authTagline,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF728173),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
  Widget _card() => Container(
    padding: const EdgeInsets.all(28),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: const Color(0xFFE3E8DC)),
    ),
    child: _confirmationEmail != null
        ? _confirmation()
        : AutofillGroup(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _signup ? tr.authSignupTitle : tr.authLoginTitle,
                    style: const TextStyle(
                      fontSize: 25,
                      height: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _signup ? tr.authSignupSubtitle : tr.authLoginSubtitle,
                    style: const TextStyle(
                      color: Color(0xFF728173),
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (_signup) ...[
                    TextFormField(
                      key: const Key('display-name'),
                      controller: _name,
                      enabled: !_busy,
                      validator: Validators.displayName,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        RuneLimitFormatter(Validators.maxDisplayName),
                      ],
                      buildCounter: runeCounter(
                        _name,
                        Validators.maxDisplayName,
                      ),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        errorMaxLines: 3,
                        labelText: tr.fieldNickname,
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  TextFormField(
                    key: const Key('email'),
                    controller: _email,
                    enabled: !_busy,
                    // 아이디(또는 기존 이메일). 2026-12-02 아이디 가입으로 바꿈.
                    validator: validateLoginId,
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    enableSuggestions: false,
                    autofillHints: const [AutofillHints.username],
                    decoration: InputDecoration(
                      labelText: tr.fieldLoginId,
                      helperText: tr.authLoginIdHint,
                      // 좁은 화면에서 안내가 잘리지 않게 (2026-12-02 웹 확인).
                      helperMaxLines: 3,
                      errorMaxLines: 3,
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('password'),
                    controller: _password,
                    enabled: !_busy,
                    obscureText: _obscure,
                    enableSuggestions: false,
                    autocorrect: false,
                    validator: (v) =>
                        Validators.password(v, signingUp: _signup),
                    autofillHints: [
                      _signup
                          ? AutofillHints.newPassword
                          : AutofillHints.password,
                    ],
                    textInputAction: _signup
                        ? TextInputAction.next
                        : TextInputAction.done,
                    onFieldSubmitted: (_) {
                      if (!_signup) _submit();
                    },
                    decoration: InputDecoration(
                      labelText: tr.fieldPassword,
                      helperText: _signup ? tr.authPasswordHelper : null,
                      helperMaxLines: 3,
                      errorMaxLines: 3,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                _obscure = !_obscure;
                              }),
                        tooltip: _obscure
                            ? tr.authShowPassword
                            : tr.authHidePassword,
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                  ),
                  if (_signup) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const Key('password-confirm'),
                      controller: _confirm,
                      enabled: !_busy,
                      obscureText: _obscure,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) => v == _password.text && v!.isNotEmpty
                          ? null
                          : tr.authPasswordMismatch,
                      decoration: InputDecoration(
                        labelText: tr.fieldPasswordConfirm,
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr.authPasswordNoRecovery,
                      style: const TextStyle(
                        color: Color(0xFFB4532A),
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Checkbox(
                        key: const Key('remember-id'),
                        value: _rememberId,
                        onChanged: _busy
                            ? null
                            : (v) => setState(() => _rememberId = v ?? false),
                      ),
                      Flexible(child: Text(tr.authRememberId)),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 20),
                    NoticeBox(_error!, error: true),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('auth-submit'),
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_signup ? tr.authSignup : tr.authLogin),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    key: const Key('auth-mode'),
                    onPressed: _busy ? null : _toggle,
                    child: Text(
                      _signup ? tr.authSwitchToLogin : tr.authSwitchToSignup,
                    ),
                  ),
                ],
              ),
            ),
          ),
  );
  Widget _confirmation() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Icon(
        Icons.mark_email_read_outlined,
        size: 54,
        color: AppTheme.green,
      ),
      const SizedBox(height: 24),
      Text(
        tr.authCheckEmailTitle,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 16),
      Text(
        tr.authCheckEmailBody('$_confirmationEmail'),
        textAlign: TextAlign.center,
        style: const TextStyle(height: 1.8),
      ),
      if (_error != null) ...[
        const SizedBox(height: 16),
        NoticeBox(_error!, error: true),
      ],
      if (_notice != null) ...[const SizedBox(height: 16), NoticeBox(_notice!)],
      const SizedBox(height: 28),
      FilledButton(
        onPressed: _busy
            ? null
            : () => setState(() {
                _confirmationEmail = null;
                _signup = false;
                _error = null;
                _notice = null;
              }),
        child: Text(tr.authBackToLogin),
      ),
      const SizedBox(height: 12),
      TextButton(
        onPressed: _busy ? null : _resend,
        child: Text(_busy ? tr.authSending : tr.authResend),
      ),
    ],
  );
}

class _Welcome extends StatelessWidget {
  const _Welcome();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE7EEDF),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          tr.authHeroBadge,
          style: TextStyle(color: AppTheme.green, fontWeight: FontWeight.w600),
        ),
      ),
      const SizedBox(height: 24),
      Text(
        tr.authHeroTitle,
        style: TextStyle(
          fontSize: 46,
          height: 1.25,
          letterSpacing: -2,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 20),
      Text(
        tr.authHeroBody,
        style: TextStyle(fontSize: 16, height: 1.9, color: Color(0xFF6B7B6B)),
      ),
      const SizedBox(height: 38),
      Container(
        height: 208,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFE9EEDC),
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 24,
              top: 24,
              child: Icon(Icons.eco, size: 54, color: Color(0xFF8AAB75)),
            ),
            Icon(Icons.ramen_dining, size: 116, color: AppTheme.green),
            Positioned(
              right: 20,
              bottom: 22,
              child: Icon(Icons.restaurant, size: 40, color: Color(0xFFC39455)),
            ),
          ],
        ),
      ),
    ],
  );
}
