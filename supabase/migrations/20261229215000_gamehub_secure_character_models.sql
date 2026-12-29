update storage.buckets set public=false where id='gamehub-character-models';
drop policy if exists "character models public read" on storage.objects;
drop policy if exists "character model owner or purchaser read" on storage.objects;
create policy "character model owner or purchaser read" on storage.objects for select to authenticated using (
 bucket_id='gamehub-character-models' and (
  (storage.foldername(name))[1]=auth.uid()::text
  or exists (
   select 1 from public.gamehub_characters c
   join public.gamehub_character_purchases p on p.character_id=c.id
   where c.model_path=name and p.buyer_id=auth.uid()
  )
 )
);