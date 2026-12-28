-- Run after setup.sql
create table public.testimonials(id bigint generated always as identity primary key, name text not null, role text not null default '', quote text not null unique, published boolean not null default true, created_at timestamptz not null default now());
alter table public.testimonials enable row level security;
grant select on public.testimonials to anon, authenticated;
grant insert, delete on public.testimonials to authenticated;
create policy "read published" on public.testimonials for select using (published or public.is_admin());
create policy "admin adds" on public.testimonials for insert to authenticated with check (public.is_admin());
create policy "admin removes" on public.testimonials for delete to authenticated using (public.is_admin());
-- forms now go through the spam-checked function only
drop policy "anyone submits" on public.submissions;
revoke insert on public.submissions from anon, authenticated;
grant select, insert on public.submissions to service_role;
grant select on public.settings to service_role;
create table public.chat_hits(id bigint generated always as identity primary key, ip text not null, at timestamptz not null default now());
alter table public.chat_hits enable row level security;
grant select, insert on public.chat_hits to service_role;
insert into public.settings(key,value) values ('whatsapp','+2349048440878'),('instagram','virtualu.academy'),('email','virtual.uworld@gmail.com') on conflict (key) do update set value=excluded.value;
