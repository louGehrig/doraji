# 선생님 전용 도라지타령 사이트 만들기 안내

학생 기록은 선생님만의 저장 공간(Supabase)에, 사이트는 선생님 GitHub 계정에 올립니다. 동료 선생님 사이트·기록과는 완전히 분리됩니다.

## 1. 저장 공간 만들기 (Supabase, 무료, 약 5분)
1. https://supabase.com 에 가입합니다 (Google·GitHub 계정으로 가능).
2. **New project** → 이름은 `doraji`, Region은 **Northeast Asia (Seoul)**, Database password는 아무거나 정해 따로 적어 둡니다.
3. 왼쪽 메뉴 **SQL Editor** → 새 쿼리 → `supabase-setup.sql` 내용을 모두 붙여 넣습니다.
4. 맨 아래 줄의 `'여기에-비밀번호'` 를 선생님이 쓸 **교사 페이지 비밀번호**로 바꾸고 **Run** 을 누릅니다. "Success" 가 나오면 끝.
5. **Project Settings → API Keys**(또는 상단 **Connect**)에서 두 가지를 복사해 Claude에게 보내 주세요.
   - **Project URL** (https://xxxx.supabase.co)
   - **Publishable key** (sb_publishable_ 로 시작, 공개용이라 보내도 안전)
   - ⚠️ secret / service_role 키는 보내지 마세요.

## 2. 사이트 올리기 (GitHub)
1. https://claude.ai/connect-github 에서 GitHub 계정을 연결합니다 (계정이 없으면 가입).
2. Claude가 저장소를 만들고 파일을 올립니다. 처음엔 비공개로 만들어지므로, 안내에 따라 저장소 Settings에서 **Public** 으로 한 번만 바꿔 주세요. 그러면 Claude가 웹 주소를 켭니다.
3. 주소 예: `https://선생님아이디.github.io/doraji/` (학생용), `.../melodies.html` (가락 확인), `.../teacher.html` (제출 기록 표)

## 알아 두면 좋은 점
- 무료 Supabase는 1주일 넘게 아무도 쓰지 않으면 잠깁니다. 수업 전날 supabase.com 에 로그인해 **Restore project** 를 눌러 주세요.
- 학생 정보는 학년·반·번호·이름과 만든 가락만 저장됩니다. 교사 비밀번호 없이는 목록을 볼 수 없습니다.
- 원작은 동학년 선생님 작품입니다. 고친 점: ③ 전체 노래에서 가사 제거, 학생 가락 확인 페이지 추가.
