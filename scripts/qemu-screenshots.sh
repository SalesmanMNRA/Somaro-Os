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

# desktop watcher: retry screendump until a non-flat frame (stddev > 2.0)
desktop_watcher() {
  while kill -0 "$QPID" 2>/dev/null; do
    grep -q "SOMARO_MARKER desktop" "$SERIAL" 2>/dev/null && break
    sleep 1
  done
  n=0
  passed=0
  while [ "$n" -lt 60 ]; do
    n=$((n+1))
    [ -z "${QPID:-}" ] && break
    kill -0 "$QPID" 2>/dev/null || break
    sleep 5
    mon "screendump $OUTDIR/desktop.ppm"
    sleep 2
    if [ -f "$OUTDIR/desktop.ppm" ]; then
      convert "$OUTDIR/desktop.ppm" "$OUTDIR/desktop.png" 2>/dev/null && rm -f "$OUTDIR/desktop.ppm"
    fi
    stats=$(python3 - "$OUTDIR/desktop.png" 2>/dev/null <<'PY'
import sys
from PIL import Image
try:
    im=Image.open(sys.argv[1]).convert("RGB")
except Exception:
    print("0 0 0"); sys.exit(0)
w,h=im.size
vals=[]
for y in range(h):
    for x in range(w):
        r,g,b=im.getpixel((x,y))
        vals.append((r+g+b)/3.0)
m=sum(vals)/len(vals)
s=(sum((v-m)**2 for v in vals)/len(vals))**0.5
# centre 25% R-channel stddev (matches wallpaper region)
cx0,cy0=w//4,h//4; cx1,cy1=3*w//4,3*h//4
cvals=[im.getpixel((x,y))[0] for y in range(cy0,cy1) for x in range(cx0,cx1)]
cm=sum(cvals)/len(cvals)
cs=(sum((v-cm)**2 for v in cvals)/len(cvals))**0.5
print("%.4f %.4f %.4f"%(m,s,cs))
PY
)
    mean=$(echo "$stats" | awk '{print $1}')
    sd=$(echo "$stats" | awk '{print $2}')
    csd=$(echo "$stats" | awk '{print $3}')
    echo "desktop attempt $n: mean=$mean stddev=$sd centre_sd=$csd"
    pass=$(awk -v s="$csd" 'BEGIN { print (s+0 > 9.0) ? 1 : 0 }')
    if [ "$pass" = "1" ]; then
      passed=1
      break
    fi
  done
  if [ "$passed" = "0" ]; then
    if [ -f "$OUTDIR/desktop.ppm" ]; then
      convert "$OUTDIR/desktop.ppm" "$OUTDIR/desktop.png" 2>/dev/null && rm -f "$OUTDIR/desktop.ppm"
    fi
    echo "FAIL: desktop still flat after 60 attempts"
    touch "$OUTDIR/.desktop_flat"
    export DESKTOP_FLAT=1
  fi
  touch "$OUTDIR/.shot_desktop"
}
desktop_watcher &
DWATCHER=$!

capture_retry() {
  local name="$1"
  local diffthresh="${2:-0}"
  n=0
  passed=0
  while [ "$n" -lt 20 ]; do
    n=$((n+1))
    kill -0 "$QPID" 2>/dev/null || break
    sleep 3
    mon "screendump $OUTDIR/$name.ppm"
    sleep 2
    if [ -f "$OUTDIR/$name.ppm" ]; then
      convert "$OUTDIR/$name.ppm" "$OUTDIR/$name.png" 2>/dev/null && rm -f "$OUTDIR/$name.ppm"
    fi
    stats=$(python3 - "$OUTDIR/$name.png" "$OUTDIR/desktop.png" 2>/dev/null <<'PY'
import sys
from PIL import Image
try:
    im=Image.open(sys.argv[1]).convert("RGB")
except Exception:
    print("0 0 0"); sys.exit(0)
try:
    ref=Image.open(sys.argv[2]).convert("RGB")
except Exception:
    ref=None
w,h=im.size
vals=[]
for y in range(h):
    for x in range(w):
        r,g,b=im.getpixel((x,y))
        vals.append((r+g+b)/3.0)
m=sum(vals)/len(vals)
s=(sum((v-m)**2 for v in vals)/len(vals))**0.5
diff=0
if ref is not None and ref.size==im.size:
    for y in range(h):
        for x in range(w):
            if im.getpixel((x,y))!=ref.getpixel((x,y)):
                diff+=1
print("%d %.4f %.4f"%(diff,m,s))
PY
)
    diff=$(echo "$stats" | awk '{print $1}')
    mean=$(echo "$stats" | awk '{print $2}')
    sd=$(echo "$stats" | awk '{print $3}')
    if [ "${diffthresh:-0}" -gt 0 ] 2>/dev/null; then
      echo "$name attempt $n: diff=$diff stddev=$sd"
    else
      echo "$name attempt $n: mean=$mean stddev=$sd"
    fi
    pass=$(awk -v s="$sd" -v d="$diff" -v t="$diffthresh" 'BEGIN { print ((s+0 > 2.0) && (t+0 == 0 || d+0 > t+0)) ? 1 : 0 }')
    if [ "$pass" = "1" ]; then
      passed=1
      break
    fi
  done
  if [ "$passed" = "0" ]; then
    if [ -f "$OUTDIR/$name.ppm" ]; then
      convert "$OUTDIR/$name.ppm" "$OUTDIR/$name.png" 2>/dev/null && rm -f "$OUTDIR/$name.ppm"
    fi
    echo "FAIL: $name still flat after 20 attempts"
    touch "$OUTDIR/.${name}_flat"
  fi
  touch "$OUTDIR/.shot_$name"
}

# background watcher: retry capture for kitty/calamares/sddm-login on markers
watcher() {
  while kill -0 "$QPID" 2>/dev/null; do
    for name in kitty calamares sddm-login; do
      if grep -q "SOMARO_MARKER $name" "$SERIAL" 2>/dev/null; then
        if [ ! -f "$OUTDIR/.shot_$name" ]; then
          if [ "$name" = "kitty" ]; then
            capture_retry "host-kitty" 20000
            touch "$OUTDIR/.shot_kitty"
          elif [ "$name" = "calamares" ]; then
            capture_retry "host-calamares" 20000
            touch "$OUTDIR/.shot_calamares"
          else
            capture_retry "$name" 0
          fi
        fi
      fi
    done
    sleep 1
  done
}
watcher &
WPID=$!

# GRUB
sleep 8; shoot grub
# splash
sleep 20; shoot splash

# wait for self-test completion (up to 480s)
for i in $(seq 1 480); do
  grep -q "SOMARO_REPORT" "$SERIAL" 2>/dev/null && break
  sleep 1
done

# wait for screenshot capture retries (especially sddm-login) to finish
for i in $(seq 1 130); do
  [ -f "$OUTDIR/.shot_sddm-login" ] && break
  sleep 1
done
sleep 2
mon "quit"
wait "$QPID" 2>/dev/null || true
kill "$DWATCHER" 2>/dev/null || true
kill "$WPID" 2>/dev/null || true

# convert any remaining ppm to png
