-- 기기 간 데이터 연동 (2026-12-01).
-- 계정마다 식재료·마이페이지·최근 추천 메뉴를 JSON 한 줄씩 저장한다. 본인만 읽고 쓸 수 있다.
-- 프로필 사진은 community-images 저장소의 '<user_id>/profile.png'에 덮어쓰기로 올린다(update 정책 추가).
-- Supabase 대시보드 > SQL Editor > New query 에 붙여 넣고 Run. 여러 번 실행해도 된다.
begin;

create table if not exists public.user_app_data (
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null check (kind in ('ingredients', 'my_page', 'recent_recipes')),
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
