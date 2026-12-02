-- 커뮤니티 권한 규칙(RLS) 확인용 SQL. 규칙은 바꾸지 않고, 실행 뒤 아무것도 남기지 않는다.
-- Supabase 대시보드 > SQL Editor > New query 에 붙여 넣고 Run.
-- 잠깐 가짜 계정 A·B를 만들어 A가 글·댓글·좋아요·즐겨찾기를 남기고,
-- B가 A의 것을 건드려 본 뒤, 만든 것을 모두 되돌린다(마지막에 결과표만 보인다).
-- ok 칸이 전부 true면 규칙이 의도대로 동작하는 것이다.

create temp table if not exists rls_check (
  no int, test text, expected text, actual text, ok boolean
);
truncate rls_check;

do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  v_post uuid;
  v_comment uuid;
  n int;
  results text[] := '{}';
  outcome text;
begin
  begin
    -- 가짜 계정 두 개 (끝에서 되돌린다)
    insert into auth.users (id, instance_id, aud, role, email)
    values (a, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'rls-a@example.test'),
           (b, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', 'rls-b@example.test');

    -- A로 로그인한 것처럼
    perform set_config('role', 'authenticated', true);
    perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
    insert into public.community_posts (user_id, author_name, title, body)
      values (a, 'A', 'A의 글', '본문') returning id into v_post;
    insert into public.community_comments (post_id, user_id, author_name, body)
      values (v_post, a, 'A', 'A의 댓글') returning id into v_comment;
    insert into public.community_likes (post_id, user_id) values (v_post, a);
    insert into public.community_bookmarks (post_id, user_id) values (v_post, a);
    update public.community_posts set title = 'A가 고친 글' where id = v_post;
    get diagnostics n = row_count;
    results := results || format('1|A가 자기 글 수정|1행 수정|%s행 수정', n);

    -- 이제 B로 로그인한 것처럼
    perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);

    update public.community_posts set title = 'B가 고침' where id = v_post;
    get diagnostics n = row_count;
    results := results || format('2|B가 A의 글 수정|0행 수정|%s행 수정', n);

    delete from public.community_posts where id = v_post;
    get diagnostics n = row_count;
    results := results || format('3|B가 A의 글 삭제|0행 삭제|%s행 삭제', n);

    delete from public.community_comments where id = v_comment;
    get diagnostics n = row_count;
    results := results || format('4|B가 A의 댓글 삭제|0행 삭제|%s행 삭제', n);

    delete from public.community_likes where post_id = v_post and user_id = a;
    get diagnostics n = row_count;
    results := results || format('5|B가 A의 좋아요 취소|0행 삭제|%s행 삭제', n);

    select count(*) into n from public.community_bookmarks where user_id = a;
    results := results || format('6|B가 A의 즐겨찾기 보기|0행 보임|%s행 보임', n);

    begin
      insert into public.community_posts (user_id, author_name, title, body)
        values (a, 'B', '사칭 글', '본문');
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('7|B가 A 계정으로 글 쓰기|거부됨|%s', outcome);

    begin
      insert into public.community_comments (post_id, user_id, author_name, body)
        values (v_post, a, 'B', '사칭 댓글');
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('8|B가 A 계정으로 댓글 쓰기|거부됨|%s', outcome);

    begin
      insert into public.community_likes (post_id, user_id) values (v_post, a);
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('9|B가 A 계정으로 좋아요|거부됨|%s', outcome);

    begin
      insert into public.community_comments (post_id, user_id, author_name, body)
        values (v_post, b, 'B', 'B의 댓글');
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('10|B가 A의 글에 자기 댓글|허용됨|%s', outcome);

    begin
      insert into public.community_likes (post_id, user_id) values (v_post, b);
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('11|B가 A의 글에 좋아요|허용됨|%s', outcome);

    begin
      insert into public.community_likes (post_id, user_id) values (v_post, b);
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('12|B가 같은 글에 좋아요 두 번|거부됨|%s', outcome);

    select public.like_count(p) into n from public.community_posts p where p.id = v_post;
    results := results || format('13|좋아요 수 (A+B)|2|%s', n);

    begin
      insert into storage.objects (bucket_id, name, owner_id)
        values ('community-images', a::text || '/rls-check.jpg', b::text);
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('14|B가 A의 사진 폴더에 올리기|거부됨|%s', outcome);

    begin
      insert into storage.objects (bucket_id, name, owner_id)
        values ('community-images', b::text || '/rls-check.jpg', b::text);
      outcome := '허용됨';
    exception when others then outcome := '거부됨';
    end;
    results := results || format('15|B가 자기 사진 폴더에 올리기|허용됨|%s', outcome);

    -- 로그인하지 않은 사람
    perform set_config('role', 'anon', true);
    perform set_config('request.jwt.claims', json_build_object('role', 'anon')::text, true);
    begin
      select count(*) into n from public.community_posts;
      outcome := format('%s행 보임', n);
    exception when others then outcome := '거부됨';
    end;
    results := results || format('16|로그인 안 한 사람이 글 보기|거부됨|%s', outcome);

    -- 여기까지 만든 것을 전부 되돌린다
    raise exception 'rls_check_rollback';
  exception when others then
    if sqlerrm <> 'rls_check_rollback' then
      results := results || format('0|확인 SQL 실행 오류|없음|%s', sqlerrm);
    end if;
  end;

  insert into rls_check (no, test, expected, actual, ok)
  select split_part(r, '|', 1)::int, split_part(r, '|', 2), split_part(r, '|', 3),
         split_part(r, '|', 4), split_part(r, '|', 3) = split_part(r, '|', 4)
  from unnest(results) as r;
end;
$$;

select * from rls_check order by no;
