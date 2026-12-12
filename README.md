# 회원 등록 (Supabase 버전)

헬스장 데스크용 회원 등록 페이지입니다. 회원 정보는 Supabase에 저장되고, 로그인한 직원만 보고 고칠 수 있어요.

## 처음 한 번 설정

1. **테이블·저장소 만들기**: Supabase 대시보드 → SQL Editor → `supabase-setup.sql` 내용을 전부 붙여 넣고 Run.
2. **아무나 가입하지 못하게 막기**: Authentication → Sign In / Providers → Email → "Allow new users to sign up" 끄기.
3. **직원 계정 만들기**: Authentication → Users → Add user → Create new user. 이메일과 비밀번호를 넣고 "Auto Confirm User"를 체크하세요.
4. `index.html`을 브라우저로 열고 그 계정으로 로그인합니다.

## 보안 메모

- `index.html` 안의 공개 키(`sb_publishable_...`)는 브라우저에 노출돼도 되는 키예요.
- **secret 키(`sb_secret_...`)나 service_role 키는 절대 이 파일에 넣지 마세요.**
- 회원 데이터와 사진은 RLS로 보호돼서, 로그인하지 않은 사람은 볼 수 없어요.
