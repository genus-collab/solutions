(* e7-jz-c.wls -- agent p3 (E7 large radius, workflow 1), 6 Oct 2026.  The E7 J^Z along the path, explicit constants, and the data file.
   C1  the one-variable recursion along the complex line X = xi + s d (y = e^{-s}): P(y) = sum_n P_n y^n with
          -n P_n - (h/2) [K_d(0), P_n] = (h/2) sum_{m=1}^n K_{d,m} P_{n-m},  K_d(y) = K_d(0) + sum_{g>0} <g,d> (Theta(q^g y^{<g,d>}) - 1) G_g,
       q^g = e^{2 pi i g.marks/48}, G_g = 0 (+) (C g) g^T;  delta_e(X(t)) = sum_n c_{e,n} e^{-n t}, c_{e,n} = (P_n)_{0.} (1, D_e) (points, 1_C),
       {(P_n)_{0.} (1, D_C), (P_n)_{0.} (0, -C_3.)} (omega_C).  Uniquely solvable for every n when Im h != 0.  At four h (100 digits):
       (i) CHECK: c_{e,n} = sum_{<b,d> = n} [Q^b] delta_e q^b with the exact coefficients of e7-jz-b.wls (n <= 7), to 1e-80 relative;
       (ii) CHECK: c_{e,n} = 0 for n < n_e;  (iii) NUMERICAL (illustration only): |c_{e,n}|^{1/n} up to n = 60 (the coefficients of the ODE are
       holomorphic on |y| < 1, so the radius in y is at least 1: the series converge for every t > 0), and |delta_e(X(t))| at t = 1/2 .. 8.
   C2  the explicit uniform majorant of the report (lemma (b'), exact rational constants): v = (lambda_F - lambda_F')/2 integral; the lower
       bound c_K of max_j |b_j + h v_j| / |beta| on K(R, eps) = {|h| <= R, dist(h, P_J) >= eps}; S = max_j sum_g |g_j| ||W0^-1 G_g W0||_inf;
       rho_K; sanity check of the lower bound on a grid.
   C3  writes e7-JZ-leading.m (the leading terms J_e for the bookkeeping agent) and data/e7-jz-c.m.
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
PROJ = "G:/My Drive/Projects/TypeECRC";
Print["e7-jz-c.wls   ", DateString[]];
gd = Get[PROJ <> "/scripts/data/e7/e7-group-data.m"]; {Cart, marks} = {"Cart", "marks"} /. gd;
fx = Get[PROJ <> "/work/eki/data/e7lg-fix.m"]; {lamP, lamC, pts} = {"lamP", "lamC", "pts"} /. fx;
k2 = Get[PROJ <> "/work/eki/data/e7lg-k2.m"];
dA = Get[FileNameJoin[{myDir, "data", "e7-jz-a.m"}]]; dB = Get[FileNameJoin[{myDir, "data", "e7-jz-b.m"}]];
rk = 7; nG = 48; dd = {1, 1, 1, 2, 3, 4, 5}; simple = IdentityMatrix[rk]; Cinv = Inverse[Cart];
pr[u_, v_] := u . Cart . v;
posR = dA["posRoots"]; W0 = dA["W0"]; Dyn = dA["Dynkin"]; colNames = dA["colNames"];
chk["the data of e7-jz-a (columns, W0) and e7-jz-b (coefficients through path degree " <> ToString[dB["nMax"]] <> ") are loaded and consistent",
  colNames === dB["colNames"] && Length[posR] == 63 && Det[W0] != 0 && dB["nMax"] >= 5];
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
Cm0 = Table[Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
     Do[m[[b + 1, 1]] = -nG Cart[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, g] g[[c]], {g, posR}], {c, rk}], {b, rk}]; m], {a, rk}];
K0 = Table[Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
Gm[g_] := Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[b + 1, c + 1]] = (Cart . g)[[b]] g[[c]], {b, rk}, {c, rk}]; m];
Kd0 = Sum[dd[[j]] K0[[j]], {j, rk}];
colVec = Join[Table[Prepend[Dyn[[e]], 1], {e, 6}], {Prepend[Dyn[[7]], 1]}];   (* (1, D_e) for the six points and 1_C *)
omVec = Prepend[-Cart[[3]], 0];

(* ============================== C1  the path series ============================== *)
section["C1  the one-variable recursion along the path, four values of h, 100 digits, n <= 60"];
prec = 100; nTop = 60;
pathSeries[hx_] := Module[{hv = SetPrecision[hx, prec], Kdm, P = <|0 -> IdentityMatrix[8]|>, op, rhs, X, cs},
   Kdm = Table[Sum[Module[{gdd = g . dd, s = 0}, If[Mod[m, gdd] == 0, s = 2 gdd SetPrecision[Exp[2 Pi I (m/gdd) (g . marks)/48], prec] Gm[g]]; s], {g, posR}], {m, nTop}];
   op[n_] := -n IdentityMatrix[64] - (hv/2) (KroneckerProduct[Kd0, IdentityMatrix[8]] - KroneckerProduct[IdentityMatrix[8], Transpose[Kd0]]);
   Do[rhs = (hv/2) Sum[Kdm[[m]] . P[n - m], {m, n}]; X = LinearSolve[op[n], Flatten[rhs]]; P[n] = Partition[X, 8], {n, nTop}];
   cs = Table[Join[Table[P[n][[1]] . colVec[[e]], {e, 7}], {{P[n][[1]] . colVec[[7]], P[n][[1]] . omVec}}], {n, nTop}];
   cs];
qb[b_] := Exp[2 Pi I (b . marks)/48];
exactC[e_, n_, hx_] := Module[{bs = Select[Keys[dB["coef"][[e, 2]]], # . dd == n &]},
   N[Total[Table[(dB["coef"][[e, 2]][b] /. hh -> hx) qb[b], {b, bs}]] + If[e == 8, {0, 0}, 0], prec]];
hList = {-1/50 - I, -1/20 + I/2, -1/30 + I/20, -3/10 + I/5};
rates = dB["rates"];
growth = <||>; dvals = <||>;
Do[Module[{cs = pathSeries[hx], dev, zeroOK, gr, tv},
   dev = Max[Table[Module[{sc = Max[Table[Max[Abs[Flatten[{exactC[e, n, hx]}]]], {n, dB["nMax"]}]]}, Max[Table[Max[Abs[Flatten[{cs[[n, e]]}] - Flatten[{exactC[e, n, hx]}]]], {n, dB["nMax"]}]]/sc], {e, 8}]];
   zeroOK = AllTrue[Flatten[Table[If[n < rates[[e]], Abs[Flatten[{cs[[n, e]]}]], 0], {n, 6}, {e, 8}]], # < 10^-80 &];
   Print["  h = ", ts[hx], ": max relative deviation from the exact coefficients (n <= ", dB["nMax"], "): ", e2[dev], tm[]];
   chk["h = " <> ts[hx] <> ": the path coefficients c_{e,n} of the one-variable recursion equal sum_{<b,d>=n} [Q^b] delta_e q^b from the exact multi-variable recursion (n <= " <> ToString[dB["nMax"]] <> ", all columns), to 1e-80",
    dev < 10^-80];
   chk["h = " <> ts[hx] <> ": c_{e,n} = 0 for n < n_e (rates (1,1,2,3,4,5,1,1)), to 1e-80", zeroOK];
   chk["h = " <> ts[hx] <> ": non-vacuity of the zero test: c_{e,n_e} != 0 (|c| > 1e-10) in every column", AllTrue[Range[8], Max[Abs[Flatten[{cs[[rates[[#]], #]]}]]] > 10^-10 &]];
   gr = Table[Max[Abs[Flatten[{cs[[n, e]]}]]]^(1/n), {e, 8}, {n, {20, 40, 60}}];
   Print["    |c_{e,n}|^{1/n} at n = 20, 40, 60 (NUMERICAL): ", Table[colNames[[e]] -> (NumberForm[N[#], 3] & /@ gr[[e]]), {e, 8}]];
   growth[hx] = gr;
   tv = {1/2, 1, 2, 3, 5, 8};
   dvals[hx] = Table[Table[Max[Abs[Flatten[{Sum[cs[[n, e]] Exp[-n t], {n, nTop}]}]]], {t, tv}], {e, 8}];
   Print["    |delta_e(X(t))| at t = ", tv, " (NUMERICAL, partial sums n <= 60): ", Table[colNames[[e]] -> (e2 /@ dvals[hx][[e]]), {e, 8}]];
   If[hx === hList[[1]],
    ctrl["with the phases q^g dropped (q^g -> 1) the path coefficients no longer match the exact ones",
     Module[{cs1}, cs1 = Block[{qb = (1 &)}, Table[Flatten[{exactC[2, n, hx]}], {n, 1, 3}]];
      Max[Abs[Flatten[Table[Flatten[{cs[[n, 2]]}], {n, 1, 3}]] - Flatten[cs1]]] > 10^-10]]]], {hx, hList}];

(* ============================== C2  the explicit uniform majorant ============================== *)
section["C2  explicit constants of the uniform majorant (lemma (b') of the report), exact"];
lam7 = Join[lamP, {lamC}];
vs = Flatten[Table[If[F != Fp, (lam7[[F]] - lam7[[Fp]])/2, Nothing], {F, 7}, {Fp, 7}], 1];
chk["all 42 differences v = (lambda_F - lambda_F')/2 (F != F') are nonzero integer vectors, |v|_inf in {1, 2, 3}",
  AllTrue[vs, VectorQ[#, IntegerQ] && Max[Abs[#]] > 0 &] && Union[Max[Abs[#]] & /@ vs] === {1, 2, 3}];
ctrl["with lambda_p7 replaced by lambda_p7 + alpha_7 some difference v is not integral", ! AllTrue[Flatten[Table[If[F != Fp, (ReplacePart[lam7, 6 -> lam7[[6]] + simple[[7]]][[F]] - ReplacePart[lam7, 6 -> lam7[[6]] + simple[[7]]][[Fp]])/2, Nothing], {F, 7}, {Fp, 7}], 1], VectorQ[#, IntegerQ] &]];
Gt = Table[Inverse[W0] . Gm[g] . W0, {g, posR}];
normInf[m_] := Max[Total /@ Abs[m]];
Sj = Table[Sum[Abs[posR[[i, j]]] normInf[Gt[[i]]], {i, 63}], {j, rk}]; Smax = Max[Sj];
Print["  S_j = sum_g |g_j| ||W0^-1 G_g W0||_inf: ", Sj, ";  S = ", Smax, " = ", N[Smax]];
cK[R_, eps_] := Min[1/7, Min[Table[Module[{vv = Max[Abs[v]], mu0}, mu0 = Min[1/(2 vv^2), vv eps]; If[14 R vv <= 1, 1/14, Min[1/14, mu0/(14 R vv)]]], {v, vs}]]];
rhoK[R_, eps_] := Module[{c = cK[R, eps], a, A}, a = R/c; A = 1 + a + a^2; c/(c + A R Smax)];
Do[Module[{c = cK[Rr, ee], r = rhoK[Rr, ee]},
   Print["  K(R = ", Rr, ", eps = ", ee, "): c_K = ", c, " = ", e2[c], ";  rho_K = ", e2[r], ";  the bound |delta_e| <= 7((1 - e^{-t}/rho_K)^{-7} - 1) holds for t >= log(2/rho_K) = ", N[Log[2/r], 4]]],
  {Rr, {1/2, 1}}, {ee, {1/20, 1/100}}];
(* sanity check of the lower bound max_j |b_j + h v_j| >= c_K |beta| on a grid of K(1, 1/20), |beta| <= 4, exactly (squares) *)
PJdist2[hx_] := Module[{xr = Re[hx], yi = Im[hx], cand}, cand = Union[Flatten[{Floor[2 xr]/2, Ceiling[2 xr]/2, Floor[3 xr]/3, Ceiling[3 xr]/3}]];
   cand = Select[cand, # != 0 &]; Min[Table[(xr - x)^2 + yi^2, {x, Join[cand, {1/3, -1/3, 1/2, -1/2}]}]]];
gridK = Select[Flatten[Table[a/6 + I b/6, {a, -6, 6}, {b, -6, 6}]], Abs[#]^2 <= 1 && PJdist2[#] >= 1/400 &];
bSmall = Select[Tuples[Range[0, 4], rk], 0 < Total[#] <= 4 &];
cG = cK[1, 1/20];
bMat = bSmall; tot2 = (Total /@ bMat)^2;
worst = Min[Flatten[Table[Module[{m = Transpose[Transpose[bMat] + hx v]}, Min[(Max /@ (Re[m]^2 + Im[m]^2))/tot2]], {hx, gridK}, {v, Join[vs, {ConstantArray[0, rk]}]}]]];
Print["  grid of ", Length[gridK], " exact points of K(1, 1/20), ", Length[bSmall], " multi-indices, 43 v's: min of max_j |b_j + h v_j|^2/|beta|^2 = ", N[worst, 6], " versus c_K^2 = ", N[cG^2, 6]];
chk["the lower bound max_j |b_j + h v_j| >= c_K |beta| holds at every grid point of K(1, 1/20), every v (including 0) and every |beta| <= 4 (exact)", worst >= cG^2];
ctrl["the lower bound fails at a resonance point (h = -1/3, v = (lambda_p6 - lambda_p56)/2 = 3 alpha_6, beta = alpha_6)",
  Max[Table[Abs[UnitVector[rk, 6][[j]] + (-1/3) ((lamP[[5]] - lamP[[4]])/2)[[j]]], {j, rk}]] < cG];

(* ============================== C3  the data file for the bookkeeping agent ============================== *)
section["C3  e7-JZ-leading.m"];
levels = dA["levels"]; phO = dA["phasesOverPi"]; vom = dA["varpiMinusOmega3"];
rootName[v_] := StringRiffle[Table[If[v[[k]] == 0, Nothing, If[v[[k]] == 1, "", ToString[v[[k]]] <> " "] <> "alpha_" <> ToString[k]], {k, rk}], " + "];
Gp = dA["Gp"]; wts = ("pts" /. fx)[[All, 3]];
JleadX = Join[Table[(2/hh) Exp[(hh/2) lamP[[p]] . Array[xv, rk]], {p, 6}], {(2/hh) Exp[(hh/2) lamC . Array[xv, rk]], -xv[3] Exp[(hh/2) lamC . Array[xv, rk]]}];
JleadPath = dA["JleadPath"];
cols = Table[<|"index" -> e, "name" -> colNames[[e]],
     "basisElement" -> If[e <= 6, "P_" <> ToString[e] <> " (restricts to 1 at the fixed point " <> colNames[[e]] <> ", 0 elsewhere)", If[e == 7, "1_C (restricts to 1 on C = E_3)", "omega_C (restricts to c_1(O_C(1)) on C = E_3)"]],
     "fixedComponent" -> If[e <= 6, colNames[[e]], "C = E_3"],
     "curvesThrough" -> If[e <= 6, DeleteCases[pts[[e, 2]], 0], "C = E_3 itself"],
     "curvesMeeting" -> If[e <= 6, DeleteCases[pts[[e, 2]], 0], {2, 3, 4, 7}],
     "tangentWeightsOverNu" -> If[e <= 6, pts[[e, 3]], "C pointwise fixed, normal weight 2 (N_C = O(-2))"],
     "lambda" -> If[e <= 6, lamP[[e]], lamC], "varpi" -> If[e <= 6, lamP[[e]], lamC]/2,
     "varpiMinusOmega3" -> vom[[e]], "varpiMinusOmega3Roots" -> If[vom[[e]] === ConstantArray[0, rk], "0", rootName[vom[[e]]]],
     "kappaOverKappaC" -> "e^{h <varpi_e - omega_3, X>} = (Q^{varpi_e - omega_3})^{-h}, varpi_e - omega_3 = " <> If[vom[[e]] === ConstantArray[0, rk], "0", rootName[vom[[e]]]],
     "level" -> levels[[e]], "phaseOverPi" -> phO[[e]],
     "leadingTermFormula" -> If[e <= 7, "J_e = z kappa_e^h, kappa_e^h = e^{h <varpi_e, X>} = e^{(h/2) <lambda_e, X>}", "J_omega = -x_3 kappa_C^h, x_3 = <alpha_3, X>"],
     "leadingTermX" -> JleadX[[e]], "leadingTermPath" -> JleadPath[[e]],
     "AinvPredColumn" -> If[e <= 6, "A^{-1}_{k,e} = LP[[e,k]](q) G_e(h)/z", If[e == 7, "A^{-1}_{k,1C} = (2 LW[[k]] H_{-1-h} + pi LR[[k]])/z", "A^{-1}_{k,omega} = LW[[k]]"]],
     "GammaFactor" -> If[e <= 6, Gp[[e]], If[e == 7, "2 H_{-1-h} (with LW) and pi (with LR), over z", "1"]],
     "instantonRate" -> rates[[e]],
     "leadingInstantonCoefficients" -> dB["leadCoef"][[e]],
     "leadingInstantonPath" -> dB["leadPath"][[e]],
     "polesOfCoefficients" -> dB["poles"][[e, 2]]|>, {e, 8}];
note = "E7 large-radius J-function of the minimal resolution Z of C^2/2O (agent p3, workflow e7-large-radius-wf1, 6 Oct 2026; scripts e7-jz-a/b/c.wls). " <>
   "Conventions: nu = 1, hh = hbar = h = 2/z (so z = 2/hh), q = e^{i pi hh}; X in the Cartan subalgebra of E7 (project labelling, Cart of scripts/data/e7/e7-group-data.m), " <>
   "x_k = <alpha_k, X>, Q_k = e^{-x_k}, Q^b = e^{-<b, X>}; weights in root coordinates, <lambda, X> = lambda . x. " <>
   "DEFINITION: J^Z(X, z) = z e^{tau'_X/z}(1_Z + sum_{beta != 0} e^{-<beta,X>} sum_i <phi_i/(z(z - psi))>_{0,1,beta}^{Z,Gm} phi^i) = sum_e J^Z_e e, tau'_X = -sum_k x_k phi_k " <>
   "(main_E_backup eq:E6IJZdef with the E7 data), components in the localised basis (P_1..P_6, 1_C, omega_C) of H(Z) = the column order of A^{-1}_pred in work/eki/data/e7lg-k2.m " <>
   "(P_1..P_6 = E2&E1, p1, E4&E5, E5&E6, p6, p7 as in e7lg-fix.m). Pi_k = sum_e (A^{-1})_{ke} J^Z_e defines A^{-1}; the conjecture is A^{-1} = A^{-1}_pred. " <>
   "LEADING TERMS: J_e = z kappa_e^h (six points and 1_C), J_omega = -x_3 kappa_C^h, kappa_e^h = e^{(h/2)<lambda_e, X>} with lambda_e = lamP, lamC of e7lg-fix.m; " <>
   "along X(t) = xi + t d (<alpha_j, xi> = -2 pi i marks_j/48, <alpha_j, d> = dd_j = (1,1,1,2,3,4,5)): <lambda_e/2, X(t)> = level_e t + i pi phaseOverPi_e, x_3 = t - i pi/6; " <>
   "leadingTermPath = the exact J_e(X(t)) as a function of hh and tt (z = 2/hh). " <>
   "INSTANTON CORRECTIONS (proved in REPORT.txt, lemma P3.2): J^Z_e = J_e (1 + delta_e) (points, 1_C), J^Z_omega = J_omega (1 + delta_C) + J_1C delta'_C; along the path " <>
   "delta_e(X(t)) = sum_{n >= n_e} c_{e,n}(hh) e^{-n t}, convergent for all t > 0 when hh is not in {0} U P_J, P_J = (Z/2 U Z/3) \\ {0}; n_e = instantonRate; " <>
   "leadingInstantonPath = c_{e,n_e} (for omega_C: {delta_C, delta'_C}); leadingInstantonCoefficients = [Q^b] delta_e for the multi-indices b with <b, d> = n_e. " <>
   "Bookkeeping: if T_b ~ sum_e M_{be}(hh) J_e, the GO test is R(q) M(hh) = A^{-1}_pred(hh) with the columns in this order and these J_e. " <>
   "NUMERICAL CONFIRMATION (e7-jz-d.wls, not a proof): at hh = -1/50 - i the eight cluster ray periods of work/route2e7/thim7/data/thim7-cluster.m satisfy Pi_k(t) = sum_e (A^{-1}_pred)_{ke} J^Z_e(X(t)) to <= 1e-35 relative for t = 1/4, ..., 3 (leading terms alone: O(1) off).";
Put[<|"note" -> note, "columnOrder" -> colNames, "columns" -> cols,
   "path" -> <|"marks" -> marks, "dd" -> dd, "xiRoots" -> "<alpha_j, xi> = -2 pi i marks_j/48", "x3OnPath" -> tt - I Pi/6, "Qk_on_path" -> Table[Exp[2 Pi I marks[[k]]/48] Exp[-dd[[k]] tt], {k, rk}]|>,
   "levels" -> levels, "phasesOverPi" -> phO, "kappaC" -> "kappa_C^h = e^{h <omega_3, X>}, omega_3 = (4,8,12,9,6,3,6), level 102, phase -67 pi/12",
   "resonanceSet" -> "P_J = (Z/2 U Z/3) \\ {0}; Omega = {Re h < 0} \\ P_J; min |h| on P_J = 1/3",
   "AinvPredSource" -> PROJ <> "/work/eki/data/e7lg-k2.m", "labelToCornerNumerical" ->
    "track7-events.log V4 (numerical, NOT established here): labels 4, 1 -> C (level 102); 3 -> E2&E1 (103); 3' -> E4&E5 (104); 2 -> p1 (105); 2'' -> p7 (107); 2' -> E5&E6 (110); 1' -> p6 (122)",
   "symbols" -> "hh = hbar, tt = t, xv[k] = x_k = <alpha_k, X>"|>, FileNameJoin[{myDir, "e7-JZ-leading.m"}]];
Put[<|"growth" -> growth, "dvals" -> dvals, "Sj" -> Sj, "cK" -> Table[{Rr, ee, cK[Rr, ee], rhoK[Rr, ee]}, {Rr, {1/2, 1}}, {ee, {1/20, 1/100}}]|>, FileNameJoin[{myDir, "data", "e7-jz-c.m"}]];
re = Get[FileNameJoin[{myDir, "e7-JZ-leading.m"}]];
chk["e7-JZ-leading.m reads back: 8 columns in the order of e7lg-k2.m, the leading terms along the path are those of e7-jz-a, and the note is present",
  re["columnOrder"] === Join[("ptNames" /. k2), {"1_C", "omega_C"}] && Length[re["columns"]] == 8 && (#["leadingTermPath"] & /@ re["columns"]) === JleadPath && StringQ[re["note"]]];
ctrl["the read-back comparison detects a wrong column order (reversed)", re["columnOrder"] =!= Reverse[Join[("ptNames" /. k2), {"1_C", "omega_C"}]]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
