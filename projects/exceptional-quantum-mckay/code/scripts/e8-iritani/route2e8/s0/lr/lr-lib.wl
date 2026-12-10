(* lr-lib.wl -- E8 Iritani form, Stage 0, agent lr (9 Oct 2026).  Shared definitions for the lr scripts.
   Read-only use of the project data ([PROJECT]).  ASCII only.
   Conventions (as Section 16 / E7 lr7/a1): weights and roots in ROOT coordinates c (c . Cart = Dynkin labels);
   Cart = the Cartan matrix in the PROJECT labelling (E8: chain 1-2-3-4-5-6-7, node 8 on 3; trivalent node c = 3;
   arms listed from the node outwards: {2,1} (A2), {4,5,6,7} (A4), {8} (A1); E7: {2,1}, {4,5,6}, {7});
   Q_k = e^{-x_k}, x_k = <alpha_k, X>; w_j = e^{<omega_j, X' - X>}; S_i(Q, w) = sum over omega in W(omega_i) of Q^{m(omega)} w^{lambda(omega)},
   m = omega_i - omega (root coordinates), lambda = Cart . omega (Dynkin labels).
   Generic Levi machinery (a1's conventions): arm A = {j_1..j_n}; arm variables x_1 = w_{j_n}, x_i = (Q_{j_{n+2-i}}..Q_{j_n}) w_{j_{n+1-i}}/w_{j_{n+2-i}}
   (w_{j_0} := w_c); x_1..x_{n+1} = P_A w_c with P_A = prod_l Q_{j_l}^l; normalised symmetric functions sym[A,k] = e_k(x_A)/N_k,
   N_k = prod_{l >= n+2-k} Q_{j_l}^{k-(n+1-l)}.  E8 symbols: aS[1..2] (arm {2,1}), bS[1..4] (arm {4,5,6,7}), gS (arm {8}), W3 = w_3. *)

$HistoryLength = 0;
lrDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, d = StringReplace[d, "\\" -> "/"]; If[d === "", Directory[], StringTrim[d, RegularExpression["/+$"]]]];
projDir = Global`pkgVProj;

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmL[]]);
sfE[x_] := If[x == 0, "0", ToString[ScientificForm[N[Abs[x], 3], NumberFormat -> (Row[{#1, "e", #3}] &)]]];
sf4[x_] := ToString[N[x, 4], InputForm];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- group data ---------------- *)
grp[name_] := grp[name] = Module[{gd, cart, marks, posR, fw, arms, nn, extra = <||>},
   Which[
    name === "E8",
    gd = Global`pkgGet[projDir <> "/scripts/data/e8/e8-group-data.m"];
    cart = "Cart" /. gd; marks = "marks" /. gd; posR = "posRoots" /. gd;
    arms = {{2, 1}, {4, 5, 6, 7}, {8}}; nn = 120;
    extra = <|"bourbakiOf" -> ("bourbakiOf" /. gd), "uDims" -> ("uDims" /. gd), "nodeChar" -> ("nodeChar" /. gd), "irrNames" -> ("irrNames" /. gd),
      "armSyms" -> {{aS[1], aS[2]}, {bS[1], bS[2], bS[3], bS[4]}, {gS}}, "armVars" -> {Array[ev, 3], Array[fv, 5], Array[gv, 2]},
      "expectedOrbitSizes" -> {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280}, "WOrder" -> 696729600|>,
    name === "E7",
    gd = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
    cart = "Cart" /. gd; marks = "marks" /. gd; posR = "posRoots" /. gd;
    arms = {{2, 1}, {4, 5, 6}, {7}}; nn = 48;
    extra = <|"orbitsFile" -> (Sort /@ ("orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"])),
      "armSyms" -> {{aS[1], aS[2]}, {bS[1], bS[2], bS[3]}, {gS}}, "armVars" -> {Array[ev, 3], Array[fv, 4], Array[gv, 2]},
      "expectedOrbitSizes" -> {126, 2016, 10080, 4032, 756, 56, 576}, "WOrder" -> 2903040|>];
   fw = Inverse[cart];
   Join[<|"name" -> name, "rank" -> Length[cart], "Cart" -> cart, "marks" -> marks, "posRoots" -> posR, "fw" -> fw, "arms" -> arms, "c" -> 3, "nn" -> nn|>, extra]];

(* ---------------- Weyl orbits (descending BFS on Dynkin labels; returns root coordinates, packed) ---------------- *)
(* every weight of W omega_i is reached from omega_i by a chain of reflections s_k with lambda_k > 0 (minimal coset representatives);
   the layers are processed by decreasing height, so each height class is complete when it is processed and is de-duplicated once *)
orbitRoot[g_, i_] := Module[{cart = g["Cart"], rk = g["rank"], hvec, lam0, pend, out = {}, h, L, sub, ch, hs, grpH, lamAll},
   hvec = Total /@ g["fw"];
   lam0 = UnitVector[rk, i];
   pend = <|(lam0 . hvec) -> {lam0}|>;
   While[Length[pend] > 0,
    h = Max[Keys[pend]]; L = Union[pend[h]]; pend = KeyDrop[pend, h];
    AppendTo[out, L];
    Do[sub = Pick[L, Positive[L[[All, k]]]];
     If[Length[sub] > 0,
      ch = sub - Outer[Times, sub[[All, k]], cart[[k]]];
      hs = ch . hvec;
      grpH = GatherBy[Range[Length[ch]], hs[[#]] &];
      Do[Module[{hh = hs[[First[idx]]]}, pend[hh] = Join[Lookup[pend, hh, {}], ch[[idx]]]], {idx, grpH}]],
     {k, rk}]];
   lamAll = Join @@ out;
   Developer`ToPackedArray[lamAll . g["fw"]]];
(* closure of a set of weights (root coordinates) under the simple reflections: s_k c = c - lambda_k e_k *)
closedUnderReflectionsQ[g_, C_] := Module[{lam = C . g["Cart"], S = Sort[C], rk = g["rank"]},
   AllTrue[Range[rk], Sort[C - Outer[Times, lam[[All, #]], UnitVector[rk, #]]] === S &]];
(* orbit size from the parabolic formula |W|/|W_J|, J = the zero labels; components typed by their number of positive roots *)
weylOrderOf[g_, J0_] := Module[{n = Length[J0], N0 = Count[g["posRoots"], r_ /; AllTrue[Complement[Range[g["rank"]], J0], r[[#]] == 0 &]]},
   Which[N0 == n (n + 1)/2, (n + 1)!, n >= 4 && N0 == n (n - 1), 2^(n - 1) n!, n == 6 && N0 == 36, 51840, n == 7 && N0 == 63, 2903040,
    n == 8 && N0 == 120, 696729600, True, Print["FAIL  unknown component ", J0, " with ", N0, " positive roots"]; nFail++; 1]];
parSize[g_, J_] := If[J === {}, 1, Module[{comps},
    comps = ConnectedComponents[Graph[J, Flatten[Table[If[i < j && g["Cart"][[i, j]] != 0, {UndirectedEdge[i, j]}, {}], {i, J}, {j, J}]]]];
    Times @@ (weylOrderOf[g, #] & /@ comps)]];
orbitSizeFormula[g_, lam_] := g["WOrder"]/parSize[g, Flatten[Position[lam, 0]]];

(* ---------------- Levi keys, vectorised (the integer data of a1's leviTerm for a whole orbit) ---------------- *)
(* arm exponent vectors of armD[A,kk] and armP[A] as integer vectors over Q_1..Q_rk *)
armDvec[g_, A_, kk_] := Module[{v = ConstantArray[0, g["rank"]]}, Do[v[[A[[l]]]] += (l - kk), {l, kk + 1, Length[A]}]; v];
armPvec[g_, A_] := Module[{v = ConstantArray[0, g["rank"]]}, Do[v[[A[[l]]]] += l, {l, Length[A]}]; v];
armNvec[g_, A_, k_] := Module[{v = ConstantArray[0, g["rank"]], n = Length[A]}, Do[v[[A[[l]]]] += (k - (n + 1 - l)), {l, n + 2 - k, n}]; v];
(* returns <|"pref" -> n x rk integer matrix (Q-exponents), "k" -> W3 powers, "exps" -> list over arms of n x (nA+1) raw exponent matrices,
   "sorted" -> the same sorted per row, "grade" -> alpha_c grades, "lam" -> Dynkin labels|> *)
leviKeys[g_, i_, C_] := Module[{n = Length[C], cart = g["Cart"], rk = g["rank"], lam, m0, m, k, grade, exps = {}, sorted = {}, A, nA, lamA, cum, E, mn, Dm, Pv},
   lam = C . cart;
   m0 = ConstantArray[g["fw"][[i]], n] - C;
   grade = m0[[All, g["c"]]];
   m = m0; k = lam[[All, g["c"]]];
   Do[A = g["arms"][[a]]; nA = Length[A];
    lamA = lam[[All, A]];
    cum = Transpose[Accumulate[Transpose[lamA]]];
    E = Join[Reverse[cum, {2}], ConstantArray[0, {n, 1}], 2];
    mn = Min /@ E;
    E = E - mn;
    AppendTo[exps, E]; AppendTo[sorted, Sort /@ E];
    k = k + mn;
    Dm = Table[armDvec[g, A, kk], {kk, nA}]; Pv = armPvec[g, A];
    m = m - lamA . Dm + Outer[Times, mn, Pv],
    {a, Length[g["arms"]]}];
   <|"pref" -> m, "k" -> k, "exps" -> exps, "sorted" -> sorted, "grade" -> grade, "lam" -> lam, "n" -> n|>];
(* the W_L-group key per weight: {pref, k, sorted exps per arm, grade} flattened *)
leviKeyRows[lk_] := Join[lk["pref"], Transpose[{lk["k"]}], Sequence @@ lk["sorted"], Transpose[{lk["grade"]}], 2];
(* number of distinct permutations of a sorted exponent vector *)
nPermsOf[v_] := Length[v]!/Times @@ ((Last /@ Tally[v])!);
(* group statistics of one orbit: groups (distinct keys), sizes, expected sizes, degrees per arm *)
leviGroups[g_, i_, C_] := Module[{lk = leviKeys[g, i, C], rows, tal, keys, sizes, nArms = Length[g["arms"]], rk = g["rank"], offs, sortedOf, expected, degs},
   rows = leviKeyRows[lk];
   tal = Tally[rows]; keys = tal[[All, 1]]; sizes = tal[[All, 2]];
   offs = Accumulate[Join[{rk + 1}, (Length[#] + 1) & /@ g["arms"]]];
   sortedOf[key_, a_] := key[[offs[[a]] + 1 ;; offs[[a + 1]]]];
   expected = Table[Times @@ Table[nPermsOf[sortedOf[key, a]], {a, nArms}], {key, keys}];
   degs = Table[Table[Total[sortedOf[key, a]], {a, nArms}], {key, keys}];
   <|"keys" -> keys, "sizes" -> sizes, "expected" -> expected, "degrees" -> degs, "grades" -> keys[[All, -1]], "kPow" -> keys[[All, rk + 1]],
     "pref" -> keys[[All, 1 ;; rk]], "sortedPerArm" -> Table[Table[sortedOf[key, a], {a, nArms}], {key, keys}], "nWeights" -> lk["n"]|>];

(* ---------------- symbolic Levi machinery (a1's, generalised) ---------------- *)
QQ[g_] := Array[Qv, g["rank"]];
monSym[ex_List, vars_List] := Total[Times @@ (vars^#) & /@ Permutations[ex]];
elSyms[n_] := Array[el, n];
symRedTime = <||>;
symRed[np1_, lamSorted_] := symRed[np1, lamSorted] = Module[{xs = Array[xx, np1], m, red, t0 = AbsoluteTime[]},
   m = monSym[lamSorted, xs];
   red = SymmetricReduction[m, xs, elSyms[np1]];
   symRedTime[{np1, lamSorted}] = AbsoluteTime[] - t0;
   red];
elToSym[g_, a_] := Module[{A = g["arms"][[a]], n},
   n = Length[A];
   Join[Table[el[k] -> (Times @@ (QQ[g]^armNvec[g, A, k])) g["armSyms"][[a, k]], {k, n}], {el[n + 1] -> (Times @@ (QQ[g]^armPvec[g, A])) W3}]];
(* assemble the Levi form of S_i from its groups (one term per group): Q^pref W3^k prod_a red_a(sym) gradeTag^grade; returns the form and timing *)
assembleLevi[g_, lg_] := Module[{out = 0, nArms = Length[g["arms"]], red, prodRed, t0 = AbsoluteTime[], bad = {}},
   Do[prodRed = 1;
    Do[red = symRed[Length[g["armVars"][[a]]], Reverse[lg["sortedPerArm"][[j, a]]]];
     If[red[[2]] =!= 0, AppendTo[bad, {j, a}]];
     prodRed = prodRed (red[[1]] /. elToSym[g, a]), {a, nArms}];
    out += (Times @@ (QQ[g]^lg["pref"][[j]])) W3^lg["kPow"][[j]] prodRed gradeTag^lg["grades"][[j]],
    {j, Length[lg["keys"]]}];
   <|"form" -> Expand[out], "bad" -> bad, "seconds" -> AbsoluteTime[] - t0|>];
nTerms[e_] := Which[e === 0, 0, Head[e] === Plus, Length[e], True, 1];
grade0[f_] := Coefficient[f, gradeTag, 0];
remR[f_] := Expand[(f - grade0[f]) /. gradeTag -> 1];
(* exact evaluation of the orbit sum S_i(Q, w) at given Q and w (vectors), from the weights C (root coordinates) *)
SofQw[g_, i_, C_, Qs_, ws_] := Module[{lam = C . g["Cart"], m = ConstantArray[g["fw"][[i]], Length[C]] - C},
   Total[Table[(Times @@ (Qs^m[[r]])) (Times @@ (ws^lam[[r]])), {r, Length[C]}]]];
(* values of the Levi symbols from Levi-variable values: lv = {arm 1 vars except last, arm 2 vars except last, ..., w3}; returns substitution rules *)
symValsOf[g_, Qs_, armVals_, w3_] := Module[{qr = Thread[QQ[g] -> Qs], rules = {}, A, xs, n, last, es},
   Do[A = g["arms"][[a]]; n = Length[A];
    last = ((Times @@ (QQ[g]^armPvec[g, A])) /. qr) w3/(Times @@ armVals[[a]]);
    xs = Append[armVals[[a]], last];
    es = Table[SymmetricPolynomial[k, xs]/((Times @@ (QQ[g]^armNvec[g, A, k])) /. qr), {k, n}];
    rules = Join[rules, Thread[g["armSyms"][[a]] -> es]], {a, Length[g["arms"]]}];
   Join[qr, rules, {W3 -> w3, gradeTag -> 1}]];
(* w_j from Levi-variable values (definition w_{j_k} = x_1..x_{n+1-k}/D_k) *)
wValsOf[g_, Qs_, armVals_, w3_] := Module[{qr = Thread[QQ[g] -> Qs], out = ConstantArray[Null, g["rank"]], A, xs, n, last},
   out[[g["c"]]] = w3;
   Do[A = g["arms"][[a]]; n = Length[A];
    last = ((Times @@ (QQ[g]^armPvec[g, A])) /. qr) w3/(Times @@ armVals[[a]]);
    xs = Append[armVals[[a]], last];
    Do[out[[A[[k]]]] = (Times @@ xs[[1 ;; n + 1 - k]])/((Times @@ (QQ[g]^armDvec[g, A, k])) /. qr), {k, n}], {a, Length[g["arms"]]}];
   out];
