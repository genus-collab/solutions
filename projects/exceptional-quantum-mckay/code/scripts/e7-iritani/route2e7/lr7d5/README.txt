work/route2e7/lr7d5 -- E7 LARGE RADIUS, STAGE D PART 2 (WORKFLOW 5, 7-8 Oct 2026, desktop): THE BAND, SPLITTING, LOCATED BOUND, IDENTIFICATION

Copied on 8 Oct 2026 from the session scratchpad folder e7lr5/ (session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b) after the workflow e7-stage-d4-d6
(run wf_83f940a2-2b6, task whcaou1u9) completed: 7 agents, 0 errors, 6.3 h.  Byte-identical copy (240 files, sha256 lists compared).
BRIEF.txt = the common brief; workflow5-result.json.txt = the structured results of the seven agents.

RESULT: THE E7 IDENTIFICATION (the analogue of eq:E6Iident), w5-ident/REPORT.txt sections 4 (theorem) and 5 (all inputs, dependency chain):
  A^{-1}(h) = R(q) M(h) = A^{-1}_pred(h) on Omega = {Re h < 0} minus P_J, P_J = (Z/2 u Z/3) minus 0, and the right-hand side is the meromorphic
  continuation of A^{-1} to C; T_b = sum_c M_bc J^Z_c and Pi_k = sum_c (R M)_kc J^Z_c on the tube W.
  Strips: identification -1/70 < Re h < 0 (E6: -1/22); peeling -1/20 (E6: -1/8; level gap 20 against 8); splitting -1/3 (E6: -1/2).
FOLDERS
 w5-band   the corner-free band [113, 116] (the user's closure (A) of 7 Oct): tail bound of the TRUE quartic arm for all t >= 8 (big-root
           deflation, cube-root localisation, densities |dlog f_k/dlog lambda - 1/3| <= 0.954 rho, |dlog f1/dlog lambda| <= 3.30 e^{-(122-L)t},
           forms |eps| <= 1.91 rho, rho = e^{-(L-110)t/3} + e^{-(122-L)t/3}); labels matched at both ends (makes the bookkeeping identification
           (I3) rigorous); the method also certifies [112.0625, 117.3125].  Logs: band-a (50, 12/12), band-b (35, 15/15), band-c (sanity).
 w5-rep    the E7 canonical representatives with the band (any split set in the windows W*), the homotopy step, obstacle distances, MAJOR-1
           (the lifts stay on the canonical sheet).  Logs: rep-a, rep-b, rep-c, rep-table.
 w5-rest   the tails of the models A1, A2, A3, C; the rest with the exact E7 tail rates; MAJOR-2 (the true C pieces).  Logs: w5r-a .. w5r-e.
 w5-split  the exact splitting Rem_b = sum_P E_P - sum_sigma eps_sigma tau_sigma + r^J_b (slopes checked at every crossing incl. the band ends;
           event values incl. A3).  Logs: split-a (100 incl. controls), split-b.
 w5-loc    the rate function rho_S, c_S(a), a*(S) = 1/70 OPTIMAL over W*, attained only at the split 209/2 between E4&E5 and p1 (the E4&E5 A1 top
           tail and the p1 A2 bottom tail, each at rate 1/4); S_opt = (205/2, 311/3, 209/2, 213/2, 217/2) (a* = 1/70 on an explicit box B*);
           c_S(a) = 1/4 + 5a/2 on [0, 1/10]; the E7 lem:E6Ilocated with c_S(a) > 20a iff a < 1/70.  Logs: loc-a, loc-b, loc-c.
 w5-ident  peeling (column levels 102 x2, 103, 104, 105, 107, 110, 122), identification, continuation; NEW Lemma ID12: the label identifications
           (I1) (cubic arm) and (I2) (quartic arm) certified for all t >= 8 (the last open input of the chain).  Logs: ident-a, ident-b, ident-c.
 v-rev5    adversarial review: no CRITICAL or MAJOR; eight MINOR (m1-m8).  All 20 final scripts re-run from byte copies with identical results;
           independent recomputation of rho_S and a* (vr5-rate, 13 checks, 2/2 controls; control: without the band a* = 0).
MINOR FINDINGS (none changes a rate, a*, the strip or the conclusion): m1 state Lemma LOC (a) on -1/3 < Re h < 0 (only the comparison c > 20a
needs a < 1/70); m2 lengths of C-turn pieces (t-independent factors only); m3 the constant in |(1+x)^h - 1| for large |h|; m4 two magnitudes in
Lemma DENS (D-E45) quoted, not certified (they follow from certified majorants); m5 check counting in w5-rep; m6 wording in w5-rest 3.1; m7 status
texts still calling (I1), (I2) open; m8 hard-coded scratchpad paths (packaging).
E6 TEXT FINDINGS (no E6 conclusion changes): lem:E6Ilocated, last run: the by-parts step needs the top decay of the model density (w5-loc F4);
the C-piece L-term boundary at S0 has rate 1/2, covered by rho_S(S0) = 1/2 (F5); def:E6Ichart: the label consistency sentence needs the chart
normalisations and small theta (w5-ident F2); others in w5-rest (F2, F3).
SCOPE: this is the E7 eq:E6Iident.  The E7 main theorem (the analogue of thm:E6Imain: U_K = M_K and symplecticity, via lem:E6Iconn, prop:E6IB,
prop:E6Ipred with the framings) is the next step; the K2 Gamma-reflection reductions are still to be written (WRITEUP-NOTES item 3).
Failed development runs are kept as they were (ill-posed controls replaced, a vacuous sanity check caught and fixed, a timing probe, script
bugs); each REPORT explains them.  Audit of 8 Oct (main session): no check weakened.
RE-RUNNING: loc-a, loc-b, split-lib and ident-lib hard-code the scratchpad path, ident-a audits by absolute paths, split.m stores absolute input
paths: convert to the location block (work/README.md) before re-running from here.  Packaging into scripts/ at the end (CLAUDE.md rule 11).
