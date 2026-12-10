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
(* vf5-f.wls -- agent verify5, 29 Sep 2026.  Resolution of the vf5-d / vf5-e FAILs (tracked precision 0 at degree 10, so the reported inconsistency "0"
   was a significance-arithmetic zero, not a resolved statement).  Here the ACTUAL accuracy is measured:
   (1) EXACT recursion (complex rationals) through degree 6 at h1 for all 7 solutions; count of pair equations that fail exactly.
   (2) The precision-50 coefficients used in vf5-b (vf5-lib solveType, degree 10): their digits taken at face value (SetPrecision to 120) minus the exact
       values, degree <= 6.
   (3) FIXED-precision recursions ($MinPrecision = $MaxPrecision = 50 and 100, degree 10): actual differences degree by degree, and the actual pair
       inconsistency at precision 100.
   Pre-registered: (F1) exact inconsistency count 0 through degree 6; (F2) face-value error of the precision-50 coefficients <= 1e-30 relative (degree <= 6);
   (F3) fixed-precision 50 versus 100 agree to <= 1e-30 relative through degree 10, and the fixed-precision-100 inconsistency is <= 1e-60.
   Control: (F1) with the opposite quantum sign fails exactly already at degree <= 2. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
Global`pkgGet[Global`pkgSP <> "/route2/lr5/verify/vf5-lib.wl"];
Print["vf5-f.wls  ", DateString[]];
h1 = -1/50 - I;
(* one recursion step, generic arithmetic; returns {A_b, B_b, max pair residual (absolute), scale} *)
step[lam_, z_, b_, A_, B_, qsign_] := Module[{w = lam/z - b, Lv, Dv, rA = Table[0, {21}], rB = Table[0, {21}], bp, m, k, Ab, Bb},
   Lv = z Table[pr[simple[[p[[1]]]], w] pr[simple[[p[[2]]]], w], {p, pairs}] + 24 Cpair/z - Sum[Kp[be] pr[be, w], {be, posRoots}];
   Dv = z (Table[pr[simple[[p[[1]]]], w], {p, pairs}] C3pairA + Table[pr[simple[[p[[2]]]], w], {p, pairs}] C3pairB) - Kbeta3;
   Do[m = 1; bp = b - g; While[Min[bp] >= 0,
      rA += 2 qsign Kp[g] (pr[g, lam/z - bp] A[bp] + pr[g, simple[[3]]] B[bp]); rB += 2 qsign Kp[g] pr[g, lam/z - bp] B[bp]; m++; bp = b - m g], {g, posRoots}];
   k = First[Ordering[-Abs[N[Lv, 20]], 1]];
   Bb = rB[[k]]/Lv[[k]]; Ab = (rA[[k]] - Dv[[k]] Bb)/Lv[[k]];
   {Ab, Bb, Max[Abs[N[Join[Lv Ab + Dv Bb - rA, Lv Bb - rB], 30]]], Max[Abs[N[Join[rA, rB, Lv Ab], 30]]]}];
run[lam_, A0_, B0_, nMax_, qsign_, z_] := Module[{A = <||>, B = <||>, bad = 0, worst = 0, r},
   A[Table[0, {6}]] = A0; B[Table[0, {6}]] = B0;
   Do[If[b . dd > 0, r = step[lam, z, b, A, B, qsign]; A[b] = r[[1]]; B[b] = r[[2]];
     If[r[[3]] =!= 0 && r[[3]] != 0, bad++]; worst = Max[worst, If[r[[4]] == 0, 0, r[[3]]/r[[4]]]]], {b, bList[nMax]}];
   <|"A" -> A, "B" -> B, "bad" -> bad, "worst" -> worst|>];
types = Join[Table[{lamP[[k]], 1, 0}, {k, 5}], {{lamC, 1, 0}, {lamC, 0, -1}}];   (* A0 in units of z for the first six *)
zEx = 2/h1;
(* (1) exact through degree 6 *)
ex = Table[run[ty[[1]], ty[[2]] zEx, ty[[3]], 6, 1, zEx], {ty, types}];
Print["  (1) exact, degree <= 6: failing pair equations per solution: ", #["bad"] & /@ ex, "   [", Round[AbsoluteTime[] - T0], " s]"];
chk["(F1) exact arithmetic: every one of the 21 pair equations holds exactly for every multi-index of degree <= 6, all 7 solutions", AllTrue[ex, #["bad"] == 0 &]];
exNeg = run[lamP[[2]], zEx, 0, 2, -1, zEx];
ctrl["(F1) with the opposite quantum sign some pair equation fails exactly (degree <= 2)", exNeg["bad"] > 0];
(* (2) the vf5-b coefficients at face value *)
s50 = solveAll[h1, 10, 50];
err2 = Max[Table[Module[{ks = Select[Keys[ex[[c]]["A"]], # . dd <= 6 &]},
     Max[Table[(Abs[N[SetPrecision[s50[[c]]["A"][b], 120] - ex[[c]]["A"][b], 30]] + Abs[N[SetPrecision[s50[[c]]["B"][b], 120] - ex[[c]]["B"][b], 30]]), {b, ks}]]/
      Max[Abs[N[Join[ex[[c]]["A"] /@ ks, ex[[c]]["B"] /@ ks], 30]]]], {c, 7}]];
Print["  (2) precision-50 (vf5-b) coefficients at face value versus exact, degree <= 6: max relative error ", e2s[err2], "   [", Round[AbsoluteTime[] - T0], " s]"];
chk["(F2) the vf5-b coefficients are accurate to <= 1e-30 relative through degree 6 (tracked precision notwithstanding)", err2 <= 10^-30];
(* (3) fixed precision *)
fixedRun[p_] := Block[{$MinPrecision = p, $MaxPrecision = p},
   Table[run[SetPrecision[ty[[1]], p], SetPrecision[ty[[2]] zEx, p], SetPrecision[ty[[3]], p], 10, 1, SetPrecision[zEx, p]], {ty, types}]];
f50 = fixedRun[50]; Print["  fixed precision 50 done   [", Round[AbsoluteTime[] - T0], " s]"];
f100 = fixedRun[100]; Print["  fixed precision 100 done   [", Round[AbsoluteTime[] - T0], " s]"];
diffDeg = Table[Max[Table[Module[{ks = Select[Keys[f100[[c]]["A"]], # . dd == n &]},
      Max[Table[Abs[N[SetPrecision[f50[[c]]["A"][b], 120] - SetPrecision[f100[[c]]["A"][b], 120], 30]] + Abs[N[SetPrecision[f50[[c]]["B"][b], 120] - SetPrecision[f100[[c]]["B"][b], 120], 30]], {b, ks}]]/
       Max[10^-100, Max[Abs[N[Join[f100[[c]]["A"] /@ ks, f100[[c]]["B"] /@ ks], 30]]]]], {c, 7}]], {n, 1, 10}];
Print["  (3) fixed precision 50 versus 100, max relative difference by degree 1..10: ", e2s /@ diffDeg];
Print["      fixed precision 100: worst relative pair inconsistency per solution: ", e2s /@ (#["worst"] & /@ f100)];
Print["      fixed precision 50 versus vf5-b (significance arithmetic) coefficients at degree 10 (face value): ",
  e2s[Max[Table[Module[{ks = Select[Keys[f100[[c]]["A"]], # . dd == 10 &]}, Max[Table[Abs[N[SetPrecision[s50[[c]]["A"][b], 120] - SetPrecision[f100[[c]]["A"][b], 120], 30]], {b, ks}]]/
      Max[10^-100, Max[Abs[N[f100[[c]]["A"] /@ ks, 30]]]]], {c, 7}]]]];
chk["(F3) fixed-precision 50 and 100 agree to <= 1e-30 relative through degree 10, and the precision-100 pair inconsistency is <= 1e-60",
  Max[diffDeg] <= 10^-30 && Max[#["worst"] & /@ f100] <= 10^-60];
Print[""]; Print["SUMMARY: ", nPass, " passed, ", nFail, " failed; controls ", nCtrlSeen, " of ", nCtrl, " detected; ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Exit[If[nFail == 0, 0, 1]];
