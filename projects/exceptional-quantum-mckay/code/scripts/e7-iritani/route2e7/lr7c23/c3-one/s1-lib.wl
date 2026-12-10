(* s1-lib.wl -- agent c3-one (E7 stage C3, FIRST implementation of the stability certificate): shared definitions.

   WHAT IS PROVED WITH IT.  For every condition of the E7 analogue of thm:E6Istab -- (A) the 28 same-argument pairs (two margins each),
   (B0) the level order (28 pairs), (B1) every (edge, obstacle) pair inside the imaginary window of the edge (all labels, all lifts, the start
   of the string included), (B2) the non-hairpin turns, and (S3) the C-turn partners behind the vertex -- the margin keeps its expected sign
   for ALL t >= 5, with the positions of the obstacles taken from the C1 enclosures:
       ell_b(t) = ell1_b(t) + 2 pi i N_b + theta_b(t),   |theta_b(t)| <= E_b(t) (a polynomial in s = e^{-t/2}, t >= 5),
   under the hypothesis N = (5, 4, 4, 0, 4, 4, 4, 4) in tracker order (2, 4, 2', 1, 1', 2'', 3', 3) (stage C2 certifies it).
   Write ell1_b + 2 pi i N_b = P0_b(t) + psi_b(t), P0_b = L_b t + l_b + i pi y_b (exact), psi_b = Log(1 + c_b) (+ 2 Log(1 -+ r) at C-+).
   With s = e^{-t/2}: psi_b = s^{o_b} H_b(s), H_b analytic at s = 0, because Log(1 + z) = z g(z), g(z) = sum_k (-z)^k/(k + 1).

   REDUCTION OF "FOR ALL t >= 5" TO FINITELY MANY INTERVAL EVALUATIONS (as stab-lib.wl of E6).  Every margin M is Re or Im of X conj(Y)
   (bilinear) or of X (linear), X, Y signed sums of positions, 2 pi i n and the far end.  Exactly (symbolic, checked):
       M = M00(t) + t A(d) + B(d) + Q(d),   d_j = psi_j + theta_j,
   M00 a polynomial of degree <= 2 in t with coefficients in Q[pi, log 2, log 3, log 5], A, B real-linear, Q = Re/Im(dX conj dY).  With a
   weight w = t^k s^m (k = deg M00 and m = 0, or M00 = 0 and m = the s-order of the leading part) the normalised margin F = M/w is a continuous
   function of (u, s, v) = (1/t, e^{-t/2}, t e^{-t/2}) and of the H_j, with no negative power of s.  For t in [ta, tb] the point (u, s, v) lies
   in [1/tb, 1/ta] x [e^{-tb/2}, e^{-ta/2}] x [ta e^{-tb/2}, tb e^{-ta/2}]; for ALL t >= T1 (T1 >= 2: t e^{-t/2} decreases) in
   [0, 1/T1] x [0, e^{-T1/2}] x [0, T1 e^{-T1/2}].  Interval arithmetic is inclusion-monotone, so a certified sign of F on a box proves the
   sign of M(t) for every t represented by the box.

   ARITHMETIC.  Real intervals {lo, hi} with exact rational end points, rounded OUTWARD to the grid 2^-$B after every operation; complex
   intervals = rectangles.  Constants: pi (Machin), log 2, log 3, log 5 (atanh series with geometric tail), cos/sin (alternating Taylor series),
   e^{-x} (alternating series and powers), square roots (exact integer square roots).  No floating-point number enters a certified inequality
   (machine numbers only choose series lengths and print).

   The calling script sets myDir (its own folder) before Get. *)

projDir = Global`pkgVProj;
encFile = projDir <> "/work/route2e7/lr7c1/c1-asm/data/e7-enclosures-t5.m";
compFile = projDir <> "/work/route2e7/lr7c1/c1-asm/data/e7-enclosures-compact-t5.m";
cornFile = projDir <> "/work/route2e7/lr7/a1/e7-corners.m";
defFile = projDir <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/data/e7-defdata.m";
bgeomFile = projDir <> "/work/route2e7/lr7/b/data/b-geom.m";
truthFile = projDir <> "/work/route2e7/lr7c1/c1-asm/data/steps156-c-truth.m";
shaExpected = <|encFile -> "01c527bfe2397009895f5593d39b5d623cc3a46b4a8d9687e8ac59b7d9237c6e",
   compFile -> "6d114e9a2de2de3c1301f14b0fba6ee7fac721dd0ea1306e86fd8f38e39855f1",
   cornFile -> "4c84fc0166933627077cd60eb41695a8b90e55cb1c41f5c454186718e7281c58",
   defFile -> "371b13bba8e72a6203bb413d71cd13dd907ed57434aef8f1b88810c5417d65f0",
   bgeomFile -> "e5d620830ed7a324d788cf081a2d59df8bbdbcdedcf68ac1f25b89b0e3b93b62",
   truthFile -> "625be662ee0642bd25d74eeff40d0835aaf621d775946a8a1f808e13b021a7e6"|>;
sha256Hex[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ============================== checks ============================== *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmS[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmS[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[failList =!= {}, Print["  failed: ", failList]];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sci[x_] := Module[{v = N[x, 20]}, Which[! NumericQ[v], ToString[x], v == 0, "0",
    True, Module[{e = Floor[Log10[Abs[v]]]}, If[v < 0, "-", ""] <> ToString[NumberForm[N[Abs[v]/10^e], {4, 3}]] <> "e" <> ToString[e]]]];

(* ============================== real intervals ============================== *)
$B = 256;
dnB[x_] := Floor[x 2^$B]/2^$B;
upB[x_] := Ceiling[x 2^$B]/2^$B;
rR[{a_, b_}] := {dnB[a], upB[b]};
rI[x_] := {x, x};
rAdd[{a_, b_}, {c_, d_}] := rR[{a + c, b + d}];
rAdd[x_, y_, z__] := rAdd[rAdd[x, y], z];
rNeg[{a_, b_}] := {-b, -a};
rSub[x_, y_] := rAdd[x, rNeg[y]];
rMul[{a_, b_}, {c_, d_}] := Module[{p = {a c, a d, b c, b d}}, rR[{Min[p], Max[p]}]];
rSc[{a_, b_}, q_] := rR[If[q >= 0, {q a, q b}, {q b, q a}]];
rInv[{a_, b_}] := If[a > 0 || b < 0, rR[{1/b, 1/a}], (Print["rInv: 0 in interval"]; Abort[])];
rAbsUp[{a_, b_}] := Max[Abs[a], Abs[b]];
rWiden[{a_, b_}, e_] := rR[{a - e, b + e}];
rPow[x_, 0] := {1, 1};
rPow[x_, n_Integer?Positive] := Nest[rMul[#, x] &, x, n - 1];
rContains[{a_, b_}, x_] := a <= x <= b;
isqrtF[n_Integer?NonNegative] := Module[{q = Floor[Sqrt[N[n, Max[40, 2 IntegerLength[n] + 20]]]]}, While[q^2 > n, q--]; While[(q + 1)^2 <= n, q++]; q];
sqrtDn[q_] := isqrtF[Floor[q 4^$B]]/2^$B;
sqrtUp[q_] := Module[{n = Ceiling[q 4^$B], w}, w = isqrtF[n]; If[w^2 < n, w++]; w/2^$B];

(* ============================== complex intervals (rectangles) ============================== *)
cP[z_] := {rI[Re[z]], rI[Im[z]]};
cAdd[{a_, b_}, {c_, d_}] := {rAdd[a, c], rAdd[b, d]};
cAdd[x_, y_, z__] := cAdd[cAdd[x, y], z];
cNeg[{a_, b_}] := {rNeg[a], rNeg[b]};
cSub[x_, y_] := cAdd[x, cNeg[y]];
cConj[{a_, b_}] := {a, rNeg[b]};
cMul[{a_, b_}, {c_, d_}] := {rSub[rMul[a, c], rMul[b, d]], rAdd[rMul[a, d], rMul[b, c]]};
cSc[{a_, b_}, q_] := {rSc[a, q], rSc[b, q]};
cMulR[{a_, b_}, x_] := {rMul[a, x], rMul[b, x]};
cAbsUp[{a_, b_}] := sqrtUp[rAbsUp[a]^2 + rAbsUp[b]^2];
cWiden[{a_, b_}, e_] := {rWiden[a, e], rWiden[b, e]};
cZero = {{0, 0}, {0, 0}}; cOne = {{1, 1}, {0, 0}};

(* ============================== constants ============================== *)
atanBr[x_, n_: 45] := Module[{sm = Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, 2 n}]}, rR[{sm - x^(4 n + 3)/(4 n + 3), sm}]];
atanhBr[x_, n_: 90] := Module[{sm = Sum[x^(2 k + 1)/(2 k + 1), {k, 0, n}]}, rR[{sm, sm + x^(2 n + 3)/((2 n + 3) (1 - x^2))}]];
ivPi = rSub[rSc[atanBr[1/5], 16], rSc[atanBr[1/239], 4]];
ivLog2 = rSc[atanhBr[1/3], 2];
ivLog3 = rAdd[ivLog2, rSc[atanhBr[1/5], 2]];
ivLog5 = rAdd[rSc[ivLog2, 2], rSc[atanhBr[1/9], 2]];
sinBr[x_] := Module[{sm = Sum[(-1)^k x^(2 k + 1)/(2 k + 1)!, {k, 0, 40}]}, rR[{sm - x^83/83!, sm}]];
cosBr[x_] := Module[{sm = Sum[(-1)^k x^(2 k)/(2 k)!, {k, 0, 40}]}, rR[{sm - x^82/82!, sm}]];
rSin[{a_, b_}] := If[0 <= a && b <= 3/2, {sinBr[a][[1]], sinBr[b][[2]]}, (Print["rSin: outside [0, 3/2]"]; Abort[])];
rCos[{a_, b_}] := If[0 <= a && b <= 3/2, {cosBr[b][[1]], cosBr[a][[2]]}, (Print["rCos: outside [0, 3/2]"]; Abort[])];
cExpIPi[q0_] := cExpIPi[q0] = Module[{q = Mod[q0, 2]},
   Which[
    q == 0, cOne, q == 1/2, {{0, 0}, {1, 1}}, q == 1, {{-1, -1}, {0, 0}}, q == 3/2, {{0, 0}, {-1, -1}},
    q >= 1, cNeg[cExpIPi[q - 1]],
    q > 1/2, cMul[{{0, 0}, {1, 1}}, cExpIPi[q - 1/2]],
    q <= 1/4, Module[{x = rSc[ivPi, q]}, {rCos[x], rSin[x]}],
    True, Module[{x = rSc[ivPi, 1/2 - q]}, {rSin[x], rCos[x]}]]];
expNegBr[x_] := expNegBr[x] = If[x == 0, {1, 1}, Module[{m = Max[1, Ceiling[x]], y, sm, lo, hi},
     y = x/m; sm = Sum[(-y)^k/k!, {k, 0, 60}];
     lo = dnB[sm - y^61/61!]; hi = upB[sm];
     {Nest[dnB[# lo] &, lo, m - 1], Nest[upB[# hi] &, hi, m - 1]}]];
expNegLo[x_] := expNegBr[x][[1]]; expNegUp[x_] := expNegBr[x][[2]];
constSyms = {pp, lg2, lg3, lg5};
constIv = {ivPi, ivLog2, ivLog3, ivLog5};
evalConst[expr_] := Module[{e = Expand[expr], cr},
   If[e === 0, Return[{0, 0}]];
   If[! PolynomialQ[e, constSyms], Print["evalConst: not a polynomial in pi, logs: ", e]; Abort[]];
   cr = CoefficientRules[e, constSyms];
   If[! AllTrue[cr[[All, 2]], Element[#, Rationals] &], Print["evalConst: non-rational coefficient in ", e]; Abort[]];
   Fold[rAdd, {0, 0}, Map[Function[term, rSc[Fold[rMul, {1, 1}, Flatten[Table[ConstantArray[constIv[[i]], term[[1, i]]], {i, 4}], 1]], term[[2]]]], cr]]];
(* exact sign of v . (log 2, log 3, log 5), v rational: compare an integer power product with 1 *)
logSign[v_] := Module[{d = LCM @@ Denominator[v], w}, w = d v; Sign[Times @@ MapThread[Power, {{2, 3, 5}, w}] - 1]];
logVecOf[q_] := Module[{v = {0, 0, 0}},
   If[Numerator[q] > 1, Do[Module[{pos = Position[{2, 3, 5}, f[[1]]]}, If[pos === {}, Print["logVecOf: prime ", f[[1]]]; Abort[]]; v[[pos[[1, 1]]]] += f[[2]]], {f, FactorInteger[Numerator[q]]}]];
   If[Denominator[q] > 1, Do[Module[{pos = Position[{2, 3, 5}, f[[1]]]}, If[pos === {}, Print["logVecOf: prime ", f[[1]]]; Abort[]]; v[[pos[[1, 1]]]] -= f[[2]]], {f, FactorInteger[Denominator[q]]}]];
   v];

(* g(z) = Log(1 + z)/z = sum_k (-z)^k/(k + 1) (Horner); |tail after k = K| <= rho^{K+1}/((K + 2)(1 - rho)), rho >= |z|, rho < 1/2 *)
gFun[z_] := Module[{rho = cAbsUp[z], K, p, tail},
   If[! (rho < 1/2), Print["gFun: |z| too large: ", N[rho]]; Abort[]];
   K = If[rho == 0, 2, Max[2, Ceiling[($B + 8) Log[2.]/(-Log[N[rho]])]]];
   p = cP[1/(K + 1)];
   Do[p = cSub[cP[1/(k + 1)], cMul[z, p]], {k, K - 1, 0, -1}];
   tail = upB[rho^(K + 1)/((K + 2) (1 - rho))];
   cWiden[p, tail]];

(* ============================== the E7 data (C1 enclosures, tracker order) ============================== *)
enc = Global`pkgGet[encFile];
labT = {"2", "4", "2'", "1", "1'", "2''", "3'", "3"}; nL = 8;
NHyp = {5, 4, 4, 0, 4, 4, 4, 4};        (* THE HYPOTHESIS: the lifts of the continued logarithms (stage C2) *)
NV = NHyp;                              (* the lifts used (controls change NV) *)
farLogVec = {1, 0, 2};                  (* log 50 = log 2 + 2 log 5 (controls change it) *)
farJ = 5;                               (* the far end is log 50 + Re ell_{1'} + i pi k0: 1' = tracker index 5 (controls change it) *)
marks7 = {2, 3, 4, 3, 2, 1, 2}; dd7 = {1, 1, 1, 2, 3, 4, 5};
bnd[j_] := enc["bounds"][labT[[j]]];
levJ[j_] := bnd[j]["level"];
cornerJ[j_] := bnd[j]["corner"];
isC[j_] := MemberQ[{"C+", "C-"}, cornerJ[j]];
sigC0[j_] := Switch[cornerJ[j], "C+", 1, "C-", -1, _, 0];
sigCV = Table[sigC0[j], {j, nL}];       (* the sign sigma in 2 Log(1 + sigma r) (controls change it) *)
lamConst[j_] := If[isC[j], 1, bnd[j]["lamstar"]];
avec[j_] := If[isC[j], {0, 0, 0}, logVecOf[Abs[lamConst[j]]]];
argQ[j_] := If[isC[j], 0, If[lamConst[j] < 0, 1, 0]];
yJ[j_] := bnd[j]["phaseOverPi"] + argQ[j] + 2 NV[[j]];
cExprV = Table[bnd[j]["c"], {j, nL}];   (* the first corrections c_b (controls change them) *)
(* c_b as a list of terms {s-power, coefficient, phase/pi}: Q_k = s^{2 dd_k} e^{i pi marks_k/24}, r = s e^{i pi/12} *)
rPh = 1/12;                             (* arg r / pi: r = e^{i pi/12} s (controls change it) *)
cTermsOf[cexpr_] := Module[{cr = CoefficientRules[Expand[cexpr], Join[Array[Global`Qv, 7], {Global`r}]]},
   Map[{#[[1, 1 ;; 7]] . (2 dd7) + #[[1, 8]], #[[2]], #[[1, 1 ;; 7]] . marks7/24 + #[[1, 8]] rPh} &, cr]];
cTerms[j_] := cTermsOf[cExprV[[j]]];
cOrd[j_] := Min[cTerms[j][[All, 1]]];
oS[j_] := If[isC[j], 1, cOrd[j]];      (* s-order of psi_j *)
Ecoef[j_] := Ecoef[j] = Association[Map[#[[1, 1]] -> #[[2]] &, CoefficientRules[bnd[j]["Epoly"], {Global`s}]]];
Eord[j_] := Min[Keys[Ecoef[j]]];
Escale = 1;                             (* controls inflate the enclosure radii *)

(* ============================== positions (symbolic) and margins ============================== *)
(* d_j = xx[j] + i yy[j] = psi_j + theta_j *)
posSym[{j_Integer, n_Integer}] := levJ[j] tt + avec[j] . {lg2, lg3, lg5} + I pp (yJ[j] + 2 n) + xx[j] + I yy[j];
posSym["far", k0_] := levJ[farJ] tt + (avec[farJ] + farLogVec) . {lg2, lg3, lg5} + I pp k0 + xx[farJ];
posSym[{j_Integer, n_Integer}, k0_] := posSym[{j, n}];
devRules = {xx[_] -> 0, yy[_] -> 0};
realExpand[e_] := Expand[ComplexExpand[e]];
abOf[dX_] := Table[Module[{a = Coefficient[dX, xx[j]], b = Coefficient[dX, yy[j]]/I}, {(a + b)/2, (a - b)/2}], {j, nL}];
compileMargin[type_, X_, Y_, shift_] := Module[{expr, M00, cl, dX, dY, quadSym, rest, k, m, p0, p1, supA, supB, oX, oY, mX, mY, ok = True, why = ""},
   expr = realExpand[Switch[type, "ImProd", Im[X Conjugate[Y]], "ReProd", Re[X Conjugate[Y]], "Im", Im[X], "Re", Re[X]] - shift];
   M00 = Expand[expr /. devRules];
   cl = If[M00 === 0, {}, CoefficientList[M00, tt]];
   p0 = Table[{D[expr, xx[j]], D[expr, yy[j]]} /. devRules /. tt -> 0, {j, nL}];
   p1 = Table[Coefficient[{D[expr, xx[j]], D[expr, yy[j]]} /. devRules, tt, 1], {j, nL}];
   If[! FreeQ[Table[{D[expr, xx[j]], D[expr, yy[j]]} /. devRules, {j, nL}], tt^2], ok = False; why = "t^2 in the linear part"];
   dX = Expand[X - (X /. devRules)]; dY = If[MemberQ[{"ImProd", "ReProd"}, type], Expand[Y - (Y /. devRules)], 0];
   quadSym = If[MemberQ[{"ImProd", "ReProd"}, type], realExpand[If[type === "ImProd", Im, Re][dX Conjugate[dY]]], 0];
   rest = Expand[expr - M00 - Sum[(p0[[j, 1]] + p1[[j, 1]] tt) xx[j] + (p0[[j, 2]] + p1[[j, 2]] tt) yy[j], {j, nL}] - quadSym];
   If[rest =!= 0, ok = False; why = "decomposition M00 + t A + B + Q is not exact: " <> ToString[Short[rest, 2], InputForm]];
   supA = Select[Range[nL], p1[[#]] =!= {0, 0} &]; supB = Select[Range[nL], p0[[#]] =!= {0, 0} &];
   If[M00 =!= 0, k = Length[cl] - 1; m = 0,
    If[supA =!= {}, k = 1; m = Min[oS /@ supA], k = 0; m = If[supB =!= {}, Min[oS /@ supB], Infinity]]];
   If[m === Infinity, ok = False; why = "identically zero margin"];
   If[ok && k == 0 && supA =!= {} && m != 0, ok = False; why = "k = 0 with a t-linear part and m > 0"];
   If[ok && supA =!= {} && Min[oS /@ supA] < If[k == 0, m + 1, m], ok = False; why = "A-part order too low"];
   If[ok && supB =!= {} && Min[oS /@ supB] < m, ok = False; why = "B-part order too low"];
   oX = With[{sx = Select[Range[nL], abOf[dX][[#]] =!= {0, 0} &]}, If[sx === {}, Infinity, Min[oS /@ sx]]];
   oY = If[MemberQ[{"ImProd", "ReProd"}, type], With[{sy = Select[Range[nL], abOf[dY][[#]] =!= {0, 0} &]}, If[sy === {}, Infinity, Min[oS /@ sy]]], Infinity];
   mX = If[ok, Min[m, oX], 0]; mY = If[ok, m - mX, 0];
   If[ok && MemberQ[{"ImProd", "ReProd"}, type] && quadSym =!= 0 && mY > oY, ok = False; why = "quadratic part order too low"];
   <|"type" -> type, "ok" -> ok, "why" -> why, "k" -> k, "m" -> m, "M00" -> cl, "p0" -> p0, "p1" -> p1, "supA" -> supA, "supB" -> supB,
     "abX" -> abOf[dX], "abY" -> If[MemberQ[{"ImProd", "ReProd"}, type], abOf[dY], ConstantArray[{0, 0}, nL]], "mX" -> mX, "mY" -> mY,
     "bil" -> MemberQ[{"ImProd", "ReProd"}, type] && quadSym =!= 0, "expr" -> expr|>];
numMargin[cm_] := Join[cm, <|"M00iv" -> (evalConst /@ cm["M00"]), "p0iv" -> Map[evalConst, cm["p0"], {2}], "p1iv" -> Map[evalConst, cm["p1"], {2}]|>];

(* ============================== boxes ============================== *)
cTil[j_, sI_] := Module[{o = cOrd[j]}, Fold[cAdd, cZero, Map[cSc[cMulR[cExpIPi[#[[3]]], rPow[sI, #[[1]] - o]], #[[2]]] &, cTerms[j]]]];
Hfun[j_, sI_] := Module[{ct = cTil[j, sI], cv, gc},
   cv = cMulR[ct, rPow[sI, cOrd[j]]]; gc = gFun[cv];
   If[! isC[j], cMul[ct, gc],
    Module[{sg = sigCV[[j]], er = cExpIPi[rPh], rIv},
     rIv = cMulR[er, sI];                                   (* r = s e^{i pi/12} *)
     cAdd[cSc[cMul[er, gFun[cSc[rIv, sg]]], 2 sg], cMulR[cMul[ct, gc], rPow[sI, cOrd[j] - 1]]]]]];
powUp[x_, 0] := 1;
powUp[x_, n_Integer?Positive] := Nest[upB[# x] &, x, n - 1];
(* E_j(s)/s^sh <= sum_n K_n sHi^(n - sh) (non-negative coefficients: increasing in s); Horner, every partial result rounded UP *)
EhatUp[j_, sh_, sHi_] := Module[{ep = Ecoef[j], ns, acc = 0, cur},
   If[Min[Keys[ep]] < sh, Return[Missing["order"]]];
   ns = Sort[Keys[ep], Greater]; cur = First[ns];
   Do[acc = upB[acc powUp[sHi, cur - n]] + ep[n]; cur = n, {n, ns}];
   upB[Escale acc powUp[sHi, cur - sh]]];
nSP = 12; nSH = 10;
mkBoxData[uI_, sI_, vI_, desc_] := Module[{H = Table[Hfun[j, sI], {j, nL}]},
   <|"u" -> uI, "s" -> sI, "v" -> vI, "desc" -> desc, "H" -> H,
     "sp" -> Table[rPow[sI, n], {n, 0, nSP}],
     "Ehat" -> Table[EhatUp[j, sh, sI[[2]]], {j, nL}, {sh, 0, nSH}]|>];
boxPiece[ta_, tb_] := Module[{sI = {expNegLo[tb/2], expNegUp[ta/2]}},
    mkBoxData[rR[{1/tb, 1/ta}], sI, rR[{ta sI[[1]], tb sI[[2]]}], {ta, tb}]];
boxTail[T1_] := Module[{s1 = expNegUp[T1/2]}, If[! (T1 >= 5), Abort[]];
    mkBoxData[{0, upB[1/T1]}, {0, s1}, {0, upB[T1 s1]}, {T1, Infinity}]];
(* the limit box t = infinity: (u, s, v) = (0, 0, 0); the explicit part of F there is the leading normalised margin F0 *)
boxInf := mkBoxData[{0, 0}, {0, 0}, {0, 0}, {Infinity, Infinity}];
psiHat[bx_, j_, sh_] := If[oS[j] < sh, (Print["psiHat: order"]; Abort[]), cMulR[bx["H"][[j]], bx["sp"][[oS[j] - sh + 1]]]];
combHat[bx_, ab_, sh_] := Fold[cAdd, cZero, Table[If[ab[[j]] === {0, 0}, cZero,
     Module[{ph = psiHat[bx, j, sh]}, cAdd[cSc[ph, ab[[j, 1]]], cSc[cConj[ph], ab[[j, 2]]]]]], {j, nL}]];
ehat[bx_, j_, sh_] := Module[{e = bx["Ehat"][[j, sh + 1]]}, If[! (Element[e, Rationals] && e >= 0), Print["ehat: E_", j, "/s^", sh, " not available"]; Abort[]]; e];
Ecomb[bx_, ab_, sh_] := Total[Table[If[ab[[j]] === {0, 0}, 0, (Abs[ab[[j, 1]]] + Abs[ab[[j, 2]]]) ehat[bx, j, sh]], {j, nL}]];
linHat[bx_, piv_, sup_, sh_] := Fold[rAdd, {0, 0}, Table[Module[{ph = psiHat[bx, j, sh]}, rAdd[rMul[piv[[j, 1]], ph[[1]]], rMul[piv[[j, 2]], ph[[2]]]]], {j, sup}]];
linE[bx_, piv_, sup_, sh_] := Total[Table[(rAbsUp[piv[[j, 1]]] + rAbsUp[piv[[j, 2]]]) ehat[bx, j, sh], {j, sup}]];

(* ============================== the normalised margin F = M/w on a box ============================== *)
evalF[nm_, bx_] := Module[{p = evalFp[nm, bx]}, rWiden[p[[1]], upB[p[[2]]]]];
(* {explicit part (interval: M00 and psi terms), R = upper bound of the theta (enclosure-error) terms} *)
evalFp[nm_, bx_] := Module[{k = nm["k"], m = nm["m"], u = bx["u"], v = bx["v"], F = {0, 0}, R = 0, uk},
   uk = rPow[u, k];
   If[nm["M00iv"] =!= {}, Do[F = rAdd[F, rMul[nm["M00iv"][[i + 1]], rPow[u, k - i]]], {i, 0, Length[nm["M00iv"]] - 1}]];
   If[nm["supA"] =!= {},
    Switch[k,
     1, F = rAdd[F, linHat[bx, nm["p1iv"], nm["supA"], m]]; R += linE[bx, nm["p1iv"], nm["supA"], m],
     2, F = rAdd[F, rMul[u, linHat[bx, nm["p1iv"], nm["supA"], m]]]; R += rAbsUp[u] linE[bx, nm["p1iv"], nm["supA"], m],
     0, F = rAdd[F, rMul[v, linHat[bx, nm["p1iv"], nm["supA"], m + 1]]]; R += rAbsUp[v] linE[bx, nm["p1iv"], nm["supA"], m + 1]]];
   If[nm["supB"] =!= {},
    F = rAdd[F, rMul[uk, linHat[bx, nm["p0iv"], nm["supB"], m]]]; R += rAbsUp[uk] linE[bx, nm["p0iv"], nm["supB"], m]];
   If[nm["bil"],
    Module[{dXh = combHat[bx, nm["abX"], nm["mX"]], dYh = combHat[bx, nm["abY"], nm["mY"]], EX, EY, pr},
     EX = Ecomb[bx, nm["abX"], nm["mX"]]; EY = Ecomb[bx, nm["abY"], nm["mY"]];
     pr = cMul[dXh, cConj[dYh]];
     F = rAdd[F, rMul[uk, If[nm["type"] === "ImProd", pr[[2]], pr[[1]]]]];
     R += rAbsUp[uk] (EX (cAbsUp[dYh] + EY) + cAbsUp[dXh] EY)]];
   {F, upB[R]}];
lbSigned[F_, sgn_] := If[sgn == 1, F[[1]], -F[[2]]];

(* ============================== the strings and the conditions ============================== *)
defData := defData = Global`pkgGet[defFile];
stringsS := defData["strings"];
stringOf[lab_] := SelectFirst[stringsS, #["label"] === lab &];
vertIds[st_] := Join[{{st["jo"], st["nStart"]}}, st["canon"][[All, 1]], {"far"}];
yLead[{j_Integer, n_Integer}, k0_] := yJ[j] + 2 n; yLead["far", k0_] := k0;
idStr[{j_, n_}] := "(" <> labT[[j]] <> "," <> ToString[n] <> ")"; idStr["far"] = "far";
ptLead[{j_Integer, n_Integer}, k0_] := <|"L" -> levJ[j], "a" -> avec[j], "y" -> yJ[j] + 2 n|>;
ptLead["far", k0_] := <|"L" -> levJ[farJ], "a" -> avec[farJ] + farLogVec, "y" -> k0|>;
diffLead[P_, Q_] := <|"dL" -> P["L"] - Q["L"], "da" -> P["a"] - Q["a"], "dy" -> P["y"] - Q["y"]|>;
(* every (edge, obstacle) pair whose obstacle lies in the Im window [ymin - 2, ymax + 2] (units of pi) of the edge, all labels, all lifts,
   all obstacles other than the end vertices of the edge; the start of the string IS an obstacle for every edge that does not end at it *)
enumB1[] := Flatten[Table[Module[{ids = vertIds[st], k0 = st["k0"], nb = Length[st["canon"]]},
     Table[Module[{A = ids[[e]], B = ids[[e + 1]], ymn, ymx, cands},
       {ymn, ymx} = MinMax[{yLead[A, k0], yLead[B, k0]}];
       cands = Select[Flatten[Table[{j, n}, {j, nL}, {n, Ceiling[(ymn - 2 - yJ[j])/2], Floor[(ymx + 2 - yJ[j])/2]}], 1], ! MemberQ[{A, B}, #] &];
       Map[{st["label"], e, A, B, #} &, cands]], {e, nb + 1}]], {st, stringsS}], 2];
(* exact leading classification of an (edge, obstacle) pair *)
classifyB1[A_, B_, O_, k0_] := Module[{pA = ptLead[A, k0], pB = ptLead[B, k0], pO = ptLead[O, k0], oa, ob, ba, lam, C1, C0, cls, at = None},
   oa = diffLead[pO, pA]; ob = diffLead[pO, pB]; ba = diffLead[pB, pA];
   C1 = oa["dy"] ba["dL"] - oa["dL"] ba["dy"]; C0 = oa["dy"] ba["da"] - oa["da"] ba["dy"];
   lam = If[ba["dL"] == 0, None, oa["dL"]/ba["dL"]];
   Which[
    oa["dL"] == 0 && oa["da"] == {0, 0, 0} && oa["dy"] == 0, cls = "plateau"; at = "A",
    ob["dL"] == 0 && ob["da"] == {0, 0, 0} && ob["dy"] == 0, cls = "plateau"; at = "B",
    oa["dL"] == 0 && oa["da"] == {0, 0, 0}, cls = "same-level"; at = "A",
    ob["dL"] == 0 && ob["da"] == {0, 0, 0}, cls = "same-level"; at = "B",
    ba["dL"] == 0, cls = If[oa["dL"] < 0, "far-behind", If[oa["dL"] > 0, "far-beyond", "same-level-other"]],
    lam < 0, cls = "far-behind",
    lam > 1, cls = "far-beyond",
    lam == 0 || lam == 1, cls = "same-level-other",
    C1 != 0, cls = "regular",
    C0 =!= {0, 0, 0}, cls = "1/t",
    True, cls = "all orders"];
   <|"class" -> cls, "at" -> at, "C1" -> C1, "C0vec" -> C0, "lam" -> lam, "dirBA" -> Sign[ba["dL"]]|>];
tForm[P_, V_, Nx_] := Module[{e1 = diffLead[V, P], e2 = diffLead[Nx, V]},
   <|"T1" -> e2["dy"] e1["dL"] - e2["dL"] e1["dy"], "T0vec" -> e2["dy"] e1["da"] - e2["da"] e1["dy"]|>];
(* a margin: name, type, X, Y, shift *)
mkMargin[type_, X_, Y_, shift_] := numMargin[compileMargin[type, X, Y, shift]];
(* the condition list.  Expected signs: (B1) far-behind -1 (f < 0), far-beyond +1 (f > |B - A|^2), all other (B1) classes: the sign of the
   leading normalised form F0 (decided by a certified interval evaluation at t = infinity, below); (B2) the side of the bend; (A), (B0): the
   sign of F0; (S3): -1 (partner behind the vertex A: f < 0) or +1 (beyond the vertex B: f > |B - A|^2). *)
buildConditions[] := Module[{conds = {}, b1 = enumB1[]},
   (* (B1) *)
   Do[Module[{st = stringOf[rw[[1]]], k0, A = rw[[3]], B = rw[[4]], O = rw[[5]], PA, PB, PO, cl, mg},
      k0 = st["k0"]; PA = posSym[A, k0]; PB = posSym[B, k0]; PO = posSym[O, k0];
      cl = classifyB1[A, B, O, k0];
      mg = Switch[cl["class"],
        "far-behind", {"fb", mkMargin["ReProd", PO - PA, PB - PA, 0], -1},
        "far-beyond", {"fa", mkMargin["ReProd", PO - PB, PB - PA, 0], 1},
        _, {"c", mkMargin["ImProd", PO - PA, PB - PA, 0], 0}];
      AppendTo[conds, <|"kind" -> "B1", "class" -> cl["class"], "id" -> "T[" <> rw[[1]] <> "] e" <> ToString[rw[[2]]] <> " " <> idStr[A] <> "->" <> idStr[B] <> " / " <> idStr[O],
        "string" -> rw[[1]], "edge" -> rw[[2]], "A" -> A, "B" -> B, "O" -> O, "at" -> cl["at"], "lead" -> cl, "alt" -> mg[[1]], "nm" -> mg[[2]], "sgn" -> mg[[3]]|>]], {rw, b1}];
   (* (B2) the non-hairpin turns: side * T > 0 *)
   Do[Module[{ids = vertIds[st], k0 = st["k0"]},
      Do[If[ids[[k]] =!= ids[[k + 2]],
        Module[{PP = posSym[ids[[k]], k0], PV = posSym[ids[[k + 1]], k0], PN = posSym[ids[[k + 2]], k0], tf = tForm[ptLead[ids[[k]], k0], ptLead[ids[[k + 1]], k0], ptLead[ids[[k + 2]], k0]]},
         AppendTo[conds, <|"kind" -> "B2", "class" -> If[tf["T1"] != 0, "turn ~t", "turn bounded"], "id" -> "T[" <> st["label"] <> "] bend " <> ToString[k] <> " at " <> idStr[ids[[k + 1]]],
           "string" -> st["label"], "bend" -> k, "at" -> ids[[k + 1]], "side" -> st["canon"][[k, 2]], "lead" -> tf, "alt" -> "T",
           "nm" -> mkMargin["ImProd", PN - PV, PV - PP, 0], "sgn" -> st["canon"][[k, 2]]|>]]], {k, Length[st["canon"]]}]], {st, stringsS}];
   (* (A) same argument: m = Im(ell_a - ell_b) - 2 pi n_ab, and 2 pi - sg m > 0 *)
   Do[Module[{a = pr[[1]], b = pr[[2]], Dy, n, mq, Pa, Pb},
      Dy = yJ[a] - yJ[b]; n = Round[Dy/2]; mq = Dy - 2 n; Pa = posSym[{a, 0}]; Pb = posSym[{b, 0}];
      AppendTo[conds, <|"kind" -> "A", "class" -> If[mq != 0, "bounded", "same limiting argument"], "id" -> "arg " <> labT[[a]] <> "," <> labT[[b]] <> " (m)",
        "pair" -> pr, "n" -> n, "mq" -> mq, "alt" -> "m", "nm" -> mkMargin["Im", Pa - Pb, 0, 2 pp n], "sgn" -> 0|>]], {pr, Subsets[Range[nL], {2}]}];
   (* (B0) the level order *)
   Do[Module[{a = pr[[1]], b = pr[[2]]},
      AppendTo[conds, <|"kind" -> "B0", "class" -> If[levJ[a] == levJ[b], "C pair", "levels"], "id" -> "Re " <> labT[[a]] <> " - " <> labT[[b]], "pair" -> pr,
        "alt" -> "lev", "nm" -> mkMargin["Re", posSym[{a, 0}] - posSym[{b, 0}], 0, 0], "sgn" -> If[levJ[a] == levJ[b], 0, Sign[levJ[a] - levJ[b]]]|>]], {pr, Subsets[Range[nL], {2}]}];
   conds];
(* the (A) second margins 2 pi - sg m (built once the sign sg of m is known) *)
mkSecondA[c_, sg_] := Module[{a = c["pair"][[1]], b = c["pair"][[2]], Pa, Pb},
   Pa = posSym[{a, 0}]; Pb = posSym[{b, 0}];
   <|"kind" -> "A", "class" -> c["class"] <> " (2pi side)", "id" -> "arg " <> labT[[a]] <> "," <> labT[[b]] <> " (2pi - |m|)", "pair" -> c["pair"], "n" -> c["n"], "mq" -> c["mq"],
     "alt" -> "mu", "nm" -> mkMargin["Im", -sg (Pa - Pb), 0, -2 pp - 2 pp c["n"] sg], "sgn" -> 1|>];
(* (S3) the partner of a C-turn vertex lies behind the vertex for both legs: f < 0 on the outgoing edge (vertex = A), f > |B - A|^2 on the
   incoming edge (vertex = B); also the partner of the start (1,0) of T[1] (behind the start).  Built from the plateau pairs. *)
mkS3[c_] := Module[{st = stringOf[c["string"]], k0, PA, PB, PO},
   k0 = st["k0"]; PA = posSym[c["A"], k0]; PB = posSym[c["B"], k0]; PO = posSym[c["O"], k0];
   If[c["at"] === "A",
    <|"kind" -> "S3", "class" -> "partner behind A", "id" -> c["id"] <> " (behind)", "string" -> c["string"], "edge" -> c["edge"], "A" -> c["A"], "B" -> c["B"], "O" -> c["O"], "at" -> "A",
      "alt" -> "fb", "nm" -> mkMargin["ReProd", PO - PA, PB - PA, 0], "sgn" -> -1|>,
    <|"kind" -> "S3", "class" -> "partner beyond B", "id" -> c["id"] <> " (beyond)", "string" -> c["string"], "edge" -> c["edge"], "A" -> c["A"], "B" -> c["B"], "O" -> c["O"], "at" -> "B",
      "alt" -> "fa", "nm" -> mkMargin["ReProd", PO - PB, PB - PA, 0], "sgn" -> 1|>]];

(* the full condition list of s1-a, rebuilt from a fresh enumeration (margins compiled here), with the expected signs and the sign schedules
   attached from the record file data/s1-conds.m; {list, consistency flag (same ids in the same order, same kinds, classes and signs), data} *)
loadConditions[file_] := Module[{dat = Global`pkgGet[file], recs, byId, c0, cA2, cS3, all, ok},
   recs = dat["conds"]; byId = Association[Map[#["id"] -> # &, recs]];
   c0 = buildConditions[];
   ok = AllTrue[c0, KeyExistsQ[byId, #["id"]] &];
   If[! ok, Return[{{}, False, dat}, Module]];
   c0 = Map[Join[#, <|"sgn" -> byId[#["id"]]["sgn"]|>] &, c0];
   cA2 = Map[mkSecondA[#, #["sgn"]] &, Select[c0, #["kind"] === "A" &]];
   cS3 = Map[mkS3, Select[c0, #["kind"] === "B1" && #["class"] === "plateau" && If[#["at"] === "A", #["A"], #["B"]][[1]] == 4 &]];
   all = Join[c0, cA2, cS3];
   ok = AllTrue[all, KeyExistsQ[byId, #["id"]] &];
   If[! ok, Return[{{}, False, dat}, Module]];
   all = Map[Join[#, <|"sched" -> byId[#["id"]]["sched"]|>] &, all];
   ok = (all[[All, "id"]] === recs[[All, "id"]]) &&
     AllTrue[Transpose[{all, recs}], #[[1, "kind"]] === #[[2, "kind"]] && #[[1, "class"]] === #[[2, "class"]] && #[[1, "sgn"]] == #[[2, "sgn"]] &];
   {all, ok, dat}];

(* ============================== the leading form on [5, infinity) ============================== *)
(* F_lead(u) := the explicit part of F at s = 0 (all psi_j replaced by s^o_j H_j(0) and theta = 0), a polynomial of degree <= k in u = 1/t.
   It is the large-t form of the normalised margin with the exponentially small terms dropped.  leadF evaluates it on a u-interval. *)
boxInfC := boxInfC = boxInf;
leadF[nm_, uI_] := evalFp[nm, Join[boxInfC, <|"u" -> uI|>]][[1]];
leadCertify[nm_, sg_, ua_, ub_, depth_] := Module[{F = leadF[nm, rR[{ua, ub}]]},
   If[lbSigned[F, sg] > 0, True,
    If[depth == 0, False, leadCertify[nm, sg, ua, (ua + ub)/2, depth - 1] && leadCertify[nm, sg, (ua + ub)/2, ub, depth - 1]]]];
leadPoint[nm_, tv_] := N[Mean[leadF[nm, {1/tv, 1/tv}]], 30];

(* ============================== certification ============================== *)
certOnBox[cond_, bx_] := Module[{F = evalF[cond["nm"], bx], sg = cond["sgn"], lb},
   lb = lbSigned[F, sg];
   <|"ok" -> (lb > 0), "lb" -> lb, "F" -> F|>];
certOnBoxS[cond_, bx_, sg_] := Module[{p = evalFp[cond["nm"], bx], F, lb, lbE},
   F = rWiden[p[[1]], upB[p[[2]]]]; lb = lbSigned[F, sg]; lbE = lbSigned[p[[1]], sg];
   <|"ok" -> (lb > 0), "lb" -> lb, "F" -> F, "ratio" -> If[lbE > 0, p[[2]]/lbE, Infinity]|>];
boxCache = <||>;
getPiece[ta_, tb_] := If[KeyExistsQ[boxCache, {ta, tb}], boxCache[{ta, tb}], boxCache[{ta, tb}] = boxPiece[ta, tb]];
(* one segment {lo, hi, sgn} of the sign schedule of a condition: a cover of [lo, min(hi, T1)] by pieces (the integers in between are grid
   points; bisection up to maxDepth times where needed), and the tail box [T1, infinity) when hi = infinity *)
certifySeg[cond_, seg_, T1_, maxDepth_, tailBox_] := Module[{lo = seg[[1]], hi = seg[[2]], sg = seg[[3]], hiF, grid, pieces = {}, fails = {}, rec, tail = None},
   hiF = Min[hi, T1];
   grid = Union[{lo, hiF}, Select[Range[Ceiling[lo], Floor[hiF]], lo < # < hiF &]];
   rec[ta_, tb_, d_] := Module[{r = certOnBoxS[cond, getPiece[ta, tb], sg]},
      If[r["ok"], AppendTo[pieces, {ta, tb, d, r["lb"], r["ratio"]}],
       If[d < maxDepth, rec[ta, (ta + tb)/2, d + 1]; rec[(ta + tb)/2, tb, d + 1], AppendTo[fails, {ta, tb, d, r["lb"]}]]]];
   If[lo < hiF, Do[rec[grid[[i]], grid[[i + 1]], 0], {i, Length[grid] - 1}]];
   If[hi === Infinity, tail = KeyDrop[certOnBoxS[cond, tailBox, sg], "F"]];
   <|"lo" -> lo, "hi" -> hi, "sgn" -> sg, "pieces" -> SortBy[pieces, First], "fails" -> fails, "tail" -> tail|>];
(* the cover of [grid_1, grid_last] by pieces (bisected up to maxDepth times where needed) and the tail box [T1, infinity) *)
certifyCond[cond_, grid_, T1_, maxDepth_, boxes_] := Module[{pieces = {}, fails = {}, rec, tail},
   rec[ta_, tb_, d_] := Module[{r = certOnBox[cond, If[KeyExistsQ[boxes, {ta, tb}], boxes[{ta, tb}], boxPiece[ta, tb]]]},
      If[r["ok"], AppendTo[pieces, {ta, tb, d, r["lb"]}],
       If[d < maxDepth, rec[ta, (ta + tb)/2, d + 1]; rec[(ta + tb)/2, tb, d + 1], AppendTo[fails, {ta, tb, d, r["lb"]}]]]];
   Do[rec[grid[[i]], grid[[i + 1]], 0], {i, Length[grid] - 1}];
   tail = certOnBox[cond, boxes["tail"]];
   <|"pieces" -> SortBy[pieces, First], "fails" -> fails, "tail" -> KeyDrop[tail, "F"]|>];
tilesQ[pieces_, a_, b_] := pieces =!= {} && pieces[[1, 1]] == a && pieces[[-1, 2]] == b && AllTrue[Range[Length[pieces] - 1], pieces[[#, 2]] == pieces[[# + 1, 1]] &];

(* ============================== numerical truth (NOT a certificate) ============================== *)
truthData := truthData = Global`pkgGet[truthFile];
ell1Num[j_, t_, p_] := N[bnd[j]["ell1"][t], p];
(* the continued logarithms at time t from the 400-digit roots: ell1_b + 2 pi i N_b + Log(u_b e^{-ell1_b}) *)
truthElls[t_, Nuse_] := Table[Module[{e1 = ell1Num[j, t, 200]}, e1 + 2 Pi I Nuse[[j]] + Log[truthData["u"][t][cornerJ[j]] Exp[-e1]]], {j, nL}];
(* the true margin and its normalised value F = M/(t^k s^m) from deviations d_j = ell_j - P0_j *)
trueM[nm_, ells_, t_] := Module[{rules},
   rules = Join[Flatten[Table[Module[{d = ells[[j]] - (levJ[j] t + avec[j] . Log[{2, 3, 5}] + I Pi yJ[j])}, {xx[j] -> Re[d], yy[j] -> Im[d]}], {j, nL}]],
     {tt -> t, pp -> Pi, lg2 -> Log[2], lg3 -> Log[3], lg5 -> Log[5]}];
   N[nm["expr"] /. rules, 120]];
trueF[nm_, ells_, t_] := trueM[nm, ells, t]/(t^nm["k"] Exp[-t/2]^nm["m"]);
