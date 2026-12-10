(* c1n-lib.wl -- E7 large radius, stage C1 (workflow 2), agent c1-node, 7 Oct 2026.
   Shared definitions for the CERTIFIED enclosures of the two node corners C- (label 4) and C+ (label 1): the E7 analogue of
   Steps 2-4 of the proof of lem:E6Iencl (sec16-09-combinatorics.tex) and of asym-lib.wl / asym-b.wls (E6, work/route2/lr4/asym).
   EVERYTHING HERE IS EXACT (symbolic or exact rational).  Numerical evaluation lives only in c1n-c.wls (sanity, not part of the proof).

   Inputs (read only, absolute paths under the project):
     scripts/data/e7/e7-group-data.m          Cart, marks
     scripts/data/e7/e7-orbits.m              the seven orbits W(omega_i) in root coordinates
     work/route2e7/lr7/a1/data/e7-levi.m      the E7 Levi form S_i = s_i + R_i (machine-verified by LR7/a1, e7lr-levi.wls)
     work/route2e7/lr7/a1/e7-corners.m        the corner table (c_p, lambda*_p, level, phase, g_p, labels)

   Notation.  ep = s = e^{-t/2}.  Along X(t) = xi + t d: Q_k = e^{2 pi i marks_k/48} ep^(2 dd_k), dd = (1,1,1,2,3,4,5), so |Q_k| = ep^(2 dd_k);
   r = e^{-x_3/2} = e^{i pi/12} ep, r^2 = Q_3.  Base unknowns (s_1, s_2, s_4, s_5, s_6, s_7) = (a1, a2, b3, b2, b1, g) =
   (aS[1], aS[2], bS[3], bS[2], bS[1], gS) <- S-index (1, 2, 4, 5, 6, 7).  W3 = w_3.

   Majorant arithmetic (as asym-lib.wl).  An "ep-poly" is an Association n -> K (K >= 0 exact rational, n an integer) standing for the
   function sum_n K ep^n.  A bound "|X| <= P" is claimed for EVERY ep in (0, ep0].  Since all K >= 0, P(ep)/ep^m (m <= min n) is
   non-decreasing in ep, so P(ep) <= epBound[P, m] ep^m with epBound[P, m] := sum_n K_n ep0^(n - m), for all 0 < ep <= ep0.
   Graded Taylor models (GTM) {P, R}: P an exact polynomial in graded symbols (every monomial of order <= nmax; order = the ep-exponent
   of its bound), R an ep-poly bounding the discarded part.  Products keep the monomials of order <= nmax and move the rest (with its
   majorant) into R.  The low-order part is therefore EXACT, and cancellations in it are exact. *)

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
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};
baseIdx = {1, 2, 4, 5, 6, 7};                             (* S-index of each base unknown *)
baseNames = {"a1", "a2", "b3", "b2", "b1", "g"};
RW = Table[Expand[RL[[i]] /. W3 -> 1/wv], {i, 7}];         (* polynomials in wv = 1/w3 *)
RWvars = Join[baseSyms, {wv}, QQ];

(* ---------------- ep-polys ---------------- *)
epClean[a_Association] := Select[a, # =!= 0 &];
epAdd[a_Association, b_Association] := epClean[Merge[{a, b}, Total]];
epAdd[a_Association, b_Association, c__Association] := epAdd[epAdd[a, b], c];
epMul[a_Association, b_Association] := If[Length[a] == 0 || Length[b] == 0, <||>,
   epClean[Merge[Flatten[Table[(ka + kb) -> a[ka] b[kb], {ka, Keys[a]}, {kb, Keys[b]}]], Total]]];
epScale[a_Association, c_] := epClean[Map[c # &, a]];
epMin[a_Association] := If[Length[a] == 0, Infinity, Min[Keys[a]]];
epAt[a_Association, e_] := Total[KeyValueMap[#2 e^#1 &, a]];
epBound[a_Association, m_, e0_] := Which[Length[a] == 0, 0, Min[Keys[a]] < m, $Failed, True, Total[KeyValueMap[#2 e0^(#1 - m) &, a]]];
epCheck[a_Association] := AllTrue[Values[a], (Element[#, Rationals] && # >= 0) &] && AllTrue[Keys[a], IntegerQ];
epOfRad[{K_, n_}] := <|n -> K|>;
epPoly[a_Association, x_] := Total[KeyValueMap[#2 x^#1 &, a]];

(* ---------------- majorants of polynomials in bounded symbols ---------------- *)
(* bnd = list of {symbol, K, n}: |symbol| <= K ep^n.  Returns the ep-poly sum |c| prod K^e ep^(e.n). *)
majRules[cr_List, bnd_List] := If[cr === {}, <||>, epClean[Merge[Map[(#[[1]] . bnd[[All, 3]]) -> Abs[#[[2]]] Times @@ (bnd[[All, 2]]^#[[1]]) &, cr], Total]]];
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
gtmAdd[{p1_, r1_}, {p2_, r2_}] := {Expand[p1 + p2], epAdd[r1, r2]};
gtmAdd[a_, b_, c__] := gtmAdd[gtmAdd[a, b], c];
gtmNeg[{p_, r_}] := {-p, r};
gtmScal[{p_, r_}, c_] := {Expand[c p], epScale[r, Abs[c]]};
gtmMul[{p1_, r1_}, {p2_, r2_}, gs_, nmax_] := Module[{sp = gtmSplit[p1 p2, gs, nmax], m1 = majPoly[p1, gs], m2 = majPoly[p2, gs]},
   {sp[[1]], epAdd[sp[[2]], epMul[r1, m2], epMul[m1, r2], epMul[r1, r2]]}];
gtmMulL[l_List, gs_, nmax_] := Fold[gtmMul[#1, #2, gs, nmax] &, First[l], Rest[l]];
gtmPow[a_, k_Integer?Positive, gs_, nmax_] := gtmMulL[ConstantArray[a, k], gs, nmax];
gtmBound[{p_, r_}, gs_] := epAdd[majPoly[p, gs], r];

(* ---------------- rational upper bounds for e^{-t0/2} ---------------- *)
(* ep0 rational with e^{-t0/2} < ep0, certified by a partial sum of the exponential series (all terms positive):
   sum_{k<=60} (t0/2)^k/k! < e^{t0/2}, so  sum > 1/ep0  implies  e^{-t0/2} < ep0. *)
epZero[t0_] := Module[{e0 = Ceiling[N[Exp[-t0/2], 30] 10^6 + 1]/10^6, ps},
   ps = Sum[(t0/2)^k/k!, {k, 0, 60}];
   If[! (ps > 1/e0), Print["epZero: certificate failed"]; Abort[]];
   e0];
epZeroCert[t0_, e0_] := Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/e0;

(* ---------------- the corner table (LR7/a1) ---------------- *)
corn7 = Global`pkgGet[lr7a1 <> "/e7-corners.m"];
cornC = corn7["corners"];
