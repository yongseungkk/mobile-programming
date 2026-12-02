import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cooking/core/failures.dart';
import 'package:cooking/features/community/supabase_post_repository.dart';
import 'support/http_fixtures.dart';

void main() {
  Future<SupabaseClient> makeClient(
    Future<http.Response> Function(http.Request) handler,
  ) async {
    final client = SupabaseClient(
      'https://example.supabase.co',
      'sb_publishable_test',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        if (request.url.path == '/auth/v1/token') {
          return jsonResponse(authSession(), 200);
        }
        final response = await handler(request);
        return http.Response.bytes(
          response.bodyBytes,
          response.statusCode,
          headers: response.headers,
          request: request,
        );
      }),
    );
    addTearDown(client.dispose);
    await client.auth.signInWithPassword(
      email: 'cook@example.com',
      password: 'password123',
    );
    return client;
  }

  test(
    'latest-first pagination emits explicit ordering and bounded range',
    () async {
      late Uri requested;
      final client = await makeClient((request) async {
        requested = request.url;
        return jsonResponse([postJson()], 200);
      });
      final posts = await SupabasePostRepository(
        client,
      ).list(offset: 20, limit: 20);
      expect(requested.path, '/rest/v1/community_posts');
      expect(
        requested.queryParameters['order'],
        'created_at.desc.nullslast,id.desc.nullslast',
      );
      expect(requested.queryParameters['offset'], '20');
      expect(requested.queryParameters['limit'], '20');
      expect(posts.single.title, '남은 두부로 만든 한 끼');
      expect(posts.single.createdAt.isUtc, isTrue);
    },
  );
  test('create gets owner from session and never sends timestamps', () async {
    late http.Request sent;
    final client = await makeClient((request) async {
      sent = request;
      return jsonResponse([postJson()], 201);
    });
    final created = await SupabasePostRepository(client).create(
      requestId: '33333333-3333-4333-8333-333333333333',
      title: ' 한 끼 ',
      body: ' 두부 요리 ',
    );
    expect(created.id, 'post-a');
    expect(sent.method, 'POST');
    expect(jsonDecode(sent.body), {
      'client_request_id': '33333333-3333-4333-8333-333333333333',
      'user_id': userId,
      'author_name': '도원',
      'title': '한 끼',
      'body': '두부 요리',
    });
  });
  test('blank write is rejected without an HTTP mutation', () async {
    var writes = 0;
    final client = await makeClient((request) async {
      writes++;
      return http.Response('[]', 200);
    });
    await expectLater(
      SupabasePostRepository(client).create(
        requestId: '33333333-3333-4333-8333-333333333333',
        title: ' ',
        body: '본문',
      ),
      throwsA(isA<AppFailure>()),
    );
    expect(writes, 0);
  });
  test(
    'update only changes editable columns and reports a zero-row update',
    () async {
      late http.Request sent;
      final client = await makeClient((request) async {
        sent = request;
        return jsonResponse({
          'code': 'PGRST116',
          'message': '0 rows',
          'details': 'The result contains 0 rows',
          'hint': null,
        }, 406);
      });
      await expectLater(
        SupabasePostRepository(
          client,
        ).update('post-a', title: '수정', body: '내용'),
        throwsA(isA<AppFailure>()),
      );
      expect(sent.method, 'PATCH');
      expect(jsonDecode(sent.body), {'title': '수정', 'body': '내용'});
      expect(sent.url.queryParameters['user_id'], 'eq.$userId');
    },
  );
  test(
    'delete must confirm an affected row instead of silently succeeding',
    () async {
      final client = await makeClient(
        (request) async => http.Response('[]', 200),
      );
      await expectLater(
        SupabasePostRepository(client).delete('other-post'),
        throwsA(
          isA<AppFailure>().having(
            (e) => e.message,
            'message',
            '게시글이 없거나 삭제할 권한이 없어요.',
          ),
        ),
      );
    },
  );
  test('signed-out writes fail before a network request', () async {
    var requests = 0;
    final client = SupabaseClient(
      'https://example.supabase.co',
      'sb_publishable_test',
      httpClient: MockClient((request) async {
        requests++;
        return http.Response('[]', 200);
      }),
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    addTearDown(client.dispose);
    await expectLater(
      SupabasePostRepository(client).create(
        requestId: '33333333-3333-4333-8333-333333333333',
        title: '제목',
        body: '내용',
      ),
      throwsA(isA<AppFailure>()),
    );
    expect(requests, 0);
  });
}
