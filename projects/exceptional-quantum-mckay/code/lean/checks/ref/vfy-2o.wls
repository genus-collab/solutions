(* checks/ref/vfy-2o.wls (stage 6b, 13 Nov 2026): adopted from the stage-6 verifier's
   bo-verify/verify/vfy-2o.wls. Independent cross-check of the literals of the Lean sources, PARSED from the
   source files themselves (not retyped), against
   (A) the group data file scripts/data/e7/e7-group-data.m (read in place, read only),
   (B) the paper: the character table and class sizes PARSED from main_E_backup.tex (Section 17, The group;
       read in place, read only), the 2O ages PARSED from lem:hgages, and 2O built from the paper's
       quaternion description,
   (C) the value tables log Delta_c, D_X|_c through w^5 from the generating function
       w Exp[w th]/(Exp[w]-1) (no BernoulliB).
   One PASS/FAIL line per check, controls that must fail, nonzero exit on failure.
   Changes from the verifier's version: the tree root is found from the script's own location
   (First[$ScriptCommandLine] = <root>/checks/ref/vfy-2o.wls), not from an argument or a fixed path; the
   paper's table, sizes and ages are parsed from the .tex source (the verifier's typed copy is kept as a
   second check); the fQ_mem bound 0 <= f_c <= 1/2 (the only pin of f_c against 1 - f_c) is checked
   with a control.
   Run:  bash "G:/My Drive/Projects/TypeECRC/scripts/run-wl-tc.sh" 300 checks/ref/vfy-2o.wls > log 2>&1 *)

fails = 0;
check[name_, cond_] := If[TrueQ[cond], Print["PASS ", name], fails++; Print["FAIL ", name]];
ctrl[name_, cond_] := check["control (must differ): " <> name, ! TrueQ[cond]];

root = DirectoryName[ExpandFileName[First[$ScriptCommandLine]], 3];
projDir = "G:/My Drive/Projects/TypeECRC";
Print["tree root: ", root];
check["tree root contains TypeECRC/BO", DirectoryQ[FileNameJoin[{root, "TypeECRC", "BO"}]]];
leanSrc[f_] := Import[FileNameJoin[{root, "TypeECRC", "BO", f}], "Text", CharacterEncoding -> "UTF8"];
grp = leanSrc["Group.lean"]; clsS = leanSrc["Classes.lean"]; ctS = leanSrc["CharTable.lean"];
agS = leanSrc["Ages.lean"]; bnS = leanSrc["HgDXBern.lean"];

between[s_, a_, b_] := Module[{p = StringPosition[s, a, 1], q},
   q = StringPosition[StringDrop[s, p[[1, 2]]], b, 1];
   StringTake[StringDrop[s, p[[1, 2]]], q[[1, 1]] - 1]];
toExpr[s_] := ToExpression[StringReplace[s, {"r2E" -> "Sqrt[2]", "\n" -> " "}]];
r = Sqrt[2];

(* ---- parse the Lean literals ---- *)
xeTxt = between[ctS, "def XE : Matrix (Fin 8) (Fin 8) EO :=", "/--"];
xeTxt = StringReplace[StringTrim[xeTxt], {"!![" -> "{{", ";" -> "},{", "]" -> "}}"}];
XE = toExpr[xeTxt];
check["parsed XE is 8x8", Dimensions[XE] === {8, 8}];
listAfter[s_, a_] := toExpr["{" <> between[s, a, "]"] <> "}"];
csz = listAfter[clsS, "def csz (c : Fin 8) : \:2115 := (["];
cent = listAfter[clsS, "def cent (c : Fin 8) : \:2115 := (["];
ord = listAfter[clsS, "def ord (c : Fin 8) : \:2115 := (["];
repIdx = listAfter[clsS, "def rep (c : Fin 8) : BO := ((["];
clsL = listAfter[clsS, "def clsL : List (Fin 8) :=\n  ["];
fQ = listAfter[agS, "def fQ : Fin 8 \:2192 \:211a := !["];
dimL = listAfter[ctS, "def dimL : Fin 8 \:2192 \:2115 := !["];
Print["parsed csz=", csz, " cent=", cent, " ord=", ord, " rep=", repIdx, " fQ=", fQ, " dims=", dimL];
check["parsed lengths", Length /@ {csz, cent, ord, repIdx, clsL, fQ, dimL} === {8, 8, 8, 8, 48, 8, 8}];
(* x48: entries <z (a) (b), ...> *)
x48Txt = between[grp, "def x48 : Fin 48 \:2192 \:210d[EO] :=", "/--"];
zs = StringCases[x48Txt, "z (" ~~ a : Shortest[__] ~~ ") (" ~~ b : Shortest[__] ~~ ")" :> (ToExpression[a] + ToExpression[b] r)];
x48 = Partition[zs, 4]/2;  (* the elements themselves: x48 stores 2q *)
check["parsed 48 quaternions", Length[x48] == 48];
tabTxt = between[grp, "def tabL : List (List (Fin 48)) :=", "def tab "];
tabL = ToExpression[StringReplace[StringTrim[tabTxt], {"[" -> "{", "]" -> "}"}]];
check["parsed 48x48 multiplication table", Dimensions[tabL] === {48, 48}];

logTxt = between[bnS, "def logTable : Fin 8 \:2192 List \:211a :=\n  ![", "]]"];
leanLog = ToExpression["{" <> StringReplace[logTxt <> "]", {"[" -> "{", "]" -> "}"}] <> "}"];
dTxt = between[bnS, "def DTable : Fin 8 \:2192 List \:211a :=\n  ![", "]]"];
leanD = ToExpression["{" <> StringReplace[dTxt <> "]", {"[" -> "{", "]" -> "}"}] <> "}"];
check["parsed value tables 8x6", Dimensions[leanLog] === {8, 6} && Dimensions[leanD] === {8, 6}];

(* ---- (A) data file ---- *)
gd = Association[Get[projDir <> "/scripts/data/e7/e7-group-data.m"]];
w0 = Exp[2 Pi I/48];
z0[x_] := TrueQ[FullSimplify[x] == 0];
check["data: class names in the paper's order", gd["classNames"] === {"1", "-1", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"}];
check["data: irrep names", gd["irrNames"] === {"1", "1'", "2", "2'", "2''", "3", "3'", "4"}];
check["data: sizes = Lean csz", gd["clSize"] === csz];
check["data: centralisers = Lean cent", gd["centOrd"] === cent];
check["data: orders = Lean ord", gd["orders"] === ord];
check["data: dims = Lean dimL", gd["dims"] === dimL];
check["data: self-inverse classes", gd["invClass"] === Range[8]];
check["data: ages = (fQ, 1-fQ)", gd["ages"] === Table[If[c == 1, {0, 0}, {fQ[[c]], 1 - fQ[[c]]}], {c, 8}]];
dataX = gd["chi"] /. w -> w0;
check["data: chi table = Lean XE (all 64 entries)", AllTrue[Flatten[dataX - XE], z0]];
ctrl["data vs Galois-conjugate Lean table", AllTrue[Flatten[dataX - (XE /. Sqrt[2] -> -Sqrt[2])], z0]];

(* the paper's printed table, typed here from main_E_backup.tex Section 17 (line ~15224) *)
paperX = {{1, 1, 1, 1, 1, 1, 1, 1}, {1, 1, 1, 1, 1, -1, -1, -1}, {2, -2, 0, -1, 1, r, -r, 0},
   {2, -2, 0, -1, 1, -r, r, 0}, {2, 2, 2, -1, -1, 0, 0, 0}, {3, 3, -1, 0, 0, 1, 1, -1},
   {3, 3, -1, 0, 0, -1, -1, 1}, {4, -4, 0, 1, -1, 0, 0, 0}};
check["paper table (typed by the verifier) = parsed Lean XE", paperX === XE];
check["paper ages lem:hgages = Lean fQ", {0, 1/2, 1/4, 1/3, 1/6, 1/8, 3/8, 1/4} === fQ];
check["paper sizes/centralisers/orders", csz === {1, 1, 6, 8, 8, 6, 6, 12} && cent === {48, 48, 8, 6, 6, 8, 8, 4} && ord === {1, 2, 4, 3, 6, 8, 8, 4}];

(* ---- (B') the paper PARSED from main_E_backup.tex (read in place, read only; stage 6b) ---- *)
tex = StringReplace[Import[projDir <> "/main_E_backup.tex", "Text", CharacterEncoding -> "UTF8"], "\r\n" -> "\n"];
tabAnchor = "The irreducible characters, labelled $1,1',2,2',2'',3,3',4$ as in";
check["paper: the 2O table anchor occurs exactly once", StringCount[tex, tabAnchor] == 1];
texTab = between[tex, tabAnchor, "\\end{tabular}"];
texRows = Select[StringSplit[texTab, "\n"], StringStartsQ[#, "$\\chi_"] &];
cellVal[s_] := ToExpression[StringReplace[StringTrim[StringReplace[s, {"\\\\" -> "", "$" -> ""}]], "\\sqrt2" -> "Sqrt[2]"]];
texLabels = StringCases[#, StartOfString ~~ "$\\chi_" ~~ l : Shortest[__] ~~ "$" :> l][[1]] & /@ texRows;
texX = cellVal /@ Rest[StringSplit[#, "&"]] & /@ texRows;
Print["paper rows parsed: ", texLabels];
check["paper: row labels 1,1',2,2',2'',3,3',4", texLabels === {"1", "{1'}", "2", "{2'}", "{2''}", "3", "{3'}", "4"}];
texHead = Select[StringSplit[texTab, "\n"], StringStartsQ[#, "& $\\{1\\}$"] &];
check["paper: column header {1},{-1},[4],[3],[6],[8],[8'],[4']",
  Length[texHead] == 1 && (StringTrim /@ StringSplit[StringReplace[texHead[[1]], "\\\\" -> ""], "&"]) ===
    {"$\\{1\\}$", "$\\{-1\\}$", "$[4]$", "$[3]$", "$[6]$", "$[8]$", "$[8']$", "$[4']$"}];
check["paper: parsed table is 8x8", Dimensions[texX] === {8, 8}];
check["paper table (PARSED from the .tex) = parsed Lean XE", texX === XE];
check["paper table (PARSED) = the verifier's typed copy", texX === paperX];
ctrl["paper table (PARSED) vs Lean XE with rows 2, 2' swapped", texX === XE[[{1, 2, 4, 3, 5, 6, 7, 8}]]];
grpAnchor = "Its eight conjugacy classes, in the order of";
check["paper: the 2O class anchor occurs exactly once", StringCount[tex, grpAnchor] == 1];
grpSeg = between[tex, grpAnchor, tabAnchor];
texSizes = ToExpression["{" <> between[grpSeg, "the class sizes are $(", ")$"] <> "}"];
check["paper: class sizes (PARSED) = Lean csz", texSizes === csz];
hgSeg = between[tex, "\\label{lem:hgages}", "\\end{lem}"];
agesTxt = between[hgSeg, "2O:\\ ", ";\\qquad"];
texAges = StringCases[agesTxt, "\\tfrac" ~~ a : DigitCharacter ~~ b : (DigitCharacter | ("{" ~~ DigitCharacter .. ~~ "}")) :>
    ToExpression[a]/ToExpression[StringReplace[b, {"{" -> "", "}" -> ""}]]];
Print["paper 2O ages parsed (twisted sectors): ", texAges];
check["paper: ages of lem:hgages (PARSED; f_0 = 0) = Lean fQ", Prepend[texAges, 0] === fQ];
(* fQ_mem: 0 <= f_c <= 1/2, the only pin of f_c against 1 - f_c (all other data depend on the pair) *)
check["Lean fQ satisfies fQ_mem (0 <= f_c <= 1/2)", AllTrue[fQ, 0 <= # <= 1/2 &]];
ctrl["fQ_mem with the age of [8'] replaced by 5/8", AllTrue[ReplacePart[fQ, 7 -> 5/8], 0 <= # <= 1/2 &]];
ctrl["paper ages (PARSED) vs fQ with [8'] at 5/8", Prepend[texAges, 0] === ReplacePart[fQ, 7 -> 5/8]];

(* ---- (B) the group from the paper's description, vs the parsed x48 ---- *)
qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := Expand[{a1 a2 - b1 b2 - c1 c2 - d1 d2,
   a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2}];
qinv[{a_, b_, c_, d_}] := {a, -b, -c, -d};
e = IdentityMatrix[4];
paperG = Join[Flatten[Table[s e[[k]], {k, 4}, {s, {1, -1}}], 1], Tuples[{1/2, -1/2}, 4],
   Flatten[Table[(s1 e[[a]] + s2 e[[b]])/r, {a, 4}, {b, a + 1, 4}, {s1, {1, -1}}, {s2, {1, -1}}], 3]];
canon[q_] := Expand[RootReduce /@ q];
pG = canon /@ paperG; lG = canon /@ x48;
check["paper's 48 elements distinct", Length[Union[pG]] == 48];
check["Lean x48 (halved) = the paper's 48 elements as a set", Sort[pG] === Sort[lG]];
idx[q_] := Position[lG, canon[q], {1}, 1][[1, 1]];
check["Lean tab = quaternion product (all 2304)",
  And @@ Flatten[Table[idx[qmul[lG[[a]], lG[[b]]]] == tabL[[a, b]] + 1, {a, 48}, {b, 48}]]];
conjOrbit[q_] := Union[idx[qmul[qmul[#, q], qinv[#]]] & /@ lG];
orbits = conjOrbit /@ lG;
check["Lean clsL = the conjugacy partition", AllTrue[Range[48], orbits[[#]] === Flatten[Position[clsL, clsL[[#]]]] &]];
(* paper's descriptions of the classes, by quaternion coordinates *)
paperCls[q_] := Which[q == {1, 0, 0, 0}, 0, q == {-1, 0, 0, 0}, 1,
   q[[1]] == 0 && Count[q, 0] == 3, 2, q[[1]] == -1/2, 3, q[[1]] == 1/2, 4,
   q[[1]] == 1/r, 5, q[[1]] == -1/r, 6, q[[1]] == 0 && Count[q, 0] == 2, 7];
check["Lean clsL = the paper's class descriptions (label by label)", (paperCls /@ lG) === clsL];
reps = lG[[repIdx + 1]];
check["representatives in their classes", (paperCls /@ reps) === Range[0, 7]];
check["sizes from the group", Table[Count[clsL, c], {c, 0, 7}] === csz];
check["centralisers from the group", Table[Count[lG, g_ /; qmul[g, reps[[c]]] === qmul[reps[[c]], g]], {c, 8}] === cent];
qpow[q_, n_] := Nest[canon[qmul[#, q]] &, {1, 0, 0, 0}, n];
check["orders from the group", Table[Module[{n = 1}, While[qpow[reps[[c]], n] =!= {1, 0, 0, 0}, n++]; n], {c, 8}] === ord];
check["every class self-inverse", AllTrue[Range[48], clsL[[idx[qinv[lG[[#]]]]]] == clsL[[#]] &]];
check["chi_2 = 2 Re (trace) on all 48", AllTrue[Range[48], z0[XE[[3, clsL[[#]] + 1]] - 2 lG[[#, 1]]] &]];
check["2 cos(2 pi f_c) = chi_2(gamma_c)", AllTrue[Range[8], z0[2 Cos[2 Pi fQ[[#]]] - XE[[3, #]]] &]];
ctrl["2 cos with [8],[8'] ages swapped", AllTrue[Range[8], z0[2 Cos[2 Pi fQ[[{1, 2, 3, 4, 5, 7, 6, 8}]][[#]]] - XE[[3, #]]] &]];
(* eigenvalues of the paper's SU(2) matrix at the representatives *)
msu[{a_, b_, c_, d_}] := {{a + I b, c + I d}, {-c + I d, a - I b}};
check["eigenvalues of rho(gamma_c) = exp(+-2 pi i f_c)",
  AllTrue[Range[8], Sort[N[Eigenvalues[msu[reps[[#]]]], 30]] == Sort[N[{Exp[2 Pi I fQ[[#]]], Exp[-2 Pi I fQ[[#]]]}, 30]] &]];
(* the genuine characters from the group, via class sums: first orthogonality and Burnside *)
check["first orthogonality (sum over the group)", Simplify[XE . DiagonalMatrix[csz] . Transpose[XE]] === 48 IdentityMatrix[8]];
check["sum of dim^2 = 48", Total[dimL^2] == 48];
(* characters genuinely of representations: chi_2 = trace rho, the others via the tensor relations, and the
   central characters integral on class sums (algebraic integers in Z[sqrt2]) *)
check["tensor relations (paper)", Simplify[{XE[[4]] - XE[[3]] XE[[2]], XE[[6]] - (XE[[3]]^2 - 1), XE[[7]] - XE[[6]] XE[[2]], XE[[8]] - XE[[3]] XE[[5]]}] === ConstantArray[0, {4, 8}]];
wch = Table[csz[[c]] XE[[b, c]]/XE[[b, 1]], {b, 8}, {c, 8}];
check["central characters = eq:E7w (twisted sectors)",
  Simplify[wch[[All, 2 ;;]] - {{1, 6, 8, 8, 6, 6, 12}, {1, 6, 8, 8, -6, -6, -12}, {-1, 0, -4, 4, 3 r, -3 r, 0},
      {-1, 0, -4, 4, -3 r, 3 r, 0}, {1, 6, -4, -4, 0, 0, 0}, {1, -2, 0, 0, 2, 2, -4}, {1, -2, 0, 0, -2, -2, 4},
      {-1, 0, 2, -2, 0, 0, 0}}] === ConstantArray[0, {8, 7}]];
(* class-sum structure constants from the group multiplication: K_a K_b = sum n^m_ab K_m; central characters
   must be ring homs of the class algebra (Conv in the form of the class algebra) *)
classMembers = Table[Flatten[Position[clsL, c]], {c, 0, 7}];
nab = Table[Count[Flatten[Table[tabL[[x, y]] + 1, {x, classMembers[[a]]}, {y, classMembers[[b]]}]], z_ /; z == classMembers[[m, 1]]], {a, 8}, {b, 8}, {m, 8}];
check["central characters are homs of the class algebra (from the group's multiplication)",
  AllTrue[Flatten[Table[wch[[i, a]] wch[[i, b]] - Sum[nab[[a, b, m]] wch[[i, m]], {m, 8}], {i, 8}, {a, 8}, {b, 8}]], z0]];
ctrl["class algebra hom with columns [3]<->[6] swapped",
  Module[{p = {1, 2, 3, 5, 4, 6, 7, 8}, ws}, ws = wch[[All, p]];
   AllTrue[Flatten[Table[ws[[i, a]] ws[[i, b]] - Sum[nab[[a, b, m]] ws[[i, m]], {m, 8}], {i, 8}, {a, 8}, {b, 8}]], z0]]];

(* ---- (C) value tables from the generating function ---- *)
gen = Series[w Exp[w th]/(Exp[w] - 1), {w, 0, 8}];
bG[m_, t_] := (m! SeriesCoefficient[gen, m]) /. th -> t;
lines = Table[If[c == 1, {0, 0}, {fQ[[c]], 1 - fQ[[c]]}], {c, 8}];
logD[l_] := Sum[Sum[bG[k + 1, t], {t, l}]/((k + 1) k) w^k, {k, 1, 6}];
cf[p_] := Table[SeriesCoefficient[p, {w, 0, k}], {k, 0, 5}];
refLog = cf[logD[#]] & /@ lines;
refD = cf[Series[Exp[-logD[#]], {w, 0, 6}]] & /@ lines;
Do[check["log Delta_c through w^5, class " <> ToString[c - 1], refLog[[c]] === leanLog[[c]]], {c, 8}];
Do[check["D_X|_c through w^5, class " <> ToString[c - 1], refD[[c]] === leanD[[c]]], {c, 8}];
check["prefactor exponent sum(1/2 - th): 1 on {1}, 0 else", (Total[1/2 - #] & /@ lines) === {1, 0, 0, 0, 0, 0, 0, 0}];
ctrl["D_X with [8] age 3/8", cf[Series[Exp[-logD[{3/8, 5/8}]], {w, 0, 6}]] === leanD[[6]]];
ctrl["log Delta with sign flipped (Delta^-1)", -refLog === leanLog];
ctrl["D_X with age 1/8 + 1/12", cf[Series[Exp[-logD[{1/8 + 1/12, 7/8 - 1/12}]], {w, 0, 6}]] === leanD[[6]]];

If[fails == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED (", fails, ")"]; Exit[1]];
