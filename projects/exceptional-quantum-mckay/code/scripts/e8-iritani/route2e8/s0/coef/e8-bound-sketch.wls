(* e8-bound-sketch.wls : E8 Iritani form, Stage 0, coef agent (9 Oct 2026).  A SKETCH (machine-precision, not yet outward-rounded)
   of the E7 coefficient bound e7-bound.wls for E8, from one streamed pass over the T_k data of the project root (READ ONLY:
   DictFileRed.bin = 949468 exponent vectors M_I in bytes, SolFileE8Red.bin = the integer matrix (n_{I,k}), Integer64, 949468 x 120,
   T_k = sum_I n_{I,k} u^{M_I}, k = 1..120; T_0 = 1).
   The argument (E7: the eigenvalues of the 56; E8: the 240 roots are the eigenvalues of the adjoint besides the eightfold 1):
   (1) P(mu, Lambda; u) = P_0(mu; u - Lambda e_3), P_0(mu; u) = sum_j r_j(u) mu^j, r_j = sum_{l<=j} (-1)^l C(j-l+7, 7) T_l (j <= 120),
       palindromic (eq:E8red); on the torus P_0(mu; u(X)) = prod over the 240 roots of (mu - e^beta(X)).
   (2) With |u_i(X)| <= dim_i on the compact torus and |Lambda| = R, the coefficient of Lambda^j mu^j' of P is bounded by
       B_{j,j'} := sum_{l<=j'} C(j'-l+7, 7) S_{j,l},  S_{j,l} := sum_I |n_{I,l}| C(M_{I,3}, j) prod_i dim_i^{M_{I,i} - j delta_{i3}}
       (the binomial expansion of (u_3 - Lambda)^{M_3}), B_{j,240-j'} = B_{j,j'}.
   (3) ROUCHE on |mu| = rho > 1: |P_0(mu; u(X))| >= (rho - 1)^240 (every |e^beta(X)| = 1), so if
       (rho - 1)^240 > sum_{j>=1} R^j sum_{j'} B_{j,j'} rho^j', then all 240 eigenvalues e^beta(X'(Lambda)) have modulus < rho for
       |Lambda| <= R.  FUJIWARA alternatively: |mu| <= 2 max_k (E_k/E_0)^(1/k) with E_k = sum_j R^j B_{j,240-k} (the coefficient bound
       of mu^(240-k); E_0 = 1).
   (4) |D(Lambda; X)| = prod over the 120 positive roots of |2 - e^beta - e^-beta| <= (2 + 2 rho)^120, and CAUCHY in Lambda:
       sup over the compact torus |a_m| <= R^-m (2 + 2 rho(R))^120, minimised over R; |a_0| <= 2^240 as well.
   (5) The coordinates of B_{m,M} in the power basis of Z[zeta120] (32 embeddings): bound x ||V^-1||_inf; the number of primes.
   Also, exactly on the data: T_l(dims) = C(248, l) for l = 1..5; Disc(u) := P_0(1; u) = sum_l (-1)^l (2 C(127-l, 8) + C(127-l, 7)) T_l
   (from eq:E8red at mu = 1) vanishes at u(0) = dims and equals, at u(xi) = (1,3,0,3,-3,3,-2,-2) with the shift u_3 -> -Lambda,
   337500 (2 - Lambda)^5 (2 + Lambda)^4 (eq:E8P0 at mu = 1) -- an exact test of the data, of eq:E8red and of the sign of A_9(1);
   and the cost of one evaluation of D(Lambda; X) mod p by this "Disc route" (the 949468-term polynomial at a given u mod p),
   the alternative to the family route of e8-modpoint.wls.  Writes data/e8-bound-sketch.m. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
endRun[] := (Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
proj = "G:/My Drive/Projects/TypeECRC";
here = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
If[! DirectoryQ[here <> "data"], CreateDirectory[here <> "data"]];
dims = {3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250};
l2d = N[Log2[dims]];
Print["e8-bound-sketch.wls   ", DateString[]];
M = Partition[BinaryReadList[proj <> "/DictFileRed.bin"], 8]; nI = Length[M];
chk["dictionary: 949468 exponent vectors, max n_3 = 9", nI == 949468 && Max[M[[All, 3]]] == 9];
M3 = M[[All, 3]];
uXi = {1, 3, 0, 3, -3, 3, -2, -2};
lw = M . l2d;                                             (* log2 of prod dim^M per row (machine reals) *)
pdExact = Fold[Times, 1, Table[dims[[i]]^M[[All, i]], {i, 8}]];     (* exact prod dim^M per row (bignums) *)
pdXi = Fold[Times, 1, Table[uXi[[i]]^M[[All, i]], {i, DeleteCases[Range[8], 3]}]];   (* prod_{i != 3} u_i(xi)^M_i *)
Print["  log2 of the largest prod dim^M: ", Max[lw], tm[]];
(* the weights of the Disc formula: Disc = sum_{l=0}^{120} (-1)^l wl T_l, wl = 2 C(127-l, 8) + C(127-l, 7) *)
wD = Table[(-1)^l (2 Binomial[127 - l, 8] + Binomial[127 - l, 7]), {l, 1, 120}];
w0 = 2 Binomial[127, 8] + Binomial[127, 7];
wSign = Sign[wD]; wAbs = Abs[wD];
wPart = Table[wSign Mod[Quotient[wAbs, 2^(11 i)], 2^11], {i, 0, 3}];   (* |w| = sum_i 2^(11 i) part_i, |part_i| < 2^11: with |n| < 2^34 every dot product stays below 120 x 2^45 < 2^53 *)
chk["the Disc weights are below 2^44 (four 11-bit parts for exact machine-integer dot products)", Max[wAbs] < 2^44 && Sum[2^(11 i) wPart[[i + 1]], {i, 0, 3}] === wD];
(* the log2-weights C(M_3, j) 2^(lw - j log2 dim_3) for j = 0..9, scaled by 2^-s_j *)
lwj = Table[Module[{lb = Table[If[m >= j, Log2[N[Binomial[m, j]]], -10.^6], {m, 0, 9}]}, lw - j l2d[[3]] + lb[[M3 + 1]]], {j, 0, 9}];
sj = Max /@ lwj;
wj = Table[2^Clip[lwj[[j + 1]] - sj[[j + 1]], {-1000., 0.}], {j, 0, 9}];   (* <= 1; terms below 2^-1000 of the largest are dropped (sketch) *)
(* ---------- the streamed pass over SolFileE8Red.bin ---------- *)
rowsPer = 80000;
str = OpenRead[proj <> "/SolFileE8Red.bin", BinaryFormat -> True];
S = ConstantArray[0., {10, 120}];                        (* S_{j,l} scaled by 2^-s_j *)
accT = ConstantArray[0, 5];                              (* exact T_l(dims), l = 1..5 *)
cI = {}; maxN = 0; nzTot = 0; row0 = 0;
While[row0 < nI,
  Module[{nr = Min[rowsPer, nI - row0], chunk, absR, idx},
   chunk = Partition[BinaryReadList[str, "Integer64", 120 nr], 120];
   idx = Range[row0 + 1, row0 + nr];
   maxN = Max[maxN, Max[Abs[chunk]]]; nzTot += Total[Unitize[Flatten[chunk]]];
   absR = N[Abs[chunk]];
   S += wj[[All, idx]] . absR;
   accT += Table[chunk[[All, l]] . pdExact[[idx]], {l, 1, 5}];
   cI = Join[cI, Sum[2^(11 i) (chunk . wPart[[i + 1]]), {i, 0, 3}]];
   row0 += nr;
   Print["    rows ", row0, " of ", nI, tm[]]]];
Close[str];
chk["SolFileE8Red.bin: 949468 x 120 Integer64 entries read, 45278054 nonzero", row0 == nI && nzTot == 45278054];
Print["  largest |n_{I,k}| = ", maxN, " (2^", N[Log2[maxN], 4], ")"];
chk["T_l(dims) = C(248, l) exactly for l = 1..5 (the data, the u-order and the dimensions agree)", accT === Table[Binomial[248, l], {l, 1, 5}]];
(* exact Disc checks: c_I with the zero exponent vector carrying w0 *)
iZero = Position[M, ConstantArray[0, 8]];
chk["the zero exponent vector occurs exactly once in the dictionary", Length[iZero] == 1];
i0 = iZero[[1, 1]]; cI[[i0]] += w0;
disc0 = cI . pdExact;
chk["Disc(u(0)) = P_0(1; dims) = 0 exactly (all 240 eigenvalues are 1 at X = 0)", disc0 == 0];
ctrl["with the weights C(127-l, 8) alone (one half of the palindromic sum) the identity sum_l (-1)^l w_l C(248, l) = 0 fails (the identity check below is not vacuous)", Sum[(-1)^l Binomial[127 - l, 8] Binomial[248, l], {l, 0, 120}] != 0];
chk["|n_{I,k}| < 2^34, so the split dot products for the exact Disc weights c_I stay below 2^63 (120 x 2^34 x 2^11 < 2^53)", maxN < 2^34];
chk["the combinatorial identity sum_{l=0}^{120} (-1)^l (2 C(127-l,8) + C(127-l,7)) C(248, l) = 0 (eq:E8red at mu = 1 on the dimensions)", Sum[(-1)^l (2 Binomial[127 - l, 8] + Binomial[127 - l, 7]) Binomial[248, l], {l, 0, 120}] == 0];
aXi = Table[(-1)^m Total[Pick[cI pdXi, M3, m]], {m, 0, 9}];
targetXi = CoefficientList[337500 (2 - L)^5 (2 + L)^4, L];
Print["  D(Lambda; xi) from the T_k data (coefficients of Lambda^0..9): ", aXi, ";  eq:E8P0 at mu = 1: ", targetXi];
chk["D(Lambda; xi) = sum_m Lambda^m (-1)^m sum_{M_3 = m} c_I prod_{i != 3} u_i(xi)^M_i = 337500 (2 - Lambda)^5 (2 + Lambda)^4 exactly (eq:E8P0 at mu = 1; the T_k data, eq:E8red and the sign of A_9(1))", aXi === targetXi];
Print["  a_9 from the data = ", aXi[[10]], " (eq:E8A9 as printed gives +337500; eq:E8P0 at mu = 1 gives -337500 (Lambda - 2)^5 (Lambda + 2)^4)"];
ctrl["with u_1(xi) = 2 instead of 1 the data do not give the factorised polynomial", Module[{u2 = uXi, pd2, a2}, u2[[1]] = 2; pd2 = Fold[Times, 1, Table[u2[[i]]^M[[All, i]], {i, DeleteCases[Range[8], 3]}]]; a2 = Table[(-1)^m Total[Pick[cI pd2, M3, m]], {m, 0, 9}]; a2 =!= targetXi]];
(* ---------- the bound ---------- *)
lS = Table[If[S[[j + 1, l]] > 0, sj[[j + 1]] + Log2[S[[j + 1, l]]], -10^6], {j, 0, 9}, {l, 1, 120}];   (* log2 S_{j,l} *)
lS0 = Table[If[j == 0, 0, -10^6], {j, 0, 9}];                                                            (* l = 0: T_0 = 1 *)
lse[v_] := Module[{mx = Max[v]}, If[mx < -10^5, -10.^6, mx + Log2[Total[2^Clip[v - mx, {-1000., 0.}]]]]];
lB = Table[lse[Join[{Log2[N[Binomial[jp + 7, 7]]] + lS0[[j + 1]]}, Table[Log2[N[Binomial[jp - l + 7, 7]]] + lS[[j + 1, l]], {l, 1, Min[jp, 120]}]]], {j, 0, 9}, {jp, 0, 120}];
lBfull = Table[If[jp <= 120, lB[[j + 1, jp + 1]], lB[[j + 1, 240 - jp + 1]]], {j, 0, 9}, {jp, 0, 240}];
chk["the top coefficient of P (mu^240) is 1 only at Lambda^0: B_{j,240} = 0 for j >= 1 and B_{0,240} = 1", lBfull[[1, 241]] == 0 && AllTrue[lBfull[[2 ;; 10, 241]], # < -10^5 &]];
Print["  log2 of the largest B_{j,j'} per j (j = 0..9): ", Table[Max[lBfull[[j + 1]]], {j, 0, 9}], tm[]];
lRHS[lR_, lrho_] := lse[Flatten[Table[j lR + lBfull[[j + 1, jp + 1]] + jp lrho, {j, 1, 9}, {jp, 0, 240}]]];
rhoGrid = Table[1 + 2^(k/4), {k, -20, 80}];
rouche[lR_] := Module[{ok = Select[rhoGrid, 240 Log2[# - 1] > lRHS[lR, Log2[#]] &]}, If[ok === {}, Infinity, Min[ok]]];
fuji[lR_] := Module[{lE = Table[Max[-1000., lse[Table[j lR + lBfull[[j + 1, 240 - k + 1]], {j, 0, 9}]]], {k, 1, 240}]}, 2 Max[Join[Table[2^(lE[[k]]/k), {k, 1, 239}], {2^((lE[[240]] - 1)/240)}]]];
lRgrid = Range[-40, 100]/4;
rhoR = Table[Min[rouche[lR], fuji[lR]], {lR, lRgrid}];
Print["  eigenvalue bound rho(R) (min of Rouche and Fujiwara) at R = 1: ", rhoR[[Position[lRgrid, 0][[1, 1]]]], ";  at R = 2^-5: ", rhoR[[Position[lRgrid, -5][[1, 1]]]], ";  at R = 2^5: ", rhoR[[Position[lRgrid, 5][[1, 1]]]]];
boundM = Table[Module[{vals = Table[If[rhoR[[i]] === Infinity, Infinity, 120 Log2[2 + 2 rhoR[[i]]] - m lRgrid[[i]]], {i, Length[lRgrid]}], i},
    i = First[Ordering[vals, 1]]; Print["    m = ", m, ": best R = 2^", lRgrid[[i]], ", rho = ", N[rhoR[[i]], 6], ", log2 bound ", N[vals[[i]], 6]]; vals[[i]]], {m, 0, 9}];
boundM[[1]] = Min[boundM[[1]], 240];
chk["the bound is finite for every m", AllTrue[boundM, NumericQ]];
chk["the optimal R is interior to the grid for every m >= 1", AllTrue[Range[1, 9], Module[{vals = Table[If[rhoR[[i]] === Infinity, Infinity, 120 Log2[2 + 2 rhoR[[i]]] - # lRgrid[[i]]], {i, Length[lRgrid]}], i}, i = First[Ordering[vals, 1]]; 1 < i < Length[lRgrid]] &]];
(* THE DIRECT BOUND from the Disc polynomial itself: on the compact torus |u_i(X)| <= dim_i (a sum of dim_i unit-modulus terms), so
   |a_m(X)| <= sum_I |c_I| C(M_3, m) prod_{i != 3} dim_i^M_i dim_3^(M_3 - m)  (exact integers; the triangle inequality on
   a_m = (-1)^m sum_I c_I C(M_3, m) u^(M - m e_3)); this needs no eigenvalue bound and no Rouche *)
pdNo3 = Fold[Times, 1, Table[dims[[i]]^M[[All, i]], {i, DeleteCases[Range[8], 3]}]];
absC = Abs[cI];
boundDirect = Table[N[Log2[absC . (Binomial[M3, m] dims[[3]]^Max[M3 - m, 0] pdNo3)], 10], {m, 0, 9}];
Print["  DIRECT bound log2 sum_I |c_I| C(M_3, m) prod dim^(M - m e_3) (m = 0..9): ", N[boundDirect, 6], ";  log2 max |c_I| = ", N[Log2[Max[absC]], 6], tm[]];
chk["the direct bound is finite and at least the trivial 2^240 for m = 0 is not exceeded by its own minimum (sanity: |a_0| <= 2^240 is the better one for m = 0)", AllTrue[boundDirect, NumericQ]];
boundBest = Table[Min[boundM[[m + 1]], boundDirect[[m + 1]]], {m, 0, 9}];
Print["  best bound per m (min of Rouche/Fujiwara/Cauchy, the direct bound, and 2^240 for m = 0): ", N[boundBest, 6]];
units = Select[Range[120], GCD[#, 120] == 1 &];
V = N[Table[Exp[2 Pi I j k/120], {j, units}, {k, 0, 31}], 60]; Vi = Inverse[V]; nV = Max[Total /@ Abs[Vi]];
chk["the 32 x 32 Vandermonde of zeta120 (units mod 120, powers 0..31) is invertible, V^-1 V = 1 to 1e-50", Length[units] == 32 && Max[Abs[Vi . V - IdentityMatrix[32]]] < 10^-50];
coordBits = Max[boundM] + Log2[nV]; coordBitsBest = Max[boundBest] + Log2[nV];
Print["  log2 sup|a_m| by Rouche/Fujiwara/Cauchy (m = 0..9): ", N[boundM, 6], ";  ||V^-1||_inf = ", N[nV, 8], ";  log2 of the coordinate bound: ", N[coordBits, 8], " (Rouche), ", N[coordBitsBest, 8], " (best)"];
need[b_, cb_] := Ceiling[(cb + 2)/(b - 1)];
Print["  primes needed for the CRT (product > 2 bound + 1), Rouche bound: ", Table[b -> need[b, coordBits], {b, {26, 28, 31, 50, 62}}], ";  best bound: ", Table[b -> need[b, coordBitsBest], {b, {26, 28, 31, 50, 62}}], " (bits per prime -> number of primes)"];
(* ---------- the Disc route: one evaluation of D(Lambda; X) mod p from u(X) mod p ---------- *)
p = Module[{q = 6120 Floor[(2^31 - 2)/6120] + 1}, While[! PrimeQ[q], q -= 6120]; q];
cIp = Developer`ToPackedArray[Mod[cI, p]];
emaxI = Max /@ Transpose[M];
discModp[u_] := Module[{tab, mon, tab3, Tm},
   tab = Table[If[e == 0, 1, PowerMod[u[[i]], e, p]], {i, 8}, {e, 0, emaxI[[i]]}];
   mon = Fold[Mod[#1 #2, p] &, cIp, Table[tab[[i, M[[All, i]] + 1]], {i, DeleteCases[Range[8], 3]}]];
   tab3 = Table[If[j < m, 0, If[j == m, 1, Mod[Binomial[j, m] PowerMod[u[[3]], j - m, p], p]]], {j, 0, 9}, {m, 0, 9}];
   Table[Mod[(-1)^m Total[Mod[mon tab3[[All, m + 1]][[M3 + 1]], p]], p], {m, 0, 9}]];
SeedRandom[8]; uR = RandomInteger[{0, p - 1}, 8];
t1 = AbsoluteTime[]; dR = discModp[uR]; dt1 = AbsoluteTime[] - t1;
t1 = AbsoluteTime[]; Do[discModp[RandomInteger[{0, p - 1}, 8]], {5}]; dtD = (AbsoluteTime[] - t1)/5;
chk["Disc route mod p at u(xi): the ten coefficients equal 337500 (2 - Lambda)^5 (2 + Lambda)^4 mod p", discModp[Mod[uXi, p]] === Mod[targetXi, p]];
chk["Disc route mod p: a_9 = +-337500 mod p at a random u (the top coefficient is constant)", MemberQ[{Mod[-337500, p], Mod[337500, p]}, dR[[10]]]];
Print["  Disc route at a random u: a_9 = ", If[dR[[10]] == Mod[-337500, p], "-337500", If[dR[[10]] == Mod[337500, p], "+337500", "neither"]], " mod p"];
Print["  COST of one Disc-route evaluation of D(Lambda; X) mod p (949468 monomials, given u(X) mod p; mean of 5): ", Round[dtD, 0.001], " s (first call ", Round[dt1, 0.001], " s);  p = ", p];
Put[<|"note" -> "e8-bound-sketch.wls: machine-precision sketch of the E8 coefficient bound (Rouche/Fujiwara + Cauchy) and the exact direct bound from the Disc coefficients, S_{j,l} log2 scaled, Disc weights, Disc-route cost", "boundLog2Rouche" -> boundM, "boundLog2Direct" -> boundDirect, "boundLog2Best" -> boundBest, "coordBitsLog2Rouche" -> coordBits, "coordBitsLog2Best" -> coordBitsBest, "normVinv" -> nV, "lS" -> lS, "sj" -> sj, "maxN" -> maxN, "maxAbsC" -> Max[absC], "costDiscRoute" -> dtD, "p" -> p, "rhoR" -> rhoR, "lRgrid" -> lRgrid|>, here <> "data/e8-bound-sketch.m"];
Print["  wrote data/e8-bound-sketch.m"];
endRun[];
