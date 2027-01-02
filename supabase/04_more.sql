-- Run once, after 03_portal.sql
alter table public.items drop constraint items_section_check;
alter table public.items add constraint items_section_check check (section in ('live','schedule','assignments','assessments','classwork','materials','announcements','videos','free','certificate'));
alter table public.items add column due date;
create table public.payments(id bigint generated always as identity primary key, user_id uuid not null references auth.users on delete cascade, paid_on date not null default current_date, amount numeric not null, type text not null default 'payment', reference text, note text);
create table public.completions(user_id uuid not null default auth.uid() references auth.users on delete cascade, item_id bigint not null references public.items on delete cascade, primary key(user_id,item_id));
alter table public.payments enable row level security;
alter table public.completions enable row level security;
grant select on public.payments, public.completions to authenticated;
grant insert on public.completions to authenticated;
create policy "own payments" on public.payments for select to authenticated using (user_id=auth.uid() or public.is_admin());
create policy "own completions" on public.completions for select to authenticated using (user_id=auth.uid() or public.is_admin());
create policy "mark done" on public.completions for insert to authenticated with check (user_id=auth.uid());
