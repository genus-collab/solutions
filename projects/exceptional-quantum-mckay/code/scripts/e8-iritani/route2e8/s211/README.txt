work/route2e8/s211 -- E8 IRITANI FORM, PART A: S2.11 = THE USER'S DECISIONS ON S2.10, THE REAL BUILD OF THE VALIDATED TRACKER tracker-v3-e8
(RULE T) FROM THE 17 REAL CLASS FILES, AND ITS SHORT REVIEW
(11-12 Oct 2026, desktop, session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b.  The user: "go with (i) for minor-2. Apply R2-1, R2-N1, and the control
fix"; on the build's open items D-1 and D-2: "I accept both".)

Two workflows; nothing was submitted.
  (1) e8-real-build (run wf_29f779bf-952, 3 agents, 0 errors, 2 h 48 min, 11 Oct about 20:59-23:47): fix and classify in parallel, then the
      real build.  It stopped at the build: verdict PARTIAL, 24 tasks instead of the 26 that S2.10 FINAL-REPORT-2 predicted (open items D-1,
      D-2, accepted by the user on 12 Oct).
  (2) e8-s211-review (run wf_b55b1134-2ba, 5 agents, 0 errors, 2 h 51 min, 12 Oct about 07:05-09:56): verify-r1 + reattack-r1, fix-r2,
      verify-r2 + reattack-r2.  It is a new workflow, not a resume of (1): editing the saved script of (1) (in the Claude profile folder) was
      refused by the permission classifier, so the results of (1) and the user's decision were written into its prompts.
  role          verdict                findings (CRITICAL/MAJOR/MINOR/NOTE)    tree (anchor = sha256 of CODE-SHA256SUMS.txt)   report (reports/)
  fix           DONE (D1-D4)           -                                      TEST tree c0bd5b56                              fix-FIX-REPORT.txt, fix-DIFF-vs-s2.txt
  classify      OK                     -                                      -                                               classify-REPORT.txt
  build         PARTIAL (D-1, D-2)     -                                      real build 560d262e (tarball bd48bdd9)          build-REPORT.txt
  verify-r1     RIGOROUS               0/0/1/4  (VR1-M1 README text)                                                          verify-r1-REPORT.txt
  reattack-r1   PARTIAL                0/1/0/3  (RA-1 tasks.tsv CR LF)                                                        reattack-r1-REPORT.txt
  fix-r2        DONE (RA-1, VR1-M1)    -                                      real build 0e43a0cc (tarball afcf2cc3)          fix-r2-FIX-REPORT-2.txt, fix-r2-DIFF-vs-r1.txt
  verify-r2     RIGOROUS               0/0/0/5                                anchor recomputed 0e43a0cc                      verify-r2-REPORT.txt
  reattack-r2   RIGOROUS               0/0/2/6  (RA2-M1, RA2-M2)              anchor recomputed 0e43a0cc                      reattack-r2-REPORT.txt

THE BUILD FOR THE CERTIFIED RUN
  bundles/e8-track-survey.tar.gz  sha256 afcf2cc3ea8be481eb1377ebf72ed152b992c27d7df94105d363f2f72db2952e
  ANCHOR (bundles/ANCHOR.txt)     0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557
  33 files listed in CODE-SHA256SUMS.txt; tasks.tsv 7c102de1 (24 tasks, LF only); defdata cf25a987 (inputs: run 1 state-B.m 9a6a63d4,
  e8-track-events.m 29f01043, the slopes file 0dd5db81, the 17 class files of e8-thim-classes with the collection's hashes); canonFrom 3/2;
  vt-events-e8.wl c8b90a13; verdict-e8.sh dccdf44b; every other code hash as in S2.10 FINAL-REPORT-2 6.2.  The final mode: in a FRESH unpack,
  ANCHOR=<anchor> bash submit.sh final (the bundle README, THE CERTIFIED RUN).

RESULTS IN BRIEF (the reports give the evidence)
  - D1 (MINOR-2 option (i)): T1 of vt-events-e8.wl and the assembler (tag "twolabel") refuse a rule-T group whose members use only two labels.
    D2 (R2-1): the assembler's rule-T re-check now tests that a group is COMPLETE (tag "complete").  D3 (R2-N1): verdict-e8.sh (6) reads the
    last (top-level) "inputs" record.  D4 (VR2-N1): one predicate jobsDataOK serves the V-2 check and its built-in control.  Each new control
    fails on the round-2 code for its targeted reason; the regression (17 rule-T job reruns CERTIFIED, the assembler and verdict suites, the
    reader tests) passes.  Marks "e8s3" (fix) and "e8s3b" (fix-r2).
  - classify (condition (4) of FINAL-REPORT-2 6.3): the 17 real class files equal the collection's inventory and the copy-back's members;
    129 event steps rebuilt exactly from the files' records, 45 multi-event: K2 15 (all pair {1,2}, all in (0.58391, 0.59591] at the far-end
    switch 1 -> 2), K3 30, K4 0; no two-label rule-T group (G1 labels {1,2,3}, G2 {1,2,2'}).  120/0, controls 23/23.  verify-r2 re-derived it
    with its own code on all 17 classes.
  - build: the reviewed margin rule (a boundary keeps 1/200 from every class event interval) drops the candidates 1/1000 (first class events
    from 0.00207, 2' L17) and 3/4 (3' L8 has an event in (0.73991, 0.75]): boundaries {1/10, 1/4, 1/2, 1, 5/4}, 24 tasks (ev-00 [1/10000,
    1/10]; ev-03 [1/2, 1] holds the far switch near 0.588 and G1; ev-05 [5/4, 3/2] holds G2; fx-00..fx-17).  The 26 had been predicted from
    the mixed TEST pack (one real class).  The local job test K3-K7 now runs on [1/10000, 1/1000] (job-tests-real.sh; ev-00 cannot finish in
    the local 540 s).  User decision D-1/D-2 (12 Oct): both accepted.  Group regression (first subinterval of every evolve task, fx-00, the
    0.588 strings as two chained jobs, G1, G2): all CERTIFIED.
  - RA-1 (MAJOR, reattack-r1): the shipped tasks.tsv had CR LF line ends (Export "Text" on Windows).  On Linux the CR would have reached the
    opts field and 21 of the 24 tasks would have stopped with ARGUMENT ERROR: fail-closed (no false certificate), but the certified run could
    not have completed; no Git Bash test could see it.  fix-r2 fixed it at the source (the task list is written as LF bytes and checked, with
    a control; pack-survey.sh refuses a CR in tasks.tsv or any .sh/.sbatch; new lf-tests.sh).  The final tree differs from 560d262e only in
    tasks.tsv (the CRs removed, the text identical), its line in CODE-SHA256SUMS.txt and README.txt; no shipped code changed.
  - No reviewer of either round found a route to a false certificate of (0, 6].

OPEN AT ARCHIVING (decisions for the user or the write-up; none blocks the certified run)
  RA2-M1 MINOR (reattack-r2): the assembler accepts a zero-length piece, and verdict-e8.sh (6) ignores a job directory whose name is outside
        [A-Za-z0-9._-]; a gadget of this kind relabels balls only (argued: lists, events, reference list and canonFrom stay bound), so it is not
        a false-certificate route.  Tested code fix not applied (it would change anchored code: new anchor and review).  Check without code:
        after the copy-back, results/jobs must hold exactly the 24 task directories and assembly.m.
  RA2-M2 MINOR (reattack-r2): two-label one-edge groups (the far switch) get no stand-alone completeness check (E7 NOTE-2 behaviour); they are
        complete through the job's VTESimulInsert re-check and the full chain.  To be stated in the write-up and in R_E8's integrity list (O2).
  P-1 (fix-r2, not recommended): also strip CR in job.sbatch and status.sh (changes reviewed shipped code).
  NOTES: stale comments in anchored code (verdict-e8.sh "(25)", the assembler's two-label INFO line and rT header); FINAL-REPORT-2 1.1 should
        say 26 theory control lines (81 checks), not 27; the full ev-00 and ev-03 were not run locally (a FAILED task in the final run would
        need a new build and anchor; a TIMEOUT resumes under the same anchor); an honest FAILED job whose "why" text holds a line break shows as
        the "attack N3" FAIL line in the assembly (diagnose from its own log); the Linux shell behaviour is argued (no Linux machine here): the
        Stanage run is its first confirmation (optional check there before submitting: count CR bytes in tasks.tsv, *.sh, *.sbatch, expect 0).
        H-READ, H-TRUST, N-CK and H-C3 remain arguments for a human to confirm (unchanged by S2.11).

AUDIT BY THE MAIN SESSION (11 Oct 23:50 and 12 Oct 10:00)
  Round-1 build: a fresh unpack of bd48bdd9 gave 560d262e, 33/33 OK, diff -r empty against the built tree.  (That audit did not look at line
  ends; Git Bash grep -c on CR reports 0 on the CR LF file.  Counted with tr -cd: round-1 tasks.tsv 25 CR bytes, final 0; every .sh and .sbatch
  0; the CR bytes left are in Mathematica data files read with Get, inside their pinned hashes.)
  Final build: bundles/e8-track-survey.tar.gz = fix-r2's dev/out tarball, sha256 afcf2cc3...; a fresh unpack gives the anchor 0e43a0cc...,
  33/33 OK, diff -r empty against fix-r2's tree; the same anchor and tarball sha256 in fix-r2's, verify-r2's and reattack-r2's results.
  tasks.tsv final = round-1 with the CRs removed (cmp after tr -d).  find over the project: no file newer than the briefs except the user's
  copy-back cluster/e8-thim-trk-pilot-back.tar.gz and the status log; no agent wrote into the project.

CONTENTS
  README.txt, SHA256SUMS.txt (every file here except README.txt and itself), OMITTED.txt, mklist3.pl (S2.10's, unchanged; made the file list)
  BRIEF-S211.txt           the common brief (e8rb/BRIEF-RB.txt)
  s211-workflow-build.js   workflow (1);  s211-workflow-review.js  workflow (2)
  reports/                 the 9 agents' reports, the two DIFFs, workflow-journal-build.jsonl and workflow-journal-review.jsonl (each agent's
                           returned result)
  bundles/                 e8-track-survey.tar.gz (+ .sha256) = THE REVIEWED REAL BUILD, and ANCHOR.txt
  s211-records.tar.gz      the whole scratchpad folder e8rb/ (9015 files: fix/, classify/, build/, verify-r1/2, reattack-r1/2, fix-r2/), less
                           the 482 files of OMITTED.txt (100 KB or more, with an identical copy in the project, in work/route2e8/{d1,d2,ruleT,
                           s210}/*-records.tar.gz, in cluster/e8-run1, or earlier in this archive): 8533 files.
                           Unpack: tar -xzf s211-records.tar.gz -C <dir>  (add --force-local for a Windows path with a drive letter).
