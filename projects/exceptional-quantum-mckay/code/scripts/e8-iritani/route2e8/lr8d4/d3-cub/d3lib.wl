(* d3lib.wl -- agent d3-cub (E8 large radius, stage 3, stage D part 1, workflow lr8d4), 16 Oct 2026.
   Shared definitions for the local bounds at the corners E2&E1 (A1 on the cubic arm {2,1}, level 200), p1 (A2 on the cubic arm,
   level 204) and p8 (A1 on the quadratic arm {8}, level 202): the E8 analogue of lem:E6Ilocal (c) with lem:E6IL for these three
   corners.  Port of the E7 role d3-a12 (P/work/route2e7/lr7d4/d3-a12/d3lib.wl d5df4226..) with the E8 data; the E8 group data,
   orbits and Levi forms are read as in P/work/route2e8/lr8c1/c1-cub/scripts/cub-lib.wl 669e8647.. (orbitRoot verbatim).

   Inputs (read only, absolute paths; sha256 checked by the scripts):
     P/scripts/data/e8/e8-group-data.m          Cartan matrix, marks, positive roots
     P/work/route2e8/s0/lr/data/e8-levi-1..8.m  the Levi forms S_i = s_i + R_i (PROVED by full expansion: LR8/a1 for i != 3, the
                                                Stanage task levi-S3 for i = 3, LR8C1 POST-STANAGE)
     P/work/route2e8/lr8/a1/e8-corners.m        THE CORNER TABLE (05571af1)
     P/work/route2e8/lr8c1/post-s3/bind/asm/out/e8-enclosures-t5.m   C1 file of record (6afcd0bb): only for the link of F1

   Notation (LR8/a1).  t >= tD, delta = e^{-t}, ep := e^{-t/2} (ep^2 = delta); along the path |Q_k| = delta^dd_k EXACTLY,
   dd = (2,1,1,2,1,1,1,3).  Base unknowns u = (a1, a2, b4, b3, b2, b1, g) = (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS), equations
   i_j = (1, 2, 4, 5, 6, 7, 8); Ww := 1/w3.  sigma_i := S_i(Q, w = 1) = sum_{omega in W omega_i} Q^{omega_i - omega} (orbit sums).
   Base system u_j = sigma_{i_j} - R_{i_j}(u, Ww); node equation lambda_C = sigma_3 - w3 - R_3(u, Ww).

   MAJORANTS.  For a polynomial P = sum c Q^m u^a Ww^k (c integers, m, a, k >= 0):
       maj(P)(rho, Y) = sum |c| delta^(m.dd) (1 + rho)^|a| Y^k    (bounds |P| on |u_j - 1| <= rho, |Ww| <= Y)
       lip(P)(rho, Y) = sum |c| delta^(m.dd) |a| (1 + rho)^(|a|-1) Y^k   (bounds sum_j sup |dP/du_j| there)
   kept as polynomials in the symbols dl (= delta) and YY (= Y), with rho = rho0 = 1/100 inserted.  For sigma_i - 1: all coefficients of
   sigma_i are 1 and distinct weights give distinct monomials, so |sigma_i - 1| <= sum_{omega != omega_i} delta^{(omega_i - omega).dd}
   EXACTLY (the histogram of the delta-orders over the orbit).

   MONOTONE EXPRESSIONS (verbatim from E7 d3-a12).  The bound functions are expressions in the three symbols ep (= e^{-t/2}), yP (= y)
   and yM (= 1/y), where y = |lambda| = e^{s t} and s is the offset from the corner, built only from: non-negative rational numbers, the
   three symbols with non-negative (integer or half-integer) exponents, Plus, Times, Power with a positive integer exponent, Max, and the
   inert heads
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
lr8Dir = projDir <> "/work/route2e8/lr8";
lr8c1Dir = projDir <> "/work/route2e8/lr8c1";
lrDir = projDir <> "/work/route2e8/s0/lr";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := Which[x === Infinity, "Infinity", x == 0, "0", True,
   ToString[ScientificForm[N[x, 20], 6, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
allPassedSoFar[] := (nFail == 0 && nCtrlSeen == nCtrl);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------------- inputs with their sha256 ---------------- *)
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
   "corners" -> {lr8Dir <> "/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   "enc" -> {lr8c1Dir <> "/post-s3/bind/asm/out/e8-enclosures-t5.m", "6afcd0bb6a1936ba3a907bb094117388057c874da121ed03a1429066fa0dca1d"}|>;
inputShaOK := AllTrue[Values[inputFiles], sha[#[[1]]] === #[[2]] &];
(* the C1 corner files of record (sources of the "bounds" entries of the enclosure file) *)
c1Sources = <|"E2&E1" -> "a6d4df1eee2f77aee17d8fcea68982238652064618d6a5cf8b353897f38f9143",
   "p1" -> "c4b69da7a5c88b4d3768063720b5ddec22bb47de3942529cff78122e1a03bde7",
   "p8" -> "66daf3b88e7bd856b39fb1c70269ebe7a39b19df80c1229265dea2f8435b4291"|>;
labelOf = <|"E2&E1" -> "4'", "p1" -> "2'", "p8" -> "3'"|>;

(* ---------------- group data, orbits ---------------- *)
gd8 = Global`pkgGet[inputFiles["group"][[1]]];
CartE = "Cart" /. gd8; marksE = "marks" /. gd8; posRootsE = "posRoots" /. gd8;
fwE = Inverse[CartE];                                  (* rows: the fundamental weights in root coordinates *)
ddE = {2, 1, 1, 2, 1, 1, 1, 3};
QQ = Array[Qv, 8];
(* Weyl orbits (descending BFS on Dynkin labels; root coordinates, packed); verbatim from lr-lib.wl orbitRoot (via cub-lib.wl) *)
orbitRoot[i_] := Module[{cart = CartE, rk = 8, hvec, lam0, pend, out = {}, h, L, sub, ch, hs, grpH, lamAll},
   hvec = Total /@ fwE;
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
   Developer`ToPackedArray[lamAll . fwE]];
orbitSizes = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};
orbitOf[i_] := orbitOf[i] = orbitRoot[i];
(* exponent vectors omega_i - omega (root coordinates) and their delta-orders (omega_i - omega).dd *)
mExp[i_] := mExp[i] = Developer`ToPackedArray[ConstantArray[fwE[[i]], orbitSizes[[i]]] - orbitOf[i]];
ordD[i_] := ordD[i] = mExp[i] . ddE;
(* majorant of |sigma_i - 1 - sum_{m in drop} Q^m| as a polynomial in dl: the histogram of the delta-orders of the weights other
   than omega_i (exponent 0) and the dropped ones (each must occur exactly once) *)
sigMaj[i_, drop_List] := Module[{tal = Association[Rule @@@ Tally[ordD[i]]], z = ConstantArray[0, 8]},
   If[Count[mExp[i], z] =!= 1, Print["sigMaj: the top weight does not occur exactly once"]; Abort[]];
   tal[0] = tal[0] - 1;
   Do[If[Count[mExp[i], m] =!= 1, Print["sigMaj: dropped monomial ", m, " not in the orbit exactly once"]; Abort[]];
    tal[m . ddE] = tal[m . ddE] - 1, {m, drop}];
   If[AnyTrue[Values[tal], # < 0 &], Print["sigMaj: negative count"]; Abort[]];
   Total[KeyValueMap[#2 dl^#1 &, tal]]];

(* ---------------- the Levi forms of agent lr (read only) ---------------- *)
leviS[i_] := leviS[i] = Module[{dat = Global`pkgGet[inputFiles["levi" <> ToString[i]][[1]]]}, If[dat["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; dat["S"]];
leviS0[i_] := Coefficient[leviS[i], gradeTag, 0];
leviR[i_] := leviR[i] = Expand[(leviS[i] - leviS0[i]) /. gradeTag -> 1];
baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};     (* s_i for i = 1, 2, 4, 5, 6, 7, 8 *)
baseIdx = {1, 2, 4, 5, 6, 7, 8};
baseNames = {"a1", "a2", "b4", "b3", "b2", "b1", "g"};
sOfI = {aS[1], aS[2], W3, bS[4], bS[3], bS[2], bS[1], gS};
RR = Table[leviR[i], {i, 8}];
RW = Table[Expand[RR[[i]] /. W3 -> 1/Ww], {i, 8}];          (* R_i as polynomials in Ww = 1/w3 *)
cornersE8 = Global`pkgGet[inputFiles["corners"][[1]]];
cornerRow[nm_] := cornersE8["corners"][nm];

(* ---------------- majorants ---------------- *)
rho0 = 1/100;
majVars = Join[baseSyms, {Ww}, QQ];                         (* positions 1..7 base, 8 Ww, 9..16 Q *)
crCache[p_] := crCache[p] = CoefficientRules[p, majVars];
majP[p_] := Module[{e = Expand[p], cr},
   If[e === 0, Return[0]];
   If[! PolynomialQ[e, majVars], Print["majP: not a polynomial in ", majVars]; Abort[]];
   If[! SubsetQ[majVars, Variables[e]], Print["majP: foreign symbols ", Complement[Variables[e], majVars]]; Abort[]];
   cr = CoefficientRules[e, majVars];
   If[! AllTrue[cr[[All, 2]], IntegerQ], Print["majP: non-integer coefficient"]; Abort[]];
   If[! AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &], Print["majP: negative exponent"]; Abort[]];
   Total[(Abs[#[[2]]] dl^(#[[1, 9 ;; 16]] . ddE) (1 + rho0)^Total[#[[1, 1 ;; 7]]] YY^#[[1, 8]]) & /@ cr]];
lipP[p_] := Module[{e = Expand[p], cr},
   If[e === 0, Return[0]];
   cr = CoefficientRules[e, majVars];
   If[! AllTrue[cr[[All, 2]], IntegerQ], Print["lipP: non-integer coefficient"]; Abort[]];
   If[! AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &], Print["lipP: negative exponent"]; Abort[]];
   Total[(Abs[#[[2]]] dl^(#[[1, 9 ;; 16]] . ddE) Total[#[[1, 1 ;; 7]]] (1 + rho0)^(Total[#[[1, 1 ;; 7]]] - 1) YY^#[[1, 8]]) & /@ cr]];
(* the delta-order (minimal exponent of dl) of a majorant polynomial in dl, YY *)
dlOrder[m_] := If[Expand[m] === 0, Infinity, Exponent[Expand[m], dl, Min]];

(* ---------------- monotone expressions (verbatim from E7 d3-a12) ---------------- *)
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

(* outward rounding of non-negative rationals to dgt significant digits (the float Log10 only proposes the exponent) *)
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

(* ---------------- certified rational enclosures of exponentials and square roots (verbatim from E7 d3-a12) ---------------- *)
(* for 0 <= u <= 1/2: P_K(u) <= e^u <= P_K(u) + 2 u^(K+1)/(K+1)! (since the tail is <= u^(K+1)/(K+1)! e^u <= 2 u^(K+1)/(K+1)!) *)
expSeriesLo[u_, k_] := 1 + Sum[u^j/j!, {j, 1, k}];
expSeriesHi[u_, k_] := 1 + Sum[u^j/j!, {j, 1, k}] + 2 u^(k + 1)/(k + 1)!;
expBounds[x_?(Element[#, Rationals] &)] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 40},
   While[ax/2^m > 1/2, m++];
   lo = expSeriesLo[ax/2^m, kk]^(2^m); hi = expSeriesHi[ax/2^m, kk]^(2^m);
   If[x >= 0, {lo, hi}, {1/hi, 1/lo}]];
(* shorter rational enclosure [lo', hi'] with lo' <= lo, hi' >= hi *)
expBoundsR[x_] := Module[{b = expBounds[x]}, {rndDn[b[[1]]], rndUp[b[[2]]]}];
(* the offset s -> the pair {ylo, yhi} with ylo <= e^{s tD} <= yhi, both squares of rationals (so yM^(1/2) evaluates exactly) *)
yBox[s_, tD_] := Module[{z = expBoundsR[s tD/2]}, {z[[1]]^2, z[[2]]^2}];

(* ---------------- modular evaluation (input consistency only; d3-a A1) ---------------- *)
(* orbit sum S_i(Q, w) modulo a prime pp at Q_k = gq^qe_k, w_j = gq^we_j (pp prime, gq a unit): sum over the orbit of
   gq^((omega_i - omega).qe + (Cart.omega).we) mod pp; exponents may be negative (PowerMod inverts) *)
orbitSumMod[i_, qe_, we_, gq_, pp_] := Module[{ex = mExp[i] . qe + (orbitOf[i] . CartE) . we},
   Mod[Total[PowerMod[gq, ex, pp]], pp]];
