(* vr8-lib.wl -- agent v-rev3 (E8 large radius, workflow lr8c23, stage C4): library of the THIRD certification of C3.
   Written from scratch for this review; it shares no code with c3-one (s8-lib.wl), c3-two (st8-lib.wl) or v-ver (vv-*.wls).
   - Arithmetic: real intervals {lo, hi} with exact rational end points, rounded OUTWARD to the dyadic grid 2^-180 after every
     operation (vDn / vUp); complex rectangles {re, im}.  No floating-point number enters a decision.
   - Constants (own series, explicit remainders):
       pi    = 4 (44 atan(1/57) + 7 atan(1/239) - 12 atan(1/682) + 24 atan(1/12943))  (Stormer 1896; the Gaussian-integer identity is
               checked EXACTLY by the driver; alternating series brackets);
       log 2, log 3, log 5 by the four-term arcoth formulas in 1/251, 1/449, 1/4801, 1/8749 (each identity checked EXACTLY as a
               rational identity prod ((n+1)/(n-1))^c = 4, 9, 25 by the driver; positive series with geometric tails);
       w = e^{i pi/60} by the Taylor series of cos and sin at the interval pi/60 with the Lagrange remainder, and e^{i pi k/60} = w^k;
       e^{x} (x >= 0 rational) = (e^{x/2^m})^(2^m), e^{y} (0 <= y <= 1/16) by Taylor with remainder 2 y^26/26!; s = 1/e^{t/2}.
   - Positions (t >= 5; from the C1 file of record, checked by the driver): ell_b = L_b t + l_b + i pi y_b + d_b, d_b = psi_b + theta_b,
     psi_b = Log(1 + c_b(s)) (+ 2 Log(1 +- r) at C+-), |theta_b| <= E_b(s) (C1's polynomial, non-negative coefficients).
     psi enclosed by z G(z), G(z) = Log(1 + z)/z = sum_j (-z)^j/(j + 1) + R, |R| <= rho^(K+1)/((K+2)(1 - rho)), rho >= |z| (L1 bound).
     For the two C labels also d_b/s (needed for the margins that vanish at leading order).
   - A position difference X = x1 t + X0, x1 rational, X0 = (lv . (log 2, log 3, log 5)) + i pi py + (sum_b dr_b Re d_b) + i (sum_b di_b Im d_b).
     X is "pure" when x1 = 0, lv = 0, py = 0 (then X = s Xh, Xh = sum_b dr_b (d_b/s), only C labels allowed).
   - A margin M (Re/Im of X, Re/Im of X conj Y, or sR Re X - sI Im X) is written EXACTLY as s^m (K_2 t^2 + K_1 t + K_0), m in {0, 1},
     K_2 rational, K_1, K_0 enclosed (by inclusion over the piece); p = the top degree with a structurally non-zero coefficient.
     Then sg M/(t^p s^m) = sum_{j <= p} sg K_j u^(p - j), u = 1/t in [1/tb, 1/ta] (tail: [0, 1/T]), is bounded below by the EXACT minimum
     over u of the polynomial with the lower end points of sg K_j (u^(p-j) >= 0): a certified lower bound for every t of the piece. *)

(* ---------------- outward rounding, real intervals ---------------- *)
vPrec = 180; vScale = 2^vPrec;
vDn[x_] := Floor[x vScale]/vScale;
vUp[x_] := Ceiling[x vScale]/vScale;
iPt[x_] := {x, x};
iAdd[{a_, b_}, {c_, d_}] := {vDn[a + c], vUp[b + d]};
iSub[{a_, b_}, {c_, d_}] := {vDn[a - d], vUp[b - c]};
iNeg[{a_, b_}] := {-b, -a};
iMul[{a_, b_}, {c_, d_}] := Module[{pp = {a c, a d, b c, b d}}, {vDn[Min[pp]], vUp[Max[pp]]}];
iScal[k_, {a_, b_}] := If[k >= 0, {vDn[k a], vUp[k b]}, {vDn[k b], vUp[k a]}];
iSym[e_] := {-vUp[e], vUp[e]};
iAbsUp[{a_, b_}] := Max[Abs[a], Abs[b]];
iSum[l_List] := Fold[iAdd, {0, 0}, l];
(* ---------------- complex rectangles {re, im} ---------------- *)
cPt[re_, im_] := {iPt[re], iPt[im]};
cAdd[{a_, b_}, {c_, d_}] := {iAdd[a, c], iAdd[b, d]};
cSub[{a_, b_}, {c_, d_}] := {iSub[a, c], iSub[b, d]};
cNeg[{a_, b_}] := {iNeg[a], iNeg[b]};
cConj[{a_, b_}] := {a, iNeg[b]};
cMul[{a_, b_}, {c_, d_}] := {iSub[iMul[a, c], iMul[b, d]], iAdd[iMul[a, d], iMul[b, c]]};
cScal[k_, {a_, b_}] := {iScal[k, a], iScal[k, b]};
cRealMul[x_, {a_, b_}] := {iMul[x, a], iMul[x, b]};       (* real interval times complex rectangle *)
cAbsUp[{a_, b_}] := vUp[iAbsUp[a] + iAbsUp[b]];             (* |z| <= |Re z| + |Im z| *)
cSum[l_List] := Fold[cAdd, cPt[0, 0], l];
cDisc[e_] := {iSym[e], iSym[e]};                            (* contains the closed disc of radius e *)

(* ---------------- constants ---------------- *)
(* atan(1/n): alternating series sum (-1)^k/((2k+1) n^(2k+1)); with K = 2M+1 terms after the first it is a lower bound, with 2M an upper *)
atanBr[n_Integer, mm_Integer] := Module[{tt = Table[(-1)^k/((2 k + 1) n^(2 k + 1)), {k, 0, 2 mm + 1}]}, {Total[tt], Total[Most[tt]]}];
(* arcoth(n) = atanh(1/n): positive series, tail <= next term/(1 - 1/n^2) *)
acothBr[n_Integer, kk_Integer] := Module[{sm = Sum[1/((2 k + 1) n^(2 k + 1)), {k, 0, kk}]}, {sm, sm + (1/((2 kk + 3) n^(2 kk + 3)))/(1 - 1/n^2)}];
linBr[coefs_List, brs_List] := {Total[MapThread[If[#1 >= 0, #1 #2[[1]], #1 #2[[2]]] &, {coefs, brs}]],
    Total[MapThread[If[#1 >= 0, #1 #2[[2]], #1 #2[[1]]] &, {coefs, brs}]]};
stormerN = {57, 239, 682, 12943}; stormerC = {44, 7, -12, 24};
piBr = Module[{brs = {atanBr[57, 30], atanBr[239, 15], atanBr[682, 12], atanBr[12943, 8]}}, 4 linBr[stormerC, brs]];
vPi = {vDn[piBr[[1]]], vUp[piBr[[2]]]};
logN = {251, 449, 4801, 8749};
logC = <|2 -> {144, 54, -38, 62}, 3 -> {228, 86, -60, 98}, 5 -> {334, 126, -88, 144}|>;
logBr[p_] := Module[{brs = {acothBr[251, 40], acothBr[449, 36], acothBr[4801, 26], acothBr[8749, 24]}}, linBr[logC[p], brs]];
vLog = AssociationMap[{vDn[logBr[#][[1]]], vUp[logBr[#][[2]]]} &, {2, 3, 5}];
(* e^{i pi/60}: Taylor of cos, sin at the interval x = pi/60 (x^k monotone for x > 0), remainder x^(n+1)/(n+1)! *)
vW = Module[{x = {vDn[vPi[[1]]/60], vUp[vPi[[2]]/60]}, kmax = 30, co, si, rem},
   co = iSum[Table[iScal[(-1)^k/(2 k)!, {vDn[x[[1]]^(2 k)], vUp[x[[2]]^(2 k)]}], {k, 0, kmax}]];
   si = iSum[Table[iScal[(-1)^k/(2 k + 1)!, {vDn[x[[1]]^(2 k + 1)], vUp[x[[2]]^(2 k + 1)]}], {k, 0, kmax}]];
   rem = vUp[x[[2]]^(2 kmax + 2)/(2 kmax + 2)!];
   {iAdd[co, iSym[rem]], iAdd[si, iSym[rem]]}];
vPhTab = Module[{tab = {cPt[1, 0]}}, Do[AppendTo[tab, cMul[Last[tab], vW]], {k, 1, 119}]; tab];
vPh[q_] := Module[{m = 60 q}, If[! IntegerQ[m], Abort[]]; vPhTab[[Mod[m, 120] + 1]]];   (* e^{i pi q}, q in Z/60 *)
(* e^x for rational x >= 0, and s = e^{-t/2} *)
vExp[x_] := vExp[x] = Module[{m = 0, y, sm, lo, hi},
    If[! (x >= 0), Abort[]];
    While[x/2^m > 1/16, m++];
    y = x/2^m; sm = Sum[y^k/k!, {k, 0, 25}];
    lo = vDn[sm]; hi = vUp[sm + 2 y^26/26!];
    Do[lo = vDn[lo^2]; hi = vUp[hi^2], {m}]; {lo, hi}];
vS[tt_] := Module[{e = vExp[tt/2]}, {vDn[1/e[[2]]], vUp[1/e[[1]]]}];

(* ---------------- the C1 data, read and turned into my own representation ---------------- *)
(* vSetup[c1, Nlift] builds: vLab (tracker labels), vL, vLv (log vectors), vY (y_b), vCoef (psi polynomial terms {a, q, e}: a e^{i pi q} s^e),
   vCsign (+1 at C+, -1 at C-, 0 else), vEpoly (coefficient rules {e -> coef}), and the exact checks of the reading are made by the driver. *)
vSym[name_String] := Symbol["Global`" <> name];
vTerms[poly_] := Module[{sv = vSym["s"], ex = Expand[poly], tl},
   tl = If[Head[ex] === Plus, List @@ ex, {ex}];
   Map[Function[tm, Module[{e = Exponent[tm, sv], rest, q, a},
      rest = Together[tm/sv^e];
      a = Abs[rest]; q = Arg[rest]/Pi;
      If[! (FreeQ[rest, sv] && Element[a, Rationals] && a > 0 && Element[q, Rationals] && IntegerQ[60 q] && RootReduce[a Exp[I Pi q] - rest] === 0), Abort[]];
      {a, q, e}]], tl]];
logVec[x_?Positive] := Module[{fi = FactorInteger[Numerator[x]], fd = FactorInteger[Denominator[x]], v = <|2 -> 0, 3 -> 0, 5 -> 0|>},
   Do[If[f[[1]] > 1, If[! KeyExistsQ[v, f[[1]]], Abort[]]; v[f[[1]]] += f[[2]]], {f, fi}];
   Do[If[f[[1]] > 1, If[! KeyExistsQ[v, f[[1]]], Abort[]]; v[f[[1]]] -= f[[2]]], {f, fd}];
   {v[2], v[3], v[5]}];

(* ---------------- per-box deviation data ---------------- *)
(* z(sI) for the terms {a, q, e} (e >= 0), on the s-interval {sLo, sHi} with 0 <= sLo <= sHi *)
powIv[{lo_, hi_}, e_Integer] := If[e == 0, {1, 1}, If[e < 0 || lo < 0, Abort[], {vDn[lo^e], vUp[hi^e]}]];
zRect[terms_, sI_, shift_: 0] := cSum[Map[Function[tm, cRealMul[powIv[sI, tm[[3]] - shift], cScal[tm[[1]], vPh[tm[[2]]]]]], terms]];
gRect[z_] := Module[{rho = cAbsUp[z], kk, acc, pw},
   If[! (rho < 1/2), Abort[]];
   kk = Max[8, Ceiling[(vPrec + 8)/Max[1, -Log2[N[rho]]]]];
   acc = cPt[0, 0]; pw = cPt[1, 0];
   Do[acc = cAdd[acc, cScal[1/(j + 1), pw]]; pw = cMul[pw, cNeg[z]], {j, 0, kk}];
   cAdd[acc, cDisc[rho^(kk + 1)/((kk + 2) (1 - rho))]]];
(* the box: <|sI, uI, dev (9 rectangles of d_b), devH (d_b/s for the C labels; Missing otherwise)|> *)
vBox[ta_, tb_, opts_: <||>] := Module[{sI, uI, dev, devH, psiOff = TrueQ[opts["psiOff"]], conjR = TrueQ[opts["conjR"]], efac = Lookup[opts, "Efac", 1]},
   sI = If[tb === Infinity, {0, vS[ta][[2]]}, {vS[tb][[1]], vS[ta][[2]]}];
   uI = If[tb === Infinity, {0, 1/ta}, {1/tb, 1/ta}];
   dev = Table[Module[{zc = zRect[vCoef[[j]], sI], ps, eU},
       ps = cMul[zc, gRect[zc]];
       If[vCsign[[j]] != 0, Module[{rr = cRealMul[sI, vPh[If[conjR, -1/20, 1/20]]]},
          ps = cAdd[ps, cScal[2, cMul[cScal[vCsign[[j]], rr], gRect[cScal[vCsign[[j]], rr]]]]]]];
       If[psiOff, ps = cPt[0, 0]];
       eU = vUp[efac Total[KeyValueMap[#2 sI[[2]]^#1 &, vEpoly[[j]]]]];
       cAdd[ps, cDisc[eU]]], {j, 9}];
   devH = Table[If[vCsign[[j]] == 0, Missing["not a C label"], Module[{zc = zRect[vCoef[[j]], sI], zh = zRect[vCoef[[j]], sI, 1], ps, eH, rr},
        rr = cRealMul[sI, vPh[If[conjR, -1/20, 1/20]]];
        ps = cMul[zh, gRect[zc]];
        ps = cAdd[ps, cScal[2 vCsign[[j]], cMul[vPh[If[conjR, -1/20, 1/20]], gRect[cScal[vCsign[[j]], rr]]]]];
        If[psiOff, ps = cPt[0, 0]];
        eH = vUp[efac Total[KeyValueMap[#2 sI[[2]]^(#1 - 1) &, vEpoly[[j]]]]];
        cAdd[ps, cDisc[eH]]]], {j, 9}];
   <|"ta" -> ta, "tb" -> tb, "sI" -> sI, "uI" -> uI, "dev" -> dev, "devH" -> devH|>];

(* ---------------- position differences ("lin") ---------------- *)
unitV[j_] := ReplacePart[ConstantArray[0, 9], j -> 1];
posLin[{j_Integer, n_Integer}] := <|"x1" -> vL[[j]], "lv" -> vLv[[j]], "py" -> vY[[j]] + 2 n, "dr" -> unitV[j], "di" -> unitV[j]|>;
posLin[{"far", k0_Integer}] := <|"x1" -> vL[[2]], "lv" -> vLv[[2]] + {1, 0, 2}, "py" -> k0, "dr" -> unitV[2], "di" -> ConstantArray[0, 9]|>;
linSub[a_, b_] := <|"x1" -> a["x1"] - b["x1"], "lv" -> a["lv"] - b["lv"], "py" -> a["py"] - b["py"], "dr" -> a["dr"] - b["dr"], "di" -> a["di"] - b["di"]|>;
linScal[k_, a_] := <|"x1" -> k a["x1"], "lv" -> k a["lv"], "py" -> k a["py"], "dr" -> k a["dr"], "di" -> k a["di"]|>;
linConst2pi = <|"x1" -> 0, "lv" -> {0, 0, 0}, "py" -> 2, "dr" -> ConstantArray[0, 9], "di" -> ConstantArray[0, 9]|>;
pureQ[x_] := x["x1"] == 0 && x["lv"] === {0, 0, 0} && x["py"] == 0;
encX0[x_, bx_] := Module[{re, im},
   re = iSum[Join[MapThread[iScal[#1, #2] &, {x["lv"], {vLog[2], vLog[3], vLog[5]}}], Table[iScal[x["dr"][[j]], bx["dev"][[j, 1]]], {j, 9}]]];
   im = iSum[Join[{iScal[x["py"], vPi]}, Table[iScal[x["di"][[j]], bx["dev"][[j, 2]]], {j, 9}]]];
   {re, im}];
encXh[x_, bx_] := Module[{},
   If[! (pureQ[x] && x["dr"] === x["di"] && AllTrue[Range[9], x["dr"][[#]] == 0 || vCsign[[#]] != 0 &]), Abort[]];
   cSum[Table[If[x["dr"][[j]] == 0, cPt[0, 0], cScal[x["dr"][[j]], bx["devH"][[j]]]], {j, 9}]]];

(* ---------------- margins: {K2 (exact), K1 (interval), K0 (interval), p, m} ---------------- *)
(* types: {"Re", X}, {"Im", X}, {"ReP", X, Y} = Re[X conj Y], {"ImP", X, Y} = Im[X conj Y], {"V", X, sR, sI} = sR Re X - sI Im X *)
coefs[{"Re", x_}, bx_] := If[x["x1"] == 0 && x["lv"] === {0, 0, 0},
   (* real part vanishes at leading order: Re X = s Re Xh *)
   Module[{xh = encXh[<|x, "py" -> 0, "di" -> x["dr"]|>, bx]}, {0, {0, 0}, xh[[1]], 0, 1}],
   {0, iPt[x["x1"]], encX0[x, bx][[1]], If[x["x1"] != 0, 1, 0], 0}];
coefs[{"Im", x_}, bx_] := If[x["py"] == 0,
   Module[{xh = encXh[<|x, "x1" -> 0, "lv" -> {0, 0, 0}, "dr" -> x["di"]|>, bx]}, {0, {0, 0}, xh[[2]], 0, 1}],
   {0, {0, 0}, encX0[x, bx][[2]], 0, 0}];
coefs[{"ImP", x_, y_}, bx_] := Which[
   pureQ[x], Module[{xh = encXh[x, bx], y0 = encX0[y, bx]}, {0, iScal[y["x1"], xh[[2]]], cMul[xh, cConj[y0]][[2]], If[y["x1"] != 0, 1, 0], 1}],
   pureQ[y], Module[{yh = encXh[y, bx], x0 = encX0[x, bx]}, {0, iScal[-x["x1"], yh[[2]]], cMul[x0, cConj[yh]][[2]], If[x["x1"] != 0, 1, 0], 1}],
   True, Module[{x0 = encX0[x, bx], y0 = encX0[y, bx]},
     {0, iAdd[iScal[-x["x1"], y0[[2]]], iScal[y["x1"], x0[[2]]]], cMul[x0, cConj[y0]][[2]], If[x["x1"] != 0 || y["x1"] != 0, 1, 0], 0}]];
coefs[{"ReP", x_, y_}, bx_] := Which[
   pureQ[x], Module[{xh = encXh[x, bx], y0 = encX0[y, bx]}, {0, iScal[y["x1"], xh[[1]]], cMul[xh, cConj[y0]][[1]], If[y["x1"] != 0, 1, 0], 1}],
   pureQ[y], Module[{yh = encXh[y, bx], x0 = encX0[x, bx]}, {0, iScal[x["x1"], yh[[1]]], cMul[x0, cConj[yh]][[1]], If[x["x1"] != 0, 1, 0], 1}],
   True, Module[{x0 = encX0[x, bx], y0 = encX0[y, bx]},
     {x["x1"] y["x1"], iAdd[iScal[x["x1"], y0[[1]]], iScal[y["x1"], x0[[1]]]], cMul[x0, cConj[y0]][[1]],
      Which[x["x1"] y["x1"] != 0, 2, x["x1"] != 0 || y["x1"] != 0, 1, True, 0], 0}]];
coefs[{"V", x_, sR_, sI_}, bx_] := Module[{x0 = encX0[x, bx]}, {0, iPt[sR x["x1"]], iSub[iScal[sR, x0[[1]]], iScal[sI, x0[[2]]]], If[x["x1"] != 0, 1, 0], 0}];
(* exact minimum over u in [u1, u2] of a + b u + c u^2 (rationals) *)
qMin[a_, b_, c_, {u1_, u2_}] := Module[{cand = {u1, u2}, f},
   If[c > 0 && u1 < -b/(2 c) < u2, AppendTo[cand, -b/(2 c)]];
   f[u_] := a + b u + c u^2; Min[f /@ cand]];
(* certified lower bound of sg * M/(t^p s^m) on the box *)
lowerBound[mg_, sg_, bx_] := Module[{k = coefs[mg, bx], p, kk},
   p = k[[4]];
   kk = {If[sg > 0, {k[[1]], k[[1]]}, {-k[[1]], -k[[1]]}], If[sg > 0, k[[2]], iNeg[k[[2]]]], If[sg > 0, k[[3]], iNeg[k[[3]]]]};
   (* kk = {sg K2, sg K1, sg K0} as intervals; structural zeros above p are exact *)
   Switch[p,
    2, qMin[kk[[1, 1]], kk[[2, 1]], kk[[3, 1]], bx["uI"]],
    1, If[k[[1]] =!= 0, Abort[]]; qMin[kk[[2, 1]], kk[[3, 1]], 0, bx["uI"]],
    0, If[k[[1]] =!= 0 || k[[2]] =!= {0, 0}, Abort[]]; kk[[3, 1]]]];
