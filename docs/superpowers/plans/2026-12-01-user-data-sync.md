# 기기 간 데이터 연동 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 식재료·마이페이지(프로필 사진 포함)·최근 추천 메뉴를 계정별로 Supabase에 저장해, 같은 계정이면 어느 기기에서든 같게 한다.

**Architecture:** 표 `user_app_data`(계정+종류마다 JSON 한 줄)와 사진 저장소 `community-images/<uid>/profile.png`. 앱에는 `UserDataRemote`(Supabase 접근)와, 기존 Local 저장소를 사본으로 쓰는 `SyncedValue<T>`(불러오기·저장·대기 표시 규칙) 하나를 두고, 세 저장소 인터페이스를 감싸는 얇은 클래스 3개로 연결한다. `home_shell.dart`가 원격이 있을 때만 감싼다.

**Tech Stack:** Flutter/Dart, supabase_flutter 2.18.3, SharedPreferencesAsync, Postgres RLS.

**Spec:** `docs/superpowers/specs/2026-12-01-user-data-sync-design.md`

## Global Constraints
- 종류 이름: `ingredients`, `my_page`, `recent_recipes`. 표 `public.user_app_data(user_id, kind, data jsonb, updated_at)`, 기본키 (user_id, kind), RLS 본인만, `data` 200KB 이하(`pg_column_size(data) <= 204800`).
- 사진: 버킷 `community-images`, 경로 `<uid>/profile.png`, PNG. 덮어쓰기용 update 정책을 본인 폴더로만 추가.
- 원격 my_page JSON에는 `profile.photoBase64`를 넣지 않고 `profile.photoPath`만. 기기 사본에는 사진 포함.
- 서버 저장 실패 → 기기에 대기 표시(`sync.pending.<kind>.<uid>`), 다음 불러오기·저장 때 기기 내용을 먼저 올림.
- 용승·경환의 화면·컨트롤러·Local 저장소 코드는 바꾸지 않는다.
- SQL은 도원이 SQL Editor에서 실행. 새 텍스트 파일 CRLF.

## Review Focus
1. 업데이트 전 기기 데이터가 있고 서버가 비어 있음 → 기기 데이터가 서버로 올라가고 그대로 보임 — Task 2 테스트.
2. 오프라인에서 저장 → 다음 접속 때 서버의 옛 내용이 기기 내용을 덮지 않음 — Task 2 테스트.
3. 서버 JSON이 깨졌거나 형식이 다름 → 앱이 죽지 않고 기기 사본 사용 — Task 2 테스트.
4. 사진을 지움 → 서버 my_page에서 photoPath가 빠지고 다른 기기에서도 사진 없음 — Task 3 테스트.
5. 계정 A로 쓰고 같은 기기에서 계정 B 로그인 → B에게 A의 데이터가 안 보임(키·서버 모두 계정별) — Task 2 테스트.

---

### Task 1: DB SQL
**Files:** Create `supabase/user-app-data-2026-12-01.sql`(표·RLS·크기 제한·updated_at 트리거·storage update 정책), `supabase/rls-check-user-data-2026-12-01.sql`(A가 쓴 행을 B가 읽기/수정/삭제/남의 user_id로 쓰기 → 모두 막힘, 결과표만, 되돌림); Modify `supabase/schema.sql`(같은 내용 끝에 추가).
- [ ] SQL 작성, 문법은 도원 실행으로 확인(Task 5).

### Task 2: 동기화 규칙 `SyncedValue<T>` + 원격 인터페이스
**Files:** Create `lib/features/sync/user_data_remote.dart`, `lib/features/sync/synced_value.dart`; Test `test/sync_test.dart`.
**Interfaces (Produces):**
- `abstract interface class UserDataRemote { Future<Map<String, dynamic>?> load(String kind); Future<void> save(String kind, Map<String, dynamic> data); Future<void> uploadPhoto(Uint8List png); Future<Uint8List?> downloadPhoto(); Future<void> deletePhoto(); }`
- `class SyncedValue<T> { SyncedValue({required String userId, required String kind, required UserDataRemote remote, required Future<T?> Function() readLocal, required Future<void> Function(T) writeLocal, required Map<String, dynamic> Function(T) toRemote, required Future<T> Function(Map<String, dynamic>) fromRemote, SharedPreferencesAsync? preferences}); Future<T?> load(); Future<void> save(T value); }`
- [ ] 테스트(가짜 원격 + 메모리 SharedPreferences): 서버 우선(서버 값 반환 + 기기 사본 갱신), 서버 비고 기기 있음 → 서버로 올림, 둘 다 없음 → null, 원격 실패 → 기기 사본, 저장 시 원격 실패 → 대기 표시 → 다음 load가 기기 내용을 올리고 서버 옛 값 무시, 깨진 서버 JSON → 기기 사본, userId가 다르면 대기 표시가 섞이지 않음.
- [ ] 구현, `flutter test test/sync_test.dart` PASS.

### Task 3: 세 저장소 감싸기 + 사진
**Files:** Create `lib/features/sync/synced_repositories.dart` (`SyncedIngredientRepository implements IngredientRepository`, `SyncedMyPageRepository implements MyPageRepository`, `SyncedRecommendationHistory implements RecommendationHistory` — 모두 Local 저장소 + `UserDataRemote` + userId를 받음), `lib/features/sync/supabase_user_data_remote.dart` (`SupabaseUserDataRemote(SupabaseClient)`); Test `test/sync_repositories_test.dart`.
- my_page 원격 JSON: 기기 JSON에서 `profile.photoBase64`를 빼고 사진이 있으면 `profile.photoPath = '<uid>/profile.png'`. 저장 때 사진이 이전 기기 사본과 다르면 `uploadPhoto`, 사진이 없어졌으면 `deletePhoto`(실패해도 데이터 저장은 진행). 불러올 때 photoPath가 있으면 `downloadPhoto`로 받아 `photoBase64`를 채워 `MyPageData.fromJson`; 받기 실패 시 기기 사본의 사진.
- [ ] 테스트: 세 저장소 왕복, 사진 올림/지움/다른 기기에서 받음, 서버 my_page에 photoBase64가 없음.
- [ ] 구현, 테스트 PASS.

### Task 4: 앱 연결
**Files:** Modify `lib/main.dart`(SupabaseUserDataRemote 생성), `lib/app.dart`·`lib/features/auth/auth_gate.dart`(선택 매개변수 `userDataRemote` 전달), `lib/features/home/home_shell.dart`(원격이 있으면 세 저장소를 Synced로; `myPageRepository`를 직접 준 테스트는 그대로).
- [ ] 위젯 테스트: 가짜 원격을 준 HomeShell에서 식재료 체크 → 원격 `ingredients`에 저장됨.
- [ ] `flutter test` 전체 PASS, analyze 오류·경고 0.

### Task 5: 실제 확인·문서·복사
- [ ] 도원: SQL Editor에서 `user-app-data-2026-12-01.sql` → `rls-check-user-data-2026-12-01.sql` 실행(ok 전부 true).
- [ ] 웹(8090)에서 식재료 체크·설문 저장 → 다른 포트(8091) 같은 계정 로그인 → 같은지 확인.
- [ ] README·DECISIONS·EXPERIMENTS·점검 문서(M8) 갱신, GitHub 폴더 복사(키 0개 확인).
