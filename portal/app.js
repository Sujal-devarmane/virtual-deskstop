// ============================================================
//  Cloud Virtual Desktop - portal logic
//  Reads info.json (written every 15 s by scripts/info.sh)
//  and shows live status of the desktop container and cloud VM.
// ============================================================

const REFRESH_MS = 10000;

function setText(id, value) {
  document.getElementById(id).textContent = value || "-";
}

function setStatus(status) {
  const pill = document.getElementById("status-pill");
  const launch = document.getElementById("launch");
  if (status === "running") {
    pill.className = "pill pill-good";
    pill.textContent = "Desktop online";
    launch.classList.remove("disabled");
  } else {
    pill.className = "pill pill-bad";
    pill.textContent = "Desktop " + (status || "offline");
    launch.classList.add("disabled");
  }
}

async function refresh() {
  try {
    // Add a timestamp so the browser never shows an old cached copy
    const res = await fetch("info.json?t=" + Date.now());
    if (!res.ok) throw new Error("info.json not found");
    const info = await res.json();

    setStatus(info.desktop_status);
    document.getElementById("launch").href = info.desktop_url;

    setText("d-status", info.desktop_status);
    setText("d-cpu", info.desktop_cpu);
    setText("d-mem", info.desktop_mem);
    setText("d-started", info.desktop_started ? info.desktop_started.replace("T", " ") + " UTC" : "-");

    setText("v-codespace", info.vm_codespace);
    setText("v-os", info.vm_os);
    setText("v-cpu", info.vm_cores + " cores - " + info.vm_cpu_model);
    setText("v-ram", info.vm_ram_used + " used of " + info.vm_ram_total);
    setText("v-disk", info.vm_disk_free);

    setText("updated", info.updated);
  } catch (err) {
    const pill = document.getElementById("status-pill");
    pill.className = "pill pill-unknown";
    pill.textContent = "Waiting for data...";
  }
}

refresh();
setInterval(refresh, REFRESH_MS);
