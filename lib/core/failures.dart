import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cooking/l10n/l10n.dart';

class AppFailure implements Exception {
  const AppFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

String failureMessage(Object error) {
  if (error is AppFailure) return error.message;
  if (error is AuthException) {
    return switch (error.code) {
      'invalid_credentials' => tr.errInvalidCredentials,
      'email_not_confirmed' => tr.errEmailNotConfirmed,
      'user_already_exists' || 'email_exists' => tr.errUserExists,
      'weak_password' => tr.errWeakPassword,
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => tr.errRateLimited,
      'otp_expired' => tr.errOtpExpired,
      'signup_disabled' => tr.errSignupDisabled,
      _ => tr.errAuthFailed,
    };
  }
  if (error is StorageException) {
    // 사진 저장소 오류. 연결 문제가 아닌데 "연결을 확인"으로 안내하지 않게 나눈다.
    final text = '${error.message} ${error.error ?? ''}'.toLowerCase();
    return switch (error.statusCode) {
      '413' => tr.postImageTooLarge,
      '415' => tr.postImageUnsupported,
      '401' || '403' => tr.errNoPermission,
      _ when text.contains('too large') || text.contains('size') =>
        tr.postImageTooLarge,
      _ when text.contains('mime') => tr.postImageUnsupported,
      _ when text.contains('row-level security') => tr.errNoPermission,
      _ => tr.errImageUpload,
    };
  }
  if (error is PostgrestException) {
    return switch (error.code) {
      '42501' || 'PGRST301' => tr.errNoPermission,
      // 로그인 유효시간이 끝남
      'PGRST303' => tr.errSessionExpired,
      // 글이 다른 곳에서 지워져 좋아요·댓글·즐겨찾기를 붙일 수 없음
      '23503' => tr.errPostGone,
      'PGRST116' => tr.errPostNotFound,
      '23514' => tr.errLength,
      '42P01' || 'PGRST205' => tr.errCommunityNotReady,
      _ => tr.errRequestFailed,
    };
  }
  if (error is TimeoutException) {
    return tr.errTimeout;
  }
  return tr.errConnection;
}

/// 사진을 함께 올리는 요청은 느린 인터넷에서 20초를 넘길 수 있어 더 기다린다.
const photoRequestTimeout = Duration(seconds: 90);

Future<T> guard<T>(
  Future<T> Function() action, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  try {
    return await action().timeout(timeout);
  } catch (error, stack) {
    // No tokens, email addresses, passwords, or raw backend payloads in logs.
    if (kDebugMode && error is! AppFailure) {
      debugPrintStack(
        label: 'Request failed: ${error.runtimeType}',
        stackTrace: stack,
        maxFrames: 5,
      );
    }
    throw AppFailure(failureMessage(error));
  }
}
