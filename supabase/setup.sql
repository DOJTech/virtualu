-- Run once in Supabase > SQL Editor
create table public.admins(user_id uuid primary key references auth.users on delete cascade);
create table public.settings(key text primary key, value text not null default '');
create table public.submissions(id bigint generated always as identity primary key, kind text not null check (length(kind)<50), data jsonb not null check (length(data::text)<8000), created_at timestamptz not null default now());
alter table public.admins enable row level security;
alter table public.settings enable row level security;
alter table public.submissions enable row level security;
create function public.is_admin() returns boolean language sql security definer set search_path='' as $$ select exists(select 1 from public.admins where user_id=auth.uid()) $$;
grant select on public.settings to anon, authenticated;
grant insert, update on public.settings to authenticated;
grant insert on public.submissions to anon, authenticated;
grant select on public.submissions to authenticated;
create policy "read settings" on public.settings for select using (true);
create policy "admin adds settings" on public.settings for insert to authenticated with check (public.is_admin());
create policy "admin edits settings" on public.settings for update to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "anyone submits" on public.submissions for insert with check (true);
create policy "admin reads" on public.submissions for select to authenticated using (public.is_admin());
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('media','media',true,5242880,array['image/jpeg','image/png','image/webp']);
create policy "admin uploads" on storage.objects for insert to authenticated with check (bucket_id='media' and public.is_admin());

-- AFTER creating your admin user in Authentication > Users, run this with your email:
-- insert into public.admins select id from auth.users where email='YOUR_ADMIN_EMAIL';
