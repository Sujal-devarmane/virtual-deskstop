#!/usr/bin/env bash
# ============================================================
#  stop.sh - stop the desktop and portal (data is kept)
#  Usage: bash scripts/stop.sh
# ============================================================
source "$(dirname "$0")/common.sh"

say "Stopping portal status updater..."
pkill -f "scripts/info.sh --loop" 2>/dev/null || true

say "Stopping containers..."
docker compose stop
ok "Stopped. Your files in data/home are kept."
say "Remember to also stop the codespace on github.com/codespaces to save free hours."
