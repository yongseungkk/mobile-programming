// 실행: node --test supabase/functions/recommendations/
import test from 'node:test';
import assert from 'node:assert/strict';
import {
  ApiError, buildPayload, modelConfig, parseAnswer, relatedAllergenFoods, validateRequest, varietyHints, withoutRecent, isIngredientListTitle, mergePlanDishes, planIsShort, withoutListingTitles, SYSTEM_PROMPT, MEAL_PLAN_PROMPT,
} from './logic.ts';

function request(): any {
  return {
    today: '2026-11-26',
    ingredients: [
      { id: 'egg', name: '달걀', quantity: '4개' },
      { id: 'milk', name: '우유', quantity: '1개' },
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

test('ingredients are kept as sent without mutating input', () => {
  const data = request();
  const normalized = validateRequest(data);
  assert.deepEqual(normalized.ingredients, [
    { id: 'egg', name: '달걀', quantity: '4개' },
    { id: 'milk', name: '우유', quantity: '1개' },
  ]);
  assert.equal(data.ingredients.length, 2);
  assert.equal('avoidTitles' in normalized, false);
  assert.equal('packSizes' in normalized, false);
});

// 유통기한 기능은 뺐다(2026-12-03). 예전 앱이 expiresOn을 보내도 재료를 빼지 않고 AI에도 넘기지 않는다.
test('expiresOn from old apps is ignored, not used to drop or sent to AI', () => {
  const data = request();
  data.ingredients[1].expiresOn = '2026-11-25'; // today보다 이전
  data.ingredients[0].expiresOn = 'not-a-date';
  const normalized = validateRequest(data);
  assert.deepEqual(normalized.ingredients.map((i) => i.id), ['egg', 'milk']);
  assert.ok(normalized.ingredients.every((i) => !('expiresOn' in i)));
  const sent = JSON.stringify(buildPayload(normalized, modelConfig({})));
  assert.equal(sent.includes('expiresOn'), false);
});

test('prompts no longer mention expiry dates', () => {
  for (const prompt of [SYSTEM_PROMPT, MEAL_PLAN_PROMPT]) {
    assert.equal(/expir|shelf-life|A date alone/i.test(prompt), false);
  }
});

test('prompts require exact measurable amounts, not vague words like 조금 (2026-12-08, 경환 문장)', () => {
  // 초보자는 "조금·약간·적당량"을 얼마나 넣을지 모른다 → 숫자+단위(1/2작은술, 물 300ml)로
  for (const prompt of [SYSTEM_PROMPT, MEAL_PLAN_PROMPT]) {
    assert.ok(prompt.includes('Never use vague quantities'));
    for (const word of ['조금', '약간', '적당량', 'to taste']) assert.ok(prompt.includes(word), word);
    assert.ok(prompt.includes('tablespoons (15 mL)') && prompt.includes('paper cups (180 mL)'));
  }
  assert.ok(SYSTEM_PROMPT.includes('Use the same quantities consistently in the ingredients list and cooking steps'));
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
  ];
  for (const change of cases) {
    const d = request();
    change(d);
    apiError(() => validateRequest(d), 400, 'invalid_request');
  }
});

test('soy allergy adds related foods and removes only the tofu recipe', () => {
  const d = request();
  d.ingredients.push({ id: 'tofu', name: '두부', quantity: '1모' });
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
  // 2026-12-08: 교수님 키(하루 한도 있음)로 유료판을 먼저 쓰고, 한도에 걸리면 무료판으로 넘어간다.
  assert.deepEqual(modelConfig({}), {
    model: 'nvidia/nemotron-3.5-super-vl', fallbackModel: 'nvidia/nemotron-3.5-super-vl:free',
    jsonMode: 'schema', reasoningOff: true, maxTokens: 8000,
  });
  assert.equal(modelConfig({ OPENROUTER_FALLBACK_MODEL: 'x/y:free' }).fallbackModel, 'x/y:free');
  // 처음부터 무료판이면 넘어갈 곳이 없다.
  assert.equal(modelConfig({ OPENROUTER_MODEL: 'nvidia/nemotron-3.5-super-vl:free' }).fallbackModel, null);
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
  assert.equal(p.model, 'nvidia/nemotron-3.5-super-vl');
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

test('ingredient-list titles are detected (2026-12-02)', () => {
  const ing = (names: string[]) => names.map((name) => ({ name }));
  assert.equal(isIngredientListTitle('라면 달걀 감자국', ing(['라면', '달걀', '감자'])), true);
  assert.equal(isIngredientListTitle('라면 표고버섯 돼지고기 국', ing(['라면', '표고버섯', '돼지고기'])), true);
  assert.equal(isIngredientListTitle('감자라면', ing(['라면', '감자'])), false);
  assert.equal(isIngredientListTitle('순한 돼지고기 김치찌개', ing(['돼지고기', '김치'])), false);
  assert.equal(isIngredientListTitle('달걀 라면', ing(['라면', '달걀'])), false);
});

test('listing titles are removed unless every recipe is a listing', () => {
  const r = (title: string, names: string[]) => ({ title, ingredients: names.map((name) => ({ name })) });
  assert.deepEqual(
    withoutListingTitles([r('라면 달걀 감자국', ['라면', '달걀', '감자']), r('감자라면', ['라면', '감자'])]).map((x) => x.title),
    ['감자라면'],
  );
  assert.deepEqual(withoutListingTitles([r('라면 달걀 감자국', ['라면', '달걀', '감자'])]).map((x) => x.title), ['라면 달걀 감자국']);
});

test('prompt asks for natural dish names and natural dishes over variety', () => {
  assert.ok(SYSTEM_PROMPT.includes('Naming:'));
  assert.ok(SYSTEM_PROMPT.includes('A natural, common dish matters more than variety'));
});

test('owned ingredient sent as missing is linked to the pantry (2026-12-02)', () => {
  const req = validateRequest(request());
  const r = recipe({
    ingredients: [
      { name: '달걀', quantity: '2개', pantryId: null, packShare: null },
      { name: '대파', quantity: '1대', pantryId: null, packShare: null },
    ],
  });
  const items = (parseAnswer(envelope([r]), req).recipes[0] as any).ingredients;
  assert.equal(items[0].pantryId, 'egg');
  assert.equal(items[1].pantryId, null);
});

// 2026-12-02: 설문 예산이 '일주일 장보기 예산'으로 바뀜. 예전 APK의 한 끼 예산도 계속 받는다.
test('weekly grocery budget is validated and sent', () => {
  const data = request();
  data.survey.budgetPerWeekKrw = 30000;
  assert.equal(validateRequest(data).survey.budgetPerWeekKrw, 30000);
  assert.ok(SYSTEM_PROMPT.includes('budgetPerWeekKrw'));
  const old = request();
  old.survey.budgetPerMealKrw = 8000;
  assert.equal(validateRequest(old).survey.budgetPerMealKrw, 8000);
  for (const bad of [-1, 1000001, '3만', 1.5]) {
    const d = request();
    d.survey.budgetPerWeekKrw = bad;
    assert.throws(() => validateRequest(d), ApiError);
  }
});

// ---- 일주일 식단 모드 (2026-12-02, 설계 v2 4장 1단계) ----
function planRequest(over: Record<string, unknown> = {}): any {
  return {
    ...request(), mode: 'meal_plan', mains: ['돼지고기', '두부'], days: 4, mealsPerWeek: 4, ...over,
  };
}

function planEnvelope(dishes: unknown[]): any {
  return { choices: [{ finish_reason: 'stop', message: { content: JSON.stringify({ dishes }) } }] };
}

function dish(over: Record<string, unknown> = {}): any {
  return {
    id: 'd1', title: '제육볶음', main: '돼지고기', reason: '돼지고기를 맛있게 써요', minutes: 20,
    ingredients: [{ name: '돼지고기', quantity: '300g', pantryId: null }, { name: '양파', quantity: '1/2개', pantryId: null }],
    ...over,
  };
}

test('meal plan request: mains·days are checked, empty fridge is fine, dish count is days+3, mains×3 and 10 at most', () => {
  const req = validateRequest(planRequest({ ingredients: [] })) as any;
  assert.equal(req.mode, 'meal_plan');
  assert.deepEqual(req.mains, ['돼지고기', '두부']);
  // 2026-12-03: 메인 재료 2개면 최대 6개(재료당 3개) — 모자란 자리를 냉장고 요리로 채우던 문제(#18)
  assert.equal(req.dishCount, 6);
  assert.equal((validateRequest(planRequest({ days: 7, mains: ['돼지고기', '두부', '닭고기', '감자'] })) as any).dishCount, 10);
  assert.equal((validateRequest(planRequest({ days: 2, mains: ['돼지고기', '두부', '닭고기'] })) as any).dishCount, 5);
  for (const bad of [{ mains: [] }, { mains: ['x'.repeat(31)] }, { mains: Array(11).fill('a') }, { days: 0 }, { days: 8 },
    { mealsPerWeek: 0 }, { mealsPerWeek: 22 }, { mode: 'other' }]) {
    apiError(() => validateRequest(planRequest(bad)), 400, 'invalid_request');
  }
  // 한 끼 추천은 지금처럼 재료가 1개 이상 있어야 한다.
  apiError(() => validateRequest({ ...request(), ingredients: [] }), 400, 'invalid_request');
});

test('meal plan payload uses its own prompt and schema', () => {
  const cfg = modelConfig({});
  const payload: any = buildPayload(validateRequest(planRequest()) as any, cfg);
  assert.equal(payload.messages[0].content, MEAL_PLAN_PROMPT);
  assert.equal(payload.response_format.json_schema.name, 'weekly_meal_plan');
  const en: any = buildPayload(validateRequest(planRequest({ language: 'en' })) as any, cfg);
  assert.ok(en.messages[0].content.includes('dishes in English.'));
  // 한 끼 추천 안내문은 그대로.
  const one: any = buildPayload(validateRequest(request()), cfg);
  assert.ok(one.messages[0].content.startsWith('You are a careful cooking recommendation assistant'));
});

test('meal plan answer: drops dishes off the chosen mains or with allergens, links fridge items, caps the count', () => {
  const req = validateRequest(planRequest({ days: 1 })) as any; // 최대 4개
  req.survey.allergies = ['대두'];
  const dishes = [
    dish(),
    dish({ id: 'd2', title: '두부조림', main: '두부' }), // 대두 알레르기 → 뺌
    dish({ id: 'd3', title: '닭볶음탕', main: '닭고기' }), // 고르지 않은 재료 → 뺌
    dish({ id: 'd4', title: '돼지고기 김치찌개', ingredients: [
      { name: '달걀', quantity: '1개', pantryId: null }, // 냉장고에 있는 이름 → 연결
      { name: '돼지고기', quantity: '200g', pantryId: 'nope' }, // 없는 번호 → 살 재료로
    ] }),
    dish({ id: 'd5', title: '돼지고기 숙주볶음' }),
    dish({ id: 'd6', title: '돼지고기 수육' }),
    dish({ id: 'd7', title: '돼지고기 덮밥' }),
  ];
  const out: any = parseAnswer(planEnvelope(dishes), req);
  assert.deepEqual(out.dishes.map((d: any) => d.id), ['d1', 'd4', 'd5', 'd6']);
  const stew = out.dishes[1];
  assert.equal(stew.ingredients[0].pantryId, 'egg');
  assert.equal(stew.ingredients[1].pantryId, null);
  assert.equal(out.recipes, undefined);
});

test('meal plan answer with nothing usable is 502', () => {
  const req = validateRequest(planRequest()) as any;
  apiError(() => parseAnswer(planEnvelope([dish({ main: '닭고기' })]), req), 502, 'invalid_ai_response');
  apiError(() => parseAnswer(planEnvelope([]), req), 502, 'invalid_ai_response');
});

// ---- 3단계: 식단에서 고른 요리 하나의 조리법 (targetTitle, 2026-12-02) ----
test('target request: empty fridge ok, recent-menu hints are dropped, limits checked', () => {
  const req: any = validateRequest({
    ...request(), ingredients: [], avoidTitles: ['제육볶음'], targetTitle: ' 제육볶음 ', targetIngredients: ['돼지고기 300g', '양파 1/2개'],
  });
  assert.equal(req.targetTitle, '제육볶음');
  assert.deepEqual(req.targetIngredients, ['돼지고기 300g', '양파 1/2개']);
  assert.equal(req.avoidTitles, undefined);
  assert.equal(req.avoidDishTypes, undefined);
  for (const bad of [{ targetTitle: 'x'.repeat(61) }, { targetTitle: '' }, { targetTitle: '제육볶음', targetIngredients: Array(31).fill('a') },
    { targetTitle: '제육볶음', targetIngredients: ['x'.repeat(101)] }]) {
    apiError(() => validateRequest({ ...request(), ...bad }), 400, 'invalid_request');
  }
  assert.ok(SYSTEM_PROMPT.includes('targetTitle'));
});

test('target answer: one recipe, titled as chosen, may use no pantry item, not dropped as recent', () => {
  const req: any = validateRequest({ ...request(), avoidTitles: ['제육볶음'], targetTitle: '제육볶음' });
  const r = recipe({ id: 'r1', title: '매콤 제육볶음', ingredients: [{ name: '돼지고기', quantity: '300g', pantryId: null, packShare: null }] });
  const r2 = recipe({ id: 'r2', title: '다른 요리' });
  const out: any = parseAnswer(envelope([r, r2]), req);
  assert.equal(out.recipes.length, 1);
  assert.equal(out.recipes[0].title, '제육볶음');
});

test('meal plan answer: a dish must use its main — moved to the chosen main it uses, else dropped (2026-12-03)', () => {
  const req = validateRequest(planRequest({ days: 7 })) as any;
  const ing = (...names: string[]) => names.map((name) => ({ name, quantity: '1', pantryId: null }));
  const dishes = [
    dish({ id: 'a', title: '제육볶음', main: '돼지고기', ingredients: ing('돼지고기 앞다리살', '양파') }), // 띄어쓰기·부위 OK
    dish({ id: 'b', title: '돼지고기 두부볶음', main: '두부', ingredients: ing('돼지고기', '양파') }), // 두부 없음 → 돼지고기로 옮김
    dish({ id: 'c', title: '감자라면', main: '돼지고기', ingredients: ing('라면', '감자', '대파') }), // 메인 재료 없음 → 뺌
    dish({ id: 'd', title: '두부조림', main: '두부', ingredients: ing('두부', '간장') }),
  ];
  const out: any = parseAnswer(planEnvelope(dishes), req);
  assert.deepEqual(out.dishes.map((d: any) => [d.id, d.main]), [['a', '돼지고기'], ['b', '돼지고기'], ['d', '두부']]);
  const egg = validateRequest(planRequest({ mains: ['달걀'] })) as any;
  const eggOut: any = parseAnswer(planEnvelope([dish({ main: '달걀', title: '계란말이', ingredients: ing('계란', '대파') })]), egg);
  assert.equal(eggOut.dishes.length, 1); // 달걀=계란
});

test('meal plan prompt says a dish must really use its main and fridge items are not mains', () => {
  assert.ok(MEAL_PLAN_PROMPT.includes('A dish must really use its main as a key ingredient'));
  // 달걀처럼 냉장고에도 있는 재료를 메인으로 고를 수 있으니, 냉장고 재료를 통째로 막으면 안 된다.
  assert.ok(MEAL_PLAN_PROMPT.includes('never set main to a fridge item that is not in mains'));
});

test('plan retry only when fewer than 3 dishes; merge skips near-same names (2026-12-03, #18)', () => {
  const req = validateRequest(planRequest({ days: 5 })) as any;
  const d = (id: string, title: string) => ({ id, title });
  assert.equal(planIsShort({ dishes: [d('a', 'x'), d('b', 'y')] }, req), true);
  assert.equal(planIsShort({ dishes: [d('a', 'x'), d('b', 'y'), d('c', 'z')] }, req), false);
  assert.equal(planIsShort({ dishes: [] }, validateRequest(request()) as any), false);
  const merged = mergePlanDishes([d('d1', '제육볶음')], [d('d1', '돼지고기 제육볶음'), d('d1', '두부조림')], 6);
  assert.deepEqual(merged.map((x: any) => [x.id, x.title]), [['d1', '제육볶음'], ['d1-2', '두부조림']]);
});

test('dish names follow the answer language, not always Korean (2026-12-03, English tablets)', () => {
  for (const p of [SYSTEM_PROMPT, MEAL_PLAN_PROMPT]) {
    assert.ok(p.includes('Write each title in the same language as the rest of the answer'));
  }
});

test('swapped or unknown pantry ids are fixed by name instead of rejecting the answer (2026-12-03)', () => {
  const d = request();
  d.ingredients.push({ id: 'potato', name: '감자', quantity: '2개' });
  const req = validateRequest(d);
  const r = recipe({
    ingredients: [
      { name: '달걀', quantity: '1개', pantryId: 'potato', packShare: null }, // 감자 번호를 잘못 붙임 → egg
      { name: '감자', quantity: '1개', pantryId: 'egg', packShare: null }, // 달걀 번호 → potato
      { name: '대파', quantity: '1대', pantryId: 'egg', packShare: null }, // 냉장고에 없는 이름 → 살 재료
    ],
  });
  const items = (parseAnswer(envelope([r]), req).recipes[0] as any).ingredients;
  assert.deepEqual(items.map((i: any) => i.pantryId), ['egg', 'potato', null]);
});
