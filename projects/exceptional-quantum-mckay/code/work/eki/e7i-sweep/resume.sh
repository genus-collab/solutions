#!/bin/bash
# resume.sh RAYS [TAG H [T DTS DELTA DD]] -- resubmit some rays of the E7 sweep (e.g. after the time limit) and the fit after them.
#   RAYS: the array indices, SLURM syntax, e.g. "3" or "2,5-7".  The other arguments MUST be those of the original submit.sh call
#   (the defaults are the same).  Each ray resumes from its checkpoint data/e7lg-lr-r<i><TAG>-ckpt.m (written after every sample): the
#   samples before it are kept, the continuation goes on from the last sample.  A checkpoint with other parameters is ignored.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE" || exit 126
RAYS="${1:?usage: resume.sh RAYS [TAG H T DTS DELTA DD]}"
DEF_DD='{1,1,1,2,3,4,5}'   # (a default with braces must not be written inside ${...:-...}: bash ends the expansion at the first "}")
TAG="${2:-_h1}"; H="${3:--1/50-I}"; T="${4:-20}"; DTS="${5:-1/4}"; DELTA="${6:-1/10}"; DD="${7:-$DEF_DD}"
case "$TAG" in -*) echo "[resume] the tag must not start with '-'"; exit 2;; esac
mkdir -p logs data
for f in data/e7lg-lr-r*"$TAG"-ckpt.m; do [ -e "$f" ] && echo "[resume] checkpoint present: $f"; done
export T DTS H DD DELTA TAG
export MODULE_LOAD="${MODULE_LOAD:-}" WOLFRAMSCRIPT="${WOLFRAMSCRIPT:-wolframscript}"
[ -n "${SIDES:-}" ] && export SIDES
jid=$(sbatch --parsable --array="$RAYS" --export=ALL sweep.sbatch) || exit 1
echo "[resume] sweep array job $jid (rays $RAYS, tag $TAG)"
fid=$(sbatch --parsable --dependency=afterok:$jid --export=ALL fit.sbatch) || exit 1
echo "[resume] fit job $fid (after $jid; it reads all eight result files, so it succeeds once every ray has finished)"
