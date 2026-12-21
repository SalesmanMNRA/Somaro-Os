#!/usr/bin/env bash
# Boot-test entry point. The full script is stored gzipped beside this file so a
# bad hand-written paste can never corrupt it. This stub unpacks it, checks its
# sha256, and then runs it.
set -eu
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
T="$D/qemu-run.sh"
gunzip -c "$D/qemu-screenshots.sh.gz" > "$T"
S="$(sha256sum "$T" | awk '{print $1}')"
if [ "$S" != "627831e254906202a4a9e9ab5b3bec7a6efe8056b6b98fb0169d823f3e631efa" ]; then
  echo "FAIL: boot-test script sha256=$S"
  exit 1
fi
echo "SCRIPT DECODE OK: $(wc -l < "$T") lines sha256=$S"
exec bash "$T" "$@"
