import 'package:cooking/features/recommendation/data/recommendation_endpoint.dart';
import 'package:cooking/features/recommendation/recommendation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fixtures.dart';

void main() {
  test('추천 주소: 데모면 없음, API면 Supabase 함수 또는 지정 주소', () {
    expect(
      recommendationEndpointFor(
        mode: 'demo',
        apiBaseUrl: '',
        supabaseUrl: 'https://x.supabase.co',
      ),
      isNull,
    );
    expect(
      recommendationEndpointFor(
        mode: 'api',
        apiBaseUrl: '',
        supabaseUrl: 'https://x.supabase.co',
      ).toString(),
      'https://x.supabase.co/functions/v1/recommendations',
    );
    expect(
      recommendationEndpointFor(
        mode: 'api',
        apiBaseUrl: 'https://x.supabase.co/functions/v1/',
        supabaseUrl: '',
      ).toString(),
      'https://x.supabase.co/functions/v1/recommendations',
    );
    expect(
      recommendationEndpointFor(
        mode: 'api',
        apiBaseUrl: 'http://127.0.0.1:8080',
        supabaseUrl: '',
      ).toString(),
      'http://127.0.0.1:8080/recommendations',
    );
    expect(
      recommendationEndpointFor(
        mode: 'api',
        apiBaseUrl: 'ftp://a',
        supabaseUrl: '',
      ),
      isNull,
    );
    expect(
      recommendationEndpointFor(mode: 'api', apiBaseUrl: '', supabaseUrl: ''),
      isNull,
    );
  });

  test('로그인 토큰이 없으면 Authorization 없이 보내고, 401은 로그인 오류', () async {
    final service = HttpRecommendationService(
      endpoint: Uri.parse('https://x.supabase.co/functions/v1/recommendations'),
      getAccessToken: () async => null,
      client: MockClient((request) async {
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response('{"error":"unauthorized"}', 401);
      }),
    );
    await expectLater(
      service.recommend(requestFixture()),
      throwsA(
        isA<RecommendationFailure>().having(
          (e) => e.kind,
          'kind',
          RecommendationFailureKind.auth,
        ),
      ),
    );
  });
}
