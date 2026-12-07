# WORKLOG — 작업 과정 기록 (최신이 위)

## 2026-12-07 · 원본 예전 APK 정리 + GitHub 폴더 복사(기록만)
- 요청: "그것도 휴지통으로 보내줘 그리고 github연결 폴더에 복사만 해줘"
- 휴지통: 원본 output의 `cooking-release-2026-12-02-v2.apk`, `cooking-release-2026-12-03.apk` → output에는 `cooking-release-2026-12-07.apk`만 남음
- 복사: 원본과 GitHub 폴더를 비교하니 다른 파일은 `docs/WORKLOG.md` 하나뿐 → 이 파일만 복사. 커밋·푸시는 도원

## 2026-12-07 · 복사 상태 다시 확인 (코드 수정 없음)
- 요청: "지금 여기까지 진행했는데 확인해줘" + "APK에 비밀 키가 없으면 LLM·Supabase를 제대로 쓸 수 있나"
- GitHub 폴더: 원격 main에 새 커밋 없음(HEAD=origin/main=817b182). git status 50줄 = 바뀜 47 + 새 파일 2(test/design_layout_test.dart, output/cooking-release-2026-12-07.apk) + **지워짐 1(output/cooking-release-2026-12-03.apk)**. 바뀜·새 파일 49개는 원본과 바이트까지 같음, 원본에서 바뀌었는데 안 복사된 파일 없음(lib·test·supabase·android/app/src/main·README·pubspec 등)
- 예전 APK(12-03): 앞 기록은 "지우지 않음"이었지만 지금은 휴지통에 있음(지운 시각 12-07 오후 2:37, 원래 위치 GitHub 폴더 output). `git add -A`로 커밋하면 GitHub에서도 지워짐 → 도원 결정 "예전 APK는 지워줘": 지운 상태 그대로 두고 커밋 때 같이 지우기로 함(휴지통에서 영구 삭제는 안 함)
- 확인: GitHub 폴더 analyze 오류·경고 0(안내 79), 원본 flutter test 226개 통과, recipe_cost_view.dart·features.zip 없음, 유통기한은 설명 주석만 남음(로그인 세션 isExpired는 다른 것)
- 새 APK 검사: OpenRouter 키·배포 토큰·service_role 없음. 공개 키(sb_publishable_)·Supabase 주소·함수 경로(…/functions/v1 + /recommendations) 있음. "sb_secret_" 글자는 Supabase 라이브러리가 키 종류를 구분하는 접두어 상수(supabase-2.16.5 api_key.dart)일 뿐 실제 키 아님

## 2026-12-07 · GitHub 폴더로 복사(디자인·유통기한 삭제·새 APK)
- 요청: "복사까지만 해줘"(커밋·푸시는 도원)
- 확인: 복사 전 GitHub를 받아 봄(fetch) → main에 새 커밋 없음, GitHub 폴더에 커밋 안 된 변경 없음
- README: APK 이름을 `cooking-release-2026-12-07.apk`로, 맨 위에 FreshPlate 디자인 설명 추가
- 복사: 원본과 다른 파일 + `output/cooking-release-2026-12-07.apk`. 예전 `output/cooking-release-2026-12-03.apk`는 git에 올라간 파일이라 지우지 않음(도원 확인 필요)

## 2026-12-07 14시 · FreshPlate 디자인 APK 빌드
- 요청: "APK 빌드해줘"
- 방법: 원본 → `C:\build-tmp\cooking` 맞춰 복사(robocopy /MIR) → `flutter build apk --release` 248초, 성공
- 결과: `output/cooking-release-2026-12-07.apk` (57,152,091바이트). 빌드 기록 `tmp/apk-release-build-2026-12-07.log`
- 점검: OpenRouter 키·배포 토큰 없음, publishable 키 있음, 안드로이드 앱 이름 FreshPlate
- 다음: 태블릿 설치·확인(가로 화면 세로 메뉴, 로그인 뒤 화면들) → GitHub 폴더 복사(README의 APK 파일 이름도 바꿔야 함)

## 2026-12-07 · FreshPlate 디자인 적용 (DECISIONS 2026-12-07)
- 요청: GitHub `모프-디자인` 브랜치의 디자인 PDF를 그대로 앱에 적용(배치까지, 이름 FreshPlate, 사진 인식 제외)
- 확인: PDF는 용승(yongseungkk)이 12/03 웹 업로드로 올림, 도원 push 아님. main에는 없음
- 순서(화면마다 테스트 먼저): 테마·이름 → 왼쪽 세로 메뉴 → 로그인 → 재료 → 추천·레시피 → 탭별 화면 이동 → 커뮤니티 목록·글·글쓰기 → 마이페이지·설문
- 새 테스트: `test/design_layout_test.dart`(이름·색, 가로 세로 메뉴/좁은 화면 아래 탭, 로그인 카드, 재료 오른쪽 칸 → 추천 이동, 글 열어도 메뉴 유지·뒤로가기, 마이페이지 카드·로그아웃)
- 고친 기존 테스트: 화면이 길어져 버튼이 화면 밖으로 간 곳에 스크롤(ensureVisible) 추가 — auth_flow, login_id, recommendation_connection, screen, community_social, ingredient_category(스크롤 영역 찾는 방법만)
- 웹 미리보기: 로그인 화면은 확인. 로그인 뒤 화면은 테스트 계정 비밀번호 읽기가 자동 승인 검사에 막혀, 실제 글꼴로 테스트 캡처(tmp/shots)로 확인
- 결과: flutter test 226개 통과

## 2026-12-03 · 유통기한 기능 통째로 삭제 (DECISIONS·EXPERIMENTS #24)
- 요청: "개선으로 남기지 말고 유통기한 부분을 싹 빼줘"
- 서버: `logic.ts`·`server.py` 안내문 3줄 삭제, expiresOn 읽기·기한 지난 재료 빼기 삭제(보내와도 무시). `request.json` 예시도 정리
- 앱: `cooking_context.dart` 재료 모델에서 expiresOn·daysLeft·isExpired 삭제(예전 저장값은 읽을 때 버림), 추천 컨트롤러 expiredCount 삭제, 추천 화면 D-n·"기한 지남" 표시와 안내 삭제, 식단 요청의 기한 거르기 삭제, 예시 화면 날짜 선택 삭제, 예시 재료 날짜 삭제, 문구 5개(ko·en) 삭제 후 gen-l10n
- 테스트 먼저: 함수·파이썬·앱 테스트를 바꿔 실패 확인 → 고친 뒤 flutter 219, 함수 44, 파이썬 41 통과, analyze 오류·경고 0
- 실제 AI 2번(무료): 유통기한 문장 없음. 한국어는 라면 3개가 나옴(종류 다양성 어김, 이번 변경과 무관)
- 남겨 둔 것: README "해결하려는 문제"의 유통기한 줄(팀 기획 문장), 예전 실험 스크립트(tools/recommendation/*_test.py, GitHub 제외)의 'expiresOn': None — 서버가 무시
- 배포: 도원 허락("배포해줘") 뒤 재배포 성공. 배포본(handler·logic·index)=로컬, 배포본의 expir 글자는 "expiresOn은 쓰지 않는다" 주석 1곳뿐, 토큰 없이 401
- 다음: GitHub 폴더 복사, APK는 실제 화면 차이가 없어 다시 안 만들어도 됨(예시 화면만 바뀜)

## 2026-12-03 · AI 추천 방식 설명 + 실제 확인(EXPERIMENTS #23)
- 요청: 추천이 어떻게 되는지 설명, 임의 재료로 직접 테스트
- 확인: 실제 앱 냉장고(용승 재료 화면)에는 유통기한 입력이 없음 → `team_context_mapper.dart`가 expiresOn을 안 보냄. 유통기한은 예시 화면(demo)·예시 재료에만 있음. 안내문의 "유통기한 가까운 재료 먼저"는 지금 쓰이지 않음
- 테스트: 로컬 서버로 무료 모델 4번(실수로 AI 전 400 4번 포함, AI 호출은 4번). 결과는 EXPERIMENTS #23
- 코드 변경 없음. 결정 대기: 유통기한 입력 추가 vs 안내문에서 유통기한 줄 빼기, 다시 물을 때 1개만 오는 것

## 2026-12-03 · GitHub 폴더에 APK·문서 복사
- 요청: "깃허브 폴더에 복사해줘" → 도중에 "apk도 github에 올려"
- 복사: 지난 복사 뒤 바뀐 문서(OVERVIEW·WORKLOG·DECISIONS·README)와 `output/cooking-release-2026-12-03.apk`
- README의 "APK는 GitHub에 올리지 않는다"를 고침(DECISIONS 2026-12-03 항목). 예전 v2 APK는 원본 output에만 두고 GitHub에는 안 넣음
- 커밋·푸시는 도원이 함

## 2026-12-03 13시 · 배포용 APK 빌드
- 요청: "apk 빌드 진행해줘"
- 방법: 원본을 영문 경로 `C:\build-tmp\cooking`으로 맞춰 복사(robocopy /MIR, build·.dart_tool·tmp·output·artifacts 제외) → `flutter build apk --release`(옵션 없음: 기본값 영어 시작·api 모드·publishable 키) 285초, 성공
- 결과: `output/cooking-release-2026-12-03.apk` (57,054,719바이트). 빌드 기록 `tmp/apk-release-build-2026-12-03.log`
- 점검: APK 안에 OpenRouter 키·배포 토큰 없음, publishable 키·아이디 로그인(cooking.demo) 있음
- 예전 `output/cooking-release-2026-12-02-v2.apk`는 그대로 둠
- 다음: 태블릿에 설치해 확인(EXPERIMENTS #13 목록 + 식단·만든 요리·공유)

## 2026-12-03 · GitHub 연동 폴더로 복사
- 요청: "복사하고 지워줘"(도원 허락)
- 복사: 원본과 다른 파일 84개(새 47·바뀐 37). 처음 안내에서 106개라고 한 건 잘못 센 것(docs 수를 잘못 셈), 실제 84개
- 뺀 것: 실제 AI 실험 스크립트 6개(allergy·meal_plan·survey·survey2·target_recipe·variety _test.py), supabase/.temp, tmp·output·artifacts·tool, 키 파일(*.local.*)
- 지움: GitHub 폴더의 `lib/features/recommendation/ui/recipe_cost_view.dart`(원본에서 지운 금액 표시 화면) → 휴지통
- `lib/features.zip`(마이페이지 압축 백업): 도원 결정으로 휴지통(git에서는 삭제로 보임)
- 그대로 둠: `android/cooking_android.iml`(git 무시)
- 확인: 복사한 84개 모두 원본과 같음, GitHub 폴더 `flutter analyze lib test` 오류·경고 0(안내 76, 원본과 같음). 커밋·푸시는 안 함(도원이 함)
- 다음: 도원 커밋·푸시 → APK 빌드 → 태블릿 확인

## 2026-12-03 · 다시 묻기 시간 제한 수정 재배포
- 요청: "배포해줘"(도원 허락)
- 배포: deploy-function.ps1로 recommendations 재배포 성공("Deployed Functions.")
- 확인: 배포본을 내려받아 로컬과 비교 → handler·logic·index 모두 같음(planRetryTimeoutMs 들어감), 토큰 없이 요청하면 401
- 실제 AI 호출은 하지 않음(0번)
- 다음: GitHub 폴더 복사(파일 목록 먼저 보여 주기) → APK 빌드(도원) → 태블릿 확인

## 2026-12-03 05시 · 재배포 + 허락 없이 할 수 있는 테스트·검토
- 요청: "5시에 다시 배포하고, 허락 안 받아도 되는 테스트를 쭉 진행하고 생길 만한 오류를 찾아 검토"
- 배포: 05:01 재료 번호 바로잡기 수정 배포, 배포본=로컬(logic·handler·index) 확인, 토큰 없이 401
- 처음 전체 확인: flutter test 215, 함수 41, 파이썬 전부, 전체 analyze 오류·경고 0
- 검토에서 찾고 고친 것(모두 테스트 먼저 실패 확인):
  1. 식단이 모자라 한 번 더 물을 때 두 번째 요청이 따로 55초까지 기다려, 첫 답 시간과 합쳐 앱 기다림(65초)을 넘으면 첫 답이 있어도 "시간 초과"가 날 수 있었음 → 두 번째는 55초 예산에서 남은 시간만(handler.ts planRetryTimeoutMs, server.py plan_retry_timeout). **이 수정은 함수 재배포 필요(허락 대기) → 같은 날 재배포 완료(위 항목)**
  2. 만든 요리·식단 기기 사본이 깨져 있으면 불러오기가 실패하고, 그 상태로 기록하면 서버까지 새 기록 하나로 덮일 수 있었음 → 깨진 사본은 없는 것으로 읽어 서버에서 다시 받기, 불러오기 실패 상태에서는 저장하지 않고 오류 안내
  3. 긴 레시피 100개면 서버 한 줄 한도(200KB)를 넘어 서버 저장이 조용히 계속 실패할 수 있었음 → 150KB 넘으면 오래된 기록부터 뺌(최신은 남김)
  4. 두 기기 기록이 합쳐지면 순서가 섞임 → 만든 날짜 최신순으로 정렬
- 검토했지만 그대로 둔 것: 식단 저장 크기(식단 하나 약 3KB, 8개면 충분히 작음), 같은 레시피를 다시 열어 또 기록하기(다른 날 또 만들 수 있으니 허용), 지난 식단 보는 화면 없음
- 마지막 확인: flutter test 219, 함수 42, 파이썬 전부, 전체 analyze 오류·경고 0
- 다음: 1번 수정 함수 재배포(도원 허락) → GitHub 폴더 복사·APK

## 2026-12-03 · 영어 화면 점검·고침 — 배포 대기(EXPERIMENTS #22)
- 요청: "남겨두고 다른 거 진행" → 마무리 첫 순서로 영어 문구 점검(데모 태블릿 영어)
- 고친 것: 값 번역 사전 31개+기본 소개, 마이페이지 소개 번역 표시(경환 my_page_screen 한 줄), AI 안내문 이름 언어 규칙(logic.ts·server.py)
- 테스트: 함수 40·파이썬(새 검사 1개씩, 고치기 전 실패 확인), flutter test 215, analyze 0
- 배포(도원 허락) 뒤: 영어 식단 이름 영어 ✅, 영어 한 끼는 AI가 재료 번호를 섞어 502 → 이름으로 바로잡게 고침(함수 41·파이썬 통과, 로컬 2번 확인). **이 수정 재배포는 자동 승인 검사에 막혀 도원 허락 대기**
- 웹 미리보기 8091은 확인 뒤 다시 한국어로 돌려 둠
- 다음: 배포 허락 → 확인, 그다음 GitHub 폴더 복사·APK

## 2026-12-03 · 5단계 만든 요리 커뮤니티 공유 — 완료
- 요청: "5단계 진행"
- 한 것: `lib/features/cooked/cooked_share.dart` — shareTextFor(제목 "오늘 만든 요리: ○○" 80자 안, 본문 요약·[재료]·[만드는 법] 5000자 안), offerShare(권유 창 → 채워진 글쓰기 → 올리면 기록에 글 번호). 글쓰기(도원 post_editor_page)에 선택 인자 initialTitle·initialBody(바꾼 게 없으면 뒤로 갈 때 묻지 않음). 컨트롤러 attachPost. 홈: 기록 성공 직후 권유. 내가 만든 요리 목록: 공유한 요리는 "· 커뮤니티에 올렸어요", 안 한 요리는 [공유하기](묻지 않고 바로 글쓰기). 문구 8개 ko/en
- 하지 않은 것: 기록 목록에 글 사진 보여 주기(설계 v2에 있던 것) — 다음 후보
- 테스트: test/cooked/cooked_share_test.dart 6개(5개는 고치기 전 실패 확인, 목록 테스트 1개는 구현 뒤 작성). 테스트 중 글쓰기 저장 버튼이 긴 본문 때문에 화면 밖이라 스크롤 추가(테스트 수정). flutter test 215개, 전체 analyze 오류·경고 0
- 실제 확인: EXPERIMENTS #21 — 권유 창·채워진 글쓰기·목록 공유 버튼, 도원 허락 뒤 실제로 올려 글 번호 저장·서버 저장·커뮤니티 표시까지 확인. 테스트 글 1개 남음(지울지 도원 판단)
- 다음: 실제 올리기 확인 여부(도원), 마무리(영어 문구 점검·GitHub 복사·APK·태블릿 확인)

## 2026-12-03 · 이번 주 식단 저장·복원 — 완료(EXPERIMENTS #20)
- 요청: "식단 저장"
- 범위(Claude 판단, 알림): 지금 식단(며칠·메인 재료·AI 요리·고른 요리·[집에 있어요]·산 것 체크·직접 추가)을 저장해 다시 열면 그대로. 최근 8개까지 남김(지금 식단이 맨 앞) — 지난 식단 보는 화면은 없음. 조리법은 저장 안 함
- 한 것: `lib/features/meal_plan/saved_meal_plan.dart`(SavedMealPlan·MealPlanBook·기기 저장 `meal_plans.v1.<계정ID>`), SyncedMealPlanRepository(kind meal_plans), MealPlanController에 저장소 — 처음 열 때 복원, 바뀌면 0.8초 모아 저장(서버 요청 줄이기), 새 식단을 받거나 [재료 다시 고르기]면 예전 식단은 뒤로 밀림, 저장 실패해도 화면은 그대로. 홈에서 연결
- 테스트: test/meal_plan/meal_plan_save_test.dart 5개(고치기 전 실패 확인). 그중 "최대 8개" 테스트가 [재료 다시 고르기] 때 받았던 식단이 빈 식단으로 덮이는 문제를 잡아 고침. flutter test 209개, analyze 오류·경고 0
- 실제 확인: 8091 웹에서 저장·새로고침 복원·기기 사본 지우고 서버에서 복원(EXPERIMENTS #20)
- 다음: 5단계 공유

## 2026-12-03 · 4단계 만든 요리 기록 — 완료(실제 서버·화면 확인, EXPERIMENTS #19)
- 요청: "다른 거 진행" (식단 탭 실제 화면 확인 + 다음 단계)
- 한 것:
  - SQL `supabase/user-app-data-kinds-2026-12-03.sql`: user_app_data kind 목록에 meal_plans·cooked_dishes 추가(begin~commit, 확인 SELECT 포함), schema.sql도 같은 목록. **도원이 Supabase SQL Editor에서 실행해야 함(아직 안 함)**
  - 새 `lib/features/cooked/`: CookedDish(레시피 그대로: 이름·시간·인분·난이도·요약·재료 "이름+양"·순서·팁·날짜·공유 글 번호 자리), CookedDishBook(최신이 앞, 최대 100개, 깨진 기록만 건너뜀), 기기 저장 `cooked_dishes.v1.<계정ID>` + 서버 연동 SyncedCookedDishRepository(kind cooked_dishes, 기록 id로 두 기기 합치기), CookedDishController(add·이름 검색·개수), CookedDishesPage(검색·목록·저장된 레시피 열기)
  - 레시피 화면(찬범 recipe_detail_screen): 선택 인자 `onCooked`가 있으면 맨 아래 [오늘 이걸로 만들었어요] → 저장되면 "내가 만든 요리에 저장했어요"로 바뀌고 다시 안 눌림. `showPantryStatus: false`면 저장된 요리 보기에서 "사야 함" 표시 숨김
  - 연결: 한 끼 추천·이번 주 식단 둘 다(home_shell → 추천 탭 → 두 화면). 마이페이지(경환) "요리한 메뉴" 숫자 = 기록 수, 누르면 목록
  - 문구 9개 ko/en
- 테스트: test/cooked/ 7개(고치기 전 실패 확인, 화면 테스트 2개는 기대값을 내가 잘못 써서 고침 — 알림과 버튼에 같은 문구, 순서 앞 번호), flutter test 204개 통과, 전체 analyze 오류·경고 0
- 확인 못 함: 실제 서버 저장(SQL 실행 전이라 서버 저장은 실패하고 기기에만 남았다가 SQL 뒤 다음 열 때 올라감 — 동기화 규칙), 실제 웹·태블릿 화면(8090은 다른 대화의 서버가 쓰는 중이라 새 코드로 못 켬)
- 이번에 안 한 것: 식단(meal_plans) 저장 — 설계 4단계 안의 "식단 최근 8개 저장"은 아직. 지금도 식단·장보기 상태는 앱을 끄면 사라짐
- 도원이 SQL 실행(2026-12-03) → 8091 웹 미리보기에서 저장·서버에서 다시 불러오기·목록·저장된 레시피 확인(EXPERIMENTS #19)
- 다음: 식단 저장 여부 결정 → 5단계 공유

## 2026-12-03 · 점검 ①② 고침: README·analyze 설정 (+ 식단 안내문 한 줄)
- 요청: "README·analyze 먼저"
- 한 것: analysis_options.yaml exclude에 `tmp/**` → 프로젝트 전체 `flutter analyze` 오류·경고 0(안내 69). README에 「이번 주 식단 (1~3단계)」「AI 요청이 몰릴 때」 항목 추가
- 같이 고친 것: #18에서 넣은 안내문 "냉장고 재료는 메인이 아님"이 달걀·라면·감자처럼 냉장고에도 있는 재료를 메인으로 고른 경우와 어긋남 → "메인에 없는 냉장고 재료는 메인으로 붙이지 말 것"으로 바꿈(logic.ts·server.py 같게, 검사 테스트는 고친 뒤에 추가). 함수 39·파이썬 전부 통과
- 배포: 도원 허락 뒤 재배포(토큰 없이 401). 달걀을 메인으로 고른 경우 실제 AI 2번 → 달걀 요리 정상(EXPERIMENTS #18 덧붙임)
- 실제 앱 화면 확인(웹 미리보기, testid_0005, 태블릿 크기): 식단 요리 4개 모두 메인과 맞음(EXPERIMENTS #18)
- 다음: 4단계(만든 요리 기록, SQL 실행 필요)

## 2026-12-03 · 식단 품질 문제(#17) 원인 찾고 고침 — 배포 완료
- 요청: "품질 문제 먼저"
- 원인(EXPERIMENTS #18): 안내문 모순(요리 수 > 메인 수×3)으로 냉장고 요리를 메인에 억지로 붙이거나 냉장고 재료를 메인으로 붙여 서버가 뺌, "1개만"은 AI 원래 답이 1개
- 고친 것(logic.ts·handler.ts·server.py): 후보 수 상한 메인×3, 안내문 3줄, 메인 재료 검사(옮기기·빼기), 알레르기 검사에 요리 이름·처음 메인 포함, 3개 미만이면 한 번 더 묻고 합치기(비슷한 이름 제외, 번호 겹침 해결)
- 확인: 함수 39·파이썬 전부 통과(고치기 전 실패 확인), 실제 AI 12번(무료, 0원). 앱 코드는 안 바꿈
- 배포: 도원 허락 뒤 재배포 성공, 토큰 없이 401. 낮춘 기준으로 3번 확인 — 6·4·5개, 모두 호출 1번, 재료에 메인 모두 있음(실제 AI 총 15번, 무료)
- 확인 못 함: 실제 앱 화면의 식단 탭(로그인 필요)
- 다음: README·analyze 설정(점검 ①②) 또는 4단계

## 2026-12-03 · 다른 계정에서 한 작업 전체 점검 — 완료(코드 수정 없음)
- 요청: "다른 클로드 계정으로 진행한 것 보고 잘못된 부분 있는지 전체 점검"
- 확인한 것: flutter test 197개 통과, `flutter analyze lib test` 오류·경고 0(안내 67), 함수 33·파이썬 33 통과 — WORKLOG 숫자와 같음. 배포된 Supabase 함수(logic·handler·index)를 내려받아 로컬과 비교 → 같음. ko·en 문구 키 433개씩 일치, 영어 파일에 한글 없음. 코드·문서에 실제 비밀 키 없음. 필수 설문은 기기에 먼저 저장해 서버가 안 돼도 갇히지 않음. 냉장고 넣기 전에 식재료가 이미 불러와져 있음
- 찾은 것(고치지 않음, 도원 판단 대기): ① README에 일주일 식단·429 대기 안내 항목이 없음(WORKLOG·DECISIONS에만) ② analysis_options가 tmp/를 빼지 않아 프로젝트 전체 analyze가 tmp/fallback-wip 때문에 오류 ③ #17 품질 문제(메인 재료 안 맞는 요리, 요리 1개만 오는 원인) 미해결 ④ 일부 테스트는 구현 뒤에 써서 실패 먼저 확인 안 됨(dish_recipe 버튼 검사, meal_plan_test, home_meals) ⑤ output의 APK v2는 이 변경 전 버전
- 다음: 도원이 고를 것 — ①②를 지금 고칠지, ③ 품질 먼저인지 4단계 먼저인지

## 2026-12-02 (밤) · 바꾼 버전 실제 웹 테스트 — 완료
- 요청: "바꾼 버전으로 테스트 진행" + 남은 한도 확인(5시간 35%, 주간 14% 사용)
- 한 것: 8090의 예전 미리보기 서버(16:08, 바꾸기 전 코드)를 도원이 끈 뒤 새 코드로 다시 켬, testid_0005 로그인 유지 상태로 식단 1~3단계·장보기·냉장고 넣기·설문 화면 확인 → EXPERIMENTS #17
- 고친 것: [조리법 보기]·[집에 있어요] 버튼이 체크 상자에 합쳐져 따로 안 눌리던 문제 → `_CheckRow`(체크 상자·글·버튼 분리). dish_recipe_test에 "버튼이 체크 상자가 아닌지" 검사 추가(고친 뒤에 써서 고치기 전 실패 확인은 못 함). flutter test 197개 통과, analyze 0
- AI 호출 3번(무료, 0원). testid_0005 냉장고에 돼지고기·두부 추가됨
- 남은 문제(다음 후보): 메인 재료와 안 맞는 요리(달걀라면이 두부 아래), 요리가 1개만 오는 경우 — 서버에서 요리 재료에 메인 재료가 있는지 검사 / 웹에서 첫 클릭이 안 먹는 현상은 태블릿 터치로 확인 필요
- 다음: 4단계(만든 요리 기록, SQL 실행 필요) 또는 위 품질 문제 먼저

## 2026-12-02 (밤) · 3단계 고른 요리의 조리법 받기 — 완료(실제 화면 확인 전)
- 요청: "3단계 진행"
- 설계(세부):
  - 서버(logic.ts·server.py 같게): 한 끼 요청에 `targetTitle`(60자 이하)·`targetIngredients`(식단에서 정한 재료 "이름 양", 30개 이하)가 있으면 그 요리 하나만, 이름 그대로. 이때 최근 메뉴 거르기·피할 요리 종류·많이 쓴 재료 알림은 끄고, "가진 재료 1개 이상" 조건도 끔(장 안 봤을 수 있음). 알레르기 거르기는 그대로
  - 앱: RecommendationRequest에 targetTitle·targetIngredients, MealPlanService에 recipeFor, MealPlanController.recipeFor(dishId)(요리별로 한 번 받은 조리법은 다시 안 부름), 요리 카드에 [조리법] → 기존 레시피 상세 화면
- 진행:
  - [x] 서버 테스트·구현(logic.ts·server.py, 안내문에 "Chosen dish" 문단 추가) — 함수 33·파이썬 33 통과(고치기 전 실패 확인). 아직 배포 안 함
  - [x] 앱: RecommendationRequest targetTitle·targetIngredients, parseRecipes가 target이면 가진 재료 없어도 받음, MealPlanService.recipeFor(Http는 한 끼 recommend 재사용, 데모는 예시 조리법), MealPlanController.recipeFor(요리별 캐시, loadingRecipeId) — test/meal_plan/dish_recipe_test.dart 4개(고치기 전 실패 확인)
  - [x] 화면: 요리 카드 오른쪽 [조리법 보기] 아이콘 → 레시피 상세(기존 화면). 못 받으면 안내 문구. 문구 2개 ko/en. test/meal_plan 25개 통과, analyze 0
  - [x] flutter test 197개 통과, 함수 33·파이썬 33, analyze 0. 실제 AI 2번(무료, 0원) → EXPERIMENTS #16. Supabase 함수 재배포(성공, 토큰 없으면 401)
- 확인 못 함: 실제 웹·태블릿 화면(로그인 필요)
- 알아 둘 점: 받은 조리법은 앱을 켜 둔 동안만 기억(저장은 4단계). 조리법 재료가 식단 재료보다 늘 수 있음(#16)
- 다음: 4단계 — 레시피 아래 [오늘 이걸로 만들었어요] → "내가 만든 요리"에 레시피 그대로 저장, 마이페이지 목록·검색·요리한 메뉴 수. **도원이 SQL 한 번 실행 필요**(user_app_data에 meal_plans·cooked_dishes 종류 추가)

## 2026-12-02 (밤) · 2단계 장보기·산 것 냉장고 넣기 — 완료(실제 화면 확인 전)
- 요청: "2단계 진행" + 토큰 한도 대비로 조각마다 진행 상황을 여기 적기
- 설계(이번에 정한 세부, 설계 v2 4장 2단계):
  - 장보기 계산(순수 함수) `lib/features/meal_plan/shopping.dart` `buildShoppingList(고른 요리, 냉장고 이름)`: 냉장고에 있는 것(pantryId 있거나 이름이 같음) 빼기, 기본 양념(recipe_cost.dart `isStaple`)은 따로 접기, 같은 재료(띄어쓰기·대소문자 무시)는 한 줄에 요리별 쓰는 양, 메인 재료가 먼저
  - 컨트롤러: 요리 고르기 → [장보기 목록 보기](phase shopping) → [집에 있어요]로 빼기(되돌리기 가능) → 산 것 체크 + 직접 추가 → [냉장고에 넣기]
  - 냉장고 넣기 `lib/integration/fridge_adder.dart` `addNamesToFridge(IngredientController, 이름들)`: 같은 이름이 있으면 체크만 켜고, 없으면 추가(체크된 상태). 결과 (추가 수, 체크 수)
  - 홈 연결: 식단 상태가 추천 탭을 다시 만들 때(재료가 바뀌면 home_shell이 탭을 새로 만듦) 사라지지 않게, MealPlanController를 home_shell이 갖고 탭에 넘김. 열린 화면(오늘 한 끼/이번 주 식단)도 컨트롤러에 기억
- 진행:
  - [x] 장보기 계산 `shopping.dart`, 냉장고 넣기 `fridge_adder.dart`, 컨트롤러 장보기 단계(phase shopping, toggleAtHome/toggleBought/addCustomBought/putInFridge, open·loadedOnce 기억) — test/meal_plan/shopping_test.dart 5개 통과(고치기 전 실패 확인)
  - [x] 화면(meal_plan_screen.dart `_shoppingView`: 장보기 목록·[집에 있어요]·되돌리기·기본 양념 안내·직접 추가·[냉장고에 넣기 (n)]·요리 다시 고르기, 요리 고르기 화면 아래 [장보기 목록 보기])·문구 12개 ko/en
  - [x] home_shell이 MealPlanController를 갖고 탭에 넘김(`mealPlan:`), addNamesToFridge 연결. 탭은 열린 화면(open)을 기억하고, 식단에서 냉장고에 넣었으면(fridgeVersion) [오늘 한 끼]로 돌아갈 때 재료를 다시 불러옴
  - [x] `flutter analyze lib test` 오류·경고 0 (여기까지 확인, 중간에 응답이 끊겨 이어서 진행)
  - [x] 장보기 화면 위젯 테스트 1개 추가(구현 뒤에 써서 고치기 전 실패 확인은 못 함) → test/meal_plan 21개 통과
  - [x] flutter test 193개 통과, `flutter analyze lib test` 오류·경고 0. 서버는 바꾸지 않아 재배포 없음, AI 호출 없음
- 확인 못 함: 실제 웹·태블릿 화면(로그인 필요), 실제로 식재료 탭에 들어가는지 실제 앱에서(테스트로는 확인)
- 알아 둘 점: 고른 식단·장보기 상태는 앱을 끄면 사라짐(저장은 4단계). 장보기 목록에는 금액 없음, 양은 요리별로 따로 보여 줌(더하지 않음)
- 다음: 3단계 — 식단에서 요리를 누르면 그 요리 이름 그대로 조리법(targetTitle, 서버 두 곳 + 앱, 함수 재배포 필요)

## 2026-12-02 (밤) · 1단계 식단 짜기 — 진행 중
- 설계: `docs/superpowers/specs/2026-12-02-weekly-meal-plan-design-v2.md` 4장 1단계
- [완료] 1차 설문 "평소 집에서 해 먹는 끼니"(아침·점심·저녁 칩, `HomeMeal`, `homeMeals`, `mealsPerDay` 고르지 않으면 1). 저장 JSON `homeMeals`(영문 이름), 추천 요청 `homeMeals`(한국어 이름), 마이페이지 답 보기·영어 번역 추가. test/home_meals_test.dart 3개 통과(이 조각은 고치기 전 실패 확인을 건너뜀)
- [완료] 메인 재료 목록 22개·숨김 규칙 `lib/features/meal_plan/main_ingredients.dart`(알레르기·관련 식품·숨은 재료 예: 냉동만두→돼지고기·밀, 싫어하는 재료, 채식·비건). test/meal_plan/main_ingredients_test.dart 8개(고치기 전 실패 확인)
- [완료] 서버 식단 모드: 요청 `mode: "meal_plan"` + `mains`(1~10)·`days`(1~7)·`mealsPerWeek`(1~21), 냉장고 비어도 됨, 후보 수 `dishCount` = min(days+3, 10). 안내문 MEAL_PLAN_PROMPT·스키마 weekly_meal_plan. 응답 검사: 형식 틀린 요리·고르지 않은 메인 재료·알레르기(메인 이름 포함)·나열식 이름은 그 요리만 빼고, 0개면 502. 설문 `homeMeals` 받기. logic.ts·server.py 같게(테스트가 안내문 일치 확인). 함수 테스트 31, 파이썬 31 통과(고치기 전 실패 확인). mode 없는 요청은 예전과 같음
- [완료] 앱 식단 화면: 추천 탭 위 [오늘 한 끼]/[이번 주 식단] 전환(team_recommendation_tab.dart), ① 며칠(1~7)·이번 주 집밥 ○끼·장보기 예산(참고) ② 메인 재료 칩(묶음별, 냉장고에 있으면 표시, 직접 입력) ③ 메인 재료별 요리 카드 체크 + "고른 요리 ○개 · 집밥 ○끼". API 없으면 예시 식단(데모). 새 파일 lib/features/meal_plan/(meal_plan.dart, models, service, controller, screen), 문구 26개(ko·en). 찬범 recommendation_service.dart에서 "서버로 보내기+오류 처리"를 `postJson`으로 나눔(한 끼 추천 동작은 그대로). test/meal_plan/meal_plan_test.dart 7개 통과(코드와 같이 써서 고치기 전 실패 확인은 못 함)
- [완료] 429 안내: 문구 "지금 사용하는 사람이 많아요…", 다시 시도 버튼이 20~50초(사람마다 다름) 센 뒤 눌림 — 한 끼 추천·식단 둘 다(cooldown_retry_button.dart). test/rate_limit_retry_test.dart 4개(고치기 전 실패 확인)
- [완료] 기존 테스트 1개 수정: first_login_survey_test가 끼니 칩 때문에 화면 밖 '한식'을 못 누름 → 스크롤 후 누르게
- 확인: flutter test 187개 통과(한 번은 widget_test 1개가 끝나지 않았고 다시 돌리니 통과 — 가끔 느린 테스트로 보임, 확인 필요), `flutter analyze lib test` 오류·경고 0, 함수 31·파이썬 31 통과
- 배포: Supabase 함수 다시 배포(성공), 토큰 없는 요청 401 확인. 실제 AI 3번(무료, 0원) → EXPERIMENTS #15
- 확인 못 함: 실제 웹·태블릿 화면(로그인 필요 — 도원이 로그인하면 확인 가능), 2단계 이후
- 남은 것(1단계 다듬기 후보): 메인 재료와 안 맞는 요리 거르기, 같은 종류 몰림 — #15 결론 참고

## 2026-12-02 (밤) · 지금 버전에서 가격 빼기·일주일 장보기 예산 + 설계 v2
- 요청: "빼서 일단 지금 버전을 바꾸고 그다음 1단계로" (한 끼 카드 금액 "그냥 빼버리자", 예산은 일주일 장보기 예산 참고값)
- 한 것: 추천 카드 금액 카드 삭제(recipe_cost_view.dart 휴지통), packSizes 안 보냄, 설문 예산 `budgetPerWeekKrw`·문구 "일주일 장보기 예산", 가격 문구 11개(ko·en) 삭제, 서버 logic.ts·server.py가 budgetPerWeekKrw 받기(+예전 budgetPerMealKrw도), 프롬프트 한 줄. README·DECISIONS 2개·설계 v2 작성(v1은 대체 표시만)
- 테스트: 새 test/weekly_budget_test.dart 3개(고치기 전 실패 확인), 서버 테스트 각 1개 추가. flutter test 165, 함수 27, 파이썬 28 통과, `flutter analyze lib test` 오류·경고 0
- 확인 못 함: 실제 화면(로그인 필요), 서버 재배포는 1단계와 함께
- 해석: "그냥 빼버리자"를 한 끼 카드의 금액 표시 전체를 빼는 것으로 이해함

무엇을 했고, 어디까지 확인했고, 무엇이 남았는지를 작업 단위로 적는다.
왜 그렇게 정했는지는 `DECISIONS.md`, 실험 수치는 `EXPERIMENTS.md`에 있다. 여기에는 그 번호만 적는다.
2026-12-02 이전 내용은 이전 대화 기록과 문서를 다시 훑어 요약한 것이다(세부는 DECISIONS·EXPERIMENTS 참고).

## 2026-12-02 (저녁) · 일주일 식단 설계 문서
- 요청: "식단표 설계 문서 써줘" + 진행 과정을 따로 남기기
- 한 것: 이 파일(WORKLOG.md)과 OVERVIEW.md를 새로 만듦. 추천 함수(logic.ts·handler.ts), 금액 계산(recipe_cost.dart·price_table.dart), 저장 표 SQL, 글쓰기·사진 경로 규칙, 마이페이지 숫자 칸을 읽고 설계 초안 작성 → `docs/superpowers/specs/2026-12-02-weekly-meal-plan-design.md`
- 설계에서 예전 논의와 달라진 점: 공유할 때 사진을 같은 파일로 쓰지 않고 복사해서 올림(글 삭제 시 기록 사진이 지워지는 문제를 피함). 요리하기 연결은 "추가 요청 칸에 이름 넣기" 대신 `targetTitle` 필드를 추천(승인 전)
- 코드는 바꾸지 않음
- 남은 것: 설계 문서 6장 질문 5개에 도원 답 → 승인 → 1단계(식단표 짜기)부터 구현
- 도원 답(1차): 예산 칸은 (a) 일주일 식비 예산으로 바꾸고 한 끼 카드 예산 비교 없앰. 1단계를 "이번 주 먹고 싶은 메뉴 고르기 + 몇 번 해 먹을지 + 예상 식비" 같은 2차 설문 느낌으로 하자는 제안, 양 입력 여부·요리하기 연결 뜻·저장 개수·사진 복사 질문 → 답변함, 1단계 흐름 확정 대기
- 도원 답(2차): 양 입력 안 받기 동의, 저장 개수(계정당 8·100, 4단계에서 크기 재기) 동의. 새 제안 — "몇 번" 대신 "며칠", 1차 설문에 하루 끼니·집밥 끼니 질문, 레시피 아래 "오늘 이걸로 만드나요?" → 예 → 커뮤니티 공유로 이어지기. 사진 중복 없는 방법·targetTitle 판단 요청 → 답변함, 확정 대기
- 도원 제안(3차): 40명 동시 호출은 예시 추천 대신 "사용자가 많아 잠시 기다려 달라" 안내로. 확인해 보니 지금도 429면 "요청이 잠시 몰렸어요…"(recErrRate)와 다시 시도 버튼이 나옴(recommendation_service.dart). 문구 다듬기 + 다시 시도 버튼 대기 시간(사람마다 다르게)을 제안 → 도원 "좋아"(확정, 7번 대신)
- 도원 답(4차): 후보 최대 10개 동의 + 고기·만두·파스타처럼 사야 하는 메뉴도 다양하게 나오길 원함. 확인: 가격표에 고기·만두·파스타면 등이 없어(KAMIS 축산 소매가 2022-04 이후 없음, 가공식품 없음) 금액이 빠짐 → 가격 출처를 찾아 넣을지 질문. 이름 검색으로 레시피 보기 질문 → 앱에 검색 기능 없음(확인), 같은 이름으로 다시 받으면 AI가 새로 만들어 달라질 수 있음 → 만든 요리 기록에 레시피를 그대로 저장해 같은 레시피를 보여 주는 방안 제안. "하루 집밥 끼니" 뜻 설명
- 도원 답(5차): 만든 요리에 레시피 그대로 저장·"내가 만든 요리" 안 이름 검색 동의(커뮤니티 전체 검색은 제외). 식단 후보를 소고기·돼지고기 같은 주재료 스타일로 보여 주길 원함. 끼니는 숫자 대신 아침·점심·저녁 고르기 제안. 가격을 정확히 모르니 예산을 넘으면 다른 메뉴를 추천하자는 제안 → 답변, 최종 확정 대기
- 도원 제안(6차): 이름표 예시 "[달걀] 감자라면"처럼 메뉴와 이름표가 안 맞을 수 있음 → 메뉴를 먼저 고르지 말고 메인 재료(돼지고기 등)를 먼저 골라 장을 보고, 그 재료로 어떻게 요리할지는 그다음에 정하자 → 흐름 다시 제안, 확정 대기
- 도원 요청(7차): 메인 재료 목록을 냉정하게 다시 생각해 달라. 정해진 목록에서 예산에 맞게 사용자가 고르고, 실제로 산 것을 체크하면 냉장고에 자동 추가 → 목록 기준·초안(약 22개)·산 것 체크 흐름 제안, 가격 출처는 아직 조사 전(확인 필요)
- 도원 제안(8차): 식단의 가격 부분은 빼자(장보면서 달라지고, 한도에 맞춘 추천은 어렵다) → 가격을 빼면 바뀌는 것 정리해 답변(예산 칸 변경 취소 여부 질문), 확정 대기
- 도원 제안(9차): 예산 칸을 아예 일주일로 바꾸되 "일주일 식비"보다 "장보기에 쓸 금액" 느낌으로, 대략적으로 맞출 수 있지 않을까 → AI 참고값 + 화면 안내로만 쓰는 안 제안(계산·"예산 안" 판정은 안 함), 확정 대기

## 2026-12-02 (저녁) · 첫 로그인 설문 필수로
- 요청: "필수로 바꿔"
- 한 것: 첫 로그인 설문에서 뒤로 버튼·뒤로가기 막음, 저장해야 닫힘, 안내 문구 `surveyRequiredIntro`(ko·en), 기기 표시 `onboarding.survey_prompted.*` 없앰. 경환 파일 2개에 선택 인자(`canLeave`, `mandatory`)
- 확인: test/first_login_survey_test.dart 8개(새 4·바뀐 1) 통과, 전체 163개 통과, `flutter analyze lib test` 오류·경고 0
- 확인 못 함: 실제 웹·태블릿 화면(설문이 빈 계정 `testid_0001`로 로그인 필요)
- 기록: DECISIONS "첫 로그인 설문: 건너뛰기 가능 → 필수", README 「첫 로그인 설문」

## 2026-12-02 (저녁) · 지금까지 작업 전체 다시 훑기
- 요청: 다른 세션에서 한 작업을 처음부터 하나씩 확인
- 한 것: 이전 세션 대화(11/27~12/2)와 docs 전체를 읽고 실제 코드와 대조
- 확인: 7번 보류 코드는 앱에 남지 않음(tmp/fallback-wip-2026-12-02/에만), 전체 테스트 160개 통과, GitHub 폴더는 12/2 06:43까지의 변경만 복사·미커밋(규칙대로)
- 고친 기록: DECISIONS에 빠진 결정 4개 추가(설문 없는 계정 안내 유지, AI 한도 대비 보류, 자연스러운 이름 우선, 일주일 식단 단계별 진행), 메모리의 가입 방식 "논의 중" → 확정
- 주의: 프로젝트 전체 analyze는 tmp/fallback-wip 보관 코드 때문에 오류가 나옴 → `flutter analyze lib test`로 확인

## 2026-12-02 (오후) · 추천 품질 6번 + 7번 보류 (이전 세션, 사용량 한도로 중단)
- 6번 자연스러운 요리 이름·반복 방지 완화·가진 재료 오표시 수정 → Supabase 함수 재배포, 실제 추천 4번(EXPERIMENTS #14)
- 7번 AI 실패 시 예시 추천: 만들다가 도원 요청으로 보류, 코드는 tmp/fallback-wip-2026-12-02/
- EXPERIMENTS #14는 다음 세션(12/2 저녁)에 기록

## 2026-12-02 (오후) · 데모 준비: 가입·설문·언어
- 기본 재료 5개 변경, 첫 로그인 설문, 아이디·비밀번호 가입(내부 이메일 `<아이디>@cooking.demo`), 영어 시작(웹 미리보기는 한국어 옵션)
- Supabase: Confirm email 끔, sign-ups/sign-ins 30→300(도원이 직접)
- 실제 서버 테스트 계정 testid_0001~0005(EXPERIMENTS #13), 태블릿 확인 7가지는 남음
- 데모 전제: 배포용 APK를 30~40명이 같은 와이파이에서 동시 사용(DECISIONS "운영 전제")
- 일주일 식단: 논의 끝에 단계별 진행으로 정함(DECISIONS)

## 2026-12-02 (새벽~오전) · 태블릿·동기화·배포
- 실제 태블릿 APK 설치·연동(#9), 두 기기 동시 수정 3-way 합치기(#10), 쉼표로 여러 재료 추가(#11), 반복 추천 개선(#12)
- 안드로이드 빌드 설정을 Flutter 3.50 기준으로 올림, 한글 경로 문제로 `C:\build-tmp`에서 빌드
- GitHub main에 통합본 올림(도원이 직접 push, 커밋 2641801), 배포용 APK v2 → output/

## 2026-12-01 · 추천 서버 배포·기기 간 연동
- 알레르기 관련 식품까지 거르기(#4·#5), 추천 서버를 Supabase Edge Function으로 배포(#6), 식재료·마이페이지·최근 메뉴를 계정별 서버 저장(#7·#8)

## 2026-11-30 · 추천 품질·금액
- 식재료 분류, 반복 추천 줄이기(최근 메뉴 전달), 부족한 재료 예상 금액(KAMIS 가격표), 실제 LLM 테스트(#1~#3), 테스트 보고서 오류 E1~E14 수정

## 2026-11-27 ~ 11-29 · 팀 코드 합치기
- 팀원 4명 코드를 원본 작업 폴더에서 한 앱으로 합침(GitHub 폴더와 분리), 로그인 먼저 열기, 한국어/English, 추천 탭을 식재료·설문과 연결, 커뮤니티 사진·좋아요·댓글·즐겨찾기, 테스트에서 찾은 문제 수정
