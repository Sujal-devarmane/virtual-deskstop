# How to prove this project is ours

Show these in order during the review. Each one is evidence that cannot be faked
on the spot.

## 1. GitHub repository and commit history
- Open the repository on github.com and click **Commits**.
- Every file shows who added it and when (date and time).
- Click any file (for example `docker/Dockerfile`) and explain it line by line.

## 2. Build our image live in front of the guide
In the codespace terminal:

```bash
docker compose build --no-cache desktop
```

The guide watches each step of **our Dockerfile** run: Chrome downloading,
LibreOffice installing, our tools being copied. (Takes several minutes; start it
at the beginning of the review and explain the code while it builds.)

## 3. Run the evidence report

```bash
bash scripts/proof.sh
```

It prints and saves `proof-report.txt` with:
- the cloud machine's name, CPU and RAM
- our git commit history
- our custom image `cloud-virtual-desktop:1.0`, when it was built, and its labels
- the layers our Dockerfile added on top of the base image
- the running containers
- the output of our `cvd-info` tool from inside the desktop

## 4. Make a change live
Ask the guide to suggest a change, then do it in front of them. For example:

- Change the portal title in `portal/index.html`, refresh the portal page: it updates instantly.
- Add an app to `docker/Dockerfile` (for example `gimp` next to `vlc`), run
  `docker compose up -d --build`, and show it in the start menu.

Being able to change and rebuild it on request is the strongest proof.

## 5. Compare laptop vs cloud
- On the laptop (PowerShell): `hostname` and `whoami`
- In the desktop: **Start menu -> System -> About this Cloud Desktop**
- Different machine name, OS, CPU and RAM: the desktop is on the cloud.

## 6. Be clear about what we built
We did not write Ubuntu, KDE or Docker; no cloud desktop project does. We designed
the system and wrote its configuration, custom image, automation scripts, portal
and documentation. See the table "What we built vs. what we used" in `README.md`.
