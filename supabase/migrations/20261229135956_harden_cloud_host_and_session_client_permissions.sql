-- Cloud gaming control-plane hardening.
-- Browser clients may request and read their own sessions, but cannot
-- assign hosts, change lifecycle state, or write signaling payloads directly.
alter table public.cloud_game_hosts enable row level security;
alter table public.cloud_game_sessions enable row level security;

-- Host registry is backend-managed only. Keep owner-scoped read access.
drop policy if exists "Hosts can create own host" on public.cloud_game_hosts;
drop policy if exists "Hosts can delete own host" on public.cloud_game_hosts;
drop policy if exists "Hosts can update own host" on public.cloud_game_hosts;

revoke all on table public.cloud_game_hosts from anon, authenticated;
grant select on table public.cloud_game_hosts to authenticated;

-- Session lifecycle/signaling is backend-managed. Players can only create
-- a fresh queued request and read sessions they own or are assigned to.
drop policy if exists "Players and assigned hosts can update sessions" on public.cloud_game_sessions;
drop policy if exists "Players can create own sessions" on public.cloud_game_sessions;

revoke all on table public.cloud_game_sessions from anon, authenticated;
grant select, insert on table public.cloud_game_sessions to authenticated;

create policy "Players can create queued own sessions"
on public.cloud_game_sessions
for insert
to authenticated
with check (
  (select auth.uid()) = user_id
  and host_user_id is null
  and status = 'queued'
  and client_offer is null
  and host_answer is null
  and client_ice = '[]'::jsonb
  and host_ice = '[]'::jsonb
  and error_message is null
);
