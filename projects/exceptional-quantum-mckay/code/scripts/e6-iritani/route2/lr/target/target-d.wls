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
(* target-d.wls (agent "target", item 3d, 29 Sep 2026): C_target (target-a, data/e6lr-target.m) next to the large-t path geometry (target-c, data/e6lr-geometry.m).
   Prints, per thimble, the row C_b = beta_b u + delta_b and the itinerary of its string (vertices with level, column, q-exponent (Im - phi)/pi and side; for
   every edge the levels crossed with the q-exponent interval between the two lifts it passes, degenerate crossings marked), and tests EXACT coincidences
   between the two sides (observations on the data, not derivations):
   D1  every string meets every level 38..46 (its Re-range covers them), matching the zero pattern of C_target (every thimble sees every column).
   D2  the correction delta_b sits on the column of the level of b's own START (T[1']: p5, T[1'']: p1, T[2]: p6, T[2']: E4^E5 (+ p5), T[2'']: E1^E2 (+ p1),
       T[3]: C (the R entry), T[1]: none); in labelling A this fails (control).
   D3  delta_b = q^{s_b} (q^a - q^{-a}) on the start column, s_b = the q-exponent of the start vertex (from the continued logs), a = 1 at the levels of the
       quadratic model -w(1-w) (39, 40, 42) and a = 2 at the levels of the cubic model w(1-w)^2 (41, 46); T[3]: R = 2 i q^{s_3}.  Controls: s_b + 2 (the next
       lift) and a exchanged must fail.
   D4  beta_b against the q-exponents of the C-level (38) vertices of the string: the sum over them, with the data. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
f2[x_] := ToString[NumberForm[N[x], {6, 2}]];
scr = Global`pkgSP;
dir = scr <> "/route2/lr/target"; dataDir = dir <> "/data";
Print["target-d.wls  ", DateString[], "  ", $Version];
tg = Global`pkgGet[dataDir <> "/e6lr-target.m"]; geo = Global`pkgGet[dataDir <> "/e6lr-geometry.m"];
{labels, CT, CTA, beta, delta, u} = tg /@ {"labels", "Ctarget", "CtargetA", "beta", "delta", "u"};
{labs, lev, colsG, sigma} = geo /@ {"labs", "levels", "columns", "sigma"};
str = geo["strings"];
colNames = {"E1^E2", "p1", "E4^E5", "p5", "p6", "W", "R"};
colOfLevel = <|39 -> 1, 41 -> 2, 40 -> 3, 46 -> 4, 42 -> 5, 38 -> {6, 7}|>;
aOfLevel = <|39 -> 1, 40 -> 1, 42 -> 1, 41 -> 2, 46 -> 2|>;
parseId[s_String] := ToExpression[StringSplit[s, ":"]];
(* the classification of a crossing (regular / 1/t / all orders) from target-c's limit analysis (e6lr-geometry.m, key predicted; per label, per edge) *)
typeOf[lab_, edge_, j_] := Module[{pe = geo["predicted"][lab]}, If[edge > Length[pe], "?", SelectFirst[pe[[edge]], #["j"] == j &, <|"type" -> If[MemberQ[{4, 7}, j], "plateau", "?"]|>]["type"]]];

section["the side-by-side table (t = 20 geometry; identical combinatorics at t = 10, 15)"];
itin[lab_] := Module[{a = str[{20, lab}], vs, es, out = {}},
   vs = a["verts"]; es = a["edges"];
   Do[AppendTo[out, vs[[i]]["id"] <> " [L" <> ToString[vs[[i]]["level"]] <> " " <> colsG[[parseId[vs[[i]]["id"]][[1]]]] <> ", e" <> ToString[Round[vs[[i]]["expo"]]] <>
       If[i == 1, ", start", ", " <> If[vs[[i]]["side"] > 0, "+", "-"]] <> "]"];
     AppendTo[out, "(" <> If[es[[i]]["dir"] > 0, "out", "in"] <> ": " <> StringRiffle[Table[Module[{lo = sigma[[c["j"]]] + 2 c["nBelow"]},
          "L" <> ToString[c["level"]] <> " e(" <> ToString[lo] <> "," <> ToString[lo + 2] <> ")" <> Switch[typeOf[lab, i, c["j"]], "1/t", "*", "all orders", "**", _, ""]], {c, es[[i]]["cross"]}], " "] <> ")"], {i, Length[vs]}];
   AppendTo[out, "far [arg " <> If[a["k0"] == 0, "0", "pi"] <> "]"];
   StringRiffle[out, " "]];
Do[Module[{b = First[First[Position[labels, lab]]]},
   Print[""];
   Print["  T[", lab, "]: C_target = ", Table[colNames[[c]] -> CT[[b, c]], {c, 7}]];
   Print["      = beta u + delta,  beta = ", Factor[beta[[b]]], ",  delta = ", Table[If[delta[[b, c]] === 0, Nothing, colNames[[c]] -> Factor[delta[[b, c]]]], {c, 7}]];
   Print["      string: ", itin[lab]];
   Print["      winding ", f2[str[{20, lab}]["winding"]], " turns; plateau partners: ", {#["vertex"], #["partner"], #["sideIn"], #["sideOut"]} & /@ str[{20, lab}]["partner"]]], {lab, labels}];
Print[""];
Print["  (e = q-exponent (Im ell - phi_col)/pi relative to the J-branch of the column of that level; a crossing 'L e(m, m+2)' passes between the two lifts of that level's"];
Print["   critical value with q-exponents m and m + 2; '*' = degenerate at order 1/t, '**' = degenerate to all orders in 1/t (on a lift in the limit; e6lr-geometry.m, key predicted))"];

section["D1  every string meets every level"];
chk["every string's Re-range covers all levels 38..46 (from a level-38 vertex to the far end beyond 46) at t = 10, 15, 20, matching C_target's zero pattern (all P and W entries nonzero)",
  AllTrue[Flatten[Table[{t, lab}, {t, {10, 15, 20}}, {lab, labels}], 1], str[#]["reRangeLevels"][[1]] < 38 + 1/100 && str[#]["reRangeLevels"][[2]] > 46 &] &&
   AllTrue[Flatten[CT[[All, 1 ;; 6]]], # =!= 0 &]];

section["D2  where the corrections sit"];
startCol[lab_] := Module[{j = parseId[str[{20, lab}]["verts"][[1]]["id"]][[1]]}, colOfLevel[lev[[j]]]];
supp[mat_, b_] := Flatten[Position[Expand[mat[[b]] - beta[[b]] u], _?(# =!= 0 &), {1}, Heads -> False]];
Do[Print["  T[", lab, "]: start level ", lev[[parseId[str[{20, lab}]["verts"][[1]]["id"]][[1]]]], " (column ", startCol[lab] /. {x_List :> "C", c_Integer :> colNames[[c]]}, "); delta supported on ",
   colNames[[#]] & /@ supp[CT, First[First[Position[labels, lab]]]]], {lab, labels}];
okB = AllTrue[labels, Module[{b = First[First[Position[labels, #]]], sc = startCol[#], s},
     s = supp[CT, b]; Which[# === "1", s === {}, # === "3", s === {7}, True, MemberQ[s, sc]]] &];
chk["labelling B: every thimble's correction delta_b includes the column of its own start level (T[3]: the C column, via R; T[1]: no correction)", okB];
ctrl["labelling A: the corrections of T[1'] and T[1''] are NOT on their own start columns (p5 resp. p1)",
  ! (MemberQ[Flatten[Position[Expand[CTA[[2]] - beta[[2]] u], _?(# =!= 0 &), {1}, Heads -> False]], 4] && MemberQ[Flatten[Position[Expand[CTA[[3]] - beta[[3]] u], _?(# =!= 0 &), {1}, Heads -> False]], 2])];
Print["  the extra columns: T[2'] also p5 (level 46), T[2''] also p1 (level 41): the level-46/41 point on the same arm of the diagram (E4^E5 - p5, E1^E2 - p1);"];
Print["  the strings of 2, 2', 2'' have the SAME level-46 vertices (5:0 -, 5:-1 -, 5:-1 +) and no level-41 vertex, so the extra columns are not read off the bend lists."];

section["D3  the corrections against the start exponent"];
sStart = Association[Table[lab -> Round[str[{20, lab}]["verts"][[1]]["expo"]], {lab, labels}]];
Print["  start q-exponents s_b (t = 20, rounded; identical at 10, 15): ", sStart, ";  deviation from the integers ",
  Max[Table[Abs[str[{t, lab}]["verts"][[1]]["expo"] - sStart[lab]], {t, {10, 15, 20}}, {lab, labels}]]];
predDelta[lab_, sShift_, swapA_] := Module[{b = First[First[Position[labels, lab]]], j, L, a, s, sc, d = ConstantArray[0, 7]},
   j = parseId[str[{20, lab}]["verts"][[1]]["id"]][[1]]; L = lev[[j]]; s = sStart[lab] + sShift;
   If[lab === "1", Return[d]];
   If[lab === "3", d[[7]] = 2 I q^s; Return[d]];
   a = aOfLevel[L]; If[swapA, a = 3 - a]; sc = colOfLevel[L];
   d[[sc]] = Expand[q^s (q^a - q^-a)];
   (* the second column of T[2'], T[2''] (same arm): the same expression (observed in C_target) *)
   If[lab === "2'", d[[4]] = d[[sc]]]; If[lab === "2''", d[[2]] = d[[sc]]];
   d];
chk["delta_b = q^{s_b} (q^a - q^-a) on the start column (a = 1 at levels 39, 40, 42; a = 2 at 41, 46), and on the arm partner column for 2', 2''; T[3]: R = 2 i q^{s_3}; T[1]: delta = 0 -- EXACTLY, all seven thimbles",
  AllTrue[labels, Expand[predDelta[#, 0, False] - delta[[First[First[Position[labels, #]]]]]] === ConstantArray[0, 7] &]];
ctrl["with s_b + 2 (the next lift of the start) the formula fails for every thimble with a correction", AllTrue[DeleteCases[labels, "1"], Expand[predDelta[#, 2, False] - delta[[First[First[Position[labels, #]]]]]] =!= ConstantArray[0, 7] &]];
ctrl["with a exchanged (a = 2 at 39, 40, 42; a = 1 at 41, 46) the formula fails for every thimble with a column correction", AllTrue[DeleteCases[labels, "1" | "3"], Expand[predDelta[#, 0, True] - delta[[First[First[Position[labels, #]]]]]] =!= ConstantArray[0, 7] &]];

section["D4  beta_b and the level-38 vertices"];
cVerts[lab_] := Select[str[{20, lab}]["verts"], #["level"] == 38 &];
Do[Module[{b = First[First[Position[labels, lab]]], cv = cVerts[lab], sm},
   sm = Total[q^Round[#["expo"]] & /@ cv];
   Print["  T[", lab, "]: level-38 vertices ", {#["id"], Round[#["expo"]], #["side"]} & /@ cv, ";  sum of q^e = ", sm, ";  beta = ", beta[[b]], ";  beta - sum = ", Expand[beta[[b]] - sm]]], {lab, labels}];
chk["(observation) beta_b equals the sum of q^e over the level-38 vertices of the string exactly for T[1] and T[3], and differs for the other five",
  Select[labels, Expand[beta[[First[First[Position[labels, #]]]]] - Total[q^Round[#["expo"]] & /@ cVerts[#]]] === 0 &] === {"1", "3"}];
Print["  the level-46 vertices: ", Table[lab -> ({#["id"], Round[#["expo"]], #["side"]} & /@ Select[str[{20, lab}]["verts"], #["level"] == 46 &]), {lab, labels}]];
Print["  the level-42 vertices: ", Table[lab -> ({#["id"], Round[#["expo"]], #["side"]} & /@ Select[str[{20, lab}]["verts"], #["level"] == 42 &]), {lab, labels}]];
(* the compact geometry table (t-independent combinatorial data, identical at t = 10, 15, 20) next to C_target *)
tableOut = Association[Table[lab -> Module[{a = str[{20, lab}], b = First[First[Position[labels, lab]]]},
      <|"Ctarget" -> CT[[b]], "beta" -> beta[[b]], "delta" -> delta[[b]], "k0" -> a["k0"], "endArg" -> Pi a["k0"],
        "vertices" -> ({#["id"], #["label"], #["level"], colsG[[parseId[#["id"]][[1]]]], Round[#["expo"]], #["side"]} & /@ a["verts"]),
        "crossings" -> Table[{e["dir"], {#["level"], #["label"], sigma[[#["j"]]] + 2 #["nBelow"], sigma[[#["j"]]] + 2 #["nBelow"] + 2, typeOf[lab, e["edge"], #["j"]]} & /@ e["cross"]}, {e, a["edges"]}],
        "plateau" -> ({#["vertex"], #["partner"], #["sideIn"], #["sideOut"]} & /@ a["partner"]), "winding20" -> a["winding"], "reRangeLevels20" -> a["reRangeLevels"], "startExpo" -> sStart[lab]|>],
     {lab, labels}]];
Global`pkgPut[<|"note" -> "per thimble (labels of R): C_target row (columns E1^E2, p1, E4^E5, p5, p6, W, R), C = beta u + delta; the string (t-independent data, identical at t = 10, 15, 20): vertices {id j:n, label of the critical value, level, column, q-exponent e = (Im - phi_col)/pi, side (+1 = obstacle on the left; 0 = start)}; crossings per edge {direction (+1 outward = increasing |Lambda|), {level, label, e_low, e_high (the q-exponents of the two lifts passed between), type of the crossing in the limit: regular, 1/t (degenerate, resolved at order 1/t) or all orders (degenerate to all orders in 1/t)}}; plateau {vertex, partner, side w.r.t. incoming edge, outgoing edge}; winding (turns of arg Lambda from start to far end) and Re-range (in levels) at t = 20; end direction arg Lambda -> pi k0",
   "table" -> tableOut|>, dataDir <> "/e6lr-geometry-table.m"];
Print["  wrote ", dataDir <> "/e6lr-geometry-table.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
