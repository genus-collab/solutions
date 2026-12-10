(* e8-jz-c.wls -- agent p3 (E8 large radius, workflow lr8), 15 Oct 2026.  Port of work/route2e7/lr7/p3/e7-jz-c.wls to E8, with a new
   explicit majorant ALONG THE PATH (radius 1, all t > 0).
   C1  the one-variable recursion along the complex line X = xi + s d (y = e^{-s}), d = (2,1,1,2,1,1,1,3): P(y) = sum_n P_n y^n with
          -n P_n - (h/2) [K_d(0), P_n] = (h/2) sum_{m=1}^n K_{d,m} P_{n-m},  K_d(y) = K_d(0) + sum_{g>0} <g,d> (Theta(q^g y^{<g,d>}) - 1) G_g,
       q^g = e^{2 pi i g.marks/120}, G_g = 0 (+) (C g) g^T; delta_e(X(t)) = sum_n c_{e,n} e^{-n t}, c_{e,n} = (P_n)_{0.} (1, D_e) (points, 1_C),
       {(P_n)_{0.} (1, D_C), (P_n)_{0.} (0, -C_3.)} (omega_C).  At four h (100 digits):
       (i) CHECK c_{e,n} = sum_{<b,d> = n} [Q^b] delta_e q^b with the exact coefficients of e8-jz-b.wls (n <= nMax of b), to 1e-80 relative;
       (ii) CHECK c_{e,n} = 0 for n < n_e;  (iii) NUMERICAL illustration: |c_{e,n}|^{1/n} up to n = 60, |delta_e(X(t))| at t = 1/2 .. 8.
   C2  the explicit uniform majorant on polydiscs (E7's Proposition P3.3 with E8 data; exact rational constants) and its lower-bound check.
   C2p NEW: the path majorant.  In the basis W0, P~_n := W0^-1 P_n W0 satisfies the recursion with the operator X -> -(n + h(L_r - L_c)) X_rc
       - (h/2)[N_d, X] (N_d = -E_{1C,omega'}, ad_N^3 = 0, commuting with the diagonal part), so on K = {|h| <= R, dist(h, E_R) >= eps},
       E_R = {-n/DL : n >= 1, DL a nonzero level difference, n <= R|DL|}, |P~_n|_max <= (kappa/n) sum_{m=1}^n m |P~_{n-m}|_max with an explicit
       kappa, whence |P~_n|_max <= B_n, sum_n B_n y^n = exp(kappa y/(1 - y)): radius 1.  Exact constants; checked against the computed
       |P~_n|_max at the four h (NUMERICAL consistency); controls.
   C3  writes e8-JZ-leading.m (the leading terms J_e for the bookkeeping agents) and data/e8-jz-c.m.
   PASS/FAIL per check, controls that must fail, exit 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
myDir = DirectoryName[First[$ScriptCommandLine]];
baseDir = ParentDirectory[myDir]; outDir = FileNameJoin[{baseDir, "data"}];
PROJ = "G:/My Drive/Projects/TypeECRC";
Print["e8-jz-c.wls   ", DateString[]];
gd = Get[PROJ <> "/scripts/data/e8/e8-group-data.m"]; {Cart, marks} = {"Cart", "marks"} /. gd;
fx = Get[PROJ <> "/work/eki/data/e8lg-fix.m"]; {lamP, lamC, pts} = {"lamP", "lamC", "pts"} /. fx;
k2 = Get[PROJ <> "/work/eki/data/e8lg-k2.m"];
dA = Get[FileNameJoin[{outDir, "e8-jz-a.m"}]]; dB = Get[FileNameJoin[{outDir, "e8-jz-b.m"}]];
rk = 8; nG = 120; dd = {2, 1, 1, 2, 1, 1, 1, 3}; simple = IdentityMatrix[rk]; Cinv = Inverse[Cart]; np = 7; nc = 9; n2 = nc^2;
pr[u_, v_] := u . Cart . v;
posR = dA["posRoots"]; W0 = dA["W0"]; Dyn = dA["Dynkin"]; colNames = dA["colNames"]; W0i = Inverse[W0];
chk["the data of e8-jz-a (columns, W0, d) and e8-jz-b (coefficients through path degree " <> ToString[dB["nMax"]] <> ") are loaded and consistent",
  colNames === dB["colNames"] && Length[posR] == 120 && Det[W0] != 0 && dB["nMax"] >= 4 && dA["dd"] === dd && dB["dd"] === dd];
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
Cm0 = Table[Module[{m = ConstantArray[0, {nc, nc}]}, Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
     Do[m[[b + 1, 1]] = -nG Cart[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, g] g[[c]], {g, posR}], {c, rk}], {b, rk}]; m], {a, rk}];
K0 = Table[Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
Gm[g_] := Module[{m = ConstantArray[0, {nc, nc}]}, Do[m[[b + 1, c + 1]] = (Cart . g)[[b]] g[[c]], {b, rk}, {c, rk}]; m];
Kd0 = Sum[dd[[j]] K0[[j]], {j, rk}];
levAll = dA["levels"];
chk["in the basis W0, K_d(0) = diag(2 L_e) + N_d with N_d = -E_{1C,omega'} (d_3 = 1): the path operator is diagonal plus nilpotent",
  W0i . Kd0 . W0 === DiagonalMatrix[2 levAll] - ReplacePart[ConstantArray[0, {nc, nc}], {8, 9} -> 1]];
colVec = Join[Table[Prepend[Dyn[[e]], 1], {e, np}], {Prepend[Dyn[[8]], 1]}];
omVec = Prepend[-Cart[[3]], 0];
chk["row 0 of W0 is (1, ..., 1, 0): delta_e = sum_{r != omega'} (P~ - 1)_{r e}, so |c_{e,n}| <= 8 |P~_n|_max", W0[[1]] === Join[ConstantArray[1, 8], {0}]];

(* ============================== C1  the path series ============================== *)
section["C1  the one-variable recursion along the path, four values of h, 100 digits, n <= 60"];
prec = 100; nTop = 60;
pathSeries[hx_] := Module[{hv = SetPrecision[hx, prec], Kdm, P = <|0 -> IdentityMatrix[nc]|>, op, rhs, X, cs, bm},
   Kdm = Table[Sum[Module[{gdd = g . dd, s = 0}, If[Mod[m, gdd] == 0, s = 2 gdd SetPrecision[Exp[2 Pi I (m/gdd) (g . marks)/nG], prec] Gm[g]]; s], {g, posR}], {m, nTop}];
   op[n_] := -n IdentityMatrix[n2] - (hv/2) (KroneckerProduct[Kd0, IdentityMatrix[nc]] - KroneckerProduct[IdentityMatrix[nc], Transpose[Kd0]]);
   Do[rhs = (hv/2) Sum[Kdm[[m]] . P[n - m], {m, n}]; X = LinearSolve[op[n], Flatten[rhs]]; P[n] = Partition[X, nc], {n, nTop}];
   cs = Table[Join[Table[P[n][[1]] . colVec[[e]], {e, 8}], {{P[n][[1]] . colVec[[8]], P[n][[1]] . omVec}}], {n, nTop}];
   bm = Table[Max[Abs[W0i . P[n] . W0]], {n, nTop}];
   {cs, bm}];
qb[b_] := Exp[2 Pi I (b . marks)/nG];
exactC[e_, n_, hx_] := Module[{bs = Select[Keys[dB["coef"][[e, 2]]], # . dd == n &]},
   N[Total[Table[(dB["coef"][[e, 2]][b] /. hh -> hx) qb[b], {b, bs}]] + If[e == nc, {0, 0}, 0], prec]];
hList = {-1/50 - I, -1/20 + I/2, -1/30 + I/20, -3/10 + I/5};
rates = dB["rates"];
growth = <||>; dvals = <||>; bmax = <||>;
Do[Module[{res = pathSeries[hx], cs, dev, zeroOK, gr, tv},
   cs = res[[1]]; bmax[hx] = res[[2]];
   dev = Max[Table[Module[{sc = Max[Table[Max[Abs[Flatten[{exactC[e, n, hx]}]]], {n, dB["nMax"]}]]}, Max[Table[Max[Abs[Flatten[{cs[[n, e]]}] - Flatten[{exactC[e, n, hx]}]]], {n, dB["nMax"]}]]/sc], {e, nc}]];
   zeroOK = AllTrue[Flatten[Table[If[n < rates[[e]], Abs[Flatten[{cs[[n, e]]}]], 0], {n, 4}, {e, nc}]], # < 10^-80 &];
   Print["  h = ", ts[hx], ": max relative deviation from the exact coefficients (n <= ", dB["nMax"], "): ", e2[dev], tm[]];
   chk["h = " <> ts[hx] <> ": the path coefficients c_{e,n} of the one-variable recursion equal sum_{<b,d>=n} [Q^b] delta_e q^b from the exact multi-variable recursion (n <= " <> ToString[dB["nMax"]] <> ", all nine columns), to 1e-80",
    dev < 10^-80];
   chk["h = " <> ts[hx] <> ": c_{e,n} = 0 for n < n_e (rates (1,2,1,1,1,1,3,1,1)), to 1e-80", zeroOK];
   chk["h = " <> ts[hx] <> ": non-vacuity of the zero test: c_{e,n_e} != 0 (|c| > 1e-10) in every column", AllTrue[Range[nc], Max[Abs[Flatten[{cs[[rates[[#]], #]]}]]] > 10^-10 &]];
   gr = Table[Max[Abs[Flatten[{cs[[n, e]]}]]]^(1/n), {e, nc}, {n, {20, 40, 60}}];
   Print["    |c_{e,n}|^{1/n} at n = 20, 40, 60 (NUMERICAL): ", Table[colNames[[e]] -> (NumberForm[N[#], 3] & /@ gr[[e]]), {e, nc}]];
   growth[hx] = gr;
   tv = {1/2, 1, 2, 3, 5, 8};
   dvals[hx] = Table[Table[Max[Abs[Flatten[{Sum[cs[[n, e]] Exp[-n t], {n, nTop}]}]]], {t, tv}], {e, nc}];
   Print["    |delta_e(X(t))| at t = ", tv, " (NUMERICAL, partial sums n <= 60): ", Table[colNames[[e]] -> (e2 /@ dvals[hx][[e]]), {e, nc}]];
   If[hx === hList[[1]],
    ctrl["with the phases q^g dropped (q^g -> 1) the path coefficients no longer match the exact ones",
     Module[{cs1}, cs1 = Block[{qb = (1 &)}, Table[Flatten[{exactC[1, n, hx]}], {n, 1, 3}]];
      Max[Abs[Flatten[Table[Flatten[{cs[[n, 1]]}], {n, 1, 3}]] - Flatten[cs1]]] > 10^-10]]]], {hx, hList}];

(* ============================== C2  the explicit uniform majorant on polydiscs ============================== *)
section["C2  explicit constants of the uniform polydisc majorant (Proposition P3.3 of the report), exact"];
lam8 = Join[lamP, {lamC}];
vs = Flatten[Table[If[F != Fp, (lam8[[F]] - lam8[[Fp]])/2, Nothing], {F, 8}, {Fp, 8}], 1];
Print["  |v|_inf over the 56 differences: ", Union[Max[Abs[#]] & /@ vs]];
chk["all 56 differences v = (lambda_F - lambda_F')/2 (F != F') are nonzero integer vectors, |v|_inf in {1, 2, 3, 4}",
  Length[vs] == 56 && AllTrue[vs, VectorQ[#, IntegerQ] && Max[Abs[#]] > 0 &] && Union[Max[Abs[#]] & /@ vs] === {1, 2, 3, 4}];
ctrl["with lambda_p7 replaced by lambda_p7 + alpha_7 some difference v is not integral", ! AllTrue[Flatten[Table[If[F != Fp, (ReplacePart[lam8, 6 -> lam8[[6]] + simple[[7]]][[F]] - ReplacePart[lam8, 6 -> lam8[[6]] + simple[[7]]][[Fp]])/2, Nothing], {F, 8}, {Fp, 8}], 1], VectorQ[#, IntegerQ] &]];
Gt = Table[W0i . Gm[g] . W0, {g, posR}];
normInf[m_] := Max[Total /@ Abs[m]];
nG1 = normInf /@ Gt;
Sj = Table[Sum[Abs[posR[[i, j]]] nG1[[i]], {i, 120}], {j, rk}]; Smax = Max[Sj];
Print["  S_j = sum_g |g_j| ||W0^-1 G_g W0||_inf: ", Sj, ";  S = ", Smax, " = ", N[Smax]];
cK[R_, eps_] := Min[1/rk, Min[Table[Module[{vv = Max[Abs[v]], mu0}, mu0 = Min[1/(2 vv^2), vv eps]; If[2 rk R vv <= 1, 1/(2 rk), Min[1/(2 rk), mu0/(2 rk R vv)]]], {v, vs}]]];
rhoK[R_, eps_] := Module[{c = cK[R, eps], a, A}, a = R/c; A = 1 + a + a^2; c/(c + A R Smax)];
cKtab = Table[{Rr, ee, cK[Rr, ee], rhoK[Rr, ee]}, {Rr, {1/2, 1}}, {ee, {1/20, 1/100}}];
Do[Module[{c = row[[3]], r = row[[4]]},
   Print["  K(R = ", row[[1]], ", eps = ", row[[2]], "): c_K = ", c, " = ", e2[c], ";  rho_K = ", e2[r], ";  |delta_e| <= 8((1 - m/rho_K)^{-8} - 1) for max|Q_k| = m < rho_K; along the path m = e^{-t} needs t >= log(2/rho_K) = ", N[Log[2/r], 4]]],
  {row, Flatten[cKtab, 1]}];
chk["the polydisc constants are positive exact rationals (c_K, rho_K for K(1/2, 1/20), K(1/2, 1/100), K(1, 1/20), K(1, 1/100))",
  AllTrue[Flatten[cKtab[[All, All, 3 ;; 4]]], Head[#] === Rational && # > 0 &]];
PJdist2[hx_] := Module[{xr = Re[hx], yi = Im[hx], cand}, cand = Union[Flatten[{Floor[3 xr]/3, Ceiling[3 xr]/3, Floor[4 xr]/4, Ceiling[4 xr]/4}]];
   cand = Select[cand, # != 0 &]; Min[Table[(xr - x)^2 + yi^2, {x, Join[cand, {1/3, -1/3, 1/4, -1/4}]}]]];
gridK = Select[Flatten[Table[a/6 + I b/6, {a, -6, 6}, {b, -6, 6}]], Abs[#]^2 <= 1 && PJdist2[#] >= 1/400 &];
bSmall = Select[Tuples[Range[0, 4], rk], 0 < Total[#] <= 4 &];
cG = cK[1, 1/20];
bMat = bSmall; tot2 = (Total /@ bMat)^2;
worst = Min[Flatten[Table[Module[{m = Transpose[Transpose[bMat] + hx v]}, Min[(Max /@ (Re[m]^2 + Im[m]^2))/tot2]], {hx, gridK}, {v, Join[vs, {ConstantArray[0, rk]}]}]]];
Print["  grid of ", Length[gridK], " exact points of K(1, 1/20), ", Length[bSmall], " multi-indices, 57 v's: min of max_j |b_j + h v_j|^2/|beta|^2 = ", N[worst, 6], " versus c_K^2 = ", N[cG^2, 6], tm[]];
chk["the lower bound max_j |b_j + h v_j| >= c_K |beta| holds at every grid point of K(1, 1/20), every v (including 0) and every |beta| <= 4 (exact)", worst >= cG^2];
ctrl["the lower bound fails at a resonance point (h = -1/4, v = (lambda_p7 - lambda_E67)/2 = 4 alpha_7, beta = alpha_7; run 1 had the sign of v reversed)",
  Max[Table[Abs[UnitVector[rk, 7][[j]] + (-1/4) ((lamP[[6]] - lamP[[5]])/2)[[j]]], {j, rk}]] < cG];

(* ============================== C2p  the path majorant ============================== *)
section["C2p  the explicit majorant along the path (radius 1 in y = e^{-t}), exact constants"];
dLev = DeleteCases[dA["levelDiffs"], 0]; dMax = Max[Abs[dLev]];
Print["  nonzero level differences DL: ", dLev, ";  max |DL| = ", dMax];
(* N_e := sum over the roots g with <g,d> = e of ||W0^-1 G_g W0||_inf; ||K~_{d,m}||_inf <= k_m := 2 sum_{e | m} e N_e; tau := sup_m k_m/m *)
gdV = posR . dd; eMax = Max[gdV];
Ne = Table[Total[Pick[nG1, gdV, e]], {e, eMax}];
fm[m_] := 2 Sum[If[Mod[m, e] == 0, e Ne[[e]]/m, 0], {e, eMax}];
tau = Max[Max[Table[fm[m], {m, eMax}]], 2 Sum[e Ne[[e]], {e, eMax}]/(eMax + 1)];
Print["  max <g, d> = ", eMax, ";  tau = sup_m k_m/m <= ", tau, " = ", N[tau], "  (k_m/m for m <= ", eMax, " exactly; for m > ", eMax, " bounded by 2 sum_e e N_e/", eMax + 1, ")"];
chk["tau is a positive rational, and k_m/m <= tau for m = 1 .. 500 (exact)", Head[tau] === Rational && tau > 0 && AllTrue[Range[500], fm[#] <= tau &]];
sLow[n_, R_, eps_] := Min[n, Min[Table[If[n <= R Abs[DL], Abs[DL] eps, n - R Abs[DL]], {DL, dLev}]]];
kapN[n_, R_, eps_] := Module[{s = sLow[n, R, eps]}, n (1 + R/s + R^2/s^2) R tau/(2 s)];
kapK[R_, eps_] := Module[{nCut = Ceiling[2 dMax R] + 1}, Max[Table[kapN[n, R, eps], {n, 1, nCut}]]];
(* for n > 2 dMax R: sLow = n - dMax R (all DL), and n (1 + R/s + R^2/s^2)/s is decreasing in n, so the max over n <= nCut is the sup *)
chk["for n > 2 dMax R the lower bound is n - dMax R and kapN is decreasing (checked exactly for R = 1, 11/10, n up to 400)",
  AllTrue[{1, 11/10}, Function[R, AllTrue[Range[Ceiling[2 dMax R] + 1, 400], sLow[#, R, 1/20] == # - dMax R && kapN[# + 1, R, 1/20] <= kapN[#, R, 1/20] &]]]];
kTab = Table[{Rr, ee, kapK[Rr, ee]}, {Rr, {1/2, 1, 11/10}}, {ee, {1/20, 1/100}}];
Do[Print["  K(R = ", row[[1]], ", eps = ", row[[2]], ") (dist(h, E_R) >= eps): kappa = ", e2[row[[3]]], ";  |delta_e(X(t))| <= 8 (e^{-t}/r)^{n_e} exp(kappa r/(1 - r)) for e^{-t} <= r < 1; with r = 1/(1 + kappa): the bound is < 1 once e^{-t} < (1 + kappa)^{-1} (8 e)^{-1}, i.e. t > ",
   N[Log[8 E (1 + row[[3]])], 4]], {row, Flatten[kTab, 1]}];
(* E_R: path resonance points; their distance from h *)
ERset[R_] := Union[Flatten[Table[If[n <= R Abs[DL], -n/DL, Nothing], {DL, dLev}, {n, 1, Floor[R dMax]}]]];
Print["  E_1 (path resonance points, |h| <= 1): ", Length[ERset[1]], " points, e.g. ", Take[ERset[1], UpTo[12]]];
chk["E_1 (the path resonance points with |h| <= 1) is real and finite and contains (Z/3 u Z/4) n [-1, 1] minus 0: the points of P_J are path resonance points too", SubsetQ[ERset[1], Select[Range[-1, 1, 1/12], # != 0 && (IntegerQ[3 #] || IntegerQ[4 #]) &]]];
(* consistency: the computed |P~_n|_max at the four h of C1 lie below the majorant B_n with kappa for K = {h} *)
Bser[kap_, nn_] := Module[{B = ConstantArray[0, nn + 1]}, B[[1]] = 1; Do[B[[n + 1]] = kap/n Sum[m B[[n - m + 1]], {m, 1, n}], {n, 1, nn}]; Rest[B]];
okMaj = Table[Module[{R = Abs[hx], eps, kap, B, er}, er = ERset[Ceiling[10 Abs[hx]]/10];
    eps = Min[Abs[hx - #] & /@ Join[er, {10^6}]]; R = Ceiling[10 Abs[hx]]/10; eps = Floor[1000 N[eps]]/1000;
    kap = kapK[R, eps]; B = N[Bser[kap, nTop], 30];
    Print["  h = ", ts[hx], ": R = ", R, ", eps = ", eps, ", kappa = ", e2[kap], ";  max_n |P~_n|_max/B_n = ", e2[Max[bmax[hx]/B]]];
    AllTrue[Range[nTop], bmax[hx][[#]] <= B[[#]] &]], {hx, hList}];
chk["NUMERICAL consistency: at the four h of C1 the computed |P~_n|_max (n <= 60) lie below the majorant coefficients B_n of exp(kappa y/(1 - y))", AllTrue[okMaj, TrueQ]];
ctrl["the path recursion is singular at a path resonance point that is NOT in P_J (h = -1/11: DL = 11 between C and p7, n = 1)",
  ! (IntegerQ[3 (-1/11)] || IntegerQ[4 (-1/11)]) && MatrixRank[-1 IdentityMatrix[n2] - (-1/11/2) (KroneckerProduct[Kd0, IdentityMatrix[nc]] - KroneckerProduct[IdentityMatrix[nc], Transpose[Kd0]])] < n2];
ctrl["the lower bound sLow is violated at h = -1/11 (so the exclusion of E_R is needed): |1 + h DL| = 0 < sLow(1, 1, 1/20)", Abs[1 + (-1/11) 11] < sLow[1, 1, 1/20]];

(* ============================== C3  the data file for the bookkeeping agents ============================== *)
section["C3  e8-JZ-leading.m"];
levels = dA["levels"]; phO = dA["phasesOverPi"]; vom = dA["varpiMinusOmega3"];
rootName[v_] := StringRiffle[Table[If[v[[k]] == 0, Nothing, If[v[[k]] == 1, "", ToString[v[[k]]] <> " "] <> "alpha_" <> ToString[k]], {k, rk}], " + "];
Gp = dA["Gp"]; wts = ("pts" /. fx)[[All, 3]];
JleadX = Join[Table[(2/hh) Exp[(hh/2) lamP[[p]] . Array[xv, rk]], {p, np}], {(2/hh) Exp[(hh/2) lamC . Array[xv, rk]], -xv[3] Exp[(hh/2) lamC . Array[xv, rk]]}];
JleadPath = dA["JleadPath"];
cols = Table[<|"index" -> e, "name" -> colNames[[e]],
     "basisElement" -> If[e <= np, "P_" <> ToString[e] <> " (restricts to 1 at the fixed point " <> colNames[[e]] <> ", 0 elsewhere)", If[e == 8, "1_C (restricts to 1 on C = E_3)", "omega_C (restricts to c_1(O_C(1)) on C = E_3)"]],
     "fixedComponent" -> If[e <= np, colNames[[e]], "C = E_3"],
     "curvesThrough" -> If[e <= np, DeleteCases[pts[[e, 2]], 0], "C = E_3 itself"],
     "curvesMeeting" -> If[e <= np, DeleteCases[pts[[e, 2]], 0], {2, 3, 4, 8}],
     "tangentWeightsOverNu" -> If[e <= np, pts[[e, 3]], "C pointwise fixed, normal weight 2 (N_C = O(-2))"],
     "lambda" -> If[e <= np, lamP[[e]], lamC], "varpi" -> If[e <= np, lamP[[e]], lamC]/2,
     "varpiMinusOmega3" -> vom[[e]], "varpiMinusOmega3Roots" -> If[vom[[e]] === ConstantArray[0, rk], "0", rootName[vom[[e]]]],
     "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - omega_3})^{-h}, varpi_e - omega_3 = " <> If[vom[[e]] === ConstantArray[0, rk], "0", rootName[vom[[e]]]],
     "level" -> levels[[e]], "phaseOverPi" -> phO[[e]],
     "leadingTermFormula" -> If[e <= 8, "J_e = z kappa_e^h, kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", "J_omega = -x_3 kappa_C^h, x_3 = <alpha_3, X>"],
     "leadingTermX" -> JleadX[[e]], "leadingTermPath" -> JleadPath[[e]],
     "AinvPredColumn" -> If[e <= np, "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", If[e == 8, "A^{-1}_{k,1C} = (2 LW[[k]] H_{-1-h} + pi LR[[k]])/z", "A^{-1}_{k,omega} = LW[[k]]"]],
     "GammaFactor" -> If[e <= np, Gp[[e]], If[e == 8, "2 H_{-1-h} (with LW) and pi (with LR), over z", "1"]],
     "instantonRate" -> rates[[e]],
     "leadingInstantonCoefficients" -> dB["leadCoef"][[e]],
     "leadingInstantonPath" -> dB["leadPath"][[e]],
     "polesOfCoefficients" -> dB["poles"][[e, 2]]|>, {e, nc}];
note = "E8 large-radius J-function of the minimal resolution Z of C^2/2I (agent p3, workflow lr8, 15 Oct 2026; scripts e8-jz-a/b/c.wls; E8 port of the E7 file work/route2e7/lr7/p3/e7-JZ-leading.m, same keys). " <>
   "Conventions: nu = 1, hh = hbar = h = 2/z (so z = 2/hh), q = e^{i pi hh}; X in the Cartan subalgebra of E8 (project labelling, Cart of scripts/data/e8/e8-group-data.m: chain 1-..-7, node 8 on 3), " <>
   "x_k = <alpha_k, X>, Q_k = e^{-x_k}, Q^b = e^{-<b, X>}; weights in root coordinates, <lambda, X> = lambda . x. " <>
   "DEFINITION: J^Z(X, z) = z e^{tau'_X/z}(1_Z + sum_{beta != 0} e^{-<beta,X>} sum_i <phi_i/(z(z - psi))>_{0,1,beta}^{Z,Gm} phi^i) = sum_e J^Z_e e, tau'_X = -sum_k x_k phi_k " <>
   "(main_E_backup eq:E6IJZdef with the E8 data), components in the localised basis (P_1..P_7, 1_C, omega_C) of H(Z) = the column order of A^{-1}_pred in work/eki/data/e8lg-k2.m " <>
   "(P_1..P_7 = E2&E1, p1, E4&E5, E5&E6, E6&E7, p7, p8 as in e8lg-fix.m). Pi_k = sum_e (A^{-1})_{ke} J^Z_e defines A^{-1}; the conjecture is A^{-1} = A^{-1}_pred. " <>
   "LEADING TERMS: J_e = z kappa_e^h (seven points and 1_C), J_omega = -x_3 kappa_C^h, kappa_e^h = e^{(h/2)<lambda_e, X>} with lambda_e = lamP, lamC of e8lg-fix.m (lambda/2 = varpi = the stage-0 corner vectors; kappa_e^h = (the stage-0 kappa_p)^h); " <>
   "along X(t) = xi + t d (<alpha_j, xi> = -2 pi i marks_j/120, marks = (2,4,6,5,4,3,2,3), <alpha_j, d> = dd_j = (2,1,1,2,1,1,1,3)): <lambda_e/2, X(t)> = level_e t + i pi phaseOverPi_e, x_3 = t - i pi/10; " <>
   "leadingTermPath = the exact J_e(X(t)) as a function of hh and tt (z = 2/hh). Levels: C 199 (1_C, omega_C), E2&E1 200, E4&E5 201, p8 202, E5&E6 203, p1 204, E6&E7 206, p7 210 (spread 11, all point levels distinct and > 199). " <>
   "INSTANTON CORRECTIONS (proved in REPORT.txt, Lemma P3.2): J^Z_e = J_e (1 + delta_e) (points, 1_C), J^Z_omega = J_omega (1 + delta_C) + J_1C delta'_C; along the path " <>
   "delta_e(X(t)) = sum_{n >= n_e} c_{e,n}(hh) e^{-n t}, convergent for all t > 0 when hh is not in {0} U P_J, P_J = (Z/3 U Z/4) \\ {0}; n_e = instantonRate = (1,2,1,1,1,1,3,1,1); " <>
   "leadingInstantonPath = c_{e,n_e} (for omega_C: {delta_C, delta'_C}); leadingInstantonCoefficients = [Q^b] delta_e for the multi-indices b with <b, d> = n_e. " <>
   "Explicit path bound (Proposition P3.5): for h in K = {|h| <= R, dist(h, E_R) >= eps}, |delta_e(X(t))| <= 8 (e^{-t}/r)^{n_e} exp(kappa_K r/(1 - r)) for e^{-t} <= r < 1 (key pathMajorant). " <>
   "Bookkeeping: if T_b ~ sum_e M_{be}(hh) J_e, the GO test is R(q) M(hh) = A^{-1}_pred(hh) with the columns in this order and these J_e; leading large-radius form of Pi_k: sum_p LP[[p,k]] G_p kappa_p^h + kappa_C^h ((2 LW_k H_{-1-h} + pi LR_k) - LW_k x_3) (z-free). " <>
   "NOT INCLUDED: no numerical comparison with E8 thimble periods (V-d, deferred by D-6); the corner labels of the track are not established here (stage A / C2).";
Put[<|"note" -> note, "columnOrder" -> colNames, "columns" -> cols,
   "path" -> <|"marks" -> marks, "dd" -> dd, "xiRoots" -> "<alpha_j, xi> = -2 pi i marks_j/120", "x3OnPath" -> tt - I Pi/10, "Qk_on_path" -> Table[Exp[2 Pi I marks[[k]]/nG] Exp[-dd[[k]] tt], {k, rk}]|>,
   "levels" -> levels, "phasesOverPi" -> phO, "kappaC" -> "kappa_C^h = e^{h <omega_3, X>}, omega_3 = (10,20,30,24,18,12,6,15), level 199, phase -113 pi/12",
   "resonanceSet" -> "P_J = (Z/3 U Z/4) \\ {0}; Omega = {Re h < 0} \\ P_J; min |h| on P_J = 1/4",
   "PiLeadingForm" -> "Pi_k ~ sum_{p=1..7} LP[[p,k]](q) G_p(h) kappa_p^h + kappa_C^h ((2 LW[[k]] H_{-1-h} + pi LR[[k]]) - LW[[k]] x_3), times (1 + O(e^{-t})) column by column",
   "pathMajorant" -> <|"formula" -> "|delta_e(X(t))| <= 8 sum_{n >= n_e} B_n e^{-n t} <= 8 (e^{-t}/r)^{n_e} exp(kappa r/(1-r)), sum B_n y^n = exp(kappa y/(1-y))",
      "tau" -> tau, "kappaTable" -> kTab, "ER" -> "E_R = {-n/DL : n >= 1, DL a nonzero level difference, n <= R |DL|} (finite, real)"|>,
   "polydiscMajorant" -> <|"S" -> Smax, "cKrhoK" -> cKtab|>,
   "AinvPredSource" -> PROJ <> "/work/eki/data/e8lg-k2.m (sha256 75efd75d...)",
   "labelToCornerNumerical" -> "not established here (stage-0 skeleton labelPatternMcKay = PREDICTION; the track's corner labels are NUM at t = 20 and certified only by C2)",
   "symbols" -> "hh = hbar, tt = t, xv[k] = x_k = <alpha_k, X>"|>, FileNameJoin[{baseDir, "e8-JZ-leading.m"}]];
Put[<|"growth" -> growth, "dvals" -> dvals, "bmax" -> bmax, "Sj" -> Sj, "cK" -> cKtab, "kappa" -> kTab, "tau" -> tau, "Ne" -> Ne,
   "note" -> "e8-jz-c.wls output: NUMERICAL growth of the path coefficients, |delta_e(X(t))| partial sums, |P~_n|_max at the four h; exact majorant constants"|>, FileNameJoin[{outDir, "e8-jz-c.m"}]];
re = Get[FileNameJoin[{baseDir, "e8-JZ-leading.m"}]];
chk["e8-JZ-leading.m reads back: 9 columns in the order of e8lg-k2.m, the leading terms along the path are those of e8-jz-a, and the note is present",
  re["columnOrder"] === Join[("ptNames" /. k2), {"1_C", "omega_C"}] && Length[re["columns"]] == nc && (#["leadingTermPath"] & /@ re["columns"]) === JleadPath && StringQ[re["note"]]];
ctrl["the read-back comparison detects a wrong column order (reversed)", re["columnOrder"] =!= Reverse[Join[("ptNames" /. k2), {"1_C", "omega_C"}]]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
