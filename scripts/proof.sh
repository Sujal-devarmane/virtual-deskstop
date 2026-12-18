#!/usr/bin/env bash
# ============================================================
#  proof.sh - generate an evidence report for the project review
#  Shows: our git history, our custom image and when it was built,
#  the layers we added, the running containers, and the cloud VM.
#  Usage: bash scripts/proof.sh
#  Output: printed on screen and saved to proof-report.txt
# ============================================================
source "$(dirname "$0")/common.sh"

REPORT="proof-report.txt"

{
  echo "================================================================"
  echo " CLOUD VIRTUAL DESKTOP - PROJECT EVIDENCE REPORT"
  echo " Generated: $(TZ=Asia/Kolkata date '+%d-%m-%Y %H:%M:%S IST')"
  echo "================================================================"
  echo ""
  echo "1. CLOUD MACHINE (where everything runs)"
  echo "   Codespace name : ${CODESPACE_NAME:-not a codespace}"
  echo "   Hostname       : $(hostname)"
  echo "   CPU cores      : $(nproc)"
  echo "   RAM            : $(free -h | awk '/Mem:/ {print $2}')"
  echo "   OS             : $(grep PRETTY_NAME /etc/os-release | cut -d'"' -f2)"
  echo ""
  echo "2. OUR GIT HISTORY (who wrote what, and when)"
  git log --pretty=format:'   %h  %ad  %an  %s' --date=format:'%d-%m-%Y %H:%M' 2>/dev/null \
    || echo "   (not a git repository)"
  echo ""
  echo ""
  echo "3. OUR CUSTOM DESKTOP IMAGE (built from docker/Dockerfile)"
  docker images cloud-virtual-desktop --format '   Image: {{.Repository}}:{{.Tag}}  Size: {{.Size}}  Built: {{.CreatedAt}}'
  echo "   Labels:"
  docker inspect -f '{{range $k, $v := .Config.Labels}}{{if or (eq $k "project") (eq $k "version") (eq $k "description")}}     {{$k}} = {{$v}}{{"\n"}}{{end}}{{end}}' cloud-virtual-desktop:1.0 2>/dev/null
  echo ""
  echo "4. LAYERS WE ADDED ON TOP OF THE BASE IMAGE (newest first)"
  docker history --no-trunc --format '{{.CreatedSince}}|{{.CreatedBy}}' cloud-virtual-desktop:1.0 2>/dev/null \
    | head -6 | cut -c1-150 | sed 's/^/   /'
  echo ""
  echo "5. RUNNING CONTAINERS"
  docker ps --format '   {{.Names}}  |  {{.Image}}  |  {{.Status}}  |  {{.Ports}}'
  echo ""
  echo "6. OUR TOOL INSIDE THE DESKTOP CONTAINER (cvd-info)"
  docker exec cvd-desktop /usr/local/bin/cvd-info 2>/dev/null | sed 's/^/   /' \
    || echo "   (desktop not running)"
  echo ""
  echo "7. ACCESS URLS"
  echo "   Portal  : $PORTAL_URL"
  echo "   Desktop : $DESKTOP_URL"
  echo "================================================================"
} | tee "$REPORT"

ok "Saved to $REPORT"
