#!/usr/bin/env wolframscript
(* hg-curve3.wls -- C5b by route (A): the canonical calibration of the curve block as the specialisation of the A_1
   resolution with the generic torus (user, 23 Oct 2026: "the R-matrix of Brini-Cavalieri-Ross in type A1, specialised to
   the fibrewise action").  Y = Tot O(-2) -> P^1 = the resolution of C^2/Z_2, torus weights (a, b) on C^2, so that the
   fixed points are p_1 (tangent weights b - a, 2a) and p_2 (a - b, 2b); the curve block of Z at LR_C is the case a = b = nu
   (the base C fixed pointwise, the fibre of weight 2 nu).  By homogeneity a = 1 throughout (a, b, z of degree 1).
     J  the equivariant quantum product of Y from the toric I-function (Givental's mirror theorem for toric varieties,
        equivariant, semi-projective Y): J|_{p_1} = e^{(b-a) tau/z} 2F1(-2a/z, -(a+b)/z; 1+(b-a)/z; Q),
        J|_{p_2} = 2F1(-2b/z, -(a+b)/z; 1-(b-a)/z; Q) after the mirror map Q = 4y/(1+sqrt(1-4y))^2 and the unit shift; both
        satisfy the scalar QDE z d_tau^2 J = c0 J/z + ct d_tau J with F_1 * F_1 = c0 1 + ct F_1,
        c0 = 2b(a+b) Q/(1-Q), ct = (b-a) - 2(a+b) Q/(1-Q) (F_1 the fibre class, F_1 . E = 1); the equivariant metric
        eta(1,1) = 1/(2ab), eta(1,F_1) = 1/(2a), eta(F_1,F_1) = (b-a)/(2a) (localisation); at a = b this is the curve block
        of hg-lrc L1, L2 (A = 4 nu^2 Q/(1-Q), B = -4 nu Q/(1-Q), eta(1_C,1_C) = 1/(2 nu^2), eta(1_C,omega_C) = 1/(2 nu)).
     R  the canonical calibration R^{A1}(Q; a, b) from the flatness recursion in the orthonormal idempotent frame with
        Givental's normalisation at the isolated fixed points, R(Q -> 0) = diag(D_(weights of p)), D_(w1,w2) =
        exp(-S(w1/z) - S(w2/z)) (Givental, Thm 9.1; the type-D Prop. 6.8 for the arm points); the discriminant
        Y^2 = (b-a)^2 (1-Q)^2 + 4(a+b)^2 Q is rationalised by Q = s(4 sig^2 s - 2 eps^2 s - 4 eps sig)/(4 sig^2 - eps^2 s^2),
        eps = b - a, sig = a + b (Q = s^2 at a = b), so every entry is rational in s and the diagonal integrals are
        elementary.  Checks: the recursion, the initial values, unitarity R(-z)^T R(z) = 1, no residues at the caustic
        on the integration path (the integrals are single-valued near Q = 0).
     L  the specialisation b -> a at fixed s (fixed Q != 0): legitimate because the invariants of Y are integrals over the
        compact M-bar(P^1, d), polynomial in (a, b), so the CohFT and (Teleman) its R specialise; R_C := lim R^{A1}.
        Then rho^ (the thimble calibration of hg-curve2, R_C up to a constant diagonal) divided by R_C is a constant
        diagonal C with log C odd, and the claim of C5b is log C = S(hbar) = sum_j B_2j w^(2j-1)/(2j(2j-1)), w = z/(2 nu).
   Controls: Givental's weights at the two points swapped between the points (the odd part is not S); the initial values
   dropped (R(0) = 1: not S); the metric with eta(1,1) = 0 (R not unitary / the ratio not constant).
   Run:  bash scripts/run-wl-tc.sh 1200 work/hg/scripts/hg-curve3.wls [NN] > work/hg/logs/hg-curve3.log 2>&1   (NN = 5) *)

Get[FileNameJoin[{DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "hg-lib.wl"}]];
Print["hg-curve3.wls   ", DateString[]];
NN = If[Length[$ScriptCommandLine] >= 2, ToExpression[$ScriptCommandLine[[2]]], 5];
Print["  order z^", NN];
isZ[e_] := isZero[e];
zeroM[m_] := And @@ Flatten[Map[isZ, m, {2}]];
ser[e_, v_, n_] := Normal[Series[e, {v, 0, n}]];

(* ============================== J: the A_1 resolution with the generic torus ============================== *)
section["J  the equivariant quantum product of O(-2) -> P^1 from the toric I-function"];
a = 1;   (* homogeneity *)
cd[d_] := (2 d - 1)!/(d!)^2;
MM = 8;
Id1[d_] := Product[2 a - k z, {k, 0, 2 d - 1}]/Product[(b - a + k z) (k z), {k, 1, d}];
Id2[d_] := Product[2 b - k z, {k, 0, 2 d - 1}]/Product[(k z) (a - b + k z), {k, 1, d}];
I1 = Sum[y^d Id1[d], {d, 0, MM}]; I2 = Sum[y^d Id2[d], {d, 0, MM}];
(* the 1/z term is -(sum_d c_d y^d) E, E = 2b - 2F_1: the mirror map tau = t + 2 sum c_d y^d, the unit shift tau_0 = -2b sum c_d y^d *)
chk["J1a the 1/z coefficients of the I-function at the two points are -2a c_d and -2b c_d (the class -c_d E, E|_{p} = 2a, 2b)",
  isZ[ser[Coefficient[Series[I1, {z, Infinity, 1}] // Normal, z, -1] + 2 a Sum[cd[d] y^d, {d, 1, MM}], y, MM]] &&
  isZ[ser[Coefficient[Series[I2, {z, Infinity, 1}] // Normal, z, -1] + 2 b Sum[cd[d] y^d, {d, 1, MM}], y, MM]]];
chk["J1b sum_d c_d y^d = log(1 + Q) with Q = 4y/(1 + sqrt(1 - 4y))^2, i.e. y = Q/(1 + Q)^2 (series to y^" <> ToString[MM] <> ")",
  isZ[ser[Sum[cd[d] y^d, {d, 1, MM}] - Log[1 + 4 y/(1 + Sqrt[1 - 4 y])^2], y, MM]]];
ySub = Q/(1 + Q)^2;
J1red = ser[(1 + Q)^(2 a/z) (I1 /. y -> ySub), Q, MM];     (* J|_{p_1} without e^{(b-a) tau/z}: unit shift (1+Q)^{2b/z} times e^{-2(b-a) sum/z} *)
J2red = ser[(1 + Q)^(2 b/z) (I2 /. y -> ySub), Q, MM];
H1 = Hypergeometric2F1[-2 a/z, -(a + b)/z, 1 + (b - a)/z, Q];
H2 = Hypergeometric2F1[-2 b/z, -(a + b)/z, 1 - (b - a)/z, Q];
chk["J2 after the mirror map and the unit shift, J|_{p_1} = e^{(b-a)tau/z} 2F1(-2a/z, -(a+b)/z; 1+(b-a)/z; Q) and J|_{p_2} = 2F1(-2b/z, -(a+b)/z; 1-(b-a)/z; Q) (series to Q^" <> ToString[MM] <> ")",
  isZ[ser[J1red - H1, Q, MM]] && isZ[ser[J2red - H2, Q, MM]]];
c0 = 2 b (a + b) Q/(1 - Q); ct = (b - a) - 2 (a + b) Q/(1 - Q);
DQ[f_] := Q D[f, Q];
qde[f_] := DQ[DQ[f]] - (c0/z^2) f - (ct/z) DQ[f];
chk["J3 both components solve the scalar QDE D^2 J = (c0/z^2) J + (ct/z) D J, D = Q d/dQ, with c0 = 2b(a+b)Q/(1-Q), ct = (b-a) - 2(a+b)Q/(1-Q) (series to Q^12; J|_{p_1} with its factor Q^{(b-a)/z})",
  isZ[ser[qde[Q^((b - a)/z) H1]/Q^((b - a)/z), Q, 12]] && isZ[ser[qde[H2], Q, 12]]];
eta = {{1/(2 a b), 1/(2 a)}, {1/(2 a), (b - a)/(2 a)}};
chk["J4 the Frobenius property eta(F*F, 1) = eta(F, F) holds: ct = (b-a) - c0/b with the localisation metric",
  isZ[c0 eta[[1, 1]] + ct eta[[1, 2]] - eta[[2, 2]]]];
chk["J5 at a = b = nu: c0 = 4 nu^2 Q/(1-Q), ct = -4 nu Q/(1-Q) (hg-lrc L1), eta = the curve-block metric of hg-lrc L2",
  isZ[(c0 /. b -> a) - 4 a^2 Q/(1 - Q)] && isZ[(ct /. b -> a) + 4 a Q/(1 - Q)] && zeroM[(eta /. b -> a) - {{1/(2 a^2), 1/(2 a)}, {1/(2 a), 0}}]];
ctrl["with c0 doubled the component J|_{p_2} fails the QDE", ! isZ[ser[(DQ[DQ[H2]] - (2 c0/z^2) H2 - (ct/z) DQ[H2]), Q, 6]]];

(* ============================== R: the canonical calibration with Givental's normalisation ============================== *)
section["R  the recursion with the normalisation R(Q -> 0) = diag(D_(weights)) at the isolated fixed points"];
b = be^2;        (* b = be^2 so that sqrt(a b) = be is rational; a = 1 *)
eps = b - a; sig = a + b; sab = be;
Qs = s (4 sig^2 s - 2 eps^2 s - 4 eps sig)/(4 sig^2 - eps^2 s^2);
Ys = Together[eps + (2 sig/s) Qs];
chk["R1a the parametrisation rationalises the discriminant: Y^2 = eps^2 (1-Q)^2 + 4 sig^2 Q, and Q = s^2, Y = 2 sig s at b = a",
  isZ[Ys^2 - (eps^2 (1 - Qs)^2 + 4 sig^2 Qs)] && isZ[(Qs /. be -> 1) - s^2] && isZ[(Ys /. be -> 1) - 4 s]];
c0s = c0 /. Q -> Qs; cts = ct /. Q -> Qs;
lamP = Together[(cts + Ys/(1 - Qs))/2]; lamM = Together[(cts - Ys/(1 - Qs))/2];
chk["R1b lambda_+- = (ct +- Y/(1-Q))/2 are the eigenvalues of F_1 *: lambda_+ + lambda_- = ct, lambda_+ lambda_- = -c0",
  isZ[lamP + lamM - cts] && isZ[lamP lamM + c0s]];
chk["R1c at s = 0 (Q = 0): lambda_+ = 0 = F_1|_{p_2}, lambda_- = b - a = F_1|_{p_1}: the labels + <-> p_2 (weights a-b, 2b), - <-> p_1 (weights b-a, 2a)",
  isZ[lamP /. s -> 0] && isZ[(lamM /. s -> 0) - eps]];
chk["R1d at b = a: lambda_+ = 2 s/(1+s), lambda_- = -2 s/(1-s) (hg-lrc L2 with nu = 1)",
  isZ[(lamP /. be -> 1) - 2 s/(1 + s)] && isZ[(lamM /. be -> 1) + 2 s/(1 - s)]];
mult[{x_, yy_}, {x2_, y2_}] := Together[{x x2 + yy y2 c0s, x y2 + x2 yy + yy y2 cts}];     (* (x + yy F) * (x2 + y2 F) *)
PP = Together[{-lamM, 1}/(lamP - lamM)]; PM = Together[{-lamP, 1}/(lamM - lamP)];
etaS = eta;
pair[u_, v_] := Together[u . etaS . v];
chk["R2a P_+- are orthogonal idempotents (P*P = P, P_+ * P_- = 0, P_+ + P_- = 1), F_1 * P_+- = lambda_+- P_+-",
  zeroM[{mult[PP, PP] - PP, mult[PM, PM] - PM, mult[PP, PM], PP + PM - {1, 0}, mult[{0, 1}, PP] - lamP PP, mult[{0, 1}, PM] - lamM PM}]];
nP = pair[PP, PP]; nM = pair[PM, PM];
kap = Together[I (1 - Qs)/(2 sab Ys)];
chk["R2b eta(P_+,P_+) eta(P_-,P_-) = -(1-Q)^2/(4 a b Y^2): the product of the norms is a square, kappa = i(1-Q)/(2 sqrt(ab) Y), and at b = a kappa = i(1-s^2)/(8 s) (the branch of hg-curve2)",
  isZ[nP nM - kap^2] && isZ[(kap /. be -> 1) - I (1 - s^2)/(8 s)]];
chk["R2c eta(P_+,P_-) = 0 and at s = 0 the norms are 1/e(T_p): eta(P_+,P_+)|_0 = 1/((a-b) 2b), eta(P_-,P_-)|_0 = 1/((b-a) 2a)",
  isZ[pair[PP, PM]] && isZ[(nP /. s -> 0) - 1/((a - b) 2 b)] && isZ[(nM /. s -> 0) - 1/((b - a) 2 a)]];
dQs = D[Qs, s];
dtau[f_] := Together[(Qs/dQs) D[f, s]];                          (* d/dtau = Q d/dQ = (Q/Q'(s)) d/ds *)
(* the connection in the orthonormal frame e~_i = P_i/sqrt(n_i): Gam_ij = eta(e~_i, d e~_j) = eta(P_i, d P_j)/kappa for i != j, 0 on the diagonal *)
Gam = {{0, Together[pair[PP, dtau[PM]]/kap]}, {Together[pair[PM, dtau[PP]]/kap], 0}};
chk["R2d Psi^-1 d_tau Psi is antisymmetric (Gam_21 = -Gam_12) and vanishes at Q = 0", isZ[Gam[[1, 2]] + Gam[[2, 1]]] && isZ[Gam[[1, 2]] /. s -> 0]];
dU = {lamP, lamM};
(* Givental's normalisation: + <-> p_2 with weights (a - b, 2b), - <-> p_1 with weights (b - a, 2a) *)
Dser[ws_] := ser[Exp[-Sum[Sfun[w0/z, Ceiling[NN/2] + 1], {w0, ws}]], z, NN];
DP = Dser[{a - b, 2 b}]; DM = Dser[{b - a, 2 a}];
Print["  D_+ (p_2) = ", DP]; Print["  D_- (p_1) = ", DM];
(* int_0^s g (Q'/Q) ds': antiderivative difference (the integrands are rational in s, regular at s = 0) *)
int0[g_] := Module[{F, g2 = Together[g dQs/Qs]}, F = Integrate[g2, s]; Together[F - (F /. s -> 0)]];
recIC[Gm_, dUl_, N_, dPl_, dMl_] := Module[{Rk = {IdentityMatrix[2]}, rhs, new, i, j, k, dser = {dPl, dMl}},
   Do[rhs = Together[Gm . Rk[[k + 1]] + Map[dtau, Rk[[k + 1]], {2}]];
      new = Table[If[i == j, 0, Together[rhs[[i, j]]/(dUl[[i]] - dUl[[j]])]], {i, 2}, {j, 2}];
      Do[new[[i, i]] = Together[Coefficient[dser[[i]], z, k + 1] - int0[Sum[If[j != i, Gm[[i, j]] new[[j, i]], 0], {j, 2}]]], {i, 2}];
      AppendTo[Rk, new];
      Print["    order ", k + 1, " done [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"], {k, 0, N - 1}];
   Sum[z^k Rk[[k + 1]], {k, 0, N}]];
RA1 = recIC[Gam, dU, NN, DP, DM];
(* the consistency checks R3a, R3c, R3d on R^{A1} are symbolic in (s, be) up to order 4; beyond that (expression size) they are
   evaluated exactly at rational sample points (be, s) = (3/2, 1/7), (5/3, 2/9): exact arithmetic, an identity test at two points *)
symb = (NN <= 4);
pts = {{be -> 3/2, s -> 1/7}, {be -> 5/3, s -> 2/9}};
atPts[e_] := And @@ Table[And @@ Flatten[Map[isZ, e /. p, {2}]], {p, pts}];
how = If[symb, " (symbolic in s, be)", " (exactly at the sample points (be, s) = (3/2, 1/7), (5/3, 2/9))"];
resR = If[symb, Map[ser[Together[#], z, NN] &, z (Gam . RA1 + Map[dtau, RA1, {2}]) - (DiagonalMatrix[dU] . RA1 - RA1 . DiagonalMatrix[dU]), {2}],
   Map[ser[#, z, NN] &, z (Gam . RA1 + Map[dtau, RA1, {2}]) - (DiagonalMatrix[dU] . RA1 - RA1 . DiagonalMatrix[dU]), {2}]];
chk["R3a R^{A1} solves [dU, R] = z (Gam R + d_tau R) through order z^" <> ToString[NN] <> " and starts with the identity" <> how,
  If[symb, zeroM[resR], atPts[resR]] && zeroM[Map[Coefficient[#, z, 0] &, RA1, {2}] - IdentityMatrix[2]]];
chk["R3b the initial values: R^{A1}(s = 0) = diag(D_(a-b,2b), D_(b-a,2a)) through order z^" <> ToString[NN],
  zeroM[Map[ser[#, z, NN] &, (RA1 /. s -> 0) - DiagonalMatrix[{DP, DM}], {2}]]];
uniA1 = Map[ser[#, z, NN] &, Transpose[RA1 /. z -> -z] . RA1, {2}];
chk["R3c unitarity R^{A1}(-z)^T R^{A1}(z) = 1 through order z^" <> ToString[NN] <> " (Givental's R is symplectic; the D's are odd exponentials)" <> how,
  If[symb, zeroM[Map[Together, uniA1 - IdentityMatrix[2], {2}]], atPts[uniA1 - IdentityMatrix[2]]]];
(* the caustic on the way: Y(s) = 0 at s_c; the diagonal integrands must have no residue there (single-valued antiderivatives) *)
scRoots = s /. Solve[Numerator[Together[Ys]] == 0, s];
residOK = If[symb,
   And @@ Map[isZ, Flatten[Table[Module[{g = Together[Sum[If[j != i, Gam[[i, j]] Coefficient[RA1, z, k][[j, i]], 0], {j, 2}] dQs/Qs]}, Table[Residue[g, {s, r}], {r, scRoots}]], {k, 1, NN}, {i, 2}]]],
   And @@ Flatten[Table[Module[{g = Together[(Sum[If[j != i, Gam[[i, j]] Coefficient[RA1, z, k][[j, i]], 0], {j, 2}] dQs/Qs) /. be -> 3/2]}, Table[isZ[Residue[g, {s, r}]], {r, scRoots /. be -> 3/2}]], {k, 1, NN}, {i, 2}]]];
chk["R3d the diagonal integrands have zero residue at both caustic points Y = 0 for every order (no log branch on the path)" <> If[symb, how, " (exactly at be = 3/2)"], residOK];
Print["  R^{A1} at order z: ", Map[Coefficient[#, z, 1] &, RA1, {2}] // Simplify];

(* ============================== L: the specialisation b -> a and the comparison with the thimble side ============================== *)
section["L  the limit b -> a at fixed Q = s^2, and rho^ / R_C"];
RC = Map[Together[Normal[Series[#, {be, 1, 0}]]] &, RA1, {2}];      (* the limit be -> 1 (b -> a = 1), termwise in z *)
Print["  R_C at order z: ", Map[Coefficient[#, z, 1] &, RC, {2}] // Simplify];
chk["L1a the limit exists at every order (no pole in be - 1) and R_C starts with the identity",
  FreeQ[RC, be] && zeroM[Map[Coefficient[#, z, 0] &, RC, {2}] - IdentityMatrix[2]]];
(* R_C must solve the curve-block recursion at nu = 1 (the limit of the equation) *)
lamPc = 2 s/(1 + s); lamMc = -2 s/(1 - s); Gamc = Map[Together[Normal[Series[#, {be, 1, 0}]]] &, Gam, {2}];
dtc[f_] := Together[(s/2) D[f, s]];
resC = Map[ser[Together[#], z, NN] &, z (Gamc . RC + Map[dtc, RC, {2}]) - (DiagonalMatrix[{lamPc, lamMc}] . RC - RC . DiagonalMatrix[{lamPc, lamMc}]), {2}];
chk["L1b R_C solves the curve-block recursion (nu = 1) through order z^" <> ToString[NN], zeroM[resC]];
uniC = Map[ser[Together[#], z, NN] &, Transpose[RC /. z -> -z] . RC, {2}];
chk["L1c R_C(-z)^T R_C(z) = 1", zeroM[uniC - IdentityMatrix[2]]];
(* the thimble side of hg-curve2: rho^ = 1 + O(w), w = z/(2 nu); here nu = 1, w = z/2 *)
rhoFile = FileNameJoin[{hgOut, "hg-curve2-rho.m"}];
If[! FileExistsQ[rhoFile], Print["FAIL  ", rhoFile, " missing (run hg-curve2.wls first)"]; Exit[2]];
rhoData = Get[rhoFile];
rhoHat = ("rhoHat" /. rhoData) /. {nu -> 1, w -> z/2};
NNrho = "NN" /. rhoData;
Print["  rho^ of hg-curve2 loaded (order w^", NNrho, "); sha256 ", IntegerString[FileHash[rhoFile, "SHA256"], 16, 64]];
NNc = Min[NN, NNrho];
Cr = Map[ser[Together[#], z, NNc] &, Inverse[RC] . rhoHat, {2}];
Print["  rho^ / R_C = ", Simplify[Cr]];
chk["L2a rho^ R_C^-1 ... the ratio R_C^-1 rho^ is diagonal and independent of s through order z^" <> ToString[NNc] <> " (the two calibrations differ by a constant diagonal, as uniqueness requires)",
  And @@ Table[isZ[Coefficient[Cr[[1, 2]], z, k]] && isZ[Coefficient[Cr[[2, 1]], z, k]] && FreeQ[Simplify[Coefficient[Cr[[1, 1]], z, k]], s] && FreeQ[Simplify[Coefficient[Cr[[2, 2]], z, k]], s], {k, 0, NNc}]];
logC = {ser[Log[Cr[[1, 1]]], z, NNc], ser[Log[Cr[[2, 2]]], z, NNc]} // Simplify;
Print["  log C_+ = ", logC[[1]]]; Print["  log C_- = ", logC[[2]]];
Sw = Sfun[2/z, Ceiling[NNc/2] + 1];                                 (* S(hbar), hbar = 2 nu/z = 2/z *)
Print["  S(hbar) = ", ser[Sw, z, NNc]];
chk["L2b log C_+ = log C_- = S(hbar) through order z^" <> ToString[NNc] <> ": the thimble calibration is e^{S(hbar)} times the canonical one, h_+ = h_- = S(hbar) (C5b)",
  isZ[ser[logC[[1]] - Sw, z, NNc]] && isZ[ser[logC[[2]] - Sw, z, NNc]]];
chk["L2c log C is odd in z (its even part vanishes)", isZ[ser[logC[[1]] + (logC[[1]] /. z -> -z), z, NNc]] && isZ[ser[logC[[2]] + (logC[[2]] /. z -> -z), z, NNc]]];
ctrl["Givental's weights of the two points swapped (D_+ <-> D_-): the odd part of log C is no longer S(hbar) at order z",
  Module[{Rw, RCw, Crw},
    Rw = recIC[Gam, dU, 1, DM, DP]; RCw = Map[Together[Normal[Series[#, {be, 1, 0}]]] &, Rw, {2}];
    Crw = Map[ser[Together[#], z, 1] &, Inverse[RCw] . rhoHat, {2}];
    ! isZ[ser[Log[Crw[[1, 1]]] - Sw, z, 1]]]];
ctrl["the initial values dropped (R(0) = 1): the ratio is a constant diagonal but its log is not S(hbar) at order z",
  Module[{R1, RC1, Cr1},
    R1 = recIC[Gam, dU, 1, 1, 1]; RC1 = Map[Together[Normal[Series[#, {be, 1, 0}]]] &, R1, {2}];
    Cr1 = Map[ser[Together[#], z, 1] &, Inverse[RC1] . rhoHat, {2}];
    FreeQ[Simplify[Coefficient[Cr1[[1, 1]], z, 1]], s] && ! isZ[ser[Log[Cr1[[1, 1]]] - Sw, z, 1]]]];
Export[FileNameJoin[{hgOut, "hg-curve3-RC.m"}], {"NN" -> NN, "RA1" -> RA1, "RC" -> RC, "logC" -> logC, "note" -> "a = 1, b = be^2; Q = Qs(s, be); R_C = limit be -> 1"}];
Print["  written ", FileNameJoin[{hgOut, "hg-curve3-RC.m"}]];

finish["hg-curve3"];
