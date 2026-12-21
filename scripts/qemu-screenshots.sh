#!/usr/bin/env bash
# Boot an ISO under QEMU TCG, drive it via serial console, capture screenshots.
set -u
cleanup() {
  # Write FINAL_SUMMARY.txt (survives failed boot test)
  _iso_size=$(stat -c%s "${ISO:-}" 2>/dev/null || echo 0)
  _iso_sha=$(sha256sum "${ISO:-}" 2>/dev/null | awk '{print $1}')
  _run_num="${GITHUB_RUN_NUMBER:-unknown}"
  _commit="${GITHUB_SHA:-unknown}"
  if [ -n "${OUTDIR:-}" ]; then
    {
      echo "ISO size: ${_iso_size} bytes"
      echo "ISO sha256: ${_iso_sha}"
      echo "Run number: ${_run_num}"
      echo "Commit: ${_commit}"
    } > "${OUTDIR}/FINAL_SUMMARY.txt" 2>/dev/null || true
  fi
  # Print same lines to serial
  if [ -n "${SERIAL:-}" ]; then
    {
      echo "ISO size: ${_iso_size} bytes"
      echo "ISO sha256: ${_iso_sha}"
      echo "Run number: ${_run_num}"
      echo "Commit: ${_commit}"
    } >> "${SERIAL}" 2>/dev/null || true
  fi
  # Also print to stdout (GitHub Actions log)
  echo "FINAL ISO SIZE: ${_iso_size} bytes"
  echo "FINAL ISO SHA256: ${_iso_sha}"
  cp -f "${SERIAL:-}" "${OUTDIR:-}/qemu-serial.log" 2>/dev/null || true
  if [ -f "${OUTDIR:-}/qemu-serial.log" ]; then
    echo "=== last 40 lines of qemu-serial.log ==="
    tail -40 "${OUTDIR:-}/qemu-serial.log"
  fi
}
trap cleanup EXIT
ISO="$1"
OUTDIR="$2"
mkdir -p "$OUTDIR"
MON="/tmp/somaro-qemu-mon"
rm -f "$MON"
SERIAL="/tmp/somaro-qemu.log"
rm -f "$SERIAL"
qemu-system-x86_64 \
  -accel tcg -m 4096 -smp 2 \
  -cdrom "$ISO" -boot d \
  -display none -vga std \
  -monitor unix:"$MON",server,nowait \
  -serial file:"$SERIAL" &
QPID=$!
mon() { printf '%s\n' "$1" | socat - UNIX-CONNECT:"$MON" 2>/dev/null || true; }
for i in $(seq 1 30); do [ -S "$MON" ] && break; sleep 1; done
shoot() {
  local name="$1"
  mon "screendump $OUTDIR/$name.ppm"
  sleep 2
  if [ -f "$OUTDIR/$name.ppm" ]; then
    if command -v convert >/dev/null 2>&1; then convert "$OUTDIR/$name.ppm" "$OUTDIR/$name.png" && rm -f "$OUTDIR/$name.ppm"; fi
  fi
}
# (rest of script unchanged up to python check)
# placeholder for unchanged middle section
