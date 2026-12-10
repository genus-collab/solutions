(* corner-lib.wl -- agent corner (Route 2, item 2): the corner integrals of conventions.md (agent trop), exact in h.
   Shared definitions: check helpers, the exact closed forms (DERIVED in report / scripts), and a quadrature engine that evaluates
   the DEFINITIONS of the model integrals numerically (roots selected by the rules of conventions.md, FP rule implemented by
   subtracting the pure-slope part at an infinite end and adding its continued value, tails at the top by the exact Puiseux series of
   the model root, integrated term by term).
   Conventions: h the exponent, q = e^{i pi h}, z = 2/h.  G1(h) = Gamma(h) Gamma(-2h)/Gamma(-h)  [tangent weights (4,-2) or (-2,4)],
   G2(h) = Gamma(2h) Gamma(-3h)/Gamma(-h)  [tangent weights (-4,6)];  column factor of A^{-1} = G/z. *)

cnDir = Global`pkgSP <> "/route2/lr/corner";

(* ---------- checks ---------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0cn = AbsoluteTime[];
tmCn[] := "   [" <> ToString[Round[AbsoluteTime[] - T0cn, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmCn[]]);
sfE[x_] := If[x == 0, "0", Module[{m = MantissaExponent[N[Abs[x], 20]]}, ToString[NumberForm[10 m[[1]], {3, 2}]] <> "e" <> ToString[m[[2]] - 1]]];
s12[x_] := ToString[NumberForm[N[x, 20], 16, ExponentFunction -> (If[-12 < # < 12, Null, #] &)]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0cn, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------- closed forms ---------- *)
qq[h_] := Exp[I Pi h];
G1[h_] := Gamma[h] Gamma[-2 h]/Gamma[-h];
G2[h_] := Gamma[2 h] Gamma[-3 h]/Gamma[-h];
colF[{a1_, a2_}, h_] := Gamma[-a1 h/2] Gamma[-a2 h/2]/((2/h) Gamma[-h]);     (* the column factor of e6lg-apred2.m, z = 2/h *)
(* the Laurent-polynomial x Gamma-ratio forms *)
cfL = <|
   "KA1" -> Function[h, (qq[h]^2 - 1) G1[h]],
   "KA2" -> Function[h, (qq[h]^2 - qq[h]^-2) G2[h]],
   "KA1in" -> Function[h, (qq[h]^2 + 1) G1[h]],
   "KA2in" -> Function[h, (qq[h]^2 + 1 + qq[h]^-2) G2[h]],
   "PA1L" -> Function[h, -2 G1[h]], "PA1s" -> Function[h, 2 G1[h]],
   "PA2_1" -> Function[h, -(qq[h]^2 + 1) G2[h]], "PA2_2" -> Function[h, qq[h]^2 G2[h]], "PA2_3" -> Function[h, G2[h]]|>;
(* the Beta forms, as they come out of the derivations *)
cfB = <|
   "KA1" -> Function[h, I Pi qq[h] Gamma[1 - 2 h]/Gamma[1 - h]^2],
   "KA2" -> Function[h, -2 I Sin[Pi h] Gamma[-3 h] Gamma[1 + h]/Gamma[1 - 2 h]],
   "KA1in" -> Function[h, (qq[h]/2) Gamma[h]^2/Gamma[2 h]],
   "KA2in" -> Function[h, Gamma[2 h] Gamma[1 + h]/Gamma[1 + 3 h]],
   "PA1L" -> Function[h, -Gamma[h] Gamma[1 - 2 h]/Gamma[1 - h]], "PA1s" -> Function[h, Gamma[h] Gamma[1 - 2 h]/Gamma[1 - h]],
   "PA2_1" -> Function[h, qq[h] Gamma[-3 h] Gamma[1 + h]/Gamma[1 - 2 h]],
   "PA2_2" -> Function[h, qq[h]^3 qq[h]^-1 Gamma[2 h] Gamma[-3 h]/Gamma[-h]],
   "PA2_3" -> Function[h, qq[h]^-3 qq[h]^3 Gamma[2 h] Gamma[-3 h]/Gamma[-h]]|>;
(* the C plateau (exact in Q; log Q := -x3):
   KCp = sum_k ((-h)_k/k!)^2 Q^k (x3 + 2 psi(k+1) - 2 psi(k-h)),   KCm = KCp + 2 pi i 2F1(-h,-h;1;Q),
   PC (passage, gap 0, sheet Z_X) = 2 q Gamma(-h) Gamma(1+h) 2F1(-h,-h;1;Q),  loop = 4 pi i 2F1(-h,-h;1;Q). *)
FQ[h_, Q_] := Hypergeometric2F1[-h, -h, 1, Q];
KCpSer[h_, Q_, x3_, K_: 400] := Sum[(Pochhammer[-h, k]/k!)^2 Q^k (x3 + 2 PolyGamma[k + 1] - 2 PolyGamma[k - h]), {k, 0, K}];
KCmSer[h_, Q_, x3_, K_: 400] := KCpSer[h, Q, x3, K] + 2 Pi I FQ[h, Q];
PCcf[h_, Q_] := 2 qq[h] Gamma[-h] Gamma[1 + h] FQ[h, Q];
loopCf[h_, Q_] := 4 Pi I FQ[h, Q];
KCpLead[h_, x3_] := x3 - 2 HarmonicNumber[-1 - h];
KCmLead[h_, x3_] := x3 + 2 Pi I - 2 HarmonicNumber[-1 - h];

(* ---------- quadrature engine ---------- *)
wp = 60; pg = 40;
nint[f_, rng_List] := NIntegrate[f[u], Evaluate[Prepend[rng, u]], WorkingPrecision -> wp, PrecisionGoal -> pg, AccuracyGoal -> Infinity,
    MaxRecursion -> 60, Method -> {"GlobalAdaptive", Method -> {"GaussKronrodRule", "Points" -> 15}}];
SetAttributes[nint, HoldFirst];

(* model polynomials in (T, lambda) *)
polyA1[T_, lam_] := T^2 - T - lam;
polyA2[T_, lam_] := T^3 - T^2 + lam;
polyC[Z_, lam_, Q_] := Z^2 - (1 + Q - lam) Z + Q;
rootsA1[lam_] := {1/2 + Sqrt[1/4 + lam], 1/2 - Sqrt[1/4 + lam]};
rootsA2[lam_] := Module[{T}, T /. NSolve[polyA2[T, lam] == 0, T, WorkingPrecision -> wp + 20]];
rootsC[lam_, Q_] := Module[{b = 1 + Q - lam, d}, d = Sqrt[b^2 - 4 Q]; {(b + d)/2, (b - d)/2}];
(* d/dlambda of the model 1-forms *)
omA1[T_] := 1/((2 T - 1) T (1 - T));          (* d log(T/(1-T)) *)
dlA2[T_] := -1/(T^2 (3 T - 2));               (* d log T *)
omC[Z_, Q_] := 2 Z/(Q - Z^2);                 (* d log(Z^2/Q) *)

(* ---- exact FP ends by convergent Puiseux series of the model roots, integrated term by term ----
   The model 1-form is written Phi = sum_i coef_i log T_i + extraSlope * ell (ell = log lambda continued), e.g.
     A1: log(T/(1-T)) = 2 log T - ell + const   (since T(1-T) = -lambda),   A2: log(T_a/T_b),   C: log(Z^2/Q) = 2 log Z + const.
   Along the ray lambda = c sigma (ell = logc + log sigma):
   TOP (sigma >= s2): T_i = y_i(eps)/eps, eps = sigma^(-1/n), y_i analytic at eps = 0 (root of pyTop(y, eps)); the slope is
     sum coef_i/n + extraSlope; the rest is sum coef_i d log y_i;  FP = continuation from Re h < 0.
   BOTTOM (0 < sigma <= s1): T_i = mu^(p_i) y_i(mu), mu = sigma^(1/m), y_i analytic at mu = 0 (root of pyBot(y, mu)); the slope is
     sum coef_i p_i/m + extraSlope; FP = continuation from Re h > 0.
   Branches y_i(0) are chosen by matching the numerically selected root at the junction point. *)
(* run 2: the series arithmetic is done in FIXED precision fpS (run 1 used significance arithmetic, whose precision tracking collapsed to
   ~12 digits in the Newton iterations; see logs/corner-a-run1.log) *)
fpS = 120;
serNewton[py_, y0_, K_] := Block[{$MinPrecision = fpS, $MaxPrecision = fpS}, Module[{y = SetPrecision[y0, fpS], e},
   Do[y = Normal[Series[(y - py[y, e]/(D[py[yy, e], yy] /. yy -> y)), {e, 0, K}]], {Ceiling[Log[2, K + 1]] + 2}];
   Function[Evaluate[y /. e -> #]]]];
(* coefficients b_k of d/de of an expression in e *)
bCoeffs[phiExpr_, e_, K_] := Block[{$MinPrecision = fpS, $MaxPrecision = fpS},
   Module[{s = Series[D[phiExpr, e], {e, 0, K}]}, Table[SeriesCoefficient[s, k], {k, 0, K}]]];
(* relative error computed from the stored digits in fixed precision (no precision-tracking artefacts) *)
relErr[a_, b_] := Module[{bN = N[b, 90]}, Block[{$MinPrecision = 70, $MaxPrecision = 70}, Module[{aa = SetPrecision[a, 70], bb = SetPrecision[bN, 70]}, Abs[aa - bb]/Abs[bb]]]];
(* tailInt: exact term-wise integral from sigma2 to infinity of e^{h (logc + log sigma)} [slope/sigma - (1/n) eps^{n+1} dPhi/deps] d sigma,
   with dPhi/deps = sum_k b_k eps^k; the slope term by continuation from Re h < 0 *)
tailInt[h_, logc_, n_, slope_, bks_List, s2_] := Exp[h logc] (slope (-(s2^h)/h) +
     Sum[-(1/n) bks[[k + 1]] s2^(h - (1 + k)/n)/((1 + k)/n - h), {k, 0, Length[bks] - 1}]);
(* sheetsTop = {{coef, pyTop, y0candidates, Tnum at s2}..} *)
topTail[h_, logc_, n_, sheetsTop_, extraSlope_, s2_, K_] := Module[{e2 = N[s2^(-1/n), 80], slope, bks = 0, e},
   slope = Total[sheetsTop[[All, 1]]]/n + extraSlope;
   Do[Module[{cands = serNewton[sh[[2]], #, K] & /@ sh[[3]], yf},
      yf = First[SortBy[cands, Abs[#[e2]/e2 - sh[[4]]] &]];
      bks += sh[[1]] bCoeffs[Log[yf[e]], e, K]], {sh, sheetsTop}];
   Block[{$MinPrecision = fpS, $MaxPrecision = fpS}, tailInt[SetPrecision[h, fpS], SetPrecision[logc, fpS], n, slope, bks, SetPrecision[s2, fpS]]]];
(* sheetsBot = {{coef, p, pyBot, y0candidates, Tnum at s1}..};  returns the FP integral from sigma = 0 to s1 *)
bottomFP[h_, logc_, m_, sheetsBot_, extraSlope_, s1_, K_] := Module[{mu1 = N[s1^(1/m), 80], sN = N[s1, wp], slope, tot = 0, e},
   slope = Total[#[[1]] #[[2]] & /@ sheetsBot]/m + extraSlope;
   Do[Module[{cands = serNewton[sh[[3]], #, K] & /@ sh[[4]], yf, ds},
      yf = First[SortBy[cands, Abs[#[mu1] mu1^sh[[2]] - sh[[5]]] &]];
      ds = bCoeffs[Log[yf[e]], e, K];
      tot += Block[{$MinPrecision = fpS, $MaxPrecision = fpS}, Module[{hN = SetPrecision[h, fpS], sP = SetPrecision[s1, fpS]},
         sh[[1]] Sum[(1/m) ds[[j + 1]] sP^(hN + (j + 1)/m)/(hN + (j + 1)/m), {j, 0, K}]]]], {sh, sheetsBot}];
   Block[{$MinPrecision = fpS, $MaxPrecision = fpS}, Module[{hN = SetPrecision[h, fpS], sP = SetPrecision[s1, fpS]},
     Exp[hN SetPrecision[logc, fpS]] (slope sP^hN/hN + tot)]]];
