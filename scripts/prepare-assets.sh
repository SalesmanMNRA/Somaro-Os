#!/usr/bin/env bash
# SoMaro OS: download the Vazirmatn font, generate all SoMaro art, copy the GRUB font.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROFILE="${ROOT}/profile"
VAZIR_VER="33.003"
VAZIR_URL="https://github.com/rastikerdar/vazirmatn/releases/download/v${VAZIR_VER}/vazirmatn-v${VAZIR_VER}.zip"
FONT_DIR="${PROFILE}/airootfs/usr/share/fonts/vazirmatn"

mkdir -p "${FONT_DIR}"
if [ ! -f "${FONT_DIR}/Vazirmatn-Bold.ttf" ]; then
    echo "[assets] downloading Vazirmatn ${VAZIR_VER}..."
    tmp="$(mktemp -d)"
    curl -fsSL --retry 3 -o "${tmp}/vazirmatn.zip" "${VAZIR_URL}"
    python3 - "${tmp}/vazirmatn.zip" "${tmp}" <<'PY'
import sys, zipfile
zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])
PY
    for w in Regular Medium SemiBold Bold; do
        cp -f "${tmp}/fonts/ttf/Vazirmatn-${w}.ttf" "${FONT_DIR}/"
    done
    if [ -f "${tmp}/fonts/ttf/Vazirmatn[wght].ttf" ]; then
        cp -f "${tmp}/fonts/ttf/Vazirmatn[wght].ttf" "${FONT_DIR}/"
    fi
    rm -rf "${tmp}"
fi

echo "[assets] generating SoMaro art..."
python3 "${ROOT}/scripts/make_art.py" --profile "${PROFILE}" "$@"

if [ -f /usr/share/grub/unicode.pf2 ]; then
    mkdir -p "${PROFILE}/grub/fonts"
    cp -f /usr/share/grub/unicode.pf2 "${PROFILE}/grub/fonts/unicode.pf2"
else
    echo "[assets] warning: /usr/share/grub/unicode.pf2 not found (install grub on the build host)"
fi

# Keep a stable reference copy of the wallpaper outside the profile tree, so the
# boot-test wallpaper comparison can never lose its reference when the inject step
# deletes profile/airootfs/usr/share/wallpapers/somaro.
if [ -f "${PROFILE}/airootfs/usr/share/wallpapers/somaro/somaro-dark-glass.png" ]; then
  cp -f "${PROFILE}/airootfs/usr/share/wallpapers/somaro/somaro-dark-glass.png" /tmp/wall-ref.png
fi

echo "[assets] done."
