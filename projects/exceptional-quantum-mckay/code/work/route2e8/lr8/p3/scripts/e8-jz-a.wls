(* e8-jz-a.wls -- agent p3 (E8 large radius, workflow lr8), 15 Oct 2026.  Port of work/route2e7/lr7/p3/e7-jz-a.wls to E8.
   Prerequisite P3: the E8 large-radius J-function J^Z in the localised basis (P_1..P_7, 1_C, omega_C) of H(Z), the columns of A^{-1}_pred.
   Exact arithmetic throughout.
   S0   the C^x-fixed locus of Z from the Dynkin diagram by the hand rules (W1) w1 + w2 = 2 nu at an isolated fixed point,
        (W2) opposite tangent weights at the two fixed points of an invariant P^1; lambda_F, i_F^* phi_k; compared with
        work/eki/data/e8lg-fix.m; localisation identities (volume 1/120, int E_i E_j = -C_ij).  The same code reproduces E6 (proven
        theorem's data, work/e6i/data/e6lg-fix.m) and E7 (work/eki/data/e7lg-fix.m).
   S0b  regression of the generic Part K code on E6 (as in E7's p3).
   S1   the E8 equivariant quantum product (Bryan-Gholampour, eq:cres / eq:E8cres, |G| = 120) in flat coordinates: 120 positive roots,
        associativity at random exact points, the E8 dictionary M^T eta M = -C over Q(zeta_120), the Q = 0 eikonal system SOLVED exactly
        (its distinct solutions = the Dynkin labels of the eight lambda_F), the Jordan identity of C, the block form of K_j(0) in W0.
   S2   the leading terms J_e (z kappa_p, z kappa_C, -x_3 kappa_C) solve the Q = 0 QDE exactly; levels, phases along X(t) = xi + t d
        (d = (2,1,1,2,1,1,1,3), <alpha_k, xi> = -2 pi i marks_k/120) and their agreement with the stage-0 corner skeleton
        (work/route2e8/s0/lr/data/e8-corners-skeleton.m); e8lg-frame.m rebuilt from eq:E6IGammaZ, eq:E6IchZ with the E8 data; the column
        structure of A^{-1}_pred in e8lg-k2.m (point columns L(q) G_p/z, 1_C column (2 W H_{-1-h} + pi R)/z, omega_C column W).
   S3   the resonance set P_J (pairs of fixed components); the Gamma-factor poles of every A^{-1}_pred point column in Re h < 0 lie in P_J
        and are the resonance points of the column with its lower neighbour.
   Writes data/e8-jz-a.m.  PASS/FAIL per check, controls that must fail, exit 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
myDir = DirectoryName[First[$ScriptCommandLine]];
outDir = FileNameJoin[{ParentDirectory[myDir], "data"}];
PROJ = "G:/My Drive/Projects/TypeECRC";
Print["e8-jz-a.wls   ", DateString[], "   folder ", myDir];

gd = Get[PROJ <> "/scripts/data/e8/e8-group-data.m"];
{Cart, marks, posRootsGD, mBetaGD} = {"Cart", "marks", "posRoots", "mBeta"} /. gd;
fx = Get[PROJ <> "/work/eki/data/e8lg-fix.m"];
fr = Get[PROJ <> "/work/eki/data/e8lg-frame.m"];
k2 = Get[PROJ <> "/work/eki/data/e8lg-k2.m"];
skel = Get[PROJ <> "/work/route2e8/s0/lr/data/e8-corners-skeleton.m"];
rk = 8; nG = 120; dd = {2, 1, 1, 2, 1, 1, 1, 3}; np = 7; nc = 9;
Cinv = Inverse[Cart];
pr[u_, v_] := u . Cart . v;
simple = IdentityMatrix[rk];
chk["d = (2,1,1,2,1,1,1,3) is the recommended direction of the stage-0 skeleton (the user's choice D1)", skel["dRecommended"] === dd];

(* ============================== S0  the fixed locus by the hand rules ============================== *)
section["S0  the fixed locus of Z from the Dynkin diagram (hand rules W1, W2), lambda_F, localisation"];
fixedLocus[Cm_] := Module[{n = Length[Cm], adj, cN, arms, pts, Ci, resAt, lamPts, lamCv, nbr},
   adj[i_] := Select[Range[Length[Cm]], # != i && Cm[[i, #]] == -1 &];
   cN = First[Select[Range[n], Length[adj[#]] == 3 &]];
   arms = Table[Module[{path = {a}, prev = cN, cur = a, nxt},
       While[(nxt = DeleteCases[adj[cur], prev]) =!= {}, prev = cur; cur = First[nxt]; AppendTo[path, cur]]; path], {a, adj[cN]}];
   pts = Join @@ Table[Module[{L = Length[a]},
       Join[Table[{"E" <> ToString[a[[j]]] <> "&E" <> ToString[a[[j + 1]]], {a[[j]], a[[j + 1]]}, {-2 j, 2 (j + 1)}}, {j, L - 1}],
        {{"p" <> ToString[a[[L]]], {a[[L]], 0}, {-2 L, 2 L + 2}}}]], {a, arms}];
   Ci = Inverse[Cm];
   resAt = Table[Table[Which[p[[2, 1]] == i, p[[3, 2]], p[[2, 2]] == i, p[[3, 1]], True, 0], {i, n}], {p, pts}];
   lamPts = Table[Sum[resAt[[k, i]] Ci[[i]], {i, n}], {k, Length[pts]}];
   lamCv = 2 Ci[[cN]];
   nbr = adj[cN];
   <|"cN" -> cN, "arms" -> arms, "pts" -> pts, "resAt" -> resAt, "lamP" -> lamPts, "lamC" -> lamCv, "nbr" -> nbr|>];
FL = fixedLocus[Cart];
Print["  trivalent node ", FL["cN"], "; arms ", FL["arms"], "; isolated points ", Table[p[[1]] -> p[[3]], {p, FL["pts"]}]];
chk["the hand rules give the seven isolated points with the names, curves and tangent weights of e8lg-fix.m (in its order)", FL["pts"] === ("pts" /. fx)];
chk["the arms {2,1}, {4,5,6,7}, {8} and the node 3 agree with e8lg-fix.m", FL["arms"] === ("arms" /. fx) && FL["cN"] === ("cN" /. fx) && FL["cN"] === 3];
chk["(W1) the two tangent weights sum to 2 at every isolated point", AllTrue[FL["pts"], Total[#[[3]]] == 2 &]];
chk["lambda_p re-derived from the normal weights = lamP of e8lg-fix.m (root coordinates)", FL["lamP"] === ("lamP" /. fx)];
chk["lambda_C = 2 omega_3 = lamC of e8lg-fix.m", FL["lamC"] === ("lamC" /. fx) && FL["lamC"] === 2 Cinv[[3]]];
chk["phiAt, phiC of e8lg-fix.m are i_p^* phi_k = -nu (lambda_p)_k and i_C^* phi_k = -nu (lambda_C)_k 1_C + delta_{k3} omega_C",
  ("phiAt" /. fx) === -nu FL["lamP"] && ("phiC" /. fx) === Table[{-nu FL["lamC"][[k]], KroneckerDelta[k, 3]}, {k, rk}]];
chk["Cinv of e8lg-fix.m = Inverse[Cart] (det Cart = 1)", ("Cinv" /. fx) === Cinv && Det[Cart] == 1];
w1w2 = Times @@@ FL["pts"][[All, 3]];
vol = Total[1/w1w2] + 1/2;
chk["localisation: int_Z 1 = sum_p 1/(w1 w2) + 1/2 = 1/120 = 1/|2I| (nu = 1)", vol === 1/120];
resC = Table[Which[i == FL["cN"], {2, -2}, MemberQ[FL["nbr"], i], {0, 1}, True, {0, 0}], {i, rk}];
chk["psiC of e8lg-fix.m (restriction of [E_i] to C: (2 nu, -2) for i = 3, (0, 1) for i = 2, 4, 8) agrees with the hand rule", ("psiC" /. fx /. nu -> 1) === resC];
chk["psiAt of e8lg-fix.m = the restrictions of [E_i] to the isolated points (normal weights)", ("psiAt" /. fx /. nu -> 1) === FL["resAt"]];
intEE[i_, j_] := Sum[FL["resAt"][[p, i]] FL["resAt"][[p, j]]/w1w2[[p]], {p, Length[w1w2]}] +
   (resC[[i, 1]] resC[[j, 1]] + resC[[i, 1]] resC[[j, 2]] + resC[[j, 1]] resC[[i, 2]])/2;
chk["localisation: int_Z [E_i][E_j] = -C_ij for all i, j (the intersection form)", Table[intEE[i, j], {i, rk}, {j, rk}] === -Cart];
ctrl["with the arm weights +-(2j+1) instead of +-2j the volume is not 1/120",
  Module[{w2 = Table[(p[[3, 1]] - Sign[p[[3, 1]]]) (p[[3, 2]] + 1), {p, FL["pts"]}]}, Total[1/w2] + 1/2 =!= 1/120]];
ctrl["with the normal weights of p1 exchanged (along/normal) lambda_p1 differs from lamP", Module[{p = FL["pts"][[2]], l},
   l = p[[3, 1]] Cinv[[p[[2, 1]]]]; l =!= ("lamP" /. fx)[[2]]]];
gd6 = Get[PROJ <> "/scripts/data/e6/e6-group-data.m"]; Cart6 = "Cart" /. gd6;
fx6run = Get[PROJ <> "/work/e6i/data/e6lg-fix.m"];
FL6 = fixedLocus[Cart6];
chk["E6: the same derivation reproduces lamP, lamC of work/e6i/data/e6lg-fix.m (the data of the proven E6 theorem, lem:E6Ifixed)",
  FL6["lamP"] === ("lamP" /. fx6run) && FL6["lamC"] === ("lamC" /. fx6run)];
gd7 = Get[PROJ <> "/scripts/data/e7/e7-group-data.m"]; Cart7 = "Cart" /. gd7;
fx7 = Get[PROJ <> "/work/eki/data/e7lg-fix.m"];
FL7 = fixedLocus[Cart7];
chk["E7: the same derivation reproduces pts, lamP, lamC of work/eki/data/e7lg-fix.m (E7 Iritani stage-3 data)",
  FL7["pts"] === ("pts" /. fx7) && FL7["lamP"] === ("lamP" /. fx7) && FL7["lamC"] === ("lamC" /. fx7)];

(* ============================== S0b  regression of the generic Part K code on E6 ============================== *)
section["S0b  the generic Part K code (eki, T = 6) against the E6 run (e6i): fixed data, framings, predicted A^{-1}"];
fx6gen = Get[PROJ <> "/work/eki/data/e6lg-fix.m"];
fr6run = Get[PROJ <> "/work/e6i/data/e6lg-frame.m"]; fr6gen = Get[PROJ <> "/work/eki/data/e6lg-frame.m"];
k26gen = Get[PROJ <> "/work/eki/data/e6lg-k2.m"]; ap6 = Get[PROJ <> "/work/e6i/data/e6lg-apred2.m"];
zeroQ[e_] := TrueQ[Simplify[e] === 0];
chk["E6: lamP, lamC, etaZ of the generic run equal those of the E6 run", ("lamP" /. fx6gen) === ("lamP" /. fx6run) &&
   ("lamC" /. fx6gen) === ("lamC" /. fx6run) && Simplify[("etaZ" /. fx6gen) - ("etaZ" /. fx6run)] === ConstantArray[0, {7, 7}]];
chk["E6: GammaZ and chZ of the generic run equal those of the E6 run, entry by entry (symbolic in nu, z)",
  AllTrue[Flatten[("GammaZ" /. fr6gen) - ("GammaZ" /. fr6run)], zeroQ] && AllTrue[Flatten[("chZ" /. fr6gen) - ("chZ" /. fr6run)], zeroQ]];
chk["E6: the generic K2 closed form (LP, LW, LR) equals the E6 run's prediction in labelling A",
  Expand[("LP" /. k26gen) - ("A" /. ("LP" /. ap6))] === ConstantArray[0, Dimensions["LP" /. k26gen]] &&
   Expand[("LW" /. k26gen) - ("A" /. ("LW" /. ap6))] === ConstantArray[0, 7] && Expand[("LR" /. k26gen) - ("A" /. ("LR" /. ap6))] === ConstantArray[0, 7]];
ctrl["E6: the generic K2 closed form differs from the labelling-B prediction (so the comparison above is not vacuous)",
  Expand[("LP" /. k26gen) - ("B" /. ("LP" /. ap6))] =!= ConstantArray[0, Dimensions["LP" /. k26gen]]];
chk["E8: every conjugacy class of 2I is self-inverse (invClass = identity), so labellings A and B coincide", ("invClass" /. gd) === Range[9]];

(* ============================== S1  the Bryan-Gholampour product of type E8 ============================== *)
section["S1  the E8 quantum product (BG, eq:cres with |G| = 120) in flat coordinates; dictionary; Q = 0 eikonal; Jordan block of C"];
refl[i_, b_] := b - (Cart . b)[[i]] simple[[i]];
allRoots = FixedPoint[Union[#, Flatten[Table[refl[i, b], {i, rk}, {b, #}], 1]] &, simple];
posR = SortBy[Select[allRoots, Min[#] >= 0 &], {Total[#] &, Identity}];
chk["the reflection closure of the simple roots has 240 roots, 120 positive, all of norm 2, highest root = marks (2,4,6,5,4,3,2,3)",
  Length[allRoots] == 240 && Length[posR] == 120 && AllTrue[allRoots, pr[#, #] == 2 &] && Last[SortBy[posR, Total]] === marks];
Print["  (diagnostic) Length[posRootsGD] = ", Length[posRootsGD], ", Length[mBetaGD] = ", Length[mBetaGD], ", Head = ", Head[mBetaGD], ", first entries ", Take[mBetaGD, UpTo[6]],
  ", posRootsGD . marks first entries ", Take[posRootsGD . marks, UpTo[6]]];
chk["the positive roots equal posRoots of the group data (as sets)", Sort[posR] === Sort[posRootsGD]];
(* run 2 asserted min m_beta = 1 (as for E7); E8 has no node of mark 1, so the minimum is 2 (alpha_1, alpha_7); eq:E8cres states 1 <= m_beta <= 119 *)
chk["m_beta = beta . marks lies in [2, 119] (inside the range 1 <= m_beta <= 119 of eq:E8cres; 2 for alpha_1, alpha_7, 119 for the highest root), so Q^beta != 1 on the path", Min[posR . marks] == 2 && Max[posR . marks] == 119];
chk["mBeta of the group data equals beta . marks over posRoots of the group data (in its order)", (posRootsGD . marks) === mBetaGD];
chk["the path direction d is regular: <beta, d> >= 1 for all 120 positive roots, max <theta, d> = 42", Min[posR . dd] >= 1 && Max[posR . dd] == 42];
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
c0 = -nG Cart;
CmatTh[a_, th_, c0m_] := Module[{m = ConstantArray[0, {rk + 1, rk + 1}]},
   Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
   Do[m[[b + 1, 1]] = c0m[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, posR[[g]]] posR[[g, c]] th[[g]], {g, 120}], {c, rk}], {b, rk}]; m];
ThetaAt[Qv_] := Table[With[{x = Times @@ (Qv^g)}, (1 + x)/(1 - x)], {g, posR}];
SeedRandom[20261015];
qPts = Table[Table[RandomInteger[{1, 9}]/RandomInteger[{11, 29}] + I RandomInteger[{-5, 5}]/RandomInteger[{11, 29}], {rk}], {3}];
comm[Qv_, c0m_, thf_] := Module[{th = thf[Qv], ms}, ms = Table[CmatTh[a, th, c0m], {a, rk}];
   Count[Flatten[Table[ms[[a]] . ms[[b]] - ms[[b]] . ms[[a]], {a, rk}, {b, a + 1, rk}]], x_ /; x =!= 0]];
assoc = Table[comm[Qv, c0, ThetaAt], {Qv, qPts}];
Print["  nonzero commutator entries at the three random points: ", assoc, tm[]];
chk["associativity: [C_a(Q), C_b(Q)] = 0 exactly for all a < b at three random exact complex points Q (|Q_k| < 1)", assoc === {0, 0, 0}];
ctrl["with the sign of c^0 reversed the matrices do not commute", comm[qPts[[1]], -c0, ThetaAt] > 0];
ctrl["with Theta(Q) replaced by its first-order truncation 1 + 2Q the matrices do not commute (the check sees the instanton part)",
  comm[qPts[[1]], c0, Function[Qv, Table[1 + 2 Times @@ (Qv^g), {g, posR}]]] > 0];
ctrl["with |G| = 48 instead of 120 in c^0 the matrices do not commute", comm[qPts[[1]], -48 Cart, ThetaAt] > 0];
{Mmat, etaJK, cyc} = {"Mmat", "etaJK", "cyclotomic"} /. gd;
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
etaTw = etaJK[[2 ;;, 2 ;;]];
chk["the dictionary data have the expected shapes (Mmat 8 x 8, etaJK 9 x 9 with eta_00 = 1/120, cyclotomic of degree 32 = phi(120))",
  Dimensions[Mmat] == {8, 8} && Dimensions[etaJK] == {9, 9} && etaJK[[1, 1]] == 1/120 && Exponent[cyc, w] == 32];
MtEtaM = Map[redW, Transpose[Mmat] . etaTw . Mmat, {2}];
chk["E8 dictionary: M^T eta M = -C exactly over Q(zeta_120) (eta = the Chen-Ruan pairing on the eight twisted sectors), so c^0 = -120 C becomes C^0 = 120 eta (eq:E8cres)",
  MtEtaM === -Cart];
ctrl["with the pairing of the last sector doubled, M^T eta M differs from -C", Map[redW, Transpose[Mmat] . ReplacePart[etaTw, {8, 8} -> 2 etaTw[[8, 8]] + If[etaTw[[8, 8]] === 0, 1, 0]] . Mmat, {2}] =!= -Cart];
th0 = ConstantArray[1, 120]; Cm0 = Table[CmatTh[a, th0, c0], {a, rk}];
cc0T = Table[Sum[Kab[a, b, g] g[[c]], {g, posR}], {a, rk}, {b, rk}, {c, rk}];
cc0[a_, b_, c_] := cc0T[[a, b, c]];
dv = Array[dvar, rk];
eik = Flatten[Table[dv[[a]] dv[[b]] == c0[[a, b]] + Sum[cc0[a, b, c] dv[[c]], {c, rk}], {a, rk}, {b, a, rk}]];
solEik = TimeConstrained[Solve[eik, dv], 300, $Failed];
DynF = Join[Cart . # & /@ FL["lamP"], {Cart . FL["lamC"]}];
Print["  Q = 0 eikonal system (36 quadratic equations in 8 unknowns) solved", tm[]];
If[solEik === $Failed, chk["the Q = 0 eikonal system was solved within 300 s", False],
 Module[{sv = Sort[dv /. solEik]},
  Print["  its solutions (Dynkin labels, with the multiplicities reported by Solve): ", sv];
  chk["the Q = 0 eikonal system has exactly 8 DISTINCT solutions, the Dynkin labels C.lambda_F of the seven points and of C (the weights of the fixed locus re-derived from the BG product alone)",
   Union[sv] === Sort[DynF] && Length[Union[sv]] == 8];
  (* run 1 asserted "Solve reports C twice" (as for E7); for E8 Solve reports the solution of C three times (logs/e8-jz-a-1.log), so the
     multiplicity convention of Solve is not the scheme length.  The length is decided below exactly, from the regular representation. *)
  Print["  Solve's multiplicities: C ", Count[sv, DynF[[8]]], " times, the points ", Table[Count[sv, DynF[[F]]], {F, 7}], " (information only)"]]];
(* the quotient C[D]/(eikonal) is spanned by 1, D_1..D_8 (each quadratic monomial is linear by the equations); the commuting Q = 0
   multiplication matrices give a 9-dimensional module, so the algebra has dimension 9 = dim H(Z) and its local lengths are the
   multiplicities of the joint eigenvalues of the K_j(0) = sum_a (C^-1)_ja C_a(0) *)
commQ0 = Count[Flatten[Table[Cm0[[a]] . Cm0[[b]] - Cm0[[b]] . Cm0[[a]], {a, rk}, {b, a + 1, rk}]], x_ /; x =!= 0];
chk["at Q = 0 the multiplication matrices C_a(0) commute exactly (so the Q = 0 algebra acts on H(Z), dimension 9)", commQ0 === 0];
rGen = 31^Range[0, 7];   (* run 2 used (3,1,4,1,5,9,2,6), not generic: E2&E1 and E4&E5 had the same eigenvalue; base 31 > 2 max|lambda_F - lambda_F'| separates all eight *)
Kgen = Sum[rGen[[j]] Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
cpG = Factor[CharacteristicPolynomial[Kgen, xx]];
mults = Table[Module[{ev = Total[rGen (Cinv . DynF[[F]])]}, {Exponent[cpG /. xx -> xx + ev, xx, Min] , ev}], {F, 8}];
rkC = MatrixRank[Kgen - Total[rGen (Cinv . DynF[[8]])] IdentityMatrix[nc]];
Print["  generic K = sum_j r_j K_j(0), r = ", rGen, ": eigenvalues <lambda_F, r> with algebraic multiplicities ", mults, "; rank(K - ev_C) = ", rkC];
chk["the Q = 0 algebra has length 9 = 7 x 1 + 2: for a generic K = sum r_j K_j(0) the eigenvalue of each point is simple, that of C has algebraic multiplicity 2 and geometric multiplicity 1 (rank 8: a Jordan block; C non-reduced)",
  mults[[All, 1]] === {1, 1, 1, 1, 1, 1, 1, 2} && DuplicateFreeQ[mults[[All, 2]]] && rkC == 8 && Exponent[cpG, xx] == 9];
DC = Cart . FL["lamC"];
jord[Dv_] := AllTrue[Flatten[Table[Sum[cc0[a, b, c] Cart[[3, c]], {c, rk}] - (Cart[[3, a]] Dv[[b]] + Cart[[3, b]] Dv[[a]]), {a, rk}, {b, a, rk}]], # == 0 &];
chk["the Jordan identity of C: sum_c c^c_ab(0) C_3c = C_3a D_C,b + C_3b D_C,a for all a <= b (so -x_3 kappa_C solves the Q = 0 system)", jord[DC]];
ctrl["the Jordan identity fails with the Dynkin labels of p1 in place of those of C", ! jord[DynF[[2]]]];
W0 = Transpose[Join[Table[Prepend[DynF[[F]], 1], {F, np}], {Prepend[DC, 1], Prepend[-Cart[[3]], 0]}]];
chk["the leading basis W0 (columns (1, D_F) for the seven points and 1_C, (0, -C_3.) for omega') is invertible", Det[W0] != 0];
Kj0 = Table[Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
lamAll = Join[FL["lamP"], {FL["lamC"], FL["lamC"]}];
blockOK = Table[Inverse[W0] . Kj0[[j]] . W0 === DiagonalMatrix[lamAll[[All, j]]] - KroneckerDelta[j, 3] ReplacePart[ConstantArray[0, {nc, nc}], {8, 9} -> 1], {j, rk}];
chk["block form: W0^-1 K_j(0) W0 = diag((lambda_F)_j) + N_j with N_j = -delta_{j3} E_{1C,omega'} for j = 1..8 (K_j = sum_a (C^-1)_ja C_a)", AllTrue[blockOK, TrueQ]];
ctrl["the block form fails if omega' is taken as (0, +C_3.)", Module[{W1 = W0}, W1[[All, 9]] = Prepend[Cart[[3]], 0];
   ! AllTrue[Table[Inverse[W1] . Kj0[[j]] . W1 === DiagonalMatrix[lamAll[[All, j]]] - KroneckerDelta[j, 3] ReplacePart[ConstantArray[0, {nc, nc}], {8, 9} -> 1], {j, rk}], TrueQ]]];
Print["  det W0 = ", Det[W0]];

(* ============================== S2  leading terms, levels, framings, A^{-1}_pred columns ============================== *)
section["S2  the leading terms J_e, levels and phases along X(t), framings and the columns of A^{-1}_pred"];
yv = Array[yvar, rk]; xs = Cart . yv;
kap[l_] := Exp[(l . xs)/zs];
Jlead = Join[Table[zs kap[FL["lamP"][[p]]], {p, np}], {zs kap[FL["lamC"]], -xs[[3]] kap[FL["lamC"]]}];
qdeRes[J_, lam_] := Table[Simplify[(zs D[J, yv[[a]], yv[[b]]] - c0[[a, b]] J/zs - Sum[cc0[a, b, c] D[J, yv[[c]]], {c, rk}])/kap[lam]], {a, rk}, {b, a, rk}];
resLead = Table[qdeRes[Jlead[[e]], lamAll[[e]]], {e, nc}];
chk["the nine leading terms z kappa_p (seven points), z kappa_C, -x_3 kappa_C solve the Q = 0 QDE z d_a d_b J = c0_ab J/z + sum_c c^c_ab(0) d_c J exactly (36 pairs each)",
  AllTrue[Flatten[resLead], # === 0 &]];
ctrl["-x_3^2 kappa_C does not solve the Q = 0 QDE", ! AllTrue[Flatten[qdeRes[-xs[[3]]^2 kap[FL["lamC"]], FL["lamC"]]], # === 0 &]];
ctrl["z kappa with lambda_p1 + 2 alpha_1 does not solve the Q = 0 QDE", ! AllTrue[Flatten[qdeRes[zs kap[FL["lamP"][[2]] + 2 simple[[1]]], FL["lamP"][[2]] + 2 simple[[1]]]], # === 0 &]];
varpi = lamAll/2; om3 = Cinv[[3]];
levels = varpi . dd; phases = -(2 Pi/nG) varpi . marks;
colNames = Join[("pts" /. fx)[[All, 1]], {"1_C", "omega_C"}];
Print["  columns ", colNames];
Print["  levels <varpi_e, d>: ", levels, ";  phases varpi_e . xi / (i pi): ", phases/Pi];
Print["  varpi_e - omega_3 (root coordinates): ", Table[colNames[[e]] -> varpi[[e]] - om3, {e, nc}]];
chk["levels = (200, 204, 201, 203, 206, 210, 202, 199, 199): pairwise distinct for the seven points, all above the level 199 of C",
  levels === {200, 204, 201, 203, 206, 210, 202, 199, 199} && DuplicateFreeQ[levels[[1 ;; np]]] && Min[levels[[1 ;; np]]] > 199];
chk["the varpi_e - omega_3 are a2, 2a1 + a2, a4, a4 + 2a5, a4 + 2a5 + 3a6, a4 + 2a5 + 3a6 + 4a7, a8, 0, 0",
  (varpi - ConstantArray[om3, nc]) === {simple[[2]], 2 simple[[1]] + simple[[2]], simple[[4]], simple[[4]] + 2 simple[[5]],
     simple[[4]] + 2 simple[[5]] + 3 simple[[6]], simple[[4]] + 2 simple[[5]] + 3 simple[[6]] + 4 simple[[7]], simple[[8]], 0 simple[[1]], 0 simple[[1]]}];
chk["the levels sum (C counted twice) to <2 rho, d> = 1824", Total[levels] == 2 Total[Cinv] . dd == 1824];
chk["the phases (units of pi): C -113/12; E2&E1 -569/60, p1 -191/20, E4&E5 -19/2, E5&E6 -289/30, E6&E7 -587/60, p7 -119/12, p8 -142/15",
  phases/Pi === {-569/60, -191/20, -19/2, -289/30, -587/60, -119/12, -142/15, -113/12, -113/12}];
(* agreement with the stage-0 skeleton (corner order C-, C+, E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8) *)
skC = skel["corners"]; skNames = #["corner"] & /@ skC;
skIdx = Join[Table[First[Flatten[Position[skNames, colNames[[e]]]]], {e, np}], {1, 2}];
chk["stage-0 skeleton (e8-corners-skeleton.m): for every column the corner of the same name (C-, C+ for 1_C, omega_C) has the same varpi, level and phase",
  Table[skC[[skIdx[[e]]]]["varpi"], {e, nc}] === varpi && Table[skC[[skIdx[[e]]]]["level"], {e, nc}] === levels &&
   Table[skC[[skIdx[[e]]]]["phaseOverPi"], {e, nc}] === phases/Pi && skel["levelsRecommended"] === Join[{199, 199}, levels[[1 ;; np]]]];
ctrl["the skeleton comparison detects a wrong direction (E7-style levels)", skel["levelsE7style"] =!= Join[{199, 199}, levels[[1 ;; np]]]];
xPath = dd tt - 2 Pi I marks/nG;
chk["along X(t) = xi + t d: <varpi_e, X(t)> = L_e t + i phi_e exactly, and x_3(t) = t - i pi/10",
  Simplify[varpi . xPath - (levels tt + I phases)] === ConstantArray[0, nc] && Simplify[xPath[[3]] - (tt - I Pi/10)] === 0];
JleadPath = Join[Table[(2/hh) Exp[hh (levels[[e]] tt + I phases[[e]])], {e, np + 1}], {-(tt - I Pi/10) Exp[hh (levels[[nc]] tt + I phases[[nc]])]}];
chk["the leading terms along the path, with z = 2/h: z e^{h(L_e t + i phi_e)} (points, 1_C) and -(t - i pi/10) e^{h(199 t + i phi_C)} (omega_C), agree with J_e(X(t))",
  Simplify[(Jlead /. zs -> 2/hh /. Thread[yv -> Cinv . xPath]) - JleadPath] === ConstantArray[0, nc]];
wts = FL["pts"][[All, 3]];
myGZ = DiagonalMatrix[Join[Table[Gamma[1 + w[[1]] nu/z] Gamma[1 + w[[2]] nu/z], {w, wts}], {Gamma[1 + 2 nu/z], Gamma[1 + 2 nu/z]}]];
myGZ[[np + 2, np + 1]] = -(2/z) HarmonicNumber[2 nu/z] Gamma[1 + 2 nu/z];
qn = Exp[2 Pi I nu/z];
mychZ = Table[Which[k == rk + 1, If[c == np + 2, 0, 1], c <= np, qn^(-FL["lamP"][[c, k]]), c == np + 1, qn^(-FL["lamC"][[k]]),
     True, (2 Pi I/z) KroneckerDelta[k, 3] qn^(-FL["lamC"][[k]])], {c, rk + 1}, {k, rk + 1}];
myEta = DiagonalMatrix[Join[1/(nu^2 w1w2), {0, 0}]]; myEta[[np + 1, np + 1]] = 1/(2 nu^2); myEta[[np + 1, np + 2]] = myEta[[np + 2, np + 1]] = 1/(2 nu);
chk["e8lg-frame.m: GammaZ = diag(Gamma(1 + a1 nu/z) Gamma(1 + a2 nu/z)), C block Gamma(1+h)(1, 0; -(2/z) H_h, 1) (eq:E6IGammaZ with the E8 data)",
  Dimensions["GammaZ" /. fr] == {nc, nc} && AllTrue[Flatten[myGZ - ("GammaZ" /. fr)], zeroQ]];
chk["e8lg-frame.m: chZ = q^{-(lambda_p)_k}, q^{-(lambda_C)_k}, (2 pi i/z) delta_k3 q^{-60}, column O_Z = (1,..,1,1,0) (eq:E6IchZ with the E8 data)",
  Dimensions["chZ" /. fr] == {nc, nc} && AllTrue[Flatten[PowerExpand[mychZ - ("chZ" /. fr)]], zeroQ]];
chk["e8lg-frame.m and e8lg-fix.m: etaZ = diag(1/(w1 w2 nu^2)), (1/(2 nu^2), 1/(2 nu); 1/(2 nu), 0) on (1_C, omega_C)",
  Simplify[myEta - ("etaZ" /. fr)] === ConstantArray[0, {nc, nc}] && Simplify[myEta - ("etaZ" /. fx)] === ConstantArray[0, {nc, nc}]];
ctrl["with the omega_C row of chZ without the factor 2 pi i/z the rebuilt chZ differs from the file",
  ! AllTrue[Flatten[PowerExpand[ReplacePart[mychZ, {nc, 3} -> qn^(-60)] - ("chZ" /. fr)]], zeroQ]];
chk["e8lg-k2.m: the columns are (P_1..P_7, 1_C, omega_C) with ptNames and wts equal to the points and weights of e8lg-fix.m; nine rays",
  ("ptNames" /. k2) === ("pts" /. fx)[[All, 1]] && ("wts" /. k2) === ("pts" /. fx)[[All, 3]] && Length["rays" /. k2] == 9];
AC = "AinvClosed" /. k2; LP = "LP" /. k2; LW = "LW" /. k2; LR = "LR" /. k2;
Gp[w_] := Gamma[-w[[1]] hh/2] Gamma[-w[[2]] hh/2]/Gamma[-hh];
colOK = Table[AllTrue[Join[Table[Simplify[AC[[k, p]] - LP[[p, k]] Gp[wts[[p]]]/zz] === 0, {p, np}],
      {Simplify[AC[[k, np + 1]] - (2 LW[[k]] HarmonicNumber[-1 - hh] + Pi LR[[k]])/zz] === 0, Simplify[AC[[k, nc]] - LW[[k]]] === 0}], TrueQ], {k, 9}];
chk["e8lg-k2.m: A^{-1}_{k,p} = LP[[p,k]] G_p/z with G_p = Gamma(-a1 h/2) Gamma(-a2 h/2)/Gamma(-h); A_{k,1C} = (2 LW_k H_{-1-h} + pi LR_k)/z; A_{k,omega} = LW_k (all 9 rays)",
  Dimensions[AC] == {9, nc} && AllTrue[colOK, TrueQ]];
ctrl["the column check detects the 1_C column read without the pi LR term (ray {30, 35} has LR = 2 i q^50)",
  ! TrueQ[Simplify[AC[[7, np + 1]] - (2 LW[[7]] HarmonicNumber[-1 - hh])/zz] === 0]];
Print["  G_p by column: ", Table[colNames[[p]] -> Gp[wts[[p]]], {p, np}]];
chk["the Gamma factors: G(h)G(-2h)/G(-h) for E2&E1, E4&E5, p8 ((-2,4)); G(2h)G(-3h)/G(-h) for p1, E5&E6 ((-4,6)); G(3h)G(-4h)/G(-h) for E6&E7 ((-6,8)); G(4h)G(-5h)/G(-h) for p7 ((-8,10))",
  Table[Gp[wts[[p]]], {p, np}] === {Gamma[hh] Gamma[-2 hh], Gamma[2 hh] Gamma[-3 hh], Gamma[hh] Gamma[-2 hh], Gamma[2 hh] Gamma[-3 hh], Gamma[3 hh] Gamma[-4 hh], Gamma[4 hh] Gamma[-5 hh], Gamma[hh] Gamma[-2 hh]}/Gamma[-hh]];

(* ============================== S3  the resonance set ============================== *)
section["S3  the resonance set P_J and the poles of the A^{-1}_pred columns in Re h < 0"];
comps = Join[("pts" /. fx)[[All, 1]], {"C"}];
lam8 = Join[FL["lamP"], {FL["lamC"]}]; u8 = lam8/2 - ConstantArray[om3, 8]; lev8 = (lam8/2) . dd;
nonneg = Select[Flatten[Table[If[F != Fp, {F, Fp, (lam8[[F]] - lam8[[Fp]])/2}, Nothing], {F, 8}, {Fp, 8}], 1], Min[#[[3]]] >= 0 && Max[#[[3]]] > 0 &];
Print["  the ordered pairs (F, F') with (lambda_F - lambda_F')/2 in N^8 \\ 0: ", Table[{comps[[x[[1]]]], comps[[x[[2]]]], x[[3]], GCD @@ x[[3]]}, {x, nonneg}]];
gens = Union[Table[GCD @@ x[[3]], {x, nonneg}]];
chk["exactly 14 ordered pairs have (lambda_F - lambda_F')/2 in N^8 \\ 0: from C to the seven points, p1 over E2&E1 (2 a1), and the six pairs of the quintic arm (2a5, 2a5+3a6, 2a5+3a6+4a7, 3a6, 3a6+4a7, 4a7); the gcds are 1 (x10), 2 (x2), 3 (x1), 4 (x1)",
  Length[nonneg] == 14 && Sort[Table[GCD @@ x[[3]], {x, nonneg}]] === {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 3, 4}];
PJin[x_] := x != 0 && AnyTrue[nonneg, Module[{v = #[[3]]}, AllTrue[x v, IntegerQ] && (Min[x v] >= 0 && Max[x v] > 0 || Max[x v] <= 0 && Min[x v] < 0)] &];
gridH = Range[-3, 3, 1/60];
PJgrid = Select[gridH, PJin];
chk["P_J = (Z/3 union Z/4) \\ {0} (tested exactly on the grid (1/60)Z in [-3, 3]); real; min |h| = 1/4; P_J in Re h < 0 = (Z/3 union Z/4)_{<0}",
  PJgrid === Select[gridH, # != 0 && (IntegerQ[3 #] || IntegerQ[4 #]) &] && gens === {1, 2, 3, 4} && Min[Abs[PJgrid]] == 1/4];
ctrl["P_J is not (Z/2 union Z/3) \\ {0} (the E7 set): -1/4 lies in the E8 P_J", PJin[-1/4] && ! (IntegerQ[2 (-1/4)] || IntegerQ[3 (-1/4)])];
lowerOf = Table[Module[{cand = Select[Range[8], # != p && Min[u8[[p]] - u8[[#]]] >= 0 && Max[u8[[p]] - u8[[#]]] > 0 &]}, Last[SortBy[cand, lev8[[#]] &]]], {p, np}];
Print["  lower neighbours: ", Table[comps[[p]] -> comps[[lowerOf[[p]]]], {p, np}], ";  differences ", Table[u8[[p]] - u8[[lowerOf[[p]]]], {p, np}]];
resPts[p_, hmin_] := Module[{v = u8[[p]] - u8[[lowerOf[[p]]]], g}, g = GCD @@ v; Table[-k/g, {k, 1, Floor[-hmin g]}]];
gammaPoles[w_, hmin_] := Sort[Select[Union[Table[-2 n/(-w[[1]]), {n, 1, Ceiling[-hmin (-w[[1]])/2]}]], # >= hmin &]];
okPoles = Table[Sort[resPts[p, -3]] === gammaPoles[wts[[p]], -3] && SubsetQ[PJgrid, gammaPoles[wts[[p]], -3]], {p, np}];
Print["  poles of G_p in [-3, 0): ", Table[comps[[p]] -> gammaPoles[wts[[p]], -3], {p, np}]];
chk["for every point column, the poles of G_p in [-3, 0) (from Gamma(-a1 h/2); Gamma(-a2 h/2) and 1/Gamma(-h) have none there) are exactly the resonance points h (varpi_p - varpi_lower) in -N^8 \\ 0, and lie in P_J",
  AllTrue[okPoles, TrueQ] && AllTrue[wts, #[[1]] < 0 && #[[2]] > 0 &]];
chk["lower neighbours: E2&E1 -> C, p1 -> E2&E1, E4&E5 -> C, E5&E6 -> E4&E5, E6&E7 -> E5&E6, p7 -> E6&E7, p8 -> C",
  comps[[lowerOf]] === {"C", "E2&E1", "C", "E4&E5", "E5&E6", "E6&E7", "C"}];
chk["the 1_C column's H_{-1-h} = psi(-h) + gamma has no pole in Re h < 0, the omega_C column none at all: A^{-1}_pred is holomorphic on Omega = {Re h < 0} \\ P_J",
  TrueQ[FullSimplify[HarmonicNumber[-1 - hh] == EulerGamma + PolyGamma[0, -hh]]] &&
   AllTrue[{-1/3, -1/4, -7/5, -5/2}, TrueQ[FullSimplify[HarmonicNumber[-1 - #] == EulerGamma + PolyGamma[0, -#]]] &]];
ctrl["a Gamma(5h) factor would have the pole -1/5, which is not in P_J", ! PJin[-1/5]];
ctrl["with the p7 weights (-8, 10) replaced by (-6, 8) the p7 column's poles no longer match its resonance points", Sort[resPts[6, -3]] =!= gammaPoles[{-6, 8}, -3]];
colRes = Table[Module[{F = If[e <= np, e, 8]}, Select[Range[-3, 3, 1/12], # != 0 && AnyTrue[Range[8], Function[Fp, Fp != F && Module[{v = (lam8[[F]] - lam8[[Fp]])/2}, AllTrue[# v, IntegerQ] && Min[# v] >= 0 && Max[# v] > 0]]] &]], {e, nc}];
Print["  column-wise resonance points in [-3, 3] on (1/12)Z: ", Table[colNames[[e]] -> colRes[[e]], {e, nc}]];
(* level differences (for the path majorant of e8-jz-c) *)
dLev = Union[Flatten[Table[lev8[[F]] - lev8[[Fp]], {F, 8}, {Fp, 8}]]];
Print["  level differences L_F - L_F' over all pairs of fixed components: ", dLev, ";  spread ", Max[lev8] - Min[lev8]];
chk["the level spread of the eight fixed components is 11 (210 - 199; recorded for the path majorant of e8-jz-c)", Max[lev8] - Min[lev8] == 11];

If[! DirectoryQ[outDir], CreateDirectory[outDir]];
Put[<|"colNames" -> colNames, "comps" -> comps, "pts" -> ("pts" /. fx), "lamAll" -> lamAll, "varpi" -> varpi, "varpiMinusOmega3" -> varpi - ConstantArray[om3, nc],
   "levels" -> levels, "phasesOverPi" -> phases/Pi, "Dynkin" -> Join[DynF, {DC}], "W0" -> W0, "posRoots" -> posR, "nonnegPairs" -> nonneg,
   "lowerOf" -> lowerOf, "Gp" -> Table[Gp[wts[[p]]], {p, np}], "colRes" -> colRes, "JleadPath" -> JleadPath, "levelDiffs" -> dLev, "dd" -> dd,
   "note" -> "e8-jz-a.wls output (agent p3, lr8): symbols hh (= hbar = h), tt (= t); JleadPath = the leading terms along X(t) with z = 2/hh; W0 = leading basis (columns (1, D_F) for P_1..P_7, 1_C and (0, -C_3.) for omega')"|>,
  FileNameJoin[{outDir, "e8-jz-a.m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
