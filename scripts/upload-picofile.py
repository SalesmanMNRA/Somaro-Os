#!/usr/bin/env python3
"""Upload files to picofile using the tus protocol and print a link per file."""
import base64
import os
import sys
import time
import urllib.request

UPLOAD_URL = "https://www.picofile.com/uploads"
CHUNK = 1024 * 1024


def b64(s):
    return base64.b64encode(s.encode()).decode()


ALLOWED_EXT = {".zip", ".7z", ".rar", ".tar.gz", ".mp4", ".pdf"}


def upload_name(path):
    name = os.path.basename(path)
    low = name.lower()
    if any(low.endswith(e) for e in ALLOWED_EXT):
        return name
    # picofile rejects many extensions; append .zip so the upload is accepted
    return name + ".zip"


def upload(path):
    size = os.path.getsize(path)
    name = os.path.basename(path)
    up_name = upload_name(path)
    # create upload
    req = urllib.request.Request(UPLOAD_URL, method="POST", data=b"")
    req.add_header("Tus-Resumable", "1.0.0")
    req.add_header("Upload-Length", str(size))
    req.add_header("Upload-Metadata", "filename %s,filetype %s" % (b64(up_name), b64("application/zip")))
    req.add_header("Content-Length", "0")
    req.add_header("Origin", "https://www.picofile.com")
    with urllib.request.urlopen(req) as r:
        loc = r.headers.get("Location")
    if not loc:
        raise RuntimeError("no Location header from picofile")
    if loc.startswith("/"):
        loc = "https://www.picofile.com" + loc
    # patch chunks
    offset = 0
    slug = None
    with open(path, "rb") as f:
        while offset < size:
            data = f.read(CHUNK)
            req = urllib.request.Request(loc, method="PATCH", data=data)
            req.add_header("Tus-Resumable", "1.0.0")
            req.add_header("Upload-Offset", str(offset))
            req.add_header("Content-Type", "application/offset+octet-stream")
            req.add_header("Content-Length", str(len(data)))
            with urllib.request.urlopen(req) as r:
                new_offset = r.headers.get("Upload-Offset")
                offset = int(new_offset) if new_offset else offset + len(data)
                if r.headers.get("Storage-Slug"):
                    slug = r.headers.get("Storage-Slug")
    if not slug:
        # try a HEAD to fetch slug
        req = urllib.request.Request(loc, method="HEAD")
        req.add_header("Tus-Resumable", "1.0.0")
        with urllib.request.urlopen(req) as r:
            slug = r.headers.get("Storage-Slug")
    if not slug:
        raise RuntimeError("no Storage-Slug returned for %s" % name)
    link = "https://www.picofile.com/f/%s/%s" % (slug, up_name)
    # verify
    time.sleep(1)
    vreq = urllib.request.Request(link, method="HEAD")
    with urllib.request.urlopen(vreq) as r:
        cl = r.headers.get("Content-Length")
        if cl and int(cl) != size:
            raise RuntimeError("size mismatch for %s: %s != %s" % (name, cl, size))
    print(link, flush=True)
    return link


def main():
    links = []
    for path in sys.argv[1:]:
        for attempt in range(3):
            try:
                links.append(upload(path))
                break
            except Exception as e:
                if attempt == 2:
                    raise
                time.sleep(5)
    # write links file next to parts if possible
    if os.path.dirname(sys.argv[1]):
        outdir = os.path.dirname(os.path.abspath(sys.argv[1]))
        with open(os.path.join(outdir, "picofile-links.txt"), "w") as f:
            f.write("\n".join(links) + "\n")


if __name__ == "__main__":
    main()
