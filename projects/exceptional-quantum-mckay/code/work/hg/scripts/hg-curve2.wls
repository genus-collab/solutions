#!/usr/bin/env wolframscript
(* hg-curve2.wls -- C5b, the curve block of LR_C: the thimble side in Givental's frame, the P^1 calibration, and the literal
   reading of TypeDCRC prop:curve_block ("R_C = R_P1 D_(2 nu - 2 omega_C)").  Group-independent; exact in s = sqrt(Q), nu.
   Conventions.  Flat frame (1_C, omega_C), flat coordinates (t^0, t = log Q); omega_C * omega_C = A 1_C + B omega_C with
   A = 4 nu^2 Q/(1-Q), B = -4 nu Q/(1-Q) (hg-lrc L1); metric eta(1_C,1_C) = 1/(2 nu^2), eta(1_C,omega_C) = 1/(2 nu),
   eta(omega_C,omega_C) = 0 (hg-lrc L2, the fixed-locus file).  A twisted period f (a thimble integral, a component of J) obeys
   z (Q d/dQ)^2 f = A f/z + B (Q d/dQ) f (hg-curve S1); its gradient covector v = (d_{t^0} f, d_t f) = (f/z, Q d/dQ f) obeys
   z d_t v = M v, M = {{0, 1}, {A, B}}.  The formal solutions are Psi R e^{U/z}: Psi_{c i} = eta(e~_i, e_c) the normalised
   idempotents e~_i as covectors (eigencovectors of M, M Psi = Psi diag(d_t u_i)), U = diag(u_+-), u_+- = 4 nu log(1 +- s),
   R = 1 + O(z) in the orthonormal frame, unique up to a constant diagonal series (the ambiguity exp(h_i(z)), odd for a
   symplectic R: TypeDCRC (6.4)).  hbar = 2 nu/z; the expansion variable is w = 1/hbar = z/(2 nu).
     T  the thimble side: the two saddle expansions of the Euler integral (hg-curve S3, here to order hbar^-NN), as the
        columns of Phi^thim; R^thim := Psi^-1 Phi^thim e^{-U/z} = hbar^{1/2} rho(w): rho_0 a constant diagonal (T4), rho^
        := rho rho_0^-1 = 1 + O(w) solves the covector equation (T3) and is unitary up to a constant diagonal,
        rho^(-w)^T rho^(w) = const (T5).  By uniqueness, rho^ = R_C C(w) with R_C the canonical calibration of Z on the
        curve block and C a constant diagonal series: the odd part of log C is the scalar h_+- of the comparison, the
        quantity C5b must show to be S(hbar).  The off-diagonal entries of rho^ at order w are forced (no freedom).
     P  the P^1 side: the calibration R_P1 of non-equivariant P^1 (H*H = q, eta(1,H) = 1, u_+- = +-2 sqrt q) from the
        flatness recursion with the homogeneity gauge (no integration constants), checked against the Bessel asymptotics
        of I_0, K_0 (P3): R_P1 is the series in z/sqrt q of the modified Bessel functions.
     L  the literal reading of prop:curve_block: the canonical coordinates force sqrt q = 2 nu artanh(s) (u_+ - u_- =
        8 nu artanh s = 4 sqrt q), so R_P1 is a series in w/artanh(s), transcendental in s at every order, while rho^ is
        algebraic in s (a Laplace expansion of an Euler integral): the forced off-diagonal entry at order w differs for
        both orderings D R_P1 and R_P1 D (L1, L2).  The literal reading is excluded; the canonical R_C must be built from
        the Coates-Givental operator by a Birkhoff factorisation (the next step), not by evaluating R_P1 at the mirror point.
   Controls: the metric with eta(1_C,1_C) = 0 (T4 fails: the leading term depends on s); a Laplace coefficient perturbed
   (T3 fails); a Bessel coefficient perturbed (P3 fails); the recursion with a nonzero integration constant (P3 fails).
   Run:  bash scripts/run-wl-tc.sh 1200 work/hg/scripts/hg-curve2.wls [NN] > work/hg/logs/hg-curve2.log 2>&1   (NN = 5; order 6 takes 884 s)  *)

Get[FileNameJoin[{DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "hg-lib.wl"}]];
Print["hg-curve2.wls   ", DateString[]];
NN = If[Length[$ScriptCommandLine] >= 2, ToExpression[$ScriptCommandLine[[2]]], 5];
Print["  order: hbar^-", NN, "  (w = 1/hbar = z/(2 nu))"];
asm = {0 < s < 1, nu > 0};
simp[e_] := Simplify[e, asm];
AA = 4 nu^2 Q/(1 - Q); BB = -4 nu Q/(1 - Q);
AAs = AA /. Q -> s^2; BBs = BB /. Q -> s^2;
dt[g_] := (s/2) D[g, s];                                   (* d/dt = Q d/dQ = (s/2) d/ds *)
ser[e_, n_: NN] := Normal[Series[e, {w, 0, n}]];           (* truncation in w *)
serM[m_, n_: NN] := Map[ser[#, n] &, m, {2}];
coef[e_, k_] := Coefficient[ser[e], w, k];
coefM[m_, k_] := Map[Coefficient[#, w, k] &, m, {2}];
constQ[e_] := FreeQ[simp[Together[e]], s];                 (* independent of s *)
zeroM[m_] := And @@ Flatten[Map[isZero[simp[#]] &, m, {2}]];

(* ============================== T: the thimble side ============================== *)
section["T  the thimble expansions as the columns of a formal solution; R^thim in the orthonormal frame"];
phi = -Log[u] - Log[1 - u] + Log[1 - (1 - s^2) u];
laplace[us_] := Module[{al, g, ph, sr, tt, cf, rs, tmax = 6 NN},
   al = -simp[D[phi, {u, 2}] /. u -> us];
   ph = Normal[Series[phi /. u -> us + tt, {tt, 0, tmax}]] - (phi /. u -> us) + al tt^2/2;
   g = Normal[Series[1/((us + tt) (1 - us - tt)), {tt, 0, tmax}]];
   sr = Normal[Series[Exp[h ph] g, {tt, 0, tmax}]];
   cf = CoefficientList[sr, tt];
   rs = Sum[If[EvenQ[j], cf[[j + 1]] (j - 1)!!/(h al)^(j/2), 0], {j, 0, tmax}];
   rs = Normal[Series[Simplify[rs], {h, Infinity, NN}]];
   {al, Table[simp[Coefficient[rs, h, -k]], {k, 0, NN}]}];
Print["  Laplace expansions to order hbar^-", NN, " ..."];
{alP, cP} = laplace[1/(1 + s)]; {alM, cM} = laplace[1/(1 - s)];
Print["  done [t = ", Round[AbsoluteTime[] - T0, 0.1], " s];  c_0 = ", cP[[1]], ", ", cM[[1]], ";  c_1 = ", cP[[2]], ", ", cM[[2]]];
chk["T1 c_0 = (1 + s)^2/s and -(1 - s)^2/s; alpha = -phi'' = -2(1 + s)^2/s at u = 1/(1 + s) and +2(1 - s)^2/s at u = 1/(1 - s) (hg-curve S2d, S3a)",
  isZero[cP[[1]] - (1 + s)^2/s] && isZero[cM[[1]] + (1 - s)^2/s] && isZero[alP + 2 (1 + s)^2/s] && isZero[alM - 2 (1 - s)^2/s]];
(* the scalar WKB residual, as in hg-curve S3b (window hbar^-NN tests c_0..c_(NN-1)) *)
wkbRes[phis_, als_, cs_] := Module[{f, r},
   f = Exp[h phis] h^(-1/2) als^(-1/2) Sum[cs[[k + 1]] h^(-k), {k, 0, NN}];
   r = simp[((z^2 dt[dt[f]] - z BBs dt[f] - AAs f) /. z -> 2 nu/h)/(Exp[h phis] h^(-1/2) als^(-1/2))];
   Collect[Normal[Series[r, {h, Infinity, NN}]], h, simp]];
chk["T2 both scalar expansions solve the curve-block equation through order hbar^-" <> ToString[NN] <> " (hg-curve S3b, S3c at this order)",
  wkbRes[2 Log[1 + s], alP, cP] === 0 && wkbRes[2 Log[1 - s], alM, cM] === 0];

(* the frame: idempotents of omega_C * (vectors in (1_C, omega_C)), the metric, the normalised idempotents as covectors *)
lamP = 2 nu s/(1 + s); lamM = -2 nu s/(1 - s);
eta = {{1/(2 nu^2), 1/(2 nu)}, {1/(2 nu), 0}};
Mw = {{0, AAs}, {1, BBs}};                                   (* omega_C * on vectors, columns = images of 1_C, omega_C *)
Mcov = {{0, 1}, {AAs, BBs}};                                 (* z d_t v = Mcov v on covectors (f/z, d_t f) *)
Pvec[lp_, lm_] := {-lm, 1}/(lp - lm);                        (* (omega_C - lm)/(lp - lm) as a vector *)
PP = Pvec[lamP, lamM]; PM = Pvec[lamM, lamP];
etaPP = simp[PP . eta . PP]; etaMM = simp[PM . eta . PM];
chk["T3a P_+- are the idempotents of omega_C *: Mw.P = lambda P, P*P = P (eigenvalues 2 nu s/(1 + s), -2 nu s/(1 - s)); eta(P_+,P_+) = (1 + s)^2/(8 nu^2 s), eta(P_-,P_-) = -(1 - s)^2/(8 nu^2 s)",
  zeroM[{Mw . PP - lamP PP, Mw . PM - lamM PM}] && isZero[etaPP - (1 + s)^2/(8 nu^2 s)] && isZero[etaMM + (1 - s)^2/(8 nu^2 s)]];
sqP = (1 + s)/(2 nu Sqrt[2 s]); sqM = I (1 - s)/(2 nu Sqrt[2 s]);   (* sqrt eta(P,P), a fixed choice of the signs *)
chk["T3b the chosen square roots square to eta(P,P)", isZero[sqP^2 - etaPP] && isZero[sqM^2 - etaMM]];
eP = PP/sqP; eM = PM/sqM;                                      (* normalised idempotents, vectors *)
Psi = Transpose[{eta . eP, eta . eM}];                         (* covectors as columns: Psi_{c i} = eta(e~_i, e_c) *)
chk["T3c eta(e~_i, e~_j) = delta_ij, Psi^T eta^-1 Psi = 1 (orthonormal covector frame), and Mcov Psi = Psi diag(lambda_+, lambda_-)",
  zeroM[{{eP . eta . eP - 1, eP . eta . eM}, {eM . eta . eP, eM . eta . eM - 1}}] && zeroM[Transpose[Psi] . Inverse[eta] . Psi - IdentityMatrix[2]] &&
  zeroM[Mcov . Psi - Psi . DiagonalMatrix[{lamP, lamM}]]];
PsiInv = simp[Inverse[Psi]];

(* the thimble columns: f = e^{h phi_s} h^-1/2 amp, amp = alpha^-1/2 sum c_k h^-k; covector (f/z, d_t f), with the exponential
   e^{h phi_s} = e^{u_+-/z} and the h^-1/2 removed.  d_t(e^{h phi_s}) = h (d_t phi_s) e^{h phi_s}, d_t phi_+- = +-s/(1 +- s). *)
alPinv = -I Sqrt[s]/(Sqrt[2] (1 + s));     (* alpha_+^-1/2 for alpha_+ = -2(1+s)^2/s < 0: a fixed choice of the root *)
alMinv = Sqrt[s]/(Sqrt[2] (1 - s));        (* alpha_-^-1/2 for alpha_- = 2(1-s)^2/s > 0 *)
ampP = alPinv Sum[cP[[k + 1]] w^k, {k, 0, NN}];
ampM = alMinv Sum[cM[[k + 1]] w^k, {k, 0, NN}];
chk["T3d the chosen alpha^-1/2 square to 1/alpha at both saddles", isZero[alPinv^2 - 1/alP] && isZero[alMinv^2 - 1/alM]];
col[amp_, dphi_] := {amp/(2 nu w), dphi amp/w + dt[amp]};     (* 1/z = 1/(2 nu w);  h = 1/w *)
PhiRed = Transpose[{col[ampP, s/(1 + s)], col[ampM, -s/(1 - s)]}];
(* the covector equation for v = e^{h phi} h^-1/2 col:  z d_t v = Mcov v  <=>  2 nu (d_t phi) col + 2 nu w d_t col - Mcov col = 0 *)
resCov[c_, dphi_] := Map[ser[simp[#], NN - 1] &, 2 nu dphi c + 2 nu w dt[c] - Mcov . c];
chk["T3e the covector columns (f/z, d_t f) of both saddles solve z d_t v = M v through order w^" <> ToString[NN - 1],
  And @@ Map[isZero, Flatten[{resCov[col[ampP, s/(1 + s)], s/(1 + s)], resCov[col[ampM, -s/(1 - s)], -s/(1 - s)]}]]];
ctrl["a Laplace coefficient perturbed (c_2 of the saddle + by 1/100): the covector equation fails",
  Module[{a2 = alPinv (Sum[cP[[k + 1]] w^k, {k, 0, NN}] + w^2/100)}, ! (And @@ Map[isZero, Flatten[resCov[col[a2, s/(1 + s)], s/(1 + s)]]])]];

rho = serM[w PsiInv . PhiRed];                                 (* R^thim = hbar^{1/2} rho(w), rho = rho_0 + rho_1 w + ... *)
rho0 = coefM[rho, 0];
Print["  rho_0 = ", simp[rho0]];
chk["T4 the leading matrix rho_0 is diagonal and independent of s (the thimble columns are the normalised idempotents up to constants)",
  isZero[rho0[[1, 2]]] && isZero[rho0[[2, 1]]] && constQ[rho0[[1, 1]]] && constQ[rho0[[2, 2]]]];
ctrl["with the metric eta(1_C,1_C) = 0 instead of 1/(2 nu^2) the leading matrix depends on s (the frame is wrong)",
  Module[{eta0 = {{0, 1/(2 nu)}, {1/(2 nu), 0}}, ePb, eMb, Psib, rb},
    ePb = PP/Sqrt[simp[PP . eta0 . PP]]; eMb = PM/Sqrt[simp[PM . eta0 . PM]]; Psib = Transpose[{eta0 . ePb, eta0 . eMb}];
    rb = coefM[serM[w simp[Inverse[Psib]] . PhiRed], 0]; ! (constQ[rb[[1, 1]]] && constQ[rb[[2, 2]]])]];
rhoN = serM[rho . Inverse[DiagonalMatrix[{rho0[[1, 1]], rho0[[2, 2]]}]]];   (* rho^ = 1 + O(w): the constant diagonal removed *)
rho1 = simp[coefM[rhoN, 1]]; rho2 = simp[coefM[rhoN, 2]];
Print["  rho^_1 = ", rho1];
Print["  rho^_2 = ", rho2];
chk["T5a rho^ = 1 + O(w) (its order-0 part is the identity)", zeroM[coefM[rhoN, 0] - IdentityMatrix[2]]];
uni = serM[Transpose[rhoN /. w -> -w] . rhoN];
Print["  rho^(-w)^T rho^(w) = ", simp[uni]];
chk["T5b unitarity up to a constant diagonal: rho^(-w)^T rho^(w) is diagonal and independent of s through order w^" <> ToString[NN] <> " (R_C(-z)^T R_C(z) = 1 and rho^ = R_C C(w) with C constant)",
  And @@ Table[isZero[simp[coef[uni[[1, 2]], k]]] && isZero[simp[coef[uni[[2, 1]], k]]] && constQ[coef[uni[[1, 1]], k]] && constQ[coef[uni[[2, 2]], k]], {k, 0, NN}]];
chk["T5c the off-diagonal entries of rho^ at order w are nonzero and rational in s (they are forced: no constant-diagonal freedom acts on them)",
  ! isZero[rho1[[1, 2]]] && ! isZero[rho1[[2, 1]]] && And @@ Map[Function[e, PolynomialQ[Numerator[Together[e]], s] && PolynomialQ[Denominator[Together[e]], s]], {rho1[[1, 2]], rho1[[2, 1]]}]];
Export[FileNameJoin[{hgOut, "hg-curve2-rho.m"}], {"NN" -> NN, "rho0" -> rho0, "rhoHat" -> rhoN, "cP" -> cP, "cM" -> cM, "alP" -> alP, "alM" -> alM, "Psi" -> Psi, "eta" -> eta}];
Print["  rho^ written to ", FileNameJoin[{hgOut, "hg-curve2-rho.m"}]];

(* ============================== P: the P^1 side ============================== *)
section["P  the calibration R_P1 of non-equivariant P^1 (H*H = q), recursion with the homogeneity gauge, Bessel control"];
(* flat frame (1, H), eta(1,H) = 1; covectors (f/z, d_t f), d_t = q d/dq = (r/2) d/dr with r = sqrt q; z d_t v = M1 v, M1 = {{0,1},{r^2,0}} *)
etaP1 = {{0, 1}, {1, 0}}; M1 = {{0, 1}, {r^2, 0}};
PpP1 = {1/2, 1/(2 r)}; PmP1 = {1/2, -1/(2 r)};                (* (1 +- H/sqrt q)/2 *)
sqPp = 1/Sqrt[2 r]; sqPm = I/Sqrt[2 r];                       (* sqrt eta(P,P) = sqrt(+-1/(2 r)) *)
chk["P1a the P^1 idempotents: eta(P_+-, P_+-) = +-1/(2 r), the chosen roots square to them",
  isZero[PpP1 . etaP1 . PpP1 - 1/(2 r)] && isZero[PmP1 . etaP1 . PmP1 + 1/(2 r)] && isZero[sqPp^2 - 1/(2 r)] && isZero[sqPm^2 + 1/(2 r)]];
ePp = PpP1/sqPp; ePm = PmP1/sqPm;
PsiP1 = Transpose[{etaP1 . ePp, etaP1 . ePm}]; PsiP1Inv = Simplify[Inverse[PsiP1], r > 0];
dtr[g_] := (r/2) D[g, r];
chk["P1b Psi_P1 is orthonormal and M1 Psi_P1 = Psi_P1 diag(r, -r) (u_+- = +-2 r)",
  zeroM[Simplify[Transpose[PsiP1] . Inverse[etaP1] . PsiP1 - IdentityMatrix[2], r > 0]] && zeroM[Simplify[M1 . PsiP1 - PsiP1 . DiagonalMatrix[{r, -r}], r > 0]]];
Gam = Simplify[PsiP1Inv . Map[dtr, PsiP1, {2}], r > 0];       (* Psi^-1 d_t Psi, antisymmetric with zero diagonal *)
chk["P1c Psi_P1^-1 d_t Psi_P1 is antisymmetric with zero diagonal", zeroM[Simplify[Gam + Transpose[Gam], r > 0]]];
dU1 = {r, -r};
(* recursion: [dU, R_{k+1}] = Gam R_k + d_t R_k ;  ansatz R_k = (z/r)^k rr_k with numeric rr_k, so d_t R_k = -(k/2) R_k.
   off-diagonal of R_{k+1} from the equation at order k+1; diagonal of R_{k+1} from the diagonal of the equation at order k+2:
   (Gam R_{k+1} + d_t R_{k+1})_ii = 0, i.e. -((k+1)/2) (rr_{k+1})_ii + (Gam r^... )_ii = 0: no integration constant (homogeneity). *)
(* the general recursion for R = sum_k z^k R_k, R_0 = 1:  [dU, R_{k+1}] = Gam R_k + d_t R_k (off-diagonal entries of R_{k+1});
   the diagonal of R_{k+1} from the diagonal of the equation one order up, (Gam R_{k+1} + d_t R_{k+1})_ii = 0 with Gam_ii = 0:
   d_t (R_{k+1})_ii = -sum_{j != i} Gam_ij (R_{k+1})_ji, integrated in t with the integration constant cdiag (0: the
   homogeneity gauge for P^1, where every integrand is a monomial in r and the integral has no constant term). *)
recGen[Gam_, dUl_, dtf_, intf_, N_, cdiag_: 0] := Module[{Rk = {IdentityMatrix[2]}, rhs, new, i, j, k},
   Do[rhs = Simplify[Gam . Rk[[k + 1]] + Map[dtf, Rk[[k + 1]], {2}], r > 0];
      new = Table[If[i == j, 0, Simplify[rhs[[i, j]]/(dUl[[i]] - dUl[[j]]), r > 0]], {i, 2}, {j, 2}];
      Do[new[[i, i]] = Simplify[-intf[Sum[If[j != i, Gam[[i, j]] new[[j, i]], 0], {j, 2}]], r > 0] + cdiag, {i, 2}];
      AppendTo[Rk, new], {k, 0, N - 1}];
   Sum[z^k Rk[[k + 1]], {k, 0, N}]];
intP1[g_] := Integrate[2 g/r, r];                                 (* int g dt, t = log q = 2 log r *)
recP1[N_, cdiag_: 0] := recGen[Gam, dU1, dtr, intP1, N, cdiag];
RP1 = recP1[NN];
Print["  R_P1 (orders z^0..z^2): ", Simplify[Normal[Series[RP1, {z, 0, 2}]], r > 0]];
resP1 = Map[Normal[Series[Simplify[#, r > 0], {z, 0, NN}]] &, z Gam . RP1 + z Map[dtr, RP1, {2}] - (DiagonalMatrix[dU1] . RP1 - RP1 . DiagonalMatrix[dU1]), {2}];
chk["P2a R_P1 solves [dU, R] = z (Psi^-1 d_t Psi R + d_t R) through order z^" <> ToString[NN] <> " and starts with the identity",
  zeroM[Simplify[resP1, r > 0]] && zeroM[Normal[Series[RP1, {z, 0, 0}]] - IdentityMatrix[2]]];
uniP1 = Map[Normal[Series[Simplify[#, r > 0], {z, 0, NN}]] &, Transpose[RP1 /. z -> -z] . RP1, {2}];
chk["P2b R_P1(-z)^T R_P1(z) = 1 through order z^" <> ToString[NN] <> " (symplectic)", zeroM[Simplify[uniP1 - IdentityMatrix[2], r > 0]]];
chk["P2c homogeneity: the coefficient of z^k is a numerical matrix times r^-k", And @@ Table[FreeQ[Simplify[Coefficient[RP1, z, k] r^k, r > 0], r], {k, 0, NN}]];
(* Bessel control: f_+ = e^{2r/z} (z/r)^{1/2} sum b_k (z/r)^k, b_k = ((2k-1)!!)^2/(k! 8^k 2^k) (I_0(2r/z)); f_- the same with z -> -z (K_0) *)
bk[k_] := ((2 k - 1)!!)^2/(k! 8^k 2^k);
(* the amplitude includes the r-dependent factor (z/r)^{1/2} (the Gaussian width), whose t-derivative matters at relative order z;
   for the saddle - the factor (-z/r)^{1/2} is taken as I (z/r)^{1/2} (a constant phase) *)
besAmp[sg_] := If[sg == 1, 1, I] Sqrt[z/r] Sum[bk[k] (sg z/r)^k, {k, 0, NN}];
besCol[sg_] := Module[{a = besAmp[sg]}, {a/z, (sg r/z) a + dtr[a]}];   (* (f/z, d_t f) with the exponential removed; d_t e^{sg 2 r/z} = (sg r/z) e^{..} *)
PhiBes = Transpose[{besCol[1], besCol[-1]}];
RBes = Map[Normal[Series[Simplify[Sqrt[z] #, z > 0 && r > 0], {z, 0, NN}]] &, PsiP1Inv . PhiBes, {2}];   (* times z^{1/2}: the columns start at order z^0 *)
RBes0 = Simplify[Map[Coefficient[#, z, 0] &, RBes, {2}], r > 0];
Print["  Bessel leading matrix: ", RBes0];
chk["P3a the Bessel columns give a diagonal, r-independent leading matrix", isZero[RBes0[[1, 2]]] && isZero[RBes0[[2, 1]]] && FreeQ[RBes0[[1, 1]], r] && FreeQ[RBes0[[2, 2]], r]];
RBesN = Map[Normal[Series[Simplify[#, r > 0], {z, 0, NN}]] &, RBes . Inverse[DiagonalMatrix[{RBes0[[1, 1]], RBes0[[2, 2]]}]], {2}];
chk["P3b the Bessel asymptotics of I_0, K_0, normalised to start with the identity, EQUAL R_P1 of the recursion through order z^" <> ToString[NN] <> ": the homogeneity gauge is the Bessel one, with no further constant",
  zeroM[Simplify[RBesN - RP1, r > 0]]];
ctrl["a Bessel coefficient perturbed (b_2 + 1/100): the comparison with R_P1 fails",
  Module[{a2 = Sqrt[z/r] Sum[If[k == 2, bk[2] + 1/100, bk[k]] (z/r)^k, {k, 0, NN}], c2, Rb},
    c2 = {a2/z, (r/z) a2 + dtr[a2]};
    Rb = Map[Normal[Series[Simplify[Sqrt[z] #, z > 0 && r > 0], {z, 0, NN}]] &, PsiP1Inv . Transpose[{c2, besCol[-1]}], {2}];
    Rb = Map[Normal[Series[Simplify[#, r > 0], {z, 0, NN}]] &, Rb . Inverse[DiagonalMatrix[{RBes0[[1, 1]], RBes0[[2, 2]]}]], {2}];
    ! zeroM[Simplify[Rb - RP1, r > 0]]]];
ctrl["the recursion with a nonzero integration constant at every order (diagonal + 1/100) is unitary-violating or differs from Bessel",
  ! zeroM[Simplify[recP1[NN, 1/100] - RP1, r > 0]]];
Export[FileNameJoin[{hgOut, "hg-curve2-RP1.m"}], {"NN" -> NN, "RP1" -> RP1, "PsiP1" -> PsiP1}];

(* ============================== L: the literal reading of prop:curve_block ============================== *)
section["L  the literal candidate R_P1(q) D_(2 nu - 2 omega_C) at the mirror point sqrt q = 2 nu artanh s"];
(* the canonical coordinates: u_+ - u_- = 4 nu log((1+s)/(1-s)) = 8 nu artanh s must equal 4 sqrt q of P^1 *)
chk["L0 u_+ - u_- = 8 nu artanh(s) exactly (hg-lrc L2), so the P^1 point is sqrt q = 2 nu artanh(s), transcendental in s",
  TrueQ[FullSimplify[4 nu Log[(1 + s)/(1 - s)] - 8 nu ArcTanh[s] == 0, 0 < s < 1]]];
(* D = exp(-S(hbar)) (1 - (2 omega_C/z) sigma(hbar)), sigma = sum_j B_2j hbar^-2j/(2j): as a multiplication operator on
   vectors it is lower triangular in (1_C, omega_C); on covectors the transpose; in the orthonormal frame Psi^-1 D^T Psi. *)
sig = Sum[BernoulliB[2 j] w^(2 j)/(2 j), {j, 1, Floor[(NN + 1)/2]}];
Sodd = Sum[BernoulliB[2 j] w^(2 j - 1)/(2 j (2 j - 1)), {j, 1, Floor[(NN + 2)/2]}];    (* S(hbar) in w = 1/hbar *)
Dvec = ser[Exp[-Sodd]] {{1, 0}, {-(2/(2 nu w)) sig, 1}};           (* 2 omega_C/z = 2 omega_C/(2 nu w) *)
Dcov = Transpose[Dvec];
Dnif = serM[PsiInv . Dcov . Psi];
chk["L1a the Stirling content of D: its scalar part is exp(-S(hbar)) and its nilpotent part is -(2 omega_C/z) sum_j B_2j hbar^-2j/(2j) (hg-tails T3 identity)",
  isZero[ser[Dvec[[1, 1]] - Exp[-Sodd]]] && isZero[ser[Dvec[[2, 1]] + Exp[-Sodd] sig/(nu w)]]];
RP1w = Map[ser[Simplify[#, r > 0] /. {z -> 2 nu w, r -> 2 nu ArcTanh[s]}] &, RP1, {2}];   (* R_P1 in w at the mirror point *)
candA = serM[Dnif . RP1w]; candB = serM[RP1w . Dnif];
dA = simp[coefM[candA, 1]]; dB = simp[coefM[candB, 1]];
Print["  order-w off-diagonal entries:  rho^_1[1,2] = ", rho1[[1, 2]], ";  (D R_P1)_1[1,2] = ", dA[[1, 2]], ";  (R_P1 D)_1[1,2] = ", dB[[1, 2]]];
Print["                                 rho^_1[2,1] = ", rho1[[2, 1]], ";  (D R_P1)_1[2,1] = ", dA[[2, 1]], ";  (R_P1 D)_1[2,1] = ", dB[[2, 1]]];
chk["L1b the forced off-diagonal entries at order w of the two literal candidates differ from those of rho^ (both orderings): the literal reading is excluded",
  ! isZero[dA[[1, 2]] - rho1[[1, 2]]] && ! isZero[dB[[1, 2]] - rho1[[1, 2]]] && ! isZero[dA[[2, 1]] - rho1[[2, 1]]] && ! isZero[dB[[2, 1]] - rho1[[2, 1]]]];
chk["L1c the differences contain artanh(s) (the transcendental dependence of R_P1 on the mirror point), while rho^ is algebraic in s",
  ! FreeQ[simp[dA[[1, 2]] - rho1[[1, 2]]], ArcTanh] && ! FreeQ[simp[dB[[1, 2]] - rho1[[1, 2]]], ArcTanh]];
(* for the record: the same with sqrt q = 2 nu s (the leading term of the mirror point, an algebraic stand-in) *)
RP1s = Map[ser[Simplify[#, r > 0] /. {z -> 2 nu w, r -> 2 nu s}] &, RP1, {2}];
dAs = simp[coefM[serM[Dnif . RP1s], 1]]; dBs = simp[coefM[serM[RP1s . Dnif], 1]];
Print["  with sqrt q = 2 nu s instead: (D R_P1)_1[1,2] = ", dAs[[1, 2]], ";  (R_P1 D)_1[1,2] = ", dBs[[1, 2]]];
chk["L2 with the algebraic stand-in sqrt q = 2 nu s the order-w off-diagonal entries still differ from rho^'s (both orderings)",
  ! isZero[dAs[[1, 2]] - rho1[[1, 2]]] && ! isZero[dBs[[1, 2]] - rho1[[1, 2]]]];
Print["  the canonical R_C of the twisted theory must come from the Coates-Givental operator by Birkhoff factorisation (next step);"];
Print["  rho^ (the thimble side, R_C up to a constant diagonal) is in hg-curve2-rho.m for that comparison."];

finish["hg-curve2"];
