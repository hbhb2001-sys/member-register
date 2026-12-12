-- 회원 등록 사이트용 Supabase 설정
-- Supabase 대시보드 > SQL Editor 에 전체를 붙여 넣고 Run 하세요. (한 번만 실행)

-- 1) 회원 테이블
create table if not exists public.members (
  id             uuid primary key default gen_random_uuid(),
  name           text not null,
  phone          text,
  staff          text,
  photo          text,          -- 저장소(member-files) 안의 파일 경로
  contract       text,          -- 저장소(member-files) 안의 파일 경로
  created        date not null default current_date,
  gym_start      date,
  gym_end        date,
  gym_months     int  not null default 0,
  locker_start   date,
  locker_end     date,
  locker_months  int  not null default 0,
  created_at     timestamptz not null default now()
);

-- 2) 행 단위 보안(RLS): 로그인한 직원만 읽기/쓰기 가능, 비로그인(공개 키만)은 아무것도 못 봄
alter table public.members enable row level security;
grant select, insert, update, delete on public.members to authenticated;
revoke all on public.members from anon;

drop policy if exists "staff read"   on public.members;
drop policy if exists "staff insert" on public.members;
drop policy if exists "staff update" on public.members;
drop policy if exists "staff delete" on public.members;

create policy "staff read"   on public.members for select to authenticated using (true);
create policy "staff insert" on public.members for insert to authenticated with check (true);
create policy "staff update" on public.members for update to authenticated using (true) with check (true);
create policy "staff delete" on public.members for delete to authenticated using (true);

-- 3) 사진·계약서 저장소 (비공개 버킷)
insert into storage.buckets (id, name, public)
values ('member-files', 'member-files', false)
on conflict (id) do update set public = false;

drop policy if exists "staff files read"   on storage.objects;
drop policy if exists "staff files insert" on storage.objects;
drop policy if exists "staff files update" on storage.objects;
drop policy if exists "staff files delete" on storage.objects;

create policy "staff files read"   on storage.objects for select to authenticated using (bucket_id = 'member-files');
create policy "staff files insert" on storage.objects for insert to authenticated with check (bucket_id = 'member-files');
create policy "staff files update" on storage.objects for update to authenticated using (bucket_id = 'member-files');
create policy "staff files delete" on storage.objects for delete to authenticated using (bucket_id = 'member-files');

-- 4) 실시간 반영 (다른 기기에서 등록해도 목록이 바로 바뀜)
do $$
begin
  alter publication supabase_realtime add table public.members;
exception when duplicate_object then null;
end $$;
