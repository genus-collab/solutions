#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   verify-BG.wls

   Comparison of the twisted J-function of [C^2/2D_4] of Section 7 against the
   Bryan-Gholampour large-radius computation transported to the orbifold point
   by the Bryan-Graber change of variables.

   Compared: the O(1/z) term of J^tw, whose components are eta^{ab} d_b F_0,
   as a series in the flat coordinates through TOTAL DEGREE 5 (equivalently
   d^3 F_0 through degree 3, i.e. up to sixth derivatives of the prepotential).

   Only h''' is specified by Bryan-Gholampour, so h is ambiguous by a quadratic;
   that ambiguity affects only degrees 0 and 1 of d_a F_0, strictly below the
   range compared here (the O(1/z) term starts in degree 2).

   Run:  wolframscript -file verify-BG.wls
   ========================================================================== *)

$nFail = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]},
  If[! ok, $nFail++]; Print[If[ok, "PASS  ", "FAIL  "], label]];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 66 - StringLength[s]]]]);

NEPS = 6; MU = 6; DEG = 5;
trunc[e_] := Normal@Series[Normal@Series[Expand[e], {eps, 0, NEPS}], {tt, 0, MU}];
trM[m_]   := Map[trunc, m, {2}];
zNeg[e_]  := Module[{ex = Expand[e]}, Sum[Coefficient[ex, z, k] z^k, {k, -MU - 2, -1}]];
zPos[e_]  := Expand[e] - zNeg[e];
zNegM[m_] := Map[zNeg, m, {2}]; zPosM[m_] := Map[zPos, m, {2}];
degCutV[e_, vars_, d_] :=
  Normal@Series[Expand[e /. Thread[vars -> tq vars]], {tq, 0, d}] /. tq -> 1;

section["1. The twisted J-function of [C^2/2D_4] (Section 7)"];

chi = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1},
       {1, 1, -1, -1, 1}, {2, -2, 0, 0, 0}};
dims = chi[[All, 1]]; clSize = {1, 1, 2, 2, 2}; nG = 8; cent = nG/clSize;

Proj = Table[Table[clSize[[i]] chi[[a, i]] chi[[a, j]]/nG, {j, 5}, {i, 5}], {a, 5}];
xs = {0, tt x1, tt x2, tt x3, tt x4};
uvec = Table[Sum[xs[[i]] clSize[[i]] chi[[a, i]]/dims[[a]], {i, 5}], {a, 5}];
expTr[a_] := Sum[a^m/m!, {m, 0, MU + 1}];
U    = trM[Sum[expTr[ uvec[[a]]/z] Proj[[a]], {a, 5}]];
Uinv = trM[Sum[expTr[-uvec[[a]]/z] Proj[[a]], {a, 5}]];

gco[0, k_] := 2 BernoulliB[k + 1]/(k (k + 1));
gco[1, k_] := 2 (2^-k - 1) BernoulliB[k + 1]/(k (k + 1));
gco[i_, k_] := (4^-k - 2^-k) BernoulliB[k + 1]/(k (k + 1));
hDelta = DiagonalMatrix[Table[trunc[Exp[Sum[gco[i, k] (z eps)^k, {k, NEPS}]]], {i, 0, 4}]];
D0 = DiagonalMatrix[{1/eps, 1, 1, 1, 1}];

A  = trM[Uinv . hDelta . U];
An = Table[trM[Coefficient[A, eps, n]], {n, NEPS}];
W = ConstantArray[0, NEPS]; MM = ConstantArray[0, NEPS];
Do[Module[{Rn = An[[n]]},
   Do[Rn = trM[Rn - W[[m]] . MM[[n - m]]], {m, n - 1}];
   W[[n]] = zNegM[Rn]; MM[[n]] = zPosM[Rn]], {n, NEPS}];
Wm = IdentityMatrix[5] + Sum[eps^n W[[n]], {n, NEPS}];
Jx = trM[{trM[D0 . U . Wm . Inverse[D0]] . Join[{z}, ConstantArray[0, 4]]}][[1]];
check["J = z 1_0 + O(z^0)", Coefficient[Expand[Jx], z, 1] == UnitVector[5, 1]];

section["2. Flat coordinates"];

Xv = {XX1, XX2, XX3, XX4};
JX = Expand[(Jx /. {x1 -> XX1/eps, x2 -> XX2/eps, x3 -> XX3/eps, x4 -> XX4/eps}
              /. tt -> 1) /. eps -> 1/lam];
tauX = Table[Expand[Coefficient[JX[[i]], z, 0]], {i, 5}];
check["twisted components of the mirror map are lambda-free in X",
  FreeQ[tauX[[2 ;; 5]], lam]];

tv = {T1, T2, T3, T4};
gfun = Table[Expand[tauX[[i + 1]] - Xv[[i]]], {i, 4}];
XofT = Module[{sol = tv},
  Do[sol = Table[degCutV[Expand[tv[[i]] - (gfun[[i]] /. Thread[Xv -> sol])], tv, DEG + 1],
      {i, 4}], {DEG + 1}]; sol];
check["mirror map inversion correct to total degree " <> ToString[DEG + 1],
  degCutV[Expand[(tauX[[2 ;; 5]] /. Thread[Xv -> XofT]) - tv], tv, DEG + 1] ===
    ConstantArray[0, 4]];

(* substitute with truncation as we go *)
XofTq = XofT /. Thread[tv -> tq tv];
subDeg[e_, d_] := Normal@Series[e /. Thread[Xv -> XofTq], {tq, 0, d}] /. tq -> 1;

(* string-equation shift to tau^0 = 0.  [z^1]J = 1_0 and [z^{>=2}]J = 0, so
   [z^-1](e^{-tau0/z} J) = [z^-1]J - tau0 [z^0]J + (tau0^2/2) 1_0 .          *)
check["[z^1] J = 1_0 and no z^2 or higher term",
  Coefficient[Expand[JX], z, 1] == UnitVector[5, 1] &&
  Union[Flatten[Table[Coefficient[Expand[JX], z, k], {k, 2, NEPS + 2}]]] === {0}];
tau0 = subDeg[Expand[tauX[[1]]], DEG];
Jm1raw = Table[subDeg[Expand[Coefficient[JX[[i]], z, -1]], DEG], {i, 5}];
tauVec = Join[{tau0}, tv];
Jmine = Table[
   degCutV[Expand[Jm1raw[[i]] - tau0 tauVec[[i]] + If[i == 1, tau0^2/2, 0]], tv, DEG], {i, 5}];

section["3. Equivariant Chen-Ruan pairing"];
etaD = {1/(nG lam^2), 1/cent[[2]], 1/cent[[3]], 1/cent[[4]], 1/cent[[5]]};
Print["  eta = diag", InputForm[etaD]];

check["untwisted component is the string equation (1/2) eta^00 eta_ab T^a T^b",
  Expand[Jmine[[1]] - (1/2) (1/etaD[[1]]) Sum[etaD[[i]] tauVec[[i]]^2, {i, 2, 5}]] === 0];
check["twisted components are exactly linear in lambda",
  And @@ Table[Exponent[Expand[Jmine[[i]] /. lam -> lm], lm] == 1, {i, 2, 5}]];

section["4. Bryan-Gholampour side"];

nodeChar = {5, 2, 3, 4}; marks = {2, 1, 1, 1};
posRoots = {{1,0,0,0},{0,1,0,0},{0,0,1,0},{0,0,0,1},
            {1,1,0,0},{1,0,1,0},{1,0,0,1},
            {1,1,1,0},{1,1,0,1},{1,0,1,1},
            {1,1,1,1},{2,1,1,1}};
check["D_4: 12 positive roots, marks = irrep dimensions",
  Length[posRoots] == 12 && Last[posRoots] == marks && Total[marks^2] + 1 == nG];
sV = Table[Sqrt[2 - chi[[5, i]]], {i, 5}];
check["sqrt(2-chi_V) = {0,2,sqrt2,sqrt2,sqrt2}", sV === {0, 2, Sqrt[2], Sqrt[2], Sqrt[2]}];

yv = {y1, y2, y3, y4}; xBG = Join[{0}, yv];
Lform[k_] := Sum[clSize[[i]] sV[[i]] chi[[nodeChar[[k]], i]] xBG[[i]], {i, 5}];
Qroot[b_] := Pi + Sum[(b[[k]]/nG) (2 Pi marks[[k]] + Lform[k]), {k, 4}];
Q0[b_]    := Qroot[b] /. Thread[yv -> 0];
delt[b_]  := Expand[Qroot[b] - Q0[b]];
ccoef[a_, b_] := D[Qroot[b], yv[[a]]];
(* h'''(u) = (1/2) tan(-u/2); h^(j+3) = d^j/du^j of that *)
Hd[j_, u0_] := Module[{uu}, D[(1/2) Tan[-uu/2], {uu, j}] /. uu -> u0];

Print["  Q_beta/pi at y = 0: ", InputForm[Simplify[Table[Q0[b], {b, posRoots}]/Pi]]];

(* d_a F = 2t sum_beta c_a(beta) h'(Q_beta); expand h' about Q0.  The m = 0,1
   terms of that expansion are the undetermined quadratic ambiguity in h and
   contribute only to degrees 0,1 in y, so they are dropped.                *)
dFBG = Table[
   Expand[2 tBG Sum[
      ccoef[a, b] Sum[Hd[m - 2, Q0[b]]/m! delt[b]^m, {m, 2, DEG}], {b, posRoots}]],
   {a, 4}];
JBG = Join[{Null}, Table[FullSimplify[Expand[dFBG[[a]]/etaD[[a + 1]]]], {a, 4}]];

section["5. Comparison, through total degree " <> ToString[DEG]];

sub = {tBG -> lam, y1 -> T1, y2 -> T2, y3 -> T3, y4 -> T4};
resid = Table[
   Expand[FullSimplify[degCutV[Expand[(JBG[[i]] /. sub) - Jmine[[i]]], tv, DEG]]], {i, 2, 5}];

Do[Module[{d, rm, rb},
   rm = degCutV[Jmine[[i]], tv, d] - degCutV[Jmine[[i]], tv, d - 1];
   Null], {i, 2, 5}, {d, 2, DEG}];

Print["  residual (mine - BG) by total degree, per twisted sector:"];
Do[Module[{r = resid[[i - 1]], byDeg},
   byDeg = Table[
     Simplify[degCutV[r, tv, d] - degCutV[r, tv, d - 1]], {d, 2, DEG}];
   Print["    sector ", i - 1, ":  ", InputForm[byDeg]]], {i, 2, 5}];

Do[check["degree " <> ToString[d] <> ": all four twisted sectors agree",
   And @@ Table[
     Simplify[degCutV[resid[[i]], tv, d] - degCutV[resid[[i]], tv, d - 1]] === 0,
     {i, 4}]], {d, 2, DEG}];

check["FULL AGREEMENT through total degree " <> ToString[DEG],
  Simplify[resid] === ConstantArray[0, 4]];

Print[""];
Print["  For the record, the O(1/z) term through total degree 3:"];
Do[Print["    sector ", i - 1, ":  ",
   InputForm[Collect[degCutV[Jmine[[i]], tv, 3], lam, Factor]]], {i, 5}];

Print[""];
Print[StringRepeat["=", 70]];
If[$nFail == 0, Print["ALL CHECKS PASSED"], Print[ToString[$nFail], " CHECK(S) FAILED"]];
Print[StringRepeat["=", 70]];
Exit[If[$nFail == 0, 0, 1]];
