# test/ - Automated tests (`flutter test`)

- `support/` - Fake servers, storage and helpers for tests (fakes, http_fixtures, settle, etc.)
- `fixtures.dart` - Shared test data
- `ingredients/` - Adding, categories, comma input, device storage
- `meal_plan/` - Weekly plan, main ingredients, shopping, saving, recipes of chosen dishes
- `cooked/` - Cooking log, screens, sharing, broken saved data
- `auth_*`, `login_id_test.dart`, `first_login_survey_test.dart` - Login, sign-up, first survey
- `community_*`, `post_repository_test.dart`, `create_retry_test.dart` - Posts, comments, likes, photos, no duplicate posts
- `recommendation_*`, `recipe_cost_test.dart`, `allergen_terms_test.dart`, `rate_limit_retry_test.dart` - AI request, server URL, variety, cost, allergies, rate-limit retry
- `sync_*`, `json_merge_test.dart` - Sync across devices
- `screen_test.dart`, `home_shell_test.dart`, `design_layout_test.dart`, `english_layout_test.dart` - Layout, design, no overflow on each screen size (incl. the real demo tablet)
- `settings_language_test.dart`, `locale_default_test.dart` - Language settings (English by default)
- `validators_test.dart`, `home_meals_test.dart`, `weekly_budget_test.dart`, `error_fixes_test.dart`, `review_regressions_test.dart`, `widget_test.dart` - Input checks, survey items, regression checks

---

# test/ - 자동 테스트 (`flutter test`)

- `support/` - 테스트용 가짜 서버, 저장소, 도우미(fakes, http_fixtures, settle 등)
- `fixtures.dart` - 테스트 공통 데이터
- `ingredients/` - 식재료 추가, 분류, 쉼표 입력, 기기 저장
- `meal_plan/` - 일주일 식단, 메인 재료, 장보기, 저장, 고른 요리 레시피
- `cooked/` - 만든 요리 기록, 화면, 공유, 깨진 저장 데이터 처리
- `auth_*`, `login_id_test.dart`, `first_login_survey_test.dart` - 로그인, 가입, 첫 설문
- `community_*`, `post_repository_test.dart`, `create_retry_test.dart` - 커뮤니티 글, 댓글, 좋아요, 사진, 중복 등록 방지
- `recommendation_*`, `recipe_cost_test.dart`, `allergen_terms_test.dart`, `rate_limit_retry_test.dart` - AI 추천 요청, 서버 주소, 다양성, 재료비, 알레르기, 호출 한도 재시도
- `sync_*`, `json_merge_test.dart` - 기기 간 연동
- `screen_test.dart`, `home_shell_test.dart`, `design_layout_test.dart`, `english_layout_test.dart` - 화면 배치, 디자인, 화면 크기별 넘침(실제 태블릿 크기 포함)
- `settings_language_test.dart`, `locale_default_test.dart` - 언어 설정(기본 영어)
- `validators_test.dart`, `home_meals_test.dart`, `weekly_budget_test.dart`, `error_fixes_test.dart`, `review_regressions_test.dart`, `widget_test.dart` - 입력 검사, 설문 항목, 오류 수정 회귀 확인
