#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   birkhoff.wls

   Birkhoff factorisation of Delta . J_BG, to produce the twisted J-function
   without any splitting of E into line bundles.

   Since L^un for BG is a product of point cones (Jarvis-Kimura), its tangent
   space at J^un(u) is explicit:

       T^un_u = (+)_alpha  C[z] e^{u^alpha/z} f_alpha  =  U(u,z) H_+,
       U(u,z) = sum_alpha e^{u^alpha/z} Pi_alpha,   Pi_alpha = spectral projector.

   Tseng gives L^tw = Delta L^un, hence T^tw_u = Delta U H_+.  Writing the
   Birkhoff factorisation

       Delta U = S^{-1} M,     S^{-1} = 1 + O(1/z),   M in non-negative powers of z,

   the twisted J-function is J^tw = S^{-1}(z 1_0), and tau = [z^0] J^tw is the
   mirror map.  Delta's z^k always carries lambda^{-k}, so the factorisation is
   finite at each order in eps = 1/lambda.

   Validation target: [C^2/Z_2], where CCIT eq. (22) gives the I-function in
   closed form and hence J^tw and the mirror map independently.

   Run:  wolframscript -file birkhoff.wls
   ========================================================================== *)

$nFail = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]},
  If[! ok, $nFail++]; Print[If[ok, "PASS  ", "FAIL  "], label]];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 62 - StringLength[s]]]]);

NEPS = 8;    (* order in eps = 1/lambda *)
MU   = 9;    (* order in the flat coordinate x *)

trunc[e_] := Normal@Series[Normal@Series[Expand[e], {eps, 0, NEPS}], {x, 0, MU}];
trM[m_]   := Map[trunc, m, {2}];

(* split a Laurent polynomial in z into its z^{>=0} and z^{<0} parts *)
zNeg[e_] := Module[{ex = Expand[e]},
  Sum[Coefficient[ex, z, k] z^k, {k, -MU - 2, -1}]];
zPos[e_] := Expand[e] - zNeg[e];
zNegM[m_] := Map[zNeg, m, {2}];
zPosM[m_] := Map[zPos, m, {2}];

(* ==========================================================================
   The Birkhoff routine.
   Input:  Uma  = U(u,z)               (matrix, 1 + O(1/z))
           Uinv = U^{-1}
           hD   = hat-Delta            (diagonal, 1 + O(eps z))
           D0   = diag(lambda^{A_i})   (constant in z)
   Output: {S inverse, W}
   ========================================================================== *)
birkhoff[Uma_, Uinv_, hD_, D0_] := Module[
  {dim = Length[Uma], A, An, W, MM, Rn, n, m, Wn, Mn, Sinv},
  A = trM[Uinv . hD . Uma];
  An = Table[trM[Coefficient[A, eps, n]], {n, 1, NEPS}];
  W = ConstantArray[0, NEPS]; MM = ConstantArray[0, NEPS];
  Do[
    Rn = An[[n]];
    Do[Rn = trM[Rn - W[[m]] . MM[[n - m]]], {m, 1, n - 1}];
    W[[n]]  = zNegM[Rn];
    MM[[n]] = zPosM[Rn],
    {n, 1, NEPS}];
  Wn = IdentityMatrix[dim] + Sum[eps^n W[[n]], {n, 1, NEPS}];
  Sinv = trM[D0 . Uma . Wn . Inverse[D0]];
  {Sinv, Wn}];

(* ==========================================================================
   1.  Setup for [C^2/Z_2]  (the A_1 case)
   ========================================================================== *)
section["1. [C^2/Z_2]: setup"];

(* sector basis {1_0, 1_1}; idempotents f_pm = (1_0 +- 1_1)/2 *)
Pip = {{1/2, 1/2}, {1/2, 1/2}};
Pim = {{1/2, -1/2}, {-1/2, 1/2}};
check["Pi_pm are complementary orthogonal projectors",
  Pip . Pip == Pip && Pim . Pim == Pim && Pip . Pim == 0 Pip && Pip + Pim == IdentityMatrix[2]];

(* x_0 = 0, so u^pm = +- x *)
expTr[a_] := Sum[a^m/m!, {m, 0, MU + 2}];
U2    = trM[expTr[ x/z] Pip + expTr[-x/z] Pim];
U2inv = trM[expTr[-x/z] Pip + expTr[ x/z] Pim];
check["U . U^{-1} = 1", trM[U2 . U2inv] == IdentityMatrix[2]];
check["U . 1_0 reproduces J^un/z = cosh(x/z) 1_0 + sinh(x/z) 1_1",
  trunc[(U2 . {1, 0})[[1]] - Cosh[x/z]] === 0 &&
  trunc[(U2 . {1, 0})[[2]] - Sinh[x/z]] === 0];

(* Delta, from Section 4: sector 0 has rk E^{(0)} = 2, sector 1 has rk E^{(1)} = 2 *)
gco[0, k_] := 2 BernoulliB[k + 1]/(k (k + 1));
gco[1, k_] := 2 (2^-k - 1) BernoulliB[k + 1]/(k (k + 1));
hDelta2 = DiagonalMatrix[
   Table[trunc[Exp[Sum[gco[i, k] (z eps)^k, {k, 1, NEPS}]]], {i, 0, 1}]];
Avec2 = {1, 0};                                  (* A_i = 1 - age(g_i) *)
D02 = DiagonalMatrix[{1/eps, 1}];

check["hat-Delta = 1 + O(eps z), diagonal",
  trM[hDelta2 /. eps -> 0] == IdentityMatrix[2]];
check["Delta_0 = lambda (1 + z/(6 lambda) + ...)",
  Simplify[Coefficient[hDelta2[[1, 1]], eps, 1] - z/6] === 0];

(* ==========================================================================
   2.  The CCIT I-function for [C^2/Z_2], from eq. (22)
   ========================================================================== *)
section["2. [C^2/Z_2]: the CCIT I-function and its mirror map"];

(* a(k) = b(k) = k1/2 ; both branches have the same equivariant parameter *)
bList[al_] := If[al <= 0, {}, Table[FractionalPart[al] + l, {l, 0, Floor[al] - 1}]];
MccIT[k1_] := Product[(1/eps - b z), {b, bList[k1/2]}]^2;   (* lambda = 1/eps *)

Ivec = Sum[
   Module[{sec = Mod[k1, 2], term},
    term = z MccIT[k1]/z^k1 x^k1/k1!;
    If[sec == 0, {term, 0}, {0, term}]],
   {k1, 0, MU}];
Ivec = trM[{Ivec}][[1]];

check["I = z 1_0 + tau + O(1/z): no z^n with n >= 2, and z^1 coefficient is 1_0",
  Module[{c1 = Coefficient[Expand[Ivec], z, 1], hi},
   hi = Table[Coefficient[Expand[Ivec], z, k], {k, 2, NEPS + 2}];
   c1 == {1, 0} && Union[Flatten[hi]] === {0}]];

tauC = Table[Coefficient[Expand[Ivec[[i]]], z, 0], {i, 1, 2}];
Print["  CCIT mirror map tau_C = ", InputForm[Simplify[tauC]]];

(* ==========================================================================
   3.  Birkhoff factorisation of Delta . J_BG for [C^2/Z_2]
   ========================================================================== *)
section["3. [C^2/Z_2]: Birkhoff factorisation"];

{Sinv2, W2} = birkhoff[U2, U2inv, hDelta2, D02];

check["S^{-1} = 1 + O(1/z)",
  Module[{c = Table[Coefficient[Expand[Sinv2], z, k], {k, 0, NEPS + 2}]},
   c[[1]] == IdentityMatrix[2] && Union[Flatten[Rest[c]]] === {0}]];

JB = trM[{Sinv2 . {z, 0}}][[1]];
check["J_B = z 1_0 + O(z^0)",
  Coefficient[Expand[JB], z, 1] == {1, 0}];

tauB = Table[Coefficient[Expand[JB[[i]]], z, 0], {i, 1, 2}];
Print["  Birkhoff mirror map tau_B = ", InputForm[Simplify[tauB]]];

(* ==========================================================================
   4.  Do the two routes give the same cone?
   ========================================================================== *)
section["4. Comparison: same J^tw after matching mirror maps"];

Print["  tau_C (sector 1) = ", InputForm[Simplify[tauC[[2]]]]];
Print["  tau_B (sector 1) = ", InputForm[Simplify[tauB[[2]]]]];
Print["  tau_C (sector 0) = ", InputForm[Simplify[tauC[[1]]]]];
Print["  tau_B (sector 0) = ", InputForm[Simplify[tauB[[1]]]]];

Print[""];
Print["  I  (CCIT)     = ", InputForm[Simplify[Ivec]]];
Print["  J_B (Birkhoff)= ", InputForm[Simplify[JB]]];

(* ==========================================================================
   5.  The real test.
   tau_B and tau_C are mirror maps of DIFFERENT families sweeping the same
   cone, so they need not agree as functions of x.  What must agree is the
   intrinsic map tau -> J^tw(tau,.).  So: reparametrise by solving
   tau_C^1(y) = tau_B^1(x), shift the untwisted direction by the string
   equation with c = tau_B^0(x), and compare.
   ========================================================================== *)
section["5. Reparametrised comparison: is J_B(x) = e^{c/z} I(y(x)) ?"];

ORD = 7;   (* order in x to which the comparison is made *)

tauB0 = Simplify[tauB[[1]]]; tauB1 = Simplify[tauB[[2]]];
tauC1 = Simplify[tauC[[2]]];

(* y(x): invert tau_C^1 and compose with tau_B^1 *)
invC  = InverseSeries[Series[tauC1 /. x -> Y, {Y, 0, ORD}], Q];
yOfX  = Normal[invC] /. Q -> tauB1;
yOfX  = Normal@Series[Normal@Series[Expand[yOfX], {eps, 0, NEPS}], {x, 0, ORD}];
Print["  y(x) = ", InputForm[Simplify[yOfX]]];

(* string-equation shift *)
strFac = Sum[(tauB0/z)^m/m!, {m, 0, ORD}];

Ireparam = Table[
   Normal@Series[Normal@Series[
      Expand[strFac * (Ivec[[i]] /. x -> yOfX)], {eps, 0, NEPS}], {x, 0, ORD}],
   {i, 1, 2}];

JBcut = Table[Normal@Series[Expand[JB[[i]]], {x, 0, ORD}], {i, 1, 2}];

diff = Table[
   Simplify[Normal@Series[Expand[Ireparam[[i]] - JBcut[[i]]], {x, 0, ORD}]],
   {i, 1, 2}];

Print[""];
Do[Print["  order x^", m, ":  sector 0 diff = ",
    InputForm[Simplify[Coefficient[Expand[diff[[1]]], x, m]]],
    "   sector 1 diff = ",
    InputForm[Simplify[Coefficient[Expand[diff[[2]]], x, m]]]], {m, 0, ORD}];

check["J_B(x) = e^{tau_B^0/z} I(y(x)) through order x^" <> ToString[ORD],
  Simplify[diff] === {0, 0}];

Print[""];
Print[StringRepeat["=", 70]];
If[$nFail == 0, Print["ALL CHECKS PASSED"], Print[ToString[$nFail], " CHECK(S) FAILED"]];
Print[StringRepeat["=", 70]];
Exit[If[$nFail == 0, 0, 1]];
