(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-f2.wls : the critical points of Lambda on the deformed E8 curve, and the branch map, through the discriminant.
   Framework (the discriminant argument in the proof of lem:E6shift, verbatim for E8): at a point tau off the walls, the
   nine canonical coordinates of the Dubrovin-Zhang manifold are the roots u_alpha of P(1, Lambda; tau) = 0 (the
   discriminant is the locus where 1 is an eigenvalue of the adjoint action), and EVERY critical point of Lambda on the
   curve has its critical value among them.  Hence the critical points are exactly the double roots in mu of
   P(mu, u_alpha; tau), 57 for each alpha (one at mu = 1, pinned by mu <-> 1/mu, and 56 from the root pairs {beta, beta+beta0}).
   The script computes the exact curve at u = cfpt + t LW.d (t = 1/TINV), the nine roots u_alpha (matched to
   +-2 + t w^(alpha).d), the double roots of the nine univariate polynomials, and assigns each critical point to the
   nearest 120th root of unity: the branch content of every collision point.  Checks: the clean points (2, 2'), the 12
   tacnodes ({4,6} twice, {5,3 or 3'} twice, from e8lg-tac.m), mu = 1 (all nine), the counts 57 and 513.
   Reads DictFileRed.bin, SolFileE8Red.bin, e8-group-data.m, e8lg-op.m, e8lg-tac.m, curveE8-op.m.  Exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut; proj = StringReplace[ParentDirectory[pkgRoot], "\\" -> "/"];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
args = Rest[$ScriptCommandLine];
TINV = If[Length[args] >= 1, ToExpression[args[[1]]], 100000000];
dvec = If[Length[args] >= 2, ToExpression[args[[2]]], {1, 3, -2, 5, 2, -7, 4, 3}];
PREC = 100;
gd = Get[dataDir <> "/e8-group-data.m"]; od = Get[dataDir <> "/e8lg-op.m"]; tacd = Get[dataDir <> "/e8lg-tac.m"];
{LW, wch, cyc, irrNames, cfpt} = {"LW", "wch", "cyclotomic", "irrNames", "cfpt"} /. gd;
critTable = "critTable" /. od; tacnodes = "tacnodes" /. tacd;
r = 9; toC[e_] := N[e /. w -> Exp[2 Pi I/120], PREC];
wd = Table[toC[Sum[wch[[a, c + 1]] dvec[[c]], {c, 8}]], {a, r}];      (* w^(alpha).d, the expected slopes *)
Print["direction d = ", dvec, ";  t = 1/", TINV, ";  slopes w^(alpha).d = ", N[wd, 6]];
gaps = Sort[DeleteCases[Flatten[Table[Abs[wd[[a]] - wd[[b]]], {a, r}, {b, a + 1, r}]], 0]];
check["the nine slopes w^(alpha).d are pairwise distinct (minimal gap printed)", Length[DeleteDuplicates[Round[wd, 10^-20]]] == 9];
Print["  minimal gap between slopes: ", N[First[gaps], 6]];
rvec = LW . dvec;
check["r = LW.d is an integer vector", And @@ (IntegerQ /@ rvec)];
Print["  r = LW.d = ", rvec];
Nvec = TINV cfpt + rvec; DEN = TINV;                                    (* u_i = N_i/D *)

(* ---- the curve at u, exactly ---- *)
M = Partition[BinaryReadList[proj <> "/DictFileRed.bin"], 8];
nmat = Partition[BinaryReadList[proj <> "/SolFileE8Red.bin", "Integer64"], 120];
NR = Length[M]; maxExp = Max[M]; d = Max[M[[All, 3]]];
Print["[", tm[], " s] binaries read: ", NR, " rows, lambda-degree ", d];
degTot = Total /@ M;
pw = Table[Nvec[[i]]^e, {i, 8}, {e, 0, maxExp}];
base = Times @@ Table[pw[[i]][[M[[All, i]] + 1]], {i, {1, 2, 4, 5, 6, 7, 8}}];   (* prod_{i != 3} N_i^{M_i} *)
CH = 100000;
(* dot of a coefficient vector with the coefficient matrix restricted to a list of rows (chunked) *)
rowDot[coef_, rows_] := Total[Table[With[{rr = rows[[i ;; Min[i + CH - 1, Length[rows]]]]}, coef[[rr]] . nmat[[rr]]], {i, 1, Length[rows], CH}]];
degRows = Table[Flatten[Position[degTot, dg]], {dg, 0, Max[degTot]}];   (* rows by total degree *)
(* T_{l,e} = sum over rows with M3 >= e of n_{I,l} C(M3, e) N3^(M3 - e) base_I / D^(|M| - e); grouped by |M| *)
TE = Table[Module[{coef, tot = ConstantArray[0, 120], rows},
    coef = base Binomial[M[[All, 3]], e] pw[[3]][[Clip[M[[All, 3]] - e, {0, maxExp}] + 1]] UnitStep[M[[All, 3]] - e];
    Do[rows = Select[degRows[[dg + 1]], M[[#, 3]] >= e &]; If[rows =!= {}, tot += rowDot[coef, rows]/DEN^(dg - e)], {dg, e, Max[degTot]}];
    Print["    e = ", e, " done   [", tm[], " s]"];
    Prepend[tot, If[e == 0, 1, 0]]], {e, 0, d}];
Print["[", tm[], " s] T_{l,e} computed exactly"];
redu[j_, T_] := Sum[(-1)^l Binomial[j - l + 7, 7] T[[l + 1]], {l, 0, j}];
toPoly[T_] := Module[{rl = Table[redu[j, T], {j, 0, 120}]}, Sum[rl[[j + 1]] mu^j, {j, 0, 120}] + Sum[rl[[j + 1]] mu^(240 - j), {j, 0, 119}]];
PeT = Table[toPoly[TE[[e + 1]]], {e, 0, d}];
PLam = Sum[(-Lam)^e PeT[[e + 1]], {e, 0, d}];                          (* the curve at u, exact rational coefficients *)
check["the curve at u has the same lambda-degree 9 and mu-degree 240, and is palindromic in mu", Exponent[PLam, Lam] == 9 && Exponent[PLam, mu] == 240 &&
   And @@ Flatten[Table[Coefficient[PeT[[e + 1]], mu, j] == Coefficient[PeT[[e + 1]], mu, 240 - j], {e, 0, d}, {j, 0, 120}]]];
cd0 = Get[dataDir <> "/curveE8-op.m"]; {Pe0, dPe0, dPeVars0} = {"Pe", "dPe", "dPeVars"} /. cd0;
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
dPu0 = Table[0, {8}]; Do[dPu0[[dPeVars0[[ii]]]] = Sum[(-Lam)^e dPe0[[ii, e + 1]], {e, 0, d}], {ii, 7}]; dPu0[[3]] = -D[PLam0, Lam];
lin1 = Expand[Sum[rvec[[i]] dPu0[[i]], {i, 8}]/TINV];                    (* the first-order prediction t sum_i r_i dP/du_i *)
resid = Expand[PLam - PLam0 - lin1];
ratioRes = Max[Abs[N[Flatten[CoefficientList[resid, {Lam, mu}]]]]]/Max[Abs[N[Flatten[CoefficientList[lin1, {Lam, mu}]]]]];
Print["  |P(u) - P(cfpt) - t sum r_i dP/du_i| / |t sum r_i dP/du_i| (max coefficients) = ", N[ratioRes, 4], "  (t = ", N[1/TINV], ")"];
check["the exact pass agrees with the first-order prediction from the Phase B derivatives: the residual is O(t^2), below 100 t relative to the linear term", ratioRes < 100/TINV];
check["control: without the linear term the difference P(u) - P(cfpt) is NOT below that bound (the check is non-vacuous)",
  Max[Abs[N[Flatten[CoefficientList[Expand[PLam - PLam0], {Lam, mu}]]]]]/Max[Abs[N[Flatten[CoefficientList[lin1, {Lam, mu}]]]]] > 100/TINV];
Clear[nmat, M, base, degTot, degRows, pw, coef];
Print["[", tm[], " s] curve assembled; binaries released"];

(* ---- the canonical coordinates: the nine roots of P(1, Lambda) ---- *)
tt = 1/TINV; w120 = N[Exp[2 Pi I/120], PREC];
P1L = Expand[PLam /. mu -> 1];
check["P(1, Lambda) has degree 9 in Lambda", Exponent[P1L, Lam] == 9];
u9 = Lam /. NSolve[P1L == 0, Lam, WorkingPrecision -> PREC];
check["P(1, Lambda) has nine roots", Length[u9] == 9];
(* the read-off convention is 2 d_c Lambda / Lambda0 = w^(alpha)_c, so u_alpha = Lambda0 + t (Lambda0/2) w^(alpha).d + O(t^2) *)
cand = Flatten[Table[{a, L0, L0 + tt (L0/2) wd[[a]]}, {a, r}, {L0, {2, -2}}], 1];      (* the 18 first-order candidates *)
BND = 10^6 tt^2;
assign = Table[Module[{dist = Abs[cand[[All, 3]] - u], o}, o = Ordering[dist]; {cand[[o[[1]], 1]], cand[[o[[1]], 2]], dist[[o[[1]]]], dist[[o[[2]]]]}], {u, u9}];
Do[Print["  u_", irrNames[[assign[[i, 1]]]], " = ", N[u9[[i]], 25], "   (Lambda0 = ", assign[[i, 2]], ";  |u - Lambda0 - t w.d| = ", N[assign[[i, 3]], 3], ",  next candidate at ", N[assign[[i, 4]], 3], ")"], {i, 9}];
check["(F1) at first order: every root of P(1, Lambda) is +-2 + t w^(alpha).d + O(t^2) for exactly one alpha, and the nine alphas are a permutation of the branches",
  And @@ (#[[3]] < BND && #[[4]] > First[gaps] tt/2 & /@ assign) && Sort[assign[[All, 1]]] == Range[r]];
plus = Sort[irrNames[[Select[assign, #[[2]] == 2 &][[All, 1]]]]]; minus = Sort[irrNames[[Select[assign, #[[2]] == -2 &][[All, 1]]]]];
Print["  branches at Lambda0 = +2: ", plus, ";  at Lambda0 = -2: ", minus];
check["the roots near +2 are the branches {1, 3, 3', 4', 5} and those near -2 are {2, 2', 4, 6} (the exact first-order data of D' at mu = 1)",
  plus === Sort[{"1", "3", "3'", "4'", "5"}] && minus === Sort[{"2", "2'", "4", "6"}]];
uOf = Table[0, {r}]; L0Of = Table[0, {r}]; Do[uOf[[assign[[i, 1]]]] = u9[[i]]; L0Of[[assign[[i, 1]]]] = assign[[i, 2]], {i, 9}];
Print["[", tm[], " s] canonical coordinates done"];

(* ---- the critical points: the double roots of P(mu, u_alpha) ---- *)
CLUS = 10^-20;
crit = {}; gapInfo = {};
Do[Module[{pa, rts, n, used, clusters, pairs, singles, big, mn},
   pa = N[PLam /. Lam -> uOf[[a]], PREC];
   rts = mu /. NSolve[pa == 0, mu, WorkingPrecision -> PREC];
   n = Length[rts]; used = ConstantArray[False, n]; clusters = {};
   Do[If[! used[[i]], Module[{cl = {i}}, Do[If[! used[[k]] && Abs[rts[[k]] - rts[[i]]] < CLUS, AppendTo[cl, k]; used[[k]] = True], {k, i + 1, n}]; used[[i]] = True; AppendTo[clusters, cl]]], {i, n}];
   pairs = Select[clusters, Length[#] == 2 &]; singles = Select[clusters, Length[#] == 1 &]; big = Select[clusters, Length[#] > 2 &];
   mn = Min[Flatten[Table[Abs[rts[[clusters[[i, 1]]]] - rts[[clusters[[k, 1]]]]], {i, Length[clusters]}, {k, i + 1, Length[clusters]}]]];
   AppendTo[gapInfo, {irrNames[[a]], n, Length[pairs], Length[singles], Length[big], Max[Table[Abs[rts[[p[[1]]]] - rts[[p[[2]]]]], {p, pairs}]], mn}];
   Do[Module[{m = (rts[[p[[1]]]] + rts[[p[[2]]]])/2, jn, dist},
      jn = Mod[Round[120 Arg[m]/(2 Pi)], 120]; dist = Abs[m - w120^jn];
      AppendTo[crit, {a, L0Of[[a]], jn, dist, Abs[m] - 1, m}]], {p, pairs}];
   Print["    ", irrNames[[a]], ": ", n, " roots, ", Length[pairs], " double, ", Length[singles], " simple, ", Length[big], " larger clusters;  max intra-pair ", N[gapInfo[[-1, 6]], 3], ";  min inter-cluster ", N[mn, 3], "   [", tm[], " s]"]],
  {a, r}];
check["for every alpha the 240 roots of P(mu, u_alpha) are 57 double roots and 126 simple roots (the 57 critical points of u_alpha), no larger clusters",
  And @@ (#[[2]] == 240 && #[[3]] == 57 && #[[4]] == 126 && #[[5]] == 0 & /@ gapInfo)];
check["the double roots are resolved: intra-pair distances below 10^-20 and inter-cluster distances above 10^-12 for every alpha",
  And @@ (#[[6]] < CLUS && #[[7]] > 10^-12 & /@ gapInfo)];
check["513 critical points in all", Length[crit] == 513];
check["every branch has exactly one critical point at mu = 1 exactly (the pinned one): |mu - 1| < 10^-40", And @@ Table[Count[crit, c_ /; c[[1]] == a && Abs[c[[6]] - 1] < 10^-40] == 1, {a, r}]];
maxDist = Max[crit[[All, 4]]];
Print["  largest distance of a critical point from its 120th root of unity: ", N[maxDist, 4], ";  largest | |mu| - 1 |: ", N[Max[Abs[crit[[All, 5]]]], 4]];
check["every critical point is within 0.02 of a 120th root of unity (spacing 0.052), so the assignment to a collision point is unambiguous", maxDist < 0.02];
Print["[", tm[], " s] critical points found"];

(* ---- the branch content of every point (j, Lambda0) ---- *)
kindOf[j_, L0_] := Module[{c = Select[critTable, ("j" /. #) == j && ("L0" /. #) == L0 &]}, If[c === {}, "NEW", "kind" /. c[[1]]]];
sheetsOf[j_, L0_] := Module[{c = Select[critTable, ("j" /. #) == j && ("L0" /. #) == L0 &]}, If[c === {}, {}, Sort[DeleteDuplicates[Table[{("k" /. e), Module[{t = Select["through" /. e, #[[2]] == ("k" /. e) &]}, If[t === {}, 1, t[[1, 3]]]]}, {e, c}]]]]];
groups = GatherBy[crit, {#[[3]], #[[2]]} &];
groups = SortBy[groups, {#[[1, 2]], #[[1, 3]]} &];
content = Table[{g[[1, 3]], g[[1, 2]], kindOf[g[[1, 3]], g[[1, 2]]], sheetsOf[g[[1, 3]], g[[1, 2]]], Sort[irrNames[[g[[All, 1]]]]], Max[g[[All, 4]]]}, {g, groups}];
Print["  branch content by point:  j, Lambda0, kind (Phase D), sheets {k, multiplicity}, branches with multiplicity, max distance"];
Do[Print["    j=", c[[1]], " L0=", istr[c[[2]]], "  ", c[[3]], "  ", istr[c[[4]]], "  ", c[[5]], "   ", N[c[[6]], 3]], {c, content}];
check["every critical point sits at one of the 75 collision/clean points of Phase D (no new points)", And @@ (#[[3]] =!= "NEW" & /@ content)];
check["the 75 points of Phase D all carry critical points", Length[content] == 75];
simplePts = Select[critTable, ("kind" /. #) === "simple" &];
check["at each of the 16 clean points exactly one critical point, with the branch (2 or 2') of Phase D",
  And @@ Table[Module[{c = Select[content, #[[1]] == ("j" /. s) && #[[2]] == ("L0" /. s) &]}, Length[c] == 1 && c[[1, 5]] === {"branch" /. s}], {s, simplePts}]];
check["at each of the 12 tacnodes exactly four critical points: the two branches of e8lg-tac.m, twice each",
  And @@ Table[Module[{c = Select[content, #[[1]] == t[[1]] && #[[2]] == t[[2]] &]}, Length[c] == 1 && c[[1, 5]] === Sort[{t[[4]], t[[4]], t[[5]], t[[5]]}]], {t, tacnodes}]];
p1 = Select[content, #[[1]] == 0 && #[[2]] == 2 &]; p2 = Select[content, #[[1]] == 0 && #[[2]] == -2 &];
check["(1, 2) carries {1, 3, 3', 4', 5} and (1, -2) carries {2, 2', 4, 6}, each at least once", Length[p1] == 1 && Length[p2] == 1 && SubsetQ[p1[[1, 5]], {"1", "3", "3'", "4'", "5"}] && SubsetQ[p2[[1, 5]], {"2", "2'", "4", "6"}]];
Print["  at (1, 2): ", If[p1 =!= {}, p1[[1, 5]], "-"], ";  at (1, -2): ", If[p2 =!= {}, p2[[1, 5]], "-"]];
Print["  branch content by kind of point (kind, sheets, branch multiset) with the number of points showing it:"];
Do[Print["    ", istr[t[[1]]], "  x", t[[2]]], {t, Tally[Table[{c[[3]], c[[4]], c[[5]]}, {c, content}]]}];
Print["  the branch map: for each branch, the points (j, Lambda0, kind, multiplicity there):"];
Do[Module[{where = Select[content, MemberQ[#[[5]], nm] &]}, Print["    ", nm, ": ", Total[Table[Count[c[[5]], nm], {c, where}]], " critical points at ", Length[where], " points;  ", istr[Table[{c[[1]], c[[2]], c[[3]], Count[c[[5]], nm]}, {c, where}]]]], {nm, irrNames}];
Put[{"d" -> dvec, "TINV" -> TINV, "u" -> Table[{irrNames[[a]], L0Of[[a]], uOf[[a]]}, {a, r}], "crit" -> crit, "content" -> content, "gapInfo" -> gapInfo,
   "note" -> "crit entries {alpha index, Lambda0, j, |mu - w^j|, |mu| - 1, mu}; content entries {j, Lambda0, kind, sheets {k, mult}, branches, max distance}"},
  outDir <> "/e8lg-f2-" <> ToString[TINV] <> ".m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
