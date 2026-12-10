(* v-fib.wl -- agent v (adversarial verification of stages A and B), E7 large radius, 6 Oct 2026.
   The fibre of the E7 family at large radius, in the Levi chart, for the numerical thimble integrator (task 2).

   DEFINITIONS (independent of the bookkeeping of agent b).  X = xi + t d, x_k = <alpha_k, X> = -2 pi i marks_k/48 + t dd_k, Q_k = e^{-x_k}.
   For X' in the Cartan subalgebra, w_j = e^{<omega_j, X' - X>} = e^{y_j}.  The W-orbit sums Y_i(X') = sum_{omega in W omega_i} e^{<omega, X'>}
   are Y_i = e^{<omega_i, X>} S_i(Q, w), S_i = sum_{omega} Q^{omega_i - omega} w^{Cart.omega} (orbits enumerated HERE, vOrbit).
   The family (a1's Lemma 0, re-checked here only through the Levi identity): {S_i(w) = S_i(1), i != 3}, Lambda = kappa_C (sigma_3 - S_3(w)),
   kappa_C = e^{<omega_3, X>}, sigma_i = S_i(Q, 1).
   Levi chart: arm roots e1 = w1, e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2; f1 = w6, f2 = Q6 w5/w6, f3 = Q6 Q5 w4/w5, f4 = Q6 Q5 Q4 w3/w4; g1 = w7,
   g2 = Q7 w3/w7.  V = (a1, a2, w3, b3, b2, b1, g) with a1 = e1+e2+e3, a2 = e_2(e)/Q1, b1 = sum f, b2 = e_2(f)/Q6, b3 = e_3(f)/(Q6^2 Q5),
   g = g1 + g2.  S_i = V_i + R_i(V) (a1's Levi form, data/e7-levi.m, CHECKED EXACTLY against vOrbit sums in v-t1.wls before use).
   The fibre over lambda_C = Lambda/kappa_C:  E(V) := V + R(V) - sigma + lambda_C e_3 = 0;  the arm roots are the roots of
     mu^3 - V1 mu^2 + Q1 V2 mu - Q1^2 Q2 V3,   mu^4 - V6 mu^3 + Q6 V5 mu^2 - Q6^2 Q5 V4 mu + Q6^3 Q5^2 Q4 V3,   mu^2 - V7 mu + Q7 V3.
   y = log w from the continued logs of the roots: y1 = Le1, y2 = Le1 + Le2 + x1, y3 = Lw3, y4 = Lf1+Lf2+Lf3 + 2 x6 + x5, y5 = Lf1+Lf2 + x6,
   y6 = Lf1, y7 = Lg1;  x' = x + Cart.y;  <gamma, dX'> = gamma . Cart . dy.
   All names start with v. *)

vProj = Global`pkgVProj;
vE7 = (Global`pkgVSP <> "/e7lr");
vGD = Association[Global`pkgGet[vProj <> "/scripts/data/e7/e7-group-data.m"]];
vCart = vGD["Cart"]; vMarks = vGD["marks"]; vPosR = vGD["posRoots"]; vIrr = vGD["irrNames"]; vDims = vGD["dims"];
vDD = {1, 1, 1, 2, 3, 4, 5};
vCinv = Inverse[vCart];
vOm[i_] := vCinv[[i]];
vPair[a_, b_] := a . vCart . b;
vRefl[b_, g_] := g - vPair[g, b] b;
vAllR = Join[vPosR, -vPosR];

(* ---------------------------------------------------------------- orbits ---------------------------------------------------------------- *)
vOrbit[lam_] := Module[{all = {lam}, fr = {lam}, nw},
   While[fr =!= {},
    nw = Union[Flatten[Table[(# - (# . vCart)[[j]] UnitVector[7, j]) & /@ fr, {j, 7}], 1]];
    nw = Complement[nw, all]; all = Union[all, nw]; fr = nw];
   all];
(* exponent data of S_i: list of {qexp (root coords of omega_i - omega), wexp (Dynkin labels of omega)} *)
vOrbitData[i_] := Module[{o = vOrbit[vOm[i]]}, {vOm[i] - #, vCart . #} & /@ o];
vSExact[od_, Qs_, ws_] := Total[(Times @@ (Qs^#[[1]])) (Times @@ (ws^#[[2]])) & /@ od];

(* ---------------------------------------------------------------- the Levi form (a1) ---------------------------------------------------------------- *)
vLevi = Global`pkgGet[vE7 <> "/a1/data/e7-levi.m"];
vLeviVars = {aS[1], aS[2], W3, bS[3], bS[2], bS[1], gS};      (* = V1..V7 *)
(* the s_i + R_i in terms of the arm roots, for the exact check *)
vLeviOfRoots[Qs_, ws_] := Module[{w1, w2, w3, w4, w5, w6, w7, e, f, g, V},
   {w1, w2, w3, w4, w5, w6, w7} = ws;
   e = {w1, Qs[[1]] w2/w1, Qs[[1]] Qs[[2]] w3/w2};
   f = {w6, Qs[[6]] w5/w6, Qs[[6]] Qs[[5]] w4/w5, Qs[[6]] Qs[[5]] Qs[[4]] w3/w4};
   g = {w7, Qs[[7]] w3/w7};
   V = {Total[e], (e[[1]] e[[2]] + e[[1]] e[[3]] + e[[2]] e[[3]])/Qs[[1]], w3,
     (f[[1]] f[[2]] f[[3]] + f[[1]] f[[2]] f[[4]] + f[[1]] f[[3]] f[[4]] + f[[2]] f[[3]] f[[4]])/(Qs[[6]]^2 Qs[[5]]),
     (f[[1]] f[[2]] + f[[1]] f[[3]] + f[[1]] f[[4]] + f[[2]] f[[3]] + f[[2]] f[[4]] + f[[3]] f[[4]])/Qs[[6]], Total[f], Total[g]};
   V];
vLeviS[Qs_, V_] := V + (vLevi["R"] /. Thread[vLeviVars -> V] /. Qv[k_] :> Qs[[k]]);

(* ---------------------------------------------------------------- per-t data ---------------------------------------------------------------- *)
(* monomial table of R at given numeric Q: rows {eqIndex, {e1, e2, eu, e4, e5, e6, e7}, coef}, eu = exponent of u = 1/w3 (>= 0) *)
vRTable[Qs_] := Module[{uu, res = {}},
   Do[Module[{expr = Expand[vLevi["R"][[i]] /. W3 -> 1/uu], cr},
      cr = CoefficientRules[expr, {aS[1], aS[2], uu, bS[3], bS[2], bS[1], gS}];
      Do[AppendTo[res, {i, c[[1]], c[[2]] /. Qv[k_] :> Qs[[k]]}], {c, cr}]], {i, 7}];
   res];
Options[vTData] = {"Prec" -> 40, "Thresh" -> Automatic};
vTData[t_, orbitDataAll_, OptionsPattern[]] := Module[{p = OptionValue["Prec"], x, Qs, sig, tab, rr, uMax, bnd, keep, thr, LkC},
   x = Table[-2 Pi I vMarks[[k]]/48 + t vDD[[k]], {k, 7}];
   Qs = N[Exp[-x], p + 30];
   sig = Table[Total[Times @@@ (Qs^#[[1]] & /@ orbitDataAll[[i]])], {i, 7}];
   sig = N[sig, p + 20];
   rr = Exp[-x[[3]]/2];
   tab = vRTable[Qs];
   uMax = 2/Abs[N[rr]];
   (* bound of a monomial along the paths used: arm variables |V_i| <= 2, |u| <= uMax *)
   bnd = Table[Abs[N[m[[3]], 20]] 2^(m[[2]][[1]] + m[[2]][[2]] + m[[2]][[4]] + m[[2]][[5]] + m[[2]][[6]] + m[[2]][[7]]) uMax^m[[2]][[3]], {m, tab}];
   thr = If[OptionValue["Thresh"] === Automatic, 10^-(p + 8), OptionValue["Thresh"]];
   keep = Flatten[Position[bnd, b_ /; b >= thr]];
   LkC = Sum[vOm[3][[k]] x[[k]], {k, 7}];        (* <omega_3, X> exact *)
   <|"t" -> t, "prec" -> p, "x" -> x, "Q" -> Qs, "sigma" -> sig, "r" -> rr, "LkC" -> LkC,
     "tabFull" -> tab, "keep" -> keep, "nFull" -> Length[tab], "nKeep" -> Length[keep], "droppedMaxBound" -> If[Length[keep] < Length[tab], Max[Delete[bnd, List /@ keep]], 0],
     "mon" -> vMonPack[tab[[keep]], p + 10]|>];
vMonPack[tab_, p_] := Module[{ex = tab[[All, 2]], eq = tab[[All, 1]], co = SetPrecision[tab[[All, 3]], p], n = Length[tab]},
   <|"ex" -> ex, "exT" -> Transpose[ex], "co" -> co, "maxE" -> Max /@ Transpose[ex],
     "eqM" -> SparseArray[Table[{eq[[m]], m} -> 1, {m, n}], {7, n}], "n" -> n|>];

(* R(V) and dR/dV *)
vRG[mon_, V_] := Module[{vv = {V[[1]], V[[2]], 1/V[[3]], V[[4]], V[[5]], V[[6]], V[[7]]}, pw, mv, R, G, Gu},
   pw = Table[NestList[# vv[[j]] &, 1, mon["maxE"][[j]]], {j, 7}];
   mv = mon["co"] Times @@ Table[pw[[j]][[mon["exT"][[j]] + 1]], {j, 7}];
   R = mon["eqM"] . mv;
   G = Transpose[Table[(mon["eqM"] . (mon["exT"][[j]] mv))/vv[[j]], {j, 7}]];
   G[[All, 3]] = G[[All, 3]] (-vv[[3]]^2);          (* d/dw3 = -u^2 d/du *)
   {R, G}];
vR[mon_, V_] := Module[{vv = {V[[1]], V[[2]], 1/V[[3]], V[[4]], V[[5]], V[[6]], V[[7]]}, pw, mv},
   pw = Table[NestList[# vv[[j]] &, 1, mon["maxE"][[j]]], {j, 7}];
   mv = mon["co"] Times @@ Table[pw[[j]][[mon["exT"][[j]] + 1]], {j, 7}];
   mon["eqM"] . mv];

(* Newton for V at given lambda_C.  Returns {V, J, ok, its, lastStep} *)
vNewton[td_, V0_, lamC_, itMax_ : 12] := Module[{V = V0, R, G, E, J, dV, it = 0, ok = False, st = Infinity, tol = 10^-(td["prec"] - 4), sc},
   While[it < itMax,
    {R, G} = vRG[td["mon"], V];
    E = V + R - td["sigma"]; E[[3]] += lamC;
    J = IdentityMatrix[7] + G;
    dV = Quiet[Check[LinearSolve[J, -E], $Failed]];
    If[dV === $Failed || ! VectorQ[dV, NumericQ], Break[]];
    V = V + dV; it++;
    sc = Abs[dV]/Max[1, #] & /@ Abs[V];
    st = Max[Abs[dV]/Map[Max[1, #] &, Abs[V]]];
    If[st < tol, ok = True; Break[]]];
   {R, G} = vRG[td["mon"], V];
   J = IdentityMatrix[7] + G;
   {V, J, ok, it, st}];

(* ---------------------------------------------------------------- arm polynomials ---------------------------------------------------------------- *)
(* coefficient lists (highest first) *)
vArmCoef[td_, V_] := Module[{Q = td["Q"]},
   {{1, -V[[1]], Q[[1]] V[[2]], -Q[[1]]^2 Q[[2]] V[[3]]},
    {1, -V[[6]], Q[[6]] V[[5]], -Q[[6]]^2 Q[[5]] V[[4]], Q[[6]]^3 Q[[5]]^2 Q[[4]] V[[3]]},
    {1, -V[[7]], Q[[7]] V[[3]]}}];
(* derivative of the coefficient lists along dV *)
vArmCoefD[td_, dV_] := Module[{Q = td["Q"]},
   {{0, -dV[[1]], Q[[1]] dV[[2]], -Q[[1]]^2 Q[[2]] dV[[3]]},
    {0, -dV[[6]], Q[[6]] dV[[5]], -Q[[6]]^2 Q[[5]] dV[[4]], Q[[6]]^3 Q[[5]]^2 Q[[4]] dV[[3]]},
    {0, -dV[[7]], Q[[7]] dV[[3]]}}];
vHorner[c_, z_] := Fold[#1 z + #2 &, 0, c];
vPolyD[c_] := Module[{n = Length[c] - 1}, Table[(n - k + 1) c[[k]], {k, 1, n}]];
vRootNewton[c_, z0_, tol_, itMax_ : 30] := Module[{z = z0, dz, cd = vPolyD[c], it = 0},
   While[it < itMax, dz = vHorner[c, z]/vHorner[cd, z]; z = z - dz; it++; If[Abs[dz] <= tol Abs[z], Break[]]];
   {z, it, Abs[dz] <= tol Abs[z]}];
(* arm index of root slot: slots 1-3 e, 4-7 f, 8-9 g *)
vArmOfSlot = {1, 1, 1, 2, 2, 2, 2, 3, 3};
