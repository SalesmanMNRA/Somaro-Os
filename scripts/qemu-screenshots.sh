#!/usr/bin/env bash
# Boot an ISO under QEMU TCG and capture screenshots of key screens.
# Usage: qemu-screenshots.sh <iso> <outdir>
set -u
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
sendkey() { mon "sendkey $1"; sleep 0.4; }
type_text() { local t="$1"; local i; for ((i=0;i<${#t};i++)); do sendkey "${t:$i:1}"; done; }
shoot() {
  local name="$1"
  mon "screendump $OUTDIR/$name.ppm"
  sleep 2
  if [ -f "$OUTDIR/$name.ppm" ]; then
    if command -v convert >/dev/null 2>&1; then convert "$OUTDIR/$name.ppm" "$OUTDIR/$name.png" && rm -f "$OUTDIR/$name.ppm"; fi
  fi
}
# GRUB
sleep 6; shoot grub
# splash
sleep 20; shoot splash
# desktop after session is up (autologin)
sleep 70; shoot desktop
# open kitty via SUPER+RETURN
sendkey "super_l-ret"
sleep 6; shoot kitty
# close kitty
sendkey "super_l-q"
sleep 2
# open calamares via wofi
sendkey "super_l-d"
sleep 3
type_text "calamares"
sleep 1
sendkey "ret"
sleep 18; shoot calamares-welcome
# exit to SDDM login screen
sendkey "super_l-shift-q"
sleep 12; shoot sddm-login
# cleanup
sleep 3
mon "quit"
wait "$QPID" 2>/dev/null || true
# convert any remaining ppm
for ppm in "$OUTDIR"/*.ppm; do
  [ -f "$ppm" ] || continue
  if command -v convert >/dev/null 2>&1; then convert "$ppm" "${ppm%.ppm}.png" && rm -f "$ppm"; fi
done
# save serial log
cp -f "$SERIAL" "$OUTDIR/qemu-serial.log" 2>/dev/null || true
echo "screenshots saved in $OUTDIR"
ls -la "$OUTDIR"

# fail if wizard strings found
if grep -q "Please configure the system" "$SERIAL" 2>/dev/null; then
  echo "FAIL: systemd-firstboot wizard detected in serial log"
  exit 1
fi
if grep -q "systemd-firstboot" "$SERIAL" 2>/dev/null; then
  echo "FAIL: systemd-firstboot detected in serial log"
  exit 1
fi

# verify required screenshots exist and are large enough
for name in grub splash desktop kitty calamares-welcome sddm-login; do
  if [ ! -f "$OUTDIR/$name.png" ]; then
    echo "FAIL: missing screenshot $name.png"
    exit 1
  fi
  w=$(identify -format '%w' "$OUTDIR/$name.png" 2>/dev/null || echo 0)
  if [ "${w:-0}" -lt 800 ]; then
    echo "FAIL: screenshot $name.png too small or unreadable (width=${w})"
    exit 1
  fi
done
echo "all required screenshots captured"
