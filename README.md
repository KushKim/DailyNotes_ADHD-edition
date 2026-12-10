# Daily Notes 2.0 — My External Brain

ADHD 친화적 기록·실행 보조 웹앱. 정리를 강요하지 않고 빠른 캡처, 인박스, 단일 집중 작업, 작은 다음 행동, 재시작 흐름을 제공합니다.

## 주요 기능
- 이메일/비밀번호 로그인 및 회원가입 (Supabase Auth)
- 빠른 메모 캡처: 제목/태그 없이 인박스에 바로 저장 (`Q` 단축키)
- 인박스: 나중에 할 일로 변환, 메모로 열기, 보관
- 할 일: 다음 행동, 중요도, 예정일, 상태 관리
- 한 번에 하나의 작업만 진행 상태로 설정 (기존 진행 작업은 자동으로 잠시 멈춤)
- 오늘의 할 일 최대 3개 강조
- 중단한 작업 다시 시작
- 날짜별 메모, Markdown 분할 편집/미리보기, 자동 저장
- 메모 고정/보관/삭제, 통합 검색
- 사용자별 데이터 RLS

## Supabase 설정
1. Supabase 프로젝트 생성 또는 기존 Daily Notes v1 프로젝트 사용.
2. SQL Editor에서 `supabase.sql` 전체 실행. 기존 `notes` 테이블이 있으면 컬럼을 추가하고 `tasks` 테이블을 새로 만듭니다.
3. Project Settings → API에서 Project URL과 anon/public key(Publishable key)를 복사.
4. `config.js`에 입력. `service_role` 또는 secret key는 절대 프론트엔드에 넣지 마세요.
5. Authentication → URL Configuration에 GitHub Pages 주소를 Site URL 및 Redirect URLs로 등록.
6. Authentication 이메일 확인 설정에 따라 회원가입 후 이메일 인증을 완료하세요.

## GitHub Pages 배포
1. 새 저장소 또는 기존 Daily Notes 저장소의 루트에 `index.html`, `styles.css`, `app.js`, `config.js`, `supabase.sql`, `README.md` 업로드.
2. Settings → Pages → Deploy from a branch → `main` / `/ (root)` 선택.
3. `config.js`에 실제 Supabase URL과 anon/public key를 넣은 뒤 배포.

## 데이터 모델
- `notes`: 기존 v1 메모 호환. `is_inbox`, `is_pinned`, `archived_at` 컬럼 추가.
- `tasks`: 할 일, 다음 행동, 상태(todo/doing/done/paused), 중요도, 예정일, 오늘 표시, 재시작 관련 시간 정보.
- RLS: `auth.uid() = user_id` 조건으로 각 사용자의 데이터만 접근.

## UX 설계 원칙
- 캡처 시 분류/제목 입력을 요구하지 않음.
- 홈에서는 중요한 작업 최대 3개와 진행 중인 한 작업을 강조.
- 작업 시작 시 기존 진행 작업은 확인 후 paused로 전환.
- 다음 행동은 작고 구체적인 행동으로 안내.
- Streak, 연속 사용 점수, 죄책감을 유발하는 경고는 사용하지 않음.

## 참고
- Markdown 미리보기는 Marked + DOMPurify CDN 사용.
- 자동 저장은 마지막 입력 후 약 800ms 뒤 실행하며 실패 시 브라우저 localStorage에 임시 보관.
- 이 버전의 임시 보관은 동일 브라우저/프로필 안에서만 유지됩니다. 다른 기기 동기화는 서버 저장 성공 후 가능합니다.
- 집중 타이머, 푸시 알림, 음성 입력은 다음 단계 기능으로 남겨두었습니다.
