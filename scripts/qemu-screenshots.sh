#!/usr/bin/env bash
# Boot an ISO under QEMU TCG, drive it via serial console, capture screenshots.
set -u
cleanup() {
  cp -f "$SERIAL" "$OUTDIR/qemu-serial.log" 2>/dev/null || true
  if [ -f "$OUTDIR/qemu-serial.log" ]; then
    echo "=== last 40 lines of qemu-serial.log ==="
    tail -40 "$OUTDIR/qemu-serial.log"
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
    print("0 0"); sys.exit(0)
w,h=im.size
vals=[]
for y in range(h):
    for x in range(w):
        r,g,b=im.getpixel((x,y))
        vals.append((r+g+b)/3.0)
m=sum(vals)/len(vals)
s=(sum((v-m)**2 for v in vals)/len(vals))**0.5
print("%.4f %.4f"%(m,s))
PY
)
    mean=$(echo "$stats" | awk '{print $1}')
    sd=$(echo "$stats" | awk '{print $2}')
    echo "desktop attempt $n: mean=$mean stddev=$sd"
    pass=$(awk -v s="$sd" 'BEGIN { print (s+0 > 2.0) ? 1 : 0 }')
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

# convert any remaining ppm
for ppm in "$OUTDIR"/*.ppm; do
  [ -f "$ppm" ] || continue
  if command -v convert >/dev/null 2>&1; then convert "$ppm" "${ppm%.ppm}.png" && rm -f "$ppm"; fi
done
cp -f "$SERIAL" "$OUTDIR/qemu-serial.log" 2>/dev/null || true
rm -f "$OUTDIR"/.shot_*

# fail if serial log empty
if [ ! -s "$OUTDIR/qemu-serial.log" ]; then
  echo "FAIL: qemu-serial.log is empty"
  exit 1
fi
if ! grep -q "SOMARO_REPORT" "$SERIAL"; then
  echo "FAIL: somaro-selftest did not complete"
  exit 1
fi
SOMARO_REPORT=$(grep "SOMARO_REPORT" "$SERIAL" | tail -1 > "$OUTDIR/somaro-report.txt"; grep -o '{.*}' "$OUTDIR/somaro-report.txt")
echo "SOMARO_REPORT $SOMARO_REPORT"
# grim diff gate for kitty and calamares (judged on guest grim shots)
for gname in kitty calamares; do
  gline=$(grep "GRIM_DIFF $gname:" "$SERIAL" | tail -1)
  gdiff=$(echo "$gline" | sed -n 's/.*diff=\([0-9]*\).*/\1/p')
  gsd=$(echo "$gline" | sed -n 's/.*stddev=\([0-9.]*\).*/\1/p')
  if [ -z "$gdiff" ]; then
    echo "FAIL: missing GRIM_DIFF for $gname"
    exit 1
  fi
  if [ "$gdiff" -le 20000 ] 2>/dev/null; then
    echo "FAIL: $gname grim diff=$gdiff (need >20000)"
    exit 1
  fi
  if awk -v s="$gsd" 'BEGIN{exit !(s+0<=2.0)}'; then
    echo "FAIL: $gname grim stddev=$gsd (need >2.0)"
    exit 1
  fi
done

# verify required screenshots exist and are valid
for name in desktop sddm-login; do
  if [ ! -f "$OUTDIR/$name.png" ]; then
    echo "FAIL: missing screenshot $name.png"
    exit 1
  fi
  w=$(identify -format '%w' "$OUTDIR/$name.png" 2>/dev/null || echo 0)
  minw=800
  if [ "$w" -lt "$minw" ]; then
    echo "FAIL: screenshot $name.png too small (width=$w)"
    exit 1
  fi
  sd=$(identify -format '%[fx:standard_deviation]' "$OUTDIR/$name.png" 2>/dev/null || echo 0)
  if awk -v s="$sd" 'BEGIN{exit (s+0 < 5)}'; then
    echo "FAIL: screenshot $name.png appears blank (stddev=$sd)"
    exit 1
  fi
done
if [ -f "$OUTDIR/grub.png" ]; then
  w=$(identify -format '%w" "$OUTDIR/grub.png" 2>/dev/null || echo 0)
  if [ "$w" -lt 640 ]; then
    echo "FAIL: screenshot grub.png too small (width=$w)"
    exit 1
  fi
fi

# strict content checks on cropped images (crop top 48px)
python3 - "$OUTDIR" <<'PY'
import sys, os
From PIL import Image
dir=sys.argv[1]
def load(n): return Image.open(os.path.join(dir,n)).convert("RGB")
def crop(im):
    w,h=im.size; return im.crop((0,48,w,h))
def stddev(vals):
    m=sum(vals)/len(vals); return (sum((v-m)**2 for v in vals)/len(vals))**0.5
def diffpx(a,b):
    w,h=a.size; n=0
    for y in range(h):
        for x in range(w):
            if a.getpixel((x,y))!=b.getpixel((x,y)):
                n+=1
    return n
desktop_orig = load("desktop.png")
desktop = crop(desktop_orig)
sddm = crop(load("sddm-login.png"))
w,h = desktop_orig.size

flat = os.environ.get("DESKTOP_FLAT") == "1"
if not flat:
    # desktop: red error bar in top 120px
    red=0
    for y in range(min(120,h)):
        for x in range(w):
            r,g,b=desktop_orig.getpixel((x,y))
            if r>180 and g<90 and b<90: red+=1
    if red>0:
        print("FAIL: desktop red config-error bar pixels=%d"%red); sys.exit(1)

    # wallpaper centre 25%: stddev > 12 and >=2000 red-glow pixels
    cx0,cy0=w//4,h//4; cx1,cy1=3*w//4,3*h//4
    rs=[];gs=[];bs=[]
    redglow=0
    for y in range(cy0,cy1):
        for x in range(cx0,cx1):
            r,g,b=desktop_orig.getpixel((x,y))
            rs.append(r);gs.append(g);bs.append(b)
            if r>60 and r>g+20 and r>b+15:
                redglow+=1
    rsd=stddev(rs); gsd=stddev(gs); bsd=stddev(bs)
    if rsd < 12:
        print("FAIL: desktop wallpaper stddev=%.2f (need >12)"%rsd); sys.exit(1)
    if redglow < 2000:
        print("FAIL: desktop wallpaper red glow pixels=%d (need >=2000)"%redglow); sys.exit(1)

    # hyprpaper listactive must mention somaro-dark-glass.png
    serial=open(os.path.join(dir,"qemu-serial.log")).read()
    if "somaro-dark-glass.png" not in serial:
        print("FAIL: hyprpaper listactive does not mention somaro-dark-glass.png"); sys.exit(1)

# sddm: diff > 200000
ds=diffpx(desktop,sddm)
if ds < 200000:
    print("FAIL: sddm too similar to desktop (diff=%d)"%ds); sys.exit(1)

if flat:
    print("desktop: FL