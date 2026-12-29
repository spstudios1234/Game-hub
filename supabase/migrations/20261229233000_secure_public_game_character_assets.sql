-- Keep the model bucket private. A public game may expose a model only when
-- its publisher owns the asset or has purchased that exact character.
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to anon, authenticated;

create or replace function private.gamehub_public_game_uses_character_model(p_model_path text)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public
as $function$
  select exists (
    select 1
    from public.gamehub_games g
    where g.visibility = 'public'
      and g.scene @> jsonb_build_object(
        'objects',
        jsonb_build_array(jsonb_build_object('assetPath', p_model_path))
      )
      and (
        split_part(p_model_path, '/', 1) = g.owner_id::text
        or exists (
          select 1
          from public.gamehub_characters c
          join public.gamehub_character_purchases p on p.character_id = c.id
          where c.model_path = p_model_path
            and p.buyer_id = g.owner_id
        )
      )
  );
$function$;

revoke all on function private.gamehub_public_game_uses_character_model(text) from public;
grant execute on function private.gamehub_public_game_uses_character_model(text) to anon, authenticated;

drop policy if exists "public games can load referenced character models" on storage.objects;
create policy "public games can load authorized character models"
on storage.objects
for select
to anon, authenticated
using (
  bucket_id = 'gamehub-character-models'
  and private.gamehub_public_game_uses_character_model(name)
);
