-- JSPT 6차 업데이트: 만료 회원 TM(연락) 체크
-- Supabase 대시보드 > SQL Editor 에 전체를 붙여 넣고 Run 하세요. 여러 번 실행해도 안전합니다.

alter table public.members add column if not exists tm_at timestamptz; -- 연락한 날짜·시간 (비어 있으면 아직 연락 안 함)
alter table public.members add column if not exists tm_by text;        -- 연락한 직원
