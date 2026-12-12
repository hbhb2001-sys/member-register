-- JSPT 2차 업데이트: 결제 기록 + 락카 장부
-- Supabase 대시보드 > SQL Editor 에 전체를 붙여 넣고 Run 하세요.
-- 여러 번 실행해도 안전하고, 기존 회원 데이터는 그대로 남습니다.

-- 1) 결제 기록 (회원 등록·연장, 락카 배정·연장 때 받은 금액)
create table if not exists public.payments (
  id          uuid primary key default gen_random_uuid(),
  member_id   uuid references public.members(id) on delete set null,  -- 회원을 지워도 매출 기록은 남음
  locker_no   int,
  name        text,
  kind        text not null,            -- 예: 회원 등록, 회원 연장, 락카 배정, 락카 연장, 기타
  note        text,
  months      int  not null default 0,
  amount      int  not null default 0 check (amount >= 0),
  paid_on     date not null default current_date,
  staff       text,
  created_at  timestamptz not null default now()
);
create index if not exists payments_member_idx on public.payments(member_id);
create index if not exists payments_paid_on_idx on public.payments(paid_on);

-- 2) 락카 장부 (락카 번호마다 한 줄)
create table if not exists public.lockers (
  locker_no   int primary key check (locker_no > 0),
  name        text,
  reg_date    date,
  months      int,
  start_date  date,
  end_date    date,
  note        text,                     -- 연장 여부 / 메모 (예: 헬스권, 홀딩)
  staff       text,
  amount      int check (amount is null or amount >= 0),
  updated_at  timestamptz not null default now()
);

-- 3) 보안: 로그인한 직원만 읽기/쓰기, 비로그인은 접근 불가
alter table public.payments enable row level security;
alter table public.lockers  enable row level security;
grant select, insert, update, delete on public.payments, public.lockers to authenticated;
revoke all on public.payments, public.lockers from anon;

drop policy if exists "staff all" on public.payments;
drop policy if exists "staff all" on public.lockers;
create policy "staff all" on public.payments for all to authenticated using (true) with check (true);
create policy "staff all" on public.lockers  for all to authenticated using (true) with check (true);

-- 4) 실시간 반영
do $$ begin alter publication supabase_realtime add table public.payments; exception when duplicate_object then null; end $$;
do $$ begin alter publication supabase_realtime add table public.lockers;  exception when duplicate_object then null; end $$;
