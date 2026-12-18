# Architecture

## Layers

| # | Layer | Component | Role |
| --- | --- | --- | --- |
| 1 | Client | Web browser | Displays the desktop stream; sends mouse and keyboard. Nothing installed. |
| 2 | Access and security | GitHub port-forwarding proxy | HTTPS encryption; only the logged-in GitHub account can open private ports. |
| 3 | Infrastructure (IaaS) | GitHub Codespace VM | Cloud virtual machine in Microsoft Azure, created on demand. |
| 4 | Container runtime | Docker + Docker Compose | Runs and connects our two containers. |
| 5 | Desktop (DaaS) | `cvd-desktop` container | Our custom Ubuntu KDE image with apps and tools. |
| 6 | Streaming | Web streaming server in the desktop container | Sends the screen as a live stream over WebSocket; receives input. |
| 7 | Management | `cvd-portal` container + scripts | Live status dashboard, start/stop/status automation. |
| 8 | Storage | `data/home` bind mount -> `/config` | User files persist across restarts and rebuilds. |

## Request flow

1. User opens the portal URL (port 8080) or the desktop URL (port 3000).
2. GitHub's proxy checks the user's login and forwards the HTTPS request to the codespace.
3. For the portal, nginx returns `index.html`; `app.js` reads `info.json` every 10 seconds.
4. For the desktop, the streaming server opens a WebSocket and streams the KDE screen.
5. Mouse and keyboard events travel back over the same WebSocket to the desktop.
6. Files saved in the desktop are written to `/config`, which is `data/home` on the VM disk.

## Mapping to real VDI / DaaS

| Real service component | This prototype |
| --- | --- |
| Desktop host servers | Codespace VM |
| Desktop images | `docker/Dockerfile` -> `cloud-virtual-desktop:1.0` |
| Gateway and authentication | GitHub proxy + GitHub login |
| Display protocol | Web streaming over WebSocket |
| User profile storage | `data/home` |
| Admin console | Portal (port 8080) + scripts |
| Connection broker | Not yet built (future scope) |

## Cloud service models

- **IaaS**: the Codespace virtual machine
- **DaaS**: the desktop delivered to the user's browser
- Comparable commercial services: Amazon WorkSpaces, Azure Virtual Desktop, Citrix, Google Cloud Workstations
