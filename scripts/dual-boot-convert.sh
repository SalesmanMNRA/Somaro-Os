#!/usr/bin/env bash
set -euo pipefail
DEV="${1:-}"
if [ -z "$DEV" ]; then
  echo "usage: sudo dual-boot-convert.sh /dev/sdXN"; exit 1
fi
ntfsfix "$DEV" || true
mkdir -p /mnt/shared
mount -t ntfs-3g "$DEV" /mnt/shared
echo "Mounted at /mnt/shared."
echo "UUID=$(blkid -s UUID -o value "$DEV") /mnt/shared ntfs-3g defaults,uid=1000,gid=1000,umask=022 0 0"
