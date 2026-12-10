work/route2e7/lr7d4 -- E7 LARGE RADIUS, STAGE D PART 1 (WORKFLOW 4, 7 Oct 2026, desktop): D1, D2 AND THE LOCAL BOUNDS D3

Copied on 7 Oct 2026 from the session scratchpad folder e7lr4/ (session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b) after the workflow e7-stage-d1-d3
(run wf_12a7412a-79b, task wuga7zigj) completed: 7 agents, 0 errors, 4.5 h.  Byte-identical copy (372 files, sha256 lists compared).
BRIEF.txt = the common brief; workflow4-result.json.txt = the structured results of the seven agents; d3-quart-duplicate-subagent.output.txt =
the hand-back of the duplicate d3-quart instance (see INCIDENT).

RESULTS (t_D = 8)
 d12   D1 (the E7 lem:E6Iqde: the quantum differential equation for Lambda-plane integrals; every thimble satisfies it near every X(t), t > 0)
       and D2 (the E7 prop:E6Iexact (a)-(e): dim V_W = 8 on the tube W; the eight J^Z a basis, independent along the path, for h in
       Omega = {Re h < 0} minus P_J, P_J = (Z/2 u Z/3) minus 0; Pi and T in V(h); unique A^{-1}, N with A^{-1} = R(q) N, so A^{-1} = A^{-1}_pred iff
       N = M; meromorphy; every strip -a* < Re h < 0 with a* <= 1/3 lies in Omega).  NEW: the associativity (WDVV) of the E7 structure constants
       is machine-PROVED exactly (reduction to the 336 A2 planes; only c0 = -48 C works), not only cited.  Logs: d12-a-5 (69 checks, 19/19),
       d12-b-1-n4 (27, 5/5), d12-c-3 (12, 3/3).
 d3-*  The local bounds (the E7 lem:E6Ilocal with lem:E6IL) for all t >= 8, certified ranges (levels; d3-asm/REPORT.txt section 3):
         node chart and base: base map a contraction (Lipschitz <= 7.5e-5), node-3 upper root, Delta_C and L majorants; overlap with the corner
         charts on [102.25, 102.583];
         E2&E1 (A1, cubic) [102.25, 103.6875];  p1 (A2, cubic) [103.109375, oo);  p7 (A1, quadratic) [102.25, oo);
         E4&E5 (A1, quartic) Tier S [102.328125, 106.671875], Tier X [102.15625, 106.84375];
         E5&E6 (A2, quartic) Tier S [104.15625, 113.53125], Tier X [104.140625, 113.703125];
         p6 (A3, quartic) [114.0625, oo).
       Tier S: Theta <= 1/3 (as E6); Tier X: larger t-independent bounds (E4&E5 up to 1.297, E5&E6 up to 0.924).  All 23 final logs of the five
       agents pass (764 checks, 166/166 controls; d3asm-a A9).
 d3-asm  Conventions consistent; coverage: the cubic and quadratic arms covered from 102.25 upwards; the quartic arm covered except ONE GAP.
 v-rev4  All 23 final scripts re-run from byte copies with identical results and byte-identical data; static review sound; numerical stress
       test at 9075 fibre points (t = 8, 12; targeted runs at 16, 20): every stored bound holds.

THE GAP (CRITICAL-1 of v-rev4, F1 of d3-asm; structural, needs the user's decision)
 Between E5&E6 and p6 on the quartic arm, around level 114, no chart is certified: X := delta^4 |lambda_E5E6| = e^{(L - 114) t} in (0.3297, 1)
 for every t >= 8.  Intrinsic to the two one-parameter models: the E5&E6 chart has -(3/2) log(1 - 3 al') with |al'| = e^{(L-114)t}, the p6 chart
 has 3 log(1 + iota) with |iota| = e^{-(L-114)t}/12, and |3 al'| |iota| = 1/4 exactly at leading order (exact identity in v4-ident.wls).  With E6
 scheme no split S_5 is admissible (rates 114 - S_5 and S_5 - 114), so c_S(a) <= 12 a < 20 a and the identification against the p6 column fails.
 The TRUE quartic arm is in its tail regime there (three small roots with density 1/3 up to (1/9)(e^{-(L-110)t/3} + e^{-(122-L)t/3}); the big
 root density ~ e^{(L-122)t}).  Recommended closure (d3-asm section 6): a corner-free BAND (e.g. [113, 116]) with (A1) a certified tail bound for
 the true quartic arm there (big-root deflation + cube-root localisation of the deflated cubic, by the d3-quart majorant/box method) and (A2) the
 band as an extra region without a corner in workflow 5; then the rate near 114 is >= 1.  Extending the A3 chart alone (B) is not sufficient.

OPEN FOR WORKFLOW 5 (besides the gap): MAJOR-1 (the charts describe the upper-sheet point; that the representatives stay on the canonical sheet,
|w3| >= e^{-t/2}/4, must be proved in workflow 5), MAJOR-2 (geometry of the true C pieces in the zeta-plane: a perturbation certificate);
the E7 def:E6Irep, lem:E6Itails (A3 tails done by d3-a3), lem:E6Irest, lem:E6Isplit (splitting strip -1/3 < Re h < 0, from the A3 bottom
Puiseux order 1/3), lem:E6Ilocated, lem:E6Iident.
E6 TEXT FINDINGS (no effect on E6 conclusions): lem:E6Ilocal (b) should be stated for |lambda_C| >= 2 (the bound 1/|w3| <= 2 e^{-t/2} used by
loc-b and lr5-assmL holds at the widened lower ends only up to t ~ 11.09); the Cauchy bounds of lem:E6Ilocal (c) hold for theta_p, not for
Phi_gamma near lambda*_p (only |Phi| is used); lem:E6Iqde should state joint holomorphy in (X, h).

INCIDENT: the d3-quart role ran as TWO instances in the same folder from about 17:38 to 17:42 (my SendMessage to the workflow agent resumed a
copy from its transcript).  The first (workflow) instance stepped back: NOTE-instance1.txt, REPORT-instance1.txt (its PARTIAL result is what the
workflow received).  The second instance re-ran everything and wrote the final REPORT.txt and data/local-E4E5.m (573d9c9c...), local-E5E6.m
(5ac30cd1...) used by d3-asm and re-run byte-identically by v-rev4.  The first instance's exploration kernel (PID 10732, a comment containing
(numFibre*) closed early, unevaluated growth, the 540 s limit did not fire) was stopped at about 18:25 with the user's approval.

Failed runs are kept as they were (development runs fixed with the same check text, ill-posed controls replaced, arbitrary thresholds
replaced by the mathematically required ones, diagnostic runs below t_D = 8, memory aborts); each REPORT explains them.  Audit of 7 Oct (main
session): no check weakened.  The indented FAIL lines inside d3-quart/logs/d3q-b.log are printouts of the failing conditions of controls
(range ends moved outward); the run passes 53/0 with 20/20 controls.
RE-RUNNING: the scripts use the absolute scratchpad path of e7lr4 and/or the absolute project path; adapt them to the location block
(work/README.md) before re-running from here.  Packaging into scripts/ at the end (CLAUDE.md rule 11).
