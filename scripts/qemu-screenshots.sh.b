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
  blank=$(awk -v s="$sd" 'BEGIN { print (s+0 < 0.02) ? 1 : 0 }')
  if [ "$name" != "desktop" ] && [ "$blank" = "1" ]; then
    echo "FAIL: screenshot $name.png appears blank (stddev=$sd)"
    exit 1
  fi
done
if [ -f "$OUTDIR/grub.png" ]; then
  w=$(identify -format '%w' "$OUTDIR/grub.png" 2>/dev/null || echo 0)
  if [ "$w" -lt 640 ]; then
    echo "FAIL: screenshot grub.png too small (width=$w)"
    exit 1
  fi
fi

# strict content checks on cropped images (crop top 48px)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
export WALLPAPER_FILE="$REPO_ROOT/profile/airootfs/usr/share/wallpapers/somaro/somaro-dark-glass.png"
echo "=== wallpaper painter evidence (from guest serial) ==="
grep -iE "hyprpaper|swaybg|wall log|pgrep (hyprpaper|swaybg)|pre-shot" "$OUTDIR/qemu-serial.log" 2>/dev/null | head -40
echo "WALLPAPER_FILE=$WALLPAPER_FILE"
ls -l "$WALLPAPER_FILE" 2>&1 || true
python3 - "$OUTDIR" <<'PY'
import sys, os
from PIL import Image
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
            if a.getpixel((x,y))!=b.getpixel((x,y)): n+=1
    return n
desktop_orig = load("desktop.png")
desktop = crop(desktop_orig)
sddm = crop(load("sddm-login.png"))
w,h = desktop_orig.size
serial=open(os.path.join(dir,"qemu-serial.log")).read()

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

    # wallpaper centre 25% AND left third: compare desktop against the wallpaper file's
    # own crop of the same relative area (so a covered centre cannot hide a correct wallpaper)
    cx0,cy0=w//4,h//4; cx1,cy1=3*w//4,3*h//4
    rs=[];gs=[];bs=[]
    redglow=0
    for y in range(cy0,cy1):
        for x in range(cx0,cx1):
            r,g,b=desktop_orig.getpixel((x,y))
            rs.append(r);gs.append(g);bs.append(b)
            if r>60 and r>g+20 and r>b+15:
                redglow+=1
    rsd=stddev(rs); rmean=sum(rs)/len(rs)
    # left third region (away from centre)
    lrs=[]
    for y in range(h):
        for x in range(0,w//3):
            r,g,b=desktop_orig.getpixel((x,y))
            lrs.append(r)
    lsd=stddev(lrs); lmean=sum(lrs)/len(lrs)
    # locate wallpaper file (try env, then common paths)
    wpath = os.environ.get("WALLPAPER_FILE", "")
    candidates = [wpath,
                  "/usr/share/wallpapers/somaro/somaro-dark-glass.png",
                  os.path.join(os.getcwd(), "profile", "airootfs", "usr", "share", "wallpapers", "somaro", "somaro-dark-glass.png")]
    # walk up to find profile/.../somaro-dark-glass.png
    d = os.getcwd()
    for _ in range(6):
        candidates.append(os.path.join(d, "profile", "airootfs", "usr", "share", "wallpapers", "somaro", "somaro-dark-glass.png"))
        d = os.path.dirname(d)
    found = None
    for c in candidates:
        if c and os.path.exists(c):
            found = c; break
    fsd_c = 0.0; fsm_c = 0.0; fsd_l = 0.0; fsm_l = 0.0
    if found:
        wim = Image.open(found).convert("RGB")
        ww, wh = wim.size
        # centre 25% of file
        wx0, wy0 = ww//4, wh//4
        wx1, wy1 = 3*ww//4, 3*wh//4
        frs = [wim.getpixel((x,y))[0] for y in range(wy0,wy1) for x in range(wx0,wx1)]
        fsd_c = stddev(frs); fsm_c = sum(frs)/len(frs)
        # left third of file
        flrs = [wim.getpixel((x,y))[0] for y in range(wh) for x in range(0,ww//3)]
        fsd_l = stddev(flrs); fsm_l = sum(flrs)/len(flrs)
    print("WALLPAPER FILE (path=%s)" % (found or "NOT FOUND"))
    print("WALLPAPER FILE centre stddev=%.2f mean=%.2f" % (fsd_c, fsm_c))
    print("WALLPAPER DESKTOP centre stddev=%.2f mean=%.2f" % (rsd, rmean))
    print("WALLPAPER FILE leftthird stddev=%.2f mean=%.2f" % (fsd_l, fsm_l))
    print("WALLPAPER DESKTOP leftthird stddev=%.2f mean=%.2f" % (lsd, lmean))
    centre_ok = (fsd_c > 0 and rsd >= 0.6 * fsd_c)
    left_ok = (fsd_l > 0 and lsd >= 0.6 * fsd_l)
    if not (centre_ok or left_ok):
        print("FAIL: desktop wallpaper not painted (centre=%.2f vs file centre=%.2f; left=%.2f vs file left=%.2f)" % (rsd, fsd_c, lsd, fsd_l)); sys.exit(1)
    if redglow < 2000:
        print("FAIL: desktop wallpaper red glow pixels=%d (need >=2000)"%redglow); sys.exit(1)

    # wallpaper painter check: pass if wallpaper pixels pass AND
    # (hyprpaper_active mentions somaro-dark-glass.png OR (swaybg running AND wall log mentions somaro-dark-glass.png))
    has_ref = "somaro-dark-glass.png" in serial
    # Real evidence only: pgrep lines must show a running process (not 'none')
    # and the wall log must name the wallpaper. Empty values never pass.
    hyprpaper_ev = [l for l in serial.splitlines() if "pgrep hyprpaper" in l.lower() or l.lower().strip().startswith("hyprpaper:")]
    swaybg_ev = [l for l in serial.splitlines() if "pgrep swaybg" in l.lower() or "swaybg:" in l.lower()]
    wall_log_ev = [l for l in serial.splitlines() if "wall log" in l.lower()]
    hypr_ok = any(("none" not in l.lower()) and any(c.isdigit() for c in l) for l in hyprpaper_ev)
    swaybg_ok = any(("none" not in l.lower()) and any(c.isdigit() for c in l) for l in swaybg_ev)
    wall_ok = any("somaro-dark-glass.png" in l for l in wall_log_ev)
    if not has_ref:
        print("FAIL: wallpaper painter: somaro-dark-glass.png not found in serial")
        print("--- hyprpaper evidence ---")
        for line in serial.splitlines():
            if "hyprpaper" in line.lower():
                print(line)
        print("--- swaybg evidence ---")
        for line in serial.splitlines():
            if "swaybg" in line.lower():
                print(line)
        print("--- wall log evidence ---")
        for line in wall_log_ev:
            print(line)
        sys.exit(1)
    if not (hypr_ok or swaybg_ok):
        print("FAIL: wallpaper painter: no running swaybg/hyprpaper process evidence (empty or 'none')")
        print("--- hyprpaper evidence ---")
        for line in hyprpaper_ev:
            print(line)
        print("--- swaybg evidence ---")
        for line in swaybg_ev:
            print(line)
        sys.exit(1)
    if not wall_ok:
        print("FAIL: wallpaper painter: wall log does not name somaro-dark-glass.png")
        for line in wall_log_ev:
            print(line)
        sys.exit(1)

# sddm: diff > 200000
ds=diffpx(desktop,sddm)
if ds < 200000:
    print("FAIL: sddm too similar to desktop (diff=%d)"%ds); sys.exit(1)

if flat:
    print("desktop: FLAT (no non-flat frame captured)")
else:
    rmean=sum(rs)/len(rs)
    # calamares client check (from serial)
cala_lines = [l for l in serial.splitlines() if "calamares clients json:" in l]
if not cala_lines:
    print("FAIL: no calamares clients json in serial"); sys.exit(1)
cala_json = cala_lines[-1].split("calamares clients json:", 1)[-1].strip()
if "calamares" not in cala_json.lower():
    print("FAIL: no calamares client found in clients json")
    print(cala_json)
    sys.exit(1)

# calamares red header check (from guest grim shot, printed to serial)
red_hdr_lines = [l for l in serial.splitlines() if "CALAMARES_RED_HEADER:" in l]
if not red_hdr_lines:
    print("FAIL: no CALAMARES_RED_HEADER in serial"); sys.exit(1)
red_hdr_val = int(red_hdr_lines[-1].split("CALAMARES_RED_HEADER:", 1)[-1].strip())
if red_hdr_val < 3000:
    print("FAIL: calamares red header pixels=%d (need >=3000)" % red_hdr_val); sys.exit(1)

print("calamares_client: found")
print("calamares_red_header: %d" % red_hdr_val)
if flat:
    print("desktop: red_pixels=0 wallpaper_stddev=FLAT")
else:
    print("desktop: red_pixels=0 wallpaper_stddev=%.2f red_mean=%.1f"%(rsd,rmean))
print("sddm-login: diff_from_desktop=%d"%ds)
print("ALL SCREENSHOT CHECKS PASSED")
PY

if [ $? -ne 0 ]; then
  exit 1
fi

echo "all required screenshots captured and distinct"
if [ -f "$OUTDIR/.desktop_flat" ] || [ -f "$OUTDIR/.kitty_flat" ] || [ -f "$OUTDIR/.calamares_flat" ] || [ -f "$OUTDIR/.sddm-login_flat" ]; then
  exit 1
fi
