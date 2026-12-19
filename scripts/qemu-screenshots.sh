#!/usr/bin/env bash
ISO="$1"
OUTDIR="$2"
mkdir -p "$OUTDIR"
MON="/tmp/somaro-qemu-mon"
SERIAL="/tmp/somaro-qemu.log"
rm -f "$MON" "$SERIAL"
qemu-system-x86_64 \
  -accel tcg -m 4096 -smp 2 \
  -cdrom "$ISO" -boot d \
  -display none -vga std \
  -monitor unix:"$MON",server,nowait \
  -serial file:"$SERIAL" &
QPID=$!
for i in $(seq 1 30); do [ -S "$MON" ] && break; sleep 1; done

shoot() {
  local name="$1"
  printf 'screendump %s/%s.ppm\n' "$OUTDIR" "$name" | socat - UNIX-CONNECT:"$MON" 2>/dev/null || true
  sleep 2
  if [ -f "$OUTDIR/$name.ppm" ]; then
    if command -v convert >/dev/null 2>&1; then convert "$OUTDIR/$name.ppm" "$OUTDIR/$name.png" && rm -f "$OUTDIR/$name.ppm"; fi
  fi
}

START=$(date +%s)
at() { local t=$1; while [ $(( $(date +%s) - START )) -lt $t ]; do sleep 1; done; }

at 6; shoot grub
at 26; shoot splash
at 66; shoot login
at 100; shoot desktop-100s
at 106; shoot desktop-dark
at 121; shoot desktop-light
at 131; shoot wofi
at 140; shoot desktop-140s
at 141; shoot kitty
at 161; shoot calamares-welcome

# copy serial log into outdir
cp -f "$SERIAL" "$OUTDIR/qemu-serial.log" 2>/dev/null || true

sleep 5
printf 'quit\n' | socat - UNIX-CONNECT:"$MON" 2>/dev/null || true
wait "$QPID" 2>/dev/null || true
for ppm in "$OUTDIR"/*.ppm; do
  [ -f "$ppm" ] || continue
  if command -v convert >/dev/null 2>&1; then convert "$ppm" "${ppm%.ppm}.png" && rm -f "$ppm"; fi
done

# --- failure checks ---
FAIL=0
MSG=""
if grep -qi "Please configure the system" "$SERIAL" 2>/dev/null; then
  FAIL=1
  MSG="Boot test FAILED: serial log shows 'Please configure the system' (systemd-firstboot wizard)."
fi
if grep -qi "systemd-firstboot" "$SERIAL" 2>/dev/null; then
  FAIL=1
  MSG="Boot test FAILED: serial log shows systemd-firstboot running."
fi
# check last desktop screenshot exists and is wide enough (graphical, not text console)
LAST=""
for c in desktop-140s desktop-100s desktop-dark; do
  if [ -f "$OUTDIR/$c.png" ]; then LAST="$OUTDIR/$c.png"; break; fi
done
if [ -z "$LAST" ]; then
  FAIL=1
  MSG="Boot test FAILED: no desktop screenshot captured."
else
  W=0
  if command -v identify >/dev/null 2>&1; then W=$(identify -format '%w' "$LAST" 2>/dev/null || echo 0); fi
  if [ "$W" -lt 800 ] 2>/dev/null; then
    FAIL=1
    MSG="Boot test FAILED: last screenshot $LAST is ${W}px wide (text console, not desktop)."
  fi
fi

echo "screenshots saved in $OUTDIR"
ls -la "$OUTDIR"

if [ "$FAIL" -ne 0 ]; then
  echo "$MSG" >&2
  exit 1
fi
echo "Boot test OK: graphical desktop reached."
