#!/usr/bin/env bash
# ============================================================
#  Shared helpers for the Cloud Virtual Desktop scripts
# ============================================================

# Always run from the project root
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_ROOT" || exit 1

# Build the public (but private-to-your-account) URL for a port.
# In GitHub Codespaces this uses the codespace's forwarding domain;
# anywhere else it falls back to localhost.
port_url() {
  local port="$1"
  if [ -n "${CODESPACE_NAME:-}" ] && [ -n "${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-}" ]; then
    echo "https://${CODESPACE_NAME}-${port}.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN}"
  else
    echo "http://localhost:${port}"
  fi
}

DESKTOP_URL="$(port_url 3000)"
PORTAL_URL="$(port_url 8080)"

say()  { printf '\033[1;36m[CVD]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[ OK]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[WARN]\033[0m %s\n' "$*"; }
