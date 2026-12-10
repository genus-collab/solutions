#!/usr/bin/env wolframscript
(* hg-tails.wls -- the Stirling-tail identities behind h^X = S(hbar) = h^Z (group-independent part of the
   higher-genus argument, TypeDCRC Section 6 transported to E6, E7, E8).  Exact, truncation-matched.
     T1  orbifold end:   tail[ Gamma(f - hbar/2) Gamma(1 - f - hbar/2) / Gamma(-hbar) ] = S(hbar) - log Delta_c,
         Delta_c = Tseng's series of eq:Deltafinal at lambda = nu (so log D_X|_c = -log Delta_c, TypeDCRC prop:DX_closed),
         for every age pair of 2T, 2O, 2I and for the untwisted column Gamma(-hbar/2)^2/(z Gamma(-hbar));
         in the direct form (Stirling at x = -hbar/2, Re hbar < 0) and in the reflected form (sector S_+, Re hbar > 0).
     T2  resolution end: tail[ G_p ] = S(hbar) + log D_(a1 nu, a2 nu),  G_p = Gamma(-a1 hbar/2) Gamma(-a2 hbar/2)/Gamma(-hbar),
         for (a1, a2) = (-2j, 2j+2), j = 1..4 (the arm weights of E6, E7, E8), both forms.
     T3  curve block:    Gamma(1+hbar)(1 - (2/z) H_hbar omega) = Gamma(1 + hbar - 2 omega/z) Gamma(1 + omega/z)^2 to first order
         in the nilpotent omega (the Gamma class of T_Z|_C), its tail is -log D_(2 nu - 2 omega) = -log D_(2 nu) + (2 omega/z)
         Sum_j B_2j hbar^-2j/(2j), the tail of (2/z) H_hbar is -(2/z) Sum_j B_2j hbar^-2j/(2j), and H_{-1-hbar} - H_hbar = pi cot(pi hbar).
     T4  times C:        the orbifold shift of Tseng's series for the weight sigma and the resolution shift of Givental's
         factor are the same series log D_(sigma) = -S(sigma/z), sector- and point-independent.
   Controls: an age shifted by 1/12; Delta for Delta^-1; the Tseng sum one order short (the top order is tested);
   weights (-2j-1, 2j+3); the denominator Gamma(-2 hbar); H_{-1-2 hbar}; the off-diagonal with the wrong sign.
   Run:  bash scripts/run-wl-tc.sh 600 work/hg/scripts/hg-tails.wls > work/hg/logs/hg-tails.log 2>&1                 *)

Get[FileNameJoin[{DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "hg-lib.wl"}]];
Print["hg-tails.wls   ", DateString[]];
NN = 8; KK = 2 NN - 1;        (* S to j <= 8 (z^15), tailG and logDelta to k <= 15: matched *)
Print["  truncation: S to j <= ", NN, ", tails and Tseng sums to k <= ", KK, " (order z^", KK, ")"];

groups = {"e6", "e7", "e8"};
gdata = Association[Table[g -> hgGet["data/" <> g <> "/" <> g <> "-group-data.m"], {g, groups}]];
Do[Print["  input ", "data/" <> g <> "/" <> g <> "-group-data.m", "  sha256 ", hgSha["data/" <> g <> "/" <> g <> "-group-data.m"]], {g, groups}];
agesOf[g_] := "ages" /. gdata[g];

(* ============================== T1 ============================== *)
section["T1  orbifold end: tails of the columns of B against S(hbar) - log Delta_c"];
tailDirect[f1_, f2_] := tailG[-hb/2, f1, KK] + tailG[-hb/2, f2, KK] - tailG[-hb, 0, KK];
tailRefl[f1_, f2_]   := -tailG[hb/2, 1 - f1, KK] - tailG[hb/2, 1 - f2, KK] + tailG[hb, 1, KK];
tgtOP[f1_, f2_]      := Sfun[hb, NN] - logDelta[f1, f2, KK];     (* not "target": a global of tc-launch.wls *)
allAges = DeleteDuplicates[Join @@ (agesOf /@ groups)];
Print["  age pairs tested (all three groups): ", allAges];
chk["every age pair of the three groups has f1 + f2 = 1 (twisted) or (0, 0) (untwisted)",
  And @@ (((#[[1]] + #[[2]] == 1) || (# == {0, 0})) & /@ allAges)];
chk["eq:Deltafinal from the s_k of eq:sk (s_k = (k-1)!/lambda^k) equals the Bernoulli form, all age pairs",
  And @@ (isZero[logDeltaSk[#[[1]], #[[2]], KK] - logDelta[#[[1]], #[[2]], KK]] & /@ allAges)];
chk["log Delta_c has odd orders only, closed form 2 Sum_j B_2j(f) (z/nu)^(2j-1)/(2j(2j-1)) (TypeDCRC prop:DX_closed with the sign)",
  And @@ (isZero[logDelta[#[[1]], #[[2]], KK] - 2 Sum[BernoulliB[2 j, #[[1]]] (z/nu)^(2 j - 1)/(2 j (2 j - 1)), {j, 1, NN}]] & /@ allAges)];
chk["T1 direct form:    tail[Gamma(f1 - hbar/2) Gamma(f2 - hbar/2)/Gamma(-hbar)] = S(hbar) - log Delta_c, all age pairs",
  And @@ (isZero[tailDirect[#[[1]], #[[2]]] - tgtOP[#[[1]], #[[2]]]] & /@ allAges)];
chk["T1 reflected form: tail[Gamma(1+hbar)/(Gamma(1-f1+hbar/2) Gamma(1-f2+hbar/2))] = the same series, all age pairs",
  And @@ (isZero[tailRefl[#[[1]], #[[2]]] - tgtOP[#[[1]], #[[2]]]] & /@ allAges)];
chk["T1 untwisted column Gamma(-hbar/2)^2/(z Gamma(-hbar)): tail = S(hbar) - 2 S(nu/z) = S(hbar) - log Delta_0 (both forms)",
  isZero[tailDirect[0, 0] - (Sfun[hb, NN] - 2 Sfun[nu/z, NN])] && isZero[tailRefl[0, 0] - (Sfun[hb, NN] - 2 Sfun[nu/z, NN])]];
Print["  example, age 1/4:  S(hbar) - log Delta = ", Collect[Normal[Series[tgtOP[1/4, 3/4], {z, 0, 5}]], z]];
ctrl["age 1/4 shifted to 1/3 in Delta only: the identity fails",
  ! isZero[tailDirect[1/4, 3/4] - tgtOP[1/3, 2/3]]];
ctrl["Delta for Delta^-1 (S(hbar) + log Delta_c): the identity fails for every twisted age",
  And @@ (! isZero[tailDirect[#[[1]], #[[2]]] - (Sfun[hb, NN] + logDelta[#[[1]], #[[2]], KK])] & /@ Select[allAges, # =!= {0, 0} &])];
ctrl["Tseng sum one order short (k <= " <> ToString[KK - 2] <> "): the difference is nonzero and starts at order z^" <> ToString[KK],
  Module[{d = tailDirect[1/6, 5/6] - (Sfun[hb, NN] - logDelta[1/6, 5/6, KK - 2])}, ! isZero[d] && lowOrder[d] == KK]];

(* ============================== T2 ============================== *)
section["T2  resolution end: tails of the corner Gamma ratios G_p against S(hbar) + log D_p"];
tailGpD[a1_, a2_] := tailG[-a1 hb/2, 0, KK] + tailG[-a2 hb/2, 0, KK] - tailG[-hb, 0, KK];           (* direct *)
reflArg[a_] := If[a > 0, -tailG[a hb/2, 1, KK], tailG[-a hb/2, 0, KK]];   (* Gamma(-a hbar/2): reflect when -a hbar/2 has Re < 0 in S_+ *)
tailGpR[a1_, a2_] := reflArg[a1] + reflArg[a2] + tailG[hb, 1, KK];                                   (* reflected, 1/Gamma(-hbar) -> Gamma(1+hbar) *)
tgtLR[a1_, a2_] := Sfun[hb, NN] + logDG[{a1 nu, a2 nu}, NN];
wts = Table[{-2 j, 2 j + 2}, {j, 1, 4}];
Print["  weight pairs (units of nu): ", wts, " = the arms of E6 (j <= 2), E7 (j <= 3), E8 (j <= 4), both orderings"];
chk["T2 direct form:    tail[Gamma(j hbar) Gamma(-(j+1) hbar)/Gamma(-hbar)] = S(hbar) + log D_(-2j nu, (2j+2) nu), j = 1..4",
  And @@ (isZero[tailGpD[#[[1]], #[[2]]] - tgtLR[#[[1]], #[[2]]]] & /@ wts)];
chk["T2 reflected form: tail[Gamma(j hbar) Gamma(1+hbar)/Gamma(1+(j+1) hbar)] = the same series, j = 1..4",
  And @@ (isZero[tailGpR[#[[1]], #[[2]]] - tgtLR[#[[1]], #[[2]]]] & /@ wts)];
chk["T2 is symmetric in (a1, a2): the E6 file's ordering (4, -2) gives the same tail as (-2, 4)",
  isZero[tailGpD[4, -2] - tailGpD[-2, 4]] && isZero[tailGpR[4, -2] - tailGpR[-2, 4]]];
chk["log D_(a1 nu, a2 nu) is odd in z: the weights (-2j, 2j+2) give S(j hbar) - S((j+1) hbar)",
  And @@ (isZero[logDG[{-2 j nu, (2 j + 2) nu}, NN] - (Sfun[j hb, NN] - Sfun[(j + 1) hb, NN])] & /@ Range[4])];
Print["  example, j = 1:  S(hbar) + log D_(-2nu, 4nu) = ", Collect[Normal[Series[tgtLR[-2, 4], {z, 0, 5}]], z]];
ctrl["weights (-2j-1, 2j+3) in D only: the identity fails for j = 1..4",
  And @@ (! isZero[tailGpD[-2 #, 2 # + 2] - (Sfun[hb, NN] + logDG[{(-2 # - 1) nu, (2 # + 3) nu}, NN])] & /@ Range[4])];
ctrl["denominator Gamma(-2 hbar) in place of Gamma(-hbar): the global term is 2 S(hbar) - S(2 hbar), not S(hbar)",
  Module[{t = tailG[hb, 0, KK] + tailG[-2 hb, 0, KK] - tailG[-2 hb, 0, KK]}, ! isZero[t - tgtLR[-2, 4]]]];

(* ============================== T3 ============================== *)
section["T3  the curve block: the Gamma class of T_Z|_C and the QRR factor at the nilpotent weight 2 nu - 2 omega_C"];
(* (a) exact: Gamma(1+hbar-2 om/z) Gamma(1+om/z)^2 to first order in om *)
gcl = Normal[Series[Exp[LogGamma[1 + hb - 2 om/z] + 2 LogGamma[1 + om/z]], {om, 0, 1}]];
chk["T3a Gamma(1+hbar-2om/z) Gamma(1+om/z)^2 = Gamma(1+hbar)(1 - (2/z) H_hbar om) to first order in om, H_x = psi(1+x) + gamma (exact)",
  FullSimplify[gcl - Gamma[1 + hb] (1 - (2/z) HarmonicNumber[hb] om)] === 0];
(* (b) tails: tail log Gamma(1+hbar-2om/z) = S(hbar - 2om/z) = -log D_(2nu-2om), first order in om *)
tailCurve = Normal[Series[tailG[hb - 2 om/z, 1, KK], {om, 0, 1}]];
predCurve = Normal[Series[-logDG[{2 nu - 2 om}, NN], {om, 0, 1}]];
chk["T3b tail[Gamma(1+hbar-2om/z)] = -log D_(2nu - 2 omega_C) to first order in om: diagonal S(hbar), off-diagonal (2om/z) Sum_j B_2j hbar^-2j/(2j)",
  isZero[tailCurve - predCurve] && isZero[Coefficient[predCurve, om, 0] - Sfun[hb, NN]] &&
  isZero[Coefficient[predCurve, om, 1] - (2/z) Sum[BernoulliB[2 j] hb^(-2 j)/(2 j), {j, 1, NN}]]];
(* (c) the tail of the harmonic number: psi(1+h) ~ log h + 1/(2h) - Sum_j B_2j/(2j h^2j) *)
psiSer = Normal[Series[PolyGamma[0, 1 + h], {h, Infinity, 2 NN}]];
tailH = Simplify[psiSer - Log[h] - 1/(2 h)] /. h -> hb;
chk["T3c tail[(2/z) H_hbar] = -(2/z) Sum_j B_2j hbar^-2j/(2j): minus the om-coefficient of T3b, so Gamma(1+hbar)(1 - (2/z)H om) has the tail of T3b",
  isZero[(2/z) tailH + Coefficient[predCurve, om, 1]]];
(* (d) H_{-1-hbar} - H_hbar = pi cot(pi hbar): elementary, so H_{-1-hbar} (the form in A^{-1}_pred) and H_hbar have the same tail *)
refl = FullSimplify[HarmonicNumber[-1 - h] - HarmonicNumber[h] - Pi Cot[Pi h]];
reflNum = If[refl === 0, 0, Block[{$MaxExtraPrecision = 500},
    Max[Table[Abs[N[HarmonicNumber[-1 - hh] - HarmonicNumber[hh] - Pi Cot[Pi hh], 40]], {hh, {17/5 + 3 I, -29/7 + I/3, 6 - 5 I/2}}]]]];
Print["  H_{-1-h} - H_h - pi cot(pi h): FullSimplify -> ", refl, If[refl === 0, "  (symbolic; no numerical fallback needed)", ";  max |.| at three points (40 digits) = " <> ToString[reflNum]]];
chk["T3d H_{-1-hbar} - H_hbar = pi cot(pi hbar) (reflection of psi; symbolic, or to 10^-30 at three points if the symbolic form fails)",
  refl === 0 || reflNum < 10^-30];
Print["  (in S_+, pi cot(pi hbar) = -i pi (1 + 2 q^2/(1 - q^2)): a constant plus exponentially small terms, no tail)"];
ctrl["H_{-1-2 hbar} in place of H_{-1-hbar}: its tail differs from the off-diagonal of T3b",
  ! isZero[(2/z) (tailH /. nu -> 2 nu) + Coefficient[predCurve, om, 1]]];
ctrl["the off-diagonal with the wrong sign (Gamma(1+hbar)(1 + (2/z) H om)) does not match the Gamma class",
  FullSimplify[gcl - Gamma[1 + hb] (1 + (2/z) HarmonicNumber[hb] om)] =!= 0];

(* ============================== T4 ============================== *)
section["T4  times C: both R-calibrations are multiplied by D_(sigma)"];
shiftOrb[f_] := (logDelta[f, 1 - f, KK] + Sum[BernoulliB[k + 1, 0]/(k (k + 1)) (z/sig)^k, {k, 1, KK}]) - logDelta[f, 1 - f, KK];
chk["T4 orbifold: Tseng's series for the weights (nu, nu, sigma), ages (f, 1-f, 0), minus the surface one is S(sigma/z) for every age (f-independent)",
  And @@ (isZero[shiftOrb[#[[1]]] - Sfun[sig/z, NN]] & /@ allAges)];
chk["T4 so log D_{X3}|_c - log D_X|_c = -S(sigma/z) = log D_(sigma) (with D_X = Delta^-1), and on the resolution log D_(a1 nu, a2 nu, sigma) - log D_(a1 nu, a2 nu) = log D_(sigma)",
  isZero[-Sfun[sig/z, NN] - logDG[{sig}, NN]] && And @@ (isZero[logDG[{#[[1]] nu, #[[2]] nu, sig}, NN] - logDG[{#[[1]] nu, #[[2]] nu}, NN] - logDG[{sig}, NN]] & /@ wts)];
Print["  the k = 0 term s_0 B_1(0) = (1/2) log sigma is the elementary prefactor sigma^(1/2), common to both ends (Dm_timesC_checks.wl)"];

finish["hg-tails"];
