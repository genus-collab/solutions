(* d3n-lib.wl -- E7 large radius, stage D part 1 (workflow 4), agent d3-node, 7 Oct 2026.
   Shared definitions for the node chart C-+ and the base: the E7 analogue of lem:E6Ilocal (a) for the node and the base, (b), and the
   node part of (c) (sec16-08-bounds.tex), with lem:E6Itails (c).
   EVERYTHING HERE IS EXACT (symbolic or exact rational).  Numerical evaluation lives only in the sanity script d3n-c.wls.

   Inputs (read only, absolute paths under the project):
     scripts/data/e7/e7-group-data.m          Cart, marks
     scripts/data/e7/e7-orbits.m              the seven orbits W(omega_i) in root coordinates
     work/route2e7/lr7/a1/data/e7-levi.m      the E7 Levi form S_i = s_i + R_i (machine-verified by LR7/a1, e7lr-levi.wls)

   Notation.  ep = e^{-t/2}, delta = ep^2.  Along X(t) = xi + t d: Q_k = e^{2 pi i marks_k/48} ep^(2 dd_k), dd = (1,1,1,2,3,4,5), so
   |Q_k| = ep^(2 dd_k) EXACTLY; r = e^{-x_3/2} = e^{i pi/12} ep, r^2 = Q_3.  Base unknowns (s_1, s_2, s_4, s_5, s_6, s_7) =
   (a1, a2, b3, b2, b1, g) = (aS[1], aS[2], bS[3], bS[2], bS[1], gS) <- S-index (1, 2, 4, 5, 6, 7).  W3 = w_3; wv = 1/w_3.
   Majorant symbols: ep (e^{-t/2}), rh (radius of the base polydisc |u_j - 1| <= rh), YY (an upper bound of 1/|w3|), zz (= |w3|). *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
lr7a1 = projDir <> "/work/route2e7/lr7/a1";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := If[x == 0, "0", Module[{e = Floor[Log10[Abs[N[x, 30]]]]}, ToString[NumberForm[N[x/10^e, 20], {5, 3}]] <> "e" <> ToString[e]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- group data ---------------- *)
gd7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
Cart7 = "Cart" /. gd7; marks7 = "marks" /. gd7;
dd7 = {1, 1, 1, 2, 3, 4, 5};
fw7 = Inverse[Cart7];                                     (* rows = root coordinates of omega_1..omega_7 *)
orbs7 = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
QQ = Array[Qv, 7];
(* sigma_i = S_i(Q, 1) = sum over omega in W(omega_i) of Q^(omega_i - omega): exact polynomials in Q with non-negative integer coefficients *)
sig7 = Table[Total[(Times @@ (QQ^(fw7[[i]] - #))) & /@ orbs7[[i]]], {i, 7}];

(* ---------------- the Levi form ---------------- *)
lev7 = Global`pkgGet[lr7a1 <> "/data/e7-levi.m"];
RL = lev7["R"];                                           (* R_1..R_7 in aS[1], aS[2], bS[1], bS[2], bS[3], gS, W3, Qv *)
SL = lev7["S"];
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};
baseIdx = {1, 2, 4, 5, 6, 7};                             (* S-index of each base unknown *)
baseNames = {"a1", "a2", "b3", "b2", "b1", "g"};
RW = Table[Expand[RL[[i]] /. W3 -> 1/wv], {i, 7}];         (* polynomials in wv = 1/w3 *)
RWvars = Join[baseSyms, {wv}, QQ];

(* ---------------- exact rational helpers ---------------- *)
(* rational upper bound eB of e^{-tD/2}: certified by a partial sum of the exponential series (all terms positive, so the
   partial sum is < e^{tD/2}; if it exceeds 1/eB then e^{-tD/2} < eB) *)
expPartial[x_, k_] := 1 + Sum[x^j/j!, {j, 1, k}];                 (* (no 0^0 at x = 0) *)
epCertQ[tD_, e0_] := expPartial[tD/2, 80] > 1/e0;
epZero[tD_] := Module[{e0 = Ceiling[N[Exp[-tD/2], 30] 10^6 + 1]/10^6}, If[! epCertQ[tD, e0], Print["epZero: certificate failed"]; Abort[]]; e0];
(* rigorous rational enclosure of e^x for rational x (as lr5-assmL-exact-v2.wls): for 0 <= u <= 1/2, P_K(u) <= e^u <= P_K(u) + 2 u^(K+1)/(K+1)! *)
expBounds[x_] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 40},
   While[ax/2^m > 1/2, m++];
   lo = expPartial[ax/2^m, kk]^(2^m); hi = (expPartial[ax/2^m, kk] + 2 (ax/2^m)^(kk + 1)/(kk + 1)!)^(2^m);
   If[x >= 0, {lo, hi}, {1/hi, 1/lo}]];
ups[x_] := x/(1 - x);                                     (* |log(1 + y)| <= ups(|y|) for |y| < 1 *)
rndUp[x_, d_ : 8] := If[x == 0, 0, Module[{e = Floor[Log10[N[Abs[x], 50]]]}, Ceiling[x 10^(d - 1 - e)]/10^(d - 1 - e)]];

(* ---------------- terms and majorants ---------------- *)
(* the terms of a polynomial in (baseSyms, wv, QQ): {coef, base exponents (6), k = wv-exponent, Q-exponents (7)} *)
termsOf[p_] := Module[{e = Expand[p], cr},
   If[e === 0, Return[{}]];
   If[! PolynomialQ[e, RWvars], Print["termsOf: not a polynomial in ", RWvars]; Abort[]];
   cr = CoefficientRules[e, RWvars];
   Map[{#[[2]], #[[1, 1 ;; 6]], #[[1, 7]], #[[1, 8 ;; 14]]} &, cr]];
(* majorant of P on {|u_j - 1| <= rh} x {|1/w3| <= YY}, |Q_k| = ep^(2 dd_k): sum |c| ep^(2 m.dd) (1 + rh)^|a| YY^k *)
majSym[p_] := Total[(Abs[#[[1]]] ep^(2 #[[4]] . dd7) (1 + rh)^Total[#[[2]]] YY^#[[3]]) & /@ termsOf[p]];
(* Lipschitz majorant: sum_l sup |dP/du_l| <= sum |c| ep^(2 m.dd) |a| (1 + rh)^(|a| - 1) YY^k  (|u_l| <= 1 + rh) *)
lipSym[p_] := Total[(Abs[#[[1]]] ep^(2 #[[4]] . dd7) Total[#[[2]]] (1 + rh)^(Total[#[[2]]] - 1) YY^#[[3]]) & /@ termsOf[p]];
(* majorant of a Q-polynomial *)
qMajSym[p_] := Module[{e = Expand[p], cr}, If[e === 0, 0, cr = CoefficientRules[e, QQ]; Total[(Abs[#[[2]]] ep^(2 #[[1]] . dd7)) & /@ cr]]];
(* a Laurent polynomial in one symbol x with numeric coefficients, as a list of {coefficient, exponent} (exact) *)
laurentTerms[e_, x_] := Module[{y = Expand[e], ts},
   If[y === 0, Return[{}]];
   ts = If[Head[y] === Plus, List @@ y, {y}];
   Map[Module[{k = Exponent[#, x]}, {Simplify[#/x^k], k}] &, ts]];
(* the check used for every monotonicity claim in ep: all coefficients are non-negative rationals and all exponents >= 0, so the
   function is non-decreasing in ep > 0 *)
monoEpQ[e_] := Module[{lt = laurentTerms[e, ep]}, AllTrue[lt, (Element[#[[1]], Rationals] && #[[1]] >= 0 && IntegerQ[#[[2]]] && #[[2]] >= 0) &]];
minEpExp[e_] := Module[{lt = laurentTerms[e, ep]}, If[lt === {}, Infinity, Min[lt[[All, 2]]]]];
