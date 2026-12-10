e8-lr-c1 -- THE S_3 LEVI IDENTITY OF E8 BY FULL EXPANSION (TypeECRC, E8 Iritani form, stage 3, C1 = the certified enclosures of the nine
critical values at large radius; workflow lr8c1, 15 Oct 2026).  Task prepared by agent c1-pre; bundle built and dry-run by agent c1-bundle.
NOT SUBMITTED.  The user submits it.

WHY
  Stage C1 (the E8 analogue of lem:E6Iencl) is certified on the desktop for all nine corners at t0 = 5 (status CERTIFIED-LOCAL), except for one
  input of Step 1 that every corner uses for the critical VALUE Lambda = e^{<omega_3, X>} (sigma_3 - w3 - R_3): the eighth Levi identity
      S_3(Q, w) = w3 + R_3(a1, a2, b1, b2, b3, b4, g, w3)    as Laurent polynomials in w_1..w_8 over Z[Q_1..Q_8]
  (hypothesis H1 for i = 3; the seven identities i != 3 are proved by LR8/a1).  Until this bundle returns VERIFIED, C1 is CONDITIONAL on it.
  S_3 = the orbit sum over the 483840 weights of W(E8) omega_3; R_3 = agent lr's Levi form (12134 monomials, whose full expansion generates
  59,082,082 terms before collection).  The method: expand the monomials in blocks (capped at 500 monomials and 200000 generated terms each),
  sum, and compare EXACTLY with the orbit sum, which the script computes independently from the Weyl orbit (tasks/levi-S3/README-TASK.txt).

WHAT IT RUNS  (tasks.tsv; one kernel per task; the script tasks/levi-S3/levi-S3.wls, frozen, sha256 cbd952ba...)
  0  levi-S3      orbit 3, PASS     THE TASK: the S_3 identity.  Expected: ALL CHECKS PASSED, "PASS  L2: S_3(Q, w) = s_3 + R_3 EXACTLY ...",
                                    "PASS  L2: the expanded Levi form has exactly the orbit's terms (483840)", identity -> True.
  1  levi-S4      orbit 4, PASS     regression on Stanage's Mathematica 13.2.1: the S_4 identity, proved by LR8/a1 (3855 monomials, 6,829,475
                                    generated terms, 241920 orbit terms).  Expected: ALL CHECKS PASSED.
  2  levi-S4-ctl  orbit 4, CONTROL  control that MUST FAIL: S_4 with block 2 deliberately skipped (control=skip).  Expected: SOME CHECKS FAILED,
                                    the identity line FAILS with its tag "[CONTROL RUN: one block skipped; this check MUST FAIL]" (desktop: a
                                    difference of 31453 terms), no other check fails.
  3  levi-S3-ctl  orbit 3, CONTROL  the same control on S_3 itself (block 2 = monomials 205..344 skipped): shows that the comparison of THE TASK
                                    is not vacuous on the very orbit it proves.  Expected: as for task 2.
  Then the CHECK JOB (check.sbatch -> check-c1.wls; afterany on the array).  No corner of C1 is PENDING-STANAGE, so there is no assembly job:
  the check job verifies the outputs against their expected verdicts and pins (K0: the task script and the input sha256, tasks.tsv; K1: a
  self-test of its predicates, 64 mutations of the expected records and logs that must be rejected; K2: per task the result fields identity,
  control, monomials, orbitTerms, expandedTerms, swell, leviSha, groupSha, scriptSha and the log lines) and writes
      results/VERDICT.txt        one line: "VERIFIED  e8-lr-c1: S_3(Q, w) = w3 + R_3 PROVED ..." with the sha256 of levi-S3-result.m and of
                                 logs/levi-S3.log, or "NOT COMPLETE ..." / "NOT VERIFIED ..." with each task's state
      results/check-c1.m         per task: status, sha256 of its result and log, seconds, memory, machine, version
      results/OUTPUT-SHA256SUMS.txt   the sha256 of every output file (logs, results, markers), for the copy-back.
  At most 4 kernels run at once (the check job runs after the array).

FILES
  tasks.tsv, job.sbatch (the array task), check.sbatch (the check job), check-c1.wls (the check), submit.sh, resume.sh, status.sh, lib.sh (the
  log classifier and helpers), run-guarded.sh (start-up marker, stagger, up to 3 attempts; byte-identical to the E8 bundles' 64c6350f),
  tc-launch.wls (in-kernel time limit, memory guard TC_MEM_BYTES, start-up marker; byte-identical to the E8 bundles' f43b05e2),
  SHA256SUMS.txt (every shipped file), tasks/levi-S3/levi-S3.wls (cbd952ba), tasks/levi-S3/README-TASK.txt (c1-pre's task description,
  f749bf63), tasks/levi-S3/data/e8-levi-3.m (f28d8e18) and e8-levi-4.m (f87586e3) (agent lr's Levi forms, byte copies of
  P/work/route2e8/s0/lr/data), tasks/levi-S3/data/e8-group-data.m (4a106673, the project's).  levi-S3.wls checks the sha256 of its inputs
  itself and refuses (exit 2) otherwise.  Empty folders logs/, lists/, results/.  Every path comes from SLURM_SUBMIT_DIR (the jobs) or from
  the scripts' own location (submit.sh, status.sh); nothing outside the bundle directory is read or written.

EXPECTED TIME AND MEMORY (measured on the desktop, Mathematica 13.0, one kernel; the projection states its assumption)
  MEASURED.  c1-pre's pilot on S_3 itself (first 3000 monomials = 19.7 % of the generated terms, with a checkpoint and a resume; 3-4 other
  kernels running): 1.9e-5 and 2.07e-5 s per generated term, at most 370 MB.  This bundle's dry runs (section DRY RUN; no other kernel running):
  S_3 blocks 6-12 1.59e-5 and 1.64e-5 s per generated term (two builds), the S_3 control's first 1000 monomials 1.56e-5 and 1.60e-5; S_4
  complete in one run 122.5 s and 127.7 s (expansion 108.1-113.0 s for 6,829,475 terms = 1.58e-5 .. 1.66e-5 s per term, orbit sum 10.0-10.2 s,
  comparison 1.9-2.0 s), at most 587 MB; S_4 control 119.7 s and 124.2 s, 591 MB.
  PROJECTION for each of the two S_3 tasks: expansion 59,082,082 x (1.56 .. 2.07)e-5 s = 922 .. 1223 s, at most about 1530 s with c1-pre's
  +25 % allowance for the larger partial sums (the final sum has 483840 terms, the pilot's at most 213286); orbit sum and comparison about
  25-40 s (twice S_4's); set-up 5-10 s; six checkpoints of 1-5 s: ABOUT 16-27 MIN OF DESKTOP-KERNEL TIME.  ASSUMPTION: time linear in the
  generated terms at the measured rates.  The Stanage per-kernel speed for this computation was NOT measured (for the e8-coef units Stanage
  took 0.76 x the desktop time; if that holds, 12-21 min).  Memory of a complete S_3 run: 1-2 GB INFERRED from S_4 (two sums of about 483840
  terms instead of 241920), not measured.  The two S_4 tasks: about 2-3 min each.
  WALL CLOCK on Stanage: the four tasks run at the same time, so about the S_3 time (16-27 min, or less) plus the stagger (at most 60 s) and
  the queue; the check job then takes about a minute.  Total kernel time about 37-58 min.

REQUESTS AND GUARDS (submit.sh passes them and checks that every in-kernel guard lies below its request)
  Array task: --time 02:30:00 (JOB_TIME; Stanage's default would be 8 h), --mem 8G (JOB_MEM), 1 cpu.  In the job: TASK_BUDGET 8400 s; the
  kernel's hard limit = TASK_BUDGET - time used - stagger - 2075 s (the longest start-up time of run-guarded.sh: 3 attempts of STARTUP 600 s)
  = about 6265-6325 s; the script's soft budget = hard limit - 600 s = about 5665-5725 s, i.e. 3.5 x the upper projection: on reaching it the
  script writes a checkpoint and exits 3 (resumable); memory guard TC_MEM_BYTES 6.5 GB.  CHECKPOINTS every 2000 monomials (S_3) / 1000 (S_4),
  in results/<name>/ckpt (5-25 MB each, the older ones deleted).  Check job: --time 01:00:00, --mem 4G, budget 3000 s, guard 3 GB.

WHAT TO ADJUST
  Partition and account: pass them at submission (do NOT edit the job scripts: submit.sh checks every file against SHA256SUMS.txt):
      SBATCH_EXTRA="--partition=... --account=..." bash submit.sh all
  THROTTLE (default 20) counts EVERY bundle that runs at the same time (20 kernels in all); this bundle uses at most 4, so only if other bundles
  already run 17 or more kernels set THROTTLE=20-(their number).  No module needs loading by hand: job.sbatch, check.sbatch and submit.sh
  load Mathematica/13.2.1 themselves (MODULE_LOAD=... to change it; MODULE_LOAD=none WOLFRAMSCRIPT=/full/path/wolframscript for another set-up).
  After a MEMORY-LIMIT verdict: JOB_MEM=16G TC_MEM_BYTES=13000000000 bash resume.sh.  After repeated BUDGET-REACHED on a slow node: just resume
  (each run continues from its checkpoint); JOB_TIME=04:00:00 TASK_BUDGET=13800 bash resume.sh gives longer runs.

SUBMIT, STATUS, RESUME  (on Stanage the tarball is kept and unpacked in ~/TypeECRC/scripts)
      cd ~/TypeECRC/scripts && tar xzf e8-lr-c1.tar.gz && cd e8-lr-c1
      bash submit.sh all          # the four tasks as one array (%20) and the check job after it (afterany)
      bash status.sh              # per task: the verdict of its log, the DONE/FAILED marker, checkpoints, the last progress line; the verdict
      bash resume.sh              # = bash submit.sh todo: unfinished tasks resume from their checkpoints, then the check job; DONE tasks are
                                  # skipped; FAILED tasks are left out (RETRY_FAILED=1 starts them afresh); with every task DONE and no
                                  # VERIFIED verdict, only the check job is submitted
  Optional first: bash submit.sh pilot (the two S_4 tasks, 2-3 min each, no check job) to see the set-up work on Stanage; then bash submit.sh all
  (the S_4 tasks are then skipped as DONE).  Also: bash submit.sh check (the check job alone), bash submit.sh 0,3 (explicit ids).
  submit.sh REFUSES (nothing is submitted) if a file differs from SHA256SUMS.txt, tasks.tsv is malformed, jobs of this bundle (e8-lr-c1,
  e8-lr-c1-chk) are queued or running (FORCE_QUEUE=1 overrides), wolframscript is not found after the module load, a guard does not fit below
  its request, or TC_DRYRUN_ARGS is set (local dry runs only).  FORCE=1 recomputes DONE tasks (the old results/<name> moves to results/prev/).

OUTCOMES (from the logs, lib.sh classify; the job's DONE/FAILED marker; the check job's verdict)
  PASSED (PASS task) / FAILED-AS-REQUIRED (CONTROL task): as expected; results/<name>/DONE.
  CHECKS-FAILED for levi-S3: the identity or a count FAILED.  The computation is exact and deterministic, so a rerun gives the same answer:
      do not rerun blindly; copy the bundle back and report (results/levi-S3/FAILED; the log's "difference:" line shows the first terms).
  CONTROL-NOT-DETECTED for a control: the skipped block went unnoticed (the comparison would be vacuous): report it; the S_3 result would then
      not be accepted (the check job says NOT VERIFIED).
  BAD-INPUT: an input's sha256 differs (exit 2): the bundle was altered; unpack it afresh.
  BUDGET-REACHED, HARD-TIME-LIMIT, MEMORY-LIMIT, ABNORMAL-END, STARTED (killed, licence drop), start-up failure: bash resume.sh.
  results/VERDICT.txt: VERIFIED = all four as expected and every check of check-c1.wls passed (exit 0); NOT COMPLETE = something has not run
  or not finished (resume); NOT VERIFIED = an unexpected verdict (read logs/check-c1.log: its FAIL lines say which task and why).

THE COPY-BACK (one command on Stanage; the whole bundle directory without the checkpoints, about 2-3 MB)
      cd ~/TypeECRC/scripts && tar czf e8-lr-c1-results.tar.gz --exclude='e8-lr-c1/results/*/ckpt' e8-lr-c1
  Unpack on the desktop (Git Bash, in the folder where the tarball was saved; it creates cluster/e8-lr-c1/):
      mkdir -p "/g/My Drive/Projects/TypeECRC/cluster" && tar xzf e8-lr-c1-results.tar.gz -C "/g/My Drive/Projects/TypeECRC/cluster"

AFTER THE COPY-BACK (desktop)
  1. cd "/g/My Drive/Projects/TypeECRC/cluster/e8-lr-c1" && sha256sum -c results/OUTPUT-SHA256SUMS.txt && cat results/VERDICT.txt
  2. Re-run the check on the copy (seconds; out= keeps the cluster's own verdict files):
      bash "G:/My Drive/Projects/TypeECRC/work/e6i/run-wl-par.sh" 300 "G:/My Drive/Projects/TypeECRC/cluster/e8-lr-c1/check-c1.wls" \
           "root=G:/My Drive/Projects/TypeECRC/cluster/e8-lr-c1" "out=<a scratch folder>" > <log> 2>&1
     (exit 0 and VERIFIED expected; the logs written on Linux are read the same way).
  3. The assembly of C1 (c1-asm and later stages) binds the result: results/levi-S3/out/levi-S3-result.m with identity -> True, scriptSha
     cbd952ba..., leviSha f28d8e18..., groupSha 4a106673...; logs/levi-S3.log with the two "PASS  L2:" lines and ALL CHECKS PASSED; the
     VERDICT line and the sha256 recorded in it.  Then H1 (i = 3) is discharged and C1 is unconditional (with its cited inputs).
  NOTE: the result field "monHash" (Hash[list, "SHA256"] of an expression, used only to match checkpoints) may differ between 13.0 and 13.2.1
  (README-TASK.txt lists the desktop's af0e4642...); it is not a binding criterion and the check job does not require it.

DRY RUN OF THIS BUILD (desktop, 15 Oct 2026, Mathematica 13.0, from an unpacked copy of the tarball, through job.sbatch / check.sbatch with
SLURM_SUBMIT_DIR and SLURM_ARRAY_TASK_ID set by hand, MODULE_LOAD=none and WOLFRAMSCRIPT = a stand-in that runs tc-launch.wls through the
project's runner work/e6i/run-wl-par.sh with a 540 s in-kernel limit; one kernel at a time; the dry-run options through TC_DRYRUN_ARGS.
The dry-run tarball differed from this one only in README.txt and SHA256SUMS.txt: the other 15 files are byte-identical)
  levi-S3      limit=1000,ckpt=400,stopAfter=600: TEST-STOP after block 5 (603 monomials), checkpoints in results/levi-S3/ckpt, 22 s;
               again with limit=1000,ckpt=400: RESUMED at block 6 from that checkpoint, PILOT-DONE at 1000 monomials, 28 s
  levi-S4      the full task: PASSED (ALL CHECKS PASSED, difference 0, 241920 terms), 122.5 s, 587 MB, DONE marker
  levi-S4-ctl  the full task: FAILED-AS-REQUIRED (difference 31453 terms, both L2 lines FAIL with the tag), 119.7 s; and (first build) stopped at 1516
               monomials (stopAfter) and resumed: the same difference (31453 terms) and the same expanded-term count (253353), so a resumed
               control equals an uninterrupted one
  levi-S3-ctl  limit=1000: block 2 (monomials 205..344) skipped, PILOT-DONE, 40 s
  check job    on those outputs: K0 and K1 pass (64 controls rejected), levi-S4 PASSED, levi-S4-ctl FAILED AS REQUIRED, the two S_3 tasks
               NOT COMPLETE (pilot runs): verdict NOT COMPLETE, exit 1, as it must; on a MOCK copy whose S_3 outputs are edited copies of the
               S_4 outputs (a test of the checker only): VERIFIED, exit 0; with the mock's identity set to False, the control's log set to ALL
               CHECKS PASSED, or the task script altered: NOT VERIFIED, exit 1.
  submit.sh    with stand-ins for sbatch and squeue (nothing submitted): the array --array=0-3%20 --time=02:30:00 --mem=8G and the check job
               --dependency=afterany; refusals for TC_DRYRUN_ARGS, a missing wolframscript, a busy queue, an altered file, budgets above the
               requests; pilot, ids, todo with DONE and FAILED markers, RETRY_FAILED.
  (Full record: lr8c1/c1-bundle/REPORT.txt in the session scratchpad, to be archived with lr8c1.)

DIFFERENCES FROM README-TASK.txt (c1-pre's recommendation)
  The hard limit and the soft budget are computed in the job from the time left (about 6300 s and 5700 s instead of 5400 s and 4800 s) and
  --time is 02:30:00 instead of 01:45:00, because the start-up retries of run-guarded.sh (up to 2075 s) are counted inside --time.  The
  CONTROL tasks checkpoint and resume (ckpt=2000 / 1000, each in its own ckptdir) instead of resume=no: a control's checkpoint already lacks
  block 2, so a resumed control equals an uninterrupted one (shown in the dry run), and no PASS task ever reads a control's checkpoint.
  The regression and the two controls are added; e8-levi-4.m is shipped for them.
