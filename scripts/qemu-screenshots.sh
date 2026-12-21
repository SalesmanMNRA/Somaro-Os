#!/usr/bin/env bash
# boot-test stub: unpack the gzip next to this file, check it, then run it.
set -eu
d="$(cd "$(dirname "$0")" && pwd)"
gz="$d/qemu-screenshots.sh.gz"
out="$d/qemu-run.sh"
[ -f "$gz" ] || { echo "missing $gz"; exit 1; }
gunzip -c "$gz" > "$out"
got="$(sha256sum "$out" | cut -d' ' -f1)"
want="ed32ab0007f401d9eaf8b0512209b6f5843dff19acf7f5bdca8e72a23ea89c38"
if [ "$got" != "$want" ]; then
  echo "boot script sha256 mismatch: got $got want $want"
  exit 1
fi
chmod +x "$out"
exec bash "$out" "$@"
