#!/usr/bin/env python3
"""Heartbeat-only Game Hub host registration agent.

This agent deliberately DOES NOT claim sessions, launch games, or expose a
stream. It only registers a host and keeps its heartbeat fresh.
"""
import json
import os
import sys
import time
import urllib.error
import urllib.request

SUPABASE_URL = os.environ.get("SUPABASE_URL", "").rstrip("/")
SERVICE_KEY = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "")
HOST_USER_ID = os.environ.get("SUPABASE_HOST_USER_ID", "")
DISPLAY_NAME = os.environ.get("GAME_HUB_HOST_NAME", "Game Hub heartbeat host")
INTERVAL = 30


def check_config():
    missing = [
        name for name, value in (
            ("SUPABASE_URL", SUPABASE_URL),
            ("SUPABASE_SERVICE_ROLE_KEY", SERVICE_KEY),
            ("SUPABASE_HOST_USER_ID", HOST_USER_ID),
        ) if not value
    ]
    if missing:
        print("Missing environment variables: " + ", ".join(missing), file=sys.stderr)
        sys.exit(2)
    if not SUPABASE_URL.startswith("https://"):
        print("SUPABASE_URL must use HTTPS.", file=sys.stderr)
        sys.exit(2)


def rpc(name, payload):
    url = f"{SUPABASE_URL}/rest/v1/rpc/{name}"
    body = json.dumps(payload).encode("utf-8")
    request = urllib.request.Request(
        url,
        data=body,
        method="POST",
        headers={
            "apikey": SERVICE_KEY,
            "Authorization": f"Bearer {SERVICE_KEY}",
            "Content-Type": "application/json",
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            return response.read().decode("utf-8")
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")[:500]
        raise RuntimeError(f"Supabase RPC {name} failed ({exc.code}): {detail}") from exc


def main():
    check_config()
    # Capability is intentionally heartbeat-only; this is not a game runtime.
    capabilities = ["heartbeat-only"]
    print("Registering Game Hub heartbeat-only host...")
    rpc("register_cloud_game_host", {
        "p_host_user_id": HOST_USER_ID,
        "p_display_name": DISPLAY_NAME,
        "p_runtime_capabilities": capabilities,
    })
    print("Host registered. Sending heartbeat every 30 seconds. Press Ctrl+C to stop.")
    while True:
        try:
            rpc("heartbeat_cloud_game_host", {
                "p_host_user_id": HOST_USER_ID,
                "p_runtime_capabilities": capabilities,
            })
            print("Heartbeat OK")
        except Exception as exc:
            print(f"Heartbeat error: {exc}", file=sys.stderr)
        time.sleep(INTERVAL)


if __name__ == "__main__":
    main()
