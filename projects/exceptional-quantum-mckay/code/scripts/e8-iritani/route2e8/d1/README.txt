work/route2e8/d1 -- E8 IRITANI FORM, PART A, DAY 1: THE THIMBLE CLASSES, e8-thim-trk COMPLETED, THE TRACKER PORT, D8 AND CRT CHECK (8)
(10-11 Oct 2026, desktop, session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b; the user: "yes go ahead")

Workflow e8-day1 (run wf_2df62a2e-87a, 14 agents, 0 errors, 9 h 26 min, launched 10 Oct about 15:55, ended 11 Oct about 01:20).  Roles
classes -> trk in sequence; tracker and checks in parallel.  Each role built, reviewed adversarially by a separate agent that re-ran the
tests itself, and fixed while BLOCKING or MAJOR findings remained (at most two fix rounds; a role whose first review has only MINOR
findings gets no fix round).
  role      reviews (B/M/m per round)            final               delivered (bundles/, sha256 as verified by the last reviewer)
  classes   r1 0/0/8                             READY_AFTER_FIXES   e8-thim-classes.tar.gz 75060d35  (to be REPACKED before submission:
                                                 (minors only)       tsamples.txt must hold the confirmed e8-thim-trk t-list; M1-M8 open)
  trk       r1 0/1/5, r2 0/0/5                   READY               e8-thim-trk.tar.gz 0da32e59  (waits for the 17 class files and the
                                                                     confirmed t-list; N1-N5 open)
  tracker   r1 0/3/6, r2 0/1/4, r3 0/1/3         READY_AFTER_FIXES   e8-track-survey.tar.gz 359d9a2d  (a TEST BUILD from synthetic classes,
                                                 MAJOR-1 open        which it refuses to certify; NOT for submission; MAJOR-1 needs the
                                                                     user's decision, see below)
  checks    r1 0/0/7                             READY               e8-coef.tar.gz version 2, 4412e65b (check (8) added to the CRT step;
                                                                     the Stanage task script is unchanged, so no Stanage rerun: the CRT
                                                                     step on run 1's 12 residue files passes locally); D8 PASS
  The trk MAJOR (MJ1, round 1): task ids were renumbered by make-tasks.sh, so changing the t-list or the class list after the pilot
  orphaned finished results; fixed by naming results, logs and checkpoints by (label, level, t); verified in round 2 (renumbering test 9/9,
  with a control on the round-0 bundle).
  The tracker MAJORs 2 and 3 (round 1): the job kept halving at a refused simultaneous event (now it stops), and the evolve-boundary margin
  was measured from the recorded event time instead of the previous sample (fixed); both verified in rounds 2-3.

RESULTS IN BRIEF (the reports give the evidence)
  D8 (S1.4 = L9), local, t = 1/2: ALL CHECKS PASSED, 11 checks, 3/3 controls (checks/out/d8/ in the records): base point A_0 = prod over the
    240 roots to 3e-121 .. 1.3e-110; the 57 double points of lem:E8disc(c) at <= 1.8e-104; the 126 simple points are not double.
  CRT check (8) (e8-coef v2): the critical values recorded by the track at the 17 t are roots of D(Lambda; xi + t d) built from the exact
    coefficients; ALL CHECKS PASSED, 47 checks, 5/5 controls, on the run-1 data.
  Classes: validation class 5 L8 on the desktop, 983 s, ALL CHECKS PASSED (35 PASS, 13 controls): 30 taut-string events, the last at
    t = 1.35081 (E7's last over all classes: 1.0158), 28 final bends, 85 polyline vertices from t = 3/2 (E7 <= 40).  The 17 class files are
    for Stanage (about 2.5-4 kernel-h, 15-25 min wall at 20 kernels, ASSUMING Stanage = 0.55 x desktop as in run 1).
  Tracker port (tracker-v3-e8): coefficient balls (9205 balls, radius <= 8.5e-103, with a rigorous containment certificate
    e8-coefballs-cert.wls); the TM test chose n = 60, rho = 1/250 (1/500 or 1/400 early); start theory 65/0, exact in Q(zeta120); start
    piece (0, 1/10000] certified; group test [0.58, 0.59] certified with the real class 5 L8; [0.958, 0.978] REFUSED: MAJOR-1.
  t-list PROPOSAL (trk; to be confirmed by the user): 1/1000, 233/1000, 12/25, 4/5, 11/10, 3/2, 5/2, 3, 4.  Rule: >= 0.018 from each of
    the 67 same-argument events, radial-ray clearance >= 0.02 rad (exception 1/1000: (0, 0.002036) has no event), >= 0.04 from every track
    step holding a class event.  Both trk reviewers recomputed every margin independently.
  e8-thim-trk cost: about 664 kernel-h (+-50%; the round-1 reviewer's refit suggests too high rather than too low), 31-41 h wall at 20
    kernels (17-53 h over the range); pilot 6 L35 about 53 kernel-h, 11-12 h wall.  Option: the nine distinct classes only, about 359
    kernel-h (the eight others are 2 pi i translates; C3 then not computed, and review N1: the collection would then FAIL C3 by
    construction unless the rule is changed).

DECISIONS FOR THE USER (open at archiving)
  t-list    confirm or edit the proposal above (it goes into e8-thim-classes' tsamples.txt BEFORE the classes run, and into e8-thim-trk).
  scope     e8-thim-trk: all 17 classes, or the nine distinct ones, or without 5/2 (-117 kernel-h) or 4 (-145).
  MAJOR-1   the tracker has no rule for EXACTLY simultaneous inserts on several 2 pi i-translated edges of one string (class 5 L8 near
            t = 0.9677: six translates plus the reversed hairpin partner; the same structure near 1.35).  Proposed rule: translates share
            identical crossing Taylor models (O - A = ell_4 - ell_2, B - A = ell_1 - ell_2 + 14 pi i for every k); the reversed edge has
            c' = -c, f' = q - f and the opposite side (identities re-derived by the round-3 reviewer).  New code in vt-events, vtrack-job and
            the assembler, then the rigour review S2.10.  The plan goes to the user in the chat first.

OPEN MINOR FINDINGS (the workflow fixed none in classes and checks; each final review lists them)
  classes M1-M8 (reports/review-classes-r1-REPORT.txt), trk N1-N5 (review-trk-r2), tracker r3-1, r3-2, MINOR-2 and notes
  (review-tracker-r3), checks MINOR-1..7 (review-checks-r1), including two strengthenings: check (8) to test that the nine values are
  DISTINCT roots, and the D8 double-point threshold (1e-20 is only a factor 34 below the smallest simple point).

AUDIT BY THE MAIN SESSION (11 Oct)
  The four tarballs have the sha256 their last reviewers verified (bundles/*.sha256; e8-track-survey.tar.gz.sha256 written here).
  The logs that end SOME CHECKS FAILED or HARD TIME LIMIT in the delivered role folders are negative tests by design (perturbed inputs,
  collections that must fail, the 150-s limit-and-resume step) or earlier runs whose failure the report diagnoses, with a passing rerun
  (checks/logs/coef-mkcrit.log: the first maker's precision claim, checks REPORT 3.2; d8-curvecheck-1.log: a control criterion;
  classes/logs/validate-5-L8-run1.log: a wrong guard of the builder's own).  No project file changed during the run except the user's move
  of the fix-2 copy-back and the status log; the E8 root inputs were read in place, never copied.

CONTENTS
  README.txt, SHA256SUMS.txt (every file here except README.txt and itself), OMITTED.txt
  BRIEF-D1.txt        the common brief of day 1
  reports/            every REPORT.txt: <role>, review-<role>-r<N>, fix-<role>-r<N>; workflow-journal.jsonl (each agent's returned result)
  bundles/            the four delivered tarballs with .sha256 (NOT yet in PROJECT/scripts: classes and trk get the t-list and the minor
                      fixes first; the survey is a test build)
  d1-records.tar.gz   the whole scratchpad folder e8d1/ (12652 files: scripts, data, logs, test trees, dev folders, the .r1/.r2 copies of
                      every file changed in a fix round), less the 410 files of OMITTED.txt.  Unpack: tar -xzf d1-records.tar.gz -C <dir>
                      (add --force-local for a Windows path with a drive letter)
  OMITTED.txt         files of 100 KB or more left out because a byte-identical copy (sha256) is in the project (scripts/data/e8,
                      scripts/*.tar.gz, cluster/e8-run1 (verified on the project copy), cluster/e8-thim-fix2) or earlier in the archive.
