#!/usr/bin/env bash
# Reconstruct and run the full QEMU screenshot script from split parts.
D="$(cd "$(dirname "$0")" && pwd)"
cat "$D/qemu-screenshots.part1.sh" "$D/qemu-screenshots.part2.sh" > /tmp/somaro-qemu-run.sh
exec bash /tmp/somaro-qemu-run.sh "$@"
