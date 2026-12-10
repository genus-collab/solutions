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
(* vf5-c.wls -- agent verify5, 29 Sep 2026.  T_b = sum_c M_bc J^Z_c at OTHER h, against the single thimbles of verify (hthim: h1 low precision, h2, h3)
   and frame (fthim: h4 = -3/10 + i/5, OUTSIDE the strip), with J^Z from the QDE (vf5-lib, degree <= 8; t >= 8 so the truncation is below e^{-72}).
   Pre-registered: (Q1) for every thimble |T_b - M J^Z| <= 1e-2 |Rem_b| (J^Z accounts for at least 99% of the remainder at the quadrature accuracy).
   Informative: the residual against the p5 column |M_b,p5 J_p5| (at h4 frame showed the single-remainder bound cannot see the p5 column).
   Controls (must fail (Q1)): (D1) h3, T[1]: p5 entry 1 -> 1 + q^4; (D2) h2, T[1]: omega entry -1 -> -1 - q^2. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
Global`pkgGet[Global`pkgSP <> "/route2/lr5/verify/vf5-lib.wl"];
Print["vf5-c.wls  ", DateString[], "  ", $Version];
prec = 40; nMax = 8; out = {};
files = Join[FileNames["hthim-*.m", scr <> "/route2/lr/verify/data"], FileNames["fthim-*.m", scr <> "/route2/lr5/frame/data"]];
dat = Get /@ files;
hs = Union[#["h"] & /@ dat];
Print["  files: ", FileNameTake /@ files];
Print["  distinct h: ", hs];
sols = Association[Table[hv -> solveAll[hv, nMax, prec], {hv, hs}]];
Print["  recursion: max inconsistency per h: ", Table[hv -> e2s[Max[#["incons"] & /@ sols[hv]]], {hv, hs}], "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"];
chk["QDE recursion consistent at every h (<= 1e-20 at precision 40)", Max[Flatten[Table[#["incons"] & /@ sols[hv], {hv, hs}]]] <= 10^-20];
okQ = True;
res[d_, Mrow_] := Module[{hv = d["h"], tv = d["t"], cf, JZv, Jl},
   cf = coefRow[Mrow, hv, prec];
   JZv = Table[JZ[sols[hv][[c]], c, hv, tv, prec], {c, 7}]; Jl = Table[Jlead[c, hv, tv, prec], {c, 7}];
   {Abs[d["T"] - cf . JZv], Abs[d["T"] - cf . Jl], Table[Abs[cf[[c]] Jl[[c]]], {c, 7}], Abs[Exp[N[hv/2, prec] lamC . N[xOf[tv], prec]]]}];
Do[Module[{d = dat[[i]], b, r},
   b = First[Flatten[Position[labelsE, d["label"]]]];
   r = res[d, MLE[[b]]];
   Print["  ", FileNameTake[files[[i]]], ": h = ", d["h"], ", t = ", d["t"], ", T[", d["label"], "]: |Rem|/|kC| = ", e2s[r[[2]]/r[[4]]], ", |T - M J^Z|/|kC| = ", e2s[r[[1]]/r[[4]]],
    ", ratio = ", e2s[r[[1]]/r[[2]]], ";  |M_p5 J_p5|/|T - M J^Z| = ", e2s[r[[3, 4]]/r[[1]]], ", |M_p6 J_p6|/|T - M J^Z| = ", e2s[r[[3, 5]]/r[[1]]]];
   AppendTo[out, <|"file" -> FileNameTake[files[[i]]], "h" -> d["h"], "t" -> d["t"], "label" -> d["label"], "resJZ" -> r[[1]], "rem" -> r[[2]], "cols" -> r[[3]], "kC" -> r[[4]]|>];
   If[! (r[[1]] <= 10^-2 r[[2]]), okQ = False]], {i, Length[dat]}];
chk["(Q1) |T_b - M J^Z| <= 1e-2 |Rem_b| for every thimble at h1 (low precision), h2, h3, h4", okQ];
(* controls *)
Module[{i3 = FirstPosition[dat, _?(#["h"] === -1/30 + I/20 && #["label"] === "1" &), {0}, {1}][[1]], i2 = FirstPosition[dat, _?(#["h"] === -1/50 + I/2 && #["label"] === "1" &), {0}, {1}][[1]], r},
 If[i3 > 0, r = res[dat[[i3]], ReplacePart[MLE[[1]], 4 -> 1 + q^4]]; Print["  D1: ", FileNameTake[files[[i3]]], " with p5 entry 1 + q^4: ratio ", e2s[r[[1]]/r[[2]]]];
  ctrl["(D1) h3, T[1] p5 entry 1 + q^4 fails (Q1)", r[[1]] > 10^-2 r[[2]]], ctrl["(D1) data file for h3 T[1] present", False]];
 If[i2 > 0, r = res[dat[[i2]], ReplacePart[MLE[[1]], 7 -> MLE[[1, 7]] - q^2]]; Print["  D2: ", FileNameTake[files[[i2]]], " with omega entry changed by -q^2: ratio ", e2s[r[[1]]/r[[2]]]];
  ctrl["(D2) h2, T[1] omega entry changed by -q^2 fails (Q1)", r[[1]] > 10^-2 r[[2]]], ctrl["(D2) data file for h2 T[1] present", False]]];
Global`pkgPut[out, myDir <> "/data/vf5-c.m"];
Print[""]; Print["SUMMARY: ", nPass, " passed, ", nFail, " failed; controls ", nCtrlSeen, " of ", nCtrl, " detected; ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Exit[If[nFail == 0, 0, 1]];
