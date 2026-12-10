(* c1a3-lib.wl -- agent c1-a3 (E7 large radius, stage C1, workflow 2, 7 Oct 2026): the A3 corner p6 (label 1').  Shared definitions.
   EVERYTHING HERE IS EXACT (symbolic or exact rational).  Numerics live only in c1a3-c.wls (sanity, not part of the proof).

   Inputs (read only):
     LR7/a1/data/e7-levi.m           the E7 Levi form: S_i = s_i + R_i, (s_1..s_7) = (a1, a2, w3, b3, b2, b1, g)   [LR7/a1 REPORT (a)]
     PROJECT/scripts/data/e7/e7-group-data.m, e7-orbits.m   Cartan matrix, marks, the seven fundamental W-orbits (root coordinates)
   Conventions (LR7/a1 REPORT section 0): x_k = <alpha_k, X>, Q_k = e^{-x_k}, along X(t) = xi + t d: Q_k = e^{2 pi i marks_k/48} s^{2 dd_k},
   s = e^{-t/2}, marks = (2,3,4,3,2,1,2), dd = (1,1,1,2,3,4,5).  Base unknowns (a1, a2, b3, b2, b1, g) <- (S_1, S_2, S_4, S_5, S_6, S_7);
   Uu := 1/w3.  At p6: M_p = Q4 Q5^2 Q6^3, lambda = Lambda/kappa_p = M_p lambda_C, kappa_p = e^{<varpi_p, X>}, varpi_p = 4 omega_6.

   Majorant arithmetic (as E6's asym-lib.wl).  An "s-poly" is an Association n -> K (K >= 0 exact rational) standing for sum_n K s^n.  A bound
   |X| <= P (P an s-poly) is claimed for EVERY s in (0, s0].  Since all K >= 0, P(s)/s^m (m <= min n) is non-decreasing in s, so
     P(s) <= sBound[P, m] s^m,  sBound[P, m] := sum_n K_n s0^(n - m),   for all 0 < s <= s0.
   Graded Taylor models (GTM): {P, R}: P an exact polynomial in graded symbols (every monomial of order <= nmax; the order of a monomial is the
   s-exponent of its bound), R an s-poly bounding the discarded part.  Products keep the monomials of order <= nmax exactly and move the rest
   (with its majorant) into R; so the low-order part is EXACT and cancellations in it are exact. *)

$HistoryLength = 0;
c1Dir = Module[{f = If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0, First[$ScriptCommandLine], $InputFileName]},
   StringReplace[StringReplace[DirectoryName[ExpandFileName[f]], "\\" -> "/"], RegularExpression["/+$"] -> ""]];
projDir = Global`pkgVProj;
lr7Dir = projDir <> "/work/route2e7/lr7";

(* ---------- checks ---------- *)
aPass = 0; aFail = 0; aCtrl = 0; aCtrlSeen = 0;
achk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, aPass++, aFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
actrl[l_, detected_] := Module[{ok = TrueQ[detected]}, aCtrl++; If[ok, aCtrlSeen++; aPass++, aFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
aT0 = AbsoluteTime[];
atm[] := "   [" <> ToString[Round[AbsoluteTime[] - aT0, 0.1]] <> " s]";
asec[s_] := (Print[""]; Print["=== ", s, atm[]]);
sci[x_] := If[x == 0, "0", ToString[ScientificForm[N[x, 20], 4, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
aSummaryExit[] := (asec["SUMMARY"];
   Print["  checks: ", aPass, " passed, ", aFail, " failed;  controls: ", aCtrlSeen, " of ", aCtrl, " detected;  run time ", Round[AbsoluteTime[] - aT0, 0.1], " s"];
   If[aFail == 0 && aCtrlSeen == aCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------- group data ---------- *)
gd7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
Cart = "Cart" /. gd7; marks = "marks" /. gd7;
fw = Inverse[Cart];                                   (* rows: the fundamental weights in root coordinates *)
orbs = Sort /@ ("orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"]);
ddE = {1, 1, 1, 2, 3, 4, 5};
QA = Array[Qv, 7];
Qbnd = Table[{Qv[k], 1, 2 ddE[[k]]}, {k, 7}];        (* |Q_k| = s^(2 dd_k) along the path *)

(* ---------- the Levi form (LR7/a1) ---------- *)
lev = Global`pkgGet[lr7Dir <> "/a1/data/e7-levi.m"];
baseIdx = {1, 2, 4, 5, 6, 7};
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};   (* A1, A2, B3, B2, B1, G *)
Rpoly = Table[Expand[lev["R"][[i]] /. W3 -> 1/Uu], {i, 7}];    (* polynomials in (base, Uu = 1/w3, Q) *)
sig = Table[Total[(Times @@ (QA^(fw[[i]] - #))) & /@ orbs[[i]]], {i, 7}];   (* sigma_i = S_i(Q, w = 1), exact *)

(* ---------- the corner p6 ---------- *)
varpiP6 = {4, 8, 12, 10, 8, 6, 6};                   (* = 4 omega_6 in root coordinates (LR7/a1 e7-corners.m) *)
MpExp = {0, 0, 0, 1, 2, 3, 0};                        (* varpi_p - omega_3 *)
Mp = Qv[4] Qv[5]^2 Qv[6]^3;
lamStarP6 = -27/256;
cP6 = -4 Qv[6]/3;
gP6 = 7;
levelP6 = 122; phaseP6 = -6 Pi;
(* the quartic arm in normalised form: P(v) = v^4 - v^3 + al2 v^2 - al3 v + bf, al2 = Q6 b2/b1^2, al3 = Q6^2 Q5 b3/b1^3, bf = Q6^3 Q5^2 Q4 w3/b1^4 *)
Pq[v_, a2_, a3_, b_] := v^4 - v^3 + a2 v^2 - a3 v + b;
dPq[v_, a2_, a3_] := 4 v^3 - 3 v^2 + 2 a2 v - a3;
(* the corner numerator: with T3 := M_p (sigma_3 - R_3), dv := v - 3/4, the value at a fixed point of the wall map is
   lambda = T3 - B1^4 bfv(v), and, using P'(v) = 0, B1^4 bfv(v) = (27/256) B1^4 - (9/16) Q6 B2 B1^2 + (3/4) Q6^2 Q5 B3 B1 + B1^4 dv^2 (9/8 + 4 dv + 3 dv^2)
   + Q6 B2 B1^2 dv^2.  numP6[lamS, c] = (lambda - lamS (1 + c))/lamS, so (1 + c)(rho - 1) = numP6[lambda*, c] at a fixed point (c1a3-a.wls A6). *)
lamAtFixP6 = T3 - ((27/256) bS[1]^4 - (9/16) Qv[6] bS[2] bS[1]^2 + (3/4) Qv[6]^2 Qv[5] bS[3] bS[1] + bS[1]^4 dv^2 (9/8 + 4 dv + 3 dv^2) + Qv[6] bS[2] bS[1]^2 dv^2);
numP6[lamS_, cc_] := Expand[(lamAtFixP6 - lamS (1 + cc))/lamS];
Iinv[{a_, b_, c_, d_, e_}] := 12 a e - 3 b d + c^2;
Jinv[{a_, b_, c_, d_, e_}] := 72 a c e + 9 b c d - 27 a d^2 - 27 e b^2 - 2 c^3;

(* ---------- s-polys ---------- *)
epAdd[a_Association, b_Association] := Merge[{a, b}, Total];
epAdd[a_Association, b_Association, c__Association] := epAdd[epAdd[a, b], c];
epMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]];
epScale[a_Association, c_] := Map[c # &, a];
epMono[K_, n_] := <|n -> K|>;
epMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
epAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
epBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
epCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];

(* ---------- majorants of polynomials in bounded symbols ---------- *)
(* bnd = list of {symbol, K, n}: |symbol| <= K s^n.  Returns the s-poly sum |c| prod K^e s^(e.n). *)
majRules[cr_List, bnd_List] := If[cr === {}, <||>, Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total]];
majPoly[p_, bnd_List] := Module[{vars = bnd[[All, 1]], e = Expand[p], cr},
   If[e === 0, Return[<||>]];
   If[! PolynomialQ[e, vars], Print["majPoly: NOT a polynomial in the bounded symbols ", vars, ": ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["majPoly: non-rational coefficient: ", Short[Select[cr[[All, 2]], ! Element[#, Rationals] &], 3]]; Abort[]];
   majRules[cr, bnd]];

(* ---------- graded Taylor models ---------- *)
gtmSplit[p_, gs_List, nmax_] := Module[{e = Expand[p], vars = gs[[All, 1]], cr, lo, hi},
   If[e === 0, Return[{0, <||>}]];
   If[! PolynomialQ[e, vars], Print["gtmSplit: NOT a polynomial in the graded symbols: ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, vars];
   If[! AllTrue[cr[[All, 2]], (NumericQ[#] && Element[#, Rationals]) &], Print["gtmSplit: non-rational coefficient"]; Abort[]];
   lo = Select[cr, #[[1]] . gs[[All, 3]] <= nmax &]; hi = Select[cr, #[[1]] . gs[[All, 3]] > nmax &];
   {If[lo === {}, 0, FromCoefficientRules[lo, vars]], majRules[hi, gs]}];
gtm[p_, gs_, nmax_] := gtmSplit[p, gs, nmax];
gtmAdd[{p1_, r1_}, {p2_, r2_}] := {Expand[p1 + p2], epAdd[r1, r2]};
gtmAdd[a_, b_, c__] := gtmAdd[gtmAdd[a, b], c];
gtmNeg[{p_, r_}] := {-p, r};
gtmScal[{p_, r_}, c_] := {Expand[c p], epScale[r, Abs[c]]};
gtmMul[{p1_, r1_}, {p2_, r2_}, gs_, nmax_] := Module[{s = gtmSplit[p1 p2, gs, nmax], m1 = majPoly[p1, gs], m2 = majPoly[p2, gs]},
   {s[[1]], epAdd[s[[2]], epMul[r1, m2], epMul[m1, r2], epMul[r1, r2]]}];
gtmMulL[l_List, gs_, nmax_] := Fold[gtmMul[#1, #2, gs, nmax] &, First[l], Rest[l]];
gtmPow[a_, k_Integer?Positive, gs_, nmax_] := gtmMulL[ConstantArray[a, k], gs, nmax];
gtmBound[{p_, r_}, gs_] := epAdd[majPoly[p, gs], r];

(* ---------- a rational upper bound of e^{-t0/2} ---------- *)
(* s0 rational with e^{-t0/2} < s0, certified by a partial sum of the exponential series: sum_{k<=60} (t0/2)^k/k! > 1/s0 (all terms positive,
   so e^{t0/2} > the partial sum > 1/s0).  The rounding (to 10^-6, upwards plus 10^-6) uses a float only to PROPOSE s0; the certificate is exact. *)
epZero[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6, ps},
   ps = Sum[(t0/2)^k/k!, {k, 0, 60}];
   If[! (ps > 1/e0), Print["epZero: certificate failed"]; Abort[]];
   e0];
