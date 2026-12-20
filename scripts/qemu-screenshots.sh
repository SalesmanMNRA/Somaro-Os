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
type_text() {
  local t="$1" i ch
  for ((i=0;i<${#t};i++)); do
    ch="${t:$i:1}"
    case "$ch" in
      " ") sendkey "spc" ;;
      "/") sendkey "slash" ;;
      ".") sendkey "dot" ;;
      "-") sendkey "minus" ;;
      "_") sendkey "shift-minus" ;;
      *) sendkey "$ch" ;;
    esac
  done
}
shoot() {
  local name="$1"
  mon "screendump $OUTDIR/$name.ppm"
  sleep 2
  if [ -f "$OUTDIR/$name.ppm" ]; then
    if command -v convert >/dev/null 2>&1; then convert "$OUTDIR/$name.ppm" "$OUTDIR/$name.png" && rm -f "$OUTDIR/$name.ppm"; fi
  fi
}
# GRUB
sleep 8; shoot grub
# splash (Plymouth); captured opportunistically
sleep 12; shoot splash
# desktop after session is up (autologin)
sleep 70; shoot desktop
# let the session settle before driving it
sleep 15

# open kitty via SUPER+RETURN and screenshot it
sendkey "super_l-ret"
sleep 8; shoot kitty

# launch calamares installer from the terminal
sleep 2
type_text "somaro-installer"
sendkey "ret"
sleep 24; shoot calamares-welcome
# close calamares
sendkey "super_l-q"
sleep 2

# disable autologin and restart sddm to capture the real login screen
type_text "sudo rm /etc/sddm.conf.d/10-somaro.conf"
sendkey "ret"
sleep 1
type_text "sudo systemctl restart sddm"
sendkey "ret"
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
for name in grub desktop kitty calamares-welcome sddm-login; do
  if [ ! -f "$OUTDIR/$name.png" ]; then
    echo "FAIL: missing screenshot $name.png"
    exit 1
  fi
  w=$(identify -format '%w' "$OUTDIR/$name.png" 2>/dev/null || echo 0)
  case "$name" in
    grub) minw=640 ;;
    *) minw=800 ;;
  esac
  if [ "${w:-0}" -lt "$minw" ]; then
    echo "FAIL: screenshot $name.png too small or unreadable (width=${w}, min=${minw})"
    exit 1
  fi
  sd=$(identify -format '%[fx:standard_deviation]' "$OUTDIR/$name.png" 2>/dev/null || echo 0)
  blank=$(awk -v s="$sd" 'BEGIN { print (s+0 < 0.02) ? 1 : 0 }')
  if [ "$blank" = "1" ]; then
    echo "FAIL: screenshot $name.png appears blank (stddev=$sd)"
    exit 1
  fi
done

# verify screenshots are not duplicates of the desktop
for name in kitty calamares-welcome sddm-login; do
  diffpx=$(compare -metric AE "$OUTDIR/desktop.png" "$OUTDIR/$name.png" null: 2>&1 || true)
  n=$(echo "$diffpx" | grep -oE '[0-9]+' | head -1)
  n=${n:-0}
  if [ "$n" -lt 1000 ]; then
    echo "FAIL: screenshot $name.png is identical (or near-identical) to desktop.png (diff pixels=$n)"
    exit 1
  fi
done

echo "all required screenshots captured and distinct"