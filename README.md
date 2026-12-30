# Game Hub

Game Hub is a community game platform prototype with a built-in browser 3D Studio. It is designed as an original Roblox-inspired platform, not a Roblox clone.

## Platform features in this first foundation
- Supabase email/password sign-in and player profiles
- Public game discovery with search and categories
- Creator publishing of the current 3D Studio scene
- AI image-to-3D character generation through the Game Hub Hugging Face Space
- Prompt-driven Studio Agent that creates editable procedural starter worlds and publishes them to Game Hub
- Character image and private GLB storage in Supabase, with owner/purchaser access controls
- Character marketplace foundation with in-app coin purchases
- Public/private game visibility and creator game management
- Play published scene projects in the existing Game Hub Runner
- Player username, display name and bio
- Starter avatar customisation (colour, style and accessory selection)
- Friend search, friend requests and accept/decline
- Game likes, favourites and play-count tracking
- Row Level Security policies for player data, games, likes, favourites, friendships and reports

## 3D Studio
The original Three.js editor and local Game Runner remain in `index.html`. From **Create**, choose **Open Studio + AI Agent**, enter a game idea, and generate a starter world. The current agent uses local procedural templates for Adventure, Obby and Racing-style scenes; it does not yet generate custom JavaScript gameplay logic or advanced AI behaviours. Use the **Open 3D Studio** action from the platform to switch to the editor, then use the **Game Hub** return control to go back. In **Character Studio**, upload an image and choose **Generate 3D with AI + Save** to call the Hugging Face Space. Generated GLB files are saved to the private `gamehub-character-models` bucket. Published scenes store stable asset paths; the runner creates short-lived signed URLs when a game is played.

## Setup
1. Configure the Supabase project URL and publishable key in `platform.js` (the current project is already configured).
2. Apply the SQL migrations in `supabase/migrations` to the same Supabase project. The Game Hub platform foundation migration has already been applied to the connected project.
3. Enable GitHub Pages: Repository Settings → Pages → Deploy from a branch → `main` → `/ (root)`.

## Current limitations
This is an early platform foundation, not a full Roblox-scale service. The character marketplace uses internal demo coins and is not connected to real-money payments. Live multiplayer game servers, real-time/voice chat, full group/event systems, automated moderation, and production cloud game streaming are not yet implemented. The current published game format is a Game Hub scene JSON project and the built-in runner. AI image-to-3D depends on Hugging Face Space availability and shared GPU queue limits. Prompt-based world generation currently creates editable starter scenes from procedural templates rather than using a hosted large language model to write complete game logic.

## Repository files
- `index.html` — existing 3D Studio, Runner, and platform entry point
- `platform.css` — platform interface styles
- `platform.js` — platform navigation, auth, publishing, discovery, profile, avatar and friends
- `supabase/migrations/` — database schema and security policies
