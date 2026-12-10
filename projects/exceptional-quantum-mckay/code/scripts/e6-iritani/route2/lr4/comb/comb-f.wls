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
(* comb-f.wls -- agent comb: print the MARGIN TABLE (text) from data/comb-a.m and data/comb-c.m, and store it as data/comb-table.m.
   Per condition: kind, class, string, edge/bend/pair, obstacle, leading form, order (of the distance or of the margin), certified sign,
   certified lower bound of the bracket at the certification time tstar, valid for all later t.  No new computation; a pure extraction. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/comb/comb-lib.wl"];
cc = Global`pkgGet[combDir <> "/data/comb-c.m"]; ca = Global`pkgGet[combDir <> "/data/comb-a.m"];
tS = cc["tStar"]; rows = cc["rows"];
Print["t* = ", tS, ";  conditions: ", Length[rows]];
orderOf[x_] := Switch[x["class"],
   "far-behind" | "far-beyond", "distance ~ t (level outside the edge)",
   "same-level", "distance = 2 pi |n| (another lift on an end level); c ~ t",
   "regular", "distance -> |Vinf| pi (bounded below); c ~ t",
   "1/t", "distance ~ kappa/t",
   "plateau", "distance ~ 4 e^{-t/2} |sin| (exp. small, sign fixed at leading order)",
   "all orders", "distance ~ 0.7529 e^{-t} (exp. small, sign fixed at order e^{-t})",
   "~t", "T ~ t", "bounded", If[x["kind"] === "B2", "T = const != 0", "m -> const != 0 (mod 2 pi)"],
   "exp-small", "m exponentially small, sign fixed", _, "?"];
tab = Map[<|"kind" -> #["kind"], "class" -> #["class"], "string" -> Lookup[#, "string", None], "where" -> Which[KeyExistsQ[#, "edge"], "edge " <> ToString[#["edge"]] <> " " <> idS[#["A"]] <> "->" <> idS[#["B"]],
       KeyExistsQ[#, "bend"], "bend " <> ToString[#["bend"]] <> " at " <> idS[#["at"]], True, "pair " <> StringRiffle[labs[[#["pair"]]], ","]],
     "obstacle" -> If[KeyExistsQ[#, "O"], idS[#["O"]], None], "lead" -> #["lead"], "order" -> orderOf[#], "sign" -> #["sgn"], "lb" -> #["lb"]|> &, rows];
Print[""]; Print["=== counts by class (min certified lower bound of the bracket at t*)"];
Do[Module[{sel = Select[tab, {#["kind"], #["class"]} === kc &]}, Print["  ", StringPadRight[StringRiffle[kc, " "], 16], StringPadLeft[ToString[Length[sel]], 5], "   min lb ", e3[Min[sel[[All, "lb"]]]], "   ", sel[[1, "order"]]]],
  {kc, Union[{#["kind"], #["class"]} & /@ tab]}];
pr1[x_] := Print["  ", StringPadRight[ToString[x["string"]], 5], StringPadRight[x["where"], 22], StringPadRight[ToString[x["obstacle"]], 7], " sign ", StringPadLeft[ToString[x["sign"]], 2],
   "  lb ", StringPadRight[e3[x["lb"]], 9], "  ", x["lead"]];
Print[""]; Print["=== the 20 crossings of order 1/t (c = pi C0 exactly at leading order; sign = side of the obstacle w.r.t. the directed edge, +1 = left)"]; Scan[pr1, Select[tab, #["class"] === "1/t" &]];
Print[""]; Print["=== the crossing degenerate to all orders in 1/t"]; Scan[pr1, Select[tab, #["class"] === "all orders" &]];
Print[""]; Print["=== the 32 plateau partners"]; Scan[pr1, Select[tab, #["class"] === "plateau" &]];
Print[""]; Print["=== same argument (21 pairs)"]; Scan[Print["  ", StringPadRight[#["where"], 14], StringPadRight[#["class"], 10], " sign ", StringPadLeft[ToString[#["sign"]], 2], "  lb ", StringPadRight[e3[#["lb"]], 9], "  ", #["lead"]] &, Select[tab, #["kind"] === "A" &]];
Print[""]; Print["=== turns (non-hairpin bends; the 3 hairpins 5:-1 -> 4:1 -> 5:-1 of 2, 2', 2'' are structural)"]; Scan[Print["  ", StringPadRight[#["string"], 5], StringPadRight[#["where"], 14], StringPadRight[#["class"], 8], " sign ", StringPadLeft[ToString[#["sign"]], 2], "  lb ", StringPadRight[e3[#["lb"]], 9], "  ", #["lead"]] &, Select[tab, #["kind"] === "B2" &]];
Global`pkgPut[<|"note" -> "agent comb: the margin table (all conditions, certified for t >= tStar)", "tStar" -> tS, "table" -> tab|>, combDir <> "/data/comb-table.m"];
Print["wrote data/comb-table.m"];
