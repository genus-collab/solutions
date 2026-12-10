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
(* g5-c.wls -- agent global5 (item 5), 29 Sep 2026.  POST HOC follow-up of g5-b section 2 (written AFTER g5-b run 1, whose pre-registered check
   "every column fits K + K' e^{-t} + K'' e^{-2t} on [10, 20] to 1e-6" FAILED in the p6 column only, residual 4.5e-2).  Nothing here replaces that
   check; this script diagnoses it.  (Run 1 of this script used a noise model built on the samples' crossDev field, which exists only for a few
   samples; it produced meaningless signal-to-noise numbers and is superseded: logs/g5-c-run1-noisemodel.log.)
   1. The local order of each column's a posteriori correction: n_c(window) = -slope of log|delta_c(t)| on sliding windows of width 4 in [4, 20].
      Post hoc geometric reading (formulated after run 1 of g5-b had shown E4^E5 ~ e^{-2t}, p5 ~ e^{-3t}): the first instanton class at the fixed
      point p is the exceptional curve through p of smallest degree <beta, d>, d = (1,1,1,2,3,4):
        E1^E2 (on E1, E2) 1, p1 (on E1) 1, E4^E5 (on E4, E5) 2, p5 (on E5) 3, p6 (on E6) 4, C (= E3) 1.
      A column whose correction has fallen to the data noise shows a local order drifting away from a constant.
   2. The fit e^{n_c t} delta_c = K + K' e^{-t} + K'' e^{-2t} on [6, 12] (all columns resolved there on the evidence of 1). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr5/global5/g5-lib.wl"];
Print["g5-c.wls  ", DateString[], "  (POST HOC)"];
prec = 50; h1 = -1/50 - I;
rp = Global`pkgGet[scr <> "/route2/prod/main-results/data/e6-ray-periods.m"]; perRay = "perRay" /. rp;
tAll = Sort[Intersection @@ Table[#["t"] & /@ ("samples" /. perRay[[k + 1]]), {k, 0, 6}]];
tGrid = Select[tAll, # >= 4 &];
Rnum = N[Rsym /. q -> Exp[I Pi h1], 60];
samp[k_, tv_] := SelectFirst["samples" /. perRay[[k + 1]], #["t"] == tv &];
Tclus = Association[Table[tv -> LinearSolve[Rnum, Table[samp[k, tv]["period"], {k, 0, 6}]], {tv, tGrid}]];
coef1 = Table[coefM[ML[[b]], c, h1, prec], {b, 7}, {c, 7}];
Jt1 = Association[Table[tv -> Table[Jf[c, h1, tv, prec], {c, 7}], {tv, tGrid}]];
rem[tv_] := Tclus[tv] - coef1 . Jt1[tv];
sysA[tv_] := Module[{J = Jt1[tv]}, Table[Join[Table[coef1[[b, c]] J[[c]], {c, 5}], {coef1[[b, 6]] J[[6]] + coef1[[b, 7]] J[[7]], coef1[[b, 7]] J[[6]]}], {b, 7}]];
delta = Association[Table[tv -> LinearSolve[sysA[tv], rem[tv]], {tv, tGrid}]];
names7 = {"E1^E2", "p1", "E4^E5", "p5", "p6", "delta_C", "delta'_C"};
geo = {1, 1, 2, 3, 4, 1, 1};
Print["  precision of the period values: ", Union[Round[Flatten[Table[Precision[samp[k, tv]["period"]], {k, 0, 6}, {tv, tGrid}]]]],
  ";  |delta_c(t)| at t = 4, 8, 12, 16, 20:"];
Do[Print["    ", StringPadRight[names7[[k]], 9], Table[e2[delta[tv][[k]]], {tv, {4, 8, 12, 16, 20}}]], {k, 7}];

section["1. local order of each correction on sliding windows [t0, t0 + 4]"];
wins = Table[{t0, t0 + 4}, {t0, 4, 16, 2}];
locOrd[k_, {a_, b_}] := Module[{w = Select[tGrid, a <= # <= b &]},
   -LeastSquares[N[Table[{1, tv}, {tv, w}]], N[Table[Log[Abs[delta[tv][[k]]]], {tv, w}]]][[2]]];
ordTab = Table[locOrd[k, w], {k, 7}, {w, wins}];
Print["  windows: ", wins];
Do[Print["  ", StringPadRight[names7[[k]], 9], " local order: ", f3 /@ ordTab[[k]], "   (geometric reading ", geo[[k]], ")"], {k, 7}];
chk["POST HOC: on the window [6, 10] every column's local order is within 0.1 of the geometric reading (1, 1, 2, 3, 4, 1, 1)",
  And @@ Table[Abs[ordTab[[k, 2]] - geo[[k]]] < 1/10, {k, 7}]];
(* where does each column leave its order (first window with |n - geo| > 0.1) *)
Do[Module[{bad = Select[Range[Length[wins]], Abs[ordTab[[k, #]] - geo[[k]]] > 1/10 &]},
   Print["  ", StringPadRight[names7[[k]], 9], " first window off the order by > 0.1: ", If[bad === {}, "none", wins[[First[bad]]]]]], {k, 7}];

section["2. e^{n t} delta = K + K' e^{-t} + K'' e^{-2t} on [6, 12]"];
w612 = Select[tGrid, 6 <= # <= 12 &];
fits = Table[Module[{y = Table[Exp[geo[[k]] tv] delta[tv][[k]], {tv, w612}], A, sol, r},
    A = N[Table[{1, Exp[-tv], Exp[-2 tv]}, {tv, w612}], prec]; sol = LeastSquares[A, y]; r = Max[Abs[A . sol - y]]/Max[Abs[y]];
    <|"K" -> sol[[1]], "K1" -> sol[[2]], "res" -> r|>], {k, 7}];
Do[Print["  ", StringPadRight[names7[[k]], 9], ": K = ", ToString[N[fits[[k]]["K"], 8], InputForm], ", K' = ", ToString[N[fits[[k]]["K1"], 5], InputForm],
   ";  residual / max = ", e2[fits[[k]]["res"]]], {k, 7}];
chk["POST HOC: on [6, 12] every column correction is e^{-n_c t}(K + K' e^{-t} + K'' e^{-2t}) to 1e-6 (n_c the geometric reading)",
  Max[#["res"] & /@ fits] <= 10^-6];
Global`pkgPut[<|"windows" -> wins, "localOrder" -> ordTab, "geo" -> geo, "fits" -> fits|>, g5Dir <> "/data/g5-c.m"];
summaryExit[];
