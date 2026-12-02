// 실행: node --test supabase/functions/recommendations/
import test from 'node:test';
import assert from 'node:assert/strict';
import {
  ApiError, buildPayload, modelConfig, parseAnswer, relatedAllergenFoods, validateRequest, varietyHints, withoutRecent,
} from './logic.ts';

function request(): any {
  return {
    today: '2026-11-26',
    ingredients: [
      { id: 'egg', name: '달걀', quantity: '4개', expiresOn: '2026-11-27' },
      { id: 'old', name: '우유', quantity: '1개', expiresOn: '2026-11-25' },
    ],
    survey: {
      allergies: [], dislikes: [], preferredCuisines: ['한식'],
      diet: '제한 없음', spiceLevel: '순한 맛', skillLevel: '초보', maxMinutes: 20, servings: 1,
    },
    maxMinutes: 20, servings: 1, note: '담백한 요리',
  };
}

function recipe(over: Record<string, unknown> = {}): any {
  return {
    id: 'egg', title: '달걀요리', summary: '간단해요', reason: '달걀을 활용해요', minutes: 10,
    servings: 1, difficulty: '쉬움',
    ingredients: [{ name: '달걀', quantity: '2개', pantryId: 'egg', packShare: null }],
    steps: ['충분히 익혀요.'], tips: [], ...over,
  };
}

function envelope(recipes: unknown[], finish = 'stop', fence = false): any {
  const content = JSON.stringify({ recipes });
  return { choices: [{ finish_reason: finish, message: { content: fence ? '```json\n' + content + '\n```' : content } }] };
}

function apiError(fn: () => unknown, status: number, code: string) {
  assert.throws(fn, (e: unknown) => e instanceof ApiError && e.status === status && e.code === code);
}

test('expired ingredient is removed without mutating input', () => {
  const data = request();
  const normalized = validateRequest(data);
  assert.deepEqual(normalized.ingredients.map((i) => i.id), ['egg']);
  assert.equal(data.ingredients.length, 2);
  assert.equal('avoidTitles' in normalized, false);
  assert.equal('packSizes' in normalized, false);
});

test('invalid request fields are rejected', () => {
  const cases: Array<(d: any) => void> = [
    (d) => { d.today = '2026-02-30'; },
    (d) => { d.maxMinutes = 3; },
    (d) => { d.servings = 1.5; },
    (d) => { d.ingredients = []; },
    (d) => { d.ingredients.push({ ...d.ingredients[0] }); },
    (d) => { d.language = 'jp'; },
    (d) => { d.avoidTitles = Array(21).fill('a'); },
    (d) => { d.survey.healthNote = 'x'.repeat(501); },
    (d) => { d.ingredients = [{ id: 'old', name: '우유', quantity: '1개', expiresOn: '2026-11-25' }]; },
  ];
  for (const change of cases) {
    const d = request();
    change(d);
    apiError(() => validateRequest(d), 400, 'invalid_request');
  }
});

test('soy allergy adds related foods and removes only the tofu recipe', () => {
  const d = request();
  d.ingredients.push({ id: 'tofu', name: '두부', quantity: '1모', expiresOn: null });
  d.survey.allergies = ['대두'];
  const req = validateRequest(d);
  assert.ok(req.survey.allergyRelatedFoods!.includes('두부'));
  const tofu = recipe({
    id: 'tofu', title: '두부 달걀국',
    ingredients: [
      { name: '두부', quantity: '1/2모', pantryId: 'tofu', packShare: null },
      { name: '국 간장', quantity: '1큰술', pantryId: null, packShare: null },
    ],
  });
  const out = parseAnswer(envelope([recipe(), tofu]), req);
  assert.deepEqual(out.recipes.map((r: any) => r.id), ['egg']);
});

test('egg allergy by alias removes the egg recipe', () => {
  for (const allergy of ['달걀', '계란']) {
    const d = request();
    d.survey.allergies = [allergy];
    assert.deepEqual(parseAnswer(envelope([recipe()]), validateRequest(d)), { recipes: [] });
  }
});

test('unknown allergy has no related foods', () => {
  const d = request();
  d.survey.allergies = ['키위'];
  assert.equal('allergyRelatedFoods' in validateRequest(d).survey, false);
  assert.deepEqual(relatedAllergenFoods(['키위']), []);
});

test('recent titles are removed unless every recipe is recent', () => {
  const d = request();
  d.avoidTitles = ['달걀 요리'];
  const req = validateRequest(d);
  const other = recipe({ id: 'b', title: '달걀국' });
  assert.deepEqual(parseAnswer(envelope([recipe(), other]), req).recipes.map((r: any) => r.id), ['b']);
  assert.deepEqual(parseAnswer(envelope([recipe()]), req).recipes.map((r: any) => r.id), ['egg']);
});

test('out of range packShare becomes null, valid one is kept', () => {
  const req = validateRequest(request());
  const r = recipe({
    ingredients: [
      { name: '달걀', quantity: '2개', pantryId: 'egg', packShare: null },
      { name: '양파', quantity: '1/4개', pantryId: null, packShare: 11 },
      { name: '대파', quantity: '1대', pantryId: null, packShare: 0.05 },
    ],
  });
  const items = (parseAnswer(envelope([r]), req).recipes[0] as any).ingredients;
  assert.equal(items[1].packShare, null);
  assert.equal(items[2].packShare, 0.05);
});

test('fenced answer is unwrapped; incomplete answer is rejected', () => {
  const req = validateRequest(request());
  assert.equal(parseAnswer(envelope([recipe()], 'stop', true), req).recipes.length, 1);
  apiError(() => parseAnswer(envelope([recipe()], 'length'), req), 502, 'incomplete_ai_response');
});

test('malformed recipes are rejected', () => {
  const req = validateRequest(request());
  const bad = [
    recipe({ minutes: 30 }),
    recipe({ servings: 2 }),
    recipe({ steps: [] }),
    recipe({ ingredients: [{ name: '땅콩', quantity: '1', pantryId: 'egg', packShare: null }] }),
    recipe({ ingredients: [{ name: '소금', quantity: '1', pantryId: null, packShare: null }] }),
  ];
  for (const r of bad) apiError(() => parseAnswer(envelope([r]), req), 502, 'invalid_ai_response');
  apiError(() => parseAnswer({ choices: [] }, req), 502, 'invalid_ai_response');
  apiError(() => parseAnswer(envelope([recipe(), recipe()]), req), 502, 'invalid_ai_response');
});

test('model config defaults and limits', () => {
  assert.deepEqual(modelConfig({}), {
    model: 'nvidia/nemotron-3.5-super-vl:free', jsonMode: 'schema', reasoningOff: true, maxTokens: 8000,
  });
  assert.equal(modelConfig({ OPENROUTER_MAX_TOKENS: '99999' }).maxTokens, 16000);
  assert.equal(modelConfig({ OPENROUTER_MAX_TOKENS: '10' }).maxTokens, 1000);
  assert.equal(modelConfig({ OPENROUTER_MAX_TOKENS: 'x' }).maxTokens, 8000);
  assert.equal(modelConfig({ OPENROUTER_REASONING: 'on' }).reasoningOff, false);
  assert.equal(modelConfig({ OPENROUTER_JSON_MODE: 'object' }).jsonMode, 'object');
});

test('payload matches the python server shape', () => {
  const d = request();
  d.language = 'en';
  const req = validateRequest(d);
  const p: any = buildPayload(req, modelConfig({}));
  assert.equal(p.model, 'nvidia/nemotron-3.5-super-vl:free');
  assert.equal(p.temperature, 0.7);
  assert.equal(p.max_tokens, 8000);
  assert.deepEqual(p.reasoning, { enabled: false });
  assert.deepEqual(p.provider, { require_parameters: true });
  assert.equal(p.response_format.type, 'json_schema');
  assert.ok(p.messages[0].content.includes('recipes in English.'));
  assert.deepEqual(JSON.parse(p.messages[1].content), req);
  const o: any = buildPayload(req, { ...modelConfig({}), jsonMode: 'object', reasoningOff: false });
  assert.equal(o.response_format.type, 'json_object');
  assert.ok(o.messages[0].content.includes('JSON Schema'));
  assert.equal('reasoning' in o, false);
});

test('variety hints come from recent titles (same as server.py)', () => {
  const recent = ['김치 두부 달걀볶음밥', '간단 순두부 달걀국', '달걀 감자 볶음',
    '두부 달걀 부침', '달걀 김치 볶음밥', '김치 돼지고기 두부찌개'];
  const pantry = ['달걀', '양파', '두부', '배추김치', '돼지고기', '감자'];
  assert.deepEqual(varietyHints(recent, pantry), {
    avoidDishTypes: ['볶음밥', '국', '볶음'],
    overusedIngredients: ['달걀', '두부', '배추김치'],
  });
  assert.deepEqual(varietyHints([], pantry), {});
  assert.deepEqual(varietyHints(['계란말이', '달걀국'], ['달걀', '양파']).overusedIngredients, ['달걀']);
  assert.equal('overusedIngredients' in varietyHints(['양파 볶음', '감자국'], ['양파', '감자']), false);
  assert.deepEqual(varietyHints(['김치 부침개', '김치 된장국'], ['배추김치']), {
    avoidDishTypes: ['부침개', '국'], overusedIngredients: ['배추김치'],
  });

  const d = request();
  d.avoidTitles = ['달걀 볶음밥', '달걀국'];
  const normalized = validateRequest(d);
  assert.deepEqual(normalized.avoidDishTypes, ['볶음밥', '국']);
  const payload: any = buildPayload(normalized, modelConfig({}));
  assert.deepEqual(JSON.parse(payload.messages[1].content).avoidDishTypes, ['볶음밥', '국']);
  assert.equal('avoidDishTypes' in validateRequest(request()), false);
});

test('recent titles with extra words are treated as the same dish', () => {
  const r = (title: string) => ({ title });
  assert.deepEqual(
    withoutRecent([r('순한 돼지고기 김치찌개'), r('애호박 달걀국')], ['돼지고기 김치찌개']).map((x) => x.title),
    ['애호박 달걀국'],
  );
  assert.deepEqual(withoutRecent([r('애호박 달걀국')], ['달걀국']).map((x) => x.title), ['애호박 달걀국']);
});
