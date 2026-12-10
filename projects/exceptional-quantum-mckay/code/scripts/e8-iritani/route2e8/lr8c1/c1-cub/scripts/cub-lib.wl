(* cub-lib.wl -- agent c1-cub (E8 large radius, stage C1, workflow lr8c1), 15 Oct 2026.
   Shared definitions for the certified enclosures of the critical values at the corners
     E2&E1 (label 4', A1 on the cubic arm {2,1}, level 200),  p1 (label 2', A2 on the cubic arm, level 204),
     p8 (label 3', A1 on the quadratic arm {8}, level 202),
   the E8 analogue of Steps 2-4 of the proof of lem:E6Iencl; the E8 port of the E7 role c1-a12 (P/work/route2e7/lr7c1/c1-a12/a12-lib.wl).
   EVERYTHING HERE IS EXACT (symbolic, or exact rational arithmetic).  Numerical evaluation occurs only in sanity checks marked as such.

   Inputs (read only, absolute paths under P; sha256 checked by the scripts):
     P/scripts/data/e8/e8-group-data.m          Cartan matrix, marks
     P/work/route2e8/s0/lr/data/e8-levi-1..8.m  the Levi forms S_i (agent lr); S_i = s_i + R_i proved by full expansion in LR8/a1 for
                                                i = 1, 2, 4, 5, 6, 7, 8 (EXACT); S_3 PENDING (Stanage task of lr8c1, role c1-pre)
     P/work/route2e8/lr8/a1/e8-corners.m        THE CORNER TABLE (05571af1)
   The Weyl orbits are generated here by the descending BFS of lr-lib.wl (orbitRoot, verbatim via LR8/a1/scripts/a1-lib.wl).

   Notation (LR8/a1).  Base unknowns u = (a1, a2, b4, b3, b2, b1, g) = (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS), the grade-0 parts s_i
   of S_i for i = 1, 2, 4, 5, 6, 7, 8 (baseIdx); s_3 = w3 = W3.  Ww := 1/w3.  sigma_i := S_i(Q, w = 1) = the orbit sum
   sum_{omega in W omega_i} Q^{omega_i - omega}.  The fibre over Lambda: u_j = sigma_{i_j} - R_{i_j}(u, Ww) (the base system) and
   lambda_C := Lambda e^{-<omega_3, X>} = sigma_3 - w3 - R_3(u, Ww).

   Majorant arithmetic (as asym-lib.wl, a12-lib.wl).  s = e^{-t/2}; along the path |Q_k| = s^(2 d_k) EXACTLY, d = (2,1,1,2,1,1,1,3).
   An "ep-poly" is an Association n -> K (n integer, K >= 0 exact rational) standing for the function sum_n K s^n.  A bound |X| <= P
   (P an ep-poly) is claimed for EVERY s in (0, s0].  Since all K >= 0, P(s)/s^m (m <= min n) is non-decreasing in s, so
     P(s) <= epBound[P, m, s0] s^m,   epBound[P, m, s0] := sum_n K_n s0^(n - m),   for all 0 < s <= s0.
   epCap moves the terms of order > nc to order nc (K s^n <= K s0^(n - nc) s^nc for s <= s0); the result still majorises on (0, s0].
   Graded Taylor models (GTM) {P, R}: P an exact polynomial in graded symbols gs = {{symbol, K, n}, ..} (|symbol| <= K s^n on (0, s0]),
   keeping every monomial of order <= nmax (order = sum of exponent x n), R an ep-poly bounding everything discarded.  The low-order part
   is EXACT: cancellations in it are identities of polynomials in independent symbols, hence hold for the actual values. *)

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
sci[x_] := If[x == 0, "0", ToString[ScientificForm[N[x, 20], 4, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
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
(* Weyl orbits (descending BFS on Dynkin labels; root coordinates, packed); verbatim from lr-lib.wl orbitRoot (via LR8/a1 a1-lib.wl) *)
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
(* mExp[i] = the exponent vectors omega_i - omega (non-negative integers: omega_i - omega is a sum of positive roots), ordOf[i] = their s-orders
   2 (omega_i - omega) . d.  All coefficients of sigma_i are 1 (distinct weights give distinct monomials), so for any set S of weights
   |sum_{omega in S} Q^{omega_i - omega}| <= sum_{omega in S} s^(2 (omega_i - omega) . d) EXACTLY: the histogram of the orders is a majorant. *)
mExp[i_] := mExp[i] = Developer`ToPackedArray[ConstantArray[fw[[i]], orbitSizes[[i]]] - orbitOf[i]];
ordOf[i_] := ordOf[i] = mExp[i] . (2 dd);
(* the low part (orders <= n) of sigma_i as an exact polynomial in Q, and the histogram of the orders in (n1, n2] as an ep-poly *)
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
   Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]];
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
(* round a positive rational UP to d significant digits (keeps an upper bound); the float Log10 only proposes the exponent *)
rndUp[x_, d_ : 10] := If[x == 0, 0, Module[{e = Floor[Log10[x]] - d + 1}, Ceiling[x/10^e] 10^e]];
epRoundUp[a_Association, d_ : 10] := Map[rndUp[#, d] &, a];

(* ---------------- majorants of polynomials in bounded symbols ---------------- *)
(* bnd = list of {symbol, K, n}: |symbol| <= K s^n.  Returns the ep-poly sum |c| prod K^e s^(e.n) *)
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
   coefficient is rounded UP to gDig significant digits.  Both operations only increase R(s) for every s in (0, s0], so R stays a valid
   majorant (a12-lib.wl; the E8 orbit sums reach s-order 4 <omega_i, d> <= 796).  gCap must exceed nmax (set per corner). *)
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
(* the GTM of sigma_i built directly from the orbit (no 483840-term expression): exact part = the monomials of order <= nmax,
   remainder = the histogram of the orders > nmax (coefficients 1, |Q^m| = s^(2 m.d)), tidied *)
gtmSigma[i_, nmax_] := {sigLow[i, nmax], epTidy[sigHist[i, nmax]]};

(* ---------------- the cubic-arm wall: b_-(a) = a^2 h(a)/4, h(a) = 1 + a/2 + (9/16) a^2 + (27/32) a^3 + .. ---------------- *)
(* exact coefficients of h: (8/27) |binom(3/2, k)| 3^k a^(k-2), k >= 2 (re-proved in cub-a.wls) *)
hCoef[k_] := (8/27) Abs[Binomial[3/2, k]] 3^k;          (* coefficient of a^(k-2) *)
(* tail after a^(m-2): |sum_{k > m} hCoef[k] a^(k-2)| <= hCoef[m+1] |a|^(m-1)/(1 - 3|a|) for |a| < 1/3 (|binom(3/2,k)| decreasing for k >= 2) *)
hTailConst[m_] := hCoef[m + 1];

(* ---------------- certified modulus of a homogeneous polynomial in Q along the path ---------------- *)
(* Along X(t), Q_k = w^marks_k s^(2 d_k), w = e^{2 pi i/120} (LR8/a1: Q_k = e^{pi i marks_k/60} e^{-d_k t}).  If P is a polynomial in Q with
   rational coefficients, all of whose monomials have s-order n, then P(Q(t)) = z s^n with z = sum_m c_m w^(m.marks), and
   |z|^2 = sum_{m,m'} c_m c_m' cos(2 pi (k_m - k_m')/120).  Certified rational bounds:
     pi: Machin's formula pi = 16 arctan(1/5) - 4 arctan(1/239); for 0 < y <= 1 the series arctan y = sum (-1)^k y^(2k+1)/(2k+1) has
         decreasing terms, so its partial sums ending with a + term are upper bounds and those ending with a - term are lower bounds.
     cos(pi d/60), 0 < d < 60: x lies in [piLo d/60, piHi d/60] inside (0, pi), where cos decreases; for 0 <= y <= pi < sqrt 12 the terms
         y^(2k)/(2k)! decrease for k >= 1, so the partial sum to k = 21 (last term -) is a lower bound and to k = 20 (last term +) an upper bound:
         cos x >= cosPS[piHi d/60, 21] and cos x <= cosPS[piLo d/60, 20].  d = 0, 30, 60 are exact (1, 0, -1).
   U := the sum with each cos replaced by its upper (c c' > 0) or lower (c c' < 0) bound is >= |z|^2; zU := a rational with zU^2 >= U
   (checked exactly) is >= |z|. *)
atanPS[y_, n_] := Sum[(-1)^k y^(2 k + 1)/(2 k + 1), {k, 0, n}];
piLo = 16 atanPS[1/5, 21] - 4 atanPS[1/239, 20];        (* 16 x (lower bound) - 4 x (upper bound) *)
piHi = 16 atanPS[1/5, 20] - 4 atanPS[1/239, 21];        (* 16 x (upper bound) - 4 x (lower bound) *)
cosPS[y_, n_] := Sum[(-1)^k y^(2 k)/(2 k)!, {k, 0, n}];
cosEncl[d0_Integer] := Module[{d = Mod[d0, 120]}, d = Min[d, 120 - d];      (* cos(2 pi d0/120) = cos(pi d/60), 0 <= d <= 60 *)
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
(* s0 rational with e^{-t0/2} < s0, certified by a partial sum of the exponential series: sum_{k<=60} (t0/2)^k/k! > 1/s0 (all terms > 0).
   The float N[..] only proposes the candidate; the decision is the exact rational inequality. *)
sZero[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6, ps},
   ps = Sum[(t0/2)^k/k!, {k, 0, 60}];
   If[! (ps > 1/e0), Print["sZero: certificate failed"]; Abort[]];
   e0];
