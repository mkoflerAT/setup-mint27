#!/usr/bin/env bash
# Prüft, ob Kernel, Firmware und Vulkan-Treiber für die AMD-Grafikkarte funktionieren.
# Ändert nichts am System. Aufruf: ./check-gpu.sh
set -uo pipefail

errors=0
ok()   { echo "[OK]     $*"; }
fail() { echo "[FEHLER] $*"; errors=$((errors + 1)); }

echo "Kernel: $(uname -r)"

if [[ -d /sys/module/amdgpu ]]; then
  ok "Kernel-Treiber amdgpu ist geladen"
else
  fail "Kernel-Treiber amdgpu ist nicht geladen"
fi

if ! command -v vulkaninfo >/dev/null; then
  fail "vulkaninfo fehlt: sudo apt install vulkan-tools"
else
  devices=$(vulkaninfo --summary 2>/dev/null | sed -n 's/.*deviceName *= *//p')
  # RADV meldet z. B. "AMD Radeon RX 9060 XT (RADV GFX1200)"
  if grep -qE '9060 XT|GFX1200' <<<"$devices"; then
    ok "Vulkan: $(grep -m1 -E '9060 XT|GFX1200' <<<"$devices")"
  else
    fail "Vulkan findet die RX 9060 XT nicht. Gefunden: ${devices:-nichts}"
  fi
fi

if ! log=$(sudo dmesg); then
  fail "Kernel-Meldungen konnten nicht gelesen werden"
else
  problems=$(grep -iE 'amdgpu.*(fail|error)' <<<"$log" || true)
  if [[ -z $problems ]]; then
    ok "Keine amdgpu-Fehler in den Kernel-Meldungen"
  else
    fail "amdgpu-Meldungen prüfen:"
    echo "$problems"
  fi
fi

echo
if ((errors == 0)); then
  echo "Alles in Ordnung."
else
  echo "$errors Problem(e) gefunden."
  exit 1
fi
