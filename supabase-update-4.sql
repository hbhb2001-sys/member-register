-- JSPT 4차 업데이트: 헬스 이용권 신규 / 재등록 구분
-- Supabase 대시보드 > SQL Editor 에 전체를 붙여 넣고 Run 하세요. 여러 번 실행해도 안전합니다.

alter table public.members add column if not exists reg_type text;
alter table public.members drop constraint if exists members_reg_type_check;
alter table public.members add constraint members_reg_type_check check (reg_type is null or reg_type in ('신규','재등록'));
