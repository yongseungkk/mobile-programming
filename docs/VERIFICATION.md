# 검증 결과 — 2026-11-16

## 실행 환경

Flutter 3.41.9 / Dart 3.11.5, Windows.
supabase_flutter 2.18.3과 uuid 4.6.0을 고정하고 pubspec.lock을 포함했다.

## 통과한 검사

| 검사 | 결과 |
|---|---|
| `flutter test --no-pub --reporter expanded` | 31개 통과 |
| `flutter analyze --no-pub` | No issues found |
| `npm.cmd test --prefix tool` | 로컬 Postgres 검사 21개 통과 |
| `flutter test tool/render_previews_test.dart` | 렌더링 검사 2개 통과, PNG 5개 생성 |
| `flutter build apk --debug --no-pub` | Android 디버그 APK 생성 |
| `flutter build web --no-pub` | 실제 앱 웹 빌드 통과 |
| `flutter build web --target=tool/preview.dart --output=build/preview-web --no-pub` | 개발용 샘플 미리보기 빌드 통과 |

기능 구현 전 기본 카운터 테스트도 1개 통과했다. 새 테스트는 관련 기능이 없을 때 실패를 확인한 뒤 구현했다.
SDK 테스트 응답 형식은 UTF-8, 응답 request, API-version 헤더, PKCE 저장소 등 실제 SDK 조건에 맞췄다.

## 주요 회귀 검사

- 이메일 확인이 필요한 가입은 로그인됐다고 표시하지 않는다.
- 잘못된 자격 증명·입력 누락·공백/길이 제한을 처리한다.
- 로그인/작성 버튼 연타는 요청 하나만 전송한다.
- 실제 세션 종료 시 상세·작성 화면과 모달을 제거한다.
- 일시적인 Auth 스트림 연결 오류는 작성 중인 내용을 지우지 않는다.
- Android 시스템 뒤로가기가 내부 상세/작성/확인 대화상자에 전달된다.
- 작성/수정/삭제 성공과 실패 시 내용 보존, 다른 작성자의 버튼 제한을 확인한다.
- 첫 페이지 새로고침 실패 후 재시도는 첫 페이지를 다시 교체한다.
- HTTP 응답이 서버 저장 후 유실되거나 20초 뒤 도착해도, 같은 요청 ID로 재시도해 중복 행을 만들지 않는다.
- 실제 Postgres 엔진에서 anon 접근, 다른 사용자 행 변경, 작성자/시각/요청 ID 변경, 공백/초과 길이 값을 차단한다.
- Postgres UNIQUE 제약과 conflict-ignore를 함께 실행해 중복 요청이 한 행으로 유지되는지 검사한다.

## 코드 리뷰와 화면 확인

독립된 읽기 전용 리뷰에서 발견한 세 가지 Important 이슈와 새로고침 재시도 이슈를 재현·수정했다.
기술적으로 남겨 둔 리뷰 지적은 없다. 리뷰 이후 추가 회귀 테스트와 전체 테스트가 통과했다.

Flutter 테스트 렌더러로 로그인/가입/커뮤니티/게시글 상세의 모바일 화면과 데스크톱 로그인 화면을 생성했다.
로그인·가입·커뮤니티·데스크톱 PNG를 직접 확인했다. 360px 폭/큰 글꼴 가입 화면 테스트도 통과했다.
이는 실제 휴대폰이나 실제 브라우저에서 실행한 화면 검증을 뜻하지 않는다.

## 산출물과 미검증 영역

- 실제 앱 코드: `lib/`.
- DB 최초 설정: `supabase/schema.sql` — **원격 적용 전**.
- 설정 예시: `config/supabase.example.json` — 실제 publishable key 없음.
- 디버그 APK: `build/app/outputs/flutter-apk/app-debug.apk` — 연결 설정 없는 빌드이므로 실제 서비스 로그인에 사용할 수 없다.
- 실제 웹 빌드: `build/web/` — 동일하게 설정 키를 넣어 재빌드해야 한다.
- 개발용 웹 미리보기: `build/preview-web/` — 명시적인 미리보기 배너, 메모리 데이터만 사용.
- 정적 PNG: `artifacts/previews/` — 테스트용 샘플 데이터.

새 Supabase 프로젝트 접근 권한 오류가 마지막 확인에서도 계속 발생했다. 브라우저 제어는 현재 URL을 신뢰성 있게
판별하지 못해 중단됐다. 따라서 원격 테이블·정책 적용, 실제 가입 메일과 인증 callback, 기기 재시작 후 SDK 저장소,
다른 기기와의 게시글 공유, 호스팅 DB advisors 결과는 확인하지 않았다. iOS 빌드는 macOS 환경에서 별도 확인이 필요하다.

원본 폴더에 파일을 되돌리거나 GitHub에 commit/push하지 않았다. 복사 묶음과 변경 해시는 `../deliverables/`에 제공한다.
