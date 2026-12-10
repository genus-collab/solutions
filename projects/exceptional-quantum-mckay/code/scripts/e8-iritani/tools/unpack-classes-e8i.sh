#!/usr/bin/env bash
# unpack-classes-e8i.sh -- the tool entry e8i-unpack-classes of scripts/e8-iritani (decision Q3 of 20 Oct 2026, finding F4).
# Unpacks the package's verbatim copy of the class copy-back, e8-iritani/data/project/cluster/e8-thim-classes-back.tar.gz (sha256 cc74ed7c...,
# the Stanage copy-back of the e8-thim-classes bundle: the 17 class files of the certified run's defdata, their inventory and collection),
# with --strip-components=1 into scripts/out/e8-iritani/unpack/e8-thim-classes, the folder that the original runs read as
#   <user home>/tc-local/cluster/e8-thim-classes      (o4-stanage.log: the arguments dir=, coll=)
#   <session scratchpad>/s114/classes-back                (e8-s114: CLASSES)
#   <O2 tree>/work/route2e8/o2/s215/classes-back          (e8-s215: CLASSES, its default)
# and which the package header names @classes (arguments) and unpack/e8-thim-classes (the classes-back aliases of tools/maps-e8i.tsv).
# Nothing is written outside scripts/out/e8-iritani; the project's cluster/ and <user home>/tc-local are never touched.
# One PASS or FAIL line per check, a control that must be detected, ALL CHECKS PASSED or SOME CHECKS FAILED; exit 0 iff all pass.
set -u
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; PKG_IROOT="$(dirname "$HERE")"; PKG_OUT="$(dirname "$PKG_IROOT")/out/e8-iritani"
TB="$PKG_IROOT/data/project/cluster/e8-thim-classes-back.tar.gz"; LIST="$HERE/classes-e8i.sha256"; DEST="$PKG_OUT/unpack/e8-thim-classes"
PIN=cc74ed7cc4167e908f943069d2aaba06c911a05cfc74cf419b00c9f251c216c4
np=0; nf=0
ck() { if [ "$1" = 0 ]; then np=$((np+1)); echo "PASS  $2"; else nf=$((nf+1)); echo "FAIL  $2"; fi; }
echo "unpack-classes-e8i.sh  $(date '+%Y-%m-%d %H:%M:%S');  tarball $TB;  into $DEST"
s="$(sha256sum "$TB" 2>/dev/null | cut -c1-64)"; [ "$s" = "$PIN" ]; ck $? "the class tarball has the pinned sha256 cc74ed7c... (got ${s:-none})"
[ -f "$LIST" ]; ck $? "the member list tools/classes-e8i.sha256 is present ($(grep -c . "$LIST" 2>/dev/null) files)"
rm -rf "$DEST"; mkdir -p "$DEST"
tar --force-local -xzf "$TB" --strip-components=1 -C "$DEST"; ck $? "the tarball unpacks with --strip-components=1"
bad="$(cd "$DEST" && tr -d '\r' < "$LIST" | sha256sum -c --quiet 2>&1 | head -n 5)"; [ -z "$bad" ]; ck $? "every unpacked file has the sha256 of the member list${bad:+ ($bad)}"
nl="$(grep -c . "$LIST")"; nu="$(cd "$DEST" && find . -type f | wc -l | tr -d ' ')"; [ "$nl" = "$nu" ]; ck $? "the unpack holds exactly the $nl files of the list (found $nu)"
nc="$(ls "$DEST/work/route2e8/thim/data/classes" 2>/dev/null | grep -c '^e8thim-class-.*\.m$')"; [ "$nc" = 17 ]; ck $? "the 17 class files are in work/route2e8/thim/data/classes (found $nc)"
[ -f "$DEST/data/e8thim-classes-inventory.txt" ] && [ -f "$DEST/data/e8thim-classes-collected.m" ]; ck $? "the inventory and the collection are in data/"
# control: one altered byte in a copy of a class file must be refused by the member list
CT="$PKG_OUT/unpack/control-e8-thim-classes"; rm -rf "$CT"; mkdir -p "$CT"; cp -r "$DEST/." "$CT/"
f1="$(ls "$CT/work/route2e8/thim/data/classes" | head -n 1)"; printf 'X' | dd of="$CT/work/route2e8/thim/data/classes/$f1" bs=1 seek=100 count=1 conv=notrunc 2>/dev/null
cbad="$(cd "$CT" && tr -d '\r' < "$LIST" | sha256sum -c --quiet 2>&1 | grep -c 'FAILED')"; rm -rf "$CT"
if [ "$cbad" -ge 1 ]; then np=$((np+1)); echo "PASS  CONTROL detected: a class file with one altered byte ($f1) is refused by the member list"; else nf=$((nf+1)); echo "FAIL  CONTROL NOT detected: a class file with one altered byte ($f1) passes the member list"; fi
echo "=== SUMMARY  checks: $np passed, $nf failed"
if [ "$nf" = 0 ]; then echo "ALL CHECKS PASSED"; exit 0; else echo "SOME CHECKS FAILED"; exit 1; fi
