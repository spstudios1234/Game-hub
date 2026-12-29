# Game Hub

Game Hub is a community game platform prototype with a built-in browser 3D Studio. It is designed as an original Roblox-inspired platform, not a Roblox clone.

## Platform features in this first foundation
- Supabase email/password sign-in and player profiles
- Public game discovery with search and categories
- Creator publishing of the current 3D Studio scene
- Public/private game visibility and creator game management
- Play published scene projects in the existing Game Hub Runner
- Player username, display name and bio
- Starter avatar customisation (colour, style and accessory selection)
- Friend search, friend requests and accept/decline
- Game likes, favourites and play-count tracking
- Row Level Security policies for player data, games, likes, favourites, friendships and reports

## 3D Studio
The original Three.js editor and local Game Runner remain in `index.html`. Use the **Open 3D Studio** action from the platform to switch to the editor, then use the **Game Hub** return control to go back.

## Setup
1. Configure the Supabase project URL and publishable key in `platform.js` (the current project is already configured).
2. Apply the SQL migrations in `supabase/migrations` to the same Supabase project. The Game Hub platform foundation migration has already been applied to the connected project.
3. Enable GitHub Pages: Repository Settings → Pages → Deploy from a branch → `main` → `/ (root)`.

## Current limitations
This is an early platform foundation. It does **not** yet provide full Roblox-scale services: live multiplayer game servers, real-time chat, voice chat, a paid marketplace/currency, 3D avatar asset marketplace, full group/event systems, automated moderation, or cloud game streaming. The current published game format is a Game Hub scene JSON project and the built-in runner. The separate cloud-gaming experiments are not required for this platform foundation.

## Repository files
- `index.html` — existing 3D Studio, Runner, and platform entry point
- `platform.css` — platform interface styles
- `platform.js` — platform navigation, auth, publishing, discovery, profile, avatar and friends
- `supabase/migrations/` — database schema and security policies
