alter table public.gamehub_characters add column if not exists model_path text;
alter table public.gamehub_characters add column if not exists model_url text;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('gamehub-character-models','gamehub-character-models',true,52428800,array['model/gltf-binary','application/octet-stream'])
on conflict(id) do update set public=true,file_size_limit=52428800,allowed_mime_types=array['model/gltf-binary','application/octet-stream'];
drop policy if exists "character models public read" on storage.objects;
create policy "character models public read" on storage.objects for select using(bucket_id='gamehub-character-models');
drop policy if exists "users upload own character models" on storage.objects;
create policy "users upload own character models" on storage.objects for insert to authenticated with check(bucket_id='gamehub-character-models' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists "users update own character models" on storage.objects;
create policy "users update own character models" on storage.objects for update to authenticated using(bucket_id='gamehub-character-models' and (storage.foldername(name))[1]=auth.uid()::text) with check(bucket_id='gamehub-character-models' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists "users delete own character models" on storage.objects;
create policy "users delete own character models" on storage.objects for delete to authenticated using(bucket_id='gamehub-character-models' and (storage.foldername(name))[1]=auth.uid()::text);