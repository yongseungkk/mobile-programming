# SolCook
> A cooking helper for people living alone: AI recommends today's meal and this week's meal plan from the ingredients in your fridge and your taste.

**[English](#solcook) | [한국어](#solcook-솔쿡)**

## About
SolCook is an Android app that helps people who are new to cooking decide **what to make with the ingredients they already have** and cook it themselves.
On first login the app asks a short taste survey. Based on the ingredients checked in the Ingredients tab and the survey, AI suggests dishes with step-by-step recipes.

## Features
- **Ingredients** - Add and check the ingredients you have. Add several at once with commas; they are grouped by category (seasonings, vegetables, meat, etc.).
- **Today's meal** - AI recommends dishes from your checked ingredients, cooking time and number of people, with ingredients and step-by-step instructions. Recently recommended dishes are not repeated.
- **This week's meal plan** - Choose how many days you will cook and the main ingredients you will buy this week (pork, tofu, pasta, etc.); AI suggests dishes for each main ingredient.
  - The chosen dishes become a **shopping list**. After shopping, check what you bought and it is **added to your ingredients automatically.**
  - Tap a dish to see its recipe right away.
- **My cooked dishes** - Tap [I cooked this today] under a recipe to save it; view or search it later in My page.
- **Community** - Share dishes you made with photos; like, comment and bookmark posts.
- **Taste survey** - Allergies, disliked ingredients, favorite foods, cooking skill, home meals and weekly grocery budget are used for recommendations. Foods related to an allergy (e.g. soy -> tofu, soy sauce) are excluded too.
- **English / 한국어** - Change the language in Settings (English by default).

## Install (Android)
Download **[`apk/solcook.apk`](apk/solcook.apk)** from this repository (about 55 MB).

## How to use
1. **Sign up** - Create an account with an ID (4-20 lowercase letters, digits or _) and a password (8+ characters).
   - Passwords cannot be recovered. If you forget it, sign up with a new ID.
2. **First survey** - On first login the taste survey appears. Answer at least one item and save to start. You can edit it later in My page.
3. **Ingredients** - Add the ingredients you have and check them. Only checked ingredients are used for recommendations.
4. **Meal ideas**
   - **[Today]** - Choose cooking time and number of people, then tap [Get ideas from my ingredients]. Tap a card to open the recipe.
   - **[This week]** - Number of days -> choose main ingredients -> [Suggest dishes] -> check dishes to cook -> [View shopping list] -> after shopping, check what you bought -> [Put in fridge]
5. **Cook, save and share** - Tap [I cooked this today] under a recipe -> saved -> tap [Share] when asked "Share it with the community?".
6. **My page** - Profile, survey, my cooked dishes, bookmarked posts and settings (language, log out).

> If many people request recommendations at the same time, the AI usage limit may show "Lots of people are using this right now". Wait a moment and tap [Try again].

## Architecture
```
SolCook app (Flutter)
  |- Login & data --> Supabase (Auth + DB + photo storage)
  |                    - Ingredients, survey, meal plans and cooked dishes are saved per account -> same data on any device
  |                    - Row Level Security: users can read and write only their own data
  `- Meal & plan ideas --> Supabase Edge Function (supabase/functions/recommendations)
                           - Only logged-in users can call it
                           - Sends the rules, your ingredients and survey to AI (OpenRouter: a paid model first,
                             switching to the free version automatically when the daily limit is reached),
                             then checks the answer again (format, allergy ingredients, chosen main ingredients, etc.)
```
- **The AI key is not in the app.** It is only in the server (Edge Function secret). The app contains only the public Supabase key.
- Code: `lib/` (app), `test/` (automated tests), `supabase/` (recommendation function and DB SQL). Each folder has a README with one line per file.
- Run it yourself: `flutter pub get` -> `flutter run` (Flutter 3.50+ recommended - the Android build settings target 3.50; Dart 3.11.5+)

## Team
| Name | Part |
|---|---|
| Yongseung | Ingredients, UI design |
| Chanbeom | AI meal recommendation |
| Kyunghwan | My page, taste survey |
| Dowon | Login, community, integration (weekly plan, cooking log, server sync), deployment |

---

# SolCook (솔쿡)
> 냉장고 속 재료와 내 취향으로 AI가 오늘 한 끼와 이번 주 식단을 추천하는 자취생 요리 도우미

## 앱 소개
요리에 익숙하지 않은 자취생이 **가지고 있는 재료로 무엇을 만들지** 정하고 직접 요리할 수 있도록 돕는 안드로이드 앱이다.
첫 로그인 때 취향 설문을 받고, 식재료 탭에서 체크한 재료와 설문을 바탕으로 AI가 메뉴와 단계별 조리법을 알려 준다.

## 주요 기능
- **식재료 관리** - 가진 재료를 추가하고 체크한다. 쉼표로 여러 개를 한 번에 넣을 수 있고, 분류(조미료, 채소, 고기 등)별로 묶어 보여 준다.
- **오늘 한 끼 추천** - 체크한 재료, 조리 시간, 인원으로 AI가 메뉴를 추천하고, 재료와 조리 순서를 단계별로 안내한다. 최근에 추천한 메뉴는 반복하지 않는다.
- **이번 주 식단** - 며칠 해 먹을지 정하고 이번 주에 살 메인 재료(돼지고기, 두부, 파스타면 등)를 고르면, AI가 재료별로 요리를 제안한다.
  - 고른 요리로 **장보기 목록**을 만들고, 장 보고 와서 산 것을 체크하면 **식재료에 자동으로 넣는다.**
  - 각 요리를 누르면 그 요리의 조리법을 바로 볼 수 있다.
- **내가 만든 요리** - 레시피 아래 [오늘 이걸로 만들었어요]를 누르면 레시피가 그대로 기록되고, 마이페이지에서 다시 보거나 검색할 수 있다.
- **커뮤니티** - 만든 요리를 사진과 함께 공유하고, 좋아요, 댓글, 즐겨찾기를 할 수 있다.
- **취향 설문** - 알레르기, 싫어하는 재료, 선호 음식, 요리 실력, 집밥 끼니, 일주일 장보기 예산 등을 추천에 반영한다. 알레르기 재료는 관련 식품(예: 대두 -> 두부, 간장)까지 빼고 추천한다.
- **한국어 / English** - 설정에서 언어를 바꿀 수 있다(기본 영어).

## 설치 (안드로이드)
이 저장소의 **[`apk/solcook.apk`](apk/solcook.apk)** 를 받는다. (약 55MB)

## 사용 방법
1. **회원가입** - 아이디(영어 소문자, 숫자, _ 4~20자)와 비밀번호(8자 이상)로 가입한다.
   - 비밀번호는 찾을 수 없으니 꼭 기억해야 한다. 잊으면 새 아이디로 가입하면 된다.
2. **첫 설문** - 처음 로그인하면 취향 설문이 나온다. 한 가지 이상 답하고 저장해야 시작할 수 있다. 나중에 마이페이지에서 고칠 수 있다.
3. **식재료** - 가지고 있는 재료를 추가하고 체크한다. 체크한 재료만 추천에 쓰인다.
4. **메뉴 추천**
   - **[오늘 한 끼]** - 조리 시간, 인원을 고르고 [내 재료로 추천받기]를 누른다. 카드를 누르면 레시피가 열린다.
   - **[이번 주 식단]** - 며칠 해 먹을지 -> 메인 재료 고르기 -> [요리 추천받기] -> 만들 요리 체크 -> [장보기 목록 보기] -> 장 본 뒤 산 것 체크 -> [냉장고에 넣기]
5. **요리하고 기록, 공유** - 레시피 아래 [오늘 이걸로 만들었어요] -> 기록 -> [커뮤니티에 공유]로 글을 올린다.
6. **마이페이지** - 프로필, 설문 수정, 내가 만든 요리, 즐겨찾기한 글, 설정(언어, 로그아웃)이 있다.

> 많은 사람이 동시에 추천을 누르면 AI 사용 한도 때문에 "지금 사용하는 사람이 많아요"가 뜰 수 있다. 잠시 뒤 [다시 시도]를 누르면 된다.

## 앱 구조
```
SolCook 앱 (Flutter)
  |- 로그인, 데이터 저장 --> Supabase (Auth + DB + 사진 저장소)
  |                          - 계정마다 식재료, 설문, 식단, 만든 요리를 저장 -> 다른 기기에서도 같은 데이터
  |                          - 규칙(RLS)으로 본인 데이터만 읽고 쓸 수 있음
  `- 메뉴, 식단 추천 --> Supabase Edge Function (supabase/functions/recommendations)
                          - 로그인한 사용자만 요청 가능
                          - 규칙과 내 재료, 설문을 AI(OpenRouter: 유료 모델을 먼저 쓰고,
                            하루 한도에 닿으면 무료 모델로 자동 전환)에 보내고, 받은 답을 다시 검사
                            (형식, 알레르기 재료, 고른 메인 재료와 맞는지 등)
```
- **AI 키는 앱에 들어 있지 않다.** 서버(Edge Function의 비밀 설정)에만 있고, 앱에는 공개용 Supabase 키만 들어 있다.
- 코드: `lib/` (앱), `test/` (자동 테스트), `supabase/` (추천 함수, DB 설정 SQL). 폴더마다 파일별 한 줄 설명(README)이 있다.
- 직접 실행: `flutter pub get` -> `flutter run` (Flutter 3.50 이상 권장 - 안드로이드 빌드 설정이 3.50 기준, Dart 3.11.5 이상)

## 팀
| 이름 | 맡은 부분 |
|---|---|
| 용승 | 식재료 관리, 화면 디자인 |
| 찬범 | AI 메뉴 추천 |
| 경환 | 마이페이지, 취향 설문 |
| 도원 | 로그인, 커뮤니티, 기능 통합(일주일 식단, 기록, 서버 연동), 배포 |
