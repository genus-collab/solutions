work/route2e8/lr8d4 -- E8 LARGE RADIUS (STAGE 3), WORKFLOW 4 = D1-D3: THE QDE LEMMA, THE EXACT RELATION, THE LOCAL BOUNDS AT THE CORNERS
(16-17 Oct 2026, desktop)

Copied on 17 Oct 2026 from the session scratchpad folder lr8d4/ (session 982b2be2-b8c5-49bd-9ef9-8b07914ada2b) after the workflow e8-lr8d4-wf4
(run wf_f574b86e-2af).  First launch 16 Oct (task wddlgb3b2): d3-node, d3-cub and d3-quint finished; d3-a3, d3-a4 and d12 were cut off by the
weekly usage limit (about 05:44), and the later agents failed at once.  Resumed 17 Oct at about 14:58 (task wr7mpvbai, resumeFromRunId): the
three finished agents replayed from cache; the script was changed only by a RESUME NOTE appended to the prompts of d3-a3, d3-a4 and d12 (verify
the earlier files against their sha256 and logs, rerun what cannot be confirmed, complete REPORT.txt, never weaken a check): workflows/
resume-edit.py; the script before the edit is workflows/e8-lr8d4-wf4-wf_f574b86e-2af.before-resume.js.  The resumed run: 11 agents (3 from
cache), 0 errors, 7.5 h; no fix round (0 CRITICAL, 0 MAJOR in review); everything ran locally (no Stanage task, so no bundle e8-lr-d3:
d3-bundle/NO-BUNDLE.txt).  Byte-identical copy of the scratchpad tree LESS the files listed in OMITTED.txt: (A) 1020 exact byte duplicates
inside the reviewers' folders (v-ver/copies and v-rev4/copies, the byte copies from which they reran, and replicas of agents' scripts), each
with its sha256, size and the archived file it equals; (B) the main session's status-log backups and log-entry drafts.  Checked by
SHA256SUMS.txt and by comparison with the source.
  BRIEF-LR8D4.txt  the common brief (7ed21a03)      workflow4-result.json.txt  the structured results      workflows/  scripts + journal
Each agent folder holds REPORT.txt, its scripts, data/ and logs/.  Bounds quoted below are as the agents state them; downstream work reads
them from the data files or from d3-asm/data/d8asm-a.m, never from REPORT text (v-rev4 MINOR-1).

RESULTS (all for every t >= t_D = 8; offsets o = L - L_p; "usable" = the pointwise range shrunk by 1/16 at each finite end, where the Cauchy
bounds of radius 1/2 in log lambda hold; Tier S keeps the E6/E7 bound Theta <= 1/3, Tier X is wider with larger t-independent bounds)
 d12      D1 (the E8 lem:E6Iqde) and D2 (the E8 prop:E6Iexact (a)-(e)): HAND on cited and certified inputs, with EXACT checks.  New: WDVV for
          the E8 structure constants PROVED EXACTLY by reduction to the 1120 A2 planes (coefficient match on all 1792 index tuples, the Theta
          addition formula on each plane, the constant vanishing for c0 = -120 C; 7 controls incl. |G| = 60, |G| = 48 and the wrong sign).  The
          order-4 sheet equation over F_p (p = 2^31 - 1) at two random torus points is a CHECK only (rule 3).  D2 (d): A^-1 = R(q) N, so
          A^-1 = A^-1_pred iff N = M (R M = A^-1_pred, det R = -4 q^210; "R is the ray matrix" rests on lem:E8Inorm and PL(b)).  D2 (e): the
          exceptional set (Z/3 u Z/4)_{<0} has maximum -1/4, so the strip -1/4 < Re h < 0 lies in Omega.  H-C3 (D-11) enters D1 only in its
          thimble part (D_cert = D on (0, 5)).  d12-a 426149fe (84 checks, 23/23), d12-b 930bbb86 (45, 9/9), d12-c 7e019ab9 (35, 10/10);
          data/d12.m 0c72a3bd (for WF5), data/d12-a.m 5647335d.
 d3-node  the node C-+ (199) and the base (lem:E6Ilocal (a), (b)(i)-(iii), the node row of (c), lem:E6Itails (c)): base-map Lipschitz
          <= 7.523e-5, upper root nu(2) <= 1.000682, Kw = 1.33537, DeltaBar <= 4.32307 e^{-3t/2}, the first correction certified; exactly two
          wall points, certified to be C1's fixed points.  Node chart o in (-oo, 31/48] (usable 7/12; wide variant 13/16, usable 3/4); upper
          root [3/32, oo).  d8n-a 53 checks, 10/10; d8n-b 58, 17/17; data/local-C.m e16101a3, local-base.m 6d54d185 (c1 = 1/16 variants
          f97c11cb, bffce45f).
 d3-cub   E2&E1 (200, A1), p1 (204, A2), p8 (202, A1).  Usable Tier S: E2&E1 [-3/4, 27/16], p1 [-249/64, oo), p8 [-11/4, oo); Tier X: E2&E1
          [-53/64, 115/64], p8 [-181/64, oo).  The colliding pairs are certified along the ranges (closes the C1 carry-over).  d3-a 57 checks,
          8/8; d3-b 101, 34/34; data/local-E2E1.m 2b81f274, local-p1.m 0c437762, local-p8.m cb5ea6e5.
 d3-quint E4&E5 (201, A1), E5&E6 (203, A2).  Usable Tier S: E4&E5 [-107/64, 43/64], E5&E6 [-59/32, 17/32]; Tier X: [-59/32, 27/32],
          [-119/64, 45/64]; threshold forms (E5&E6 up to X = delta |lambda_E56| <= 199/1000, about 98 % of the intrinsic limit e^{-r}/3).
          data/local-E4E5.m e4ec048c, local-E5E6.m cdaa80f7.
 d3-a3    E6&E7 (206, A3): cancellation-free deflation of f1, then E7's Hessian-root Moebius chart on the deflated quartic.  Tier X [-2, 115/64]
          (usable [-31/16, 111/64]), Theta <= 1.08862295, PhiBar <= 1.39413941; Tier S [-2, 3/2] (usable [-31/16, 23/16]), Theta <= 0.32638654,
          PhiBar <= 0.30969001; the lower end -2 is forced.  On the resume the six runs of record were rerun from byte copies (identical); the
          new e67-e (26 checks, 11/11) closes two gaps in failure statements (B5 (ii), B6).  data/local-E6E7.m a8d4ab71, local-E6E7-supp.m
          eddddeb1 (finer limits, supplementary).
 d3-a4    p7 (210, A4), the plan's open majorant: the rescaled chart, theta constant along the fibre, |theta| <= 4.19851e-4; PROVED max_i |phi_i|
          <= 2.4219612 delta + 0.39683816 yh^{1/4} + 0.41979020 delta yh^{1/2} + 0.44392079 delta^3 yh^{3/4} (yh = delta^4/y) by certified root
          localisation in three pieces (3522 Rouche cells plus |u| >= 8; the colliding pair by Rouche, a discriminant zero count and the
          maximum principle; the four small roots by Rouche and the Schwarz lemma), exact rational, monotonicity by non-negative coefficients.
          Range [-4, oo): the lower end L = 206 is forced (max_i |phi_i| >= 0.108986 there, for every t).  New on the resume (its own MAJOR,
          closed): the decaying Phi bound on the last run, |phi_i - c| <= 0.73810352 delta y^{-1/5} for y >= 32 (d3a4-e).  data/local-p7.m
          1fc59089, local-p7-top.m acc8a8b3.
 v-ver, v-att  review round 1: both RIGOROUS, 0 CRITICAL, 0 MAJOR.  v-ver: the 22 certified runs rerun from byte copies (1013 PASS lines,
          265/265 controls, all 15 data files byte for byte), a static review, its own stress test (about 40000 fibre points at t = 8, 12, 16:
          every stored bound holds).  v-att: 21 tamper runs; MINOR F1 (d3qi-b, e67-b, e67-e write CERTIFIED-LOCAL whatever the outcome), F2
          (d8n-b, d3qi-b do not pin their inputs), F3 (dropped-term controls complete only in d3-cub); the files of record are unaffected (bound
          by sha256 to passing runs, regenerated byte for byte).  v-ver MINOR-1: one detached and one chained background rerun of its own (no
          harm).
 d3-asm   DONE_WITH_GAPS (the gaps are the WF5 items).  d8asm-a.wls a6774d1c with d8asm-lib.wl 386d4a4a: 80 checks + 21/21 controls;
          data/d8asm-a.m 376c8f5d = THE NORMALISED TABLE for WF5.  Conventions uniform; all 41 logs of record pass; the 15 data files bound by
          sha256 to passing runs; one fibre point (the upper node root); coverage, the windows S_0..S_6 and the handovers EXACT; the statements
          D1, D2, D3 (Table D3), D3-L (275 stored maxima within threshold), D3-T (the tails; strip -1/4 < Re h < 0).  d8asm-b (NUM): 342 common
          points, every majorant holds.
 d3-bundle  no Stanage task anywhere: NO-BUNDLE.txt.
 v-rev4   final review RIGOROUS (0 CRITICAL, 0 MAJOR, 2 MINOR, 6 NOTE).  The 24 certified runs rerun from byte copies (1125 PASS lines incl.
          287/287 controls, every check line identical, all 16 data files byte for byte); coverage, band, handovers and windows re-derived
          EXACTLY with its own code (v8r-cov, 57 checks incl. 14/14); its own stress test (about 6600 raw-fibre points; every stored majorant
          holds, ratios tending to 1 like 1 - O(delta)).  MINOR-1: 11 of the 37 t-independent bounds quoted in d3-asm's REPORT are rounded DOWN
          below the stored values (excess <= 0.0037; no coverage, window or band statement depends on them).  MINOR-2: one detached development
          run of its own (one kernel, no overlap, superseded).

COVERAGE (levels; d3-asm, confirmed exactly by v-rev4)
 Cubic arm and quadratic arm (p8): covered from 199.25 (S) / 199.171875 (X) to +oo; E2&E1 -> p1 overlap [200.109375, 201.6875].
 Quintic arm: E4&E5 -> E5&E6 overlap [201.140625, 201.84375] (X); E6&E7 -> p7 overlap [206, 207.734375] (X, usable): the 206 -> 210 handover
 is CONFIRMED.  Exactly one uncovered interval, THE BAND 203 -> 206: (203.53125, 204.0625) Tier S; (203.703125, 204.0625) Tier X usable;
 (203.765625, 204) pointwise; uniformly in t with the threshold forms (204 - log(1000/199)/8, 204) = (203.79819.., 204).  For every admissible
 split set it lies in the interior of B_p1 (p1 = the cubic corner at 204; the quintic arm is a rest arm there), so no corner-free region is
 needed (unlike E7's gap at 114): WF5 needs a certified tail bound of the true quintic arm on a band [S_a, S_b] inside B_p1.
 Windows: S_0 [199+17/96, 199+7/12] (X), S_1 (200, 201), S_2 (201, 201+27/32] (X; 201+43/64 S), S_3 (202, 203), S_4 (203, 203+45/64] (X;
 203+17/32 S), S_5 [204+1/16, 206), S_6 (206, 207+47/64] (X; 207+7/16 S).

Cited inputs: LR8 = work/route2e8/lr8 (p1, p3, the corner table a1/e8-corners.m, the PL notes); O2 = work/route2e8/o2 (R, conditional on
lem:E8Inorm and PL(b)); F = cluster/e8-track-final/e8-track-survey (anchor 0e43a0cc); LR8C1 = work/route2e8/lr8c1 (C1 with I1-I4); LR8C23 =
work/route2e8/lr8c23 (the classes canonical for t >= 3/2); H-C3 an INPUT (D-11); the published chain behind the E8 sheet lemma.
Open (WF5 = lr8d5, D4-D6): the band tail bound; def:E6Irep, lem:E6Irest, lem:E6Isplit, lem:E6Ilocated, lem:E6Iident for E8 (hence N = M and
A^-1 = A^-1_pred); the canonical sheet along the representatives and the true C pieces; where a window uses a chart with Theta > 1/2, the
steps of E6 that use |theta| <= 1/3 must be re-derived with the actual bounds, or the Tier S windows used (all non-empty; v-rev4 NOTE-2).
Packaging (optional): v-att F1, F2.

RE-RUNNING: the scripts read P by absolute path and many contain the absolute scratchpad path <scratch-root>/
G--My-Drive-Projects-TypeECRC/982b2be2-b8c5-49bd-9ef9-8b07914ada2b/scratchpad/lr8d4 (temporary): adapt to the location-block form (work/README.md).
