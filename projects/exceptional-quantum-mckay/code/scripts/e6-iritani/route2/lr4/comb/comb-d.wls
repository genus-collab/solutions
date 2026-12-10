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
(* comb-d.wls -- agent comb, item 4, part (3): the crossing degenerate to all orders in 1/t (T[2''], edge 1 = 2:1 -> 1:0, level 40, near 3:1),
   EXACTLY, with the item-3 rules, in BOTH implementations (agent global's global-lib.wl, deriveRow; agent verify's v-rules-lib.wl, runString,
   which keeps the local integrals as formal symbols).  Three strings are compared with the tabulated one (edge 1 passes BELOW 3:1, gap 3):
     ABOVE  the edge passes above 3:1 (crossing between the lifts e = 7 and 9, gap 4): the OTHER homotopy class (global-a's sensitivity test);
     BEND+  3:1 inserted as a bend with side +1 (obstacle on the left): the taut string of the SAME class after an insert event at 3:1
            (what a sign change of the margin would produce: 3:1 crossing the edge from above);
     BEND-  3:1 inserted as a bend with side -1 (the other class, as a bend).
   The mechanism is printed: the transported root gamma at the level-40 crossing of edge 1 and <gamma, alpha_4> (A1 passage value
   -<gamma, alpha_4> q^{2n}, frame change s_4 for odd n).  Controls: moving a level-42 (1/t) crossing of T[2''] to the other side changes the
   row (so the comparison is not vacuous); the anchor row equals C_target.  Writes data/comb-d.m. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/comb/comb-lib.wl"];
Print["comb-d.wls  ", DateString[], "  ", $Version];
Global`pkgGet[scrDir <> "/route2/lr/global/global-lib.wl"];
gtD = Global`pkgGet[scrDir <> "/route2/lr/target/data/e6lr-geometry-table.m"]; tabD = gtD["table"];
tgD = Global`pkgGet[scrDir <> "/route2/lr/target/data/e6lr-target.m"]; CT = tgD["Ctarget"]; labR = tgD["labels"];
lab = "2''";
dict = Association[Table[l -> <|"eps" -> 1, "N" -> Module[{v = tabD[l]["vertices"][[1]], jn}, jn = ToExpression[StringSplit[v[[1]], ":"]]; jn[[2]] + obsN[[jn[[1]]]]]|>, {l, labR}]];
rec0 = tabD[lab];
Print["  T[2''] vertices ", rec0["vertices"][[All, {1, 6}]], ";  edge 1 crossings ", rec0["crossings"][[1]]];
chk["the tabulated edge 1 of T[2''] crosses level 40 between the lifts e = 5 and 7 (below 3:1, e = 7) and is marked 'all orders'",
  rec0["crossings"][[1, 2, 1]] === {40, "2'", 5, 7, "all orders"}];
(* the variants *)
variant["ABOVE"] := Module[{r = rec0}, r["crossings"] = ReplacePart[r["crossings"], {1, 2, 1} -> {40, "2'", 7, 9, "moved"}]; r];
variantBend[side_] := Module[{r = rec0, v = rec0["vertices"], cr = rec0["crossings"]},
   r["vertices"] = Insert[v, {"3:1", "2'", 40, "E4^E5", 7, side}, 2];
   r["crossings"] = Join[{{1, {}}, {1, Rest[cr[[1, 2]]]}}, Rest[cr]];
   r];
variant["BEND+"] := variantBend[1]; variant["BEND-"] := variantBend[-1];
tabWith[r_] := Module[{t = tabD}, t[lab] = r; t];

section["agent global's rules (global-lib.wl deriveRow)"];
d0 = deriveRow[lab, tabD, dict];
chk["anchor: the tabulated string gives the C_target row of T[2''] exactly", Expand[d0["row"] - CT[[Position[labR, lab][[1, 1]]]]] === Table[0, 7]];
Print["  row(tabulated) = ", d0["row"]];
(* the mechanism: the root transported to the level-40 crossing of edge 1 *)
g1 = d0["edgeStart"][[1]];
Print["  root at the start of edge 1: gamma = ", g1, ",  <gamma, alpha_4> = ", pr[g1, al[4]], ",  <gamma, alpha_6> = ", pr[g1, al[6]], ",  <gamma, alpha_1>, <gamma, alpha_2> = ", {pr[g1, al[1]], pr[g1, al[2]]}];
chk["mechanism: the transported root at the level-40 crossing is orthogonal to alpha_4 (A1 passage value -<gamma,alpha_4> q^(2n) = 0 in EVERY gap, s_4 gamma = gamma)",
  pr[g1, al[4]] == 0 && refl[al[4]][g1] === g1];
rowsG = Association[Table[v -> Module[{d = deriveRow[lab, tabWith[variant[v]], dict]}, If[AssociationQ[d], d["row"], d]], {v, {"ABOVE", "BEND+", "BEND-"}}]];
Do[Print["  ", StringPadRight[v, 6], ": row = ", rowsG[v]], {v, Keys[rowsG]}];
chk["global-lib: ABOVE (the other class: the edge above 3:1) gives EXACTLY the same row", ListQ[rowsG["ABOVE"]] && Expand[rowsG["ABOVE"] - d0["row"]] === Table[0, 7]];
chk["global-lib: BEND+ (the same class after an insert event at 3:1) gives EXACTLY the same row", ListQ[rowsG["BEND+"]] && Expand[rowsG["BEND+"] - d0["row"]] === Table[0, 7]];
chk["global-lib: BEND- gives EXACTLY the same row", ListQ[rowsG["BEND-"]] && Expand[rowsG["BEND-"] - d0["row"]] === Table[0, 7]];
(* the tail normalisation is unchanged too *)
chk["global-lib: the final transported root (tail coefficient A = alpha_3-coefficient/6) is the same in all variants",
  AllTrue[{"ABOVE", "BEND+", "BEND-"}, deriveRow[lab, tabWith[variant[#]], dict]["gammaEnd"] === d0["gammaEnd"] &]];
(* control: the level-42 crossings of T[2''] (1/t) moved to the other side *)
ctrlRows = Table[Module[{cr = rec0["crossings"], hits = {}},
    Do[Do[If[cr[[i, 2, j, 1]] == 42, AppendTo[hits, {i, j}]], {j, Length[cr[[i, 2]]]}], {i, Length[cr]}];
    Table[Module[{r = rec0, d}, r["crossings"] = ReplacePart[cr, {h[[1]], 2, h[[2]]} -> Join[cr[[h[[1]], 2, h[[2]], 1 ;; 2]] , cr[[h[[1]], 2, h[[2]], 3 ;; 4]] + 2, {"moved"}]];
       d = deriveRow[lab, tabWith[r], dict];
       {h, cr[[h[[1]], 2, h[[2]], 5]], If[AssociationQ[d], Expand[d["row"] - d0["row"]] =!= Table[0, 7], "error"]}], {h, hits}]], {1}][[1]];
Print["  level-42 crossings of T[2''] moved one gap up: {edge, index}, type, row changed: ", ctrlRows];
ctrl["moving a level-42 crossing of T[2''] to the other side changes the row (the comparison can fail)", MemberQ[ctrlRows[[All, 3]], True]];

section["agent verify's independent rules (v-rules-lib.wl runString, formal local integrals)"];
Global`pkgGet[scrDir <> "/route2/lr/verify/v-rules-lib.wl"];      (* sets tab from the same geometry table *)
tabSave = tab;
r0 = runString[lab, 1];
chk["v-rules: the tabulated string runs (formal sums per level)", AssociationQ[r0]];
rowsV = Association[Table[v -> Module[{rr}, tab = tabWith[variant[v]]; rr = runString[lab, 1]; tab = tabSave; If[AssociationQ[rr], rr["acc"], rr]], {v, {"ABOVE", "BEND+", "BEND-"}}]];
Do[chk["v-rules: " <> v <> " gives EXACTLY the same formal sums at every level (39, 40, 41, 42, 46, K_C+, K_C-) as the tabulated string",
   AssociationQ[rowsV[v]] && AllTrue[Keys[r0["acc"]], Expand[rowsV[v][#] - r0["acc"][#]] === 0 &]], {v, {"ABOVE", "BEND+", "BEND-"}}];
Print["  formal sums of the tabulated string: ", r0["acc"]];
Module[{ev = Select[r0["events"], #[[2]] == 40 &]}, Print["  v-rules level-40 events of the tabulated string (tag, level, gap, dir, root before, value, root after): ", ev];
  (* RUN 1 required value 0 for EVERY level-40 event of T[2''] (7 crossings of level 40): over-broad, the other six are ordinary crossings
     with nonzero values; the statement concerns the FIRST event (edge 1, the all-orders crossing) *)
  chk["v-rules: the level-40 event of edge 1 of T[2''] (the all-orders crossing, gap 3) has value 0 and leaves the root unchanged",
   ev[[1, 1]] === "cross(all orders)" && Expand[ev[[1, 6]]] === 0 && ev[[1, 5]] === ev[[1, 7]]]];
(* control: the same level-42 move in v-rules *)
Module[{h = First[Select[ctrlRows, #[[3]] === True &]][[1]], r = rec0, cr = rec0["crossings"], rr, changed},
  r["crossings"] = ReplacePart[cr, {h[[1]], 2, h[[2]]} -> Join[cr[[h[[1]], 2, h[[2]], 1 ;; 2]], cr[[h[[1]], 2, h[[2]], 3 ;; 4]] + 2, {"moved"}]];
  tab = tabWith[r]; rr = runString[lab, 1]; tab = tabSave;
  changed = AssociationQ[rr] && AnyTrue[Keys[r0["acc"]], Expand[rr["acc"][#] - r0["acc"][#]] =!= 0 &];
  ctrl["v-rules: the same level-42 move changes the formal sums", changed]];

Global`pkgPut[<|"note" -> "agent comb, comb-d: the all-orders crossing of T[2''] (edge 1, level 40, 3:1) with both rule implementations: rows/formal sums for the tabulated string and the variants ABOVE (other class), BEND+ (same class, 3:1 inserted as a bend with side +1), BEND- (3:1 as a bend with side -1).",
   "rowTab" -> d0["row"], "rowsGlobal" -> rowsG, "rootAtCrossing" -> g1, "pairingAlpha4" -> pr[g1, al[4]], "formalTab" -> r0["acc"], "formalVariants" -> rowsV, "controlMoves" -> ctrlRows|>,
  combDir <> "/data/comb-d.m"];
Print["  wrote data/comb-d.m"];
summaryExit[];
