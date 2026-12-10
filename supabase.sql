-- Daily Notes 2.0 schema. Supabase SQL Editor에서 전체 실행하세요.
create extension if not exists pgcrypto;

-- 기존 v1 notes 테이블을 유지하면서 필요한 필드를 추가합니다.
create table if not exists public.notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default '',
  content text not null default '',
  note_date date not null default (timezone('Asia/Seoul', now())::date),
  tags text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.notes add column if not exists is_inbox boolean not null default false;
alter table public.notes add column if not exists is_pinned boolean not null default false;
alter table public.notes add column if not exists archived_at timestamptz;
create index if not exists notes_user_date_idx on public.notes(user_id,note_date desc);
create index if not exists notes_user_updated_idx on public.notes(user_id,updated_at desc);
create index if not exists notes_user_inbox_idx on public.notes(user_id,is_inbox,created_at desc);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  details text not null default '',
  next_action text not null default '',
  status text not null default 'todo' check(status in ('todo','doing','done','paused')),
  priority text not null default 'normal' check(priority in ('low','normal','high')),
  scheduled_date date,
  due_date date,
  is_today boolean not null default false,
  started_at timestamptz,
  completed_at timestamptz,
  last_activity_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists tasks_user_status_idx on public.tasks(user_id,status,updated_at desc);
create index if not exists tasks_user_schedule_idx on public.tasks(user_id,scheduled_date,status);
create index if not exists tasks_user_today_idx on public.tasks(user_id,is_today,status);

alter table public.notes enable row level security;
alter table public.tasks enable row level security;
drop policy if exists "notes_select_own" on public.notes;
create policy "notes_select_own" on public.notes for select using(auth.uid()=user_id);
drop policy if exists "notes_insert_own" on public.notes;
create policy "notes_insert_own" on public.notes for insert with check(auth.uid()=user_id);
drop policy if exists "notes_update_own" on public.notes;
create policy "notes_update_own" on public.notes for update using(auth.uid()=user_id) with check(auth.uid()=user_id);
drop policy if exists "notes_delete_own" on public.notes;
create policy "notes_delete_own" on public.notes for delete using(auth.uid()=user_id);
drop policy if exists "tasks_select_own" on public.tasks;
create policy "tasks_select_own" on public.tasks for select using(auth.uid()=user_id);
drop policy if exists "tasks_insert_own" on public.tasks;
create policy "tasks_insert_own" on public.tasks for insert with check(auth.uid()=user_id);
drop policy if exists "tasks_update_own" on public.tasks;
create policy "tasks_update_own" on public.tasks for update using(auth.uid()=user_id) with check(auth.uid()=user_id);
drop policy if exists "tasks_delete_own" on public.tasks;
create policy "tasks_delete_own" on public.tasks for delete using(auth.uid()=user_id);

-- 기존 v1 메모는 인박스에서 숨기지 않고 날짜별 메모로 유지합니다.
-- 사용자의 데이터는 RLS로 본인 계정에만 노출됩니다.
-- 앱은 한 번에 한 작업만 'doing' 상태로 두도록 UI에서 제어합니다.
