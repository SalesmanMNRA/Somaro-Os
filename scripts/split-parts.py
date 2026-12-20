#!/usr/bin/env python3
"""Split an ISO into 1900 MB slices, each wrapped in its own real zip archive.

Each part is a genuine zip (ZIP_STORED) so picofile's content-signature check
passes. The zip holds one member named "...partN.bin". Download all parts,
extract, and concatenate the .bin files in order to rebuild the ISO.
"""
import os
import sys
import zipfile
import shutil

SLICE = 1900 * 1024 * 1024
MAX_PART_BYTES = 2 * 1024 * 1024 * 1024  # 2 GiB
BASE_NAME = "SoMaro 1.00.1 Early Access"


def main():
    if len(sys.argv) != 3:
        print("usage: split-parts.py <iso> <outdir>", file=sys.stderr)
        sys.exit(2)
    iso_path = sys.argv[1]
    outdir = sys.argv[2]
    os.makedirs(outdir, exist_ok=True)

    size = os.path.getsize(iso_path)
    total_parts = (size + SLICE - 1) // SLICE

    with open(iso_path, "rb") as src:
        for i in range(1, total_parts + 1):
            free = shutil.disk_usage(outdir).free
            if free < 2 * SLICE:
                print("not enough free disk space for part %d" % i, file=sys.stderr)
                sys.exit(1)

            bin_name = "%s.part%d.bin" % (BASE_NAME, i)
            zip_name = "%s.part%d.zip" % (BASE_NAME, i)
            bin_path = os.path.join(outdir, bin_name)
            zip_path = os.path.join(outdir, zip_name)

            # write raw slice
            written = 0
            with open(bin_path, "wb") as bf:
                while written < SLICE:
                    to_read = min(SLICE - written, 1024 * 1024)
                    data = src.read(to_read)
                    if not data:
                        break
                    bf.write(data)
                    written += len(data)

            if written == 0:
                if os.path.exists(bin_path):
                    os.remove(bin_path)
                break

            # wrap in a real zip (stored, no compression)
            with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_STORED, allowZip64=True) as zf:
                zf.write(bin_path, arcname=bin_name, compress_type=zipfile.ZIP_STORED)

            # delete raw slice right after zip is written
            os.remove(bin_path)

            zsize = os.path.getsize(zip_path)
            print("%s %d" % (zip_name, zsize), flush=True)
            if zsize >= MAX_PART_BYTES:
                print("part zip too large: %s (%d bytes)" % (zip_name, zsize), file=sys.stderr)
                sys.exit(1)

    for i in range(1, total_parts + 1):
        p = os.path.join(outdir, "%s.part%d.zip" % (BASE_NAME, i))
        if not os.path.isfile(p):
            print("missing part: %s" % p, file=sys.stderr)
            sys.exit(1)


if __name__ == "__main__":
    main()
