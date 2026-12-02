import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cooking/core/failures.dart';
import 'package:cooking/features/community/supabase_post_repository.dart';
import 'support/http_fixtures.dart';

void main() {
  test(
    'retry after a committed write reuses its unique operation ID',
    () async {
      final sentBodies = <Map<String, dynamic>>[];
      final client = SupabaseClient(
        'https://example.supabase.co',
        'sb_publishable_test',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          late http.Response response;
          if (request.url.path == '/auth/v1/token') {
            response = jsonResponse(authSession(), 200);
          } else if (request.method == 'POST') {
            sentBodies.add(jsonDecode(request.body) as Map<String, dynamic>);
            if (sentBodies.length == 1) {
              throw TimeoutException('Server committed, response lost');
            }
            expect(
              request.headers['prefer'],
              contains('resolution=ignore-duplicates'),
            );
            response = jsonResponse([], 201);
          } else {
            expect(
              request.url.queryParameters['client_request_id'],
              'eq.33333333-3333-4333-8333-333333333333',
            );
            response = jsonResponse(postJson(), 200);
          }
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
      final repository = SupabasePostRepository(client);
      const operation = '33333333-3333-4333-8333-333333333333';
      await expectLater(
        repository.create(
          requestId: operation,
          title: '남은 두부로 만든 한 끼',
          body: '두부를 노릇하게 구워 간장을 곁들였어요.',
        ),
        throwsA(isA<AppFailure>()),
      );
      final result = await repository.create(
        requestId: operation,
        title: '남은 두부로 만든 한 끼',
        body: '두부를 노릇하게 구워 간장을 곁들였어요.',
      );
      expect(result.id, 'post-a');
      expect(
        sentBodies.map((body) => body['client_request_id']),
        everyElement(operation),
      );
    },
  );
  test(
    'a late HTTP response after timeout cannot duplicate a committed create',
    () async {
      final rows = <String, Map<String, dynamic>>{};
      final delayed = Completer<http.Response>();
      var writes = 0;
      final client = SupabaseClient(
        'https://example.supabase.co',
        'sb_publishable_test',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          late http.Response response;
          if (request.url.path == '/auth/v1/token') {
            response = jsonResponse(authSession(), 200);
          } else if (request.method == 'POST') {
            writes++;
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            final key = body['client_request_id'] as String;
            final fresh = !rows.containsKey(key);
            rows.putIfAbsent(key, postJson);
            response = writes == 1
                ? await delayed.future
                : jsonResponse(fresh ? [postJson()] : [], 201);
          } else {
            response = jsonResponse(postJson(), 200);
          }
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
      final repository = SupabasePostRepository(client);
      const key = '33333333-3333-4333-8333-333333333333';
      fakeAsync((clock) {
        Object? firstError;
        String? recoveredId;
        repository
            .create(
              requestId: key,
              title: '남은 두부로 만든 한 끼',
              body: '두부를 노릇하게 구워 간장을 곁들였어요.',
            )
            .then<void>(
              (_) => fail('The delayed first response must time out'),
              onError: (Object error) {
                firstError = error;
              },
            );
        clock.flushMicrotasks();
        expect(rows.length, 1);
        clock.elapse(const Duration(seconds: 21));
        clock.flushMicrotasks();
        expect(firstError, isA<AppFailure>());
        repository
            .create(
              requestId: key,
              title: '남은 두부로 만든 한 끼',
              body: '두부를 노릇하게 구워 간장을 곁들였어요.',
            )
            .then((post) {
              recoveredId = post.id;
            });
        clock.flushMicrotasks();
        expect(recoveredId, 'post-a');
        delayed.complete(jsonResponse([postJson()], 201));
        clock.flushMicrotasks();
        expect(writes, 2);
        expect(rows.length, 1);
      });
    },
  );
}
