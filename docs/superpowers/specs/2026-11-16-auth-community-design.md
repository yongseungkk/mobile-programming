# 모프: 도원 담당 기능 설계

## 목표와 작업 범위
Flutter 기본 앱을 Supabase 회원가입·로그인·로그아웃과 요리 커뮤니티로 확장한다.
사용자는 이동 중 추가 질문 없이 구현하도록 승인했다. 작업 위치는 `private/group/cooking` 사본이며 원본과 Planner 프로젝트는 건드리지 않는다.

## 결정
- 기존 Flutter/Dart 구조를 유지한다. `supabase_flutter`는 확인된 안정판 2.18.3으로 고정하고 lockfile을 포함한다. v3은 현재 패키지 목록에서 사전 배포이므로 사용하지 않는다.
- 별도 서버 없이 Flutter SDK와 Supabase Auth/Data API를 사용한다. 별도 서버 도입은 이 과제 범위에서 이점이 작고 팀원 통합 부담이 크다.
- 로그인은 이메일·비밀번호 방식이다. 가입 시 닉네임을 Auth metadata에 저장한다. 이는 표시용이며 권한 판단에 사용하지 않는다.
- 이메일 확인을 유지한다. 확인 메일 발송 시 로그인됐다고 표시하지 않고 인증 후 로그인하도록 안내한다. 인증 메일 재발송과 모바일 callback URL을 지원한다.
- 게시글은 제목 1–80자, 본문 1–5000자, 표시 닉네임 1–30자다. 공백만 있는 값은 거절한다. 가입 비밀번호는 최소 8자이며 로그인에서는 기존 비밀번호 길이를 제한하지 않는다.
- 커뮤니티는 로그인한 사용자만 읽고 작성한다. 작성자만 수정·삭제한다. 삭제 전 확인하며 실패 시 원래 데이터를 유지한다.
- 초기 커뮤니티는 텍스트 게시글 목록·상세·작성·수정·삭제, 새로고침과 더 보기를 제공한다. 댓글·좋아요·사진은 이번 범위에 포함하지 않는다.
- 색상·글꼴·버튼은 한 theme 파일에 모은 임시 Material 테마다. 용승의 공통 스타일과 쉽게 교체한다.
- 경환의 프로필·설문, 용승의 재료, 찬범의 LLM 기능을 구현하지 않는다. `AuthRepository.currentUser`와 `Supabase.instance.client`를 팀 통합 지점으로 문서화한다.

## 구조
`core`: 설정, 입력 검증, 사용자 메시지, 공통 테마.
`features/auth`: 앱 사용자 모델, 인증 저장소, Supabase 구현, 로그인·가입 UI, 인증에 따른 화면 전환.
`features/community`: 게시글 모델, 저장소, Supabase 구현, 목록·상세·편집 화면.
`app.dart`: 위 저장소를 주입받는 앱. `main.dart`: 설정을 읽고 Supabase 초기화.
테스트에서만 메모리 저장소를 사용하며 실행 앱은 가짜 로그인이나 가짜 저장 성공을 제공하지 않는다.

## DB
프로젝트 ID: `xtjjkzgocegdecoxxoan`.
`public.community_posts`: UUID ID, `user_id`→`auth.users`, 작성자 표시 이름, 제목·본문, 서버 생성·수정 시각.
읽기는 authenticated, 삽입은 본인 ID, 수정과 삭제는 소유자만 허용한다. UPDATE의 USING과 WITH CHECK를 모두 둔다.
명시적 GRANT와 RLS를 함께 적용한다. 클라이언트가 작성자 ID나 작성 시각을 바꾸지 못하도록 INSERT/UPDATE를 열 단위로 허용한다.
사용자 ID와 최신순 정렬에 인덱스를 둔다. 권한 우회 함수는 만들지 않는다.
편집 화면별 client_request_id UUID를 유지하고 UNIQUE(user_id,client_request_id)로 응답 유실 후 재시도도 한 행으로 조정한다.
신규 스키마 SQL은 사본에 보관한다. 원격 적용 전에 기존 테이블을 읽어 충돌 여부를 확인한다.

## 연결 제약과 실패 처리
현재 연결 도구에서 이 프로젝트에 permission 오류가 발생한다. Chrome 창은 최소화 상태라 UI 접근도 실패했다.
Project URL은 사용자 제공 ID에서 정할 수 있지만 publishable key는 아직 읽지 못했다.
설정은 `--dart-define-from-file`로 주입한다. secret/service_role 키는 사용하지 않는다.
설정 누락·초기화 실패·네트워크 실패·권한 거절을 사용자 메시지와 재시도로 처리한다.
원격 권한이 풀리면 테이블 확인 → SQL 적용 → 실제 인증/저장/RLS 검증을 진행한다. 불가능하면 로컬 완료와 원격 미검증을 정확히 구분한다.

## 검증
입력 검증, 실제 HTTP 경계의 인증·CRUD 요청, 위젯의 오류·중복 제출 방지·세션 전환·게시글 흐름을 검사한다.
SQL은 가능하면 로컬 Postgres 호환 런타임에서 사용자 A/B 및 anon의 권한과 소유자 변경 금지를 검증한다.
최종 `flutter analyze`, 전체 `flutter test`, 웹/Android 빌드를 실행하고 원본과 변경 파일 목록을 비교한다.

