  (* the three roots: the Newton polygon of the monic cubic (upper hull of the points (j, log|c_j|)) separates them by size, and each hull edge's
     roots start from the edge's own sub-polynomial -- an isolated root from -c_i/c_{i+1}, a pair from the stable quadratic formula on
     (c_i, c_{i+1}, c_{i+2}), three comparable roots from Cardano -- so that the Aberth-Ehrlich iteration only corrects for the neglected terms.
     The iteration runs at pA = 50 digits: the curve coefficients are evaluated at hp (where the cancellations happen), 50 digits suffice for
     the roots (the checks are at 1e-20 .. 1e-30).  An exactly vanishing coefficient (A_0 at a zero of Lambda) gives the exact start 0. *)
  pA = 50;
  lgA[x_] := If[x == 0, -1.*^5, N[Log[Abs[x]]]];
  hullEdges[l_List] := Module[{i = 0, out = {}, j, sl},
     While[i < 3, sl = Table[(l[[jj + 1]] - l[[i + 1]])/(jj - i), {jj, i + 1, 3}]; j = i + Last[Flatten[Position[sl, Max[sl]]]]; AppendTo[out, {i, j}]; i = j]; out];
  quad2[c0_, c1_, c2_] := Module[{sq = Sqrt[c1^2 - 4 c2 c0], q}, q = -(c1 + If[Abs[c1 + sq] >= Abs[c1 - sq], sq, -sq])/2;
     If[q == 0, {0 c0, 0 c0}, {q/c2, c0/q}]];
  cardano[c0_, c1_, c2_] := Module[{p, q, sq, s, a, b, om = Exp[2 Pi I/3]},
     p = c1 - c2^2/3; q = 2 c2^3/27 - c2 c1/3 + c0; sq = Sqrt[(q/2)^2 + (p/3)^3];
     s = If[Abs[-q/2 + sq] >= Abs[-q/2 - sq], -q/2 + sq, -q/2 - sq];
     If[s == 0, ConstantArray[-c2/3, 3], a = s^(1/3); b = -p/(3 a); Table[om^k a + om^-k b - c2/3, {k, 0, 2}]]];
  startsOf[cs_List] := Join @@ Table[Switch[ed[[2]] - ed[[1]],
       1, {-cs[[ed[[1]] + 1]]/cs[[ed[[2]] + 1]]},
       2, quad2[cs[[ed[[1]] + 1]], cs[[ed[[1]] + 2]], cs[[ed[[1]] + 3]]],
       3, cardano[cs[[1]], cs[[2]], cs[[3]]]], {ed, hullEdges[lgA /@ cs]}];
  aberthIt = 0; aberthBad = 0;
  cubicRoots[a3_, a2_, a1_, a0_] := Module[{c2, c1, c0, zs, it = 0, corr = Infinity, pz, dz, A, n = Length[a3], scl, pert = {1 + 10^-12, 1 + I 10^-12, 1 - 10^-12}},
     c2 = SetPrecision[a2/a3, pA]; c1 = SetPrecision[a1/a3, pA]; c0 = SetPrecision[a0/a3, pA];
     zs = SetPrecision[Transpose[Table[startsOf[{c0[[i]], c1[[i]], c2[[i]], 1}], {i, n}]] pert, pA];    (* tiny distinct offsets: no two starts coincide *)
     While[it < 60 && corr > 10^-(pA - 8),
       it++;
       pz = Table[((zs[[s]] + c2) zs[[s]] + c1) zs[[s]] + c0, {s, 3}]; dz = Table[(3 zs[[s]] + 2 c2) zs[[s]] + c1, {s, 3}];
       A = Table[Module[{nw = pz[[s]]/dz[[s]], oth = Total[Table[1/(zs[[s]] - zs[[t]]), {t, DeleteCases[{1, 2, 3}, s]}]]}, nw/(1 - nw oth)], {s, 3}];
       zs = SetPrecision[zs - A, pA]; scl = Max /@ Transpose[Abs[zs]]; corr = Max[Abs[A]/(Abs[zs] + 10^-(pA - 5) ConstantArray[scl, 3])]];   (* relative, and absolute on the scale of the largest root: an exact zero root converges *)
     aberthIt = Max[aberthIt, it]; If[corr > 10^-(pA - 15), aberthBad++];
     zs];
