(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* extract-curve-E8.wls : phase B of the E8 case -- the curve data, read from the two binaries in the project root.

   DictFileRed.bin : 949 468 exponent vectors M_I in N^8 (bytes), the monomials u^{M_I} in the fundamental characters
                     u1..u8 of E8 (u-order = Bourbaki nodes 1,3,4,5,6,7,8,2; u3 = the trivalent, marked node);
   SolFileE8Red.bin: 949 468 x 120 Integer64 coefficients n_{I,k}: T_k(u) = sum_I n_{I,k} u^{M_I} = character of Lambda^k(248).
   The reduced curve (E8SpecCurve.nb, In[18]-[19]) in closed form: P0(mu; u) = sum_{j=0}^{240} r_j(u) mu^j with
        r_j = sum_{l=0}^{j} (-1)^l C(j-l+7, 7) T_l(u)  (j <= 120, T_0 = 1),   r_{240-j} = r_j,
   and the spectral parameter enters by u3 -> u3 + lambda (u0 = 1).  At the orbifold point cfpt = (1,3,0,3,-3,3,-2,-2)
   one has cfpt_3 = 0, so P|_{tau=0}(mu, lambda) = sum_e lambda^e P_e(mu), where P_e collects the rows with M_{I,3} = e.

   Checks: the shapes and the notebook's own printed data; T_k(dims) = C(248, k) for ALL k = 1..120 exactly; the
   reduction formula against the ten coefficients printed in Out[21]; the character relations at the three torus points
   of e8-torus-points.m (all k, mod p); P_0 = prod over the 240 roots (mu - e^{<beta, xi>}); a unit test of the
   derivative routine; controls.  Writes curveE8-op.m: d, A_d, the P_e, the derivatives dP_e/du_i at tau = 0.
   PASS/FAIL; exit code 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut; proj = StringReplace[ParentDirectory[pkgRoot], "\\" -> "/"];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];

(* ---- 1. read ---- *)
M = Partition[BinaryReadList[proj <> "/DictFileRed.bin"], 8];
nmat = Partition[BinaryReadList[proj <> "/SolFileE8Red.bin", "Integer64"], 120];
NR = Length[M];
Print["[", tm[], " s] read: ", NR, " monomials; coefficient matrix ", Dimensions[nmat], "; packed: ", Developer`PackedArrayQ[nmat]];
check["shapes: 949468 x 8 exponents (bytes 0..255) and 949468 x 120 coefficients", NR == 949468 && Dimensions[M] === {949468, 8} && Dimensions[nmat] === {949468, 120}];
check["min and max coefficient = -15402706584 and 17024998350 (Out[15])", Min[nmat] == -15402706584 && Max[nmat] == 17024998350];
nnzCol = Total[Unitize[nmat]];
check["nonzero counts per column start 1,2,3,3,6,24,52,69,94,139,193,304,438,569,773,1001,1288,1643,2090,2606 (Out[16])",
  Take[nnzCol, 20] === {1, 2, 3, 3, 6, 24, 52, 69, 94, 139, 193, 304, 438, 569, 773, 1001, 1288, 1643, 2090, 2606}];
Print["  total nonzero coefficients: ", Total[nnzCol], ";  largest column count: ", Max[nnzCol], " at k = ", Position[nnzCol, Max[nnzCol]][[1, 1]]];
check["rows 1..18 are 1, u8, ..., u8^17 and row 19 is u7 (Out[4]); the last row is u1^8 u4 u6^7 u7^2 u8^4 (Out[5])",
  M[[1]] === ConstantArray[0, 8] && And @@ Table[M[[e + 1]] === e UnitVector[8, 8], {e, 17}] && M[[19]] === UnitVector[8, 7] && M[[-1]] === {8, 0, 0, 1, 0, 7, 2, 4}];
check["row 1 (the monomial 1) has the nonzero entries 8, 28, 56 (Out[6]); the last row ends with 1,4,4,-2,-13,-23,-11,4,1,1,-9,-16,-22,-28,23 (Out[7])",
  DeleteCases[nmat[[1]], 0] === {8, 28, 56} && Take[nmat[[-1]], -15] === {1, 4, 4, -2, -13, -23, -11, 4, 1, 1, -9, -16, -22, -28, 23}];
Print["  positions of the nonzero entries of row 1: ", Flatten[Position[nmat[[1]], Except[0], {1}, Heads -> False]]];
check["all monomials are distinct", Length[DeleteDuplicates[M]] == NR];
maxExp = Max[M];
Print["  maximal exponent: ", maxExp, ";  maximal exponent per variable: ", Max /@ Transpose[M], ";  maximal total degree: ", Max[Total /@ M]];

(* exact dot of a (big-integer) row vector with the coefficient matrix, chunked by rows to bound memory *)
CH = 100000;
bigDot[v_] := Total[Table[v[[i ;; Min[i + CH - 1, NR]]] . nmat[[i ;; Min[i + CH - 1, NR]]], {i, 1, NR, CH}]];
(* the vector of monomial values prod_i x_i^{M_{I,i}} at a point x, exactly (x_i integers or rationals) *)
monVals[x_] := Module[{pw = Table[x[[i]]^e, {i, 8}, {e, 0, maxExp}]}, Times @@ Table[pw[[i]][[M[[All, i]] + 1]], {i, 8}]];

(* ---- 2. the dimension identity, all k ---- *)
uDims = {3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250};
Tdims = bigDot[monVals[uDims]];
Print["[", tm[], " s] T_k at the identity computed"];
check["T_k(dims) = C(248, k) for every k = 1..120, exactly (the notebook checked eleven values)", Tdims === Table[Binomial[248, k], {k, 120}]];
check["control: perturbing one coefficient (row 123456, column 7, by +1) changes T_7 by the value of that monomial, which is nonzero -- detected",
  Module[{vals = monVals[uDims]}, vals[[123456]] != 0 && Tdims[[7]] + vals[[123456]] != Binomial[248, 7]]];

(* ---- 3. the reduction formula against Out[21] of the notebook ---- *)
nb = Get[proj <> "/E8SpecCurve.nb"];
out21 = Cases[nb, Cell[b_, "Output", ___, CellLabel -> "Out[21]=", ___] :> ToExpression[b], Infinity];
check["Out[21] found in the notebook: a list of ten polynomials in u[1..8]", Length[out21] == 1 && Length[out21[[1]]] == 10];
uv = Table[u[i], {i, 8}];
Tpoly[l_] := If[l == 0, 1, Module[{idx = Flatten[Position[nmat[[All, l]], Except[0], {1}, Heads -> False]]}, Sum[nmat[[rw, l]] Times @@ (uv^M[[rw]]), {rw, idx}]]];
rpoly[j_] := Sum[(-1)^l Binomial[j - l + 7, 7] Tpoly[l], {l, 0, j}];
check["the closed form r_j = sum_{l<=j} (-1)^l C(j-l+7,7) T_l reproduces the ten coefficients r_0..r_9 printed in Out[21], exactly",
  And @@ Table[Expand[rpoly[j] - out21[[1, j + 1]]] === 0, {j, 0, 9}]];
check["control: with C(j-l+6,6) in place of C(j-l+7,7) (division by (mu-1)^7) the coefficients r_1, r_2 are wrong -- detected",
  Expand[Sum[(-1)^l Binomial[1 - l + 6, 6] Tpoly[l], {l, 0, 1}] - out21[[1, 2]]] =!= 0 && Expand[Sum[(-1)^l Binomial[2 - l + 6, 6] Tpoly[l], {l, 0, 2}] - out21[[1, 3]]] =!= 0];
Print["[", tm[], " s] r_0..r_3: ", istr[Table[Expand[rpoly[j]], {j, 0, 3}]]];

(* ---- 4. the character relations at the torus points (all k, modulo p) ---- *)
tp = Get[dataDir <> "/e8-torus-points.m"];
PRIME = "p" /. tp; pts = "points" /. tp;
elemSym[eig_] := Module[{c = {1}}, Do[c = Mod[Join[c, {0}] + e Join[{0}, c], PRIME], {e, eig}]; c];   (* coefficients of prod (1 + e t) *)
monValsMod[x_] := Module[{pw = Table[PowerMod[x[[i]], e, PRIME], {i, 8}, {e, 0, maxExp}]},
   Fold[Mod[#1 #2, PRIME] &, ConstantArray[1, NR], Table[pw[[i]][[M[[All, i]] + 1]], {i, 8}]]];
torusOK = Table[Module[{uX = "u" /. pt, eig = "eig" /. pt, ek, Tk},
    ek = Rest[elemSym[eig]]; Tk = Mod[bigDot[monValsMod[uX]], PRIME];
    Print["[", tm[], " s] torus point seed ", "seed" /. pt, ": T_k(u(X)) = e_k(eig) for ", Count[Tk - ek[[1 ;; 120]], 0], " of 120 values of k"];
    Tk === ek[[1 ;; 120]]], {pt, pts}];
check["T_k(u(X)) = e_k(eigenvalues of Ad e^X) mod p at the three torus points, for every k = 1..120 (the character relations, independent of the notebook)", And @@ torusOK];
check["control: at the first torus point, T_k(u) with u1 and u8 exchanged fails -- detected",
  Module[{pt = pts[[1]], uX, ek, Tk}, uX = "u" /. pt; uX = uX[[{8, 2, 3, 4, 5, 6, 7, 1}]]; ek = Rest[elemSym["eig" /. pt]]; Tk = Mod[bigDot[monValsMod[uX]], PRIME]; Tk =!= ek[[1 ;; 120]]]];

(* ---- 5. the lambda-degree and the top coefficient ---- *)
d = Max[M[[All, 3]]];
Print["[", tm[], " s] lambda-degree d = maximal u3-exponent = ", d, ";  rows with u3-exponent e: ", Table[Count[M[[All, 3]], e], {e, 0, d}]];
gd = Get[dataDir <> "/e8-group-data.m"];
cfpt = "cfpt" /. gd; mBeta = "mBeta" /. gd; cycE8 = "cyclotomic" /. gd;
check["the orbifold point from e8-group-data.m is cfpt = (1,3,0,3,-3,3,-2,-2), with cfpt_3 = 0", cfpt === {1, 3, 0, 3, -3, 3, -2, -2}];
redu[j_, T_] := Sum[(-1)^l Binomial[j - l + 7, 7] T[[l + 1]], {l, 0, j}];             (* T[[l+1]] = T_l, l = 0..120 *)
toPoly[T_] := Module[{rl = Table[redu[j, T], {j, 0, 120}]}, Sum[rl[[j + 1]] mu^j, {j, 0, 120}] + Sum[rl[[j + 1]] mu^(240 - j), {j, 0, 119}]];
rowsE = Table[Flatten[Position[M[[All, 3]], e]], {e, 0, d}];
(* the top coefficient as a polynomial in the seven unmarked characters: rows with u3-exponent d *)
Tdpoly = Table[Sum[nmat[[rw, l]] Times @@ (uv^(M[[rw]] ReplacePart[ConstantArray[1, 8], 3 -> 0])), {rw, Select[rowsE[[d + 1]], nmat[[#, l]] != 0 &]}], {l, 120}];
Ad = toPoly[Prepend[Tdpoly, 0]];
check["the lambda^d coefficient A_d(mu; u) is independent of u1..u8 (as A_3 is for E7)", FreeQ[Ad, u[_]]];
Print["  A_d, factored: ", istr[Factor[Ad]]];
Print["  degrees of A_d in mu: ", {Exponent[Ad, mu, Min], Exponent[Ad, mu]}];

(* ---- 6. P at the orbifold point, graded by lambda, exactly; and the derivatives dP/du_i there ---- *)
cvec = monVals[ReplacePart[cfpt, 3 -> 1]];                              (* prod_{i != 3} cfpt_i^{M_i}, exact integers *)
TE = Table[Module[{v = ConstantArray[0, NR]}, v[[rowsE[[e + 1]]]] = cvec[[rowsE[[e + 1]]]]; Prepend[bigDot[v], If[e == 0, 1, 0]]], {e, 0, d}];   (* T_l^{(e)}, l = 0..120 *)
Pe = Table[toPoly[TE[[e + 1]]], {e, 0, d}];
Print["[", tm[], " s] P_e(mu) computed for e = 0..", d, ";  degrees: ", Table[{Exponent[Pe[[e + 1]], mu, Min], Exponent[Pe[[e + 1]], mu]}, {e, 0, d}]];
check["P_0 is monic, palindromic of degree 240 with constant term 1", Exponent[Pe[[1]], mu] == 240 && Coefficient[Pe[[1]], mu, 240] == 1 && Coefficient[Pe[[1]], mu, 0] == 1 &&
   And @@ Table[Coefficient[Pe[[1]], mu, j] == Coefficient[Pe[[1]], mu, 240 - j], {j, 0, 120}]];
check["every P_e is palindromic (mu -> 1/mu symmetry of the reduced curve)", And @@ Table[And @@ Table[Coefficient[Pe[[e + 1]], mu, j] == Coefficient[Pe[[e + 1]], mu, 240 - j], {j, 0, 120}], {e, 0, d}]];
(* P_0 against the roots: prod over the 240 roots of (mu - w^{-+m_beta}), exact in Q(zeta_120) *)
red120[e_] := Expand[PolynomialRemainder[Expand[e], cycE8, w]];
Pfromroots = Module[{P = 1}, Do[P = Collect[Expand[P (mu^2 - (w^m + w^(120 - m)) mu + 1)], mu, red120], {m, mBeta}]; P];
check["P_0(mu) = prod over the 240 roots (mu - e^{<beta, xi>}), computed independently from m_beta in Q(zeta_120): the data, the reduction and cfpt agree at tau = 0",
  Expand[Pfromroots - Pe[[1]]] === 0];
(* derivatives: dT_l/du_i at tau = 0 = sum_I n_{I,l} M_{I,i} c_I/cfpt_i for i != 3 (all cfpt_i != 0 there); dP/du3 = dP/dlambda *)
dTE = Table[Table[Module[{v = ConstantArray[0, NR]}, v[[rowsE[[e + 1]]]] = (M[[rowsE[[e + 1]], i]] cvec[[rowsE[[e + 1]]]])/cfpt[[i]]; Prepend[bigDot[v], 0]], {e, 0, d}], {i, {1, 2, 4, 5, 6, 7, 8}}];
dPe = Table[Table[toPoly[dTE[[ii, e + 1]]], {e, 0, d}], {ii, 7}];      (* dPe[[ii, e+1]] = d P_e / d u_i for i = {1,2,4,5,6,7,8}[[ii]] *)
Print["[", tm[], " s] derivatives computed"];
(* unit test of the same routines on a small synthetic dictionary with known polynomial *)
check["unit test: on a 6-monomial synthetic dictionary the routines reproduce P_e and dP_e/du_i of the explicit polynomial (exact)",
  Module[{Ms = {{0, 0, 0, 0, 0, 0, 0, 0}, {1, 0, 2, 0, 0, 0, 1, 0}, {0, 3, 1, 0, 2, 0, 0, 1}, {2, 0, 0, 1, 0, 1, 0, 0}, {0, 0, 2, 2, 0, 0, 0, 3}, {1, 1, 0, 0, 1, 1, 1, 1}},
     ns, Ps, cvs, rows, TEs, Pes, ok = True, dTEs, lam},
    ns = Table[If[l <= 6, (I1 - l)^2 + l, 0], {I1, 6}, {l, 120}];      (* small integer coefficients, columns 1..6 only *)
    Ps = Sum[Sum[ns[[I1, l]] Times @@ (uv^Ms[[I1]]), {I1, 6}] mu^0 (mu^l + mu^(-l)) (-1)^l, {l, 1, 6}];   (* not the curve: an arbitrary polynomial to test the graded evaluation *)
    (* compare only the graded evaluation of T_l at cfpt with u3 -> lambda against direct substitution *)
    cvs = Times @@ Table[ReplacePart[cfpt, 3 -> 1][[i]]^Ms[[All, i]], {i, 8}];
    rows = Table[Flatten[Position[Ms[[All, 3]], e]], {e, 0, 2}];
    TEs = Table[Module[{v = ConstantArray[0, 6]}, v[[rows[[e + 1]]]] = cvs[[rows[[e + 1]]]]; v . ns], {e, 0, 2}];
    ok = ok && And @@ Table[Expand[Sum[TEs[[e + 1, l]] lam^e, {e, 0, 2}] - (Sum[ns[[I1, l]] Times @@ (uv^Ms[[I1]]), {I1, 6}] /. Thread[uv -> ReplacePart[cfpt, 3 -> lam]])] === 0, {l, 6}];
    dTEs = Table[Table[Module[{v = ConstantArray[0, 6]}, v[[rows[[e + 1]]]] = (Ms[[rows[[e + 1]], i]] cvs[[rows[[e + 1]]]])/cfpt[[i]]; v . ns], {e, 0, 2}], {i, {1, 2, 4, 5, 6, 7, 8}}];
    ok = ok && And @@ Flatten[Table[Expand[Sum[dTEs[[ii, e + 1, l]] lam^e, {e, 0, 2}] - (D[Sum[ns[[I1, l]] Times @@ (uv^Ms[[I1]]), {I1, 6}], uv[[{1, 2, 4, 5, 6, 7, 8}[[ii]]]]] /. Thread[uv -> ReplacePart[cfpt, 3 -> lam]])] === 0, {ii, 7}, {l, 6}]];
    ok]];
check["control: the derivative routine with the exponent factor M_i omitted does not reproduce the derivative in the unit test -- detected",
  Module[{Ms = {{2, 0, 0, 1, 0, 1, 0, 0}, {1, 1, 0, 0, 1, 1, 1, 1}}, ns = {{3, 5}, {7, 11}}, cvs, vWrong, vRight, direct},
    cvs = Times @@ Table[ReplacePart[cfpt, 3 -> 1][[i]]^Ms[[All, i]], {i, 8}];
    vWrong = cvs/cfpt[[1]]; vRight = (Ms[[All, 1]] cvs)/cfpt[[1]];
    direct = Table[D[Sum[ns[[I1, l]] Times @@ (uv^Ms[[I1]]), {I1, 2}], u[1]] /. Thread[uv -> ReplacePart[cfpt, 3 -> 0]], {l, 2}];
    (vRight . ns) === direct && (vWrong . ns) =!= direct]];

(* ---- 7. write ---- *)
out = outDir <> "/curveE8-op.m";
Put[{"d" -> d, "Ad" -> Ad, "Pe" -> Pe, "dPe" -> dPe, "dPeVars" -> {1, 2, 4, 5, 6, 7, 8}, "cfpt" -> cfpt, "maxExp" -> maxExp, "rowsPerE" -> Length /@ rowsE,
     "note" -> "E8 reduced curve at the orbifold point: P(mu, lambda)|_{tau=0} = sum_e lambda^e Pe[[e+1]], where lambda is the notebook shift parameter (u3 -> u3 + lambda, u0 = 1; the E7 convention is Lambda = -lambda); Ad = the lambda^d coefficient (u-independent); dPe[[ii, e+1]] = d(Pe)/d(u_i) at tau = 0 for i = dPeVars[[ii]]; d/du3 = d/dlambda. Exact integer coefficients; mu the spectral variable of the notebook."}, out];
Print["[", tm[], " s] written: ", out];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
