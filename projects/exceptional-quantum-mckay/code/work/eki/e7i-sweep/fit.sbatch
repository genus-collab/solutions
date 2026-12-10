#!/bin/bash
# fit.sbatch -- the fit of the eight continued ray periods against the eight large-radius monomials (one task, after the sweep array).
# Reads data/e7lg-lr-r<i><TAG>.m for i = 1..8, writes data/e7lg-lrfit<TAG>.m and logs/e7lg-lrfit<TAG>.log.
#SBATCH --job-name=e7i-fit
#SBATCH --time=01:00:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=4G
#SBATCH --output=logs/fit-%j.out
#SBATCH --error=logs/fit-%j.err
## ---- adjust to the cluster (uncomment / edit): ----
## #SBATCH --partition=general
## #SBATCH --account=myaccount

set -u
# SLURM runs a COPY of this script from its spool directory, so the bundle directory is the submission directory (submit*.sh cd there first)
HERE="${SLURM_SUBMIT_DIR:-$(cd "$(dirname "$0")" && pwd)}"
cd "$HERE" || exit 126
[ -n "${MODULE_LOAD:-}" ] && module load ${MODULE_LOAD}
WOLFRAMSCRIPT="${WOLFRAMSCRIPT:-wolframscript}"

TAG="${TAG:-_h1}"
TMIN="${TMIN:-}"             # the samples with t >= TMIN are fitted (default: two thirds of T)
DEF_RAYS='{1,2,3,4,5,6,7,8}'; RAYS="${RAYS:-$DEF_RAYS}"   # (a default with braces must not be written inside ${...:-...}: bash would end it at the first "}")
MMAX="${MMAX:-2}"            # the order of the instanton corrections in the extended fit

echo "[fit] $(date): tag $TAG, Tmin ${TMIN:-default}, rays $RAYS, mMax $MMAX"
# the start-up guard (staggered start, retry if the kernel fails before the launcher runs): see run-guarded.sh
bash "$HERE/run-guarded.sh" "$HERE/logs/e7lg-lrfit$TAG.log" 0 "$WOLFRAMSCRIPT" -file "$HERE/tc-launch.wls" 3000 "$HERE/eklg-lrfit.wls" 7 "$TAG" "$TMIN" "$RAYS" "$MMAX"
rc=$?
echo "[fit] $(date): ended with exit $rc; $(tail -n 1 "$HERE/logs/e7lg-lrfit$TAG.log")"
exit $rc
