(* vf5-lib.wl -- agent verify5, 29 Sep 2026.  An INDEPENDENT computation of the localised J-function components J^Z_c of the resolution along the
   ray X = xi + t d, from the quantum differential equation of main_E_backup eq:cres / eq:QDEtw (Bryan-Gholampour structure constants, |G| = 24,
   equivariant parameter lambda = nu = 1), written in the route-2 coordinates X = sum_l y_l alpha_l (xi included, so q^beta is absorbed):
      z d_a d_b Phi = c0_ab Phi/z + sum_c c^c_ab d_c Phi,   c0_ab = -24 C_ab,
      c^c_ab = sum_{beta>0} <a_a,beta><a_b,beta> beta_c (1 + Q^beta)/(1 - Q^beta),   Q^beta = e^{-<beta, X>},   d_a = d/dy_a.
   vf5-a checked exactly that the route-2 leading forms z e^{(1/z)<lam_c, X>} (5 points, 1_C) and -x_3 e^{(1/z)<lam_C,X>} (omega) solve the leading
   (Q = 0) equations.  Ansatz Phi = e^{(1/z)<lam, X>} sum_b Q^b (A_b + B_b x_3), b in N^6, Q^b = e^{-sum_k b_k x_k}; with w = lam/z - b:
      L(w) A_b + D(w) B_b = sum_{gamma>0, m>=1} 2 K(gamma) [<gamma, w'> A_{b - m gamma} + <gamma, alpha_3> B_{b - m gamma}],
      L(w) B_b             = sum 2 K(gamma) <gamma, w'> B_{b - m gamma},          w' = lam/z - (b - m gamma),
      L_ab(w) = z <a_a,w><a_b,w> + 24 C_ab/z - sum_beta K_ab(beta) <beta,w>,   D_ab(w) = z(<a_a,w> C_3b + <a_b,w> C_3a) - sum_beta K_ab(beta) <beta,a_3>,
      K_ab(gamma) = <a_a,gamma><a_b,gamma>.
   All 21 pairs (a <= b) are solved; the pair with the largest |L| gives the value, the others measure the consistency (flatness). *)
scr = Global`pkgSP;
myDir = scr <> "/route2/lr5/verify";
gdE = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"];
Cm = "Cart" /. gdE; marks = "marks" /. gdE;
fxE = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"]; lamP = "lamP" /. fxE; lamC = "lamC" /. fxE;
dd = {1, 1, 1, 2, 3, 4}; simple = IdentityMatrix[6];
posRoots = ("posRoots" /. Global`pkgGet[myDir <> "/data/vf5-a.m"]);
pr[u_, v_] := u . Cm . v;
pairs = Flatten[Table[{i, j}, {i, 6}, {j, i, 6}], 1];
Kp = Association[Table[g -> Table[pr[simple[[p[[1]]]], g] pr[simple[[p[[2]]]], g], {p, pairs}], {g, posRoots}]];
Cpair = Table[Cm[[p[[1]], p[[2]]]], {p, pairs}];
C3pairA = Table[Cm[[3, p[[2]]]], {p, pairs}]; C3pairB = Table[Cm[[3, p[[1]]]], {p, pairs}];
Kbeta3 = Sum[Kp[b] pr[b, simple[[3]]], {b, posRoots}];
(* multi-indices b with b.dd <= n, sorted by b.dd *)
bList[n_] := SortBy[Select[Tuples[Table[Range[0, Floor[n/dd[[k]]]], {k, 6}]], # . dd <= n &], {# . dd &, Identity}];
(* solve one type: lam (root coordinates), A0, B0; returns <|"A" -> assoc, "B" -> assoc, "incons" -> max relative inconsistency|> *)
solveType[lam_, A0_, B0_, hv_, nMax_, prec_, qsign_: 1] := Module[{z = N[2/hv, prec], bs, A = <||>, B = <||>, incons = 0, w, Lv, Dv, rA, rB, k, bv, wp, bp, m,
    aij, Ab, Bb, sc, cA, cB},
   bs = bList[nMax];
   A[Table[0, {6}]] = N[A0, prec]; B[Table[0, {6}]] = N[B0, prec];
   Do[If[b . dd > 0,
     w = N[lam/z, prec] - b;
     aij = Table[pr[simple[[p[[1]]]], w] pr[simple[[p[[2]]]], w], {p, pairs}];
     Lv = z aij + 24 Cpair/z - Sum[Kp[be] pr[be, w], {be, posRoots}];
     Dv = z (Table[pr[simple[[p[[1]]]], w], {p, pairs}] C3pairA + Table[pr[simple[[p[[2]]]], w], {p, pairs}] C3pairB) - Kbeta3;
     rA = Table[0, {21}]; rB = Table[0, {21}];
     Do[m = 1; bp = b - g;
      While[Min[bp] >= 0,
       wp = N[lam/z, prec] - bp;
       rA += 2 qsign Kp[g] (pr[g, wp] A[bp] + pr[g, simple[[3]]] B[bp]);
       rB += 2 qsign Kp[g] pr[g, wp] B[bp];
       m++; bp = b - m g], {g, posRoots}];
     k = First[Ordering[-Abs[Lv], 1]];
     Bb = rB[[k]]/Lv[[k]];
     Ab = (rA[[k]] - Dv[[k]] Bb)/Lv[[k]];
     sc = Max[Abs[rA], Abs[rB], Abs[Lv Ab], Abs[Lv Bb], 10^-(prec - 5)];
     cA = Max[Abs[Lv Ab + Dv Bb - rA]]/sc; cB = Max[Abs[Lv Bb - rB]]/sc;
     incons = Max[incons, cA, cB];
     A[b] = Ab; B[b] = Bb], {b, bs}];
   <|"A" -> A, "B" -> B, "incons" -> incons, "n" -> Length[bs]|>];
(* the seven solutions: columns (E1^E2, p1, E4^E5, p5, p6, 1_C, omega) in the route-2 order of lamP *)
solveAll[hv_, nMax_, prec_, qsign_: 1] := Module[{z = 2/hv, s},
   s = Join[Table[solveType[lamP[[k]], z, 0, hv, nMax, prec, qsign], {k, 5}], {solveType[lamC, z, 0, hv, nMax, prec, qsign], solveType[lamC, 0, -1, hv, nMax, prec, qsign]}];
   s];
xOf[tv_] := -2 Pi I marks/24 + tv dd;
(* J^Z_c(t) from the solutions (truncated at degree nTr <= nMax) *)
JZ[sol_, c_, hv_, tv_, prec_, nTr_: Infinity] := Module[{x = N[xOf[tv], prec], lam = If[c <= 5, lamP[[c]], lamC], pre, S = 0},
   pre = Exp[N[hv/2, prec] lam . x];
   Do[If[b . dd <= nTr, S += (sol["A"][b] + sol["B"][b] x[[3]]) Exp[-b . x]], {b, Keys[sol["A"]]}];
   pre S];
Jlead[c_, hv_, tv_, prec_] := Module[{x = N[xOf[tv], prec], z = N[2/hv, prec]},
   Which[c <= 5, z Exp[N[hv/2, prec] lamP[[c]] . x], c == 6, z Exp[N[hv/2, prec] lamC . x], True, -x[[3]] Exp[N[hv/2, prec] lamC . x]]];
(* M from the item-3 matrix (v-assemble Mthimble: columns 1..5 C_bp, column 6 2 W H_{-1-h} + pi R, column 7 W) *)
vaE = Global`pkgGet[scr <> "/route2/lr/verify/data/v-assemble.m"]; MLE = vaE["Mthimble"]; RsymE = vaE["R"];
coefRow[Mrow_, hv_, prec_] := Module[{qv = Exp[I Pi hv], z = 2/hv, G1 = Gamma[hv] Gamma[-2 hv]/Gamma[-hv], G2 = Gamma[2 hv] Gamma[-3 hv]/Gamma[-hv]},
   N[{(Mrow[[1]] /. q -> qv) G1/z, (Mrow[[2]] /. q -> qv) G2/z, (Mrow[[3]] /. q -> qv) G1/z, (Mrow[[4]] /. q -> qv) G2/z, (Mrow[[5]] /. q -> qv) G1/z,
     (Mrow[[6]] /. {q -> qv, h -> hv})/z, Mrow[[7]] /. q -> qv}, prec]];
labelsE = {"1", "1'", "1''", "3", "2", "2'", "2''"};
e2s[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
