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
(* target-b3.wls (agent "target", 29 Sep 2026): follow-up of the FAILED check B3 of target-b.wls (per-thimble fit = R^{-1} per-ray fit to 1e-35 at 60-digit
   fixed precision: deviation 5.1e-33).  Hypothesis to test: the deviation is the roundoff of 60-digit least squares with an ill-conditioned design matrix
   (the identity is exact in exact arithmetic).  Test: the same comparison with the same threshold 1e-35 at working precision PR = 60 (repeat), 90 and 120
   (inputs padded with SetPrecision: the identity holds for any inputs, so padding is legitimate for this code check); the condition number of the scaled
   design matrix is printed.  The threshold is NOT changed: the check passes only if the 120-digit comparison is below 1e-35. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 1}]] <> "e" <> ToString[ex]]]];
scr = Global`pkgSP;
dir = scr <> "/route2/lr/target"; dataDir = dir <> "/data";
Print["target-b3.wls  ", DateString[], "  ", $Version];
tg = Global`pkgGet[dataDir <> "/e6lr-target.m"]; Rsym = tg["R"];
fx = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"]; {lamP, lamC} = {"lamP", "lamC"} /. fx;
hV = -1/50 - I; dd = {1, 1, 1, 2, 3, 4};
rp = Global`pkgGet[scr <> "/route2/prod/main-results/data/e6-ray-periods.m"]; perRay = "perRay" /. rp;
grid = Range[5, 80]/4; idx = Flatten[Position[grid, _?(# >= 8 &)]]; ts = grid[[idx]];
PiT = Table[Table[("samples" /. perRay[[k + 1]])[[i]]["period"], {k, 0, 6}], {i, idx}];
Ep = (hV/2) (# . dd) & /@ lamP; EC = (hV/2) (lamC . dd);
basisFns[m_] := Join[Table[With[{e = Ep[[j]] - m}, Function[t, Exp[e t]]], {j, 5}], {With[{e = EC - m}, Function[t, Exp[e t]]], With[{e = EC - m}, Function[t, t Exp[e t]]]}];
fX = Join @@ Table[basisFns[m], {m, 0, 4}];
run[PR_] := Block[{$MinPrecision = PR, $MaxPrecision = PR}, Module[{sc, Phi, RiN, TT, rayRows, thRows, dev, sv},
    sc = N[Exp[-Re[EC] ts], PR]; Phi = N[Table[sc[[i]] f[ts[[i]]], {i, Length[ts]}, {f, fX}], PR];
    RiN = Inverse[N[Rsym /. q -> Exp[I Pi hV], PR]];
    TT = Table[RiN . SetPrecision[PiT[[i]], PR], {i, Length[ts]}];
    rayRows = Table[LeastSquares[Phi, SetPrecision[sc PiT[[All, k]], PR]], {k, 7}];
    thRows = Table[LeastSquares[Phi, SetPrecision[sc TT[[All, b]], PR]], {b, 7}];
    dev = Max[Table[Max[Abs[(RiN . rayRows)[[b]] - thRows[[b]]]]/Max[Abs[thRows[[b]]]], {b, 7}]];
    sv = SingularValueList[Phi]; {dev, Max[sv]/Min[sv]}]];
res = Table[Module[{r = run[p]}, Print["  PR = ", p, ": max per-row relative difference ", e2[r[[1]]], ";  condition number of the scaled design matrix ", e2[r[[2]]], tm[]]; {p, r}], {p, {60, 90, 120}}];
chk["at PR = 60 the deviation of target-b.wls is reproduced (above 1e-35): the FAIL there is not a fluke of that run", res[[1, 2, 1]] > 10^-35];
chk["the deviation falls with the working precision (PR 60 -> 90 -> 120), as roundoff does", res[[1, 2, 1]] > res[[2, 2, 1]] > res[[3, 2, 1]]];
chk["at PR = 120 the per-thimble fit equals R^{-1} times the per-ray fit to the ORIGINAL threshold 1e-35", res[[3, 2, 1]] < 10^-35];
Print["SUMMARY  checks: ", nPass, " passed, ", nFail, " failed", tm[]];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
