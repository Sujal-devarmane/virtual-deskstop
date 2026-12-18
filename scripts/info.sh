#!/usr/bin/env bash
# ============================================================
#  info.sh - collect live cloud VM and container data and
#  write it to portal/info.json, which the portal page displays.
#  Usage: bash scripts/info.sh          (once)
#         bash scripts/info.sh --loop   (every 15 seconds)
# ============================================================
source "$(dirname "$0")/common.sh"

# Make a value safe for JSON: drop line breaks/control characters, escape \ and "
json_escape() { printf '%s' "$1" | tr -d '\000-\037' | sed 's/\\/\\\\/g; s/"/\\"/g'; }

write_info() {
  local status cpu mem started cores ram_total ram_used disk_free cpu_model os
  status="$(docker inspect -f '{{.State.Status}}' cvd-desktop 2>/dev/null | head -1)"
  [ -z "$status" ] && status="not created"
  started="$(docker inspect -f '{{.State.StartedAt}}' cvd-desktop 2>/dev/null | head -1 | cut -d. -f1)"
  if [ "$status" = "running" ]; then
    read -r cpu mem <<<"$(docker stats --no-stream --format '{{.CPUPerc}} {{.MemUsage}}' cvd-desktop 2>/dev/null | awk '{print $1, $2}')"
  fi
  cores="$(nproc)"
  ram_total="$(free -h | awk '/Mem:/ {print $2}')"
  ram_used="$(free -h | awk '/Mem:/ {print $3}')"
  disk_free="$(df -h "$PROJECT_ROOT" | awk 'NR==2 {print $4}')"
  cpu_model="$(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2 | sed 's/^ *//')"
  os="$(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)"

  cat > portal/info.json.tmp <<EOF
{
  "updated": "$(TZ=Asia/Kolkata date '+%d-%m-%Y %H:%M:%S IST')",
  "desktop_status": "$(json_escape "$status")",
  "desktop_started": "$(json_escape "$started")",
  "desktop_url": "$(json_escape "$DESKTOP_URL")",
  "desktop_cpu": "$(json_escape "${cpu:-0%}")",
  "desktop_mem": "$(json_escape "${mem:-0}")",
  "vm_name": "$(json_escape "$(hostname)")",
  "vm_codespace": "$(json_escape "${CODESPACE_NAME:-local}")",
  "vm_os": "$(json_escape "$os")",
  "vm_cpu_model": "$(json_escape "$cpu_model")",
  "vm_cores": "$cores",
  "vm_ram_total": "$(json_escape "$ram_total")",
  "vm_ram_used": "$(json_escape "$ram_used")",
  "vm_disk_free": "$(json_escape "$disk_free")"
}
EOF
  mv portal/info.json.tmp portal/info.json
}

if [ "${1:-}" = "--loop" ]; then
  while true; do write_info; sleep 15; done
else
  write_info
  ok "Wrote portal/info.json"
fi
