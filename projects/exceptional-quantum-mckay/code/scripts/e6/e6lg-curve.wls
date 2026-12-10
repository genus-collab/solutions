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
   e6lg-curve.wls   (step 1 of the E6 period route)

   The Brini--Ma--Strachan Landau--Ginzburg mirror of the E6 resolution, rebuilt in the conventions of the
   E6 pipeline and tested against it.  BMS (arXiv:2501.05753, eq:shiftfun, Example "LG mirror symmetry for the
   E6 du Val resolution"): Q = prod_{omega in W(omega_1)} (e^{<omega,X>} - mu), the characteristic polynomial in the
   27, is a polynomial in the Weyl-orbit sums Y_1..Y_6, and the curve is Q with Y_3 -> Y_3 - Lambda (the marked node
   is the trivalent node 3); Lambda = lambda e^{-s_7/(2 nu)}, and we sit at s_7 = 0.

   S0  data; weight systems.
   S1  Q^[1] as printed in BMS (all 22 coefficients), and its reflection symmetry.
   S2  EXACT, at three regular rational points of the torus: dQ/dY_3 (by the Jacobian of the orbit sums) = -mu^3 Q^[1],
       i.e. the printed lambda-term lacks a factor mu^3; and BMS's relations W_2 = Y_2 + 5 Y_5, W_3 = Y_3 + 4 Y_1 Y_5 - 9 Y_6 - 63.
   S3  the shift itself, numerically: Q at a torus point g' with Y(g') = Y(g) - Lambda e_3 (found by Newton) equals
       Q + Lambda mu^3 Q^[1] + Lambda^2 mu^9 (mu^3-1)^3 (so Q is exactly quadratic in Y_3).
   S4  EXACT at the orbifold point X = xi: Y = (0,0,-6,0,0,-8), Q = (1-mu^3)^3 (1+mu^6)(1+mu^12),
       Q^[1] = (1-mu^3)^5 (1+mu^3+mu^6), and P = -mu^9 (1-mu^3)^3 (Lambda + mu^3 + mu^-3)(Lambda - mu^6 - mu^-6).
   S5  the critical values near the orbifold point versus the seven eikonal solutions L_alpha of e6-jets-NJ6.m:
       2 log(Lambda_crit(tau)/Lambda_crit(0)) = L_alpha(tau) + O(tau^6), for X = x + xi and, as a control, X = -(x + xi).
   PASS/FAIL per check; exit 0 iff all pass.
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm], InputForm]]]]];
E6DIR = pkgData <> "/e6";
Print["e6lg-curve.wls   ", $Version, "   ", DateString[]];

(* ============================== S0 ============================== *)
section["S0  data and weight systems"];
data = Get[E6DIR <> "/e6-group-data.m"];
{irrNames, classNames, clSize, dims, chi, nodeChar, Cart, marks, posR, mB, M, Minv} =
  {"irrNames", "classNames", "clSize", "dims", "chi", "nodeChar", "Cart", "marks", "posRoots", "mBeta", "Mmat", "Minv"} /. data;
jets = Association["results" /. Get[E6DIR <> "/e6-jets-NJ6.m"]];
refl[i_][v_] := v - (Cart . v)[[i]] UnitVector[6, i];
orbit[v0_] := FixedPoint[Union[#, Flatten[Table[refl[i] /@ #, {i, 6}], 1]] &, {v0}];
fw = Inverse[Cart];
orbs = orbit /@ fw; G1 = orbs[[1]];
dyn[c_] := Cart . c;                                   (* Dynkin labels of the weight with root-basis coefficients c *)
chk["weight systems: orbit sizes of omega_1..omega_6 = (27, 216, 720, 216, 27, 72); Dynkin labels integral; c.marks integral on the 27",
  Length /@ orbs === {27, 216, 720, 216, 27, 72} && AllTrue[Flatten[dyn /@ Flatten[orbs, 1]], IntegerQ] && AllTrue[(# . marks) & /@ G1, IntegerQ]];

(* ============================== S1 ============================== *)
section["S1  Q^[1] as printed in BMS"];
Ys = {Y1, Y2, Y3, Y4, Y5, Y6};
q1c = {1, 0, -2 Y1, 3 Y6 + 20, Y1^2 - 2 Y2 - 13 Y5, -(Y6 Y1 + 9 Y1 + Y4), 2 Y3 + 12 Y1 Y5 - 21 Y6 - 150,
   5 Y2 - 10 Y1^2 - Y4 Y1 + 24 Y5 - Y5 Y6, Y5 Y1^2 + 3 Y6 Y1 + 26 Y1 - 13 Y5^2 + Y4 - 2 Y2 Y5,
   6 Y5 Y1 - Y1^3 + 3 Y2 Y1 - 6 Y3 + 3 Y4 Y5 + 48 Y6 + 343, 4 Y5 - 4 Y1^2 - 2 Y5^2 Y1 - Y4 Y1 - 3 Y2 + 3 Y5 Y6,
   2 Y5 Y1^2 - 3 Y6 Y1 - 4 Y1 + 4 Y5^2 + 3 Y4 + Y2 Y5, Y5^3 - 6 Y1 Y5 - 3 Y4 Y5 - 3 Y1 Y2 + 6 Y3 - 48 Y6 - 343,
   13 Y1^2 - Y5^2 Y1 + 2 Y4 Y1 - Y2 - 26 Y5 - 3 Y5 Y6, 10 Y5^2 + Y2 Y5 - 24 Y1 - 5 Y4 + Y1 Y6, -2 Y3 - 12 Y1 Y5 + 21 Y6 + 150,
   Y2 + 9 Y5 + Y5 Y6, -Y5^2 + 13 Y1 + 2 Y4, -3 Y6 - 20, 2 Y5, 0, -1};
Q1sym = Sum[q1c[[k + 1]] mu^k, {k, 0, 21}];
barY = {Y1 -> Y5, Y5 -> Y1, Y2 -> Y4, Y4 -> Y2};
chk["22 coefficients; reflection symmetry c_k(Y) = -c_{21-k}(Ybar) (Y1<->Y5, Y2<->Y4), i.e. Q^[1](mu) = -mu^21 Q^[1](1/mu)|_{Ybar}",
  Length[q1c] == 22 && And @@ Table[Expand[q1c[[k + 1]] + (q1c[[22 - k]] /. barY)] === 0, {k, 0, 21}]];
chk["d/dY_3 (mu^3 Q^[1]) = -2 mu^9 (mu^3 - 1)^3 (so that, if -dQ/dY_3 = mu^3 Q^[1], the printed lambda^2 term is (1/2) d^2Q/dY_3^2 and Q is quadratic in Y_3)",
  Expand[D[mu^3 Q1sym, Y3] + 2 mu^9 (mu^3 - 1)^3] === 0];

(* ============================== S2 ============================== *)
section["S2  exact: the Y_3-derivative of Q at regular rational points of the torus"];
rpts = {{2, 3, 5, 7, 11, 13}, {17/2, 3/19, 23/5, 29/7, 11/31, 37/13}, {41, 43/3, 47/5, 7/53, 59, 61/11}};   (* multiplicatively independent *)
Do[Module[{ex, Yv, a, Qmu, J, g, v, q1, e2, e3, lbl = "point #" <> ToString[Position[rpts, r][[1, 1]]]},
   ex[c_] := Times @@ (r^dyn[c]);
   Yv = Table[Total[ex /@ orbs[[i]]], {i, 6}];
   a = ex /@ G1;
   Qmu = Expand[Times @@ (a - mu)];
   J = Table[Total[(dyn[#][[k]] ex[#]) & /@ orbs[[i]]], {i, 6}, {k, 6}];
   If[Det[J] == 0 || AnyTrue[posR, Times @@ (r^dyn[#]) == 1 &],
    chk[lbl <> " is a regular point of the torus", False],
    g = Table[Expand[Sum[dyn[G1[[j]]][[k]] a[[j]] Times @@ Delete[a - mu, j], {j, 27}]], {k, 6}];
    v = Expand[LinearSolve[Transpose[J], g]];
    q1 = Q1sym /. Thread[Ys -> Yv];
    e2 = -Coefficient[Qmu, mu, 25]; e3 = Coefficient[Qmu, mu, 24];
    chk[lbl <> " (regular): dQ/dY_3 = -mu^3 Q^[1](Y) exactly, as polynomials in mu; controls: -Q^[1] and +mu^3 Q^[1] fail",
     Expand[v[[3]] + mu^3 q1] === 0 && Expand[v[[3]] + q1] =!= 0 && Expand[v[[3]] - mu^3 q1] =!= 0];
    chk[lbl <> ": dQ/dY_i for i = 1,2,4,5,6 are not -mu^3 Q^[1] (non-vacuity), and BMS's W_2 = Y_2 + 5 Y_5, W_3 = Y_3 + 4 Y_1 Y_5 - 9 Y_6 - 63 hold (W_k = e_k(27))",
     AllTrue[{1, 2, 4, 5, 6}, Expand[v[[#]] + mu^3 q1] =!= 0 &] && e2 == Yv[[2]] + 5 Yv[[5]] && e3 == Yv[[3]] + 4 Yv[[1]] Yv[[5]] - 9 Yv[[6]] - 63]]],
  {r, rpts}];

(* ============================== S3 ============================== *)
section["S3  the shift Y_3 -> Y_3 - Lambda, numerically (Q is exactly quadratic in Y_3)"];
Module[{x0, lam = 1/50, pr = 60, exN, YN, JN, QN, x1, target, it = 0, Q0, Q1v, pred, pred1, pred2, qx1},
  (* base point next to the orbifold point, which is regular (x = 0 without the phases is the identity of the torus, where all walls meet) *)
  x0 = SetPrecision[{0.03 + 0.01 I, -0.02 + 0.025 I, 0.015 - 0.01 I, 0.005 + 0.03 I, -0.035 + 0.005 I, 0.02 - 0.02 I}, pr];
  exN[c_, x_] := Exp[2 Pi I (-(c . marks))/24 + dyn[c] . x];
  YN[x_] := Table[Total[exN[#, x] & /@ orbs[[i]]], {i, 6}];
  JN[x_] := Table[Total[(dyn[#][[k]] exN[#, x]) & /@ orbs[[i]]], {i, 6}, {k, 6}];
  QN[x_] := CoefficientList[Expand[Times @@ ((exN[#, x] & /@ G1) - mu)], mu];
  target = YN[x0] - lam UnitVector[6, 3];
  x1 = x0;
  While[it < 40 && Norm[YN[x1] - target] > 10^-45, x1 = x1 - LinearSolve[JN[x1], YN[x1] - target]; it++];
  qx1 = PadRight[QN[x1], 28];
  Q0 = QN[x0]; Q1v = CoefficientList[Expand[mu^3 Q1sym /. Thread[Ys -> YN[x0]]], mu];
  pred = PadRight[Q0, 28] + lam PadRight[Q1v, 28] + lam^2 PadRight[CoefficientList[mu^9 (mu^3 - 1)^3, mu], 28];
  pred1 = PadRight[Q0, 28] + lam PadRight[Q1v, 28];
  pred2 = PadRight[Q0, 28] + lam PadRight[CoefficientList[Expand[Q1sym /. Thread[Ys -> YN[x0]]], mu], 28] + lam^2 PadRight[CoefficientList[mu^9 (mu^3 - 1)^3, mu], 28];
  Print["  Newton: ", it, " iterations, |Y(x') - target| = ", N[Norm[YN[x1] - target], 3], ", |x' - x0| = ", N[Norm[x1 - x0], 3],
   ";  residuals: full formula ", N[Max[Abs[qx1 - pred]], 3], ",  without the Lambda^2 term ", N[Max[Abs[qx1 - pred1]], 3], ",  printed formula (no mu^3) ", N[Max[Abs[qx1 - pred2]], 3]];
  chk["Q(g') = Q(g) + Lambda mu^3 Q^[1] + Lambda^2 mu^9 (mu^3-1)^3 to 1e-35 at Lambda = 1/50 (dropping the Lambda^2 term or the factor mu^3 leaves residuals > 1e-5)",
   Norm[YN[x1] - target] < 10^-40 && Max[Abs[qx1 - pred]] < 10^-35 && Max[Abs[qx1 - pred1]] > 10^-5 && Max[Abs[qx1 - pred2]] > 10^-5]];

(* ============================== S4 ============================== *)
section["S4  exact at the orbifold point"];
redw[e_] := PolynomialRemainder[Expand[e], w^8 - w^4 + 1, w];
phase[c_] := w^Mod[-(c . marks), 24];                  (* e^{<omega, xi>} *)
YOP = Table[redw[Total[phase /@ orbs[[i]]]], {i, 6}];
QOP = Fold[redw[#1 (phase[#2] - mu)] &, 1, G1];
Q1OP = Expand[Q1sym /. Thread[Ys -> YOP]];
POP = Expand[QOP + Lam mu^3 Q1OP + Lam^2 mu^9 (mu^3 - 1)^3];
chk["Y(xi) = (0, 0, -6, 0, 0, -8)", YOP === {0, 0, -6, 0, 0, -8}];
chk["Q(xi) = (1 - mu^3)^3 (1 + mu^6)(1 + mu^12)", Expand[QOP - (1 - mu^3)^3 (1 + mu^6) (1 + mu^12)] === 0];
chk["Q^[1](xi) = (1 - mu^3)^5 (1 + mu^3 + mu^6)", Expand[Q1OP - (1 - mu^3)^5 (1 + mu^3 + mu^6)] === 0];
chk["P(xi) = -mu^9 (1 - mu^3)^3 (Lambda + mu^3 + mu^-3)(Lambda - mu^6 - mu^-6): at the orbifold point the curve is the triple lines mu^3 = 1 and the two rational components Lambda = -(mu^3 + mu^-3), Lambda = mu^6 + mu^-6",
  Expand[POP + mu^9 (1 - mu^3)^3 (Lam + mu^3 + mu^-3) (Lam - mu^6 - mu^-6)] === 0];

(* ============================== S5 ============================== *)
section["S5  critical values near the orbifold point versus the eikonal solutions L_alpha"];
wN = Exp[2 Pi I/24]; prec = 80;
MinvN = N[Minv /. w -> wN, 120];                        (* Minv is stored over Q(zeta_24) in the symbol w: make it numeric *)
tv = {t1, t2, t3, t4, t5, t6};
Lnum[al_, tau_] := N[((jets[irrNames[[al]]]["L"]) /. rh -> Exp[I Pi/3]) /. Thread[tv -> tau], prec];
critData[tau_, sgn_] := Module[{exN, a, YN, Qc, q1, pa, pb, pc, pap, pbp, pcp, res, roots, out},
   exN[c_] := N[wN^(-(c . marks)) Exp[(Cart . c) . (MinvN . tau)], prec];
   a = N[If[sgn == 1, exN /@ G1, 1/(exN /@ G1)], prec];
   YN = N[Table[Total[If[sgn == 1, exN[#], 1/exN[#]] & /@ orbs[[i]]], {i, 6}], prec];
   Qc = Expand[Times @@ (a - mu)];
   q1 = Expand[mu^3 Q1sym /. Thread[Ys -> YN]];
   pa = Expand[mu^9 (mu^3 - 1)^3]; pb = q1; pc = Qc;
   pap = D[pa, mu]; pbp = D[pb, mu]; pcp = D[pc, mu];
   res = Expand[(pa pcp - pap pc)^2 - (pa pbp - pap pb) (pb pcp - pbp pc)];
   roots = mu /. NSolve[res == 0, mu, WorkingPrecision -> 60];
   roots = Select[roots, 10^-6 < Abs[#] < 10^6 &];
   out = Reap[Do[Module[{cA = pa /. mu -> r, cB = pb /. mu -> r, cC = pc /. mu -> r, disc, lams, best, sol, L0, m0, pmu, plam, pval},
        If[Abs[cA] < 10^-40 && Abs[cB] < 10^-40, Continue[]];
        disc = Sqrt[cB^2 - 4 cA cC];
        lams = If[Abs[cA] < 10^-40, {-cC/cB}, {(-cB + disc)/(2 cA), (-cB - disc)/(2 cA)}];
        best = First[SortBy[lams, Abs[(pap #^2 + pbp # + pcp) /. mu -> r] &]];
        sol = Quiet[Check[FindRoot[{(pc + LL pb + LL^2 pa) /. mu -> MM, (pcp + LL pbp + LL^2 pap) /. mu -> MM}, {{LL, best}, {MM, r}},
            WorkingPrecision -> 60, MaxIterations -> 60], $Failed]];
        If[sol === $Failed, Continue[]];
        {L0, m0} = {LL, MM} /. sol;
        pval = Abs[(pc + L0 pb + L0^2 pa) /. mu -> m0]; pmu = Abs[(pcp + L0 pbp + L0^2 pap) /. mu -> m0]; plam = Abs[(2 pa L0 + pb) /. mu -> m0];
        Sow[{m0, L0, Max[pval, pmu], plam}]], {r, roots}]][[2]];
   out = If[out === {}, {}, DeleteDuplicatesBy[First[out], Round[{Re[#[[1]]], Im[#[[1]]], Re[#[[2]]], Im[#[[2]]]}, 10^-20] &]];
   out];
dirs = {{1, -2, 3, 1, -1, 2}/7, {2, 1, -1, 3, 2, -2}/9, {-1, 3, 2, -2, 1, 1}/8};
eps = 10^-3;
matchReport = {}; ctlHalf = {}; ctlShift = {};
Do[Module[{tau = eps dir, cd, crit, table, perBranch, t1s = AbsoluteTime[]},
    cd = Quiet[critData[tau, sgn], {Power::infy, Infinity::indet}];   (* 1/0 at candidate roots that the search discards *)
    crit = Select[cd, #[[3]] < 10^-40 && #[[4]] > 10^-20 &];          (* smooth critical points: P = P_mu = 0 to 1e-40, P_Lambda != 0 *)
    table = Table[Module[{lam0 = If[Abs[c[[2]] - 2] < 1/10, 2, If[Abs[c[[2]] + 2] < 1/10, -2, None]], Lc},
       If[lam0 === None, {c, None, {}},
        Lc = 2 Log[c[[2]]/lam0];
        {c, lam0, If[Precision[Lc] < 30, {}, Select[Range[7], Abs[Lc - Lnum[#, tau]] < 10^-12 &]]}]], {c, crit}];
    perBranch = Table[Count[table, {_, _, l_} /; MemberQ[l, al]], {al, 7}];
    Print["  convention X = ", If[sgn == 1, "x + xi", "-(x + xi)"], ", direction ", dir, ": ", Length[cd], " roots of the resultant in 1e-6 < |mu| < 1e6, ",
     Length[crit], " common zeros of P, P_mu; critical values within 0.1 of +-2: ", Count[table, {_, 2 | -2, _}],
     "; matched critical points per branch (1,1',1'',2,2',2'',3): ", perBranch, "   [", Round[AbsoluteTime[] - t1s, 0.1], " s]"];
    If[sgn == 1 && dir === dirs[[1]],
     Print["  the matched critical points (mu, Lambda, |P_Lambda|, branch):"];
     Do[If[t[[3]] =!= {}, Print["    mu = ", N[t[[1, 1]], 6], "   Lambda = ", N[t[[1, 2]], 8], "   |P_Lambda| = ", N[t[[1, 4]], 3], "   branch ", irrNames[[t[[3]]]]]], {t, table}];
     Print["  unmatched common zeros with |Lambda| < 10 (mu, Lambda, |P_Lambda|):"];
     Do[If[t[[3]] === {} && Abs[t[[1, 2]]] < 10, Print["    mu = ", N[t[[1, 1]], 6], "   Lambda = ", N[t[[1, 2]], 8], "   |P_Lambda| = ", N[t[[1, 4]], 3]]], {t, table}]];
    If[sgn == 1,
     AppendTo[ctlHalf, Total[Table[Module[{lam0 = If[Abs[c[[2]] - 2] < 1/10, 2, If[Abs[c[[2]] + 2] < 1/10, -2, None]], Lc},
         If[lam0 === None, 0, Lc = Log[c[[2]]/lam0]; Length[Select[Range[7], Abs[Lc - Lnum[#, tau]] < 10^-12 &]]]], {c, crit}]]];
     AppendTo[ctlShift, Total[Table[Module[{lam0 = If[Abs[c[[2]] - 2] < 1/10, 2, If[Abs[c[[2]] + 2] < 1/10, -2, None]], Lc},
         If[lam0 === None, 0, Lc = 2 Log[c[[2]]/lam0]; Length[Select[Range[7], Abs[Lc - Lnum[#, tau (1 + 10^-3)]] < 10^-12 &]]]], {c, crit}]]]];
    AppendTo[matchReport, {sgn, dir, perBranch}]],
  {sgn, {1, -1}}, {dir, dirs}];
chk["convention X = x + xi: in all three directions every one of the seven branches is matched by at least one critical value, 2 log(Lambda/Lambda(0)) = L_alpha + O(tau^6) to 1e-12",
  AllTrue[Select[matchReport, #[[1]] == 1 &], Min[#[[3]]] >= 1 &]];
chk["consistency (not a control): the dual convention X = -(x + xi), the 27-bar, isomorphic to the 27, reproduces the same seven branches",
  AllTrue[Select[matchReport, #[[1]] == -1 &], Min[#[[3]]] >= 1 &]];
Print["  control counts, matches to 1e-12 in each direction:  log(Lambda/Lambda(0)) in place of 2 log: ", ctlHalf,
  ";  L_alpha at tau (1 + 10^-3) in place of tau: ", ctlShift];
chk["control: with log(Lambda/Lambda(0)) in place of 2 log(Lambda/Lambda(0)) no critical value matches any branch to 1e-12, so the normalisation of the canonical coordinate is detected",
  Length[ctlHalf] == 3 && Total[ctlHalf] == 0];
(* the shift must be 10^-3, not 10^-6: in the second direction the linear term w^(alpha).d nearly vanishes for the
   branches 2', 2'' and 3, where |L_alpha| is 1.2 10^-7 and 3.1 10^-8 instead of 10^-3, so a relative shift of 10^-6
   moves L_alpha by 2.5 10^-13 and 6.2 10^-14, below the matching tolerance, and those three branches x six critical
   points still matched.  tools/diag-curve-control.wls prints |L_alpha| and its change for every direction and branch. *)
chk["control: with L_alpha evaluated at tau (1 + 10^-3) instead of tau no critical value matches any branch to 1e-12, so the agreement tracks the point tau",
  Length[ctlShift] == 3 && Total[ctlShift] == 0];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
chk["no Mathematica message was displayed during the run (" <> ToString[Length[$msgLog]] <> " recorded: " <> StringTake[ToString[DeleteDuplicates[$msgLog]], UpTo[300]] <> ")", $msgLog === {}];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
