work/route2e8/d2 -- E8 IRITANI FORM, PART A, DAY 2: THE MINOR-FIX ROUND AND ITS POLISH (e8-thim-classes, e8-thim-trk, e8-coef v3, D8 v3)
(11 Oct 2026, desktop, session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b; the user's decisions of 11 Oct: BRIEF-D2.txt section 0)

Two workflows.
  Minor-fix round, e8-day2 (run wf_78131c8e-01d, 6 agents, 0 errors, about 06:58-09:41): roles classes, trk, checks in parallel; each built,
    then reviewed adversarially by a separate agent that re-ran the tests itself (brief BRIEF-D2.txt).
  Polish p1, e8-day2-polish (run wf_1530e1d6-586, 6 agents, 0 errors, 75 min, about 09:43-10:58): the six MINOR findings the round's reviews
    left (the round had no fix step for minor-only reviews) fixed, each bundle repacked and fresh-unpacked, then one verification review per
    bundle (brief BRIEF-D2P.txt).
  role      round review (B/M/m)            polish review (B/M/m)   delivered (bundles/, sha256 as verified by the polish reviewer)
  classes   r1 READY_AFTER_FIXES 0/0/1      p1 READY 0/0/0          e8-thim-classes.tar.gz 58112ee6 (7364875 bytes, 25 files)
  trk       r1 READY 0/0/3                  p1 READY 0/0/0          e8-thim-trk.tar.gz 0867a7fb (118614 bytes, 27 files)
  checks    r1 READY 0/0/2                  p1 READY 0/0/0          e8-coef.tar.gz VERSION 3 (polished) 12be036c (112420 bytes); D8 v3
                                                                    (local only: checks/out/d8/ in the records, script sha256 8e1e2902)

RESULTS IN BRIEF (the reports give the evidence)
  e8-thim-classes (for submission): tsamples.txt = the 19 times (t0, E7's twelve, and the confirmed 233/1000 12/25 4/5 11/10 5/2 4); the
    day-1 findings M1-M8 fixed (M2: the three controls now inject their defects into the real data path; M3: canonical time 2, a
    strengthening; M8: C1 compares the library versions, with a control); the reference class 5 L8 regenerated on the desktop with the 19
    times (ALL CHECKS PASSED, 36 PASS, 920 s; sha256 13881d2e...; identical to day 1's at its 13 times, events included) and shipped for C5.
    The README recommends "bash submit.sh all" as the first submission (the pilot's collection fails by design).  Consumer test: the final
    e8-thim-trk's driver on the regenerated class at t = 1/1000 and 233/1000, TEST mode, 4/4 PASS.
  e8-thim-trk (waits for the class files): the scope of decision D2 (ten classes: 1 L0, 3' L8, 5 L8, 3 L10, 4' L10, 2' L17, 4 L35, 6 L35,
    2 L49, 1 L26; 9 t each = 90 tasks + the selftest); C3 on label 1 only, now with an IN-PATH control (the same predicate on the 1 L26
    values x (1 + 1e-15) must fail); the polish showed the round's sign/D+1 control was vacuous (a C3 tolerance loosened to 1e-10 still
    passed it).  Cost (day-1 model): 367 kernel-h, about 20 h wall at 20 kernels; pilot 6 L35 about 53 kernel-h, 11 h.
  e8-coef version 3: check (8) of the CRT step strengthened ((8a) root error bound, (8b) nine DISTINCT roots, (8c) Vieta; a malformed or
    all-skipped crit file fails).  17 files are byte-identical in versions 1, 2 and 3, among them every file of the residue jobs; the CRT
    script e8coef-crt.wls differs only in its header and check (8).  So run 1's residues stand and NO Stanage rerun is needed: version 3's CRT
    on run 1's 12 coordinate files passes (84 checks, 8/8 controls) and reproduces the Stanage e8-coef.m.
  D8 version 3 (local, t = 1/2): double-point threshold 1e-60 (was 1e-20), the (3') control on the minimum over the 126 simple points, a PASS
    line for "exactly 57"; ALL CHECKS PASSED, 13 checks, 4/4 controls; the polish builds every threshold label from thrD (probe thrD = 1e-18:
    every label says 1e-18).

INSTALLED IN PROJECT/scripts (11 Oct, by the main session)
  e8-thim-classes.tar.gz, e8-thim-trk.tar.gz, e8-coef.tar.gz (version 3 polished), each with its .sha256 (sha256sum -c: OK).
  The former e8-coef.tar.gz (VERSION 1, c21f228b..., the version of Stanage run 1) is kept as e8-coef-v1.tar.gz; its .sha256 was rewritten
  to name the new file (same hash).

AUDIT BY THE MAIN SESSION (11 Oct)
  The three tarballs have the sha256 the polish reviewers verified (bundleSha256 in the polish journal).  The logs that end SOME CHECKS
  FAILED or HARD TIME LIMIT in the role folders are negative tests by design (the must-fail cases of the collection tests (b), (b2),
  (c-whole), (d), (e), (f); the CRT fixtures malformed, allskip, perturbed, notassoc and the mkcrit hook; the D8 probe thrD = 1e-18; the
  150-s limit-and-resume step 4 of the trk job test; the pilot's collection) or a first try of a test whose fault was the test's own and is
  disclosed (checks c0-G0-p1-unpack.try1.log; classes unpack-fresh, REPORT section 3 T0).  find over the project: no file newer than
  BRIEF-D2.txt except the status log and the files installed above; the E8 root inputs were never copied.

OPEN (at archiving)
  Stanage: e8-thim-classes "bash submit.sh all"; the e8-thim-trk selftest "bash submit.sh 0"; after the classes' copy-back and collection,
    get-classes.sh, the pilot 6 L35, then "bash submit.sh all" (trk REPORT O1-O3: read the pilot's t = 4 and t = 3 logs before the full run).
  trk O4: no collection compares the full samples (ell-positions) of the shipped class files of the seven translates; a seconds-long local
    check after the classes' copy-back is possible (the user decides).
  Not changed (reviewers' not-findings): the unchecked RenameFile result in e8coef-mkcrit.wls and in the CRT write block; the classes
    collection's header lines 6 and 33 still say "validation class" (each explains the regeneration).
  The tracker's minor findings went into the rule-T stage (SP/e8t), not into this round.

CONTENTS
  README.txt, SHA256SUMS.txt (every file here except README.txt and itself), OMITTED.txt
  BRIEF-D2.txt, BRIEF-D2P.txt   the briefs of the round and of the polish
  reports/            every REPORT.txt: <role> (round), <role>-REPORT-P1 (polish), review-<role>-r1 (round), review-<role>-p1 (polish);
                      workflow-journal-minorfix.jsonl and workflow-journal-polish.jsonl (each agent's returned result)
  bundles/            the three delivered tarballs with .sha256 (the same files as in PROJECT/scripts)
  d2-records.tar.gz   the whole scratchpad folder e8d2/ (15884 files: scripts, data, logs, test trees, the .p1 copies of every file changed
                      in the polish, the superseded round tars 07049c59 (classes), 1c92b8db (trk), 12e2b242 (e8-coef v3 before the polish)),
                      less the 332 files of OMITTED.txt.  Unpack: tar -xzf d2-records.tar.gz -C <dir> (add --force-local for a Windows path
                      with a drive letter).
  OMITTED.txt         files of 100 KB or more left out because a byte-identical copy (sha256) is in the project (scripts/data/e8,
                      scripts/*.tar.gz, cluster/e8-run1 (verified on the project copy), cluster/e8-thim-fix2), in the day-1 records
                      (work/route2e8/d1/d1-records.tar.gz:<path>) or earlier in this archive.  Made by mklist2.pl (adapted from d1's
                      mklist.pl; the script is here), run on the session scratchpad.
