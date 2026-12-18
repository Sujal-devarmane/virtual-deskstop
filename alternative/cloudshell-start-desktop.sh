#!/bin/bash
# ============================================================
#  Backup method: lightweight desktop in Google Cloud Shell
#  Xvfb (virtual screen) + XFCE (desktop) + x11vnc (VNC server)
#  + noVNC/websockify (browser client on port 8080)
#  Run inside Google Cloud Shell: bash cloudshell-start-desktop.sh
# ============================================================

# 1. Install desktop packages if missing (Cloud Shell resets installed software on restart)
if ! command -v Xvfb > /dev/null; then
  echo "Installing desktop packages (3-5 minutes)..."
  sudo apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
    xfce4 xfce4-terminal thunar mousepad dbus-x11 xvfb x11vnc novnc websockify \
    adwaita-icon-theme fonts-dejavu-core
fi

# 2. Stop any old copies
pkill -f Xvfb 2>/dev/null; pkill -f x11vnc 2>/dev/null; pkill -f websockify 2>/dev/null
sleep 1

# 3. Virtual screen (1280x720) on display :1
Xvfb :1 -screen 0 1280x720x24 > /tmp/xvfb.log 2>&1 &
sleep 2
export DISPLAY=:1

# 4. XFCE desktop environment
dbus-launch startxfce4 > /tmp/xfce.log 2>&1 &
sleep 4

# 5. VNC server that shares the virtual screen
x11vnc -display :1 -nopw -forever -shared -rfbport 5900 -quiet -bg -o /tmp/x11vnc.log

# 6. noVNC web client on port 8080 (bridges browser WebSocket -> VNC)
websockify --web=/usr/share/novnc 8080 localhost:5900 > /tmp/novnc.log 2>&1 &
sleep 2

echo ""
echo "=== Cloud desktop is ready ==="
echo "Open this link:  https://8080-$WEB_HOST/vnc.html?autoconnect=true&resize=scale"
