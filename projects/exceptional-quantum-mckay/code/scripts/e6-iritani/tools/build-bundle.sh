#!/bin/bash
# build-bundle.sh PK -- assemble the cluster bundle e6-iritani-packrun in PK/bundle from PK/bundle-src (the SLURM layer), PK/tools/tasks.tsv,
# PK/tools/chain.tsv (from v4: the tasks that run one after another in one job, chain.sbatch), PK/tools/same-files.txt (from v4: the files the
# chain must reproduce, which summarize.sh compares with the shipped ones),
# PK/stage/e6-iritani (the package, as packed by pack-e6i.pl, with its README.txt and MANIFEST.sha256) and the project's scripts/data/e6/e6-group-data.m;
# identical data files inside the bundle are HARD LINKS (tar stores them once); then MANIFEST.sha256, the tarball and its md5.
set -e
# GENREADME (optional second argument): the project's gen-readme.pl, copied to tests/ for the format test (default: the scratchpad copy that
# built v4; the earlier relative path $PK/../../pkg/gen-readme.pl held only for a PK folder one level below the scratchpad)
PK="$1"; [ -d "$PK/bundle-src" ] && [ -d "$PK/stage/e6-iritani" ] || { echo "usage: build-bundle.sh PK [GENREADME]"; exit 2; }
GENREADME="${2:-<scratch-2>/scratchpad/pkg/gen-readme.pl}"
[ -f "$GENREADME" ] || { echo "no gen-readme.pl at $GENREADME (give its path as the second argument)"; exit 2; }
PROJ="/g/My Drive/Projects/TypeECRC"
B="$PK/bundle/e6-iritani-packrun"
rm -rf "$PK/bundle"; mkdir -p "$B/tests" "$B/scripts/data/e6"
for f in submit.sh task.sbatch chain.sbatch summary.sbatch status.sh summarize.sh make-manifest.sh run-guarded.sh tc-launch.wls README.txt VERSION; do cp "$PK/bundle-src/$f" "$B/$f"; done
cp "$PK/bundle-src/tests/"*.sh "$B/tests/"
cp "$GENREADME" "$B/tests/gen-readme.pl"
cp "$PK/tools/tasks.tsv" "$B/tasks.tsv"
cp "$PK/tools/chain.tsv" "$B/chain.tsv"
cp "$PK/tools/same-files.txt" "$B/same-files.txt"
cp "$PROJ/scripts/data/e6/e6-group-data.m" "$B/scripts/data/e6/e6-group-data.m"
(cd "$PK/stage" && tar cf - e6-iritani) | (cd "$B/scripts" && tar xf -)
chmod +x "$B"/*.sh "$B"/*.sbatch "$B"/tests/*.sh
# hard links for identical files under scripts/e6-iritani/data (the first path in sorted order keeps the data, the others link to it)
n=0
while read -r h f; do
  if [ "$h" = "$prevh" ]; then rm -f "$f"; ln "$first" "$f"; n=$((n + 1)); else prevh="$h"; first="$f"; fi
done < <(cd "$B" && find scripts/e6-iritani/data -type f -size +100k -print0 | xargs -0 sha256sum | sed 's/ \*/  /' | sort -k1,1 -k2,2 | awk '{ print $1, $2 }' | sed "s|  *| $B/|")
echo "[build] $n duplicate data files hard-linked"
(cd "$B" && bash make-manifest.sh)
(cd "$PK/bundle" && tar czf e6-iritani-packrun.tar.gz e6-iritani-packrun && md5sum e6-iritani-packrun.tar.gz > e6-iritani-packrun.tar.gz.md5)
ls -la "$PK/bundle"
cat "$PK/bundle/e6-iritani-packrun.tar.gz.md5"
