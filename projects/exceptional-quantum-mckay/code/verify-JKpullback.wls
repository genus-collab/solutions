#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   verify-JKpullback.wls                                   (Step 7, Stage A)

   The user's procedure, carried out through finite degree:

     Pi(x)       twisted periods of the Brini-Ma-Strachan mirror of Y
                 (main_D.tex Sec. 4); they solve Y's QDE (BMS theorem, Sec. 4.6).
     B           comparison matrix at the orbifold point, main_D.tex Prop. 5.1,
                 (5.81) for D4.  By eq:B_structure its columns are the value and
                 the first derivatives of Pi at the orbifold point.
     B^-1 Pi     hence equals J0, the solution of Y's QDE with J0(0) = z 1_0 and
                 d_g J0(0) = 1_g (both solve the same QDE with the same gradient at
                 the orbifold point).  Its Taylor coefficients follow exactly from
                 Bryan-Gholampour's closed-form structure constants.
     Delta^-1    the QRR operator of main.tex Secs 4 and 7; it maps the cone of
                 [C^2/Q8] to the cone of [pt/Q8].
     Birkhoff    on [pt/Q8] the cone is a product of point cones, so a point lies
                 on it iff every f_alpha-component phi_alpha satisfies
                 [z^-k] log(phi_alpha/z) = 0 for all k >= 2; the factorisation
                 then returns the Jarvis-Kimura J-function
                 z sum_alpha e^(u_alpha/z) f_alpha,  u_alpha = [z^-1] log(phi_alpha/z).

   Run:  wolframscript -file verify-JKpullback.wls [N]    (default N = 6)
         Needs Jcache-MU6.mx (written by verify-QDE.wls) for the cross-checks.
   ========================================================================== *)

$nFail = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]},
  If[! ok, $nFail++]; Print[If[ok, "PASS  ", "FAIL  "], label]];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 66 - StringLength[s]]]]);
SetAttributes[timed, HoldRest];
timed[label_, expr_] := Module[{t, r}, {t, r} = AbsoluteTiming[expr];
   Print["    [", label, ": ", Round[t, 0.1], " s]"]; r];

NDEG = If[Length[$ScriptCommandLine] > 1, ToExpression[$ScriptCommandLine[[2]]], 6];
MU = 6;                  (* the Section 7 J-function is cached at MU = 6 *)
QDEG = NDEG - 2;         (* jet of the structure constants needed for J0 through degree NDEG *)
ZMAX = NDEG + 2;         (* positive powers of z kept in Delta^-1 and in products (see Sec. 6) *)
Print["J0, Delta^-1 J0 and the Jarvis-Kimura test through total degree ", NDEG];

(* ---- group and root data (as in verify-QDE.wls) ------------------------- *)
chi = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1},
       {1, 1, -1, -1, 1}, {2, -2, 0, 0, 0}};     (* rows chi1..chi5; columns gamma0..gamma4 = 1, -1, +-a, +-b, +-ab *)
dims = chi[[All, 1]]; clSize = {1, 1, 2, 2, 2}; nG = 8; cent = nG/clSize;
nodeChar = {5, 2, 3, 4}; marks = {2, 1, 1, 1};
posRoots = {{1,0,0,0},{0,1,0,0},{0,0,1,0},{0,0,0,1},
            {1,1,0,0},{1,0,1,0},{1,0,0,1},
            {1,1,1,0},{1,1,0,1},{1,0,1,1},
            {1,1,1,1},{2,1,1,1}};
Cart = {{2, -1, -1, -1}, {-1, 2, 0, 0}, {-1, 0, 2, 0}, {-1, 0, 0, 2}};   (* D_4, central node first *)

(* ---- polynomial helpers (monomial filters: Series is far too slow) ------- *)
yv = {y1, y2, y3, y4};
termsOf[e_] := With[{ex = Expand[e]}, Which[ex === 0, {}, Head[ex] === Plus, List @@ ex, True, {ex}]];
cutDeg[e_, vars_, d_] := Total[Select[termsOf[e], Total[Exponent[#, vars]] <= d &]];
homPart[e_, p_] := Total[Select[termsOf[e], Total[Exponent[#, yv]] == p &]];
cutZ[e_] := Total[Select[termsOf[e], Exponent[#, z] <= ZMAX &]];
cutYZ[e_] := Total[Select[termsOf[e], (Total[Exponent[#, yv]] <= NDEG && Exponent[#, z] <= ZMAX) &]];
degCutV[e_, vars_, d_] :=
  Normal@Series[Expand[e /. Thread[vars -> tq vars]], {tq, 0, d}] /. tq -> 1;

(* ========================================================================== *)
section["1. The Section 7 J-function (for the cross-checks in Sec. 7)"];

CACHE = "Jcache-MU" <> ToString[MU] <> ".mx";
If[! FileExistsQ[CACHE], Print["  ", CACHE, " not found: run verify-QDE.wls first"]; Exit[1]];
Get[CACHE];
Xv = {XX1, XX2, XX3, XX4};
check["J = z 1_0 + O(z^0)", Coefficient[Expand[JXg], z, 1] == UnitVector[5, 1]];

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
JDEG = NDEG; zmin = 1 - JDEG;
Print["  substituting into z-orders ", zmin, " .. 1 at degree ", JDEG, " ..."];
Jco = Table[subDeg[Expand[Coefficient[JXg[[i]], z, k]], JDEG], {i, 5}, {k, zmin, 1}];
JTco[i_, n_] := degCutV[
   Expand[Sum[(-tau0)^m/m! Jco[[i, n + m - zmin + 1]], {m, 0, 1 - n}]], tv, JDEG];
JT = Table[Sum[JTco[i, n] z^n, {n, zmin, 1}], {i, 5}];      (* J at tau^0 = 0, flat coordinates T *)
check["after the string shift, [z^0] J = (0, T1, T2, T3, T4)",
  degCutV[Expand[Table[Coefficient[Expand[JT[[i]]], z, 0], {i, 5}] - Join[{0}, tv]], tv, JDEG] ===
    ConstantArray[0, 5]];

(* ========================================================================== *)
section["2. Q(zeta_8) arithmetic and the Bryan-Graber dictionary"];

red[e_] := Expand[Expand[e] //. w8^n_Integer /; n >= 4 :> -w8^(n - 4)];
invQ[p_] := Module[{g = PolynomialExtendedGCD[red[p], w8^4 + 1, w8]}, red[g[[2, 1]]/g[[1]]]];
iQ = w8^2; sq2Q = w8 - w8^3;
toC[e_] := e /. w8 -> Exp[I Pi/4];
check["Q(zeta_8): w8^4 = -1, i^2 = -1, sqrt2^2 = 2, w8 sqrt2 = 1 + i, and sqrt2 > 0",
  red[w8^4] === -1 && red[iQ^2] === -1 && red[sq2Q^2] === 2 && red[w8 sq2Q - 1 - iQ] === 0 &&
  FullSimplify[toC[sq2Q] - Sqrt[2]] === 0];

sQ = {0, 2, sq2Q, sq2Q, sq2Q};                          (* s_j = sqrt(2 - chi_V(gamma_j)) *)
Mmat = Table[red[iQ sQ[[j + 1]] chi[[nodeChar[[k]], j + 1]]], {j, 4}, {k, 4}];   (* T = M y *)
etaTw = DiagonalMatrix[Table[1/cent[[j + 1]], {j, 4}]];
check["McKay: sum_j |gamma_j|(2-chi_V) chi_k chi_m = |G| C_km",
  Table[Sum[clSize[[j]] (2 - chi[[5, j]]) chi[[nodeChar[[k]], j]] chi[[nodeChar[[m]], j]], {j, 5}],
    {k, 4}, {m, 4}] === nG Cart];
check["M is an isometry: M^T eta M = -C",
  (red /@ Flatten[Transpose[Mmat] . etaTw . Mmat + Cart]) === ConstantArray[0, 16]];

mbeta[b_] := Sum[b[[k]] marks[[k]], {k, 4}];
pairCB[b_, l_] := Sum[b[[k]] Cart[[k, l]], {k, 4}];                           (* <beta, alpha_l> *)
Qres[b_] := Exp[2 Pi I mbeta[b]/nG - Sum[pairCB[b, l] yv[[l]], {l, 4}]];
tBG = lam;
cUp[i_, j_, k_] := tBG Sum[pairCB[b, i] pairCB[b, j] (1 + Qres[b])/(1 - Qres[b]) b[[k]], {b, posRoots}];
cZero[i_, j_] := -tBG^2 nG Cart[[i, j]];
d3F[i_, j_, k_] := Sum[cUp[i, j, l] (-Cart[[l, k]]), {l, 4}];      (* lowered with g = -C *)

(* ========================================================================== *)
section["3. Dictionary with main_D.tex (derived and checked, not fitted)"];

(* main_D.tex labels: nodes (E1,E2,E3,E4) = (rho_A, rho_2 central, rho_B, rho_C);
   twisted classes ([a],[b],[ab],[-1]).  Ours: nodes (central, chi2, chi3, chi4);
   twisted classes (gamma1..gamma4) = (-1, +-a, +-b, +-ab).  a = diag(i,-i), b = [[0,1],[-1,0]]
   in both drafts. *)
nodeMap  = {2, 1, 3, 4};      (* main_D node v  -> our node *)
classMap = {2, 3, 4, 1};      (* main_D class g -> our twisted index j *)
chiMain = {{1, -1, -1, 1}, {0, 0, 0, -2}, {-1, 1, -1, 1}, {-1, -1, 1, 1}};   (* eq:characters_Q8 *)
check["characters: main_D.tex (eq:characters_Q8) = ours under the relabelling",
  Table[chiMain[[v, g]], {v, 4}, {g, 4}] ===
   Table[chi[[nodeChar[[nodeMap[[v]]]], classMap[[g]] + 1]], {v, 4}, {g, 4}]];

h8 = red[iQ invQ[2 sq2Q]];                                       (* i/(2 sqrt2) *)
Dmain = {{h8, -h8, -h8, iQ/4}, {0, 0, 0, -iQ/2},
         {-h8, h8, -h8, iQ/4}, {-h8, -h8, h8, iQ/4}};           (* eq:BG_D4, t = D x *)
clMain = {2, 2, 2, 1}; sMain = {sq2Q, sq2Q, sq2Q, 2};
check["eq:BG_D4 agrees with its defining formula D_vg = |(g)|/|G| sqrt(chi_Q(g)-2) chi_v(g)",
  (red /@ Flatten[Table[Dmain[[v, g]] - clMain[[g]]/nG iQ sMain[[g]] chiMain[[v, g]], {v, 4}, {g, 4}]])
   === ConstantArray[0, 16]];
Dours = ConstantArray[0, {4, 4}];
Do[Dours[[nodeMap[[v]], classMap[[g]]]] = Dmain[[v, g]], {v, 4}, {g, 4}];
check["main_D.tex's D inverts our M: t = -C y and T = M y, i.e. D M = -C",
  (red /@ Flatten[Dours . Mmat + Cart]) === ConstantArray[0, 16]];

etaMain = {1/4, 1/4, 1/4, 1/8};                                  (* eq:eta_D4, twisted part; nu = lam *)
check["pairings: eq:eta_D4 = ours (twisted part, and 1/(8 nu^2) = 1/(8 lam^2) on 1)",
  Table[etaMain[[g]], {g, 4}] === Table[etaTw[[classMap[[g]], classMap[[g]]]], {g, 4}]];

qOPmain = -Pi I/4 {1, 2, 1, 1};                                  (* main_D.tex: q at OP, its labels *)
check["orbifold point: exp(-<beta, s_OP>) = exp(2 pi i m_beta/|G|) for all 12 positive roots",
  And @@ Table[Module[{bm = b[[nodeMap]]},
      FullSimplify[Exp[-bm . qOPmain] - Exp[2 Pi I mbeta[b]/nG]] === 0], {b, posRoots}]];

sOP = Inverse[Cart] . (-Pi I/4 {2, 1, 1, 1});                    (* coroot coordinates of OP, our labels *)
cGWmain[i_, j_, k_] := -nu Sum[pairCB[b, i] pairCB[b, j] pairCB[b, k] *
     Coth[Sum[pairCB[b, m] (sOP[[m]] + yv[[m]]), {m, 4}]/2], {b, posRoots}];   (* eq:cBG_app *)
check["structure constants: eq:cBG_app (main_D.tex) = Bryan-Gholampour's as used here, with nu = lam",
  Module[{pt = Thread[yv -> {1/7, 2/9, -1/5, 3/11}], ok = True},
   Do[If[Abs[N[(cGWmain[i, j, k] - (d3F[i, j, k] /. lam -> nu)) /. pt /. nu -> 1, 50]] > 10^-40,
       ok = False], {i, 4}, {j, i, 4}, {k, j, 4}]; ok]];
Print["  J-function conventions: main_D.tex eq:Jfunc_big has J = z 1 + tau + sum <..., phi_i/(z-psi)> phi^i"];
Print["  and z d_alpha J = phi_alpha * J, the same as main.tex Secs 7-9."];

(* ========================================================================== *)
section["4. Structure constants of QH(Y) to degree " <> ToString[QDEG] <> ", over Q(zeta_8)"];

linf[b_] := Sum[pairCB[b, l] yv[[l]], {l, 4}];
wser[b_] := wser[b] = cutDeg[Sum[(-linf[b])^m/m!, {m, 1, QDEG}], yv, QDEG];
fracQz[b_, zt_] := fracQz[b, zt] = Module[{q0 = red[zt^mbeta[b]], binv, r},
   binv = invQ[1 - q0]; r = red[q0 binv];
   cutDeg[red[red[(1 + q0) binv] +
       Sum[red[2 binv r^n] cutDeg[wser[b]^n, yv, QDEG], {n, 1, QDEG}]], yv, QDEG]];
cUpWith[zt_] := Table[cutDeg[red[tBG Sum[pairCB[b, a] pairCB[b, bb] fracQz[b, zt] b[[k]],
      {b, posRoots}]], yv, QDEG], {a, 4}, {bb, 4}, {k, 4}];
cUpS = timed["structure constants", cUpWith[w8]];
check["the Q(zeta_8) expansion is the degree-" <> ToString[QDEG] <>
   " Taylor polynomial of the exact c_ab^c (error ~ s^(QDEG+1) along a ray; all 64 entries)",
  Module[{v = {1/7, 2/9, -1/5, 3/11}, err, ok = True},
   err[a_, bb_, k_, s_] := Abs[N[(toC[cUpS[[a, bb, k]]] - cUp[a, bb, k]) /.
        Thread[yv -> s v] /. lam -> 1, 60]];
   Do[With[{e1 = err[a, bb, k, 10^-3], e2 = err[a, bb, k, 10^-4]},
      If[! (e1 < 10^-45 || e1/e2 > 10^(QDEG + 1/2)), ok = False]],
     {a, 4}, {bb, 4}, {k, 4}];
   ok]];

(* ========================================================================== *)
section["5. B^-1 Pi = J0: Y's QDE integrated from the orbifold point"];

(* Write J0 = sum_k J_k z^k.  The QDE  z d_a d_b J = c_ab^0 J/z + c_ab^c d_c J  gives
       d_a d_b J_{m-1} = c_ab^0 J_{m+1} + c_ab^c d_c J_m ,
   with J_1 = 1_0, J_0 = (0, M y) (so J0(0) = z 1_0 and d_g J0(0) = 1_g), and J_k(0) = 0,
   grad J_k(0) = 0 for k <= -1.  A homogeneous f of degree p+2 with given Hessian H of
   degree p is  f = sum_ab y_a y_b H_ab / ((p+2)(p+1))  (Euler); the Hessian of the
   result is then compared with H, which tests the integrability (WDVV) of the data.   *)
makeJ0[c0f_, cup_, Mm_] := Module[{Jk, H, f, integ = True},
  Jk[1] = UnitVector[5, 1];
  Jk[0] = Join[{0}, red /@ (Mm . yv)];
  Do[
   H = Table[cutDeg[red[c0f[a, b] Jk[-n + 2][[i]] +
         Sum[cup[[a, b, c]] D[Jk[-n + 1][[i]], yv[[c]]], {c, 4}]], yv, QDEG],
     {a, 4}, {b, 4}, {i, 5}];
   f = Table[red[Sum[Sum[yv[[a]] yv[[b]] homPart[H[[a, b, i]], p], {a, 4}, {b, 4}]/((p + 2) (p + 1)),
        {p, 0, QDEG}]], {i, 5}];
   If[! And @@ Flatten[Table[red[cutDeg[D[f[[i]], yv[[a]], yv[[b]]] - H[[a, b, i]], yv, QDEG]] === 0,
        {a, 4}, {b, 4}, {i, 5}]], integ = False];
   Jk[-n] = f,
   {n, 1, NDEG - 1}];
  {Sum[Jk[k] z^k, {k, -(NDEG - 1), 1}], integ}];

{J0, integ0} = timed["J0 through degree " <> ToString[NDEG], makeJ0[cZero, cUpS, Mmat]];
check["the QDE data are integrable at every step (Hessians of J0 reproduce the right-hand sides)", integ0];
check["dimension bound: the degree-n part of J0 has z-order >= 1 - n",
  And @@ Flatten[Table[Exponent[t, z] >= 1 - Total[Exponent[t, yv]], {i, 5}, {t, termsOf[J0[[i]]]}]]];

(* ========================================================================== *)
section["6. Delta^-1, and the Birkhoff factorisation on the [pt/Q8] side"];

(* Delta = D0 hDelta with D0 = diag(lam,1,1,1,1) and hDelta_i = exp(sum_k gco[i,k] (z/lam)^k)
   (main.tex Sec. 7; verify-QDE.wls Sec. 1).  Truncating every factor at z^ZMAX is exact
   for the coefficients tested: a product contributes to z^-k (k >= 2) at y-degree <= N only
   through factors of z-order <= N - 3; this is also checked directly below.              *)
gco[0, k_] := 2 BernoulliB[k + 1]/(k (k + 1));
gco[1, k_] := 2 (2^-k - 1) BernoulliB[k + 1]/(k (k + 1));
gco[i_, k_] := (4^-k - 2^-k) BernoulliB[k + 1]/(k (k + 1));
expTrunc[s_] := Module[{r = 1, t = 1}, Do[t = cutZ[Expand[t s/m]]; r += t, {m, 1, ZMAX}]; Expand[r]];
dInv[g_] := Table[If[i == 0, 1/lam, 1] expTrunc[-Sum[g[i, k] (z/lam)^k, {k, ZMAX}]], {i, 0, 4}];
dFwd[g_] := Table[If[i == 0, lam, 1] expTrunc[Sum[g[i, k] (z/lam)^k, {k, ZMAX}]], {i, 0, 4}];
invSer[P_] := Module[{p0 = Coefficient[P, z, 0], r, s = 1, t = 1},
   r = Expand[(P - p0)/p0]; Do[t = cutZ[Expand[-t r]]; s += t, {m, 1, ZMAX}]; Expand[s/p0]];

(* returns, for each alpha: {negative coefficients [z^-k] log(phi/z), k = 2..N; u_alpha;
   number of terms of delta at z^-2 or below; number of identities; P has no z^-} *)
jkTest[J_, dd_] := Module[{v, phi},
  v = Table[cutYZ[red[dd[[i]] J[[i]]]], {i, 5}];
  phi = Table[cutYZ[red[Sum[v[[i]] clSize[[i]] chi[[a, i]]/dims[[a]], {i, 5}]]], {a, 5}];
  Table[Module[{P, Pinv, delta, pw = 1, logS = 0, keys = Table[{}, {NDEG}]},
     P = Expand[(phi[[a]]/z) /. Thread[yv -> 0]];
     Pinv = invSer[P];
     delta = cutYZ[red[Pinv phi[[a]]/z - 1]];
     Do[pw = cutYZ[red[pw delta]]; logS += (-1)^(m + 1) pw/m;
        Do[With[{cf = red[Coefficient[pw, z, -k]]},
            If[cf =!= 0, keys[[k]] = Union[keys[[k]], Keys[CoefficientRules[cf, yv]]]]], {k, 2, NDEG}],
       {m, NDEG}];
     logS = red[logS];
     {Table[red[Coefficient[logS, z, -k]], {k, 2, NDEG}],
      red[Coefficient[logS, z, -1]],
      Length[Select[termsOf[delta], Exponent[#, z] <= -2 &]],
      Total[Length /@ keys[[2 ;; NDEG]]],
      Min[Append[Exponent[#, z] & /@ termsOf[P], 0]] >= 0}], {a, 5}]];
passesQ[res_] := And @@ (#[[5]] & /@ res) && Flatten[res[[All, 1]]] === ConstantArray[0, 5 (NDEG - 1)];

res0 = timed["Delta^-1 J0 and the logarithms", jkTest[J0, dInv[gco]]];
check["the y = 0 part of each f_alpha-component of Delta^-1 J0, divided by z, is a power series in z",
  And @@ (#[[5]] & /@ res0)];
check["Delta^-1 J0 lies on the Jarvis-Kimura cone: [z^-k] log(phi_alpha/z) = 0 for 2 <= k <= " <>
   ToString[NDEG] <> ", all five alpha", passesQ[res0]];
Do[check["  alpha = " <> ToString[a] <> ": every [z^-k] log(phi/z), k >= 2, vanishes",
   res0[[a, 1]] === ConstantArray[0, NDEG - 1]], {a, 5}];
uJK = res0[[All, 2]];
Print["  non-vacuity: terms of delta_alpha at z^-2 or below (before the logarithm): ",
  InputForm[res0[[All, 3]]]];
Print["  scalar identities verified (one per alpha, power z^-k, y-monomial): ", Total[res0[[All, 4]]]];
check["the cancellation is non-trivial: every delta_alpha has terms at z^-2 or below", And @@ (# > 0 & /@ res0[[All, 3]])];
Print["  so the Birkhoff factorisation returns the Jarvis-Kimura J-function z sum e^(u_alpha/z) f_alpha, with"];
Do[Print["    u_", a, " = ", InputForm[Collect[cutDeg[uJK[[a]], yv, 1], yv]], " + O(y^2)"], {a, 5}];

resZ = timed["the same with three more powers of z kept",
   Block[{ZMAX = ZMAX + 3}, jkTest[J0, dInv[gco]]]];
check["the z-truncation is exact: keeping three more positive powers of z changes nothing",
  resZ[[All, 1 ;; 2]] === res0[[All, 1 ;; 2]]];

(* ========================================================================== *)
section["7. Cross-checks against the Section 7 Birkhoff factorisation"];

Jy = Table[red[JT[[i]] /. Thread[tv -> Mmat . yv]], {i, 5}];
check["J0 = the Section 7 J-function (Jcache-MU6.mx) through degree " <> ToString[NDEG] <> ", every power of z",
  (red[cutDeg[#, yv, NDEG]] & /@ (J0 - Jy)) === ConstantArray[0, 5]];
u7 = Table[red[cutDeg[
      (-tau0 + lam Sum[XofT[[i]] clSize[[i + 1]] chi[[a, i + 1]]/dims[[a]], {i, 4}]) /.
        Thread[tv -> Mmat . yv], yv, NDEG]], {a, 5}];
check["u_alpha read off = the Jarvis-Kimura coordinates of Section 7 (inverse mirror map and string shift)",
  (red /@ (uJK - u7)) === ConstantArray[0, 5]];
check["positive control: the Section 7 J-function itself passes the Jarvis-Kimura test",
  timed["positive control (Section 7 J)", passesQ[jkTest[Jy, dInv[gco]]]]];

(* ========================================================================== *)
section["8. Controls: each negative control must be detected"];

fails[res_] := ! passesQ[res];
c0Flip[a_, b_] := -cZero[a, b];
cUpConj = timed["structure constants at the conjugate roots of unity", cUpWith[-w8^3]];
gcoP[i_, k_] := gco[i, k] + If[{i, k} === {2, 1}, 1/7, 0];

J0br = First[makeJ0[cZero, cUpConj, Mmat]];
check["control 1: the wrong root-of-unity branch (conjugate roots, same M) is detected",
  fails[jkTest[J0br, dInv[gco]]]];
{J0c0, int0c0} = makeJ0[c0Flip, cUpS, Mmat];
check["control 2: flipping the sign of c^0 is detected (also breaks integrability: " <>
   ToString[! int0c0] <> ")", fails[jkTest[J0c0, dInv[gco]]]];
check["control 3: perturbing one Bernoulli coefficient of Delta (sector gamma_2, k = 1) is detected",
  fails[jkTest[J0, dInv[gcoP]]]];
check["control 4: Delta in place of Delta^-1 is detected", fails[jkTest[J0, dFwd[gco]]]];
check["control 5: omitting Delta altogether is detected", fails[jkTest[J0, ConstantArray[1, 5]]]];
J0gal = First[makeJ0[cZero, cUpConj, -Mmat]];
check["positive control: the Galois-conjugate dictionary (-M, conjugate roots) also passes",
  passesQ[jkTest[J0gal, dInv[gco]]]];

Print[""];
Print[StringRepeat["=", 70]];
If[$nFail == 0, Print["ALL CHECKS PASSED"], Print[ToString[$nFail], " CHECK(S) FAILED"]];
Print[StringRepeat["=", 70]];
Exit[If[$nFail == 0, 0, 1]];
