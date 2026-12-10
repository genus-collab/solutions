# e7i-sweep: the large-radius continuation of the E7 ray periods (Part A of the Iritani form, type E7)

Self-contained bundle for a SLURM cluster. Everything reads and writes inside this directory. It is the E7 counterpart of `e6i-sweep`,
with a validation step first: **step 1** runs every ray with both detour sides to a short T and says which side works for each ray;
**step 2** is the sweep to T = 20 with those sides.

## Contents

- `eklg-lr.wls` — the continuation of ONE ray period from the orbifold point to large radius along X = xi + t d, by contour deformation in
  the u-plane (the E6 script e6lg-lr.wls generalised to a curve with several sheets; the E7 curve is cubic in Lambda). Arguments:
  `7 i dd T h dtSample delta tag detourSide` (i = 1..8, the i-th ray {k, m} of Part B: mu = e^{i pi m/k} e^u on the component C_k;
  detourSide = +1 / -1: the initial semicircle around the ray's special point above / below). Writes `data/e7lg-lr-r<i><tag>.m` at the end
  and a checkpoint `data/e7lg-lr-r<i><tag>-ckpt.m` after every sample; prints PASS/FAIL lines; exit code 0 = all checks passed.
  **A run started again with the same parameters resumes from its checkpoint** (the last sample).
- `eklg-lrfit.wls` — the fit of the eight continued periods against the eight large-radius monomials (six isolated fixed points, and the
  1_C and omega_C components of the fixed curve). Arguments: `7 tag Tmin rays mMax`. Writes `data/e7lg-lrfit<tag>.m` (the rows of A^{-1}).
- `eklg-sidecheck.wls` — the summary of the tests (arguments `tagA tagB [rays]`): per ray and side the state of the run and its FAIL lines,
  the agreement of the two sides (they give the same cycle), and the recommended SIDES string for step 2.
- `tc-launch.wls` — the launcher: a hard wall-clock limit and a 12 GB memory limit inside the kernel.
- `data/` — the inputs: `e7-group-data.m`, `e7-orbits.m` (the weights of the 56, the roots and the 576 orbit, for the fundamental characters),
  `curveE7-raw.m` (the E7 spectral curve), `e7lg-rays.m` (Part B: the eight rays and their one-jets), `e7lg-fix.m` (the fixed-point data).
- Step 1: `tests.sbatch` (array 0-15: ray i above = task 2(i-1), below = task 2(i-1)+1), `sidecheck.sbatch` (the summary, after all tasks),
  `submit-tests.sh` (submits both).
- Step 2: `sweep.sbatch` (array 1-8, one task per ray, the side from SIDES), `fit.sbatch` (the dependent fit), `submit.sh` (submits both),
  `resume.sh` (resubmits rays that hit the time limit; they continue from their checkpoints).
- `logs/` — the logs (`e7lg-lr-r<i><tag>.log`, `e7lg-sidecheck<tag>.log`, `e7lg-lrfit<tag>.log`, and SLURM's own).

## Before submitting

1. In every `.sbatch` file, uncomment and set `--partition` / `--account` if the cluster needs them; check `--time` against the partition's
   maximum (tests 12 h, sweep 48 h; if the sweep limit must be lower, lower `LIMIT` in `sweep.sbatch` to about 1 h below it).
2. Make wolframscript available to the jobs: `export MODULE_LOAD="Mathematica/14.0"` (the cluster's module name) or
   `export WOLFRAMSCRIPT=/path/to/wolframscript` before running the submit scripts. The kernels need licences (sixteen at once for the tests,
   eight for the sweep; lower the array concurrency with `#SBATCH --array=0-15%8` if the licence pool is smaller).
3. `chmod +x *.sh` if needed.

The parameters are exported from the submitting shell and propagated with `--export=ALL` (not as `--export=ALL,DD={...}`: SLURM splits that
at every comma; the job scripts stop with a message if the direction arrives incomplete).

## Step 1: the tests (8 rays x 2 detour sides, to T = 3/2)

    bash submit-tests.sh                 # tags _ta (above) and _tb (below), T = 3/2, h = -1/50 - I, d = {1,1,1,2,3,4,5}, delta = 1/10

When the summary job has run, read `logs/e7lg-sidecheck_t.log`: for every ray, whether each side completed without FAIL lines, the agreement
of the two sides at the common sample times (it should be 1e-20 or better: the two detours give the same cycle), and the line
`recommended SIDES for submit.sh: ...`. Known from local runs (to t = 1/2): ray 1 both sides fine (they agree to 33 digits); ray 3 fine below,
stops above at t = 0.09; ray 2 stops below at the start; rays 7 and 8 fail the check that the initial detour circle keeps a clearance
from the singular points (both sides). Please send the whole `logs/` and `data/` folders back after step 1 as well: a ray without a clean
side needs a fix in the script before its sweep.

## Step 2: the sweep (to T = 20)

    SIDES="<the recommended string, e.g. 1:1:-1:1:1:1:1:1>" bash submit.sh     # tag _h1, h = -1/50 - I, T = 20, samples every 1/4
    bash submit.sh _h2 "-1/50-I/2"                                              # (later) a second value of h, with the same SIDES

A ray that hits the time limit (exit 124 in its log) continues from its last sample with

    SIDES="<the same string>" bash resume.sh 3          # or "2,5-7": the array indices; the other arguments as for submit.sh

## Cost

E7 is about ten times as expensive as E6 per unit of t (a cubic instead of a quadratic, 56 zeros of Lambda instead of 27, 102 singular
points of the discriminant instead of 27): early on about one hour per unit of t on one core, plus 1.5-3.5 minutes per sample. The tests
(T = 3/2) take about 2-4 hours per task. The sweep to T = 20 is estimated at 30-40 hours per ray; the SLURM limit is 48 h with the in-kernel
limit at 170000 s, and `resume.sh` continues a ray that needs longer. Memory below 3 GB per task; each task is single-threaded
(arbitrary-precision arithmetic).

## Results

- `data/e7lg-lr-r<i><tag>.m`: "ray" -> {k, m}, "samples" -> list of associations with keys "t", "period", "periodB" (the independent sheet
  assignment), "periodHalved" (halved quadrature panels), "rightEnd", "consist", "nVert", "maxIm", "logLeft", "logRight", "nodes", "bp",
  "nodesU", "statuses", "minDist", "polygon"; plus "finalPolygon", "finalBranchPoints", "finalNodes", "failure".
- `data/e7lg-lrfit_h1.m`: "Ainv" (8 x 8: rows = rays 1..8, columns = the six isolated fixed points, then the 1_C and omega_C components),
  "results" (per ray: residuals of the plain and extended fits, the controls).
- `data/e7lg-sidecheck_ta_tb.m`: the test summary.
- Every run log ends with `ALL CHECKS PASSED` or `SOME CHECKS FAILED` and a line `checks: N passed, M failed; controls: ...`.

Copy the whole directory back (or at least `data/` and `logs/`).

## Running locally (no SLURM)

    wolframscript -file tc-launch.wls 42000 eklg-lr.wls 7 1 "{1,1,1,2,3,4,5}" 3/2 "-1/50-I" 1/4 1/10 _ta 1 > logs/e7lg-lr-r1_ta.log 2>&1
    wolframscript -file tc-launch.wls 1500 eklg-sidecheck.wls _ta _tb "{1}" > logs/e7lg-sidecheck_t.log 2>&1
    wolframscript -file tc-launch.wls 170000 eklg-lr.wls 7 1 "{1,1,1,2,3,4,5}" 20 "-1/50-I" 1/4 1/10 _h1 1 > logs/e7lg-lr-r1_h1.log 2>&1
    wolframscript -file tc-launch.wls 3000 eklg-lrfit.wls 7 _h1 "" "{1,2,3,4,5,6,7,8}" 2 > logs/e7lg-lrfit_h1.log 2>&1

Third defect, fixed on 2026-09-25: the job scripts located the bundle directory from their own path, but SLURM runs a COPY of each job script from its spool directory (/var/spool/slurmd/...), so the jobs looked for logs/ and data/ there and failed at once ("logs/...: No such file or directory"). The job scripts now use SLURM_SUBMIT_DIR (the directory sbatch was called from; the submit scripts cd into the bundle first). Always submit through the submit scripts, or from inside the bundle directory.

Start-up guard, added on 2026-09-25: on the cluster (Wolfram 13.2.1) one of seven simultaneously started kernels ended at once with "TerminatedEvaluation[RecursionLimit]" (exit 0, empty log) and another sat with an empty log; the same ray rerun alone passed. Every job now goes through run-guarded.sh: array tasks start 20 s apart; tc-launch.wls writes LOG.started as soon as it runs; if that marker does not appear within STARTUP seconds (default 900) or the kernel ends without it, the attempt is terminated, its log kept as LOG.startfail<n>, and the job retried (ATTEMPTS, default 3; exit 4 if all fail). tc-launch.wls now exits 3 on an abnormal end of the evaluation instead of 0, so a dependent job no longer starts after a silent failure. The guard messages are in the SLURM .out files.
