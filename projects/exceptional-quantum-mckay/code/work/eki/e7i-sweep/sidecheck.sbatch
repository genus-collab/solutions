#!/bin/bash
# sidecheck.sbatch -- the summary of the test runs (after the tests array, whatever their exit codes): per ray and side the state of the run,
# its FAIL lines, the agreement of the two sides, and the recommended SIDES for submit.sh.  Writes logs/e7lg-sidecheck<TTAG>.log and
# data/e7lg-sidecheck<TTAG>a<TTAG>b.m.
#SBATCH --job-name=e7i-sidecheck
#SBATCH --time=00:30:00
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --output=logs/sidecheck-%j.out
#SBATCH --error=logs/sidecheck-%j.err
## ---- adjust to the cluster (uncomment / edit): ----
## #SBATCH --partition=general
## #SBATCH --account=myaccount

set -u
# SLURM runs a COPY of this script from its spool directory, so the bundle directory is the submission directory (submit*.sh cd there first)
HERE="${SLURM_SUBMIT_DIR:-$(cd "$(dirname "$0")" && pwd)}"
cd "$HERE" || exit 126
[ -n "${MODULE_LOAD:-}" ] && module load ${MODULE_LOAD}
WOLFRAMSCRIPT="${WOLFRAMSCRIPT:-wolframscript}"
TTAG="${TTAG:-_t}"

# the start-up guard (staggered start, retry if the kernel fails before the launcher runs): see run-guarded.sh
bash "$HERE/run-guarded.sh" "$HERE/logs/e7lg-sidecheck$TTAG.log" 0 "$WOLFRAMSCRIPT" -file "$HERE/tc-launch.wls" 1500 "$HERE/eklg-sidecheck.wls" "${TTAG}a" "${TTAG}b"
rc=$?
echo "[sidecheck] $(date): ended with exit $rc; $(grep 'recommended SIDES' "$HERE/logs/e7lg-sidecheck$TTAG.log")"
exit $rc
