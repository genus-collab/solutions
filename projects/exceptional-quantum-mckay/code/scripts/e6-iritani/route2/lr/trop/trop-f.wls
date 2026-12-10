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
(* trop-f.wls -- agent trop, step F: a normalisation check of the canonical corner integrals of conventions.md (NOT the item-2 evaluation;
   only the two binomial thimbles, to show that the conventions produce the expected Gamma structures):
     K_A1(h) = int_{s=1}^{inf} lambda^h dlog(T/(1-T)),  lambda = -s/4, log lambda = log(s/4) + i pi, T = 1/2 + i sqrt(s-1)/2
             = i q int_0^inf (1/4 + y^2)^{h-1} dy   (T = 1/2 + i y)                                   claimed = (q^2 - 1) G(h) G(-2h)/G(-h)
     K_A2(h) = int_{s=1}^{inf} lambda^h dlog(Ta/Tb),  lambda = 4 s/27, log lambda real, Ta = the root of T^3 - T^2 + lambda with Im > 0 (non-real pair)
                                                                                                          claimed = (q^2 - q^-2) G(2h) G(-3h)/G(-h)
   (hand derivation: deform the T-path through 1/2 resp. 2/3 onto the cut [1, inf) of (1 - T)^h; Beta integrals B(h, 1-2h), B(-3h, 1+h).)
   Checked by direct quadrature of the definitions at h = -1/50 - i and h = -3/10 + i/5 (both in the convergence strips Re h < 1/2 resp. < 1/3). *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/trop/trop-lib.wl"];
Print["trop-f.wls   ", DateString[]];
wp = 30;
kA1num[h_] := Module[{q = Exp[I Pi h]}, I q NIntegrate[(1/4 + y^2)^(h - 1), {y, 0, Infinity}, WorkingPrecision -> wp, PrecisionGoal -> 20, MaxRecursion -> 40]];
kA1cf[h_] := (Exp[2 I Pi h] - 1) Gamma[h] Gamma[-2 h]/Gamma[-h];
(* A2: s = 1 + u^2; Ta(u) by continuation from 2/3 (a root of the cubic nearest the previous one, with Im >= 0) *)
TaOf[u_?NumericQ] := Module[{lam = 4 (1 + u^2)/27, rts}, rts = T /. NSolve[T^3 - T^2 + lam == 0, T, WorkingPrecision -> wp + 10];
   First[SortBy[Select[rts, Im[#] > 0 &], -Im[#] &]]];
kA2integrand[h_, u_?NumericQ] := Module[{lam = 4 (1 + u^2)/27, Ta, Tb, dl},
   Ta = TaOf[u]; Tb = Conjugate[Ta];
   dl = (-1/(Ta^2 (3 Ta - 2)) + 1/(Tb^2 (3 Tb - 2)));      (* d log(Ta/Tb)/d lambda *)
   Exp[h Log[lam]] dl (8 u/27)];                           (* d lambda = (8 u/27) du *)
kA2num[h_] := NIntegrate[kA2integrand[h, u], {u, 0, 1, 10, 100, Infinity}, WorkingPrecision -> wp, PrecisionGoal -> 15, MaxRecursion -> 40];
kA2cf[h_] := (Exp[2 I Pi h] - Exp[-2 I Pi h]) Gamma[2 h] Gamma[-3 h]/Gamma[-h];
hs = {-1/50 - I, -3/10 + I/5};
section["F1  K_A1 and K_A2 by quadrature of the definitions against the closed forms"];
r = Table[Module[{a1n = kA1num[h], a2n = kA2num[h]},
    Print["  h = ", h, ":  K_A1 = ", N[a1n, 16], "  closed form ", N[kA1cf[h], 16], "  |ratio - 1| = ", sfE[Abs[a1n/kA1cf[h] - 1]]];
    Print["           K_A2 = ", N[a2n, 16], "  closed form ", N[kA2cf[h], 16], "  |ratio - 1| = ", sfE[Abs[a2n/kA2cf[h] - 1]]];
    {h, a1n, a2n}], {h, hs}];
chk["K_A1 (canonical A1 thimble) = (q^2 - 1) G(h) G(-2h)/G(-h) to 10^-12 at both h", AllTrue[r, Abs[#[[2]]/kA1cf[#[[1]]] - 1] < 10^-12 &]];
chk["K_A2 (canonical A2 thimble) = (q^2 - q^-2) G(2h) G(-3h)/G(-h) to 10^-12 at both h", AllTrue[r, Abs[#[[3]]/kA2cf[#[[1]]] - 1] < 10^-12 &]];
ctrl["the other lift of log lambda (log(s/4) - i pi, i.e. q -> 1/q in the prefactor of K_A1) misses", AllTrue[r, Abs[#[[2]] Exp[-2 I Pi #[[1]]]/kA1cf[#[[1]]] - 1] > 10^-3 &]];
ctrl["a wrong prefactor for K_A2 (q^2 - 1 instead of q^2 - q^-2) misses", AllTrue[r, Abs[#[[3]]/((Exp[2 I Pi #[[1]]] - 1) Gamma[2 #[[1]]] Gamma[-3 #[[1]]]/Gamma[-#[[1]]]) - 1] > 10^-3 &]];
summaryExit[];
