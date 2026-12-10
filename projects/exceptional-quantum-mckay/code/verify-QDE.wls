#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   verify-QDE.wls

   Strong check: the orbifold J-function of [C^2/2D_4], pulled back by the
   Bryan-Graber change of variables, is a system of deformed flat coordinates
   for the Dubrovin connection of the D_4 RESOLUTION.  That is,

        ( z d_a d_b  -  c_ab^c(y) d_c ) J^d ( x(y), z )  =  0,

   where c_ab^c are the structure constants of QH*(Y) from Bryan-Gholampour.

   Unlike the O(1/z) comparison of Section 8, this involves J to all orders
   in z^{-1}, so it tests the whole J-function.

   Ingredients:
     * J^tw from Section 7 (Birkhoff factorisation), in orbifold flat coords T.
     * Change of variables (Bryan-Graber, as in Bryan-Gholampour):
       T_j = sum_k M_jk y_k,  M_jk = sqrt(chi_V(g_j) - 2) chi_k(g_j) = i s_j chi_k(g_j).
     * Novikov specialisation: q_j = exp(2 pi i n_j/|G|), so
       Q^res_beta = exp( 2 pi i m_beta/|G| - <beta,y>_C ),  m_beta = sum_k b_k n_k.
     * Structure constants (Bryan-Gholampour Thm 1):
           c_ij^0 = -t^2 |G| <alpha_i,alpha_j>,
           c_ij^k = t sum_beta <alpha_i,beta><alpha_j,beta> (1+Q^res)/(1-Q^res) b_k,
           c_0b^c = delta_b^c        (1 is the unit).
     * d_0 J = J/z  (string equation), used for the c_ij^0 term.

   Run:  wolframscript -file verify-QDE.wls [MU] [QDEG]
         defaults MU = 6, QDEG = MU - 2; J is cached per MU in Jcache-MU<MU>.mx
   ========================================================================== *)

$nFail = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]},
  If[! ok, $nFail++]; Print[If[ok, "PASS  ", "FAIL  "], label]];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 66 - StringLength[s]]]]);

MU = If[Length[$ScriptCommandLine] > 1, ToExpression[$ScriptCommandLine[[2]]], 6];
NEPS = MU;
QDEG = If[Length[$ScriptCommandLine] > 2, ToExpression[$ScriptCommandLine[[3]]], MU - 2];  (* J is exact through degree MU (see 6a); the residual carries at most two derivatives of J *)
Print["MU = ", MU, ",  QDE residual checked to total degree ", QDEG];

trunc[e_] := Normal@Series[Normal@Series[Expand[e], {eps, 0, NEPS}], {tt, 0, MU}];
trM[m_]   := Map[trunc, m, {2}];
zNeg[e_]  := Module[{ex = Expand[e]}, Sum[Coefficient[ex, z, k] z^k, {k, -MU - 2, -1}]];
zPos[e_]  := Expand[e] - zNeg[e];
zNegM[m_] := Map[zNeg, m, {2}]; zPosM[m_] := Map[zPos, m, {2}];
degCutV[e_, vars_, d_] :=
  Normal@Series[Expand[e /. Thread[vars -> tq vars]], {tq, 0, d}] /. tq -> 1;

chi = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1},
       {1, 1, -1, -1, 1}, {2, -2, 0, 0, 0}};
dims = chi[[All, 1]]; clSize = {1, 1, 2, 2, 2}; nG = 8; cent = nG/clSize;
nodeChar = {5, 2, 3, 4}; marks = {2, 1, 1, 1};
posRoots = {{1,0,0,0},{0,1,0,0},{0,0,1,0},{0,0,0,1},
            {1,1,0,0},{1,0,1,0},{1,0,0,1},
            {1,1,1,0},{1,1,0,1},{1,0,1,1},
            {1,1,1,1},{2,1,1,1}};
Cart = {{2, -1, -1, -1}, {-1, 2, 0, 0}, {-1, 0, 2, 0}, {-1, 0, 0, 2}};  (* D_4, central first *)

section["1. J^tw from Section 7"];

CACHE = "Jcache-MU" <> ToString[MU] <> ".mx";
If[FileExistsQ[CACHE],
  Print["  loading cached J from ", CACHE]; Get[CACHE],
  Module[{Proj, xs, uvec, expTr, U, Uinv, gco, hDelta, D0, A, An, W, MM, Wm, Jx},
   Proj = Table[Table[clSize[[i]] chi[[a, i]] chi[[a, j]]/nG, {j, 5}, {i, 5}], {a, 5}];
   xs = {0, tt x1, tt x2, tt x3, tt x4};
   uvec = Table[Sum[xs[[i]] clSize[[i]] chi[[a, i]]/dims[[a]], {i, 5}], {a, 5}];
   expTr[aa_] := Sum[aa^m/m!, {m, 0, MU + 1}];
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
   JXg = Expand[(Jx /. {x1 -> XX1/eps, x2 -> XX2/eps, x3 -> XX3/eps, x4 -> XX4/eps}
                   /. tt -> 1) /. eps -> 1/lam];
   DumpSave[CACHE, JXg];
   Print["  cached J to ", CACHE]]];

Xv = {XX1, XX2, XX3, XX4};
check["J = z 1_0 + O(z^0)", Coefficient[Expand[JXg], z, 1] == UnitVector[5, 1]];

section["2. Flat coordinates, string-equation shift"];

tauX = Table[Expand[Coefficient[JXg[[i]], z, 0]], {i, 5}];
tv = {T1, T2, T3, T4};
gfun = Table[Expand[tauX[[i + 1]] - Xv[[i]]], {i, 4}];
XofT = Module[{sol = tv},
  Do[sol = Table[degCutV[Expand[tv[[i]] - (gfun[[i]] /. Thread[Xv -> sol])], tv, MU], {i, 4}],
    {MU}]; sol];
check["mirror map inversion correct to total degree " <> ToString[MU],
  degCutV[Expand[(tauX[[2 ;; 5]] /. Thread[Xv -> XofT]) - tv], tv, MU] === ConstantArray[0, 4]];

XofTq = XofT /. Thread[tv -> tq tv];
subDeg[e_, d_] := Normal@Series[e /. Thread[Xv -> XofTq], {tq, 0, d}] /. tq -> 1;
tau0 = subDeg[Expand[tauX[[1]]], MU];

(* J at tau^0 = 0: strip e^{tau0/z}.  Do it order by order rather than by
   multiplying full series -- since J_k = 0 for k >= 2, the shift is the finite
   sum  Jtil_n = sum_{m=0}^{1-n} (-tau0)^m/m! J_{n+m},  which is exact for every
   n >= zmin even though J is truncated below zmin.                          *)
JDEG = QDEG + 2;                       (* two derivatives cost two degrees *)
zmin = 1 - JDEG;                       (* dimension bound: degree n has z-order >= 1 - n *)
Print["  substituting into z-orders ", zmin, " .. 1 at degree ", JDEG, " ..."];
Jco = Table[subDeg[Expand[Coefficient[JXg[[i]], z, k]], JDEG], {i, 5}, {k, zmin, 1}];
JTco[i_, n_] := degCutV[
   Expand[Sum[(-tau0)^m/m! Jco[[i, n + m - zmin + 1]], {m, 0, 1 - n}]], tv, JDEG];
JT = Table[Sum[JTco[i, n] z^n, {n, zmin, 1}], {i, 5}];
check["after the shift, [z^0] J = (0, T1, T2, T3, T4)",
  degCutV[Expand[Table[Coefficient[Expand[JT[[i]]], z, 0], {i, 5}] - Join[{0}, tv]], tv, JDEG] ===
    ConstantArray[0, 5]];

section["3. The Bryan-Graber dictionary, in exact arithmetic over Q(zeta_8)"];

(* All algebraic numbers here lie in Q(zeta_8) = Q(i, sqrt2).  Represent zeta_8 by a
   formal symbol w8 with w8^4 = -1, so that i = w8^2 and sqrt2 = w8 - w8^3, and keep
   every coefficient reduced to degree < 4 in w8.  Equality is then syntactic: no
   Simplify, no RootReduce, no nested radicals.  (Working with (1+I)/Sqrt[2] directly
   leaves the denominators 1/(1 - zeta_8^m) unrationalised; zero tests then need
   Simplify on large algebraic expressions, which is what made earlier runs take hours.) *)
red[e_] := Expand[Expand[e] //. w8^n_Integer /; n >= 4 :> -w8^(n - 4)];
invQ[p_] := Module[{g = PolynomialExtendedGCD[red[p], w8^4 + 1, w8]}, red[g[[2, 1]]/g[[1]]]];
iQ = w8^2; sq2Q = w8 - w8^3;
toC[e_] := e /. w8 -> Exp[I Pi/4];          (* back to C, for display and cross-checks only *)
check["Q(zeta_8): w8^4 = -1, i^2 = -1, sqrt2^2 = 2, w8 sqrt2 = 1 + i, and sqrt2 > 0",
  red[w8^4] === -1 && red[iQ^2] === -1 && red[sq2Q^2] === 2 && red[w8 sq2Q - 1 - iQ] === 0 &&
  FullSimplify[toC[sq2Q] - Sqrt[2]] === 0];

sQ = {0, 2, sq2Q, sq2Q, sq2Q};              (* s_j = sqrt(2 - chi_V(gamma_j)) *)
check["s_j^2 = 2 - chi_V(gamma_j)",
  Table[red[sQ[[i]]^2], {i, 5}] === Table[2 - chi[[5, i]], {i, 5}]];
Mmat = Table[red[iQ sQ[[j + 1]] chi[[nodeChar[[k]], j + 1]]], {j, 4}, {k, 4}];  (* T_j = sum_k M_jk y_k *)
etaTw = DiagonalMatrix[Table[1/cent[[j + 1]], {j, 4}]];

check["McKay: sum_j |gamma_j|(2-chi_V) chi_k chi_m = |G| C_km",
  Table[Sum[clSize[[j]] (2 - chi[[5, j]]) chi[[nodeChar[[k]], j]] chi[[nodeChar[[m]], j]], {j, 5}],
    {k, 4}, {m, 4}] === nG Cart];
check["M is an isometry: M^T eta M = -C = E_i . E_j",
  (red /@ Flatten[Transpose[Mmat] . etaTw . Mmat + Cart]) === ConstantArray[0, 16]];

yv = {y1, y2, y3, y4};
Tofy = Mmat . yv;
mbeta[b_] := Sum[b[[k]] marks[[k]], {k, 4}];
pairCB[b_, l_] := Sum[b[[k]] Cart[[k, l]], {k, 4}];                            (* <beta, alpha_l> *)
Qres[b_] := Exp[2 Pi I mbeta[b]/nG - Sum[pairCB[b, l] yv[[l]], {l, 4}]];     (* exact *)
Q0[b_] := red[w8^mbeta[b]];                                                   (* its value at y = 0 *)

check["Q0 = zeta_8^(m_beta) equals exp(2 pi i m_beta/|G|) for every positive root",
  And @@ Table[FullSimplify[toC[Q0[b]] - Exp[2 Pi I mbeta[b]/nG]] === 0, {b, posRoots}]];
check["1 - Q0 is invertible in Q(zeta_8) for every positive root (no pole at the orbifold point)",
  And @@ Table[red[(1 - Q0[b]) invQ[1 - Q0[b]]] === 1, {b, posRoots}]];

section["4. Structure constants of QH*(Y) (Bryan-Gholampour Thm 1)"];

tBG = lam;
cUp[i_, j_, k_] := tBG Sum[
   pairCB[b, i] pairCB[b, j] (1 + Qres[b])/(1 - Qres[b]) b[[k]], {b, posRoots}];
cZero[i_, j_] := -tBG^2 nG Cart[[i, j]];

(* consistency: lowering with g = -C gives d^3 F_Y, which must be totally symmetric *)
gRes = -Cart;
d3F[i_, j_, k_] := Sum[cUp[i, j, l] gRes[[l, k]], {l, 4}];
check["d^3 F_Y is totally symmetric (Frobenius condition) at a random point",
  Module[{pt = Thread[yv -> {1/7, 2/9, -1/5, 3/11}], s = True},
   Do[If[Simplify[(d3F[i, j, k] - d3F[i, k, j]) /. pt] =!= 0, s = False],
     {i, 4}, {j, 4}, {k, 4}]; s]];

section["5. The quantum differential equation"];

(* Fast total-degree truncation: filter monomials directly (Series is far too slow). *)
cutDeg[e_, vars_, d_] := Module[{ex = Expand[e], terms},
  terms = If[Head[ex] === Plus, List @@ ex, {ex}];
  Total[Select[terms, Total[Exponent[#, vars]] <= d &]]];
zeroQ[e_] := red[e];          (* canonical form: a quantity is zero iff zeroQ returns 0 *)

(* J as a function of the resolution coordinates y.  Truncate the derivatives to
   degree QDEG BEFORE multiplying by c: c starts in degree 0 and the residual is
   truncated at QDEG, so nothing of higher degree can contribute.              *)
Jy  = Table[red[JT[[i]] /. Thread[tv -> Tofy]], {i, 5}];
JyC = Table[cutDeg[Jy[[i]], yv, QDEG], {i, 5}];
dJ  = Table[cutDeg[D[Jy[[i]], yv[[a]]], yv, QDEG], {i, 5}, {a, 4}];
ddJ = Table[cutDeg[D[Jy[[i]], yv[[a]], yv[[b]]], yv, QDEG], {i, 5}, {a, 4}, {b, 4}];

Print["  expanding the structure constants to degree ", QDEG, " in Q(zeta_8) ..."];
(* With Q = Q0 (1 + w), w = e^{-l} - 1, Q0 = zt^(m_beta):
       (1+Q)/(1-Q) = A/B + sum_{n>=1} (2/B) (Q0/B)^n w^n,    A = 1 + Q0,  B = 1 - Q0,
   with 1/B computed in Q(zeta_8).  zt = w8 gives the Bryan-Graber roots of unity;
   zt = -w8^3 = conj(zeta_8) gives the conjugate ones, used as a control in 6d.  *)
linf[b_] := Sum[pairCB[b, l] yv[[l]], {l, 4}];
wser[b_] := wser[b] = cutDeg[Sum[(-linf[b])^m/m!, {m, 1, QDEG}], yv, QDEG];
fracQz[b_, zt_] := fracQz[b, zt] = Module[{q0 = red[zt^mbeta[b]], binv, r},
   binv = invQ[1 - q0]; r = red[q0 binv];
   cutDeg[red[red[(1 + q0) binv] +
       Sum[red[2 binv r^n] cutDeg[wser[b]^n, yv, QDEG], {n, 1, QDEG}]], yv, QDEG]];
cUpWith[zt_] := Table[cutDeg[red[tBG Sum[pairCB[b, a] pairCB[b, bb] fracQz[b, zt] b[[k]],
      {b, posRoots}]], yv, QDEG], {a, 4}, {bb, 4}, {k, 4}];
cUpS = cUpWith[w8];

check["c_ab^k is symmetric in a,b",
  (red /@ Flatten[Table[cUpS[[a, b, k]] - cUpS[[b, a, k]], {a, 4}, {b, 4}, {k, 4}]]) ===
    ConstantArray[0, 64]];
(* Independent validation of the expansion against the exact, transcendental c_ab^c
   along a ray y = s v.  If every Taylor coefficient through degree QDEG is right the
   error falls like s^(QDEG+1); a wrong coefficient in degree p <= QDEG gives s^p.   *)
check["the Q(zeta_8) expansion is the degree-" <> ToString[QDEG] <>
   " Taylor polynomial of the exact c_ab^c (error ~ s^(QDEG+1) along a ray; all 64 entries)",
  Module[{v = {1/7, 2/9, -1/5, 3/11}, err, ok = True},
   err[a_, bb_, k_, s_] := Abs[N[(toC[cUpS[[a, bb, k]]] - cUp[a, bb, k]) /.
        Thread[yv -> s v] /. lam -> 1, 60]];
   Do[With[{e1 = err[a, bb, k, 10^-3], e2 = err[a, bb, k, 10^-4]},
      If[! (e1 < 10^-45 || e1/e2 > 10^(QDEG + 1/2)), ok = False]],
     {a, 4}, {bb, 4}, {k, 4}];
   ok]];

(* residual:  z d_a d_b J - c_ab^0 (J/z) - sum_c c_ab^c d_c J   *)
resid[i_, a_, b_] := cutDeg[
   red[z ddJ[[i, a, b]] - cZero[a, b] JyC[[i]]/z - Sum[cUpS[[a, b, c]] dJ[[i, c]], {c, 4}]],
   yv, QDEG];

Print["  checking all 10 index pairs (a<=b) and all 5 components, to degree ", QDEG];
{tRes, allres} = AbsoluteTiming[Table[zeroQ[resid[i, a, b]], {a, 4}, {b, a, 4}, {i, 5}]];
Print["  [", Round[tRes, 0.1], " s]  nonzero residuals: ",
  Count[Flatten[allres], _?(# =!= 0 &)], " of ", Length[Flatten[allres]]];
check["QDE residual vanishes identically",
  Flatten[allres] === ConstantArray[0, Length[Flatten[allres]]]];

Do[Module[{r},
   r = Flatten[Table[
      zeroQ[cutDeg[allres[[a, b - a + 1, i]], yv, d] -
        cutDeg[allres[[a, b - a + 1, i]], yv, d - 1]], {a, 4}, {b, a, 4}, {i, 5}]];
   check["  degree " <> ToString[d] <> " of the QDE residual vanishes",
     r === ConstantArray[0, Length[r]]]],
  {d, 0, QDEG}];

Print[""];
Print["  z-orders present in J: ", InputForm[
   Select[Range[zmin, 1], (Coefficient[Expand[Jy[[2]]], z, #] =!= 0) &]]];

DumpSave["QDEcache-MU" <> ToString[MU] <> "-Q" <> ToString[QDEG] <> ".mx",
  {Jy, JyC, dJ, ddJ, cUpS}];

(* ==========================================================================
   6.  Is the pass sharp?
       6a  every truncation is exact (grading + dimension bound)
       6b  non-vacuity: the three terms are individually nonzero and cancel
       6c  one residual written out
       6d  negative controls -- each must be DETECTED; one positive control
       6e  every power of z in J participates
       6f  WDVV for the resolution product as transcribed (independent of J)
   ========================================================================== *)
section["6. Is the pass sharp?"];

termsOf[e_] := With[{ex = Expand[e]},
   Which[ex === 0, {}, Head[ex] === Plus, List @@ ex, True, {ex}]];
expOf[t_, v_] := Together[v D[t, v]/t];
nzQ[e_] := red[e] =!= 0;                     (* exact, since red is canonical *)
SetAttributes[timed, HoldRest];
timed[label_, expr_] := Module[{t, r}, {t, r} = AbsoluteTiming[expr];
   Print["    [", label, ": ", Round[t, 0.1], " s]"]; r];

(* ---- 6a -------------------------------------------------------------- *)
Print["  6a. exactness of the truncations"];
gd = timed["grading scan of J", Flatten[Table[
     {i, expOf[t, z], expOf[t, lam], Total[expOf[t, #] & /@ Xv]},
     {i, 5}, {t, termsOf[JXg[[i]]]}], 1]];
check["grading: every term of J has exp(lambda) + exp(z) = 1 (untwisted) or 0 (twisted)",
  And @@ (#[[2]] + #[[3]] == If[#[[1]] == 1, 1, 0] & /@ gd)];
check["hence every lambda-exponent is >= 0, so the eps-truncation at order MU is exact through degree MU",
  And @@ (#[[3]] >= 0 & /@ gd)];
check["dimension bound: a term of degree n in the flat coordinates has z-order >= 1 - n",
  And @@ (#[[2]] >= 1 - #[[4]] & /@ gd)];
Print["    z-orders present in J, by degree n in the flat coordinates:"];
Do[Print["      n = ", n, ":  ", InputForm[Union[Cases[gd, {_, k_, _, n} :> k]]]], {n, 0, MU}];
check["so z-orders >= " <> ToString[zmin] <> " exhaust J through degree " <> ToString[JDEG] <>
   ": the z-truncation is exact",
  And @@ (#[[2]] >= zmin & /@ Select[gd, #[[4]] <= JDEG &])];

(* ---- 6b -------------------------------------------------------------- *)
Print["  6b. non-vacuity"];
allPieces = timed["the three terms of all 50 residuals", Table[
    {cutDeg[red[z ddJ[[i, a, b]]], yv, QDEG],
     cutDeg[red[-cZero[a, b] JyC[[i]]/z], yv, QDEG],
     cutDeg[red[-Sum[cUpS[[a, b, c]] dJ[[i, c]], {c, 4}]], yv, QDEG]},
    {a, 4}, {b, a, 4}, {i, 5}]];
coefKeys[e_] := If[red[e] === 0, {},
   Keys[CoefficientRules[red[z^10 e], Join[yv, {z}]]]];
stats = Flatten[Table[
     With[{p = allPieces[[a, b - a + 1, i]]},
      With[{keys = Union @@ (coefKeys /@ p)},
       {Length[keys], Count[p, _?(red[#] =!= 0 &)], Union[(Last /@ keys) - 10]}]],
     {a, 4}, {b, a, 4}, {i, 5}], 2];
Print["    scalar identities verified (one per y-monomial and power of z): ", Total[stats[[All, 1]]]];
Print["    residuals whose three terms all vanish (trivially satisfied): ",
  Count[stats, {0, _, _}], " of 50"];
Print["    residuals with exactly two nonzero terms: ", Count[stats, {_, 2, _}],
  ";  with all three nonzero: ", Count[stats, {_, 3, _}]];
Print["    powers of z at which identities are verified: ", InputForm[Union @@ stats[[All, 3]]]];
check["no residual has exactly one nonzero term (consistency with the pass)",
  Count[stats, {_, 1, _}] == 0];
check["some residuals involve all three terms, so c_ab^0 and the instanton-corrected c_ab^c both participate",
  Count[stats, {_, 3, _}] > 0];

(* ---- 6c -------------------------------------------------------------- *)
Print["  6c. one residual written out: (a,b) = (1,2) = (central node, outer node),"];
Print["      component along 1_{gamma_2}, through total degree 1;  w8 = zeta_8 = (1+i)/sqrt2"];
Module[{p = allPieces[[1, 2, 3]],
   names = {"   z d_a d_b J   ", " - c_ab^0 J / z  ", " - c_ab^c d_c J  "}},
  Do[Print["    ", names[[k]], "= ", InputForm[Collect[cutDeg[p[[k]], yv, 1], {z, w8}]]], {k, 3}];
  Print["    sum              = ", InputForm[red[cutDeg[Total[p], yv, 1]]]]];

(* ---- 6d -------------------------------------------------------------- *)
Print["  6d. negative controls (each must be detected) and one positive control"];
derivs[jy_] := {Table[cutDeg[jy[[i]], yv, QDEG], {i, 5}],
   Table[cutDeg[D[jy[[i]], yv[[c]]], yv, QDEG], {i, 5}, {c, 4}],
   Table[cutDeg[D[jy[[i]], yv[[a]], yv[[b]]], yv, QDEG], {i, 5}, {a, 4}, {b, 4}]};
residD[dd_, c0f_, cup_, i_, a_, b_] := cutDeg[red[z dd[[3, i, a, b]] - c0f[a, b] dd[[1, i]]/z
     - Sum[cup[[a, b, c]] dd[[2, i, c]], {c, 4}]], yv, QDEG];
sample = Flatten[Table[{a, b, i}, {a, 4}, {b, a, 4}, {i, 5}], 2];
firstHit[dd_, c0f_, cup_] := Catch[
   Do[If[nzQ[residD[dd, c0f, cup, s[[3]], s[[1]], s[[2]]]], Throw[s]], {s, sample}]; None];
allVanish[dd_, c0f_, cup_] :=
  And @@ (zeroQ[residD[dd, c0f, cup, #[[3]], #[[1]], #[[2]]]] === 0 & /@ sample);

ddM = {JyC, dJ, ddJ};
c0Flip[a_, b_] := -cZero[a, b];
check["the conjugate root of unity -w8^3 is conj(zeta_8)",
  FullSimplify[toC[-w8^3] - Exp[-I Pi/4]] === 0];
cUpConj = timed["c_ab^c at the conjugate roots of unity", cUpWith[-w8^3]];
cUpCl = Table[tBG Sum[pairCB[b, a] pairCB[b, bb] b[[k]], {b, posRoots}], {a, 4}, {bb, 4}, {k, 4}];
(* The Galois automorphism zeta_8 -> conj(zeta_8) sends i -> -i and fixes sqrt2, so it
   sends M -> -M, i.e. y -> -y.  J has rational coefficients, so it maps the residual for
   (M, zeta) to that for (-M, conj zeta): the positive control below is forced by the
   main result, and controls 3 and 4 are Galois conjugate -- one fails iff the other does. *)
ddNeg = timed["derivatives for the branch -M",
   derivs[Table[Jy[[i]] /. Thread[yv -> -yv], {i, 5}]]];

With[{h = timed["control 1", firstHit[ddM, c0Flip, cUpS]]},
  check["control 1: flipping the sign of c_ab^0 is detected (first failure at (a,b,i) = " <>
    ToString[h] <> ")", h =!= None]];
With[{h = timed["control 2", firstHit[ddM, cZero, cUpCl]]},
  check["control 2: dropping the instanton corrections, (1+Q)/(1-Q) -> 1, is detected (" <>
    ToString[h] <> ")", h =!= None]];
With[{h = timed["control 3", firstHit[ddM, cZero, cUpConj]]},
  check["control 3: branch M with the conjugate roots of unity is detected (" <>
    ToString[h] <> ")", h =!= None]];
With[{h = timed["control 4", firstHit[ddNeg, cZero, cUpS]]},
  check["control 4: branch -M with the original roots of unity is detected (" <>
    ToString[h] <> ")", h =!= None]];
check["positive control: the Galois-conjugate dictionary (-M, conjugate roots) also satisfies the QDE",
  timed["positive control", allVanish[ddNeg, cZero, cUpConj]]];

(* ---- 6e -------------------------------------------------------------- *)
Print["  6e. every power of z in J participates"];
Do[With[{h = firstHit[derivs[Table[Coefficient[Expand[Jy[[i]]], z, n] z^n, {i, 5}]], cZero, cUpS]},
    check["  dropping the z^" <> ToString[n] <> " part of J would violate the QDE", h =!= None]],
  {n, zmin, 1}];

(* ---- 6f -------------------------------------------------------------- *)
Print["  6f. WDVV for the resolution product as transcribed (does not involve J)"];
wdvvRes[c0f_, cup_] := Flatten[Table[
    Join[{cutDeg[red[Sum[cup[[a, b, k]] c0f[k, c] - cup[[b, c, k]] c0f[a, k], {k, 4}]], yv, QDEG]},
     Table[cutDeg[red[c0f[a, b] KroneckerDelta[c, m] + Sum[cup[[a, b, k]] cup[[k, c, m]], {k, 4}]
         - c0f[b, c] KroneckerDelta[a, m] - Sum[cup[[b, c, k]] cup[[a, k, m]], {k, 4}]], yv, QDEG],
      {m, 4}]],
    {a, 4}, {b, 4}, {c, 4}]];
w1 = timed["WDVV", wdvvRes[cZero, cUpS]];
check["WDVV holds for c_ab^0 = -t^2|G|<a_a,a_b> with the instanton-corrected c_ab^c (" <>
   ToString[Length[w1]] <> " identities, to degree " <> ToString[QDEG] <> ")",
  (zeroQ /@ w1) === ConstantArray[0, Length[w1]]];
check["WDVV fails if the sign of c_ab^0 is flipped (so WDVV pins that sign independently of J)",
  Or @@ (nzQ /@ wdvvRes[c0Flip, cUpS])];

Print[""];
Print[StringRepeat["=", 70]];
If[$nFail == 0, Print["ALL CHECKS PASSED"], Print[ToString[$nFail], " CHECK(S) FAILED"]];
Print[StringRepeat["=", 70]];
Exit[If[$nFail == 0, 0, 1]];
