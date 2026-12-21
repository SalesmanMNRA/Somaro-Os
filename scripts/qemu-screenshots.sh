#!/usr/bin/env bash
# boot-test stub: unpack the gzip next to this file, check it, then run it.
set -eu
d="$(cd "$(dirname "$0")" && pwd)"
gz="$d/qemu-screenshots.sh.gz"
out="$d/qemu-run.sh"
[ -f "$gz" ] || { echo "missing $gz"; exit 1; }
gunzip -c "$gz" > "$out"
got="$(sha256sum "$out" | cut -d' ' -f1)"
want="408d14de4cd7e3415077be09f32c30d3f7e4f4d1ba82b4450bd5d4c39e2f22d8"
if [ "$got" != "$want" ]; then
  echo "boot script sha256 mismatch: got $got want $want"
  exit 1
fi
chmod +x "$out"
exec bash "$out" "$@"
