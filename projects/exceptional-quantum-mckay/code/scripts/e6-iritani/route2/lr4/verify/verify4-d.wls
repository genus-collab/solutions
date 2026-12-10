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
(* verify4-d.wls -- agent verify4: NUMERICAL SCAN (not a certificate) of the omitted condition "the string's own start lift jo:nStart is
   not on an edge that does not end at it", on the whole stage-1 grid (0, 20] (e6-ref.m, the continued logs), with the classes agent's bend
   lists (canonical on [5/4, 20]; before 5/4 the canonical lists restricted to the bends inserted before t: svClassesBends of the survey).
   For every string and every edge e >= 2 (edges not ending at the start): the distance of the start point to the closed edge, its minimum
   over the grid, and every grid step at which c = Im[(S - A) conj(B - A)] changes sign with the foot inside the edge (an insert of the start
   that the tracker, which excludes the start from every edge, would not see).  Also the same scan for ALL other obstacles as a control:
   the recorded classes inserts must show up as such sign changes. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/verify/verify4-lib.wl"];
Print["verify4-d.wls  ", DateString[], "  ", $Version];
sv = v4Scr <> "/route2/vtrack/survey/dev/";
Global`pkgGet[sv <> "e6-def.wl"]; Global`pkgGet[sv <> "survey-common.wl"];
ref = Global`pkgGet[sv <> "data/e6-ref.m"];
Print["  grid rows: ", Length[ref], ", t from ", ref[[1, 1]], " to ", ref[[-1, 1]]];
strs = VTDefStrings;
bendsAt[t_] := If[t >= 5/4, strs[[All, "canon"]], svClassesBends[Rationalize[t, 0]]];
posOf[ells_, {j_, n_}] := ells[[j]] + 2 Pi I n;
farOf[ells_, eb_, k0_] := Max[Log[50.] + Max[Re[ells]], Re[eb] + 1] + I Pi k0;
segDist[o_, a_, b_] := Module[{d = b - a, lam}, lam = Clip[Re[Conjugate[d] (o - a)]/Abs[d]^2, {0, 1}]; Abs[a + lam d - o]];
scan[] := Module[{rows = ref, out = <||>, flips = {}, prev = <||>},
   Do[Module[{t = rw[[1]], ells = rw[[2 ;; 8]] + I rw[[9 ;; 15]], bl = bendsAt[rw[[1]]]},
      Do[Module[{s = strs[[si]], jo, ns, k0, ids, V, S, nb},
         jo = s["jo"]; ns = s["nStart"]; k0 = s["k0"];
         ids = Join[{{jo, ns}}, bl[[si]][[All, 1]], {"far"}]; nb = Length[bl[[si]]];
         S = posOf[ells, {jo, ns}];
         V = Join[{S}, posOf[ells, #] & /@ bl[[si]][[All, 1]], {farOf[ells, S, k0]}];
         Do[If[ids[[e]] =!= {jo, ns} && ids[[e + 1]] =!= {jo, ns},
            Module[{A = V[[e]], B = V[[e + 1]], d, c, f, q, key},
             d = segDist[S, A, B]; c = Im[(S - A) Conjugate[B - A]]; f = Re[(S - A) Conjugate[B - A]]; q = Abs[B - A]^2;
             key = {s["label"], ids[[e]], ids[[e + 1]]};
             If[! KeyExistsQ[out, key] || d < out[key][[1]], out[key] = {d, t}];
             If[KeyExistsQ[prev, key] && Sign[prev[key][[1]]] != Sign[c] && (0 < f < q || 0 < prev[key][[2]] < prev[key][[3]]), AppendTo[flips, {key, prev[key][[4]], t}]];
             prev[key] = {c, f, q, t}]], {e, 1, nb + 1}]], {si, 7}]], {rw, rows}];
   {out, flips}];
{mins, flips} = scan[];
section["S1  the own start against the edges not ending at it (numerical, stage-1 grid)"];
Print["  (string, edge A -> B): min distance of the start over the grid (t at the min):"];
Do[Print["    T[", k[[1]], "] ", If[StringQ[k[[2]]], k[[2]], ToString[k[[2, 1]]] <> ":" <> ToString[k[[2, 2]]]], " -> ", If[StringQ[k[[3]]], k[[3]], ToString[k[[3, 1]]] <> ":" <> ToString[k[[3, 2]]]],
   "   ", NumberForm[mins[k][[1]], 4], "  (t = ", NumberForm[mins[k][[2]], 5], ")"], {k, SortBy[Keys[mins], mins[#][[1]] &]}];
Print["  sign changes of c with the foot inside (start crossing an edge): ", flips];
chk["no grid step shows the own start crossing an edge that does not end at it (numerical scan of (0, 20])", flips === {}];
chk["the minimum distance of the own start to those edges over (0, 20] is > 0.05 (numerical; reported for the tracker's review)", Min[mins[[All, 1]]] > 1/20];
section["S2  control: the same scan finds the recorded inserts (obstacle 4:1 into the strings near t = 0.03)"];
(* control: at the recorded insert of 4:1 into T[2] (t = 0.0287): with the bend list of the grid step BEFORE the insert, the obstacle 4:1
   crosses the edge start -> far between two grid rows: the scan logic (sign change with the foot inside) must see it *)
ctrlScan[] := Module[{rows = Select[ref, #[[1]] <= 0.2 &], prev = None, hit = False},
   Do[Module[{t = rw[[1]], ells = rw[[2 ;; 8]] + I rw[[9 ;; 15]], S, B, O, c, f, q},
      S = posOf[ells, {1, 0}]; B = farOf[ells, S, 1]; O = posOf[ells, {4, 1}];
      c = Im[(O - S) Conjugate[B - S]]; f = Re[(O - S) Conjugate[B - S]]; q = Abs[B - S]^2;
      If[prev =!= None && Sign[prev[[1]]] != Sign[c] && (0 < f < q || 0 < prev[[2]] < prev[[3]]), hit = t];
      prev = {c, f, q}], {rw, rows}];
   hit];
Module[{h = ctrlScan[]}, ctrl["the scan logic detects the insert of 4:1 into the straight string of 2 (recorded at t = 0.0287): found at t = " <> ToString[h], NumericQ[h] && Abs[h - 0.0287] < 0.01]];
summaryExit[];
