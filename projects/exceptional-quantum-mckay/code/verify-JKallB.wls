#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   verify-JKallB.wls       STEP 2 OF THE ALL-DEGREE ARGUMENT: THE EXPONENTIAL
                           SOLUTIONS, AND THE REDUCTION TO THE 1-JET IDENTITY

   SETTING.  Y = the minimal resolution of [C^2/2D_4]; x = its flat coordinates in
   the node basis alpha_1..alpha_4 (central node first), tau = M x the orbifold flat
   coordinates (eq:Mdict), y the mirror coordinates (eq:ycoords), lambda = nu = 1,
   h = 2/z.  eq:QDEtw is the scalar QDE

        z d_g d_h f = c^0_gh f/z + sum_k c^k_gh d_k f                         (QDE)

   with the structure constants of eq:cres.  J^OP (def:JOP, Formula A = prop:isum,
   isum-formula.wl) solves it, hence so does every idempotent component
   phi_alpha = sum_i (|gamma_i| chi_alpha(gamma_i)/d_alpha) Delta_i(z)^{-1} J^i.

   WHAT THIS SCRIPT ESTABLISHES.
   (1) THE EIKONAL IDENTITY FOR ALL y -- PROVED (Sec. 1).  With W(xi) = prod_i(xi-K_i)/(xi^2-4),
       K_i = kappa_i + 1/kappa_i, kappa_i = zeta_i e^{<e_i,x>}, L_beta = 2 log(W(xi_beta)/W_beta(0))
       at a root xi_beta of the quintic Q = (xi^2-4)^2 W'(xi), the residual
          R_ab := d_aL d_bL - c^0_ab - sum_c c^c_ab d_cL
       has the exact closed form  R_ab = 4 (Q/N) sum_i <e_i,alpha_a><e_i,alpha_b>/(xi - K_i),
       N = prod_i(xi-K_i); in the e-basis R_ij = 4 delta_ij Q/((xi-K_i) N).  So numerator(R_ab)
       = 0 mod Q in Q(kappa)[xi] and R_ab vanishes at EVERY root of Q -- all five critical
       points at once.  Proved by elementary identities (Secs. 1.3-1.4), by polynomial
       remainder with symbolic kappa (Sec. 1.5), and checked numerically near the orbifold
       point.  Sec. 2 re-verifies it as an exact Taylor identity in x to degree N2B.
   (2) THE EXPONENTIAL SOLUTIONS (Secs. 3-6).  In tau the structure constants are rational
       (Sec. 3, with the cross-check that the QDE solution with J(0) = z 1_0, dJ/dtau_g(0) = 1_g
       reproduces Formula A composed with the mirror map).  Substituting Phi = e^{L/z}A into
       (QDE) gives the eikonal at z^{-1} and, at every z-order m, the TRANSPORT equation
          sum_k C^k_gh d_kA^(m) - u_g d_hA^(m) - u_h d_gA^(m) - (d_gd_hL) A^(m) = d_gd_hA^(m-1),
       u_k = d_kL.  The degree-0 eikonal has exactly five solutions u(0) = w(alpha), the
       character vectors |gamma_c| chi_alpha(gamma_c)/d_alpha (Sec. 4) -- this is where the
       bijection sigma comes from; the constant matrix N_{(gh)k} = C^k_gh(0) - u_g(0) delta_kh
       - u_h(0) delta_kg has rank 4, which makes the transport recursion UNIQUELY solvable at
       every degree and z-order (a PROOF, not a check), the other six equations being
       compatibility conditions, verified at every step (Sec. 5).  Phi = e^{L/z}A is then
       verified to solve (QDE) in the weight-graded ring (Sec. 6).
   (3) A_sigma(alpha) = h_alpha (Sec. 7): the A_beta produced by the QDE alone agree, in the
       mirror coordinates y, with h_alpha = Delta_0(z) e^{-L_sigma(alpha)/z} phi_alpha/z
       recomputed from Formula A, at every z-order 0..MZ through y-degree NL.
   (4) THE 1-JET IDENTITY (Sec. 8), verified at every z-order 0..WT-1:
          grad A_sigma(alpha)(0; z) = (1/z) sum_c (|gamma_c| chi_alpha(gamma_c)/d_alpha)
                                          (Delta_0(z)/Delta_c(z) - 1) e_c,
       and (5) the SPANNING statement (Sec. 9): the five Phi_beta have independent 1-jets
       (det = 256 z^-4 + O(z^-3), forced by character orthogonality), so they span the
       5-dimensional solution space.  Given (4) at ALL z-orders, Theorem A follows in all
       degrees; (4) at all orders is what remains (STEP 3).

   INPUT.   isum-formula.wl only (Igen, aMirror, aJpoly).  Nothing else is read.
   OUTPUT.  PASS/FAIL per check; exit code 0 iff every check passes.  No file is written.
   USAGE.   wolframscript -file verify-JKallB.wls [N2B] [DC] [WT] [DG] [NL] [MZ]
            defaults N2B = 6 (degree of the x-series eikonal check), DC = 16 (degree of the
            tau-jets), WT = 16 (max weight of the transport, so the 1-jet reaches z^(WT-1)),
            DG = 6 (graded QDE check), NL = 8, MZ = 8 (y-degree and z-orders of Sec. 7).
            Default run: 135 checks in 895 s, ALL CHECKS PASSED (of which the chain that produces the
            1-jet identity -- Secs. 3, 4, 5, 8 -- takes 528 s and reaches z^15).

   PROVENANCE (scratchpad scripts packaged here, periods/alldeg/):
     s2b-eikonal-proof.wls  -> Sec. 1        s2b-eikonal-series.wls -> Sec. 2
     s2c-setup.wls          -> Sec. 3        s2c-eikonal.wls        -> Sec. 4
     s2c-transport.wls      -> Secs. 5, 6, 8 s2c-hcheck.wls         -> Sec. 7
     s2c-span.wls           -> Sec. 9
   Sec. 3 is verify-ISum.wls Secs. 4.1-4.2 restricted to the entries the QDE needs; Sec. 1
   transcribes eq:cres as in verify-JKpullback.wls l. 115-121; the branch equations are those
   of verify-JKmirror.wls l. 402-441.  The cross-checks against the saved Jarvis-Kimura data
   (verify-JKmirror-out.m) present in the scratchpad versions are replaced here by internal
   recomputations, so that this script reads isum-formula.wl and nothing else.
   ========================================================================== *)

$HistoryLength = 0;
fmt[t_] := ToString[NumberForm[N[t], {10, 1}]];
T0 = AbsoluteTime[]; tm[] := fmt[AbsoluteTime[] - T0];
$nFail = 0; $nPass = 0; failed = {};
check[label_, cond_] := Module[{ok = TrueQ[cond]},
  If[ok, $nPass++, $nFail++; AppendTo[failed, label]]; Print[If[ok, "PASS  ", "FAIL  "], label]; ok];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 70 - StringLength[s]]], "  [", tm[], " s]"]);
timings = {};
SetAttributes[timed, HoldRest];
timed[label_, expr_] := Module[{t, r}, {t, r} = AbsoluteTiming[expr];
   AppendTo[timings, label -> t]; Print["    [", label, ": ", fmt[t], " s]"]; r];
istr[e_] := ToString[e, InputForm];
arg[i_, def_] := If[Length[$ScriptCommandLine] > i, ToExpression[$ScriptCommandLine[[i + 1]]], def];
finish[] := (Print[""]; Print["  timings: ", istr[{#[[1]], fmt[#[[2]]]} & /@ timings]];
   Print["  checks: ", $nPass, " passed, ", $nFail, " failed   [", tm[], " s]"];
   If[$nFail > 0, Print["  failed checks:"]; Do[Print["    ", ff], {ff, failed}]];
   Print[StringRepeat["=", 70]];
   If[$nFail == 0, Print["ALL CHECKS PASSED"], Print[$nFail, " CHECK(S) FAILED"]];
   Print[StringRepeat["=", 70]]; Exit[If[$nFail == 0, 0, 1]]);

N2B = arg[1, 6]; DC = arg[2, 16]; WT = arg[3, DC]; DG = arg[4, 6]; NL = arg[5, 8]; MZ = arg[6, 8];
If[! (IntegerQ[N2B] && N2B >= 2 && IntegerQ[DC] && 4 <= DC <= 20 && IntegerQ[WT] && 4 <= WT <= DC &&
      IntegerQ[DG] && 4 <= DG <= WT && IntegerQ[NL] && NL >= 2 && IntegerQ[MZ] && MZ >= 1 && NL + MZ <= WT),
   Print["usage: verify-JKallB.wls [N2B>=2] [4<=DC<=20] [4<=WT<=DC] [4<=DG<=WT] [NL>=2] [MZ>=1], NL+MZ <= WT"];
   Exit[2]];
HERE = If[StringQ[$InputFileName] && $InputFileName =!= "", DirectoryName[$InputFileName], Directory[]];
ISUM = FileNameJoin[{HERE, "isum-formula.wl"}];
Print["verify-JKallB.wls: the eikonal identity for all y, the exponential solutions, the 1-jet identity"];
Print["  N2B = ", N2B, " (x-degree), DC = ", DC, " (tau-jets), WT = ", WT, " (weight; 1-jet to z^", WT - 1,
  "), DG = ", DG, ", NL = ", NL, ", MZ = ", MZ];
Print["  ", $Version, "   ", DateString[]];
If[! check["isum-formula.wl present in the project directory", FileExistsQ[ISUM]], Exit[1]];
Print["  SHA256 isum-formula.wl ", FileHash[ISUM, "SHA256", All, "HexString"]];

(* ---- shared root/group data (verify-JKpullback.wls l. 44-53; notation/k-kappa.wls) ---- *)
Cart = {{2, -1, -1, -1}, {-1, 2, 0, 0}, {-1, 0, 2, 0}, {-1, 0, 0, 2}};      (* D4, central node first *)
posRoots = {{1, 0, 0, 0}, {0, 1, 0, 0}, {0, 0, 1, 0}, {0, 0, 0, 1},
            {1, 1, 0, 0}, {1, 0, 1, 0}, {1, 0, 0, 1},
            {1, 1, 1, 0}, {1, 1, 0, 1}, {1, 0, 1, 1},
            {1, 1, 1, 1}, {2, 1, 1, 1}};
marks = {2, 1, 1, 1}; nG = 8;
mbeta[b_] := Sum[b[[k]] marks[[k]], {k, 4}];
pairCB[b_, l_] := Sum[b[[k]] Cart[[k, l]], {k, 4}];                         (* <beta, alpha_l> *)
Amat = {{0, 1, -1, 0}, {1, -1, 0, 0}, {0, 0, 1, -1}, {0, 0, 1, 1}};         (* Amat[[a,i]] = <e_i, alpha_a> *)
betaE[b_] := b . Amat;
pairs = Flatten[Table[{a, b}, {a, 4}, {b, a, 4}], 1];                        (* the 10 pairs a <= b *)
labels = {"0", "+2,+", "+2,-", "-2,+", "-2,-"};                              (* the five critical branches *)
chi = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1},
       {1, 1, -1, -1, 1}, {2, -2, 0, 0, 0}};      (* chi_1..chi_5; gamma_0..gamma_4 = 1, -1, +-a, +-b, +-ab *)
dims = chi[[All, 1]]; clSize = {1, 1, 2, 2, 2};
secIdx = {3, 4, 5, 2};             (* the components (a, b, ab, -1) as classes gamma_2, gamma_3, gamma_4, gamma_1 *)
termsOf[e_] := With[{ex = Expand[e]}, Which[ex === 0, {}, Head[ex] === Plus, List @@ ex, True, {ex}]];
nT[e_] := Length[termsOf[e]];
getD[s_List, d_] := If[0 <= d <= Length[s] - 1, s[[d + 1]], 0];
zeroQ[e_] := Module[{t = Together[e]}, TrueQ[t === 0] || TrueQ[Expand[Numerator[t]] === 0]];

(* ==========================================================================
   1. THE EIKONAL IDENTITY FOR ALL y                       (s2b-eikonal-proof.wls)
   ========================================================================== *)
section["1. THE EIKONAL IDENTITY FOR ALL y (exact, symbolic in xi and kappa_1..kappa_4)"];

logZeta = {-I Pi, -3 I Pi/4, -I Pi/4, 0};
zetaV = {-1, Exp[-3 I Pi/4], Exp[-I Pi/4], 1};
check["alpha_1 = e2-e3, alpha_2 = e1-e2, alpha_3 = e3-e4, alpha_4 = e3+e4 has Gram matrix = C " <>
   "(D4, central node first), and <beta,alpha_l> = sum_i beta_i <e_i,alpha_l> for all 12 roots (48 identities)",
  Amat . Transpose[Amat] === Cart &&
   And @@ Flatten[Table[pairCB[b, l] === betaE[b] . Amat[[l]], {b, posRoots}, {l, 4}]]];
check["the 12 positive roots in the e-basis are exactly {e_p - e_q, e_p + e_q : p < q}",
  Sort[betaE /@ posRoots] === Sort[Join[
     Flatten[Table[UnitVector[4, p] - UnitVector[4, q], {p, 3}, {q, p + 1, 4}], 1],
     Flatten[Table[UnitVector[4, p] + UnitVector[4, q], {p, 3}, {q, p + 1, 4}], 1]]]];
check["DICTIONARY: prod_i kappa_i^{-beta_i} = q^beta e^{-sum_l <alpha_l,beta> x_l} with " <>
   "q^beta = e^{2 pi i m_beta/8}, exactly (no 2 pi i shift), all 12 positive roots: constants and all " <>
   "four linear coefficients",
  Exp[logZeta] === zetaV && And @@ Table[Module[{bE = betaE[b]},
     Simplify[-bE . logZeta - 2 Pi I mbeta[b]/nG] === 0 &&
     Table[-bE . Amat[[a]], {a, 4}] === Table[-pairCB[b, a], {a, 4}]], {b, posRoots}]];
Print["    m_beta over the 12 positive roots: ", istr[mbeta /@ posRoots],
  " (none = 0 mod 8, so 1 - Q^res_beta is invertible at x = 0: the orbifold point is a regular point)"];
check["non-vacuity: no m_beta is divisible by |G| = 8", And @@ (Mod[mbeta[#], nG] != 0 & /@ posRoots)];

kv = {k1, k2, k3, k4};
KK = kv + 1/kv; ggv = kv - 1/kv;
Nxi = Product[xi - KK[[i]], {i, 4}];
Wxi = Nxi/(xi^2 - 4);
eeS = Table[SymmetricPolynomial[m, KK], {m, 4}];
Qpol = Expand[D[Nxi, xi] (xi^2 - 4) - 2 xi Nxi];
check["Q := (xi^2-4)^2 W'(xi) = N'(xi)(xi^2-4) - 2 xi N(xi) = 2 xi^5 - e1 xi^4 - 16 xi^3 + " <>
   "(12 e1 + e3) xi^2 - (8 e2 + 2 e4) xi + 4 e3",
  zeroQ[Together[(xi^2 - 4)^2 D[Wxi, xi]] - Qpol] &&
   zeroQ[Qpol - (2 xi^5 - eeS[[1]] xi^4 - 16 xi^3 + (12 eeS[[1]] + eeS[[3]]) xi^2 -
      (8 eeS[[2]] + 2 eeS[[4]]) xi + 4 eeS[[3]])]];
check["Q(2) = -16 omega_+ = -4 prod_i(2-K_i) and Q(-2) = 4 prod_i(-2-K_i), so for GENERIC kappa no root " <>
   "of Q is +-2 (at the orbifold point itself omega_+- = 0 and xi = +-2 ARE roots: see Sec. 2)",
  zeroQ[(Qpol /. xi -> 2) + 4 Product[2 - KK[[i]], {i, 4}]] &&
   zeroQ[(Qpol /. xi -> -2) - 4 Product[-2 - KK[[i]], {i, 4}]] &&
   Expand[Product[(2 - KK[[i]]) (2 + KK[[i]]), {i, 4}] /. Thread[kv -> {2, 3, 5, 7}]] =!= 0];
discQ = timed["discriminant of Q at a random rational kappa", Discriminant[Qpol /. Thread[kv -> {2, 3, 5, 7}], xi]];
check["Q is squarefree for generic kappa (discriminant =!= 0 at kappa = (2,3,5,7)), so the five critical " <>
   "points are distinct branches xi_beta(x)", discQ =!= 0];
Qres[b_] := Product[kv[[i]]^(-betaE[b][[i]]), {i, 4}];
Fbeta[b_] := (1 + Qres[b])/(1 - Qres[b]);
cZk[a_, b_] := -nG Cart[[a, b]];
cUpk[a_, b_, c_] := Sum[pairCB[bb, a] pairCB[bb, b] Fbeta[bb] bb[[c]], {bb, posRoots}];
check["c^0_ab = -8 C_ab and c^c_ab = sum_beta <alpha_a,beta><alpha_b,beta>(1+Q^res)/(1-Q^res) b_c: the " <>
   "transcription of eq:cres as in verify-JKpullback.wls l. 119-120 at lambda = 1 (16 + 64 entries, " <>
   "all rational in kappa)",
  And @@ Flatten[Table[cZk[a, b] === -nG Cart[[a, b]], {a, 4}, {b, 4}]] &&
   And @@ Flatten[Table[Head[Together[cUpk[a, b, c]]] =!= Indeterminate, {a, 4}, {b, 4}, {c, 4}]]];

Tv = Table[1/(xi - KK[[i]]), {i, 4}];
Pv = Table[ggv[[i]] Tv[[i]], {i, 4}];
Da[f_, a_] := Sum[Amat[[a, i]] kv[[i]] D[f, kv[[i]]], {i, 4}];
check["ENVELOPE: (xi^2-4)^2 dW/dxi = Q (so dW/dxi = 0 at every root of Q with xi =/= +-2) and " <>
   "partial_a W = -W sum_i <e_i,alpha_a> g_i T_i; hence d_a L_beta = 2 (partial_a W)/W = " <>
   "-2 sum_i <e_i,alpha_a> P_i, the total derivative of the critical value being the partial derivative",
  zeroQ[(xi^2 - 4)^2 D[Wxi, xi] - Qpol] &&
   And @@ Table[zeroQ[Da[Wxi, a] + Wxi Sum[Amat[[a, i]] Pv[[i]], {i, 4}]], {a, 4}]];
dL = Table[-2 Sum[Amat[[a, i]] Pv[[i]], {i, 4}], {a, 4}];
dLe = Table[-2 Pv[[i]], {i, 4}];
check["d/du_i L = -2 P_i and d_a L = sum_i <e_i,alpha_a> d/du_i L (u_i = <e_i,x>)",
  And @@ Table[zeroQ[dL[[a]] - Sum[Amat[[a, i]] dLe[[i]], {i, 4}]], {a, 4}]];

Fd[i_, j_] := (kv[[i]] + kv[[j]])/(kv[[i]] - kv[[j]]);
Fs[i_, j_] := (kv[[i]] kv[[j]] + 1)/(kv[[i]] kv[[j]] - 1);
check["(L1) F_{e_i-e_j} = (k_i+k_j)/(k_i-k_j) and F_{e_i+e_j} = (k_i k_j+1)/(k_i k_j-1), all 12 roots",
  And @@ Table[Module[{bE = betaE[b], p, q},
     p = First[Flatten[Position[bE, 1 | -1]]]; q = Last[Flatten[Position[bE, 1 | -1]]];
     If[bE[[p]] bE[[q]] == -1, zeroQ[Fbeta[b] - Fd[p, q]], zeroQ[Fbeta[b] - Fs[p, q]]]], {b, posRoots}]];
check["(L2)-(L5): (k_i-k_j)(k_i k_j-1) = k_i k_j (K_i-K_j); F_s + F_d = 2 g_i/(K_i-K_j) and " <>
   "F_s - F_d = -2 g_j/(K_i-K_j); g_i^2 = K_i^2-4; T_i - T_j = (K_i-K_j) T_i T_j",
  And @@ Flatten[Table[{zeroQ[(kv[[i]] - kv[[j]]) (kv[[i]] kv[[j]] - 1) - kv[[i]] kv[[j]] (KK[[i]] - KK[[j]])],
      zeroQ[Fs[i, j] + Fd[i, j] - 2 ggv[[i]]/(KK[[i]] - KK[[j]])],
      zeroQ[Fs[i, j] - Fd[i, j] + 2 ggv[[j]]/(KK[[i]] - KK[[j]])],
      zeroQ[Tv[[i]] - Tv[[j]] - (KK[[i]] - KK[[j]]) Tv[[i]] Tv[[j]]]}, {i, 3}, {j, i + 1, 4}]] &&
   And @@ Table[zeroQ[ggv[[i]]^2 - (KK[[i]]^2 - 4)], {i, 4}]];
check["(L6) divided difference: [(K_i^2-4)T_i - (K_j^2-4)T_j]/(K_i-K_j) = -1 + (xi^2-4) T_i T_j (12 pairs)",
  And @@ Flatten[Table[If[i === j, True,
      zeroQ[((KK[[i]]^2 - 4) Tv[[i]] - (KK[[j]]^2 - 4) Tv[[j]])/(KK[[i]] - KK[[j]]) + 1 -
        (xi^2 - 4) Tv[[i]] Tv[[j]]]], {i, 4}, {j, 4}]]];
check["(L7) sum_i T_i - 2 xi/(xi^2-4) = W'(xi)/W(xi) = Q/((xi^2-4) N) -- the ONLY place where criticality " <>
   "enters: W'(xi_beta) = 0 is exactly sum_i 1/(xi-K_i) = 2 xi/(xi^2-4)",
  zeroQ[Total[Tv] - 2 xi/(xi^2 - 4) - Qpol/((xi^2 - 4) Nxi)]];
Rer[i_, j_] := dLe[[i]] dLe[[j]] + nG KroneckerDelta[i, j] -
   Sum[Module[{bE = betaE[b]}, bE[[i]] bE[[j]] Fbeta[b] Sum[bE[[k]] dLe[[k]], {k, 4}]], {b, posRoots}];
RerCF[i_, j_] := 4 KroneckerDelta[i, j] Qpol/((xi - KK[[i]]) Nxi);
check["OFF-DIAGONAL (i =/= j): R_ij = 4 g_i g_j [T_i T_j + (T_j-T_i)/(K_i-K_j)] = 0 identically, by (L3) " <>
   "and (L5) -- NO critical-point condition is used (12 ordered pairs)",
  And @@ Flatten[Table[If[i === j, True, zeroQ[Rer[i, j]]], {i, 4}, {j, 4}]]];
diagStep = timed["diagonal reduction (three steps, four i)", Table[
   {zeroQ[Rer[i, i] - 4 ((KK[[i]]^2 - 4) Tv[[i]]^2 + 2 +
        Sum[If[j === i, 0, ((KK[[i]]^2 - 4) Tv[[i]] - (KK[[j]]^2 - 4) Tv[[j]])/(KK[[i]] - KK[[j]])], {j, 4}])],
    zeroQ[Rer[i, i] - 4 (-(xi + KK[[i]]) Tv[[i]] - 1 + (xi^2 - 4) Tv[[i]] Total[Tv])],
    zeroQ[Rer[i, i] - 4 Tv[[i]] (xi^2 - 4) Qpol/((xi^2 - 4) Nxi)],
    zeroQ[Rer[i, i] - RerCF[i, i]]}, {i, 4}]];
check["DIAGONAL step 1: R_ii = 4{(K_i^2-4)T_i^2 + 2 + sum_{j=/=i}[(K_i^2-4)T_i-(K_j^2-4)T_j]/(K_i-K_j)}",
  And @@ diagStep[[All, 1]]];
check["DIAGONAL step 2 (telescoping by L6): R_ii = 4{-(xi+K_i)T_i - 1 + (xi^2-4) T_i sum_j T_j}",
  And @@ diagStep[[All, 2]]];
check["DIAGONAL step 3 (T_i(xi-K_i) = 1 and L7): R_ii = 4 T_i (xi^2-4) W'/W = 4 T_i Q/N",
  And @@ diagStep[[All, 3]]];
check["CLOSED FORM (e-basis): R_ij = 4 delta_ij Q(xi)/((xi-K_i) N(xi)) -- 16 identities",
  And @@ Flatten[Table[zeroQ[Rer[i, j] - RerCF[i, j]], {i, 4}, {j, 4}]]];
Rx[a_, b_] := dL[[a]] dL[[b]] - cZk[a, b] - Sum[cUpk[a, b, c] dL[[c]], {c, 4}];
RxCF[a_, b_] := 4 (Qpol/Nxi) Sum[Amat[[a, i]] Amat[[b, i]]/(xi - KK[[i]]), {i, 4}];
resXp = timed["the 10 identities R_ab = 4 (Q/N) sum_i <e_i,alpha_a><e_i,alpha_b>/(xi-K_i)",
   Table[zeroQ[Rx[a, b] - RxCF[a, b]], {a, 4}, {b, a, 4}]];
check["CLOSED FORM (x, the flat coordinates of Y, from eq:cres verbatim): R_ab = 4 (Q/N) sum_i " <>
   "<e_i,alpha_a><e_i,alpha_b>/(xi-K_i), all 10 pairs a <= b", And @@ Flatten[resXp]];
check["consistency: R_ab = sum_{i,j} <e_i,alpha_a><e_j,alpha_b> R_ij (bilinearity: {alpha_a} and {e_i} " <>
   "are two bases, so the 10 x-identities and the 16 e-identities are equivalent)",
  And @@ Flatten[Table[zeroQ[Rx[a, b] - Sum[Amat[[a, i]] Amat[[b, j]] Rer[i, j], {i, 4}, {j, 4}]],
     {a, 4}, {b, a, 4}]]];
idZero = Select[pairs, zeroQ[RxCF[#[[1]], #[[2]]]] &];
disj = Select[pairs, (Amat[[#[[1]]]] Amat[[#[[2]]]]) === {0, 0, 0, 0} &];
Print["    pairs with R_ab = 0 identically in xi: ", istr[idZero], "  (alpha_a, alpha_b with disjoint " <>
  "e-support: ", istr[disj], ")"];
check["non-vacuity: R_ab is a nonzero function of xi -- it vanishes ONLY on the critical locus -- for 8 of " <>
   "the 10 pairs; the two exceptions are exactly (a,b) = (2,3), (2,4), for which " <>
   "<e_i,alpha_a><e_i,alpha_b> = 0 for every i, so those two identities hold at every xi",
  idZero === {{2, 3}, {2, 4}} && idZero === disj];

prk = Times @@ kv;
Nbig = Expand[Product[kv[[i]] xi - kv[[i]]^2 - 1, {i, 4}]];
Qbig = Expand[D[Nbig, xi] (xi^2 - 4) - 2 xi Nbig];
check["Nbig = prod_i (k_i xi - k_i^2 - 1) = (prod k_i) N and Qbig = (prod k_i) Q are polynomials in " <>
   "Z[xi,kappa]; Qbig has degree 5 in xi with leading coefficient 2 prod k_i (a unit of Q(kappa), so the " <>
   "division below is well posed)",
  PolynomialQ[Nbig, Join[{xi}, kv]] && PolynomialQ[Qbig, Join[{xi}, kv]] &&
   zeroQ[Nbig - prk Nxi] && zeroQ[Qbig - prk Qpol] && Exponent[Qbig, xi] === 5 &&
   Expand[Coefficient[Qbig, xi, 5] - 2 prk] === 0];
modQ = timed["Together + PolynomialRemainder mod Q, symbolic kappa, 10 pairs", Table[
   Module[{tg, num, den, rem},
    tg = Together[Rx[a, b]]; num = Numerator[tg]; den = Denominator[tg];
    rem = Expand[Together[PolynomialRemainder[num, Qbig, xi]]];
    {Expand[rem] === 0, Exponent[num, xi], Length[MonomialList[Expand[num]]],
     Resultant[den, Qbig, xi] =!= 0, Expand[num] =!= 0}], {a, 4}, {b, a, 4}]];
modQf = Flatten[modQ, 1];
check["POLYNOMIAL REMAINDER: numerator(R_ab) = 0 mod Q in Q(kappa)[xi], all 10 pairs a <= b (degrees in " <>
   "xi " <> istr[modQf[[All, 2]]] <> ", numerator term counts " <> istr[modQf[[All, 3]]] <> ") -- hence " <>
   "R_ab VANISHES AT EVERY ROOT OF Q, i.e. at all five critical points simultaneously",
  And @@ modQf[[All, 1]]];
check["the reduction is not vacuous: for the 8 pairs with R_ab =!= 0 the numerator is a nonzero " <>
   "polynomial of degree >= 5 in xi (so the quotient by the quintic is nonzero), and only (2,3), (2,4) " <>
   "have numerator 0",
  Module[{ix = Flatten[Position[pairs, #] & /@ idZero]},
   And @@ Table[If[MemberQ[ix, n], ! modQf[[n, 5]], modQf[[n, 5]] && modQf[[n, 2]] >= 5], {n, 10}]]];
check["denominators are coprime to Q: Resultant_xi(denominator(R_ab), Q) =!= 0 for all 10 pairs, so no " <>
   "root of Q is a pole; and Resultant_xi(N, Q) =!= 0, so no root of Q is a K_i (generic kappa)",
  And @@ modQf[[All, 4]] && Resultant[Nbig, Qbig, xi] =!= 0 &&
   (Resultant[Nbig, Qbig, xi] /. Thread[kv -> {2, 3, 5, 7}]) =!= 0];
SeedRandom[20260912];
rpts = Select[Table[RandomInteger[{2, 40}, 4], {12}], (Times @@ #) =!= 0 && DuplicateFreeQ[#] &];
rrun = timed["exact remainder mod Q at " <> ToString[Length[rpts]] <> " random rational kappa", Table[
   Module[{sub = Thread[kv -> pt], QN, tg, num, den, ok = True, nz = 0},
    QN = Expand[Qbig /. sub];
    Do[tg = Together[Rx[a, b] /. sub]; num = Numerator[tg]; den = Denominator[tg];
       If[Expand[PolynomialRemainder[num, QN, xi]] =!= 0, ok = False];
       If[Expand[num] =!= 0, nz++];
       If[Resultant[den, QN, xi] === 0, ok = False], {a, 4}, {b, a, 4}];
    {ok, nz, Exponent[QN, xi], Length[NSolve[QN == 0, xi]]}], {pt, rpts}]];
check["exact reduction mod Q at " <> ToString[Length[rpts]] <> " random rational kappa (" <>
   ToString[10 Length[rpts]] <> " remainders; every denominator coprime to Q; 8 nonzero numerators per " <>
   "point), and at each of them Q is a quintic with five distinct roots",
  And @@ rrun[[All, 1]] && And @@ (#[[2]] === 8 & /@ rrun) && And @@ (#[[3]] === 5 & /@ rrun) &&
   And @@ (#[[4]] === 5 & /@ rrun)];
WP = 80;
(* NSolve::precw is quieted only to keep the log readable: the check below is self-validating, since it
   demands |R_ab| < 10^-50 at the five roots AND |R_ab| > 1 at the non-critical xi = 1/3. *)
struct = timed["the five roots and R_ab near the orbifold point (80 digits)", Table[
   Module[{kn, sub, QN, rts, near, mx, ncr},
    kn = Table[N[zetaV[[i]] Exp[eps (i + 1)/3], WP], {i, 4}];
    sub = Thread[kv -> kn];
    QN = Expand[Qbig /. sub];
    rts = xi /. Quiet[NSolve[QN == 0, xi, WorkingPrecision -> WP], NSolve::precw];
    near = {Count[rts, r_ /; Abs[r - 2] < 1/2], Count[rts, r_ /; Abs[r + 2] < 1/2], Count[rts, r_ /; Abs[r] < 1/2]};
    mx = Max[Table[Abs[Rx[a, b] /. sub /. xi -> r], {a, 4}, {b, a, 4}, {r, rts}]];
    ncr = Max[Table[Abs[Rx[a, b] /. sub /. xi -> N[1/3, WP]], {a, 4}, {b, a, 4}]];
    {eps, near, mx, ncr}], {eps, {1/10, 1/20, 1/50}}]];
Do[Print["    eps = ", istr[s[[1]]], ":  roots near (+2, -2, 0) = ", istr[s[[2]]],
     ",  max |R_ab| over the 10 pairs and all 5 roots = 10^", istr[Round[Log10[s[[3]]], 0.1]],
     ",  at the non-critical xi = 1/3: 10^", istr[Round[Log10[s[[4]]], 0.1]]], {s, struct}];
check["VERIFIED numerically (80 digits) at kappa_i = zeta_i e^{eps(i+1)/3}, eps = 1/10, 1/20, 1/50 -- the " <>
   "near-degenerate regime that the closed form does not control at x = 0: Q has exactly two roots near " <>
   "+2, two near -2 and one near 0, all 10 R_ab vanish at ALL FIVE of them (|R| < 10^-50), and they do " <>
   "NOT vanish at xi = 1/3 (|R| > 1)",
  And @@ Table[s[[2]] === {2, 2, 1} && s[[3]] < 10^-50 && s[[4]] > 1, {s, struct}]];
detect[lab_, Rf_] := Module[{bad = {}, tg, num},
  Do[tg = Together[Rf[a, b]]; num = Numerator[tg];
     If[Expand[Together[PolynomialRemainder[num, Qbig, xi]]] =!= 0, AppendTo[bad, {a, b}]], {a, 4}, {b, a, 4}];
  check["CONTROL detected -- " <> lab <> ": " <> ToString[Length[bad]] <> " of the 10 pairs fail " <>
    istr[bad], Length[bad] > 0]; bad];
detect["the sign of c^0 flipped", Function[{a, b}, Rx[a, b] - 2 cZk[a, b]]];
detect["L/2 in place of L", Function[{a, b}, dL[[a]] dL[[b]]/4 - cZk[a, b] - Sum[cUpk[a, b, c] dL[[c]]/2, {c, 4}]]];
detect["2L in place of L", Function[{a, b}, 4 dL[[a]] dL[[b]] - cZk[a, b] - Sum[2 cUpk[a, b, c] dL[[c]], {c, 4}]]];
detect["(1-Q^res)/(1+Q^res) in place of (1+Q^res)/(1-Q^res)",
  Function[{a, b}, dL[[a]] dL[[b]] - cZk[a, b] -
    Sum[Sum[pairCB[bb, a] pairCB[bb, b] bb[[c]]/Fbeta[bb], {bb, posRoots}] dL[[c]], {c, 4}]]];
detect["the sign of d_aL flipped", Function[{a, b}, dL[[a]] dL[[b]] - cZk[a, b] + Sum[cUpk[a, b, c] dL[[c]], {c, 4}]]];
detect["|G| = 4 in place of |G| = 8 in c^0 (only the pairs with C_ab =/= 0 can see it)",
  Function[{a, b}, Rx[a, b] - 4 Cart[[a, b]]]];
ncp = Table[Module[{sub = Thread[kv -> {2, 3, 5, 7}], v},
    v = Table[N[Rx[a, b] /. sub /. xi -> g, 40], {a, 4}, {b, a, 4}];
    {g, Count[Flatten[v], x_ /; Abs[x] > 10^-30]}], {g, {17/5, 7/2, 11/3, -9/2, 1/7}}];
check["CONTROL detected -- W at a NON-critical xi: at each of five generic rational xi (kappa = (2,3,5,7)) " <>
   "exactly 8 of the 10 residuals are nonzero, the two vanishing ones being the structurally exempt " <>
   "(2,3), (2,4) " <> istr[ncp], And @@ (#[[2]] === 8 & /@ ncp)];
check["CONTROL: the poles xi = K_i are NOT roots of Q (at kappa = (2,3,5,7)), so the poles of R_ab avoid " <>
   "the critical locus",
  Module[{sub = Thread[kv -> {2, 3, 5, 7}]},
   And @@ Table[Expand[Qbig /. sub /. xi -> (KK[[i]] /. sub)] =!= 0, {i, 4}]]];
Print["    CONCLUSION (Sec. 1): the eikonal identity holds at every root of Q, for all kappa, hence (the " <>
  "branches being analytic at x = 0, Sec. 2) as a formal power series in x, tau or y."];

(* ==========================================================================
   2. THE EIKONAL IDENTITY AS AN EXACT TAYLOR IDENTITY IN x   (s2b-eikonal-series.wls)
   ========================================================================== *)
section["2. The eikonal identity as an exact Taylor identity in x, degree " <> ToString[N2B]];

uv = {u1, u2, u3, u4};
DW = N2B + 1; L1 = N2B + 1;
redW[e_] := Expand[Expand[e] /. w8^n_Integer :> (-1)^Quotient[n, 4] w8^Mod[n, 4]];
invW[p_] := Module[{g = PolynomialExtendedGCD[redW[p], w8^4 + 1, w8]}, redW[g[[2, 1]]/g[[1]]]];
invEl[c_] := If[FreeQ[c, w8], 1/c, invW[c]];
toCw[e_] := e /. w8 -> Exp[I Pi/4];
uS[d_] := Join[{1}, ConstantArray[0, d]];
cS[c_, d_] := Join[{c}, ConstantArray[0, d]];
grMul[a_, b_] := Table[redW[Sum[a[[i + 1]] b[[k - i + 1]], {i, 0, k}]], {k, 0, Min[Length[a], Length[b]] - 1}];
grInv[a_] := Module[{d = Length[a] - 1, c0 = invEl[a[[1]]], r},
   r = ConstantArray[0, d + 1]; r[[1]] = c0;
   Do[r[[k + 1]] = redW[-c0 Sum[a[[j + 1]] r[[k - j + 1]], {j, 1, k}]], {k, 1, d}]; r];
grDiv[a_, b_] := grMul[a, grInv[b]];
expLin[c_, d_] := Table[redW[(c . uv)^k/k!], {k, 0, d}];
grDer[a_, i_] := Append[Table[redW[D[a[[k + 2]], uv[[i]]]], {k, 0, Length[a] - 2}], 0];
grHorner[co_, x_] := Module[{acc = Last[co]}, Do[acc = grMul[acc, x] + co[[j]], {j, Length[co] - 1, 1, -1}]; acc];
grLog1p[v_] := Module[{d = Length[v] - 1, res, pw},
   res = ConstantArray[0, d + 1]; pw = uS[d];
   Do[pw = grMul[pw, v]; res = res + (-1)^(k + 1) pw/k, {k, 1, d}]; redW[res]];
grExpS[v_] := Module[{d = Length[v] - 1, res, pw},
   res = uS[d]; pw = uS[d];
   Do[pw = grMul[pw, v]/k; res = res + pw, {k, 1, d}]; redW[res]];
nzC[a_] := Total[nT /@ Flatten[{a}]];
isZero[a_] := Union[Flatten[{Expand[a]}]] === {0};
tk[a_, len_] := Take[a, len];
zetaW = {-1, -w8, -w8^3, 1}; zetaWI = {-1, w8^3, w8, 1};
iQw = w8^2; sq2W = w8 - w8^3; sQw = {0, 2, sq2W, sq2W, sq2W};
nodeChar = {5, 2, 3, 4};
Mmat = Table[redW[iQw sQw[[j + 1]] chi[[nodeChar[[k]], j + 1]]], {j, 4}, {k, 4}];
check["Q(zeta_8): w8^4 = -1, i = w8^2, sqrt2 = w8 - w8^3 > 0; zeta = (-1, e^{-3 pi i/4}, e^{-pi i/4}, 1) " <>
   "and prod_i zeta_i = 1 (so prod_i kappa_i = e^{u_1+u_2+u_3+u_4})",
  redW[w8^4] === -1 && redW[sq2W^2] === 2 && redW[iQw^2] === -1 && FullSimplify[toCw[sq2W] - Sqrt[2]] === 0 &&
   FullSimplify[toCw[zetaW] - zetaV] === {0, 0, 0, 0} && redW[Times @@ zetaW] === 1 &&
   redW[zetaW zetaWI] === {1, 1, 1, 1}];
tauMat = redW[Mmat . Inverse[Transpose[Amat]]];
tauU = redW[tauMat . uv];
check["tau = M x = (M (A^T)^{-1}) u with tau_1..tau_4 = tau_[-1], tau_[a], tau_[b], tau_[ab] " <>
   "(eq:Mdict; verify-JKpullback.wls l. 130-131), and M^T eta M = -C; A is invertible over Q, so " <>
   "truncation by total u-degree = truncation by total x-degree",
  Length[tauU] === 4 && Det[Amat] =!= 0 &&
   (redW /@ Flatten[Transpose[Mmat] . DiagonalMatrix[{1/8, 1/4, 1/4, 1/4}] . Mmat + Cart]) === ConstantArray[0, 16]];
kap = Table[zetaW[[i]] expLin[UnitVector[4, i], DW], {i, 4}];
kapI = Table[zetaWI[[i]] expLin[-UnitVector[4, i], DW], {i, 4}];
KKs = Table[redW[kap[[i]] + kapI[[i]]], {i, 4}];
ggs = Table[redW[kap[[i]] - kapI[[i]]], {i, 4}];
check["kappa_i (1/kappa_i) = 1 as series, all i, and K_i(0) = (-2, -sqrt2, sqrt2, 2)",
  And @@ Table[grMul[kap[[i]], kapI[[i]]] === uS[DW], {i, 4}] &&
   redW[Table[KKs[[i, 1]], {i, 4}] - {-2, -sq2W, sq2W, 2}] === {0, 0, 0, 0}];
es = Table[Module[{acc = ConstantArray[0, DW + 1]},
    Do[acc = acc + Fold[grMul, uS[DW], KKs[[s]]], {s, Subsets[Range[4], {m}]}]; redW[acc]], {m, 4}];
check["e_1..e_4 (elementary symmetric in K) at the orbifold point = (0, -6, 0, 8)",
  Table[es[[m, 1]], {m, 4}] === {0, -6, 0, 8}];
expm = expLin[-{1, 1, 1, 1}/2, DW];
pser = redW[grMul[Fold[grMul, uS[DW], Table[kap[[i]] - uS[DW], {i, 4}]], expm]/2];
qser = redW[-grMul[Fold[grMul, uS[DW], Table[kap[[i]] + uS[DW], {i, 4}]], expm]/2];
omP = redW[Fold[grMul, uS[DW], Table[2 uS[DW] - KKs[[i]], {i, 4}]]/4];
omM = redW[-Fold[grMul, uS[DW], Table[2 uS[DW] + KKs[[i]], {i, 4}]]/4];
check["p^2 = omega_+ = prod_i(2-K_i)/4 and q^2 = -omega_- = prod_i(2+K_i)/4 through degree " <>
   ToString[DW] <> " (p, q are the square roots of eq:ycoords, computed from kappa as " <>
   "p = (1/2)prod(kappa_i-1)e^{-U/2}, q = -(1/2)prod(kappa_i+1)e^{-U/2}: series in x with no branch cut)",
  grMul[pser, pser] === omP && grMul[qser, qser] === redW[-omM] &&
   pser[[1]] === 0 && qser[[1]] === 0 && ! isZero[pser] && ! isZero[qser]];
yser = {es[[1]], redW[qser + pser], redW[qser - pser], redW[es[[2]] + 6 uS[DW]]};
check["SIGNS / eq:ycoords: the linear parts of (y_a, y_b, y_ab, y_{-1}) = (e_1, q+p, q-p, e_2+6) are " <>
   "(tau_[a], tau_[b], tau_[ab], tau_[-1]) -- this fixes the signs of p and q",
  redW[{yser[[1, 2]], yser[[2, 2]], yser[[3, 2]], yser[[4, 2]]} - tauU[[{2, 3, 4, 1}]]] === {0, 0, 0, 0}];
Ksym = {KA, KB, KC, KD};
eSym = Table[SymmetricPolynomial[m, Ksym], {m, 4}];
WsymN = Product[X - Ksym[[i]], {i, 4}];
omPsym = Product[2 - Ksym[[i]], {i, 4}]/4; omMsym = -Product[2 + Ksym[[i]], {i, 4}]/4;
check["Q = (2X-e1)(X^2-4)^2 - omega_+(X+2)^2 - omega_-(X-2)^2 (verify-JKmirror.wls l. 406), and " <>
   "Q(2+tt d) = tt^2 Fp(d), Q(-2+ss e) = ss^2 Fm(e) with Fp = 64d^2-16, Fm = 16-64e^2 and Q'(0) = 32 at " <>
   "the orbifold point: FIVE SIMPLE ROOTS there, so all five branches are ANALYTIC at x = 0",
  Expand[(D[WsymN, X] (X^2 - 4) - 2 X WsymN) -
     ((2 X - eSym[[1]]) (X^2 - 4)^2 - omPsym (X + 2)^2 - omMsym (X - 2)^2)] === 0 &&
   Expand[((2 X - yaS) (X^2 - 4)^2 - ttS^2 (X + 2)^2 + ssS^2 (X - 2)^2 /. X -> 2 + ttS dd) -
      ttS^2 ((4 + 2 ttS dd - yaS) dd^2 (4 + ttS dd)^2 - (4 + ttS dd)^2 + ssS^2 dd^2)] === 0 &&
   Expand[((2 X - yaS) (X^2 - 4)^2 - ttS^2 (X + 2)^2 + ssS^2 (X - 2)^2 /. X -> -2 + ssS ee) -
      ssS^2 ((-4 + 2 ssS ee - yaS) ee^2 (ssS ee - 4)^2 - ttS^2 ee^2 + (ssS ee - 4)^2)] === 0];
check["W = eq:Wy under eq:ycoords: prod_i(X-K_i) = (X^2-2-y_a X+y_{-1})(X^2-4) + y_b^2+y_ab^2-y_b y_ab X " <>
   "-- THE LINK between the kappa-form of Sec. 1 and the y-form used in Secs. 4 and 7",
  Expand[WsymN - ((X^2 - 2 - eSym[[1]] X + (eSym[[2]] + 6)) (X^2 - 4) +
      2 (omPsym - omMsym) + (omPsym + omMsym) X)] === 0];
Qco = {redW[4 es[[3]]], redW[-(8 es[[2]] + 2 es[[4]])], redW[12 es[[1]] + es[[3]]], -16 uS[DW],
       redW[-es[[1]]], 2 uS[DW]};
solveGr[Ffun_, v0_, dF0_, d_] := Module[{v = cS[v0, d], F},
   Do[F = Ffun[Take[v, k + 1]]; v[[k + 1]] = redW[-invEl[dF0] F[[k + 1]]], {k, 1, d}]; v];
FQg[vv_] := grHorner[Take[#, Length[vv]] & /@ Qco, vv];
FPg[vv_] := Module[{len = Length[vv], one, pp, qq, e1, v2, t2},
   one = uS[len - 1]; pp = tk[pser, len]; qq = tk[qser, len]; e1 = tk[es[[1]], len];
   v2 = grMul[vv, vv]; t2 = grMul[4 one + grMul[pp, vv], 4 one + grMul[pp, vv]];
   redW[grMul[grMul[4 one + 2 grMul[pp, vv] - e1, v2], t2] - t2 + grMul[grMul[qq, qq], v2]]];
FMg[ww_] := Module[{len = Length[ww], one, pp, qq, e1, w2, t2},
   one = uS[len - 1]; pp = tk[pser, len]; qq = tk[qser, len]; e1 = tk[es[[1]], len];
   w2 = grMul[ww, ww]; t2 = grMul[grMul[qq, ww] - 4 one, grMul[qq, ww] - 4 one];
   redW[grMul[grMul[-4 one + 2 grMul[qq, ww] - e1, w2], t2] - grMul[grMul[pp, pp], w2] + t2]];
br = timed["solving the five branches to degree " <> ToString[DW],
  Module[{xi0, dP, eM, XI = <||>, WW = <||>, lab, xx},
   xi0 = solveGr[FQg, 0, 32, DW];
   Do[dP[sgn] = solveGr[FPg, sgn/2, 64 sgn, DW]; eM[sgn] = solveGr[FMg, sgn/2, -64 sgn, DW], {sgn, {1, -1}}];
   XI["0"] = xi0;
   WW["0"] = redW[grMul[xi0, xi0] - 2 uS[DW] - grMul[es[[1]], xi0] + yser[[4]] +
      grDiv[omP, xi0 - 2 uS[DW]] - grDiv[grMul[qser, qser], xi0 + 2 uS[DW]]];
   Do[lab = {"+2,+", "+2,-"}[[(3 - sgn)/2]]; xx = redW[2 uS[DW] + grMul[pser, dP[sgn]]];
      XI[lab] = xx;
      WW[lab] = redW[grMul[xx, xx] - 2 uS[DW] - grMul[es[[1]], xx] + yser[[4]] +
         grDiv[pser, dP[sgn]] - grDiv[grMul[qser, qser], xx + 2 uS[DW]]];
      lab = {"-2,+", "-2,-"}[[(3 - sgn)/2]]; xx = redW[-2 uS[DW] + grMul[qser, eM[sgn]]];
      XI[lab] = xx;
      WW[lab] = redW[grMul[xx, xx] - 2 uS[DW] - grMul[es[[1]], xx] + yser[[4]] +
         grDiv[omP, xx - 2 uS[DW]] - grDiv[qser, eM[sgn]]], {sgn, {1, -1}}];
   <|"xi" -> XI, "W" -> WW|>]];
xiB = br["xi"]; WB = br["W"];
check["certificate: Q(xi_beta) = 0 through degree " <> ToString[DW] <> ", all five branches (" <>
   ToString[5 Binomial[DW + 4, 4]] <> " coefficients)",
  And @@ Table[isZero[grHorner[Qco, xiB[c]]], {c, labels}]];
vieta = timed["Vieta", Module[{acc = {uS[DW]}, nxt},
   Do[nxt = ConstantArray[ConstantArray[0, DW + 1], Length[acc] + 1];
      Do[nxt[[j + 1]] = nxt[[j + 1]] + acc[[j]]; nxt[[j]] = nxt[[j]] - grMul[acc[[j]], xiB[c]], {j, Length[acc]}];
      acc = redW[nxt], {c, labels}]; acc]];
check["VIETA: prod_beta (X - xi_beta) = Q(X)/2 through degree " <> ToString[DW] <> ", so the five series " <>
   "are ALL the roots of Q; xi_beta(0) = (0,2,2,-2,-2) and W_beta(0) = (-2,2,2,2,2); the five branches " <>
   "are pairwise distinct and no W_beta is constant",
  And @@ Table[isZero[redW[vieta[[j]] - Qco[[j]]/2]], {j, 6}] &&
   Table[xiB[c][[1]], {c, labels}] === {0, 2, 2, -2, -2} &&
   Table[WB[c][[1]], {c, labels}] === {-2, 2, 2, 2, 2} &&
   DuplicateFreeQ[Table[Expand[xiB[c]], {c, labels}]] && And @@ Table[! isZero[Rest[WB[c]]], {c, labels}]];
Winv = AssociationMap[grInv[WB[#]] &, labels];
dLu = AssociationMap[Function[c, Table[redW[2 grMul[grDer[WB[c], i], Winv[c]]], {i, 4}]], labels];
dLx = AssociationMap[Function[c, Table[redW[Sum[Amat[[a, i]] dLu[c][[i]], {i, 4}]], {a, 4}]], labels];
check["W_beta (1/W_beta) = 1; ENVELOPE as a series: (xi_beta - K_i) d_i W_beta + W_beta g_i = 0 through " <>
   "degree " <> ToString[N2B] <> ", all 20 (branch, i) pairs; and d_a L_beta =/= 0 for every a and branch",
  And @@ Table[grMul[WB[c], Winv[c]] === uS[DW], {c, labels}] &&
   And @@ Flatten[Table[isZero[Most[redW[grMul[xiB[c] - KKs[[i]], grDer[WB[c], i]] + grMul[WB[c], ggs[[i]]]]]],
      {c, labels}, {i, 4}]] &&
   And @@ Flatten[Table[! isZero[Most[dLx[c][[a]]]], {c, labels}, {a, 4}]]];
Qrs = AssociationMap[Function[b, Module[{bE = betaE[b]},
    Fold[grMul, uS[DW], Table[Which[bE[[i]] > 0, kapI[[i]], bE[[i]] < 0, kap[[i]], True, uS[DW]], {i, 4}]]]],
   posRoots];
Fser = AssociationMap[Function[b, redW[grMul[uS[DW] + Qrs[b], grInv[uS[DW] - Qrs[b]]]]], posRoots];
check["Q^res_beta = prod_i kappa_i^{-beta_i} has constant term q^beta = e^{2 pi i m_beta/8} =!= 1 and " <>
   "(1-Q^res_beta) F_beta = 1+Q^res_beta as series, all 12 positive roots",
  And @@ Table[redW[Qrs[b][[1]] - redW[w8^mbeta[b]]] === 0 && Qrs[b][[1]] =!= 1 &&
     grMul[uS[DW] - Qrs[b], Fser[b]] === redW[uS[DW] + Qrs[b]], {b, posRoots}]];
Hb = timed["the 12 x 5 products F_beta d_beta L",
  AssociationMap[Function[c, AssociationMap[Function[b,
      grMul[tk[Fser[b], L1], tk[redW[Sum[betaE[b][[i]] dLu[c][[i]], {i, 4}]], L1]]], posRoots]], labels]];
rhsX[c_, a_, b_] := redW[-nG Cart[[a, b]] uS[N2B] + Sum[pairCB[bb, a] pairCB[bb, b] Hb[c][bb], {bb, posRoots}]];
lhsX[c_, a_, b_] := grMul[tk[dLx[c][[a]], L1], tk[dLx[c][[b]], L1]];
resXs = timed["x-basis residuals (10 pairs x 5 branches, eq:cres verbatim)",
  Table[Table[redW[lhsX[c, a, b] - rhsX[c, a, b]], {a, 4}, {b, a, 4}], {c, labels}]];
resUs = timed["e-basis residuals (10 pairs x 5 branches)",
  Table[Table[redW[grMul[tk[dLu[c][[i]], L1], tk[dLu[c][[j]], L1]] + nG KroneckerDelta[i, j] uS[N2B] -
      Sum[betaE[b][[i]] betaE[b][[j]] Hb[c][b], {b, posRoots}]], {i, 4}, {j, i, 4}], {c, labels}]];
nCo = 5*10*Binomial[N2B + 4, 4];
lhsNZ = Total[Flatten[Table[nzC[lhsX[c, a, b]], {c, labels}, {a, 4}, {b, a, 4}]]];
rhsNZ = Total[Flatten[Table[nzC[rhsX[c, a, b]], {c, labels}, {a, 4}, {b, a, 4}]]];
check["IDENTITY in x (eq:cres verbatim, d_a = d/dx_a): d_aL_beta d_bL_beta = c^0_ab + sum_c c^c_ab d_cL_beta " <>
   "exactly through degree " <> ToString[N2B] <> ", all five branches, all 10 pairs: " <> ToString[nCo] <>
   " coefficient identities", And @@ (isZero /@ Flatten[resXs, 2])];
check["IDENTITY in the e-basis (d/du_i, u_i = <e_i,x>): the same, " <> ToString[nCo] <> " identities",
  And @@ (isZero /@ Flatten[resUs, 2])];
check["NON-VACUITY: both sides are nonzero for every (branch, pair) -- " <> ToString[lhsNZ] <> " nonzero " <>
   "coefficients on the left and " <> ToString[rhsNZ] <> " on the right, summed over the 50 cases",
  And @@ Flatten[Table[! isZero[lhsX[c, a, b]] && ! isZero[rhsX[c, a, b]], {c, labels}, {a, 4}, {b, a, 4}]]];
ctlSer[lab_, resid_] := Module[{fl = Flatten[resid, 2], n},
   n = Count[fl, r_ /; ! isZero[r]];
   check["CONTROL detected -- " <> lab <> ": " <> ToString[n] <> " of the " <> ToString[Length[fl]] <>
     " (branch, pair) residuals are nonzero", n > 0]];
ctlSer["the sign of c^0 flipped",
  Table[Table[redW[resXs[[ci, a, b - a + 1]] - 2 nG Cart[[a, b]] uS[N2B]], {a, 4}, {b, a, 4}], {ci, 5}]];
ctlSer["L/2 in place of L",
  Table[Table[redW[lhsX[labels[[ci]], a, b]/4 - rhsX[labels[[ci]], a, b]/2 + nG Cart[[a, b]] uS[N2B]/2],
    {a, 4}, {b, a, 4}], {ci, 5}]];
ctlSer["2L in place of L",
  Table[Table[redW[4 lhsX[labels[[ci]], a, b] - 2 rhsX[labels[[ci]], a, b] - nG Cart[[a, b]] uS[N2B]],
    {a, 4}, {b, a, 4}], {ci, 5}]];
ctlSer["the conjugate specialisation of the roots of unity in F_beta (w8 -> 1/w8)",
  Table[Table[redW[resXs[[ci, a, b - a + 1]] +
      Sum[pairCB[bb, a] pairCB[bb, b] (Hb[labels[[ci]]][bb] - (Hb[labels[[ci]]][bb] /. w8 -> -w8^3)),
        {bb, posRoots}]], {a, 4}, {b, a, 4}], {ci, 5}]];
altR[dd_] := Module[{dxx, HH},
   dxx = Table[redW[Sum[Amat[[a, i]] dd[[i]], {i, 4}]], {a, 4}];
   HH = AssociationMap[Function[b,
      grMul[tk[Fser[b], L1], tk[redW[Sum[betaE[b][[i]] dd[[i]], {i, 4}]], L1]]], posRoots];
   {Table[redW[grMul[tk[dxx[[a]], L1], tk[dxx[[b]], L1]] + nG Cart[[a, b]] uS[N2B] -
       Sum[pairCB[bb, a] pairCB[bb, b] HH[bb], {bb, posRoots}]], {a, 4}, {b, a, 4}]}];
ncW = redW[grMul[Fold[grMul, uS[DW], Table[cS[1/3, DW] - KKs[[i]], {i, 4}]], cS[1/(1/9 - 4), DW]]];
ctlSer["a NON-critical point: L = 2 log(W(xi)/W(xi)|_{x=0}) at the FIXED generic xi = 1/3",
  altR[Table[redW[2 grMul[grDer[ncW, i], grInv[ncW]]], {i, 4}]]];
pW = redW[WB["0"] + grMul[expLin[{1, 0, 0, 0}, DW] - uS[DW], expLin[{1, 0, 0, 0}, DW] - uS[DW]]];
ctlSer["the branch near xi = 0 pushed off the critical locus: W_0 -> W_0 + (e^{u_1}-1)^2",
  altR[Table[redW[2 grMul[grDer[pW, i], grInv[pW]]], {i, 4}]]];

(* ==========================================================================
   3. THE QDE OF Y IN THE ORBIFOLD FLAT COORDINATES tau             (s2c-setup.wls)
      = verify-ISum.wls Secs. 4.1-4.2, restricted to the entries the QDE needs.
   ========================================================================== *)
section["3. The QDE of Y in tau: rational structure constants, and the Formula A cross-check"];

xv = {xa, xb, xab, xm1};                       (* tau_[a], tau_[b], tau_[ab], tau_[-1] *)
compNames = {"[a]", "[b]", "[ab]", "[-1]", "0"};
nu = 1;
hlist[e_, d_] := PadRight[CoefficientList[Expand[e /. Thread[xv -> $tt xv]], $tt], d + 1] /. $tt -> 1;
homPart[e_, p_] := Coefficient[Expand[e /. Thread[xv -> $tt xv]], $tt, p];
cutDeg[e_, d_] := With[{ex = Expand[e /. Thread[xv -> $tt xv]]}, Sum[Coefficient[ex, $tt, p], {p, 0, d}]];
redQ8[e_] := Expand[Expand[e] //. {zeta8^n_Integer /; n >= 4 :> -zeta8^(n - 4),
                                   zeta8^n_Integer /; n < 0 :> -zeta8^(n + 4)}];
invQ8[p_] := Module[{g = PolynomialExtendedGCD[redQ8[p], zeta8^4 + 1, zeta8]}, redQ8[g[[2, 1]]/g[[1]]]];
iQ8 = zeta8^2; sq2Q8 = zeta8 - zeta8^3;
toC8[e_] := e /. zeta8 -> Exp[I Pi/4];
canonQ8[e_] := FreeQ[e, zeta8^n_ /; ! (IntegerQ[n] && 1 <= n <= 3)];
fmtF[x_] := ToString[NumberForm[N[x], {5, 2}]];
chiMainD = {{1, -1, -1, 1, 1}, {0, 0, 0, -2, 2}, {-1, 1, -1, 1, 1}, {-1, -1, 1, 1, 1}, {1, 1, 1, 1, 1}};
clSizeD = {2, 2, 2, 1, 1};
chiQD = chiMainD[[2]]; dimRep = chiMainD[[1 ;; 4, 5]];
GmD = Table[KroneckerDelta[i, j] - KroneckerDelta[i, j + 1] + KroneckerDelta[i, 3] KroneckerDelta[j, 4], {i, 4}, {j, 4}];
CmatD = Transpose[GmD] . GmD;
posRootsD = Select[Tuples[Range[0, 2], 4], # . CmatD . # == 2 &];
check["main_D data: character table orthogonal, C = G^T G the D4 Cartan matrix with node 2 central, " <>
   "McKay labelling eq:McKay_labels_D4, 12 positive roots with highest root (1,2,1,1), Q(zeta8) exact",
  Table[Sum[clSizeD[[g]] chiMainD[[v, g]] chiMainD[[w, g]], {g, 5}], {v, 5}, {w, 5}] === nG IdentityMatrix[5] &&
   CmatD === {{2, -1, 0, 0}, {-1, 2, -1, -1}, {0, -1, 2, 0}, {0, -1, 0, 2}} &&
   Table[Sum[clSizeD[[g]] (2 - chiQD[[g]]) chiMainD[[v, g]] chiMainD[[w, g]], {g, 5}]/nG, {v, 4}, {w, 4}] === CmatD &&
   Length[posRootsD] == 12 && MemberQ[posRootsD, {1, 2, 1, 1}] &&
   redQ8[zeta8^4] === -1 && redQ8[sq2Q8^2] === 2 && FullSimplify[toC8[sq2Q8] - Sqrt[2]] === 0];
sqrtNN[2] = sq2Q8; sqrtNN[4] = 2;
Dmat = Table[redQ8[clSizeD[[g]]/nG iQ8 sqrtNN[2 - chiQD[[g]]] chiMainD[[v, g]]], {v, 4}, {g, 4}];
h8 = redQ8[iQ8 invQ8[2 sq2Q8]];
check["eq:BG_D4 as printed = the defining formula eq:coord_resolution_typeD, and the orbifold point is " <>
   "REGULAR: e^{-<beta,s_OP>} = zeta8^m_beta with m_beta in 1..7 for all 12 roots",
  redQ8[Flatten[Dmat - {{h8, -h8, -h8, iQ8/4}, {0, 0, 0, -iQ8/2}, {-h8, h8, -h8, iQ8/4},
      {-h8, -h8, h8, iQ8/4}}]] === ConstantArray[0, 16] &&
   Module[{qOP = -(2 Pi I dimRep/nG), sOP, mOP},
    sOP = Inverse[CmatD] . qOP; mOP = Table[((CmatD . b) . sOP)/(-I Pi/4), {b, posRootsD}];
    AllTrue[mOP, IntegerQ] && mOP === (# . dimRep & /@ posRootsD) && AllTrue[mOP, 1 <= # <= 7 &]]];
qOPv = -(2 Pi I dimRep/nG); sOPv = Inverse[CmatD] . qOPv;
mOPv = Table[((CmatD . b) . sOPv)/(-I Pi/4), {b, posRootsD}];
gCoeffs[r_, d_] := Module[{g0 = invQ8[1 - r], gs},
   gs = {g0}; Do[AppendTo[gs, redQ8[r g0 Sum[gs[[k + 1]]/(n - k)!, {k, 0, n - 1}]]], {n, 1, d}]; gs];
etaY = Table[Which[i <= 4 && j <= 4, -CmatD[[i, j]], i == 5 && j == 5, 1/(nG nu^2), True, 0], {i, 5}, {j, 5}];
rTrue[m_] := redQ8[zeta8^m];
check["1/(1 - r_beta) exact in Q(zeta8) for all 12 roots",
  AllTrue[mOPv, redQ8[(1 - rTrue[#]) invQ8[1 - rTrue[#]]] === 1 &]];
buildFrob[Dm_, d_] := Module[{Lm, Jac, wb, pw, Kb, cY, T1, T2, cX, etaX, etaXinv, Cup},
  Lm = redQ8[-Inverse[CmatD] . Dm];
  Jac = Table[Which[a <= 4 && b <= 4, Lm[[a, b]], a == 5 && b == 5, 1, True, 0], {a, 5}, {b, 5}];
  wb = Table[redQ8[-(CmatD . b) . (Lm . xv)], {b, posRootsD}];
  Kb = Table[Module[{gs = gCoeffs[rTrue[mOPv[[r]]], d], acc},
      pw = 1; acc = -1 + 2 gs[[1]];
      Do[pw = redQ8[pw wb[[r]]]; acc = acc + 2 gs[[n + 1]] pw, {n, 1, d}]; redQ8[acc]], {r, Length[posRootsD]}];
  cY = Table[If[MemberQ[{i, j, k}, 5],
      With[{rest = Delete[{i, j, k}, FirstPosition[{i, j, k}, 5]]}, etaY[[rest[[1]], rest[[2]]]]],
      redQ8[-nu Sum[With[{cb = CmatD . posRootsD[[r]]}, cb[[i]] cb[[j]] cb[[k]]] Kb[[r]],
        {r, Length[posRootsD]}]]], {i, 5}, {j, 5}, {k, 5}];
  T1 = Table[redQ8[Sum[Jac[[i, al]] cY[[i, j, k]], {i, 5}]], {al, 4}, {j, 5}, {k, 5}];
  T2 = Table[redQ8[Sum[Jac[[j, be]] T1[[al, j, k]], {j, 5}]], {al, 4}, {be, 4}, {k, 5}];
  cX = Table[redQ8[Sum[Jac[[k, ga]] T2[[al, be, k]], {k, 5}]], {al, 4}, {be, 4}, {ga, 5}];
  etaX = redQ8[Transpose[Jac] . etaY . Jac];
  etaXinv = Inverse[etaX];
  Cup = Table[redQ8[Sum[cX[[al, be, de]] etaXinv[[de, ga]], {de, 5}]], {al, 4}, {be, 4}, {ga, 5}];
  <|"L" -> Lm, "Jac" -> Jac, "w" -> wb, "coth" -> Kb, "cX" -> cX, "etaX" -> etaX, "Cup" -> Cup|>];
frob = timed["transport of QH(Y) to tau through degree " <> ToString[DC], buildFrob[Dmat, DC]];
{LmD, JacD, cXD, etaXD, Cup} = frob /@ {"L", "Jac", "cX", "etaX", "Cup"};
check["the coth arguments w_beta = beta.(D tau); all transported data canonical in Q(zeta8); the " <>
   "transported pairing = eq:eta_D4 = diag(1/4,1/4,1/4,1/8,1/8)",
  redQ8[frob["w"] - Table[b . (Dmat . xv), {b, posRootsD}]] === ConstantArray[0, 12] &&
   canonQ8[{cXD, etaXD, Cup}] &&
   redQ8[Flatten[etaXD - DiagonalMatrix[{1/4, 1/4, 1/4, 1/8, 1/(8 nu^2)}]]] === ConstantArray[0, 25]];
check["QDE(a) c(al,be,ga) symmetric where defined, and QDE(b) 1_0 is the unit: C_{gh}^0 = " <>
   "8 nu^2 eta_X(g,h) = diag(2,2,2,1), a CONSTANT",
  redQ8[Flatten[cXD - Transpose[cXD, {2, 1, 3}]]] === ConstantArray[0, 80] &&
   And @@ Flatten[Table[redQ8[cXD[[al, be, ga]] - cXD[[al, ga, be]]] === 0, {al, 4}, {be, 4}, {ga, 4}]] &&
   redQ8[Table[Cup[[g, h, 5]], {g, 4}, {h, 4}] - DiagonalMatrix[{2, 2, 2, 1}]] === ConstantArray[0, {4, 4}]];
check["QDE(a) potentiality d_de c(g,h,k) = d_k c(g,h,de) on the degree-" <> ToString[DC] <> " jets, and " <>
   "RATIONALITY (the CRC prediction): the transported C_{gh}^ga are zeta8-free, although " <>
   ToString[Count[frob["coth"], e_ /; ! FreeQ[e, zeta8]]] <> " of the 12 coth jets and " <>
   ToString[Count[Flatten[LmD], e_ /; ! FreeQ[e, zeta8]]] <> " of the 16 entries of L = ds/dtau are not",
  And @@ Flatten[Table[redQ8[D[cXD[[g, h, k]], xv[[de]]] - D[cXD[[g, h, de]], xv[[k]]]] === 0,
     {g, 4}, {h, 4}, {k, 4}, {de, 4}]] && FreeQ[Cup, zeta8]];
Print["    terms in C_{gh}^k: total ", Total[Table[nT[Cup[[g, h, k]]], {g, 4}, {h, 4}, {k, 5}], 3],
  ", max ", Max[Table[nT[Cup[[g, h, k]]], {g, 4}, {h, 4}, {k, 5}]]];
wdvvR = timed["WDVV through degree " <> ToString[Min[DC, 5]],
   Module[{dd = Min[DC, 5], bad = 0, nontriv = 0, CupF},
    CupF = Table[Which[al <= 4 && be <= 4, cutDeg[Cup[[al, be, ga]], dd], al == 5, If[be == ga, 1, 0],
        True, If[al == ga, 1, 0]], {al, 5}, {be, 5}, {ga, 5}];
    Do[With[{lhs = cutDeg[redQ8[Sum[CupF[[al, be, mu]] CupF[[mu, ga, de]], {mu, 5}]], dd],
             rhs = cutDeg[redQ8[Sum[CupF[[be, ga, mu]] CupF[[al, mu, de]], {mu, 5}]], dd]},
       If[redQ8[lhs - rhs] =!= 0, bad++]; If[lhs =!= 0, nontriv++]], {al, 4}, {be, 4}, {ga, 4}, {de, 5}];
    {bad, nontriv}]];
check["QDE(a) WDVV/associativity through degree " <> ToString[Min[DC, 5]] <> ": " <> ToString[wdvvR[[1]]] <>
   " violations, " <> ToString[wdvvR[[2]]] <> " of 320 quadruples with a nonzero side", wdvvR[[1]] == 0];
vRay = {1/7, 2/9, -1/5, 3/11};
cXexact[xnum_, prec_] := Module[{Dn = N[toC8[Dmat], prec], Jn = N[toC8[JacD], prec], sx, cYn, t1, t2},
  sx = Inverse[CmatD] . (qOPv - Dn . xnum);
  cYn = Table[If[MemberQ[{i, j, k}, 5],
      With[{rest = Delete[{i, j, k}, FirstPosition[{i, j, k}, 5]]}, etaY[[rest[[1]], rest[[2]]]]],
      -Sum[With[{cb = CmatD . b}, cb[[i]] cb[[j]] cb[[k]] Coth[(cb . sx)/2]], {b, posRootsD}]], {i, 5}, {j, 5}, {k, 5}];
  t1 = Table[Sum[Jn[[i, al]] cYn[[i, j, k]], {i, 5}], {al, 4}, {j, 5}, {k, 5}];
  t2 = Table[Sum[Jn[[j, be]] t1[[al, j, k]], {j, 5}], {al, 4}, {be, 4}, {k, 5}];
  Table[Sum[Jn[[k, ga]] t2[[al, be, k]], {k, 5}], {al, 4}, {be, 4}, {ga, 5}]];
PREC = 150; sRay1 = 10^-2; sRay2 = 10^-3;
exR1 = timed["exact coth structure constants at tau = 1e-2 v", cXexact[sRay1 vRay, PREC]];
exR2 = timed["exact coth structure constants at tau = 1e-3 v", cXexact[sRay2 vRay, PREC]];
cXtr = Table[hlist[cXD[[al, be, ga]], DC], {al, 4}, {be, 4}, {ga, 5}];
rayCheck[d_] := Module[{j1, j2, e1, e2, nNon = 0, mn = Infinity, ok = True, r1, r2},
  r1 = Thread[xv -> N[sRay1 vRay, PREC]]; r2 = Thread[xv -> N[sRay2 vRay, PREC]];
  j1 = Map[(N[toC8[Total[Take[#, d + 1]]], PREC] /. r1) &, cXtr, {3}];
  j2 = Map[(N[toC8[Total[Take[#, d + 1]]], PREC] /. r2) &, cXtr, {3}];
  Do[e1 = Abs[j1[[al, be, ga]] - exR1[[al, be, ga]]]; e2 = Abs[j2[[al, be, ga]] - exR2[[al, be, ga]]];
   If[e1 > 10^-100, nNon++; If[e2 > 10^-130, mn = Min[mn, Log10[e1/e2]], ok = False]], {al, 4}, {be, 4}, {ga, 5}];
  {ok && mn >= d + 1/2, nNon, If[mn === Infinity, "inf", fmtF[mn]]}];
Do[With[{rc = timed["ray check at degree " <> ToString[d], rayCheck[d]]},
   check["QDE(a) degree-" <> ToString[d] <> " jet vs the EXACT transcendental coth formula at tau = s v: " <>
     "log10[err(1e-2)/err(1e-3)] >= " <> fmtF[d + 1/2] <> " at all " <> ToString[rc[[2]]] <>
     " non-exact entries (min log10 ratio " <> rc[[3]] <> ")", rc[[1]] && rc[[2]] >= 40]], {d, {DC - 1, DC}}];
CH = Table[hlist[Cup[[g, h, k]], DC], {g, 4}, {h, 4}, {k, 4}];
C0 = Table[Cup[[g, h, 5]], {g, 4}, {h, 4}];
check["CH reassembles C_{gh}^k exactly, is rational, and CH[[g,h,k]][[d+1]] is homogeneous of degree d; " <>
   "C0 = diag(2,2,2,1)",
  And @@ Flatten[Table[Expand[Total[CH[[g, h, k]]] - Cup[[g, h, k]]] === 0, {g, 4}, {h, 4}, {k, 4}]] &&
   FreeQ[CH, zeta8 | _Complex] && C0 === DiagonalMatrix[{2, 2, 2, 1}] &&
   And @@ Flatten[Table[With[{f = CH[[g, h, k, d + 1]]},
      f === 0 || AllTrue[termsOf[f], Total[Exponent[#, xv]] == d &]], {g, 4}, {h, 4}, {k, 4}, {d, 0, DC}]]];
(* ---- cross-check: the QDE solution vs Formula A composed with the mirror map ---- *)
Get[ISUM];
check["isum-formula.wl defines Igen, aMirror, aJpoly", AllTrue[{Igen, aMirror, aJpoly}, DownValues[#] =!= {} &]];
NJ = Min[6, DC + 2];
solveJ[Cu_, nj_] := Module[{CHj, Jd, H, f, integ = True, nChk = 0, nNon = 0},
  CHj = Table[homPart[Cu[[g, h, k]], p], {g, 4}, {h, 4}, {k, 5}, {p, 0, nj - 2}];
  Jd[0] = {0, 0, 0, 0, z}; Jd[1] = Append[xv, 0];
  Do[H = Table[Expand[Sum[CHj[[g, h, 5, p + 1]] Jd[n - p][[c]], {p, 0, n}]/z^2 +
        Sum[CHj[[g, h, k, p + 1]] D[Jd[n - p + 1][[c]], xv[[k]]], {k, 4}, {p, 0, n}]/z], {g, 4}, {h, 4}, {c, 5}];
   f = Table[Expand[Sum[xv[[g]] xv[[h]] H[[g, h, c]], {g, 4}, {h, 4}]/((n + 2) (n + 1))], {c, 5}];
   Do[nChk++; If[H[[g, h, c]] =!= 0, nNon++];
    If[Expand[D[f[[c]], xv[[g]], xv[[h]]] - H[[g, h, c]]] =!= 0, integ = False], {g, 4}, {h, 4}, {c, 5}];
   Jd[n + 2] = f, {n, 0, nj - 2}];
  <|"J" -> Table[Sum[Jd[n][[c]], {n, 0, nj}], {c, 5}], "integ" -> integ, "nChk" -> nChk, "nNon" -> nNon|>];
sol = timed["solving the QDE for J through degree " <> ToString[NJ], solveJ[Cup, NJ]];
Jq = sol["J"];
check["the QDE solution is integrable at every step (Hess(J^[n+2]) = H_gh, " <> ToString[sol["nChk"]] <>
   " identities, " <> ToString[sol["nNon"]] <> " with nonzero H), solves the QDE, and has the def:JOP " <>
   "initial data J(0) = z 1_0, dJ/dtau_g(0) = 1_g",
  sol["integ"] &&
   Flatten[Table[cutDeg[Expand[z D[Jq[[c]], xv[[g]], xv[[h]]] - Cup[[g, h, 5]] Jq[[c]]/z -
        Sum[Cup[[g, h, k]] D[Jq[[c]], xv[[k]]], {k, 4}]], NJ - 2], {g, 4}, {h, g, 4}, {c, 5}]] ===
     ConstantArray[0, 50] &&
   Expand[(Jq /. Thread[xv -> 0]) - {0, 0, 0, 0, z}] === ConstantArray[0, 5] &&
   Table[Expand[D[Jq, xv[[g]]] /. Thread[xv -> 0]], {g, 4}] === Table[UnitVector[5, g], {g, 4}]];
fA = timed["Formula A composed with y(tau) through degree " <> ToString[NJ],
   Table[Expand[(aJpoly[c, NJ] /. h -> 2/z) /. Thread[{xA, xB, xAB, xM} -> xv]], {c, compNames}]];
nzA = Table[nT[fA[[c]]], {c, 5}];
check["CROSS-CHECK: the QDE solution J (from eq:cres transported to tau) = Formula A o y(tau) " <>
   "(isum-formula.wl), exactly through total degree " <> ToString[NJ] <> " (" <> ToString[Total[nzA]] <>
   " nonzero terms matched)", Table[Expand[fA[[c]] - Jq[[c]]], {c, 5}] === ConstantArray[0, 5]];
check["CONTROL detected -- the same comparison with one perturbed Formula A coefficient (Igen[c,n,1])",
  Expand[(aJpoly["[a]", NJ, 0, 1] /. h -> 2/z) /. Thread[{xA, xB, xAB, xM} -> xv]] - Jq[[1]] =!= 0];

(* ==========================================================================
   4. THE FIVE EXPONENTIAL BRANCHES FROM THE EIKONAL IN tau        (s2c-eikonal.wls)
   ========================================================================== *)
section["4. The eikonal in tau: five branches, L_beta(tau), and the bridge to the critical values"];

wOf[al_] := Table[clSize[[i]] chi[[al, i]]/dims[[al]], {i, secIdx}];
wAll = wOf /@ Range[5];
check["character table: sum_i |gamma_i| chi_a chi_b = |G| delta_ab, sum_a d_a^2 = |G|",
  Table[Sum[clSize[[i]] chi[[a, i]] chi[[b, i]], {i, 5}], {a, 5}, {b, 5}] === nG IdentityMatrix[5] &&
   Total[dims^2] === nG];
Print["    w(alpha)_c = |gamma_c| chi_alpha(gamma_c)/chi_alpha(1), components (a, b, ab, -1):"];
Do[Print["      alpha = ", al, ": ", istr[wAll[[al]]]], {al, 5}];
C0z = Table[getD[CH[[g, h, k]], 0], {g, 4}, {h, 4}, {k, 4}];
eik0[uu_] := Table[uu[[g]] uu[[h]] - C0[[g, h]] - Sum[C0z[[g, h, k]] uu[[k]], {k, 4}], {g, 4}, {h, g, 4}];
solv = timed["Solve the degree-0 eikonal (10 quadrics in 4 unknowns)",
   Solve[Thread[Flatten[eik0[{U1, U2, U3, U4}]] == 0], {U1, U2, U3, U4}]];
check["the degree-0 eikonal has EXACTLY FIVE solutions and they are the five character vectors w(alpha) " <>
   "-- this is where the labelling of the branches by alpha = 1..5 (and hence sigma) comes from",
  Length[solv] == 5 && Sort[{U1, U2, U3, U4} /. solv] === Sort[wAll]];
check["CONTROL detected -- w(1) + (0,0,0,1) is not a solution of the degree-0 eikonal",
  Flatten[eik0[wAll[[1]] + {0, 0, 0, 1}]] =!= ConstantArray[0, 10]];
NmatOf[uu_] := Table[With[{g = gh[[1]], h = gh[[2]]},
    Table[C0z[[g, h, k]] - uu[[g]] KroneckerDelta[k, h] - uu[[h]] KroneckerDelta[k, g], {k, 4}]], {gh, pairs}];
NM = NmatOf /@ wAll;
selOf[Nm_] := Module[{s = {}, rows = {}},
   Do[If[Length[s] < 4 && MatrixRank[Append[rows, Nm[[i]]]] == Length[s] + 1,
     AppendTo[s, i]; AppendTo[rows, Nm[[i]]]], {i, 10}]; s];
sel = selOf /@ NM;
Minv = Table[Inverse[NM[[al, sel[[al]]]]], {al, 5}];
check["rank(N^(alpha)) = 4 for all five branches (N_{(gh)k} = C_gh^k(0) - u_g(0) delta_kh - u_h(0) delta_kg, " <>
   "a CONSTANT matrix), so 4 of the 10 equations determine each degree and the other 6 are compatibility " <>
   "conditions; equations used " <> istr[Table[pairs[[sel[[al]]]], {al, 5}]],
  AllTrue[Range[5], MatrixRank[NM[[#]]] == 4 &] &&
   AllTrue[Range[5], Minv[[#]] . NM[[#, sel[[#]]]] === IdentityMatrix[4] &]];
check["UNIQUENESS (a proof, valid at every degree and z-order, since N is constant): NullSpace(N) = {}, " <>
   "so a homogeneous solution has vanishing gradient, hence is constant, hence 0 in degree >= 1",
  AllTrue[Range[5], NullSpace[NM[[#]]] === {} &]];
solveEik[al_] := Module[{uu = Table[{wAll[[al, k]]}, {k, 4}], R, v, nnz = 0, nEq = 0, bad = 0, cls = 0},
  Do[R = Table[With[{g = gh[[1]], h = gh[[2]]},
       Expand[-Sum[getD[uu[[g]], e] getD[uu[[h]], d - e], {e, 1, d - 1}] +
          Sum[getD[CH[[g, h, k]], e] getD[uu[[k]], d - e], {k, 4}, {e, 1, d}]]], {gh, pairs}];
   nnz += Count[R, Except[0]];
   v = Table[Expand[-Sum[Minv[[al, k, j]] R[[sel[[al, j]]]], {j, 4}]], {k, 4}];
   Do[nEq++; If[Expand[Sum[NM[[al, i, k]] v[[k]], {k, 4}] + R[[i]]] =!= 0, bad++], {i, 10}];
   Do[If[Expand[D[v[[j]], xv[[k]]] - D[v[[k]], xv[[j]]]] =!= 0, cls++], {j, 4}, {k, j + 1, 4}];
   Do[uu[[k]] = Append[uu[[k]], v[[k]]], {k, 4}], {d, 1, DC}];
  <|"u" -> uu, "nnz" -> nnz, "nEq" -> nEq, "bad" -> bad, "cls" -> cls|>];
eikS = Table[timed["eikonal recursion, branch alpha = " <> ToString[al], solveEik[al]], {al, 5}];
Udat = #["u"] & /@ eikS;
check["EIKONAL solved for all five branches through degree " <> ToString[DC] <> ": all " <>
   ToString[Total[#["nEq"] & /@ eikS]] <> " equations hold, in particular the " <> ToString[6 DC 5] <>
   " COMPATIBILITY conditions from the six unused equations (" <> ToString[Total[#["nnz"] & /@ eikS]] <>
   " of the " <> ToString[10 DC 5] <> " right-hand sides are nonzero)",
  AllTrue[eikS, #["bad"] == 0 &] && Total[#["nnz"] & /@ eikS] > 0];
check["u is closed (d_j u_k = d_k u_j at every degree and branch, " <> ToString[6 DC 5] <> " identities), " <>
   "so L with d_kL = u_k exists; the u_k are rational, homogeneous, with (u_k)_0 = w(alpha)",
  AllTrue[eikS, #["cls"] == 0 &] &&
   AllTrue[Range[5], Function[al, AllTrue[Range[4], Function[k, getD[Udat[[al, k]], 0] === wAll[[al, k]] &&
       AllTrue[Range[0, DC], Function[d, With[{f = getD[Udat[[al, k]], d]},
           f === 0 || (FreeQ[f, _Complex] && AllTrue[termsOf[f], Total[Exponent[#, xv]] == d &])]]]]]]]];
LB = Table[Join[{0}, Table[Expand[Sum[xv[[k]] getD[Udat[[al, k]], d], {k, 4}]/(d + 1)], {d, 0, DC}]], {al, 5}];
check["L_beta from the Euler operator reproduces u (d_kL = u_k at all degrees and branches, " <>
   ToString[4 (DC + 1) 5] <> " identities), L_beta(0) = 0, and L_beta is nonzero in every degree 1.." <>
   ToString[DC + 1] <> " (so it is not linear)",
  AllTrue[Range[5], Function[al, AllTrue[Range[4], Function[k,
       AllTrue[Range[0, DC], Function[d, Expand[D[getD[LB[[al]], d + 1], xv[[k]]] - getD[Udat[[al, k]], d]] === 0]]]]]] &&
   AllTrue[LB, First[#] === 0 &] &&
   AllTrue[Range[5], Function[al, AllTrue[Range[1, DC + 1], getD[LB[[al]], #] =!= 0 &]]]];
Do[Print["      L_beta(alpha = ", al, ") = ", istr[Expand[Total[Take[LB[[al]], 3]]]], " + O(tau^3)"], {al, 5}];
ctlEik = Module[{CHs = CH, bad = 0, R, v},
   CHs[[1, 1, 4, 2]] = CHs[[1, 1, 4, 2]] + xa/7;
   R = Table[With[{g = gh[[1]], h = gh[[2]]},
       Expand[Sum[getD[CHs[[g, h, k]], 1] getD[Udat[[1, k]], 0], {k, 4}]]], {gh, pairs}];
   v = Table[Expand[-Sum[Minv[[1, k, j]] R[[sel[[1, j]]]], {j, 4}]], {k, 4}];
   Do[If[Expand[Sum[NM[[1, i, k]] v[[k]], {k, 4}] + R[[i]]] =!= 0, bad++], {i, 10}]; bad];
check["CONTROL detected -- perturbing one degree-1 structure constant (C_11^{-1} + tau_a/7) makes the " <>
   "degree-1 eikonal system inconsistent (" <> ToString[ctlEik] <> " of the 10 equations fail)", ctlEik > 0];

(* ---- the bridge: the critical values of W in the y coordinates, and sigma ---- *)
NY = Max[NL, 8];
yvJ = {ya, yb, yab, ym1};
cutIn[e_, vars_, d_] := Module[{ex = Expand[e /. Thread[vars -> $t vars]]}, Sum[Coefficient[ex, $t, p], {p, 0, d}]];
hpIn[e_, vars_, d_] := Coefficient[Expand[e /. Thread[vars -> $t vars]], $t, d];
ssY = (yb + yab)/2; ttY = (yb - yab)/2;
QstY[x_] := (2 x - ya) (x^2 - 4)^2 - ttY^2 (x + 2)^2 + ssY^2 (x - 2)^2;
FpY[d_] := (4 + 2 ttY d - ya) d^2 (4 + ttY d)^2 - (4 + ttY d)^2 + ssY^2 d^2;
FmY[e_] := (-4 + 2 ssY e - ya) e^2 (ssY e - 4)^2 - ttY^2 e^2 + (ssY e - 4)^2;
grY = Thread[yvJ -> $g yvJ];
solveY[FV_, v0_, dmax_] := Module[{v = v0, dF0},          (* verify-JKmirror.wls l. 425-428 *)
   dF0 = (D[FV, VV] /. $g -> 0) /. VV -> v0;
   Do[v = v - Coefficient[Expand[FV /. VV -> v], $g, k] $g^k/dF0, {k, 1, dmax}];
   Expand[v] /. $g -> 1];
invPS[p_, d_] := Module[{p0 = p /. Thread[yvJ -> 0], u, r = 1, t = 1},
   u = Expand[p/p0 - 1];
   Do[t = cutIn[Expand[-t u], yvJ, d]; r = r + t, {m, 1, d}]; Expand[r/p0]];
logPS[v_, d_] := Module[{r = 0, t = 1},
   Do[t = cutIn[Expand[t v], yvJ, d]; r = r + (-1)^(m + 1) t/m, {m, 1, d}]; Expand[r]];
critY = timed["the five critical values W_beta(y) and L_beta(y) = 2 log(W_beta/W_beta(0)) to degree " <>
   ToString[NY],
  Module[{xi0, dP, eM, XI = <||>, WWy = <||>, Ly = <||>, xx, lab},
   xi0 = solveY[QstY[VV] /. grY, 0, NY];
   Do[dP[sgn] = solveY[FpY[VV] /. grY, sgn/2, NY]; eM[sgn] = solveY[FmY[VV] /. grY, sgn/2, NY], {sgn, {1, -1}}];
   XI["0"] = xi0;
   WWy["0"] = cutIn[Expand[xi0^2 - 2 - ya xi0 + ym1 + ttY^2 invPS[cutIn[xi0 - 2, yvJ, NY], NY] -
       ssY^2 invPS[cutIn[xi0 + 2, yvJ, NY], NY]], yvJ, NY];
   Do[lab = {"+2,+", "+2,-"}[[(3 - sgn)/2]]; xx = cutIn[Expand[2 + ttY dP[sgn]], yvJ, NY]; XI[lab] = xx;
      WWy[lab] = cutIn[Expand[xx^2 - 2 - ya xx + ym1 + ttY invPS[dP[sgn], NY] -
          ssY^2 invPS[cutIn[xx + 2, yvJ, NY], NY]], yvJ, NY];
      lab = {"-2,+", "-2,-"}[[(3 - sgn)/2]]; xx = cutIn[Expand[-2 + ssY eM[sgn]], yvJ, NY]; XI[lab] = xx;
      WWy[lab] = cutIn[Expand[xx^2 - 2 - ya xx + ym1 + ttY^2 invPS[cutIn[xx - 2, yvJ, NY], NY] -
          ssY invPS[eM[sgn], NY]], yvJ, NY], {sgn, {1, -1}}];
   Do[Ly[c] = Expand[2 logPS[cutIn[Expand[WWy[c]/(WWy[c] /. Thread[yvJ -> 0]) - 1], yvJ, NY], NY]], {c, labels}];
   <|"xi" -> XI, "W" -> WWy, "L" -> Ly|>]];
xiY = critY["xi"]; WYc = critY["W"]; LcY = critY["L"];
check["the five critical points in y: Q(xi_beta(y)) = 0 through degree " <> ToString[NY] <> ", " <>
   "xi_beta(0) = (0,2,2,-2,-2), W_beta(0) = (-2,2,2,2,2), and prod_beta (X - xi_beta) = Q(X)/2 through " <>
   "degree " <> ToString[NY] <> " (so they are ALL the roots)",
  AllTrue[labels, cutIn[Expand[QstY[xiY[#]]], yvJ, NY] === 0 &] &&
   Table[xiY[c] /. Thread[yvJ -> 0], {c, labels}] === {0, 2, 2, -2, -2} &&
   Table[WYc[c] /. Thread[yvJ -> 0], {c, labels}] === {-2, 2, 2, 2, 2} &&
   Module[{pr = 1}, Do[pr = cutIn[Expand[pr (XX - xiY[c])], yvJ, NY], {c, labels}];
    AllTrue[Range[0, 5], cutIn[Expand[Coefficient[pr - QstY[XX]/2, XX, #]], yvJ, NY] === 0 &]]];
check["L_beta(y) = 2 log(W_beta/W_beta(0)): L_beta(0) = 0 and W_beta(0) e^{L_beta/2} = W_beta through " <>
   "degree " <> ToString[NY] <> ", all five branches; the five L are pairwise distinct and nonzero",
  AllTrue[labels, Module[{ex = 1, t = 1, W0 = WYc[#] /. Thread[yvJ -> 0]},
     Do[t = cutIn[Expand[t LcY[#]/(2 m)], yvJ, NY]; ex = ex + t, {m, 1, NY}];
     (LcY[#] /. Thread[yvJ -> 0]) === 0 && cutIn[Expand[W0 ex - WYc[#]], yvJ, NY] === 0] &] &&
   DuplicateFreeQ[Expand /@ Values[LcY]]];
yTau = timed["the mirror map y(tau) = aMirror[" <> ToString[NY] <> "] (lem:mirrorA)",
   Expand[(aMirror[NY] /. aEp -> 1) /. Thread[{xA, xB, xAB, xM} -> xv]]];
check["y(tau) = tau + O(tau^2) (the branch of eq:ycoords), rational, degree <= " <> ToString[NY],
  Expand[cutIn[yTau, xv, 1] - xv] === ConstantArray[0, 4] && FreeQ[yTau, _Complex | Sqrt[2]]];
compTab[ser_, vars_, d_] := Module[{ns = SortBy[Select[Tuples[Range[0, d], 4], Total[#] <= d &], Total],
    pw = <|{0, 0, 0, 0} -> 1|>},
   Do[With[{i = First[FirstPosition[n, _?Positive]]},
     pw[n] = cutIn[pw[n - UnitVector[4, i]] ser[[i]], vars, d]], {n, Rest[ns]}]; pw];
compWith[tab_, p_, vars_, d_] := Module[{cr = CoefficientRules[Expand[p], vars]},
   Expand[Total[(Last[#] tab[First[#]]) & /@ Select[cr, Total[First[#]] <= d &]]]];
tabY = timed["monomial table y(tau)^n, |n| <= " <> ToString[NY], compTab[yTau, xv, NY]];
NX = Min[NY, DC + 1];
LcTau = timed["L_beta(y(tau)) for the five labels",
   AssociationMap[cutIn[compWith[tabY, LcY[#], yvJ, NY], xv, NX] &, labels]];
LmineC = Table[cutIn[Total[LB[[al]]], xv, NX], {al, 5}];
matchTab = Table[Expand[LmineC[[al]] - LcTau[c]] === 0, {al, 5}, {c, labels}];
Print["    match table (rows alpha = 1..5, columns ", istr[labels], "): ", istr[matchTab]];
check["BRIDGE: each branch of the tau-eikonal matches exactly one critical value of W: " <>
   "L_beta(alpha)(tau) = L_c(y(tau)) through degree " <> ToString[NX] <> " for exactly one label c, and " <>
   "the correspondence is a bijection -- so the L_beta of the QDE ARE the critical values of eq:Wy, and " <>
   "the all-y eikonal proof of Sec. 1 applies to them",
  AllTrue[matchTab, Count[#, True] == 1 &] && Length[Union[Flatten[Position[#, True] & /@ matchTab]]] == 5];
sigmaB = Table[labels[[First[First[Position[matchTab[[al]], True]]]]], {al, 5}];
check["the bijection is sigma = (-2,-; -2,+; +2,+; +2,-; 0), the sigma of verify-JKmirror.wls: " <>
   istr[sigmaB], sigmaB === {"-2,-", "-2,+", "+2,+", "+2,-", "0"}];
nzL = Table[nT[Expand[LcTau[sigmaB[[al]]]]], {al, 5}];
check["non-vacuity of the bridge: the matched series have " <> istr[nzL] <> " nonzero terms (total " <>
   ToString[Total[nzL]] <> ") through degree " <> ToString[NX], Min[nzL] > 20];
check["CONTROL: of the 120 bijections alpha -> c exactly one (sigma) matches all five branches",
  Count[Permutations[labels], p_ /; AllTrue[Range[5], Expand[LmineC[[#]] - LcTau[p[[#]]]] === 0 &]] == 1];
check["CONTROL detected -- L_beta(alpha=1) perturbed in its degree-3 part (+ tau_a^3/11) matches no label",
  ! AnyTrue[labels, Expand[LmineC[[1]] + xa^3/11 - LcTau[#]] === 0 &]];

(* ==========================================================================
   5. THE TRANSPORT RECURSION FOR A_beta                        (s2c-transport.wls)
   ========================================================================== *)
section["5. The transport recursion: A^(m)_d for m + d <= " <> ToString[WT]];

Module[{Lf, Af, Cf, lhs, rhs, eik, tr, dif},
  Lf = Lg[xa, xb, xab, xm1]; Af = Ag[xa, xb, xab, xm1];
  Cf[g_, h_, k_] := Cg[g, h, k][xa, xb, xab, xm1];
  eik[g_, h_] := D[Lf, xv[[g]]] D[Lf, xv[[h]]] - C0g[g, h] - Sum[Cf[g, h, k] D[Lf, xv[[k]]], {k, 4}];
  tr[g_, h_] := Sum[Cf[g, h, k] D[Af, xv[[k]]], {k, 4}] - D[Lf, xv[[g]]] D[Af, xv[[h]]] -
     D[Lf, xv[[h]]] D[Af, xv[[g]]] - Af D[Lf, xv[[g]], xv[[h]]] - zz D[Af, xv[[g]], xv[[h]]];
  lhs[g_, h_] := zz D[Exp[Lf/zz] Af, xv[[g]], xv[[h]]] - C0g[g, h] Exp[Lf/zz] Af/zz -
     Sum[Cf[g, h, k] D[Exp[Lf/zz] Af, xv[[k]]], {k, 4}];
  rhs[g_, h_] := Exp[Lf/zz] (eik[g, h] Af/zz - tr[g, h]);
  dif[extra_] := AllTrue[pairs, Function[gh, Expand[Simplify[(lhs[gh[[1]], gh[[2]]] -
        rhs[gh[[1]], gh[[2]]] - extra[gh[[1]], gh[[2]]]) Exp[-Lf/zz]]] === 0]];
  check["SUBSTITUTION (symbolic, for generic functions L, A and generic structure constants): " <>
    "z d_gd_h(e^{L/z}A) - C^0_gh e^{L/z}A/z - C^k_gh d_k(e^{L/z}A) = e^{L/z}[(eikonal_gh) A/z - " <>
    "(sum_k C^k_gh d_kA - d_gL d_hA - d_hL d_gA - A d_gd_hL - z d_gd_hA)], all 10 pairs", dif[0 &]];
  check["CONTROL detected -- the same identity with d_gL d_hA omitted from the transport part fails",
   ! dif[-Exp[Lf/zz] D[Lf, xv[[#1]]] D[Af, xv[[#2]]] &]];
  check["CONTROL detected -- the same identity with z d_gd_hA omitted fails",
   ! dif[Exp[Lf/zz] zz D[Af, xv[[#1]], xv[[#2]]] &]]];
duOf[al_] := Table[Table[Expand[D[getD[Udat[[al, h]], e + 1], xv[[g]]]], {e, 0, DC - 1}], {g, 4}, {h, 4}];
solveA[al_] := Module[{du = duOf[al], A = <||>, dA = <||>, R, v, f, nEq = 0, bad = 0, cls = 0, nR = 0,
    nzA = 0, tmax = 0, miss = 0},
  A[{0, 0}] = 1; dA[{0, 0}] = {0, 0, 0, 0};
  Do[A[{m, 0}] = 0; dA[{m, 0}] = {0, 0, 0, 0}, {m, 1, WT}];
  Do[Do[With[{d = w - m},
     If[d >= 1,
      If[m >= 1 && ! KeyExistsQ[A, {m - 1, d + 1}], miss++];
      R = Table[With[{g = gh[[1]], h = gh[[2]]},
         Expand[
          If[m >= 1, D[A[{m - 1, d + 1}], xv[[g]], xv[[h]]], 0]
          - Sum[getD[CH[[g, h, k]], e] dA[{m, d - e}][[k]], {k, 4}, {e, 1, d - 1}]
          + Sum[getD[Udat[[al, g]], e] dA[{m, d - e}][[h]], {e, 1, d - 1}]
          + Sum[getD[Udat[[al, h]], e] dA[{m, d - e}][[g]], {e, 1, d - 1}]
          + Sum[du[[g, h, e + 1]] A[{m, d - 1 - e}], {e, 0, d - 1}]]], {gh, pairs}];
      nR += Count[R, Except[0]];
      v = Table[Expand[Sum[Minv[[al, k, j]] R[[sel[[al, j]]]], {j, 4}]], {k, 4}];
      Do[nEq++; If[Expand[Sum[NM[[al, i, k]] v[[k]], {k, 4}] - R[[i]]] =!= 0, bad++], {i, 10}];
      Do[If[Expand[D[v[[j]], xv[[k]]] - D[v[[k]], xv[[j]]]] =!= 0, cls++], {j, 4}, {k, j + 1, 4}];
      f = Expand[Sum[xv[[k]] v[[k]], {k, 4}]/d];
      Do[If[Expand[D[f, xv[[k]]] - v[[k]]] =!= 0, cls++], {k, 4}];
      A[{m, d}] = f; dA[{m, d}] = v;
      If[f =!= 0, nzA++]; tmax = Max[tmax, nT[f]]]],
    {m, 0, w}], {w, 1, WT}];
  <|"A" -> A, "nEq" -> nEq, "bad" -> bad, "cls" -> cls, "nR" -> nR, "nzA" -> nzA, "tmax" -> tmax,
    "miss" -> miss|>];
AS = Table[timed["transport, branch alpha = " <> ToString[al] <> " (sigma(alpha) = " <> sigmaB[[al]] <> ")",
   solveA[al]], {al, 5}];
Adat = #["A"] & /@ AS;
nStep = Length[Select[Flatten[Table[{m, d}, {m, 0, WT}, {d, 0, WT}], 1], #[[2]] >= 1 && Total[#] <= WT &]];
check["TRANSPORT solved for all five branches, all " <> ToString[nStep] <> " steps (m, d) with d >= 1, " <>
   "m + d <= " <> ToString[WT] <> ": all " <> ToString[Total[#["nEq"] & /@ AS]] <> " equations hold, i.e. " <>
   "the " <> ToString[6 nStep 5] <> " COMPATIBILITY conditions of the overdetermined system are satisfied (" <>
   ToString[Total[#["nR"] & /@ AS]] <> " of the " <> ToString[10 nStep 5] <> " right-hand sides are " <>
   "nonzero); every A^(m-1)_{d+1} needed was available",
  AllTrue[AS, #["bad"] == 0 && #["miss"] == 0 &] && Total[#["nR"] & /@ AS] > 0];
check["at every step the four first derivatives form a closed 1-form and the Euler integral reproduces " <>
   "them (" <> ToString[10 nStep 5] <> " identities)", AllTrue[AS, #["cls"] == 0 &]];
check["A^(m)_d rational and homogeneous of degree d; A^(0)(0) = 1 and A^(m)(0) = 0 for m >= 1",
  AllTrue[Range[5], Function[al, AllTrue[Keys[Adat[[al]]], Function[key,
       With[{f = Adat[[al]][key], d = key[[2]]},
        f === 0 || (FreeQ[f, _Complex] && AllTrue[termsOf[f], Total[Exponent[#, xv]] == d &])]]]]] &&
   AllTrue[Range[5], Function[al, Adat[[al]][{0, 0}] === 1 && AllTrue[Range[WT], Adat[[al]][{#, 0}] === 0 &]]]];
Print["    nonzero A^(m)_d / max terms in one A^(m)_d, per branch: ",
  istr[Table[{AS[[al]]["nzA"], AS[[al]]["tmax"]}, {al, 5}]]];
Do[Print["      alpha = ", al, ": A^(0) = 1 + (", istr[Adat[[al]][{0, 1}]], ") + O(tau^2);  A^(1) = (",
   istr[Adat[[al]][{1, 1}]], ") + O(tau^2)"], {al, 5}];

(* ==========================================================================
   6. Phi_beta = e^{L_beta/z} A_beta SOLVES THE QDE               (s2c-transport.wls Sec. 4)
   ========================================================================== *)
section["6. Phi_beta = e^{L/z} A solves the QDE (weight-graded, degree/weight <= " <> ToString[DG] <> ")"];

gCl[a_] := Select[Map[Expand, a], # =!= 0 &];
gAdd[as__] := gCl[Merge[{as}, Total]];
gMulP[a_, b_] := Module[{res = <||>},
   Do[Do[With[{dw = ka + kb}, If[dw[[1]] <= DG && dw[[2]] <= DG,
        res[dw] = Lookup[res, Key[dw], 0] + a[ka] b[kb]]], {kb, Keys[b]}], {ka, Keys[a]}];
   gCl[res]];
gDer[a_, g_] := gCl[Association[Table[(k - {1, 1}) -> D[a[k], xv[[g]]], {k, Keys[a]}]]];
gZsh[a_, j_] := gCl[KeySelect[Association[Table[(k + {0, j}) -> a[k], {k, Keys[a]}]], #[[2]] <= DG &]];
gSer[s_List] := gCl[Association[Table[{d, d} -> getD[s, d], {d, 0, Min[DG, Length[s] - 1]}]]];
gExpL[Ls_] := Module[{X, pw, res},
   X = gCl[Association[Table[{d, d - 1} -> getD[Ls, d], {d, 1, DG}]]];
   res = <|{0, 0} -> 1|>; pw = <|{0, 0} -> 1|>;
   Do[pw = gCl[Map[#/j &, gMulP[pw, X]]]; res = gAdd[res, pw], {j, 1, DG}]; res];
gAof[al_] := gCl[Association[Table[With[{m = k[[1]], d = k[[2]]},
     If[m + d <= DG && d <= DG, {d, m + d} -> Adat[[al]][k], Nothing]], {k, Keys[Adat[[al]]]}]]];
qdeParts[Phi_, g_, h_] := {gZsh[gDer[gDer[Phi, g], h], 1], gCl[Map[-C0[[g, h]] # &, gZsh[Phi, -1]]],
   gCl[Map[-# &, gAdd @@ Table[gMulP[gSer[CH[[g, h, k]]], gDer[Phi, k]], {k, 4}]]]};
inRange[a_] := Select[Keys[a], #[[1]] <= DG - 2 && #[[2]] <= DG - 1 &];
qdeBad[Phi_] := Table[Length[inRange[gAdd @@ qdeParts[Phi, gh[[1]], gh[[2]]]]], {gh, pairs}];
qdeAct[Phi_] := Table[Length[Union @@ (inRange /@ qdeParts[Phi, gh[[1]], gh[[2]]])], {gh, pairs}];
EXPl = Table[gExpL[LB[[al]]], {al, 5}];
PHI = Table[timed["Phi_beta = e^{L/z}A, alpha = " <> ToString[al], gMulP[EXPl[[al]], gAof[al]]], {al, 5}];
badQ = Table[timed["QDE residual, alpha = " <> ToString[al], qdeBad[PHI[[al]]]], {al, 5}];
actQ = Table[qdeAct[PHI[[al]]], {al, 5}];
nNeg = Table[Length[Select[Keys[PHI[[al]]], #[[2]] < #[[1]] &]], {al, 5}];
check["Phi_beta = e^{L_beta/z} A_beta SOLVES THE QDE exactly in the graded range (tau-degree <= " <>
   ToString[DG - 2] <> ", weight <= " <> ToString[DG - 1] <> "): " <> ToString[Total[badQ, 2]] <>
   " nonzero residual coefficients, 5 branches x 10 pairs, at " <> ToString[Total[actQ, 2]] <>
   " positions where some term of the QDE is nonzero",
  Total[badQ, 2] == 0 && Total[actQ, 2] > 0];
check["non-vacuity: Phi_beta has " <> istr[Length /@ PHI] <> " nonzero graded positions of which " <>
   istr[nNeg] <> " carry NEGATIVE powers of z, and every one of the 50 (branch, pair) residuals was " <>
   "tested where some term of the QDE is nonzero",
  AllTrue[Length /@ PHI, # > 20 &] && AllTrue[nNeg, # > 5 &] && AllTrue[Flatten[actQ], # > 0 &]];
check["CONTROL detected -- A perturbed by + tau_a^2 at z^0 (one coefficient) breaks the QDE for every branch",
  AllTrue[Range[5], Total[qdeBad[gMulP[EXPl[[#]], gAdd[gAof[#], <|{2, 2} -> xa^2|>]]]] > 0 &]];
check["CONTROL detected -- the exponential of the wrong branch (alpha -> alpha+1 mod 5) breaks the QDE",
  AllTrue[Range[5], Total[qdeBad[gMulP[gExpL[LB[[Mod[#, 5] + 1]]], gAof[#]]]] > 0 &]];

(* ==========================================================================
   7. A_sigma(alpha) = h_alpha IN THE MIRROR COORDINATES y           (s2c-hcheck.wls)
   ========================================================================== *)
section["7. A_sigma(alpha) = h_alpha in y: z-orders 0.." <> ToString[MZ] <> ", y-degree <= " <> ToString[NL]];

tserI = timed["inverting the mirror map: tau(y) through degree " <> ToString[NY],
   Module[{ts = yvJ, tab, res},
    Do[tab = compTab[ts, yvJ, d];
     res = Table[compWith[tab, yTau[[i]], xv, d], {i, 4}];
     ts = Expand[ts - cutIn[res - yvJ, yvJ, d]], {d, 2, NY}]; ts]];
tabT = timed["monomial table tau(y)^n, |n| <= " <> ToString[NY], compTab[tserI, yvJ, NY]];
check["tau(y) is a two-sided inverse of y(tau) through degree " <> ToString[NY] <> " (" <>
   ToString[Total[nT /@ tserI]] <> " nonzero terms in tau(y)), and the Jacobian at the origin is the " <>
   "identity, so the y- and tau-gradients at tau = 0 agree",
  Table[Expand[compWith[tabT, yTau[[i]], xv, NY] - yvJ[[i]]], {i, 4}] === ConstantArray[0, 4] &&
   Table[Expand[compWith[tabY, tserI[[i]], yvJ, NY] - xv[[i]]], {i, 4}] === ConstantArray[0, 4] &&
   Expand[cutIn[tserI, yvJ, 1] - yvJ] === ConstantArray[0, 4]];
check["CONTROL detected -- tau(y) with one coefficient perturbed (+ y_a^2/5 in tau_a) is not an inverse",
  Module[{tp = tserI}, tp[[1]] = tp[[1]] + ya^2/5;
    Table[Expand[compWith[compTab[tp, yvJ, NY], yTau[[i]], xv, NY] - yvJ[[i]]], {i, 4}] =!= ConstantArray[0, 4]]];
toYc[al_, m_, d_] := cutIn[compWith[tabT, Sum[Adat[[al]][{m, j}], {j, 0, Min[d, WT - m]}], xv, d], yvJ, d];
DY = NL; WY = NL + MZ; ZMX = WY;
cutZh[e_] := Total[Select[termsOf[e], Exponent[#, z] <= ZMX &]];
expTruncH[s_] := Module[{r = 1, t = 1}, Do[t = cutZh[Expand[t s/m]]; r += t, {m, 1, ZMX}]; Expand[r]];
gcoB[0, k_] := 2 BernoulliB[k + 1]/(k (k + 1));
gcoB[1, k_] := 2 (2^-k - 1) BernoulliB[k + 1]/(k (k + 1));
gcoB[i_, k_] := (4^-k - 2^-k) BernoulliB[k + 1]/(k (k + 1));
dInvL = Table[expTruncH[-Sum[gcoB[i, k] z^k, {k, ZMX}]], {i, 0, 4}];      (* Delta_i^{-1}, lambda = 1 *)
dFwd0 = expTruncH[Sum[gcoB[0, k] z^k, {k, ZMX}]];                          (* Delta_0 *)
check["Delta_i^{-1} (lambda = 1, eq:Deltafinal via the Bernoulli coefficients of verify-JKmirror.wls " <>
   "l. 281-283) are polynomials in z with constant term 1, and Delta_0 Delta_0^{-1} = 1 + O(z^" <>
   ToString[ZMX + 1] <> ")",
  AllTrue[dInvL, PolynomialQ[#, z] && (# /. z -> 0) === 1 &] && Expand[cutZh[dInvL[[1]] dFwd0] - 1] === 0];
gMulY[a_, b_] := Module[{res = <||>},
   Do[Do[With[{dw = ka + kb}, If[dw[[1]] <= DY && dw[[2]] <= WY,
        res[dw] = Lookup[res, Key[dw], 0] + a[ka] b[kb]]], {kb, Keys[b]}], {ka, Keys[a]}];
   gCl[res]];
toGy[e_] := Module[{res = <||>, d, w, zp},
   Do[zp = Exponent[t, z]; d = Total[Exponent[t, yvJ]]; w = d + zp;
    If[d <= DY && w <= WY, If[w < 0, Print["  negative weight!"]];
     res[{d, w}] = Lookup[res, Key[{d, w}], 0] + t/z^zp], {t, termsOf[e]}]; gCl[res]];
gZserY[p_] := gCl[Association[Table[{0, j} -> Coefficient[p, z, j], {j, 0, WY}]]];
gExpNegL[Lp_] := Module[{X, pw, res},
   X = gCl[Association[Table[{d, d - 1} -> -hpIn[Lp, yvJ, d], {d, 1, DY}]]];
   res = <|{0, 0} -> 1|>; pw = <|{0, 0} -> 1|>;
   Do[pw = gCl[Map[#/j &, gMulY[pw, X]]]; res = gAdd[res, pw], {j, 1, DY}]; res];
zPartY[a_, m_] := Expand[Total[Table[Lookup[a, Key[{d, d + m}], 0], {d, 0, DY}]]];
compIdx = {3, 4, 5, 2, 1};
nsL = Select[Tuples[Range[0, NL], 4], Total[#] <= NL &];
JmdY = timed["Formula A: J^c(y) through degree " <> ToString[NL],
   Table[Expand[Total[Table[Igen[c, n, 0] Times @@ (yvJ^n), {n, nsL}]] /. h -> 2/z], {c, compNames}]];
JmtY = Module[{r = ConstantArray[0, 5]}, Do[r[[compIdx[[c]]]] = JmdY[[c]], {c, 5}]; r];
check["Formula A normalisation: J^0 = z + O(y^2), J^c = y_c + O(y^2) for the four twisted sectors, and " <>
   "every term y^n z^m has m >= 1 - |n| (the weight bound)",
  Expand[cutIn[JmdY[[5]], yvJ, 1] - z] === 0 &&
   AllTrue[Range[4], Expand[cutIn[JmdY[[#]], yvJ, 1] - yvJ[[#]]] === 0 &] &&
   AllTrue[Flatten[Table[Exponent[t, z] - 1 + Total[Exponent[t, yvJ]], {c, 5}, {t, termsOf[JmdY[[c]]]}]], # >= 0 &]];
JzG = toGy[#/z] & /@ JmtY;
gScale[a_, c_] := gCl[Map[c # &, a]];
hRec[al_, Js_List, dd_List, Ls_] := Module[{phi},
   phi = gAdd @@ Table[gScale[gMulY[gZserY[dd[[i]]], Js[[i]]], clSize[[i]] chi[[al, i]]/dims[[al]]], {i, 5}];
   gMulY[gMulY[gZserY[dFwd0], gExpNegL[Ls]], phi]];
hG = timed["h_alpha recomputed from Formula A (projection, Delta^{-1}, e^{-L/z}), five alpha",
   Table[hRec[al, JzG, dInvL, cutIn[LcY[sigmaB[[al]]], yvJ, NL]], {al, 5}]];
check["TEST (b) recovered: the recomputed h_alpha has no negative power of z and h_alpha(0) = 1, all five " <>
   "alpha (this is lem:JKcriterion (b), obtained here from the internally computed critical values)",
  AllTrue[Range[5], Length[Select[Keys[hG[[#]]], #[[2]] < #[[1]] &]] == 0 &] &&
   AllTrue[Range[5], Lookup[hG[[#]], Key[{0, 0}], 0] === 1 &]];
AyL = timed["A^(m) in the y coordinates, m = 0.." <> ToString[MZ] <> ", degree <= " <> ToString[NL],
   Table[toYc[al, m, NL], {al, 5}, {m, 0, MZ}]];
difR = Table[Expand[AyL[[al, m + 1]] - zPartY[hG[[al]], m]], {al, 5}, {m, 0, MZ}];
nzR = Table[nT[zPartY[hG[[al]], m]], {al, 5}, {m, 0, MZ}];
Print["    nonzero terms of h_alpha^(m) (rows alpha, columns m = 0..", MZ, "): ", istr[nzR]];
Do[check["A_sigma(alpha) = h_alpha for alpha = " <> ToString[al] <> " (beta = " <> sigmaB[[al]] <>
    "): ALL z-orders m = 0.." <> ToString[MZ] <> " agree exactly through y-degree " <> ToString[NL] <>
    " (" <> ToString[Total[nzR[[al]]]] <> " nonzero terms)", AllTrue[difR[[al]], # === 0 &]], {al, 5}];
check["A_sigma(alpha) = h_alpha: all five alpha, all z-orders 0.." <> ToString[MZ] <> ", every " <>
   "coefficient of y-degree <= " <> ToString[NL] <> " (" <> ToString[5 (MZ + 1) Binomial[NL + 4, 4]] <>
   " coefficients, " <> ToString[Total[nzR, 2]] <> " nonzero).  Hence phi_alpha = z Delta_0(z)^{-1} " <>
   "Phi_sigma(alpha) in that range, independently of any logarithm test",
  Flatten[difR] === ConstantArray[0, 5 (MZ + 1)]];
check["non-vacuity: the h_alpha^(m) are pairwise distinct in m for every alpha, and nonzero in every " <>
   "y-degree 1.." <> ToString[NL],
  AllTrue[Range[5], DuplicateFreeQ[Table[zPartY[hG[[#]], m], {m, 0, MZ}]] &] &&
   AllTrue[Range[5], Function[al, AllTrue[Range[1, NL], hpIn[zPartY[hG[[al]], 0], yvJ, #] =!= 0 &]]]];
check["CONTROL detected -- wrong sigma: using the L of another label in the recomputation breaks the " <>
   "comparison for every branch",
  AllTrue[Range[5], Function[al, Module[{lab = sigmaB[[Mod[al, 5] + 1]], hh},
     hh = hRec[al, JzG, dInvL, cutIn[LcY[lab], yvJ, NL]];
     Table[Expand[AyL[[al, m + 1]] - zPartY[hh, m]], {m, 0, MZ}] =!= ConstantArray[0, MZ + 1]]]]];
check["CONTROL detected -- wrong alpha in the projection: the character row of another alpha gives a " <>
   "different h",
  AllTrue[Range[5], Function[al, Module[{be = Mod[al, 5] + 1, hh},
     hh = hRec[be, JzG, dInvL, cutIn[LcY[sigmaB[[al]]], yvJ, NL]];
     Table[Expand[AyL[[al, m + 1]] - zPartY[hh, m]], {m, 0, MZ}] =!= ConstantArray[0, MZ + 1]]]]];
JpG = Module[{Jp = Table[Expand[Total[Table[Igen[c, n, 1] Times @@ (yvJ^n), {n, nsL}]] /. h -> 2/z],
     {c, compNames}], r = ConstantArray[0, 5]},
   Do[r[[compIdx[[c]]]] = Jp[[c]], {c, 5}]; toGy[#/z] & /@ r];
check["CONTROL detected -- Formula A perturbed (the shifted Pochhammer Igen[c,n,1] in J^OP) breaks the " <>
   "comparison for alpha = 1..4 (phi_5 does not see the perturbed components)",
  Count[Range[5], al_ /; Table[Expand[AyL[[al, m + 1]] -
       zPartY[hRec[al, JpG, dInvL, cutIn[LcY[sigmaB[[al]]], yvJ, NL]], m]], {m, 0, MZ}] =!=
     ConstantArray[0, MZ + 1]] >= 4];
check["CONTROL detected -- Delta^{-1} perturbed (gcoB[2,1] + 1/7 in Delta_2^{-1}) breaks the comparison " <>
   "for alpha = 1..4",
  Module[{dP = dInvL, hh, n = 0},
   dP[[3]] = expTruncH[-Sum[gcoB[2, k] z^k, {k, ZMX}] - z/7];
   Do[hh = hRec[al, JzG, dP, cutIn[LcY[sigmaB[[al]]], yvJ, NL]];
    If[Table[Expand[AyL[[al, m + 1]] - zPartY[hh, m]], {m, 0, MZ}] =!= ConstantArray[0, MZ + 1], n++], {al, 5}];
   n >= 4]];

(* ==========================================================================
   8. THE 1-JET IDENTITY AT THE ORBIFOLD POINT                (s2c-transport.wls Sec. 5)
   ========================================================================== *)
section["8. The 1-jet identity at the orbifold point, z^0..z^" <> ToString[WT - 1]];

NZ = WT - 1;
gcoP[i_, k_] := gcoB[i, k] + If[{i, k} === {2, 1}, 1/7, 0];
eData = {{1, {{0, 2}}}, {2, {{1, 2}}}, {4, {{1, 1}, {3, 1}}}, {4, {{1, 1}, {3, 1}}}, {4, {{1, 1}, {3, 1}}}};
gBern[i_, k_] := Total[(BernoulliB[k + 1, #[[1]]/eData[[i + 1, 1]]] #[[2]]) & /@ eData[[i + 1, 2]]]/((k + 1) k);
check["the Bernoulli coefficients gco[i,k] (verify-JKmirror.wls l. 281-283) = eq:Deltafinal (Bernoulli " <>
   "polynomials, E = C^2 restricted to the sectors) for i = 0..4, k = 1.." <> ToString[NZ + 2],
  AllTrue[Flatten[Table[gcoB[i, k] - gBern[i, k], {i, 0, 4}, {k, 1, NZ + 2}]], # === 0 &]];
zcut[e_, n_] := Sum[Coefficient[Expand[e], z, j] z^j, {j, 0, n}];
expZ[e_, n_] := Module[{r = 1, t = 1}, Do[t = zcut[Expand[t e/j], n]; r = r + t, {j, 1, n}]; r];
secG = {2, 3, 4, 1};
ratioF[gf_, i_, n_] := expZ[Sum[(gf[0, k] - gf[i, k]) z^k, {k, 1, n}], n];          (* Delta_0/Delta_i *)
rhsJet[ww_List, gf_, n_, mode_: "std"] := Table[zcut[Expand[ww[[c]] (
      Switch[mode, "one", 1, "swap", expZ[-Sum[(gf[0, k] - gf[secG[[c]], k]) z^k, {k, 1, n + 1}], n + 1],
       _, ratioF[gf, secG[[c]], n + 1]] - 1)/z], n], {c, 4}];
check["the graded exponential is exact: (Delta_0/Delta_c)(Delta_c/Delta_0) = 1 through z^" <>
   ToString[NZ + 1] <> " and Delta_0/Delta_c - 1 = O(z), c = 1..4",
  AllTrue[Range[4], zcut[Expand[ratioF[gcoB, #, NZ + 1] expZ[-Sum[(gcoB[0, k] - gcoB[#, k]) z^k,
        {k, 1, NZ + 1}], NZ + 1]], NZ + 1] === 1 && Coefficient[ratioF[gcoB, #, NZ + 1], z, 0] === 1 &]];
LJ = Table[Table[Table[Coefficient[Adat[[al]][{m, 1}], xv[[c]]], {c, 4}], {m, 0, NZ}], {al, 5}];
check["grad A_beta(0; z) is well defined: every A^(m)_1 is linear in tau (and the mirror Jacobian at " <>
   "tau = 0 is the identity, checked in Sec. 7, so the y- and tau-gradients at the origin agree)",
  AllTrue[Range[5], Function[al, AllTrue[Range[0, NZ], Function[m,
     Expand[Adat[[al]][{m, 1}] - Sum[LJ[[al, m + 1, c]] xv[[c]], {c, 4}]] === 0]]]]];
RJ = Table[Table[Coefficient[rhsJet[wAll[[al]], gcoB, NZ], z, m], {m, 0, NZ}], {al, 5}];
Print["    grad A_beta(0; z) from the recursion (components a, b, ab, -1), z^0..z^", Min[NZ, 4], ":"];
Do[Print["      alpha = ", al, " (beta = ", sigmaB[[al]], ", w = ", istr[wAll[[al]]], "):"];
  Do[Print["        z^", m, ": ", istr[LJ[[al, m + 1]]]], {m, 0, Min[NZ, 4]}], {al, 5}];
difJ = Table[Expand[LJ[[al, m + 1]] - RJ[[al, m + 1]]], {al, 5}, {m, 0, NZ}];
nzJ = Count[Flatten[LJ], Except[0]];
Do[check["1-JET IDENTITY, alpha = " <> ToString[al] <> " (beta = sigma(alpha) = " <> sigmaB[[al]] <>
    "): grad A_beta(0; z) = (1/z) sum_c w(alpha)_c (Delta_0(z)/Delta_c(z) - 1) e_c at ALL z-orders 0.." <>
    ToString[NZ] <> " (" <> ToString[4 (NZ + 1)] <> " rational numbers, " <>
    ToString[Count[Flatten[LJ[[al]]], Except[0]]] <> " nonzero)",
   AllTrue[difJ[[al]], # === ConstantArray[0, 4] &]], {al, 5}];
check["1-JET IDENTITY, all five branches together, z^0..z^" <> ToString[NZ] <> ": " <>
   ToString[20 (NZ + 1)] <> " rational numbers agree (" <> ToString[nzJ] <> " of them nonzero)",
  Flatten[difJ] === ConstantArray[0, 20 (NZ + 1)]];
difOf[tab_] := Table[Flatten[Table[Expand[LJ[[al, m + 1]] - tab[[al, m + 1]]], {m, 0, NZ}]], {al, 5}];
ctlP = difOf[Table[Table[Coefficient[rhsJet[wAll[[al]], gcoP, NZ], z, m], {m, 0, NZ}], {al, 5}]];
check["CONTROL detected -- Delta perturbed (gco[2,1] + 1/7, sector +-a): the identity breaks for exactly " <>
   "the branches with w(alpha)_a =/= 0 (alpha = 1..4; alpha = 5 has w_a = 0)",
  Count[ctlP, Except[ConstantArray[0, 4 (NZ + 1)]]] == Count[wAll[[All, 1]], Except[0]] == 4];
ctl1 = difOf[Table[Table[Coefficient[rhsJet[wAll[[al]], gcoB, NZ, "one"], z, m], {m, 0, NZ}], {al, 5}]];
check["CONTROL detected -- Delta_0/Delta_c -> 1: the prediction collapses to 0 and fails for every " <>
   "branch, so the identity is NOT vacuous (grad A_beta(0; z) =/= 0)",
  AllTrue[ctl1, # =!= ConstantArray[0, 4 (NZ + 1)] &]];
ctlS = difOf[Table[Table[Coefficient[rhsJet[wAll[[al]], gcoB, NZ, "swap"], z, m], {m, 0, NZ}], {al, 5}]];
check["CONTROL detected -- Delta_0 and Delta_c exchanged", AllTrue[ctlS, # =!= ConstantArray[0, 4 (NZ + 1)] &]];
misS = Table[If[al === be, 0, Boole[Flatten[Table[Expand[LJ[[al, m + 1]] - RJ[[be, m + 1]]], {m, 0, NZ}]] =!=
      ConstantArray[0, 4 (NZ + 1)]]], {al, 5}, {be, 5}];
check["CONTROL detected -- wrong sigma: all 20 off-diagonal pairs (alpha, alpha') disagree", Total[misS, 2] == 20];
check["CONTROL -- of the 120 bijections alpha -> branch exactly one matches all five 1-jets",
  Count[Permutations[Range[5]], p_ /; AllTrue[Range[5],
     Flatten[Table[Expand[LJ[[#, m + 1]] - RJ[[p[[#]], m + 1]]], {m, 0, NZ}]] === ConstantArray[0, 4 (NZ + 1)] &]] == 1];

(* ==========================================================================
   9. SPANNING: THE FIVE Phi_beta HAVE INDEPENDENT 1-JETS              (s2c-span.wls)
   ========================================================================== *)
section["9. Spanning: the five Phi_beta have independent 1-jets"];

Xm = Table[clSize[[i]] chi[[al, i]], {al, 5}, {i, Prepend[secIdx, 1]}];
W0j = Table[Prepend[wAll[[al]], 1], {al, 5}];
check["[1 | w(alpha)] = diag(1/d_alpha) . X with X_{alpha i} = |gamma_i| chi_alpha(gamma_i) (columns " <>
   "1_0, a, b, ab, -1), and X diag(1/|gamma_i|) X^T = |G| I (orthogonality), so det X =/= 0",
  W0j === Table[Xm[[al]]/dims[[al]], {al, 5}] &&
   Xm . DiagonalMatrix[1/clSize[[Prepend[secIdx, 1]]]] . Transpose[Xm] === nG IdentityMatrix[5]];
d0j = Det[W0j];
Print["    det[1 | w] = ", istr[d0j], " = det X / prod d_alpha = ", istr[Det[Xm]], "/", Times @@ dims];
check["det[1 | w] = " <> istr[d0j] <> " =/= 0 (the five branches are distinguished already at order 1/z)",
  d0j =!= 0];
check["CONTROL: two branches given the same w make the determinant vanish",
  Det[ReplacePart[W0j, 2 -> W0j[[1]]]] === 0];
gradA = Table[Sum[LJ[[al, m + 1, c]] z^m, {m, 0, NZ}], {al, 5}, {c, 4}];
Jet = Table[Prepend[Table[wAll[[al, c]]/z + gradA[[al, c]], {c, 4}], 1], {al, 5}];
dJdet = Expand[Det[Jet]];
cfJ = Table[Coefficient[dJdet, z, k], {k, -4, NZ}];
Print["    [z^k] det Jet, k = -4..", Min[NZ, 1], ": ", istr[Take[cfJ, Min[Length[cfJ], 6]]]];
check["det Jet(z) = z^-4 (det[1 | w] + O(z)) with [z^-4] det Jet = det[1 | w] = " <> istr[d0j] <>
   " =/= 0: the five 1-jets (Phi(0), d_cPhi(0)) = (1, w_c/z + grad A(0;z)_c) are LINEARLY INDEPENDENT " <>
   "over Q((z)), so the five Phi_beta SPAN the 5-dimensional solution space and every solution of the " <>
   "QDE in Q((z))[[tau]] is a Q((z))-combination of them",
  cfJ[[1]] === d0j && cfJ[[1]] =!= 0 && Exponent[dJdet z^4, z, Min] >= 0];
check["non-vacuity: the corrections grad A(0; z) are nonzero (the jets are NOT just w/z): " <>
   ToString[Count[Flatten[LJ], Except[0]]] <> " of the " <> ToString[20 (NZ + 1)] <> " coefficients are " <>
   "nonzero, and det Jet has " <> ToString[Count[cfJ, Except[0]]] <> " nonzero coefficients in z^-4..z^" <>
   ToString[NZ], Count[Flatten[LJ], Except[0]] > 10 && Count[cfJ, Except[0]] > 1];
check["CONTROL: replacing the 1-jet of branch 2 by that of branch 1 makes det Jet vanish identically",
  Expand[Det[ReplacePart[Jet, 2 -> Jet[[1]]]]] === 0];

(* ========================================================================== *)
section["10. Summary"];
Print["  PROVED here: the eikonal identity for ALL y (Sec. 1, closed form + remainder mod Q);"];
Print["               uniqueness of the transport recursion at every degree and z-order (rank N = 4);"];
Print["               spanning of the five Phi_beta (character orthogonality)."];
Print["  VERIFIED here (exact, in the stated ranges): the eikonal in x to degree ", N2B, "; the QDE jets"];
Print["               in tau to degree ", DC, " (WDVV, potentiality, the ray test, Formula A at degree ", NJ, ");"];
Print["               L_beta(tau) = L_c(y(tau)) to degree ", NX, " with sigma = ", istr[sigmaB], ";"];
Print["               the transport at all ", nStep, " steps m + d <= ", WT, " (", 6 nStep 5,
  " compatibility conditions);"];
Print["               A_sigma(alpha) = h_alpha at z^0..z^", MZ, " to y-degree ", NL, ";"];
Print["               THE 1-JET IDENTITY at z^0..z^", NZ, "."];
Print["  REMAINS (STEP 3): the 1-jet identity at ALL z-orders,"];
Print["     grad A_sigma(alpha)(0; z) = (1/z) sum_c (|gamma_c| chi_alpha(gamma_c)/d_alpha) (Delta_0/Delta_c - 1) e_c,"];
Print["     which (with Secs. 5, 6, 9) gives Theorem A in all degrees."];
finish[];
