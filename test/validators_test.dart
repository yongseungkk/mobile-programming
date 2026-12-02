import 'package:flutter_test/flutter_test.dart';
import 'package:cooking/core/validators.dart';
import 'package:cooking/core/app_config.dart';

void main() {
  test('email rejects whitespace-only and malformed values', () {
    expect(Validators.email('  '), isNotNull);
    expect(Validators.email('no-at-sign'), isNotNull);
    expect(Validators.email('cook@example.com'), isNull);
    expect(Validators.email(' cook@example.com '), isNull);
  });
  test('signup password does not trim significant spaces', () {
    expect(Validators.password('short', signingUp: true), isNotNull);
    expect(Validators.password('1234567 ', signingUp: true), isNull);
    expect(Validators.password('old', signingUp: false), isNull);
    expect(Validators.password('', signingUp: false), isNotNull);
  });
  test('post title and body reject blank and over-limit input', () {
    expect(Validators.title('  \n '), isNotNull);
    expect(Validators.title('가' * 80), isNull);
    expect(Validators.title('가' * 81), isNotNull);
    expect(Validators.body(' '), isNotNull);
    expect(Validators.body('가' * 5000), isNull);
    expect(Validators.body('가' * 5001), isNotNull);
    expect(Validators.displayName('가' * 17), isNotNull);
  });
  test('config refuses missing keys and privileged client keys', () {
    const url = 'https://xtjjkzgocegdecoxxoan.supabase.co';
    expect(const AppConfig(url: url, publishableKey: '').isValid, isFalse);
    expect(
      const AppConfig(url: url, publishableKey: 'sb_secret_private').isValid,
      isFalse,
    );
    expect(
      const AppConfig(
        url: 'not-a-url',
        publishableKey: 'sb_publishable_test',
      ).isValid,
      isFalse,
    );
    expect(
      const AppConfig(url: url, publishableKey: 'sb_publishable_test').isValid,
      isTrue,
    );
  });
}
