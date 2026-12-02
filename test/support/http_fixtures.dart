import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class MemoryPkceStorage extends GotrueAsyncStorage {
  final values = <String, String>{};
  @override
  Future<String?> getItem({required String key}) async => values[key];
  @override
  Future<void> setItem({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    values.remove(key);
  }
}

http.Response jsonResponse(Object value, int status) => http.Response(
  jsonEncode(value),
  status,
  headers: {
    'content-type': 'application/json; charset=utf-8',
    'x-supabase-api-version': '2024-01-01',
  },
);

const userId = '11111111-1111-4111-8111-111111111111';
const otherUserId = '22222222-2222-4222-8222-222222222222';
Map<String, dynamic> authUser() => {
  'id': userId,
  'aud': 'authenticated',
  'role': 'authenticated',
  'email': 'cook@example.com',
  'phone': '',
  'created_at': '2026-11-16T00:00:00Z',
  'email_confirmed_at': '2026-11-16T00:00:00Z',
  'app_metadata': {
    'provider': 'email',
    'providers': ['email'],
  },
  'user_metadata': {'display_name': '도원'},
  'identities': [],
};
Map<String, dynamic> authSession() {
  String encode(Map<String, dynamic> value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  final token =
      '${encode({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${encode({'sub': userId, 'role': 'authenticated', 'exp': 4102444800})}.signature';
  return {
    'access_token': token,
    'token_type': 'bearer',
    'refresh_token': 'test-refresh-token',
    'expires_in': 3600,
    'expires_at': 4102444800,
    'user': authUser(),
  };
}

Map<String, dynamic> postJson({String id = 'post-a', String owner = userId}) =>
    {
      'id': id,
      'user_id': owner,
      'author_name': '도원',
      'title': '남은 두부로 만든 한 끼',
      'body': '두부를 노릇하게 구워 간장을 곁들였어요.',
      'created_at': '2026-11-16T00:00:00Z',
      'updated_at': '2026-11-16T00:00:00Z',
    };
