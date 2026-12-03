import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cooking/features/auth/supabase_auth_repository.dart';
import 'package:cooking/core/failures.dart';
import 'support/http_fixtures.dart';

void main() {
  test('signup normalizes email and name but preserves the password', () async {
    late http.Request sent;
    final client = SupabaseClient(
      'https://example.supabase.co',
      'sb_publishable_test',
      httpClient: MockClient((request) async {
        sent = request;
        return jsonResponse({
          'id': 'user-a',
          'aud': 'authenticated',
          'role': 'authenticated',
          'email': 'cook@example.com',
          'email_confirmed_at': null,
          'phone': '',
          'created_at': '2026-11-16T00:00:00Z',
          'app_metadata': {
            'provider': 'email',
            'providers': ['email'],
          },
          'user_metadata': {'display_name': '도원'},
          'identities': [],
        }, 200);
      }),
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        pkceAsyncStorage: MemoryPkceStorage(),
      ),
    );
    addTearDown(client.dispose);
    final repository = SupabaseAuthRepository(client);
    final signedIn = await repository.signUp(
      email: ' cook@example.com ',
      password: 'secret 12 ',
      displayName: ' 도원 ',
    );
    expect(signedIn, isFalse);
    expect(repository.currentUser, isNull);
    expect(sent.url.path, '/auth/v1/signup');
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body['email'], 'cook@example.com');
    expect(body['password'], 'secret 12 ');
    expect(body['data'], {'display_name': '도원'});
  });
  test(
    'invalid login becomes a safe Korean message without leaking server details',
    () async {
      final client = SupabaseClient(
        'https://example.supabase.co',
        'sb_publishable_test',
        httpClient: MockClient(
          (request) async => jsonResponse({
            'code': 'invalid_credentials',
            'msg': 'Invalid login credentials',
          }, 400),
        ),
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      addTearDown(client.dispose);
      final repository = SupabaseAuthRepository(client);
      await expectLater(
        repository.signIn(email: 'cook@example.com', password: 'wrong'),
        throwsA(
          isA<AppFailure>().having(
            (e) => e.message,
            'message',
            '아이디(또는 이메일)와 비밀번호를 확인해 주세요.',
          ),
        ),
      );
    },
  );
}
