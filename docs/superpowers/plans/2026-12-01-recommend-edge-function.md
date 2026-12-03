# 추천 서버 Supabase Edge Function 배포 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 로컬 Python 추천 서버와 같은 규칙의 추천 API를 Supabase Edge Function(`recommendations`)으로 배포하고, 앱이 로그인 토큰을 붙여 그 주소를 쓰게 한다.

**Architecture:** 순수 로직(`logic.ts`: 요청 검사·프롬프트·응답 검사)과 HTTP 처리(`handler.ts`: CORS·로그인 확인·OpenRouter 호출, fetch·env 주입)를 나누고, `index.ts`는 `Deno.serve(handler)`만 한다. 로직·핸들러는 Node 24의 TypeScript 실행(`node --test`)으로 테스트한다. 앱은 `AuthRepository.accessToken()`으로 토큰을 받아 보내고, 주소는 `SUPABASE_URL/functions/v1/recommendations`를 기본으로 만든다.

**Tech Stack:** Supabase Edge Functions(Deno), TypeScript, Node 24 `node:test`, Flutter/Dart, Supabase CLI(`npx supabase@<고정 버전>`), PowerShell 5.1.

**Spec:** `docs/superpowers/specs/2026-12-01-recommend-edge-function-design.md`

## Global Constraints
- OpenRouter 키는 앱·저장소·로그에 절대 넣지 않는다. Supabase Secrets `OPENROUTER_API_KEY`에만.
- 모델 기본값 `nvidia/nemotron-3.5-super-vl:free`, JSON 모드 `schema`, 생각 끄기(`reasoning: {enabled: false}`), `max_tokens` 8000, temperature 0.7, OpenRouter 제한 시간 55초 — Secrets `OPENROUTER_MODEL`·`OPENROUTER_JSON_MODE`·`OPENROUTER_REASONING`·`OPENROUTER_MAX_TOKENS`가 있으면 그 값(서버와 같은 의미·범위: 1000~16000).
- 검사 규칙·한도·오류 코드는 `tools/recommendation/server.py`와 같다(재료 1~40개, avoidTitles ≤20, packSizes ≤150, 본문 ≤128KB, 레시피 ≤3, 알레르기 관련 식품 거르기, 최근 메뉴 거르기).
- 알레르기 목록은 앱(`allergen_terms.dart`)·Python(`server.py`)·함수(`logic.ts`) 세 곳이 같아야 한다.
- 로그인하지 않은 요청은 401 `unauthorized`. 게이트웨이 JWT 확인은 끄고(`--no-verify-jwt`) 함수 안에서 `GET {SUPABASE_URL}/auth/v1/user`(헤더 `Authorization: Bearer <토큰>`, `apikey: <publishable>`)로 확인. publishable 키는 `SUPABASE_PUBLISHABLE_KEYS` JSON의 `default`, 없으면 `SUPABASE_ANON_KEY`.
- 실제 OpenRouter 호출은 미리 알리고 횟수를 보고한다. 무료(`:free`) 모델만.
- 새 텍스트 파일은 CRLF. PowerShell 스크립트는 UTF-8 BOM.
- 로그에는 상태·코드만. 토큰·설문·레시피·키는 남기지 않는다.

## Review Focus
1. 만료되었거나 가짜인 로그인 토큰 → 401 (Auth가 401/403을 돌려줄 때) — Task 2 테스트.
2. Supabase Auth 자체가 응답하지 않거나 500 → 502 `auth_unavailable`(사용자 탓 아님) — Task 2 테스트.
3. OpenRouter가 ```json 으로 감싼 답 / finish_reason=length → 감싸기 벗기기 / 502 `ai_incomplete` — Task 1·2 테스트.
4. `API_BASE_URL`이 `https://x.supabase.co/functions/v1/`처럼 끝에 `/`가 있거나 없을 때 둘 다 `/functions/v1/recommendations` — Task 3 테스트.
5. 로그인 세션이 없는 상태에서 추천 요청(토큰 null) → 앱이 Authorization 없이 보내고 서버 401 → 앱이 "다시 로그인" 계열 오류를 보여 줌(기존 401 처리 확인) — Task 3 테스트.

---

### Task 1: 함수 로직 `logic.ts` (Python 서버 규칙 이식)

**Files:**
- Create: `supabase/functions/recommendations/logic.ts`
- Test: `supabase/functions/recommendations/logic.test.ts`
- Modify: `tools/recommendation/test_server.py` (세 목록 비교)

**Interfaces:**
- Produces:
  - `class ApiError extends Error { status: number; code: string }`
  - `validateRequest(data: unknown): RecRequest` — `server.py` `validate_request`와 같은 정규화(만료 재료 제외, `allergyRelatedFoods` 추가, `avoidTitles`/`packSizes`는 비어 있으면 생략). 잘못되면 `ApiError(400,'invalid_request')`.
  - `type ModelConfig = { model: string; jsonMode: 'schema'|'object'; reasoningOff: boolean; maxTokens: number }`
  - `modelConfig(env: Record<string,string|undefined>): ModelConfig` — Global Constraints의 기본값·범위.
  - `buildPayload(req: RecRequest, cfg: ModelConfig): Record<string, unknown>` — `server.py` `build_payload`와 같은 모양(system 프롬프트 언어 치환, schema/object 모드, `provider.require_parameters: true`).
  - `parseAnswer(envelope: unknown, req: RecRequest): { recipes: unknown[] }` — finish_reason≠stop → `ApiError(502,'ai_incomplete')`, 감싸기 벗기기, `validate_recipes`와 같은 검사(packShare 범위 밖 → null, 알레르기·싫어하는 재료 레시피만 빼기, 최근 메뉴 빼기), 잘못된 형식 → `ApiError(502,'invalid_ai_response')`.
  - `ALLERGEN_TERMS`, `ALLERGEN_ALIASES` (server.py와 같은 값·같은 순서), `relatedAllergenFoods`, `excludedTerms`, `hasExcluded`.
  - `SYSTEM_PROMPT`, `RECIPE_SCHEMA`: server.py 문자열·스키마를 그대로 옮긴다.

- [ ] **Step 1: 실패하는 테스트 작성** — `logic.test.ts`에 `test_server.py`의 검증 테스트를 옮긴다: 만료 재료 제거, 잘못된 필드 거절, 대두 알레르기 → `allergyRelatedFoods`에 `두부`, 두부 레시피만 빠짐(`['egg']` 남음), `계란` 별칭, 모르는 알레르기는 관련 식품 없음, avoidTitles 같은 이름 제거(전부면 원래 유지), packShare 11 → null, finish_reason `length` → `ai_incomplete`, ```` ```json ... ``` ```` 벗기기, `modelConfig({})` = 기본값, `OPENROUTER_MAX_TOKENS: '99999'` → 16000.
- [ ] **Step 2: 실패 확인** — Run: `node --test supabase/functions/recommendations/` → FAIL(모듈 없음)
- [ ] **Step 3: `logic.ts` 구현** — Deno·Node 공통 기능만 사용(전역 `fetch` 안 씀, import 없음).
- [ ] **Step 4: 통과 확인** — Run: `node --test supabase/functions/recommendations/` → 모두 PASS
- [ ] **Step 5: `test_server.py`에 `test_allergen_list_matches_function` 추가** — `logic.ts`에서 `ALLERGEN_TERMS = {...}`·`ALLERGEN_ALIASES = {...}` 블록을 정규식으로 읽어 `server.ALLERGEN_TERMS`/`ALIASES`와 같은지. Run: `cd tools/recommendation; py -3 -m unittest test_server` → PASS

### Task 2: HTTP 처리 `handler.ts` + `index.ts`

**Files:**
- Create: `supabase/functions/recommendations/handler.ts`, `supabase/functions/recommendations/index.ts`
- Test: `supabase/functions/recommendations/handler.test.ts`

**Interfaces:**
- Consumes: Task 1 전부.
- Produces: `createHandler(deps: { fetch: typeof fetch; env: Record<string,string|undefined>; log?: (m: string) => void }): (req: Request) => Promise<Response>`. `index.ts`: `Deno.serve(createHandler({ fetch, env: Deno.env.toObject() }))`.
- 응답: JSON `{ recipes }` 또는 `{ error: code }`, 모든 응답에 `Access-Control-Allow-Origin: *`, `Access-Control-Allow-Headers: authorization, apikey, content-type`, `Access-Control-Allow-Methods: POST, OPTIONS`.

- [ ] **Step 1: 실패하는 테스트 작성** — 가짜 fetch로:
  - OPTIONS → 204 + CORS 헤더
  - POST에 Authorization 없음 → 401 `unauthorized`, Auth·OpenRouter 호출 0번
  - Auth가 401 → 401 `unauthorized`; Auth가 500 또는 fetch 예외 → 502 `auth_unavailable`
  - `OPENROUTER_API_KEY` 없음 → 500 `server_not_configured`
  - 정상: Auth 200 → OpenRouter에 `Authorization: Bearer <env 키>`, body.model = 기본 모델, 응답 200 `{recipes:[...]}`
  - OpenRouter 429 → 429 `ai_provider_error`; 그 밖의 4xx는 `server.py`와 같은 매핑(400·401·402·403·429는 그대로, 나머지 502)
  - Content-Type이 JSON 아님 → 400 `expected_json`; 본문 128KB 초과 → 413 `invalid_body_size`; GET → 405 `method_not_allowed`
  - 로그 함수에 토큰·키 문자열이 들어가지 않음
- [ ] **Step 2: 실패 확인** — Run: `node --test supabase/functions/recommendations/` → FAIL
- [ ] **Step 3: `handler.ts`·`index.ts` 구현** — OpenRouter 호출은 `AbortSignal.timeout(55000)`, 시간 초과 → 504 `ai_timeout`. publishable 키는 Global Constraints 규칙으로 고른다.
- [ ] **Step 4: 통과 확인** — Run: `node --test supabase/functions/recommendations/` → 모두 PASS

### Task 3: 앱이 토큰을 보내고 함수 주소를 쓰게

**Files:**
- Modify: `lib/features/auth/auth_repository.dart` (인터페이스에 `Future<String?> accessToken();`), `lib/features/auth/supabase_auth_repository.dart` (`client.auth.currentSession?.accessToken`), `test/support/fakes.dart` (가짜 토큰 `'test-token'`, 로그아웃 상태면 null)
- Modify: `lib/features/home/home_shell.dart` (`TeamRecommendationTab`에 `getAccessToken: widget.authRepository.accessToken`; 주소 계산을 아래 함수로)
- Create: `lib/features/recommendation/data/recommendation_endpoint.dart`
- Test: `test/recommendation_endpoint_test.dart`, 기존 `test/home_shell_test.dart`에 토큰 전달 확인 추가

**Interfaces:**
- Produces: `Uri? recommendationEndpointFor({required String mode, required String apiBaseUrl, required String supabaseUrl})` — mode≠`api` → null; apiBaseUrl 비어 있으면 `supabaseUrl + '/functions/v1'`; 그 경로 끝 `/`를 떼고 `/recommendations`를 붙임; http/https 아니면 null.

- [ ] **Step 1: 실패하는 테스트 작성** — `recommendationEndpointFor`:
  - `('demo', '', 'https://x.supabase.co')` → null
  - `('api', '', 'https://x.supabase.co')` → `https://x.supabase.co/functions/v1/recommendations`
  - `('api', 'https://x.supabase.co/functions/v1/', '')` → 같은 주소
  - `('api', 'http://127.0.0.1:8080', '')` → `http://127.0.0.1:8080/recommendations`
  - `('api', 'ftp://a', '')` → null
  - home_shell: `recommendationEndpoint`를 준 HomeShell에서 추천 탭을 열면 `find.byType(TeamRecommendationTab)` 위젯의 `getAccessToken!()` 결과가 `'test-token'`.
  - `HttpRecommendationService`(MockClient): `getAccessToken`이 null을 주면 요청에 Authorization 헤더가 없고, 서버 401 → `RecommendationFailureKind.auth` (기존 case 401 처리 유지 확인).
- [ ] **Step 2: 실패 확인** — Run: `flutter test test/recommendation_endpoint_test.dart test/home_shell_test.dart` → FAIL
- [ ] **Step 3: 구현** — `defaultRecommendationEndpoint`는 `recommendationEndpointFor(mode: fromEnvironment('APP_MODE', 'demo'), apiBaseUrl: fromEnvironment('API_BASE_URL', ''), supabaseUrl: fromEnvironment('SUPABASE_URL', ''))`. 예전 기본값 `http://10.0.2.2:8080`은 없앤다(설계: API_BASE_URL 없으면 Supabase 함수).
- [ ] **Step 4: 통과 확인** — Run: `flutter test` → 모두 PASS, `flutter analyze` → 오류·경고 0

### Task 4: 배포 스크립트와 배포

**Files:**
- Create: `tools/recommendation/deploy-function.ps1` (UTF-8 BOM, CRLF)
- Create: `tools/recommendation/set-openrouter-secret.ps1` (UTF-8 BOM, CRLF)
- Create: `supabase/config.toml`이 필요하면 `[functions.recommendations] verify_jwt = false`만 (CLI가 `--no-verify-jwt`로 충분하면 만들지 않음)

**Interfaces:**
- `deploy-function.ps1`: `npx --yes supabase@<npm view로 확인한 고정 버전> functions deploy recommendations --project-ref xtjjkzgocegdecoxxoan --no-verify-jwt`, 프로젝트 루트 기준 실행.
- `set-openrouter-secret.ps1`: `config/openrouter.local.txt`를 읽어 임시 env 파일(`OPENROUTER_API_KEY=<값>`)을 `$env:TEMP`에 만들고 `secrets set --env-file <임시> --project-ref xtjjkzgocegdecoxxoan` 실행 뒤 `finally`에서 임시 파일 삭제. 키 값을 출력하지 않음. 키 파일이 없거나 `sk-or-v1-`로 시작하지 않으면 멈춤.

- [ ] **Step 1: CLI 버전 확인** — Run: `npm view supabase version` → 버전 기록(설치 전 도원에게 알림: `npx`가 CLI를 내려받음, 크기)
- [ ] **Step 2: 두 스크립트 작성·문법 검사** — PowerShell Parser `ParseFile` 오류 0
- [ ] **Step 3: 도원 — `npx supabase@<버전> login`** (브라우저 승인, Claude는 기다림)
- [ ] **Step 4: Claude — `deploy-function.ps1` 실행** → "Deployed Functions" 출력
- [ ] **Step 5: 도원 — `set-openrouter-secret.ps1` 실행** → "Finished supabase secrets set"
- [ ] **Step 6: 토큰 없이 확인** — Run: `Invoke-WebRequest -Method Post https://xtjjkzgocegdecoxxoan.supabase.co/functions/v1/recommendations -ContentType application/json -Body '{}'` → 401 `unauthorized` (OpenRouter 호출 없음)

### Task 5: 실제 확인·문서·GitHub 폴더 복사

**Files:**
- Modify: `README.md` (실행: `--dart-define=APP_MODE=api`만 붙이면 Supabase 함수 사용, 배포·키 등록 스크립트, 로컬 Python 서버는 PC 테스트용), `docs/DECISIONS.md`, `docs/EXPERIMENTS.md`(#6), `docs/storage-and-mobile-check-2026-11-30.md`(M1·M2·M3 상태)
- 복사: 바뀐 앱·함수·스크립트·README를 GitHub 폴더로 (작업 기록 docs 제외)

- [ ] **Step 1: 웹에서 실제 추천 1번** (호출 1회 미리 알림) — `flutter run -d chrome --web-port 8090 --dart-define-from-file=config/supabase.local.json --dart-define=APP_MODE=api`, 로그인 후 추천 → 카드 표시. 호출 수 보고.
- [ ] **Step 2: 전체 테스트** — `flutter test`, `node --test supabase/functions/recommendations/`, `py -3 -m unittest test_server` 모두 PASS
- [ ] **Step 3: 문서 갱신** (수치는 실제 값만)
- [ ] **Step 4: GitHub 폴더 복사·확인** — 키 파일 없음, 키 문자열 검색 0, 그 폴더에서 테스트 PASS. 커밋은 도원.
