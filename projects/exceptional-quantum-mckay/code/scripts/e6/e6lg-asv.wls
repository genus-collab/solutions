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
   e6lg-asv.wls   (the ingredients of the proof of the analytic assumption for V's contour)

   C_V: mu = i e^u, u real;  P = pa Lambda^2 + pb Lambda + pc,  pa = mu^9 (mu^3-1)^3,  pb = mu^3 Q^[1](Y(tau), mu),  pc = Q(mu; tau).
   At tau = 0 on the strip |Im u| < eps:  Lambda_B = -2 cosh 6u (the sheet of C_V),  Lambda_A = 2 i sinh 3u.

   S1  EXACT structure: pb0 = -pa (Lambda_A + Lambda_B), pc0 = pa Lambda_A Lambda_B; the coefficients of Q^[1] at mu^0, mu^1, mu^20, mu^21
       are 1, 0, 0, -1 identically; the weights of the 27 sum to 0, so Q(0) = 1 and the mu^27-coefficient is -1.  Hence
       delta pb = pb - pb0 has valuation >= 5 and degree <= 22, delta pc has valuation >= 1 and degree <= 26 (checked numerically
       at random complex tau, with non-vacuity).
   S2  the inequalities on the sector/strip (eps = pi/36), as exact identities plus bounds:
       Re(Lambda_B - Lambda_A) = -2 cosh 6x cos 6y + 2 cosh 3x sin 3y  =>  |Lambda_B - Lambda_A| >= 2(cos(pi/6) - sin(pi/12)) cosh 6x >= 1.2 cosh 6x;
       |Lambda_B| in [2 cos(pi/6) cosh 6x, 2 cosh 6x];  |mu^3 - 1| >= sqrt(1 - sin(pi/12)) max(1, |mu|^3);  Re cosh 6u > 0;
       plus a grid confirmation.
   S3  the Rouche data numerically at |tau| = 1e-3: eta(u) = max(|dbeta|/|L_B - L_A|, |dgamma|/(|L_B||L_B - L_A|)) with dbeta = delta pb/pa,
       dgamma = delta pc/pa satisfies eta <= Kh |tau| e^{-2|x|}; the sheet root lies in the disc |L - L_B| < 4 eta |L_B| and the other root does not.
   S4  the Laplace expansion numerically at tau0 = (1,-2,3,1,-1,2)/300: S''_0(0) = 36; the ratio Pi_V / (e^{h S(u_c)} sqrt(2 pi/(-h S''(u_c))))
       extrapolates to 1 as h -> infinity in the sector; and the first tau-derivative of log Pi_V equals h d_c S(u_c) - (1/2) d_c log S''(u_c(tau);tau)
       + O(1/h) in all six directions; controls: S''(0) = 36 in place of S''(u_c(tau0)), and u = 0 in place of u_c.
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm], InputForm]]]]];
E6DIR = pkgData <> "/e6";
Print["e6lg-asv.wls   ", DateString[]];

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

prec = 80; wp = 40; hp = 70;
wN = Exp[2 Pi I/24];
MinvN = N[Minv /. w -> wN, prec];
expW[c_, tau_] := N[wN^(-(c . marks)) Exp[(Cart . c) . (MinvN . tau)], prec];
coeffs[tau_] := coeffs[tau] = Module[{a, YN},
   a = expW[#, tau] & /@ G1; YN = Table[Total[expW[#, tau] & /@ orbs[[i]]], {i, 6}];
   {PadRight[CoefficientList[Expand[mu^3 Q1sym /. Thread[Ys -> YN]], mu], 25], PadRight[CoefficientList[Expand[Times @@ (a - mu)], mu], 28]}];
poly[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
dpoly[cl_, m_] := poly[Table[k cl[[k + 1]], {k, 1, Length[cl] - 1}], m];
pa[m_] := m^9 (m^3 - 1)^3; dpa[m_] := 9 m^8 (m^3 - 1)^3 + 9 m^11 (m^3 - 1)^2;
roots2[cl_, m_] := Module[{A = pa[m], B = poly[cl[[1]], m], C0 = poly[cl[[2]], m], sq, q},
   sq = Sqrt[B^2 - 4 A C0]; q = If[Abs[B + sq] >= Abs[B - sq], -(B + sq)/2, -(B - sq)/2]; {q/A, C0/q}];
lamB[m_] := m^6 + m^-6;
sheet[cl_, m_] := First[SortBy[roots2[cl, m], Abs[# - lamB[m]] &]];

(* ============================== S1 ============================== *)
section["S1  exact structure of the coefficients"];
chk["the coefficients of Q^[1] at mu^0, mu^1, mu^20, mu^21 are 1, 0, 0, -1 identically (independent of Y)", {q1c[[1]], q1c[[2]], q1c[[21]], q1c[[22]]} === {1, 0, 0, -1}];
chk["the 27 weights sum to zero, so Q(0) = prod e^{<omega,X>} = 1 for every tau; the mu^27-coefficient of Q is (-1)^27 = -1", Total[G1] === {0, 0, 0, 0, 0, 0}];
Module[{t = mu^3, LA, LB, pb0, pc0},
  LA = -(mu^3 + mu^-3); LB = mu^6 + mu^-6;
  pb0 = Expand[mu^3 (1 - mu^3)^5 (1 + mu^3 + mu^6)]; pc0 = Expand[(1 - mu^3)^3 (1 + mu^6) (1 + mu^12)];
  chk["at the orbifold point pb0 = -pa (Lambda_A + Lambda_B) and pc0 = pa Lambda_A Lambda_B exactly (as Laurent polynomials in mu)",
   Expand[pb0 + mu^9 (mu^3 - 1)^3 (LA + LB)] === 0 && Expand[pc0 - mu^9 (mu^3 - 1)^3 LA LB] === 0]];
Module[{cl0 = coeffs[ConstantArray[0, 6]], samples, res},
  SeedRandom[515];
  samples = Table[RandomComplex[{-1 - I, 1 + I}, 6]/20, {3}];
  res = Table[Module[{cl = coeffs[SetPrecision[s, prec]], db, dc},
      db = Abs[cl[[1]] - cl0[[1]]]; dc = Abs[cl[[2]] - cl0[[2]]];
      {Max[Join[db[[1 ;; 5]], db[[24 ;; 25]]]], Max[db[[6 ;; 23]]], Max[{dc[[1]], dc[[28]]}], Max[dc[[2 ;; 27]]]}], {s, samples}];
  Print["  at three random complex tau with |tau| ~ 0.05: max |delta pb| at mu^0..4, mu^23..24: ", N[res[[All, 1]], 3], ";  at mu^5..22: ", N[res[[All, 2]], 3],
   ";  max |delta pc| at mu^0, mu^27: ", N[res[[All, 3]], 3], ";  at mu^1..26: ", N[res[[All, 4]], 3]];
  chk["delta pb vanishes at mu^0..mu^4 and mu^23, mu^24, delta pc at mu^0 and mu^27 (to 1e-60), while the middle coefficients do not (non-vacuity)",
   Max[res[[All, 1]]] < 10^-60 && Max[res[[All, 3]]] < 10^-60 && Min[res[[All, 2]]] > 10^-4 && Min[res[[All, 4]]] > 10^-4]];

(* ============================== S2 ============================== *)
section["S2  the inequalities on the strip |Im u| <= pi/36 (sector |arg mu - pi/2| <= pi/36)"];
chk["exact identities for u = x + i y: Re(Lambda_B - Lambda_A) = -2 cosh 6x cos 6y + 2 cosh 3x sin 3y, Re Lambda_B = -2 cosh 6x cos 6y, Re cosh 6u = cosh 6x cos 6y",
  Module[{u = xx + I yy},
   Simplify[ComplexExpand[Re[-2 Cosh[6 u] - 2 I Sinh[3 u]]] - (-2 Cosh[6 xx] Cos[6 yy] + 2 Cosh[3 xx] Sin[3 yy]), Element[{xx, yy}, Reals]] === 0 &&
    Simplify[ComplexExpand[Re[-2 Cosh[6 u]]] + 2 Cosh[6 xx] Cos[6 yy], Element[{xx, yy}, Reals]] === 0 &&
    Simplify[ComplexExpand[Re[Cosh[6 u]]] - Cosh[6 xx] Cos[6 yy], Element[{xx, yy}, Reals]] === 0]];
chk["constants: 2(cos(pi/6) - sin(pi/12)) = " <> ToString[N[2 (Cos[Pi/6] - Sin[Pi/12]), 6]] <> " >= 1.2;  2 cos(pi/6) = " <> ToString[N[2 Cos[Pi/6], 6]] <>
   " >= 1.7;  sqrt(1 - sin(pi/12)) = " <> ToString[N[Sqrt[1 - Sin[Pi/12]], 6]] <> " >= 0.86;  cos(pi/6) > 0",
  2 (Cos[Pi/6] - Sin[Pi/12]) >= 6/5 && 2 Cos[Pi/6] >= 17/10 && Sqrt[1 - Sin[Pi/12]] >= 86/100 && Cos[Pi/6] > 0];
(* the bound for |mu^3 - 1|: t = mu^3 = r e^{i phi}, |phi - 3pi/2| <= pi/12: |t-1|^2 = r^2 - 2 r cos(phi) + 1 >= r^2 + 1 - 2 r sin(pi/12) >= (1 - sin(pi/12))(r^2 + 1) *)
chk["exact: for r >= 0 and |phi - 3 pi/2| <= pi/12, r^2 - 2 r cos(phi) + 1 >= (1 - sin(pi/12)) (r^2 + 1) (since -cos(phi) >= -sin(pi/12) and 2r <= r^2 + 1)",
  Module[{s = Sin[Pi/12]}, Resolve[ForAll[{r, c}, r >= 0 && -s <= c <= s, r^2 - 2 r c + 1 >= (1 - s) (r^2 + 1)], Reals]]];
Module[{grid, viol},
  grid = Flatten[Table[{x, y}, {x, -4, 4, 1/50}, {y, {-Pi/36, -Pi/72, 0, Pi/72, Pi/36}}], 1];
  viol = Select[grid, Module[{u = N[#[[1]] + I #[[2]], 30], xx = #[[1]], m, LB, LA},
       m = I Exp[u]; LB = -2 Cosh[6 u]; LA = 2 I Sinh[3 u];
       ! (Abs[LB - LA] >= 12/10 Cosh[6 xx] && 17/10 Cosh[6 xx] <= Abs[LB] <= 2 Cosh[6 xx] + 10^-20 && Abs[m^3 - 1] >= 86/100 Max[1, Abs[m]^3] && Re[Cosh[6 u]] > 0 &&
          Abs[LB - (m^6 + m^-6)] < 10^-20 Abs[LB] && Abs[LA + (m^3 + m^-3)] < 10^-20 Max[1, Abs[LA]])] &];
  chk["grid confirmation on 2005 points of the strip (x in [-4,4], five values of y): all bounds hold, and Lambda_B, Lambda_A are the continuations of mu^6 + mu^-6, -(mu^3 + mu^-3)",
   viol === {}]];

(* ============================== S3 ============================== *)
section["S3  the Rouche data at |tau| = 1e-3"];
Module[{cl0 = coeffs[ConstantArray[0, 6]], samples, stats},
  SeedRandom[2027];
  samples = Table[Module[{v = RandomComplex[{-1 - I, 1 + I}, 6]}, SetPrecision[10^-3 v/Max[Abs[v]], prec]], {4}];
  stats = Flatten[Table[Module[{cl = coeffs[s], nt = Max[Abs[s]]},
       Table[Module[{u = SetPrecision[x + I y, hp], m, LB, LA, db, dg, eta, rts, sh, oth},
         m = I Exp[u]; LB = -2 Cosh[6 u]; LA = 2 I Sinh[3 u];
         db = poly[cl[[1]] - cl0[[1]], m]/pa[m]; dg = poly[cl[[2]] - cl0[[2]], m]/pa[m];     (* coefficient differences: no cancellation at large |mu| *)
         eta = Max[Abs[db]/Abs[LB - LA], Abs[dg]/(Abs[LB] Abs[LB - LA])];
         rts = roots2[cl, m]; sh = First[SortBy[rts, Abs[# - LB] &]]; oth = Last[SortBy[rts, Abs[# - LB] &]];
         {eta Exp[2 Abs[x]]/nt, Abs[sh - LB] < 4 eta Abs[LB], Abs[oth - LB] > 4 eta Abs[LB], eta}], {x, -6, 6, 1/4}, {y, {-Pi/36, 0, Pi/36}}]], {s, samples}], 2];
  Print["  over 4 random directions, u on a grid of the strip (x in [-6, 6]): max eta e^{2|x|}/|tau| = ", N[Max[stats[[All, 1]]], 4], ";  max eta = ", N[Max[stats[[All, 4]]], 3]];
  chk["eta(u) <= Kh |tau| e^{-2|x|} with a moderate Kh (< 1e4), eta < 1/20, and the sheet root is the unique root in the Rouche disc |L - L_B| < 4 eta |L_B| at every sampled point",
   Max[stats[[All, 1]]] < 10^4 && Max[stats[[All, 4]]] < 1/20 && AllTrue[stats[[All, 2]], TrueQ] && AllTrue[stats[[All, 3]], TrueQ]]];

(* ============================== S4 ============================== *)
section["S4  the Laplace expansion and its tau-derivative, numerically"];
chk["S_0(u) = log(2 cosh 6u): S_0'(0) = 0, S_0''(0) = 36 exactly", (D[Log[2 Cosh[6 uu]], uu] /. uu -> 0) === 0 && (D[Log[2 Cosh[6 uu]], {uu, 2}] /. uu -> 0) === 36];
(* numeric-argument guards: without them FindRoot evaluates symbolically and the nearest-root selection picks an arbitrary sheet *)
Sfun[tau_, u_?NumericQ] := Module[{cl = coeffs[tau], m = I Exp[SetPrecision[u, hp]]}, Log[-sheet[cl, m]]];
Sp[tau_, u_?NumericQ] := Module[{cl = coeffs[tau], m = I Exp[SetPrecision[u, hp]], L, dL},
   L = sheet[cl, m];
   dL = -(dpa[m] L^2 + dpoly[cl[[1]], m] L + dpoly[cl[[2]], m])/(2 pa[m] L + poly[cl[[1]], m]);   (* dLambda/dmu *)
   m dL/L];
Spp[tau_, u_] := Module[{d = 10^-20}, (Sp[tau, u + d] - Sp[tau, u - d])/(2 d)];
ucrit[tau_] := ucrit[tau] = uu /. FindRoot[Sp[tau, uu] == 0, {uu, 0}, WorkingPrecision -> 60, AccuracyGoal -> 45, PrecisionGoal -> 45];
PiV[tau_, h_] := PiV[tau, h] = Module[{uc = ucrit[tau], f},
   f[u_?NumericQ] := Exp[h Sfun[tau, u]];
   NIntegrate[f[u], {u, -4, Re[uc], 4}, WorkingPrecision -> wp, PrecisionGoal -> 22, AccuracyGoal -> Infinity, MaxRecursion -> 25]];
tau0 = SetPrecision[{1, -2, 3, 1, -1, 2}/300, prec];
theta = 1/5;
hs = Table[-k Exp[I theta], {k, {80, 160, 320}}];
extrap3[vals_, hv_] := Module[{a, b, c}, a /. First[Solve[Table[vals[[j]] == a + b/hv[[j]] + c/hv[[j]]^2, {j, 3}], {a, b, c}]]];
Module[{uc = ucrit[tau0], s0, s2, ratios, rInf, rInfWrong},
  s0 = Sfun[tau0, uc]; s2 = Spp[tau0, uc];
  Print["  u_c(tau0) = ", N[uc, 8], ";  S(u_c) - log 2 = ", N[s0 - Log[2], 8], ";  S''(u_c) = ", N[s2, 10]];
  ratios = Table[PiV[tau0, h]/(Exp[h s0] Sqrt[2 Pi/(-h s2)]), {h, hs}];
  rInf = extrap3[ratios, hs];
  rInfWrong = extrap3[Table[PiV[tau0, h]/(Exp[h s0] Sqrt[2 Pi/(-h 36)]), {h, hs}], hs];
  Print["  ratios Pi_V / Laplace leading term at |h| = 80, 160, 320 (arg(-h) = 1/5): ", N[ratios, 10], ";  extrapolated: ", N[rInf, 10], ";  with S''(0) = 36 instead: ", N[rInfWrong, 10]];
  chk["the leading Laplace term at the tau-dependent critical point is asymptotically exact: the ratio extrapolates to 1 (to 1e-6)", Abs[rInf - 1] < 10^-6];
  chk["CONTROL: with S''(0) = 36 in place of S''(u_c(tau0)) the extrapolated ratio differs from 1 (> 1e-4)", Abs[rInfWrong - 1] > 10^-4]];
Module[{delta = 10^-9, rows},
  rows = Table[Module[{e = UnitVector[6, c], dlogPi, dS, dS0, dPref, Dh, DhWrong, Dinf, DinfWrong},
      dS = (Sfun[tau0 + delta e, ucrit[tau0]] - Sfun[tau0 - delta e, ucrit[tau0]])/(2 delta);        (* d_c S at fixed u = u_c(tau0) *)
      dS0 = (Sfun[tau0 + delta e, 0] - Sfun[tau0 - delta e, 0])/(2 delta);                            (* d_c S at u = 0 (control) *)
      dPref = -(1/2) (Log[Spp[tau0 + delta e, ucrit[tau0 + delta e]]] - Log[Spp[tau0 - delta e, ucrit[tau0 - delta e]]])/(2 delta);
      Dh = Table[(Log[PiV[tau0 + delta e, h]] - Log[PiV[tau0 - delta e, h]])/(2 delta) - h dS, {h, hs}];
      DhWrong = Table[(Log[PiV[tau0 + delta e, h]] - Log[PiV[tau0 - delta e, h]])/(2 delta) - h dS0, {h, hs}];
      Dinf = extrap3[Dh, hs]; DinfWrong = extrap3[DhWrong, hs];
      {Abs[Dinf - dPref], Abs[DinfWrong - dPref], N[Dinf, 8], N[dPref, 8]}], {c, 6}];
  Print["  d_c log Pi_V - h d_c S(u_c), extrapolated to h = infinity, versus -(1/2) d_c log S''(u_c(tau);tau), c = [-1],[4],[3],[3'],[6],[6']: ", rows[[All, 3 ;; 4]]];
  Print["  |differences|: ", N[rows[[All, 1]], 3], ";  with u = 0 in place of u_c: ", N[rows[[All, 2]], 3]];
  chk["the expansion may be differentiated in tau: in all six directions d_c log Pi_V = h d_c S(u_c) - (1/2) d_c log S''(u_c) + O(1/h) (extrapolated agreement to 1e-5)",
   Max[rows[[All, 1]]] < 10^-5];
  chk["CONTROL: with d_c S taken at u = 0 instead of u_c the h-linear term does not cancel (extrapolated mismatch > 1e-3 in some direction)", Max[rows[[All, 2]]] > 10^-3]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Print["  messages: ", Length[$msgLog], " ", StringTake[ToString[DeleteDuplicates[$msgLog]], UpTo[400]]];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
