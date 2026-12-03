# 도원 담당 기능 인계

## 결과와 현재 제한

작업 사본: `C:/Users/songd/Documents/ChatGPT/private/group/cooking`.
원본 GitHub 연결 폴더와 Planner Supabase 프로젝트는 수정하지 않았다.
새 프로젝트는 [xtjjkzgocegdecoxxoan](https://supabase.com/dashboard/project/xtjjkzgocegdecoxxoan)이다.

구현: 이메일/비밀번호 회원가입, 닉네임 입력, 이메일 확인 대기·재발송, 로그인/로그아웃,
SDK 세션 유지, 인증 상태에 따른 진입 제한, 텍스트 게시글 목록/더보기/상세/작성/수정/삭제.
오류 메시지·재시도·중복 제출 방지·삭제 확인·미저장 글 나가기 확인을 제공한다.

원격 Supabase 연결 도구는 이 프로젝트에서 `You do not have permission to perform this action`을 반환했다.
브라우저 대체 경로도 URL을 신뢰성 있게 확인하지 못해 Computer Use가 중단됐다.
따라서 **publishable key를 읽거나 실제 DB를 생성하지 않았으며, 실제 가입 메일·기기 간 저장은 미검증**이다.
코드가 준비된 것과 실제 서버 연결이 완료된 것은 구분해야 한다.

## 돌아온 뒤 필요한 설정

1. 새 프로젝트 접근을 허용하도록 Supabase 연결 범위를 갱신하거나, 프로젝트의 public publishable key를 로컬 설정에 넣는다.
   비밀번호·service_role·secret key는 앱 설정에 넣지 않는다.
2. `config/supabase.example.json` → `config/supabase.local.json` 복사 후 publishable key를 채운다.
3. 프로젝트의 기존 `public` 테이블을 확인한다. `community_posts`가 없는 신규 DB에서만
   `supabase/schema.sql` 전체를 SQL Editor로 **한 번** 실행한다. 파일은 transaction이므로 실패 시 일부만 적용되지 않는다.
4. Authentication 설정에서 이메일/비밀번호 가입과 Confirm email을 사용한다.
   Redirect URLs에 `io.mope.cooking://auth-callback/`를 추가한다.
   Android/iOS에 이 scheme을 등록했고 app_links가 처리하도록 Flutter 기본 deep link 처리를 껐다.
5. `flutter run --dart-define-from-file=config/supabase.local.json` 실행 후 본인 테스트 계정으로 가입한다.
   인증 메일 링크를 같은 기기에서 열고 로그인한다. PKCE 흐름은 가입에 사용한 기기의 저장된 verifier가 필요하다.
6. A/B 계정으로 목록 공유, A 글을 B가 수정/삭제할 수 없는지, 재실행 로그인 유지와 로그아웃을 확인한다.

Supabase 기본 SMTP는 팀에 등록된 주소만 발송하는 등의 제한이 있다. 팀 외 사용자가 가입할 앱은
Custom SMTP를 설정해야 한다. 현재 발송 서비스는 임의로 추가하거나 인증을 해제하지 않았다.
참고: [공식 SMTP 가이드](https://supabase.com/docs/guides/auth/auth-smtp),
[모바일 인증 링크](https://supabase.com/docs/guides/auth/native-mobile-deep-linking),
[Flutter deep link 충돌 방지](https://docs.flutter.dev/ui/navigation/deep-linking).

웹을 실행할 때는 로컬 JSON의 `AUTH_REDIRECT_URL`을 해당 웹 주소(예: `http://localhost:8080/`)로 바꾸고
같은 URL을 Supabase 허용 목록에 등록한다. 모바일 scheme과 웹 URL을 섞지 않는다.

## DB 권한과 데이터

`community_posts`의 열:

| 열 | 의미 |
|---|---|
| id | 서버가 생성하는 UUID |
| user_id | Auth 사용자 ID, 삭제 시 게시글도 cascade 삭제 |
| client_request_id | 편집 화면에서 한 번 만든 UUID. 재시도 중복 저장 방지 |
| author_name | 작성 당시 표시 닉네임. 인증 권한에 사용하지 않음 |
| title / body | 각각 1–80자 / 1–5000자, 공백만 있는 값 금지 |
| created_at / updated_at | 서버 시각. 클라이언트가 변경할 수 없음 |

로그인한 사용자는 전체 게시글을 읽는다. 삽입/수정/삭제는 본인 소유 행으로 제한한다.
열 단위 INSERT/UPDATE 권한으로 작성자와 시각 위조를 막는다.
동일 사용자와 요청 ID에는 UNIQUE 제약을 두고 충돌 시 기존 글을 확인한다.
RLS는 UI의 수정 버튼 숨김과 별개로 DB에서 적용한다.

SQL은 프로필·설문·재료 테이블을 만들지 않는다. 새 테이블 자동 공개를 꺼도 명시적 GRANT로 접근할 수 있다.

## 팀원 통합 지점

- 경환: `AuthRepository.currentUser` 또는 `Supabase.instance.client.auth.currentUser`의 `id`를 프로필/설문 소유자 키로 사용한다.
  가입 닉네임은 `userMetadata['display_name']`에 있다. 실제 profile 테이블과 수정 저장은 경환 담당이다.
  기존 글의 `author_name`은 작성 시점의 스냅샷이므로 닉네임 변경이 과거 글에 소급 반영되지 않는다.
- 용승: 재료 저장 코드는 용승이 같은 Supabase client/user ID로 연결한다.
  임시 공통 스타일은 `lib/core/app_theme.dart` 한 파일에서 교체한다.
- 찬범: 저장된 재료/설문과 사용자 ID를 받아 추천을 구현한다. 이 사본에는 LLM 호출이나 LLM 키가 없다.
- 앱 통합: 현재 로그인 뒤 기본 진입은 커뮤니티다. 팀 공통 홈/탭을 합칠 때
  `lib/features/auth/auth_gate.dart`의 `CommunityPage` 진입을 공통 홈으로 바꾼다.
  인증된 영역의 Navigator와 NavigatorPopHandler는 유지해 Android 뒤로가기를 전달하고
  실제 로그아웃 시 열려 있던 모든 화면을 닫도록 한다.

`PostRepository.create(requestId: ..., title: ..., body: ...)`를 직접 호출할 때는
하나의 작성 작업에 같은 UUID를 재사용하고, 새 글 작성마다 새 UUID를 만든다.
UI 테스트용 메모리 저장소는 `test/support`에만 있다. 실제 앱은 설정 실패 시 가짜 로그인/저장으로 대체하지 않는다.

## 원본으로 복사하는 방법

완료 파일 묶음은 `../deliverables`의 ZIP과 변경 목록으로 제공한다.
ZIP 안의 상대 경로를 원본 `group/cooking`에 맞춰 옮긴 뒤 `flutter pub get`을 실행한다.
팀원이 같은 파일을 수정했다면 덮어쓰기 전 비교한다. 특히 `lib/main.dart`, `pubspec.yaml`,
AndroidManifest와 Info.plist는 각 팀 변경을 합쳐야 한다.
DB 설정 파일과 SQL은 파일을 복사했다고 자동으로 원격에 적용되지 않는다.

## 검증 범위

정확한 최종 결과는 `docs/VERIFICATION.md`에 기록한다.
위젯 테스트는 화면 흐름과 세션/오류 처리를, HTTP 경계 테스트는 실제 Supabase SDK가 만드는 요청을 검사한다.
PGlite 검사는 Postgres의 RLS·열 권한·제약 조건을 실행한다.
이는 실제 호스팅 Supabase에서 이메일, 토큰, PostgREST 설정, SDK 저장소까지 끝까지 확인한 결과와는 다르다.
iOS URL 설정은 작성했으나 Windows 환경에서는 iOS 빌드를 실행하지 않았다.

별도 개발용 화면 미리보기:

```powershell
flutter build web --target=tool/preview.dart --output=build/preview-web
node tool/serve-preview.mjs
```

`http://127.0.0.1:8788/`은 로그인 화면, `http://127.0.0.1:8788/?screen=community`는 샘플 커뮤니티다.
이 진입점은 미리보기 배너를 표시하고 메모리 데이터만 사용한다. 실제 앱 배포에는 `lib/main.dart`를 사용한다.
