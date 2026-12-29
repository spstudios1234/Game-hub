-- Let players load private character GLBs only when a public Game Hub scene references them.
create policy "public games can load referenced character models"
on storage.objects
for select
to anon, authenticated
using (
  bucket_id = 'gamehub-character-models'
  and exists (
    select 1
    from public.gamehub_games g
    where g.visibility = 'public'
      and g.scene @> jsonb_build_object(
        'objects',
        jsonb_build_array(jsonb_build_object('assetPath', storage.objects.name))
      )
  )
);
