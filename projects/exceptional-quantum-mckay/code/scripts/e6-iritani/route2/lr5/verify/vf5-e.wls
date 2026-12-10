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
(* vf5-e.wls -- agent verify5, 29 Sep 2026.  Follow-up of the vf5-d FAIL: at precision 50 the tracked precision of the degree-10 coefficients of the p5
   solution is 0.  Is the loss real or an artefact of significance arithmetic?  Compare the ACTUAL values at precisions 50, 100, 200 (degree <= 10, all 7
   solutions): the largest relative difference of the coefficients between precision 50 and 200 (and 100 and 200), degree by degree; and the tracked precisions.
   Also: the inconsistency at precision 200 (tracked accuracy printed).  Informative diagnostics; one pre-registered check: at precision 200 the degree-10
   inconsistency is resolved (accuracy >= 30) and <= 1e-30. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
Global`pkgGet[Global`pkgSP <> "/route2/lr5/verify/vf5-lib.wl"];
Print["vf5-e.wls  ", DateString[]];
h1 = -1/50 - I; nM = 10;
s50 = solveAll[h1, nM, 50]; Print["  prec 50 done [", Round[AbsoluteTime[] - T0], " s]"];
s100 = solveAll[h1, nM, 100]; Print["  prec 100 done [", Round[AbsoluteTime[] - T0], " s]"];
s200 = solveAll[h1, nM, 200]; Print["  prec 200 done [", Round[AbsoluteTime[] - T0], " s]"];
names = {"E1^E2", "p1", "E4^E5", "p5", "p6", "1_C", "omega"};
Do[Module[{ks = Keys[s200[[c]]["A"]]},
   Print["  ", names[[c]], ": max |coef| per degree 0..10: ", Table[e2s[Max[Abs[N[Join[s200[[c]]["A"] /@ Select[ks, # . dd == n &], s200[[c]]["B"] /@ Select[ks, # . dd == n &]]]]]], {n, 0, nM}]];
   Print["     rel. diff prec 50 vs 200 per degree: ", Table[Module[{sel = Select[ks, # . dd == n &], d},
       d = Max[Table[Abs[N[s50[[c]]["A"][b] - s200[[c]]["A"][b], 30]] + Abs[N[s50[[c]]["B"][b] - s200[[c]]["B"][b], 30]], {b, sel}]]/
         Max[10^-300, Max[Abs[N[Join[s200[[c]]["A"] /@ sel, s200[[c]]["B"] /@ sel]]]]]; e2s[d]], {n, 1, nM}]];
   Print["     rel. diff prec 100 vs 200 at degree 10: ", e2s[Module[{sel = Select[ks, # . dd == nM &]},
       Max[Table[Abs[N[s100[[c]]["A"][b] - s200[[c]]["A"][b], 30]] + Abs[N[s100[[c]]["B"][b] - s200[[c]]["B"][b], 30]], {b, sel}]]/Max[Abs[N[Join[s200[[c]]["A"] /@ sel, s200[[c]]["B"] /@ sel]]]]]],
    ";  tracked precision at degree 10: prec50 ", Min[Precision /@ (s50[[c]]["A"] /@ Select[ks, # . dd == nM &])], ", prec200 ", Min[Precision /@ (s200[[c]]["A"] /@ Select[ks, # . dd == nM &])],
    ";  incons prec200 = ", s200[[c]]["incons"], " (accuracy ", Accuracy[s200[[c]]["incons"]], ")"]], {c, 7}];
ok = AllTrue[s200, (Accuracy[#["incons"]] >= 30 && #["incons"] <= 10^-30) &];
Print[If[ok, "PASS  ", "FAIL  "], "at precision 200 the degree <= 10 recursion is consistent over all 21 pairs to 1e-30 with the inconsistency resolved (accuracy >= 30), all 7 solutions"];
Print["SUMMARY: ", If[ok, "1 passed, 0 failed", "0 passed, 1 failed"], "; ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Exit[If[ok, 0, 1]];
