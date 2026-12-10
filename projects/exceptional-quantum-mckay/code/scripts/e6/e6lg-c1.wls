#!/usr/bin/env wolframscript
(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];
(* ::Package:: *)

(* ==========================================================================
   e6lg-c1.wls   (step 5 of the E6 period route: the cluster contour C_1 on the sigma-fixed locus)

   Fix(sigma) = span(e_[-1], e_[4], d3, d6), d3 = e_[3] + e_[3'], d6 = e_[6] + e_[6'] (tau_[3'] = tau_[3], tau_[6'] = tau_[6]).
   On Fix(sigma) the three weights of the 27 with phase 1 at the orbifold point have vanishing linear forms, so three
   eigenvalues stay equal to 1 and the curve P = pa Lambda^2 + pb Lambda + pc keeps the factor (mu - 1)^3 (e6lg-c1diag.wls).
   The contour C_1: mu = e^u, u real, on the sheet continuing Lambda_B = mu^6 + mu^-6, computed from the REDUCED quadratic
   P/(mu-1)^3, which is regular at mu = 1 with distinct roots near +-2.

   S1  exact: ell(omega).d = 0 on the phase-1 weights for the four spanning directions; hence for every tau in Fix(sigma).
       numerical, at a generic point of Fix(sigma): (mu-1)^3 divides pa, pb, pc (remainders ~ 0) and the reduced quadratic
       at mu = 1 has two distinct roots.
   S2  C_1 at tau = 0 = the Beta integral; along e_[-1], e_[4], d3, d6: central differences (real and imaginary steps) of log Pi
       equal the Beta read-off, and the one-sided differences agree (differentiation under the integral sign on Fix(sigma)).
       The read-off values: w_d = 1, 6, -4, -4 (the common values of 1' and 1'').
   S3  the QDE restricted to Fix(sigma) for Pi_{C_1} at a generic tau0 in Fix(sigma): for g, h in {e_[-1], e_[4], d3, d6},
       z d_g d_h Pi = C^0_gh Pi/z + C^[-1]_gh d_[-1] Pi + C^[4]_gh d_[4] Pi + C^[3]_gh d_d3 Pi + C^[6]_gh d_d6 Pi,
       (on Fix(sigma) C^[3] = C^[3'] and C^[6] = C^[6']), all 10 pairs; controls z -> 2z and constants at -tau0.
   S4  control: along e_[3] alone (transverse) the curve is NOT divisible by (mu-1)^3.
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm], InputForm]]]]];
E6DIR = pkgData <> "/e6";
Print["e6lg-c1.wls   ", DateString[]];

data = Get[E6DIR <> "/e6-group-data.m"];
{Cart, marks, posR, mB, M, Minv} = {"Cart", "marks", "posRoots", "mBeta", "Mmat", "Minv"} /. data;
redw[e_] := PolynomialRemainder[Expand[e], w^8 - w^4 + 1, w];
refl[i_][v_] := v - (Cart . v)[[i]] UnitVector[6, i];
orbit[v0_] := FixedPoint[Union[#, Flatten[Table[refl[i] /@ #, {i, 6}], 1]] &, {v0}];
fw = Inverse[Cart]; orbs = orbit /@ fw; G1 = orbs[[1]];
Ys = {Y1, Y2, Y3, Y4, Y5, Y6};
q1c = {1, 0, -2 Y1, 3 Y6 + 20, Y1^2 - 2 Y2 - 13 Y5, -(Y6 Y1 + 9 Y1 + Y4), 2 Y3 + 12 Y1 Y5 - 21 Y6 - 150,
   5 Y2 - 10 Y1^2 - Y4 Y1 + 24 Y5 - Y5 Y6, Y5 Y1^2 + 3 Y6 Y1 + 26 Y1 - 13 Y5^2 + Y4 - 2 Y2 Y5,
   6 Y5 Y1 - Y1^3 + 3 Y2 Y1 - 6 Y3 + 3 Y4 Y5 + 48 Y6 + 343, 4 Y5 - 4 Y1^2 - 2 Y5^2 Y1 - Y4 Y1 - 3 Y2 + 3 Y5 Y6,
   2 Y5 Y1^2 - 3 Y6 Y1 - 4 Y1 + 4 Y5^2 + 3 Y4 + Y2 Y5, Y5^3 - 6 Y1 Y5 - 3 Y4 Y5 - 3 Y1 Y2 + 6 Y3 - 48 Y6 - 343,
   13 Y1^2 - Y5^2 Y1 + 2 Y4 Y1 - Y2 - 26 Y5 - 3 Y5 Y6, 10 Y5^2 + Y2 Y5 - 24 Y1 - 5 Y4 + Y1 Y6, -2 Y3 - 12 Y1 Y5 + 21 Y6 + 150,
   Y2 + 9 Y5 + Y5 Y6, -Y5^2 + 13 Y1 + 2 Y4, -3 Y6 - 20, 2 Y5, 0, -1};
Q1sym = Sum[q1c[[k + 1]] mu^k, {k, 0, 21}];

e1 = UnitVector[6, 1]; e2 = UnitVector[6, 2]; d3 = UnitVector[6, 3] + UnitVector[6, 4]; d6 = UnitVector[6, 5] + UnitVector[6, 6];
basis = {e1, e2, d3, d6}; bName = {"[-1]", "[4]", "d3", "d6"};

(* ============================== S1 ============================== *)
section["S1  the persistent triple collision at mu = 1 on Fix(sigma)"];
phase1 = Select[G1, Mod[-(# . marks), 24] == 0 &];
chk["exact: the three phase-1 weights have ell(omega).d = 0 for d = e_[-1], e_[4], d3, d6, hence on all of Fix(sigma); along e_[3] alone they do not",
  Length[phase1] == 3 && AllTrue[Flatten[Table[redw[(Cart . c) . (Minv . d)], {c, phase1}, {d, basis}]], # === 0 &] &&
   ! AllTrue[Table[redw[(Cart . c) . (Minv . UnitVector[6, 3])], {c, phase1}], # === 0 &]];

prec = 80; wp = 32; hp = 70;
wN = Exp[2 Pi I/24];
MinvN = N[Minv /. w -> wN, prec]; MN = N[M /. w -> wN, prec];
expW[c_, tau_] := N[wN^(-(c . marks)) Exp[(Cart . c) . (MinvN . tau)], prec];
reduced[tau_] := reduced[tau] = Module[{a, YN, pb, pc, pa = Expand[mu^9 (mu^3 - 1)^3], qr},
   a = expW[#, tau] & /@ G1; YN = Table[Total[expW[#, tau] & /@ orbs[[i]]], {i, 6}];
   pb = Expand[mu^3 Q1sym /. Thread[Ys -> YN]]; pc = Expand[Times @@ (a - mu)];
   qr = PolynomialQuotientRemainder[#, (mu - 1)^3, mu] & /@ {pa, pb, pc};
   <|"q" -> (CoefficientList[#[[1]], mu] & /@ qr), "rem" -> Max[Append[Abs[Flatten[CoefficientList[#[[2]], mu] & /@ qr]], 0]]|>];
poly[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
tauG = {1, -2, 3, 3, -1, -1}/30;        (* a generic point of Fix(sigma) *)
Module[{r = reduced[tauG], A1, B1, C1, disc},
  {A1, B1, C1} = poly[#, SetPrecision[1, hp]] & /@ r["q"];
  disc = B1^2 - 4 A1 C1;
  Print["  at tauG in Fix(sigma): max remainder of pa, pb, pc mod (mu-1)^3 = ", N[r["rem"], 3], ";  reduced quadratic at mu = 1: ", N[A1, 6], " L^2 + ", N[B1, 6], " L + ", N[C1, 6],
   ",  roots ", N[{(-B1 + Sqrt[disc])/(2 A1), (-B1 - Sqrt[disc])/(2 A1)}, 8]];
  chk["on Fix(sigma) (generic point tauG = (1,-2,3,3,-1,-1)/30): (mu-1)^3 divides pa, pb, pc to 1e-60, and the reduced quadratic at mu = 1 has two distinct roots",
   r["rem"] < 10^-60 && Abs[disc] > 10^-2]];
chk["control: off Fix(sigma), at tau = (1,-2,3,1,-1,2)/30, (mu-1)^3 does not divide pc (remainder > 1e-10)", reduced[{1, -2, 3, 1, -1, 2}/30]["rem"] > 10^-10];

(* the sheet continuing Lambda_B, from the reduced quadratic *)
rootNear[qs_, m_, ref_] := Module[{A = poly[qs[[1]], m], B = poly[qs[[2]], m], C0 = poly[qs[[3]], m], sq, q, r1, r2},
   sq = Sqrt[B^2 - 4 A C0];
   q = If[Abs[B + sq] >= Abs[B - sq], -(B + sq)/2, -(B - sq)/2];
   r2 = C0/q; r1 = q/A;
   If[Abs[r1 - ref] < Abs[r2 - ref], r1, r2]];
lamB[m_] := m^6 + m^-6;
Umax = 12;
Pi1[tau_, h_] := Pi1[tau, h] = Module[{qs = reduced[tau]["q"], f},
   f[u_?NumericQ] := Module[{m = Exp[SetPrecision[u, hp]]}, N[Exp[h Log[rootNear[qs, m, lamB[m]]]], wp + 10]];
   NIntegrate[f[u], {u, -Umax, 0, Umax}, WorkingPrecision -> wp, PrecisionGoal -> 27, AccuracyGoal -> 60, MaxRecursion -> 30]];

hval = -7/5 + I/5; zval = 2/hval;
naiveBeta[terms_, mu0_, s_, h_] := Module[{rho = -h/2},
   -(1/s) Sum[t[[2]] mu0^t[[1]] Gamma[rho + (1 + t[[1]]/6)/2] Gamma[rho + (1 - t[[1]]/6)/2], {t, terms}]/Gamma[rho]^2];
insBasis = {{{0, 1}}, {{3, 3}, {-3, 3}}, {{-2, -2}, {2, -2}}, {{-4, -2}, {4, -2}}};    (* iota_B along e_[-1], e_[4], d3, d6 *)
wd = {1, 6, -4, -4};

(* ============================== S2 ============================== *)
section["S2  C_1 on Fix(sigma): value at 0 and differentiation under the integral sign"];
Module[{p0 = Pi1[ConstantArray[0, 6], hval], betaPi0 = (1/6) Gamma[-hval/2]^2/(2 Gamma[-hval]), delta = 10^-6, rows},
  Print["  Pi_1(0) = ", N[p0, 12], ";  Beta ", N[betaPi0, 12]];
  chk["Pi_{C_1}(0) from the reduced curve equals the Beta integral", Abs[p0/betaPi0 - 1] < 10^-20];
  rows = Table[Module[{d = basis[[j]], pp, pm, pip, pim, cd, cdi, o1, o2, nv, tgt},
      pp = Pi1[delta d, hval]; pm = Pi1[-delta d, hval]; pip = Pi1[I delta d, hval]; pim = Pi1[-I delta d, hval];
      cd = (pp - pm)/(2 delta p0); cdi = (pip - pim)/(2 I delta p0); o1 = (pp - p0)/(delta p0); o2 = (p0 - pm)/(delta p0);
      nv = naiveBeta[insBasis[[j]], 1, 1, hval];
      tgt = -wd[[j]] Gamma[-hval/2 + {1/2, 1/4, 1/3, 1/6}[[j]]] Gamma[-hval/2 + 1 - {1/2, 1/4, 1/3, 1/6}[[j]]]/Gamma[-hval/2]^2;
      Print["  ", bName[[j]], ": Beta read-off ", N[nv, 10], ";  target (w_d/z) Gamma Gamma/(rho Gamma^2) with w_d = ", wd[[j]], ": ", N[tgt, 10],
       ";  central (real) ", N[cd, 10], ";  central (imag) ", N[cdi, 10], ";  |one-sided difference| ", N[Abs[o1 - o2], 3]];
      {Abs[nv - tgt], Abs[cd - nv], Abs[cdi - nv], Abs[o1 - o2]}], {j, 4}];
  chk["the Beta read-off on C_1 equals the master-identity target (w_d/z) Gamma(rho+f1)Gamma(rho+f2)/(rho Gamma(rho)^2) with w_d = 1, 6, -4, -4 (the common values of 1' and 1'')",
   Max[rows[[All, 1]]] < 10^-20];
  chk["C_1 on Fix(sigma): central differences along real and imaginary steps equal the read-off to 1e-9 along e_[-1], e_[4], d3, d6, and the one-sided differences agree to 1e-4 (no corner)",
   Max[rows[[All, 2]]] < 10^-9 && Max[rows[[All, 3]]] < 10^-9 && Max[rows[[All, 4]]] < 10^-4]];

(* ============================== S3 ============================== *)
section["S3  the QDE restricted to Fix(sigma) for Pi_{C_1} at a generic point"];
AN = Table[(Cart . b) . MinvN, {b, posR}]; BN = Table[MN . b, {b, posR}];
c0N = -24 Transpose[MinvN] . Cart . MinvN;
Cst[tau_] := Module[{K = Table[With[{Q = wN^mB[[bi]] Exp[-AN[[bi]] . tau]}, (1 + Q)/(1 - Q)], {bi, Length[posR]}]},
   Table[Sum[AN[[bi, g]] AN[[bi, hh]] BN[[bi, m]] K[[bi]], {bi, Length[posR]}], {g, 6}, {hh, 6}, {m, 6}]];
Module[{tau0 = tauG, delta = 10^-5, p0, d1, pairs, res, resZ, resW, Cm = Cst[tauG], CmW = Cst[-tauG], bil, c0b, cmb, resid},
  p0 = Pi1[tau0, hval];
  d1 = Table[(Pi1[tau0 + delta basis[[j]], hval] - Pi1[tau0 - delta basis[[j]], hval])/(2 delta), {j, 4}];
  (* bilinear extension: for basis vectors u, v: C^0(u,v) = u.c0.v, C^m(u,v) = sum_gh u_g v_h C^m_gh *)
  c0b[u_, v_] := u . c0N . v;
  cmb[Cx_, u_, v_, m_] := Sum[u[[g]] v[[hh]] Cx[[g, hh, m]], {g, 6}, {hh, 6}];
  pairs = Select[Tuples[Range[4], 2], #[[1]] <= #[[2]] &];
  resid[zz_, Cx_] := Table[Module[{u = basis[[pr[[1]]]], v = basis[[pr[[2]]]], dd, t1, t2, t3, sym},
      dd = If[pr[[1]] == pr[[2]], (Pi1[tau0 + delta u, hval] - 2 p0 + Pi1[tau0 - delta u, hval])/delta^2,
        (Pi1[tau0 + delta (u + v), hval] - Pi1[tau0 + delta (u - v), hval] - Pi1[tau0 - delta (u - v), hval] + Pi1[tau0 - delta (u + v), hval])/(4 delta^2)];
      sym = Max[Abs[cmb[Cx, u, v, 3] - cmb[Cx, u, v, 4]], Abs[cmb[Cx, u, v, 5] - cmb[Cx, u, v, 6]]];
      t1 = zz dd; t2 = c0b[u, v] p0/zz;
      t3 = cmb[Cx, u, v, 1] d1[[1]] + cmb[Cx, u, v, 2] d1[[2]] + cmb[Cx, u, v, 3] d1[[3]] + cmb[Cx, u, v, 5] d1[[4]];
      {Abs[t1 - t2 - t3]/Max[Abs[t1], Abs[t2], Abs[t3]], sym}], {pr, pairs}];
  res = resid[zval, Cm];
  Print["  relative residuals for the 10 pairs: ", N[res[[All, 1]], 3], ";  max |C^[3] - C^[3']|, |C^[6] - C^[6']| on these pairs at tauG: ", N[Max[res[[All, 2]]], 3]];
  chk["on Fix(sigma) the structure constants are sigma-symmetric (C^[3] = C^[3'], C^[6] = C^[6'] for products of Fix(sigma) directions), so the restricted system closes",
   Max[res[[All, 2]]] < 10^-30];
  chk["Pi_{C_1} satisfies the QDE restricted to Fix(sigma) at tauG: all 10 components to relative accuracy 1e-7", Max[res[[All, 1]]] < 10^-7];
  resZ = resid[2 zval, Cm][[All, 1]]; resW = resid[zval, CmW][[All, 1]];
  Print["  controls: z -> 2z median ", N[Median[resZ], 3], ";  constants at -tauG median ", N[Median[resW], 3]];
  chk["CONTROLS: z -> 2z and constants at -tauG both break the restricted QDE (median relative residual > 1e-4)", Median[resZ] > 10^-4 && Median[resW] > 10^-4]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Print["  messages: ", Length[$msgLog], " ", StringTake[ToString[DeleteDuplicates[$msgLog]], UpTo[400]]];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
