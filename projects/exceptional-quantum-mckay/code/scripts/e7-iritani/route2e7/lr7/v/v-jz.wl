(* v-jz.wl -- agent v: the J-basis along the path and the matrix M (the same code as in v-compare.wls, collected for reuse).
   Requires Cart, marks, posR (group data), dd, Cinv, lamP, lamC in the Global context.  Columns (E2&E1, p1, E4&E5, E5&E6, p6, p7, 1_C, omega_C).
   Jlead: J_e = z kappa_e^h, J_omega = -x3 kappa_C^h;  JZ: with the instanton path series delta_e (one-variable recursion from the BG product,
   24 orders);  Mrow: the row of M from a row (C_1..C_6, c+, c-) in qq. *)
xiv = -2 Pi I marks/48;
levPh = Table[{lam . dd/2, Im[lam . xiv/2]/Pi}, {lam, Join[lamP, {lamC}]}];
Gp[h_] := {Gamma[h] Gamma[-2 h]/Gamma[-h], Gamma[2 h] Gamma[-3 h]/Gamma[-h], Gamma[h] Gamma[-2 h]/Gamma[-h], Gamma[2 h] Gamma[-3 h]/Gamma[-h], Gamma[3 h] Gamma[-4 h]/Gamma[-h], Gamma[h] Gamma[-2 h]/Gamma[-h]};
Jlead[h_, t_] := Module[{z = 2/h, kap = Table[Exp[h (levPh[[e, 1]] t + I Pi levPh[[e, 2]])], {e, 7}]},
   Join[z kap, {-(t - I Pi/6) kap[[7]]}]];
Mrow[r_, h_] := Module[{z = 2/h, W, R, rr = r /. qq -> Exp[I Pi h]},
   W = -(rr[[7]] + rr[[8]]); R = 2 I rr[[8]];
   Join[Table[rr[[p]] Gp[h][[p]]/z, {p, 6}], {(2 W HarmonicNumber[-1 - h] + Pi R)/z, W}]];
nTop = 24;
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
Cm0 = Table[Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, 7}];
     Do[m[[b + 1, 1]] = -48 Cart[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, g] g[[c]], {g, posR}], {c, 7}], {b, 7}]; m], {a, 7}];
Kd0 = Sum[dd[[j]] Sum[Cinv[[j, a]] Cm0[[a]], {a, 7}], {j, 7}];
Gm[g_] := Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[b + 1, c + 1]] = (Cart . g)[[b]] g[[c]], {b, 7}, {c, 7}]; m];
GmL = Gm /@ posR; gdl = (# . dd) & /@ posR; gml = (# . marks) & /@ posR;
Dyn = Join[Table[Cart . lamP[[e]], {e, 6}], {Cart . lamC}];
colVec = Table[Prepend[Dyn[[e]], 1], {e, 7}]; omVec = Prepend[-Cart[[3]], 0];
pathSeries[h0_] := Module[{hv = SetPrecision[h0, 60], Kdm, M0, P, P0 = IdentityMatrix[8]},
   Kdm = Table[Sum[If[Mod[m, gdl[[i]]] == 0, 2 gdl[[i]] Exp[2 Pi I (m/gdl[[i]]) gml[[i]]/48] GmL[[i]], 0], {i, 63}], {m, nTop}];
   M0 = N[(hv/2) (KroneckerProduct[Kd0, IdentityMatrix[8]] - KroneckerProduct[IdentityMatrix[8], Transpose[Kd0]]), 60];
   P = Table[0, {nTop}];
   Do[Module[{rhs = (hv/2) (Kdm[[n]] . P0 + Sum[Kdm[[m]] . P[[n - m]], {m, 1, n - 1}])}, P[[n]] = Partition[LinearSolve[-n IdentityMatrix[64] - M0, Flatten[N[rhs, 60]]], 8]], {n, nTop}];
   Table[Join[Table[P[[n]][[1]] . colVec[[e]], {e, 7}], {P[[n]][[1]] . omVec}], {n, nTop}]];
ser = <||>;
JZ[h_, t_] := Module[{jl = N[Jlead[SetPrecision[h, 60], SetPrecision[t, 60]], 60], s, dl},
   If[! KeyExistsQ[ser, h], ser[h] = pathSeries[h]]; s = ser[h];
   dl = Table[Sum[s[[n, e]] Exp[-n SetPrecision[t, 60]], {n, nTop}], {e, 8}];
   Join[Table[jl[[e]] (1 + dl[[e]]), {e, 7}], {jl[[8]] (1 + dl[[7]]) + jl[[7]] dl[[8]]}]];
