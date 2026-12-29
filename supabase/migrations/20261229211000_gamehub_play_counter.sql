create or replace function public.gamehub_increment_play(p_game_id uuid)
returns void language sql security definer set search_path=public
as $$ update public.gamehub_games set plays=plays+1 where id=p_game_id and visibility='public'; $$;
revoke all on function public.gamehub_increment_play(uuid) from public;
grant execute on function public.gamehub_increment_play(uuid) to anon, authenticated;