-- صحاب — الجداول والصلاحيات
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'مستخدم',
  avatar_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  author uuid not null references public.profiles(id) on delete cascade,
  body text,
  image_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.likes (
  post_id uuid not null references public.posts(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  author uuid not null references public.profiles(id) on delete cascade,
  body text not null,
  created_at timestamptz not null default now()
);

create index if not exists posts_created_idx on public.posts (created_at desc);
create index if not exists comments_post_idx on public.comments (post_id);
create index if not exists likes_post_idx on public.likes (post_id);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(nullif(trim(new.raw_user_meta_data->>'display_name'), ''), split_part(new.email, '@', 1), 'مستخدم')
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute function public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.likes enable row level security;
alter table public.comments enable row level security;

drop policy if exists "profiles read" on public.profiles;
create policy "profiles read" on public.profiles for select to authenticated using (true);
drop policy if exists "profiles insert own" on public.profiles;
create policy "profiles insert own" on public.profiles for insert to authenticated with check (auth.uid() = id);
drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "posts read" on public.posts;
create policy "posts read" on public.posts for select to authenticated using (true);
drop policy if exists "posts insert own" on public.posts;
create policy "posts insert own" on public.posts for insert to authenticated with check (author = auth.uid());
drop policy if exists "posts delete own" on public.posts;
create policy "posts delete own" on public.posts for delete to authenticated using (author = auth.uid());

drop policy if exists "likes read" on public.likes;
create policy "likes read" on public.likes for select to authenticated using (true);
drop policy if exists "likes insert own" on public.likes;
create policy "likes insert own" on public.likes for insert to authenticated with check (user_id = auth.uid());
drop policy if exists "likes delete own" on public.likes;
create policy "likes delete own" on public.likes for delete to authenticated using (user_id = auth.uid());

drop policy if exists "comments read" on public.comments;
create policy "comments read" on public.comments for select to authenticated using (true);
drop policy if exists "comments insert own" on public.comments;
create policy "comments insert own" on public.comments for insert to authenticated with check (author = auth.uid());
drop policy if exists "comments delete own" on public.comments;
create policy "comments delete own" on public.comments for delete to authenticated using (author = auth.uid());

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.posts to authenticated;
grant select, insert, update, delete on public.likes to authenticated;
grant select, insert, update, delete on public.comments to authenticated;

insert into storage.buckets (id, name, public)
values ('photos', 'photos', true)
on conflict (id) do update set public = true;

drop policy if exists "photos public read" on storage.objects;
create policy "photos public read" on storage.objects for select using (bucket_id = 'photos');
drop policy if exists "photos auth write" on storage.objects;
create policy "photos auth write" on storage.objects for insert to authenticated with check (bucket_id = 'photos');
drop policy if exists "photos auth update" on storage.objects;
create policy "photos auth update" on storage.objects for update to authenticated using (bucket_id = 'photos');
-- صحاب — ترقية لوحة التحكم (أدمن)
create extension if not exists pgcrypto;

create table if not exists public.app_settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);

insert into public.app_settings (key, value)
values ('admins', '{"emails":["bahersaad676@gmail.com"]}'::jsonb)
on conflict (key) do nothing;

insert into public.app_settings (key, value)
values ('signups_open', '{"open":true}'::jsonb)
on conflict (key) do nothing;

alter table public.profiles add column if not exists role text not null default 'member';
alter table public.profiles add column if not exists blocked boolean not null default false;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((select p.role = 'admin' from public.profiles p where p.id = auth.uid()), false);
$$;

create or replace function public.is_blocked()
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((select p.blocked from public.profiles p where p.id = auth.uid()), false);
$$;

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
declare adm boolean;
begin
  select exists (
    select 1 from public.app_settings s
    cross join lateral jsonb_array_elements_text(s.value->'emails') as e(mail)
    where s.key = 'admins' and lower(e.mail) = lower(coalesce(new.email,''))
  ) into adm;
  insert into public.profiles (id, display_name, role)
  values (new.id,
          coalesce(nullif(trim(new.raw_user_meta_data->>'display_name'),''), split_part(new.email,'@',1), 'مستخدم'),
          case when adm then 'admin' else 'member' end)
  on conflict (id) do update set role = case when adm then 'admin' else public.profiles.role end;
  return new;
end $$;

create or replace function public.guard_signups()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if not coalesce((select (value->>'open')::boolean from public.app_settings where key='signups_open'), true) then
    raise exception 'التسجيل مقفول دلوقتي' using errcode='42501';
  end if;
  return new;
end $$;

drop trigger if exists guard_signups on auth.users;
create trigger guard_signups before insert on auth.users for each row execute function public.guard_signups();

revoke update on public.profiles from authenticated;
grant update (display_name, avatar_url) on public.profiles to authenticated;

drop policy if exists "profiles read" on public.profiles;
create policy "profiles read" on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin() or not public.is_blocked());

drop policy if exists "profiles insert own" on public.profiles;
create policy "profiles insert own" on public.profiles for insert to authenticated
  with check (id = auth.uid() and role = 'member' and blocked = false);

drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles for update to authenticated
  using (id = auth.uid() and not public.is_blocked())
  with check (id = auth.uid());

drop policy if exists "posts read" on public.posts;
create policy "posts read" on public.posts for select to authenticated
  using (public.is_admin() or not public.is_blocked());
drop policy if exists "posts insert own" on public.posts;
create policy "posts insert own" on public.posts for insert to authenticated
  with check (author = auth.uid() and not public.is_blocked());
drop policy if exists "posts delete own" on public.posts;
create policy "posts delete own" on public.posts for delete to authenticated
  using (author = auth.uid() or public.is_admin());

drop policy if exists "likes read" on public.likes;
create policy "likes read" on public.likes for select to authenticated
  using (public.is_admin() or not public.is_blocked());
drop policy if exists "likes insert own" on public.likes;
create policy "likes insert own" on public.likes for insert to authenticated
  with check (user_id = auth.uid() and not public.is_blocked());
drop policy if exists "likes delete own" on public.likes;
create policy "likes delete own" on public.likes for delete to authenticated
  using (user_id = auth.uid() or public.is_admin());

drop policy if exists "comments read" on public.comments;
create policy "comments read" on public.comments for select to authenticated
  using (public.is_admin() or not public.is_blocked());
drop policy if exists "comments insert own" on public.comments;
create policy "comments insert own" on public.comments for insert to authenticated
  with check (author = auth.uid() and not public.is_blocked());
drop policy if exists "comments delete own" on public.comments;
create policy "comments delete own" on public.comments for delete to authenticated
  using (author = auth.uid() or public.is_admin());

drop policy if exists "photos auth delete" on storage.objects;
create policy "photos auth delete" on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and (owner = auth.uid() or public.is_admin()));

alter table public.app_settings enable row level security;
drop policy if exists "settings admin read" on public.app_settings;
create policy "settings admin read" on public.app_settings for select to authenticated using (public.is_admin());
grant select on public.app_settings to authenticated;

create or replace function public.admin_members()
returns table (id uuid, display_name text, avatar_url text, email text, role text, blocked boolean, joined timestamptz, posts int, comments int, likes int)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not allowed' using errcode='42501'; end if;
  return query
    select p.id, p.display_name, p.avatar_url, u.email::text, p.role, p.blocked, p.created_at,
      (select count(*) from public.posts x where x.author = p.id)::int,
      (select count(*) from public.comments c where c.author = p.id)::int,
      (select count(*) from public.likes l where l.user_id = p.id)::int
    from public.profiles p join auth.users u on u.id = p.id
    order by p.created_at;
end $$;

create or replace function public.admin_set_blocked(target uuid, val boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not allowed' using errcode='42501'; end if;
  if target = auth.uid() then raise exception 'مش ينفع توقف حسابك انت' using errcode='42501'; end if;
  update public.profiles set blocked = val where id = target;
end $$;

create or replace function public.admin_purge_user(target uuid)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not allowed' using errcode='42501'; end if;
  if target = auth.uid() then raise exception 'مش ينفع تمسح محتواك من هنا' using errcode='42501'; end if;
  delete from public.posts where author = target;
  delete from public.comments where author = target;
  delete from public.likes where user_id = target;
end $$;

create or replace function public.admin_set_signups(open boolean)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not allowed' using errcode='42501'; end if;
  insert into public.app_settings (key, value) values ('signups_open', jsonb_build_object('open', open))
  on conflict (key) do update set value = excluded.value, updated_at = now();
end $$;

grant execute on function public.admin_members() to authenticated;
grant execute on function public.admin_set_blocked(uuid, boolean) to authenticated;
grant execute on function public.admin_purge_user(uuid) to authenticated;
grant execute on function public.admin_set_signups(boolean) to authenticated;

update public.profiles p set role = 'admin'
from auth.users u
where u.id = p.id
  and exists (select 1 from public.app_settings s
              cross join lateral jsonb_array_elements_text(s.value->'emails') as e(mail)
              where s.key='admins' and lower(e.mail) = lower(u.email));

notify pgrst, 'reload schema';
