work/route2e7/lr7 -- E7 LARGE RADIUS, WORKFLOW 1 (6 Oct 2026, desktop)

Copied on 6 Oct 2026 from the session scratchpad folder e7lr/ (session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b) after the workflow
e7-large-radius-wf1 (run wf_d632e8d9-f56, task we4v5oix6) completed: 7 agents, 0 errors, 3.6 h.  Byte-identical copy (210 files, sha256
lists compared).  BRIEF.txt = the common brief of the agents; workflow1-result.json.txt = the structured results of the seven agents.
Each agent folder holds REPORT.txt (statements, proofs, checks, open items), its scripts, data/ and logs/.

FOLDERS AND RESULTS
 p1  Twisted-period property of the eight Part B rays in all seven directions, and continuation to the wall-free tube around X(t):
     Lemma P1, derived (absent from the project: thm:E7tpp covers pole contours along the cone only).  Final logs: p1-exact-a-2,
     p1-exact-b-5, p1-exact-c-2 (88 checks, 26 controls), p1-num-all, p1-num2-2 (numerical confirmation only).
 p2  Part K1 exact over Q(zeta_8) = Q(i, sqrt2): M_K = candidate = F_p result (64/64), det M_K = -q^43; completeness by Lemma A and by an
     exhaustive exact search (1013 patterns, 15161 charts); K2 identity re-verified 64/64 with the exact M_K.  Final logs: e7k1x-build,
     e7k1x-charts-pred, e7k1x-charts-all, e7k1x-analyse, e7k2x-identity.
 p3  J^Z for E7: definition, leading terms J_e (e7-JZ-leading.m), instanton corrections (Lemma P3.2: convergent along the path for every
     t > 0; first orders (1,1,2,3,4,5,1,1) for E2&E1, p1, E4&E5, E5&E6, p6, p7, 1_C, omega_C).  Final logs: e7-jz-a-4, e7-jz-b-6-n7,
     e7-jz-c-5, e7-jz-d-2-n450.
 a1  Levi form, arm polynomials (cubic, quartic, quadratic), exact charts incl. the A3 chart at p6 (binary-quartic invariants), corner
     table e7-corners.m (levels 102 (C+, C-), 103, 104, 105, 107, 110, 122).  Final logs: e7lr-levi, e7lr-fibre, e7lr-charts,
     e7lr-corners-a, e7lr-corners-b (125 checks, 25 controls).
 a2  Corner integrals exact in h (e7-corner-integrals.m): A1, A2 as E6; A3 at p6: model v^4 - v^3 = lambda, lambda* = -27/256,
     G3 = Gamma(3h) Gamma(-4h)/Gamma(-h), every A3 integral an integer Laurent polynomial in q times G3; node plateau.  Final logs: a2-sym,
     a2-quad-a3-set1..3, a2-quad-a12-set1..2, a2-gapn, a2-plateau, a2-out.  a2-quad-a12-set1-memabort.log: a one-off memory abort; the
     rerun passed; cause not diagnosed.
 b   Bookkeeping: canonical chart, 365 events (8 starts, 261 crossings, 70 vertices), M(h).  GO: R(q) M(h) = A^-1_pred(h) exactly in
     64/64 entries (two independent implementations A and B, event by event equal).  Final logs: b-geom, b-chart, b-book-a, b-book-b,
     b-table, b-skel.
 v   Adversarial verification: A3 integrals by an independent method; thimbles of all 8 labels at t = 8, 10, 12 and four values of h
     against M J^Z with exact J^Z: agreement <= 1.3e-24; an independent bookkeeping engine gives the same rows and the identity 64/64;
     33 altered matrices all detected.  Final logs: v-levi, v-a3, v-book, v-thim-run-t{8,10,12}-{A,B}, v-thim-val-refine-t10-j1,
     v-flipcheck (all passed) and v-compare (72 passed, 3 FAILED: the leading-term decay criteria C1 and one attack control, all at
     h = -1/50 - i where |q| = e^pi; the exact-J^Z check C2 passed there, max 1.3e-24).

Failed development runs (*-run1 and the like) are kept as they were; each REPORT.txt explains them.  Audit of 6 Oct (main session): every
check that failed in a development run is either the same check passing in the final run, or a changed criterion explained in the REPORT
(wrong expectations corrected, ill-posed criteria replaced, controls that could not fail replaced); no check was weakened in substance.

RE-RUNNING
19 of the 58 scripts contain the absolute scratchpad path
  <scratch>/scratchpad/e7lr
(temporary, not backed up): replace it by the location-block form (work/README.md) before re-running from here.  The other scripts locate
themselves from First[$ScriptCommandLine].  Packaging into scripts/ is done at the end with an adapted packer (CLAUDE.md rule 11).
