// 추천 함수의 HTTP 처리: CORS → 로그인 확인 → 요청 검사 → OpenRouter 호출 → 응답 검사.
// fetch·환경변수를 밖에서 받아 Node로도 테스트한다. 로그에는 상태·코드만 남긴다(키·토큰·설문·레시피 X).
import { ApiError, buildPayload, mergePlanDishes, modelConfig, parseAnswer, planIsShort, validateRequest } from './logic.ts';

/** 첫 답이 이 시간 안에 왔을 때만 식단을 한 번 더 묻는다(앱 기다림 65초 안에 끝나게). */
const PLAN_RETRY_WITHIN_MS = 25_000;

export const UPSTREAM = 'https://openrouter.ai/api/v1/chat/completions';
const MAX_BODY_BYTES = 128 * 1024;
const MAX_AI_BYTES = 512 * 1024;
const AI_TIMEOUT_MS = 55_000;

/** 식단을 한 번 더 물을 때 쓸 시간: 첫 답 시간까지 합쳐 55초(앱은 65초 기다림) 안에서 남은 만큼 (2026-12-03 검토). */
export function planRetryTimeoutMs(elapsedMs: number): number {
  return Math.max(0, AI_TIMEOUT_MS - elapsedMs);
}

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, apikey, content-type, x-client-info',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

export type Deps = {
  fetch: typeof fetch;
  env: Record<string, string | undefined>;
  log?: (message: string) => void;
};

function reply(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS, 'Content-Type': 'application/json; charset=utf-8' },
  });
}

/** 새 publishable 키(JSON의 default)를 먼저, 없으면 예전 anon 키. */
function publishableKey(env: Record<string, string | undefined>): string {
  try {
    const keys = JSON.parse(env.SUPABASE_PUBLISHABLE_KEYS ?? '');
    if (keys && typeof keys.default === 'string' && keys.default) return keys.default;
  } catch {
    // 아래 예전 키로 넘어간다.
  }
  return env.SUPABASE_ANON_KEY ?? '';
}

async function checkUser(deps: Deps, token: string): Promise<void> {
  const base = (deps.env.SUPABASE_URL ?? '').replace(/\/+$/, '');
  const apikey = publishableKey(deps.env);
  if (!base || !apikey) throw new ApiError(503, 'server_not_configured');
  let res: Response;
  try {
    res = await deps.fetch(`${base}/auth/v1/user`, { headers: { Authorization: `Bearer ${token}`, apikey } });
  } catch {
    deps.log?.('auth unreachable');
    throw new ApiError(502, 'auth_unavailable');
  }
  if (res.status === 401 || res.status === 403) throw new ApiError(401, 'unauthorized');
  if (!res.ok) {
    deps.log?.(`auth HTTP ${res.status}`);
    throw new ApiError(502, 'auth_unavailable');
  }
}

async function readJson(req: Request): Promise<unknown> {
  const type = (req.headers.get('content-type') ?? '').split(';')[0].trim().toLowerCase();
  if (type !== 'application/json') throw new ApiError(400, 'expected_json');
  const bytes = new Uint8Array(await req.arrayBuffer());
  if (bytes.length === 0 || bytes.length > MAX_BODY_BYTES) throw new ApiError(413, 'invalid_body_size');
  try {
    return JSON.parse(new TextDecoder('utf-8', { fatal: true }).decode(bytes));
  } catch {
    throw new ApiError(400, 'invalid_json');
  }
}

async function askAi(
  deps: Deps,
  payload: Record<string, unknown>,
  key: string,
  timeoutMs = AI_TIMEOUT_MS,
): Promise<unknown> {
  let res: Response;
  try {
    res = await deps.fetch(UPSTREAM, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${key}` },
      body: JSON.stringify(payload),
      signal: AbortSignal.timeout(timeoutMs),
    });
  } catch (error) {
    if (error instanceof Error && (error.name === 'TimeoutError' || error.name === 'AbortError')) {
      deps.log?.('OpenRouter timeout');
      throw new ApiError(504, 'ai_timeout');
    }
    deps.log?.('OpenRouter unreachable');
    throw new ApiError(502, 'ai_unreachable');
  }
  const raw = new Uint8Array(await res.arrayBuffer());
  if (!res.ok) {
    let message = '';
    try {
      message = String(JSON.parse(new TextDecoder().decode(raw.slice(0, 4096)))?.error?.message ?? '').slice(0, 200);
    } catch {
      // 메시지가 없으면 상태만 남긴다.
    }
    deps.log?.(`OpenRouter HTTP ${res.status}: ${message}`);
    throw new ApiError([400, 401, 402, 403, 429].includes(res.status) ? res.status : 502, 'ai_provider_error');
  }
  if (raw.length > MAX_AI_BYTES) throw new ApiError(502, 'ai_response_too_large');
  try {
    return JSON.parse(new TextDecoder().decode(raw));
  } catch {
    deps.log?.('AI answer unreadable (envelope)');
    throw new ApiError(502, 'invalid_ai_response');
  }
}

// 유료 모델이 한도(402 크레딧·키 한도, 403 키 한도, 429 너무 많음)에 걸리면 같은 요청을
// 무료 모델로 한 번 더 보낸다 (2026-12-08). 다른 오류는 그대로 알린다.
const FALLBACK_STATUSES = [402, 403, 429];

async function askWithFallback(
  deps: Deps,
  payload: Record<string, unknown>,
  fallbackModel: string | null,
  key: string,
  timeoutMs = AI_TIMEOUT_MS,
): Promise<unknown> {
  const started = Date.now();
  try {
    return await askAi(deps, payload, key, timeoutMs);
  } catch (error) {
    if (!fallbackModel || !(error instanceof ApiError) || !FALLBACK_STATUSES.includes(error.status)) throw error;
    deps.log?.(`paid model limit (${error.status}); fallback to ${fallbackModel}`);
    const left = Math.max(1000, timeoutMs - (Date.now() - started));
    return await askAi(deps, { ...payload, model: fallbackModel }, key, left);
  }
}

export function createHandler(deps: Deps): (req: Request) => Promise<Response> {
  return async (req) => {
    if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });
    if (req.method !== 'POST') return reply(405, { error: 'method_not_allowed' });
    try {
      const auth = req.headers.get('authorization') ?? '';
      const token = /^Bearer\s+(\S+)$/i.exec(auth)?.[1];
      if (!token) throw new ApiError(401, 'unauthorized');
      await checkUser(deps, token);
      const key = (deps.env.OPENROUTER_API_KEY ?? '').trim();
      if (!key) throw new ApiError(503, 'server_not_configured');
      const request = validateRequest(await readJson(req));
      const log = (m: string) => deps.log?.(m);
      const cfg = modelConfig(deps.env);
      const payload = buildPayload(request, cfg);
      const started = Date.now();
      const result: any = parseAnswer(await askWithFallback(deps, payload, cfg.fallbackModel, key), request, log);
      // 식단 요리가 모자라면(AI가 1개만 주는 경우, #18) 한 번 더 묻고 합친다. 실패하면 첫 답 그대로.
      if (planIsShort(result, request) && Date.now() - started < PLAN_RETRY_WITHIN_MS) {
        try {
          const left = planRetryTimeoutMs(Date.now() - started);
          const more: any = parseAnswer(await askWithFallback(deps, payload, cfg.fallbackModel, key, left), request, log);
          result.dishes = mergePlanDishes(result.dishes, more.dishes, request.dishCount ?? result.dishes.length);
        } catch {
          log('meal plan retry failed; keeping the first answer');
        }
      }
      return reply(200, result);
    } catch (error) {
      if (error instanceof ApiError) return reply(error.status, { error: error.code });
      deps.log?.(`internal error (${error instanceof Error ? error.name : 'unknown'})`);
      return reply(500, { error: 'internal_error' });
    }
  };
}
