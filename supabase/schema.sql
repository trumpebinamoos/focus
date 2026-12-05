-- FOCUS app: one row per user holding the whole app state (JSON).
-- Paste this whole file into Supabase > SQL Editor > New query, then press Run.

create table if not exists public.focus_state (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  data       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.focus_state enable row level security;

drop policy if exists "focus_state_select_own" on public.focus_state;
drop policy if exists "focus_state_insert_own" on public.focus_state;
drop policy if exists "focus_state_update_own" on public.focus_state;
drop policy if exists "focus_state_delete_own" on public.focus_state;

create policy "focus_state_select_own" on public.focus_state
  for select to authenticated using ((select auth.uid()) = user_id);
create policy "focus_state_insert_own" on public.focus_state
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "focus_state_update_own" on public.focus_state
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "focus_state_delete_own" on public.focus_state
  for delete to authenticated using ((select auth.uid()) = user_id);

revoke all on public.focus_state from anon;
grant select, insert, update, delete on public.focus_state to authenticated;
