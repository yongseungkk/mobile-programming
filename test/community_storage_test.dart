import 'dart:convert';

import 'package:cooking/features/community/post.dart';
import 'package:cooking/features/community/supabase_post_repository.dart';
import 'package:cooking/features/home/home_shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'support/http_fixtures.dart';

/// 사진 저장소(Storage)와 글 저장(REST)을 함께 흉내 내는 클라이언트.
Future<(SupabaseClient, List<http.Request>)> makeClient(
  Future<http.Response> Function(http.Request) handler,
) async {
  final requests = <http.Request>[];
  final client = SupabaseClient(
    'https://example.supabase.co',
    'sb_publishable_test',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
    httpClient: MockClient((request) async {
      if (request.url.path == '/auth/v1/token') {
        return jsonResponse(authSession(), 200);
      }
      requests.add(request);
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
  return (client, requests);
}

Map<String, dynamic> imagePost(String path) => {
  'id': 'post-a',
  'user_id': userId,
  'author_name': '도원',
  'title': '사진 글',
  'body': '내용',
  'image_path': path,
  'created_at': '2026-11-29T00:00:00Z',
  'updated_at': '2026-11-29T00:00:00Z',
  'like_count': 0,
  'comment_count': 0,
  'liked_by_me': false,
  'bookmarked_by_me': false,
};

void main() {
  test('글 저장이 실패하면 방금 올린 사진을 지운다', () async {
    final (client, requests) = await makeClient((request) async {
      final path = request.url.path;
      if (path.startsWith('/storage/v1/object/community-images/')) {
        return jsonResponse({'Key': 'community-images/x'}, 200);
      }
      if (path == '/storage/v1/object/community-images' &&
          request.method == 'DELETE') {
        return jsonResponse([], 200);
      }
      if (path == '/rest/v1/community_posts') {
        return jsonResponse({'message': 'boom', 'code': 'XX000'}, 500);
      }
      return jsonResponse({}, 404);
    });
    await expectLater(
      SupabasePostRepository(client).create(
        requestId: '33333333-3333-4333-8333-333333333333',
        title: '제목',
        body: '내용',
        image: PostImage([0xFF, 0xD8, 0xFF, 0xE0], 'jpg'),
      ),
      throwsA(anything),
    );
    final uploaded = requests.firstWhere(
      (r) => r.method == 'POST' && r.url.path.startsWith('/storage/'),
    );
    final removed = requests.where((r) => r.method == 'DELETE').single;
    final uploadedPath = uploaded.url.path.replaceFirst(
      '/storage/v1/object/community-images/',
      '',
    );
    expect(uploadedPath, startsWith('$userId/'));
    expect(jsonDecode(removed.body)['prefixes'], [uploadedPath]);
  });

  test('사진 주소는 만료 30분 전까지 다시 쓰고, 그 뒤에 새로 받는다', () async {
    var signCalls = 0;
    final (client, _) = await makeClient((request) async {
      final path = request.url.path;
      if (path == '/rest/v1/community_posts') {
        return jsonResponse([imagePost('$userId/a.jpg')], 200);
      }
      if (path == '/storage/v1/object/sign/community-images') {
        signCalls++;
        return jsonResponse([
          {
            'path': '$userId/a.jpg',
            'signedURL':
                '/object/sign/community-images/a.jpg?token=t$signCalls',
            'error': null,
          },
        ], 200);
      }
      return jsonResponse({}, 404);
    });
    var clock = DateTime.utc(2026, 11, 29, 12);
    final repository = SupabasePostRepository(client)..now = () => clock;

    final first = await repository.list();
    final second = await repository.list();
    expect(signCalls, 1);
    expect(second.single.imageUrl, first.single.imageUrl);
    expect(first.single.imageUrl, contains('token=t1'));

    clock = clock.add(const Duration(hours: 5, minutes: 40));
    final later = await repository.list();
    expect(signCalls, 2);
    expect(later.single.imageUrl, contains('token=t2'));
  });

  test('댓글은 최근 200개를 받아 오래된 순으로 보여 준다 (E7)', () async {
    late Uri requested;
    final (client, _) = await makeClient((request) async {
      requested = request.url;
      Map<String, dynamic> comment(String id, String at) => {
        'id': id,
        'post_id': 'post-a',
        'user_id': userId,
        'author_name': '도원',
        'body': id,
        'created_at': at,
      };
      // 서버는 최신순으로 돌려준다.
      return jsonResponse([
        comment('new', '2026-11-30T02:00:00Z'),
        comment('old', '2026-11-30T01:00:00Z'),
      ], 200);
    });
    final comments = await SupabasePostRepository(client).comments('post-a');
    expect(requested.queryParameters['order'], startsWith('created_at.desc'));
    expect(requested.queryParameters['limit'], '200');
    expect(comments.map((c) => c.id), ['old', 'new']);
  });

  test('마이페이지 저장 키는 계정마다 다르다', () {
    expect(myPageStorageKey('a'), isNot(myPageStorageKey('b')));
    expect(myPageStorageKey('a'), isNot('jachwi_hanki.my_page'));
  });
}
