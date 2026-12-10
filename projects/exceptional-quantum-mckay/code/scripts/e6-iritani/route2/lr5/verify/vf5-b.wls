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
(* vf5-b.wls -- agent verify5, 29 Sep 2026.  The a posteriori EXACT relation T_b = sum_c M_bc J^Z_c at h1 = -1/50 - i, with J^Z computed INDEPENDENTLY
   from the QDE (vf5-lib), against the cluster ray periods (T = R^{-1} Pi, t in [4, 20]).
   This tests at once: frame F1 (T_b lies in the QDE solution space), F2 (the instanton structure of J^Z along the ray), the identification N = M at h1,
   and global5's Corollary 4 (the remainder is exactly the row-independent J^Z correction) with its first-order constants.
   Pre-registered criteria (fixed before the first run):
   (P1) recursion consistency over all 21 pairs (a,b) of the QDE: max relative inconsistency <= 1e-30 (working precision 50, degree <= nMax, official run nMax = 10);
        omega's x_3 coefficients equal minus 1_C's coefficients to 1e-30.
   (P2) main test: for every row b and every t >= 6 in the grid, |T_b - sum_c M_bc J^Z_c| <= 1e-6 |Rem_b|, Rem_b = T_b - sum_c M_bc J_c.
   (P3) the first-order constants e^{n t} delta_c agree with global5's fitted table to relative 1e-6.
   Controls (each must be detected): (C1) T[1] p5 entry 1 -> 1 + q^4 fails (P2) in row T[1]; (C2) J^Z truncated at degree 1 fails (P2);
   (C3) labelling A fails (P2); (C4) the quantum part with the opposite sign (qsign = -1, degree <= 4) is inconsistent: max inconsistency > 1e-10. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
Global`pkgGet[Global`pkgSP <> "/route2/lr5/verify/vf5-lib.wl"];
Print["vf5-b.wls  ", DateString[], "  ", $Version];
prec = 50; nMax = If[Length[$ScriptCommandLine] >= 2, ToExpression[$ScriptCommandLine[[2]]], 12]; h1 = -1/50 - I; out = <||>;
Print["  nMax = ", nMax];

section["0. data"];
rp = Global`pkgGet[scr <> "/route2/prod/main-results/data/e6-ray-periods.m"]; perRay = "perRay" /. rp;
chk["cluster data at h1 = -1/50 - i", ("h" /. rp) === h1];
tAll = Sort[Intersection @@ Table[#["t"] & /@ ("samples" /. perRay[[k + 1]]), {k, 0, 6}]];
tGrid = Select[tAll, # >= 4 &];
Rnum = N[RsymE /. q -> Exp[I Pi h1], 60];
Tcl = Association[Table[tv -> LinearSolve[Rnum, Table[SelectFirst["samples" /. perRay[[k + 1]], #["t"] == tv &]["period"], {k, 0, 6}]], {tv, tGrid}]];
Print["  grid: ", Length[tGrid], " times in [", N[First[tGrid]], ", ", N[Last[tGrid]], "]; precision of the periods ", Min[Precision /@ Flatten[Values[Tcl]]]];
Mh1 = Table[coefRow[MLE[[b]], h1, prec], {b, 7}];

section["1. J^Z at h1 from the QDE (degree <= " <> ToString[nMax] <> ")"];
sol = solveAll[h1, nMax, prec];
Print["  multi-indices per solution: ", sol[[1]]["n"], ";  max inconsistency per solution: ", e2s /@ (#["incons"] & /@ sol)];
chk["(P1) the QDE recursion is consistent over all 21 pairs for all seven solutions (max relative inconsistency <= 1e-30)", Max[#["incons"] & /@ sol] <= 10^-30];
omegaB = Max[Table[Abs[sol[[7]]["B"][b] + sol[[6]]["A"][b]/(2/h1)], {b, Keys[sol[[6]]["A"]]}]];
chk["(P1) J^Z_omega's x_3-coefficients are minus those of J^Z_1C (the structure J_omega (1 + delta_C) + J_1C delta'_C)", omegaB <= 10^-30];
Print["  |B^omega_b + A^1C_b/z| max = ", e2s[omegaB], ";  |A^omega_0| = ", sol[[7]]["A"][Table[0, {6}]]];

section["2. (P2) T_b - sum_c M_bc J^Z_c along the ray"];
JZt = Association[Table[tv -> Table[JZ[sol[[c]], c, h1, tv, prec], {c, 7}], {tv, tGrid}]];
Jlt = Association[Table[tv -> Table[Jlead[c, h1, tv, prec], {c, 7}], {tv, tGrid}]];
kCt[tv_] := Abs[Exp[N[h1/2, prec] lamC . N[xOf[tv], prec]]];
resid[Mm_, tv_, J_] := Tcl[tv] - Mm . J;
tab = Table[{tv, Abs[resid[Mh1, tv, JZt[tv]]], Abs[resid[Mh1, tv, Jlt[tv]]]}, {tv, tGrid}];
ratioMax = Max[Flatten[Table[r[[2]]/r[[3]], {r, Select[tab, #[[1]] >= 6 &]}]]];
Do[Module[{r = SelectFirst[tab, #[[1]] == tv &]},
   Print["  t = ", tv, ": |Rem_b|/|kC| = ", e2s /@ (r[[3]]/kCt[tv]), ";  |T_b - M J^Z|/|kC| = ", e2s /@ (r[[2]]/kCt[tv]), ";  ratio ", e2s[Max[r[[2]]/r[[3]]]]]],
  {tv, Select[tGrid, MemberQ[{4, 5, 6, 8, 10, 12, 14, 16, 18, 20}, #] &]}];
Print["  max over rows and t >= 6 of |T - M J^Z|/|Rem| = ", e2s[ratioMax], ";  over t in [4, 6): ", e2s[Max[Flatten[Table[r[[2]]/r[[3]], {r, Select[tab, #[[1]] < 6 &]}]]]]];
chk["(P2) T_b = sum_c M_bc J^Z_c: |T_b - M J^Z| <= 1e-6 |Rem_b| for all 7 rows and all t >= 6", ratioMax <= 10^-6];
(* the p5 column at t = 20 against the residual floor: identification of the p5 entries at a single t *)
Module[{r20 = SelectFirst[tab, #[[1]] == 20 &], p5 = Table[Abs[Mh1[[b, 4]] Jlt[20][[4]]], {b, 7}]},
 Print["  t = 20: |M_b,p5 J_p5| / |T_b - M J^Z| = ", e2s /@ (p5/r20[[2]]), "  (|M_b,p5 J_p5|/|Rem_b| = ", e2s /@ (p5/r20[[3]]), ")"];
 out["p5margin20"] = p5/r20[[2]]];
out["tab"] = tab;

section["3. (P3) first-order constants versus global5's a posteriori table"];
Kg5 = {-1.2405318 + 0.8425781 I, -0.8590315 + 1.0171419 I, -1.3414542 + 0.4030747 I, -0.8590315 + 1.0171419 I, -1.3414542 + 0.4030747 I,
   -0.7351082 - 0.6785397 I, 1.2962099 - 0.4122978 I};
ordG5 = {1, 1, 2, 3, 4, 1, 1};
Kmine = Table[Module[{c = If[j <= 6, j, 7], n = ordG5[[j]], s},
    s = Total[Table[Module[{coef = If[j == 7, sol[[7]]["A"][b]/(2/h1), sol[[c]]["A"][b]/sol[[c]]["A"][Table[0, {6}]]]}, coef Exp[2 Pi I (marks . b)/24]],
       {b, Select[Keys[sol[[c]]["A"]], # . dd == n &]}]];
    s], {j, 7}];
lowOrd = Table[Module[{c = If[j <= 6, j, 7], degs}, degs = (# . dd) & /@ Select[Keys[sol[[c]]["A"]], # . dd > 0 && Abs[sol[[c]]["A"][#]] > 10^-30 &];
    If[degs === {}, 99, Min[degs]]], {j, 7}];
Print["  lowest nonzero order per column (E1^E2, p1, E4^E5, p5, p6, delta_C, delta'_C): ", lowOrd, "  (global5: ", ordG5, ")"];
Do[Print["  ", {"E1^E2", "p1", "E4^E5", "p5", "p6", "delta_C", "delta'_C"}[[j]], ": K(QDE) = ", N[Kmine[[j]], 9], ";  global5 ", Kg5[[j]], ";  rel diff ", e2s[Abs[Kmine[[j]] - Kg5[[j]]]/Abs[Kg5[[j]]]]], {j, 7}];
chk["(P3) the QDE first-order constants agree with global5's fitted a posteriori constants to relative 1e-6 in all 7 columns",
  Max[Table[Abs[Kmine[[j]] - Kg5[[j]]]/Abs[Kg5[[j]]], {j, 7}]] <= 10^-6];
chk["(P3) the lowest orders are (1, 1, 2, 3, 4, 1, 1)", lowOrd === ordG5];
out["K"] = Kmine;

section["4. controls"];
Mp5 = Table[coefRow[ReplacePart[MLE, {1, 4} -> 1 + q^4][[b]], h1, prec], {b, 7}];
c1 = Max[Table[Abs[resid[Mp5, tv, JZt[tv]][[1]]]/Abs[resid[Mh1, tv, Jlt[tv]][[1]]], {tv, {20}}]];
Print["  C1: row T[1] with p5 entry 1 + q^4, t = 20: |T - M'J^Z|/|Rem| = ", e2s[c1]];
ctrl["(C1) T[1] p5 entry 1 + q^4 fails (P2)", c1 > 10^-6];
JZ1 = Association[Table[tv -> Table[JZ[sol[[c]], c, h1, tv, prec, 1], {c, 7}], {tv, Select[tGrid, # >= 6 &]}]];
c2 = Max[Flatten[Table[Abs[resid[Mh1, tv, JZ1[tv]]]/Abs[resid[Mh1, tv, Jlt[tv]]], {tv, Keys[JZ1]}]]];
Print["  C2: J^Z truncated at degree 1: max ratio ", e2s[c2]];
ctrl["(C2) J^Z truncated at degree 1 fails (P2)", c2 > 10^-6];
tg = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-target.m"];
rowFromC[c_] := Join[c[[1 ;; 5]], {2 c[[6]] HarmonicNumber[-1 - h] + Pi c[[7]], c[[6]]}];
MA = Table[coefRow[rowFromC[tg["CtargetA"][[b]]], h1, prec], {b, 7}];
c3 = Max[Flatten[Table[Abs[resid[MA, tv, JZt[tv]]]/Abs[resid[Mh1, tv, Jlt[tv]]], {tv, Select[tGrid, # >= 6 &]}]]];
Print["  C3: labelling A: max ratio ", e2s[c3]];
ctrl["(C3) labelling A fails (P2)", c3 > 10^-6];
solNeg = solveType[lamP[[2]], 2/h1, 0, h1, 4, prec, -1];
Print["  C4: quantum part with the opposite sign (p1 solution, degree <= 4): max inconsistency ", e2s[solNeg["incons"]]];
ctrl["(C4) the opposite sign of the quantum part makes the overdetermined recursion inconsistent (> 1e-10)", solNeg["incons"] > 10^-10];

Global`pkgPut[out, myDir <> "/data/vf5-b.m"];
Print[""]; Print["SUMMARY: ", nPass, " passed, ", nFail, " failed; controls ", nCtrlSeen, " of ", nCtrl, " detected; ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Exit[If[nFail == 0, 0, 1]];
