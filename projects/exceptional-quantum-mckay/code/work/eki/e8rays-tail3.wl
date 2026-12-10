
(* ============================== S3  numerics (v3: one ray per kernel) ============================== *)
(* 3rd argument = mode: "closed" (no quadrature; the Taylor-array checks; writes data/e8lg-rays.m for Part K), an index i in 1..9 (the numerics of the
   i-th chosen ray; writes data/e8lg-rays-num<i>.m), or "all".  Changes from v2 (log e8lg-rays-v2.log): (1) the v2 integrand was Indeterminate on
   every ray with m != 0: the degree-240 coefficients lose ~30 of 60 digits by cancellation there, the Newton test |dL| < 1e-52 |L| could never be met,
   and significance arithmetic drove the iterate to zero precision; now hp = 100, the iterate is kept at fixed precision; the first-order forward error of
   the root (from the accuracies of the coefficients) is propagated to the integrand and its maximum along the contours is printed and checked; (2) the perturbed curves are assembled from the coefficient ARRAYS
   of the Taylor data (checked EXACTLY against the symbolic Taylor polynomial at a test point) instead of symbolic expansion (31 min in v2);
   (3) eps = 1e-8, 40-digit quadrature with PrecisionGoal 28; (4) the phase control at a ray with m != 0 (v2 used m = 0, where both phases are 1);
   (5) the detour-side check on every detoured ray; (6) a per-ray insertion-swap control. *)
mode = If[Length[args] >= 3, StringTrim[args[[3]]], "all"];
raysNum = Which[mode === "closed", {}, mode === "all", Range[Length[chosen]], True, {ToExpression[mode]}];
section["S3  numerics with the third-order Taylor polynomial of the curve (mode " <> mode <> ": rays " <> ToString[chosen[[raysNum]]] <> ")"];
chk["non-vacuity of the closed forms: every sector has a derivative of order |h Pi(0)| on at least one chosen ray",
  And @@ Table[Max[Table[Abs[dPi[m, c, hV]]/Abs[hV P0cf[m, hV]], {m, chosen}]] > 10^-3, {c, 8}]];
prep = Get[pkgData <> "/e8-prep.m"]; {D1, H2, C3} = {"D1", "H2", "C3"} /. prep;
Ptaylor[du_] := Module[{dl = du[[3]], var = {1, 2, 4, 5, 6, 7, 8}, dv, poly},
   dv = Association[Table[i -> du[[i]], {i, var}]];
   poly = P0L + Sum[dv[t[[1]]] t[[2]], {t, D1}]
     + Sum[If[t[[1]] == t[[2]], 1/2, 1] dv[t[[1]]] dv[t[[2]]] t[[3]], {t, H2}]
     + Sum[Module[{mlt = Length[Permutations[t[[1 ;; 3]]]]}, mlt/6 dv[t[[1]]] dv[t[[2]]] dv[t[[3]]] t[[4]]], {t, C3}];
   Expand[poly /. Lam -> Lam - dl]];
coefsOf[Pp_] := Table[CoefficientList[Coefficient[Pp, Lam, j], mu, 241], {j, 0, 9}];
arrOf[poly_] := Table[PadRight[CoefficientList[Coefficient[poly, Lam, j], mu], 241], {j, 0, 9}];
A0 = arrOf[P0L]; AD = Table[{t[[1]], arrOf[t[[2]]]}, {t, D1}]; AH = Table[{t[[1]], t[[2]], arrOf[t[[3]]]}, {t, H2}]; AC = Table[{t[[1]], t[[2]], t[[3]], arrOf[t[[4]]]}, {t, C3}];
Print["  coefficient arrays of the Taylor data: ", Length[AD], " + ", Length[AH], " + ", Length[AC], tm[]];
cfFromDu[du_, sgn_: 1] := Module[{dl = du[[3]], dv = Association[Table[i -> du[[i]], {i, {1, 2, 4, 5, 6, 7, 8}}]], A},
   A = A0 + Sum[dv[t[[1]]] t[[2]], {t, AD}] + Sum[If[t[[1]] == t[[2]], 1/2, 1] dv[t[[1]]] dv[t[[2]]] t[[3]], {t, AH}]
     + Sum[Length[Permutations[t[[1 ;; 3]]]]/6 dv[t[[1]]] dv[t[[2]]] dv[t[[3]]] t[[4]], {t, AC}];
   Table[A[[j + 1]] + Sum[Binomial[i, j] (-sgn dl)^(i - j) A[[i + 1]], {i, j + 1, 9}], {j, 0, 9}]];     (* i = j separately: 0^0 is Indeterminate *)
duT = {1, -2, 3, 1, -1, 2, 1, -1}/1000;
cfT = coefsOf[Ptaylor[duT]];
chk["the array assembly equals the curve EXACTLY at du = 0", cfFromDu[ConstantArray[0, 8]] === coefsOf[P0L]];
chk["the array assembly equals the symbolic Taylor polynomial EXACTLY at a test point with all eight components nonzero", cfFromDu[duT] === cfT];
ctrl["with the sign of the Lambda-shift reversed the array assembly differs from the symbolic Taylor polynomial", cfFromDu[duT, -1] =!= cfT];
Print["  array assembly checked", tm[]];
chk["the Taylor data at du = 0 reproduce P at the orbifold point", Expand[Ptaylor[ConstantArray[0, 8]] - P0L] === 0];
hp = 100; wp = 40; Umax = 3; epsD = 10^-8; rDet = 1/25; maxErr = 0;
horner[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
rootNear[cf_, m_, L0_] := Module[{a0 = Table[horner[cf[[j + 1]], m], {j, 0, 9}], a, L, dL, it = 0, f, fp},
   a = SetPrecision[a0, hp]; L = SetPrecision[L0, hp];
   While[it < 40, f = Sum[a[[j + 1]] L^j, {j, 0, 9}]; fp = Sum[j a[[j + 1]] L^(j - 1), {j, 1, 9}]; dL = f/fp; L = SetPrecision[L - dL, hp]; it++;
     If[Abs[dL] < 10^-(hp - 10) Abs[L], Break[]]];
   lastRel = Sum[10^-Accuracy[a0[[j + 1]]] Abs[L]^j, {j, 0, 9}]/(Abs[Sum[j a[[j + 1]] L^(j - 1), {j, 1, 9}]] Abs[L]);   (* first-order forward error of the root from the accuracies of the coefficients *)
   L];
lgB[u_] := If[Re[u] <= 0, -30 u + Log[1 + Exp[60 u]], 30 u + Log[1 + Exp[-60 u]]];
integrand[m_, cf_, h_][uu_?NumericQ] := Module[{u1 = SetPrecision[uu, hp], mm, L},
   mm = SetPrecision[Exp[I Pi m/30], hp] Exp[u1]; L = rootNear[cf, mm, mm^30 + mm^-30];
   Module[{val = N[Exp[I Pi h m] Exp[h (lgB[u1] + Log[(-1)^m L/(2 Cosh[30 u1])])], wp + 10]}, maxErr = Max[maxErr, Abs[val] (Abs[h] lastRel + 10^-(wp + 10))]; val]];
opts = {WorkingPrecision -> wp, PrecisionGoal -> 28, AccuracyGoal -> 50, MaxRecursion -> 30};
PiRay[m_, cf_, h_, side_: 1] := Module[{f = integrand[m, cf, h]}, If[! special[[m + 1]],
    NIntegrate[f[x], {x, -Umax, 0, Umax}, Evaluate[Sequence @@ opts]],
    NIntegrate[f[x], {x, -Umax, -rDet}, Evaluate[Sequence @@ opts]] + NIntegrate[f[x], {x, rDet, Umax}, Evaluate[Sequence @@ opts]]
     + NIntegrate[f[rDet Exp[I side ph]] I side rDet Exp[I side ph], {ph, Pi, 0}, Evaluate[Sequence @@ opts]]]];
secs[t0_] := "  [" <> ToString[Round[AbsoluteTime[] - t0, 0.1]] <> " s]";
If[raysNum =!= {},
  cf0 = cfFromDu[ConstantArray[0, 8]];
  cfPM = Table[{cfFromDu[epsD LW[[All, c]]], cfFromDu[-epsD LW[[All, c]]]}, {c, 8}];
  Print["  curve coefficients at the sixteen perturbed points built", tm[]];
  If[MemberQ[raysNum, 1], Do[Module[{v, t0 = AbsoluteTime[]}, maxErr = 0; v = PiRay[m, cf0, hV];
      Print["  clean ray m = ", m, ": |Pi(0)/closed form - 1| = ", sf[Abs[v/P0cf[m, hV] - 1]], ", max absolute error of the integrand values ", sf[maxErr], secs[t0]];
      chk["the clean ray m = " <> ToString[m] <> ": Pi(0) = e^{i pi h m} G(-h, 0)/30 to 1e-24", Abs[v/P0cf[m, hV] - 1] < 10^-24];
      If[m == clean[[1]], ctrl["with the phase e^{-i pi h m} the value of the clean ray m = " <> ToString[m] <> " does not match", Abs[v/(Exp[-I Pi hV m] Gf[-hV, 0]/30) - 1] > 10^-3]]],
     {m, clean[[{1, 9}]]}]];
  numRes = Table[Module[{m = chosen[[i]], spc, v0, e0, rows, devs = {}, t0 = AbsoluteTime[], hP0, lab},
     spc = special[[m + 1]]; maxErr = 0; lab = "ray m = " <> ToString[m] <> ": ";
     v0 = PiRay[m, cf0, hV]; e0 = Abs[v0/P0cf[m, hV] - 1]; hP0 = Abs[hV P0cf[m, hV]];
     Print["  ray m = ", m, If[spc, " (detoured above)", " (clean)"], ": |Pi(0)/closed form - 1| = ", sf[e0], ";  integrand error bound so far ", sf[maxErr/hP0], " |h Pi(0)|", secs[t0]];
     chk[lab <> "Pi(0) = e^{i pi h m} G(-h, 0)/30 to 1e-24", e0 < 10^-24];
     rows = Table[Module[{pp = PiRay[m, cfPM[[c, 1]], hV], pm = PiRay[m, cfPM[[c, 2]], hV], cd, cf = dPi[m, c, hV]}, cd = (pp - pm)/(2 epsD); {cd, cf, Abs[cd - cf]/hP0}], {c, 8}];
     Print["  ray m = ", m, ": |central difference - closed form|/|h Pi(0)| per sector ", sf /@ rows[[All, 3]], ";  |closed form|/|h Pi(0)| ", sf /@ (Abs[rows[[All, 2]]]/hP0), secs[t0]];
     chk[lab <> "the central differences equal the closed-form derivatives in all eight sectors to 1e-10 of |h Pi(0)|", Max[rows[[All, 3]]] < 10^-10];
     Module[{c1 = First[Ordering[-Abs[rows[[All, 2]]], 1]], c2},
       c2 = SelectFirst[Range[8], Abs[rows[[#, 2]] - rows[[c1, 2]]] > 10^-3 hP0 &];
       ctrl[lab <> "the closed form of the largest sector replaced by that of another sector does not match the central difference",
         ! MissingQ[c2] && Abs[rows[[c1, 1]] - rows[[c2, 2]]] > 10^-3 hP0]];
     If[spc,
       devs = Table[Module[{pp = PiRay[m, cfPM[[c, 1]], hV, -1], pm = PiRay[m, cfPM[[c, 2]], hV, -1]}, Abs[(pp - pm)/(2 epsD) - rows[[c, 2]]]/hP0], {c, 8}];
       Print["  ray m = ", m, " detoured BELOW: deviations ", sf /@ devs, secs[t0]];
       chk[lab <> "detoured below, the same derivatives to 1e-10 (the detour side is invisible at first order)", Max[devs] < 10^-10]];
     Print["  ray m = ", m, ": max absolute error of the integrand values along all contours ", sf[maxErr], " = ", sf[maxErr/hP0], " |h Pi(0)|"];
     chk[lab <> "the integrand values (significance arithmetic) carry absolute errors below 1e-32 |h Pi(0)| along every contour", maxErr < 10^-32 hP0];
     {m, v0, rows, devs}], {i, raysNum}];
  If[mode =!= "all", Put[{"mode" -> mode, "numRes" -> numRes, "h" -> hV, "epsD" -> epsD}, dataDir <> "/e8lg-rays-num" <> mode <> ".m"]]];
MN = N[toC[M], 40];
BclX = Table[Join[{Bcl[[i, 1]]}, Bcl[[i, 2 ;; 9]] . MN], {i, Length[chosen]}];
If[mode === "closed" || mode === "all",
  Put[{"nu" -> nuV, "z" -> zV, "h" -> hV, "chosen" -> chosen, "clean" -> clean, "special" -> special, "iotaB" -> iotaB, "Bclosed" -> Bcl, "BclosedX" -> BclX,
     "recipe" -> "row m: {e^{i pi h m} G(-h,0)/(30 z), h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/30} G(1-h, n/30)/30 for the 8 twisted sectors} in TAU-columns; BclosedX = x-columns (tau = M x); iota on C_30 from lem:E8ins",
     "note" -> "Part B for E8 (v3): rays on C_30: Lambda = mu^30 + mu^-30, branch e^{i pi h m} ((-1)^m Lambda)^h; special rays detoured along the semicircle of radius 1/25 above u = 0; numerics per ray in e8lg-rays-num<i>.m"},
    dataDir <> "/e8lg-rays.m"]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
