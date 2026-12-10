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
(* verify4-b2.wls -- agent verify4: follow-up of verify4-b (whose run 1 had a check with a threshold (1e-100) chosen without regard to the
   precision of the tracker's coefficient data, and an ILL-POSED lift control: verify4-b reduces theta mod 2 pi, so it cannot see a lift).
   NUMERICAL SANITY, not certificates:
   (1) the lifts N_b on [5, 8] (and on the stage-1 grid up to 20): the stage-1 continued logs (e6-ref.m, 12 digits) against
       ell1_b + 2 pi i N_b; tolerance declared here: E_b(t) + 1e-8 (the data carry 12 significant digits of numbers of size <= 1000);
       control: N_3 + 1 must be detected;
   (2) the discrepancy between asym's torus-wall truth and the roots of D from the coefficient CENTRES, against the first-order
       perturbation bound sum_m rad(a_m(t)) |u|^m / |D'(u)| from the coefficient ball radii (rad(a_m) <= sum_M rad(B_{m,M}) (e^{Mt} + e^{-Mt})). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/verify/verify4-lib.wl"];
Print["verify4-b2.wls  ", DateString[], "  ", $Version];
ref = Global`pkgGet[v4Scr <> "/route2/vtrack/build/data/e6-ref.m"];
ell1N[j_, t_] := Module[{r = Exp[I Pi/8] Exp[-t/2]},
   N[Lv[[j]] t + I Pi phaseQ[[j]] + If[isC[[j]], 2 Log[1 + sigC[[j]] r], avec[[j]] . Log[{2, 3, 5}] + I Pi argQ[[j]]] +
     Log[1 + (cPoly[[j]] /. {Qs[k_] :> Exp[I Pi marks[[k]]/12] Exp[-ddv[[k]] t], rr -> r})] + 2 Pi I liftN[[j]], 60]];
Eval[t0E_, j_, t_] := N[Total[KeyValueMap[#2 Exp[-#1 t/2] &, Epoly[t0E, j]]], 30];
section["C1  the lifts: stage-1 continued logs (e6-ref.m) against ell1_b + 2 pi i N_b, t in [5, 20]"];
rows = Select[ref, 5 <= #[[1]] <= 20 &];
Print["  rows: ", Length[rows], "  t from ", rows[[1, 1]], " to ", rows[[-1, 1]]];
devs[rw_, lift_] := Module[{t = SetPrecision[rw[[1]], 40], ell = SetPrecision[rw[[2 ;; 8]] + I rw[[9 ;; 15]], 40]},
   Table[Abs[ell[[j]] - (ell1N[j, t] + 2 Pi I (lift[[j]] - liftN[[j]]))] - Eval[If[t >= 8, 8, 5], j, t], {j, 7}]];
Module[{d = Table[devs[rw, liftN], {rw, rows}]},
  Print["  max over rows of |ell_ref - ell1 - 2 pi i N| - E_b: ", Table[labs[[j]] -> ScientificForm[N[Max[d[[All, j]]], 3]], {j, 7}]];
  chk["on every stage-1 row with 5 <= t <= 20: |ell_ref - ell1 - 2 pi i N_b| <= E_b(t) + 1e-8 for all labels (N = (3,2,2,0,3,3,3))", Max[d] <= 10^-8]];
Module[{d = Table[devs[rw, ReplacePart[liftN, 7 -> liftN[[7]] + 1]], {rw, rows}]},
  ctrl["with N_3 + 1 the label-3 deviation is about 2 pi on every row (min " <> ToString[N[Min[d[[All, 7]]], 5]] <> ")", Min[d[[All, 7]]] > 6]];
section["C2  asym's torus-wall truth vs the roots of D from the coefficient centres, against the first-order effect of the ball radii"];
cd = Global`pkgGet[v4Scr <> "/route2/vtrack/build/data/e6-coef.m"];
truth = Global`pkgGet[v4Scr <> "/route2/lr4/asym/data/asym-truth.m"];
prec = 2600;
coefNum[t_] := Table[Module[{Km = cd["K"][[m + 1]], Bm = cd["B"][[m + 1, All, 1]]},
    N[Bm[[1]] + Sum[Bm[[M + 1]] Exp[M t] + Conjugate[Bm[[M + 1]]] Exp[-M t], {M, 1, Km}], prec]], {m, 0, 7}];
radNum[t_] := Table[Module[{Km = cd["K"][[m + 1]], Rm = cd["B"][[m + 1, All, 2]]}, N[Rm[[1]] + Sum[Rm[[M + 1]] (Exp[M t] + Exp[-M t]), {M, 1, Km}], 50]], {m, 0, 7}];
Do[Module[{c = coefNum[t], rads = radNum[t], rts, obs, pred},
   rts = xx /. NSolve[c . xx^Range[0, 7] == 0, xx, WorkingPrecision -> prec - 200];
   obs = Table[Min[Abs[rts - truth["u"][t][[b]]]]/Abs[truth["u"][t][[b]]], {b, 7}];
   pred = Table[Module[{u = truth["u"][t][[b]], dD}, dD = Sum[m c[[m + 1]] u^(m - 1), {m, 1, 7}];
      N[Sum[rads[[m + 1]] Abs[u]^m, {m, 0, 7}]/Abs[dD]/Abs[u], 10]], {b, 7}];
   Print["  t = ", t, ":  observed relative discrepancy ", ScientificForm[N[obs, 3]], ";  first-order radius effect ", ScientificForm[N[pred, 3]]];
   chk["t = " <> ToString[t] <> ": every observed discrepancy is below the first-order effect of the coefficient radii (+ 1e-200 for the 210-digit truth)",
    And @@ Thread[obs <= pred + 10^-200]]], {t, {8, 10}}];
summaryExit[];
