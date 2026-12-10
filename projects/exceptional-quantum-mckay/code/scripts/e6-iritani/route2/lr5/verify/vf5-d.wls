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
(* vf5-d.wls -- agent verify5, 29 Sep 2026.  Non-vacuity of vf5-b (P1): the reported inconsistency "0" at precision 50 could be a significance-arithmetic
   zero.  Here: (1) the recursion in EXACT arithmetic at h1 = -1/50 - i through degree 4, all 7 solutions: every one of the 21 pair equations must hold
   exactly (inconsistency exactly 0); control: qsign = -1 is inconsistent exactly (nonzero).  (2) At precision 50, degree 10: the tracked precision of the
   highest-degree coefficients, and the inconsistency computed as an explicit number with its accuracy. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
Global`pkgGet[Global`pkgSP <> "/route2/lr5/verify/vf5-lib.wl"];
Print["vf5-d.wls  ", DateString[]];
h1 = -1/50 - I;
(* exact: residuals of all 21 pair equations for each b, as exact numbers *)
exactRes[lam_, A0_, B0_, nMax_, qsign_] := Module[{z = 2/h1, A = <||>, B = <||>, bad = 0, w, Lv, Dv, rA, rB, k, bp, m, Ab, Bb},
   A[Table[0, {6}]] = A0; B[Table[0, {6}]] = B0;
   Do[If[b . dd > 0,
     w = lam/z - b;
     Lv = z Table[pr[simple[[p[[1]]]], w] pr[simple[[p[[2]]]], w], {p, pairs}] + 24 Cpair/z - Sum[Kp[be] pr[be, w], {be, posRoots}];
     Dv = z (Table[pr[simple[[p[[1]]]], w], {p, pairs}] C3pairA + Table[pr[simple[[p[[2]]]], w], {p, pairs}] C3pairB) - Kbeta3;
     rA = Table[0, {21}]; rB = Table[0, {21}];
     Do[m = 1; bp = b - g; While[Min[bp] >= 0,
        rA += 2 qsign Kp[g] (pr[g, lam/z - bp] A[bp] + pr[g, simple[[3]]] B[bp]); rB += 2 qsign Kp[g] pr[g, lam/z - bp] B[bp]; m++; bp = b - m g], {g, posRoots}];
     k = First[Ordering[-Abs[N[Lv]], 1]];
     Bb = Simplify[rB[[k]]/Lv[[k]]]; Ab = Simplify[(rA[[k]] - Dv[[k]] Bb)/Lv[[k]]];
     If[Union[Simplify[Join[Lv Ab + Dv Bb - rA, Lv Bb - rB]]] =!= {0}, bad++];
     A[b] = Ab; B[b] = Bb], {b, bList[nMax]}];
   {bad, Length[bList[nMax]]}];
ex = Join[Table[exactRes[lamP[[k]], 2/h1, 0, 4, 1], {k, 5}], {exactRes[lamC, 2/h1, 0, 4, 1], exactRes[lamC, 0, -1, 4, 1]}];
Print["  exact, degree <= 4: {multi-indices with an inconsistent pair equation, total} per solution: ", ex, "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"];
chk["exact arithmetic: all 21 pair equations hold exactly for every multi-index of degree <= 4, all 7 solutions", AllTrue[ex, #[[1]] == 0 &]];
exN = exactRes[lamP[[2]], 2/h1, 0, 2, -1];
Print["  exact, opposite quantum sign, p1, degree <= 2: ", exN];
ctrl["exact arithmetic with the opposite quantum sign: some pair equation fails", exN[[1]] > 0];
(* precision diagnostics at 50 digits, degree 10 *)
s = solveType[lamP[[4]], 2/h1, 0, h1, 10, 50];
top = Select[Keys[s["A"]], # . dd == 10 &];
Print["  precision 50, degree 10, p5 solution: min tracked precision of the degree-10 coefficients = ", Min[Precision /@ (s["A"] /@ top)], "; incons (as stored) = ", s["incons"],
  " with accuracy ", Accuracy[s["incons"]]];
chk["the stored inconsistency at precision 50 is resolved to at least 30 digits (accuracy >= 30) or is a genuine nonzero below 1e-30", Accuracy[s["incons"]] >= 30 || (s["incons"] > 0 && s["incons"] <= 10^-30)];
Print[""]; Print["SUMMARY: ", nPass, " passed, ", nFail, " failed; controls ", nCtrlSeen, " of ", nCtrl, " detected; ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Exit[If[nFail == 0, 0, 1]];
