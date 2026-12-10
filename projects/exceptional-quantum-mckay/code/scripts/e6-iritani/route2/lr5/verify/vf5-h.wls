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
(* vf5-h.wls -- agent verify5, 29 Sep 2026.  Global5's Lemma E (model tail inequalities) on DENSE grids up to the edges of their ranges
   (global5 sampled 16-24 random angles at 5-6 radii): 720 angles x radii accumulating at the range edges.
     A1 bottom |(1+4l)^(-1/2) - 1| <= 2|l|/(1 - 4|l|), |l| < 1/4;   A1 top |1+4l|^(-1/2) <= (4|l| - 1)^(-1/2), |l| > 1/4;
     A2 bottom |w_1| <= 1.7|l|, |w_{2,3} - 1/2| <= 0.57|l|^(1/2), |l| <= 1/16;   A2 top |w_i - 1/3| <= 1/(9(|l|^(1/3) - 1)), |l| > 1;
     C top |2 l Z/(Q - Z^2) - 2| <= 2.68/|l|, |l| >= 4, upper root, |Q| in {e^{-8}, e^{-12}} and 8 phases of Q.
   Pre-registered: every ratio actual/bound <= 1.  Controls: A1 bottom with 1.9 in place of 2, A2 bottom with 0.5 in place of 0.57 and the C bound with 2.0
   in place of 2.68 must be violated somewhere (leading terms 2|l|, 0.5|l|^(1/2) + ..., 2/|l|). *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
Print["vf5-h.wls  ", DateString[]];
ths = Table[2 Pi k/720, {k, 0, 719}];
wA2[T_] := (T - 1)/(3 T - 2);
(* A1 *)
rb = Join[{10^-6, 10^-3, 1/100}, Table[1/4 - 10^-k, {k, 1, 6}]];
rt = Join[Table[1/4 + 10^-k, {k, 1, 6}], {1, 10, 10^4}];
a1b = Max[Flatten[Table[With[{l = N[r Exp[I th], 30]}, Abs[(1 + 4 l)^(-1/2) - 1]/(2 r/(1 - 4 r))], {r, rb}, {th, ths}]]];
a1t = Max[Flatten[Table[With[{l = N[r Exp[I th], 30]}, Abs[1 + 4 l]^(-1/2)/(4 r - 1)^(-1/2)], {r, rt}, {th, ths}]]];
Print["  A1: max ratio bottom ", N[a1b, 6], ", top ", N[a1t, 6]];
chk["A1 bottom and top inequalities on the dense grid", a1b <= 1 && a1t <= 1];
ctrl["A1 bottom with 1.9 in place of 2 is violated", a1b 2/19*10 > 1];
(* A2 *)
roots[l_] := T /. NSolve[T^3 - T^2 + l == 0, T, WorkingPrecision -> 30];
r2b = Join[{10^-8, 10^-4, 10^-2}, Table[1/16 (1 - 10^-k), {k, 1, 4}], {1/16}];
a2 = Table[With[{l = N[r Exp[I th], 30]}, Module[{rs = roots[l], r1, rest}, r1 = First[MinimalBy[rs, Abs[# - 1] &]]; rest = DeleteCases[rs, r1, 1, 1];
      {Abs[wA2[r1]]/(17/10 r), Max[Abs[wA2[#] - 1/2] & /@ rest]/(57/100 Sqrt[r]), Max[Abs[wA2[#] - 1/2] & /@ rest]/(1/2 Sqrt[r])}]], {r, r2b}, {th, ths}];
a2b1 = Max[a2[[All, All, 1]]]; a2b2 = Max[a2[[All, All, 2]]]; a2c = Max[a2[[All, All, 3]]];
r2t = Join[Table[1 + 10^-k, {k, 1, 4}], {2, 10, 10^3, 10^6}];
a2t = Max[Flatten[Table[With[{l = N[r Exp[I th], 30]}, Max[Abs[wA2[#] - 1/3] & /@ roots[l]]/(1/(9 (r^(1/3) - 1)))], {r, r2t}, {th, ths}]]];
Print["  A2: max ratio bottom w_1 ", N[a2b1, 6], ", bottom w_{2,3} ", N[a2b2, 6], ", top ", N[a2t, 6]];
chk["A2 bottom (both parts) and top inequalities on the dense grid", a2b1 <= 1 && a2b2 <= 1 && a2t <= 1];
ctrl["A2 bottom with 0.5 in place of 0.57 is violated", a2c > 1];
(* C *)
cr = Join[Table[4 (1 + 10^-k), {k, 1, 4}], {4, 10, 100, 10^4}];
cmax = Max[Flatten[Table[With[{l = N[r Exp[I th], 30], Qv = N[Exp[-tq] Exp[2 Pi I j/8], 30]}, Module[{Zs, Z},
       Zs = Z /. NSolve[Z^2 - (1 + Qv - l) Z + Qv == 0, Z, WorkingPrecision -> 30]; Z = First[MaximalBy[Zs, Abs]];
       Abs[2 l Z/(Qv - Z^2) - 2]/(268/100/r)]], {tq, {8, 12}}, {j, 0, 7}, {r, cr}, {th, ths[[1 ;; -1 ;; 4]]}]]];
Print["  C: max ratio ", N[cmax, 6]];
chk["C top inequality on the dense grid", cmax <= 1];
ctrl["C with 2.0 in place of 2.68 is violated", cmax 268/200 > 1];
Print[""]; Print["SUMMARY: ", nPass, " passed, ", nFail, " failed; controls ", nCtrlSeen, " of ", nCtrl, " detected; ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Exit[If[nFail == 0, 0, 1]];
