(* d8n-lib.wl -- E8 large radius, stage D part 1 (workflow lr8d4), agent d3-node, 16 Oct 2026.
   Shared definitions for the node chart C-+ and the base of E8: the E8 analogue of lem:E6Ilocal (a) for the node and the base, (b),
   and the node row of (c) (sec16-08-bounds.tex), with lem:E6Itails (c).  Template: the E7 agent d3-node (P/work/route2e7/lr7d4/d3-node,
   d3n-lib.wl e17f2e83); group data, orbits and the Levi form as the E8 agent c1-node (P/work/route2e8/lr8c1/c1-node, c8n-lib.wl b3ddaa0a).
   EVERYTHING HERE IS EXACT (symbolic or exact rational).  Numerical evaluation lives only in the sanity script d8n-c.wls.

   Inputs (read only, absolute paths under the project P):
     P/scripts/data/e8/e8-group-data.m          Cart, marks
     P/work/route2e8/s0/lr/data/e8-levi-1..8.m  the E8 Levi form S_i = s_i + R_i (gradeTag marks the alpha_3 grade).  PROVED: i != 3 by
                                                LR8/a1 a1-levi (full expansion); i = 3 by the Stanage task levi-S3 (P/cluster/e8-lr-c1, VERIFIED,
                                                bound to e8-levi-3.m f28d8e18 by LR8C1/post-s3).
     P/work/route2e8/lr8/a1/e8-corners.m        the corner table (05571af1)
     P/work/route2e8/lr8c1/c1-node/data/enc-Cminus.m, enc-Cplus.m   the C1 polydiscs of the node corners (consistency, B4d)

   Notation (LR8/a1).  Project labelling of E8: chain 1-2-3-4-5-6-7, node 8 on 3; trivalent node 3; arms {2,1} (cubic), {4,5,6,7} (quintic),
   {8} (quadratic).  ep = e^{-t/2}, delta = ep^2.  Along X(t) = xi + t d, d = dd8 = (2,1,1,2,1,1,1,3), marks (2,4,6,5,4,3,2,3):
   Q_k = e^{pi i marks_k/60} ep^(2 dd_k), so |Q_k| = ep^(2 dd_k) EXACTLY (|Q1| = |Q4| = ep^4, |Q2| = |Q3| = |Q5| = |Q6| = |Q7| = ep^2,
   |Q8| = ep^6); r = e^{-x_3/2} = e^{i pi/20} ep, r^2 = Q3.  Base unknowns (s_1, s_2, s_4, s_5, s_6, s_7, s_8) = (a1, a2, b4, b3, b2, b1, g) =
   (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS) <- S-index (1, 2, 4, 5, 6, 7, 8).  W3 = w3; wv = 1/w3.
   Majorant symbols: ep (e^{-t/2}), YY (an upper bound of 1/|w3|), zz (= |w3|), LL (= |lambda_C|).
   Capping: a polynomial majorant with non-negative coefficients in ep (times powers of YY or zz) is capped at the ep-exponent nCap by
   K ep^n <= (K e0^(n - nCap)) ep^nCap, valid for 0 < ep <= e0; the coefficient is rounded UP.  Used with e0 = eB >= e^{-tD/2}, so the capped
   majorant bounds the uncapped one for every t >= tD, keeps non-negative coefficients (monotone in ep) and keeps the rationals short. *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
lrData = projDir <> "/work/route2e8/s0/lr/data";
lr8a1 = projDir <> "/work/route2e8/lr8/a1";
lr8c1node = projDir <> "/work/route2e8/lr8c1/c1-node";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
sci[x_] := If[x == 0, "0", Module[{e = Floor[Log10[Abs[N[x, 30]]]]}, ToString[NumberForm[N[x/10^e, 20], {5, 3}]] <> "e" <> ToString[e]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------------- group data ---------------- *)
gd8 = Global`pkgGet[projDir <> "/scripts/data/e8/e8-group-data.m"];
Cart8 = "Cart" /. gd8; marks8 = "marks" /. gd8;
dd8 = {2, 1, 1, 2, 1, 1, 1, 3};
fw8 = Inverse[Cart8];                                     (* rows = root coordinates of omega_1..omega_8 *)
QQ = Array[Qv, 8];
levelC = 199;                                             (* the level of the node corners C-+ *)

(* Weyl orbits: VERBATIM from LR8C1 c8n-lib.wl (itself verbatim from LR8/a1's a1-lib.wl orbitRoot) *)
orbitRoot[i_] := Module[{cart = Cart8, rk = 8, hvec, lam0, pend, out = {}, h, L, sub, ch, hs, grpH, lamAll},
   hvec = Total /@ fw8;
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
   Developer`ToPackedArray[lamAll . fw8]];
orbitSizes8 = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};
orbitOf[i_] := orbitOf[i] = orbitRoot[i];

(* sigma_i = S_i(Q, 1) = sum over omega in W(omega_i) of Q^(omega_i - omega); distinct weights give distinct Q-monomials, coefficient 1.
   sigExp[i] = the exponent vectors m = omega_i - omega; sigOrd[i] = their ep-orders 2 m . dd8 *)
sigExp[i_] := sigExp[i] = Developer`ToPackedArray[ConstantArray[fw8[[i]], orbitSizes8[[i]]] - orbitOf[i]];
sigOrd[i_] := sigOrd[i] = sigExp[i] . (2 dd8);
(* the majorant of |sigma_i - 1| along the path: the TALLY of the ep-orders of the weights other than omega_i (exact integers) *)
sigTally[i_] := sigTally[i] = Module[{o = DeleteCases[sigOrd[i], 0]}, Association[Map[#[[1]] -> #[[2]] &, Tally[o]]]];
sigDevPoly[i_] := Total[KeyValueMap[#2 ep^#1 &, sigTally[i]]];
(* the exact part of sigma_i of ep-order <= nmax, as a polynomial in Qv *)
sigLow[i_, nmax_] := sigLow[i, nmax] = Total[(Times @@ (QQ^#)) & /@ Pick[sigExp[i], UnitStep[nmax - sigOrd[i]], 1]];

(* ---------------- the Levi form (agent lr; proved identities) ---------------- *)
leviDat[i_] := leviDat[i] = Module[{d = Global`pkgGet[lrData <> "/e8-levi-" <> ToString[i] <> ".m"]}, If[d["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; d];
leviS[i_] := leviDat[i]["S"];
leviS0[i_] := Coefficient[leviS[i], gradeTag, 0];                         (* the grade-0 part: s_i *)
leviR[i_] := leviR[i] = Expand[(leviS[i] - leviS0[i]) /. gradeTag -> 1];  (* R_i *)
sOfI = {aS[1], aS[2], W3, bS[4], bS[3], bS[2], bS[1], gS};
baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};
baseIdx = {1, 2, 4, 5, 6, 7, 8};                                         (* S-index of each base unknown *)
baseNames = {"a1", "a2", "b4", "b3", "b2", "b1", "g"};
RW[i_] := RW[i] = Expand[leviR[i] /. W3 -> 1/wv];                         (* polynomials in wv = 1/w3 *)
RWvars = Join[baseSyms, {wv}, QQ];                                        (* exponent positions: 1..7 base, 8 wv, 9..16 Q1..Q8 (Q3 at 11) *)
posWv = 8; posQ3 = 11;
crOf[i_] := crOf[i] = CoefficientRules[RW[i], RWvars];
crOfPoly[p_] := Module[{e = Expand[p]}, If[e === 0, {}, If[! PolynomialQ[e, RWvars], Print["crOfPoly: not a polynomial in RWvars"]; Abort[]]; CoefficientRules[e, RWvars]]];
monoOrd[e_] := e[[9 ;; 16]] . (2 dd8) - e[[posWv]];                      (* ep-order at |w3| ~ ep *)
R3g1 = Qv[3] aS[2] bS[4] gS wv;                                           (* the grade-one part of R_3 (checked in d8n-a A0) *)
R2g1 = Qv[2] Qv[3] aS[1] bS[4] gS wv;                                     (* the grade-one part of R_2 *)

(* ---------------- exact rational helpers ---------------- *)
expPartial[x_, k_] := 1 + Sum[x^j/j!, {j, 1, k}];                         (* no 0^0 at x = 0 *)
epCertQ[tD_, e0_] := expPartial[tD/2, 80] > 1/e0;                         (* all terms positive: partial sum < e^{tD/2} *)
epZero[tD_] := Module[{e0 = Ceiling[N[Exp[-tD/2], 30] 10^6 + 1]/10^6}, If[! epCertQ[tD, e0], Print["epZero: certificate failed"]; Abort[]]; e0];
(* rigorous rational enclosure of e^x for rational x: for 0 <= u <= 1/2, P_K(u) <= e^u <= P_K(u) + 2 u^(K+1)/(K+1)! *)
expBounds[x_] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 40},
   While[ax/2^m > 1/2, m++];
   lo = expPartial[ax/2^m, kk]^(2^m); hi = (expPartial[ax/2^m, kk] + 2 (ax/2^m)^(kk + 1)/(kk + 1)!)^(2^m);
   If[x >= 0, {lo, hi}, {1/hi, 1/lo}]];
ups[x_] := x/(1 - x);                                                    (* |log(1 + y)| <= ups(|y|) for |y| < 1 *)
rndUp[x_, d_ : 8] := If[x == 0, 0, Module[{e = Floor[Log10[N[Abs[x], 50]]]}, Ceiling[x 10^(d - 1 - e)]/10^(d - 1 - e)]];
rndDown[x_, d_ : 8] := If[x == 0, 0, Module[{e = Floor[Log10[N[Abs[x], 50]]]}, Floor[x 10^(d - 1 - e)]/10^(d - 1 - e)]];

(* ---------------- majorants of the Levi form ---------------- *)
(* majorant of P (CoefficientRules cr over RWvars) on {|u_j - 1| <= rhoV} x {|1/w3| <= YY}, |Q_k| = ep^(2 dd_k):
   sum |c| (1 + rhoV)^|a| ep^(2 m.dd) YY^k, collected by (ep-exponent, k) *)
majCR[cr_List, rhoV_] := If[cr === {}, 0, Module[{asc},
    asc = Merge[Map[{#[[1, 9 ;; 16]] . (2 dd8), #[[1, posWv]]} -> Abs[#[[2]]] (1 + rhoV)^Total[#[[1, 1 ;; 7]]] &, cr], Total];
    Total[KeyValueMap[#2 ep^#1[[1]] YY^#1[[2]] &, asc]]]];
(* Lipschitz majorant: sum_l sup |dP/du_l| <= sum |c| |a| (1 + rhoV)^(|a| - 1) ep^(2 m.dd) YY^k *)
lipCR[cr_List, rhoV_] := If[cr === {}, 0, Module[{asc},
    asc = Merge[Map[{#[[1, 9 ;; 16]] . (2 dd8), #[[1, posWv]]} -> Abs[#[[2]]] Total[#[[1, 1 ;; 7]]] (1 + rhoV)^(Total[#[[1, 1 ;; 7]]] - 1) &, cr], Total];
    Total[KeyValueMap[#2 ep^#1[[1]] YY^#1[[2]] &, asc]]]];
(* majorant of a polynomial in Q only *)
qMaj[p_] := Module[{e = Expand[p], cr}, If[e === 0, 0, cr = CoefficientRules[e, QQ]; Total[(Abs[#[[2]]] ep^(2 #[[1]] . dd8)) & /@ cr]]];
(* capping in ep (see the header): poly is a polynomial in ep and the variables in others, with non-negative coefficients *)
capEp[poly_, others_List, nCap_, e0_] := Module[{e = Expand[poly], cr, asc},
   If[e === 0, Return[0]];
   cr = CoefficientRules[e, Join[{ep}, others]];
   If[! AllTrue[cr[[All, 2]], (Element[#, Rationals] && # >= 0) &], Print["capEp: a coefficient is not a non-negative rational"]; Abort[]];
   asc = Merge[Map[If[#[[1, 1]] <= nCap, #[[1]] -> #[[2]], Join[{nCap}, Rest[#[[1]]]] -> #[[2]] e0^(#[[1, 1]] - nCap)] &, cr], Total];
   asc = Association[KeyValueMap[#1 -> If[#1[[1]] == nCap, rndUp[#2, 12], #2] &, asc]];
   Total[KeyValueMap[#2 (Times @@ (Join[{ep}, others]^#1)) &, asc]]];
(* product of capped majorants, capped again *)
capMul[a_, b_, others_List, nCap_, e0_] := capEp[Expand[a b], others, nCap, e0];

(* ---------------- polynomial checks ---------------- *)
laurentTerms[e_, x_] := Module[{y = Expand[e], ts},
   If[y === 0, Return[{}]];
   ts = If[Head[y] === Plus, List @@ y, {y}];
   Map[Module[{k = Exponent[#, x]}, {Simplify[#/x^k], k}] &, ts]];
(* all coefficients non-negative rationals and all ep-exponents non-negative integers: non-decreasing in ep > 0 *)
monoEpQ[e_] := Module[{lt = laurentTerms[e, ep]}, AllTrue[lt, (Element[#[[1]], Rationals] && #[[1]] >= 0 && IntegerQ[#[[2]]] && #[[2]] >= 0) &]];
minEpExp[e_] := Module[{lt = laurentTerms[e, ep]}, If[lt === {}, Infinity, Min[lt[[All, 2]]]]];
nonNegPolyQ[e_, vars_] := Module[{x = Expand[e]}, x === 0 || (PolynomialQ[x, vars] && AllTrue[CoefficientRules[x, vars][[All, 2]], (Element[#, Rationals] && # >= 0) &])];

(* ---------------- the arm maps of the node chart ---------------- *)
(* Each map is phi(v) = 1 + sum_j c_j vinv^j (vinv = 1/v), the c_j polynomials in BOUNDED SYMBOLS:
     base symbols aS[1], aS[2], bS[1..4], gS            |.| <= 1 + rho   (the base polydisc)
     inverses ia1 = 1/a1, ia2 = 1/a2, ib3 = 1/b3, ib4 = 1/b4, ig = 1/g    |.| <= 1/(1 - rho)
     W3 = w3                                            |.| = zz
     Qv[k]                                              |.| = ep^(2 dd_k)
     V2 = v2, iV2 = 1/v2, V4 = v4, iV4 = 1/v4           |.| <= 1 + tau, 1/(1 - tau) (the radius of the disc of v2, v4)
   The exact identities (d8n-a A4): with the arm variables of the Levi form,
     v2 := w2/a2 = phiV2(v2), v4 := w4/b4 = phiV4(v4), v8 := w8/g = phiV8(v8), v1 := w1/a1 = phiV1(v1), v5 := w5/b3 = phiV5(v5).
   v2: the cubic arm (w2 = a2 - Q2 w3 a1/w2 + Q1 Q2^2 w3^2/w2^2); v4: the quintic recursion (w4 = b4 - Q4 b3 y + Q4^2 Q5 b2 y^2
   - Q4^3 Q5^2 Q6 b1 y^3 + Q4^4 Q5^3 Q6^2 Q7 y^4, y = w3/w4); v8: the quadratic arm (w8 = g - Q8 w3/w8); v1: the top of the cubic arm
   (w1 = a1 - Q1 w2/w1 - Q1 Q2 w3/w2); v5: the next node of the quintic arm (w5 = e_3(f1, f2, f3)/(Q7^2 Q6), with p = Q5 w4/w5 = f4/(Q7 Q6),
   q = Q5 Q4 w3/w4 = f5/(Q7 Q6): w5 = b3 - b2 (p + q) + (b1 - Q7 Q6 (p + q)) Q6 (p^2 + p q + q^2) + Q7 Q6^2 (p + q) p q). *)
phiV2 = 1 - Qv[2] W3 aS[1] ia2^2 vinv + Qv[1] Qv[2]^2 W3^2 ia2^3 vinv^2;
phiV4 = 1 - Qv[4] bS[3] W3 ib4^2 vinv + Qv[4]^2 Qv[5] bS[2] W3^2 ib4^3 vinv^2 - Qv[4]^3 Qv[5]^2 Qv[6] bS[1] W3^3 ib4^4 vinv^3 +
   Qv[4]^4 Qv[5]^3 Qv[6]^2 Qv[7] W3^4 ib4^5 vinv^4;
phiV8 = 1 - Qv[8] W3 ig^2 vinv;
phiV1 = 1 - Qv[1] aS[2] V2 ia1^2 vinv - Qv[1] Qv[2] W3 ia1 ia2 iV2;
phiV5 = Module[{p = Qv[5] bS[4] V4 ib3 vinv, q = Qv[5] Qv[4] W3 ib4 iV4},
   Expand[1 - bS[2] ib3 (p + q) + (bS[1] - Qv[7] Qv[6] (p + q)) Qv[6] ib3 (p^2 + p q + q^2) + Qv[7] Qv[6]^2 ib3 (p + q) p q]];
(* the A1 parameters of the three bottom pairs: x = e3/e2 = beta2 v1/v2^2, x = f5/f4 = beta4 v5/v4^2, and lamEx(p8) = -beta8 *)
beta2Sym = Qv[2] W3 aS[1] ia2^2; beta4Sym = Qv[4] bS[3] W3 ib4^2; beta8Sym = Qv[8] W3 ig^2;
armSymBounds[rhoV_, t2_, t4_] := Join[Thread[{aS[1], aS[2], bS[1], bS[2], bS[3], bS[4], gS} -> 1 + rhoV], Thread[{ia1, ia2, ib3, ib4, ig} -> 1/(1 - rhoV)],
   {W3 -> zz}, Table[Qv[k] -> ep^(2 dd8[[k]]), {k, 8}], {V2 -> 1 + t2, iV2 -> 1/(1 - t2), V4 -> 1 + t4, iV4 -> 1/(1 - t4)}];
armSyms = {aS[1], aS[2], bS[1], bS[2], bS[3], bS[4], gS, ia1, ia2, ib3, ib4, ig, W3, Qv[1], Qv[2], Qv[3], Qv[4], Qv[5], Qv[6], Qv[7], Qv[8], V2, iV2, V4, iV4};
(* majorant of a polynomial in the bounded symbols: sum |c| prod (bound)^exponent *)
majBounded[p_, bnds_] := Module[{e = Expand[p], cr, bv = armSyms /. bnds},
   If[e === 0, Return[0]];
   If[! PolynomialQ[e, armSyms], Print["majBounded: not a polynomial in the bounded symbols: ", Short[e, 3]]; Abort[]];
   cr = CoefficientRules[e, armSyms];
   Expand[Total[(Abs[#[[2]]] Times @@ (bv^#[[1]])) & /@ cr]]];
(* the coefficient bounds {C_0, C_1, ..} of phi - 1 = sum_j c_j vinv^j *)
armCoefBounds[phi_, bnds_] := Module[{e = Expand[phi - 1], jmax},
   jmax = Exponent[e, vinv];
   Table[majBounded[Coefficient[e, vinv, j], bnds], {j, 0, jmax}]];
(* on |v - 1| <= ta: |phi(v) - 1| <= sum_j C_j/(1 - ta)^j and |phi'(v)| <= sum_j j C_j/(1 - ta)^(j + 1) *)
imgG[cf_List, ta_] := Sum[cf[[j + 1]]/(1 - ta)^j, {j, 0, Length[cf] - 1}];
lipG[cf_List, ta_] := Sum[j cf[[j + 1]]/(1 - ta)^(j + 1), {j, 1, Length[cf] - 1}];

(* ---------------- the corner table ---------------- *)
corn8 = Global`pkgGet[lr8a1 <> "/e8-corners.m"];
cornC = corn8["corners"];

(* ---------------- provenance: the frozen code of this run ---------------- *)
Print["  code: d8n-lib.wl ", sha[myDir <> "d8n-lib.wl"], ";  ", FileNameTake[First[$ScriptCommandLine]], " ", sha[First[$ScriptCommandLine]]];
