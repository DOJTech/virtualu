-- Run once, after 04_more.sql
create table public.courses(slug text primary key, name text not null, outline text not null default '', classroom_url text not null default '', community_url text not null default '');
create table public.codes(code text primary key default upper(substr(md5(gen_random_uuid()::text),1,10)), course text not null references public.courses, email text not null, name text not null, active boolean not null default true, used_by uuid references auth.users on delete set null, created_at timestamptz not null default now());
alter table public.courses enable row level security; alter table public.codes enable row level security;
grant select,insert,update on public.courses, public.codes to authenticated;
create policy "admin courses" on public.courses for all to authenticated using (public.is_admin()) with check (public.is_admin());
create policy "admin codes" on public.codes for all to authenticated using (public.is_admin()) with check (public.is_admin());
insert into public.courses(slug,name,outline) values ('video-editing','Video Editing','Video editing foundations
Cutting and storytelling
Sound and music
Colour correction
Text and motion graphics
Short videos for social media
Client projects
Portfolio showreel'),('graphic-design','Graphic Design','Design principles
Colour
Typography
Layout
Image editing
Brand identity
Social and print design
Portfolio'),('course-3','Course 3',''),('course-4','Course 4',''),('course-5','Course 5',''),('course-6','Course 6','');
create function public.redeem(p_code text) returns void language plpgsql security definer set search_path='' as $$
declare c public.codes;
begin
  select * into c from public.codes where code=upper(trim(p_code)) and active and lower(email)=lower(auth.jwt()->>'email') and (used_by is null or used_by=auth.uid()) for update;
  if not found then raise exception 'That code is not valid for this email.'; end if;
  update public.codes set used_by=auth.uid() where code=c.code;
  insert into public.students(user_id,name,course) select auth.uid(), c.name, name from public.courses where slug=c.course on conflict (user_id) do update set course=excluded.course;
end $$;
create function public.my_courses() returns table(student text, course text, outline text, classroom_url text, community_url text) language sql security definer set search_path='' as $$
  select c.name, k.name, k.outline, k.classroom_url, k.community_url from public.codes c join public.courses k on k.slug=c.course where c.used_by=auth.uid() and c.active $$;
revoke execute on function public.redeem(text), public.my_courses() from public, anon;
grant execute on function public.redeem(text), public.my_courses() to authenticated;
drop policy "students read" on public.items;
create policy "students read" on public.items for select to authenticated using (public.is_admin() or exists(select 1 from public.students s where s.user_id=auth.uid() and (items.course is null or items.course=s.course)));
alter table public.testimonials add column photo text not null default '';
update public.settings set value='+2347072090139' where key='whatsapp';
