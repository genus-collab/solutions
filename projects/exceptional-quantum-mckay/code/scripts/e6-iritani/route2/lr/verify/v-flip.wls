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
(* v-flip.wls (agent verify, 29 Sep 2026): OUT-OF-SAMPLE predictions of the corner rules for thimble paths in NON-canonical classes: the canonical
   string of a label with ONE bend passed on the other side (same vertices, same crossings; the side of that vertex flipped).  The rules were only
   ever compared with the seven canonical strings; a numerical integral along the flipped path (v-hthim.wls with flip > 0) is a new test.
   The start (and hence the half at the start) is the canonical one, eps = +1.  Output: data/v-flip.m = <|label -> <|flip, row (Laurent units, as C),
   Aend, events|>|>.  Also prints the difference from the canonical row (must be a Picard-Lefschetz multiple of the flipped obstacle's thimble). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/verify/v-rules-lib.wl"];
myDir = scr <> "/route2/lr/verify";
laurent = {kA1 -> q^2 - 1, kA1in -> 1 + q^2, kA2 -> q^2 - q^-2, kA2in -> q^2 + 1 + q^-2, pA1L -> -2, pA2[1] -> -(1 + q^2), pA2[2] -> q^2, pA2[3] -> 1, kCp -> 1, kCm -> 1};
rowOfAcc[acc_] := Module[{a = acc /. laurent}, Expand[Join[Table[a[levelOfCol[c]], {c, colOrder}], {-(a["Cp"] + a["Cm"]), 2 I a["Cm"]}]]];
tab0 = tab;
out = <||>;
Do[Module[{lab = fl[[1]], k = fl[[2]], rec, vv, r0, r1},
   tab = tab0; r0 = runString[lab, 1];
   rec = tab0[lab]; vv = rec["vertices"]; vv[[k + 1, 6]] = -vv[[k + 1, 6]]; rec["vertices"] = vv; tab[lab] = rec;
   If[tab[lab]["vertices"] === tab0[lab]["vertices"], Print["  ERROR: the flip did not change the table"]; Exit[1]];
   r1 = runString[lab, 1]; tab = tab0;
   If[! AssociationQ[r1], Print["  ", lab, " flip ", k, ": the rules could not process the flipped string: ", r1]; Continue[]];
   Print["  T[", lab, "] with bend ", k, " (vertex ", tab0[lab]["vertices"][[k + 1, 1]], ") flipped:"];
   Print["     canonical row  ", InputForm[rowOfAcc[r0["acc"]]], ", A_end = ", r0["Aend"]];
   Print["     flipped row    ", InputForm[rowOfAcc[r1["acc"]]], ", A_end = ", r1["Aend"], ", final root ", r1["gEnd"]];
   Print["     difference     ", InputForm[Factor /@ (rowOfAcc[r1["acc"]] - rowOfAcc[r0["acc"]])]];
   out[lab <> "-flip" <> ToString[k]] = <|"label" -> lab, "flip" -> k, "row" -> rowOfAcc[r1["acc"]], "rowCanonical" -> rowOfAcc[r0["acc"]], "Aend" -> r1["Aend"],
      "acc" -> r1["acc"], "events" -> r1["events"]|>],
  {fl, Flatten[Table[If[tab0[l]["vertices"][[k + 1, 3]] =!= 38, {{l, k}}, {}], {l, labels}, {k, Length[tab0[l]["vertices"]] - 1}], 2]}];
Print["  flips (arm-level bends) that change the row: ", Select[Keys[out], out[#]["row"] =!= out[#]["rowCanonical"] &]];
Global`pkgPut[out, myDir <> "/data/v-flip.m"];
Print["wrote data/v-flip.m"];
