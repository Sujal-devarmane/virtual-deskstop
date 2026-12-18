#!/usr/bin/env bash
# ============================================================
#  status.sh - show what is running and how much it uses
#  Usage: bash scripts/status.sh
# ============================================================
source "$(dirname "$0")/common.sh"

say "Containers:"
docker compose ps
echo ""
say "Live resource usage (CPU / memory):"
docker stats --no-stream cvd-desktop cvd-portal 2>/dev/null || warn "Containers are not running"
echo ""
say "Cloud VM: $(nproc) CPU cores, $(free -h | awk '/Mem:/ {print $2}') RAM"
say "Portal  : $PORTAL_URL"
say "Desktop : $DESKTOP_URL"
