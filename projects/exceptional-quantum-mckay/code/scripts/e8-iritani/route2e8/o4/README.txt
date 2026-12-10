work/route2e8/o4 -- E8 Iritani form, Part A: the check O4 of e8-thim-trk (11 Oct 2026, desktop)

WHY
  e8-thim-trk integrates ten classes; the seven others of the 17 nonzero entries of op's R(q) are taken from their label's lowest level by
  the level relation T(L, k + 2D; t) = q^(2D) T(L, k; t) (e8-thim-trk README, THE LEVEL RELATION).  That relation rests on (H1): the class
  file of (L, k + 2D) is the class file of (L, k) translated by 2 pi i D in the ell plane, with the same data on the curve.  The trk REPORT
  (section 6, O4) noted that no collection compares the full samples of the SHIPPED class files.  The user asked for this check on 11 Oct
  2026: "yes, carry out the optional check of the translated class after copyback".

THE SCRIPT  o4-h1check.wls dir=DIR [coll=FILE]   (development options: pairs=, tsamples=, test=1)
  Pairs (L, k -> k + 2D): 3' 8 -> 10 (D 1), 3 10 -> 18 (4), 4' 10 -> 18 (4), 5 8 -> 18 (5), 3' 8 -> 26 (9), 4 35 -> 51 (8), 2' 17 -> 51 (17),
  and 1 0 -> 26 (13, the pair e8-thim-trk's C3 compares).  For each pair, at each of the 19 times of tsamples.txt:
    H1a  ell_b, ef, every polyline vertex, every taut-string vertex, every obstacle (j:n against j:(n + D)) translated by 2 pi i D, to 1e-15;
    H1b  x_b, Lb, Rmax equal to 1e-30 relative; q_b, E, delta to 1e-14 relative; root, m, evolution row, precision, a, <root, v> exactly;
    H1c  bends of every sample, final bends, the whole bend history (every track sample), events, nb + D, band + D, last event.
  Deviations are measured exactly on the stored numbers (SetPrecision to Infinity, then 60 digits).  File checks: not TEST, run passed,
  run 1's track, same library versions in a pair, the 19 times.  coll= the collection's data/e8thim-classes-collected.m: the SHA-256 of every
  file read equals the collection's inventory and its state is done.  Controls: 18 alterations of a real pair in memory, each failing on
  its targeted sub-check; the wrong D for every pair; the cross-label pair 3' 8 / 3 10; an altered inventory SHA-256.

TESTS (before the Stanage run; one kernel each, through work/e6i/run-wl-par.sh)
  logs/mk-5-L18.log   the real class 5 L18 made on the desktop from a fresh unpack of scripts/e8-thim-classes.tar.gz (58112ee6...):
                      e8thim-mkclass.wls label=5 level=18 tsamples=tsamples.txt, ALL CHECKS PASSED, 36 PASS, 904 s.  The file is
                      test-inputs/e8thim-class-5-L18.m (a856670e...).
  logs/t2-full.log    the full test: the shipped reference 5 L8 (13881d2e...) against that 5 L18, 19 times, coll=test-inputs/coll-test.m:
                      ALL CHECKS PASSED, 26 PASS, controls 20/20, 8.2 s.  4940 obstacle positions, 1015 polyline vertices, 332 sample bends,
                      11 bend-history entries compared; largest shift deviation 3.7e-19 (tolerance 1e-15); x_b, Lb, Rmax, q, E, delta
                      bit-identical at all 19 times.
  logs/t1-test.log    the review's TEST files 5 L8 / 5 L18 (t = 1/10000, 1/1000; test=1): 24 PASS, 1 FAIL, controls 18/18.  The FAIL is the
                      non-emptiness check (no sample has bends at t <= 1/1000), as it should be.

THE RUN (after the e8-thim-classes copy-back into cluster/e8-thim-classes)
  P="G:/My Drive/Projects/TypeECRC"; C="$P/cluster/e8-thim-classes"
  bash "$P/work/e6i/run-wl-par.sh" 300 "$P/work/route2e8/o4/o4-h1check.wls" "dir=$C/work/route2e8/thim/data/classes" \
       "coll=$C/data/e8thim-classes-collected.m" > <log> 2>&1
  Expected: 15 class files, 8 pairs x 22 sub-checks, controls 18 + 8 + 1 + 1 = 28; seconds.

RESULT (11 Oct 2026 16:22, desktop): ALL CHECKS PASSED on the Stanage class files  (logs/o4-stanage.log)
  Input: the copy-back cluster/e8-thim-classes-back.tar.gz (sha256 cc74ed7cc4167e908f943069d2aaba06c911a05cfc74cf419b00c9f251c216c4,
  6110713 bytes; Stanage job 11790634, tasks 0-16 each ALL CHECKS PASSED 36 PASS controls 14/14; collection job 11790635 ALL CHECKS PASSED,
  14 PASS, controls 7/7, C5 = class 5 L8 equal to the desktop reference).  At the user's request (Drive was slow to read an unpacked tree) the
  tarball was NOT unpacked into the project: it was unpacked with the README's command into the local folder
  <user home>/tc-local/cluster/e8-thim-classes, and the check was run there:
    bash "$P/work/e6i/run-wl-par.sh" 300 "$P/work/route2e8/o4/o4-h1check.wls" \
         "dir=<user home>/tc-local/cluster/e8-thim-classes/work/route2e8/thim/data/classes" \
         "coll=<user home>/tc-local/cluster/e8-thim-classes/data/e8thim-classes-collected.m"
  SUMMARY  o4-h1check: 180 PASS, 0 FAIL, controls 28/28 detected; 16.3 s  (3 file checks + 8 pairs x 22 + non-emptiness = 180).
  15 class files read (all from Mathematica 13.2.1 on Stanage, e8thimble v4, e8thim-class v2, run 1's track), each SHA-256 equal to the
  collection's inventory.  152 sample pairs, 39520 obstacle positions, 2348 sample bends, 70 bend-history entries compared.
  Largest deviation |ell' - ell - 2 pi i D| over all pairs: obstacles 2.14e-19, polyline vertices 4.05e-19, taut-string vertices 1.88e-19,
  ell_b and ef 0 (tolerance 1e-15).  x_b, Lb, Rmax, q_b, E, delta bit-identical (SameQ) at all 19 times in all 8 pairs.
  Controls: 18 alterations of the pair with the most bends at t = 20 (4' L10 -> L18: 29 bends, 88 polyline vertices),
  the wrong D for each of the 8 pairs (each fails on ell_b), the cross-label pair
  3' L8 / 3 L10 (fails on label), an altered inventory SHA-256: 28 of 28 detected.
