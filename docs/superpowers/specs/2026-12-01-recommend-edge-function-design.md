# 추천 서버를 Supabase Edge Function으로 배포 — 설계 (2026-12-01)

## 왜
지금 AI 추천은 PC 안의 Python 서버(`tools/recommendation/server.py`, 127.0.0.1:8080)를 거쳐서 휴대폰에서는 쓸 수 없다(점검 문서 M1). 휴대폰 앱에서도 실제 AI 추천이 되게 서버를 인터넷(https)에 올린다.

## 목표 / 하지 않을 것 / 실패로 보는 것
- 목표: 휴대폰·웹 앱이 https 주소로 추천을 받는다. 로그인한 사용자만 쓸 수 있다. OpenRouter 키는 Supabase 비밀 설정에만 있고 앱·GitHub에는 없다. 지금 서버와 같은 검사(형식·알레르기 관련 식품·싫어하는 재료·최근 메뉴·packShare)를 한다.
- 하지 않을 것: 사용자별 하루 호출 횟수 제한, 결제·유료 모델, 추천 품질 개선(반복·설문 반영 문제는 그대로).
- 실패로 보는 것: 키가 앱이나 저장소에 들어감, 로그인 안 한 사람이 도원 키로 호출 가능, 지금보다 알레르기 검사가 약해짐.

## 고른 방법 (도원 선택)
| 방법 | 장점 | 단점 |
|---|---|---|
| **Supabase Edge Function (선택)** | 이미 쓰는 Supabase 프로젝트, 새 계정 없음, 로그인 토큰 확인이 쉬움, https 기본 | Python 서버 로직을 TypeScript로 다시 써야 함 |
| Render 무료 서버 | Python 서버 거의 그대로 | 새 계정·GitHub 연결, 15분 쉬면 잠들어 첫 응답이 앱 제한(65초)을 넘길 수 있음, 로그인 확인을 따로 만들어야 함 |

## 설계
1. **함수** `supabase/functions/recommendations/`
   - `logic.ts`: 요청 검사·안내문·OpenRouter 요청 만들기·응답 검사. `server.py`와 같은 규칙(알레르기 관련 식품 목록 포함). Deno 전용 기능을 쓰지 않아 Node로도 테스트 가능.
   - `index.ts`: `Deno.serve`로 받기 → 로그인 확인 → OpenRouter 호출 → 결과.
   - 주소: `https://<프로젝트>.supabase.co/functions/v1/recommendations`.
2. **로그인 확인**: 앱이 Supabase 로그인 토큰을 `Authorization: Bearer`로 보낸다. 함수가 Supabase Auth에 그 토큰이 진짜 로그인 사용자인지 물어보고, 아니면 401. (게이트웨이 자동 확인은 끄고 함수 안에서 확인 — 새 publishable key 방식에 맞추기 위함, 배포 전에 공식 문서로 확인)
3. **키·설정**: `OPENROUTER_API_KEY`는 Supabase Secrets에 넣는다. 방법(도원 선택): Claude가 `config/openrouter.local.txt`를 읽어 `supabase secrets set`으로 등록하는 스크립트를 만들고, 도원이 그 명령을 직접 실행한다(키를 다시 붙여넣지 않음, 키 값은 화면·기록에 남기지 않음). 모델(nemotron :free)·생각 끄기·답 한도 8000은 코드 기본값, 바꾸고 싶으면 같은 Secrets에 넣는다.
4. **앱 연결**
   - 추천 요청에 로그인 토큰을 붙인다(점검 문서 M3 해결): `home_shell.dart` → `TeamRecommendationTab`에 `getAccessToken` 전달.
   - `APP_MODE=api`인데 `API_BASE_URL`이 없으면 `SUPABASE_URL/functions/v1`을 쓴다. 그러면 팀원은 `supabase.local.json` + `APP_MODE=api`만으로 실행된다.
   - 주소 만들기 수정: 지금은 `/recommendations`가 기본 주소의 경로를 덮어써서 `/functions/v1`이 사라진다 → 기본 주소 경로 뒤에 붙이게 고친다(로컬 서버 `http://127.0.0.1:8080`도 그대로 동작).
5. **웹 테스트**: 함수가 CORS(OPTIONS)에 답한다. 토큰이 있어야 쓰이므로 출처는 제한하지 않는다.
6. **배포**: Supabase CLI를 `npx`로 받아 쓴다(설치 전에 알림). 로그인(`supabase login`)은 도원이 직접, 그 뒤 link·deploy는 Claude가 실행.
7. **로컬 Python 서버는 그대로 둔다**(PC 테스트용). 알레르기 목록은 앱·Python·함수 세 곳에 같아야 하므로 서버 테스트가 세 목록을 비교한다.

## 확인 방법
- 함수 로직 테스트(Node 24 `node --test`), 앱 `flutter test`, 서버 `test_server.py`.
- 배포 뒤: 토큰 없이 401, 로그인 토큰으로 실제 추천 1~2번(무료 모델, 호출 수 보고), 웹 앱에서 추천 화면 확인. 실제 휴대폰 확인은 도원이 APK로.

## 미리 필요한 것 (도원)
- Supabase 프로젝트 `xtjjkzgocegdecoxxoan` 대시보드에 함수를 올릴 권한(소유자·관리자).
- OpenRouter 키를 Supabase Secrets에 넣기, `supabase login` 브라우저 승인.

## 다음 작업 (도원 결정, 2026-12-01)
- 이 배포 다음에 기기 간 데이터 연동을 따로 설계한다: 식재료·마이페이지(설문·소개·프로필 사진)·최근 추천 메뉴를 계정별로 Supabase에 저장해 같은 계정이면 어느 기기에서든 같게. 앱 언어는 기기마다 따로 둔다.

## Claude가 정한 부분 (확인 필요)
함수 이름 `recommendations`, CORS 출처 제한 없음, 호출 횟수 제한 없음, 기본 주소를 SUPABASE_URL에서 만들기, 게이트웨이 JWT 확인 끄고 함수 안에서 확인.
