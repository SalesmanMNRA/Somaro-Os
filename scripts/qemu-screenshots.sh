#!/usr/bin/env bash
# Boot-test entry point. The full script is stored gzipped+base64 next to this
# file so it can never be mangled by a hand-written paste. This stub decodes it,
# checks its sha256, and then runs it.
set -eu
D="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
T="$D/qemu-run.sh"
base64 -d "$D/bt.b64.gz" | gunzip -c > "$T"
S="$(sha256sum "$T" | awk '{print $1}')"
if [ "$S" != "a5ed28adcab87d518c4925c213819919dcf4a2ea3e39b00f9f54467dc5614cb0" ]; then
  echo "FAIL: decoded boot-test script sha256=$S"
  exit 1
fi
echo "SCRIPT DECODE OK: $(wc -l < "$T") lines sha256=$S"
exec bash "$T" "$@"
