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
(* global-d.wls (agent "global", 29 Sep 2026): the degenerate crossings (target-c: 20 of type 1/t, 1 of type all orders) against the numerical
   frame of global-c (t = 10).  For each degenerate crossing whose side changes the row of C_derived (global-a), the alternative side must predict a
   root that differs from the NUMERICAL root at some mid-annulus sample; the side taken from target-c must agree at all samples.
   Symbolic rules + the stored global-c samples; no new numerics. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
scr = Global`pkgSP;
myDir = scr <> "/route2/lr/global";
Print["global-d.wls  ", DateString[]];
Global`pkgGet[myDir <> "/global-lib.wl"];
gt = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-geometry-table.m"]; tab = gt["table"];
cd = Global`pkgGet[myDir <> "/data/global-Cderived.m"]; labels = cd["labels"];
dictDer = Association[Table[l -> <|"eps" -> cd["epsDerived"][l], "N" -> If[l === "1", 0, 3]|>, {l, labels}]];
tagOf = <|"2" -> "2", "2''" -> "2pp", "2'" -> "2p", "1" -> "1", "1'" -> "1p", "1''" -> "1pp", "3" -> "3"|>;
num = Association[Table[l -> Global`pkgGet[myDir <> "/data/global-c-" <> tagOf[l] <> "-t10.m"], {l, labels}]];
predAt[d_, smp_] := If[smp["m"] === "far", d["gammaEnd"], predGamma[d, smp["edge"], smp["m"]]];
nMismatch[d_, l_] := Count[Select[num[l]["samples"], #["ok"] &], smp_ /; predAt[d, smp] =!= num[l]["sign"] smp["winvA"]];
modTab[l_, i_, j_] := Module[{t2 = tab, rec, cr}, rec = t2[l]; cr = rec["crossings"]; cr[[i, 2, j, 3]] += 2; cr[[i, 2, j, 4]] += 2;
   rec["crossings"] = cr; t2[l] = rec; t2];
chk["the stored numerical samples (global-c, t = 10) agree with the rules at every sample for all seven thimbles (eps derived)",
  AllTrue[labels, nMismatch[deriveRow[#, tab, dictDer], #] == 0 &]];
rows = {};
Do[Module[{cr = tab[l]["crossings"], d0 = deriveRow[l, tab, dictDer]},
   Do[Do[If[cr[[i, 2, j, 5]] =!= "regular",
      Module[{d2 = deriveRow[l, modTab[l, i, j], dictDer], rowCh, nm},
       rowCh = Simplify[d2["row"] - d0["row"]] =!= Table[0, 7]; nm = nMismatch[d2, l];
       AppendTo[rows, {l, i, cr[[i, 2, j, 1]], cr[[i, 2, j, 5]], rowCh, nm}];
       Print["  T[", l, "] edge ", i, " level ", cr[[i, 2, j, 1]], " (", cr[[i, 2, j, 5]], "): other side changes the row: ", rowCh,
        ";  other side disagrees with the numerical root at ", nm, " samples"]]], {j, Length[cr[[i, 2]]]}], {i, Length[cr]}]], {l, labels}];
chk["every degenerate crossing whose side matters for C is confirmed by the numerical frame at t = 10 (the other side is contradicted at >= 1 sample)",
  AllTrue[Select[rows, #[[5]] &], #[[6]] > 0 &]];
Print["  row-relevant degenerate crossings: ", Count[rows[[All, 5]], True], " of ", Length[rows], ";  numerically discriminated: ", Count[rows, r_ /; r[[6]] > 0]];
ctrl["moving a REGULAR crossing (T[3], edge 1, level 39) to the next gap is contradicted by the numerical frame",
  nMismatch[deriveRow["3", modTab["3", 1, 1], dictDer], "3"] > 0];
Global`pkgPut[rows, myDir <> "/data/global-d.m"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
