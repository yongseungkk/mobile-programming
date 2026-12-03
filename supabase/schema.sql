-- Initial setup for the NEW cooking project xtjjkzgocegdecoxxoan only.
-- Run once in the Supabase SQL Editor, after checking that public.community_posts does not exist.
-- Creates: posts (with one optional photo), comments, likes, bookmarks, and the private
-- 'community-images' storage bucket. No users, profile/survey or ingredient data is touched.
begin;

-- ---------------------------------------------------------------- posts
create table public.community_posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  client_request_id uuid not null default gen_random_uuid(),
  author_name text not null,
  title text not null,
  body text not null,
  -- Path inside the 'community-images' bucket: '<user_id>/<file>.(jpg|png|webp)'.
  image_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint community_posts_unique_request unique (user_id, client_request_id),
  constraint community_posts_author_length check (
    char_length(author_name) between 1 and 30 and author_name ~ '[^[:space:]]'),
  constraint community_posts_title_length check (
    char_length(title) between 1 and 80 and title ~ '[^[:space:]]'),
  constraint community_posts_body_length check (
    char_length(body) between 1 and 5000 and body ~ '[^[:space:]]'),
  constraint community_posts_image_path check (
    image_path is null or (
      char_length(image_path) <= 200
      and split_part(image_path, '/', 1) = user_id::text
      and image_path ~ '^[0-9a-f-]{36}/[A-Za-z0-9_-]{1,80}\.(jpg|png|webp)$'))
);

create index community_posts_latest_idx on public.community_posts (created_at desc, id desc);
create index community_posts_user_id_idx on public.community_posts (user_id);

alter table public.community_posts enable row level security;

-- Explicitly remove broad defaults, even when automatic table exposure is off.
revoke all on table public.community_posts from public, anon, authenticated;
grant select, delete on table public.community_posts to authenticated;
grant insert (user_id, client_request_id, author_name, title, body, image_path)
  on public.community_posts to authenticated;
grant update (title, body, image_path) on public.community_posts to authenticated;

create policy community_posts_read on public.community_posts
  for select to authenticated using (true);
create policy community_posts_create on public.community_posts
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy community_posts_update on public.community_posts
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
create policy community_posts_delete on public.community_posts
  for delete to authenticated using ((select auth.uid()) = user_id);

create function public.community_posts_touch_updated_at()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  new.updated_at = pg_catalog.clock_timestamp();
  return new;
end;
$$;

revoke all on function public.community_posts_touch_updated_at()
  from public, anon, authenticated;
create trigger community_posts_set_updated_at before update on public.community_posts
  for each row execute function public.community_posts_touch_updated_at();

-- ------------------------------------------------------------- comments
-- Write and delete your own comments. No editing, no replies.
create table public.community_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.community_posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  author_name text not null,
  body text not null,
  created_at timestamptz not null default now(),
  constraint community_comments_author_length check (
    char_length(author_name) between 1 and 30 and author_name ~ '[^[:space:]]'),
  constraint community_comments_body_length check (
    char_length(body) between 1 and 1000 and body ~ '[^[:space:]]')
);

create index community_comments_post_idx on public.community_comments (post_id, created_at, id);
create index community_comments_user_id_idx on public.community_comments (user_id);

alter table public.community_comments enable row level security;
revoke all on table public.community_comments from public, anon, authenticated;
grant select, delete on table public.community_comments to authenticated;
grant insert (post_id, user_id, author_name, body) on public.community_comments to authenticated;

create policy community_comments_read on public.community_comments
  for select to authenticated using (true);
create policy community_comments_create on public.community_comments
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy community_comments_delete on public.community_comments
  for delete to authenticated using ((select auth.uid()) = user_id);

-- ---------------------------------------------------------------- likes
-- One like per user per post. Everyone signed in can see likes (for counts).
create table public.community_likes (
  post_id uuid not null references public.community_posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create index community_likes_user_id_idx on public.community_likes (user_id);

alter table public.community_likes enable row level security;
revoke all on table public.community_likes from public, anon, authenticated;
grant select, delete on table public.community_likes to authenticated;
grant insert (post_id, user_id) on public.community_likes to authenticated;

create policy community_likes_read on public.community_likes
  for select to authenticated using (true);
create policy community_likes_create on public.community_likes
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy community_likes_delete on public.community_likes
  for delete to authenticated using ((select auth.uid()) = user_id);

-- ------------------------------------------------------------ bookmarks
-- Private: each user sees only their own bookmarks (My page > saved).
create table public.community_bookmarks (
  post_id uuid not null references public.community_posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create index community_bookmarks_user_idx on public.community_bookmarks (user_id, created_at desc);

alter table public.community_bookmarks enable row level security;
revoke all on table public.community_bookmarks from public, anon, authenticated;
grant select, delete on table public.community_bookmarks to authenticated;
grant insert (post_id, user_id) on public.community_bookmarks to authenticated;

create policy community_bookmarks_read on public.community_bookmarks
  for select to authenticated using ((select auth.uid()) = user_id);
create policy community_bookmarks_create on public.community_bookmarks
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy community_bookmarks_delete on public.community_bookmarks
  for delete to authenticated using ((select auth.uid()) = user_id);

-- ------------------------------------------- computed columns for posts
-- Selected like columns: select=id,...,like_count,comment_count,liked_by_me,bookmarked_by_me
create function public.like_count(post public.community_posts)
returns bigint language sql stable security invoker set search_path = '' as $$
  select count(*) from public.community_likes l where l.post_id = post.id;
$$;
create function public.comment_count(post public.community_posts)
returns bigint language sql stable security invoker set search_path = '' as $$
  select count(*) from public.community_comments c where c.post_id = post.id;
$$;
create function public.liked_by_me(post public.community_posts)
returns boolean language sql stable security invoker set search_path = '' as $$
  select exists (select 1 from public.community_likes l
    where l.post_id = post.id and l.user_id = (select auth.uid()));
$$;
create function public.bookmarked_by_me(post public.community_posts)
returns boolean language sql stable security invoker set search_path = '' as $$
  select exists (select 1 from public.community_bookmarks b
    where b.post_id = post.id and b.user_id = (select auth.uid()));
$$;

revoke all on function public.like_count(public.community_posts) from public, anon;
revoke all on function public.comment_count(public.community_posts) from public, anon;
revoke all on function public.liked_by_me(public.community_posts) from public, anon;
revoke all on function public.bookmarked_by_me(public.community_posts) from public, anon;
grant execute on function public.like_count(public.community_posts) to authenticated;
grant execute on function public.comment_count(public.community_posts) to authenticated;
grant execute on function public.liked_by_me(public.community_posts) to authenticated;
grant execute on function public.bookmarked_by_me(public.community_posts) to authenticated;

-- ------------------------------------------------------- photo storage
-- Private bucket, 5 MB per file, images only. Signed-in users can view;
-- each user can upload/delete only inside their own '<user_id>/' folder.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('community-images', 'community-images', false, 5242880,
        array['image/jpeg', 'image/png', 'image/webp']);

create policy community_images_read on storage.objects
  for select to authenticated using (bucket_id = 'community-images');
create policy community_images_upload on storage.objects
  for insert to authenticated with check (
    bucket_id = 'community-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy community_images_delete on storage.objects
  for delete to authenticated using (
    bucket_id = 'community-images'
    and (storage.foldername(name))[1] = (select auth.uid())::text);

comment on table public.community_posts is
  'Cooking community. Authenticated read; owner-only writes. Profile/survey owned by other team members.';
commit;

-- ------------------------------------------------------- per-account synced data (2026-12-01)
-- 같은 내용을 supabase/user-app-data-2026-12-01.sql로도 따로 실행할 수 있다.
begin;

create table if not exists public.user_app_data (
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null check (kind in ('ingredients', 'my_page', 'recent_recipes', 'meal_plans', 'cooked_dishes')),
  data jsonb not null check (pg_column_size(data) <= 204800),
  updated_at timestamptz not null default now(),
  primary key (user_id, kind)
);

alter table public.user_app_data enable row level security;

drop policy if exists user_app_data_read on public.user_app_data;
drop policy if exists user_app_data_insert on public.user_app_data;
drop policy if exists user_app_data_update on public.user_app_data;
drop policy if exists user_app_data_delete on public.user_app_data;

create policy user_app_data_read on public.user_app_data
  for select to authenticated using (user_id = (select auth.uid()));
create policy user_app_data_insert on public.user_app_data
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy user_app_data_update on public.user_app_data
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));
create policy user_app_data_delete on public.user_app_data
  for delete to authenticated using (user_id = (select auth.uid()));

-- 저장할 때마다 서버 시각으로 updated_at을 바꾼다(기기 시계와 무관).
create or replace function public.touch_user_app_data() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := now();
  return new;
end;
$$;
drop trigger if exists user_app_data_touch on public.user_app_data;
create trigger user_app_data_touch before insert or update on public.user_app_data
  for each row execute function public.touch_user_app_data();

grant select, insert, update, delete on public.user_app_data to authenticated;
revoke all on public.user_app_data from anon;

-- 프로필 사진 덮어쓰기: 본인 폴더 안의 파일만 바꿀 수 있다.
drop policy if exists community_images_update on storage.objects;
create policy community_images_update on storage.objects
  for update to authenticated
  using (bucket_id = 'community-images'
         and (storage.foldername(name))[1] = (select auth.uid())::text)
  with check (bucket_id = 'community-images'
              and (storage.foldername(name))[1] = (select auth.uid())::text);

comment on table public.user_app_data is
  'Per-account app data synced across devices: ingredients, my_page (no photo bytes), recent_recipes. Owner-only.';
commit;
