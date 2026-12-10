(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-asv0.wls : the passes over the E8 binaries for the clean-contour theorem (thm:E8clean), part 1 of 2.
   Conventions: Lambda = -lambda, P(mu, Lambda; u) = sum_{e=0}^{9} A_e(mu; u) Lambda^e = P0(mu; u - Lambda e3), u = cfpt + v.
   (A) The tau-dependent parts Delta A_e := A_e(mu; cfpt + v) - A_e(mu; cfpt), e = 0..8 (A_9 is u-independent), split by the
       order m in v: the orders m = 1, 2, 3 EXACTLY from the Taylor data of e8-prep.m (D1, H2, C3 as polynomials in
       (mu, Lambda); a u3-derivative is -d_Lambda), and the order >= 4 remainder by a row-by-row bound over the dictionary
       (the triangle inequality: the l^1 norm in v of the degree-m part of v3^{M3-e} prod_{i != 3} (c_i + v_i)^{M_i} is
       [t^m] t^{M3-e} prod (|c_i| + t)^{M_i}, and the reduction r_j = sum_l (-1)^l C(j-l+7, 7) T_l is bounded with |n_{I,l}|).
       Each part satisfies |Delta A_e^{(m)}(mu)| <= S_e^{(m)} |v|_inf^m max(e^{nu x}, e^{nu' x}) on mu = mu0 e^{x+iy},
       |v|_inf <= 1, with [nu, nu'] its mu-window and S_e^{(m)} the l^1 constant (an upper bound for m >= 4).
       Controls: the exact first-order constants are below the row bound of order 1 (the triangle inequality is not violated;
       the ratio measures the cancellation), the exact windows lie inside the row windows, and everything vanishes for e = 9.
   (B) The exact curve off the orbifold point, as exact (Gaussian) rational coefficient lists {A_e(mu)}_{e=0..9}
       (each of length 241): the Rouche samples u = cfpt + g/(9 s) for two Gaussian-integer directions g and the scales
       1/s given as the argument; the sample point u0 = cfpt + LW.tau0; and the seven derivatives d_{u_i} P (i != 3) at u0
       (d_{u3} P = -d_Lambda P needs no pass).  Controls: A_9 is reproduced exactly by every pass; the curve pass at the
       smallest scale agrees with the first-order prediction of the Phase B derivatives to O(|v|^2); the derivative passes
       agree with the Taylor data to third order (the residual is O(|v0|^3), and without the cubic term it is not).
   Reads DictFileRed.bin, SolFileE8Red.bin, e8-group-data.m, curveE8-op.m, e8-prep.m.  Writes e8lg-asv0.m.
   Argument: optional list of inverse scales, default {1000, 10000, 10000000, 100000000}.  Exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut; proj = StringReplace[ParentDirectory[pkgRoot], "\\" -> "/"];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
args = Rest[$ScriptCommandLine];
scInv = If[args === {} || First[args] === "", {1000, 10000, 10000000, 100000000}, ToExpression[First[args]]];   (* two decade pairs; at 1e-7 the pointwise Rouche radius is still 0.067 > 1/20 at j = 2 *)
Print["e8lg-asv0.wls   inverse scales ", scInv];
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"]; pd = Get[dataDir <> "/e8-prep.m"];
{LW, cfpt} = {"LW", "cfpt"} /. gd;
{Pe0, dPe0, dPeVars0, d, Ad} = {"Pe", "dPe", "dPeVars", "d", "Ad"} /. cd0;
{D1, H2, C3} = {"D1", "H2", "C3"} /. pd;
check["the Lambda-degree is 9 and cfpt = (1,3,0,3,-3,3,-2,-2)", d == 9 && cfpt === {1, 3, 0, 3, -3, 3, -2, -2}];

(* ============================== (A) orders 1, 2, 3 exactly ============================== *)
Print[""]; Print["=== (A) the tau-dependent parts of A_0..A_8, by order in v   [", tm[], " s]"];
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
D1get[i_] := If[i == 3, -D[PLam0, Lam], Select[D1, #[[1]] == i &][[1, 2]]];
H2get[i_, j_] := Module[{s = Sort[{i, j}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 2, D[PLam0, {Lam, 2}], n3 == 1, -D[D1get[o[[1]]], Lam], True, Select[H2, #[[1 ;; 2]] == s &][[1, 3]]]];
C3get[i_, j_, k_] := Module[{s = Sort[{i, j, k}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 3, -D[PLam0, {Lam, 3}], n3 == 2, D[D1get[o[[1]]], {Lam, 2}], n3 == 1, -D[H2get[o[[1]], o[[2]]], Lam],
    True, Select[C3, #[[1 ;; 3]] == s &][[1, 4]]]];
(* |coefficients| of a polynomial in (Lam, mu) as a (d+1) x 241 array, [[e+1, j+1]] = |coefficient of Lam^e mu^j| *)
absCL[poly_] := Abs[PadRight[CoefficientList[Expand[poly], {Lam, mu}], {d + 1, 241}]];
L1 = Sum[absCL[D1get[i]], {i, 8}];
L2 = Sum[If[i == j, 1/2, 1] absCL[H2get[i, j]], {i, 8}, {j, i, 8}];
L3 = Sum[Module[{tal = Tally[{i, j, k}]}, absCL[C3get[i, j, k]]/(Times @@ (Factorial /@ tal[[All, 2]]))], {i, 8}, {j, i, 8}, {k, j, 8}];   (* 1, 1/2, 1/6 *)
Print["  exact l^1 tables of orders 1, 2, 3 assembled   [", tm[], " s]"];
winOf[row_] := Module[{p = Flatten[Position[row, x_ /; x != 0]]}, If[p === {}, {None, None}, {Min[p] - 1, Max[p] - 1}]];
exact = Table[Module[{L = {L1, L2, L3}[[m]]}, Table[Join[{m, e}, winOf[L[[e + 1]]], {Total[L[[e + 1]]]}], {e, 0, d}]], {m, 3}];
Do[Print["  order ", m, ":  e, [nu, nu'], S_e = ", Table[{r[[2]], {r[[3]], r[[4]]}, ScientificForm[N[r[[5]], 4]]}, {r, exact[[m]]}]], {m, 3}];
check["A_9 is u-independent to third order: the Lambda^9 rows of the exact tables vanish", And @@ Table[exact[[m, d + 1, 5]] == 0, {m, 3}]];

(* ============================== (A) the row bound for the order >= 4 remainder ============================== *)
M = Partition[BinaryReadList[proj <> "/DictFileRed.bin"], 8];
nmat = Partition[BinaryReadList[proj <> "/SolFileE8Red.bin", "Integer64"], 120];
NR = Length[M]; maxExp = Max[M];
Print["[", tm[], " s] binaries read: ", NR, " rows"];
check["the largest u3-exponent of the dictionary is the Lambda-degree 9", Max[M[[All, 3]]] == d];
CH = 100000;
rowDot[coef_, rows_] := Total[Table[With[{rr = rows[[i ;; Min[i + CH - 1, Length[rows]]]]}, coef[[rr]] . nmat[[rr]]], {i, 1, Length[rows], CH}]];
rowDotAbs[coef_, rows_] := Total[Table[With[{rr = rows[[i ;; Min[i + CH - 1, Length[rows]]]]}, coef[[rr]] . Abs[nmat[[rr]]]], {i, 1, Length[rows], CH}]];
degTot = Total /@ M;
degRows = Table[Flatten[Position[degTot, dg]], {dg, 0, Max[degTot]}];
M3 = M[[All, 3]];
rowsE = Table[Flatten[Position[UnitStep[M3 - e], 1]], {e, 0, d}];
(* |c_i| = 1 for u1, 3 for u2, u4, u5, u6, 2 for u7, u8: the row polynomial prod_{i != 3} (|c_i| + t)^{M_i} mod t^4 *)
check["|cfpt_i| takes the values 1, 3, 3, 3, 3, 2, 2 on i = 1, 2, 4, 5, 6, 7, 8", Abs[cfpt[[{1, 2, 4, 5, 6, 7, 8}]]] === {1, 3, 3, 3, 3, 2, 2}];
aE = M[[All, 1]]; bE = M[[All, 2]] + M[[All, 4]] + M[[All, 5]] + M[[All, 6]]; cE = M[[All, 7]] + M[[All, 8]];
Aq = Table[Binomial[aE, q], {q, 0, 3}];
Bq = Table[Binomial[bE, q] 3^(bE - q), {q, 0, 3}];
Cq = Table[Binomial[cE, q] 2^(cE - q), {q, 0, 3}];
FullW = 2^aE 4^bE 3^cE;                                                                    (* "Full" is a protected symbol *)
Q = Table[Sum[If[q1 + q2 + q3 == q, Aq[[q1 + 1]] Bq[[q2 + 1]] Cq[[q3 + 1]], 0], {q1, 0, q}, {q2, 0, q - q1}, {q3, q - q1 - q2, q - q1 - q2}], {q, 0, 3}];
check["the truncated row polynomials are consistent: Q_0 = 3^b 2^c and Q_1 = Q_0 (a + b/3 + c/2) row by row",
  Q[[1]] == 3^bE 2^cE && Q[[2]] == Q[[1]] (aE + bE/3 + cE/2)];
Print["[", tm[], " s] row polynomials mod t^4 ready"];
redAbs[j_, T_] := Sum[Binomial[j - l + 7, 7] T[[l]], {l, 1, j}];                          (* T_0 = 1 carries no v-dependence *)
rowBound = Table[Module[{s = M3 - e, sub, W, Wsum, B, win},
    sub = Q[[1]] UnitStep[3 - s] + Q[[2]] UnitStep[2 - s] + Q[[3]] UnitStep[1 - s] + Q[[4]] UnitStep[-s];
    W = Binomial[M3, e] (FullW - sub);
    Wsum = If[rowsE[[e + 1]] === {}, ConstantArray[0, 120], rowDotAbs[W, rowsE[[e + 1]]]];
    B = Table[redAbs[j, Wsum], {j, 0, 120}];
    win = Flatten[Position[B, x_ /; x > 0]];
    Print["    e = ", e, ": order >= 4 row bound  S = ", ScientificForm[N[Total[B] + Total[B[[1 ;; 120]]], 4]], ", window ",
      If[win === {}, "empty", {Min[win] - 1, 240 - (Min[win] - 1)}], "   [", tm[], " s]"];
    {4, e, If[win === {}, None, Min[win] - 1], If[win === {}, None, 240 - (Min[win] - 1)], Total[B] + Total[B[[1 ;; 120]]]}], {e, 0, d}];
row1 = Table[Module[{s = M3 - e, W1, Wsum, B, win},
    W1 = Binomial[M3, e] (Q[[2]] UnitStep[-s] UnitStep[s] + Q[[1]] UnitStep[1 - s] UnitStep[s - 1]);   (* [t^1] t^s Q(t): Q_1 at s = 0, Q_0 at s = 1 *)
    Wsum = If[rowsE[[e + 1]] === {}, ConstantArray[0, 120], rowDotAbs[W1, rowsE[[e + 1]]]];
    B = Table[redAbs[j, Wsum], {j, 0, 120}];
    win = Flatten[Position[B, x_ /; x > 0]];
    {e, If[win === {}, None, Min[win] - 1], If[win === {}, None, 240 - (Min[win] - 1)], Total[B] + Total[B[[1 ;; 120]]]}], {e, 0, d}];
Print["[", tm[], " s] row bounds done"];
check["the order >= 4 row bound vanishes for e = 9 (A_9 is u-independent row by row)", rowBound[[d + 1, 5]] == 0 && row1[[d + 1, 4]] == 0];
check["the exact first-order constants S_e^{(1)} are below the row bound of order 1 for e = 0..8 (the triangle inequality holds)",
  And @@ Table[exact[[1, e + 1, 5]] <= row1[[e + 1, 4]], {e, 0, d - 1}]];
Print["  cancellation: row bound of order 1 / exact S_e^{(1)} = ", Table[N[row1[[e + 1, 4]]/exact[[1, e + 1, 5]], 3], {e, 0, d - 1}]];
(* the row window of the order >= 4 remainder need not contain the first-order window: a row of low degree in the
   unmarked characters contributes to the first order but not to the fourth; the comparison is order by order *)
check["the exact first-order window lies inside the row window of order 1 for e = 0..8",
  And @@ Table[row1[[e + 1, 2]] <= exact[[1, e + 1, 3]] && exact[[1, e + 1, 4]] <= row1[[e + 1, 3]], {e, 0, d - 1}]];
check["control: the row bound of order 1 exceeds the exact constant S_e^{(1)} by more than a factor 10 for every e = 0..8 (the triangle inequality over the rows is far from sharp; the exact tables are what the estimate uses)",
  And @@ Table[row1[[e + 1, 4]] > 10 exact[[1, e + 1, 5]], {e, 0, d - 1}]];
windows = Join[Flatten[exact, 1], rowBound];

(* ============================== (B) the exact curve at the sample points ============================== *)
Print[""]; Print["=== (B) the exact curve and its derivatives off the orbifold point   [", tm[], " s]"];
redu[j_, T_] := Sum[(-1)^l Binomial[j - l + 7, 7] T[[l + 1]], {l, 0, j}];
toPoly[T_] := Module[{rl = Table[redu[j, T], {j, 0, 120}]}, Sum[rl[[j + 1]] mu^j, {j, 0, 120}] + Sum[rl[[j + 1]] mu^(240 - j), {j, 0, 119}]];
(* u_i = Nvec_i / DEN; di = 0 for the curve, di in {1,2,4,5,6,7,8} for d_{u_i} P; returns the ten coefficient lists of A_e (Lambda-convention) *)
passAt[Nvec_, DEN_, di_] := Module[{pw, base, TE, coef, rows, tot, sh = If[di == 0, 0, 1]},
   pw = Table[If[ex == 0, 1, Nvec[[i]]^ex], {i, 8}, {ex, 0, maxExp}];                     (* 0^0 = 1: N_3 may vanish *)
   base = Times @@ Table[If[i == di, M[[All, i]] pw[[i]][[Clip[M[[All, i]], {1, maxExp}]]], pw[[i]][[M[[All, i]] + 1]]], {i, {1, 2, 4, 5, 6, 7, 8}}];
   TE = Table[
      coef = base Binomial[M3, e] pw[[3]][[Clip[M3 - e, {0, maxExp}] + 1]] UnitStep[M3 - e];
      tot = ConstantArray[0, 120];
      Do[rows = Select[degRows[[dg + 1]], M3[[#]] >= e &]; If[rows =!= {}, tot += rowDot[coef, rows]/DEN^(dg - e - sh)], {dg, e, Max[degTot]}];
      Prepend[tot, If[e == 0 && di == 0, 1, 0]], {e, 0, d}];
   Table[(-1)^e PadRight[CoefficientList[toPoly[TE[[e + 1]]], mu], 241], {e, 0, d}]];
A9list = PadRight[CoefficientList[-Ad, mu], 241];                                            (* A_9 = (-1)^9 P_9 *)
A0lists = Table[(-1)^e PadRight[CoefficientList[Pe0[[e + 1]], mu], 241], {e, 0, d}];        (* the curve at tau = 0 *)
check["the tau = 0 coefficient lists are palindromic and A_9 = -Ad", And @@ Table[A0lists[[e + 1]] === Reverse[A0lists[[e + 1]]], {e, 0, d}] && A0lists[[d + 1]] === A9list];
passOK[lists_, lab_] := check[lab <> ": ten palindromic coefficient lists, and A_9 reproduced exactly (u-independent)",
   Length[lists] == d + 1 && And @@ Table[lists[[e + 1]] === Reverse[lists[[e + 1]]], {e, 0, d}] && lists[[d + 1]] === A9list];
maxAbs[l_] := Max[Abs[N[Flatten[l], 30]]];
SeedRandom[80808];
gdirs = Table[RandomInteger[{-9, 9}, 8] + I RandomInteger[{-9, 9}, 8], {2}];
Print["  Gaussian-integer directions g (v = g/(9 s)): ", gdirs];
rouche = {};
Do[Module[{DEN = 9 s, Nvec, lists, vv},
   Nvec = 9 s cfpt + gdirs[[gi]]; vv = gdirs[[gi]]/(9 s);
   lists = passAt[Nvec, DEN, 0];
   Print["    direction ", gi, ", 1/s = ", s, ", |v|_inf = ", ScientificForm[N[Max[Abs[vv]], 3]], "   [", tm[], " s]"];
   passOK[lists, "curve pass, direction " <> ToString[gi] <> ", 1/s = " <> ToString[s]];
   AppendTo[rouche, {gi, s, vv, lists}]], {gi, 2}, {s, scInv}];
(* control at the smallest scale: the pass against the first-order prediction v . dP/du *)
Module[{samp = Last[rouche], vv, lin, diff, res, r1, r2, nv},
   vv = samp[[3]]; nv = Max[Abs[N[vv, 30]]];
   lin = Table[Sum[vv[[i]] PadRight[CoefficientList[Coefficient[D1get[i], Lam, e], mu], 241], {i, 8}], {e, 0, d}];
   diff = samp[[4]] - A0lists; res = diff - lin;
   r1 = maxAbs[res]/maxAbs[lin]; r2 = maxAbs[diff]/maxAbs[lin];
   Print["  smallest-scale pass: |P(u) - P(cfpt) - v.dP/du| / |v.dP/du| = ", ScientificForm[N[r1, 3]], "  (|v| = ", ScientificForm[N[nv, 3]], ")"];
   check["the curve pass agrees with the first-order prediction of the Phase B / e8-prep derivatives: the residual is below 1000 |v| relative to the linear term", r1 < 1000 nv];
   check["control: without the linear term the difference P(u) - P(cfpt) is NOT below that bound", r2 > 1000 nv]];
tau0 = {1, -2, 3, 1, -1, 2, 1, -1}/100000;
v0 = LW . tau0;
check["v0 = LW.tau0 is a rational vector with denominator 100000 and |v0|_inf < 10^-3", And @@ (IntegerQ[100000 #] & /@ v0) && Max[Abs[N[v0]]] < 10^-3];
Print["  tau0 = ", tau0, ";  v0 = LW.tau0 = ", v0, ",  |v0|_inf = ", N[Max[Abs[v0]], 4]];
curveAt0 = passAt[100000 cfpt + 100000 v0, 100000, 0];
Print["    curve at u0 done   [", tm[], " s]"];
passOK[curveAt0, "curve pass at u0"];
derivsAt0 = Table[Module[{lists = passAt[100000 cfpt + 100000 v0, 100000, i]},
    Print["    d_{u_", i, "} P at u0 done   [", tm[], " s]"];
    check["derivative pass i = " <> ToString[i] <> " at u0: ten palindromic lists with a vanishing Lambda^9 part",
      Length[lists] == d + 1 && And @@ Table[lists[[e + 1]] === Reverse[lists[[e + 1]]], {e, 0, d}] && lists[[d + 1]] === ConstantArray[0, 241]];
    {i, lists}], {i, {1, 2, 4, 5, 6, 7, 8}}];
(* control: the derivative passes against the Taylor data to third order *)
Module[{nv0 = Max[Abs[N[v0, 30]]], worst3 = 0, worst2 = Infinity},
   Do[Module[{i = dd[[1]], lists = dd[[2]], pred1, pred2, pred3, cub, res3, res2},
      pred1 = Table[PadRight[CoefficientList[Coefficient[D1get[i], Lam, e], mu], 241], {e, 0, d}];
      pred2 = Table[Sum[v0[[j]] PadRight[CoefficientList[Coefficient[H2get[i, j], Lam, e], mu], 241], {j, 8}], {e, 0, d}];
      cub = Table[Sum[v0[[j]] v0[[k]] PadRight[CoefficientList[Coefficient[C3get[i, j, k], Lam, e], mu], 241], {j, 8}, {k, 8}]/2, {e, 0, d}];
      res3 = lists - pred1 - pred2 - cub; res2 = lists - pred1 - pred2;
      worst3 = Max[worst3, maxAbs[res3]/maxAbs[cub]]; worst2 = Min[worst2, maxAbs[res2]/maxAbs[cub]];
      Print["    i = ", i, ":  |residual after the cubic term| / |cubic term| = ", ScientificForm[N[maxAbs[res3]/maxAbs[cub], 3]],
        ";  without the cubic term: ", ScientificForm[N[maxAbs[res2]/maxAbs[cub], 3]]]], {dd, derivsAt0}];
   check["the seven derivative passes agree with the Taylor data of e8-prep.m to third order: the residual after the cubic term is below 100 |v0| times the cubic term", worst3 < 100 nv0];
   check["control: without the cubic term the residual is NOT below that bound (the third-order data are seen)", worst2 > 100 nv0]];
Clear[nmat, M, base, degTot, degRows, pw];
Put[{"scInv" -> scInv, "gdirs" -> gdirs, "rouche" -> rouche, "tau0" -> tau0, "v0" -> v0, "curveAt0" -> curveAt0, "derivsAt0" -> derivsAt0,
   "windows" -> windows, "row1" -> row1, "A0lists" -> A0lists,
   "note" -> "thm:E8clean inputs. windows: entries {m, e, nu, nu', S} with |Delta A_e^{(m)}(mu)| <= S |v|^m max(e^{nu x}, e^{nu' x}) for |v|_inf <= 1, m = 1, 2, 3 exact, m = 4 the row bound for the order >= 4 remainder; row1: the row bound of order 1 {e, nu, nu', S}. rouche: {direction index, 1/s, v, {A_e lists}}, curveAt0 and derivsAt0: {A_e lists} at u0 = cfpt + v0 and {i, {d_{u_i} A_e lists}}; A0lists: the curve at tau = 0. Coefficient lists of length 241 in mu, Lambda-convention A_e = (-1)^e P_e."},
  outDir <> "/e8lg-asv0.m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
