(* Independent cross-check of the 2I data typed into the Lean files (TypeECRC/BI/CharTable.lean XE,
   BI/Classes.lean csz/cent/ord, BI/Ages.lean fQ) against the project's group data file
   scripts/data/e8/e8-group-data.m (read only), and an independent rebuild of 2I from the paper's
   generators i, c6, g10 with exact arithmetic in Q(Sqrt[5]).
   One PASS/FAIL line per check; nonzero exit on failure. Run through run-wl-tc.sh. *)

fails = 0;
check[name_, cond_] := If[TrueQ[cond], Print["PASS ", name], fails++; Print["FAIL ", name]];

dataFile = "G:/My Drive/Projects/TypeECRC/scripts/data/e8/e8-group-data.m";
gd = Association[Get[dataFile]];
check["data file read", AssociationQ[gd] && KeyExistsQ[gd, "chi"]];

(* ---- the Lean data, typed as in the Lean files (phi = golden ratio, phiInv = phi - 1) ---- *)
phi = (1 + Sqrt[5])/2; pI = phi - 1;
leanX = {{1, 1, 1, 1, 1, 1, 1, 1, 1},
  {2, -2, 0, -1, 1, pI, -phi, phi, -pI},
  {2, -2, 0, -1, 1, -phi, pI, -pI, phi},
  {3, 3, -1, 0, 0, -pI, phi, phi, -pI},
  {3, 3, -1, 0, 0, phi, -pI, -pI, phi},
  {4, -4, 0, 1, -1, -1, -1, 1, 1},
  {4, 4, 0, 1, 1, -1, -1, -1, -1},
  {5, 5, 1, -1, -1, 0, 0, 0, 0},
  {6, -6, 0, 0, 0, 1, 1, -1, -1}};
leanCsz = {1, 1, 30, 20, 20, 12, 12, 12, 12};
leanCent = {120, 120, 4, 6, 6, 10, 10, 10, 10};
leanOrd = {1, 2, 4, 3, 6, 5, 5, 10, 10};
leanF = {0, 1/2, 1/4, 1/3, 1/6, 1/5, 2/5, 1/10, 3/10};
leanDims = {1, 2, 2, 3, 3, 4, 4, 5, 6};

(* ---- comparison with the data file (w = a primitive 120th root of unity) ---- *)
cyc = gd["cyclotomic"];
check["cyclotomic polynomial is Phi_120", Expand[cyc - Cyclotomic[120, w]] === 0];
phiW = Association[gd["fieldGens"]]["phi"];
check["data phi read", PolynomialQ[phiW, w] && !FreeQ[phiW, w]];
(* phi of the data file at w = Exp[2 Pi I/120] is the positive golden ratio (decision D2) *)
check["data phi at w = e^(2 pi i/120) is (1+Sqrt5)/2",
  FullSimplify[(phiW /. w -> Exp[2 Pi I/120]) - phi] === 0];
(* exact comparison modulo Phi_120 with phi -> data phi *)
leanXw = leanX /. Sqrt[5] -> 2 phiW - 1;
diffs = PolynomialRemainder[Expand[#], cyc, w] & /@ Flatten[gd["chi"] - leanXw];
check["character table = data file (exact, mod Phi_120)", AllTrue[diffs, # === 0 &]];
check["class sizes", gd["clSize"] === leanCsz];
check["centraliser orders", gd["centOrd"] === leanCent];
check["element orders", gd["orders"] === leanOrd];
check["dims", gd["dims"] === leanDims];
check["every class self-inverse", gd["invClass"] === Range[9]];
check["ages (first fraction) = fQ", (First /@ gd["ages"]) === leanF];
check["ages (pairs) = (f, 1-f) on twisted sectors",
  Rest[gd["ages"]] === ({#, 1 - #} & /@ Rest[leanF]) && First[gd["ages"]] === {0, 0}];
check["class names order", gd["classNames"] === {"1", "-1", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"}];
check["irrep names order", gd["irrNames"] === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"}];
check["Galois action on classes [5]<->[5'], [10]<->[10']", gd["galoisClass"] === {1, 2, 3, 4, 5, 7, 6, 9, 8}];

(* ---- independent rebuild of 2I from the paper's generators (exact, Q(Sqrt5)) ---- *)
qm[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := Expand /@ {a1 a2 - b1 b2 - c1 c2 - d1 d2,
   a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2};
gi = {0, 1, 0, 0}; c6 = {1, 1, 1, 1}/2; g10 = {phi, 1/phi, 1, 0}/2 // Simplify;
c3 = {-1, 1, 1, 1}/2;
canon[q_] := RootReduce /@ q;
grp = FixedPoint[Union[#, canon /@ Flatten[Table[qm[x, g], {x, #}, {g, {gi, c6, g10}}], 1]] &, {canon[{1, 0, 0, 0}]}];
check["|<i, c6, g10>| = 120", Length[grp] == 120];
tr[q_] := RootReduce[2 q[[1]]];
pw[q_, n_] := canon[Nest[qm[#, q] &, {1, 0, 0, 0}, n]];
repsQ = {{1, 0, 0, 0}, {-1, 0, 0, 0}, gi, c3, c6, pw[g10, 2], pw[g10, 4], g10, pw[g10, 3]};
check["representatives in the group", SubsetQ[grp, canon /@ repsQ]];
(* chi_2 = 2 re q on the representatives = row 2 of the table *)
check["chi_2(gamma_c) = 2 re(gamma_c) = row 2 of the table",
  AllTrue[Range[9], RootReduce[tr[repsQ[[#]]] - leanX[[2, #]]] === 0 &]];
(* classes by trace (SU(2)): sizes *)
sizes = Table[Count[grp, q_ /; RootReduce[tr[q] - leanX[[2, c]]] === 0], {c, 9}];
check["class sizes from the rebuilt group", sizes === leanCsz];
ordOf[q_] := Module[{x = canon[q], n = 1}, While[x =!= canon[{1, 0, 0, 0}], x = canon[qm[x, q]]; n++]; n];
check["element orders of the representatives", (ordOf /@ repsQ) === leanOrd];
(* 2 cos(2 pi f_c) = chi_2(gamma_c) *)
check["2 cos(2 pi f_c) = chi_2(gamma_c)", AllTrue[Range[9], FullSimplify[2 Cos[2 Pi leanF[[#]]] - leanX[[2, #]]] === 0 &]];
(* first orthogonality and the conjugate-table identity (real table) *)
G = DiagonalMatrix[leanCsz];
check["X . diag(|c|) . X^T = 120 Id", Simplify[leanX . G . Transpose[leanX]] === 120 IdentityMatrix[9]];
check["relations 3 = 2^2-1, 4' = 2 2', 4 = 2 3 - 2, 5 = 2 4 - 3, 6 = 2 3'",
  Simplify[{leanX[[4]] - (leanX[[2]]^2 - 1), leanX[[7]] - leanX[[2]] leanX[[3]],
     leanX[[6]] - (leanX[[2]] leanX[[4]] - leanX[[2]]), leanX[[8]] - (leanX[[2]] leanX[[6]] - leanX[[4]]),
     leanX[[9]] - leanX[[2]] leanX[[5]]}] === ConstantArray[0, {5, 9}]];
check["2', 3' = Galois conjugates of 2, 3",
  Simplify[{leanX[[3]] - (leanX[[2]] /. Sqrt[5] -> -Sqrt[5]), leanX[[5]] - (leanX[[4]] /. Sqrt[5] -> -Sqrt[5])}] ===
   ConstantArray[0, {2, 9}]];

(* negative controls: each must FAIL to match *)
badX = ReplacePart[leanX, {2, 6} -> -phi];
check["control: wrong entry chi_2([5]) = -phi differs from the data file",
  !AllTrue[PolynomialRemainder[Expand[#], cyc, w] & /@ Flatten[gd["chi"] - (badX /. Sqrt[5] -> 2 phiW - 1)], # === 0 &]];
swX = leanX[[All, {1, 2, 3, 4, 5, 7, 6, 8, 9}]];
check["control: columns [5]<->[5'] swapped differ from the data file",
  !AllTrue[PolynomialRemainder[Expand[#], cyc, w] & /@ Flatten[gd["chi"] - (swX /. Sqrt[5] -> 2 phiW - 1)], # === 0 &]];
check["control: Galois-conjugate embedding (phi -> 1-phi) breaks 2cos(2 pi f) = chi_2",
  !AllTrue[Range[9], FullSimplify[2 Cos[2 Pi leanF[[#]]] - (leanX[[2, #]] /. Sqrt[5] -> -Sqrt[5])] === 0 &]];

If[fails == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED (", fails, ")"]; Exit[1]];
