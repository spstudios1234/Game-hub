-- Allow character owners and verified purchasers to read private GLB files.
-- Purchases are matched to the exact object path stored on the character row.
drop policy if exists "character model owner or purchaser read" on storage.objects;

create policy "character model owner or purchaser read"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'gamehub-character-models'
  and (
    (storage.foldername(name))[1] = (select auth.uid())::text
    or exists (
      select 1
      from public.gamehub_characters c
      join public.gamehub_character_purchases p on p.character_id = c.id
      where c.model_path = storage.objects.name
        and p.buyer_id = (select auth.uid())
    )
  )
);
