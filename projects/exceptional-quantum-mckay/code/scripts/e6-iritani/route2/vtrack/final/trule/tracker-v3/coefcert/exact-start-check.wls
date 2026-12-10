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
Global`pkgDepth = 6;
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
(* exact-start-check.wls -- reviewer coef: with the EXACT coefficients (data/e6-coef-exact.m), the Taylor coefficients at t = 0
     e_{j,i} = sum_m binom(m, j) L0^(m-j) S_{m,i},   S_{m,i} = (1/i!) sum_{|M| <= K_m} B_{m,M} M^i,
   of D(L0 + t v; t) = sum_{i,j} e_{j,i} v^j t^(i+j) (vtrack-start.wls): the claim of vtrack-start's theory that e_{j,i} = 0 for
   i + j < k (k = cluster size) is checked EXACTLY (in Q(zeta24)), and the edge polynomial sum_j e_{j,k-j} v^j is given exactly. *)
$dir = Global`pkgSP <> "/route2/vtrack/final/trule/tracker-v3/coefcert/";   (* package: the certificate's shipped copy data/route2/vtrack/final/trule/tracker-v3/coefcert (its data/ holds the shipped inputs); writes go to the same path under scripts/out/e6-iritani *)
ex = Global`pkgGet[$dir <> "data/e6-coef-exact.m"]; Ks = ex["K"]; B = ex["B"];
npass = 0; nfail = 0;
chk[name_, ok_, info_ : ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]);
z24 = Exp[I Pi/12];
Smi[m_, i_] := Smi[m, i] = Sum[B[[m + 1, M + Ks[[m + 1]] + 1]] If[i == 0, 1, M^i], {M, -Ks[[m + 1]], Ks[[m + 1]]}]/i!;
Do[Module[{L0 = cl[[1]], k = cl[[2]], labs = cl[[3]], e, low, edge, poly, rts, slopes},
   e[j_, i_] := Sum[Binomial[m, j] L0^(m - j) Smi[m, i], {m, j, 7}];
   low = Flatten[Table[If[i + j < k, {e[j, i]}, {}], {j, 0, 7}, {i, 0, k}], 2];
   chk["cluster " <> ToString[L0] <> " (k = " <> ToString[k] <> "): all " <> ToString[Length[low]] <> " coefficients e_{j,i} with i + j < k vanish EXACTLY",
    AllTrue[Flatten[low], # == 0 &]];
   edge = Table[e[j, k - j], {j, 0, k}];
   chk["cluster " <> ToString[L0] <> ": CONTROL: the edge coefficients e_{j,k-j} (j = 0..k) are not all zero, e_{k,0} != 0", AnyTrue[edge, # =!= ConstantArray[0, 8] &] && edge[[k + 1]] =!= ConstantArray[0, 8]];
   poly = Sum[(edge[[j + 1]] . (z24^Range[0, 7])) \[FormalV]^j, {j, 0, k}];
   Print["  edge polynomial (coordinates in zeta24^0..7, j = 0..k): ", edge];
   rts = \[FormalV] /. NSolve[poly == 0, \[FormalV], WorkingPrecision -> 40];
   slopes = {9.1102725 I, -18.2871871 I, -32.8230855 I, -372.1469873 I, 71.9862967 I, 29.0580935 I, 11.4558441 I}[[labs]];
   Print["  roots of the edge polynomial: ", N[rts, 10], ";  e6-def.wl slopes of the labels ", labs, ": ", slopes];
   chk["cluster " <> ToString[L0] <> ": the edge roots match the tracker's slopes (non-rigorous comparison, 1e-6)",
    AllTrue[slopes, Min[Abs[rts - #]]/Abs[#] < 10^-6 &]]],
  {cl, {{-2, 3, {1, 2, 3}}, {2, 4, {4, 5, 6, 7}}}}];
Print["checks passed ", npass, ", failed ", nfail];
