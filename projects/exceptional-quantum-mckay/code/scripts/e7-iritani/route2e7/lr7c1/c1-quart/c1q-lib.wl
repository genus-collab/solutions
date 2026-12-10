(* c1q-lib.wl -- agent c1-quart (E7 large radius, stage C1 of workflow 2), 7 Oct 2026.
   Certified enclosures of the critical values of the two QUARTIC-ARM corners of E7:
     E4&E5 (label 3', model A1, pair (f3, f4), chart (d3)) and E5&E6 (label 2', model A2, triple (f2, f3, f4), chart (d4)).
   Shared definitions.  EVERYTHING HERE IS EXACT (symbolic identities, exact rationals).  Numerical evaluation is used only in
   sanity checks, which are marked as such.

   Inputs (read only):
     PROJECT/scripts/data/e7/e7-group-data.m, e7-orbits.m      (Cartan matrix, marks, the seven fundamental W-orbits)
     LR7/a1/data/e7-levi.m                                      (the Levi form S_i = s_i + R_i, agent a1 of workflow 1)
   Conventions (LR7/a1/REPORT.txt section 0):  x_k = <alpha_k, X>, X = xi + t d, <alpha_k, xi> = -2 pi i marks_k/48, <alpha_k, d> = dd_k,
     Q_k = e^{-x_k} = e^{2 pi i marks_k/48} s^{2 dd_k},  s = e^{-t/2};  so |Q_k| = s^{2 dd_k} EXACTLY along the path.
     Base unknowns (S-index 1, 2, 4, 5, 6, 7) = (a1, a2, b3, b2, b1, g) = (aS[1], aS[2], bS[3], bS[2], bS[1], gS);  Uu := 1/w3.
     Base system:  base_j = sigma_{i_j} - R_{i_j}(base, Uu),   lambda_C = sigma_3 - w3 - R_3,   Lambda = kappa_C lambda_C.

   MAJORANT CALCULUS ("s-polys").  An s-poly is an Association n -> K (n an integer exponent, K >= 0 an exact rational); it stands
   for the function M(s) = sum_n K_n s^n.  A bound |q| <= M is claimed for EVERY s in (0, s0] and every point of the polydisc.
   Monotonicity: if all exponents of M are >= m then M(s)/s^m is non-decreasing on (0, s0], so M(s) <= (M(s0)/s0^m) s^m there.
   Constants coming from non-polynomial factors (1/(1 - x), ...) are always evaluated at s0, where the x-bound is largest.

   GRADED TAYLOR MODELS (GTM) {P, Rm}: P an exact polynomial in graded symbols (symbol, K, n) with |symbol| <= K s^n, keeping only the
   monomials of order <= nmax (order = sum of exponents times n); Rm an s-poly bounding everything discarded.  The low-order part is
   EXACT, so cancellations in it are exact. *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
lr7Dir = projDir <> "/work/route2e7/lr7";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := If[x == 0, "0", ToString[ScientificForm[N[x, 20], 4, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- group data ---------------- *)
gdE7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
Cart = "Cart" /. gdE7; marks = "marks" /. gdE7;
orbs = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
fw = Inverse[Cart];
dd = {1, 1, 1, 2, 3, 4, 5};
QQ = Array[Qv, 7];
ordQ = 2 dd;                                  (* s-order of Q_k *)
Qbnd = Table[{Qv[k], 1, ordQ[[k]]}, {k, 7}];   (* |Q_k| <= 1 * s^(2 dd_k), with equality along the path *)

(* ---------------- the Levi form ---------------- *)
levE7 = Global`pkgGet[lr7Dir <> "/a1/data/e7-levi.m"];
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};
baseIdx = {1, 2, 4, 5, 6, 7};
Rpoly = Table[Expand[levE7["R"][[i]] /. W3 -> 1/Uu], {i, 7}];
sPart = levE7["s"];
(* sigma_i = S_i(Q, w = 1) = sum over the orbit of Q^(omega_i - omega) *)
sigE7 = Table[Total[(Times @@ (QQ^(fw[[i]] - #))) & /@ orbs[[i]]], {i, 7}];
sigBase = sigE7[[baseIdx]];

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
   If[! (m >= 1 && M0 < 1), Print["gtmRecip: |y| bound not small: min order ", m, ", M(s0) = ", N[M0]]; Return[$Failed]];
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
hBounds[a0_] := Module[{h2},
   If[! (3 a0 < 1), Return[$Failed]];
   h2 = (9/16) a0^2/(1 - 3 a0);
   <|"a0" -> a0, "H2" -> h2, "hAbsMax" -> 1 + a0/2 + h2|>];
