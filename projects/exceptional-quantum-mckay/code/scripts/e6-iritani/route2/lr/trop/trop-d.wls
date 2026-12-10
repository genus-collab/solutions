(* ---- TypeECRC scripts package, folder e6-iritani (Section 16 of main_E_backup.tex: the Iritani form of the CRC for E6).
   This block was inserted by the packer (pack-e6i.pl); the script below it is the original one with the path replacements listed in
   e6-iritani/PACKAGE.txt.  The package is located from this script's own path (the first element of $ScriptCommandLine, under
   "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth folders below scripts/e6-iritani:
     pkgIRoot = scripts/e6-iritani,  pkgRoot = scripts,  pkgProj = the folder that contains scripts/
     pkgData  = scripts/data              the shared data of the package (data/e6/e6-group-data.m)
     pkgSP    = scripts/e6-iritani/data   the inputs, in the folder layout of the original runs: every path that pointed into the scratch
                                           folder of the original runs now starts with pkgSP
     pkgCode  = scripts/e6-iritani        the code (the scripts and the libraries they load), in the same layout
     pkgOut   = scripts/out/e6-iritani    everything this script writes
   Writes (Put, PutAppend, Export, DumpSave, CreateDirectory) go through pkgPut, pkgPutAppend, ...: a target under pkgSP (or pkgData) is
   moved to the same relative path under pkgOut (pkgData: under pkgOut/scripts-data), so the shipped inputs are never overwritten; each
   redirection is printed as a line "[pkg] write -> ...".  Reads (Get, Import) go through pkgGet, pkgImport: a file that THIS run has
   written is read back from pkgOut; pkgGet loads a Wolfram library (.wl, .wls) under pkgSP from its packaged copy under pkgCode when
   there is one (the copy with the same path replacements); everything else is read where it is (Import, FileHash and the like always
   read the shipped, unmodified files).  pkgArgPath[s] reads a file argument relative to pkgSP unless it is an absolute path.  ---- *)
Global`pkgDepth = 3;
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e6-iritani";
If[! DirectoryQ[Global`pkgSP] || ! FileExistsQ[Global`pkgData <> "/e6/e6-group-data.m"],
  Print["FAIL  package data not found (", Global`pkgSP, ", ", Global`pkgData, "/e6/e6-group-data.m)"]; Exit[2]];
If[! DirectoryQ[Global`pkgOut], Quiet[CreateDirectory[Global`pkgOut, CreateIntermediateDirectories -> True]]];
Global`pkgWritten = {};
Global`pkgW[f_String] := Module[{g = StringReplace[f, "\\" -> "/"]}, Which[
    StringStartsQ[g, Global`pkgSP <> "/"], Global`pkgOut <> StringDrop[g, StringLength[Global`pkgSP]],
    StringStartsQ[g, Global`pkgData <> "/"], Global`pkgOut <> "/scripts-data" <> StringDrop[g, StringLength[Global`pkgData]],
    True, f]];
Global`pkgW[f_] := f;
Global`pkgPrep[f_String] := Module[{g = Global`pkgW[f]},
   If[g =!= f, Quiet[CreateDirectory[DirectoryName[g], CreateIntermediateDirectories -> True]]; Print["[pkg] write -> ", g]];
   Global`pkgWritten = Union[Global`pkgWritten, {g}]; g];
Global`pkgPrep[f_] := f;
Global`pkgPut[x___, f_String] := Put[x, Global`pkgPrep[f]];
Global`pkgPut[x___] := Put[x];
Global`pkgPutAppend[x___, f_String] := PutAppend[x, Global`pkgPrep[f]];
Global`pkgPutAppend[x___] := PutAppend[x];
Global`pkgExport[f_String, x___] := Export[Global`pkgPrep[f], x];
Global`pkgExport[x___] := Export[x];
Global`pkgDumpSave[f_String, x___] := DumpSave[Global`pkgPrep[f], x];
Global`pkgDumpSave[x___] := DumpSave[x];
Global`pkgCreateDirectory[f_String, ___] := With[{g = Global`pkgW[f]}, If[DirectoryQ[g], g, CreateDirectory[g, CreateIntermediateDirectories -> True]]];
Global`pkgCreateDirectory[x___] := CreateDirectory[x];
Global`pkgWrittenQ[f_String] := MemberQ[Global`pkgWritten, Global`pkgW[f]];
Global`pkgWrittenQ[_] := False;
Global`pkgCodeOf[f_String] := Module[{g = StringReplace[f, "\\" -> "/"], c},
   If[StringStartsQ[g, Global`pkgSP <> "/"] && StringEndsQ[g, {".wl", ".wls"}],
    c = Global`pkgCode <> StringDrop[g, StringLength[Global`pkgSP]]; If[FileExistsQ[c], c, f], f]];
Global`pkgGet[f_String, o___] := Get[If[Global`pkgWrittenQ[f], Global`pkgW[f], Global`pkgCodeOf[f]], o];
Global`pkgGet[x___] := Get[x];
Global`pkgImport[f_String, o___] := Import[If[Global`pkgWrittenQ[f], Global`pkgW[f], f], o];
Global`pkgImport[x___] := Import[x];
Global`pkgArgPath[s_String] := With[{u = StringTrim[s]}, If[StringStartsQ[u, "/"] || StringMatchQ[u, RegularExpression["^[A-Za-z]:[/\\\\].*"]], u, Global`pkgSP <> "/" <> u]];
Print["[pkg] e6-iritani package: script ", Global`pkgScript, "; inputs ", Global`pkgSP, "; outputs ", Global`pkgOut];
(* ---- end of the package block; the original script follows ---- *)
(* trop-d.wls -- agent trop, step D: assemble the exact model data (data/trop-models.m) and print the tables for report.md / conventions.md.
   D1  per corner: the six pairs (omega, omega - beta_p) of the 27 exchanged at the corner (in the model frame), with their Levi monomials;
   D2  the regime slope rules per arm (direction independent) and the slope tables along d for the 27 sheets and the 36 positive roots;
   D3  exact checks of the model data: the model critical points (lambda*, double roots), the canonical halves, the local Puiseux orders;
   D4  the data file. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/trop/trop-lib.wl"];
Print["trop-d.wls   ", DateString[]];
lv = Global`pkgGet[trDir <> "/data/trop-levi.m"]; a2 = Global`pkgGet[trDir <> "/data/trop-a2.m"]; b = Global`pkgGet[trDir <> "/data/trop-b.m"]; c = Global`pkgGet[trDir <> "/data/trop-c.m"];
labels = a2["labels"]; corner = a2["corner"]; kv = a2["kv"];
sheets = lv["sheets27"]; rmono = lv["rootMono"];
betaOf = <|"2" -> UnitVector[6, 6], "2''" -> UnitVector[6, 2], "2'" -> UnitVector[6, 4], "1''" -> UnitVector[6, 1], "1'" -> UnitVector[6, 5],
   "3" -> UnitVector[6, 3], "1" -> UnitVector[6, 3]|>;
redL[ex_] := Simplify[ex /. {ev[3] -> Qv[1]^2 Qv[2] Zv/(ev[1] ev[2]), fv[3] -> Qv[5]^2 Qv[4] Zv/(fv[1] fv[2]), gv[2] -> Qv[6] Zv/gv[1]}];
monoOf[w_] := Select[sheets, #["omega"] == w &][[1, "mono"]];

section["D1  the six exchanged pairs of the 27 at each corner (model frame)"];
pairs = Association[Table[l -> Module[{bt = betaOf[l], ws},
      ws = Select[G27, (Cart . #) . bt == 1 &];
      Table[<|"plus" -> w, "minus" -> w - bt, "monoPlus" -> monoOf[w], "monoMinus" -> monoOf[w - bt], "ratio" -> redL[monoOf[w]/monoOf[w - bt]]|>, {w, ws}]], {l, labels}]];
Do[Print["  ", l, " (", corner[l], ", beta = ", betaOf[l], "): ", Length[pairs[l]], " pairs; mu_+/mu_- = ", Union[pairs[l][[All, "ratio"]]],
   ";  grades of (plus, minus): ", Table[{(fw[[1]] - p["plus"])[[3]], (fw[[1]] - p["minus"])[[3]]}, {p, pairs[l]}]], {l, labels}];
chk["D1: every corner root has exactly six pairs in the 27, and all six ratios mu_+/mu_- equal the single root monomial e^{<beta,X'>}",
  AllTrue[labels, Length[pairs[#]] == 6 && Length[Union[pairs[#][[All, "ratio"]]]] == 1 &&
     Simplify[First[pairs[#]]["ratio"] - redL[Select[rmono, Function[r, r["beta"] == betaOf[#]]][[1, "mono"]]]] === 0 &]];

section["D2  slope rules and tables"];
Print["  regime slopes d log|.|/d log|Lambda| (direction independent; the regime boundaries are the levels):"];
Print["    node 3 : Z ~ -Lambda/E_3 above the C level (slope 1), Z ~ 1 below (0); the second node-3 root Q3 z2 z4 z6/Z is s_3 of the first"];
Print["    arm 12 : below E1^E2: (e1,e2,e3) ~ (1, Q1, Q1 Q2 Z) slopes (0,0,sZ); between E1^E2 and p1: (1, +-sqrt(-Q1^2 Q2 Z), ..) slopes (0,1/2,1/2); above p1: (Q1^2 Q2 Z)^{1/3} x cube roots of -1: (1/3,1/3,1/3)"];
Print["    arm 45 : the same with (Q5, Q4) and levels E4^E5, p5"];
Print["    arm 6  : below p6: (g1, g2) ~ (1, Q6 Z) slopes (0, sZ); above p6: +-sqrt(-Q6 Z) slopes (1/2, 1/2)"];
st = b["slopeTable"]; Lts = b["LtList"];
Print["  27 sheets: log|Lambda|/t = ", Lts, " (annuli along d: below 38 | 38-39 | 39-40 | 40-41 | 41-42 | 42-46 | above 46)"];
Do[Print["    omega = ", w, " (grade ", (fw[[1]] - w)[[3]], ", mu/E_1 = ", InputForm[monoOf[w]], "): ", Table[st[Lt]["sheets"][w], {Lt, Lts}]], {w, G27}];
Print["  36 positive roots (Re d<beta,X'>/d log Lambda):"];
Do[Print["    beta = ", r, ": ", Table[st[Lt]["roots"][r], {Lt, Lts}]], {r, posRoots}];
(* the top-annulus slopes are <beta, omega_3^vee>/6 = (alpha_3-coefficient of beta)/6 *)
chk["D2: in the top annulus every positive root has slope (alpha_3-coefficient)/6 (X' ~ X + (log Lambda/6) omega_3^vee at infinity)",
  AllTrue[posRoots, st[48]["roots"][#] == #[[3]]/6 &]];
chk["D2: in the top annulus every sheet has slope <omega, omega_3^vee>/6 = (alpha_3-coefficient of omega)/6",
  AllTrue[G27, st[48]["sheets"][#] == #[[3]]/6 &]];
chk["D2: below the C level every sheet and root has slope 0", AllTrue[Join[Values[st[37]["sheets"]], Values[st[37]["roots"]]], # == 0 &]];
ctrl["D2: the top-annulus rule fails one annulus lower (42-46)", ! AllTrue[posRoots, st[44]["roots"][#] == #[[3]]/6 &]];

section["D3  the model critical points (exact)"];
Module[{T, lam, Z, Q},
  chk["A1 model T^2 - T - lambda: the only finite critical value is lambda* = -1/4 (double root T = 1/2)", Solve[{T^2 - T - lam == 0, 2 T - 1 == 0}, {T, lam}] == {{T -> 1/2, lam -> -1/4}}];
  chk["A2 model T^3 - T^2 + lambda: critical values lambda* = 4/27 (double root T = 2/3, third root -1/3) and lambda = 0 (double root T = 0: the lower corner)",
   Sort[Solve[{T^3 - T^2 + lam == 0, 3 T^2 - 2 T == 0}, {T, lam}]] == Sort[{{T -> 0, lam -> 0}, {T -> 2/3, lam -> 4/27}}] &&
    Simplify[(T^3 - T^2 + 4/27) - (T - 2/3)^2 (T + 1/3)] === 0];
  (* run 2: run 1 compared with === against {0, (1 - Sqrt[Q])^2, (1 + Sqrt[Q])^2}, which fails structurally ((1 - Sqrt[Q])^2 is kept as (-1 + Sqrt[Q])^2);
     the differences are compared with 0 now *)
  chk["C model lambda = (1 - Z)(1 - Q/Z): critical points Z = +-sqrt(Q) (d lambda/dZ = 0 there), values (1 -+ sqrt(Q))^2, and e^{<alpha_3,X'>} = Z^2/Q = 1 there",
   Simplify[{D[(1 - Z) (1 - Q/Z), Z] /. Z -> Sqrt[Q], D[(1 - Z) (1 - Q/Z), Z] /. Z -> -Sqrt[Q], ((1 - Z) (1 - Q/Z) /. Z -> Sqrt[Q]) - (1 - Sqrt[Q])^2,
      ((1 - Z) (1 - Q/Z) /. Z -> -Sqrt[Q]) - (1 + Sqrt[Q])^2, (Z^2/Q /. Z -> Sqrt[Q]) - 1, (Z^2/Q /. Z -> -Sqrt[Q]) - 1}, Q > 0] === {0, 0, 0, 0, 0, 0}];
  ctrl["the swapped assignment (Z = +sqrt(Q) with (1 + sqrt(Q))^2) is rejected", Simplify[((1 - Z) (1 - Q/Z) /. Z -> Sqrt[Q]) - (1 + Sqrt[Q])^2, Q > 0] =!= 0];
  chk["local quadratic forms: A1 lambda + 1/4 = (T - 1/2)^2; A2 lambda - 4/27 = -(T - 2/3)^2 - (T - 2/3)^3; C lambda - (1-r)^2 = -r (Z/r + r/Z - 2)",
   Simplify[{(T^2 - T) + 1/4 - (T - 1/2)^2, (-(T^3 - T^2)) - 4/27 + (T - 2/3)^2 + (T - 2/3)^3, ((1 - Z) (1 - rr^2/Z)) - (1 - rr)^2 + rr (Z/rr + rr/Z - 2)}] === {0, 0, 0}];
  (* canonical integrands near the critical point: A1 log(T/(1-T)) = 4 (T - 1/2) + O(3); A2 log(Ta/Tb) with Ta - Tb = 2 (Ta - 2/3) + ..; C log(Z^2/Q) = 2 sigma, Z = r e^sigma *)
  chk["the canonical halves: A1 T^2 - T = -s/4 at T = 1/2 + i sqrt(s-1)/2 exactly; A2 T^2 (1 - T) - 4/27 = u^2 + i u^3 at T = 2/3 + i u exactly (so on lambda = 4 s/27, s > 1, the canonical T_a = 2/3 + i u with u > 0, u ~ sqrt(4 (s-1)/27))",
   Simplify[((T^2 - T) /. T -> 1/2 + I Sqrt[s - 1]/2) + s/4] === 0 && Expand[(T^2 (1 - T) /. T -> 2/3 + I u) - 4/27] === u^2 + I u^3];
  ctrl["a sign-flipped A1 quadratic form (lambda + 1/4 = -(T - 1/2)^2) is rejected by the same test", Simplify[(T^2 - T) + 1/4 + (T - 1/2)^2] =!= 0];
];
Print["  (the Puiseux orders at the ends of the models, used as error orders in trop-b: A1 bottom 1 / top 1/2; A2 bottom 1/2 / top 1/3; C bottom 1 / top 1)"];

section["D4  the data file"];
dict = Association[Table[l -> Module[{r10 = c["res"][{l, 10}], r20 = c["res"][{l, 20}]},
      <|"a" -> r20["a"], "m" -> r20["m"], "eps" -> Round[Re[r20["eps"]]], "N" -> Round[Re[r20["Nb"]]], "winvA" -> r20["betaG"],
        "psi" -> {10 -> r10["psi"], 20 -> r20["psi"]}, "phiEll" -> {10 -> r10["phiEll"], 20 -> r20["phiEll"]}, "pilotSign" -> r20["sign"],
        "nearest" -> {10 -> r10["nearest"], 20 -> r20["nearest"]}, "perm27" -> r20["perm"]|>], {l, labels}]];
Do[Print["  ", l, ": ", dict[l][[{"a", "m", "eps", "N", "winvA", "psi", "pilotSign"}]]], {l, labels}];
obsN = Association[Table[l -> Round[Re[c["res"][{"obstacles", 20}][l]]], {l, labels}]];
Print["  obstacle lifts N_j (j:0): ", obsN];
models = <|
   "note" -> "agent trop (Route 2, item 1): exact large-radius local models of the E6 Lambda-projection. Weights/roots in root coordinates; x_k = <alpha_k, X>; <c, X> = c . x.",
   "conventions" -> <|"Q" -> "Q_k = e^{-x_k}", "E" -> "E_i = e^{<omega_i, X>}", "z" -> "z_j = e^{<omega_j, X' - X>}", "sigma" -> -1, "Lambda" -> "Y_3(X) - Y_3(X')",
     "kappa" -> "kappa_p = e^{<kv_p, X>} = e^{(1/2)<lambda_p, X>} (the J_p exponent), log kappa_p := kv_p . x exactly (xi included)",
     "Levi" -> "e1 = z1, e2 = Q1 z2/z1, e3 = Q1 Q2 z3/z2; f1 = z5, f2 = Q5 z4/z5, f3 = Q5 Q4 z3/z4; g1 = z6, g2 = Q6 z3/z6; Z = z3"|>,
   "corners" -> Association[Table[l -> <|"label" -> l, "name" -> corner[l], "kv" -> kv[l], "levelAlongD" -> kv[l] . ddLR,
        "model" -> Which[MemberQ[{"2", "2''", "2'"}, l], "A1", MemberQ[{"1''", "1'"}, l], "A2", True, "C"],
        "lambdaStar" -> a2["lamStar"][l], "beta" -> betaOf[l],
        "pair" -> <|"2" -> "(g1, g2)", "2''" -> "(e2, e3)", "2'" -> "(f2, f3)", "1''" -> "(e1, e2)", "1'" -> "(f1, f2)", "3" -> "(Z, Q3 z2 z4 z6/Z), Z = +r", "1" -> "(Z, Q3 z2 z4 z6/Z), Z = -r"|>[l],
        "firstCorrection" -> (a2["firstOrder"][l]), "characterForm" -> a2["ellChar"][l], "predictedCharErrorAlongD" -> a2["predErr"][l]["min"],
        "sixPairs" -> pairs[l], "dictionary" -> dict[l], "obstacleLift" -> obsN[l]|>, {l, labels}]],
   "models" -> <|"A1" -> "T^2 - T - lambda = 0 (lambda = -T(1-T)); integrand lambda^h dlog(T/(1-T)); lambda* = -1/4; canonical: lambda = -s/4, log lambda = log(s/4) + i pi, T = 1/2 + i sqrt(s-1)/2",
     "A2" -> "T^3 - T^2 + lambda = 0 (lambda = T^2 (1 - T)); integrand lambda^h dlog(Ta/Tb); lambda* = 4/27; canonical: lambda = 4 s/27, log lambda real, Ta = the root with Im > 0 of the non-real pair",
     "C" -> "lambda = (1 - Z)(1 - Q/Z), Q = e^{-x_3}, r = e^{-x_3/2}; integrand lambda^h dlog(Z^2/Q); lambda*_- = (1 - r)^2 (label 3), lambda*_+ = (1 + r)^2 (label 1); canonical: lambda = lambda* s, log lambda = 2 Log(1 -+ r) + log s, Z = the root with |Z| > |r|"|>,
   "levi" -> lv["leviForm"], "sheets27" -> sheets, "rootMono" -> rmono,
   "slopeTableAlongD" -> st, "annuliAlongD" -> Lts,
   "regimeSlopes" -> <|"arm12" -> {{"below E1^E2", {0, 0, "sZ"}}, {"E1^E2..p1", {0, 1/2, 1/2}}, {"above p1", {1/3, 1/3, 1/3}}},
     "arm45" -> {{"below E4^E5", {0, 0, "sZ"}}, {"E4^E5..p5", {0, 1/2, 1/2}}, {"above p5", {1/3, 1/3, 1/3}}},
     "arm6" -> {{"below p6", {0, "sZ"}}, {"above p6", {1/2, 1/2}}}, "Z" -> {{"below C", 0}, {"above C", 1}}|>,
   "puiseuxOrders" -> <|"C" -> {1, 1}, "A1" -> {1, 1/2}, "A2" -> {1/2, 1/3}|>|>;
Global`pkgPut[models, trDir <> "/data/trop-models.m"];
Print["  wrote data/trop-models.m"];
summaryExit[];
