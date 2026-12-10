#!/bin/bash
# finish-stage.sh PK -- after pack-e6i.pl: the package's README.txt and MANIFEST.sha256 (every file of the folder except the top-level
# MANIFEST.sha256 itself -- the MANIFEST.sha256 of the certificate, data/route2/vtrack/final-out/MANIFEST.sha256, is covered -- then verified)
set -e
PK="$1"; S="$PK/stage/e6-iritani"
cp "$PK/README-e6-iritani.txt" "$S/README.txt"
(cd "$S" && find . -type f ! -path ./MANIFEST.sha256 ! -path './MANIFEST.sha256.tmp*' -printf '%P\0' | LC_ALL=C sort -z | xargs -0 -r sha256sum -b > MANIFEST.sha256.tmp \
  && mv -f MANIFEST.sha256.tmp MANIFEST.sha256 && sha256sum -c --quiet MANIFEST.sha256 \
  && echo "[finish-stage] MANIFEST.sha256: $(grep -c . MANIFEST.sha256) files, verified; nested manifests covered: $(grep -c '/MANIFEST.sha256$' MANIFEST.sha256)")
