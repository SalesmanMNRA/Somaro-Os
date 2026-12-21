#!/usr/bin/env bash
# boot-test stub: unpack the gzip next to this file, check it, then run it.
set -eu
d="$(cd "$(dirname "$0")" && pwd)"
gz="$d/qemu-screenshots.sh.gz"
out="$d/qemu-run.sh"
[ -f "$gz" ] || { echo "missing $gz"; exit 1; }
gunzip -c "$gz" > "$out"
got="$(sha256sum "$out" | cut -d' ' -f1)"
want="bced75566f16d0b7af25b1ad1ac550a23d05a2cde594b02246f52de843226b1d"
if [ "$got" != "$want" ]; then
  echo "boot script sha256 mismatch: got $got want $want"
  exit 1
fi
chmod +x "$out"
exec bash "$out" "$@"
