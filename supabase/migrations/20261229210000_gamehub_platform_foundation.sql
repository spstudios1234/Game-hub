create table if not exists public.gamehub_profiles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 username text unique not null check (username ~ '^[a-z0-9_]{3,20}$'),
 display_name text not null default 'Player' check (char_length(display_name) between 1 and 40),
 bio text not null default '' check (char_length(bio)<=180),
 avatar jsonb not null default '{"style":"block","color":"#536dfe","accessory":"none"}'::jsonb,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.gamehub_games (
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade,
 title text not null check (char_length(title) between 1 and 80), description text not null default '' check (char_length(description)<=1000),
 category text not null default 'Adventure', thumbnail_url text, scene jsonb not null default '{"objects":[]}'::jsonb,
 visibility text not null default 'public' check (visibility in ('public','private')), plays bigint not null default 0,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.gamehub_friendships (
 id uuid primary key default gen_random_uuid(), requester_id uuid not null references auth.users(id) on delete cascade,
 recipient_id uuid not null references auth.users(id) on delete cascade,
 status text not null default 'pending' check (status in ('pending','accepted','declined')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint gamehub_no_self_friend check (requester_id<>recipient_id), constraint gamehub_friend_pair unique(requester_id,recipient_id)
);
create table if not exists public.gamehub_game_likes (
 game_id uuid not null references public.gamehub_games(id) on delete cascade, user_id uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(game_id,user_id)
);
create table if not exists public.gamehub_favorites (
 game_id uuid not null references public.gamehub_games(id) on delete cascade, user_id uuid not null references auth.users(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(game_id,user_id)
);
create table if not exists public.gamehub_reports (
 id uuid primary key default gen_random_uuid(), reporter_id uuid not null references auth.users(id) on delete cascade,
 game_id uuid references public.gamehub_games(id) on delete cascade, reported_user_id uuid references auth.users(id) on delete cascade,
 reason text not null check (char_length(reason) between 3 and 80), details text not null default '' check (char_length(details)<=1000),
 created_at timestamptz not null default now()
);
create index if not exists gamehub_games_public_idx on public.gamehub_games(visibility,updated_at desc);
create index if not exists gamehub_friendships_recipient_idx on public.gamehub_friendships(recipient_id,status);
alter table public.gamehub_profiles enable row level security;
alter table public.gamehub_games enable row level security;
alter table public.gamehub_friendships enable row level security;
alter table public.gamehub_game_likes enable row level security;
alter table public.gamehub_favorites enable row level security;
alter table public.gamehub_reports enable row level security;
drop policy if exists "GameHub profiles visible to signed in users" on public.gamehub_profiles;
create policy "GameHub profiles visible to signed in users" on public.gamehub_profiles for select to authenticated using (true);
drop policy if exists "Users manage own GameHub profile" on public.gamehub_profiles;
create policy "Users manage own GameHub profile" on public.gamehub_profiles for all to authenticated using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "Public games readable" on public.gamehub_games;
create policy "Public games readable" on public.gamehub_games for select to anon,authenticated using (visibility='public' or auth.uid()=owner_id);
drop policy if exists "Creators insert own games" on public.gamehub_games;
create policy "Creators insert own games" on public.gamehub_games for insert to authenticated with check (auth.uid()=owner_id);
drop policy if exists "Creators update own games" on public.gamehub_games;
create policy "Creators update own games" on public.gamehub_games for update to authenticated using (auth.uid()=owner_id) with check (auth.uid()=owner_id);
drop policy if exists "Creators delete own games" on public.gamehub_games;
create policy "Creators delete own games" on public.gamehub_games for delete to authenticated using (auth.uid()=owner_id);
drop policy if exists "Users read their friend requests" on public.gamehub_friendships;
create policy "Users read their friend requests" on public.gamehub_friendships for select to authenticated using (auth.uid()=requester_id or auth.uid()=recipient_id);
drop policy if exists "Users send friend requests" on public.gamehub_friendships;
create policy "Users send friend requests" on public.gamehub_friendships for insert to authenticated with check (auth.uid()=requester_id and status='pending');
drop policy if exists "Recipients respond to friend requests" on public.gamehub_friendships;
create policy "Recipients respond to friend requests" on public.gamehub_friendships for update to authenticated using (auth.uid()=recipient_id) with check (auth.uid()=recipient_id and status in ('accepted','declined'));
drop policy if exists "Users remove own friendships" on public.gamehub_friendships;
create policy "Users remove own friendships" on public.gamehub_friendships for delete to authenticated using (auth.uid()=requester_id or auth.uid()=recipient_id);
drop policy if exists "Like counts visible" on public.gamehub_game_likes;
create policy "Like counts visible" on public.gamehub_game_likes for select to anon,authenticated using (true);
drop policy if exists "Users manage own likes" on public.gamehub_game_likes;
create policy "Users manage own likes" on public.gamehub_game_likes for all to authenticated using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "Users read own favorites" on public.gamehub_favorites;
create policy "Users read own favorites" on public.gamehub_favorites for select to authenticated using (auth.uid()=user_id);
drop policy if exists "Users manage own favorites" on public.gamehub_favorites;
create policy "Users manage own favorites" on public.gamehub_favorites for all to authenticated using (auth.uid()=user_id) with check (auth.uid()=user_id);
drop policy if exists "Users submit reports" on public.gamehub_reports;
create policy "Users submit reports" on public.gamehub_reports for insert to authenticated with check (auth.uid()=reporter_id);
drop policy if exists "Users view own reports" on public.gamehub_reports;
create policy "Users view own reports" on public.gamehub_reports for select to authenticated using (auth.uid()=reporter_id);
