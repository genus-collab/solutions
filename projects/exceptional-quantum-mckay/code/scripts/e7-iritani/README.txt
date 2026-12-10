scripts/e7-iritani -- the computations behind the Iritani form of the CRC for E7 (G = 2O): U_K = M_K and symplecticity for [C^2/2O]
=====================================================================================================================================

WHAT IS HERE
  The Mathematica scripts of the whole E7 Iritani chain -- the final certified scripts, the numerical sanity scripts and the reviewers'
  independent checks: 190 run-list entries of 142 scripts and 46 libraries -- with their inputs, their original outputs and the logs of
  their original final runs, packaged so that they run from this folder (packed 8 Oct 2026 by tools/pack-e7i.pl from the project folder
  <project>/work and <project>/cluster; the lists come from the merged inventory of the chain through tools/mk-lists.pl; revised the same
  day after the static review and the user's decisions D1, D6 and D10, see DECISIONS).  Every file, its origin, both sha256 and the changes
  are in PACKAGE.txt; MANIFEST.sha256 lists every file of the folder except itself (check: cd scripts/e7-iritani && sha256sum -c --quiet
  MANIFEST.sha256).  The layout mirrors <project>/work: e7-iritani/<rel> is the packaged copy of work/<rel> (and the records),
  e7-iritani/data/<rel> the verbatim files.  Four bulky record trees are CITED IN PLACE, not copied (decision D6): cited/ holds their
  sha256 lists, with paths relative to the project folder; check them with
      cd <project> && for f in scripts/e7-iritani/cited/*.sha256; do sha256sum -c --quiet "$f" && echo "OK $f"; done

  eki/                      Part B and Part K for E7: e7lg-rays.wls (argument 1 (-10/7+I/7) and the mode: closed = the closed forms and
                            data/e7lg-rays.m; 1..8 = the eight chosen rays numerically, data/e7lg-rays-num<i>.m), eklg-frame.wls,
                            eklg-mkformula.wls, eklg-clustersp.wls, eklg-k2.wls (all with the argument 7)
  route2e7/lr7/p2/          the exact K1 over Q(zeta_8): e7k1x-build, e7k1x-charts (pred, all), e7k1x-analyse (the exact M_K), e7k2x-identity;
                            library e7k1x-lib.wl
  route2e7/rE7/             R_E7: e7-orb, e7-sheet, e7-basis, e7-R (each the archived location block + <name>-body.wls, as run; the bodies,
                            locblock.txt and notes/R-E7-proof.txt are kept as records); check/: the independent check e7rev-B1, e7rev-B2 and
                            e7rev-C (rays 1..8)
  route2e7/cert7/final-check/cmp-final.wls   the desktop check of the certified tracker run against the review's regression runs
  route2e7/cert7/rigour/    records of the tracker rigour review of 6 Oct 2026 (not run): BRIEF.txt, workflow-result.json.txt, and the exact
                            check rev-ustruct.wls that R-E7-proof.txt item 0 cites [EXACT] ("rev-ustruct.wls, rigour/synth/coefcheck"), at
                            its place synth/coefcheck/tree/work/route2e7/cert7/rev/rev-ustruct.wls (sha256 11c18f69...; the same in the
                            review's tarball, e7rev/coef/tree/... and e7rev/synth/coefcheck/tree/..., and in the session scratchpad), with
                            the log of its run in the review, from-tarball/e7rev/coef/logs/rev-ustruct.log (the tarball member
                            e7rev/coef/logs/rev-ustruct.log: 42 PASS, 0 FAIL, controls 6/6; REPORT-coef.txt), and of the synthesis' rerun,
                            synth/logs/spot/rev-ustruct-rerun.log (42 PASS, 0 FAIL, 6/6; FINAL-REPORT-synth.txt); the reports are in
                            data/route2e7/cert7/rigour/reports
  route2e7/lr7c1/c1-pre/logs/   records: the seven runs steps156-c-{mock,default,a3-snapshot,snapshot-0917} and steps156-d-{mock,default,
                            snapshot-0917} on mock data and snapshots that the lr7c1 README lists as final logs (superseded by c1-asm's
                            steps156-c-final / -d-final on the frozen files, which are run-list entries)
  route2e7/lr7/             workflow 1 (p1, p3, a1, a2, b, v), route2e7/lr7c1 workflow 2 (stage C1), route2e7/lr7c23 workflow 3 (the link C2
                            and C3), route2e7/lr7d4 workflow 4, route2e7/lr7d5 workflow 5 (w5-ident: the E7 identification), route2e7/lr7m6
                            workflow 6 (m6-asm: the E7 main theorem); each workflow's README.txt and the agents' REPORT.txt / SHA256SUMS.txt
                            are kept as records next to the scripts
  data/                     verbatim, at their work/ paths: every input the scripts read, the ORIGINAL output of every run (the comparison
                            references of tools/compare-e7i.pl, and the inputs of a run made on its own), and a verbatim copy of every
                            packaged script and library (read when a script hashes it or reads it as text);
                            data/project/cluster/e7-track-final  THE CERTIFIED TRACKER RUN (Stanage copy-back of 6 Oct 2026,
                                results/VERDICT.txt "VERDICT: CERTIFIED (0, 6]", CODE-SHA256SUMS.txt; its bundle is scripts/e7-track-final.tar.gz);
                            data/route2e7/cert7  the coefficient certificate (data/e7-coef.m exact, data/coord-p*.m, e7-bound, the CRT
                                e7coef-crt.wls and its log logs/crt-desktop.log) and the tracker records (tracker/, tracker/data/e7-coef.m =
                                the balls), with rigour/reports = the reports of the tracker rigour review of 6 Oct 2026; without rigour/'s
                                tarball and synth/ and without cert7/cluster/ (cited, below);
                            the record trees route2e7/lr7c1/c1-asm/final (the frozen corner files), route2e7/lr7c1/v-kraw2/in (v-kraw2's frozen
                                inputs), route2e7/lr7c23/{c2-link,c3-one,c3-two} (read as records, logs and SHA256SUMS.txt included, by c3-asm
                                and v-rev3);
                            data/scratchpad/  the files that two runs read from the session scratchpad of the large-radius workflows and that
                                were never copied into work/ (cmp-final.wls: final-check/assembly-cluster.m = cluster/e7-track-final/results/
                                jobs/assembly.m, final-check/e7-track-final/results/jobs/assembly.m = work/route2e7/cert7/final-check/assembly-
                                desktop.m, e7rev/synth/runs-final/... = members of rigour/e7rev-2026-10-06.tar.gz; each checked equal to the
                                scratchpad file); data/route2e7/rE7/check/vt-arith-copy.wl (= the pinned vt-arith.wl) and e7-sheet-run2-
                                snapshot.m (the e7-sheet.m of the superseded run 2, which e7rev-C reads), copied from the scratchpad folder
                                e7rev-R (the reviewer's folder, of which work/route2e7/rE7/check is the project copy);
                            data of the excluded track7, thim7 and op7 that packaged runs read (state-A.m, route2e7-track.m, -plot.tsv,
                                thim7-cluster.m, route2e7-op.m), the E6 regression inputs (e6i/data, eki/data/e6lg-*.m, route2/lr/trop)
  logs-original/            the log of the original final run of every run-list entry (tools/origlogs.txt), at its work/ path
  cited/                    CITED IN PLACE, NOT COPIED (decision D6): one sha256sum list per cited project file or folder, paths relative to
                            the project folder (PACKAGE.txt: kind 'cited', with the number of files and bytes):
                              project-cluster-e7-coef.sha256  cluster/e7-coef, the copy-back of the coefficient-certificate run (bundle
                                scripts/e7-coef.tar.gz; 2146 files, 139.9 MB);
                              route2e7-cert7-rigour-e7rev-2026-10-06.tar.gz.sha256  the review's tarball (1 file, 262.1 MB; the six members
                                that cmp-final.wls reads are shipped in data/scratchpad/e7rev/synth/runs-final/, see below);
                              route2e7-cert7-rigour-synth.sha256  work/route2e7/cert7/rigour/synth, the review's synthesis (234 files,
                                86.5 MB; rev-ustruct.wls and its rerun log are also copied as records, see route2e7/cert7/rigour/ above);
                              route2e7-cert7-cluster.sha256  work/route2e7/cert7/cluster, the build trees of the two cluster bundles (83
                                files, 27.1 MB).
                            No packaged script reads them.  Verify (read only):
                              cd <project> && sha256sum -c --quiet scripts/e7-iritani/cited/<name>.sha256
  tools/                    pack-e7i.pl (the packer), unpack-e7i.pl (its exact inverse: rebuilds every original), mk-lists.pl (the lists from
                            the inventory), pkg-list.txt, pkg-header-e7i.wl (the package header), pairs/, locblock-*.txt (the removed location
                            blocks), origlogs.txt, runs-e7i.txt (the run list), deps-e7i.tsv (dependencies, layers, expected verdicts, logged
                            run times), outputs-e7i.tsv (the files each run writes), run-par-e7i.pl (the parallel scheduler), compare-e7i.pl
                            (the comparison with the originals), README-e7i.txt (this file).  pkg-list.txt row kinds: S, L, D, T, X, V, P and
                            C (cited in place), as in its header; PACKAGE.txt kinds: script, library, data, record, tool, log, cited.
  The shared data are read from scripts/data (e7/e7-group-data.m, e7/e7-orbits.m, e7/jop-e7-NJ4.m, e7lg/curveE7-raw.m, e6/e6-group-data.m),
  not copied.

HOW THE SCRIPTS FIND THEIR FILES
  Each script starts with the package header (tools/pkg-header-e7i.wl; the rest is the original script with the rewrites listed in
  PACKAGE.txt).  From the script's own path it finds scripts/e7-iritani (pkgIRoot), scripts/data (pkgData), e7-iritani/data (pkgSP) and
  scripts/out/e7-iritani (pkgOut).  The project folder and the session scratchpad of the original runs are replaced by two virtual
  folders, pkgVProj = e7-iritani/@project and pkgVSP = e7-iritani/@scratchpad, which are never created (Global`TCProj = pkgVProj and
  Global`TCWork = pkgVProj/work replace the location block of the archived sources eki/ and rE7/).  Every file operation of the scripts
  and libraries goes through a wrapper (pkgGet, pkgImport, pkgPut, pkgExport, pkgCreateDirectory, pkgFileHash, pkgFileExistsQ,
  pkgDirectoryQ, pkgFileByteCount, pkgFileNames, ...) which maps the path to <rel> = its path relative to work/ (the scratchpad folders
  e7lr, e7lr2, ..., e7lr6 are work/route2e7/lr7, lr7c1, lr7c23, lr7d4, lr7d5, lr7m6; project files outside work/ are project/<path>) and
  then: a WRITE goes to scripts/out/e7-iritani/<rel> (printed once as "[pkg] write -> ..."; no shipped file is ever written); a READ takes
  the file this run wrote, else (for the files of the list pkgVerbatim) the shipped copy, else the regenerated log scripts/logs/<tag>.log
  if <rel> is the final log of a run-list entry and that log exists, else a file an earlier run wrote in scripts/out/e7-iritani/<rel>,
  else the shipped copy e7-iritani/data/<rel> (a log: logs-original/<rel>); redirected reads are printed once as "[pkg] read <- ...".
  A Get of a .wl/.wls loads the packaged copy e7-iritani/<rel>; a script or library that is hashed or read as text is read from its
  verbatim copy in data/ (so the hash checks of the original scripts check the original texts; the code that runs is that text with the
  path rewrites of PACKAGE.txt, which tools/unpack-e7i.pl undoes exactly).
  So a run made on its own reads the shipped originals of its inputs, and in a regeneration in dependency order (tools/run-par-e7i.pl, or
  run-all.sh in the order of the run list) each run reads the outputs and the logs of the runs before it.  Exceptions, read from the
  shipped originals by every script (pkgVerbatim), because their regenerated copies store machine paths, hashes of the regenerated logs or
  of rewritten files and so cannot match the sha256 that later scripts pin: route2e7/lr7/p3/e7-JZ-leading.m, lr7d4/d12/data/d12-a.m and
  d12.m, lr7d5/w5-rep/data/rep-paths.m, lr7d5/w5-split/data/split.m, lr7m6/m6-K/data/K.m and lr7c23/c2-link/data/link.m (pinned 74aff590;
  the decision of the inventory); and, for c3-asm/asm-a, -b, -c and v-rev3/vr3-a, -b, -c, the record trees lr7c23/c2-link, c3-one, c3-two.
  Their regenerated copies are compared with the originals by tools/compare-e7i.pl.  Arguments that start with "-" are written in
  parentheses ((-10/7+I/7)); the scripts read them with ToExpression, so the values are those of the original runs.

HOW TO RUN
  One run, locally, from scripts/ (one kernel, the project's lock and in-kernel hard time limit):
      bash run-wl-tc.sh 900 e7-iritani/eki/eklg-frame.wls 7
      bash run-wl-tc.sh 7200 e7-iritani/eki/e7lg-rays.wls 1 "(-10/7+I/7)" 3
  (run-wl-tc.sh takes the project's machine-wide lock, which the next runner call treats as stale after 7200 s: start no other runner
  call while a ray run holds it.)
  By tag, once the Wolfram lines of tools/runs-e7i.txt are in scripts/runs.txt:   ONLY=e7i-eki-frame,e7i-eki-mkformula bash run-all.sh
  (the bash entry e7i-c2-verdict, verdict-recheck.sh, needs no kernel: run it as  bash e7-iritani/route2e7/lr7c23/c2-link/verdict-recheck.sh;
  run-all.sh runs only Wolfram scripts, so that line must not go into scripts/runs.txt).
  The whole regeneration (190 entries, at most N kernels at once, each entry after the entries it depends on; logs in scripts/logs/<tag>.log
  and rows in scripts/logs/SUMMARY.tsv in the format of run-all.sh):
      perl e7-iritani/tools/run-par-e7i.pl <scripts folder> 5
      perl e7-iritani/tools/compare-e7i.pl <scripts folder> --report=<file>
  run-par-e7i.pl is restartable: an entry whose log already succeeds is skipped; an entry that is run again (its log deleted or failing)
  INVALIDATES every entry that depends on it and had succeeded, which then runs again after it; so does a dependency whose log is newer
  than the entry's own (it ran again after it).  With --only=tags, invalidated entries outside the selection are reported STALE (exit 1;
  the next run without --only runs them).  Stopping: Ctrl-C in its terminal interrupts the scheduler AND the runs it started (they end
  without a verdict and run again at the next start); to stop only the scheduler end its perl process alone (kill <pid>), its runs go on to
  their limits.  It refuses to start while scripts/logs/.run-par.lock exists: after a crash or a stop FIRST check that no kernel of the old
  run is still running (tasklist //FI "IMAGENAME eq wolfram.exe" in Git Bash; when in doubt wait until none is listed: every run ends at
  its own limit), and only then remove the lock by hand (rmdir scripts/logs/.run-par.lock); the refusal message lists the wolfram.exe
  processes it sees.
  For a fresh regeneration remove scripts/out/e7-iritani and the e7i-*.log files of scripts/logs first.  run-par-e7i.pl starts the longest
  remaining path first (rays-closed -> eki-k2 -> ... -> rep-c -> ident-a -> m6 asm-a; total logged work 5.5 kernel-hours on the laptop).
  The in-kernel limits of the run list are at least twice the original run times (600 s at least; 7200 s for the eight ray runs (D1),
  3000 s for e7-sheet, 3600 s for eki-k2).
  REGENERATION OF 8 Oct 2026 (the desktop, Mathematica 13.0.0 for Windows, 6 cores, 5 kernels, from the staging copy of this package by
  tools/run-par-e7i.pl): 190/190 entries succeeded in 47 min (18:41-19:28); none deviated from its expected verdict; the ray runs took
  105-134 s each (735-940 s on the laptop, where nine ran at once), eki-k2 393 s (1775 s), e7-sheet 1512 s (1354 s; limit 3000 s).  The
  comparison (tools/compare-e7i.pl, 12/12 controls, confirmed by an independent comparison with other tooling): outputs 97 BYTE-IDENTICAL
  (among them e7lg-rays.m, e7lg-rays-num1..8.m, e7lg-k2.m, link.m, rep.m, loc.m, B.m and every file pinned by sha256 downstream), 15
  IDENTICAL AFTER NORMALISATION (exactly the list below), 1 DIFFERENT (d12.m, only the two log hashes, below); logs: check lines
  byte-identical in 170 of 190, the 20 others exactly as listed below (the 9 ray logs, the 8 v4-scan logs, the 3 c3-one logs).  After
  the regeneration e7i-v-compare was added to the dependencies of e7i-d5-identa (tools/deps-e7i.tsv; ident-a reads its log as a control,
  ident-a.wls l.79-80; on 8 Oct it had finished before ident-a).  The logs of that regeneration are installed as scripts/logs/e7i-<tag>.log.

WHAT THE RUNS SHOULD PRINT (the original runs; logs-original/)
  Every run ends with ALL CHECKS PASSED, except (reported as they are; tools/deps-e7i.tsv gives the expected verdict of each entry):
    e7i-v-compare     SOME CHECKS FAILED, 72 passed, 3 failed (C1 'rel decreases', C1 'fitted c in [0.6, 1.4]', the C3 control 'A3: the
                      gap-0 sheets of P_n in every gap'), the agreed result of workflow 1 (lr7 README, v REPORT 3.4-3.5); its log is also a
                      control that ident-a must reject (its control A1; m6 asm-a does not read it)
    e7i-v-val-flip    SOME CHECKS FAILED, 3 passed, 2 failed, by design (v REPORT); its output data/val-flip-t8-j8.m is read by v-flipcheck
    e7i-c2-verdict    (bash, no check lines) the line "VERDICT: CERTIFIED (0, 6] -- ..." (also written, with a date, to logs/verdict-recheck.txt)
  Scripts that changed after their final logs (the regeneration of 8 Oct 2026 was the first run of the packaged text; compare-e7i.pl shows
  the lines):
    eki/e7lg-rays.wls the precision check of the eight ray runs: the logs come from the text launched on 24 Sep 2026 09:06:59Z (= head -n 88
                      of eki/e7lg-rays-v2.wls + eki/e7rays-tail3.wl, kept as a record), the packaged file carries the later first-order
                      forward-error measure ("the integrand values carry absolute errors below 1e-32 |h Pi(0)|"), first run for E7 in
                      the regeneration of 8 Oct 2026 (D1, confirmed by the user): in each of the logs rays-1..8 that check line replaces
                      the old one (PASS) and the informational line "minimal precision of the curve coefficients along the contours
                      83.7 (needed: 50)" becomes "max absolute error of the integrand values along all contours ... |h Pi(0)|" with
                      the maxima 4.69e-50 on the five C_4 rays and 7.03e-50 on the three C_6 rays; mode closed does not execute the
                      changed code; e7lg-rays-num1..8.m and e7lg-rays.m regenerated BYTE-IDENTICAL; the rays are pinned by the pairs
                      of D10 (two more checks and one more control at the end of all nine ray logs, before === SUMMARY)
    route2e7/lr7/v/v-thim-val.wls (a comment block) and v-book.wl (changed after both v-thim-val runs)
    route2e7/lr7d4/v-rev4/v4-misc.wls (edited after its '8 W' log; the W check of the later '8 NW' run is the same)
  Outputs that are not byte-identical by design: kraw-squares.m (a date and stored machine paths, "coefFile" ...), kr2-containment.m (a
  date), thim-t*.m and e7-corner-series.m ("time" fields), verdict-recheck.txt (a date), and the files of pkgVerbatim above (stored
  paths; d12.m also stores the sha256 of the logs that d12-c audits, here the regenerated ones, so its comparison shows those hashes as
  DIFFERENT; d12-a.m, rep-paths.m, split.m and K.m store input hashes, equal unless an input differs).  compare-e7i.pl normalises dates,
  run times in their contexts ("[12.3 s]", "run time 12.3 s", ...; a bare "<number> s" is compared, it can be the variable s) and machine
  paths; Wolfram data files (.m) are compared as canonical items, after joining the "\" + newline continuations with which Put wraps long
  strings and lines, so that a stored path compares equal wherever Put broke it (its controls show that a changed hash or file name inside
  a wrapped path string stays DIFFERENT).
  Lines that differ from run to run (seen in the regeneration of 8 Oct 2026; no computed quantity changes):
    the 8 v4-scan logs (e7i-d4-v4scan-t8-lowA, -midA1, -midA2, -midB, -hiA, -hiB, -t12-endsLo, -t12-endsHi): their SANITY check line
                      ("the Newton on the RAW orbit sums, started 10^-6 away, converges back ... max defect 8.9462e-101, ...") prints
                      Newton residuals that change between runs, because v4lib.wl l.148 starts that Newton from an unseeded RandomReal
                      perturbation (no SeedRandom; the original text is kept); the thresholds (defect < 10^-(prec-30) = 1e-80 at
                      prec 110, maxDiff < 1e-20, maxShift < 1e-40) are met by 20 to 60 orders; compare-e7i.pl reports these 8 logs
                      DIFFERENT at every regeneration: check that the differing line is that SANITY line and that it passes.  The same
                      noise appears in NON-check diagnostic lines (raw defect, shift) of v4misc-t20-T, v4misc-t8-TC and v4sharp-t8/t12/
                      t16/t20, whose check lines are identical.
    e7i-a2-sym        prints a Module-local symbol with a kernel-dependent serial number in an informational line (lam$3027 -> lam$3073).
    c3one-a, -b20, -b12  check lines "sha256 of <path> = <hash>" print the path in the form of the tree they run in; the hashes are equal.
  The scheduler's [OK] for e7i-v-compare and e7i-v-val-flip compares only the verdict and the FAIL count with the expected ones; which
  checks failed is seen by compare-e7i.pl (CHECK LINES BYTE-IDENTICAL for both in the regeneration).  The SUMMARY.tsv row of the bash
  entry e7i-c2-verdict carries the verdict "no verdict line" (run-all.sh's rule knows no VERDICT: line); the scheduler judges that entry
  by its exit code and the VERDICT line of its log.

WHAT IS NOT RUN BY THE PACKAGE
  The certified tracker run, the coefficient certificate (its CRT e7coef-crt.wls and the modular runs), the tracker rigour review (records:
  the reports in data/, BRIEF.txt, the result and rev-ustruct.wls with its logs in route2e7/cert7/rigour/; the copy-back cluster/e7-coef,
  the review's tarball and synth/ cited in cited/; their bundles are scripts/e7-track-final.tar.gz and scripts/e7-coef.tar.gz), the
  excluded numerical evidence track7, thim7, op7 and verify7 (only the data files that packaged runs read are shipped), the development,
  exploration, probe and diagnostic scripts and runs (their logs stay in work/), the c1-pre runs steps156-c/-d on mock data and snapshots
  (superseded by c1-asm's runs on the frozen files; the two scripts and the seven logs are kept as records in route2e7/lr7c1/c1-pre), and
  the reviewer's re-run copies (v-rev3/rerun, v-rev/rep, v-rev4/copies: v4lib.wl reads the same files from the lr7d4 folders, pair
  tools/pairs/v4lib-cpdir.txt).

DECISIONS MADE IN PACKAGING (8 Oct 2026; numbered as in the packer's report; the open items O1-O10 of the inventory)
  D1  (O1) e7lg-rays.wls: the CURRENT text is packaged (the plan of 24 Sep: "should be rerun once for consistency before packaging");
      CONFIRMED by the user on 8 Oct 2026.  The regeneration of 8 Oct 2026 was its first run for E7: the forward-error check passed on all
      eight rays (maxima 4.7e-50 and 7.0e-50 |h Pi(0)| against 1e-32) and the numerical outputs regenerated byte-identical; the eight ray
      runs have the limit 7200 s (they took 105-134 s).  The text that produced the logs is recoverable from the records (see above).
  D10 (found by the desktop check of MAJOR-4 of the static review, 8 Oct 2026) e7lg-rays.wls chose the eight rays greedily, by
      First[MaximalBy[...]] on the smallest singular value of the normalised rows at machine precision.  Along the certified choice the
      greedy rule meets EXACT ties (equal scores to 39.6 digits from the 40-digit rows) at steps 1 (all 44 rays), 2 ({4,3},{4,5}),
      3 ({6,0},{6,6}), 5 ({6,3},{6,9}), 7 ({4,1},{4,7}) and 8 ({4,2},{4,6}); machine rounding broke them, and at step 8 differently on the
      laptop ({4,2}, used by the whole certified chain: R_E7, K2, m6B-exact) and on this desktop ({4,6}).  No list-order tie-break
      reproduces the certified choice (it takes the later candidate at step 5 and the earlier one elsewhere; a first-in-list rule was tried
      and gave {6,3} at step 5).  APPROVED by the user on 8 Oct 2026 (option A'): the pairs tools/pairs/rays-pin.txt pin the certified rays
      {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2} (taken from cands through MaximalBy as before, so chosen is the same expression) and, in a second block
      just before the SUMMARY (after every output is written: evaluating the 40-digit rows of all candidates earlier changes the trailing
      digits of the stored rows), checks that at each of the 8 steps the pinned ray's score equals the best score of the remaining rays to
      a relative 10^-30 from the 40-digit rows (a greedy choice up to exact ties), with a control ({12,0} at step 8, score 0.33 against
      0.67, must fail), and that chosen is the pinned list.  The nine ray logs therefore carry two more PASS lines and one more control
      than logs-original, at the end.  They are the only pairs that change a computation (the other pairs change paths).
  D2  (O2) e7rev-C's two inputs that exist only in the session scratchpad (vt-arith-copy.wl, e7-sheet-run2-snapshot.m) are shipped from
      there into data/route2e7/rE7/check/.
  D3  (O3) The outputs that store machine paths or hashes of rewritten files/logs are read from the shipped originals (pkgVerbatim) and
      compared after normalisation; the pins are unchanged.
  D4  (O4) The auditors (d12-c, d3asm-a, ident-a, m6 asm-a, e7rev-B2) audit the REGENERATED logs when they exist (scripts/logs/<tag>.log),
      otherwise logs-original; c3-asm and v-rev3 audit the verbatim record trees.
  D5  (O5) e7i-v-compare and e7i-v-val-flip run with their expected verdicts (deps-e7i.tsv); the scheduler counts them as succeeded when
      they fail exactly as before.
  D6  (O6, O7) AS DECIDED by the user on 8 Oct 2026: the certificate proper is COPIED (work/route2e7/cert7 without rigour/ and cluster/;
      cluster/e7-track-final; rigour/reports; rigour/BRIEF.txt, rigour/workflow-result.json.txt and rev-ustruct.wls with its two logs as
      records), the bulky record trees are CITED IN PLACE, not copied: cluster/e7-coef, rigour/e7rev-2026-10-06.tar.gz, rigour/synth and
      work/route2e7/cert7/cluster (cited/*.sha256; C rows of tools/pkg-list.txt).  The six tarball members that cmp-final.wls reads stay
      shipped as data (D8).
  D7  (O8, O9) Excluded: verify7 and the optional records of the large-radius workflows (their BRIEFs, result JSONs, WRITEUP-NOTES.txt,
      diag-tw).  The seven c1-pre logs steps156-c/-d of the lr7c1 README, first excluded, are kept as records (review MINOR-7).
  D8  (F3) cmp-final's scratchpad inputs are shipped in data/scratchpad/: final-check/assembly-cluster.m (= cluster/e7-track-final/
      results/jobs/assembly.m), final-check/e7-track-final/results/jobs/assembly.m (= cert7/final-check/assembly-desktop.m), and
      e7rev/synth/runs-final/{start/start.m, start/start-theory.m, jobs/ev-00/result.m, jobs2/{tstar,t1004,fixed}/result.m} (members of
      the rigour tarball); each checked equal to the file in the session scratchpad.  No script change.
  D9  (F12, O10) The argument (-10/7+I/7) in parentheses; steps156-c/-d take "c1-asm/final" (the same folder, relative to
      work/route2e7/lr7c1) instead of the absolute scratchpad path; verdict-recheck.sh is a runnable bash entry (scheduler only; its line
      must not go into scripts/runs.txt); kr2-main reads a1's libraries as text from their verbatim copies; a FileHash, FileExistsQ or
      FileByteCount after a write reads this run's out/ copy; v4lib's cpDir -> the lr7d4 folders (pair); e7i-d4-v4misc-t8-W is kept (it
      runs the current v4-misc.wls).

INSTALLING INTO THE PROJECT (after the regeneration; the main session, one machine active)
  1. Copy the staged scripts/e7-iritani to <project>/scripts/e7-iritani (which must not exist yet) and check it there:
     cd <project>/scripts/e7-iritani && sha256sum -c --quiet MANIFEST.sha256; then the cited lists from <project> (WHAT IS HERE).
  2. Copy the regenerated outputs scripts/out/e7-iritani to <project>/scripts/out/e7-iritani.
  3. Copy the regenerated logs scripts/logs/e7i-*.log into <project>/scripts/logs/ and append their rows of scripts/logs/SUMMARY.tsv to
     <project>/scripts/logs/SUMMARY.tsv (gen-readme.pl reads them there and keeps the last row per tag).
  4. Append the Wolfram lines of tools/runs-e7i.txt (not the e7i-c2-verdict line) to <project>/scripts/runs.txt.
  5. Regenerate <project>/scripts/README.md with gen-readme.pl, a new head (work/pkg/README.head.md) and version line (CLAUDE.md).
