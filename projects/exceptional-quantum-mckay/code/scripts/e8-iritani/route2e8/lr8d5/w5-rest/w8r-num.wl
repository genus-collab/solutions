(* w8r-num.wl -- agent w5-rest (E8 workflow 5): NUMERICAL library for the sanity checks (NOT part of any proof).
   The true E8 fibre on the upper sheet from the exact Levi forms S_i = s_i + R_i (P/work/route2e8/s0/lr/data/e8-levi-1..8.m, proved identities; read only,
   sha256 pinned).  Written after the reviewer v-ver's v8lib.wl (LR8D4/v-ver/scripts, read only; not loaded): the same base/node fixed-point iteration,
   but sigma_i is computed WITHOUT the Weyl orbits, from the proved identity at X' = X: the base data at w3 = 1 are the elementary symmetric functions of
   the arm variables at w = 1, u(1) = (1 + Q1 + Q1 Q2, 1 + Q2 + Q1 Q2, b4(1), b3(1), b2(1), b1(1), 1 + Q8), lambda_C = 0 there, so
   sigma_j = u_j(1) + R_j(u(1), 1) (j base) and sigma_3 = 1 + R_3(u(1), 1).  Precision: machine (default) or wp digits; the Levi polynomials are pruned to
   the terms of modulus > 10^-(wp + 12) on |base_j| <= 1.02, |1/w3| <= wmax (the dropped mass is printed).  Analytic derivatives by implicit differentiation.
   Base unknowns x = (a1, a2, b4, b3, b2, b1, g) <- S-index (1, 2, 4, 5, 6, 7, 8); u = 1/w3. *)
leviPins = <|1 -> "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805", 2 -> "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707",
   3 -> "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a", 4 -> "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0",
   5 -> "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930", 6 -> "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7",
   7 -> "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2", 8 -> "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"|>;
leviFile[i_] := projDir <> "/work/route2e8/s0/lr/data/e8-levi-" <> ToString[i] <> ".m";
numPinsOK := AllTrue[Range[8], sha[leviFile[#]] === leviPins[#] &];
numBaseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};
numBaseIdx = {1, 2, 4, 5, 6, 7, 8};
numMarks = {2, 4, 6, 5, 4, 3, 2, 3}; numD = {2, 1, 1, 2, 1, 1, 1, 3};
numLevi = Table[Module[{d = Global`pkgGet[leviFile[i]]}, If[d["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; d["S"]], {i, 8}];
numR = Table[Expand[(numLevi[[i]] - Coefficient[numLevi[[i]], gradeTag, 0]) /. gradeTag -> 1], {i, 8}];
numVars = Join[numBaseSyms, {numUu}, Array[Qv, 8]];
numCR = Table[CoefficientRules[Expand[numR[[i]] /. W3 -> 1/numUu], numVars], {i, 8}];
numWP = MachinePrecision;
toP[x_] := If[numWP === MachinePrecision, N[x], N[x, numWP + 10]];
SetAttributes[fixP, HoldAll];
fixP[expr_] := If[numWP === MachinePrecision, expr, Block[{$MinPrecision = numWP + 10, $MaxPrecision = numWP + 10}, expr]];
numTol := If[numWP === MachinePrecision, 10.^-15, 10^-(numWP + 2)];
(* setT: Q_k, the pruned numerical Levi polynomials, sigma *)
numSetT[t_, wmax_ : Automatic, wp_ : MachinePrecision] := Module[{wm, cut},
   numWP = wp; numT = t; wm = If[wmax === Automatic, 4. Exp[t/2], wmax];
   cut = If[wp === MachinePrecision, -28, -(wp + 12)];
   numLogQ = toP[2 Pi I numMarks/120 - numD t]; numQ = Exp[numLogQ];
   numDropped = 0.;
   numRn = Table[Module[{crs = numCR[[i]], mag, keep},
      mag = (Log[10., Abs[#[[2]]]] - N[#[[1, 9 ;; 16]] . numD] N[t]/Log[10.] + Total[#[[1, 1 ;; 7]]] Log[10., 1.02] + #[[1, 8]] Log[10., N[Max[wm, 1]]]) & /@ crs;
      keep = Pick[crs, Thread[mag > cut]];
      numDropped = Max[numDropped, Total[10.^Select[Pick[mag, Thread[mag <= cut]], # > -300 &]]];
      <|"coef" -> ((#[[2]] Exp[#[[1, 9 ;; 16]] . numLogQ]) & /@ keep), "exp" -> Developer`ToPackedArray[keep[[All, 1, 1 ;; 8]]], "n" -> Length[keep]|>], {i, 8}];
   Module[{Q = numQ, e, f, u1, x1},
    e = {1, Q[[1]], Q[[1]] Q[[2]]}; f = {1, Q[[7]], Q[[7]] Q[[6]], Q[[7]] Q[[6]] Q[[5]], Q[[7]] Q[[6]] Q[[5]] Q[[4]]};
    u1 = {Total[e], (e[[1]] e[[2]] + e[[1]] e[[3]] + e[[2]] e[[3]])/Q[[1]],
      SymmetricPolynomial[4, f]/(Q[[7]]^3 Q[[6]]^2 Q[[5]]), SymmetricPolynomial[3, f]/(Q[[7]]^2 Q[[6]]), SymmetricPolynomial[2, f]/Q[[7]], Total[f], 1 + Q[[8]]};
    x1 = Append[u1, toP[1]];
    numSigma = ConstantArray[toP[0], 8];
    Do[numSigma[[numBaseIdx[[j]]]] = u1[[j]] + numEvalR[numBaseIdx[[j]], x1], {j, 7}];
    numSigma[[3]] = 1 + numEvalR[3, x1];
    numU1 = u1]];
numTerms[i_, x_] := Module[{d = numRn[[i]]}, If[d["n"] == 0, {}, d["coef"] Times @@ Table[x[[j]]^d["exp"][[All, j]], {j, 8}]]];
numEvalR[i_, x_] := If[numRn[[i]]["n"] == 0, 0, Total[numTerms[i, x]]];
numEvalRG[i_, x_] := Module[{tv = numTerms[i, x], d = numRn[[i]]},
   If[tv === {}, {0, ConstantArray[0, 8]}, {Total[tv], Table[Total[tv d["exp"][[All, j]]]/x[[j]], {j, 8}]}]];
numBaseAt[w30_] := fixP[Module[{w3 = toP[w30], x, xn, err = 1, it = 0, u},
    u = 1/w3; x = Append[ConstantArray[toP[1], 7], u];
    While[err > numTol && it < 300, xn = Append[numSigma[[numBaseIdx]] - Table[numEvalR[i, x], {i, numBaseIdx}], u]; err = Max[Abs[xn - x]]; x = xn; it++];
    x]];
nodeLamC[w3_] := fixP[Module[{x = numBaseAt[w3]}, numSigma[[3]] - toP[w3] - numEvalR[3, x]]];
nodeDLamC[w30_] := fixP[Module[{w3 = toP[w30], x, gB, g3, A, bu, ap, duw},
    x = numBaseAt[w3]; duw = -1/w3^2;
    gB = Table[numEvalRG[i, x][[2]], {i, numBaseIdx}]; g3 = numEvalRG[3, x][[2]];
    A = IdentityMatrix[7] + gB[[All, 1 ;; 7]]; bu = -gB[[All, 8]] duw;
    ap = LinearSolve[A, bu];
    -1 - g3[[1 ;; 7]] . ap - g3[[8]] duw]];
(* the upper-sheet fibre point over lambda_C (base and node by Gauss-Seidel iteration, w3 near -lambda_C) *)
numFibre[lC0_] := fixP[Module[{lC = toP[lC0], x, xn, w3, err = 1, it = 0},
    x = Append[ConstantArray[toP[1], 7], -1/lC];
    While[err > numTol && it < 400,
     xn = Append[numSigma[[numBaseIdx]] - Table[numEvalR[i, x], {i, numBaseIdx}], x[[8]]];
     w3 = numSigma[[3]] - lC - numEvalR[3, xn]; xn[[8]] = 1/w3;
     err = Max[Abs[(xn - x)[[1 ;; 7]]], Abs[(xn[[8]] - x[[8]])/xn[[8]]]]; x = xn; it++];
    <|"x" -> x, "w3" -> 1/x[[8]], "lC" -> lC, "it" -> it, "err" -> err|>]];
(* the derivative of the fibre point along the fibre, d/dell with d lambda_C/d ell = lambda_C: unknowns (a (7), w3) *)
numFibreDeriv[fb_] := fixP[Module[{x = fb["x"], w3 = fb["w3"], lC = fb["lC"], gB, g3, J, rhs, sol, duw},
    duw = -1/w3^2;
    gB = Table[numEvalRG[i, x][[2]], {i, numBaseIdx}]; g3 = numEvalRG[3, x][[2]];
    J = Join[MapThread[Append, {IdentityMatrix[7] + gB[[All, 1 ;; 7]], gB[[All, 8]] duw}], {Append[g3[[1 ;; 7]], 1 + g3[[8]] duw]}];
    rhs = Append[ConstantArray[toP[0], 7], -lC];
    sol = LinearSolve[J, rhs];
    <|"da" -> sol[[1 ;; 7]], "dw3" -> sol[[8]]|>]];
(* the arm roots (decreasing modulus) and their logarithmic derivatives along the fibre, by implicit differentiation of the arm polynomials *)
numRoots[cf_List] := Module[{z}, SortBy[z /. Quiet[NSolve[Sum[cf[[k]] z^(Length[cf] - k), {k, Length[cf]}] == 0, z,
       WorkingPrecision -> If[numWP === MachinePrecision, MachinePrecision, numWP + 10]], {NSolve::precw}], -Abs[#] &]];
numArmDens[fb_] := fixP[Module[{x = fb["x"], w3 = fb["w3"], Q = numQ, d = numFibreDeriv[fb], a1, a2, b4, b3, b2, b1, g, da1, da2, db4, db3, db2, db1, dg, dw3,
     cE, cF, cG, dcE, dcF, dcG, rE, rF, rG, dens},
    {a1, a2, b4, b3, b2, b1, g} = x[[1 ;; 7]]; {da1, da2, db4, db3, db2, db1, dg} = d["da"]; dw3 = d["dw3"];
    cE = {1, -a1, Q[[1]] a2, -Q[[1]]^2 Q[[2]] w3}; dcE = {0, -da1, Q[[1]] da2, -Q[[1]]^2 Q[[2]] dw3};
    cF = {1, -b1, Q[[7]] b2, -Q[[7]]^2 Q[[6]] b3, Q[[7]]^3 Q[[6]]^2 Q[[5]] b4, -Q[[7]]^4 Q[[6]]^3 Q[[5]]^2 Q[[4]] w3};
    dcF = {0, -db1, Q[[7]] db2, -Q[[7]]^2 Q[[6]] db3, Q[[7]]^3 Q[[6]]^2 Q[[5]] db4, -Q[[7]]^4 Q[[6]]^3 Q[[5]]^2 Q[[4]] dw3};
    cG = {1, -g, Q[[8]] w3}; dcG = {0, -dg, Q[[8]] dw3};
    dens[cf_, dcf_] := Module[{n = Length[cf] - 1, rts = numRoots[cf]},
      Map[Function[mu, Module[{pv = Sum[dcf[[k]] mu^(n + 1 - k), {k, 1, n + 1}], pd = Sum[cf[[k]] (n + 1 - k) mu^(n - k), {k, 1, n}]}, {mu, -(pv/pd)/mu}]], rts]];
    <|"nu3" -> dw3/w3, "e" -> dens[cE, dcE], "f" -> dens[cF, dcF], "g" -> dens[cG, dcG], "w3" -> w3|>]];
