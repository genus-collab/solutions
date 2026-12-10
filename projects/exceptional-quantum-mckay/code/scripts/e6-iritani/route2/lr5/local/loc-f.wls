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
(* loc-f.wls -- agent local, step F: the "actual <= bound" verdicts of loc-c RE-CHECKED AT FULL PRECISION.
   loc-c compared ratios rounded to 10 digits; several ratios lie within 1e-9 .. 1e-17 of 1 (the bounds are sharp to leading order), where a
   10-digit comparison cannot distinguish 1 - 1e-17 from 1 + 1e-17.  Here, for every resolved sample (tracked precision >= 6), the relative
   margin m = (bound - actual)/bound is computed from the stored full-precision numbers (actual: tracked precision; bound: 40 digits) and
   must be POSITIVE and RESOLVED: m > 10^-(precision of actual) + 10^-38.  Reported: the smallest margin per (t, corner, quantity). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr5/local/loc-lib.wl"];
Print["loc-f.wls   ", DateString[]];
mins = <||>;
Do[Module[{d = Global`pkgGet[locDir <> "/data/loc-c-t" <> ToString[t] <> ".m"]},
   Do[Module[{keys = Select[Union[Flatten[Keys /@ d["res"][p]]], ! StringStartsQ[#, "ctl"] &]},
      Do[Module[{vals = If[k === "U", Flatten[Lookup[#, k, Nothing] & /@ d["res"][p], 1], Lookup[#, k, Nothing] & /@ d["res"][p]], resv, marg, ok, unres},
         resv = Select[vals, #[[3]] >= 6 && #[[2]] =!= Infinity &];
         marg = Table[Module[{a = r[[1]], b = SetPrecision[r[[2]], 40]}, {(b - a)/b, If[r[[3]] === Infinity, 10^-38, 10^-r[[3]] + 10^-38]}], {r, resv}];
         ok = AllTrue[marg, #[[1]] > #[[2]] &];
         unres = Count[marg, _?(Abs[#[[1]]] <= #[[2]] &)];
         mins[{t, p, k}] = <|"minMargin" -> N[Min[marg[[All, 1]]], 5], "n" -> Length[marg], "unresolvedMargins" -> unres, "ok" -> ok|>;
         If[! ok, Print["  t = ", t, " ", p, " ", k, ": ", Count[marg, _?(#[[1]] <= #[[2]] &)], " samples with margin not positive-and-resolved; min margin ", N[Min[marg[[All, 1]]], 5]]]],
        {k, keys}]], {p, Keys[d["res"]]}]], {t, {8, 10, 15, 20}}];
Do[Print["  t = ", t, ":  smallest relative margins (bound - actual)/bound:  ",
   StringRiffle[Table[p <> " " <> k <> " " <> sfE[mins[{t, p, k}]["minMargin"]],
     {p, {"p6", "E12", "E45", "p1", "p5", "C"}}, {k, Select[{"TH", "U", "W", "PHI", "Delta", "L", "Lp", "Dp"}, KeyExistsQ[mins, {t, p, #}] &]}] // Flatten, ", "]], {t, {8, 10, 15, 20}}];
chk["F: at every resolved sample of loc-c (all t, corners, quantities) actual < bound with a positive margin larger than the numerical uncertainty",
  AllTrue[Values[mins], #["ok"] &]];
Print["  total samples re-checked: ", Total[Values[mins][[All, "n"]]]];
Global`pkgPut[mins, locDir <> "/data/loc-f-margins.m"];
summaryExit[];
