(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-symb.wls : the small symbolic identities of the tacnode section (ssec:E8tac), checked exactly, with numerical
   confirmation and controls.  No data files are read.
   (1) eq:E8bessel, the model integral on the node contour:  int_0^inf e^{alpha Y^2 + beta Y^-2} (1 + Y^-2) dY
       = (sqrt(pi)/2) e^{-2 sqrt(alpha beta)} ((-alpha)^{-1/2} + (-beta)^{-1/2}), Re alpha, Re beta < 0 (symbolic for real
       negative parameters, numerical to 20 digits for complex ones);
   (2) eq:E8hairpin, the model integral on the hairpin (0 -> Y+ on the positive axis, the upper half-circle to -Y+, then to
       -infinity): = (sqrt(pi)/2) e^{+2 sqrt(alpha beta)} ((-beta)^{-1/2} - (-alpha)^{-1/2}), through the substitutions
       u = Y - Y+^2/Y, v = Y + Y+^2/Y (symbolic identities) and numerically along the three legs;
   (3) the apex prefactor of lem:E8tacapex:  eps (c0/2) ((-alpha)^{-1/2} + (-beta)^{-1/2}) = sqrt(2/(-h)) (1/k1 + 1/k2) in
       absolute value at Lambda0 = +-2, the hairpin analogue with 1/k2 - 1/k1, and Stirling for eq:E8Pi0;
   (4) eq:E8descentfn, the descent functions of the model on the two contours, the saddle values of lem:E8tacmodel(c),
       Phi0''(Y+-) = 8 kappa a1/(a1 - a2)^2, and the values quoted in the proof of lem:E8tacdescent.
   Exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nCtrl = 0; nCtrlSeen = 0;
check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
ctrl[name_, detected_] := (nCtrl++; If[TrueQ[detected], nCtrlSeen++; Print["PASS  CONTROL detected: ", name], nFail++; Print["FAIL  CONTROL NOT detected: ", name]]);
Print["e8lg-symb.wls   ", DateString[]];

(* ---------- (1) the node-contour model integral ---------- *)
Print["=== (1) eq:E8bessel"];
bes[al_, be_] := (Sqrt[Pi]/2) Exp[-2 Sqrt[-al] Sqrt[-be]] (1/Sqrt[-al] + 1/Sqrt[-be]);
symb1 = Integrate[Exp[-a Y^2 - b/Y^2] (1 + 1/Y^2), {Y, 0, Infinity}, Assumptions -> a > 0 && b > 0];
check["symbolic: int_0^inf e^{-a Y^2 - b/Y^2} (1 + Y^-2) dY = (sqrt(pi)/2) e^{-2 sqrt(ab)} (a^{-1/2} + b^{-1/2}) for a, b > 0",
  FullSimplify[symb1 - bes[-a, -b], a > 0 && b > 0] === 0];
Print["  Integrate gave: ", symb1];
ctrl["with e^{+2 sqrt(ab)} the identity is false", ! (FullSimplify[symb1 - (Sqrt[Pi]/2) Exp[2 Sqrt[a b]] (1/Sqrt[a] + 1/Sqrt[b]), a > 0 && b > 0] === 0)];
cplxPairs = {{-1, -2}, {-1 + 3/10 I, -2 - 1/5 I}, {-3/2 - 2/5 I, -1/2 + 1/4 I}, {-1/3 + I/2, -5/2 - I/3}};
(* the half-line is split at the saddle |beta/alpha|^{1/4}: over (0, infinity) in one piece NIntegrate mishandles the
   oscillatory essential singularity at 0 for complex beta (it returned values off by 0.1 to 0.3 with no warning) *)
num1 = Table[Module[{al = p[[1]], be = p[[2]], nint, Yp = N[Abs[p[[2]]/p[[1]]]^(1/4), 40]},
    nint = Quiet[NIntegrate[Exp[al Y^2 + be/Y^2] (1 + 1/Y^2), {Y, 0, Yp, Infinity}, WorkingPrecision -> 40, PrecisionGoal -> 25, AccuracyGoal -> 30, MaxRecursion -> 20], NIntegrate::precw];
    Abs[nint - N[bes[al, be], 40]]], {p, cplxPairs}];
Print["  numerical differences at four (alpha, beta), two of them complex: ", ScientificForm[N[num1, 3]]];
check["numerically to 20 digits at four parameter pairs in the sector Re alpha, Re beta < 0 (principal branches, sqrt(alpha beta) := sqrt(-alpha) sqrt(-beta))", Max[num1] < 10^-20];

(* ---------- (2) the hairpin model integral ---------- *)
Print["=== (2) eq:E8hairpin"];
hair[al_, be_] := (Sqrt[Pi]/2) Exp[2 Sqrt[-al] Sqrt[-be]] (1/Sqrt[-be] - 1/Sqrt[-al]);
(* the substitutions: Yp^2 = sqrt(beta/alpha) *)
check["with Y+^2 = sqrt(beta/alpha) (a, b > 0, alpha = -a, beta = -b):  alpha Y^2 + beta Y^-2 = alpha (Y - Y+^2/Y)^2 - 2 sqrt(alpha beta) = alpha (Y + Y+^2/Y)^2 + 2 sqrt(alpha beta)",
  Module[{al = -a, be = -b, Yp2 = Sqrt[b/a]},
   FullSimplify[al Y^2 + be/Y^2 - (al (Y - Yp2/Y)^2 - 2 Sqrt[a b]), a > 0 && b > 0 && Y > 0] === 0 &&
    FullSimplify[al Y^2 + be/Y^2 - (al (Y + Yp2/Y)^2 + 2 Sqrt[a b]), a > 0 && b > 0 && Y > 0] === 0]];
check["the measure splits: (1 + Y^-2) dY = (1/2)(1 + Y+^-2) du + (1/2)(1 - Y+^-2) dv with u = Y - Y+^2/Y, v = Y + Y+^2/Y",
  Module[{Yp2 = yp^2}, Simplify[(1 + 1/Y^2) - ((1/2) (1 + 1/Yp2) D[Y - Yp2/Y, Y] + (1/2) (1 - 1/Yp2) D[Y + Yp2/Y, Y])] === 0]];
check["the u-part reproduces eq:E8bessel on the node contour: (1/2)(1 + Y+^-2) e^{-2 sqrt(ab)} sqrt(pi/a) = (sqrt(pi)/2) e^{-2 sqrt(ab)} (a^{-1/2} + b^{-1/2}) with Y+^-2 = sqrt(a/b)",
  FullSimplify[(1/2) (1 + Sqrt[a/b]) Exp[-2 Sqrt[a b]] Sqrt[Pi/a] - bes[-a, -b], a > 0 && b > 0] === 0];
check["the v-part gives eq:E8hairpin on the hairpin: -(1/2)(1 - Y+^-2) e^{2 sqrt(ab)} sqrt(pi/a) = (sqrt(pi)/2) e^{2 sqrt(ab)} (b^{-1/2} - a^{-1/2})",
  FullSimplify[-(1/2) (1 - Sqrt[a/b]) Exp[2 Sqrt[a b]] Sqrt[Pi/a] - hair[-a, -b], a > 0 && b > 0] === 0];
hairNum[al_, be_, Yp_] := Module[{f, leg1, leg2, leg3},
   f[Y_] := Exp[al Y^2 + be/Y^2] (1 + 1/Y^2);
   leg1 = Quiet[NIntegrate[f[Y], {Y, 0, Yp}, WorkingPrecision -> 40, PrecisionGoal -> 25, AccuracyGoal -> 30, MaxRecursion -> 20], NIntegrate::precw];
   leg2 = Quiet[NIntegrate[f[Yp Exp[I ph]] I Yp Exp[I ph], {ph, 0, Pi}, WorkingPrecision -> 40, PrecisionGoal -> 25, AccuracyGoal -> 30, MaxRecursion -> 20], NIntegrate::precw];
   leg3 = -Quiet[NIntegrate[f[t], {t, Yp, Infinity}, WorkingPrecision -> 40, PrecisionGoal -> 25, AccuracyGoal -> 30, MaxRecursion -> 20], NIntegrate::precw];   (* Y = -t from -Yp to -inf; f is even *)
   leg1 + leg2 + leg3];
check["consistency of the legs: leg1 - leg3 (the positive half-line split at Y+) reproduces eq:E8bessel to 20 digits at the four pairs",
  And @@ Table[Module[{al = p[[1]], be = p[[2]], Yp, f, l1, l3}, Yp = N[Abs[be/al]^(1/4), 40]; f[Y_] := Exp[al Y^2 + be/Y^2] (1 + 1/Y^2);
     l1 = Quiet[NIntegrate[f[Y], {Y, 0, Yp}, WorkingPrecision -> 40, PrecisionGoal -> 25, AccuracyGoal -> 30, MaxRecursion -> 20], NIntegrate::precw];
     l3 = Quiet[NIntegrate[f[t], {t, Yp, Infinity}, WorkingPrecision -> 40, PrecisionGoal -> 25, AccuracyGoal -> 30, MaxRecursion -> 20], NIntegrate::precw];
     Abs[l1 + l3 - N[bes[al, be], 40]] < 10^-20], {p, cplxPairs}]];
num2 = Table[Module[{al = p[[1]], be = p[[2]]}, Abs[hairNum[al, be, N[Abs[be/al]^(1/4), 40]] - N[hair[al, be], 40]]], {p, cplxPairs}];
Print["  numerical differences on the three-leg hairpin at the four pairs: ", ScientificForm[N[num2, 3]]];
check["numerically to 20 digits: the hairpin integral (positive axis to Y+, upper half-circle, negative axis to -infinity) equals (sqrt(pi)/2) e^{+2 sqrt(alpha beta)} ((-beta)^{-1/2} - (-alpha)^{-1/2})", Max[num2] < 10^-20];
check["the radius of the half-circle does not matter (homotopy): the same at radius 2 Y+ and Y+/2 for the first complex pair",
  Module[{al = cplxPairs[[2, 1]], be = cplxPairs[[2, 2]], r0}, r0 = N[Abs[be/al]^(1/4), 40];
   Abs[hairNum[al, be, 2 r0] - N[hair[al, be], 40]] < 10^-20 && Abs[hairNum[al, be, r0/2] - N[hair[al, be], 40]] < 10^-20]];
ctrl["the node-contour formula does NOT give the hairpin integral (they differ by e^{4 sqrt(alpha beta)} in size)",
  Abs[hairNum[-1, -2, N[2^(1/4), 40]] - N[bes[-1, -2], 40]] > 1/10];
ctrl["with the + combination ((-alpha)^{-1/2} + (-beta)^{-1/2}) the hairpin formula fails",
  Abs[hairNum[-1, -2, N[2^(1/4), 40]] - N[(Sqrt[Pi]/2) Exp[2 Sqrt[2]] (1 + 1/Sqrt[2]), 40]] > 1/10];

(* ---------- (3) the apex prefactor ---------- *)
Print["=== (3) the apex prefactor of lem:E8tacapex"];
apexOK = And @@ Table[Module[{a1 = L0 k1^2/2, a2 = L0 k2^2/2, p = h s/L0, al, be, c0, pref, prefH},
    al = p kap a1/(a1 - a2)^2; be = p kap a2/(a1 - a2)^2; c0 = 2 Sqrt[kap]/(a1 - a2);
    pref = Sqrt[s] (c0/2) (1/Sqrt[-al] + 1/Sqrt[-be]);
    prefH = Sqrt[s] (c0/2) (1/Sqrt[-be] - 1/Sqrt[-al]);
    FullSimplify[Abs[pref] - Sqrt[2/(-h)] (1/k1 + 1/k2), k2 > k1 > 0 && h < 0 && kap > 0 && s > 0] === 0 &&
     FullSimplify[Abs[prefH] - Sqrt[2/(-h)] (1/k1 - 1/k2), k2 > k1 > 0 && h < 0 && kap > 0 && s > 0] === 0], {L0, {-2, 2}}];
check["at Lambda0 = -2 and +2, with a_i = Lambda0 k_i^2/2, p = h s/Lambda0, alpha = p kappa a1/(a1-a2)^2, beta likewise, c0 = 2 sqrt(kappa)/(a1-a2): |eps (c0/2)((-alpha)^{-1/2} + (-beta)^{-1/2})| = sqrt(2/(-h)) (1/k1 + 1/k2) and the hairpin combination gives sqrt(2/(-h)) |1/k2 - 1/k1|; s and Lambda0 cancel", apexOK];
ctrl["with sqrt(Lambda0/(-h)) in place of sqrt(2/(-h)) the identity fails at Lambda0 = -2",
  Module[{L0 = -2, a1, a2, p, al, be, c0, pref}, a1 = L0 k1^2/2; a2 = L0 k2^2/2; p = h s/L0;
   al = p kap a1/(a1 - a2)^2; be = p kap a2/(a1 - a2)^2; c0 = 2 Sqrt[kap]/(a1 - a2);
   pref = Sqrt[s] (c0/2) (1/Sqrt[-al] + 1/Sqrt[-be]);
   ! (FullSimplify[Abs[pref] - Sqrt[L0/(-h)] (1/k1 + 1/k2), k2 > k1 > 0 && h < 0 && kap > 0 && s > 0] === 0)]];
stir = Table[N[Gamma[-hh/2]/Gamma[(1 - hh)/2]/Sqrt[2/(-hh)], 30], {hh, {-100, -1000, -10000}}];
Print["  Stirling: Gamma(-h/2)/Gamma((1-h)/2) / sqrt(2/(-h)) at h = -100, -1000, -10000: ", N[stir, 12]];
check["Stirling for eq:E8Pi0: Gamma(-h/2)/Gamma((1-h)/2) = sqrt(2/(-h)) (1 + O(1/h)) (the ratio is 1 + c/h with |c| < 1 at h = -10^4)", Abs[stir[[3]] - 1] < 10^-4 && Abs[(stir[[3]] - 1)/(stir[[2]] - 1) - 1/10] < 1/50];

(* ---------- (4) the descent functions ---------- *)
Print["=== (4) eq:E8descentfn and the saddle data"];
descOK = And @@ Table[Module[{a1 = L0 k1^2/2, a2 = L0 k2^2/2, Phi0, Yp, Pplus, Pminus, dplus, dminus},
    Phi0[Y_] := gam/2 + kap (a1 Y^2 + a2/Y^2 - a1 - a2)/(a1 - a2)^2;
    Yp = Sqrt[k2/k1];
    Pplus = gam/2 - (L0/2) kap/(k1 + k2)^2; Pminus = gam/2 - (L0/2) kap/(k1 - k2)^2;         (* lem:E8tacmodel(c) *)
    dplus = kap (k1 Y - k2/Y)^2/(2 (k1^2 - k2^2)^2); dminus = kap (k1 Y + k2/Y)^2/(2 (k1^2 - k2^2)^2);
    Simplify[Phi0[Yp] - Pplus, k2 > k1 > 0] === 0 && Simplify[Phi0[I Yp] - Pminus, k2 > k1 > 0] === 0 &&
     Simplify[(Phi0[Y] - Pplus)/L0 - dplus, k2 > k1 > 0] === 0 && Simplify[(Phi0[Y] - Pminus)/L0 - dminus, k2 > k1 > 0] === 0 &&
     Simplify[(D[Phi0[Y], {Y, 2}] /. Y -> Yp) - 8 kap a1/(a1 - a2)^2, k2 > k1 > 0] === 0 &&
     Simplify[(D[Phi0[Y], {Y, 2}] /. Y -> I Yp) - 8 kap a1/(a1 - a2)^2, k2 > k1 > 0] === 0 &&
     Simplify[(dplus /. Y -> 1) - kap/(2 (k1 + k2)^2), k2 > k1 > 0] === 0 &&
     Simplify[(dminus /. Y -> Yp) - 2 kap k1 k2/(k1^2 - k2^2)^2, k2 > k1 > 0] === 0 &&
     Simplify[(dminus /. Y -> Yp Exp[I ph]) - 2 kap k1 k2 Cos[ph]^2/(k1^2 - k2^2)^2, k2 > k1 > 0 && ph > 0] === 0], {L0, {-2, 2}}];
check["at Lambda0 = -2 and +2: Phi0(Y+) and Phi0(i Y+) are the values of lem:E8tacmodel(c); (Phi0(Y) - Phi0(Y+))/Lambda0 = kappa (k1 Y - k2/Y)^2 / 2(k1^2-k2^2)^2 and (Phi0(Y) - Phi0(i Y+))/Lambda0 = kappa (k1 Y + k2/Y)^2 / 2(k1^2-k2^2)^2 identically in Y; Phi0''(Y+-) = 8 kappa a1/(a1-a2)^2; D+(1) = kappa/2(k1+k2)^2, D-(Y+) = 2 kappa k1 k2/(k1^2-k2^2)^2, and on the half-circle D- = 2 kappa k1 k2 cos^2(phi)/(k1^2-k2^2)^2", descOK];
ctrl["the two descent functions are not interchangeable: kappa (k1 Y + k2/Y)^2/2(k1^2-k2^2)^2 is NOT (Phi0(Y) - Phi0(Y+))/Lambda0",
  Module[{L0 = -2, a1, a2, Phi0, Pplus}, a1 = L0 k1^2/2; a2 = L0 k2^2/2;
   Phi0[Y_] := gam/2 + kap (a1 Y^2 + a2/Y^2 - a1 - a2)/(a1 - a2)^2; Pplus = gam/2 - (L0/2) kap/(k1 + k2)^2;
   ! (Simplify[(Phi0[Y] - Pplus)/L0 - kap (k1 Y + k2/Y)^2/(2 (k1^2 - k2^2)^2), k2 > k1 > 0] === 0)]];
check["the model exponent alpha Y^2 + beta Y^-2 (alpha, beta < 0) takes the value -2 sqrt(alpha beta) at Y^2 = sqrt(beta/alpha) and +2 sqrt(alpha beta) at Y^2 = -sqrt(beta/alpha)",
  Module[{al = -a, be = -b}, FullSimplify[(al Y^2 + be/Y^2 /. Y -> (b/a)^(1/4)) + 2 Sqrt[a b], a > 0 && b > 0] === 0 &&
    FullSimplify[(al Y^2 + be/Y^2 /. Y -> I (b/a)^(1/4)) - 2 Sqrt[a b], a > 0 && b > 0] === 0]];
Print["done in ", tm[], " s;  controls detected: ", nCtrlSeen, " of ", nCtrl];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
