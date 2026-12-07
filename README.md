# LLM 에이전트 기반 요리 도우미 앱 — FreshPlate
> 보유한 식재료와 취향에 맞춰 메뉴를 추천하고, 조리 과정을 안내하는 요리 도우미

**화면 디자인 (2026-12-07):** 용승 디자인(`모프-디자인` 브랜치의 `모프 팀플.pdf`)을 적용했다. 앱 이름 FreshPlate, 초록 #3F8159·연회색 바탕·흰 카드. 태블릿 가로처럼 넓은 화면(너비 840 이상)은 왼쪽 세로 메뉴와 2단 카드, 좁은 화면은 아래 탭. 공통 색·카드는 `lib/core/app_theme.dart`의 `AppTheme`, `PageHeader`, `SectionCard`, `WideSplit`.

## 프로젝트 소개
요리에 익숙하지 않은 사람들이 가지고 있는 식재료로
무엇을 만들지 결정하고 직접 요리할 수 있도록 돕는 앱이다

사용자의 식재료, 취향, 조리 가능 시간 등을 바탕으로
LLM 에이전트가 메뉴를 추천하고 단계별 조리 방법을 안내한다

## 주요 사용자
- 요리 경험이 적어 간단한 조리 안내가 필요한 자취생
- 보유한 식재료를 활용해 식사를 준비하려는 사용자

## 해결하려는 문제
- 식재료는 있지만 어떤 요리를 만들 수 있는지 판단하기 어렵다
- 레시피를 찾아도 재료나 조리 시간이 자신의 상황과 맞지 않는다
- 유통기한이 얼마 남지 않은 음식들을 까먹다가 결국에는 버리게 된다

## 주요 기능 — (기획 중)
- 설문조사 (개인 취향, 상태)
- 보유 식재료 입력 및 관리
- 취향과 조리 시간을 반영한 메뉴 추천
- 필요한 재료와 단계별 조리 방법 안내
- 커뮤니티

## LLM 에이전트의 역할
사용자의 자연어 요청에서 식재료와 조리 조건을 파악하고
대화를 통해 조건을 조정하며 요리 과정을 돕는 역할을 한다

## 팀 작업 통합 (2026-11-28, 도원)

GitHub 저장소 `yongseungkk/mobile-programming`의 각 담당 작업을 이 폴더에 복사해 하나의 앱으로 합쳤다.
로그인하면 공통 홈(`lib/features/home/home_shell.dart`)의 하단 탭 4개로 이동한다.

| 탭 | 담당 | 코드 | 가져온 곳 |
|---|---|---|---|
| 식재료 | 용승 | `lib/features/ingredients/` | `김용승-파트` 브랜치 `ingredient_manager_source.zip` (lib·test만) |
| 메뉴 추천 | 찬범 | `lib/features/recommendation/`, `lib/recommendation_demo_page.dart`, `tools/recommendation/` | `feature/meal-recommendation` 브랜치 (eb3a03f) |
| 커뮤니티 | 도원 | `lib/features/community/` (+ 로그인 `lib/features/auth/`) | 이 폴더의 기존 작업 |
| 마이페이지 | 경환 | `lib/features/my_page/` | `main` 브랜치 `lib/features.zip` (362182d) |

- 탭은 처음 누를 때 만들어진다. 첫 탭은 식재료.
- 식재료·마이페이지·최근 추천 메뉴는 계정별로 Supabase에 저장하고 기기에 사본을 둔다(아래 "기기 간 데이터 연동").
- 추천 탭은 용승 식재료 탭에서 **체크한 재료**와 경환 마이페이지 **설문**으로 추천한다(`lib/integration/team_context_mapper.dart`).
  - 용승 화면에는 수량이 없어 `수량 미입력`으로 보낸다. 재료는 서버 한도인 40개까지만 보낸다.
  - 설문 → 추천 형식: 알레르기→allergies, 피하고 싶은 재료→dislikes, 선호 음식 종류→preferredCuisines, 식이 목표→diet(없으면 `제한 없음`), 요리 능력 1~3/4~7/8~10점→초보/보통/익숙함(답 없으면 초보). 매운맛 질문이 없어 spiceLevel은 `상관없음`.
  - 나이·성별·좋아하는 음식·예산·음식 모험 성향·건강 메모는 `CookingSurvey`의 선택 항목(ageYears, gender, favoriteDishes, budgetPerWeekKrw, adventurousness, healthNote)으로 보낸다. 답이 없으면 JSON에 넣지 않는다. 예산은 2026-12-02부터 "일주일 장보기 예산"(budgetPerWeekKrw)이고 AI에는 방향을 잡는 참고값으로만 쓰인다(예전에 저장한 한 끼 예산은 옮기지 않음, 서버는 예전 APK의 budgetPerMealKrw도 받음). 예산 100만 원 초과는 보내지 않고, 건강 메모는 500자까지 자른다.
  - 재료·설문이 바뀌면 추천 탭을 다시 열 때 새 입력으로 불러온다. 추천 화면의 `관리`는 식재료 탭으로 이동한다.
  - 기본은 배포된 Supabase 함수(`SUPABASE_URL/functions/v1/recommendations`)로 실제 추천(2026-12-02부터). `--dart-define=APP_MODE=demo`면 데모 추천(실제 AI 호출 없음), `API_BASE_URL`을 주면 그 서버를 쓴다(예: 로컬 Python 서버).
  - 찬범 데모용 `lib/recommendation_demo_page.dart`, `lib/demo/context_editor_screen.dart`는 앱에서 더 이상 열지 않지만 지우지 않았다.
- 로그아웃: 마이페이지 → 설정 → 계정 → 로그아웃(확인 창을 거친다). 커뮤니티 탭 위 로그아웃 버튼도 그대로 있다.

### 식재료 분류 (2026-11-30)

- 식재료 목록을 조미료·양념 / 채소 / 과일 / 고기 / 해산물 / 달걀·유제품 / 밥·면·빵 / 가공식품 / 기타로 묶어 보여 준다.
- 이름으로 자동 분류한다(`lib/features/ingredients/ingredient_category.dart`의 사전). 틀리면 각 재료의 ⋮ → "분류 바꾸기"에서 고르고, "자동"으로 되돌릴 수 있다.
- 새 계정에는 기본 재료 5개(소금·설탕·간장·식용유·후추)가 체크 해제 상태로 들어간다(2026-12-02, 예전 소금·당근·설탕·무에서 바꿈). 체크해야 추천에 쓰이고, 지운 기본 재료는 다시 생기지 않는다. 목록은 `lib/features/ingredients/ingredient.dart`의 `defaultIngredientNames`.

### 같은 메뉴 반복 추천 방지 (2026-11-30)

- 앱이 최근 추천받은 메뉴 이름을 계정별로 15개까지 기억해 두고(`lib/features/recommendation/data/recommendation_history.dart`), 다음 요청에 `avoidTitles`로 함께 보낸다.
- 서버(`tools/recommendation/server.py`)는 프롬프트에 "최근 메뉴와 거의 같은 메뉴 금지, 한 번에 주는 메뉴끼리 조리법·요리 종류를 다르게"를 넣고, temperature를 0.3에서 0.7로 올렸다.
- 그래도 최근 메뉴가 다시 오면 서버와 앱이 한 번 더 뺀다(띄어쓰기·대소문자 무시). 다 빠지면 빈 화면 대신 원래 결과를 보여 준다.
- 결과 아래 "다른 메뉴 보기" 버튼: 같은 조건으로 다시 요청하면 방금 본 메뉴는 피한다.
- (2026-12-02) 서버가 최근 메뉴에서 요리 종류(볶음밥·국 등, 최근 3개)와 자주 쓴 재료(최근 6개 중 절반 이상)를 코드로 뽑아 `avoidDishTypes`·`overusedIngredients`로 함께 넘긴다. 이름 거르기는 한쪽 이름이 다른 쪽을 품는 경우(예: "순한 돼지고기 김치찌개")까지 본다. 요리 종류가 연속되는 것은 줄었고, 재료 알림은 모델이 잘 따르지 않는다(docs의 실험 #12). 배포 함수에도 2026-12-02에 다시 배포해 반영했다.

### 부족한 재료 예상 금액 (2026-11-30, 2026-12-02 화면에서 뺌)

- **2026-12-02부터 카드에 금액을 보여 주지 않고, 요청에 장보기 단위(packSizes)도 보내지 않는다.** 가게마다 가격이 달라 정확하지 않아서다. 아래는 예전 동작이고, 계산·가격표 코드(`recipe_cost.dart`, `price_table.dart`)는 아직 남아 있다.
- (예전) 레시피 카드에 "장보기 약 ○~○원"(통째로 살 때)과 "이번 한 끼 몫 약 ○~○원"(쓰는 만큼), 남는 재료, 한 끼 예산 비교를 보여 준다.
- 가격: `lib/features/recommendation/data/price_table.dart`. KAMIS 소매가격(2026-11-27)의 전통시장~유통업체 가격 범위. 시세가 바뀌면 이 파일을 고친다.
- 쓰는 비율(packShare)은 LLM이 앱이 보낸 장보기 단위(packSizes) 기준으로 답한다. 금액은 앱이 계산한다(LLM은 가격을 말하지 않는다).
- 물·소금·설탕·식용유·간장 같은 기본 양념은 집에 있다고 보고 금액에서 빼고 "기본 양념은 … 뺐어요"로 알린다.

### 실제 LLM으로 로컬 테스트 (2026-11-30)

- `tools/recommendation/start-local.ps1`: 추천 서버를 띄운다. OpenRouter 키는 `config/openrouter.local.txt`에 키 한 줄만 넣어 두면 그 키를 쓰고, 파일이 없거나 비어 있으면 실행할 때 화면에 안 보이게 입력받는다. 이 파일은 `.gitignore`에 들어 있어 올라가지 않는다. 모델과 설정은 스크립트 안에서 바꾼다.
- 서버 설정(환경변수, 없으면 예전과 같음): `OPENROUTER_JSON_MODE=object`(형식 강제를 지원하지 않는 모델), `OPENROUTER_REASONING=off`(생각 모델이 답 한도를 다 써서 잘릴 때), `OPENROUTER_MAX_TOKENS`(1000~16000, 기본 3500). 실패하면 이유(상태 코드·OpenRouter 메시지)만 서버 창에 찍는다.
- 앱은 `--dart-define=APP_MODE=api --dart-define=API_BASE_URL=http://127.0.0.1:8080`을 붙여 띄운다.

### 추천 서버 배포: Supabase 함수 (2026-12-01)

휴대폰에서도 실제 AI 추천이 되도록 추천 서버를 Supabase Edge Function `recommendations`로 올렸다.

- 주소: `https://xtjjkzgocegdecoxxoan.supabase.co/functions/v1/recommendations` (https)
- 코드: `supabase/functions/recommendations/` — `logic.ts`(요청·응답 검사, 알레르기 관련 식품, 최근 메뉴, 안내문; `server.py`와 같은 규칙), `handler.ts`(CORS·로그인 확인·OpenRouter 호출), `index.ts`(진입점).
- **로그인한 사람만** 쓸 수 있다. 앱이 로그인 토큰을 `Authorization: Bearer`로 보내고, 함수가 Supabase Auth에 확인한다. 토큰이 없거나 가짜면 401.
- OpenRouter 키는 Supabase 함수 비밀 설정(`OPENROUTER_API_KEY`)에만 있다. 앱·GitHub에는 없다. 모델 기본값은 nemotron :free(생각 끄기, 답 한도 8000). 같은 Secrets에 `OPENROUTER_MODEL` 등을 넣으면 바꿀 수 있다.
- 실행: `flutter run -d chrome --web-port 8090` (설정 기본값이 코드에 있어 옵션 없이 이 함수를 씀, PC의 Python 서버 필요 없음).
- 다시 배포할 때(관리자만):
  - `config/supabase-access-token.local.txt`에 Supabase 액세스 토큰 한 줄(권한: Project settings 읽기, Edge Functions·Edge function secrets 읽기·쓰기). GitHub에 올리지 않는다.
  - `tools/recommendation/deploy-function.ps1` — 함수 올리기.
  - `tools/recommendation/set-openrouter-secret.ps1` — `config/openrouter.local.txt`의 키를 Secrets에 등록(키 값은 화면에 안 찍음).
- 테스트: `node --test "supabase/functions/recommendations/*.test.ts"` (Node 24). 알레르기 목록과 안내문이 앱·Python·함수 세 곳에서 같은지는 `tools/recommendation/test_server.py`가 확인한다.
- 무료 한도: Supabase 무료 요금제는 함수 호출 한 달 50만 번, 한 번 실행 최대 150초. OpenRouter 무료 모델은 하루 호출 수 제한이 있다.

### 기기 간 데이터 연동 (2026-12-01)

같은 계정이면 폰·노트북 어디서든 식재료·마이페이지(설문·소개·프로필 사진)·최근 추천 메뉴가 같다.

- 서버: Supabase 표 `user_app_data`(계정+종류마다 JSON 한 줄, 본인만 읽기·쓰기). 프로필 사진은 `community-images/<계정ID>/profile.png`.
- SQL: `supabase/user-app-data-2026-12-01.sql`(표·권한), `supabase/rls-check-user-data-2026-12-01.sql`(권한 확인, ok 9개 모두 true여야 함). `schema.sql`에도 들어 있다.
- 앱: `lib/features/sync/` — 기존 기기 저장(용승·경환·도원 것)을 사본으로 두고 서버와 맞춘다. 화면·컨트롤러는 그대로.
  - 불러오기: 서버 내용 우선. 서버에 없으면 기기 데이터를 서버로 옮긴다(업데이트 전 데이터 보존). 서버에 못 닿으면 기기 사본.
  - 저장: 기기 → 서버. 서버 저장이 실패하면 다음에 기기 내용을 먼저 올린다(오프라인 수정 보존).
  - 두 기기에서 동시에 고치면 저장 직전에 서버 내용을 다시 읽어 합친다(서로 다른 재료·항목을 고쳤으면 둘 다 남음). 같은 값을 둘 다 바꿨으면 나중에 저장한 쪽. 다른 기기의 변경은 앱을 다시 열면 보인다(실시간 아님).
- 앱 언어는 기기마다 따로다.

### 사용 AI 모델 (2026-12-01 기준)

- **지금 모델: `nvidia/nemotron-3.5-super-vl:free`** (OpenRouter 무료 모델, 비용 0원). 배포 함수는 `logic.ts`의 기본값(또는 Secrets `OPENROUTER_MODEL`), 로컬 서버는 `start-local.ps1`의 `OPENROUTER_MODEL` 한 줄로 바꾼다.
- **처음 쓰려던 모델: Google Gemma 4 31B (free)** — 쓰지 못했다.
  - 서버는 답을 정해진 JSON 형식으로 강제(structured outputs)하는데, 이 모델의 제공사(Google)가 그 기능을 지원하지 않아 오류가 났다.
  - 형식 강제를 끄는 설정(`OPENROUTER_JSON_MODE=object`)을 만들어 다시 시도했지만 제공사 요청 제한(429)에 연속으로 걸렸다.
- **nemotron으로 바꾼 이유:** 형식 강제를 지원하는 무료 모델이라서.
- **nemotron에 맞춘 설정:** 답하기 전 "생각(reasoning)"에 답 길이 한도를 다 써서 답이 잘렸다. 그래서 생각을 끄고(`OPENROUTER_REASONING=off`) 답 길이 한도를 3,500에서 8,000으로 올렸다(`OPENROUTER_MAX_TOKENS=8000`). 이 설정으로 실제 호출이 정상 동작하는 것을 확인했다.

### 아이디로 가입·로그인 (2026-12-02)

- 가입·로그인 첫 칸은 **아이디**(영어 소문자·숫자·_ 4~20자)다. 앱이 내부에서 `<아이디>@cooking.demo` 이메일로 바꿔 Supabase에 넣는다(`lib/features/auth/login_id.dart`). 대문자는 소문자로 바꾸고, 같은 아이디로는 두 번 가입할 수 없다("이미 사용 중인 아이디예요"). `@`가 들어가면 예전처럼 이메일 계정으로 로그인한다.
- **전제:** Supabase 대시보드 → Authentication → Sign In / Providers → Email의 **"Confirm email"을 꺼야** 한다(실제 메일이 없는 주소라서). 켜져 있으면 앱이 "서버에서 이메일 확인을 꺼야 해요"라고 안내한다.
- "아이디 기억하기"를 켜면 로그아웃해도 아이디가 채워져 있다(비밀번호는 저장하지 않는다). 로그인 상태는 앱을 껐다 켜도 유지된다.
- 비밀번호를 잊으면 찾을 수 없다(알려진 한계). 새 아이디로 가입하거나, 같은 아이디가 꼭 필요하면 팀이 Supabase 대시보드 → Authentication → Users에서 그 계정을 지운 뒤 다시 가입한다(그 계정의 기록도 지워진다).
- 데모(같은 와이파이 30~40명)용으로 Authentication → Rate Limits의 "sign-ups and sign-ins"를 30 → 300(5분·IP당)으로 올려 두었다(2026-12-02). 무차별 비밀번호 대입을 막는 값이므로 **데모가 끝나면 30으로 되돌린다.** "Confirm email"도 2026-12-02에 껐다.

### 이번 주 식단 (2026-12-02~03, 1~3단계)

추천 탭 위에서 [오늘 한 끼]와 [이번 주 식단]을 고른다. 이번 주 식단은 "메인 재료를 먼저 고르고, 그 재료로 만들 요리를 고르고, 장을 본다"는 흐름이다. 가격은 계산하지 않는다(설문의 일주일 장보기 예산은 AI 참고값).

1. **며칠**(1~7) → "이번 주 집밥 ○끼"(설문에서 고른 집밥 끼니 수 × 며칠, 안 골랐으면 하루 1끼)
2. **메인 재료 고르기**: 정해진 22개(고기·해산물·달걀/두부·간편식·면·채소, `lib/features/meal_plan/main_ingredients.dart`). 알레르기·관련 식품·싫어하는 재료·채식이면 숨기고, 냉장고에 있으면 표시한다. 직접 입력도 된다.
3. **요리 고르기**: AI가 메인 재료별로 요리를 제안한다. 후보는 최대 min(며칠+3, 메인 재료 수×3, 10)개. 서버가 요리 재료에 메인 재료가 없으면 쓰는 다른 메인으로 옮기거나 빼고, 3개 미만이면 한 번 더 묻는다(2026-12-03, docs의 실험 #18).
4. **[장보기 목록 보기]**: 고른 요리의 재료 중 냉장고에 없는 것만, 같은 재료는 한 줄에 요리별 양으로 보여 준다. 기본 양념은 따로 접는다. [집에 있어요]로 빼고, 장을 본 뒤 산 것을 체크해 **[냉장고에 넣기]**를 누르면 식재료 탭에 체크된 상태로 들어간다.
5. **[조리법 보기]**: 고른 요리 이름 그대로 조리법을 받는다(서버 `targetTitle`).

- **만든 요리 기록(4단계, 2026-12-03)**: 레시피 화면 맨 아래 [오늘 이걸로 만들었어요]를 누르면 그 레시피가 그대로 "내가 만든 요리"에 저장된다(한 끼 추천·식단 둘 다). 마이페이지 "요리한 메뉴" 숫자가 기록 수이고, 누르면 목록·이름 검색·저장된 레시피(AI 다시 안 부름)를 볼 수 있다. 계정당 최근 100개, 기기와 서버(`user_app_data`의 `cooked_dishes`)에 저장. **서버 저장 전에 `supabase/user-app-data-kinds-2026-12-03.sql`을 SQL Editor에서 한 번 실행해야 한다.** 코드: `lib/features/cooked/`
- **식단 저장(2026-12-03)**: 고른 식단·장보기 상태(며칠·메인 재료·요리·고른 요리·[집에 있어요]·산 것 체크)는 기기와 서버(`user_app_data`의 `meal_plans`, 같은 SQL)에 저장되어 앱을 다시 열어도 [이번 주 식단]에 그대로 있다. 최근 8개까지 남긴다(지난 식단 보는 화면은 아직 없음). 조리법은 저장하지 않고 열 때 다시 받는다.
- **커뮤니티 공유(5단계, 2026-12-03)**: [오늘 이걸로 만들었어요]로 기록하면 "커뮤니티에 공유해 볼까요?"를 묻고, [공유하기]면 제목("오늘 만든 요리: ○○")·재료·만드는 법이 채워진 글쓰기가 열린다. 사진은 글쓰기에서 고르고 [올리기]는 사용자가 누른다. 올리면 기록에 글 번호가 남아 "내가 만든 요리" 목록에 "커뮤니티에 올렸어요"로 표시되고, 안 올린 요리는 목록의 [공유하기]로 나중에 올릴 수 있다. 코드: `lib/features/cooked/cooked_share.dart`
- 코드: `lib/features/meal_plan/`, `lib/integration/fridge_adder.dart`, 서버는 `supabase/functions/recommendations/logic.ts`의 `mode: "meal_plan"`(로컬 `tools/recommendation/server.py`와 같게 유지). 설계: `docs/superpowers/specs/2026-12-02-weekly-meal-plan-design-v2.md`

### AI 요청이 몰릴 때 (2026-12-02)

- 무료 AI 모델은 계정 전체로 1분 요청 수에 한도가 있다. 데모(30~40명 동시 사용)에서 한도에 걸리면(429) "지금 사용하는 사람이 많아요. 잠시 후 다시 시도해 주세요."를 보여 주고, 다시 시도 버튼은 **20~50초(사람마다 다름)**를 센 뒤 눌린다. 한꺼번에 다시 몰리지 않게 하려는 것이다. 한 끼 추천·식단 둘 다 같다(`lib/features/recommendation/ui/cooldown_retry_button.dart`).
- 실패 시 예시 추천으로 자동 전환하는 방식은 만들다 보류했다(docs/DECISIONS.md).

### 첫 로그인 설문 (2026-12-02)

- 로그인했을 때 마이페이지 설문 답이 하나도 없으면 홈보다 먼저 추천 설문 화면을 띄운다. **필수**라서 뒤로 버튼이 없고 안드로이드 뒤로가기로도 닫히지 않으며, 한 가지 이상 답해 저장해야 홈으로 간다. 저장 전에 앱을 끄면 다음에 다시 뜬다. 설문은 언제든 마이페이지에서 고칠 수 있다(마이페이지에서 열 때는 뒤로 갈 수 있다).
- 마이페이지를 불러오지 못하면 설문을 띄우지 않고, 추천 탭이 "먼저 취향 설문을 저장해 주세요."로 안내한다.
- 실제 앱(`lib/main.dart`)에서만 켜져 있다(`askSurveyOnFirstLogin: true`). 테스트·데모는 기본으로 꺼져 있다.

### 언어 선택 (한국어 / English, 2026-11-28)

- (2026-12-02) 언어를 고른 적이 없으면 **영어로 시작**한다(데모 태블릿이 영어 기반). `--dart-define=DEFAULT_LOCALE=ko`를 붙이면 한국어로 시작한다(개발용 웹 미리보기). 설정에서 고른 언어가 있으면 그 언어를 쓴다.
- 마이페이지 오른쪽 위 ⚙ → 설정 → 언어. 고른 언어는 기기에 저장되고, 첫 실행은 한국어다.
- 번역 문장: `lib/l10n/app_ko.arb`(기준), `lib/l10n/app_en.arb`. 새 문장은 두 파일에 같은 키로 넣고 코드에서 `tr.키`로 쓴다.
- `flutter pub get`/`flutter run` 때 `lib/l10n/app_localizations*.dart`가 자동으로 다시 만들어진다(직접 고치지 않는다).
- 저장되는 값(설문 선택지, 재료 이름, 예시 재료, 기본 닉네임)은 한국어로 저장하고 화면에서만 `trValue()`로 번역한다. 사용자가 쓴 글은 번역하지 않는다.
- 추천 요청에 `language`(ko/en)를 보내고, `tools/recommendation/server.py`가 그 언어로 답하게 한다.

## 도원 담당 구현

Flutter + Supabase 회원가입·로그인·로그아웃·세션 유지와 커뮤니티를 구현했다.
설문·프로필·식재료·LLM 연동은 각 담당자 구현 범위다.

### 커뮤니티 기능 (2026-11-29)

| 기능 | 내용 |
|---|---|
| 글 | 쓰기·수정·삭제(내 글만). 사진 1장(JPG/PNG/WEBP, 5MB, 긴 변 1600px로 줄여 올림), 수정할 때 바꾸기·빼기 |
| 좋아요 | 글 상세의 하트 버튼. 1인 1번, 다시 누르면 취소. 목록에 좋아요 수·댓글 수 표시 |
| 댓글 | 글 상세 아래. 쓰기(1000자)와 내 댓글 삭제(확인 창). 수정·답글은 없음 |
| 즐겨찾기 | 글 상세 오른쪽 위 책갈피. 마이페이지 '저장한 레시피' 숫자 = 즐겨찾기 수, 누르면 목록 |
| 마이페이지 숫자 | '저장한 레시피' = 즐겨찾기한 글 수, '작성한 레시피' = 내가 쓴 글 수 |
| 이름 | 마이페이지 이름 = 계정 이름. 프로필 수정에서 바꾸면 Supabase 계정 이름이 바뀌고, 그 뒤 쓰는 글·댓글에 새 이름이 쓰인다(이미 쓴 글은 그대로) |

- 사진은 비공개 저장소 `community-images`의 `<user_id>/` 폴더에 올리고, 화면에는 1시간짜리 서명 주소로 보여 준다. 로그인한 사람만 볼 수 있다.
- 서버 규칙은 전부 `supabase/schema.sql`에 있다(테이블 4개, 계산 열 4개, 저장소 정책 3개).

**현재 상태 (2026-11-29):** publishable key와 프로젝트 주소가 맞는 것은 확인했다(로그인 서버 HTTP 200, 실제 로그인 성공).
`supabase/schema.sql` 실행 완료(도원). 웹(localhost:8090)에서 실제 서버로 글 쓰기, 좋아요, 즐겨찾기, 댓글 쓰기, 목록의 좋아요·댓글 수, 마이페이지 저장/작성 숫자(1/1), 즐겨찾기 목록을 확인했다. 댓글 삭제(목록 댓글 수 0으로 반영)와 이름 변경(송도원_test → 송도원_test2, 새로고침 뒤에도 유지, 설정·커뮤니티에도 반영 → 원래 이름으로 되돌림)도 확인했다. 사진 업로드도 도원이 직접 확인했다.

권한 규칙 확인: `supabase/rls-check-2026-11-29.sql`을 SQL Editor에서 실행하면 가짜 계정 두 개로 "남의 글·댓글·좋아요 수정/삭제, 남의 이름으로 쓰기, 남의 사진 폴더 업로드"가 막히는지 16가지를 확인하고 결과표만 남긴다(만든 데이터는 되돌린다). 2026-11-29 도원이 실행: 16개 모두 ok = true. 마이페이지 저장은 계정별(`jachwi_hanki.my_page.<계정 ID>`)이다.

### 실행 준비

> 웹으로 테스트할 때는 항상 같은 주소(`--web-port 8090`)로 실행한다. 브라우저는 주소(포트)마다 로그인·식재료·마이페이지 저장을 따로 하므로, 포트가 바뀌면 처음 상태로 보인다. 휴대폰 앱에서는 생기지 않는 일이다.

받은 그대로 바로 실행된다(2026-12-02부터). 팀 Supabase 프로젝트 주소·공개(publishable) 키·로그인 리다이렉트 주소와 추천 모드(`api`)가 `lib/core/app_config.dart`, `lib/features/home/home_shell.dart`에 기본값으로 들어 있다. 공개 키는 앱에 원래 들어가는 값이고 데이터는 서버 RLS가 지킨다. 비밀 키(`sb_secret_...`)·OpenRouter 키는 코드에 넣지 않는다.

```powershell
flutter pub get
flutter run -d chrome --web-port 8090
```

- 필요한 것: Flutter 3.50 이상. 안드로이드 기기는 `flutter run -d <기기>`.
- 데모 추천(정해진 예시 메뉴, AI 호출 없음)으로 띄우려면 `--dart-define=APP_MODE=demo`를 붙인다.
- 다른 Supabase 프로젝트를 쓸 때만: `config/supabase.example.json`을 `config/supabase.local.json`으로 복사해 값을 바꾸고 `--dart-define-from-file=config/supabase.local.json`을 붙인다. 새 프로젝트에는 `supabase/schema.sql`을 한 번 적용하고, Auth Redirect URLs에 `io.mope.cooking://auth-callback/`를 등록한다.
- (PC의 로컬 Python 추천 서버를 쓸 때만) `config/openrouter.local.txt`에 OpenRouter 키 한 줄을 넣는다. 키 파일은 GitHub에 올리지 않는다.

웹에서는 `AUTH_REDIRECT_URL`을 실제 웹 주소로 바꾸고 Supabase 허용 목록에도 같은 주소를 등록한다.
기본 이메일 발송은 팀에 등록된 주소 등 제한이 있으므로 [공식 SMTP 안내](https://supabase.com/docs/guides/auth/auth-smtp)를 확인한다.

### 검증

```powershell
flutter analyze
flutter test
node --test "supabase/functions/recommendations/*.test.ts"
flutter build apk --debug
```

APK 빌드는 Flutter 3.50 이상이 필요하다(Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20). Windows에서 프로젝트 경로에 한글이 있으면 안드로이드 빌드가 거부하므로, 영문 경로(예: `C:\build-tmp\cooking`)에 복사해서 빌드한다.

### 배포용 APK로 친구에게 공유 (2026-12-02)

팀 밖 사람(안드로이드)에게 앱을 써 보게 할 때는 배포용 APK 파일을 보낸다.

**최신 배포용 APK는 저장소의 `output/` 폴더에 있다** (2026-12-03부터 GitHub에도 올림): `output/cooking-release-2026-12-07.apk` (약 55MB, FreshPlate 디자인 적용판). 빌드하지 않고 이 파일을 바로 태블릿에 설치하면 된다. GitHub는 50MB가 넘는 파일에 경고를 띄우지만(한도 100MB) 올라간다. 새로 빌드하면 날짜를 바꾼 새 이름으로 넣고 예전 파일은 지운다(저장소가 커지지 않게).

1. 빌드: 영문 경로에서 옵션 없이 실행한다. 서버 주소·공개 키·추천 모드(실제 AI)는 코드 기본값으로 들어간다.

   ```powershell
   flutter build apk --release
   ```

   결과: `build\app\outputs\flutter-apk\app-release.apk` (약 54MB, 테스트용 `--debug`는 약 180MB라 공유에 부적합). 서명은 아직 디버그 키(`android/app/build.gradle.kts`의 TODO)라 Play 스토어에는 못 올리지만 직접 설치는 된다.
2. 공유: 카톡 등으로 APK 파일을 보낸다. 태블릿·폰에 이미 설치된 앱은 파일로 꺼내 보낼 수 없으니 이 파일을 보낸다.
3. 받은 사람: 파일을 열고 "출처를 알 수 없는 앱" 설치를 허용한다. Play 프로텍트 경고가 뜨면 "무시하고 설치". 같은 서명이라 테스트용 앱 위에 덮어 설치해도 로그인이 유지된다.
4. 회원가입 후 사용. **주의:** Supabase 기본 메일 발송은 프로젝트 팀 주소 위주로만 보내므로 팀 밖 사람에게 가입 확인 메일이 안 갈 수 있다. 그때는 Supabase 대시보드 → Authentication → Sign In / Providers → Email의 "Confirm email"을 끄거나 SMTP를 연결한다(팀이 정해서 바꾼다).

- 아이폰: APK는 설치할 수 없다. 웹 빌드(`flutter build web`)를 Netlify 같은 무료 호스팅에 올려 링크를 보내는 방법이 현실적이다(TestFlight는 맥·Apple 개발자 계정 필요).
- APK에 든 키: Supabase **공개(publishable) 키만** 들어 있다(앱에 원래 들어가는 값, 데이터는 RLS가 지킴). OpenRouter 키는 Supabase 함수 Secrets에만 있고 앱은 함수에 요청만 보내므로 APK에 없다. 2026-12-02 배포용 APK의 파일 374개를 실제 OpenRouter 키·배포 토큰 값과 `sk-or-`·`sbp_` 패턴으로 검사해 없음을 확인했다(`sb_secret_` 글자는 supabase 패키지가 키 종류를 구분하는 접두어뿐).
- 추천은 무료 AI 모델이라 비용은 0원이지만, 사용량 제한에 걸리면 잠시 실패할 수 있다.


