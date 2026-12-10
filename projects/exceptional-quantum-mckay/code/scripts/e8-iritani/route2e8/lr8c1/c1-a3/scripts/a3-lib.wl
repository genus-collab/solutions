(* a3-lib.wl -- agent c1-a3 (E8 large radius, stage C1, workflow lr8c1), 15 Oct 2026.
   The A3 corner E6&E7 (label 3, NUM): the collision f2 = f3 on the quintic arm {4,5,6,7}, level 206, lambda* = -27/256,
   c = -(4/3) Q6 - (3/4) Q7, g = 2.  The E8 analogue of Steps 2-4 of the proof of lem:E6Iencl; the E8 port of the E7 role c1-a3
   (P/work/route2e7/lr7c1/c1-a3) along LR8/a4d item (3): in z = v/al2 the wall map is E7's A3 wall map plus the term -al2 z^5 (no deflation).
   EVERYTHING HERE IS EXACT (symbolic, or exact rational arithmetic).  Numerical evaluation occurs only in sanity checks marked as such.
   The generic machinery (inputs with sha256, orbits, orbit sums, Levi forms, ep-polys, majorants, graded Taylor models with tidying, certified
   pi and cos enclosures, the s0 certificate) is copied from LR8C1/c1-cub/scripts/cub-lib.wl (sha256 669e8647...), with the cubic-arm h(al)
   part removed and the E6&E7 part added at the end.

   Inputs (read only, absolute paths under P; sha256 checked by the scripts):
     P/scripts/data/e8/e8-group-data.m          Cartan matrix, marks
     P/work/route2e8/s0/lr/data/e8-levi-1..8.m  the Levi forms S_i (agent lr); S_i = s_i + R_i proved by full expansion in LR8/a1 for
                                                i = 1, 2, 4, 5, 6, 7, 8 (EXACT); S_3 PENDING (Stanage task of lr8c1, role c1-pre)
     P/work/route2e8/lr8/a1/e8-corners.m        THE CORNER TABLE (05571af1)

   Notation (LR8/a1).  Base unknowns u = (a1, a2, b4, b3, b2, b1, g) = (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS), the grade-0 parts s_i
   of S_i for i = 1, 2, 4, 5, 6, 7, 8 (baseIdx); s_3 = w3 = W3.  Ww := 1/w3.  sigma_i := S_i(Q, w = 1) = the orbit sum.  The fibre over
   Lambda: u_j = sigma_{i_j} - R_{i_j}(u, Ww) (the base system) and lambda_C := Lambda e^{-<omega_3, X>} = sigma_3 - w3 - R_3(u, Ww).
   Majorant arithmetic: s = e^{-t/2}; along the path |Q_k| = s^(2 d_k) EXACTLY, d = (2,1,1,2,1,1,1,3).  An "ep-poly" is an Association
   n -> K (n integer, K >= 0 exact rational) standing for sum_n K s^n; a bound |X| <= P is claimed for EVERY s in (0, s0].  Since all K >= 0,
   P(s)/s^m (m <= min n) is non-decreasing in s, so P(s) <= epBound[P, m, s0] s^m on (0, s0].  Graded Taylor models (GTM) {P, R}: P an exact
   polynomial in graded symbols gs = {{symbol, K, n}, ..} (|symbol| <= K s^n on (0, s0]) keeping every monomial of order <= nmax, R an
   ep-poly bounding everything discarded; cancellations in the exact part are identities of polynomials in independent symbols. *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
lr8Dir = projDir <> "/work/route2e8/lr8";
lrDir = projDir <> "/work/route2e8/s0/lr";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := Module[{y = N[Abs[x], 20]}, If[y == 0, "0", ToString[ScientificForm[y, 4, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1],
    " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------------- inputs with their sha256 (LR8/a1/REPORT.txt sections 1, 4) ---------------- *)
inputFiles = <|
   "group" -> {projDir <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   "levi1" -> {lrDir <> "/data/e8-levi-1.m", "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805"},
   "levi2" -> {lrDir <> "/data/e8-levi-2.m", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707"},
   "levi3" -> {lrDir <> "/data/e8-levi-3.m", "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a"},
   "levi4" -> {lrDir <> "/data/e8-levi-4.m", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0"},
   "levi5" -> {lrDir <> "/data/e8-levi-5.m", "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930"},
   "levi6" -> {lrDir <> "/data/e8-levi-6.m", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7"},
   "levi7" -> {lrDir <> "/data/e8-levi-7.m", "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2"},
   "levi8" -> {lrDir <> "/data/e8-levi-8.m", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"},
   "corners" -> {lr8Dir <> "/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"}|>;
inputShaOK = AllTrue[Values[inputFiles], sha[#[[1]]] === #[[2]] &];

(* ---------------- group data, orbits ---------------- *)
gd8 = Global`pkgGet[inputFiles["group"][[1]]];
Cart = "Cart" /. gd8; marks = "marks" /. gd8;
fw = Inverse[Cart];                                    (* rows: the fundamental weights in root coordinates (integers, det Cart = 1) *)
dd = {2, 1, 1, 2, 1, 1, 1, 3};
QQ = Array[Qv, 8];
(* Weyl orbits (descending BFS on Dynkin labels; root coordinates, packed); verbatim from lr-lib.wl orbitRoot (via LR8/a1 a1-lib.wl, cub-lib.wl) *)
orbitRoot[i_] := Module[{cart = Cart, rk = 8, hvec, lam0, pend, out = {}, h, L, sub, ch, hs, grpH, lamAll},
   hvec = Total /@ fw;
   lam0 = UnitVector[rk, i];
   pend = <|(lam0 . hvec) -> {lam0}|>;
   While[Length[pend] > 0,
    h = Max[Keys[pend]]; L = Union[pend[h]]; pend = KeyDrop[pend, h];
    AppendTo[out, L];
    Do[sub = Pick[L, Positive[L[[All, k]]]];
     If[Length[sub] > 0,
      ch = sub - Outer[Times, sub[[All, k]], cart[[k]]];
      hs = ch . hvec;
      grpH = GatherBy[Range[Length[ch]], hs[[#]] &];
      Do[Module[{hh = hs[[First[idx]]]}, pend[hh] = Join[Lookup[pend, hh, {}], ch[[idx]]]], {idx, grpH}]],
     {k, rk}]];
   lamAll = Join @@ out;
   Developer`ToPackedArray[lamAll . fw]];
orbitSizes = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};
orbitOf[i_] := orbitOf[i] = orbitRoot[i];

(* ---------------- the orbit sums sigma_i (exact, from the orbits) ---------------- *)
(* mExp[i] = the exponent vectors omega_i - omega (non-negative integers), ordOf[i] = their s-orders 2 (omega_i - omega) . d.  All coefficients of
   sigma_i are 1, so for any set S of weights |sum_{omega in S} Q^{omega_i - omega}| <= sum_{omega in S} s^(2 (omega_i - omega) . d) EXACTLY. *)
mExp[i_] := mExp[i] = Developer`ToPackedArray[ConstantArray[fw[[i]], orbitSizes[[i]]] - orbitOf[i]];
ordOf[i_] := ordOf[i] = mExp[i] . (2 dd);
sigLow[i_, n_] := Module[{sel = Pick[mExp[i], Thread[ordOf[i] <= n]]}, Total[(Times @@ (QQ^#)) & /@ sel]];
sigHist[i_, nLo_, nHi_ : Infinity] := Module[{o = Select[ordOf[i], nLo < # <= nHi &]}, Association[Rule @@@ Tally[o]]];

(* ---------------- the Levi forms of agent lr (read only) ---------------- *)
leviS[i_] := leviS[i] = Module[{dat = Global`pkgGet[inputFiles["levi" <> ToString[i]][[1]]]}, If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]];
leviR[i_] := leviR[i] = Expand[(leviS[i] - Coefficient[leviS[i], gradeTag, 0]) /. gradeTag -> 1];
baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};     (* s_i for i = 1, 2, 4, 5, 6, 7, 8 *)
baseIdx = {1, 2, 4, 5, 6, 7, 8};
baseNames = {"a1", "a2", "b4", "b3", "b2", "b1", "g"};
sOfI = {aS[1], aS[2], W3, bS[4], bS[3], bS[2], bS[1], gS};
RR = Table[leviR[i], {i, 8}];
RW = Table[Expand[RR[[i]] /. W3 -> 1/Ww], {i, 8}];          (* R_i as polynomials in Ww = 1/w3 *)
RWvars = Join[baseSyms, {Ww}, QQ];
RWcr = Table[CoefficientRules[RW[[i]], RWvars], {i, 8}];     (* precomputed for the majorants *)
Qbnd = Table[{Qv[k], 1, 2 dd[[k]]}, {k, 8}];                  (* |Q_k| = s^(2 d_k) *)

(* ---------------- corner table (LR8/a1/e8-corners.m) ---------------- *)
cornersE8 = Global`pkgGet[inputFiles["corners"][[1]]];
cornerRow[nm_] := cornersE8["corners"][nm];

(* ---------------- ep-polys ---------------- *)
epAdd[a_Association, b_Association] := DeleteCases[Merge[{a, b}, Total], 0];
epAdd[a_Association, b_Association, c__Association] := epAdd[epAdd[a, b], c];
epMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   DeleteCases[Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total], 0]];
epPow[a_Association, k_Integer?NonNegative] := If[k == 0, <|0 -> 1|>, Fold[epMul[#1, #2] &, a, ConstantArray[a, k - 1]]];
epScale[a_Association, c_] := DeleteCases[Map[c # &, a], 0];
epMono[K_, n_] := If[K == 0, <||>, <|n -> K|>];
epMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
epAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
epBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
epCap[a_Association, nc_, e0_] := Module[{lo = KeySelect[a, # <= nc &], hi = KeySelect[a, # > nc &]},
   If[Length[hi] == 0, lo, epAdd[lo, <|nc -> Total[KeyValueMap[#2 e0^(#1 - nc) &, hi]]|>]]];
epCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];
epToPoly[a_Association, var_] := Total[KeyValueMap[#2 var^#1 &, a]];
(* (1 + u)^k - 1 for an ep-poly u: a majorant of |x^k - 1| when |x - 1| <= u *)
epBinomDev[u_Association, k_Integer?Positive] := Fold[epAdd, <||>, Table[epScale[epPow[u, j], Binomial[k, j]], {j, 1, k}]];
(* round a positive rational UP to d significant digits (keeps an upper bound); the float Log10 only proposes the exponent *)
rndUp[x_, d_ : 10] := If[x == 0, 0, Module[{e = Floor[Log10[x]] - d + 1}, Ceiling[x/10^e] 10^e]];
(* round a positive rational DOWN to d significant digits (keeps a lower bound) *)
rndDn[x_, d_ : 10] := Module[{e = Floor[Log10[x]] - d + 1}, Floor[x/10^e] 10^e];
epRoundUp[a_Association, d_ : 10] := Map[rndUp[#, d] &, a];

(* ---------------- majorants of polynomials in bounded symbols ---------------- *)
majRules[cr_List, bnd_List] := If[cr === {}, <||>, DeleteCases[Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total], 0]];
majPoly[p_, bnd_List] := Module[{vars = bnd[[All, 1]], e = Expand[p], cr},
   If[e === 0, Return[<||>]];
   If[! PolynomialQ[e, vars], Print["majPoly: NOT a polynomial in the bounded symbols ", vars, ": ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["majPoly: non-rational coefficient: ", Short[Select[cr[[All, 2]], ! Element[#, Rationals] &], 3]]; Abort[]];
   If[! AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &], Print["majPoly: negative exponent"]; Abort[]];
   majRules[cr, bnd]];

(* ---------------- graded Taylor models ---------------- *)
(* TIDYING of remainder majorants: terms of order > gCap are moved to order gCap (K s^n <= K s0^(n - gCap) s^gCap for s <= s0) and every
   coefficient is rounded UP to gDig significant digits.  Both operations only increase R(s) for every s in (0, s0].  gCap > nmax (set per run). *)
gCap = Infinity; gS0 = 1; gDig = 15;
epTidy[a_Association] := If[gCap === Infinity, a, epRoundUp[epCap[a, gCap, gS0], gDig]];
gtmSplit[p_, gs_List, nmax_] := Module[{e = Expand[p], vars = gs[[All, 1]], cr, lo, hi},
   If[e === 0, Return[{0, <||>}]];
   If[! PolynomialQ[e, vars], Print["gtmSplit: NOT a polynomial in the graded symbols: ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["gtmSplit: non-rational coefficient"]; Abort[]];
   If[! AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &], Print["gtmSplit: negative exponent"]; Abort[]];
   lo = Select[cr, #[[1]] . gs[[All, 3]] <= nmax &]; hi = Select[cr, #[[1]] . gs[[All, 3]] > nmax &];
   {If[lo === {}, 0, FromCoefficientRules[lo, vars]], epTidy[majRules[hi, gs]]}];
gtm[p_, gs_, nmax_] := gtmSplit[p, gs, nmax];
gtmAdd[{p1_, r1_}, {p2_, r2_}] := {Expand[p1 + p2], epTidy[epAdd[r1, r2]]};
gtmAdd[a_, b_, c__] := gtmAdd[gtmAdd[a, b], c];
gtmNeg[{p_, r_}] := {-p, r};
gtmScal[{p_, r_}, c_?NumericQ] := {Expand[c p], epTidy[epScale[r, Abs[c]]]};
gtmMul[{p1_, r1_}, {p2_, r2_}, gs_, nmax_] := Module[{sp = gtmSplit[p1 p2, gs, nmax], m1 = majPoly[p1, gs], m2 = majPoly[p2, gs]},
   {sp[[1]], epTidy[epAdd[sp[[2]], epMul[r1, m2], epMul[m1, r2], epMul[r1, r2]]]}];
gtmMulL[l_List, gs_, nmax_] := Fold[gtmMul[#1, #2, gs, nmax] &, First[l], Rest[l]];
gtmPow[a_, k_Integer?Positive, gs_, nmax_] := gtmMulL[ConstantArray[a, k], gs, nmax];
gtmBound[{p_, r_}, gs_] := epAdd[majPoly[p, gs], r];
(* 1/(1 + x) for a GTM x with |x| <= xm(s) <= x0 < 1 on (0, s0]:
   1/(1+x) = sum_{k=0}^{N} (-x)^k + (-x)^(N+1)/(1+x),  |(-x)^(N+1)/(1+x)| <= xm(s)^(N+1)/(1 - x0).  x0 is rounded UP. *)
gtmInv1[xG_, gs_, nmax_, nN_Integer?Positive, s0_] := Module[{xm = epTidy[gtmBound[xG, gs]], x0, sum, pw},
   x0 = rndUp[epAt[xm, s0], gDig];
   If[! (x0 < 1), Print["gtmInv1: |x| not < 1"]; Abort[]];
   sum = {1, <||>}; pw = {1, <||>};
   Do[pw = gtmMul[pw, gtmNeg[xG], gs, nmax]; sum = gtmAdd[sum, pw], {k, nN}];
   gtmAdd[sum, {0, epTidy[epScale[epPow[xm, nN + 1], 1/(1 - x0)]]}]];
(* the GTM of sigma_i built directly from the orbit: exact part = the monomials of order <= nmax, remainder = the histogram of the orders > nmax *)
gtmSigma[i_, nmax_] := {sigLow[i, nmax], epTidy[sigHist[i, nmax]]};
homPart[p_, gs_, n_] := Module[{e = Expand[p], vars = gs[[All, 1]], cr},
   If[e === 0, Return[0]]; cr = Select[CoefficientRules[e, vars], #[[1]] . gs[[All, 3]] == n &];
   If[cr === {}, 0, FromCoefficientRules[cr, vars]]];

(* ---------------- certified modulus of a homogeneous polynomial in Q along the path (verbatim from cub-lib.wl) ---------------- *)
(* Along X(t), Q_k = w^marks_k s^(2 d_k), w = e^{2 pi i/120}.  If P is a polynomial in Q with rational coefficients, all of whose monomials have
   s-order n, then P(Q(t)) = z s^n with z = sum_m c_m w^(m.marks), and |z|^2 = sum_{m,m'} c_m c_m' cos(2 pi (k_m - k_m')/120).  Certified rational
   bounds: pi by Machin's formula with alternating arctan partial sums; cos(pi d/60), 0 < d < 60, by alternating Taylor partial sums at
   piHi d/60 (lower bound, last term -) and piLo d/60 (upper bound, last term +), cos decreasing on (0, pi), y <= pi < sqrt 12.
   U := the sum with each cos replaced by its upper (c c' > 0) or lower (c c' < 0) bound is >= |z|^2; zU with zU^2 >= U (checked exactly). *)
atanPS[y_, n_] := Sum[(-1)^k y^(2 k + 1)/(2 k + 1), {k, 0, n}];
piLo = 16 atanPS[1/5, 21] - 4 atanPS[1/239, 20];
piHi = 16 atanPS[1/5, 20] - 4 atanPS[1/239, 21];
cosPS[y_, n_] := Sum[(-1)^k y^(2 k)/(2 k)!, {k, 0, n}];
cosEncl[d0_Integer] := Module[{d = Mod[d0, 120]}, d = Min[d, 120 - d];
   Which[d == 0, {1, 1}, d == 30, {0, 0}, d == 60, {-1, -1}, True, {cosPS[piHi d/60, 21], cosPS[piLo d/60, 20]}]];
phaseAbsBound[P_] := Module[{cr, ks, cs, U = 0, zU, n, enc},
   If[! (PolynomialQ[P, QQ] && Complement[Variables[P], QQ] === {}), Print["phaseAbsBound: not a polynomial in Q"]; Abort[]];
   cr = CoefficientRules[Expand[P], QQ];
   If[Length[Union[(#[[1]] . (2 dd)) & /@ cr]] != 1, Print["phaseAbsBound: not homogeneous in s"]; Abort[]];
   ks = (#[[1]] . marks) & /@ cr; cs = cr[[All, 2]];
   If[! AllTrue[cs, Element[#, Rationals] &], Print["phaseAbsBound: non-rational coefficient"]; Abort[]];
   n = Length[cr];
   Do[enc = cosEncl[ks[[i]] - ks[[j]]]; U += cs[[i]] cs[[j]] If[cs[[i]] cs[[j]] > 0, enc[[2]], enc[[1]]], {i, n}, {j, n}];
   zU = rndUp[Max[N[Sqrt[Max[U, 0]], 40], 10^-30], 8];
   While[! (zU^2 >= U && zU > 0), zU = zU (1 + 10^-8)];
   <|"zU" -> zU, "U" -> U, "zNum" -> Abs[N[Total[cs Exp[2 Pi I ks/120]], 30]], "order" -> cr[[1, 1]] . (2 dd), "triangle" -> Total[Abs[cs]]|>];

(* ---------------- rational upper bound of e^{-t0/2} ---------------- *)
(* s0 rational with e^{-t0/2} < s0, certified by a partial sum of the exponential series: sum_{k<=60} (t0/2)^k/k! > 1/s0 (all terms > 0). *)
sZero[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6, ps},
   ps = Sum[(t0/2)^k/k!, {k, 0, 60}];
   If[! (ps > 1/e0), Print["sZero: certificate failed"]; Abort[]];
   e0];
(* e^x > the partial sum (x > 0): used to certify log y < x via y < expPS[x] *)
expPS[x_] := Sum[x^j/j!, {j, 0, 40}];

(* ================================================================================================================================== *)
(* ---------------- THE CORNER E6&E7 (LR8/a1 e8-corners.m row "E6&E7"; re-checked in a3-a A0) ---------------- *)
corE = "E6&E7";
posB4 = 3; posB3 = 4; posB2 = 5; posB1 = 6;                    (* positions in baseSyms: b4 = s_4, b3 = s_5, b2 = s_6, b1 = s_7 *)
MqExp = {0, 0, 0, 1, 2, 3, 0, 0};                              (* varpi_p - omega_3 *)
MqE = Qv[4] Qv[5]^2 Qv[6]^3;                                   (* |M_q| = s^14 *)
nMq = 14;
lamStarE = -27/256;
logLamStarCanE = I Pi - Log[256/27];
cE = -(4/3) Qv[6] - (3/4) Qv[7];
gE = 2;
levelE = 206; phaseOverPiE = -587/60;
remLeadE = -(4/3) Qv[5] Qv[6] + (2/27) Qv[6]^2 + (11/12) Qv[6] Qv[7] + (3/128) Qv[7]^2;

(* the quintic arm in v = mu/b1: P(v) = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf, al2 = Q7 b2/b1^2, al3 = Q7^2 Q6 b3/b1^3,
   al4 = Q7^3 Q6^2 Q5 b4/b1^4, bf = Q4 Q5^2 Q6^3 Q7^4 w3/b1^5 (LR8/a1 2.2); with w3 = 1/(M_q nu): bf = Q7^4/(nu b1^5).
   In z = v/al2:  -P(al2 z)/al2^4 = Pz(z) := z^4 - z^3 - al2 z^5 + A2 z^2 - A3 z + Bt,
     A2 = al3/al2^2 = Q6 b3 b1/b2^2,  A3 = al4/al2^3 = Q6^2 Q5 b4 b1^2/b2^3,  Bt = bf/al2^4 = b1^3/(nu b2^4)   (a3-a A2). *)
al2Of[b1_, b2_] := Qv[7] b2/b1^2;
A2Of[b1_, b2_, b3_] := Qv[6] b3 b1/b2^2;
A3Of[b1_, b2_, b4_] := Qv[6]^2 Qv[5] b4 b1^2/b2^3;
BtOf[b1_, b2_, nu_] := b1^3/(nu b2^4);
PvF[v_, a2_, a3_, a4_, bf_] := v^5 - v^4 + a2 v^3 - a3 v^2 + a4 v - bf;
PzF[z_, a_, xA_, xB_, xC_] := z^4 - z^3 - a z^5 + xA z^2 - xB z + xC;
fzF[z_, a_, xA_, xB_] := z^4 - z^3 - a z^5 + xA z^2 - xB z;        (* Pz = fz + Bt;  Btz(z) := -fz(z) *)
dfzF[z_, a_, xA_, xB_] := 4 z^3 - 3 z^2 - 5 a z^4 + 2 xA z - xB;   (* = Pz'(z) *)
(* THE WALL MAP: x = (base; z; nu),  F = (sigma - R(base, M_q nu);  Fz;  Fnu),
     Fz  = 3/4 + (5 al2 z^4 - 2 A2 z + A3)/(4 z^2)          (Pz'(z) = 0 solved for the factor 4z - 3 that vanishes at the corner)
     Fnu = b1^3/(b2^4 Btz(z)),  Btz(z) = -fz(z)            (Pz(z) = 0 <=> Bt = Btz(z) <=> nu = Fnu)
   identities 4 z^2 (Fz - z) = -Pz'(z) and Fnu - nu = -nu Pz(z)/fz(z): a3-a A2. *)
FzF[z_, a_, xA_, xB_] := 3/4 + (5 a z^4 - 2 xA z + xB)/(4 z^2);
(* the centre of the value step: z = 3/4 + w1 + O(s^4), w1 = (45/64) Q7 - (2/3) Q6 (the order-2 part of Fz - 3/4, checked in a3-b B3) *)
w1E = (45/64) Qv[7] - (2/3) Qv[6];
(* the Taylor coefficients phi_k of fz at 3/4 (polynomials in a, A, B) and the stationary form
     fz(3/4 + d) = phi_0 + g(d) + d fz'(3/4 + d),   g(d) = -sum_{k=2}^{5} (k - 1) phi_k d^k   (a3-a A2: exact) *)
phiE = Table[Expand[SeriesCoefficient[fzF[3/4 + xdz, aa, aA, aB], {xdz, 0, k}]], {k, 0, 5}];
gStat[d_] := -Sum[(k - 1) phiE[[k + 1]] d^k, {k, 2, 5}];
(* the value at a fixed point: lambda = Lambda/kappa_p = M_q lambda_C = T3 - 1/nu, T3 := M_q (sigma_3 - R_3), and 1/nu = b2^4 Btz/b1^3, so
     lambda = T3 + (b2^4/b1^3)(phi_0 + g(dz))     (dz = z - 3/4; fz'(z) = Pz'(z) = 0 at a fixed point)
   numE[lamS, c] := b1^5 (lambda/lamS - 1 - c), a POLYNOMIAL in (b1, b2, b3, b4, dz, T3, Q) (the powers of b1, b2 in the denominators of al2, A2,
   A3 are cleared by b1^5 b2^4/b1^3 = b1^2 b2^4); so den (rho - 1) = numE with den = (1 + c) b1^5, rho = lambda/(lamS (1 + c))  (a3-a A3). *)
numE[lamS_, cc_] := Module[{lamFix, ex},
   lamFix = T3S + (bS[2]^4/bS[1]^3) ((phiE[[1]] + gStat[dzS]) /. {aa -> al2Of[bS[1], bS[2]], aA -> A2Of[bS[1], bS[2], bS[3]], aB -> A3Of[bS[1], bS[2], bS[4]]});
   ex = Expand[Together[bS[1]^5 (lamFix/lamS - 1 - cc)]];
   If[! PolynomialQ[ex, Join[{bS[1], bS[2], bS[3], bS[4], dzS, T3S}, QQ]], Print["numE: not a polynomial"]; Abort[]];
   ex];

(* ---------------- THE REGION LEMMA D6' (exact rational inequalities; the identities used are checked in a3-a A2) ---------------- *)
(* For complex (a, A, B, C) with 0 < |a| <= a0, |A| <= A0, |B| <= B0, |C - 27/256| <= C0, the quintic P(v) = v^5 - v^4 + a v^3 - A a^2 v^2
   + B a^3 v - C a^4 (= the arm with al2 = a, al3 = A a^2, al4 = B a^3, bf = C a^4) and Pz(z) = -P(a z)/a^4 = z^4 - z^3 - a z^5 + A z^2 - B z + C:
   (S)  BIG-ROOT SEPARATION.  Rouche on |v| = 1/2 against g(v) = -v^4 + a v^3 = -v^3 (v - a) (four zeros 0, 0, 0, a inside, |a| < 1/2):
        |g| >= (1/8)(1/2 - a0) > 1/32 + A0 a0^2/4 + B0 a0^3/2 + (27/256 + C0) a0^4 >= |P - g|.  So P has exactly four zeros in |v| < 1/2 and one
        (simple) zero vB with |vB| > 1/2.
   (Z1) Rouche on |z| = R against z^4 - z^3 (four zeros 0, 0, 0, 1 inside, R > 1): R^3 (R - 1) > a0 R^5 + A0 R^2 + B0 R + 27/256 + C0.  So Pz has
        exactly four zeros in |z| < R; as a0 R < 1/2 they are the four small zeros of P divided by a (the fifth zero of Pz is vB/a, |vB/a| > 1/(2 a0)).
   (Z2) no zero in |z| <= rl: |C| >= 27/256 - C0 > rl^4 + rl^3 + a0 rl^5 + A0 rl^2 + B0 rl (each term increases with |z|).
   (M)  a multiple zero zs of Pz is one of the four (vB is simple): rl < |zs| < R, and Pz'(zs) = 0 gives zs^2 (4 zs - 3) = 5 a zs^4 - 2 A zs + B, so
        |4 zs - 3| <= 5 a0 |zs|^2 + 2 A0/|zs| + B0/|zs|^2; first with rl < |zs| < R, then iterated with |zs| in [3/4 - rho, 3/4 + rho]: |zs - 3/4| <= rho.
   (D)  |Pz''(zs) - 9/4| <= 12 rho + 12 rho^2 + 20 a0 (3/4 + rho)^3 + 2 A0 < 9/4 (Pz'' = 12 z^2 - 6 z - 20 a z^3 + 2 A, 12 z^2 - 6 z - 9/4 = 12 d + 12 d^2):
        zs is exactly double.
   (K)  given Pz(w) = Pz'(w) = 0: Pz(z) = (z - w)^2 K(z), K(z) = -a z^3 + (1 - 2 a w) z^2 + (2 w - 1 - 3 a w^2) z + (A - 2 w + 3 w^2 - 4 a w^3).
        (Ka) Rouche on |z| = m against K0(z) = z^2 + z/2 + 3/16 (zeros (-1 +- i sqrt 2)/4 of modulus sqrt 3/4 < m):
             |K - K0| <= Pert(m) := a0 m^3 + 2 a0 wh m^2 + (2 rho + 3 a0 wh^2) m + (5/2) rho + 3 rho^2 + A0 + 4 a0 wh^3  (wh = 3/4 + rho), and
             min_{|z| = m} |K0|^2 = min_{c in [-1, 1]} ((3/4) m^2 c^2 + m (m^2 + 3/16) c + m^2/4 + (m^2 - 3/16)^2)  (exact: vertex or endpoint);
             Pert(m)^2 < min |K0|^2: K has exactly two zeros in |z| < m.
        (Kb) K2 := the quadratic part = (1 - 2 a w)(z^2 + p z + q); |1 - 2aw| >= k2lo := 1 - 2 a0 wh; |p - 1/2| <= pd, |q - 3/16| <= qd,
             |p^2/4 - q + 1/8| <= Dd = pd (1 + pd)/4 + qd < 1/8: K2 has two distinct zeros y+-, |y+-| <= mq, |y+ - y-| >= dy; Rouche on
             |z - y+-| = r against K2: k2lo r (dy - r) > a0 (mq + r)^3, 2 r < dy, mq + r < R: K has exactly one zero in each of the two
             disjoint discs.  With (Z1) (K has exactly two zeros in |z| < R) and (Ka): the two zeros of K in |z| < m are DISTINCT and SIMPLE.
        (Kc) m < 3/4 - rho.
   CONSEQUENCE: P has at most one multiple zero; if it has one, it is a zs with |zs - 3/4| <= rho, exactly double, and the moduli of the zeros of P
   are |vB| > 1/2 > |a zs| = |a zs| > |a| m > |v4|, |v5|, v4 != v5: the collision of the 2nd and 3rd largest zeros (f2 = f3 for f = b1 v, the
   alpha_6 wall, the corner E6&E7), and no other coincidence among the five zeros. *)
minK0sq[m_] := Module[{qa = (3/4) m^2, qb = m (m^2 + 3/16), qc = m^2/4 + (m^2 - 3/16)^2, cs},
   cs = -qb/(2 qa);
   If[-1 <= cs <= 1, Min[qc - qb^2/(4 qa), qa + qb + qc, qa - qb + qc], Min[qa + qb + qc, qa - qb + qc]]];
regionD6p[a0_, A0_, B0_, C0_, opts___Rule] := Module[{o = Association[opts], R, rl, m, r, rho, rho1, wh, wl, gLo, gUp, P2dev, pert, mk0, k2lo, pd, qd, Dd, mq, dy, ok, it},
   R = Lookup[o, "R", 6/5]; rl = Lookup[o, "rl", 1/4]; m = Lookup[o, "m", 7/10]; r = Lookup[o, "r", 1/10];
   gLo = (1/8) (1/2 - a0); gUp = 1/32 + A0 a0^2/4 + B0 a0^3/2 + (27/256 + C0) a0^4;
   rho1 = (5 a0 R^2 + 2 A0/rl + B0/rl^2)/4;
   rho = rho1;
   Do[If[3/4 - rho > rl, rho = Min[rho, (5 a0 (3/4 + rho)^2 + 2 A0/(3/4 - rho) + B0/(3/4 - rho)^2)/4]], {it, 6}];
   wh = 3/4 + rho; wl = 3/4 - rho;
   P2dev = 12 rho + 12 rho^2 + 20 a0 wh^3 + 2 A0;
   pert = a0 m^3 + 2 a0 wh m^2 + (2 rho + 3 a0 wh^2) m + (5/2) rho + 3 rho^2 + A0 + 4 a0 wh^3;
   mk0 = minK0sq[m];
   k2lo = 1 - 2 a0 wh;
   pd = (2 rho + 3 a0 wh^2 + a0 wh)/k2lo;
   qd = ((5/2) rho + 3 rho^2 + A0 + 4 a0 wh^3 + (3/8) a0 wh)/k2lo;
   Dd = pd (1 + pd)/4 + qd;
   mq = Ceiling[1000 ((1/2 + pd)/2 + Sqrt[N[1/8 + Dd, 30]])]/1000 + 1/1000;        (* a float PROPOSES mq; certified by squaring below *)
   dy = If[Dd < 1/8, Floor[1000 2 Sqrt[N[1/8 - Dd, 30]]]/1000 - 1/1000, 0];      (* a float PROPOSES dy; certified by squaring below *)
   ok = <|
     "(S) big-root separation: Rouche on |v| = 1/2 against -v^3 (v - a): (1/8)(1/2 - a0) > 1/32 + A0 a0^2/4 + B0 a0^3/2 + (27/256 + C0) a0^4, and a0 < 1/2" ->
       (a0 < 1/2 && gLo > gUp),
     "(Z1) Rouche on |z| = R against z^4 - z^3: R^3 (R - 1) > a0 R^5 + A0 R^2 + B0 R + 27/256 + C0, R > 1, and a0 R < 1/2 (the four zeros in |z| < R are the small zeros of P)" ->
       (R > 1 && R^3 (R - 1) > a0 R^5 + A0 R^2 + B0 R + 27/256 + C0 && a0 R < 1/2),
     "(Z2) no zero in |z| <= rl: 27/256 - C0 > rl^4 + rl^3 + a0 rl^5 + A0 rl^2 + B0 rl" -> (27/256 - C0 > rl^4 + rl^3 + a0 rl^5 + A0 rl^2 + B0 rl),
     "(M) every multiple zero zs: |zs - 3/4| <= rho, rho <= rho1, 3/4 - rho > rl, 3/4 + rho < R" -> (rho <= rho1 && wl > rl && wh < R),
     "(D) exactly double: |Pz''(zs) - 9/4| <= 12 rho + 12 rho^2 + 20 a0 (3/4 + rho)^3 + 2 A0 < 9/4" -> (P2dev < 9/4),
     "(Ka) Rouche on |z| = m against K0 = z^2 + z/2 + 3/16: m^2 > 3/16 and Pert(m)^2 < min_{|z|=m} |K0|^2 (exact quadratic in cos): K has exactly two zeros in |z| < m" ->
       (m^2 > 3/16 && pert^2 < mk0),
     "(Kb) Dd = pd (1 + pd)/4 + qd < 1/8; mq >= |p|/2 + |D|^(1/2) and dy <= 2 (1/8 - Dd)^(1/2) (certified by squaring); k2lo r (dy - r) > a0 (mq + r)^3, 2 r < dy, mq + r < R: the two zeros are distinct and simple" ->
       (k2lo > 0 && Dd < 1/8 && mq >= (1/2 + pd)/2 && (mq - (1/2 + pd)/2)^2 >= 1/8 + Dd && dy > 0 && dy^2 <= 4 (1/8 - Dd) &&
        k2lo r (dy - r) > a0 (mq + r)^3 && 2 r < dy && mq + r < R),
     "(Kc) the two other small zeros are smaller in modulus than zs: m < 3/4 - rho" -> (m < wl)|>;
   <|"a0" -> a0, "A0" -> A0, "B0" -> B0, "C0" -> C0, "R" -> R, "rl" -> rl, "m" -> m, "r" -> r, "rho1" -> rho1, "rho" -> rho, "P2dev" -> P2dev,
     "pert" -> pert, "minK0" -> mk0, "k2lo" -> k2lo, "pd" -> pd, "qd" -> qd, "Dd" -> Dd, "mq" -> mq, "dy" -> dy, "gLo" -> gLo, "gUp" -> gUp,
     "ok" -> ok, "allOK" -> AllTrue[Values[ok], TrueQ]|>];
