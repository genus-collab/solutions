
(* ============================== S3  numerics (v3: one ray per kernel) ============================== *)
(* 3rd argument = mode: "closed" (no numerics; writes data/e7lg-rays.m for Part K), an index i in 1..8 (the numerics of the i-th chosen ray; writes
   data/e7lg-rays-num<i>.m), or "all" (every chosen ray in sequence, then the data file).  Changes from v2 (log e7lg-rays-v2-partial.log): central
   differences with eps = 1e-8 (truncation ~ eps^2), 40-digit quadrature with PrecisionGoal 28, a precision-safe Newton step (the coefficients of the
   curve lose digits by cancellation at |mu| far from 1; the iterate is kept at fixed precision; the first-order forward error of the root
   (from the accuracies of the coefficients) is propagated to the integrand and its maximum along the contours is printed and checked), the detour-side check on EVERY detoured ray, and a per-ray insertion-swap control (the
   v2 control used the [3]- and [6]-insertions of the first ray, both zero on C_4: vacuous). *)
mode = If[Length[args] >= 3, StringTrim[args[[3]]], "all"];
raysNum = Which[mode === "closed", {}, mode === "all", Range[Length[chosen]], True, {ToExpression[mode]}];
section["S3  numerics (mode " <> mode <> ": rays " <> ToString[chosen[[raysNum]]] <> ")"];
chk["non-vacuity of the closed forms: every sector has a derivative of order |h Pi(0)| on at least one chosen ray",
  And @@ Table[Max[Table[Abs[dPi[r[[1]], r[[2]], c, hV]]/Abs[hV P0cf[r[[1]], r[[2]], hV]], {r, chosen}]] > 10^-3, {c, 7}]];
hp = 90; wp = 40; epsD = 10^-8; maxErr = 0;
coefsAt[uv_] := Module[{Pu = Expand[PL /. Thread[uS -> uv]]}, Table[CoefficientList[Coefficient[Pu, Lam, j], mu, 57], {j, 0, 3}]];
horner[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
rootNear[cf_, m_, L0_] := Module[{a0 = Table[horner[cf[[j + 1]], m], {j, 0, 3}], a, L, dL, it = 0},
   a = SetPrecision[a0, hp]; L = SetPrecision[L0, hp];
   While[it < 40, dL = (a[[1]] + a[[2]] L + a[[3]] L^2 + a[[4]] L^3)/(a[[2]] + 2 a[[3]] L + 3 a[[4]] L^2); L = SetPrecision[L - dL, hp]; it++;
     If[Abs[dL] < 10^-(hp - 10) Abs[L], Break[]]];
   lastRel = Sum[10^-Accuracy[a0[[j + 1]]] Abs[L]^j, {j, 0, 3}]/(Abs[a[[2]] + 2 a[[3]] L + 3 a[[4]] L^2] Abs[L]);   (* first-order forward error of the root from the accuracies of the coefficients *)
   L];
lgk[k_, u_] := If[Re[u] <= 0, -k u + Log[1 + Exp[2 k u]], k u + Log[1 + Exp[-2 k u]]];
integrand[k_, m_, cf_, h_][uu_?NumericQ] := Module[{u1 = SetPrecision[uu, hp], mm, L},
   mm = SetPrecision[Exp[I Pi m/k], hp] Exp[u1]; L = rootNear[cf, mm, mm^k + mm^-k];
   Module[{val = N[Exp[I Pi h m] Exp[h (lgk[k, u1] + Log[(-1)^m L/(2 Cosh[k u1])])], wp + 10]}, maxErr = Max[maxErr, Abs[val] (Abs[h] lastRel + 10^-(wp + 10))]; val]];
opts = {WorkingPrecision -> wp, PrecisionGoal -> 28, AccuracyGoal -> 50, MaxRecursion -> 30};
PiRay[{k_, m_}, cf_, h_, side_: 1] := Module[{f = integrand[k, m, cf, h], U = Ceiling[100/(13/10 k)], r = 6/(5 k)},
   If[! census[k][[m + 1, 2]], NIntegrate[f[x], {x, -U, 0, U}, Evaluate[Sequence @@ opts]],
    NIntegrate[f[x], {x, -U, -r}, Evaluate[Sequence @@ opts]] + NIntegrate[f[x], {x, r, U}, Evaluate[Sequence @@ opts]]
     + NIntegrate[f[r Exp[I side ph]] I side r Exp[I side ph], {ph, Pi, 0}, Evaluate[Sequence @@ opts]]]];
secs[t0_] := "  [" <> ToString[Round[AbsoluteTime[] - t0, 0.1]] <> " s]";
If[raysNum =!= {},
  cf0 = coefsAt[Wxi];
  cfPM = Table[{coefsAt[Wxi + epsD LW[[All, c]]], coefsAt[Wxi - epsD LW[[All, c]]]}, {c, 7}];
  Print["  curve coefficients at the fourteen perturbed points built", tm[]];
  If[MemberQ[raysNum, 1], Module[{cl = First[Select[census[12], ! #[[2]] &]], r, v, t0 = AbsoluteTime[]},
     r = {12, cl[[1]]}; maxErr = 0; v = PiRay[r, cf0, hV];
     Print["  clean ray ", r, ": |Pi(0)/closed form - 1| = ", sf[Abs[v/P0cf[12, r[[2]], hV] - 1]], ", max absolute error of the integrand values ", sf[maxErr], secs[t0]];
     chk["the clean ray " <> ToString[r] <> ": Pi(0) = e^{i pi h m} G(-h, 0)/k to 1e-24", Abs[v/P0cf[12, r[[2]], hV] - 1] < 10^-24];
     ctrl["with the phase e^{-i pi h m} the value of the clean ray " <> ToString[r] <> " does not match", Abs[v/(Exp[-I Pi hV r[[2]]] Gf[-hV, 0]/12) - 1] > 10^-3]]];
  numRes = Table[Module[{r = chosen[[i]], k, m, spc, v0, e0, rows, devs = {}, t0 = AbsoluteTime[], hP0, lab},
     {k, m} = r; spc = isSpecial[r]; maxErr = 0; lab = "ray " <> ToString[r] <> ": ";
     v0 = PiRay[r, cf0, hV]; e0 = Abs[v0/P0cf[k, m, hV] - 1]; hP0 = Abs[hV P0cf[k, m, hV]];
     Print["  ray ", r, If[spc, " (detoured above)", " (clean)"], ": |Pi(0)/closed form - 1| = ", sf[e0], secs[t0]];
     chk[lab <> "Pi(0) = e^{i pi h m} G(-h, 0)/k to 1e-24", e0 < 10^-24];
     rows = Table[Module[{pp = PiRay[r, cfPM[[c, 1]], hV], pm = PiRay[r, cfPM[[c, 2]], hV], cd, cf = dPi[k, m, c, hV]}, cd = (pp - pm)/(2 epsD); {cd, cf, Abs[cd - cf]/hP0}], {c, 7}];
     Print["  ray ", r, ": |central difference - closed form|/|h Pi(0)| per sector ", sf /@ rows[[All, 3]], ";  |closed form|/|h Pi(0)| ", sf /@ (Abs[rows[[All, 2]]]/hP0), secs[t0]];
     chk[lab <> "the central differences equal the closed-form derivatives in all seven sectors to 1e-10 of |h Pi(0)|", Max[rows[[All, 3]]] < 10^-10];
     Module[{c1 = First[Ordering[-Abs[rows[[All, 2]]], 1]], c2},
       c2 = SelectFirst[Range[7], Abs[rows[[#, 2]] - rows[[c1, 2]]] > 10^-3 hP0 &];
       ctrl[lab <> "the closed form of the largest sector replaced by that of another sector does not match the central difference",
         ! MissingQ[c2] && Abs[rows[[c1, 1]] - rows[[c2, 2]]] > 10^-3 hP0]];
     If[spc,
       devs = Table[Module[{pp = PiRay[r, cfPM[[c, 1]], hV, -1], pm = PiRay[r, cfPM[[c, 2]], hV, -1]}, Abs[(pp - pm)/(2 epsD) - rows[[c, 2]]]/hP0], {c, 7}];
       Print["  ray ", r, " detoured BELOW: deviations ", sf /@ devs, secs[t0]];
       chk[lab <> "detoured below, the same derivatives to 1e-10 (the detour side is invisible at first order)", Max[devs] < 10^-10]];
     Print["  ray ", r, ": max absolute error of the integrand values along all contours ", sf[maxErr], " = ", sf[maxErr/hP0], " |h Pi(0)|"];
     chk[lab <> "the integrand values (significance arithmetic) carry absolute errors below 1e-32 |h Pi(0)| along every contour", maxErr < 10^-32 hP0];
     {r, v0, rows, devs}], {i, raysNum}];
  If[mode =!= "all", Put[{"mode" -> mode, "numRes" -> numRes, "h" -> hV, "epsD" -> epsD}, dataDir <> "/e7lg-rays-num" <> mode <> ".m"]]];
MN = N[toC[M], 40];
BclX = Table[Join[{Bcl[[i, 1]]}, Bcl[[i, 2 ;; 8]] . MN], {i, 8}];
If[mode === "closed" || mode === "all",
  Put[{"nu" -> nuV, "z" -> zV, "h" -> hV, "chosen" -> chosen, "census" -> Normal[census], "iotaB" -> Normal[iotaB], "Bclosed" -> Bcl, "BclosedX" -> BclX,
     "recipe" -> "row {k, m}: {e^{i pi h m} G(-h,0)/(k z), h e^{i pi (h-1) m} sum_n a^(k)_{c,n} e^{i pi n m/k} G(1-h, n/k)/k for the 7 twisted sectors} in TAU-columns; BclosedX = x-columns (tau = M x); iotaB[k][[c]] = {{n, a}}",
     "note" -> "Part B for E7 (v3): rays R_{k,m} = {e^{i pi m/k} e^u} on C_k (k = 4, 6, 12), branch e^{i pi h m} ((-1)^m Lambda)^h, special rays detoured above along |u| = 6/(5k); numerics per ray in e7lg-rays-num<i>.m"},
    dataDir <> "/e7lg-rays.m"]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
