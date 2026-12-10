#!/bin/bash
# submit.sh [TAG H [T DTS DELTA DD]] -- submit the eight-ray E7 sweep as an array job and the fit as a dependent job.
#   defaults: TAG _h1, H "-1/50-I", T 20, DTS 1/4, DELTA 1/10, DD {1,1,1,2,3,4,5}
#   a second value of h:  bash submit.sh _h2 "-1/50-I/2"
# The environment variables MODULE_LOAD (e.g. "Mathematica/14.0"), WOLFRAMSCRIPT (full path) and SIDES (the detour sides of the eight rays,
# default "1:1:1:1:1:1:1:1", colon-separated) are passed through to the jobs.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE" || exit 126
DEF_DD='{1,1,1,2,3,4,5}'   # (a default with braces must not be written inside ${...:-...}: bash ends the expansion at the first "}")
TAG="${1:-_h1}"; H="${2:--1/50-I}"; T="${3:-20}"; DTS="${4:-1/4}"; DELTA="${5:-1/10}"; DD="${6:-$DEF_DD}"
case "$TAG" in -*) echo "[submit] the tag must not start with '-' (wolframscript would read it as an option)"; exit 2;; esac
mkdir -p logs data
# the parameters are EXPORTED from this shell and propagated by --export=ALL: sbatch --export=ALL,VAR=value splits on commas, which would cut
# the direction DD = {1,1,1,2,3,4,5} at its first comma (SchedMD bug 4213)
export T DTS H DD DELTA TAG
export MODULE_LOAD="${MODULE_LOAD:-}" WOLFRAMSCRIPT="${WOLFRAMSCRIPT:-wolframscript}"
[ -n "${SIDES:-}" ] && export SIDES
jid=$(sbatch --parsable --export=ALL sweep.sbatch) || exit 1
echo "[submit] sweep array job $jid (rays 1-8, tag $TAG, h = $H, T = $T, samples every $DTS, delta = $DELTA, d = $DD)"
fid=$(sbatch --parsable --dependency=afterok:$jid --export=ALL fit.sbatch) || exit 1
echo "[submit] fit job $fid (after $jid)"
echo "[submit] results: data/e7lg-lr-r<i>$TAG.m (eight files), data/e7lg-lrfit$TAG.m, logs/e7lg-lr-r<i>$TAG.log, logs/e7lg-lrfit$TAG.log"
