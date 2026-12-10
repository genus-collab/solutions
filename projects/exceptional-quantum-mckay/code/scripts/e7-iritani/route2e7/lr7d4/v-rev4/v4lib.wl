(* v4lib.wl -- reviewer v-rev4 (E7 large radius, stage D part 1, workflow 4: adversarial rigour review), 7 Oct 2026.
   NUMERICAL STRESS TEST of the pointwise local bounds (NOT part of any proof; a sanity test of the certified statements).

   For given t and lambda_C the upper-sheet fibre point is found as follows.
     (1) Initial guess only: the base data and the node root by iterating the Levi base system and node equation (LR7/a1/data/e7-levi.m),
         the arm roots by NSolve of the three arm polynomials.  The w-vector is formed from the roots:
         w = (e1, e1 e2/Q1, w3, f1 f2 f3/(Q6^2 Q5), f1 f2/Q6, f1, g1), e1 >= e2 >= e3 etc. by modulus.
     (2) Newton polish on the RAW orbit sums (17642 terms; independent of the Levi form):
         S_i(Q, w) = sigma_i (i != 3), S_3(Q, w) = sigma_3 - lambda_C, S_i(Q, w) = sum_{mu in W omega_i} Q^(omega_i - mu) w^(Cart.mu),
         in the unknowns x = log w.
     (3) The upper-sheet properties are checked ON THE FINAL POINT: base data (symmetric functions of the arm roots, normalised as LR7/a1)
         within 1/100 of 1 and |w3 + lambda_C| <= 1001/1000.
   The exact parameter of every corner is computed from the ROOTS only (no chart formula):
     E2&E1  -e2 e3/(e2 + e3)^2 for the two smallest cubic roots;  p7  -g1 g2/(g1 + g2)^2;  E4&E5  -f3 f4/(f3 + f4)^2 for the two smallest
     quartic roots;  p1 and E5&E6: the A2 parameter of the triple (all cubic roots; the three smallest quartic roots): y_i = r_i/sum r,
     al = e2(y), be = e3(y), s = principal sqrt(1 - 3 al), c = (1 - s)/3, lamEx = (c^2 (1 - 2c) - be)/s^3 (= -prod (y_i - c)/s);
     p6  -(27/64) I^3/J^2 of the quartic prod (v - f_i) (I = 12ae - 3bd + c^2, J = 72ace + 9bcd - 27ad^2 - 27eb^2 - 2c^3).
   theta_p = Log(lamEx_p/lambda_p), lambda_p = M_p lambda_C, M_p = 1/kappaOverKappaC (corner table).  Phi terms from the roots:
     p1: phi_i = Log(y_i/(y_i - c)) (= Log(1 + c/(s v_i))), bound max_i |phi_i| <= PhiBar/2 (PhiBar = 2 Ups(xPhi));
     E5&E6: L_i = Log(y_i/(y_i - c')) (= Log(1 + c'/(s' u_i))), bound max_i |L_i| <= PhiBar. *)
$HistoryLength = 0;
projDir = Global`pkgVProj;
lr7Dir = projDir <> "/work/route2e7/lr7";
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
cpDir = projDir <> "/work/route2e7/lr7d4/";   (* [pkg] pair v4lib-cpdir: v-rev4/copies/ (byte copies of the lr7d4 agents' files) is not packaged; the same files are read from the lr7d4 folders *)

nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
nf[x_, k_: 6] := If[x === Indeterminate || x === $Failed || x === Missing[], ToString[x], ToString[NumberForm[N[x], k]]];
sf[x_] := If[NumericQ[x], ToString[ScientificForm[N[x], 5, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]], ToString[x]];

(* ---------------- group data, orbits, Levi form, corners ---------------- *)
gdE7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
Cart = "Cart" /. gdE7; marks = "marks" /. gdE7; fw = Inverse[Cart];
dd = {1, 1, 1, 2, 3, 4, 5}; QQ = Array[Qv, 7];
orbs = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
levE = Global`pkgGet[lr7Dir <> "/a1/data/e7-levi.m"];
RR = Expand[levE["R"] /. gradeTag -> 1];
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};
eqIdx = {1, 2, 4, 5, 6, 7};
RW = Expand[RR /. W3 -> 1/Ww];
sigE = Table[Expand[Total[(Times @@ (QQ^(fw[[i]] - #))) & /@ orbs[[i]]]], {i, 7}];
corners = Global`pkgGet[lr7Dir <> "/a1/e7-corners.m"]["corners"];
(* raw orbit-sum exponents: Q-exponents (root coordinates) and w-exponents (fundamental coordinates) *)
orbM = Table[(fw[[i]] - #) & /@ orbs[[i]], {i, 7}];
orbC = Table[(Cart . #) & /@ orbs[[i]], {i, 7}];
If[! AllTrue[Flatten[orbM], IntegerQ[#] && # >= 0 &] || ! AllTrue[Flatten[orbC], IntegerQ], Print["orbit exponent data not integral"]; Abort[]];
nTermsRaw = Total[Length /@ orbs];

(* ---------------- numerical environment at t ---------------- *)
xbV = {xb1, xb2, xb3, xb4, xb5, xb6};
setT[t_, p_] := Module[{},
   tt = t; prec = p;
   logQn = N[2 Pi I marks/48 - dd t, prec + 60];
   Qn = Exp[logQn];
   sigN = sigE /. Qv[k_] :> Qn[[k]];
   RtF = Function @@ {Join[xbV, {xU}], Expand[RW /. Qv[k_] :> Qn[[k]]] /. Join[Thread[baseSyms -> xbV], {Ww -> xU}]};
   MpN = Association[(# -> N[(1/corners[#]["kappaOverKappaC"]) /. Qv[k_] :> Qn[[k]], prec + 40]) & /@
       {"E2&E1", "p1", "p7", "E4&E5", "E5&E6", "p6"}];
   logQM = Table[orbM[[i]] . logQn, {i, 7}];];

(* (1) initial guess: Levi iteration (base data, node root) *)
(* fixed-precision arithmetic (significance tracking off) for the iterations: their accuracy is judged by the raw orbit-sum defect *)
fixedP[expr_] := Block[{$MinPrecision = prec + 20, $MaxPrecision = prec + 20}, expr];
SetAttributes[fixedP, HoldAll];
fibreLevi[lC0_] := fixedP[Module[{lC = SetPrecision[lC0, prec + 20], u = ConstantArray[SetPrecision[1, prec + 20], 6], w3, un, w3n, rr, it = 0, err = 1},
   w3 = -lC + 1;
   While[err > 10^-(prec + 10) && it < 600,
    rr = RtF @@ Join[u, {1/w3}];
    un = sigN[[eqIdx]] - rr[[eqIdx]];
    w3n = sigN[[3]] - lC - (RtF @@ Join[un, {1/w3}])[[3]];
    err = Max[Abs[un - u], Abs[w3n - w3]/Max[1, Abs[w3]]]; u = un; w3 = w3n; it++];
   <|"u" -> u, "w3" -> w3, "it" -> it, "err" -> err|>]];
rootsOf[cf_List] := Module[{xx}, xx /. Quiet[NSolve[Sum[SetPrecision[cf[[k]], prec + 20] xx^(Length[cf] - k), {k, Length[cf]}] == 0, xx, WorkingPrecision -> prec], NSolve::precw]];
(* the six raw equations i != 3 with w3 held fixed: Newton in (log w_j, j != 3), fixed precision *)
newtonRaw6[w0_, maxit_: 12] := Block[{$MinPrecision = prec + 20, $MaxPrecision = prec + 20},
   Module[{x = SetPrecision[Log[w0], prec + 20], r, F, dx, it = 0, idx = {1, 2, 4, 5, 6, 7}, def, tg = SetPrecision[sigN, prec + 20]},
    r = rawEval[x]; F = ((r["S"] - tg)/r["A"])[[idx]]; def = Max[Abs[F]];
    While[it < maxit && def > 10^-(prec - 10),
     dx = Quiet[LinearSolve[(r["J"]/r["A"])[[idx, idx]], -F]];
     If[! VectorQ[dx, NumericQ], Print["   newtonRaw6: LinearSolve failed"]; Break[]];
     x[[idx]] = x[[idx]] + dx; it++;
     r = rawEval[x]; F = ((r["S"] - tg)/r["A"])[[idx]]; def = Max[Abs[F]]];
    <|"w" -> Exp[x], "it" -> it, "defect" -> def, "S3" -> r["S"][[3]]|>]];
armRootsLevi[fb_] := Module[{a1, a2, b3, b2, b1, g, w3 = fb["w3"]},
   {a1, a2, b3, b2, b1, g} = fb["u"];
   <|"e" -> SortBy[rootsOf[{1, -a1, Qn[[1]] a2, -Qn[[1]]^2 Qn[[2]] w3}], -Abs[#] &],
     "f" -> SortBy[rootsOf[{1, -b1, Qn[[6]] b2, -Qn[[6]]^2 Qn[[5]] b3, Qn[[6]]^3 Qn[[5]]^2 Qn[[4]] w3}], -Abs[#] &],
     "g" -> SortBy[rootsOf[{1, -g, Qn[[7]] w3}], -Abs[#] &]|>];
wFromRoots[e_, f_, g_, w3_] := {e[[1]], e[[1]] e[[2]]/Qn[[1]], w3, f[[1]] f[[2]] f[[3]]/(Qn[[6]]^2 Qn[[5]]), f[[1]] f[[2]]/Qn[[6]], f[[1]], g[[1]]};
rootsFromW[w_] := <|"e" -> {w[[1]], Qn[[1]] w[[2]]/w[[1]], Qn[[1]] Qn[[2]] w[[3]]/w[[2]]},
    "f" -> {w[[6]], Qn[[6]] w[[5]]/w[[6]], Qn[[6]] Qn[[5]] w[[4]]/w[[5]], Qn[[6]] Qn[[5]] Qn[[4]] w[[3]]/w[[4]]},
    "g" -> {w[[7]], Qn[[7]] w[[3]]/w[[7]]}|>;

(* (2) raw orbit sums and Newton in x = log w *)
rawEval[x_] := Module[{S = {}, J = {}, A = {}, terms},
   Do[terms = Exp[logQM[[i]] + orbC[[i]] . x];
     AppendTo[S, Total[terms]]; AppendTo[J, terms . orbC[[i]]]; AppendTo[A, Total[Abs[terms]]], {i, 7}];
   <|"S" -> S, "J" -> J, "A" -> A|>];
targetOf[lC_] := ReplacePart[sigN, 3 -> sigN[[3]] - lC];
rawDefect[w_, lC_] := Module[{r = rawEval[Log[w]]}, Max[Abs[r["S"] - targetOf[lC]]/r["A"]]];
(* fixed-precision Newton (significance arithmetic switched off inside); it stops as soon as the relative defect is below 10^-(prec - 10),
   so a start that is already a raw-orbit-sum solution is accepted with 0 iterations (the defect is then the verification) *)
newtonRaw[w0_, lC_, maxit_: 12] := Block[{$MinPrecision = prec + 20, $MaxPrecision = prec + 20},
   Module[{x = SetPrecision[Log[w0], prec + 20], r, F, dx, it = 0, nrm = 0, tg = SetPrecision[targetOf[lC], prec + 20], def},
    r = rawEval[x]; F = (r["S"] - tg)/r["A"]; def = Max[Abs[F]];
    While[it < maxit && def > 10^-(prec - 10),
     dx = Quiet[LinearSolve[r["J"]/r["A"], -F]];
     If[! VectorQ[dx, NumericQ], Print["   newtonRaw: LinearSolve failed"]; Break[]];
     x = x + dx; nrm = Max[Abs[dx]]; it++;
     r = rawEval[x]; F = (r["S"] - tg)/r["A"]; def = Max[Abs[F]]];
    <|"w" -> Exp[x], "it" -> it, "step" -> nrm, "defect" -> def, "maxLog10Term" -> Max[Log10[r["A"]]]|>]];

(* (3) base data from the roots, and the upper-sheet test *)
baseFromRoots[rt_] := Module[{e = rt["e"], f = rt["f"], g = rt["g"]},
   {Total[e], (e[[1]] e[[2]] + e[[1]] e[[3]] + e[[2]] e[[3]])/Qn[[1]],
    (Total[Times @@@ Subsets[f, {3}]])/(Qn[[6]]^2 Qn[[5]]), (Total[Times @@@ Subsets[f, {2}]])/Qn[[6]], Total[f], Total[g]}];

(* ---------------- exact parameters from the roots ---------------- *)
a2Param[r_List] := Module[{y = r/Total[r], al, be, s, c},
   al = y[[1]] y[[2]] + y[[1]] y[[3]] + y[[2]] y[[3]]; be = Times @@ y; s = Sqrt[1 - 3 al]; c = (1 - s)/3;
   <|"lamEx" -> (c^2 (1 - 2 c) - be)/s^3, "phi" -> Log[y/(y - c)], "al" -> al, "c" -> c, "s" -> s|>];
ijInv[f_List] := Module[{a = 1, b = -Total[f], c = Total[Times @@@ Subsets[f, {2}]], d = -Total[Times @@@ Subsets[f, {3}]], e = Times @@ f, I4, J4},
   I4 = 12 a e - 3 b d + c^2; J4 = 72 a c e + 9 b c d - 27 a d^2 - 27 e b^2 - 2 c^3; -(27/64) I4^3/J4^2];
lamExAll[rt_] := Module[{e = SortBy[rt["e"], -Abs[#] &], f = SortBy[rt["f"], -Abs[#] &], g = rt["g"], p1, p56},
   p1 = a2Param[e]; p56 = a2Param[Rest[f]];
   <|"E2&E1" -> -e[[2]] e[[3]]/(e[[2]] + e[[3]])^2, "p1" -> p1["lamEx"], "p7" -> -g[[1]] g[[2]]/(g[[1]] + g[[2]])^2,
     "E4&E5" -> -f[[3]] f[[4]]/(f[[3]] + f[[4]])^2, "E5&E6" -> p56["lamEx"], "p6" -> ijInv[f],
     "phi_p1" -> Max[Abs[p1["phi"]]], "phi_E5E6" -> Max[Abs[p56["phi"]]], "al_E5E6" -> p56["al"]|>];

(* full point: lambda_C -> everything *)
pointAt[lC_, polish_] := Module[{fb, rt, w, nw = None, rt2, base, lex, out},
   fb = fibreLevi[lC]; rt = armRootsLevi[fb];
   w = wFromRoots[rt["e"], rt["f"], rt["g"], fb["w3"]];
   (* polish: Newton on the raw orbit sums from a start perturbed by a relative 10^-6 in every log w_j, so that convergence back to the
      point demonstrates an isolated solution of the raw system (independent of the Levi iteration that produced the guess) *)
   If[polish, nw = newtonRaw[w Exp[10^-6 (RandomReal[{-1, 1}, 7, WorkingPrecision -> prec + 20] + I RandomReal[{-1, 1}, 7, WorkingPrecision -> prec + 20])], lC];
    w = nw["w"]];
   rt2 = rootsFromW[w];
   base = baseFromRoots[rt2];
   lex = lamExAll[rt2];
   out = <|"lC" -> lC, "w" -> w, "roots" -> rt2, "base" -> base, "baseDev" -> Max[Abs[base - 1]], "nodeDev" -> Abs[w[[3]] + lC],
     "lex" -> lex, "leviIt" -> fb["it"], "leviErr" -> fb["err"]|>;
   If[polish, out["newton"] = nw; out["shift"] = Max[Abs[w/wFromRoots[rt["e"], rt["f"], rt["g"], fb["w3"]] - 1]]];
   out];
thetaOf[pt_, cn_] := Log[pt["lex"][cn]/(MpN[cn] pt["lC"])];

(* ---------------- the stored majorants ---------------- *)
dat = <|"C" -> Global`pkgGet[cpDir <> "d3-node/data/local-C.m"], "base" -> Global`pkgGet[cpDir <> "d3-node/data/local-base.m"],
   "E2E1" -> Global`pkgGet[cpDir <> "d3-a12/data/local-E2E1.m"], "p1" -> Global`pkgGet[cpDir <> "d3-a12/data/local-p1.m"], "p7" -> Global`pkgGet[cpDir <> "d3-a12/data/local-p7.m"],
   "p6" -> Global`pkgGet[cpDir <> "d3-a3/data/local-p6.m"], "E4E5" -> Global`pkgGet[cpDir <> "d3-quart/data/local-E4E5.m"], "E5E6" -> Global`pkgGet[cpDir <> "d3-quart/data/local-E5E6.m"]|>;
datFiles = {"d3-node/data/local-C.m", "d3-node/data/local-base.m", "d3-a12/data/local-E2E1.m", "d3-a12/data/local-p1.m", "d3-a12/data/local-p7.m",
   "d3-a3/data/local-p6.m", "d3-quart/data/local-E4E5.m", "d3-quart/data/local-E5E6.m"};
headRules = {inv1m[x_] :> 1/(1 - x), nlog1m[x_] :> -Log[1 - x], phiF[x_] :> x/(1 - x), invSqrt1m[x_] :> 1/Sqrt[1 - x],
   opsInv[x_] :> 1/(1 + Sqrt[1 - x]), sqrtU[x_] :> Sqrt[x], cbrtU[x_] :> CubeRoot[x], expF[x_] :> Exp[x], maxF[x__] :> Max[x], minF[x__] :> Min[x]};
dagVal[dag_, dlv_, yyv_] := Module[{tab = <||>, f},
   f[n_] := If[KeyExistsQ[tab, n], tab[n],
      tab[n] = N[((dag["nodes"][n] /. nd[m_] :> f[m]) /. {dl -> dlv, yy -> yyv}) //. headRules, 40]];
   f[First[dag["top"]]]];
ThetaOf = <|
   "E2E1" -> Function[{yv, dv}, N[dat["E2E1"]["Theta"][yv, dv], 40]],
   "p1" -> Function[{yv, dv}, N[dat["p1"]["Theta"][yv, dv], 40]],
   "p7" -> Function[{yv, dv}, N[dat["p7"]["Theta"][yv, dv], 40]],
   "p6" -> Function[{yv, dv}, N[dat["p6"]["Theta"][yv, dv], 40]],
   "E4E5X" -> Function[{yv, dv}, dagVal[dat["E4E5"]["Theta"], dv, yv]],
   "E4E5S" -> Function[{yv, dv}, dagVal[dat["E4E5"]["ThetaS"], dv, yv]],
   "E5E6" -> Function[{yv, dv}, dagVal[dat["E5E6"]["Theta"], dv, yv]]|>;
PhiBarOf = <|"p1" -> Function[{yv, dv}, N[dat["p1"]["PhiBar"][yv, dv], 40]],
   "E5E6" -> Function[{yv, dv}, dagVal[dat["E5E6"]["PhiBar"], dv, yv]]|>;
rangePt = <|"E2E1" -> dat["E2E1"]["rangeWidened"], "p1" -> dat["p1"]["rangeWidened"], "p7" -> dat["p7"]["rangeWidened"],
   "p6" -> dat["p6"]["range"]["pointwise"], "E4E5X" -> dat["E4E5"]["rangeWidened"], "E4E5S" -> dat["E4E5"]["rangeSWidened"],
   "E5E6X" -> dat["E5E6"]["rangeWidened"], "E5E6S" -> dat["E5E6"]["rangeSWidened"]|>;
cornerOf = <|"E2E1" -> "E2&E1", "p1" -> "p1", "p7" -> "p7", "p6" -> "p6", "E4E5X" -> "E4&E5", "E4E5S" -> "E4&E5", "E5E6X" -> "E5&E6", "E5E6S" -> "E5&E6"|>;
thetaKey = <|"E2E1" -> "E2E1", "p1" -> "p1", "p7" -> "p7", "p6" -> "p6", "E4E5X" -> "E4E5X", "E4E5S" -> "E4E5S", "E5E6X" -> "E5E6", "E5E6S" -> "E5E6"|>;
chartKeys = Keys[rangePt];
inRange[k_, off_] := rangePt[k][[1]] - 10^-12 <= off && (rangePt[k][[2]] === Infinity || off <= rangePt[k][[2]] + 10^-12);
levelOf[cn_] := corners[cn]["level"];
(* ratio |theta|/Theta for chart k at a point (or Missing if out of range) *)
ratioAt[pt_, k_] := Module[{cn = cornerOf[k], lam, off, th},
   lam = MpN[cn] pt["lC"]; off = N[Log[Abs[lam]]/tt, 30];
   If[! inRange[k, off], Return[Missing[]]];
   th = Abs[thetaOf[pt, cn]];
   th/ThetaOf[thetaKey[k]][Abs[lam], N[Exp[-tt], 40]]];
phiRatioAt[pt_, k_] := Module[{cn = cornerOf[k], lam, off},
   lam = MpN[cn] pt["lC"]; off = N[Log[Abs[lam]]/tt, 30];
   If[! inRange[k, off], Return[Missing[]]];
   Switch[k, "p1", pt["lex"]["phi_p1"]/(PhiBarOf["p1"][Abs[lam], N[Exp[-tt], 40]]/2),
    "E5E6X" | "E5E6S", pt["lex"]["phi_E5E6"]/PhiBarOf["E5E6"][Abs[lam], N[Exp[-tt], 40]], _, Missing[]]];
