#!/usr/bin/env bash
# Boot-test entry point. The full script is stored gzipped beside this file so a
# bad hand-written paste can never corrupt it. This stub unpacks it, checks its
# sha256, and then runs it.
set -eu
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
T="$D/qemu-run.sh"
gunzip -c "$D/qemu-screenshots.sh.gz" > "$T"
S="$(sha256sum "$T" | awk '{print $1}')"
if [ "$S" != "a5ed28adcab87d518c4925c213819919dcf4a2ea3e39b00f9f54467dc5614cb0" ]; then
  echo "FAIL: boot-test script sha256=$S"
  exit 1
fi
echo "SCRIPT DECODE OK: $(wc -l < "$T") lines sha256=$S"
exec bash "$T" "$@"
