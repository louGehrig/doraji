-- 나만의 도라지타령 · 선생님 전용 저장 공간 설정
-- Supabase 대시보드 > SQL Editor 에 이 내용을 모두 붙여 넣고 Run 을 누르세요.
-- 맨 아래 '교사 비밀번호' 한 줄만 원하는 비밀번호로 바꾸면 됩니다.

-- 1) 학생 제출 기록 (학년·반·번호마다 한 줄, 다시 내면 덮어씀)
create table if not exists public.doraji_submissions (
  grade        int  not null check (grade between 1 and 6),
  class_no     int  not null check (class_no between 1 and 30),
  student_no   int  not null check (student_no between 1 and 40),
  name         text not null check (char_length(name) between 1 and 20),
  melody       text not null check (char_length(melody) <= 80),
  all_filled   boolean not null default false,
  step_rule    boolean not null default false,
  perform      text check (char_length(perform) <= 10),
  submitted_at timestamptz not null default now(),
  primary key (grade, class_no, student_no)
);

-- 2) 교사 비밀번호 (해시로만 저장)
create table if not exists public.doraji_settings (
  id int primary key default 1 check (id = 1),
  teacher_pw_hash text not null
);

-- 표는 바깥에서 직접 읽거나 쓸 수 없게 잠금. 아래 함수로만 드나듦
alter table public.doraji_submissions enable row level security;
alter table public.doraji_settings    enable row level security;
revoke all on public.doraji_submissions from anon, authenticated;
revoke all on public.doraji_settings    from anon, authenticated;

create or replace function public.doraji_hash(p text) returns text
language sql immutable set search_path = public, pg_catalog as $$
  select encode(sha256(convert_to('doraji:' || coalesce(p,''), 'UTF8')), 'hex')
$$;

-- 3) 학생: 제출하기
create or replace function public.doraji_submit(
  p_grade int, p_class int, p_no int, p_name text, p_melody text,
  p_all_filled boolean, p_step_rule boolean, p_perform text)
returns void language sql security definer set search_path = public, pg_catalog as $$
  insert into doraji_submissions as s
    (grade, class_no, student_no, name, melody, all_filled, step_rule, perform, submitted_at)
  values (p_grade, p_class, p_no, left(trim(p_name),20), p_melody, p_all_filled, p_step_rule, p_perform, now())
  on conflict (grade, class_no, student_no) do update
    set name = excluded.name, melody = excluded.melody, all_filled = excluded.all_filled,
        step_rule = excluded.step_rule, perform = excluded.perform, submitted_at = now();
$$;

-- 4) 학생: 내가 제출한 가락 불러오기 (학년·반·번호·이름이 모두 맞을 때만)
create or replace function public.doraji_get(p_grade int, p_class int, p_no int, p_name text)
returns table (melody text, perform text)
language sql security definer stable set search_path = public, pg_catalog as $$
  select s.melody, s.perform from doraji_submissions s
  where s.grade = p_grade and s.class_no = p_class and s.student_no = p_no
    and s.name = left(trim(p_name),20);
$$;

-- 5) 교사: 반 기록 보기 (비밀번호 확인)
create or replace function public.doraji_list(p_password text, p_grade int, p_class int)
returns table (student_no int, name text, melody text, all_filled boolean, step_rule boolean, perform text, submitted_at timestamptz)
language plpgsql security definer stable set search_path = public, pg_catalog as $$
begin
  if not exists (select 1 from doraji_settings where id = 1 and teacher_pw_hash = doraji_hash(p_password)) then
    raise exception 'wrong password';
  end if;
  return query
    select s.student_no, s.name, s.melody, s.all_filled, s.step_rule, s.perform, s.submitted_at
    from doraji_submissions s
    where s.grade = p_grade and s.class_no = p_class
    order by s.student_no;
end $$;

revoke all on function public.doraji_hash(text) from public, anon, authenticated;
revoke all on function public.doraji_submit(int,int,int,text,text,boolean,boolean,text) from public;
revoke all on function public.doraji_get(int,int,int,text) from public;
revoke all on function public.doraji_list(text,int,int) from public;
grant execute on function public.doraji_submit(int,int,int,text,text,boolean,boolean,text) to anon, authenticated;
grant execute on function public.doraji_get(int,int,int,text) to anon, authenticated;
grant execute on function public.doraji_list(text,int,int) to anon, authenticated;

-- 6) 교사 비밀번호 정하기: 따옴표 안의 글자를 원하는 비밀번호로 바꾸세요.
--    나중에 바꾸고 싶으면 이 줄만 다시 실행하면 됩니다.
insert into public.doraji_settings (id, teacher_pw_hash) values (1, public.doraji_hash('여기에-비밀번호'))
on conflict (id) do update set teacher_pw_hash = excluded.teacher_pw_hash;

-- 7) 사이트가 새 함수를 바로 알아보도록 새로고침
notify pgrst, 'reload schema';
