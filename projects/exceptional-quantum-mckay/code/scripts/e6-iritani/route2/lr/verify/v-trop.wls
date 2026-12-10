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
(* v-trop.wls (agent verify, 29 Sep 2026): two exact checks of item 1's inputs to the corner lemma, done SYMBOLICALLY (trop checked them at a random point):
   T1  the Levi form of S_1..S_6 (data/trop-levi.m) equals the orbit sums S_i(Q, z) (trop-lib.wl) as rational functions of the Levi variables
       (e1, e2, f1, f2, g1, Z; e3, f3, g2 eliminated by the products e1 e2 e3 = Q1^2 Q2 Z, f1 f2 f3 = Q5^2 Q4 Z, g1 g2 = Q6 Z);
   T2  the corner scales: kv_p = lambda_p/2 for the five isolated points and kv_C = lambda_C/2 (trop-models.m kv against e6lg-fix.m lamP, lamC),
       i.e. kappa_p^h = e^{(h/2)<lambda_p, X>} = J_p/z exactly, and the levels <kv_p, d> = 38, 39, 40, 41, 42, 46. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
scr = Global`pkgSP;
Print["v-trop.wls  ", DateString[]];
Global`pkgGet[scr <> "/route2/lr/trop/trop-lib.wl"];
lv = Global`pkgGet[scr <> "/route2/lr/trop/data/trop-levi.m"];
section["T1: the Levi form is an identity of rational functions"];
Module[{e1, e2, f1, f2, g1, Zs, e3, f3, g2, sub, zN, res, resC},
 e3 = Qv[1]^2 Qv[2] Zs/(e1 e2); f3 = Qv[5]^2 Qv[4] Zs/(f1 f2); g2 = Qv[6] Zs/g1;
 sub = {s1e -> e1 + e2 + e3, s2e -> e1 e2 + e1 e3 + e2 e3, s1f -> f1 + f2 + f3, s2f -> f1 f2 + f1 f3 + f2 f3, s1g -> g1 + g2, Zv -> Zs, gradeTag -> 1};
 zN = zOfLevi[{e1, e2, f1, f2, g1, Zs}] /. Thread[QQ -> Table[Qv[k], {k, 6}]];
 Print["  z in Levi variables: ", InputForm[zN]];
 res = Table[Together[(lv["leviForm"][[i]] /. sub) - (SofQz[i] /. Thread[QQ -> Table[Qv[k], {k, 6}]] /. Thread[ZZ -> zN])], {i, 6}];
 Print["  Together[Levi form - S_i]: ", res];
 chk["for i = 1..6 the Levi form equals S_i(Q, z) identically (symbolic, all Q, all Levi variables)", res === {0, 0, 0, 0, 0, 0}];
 resC = Together[(lv["leviForm"][[3]] /. sub /. Qv[3] -> 2 Qv[3]) - (SofQz[3] /. Thread[QQ -> Table[Qv[k], {k, 6}]] /. Thread[ZZ -> zN])];
 ctrl["with Q3 -> 2 Q3 in the Levi form of S_3 the identity fails", resC =!= 0]];
section["T2: the corner scales kv_p = lambda_p/2"];
Module[{tm2 = Global`pkgGet[scr <> "/route2/lr/trop/data/trop-models.m"], fx = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"], lamP, lamC, corn, key, kvOf, names, dd = {1, 1, 1, 2, 3, 4}},
 {lamP, lamC} = {"lamP", "lamC"} /. fx; corn = tm2["corners"];
 Print["  trop corner keys: ", Keys[corn]];
 kvOf[lab_] := SelectFirst[Values[corn], #["label"] === lab &]["kv"];
 names = {{"2''", 1}, {"1''", 2}, {"2'", 3}, {"1'", 4}, {"2", 5}};
 Do[Print["  ", nm[[1]], ": kv = ", kvOf[nm[[1]]], ", lambda_p/2 = ", lamP[[nm[[2]]]]/2, ", level <kv, d> = ", kvOf[nm[[1]]] . dd], {nm, names}];
 Print["  C: kv = ", kvOf["3"], " (label 3), ", kvOf["1"], " (label 1); lambda_C/2 = ", lamC/2, ", level ", (lamC/2) . dd];
 chk["kv_p = lambda_p/2 for E1^E2 (2''), p1 (1''), E4^E5 (2'), p5 (1'), p6 (2), and kv_C = lambda_C/2 for labels 1 and 3",
  AllTrue[names, kvOf[#[[1]]] == lamP[[#[[2]]]]/2 &] && kvOf["3"] == lamC/2 && kvOf["1"] == lamC/2];
 chk["levels <lambda_p/2, d> = 39, 41, 40, 46, 42 and <lambda_C/2, d> = 38", (lamP/2) . dd == {39, 41, 40, 46, 42} && (lamC/2) . dd == 38];
 ctrl["the p1 and p5 scales are not exchangeable (lambda_p1 != lambda_p5)", lamP[[2]] =!= lamP[[4]]]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
