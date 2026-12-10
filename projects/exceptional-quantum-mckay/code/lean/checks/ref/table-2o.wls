(* Stage 6 (Lean pilot M1), 2O: independent cross-check of the data typed into the Lean files
   TypeECRC/BO/Classes.lean and TypeECRC/BO/CharTable.lean (decision D3).
   (A) the typed table (from the paper, main_E_backup.tex Section 17) against the group data file
       scripts/data/e7/e7-group-data.m (read in place, read only; w = Exp[2 Pi I/48]);
   (B) an independent construction of 2O from the quaternions of the paper (exact, Sqrt[2]):
       classes, sizes, centralisers, orders, chi_2 = 2 Re, first orthogonality of the typed table;
   negative controls that must FAIL the comparison.
   One PASS/FAIL line per check; nonzero exit on failure. *)

fails = 0;
check[name_, cond_] := If[TrueQ[cond], Print["PASS ", name], fails++; Print["FAIL ", name]];
ctrl[name_, cond_] := check["control (must differ): " <> name, ! TrueQ[cond]];

r = Sqrt[2];
(* the Lean table XE, rows 1,1',2,2',2'',3,3',4; columns {1},{-1},[4],[3],[6],[8],[8'],[4'] *)
leanX = {{1, 1, 1, 1, 1, 1, 1, 1}, {1, 1, 1, 1, 1, -1, -1, -1}, {2, -2, 0, -1, 1, r, -r, 0},
  {2, -2, 0, -1, 1, -r, r, 0}, {2, 2, 2, -1, -1, 0, 0, 0}, {3, 3, -1, 0, 0, 1, 1, -1},
  {3, 3, -1, 0, 0, -1, -1, 1}, {4, -4, 0, 1, -1, 0, 0, 0}};
leanSizes = {1, 1, 6, 8, 8, 6, 6, 12};
leanCent = {48, 48, 8, 6, 6, 8, 8, 4};
leanOrd = {1, 2, 4, 3, 6, 8, 8, 4};
leanDims = {1, 1, 2, 2, 2, 3, 3, 4};
leanAges = {0, 1/2, 1/4, 1/3, 1/6, 1/8, 3/8, 1/4};

(* (A) the group data file *)
dataFile = "G:/My Drive/Projects/TypeECRC/scripts/data/e7/e7-group-data.m";
gd = Association[Get[dataFile]];
w0 = Exp[2 Pi I/48];
eq[a_, b_] := TrueQ[FullSimplify[a - b] == 0];
check["data: w^2+w^6-w^10 = Sqrt[2] at w = Exp[2 Pi I/48]", eq[(w^2 + w^6 - w^10) /. w -> w0, r]];
check["data: classNames", gd["classNames"] === {"1", "-1", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"}];
check["data: irrNames", gd["irrNames"] === {"1", "1'", "2", "2'", "2''", "3", "3'", "4"}];
check["data: class sizes", gd["clSize"] === leanSizes];
check["data: centraliser orders", gd["centOrd"] === leanCent];
check["data: element orders", gd["orders"] === leanOrd];
check["data: every class self-inverse", gd["invClass"] === Range[8]];
check["data: dimensions", gd["dims"] === leanDims];
check["data: ages (f, 1-f) with f = Lean fQ",
  gd["ages"] === Table[If[c == 1, {0, 0}, {leanAges[[c]], 1 - leanAges[[c]]}], {c, 8}]];
dataX = gd["chi"] /. w -> w0;
check["data: character table = Lean table (64 entries)",
  And @@ Flatten[Table[eq[dataX[[b, c]], leanX[[b, c]]], {b, 8}, {c, 8}]]];
ctrl["Galois-conjugate table (columns [8] <-> [8']) equals the data table",
  And @@ Flatten[Table[eq[dataX[[b, c]], leanX[[b, {1, 2, 3, 4, 5, 7, 6, 8}[[c]]]]], {b, 8}, {c, 8}]]];
ctrl["table with rows 2 <-> 2' equals the data table",
  And @@ Flatten[Table[eq[dataX[[b, c]], leanX[[{1, 2, 4, 3, 5, 6, 7, 8}[[b]], c]]], {b, 8}, {c, 8}]]];

(* (B) 2O from the paper's quaternions, exact *)
qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := Expand[{a1 a2 - b1 b2 - c1 c2 - d1 d2,
   a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2}];
qinv[{a_, b_, c_, d_}] := {a, -b, -c, -d};
units = Join[Flatten[Table[s UnitVector[4, k], {k, 4}, {s, {1, -1}}], 1],
  Tuples[{1/2, -1/2}, 4],
  Flatten[Table[s1 UnitVector[4, a]/r + s2 UnitVector[4, b]/r, {a, 4}, {b, a + 1, 4}, {s1, {1, -1}}, {s2, {1, -1}}], 3]];
check["48 distinct unit quaternions", Length[DeleteDuplicates[units]] == 48 && AllTrue[units, Simplify[#.#] == 1 &]];
closedQ = AllTrue[Tuples[units, 2], MemberQ[units, Simplify[qmul @@ #]] &];
check["closed under multiplication", closedQ];
gens = {{0, 1, 0, 0}, {1, 1, 1, 1}/2, {1, 1, 0, 0}/r};
gen = FixedPoint[DeleteDuplicates[Simplify[Join[#, Flatten[Table[qmul[x, g], {x, #}, {g, gens}], 1]]]] &, {{1, 0, 0, 0}}];
check["the paper's generators generate 48 elements", Length[gen] == 48 && Sort[gen] === Sort[Simplify[units]]];
(* the classes by the paper's description (real part and coordinates) *)
clsOf[q_] := Which[q === {1, 0, 0, 0}, 1, q === {-1, 0, 0, 0}, 2,
  q[[1]] == 0 && AllTrue[q, IntegerQ], 3, q[[1]] == -1/2, 4, q[[1]] == 1/2, 5,
  q[[1]] == 1/r, 6, q[[1]] == -1/r, 7, q[[1]] == 0, 8];
(* elements compared through their index in units (canonical exact forms) *)
idxOf[q_] := SelectFirst[Range[48], Simplify[units[[#]] - q] === {0, 0, 0, 0} &];
conjClass[q_] := Union[idxOf[qmul[qmul[#, q], qinv[#]]] & /@ units];
check["class labels = conjugacy classes",
  AllTrue[units, conjClass[#] === Union[Flatten[Position[clsOf /@ units, clsOf[#]]]] &]];
check["class sizes (paper's description)", Table[Count[clsOf /@ units, c], {c, 8}] === leanSizes];
reps = {{1, 0, 0, 0}, {-1, 0, 0, 0}, {0, 1, 0, 0}, {-1, 1, 1, 1}/2, {1, 1, 1, 1}/2, {1, 1, 0, 0}/r,
  {-1, 1, 0, 0}/r, {0, 1, 1, 0}/r};
check["Lean representatives lie in their classes", (clsOf /@ reps) === Range[8]];
check["centraliser orders", Table[Count[units, g_ /; Simplify[qmul[g, reps[[c]]] - qmul[reps[[c]], g]] === {0, 0, 0, 0}], {c, 8}] === leanCent];
qpow[q_, n_] := Nest[Simplify[qmul[#, q]] &, {1, 0, 0, 0}, n];
ordOf[q_] := Module[{n = 1}, While[qpow[q, n] =!= {1, 0, 0, 0}, n++]; n];
check["element orders", ordOf /@ reps === leanOrd];
check["chi_2 = 2 Re on the representatives", Simplify[2 reps[[All, 1]] - leanX[[3]]] === ConstantArray[0, 8]];
check["2 cos(2 Pi f_c) = chi_2(gamma_c)", Simplify[2 Cos[2 Pi leanAges] - leanX[[3]]] === ConstantArray[0, 8]];
check["first orthogonality of the Lean table",
  Simplify[leanX . DiagonalMatrix[leanSizes] . Transpose[leanX]] === 48 IdentityMatrix[8]];
check["chi_3 = chi_2^2 - 1, chi_3' = chi_3 chi_1', chi_2' = chi_2 chi_1', chi_4 = chi_2 chi_2''",
  Simplify[{leanX[[6]] - (leanX[[3]]^2 - 1), leanX[[7]] - leanX[[6]] leanX[[2]],
     leanX[[4]] - leanX[[3]] leanX[[2]], leanX[[8]] - leanX[[3]] leanX[[5]]}] === ConstantArray[0, {4, 8}]];
ctrl["first orthogonality with chi_2([8]) changed to -Sqrt[2]",
  Simplify[ReplacePart[leanX, {3, 6} -> -r] . DiagonalMatrix[leanSizes] . Transpose[ReplacePart[leanX, {3, 6} -> -r]]] === 48 IdentityMatrix[8]];
ctrl["2 cos(2 Pi f) with [8] and [8'] ages swapped",
  Simplify[2 Cos[2 Pi leanAges[[{1, 2, 3, 4, 5, 7, 6, 8}]]] - leanX[[3]]] === ConstantArray[0, 8]];

If[fails == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED (", fails, ")"]; Exit[1]];
