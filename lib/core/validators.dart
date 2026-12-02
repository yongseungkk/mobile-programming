import '../l10n/l10n.dart';

abstract final class Validators {
  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return tr.validateEmailRequired;
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return tr.validateEmailInvalid;
    }
    return null;
  }

  static String? password(String? value, {required bool signingUp}) {
    if (value == null || value.isEmpty) return tr.validatePasswordRequired;
    if (signingUp && value.length < 8) return tr.validatePasswordShort;
    return null;
  }

  static String? displayName(String? value) =>
      _text(value, tr.fieldNickname, maxDisplayName);

  /// 닉네임 최대 길이. 마이페이지 닉네임 칸(16자)과 맞춘다.
  static const maxDisplayName = 16;
  static String? title(String? value) => _text(value, tr.fieldTitle, 80);
  static String? body(String? value) => _text(value, tr.fieldBody, 5000);
  static String? comment(String? value) => _text(value, tr.fieldComment, 1000);

  static String? _text(String? value, String label, int max) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return tr.validateRequired(label);
    if (text.runes.length > max) return tr.validateTooLong(label, max);
    return null;
  }
}
