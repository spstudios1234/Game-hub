-- Trusted backend RPCs for cloud host registration, heartbeat, and atomic queue claims.
-- These functions are executable only with the Supabase service_role key.
create or replace function public.register_cloud_game_host(
  p_host_user_id uuid,
  p_display_name text default 'Game Hub GPU Host',
  p_runtime_capabilities jsonb default '[]'::jsonb
)
returns uuid
language plpgsql
security definer
set search_path = public, auth
as $$
declare v_host_id uuid;
begin
  if auth.role() <> 'service_role' then
    raise exception 'service role required' using errcode = '42501';
  end if;
  if p_host_user_id is null then
    raise exception 'host user id required' using errcode = '22023';
  end if;
  if jsonb_typeof(coalesce(p_runtime_capabilities, '[]'::jsonb)) <> 'array' then
    raise exception 'runtime_capabilities must be a JSON array' using errcode = '22023';
  end if;
  insert into public.cloud_game_hosts(user_id, display_name, status, runtime_capabilities, last_heartbeat_at, updated_at)
  values (p_host_user_id, left(coalesce(nullif(trim(p_display_name), ''), 'Game Hub GPU Host'), 80),
          'online', coalesce(p_runtime_capabilities, '[]'::jsonb), now(), now())
  on conflict (user_id) do update
    set display_name = excluded.display_name,
        status = 'online',
        runtime_capabilities = excluded.runtime_capabilities,
        last_heartbeat_at = now(),
        updated_at = now()
  returning id into v_host_id;
  return v_host_id;
end;
$$;

create or replace function public.heartbeat_cloud_game_host(
  p_host_user_id uuid,
  p_runtime_capabilities jsonb default null
)
returns boolean
language plpgsql
security definer
set search_path = public, auth
as $$
declare v_updated integer;
begin
  if auth.role() <> 'service_role' then
    raise exception 'service role required' using errcode = '42501';
  end if;
  update public.cloud_game_hosts
     set status = case when status = 'busy' then 'busy' else 'online' end,
         runtime_capabilities = coalesce(p_runtime_capabilities, runtime_capabilities),
         last_heartbeat_at = now(),
         updated_at = now()
   where user_id = p_host_user_id;
  get diagnostics v_updated = row_count;
  return v_updated = 1;
end;
$$;

create or replace function public.claim_cloud_game_session(p_host_user_id uuid)
returns table(session_id uuid, game_id uuid, game_title text)
language plpgsql
security definer
set search_path = public, auth
as $$
begin
  if auth.role() <> 'service_role' then
    raise exception 'service role required' using errcode = '42501';
  end if;
  if not exists (
    select 1 from public.cloud_game_hosts h
     where h.user_id = p_host_user_id
       and h.status in ('online', 'busy')
       and h.last_heartbeat_at > now() - interval '90 seconds'
  ) then
    raise exception 'host is not registered or heartbeat is stale' using errcode = '42501';
  end if;

  return query
  with next_job as (
    select s.id
      from public.cloud_game_sessions s
     where s.status = 'queued'
       and s.expires_at > now()
       and s.host_user_id is null
     order by s.created_at asc
     for update skip locked
     limit 1
  )
  update public.cloud_game_sessions s
     set host_user_id = p_host_user_id,
         status = 'starting',
         updated_at = now()
    from next_job n
   where s.id = n.id
  returning s.id, s.game_id, s.game_title;
end;
$$;

revoke all on function public.register_cloud_game_host(uuid, text, jsonb) from public, anon, authenticated;
revoke all on function public.heartbeat_cloud_game_host(uuid, jsonb) from public, anon, authenticated;
revoke all on function public.claim_cloud_game_session(uuid) from public, anon, authenticated;
grant execute on function public.register_cloud_game_host(uuid, text, jsonb) to service_role;
grant execute on function public.heartbeat_cloud_game_host(uuid, jsonb) to service_role;
grant execute on function public.claim_cloud_game_session(uuid) to service_role;
