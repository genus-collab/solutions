#!/bin/bash
# submit-tests.sh [TTAG [T H DTS DELTA DD]] -- submit the E7 validation tests (8 rays x 2 detour sides, array 0-15) and their summary.
#   defaults: TTAG _t (tags _ta = above, _tb = below), T 3/2, H "-1/50-I", DTS 1/4, DELTA 1/10, DD {1,1,1,2,3,4,5} (the sweep's values)
#   the summary (sidecheck.sbatch) runs after all sixteen tasks, whatever their exit codes, and prints the recommended SIDES for submit.sh.
# MODULE_LOAD / WOLFRAMSCRIPT as for submit.sh.
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE" || exit 126
DEF_DD='{1,1,1,2,3,4,5}'   # (a default with braces must not be written inside ${...:-...}: bash ends the expansion at the first "}")
TTAG="${1:-_t}"; T="${2:-3/2}"; H="${3:--1/50-I}"; DTS="${4:-1/4}"; DELTA="${5:-1/10}"; DD="${6:-$DEF_DD}"
case "$TTAG" in -*) echo "[submit-tests] the tag must not start with '-' (wolframscript would read it as an option)"; exit 2;; esac
mkdir -p logs data
# the parameters are EXPORTED from this shell and propagated by --export=ALL (sbatch --export=ALL,VAR=value would split DD at its commas)
export TTAG T H DTS DELTA DD
export MODULE_LOAD="${MODULE_LOAD:-}" WOLFRAMSCRIPT="${WOLFRAMSCRIPT:-wolframscript}"
jid=$(sbatch --parsable --export=ALL tests.sbatch) || exit 1
echo "[submit-tests] tests array job $jid (8 rays x 2 sides, tags ${TTAG}a / ${TTAG}b, T = $T, h = $H, samples every $DTS, delta = $DELTA, d = $DD)"
sid=$(sbatch --parsable --dependency=afterany:$jid --export=ALL sidecheck.sbatch) || exit 1
echo "[submit-tests] summary job $sid (after $jid, whatever the exit codes); read logs/e7lg-sidecheck$TTAG.log"
