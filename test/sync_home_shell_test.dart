import 'package:cooking/app.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fake_user_data_remote.dart';
import 'support/fakes.dart';
import 'support/settle.dart';

void main() {
  testWidgets('서버 연동이 있으면 식재료 체크가 서버에도 저장된다', (tester) async {
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    SharedPreferences.setMockInitialValues({});
    final remote = FakeUserDataRemote();
    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: supportedAppLocales,
        locale: const Locale('ko'),
        home: HomeShell(
          user: testUser,
          authRepository: auth,
          postRepository: FakePostRepository(),
          userDataRemote: remote,
        ),
      ),
    );
    await settleWithRealAsync(tester);
    await tester.tap(find.byKey(const ValueKey('default:소금')));
    await settleWithRealAsync(tester);

    final items = remote.rows['ingredients']!['items'] as List;
    final salt = items.cast<Map>().firstWhere((e) => e['name'] == '소금');
    expect(salt['selected'], isTrue);
  });
}
