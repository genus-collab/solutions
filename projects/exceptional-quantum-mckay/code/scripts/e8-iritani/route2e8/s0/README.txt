work/route2e8/s0 -- E8 IRITANI FORM, PART A, STAGE 0: SURVEY, FEASIBILITY AND THE PARALLELISATION PLAN (9 Oct 2026, desktop,
session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b; workflow e8-stage0-survey, run wf_091e4d77-f06, 6 agents, 0 errors, 94 min)

Copied byte for byte from the session scratchpad folder e8s0/ (SHA256SUMS.txt covers every file except README.txt and itself).
The user's instruction for E8 (9 Oct): as much as possible analysed for parallelisation and run on the Stanage cluster.
  BRIEF-S0.txt        the common brief (the setting, the E7 model, the parallelisation table format, the five items, the rules).
  bk/                 Parts B and K: the ray ties of e8lg-rays.wls (exact ties at all nine steps; the desktop picks a different set;
                      the certified set is a greedy choice up to ties with two admissible orderings), the DRAFT pin pair
                      rays-pin-e8-DRAFT.txt (not applied), the sheet-lemma exact facts and cover sizes (e8sheet-bench), exact K1 for
                      E8 (estimates; the admissible-pattern count >= 75822, e8k1-patterns).
  trk/                the critical-value track: the E8 character layer (trk-lib.wl, from e8torus.wl and cf-eval.wl), measured costs
                      (characters, Jacobian, the degree-9 polynomial by the Weyl-denominator series, wall Newton, lifts at T = 1e-4),
                      precision losses, the track and thimble bundle designs.
  coef/               the exact discriminant coefficients by the family route: e8-size, the direct coefficient bound 2^574.8
                      (e8-bound-sketch), e8-modpoint (the route mod p checked at xi), e8coef-lib.wl + e8-taskproto (0.326 s per sample).
  op/                 the orbifold-point picture, exact over Q(zeta120): the family line v, the 60 line points over +-2, the root
                      systems 5A1 / 4A1 (orthogonal everywhere, also at the tacnodes and doubled tangencies), the exact labels,
                      R(q) for the nine rays (det -4 q^210), the uniqueness of the line; the Picard-Lefschetz hypotheses H1-H12.
  lr/                 the large-radius data: node structure (u_3 trivalent, arms A2, A4, A1), corner vectors and levels, the choice of
                      d (minimum <2 rho, d> = 1824 at (2,1,1,2,1,1,1,3) and (1,3,1,2,1,1,1,1)), the A4 model derived (v^5 - v^4 + lambda,
                      lambda* = 256/3125, Gamma(4h)Gamma(-5h)/Gamma(-h), a prediction), the exact E8 Levi form (data/e8-levi-1..8.m).
  plan/PARALLEL-PLAN.txt  the merged plan: every computational step with its split, tasks, kernel-hours, wall-clock at 20 kernels
                      and where it runs; the eleven Stanage bundles B1-B11; the local diagnostics; the critical path; the decision
                      points D1-D12; the risks R1-R12; the inconsistencies X1-X16 between the reports and their resolution.
Every agent's REPORT.txt names what it read, ran and measured.  Scripts here read the E8 inputs of the project root in place
(roots/Weights*.dat, DictFileRed.bin, SolFileE8Red.bin); nothing was copied from them.  Nothing was applied to the project.

ERRATUM (10 Oct 2026, from the day-0 k1x review, MINOR-1 of round 1): bk/REPORT.txt lines 45 and 220 and plan/PARALLEL-PLAN.txt line 163 (row
S2.22) say "eight isolated points"; correct is SEVEN isolated C*-fixed points besides the curve C (chi(Z) = 9 = chi(C) + 7, e8lg-fix.m);
the 8 counts the pattern tasks.  See work/route2e8/d0/README.txt and d0/LEMMA-A-E8.txt.  The archived files are not edited.
