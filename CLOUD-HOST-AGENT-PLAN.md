# Game Hub — Cloud Host Agent Implementation Plan

## Goal

Turn the existing Supabase session queue into real remote play only after a compatible host is connected and a WebRTC stream has been verified. Until then, the website must describe requests as queued or waiting, never as running.

## Current verified baseline

- The browser editor and local Game Runner run on the player's device.
- Supabase stores projects, catalog metadata, and cloud session requests.
- The Hugging Face Space at https://huggingface.co/spaces/keralaplayer1/game-hub-gpu-server runs a short, shared ZeroGPU diagnostic.
- The diagnostic is not a persistent host and must not be used as the session worker.

## Required components

1. **Host machine:** a persistent or explicitly started GPU machine with a supported OS, GPU video encoder, and a compatible game runtime. A free shared GPU demo is not sufficient.
2. **Host agent:** a small service installed on that machine. It authenticates to a trusted backend, sends heartbeats, claims one eligible session at a time, launches only a pre-approved build, and reports health.
3. **Control backend:** a server-side API or Supabase Edge Functions. It owns host credentials, validates session ownership, issues short-lived session grants, and performs atomic queue claims.
4. **Signaling:** authenticated exchange of WebRTC offers, answers, and ICE candidates. Use short-lived per-session authorization and expire signaling records.
5. **Player client:** requests a session, waits for a host, establishes WebRTC, displays the remote video, and forwards bounded keyboard/touch/gamepad input.
6. **Observability:** host heartbeat, allocation timeout, launch failure, stream connection state, and clean session shutdown.

## Safe session lifecycle

`queued → starting → connecting → running → stopping → stopped`

Failure paths:
- `queued → failed` when no host is available before the queue deadline.
- `starting → failed` when an approved build cannot start.
- `connecting → failed` when WebRTC negotiation or media checks fail.
- `running → disconnected` when the host heartbeat or media connection is lost.

Only the trusted backend/host may advance a session into `starting` or `running`. A browser client must never be able to mark its own session as running.

## Host protocol (proposed)

- Host registration is performed server-side; never put a host secret in `index.html`.
- The host sends a heartbeat on a short interval and reports capacity, runtime version, and supported build IDs.
- The backend atomically leases one queued session to one healthy host. A lease has an expiry and cannot be claimed twice.
- The host receives only a session ID, approved build ID, and short-lived scoped grant.
- The host resolves the build ID from a server-managed allowlist. It must not accept arbitrary executable paths, shell commands, URLs, or user-supplied launch arguments.
- Host status updates are authenticated and checked against the active lease.
- Session grants and signaling permissions expire automatically. End sessions and delete temporary files after disconnect.

## Security requirements

- Keep Supabase service-role keys, host tokens, TURN credentials, and provider credentials on the server only.
- Enforce Row Level Security so players can access only their own projects and sessions.
- Do not let a browser register a host, claim a queue item, launch a process, or change a session to `running`.
- Validate every build ID against a server-owned allowlist.
- Run each game in an isolated, unprivileged process/container with CPU, memory, disk, network, and time limits.
- Do not expose host administration ports to the public internet.
- Rate-limit session creation and signaling; add per-user concurrency limits.
- Treat game builds and all client input as untrusted.

## Implementation order

1. Confirm the exact Supabase table definitions, constraints, and RLS policies before writing migrations.
2. Choose and provision a host that can stay online for a session and supports hardware video encoding. Confirm its real cost and idle policy first.
3. Implement the server-side host registry, heartbeat, atomic lease/claim, and session state transitions.
4. Add a test host that reports health and claims a harmless test job; do not launch arbitrary games.
5. Add WebRTC signaling and verify an actual video track reaches a browser.
6. Add a small, approved demo game build and bounded touch/keyboard input forwarding.
7. Run end-to-end tests on Android and desktop, including disconnect, timeout, and host restart cases.

## What is not implemented yet

This document is an implementation plan, not a running host agent. No GPU host, host credential, WebRTC media path, TURN service, or approved packaged game build is currently connected. The current website's cloud queue remains a request/history feature until those components are deployed and tested.
