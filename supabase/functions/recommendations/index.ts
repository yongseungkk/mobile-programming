// Supabase Edge Function 'recommendations'. 규칙은 logic.ts, HTTP 처리는 handler.ts.
// 배포: tools/recommendation/deploy-function.ps1 (게이트웨이 JWT 확인은 끄고 handler가 로그인 확인).
import { createHandler } from './handler.ts';

Deno.serve(createHandler({
  fetch,
  env: Deno.env.toObject(),
  log: (message) => console.log(`recommendations: ${message}`),
}));
