#!/usr/bin/env bash
ISO="$1"
OUTDIR="$2"
mkdir -p "$OUTDIR"
MON="/tmp/somaro-qemu-mon"
rm -f "$MON"
qemu-system-x86_64 \
  -accel tcg -m 4096 -smp 2 \
  -cdrom "$ISO" -boot d \
  -display none -vga std \
  -monitor unix:"$MON",server,nowait \
  -serial file:/tmp/somaro-qemu.log &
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
sleep 6; shoot grub
sleep 20; shoot splash
sleep 40; shoot login
sleep 40; shoot desktop-dark
sleep 15; shoot desktop-light
sleep 10; shoot wofi
sleep 10; shoot kitty
sleep 20; shoot calamares-welcome
sleep 5
printf 'quit\n' | socat - UNIX-CONNECT:"$MON" 2>/dev/null || true
wait "$QPID" 2>/dev/null || true
for ppm in "$OUTDIR"/*.ppm; do
  [ -f "$ppm" ] || continue
  if command -v convert >/dev/null 2>&1; then convert "$ppm" "${ppm%.ppm}.png" && rm -f "$ppm"; fi
done
echo "screenshots saved in $OUTDIR"
ls -la "$OUTDIR"
