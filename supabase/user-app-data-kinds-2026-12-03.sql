-- 일주일 식단 4단계 준비 (2026-12-03): user_app_data에 저장 종류 2개를 더한다.
--   meal_plans    : 이번 주 식단(최근 몇 개)
--   cooked_dishes : 내가 만든 요리(레시피 그대로)
-- 바뀌는 것은 "kind에 들어갈 수 있는 이름 목록" 하나뿐이다. 기존 데이터·권한 규칙(본인 것만 읽고 쓰기)·
-- 크기 제한(200KB)은 그대로다.
-- Supabase 대시보드 > SQL Editor > New query 에 붙여 넣고 Run. 여러 번 실행해도 된다.
-- 중간에 하나라도 실패하면 begin~commit 전체가 취소되어 원래 상태 그대로 남는다.
begin;

-- 예전 kind 목록 검사(이름이 자동으로 붙어 있어 정의로 찾는다)를 지운다.
do $$
declare
  c text;
begin
  for c in
    select conname from pg_constraint
    where conrelid = 'public.user_app_data'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) like '%kind%'
  loop
    execute format('alter table public.user_app_data drop constraint %I', c);
  end loop;
end $$;

-- 새 목록으로 다시 건다.
alter table public.user_app_data
  add constraint user_app_data_kind_check
  check (kind in ('ingredients', 'my_page', 'recent_recipes', 'meal_plans', 'cooked_dishes'));

commit;

-- 확인: 아래 결과 한 줄에 meal_plans, cooked_dishes가 보이면 성공이다.
select conname, pg_get_constraintdef(oid) as definition
from pg_constraint
where conrelid = 'public.user_app_data'::regclass and contype = 'c'
  and pg_get_constraintdef(oid) like '%kind%';
