#!/usr/bin/env bash
# ============================================================
#  start.sh - build and launch the Cloud Virtual Desktop
#  Usage: bash scripts/start.sh
# ============================================================
set -e
source "$(dirname "$0")/common.sh"

say "Step 1/4: Preparing persistent storage..."
mkdir -p data/home
ok "User home folder: data/home"

say "Step 2/4: Building our custom desktop image and starting containers..."
say "(First run downloads and builds the image: about 8-12 minutes.)"
docker compose up -d --build
ok "Containers started"

say "Step 3/4: Waiting for the desktop to accept connections..."
for i in $(seq 1 90); do
  if curl -s -o /dev/null --max-time 2 http://localhost:3000; then
    ok "Desktop is responding on port 3000"
    break
  fi
  sleep 2
  if [ "$i" -eq 90 ]; then
    warn "Desktop did not answer in 3 minutes. Check: docker logs cvd-desktop"
  fi
done

say "Step 4/4: Starting the portal status updater..."
pkill -f "scripts/info.sh --loop" 2>/dev/null || true
nohup bash scripts/info.sh --loop > /tmp/cvd-info.log 2>&1 &
ok "Portal data refreshes every 15 seconds"

echo ""
echo "=============================================================="
echo "   CLOUD VIRTUAL DESKTOP IS RUNNING"
echo "   Portal  : $PORTAL_URL"
echo "   Desktop : $DESKTOP_URL"
echo "   (Or open the PORTS tab and click the globe icon.)"
echo "=============================================================="
