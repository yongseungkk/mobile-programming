/// 추천 서버 주소를 만든다 (2026-12-01).
///
/// - `mode`가 `api`가 아니면 null(데모 추천).
/// - `apiBaseUrl`이 비어 있으면 Supabase 함수 `SUPABASE_URL/functions/v1`을 쓴다.
/// - 기본 주소의 경로 뒤에 `/recommendations`를 붙인다
///   (`https://x.supabase.co/functions/v1` → `.../functions/v1/recommendations`,
///   로컬 서버 `http://127.0.0.1:8080` → `/recommendations`).
Uri? recommendationEndpointFor({
  required String mode,
  required String apiBaseUrl,
  required String supabaseUrl,
}) {
  if (mode != 'api') return null;
  final raw = apiBaseUrl.trim().isNotEmpty
      ? apiBaseUrl.trim()
      : (supabaseUrl.trim().isEmpty
            ? ''
            : '${supabaseUrl.trim().replaceAll(RegExp(r'/+$'), '')}/functions/v1');
  final base = Uri.tryParse(raw);
  if (base == null ||
      !base.hasAuthority ||
      !['http', 'https'].contains(base.scheme)) {
    return null;
  }
  final path = base.path.replaceAll(RegExp(r'/+$'), '');
  return base.replace(path: '$path/recommendations');
}
