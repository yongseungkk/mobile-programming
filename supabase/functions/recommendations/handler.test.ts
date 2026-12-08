// 실행: node --test "supabase/functions/recommendations/*.test.ts"
import test from 'node:test';
import assert from 'node:assert/strict';
import { createHandler, planRetryTimeoutMs } from './handler.ts';

const URL_ = 'https://proj.supabase.co/functions/v1/recommendations';
const ENV = {
  SUPABASE_URL: 'https://proj.supabase.co',
  SUPABASE_PUBLISHABLE_KEYS: JSON.stringify({ default: 'sb_publishable_test' }),
  OPENROUTER_API_KEY: 'sk-or-v1-secret',
};

function body(): any {
  return {
    today: '2026-11-26', maxMinutes: 20, servings: 1, note: '',
    ingredients: [{ id: 'egg', name: '달걀', quantity: '4개' }],
    survey: {
      allergies: [], dislikes: [], preferredCuisines: ['한식'],
      diet: '제한 없음', spiceLevel: '순한 맛', skillLevel: '초보', maxMinutes: 20, servings: 1,
    },
  };
}

const RECIPE = {
  id: 'egg', title: '달걀요리', summary: '간단', reason: '달걀', minutes: 10, servings: 1, difficulty: '쉬움',
  ingredients: [{ name: '달걀', quantity: '2개', pantryId: 'egg', packShare: null }],
  steps: ['익혀요.'], tips: [],
};

type Call = { url: string; init: RequestInit };

function fakeFetch(opts: { auth?: number | 'throw'; ai?: number | 'throw' | 'timeout'; aiBody?: unknown; aiBodies?: unknown[]; aiStatuses?: number[] } = {}) {
  const calls: Call[] = [];
  const fn = async (input: any, init: RequestInit = {}) => {
    const url = String(input);
    calls.push({ url, init });
    if (url.endsWith('/auth/v1/user')) {
      if (opts.auth === 'throw') throw new TypeError('network');
      return new Response('{}', { status: opts.auth ?? 200 });
    }
    if (opts.ai === 'throw') throw new TypeError('network');
    if (opts.ai === 'timeout') throw new DOMException('timed out', 'TimeoutError');
    const envelope = opts.aiBodies?.shift() ?? opts.aiBody ?? { choices: [{ finish_reason: 'stop', message: { content: JSON.stringify({ recipes: [RECIPE] }) } }] };
    return new Response(JSON.stringify(envelope), { status: opts.aiStatuses?.shift() ?? opts.ai ?? 200 });
  };
  return { fn: fn as typeof fetch, calls };
}

function post(data: unknown, headers: Record<string, string> = { authorization: 'Bearer user-jwt' }, type = 'application/json') {
  return new Request(URL_, { method: 'POST', headers: { 'content-type': type, ...headers }, body: typeof data === 'string' ? data : JSON.stringify(data) });
}

async function run(req: Request, f = fakeFetch(), env: Record<string, string | undefined> = ENV) {
  const logs: string[] = [];
  const res = await createHandler({ fetch: f.fn, env, log: (m) => logs.push(m) })(req);
  const text = await res.text();
  return { res, json: text ? JSON.parse(text) : null, calls: f.calls, logs };
}

test('OPTIONS answers CORS preflight', async () => {
  const { res } = await run(new Request(URL_, { method: 'OPTIONS' }));
  assert.equal(res.status, 204);
  assert.equal(res.headers.get('access-control-allow-origin'), '*');
  assert.match(res.headers.get('access-control-allow-headers')!, /authorization/);
  assert.match(res.headers.get('access-control-allow-methods')!, /POST/);
});

test('GET is not allowed', async () => {
  const { res, json } = await run(new Request(URL_));
  assert.equal(res.status, 405);
  assert.deepEqual(json, { error: 'method_not_allowed' });
});

test('missing token is 401 without calling anyone', async () => {
  const { res, json, calls } = await run(post(body(), {}));
  assert.equal(res.status, 401);
  assert.deepEqual(json, { error: 'unauthorized' });
  assert.equal(calls.length, 0);
  assert.equal(res.headers.get('access-control-allow-origin'), '*');
});

test('rejected token is 401, auth outage is 502', async () => {
  for (const status of [401, 403]) {
    const r = await run(post(body()), fakeFetch({ auth: status }));
    assert.equal(r.res.status, 401);
    assert.deepEqual(r.json, { error: 'unauthorized' });
    assert.equal(r.calls.length, 1);
  }
  for (const auth of [500, 'throw'] as const) {
    const r = await run(post(body()), fakeFetch({ auth }));
    assert.equal(r.res.status, 502);
    assert.deepEqual(r.json, { error: 'auth_unavailable' });
  }
});

test('auth check sends the user token and the publishable key', async () => {
  const { calls } = await run(post(body()));
  const h = new Headers(calls[0].init.headers);
  assert.equal(calls[0].url, 'https://proj.supabase.co/auth/v1/user');
  assert.equal(h.get('authorization'), 'Bearer user-jwt');
  assert.equal(h.get('apikey'), 'sb_publishable_test');
  const legacy = await run(post(body()), fakeFetch(), { ...ENV, SUPABASE_PUBLISHABLE_KEYS: undefined, SUPABASE_ANON_KEY: 'anon-legacy' });
  assert.equal(new Headers(legacy.calls[0].init.headers).get('apikey'), 'anon-legacy');
});

test('missing OpenRouter key is 503 server_not_configured', async () => {
  const { res, json } = await run(post(body()), fakeFetch(), { ...ENV, OPENROUTER_API_KEY: undefined });
  assert.equal(res.status, 503);
  assert.deepEqual(json, { error: 'server_not_configured' });
});

test('success calls OpenRouter with the secret key and returns recipes', async () => {
  const { res, json, calls, logs } = await run(post(body()));
  assert.equal(res.status, 200);
  assert.equal(json.recipes[0].id, 'egg');
  const ai = calls[1];
  assert.equal(ai.url, 'https://openrouter.ai/api/v1/chat/completions');
  assert.equal(new Headers(ai.init.headers).get('authorization'), 'Bearer sk-or-v1-secret');
  const sent = JSON.parse(String(ai.init.body));
  assert.equal(sent.model, 'nvidia/nemotron-3.5-super-vl');
  assert.equal(sent.max_tokens, 8000);
  assert.ok(ai.init.signal instanceof AbortSignal);
  for (const line of logs) {
    assert.ok(!line.includes('sk-or-v1-secret') && !line.includes('user-jwt') && !line.includes('달걀'));
  }
});

test('OpenRouter errors map like the python server', async () => {
  for (const [status, expected] of [[429, 429], [402, 402], [500, 502], [404, 502]] as const) {
    const r = await run(post(body()), fakeFetch({ ai: status, aiBody: { error: { message: 'nope' } } }));
    assert.equal(r.res.status, expected);
    assert.deepEqual(r.json, { error: 'ai_provider_error' });
  }
  const t = await run(post(body()), fakeFetch({ ai: 'timeout' }));
  assert.equal(t.res.status, 504);
  assert.deepEqual(t.json, { error: 'ai_timeout' });
  const u = await run(post(body()), fakeFetch({ ai: 'throw' }));
  assert.equal(u.res.status, 502);
  assert.deepEqual(u.json, { error: 'ai_unreachable' });
  const inc = await run(post(body()), fakeFetch({ aiBody: { choices: [{ finish_reason: 'length', message: { content: '' } }] } }));
  assert.equal(inc.res.status, 502);
  assert.deepEqual(inc.json, { error: 'incomplete_ai_response' });
});

test('paid model hits its limit (402/403/429) -> same request goes to the free model once (2026-12-08)', async () => {
  for (const status of [402, 403, 429]) {
    const f = fakeFetch({ aiStatuses: [status, 200], aiBodies: [{ error: { message: 'limit' } }] });
    const r = await run(post(body()), f);
    assert.equal(r.res.status, 200, String(status));
    const ai = r.calls.filter((c) => !c.url.endsWith('/auth/v1/user'));
    assert.equal(ai.length, 2);
    assert.equal(JSON.parse(String(ai[0].init.body)).model, 'nvidia/nemotron-3.5-super-vl');
    assert.equal(JSON.parse(String(ai[1].init.body)).model, 'nvidia/nemotron-3.5-super-vl:free');
    assert.ok(r.logs.some((m) => m.includes('fallback')));
  }
});

test('free fallback failing returns its own error; other paid errors do not fall back', async () => {
  const both = await run(post(body()), fakeFetch({ aiStatuses: [402, 429], aiBodies: [{ error: {} }, { error: {} }] }));
  assert.equal(both.res.status, 429);
  const server = fakeFetch({ ai: 500, aiBody: { error: { message: 'down' } } });
  const r = await run(post(body()), server);
  assert.equal(r.res.status, 502);
  assert.equal(server.calls.filter((c) => !c.url.endsWith('/auth/v1/user')).length, 1);
  const free = fakeFetch({ ai: 429, aiBody: { error: {} } });
  const f = await run(post(body()), free, { ...ENV, OPENROUTER_MODEL: 'nvidia/nemotron-3.5-super-vl:free' });
  assert.equal(f.res.status, 429);
  assert.equal(free.calls.filter((c) => !c.url.endsWith('/auth/v1/user')).length, 1);
});

test('bad bodies are rejected before calling OpenRouter', async () => {
  const notJson = await run(post('a=b', undefined, 'text/plain'));
  assert.equal(notJson.res.status, 400);
  assert.deepEqual(notJson.json, { error: 'expected_json' });
  const big = await run(post('x'.repeat(128 * 1024 + 1)));
  assert.equal(big.res.status, 413);
  assert.deepEqual(big.json, { error: 'invalid_body_size' });
  const broken = await run(post('{oops'));
  assert.equal(broken.res.status, 400);
  assert.deepEqual(broken.json, { error: 'invalid_json' });
  const invalid = await run(post({ ...body(), servings: 9 }));
  assert.equal(invalid.res.status, 400);
  assert.deepEqual(invalid.json, { error: 'invalid_request' });
  for (const r of [notJson, big, broken, invalid]) assert.ok(r.calls.every((c) => !c.url.includes('openrouter')));
});

// ---- 식단 요리가 모자라면 한 번 더 묻기 (2026-12-03, #18: AI가 요리를 1개만 주는 경우) ----
function planBody(): any {
  return { ...body(), ingredients: [], mode: 'meal_plan', mains: ['돼지고기', '두부'], days: 4, mealsPerWeek: 4 };
}
function planDish(id: string, title: string, main: string): any {
  return { id, title, main, reason: '좋아요', minutes: 20, ingredients: [{ name: main, quantity: '200g', pantryId: null }] };
}
function planEnvelope(dishes: unknown[]): any {
  return { choices: [{ finish_reason: 'stop', message: { content: JSON.stringify({ dishes }) } }] };
}

test('short meal plan asks once more and merges new dishes (ids made unique)', async () => {
  const f = fakeFetch({ aiBodies: [
    planEnvelope([planDish('d1', '제육볶음', '돼지고기')]),
    planEnvelope([planDish('d1', '두부조림', '두부'), planDish('d2', '제육볶음', '돼지고기'), planDish('d3', '돼지고기 김치찌개', '돼지고기')]),
  ] });
  const { res, json, calls } = await run(post(planBody()), f);
  assert.equal(res.status, 200);
  assert.equal(calls.length, 3); // 로그인 확인 1 + AI 2
  assert.deepEqual(json.dishes.map((d: any) => d.title), ['제육볶음', '두부조림', '돼지고기 김치찌개']);
  assert.equal(new Set(json.dishes.map((d: any) => d.id)).size, 3);
});

test('short meal plan keeps the first answer when the second ask fails', async () => {
  const f = fakeFetch({ aiBodies: [planEnvelope([planDish('d1', '제육볶음', '돼지고기')])], aiStatuses: [200, 429] });
  const { res, json, calls } = await run(post(planBody()), f);
  assert.equal(res.status, 200);
  assert.equal(calls.length, 4); // 둘째 묻기의 429는 무료판으로 한 번 더(2026-12-08), 그래도 실패하면 첫 답
  assert.deepEqual(json.dishes.map((d: any) => d.title), ['제육볶음']);
});

test('enough dishes or one-meal recipes do not ask again', async () => {
  const four = ['제육볶음', '두부조림', '돼지고기 김치찌개', '두부부침'].map((t, i) => planDish(`d${i}`, t, i % 2 ? '두부' : '돼지고기'));
  const plan = await run(post(planBody()), fakeFetch({ aiBodies: [planEnvelope(four)] }));
  assert.equal(plan.calls.length, 2);
  const one = await run(post(body()));
  assert.equal(one.calls.length, 2);
});

test('plan retry only gets the time left in the 55s budget (app waits 65s)', () => {
  assert.equal(planRetryTimeoutMs(5_000), 50_000);
  assert.equal(planRetryTimeoutMs(24_000), 31_000);
  assert.equal(planRetryTimeoutMs(60_000), 0);
});
