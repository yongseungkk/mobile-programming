import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cooking_context.dart';
import '../models/recipe.dart';
import 'package:cooking/l10n/l10n.dart';

enum RecommendationFailureKind {
  network,
  timeout,
  auth,
  quota,
  rateLimit,
  server,
  invalidResponse,
  configuration,
}

class RecommendationFailure implements Exception {
  const RecommendationFailure(this.kind, this.message, {this.retryable = true});
  final RecommendationFailureKind kind;
  final String message;
  final bool retryable;
  @override
  String toString() => message;
}

abstract class RecommendationService {
  bool get isDemo;
  Future<List<Recipe>> recommend(RecommendationRequest request);
  void dispose() {}
}

/// Calls your team backend. An OpenRouter API key never belongs in this app.
class HttpRecommendationService implements RecommendationService {
  HttpRecommendationService({
    required this.endpoint,
    http.Client? client,
    this.timeout = const Duration(seconds: 65),
    this.getAccessToken,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;
  final Uri endpoint;
  final http.Client _client;
  final bool _ownsClient;
  final Duration timeout;
  final Future<String?> Function()? getAccessToken;
  @override
  bool get isDemo => false;
  @override
  Future<List<Recipe>> recommend(RecommendationRequest request) => _guard(
    () async => parseRecipes(await _post(request.toJson()), request),
  );

  /// 같은 추천 서버에 JSON을 보내고 응답 JSON을 돌려준다. 오류는 [recommend]와 같은
  /// [RecommendationFailure]로 바꾼다. 일주일 식단(mode: meal_plan)이 쓴다 (도원 추가, 2026-12-02).
  Future<Map<String, dynamic>> postJson(Map<String, dynamic> body) =>
      _guard(() => _post(body));

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run().timeout(timeout);
    } on TimeoutException {
      throw RecommendationFailure(
        RecommendationFailureKind.timeout,
        tr.recErrSlow,
      );
    } on http.ClientException {
      throw RecommendationFailure(
        RecommendationFailureKind.network,
        tr.recErrNetwork,
      );
    } on FormatException {
      throw RecommendationFailure(
        RecommendationFailureKind.invalidResponse,
        tr.recErrUnreadable,
      );
    } on TypeError {
      throw RecommendationFailure(
        RecommendationFailureKind.invalidResponse,
        tr.recErrFormat,
      );
    }
  }

  Future<Map<String, dynamic>> _post(Map<String, dynamic> body) async {
    final token = await getAccessToken?.call();
    final response = await _client.post(
      endpoint,
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    String? errorCode;
    if (response.statusCode != 200 && response.bodyBytes.length < 4096) {
      try {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body is Map && body['error'] is String) {
          errorCode = body['error'] as String;
        }
      } catch (_) {
        /* Display only our own safe error messages below. */
      }
    }
    if (errorCode == 'invalid_ai_response' ||
        errorCode == 'incomplete_ai_response' ||
        errorCode == 'ai_response_too_large') {
      throw RecommendationFailure(
        RecommendationFailureKind.invalidResponse,
        tr.recErrAi,
      );
    }
    if (errorCode == 'server_not_configured') {
      throw RecommendationFailure(
        RecommendationFailureKind.configuration,
        tr.recErrConfig,
        retryable: false,
      );
    }
    switch (response.statusCode) {
      case 200:
        break;
      case 401:
      case 403:
        throw RecommendationFailure(
          RecommendationFailureKind.auth,
          tr.recErrAuth,
          retryable: false,
        );
      case 402:
        throw RecommendationFailure(
          RecommendationFailureKind.quota,
          tr.recErrQuota,
          retryable: false,
        );
      case 429:
        throw RecommendationFailure(
          RecommendationFailureKind.rateLimit,
          tr.recErrRate,
        );
      case 400:
      case 404:
      case 422:
        throw RecommendationFailure(
          RecommendationFailureKind.configuration,
          tr.recErrRequest,
          retryable: false,
        );
      case 504:
        throw RecommendationFailure(
          RecommendationFailureKind.timeout,
          tr.recErrAiTimeout,
        );
      default:
        throw RecommendationFailure(
          RecommendationFailureKind.server,
          tr.recErrServer,
        );
    }
    if (response.bodyBytes.length > 512 * 1024) {
      throw const FormatException('Response too large');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  @override
  void dispose() {
    if (_ownsClient) _client.close();
  }
}
