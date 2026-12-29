# Game Hub Cloud Gaming

## Current implementation

The Game Hub website now includes:
- Supabase-backed game catalog entries (private to their owner by default).
- A cloud-session queue for saved Game Hub projects and catalog entries.
- Session status/history for the signed-in user.
- Row Level Security on host registrations, catalog entries, and sessions.

Supabase stores metadata and signaling state. It does not run games or provide a GPU.

## What is still required for actual streaming

A compatible cloud host must be provisioned separately. It needs:
1. A GPU-enabled Linux or Windows machine in a region close to the players.
2. Hardware video encoding where available (for example, NVENC, AMF, or VA-API).
3. A WebRTC streaming process for low-latency video/audio and input.
4. A host agent that authenticates securely, claims queued sessions, launches only approved game builds, and reports status.
5. A WebRTC signaling service that exchanges offers, answers, and ICE candidates using the Supabase session records.
6. A strict game allowlist and process/container isolation. Never accept arbitrary shell commands from browser users.

## Supported game scope

- Game Hub projects: require a packaged playable build and a compatible host runtime. The current scene JSON editor preview is not yet a packaged game executable.
- External web games: a URL can be catalogued, but remote streaming requires a host/browser runtime if the goal is to offload rendering. An ordinary iframe still renders on the player's device.
- External PC/Android games: require a lawful, compatible build and a host runtime for that operating system. A URL alone cannot run a Windows, console, or Android game.

## Honest status

The current commit implements the website-side library and session queue only. It does not yet connect a GPU host, launch an external game, or stream video. Do not display a session as running until a host agent has actually connected and WebRTC media is flowing.

## Security

- Never place a Supabase service-role/secret key in the browser.
- Browser users must only create/read their own sessions and catalog entries under RLS.
- Host credentials must be server-side and scoped; never accept arbitrary command lines or executable URLs from users.
- Keep public game catalog entries separate from private user entries.

## Hugging Face GPU test link

The Game Hub Cloud modal includes a direct link to the public diagnostic Space:
https://huggingface.co/spaces/keralaplayer1/game-hub-gpu-server

This link opens the Space so the user can manually run its short ZeroGPU test. It does not connect the Space as a persistent game host, and it does not create a streaming session.

## Remaining implementation before real cloud gaming

- A persistent or on-demand GPU host that can run approved game builds.
- A host agent that securely claims a queued session and launches an allowlisted build.
- WebRTC signaling and video/audio streaming between host and player.
- Mobile-friendly input forwarding from Game Hub to the running game.
- End-to-end tests proving that video is actually flowing before a session is marked as running.

Supabase remains the metadata/session coordination layer; it is not the compute host.

## Security hardening completed (2026-12-29)

The Supabase control-plane permissions were tightened and verified:
- Browser users can read their own sessions (and sessions assigned to them) and create only new `queued` requests for themselves.
- Browser users cannot update session lifecycle status, assign a host, write WebRTC signaling payloads, or delete sessions.
- The host registry is backend-managed; authenticated browser users have read-only access to their own host record and cannot register or mark a host online themselves.
- The migration is committed at `supabase/migrations/20261229135956_harden_cloud_host_and_session_client_permissions.sql`.

The live database was checked after migration: the expected read/insert policies remain, the client update policies are gone, and authenticated table grants are limited to SELECT on hosts and SELECT/INSERT on sessions. No Edge Functions or GPU host agent are deployed yet, so host lifecycle and signaling must be added through a trusted backend before streaming can work.

## Trusted host control RPCs added (2026-12-29)

Three database functions are now deployed:
- `register_cloud_game_host`: creates or refreshes a backend-managed host record.
- `heartbeat_cloud_game_host`: refreshes the host heartbeat and runtime capabilities.
- `claim_cloud_game_session`: atomically leases one unexpired queued session to a recently healthy host using row locking / `SKIP LOCKED`.

All three functions are executable only by the Supabase `service_role`; verification confirmed that neither `anon` nor `authenticated` can execute them. The matching migration is committed at `supabase/migrations/20261229142000_add_trusted_cloud_host_control_rpcs.sql`.

These RPCs are control-plane foundations only. No host has been registered, no host agent is running, and no session is claimed by a real worker. Do not set a host online from the browser. The next prerequisite is a trusted host runtime and a server-side credential path; the service-role key must never be placed in the website or public repository. The Hugging Face ZeroGPU diagnostic is not suitable for this persistent host role.


## Heartbeat-only host agent starter added (2026-12-29)

A starter script and setup guide now exist under `host-agent/`:
- `host-agent/heartbeat_agent.py` registers a host and sends a heartbeat every 30 seconds using the service-role-only RPCs.
- `host-agent/README.md` documents server-side environment variables and security requirements.

This is intentionally heartbeat-only: it does not claim sessions, launch games, accept player input, or stream media. It has not been deployed or run, and no GPU host is registered by this change. Keep the service-role key in a trusted host's private environment only; never add it to the website or GitHub source.


## Free-host feasibility review (2026-12-29)

A review of current official hosting documentation found no suitable guaranteed,
always-on, free GPU host for production game streaming:

- Hugging Face ZeroGPU is shared, quota-based compute intended for Gradio GPU
  functions, not a persistent interactive game-streaming machine.
- Google Colab free GPU access is not guaranteed; runtime availability and
  limits vary, and free runtimes are time-limited.
- Modal's Starter plan advertises an included monthly compute allowance, but
  usage beyond the allowance is pay-as-you-go; this is not a permanently free
  dedicated GPU server.

Therefore Game Hub should not claim 24/7 free cloud gaming. Keep the Hugging
Face Space as a short GPU diagnostic only. A future prototype can use an
approved, temporary compute session for a controlled demo, but must show
availability/expiry clearly and must not promise uninterrupted play. Do not
configure billing or purchase compute as part of this project without a
guardian's involvement.

Official references reviewed:
- https://huggingface.co/docs/hub/en/spaces-zerogpu
- https://research.google.com/colaboratory/faq.html
- https://modal.com/pricing


## Remote player UI and mobile input bridge added (2026-12-29)

The Cloud modal now includes a remote video player area and touch controls.
The browser exposes `window.GameHubRemotePlayer.attach(peerConnection)` for a
future authenticated signaling/host integration. Once a peer connection
receives a media track and an input data channel, the panel can display the
remote stream and send simple key-press JSON messages over that channel.

This is a client-side integration point only. The website does not yet create
or negotiate a peer connection, no signaling endpoint is connected, and no
host-side input protocol/runtime exists. The UI must remain visibly
disconnected until a real host supplies media and an open data channel.
