# supabase/ - Server (Supabase)

- `schema.sql` - Community tables (posts, comments, likes, bookmarks), photo storage and security rules (RLS)
- `user-app-data-2026-12-01.sql` - Per-account app data table (user_app_data) and security rules
- `user-app-data-kinds-2026-12-03.sql` - Adds data kinds to that table (meal plans, cooked dishes)
- `functions/recommendations/` - AI recommendation server function (Edge Function)
  - `index.ts` - Entry point
  - `handler.ts` - Login check -> request check -> OpenRouter call (paid model first, free model when the limit is hit) -> answer check
  - `logic.ts` - AI instructions (prompts), request validation, answer cleanup rules
  - `handler.test.ts`, `logic.test.ts` - Function tests (`node --test`)

---

# supabase/ - 서버 (Supabase)

- `schema.sql` - 커뮤니티 표(글, 댓글, 좋아요, 저장), 사진 저장소와 보안 규칙(RLS)
- `user-app-data-2026-12-01.sql` - 계정별 앱 데이터 표(user_app_data)와 보안 규칙
- `user-app-data-kinds-2026-12-03.sql` - 위 표에 저장 종류 추가(식단, 만든 요리)
- `functions/recommendations/` - AI 추천 서버 함수(Edge Function)
  - `index.ts` - 함수 시작점
  - `handler.ts` - 로그인 확인 -> 요청 검사 -> OpenRouter 호출(유료 한도 시 무료 모델로 전환) -> 답 검사
  - `logic.ts` - AI 안내문(프롬프트), 요청 검사, 답 정리 규칙
  - `handler.test.ts`, `logic.test.ts` - 함수 테스트(`node --test`)
