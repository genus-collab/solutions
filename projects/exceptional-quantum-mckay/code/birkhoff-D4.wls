#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   birkhoff-D4.wls

   The twisted J-function of [C^2/2D_4] by Birkhoff factorisation of Delta.J_BG.
   The method is validated against CCIT in birkhoff.wls on [C^2/Z_2]; this
   script applies it to Q_8, where no splitting of E into line bundles exists
   and CCIT's explicit I-function is unavailable (Prop. 6.4 of main.tex).

       T^tw = Delta . U . H_+,   U = sum_alpha e^{u^alpha/z} Pi_alpha
       Delta U = S^{-1} M,   S^{-1} = 1 + O(1/z),  M in z^{>=0}
       J^tw = S^{-1}(z 1_0),   tau = [z^0] J^tw

   Run:  wolframscript -file birkhoff-D4.wls
   ========================================================================== *)

$nFail = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]},
  If[! ok, $nFail++]; Print[If[ok, "PASS  ", "FAIL  "], label]];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 62 - StringLength[s]]]]);

NEPS = 6;    (* order in eps = 1/lambda *)
MU   = 6;    (* total order in the flat coordinates, tracked by tt *)

trunc[e_] := Normal@Series[Normal@Series[Expand[e], {eps, 0, NEPS}], {tt, 0, MU}];
trM[m_]   := Map[trunc, m, {2}];
zNeg[e_]  := Module[{ex = Expand[e]}, Sum[Coefficient[ex, z, k] z^k, {k, -MU - 2, -1}]];
zPos[e_]  := Expand[e] - zNeg[e];
zNegM[m_] := Map[zNeg, m, {2}];
zPosM[m_] := Map[zPos, m, {2}];

(* ==========================================================================
   1.  Q_8 data
   ========================================================================== *)
section["1. Q_8 = 2D_4: state space, idempotent projectors, Delta"];

chi = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1},
       {1, 1, -1, -1, 1}, {2, -2, 0, 0, 0}};
dims = chi[[All, 1]];
clSize = {1, 1, 2, 2, 2};
nG = 8;

(* Pi_alpha = multiplication by f_alpha, in the sector basis:
   (Pi_a)_{ji} = |gamma_i| chi_a(gamma_i) chi_a(gamma_j^{-1}) / |G|.
   All classes of Q_8 are self-inverse and all characters real.        *)
Proj = Table[
   Table[clSize[[i]] chi[[a, i]] chi[[a, j]]/nG, {j, 1, 5}, {i, 1, 5}],
   {a, 1, 5}];

check["Pi_alpha are idempotent",
  And @@ Table[Proj[[a]] . Proj[[a]] == Proj[[a]], {a, 1, 5}]];
check["Pi_alpha are mutually orthogonal",
  And @@ Flatten@Table[If[a == b, True, Proj[[a]] . Proj[[b]] == 0 Proj[[1]]], {a, 1, 5}, {b, 1, 5}]];
check["sum_alpha Pi_alpha = 1", Total[Proj] == IdentityMatrix[5]];
check["Pi_alpha . 1_0 = f_alpha = (d_a/|G|) sum_i chi_a(gamma_i) 1_i",
  And @@ Table[
    Proj[[a]] . UnitVector[5, 1] == Table[(dims[[a]]/nG) chi[[a, i]], {i, 1, 5}], {a, 1, 5}]];

(* u^alpha = sum_i x_i |gamma_i| chi_a(gamma_i)/d_a, with x_0 = 0 *)
xs = {0, tt x1, tt x2, tt x3, tt x4};
uvec = Table[Sum[xs[[i]] clSize[[i]] chi[[a, i]]/dims[[a]], {i, 1, 5}], {a, 1, 5}];
check["u = {x1+2x2+2x3+2x4, x1+2x2-2x3-2x4, x1-2x2+2x3-2x4, x1-2x2-2x3+2x4, -x1}",
  Simplify[uvec/tt - {x1 + 2 x2 + 2 x3 + 2 x4, x1 + 2 x2 - 2 x3 - 2 x4,
     x1 - 2 x2 + 2 x3 - 2 x4, x1 - 2 x2 - 2 x3 + 2 x4, -x1}] === ConstantArray[0, 5]];

expTr[a_] := Sum[a^m/m!, {m, 0, MU + 1}];
U    = trM[Sum[expTr[ uvec[[a]]/z] Proj[[a]], {a, 1, 5}]];
Uinv = trM[Sum[expTr[-uvec[[a]]/z] Proj[[a]], {a, 1, 5}]];
check["U . U^{-1} = 1", trM[U . Uinv] == IdentityMatrix[5]];

(* Delta, sector by sector, from Section 4 of main.tex *)
Ccoef = {2, 2 (2^-# - 1) &, (4^-# - 2^-#) &};
gco[0, k_] := 2 BernoulliB[k + 1]/(k (k + 1));
gco[1, k_] := 2 (2^-k - 1) BernoulliB[k + 1]/(k (k + 1));
gco[i_, k_] := (4^-k - 2^-k) BernoulliB[k + 1]/(k (k + 1));
hDelta = DiagonalMatrix[
   Table[trunc[Exp[Sum[gco[i, k] (z eps)^k, {k, 1, NEPS}]]], {i, 0, 4}]];
Avec = {1, 0, 0, 0, 0};
D0 = DiagonalMatrix[Table[eps^(-Avec[[i]]), {i, 1, 5}]];

check["hat-Delta = 1 + O(eps z)", trM[hDelta /. eps -> 0] == IdentityMatrix[5]];
check["Delta_2 = Delta_3 = Delta_4 (triality)",
  hDelta[[3, 3]] === hDelta[[4, 4]] === hDelta[[5, 5]]];

(* ==========================================================================
   2.  Birkhoff factorisation
   ========================================================================== *)
section["2. Birkhoff factorisation of Delta . U"];

A  = trM[Uinv . hDelta . U];
An = Table[trM[Coefficient[A, eps, n]], {n, 1, NEPS}];
W  = ConstantArray[0, NEPS]; MM = ConstantArray[0, NEPS];
Do[Module[{Rn = An[[n]]},
   Do[Rn = trM[Rn - W[[m]] . MM[[n - m]]], {m, 1, n - 1}];
   W[[n]] = zNegM[Rn]; MM[[n]] = zPosM[Rn]], {n, 1, NEPS}];
Wm = IdentityMatrix[5] + Sum[eps^n W[[n]], {n, 1, NEPS}];
Sinv = trM[D0 . U . Wm . Inverse[D0]];

check["S^{-1} = 1 + O(1/z)",
  Module[{c = Table[Coefficient[Expand[Sinv], z, k], {k, 0, NEPS + 2}]},
   c[[1]] == IdentityMatrix[5] && Union[Flatten[Rest[c]]] === {0}]];

JD4 = trM[{Sinv . Join[{z}, ConstantArray[0, 4]]}][[1]];
check["J = z 1_0 + O(z^0)",
  Coefficient[Expand[JD4], z, 1] == UnitVector[5, 1]];

tauD4 = Table[Simplify[Coefficient[Expand[JD4[[i]]], z, 0]], {i, 1, 5}];

(* ==========================================================================
   3.  The mirror map
   ========================================================================== *)
section["3. The mirror map of [C^2/2D_4]"];

(* truncate to total degree d in the flat coordinates *)
degCut[e_, d_] := Normal@Series[Expand[e /. tt -> tq], {tq, 0, d}] /. tq -> 1;

Print["  (through total degree 3; tt tracks the degree)"];
Do[Print["  tau^", i - 1, " = ", InputForm[Simplify[degCut[tauD4[[i]], 3]]]], {i, 1, 5}];

check["triality: tau^2, tau^3, tau^4 are permuted by x2 <-> x3 <-> x4",
  Simplify[(tauD4[[4]] /. {x2 -> x3, x3 -> x2}) - tauD4[[3]]] === 0 &&
  Simplify[(tauD4[[5]] /. {x2 -> x4, x4 -> x2}) - tauD4[[3]]] === 0];
check["tau^0 is invariant under the triality permutations",
  Simplify[(tauD4[[1]] /. {x2 -> x3, x3 -> x4, x4 -> x2}) - tauD4[[1]]] === 0];
check["tau^1 is invariant under the triality permutations",
  Simplify[(tauD4[[2]] /. {x2 -> x3, x3 -> x4, x4 -> x2}) - tauD4[[2]]] === 0];
check["tau^i = eps x_i + O(x^2): linear part is the untwisted coordinate over lambda",
  Module[{lin, vars = {x1, x2, x3, x4}, zero = {x1 -> 0, x2 -> 0, x3 -> 0, x4 -> 0}},
   lin = Table[Table[D[tauD4[[i]] /. tt -> 1, v] /. zero, {v, vars}], {i, 2, 5}];
   Simplify[lin - eps IdentityMatrix[4]] === ConstantArray[ConstantArray[0, 4], 4]]];
check["tau^0 has no linear part (the untwisted direction was set to zero)",
  Module[{vars = {x1, x2, x3, x4}, zero = {x1 -> 0, x2 -> 0, x3 -> 0, x4 -> 0}},
   Simplify[Table[D[tauD4[[1]] /. tt -> 1, v] /. zero, {v, vars}]] === {0, 0, 0, 0}]];
check["the mirror map mixes sectors: tau^4 contains a x2 x3 term (non-abelian Hurwitz spreading)",
  Module[{c}, c = Coefficient[Coefficient[Expand[tauD4[[5]] /. tt -> 1], x2, 1], x3, 1];
   Simplify[c /. {x1 -> 0, x4 -> 0}] === 3 eps^2/8]];

section["4. The twisted J-function, one-parameter slices"];

Print["  (a) only x1 nonzero:"];
Do[Print["      J^", i - 1, " = ",
   InputForm[Simplify[(JD4[[i]] /. {x2 -> 0, x3 -> 0, x4 -> 0, tt -> 1})]]], {i, 1, 5}];
Print[""];
Print["  (b) only x2 nonzero:"];
Do[Print["      J^", i - 1, " = ",
   InputForm[Simplify[(JD4[[i]] /. {x1 -> 0, x3 -> 0, x4 -> 0, tt -> 1})]]], {i, 1, 5}];

Print[""];
Print[StringRepeat["=", 70]];
If[$nFail == 0, Print["ALL CHECKS PASSED"], Print[ToString[$nFail], " CHECK(S) FAILED"]];
Print[StringRepeat["=", 70]];
Exit[If[$nFail == 0, 0, 1]];
