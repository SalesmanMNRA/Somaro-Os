#!/usr/bin/env bash
set -eux
useradd -m builder 2>/dev/null || true
chown -R builder:builder packages
mkdir -p localrepo
for pkg in packages/*/; do
  echo "=== building $pkg ==="
  name=$(basename "$pkg")
  if ! sudo -u builder bash -c "cd '$pkg' && makepkg -s --noconfirm --nodeps" > "/tmp/$name.log" 2>&1; then
    echo "--- makepkg failed for $pkg ---"
    tail -80 "/tmp/$name.log"
    exit 1
  fi
  cp "$pkg"/*.pkg.tar.* localrepo/
done
cd localrepo
repo-add somaro.db.tar.zst *.pkg.tar.zst
