# 저장 위치 정리 · 모바일 점검 (2026-11-30)

코드를 읽어서 확인한 내용이다. 실제 휴대폰(Android/iOS)에서 실행해 보지는 않았다.

## 1. 서버(Supabase)에 저장하는 것 — 다른 기기에서도 보임

| 무엇 | 어디 | 코드 |
|---|---|---|
| 계정(이메일·비밀번호), 계정 이름(display_name) | Supabase Auth | `lib/features/auth/supabase_auth_repository.dart` |
| 커뮤니티 글 | `community_posts` 테이블 | `lib/features/community/supabase_post_repository.dart` |
| 댓글 | `community_comments` | 〃 |
| 좋아요 | `community_likes` | 〃 |
| 즐겨찾기 | `community_bookmarks` | 〃 |
| 글 사진 | 저장소 `community-images` (비공개, `<계정ID>/` 폴더) | 〃 |

## 2. 휴대폰 안에만 저장하는 것 — 앱을 지우거나 폰을 바꾸면 사라짐

| 무엇 | 저장 방식 · 키 | 계정별? |
|---|---|---|
| 식재료 목록(분류 포함) | SharedPreferences `ingredients.v1.<계정ID>` | 예 |
| 마이페이지(프로필 사진·소개·음식 설문) | 앱 데이터 폴더 파일 `my_page_jachwi_hanki.my_page.<계정ID>.json` (웹은 SharedPreferences) | 예 |
| 최근 추천 메뉴 15개 | SharedPreferences `jachwi_hanki.recent_recipes.<계정ID>` | 예 |
| 앱 언어 | SharedPreferences `app.locale.v1` | 아니오(기기 공통) |
| 로그인 상태(세션) | supabase_flutter가 기기에 보관 | — |
| 가격표 | 앱 코드 안(`price_table.dart`) | — |

- 추천 요청 때는 휴대폰의 식재료·설문을 추천 서버로 **보내기만** 하고, 추천 서버는 저장하지 않는다(`tools/recommendation/server.py`는 내용을 기록하지 않음).
- 프로필 사진은 휴대폰에만 있어서 커뮤니티의 다른 사람에게는 보이지 않는다.

> 2026-12-01 바뀜: 위 2번의 식재료·마이페이지(사진 포함)·최근 추천 메뉴는 이제 Supabase `user_app_data`(사진은 `community-images/<계정ID>/profile.png`)에도 저장된다. 기기 저장은 사본. 앱 언어만 기기별.

## 3. 모바일 앱으로 낼 때 유의할 점

| # | 내용 | 영향 | 상태 |
|---|---|---|---|
| M1 | 추천 서버 기본 주소가 `http://10.0.2.2:8080`(Android 에뮬레이터 전용 주소)이고, `server.py`는 내 컴퓨터(127.0.0.1)에서만 받는다 | 실제 휴대폰에서는 추천 서버에 닿지 않는다. 배포된 https 서버 주소를 `API_BASE_URL`로 넣어야 한다 | **해결 (2026-12-01)**: 추천 서버를 Supabase 함수로 배포(https). `APP_MODE=api`면 기본 주소가 그 함수 |
| M2 | Android 9 이상은 기본으로 `http://` 연결을 막는다 | 에뮬레이터에서 http 추천 서버를 쓰면 연결 오류가 날 수 있다(실제 실행으로 확인 필요). https 서버를 쓰면 해당 없음 | **해당 없음 (2026-12-01)**: 배포 함수가 https |
| M3 | 추천 요청에 로그인 토큰을 붙이지 않는다(`home_shell.dart`에서 `getAccessToken` 미전달) | 배포 서버가 "로그인한 사람만" 받으려면 토큰이 필요하다. 지금 로컬 서버는 확인하지 않음 | **해결 (2026-12-01)**: 로그인 토큰을 보내고, 배포 함수가 확인(없거나 가짜면 401) |
| M4 | iOS `Info.plist`에 사진 접근 설명(`NSPhotoLibraryUsageDescription`)이 없다 | image_picker 안내는 이 항목을 넣으라고 한다. App Store 제출·사진 선택 시 문제가 될 수 있다 | 고침(2026-11-30): 한국어 설명 문구 추가. 카메라는 안 써서 사진 보관함 항목만 넣음. 영어 번역(InfoPlist.strings)은 없음 |
| M5 | Android `applicationId`가 `com.example.cooking` | Play 스토어는 `com.example` 아이디를 받지 않는다. 앱 이름도 `cooking` | 미해결 (팀이 이름 정해야 함) |
| M6 | `AndroidManifest.xml`에 인터넷 권한 줄이 두 번 있다 | 동작에는 문제없음, 정리만 하면 됨 | 고침(2026-11-30): 한 줄 삭제 |
| M7 | 가입 확인 메일 링크가 `io.mope.cooking://auth-callback/`로 앱을 연다 | Supabase 대시보드의 Redirect URLs에 이 주소가 들어 있어야 한다 | 대시보드 확인 필요 |
| M8 | 식재료·설문·프로필이 휴대폰에만 있다 | 폰을 바꾸거나 앱을 지우면 사라진다. 다른 폰에서 같은 계정으로 로그인해도 안 보인다 | **해결 (2026-12-01)**: 계정별로 Supabase `user_app_data`에 저장하고 기기에는 사본(앱 언어만 기기별) |
| M9 | 웹 테스트용 8090 포트 고정은 웹에만 해당 | 모바일과 무관 | — |

## 4. 이번 점검 결과

- `flutter test` 105개 통과, `flutter analyze` 오류·경고 0개(info 53개: material import 사용 중단 안내 등).
- 서버 테스트(`py -3 -m unittest test_server`) 13개 통과.
- 실제 AI 호출, 실제 휴대폰 실행은 하지 않았다.
