-- 기기 간 데이터 연동(user_app_data) 권한 확인용 SQL. 규칙은 바꾸지 않고, 실행 뒤 아무것도 남기지 않는다.
-- user-app-data-2026-12-01.sql을 먼저 실행한 뒤, SQL Editor > New query 에 붙여 넣고 Run.
-- 가짜 계정 A·B를 만들어 A가 데이터를 저장하고 B가 건드려 본 뒤 모두 되돌린다.
-- ok 칸이 전부 true면 규칙이 의도대로 동작하는 것이다.

create temp table if not exists rls_check_user_data (
  no int, test text, expected text, actual text, ok boolean
);
truncate rls_check_user_data;

do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  n int;
  results text[] := '{}';
  outcome text;
begin
  begin
    insert into auth.users (id, instance_id, aud, role, email)
    values (a, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'sync-a@example.test'),
           (b, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'sync-b@example.test');

    -- A로 로그인한 것처럼
    perform set_config('role', 'authenticated', true);
    perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
    insert into public.user_app_data (user_id, kind, data) values (a, 'ingredients', '{"version":1}');
    get diagnostics n = row_count;
    results := results || format('1|A가 자기 데이터 저장|1행 저장|%s행 저장', n);

    update public.user_app_data set data = '{"version":1,"items":[]}' where user_id = a and kind = 'ingredients';
    get diagnostics n = row_count;
    results := results || format('2|A가 자기 데이터 수정|1행 수정|%s행 수정', n);

    begin
      insert into public.user_app_data (user_id, kind, data) values (a, 'unknown', '{}');
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('3|정해지지 않은 종류 저장|거부됨|%s', outcome);

    -- 이제 B로 로그인한 것처럼
    perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);

    select count(*) into n from public.user_app_data where user_id = a;
    results := results || format('4|B가 A의 데이터 보기|0행 보임|%s행 보임', n);

    update public.user_app_data set data = '{}' where user_id = a;
    get diagnostics n = row_count;
    results := results || format('5|B가 A의 데이터 수정|0행 수정|%s행 수정', n);

    delete from public.user_app_data where user_id = a;
    get diagnostics n = row_count;
    results := results || format('6|B가 A의 데이터 삭제|0행 삭제|%s행 삭제', n);

    begin
      insert into public.user_app_data (user_id, kind, data) values (a, 'my_page', '{}');
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('7|B가 A 계정으로 저장|거부됨|%s', outcome);

    begin
      insert into public.user_app_data (user_id, kind, data) values (b, 'my_page', '{}');
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('8|B가 자기 계정으로 저장|허용됨|%s', outcome);

    -- 로그인하지 않은 사람
    perform set_config('role', 'anon', true);
    perform set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
    begin
      select count(*) into n from public.user_app_data;
      outcome := format('%s행 보임', n);
    exception when others then outcome := '거부됨';
    end;
    results := results || format('9|로그인 안 한 사람이 보기|거부됨|%s', outcome);

    raise exception 'rls_check_rollback';
  exception when others then
    if sqlerrm <> 'rls_check_rollback' then
      results := results || format('0|확인 SQL 실행 오류|없음|%s', sqlerrm);
    end if;
  end;

  insert into rls_check_user_data (no, test, expected, actual, ok)
  select split_part(r, '|', 1)::int, split_part(r, '|', 2), split_part(r, '|', 3),
         split_part(r, '|', 4), split_part(r, '|', 3) = split_part(r, '|', 4)
  from unnest(results) as r;
end;
$$;

select * from rls_check_user_data order by no;
