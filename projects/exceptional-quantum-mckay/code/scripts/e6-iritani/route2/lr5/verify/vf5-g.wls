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
(* vf5-g.wls -- agent verify5, 29 Sep 2026.  POST HOC (written after the vf5-f FAIL of (F3)).  Diagnosis of the FAIL: the relative pair inconsistency
   was measured against the local scale max(|rA|, |rB|, |L A_b|), which is itself at the rounding level for multi-indices whose coefficients vanish
   identically (e.g. E4^E5 has no degree-1 term), so the ratio is O(1) noise there.  Two measurements:
   (1) the same recursion in EXACT arithmetic through degree 8 for all 7 solutions (and degree 10 for the p5 solution, time permitting): number of pair
       equations that fail exactly (the criterion of (F1), extended to higher degree);
   (2) fixed precision 100 through degree 10: the absolute pair inconsistency divided by the GLOBAL scale of the solution (max over all multi-indices). *)
$HistoryLength = 0; T0 = AbsoluteTime[];
Global`pkgGet[Global`pkgSP <> "/route2/lr5/verify/vf5-lib.wl"];
Print["vf5-g.wls  ", DateString[]];
h1 = -1/50 - I; zEx = 2/h1;
step[lam_, z_, b_, A_, B_] := Module[{w = lam/z - b, Lv, Dv, rA = Table[0, {21}], rB = Table[0, {21}], bp, m, k, Ab, Bb},
   Lv = z Table[pr[simple[[p[[1]]]], w] pr[simple[[p[[2]]]], w], {p, pairs}] + 24 Cpair/z - Sum[Kp[be] pr[be, w], {be, posRoots}];
   Dv = z (Table[pr[simple[[p[[1]]]], w], {p, pairs}] C3pairA + Table[pr[simple[[p[[2]]]], w], {p, pairs}] C3pairB) - Kbeta3;
   Do[m = 1; bp = b - g; While[Min[bp] >= 0,
      rA += 2 Kp[g] (pr[g, lam/z - bp] A[bp] + pr[g, simple[[3]]] B[bp]); rB += 2 Kp[g] pr[g, lam/z - bp] B[bp]; m++; bp = b - m g], {g, posRoots}];
   k = First[Ordering[-Abs[N[Lv, 20]], 1]];
   Bb = rB[[k]]/Lv[[k]]; Ab = (rA[[k]] - Dv[[k]] Bb)/Lv[[k]];
   {Ab, Bb, Join[Lv Ab + Dv Bb - rA, Lv Bb - rB], Join[rA, rB, Lv Ab]}];
run[lam_, A0_, B0_, nMax_, z_] := Module[{A = <||>, B = <||>, bad = 0, absRes = 0, scale = 0, r},
   A[Table[0, {6}]] = A0; B[Table[0, {6}]] = B0;
   Do[If[b . dd > 0, r = step[lam, z, b, A, B]; A[b] = r[[1]]; B[b] = r[[2]];
     If[! AllTrue[r[[3]], # === 0 &], bad++];
     absRes = Max[absRes, Max[Abs[N[r[[3]], 30]]]]; scale = Max[scale, Max[Abs[N[r[[4]], 30]]]]], {b, bList[nMax]}];
   <|"bad" -> bad, "absRes" -> absRes, "scale" -> scale, "n" -> Length[bList[nMax]]|>];
types = Join[Table[{lamP[[k]], zEx, 0}, {k, 5}], {{lamC, zEx, 0}, {lamC, 0, -1}}];
ex8 = Table[run[ty[[1]], ty[[2]], ty[[3]], 8, zEx], {ty, types}];
Print["  (1) exact, degree <= 8 (", ex8[[1]]["n"], " multi-indices): failing pair equations per solution: ", #["bad"] & /@ ex8, "   [", Round[AbsoluteTime[] - T0], " s]"];
Print[If[AllTrue[ex8, #["bad"] == 0 &], "PASS  ", "FAIL  "], "(post hoc) exact consistency of all 21 pair equations through degree 8, all 7 solutions"];
ex10 = TimeConstrained[run[lamP[[4]], zEx, 0, 10, zEx], 450, $Failed];
If[ex10 === $Failed, Print["  (1') exact p5 solution through degree 10: not completed within 450 s"],
 Print["  (1') exact p5 solution through degree 10 (", ex10["n"], " multi-indices): failing pair equations ", ex10["bad"], "   [", Round[AbsoluteTime[] - T0], " s]"];
 Print[If[ex10["bad"] == 0, "PASS  ", "FAIL  "], "(post hoc) exact consistency through degree 10 for the p5 solution"]];
f100 = Block[{$MinPrecision = 100, $MaxPrecision = 100},
   Table[run[SetPrecision[ty[[1]], 100], SetPrecision[ty[[2]], 100], SetPrecision[ty[[3]], 100], 10, SetPrecision[zEx, 100]], {ty, types}]];
Print["  (2) fixed precision 100, degree <= 10: absolute pair inconsistency / global scale per solution: ", e2s /@ Table[f["absRes"]/f["scale"], {f, f100}], "   [", Round[AbsoluteTime[] - T0], " s]"];
Print["SUMMARY (post hoc): ", Round[AbsoluteTime[] - T0, 0.1], " s"];
