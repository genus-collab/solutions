(* verify-2I.wls: independent reference for the 2I Lean files (verifier, 12 Nov 2026).
   Adopted into checks/ref on 13 Nov 2026 (stage 6b, I4): the Lean root is located from the script's own path
   (First[$ScriptCommandLine], two folders up), so the check reads the sources of the tree it sits in.
   Reads the Lean sources of that tree (parsed, not copied), the paper's table from
   main_E_backup.tex (read only) and scripts/data/e8/e8-group-data.m (read only).
   Rebuilds 2I from the paper's generators with exact arithmetic in Q(sqrt5), independently of the builder's scripts.
   Value tables: reference A from the generating function w Exp[w t]/(Exp[w]-1) applied to eq:Deltafinal over the
   two lines of each sector (all orders, not only the odd ones); reference B from Mathematica's asymptotic expansion of
   LogGamma (the Stirling tail of lem:hgages), with no Bernoulli polynomial at all.
   One PASS/FAIL line per check, controls must FAIL-to-match, nonzero exit on failure. ASCII only. *)

fails = 0;
check[name_, cond_] := If[TrueQ[cond], Print["PASS ", name], fails++; Print["FAIL ", name]];

root = StringReplace[FileNameJoin[Drop[FileNameSplit[ExpandFileName[First[$ScriptCommandLine]]], -3]], "\\" -> "/"] <> "/";
Print["Lean root: ", root];
If[!FileExistsQ[root <> "TypeECRC/BI/CharTable.lean"], Print["FAIL Lean root not found"]; Exit[1]];
tex = "G:/My Drive/Projects/TypeECRC/main_E_backup.tex";
dataF = "G:/My Drive/Projects/TypeECRC/scripts/data/e8/e8-group-data.m";

readTxt[f_] := Import[f, "Text"];
ph = (1 + Sqrt[5])/2;   (* decision D2 *)
eq[a_, b_] := TrueQ[RootReduce[ExpToTrig[a - b]] == 0] || TrueQ[FullSimplify[ExpToTrig[a - b]] == 0];
eqM[a_, b_] := Dimensions[a] === Dimensions[b] && AllTrue[Flatten[a - b], eq[#, 0] &];

(* ---------- 1. the Lean table XE (parsed from CharTable.lean) ---------- *)
ct = readTxt[root <> "TypeECRC/BI/CharTable.lean"];
xeTxt = First[StringCases[ct, "def XE" ~~ Shortest[__] ~~ "!![" ~~ body : Shortest[__] ~~ "]" :> body]];
xeTxt = StringReplace[xeTxt, {"phiInvZ" -> "(ph-1)", "phiZ" -> "ph"}];
leanX = ToExpression[StringSplit[#, ","]] & /@ StringSplit[xeTxt, ";"];
check["Lean XE parsed as 9x9", Dimensions[leanX] === {9, 9}];

(* ---------- 2. the paper's table (parsed from the tex) ---------- *)
texS = readTxt[tex];
sec = First[StringPosition[texS, "\\label{ssec:E8defs}"]][[1]];
texSub = StringTake[texS, {sec, sec + 6000}];
tab = First[StringCases[texSub, "\\hline" ~~ body : Shortest[__] ~~ "\\end{tabular}" :> body]];
rows = Select[StringSplit[tab, "\\\\"], StringContainsQ[#, "chi"] &];
toVal[s_] := ToExpression[StringReplace[StringTrim[s], {"$" -> "", "\\phi^{-1}" -> "(ph-1)", "\\phi" -> "ph"}]];
paperX = (toVal /@ Rest[StringSplit[#, "&"]]) & /@ rows;
paperLabels = StringTrim[StringReplace[First[StringSplit[#, "&"]], {"$" -> "", "\\chi_" -> "", "{" -> "", "}" -> ""}]] & /@ rows;
Print["paper row labels: ", paperLabels];
check["paper table parsed as 9x9", Dimensions[paperX] === {9, 9}];
check["paper row labels 1,2,2',3,3',4,4',5,6", paperLabels === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"}];
check["Lean XE = paper table (81 entries, exact)", eqM[leanX, paperX]];
check["control: Lean XE with columns [5]<->[5'] differs from the paper (must differ)", ! eqM[leanX[[All, {1, 2, 3, 4, 5, 7, 6, 8, 9}]], paperX]];
check["control: rows 2<->2' differ from the paper (must differ)", ! eqM[leanX[[{1, 3, 2, 4, 5, 6, 7, 8, 9}]], paperX]];

(* ---------- 3. the group data file ---------- *)
gd = Association[Get[dataF]];
wv = Exp[2 Pi I/120];
dataX = gd["chi"] /. w -> wv;
check["data chi = Lean XE (exact, w = e^(2 pi i/120))", eqM[dataX, leanX]];
check["data class names", gd["classNames"] === {"1", "-1", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"}];
check["data irrep names", gd["irrNames"] === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"}];

(* Lean class data parsed from Classes.lean *)
cl = readTxt[root <> "TypeECRC/BI/Classes.lean"];
vecOf[name_] := ToExpression["{" <> First[StringCases[cl, "def " <> name <> " (c : Fin 9) : " ~~ Shortest[__] ~~ "![" ~~ b : Shortest[__] ~~ "]" :> b]] <> "}"];
leanCsz = vecOf["csz"]; leanCent = vecOf["cent"]; leanOrd = vecOf["ord"];
check["Lean csz = data clSize = paper (1,1,30,20,20,12,12,12,12)", leanCsz === gd["clSize"] === {1, 1, 30, 20, 20, 12, 12, 12, 12}];
check["Lean cent = data centOrd = paper", leanCent === gd["centOrd"] === {120, 120, 4, 6, 6, 10, 10, 10, 10}];
check["Lean ord = data orders = paper", leanOrd === gd["orders"] === {1, 2, 4, 3, 6, 5, 5, 10, 10}];
check["data invClass = identity", gd["invClass"] === Range[9]];

(* ---------- 4. independent rebuild of 2I from the paper's generators ---------- *)
qm[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := Expand /@ {a1 a2 - b1 b2 - c1 c2 - d1 d2,
   a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2};
one = {1, 0, 0, 0};
qi = {0, 1, 0, 0}; c6 = {1, 1, 1, 1}/2; g10 = {ph, ph - 1, 1, 0}/2; c3 = {-1, 1, 1, 1}/2;
gens = Expand /@ {qi, c6, g10};
grp = {one}; frontier = {one};
While[frontier =!= {},
  new = DeleteDuplicates[Flatten[Table[qm[x, g], {x, frontier}, {g, gens}], 1]];
  new = Select[new, ! MemberQ[grp, #] &];
  grp = Join[grp, new]; frontier = new];
check["|<i, c6, g10>| = 120", Length[grp] == 120];
qinv[{a_, b_, c_, d_}] := {a, -b, -c, -d};
qpow[x_, n_] := Nest[qm[#, x] &, one, n];
reps = Expand /@ {one, -one, qi, c3, c6, qpow[g10, 2], qpow[g10, 4], g10, qpow[g10, 3]};
check["representatives lie in the group", AllTrue[reps, MemberQ[grp, #] &]];
ordOf[x_] := Module[{k = 1, y = x}, While[y =!= one, y = qm[y, x]; k++]; k];
check["orders of c3, c6, g10 = 3, 6, 10", {ordOf[Expand[c3]], ordOf[Expand[c6]], ordOf[Expand[g10]]} === {3, 6, 10}];
check["element orders of the representatives", ordOf /@ reps === {1, 2, 4, 3, 6, 5, 5, 10, 10}];
conjClass[x_] := DeleteDuplicates[Table[qm[qm[g, x], qinv[g]], {g, grp}]];
classes = conjClass /@ reps;
check["class sizes", Length /@ classes === {1, 1, 30, 20, 20, 12, 12, 12, 12}];
check["the 9 classes partition the group", Sort[Flatten[classes, 1]] === Sort[grp]];
check["centraliser orders", Table[Count[grp, g_ /; qm[g, x] === qm[x, g]], {x, reps}] === {120, 120, 4, 6, 6, 10, 10, 10, 10}];
check["every class self-inverse", AllTrue[classes, Sort[qinv /@ #] === Sort[#] &]];
check["chi_2 = 2 re(gamma_c) = Lean row 2", eqM[{2 First /@ reps}, {leanX[[2]]}]];
check["first orthogonality of the Lean table with the sizes", eqM[leanX . DiagonalMatrix[leanCsz] . Transpose[leanX], 120 IdentityMatrix[9]]];
check["chi_3 = chi_2^2 - 1", eqM[{leanX[[4]]}, {leanX[[2]]^2 - 1}]];
gal[x_] := x /. Sqrt[5] -> -Sqrt[5];
check["chi_2' = Galois conjugate of chi_2", eqM[{leanX[[3]]}, {gal[leanX[[2]]]}]];
check["chi_3' = Galois conjugate of chi_3", eqM[{leanX[[5]]}, {gal[leanX[[4]]]}]];
(* character of the defining representation summed over a class: class function check via trace *)
check["chi_2 is 2 re on every element of each class", AllTrue[Range[9], Function[c, AllTrue[classes[[c]], eq[2 First[#], leanX[[2, c]]] &]]]];
(* control: Galois-conjugate embedding would give a different chi_2 row *)
check["control: chi_2 under sqrt5 -> -sqrt5 differs from 2 re (must differ)", ! eqM[{gal[leanX[[2]]]}, {2 First /@ reps}]];

(* ---------- 5. ages ---------- *)
ag = readTxt[root <> "TypeECRC/BI/Ages.lean"];
leanF = ToExpression["{" <> First[StringCases[ag, "def fQ" ~~ Shortest[__] ~~ "![" ~~ b : Shortest[__] ~~ "]" :> b]] <> "}"];
paperF = {0, 1/2, 1/4, 1/3, 1/6, 1/5, 2/5, 1/10, 3/10};
check["Lean fQ = lem:hgages ages (with f_0 = 0)", leanF === paperF];
check["Lean fQ = first entries of data ages; pairs (f, 1-f)", leanF === First /@ gd["ages"] && AllTrue[Rest[gd["ages"]], Total[#] == 1 &]];
check["2 cos(2 pi f_c) = chi_2(gamma_c) exactly (D2)", AllTrue[Range[9], eq[2 Cos[2 Pi leanF[[#]]], leanX[[2, #]]] &]];
check["eigenvalues of gamma_c are exp(+-2 pi i f_c) (charpoly of the 2x2 matrix)", AllTrue[Range[9], Function[c,
   Module[{a, b, cc, d, m}, {a, b, cc, d} = reps[[c]];
     m = {{a + b I, cc + d I}, {-cc + d I, a - b I}};
     AllTrue[CoefficientList[Expand[CharacteristicPolynomial[m, xx] - (xx - Exp[2 Pi I leanF[[c]]]) (xx - Exp[-2 Pi I leanF[[c]]])], xx], eq[#, 0] &]]]]];
check["control: ages of [5], [5'] exchanged violate 2 cos = chi_2 (must differ)", ! eq[2 Cos[2 Pi 2/5], leanX[[2, 6]]]];
check["control: ages of [10], [10'] exchanged violate 2 cos = chi_2 (must differ)", ! eq[2 Cos[2 Pi 3/10], leanX[[2, 8]]]];

(* ---------- 6. value tables ---------- *)
hb = readTxt[root <> "TypeECRC/BI/HgDXBern.lean"];
tblOf[name_] := ToExpression["{" <> StringReplace[First[StringCases[hb, "def " <> name <> " : Fin 9" ~~ Shortest[__] ~~ "![" ~~ b : Shortest[__] ~~ "]]" :> b]] <> "]", {"[" -> "{", "]" -> "}"}] <> "}"];
leanLog = tblOf["logTable"]; leanD = tblOf["DTable"];
check["Lean logTable, DTable parsed as 9x6", Dimensions[leanLog] === {9, 6} && Dimensions[leanD] === {9, 6}];
lines = Table[If[c == 1, {0, 0}, {leanF[[c]], 1 - leanF[[c]]}], {c, 9}];
(* reference A: generating function, eq:Deltafinal over the lines, all orders k = 1..5 *)
genCL = CoefficientList[Normal[Series[w Exp[w t]/(Exp[w] - 1), {w, 0, 8}]], w];
bA[m_, th_] := Expand[m! genCL[[m + 1]]] /. t -> th;
logA[ls_] := Sum[Sum[bA[k + 1, th], {th, ls}]/(k (k + 1)) w^k, {k, 1, 5}];
coeffs6[p_] := Table[Coefficient[Expand[p], w, k], {k, 0, 5}];
refLogA = coeffs6[logA[#]] & /@ lines;
refDA = coeffs6[Normal[Series[Exp[-logA[#]], {w, 0, 5}]]] & /@ lines;
check["reference A (generating function): log Delta_c = Lean logTable, all 9 classes", refLogA === leanLog];
check["reference A (generating function): D_X|_c = Lean DTable, all 9 classes", refDA === leanD];
(* reference B: Stirling tail of LogGamma, no Bernoulli polynomials: tail of log Gamma(x + y) at x = 1/w *)
tailB[y_] := Module[{s}, s = Normal[Series[LogGamma[x + y] - ((x + y - 1/2) Log[x] - x + Log[2 Pi]/2), {x, Infinity, 6}]];
   Expand[s /. x -> 1/w]];
logB[ls_] := Expand[Total[tailB /@ ls]];
refLogB = coeffs6[logB[#]] & /@ lines;
check["reference B (LogGamma asymptotics): log Delta_c = Lean logTable", refLogB === leanLog];
refDB = coeffs6[Normal[Series[Exp[-logB[#]], {w, 0, 5}]]] & /@ lines;
check["reference B: D_X|_c = Lean DTable", refDB === leanD];
check["odd orders only in log Delta_c", AllTrue[leanLog, #[[1]] == 0 && #[[3]] == 0 && #[[5]] == 0 &]];
(* controls: each must differ *)
check["control: age shift +1/12 at [5] differs", coeffs6[logA[{1/5 + 1/12, 4/5 - 1/12}]] =!= leanLog[[6]]];
check["control: Delta for D_X differs at [10]", coeffs6[Normal[Series[Exp[logA[lines[[8]]]], {w, 0, 5}]]] =!= leanD[[8]]];
check["control: [5'] lines give a different D_X than [5]", refDA[[7]] =!= leanD[[6]]];
check["control: B_1 sign flipped (w e^{w t}/(1 - e^{-w})) differs", Module[{cl2, b2},
   cl2 = CoefficientList[Normal[Series[w Exp[w t]/(1 - Exp[-w]), {w, 0, 8}]], w];
   b2[m_, th_] := Expand[m! cl2[[m + 1]]] /. t -> th;
   coeffs6[Sum[Sum[b2[k + 1, th], {th, lines[[3]]}]/(k (k + 1)) w^k, {k, 1, 5}]] =!= leanLog[[3]]]];
check["control: truncation at w^3 differs", coeffs6[Normal[Series[Exp[-logA[lines[[3]]]], {w, 0, 3}]]] =!= leanD[[3]]];

Print[If[fails == 0, "ALL CHECKS PASSED", "SOME CHECKS FAILED (" <> ToString[fails] <> ")"]];
Exit[If[fails == 0, 0, 1]];
