#!/usr/bin/env bash
set -e
ISO="$1"
xorriso -indev "$ISO" -report_el_torito as_mkisofs
xorriso -osirrox on -indev "$ISO" -ls /somaro/x86_64/airootfs.sfs
echo "ISO OK: $ISO"
