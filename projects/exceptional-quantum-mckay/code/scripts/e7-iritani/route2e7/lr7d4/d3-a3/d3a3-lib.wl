(* d3a3-lib.wl -- agent d3-a3 (E7 large radius, stage D part 1, workflow 4, 7 Oct 2026): the A3 chart (d5) at p6 over the full range of offsets.
   Shared definitions.  EVERYTHING HERE IS EXACT (symbolic or exact rational).  Numerics only in d3a3-d.wls (sanity, not part of any proof).

   Inputs (read only):
     LR7/a1/data/e7-levi.m        the E7 Levi form S_i = s_i + R_i, (s_1..s_7) = (a1, a2, w3, b3, b2, b1, g)       [LR7/a1 REPORT (a)]
     PROJECT/scripts/data/e7/e7-group-data.m, e7-orbits.m   Cartan matrix, marks, the seven fundamental W-orbits
   Conventions (LR7/a1 REPORT section 0): Q_k = e^{-x_k}; along X(t) = xi + t d, |Q_k| = ep^{2 dd_k}, ep := e^{-t/2} (called s in LR7C1),
   dd = (1,1,1,2,3,4,5).  Base unknowns (a1, a2, b3, b2, b1, g) <- (S_1, S_2, S_4, S_5, S_6, S_7); Uu := 1/w3.
   At p6: M_p = Q4 Q5^2 Q6^3 (|M_p| = ep^40), lambda = Lambda/kappa_p = M_p lambda_C; offset o := L - 122, y := |lambda| = e^{o t};
   yh := ep^16/y = e^{-(8 + o) t} (the lower-end variable: yh = 1 at o = -8, yh -> 0 as o -> oo).

   MAJORANT ALGEBRA.
   (1) univariate s-polys (as LR7C1/c1-a3): Association n -> K (K >= 0 exact rational) standing for sum_n K ep^n.
   (2) bivariate b-polys: Association {kE, kY} -> K (K >= 0 exact rational; kE, kY rationals) standing for sum K ep^kE yh^kY.
       If every K >= 0 and every kE, kY >= 0, the b-poly is NON-DECREASING in ep and in yh on (0, oo)^2: this is the monotonicity used
       everywhere (at fixed offset o >= -8 both ep = e^{-t/2} and yh = e^{-(8+o) t} are non-increasing in t; at fixed t, yh decreases in y).
       Non-polynomial factors 1/(1 - g) (g a b-poly with g <= gStar on the domain) are replaced by the CONSTANT 1/(1 - gStar), gStar := g(epD, 1).
   (3) evaluation at (epD, yh) with fractional exponents: rational UPPER bounds via upPow (certified by exact powers). *)

$HistoryLength = 0;
d3Dir = Module[{f = If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0, First[$ScriptCommandLine], $InputFileName]},
   StringReplace[StringReplace[DirectoryName[ExpandFileName[f]], "\\" -> "/"], RegularExpression["/+$"] -> ""]];
projDir = Global`pkgVProj;
lr7Dir = projDir <> "/work/route2e7/lr7";

(* ---------- checks ---------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0d3 = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0d3, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmL[]]);
sci[x_] := If[x == 0, "0", ToString[ScientificForm[N[x, 20], 5, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0d3, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------- group data and the Levi form ---------- *)
gd7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
Cart = "Cart" /. gd7; marks = "marks" /. gd7;
fw = Inverse[Cart];
orbs = Sort /@ ("orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"]);
ddE = {1, 1, 1, 2, 3, 4, 5};
QA = Array[Qv, 7];
Qbnd = Table[{Qv[k], 1, 2 ddE[[k]]}, {k, 7}];        (* |Q_k| = ep^(2 dd_k) along the path *)
lev = Global`pkgGet[lr7Dir <> "/a1/data/e7-levi.m"];
baseIdx = {1, 2, 4, 5, 6, 7};
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};   (* A1, A2, B3, B2, B1, G *)
Rpoly = Table[Expand[lev["R"][[i]] /. W3 -> 1/Uu], {i, 7}];
sig = Table[Total[(Times @@ (QA^(fw[[i]] - #))) & /@ orbs[[i]]], {i, 7}];
Mp = Qv[4] Qv[5]^2 Qv[6]^3;

(* ---------- univariate s-polys (from LR7C1/c1-a3 c1a3-lib.wl) ---------- *)
epAdd[a_Association, b_Association] := Merge[{a, b}, Total];
epAdd[a_Association, b_Association, c__Association] := epAdd[epAdd[a, b], c];
epMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]];
epScale[a_Association, c_] := Map[c # &, a];
epMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
epAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
epBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
epCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];
majRules[cr_List, bnd_List] := If[cr === {}, <||>, Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total]];
majPoly[p_, bnd_List] := Module[{vars = bnd[[All, 1]], e = Expand[p], cr},
   If[e === 0, Return[<||>]];
   If[! PolynomialQ[e, vars], Print["majPoly: NOT a polynomial in the bounded symbols ", vars, ": ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["majPoly: non-rational coefficient"]; Abort[]];
   majRules[cr, bnd]];

(* ---------- bivariate b-polys in (ep, yh) ---------- *)
bClean[a_Association] := Select[a, # =!= 0 &];
bAdd[a_Association, b_Association] := bClean[Merge[{a, b}, Total]];
bAdd[a_Association, b_Association, c__Association] := bAdd[bAdd[a, b], c];
bMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   bClean[Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]]];
bMul[a_Association, b_Association, c__Association] := bMul[bMul[a, b], c];
bPow[a_Association, n_Integer?Positive] := Fold[bMul, a, ConstantArray[a, n - 1]];
bScale[a_Association, c_] := bClean[Map[c # &, a]];
bConst[c_] := If[c === 0, <||>, <|{0, 0} -> c|>];
bMono[c_, kE_, kY_] := <|{kE, kY} -> c|>;
bFromS[s_Association] := KeyMap[{#, 0} &, s];
bMinE[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a][[All, 1]]]];
bMinY[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a][[All, 2]]]];
bCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Flatten[Keys[a]], Element[#, Rationals] &];
bMonotone[a_Association] := bCheck[a] && bMinE[a] >= 0 && bMinY[a] >= 0;      (* non-negative coefficients and exponents *)
bPartY0[a_Association] := KeySelect[a, #[[2]] == 0 &];                           (* the yh^0 part (the value as yh -> 0) *)
bShiftE[a_Association, k_] := KeyMap[{#[[1]] + k, #[[2]]} &, a];                  (* multiply by ep^k *)
bShiftY[a_Association, k_] := KeyMap[{#[[1]], #[[2]] + k} &, a];                  (* multiply by yh^k *)

(* ---------- rational upper/lower bounds of powers ---------- *)
(* upPow[x, r] >= x^r, loPow[x, r] <= x^r for rational x > 0 and rational r >= 0; certified by exact integer powers *)
upPow[x_?NonNegative, r_] := Module[{p = Numerator[r], q = Denominator[r], z},
   Which[x == 0, If[r == 0, 1, 0], q == 1, x^p,
    True, z = Ceiling[N[x^r, 60] 10^40 + 1]/10^40;
    If[! (z > 0 && z^q >= x^p), Print["upPow: certificate failed"]; Abort[]]; z]];
loPow[x_?NonNegative, r_] := Module[{p = Numerator[r], q = Denominator[r], z},
   Which[x == 0, If[r == 0, 1, 0], q == 1, x^p,
    True, z = Floor[N[x^r, 60] 10^40 - 1]/10^40;
    If[! (z >= 0 && z^q <= x^p), Print["loPow: certificate failed"]; Abort[]]; z]];
(* the value of a b-poly at (e, yv): an exact rational UPPER bound (each term rounded up) *)
bAtUp[a_Association, e_, yv_] := Total[KeyValueMap[#2 upPow[e, #1[[1]]] upPow[yv, #1[[2]]] &, a]];
bAtLo[a_Association, e_, yv_] := Total[KeyValueMap[#2 loPow[e, #1[[1]]] loPow[yv, #1[[2]]] &, a]];
(* Upsilon(g) = g/(1 - g) <= g/(1 - gStar) with gStar := g(epD, 1) the maximum of the monotone b-poly g on the domain *)
(* outward rounding to about 25 significant digits (a float only chooses the scale; the result is an exact rational >= c, resp. <= c) *)
rndUpRel[c_] := If[c == 0, 0, Module[{e = Floor[Log10[N[Abs[c], 50]]]}, Ceiling[c 10^(24 - e)]/10^(24 - e)]];
rndDnRel[c_] := If[c == 0, 0, Module[{e = Floor[Log10[N[Abs[c], 50]]]}, Floor[c 10^(24 - e)]/10^(24 - e)]];
bUps[g_Association, gStar_] := If[gStar < 1, bScale[g, rndUpRel[1/(1 - gStar)]], Print["bUps: gStar >= 1"]; Abort[]];

(* ---------- certified exponential enclosures (as E6's lr5-assmL-exact-v2.wls; x = 0 handled exactly) ---------- *)
expSeriesLo[u_, k_] := 1 + Sum[u^j/j!, {j, 1, k}];
expSeriesHi[u_, k_] := 1 + Sum[u^j/j!, {j, 1, k}] + 2 u^(k + 1)/(k + 1)!;      (* e^u <= partial sum + 2 u^(k+1)/(k+1)! for 0 <= u <= 1/2 *)
expBounds[x_] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 40},
   If[x == 0, Return[{1, 1}]];
   While[ax/2^m > 1/2, m++];
   lo = expSeriesLo[ax/2^m, kk]^(2^m); hi = expSeriesHi[ax/2^m, kk]^(2^m);
   If[x >= 0, {lo, hi}, {1/hi, 1/lo}]];
rndUp[x_, d_: 10] := Ceiling[x 10^d]/10^d;
rndDn[x_, d_: 10] := Floor[x 10^d]/10^d;
