#!/usr/bin/env wolframscript
(* hg-pl.wls -- M3 (24 Oct 2026): the two exact identities behind lem:hgthimble, the relation between the thimbles of the
   sector S_+ (cycles with both ends at the zeros of Lambda) and the ray periods (cycles with both ends at Lambda = infinity).
   The lemma proves Omega = Lambda' Pi with Lambda' in GL(C(q)) by twisted homology (regularisation and duality); the two
   identities below are the cases in which everything is a Gamma function, and show the mechanism: the coefficients are
   rational in q = e^{pi i hbar} (times the even constant 1/pi), never a Stirling tail.
     P1  the toy curve Lambda = mu + 1/mu (one critical value 2 at mu = 1, zeros at mu = +-i, poles at 0 and infinity):
           Pi(hbar)      = int_0^infinity Lambda^hbar dmu/mu          = 2^hbar sqrt(pi) Gamma(-hbar/2)/Gamma((1-hbar)/2)   (Re hbar < 0),
           Omega_+(hbar) = -i int_{-pi/2}^{pi/2} (2 cos th)^hbar dth = -i 2^hbar sqrt(pi) Gamma((1+hbar)/2)/Gamma(1+hbar/2) (Re hbar > -1),
         the thimble through mu = 1 on the unit circle from mu = i to mu = -i (dmu/mu = i dth, orientation of decreasing th);
         identity:  Omega_+ = i tan(pi hbar/2) Pi.
     P2  the node chart of the curve block (lem:E6Ilevi, lem:E6Iplateau), Lambda = (1 - w)(1 - Q/w), 0 < Q < 1:
           Omega_zz(hbar, Q) = int_Q^1 Lambda^hbar dw/w  (both ends at zeros; the vanishing cycle of Q -> 1)
                             = (1 - Q)^(2 hbar + 1) Gamma(hbar + 1)^2/Gamma(2 hbar + 2) 2F1(hbar + 1, hbar + 1; 2 hbar + 2; 1 - Q),
           K_{C+}(hbar, Q)   = Gamma(-hbar)^2/Gamma(-2 hbar) 2F1(-hbar, -hbar; -2 hbar; 1 - Q)  (the pole-to-pole thimble of lem:E6Iplateau),
           F(hbar, Q)        = 2F1(-hbar, -hbar; 1; Q)  (the curve-block component of J^Z, lem:hgcurve);
         identity:  F = (tan(pi hbar)/(2 pi)) (Omega_zz - K_{C+}),  from the connection formula of 2F1 at Q = 1 and the reflection formula.
   Each identity is checked (i) exactly, as an identity of meromorphic functions (FullSimplify of the ratio of the closed forms;
   for P2 the connection formula written out with its two Gamma coefficients reduced by the reflection formula), and
   (ii) numerically, the integrals computed by NIntegrate at 30 digits at points of the strip -1 < Re hbar < 0 where every
   integral converges, against the closed forms and against the identity; (iii) the continuation: Omega_+ and Omega_zz are
   holomorphic for Re hbar > -1 and the integrals at Re hbar > 0 agree with the closed forms there, while Pi and K_{C+}
   diverge (their closed forms have poles on the positive axis).  Controls: tan replaced by cot (P1), the sign of K_{C+}
   flipped (P2), the branch of Lambda^hbar on the second half of the toy ray (e^{2 pi i hbar} instead of 1).
   Run:  bash scripts/run-wl-tc.sh 600 work/hg/scripts/hg-pl.wls > work/hg/logs/hg-pl.log 2>&1 *)

Get[FileNameJoin[{DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "hg-lib.wl"}]];
Print["hg-pl.wls   ", DateString[]];
prec = 40;
(* agreement to d digits; SetPrecision first, so that the precision tracking of the NIntegrate results (which certifies far
   fewer digits than the integrals actually have) cannot turn a difference of 10^-30 into an undecidable 0.*10^-12 *)
near[a_, b_, d_: 20] := Module[{x = SetPrecision[a, 200], y = SetPrecision[b, 200]}, TrueQ[Abs[x - y] <= 10^(-d) Max[1, Abs[x], Abs[y]]]];
nint[f_, r_] := NIntegrate[f, r, Method -> "DoubleExponential", WorkingPrecision -> prec, PrecisionGoal -> 28, MaxRecursion -> 40];
zeroFun[e_] := TrueQ[FullSimplify[TrigToExp[e]] == 0] || TrueQ[FullSimplify[FunctionExpand[e]] == 0];

(* ============================== P1: the toy curve Lambda = mu + 1/mu ============================== *)
section["P1  the toy curve Lambda = mu + 1/mu: thimble through mu = 1 to the zeros against the ray period 0 -> infinity"];
PiToy[h_] := 2^h Sqrt[Pi] Gamma[-h/2]/Gamma[(1 - h)/2];
OmToy[h_] := -I 2^h Sqrt[Pi] Gamma[(1 + h)/2]/Gamma[1 + h/2];
chk["P1a closed form of the ray period: int_{-inf}^{inf} (2 cosh t)^h dt = 2^h sqrt(pi) Gamma(-h/2)/Gamma((1-h)/2), symbolically (Integrate, Re h < 0)",
  TrueQ[FullSimplify[Integrate[(2 Cosh[t])^h, {t, -Infinity, Infinity}, Assumptions -> Re[h] < 0] - PiToy[h], Re[h] < 0] == 0]];
chk["P1b closed form of the thimble: -i int_{-pi/2}^{pi/2} (2 cos th)^h dth = -i 2^h sqrt(pi) Gamma((1+h)/2)/Gamma(1+h/2), symbolically (Re h > -1)",
  TrueQ[FullSimplify[-I Integrate[(2 Cos[th])^h, {th, -Pi/2, Pi/2}, Assumptions -> Re[h] > -1] - OmToy[h], Re[h] > -1] == 0]];
ratioToy = FullSimplify[OmToy[h]/(I Tan[Pi h/2] PiToy[h])];
Print["  Omega_+ / (i tan(pi h/2) Pi) = ", ratioToy];
chk["P1c Omega_+ = i tan(pi hbar/2) Pi as meromorphic functions of hbar (the ratio simplifies to 1 by the reflection formula)",
  TrueQ[ratioToy == 1]];
(* numerics in the strip -1 < Re h < 0, where both integrals converge *)
hs1 = {-1/2 + I/3, -3/10 - 7 I/10, -2/5 + I};   (* points of the strip at which the endpoint singularities (2 cos th)^h, |Re h| < 0.6, are mild *)
(* the ray period over the whole line, by t -> -t and u = e^{-2t} on the half-line: int_{-inf}^{inf} (2 cosh t)^h dt = int_0^1 u^(-h/2-1) (1+u)^h du
   (a finite range with one algebraic endpoint singularity, for the double-exponential rule); the thimble as written *)
numPi[h_] := nint[u^(-h/2 - 1) (1 + u)^h, {u, 0, 1}];
numOm[h_] := -I nint[(2 Cos[th])^h, {th, -Pi/2, Pi/2}];
chk["P1d' the substitution: int_{-inf}^{inf} (2 cosh t)^h dt = int_0^1 u^(-h/2-1) (1+u)^h du (symbolic, Re h < 0)",
  TrueQ[FullSimplify[Integrate[u^(-h/2 - 1) (1 + u)^h, {u, 0, 1}, Assumptions -> Re[h] < 0] - PiToy[h], Re[h] < 0] == 0]];
res1 = Table[{h, numPi[h], N[PiToy[h], prec], numOm[h], N[OmToy[h], prec]}, {h, hs1}];
Do[Print["  h = ", N[r[[1]], 6], ":  Pi num ", N[r[[2]], 16], " closed ", N[r[[3]], 16], ";  Omega num ", N[r[[4]], 16], " closed ", N[r[[5]], 16]], {r, res1}];
chk["P1d the integrals agree with the closed forms at three points of the strip -1 < Re hbar < 0 (40-digit NIntegrate, 20 digits)",
  And @@ Table[near[r[[2]], r[[3]], 20] && near[r[[4]], r[[5]], 20], {r, res1}]];
chk["P1e the identity Omega_+ = i tan(pi hbar/2) Pi holds numerically between the integrals themselves at the three points (20 digits)",
  And @@ Table[near[r[[4]], I Tan[Pi r[[1]]/2] r[[2]], 20], {r, res1}]];
(* continuation: the thimble integral converges and equals its closed form for Re h > 0, where the ray period diverges *)
hs2 = {3/2 + I, 2 + I/2, 5/2 + 3 I};
res2 = Table[{h, numOm[h], N[OmToy[h], prec]}, {h, hs2}];
chk["P1f the thimble integral converges for Re hbar > 0 and equals the continued closed form at three points of S_+ (20 digits), while the ray period has its poles at hbar = 2, 4, ... there",
  (And @@ Table[near[r[[2]], r[[3]], 20], {r, res2}]) && And @@ Table[TrueQ[Abs[N[1/PiToy[h0], prec]] < 10^-20], {h0, {2, 4, 6}}]];
chk["P1g the coefficient i tan(pi hbar/2) = (q - 1)/(q + 1) with q = e^{pi i hbar}: rational in q; in the sector |q| < 1 it is -1 + O(q), one monomial",
  zeroFun[I Tan[Pi h/2] - (Exp[Pi I h] - 1)/(Exp[Pi I h] + 1)]];
ctrl["tan replaced by cot: Omega_+ = i cot(pi hbar/2) Pi fails at the three points",
  And @@ Table[! near[r[[4]], I Cot[Pi r[[1]]/2] r[[2]], 6], {r, res1}]];
ctrl["the branch of Lambda^hbar on the second half of the ray (mu > 1) multiplied by e^{2 pi i hbar}: the identity fails",
  Module[{h = hs1[[1]], w},
    w = NIntegrate[(2 Cosh[t])^h, {t, -Infinity, 0}, WorkingPrecision -> prec, PrecisionGoal -> 22, MaxRecursion -> 30] +
        Exp[2 Pi I h] NIntegrate[(2 Cosh[t])^h, {t, 0, Infinity}, WorkingPrecision -> prec, PrecisionGoal -> 22, MaxRecursion -> 30];
    ! near[numOm[h], I Tan[Pi h/2] w, 6]]];

(* ============================== P2: the node chart Lambda = (1 - w)(1 - Q/w) ============================== *)
section["P2  the node chart: the zero-to-zero thimble, the pole-to-pole thimble K_{C+} and the J-function component F"];
lamN[w_, Q_] := (1 - w) (1 - Q/w);
OmZZ[h_, Q_] := (1 - Q)^(2 h + 1) Gamma[h + 1]^2/Gamma[2 h + 2] Hypergeometric2F1[h + 1, h + 1, 2 h + 2, 1 - Q];
KCp[h_, Q_] := Gamma[-h]^2/Gamma[-2 h] Hypergeometric2F1[-h, -h, -2 h, 1 - Q];
FJ[h_, Q_] := Hypergeometric2F1[-h, -h, 1, Q];
(* (i) exact: the connection formula 15.8.10 / 15.10.21 of the DLMF for 2F1(a,b;c;Q) at Q = 1 with a = b = -h, c = 1,
   c - a - b = 1 + 2h not an integer, and the two Gamma coefficients reduced by the reflection formula *)
cA = Gamma[1 + 2 h]/Gamma[1 + h]^2;                       (* coefficient of 2F1(-h,-h;-2h;1-Q) *)
cB = Gamma[-1 - 2 h]/Gamma[-h]^2;                         (* coefficient of (1-Q)^(1+2h) 2F1(1+h,1+h;2+2h;1-Q) *)
(* K_{C+} = Gamma(-h)^2/Gamma(-2h) 2F1(-h,-h;-2h;1-Q), so cA 2F1(...) = cA Gamma(-2h)/Gamma(-h)^2 K_{C+}; likewise for Omega_zz *)
chk["P2a the Gamma coefficients of the connection formula at Q = 1, converted to K_{C+} and Omega_zz: cA Gamma(-2h)/Gamma(-h)^2 = -tan(pi hbar)/(2 pi) and cB Gamma(2h+2)/Gamma(h+1)^2 = +tan(pi hbar)/(2 pi) (reflection formula, symbolically)",
  zeroFun[cA Gamma[-2 h]/Gamma[-h]^2 + Tan[Pi h]/(2 Pi)] && zeroFun[cB Gamma[2 h + 2]/Gamma[h + 1]^2 - Tan[Pi h]/(2 Pi)]];
(* the connection formula itself (DLMF 15.8.4 with a = b = -h, c = 1), at three points (h, Q) with |1 - Q| < 1, 40 digits *)
chk["P2b the connection formula F = cA 2F1(-h,-h;-2h;1-Q) + cB (1-Q)^(1+2h) 2F1(1+h,1+h;2+2h;1-Q) at three points (h, Q) (40-digit evaluation, 30 digits)",
  And @@ Table[near[N[FJ[p[[1]], p[[2]]], prec],
     N[(cA Hypergeometric2F1[-h, -h, -2 h, 1 - Q] + cB (1 - Q)^(1 + 2 h) Hypergeometric2F1[1 + h, 1 + h, 2 + 2 h, 1 - Q]) /. {h -> p[[1]], Q -> p[[2]]}, prec], 30],
    {p, {{3/7, 1/3}, {-1/2 + I/3, 1/5}, {5/2 + 3 I, 3/4}}}]];
chk["P2c hence F = (tan(pi hbar)/(2 pi)) (Omega_zz - K_{C+}) as meromorphic functions (the two reductions combined; symbolic)",
  TrueQ[FullSimplify[(cA Hypergeometric2F1[-h, -h, -2 h, 1 - Q] + cB (1 - Q)^(1 + 2 h) Hypergeometric2F1[1 + h, 1 + h, 2 + 2 h, 1 - Q]) -
     (Tan[Pi h]/(2 Pi)) (OmZZ[h, Q] - KCp[h, Q])] == 0]];
(* (ii) the Euler integral of the zero-to-zero thimble: exact in the variable u = (w - Q)/(1 - Q) *)
chk["P2d the zero-to-zero thimble int_Q^1 Lambda^h dw/w equals its closed form: Euler's integral in u = (w-Q)/(1-Q) and Pfaff's transformation (symbolic, 0 < Q < 1, Re h > -1)",
  Module[{eu, cf},
    eu = (1 - Q)^(2 h + 1) Integrate[u^h (1 - u)^h (Q + (1 - Q) u)^(-h - 1), {u, 0, 1}, Assumptions -> 0 < Q < 1 && Re[h] > -1];
    cf = OmZZ[h, Q];
    TrueQ[FullSimplify[eu - cf, 0 < Q < 1 && Re[h] > -1] == 0] ||
    (* fall back: the equality at three rational points of (h, Q) to 25 digits, if FullSimplify does not close the Pfaff step *)
    And @@ Table[near[N[eu /. {h -> p[[1]], Q -> p[[2]]}, prec], N[cf /. {h -> p[[1]], Q -> p[[2]]}, prec], 22], {p, {{-1/3, 1/5}, {2/5, 3/7}, {7/4, 1/2}}}]]];
(* numerics: the integral over w in (Q, 1), the pole-to-pole integral K_{C+} = int_1^infinity (w-1)^(-h-1) ... in the form of lem:E6Iplateau:
   K_{C+}(h, Q) = int_0^1 u^(-h-1) (1-u)^(-h-1) (1 - (1-Q) u)^h du for Re h < 0 *)
numOmZZ[h_, Q_] := nint[lamN[w, Q]^h/w, {w, Q, 1}];
numKCp[h_, Q_] := nint[u^(-h - 1) (1 - u)^(-h - 1) (1 - (1 - Q) u)^h, {u, 0, 1}];
pts = {{-1/2 + I/3, 1/5}, {-3/10 - 7 I/10, 1/2}, {-2/5 + I, 3/4}};
res3 = Table[{p, numOmZZ[p[[1]], p[[2]]], N[OmZZ[p[[1]], p[[2]]], prec], numKCp[p[[1]], p[[2]]], N[KCp[p[[1]], p[[2]]], prec]}, {p, pts}];
Do[Print["  (h, Q) = ", N[r[[1]], 6], ":  Omega_zz num ", N[r[[2]], 16], " closed ", N[r[[3]], 16], ";  K num ", N[r[[4]], 16], " closed ", N[r[[5]], 16]], {r, res3}];
chk["P2e Omega_zz and K_{C+} as integrals agree with their closed forms at three points of the strip -1 < Re hbar < 0 (40-digit NIntegrate, 20 digits)",
  And @@ Table[near[r[[2]], r[[3]], 20] && near[r[[4]], r[[5]], 20], {r, res3}]];
chk["P2f F = (tan(pi hbar)/(2 pi)) (Omega_zz - K_{C+}) numerically between the integrals themselves and 2F1(-h,-h;1;Q) (20 digits)",
  And @@ Table[near[N[FJ[r[[1, 1]], r[[1, 2]]], prec], (Tan[Pi r[[1, 1]]]/(2 Pi)) (r[[2]] - r[[4]]), 20], {r, res3}]];
chk["P2g at hbar = -1/2 the coefficient has a pole and the identity reads Omega_zz = K_{C+}: both equal pi 2F1(1/2,1/2;1;1-Q) (symbolic and at Q = 1/3 numerically)",
  TrueQ[FullSimplify[OmZZ[-1/2, Q] - Pi Hypergeometric2F1[1/2, 1/2, 1, 1 - Q]] == 0] &&
  TrueQ[FullSimplify[KCp[-1/2, Q] - Pi Hypergeometric2F1[1/2, 1/2, 1, 1 - Q]] == 0] &&
  near[numOmZZ[-1/2, 1/3], numKCp[-1/2, 1/3], 20]];
chk["P2h the zero-to-zero thimble converges for Re hbar > 0 and equals the continued closed form at three points of S_+ (20 digits), while K_{C+} has its poles there: simple poles at hbar = 0, 1, 2, 3, ... (the endpoint singularities u^(-h-1), (1-u)^(-h-1) of its Euler integral; the half-integers are regular points)",
  Module[{p3 = {{3/2 + I, 1/5}, {2 + I/2, 1/2}, {5/2 + 3 I, 3/4}}},
    (And @@ Table[near[numOmZZ[p[[1]], p[[2]]], N[OmZZ[p[[1]], p[[2]]], prec], 20], {p, p3}]) &&
    (And @@ Table[TrueQ[Abs[N[1/KCp[h1 + 10^-30, 1/2], prec]] < 10^-15], {h1, {0, 1, 2, 3}}]) &&
    And @@ Table[TrueQ[Abs[N[KCp[h1 + 10^-30, 1/2], prec]] < 10^6], {h1, {1/2, 3/2}}]]];   (* at the exact half-integer 0 * ComplexInfinity is indeterminate; the limit is finite *)
chk["P2i the coefficient tan(pi hbar)/(2 pi) = (q^2 - 1)/(2 pi i (q^2 + 1)): rational in q times the even constant 1/(2 pi i); in S_+ (|q| < 1) it is i/(2 pi) (1 + O(q^2)), one monomial",
  zeroFun[Tan[Pi h]/(2 Pi) - (Exp[2 Pi I h] - 1)/(2 Pi I (Exp[2 Pi I h] + 1))]];
ctrl["the sign of K_{C+} flipped: F = (tan(pi hbar)/(2 pi)) (Omega_zz + K_{C+}) fails at the three points",
  And @@ Table[! near[N[FJ[r[[1, 1]], r[[1, 2]]], prec], (Tan[Pi r[[1, 1]]]/(2 Pi)) (r[[2]] + r[[4]]), 6], {r, res3}]];
ctrl["the coefficient tan(pi hbar)/(2 pi) replaced by tan(pi hbar/2)/(2 pi): fails at the three points",
  And @@ Table[! near[N[FJ[r[[1, 1]], r[[1, 2]]], prec], (Tan[Pi r[[1, 1]]/2]/(2 Pi)) (r[[2]] - r[[4]]), 6], {r, res3}]];

finish["hg-pl"];
