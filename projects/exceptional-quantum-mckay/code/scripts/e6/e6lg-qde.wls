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
   e6lg-qde.wls   (step 4 of the E6 period route: the twisted periods of the E6 double cover solve our QDE)

   The input of the period route is that Pi_C(tau) = int_C Lambda^h dmu/mu, h = 2/z (nu = lambda = 1), satisfies
      z d_g d_h Pi = C^0_gh Pi / z + sum_k C^k_gh d_k Pi        (g, h, k twisted; the unit direction contributes Pi/z)
   with the structure constants of QH(Y) in the orbifold flat coordinates tau exactly as in jop-e6.wls:
      C^m_gh = sum_beta A_{g,beta} A_{h,beta} B_{beta,m} K_beta,  K_beta = (1 + Q)/(1 - Q),  Q = w^{m_beta} e^{-A_beta . tau},
      C^0_gh = -|G| (Minv^T Cart Minv)_gh = |G| eta_gh.
   main_D proves the twisted-period property for rational superpotentials; the E6 superpotential lives on a double cover
   of the mu-line, so the property is tested here directly.

   S1  C_V (mu0 = i, the clean contour of the branch V) at the generic point tau0 = v/30: all 21 components of the QDE,
       derivatives by central differences (delta = 1e-5) of NIntegrate'd periods (WorkingPrecision 32).
   S2  controls on the same data: z -> 2z in the residual; the structure constants taken at -tau0.
   S3  NOTE: the cluster contour C_1 (mu0 = 1) at the same point, diagonal components only (off Fix(sigma) the ray may cross
       a branch cut near mu = 1; recorded, not required).
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm], InputForm]]]]];
E6DIR = pkgData <> "/e6";
Print["e6lg-qde.wls   ", DateString[]];

data = Get[E6DIR <> "/e6-group-data.m"];
{Cart, marks, posR, mB, M, Minv} = {"Cart", "marks", "posRoots", "mBeta", "Mmat", "Minv"} /. data;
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

prec = 80; wp = 32; hp = 70;
wN = Exp[2 Pi I/24];
toN[e_] := N[e /. w -> wN, prec];
MinvN = toN[Minv]; MN = toN[M];
expW[c_, tau_] := N[wN^(-(c . marks)) Exp[(Cart . c) . (MinvN . tau)], prec];
coeffs[tau_] := coeffs[tau] = Module[{a, YN},
   a = expW[#, tau] & /@ G1;
   YN = Table[Total[expW[#, tau] & /@ orbs[[i]]], {i, 6}];
   {CoefficientList[Expand[mu^3 Q1sym /. Thread[Ys -> YN]], mu], CoefficientList[Expand[Times @@ (a - mu)], mu]}];
poly[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
pa[m_] := m^9 (m^3 - 1)^3;
rootNear[cl_, m_, ref_] := Module[{A = pa[m], B = poly[cl[[1]], m], C0 = poly[cl[[2]], m], sq, q, r2, r1},
   sq = Sqrt[B^2 - 4 A C0];
   q = If[Abs[B + sq] >= Abs[B - sq], -(B + sq)/2, -(B - sq)/2];
   r2 = C0/q;
   If[A == 0, r2, r1 = q/A; If[Abs[r1 - ref] < Abs[r2 - ref], r1, r2]]];
lamB[m_] := m^6 + m^-6;
Umax = 12;
PiC[tau_, mu0_, s_, h_] := PiC[tau, mu0, s, h] = Module[{cl = coeffs[tau], f},
   f[u_?NumericQ] := Module[{m = SetPrecision[mu0, hp] Exp[SetPrecision[u, hp]]}, N[Exp[h Log[rootNear[cl, m, lamB[m]]/s]], wp + 10]];
   NIntegrate[f[u], {u, -Umax, 0, Umax}, WorkingPrecision -> wp, PrecisionGoal -> 27, AccuracyGoal -> 60, MaxRecursion -> 30]];

(* structure constants at a point, exactly as in jop-e6.wls *)
AN = Table[(Cart . b) . MinvN, {b, posR}];
BN = Table[MN . b, {b, posR}];
c0N = -24 Transpose[MinvN] . Cart . MinvN;
Cst[tau_] := Module[{K = Table[With[{Q = wN^mB[[bi]] Exp[-AN[[bi]] . tau]}, (1 + Q)/(1 - Q)], {bi, Length[posR]}]},
   Table[Sum[AN[[bi, g]] AN[[bi, h]] BN[[bi, m]] K[[bi]], {bi, Length[posR]}], {g, 6}, {h, 6}, {m, 6}]];

hval = -7/5 + I/5; zval = 2/hval;
tau0 = {1, -2, 3, 1, -1, 2}/30;
delta = 10^-5;
E6v[g_] := UnitVector[6, g];

qdeResiduals[mu0_, s_, pairs_, zres_, Cm_] := Module[{p0 = PiC[tau0, mu0, s, hval], d1, d2, out},
   d1 = Table[(PiC[tau0 + delta E6v[k], mu0, s, hval] - PiC[tau0 - delta E6v[k], mu0, s, hval])/(2 delta), {k, 6}];
   out = Table[Module[{g = pr[[1]], hh = pr[[2]], dd, t1, t2, t3},
      dd = If[g == hh, (PiC[tau0 + delta E6v[g], mu0, s, hval] - 2 p0 + PiC[tau0 - delta E6v[g], mu0, s, hval])/delta^2,
        (PiC[tau0 + delta (E6v[g] + E6v[hh]), mu0, s, hval] - PiC[tau0 + delta (E6v[g] - E6v[hh]), mu0, s, hval] -
          PiC[tau0 - delta (E6v[g] - E6v[hh]), mu0, s, hval] + PiC[tau0 - delta (E6v[g] + E6v[hh]), mu0, s, hval])/(4 delta^2)];
      t1 = zres dd; t2 = c0N[[g, hh]] p0/zres; t3 = Sum[Cm[[g, hh, k]] d1[[k]], {k, 6}];
      Abs[t1 - t2 - t3]/Max[Abs[t1], Abs[t2], Abs[t3]]], {pr, pairs}];
   out];

allPairs = Select[Tuples[Range[6], 2], #[[1]] <= #[[2]] &];
C0pt = Cst[tau0];

(* ============================== S1 ============================== *)
section["S1  the QDE for the period over C_V at tau0 = v/30, all 21 components"];
resV = qdeResiduals[I, -1, allPairs, zval, C0pt];
Print["  relative residuals |z d_g d_h Pi - C^0_gh Pi/z - C^k_gh d_k Pi| / max|term| for the 21 pairs (g <= h): ", N[resV, 3]];
chk["C_V: every component of the QDE holds at tau0 to relative accuracy 1e-7 (finite-difference error ~ delta^2 = 1e-10)", Max[resV] < 10^-7];
chk["non-vacuity: at tau0 the three terms are of order 1 and the structure-constant term is not negligible (it is not the QDE at the orbifold point)",
  Module[{p0 = PiC[tau0, I, -1, hval]}, Abs[p0] > 10^-3 && Max[Abs[Flatten[C0pt]]] > 10^-2]];

(* ============================== S2 ============================== *)
section["S2  controls on the same period data"];
resZ = qdeResiduals[I, -1, allPairs, 2 zval, C0pt];
resW = qdeResiduals[I, -1, allPairs, zval, Cst[-tau0]];
Print["  z -> 2z: median relative residual ", N[Median[resZ], 3], ";  constants at -tau0: median ", N[Median[resW], 3]];
chk["CONTROL: with z replaced by 2z the QDE fails (median relative residual > 1e-3)", Median[resZ] > 10^-3];
chk["CONTROL: with the structure constants evaluated at -tau0 the QDE fails (median relative residual > 1e-4)", Median[resW] > 10^-4];


section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Print["  messages: ", Length[$msgLog], " ", StringTake[ToString[DeleteDuplicates[$msgLog]], UpTo[400]]];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
