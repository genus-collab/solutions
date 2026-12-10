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
(* asym-e.wls -- agent asym, step E: the COMPACT data file data/asym-enclosures.m for the downstream item-4 work.
   From data/asym-bounds-t8.m and -t5.m: every coefficient K_n of E_b(t) = sum_n K_n e^{-n t/2} is rounded UP to 12 significant
   digits (a larger coefficient keeps the bound valid; checked exactly), and the lemma data are collected in closed form. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/asym/asym-lib.wl"];
Print["asym-e.wls   ", DateString[]];
upR[x_] := If[x == 0, 0, Module[{e = Floor[Log10[x]] - 11}, Ceiling[x/10^e] 10^e]];       (* exact rational >= x, 12 significant digits *)
out = <||>;
Do[Module[{bd = Global`pkgGet[asymDir <> "/data/asym-bounds-t" <> ToString[t0] <> ".m"], tab},
   tab = Association[Table[b -> Module[{r = bd["bounds"][b], Ep},
        Ep = KeySort[Map[upR, r["Epoly"]]];
        achk["E t0 = " <> ToString[t0] <> " " <> b <> ": every rounded coefficient >= the exact one, and the orders are unchanged",
         Keys[Ep] == Keys[KeySort[r["Epoly"]]] && AllTrue[Keys[Ep], Ep[#] >= r["Epoly"][#] &]];
        <|"g" -> r["g"], "K" -> r["Kr"], "Epoly" -> Ep|>], {b, labelsA}]];
   out[t0] = <|"t0" -> t0, "ep0" -> bd["ep0"], "bounds" -> tab|>], {t0, {8, 5}}];
Global`pkgPut[<|"note" -> StringJoin[
     "agent asym (item 4): CERTIFIED ENCLOSURES of the seven continued logs.  For every label b and every t >= t0: ",
     "ell_b(t) = ell1_b(t) + 2 pi i N_b + theta_b(t),  |theta_b(t)| <= E_b(t) <= K_b e^{-g_b t},  with ",
     "ell1_b(t) = level_b t + i phase_b + logLambdaStar_b + Log(1 + c_b(t)) (Log principal), E_b(t) = sum_n Epoly[n] e^{-n t/2}. ",
     "Along d: Q_k = e^{i pi marks_k/12} e^{-dd_k t}, marks = (1,2,3,2,1,2), dd = (1,1,1,2,3,4); r = e^{i pi/8} e^{-t/2} (Q3 = r^2). ",
     "The seven discs are pairwise disjoint (by Re ell) and each contains exactly one root of D(.; t); N_b is constant on [t0, infinity) ",
     "and equals the stage-1/classes lift (checked at t = 8..20); the link to the tracker at any t1 in [t0, T0] is asymMatch (asym-match.wl). ",
     "Corollary (asym-d): no same-argument event for t >= t0; signs: Im(ell_2'' - ell_2') < 0, Im(ell_1' - ell_1'') > 0, ",
     "Im(ell_2 - ell_2'') - 2 pi > 0, Im(ell_2 - ell_2') - 2 pi > 0, Im(ell_1 - ell_3) + 6 pi > 0."],
   "labels" -> labelsA, "corner" -> cornerOf,
   "level" -> Association[Table[b -> kvA[cornerOf[b]] . {1, 1, 1, 2, 3, 4}, {b, labelsA}]],
   "phase" -> Association[Table[b -> -2 Pi (kvA[cornerOf[b]] . marks)/24, {b, labelsA}]],
   "logLambdaStar" -> <|"2" -> -Log[4] + I Pi, "2''" -> -Log[4] + I Pi, "2'" -> -Log[4] + I Pi, "1" -> 2 Log[1 + rr], "1'" -> Log[4/27], "1''" -> Log[4/27], "3" -> 2 Log[1 - rr]|>,
   "c" -> Association[Table[b -> cFirst[cornerOf[b]], {b, labelsA}]],
   "cAlongD" -> Association[Table[b -> Simplify[cFirst[cornerOf[b]] /. Table[Qv[k] -> Exp[I Pi marks[[k]]/12] Exp[-ddA[[k]] tt], {k, 6}] /. rr -> Exp[I Pi/8] Exp[-tt/2]], {b, labelsA}]],
   "liftN" -> liftN,
   "limitImEll" -> <|"2" -> 19 Pi/6, "2''" -> 7 Pi/6, "2'" -> 7 Pi/6, "1" -> -11 Pi/3, "1'" -> 2 Pi, "1''" -> 2 Pi, "3" -> 7 Pi/3|>,
   "leadingError" -> <|"2" -> -2 Qv[3] Qv[6], "2''" -> Qv[1]^2/16 + Qv[1] Qv[2]/2 + Qv[2]^2 - 2 Qv[2] Qv[3], "2'" -> -2 Qv[3] Qv[4], "1" -> rr (Qv[1] Qv[2] - Qv[2]^2/4),
     "1'" -> -3 Qv[4] Qv[5]/2, "1''" -> 3 Qv[1]^2/16 - 3 Qv[1] Qv[2]/2, "3" -> -rr (Qv[1] Qv[2] - Qv[2]^2/4)|>,
   "leadingErrorNote" -> "theta_b = leadingError_b + higher order: read off from the exact low-order parts of the certified GTMs (asym-b) with H2 = (9/16) a^2 + ..., h = 1 + ..., x, y = Q2 + ...; confirmed numerically at t = 8..20 (asym-c); not itself part of the certificate.",
   "t0Data" -> out|>, asymDir <> "/data/asym-enclosures.m"];
Print["  written data/asym-enclosures.m"];
(* numerical sanity of the leading error terms (NOT a certificate): theta_b(t) / leadingError_b(t) -> 1, at t = 15 and 20 *)
Module[{enc = Global`pkgGet[asymDir <> "/data/asym-enclosures.m"], truth = Global`pkgGet[asymDir <> "/data/asym-truth.m"]},
  Do[Module[{Qs = Table[Qv[k] -> Exp[I Pi marks[[k]]/12] Exp[-ddA[[k]] t], {k, 6}], r = Exp[I Pi/8] Exp[-t/2], ratios},
     ratios = Table[Module[{b = labelsA[[i]], e1, th, le},
        e1 = N[enc["level"][b] t + I enc["phase"][b] + (enc["logLambdaStar"][b] /. rr -> r) + Log[1 + (enc["c"][b] /. Qs /. rr -> r)], 150];
        th = Log[truth["u"][t][[i]] Exp[-e1]];
        le = N[enc["leadingError"][b] /. Qs /. rr -> r, 150];
        th/le], {i, 7}];
     Print["  t = ", t, ":  theta_b/leadingError_b = ", Table[labelsA[[i]] -> sci[Abs[ratios[[i]] - 1]] <> " (|ratio - 1|)", {i, 7}]];
     achk["E t = " <> ToString[t] <> ": the stated leading error terms describe theta_b to relative accuracy 10^-2 (numerical sanity)", Max[Abs[ratios - 1]] < 10^-2]],
   {t, {15, 20}}]];
aSummaryExit[];
