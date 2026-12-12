-- JSPT 3차 업데이트: 결제 방법(현금/카드) + 회원과 락카 번호 연결
-- Supabase 대시보드 > SQL Editor 에 전체를 붙여 넣고 Run 하세요. 여러 번 실행해도 안전합니다.

alter table public.payments add column if not exists method text;
alter table public.payments drop constraint if exists payments_method_check;
alter table public.payments add constraint payments_method_check check (method is null or method in ('현금','카드'));

alter table public.members add column if not exists locker_no int;
