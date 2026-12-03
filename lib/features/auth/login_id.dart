// 아이디·비밀번호 가입 (2026-12-02, 데모 30~40명용).
// Supabase 로그인은 이메일이 필요하므로, 아이디를 내부 이메일 <아이디>@cooking.demo로 바꿔 쓴다.
// 같은 아이디는 항상 같은 이메일이 되고, Supabase가 같은 이메일 계정을 두 번 만들지 않으므로
// 아이디 중복은 서버에서 막힌다. 메일이 실제로 가지 않으므로 Supabase의 "Confirm email"은 꺼야 한다.
import '../../core/validators.dart';
import '../../l10n/l10n.dart';

/// 아이디 계정의 내부 이메일 도메인.
const loginIdDomain = 'cooking.demo';

final _idPattern = RegExp(r'^[a-z0-9_]{4,20}$');

/// 입력값을 Supabase에 보낼 이메일로 바꾼다. `@`가 있으면 이메일 그대로,
/// 없으면 아이디로 보고 소문자로 바꿔 `@cooking.demo`를 붙인다. 규칙에 맞지 않으면 null.
String? loginIdToEmail(String input) {
  final text = input.trim();
  if (text.contains('@')) return text;
  final id = text.toLowerCase();
  return _idPattern.hasMatch(id) ? '$id@$loginIdDomain' : null;
}

/// 아이디 계정인지 (내부 이메일인지).
bool isLoginIdEmail(String email) =>
    email.toLowerCase().endsWith('@$loginIdDomain');

/// 화면에 보일 계정 이름. 아이디 계정은 아이디만, 이메일 계정은 이메일 그대로.
String displayLoginId(String email) => isLoginIdEmail(email)
    ? email.substring(0, email.length - loginIdDomain.length - 1)
    : email;

/// 로그인·가입 칸 입력 검사.
String? validateLoginId(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return tr.validateIdRequired;
  if (text.contains('@')) return Validators.email(text);
  return loginIdToEmail(text) == null ? tr.validateIdInvalid : null;
}
