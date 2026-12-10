#!/usr/bin/env wolframscript
(* hg-curve.wls -- the curve block at the partial large-radius stratum LR_C (group-independent): the node chart of
   lem:E6Ilevi(d), lambda = (1 - w)(1 - Q/w), and the Bryan-Gholampour curve block omega_C * omega_C = A 1_C + B omega_C,
   A = 4 nu^2 Q/(1 - Q), B = -4 nu Q/(1 - Q) (hg-lrc.wls L1 for E6, E7, E8).  Part C5a of the curve-block check:
     S1  the scalar quantum differential equation of the curve block, z^2 (Q d/dQ)^2 f = A f + z B (Q d/dQ) f, IS the
         hypergeometric equation of the plateau integral K_{C+} = Gamma(-hbar)^2/Gamma(-2 hbar) 2F1(-hbar,-hbar;-2 hbar;1-Q)
         of lem:E6Iplateau (exactly, as an identity of differential operators), and K_{C+}, F = 2F1(-hbar,-hbar;1;Q)
         (so K_{C-} = K_{C+} + 2 pi i F) solve it: the thimble integrals of the node chart are horizontal sections of the
         LR_C curve block to all orders.
     S2  the Euler integral int_0^1 u^{-hbar-1} (1-u)^{-hbar-1} (1 - (1-Q) u)^hbar du = int e^{hbar phi(u)} du/(u(1-u)) has the
         two saddles u = 1/(1 -+ s), s = sqrt(Q), with phi = 2 log(1 +- s): the exponentials e^{u_+-/z}, u_+- = 4 nu log(1 +- s),
         are the canonical coordinates of hg-lrc L2.
     S3  the Laplace expansions at the two saddles to order hbar^-4, exact in s: both formal series e^{hbar phi} hbar^-1/2
         (c_0 + c_1/hbar + ...) satisfy the equation of S1 order by order (the saddle expansions are the WKB solutions).
   Not done here (C5b, flagged in the write-up): the comparison of these expansions with Givental's canonical solution
   of the twisted P^1 theory, R_C = R_P1 D_(2 nu - 2 omega_C) in TypeDCRC prop:curve_block, which needs the all-genus
   Coates-Givental operator and a Birkhoff factorisation; the claim h_+- = S(hbar) on the curve block is imported.
   Controls: A doubled (S1 fails); a saddle moved; a Laplace coefficient perturbed (S3 fails).
   Run:  bash scripts/run-wl-tc.sh 1200 work/hg/scripts/hg-curve.wls > work/hg/logs/hg-curve.log 2>&1                   *)

Get[FileNameJoin[{DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "hg-lib.wl"}]];
Print["hg-curve.wls   ", DateString[]];
AA = 4 nu^2 Q/(1 - Q); BB = -4 nu Q/(1 - Q);

(* ============================== S1 ============================== *)
section["S1  the curve-block equation is the hypergeometric equation of the plateau integral"];
(* z^2 (Q d/dQ)^2 f - z B (Q d/dQ) f - A f, with z = 2 nu/h, times (1-Q)/(Q z^2): *)
qde[f_] := (z^2 (Q D[Q D[f, Q], Q]) - z BB Q D[f, Q] - AA f) (1 - Q)/(Q z^2) /. z -> 2 nu/h;
hyp[f_] := Q (1 - Q) D[f, {Q, 2}] + (1 - Q + 2 h Q) D[f, Q] - h^2 f;    (* 2F1(a,b;c;x), a = b = -h, c = -2h, x = 1 - Q *)
chk["S1a the curve-block equation (A, B of hg-lrc L1) times (1-Q)/(Q z^2) equals Q(1-Q) f'' + (1 - Q + 2 hbar Q) f' - hbar^2 f, the hypergeometric equation with a = b = -hbar, c = -2 hbar in x = 1 - Q (symbolic f)",
  Simplify[qde[ff[Q]] - hyp[ff[Q]]] === 0];
KCp = Gamma[-h]^2/Gamma[-2 h] Hypergeometric2F1[-h, -h, -2 h, 1 - Q];
Fr = Hypergeometric2F1[-h, -h, 1, Q];
chk["S1b K_{C+} = Gamma(-hbar)^2/Gamma(-2hbar) 2F1(-hbar,-hbar;-2hbar;1-Q) solves it (symbolic)", FullSimplify[hyp[KCp]] === 0];
chk["S1c F = 2F1(-hbar,-hbar;1;Q) = Sum_k ((-hbar)_k/k!)^2 Q^k solves it (symbolic), so K_{C-} = K_{C+} + 2 pi i F does", FullSimplify[hyp[Fr]] === 0];
chk["S1d the same for F as a series: the equation holds to order Q^12 with the explicit coefficients ((-hbar)_k/k!)^2",
  Simplify[Normal[Series[hyp[Sum[(Pochhammer[-h, k]/k!)^2 Q^k, {k, 0, 14}]], {Q, 0, 12}]]] === 0];
Print["  (the hypergeometric form of K_{C+} is lem:E6Iplateau(a); its Q -> 0 limit x_3 - 2 H_{-1-hbar} is the plateau column of A^{-1}_pred)"];
ctrl["with A doubled the equation is no longer hypergeometric with these parameters (K_{C+} fails it)",
  Module[{q2 = (z^2 (Q D[Q D[KCp, Q], Q]) - z BB Q D[KCp, Q] - 2 AA KCp) /. z -> 2 nu/h}, FullSimplify[q2 /. {h -> 3/7, Q -> 1/5}] =!= 0]];

(* ============================== S2 ============================== *)
section["S2  the saddles of the Euler integral and the canonical coordinates"];
phi = -Log[u] - Log[1 - u] + Log[1 - (1 - s^2) u];     (* Q = s^2 *)
sad = u /. Solve[D[phi, u] == 0, u];
chk["S2a the saddles are u = 1/(1 - s) and 1/(1 + s)", Sort[Simplify[sad]] == Sort[{1/(1 - s), 1/(1 + s)}]];
phiAt[us_] := Simplify[PowerExpand[phi /. u -> us], 0 < s < 1];
chk["S2b phi(1/(1 + s)) = 2 log(1 + s), phi(1/(1 - s)) = 2 log(1 - s) + i pi (the second saddle lies on the other sheet of the log)",
  Simplify[phiAt[1/(1 + s)] - 2 Log[1 + s], 0 < s < 1] === 0 && Simplify[Exp[phiAt[1/(1 - s)]] - (1 - s)^2, 0 < s < 1] === 0];
chk["S2c hence e^{hbar phi} = e^{u_+-/z} with u_+- = 4 nu log(1 +- s) (times a phase): the canonical coordinates of hg-lrc L2",
  Simplify[(h 2 Log[1 + s] - 4 nu Log[1 + s]/z) /. h -> 2 nu/z] === 0 && Simplify[2 nu Log[(1 - s)^2] - 4 nu Log[1 - s], 0 < s < 1] === 0];
chk["S2d phi'' at the saddles is +2(1 + s)^2/s at u = 1/(1 + s) (a minimum of phi on (0,1): the Laplace point for Re hbar < 0) and -2(1 - s)^2/s at u = 1/(1 - s); both nondegenerate for 0 < s < 1",
  Simplify[(D[phi, {u, 2}] /. u -> 1/(1 + s)) - 2 (1 + s)^2/s] === 0 && Simplify[(D[phi, {u, 2}] /. u -> 1/(1 - s)) + 2 (1 - s)^2/s] === 0];
Print["  phi''(1/(1+s)) = ", Simplify[D[phi, {u, 2}] /. u -> 1/(1 + s)], ",  phi''(1/(1-s)) = ", Simplify[D[phi, {u, 2}] /. u -> 1/(1 - s)]];
ctrl["a moved saddle (u = 1/(1 + 2s)) is not critical", Simplify[D[phi, u] /. u -> 1/(1 + 2 s)] =!= 0];

(* ============================== S3 ============================== *)
section["S3  Laplace expansions at the two saddles and the WKB recursion"];
NN = 4;   (* order hbar^-NN *)
laplace[us_] := Module[{al, g, ph, ser, tt, cf, res, tmax = 6 NN},
   (* phi(us + t) = phi(us) - al t^2/2 + sum_{m>=3} phi_m t^m ;  g(u) = 1/(u(1-u)) *)
   al = -Simplify[D[phi, {u, 2}] /. u -> us];
   ph = Normal[Series[phi /. u -> us + tt, {tt, 0, tmax}]] - (phi /. u -> us) + al tt^2/2;      (* the cubic and higher part *)
   g = Normal[Series[1/((us + tt) (1 - us - tt)), {tt, 0, tmax}]];
   (* expand e^{h ph} g in tt, with h symbolic; keep terms of degree <= tmax *)
   ser = Normal[Series[Exp[h ph] g, {tt, 0, tmax}]];
   cf = CoefficientList[ser, tt];
   (* int t^(2n) e^{-h al t^2/2} dt = sqrt(2 pi/(h al)) (2n-1)!!/(h al)^n *)
   res = Sum[If[EvenQ[j], cf[[j + 1]] (j - 1)!!/(h al)^(j/2), 0], {j, 0, tmax}];
   res = Normal[Series[Simplify[res], {h, Infinity, NN}]];     (* the series in 1/h, after the prefactor e^{h phi(us)} sqrt(2 pi/(h al)) *)
   {al, Collect[res, h, Simplify]}];
{alP, lapP} = laplace[1/(1 + s)];
{alM, lapM} = laplace[1/(1 - s)];
cP = Table[Simplify[Coefficient[lapP, h, -k]], {k, 0, NN}]; cM = Table[Simplify[Coefficient[lapM, h, -k]], {k, 0, NN}];
Print["  saddle 1/(1+s): c_0 = ", cP[[1]], ",  c_1 = ", cP[[2]], ",  c_2 = ", cP[[3]]];
Print["  saddle 1/(1-s): c_0 = ", cM[[1]], ",  c_1 = ", cM[[2]], ",  c_2 = ", cM[[3]]];
chk["S3a c_0 = g(u_s) = 1/(u_s(1 - u_s)) at both saddles: (1 + s)^2/s and -(1 - s)^2/s", Simplify[cP[[1]] - (1 + s)^2/s] === 0 && Simplify[cM[[1]] + (1 - s)^2/s] === 0];
(* the formal solutions: f = e^{h phi_s} h^-1/2 sqrt(2 pi/al(s)) (c_0 + c_1/h + ... ) with phi_s = 2 log(1 +- s); the Gaussian
   prefactor al(s)^-1/2 depends on s and is part of the amplitude.  Test the ODE order by order; with Q = s^2, Q d/dQ = (s/2) d/ds. *)
wkb[phis_, als_, cs_] := Exp[h phis] h^(-1/2) als^(-1/2) Sum[cs[[k + 1]] h^(-k), {k, 0, NN}];
odeS[f_] := Module[{Qd = Function[g, (s/2) D[g, s]]}, (z^2 Qd[Qd[f]] - z (BB /. Q -> s^2) Qd[f] - (AA /. Q -> s^2) f) /. z -> 2 nu/h];
(* the residual, divided by e^{h phi_s} h^-1/2 alpha^-1/2, is a series in 1/h: order h^0 the eikonal equation, h^-1 the transport
   equation of c_0, and the coefficient c_k enters through its transport at order h^-(k+1); so the window h^-NN tests c_0..c_(NN-1) *)
resid[phis_, als_, cs_] := Module[{r}, r = Simplify[odeS[wkb[phis, als, cs]]/(Exp[h phis] h^(-1/2) als^(-1/2)), s > 0]; Collect[Normal[Series[r, {h, Infinity, NN}]], h, Simplify]];
rP = resid[2 Log[1 + s], alP, cP]; rM = resid[2 Log[1 - s], alM, cM];
Print["  alpha(s) = -phi'' at the saddles: ", alP, ", ", alM];
Print["  residual (saddle +) to order h^-", NN, ": ", rP];
Print["  residual (saddle -) to order h^-", NN, ": ", rM];
chk["S3b the Laplace expansion at u = 1/(1+s), with its prefactor alpha(s)^-1/2, satisfies the curve-block equation order by order (residual 0 through order hbar^-" <> ToString[NN] <> ", which tests c_0..c_" <> ToString[NN - 1] <> ")", rP === 0];
chk["S3c the Laplace expansion at u = 1/(1-s) satisfies it as well", rM === 0];
chk["S3d with c_0 alone the residual starts at order h^-2: the eikonal equation (order h^0, 4 nu^2 phi_s'^2 ... ) and the transport equation of alpha^-1/2 c_0 (order h^-1) hold",
  Module[{r = Simplify[odeS[Exp[h 2 Log[1 + s]] h^(-1/2) alP^(-1/2) cP[[1]]]/(Exp[h 2 Log[1 + s]] h^(-1/2) alP^(-1/2)), s > 0]}, Simplify[Coefficient[r, h, 0]] === 0 && Simplify[Coefficient[r, h, -1]] === 0 && Simplify[Coefficient[r, h, -2]] =!= 0]];
(* the freedom of the formal solutions: a constant series (1 + kappa_1/h + kappa_2/h^2 + ...) multiplying the whole expansion
   (the ambiguity e^{h(z)} of an R-calibration, odd for a symplectic one); a bare constant shift of one c_k is not a solution *)
mulConst[cs_, kap_, m_] := Table[cs[[k + 1]] + If[k >= m, kap cs[[k - m + 1]], 0], {k, 0, NN}];
chk["S3e multiplying the expansion by the constant series 1 + kappa/h^2 (or 1 + kappa/h) leaves the residual zero through order hbar^-" <> ToString[NN] <> ": the formal solutions are fixed up to a constant series, the ambiguity that the exact integral removes",
  resid[2 Log[1 + s], alP, mulConst[cP, 1/100, 2]] === 0 && resid[2 Log[1 + s], alP, mulConst[cP, 1/100, 1]] === 0];
ctrl["a bare constant shift of c_2 alone is not a formal solution: the residual is nonzero at order h^-4 (the second-order part of the operator acting on the amplitude)",
  Module[{r = resid[2 Log[1 + s], alP, ReplacePart[cP, 3 -> cP[[3]] + 1/100]]}, r =!= 0 && Simplify[Coefficient[r, h, -4]] =!= 0]];
ctrl["c_2 perturbed by the s-dependent term s/100 at the saddle +: the residual is nonzero (at order h^-3, through the transport operator)",
  Module[{r = resid[2 Log[1 + s], alP, ReplacePart[cP, 3 -> cP[[3]] + s/100]]}, r =!= 0 && Simplify[Coefficient[r, h, -3]] =!= 0]];
ctrl["the prefactor alpha(s)^-1/2 dropped: the residual is nonzero at order h^-1 (the s-dependence of the Gaussian width is part of the amplitude)",
  Module[{r = Simplify[odeS[Exp[h 2 Log[1 + s]] h^(-1/2) Sum[cP[[k + 1]] h^(-k), {k, 0, NN}]]/(Exp[h 2 Log[1 + s]] h^(-1/2)), s > 0]}, Simplify[Coefficient[Normal[Series[r, {h, Infinity, 1}]], h, -1]] =!= 0]];
Print["  the two expansions are the Morse-theoretic solutions of the LR_C curve block, fixed to all orders by the exact integral;"];
Print["  their comparison with Givental's canonical solution (R_C = R_P1 D_(2nu - 2 omega_C), TypeDCRC prop:curve_block) is C5b, not done here."];

finish["hg-curve"];
