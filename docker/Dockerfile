# ============================================================
#  Cloud Virtual Desktop - custom desktop image
#  PBL Project: Creating a Virtual Desktop using Cloud Computing
#
#  Base: LinuxServer Webtop (Ubuntu + KDE Plasma + web streaming)
#  We extend it with:
#    - Google Chrome (patched to run inside a container)
#    - LibreOffice (Writer, Calc, Impress) and VLC
#    - Our own "cvd-info" system report tool
#    - Our own "cvd" command tool for the desktop's terminal
#    - A welcome banner and custom prompt in every terminal
#    - Our own "About this Cloud Desktop" menu entry
# ============================================================

FROM lscr.io/linuxserver/webtop:ubuntu-kde

LABEL project="Cloud Virtual Desktop (PBL)" \
      description="Browser-accessible Ubuntu KDE desktop running in the cloud" \
      version="1.0"

ENV TITLE="Cloud Virtual Desktop"

# ---- 1. Install Google Chrome ---------------------------------------------
# Chrome's own sandbox cannot start inside a Docker container, so we add
# --no-sandbox to its menu launcher. The container itself provides isolation.
RUN apt-get update && \
    apt-get install -y --no-install-recommends wget ca-certificates && \
    wget -q -O /tmp/chrome.deb \
      https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb && \
    apt-get install -y /tmp/chrome.deb && \
    sed -i 's|/usr/bin/google-chrome-stable|/usr/bin/google-chrome-stable --no-sandbox|g' \
      /usr/share/applications/google-chrome.desktop && \
    rm -f /tmp/chrome.deb

# ---- 2. Install office and media applications -----------------------------
RUN apt-get install -y --no-install-recommends \
      libreoffice-writer libreoffice-calc libreoffice-impress \
      vlc && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# ---- 3. Add our own tools and menu entries --------------------------------
COPY root/ /
RUN chmod +x /usr/local/bin/cvd-info /usr/local/bin/cvd && \
    echo '[ -f /etc/cvd/bashrc.sh ] && . /etc/cvd/bashrc.sh' >> /etc/bash.bashrc
