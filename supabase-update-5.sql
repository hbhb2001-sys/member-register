-- JSPT 5차 업데이트: 이용 기간을 합치지 않고 따로 기록 + 재등록 횟수
-- Supabase 대시보드 > SQL Editor 에 전체를 붙여 넣고 Run 하세요. 여러 번 실행해도 안전합니다.

-- 기간 목록 (예: 3개월 → 다음 1개월). [{ "s": 시작일, "e": 종료일, "m": 개월 }]
alter table public.members add column if not exists gym_periods    jsonb;
alter table public.members add column if not exists locker_periods jsonb;
-- 재등록(연장 포함) 횟수
alter table public.members add column if not exists renew_count    int not null default 0;

-- 이미 '재등록'으로 표시된 회원은 1회로 시작
update public.members set renew_count = 1 where reg_type = '재등록' and renew_count = 0;
