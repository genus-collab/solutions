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
   e6lg-periods.wls   (step 3 of the E6 period route: the periods themselves, numerically)

   Twisted periods Pi_C(tau) = int_C Lambda(mu; tau)^h dmu/mu of the E6 LG model
   P = Q + Lambda mu^3 Q^[1] + Lambda^2 mu^9 (mu^3-1)^3 (validated in e6lg-curve.wls), X = x + xi, x = Minv tau,
   on rays mu = mu0 e^u through critical points of the component Lambda_B = mu^6 + mu^-6 at the orbifold point,
   Lambda taken on the sheet continuing Lambda_B.

   C_V : mu0 = i  (the isolated critical point of the branch V; Lambda_0 = -2 cosh 6u)
   C_1 : mu0 = 1  (the cluster {1', 1''} on the triple line mu^3 = 1; Lambda_0 = 2 cosh 6u)

   S1  the insertions: d Lambda/d tau_c on the rays, by finite differences, equal the exact Laurent monomials of
       e6lg-op.wls:  1, 3(mu^3 + mu^-3), -2 mu^-2, -2 mu^2, -2 mu^-4, -2 mu^4  (c = [-1],[4],[3],[3'],[6],[6']).
   S2  Pi at tau = 0 against the Beta closed form; the naive logarithmic derivatives (Beta read-off) against
       NIntegrate of h int Lambda_0^{h-1} iota du / int Lambda_0^h du.
   S3  C_V: in all six directions, the central differences of log Pi along real and imaginary steps equal the naive
       derivative (so differentiation under the integral sign is permitted there), and the one-sided differences agree.
   S4  C_1: along the sigma-symmetric directions d3 = [3]+[3'], d6 = [6]+[6'] (and along [-1], [4]) the same holds;
       along the transverse direction [3] alone it does not (a corner), as for D4's C_+.
   Numerical, WorkingPrecision 30.  PASS/FAIL per check.
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm], InputForm]]]]];
E6DIR = pkgData <> "/e6";
Print["e6lg-periods.wls   ", DateString[]];

data = Get[E6DIR <> "/e6-group-data.m"];
{Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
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

prec = 80; wp = 30; hp = 70;                           (* coefficients at 80 digits; the integrand's root extraction at 70 *)
wN = Exp[2 Pi I/24];
MinvN = N[Minv /. w -> wN, 80];
expW[c_, tau_] := N[wN^(-(c . marks)) Exp[(Cart . c) . (MinvN . tau)], prec];
coeffs[tau_] := coeffs[tau] = Module[{a, YN},
   a = expW[#, tau] & /@ G1;
   YN = Table[Total[expW[#, tau] & /@ orbs[[i]]], {i, 6}];
   {CoefficientList[Expand[mu^3 Q1sym /. Thread[Ys -> YN]], mu], CoefficientList[Expand[Times @@ (a - mu)], mu]}];
poly[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
pa[m_] := m^9 (m^3 - 1)^3;
(* the root of pa L^2 + pb L + pc = 0 nearest to ref, computed stably *)
rootNear[cl_, m_, ref_] := Module[{A = pa[m], B = poly[cl[[1]], m], C0 = poly[cl[[2]], m], sq, q, r2, r1},
   sq = Sqrt[B^2 - 4 A C0];
   q = If[Abs[B + sq] >= Abs[B - sq], -(B + sq)/2, -(B - sq)/2];
   r2 = C0/q;
   (* no threshold on A: near mu^3 = 1 both A and B can be tiny, and then both roots are +-sqrt(-C0/A); only A == 0 exactly is special *)
   If[A == 0, r2, r1 = q/A; If[Abs[r1 - ref] < Abs[r2 - ref], r1, r2]]];
lamB[m_] := m^6 + m^-6;
Umax = 12;
PiC[tau_, mu0_, s_, h_] := Module[{cl = coeffs[tau], zero = (Max[Abs[tau]] == 0), f},
   (* at tau = 0 the sheet is Lambda_B itself (on mu^3 = 1 all three coefficients vanish there); otherwise the root is extracted at hp digits *)
   f[u_?NumericQ] := Module[{m = SetPrecision[mu0, hp] Exp[SetPrecision[u, hp]], L},
      L = If[zero, lamB[m], rootNear[cl, m, lamB[m]]];
      N[Exp[h Log[L/s]], wp + 10]];
   NIntegrate[f[u], {u, -Umax, 0, Umax}, WorkingPrecision -> wp, PrecisionGoal -> 24, AccuracyGoal -> 40, MaxRecursion -> 30]];
ins = {{{0, 1}}, {{3, 3}, {-3, 3}}, {{-2, -2}}, {{2, -2}}, {{-4, -2}}, {{4, -2}}};    (* iota_B[c] = sum co mu^n *)
dirName = {"[-1]", "[4]", "[3]", "[3']", "[6]", "[6']"};
naiveBeta[terms_, mu0_, s_, h_] := Module[{rho = -h/2},
   -(1/s) Sum[t[[2]] mu0^t[[1]] Gamma[rho + (1 + t[[1]]/6)/2] Gamma[rho + (1 - t[[1]]/6)/2], {t, terms}]/Gamma[rho]^2];

hval = -7/5 + I/5;
delta = 10^-7;

(* ============================== S1 ============================== *)
section["S1  the insertions by finite differences of Lambda on the rays"];
Module[{pts = {I 7/10, I 13/10, Exp[3/10] Exp[I 2/5], 6/5, 4/5}, errs},
  errs = Table[Module[{cp = coeffs[delta UnitVector[6, c]], cm = coeffs[-delta UnitVector[6, c]], m = N[mm, prec], fd, ex},
      fd = (rootNear[cp, m, lamB[m]] - rootNear[cm, m, lamB[m]])/(2 delta);
      ex = Sum[t[[2]] m^t[[1]], {t, ins[[c]]}];
      Abs[fd - ex]], {c, 6}, {mm, pts}];
  Print["  max |finite difference - iota_B[c](mu)| over five points on and off the rays, per direction: ", N[Max /@ errs, 3]];
  chk["the exact insertions iota_B[c] of e6lg-op.wls agree with d Lambda/d tau_c on the B-sheet to O(delta^2) (< 1e-10) in all six directions", Max[errs] < 10^-10]];

(* ============================== S2 ============================== *)
section["S2  Pi at tau = 0 and the naive derivatives"];
Module[{pi0V, pi0C, betaPi0, nV, nC},
  pi0V = PiC[ConstantArray[0, 6], I, -1, hval];
  pi0C = PiC[ConstantArray[0, 6], 1, 1, hval];
  betaPi0 = (1/6) Gamma[-hval/2]^2/(2 Gamma[-hval]);     (* int (2 cosh 6u)^h du = (1/6) G(-h, 0) *)
  Print["  Pi_V(0) = ", N[pi0V, 12], ",  Pi_1(0) = ", N[pi0C, 12], ",  Beta closed form ", N[betaPi0, 12]];
  chk["at tau = 0 both periods equal the Beta integral (1/6) Gamma(-h/2)^2/(2 Gamma(-h)) (the phases s^h removed)", Abs[pi0V/betaPi0 - 1] < 10^-20 && Abs[pi0C/betaPi0 - 1] < 10^-20];
  nV = Table[Module[{num = hval NIntegrate[Exp[(hval - 1) Log[2 Cosh[6 u]]] Sum[t[[2]] (I Exp[u])^t[[1]], {t, ins[[c]]}]/(-1), {u, -Umax, 0, Umax}, WorkingPrecision -> wp, PrecisionGoal -> 24, AccuracyGoal -> 22]},
      num/pi0V], {c, 6}];
  chk["the Beta read-off -(1/s) sum co mu0^n Gamma(rho+(1+n/6)/2)Gamma(rho+(1-n/6)/2)/Gamma(rho)^2 equals the direct integral h int Lambda_0^{h-1} iota du / Pi(0) on C_V, all six directions (the [4] integral vanishes by oddness)",
   Max[Abs[nV - Table[naiveBeta[ins[[c]], I, -1, hval], {c, 6}]]] < 10^-15]];

(* ============================== S3 ============================== *)
section["S3  C_V: differentiation under the integral sign, all six directions"];
Module[{p0 = PiC[ConstantArray[0, 6], I, -1, hval], rows},
  rows = Table[Module[{e = UnitVector[6, c], pp, pm, pip, pim, cd, cdi, one1, one2, nv},
      pp = PiC[delta e, I, -1, hval]; pm = PiC[-delta e, I, -1, hval]; pip = PiC[I delta e, I, -1, hval]; pim = PiC[-I delta e, I, -1, hval];
      cd = (pp - pm)/(2 delta p0); cdi = (pip - pim)/(2 I delta p0);
      one1 = (pp - p0)/(delta p0); one2 = (p0 - pm)/(delta p0);
      nv = naiveBeta[ins[[c]], I, -1, hval];
      Print["  ", dirName[[c]], ": naive ", N[nv, 10], "  central(real) ", N[cd, 10], "  central(imag) ", N[cdi, 10], "  |one-sided difference| ", N[Abs[one1 - one2], 3]];
      {Abs[cd - nv], Abs[cdi - nv], Abs[one1 - one2]}], {c, 6}];
  chk["C_V: central differences along real and imaginary steps equal the naive (Beta) derivative to 1e-10 in all six directions, and the two one-sided differences differ only by O(delta) (< 1e-5)",
   Max[rows[[All, 1]]] < 10^-10 && Max[rows[[All, 2]]] < 10^-10 && Max[rows[[All, 3]]] < 10^-5];
  chk["non-vacuity: the naive derivatives along [3], [6] on C_V are nonzero and differ from each other", Abs[naiveBeta[ins[[3]], I, -1, hval]] > 10^-3 && Abs[naiveBeta[ins[[3]], I, -1, hval] - naiveBeta[ins[[5]], I, -1, hval]] > 10^-3]];

(* ============================== S4 ============================== *)
section["S4  C_1 (the cluster {1', 1''} at mu = 1): the sigma-symmetric directions versus a transverse one"];
If[MemberQ[Rest[$ScriptCommandLine], "noS4"],
 Print["  S4 skipped (argument noS4): on C_1 before the division by (mu-1)^3 it does not complete in 2400 s; it is superseded by e6lg-c1.wls"],
Module[{p0 = PiC[ConstantArray[0, 6], 1, 1, hval], dirs, res},
  dirs = {{"[-1]", UnitVector[6, 1], ins[[1]]}, {"[4]", UnitVector[6, 2], ins[[2]]},
    {"d3 = [3]+[3']", UnitVector[6, 3] + UnitVector[6, 4], Join[ins[[3]], ins[[4]]]}, {"d6 = [6]+[6']", UnitVector[6, 5] + UnitVector[6, 6], Join[ins[[5]], ins[[6]]]},
    {"[3] alone (transverse)", UnitVector[6, 3], ins[[3]]}};
  res = Table[Module[{e = d[[2]], pp, pm, pip, pim, cd, cdi, one1, one2, nv},
      pp = PiC[delta e, 1, 1, hval]; pm = PiC[-delta e, 1, 1, hval]; pip = PiC[I delta e, 1, 1, hval]; pim = PiC[-I delta e, 1, 1, hval];
      cd = (pp - pm)/(2 delta p0); cdi = (pip - pim)/(2 I delta p0);
      one1 = (pp - p0)/(delta p0); one2 = (p0 - pm)/(delta p0);
      nv = naiveBeta[d[[3]], 1, 1, hval];
      Print["  ", d[[1]], ": naive ", N[nv, 10], "  central(real) ", N[cd, 10], "  central(imag) ", N[cdi, 10], "  one-sided (+,-) ", N[{one1, one2}, 8]];
      {d[[1]], Abs[cd - nv], Abs[cdi - nv], Abs[one1 - one2]}], {d, dirs}];
  chk["C_1: along [-1], [4], d3 and d6 the central differences (real and imaginary steps) equal the naive derivative to 1e-8 and the one-sided differences agree to 1e-5",
   AllTrue[Take[res, 4], #[[2]] < 10^-8 && #[[3]] < 10^-8 && #[[4]] < 10^-5 &]];
  Print["  transverse [3] on C_1: |central - naive| = ", N[res[[5, 2]], 3], ", |one-sided difference| = ", N[res[[5, 4]], 3], "  (a corner or a mismatch is expected here)"]]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Print["  messages: ", Length[$msgLog], " ", StringTake[ToString[DeleteDuplicates[$msgLog]], UpTo[400]]];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
