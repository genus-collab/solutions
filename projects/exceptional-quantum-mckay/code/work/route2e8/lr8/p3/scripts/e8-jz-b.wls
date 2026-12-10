(* e8-jz-b.wls -- agent p3 (E8 large radius, workflow lr8), 15 Oct 2026.  Port of work/route2e7/lr7/p3/e7-jz-b.wls to E8.
   The instanton corrections of the E8 J^Z, column by column, EXACTLY.
   Setting (nu = 1, h = 2/z): X = sum_l y_l alpha_l, x_k = <alpha_k, X>, Q_k = e^{-x_k}, Q^b = e^{-<b, X>}; the QDE of Z (Bryan-Gholampour,
   eq:cres / eq:E8cres, |G| = 120) z d_a d_b Phi = c0_ab Phi/z + sum_c c^c_ab(Q) d_c Phi, c0 = -120 C, c^c_ab = sum_{g>0} <a_a,g><a_b,g> g_c Theta(Q^g).
   The column of a fixed component F is  Phi_F = e^{<lambda_F, X>/z} sum_b Q^b (A_b + B_b x_3),  b in N^8, with
      points and 1_C: A_0 = z, B_0 = 0  (J^Z_e = z kappa_e (1 + delta_e), [Q^b] delta_e = A_b/z);
      omega_C:        A_0 = 0, B_0 = -1 (J^Z_omega = -x_3 kappa_C (1 + delta_C) + z kappa_C delta'_C: B_b = -[Q^b] delta_C, A_b = z [Q^b] delta'_C).
   The coefficient of e^{<lambda/z - b, X>} gives, for each of the 36 pairs a <= b (w = lambda h/2 - b, w' = lambda h/2 - (b - m g)):
      L(w) A_b + D(w) B_b = sum_{g>0, m>=1} 2 K(g) [<g, w'> A_{b-mg} + <g, a_3> B_{b-mg}],   L(w) B_b = sum 2 K(g) <g, w'> B_{b-mg},
      L_ab(w) = z <a_a,w><a_b,w> + 120 C_ab/z - sum_g K_ab(g) <g,w>,  D_ab(w) = z (<a_a,w> C_3b + <a_b,w> C_3a) - sum_g K_ab(g) <g,a_3>.
   B1 base case; B2 recursion through path degree b.dd <= nMax (d = (2,1,1,2,1,1,1,3)), EXACT rational functions of h, all 36 pair equations
   hold identically (one solves, 35 check); control: the opposite quantum sign fails.  B3 poles = column resonance points; O(h^2) at h = 0.
   B4 the support rule of virtual localisation (proved by hand) and the refined rule for delta_C; controls.  B5 first instanton orders n_e
   along the path and exact leading coefficients; B5b degree-one coefficients against virtual-localisation formulas derived by hand.
   B6 a second implementation (the matrix recursion of the proof) at two exact h, |b| <= 2.  B7 the QDE residual of the truncated series by
   direct differentiation at an exact h through path degree min(4, nMax) (graded truncated products).
   Arguments: [nMax] (default 4).  Writes data/e8-jz-b.m.  PASS/FAIL per check, controls that must fail, exit 1 on any failure. *)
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
args = Rest[$ScriptCommandLine]; nMax = If[Length[args] >= 1, ToExpression[args[[1]]], 4];
Print["e8-jz-b.wls   ", DateString[], "   nMax = ", nMax];

gd = Get[PROJ <> "/scripts/data/e8/e8-group-data.m"]; {Cart, marks} = {"Cart", "marks"} /. gd;
fx = Get[PROJ <> "/work/eki/data/e8lg-fix.m"]; {lamP, lamC, pts} = {"lamP", "lamC", "pts"} /. fx;
rk = 8; nG = 120; dd = {2, 1, 1, 2, 1, 1, 1, 3}; simple = IdentityMatrix[rk]; np = 7; nc = 9; npr = 36;
pr[u_, v_] := u . Cart . v;
refl[i_, b_] := b - (Cart . b)[[i]] simple[[i]];
posR = SortBy[Select[FixedPoint[Union[#, Flatten[Table[refl[i, b], {i, rk}, {b, #}], 1]] &, simple], Min[#] >= 0 &], {Total[#] &, Identity}];
chk["120 positive roots of E8 (reflection closure)", Length[posR] == 120];
pairs = Flatten[Table[{a, b}, {a, rk}, {b, a, rk}], 1];
chk["36 pairs a <= b", Length[pairs] == npr];
KP = Association[Table[g -> Table[(Cart . g)[[p[[1]]]] (Cart . g)[[p[[2]]]], {p, pairs}], {g, posR}]];
Cpair = Table[Cart[[p[[1]], p[[2]]]], {p, pairs}];
C3A = Table[Cart[[3, p[[2]]]], {p, pairs}]; C3B = Table[Cart[[3, p[[1]]]], {p, pairs}];
Kb3 = Sum[KP[g] pr[g, simple[[3]]], {g, posR}];
bList[n_] := SortBy[Select[Tuples[Table[Range[0, Floor[n/dd[[k]]]], {k, rk}]], # . dd <= n &], {# . dd &, Identity}];
colNames = Join[pts[[All, 1]], {"1_C", "omega_C"}];
colLam = Join[lamP, {lamC, lamC}];
lam8 = Join[lamP, {lamC}];
colF = {1, 2, 3, 4, 5, 6, 7, 8, 8};
types = Join[Table[{lamP[[p]], 2/hh, 0}, {p, np}], {{lamC, 2/hh, 0}, {lamC, 0, -1}}];
stepB[lam_, b_, A_, B_, hv_, qs_] := Module[{z = 2/hv, w, aw, Lv, Dv, rA = ConstantArray[0, npr], rB = ConstantArray[0, npr], bp, m, k, Ab, Bb, wp},
   w = lam hv/2 - b; aw = Cart . w;
   Lv = Together[z aw[[pairs[[All, 1]]]] aw[[pairs[[All, 2]]]] + nG Cpair/z - Sum[KP[g] pr[g, w], {g, posR}]];
   Dv = Together[z (aw[[pairs[[All, 1]]]] C3A + aw[[pairs[[All, 2]]]] C3B) - Kb3];
   Do[m = 1; bp = b - g;
    While[Min[bp] >= 0, wp = lam hv/2 - bp;
     rA += 2 qs KP[g] (pr[g, wp] A[bp] + pr[g, simple[[3]]] B[bp]); rB += 2 qs KP[g] pr[g, wp] B[bp]; m++; bp = b - m g], {g, posR}];
   rA = Together[rA]; rB = Together[rB];
   k = SelectFirst[Range[npr], Lv[[#]] =!= 0 &];
   Bb = Together[rB[[k]]/Lv[[k]]]; Ab = Together[(rA[[k]] - Dv[[k]] Bb)/Lv[[k]]];
   {Ab, Bb, Count[Together[Join[Lv Ab + Dv Bb - rA, Lv Bb - rB]], x_ /; x =!= 0], k}];
runCol[{lam_, A0_, B0_}, n_, hv_, qs_] := Module[{A = <||>, B = <||>, bad = 0, r},
   A[ConstantArray[0, rk]] = A0 /. hh -> hv; B[ConstantArray[0, rk]] = B0;
   Do[If[b . dd > 0, r = stepB[lam, b, A, B, hv, qs]; A[b] = r[[1]]; B[b] = r[[2]]; bad += r[[3]]], {b, bList[n]}];
   <|"A" -> A, "B" -> B, "bad" -> bad|>];

(* ============================== B1  base case ============================== *)
section["B1  the base case b = 0 for the nine columns (eikonal and Jordan identity)"];
base = Table[Module[{lam = types[[e, 1]], A0 = types[[e, 2]], B0 = types[[e, 3]], w, aw, Lv, Dv},
    w = lam hh/2; aw = Cart . w;
    Lv = Together[(2/hh) aw[[pairs[[All, 1]]]] aw[[pairs[[All, 2]]]] + nG Cpair hh/2 - Sum[KP[g] pr[g, w], {g, posR}]];
    Dv = Together[(2/hh) (aw[[pairs[[All, 1]]]] C3A + aw[[pairs[[All, 2]]]] C3B) - Kb3];
    Count[Together[Join[Lv A0 + Dv B0, Lv B0]], x_ /; x =!= 0]], {e, nc}];
chk["at b = 0 the 36 pair equations (both parts) hold identically in h for all nine columns", base === ConstantArray[0, nc]];
ctrl["with lambda_p1 replaced by lambda_p1 + 2 alpha_1 the base case fails", Module[{lam = lamP[[2]] + 2 simple[[1]], w, aw, Lv},
   w = lam hh/2; aw = Cart . w; Lv = Together[(2/hh) aw[[pairs[[All, 1]]]] aw[[pairs[[All, 2]]]] + nG Cpair hh/2 - Sum[KP[g] pr[g, w], {g, posR}]];
   Count[Together[Lv (2/hh)], x_ /; x =!= 0] > 0]];

(* ============================== B2  the recursion ============================== *)
section["B2  the recursion through path degree " <> ToString[nMax] <> ", exact rational functions of h (" <> ToString[Length[bList[nMax]]] <> " multi-indices)"];
sols = Table[Module[{s = runCol[types[[e]], nMax, hh, 1]}, Print["  column ", colNames[[e]], ": inconsistent pair equations ", s["bad"], tm[]]; s], {e, nc}];
chk["all 36 pair equations hold identically in h for every multi-index with b.dd <= " <> ToString[nMax] <> ", all nine columns (one solves, the others check)",
  AllTrue[sols, #["bad"] == 0 &]];
(* runs 1-2 used the column p1 to degree 2 (as E7): along d = (2,1,1,2,1,1,1,3) the only nonzero p1 coefficient of degree <= 2 is that of
   Q_1, a first-order term, which merely changes sign, so that control could not fail; the column E2&E1 has second-order terms at degree 2
   (e.g. Q_2 Q_3), where the two orders mix *)
negS = runCol[types[[1]], 2, hh, -1];
ctrl["with the opposite sign of the quantum corrections some pair equation fails identically (column E2&E1, degree <= 2)", negS["bad"] > 0];
chk["the omega_C column's B-part is -1/z times the 1_C column's A-part (both are -[Q^b] delta_C)",
  AllTrue[bList[nMax], Together[sols[[9]]["B"][#] + sols[[8]]["A"][#] hh/2] === 0 &]];
chk["the point and 1_C columns have no x_3-part (B_b = 0)", AllTrue[Flatten[Table[sols[[e]]["B"] /@ bList[nMax], {e, 8}]], # === 0 &]];
coefD[e_, b_] := Which[e <= 8, Together[sols[[e]]["A"][b] hh/2], True, {Together[-sols[[9]]["B"][b]], Together[sols[[9]]["A"][b] hh/2]}];
nz[e_, b_] := If[e <= 8, coefD[e, b] =!= 0, coefD[e, b] =!= {0, 0}];
bNZ = Rest[bList[nMax]];

(* ============================== B3  poles and the order at h = 0 ============================== *)
section["B3  the poles of the coefficients, and their order at h = 0"];
colRes[F_, r_] := r != 0 && AnyTrue[Range[8], Function[Fp, Fp != F && Module[{v = r (lam8[[F]] - lam8[[Fp]])/2}, AllTrue[v, IntegerQ] && Min[v] >= 0 && Max[v] > 0]]];
polesOf[c_] := Module[{den = Denominator[Together[c]], fac}, fac = FactorList[den][[2 ;;, 1]];
   Join @@ Table[If[Exponent[f, hh] == 1, {-Coefficient[f, hh, 0]/Coefficient[f, hh, 1]}, If[FreeQ[f, hh], {}, {"nonlinear factor " <> ts[f]}]], {f, fac}]];
poleTab = Table[Union[Flatten[Table[polesOf /@ Flatten[{coefD[e, b]}], {b, bNZ}]]], {e, nc}];
Do[Print["  column ", colNames[[e]], ": poles of the coefficients [Q^b] delta (b.dd <= ", nMax, "): ", poleTab[[e]]], {e, nc}];
chk["every pole of every coefficient is a rational number r != 0 with r (lambda_F - lambda_F')/2 in N^8 \\ 0 for some other fixed component F' (the column's own resonance points; in particular in P_J), and h = 0 is not a pole",
  AllTrue[Range[nc], Function[e, AllTrue[poleTab[[e]], NumericQ[#] && colRes[colF[[e]], #] &]]]];
(* runs 1-2 had the signs of these two controls wrong: the column of F has the pole h when h (lambda_F - lambda_F')/2 is in N^8 \ 0, so
   a component F' ABOVE F on its arm gives negative poles of the column F *)
ctrl["the pole test is sharper than membership in (Z/4) \\ {0}: the E5&E6 column has the pole -1/3 (resonance with E6&E7 above it, -3 alpha_6), which is not in Z/4", MemberQ[poleTab[[4]], -1/3] && ! IntegerQ[4 (-1/3)]];
ctrl["the pole test sees the A4 resonance: the E6&E7 column has the pole -1/4 (resonance with p7 above it, -4 alpha_7) and the p7 column the pole +1/4; neither is in Z/3", MemberQ[poleTab[[5]], -1/4] && MemberQ[poleTab[[6]], 1/4] && ! IntegerQ[3 (1/4)]];
ordOK = AllTrue[Flatten[Table[Function[c, c === 0 || ! MatchQ[Denominator[Together[c/hh^2]] /. hh -> 0, 0]] /@ Flatten[{coefD[e, b]}], {e, nc}, {b, bNZ}]], TrueQ];
chk["every coefficient [Q^b] delta is O(h^2) at h = 0 (the J-function's corrections start at z^-2)", ordOK];
ctrl["the coefficient of Q_1 in delta_p1 is not O(h^3) (so the order test is sharp)", Module[{c = coefD[2, UnitVector[rk, 1]], d0}, d0 = Denominator[Together[c/hh^3]] /. hh -> 0; c =!= 0 && d0 === 0]];

(* ============================== B4  the support rule ============================== *)
section["B4  the support rule of virtual localisation"];
adj[i_] := Select[Range[rk], # != i && Cart[[i, #]] == -1 &];
connectedQ[s_] := Module[{seen = {First[s]}, front = {First[s]}, nx}, While[front =!= {}, nx = Complement[Intersection[Union @@ (adj /@ front), s], seen]; seen = Union[seen, nx]; front = nx]; Sort[seen] === Sort[s]];
meet = Join[Table[DeleteCases[p[[2]], 0], {p, pts}], {{2, 3, 4, 8}, {2, 3, 4, 8}}];
allowed[e_, b_, mt_] := Module[{s = Flatten[Position[b, _?Positive]]}, connectedQ[s] && Intersection[s, mt[[e]]] =!= {}];
forb = Table[Select[bNZ, ! allowed[e, #, meet] &], {e, nc}];
viol = Table[Select[forb[[e]], nz[e, #] &], {e, nc}];
alw = Table[Select[bNZ, allowed[e, #, meet] &], {e, nc}];
nzAllowed = Table[Count[alw[[e]], b_ /; nz[e, b]], {e, nc}];
Print["  multi-indices predicted zero (forbidden) per column: ", Length /@ forb, ";  allowed: ", Length /@ alw, ";  allowed with a nonzero coefficient: ", nzAllowed];
chk["every coefficient that the support rule predicts to vanish (supp b disconnected, or no curve of supp b meets F) vanishes identically in h, all nine columns",
  AllTrue[viol, # === {} &] && Min[Length /@ forb] > 0];
chk["non-vacuity: in every column the support rule predicts some zeros and some allowed coefficients are nonzero (counts printed above)",
  AllTrue[Length /@ forb, # > 0 &] && AllTrue[nzAllowed, # > 0 &]];
noE3 = Select[bNZ, #[[3]] == 0 &];
chk["refined rule (hand-proved: a class supported at a point of C restricts to C as a multiple of omega_C): [Q^b] delta_C = 0 unless E_3 lies in supp(b); checked on the 1_C column and on the delta_C part of omega_C (" <> ToString[Length[noE3]] <> " multi-indices without E_3)",
  AllTrue[noE3, coefD[8, #] === 0 && coefD[9, #][[1]] === 0 &] && Length[noE3] > 0];
ctrl["the refined rule is false for the delta'_C part: the coefficient of Q_2 in delta'_C is nonzero", coefD[9, UnitVector[rk, 2]][[2]] =!= 0];
wrongMeet = ReplacePart[meet, 6 -> {6}];
ctrl["with p7 attributed to the curve E_6 instead of E_7 the support rule is violated (the coefficient of Q_7 in delta_p7 is nonzero)",
  Select[Select[bNZ, ! allowed[6, #, wrongMeet] &], nz[6, #] &] =!= {}];
ctrl["with C attributed only to E_3 (forgetting the curves E_2, E_4, E_8 that meet it) the support rule is violated by the omega_C column (delta'_C)",
  Select[Select[bNZ, ! allowed[9, #, ReplacePart[meet, 9 -> {3}]] &], nz[9, #] &] =!= {}];

(* ============================== B5  rates and leading coefficients ============================== *)
section["B5  the first instanton order of each column along the path and its exact coefficients"];
rates = Table[Min[(# . dd) & /@ Select[bNZ, nz[e, #] &]], {e, nc}];
Print["  first orders n_e (delta_e = O(e^{-n_e t}) along the path): ", Thread[colNames -> rates]];
chk["the first orders are (E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8, 1_C, omega_C) = (1, 2, 1, 1, 1, 1, 3, 1, 1): the smallest <b, d> over the allowed b",
  rates === {1, 2, 1, 1, 1, 1, 3, 1, 1} && rates === Table[Min[(# . dd) & /@ alw[[e]]], {e, nc}]];
ctrl["with p8 attributed to E_3 the predicted first order of p8 would be 1, not the observed 3", Min[(# . dd) & /@ Select[bNZ, allowed[7, #, ReplacePart[meet, 7 -> {3}]] &]] == 1 && rates[[7]] == 3];
lead = Table[Select[bNZ, # . dd == rates[[e]] && nz[e, #] &], {e, nc}];
leadCoef = Table[Table[b -> Factor[coefD[e, b]], {b, lead[[e]]}], {e, nc}];
Do[Print["  ", colNames[[e]], ": ", Table[ts[l[[1]]] -> ts[l[[2]]], {l, leadCoef[[e]]}]], {e, nc}];
qPhase[b_] := Exp[2 Pi I (b . marks)/nG];
leadPath = Table[Total[Table[(Flatten[{coefD[e, b]}]) qPhase[b], {b, lead[[e]]}]], {e, nc}];
Print["  leading relative corrections along the path, delta_e(X(t)) = e^{-n_e t} x (these) + O(e^{-(n_e + 1) t}) (omega_C: {delta_C, delta'_C}): "];
Do[Print["    ", colNames[[e]], ": ", ts[Simplify[leadPath[[e]]]]], {e, nc}];
chk["every leading path coefficient c_{e,n_e} is a nonzero function of h (so the first order is sharp along the path, not cancelled by the phases q^b)",
  AllTrue[Range[nc], Function[e, AnyTrue[Flatten[{Simplify[leadPath[[e]]]}], # =!= 0 &]]]];

(* ============================== B5b  degree-one localisation (independent of the QDE) ============================== *)
section["B5b  the degree-one coefficients against the virtual-localisation formulas derived by hand (report, lemma P3.2(e))"];
zS = 2/hh;
locPairs = Flatten[Table[Module[{p = pts[[e]]}, Table[{e, p[[2, i]], p[[3, i]]}, {i, Select[{1, 2}, p[[2, #]] != 0 &]}]], {e, np}], 1];
locPt = Table[Together[coefD[lp[[1]], UnitVector[rk, lp[[2]]]] - 2 (2 - lp[[3]])/(zS (zS + lp[[3]]))], {lp, locPairs}];
Print["  point/curve pairs (column, k, tangent weight of E_k at the point): ", locPairs];
chk["for all 11 pairs (isolated fixed point p, curve E_k through p) the recursion gives [Q_k] delta_p = 2 w'/(z (z + w)) exactly (degree-one localisation)",
  Length[locPairs] == 11 && AllTrue[locPt, # === 0 &]];
locC = {Together[coefD[8, UnitVector[rk, 3]] - 4/zS^2], Together[coefD[9, UnitVector[rk, 3]] - {4/zS^2, -(4/zS^2) (1 + 2/zS)}],
   Table[Together[coefD[9, UnitVector[rk, k]] - {0, 2/(zS (zS + 2))}], {k, {2, 4, 8}}]};
chk["for C: [Q_3] delta_C = 4/z^2, [Q_3] delta'_C = -(4/z^2)(1 + 2/z), and [Q_k] (delta_C, delta'_C) = (0, 2/(z(z+2))) for k = 2, 4, 8, exactly",
  AllTrue[Flatten[locC], # === 0 &]];
ctrl["with w' and w exchanged in the point formula (2 w/(z (z + w')))) the comparison fails",
  ! AllTrue[Table[Together[coefD[lp[[1]], UnitVector[rk, lp[[2]]]] - 2 lp[[3]]/(zS (zS + 2 - lp[[3]]))], {lp, locPairs}], # === 0 &]];
ctrl["with the obstruction weight 1 instead of 2 (half the formula) the C comparison fails", Together[coefD[8, UnitVector[rk, 3]] - 2/zS^2] =!= 0];

(* ============================== B6  second implementation: the matrix recursion ============================== *)
section["B6  the matrix recursion (proof of lem:E6Iinst adapted to E8) at two exact h, |b| <= 2"];
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
Cm0 = Table[Module[{m = ConstantArray[0, {nc, nc}]}, Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
     Do[m[[b + 1, 1]] = -nG Cart[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, g] g[[c]], {g, posR}], {c, rk}], {b, rk}]; m], {a, rk}];
Cinv = Inverse[Cart]; K0 = Table[Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
Gm[g_] := Module[{m = ConstantArray[0, {nc, nc}]}, Do[m[[b + 1, c + 1]] = (Cart . g)[[b]] g[[c]], {b, rk}, {c, rk}]; m];
GmA = Association[Table[g -> Gm[g], {g, posR}]];
Dyn = Join[Cart . # & /@ lamP, {Cart . lamC}];
n2 = nc^2;
matRec[hv_, nb_] := Module[{P = <|ConstantArray[0, rk] -> IdentityMatrix[nc]|>, bs, ops, rhs, X, sys, vec, bad = 0},
   bs = SortBy[Select[Tuples[Range[0, nb], rk], 0 < Total[#] <= nb &], Total];
   Do[ops = Table[-b[[j]] IdentityMatrix[n2] - (hv/2) (KroneckerProduct[K0[[j]], IdentityMatrix[nc]] - KroneckerProduct[IdentityMatrix[nc], Transpose[K0[[j]]]]), {j, rk}];
    rhs = Table[(hv/2) Sum[Module[{s = 0, m = 1, bp = b - g}, While[Min[bp] >= 0, s += 2 g[[j]] GmA[g] . P[bp]; m++; bp = b - m g]; s], {g, posR}], {j, rk}];
    sys = Join @@ ops; vec = Join @@ (Flatten /@ rhs);
    X = LinearSolve[sys, vec];
    If[Count[sys . X - vec, x_ /; x =!= 0] > 0 || MatrixRank[sys] < n2, bad++];
    P[b] = Partition[X, nc], {b, bs}];
   <|"P" -> P, "bad" -> bad, "bs" -> bs|>];
deltaFromP[Pb_, e_] := Which[e <= 8, Pb[[1]] . Prepend[Dyn[[colF[[e]]]], 1], True, {Pb[[1]] . Prepend[Dyn[[8]], 1], Pb[[1]] . Prepend[-Cart[[3]], 0]}];
hTest = {-1/50 - I, 3/7 + 2 I/5};
Do[Module[{mr = matRec[hv, 2], cmp, sc},
   sc = Select[mr["bs"], # . dd <= nMax &];
   cmp = Table[Module[{dm = deltaFromP[mr["P"][b], e], ds = Flatten[{coefD[e, b]}] /. hh -> hv}, Flatten[{dm}] - ds], {e, nc}, {b, sc}];
   Print["  h = ", ts[hv], ": ", Length[mr["bs"]], " multi-indices, ", Length[sc], " of them compared; inconsistent or singular systems: ", mr["bad"], tm[]];
   chk["h = " <> ts[hv] <> ": every P_b (|b| <= 2) is the unique solution of its 8 x 81 overdetermined system, exactly", mr["bad"] == 0];
   chk["h = " <> ts[hv] <> ": the delta's from P_b (delta_p = (P_b)_{0.} (1, D_p), delta'_C = (P_b)_{0.} (0, -C_3.)) equal those of the scalar recursion, all nine columns",
    AllTrue[Flatten[cmp], # === 0 &]];
   If[hv === hTest[[1]], ctrl["with the formula for delta'_C using (0, +C_3.) the matrix and scalar results differ",
     ! AllTrue[Flatten[Table[(mr["P"][b][[1]] . Prepend[Cart[[3]], 0]) - (coefD[9, b][[2]] /. hh -> hv), {b, sc}]], # === 0 &]]]], {hv, hTest}];

(* ============================== B7  third check: the QDE residual by direct differentiation ============================== *)
n7 = Min[4, nMax]; hv7 = -1/50 - I; z7 = 2/hv7; Qv = Array[qv, rk];
section["B7  the QDE residual of the truncated series, by direct differentiation, at h = -1/50 - i, through path degree " <> ToString[n7]];
(* graded truncation: grade p = list of its homogeneous parts of path degree 0..n7 (Q_k has degree dd_k) *)
grade[p_] := Module[{cl = CoefficientList[Expand[p /. Thread[Qv -> s7^dd Qv]], s7]}, PadRight[cl, n7 + 1][[1 ;; n7 + 1]]];
tmul[gp_, gq_] := Sum[Expand[gp[[i + 1]] gq[[k - i + 1]]], {k, 0, n7}, {i, 0, k}];   (* truncated product, as a polynomial *)
thetaG[g_] := grade[1 + 2 Sum[Times @@ (Qv^(m g)), {m, 1, Floor[n7/(g . dd)]}]];
ccQG = Table[grade[Sum[Kab[a, b, g] g[[c]] (1 + 2 Sum[Times @@ (Qv^(m g)), {m, 1, Floor[n7/(g . dd)]}]), {g, posR}]], {a, rk}, {b, rk}, {c, rk}];
dOp[a_, F_, lam_] := (hv7/2) (Cart . lam)[[a]] F + Sum[-Cart[[k, a]] Qv[[k]] D[F, Qv[[k]]], {k, rk}] + Cart[[3, a]] D[F, x3];
resF[F_, lam_] := Module[{dF = Table[dOp[c, F, lam], {c, rk}]},
   Table[Expand[z7 dOp[a, dF[[b]], lam] - (-nG Cart[[a, b]]) F/z7 - Sum[tmul[ccQG[[a, b, c]], grade[dF[[c]]]], {c, rk}]], {a, rk}, {b, a, rk}]];
res7 = Table[Module[{lam = colLam[[e]], F, r},
    F = Sum[Times @@ (Qv^b) ((sols[[e]]["A"][b] /. hh -> hv7) + (sols[[e]]["B"][b] /. hh -> hv7) x3), {b, bList[n7]}];
    r = resF[F, lam];
    Count[Flatten[r], x_ /; x =!= 0]], {e, nc}];
Print["  nonzero residual entries per column: ", res7, tm[]];
chk["the truncated series of all nine columns solve the QDE exactly through path degree " <> ToString[n7] <> " (residual computed by direct differentiation, truncated products)", res7 === ConstantArray[0, nc]];
ctrl["with the coefficient of Q_1 in the p1 column changed by 1 the residual through degree " <> ToString[n7] <> " is nonzero",
  Module[{lam = colLam[[2]], F}, F = Sum[Times @@ (Qv^b) (sols[[2]]["A"][b] /. hh -> hv7), {b, bList[n7]}] + qv[1];
   Count[Flatten[resF[F, lam]], x_ /; x =!= 0] > 0]];
ctrl["with the coefficient of Q_7^2 Q_6 (path degree 3) in the p7 column changed by 1 the residual is nonzero (the check reaches degree 3 in the A4 arm)",
  Module[{lam = colLam[[6]], F}, F = Sum[Times @@ (Qv^b) (sols[[6]]["A"][b] /. hh -> hv7), {b, bList[n7]}] + qv[7]^2 qv[6];
   Count[Flatten[resF[F, lam]], x_ /; x =!= 0] > 0]];

If[! DirectoryQ[outDir], CreateDirectory[outDir]];
Put[<|"nMax" -> nMax, "colNames" -> colNames, "bList" -> bList[nMax], "dd" -> dd,
   "coef" -> Table[colNames[[e]] -> Association[Table[b -> coefD[e, b], {b, bNZ}]], {e, nc}],
   "rates" -> rates, "leadCoef" -> leadCoef, "leadPath" -> leadPath, "poles" -> Thread[colNames -> poleTab], "meet" -> meet,
   "note" -> "e8-jz-b.wls (agent p3, lr8): coef[[col]][b] = [Q^b] delta_e (points, 1_C) or {[Q^b] delta_C, [Q^b] delta'_C} (omega_C), exact rational functions of hh (= hbar); Q^b = e^{-<b, X>}; along X(t), Q^b = e^{2 pi i b.marks/120} e^{-b.dd t}, dd = (2,1,1,2,1,1,1,3); rates = first instanton order n_e; leadPath = coefficient of e^{-n_e t} in delta_e(X(t))"|>,
  FileNameJoin[{outDir, "e8-jz-b.m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
