(* d3lib.wl -- agent d3-a12 (E7 large radius, stage D part 1, workflow 4), 7 Oct 2026.
   Shared definitions for the local bounds at the corners E2&E1 (chart (d1), A1 on the cubic arm {2,1}), p1 (chart (d2), A2 on the
   cubic arm) and p7 (A1 on the quadratic arm {7}): the E7 analogue of lem:E6Ilocal (c) with lem:E6IL for these three corners.

   Inputs (read only, absolute paths):
     PROJECT/scripts/data/e7/e7-group-data.m   Cartan matrix, marks, positive roots
     PROJECT/scripts/data/e7/e7-orbits.m       the W-orbits of the fundamental weights (root coordinates)
     LR7/a1/data/e7-levi.m                     the Levi form S_i = s_i + R_i (machine-verified in LR7/a1, e7lr-levi.wls)
     LR7/a1/e7-corners.m                       the corner table (levels, scales, c_p, ...)

   Notation (LR7/a1).  t >= tD, delta = e^{-t}, ep := e^{-t/2} (ep^2 = delta); along the path |Q_k| = delta^dd_k, dd = (1,1,1,2,3,4,5).
   Base unknowns u = (a1, a2, b3, b2, b1, g) = (aS[1], aS[2], bS[3], bS[2], bS[1], gS), equations i_j = (1, 2, 4, 5, 6, 7);
   Ww := 1/w3.  sigma_i := S_i(Q, w = 1) (orbit sums).  Base system u_j = sigma_{i_j} - R_{i_j}(u, Ww); lambda_C = sigma_3 - w3 - R_3.

   MAJORANTS.  For a polynomial P = sum c Q^m u^a Ww^k (c integers, m, a, k >= 0):
       maj(P)(rho, Y) = sum |c| delta^(m.dd) (1 + rho)^|a| Y^k    (bounds |P| on |u_j - 1| <= rho, |Ww| <= Y)
       lip(P)(rho, Y) = sum |c| delta^(m.dd) |a| (1 + rho)^(|a|-1) Y^k   (bounds sum_j sup |dP/du_j| there)
   kept as polynomials in the symbols dl (= delta) and YY (= Y), with rho = rho0 = 1/100 inserted.

   MONOTONE EXPRESSIONS.  The bound functions are expressions in the three symbols ep (= e^{-t/2}), yP (= y) and yM (= 1/y), where
   y = |lambda| = e^{s t} and s is the offset from the corner, built only from: non-negative rational numbers, the three symbols with
   non-negative (integer or half-integer) exponents, Plus, Times, Power with a positive integer exponent, Max, and the inert heads
       Ups[x]   := x/(1 - x)        (|log(1 + z)| <= Ups(|z|) for |z| < 1)
       Inv1m[x] := 1/(1 - x)
   both increasing on [0, 1).  monoCheck verifies this grammar, and, for every monomial ep^a yP^b yM^c that occurs as a leaf (the
   monomial factors of a product are combined into one leaf), that a/2 - (b - c) s >= 0 at both ends of the offset range (for an infinite
   upper end: b - c <= 0 and the condition at the lower end).  THEN (structural induction): at fixed offset s the expression is a
   non-increasing function of t (every leaf e^{-(a/2 - (b-c)s) t} is), on the set where all Ups/Inv1m arguments are < 1; and at fixed t
   it is a non-decreasing function of the three symbols separately.  So for s in [s1, s2] and t >= tD its value is at most its value at
   ep -> eB >= e^{-tD/2}, yP -> yhi >= e^{s2 tD}, yM -> 1/ylo with ylo <= e^{s1 tD}, which evUp computes exactly with outward rounding
   (returning Infinity if an Ups/Inv1m argument is >= 1).  evLo gives certified LOWER bounds of the same expression at a point. *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
lr7Dir = projDir <> "/work/route2e7/lr7";
lr7c1Dir = projDir <> "/work/route2e7/lr7c1";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := Which[x === Infinity, "Infinity", x == 0, "0", True,
   ToString[ScientificForm[N[x, 20], 6, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- group data, Levi form, orbit sums ---------------- *)
gdE7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
CartE = "Cart" /. gdE7;
marksE = "marks" /. gdE7;
posRootsE = "posRoots" /. gdE7;
fwE = Inverse[CartE];
ddE = {1, 1, 1, 2, 3, 4, 5};
QQ = Array[Qv, 7];
levE = Global`pkgGet[lr7Dir <> "/a1/data/e7-levi.m"];
RR = Expand[levE["R"] /. gradeTag -> 1];               (* R_1 .. R_7 in aS, bS, gS, W3, Qv *)
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};
baseNames = {"a1", "a2", "b3", "b2", "b1", "g"};
eqIdx = {1, 2, 4, 5, 6, 7};
RW = Expand[RR /. W3 -> 1/Ww];                         (* R_i as polynomials in Ww = 1/w3 *)
loadSigma[] := (orbsE = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
   sigE = Table[Expand[Total[(Times @@ (QQ^(fwE[[i]] - #))) & /@ orbsE[[i]]]], {i, 7}];);
cornersE7 = Global`pkgGet[lr7Dir <> "/a1/e7-corners.m"];
cornerRow[nm_] := cornersE7["corners"][nm];

(* ---------------- majorants ---------------- *)
rho0 = 1/100;
majVars = Join[baseSyms, {Ww}, QQ];
majP[p_] := Module[{e = Expand[p], cr},
   If[e === 0, Return[0]];
   If[! PolynomialQ[e, majVars], Print["majP: not a polynomial in ", majVars]; Abort[]];
   If[! SubsetQ[majVars, Variables[e]], Print["majP: foreign symbols ", Complement[Variables[e], majVars]]; Abort[]];
   cr = CoefficientRules[e, majVars];
   If[! AllTrue[cr[[All, 2]], IntegerQ], Print["majP: non-integer coefficient"]; Abort[]];
   Total[(Abs[#[[2]]] dl^(#[[1, 8 ;; 14]] . ddE) (1 + rho0)^Total[#[[1, 1 ;; 6]]] YY^#[[1, 7]]) & /@ cr]];
lipP[p_] := Module[{e = Expand[p], cr},
   If[e === 0, Return[0]];
   cr = CoefficientRules[e, majVars];
   Total[(Abs[#[[2]]] dl^(#[[1, 8 ;; 14]] . ddE) Total[#[[1, 1 ;; 6]]] (1 + rho0)^(Total[#[[1, 1 ;; 6]]] - 1) YY^#[[1, 7]]) & /@ cr]];
qMaj[p_] := Module[{e = Expand[p], cr},
   If[e === 0, Return[0]];
   If[! (PolynomialQ[e, QQ] && SubsetQ[QQ, Variables[e]]), Print["qMaj: not a polynomial in Q"]; Abort[]];
   cr = CoefficientRules[e, QQ];
   If[! AllTrue[cr[[All, 2]], IntegerQ], Print["qMaj: non-integer coefficient"]; Abort[]];
   Total[(Abs[#[[2]]] dl^(#[[1]] . ddE)) & /@ cr]];
(* the delta-order (minimal exponent of dl) of a majorant polynomial in dl, YY at fixed YY *)
dlOrder[m_] := If[m === 0, Infinity, Exponent[Expand[m], dl, Min]];

(* ---------------- monotone expressions ---------------- *)
monoSyms = {ep, yP, yM};
monoLeafQ[e_] := FreeQ[e, Ups | Inv1m | Max];
(* the monomials of a leaf: list of {coef, a, b, c}; $Failed if not a non-negative combination of monomials in ep, yP, yM *)
leafMonos[e_] := Module[{x = Expand[e], ts, res},
   ts = If[Head[x] === Plus, List @@ x, {x}];
   res = Map[Function[tm, Module[{a = Exponent[tm, ep], b = Exponent[tm, yP], c = Exponent[tm, yM], cf},
        cf = tm/(ep^a yP^b yM^c);
        If[NumericQ[cf] && Element[cf, Rationals] && cf >= 0 && FreeQ[cf, ep | yP | yM], {cf, a, b, c}, $Failed]]], ts];
   If[MemberQ[res, $Failed], $Failed, res]];
monoCondOK[{cf_, a_, b_, c_}, {s1_, s2_}] := If[cf == 0, True,
   (a >= 0 && b >= 0 && c >= 0) && (a/2 - (b - c) s1 >= 0) &&
    If[s2 === Infinity, (b - c) <= 0, a/2 - (b - c) s2 >= 0]];
monoBad = {};
pureMonoQ[f_] := NumericQ[f] || MemberQ[monoSyms, f] || (Head[f] === Power && MemberQ[monoSyms, f[[1]]] && NumericQ[f[[2]]]);
leafCheck[e_, rng_] := Module[{ms = leafMonos[e]}, If[ms === $Failed, AppendTo[monoBad, e]; False,
    Module[{ok = AllTrue[ms, monoCondOK[#, rng] &]}, If[! ok, AppendTo[monoBad, Select[ms, ! monoCondOK[#, rng] &]]]; ok]]];
(* the grammar check; sound by structural induction (see the header); it never expands a product of non-monomial factors *)
monoCheck[e_, rng_] := Which[
   NumericQ[e], Element[e, Rationals] && e >= 0,
   Head[e] === Power && IntegerQ[e[[2]]] && e[[2]] > 0 && ! MemberQ[monoSyms, e[[1]]], monoCheck[e[[1]], rng],
   Head[e] === Times, Module[{fs = List @@ e, mon, oth},
     mon = Select[fs, pureMonoQ]; oth = Select[fs, ! pureMonoQ[#] &];
     leafCheck[Times @@ mon, rng] && AllTrue[oth, monoCheck[#, rng] &]],
   Head[e] === Plus, AllTrue[List @@ e, monoCheck[#, rng] &],
   Head[e] === Ups || Head[e] === Inv1m, monoCheck[e[[1]], rng],
   Head[e] === Max, AllTrue[List @@ e, monoCheck[#, rng] &],
   pureMonoQ[e], leafCheck[e, rng],
   True, AppendTo[monoBad, e]; False];

(* outward rounding of non-negative rationals to dgt significant digits *)
dgt = 40;
rndUp[x_] := Which[x === Infinity, Infinity, x == 0, 0, x < 0, Print["rndUp: negative ", N[x]]; Abort[], True,
   Module[{e = Floor[N[Log10[x], 30]] - dgt + 1}, Ceiling[x/10^e] 10^e]];
rndDn[x_] := Which[x === Infinity, Infinity, x == 0, 0, x < 0, Print["rndDn: negative ", N[x]]; Abort[], True,
   Module[{e = Floor[N[Log10[x], 30]] - dgt + 1}, Floor[x/10^e] 10^e]];
(* evaluation; rules = {ep -> ., yP -> ., yM -> .} with exact non-negative rationals *)
evGen[e_, r_, rnd_, upQ_] := Which[
   NumericQ[e], rnd[e],
   monoLeafQ[e], rnd[e /. r],
   Head[e] === Plus, rnd[Total[evGen[#, r, rnd, upQ] & /@ (List @@ e)]],
   Head[e] === Times, Module[{vs = evGen[#, r, rnd, upQ] & /@ (List @@ e)}, If[MemberQ[vs, Infinity], If[MemberQ[vs, 0], 0, Infinity], rnd[Times @@ vs]]],
   Head[e] === Power, Module[{v = evGen[e[[1]], r, rnd, upQ]}, If[v === Infinity, Infinity, rnd[v^e[[2]]]]],
   Head[e] === Ups, Module[{v = evGen[e[[1]], r, rnd, upQ]}, If[v === Infinity || v >= 1, Infinity, rnd[v/(1 - v)]]],
   Head[e] === Inv1m, Module[{v = evGen[e[[1]], r, rnd, upQ]}, If[v === Infinity || v >= 1, Infinity, rnd[1/(1 - v)]]],
   Head[e] === Max, Max[evGen[#, r, rnd, upQ] & /@ (List @@ e)],
   True, Print["evGen: unexpected ", Short[e, 2]]; Abort[]];
evUp[e_, r_] := evGen[e, r, rndUp, True];
evLo[e_, r_] := evGen[e, r, rndDn, False];
(* plain numerical value of a monotone expression (sanity and printing only) *)
evNum[e_, r_] := N[(e /. r) //. {Ups[x_] :> x/(1 - x), Inv1m[x_] :> 1/(1 - x)}, 30];
(* expansion of a monotone expression to a series in ep at fixed y (exact; y a positive symbol) *)
toAnalytic[e_] := (e //. {Ups[x_] :> x/(1 - x), Inv1m[x_] :> 1/(1 - x)}) /. {yP -> yy, yM -> 1/yy};
(* TIDYING of a majorant polynomial in dl, YY (valid for delta <= dB, i.e. t >= tD): a term K dl^a YY^n with a > mcap is replaced by
   K dB^(a - mcap) dl^mcap YY^n (>= the term for dl <= dB), and every coefficient is rounded UP to tdig significant digits.  Both
   operations only enlarge the majorant on 0 < delta <= dB; the result has few terms and short rationals. *)
tdig = 20;
rndUpD[x_, d_] := If[x == 0, 0, Module[{e = Floor[N[Log10[x], 30]] - d + 1}, Ceiling[x/10^e] 10^e]];
tidyM[m_, mcap_, dB_] := Module[{e = Expand[m], cr, out},
   If[e === 0, Return[0]];
   cr = CoefficientRules[e, {dl, YY}];
   If[! AllTrue[cr[[All, 2]], (Element[#, Rationals] && # >= 0) &], Print["tidyM: negative or non-rational coefficient"]; Abort[]];
   out = Merge[Map[If[#[[1, 1]] > mcap, {mcap, #[[1, 2]]} -> #[[2]] dB^(#[[1, 1]] - mcap), #[[1]] -> #[[2]]] &, cr], Total];
   Total[KeyValueMap[rndUpD[#2, tdig] dl^#1[[1]] YY^#1[[2]] &, out]]];

(* ---------------- certified rational enclosures of exponentials and square roots ---------------- *)
(* for 0 <= u <= 1/2: P_K(u) <= e^u <= P_K(u) + 2 u^(K+1)/(K+1)! (since the tail is <= u^(K+1)/(K+1)! e^u <= 2 u^(K+1)/(K+1)!) *)
expSeriesLo[u_, k_] := 1 + Sum[u^j/j!, {j, 1, k}];
expSeriesHi[u_, k_] := 1 + Sum[u^j/j!, {j, 1, k}] + 2 u^(k + 1)/(k + 1)!;
expBounds[x_?(Element[#, Rationals] &)] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 40},
   While[ax/2^m > 1/2, m++];
   lo = expSeriesLo[ax/2^m, kk]^(2^m); hi = expSeriesHi[ax/2^m, kk]^(2^m);
   If[x >= 0, {lo, hi}, {1/hi, 1/lo}]];
(* shorter rational enclosure [lo', hi'] with lo' <= lo, hi' >= hi, 30 significant digits *)
expBoundsR[x_] := Module[{b = expBounds[x]}, {rndDn[b[[1]]], rndUp[b[[2]]]}];
(* exact integer square root by Newton, verified *)
isqrtN[n_Integer?NonNegative] := Module[{x, y}, If[n < 2, Return[n]]; x = 2^Ceiling[BitLength[n]/2];
   While[True, y = Quotient[x + Quotient[n, x], 2]; If[y >= x, Break[]]; x = y];
   If[! (x^2 <= n < (x + 1)^2), Print["isqrt self-check failed"]; Abort[]]; x];
sqrtLo[r_] := Module[{nn = 10^30}, isqrtN[Floor[r nn^2]]/nn];
sqrtUp[r_] := Module[{nn = 10^30}, (isqrtN[Ceiling[r nn^2]] + 1)/nn];
(* the offset s -> the pair {ylo, yhi} with ylo <= e^{s tD} <= yhi, both squares of rationals (so yM^(1/2) evaluates exactly) *)
yBox[s_, tD_] := Module[{z = expBoundsR[s tD/2]}, {z[[1]]^2, z[[2]]^2}];
