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
        await widget.repository.signIn(email: email, password: _password.text);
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

  // FreshPlate 디자인(2026-12-07): 왼쪽 위 로고, 가운데 흰 카드, 칸 이름은 입력칸 위에.
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= AppTheme.wideWidth;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 36 : 16,
              vertical: wide ? 28 : 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CookingBrand(size: 26),
                SizedBox(height: wide ? 56 : 28),
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: _signup ? 610 : 500),
                    child: _card(),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    ),
  );

  /// 입력칸 위의 굵은 칸 이름.
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
    ),
  );

  Widget _showButton() => IconButton(
    onPressed: _busy ? null : () => setState(() => _obscure = !_obscure),
    tooltip: _obscure ? tr.authShowPassword : tr.authHidePassword,
    icon: Icon(
      _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      size: 20,
      color: AppTheme.muted,
    ),
  );

  Widget _card() => Container(
    key: const Key('auth-card'),
    padding: const EdgeInsets.fromLTRB(42, 40, 42, 40),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppTheme.radius),
      border: Border.all(color: AppTheme.line),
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
                    _signup ? tr.authSignup : tr.authLogin,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (_signup) ...[
                    _label(tr.fieldNickname),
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
                        hintText: tr.fieldNickname,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  _label(tr.fieldLoginId),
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
                      hintText: tr.fieldLoginId,
                      helperText: tr.authLoginIdHint,
                      // 좁은 화면에서 안내가 잘리지 않게 (2026-12-02 웹 확인).
                      helperMaxLines: 3,
                      errorMaxLines: 3,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _label(tr.fieldPassword),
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
                      hintText: tr.fieldPassword,
                      helperText: _signup ? tr.authPasswordHelper : null,
                      helperMaxLines: 3,
                      errorMaxLines: 3,
                      suffixIcon: _showButton(),
                    ),
                  ),
                  if (_signup) ...[
                    const SizedBox(height: 18),
                    _label(tr.fieldPasswordConfirm),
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
                        hintText: tr.fieldPasswordConfirm,
                        suffixIcon: _showButton(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr.authPasswordNoRecovery,
                      style: const TextStyle(
                        color: AppTheme.danger,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Checkbox(
                        key: const Key('remember-id'),
                        value: _rememberId,
                        onChanged: _busy
                            ? null
                            : (v) => setState(() => _rememberId = v ?? false),
                      ),
                      Flexible(
                        child: Text(
                          tr.authRememberId,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    NoticeBox(_error!, error: true),
                  ],
                  const SizedBox(height: 24),
                  if (_signup)
                    // 가입: [취소] + [계정 만들기] (디자인 2쪽). 좁은 휴대폰에서는 글자가
                    // "Ca/nce/l"처럼 쪼개져서(2026-12-07 영어 확인) [계정 만들기] 위, [취소] 아래로 쌓는다.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cancel = OutlinedButton(
                          key: const Key('auth-mode'),
                          onPressed: _busy ? null : _toggle,
                          child: Text(tr.commonCancel, maxLines: 1),
                        );
                        if (constraints.maxWidth < 360) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _submitButton(),
                              const SizedBox(height: 10),
                              cancel,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(flex: 2, child: cancel),
                            const SizedBox(width: 20),
                            Expanded(flex: 4, child: _submitButton()),
                          ],
                        );
                      },
                    )
                  else ...[
                    // 로그인: [로그인], 구분선, [아직 계정이 없나요?] + [회원가입] (디자인 1쪽)
                    _submitButton(),
                    const SizedBox(height: 40),
                    const Divider(height: 1),
                    const SizedBox(height: 22),
                    // 좁은 휴대폰에서는 "No account yet?"가 3줄로 쪼개져서(2026-12-07 영어 확인)
                    // 글을 위, [회원가입]을 아래 꽉 차게 둔다.
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final note = Text(
                          tr.authNoAccount,
                          style: const TextStyle(
                            color: AppTheme.muted,
                            fontSize: 14,
                          ),
                        );
                        final signup = OutlinedButton(
                          key: const Key('auth-mode'),
                          onPressed: _busy ? null : _toggle,
                          child: Text(tr.authSignup, maxLines: 1),
                        );
                        if (constraints.maxWidth < 360) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              note,
                              const SizedBox(height: 10),
                              signup,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: note),
                            SizedBox(width: 185, child: signup),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
  );

  Widget _submitButton() => FilledButton(
    key: const Key('auth-submit'),
    onPressed: _busy ? null : _submit,
    child: _busy
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(_signup ? tr.authCreateAccount : tr.authLogin),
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
