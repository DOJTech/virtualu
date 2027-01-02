-- Run once, after setup.sql and 02_update.sql
create table public.students(user_id uuid primary key references auth.users on delete cascade, name text not null, course text not null default 'Graphic Design', batch text not null default 'Not batched yet', campus text not null default 'Online', fee_total numeric not null default 0, fee_paid numeric not null default 0);
create table public.items(id bigint generated always as identity primary key, section text not null check (section in ('live','schedule','assignments','assessments','announcements','videos','free','certificate')), course text, title text not null, body text not null default '', link text);
create table public.tickets(id bigint generated always as identity primary key, user_id uuid not null default auth.uid() references auth.users on delete cascade, kind text not null check (kind in ('ticket','project')), title text not null check (length(title)<200), body text not null check (length(body)<4000), created_at timestamptz not null default now());
alter table public.students enable row level security;
alter table public.items enable row level security;
alter table public.tickets enable row level security;
grant select on public.students, public.items, public.tickets to authenticated;
grant insert on public.tickets to authenticated;
create policy "own record" on public.students for select to authenticated using (user_id=auth.uid() or public.is_admin());
create policy "students read" on public.items for select to authenticated using (course is null or public.is_admin() or exists(select 1 from public.students s where s.user_id=auth.uid() and s.course=items.course));
create policy "own tickets" on public.tickets for select to authenticated using (user_id=auth.uid() or public.is_admin());
create policy "send tickets" on public.tickets for insert to authenticated with check (user_id=auth.uid());
