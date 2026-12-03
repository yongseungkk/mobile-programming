# Auth and Community Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** 도원 담당 인증과 커뮤니티 기능을 private 사본에 구현하고 통합 가능한 파일로 전달한다.

**Architecture:** SDK 의존성을 저장소 구현에 한정하고 UI에는 인터페이스를 주입한다. 실제 앱은 Supabase만 사용하며 테스트 더블은 test/support에만 둔다. 서버의 RLS와 열 권한으로 게시글 소유권을 강제한다.

**Tech Stack:** Flutter 3.41.9 / Dart 3.11.5, supabase_flutter 2.18.3, flutter_test.

**Spec:** `docs/superpowers/specs/2026-11-16-auth-community-design.md`

## Global Constraints
- 사용자 지정 사본 `private/group/cooking`에서만 작업. Git 초기화/원본 수정/공유 저장소 push 없음.
- `supabase_flutter: 2.18.3`으로 고정, lockfile 유지.
- 제목 1–80자, 본문 1–5000자, 닉네임 1–30자, 가입 비밀번호 최소 8자.
- 원격 프로젝트 ID `xtjjkzgocegdecoxxoan`; 기존 Planner와 혼용 금지.
- 이메일 인증 유지, secret/service_role 키 사용 금지.

## Review Focus
- 가입 결과 session=null: 메일 확인 안내를 보여주고 커뮤니티로 이동하지 않는다.
- 세션 만료/로그아웃 시 열린 상세·편집 화면도 닫히며 이전 사용자의 내용이 남지 않는다.
- 다른 사용자의 게시글 변경과 user_id/created_at 조작을 DB에서 차단한다.
- 통신 실패·중복 탭·화면 이탈 후 async 완료 시 예외나 중복 저장이 없다.
- 좁은 화면과 큰 글꼴에서도 폼·상세·목록이 스크롤되며 읽을 수 있다.

### Task 1: 연결 설정과 인증 경계
Files: `lib/core/{app_config,validators,failures,app_theme}.dart`, `lib/features/auth/{auth_repository,supabase_auth_repository}.dart`, `test/{validators,auth_repository}_test.dart`, `pubspec.yaml`.
Produces: `AppUser(id,email,displayName)`, `AuthRepository.currentUser`, `Stream<AppUser?> authStateChanges`, `signIn(email,password)`, `signUp(email,password,displayName)` → bool session created, `resendSignup(email)`, `signOut()`.
- [x] Write failing validation and auth HTTP-boundary tests; run and inspect expected failures.
- [x] Implement models, config checks, auth adapter and safe localized error messages.
- [x] Run task tests and record evidence.

### Task 2: 인증 UI와 앱 진입
Files: `lib/{main,app}.dart`, `lib/features/auth/{auth_page,auth_gate}.dart`, `test/auth_flow_test.dart`, `test/support/fakes.dart`.
Consumes: Task 1 AuthRepository. Produces: `MyApp(authRepository,postRepository)` and authentication gate.
- [x] Write failing widget tests: validation, login failure/retry, pending confirmation, confirmation-link resend, session transition.
- [x] Implement login/signup forms, verification mode, busy states and root gate.
- [x] Test screen-width/text-scale behavior and run task tests.

### Task 3: 게시글 저장과 DB 권한
Files: `lib/features/community/{post,post_repository,supabase_post_repository}.dart`, `supabase/schema.sql`, `tool/test-rls.mjs`, `test/post_repository_test.dart`.
Produces: `CommunityPost`, `PostRepository.list(offset,limit)`, `get(id)`, `create(requestId,title,body)`, `update(id,title,body)`, `delete(id)`.
- [x] Write failing tests for real adapter HTTP payload, latest-first pages, zero-row mutation, errors and invalid input.
- [x] Implement repository, SQL schema, indexes, explicit grants, ownership RLS, immutable author/time.
- [x] Test SQL against local Postgres-compatible engine if available; inspect hosted schema before any remote changes.

### Task 4: 커뮤니티 UI와 전달
Files: `lib/features/community/{community_page,post_detail_page,post_editor_page}.dart`, `test/community_flow_test.dart`, `config/supabase.example.json`, `README.md`, `docs/HANDOFF.md`, `tool/` scripts, Android internet permission.
Consumes: AuthRepository and PostRepository; only authenticated users can reach all community routes.
- [x] Write failing widgets for post CRUD flow, other-owner controls, retry, pagination and route reset on signout.
- [x] Implement UI and integrate MyApp, run all tests and analyzer.
- [x] Build web and Android debug APK; visually inspect login/community screens where tooling supports it.
- [x] Recheck remote permission, finish available live checks, record exact remaining setup if access is still missing.
- [x] Compare with original, prepare selected changed-file package and handoff instructions.

## Execution rulings
User explicitly authorized autonomous work while away. No further review/approval checkpoint is required for the reversible local implementation. Existing private copy replaces a worktree. No Git commits because user requested copy/paste and the copy has no .git directory.

