
(* ============================== S2  closed forms, census, and the choice (v2) ============================== *)
section["S2  closed forms, the census of the sixty critical points of C_30, and the choice of nine rays"];
(* v2: a CLEAN ray's row of B is its value times a vector fixed by its branch (master identity), so the sixteen clean rays span only two directions
   (branches 2, 2'); the nine rays are chosen greedily among all sixty rays, special ones detoured along |u| = 1/25 *)
cd0 = Get[pkgData <> "/curveE8-op.m"]; Pe = "Pe" /. cd0;
P0L = Expand[Sum[(-Lam)^(e - 1) Pe[[e]], {e, Length[Pe]}]];                        (* the notebook lambda = -Lambda *)
chk["at tau = 0 the curve contains the component C_30: P(mu, mu^30 + mu^-30) = 0", Expand[(P0L /. Lam -> mu^30 + mu^-30) mu^300] === 0];
cof30 = Together[P0L/(1 - Lam mu^30 + mu^60)];
chk["C_30 divides P at tau = 0 exactly (the cofactor is a polynomial)", PolynomialQ[cof30, {mu, Lam}]];
special = Table[Chop[N[cof30 /. {mu -> Exp[I Pi m/30], Lam -> (-1)^m 2}, 50], 10^-30] == 0, {m, 0, 59}];
Print["  special (collision) rays m = ", Flatten[Position[special, True]] - 1];
chk["the clean rays of lem:E8OP(a) are exactly the sixteen non-collision critical points of C_30", Sort[Flatten[Position[special, False]] - 1] === clean];
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0cf[m_, h_] := Exp[I Pi h m] Gf[-h, 0]/30;
dPi[m_, c_, h_] := h Exp[I Pi (h - 1) m] Sum[t[[2]] Exp[I Pi t[[1]] m/30] Gf[1 - h, t[[1]]/30], {t, iotaB[[c]]}]/30;
Brow[m_, h_, z_] := N[Join[{P0cf[m, h]/z}, Table[dPi[m, c, h], {c, 8}]], 40];
rowN = Association[Table[m -> N[Brow[m, hV, zV]], {m, 0, 59}]];
chk["the [4]-column vanishes exactly on every clean (odd) ray", Max[Abs[Table[rowN[m][[3]], {m, clean}]]] < 10^-12];
rkClean = MatrixRank[Table[rowN[m], {m, clean}], Tolerance -> 10^-10]; rkAll = MatrixRank[Values[rowN], Tolerance -> 10^-10];
Print["  rank of the sixteen clean rows ", rkClean, " (the branches 2, 2'); rank of all sixty rows ", rkAll];
chk["the clean rows span exactly the two branch directions, all sixty rays span the nine dimensions", rkClean == 2 && rkAll == 9];
normRow[v_] := v/Norm[v];
chosen = Module[{sel = {}, rest = Range[0, 59], best}, Do[best = First[MaximalBy[rest, Module[{sv = SingularValueList[normRow /@ Table[rowN[r], {r, Append[sel, #]}]]}, If[Length[sv] < Length[sel] + 1, 0, Min[sv]]] &]];
    AppendTo[sel, best]; rest = DeleteCases[rest, best], {9}]; Sort[sel]];
Bcl = Table[Brow[m, hV, zV], {m, chosen}];
Print["  chosen rays ", chosen, ";  special (detoured) ", Select[chosen, special[[# + 1]] &], ";  condition ", sf[Module[{sv = SingularValueList[normRow /@ N[Bcl]]}, Min[sv]/Max[sv]]], ";  |det B| = ", sf[Abs[Det[Bcl]]], tm[]];
chk["the chosen nine rays give an invertible B", MatrixRank[N[Bcl], Tolerance -> 10^-10] == 9 && Abs[Det[Bcl]] > 10^-40];

(* ============================== S3  numerics ============================== *)
section["S3  numerics with the third-order Taylor polynomial of the curve"];
prep = Get[pkgData <> "/e8-prep.m"]; {D1, H2, C3} = {"D1", "H2", "C3"} /. prep;
Ptaylor[du_] := Module[{dl = du[[3]], var = {1, 2, 4, 5, 6, 7, 8}, dv, poly},
   dv = Association[Table[i -> du[[i]], {i, var}]];
   poly = P0L + Sum[dv[t[[1]]] t[[2]], {t, D1}]
     + Sum[If[t[[1]] == t[[2]], 1/2, 1] dv[t[[1]]] dv[t[[2]]] t[[3]], {t, H2}]
     + Sum[Module[{mlt = Length[Permutations[t[[1 ;; 3]]]]}, mlt/6 dv[t[[1]]] dv[t[[2]]] dv[t[[3]]] t[[4]]], {t, C3}];
   Expand[poly /. Lam -> Lam - dl]];
chk["the Taylor data at du = 0 reproduce P at the orbifold point", Expand[Ptaylor[ConstantArray[0, 8]] - P0L] === 0];
hp = 60; wp = 30; Umax = 3; epsD = 10^-12; rDet = 1/25;
coefsOf[Pp_] := Table[CoefficientList[Coefficient[Pp, Lam, j], mu, 241], {j, 0, 9}];
horner[cl_, m_] := Fold[#1 m + #2 &, 0, Reverse[cl]];
rootNear[cf_, m_, L0_] := Module[{a = Table[horner[cf[[j + 1]], m], {j, 0, 9}], L = L0, dL, it = 0, f, fp},
   While[it < 40, f = Sum[a[[j + 1]] L^j, {j, 0, 9}]; fp = Sum[j a[[j + 1]] L^(j - 1), {j, 1, 9}]; dL = f/fp; L = L - dL; it++; If[Abs[dL] < 10^-(hp - 8) Abs[L], Break[]]]; L];
lgB[u_] := If[Re[u] <= 0, -30 u + Log[1 + Exp[60 u]], 30 u + Log[1 + Exp[-60 u]]];
integrand[m_, cf_, h_][uu_?NumericQ] := Module[{u1 = SetPrecision[uu, hp], mm, L},
   mm = Exp[I Pi m/30] Exp[u1]; L = rootNear[cf, mm, mm^30 + mm^-30];
   N[Exp[I Pi h m] Exp[h (lgB[u1] + Log[(-1)^m L/(2 Cosh[30 u1])])], wp + 10]];
opts = {WorkingPrecision -> wp, PrecisionGoal -> 24, AccuracyGoal -> 40, MaxRecursion -> 30};
PiRay[m_, cf_, h_, side_: 1] := Module[{f = integrand[m, cf, h]}, If[! special[[m + 1]],
    NIntegrate[f[x], {x, -Umax, 0, Umax}, Evaluate[Sequence @@ opts]],
    NIntegrate[f[x], {x, -Umax, -rDet}, Evaluate[Sequence @@ opts]] + NIntegrate[f[x], {x, rDet, Umax}, Evaluate[Sequence @@ opts]]
     + NIntegrate[f[rDet Exp[I side ph]] I side rDet Exp[I side ph], {ph, Pi, 0}, Evaluate[Sequence @@ opts]]]];
cf0 = coefsOf[Ptaylor[ConstantArray[0, 8]]];
testRays = Union[chosen, clean[[{1, 9}]]];
vals0 = Table[PiRay[m, cf0, hV], {m, testRays}];
errs0 = Table[Abs[vals0[[i]]/P0cf[testRays[[i]], hV] - 1], {i, Length[testRays]}];
Print["  |Pi_m(0)/closed form - 1| on the rays ", testRays, ": ", sf /@ errs0, tm[]];
chk["Pi_m(0) = e^{i pi h m} G(-h, 0)/30 on the nine chosen rays (detoured ones included) and two clean ones to 1e-20", Max[errs0] < 10^-20];
ctrl["with the phase e^{-i pi h m} the value does not match at the first tested ray", Abs[vals0[[1]]/(Exp[-I Pi hV testRays[[1]]] Gf[-hV, 0]/30) - 1] > 10^-3];
cfPM = Table[{coefsOf[Ptaylor[epsD LW[[All, c]]]], coefsOf[Ptaylor[-epsD LW[[All, c]]]]}, {c, 8}];
Print["  curve coefficients at the sixteen perturbed points built", tm[]];
derivRows = Table[Module[{rows},
    rows = Table[Module[{pp = PiRay[m, cfPM[[c, 1]], hV], pm = PiRay[m, cfPM[[c, 2]], hV], cd}, cd = (pp - pm)/(2 epsD);
       {cd, dPi[m, c, hV], Abs[cd - dPi[m, c, hV]]/Abs[hV P0cf[m, hV]]}], {c, 8}];
    Print["  ray m = ", m, If[special[[m + 1]], " (detoured)", ""], ": |central difference - closed form|/|h Pi_m(0)| per sector ", sf /@ rows[[All, 3]], tm[]];
    {m, rows}], {m, chosen}];
chk["on the nine chosen rays the central differences equal the closed-form derivatives to 1e-10 of |h Pi_m(0)| in all eight sectors", And @@ Flatten[Table[r[[3]] < 10^-10, {dr, derivRows}, {r, dr[[2]]}]]];
chk["non-vacuity: every sector has a derivative of order |h Pi(0)| on at least one chosen ray", And @@ Table[Max[Table[Abs[dr[[2, c, 2]]]/Abs[hV P0cf[dr[[1]], hV]], {dr, derivRows}]] > 10^-3, {c, 8}]];
specCh = Select[chosen, special[[# + 1]] &];
If[specCh =!= {}, Module[{m = First[specCh], devs}, devs = Table[Module[{pp = PiRay[m, cfPM[[c, 1]], hV, -1], pm = PiRay[m, cfPM[[c, 2]], hV, -1]},
      Abs[(pp - pm)/(2 epsD) - dPi[m, c, hV]]/Abs[hV P0cf[m, hV]]], {c, 8}];
   Print["  ray m = ", m, " detoured BELOW: deviations ", sf /@ devs, tm[]];
   chk["the detour side is invisible at first order (ray " <> ToString[m] <> " detoured below: the same derivatives to 1e-10)", Max[devs] < 10^-10]]];
ctrl["the insertion of [3] replaced by that of [6]: the [3]-derivative of the first chosen ray no longer matches", Module[{dr = derivRows[[1]], alt},
   alt = hV Exp[I Pi (hV - 1) dr[[1]]] Sum[t[[2]] Exp[I Pi t[[1]] dr[[1]]/30] Gf[1 - hV, t[[1]]/30], {t, iotaB[[4]]}]/30; Abs[dr[[2, 3, 1]] - alt]/Abs[hV P0cf[dr[[1]], hV]] > 10^-3]];
MN = N[toC[M], 40];
BclX = Table[Join[{Bcl[[i, 1]]}, Bcl[[i, 2 ;; 9]] . MN], {i, Length[chosen]}];
Put[{"nu" -> nuV, "z" -> zV, "h" -> hV, "chosen" -> chosen, "clean" -> clean, "special" -> special, "iotaB" -> iotaB, "Bclosed" -> Bcl, "BclosedX" -> BclX, "derivRows" -> derivRows, "vals0" -> vals0,
   "recipe" -> "row m: {e^{i pi h m} G(-h,0)/(30 z), h e^{i pi (h-1) m} sum_n a_{c,n} e^{i pi n m/30} G(1-h, n/30)/30 for the 8 twisted sectors} in TAU-columns; BclosedX = x-columns (tau = M x); iota on C_30 from lem:E8ins",
   "note" -> "Part B for E8 (v2): rays on C_30: Lambda = mu^30 + mu^-30, branch e^{i pi h m} ((-1)^m Lambda)^h; special rays detoured along the semicircle of radius 1/25 above u = 0"},
  dataDir <> "/e8lg-rays.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
