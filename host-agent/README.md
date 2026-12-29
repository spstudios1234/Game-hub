# Game Hub host agent (heartbeat-only starter)

This is a safe first step for a future cloud host. It registers a host and
sends a heartbeat to the existing Supabase service-role-only RPCs.

## Important limitations

- This is **not** a game server and does not stream games.
- It does not claim queued sessions or change session state.
- It does not launch executables, accept player input, or open streaming ports.
- A successful heartbeat only proves that this process can reach the Supabase
  project. It does not prove that a GPU or game runtime is available.
- Do not run this on an untrusted machine. The Supabase service-role key has
  powerful database permissions and must remain server-side.

## Requirements

- Python 3.10+ (standard library only).
- A trusted server environment with outbound HTTPS access.
- A host user UUID from the Supabase Auth project.
- The Supabase service-role key, stored as a private environment secret.

## Environment variables

Set these on the host itself. Never paste the service-role key into the
website, GitHub source, chat, or a public issue.

- `SUPABASE_URL`: project URL, for example `https://YOUR_PROJECT.supabase.co`
- `SUPABASE_SERVICE_ROLE_KEY`: service-role key from the project's secure
  server-side settings.
- `SUPABASE_HOST_USER_ID`: UUID of the host identity accepted by the project.
- `GAME_HUB_HOST_NAME`: optional display name.

Then run:

```bash
python3 host-agent/heartbeat_agent.py
```

Stop with Ctrl+C. The agent sends a heartbeat every 30 seconds.

## Before real game sessions can be enabled

A separate, reviewed worker must implement a supported game runtime, strict
game/build allowlists, per-session isolation, resource limits, cleanup,
authentication, WebRTC signaling and a TURN strategy. Only after that worker
can actually start and stream a compatible game should it be allowed to call
`claim_cloud_game_session`. Do not add session claiming to this heartbeat
starter: claiming without a working runtime can strand player requests.

## Current state

The script has not been deployed or run. No GPU host is registered by this
repository change. The Hugging Face GPU test is a short compute diagnostic,
not a persistent game-streaming host.
