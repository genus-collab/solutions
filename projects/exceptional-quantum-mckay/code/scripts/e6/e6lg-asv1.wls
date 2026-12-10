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
   e6lg-asv1.wls   (the ingredients of the proof of the analytic assumption for the mu = 1 contour on Fix(sigma))

   C_1: mu = e^u, u real;  tau in F = Fix(sigma) = span(e_[-1], e_[4], d3 = e_[3] + e_[3'], d6 = e_[6] + e_[6']).
   On F: P = pa Lambda^2 + pb Lambda + pc is divisible by (mu-1)^3; the reduced quadratic is
      Pt = pat Lambda^2 + pbt Lambda + pct,  pat = mu^9 (mu^2+mu+1)^3,  pbt = pb/(mu-1)^3,  pct = pc/(mu-1)^3,
   and at tau = 0, Pt = pat (Lambda - Lambda_A)(Lambda - Lambda_B), Lambda_B = mu^6 + mu^-6 = 2 cosh 6u, Lambda_A = -(mu^3 + mu^-3) = -2 cosh 3u.

   S1  divisibility: (i) exact: ell(omega).d = 0 on the phase-1 weights for the four spanning directions of F (so (mu-1)^3 | pc on F);
       (ii) Y is sigma-equivariant (Y(sigma.tau) = sigma Y(tau)) and its Jacobian at the orbifold point is invertible (exact), so Y|F is a
       local biholomorphism onto {Y1 = Y5, Y2 = Y4}, which contains the Y3-line: hence (mu-1)^3 | pb = -dQ/dY3 on F;
       (iii) numerical confirmation at random complex points of F (remainders ~ 0) and a control off F;
       (iv) exact at tau = 0: pbt0 = -pat (Lambda_A + Lambda_B), pct0 = pat Lambda_A Lambda_B;
       (v) the tau-dependent parts qb = pbt - pbt0, qc = pct - pct0 vanish at mu^0..4, mu^20..21 and at mu^0, mu^24 (valuation/degree), non-vacuous.
   S2  the inequalities on the strip |Im u| <= pi/36 around arg mu = 0 (exact identities, constants, grid).
   S3  the Rouche data at |tau| = 1e-3 on F.
   S4  the Laplace expansion and its derivatives along e_[-1], e_[4], d3, d6 at tau0 = (1,-2,3,3,-1,-1)/300 in F, with controls.
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm], InputForm]]]]];
E6DIR = pkgData <> "/e6";
Print["e6lg-asv1.wls   ", DateString[]];

data = Get[E6DIR <> "/e6-group-data.m"];
{Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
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
basisF = {e1, e2, d3, d6}; bName = {"[-1]", "[4]", "d3", "d6"};
sT = {1, 2, 4, 3, 6, 5}; sY = {5, 4, 3, 2, 1, 6};                 (* sigma on tau and on Y *)

prec = 80; wp = 40; hp = 70;
wN = Exp[2 Pi I/24];
MinvN = N[Minv /. w -> wN, prec];
expW[c_, tau_] := N[wN^(-(c . marks)) Exp[(Cart . c) . (MinvN . tau)], prec];
Yof[tau_] := Table[Total[expW[#, tau] & /@ orbs[[i]]], {i, 6}];
fullCoeffs[tau_] := Module[{a = expW[#, tau] & /@ G1, YN = Yof[tau]},
   {Expand[mu^3 Q1sym /. Thread[Ys -> YN]], Expand[Times @@ (a - mu)]}];
redCoeffs[tau_] := redCoeffs[tau] = Module[{pb, pc, qrb, qrc},
   {pb, pc} = fullCoeffs[tau];
   qrb = PolynomialQuotientRemainder[pb, (mu - 1)^3, mu]; qrc = PolynomialQuotientRemainder[pc, (mu - 1)^3, mu];
   <|"b" -> PadRight[CoefficientList[qrb[[1]], mu], 22], "c" -> PadRight[CoefficientList[qrc[[1]], mu], 25],
     "rem" -> Max[Append[Abs[Flatten[{CoefficientList[qrb[[2]], mu], CoefficientList[qrc[[2]], mu]}]], 0]]|>];
poly[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
dpoly[cl_, m_] := poly[Table[k cl[[k + 1]], {k, 1, Length[cl] - 1}], m];
pat[m_] := m^9 (m^2 + m + 1)^3; dpat[m_] := 9 m^8 (m^2 + m + 1)^3 + 3 m^9 (m^2 + m + 1)^2 (2 m + 1);
roots2[r_, m_] := Module[{A = pat[m], B = poly[r["b"], m], C0 = poly[r["c"], m], sq, q},
   sq = Sqrt[B^2 - 4 A C0]; q = If[Abs[B + sq] >= Abs[B - sq], -(B + sq)/2, -(B - sq)/2]; {q/A, C0/q}];
lamB[m_] := m^6 + m^-6;
sheet[r_, m_] := First[SortBy[roots2[r, m], Abs[# - lamB[m]] &]];
randF[scale_] := Module[{v = RandomComplex[{-1 - I, 1 + I}, 4]}, SetPrecision[scale (v . basisF)/Max[Abs[v]], prec]];

(* ============================== S1 ============================== *)
section["S1  divisibility by (mu-1)^3 on F and the reduced coefficients"];
phase1 = Select[G1, Mod[-(# . marks), 24] == 0 &];
chk["(i) exact: the three phase-1 weights of the 27 have ell(omega).d = 0 for d = e_[-1], e_[4], d3, d6, hence three eigenvalues equal 1 on F and (mu-1)^3 divides pc = Q there",
  Length[phase1] == 3 && AllTrue[Flatten[Table[redw[(Cart . c) . (Minv . d)], {c, phase1}, {d, basisF}]], # === 0 &]];
Module[{dYex, detJ, samples, eq},
  dYex = Table[redw[Sum[redw[(Cart . c) . Minv[[All, g]]] w^Mod[-(c . marks), 24], {c, orbs[[i]]}]], {i, 6}, {g, 6}];
  detJ = redw[Det[dYex]];
  SeedRandom[88];
  samples = Table[SetPrecision[RandomComplex[{-1 - I, 1 + I}, 6]/20, prec], {3}];
  eq = Max[Table[Max[Abs[Yof[s[[sT]]] - Yof[s][[sY]]]], {s, samples}]];
  Print["  the Jacobian dY/dtau at the orbifold point: ", dYex, ";  det = ", detJ, ";  max |Y(sigma.tau) - sigma Y(tau)| at three random complex tau: ", N[eq, 3]];
  chk["(ii) the Jacobian of Y at the orbifold point is invertible (exact) and Y is sigma-equivariant (to 1e-60 at random complex tau), so Y|F is a local biholomorphism onto {Y1 = Y5, Y2 = Y4}, which contains the Y3-direction",
   detJ =!= 0 && eq < 10^-60]];
Module[{ptsF, ptsOff, remF, remOff},
  SeedRandom[89];
  ptsF = Table[randF[1/20], {4}];
  ptsOff = Table[SetPrecision[RandomComplex[{-1 - I, 1 + I}, 6]/20, prec], {2}];
  remF = Max[redCoeffs[#]["rem"] & /@ ptsF];
  remOff = Min[Module[{pb, pc}, {pb, pc} = fullCoeffs[#]; Max[Abs[CoefficientList[PolynomialRemainder[pb, (mu - 1)^3, mu], mu]]]] & /@ ptsOff];
  Print["  max remainder of pb, pc mod (mu-1)^3 at four random complex points of F: ", N[remF, 3], ";  min remainder of pb at two points off F: ", N[remOff, 3]];
  chk["(iii) at four random complex points of F, (mu-1)^3 divides pb and pc to 1e-60; off F it does not divide pb (remainder > 1e-6)", remF < 10^-60 && remOff > 10^-6]];
Module[{LA = -(mu^3 + mu^-3), LB = mu^6 + mu^-6, pbt0, pct0},
  pbt0 = Cancel[mu^3 (1 - mu^3)^5 (1 + mu^3 + mu^6)/(mu - 1)^3]; pct0 = Cancel[(1 - mu^3)^3 (1 + mu^6) (1 + mu^12)/(mu - 1)^3];
  chk["(iv) exact at tau = 0: pbt0 = -pat (Lambda_A + Lambda_B), pct0 = pat Lambda_A Lambda_B with pat = mu^9 (mu^2+mu+1)^3 (Laurent polynomial identities)",
   Expand[pbt0 + mu^9 (mu^2 + mu + 1)^3 (LA + LB)] === 0 && Expand[pct0 - mu^9 (mu^2 + mu + 1)^3 LA LB] === 0]];
Module[{r0 = redCoeffs[ConstantArray[0, 6]], res},
  SeedRandom[90];
  res = Table[Module[{r = redCoeffs[randF[1/20]], qb, qc},
      qb = Abs[r["b"] - r0["b"]]; qc = Abs[r["c"] - r0["c"]];
      {Max[Join[qb[[1 ;; 5]], qb[[21 ;; 22]]]], Max[qb[[6 ;; 20]]], Max[{qc[[1]], qc[[25]]}], Max[qc[[2 ;; 24]]]}], {3}];
  Print["  tau-dependent parts at three random points of F: max |qb| at mu^0..4, mu^20..21: ", N[res[[All, 1]], 3], ";  at mu^5..19: ", N[res[[All, 2]], 3],
   ";  max |qc| at mu^0, mu^24: ", N[res[[All, 3]], 3], ";  at mu^1..23: ", N[res[[All, 4]], 3]];
  chk["(v) qb = pbt - pbt0 has valuation >= 5 and degree <= 19, qc = pct - pct0 valuation >= 1 and degree <= 23 (to 1e-50), and the middle coefficients are nonzero (non-vacuity)",
   Max[res[[All, 1]]] < 10^-50 && Max[res[[All, 3]]] < 10^-50 && Min[res[[All, 2]]] > 10^-4 && Min[res[[All, 4]]] > 10^-4]];

(* ============================== S2 ============================== *)
section["S2  the inequalities on the strip |Im u| <= pi/36 around arg mu = 0"];
chk["exact identities for u = x + i y: Re(Lambda_B - Lambda_A) = 2 cosh 6x cos 6y + 2 cosh 3x cos 3y, Re Lambda_B = 2 cosh 6x cos 6y, and Re(mu^2 + mu + 1) = e^{2x} cos 2y + e^x cos y + 1 for mu = e^u",
  Module[{u = xx + I yy},
   Simplify[ComplexExpand[Re[2 Cosh[6 u] + 2 Cosh[3 u]]] - (2 Cosh[6 xx] Cos[6 yy] + 2 Cosh[3 xx] Cos[3 yy]), Element[{xx, yy}, Reals]] === 0 &&
    Simplify[ComplexExpand[Re[2 Cosh[6 u]]] - 2 Cosh[6 xx] Cos[6 yy], Element[{xx, yy}, Reals]] === 0 &&
    Simplify[ComplexExpand[Re[Exp[2 u] + Exp[u] + 1]] - (Exp[2 xx] Cos[2 yy] + Exp[xx] Cos[yy] + 1), Element[{xx, yy}, Reals]] === 0]];
chk["constants: 2 cos(pi/6) = " <> ToString[N[2 Cos[Pi/6], 6]] <> " >= 1.73;  cos(pi/18) = " <> ToString[N[Cos[Pi/18], 6]] <> " >= 0.98;  0.98^3 >= 0.94",
  2 Cos[Pi/6] >= 173/100 && Cos[Pi/18] >= 98/100 && (98/100)^3 >= 94/100];
Module[{grid, viol},
  grid = Flatten[Table[{x, y}, {x, -4, 4, 1/50}, {y, {-Pi/36, -Pi/72, 0, Pi/72, Pi/36}}], 1];
  viol = Select[grid, Module[{u = N[#[[1]] + I #[[2]], 30], xx = #[[1]], m, LB, LA},
       m = Exp[u]; LB = 2 Cosh[6 u]; LA = -2 Cosh[3 u];
       ! (Abs[LB - LA] >= 173/100 Cosh[6 xx] && 173/100 Cosh[6 xx] <= Abs[LB] <= 2 Cosh[6 xx] + 10^-20 && Abs[m^2 + m + 1] >= 98/100 Max[1, Abs[m]^2] &&
          Re[Cosh[6 u]] > 0 && Abs[LB - (m^6 + m^-6)] < 10^-20 Abs[LB] && Abs[LA + (m^3 + m^-3)] < 10^-20 Abs[LA])] &];
  chk["grid confirmation on 2005 points: |L_B - L_A| >= 1.73 cosh 6x, 1.73 cosh 6x <= |L_B| <= 2 cosh 6x, |mu^2+mu+1| >= 0.98 max(1,|mu|^2), Re cosh 6u > 0, and L_B, L_A continue mu^6+mu^-6, -(mu^3+mu^-3)",
   viol === {}]];

(* ============================== S3 ============================== *)
section["S3  the Rouche data at |tau| = 1e-3 on F"];
Module[{r0 = redCoeffs[ConstantArray[0, 6]], samples, stats},
  SeedRandom[2028];
  samples = Table[randF[10^-3], {4}];
  stats = Flatten[Table[Module[{r = redCoeffs[s], nt = Max[Abs[s]]},
       Table[Module[{u = SetPrecision[x + I y, hp], m, LB, LA, db, dg, eta, rts, sh, oth},
         m = Exp[u]; LB = 2 Cosh[6 u]; LA = -2 Cosh[3 u];
         db = poly[r["b"] - r0["b"], m]/pat[m]; dg = poly[r["c"] - r0["c"], m]/pat[m];
         eta = Max[Abs[db]/Abs[LB - LA], Abs[dg]/(Abs[LB] Abs[LB - LA])];
         rts = roots2[r, m]; sh = First[SortBy[rts, Abs[# - LB] &]]; oth = Last[SortBy[rts, Abs[# - LB] &]];
         {eta Exp[2 Abs[x]]/nt, Abs[sh - LB] < 4 eta Abs[LB], Abs[oth - LB] > 4 eta Abs[LB], eta}], {x, -6, 6, 1/4}, {y, {-Pi/36, 0, Pi/36}}]], {s, samples}], 2];
  Print["  over 4 random directions in F, u on a grid of the strip (x in [-6, 6]): max eta e^{2|x|}/|tau| = ", N[Max[stats[[All, 1]]], 4], ";  max eta = ", N[Max[stats[[All, 4]]], 3]];
  chk["eta(u) <= Kh |tau| e^{-2|x|} with a moderate Kh (< 1e4), eta < 1/20, and the sheet root is the unique root in the Rouche disc |L - L_B| < 4 eta |L_B| at every sampled point (including u = 0, i.e. mu = 1)",
   Max[stats[[All, 1]]] < 10^4 && Max[stats[[All, 4]]] < 1/20 && AllTrue[stats[[All, 2]], TrueQ] && AllTrue[stats[[All, 3]], TrueQ]]];

(* ============================== S4 ============================== *)
section["S4  the Laplace expansion and its derivatives along F, numerically"];
Sfun[tau_, u_?NumericQ] := Module[{r = redCoeffs[tau], m = Exp[SetPrecision[u, hp]]}, Log[sheet[r, m]]];
Sp[tau_, u_?NumericQ] := Module[{r = redCoeffs[tau], m = Exp[SetPrecision[u, hp]], L, dL},
   L = sheet[r, m];
   dL = -(dpat[m] L^2 + dpoly[r["b"], m] L + dpoly[r["c"], m])/(2 pat[m] L + poly[r["b"], m]);
   m dL/L];
Spp[tau_, u_?NumericQ] := Module[{d = 10^-20}, (Sp[tau, u + d] - Sp[tau, u - d])/(2 d)];
ucrit[tau_] := ucrit[tau] = uu /. FindRoot[Sp[tau, uu] == 0, {uu, 0}, WorkingPrecision -> 60, AccuracyGoal -> 45, PrecisionGoal -> 45];
PiC1[tau_, h_] := PiC1[tau, h] = Module[{uc = ucrit[tau], f},
   f[u_?NumericQ] := Exp[h Sfun[tau, u]];
   NIntegrate[f[u], {u, -4, Re[uc], 4}, WorkingPrecision -> wp, PrecisionGoal -> 22, AccuracyGoal -> Infinity, MaxRecursion -> 25]];
tau0 = SetPrecision[{1, -2, 3, 3, -1, -1}/300, prec];
theta = 1/5;
hs = Table[-k Exp[I theta], {k, {80, 160, 320}}];
extrap3[vals_, hv_] := Module[{a, b, c}, a /. First[Solve[Table[vals[[j]] == a + b/hv[[j]] + c/hv[[j]]^2, {j, 3}], {a, b, c}]]];
Module[{h = -7/5 + I/5, p00, beta0 = (1/6) Gamma[7/10 - I/10]^2/(2 Gamma[7/5 - I/5])},
  (* full range: at |h| ~ 1.4 the integrand decays only like e^{-8.4|u|}; [-4, 4] would truncate at ~1e-15 *)
  p00 = NIntegrate[Exp[h Sfun[ConstantArray[0, 6], u]], {u, -12, 0, 12}, WorkingPrecision -> wp, PrecisionGoal -> 22, MaxRecursion -> 25];
  chk["at tau = 0 the period on the reduced sheet is the Beta integral (1/6) Gamma(-h/2)^2/(2 Gamma(-h)) (h = -7/5 + i/5)", Abs[p00/beta0 - 1] < 10^-20]];
chk["S_0(u) = log(2 cosh 6u): S_0'(0) = 0, S_0''(0) = 36 exactly", (D[Log[2 Cosh[6 uu]], uu] /. uu -> 0) === 0 && (D[Log[2 Cosh[6 uu]], {uu, 2}] /. uu -> 0) === 36];
Module[{tF, pb, pc, cb, cc, symOK, sEven},
  SeedRandom[91]; tF = randF[1/20];
  {pb, pc} = fullCoeffs[tF];
  cb = PadRight[CoefficientList[pb, mu], 28]; cc = PadRight[CoefficientList[pc, mu], 28];
  symOK = Max[Abs[cb + Reverse[cb]]] < 10^-60 && Max[Abs[cc + Reverse[cc]]] < 10^-60;
  sEven = Max[Table[Abs[Sfun[tau0, x] - Sfun[tau0, -x]], {x, {1/10, 3/10, 7/10}}]];
  chk["on F the curve is invariant under mu -> 1/mu: pa(mu) = -mu^27 pa(1/mu) exactly, and pb, pc likewise (coefficients c_k = -c_{27-k}, to 1e-60 at a random point of F); hence the sheet is even in u and u_c = 0 on F (max |S(u) - S(-u)| = " <> ToString[N[sEven, 3]] <> ")",
   symOK && sEven < 10^-30 && Expand[mu^27 (mu^-9 (mu^-3 - 1)^3) + mu^9 (mu^3 - 1)^3] === 0]];
Module[{uc = ucrit[tau0], s0, s2, ratios, rInf, rInfWrong},
  s0 = Sfun[tau0, uc]; s2 = Spp[tau0, uc];
  Print["  u_c(tau0) = ", N[uc, 8], ";  S(u_c) - log 2 = ", N[s0 - Log[2], 8], ";  S''(u_c) = ", N[s2, 10]];
  chk["the critical point stays near mu = 1: |u_c(tau0)| < 0.05", Abs[uc] < 1/20];
  ratios = Table[PiC1[tau0, h]/(Exp[h s0] Sqrt[2 Pi/(-h s2)]), {h, hs}];
  rInf = extrap3[ratios, hs];
  rInfWrong = extrap3[Table[PiC1[tau0, h]/(Exp[h s0] Sqrt[2 Pi/(-h 36)]), {h, hs}], hs];
  Print["  ratios at |h| = 80, 160, 320 (arg(-h) = 1/5): ", N[ratios, 10], ";  extrapolated: ", N[rInf, 10], ";  with S''(0) = 36 instead: ", N[rInfWrong, 10]];
  chk["the leading Laplace term at the tau-dependent critical point is asymptotically exact on the reduced sheet: the ratio extrapolates to 1 (to 1e-6)", Abs[rInf - 1] < 10^-6];
  chk["CONTROL: with S''(0) = 36 in place of S''(u_c(tau0)) the extrapolated ratio differs from 1 (> 1e-4)", Abs[rInfWrong - 1] > 10^-4]];
Module[{delta = 10^-9, rows},
  rows = Table[Module[{e = basisF[[j]], dS, dS0, dPref, Dh, DhWrong, Dinf, DinfWrong},
      dS = (Sfun[tau0 + delta e, ucrit[tau0]] - Sfun[tau0 - delta e, ucrit[tau0]])/(2 delta);
      dS0 = (Sfun[tau0 + delta e, 1/20] - Sfun[tau0 - delta e, 1/20])/(2 delta);        (* control: u = 1/20 (on F, u_c = 0 exactly, so u = 0 would not be a control) *)
      dPref = -(1/2) (Log[Spp[tau0 + delta e, ucrit[tau0 + delta e]]] - Log[Spp[tau0 - delta e, ucrit[tau0 - delta e]]])/(2 delta);
      Dh = Table[(Log[PiC1[tau0 + delta e, h]] - Log[PiC1[tau0 - delta e, h]])/(2 delta) - h dS, {h, hs}];
      DhWrong = Table[(Log[PiC1[tau0 + delta e, h]] - Log[PiC1[tau0 - delta e, h]])/(2 delta) - h dS0, {h, hs}];
      Dinf = extrap3[Dh, hs]; DinfWrong = extrap3[DhWrong, hs];
      {Abs[Dinf - dPref], Abs[DinfWrong - dPref], N[Dinf, 8], N[dPref, 8]}], {j, 4}];
  Print["  d log Pi - h dS(u_c), extrapolated, versus -(1/2) d log S''(u_c(tau);tau), along e_[-1], e_[4], d3, d6: ", rows[[All, 3 ;; 4]]];
  Print["  |differences|: ", N[rows[[All, 1]], 3], ";  with u = 1/20 in place of u_c: ", N[rows[[All, 2]], 3]];
  chk["the expansion may be differentiated along F: d log Pi = h dS(u_c) - (1/2) d log S''(u_c) + O(1/h) along all four directions (extrapolated agreement to 1e-5)",
   Max[rows[[All, 1]]] < 10^-5];
  chk["CONTROL: with dS taken at u = 1/20 instead of u_c the h-linear term does not cancel (mismatch > 1e-3 in some direction)", Max[rows[[All, 2]]] > 10^-3]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Print["  messages: ", Length[$msgLog], " ", StringTake[ToString[DeleteDuplicates[$msgLog]], UpTo[400]]];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
