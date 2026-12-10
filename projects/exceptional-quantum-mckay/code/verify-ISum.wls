#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   verify-ISum.wls  [N]                             N = 4, 5, 6 or 7 (default 7)

   Machine check of the closed form of J0 = J^OP in mirror coordinates, main.tex Section 11.4 "Closed form in
   mirror coordinates" (ssec:isum): eq:ycoords, eq:Wy, Lemma lem:mirrorA, Proposition prop:isum.  The
   proposition and the lemma are implemented in isum-formula.wl (which reads no files and no J data).  In exact
   arithmetic this script checks the claims of Remark rmk:isumcheck:
     (a) the mirror map of lem:mirrorA as implemented (aMirror) against the definition eq:ycoords
         (y_a = e1, y_m1 = e2 + 6, y_b = sqrt(-omega_-) + sqrt(omega_+), y_ab = sqrt(-omega_-) - sqrt(omega_+), where
         K_i = k_i + 1/k_i with log k_i as in Sec. 11.1, e_i elementary symmetric in K_1..K_4, omega_+ = prod(2-K_i)/4,
         omega_- = -prod(2+K_i)/4), as power series through total degree 8, including the branch of the square roots
         (y_g = x_g + O(x^2)); eq:Wy symbolically;
     (b) the closed forms prop:isum (i), (ii) against the outer-region expansion in its proof (multinomial expansion
         of W^h, the finite-part integrals I(a; rho) of lem:Ired, reduction to the families eq:families), for all
         n with |n| <= 8;
     (c) J^c = sum_n I^c_n y(x)^n against J^OP, every coefficient of total degree <= min(N, 6), exactly;
     (d) (N = 7 only) every coefficient of degree 7 against J^OP and against Formula B (prop:betasum,
         betasum-formula.wl with bN = 7), exactly;
   and the negative controls (a changed mirror-map coefficient; a shifted Pochhammer symbol in (i) and in (ii);
   permuted components; triality applied wrongly; a perturbed J^OP datum), each of which must be detected.
   Also (marked "extra"): isum-formula.wl = prop:isum as printed; the examples after prop:isum; the triality
   covariance of the mirror map; eq:ycoords at three numerical points; rmk:isum(c).

   J^OP is computed here from the quantum differential equation of Y by the integrator of jop-direct.wls (Type E
   CRC scratchpad, periods/qde-direct/), whose Secs 1-3 are copied in Sec. 4 below with NJ = N (changes: section
   titles renumbered; the variable J renamed Jq).  Inputs: QH(Y) (Bryan-Gholampour three-point functions and
   pairing, main_D.tex) transported to the orbifold flat coordinates x by the affine map eq:BG_affine / eq:BG_D4,
   exact arithmetic over Q(zeta8), integrated degree by degree from OP with J(0) = z 1_0, dJ/dx_g(0) = 1_g.  This is
   eq:QDEtw of main.tex written in main_D.tex's conventions (dictionary of rmk:dictD); verify-BetaSum.wls checks
   through degree 6 that it agrees with makeJ0 of verify-JKpullback.wls.  It is used here because it is fast
   (seconds at degree 7; makeJ0 needs one to two minutes already at degree 6).

   Conventions: components [a], [b], [ab], [-1], 0 (coefficients of 1_[a], 1_[b], 1_[ab], 1_[-1], 1_0);
   coordinates x = (x_[a], x_[b], x_[ab], x_[-1]) (xa, xb, xab, xm1 in Sec. 4; xA, xB, xAB, xM in isum-formula.wl);
   nu = 1, h = hbar = 2/z.

   RUN   wolframscript -file verify-ISum.wls [N]
         Needs isum-formula.wl and betasum-formula.wl in the folder of this script.  Writes no files.
         Prints one PASS/FAIL line per check and ALL CHECKS PASSED or "n FAILED"; exit status 0 if all
         checks pass, 1 otherwise (2 on a bad argument).
   ========================================================================== *)

$nFail = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]},
   If[! ok, $nFail++]; Print[If[ok, "PASS  ", "FAIL  "], label]; ok];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 66 - StringLength[s]]]]);
SetAttributes[timed, HoldRest];
timed[label_, expr_] := Module[{t, r}, {t, r} = AbsoluteTiming[expr];
   Print["    [", label, ": ", ToString[NumberForm[N[t], {8, 1}]], " s]"]; r];
istr[e_] := ToString[e, InputForm];
t0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - t0];
pad[x_, w_] := StringPadLeft[ToString[x], w];
prow[l_List] := Print[StringJoin[pad[#, 11] & /@ l]];
finish[] := (Print[""]; Print[StringRepeat["=", 70]]; Print["total time ", tm[], " s"];
   If[$nFail == 0, Print["ALL CHECKS PASSED"], Print[ToString[$nFail], " FAILED"]];
   Print[StringRepeat["=", 70]]; Exit[If[$nFail == 0, 0, 1]]);
eqQ[a_, b_] := Together[a - b] === 0;

NDEG = If[Length[$ScriptCommandLine] > 1, ToExpression[$ScriptCommandLine[[2]]], 7];
If[! MemberQ[{4, 5, 6, 7}, NDEG],
  Print["usage: wolframscript -file verify-ISum.wls [N]     (N = 4, 5, 6 or 7; default 7)"]; Exit[2]];
NB = 8;                       (* (a): mirror map through degree 8;  (b): all n with |n| <= 8 *)
HERE = If[StringQ[$InputFileName] && $InputFileName =!= "", DirectoryName[$InputFileName], Directory[]];
ISUM = FileNameJoin[{HERE, "isum-formula.wl"}];
BSUM = FileNameJoin[{HERE, "betasum-formula.wl"}];
Print["verify-ISum.wls: the closed form of J0 in mirror coordinates (main.tex Sec. 11.4) against J0, degree <= ", NDEG];
Print["  ", $Version];
If[! check["project files present in " <> HERE <> ": isum-formula.wl, betasum-formula.wl",
    AllTrue[{ISUM, BSUM}, FileExistsQ]], finish[]];
Print["  SHA256 isum-formula.wl    ", FileHash[ISUM, "SHA256", All, "HexString"]];
Print["  SHA256 betasum-formula.wl ", FileHash[BSUM, "SHA256", All, "HexString"]];
comps = {"[a]", "[b]", "[ab]", "[-1]", "0"};
monos[d_] := Select[Tuples[Range[0, d], 4], Total[#] <= d &];
monosNB = monos[NB];

(* ========================================================================== *)
section["0. isum-formula.wl"];

isumText = StringReplace[ReadString[ISUM], "\r\n" -> "\n"];
isumCode = StringDrop[isumText, StringPosition[isumText, "*)", 1][[1, 2]]];
badTok = Select[{"Get[", "Import[", "Read[", "ReadList[", "ReadString[", "OpenRead[", "Needs[", "<<", "FileNameJoin[",
    "$InputFileName", "BinaryRead"}, StringContainsQ[isumCode, #] &];
check["isum-formula.wl reads no files: no file-reading call in its code (after the header comment); found " <> istr[badTok],
  badTok === {}];
timed["Get isum-formula.wl", Get[ISUM]];
check["isum-formula.wl defines Igen, aMirror, aJpoly, ansatzA",
  AllTrue[{Igen, aMirror, aJpoly, ansatzA}, DownValues[#] =!= {} &]];
xs = aXv;                                        (* {xA, xB, xAB, xM} = x_[a], x_[b], x_[ab], x_[-1] *)

(* ========================================================================== *)
section["1. (extra) prop:isum as printed in main.tex = Igen of isum-formula.wl"];

(* Transcription of prop:isum from the LaTeX, independent of the code of isum-formula.wl.  Pochhammer symbols by
   their definition in Sec. 11.1, (a)_k = Gamma(a+k)/Gamma(a) for all integers k.  ctl = 1 (control only) replaces
   (1/2 - h/2)_floor(N/2) by (3/2 - h/2)_floor(N/2) in I^[-1]. *)
tPoch[a_, k_Integer] := FunctionExpand[Gamma[a + k]/Gamma[a]];
tA[P_, r_] := 2^(P - 2 r - 1) Binomial[P - r - 1, r];                        (* 0 <= r <= (P-1)/2 *)
tAt[P_, r_] := If[P == 0, 1, 2^(P - 2 r - 1) P/(P - r) Binomial[P - r, r]];   (* 0 <= r <= P/2, At_0 = 1 if P = 0 *)
tRA[P_] := Range[0, Floor[(P - 1)/2]]; tRAt[P_] := Range[0, Floor[P/2]];
tI[c_String, n_List, ctl_: 0] := tI[c, n, ctl] = Module[{na, nb, nab, nm, M, NN, n4s, j, P, Phi, w, rw, s = 0},
   {na, nb, nab, nm} = n;
   Which[
    c === "[b]", tI["[a]", n[[{2, 1, 3, 4}]], ctl],                              (* (iii) *)
    c === "[ab]", tI["[a]", n[[{3, 2, 1, 4}]], ctl],
    OddQ[nb - nab], 0,
    c === "[a]" && EvenQ[na + nb], 0,
    (c === "[-1]" || c === "0") && OddQ[na - nb], 0,
    True,
    M = (nb + nab)/2; NN = na + nm + M;
    n4s = Select[Range[0, Min[nb, nab]], EvenQ[# - nb] &];
    Do[j = na + n4; P = j/2 + M; Phi = na! nm! ((nb - n4)/2)! ((nab - n4)/2)! n4!;
     Switch[c,
      "[a]", s += (-1)^(NN + 1)/Phi Sum[2^(j - M - NN - l) Binomial[(j - 1)/2, l] tPoch[1/2, l - M] tPoch[1/2 - h, NN + M - l - 1],
         {l, 0, (j - 1)/2}],
      "[-1]", {w, rw} = If[EvenQ[NN], {tA, tRA[P]}, {tAt, tRAt[P]}];
       s += (-1)^(NN + 1) 2^(j/2 - M)/Phi Sum[tPoch[1/2, r - M] w[P, r] tPoch[1/2 + ctl - h/2, Floor[NN/2]]
           tPoch[1/2 - h/2, Ceiling[NN/2] + M - r - 1], {r, rw}],
      "0", {w, rw} = If[EvenQ[NN], {tAt, tRAt[P]}, {tA, tRA[P]}];
       s += -(2/h) (-1)^(NN + 1) 2^(j/2 - M)/Phi Sum[tPoch[1/2, r - M] w[P, r] tPoch[-h/2, Ceiling[NN/2]]
           tPoch[-h/2, Floor[NN/2] + M - r], {r, rw}]],
     {n4, n4s}];
    Together[s]]];
trRes = Flatten[Table[{c, n, eqQ[tI[c, n], Igen[c, n]], Igen[c, n] =!= 0}, {c, comps}, {n, monosNB}], 1];
Do[With[{s = Select[trRes, Total[#[[2]]] == d &]},
   Print["   |n| = ", d, ": ", Count[s, {_, _, True, _}], "/", Length[s], " (c, n) agree, ", Count[s, {_, _, _, True}], " nonzero"]],
  {d, 0, NB}];
check["(extra) isum-formula.wl implements prop:isum (i)-(iii) as printed: all " <> ToString[Length[trRes]] <>
   " (c, n), |n| <= 8, agree (" <> ToString[Count[trRes, {_, _, _, True}]] <> " nonzero)", AllTrue[trRes, #[[3]] &]];
check["(extra) examples after prop:isum: I^0_0 = 2/h, I^[a]_(1,0,0,0) = I^[-1]_(0,0,0,1) = 1, I^[-1]_(2,0,0,0) = (h-1)/2, " <>
   "and J^[-1] = x_m1 + (x_a^2 + x_b^2 + x_ab^2)/z + O(x^3)",
  eqQ[Igen["0", {0, 0, 0, 0}], 2/h] && Igen["[a]", {1, 0, 0, 0}] === 1 && Igen["[-1]", {0, 0, 0, 1}] === 1 &&
   eqQ[Igen["[-1]", {2, 0, 0, 0}], (h - 1)/2] &&
   Expand[(aJpoly["[-1]", 2] /. h -> 2/z) - (xM + (xA^2 + xB^2 + xAB^2)/z)] === 0];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["2. (a) The mirror map: lem:mirrorA (as implemented) = eq:ycoords; eq:Wy"];

gser[f_, d_] := Expand[ExpToTrig[Normal[Series[f /. Thread[xs -> grd xs], {grd, 0, d}]]]];   (* grd = degree marker *)
gtr[p_, d_] := Expand[p] /. grd^k_ /; k > d -> 0;
deg[p_, k_] := Coefficient[Expand[p], grd, k];
zeroP[p_] := Module[{e = Expand[p /. grd -> 1]}, e === 0 || AllTrue[Last /@ CoefficientRules[e, xs], RootReduce[#] === 0 &]];
nterms[p_] := Length[CoefficientRules[Expand[p /. grd -> 1], xs]];
yI = timed["aMirror[8]", aMirror[NB] /. aEp -> grd];                  (* the implementation, graded *)
(* lem:mirrorA as printed *)
Sg = 2 Sqrt[2] Sin[# /(2 Sqrt[2])] & /@ xs[[1 ;; 3]];  vs = Cos[xM/4] + Sin[xM/4];
yLem = {vs Sg[[1]] + Sg[[2]] Sg[[3]]/2, vs Sg[[2]] + Sg[[1]] Sg[[3]]/2, vs Sg[[3]] + Sg[[1]] Sg[[2]]/2,
   2 Sin[xM/2] + (Sg[[1]]^2 + Sg[[2]]^2 + Sg[[3]]^2)/2 + vs Sg[[1]] Sg[[2]] Sg[[3]]/2};
check["(extra) aMirror = the formulas of lem:mirrorA as printed, through degree 8", AllTrue[gser[#, NB] & /@ yLem - yI, zeroP]];
(* eq:ycoords from the definition: K_i = k_i + 1/k_i, log k_i of Sec. 11.1 *)
cc = I/(2 Sqrt[2]);
logk = {-Pi I + cc (xB + xAB), -3 Pi I/4 + cc xA + I xM/4, -Pi I/4 + cc xA - I xM/4, cc (xB - xAB)};
Kd = timed["K_i = k_i + 1/k_i through degree 9", gser[Exp[#] + Exp[-#], NB + 1] & /@ logk];
e1d = Total[Kd]; e2d = gtr[Sum[Kd[[i]] Kd[[j]], {i, 4}, {j, i + 1, 4}], NB + 1];
ald = gtr[gtr[gtr[(2 - Kd[[1]]) (2 - Kd[[2]]), NB + 1] (2 - Kd[[3]]), NB + 1] (2 - Kd[[4]]), NB + 1]/4;
bed = -gtr[gtr[gtr[(2 + Kd[[1]]) (2 + Kd[[2]]), NB + 1] (2 + Kd[[3]]), NB + 1] (2 + Kd[[4]]), NB + 1]/4;
Print["   terms through degree 8: e1 ", nterms[gtr[e1d, NB]], ", e2 + 6 ", nterms[gtr[e2d + 6, NB]], ";  through degree 9: omega_+ ",
  nterms[ald], ", omega_- ", nterms[bed], ";  degree-8 terms of y: ", nterms[deg[#, NB]] & /@ yI];
check["(a) orbifold point: e1 = 0, e2 = -6, omega_+ = omega_- = 0 at x = 0; e1, e2, omega_+, omega_- have rational Taylor coefficients",
  zeroP[deg[e1d, 0]] && zeroP[deg[e2d, 0] + 6] && zeroP[deg[ald, 0]] && zeroP[deg[bed, 0]] &&
   FreeQ[Expand[{e1d, e2d, ald, bed}], Complex | Power[_, _Rational]]];
check["(a) y_a = e1 through total degree 8", zeroP[gtr[e1d, NB] - yI[[1]]]];
check["(a) y_m1 = e2 + 6 through total degree 8", zeroP[gtr[e2d + 6, NB] - yI[[4]]]];
sBI = (yI[[2]] + yI[[3]])/2; sAI = (yI[[2]] - yI[[3]])/2;
check["(a) ((y_b + y_ab)/2)^2 = -omega_- through total degree 9 (y through degree 8 determines the square through degree 9)",
  zeroP[gtr[sBI^2 + bed, NB + 1]]];
check["(a) ((y_b - y_ab)/2)^2 = omega_+ through total degree 9", zeroP[gtr[sAI^2 - ald, NB + 1]]];
check["(a) branch: y_g = x_g + O(x^2) for g = a, b, ab, -1 (so (y_b +- y_ab)/2 = (x_b +- x_ab)/2 + O(x^2), nonzero linear parts)",
  Table[deg[yI[[g]], 0], {g, 4}] === {0, 0, 0, 0} && Table[Expand[deg[yI[[g]], 1] - xs[[g]]], {g, 4}] === {0, 0, 0, 0}];
Print["   => y_b = sqrt(-omega_-) + sqrt(omega_+), y_ab = sqrt(-omega_-) - sqrt(omega_+) through degree 8 with the branch y_g = x_g + O(x^2):"];
Print["      if s^2 = t^2 mod degree 10 and s, t have the same nonzero linear part L, then (s - t)(s + t) = 0 mod degree 10"];
Print["      with s + t = 2L + ..., so s - t has no term of degree < 9."];
(* controls of (a) *)
Module[{brs = {{"sqrt(-omega_-) -> -sqrt(-omega_-)", -sBI, sAI}, {"sqrt(omega_+) -> -sqrt(omega_+)", sBI, -sAI}}},
  Do[Module[{yb2 = b[[2]] + b[[3]], yab2 = b[[2]] - b[[3]]},
     check["(a) control: the other branch (" <> b[[1]] <> ") still squares to -omega_-, omega_+ but violates y_g = x_g + O(x^2)",
      zeroP[gtr[b[[2]]^2 + bed, NB + 1]] && zeroP[gtr[b[[3]]^2 - ald, NB + 1]] &&
       ! (Expand[deg[yb2, 1] - xB] === 0 && Expand[deg[yab2, 1] - xAB] === 0)]], {b, brs}]];
check["(a) control: the mirror map with one changed coefficient (aMirror[8, 1/7]: + x_a x_m1/7 in y_a) fails y_a = e1",
  ! zeroP[gtr[e1d, NB] - (aMirror[NB, 1/7] /. aEp -> grd)[[1]]]];
(* triality covariance (used for prop:isum (iii)) *)
yI1 = Expand[yI /. grd -> 1];
triOK[p_] := Module[{rule = Table[xs[[p[[g]]]] -> xs[[g]], {g, 3}]},
   Expand[Table[yI1[[Join[p, {4}][[g]]]] /. rule, {g, 4}] - yI1] === {0, 0, 0, 0}];
check["(extra) lem:mirrorA: x -> y commutes with the 6 permutations of {a, b, ab} (acting on the indices of x and y), degree 8",
  AllTrue[Permutations[{1, 2, 3}], triOK]];
check["(extra) control: permuting the indices of x only (a <-> b) is not a symmetry of y",
  Expand[(yI1 /. {xA -> xB, xB -> xA}) - yI1] =!= {0, 0, 0, 0}];
(* numerical: eq:ycoords at three real points (principal square roots; x_b > |x_ab| makes both roots positive) *)
ptsA = {{1/5, 3/10, 1/7, -1/4}, {-2/9, 1/4, -1/6, 1/3}, {3/11, 2/5, 3/10, 1/8}};
numA = Table[Module[{r = Thread[xs -> pt], Kn, e1n, e2n, aln, ben, ok},
    Kn = N[(Exp[#] + Exp[-#]) & /@ (logk /. r), 60];
    e1n = Total[Kn]; e2n = Sum[Kn[[i]] Kn[[j]], {i, 4}, {j, i + 1, 4}];
    aln = Times @@ (2 - Kn)/4; ben = -Times @@ (2 + Kn)/4;
    ok = Max[Abs[Im[{aln, ben}]]] < 10^-50 && Re[aln] > 0 && Re[-ben] > 0;
    ok && Max[Abs[N[yLem /. r, 60] - {e1n, Sqrt[Re[-ben]] + Sqrt[Re[aln]], Sqrt[Re[-ben]] - Sqrt[Re[aln]], e2n + 6}]] < 10^-45],
   {pt, ptsA}];
check["(extra) lem:mirrorA = eq:ycoords as functions at 3 real points with x_b > |x_ab| (60 digits, error < 1e-45)", And @@ numA];
(* the identities displayed in the proof of lem:mirrorA, as power series through degree 8 *)
Module[{u1 = (xB + xAB)/(2 Sqrt[2]), u4 = (xB - xAB)/(2 Sqrt[2]), th2 = 3 Pi/4 - xA/(2 Sqrt[2]) - xM/4,
   th3 = Pi/4 - xA/(2 Sqrt[2]) + xM/4, sBh, sAh, ids},
  sBh = 8 Sin[u1/2] Cos[u4/2] Cos[th2/2] Cos[th3/2]; sAh = 8 Cos[u1/2] Sin[u4/2] Sin[th2/2] Sin[th3/2];
  ids = {gtr[Kd, NB] - (gser[#, NB] & /@ {-2 Cos[u1], 2 Cos[th2], 2 Cos[th3], 2 Cos[u4]}),
    gtr[Kd[[1]] + Kd[[4]], NB] - gser[Sg[[2]] Sg[[3]]/2, NB],
    gtr[Kd[[2]] + Kd[[3]], NB] - gser[vs Sg[[1]], NB],
    gtr[Kd[[1]] Kd[[4]], NB] - gser[-4 + (Sg[[2]]^2 + Sg[[3]]^2)/2, NB],
    gtr[Kd[[2]] Kd[[3]], NB] - gser[-2 + Sg[[1]]^2/2 + 2 Sin[xM/2], NB],
    gser[sBh, NB] - sBI, gser[sAh, NB] - sAI,
    gser[sBh + sAh - (2 Sqrt[2] vs Sin[(u1 + u4)/2] + 4 Sin[xA/(2 Sqrt[2])] Sin[(u1 - u4)/2]), NB],
    gser[sBh - sAh - (2 Sqrt[2] vs Sin[(u1 - u4)/2] + 4 Sin[xA/(2 Sqrt[2])] Sin[(u1 + u4)/2]), NB]};
  check["(extra) the identities in the proof of lem:mirrorA (K_i = -2cos u1, 2cos th2, 2cos th3, 2cos u4; K1+K4, K2+K3, K1K4, " <>
    "K2K3; the half-angle products = (y_b +- y_ab)/2; sqrt(-omega_-) +- sqrt(omega_+)), as power series through degree 8",
   AllTrue[Flatten[ids], zeroP]]];
(* eq:Wy, symbolically *)
Kk = {K1s, K2s, K3s, K4s}; kp = {k1s, k2s, k3s, k4s};
E1s = Total[Kk]; E2s = Sum[Kk[[i]] Kk[[j]], {i, 4}, {j, i + 1, 4}];
alS = Times @@ (2 - Kk)/4; beS = -Times @@ (2 + Kk)/4;
Wmu = Times @@ ((muS - kp) (muS - 1/kp))/(muS^2 (muS^2 - 1)^2);
Wlam[lm_] := Times @@ (lm - Kk)/(lm^2 - 4);
Wy[lm_, ya_, yb_, yab_, ym_] := lm^2 - 2 - ya lm + ym + (yb^2 + yab^2 - yb yab lm)/(lm^2 - 4);
check["(a) eq:Wbetasum = prod(xi - K_i)/(xi^2 - 4) with xi = mu + 1/mu, K_i = k_i + 1/k_i (symbolic)",
  Together[Wmu - (Wlam[muS + 1/muS] /. Thread[Kk -> kp + 1/kp])] === 0];
check["(a) prod(xi - K_i)/(xi^2 - 4) = xi^2 - e1 xi + (e2 + 4) + omega_+/(xi - 2) + omega_-/(xi + 2) (symbolic)",
  Together[Wlam[lamS] - (lamS^2 - E1s lamS + E2s + 4 + alS/(lamS - 2) + beS/(lamS + 2))] === 0];
(* with y_b = s + t, y_ab = s - t, s^2 = -omega_-, t^2 = omega_+ *)
check["(a) y_b^2 + y_ab^2 = 2(omega_+ - omega_-), y_b y_ab = -(omega_+ + omega_-), and eq:Wy = the partial fractions (symbolic in e1, e2, s, t)",
  Expand[(sqS + sqT)^2 + (sqS - sqT)^2 - 2 (sqT^2 - (-sqS^2))] === 0 && Expand[(sqS + sqT) (sqS - sqT) + (sqT^2 + (-sqS^2))] === 0 &&
   Together[Wy[lamS, e1S, sqS + sqT, sqS - sqT, e2S + 6] - (lamS^2 - e1S lamS + e2S + 4 + sqT^2/(lamS - 2) - sqS^2/(lamS + 2))] === 0];
check["(a) control: eq:Wy with + y_b y_ab xi in place of - y_b y_ab xi is not the partial fractions",
  Together[Wy[lamS, e1S, sqS + sqT, sqS - sqT, e2S + 6] + 2 (sqS + sqT) (sqS - sqT) lamS/(lamS^2 - 4) -
     (lamS^2 - e1S lamS + e2S + 4 + sqT^2/(lamS - 2) - sqS^2/(lamS + 2))] =!= 0];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["3. (b) prop:isum (i), (ii) = the outer-region expansion of its proof, all n with |n| <= 8"];

check["(b) mu = -e^v gives xi = -2 cosh v = -2C, and eq:Wy at xi = -2C is " <>
   "2 cosh 2v + 2 y_a C + y_m1 + (y_b^2 + y_ab^2 + 2 y_b y_ab C)/(4(C^2 - 1)) (cosh 2v = 2C^2 - 1)",
  Expand[TrigToExp[(-Exp[vS] + 1/(-Exp[vS])) + 2 Cosh[vS]]] === 0 &&
   Together[Wy[-2 oC, Ya, Yb, Yab, Ym] - (2 (2 oC^2 - 1) + 2 Ya oC + Ym + (Yb^2 + Yab^2 + 2 Yb Yab oC)/(4 (oC^2 - 1)))] === 0];
(* the multinomial expansion displayed in the proof, on the integrand: W = W0 (1 + delta/W0), W0 = 2 cosh 2v (symbol oW0),
   delta = 2 y_a C + y_m1 + oq (y_b^2 + y_ab^2 + 2 y_b y_ab C), oq = 1/(4 (C^2 - 1)) *)
falling[x_, k_] := Product[x - i, {i, 0, k - 1}];
dltG = (2 Ya oC + Ym + oq (Yb^2 + Yab^2 + 2 Yb Yab oC)) /. {Ya -> grd Ya, Yb -> grd Yb, Yab -> grd Yab, Ym -> grd Ym};
serW = Module[{pw = 1, s = 1}, Do[pw = gtr[pw dltG, NB]; s += falling[h, k]/k! oW0^(-k) pw, {k, 1, NB}]; Expand[s]];
serWd = Table[Coefficient[serW, grd, d], {d, 0, NB}];
lhsW[n_] := Module[{e = serWd[[Total[n] + 1]]}, Do[e = Coefficient[e, {Ya, Yb, Yab, Ym}[[i]], n[[i]]], {i, 4}]; e];
rhsW[n_] := Module[{na, nb, nab, nm, M, NN},
   {na, nb, nab, nm} = n;
   If[OddQ[nb - nab], 0, M = (nb + nab)/2; NN = na + nm + M;
    Sum[falling[h, NN]/(na! nm! ((nb - n4)/2)! ((nab - n4)/2)! n4!) 2^(na + n4) oW0^(-NN) oC^(na + n4) oq^M,
     {n4, Select[Range[0, Min[nb, nab]], EvenQ[# - nb] &]}]]];
mnRes = Table[{eqQ[lhsW[n], rhsW[n]], rhsW[n] =!= 0}, {n, monosNB}];
check["(b) the displayed multinomial expansion of W^h (factor (2 cosh 2v)^(h-N) C^j (C^2-1)^-M, coefficient " <>
   "h(h-1)...(h-N+1) 2^(n_a+n_4) 4^-M / Phi) = the coefficient of y^n, all " <> ToString[Length[monosNB]] <> " n (" <>
   ToString[Count[mnRes, {_, True}]] <> " nonzero)", AllTrue[mnRes, First]];
check["(b) the identities sum_k C(P,2k+1)C(k,r) = 2^(P-2r-1)C(P-r-1,r), sum_k C(P,2k)C(k,r) = 2^(P-2r-1)P/(P-r)C(P-r,r) " <>
   "(A_r, At_r in their ranges, 0 outside), P <= 30",
  And @@ Flatten[Table[Sum[Binomial[P, 2 k + 1] Binomial[k, r], {k, 0, P}] == If[r <= (P - 1)/2, tA[P, r], 0], {P, 0, 30}, {r, 0, P}]] &&
   And @@ Flatten[Table[Sum[Binomial[P, 2 k] Binomial[k, r], {k, 0, P}] == If[r <= P/2, tAt[P, r], 0], {P, 0, 30}, {r, 0, P}]]];

(* ---- outer-region machinery: a-period.wl (Type E CRC scratchpad, periods/ansatz/) with symbols renamed (prefix o),
   the Ired terms written as in lem:Ired, blocks memoised.  I(a; rho) = (1/2) FP int_R (2 cosh 2v)^a rho(cosh v) dv. ---- *)
oLt[e_] := Module[{ex = Expand[e]}, If[ex === 0, {}, If[Head[ex] === Plus, List @@ ex, {ex}]]];
oLS[e_, x_, f_] := Total[(# /. x -> 1) f[Exponent[#, x]] & /@ oLt[e]];
oSubsL[e_, rule_, x_] := Module[{t = Together[e]},
   Expand[Apart[Together[Expand[Numerator[t] /. rule]/Expand[Denominator[t] /. rule]], x]]];
oIred[a_, r_] := Module[{re, ro, rho, rhoe, rhoo},
   re = Together[(r + (r /. oC -> -oC))/2]; ro = Together[(r - (r /. oC -> -oC))/(2 oC)];
   rho = oSubsL[re, oC -> Sqrt[(1 + oD)/2], oD];
   rhoe = Together[(rho + (rho /. oD -> -oD))/2]; rhoo = Together[(rho - (rho /. oD -> -oD))/(2 oD)];
   oLS[oSubsL[ro, oC -> Sqrt[1 + oX^2], oX], oX, 2^(a - #/2 - 3/2) Beta[#/2 + 1/2, -a - #/2 - 1/2] &] +      (* alpha_p, X^(2p) *)
    oLS[oSubsL[rhoo, oD -> Sqrt[1 + oX^2], oX], oX, 2^(a - 2) Beta[#/2 + 1/2, -a/2 - #/2 - 1/2] &] +       (* beta_p *)
    oLS[oSubsL[rhoe, oD -> Sqrt[1 + oX], oX], oX, 2^(a - 2) Beta[# + 1/2, -a/2 - #] &]];                    (* gamma_p, Y^p *)
oPoch[a_, n_Integer] := If[n >= 0, Product[a + i, {i, 0, n - 1}], 1/Product[a - i, {i, 1, -n}]];
oGRed[arg_] := Module[{cf = Coefficient[Expand[arg], h], y0 = Expand[arg] /. h -> 0, b0, n},
   If[cf === 0, Gamma[arg], b0 = y0 - Floor[y0]; n = Floor[y0]; oGm[cf, b0] oPoch[cf h + b0, n]]];
oGform[e_] := e /. Beta[x_, y_] :> Gamma[x] oGRed[y]/oGRed[x + y] /. Gamma[a_] /; ! FreeQ[a, h] :> oGRed[a];
(* eq:families, as printed: E_a, E_b, E_-1, E_0 *)
famE = {-2^(h - 3/2) Sqrt[Pi] Gamma[1/2 - h]/Gamma[-h], -I 2^(h - 3/2) Sqrt[Pi] Gamma[1 + h]/Gamma[1/2 + h],
   -2^(h - 2) Sqrt[Pi] Gamma[1/2 - h/2]/Gamma[-h/2], -2^(h - 2) Sqrt[Pi] Gamma[1 - h/2]/Gamma[1/2 - h/2]};
oEG = oGform /@ famE;
oClean[e_] := Together[PowerExpand[Together[e]] /. Power[2, p_] :> 2^Expand[p]];
oFamily[g_] := Module[{f = Select[Range[4], FreeQ[oClean[g/oEG[[#]]], oGm] &]}, If[Length[f] == 1, First[f], $Failed]];
oDecomp[e_] := Module[{p = {0, 0, 0, 0}, ok = True},
   Do[Module[{g = oGform[t], f}, f = oFamily[g];
      If[f === $Failed, ok = False, p[[f]] += oClean[g/oEG[[f]]]]], {t, oLt[e]}];
   If[ok, Together /@ p, $Failed]];
oBlk[NN_, j_, M_] := oBlk[NN, j, M] = oIred[h - NN, oC^j (oC^2 - 1)^(-M)];
oBlkV[NN_, j_, M_] := oBlkV[NN, j, M] = oDecomp[oBlk[NN, j, M]];
(* [y^n] e^{2 pi i h} Pi_1^outer = sum_n4 h(h-1)...(h-N+1)/Phi 2^(n_a+n_4) 4^-M I(h-N; C^j (C^2-1)^-M): {coefficient, block} *)
oTerms[n_List] := Module[{na, nb, nab, nm, M, NN},
   {na, nb, nab, nm} = n;
   If[OddQ[nb - nab], {},
    M = (nb + nab)/2; NN = na + nm + M;
    Table[{falling[h, NN]/(na! nm! ((nb - n4)/2)! ((nab - n4)/2)! n4!) 2^(na + n4) 4^(-M), {NN, na + n4, M}},
     {n4, Select[Range[0, Min[nb, nab]], EvenQ[# - nb] &]}]]];
oTnV[n_] := Module[{ts = oTerms[n], vs},
   If[ts === {}, {0, 0, 0, 0}, vs = oBlkV @@@ ts[[All, 2]];
    If[MemberQ[vs, $Failed], $Failed, Together /@ Total[ts[[All, 1]] vs]]]];
outer = timed["outer-region family vectors for all " <> ToString[Length[monosNB]] <> " n",
   Association[Table[n -> oTnV[n], {n, monosNB}]]];
Print["   distinct blocks I(h-N; C^j (C^2-1)^-M): ", Length[DownValues[oBlkV]] - 1];
check["(b) every Beta term of every block lies in exactly one family of eq:families (no $Failed)", FreeQ[Values[outer], $Failed]];
check["(b) the outer expansion has no E_b part (all " <> ToString[Length[monosNB]] <> " n)", AllTrue[Values[outer], #[[2]] === 0 &]];
resB = Table[With[{v = outer[n]}, {n, v =!= $Failed && eqQ[v[[1]], Igen["[a]", n]], v =!= $Failed && eqQ[v[[3]], Igen["[-1]", n]],
     v =!= $Failed && eqQ[v[[4]], Igen["0", n]], Count[{Igen["[a]", n], Igen["[-1]", n], Igen["0", n]}, Except[0]]}], {n, monosNB}];
prow[{"|n|", "n", "[a] ok", "[-1] ok", "0 ok", "nonzero"}];
Do[With[{s = Select[resB, Total[#[[1]]] == d &]},
   prow[{d, Length[s], Count[s[[All, 2]], True], Count[s[[All, 3]], True], Count[s[[All, 4]], True], Total[s[[All, 5]]]}]], {d, 0, NB}];
check["(b) prop:isum (i), (ii): I^[a]_n, I^[-1]_n, I^0_n = the E_a, E_-1, E_0 parts of the outer expansion, all " <>
   ToString[Length[monosNB]] <> " n with |n| <= 8 (" <> ToString[Total[resB[[All, 5]]]] <> " nonzero coefficients)",
  AllTrue[resB, #[[2]] && #[[3]] && #[[4]] &]];
(* numerical cross-check of the family decomposition: Beta sums evaluated directly *)
hNum = {-3/10 + I/5, 2/7 - I/3};
oBlkN[NN_, j_, M_, hv_] := oBlkN[NN, j, M, hv] = N[oBlk[NN, j, M] /. h -> hv, 60];
numB = timed["numerical Beta sums at 2 values of h", Table[AllTrue[hNum, Function[hv,
       Module[{lhs = Total[(#[[1]] /. h -> hv) oBlkN[Sequence @@ #[[2]], hv] & /@ oTerms[n]],
         rhs = N[(famE[[1]] Igen["[a]", n] + famE[[3]] Igen["[-1]", n] + famE[[4]] Igen["0", n]) /. h -> hv, 60]},
        Abs[lhs - rhs] <= 10^-40 (1 + Abs[lhs])]]], {n, monosNB}]];
check["(extra) numerically (60 digits, h = -3/10 + i/5 and 2/7 - i/3): the Beta sum [y^n] e^{2 pi i h} Pi_1^outer = " <>
   "E_a I^[a]_n + E_-1 I^[-1]_n + E_0 I^0_n, all " <> ToString[Length[monosNB]] <> " n", And @@ numB];
(* controls of (b) *)
mb1 = Count[monosNB, n_ /; ! eqQ[outer[n][[1]], Igen["[a]", n, 1]]];
check["(b) control: (1/2 - h) -> (3/2 - h) in (i) (Igen[c, n, 1]) is detected (" <> ToString[mb1] <> " n differ)", mb1 > 0];
mb2 = Count[monosNB, n_ /; ! eqQ[outer[n][[3]], tI["[-1]", n, 1]]];
check["(b) control: (1/2 - h/2)_floor(N/2) -> (3/2 - h/2)_floor(N/2) in (ii) (transcription) is detected (" <> ToString[mb2] <>
   " n differ)", mb2 > 0];
mb3 = Count[monosNB, n_ /; ! (eqQ[outer[n][[3]], Igen["0", n]] && eqQ[outer[n][[4]], Igen["[-1]", n]])];
check["(b) control: I^[-1] and I^0 exchanged is detected (" <> ToString[mb3] <> " n differ)", mb3 > 0];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
(* Sec. 4 = jop-direct.wls Secs 1-3 (NJ = N), copied; section titles renumbered 4.1-4.3, variable J renamed Jq. *)
NJ = NDEG;
QD = NJ - 2;      (* structure constants are expanded through degree QD; J through degree NJ
                     only uses their degree <= NJ - 2 part (see Sec. 4.3) *)
Print[""];
Print["J^OP from the QDE of Y (main_D.tex conventions), through total degree ", NJ,
  "; structure constants through degree ", QD];

xv = {xa, xb, xab, xm1};                         (* x_[a], x_[b], x_[ab], x_[-1] *)
compNames = {"[a]", "[b]", "[ab]", "[-1]", "0"};

(* ---- polynomial helpers (degree = total degree in xv) ---- *)
termsOf[e_] := With[{ex = Expand[e]}, Which[ex === 0, {}, Head[ex] === Plus, List @@ ex, True, {ex}]];
homPart[e_, p_] := Coefficient[Expand[e /. Thread[xv -> $tt xv]], $tt, p];
cutDeg[e_, d_] := With[{ex = Expand[e /. Thread[xv -> $tt xv]]}, Sum[Coefficient[ex, $tt, p], {p, 0, d}]];
coefOf[e_, ex_] := Module[{t = Expand[e]}, Do[t = Coefficient[t, xv[[i]], ex[[i]]], {i, 4}]; t];
exps = Select[Tuples[Range[0, NJ], 4], Total[#] <= NJ &];           (* 70 monomials for NJ = 4 *)

(* ---- Q(zeta8) ---- *)
red[e_] := Expand[Expand[e] //. {zeta8^n_Integer /; n >= 4 :> -zeta8^(n - 4),
                                zeta8^n_Integer /; n < 0 :> -zeta8^(n + 4)}];
invQ[p_] := Module[{g = PolynomialExtendedGCD[red[p], zeta8^4 + 1, zeta8]}, red[g[[2, 1]]/g[[1]]]];
iQ = zeta8^2; sq2Q = zeta8 - zeta8^3;
toC[e_] := e /. zeta8 -> Exp[I Pi/4];
galois[e_] := red[e /. zeta8 -> -zeta8^3];        (* zeta8 -> zeta8^-1: complex conjugation *)
canonQ[e_] := FreeQ[e, zeta8^n_ /; ! (IntegerQ[n] && 1 <= n <= 3)];
fmtE[x_] := If[x == 0, "0", Module[{e = Floor[Log10[Abs[x]]]},
    ToString[NumberForm[N[Abs[x]/10^e], {3, 2}]] <> "e" <> ToString[e]]];
fmtF[x_] := ToString[NumberForm[N[x], {4, 2}]];
istr[e_] := ToString[e, InputForm];

(* ========================================================================== *)
section["4.1 J^OP: inputs from main_D.tex, transcribed, and their consistency"];

(* eq:characters_Q8: rows rho_A, rho_2, rho_B, rho_C, rho_0; columns [a], [b], [ab], [-1], [1] *)
chiMain = {{1, -1, -1, 1, 1}, {0, 0, 0, -2, 2}, {-1, 1, -1, 1, 1}, {-1, -1, 1, 1, 1}, {1, 1, 1, 1, 1}};
clSize = {2, 2, 2, 1, 1}; nG = 8;
chiQ = chiMain[[2]];                  (* Q = rho_2, the defining representation *)
dimRep = chiMain[[1 ;; 4, 5]];        (* dim rho_v, nodes v = 1..4: E1<->rho_A, E2<->rho_2, E3<->rho_B, E4<->rho_C *)
check["character table: sum_g |(g)| chi_v(g) chi_w(g) = |G| delta_vw",
  Table[Sum[clSize[[g]] chiMain[[v, g]] chiMain[[w, g]], {g, 5}], {v, 5}, {w, 5}] === nG IdentityMatrix[5]];
check["chi_Q from a = diag(i,-i), b = [[0,1],[-1,0]]: traces of a, b, ab, -1, 1",
  Module[{a = {{I, 0}, {0, -I}}, b = {{0, 1}, {-1, 0}}},
   {Tr[a], Tr[b], Tr[a . b], Tr[-IdentityMatrix[2]], Tr[IdentityMatrix[2]]} === chiQ]];

(* Cartan matrix in main_D labels, from G_ij = <eps_i, alpha_j^vee> (l.1302), G^T G = C *)
Gm = Table[KroneckerDelta[i, j] - KroneckerDelta[i, j + 1] + KroneckerDelta[i, 3] KroneckerDelta[j, 4],
   {i, 4}, {j, 4}];
Cmat = Transpose[Gm] . Gm;
check["C = G^T G: node 2 is the central node (E_2 = C, l.2442)",
  Cmat === {{2, -1, 0, 0}, {-1, 2, -1, -1}, {0, -1, 2, 0}, {0, -1, 0, 2}}];
check["McKay labelling eq:McKay_labels_D4: (1/|G|) sum_g |(g)| (2 - chi_Q(g)) chi_v(g) chi_w(g) = C_vw",
  Table[Sum[clSize[[g]] (2 - chiQ[[g]]) chiMain[[v, g]] chiMain[[w, g]], {g, 5}]/nG, {v, 4}, {w, 4}] === Cmat];
posRoots = Select[Tuples[Range[0, 2], 4], # . Cmat . # == 2 &];
check["positive roots = the vectors b >= 0 with b.C.b = 2: 12 of them, highest root (1,2,1,1)",
  Length[posRoots] == 12 && MemberQ[posRoots, {1, 2, 1, 1}]];

check["Q(zeta8): zeta8^4 = -1, i^2 = -1, sqrt2^2 = 2, sqrt2 = +Sqrt[2] (branch of l.1201)",
  red[zeta8^4] === -1 && red[iQ^2] === -1 && red[sq2Q^2] === 2 && FullSimplify[toC[sq2Q] - Sqrt[2]] === 0];

(* Bryan-Gholampour matrix: D_vg = |(g)|/|G| sqrt(chi_Q(g) - 2) chi_v(g), sqrt(chi - 2) = i sqrt(2 - chi) *)
sqrtNonneg[2] = sq2Q; sqrtNonneg[4] = 2;
Dmat = Table[red[clSize[[g]]/nG iQ sqrtNonneg[2 - chiQ[[g]]] chiMain[[v, g]]], {v, 4}, {g, 4}];
h8 = red[iQ invQ[2 sq2Q]];                                         (* i/(2 sqrt2) *)
check["inverse in Q(zeta8): (2 sqrt2) * (2 sqrt2)^-1 = 1, and the result is i/(2 sqrt2)",
  red[2 sq2Q invQ[2 sq2Q]] === 1 && FullSimplify[toC[h8] - I/(2 Sqrt[2])] === 0];
DmatPrinted = {{h8, -h8, -h8, iQ/4}, {0, 0, 0, -iQ/2}, {-h8, h8, -h8, iQ/4}, {-h8, -h8, h8, iQ/4}};
check["eq:BG_D4 as printed (l.2449-2459) = the defining formula (eq:coord_resolution_typeD, l.1981)",
  red[Flatten[Dmat - DmatPrinted]] === ConstantArray[0, 16]];

(* affine shift: eq:BG_affine / eq:LR&OP-DN, t_OP = 2 pi i dim(rho_v)/|G|;  q = -t *)
tOP = 2 Pi I dimRep/nG; qOP = -tOP;
check["OP: q_OP = -(pi i/4)(1,2,1,1), as printed at l.2545-2549", qOP === -(Pi I/4) {1, 2, 1, 1}];
check["OP: (log kappa_1..4) from l.2462 = (-pi i, -3 pi i/4, -pi i/4, 0), as printed at l.2547",
  With[{q = qOP}, {q[[1]] + q[[2]] + (q[[3]] + q[[4]])/2, q[[2]] + (q[[3]] + q[[4]])/2,
     (q[[3]] + q[[4]])/2, (q[[4]] - q[[3]])/2}] === {-Pi I, -3 Pi I/4, -Pi I/4, 0}];
sOP = Inverse[Cmat] . qOP;             (* coroot coordinates of OP *)
Print["  s_OP = ", istr[sOP]];

(* e^{-<beta, s_OP>} = e^{pi i m/4} = zeta8^m *)
mOP = Table[((Cmat . b) . sOP)/(-I Pi/4), {b, posRoots}];
check["OP is a regular point: e^{-<beta,s_OP>} = zeta8^m_beta, m_beta = beta.dim integer in 1..7 (never 1)",
  AllTrue[mOP, IntegerQ] && mOP === (# . dimRep & /@ posRoots) && AllTrue[mOP, 1 <= # <= 7 &]];
Print["  m_beta = ", mOP];

(* ========================================================================== *)
section["4.2 J^OP: QH(Y) transported to the orbifold flat coordinates x"];

(*  Y (main_D l.1247-1261), s-coordinates, index 5 = unit 1_Z:
      eta_Y = (-C) (+) 1/(8 nu^2);
      cY(i,j,k) = -nu sum_beta <a_i,b><a_j,b><a_k,b> coth(<b,s>/2)   (i,j,k <= 4, eq:cBG_app);
      cY(1, a, b) = eta_Y(a, b)                                       (classical unit part).
    Affine map: t = D x + t_OP, q = -t, s = C^-1 q, s_5 = x_0;  ds/dx = L = -C^-1 D.
      cX(al,be,ga) = sum Jac_{i al} Jac_{j be} Jac_{k ga} cY(i,j,k)(s(x)),  eta_X = Jac^T eta_Y Jac,
      C_{al be}^ga = cX(al,be,de) eta_X^{de ga}.
    Taylor expansion of coth at OP by hand: e^{-<b,s(x)>} = r e^w with r = zeta8^m_b, w = b.(D x);
      coth = (1 + r e^w)/(1 - r e^w) = -1 + 2 g(w),  g = 1/(1 - r e^w),
      g_0 = 1/(1 - r),  g_n = r/(1 - r) sum_{k<n} g_k/(n-k)!     (from g (1 - r e^w) = 1).        *)

gCoeffs[r_, d_] := Module[{g0 = invQ[1 - r], gs},
   gs = {g0};
   Do[AppendTo[gs, red[r g0 Sum[gs[[k + 1]]/(n - k)!, {k, 0, n - 1}]]], {n, 1, d}];
   gs];
etaY = Table[Which[i <= 4 && j <= 4, -Cmat[[i, j]], i == 5 && j == 5, 1/(nG nu^2), True, 0], {i, 5}, {j, 5}];
etaXprinted = DiagonalMatrix[{1/4, 1/4, 1/4, 1/8, 1/(8 nu^2)}];      (* eq:eta_D4 *)

buildFrob[Dm_, rfun_, d_] := Module[{Lm, Jac, Kb, wb, cY, T1, T2, cX, etaX, etaXinv, Cup},
  Lm = red[-Inverse[Cmat] . Dm];
  Jac = Table[Which[a <= 4 && b <= 4, Lm[[a, b]], a == 5 && b == 5, 1, True, 0], {a, 5}, {b, 5}];
  wb = Table[red[-(Cmat . b) . (Lm . xv)], {b, posRoots}];         (* <b, s(x) - s_OP> = -w *)
  Kb = Table[With[{gs = gCoeffs[rfun[mOP[[r]]], d]},
      red[-1 + 2 Sum[gs[[n + 1]] wb[[r]]^n, {n, 0, d}]]], {r, Length[posRoots]}];
  cY = Table[If[MemberQ[{i, j, k}, 5],
      With[{rest = Delete[{i, j, k}, FirstPosition[{i, j, k}, 5]]}, etaY[[rest[[1]], rest[[2]]]]],
      red[-nu Sum[With[{cb = Cmat . posRoots[[r]]}, cb[[i]] cb[[j]] cb[[k]]] Kb[[r]], {r, Length[posRoots]}]]],
     {i, 5}, {j, 5}, {k, 5}];
  T1 = Table[red[Sum[Jac[[i, al]] cY[[i, j, k]], {i, 5}]], {al, 5}, {j, 5}, {k, 5}];
  T2 = Table[red[Sum[Jac[[j, be]] T1[[al, j, k]], {j, 5}]], {al, 5}, {be, 5}, {k, 5}];
  cX = Table[red[Sum[Jac[[k, ga]] T2[[al, be, k]], {k, 5}]], {al, 5}, {be, 5}, {ga, 5}];
  etaX = red[Transpose[Jac] . etaY . Jac];
  etaXinv = If[FreeQ[etaX, zeta8], Inverse[etaX], ConstantArray[$Failed, {5, 5}]];
  Cup = Table[red[Sum[cX[[al, be, de]] etaXinv[[de, ga]], {de, 5}]], {al, 5}, {be, 5}, {ga, 5}];
  <|"L" -> Lm, "Jac" -> Jac, "w" -> wb, "coth" -> Kb, "cX" -> cX, "etaX" -> etaX, "Cup" -> Cup|>];

rTrue[m_] := red[zeta8^m];
rConj[m_] := red[zeta8^(-m)];
check["1/(1 - r_beta) exact in Q(zeta8) for all 12 roots",
  AllTrue[mOP, red[(1 - rTrue[#]) invQ[1 - rTrue[#]]] === 1 &]];

frob = timed["Y's structure transported to x, through degree " <> ToString[QD], buildFrob[Dmat, rTrue, QD]];
{Lm, Jac, cX, etaX, Cup} = frob /@ {"L", "Jac", "cX", "etaX", "Cup"};
check["the coth arguments: w_beta = beta.(D x) for every root (<b, s(x)> = <b, s_OP> - b.D x)",
  red[frob["w"] - Table[b . (Dmat . xv), {b, posRoots}]] === ConstantArray[0, 12]];
check["all transported data are canonical in Q(zeta8) (zeta8-degree <= 3)", canonQ[{cX, etaX, Cup}]];

(* (b) pairing and unit *)
check["QDE(b) transported pairing Jac^T eta_GW Jac = eta_X of eq:eta_D4 = diag(1/4,1/4,1/4,1/8,1/(8 nu^2))",
  red[Flatten[etaX - etaXprinted]] === ConstantArray[0, 25]];
check["QDE(b) 1_0 is the unit: c(1_0, al, be) = eta_X(al, be) and C_{0 al}^be = delta_al^be",
  red[Flatten[cX[[5]] - etaX]] === ConstantArray[0, 25] &&
   red[Flatten[Cup[[5]] - IdentityMatrix[5]]] === ConstantArray[0, 25]];

(* (a) symmetry, WDVV, potentiality *)
check["QDE(a) c(al,be,ga) totally symmetric (all 125 entries, all permutations)",
  And @@ Flatten[Table[AllTrue[Permutations[{al, be, ga}],
      red[cX[[Sequence @@ #]] - cX[[al, be, ga]]] === 0 &], {al, 5}, {be, 5}, {ga, 5}]]];
check["QDE(a) C_{al be}^ga symmetric in al, be",
  red[Flatten[Cup - Transpose[Cup, {2, 1, 3}]]] === ConstantArray[0, 125]];
wdvv[Cu_, d_] := Module[{bad = 0, nontriv = 0},
  Do[With[{lhs = cutDeg[red[Sum[Cu[[al, be, mu]] Cu[[mu, ga, de]], {mu, 5}]], d],
            rhs = cutDeg[red[Sum[Cu[[be, ga, mu]] Cu[[al, mu, de]], {mu, 5}]], d]},
     If[red[lhs - rhs] =!= 0, bad++]; If[lhs =!= 0, nontriv++]],
   {al, 5}, {be, 5}, {ga, 5}, {de, 5}];
  {bad, nontriv}];
{wBad, wNon} = timed["WDVV", wdvv[Cup, QD]];
check["QDE(a) WDVV (associativity, all 625 index quadruples incl. the unit) through degree " <> ToString[QD] <>
   ": " <> ToString[wBad] <> " violations; " <> ToString[wNon] <> " quadruples have nonzero sides", wBad == 0];
check["QDE(a) potentiality: d_de c(al,be,ga) = d_ga c(al,be,de) (exact on the degree-" <> ToString[QD] <> " jets)",
  And @@ Flatten[Table[red[D[cX[[al, be, ga]], xv[[de]]] - D[cX[[al, be, de]], xv[[ga]]]] === 0,
     {al, 4}, {be, 4}, {ga, 4}, {de, 4}]]];

(* (a) Taylor jets against the exact transcendental structure constants along a ray *)
vRay = {1/7, 2/9, -1/5, 3/11};
cXexact[xnum_] := Module[{Dn = N[toC[Dmat], 80], Jn = N[toC[Jac], 80], sx, cYn, t1, t2},
  sx = Inverse[Cmat] . (qOP - Dn . xnum);                          (* s(x) at the TRUE OP *)
  cYn = Table[If[MemberQ[{i, j, k}, 5],
      With[{rest = Delete[{i, j, k}, FirstPosition[{i, j, k}, 5]]}, etaY[[rest[[1]], rest[[2]]]] /. nu -> 1],
      -Sum[With[{cb = Cmat . b}, cb[[i]] cb[[j]] cb[[k]] Coth[(cb . sx)/2]], {b, posRoots}]],
     {i, 5}, {j, 5}, {k, 5}];
  t1 = Table[Sum[Jn[[i, al]] cYn[[i, j, k]], {i, 5}], {al, 5}, {j, 5}, {k, 5}];
  t2 = Table[Sum[Jn[[j, be]] t1[[al, j, k]], {j, 5}], {al, 5}, {be, 5}, {k, 5}];
  Table[Sum[Jn[[k, ga]] t2[[al, be, k]], {k, 5}], {al, 5}, {be, 5}, {ga, 5}]];
exact1 = cXexact[10^-3 vRay]; exact2 = cXexact[10^-4 vRay];
rayCheck[cXjet_, d_] := Module[{t1, t2, e1, e2, nNon = 0, maxE = 0, minR = Infinity, ok = True},
  t1 = N[toC[cXjet] /. Thread[xv -> 10^-3 vRay] /. nu -> 1, 80];
  t2 = N[toC[cXjet] /. Thread[xv -> 10^-4 vRay] /. nu -> 1, 80];
  Do[e1 = Abs[t1[[al, be, ga]] - exact1[[al, be, ga]]]; e2 = Abs[t2[[al, be, ga]] - exact2[[al, be, ga]]];
   If[e1 > 10^-45, nNon++; maxE = Max[maxE, e1];
    If[e2 > 10^-60, minR = Min[minR, e1/e2]];
    If[! (e1/Max[e2, 10^-70] > 10^(d + 1/2)), ok = False]],
   {al, 5}, {be, 5}, {ga, 5}];
  {ok, nNon, fmtE[maxE], If[minR === Infinity, "inf", fmtF[Log10[minR]]]}];
Do[With[{rc = rayCheck[Map[cutDeg[#, d] &, cX, {3}], d]},
   check["QDE(a) degree-" <> ToString[d] <> " Q(zeta8) jet vs exact coth formula at x = s v, v = " <> istr[vRay] <>
     ": log10[error(s=1e-3)/error(s=1e-4)] >= " <> fmtF[d + 1/2] <> " for all " <> ToString[rc[[2]]] <>
     " non-exact entries (max error " <> rc[[3]] <> " at s = 1e-3; min log10 ratio " <> rc[[4]] <> ")",
    rc[[1]] && rc[[2]] >= 64]],
  {d, NJ - 2, QD}];
check["rationality (a CRC prediction: orbifold GW invariants are rational): the transported jets C_{al be}^ga are zeta8-free",
  FreeQ[Cup, zeta8]];
Print["  (the intermediate data are not: ", Count[frob["coth"], e_ /; ! FreeQ[e, zeta8]],
  " of the 12 coth jets and ", Count[Flatten[Lm], e_ /; ! FreeQ[e, zeta8]], " of the 16 entries of L = ds/dx contain zeta8)"];

(* ========================================================================== *)
section["4.3 J^OP: the QDE, solved degree by degree from OP"];

(*  J^[0] = z 1_0,  J^[1] = sum_g x_g 1_g.  For n >= 0 the degree-n part of the QDE,
        d_g d_h J^[n+2] = H_gh := (1/z) [ C_gh^0 J/z + sum_k C_gh^k d_k J ]^[n],
    involves only J^[<= n+1] and C^[<= n]; J^[n+2] = sum_gh x_g x_h H_gh/((n+2)(n+1)) (Euler),
    and the Hessian of the result is compared with H (this tests the integrability of the data).
    So J through degree NJ needs C only through degree NJ - 2: no truncation error.            *)
solveJ[Cu_, nj_] := Module[{CH, Jd, H, f, integ = True, nChk = 0, nNon = 0},
  CH = Table[homPart[Cu[[g, h, k]], p], {g, 4}, {h, 4}, {k, 5}, {p, 0, nj - 2}];
  Jd[0] = {0, 0, 0, 0, z};
  Jd[1] = Append[xv, 0];
  Do[
   H = Table[red[Sum[CH[[g, h, 5, p + 1]] Jd[n - p][[c]], {p, 0, n}]/z^2 +
        Sum[CH[[g, h, k, p + 1]] D[Jd[n - p + 1][[c]], xv[[k]]], {k, 4}, {p, 0, n}]/z],
     {g, 4}, {h, 4}, {c, 5}];
   f = Table[red[Sum[xv[[g]] xv[[h]] H[[g, h, c]], {g, 4}, {h, 4}]/((n + 2) (n + 1))], {c, 5}];
   Do[nChk++; If[H[[g, h, c]] =!= 0, nNon++];
    If[red[D[f[[c]], xv[[g]], xv[[h]]] - H[[g, h, c]]] =!= 0, integ = False], {g, 4}, {h, 4}, {c, 5}];
   Jd[n + 2] = f, {n, 0, nj - 2}];
  <|"J" -> Table[Sum[Jd[n][[c]], {n, 0, nj}], {c, 5}], "integ" -> integ, "nChk" -> nChk, "nNon" -> nNon|>];

sol = timed["J through degree " <> ToString[NJ], solveJ[Cup, NJ]];
Jq = sol["J"];
check["QDE(c) integrable at every step: Hess(J^[n+2]) = H_gh for n = 0.." <> ToString[NJ - 2] <> " (" <>
   ToString[sol["nChk"]] <> " identities, " <> ToString[sol["nNon"]] <> " with nonzero H)", sol["integ"]];
qdeRes = Flatten[Table[cutDeg[red[z D[Jq[[c]], xv[[g]], xv[[h]]] - Cup[[g, h, 5]] Jq[[c]]/z -
        Sum[Cup[[g, h, k]] D[Jq[[c]], xv[[k]]], {k, 4}]], NJ - 2], {g, 4}, {h, g, 4}, {c, 5}]];
check["the assembled J solves the QDE: z d_g d_h J - C_gh^0 J/z - C_gh^k d_k J = O(x^" <> ToString[NJ - 1] <>
   ") (10 pairs g <= h, 5 components)", qdeRes === ConstantArray[0, 50]];
check["QDE(d) normalisation at OP: J(0) = z 1_0", red[(Jq /. Thread[xv -> 0]) - {0, 0, 0, 0, z}] === ConstantArray[0, 5]];
check["QDE(d) normalisation at OP: dJ/dx_g(0) = 1_g",
  Table[red[D[Jq, xv[[g]]] /. Thread[xv -> 0]], {g, 4}] === Table[UnitVector[5, g], {g, 4}]];
zord = Flatten[Table[{Total[Exponent[t, xv]], Exponent[t, z]}, {c, 5}, {t, termsOf[Jq[[c]]]}], 1];
check["QDE(d) dimension bound: every term of degree n has z-order >= 1 - n (" <> ToString[Length[zord]] <> " terms)",
  AllTrue[zord, #[[2]] >= 1 - #[[1]] &]];
Print["  z-orders present at degree n = 0..", NJ, ": ",
  Table[MinMax[Cases[zord, {n, k_} :> k]], {n, 0, NJ}]];
check["homogeneity: J^g depends on (z, nu) only through nu/z, and so does J^0/nu",
  And @@ Table[FreeQ[red[(Jq[[c]] /. z -> z nu)/If[c == 5, nu, 1]], nu], {c, 5}]];
check["S3 = Out(Q8) symmetry: J_{p(c)}(x') = J_c(x), x'_{p(g)} = x_g, for all permutations p of [a],[b],[ab]",
  AllTrue[Permutations[{1, 2, 3}], Function[p,
    red[Table[Jq[[Join[p, {4, 5}][[c]]]] /. Thread[xv[[Join[p, {4}]]] -> xv], {c, 5}] - Jq] === ConstantArray[0, 5]]]];
Jout = red[Jq /. nu -> 1];
check["J at nu = 1 is canonical in Q(zeta8) and has total degree <= " <> ToString[NJ],
  canonQ[Jout] && AllTrue[Flatten[termsOf /@ Jout], Total[Exponent[#, xv]] <= NJ &]];
nNonzero = Count[Flatten[Table[coefOf[Jout[[c]], ex], {c, 5}, {ex, exps}]], Except[0]];
Print["  nonzero coefficients of J^OP (nu = 1): ", nNonzero, " of ", 5 Length[exps]];
check["rationality: every coefficient of J^OP is rational (zeta8-free)", FreeQ[Jq, zeta8]];
Print["  J^OP through degree 2 (nu = 1):"];
Do[Print["    ", compNames[[c]], ":  ", istr[Collect[cutDeg[Jout[[c]], 2], xv, Collect[#, z] &]]], {c, 5}];
(* end of the copy of jop-direct.wls *)
keys = Flatten[Table[{c, m}, {c, compNames}, {m, exps}], 1];
crJ = Table[Association[CoefficientRules[Jout[[ci]], xv]], {ci, 5}];
jopTab = Association[Table[k -> Expand[Lookup[crJ[[First[FirstPosition[compNames, k[[1]]]]]], Key[k[[2]]], 0]], {k, keys}]];
check["the " <> ToString[Length[keys]] <> " coefficients of degree <= " <> ToString[NDEG] <> " reassemble J^OP exactly",
  Expand[Table[Sum[jopTab[{compNames[[ci]], m}] Times @@ (xv^m), {m, exps}], {ci, 5}] - Jout] === ConstantArray[0, 5]];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["5. (c), (d): J^c = sum_n I^c_n y(x)^n (isum-formula.wl) against J^OP (Sec. 4) and Formula B"];

bN = NDEG;
timed["Get betasum-formula.wl", Get[BSUM]];
check["betasum-formula.wl loaded with bN = " <> ToString[NDEG] <> " (ansatzB refuses total degree > bN)",
  bN === NDEG && ansatzB["0", {NDEG + 1, 0, 0, 0}] === $Failed];
predA = timed["Formula A (ansatzA) at all " <> ToString[Length[keys]] <> " entries",
   Association[Table[k -> ansatzA @@ k, {k, keys}]]];
predB = timed["Formula B (ansatzB) at all " <> ToString[Length[keys]] <> " entries",
   Association[Table[k -> ansatzB @@ k, {k, keys}]]];
lpQ[e_] := FreeQ[e, h | Complex | Root | Sqrt[2] | Power[_, _Rational]] && PolynomialQ[Expand[e z^(2 NDEG)], z];
check["all Formula A and Formula B values are Laurent polynomials in z with rational coefficients",
  AllTrue[Values[predA], lpQ] && AllTrue[Values[predB], lpQ]];
degOf[k_] := Total[k[[2]]];
stat = Table[Module[{ks = Select[keys, degOf[#] == d &]},
    <|"d" -> d, "n" -> Length[ks], "nzJ" -> Count[ks, k_ /; jopTab[k] =!= 0], "nzA" -> Count[ks, k_ /; predA[k] =!= 0],
     "AJ" -> Count[ks, k_ /; eqQ[predA[k], jopTab[k]]], "nzB" -> Count[ks, k_ /; predB[k] =!= 0],
     "BJ" -> Count[ks, k_ /; eqQ[predB[k], jopTab[k]]], "AB" -> Count[ks, k_ /; eqQ[predA[k], predB[k]]]|>], {d, 0, NDEG}];
Print["J^OP = Sec. 4 (Y's QDE);  A = Formula A (prop:isum);  B = Formula B (prop:betasum);  nz = nonzero"];
prow[{"degree", "entries", "nz J^OP", "nz A", "A = J^OP", "nz B", "B = J^OP", "A = B"}];
Do[prow[{r["d"], r["n"], r["nzJ"], r["nzA"], r["AJ"], r["nzB"], r["BJ"], r["AB"]}], {r, stat}];
dC = Min[NDEG, 6];
Do[With[{r = stat[[d + 1]]},
   check["(c) degree " <> ToString[d] <> ": all " <> ToString[r["n"]] <> " coefficients (" <> ToString[r["nzJ"]] <>
     " nonzero) of J^c = sum_n I^c_n y(x)^n equal J^OP", r["AJ"] == r["n"]]], {d, 0, dC}];
With[{rs = stat[[1 ;; dC + 1]]},
  check["(c) J^c = sum_n I^c_n y(x)^n = J^OP: ALL " <> ToString[Total[#["n"] & /@ rs]] <> " coefficients of degree <= " <>
    ToString[dC] <> " (" <> ToString[Total[#["nzJ"] & /@ rs]] <> " nonzero; formula nonzero: " <>
    ToString[Total[#["nzA"] & /@ rs]] <> ")", AllTrue[rs, #["AJ"] == #["n"] &]]];
If[NDEG >= 7, With[{r = stat[[8]]},
   check["(d) degree 7: all " <> ToString[r["n"]] <> " coefficients (" <> ToString[r["nzJ"]] <> " nonzero) of J^c = sum_n I^c_n y(x)^n " <>
     "equal J^OP computed from Y's QDE", r["AJ"] == r["n"]];
   check["(d) degree 7: all " <> ToString[r["n"]] <> " coefficients (" <> ToString[r["nzB"]] <> " nonzero in Formula B) of " <>
     "J^c = sum_n I^c_n y(x)^n equal Formula B (prop:betasum, bN = 7)", r["AB"] == r["n"]]],
  Print["(d) not run: N = ", NDEG, " < 7"]];
check["(reference) Formula B = J^OP at every degree <= " <> ToString[NDEG] <> " (" <> ToString[Total[#["n"] & /@ stat]] <>
   " coefficients)", AllTrue[stat, #["BJ"] == #["n"] &]];
Module[{kc = SelectFirst[Reverse[keys], jopTab[#] =!= 0 &]},
  check["comparator control: J^OP datum " <> istr[kc] <> " perturbed by z^-3/11 is detected",
   ! eqQ[predA[kc], jopTab[kc] + z^-3/11]]];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["6. Negative controls against J^OP (each must be detected)"];

(* own assembly of J^c = sum_n I^c_n y(x)^n from Igen and aMirror (independent of aJpoly), used for the controls *)
nsN = SortBy[Select[Tuples[Range[0, NDEG], 4], Total[#] <= NDEG &], Total];
yN = aMirror[NDEG];
pwN = timed["powers y(x)^n, |n| <= " <> ToString[NDEG], Module[{pw = <|{0, 0, 0, 0} -> 1|>},
    Do[With[{i = First[FirstPosition[n, _?Positive]]},
      pw[n] = Expand[pw[n - UnitVector[4, i]] yN[[i]]] /. aEp^k_ /; k > NDEG -> 0], {n, Rest[nsN]}]; pw]];
assemble[ifun_, c_] := Module[{p = 0, cr},
   Do[With[{ig = ifun[c, n]}, If[ig =!= 0, p += ig pwN[n]]], {n, nsN}];
   cr = Association[CoefficientRules[Expand[p /. aEp -> 1], xs]];
   Association[Table[{c, m} -> Expand[Lookup[cr, Key[m], 0] /. h -> 2/z], {m, exps}]]];
misOf[tab_] := Select[Keys[tab], ! eqQ[tab[#], jopTab[#]] &];
byDeg[ks_] := Table[Count[ks, k_ /; degOf[k] == d], {d, 0, NDEG}];
own = timed["own assembly from Igen, 5 components", Join @@ Table[assemble[Igen, c], {c, compNames}]];
check["control harness: the own assembly = ansatzA at all " <> ToString[Length[keys]] <> " entries, and = J^OP",
  AllTrue[keys, eqQ[own[#], predA[#]] &] && misOf[own] === {}];
ctlRep[label_, tab_] := Module[{mis = misOf[tab]},
   Print["   ", label, ": ", Length[mis], " of ", Length[tab], " coefficients differ; by degree ", byDeg[mis]];
   check["control detected: " <> label, Length[mis] > 0];
   If[NDEG >= 7, check["   ... and detected at degree 7", Last[byDeg[mis]] > 0]]];
ctlRep["mirror map with one changed coefficient (y_a + x_a x_m1/7: ansatzA[c, m, 1/7])",
  Association[Table[k -> ansatzA[k[[1]], k[[2]], 1/7], {k, keys}]]];
ctlRep["Pochhammer shifted in (i): (1/2 - h) -> (3/2 - h) (ansatzA[c, m, 0, 1]; [a], [b], [ab])",
  Association[Table[k -> ansatzA[k[[1]], k[[2]], 0, 1], {k, keys}]]];
ctlRep["Pochhammer shifted in (ii): (1/2 - h/2)_floor(N/2) -> (3/2 - h/2)_floor(N/2) in I^[-1] (transcription)",
  assemble[tI[#1, #2, 1] &, "[-1]"]];
ctlRep["components permuted: [-1] <-> 0",
  Association[Table[k -> predA[{Replace[k[[1]], {"[-1]" -> "0", "0" -> "[-1]"}], k[[2]]}], {k, keys}]]];
ctlRep["components permuted: [a] -> [b] -> [ab] -> [a] (components only)",
  Association[Table[k -> predA[{Replace[k[[1]], {"[a]" -> "[b]", "[b]" -> "[ab]", "[ab]" -> "[a]"}], k[[2]]}], {k, keys}]]];
ctlRep["triality applied wrongly: the rules (iii) of [b] and [ab] exchanged",
  Join[assemble[Igen["[a]", #2[[{3, 2, 1, 4}]]] &, "[b]"], assemble[Igen["[a]", #2[[{2, 1, 3, 4}]]] &, "[ab]"]]];
ctlRep["triality applied wrongly: components permuted but not the multi-index (I^[b]_n = I^[ab]_n = I^[a]_n)",
  Join[assemble[Igen["[a]", #2] &, "[b]"], assemble[Igen["[a]", #2] &, "[ab]"]]];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["7. (extra) rmk:isum(c): the nonzero I^c_n with |n| <= 6 that do not split into linear factors in h"];

splitQ[e_] := AllTrue[FactorList[Together[e]][[All, 1]], FreeQ[#, h] || Exponent[#, h] == 1 &];
nzI6 = Select[Flatten[Table[{c, n}, {c, comps}, {n, monos[6]}], 1], Igen @@ # =!= 0 &];
nonSplit = Select[nzI6, ! splitQ[Igen @@ #] &];
Print["   nonzero I^c_n, |n| <= 6: ", Length[nzI6], ";  not a product of linear factors: ", Length[nonSplit], ": ", istr[nonSplit]];
expectNS = {{"[a]", {5, 0, 0, 0}}, {"[a]", {5, 0, 0, 1}}, {"[a]", {4, 1, 1, 0}}, {"0", {2, 2, 2, 0}},
   {"[b]", {0, 5, 0, 0}}, {"[b]", {0, 5, 0, 1}}, {"[b]", {1, 4, 1, 0}}, {"[ab]", {0, 0, 5, 0}}, {"[ab]", {0, 0, 5, 1}}, {"[ab]", {1, 1, 4, 0}}};
check["(extra) rmk:isum(c): " <> ToString[Length[nzI6] - Length[nonSplit]] <> " of the " <> ToString[Length[nzI6]] <>
   " nonzero I^c_n (|n| <= 6) split into linear factors; the exceptions are [a] at (5,0,0,0), (5,0,0,1), (4,1,1,0), " <>
   "0 at (2,2,2,0) and their images under (iii)", Length[nzI6] == 263 && Sort[nonSplit] === Sort[expectNS]];

finish[];
