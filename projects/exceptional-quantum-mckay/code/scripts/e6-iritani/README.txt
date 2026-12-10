scripts/e6-iritani -- the computations behind Section 16 of main_E_backup.tex (the Iritani form of the CRC for E6, G = 2T) and its appendix
=====================================================================================================================================

WHAT IS HERE
  The Mathematica scripts whose results Section 16 and the appendix cite, with their inputs, packaged so that they run from this folder
  (packed 1 Oct 2026 by tools/pack-e6i.pl from the scratch folder of the original computations; the additions of 2 Oct 2026, packaged by the
  main session and listed in the header of PACKAGE.txt, are the F7 fix, the runnable coefficient certificate and two diagnostic data sets).
  Every file, its origin and its sha256 are in PACKAGE.txt; MANIFEST.sha256 lists every file of the folder except itself (check: cd
  scripts/e6-iritani && sha256sum -c --quiet MANIFEST.sha256).  The MANIFEST.sha256 files inside data/route2/vtrack/final-out and
  data/route2/vtrack/survey-out are those of the cluster bundles that ran (most of the files they list are not in these folders): they are
  pinned as files by the top-level MANIFEST.sha256 and are checked against their bundles, scripts/e6-vtrack-final.tar.gz (105 files) and
  scripts/e6-vtrack-survey-fixed.tar.gz (172 files), not by sha256sum -c in place.

  e6i/                      Part B (the orbifold-point Jacobian B: e6lg-op2.wls, e6lg-rays.wls) and Part K (e6lg-fix.wls the fixed points of Z,
                            e6lg-frame.wls the framings and pairings, e6lg-clusters.wls the 2T-clusters and the McKay matrix M_K,
                            e6lg-iritani.wls, e6lg-apred2.wls the closed form of A^{-1} from Part K, e6lg-identity.wls the identity exactly)
  eki/                      Part K, the independent check of the clusters over the prime field F_1008001 (all three run with the argument 6):
                            eklg-frame.wls (fixed points and framings, written to eki/data), eklg-mkformula.wls (the candidate M_K from the
                            covariant degrees, checked exactly against M_K^A of e6lg-clusters.wls), eklg-clustersp.wls (the clusters mod p:
                            62 patterns, 7 verified solutions of the chart equations = 6 isolated clusters and the one-parameter family,
                            M_K equal to the candidate exactly)
  route2/lr/                items 1-3: trop/ (local models), target/ (C_target = R^{-1} A^{-1}, the large-t geometry), corner/ (corner and
                            plateau integrals), global/ (the global bookkeeping, C_derived = C_target), verify/ (independent verification)
  route2/lr4/               item 4 (stability for t >= 5): asym/ (certified enclosures), comb/ (the conditions), stab/ (certified cover),
                            verify/
  route2/lr5/               item 5 (error bounds and identification): frame/, local/, global5/, verify/, and assumption-L/:
                            lr5-assmL-exact-v2.wls, the certification in exact rational arithmetic of the local inequalities lem:E6IL (the
                            validity conditions and the Theta sums of lem:E6Ilocal(c) at the ends of the widened ranges at t = 8; the former
                            Assumption (L) of the write-up) from data/route2/lr5/local/data/loc-bounds.m (sha256 932b1721...); its verbatim copy,
                            sha256 f0e0ab97..., is data/writeup/final/mf1/lr5-assmL-exact-v2.wls; records: run1/lr5-assmL-exact.wls (version 1,
                            the script of run 1) and README-after-run.txt (the notes that came with it)
  route2/links/             the links between the certificate and items 1-5: F4/ (item 4's discriminant = the tracker's polynomial), F6/ (R
                            recomputed from the certified data), F7/ (the branch conventions), verify/
  route2/prod/e6-thimble-prod-v2/   fit.wls: the large-radius fit of the production thimble run (bundle v2, the main run); assemble.wls is
                            kept as a RECORD only (it needs the 532 per-task records of that run, which stayed on the cluster)
  route2/thimble/, route2/s2/fix3/fix3/   the thimble and classes libraries the route-2 scripts load
  route2/vtrack/final/trule/tracker-v3/coefcert/   THE COEFFICIENT CERTIFICATE, runnable (added 2 Oct 2026): exact-nmat.wls, exact-disc.wls,
                            exact-coef.wls, exact-cert.wls, exact-start-check.wls, points-check.wls and their library e6lie.wl, packaged from
                            the original run folder route2/vtrack/rigour/coef (its five exact-*.wls and e6lie.wl are byte-identical to the shipped
                            copy under data/); a SEQUENTIAL chain, the run-list entries e6i-cc-* (HOW TO RUN).  It proves that the tracker's
                            data/e6-coef.m contains the exact coefficients B_{m,M} of D(Lambda; t) = Disc(Y(X(t)) - Lambda e_3), and gives the
                            exact Weyl discriminant in orbit sums (e6-disc-exact.m) and the exact coefficients (e6-coef-exact.m);
                            points-check.wls (informative, non-rigorous numerics) reads the 10 builder points
                            data/route2/vtrack/rigour/coef/data/dft-1_4-248/pt-<p>.m
  data/                     the inputs, verbatim, in the folder layout of the original runs (data/e6i/data/..., data/eki/data/...,
                            data/route2/...)
  data/route2/vtrack/final/trule/tracker-v3/   THE REVIEWED TRACKER CODE (tracker-v3, review verdict APPROVED; its own SHA256SUMS.txt),
                            including coefcert/ (the coefficient certificate: exact-coef.wls, exact-cert.wls, exact-nmat.wls, exact-disc.wls,
                            exact-start-check.wls and their data) -- data, verbatim: the package does not run the tracker; it runs the
                            coefficient certificate from its packaged copy route2/vtrack/final/trule/tracker-v3/coefcert/ (above)
  data/route2/vtrack/final-out/   THE CERTIFICATE: the copy-back of the final certified run of the validated tracker on (0, 6] (bundle
                            e6-vtrack-final v1.1): results/VERDICT.txt "VERDICT: CERTIFIED (0, 6]", results/assembly.m ("certified" -> True),
                            logs/assembly.log (last line "CERTIFIED: (0, 6] (partial assembly: False)"), 204 checks passed, 13/13 controls,
                            MANIFEST.sha256 of the bundle that ran (105/105 matched), CODE-SHA256SUMS.txt -- data: the package does not run it
                            (the tracker's own bundle is scripts/e6-vtrack-final.tar.gz, sha256 67ce17fc...)
  data/route2/vtrack/survey-out/   THE SURVEY (diagnostic, not used in a proof): the copy-back, as returned by the cluster, of the survey of
                            the tracker code frozen before the rigour review, on (0, 20] (bundle e6-vtrack-survey v1.1 = v1 with three fixes,
                            to two shell scripts and the README, none in the Mathematica code; scripts/e6-vtrack-survey-fixed.tar.gz,
                            sha256 8d7e52f1...): tasks.tsv (87 tasks), the results and logs of every task, results/survey-map.txt and
                            logs/survey-assembly.log (SUMMARY "certified 19.99 of 20. (99.95 %) in 88 piece(s); gaps 2 (length 0.01)", both
                            gaps in [0.5019, 0.5120]; "SURVEY VERDICT (diagnostic until the code is reviewed): INCOMPLETE"), and
                            MANIFEST.sha256 of the bundle that ran (the one in that tarball, whose 172 files all match it; most of them are not
                            in this folder) -- data: the package does not run it (the bundle's vt-*.wl, e6-def.wl, survey-common.wl and
                            data/e6-*.m are byte-identical to those in data/route2/vtrack/survey/dev)
  data/route2/prod/v3-results/   the copy-back of the cross-check run of the production thimble bundle (e6-thimble-prod v3,
                            scripts/e6-thimble-prod-v3.tar.gz; numerical, not used in a proof): logs/assemble.log (532 E6TThimble values and
                            99 v-lib values; "checks: 267 passed, 7 failed;  controls: 9 of 9 detected": the v-lib cross-checks of 1' at
                            t = 10 and of 2'' at t = 67/4, 75/4, 20, and three checks that depend on them), logs/fit.log (15 checks, ALL
                            CHECKS PASSED), logs/status-round1.txt, and data/e6-fit.m (equal to data/route2/prod/main-results/data/e6-fit.m
                            except for its "date" entry) -- data: the package does not run it (the main run's copy-back is
                            data/route2/prod/main-results)
  logs-original/            the log of the original run of every packaged run (same relative paths as in the scratch folder), and, as records,
                            route2/links/verify/logs/repro-exact-nmat.log and repro-exact-disc.log: the re-run of coefcert/exact-nmat.wls
                            (16 PASS) and exact-disc.wls (8 PASS) made in the links verification, whose output data/e6-disc-exact.m was
                            byte-identical to the certified one (sha256 7518f301...); and, as a record,
                            writeup/final/mf1/lr5-assmL-exact-run1-IntegerSqrt-unevaluated.log, run 1 of the certification of lem:E6IL (see
                            WHAT THE RUNS SHOULD PRINT)
  tools-perl/               the Perl checks cited in rmk:E6Iverification (c), (d), (e), verbatim, with their logs; exact integer or rational
                            arithmetic (Math::BigRat for slope-cancoord-check.pl), no floating point in any decision; run with perl, not by the
                            run list.  slope-cancoord-check.pl: the containment test of lem:E6Icancoord (7 certified slope balls, 1 control;
                            usage: perl slope-cancoord-check.pl data/route2/vtrack/final-out/results/start.m); book2.pl: the third implementation
                            of the bookkeeping rules of lem:E6Ibook (5 controls; reads its inputs from the absolute scratch path in its line 12,
                            $SCR, to be edited to run elsewhere); levi-grades.pl: re-reads the stored Levi form (absolute path in its line 7);
                            ratecheck.pl: recomputes the rate values of lem:E6Ilocated(c) exactly
  tools/                    the packer: pack-e6i.pl, its list pkg-list.txt, the header pkg-header-e6i.wl, the pairs, the run list runs-e6i.txt
                            (the entries for scripts/runs.txt), origlogs.txt, mk-tasks.pl (the task table of the cluster bundle), scan-deps.pl
                            (the static scan of the file references), build-bundle.sh (the cluster bundle), finish-stage.sh, install-to-project.sh

HOW THE SCRIPTS FIND THEIR FILES
  Each script starts with a header block (inserted by the packer; the rest is the original script, with the path literals replaced as listed
  in PACKAGE.txt).  From the script's own path it sets pkgSP = scripts/e6-iritani/data (the inputs: every path that pointed into the scratch
  folder of the original runs now starts there), pkgData = scripts/data (data/e6/e6-group-data.m), pkgCode = scripts/e6-iritani and
  pkgOut = scripts/out/e6-iritani.  Every write (Put, PutAppend, Export, DumpSave, CreateDirectory) goes to the same relative path under
  scripts/out/e6-iritani (printed as "[pkg] write -> ..."), so the shipped inputs are never overwritten; a file the script itself has written
  is read back from there; a library loaded with Get comes from its packaged copy under scripts/e6-iritani (Import and the hash checks read the
  shipped, unmodified files).  The scripts that compare sha256 values (route2/links) check the verbatim copies under data/.  Each run reads
  the SHIPPED inputs (a run never reads what another run of the package wrote), so the runs are independent of each other and of their order,
  with one exception: the coefficient certificate's data/nmat.mx (about 124 MB, a DumpSave file, platform specific, never shipped) is written
  by e6i-cc-nmat and read from scripts/out/e6-iritani by e6i-cc-disc, -coef-1, -coef-2 and -cert, which print "FAIL  prerequisite missing: ..."
  and exit 3 before computing when it is not there; so e6i-cc-nmat must run before them (see HOW TO RUN).

HOW TO RUN
  One run, locally (one kernel, the project's lock and hard time limit), from scripts/:
      bash run-wl-tc.sh 900 e6-iritani/e6i/e6lg-op2.wls
      bash run-wl-tc.sh 900 e6-iritani/eki/eklg-clustersp.wls 6
  or by tag, once the entries of tools/runs-e6i.txt are in scripts/runs.txt:   ONLY=e6i-op2,e6i-fix bash run-all.sh
  All of them: on the cluster, with the bundle e6-iritani-packrun (scripts/e6-iritani-packrun.tar.gz, version 4: the 126 runs, one SLURM array
  task for each of the 119 independent ones and one job, chain.sbatch, that runs the seven e6i-cc-* entries of the chain below in order;
  about 4 kernel-hours in all on the laptop's timings; its README.txt has the steps).  Arguments that are negative numbers are written in
  parentheses, e.g. (-1/50-I), so that no argument starts with "-"; the scripts read them with ToExpression, so the values are those of the
  original runs.
  The coefficient certificate (route2/vtrack/final/trule/tracker-v3/coefcert) is a SEQUENTIAL chain of seven entries, run in this order:
      ONLY=e6i-cc-nmat,e6i-cc-disc,e6i-cc-coef-1,e6i-cc-coef-2,e6i-cc-cert,e6i-cc-start-check,e6i-cc-points-check bash run-all.sh
  (run-all.sh takes the entries in the order of runs.txt; about 8 minutes on the laptop on 2 Oct 2026, the original runs took about 20; on
  the cluster, the bundle e6-iritani-packrun runs them in this order in one job, from version 4).
  e6i-cc-nmat writes data/nmat.mx; e6i-cc-disc writes data/e6-disc-exact.m; e6i-cc-coef-1 and -coef-2 (arguments 1 1 and 2 5, as in the two
  original runs: the prime 67091329, then 67087873, 67084417, 67082689, 67053313) write the residues data/res-<p>.m; e6i-cc-cert writes
  data/e6-coef-exact.m and tests every ball of the tracker's e6-coef.m against the exact values; e6i-cc-start-check checks the start theory
  exactly; e6i-cc-points-check compares 10 builder points (informative).  The writes go to scripts/out/e6-iritani/route2/vtrack/final/trule/
  tracker-v3/coefcert/data.  Inputs: nmat.mx from that folder (see HOW THE SCRIPTS FIND THEIR FILES); every other input is the shipped file:
  e6-disc-exact.m, res-<p>.m and e6-coef-exact.m from data/route2/vtrack/final/trule/tracker-v3/coefcert/data (so the steps after e6i-cc-disc
  work on the certified files), e6-coef.m and e6-coef-pert.m from data/route2/vtrack/final/trule/tracker-v3/data, the 10 points from
  data/route2/vtrack/rigour/coef/data/dft-1_4-248, the group data from scripts/data/e6 (the same expression as the original run folder's
  copy).  The files written equal the shipped ones byte for byte (checked on 2 Oct 2026): e6-disc-exact.m (sha256 7518f3014f40619c3614a5d6ae9
  ae9000489cd7abb1b383ae39d2ff4d9d8e210), the five res-<p>.m, and e6-coef-exact.m (sha256 2c62a7e9be2b654492db00746c47838b07c6af1eefa8f4d3c93f
  00e6cc3adcae).  exact-coef.wls skips a prime whose res-<p>.m is already in the output folder: delete those files to recompute them (in the
  cluster bundle, FORCE=1 moves that folder aside).  Likewise an nmat.mx left there by an earlier run is read as it is (the runs only check
  that it exists): for a fresh run of the chain, first remove scripts/out/e6-iritani/route2/vtrack/final/trule/tracker-v3/coefcert.
  e6i-cc-cert checks the SHIPPED residues, and exact-coef.wls reads the shipped
  e6-disc-exact.m: no run reads the files that e6i-cc-disc and e6i-cc-coef-1/-2 write, which are compared with the shipped ones instead (byte
  for byte on 2 Oct 2026; in the cluster bundle, the files of its same-files.txt in results/COMPARE.txt and results/DONE.txt).

WHAT THE RUNS SHOULD PRINT (the original runs; logs-original/)
  Every run ends with ALL CHECKS PASSED (or, for the scripts that print their own summary line, "N passed, 0 failed"), except these, which the
  write-up reports as they are:
    e6i-target-b        13 PASS, 1 FAIL: the check "per-thimble fit = R^{-1} per-ray fit to 1e-35" gave 5.1e-33 at 60 digits; target-b3
                        shows it is roundoff (1.1e-63 at 90 digits, 3.1e-98 at 120; condition number 5.0e32)
    e6i-v-hcmp          26 PASS, 3 FAIL: three controls (labelling A for T[1''] and T[1'], the canonical row for the flipped T[1] at h3) miss
                        by 2.46e-2, 2.46e-2, 3.35e-3, below the pre-set 5e-2 threshold; the observed deviations are 8.4e-7, 8.8e-7, 1.4e-7
                        (the threshold was not lowered)
    e6i-loc-c-t8, -t10  83 PASS, 1 FAIL each: control (e) at p5 not resolved at t = 8, 10 (the p5 integrand bound is about 22 times the true
                        error); detected at t = 15, 20; the theta-level control (a) at p5 is detected at every t
    e6i-g5-b            11 PASS, 1 FAIL: the pre-registered three-term form fails for the p6 column (delta_p6 ~ e^{-4t}; diagnosed by g5-c)
    e6i-vf5-d, -e, -f   2/1, 0/1, 3/1: the degree-10 coefficients of the exact J^Z recursion have zero tracked precision (vf5-b's "0"
                        inconsistency for degrees 7-10 was vacuous); resolved by vf5-f (exact consistency through degree 6, precision-50
                        coefficients accurate to 6e-58) and, post hoc, vf5-g (exact through degree 8, through 10 for p5)
  and the scripts without checks: e6i-v-flip (the flipped-bend rows), e6i-comb-f, e6i-comb-g (tables), e6i-cc-coef-1 and -coef-2 (they print
  "zero-check violations 0" for every prime, and write the residues, which no run reads: e6i-cc-cert checks the shipped residues; see HOW TO
  RUN) and e6i-cc-points-check (informative, non-rigorous: "outside the balls: 0").  The other runs of the coefficient certificate end with
  "checks passed N, failed 0": e6i-cc-nmat 16, e6i-cc-disc 8, e6i-cc-cert 23
  (5 controls), e6i-cc-start-check 6 (2 controls).  e6i-assmL (route2/lr5/assumption-L/
  lr5-assmL-exact-v2.wls) ends with ALL CHECKS PASSED (19 checks, 3 of 3 controls); its run 1 (version 1, kept as a record in run1/ with
  its log in logs-original/writeup/final/mf1/) failed 2 checks only because IntegerSqrt does not evaluate in Mathematica 13.0, so two
  comparisons were not decided; version 2 replaces it by an exact integer Newton square root, each value checked by x^2 <= n < (x+1)^2,
  and changes no threshold.  These runs can take longer on another
  machine; the in-kernel limits of the run list are about four times the original run times (at least 900 s).

WHAT IS NOT RUN BY THE PACKAGE
  The validated tracker, its certificate and its survey (data/route2/vtrack/...: the certificate is the record of the run of
  scripts/e6-vtrack-final.tar.gz, the survey, which is diagnostic, that of scripts/e6-vtrack-survey-fixed.tar.gz),
  the aborted first version of the coefficient certificate's exact-coef.wls (log route2/vtrack/rigour/coef/logs/exact-coef-v1-ABORTED-vacuous.log,
  219 MB, not shipped: not part of the certificate, which the e6i-cc-* entries run) and the production thimble run (532 thimble integrals,
  7 labels x 76 samples of t, run on the cluster with scripts/e6-thimble-prod-v2.tar.gz, cross-checks with -v3.tar.gz; its assembled periods are
  data/route2/prod/e6-thimble-prod-v2/data/e6-ray-periods.m, the input of fit.wls; the copy-backs of the main run and of the cross-check run are
  data/route2/prod/main-results and data/route2/prod/v3-results).
