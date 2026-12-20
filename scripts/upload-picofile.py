#!/usr/bin/env python3
"""Upload files to picofile with tus. Prints one download link per file.

Facts that matter (checked against the live site):
- Picofile validates the file content signature, so a ".zip" name needs a
  real zip inside. Our parts are real zips (built with zipfile), so this works.
- The Storage-Slug header (the link id) comes back on the LAST chunk PATCH.
- The download link is https://www.picofile.com/f/<slug>/<name> and returns 200.
"""
import base64
import os
import sys
import time
import urllib.error
import urllib.request

UPLOAD_URL = "https://www.picofile.com/uploads"
CHUNK = 25 * 1024 * 1024
ORIGIN = "https://www.picofile.com"


def b64(s):
    return base64.b64encode(s.encode()).decode()


def link_ok(link):
    req = urllib.request.Request(link, method="GET")
    req.add_header("User-Agent", "Mozilla/5.0")
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return r.status == 200
    except Exception:
        return False


def upload(path):
    size = os.path.getsize(path)
    name = os.path.basename(path)
    req = urllib.request.Request(UPLOAD_URL, method="POST", data=b"")
    req.add_header("Tus-Resumable", "1.0.0")
    req.add_header("Upload-Length", str(size))
    req.add_header("Upload-Metadata",
                   "filename %s,filetype %s" % (b64(name), b64("application/zip")))
    req.add_header("Content-Length", "0")
    req.add_header("Origin", ORIGIN)
    req.add_header("Referer", ORIGIN + "/")
    with urllib.request.urlopen(req, timeout=60) as r:
        loc = r.headers.get("Location")
    if not loc:
        raise RuntimeError("no Location header for %s" % name)
    if loc.startswith("/"):
        loc = ORIGIN + loc

    offset = 0
    slug = None
    last_status = None
    with open(path, "rb") as f:
        while offset < size:
            data = f.read(CHUNK)
            req = urllib.request.Request(loc, method="PATCH", data=data)
            req.add_header("Tus-Resumable", "1.0.0")
            req.add_header("Upload-Offset", str(offset))
            req.add_header("Content-Type", "application/offset+octet-stream")
            req.add_header("Content-Length", str(len(data)))
            req.add_header("Origin", ORIGIN)
            req.add_header("Referer", ORIGIN + "/")
            with urllib.request.urlopen(req, timeout=300) as r:
                new_offset = r.headers.get("Upload-Offset")
                offset = int(new_offset) if new_offset else offset + len(data)
                last_status = r.headers.get("Storage-Result")
                if r.headers.get("Storage-Slug"):
                    slug = r.headers.get("Storage-Slug")
    if last_status not in (None, "stored"):
        raise RuntimeError("picofile rejected %s (storage result: %s)" % (name, last_status))
    if not slug:
        # a zero length PATCH at the final offset often returns the slug
        try:
            req = urllib.request.Request(loc, method="PATCH", data=b"")
            req.add_header("Tus-Resumable", "1.0.0")
            req.add_header("Upload-Offset", str(offset))
            req.add_header("Content-Type", "application/offset+octet-stream")
            req.add_header("Content-Length", "0")
            req.add_header("Origin", ORIGIN)
            with urllib.request.urlopen(req, timeout=60) as r:
                slug = r.headers.get("Storage-Slug")
        except Exception:
            pass
    if not slug:
        raise RuntimeError("no Storage-Slug returned for %s" % name)
    link = "%s/f/%s/%s" % (ORIGIN, slug, name)
    for _ in range(10):
        if link_ok(link):
            print(link, flush=True)
            return link
        time.sleep(5)
    raise RuntimeError("link not live for %s: %s" % (name, link))


def main():
    links = []
    for path in sys.argv[1:]:
        for attempt in range(3):
            try:
                links.append(upload(path))
                break
            except Exception as e:
                print("attempt %d failed for %s: %s" % (attempt + 1, path, e), file=sys.stderr, flush=True)
                if attempt == 2:
                    raise
                time.sleep(10)
    outdir = os.path.dirname(os.path.abspath(sys.argv[1]))
    with open(os.path.join(outdir, "picofile-links.txt"), "w") as f:
        f.write("\n".join(links) + "\n")


if __name__ == "__main__":
    main()
