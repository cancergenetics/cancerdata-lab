#!/usr/bin/env bash
#
# make-static-snapshot.sh
#
# Produce a root-relative static snapshot of the live site for hosting at the
# domain root (e.g. https://cancerdata.ucd.ie/) instead of GitHub Pages.
#
# It downloads the built site from the `gh-pages` branch, rewrites the Jekyll
# baseurl paths (/cancerdata-lab/... -> /...) and the GitHub Pages host
# (https://cancergenetics.github.io/cancerdata-lab -> https://<DOMAIN>), then
# zips the result with index.html at the archive root.
#
# Requirements: git, python3, zip (all preinstalled on macOS).
#
# Usage:
#   tools/make-static-snapshot.sh [OUTPUT_ZIP]
#
#   OUTPUT_ZIP   where to write the zip (default: ./cancerdata-ucd-static.zip)
#
# Env overrides:
#   DOMAIN   public domain the snapshot will be served from (default cancerdata.ucd.ie)
#   REPO     git URL to pull the built site from (default this project's origin)
#   BASEURL  the Jekyll baseurl in the build (default cancerdata-lab)
#
# NOTE: the snapshot is a point-in-time copy. Regenerate it after every push
# once GitHub Actions has finished building (give it a few minutes).

set -euo pipefail

OUT="${1:-$(pwd)/cancerdata-ucd-static.zip}"
# Make OUT absolute.
case "$OUT" in
  /*) : ;;
  *)  OUT="$(pwd)/$OUT" ;;
esac

DOMAIN="${DOMAIN:-cancerdata.ucd.ie}"
BASEURL="${BASEURL:-cancerdata-lab}"
REPO="${REPO:-https://github.com/cancergenetics/cancerdata-lab.git}"

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

echo "Cloning gh-pages from $REPO ..."
git clone --depth 1 --branch gh-pages --quiet "$REPO" "$WORK/site"
rm -rf "$WORK/site/.git"
rm -f "$WORK/site/SETUP.md"   # template dev-doc, not part of the public site

echo "Rewriting paths (/$BASEURL/ -> /) and host (-> https://$DOMAIN) ..."
BASEURL="$BASEURL" DOMAIN="$DOMAIN" python3 -I - "$WORK/site" <<'PY'
import os, re, sys

site    = sys.argv[1]
baseurl = os.environ["BASEURL"]
domain  = os.environ["DOMAIN"]
TEXT_EXT = {".html", ".css", ".xml", ".js", ".json", ".txt", ".svg", ".md"}

host_subs = [
    (f"https://cancergenetics.github.io/{baseurl}", f"https://{domain}"),
    (f"http://cancergenetics.github.io/{baseurl}",  f"https://{domain}"),
    ("https://cancergenetics.github.io", f"https://{domain}"),
]
# Lookbehind (?<![\w.:]) keeps full URLs like github.com/.../<baseurl> untouched.
re_slash = re.compile(r"(?<![\w.:])/" + re.escape(baseurl) + r"/")
re_bare  = re.compile(r"(?<![\w.:])/" + re.escape(baseurl) + r"(?=[\"'\s,)>])")

changed = 0
for root, _dirs, files in os.walk(site):
    for fn in files:
        if os.path.splitext(fn)[1].lower() not in TEXT_EXT:
            continue
        p = os.path.join(root, fn)
        try:
            with open(p, encoding="utf-8") as fh:
                t = fh.read()
        except (UnicodeDecodeError, OSError):
            continue
        orig = t
        for a, b in host_subs:
            t = t.replace(a, b)
        t = re_slash.sub("/", t)
        t = re_bare.sub("/", t)
        if t != orig:
            with open(p, "w", encoding="utf-8") as fh:
                fh.write(t)
            changed += 1
print(f"  rewrote {changed} files")
PY

# Sanity check: no root-relative baseurl refs should remain.
if grep -rqE "[\"'(> ]/$BASEURL" "$WORK/site" 2>/dev/null; then
  echo "WARNING: residual /$BASEURL references remain:" >&2
  grep -rnE "[\"'(> ]/$BASEURL" "$WORK/site" 2>/dev/null | head >&2
fi

echo "Zipping -> $OUT"
rm -f "$OUT"
( cd "$WORK/site" && zip -rq "$OUT" . )

echo "Done. $(du -h "$OUT" | cut -f1)  $OUT"
echo "Unzip so index.html sits at your web root; serve at the domain root."
