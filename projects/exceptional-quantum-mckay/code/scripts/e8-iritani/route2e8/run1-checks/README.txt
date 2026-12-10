work/route2e8/run1-checks -- desktop checks of the first full Stanage run of the E8 day-0 bundles (10 Oct 2026, session 982b2be2)

The run: e8-track (THROTTLE=3), e8-coef (ids 0-47, 12 primes), e8-thim-basis (THROTTLE=8), e8-sheet (THROTTLE=3), submitted after the
pilots; copy-back in PROJECT/cluster/e8-run1 (e8-run1-back.tar.gz and its unpacked tree).  Every task log passed except three thimble
tasks of e8-thim-basis (81, 97, 100: label 4 at t = 1/1000), which failed only the per-task check "the 1-jet of the closed form accounts
for the deviation" and wrote <name>.failed.m; the collection job therefore failed C1 (completeness) and C2 (51 ray thimbles required).

diag-label4.wls DATA   (runs inside an unpacked copy of the e8-thim-basis bundle: it loads work/route2e8/thim/e8thimble.wl;
                       DATA = the copied-back e8-thim-basis/work/route2e8/thim/data)
  logs/diag-label4.log: ALL CHECKS PASSED, 7 checks, 3 of 3 controls, 6 s, Mathematica 13.0 on the desktop.
  D1: the ray thimbles of tasks 97 (m = 35) and 100 (m = 51) equal sign<beta, v> q^(m - k0) T[4](1/1000) of task 81 exactly (deviation 0:
      the integrals coincide with the basis integral up to the level factor, so this is consistency, not independent evidence).
  D2: T[4](1/1000) equals the expansion fitted from the eight label-4 thimbles at +-1/80000 .. +-1/10000 (degree 3 in t^2 for the even and
      odd parts, as the collection's C3) to 1.25e-9 relative; the 1-jet misses by 6.1e-3, the expansion cut after the 2nd order by 3.4e-4,
      after the 3rd by 3.7e-5.  For information, the same comparison for the other labels at 1/1000: 2' 3.3e-12, 3 8.1e-8, 3' 3.6e-12,
      4' 1.2e-12, 5 3.9e-11, 6 2.5e-12, 2 2.1e-5 (|slope t| = 0.63), 1 0.20 (|slope t| = 4.1, outside the range of the expansion).
  DIAGNOSIS: the per-task check is applied when |slope_L t| <= 1/50 and assumes that the second-order term is of the size (slope_L t)^2.
      Label 4 has the smallest slope (9.54) but a second-order coefficient |e2/e0| = 6159 (~78^2), measured alike at t = 1/10000 (6148)
      and 1/1000 (6041); at t = 1/1000 the second-order term (6.0e-3) is 80% of the first-order term (7.4e-3), so the check cannot pass
      whatever the integral.  At t = 1/1000 label 4 is the only label to which the check applies.  The values are right (D2).

e8coef-crt.wls FULL on the desktop (an unpacked copy of the e8-coef bundle with the 12 copied-back coordinate files)
  logs/crt-desktop.log: ALL CHECKS PASSED, 29 checks, 4 of 4 controls, 19 s; largest |coordinate| 2^53.83 against the bound 2^314.72.
cmp-coef.wls A B
  logs/cmp-coef.log: the desktop e8-coef.m and the Stanage e8-coef.m have identical "coords", "primes", "K", "N", "dd"; 8 checks, 1 control.
