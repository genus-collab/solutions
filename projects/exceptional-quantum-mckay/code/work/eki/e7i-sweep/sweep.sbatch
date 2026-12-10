#!/bin/bash
# sweep.sbatch -- the large-radius continuation of the eight ray periods of the E7 mirror curve, one task per ray (SLURM array 1-8).
# Each task runs eklg-lr.wls (type 7) under tc-launch.wls (a hard wall-clock limit inside the kernel) and writes data/e7lg-lr-r<i><TAG>.m.
# Parameters are taken from the environment (sbatch --export=ALL,T=...,...), with the defaults below.
#SBATCH --job-name=e7i-sweep
#SBATCH --array=1-8
#SBATCH --time=48:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --output=logs/sweep-%A-%a.out
#SBATCH --error=logs/sweep-%A-%a.err
## ---- adjust to the cluster (uncomment / edit): ----
## #SBATCH --partition=general
## #SBATCH --account=myaccount

set -u
# SLURM runs a COPY of this script from its spool directory, so the bundle directory is the submission directory (submit*.sh cd there first)
HERE="${SLURM_SUBMIT_DIR:-$(cd "$(dirname "$0")" && pwd)}"
cd "$HERE" || exit 126
## the Mathematica installation: adjust the module name, or set WOLFRAMSCRIPT to the full path of wolframscript
[ -n "${MODULE_LOAD:-}" ] && module load ${MODULE_LOAD}
WOLFRAMSCRIPT="${WOLFRAMSCRIPT:-wolframscript}"

I="${SLURM_ARRAY_TASK_ID:-1}"   # the ray: the I-th chosen ray {k, m} of Part B (data/e7lg-rays.m)
T="${T:-20}"                    # the end of the path X = xi + t d
DTS="${DTS:-1/4}"               # the sample spacing in t
H="${H:--1/50-I}"               # h = 2 nu/z (Mathematica syntax; Re h < 0)
DEF_DD='{1,1,1,2,3,4,5}'; DD="${DD:-$DEF_DD}"     # the direction d (Dynkin labels)
DELTA="${DELTA:-1/10}"          # the clearance of the contour from the singular points
TAG="${TAG:-_h1}"               # the label of the output file data/e7lg-lr-r<I><TAG>.m (must not start with "-")
SIDES="${SIDES:-1:1:1:1:1:1:1:1}"   # the detour side of each ray (+1 above, -1 below), rays 1..8, colon-separated
LIMIT="${LIMIT:-170000}"        # the hard limit inside the kernel (seconds), below the SLURM time limit of 48 h
SIDE=$(echo "$SIDES" | cut -d: -f"$I")
DD_RE='^[{][-0-9, ]+[}]$'; [[ "$DD" =~ $DD_RE ]] || { echo "[sweep] the direction DD is not a list of integers in braces: $DD"; exit 2; }
case "$SIDE" in 1|-1) ;; *) echo "[sweep] the detour side of ray $I is not 1 or -1: $SIDE (SIDES = $SIDES)"; exit 2;; esac

echo "[sweep] $(date): host $(hostname), ray $I (detour side $SIDE), T = $T, samples every $DTS, h = $H, d = $DD, delta = $DELTA, tag $TAG, limit $LIMIT s"
# the start-up guard (staggered start, retry if the kernel fails before the launcher runs): see run-guarded.sh
bash "$HERE/run-guarded.sh" "$HERE/logs/e7lg-lr-r$I$TAG.log" $((20 * (I - 1))) "$WOLFRAMSCRIPT" -file "$HERE/tc-launch.wls" "$LIMIT" "$HERE/eklg-lr.wls" 7 "$I" "$DD" "$T" "$H" "$DTS" "$DELTA" "$TAG" "$SIDE"
rc=$?
echo "[sweep] $(date): ray $I ended with exit $rc; $(tail -n 1 "$HERE/logs/e7lg-lr-r$I$TAG.log")"
exit $rc
