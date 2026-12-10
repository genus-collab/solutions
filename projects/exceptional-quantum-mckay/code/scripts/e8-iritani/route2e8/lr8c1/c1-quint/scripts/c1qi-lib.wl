(* c1qi-lib.wl -- agent c1-quint (E8 large radius, stage C1, workflow lr8c1), 15 Oct 2026.
   Certified enclosures of the critical values of the two E8 QUINTIC-ARM corners
     E4&E5 (label 5, model A1, collision f4 = f5, level 201) and E5&E6 (label 4, model A2, collision f3 = f4, level 203),
   the E8 port of P/work/route2e7/lr7c1/c1-quart/c1q-lib.wl (E7 agent c1-quart) with the E8 data and maps of P/work/route2e8/lr8/a1.
   Shared definitions.  EVERYTHING HERE IS EXACT (symbolic identities, exact rationals).  Numerical evaluation is used only in
   sanity checks, which are marked as such.

   Inputs (read only, absolute paths under P = [PROJECT]):
     P/scripts/data/e8/e8-group-data.m                        (Cartan matrix, marks)
     P/work/route2e8/s0/lr/data/e8-levi-1..8.m                (the Levi forms S_i = s_i + R_i, agent lr)
     P/work/route2e8/lr8/a1/e8-corners.m                      (the corner table, read by the scripts that check it)
   Conventions (LR8/a1/scripts/a1-lib.wl): project labelling of E8 (chain 1-2-3-4-5-6-7, node 8 on 3; arms {2,1}, {4,5,6,7}, {8});
     weights in root coordinates; X(t) = xi + t d, d = (2,1,1,2,1,1,1,3), <alpha_k, xi> = -2 pi i marks_k/120, marks = (2,4,6,5,4,3,2,3);
     Q_k = e^{-x_k} = e^{pi i marks_k/60} s^{2 d_k}, s = e^{-t/2}; so |Q_k| = s^{2 d_k} EXACTLY along the path:
     |Q1| = s^4, |Q2| = |Q3| = s^2, |Q4| = s^4, |Q5| = |Q6| = |Q7| = s^2, |Q8| = s^6.
     Base unknowns (S-index 1, 2, 4, 5, 6, 7, 8) = (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS) = (A1, A2, B4, B3, B2, B1, G);  Uu := 1/w3.
     Base system:  base_j = sigma_{i_j} - R_{i_j}(base, Uu),  lambda_C = sigma_3 - w3 - R_3,  Lambda = kappa_C lambda_C.

   MAJORANT CALCULUS ("s-polys").  An s-poly is an Association n -> K (n an integer exponent, K >= 0 an exact rational); it stands
   for M(s) = sum_n K_n s^n.  A bound |q| <= M is claimed for EVERY s in (0, s0] and every point of the polydisc.
   Monotonicity: if all exponents of M are >= m then M(s)/s^m is non-decreasing on (0, s0], so M(s) <= (M(s0)/s0^m) s^m there.
   Constants coming from non-polynomial factors (1/(1 - x), ...) are always evaluated at s0, where the x-bound is largest.

   GRADED TAYLOR MODELS (GTM) {P, Rm}: P an exact polynomial in graded symbols (symbol, K, n) with |symbol| <= K s^n, keeping only the
   monomials of order <= nmax (order = sum of exponents times n); Rm an s-poly bounding everything discarded.  The low-order part is
   EXACT, so cancellations in it are exact. *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
lrDir = projDir <> "/work/route2e8/s0/lr";
lr8Dir = projDir <> "/work/route2e8/lr8";
myDir = Module[{d = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]]}, d = StringReplace[d, "\\" -> "/"]; StringTrim[d, RegularExpression["/+$"]]];
rootDir = StringReplace[myDir, RegularExpression["/scripts$"] -> ""];
If[! Global`pkgFileExistsQ[myDir <> "/c1qi-lib.wl"], Print["FAIL  cannot locate the script folder (", myDir, ")"]; Exit[3]];

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := If[x == 0, "0", ToString[ScientificForm[N[x, 20], 4, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
memMB[] := Round[MaxMemoryUsed[]/2.^20, 0.1];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s;  max memory ", memMB[], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------------- group data ---------------- *)
gd8 = Global`pkgGet[projDir <> "/scripts/data/e8/e8-group-data.m"];
Cart = "Cart" /. gd8; marks = "marks" /. gd8;
fw = Inverse[Cart];
dd = {2, 1, 1, 2, 1, 1, 1, 3};
QQ = Array[Qv, 8];
ordQ = 2 dd;                                   (* s-order of Q_k: 4, 2, 2, 4, 2, 2, 2, 6 *)
Qbnd = Table[{Qv[k], 1, ordQ[[k]]}, {k, 8}];    (* |Q_k| <= 1 * s^(2 d_k), with equality along the path *)
phaseQ = Table[Exp[Pi I marks[[k]]/60], {k, 8}];  (* Q_k = phaseQ_k s^(2 d_k) along the path *)

(* Weyl orbits (descending BFS on Dynkin labels; root coordinates); verbatim from LR8/a1/scripts/a1-lib.wl orbitRoot (itself from lr-lib.wl) *)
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

(* ---------------- sigma_i = S_i(Q, w = 1) = sum over the orbit of Q^(omega_i - omega) ---------------- *)
(* mOf[i]: the exponent vectors omega_i - omega (root coordinates, non-negative integers); hOf[i]: their s-orders 2 (omega_i - omega).d.
   Every term of sigma_i has coefficient 1 and modulus exactly s^(its order) along the path, so the s-poly of |sigma_i - 1| is the
   histogram of the orders (the order 0 occurs once: omega = omega_i). *)
mOf[i_] := mOf[i] = Developer`ToPackedArray[ConstantArray[fw[[i]], orbitSizes[[i]]] - orbitOf[i]];
hOf[i_] := hOf[i] = 2 (mOf[i] . dd);
sigHist[i_] := sigHist[i] = KeyDrop[Counts[hOf[i]], 0];      (* s-poly of |sigma_i - 1| (exact, all terms) *)
sigLow[i_, n_] := sigLow[i, n] = Module[{sel = Flatten[Position[hOf[i], h_ /; h <= n]]},
   Total[(Times @@ (QQ^#)) & /@ mOf[i][[sel]]]];             (* the exact part of order <= n *)
sigHi[i_, n_] := KeySelect[sigHist[i], # > n &];              (* majorant of the terms of order > n *)

(* ---------------- the Levi forms of agent lr (read only) ---------------- *)
leviFile[i_] := lrDir <> "/data/e8-levi-" <> ToString[i] <> ".m";
leviS[i_] := leviS[i] = Module[{dat = Global`pkgGet[leviFile[i]]}, If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]];
leviR[i_] := leviR[i] = Expand[(leviS[i] - Coefficient[leviS[i], gradeTag, 0]) /. gradeTag -> 1];
leviS0[i_] := Coefficient[leviS[i], gradeTag, 0];
baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};      (* s_i for i = 1, 2, 4, 5, 6, 7, 8 *)
baseIdx = {1, 2, 4, 5, 6, 7, 8};
sOfI = {aS[1], aS[2], W3, bS[4], bS[3], bS[2], bS[1], gS};
Rpoly = Table[Expand[leviR[i] /. W3 -> 1/Uu], {i, 8}];          (* polynomials in Uu = 1/w3 *)
allV = Join[baseSyms, {Uu}, QQ];
rRules = Table[CoefficientRules[Rpoly[[i]], allV], {i, 8}];
(* the minimal s-order of R_i when the base symbols have order 0 and Uu has order nw *)
rMinOrder[i_, nw_] := Min[(#[[1]] . Join[ConstantArray[0, 7], {nw}, ordQ]) & /@ rRules[[i]]];

(* ---------------- outward rounding and tidying of majorants ---------------- *)
(* rUp[x] >= x for an exact rational x >= 0: x rounded UP to about 30 significant digits (Ceiling guarantees the direction whatever
   the estimate e of the decimal exponent is).  Used for UPPER bounds only; lower bounds are formed as 1 - (rounded upper bound). *)
rUp[x_] := Which[x == 0, 0, x < 0, Print["rUp: negative argument ", N[x]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 50]]]}, Ceiling[x 10^(30 - e)]/10^(30 - e)]];
(* spTidy: every coefficient rounded up (rUp), and all terms with exponent > spCap lumped into ONE monomial at their least exponent n1,
   with coefficient sum_n K_n s0^(n - n1) (rounded up): valid on (0, s0] by monotonicity (s^n <= s0^(n - n1) s^n1 for n >= n1).
   Needs the global s0 (set by the script before any GTM or s-poly product is formed). *)
spCap = 40;
spTidy[a_Association] := Module[{lo, hi, n1},
   lo = Map[rUp, Select[KeySelect[a, # <= spCap &], # != 0 &]];
   hi = Select[KeySelect[a, # > spCap &], # != 0 &];
   If[Length[hi] == 0, lo, n1 = Min[Keys[hi]]; Join[lo, <|n1 -> rUp[Total[KeyValueMap[#2 s0^(#1 - n1) &, hi]]]|>]]];

(* ---------------- s-polys ---------------- *)
spAdd[a_Association, b_Association] := Merge[{a, b}, Total];
spAdd[a_Association, b_Association, c__Association] := spAdd[spAdd[a, b], c];
spMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   spTidy[Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]]];
spPow[a_Association, k_Integer] := If[k == 0, <|0 -> 1|>, Fold[spMul, a, ConstantArray[a, k - 1]]];
spScale[a_Association, c_] := spTidy[Map[c # &, a]];
spConst[c_] := If[c == 0, <||>, <|0 -> c|>];
spMono[K_, n_] := If[K == 0, <||>, <|n -> K|>];
spMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
spAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
(* K with M(s) <= K s^m on (0, s0]; $Failed if some exponent < m *)
spBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
spOK[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];
spToPoly[a_Association, x_] := Total[KeyValueMap[#2 x^#1 &, a]];
spDrop0[a_Association] := Select[a, # != 0 &];

(* ---------------- majorants of polynomials in bounded symbols ---------------- *)
(* bnd = list of {symbol, K, n}: |symbol| <= K s^n.  Returns the s-poly sum |c| prod K^e s^(e.n). *)
majRules[cr_List, bnd_List] := If[cr === {}, <||>, spTidy[Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total]]];
majPoly[p_, bnd_List] := Module[{vars = bnd[[All, 1]], e = Expand[p], cr},
   If[e === 0, Return[<||>]];
   If[! PolynomialQ[e, vars], Print["majPoly: NOT a polynomial in the bounded symbols ", vars, ": ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["majPoly: non-rational coefficient: ", Short[Select[cr[[All, 2]], ! Element[#, Rationals] &], 3]]; Abort[]];
   majRules[cr, bnd]];

(* ---------------- graded Taylor models ---------------- *)
gtmSplit[p_, gs_List, nmax_] := Module[{e = Expand[p], vars = gs[[All, 1]], cr, lo, hi},
   If[e === 0, Return[{0, <||>}]];
   If[! PolynomialQ[e, vars], Print["gtmSplit: NOT a polynomial in the graded symbols: ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["gtmSplit: non-rational coefficient"]; Abort[]];
   lo = Select[cr, #[[1]] . gs[[All, 3]] <= nmax &]; hi = Select[cr, #[[1]] . gs[[All, 3]] > nmax &];
   {If[lo === {}, 0, FromCoefficientRules[lo, vars]], majRules[hi, gs]}];
gtm[p_, gs_, nmax_] := gtmSplit[p, gs, nmax];
gtmAdd[{p1_, r1_}, {p2_, r2_}] := {Expand[p1 + p2], spAdd[r1, r2]};
gtmAdd[a_, b_, c__] := gtmAdd[gtmAdd[a, b], c];
gtmNeg[{p_, r_}] := {-p, r};
gtmScal[{p_, r_}, c_] := {Expand[c p], spScale[r, Abs[c]]};
gtmMul[{p1_, r1_}, {p2_, r2_}, gs_, nmax_] := Module[{sp = gtmSplit[p1 p2, gs, nmax], m1 = majPoly[p1, gs], m2 = majPoly[p2, gs]},
   {sp[[1]], spAdd[sp[[2]], spMul[r1, m2], spMul[m1, r2], spMul[r1, r2]]}];
gtmMulL[l_List, gs_, nmax_] := Fold[gtmMul[#1, #2, gs, nmax] &, First[l], Rest[l]];
gtmPow[a_, k_Integer?NonNegative, gs_, nmax_] := If[k == 0, {1, <||>}, gtmMulL[ConstantArray[a, k], gs, nmax]];
gtmBound[{p_, r_}, gs_] := spAdd[majPoly[p, gs], r];
(* the constant term (all graded symbols -> 0) of the exact part *)
gtmConst[{p_, r_}, gs_] := (p /. Thread[gs[[All, 1]] -> 0]);
(* reciprocal of a GTM G whose exact part has a nonzero rational constant term c0:
   1/G = (1/c0) (sum_{k=0..K} (-y)^k + (-y)^(K+1)/(1 + y)),  y = (G - c0)/c0,  |(-y)^(K+1)/(1 + y)| <= M^(K+1)/(1 - M(s0)),
   M an s-poly bound of |y|, with min order m >= 1 and M(s0) < 1; K chosen with (K+1) m > nmax, so the tail is pure remainder. *)
gtmRecip[G_, gs_, nmax_, s0_] := Module[{c0 = gtmConst[G, gs], y, M, m, K, sum, tail, M0},
   If[! (NumericQ[c0] && Element[c0, Rationals] && c0 != 0), Print["gtmRecip: constant term not a nonzero rational: ", c0]; Abort[]];
   y = gtmScal[gtmAdd[G, {-c0, <||>}], 1/c0];
   M = gtmBound[y, gs]; m = spMin[M]; M0 = rUp[spAt[M, s0]];
   If[m === Infinity, Return[{1/c0, <||>}]];
   If[! (m >= 1 && M0 < 1), Print["gtmRecip: |y| bound not small: min order ", m, ", M(s0) = ", N[M0]]; Abort[]];
   K = Max[0, Ceiling[(nmax + 1)/m] - 1];
   sum = Fold[gtmAdd, {1, <||>}, Table[gtmPow[gtmNeg[y], k, gs, nmax], {k, 1, K}]];
   tail = spScale[spPow[M, K + 1], 1/(1 - M0)];
   gtmScal[{sum[[1]], spAdd[sum[[2]], tail]}, 1/c0]];
(* the exact part of order exactly n *)
gtmOrderPart[{p_, r_}, gs_, n_] := Module[{e = Expand[p], cr},
   If[e === 0, Return[0]];
   cr = CoefficientRules[e, gs[[All, 1]]];
   cr = Select[cr, #[[1]] . gs[[All, 3]] == n &];
   If[cr === {}, 0, FromCoefficientRules[cr, gs[[All, 1]]]]];
(* min order of the exact part *)
gtmMinOrder[{p_, r_}, gs_] := Module[{e = Expand[p]}, If[e === 0, Infinity, Min[(#[[1]] . gs[[All, 3]]) & /@ CoefficientRules[e, gs[[All, 1]]]]]];
(* sigma_i as a GTM: the exact part of order <= nmax and the histogram of the rest (every omitted term has modulus s^order) *)
gtmSig[i_, nmax_] := {sigLow[i, nmax], sigHi[i, nmax]};

(* ---------------- rational upper bound of e^{-t0/2} ---------------- *)
(* s0 rational with e^{-t0/2} < s0, certified by a partial sum of the exponential series (all terms positive):
   sum_{k <= 60} (t0/2)^k/k! > 1/s0  implies  e^{t0/2} > 1/s0. *)
s0Of[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6, ps},
   ps = Sum[(t0/2)^k/k!, {k, 0, 60}];
   If[! (ps > 1/e0), Print["s0Of: certificate failed"]; Abort[]];
   e0];

(* ---------------- the binomial series used ---------------- *)
(* h(a) = 4 b_-(a)/a^2 = sum_{k>=2} (8/27) |binom(3/2,k)| 3^k a^(k-2) = 1 + a/2 + H2(a),  |H2(a)| <= (9/16)|a|^2/(1 - 3|a|)  (|a| < 1/3);
   b_+(a) = -4/27 + (2/3) a - (1/4) a^2 h(a)  (the double-root locus of y^3 - y^2 + a y - b through a = 0, b = -4/27). *)
hCoef[k_] := (8/27) Abs[Binomial[3/2, k]] 3^k;      (* h(a) = sum_{k>=2} hCoef[k] a^(k-2); tail bound in c1qi-a A4 *)
hBounds[a0_] := Module[{h2},
   If[! (3 a0 < 1), Return[$Failed]];
   h2 = (9/16) a0^2/(1 - 3 a0);
   <|"a0" -> a0, "H2" -> h2, "hAbsMax" -> 1 + a0/2 + h2|>];

(* ---------------- certified enclosures of pi and of cos(pi m/60) (for the leading coefficient along the path) ---------------- *)
(* arctan(1/x) = sum_k (-1)^k x^-(2k+1)/(2k+1): an alternating series with decreasing terms, so consecutive partial sums enclose it.
   Machin: pi = 16 arctan(1/5) - 4 arctan(1/239) (identity checked in c1qi-a via (5 + i)^4 (239 - i) = 114244 (1 + i)). *)
atanEncl[x_, n_] := Module[{S = Table[Sum[(-1)^k x^-(2 k + 1)/(2 k + 1), {k, 0, j}], {j, n, n + 1}]}, {Min[S], Max[S]}];
piEncl = Module[{a = atanEncl[5, 30], b = atanEncl[239, 10]}, {16 a[[1]] - 4 b[[2]], 16 a[[2]] - 4 b[[1]]}];
(* cos x for 0 <= x <= 3: alternating Taylor series whose term moduli x^(2k)/(2k)! decrease for k >= 1 (ratio x^2/((2k+1)(2k+2)) <= 9/12 < 1);
   hence the partial sums S_j (j >= 1) alternately bracket cos x and consecutive ones enclose it; cos is decreasing on [0, pi] *)
cosEnclX[x_, n_] := Module[{S = Table[1 + Sum[(-1)^k x^(2 k)/(2 k)!, {k, 1, j}], {j, n, n + 1}]}, {Min[S], Max[S]}];   (* k = 0 term written as 1 (x = 0 allowed) *)
cosPiM60[m_] := Module[{x1 = piEncl[[1]] Abs[m]/60, x2 = piEncl[[2]] Abs[m]/60},
   If[! (x2 <= 3), Print["cosPiM60: argument too large"]; Abort[]];
   {cosEnclX[x2, 30][[1]], cosEnclX[x1, 30][[2]]}];          (* [lo, hi] with lo <= cos(pi m/60) <= hi *)
(* |z|^2 for z = sum_j c_j e^{i pi n_j/60} (c_j real rational): sum_{j,k} c_j c_k cos(pi (n_j - n_k)/60); an exact rational upper bound *)
absSqUpper[terms_List] := Total[Flatten[Table[Module[{c = terms[[j, 1]] terms[[k, 1]], ce = cosPiM60[terms[[j, 2]] - terms[[k, 2]]]},
     If[c >= 0, c ce[[2]], c ce[[1]]]], {j, Length[terms]}, {k, Length[terms]}]]];
(* zU rational with zU^2 >= U >= 0 (zU >= sqrt(U)) *)
sqrtUp[U_] := Module[{z = Ceiling[Sqrt[N[U, 40]] 10^15 + 1]/10^15}, If[! (z^2 >= U), Print["sqrtUp failed"]; Abort[]]; z];
(* a polynomial in the Q's, homogeneous of path order n, evaluated along the path: z s^n with z = sum c_j e^{i pi n_j/60}; returns {{c_j, n_j}} *)
pathTerms[p_] := Module[{cr = CoefficientRules[Expand[p], QQ]},
   {#[[2]], #[[1]] . marks} & /@ cr];
