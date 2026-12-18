# Cloud Virtual Desktop

**PBL Project: Creating a Virtual Desktop using Cloud Computing**

A working Desktop-as-a-Service (DaaS) prototype. A full Ubuntu desktop with the
KDE interface runs inside a Docker container on a cloud virtual machine
(GitHub Codespaces). Users open it from any web browser; nothing is installed
on their own device. A web portal shows live status of the desktop and the
cloud machine.

---

## Features

- Full Ubuntu KDE desktop in the browser (start menu, taskbar, windows)
- Pre-installed apps: Google Chrome, LibreOffice (Writer, Calc, Impress), VLC
- Custom **"About this Cloud Desktop"** tool that proves the desktop runs on a cloud VM
- **`cvd` commands** in the desktop's own terminal, with a welcome banner (type `cvd help`)
- Project source code readable inside the desktop at `/project` (read-only)
- Web **portal** (port 8080) with live CPU, memory and status of the desktop
- **Persistent storage**: user files survive container restarts and rebuilds
- **Secure access**: HTTPS, private ports, GitHub login only
- One-command **start / stop / status / proof** scripts

---

## Architecture

```
[ User's Browser (laptop / phone) ]
             |   HTTPS + WebSocket
             v
[ GitHub Port-Forwarding Proxy ]   (checks GitHub login)
             |   ports 3000 (desktop) and 8080 (portal)
             v
=========== GitHub Codespace (cloud VM) ===========
  [ cvd-portal ]  nginx serving portal/  (port 8080)
        ^ reads info.json written by scripts/info.sh
  [ cvd-desktop ] our custom image       (port 3000)
        - web streaming server (screen out, input in)
        - KDE Plasma desktop
        - Chrome, LibreOffice, VLC, cvd-info
        - /config  <-->  data/home  (persistent storage)
===================================================
```

More detail: [docs/architecture.md](docs/architecture.md)

---

## Project structure

| Path | What it is |
| --- | --- |
| `.devcontainer/devcontainer.json` | Defines the cloud VM: Ubuntu + Docker, forwards ports 3000 and 8080, auto-starts the project |
| `docker/Dockerfile` | Our custom desktop image: adds Chrome, LibreOffice, VLC and our tools to the base desktop |
| `docker/root/usr/local/bin/cvd-info` | Our system report tool that runs inside the desktop |
| `docker/root/usr/local/bin/cvd` | Our command tool for the desktop's terminal: `cvd help`, `info`, `usage`, `apps`, `network`, `storage`, `demo`, `code` |
| `docker/root/etc/cvd/bashrc.sh` | Welcome banner, custom prompt and shortcuts in every desktop terminal |
| `docker/root/usr/share/applications/cvd-about.desktop` | Start-menu entry "About this Cloud Desktop" |
| `docker-compose.yml` | Deployment: desktop + portal containers, ports, storage, restart policy |
| `scripts/start.sh` | Builds and starts everything, waits until ready, prints the URLs |
| `scripts/stop.sh` | Stops the containers, keeps user data |
| `scripts/status.sh` | Shows running containers and live CPU / memory usage |
| `scripts/info.sh` | Collects live VM and container data into `portal/info.json` |
| `scripts/proof.sh` | Generates an evidence report (`proof-report.txt`) |
| `portal/` | Our web portal: `index.html`, `style.css`, `app.js` |
| `docs/architecture.md` | Layers, request flow, mapping to real VDI services |
| `docs/proof-guide.md` | How to demonstrate and verify the project during review |
| `alternative/cloudshell-start-desktop.sh` | Backup version for Google Cloud Shell (Xvfb + XFCE + noVNC) |

---

## How to run

### Option A: GitHub Codespaces (automatic)

1. Push this project to a GitHub repository.
2. Click **Code -> Codespaces -> Create codespace on main**.
3. The codespace builds and runs `scripts/start.sh` automatically
   (first time: about 10-15 minutes).
4. Open the **PORTS** tab: **8080** is the portal, **3000** is the desktop.

### Option B: In an existing codespace (manual)

```bash
docker rm -f desktop 2>/dev/null   # remove the old manual container, if any
bash scripts/start.sh
```

### Daily use

```bash
bash scripts/start.sh    # start
bash scripts/status.sh   # check
bash scripts/stop.sh     # stop (then stop the codespace on github.com/codespaces)
bash scripts/proof.sh    # evidence report for the review
```

---

## What we built vs. what we used

Like real cloud desktop services, this project integrates existing open-source
components. Our work is the design, configuration, automation and the parts we
wrote ourselves.

| We used (open source / cloud service) | We built |
| --- | --- |
| GitHub Codespaces (cloud VM) | Cloud VM definition (`devcontainer.json`) |
| Docker and Docker Compose | Deployment design (`docker-compose.yml`): two services, ports, storage, restart policy |
| LinuxServer Webtop base image (Ubuntu + KDE + web streaming) | Custom image (`Dockerfile`) with Chrome, LibreOffice, VLC and a container fix for Chrome |
| nginx web server | Web portal (HTML, CSS, JavaScript) with live status |
| Linux tools (`free`, `nproc`, `df`, `docker stats`) | Automation scripts: start, stop, status, info, proof |
| | `cvd-info` system report tool and its start-menu entry |
| | Persistent storage design, security setup, architecture and documentation |

---

## Limitations

- Single user; free tier gives 60 hours/month on a 2-core machine
- No GPU, so video and 3D are slow; screen is streamed over the internet
- Apps installed by hand inside the desktop are lost on rebuild
  (apps in the Dockerfile are always included)

## Future scope

- Kubernetes with one desktop container per student and a login portal
- Multi-user authentication and session logs
- GPU instances for graphics-heavy software
- Auto start/stop scheduling to reduce cost
- A "virtual computer lab" for the college

---

## Credits

- [LinuxServer.io Webtop](https://docs.linuxserver.io/images/docker-webtop/) - base desktop image
- [GitHub Codespaces](https://github.com/features/codespaces) - cloud virtual machine
- [Docker](https://www.docker.com/) and [nginx](https://nginx.org/)
