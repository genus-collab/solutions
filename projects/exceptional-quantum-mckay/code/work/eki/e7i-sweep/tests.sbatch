#!/bin/bash
# tests.sbatch -- the validation of the E7 continuation before the sweep: every ray with the initial detour ABOVE and BELOW its special point,
# continued to a short T (default 3/2).  SLURM array 0-15: task 2(i-1) = ray i above (tag <TTAG>a), task 2(i-1)+1 = ray i below (tag <TTAG>b).
# Each task writes data/e7lg-lr-r<i><TTAG>a.m or ...b.m (and a checkpoint after every sample) and logs/e7lg-lr-r<i><TTAG>a.log / b.log.
# The dependent job sidecheck.sbatch compares the two sides of every ray and prints the recommended SIDES for submit.sh.
#SBATCH --job-name=e7i-tests
#SBATCH --array=0-15
#SBATCH --time=12:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --output=logs/tests-%A-%a.out
#SBATCH --error=logs/tests-%A-%a.err
## ---- adjust to the cluster (uncomment / edit): ----
## #SBATCH --partition=general
## #SBATCH --account=myaccount

set -u
# SLURM runs a COPY of this script from its spool directory, so the bundle directory is the submission directory (submit*.sh cd there first)
HERE="${SLURM_SUBMIT_DIR:-$(cd "$(dirname "$0")" && pwd)}"
cd "$HERE" || exit 126
[ -n "${MODULE_LOAD:-}" ] && module load ${MODULE_LOAD}
WOLFRAMSCRIPT="${WOLFRAMSCRIPT:-wolframscript}"

IDX="${SLURM_ARRAY_TASK_ID:-0}"
I=$(( IDX / 2 + 1 ))                                   # the ray 1..8
if [ $(( IDX % 2 )) -eq 0 ]; then SIDE=1; S=a; else SIDE=-1; S=b; fi
T="${T:-3/2}"                   # the end of the path (short: a validation)
DTS="${DTS:-1/4}"               # the sample spacing in t
H="${H:--1/50-I}"               # h = 2 nu/z (Mathematica syntax; Re h < 0)
DEF_DD='{1,1,1,2,3,4,5}'; DD="${DD:-$DEF_DD}"     # the direction d (Dynkin labels): the same as for the sweep
DELTA="${DELTA:-1/10}"          # the clearance of the contour from the singular points
TTAG="${TTAG:-_t}"              # the tags are <TTAG>a (detour above) and <TTAG>b (below)
LIMIT="${LIMIT:-42000}"         # the hard limit inside the kernel (seconds), below the SLURM time limit
TAG="$TTAG$S"
DD_RE='^[{][-0-9, ]+[}]$'; [[ "$DD" =~ $DD_RE ]] || { echo "[tests] the direction DD is not a list of integers in braces: $DD"; exit 2; }

echo "[tests] $(date): host $(hostname), ray $I, detour side $SIDE, T = $T, samples every $DTS, h = $H, d = $DD, delta = $DELTA, tag $TAG, limit $LIMIT s"
# the start-up guard (staggered start, retry if the kernel fails before the launcher runs): see run-guarded.sh
bash "$HERE/run-guarded.sh" "$HERE/logs/e7lg-lr-r$I$TAG.log" $((20 * IDX)) "$WOLFRAMSCRIPT" -file "$HERE/tc-launch.wls" "$LIMIT" "$HERE/eklg-lr.wls" 7 "$I" "$DD" "$T" "$H" "$DTS" "$DELTA" "$TAG" "$SIDE"
rc=$?
echo "[tests] $(date): ray $I side $SIDE ended with exit $rc; $(tail -n 1 "$HERE/logs/e7lg-lr-r$I$TAG.log")"
exit $rc
