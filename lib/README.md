# lib/ - App code (Flutter)

- `main.dart` - App entry point. Loads the saved language and starts the app
- `app.dart` - MaterialApp setup (theme, translations)
- `recommendation_demo_page.dart` - Stand-alone demo of the recommendation feature (for presentations)

## core/ - Shared
- `app_config.dart` - Supabase URL and public key
- `app_theme.dart` - Colors, text and card design; width rule for one/two-column layouts
- `failures.dart` - Error types and user messages
- `text_limits.dart` - Character counting (same way as the server)
- `validators.dart` - ID, password and nickname checks

## demo/
- `context_editor_screen.dart` - Ingredient/survey editor for the demo

## features/auth/ - Login & sign-up
- `auth_gate.dart` - Sends users to login or home; first-login survey
- `auth_page.dart` - Login and sign-up screen
- `auth_repository.dart` - Login interface
- `login_id.dart` - ID format handling
- `supabase_auth_repository.dart` - Login, sign-up and token refresh with Supabase

## features/home/
- `home_shell.dart` - Home after login. Side menu on wide screens, bottom tabs on narrow screens

## features/ingredients/ - Ingredients (fridge)
- `ingredient.dart` - Ingredient data and default seasonings
- `ingredient_category.dart` - Categories (seasonings, vegetables, meat, etc.)
- `ingredient_controller.dart` - Add, check, rename and delete
- `ingredient_page.dart` - Ingredients screen
- `ingredient_repository.dart` - Saves ingredients on the device

## features/recommendation/ - AI meal recommendation
- `recommendation.dart` - Feature exports
- `recommendation_controller.dart` - Request, result and retry state
- `data/allergen_terms.dart` - Common foods that contain each allergen
- `data/context_repository.dart` - Reads ingredients and survey as recommendation input
- `data/demo_recommendation_service.dart` - Sample recommendations for presentations (never used as a fallback)
- `data/price_table.dart` - Ingredient price table
- `data/recommendation_endpoint.dart` - Builds the server URL
- `data/recommendation_history.dart` - Recent dishes (to avoid repeats)
- `data/recommendation_service.dart` - Calls the recommendation server (Supabase function)
- `models/cooking_context.dart` - Request data (ingredients, survey)
- `models/recipe.dart` - Recipe data
- `models/recipe_cost.dart` - Ingredient cost and leftovers
- `ui/cooldown_retry_button.dart` - Wait-and-retry button for rate limits (429)
- `ui/recipe_detail_screen.dart` - Recipe detail (ingredients, steps)
- `ui/recommendation_screen.dart` - Today's meal screen

## features/meal_plan/ - Weekly meal plan
- `meal_plan.dart` - Feature exports
- `main_ingredients.dart` - Main ingredients to choose from
- `meal_plan_controller.dart` - Days -> main ingredients -> choose dishes
- `meal_plan_models.dart` - Dish candidates and request data
- `meal_plan_screen.dart` - This week screen
- `meal_plan_service.dart` - Plan request (same server function)
- `saved_meal_plan.dart` - Saves the chosen plan and shopping state
- `shopping.dart` - Shopping list

## features/cooked/ - Cooking log
- `cooked.dart` - Feature exports
- `cooked_dish.dart` - Cooked dish data
- `cooked_dish_controller.dart` - Load, add and search
- `cooked_dish_repository.dart` - Saves the log (device + server sync)
- `cooked_dishes_page.dart` - My cooked dishes screen
- `cooked_share.dart` - Shares a cooked dish to the community

## features/community/ - Community
- `community_page.dart` - Post list (table when wide, list when narrow)
- `post.dart` - Post data
- `post_detail_page.dart` - Post detail, comments, likes, bookmarks
- `post_editor_page.dart` - Write and edit posts
- `post_photo.dart` - Pick a post photo
- `post_repository.dart` - Post interface
- `saved_posts_page.dart` - Bookmarked posts
- `supabase_post_repository.dart` - Posts, comments, likes and photos with Supabase

## features/my_page/ - My page
- `my_page.dart` - Feature exports
- `my_page_screen.dart` - My page (account, preferences, counts)
- `my_page_controller.dart` - My page state
- `my_page_data.dart` - Profile and survey data
- `my_page_repository.dart` - Device storage
- `my_page_file_storage.dart` / `my_page_file_storage_stub.dart` - Profile photo file storage (stub for web)
- `my_page_widgets.dart` - Shared My page widgets
- `food_survey_screen.dart` - Taste and allergy survey
- `profile_edit_screen.dart` - Edit profile
- `profile_photo.dart` - Pick a profile photo

## features/settings/
- `settings_page.dart` - Settings (language, etc.)

## features/sync/ - Sync across devices
- `json_merge.dart` - Merges data edited on two devices
- `synced_repositories.dart` - Combines device and server storage
- `synced_value.dart` - Rule for matching the device copy and the server
- `user_data_remote.dart` - Per-account server storage interface
- `supabase_user_data_remote.dart` - Saves to the Supabase table (user_app_data)

## integration/ - Connecting team features
- `team_context_mapper.dart` - Ingredients + survey -> recommendation input
- `team_recommendation_tab.dart` - Meal ideas tab (Today / This week)
- `fridge_adder.dart` - Adds bought items to the Ingredients tab

## l10n/ - English & Korean
- `app_en.arb` / `app_ko.arb` - UI text (English, Korean)
- `app_localizations*.dart` - Code generated from the text above
- `l10n.dart` - Supported languages and default (English)

---

# lib/ - 앱 코드 (Flutter)

- `main.dart` - 앱 시작점. 저장된 언어를 불러오고 앱을 띄운다
- `app.dart` - MaterialApp 설정(테마, 번역)
- `recommendation_demo_page.dart` - 추천 기능만 따로 보는 데모 화면(발표용)

## core/ - 공통
- `app_config.dart` - Supabase 주소, 공개 키 설정
- `app_theme.dart` - 색, 글자, 카드 디자인, 화면 폭에 따른 1단/2단 기준
- `failures.dart` - 오류 종류와 사용자 안내 문구
- `text_limits.dart` - 글자 수 세기(서버와 같은 방식)
- `validators.dart` - 아이디, 비밀번호, 닉네임 입력 검사

## demo/
- `context_editor_screen.dart` - 데모용 재료, 설문 입력 화면

## features/auth/ - 로그인, 가입
- `auth_gate.dart` - 로그인 여부에 따라 로그인 화면/홈으로 보냄, 첫 로그인 설문
- `auth_page.dart` - 로그인, 회원가입 화면
- `auth_repository.dart` - 로그인 기능의 약속(인터페이스)
- `login_id.dart` - 아이디 형식 처리
- `supabase_auth_repository.dart` - Supabase로 로그인, 가입, 토큰 갱신

## features/home/
- `home_shell.dart` - 로그인 뒤 홈. 넓으면 왼쪽 메뉴, 좁으면 아래 탭

## features/ingredients/ - 식재료(냉장고)
- `ingredient.dart` - 식재료 데이터와 기본 양념 목록
- `ingredient_category.dart` - 식재료 분류(양념, 채소, 고기 등)
- `ingredient_controller.dart` - 추가, 체크, 이름 바꾸기, 삭제 처리
- `ingredient_page.dart` - 식재료 화면
- `ingredient_repository.dart` - 식재료 저장(기기)

## features/recommendation/ - AI 메뉴 추천
- `recommendation.dart` - 추천 기능 묶음(가져다 쓰는 입구)
- `recommendation_controller.dart` - 추천 요청, 결과, 다시 시도 상태
- `data/allergen_terms.dart` - 알레르기 성분이 든 흔한 식품 목록
- `data/context_repository.dart` - 재료, 설문을 추천 입력으로 읽어 오기
- `data/demo_recommendation_service.dart` - 발표용 예시 추천(실제 추천 실패 때 쓰지 않음)
- `data/price_table.dart` - 재료 가격표
- `data/recommendation_endpoint.dart` - 추천 서버 주소 만들기
- `data/recommendation_history.dart` - 최근 추천 메뉴 기록(반복 방지)
- `data/recommendation_service.dart` - 추천 서버(Supabase 함수) 호출
- `models/cooking_context.dart` - 추천 요청 데이터(재료, 설문)
- `models/recipe.dart` - 레시피 데이터
- `models/recipe_cost.dart` - 재료비, 남는 재료 계산
- `ui/cooldown_retry_button.dart` - 호출 한도(429) 때 기다렸다 다시 시도 버튼
- `ui/recipe_detail_screen.dart` - 레시피 상세(재료, 조리 순서)
- `ui/recommendation_screen.dart` - 오늘의 메뉴 추천 화면

## features/meal_plan/ - 일주일 식단
- `meal_plan.dart` - 식단 기능 묶음
- `main_ingredients.dart` - 고를 수 있는 메인 재료 목록
- `meal_plan_controller.dart` - 며칠, 메인 재료, 요리 고르기 흐름
- `meal_plan_models.dart` - 식단 요리 후보와 요청 데이터
- `meal_plan_screen.dart` - 이번 주 식단 화면
- `meal_plan_service.dart` - 식단 요청(추천과 같은 서버 함수)
- `saved_meal_plan.dart` - 고른 식단, 장보기 상태 저장
- `shopping.dart` - 장보기 목록

## features/cooked/ - 만든 요리 기록
- `cooked.dart` - 기능 묶음
- `cooked_dish.dart` - 만든 요리 데이터
- `cooked_dish_controller.dart` - 기록 불러오기, 추가, 검색
- `cooked_dish_repository.dart` - 기록 저장(기기 + 서버 연동)
- `cooked_dishes_page.dart` - 내가 만든 요리 목록 화면
- `cooked_share.dart` - 만든 요리를 커뮤니티에 공유

## features/community/ - 커뮤니티
- `community_page.dart` - 글 목록(넓으면 표, 좁으면 목록)
- `post.dart` - 게시글 데이터
- `post_detail_page.dart` - 글 상세, 댓글, 좋아요, 저장
- `post_editor_page.dart` - 글쓰기, 수정
- `post_photo.dart` - 글 사진 고르기
- `post_repository.dart` - 게시글 기능의 약속(인터페이스)
- `saved_posts_page.dart` - 저장한(즐겨찾기) 글 목록
- `supabase_post_repository.dart` - Supabase로 글, 댓글, 좋아요, 사진 저장

## features/my_page/ - 마이페이지
- `my_page.dart` - 기능 묶음
- `my_page_screen.dart` - 마이페이지(계정, 취향, 기록 수)
- `my_page_controller.dart` - 마이페이지 상태
- `my_page_data.dart` - 프로필, 설문 데이터
- `my_page_repository.dart` - 기기 저장
- `my_page_file_storage.dart` / `my_page_file_storage_stub.dart` - 프로필 사진 파일 저장(웹은 대체 코드)
- `my_page_widgets.dart` - 마이페이지 공통 위젯
- `food_survey_screen.dart` - 음식 취향, 알레르기 설문
- `profile_edit_screen.dart` - 프로필 수정
- `profile_photo.dart` - 프로필 사진 고르기

## features/settings/
- `settings_page.dart` - 설정(언어 등)

## features/sync/ - 기기 간 연동
- `json_merge.dart` - 두 기기에서 고친 데이터 합치기
- `synced_repositories.dart` - 기기 저장 + 서버 저장 묶기
- `synced_value.dart` - 기기 사본과 서버를 맞추는 규칙
- `user_data_remote.dart` - 계정별 서버 저장의 약속(인터페이스)
- `supabase_user_data_remote.dart` - Supabase 표(user_app_data)에 저장

## integration/ - 팀원 기능 연결
- `team_context_mapper.dart` - 식재료 + 설문 -> 추천 입력으로 변환
- `team_recommendation_tab.dart` - 추천 탭(오늘 / 이번 주)
- `fridge_adder.dart` - 장 본 재료를 식재료 탭에 넣기

## l10n/ - 한국어, 영어
- `app_ko.arb` / `app_en.arb` - 화면 문구 원본(한국어, 영어)
- `app_localizations*.dart` - 위 문구로 자동 생성된 코드
- `l10n.dart` - 지원 언어와 기본 언어(영어)
