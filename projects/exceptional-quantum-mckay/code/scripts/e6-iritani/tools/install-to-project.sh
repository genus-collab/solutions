#!/bin/bash
# install-to-project.sh PK -- copy the packed folder PK/stage/e6-iritani to the project as scripts/e6-iritani (which must NOT exist yet), then
# verify the copy against its own MANIFEST.sha256 and against the staged folder.  Writes nothing else in the project.
set -u
PK="$1"
SRC="$PK/stage/e6-iritani"
DST="/g/My Drive/Projects/TypeECRC/scripts/e6-iritani"
[ -d "$SRC" ] || { echo "no staged folder $SRC"; exit 2; }
if [ -e "$DST" ]; then echo "REFUSED: $DST exists"; exit 3; fi
(cd "$SRC/.." && tar cf - e6-iritani) | (cd "/g/My Drive/Projects/TypeECRC/scripts" && tar xf -) || { echo "copy failed"; exit 1; }
cd "$DST" || exit 1
sha256sum -c --quiet MANIFEST.sha256 && echo "MANIFEST OK in the project: $(grep -c . MANIFEST.sha256) files + MANIFEST.sha256"
cmp -s "$SRC/MANIFEST.sha256" "$DST/MANIFEST.sha256" && echo "the project's MANIFEST.sha256 is the staged one"
n1=$(find "$SRC" -type f | wc -l); n2=$(find "$DST" -type f | wc -l); echo "files: staged $n1, project $n2"
[ "$n1" = "$n2" ] || { echo "FILE COUNT DIFFERS"; exit 1; }
sha256sum MANIFEST.sha256
