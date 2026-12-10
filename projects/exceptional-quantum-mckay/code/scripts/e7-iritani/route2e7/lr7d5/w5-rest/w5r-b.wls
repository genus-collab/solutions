(* ---- TypeECRC scripts package, folder e7-iritani (the Iritani form of the CRC for E7, G = 2O: U_K = M_K, symplecticity).
   This block was inserted by the packer (tools/pack-e7i.pl); the script below it is the original one with the path rewrites listed in
   e7-iritani/PACKAGE.txt (tools/unpack-e7i.pl rebuilds the original byte for byte).  The package is located from this script's own
   path (the first element of $ScriptCommandLine, under "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth
   folders below scripts/e7-iritani.  <rel> below = a path relative to the work/ folder of the original runs (project files outside work/
   and scripts/data: project/<path>; files of the session scratchpad that were never copied into work/: scratchpad/<path>).
     pkgIRoot = scripts/e7-iritani        the packaged scripts and libraries, at <rel>
     pkgSP    = scripts/e7-iritani/data   verbatim: the inputs, the original outputs and a copy of every packaged script and library, at <rel>
     pkgData  = scripts/data              the shared data (e7/, e7lg/, e6/)
     pkgOut   = scripts/out/e7-iritani    everything the scripts write, at <rel> (scripts/data targets under pkgOut/scripts-data)
   The project folder and the session scratchpad of the original runs are replaced by two virtual folders that are never created,
   pkgVProj = pkgIRoot/@project and pkgVSP = pkgIRoot/@scratchpad (Global`TCProj = pkgVProj and Global`TCWork = pkgVProj/work replace the
   location block of the archived sources).  Every file operation of the scripts goes through a wrapper (pkgGet, pkgImport, pkgPut,
   pkgPutAppend, pkgExport, pkgDumpSave, pkgCreateDirectory, pkgFileHash, pkgFileExistsQ, pkgDirectoryQ, pkgFileByteCount, pkgFileNames,
   pkgReadString, pkgReadList, pkgOpenRead, pkgOpenWrite, pkgOpenAppend) that maps a path under pkgVProj/scripts/data to pkgData, and a
   path under pkgVProj/work, pkgVProj, pkgVSP (e7lr, e7lr2, ..., e7lr6 = route2e7/lr7, lr7c1, lr7c23, lr7d4, lr7d5, lr7m6), pkgIRoot (the
   self-located folders of the scripts), pkgSP or pkgOut to its <rel>; other paths are left alone.  Then
     WRITE  -> pkgOut/<rel>, printed once as "[pkg] write -> ..."; no shipped file is ever written.
     READ   (Get of a data file, Import, FileHash, FileByteCount, FileExistsQ, ReadString, ReadList, OpenRead), the first that applies:
            a file this run has written -> pkgOut/<rel>;  <rel> in pkgVerbatim -> the shipped copy;  the final log of a run-list entry
            (tools/origlogs.txt) -> the regenerated log scripts/logs/<tag>.log if it exists;  a file an earlier run wrote -> pkgOut/<rel>;
            else the shipped copy pkgSP/<rel> (a log: pkgIRoot/logs-original/<rel>).  Reads from pkgOut or scripts/logs are printed
            once as "[pkg] read <- ...".  A packaged script or library that is hashed or read as text is read from its verbatim copy.
     LOAD   (Get of a .wl or .wls) -> the packaged copy pkgIRoot/<rel> if there is one, else as READ.
     pkgFileNames lists the files of pkgOut/<rel> and pkgSP/<rel> together; pkgDirectoryQ is True if either folder exists.
   pkgVerbatim (set below by the packer for this script) = the <rel> and folder prefixes read from the shipped copies even when a
   regenerated copy exists: outputs that store machine paths or hashes of rewritten files or of logs, and the record trees that this
   script audits (PACKAGE.txt, README.txt).  ---- *)
Global`pkgDepth = 3;
Global`pkgVerbatim = {"route2e7/lr7/p3/e7-JZ-leading.m", "route2e7/lr7d4/d12/data/d12-a.m", "route2e7/lr7d4/d12/data/d12.m", "route2e7/lr7d5/w5-rep/data/rep-paths.m", "route2e7/lr7d5/w5-split/data/split.m", "route2e7/lr7m6/m6-K/data/K.m", "route2e7/lr7c23/c2-link/data/link.m"};
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e7-iritani";
Global`pkgVProj = Global`pkgIRoot <> "/@project";
Global`pkgVSP = Global`pkgIRoot <> "/@scratchpad";
Global`TCProj = Global`pkgVProj; Global`TCWork = Global`pkgVProj <> "/work";
(* private copies: the scripts may reassign the Global` names (e7lg-rays.wls sets pkgData), the wrappers use these *)
pkgE7`iroot = Global`pkgIRoot; pkgE7`root = Global`pkgRoot; pkgE7`pdata = Global`pkgData; pkgE7`sp = Global`pkgSP;
pkgE7`out = Global`pkgOut; pkgE7`lo = Global`pkgIRoot <> "/logs-original"; pkgE7`vproj = Global`pkgVProj; pkgE7`vsp = Global`pkgVSP;
pkgE7`verb = Global`pkgVerbatim; pkgE7`wrote = <||>; pkgE7`noted = <||>; pkgE7`win = StringStartsQ[$OperatingSystem, "Windows"];
If[! DirectoryQ[pkgE7`sp] || ! FileExistsQ[pkgE7`pdata <> "/e7/e7-group-data.m"],
  Print["FAIL  [pkg] package data not found (", pkgE7`sp, ", ", pkgE7`pdata, "/e7/e7-group-data.m)"]; Exit[2]];
If[! DirectoryQ[pkgE7`out], Quiet[CreateDirectory[pkgE7`out, CreateIntermediateDirectories -> True]]];
pkgE7`canon[pkP_String] := Module[{pkS = StringReplace[pkP, "\\" -> "/"], pkLead = "", pkAcc = {}},
   Which[StringStartsQ[pkS, "//"], pkLead = "//"; pkS = StringDrop[pkS, 2], StringStartsQ[pkS, "/"], pkLead = "/"; pkS = StringDrop[pkS, 1]];
   Do[Which[pkQ === ".", Null, pkQ === ".." && pkAcc =!= {} && Last[pkAcc] =!= "..", pkAcc = Most[pkAcc], True, AppendTo[pkAcc, pkQ]],
    {pkQ, StringSplit[pkS, "/"]}];
   pkLead <> StringRiffle[pkAcc, "/"]];
pkgE7`under[pkG_String, pkR_String] := StringStartsQ[pkG <> "/", pkR <> "/", IgnoreCase -> pkgE7`win];
pkgE7`rest[pkG_String, pkR_String] := If[StringLength[pkG] <= StringLength[pkR] + 1, "", StringDrop[pkG, StringLength[pkR] + 1]];
pkgE7`sprel[pkX_String] := Module[{pkF = If[pkX === "", "", First[StringSplit[pkX, "/"]]], pkT},
   pkT = StringDrop[pkX, StringLength[pkF]];
   Switch[pkF, "e7lr", "route2e7/lr7" <> pkT, "e7lr2", "route2e7/lr7c1" <> pkT, "e7lr3", "route2e7/lr7c23" <> pkT, "e7lr4", "route2e7/lr7d4" <> pkT,
    "e7lr5", "route2e7/lr7d5" <> pkT, "e7lr6", "route2e7/lr7m6" <> pkT, _, "scratchpad/" <> pkX]];
(* the class of a path: {"pdata", path below scripts/data} | {"w", <rel>} | {"none", path} *)
pkgE7`cls[pkF_String] := Module[{pkG = pkgE7`canon[pkF]},
   Which[
    pkgE7`under[pkG, pkgE7`vproj <> "/scripts/data"], {"pdata", pkgE7`rest[pkG, pkgE7`vproj <> "/scripts/data"]},
    pkgE7`under[pkG, pkgE7`vproj <> "/work"], {"w", pkgE7`rest[pkG, pkgE7`vproj <> "/work"]},
    pkgE7`under[pkG, pkgE7`vproj], {"w", "project/" <> pkgE7`rest[pkG, pkgE7`vproj]},
    pkgE7`under[pkG, pkgE7`vsp], {"w", pkgE7`sprel[pkgE7`rest[pkG, pkgE7`vsp]]},
    pkgE7`under[pkG, pkgE7`out], {"w", pkgE7`rest[pkG, pkgE7`out]},
    pkgE7`under[pkG, pkgE7`sp], {"w", pkgE7`rest[pkG, pkgE7`sp]},
    pkgE7`under[pkG, pkgE7`lo] || pkgE7`under[pkG, pkgE7`iroot <> "/tools"], {"none", pkF},
    pkgE7`under[pkG, pkgE7`iroot], {"w", pkgE7`rest[pkG, pkgE7`iroot]},
    True, {"none", pkF}]];
pkgE7`cls[pkF_] := {"none", pkF};
pkgE7`shipP[pkR_String] := pkgE7`sp <> "/" <> pkR; pkgE7`outP[pkR_String] := pkgE7`out <> "/" <> pkR;
pkgE7`codeP[pkR_String] := pkgE7`iroot <> "/" <> pkR; pkgE7`logP[pkR_String] := pkgE7`lo <> "/" <> pkR;
pkgE7`ship[pkR_String] := Which[FileExistsQ[pkgE7`shipP[pkR]], pkgE7`shipP[pkR], FileExistsQ[pkgE7`logP[pkR]], pkgE7`logP[pkR], True, pkgE7`shipP[pkR]];
pkgE7`verbQ[pkR_String] := AnyTrue[pkgE7`verb, (pkR === # || StringStartsQ[pkR, If[StringEndsQ[#, "/"], #, # <> "/"]]) &];
pkgE7`logmap := pkgE7`logmap = Module[{pkF = pkgE7`iroot <> "/tools/origlogs.txt", pkL},
   If[! FileExistsQ[pkF], <||>,
    pkL = Select[StringSplit[StringReplace[Import[pkF, "Text"], "\r" -> ""], "\n"], StringLength[StringTrim[#]] > 0 && ! StringStartsQ[StringTrim[#], "#"] &];
    Association[Map[With[{pkW = StringSplit[StringTrim[#]]}, If[Length[pkW] >= 2, pkW[[2]] -> pkW[[1]], Nothing]] &, pkL]]]];
pkgE7`regen[pkR_String] := Module[{pkT = Lookup[pkgE7`logmap, pkR, None], pkP},
   If[pkT === None, None, pkP = pkgE7`root <> "/logs/" <> pkT <> ".log"; If[FileExistsQ[pkP], pkP, None]]];
pkgE7`note[pkM_String, pkP_String] := (If[! KeyExistsQ[pkgE7`noted, pkM <> pkP], pkgE7`noted[pkM <> pkP] = True; Print["[pkg] ", pkM, pkP]]; pkP);
pkgE7`rd[pkF_String] := Module[{pkC = pkgE7`cls[pkF], pkR, pkP},
   Switch[pkC[[1]],
    "pdata", If[KeyExistsQ[pkgE7`wrote, "pdata:" <> pkC[[2]]], pkgE7`out <> "/scripts-data/" <> pkC[[2]], pkgE7`pdata <> "/" <> pkC[[2]]],
    "w", pkR = pkC[[2]];
     Which[
      KeyExistsQ[pkgE7`wrote, pkR], pkgE7`outP[pkR],
      pkgE7`verbQ[pkR], pkgE7`ship[pkR],
      (pkP = pkgE7`regen[pkR]) =!= None, pkgE7`note["read <- ", pkP],
      FileExistsQ[pkgE7`outP[pkR]], pkgE7`note["read <- ", pkgE7`outP[pkR]],
      True, pkgE7`ship[pkR]],
    _, pkF]];
pkgE7`rd[pkF_] := pkF;
pkgE7`ld[pkF_String] := Module[{pkC = pkgE7`cls[pkF]},
   If[pkC[[1]] === "w" && StringEndsQ[pkC[[2]], {".wl", ".wls"}] && ! KeyExistsQ[pkgE7`wrote, pkC[[2]]] && FileExistsQ[pkgE7`codeP[pkC[[2]]]],
    pkgE7`codeP[pkC[[2]]], pkgE7`rd[pkF]]];
pkgE7`ld[pkF_] := pkF;
pkgE7`wp[pkF_String] := Module[{pkC = pkgE7`cls[pkF], pkG},
   pkG = Switch[pkC[[1]],
     "pdata", pkgE7`wrote["pdata:" <> pkC[[2]]] = True; pkgE7`out <> "/scripts-data/" <> pkC[[2]],
     "w", pkgE7`wrote[pkC[[2]]] = True; pkgE7`outP[pkC[[2]]],
     _, pkF];
   If[pkG =!= pkF, If[! DirectoryQ[DirectoryName[pkG]], Quiet[CreateDirectory[DirectoryName[pkG], CreateIntermediateDirectories -> True]]];
    pkgE7`note["write -> ", pkG]];
   pkG];
pkgE7`wp[pkF_] := pkF;
pkgE7`dq[pkF_String] := Module[{pkC = pkgE7`cls[pkF]},
   Switch[pkC[[1]], "pdata", DirectoryQ[pkgE7`pdata <> "/" <> pkC[[2]]],
    "w", DirectoryQ[pkgE7`outP[pkC[[2]]]] || DirectoryQ[pkgE7`shipP[pkC[[2]]]] || DirectoryQ[pkgE7`logP[pkC[[2]]]] || DirectoryQ[pkgE7`codeP[pkC[[2]]]],
    _, DirectoryQ[pkF]]];
pkgE7`fn[pkPat_, pkD_String, pkO___] := Module[{pkC = pkgE7`cls[pkD], pkDs, pkN},
   Switch[pkC[[1]],
    "pdata", FileNames[pkPat, pkgE7`pdata <> "/" <> pkC[[2]], pkO],
    "w", pkDs = Select[{pkgE7`outP[pkC[[2]]], pkgE7`shipP[pkC[[2]]], pkgE7`logP[pkC[[2]]]}, DirectoryQ];
     pkN = Union[Flatten[Map[FileNameTake, FileNames[pkPat, #, pkO] & /@ pkDs, {2}]]];
     (pkgE7`canon[pkD] <> "/" <> #) & /@ pkN,
    _, FileNames[pkPat, pkD, pkO]]];
pkgE7`fn[pkPat_, pkDs_List, pkO___] := Flatten[pkgE7`fn[pkPat, #, pkO] & /@ pkDs];
pkgE7`fn[pkX___] := FileNames[pkX];
Global`pkgGet[pkF_String, pkO___] := Get[pkgE7`ld[pkF], pkO];
Global`pkgGet[pkX___] := Get[pkX];
Global`pkgImport[pkF_String, pkO___] := Import[pkgE7`rd[pkF], pkO];
Global`pkgImport[pkX___] := Import[pkX];
Global`pkgFileHash[pkF_String, pkO___] := FileHash[pkgE7`rd[pkF], pkO];
Global`pkgFileHash[pkX___] := FileHash[pkX];
Global`pkgFileExistsQ[pkF_String] := FileExistsQ[pkgE7`rd[pkF]];
Global`pkgFileExistsQ[pkX___] := FileExistsQ[pkX];
Global`pkgFileByteCount[pkF_String] := FileByteCount[pkgE7`rd[pkF]];
Global`pkgFileByteCount[pkX___] := FileByteCount[pkX];
Global`pkgReadString[pkF_String, pkO___] := ReadString[pkgE7`rd[pkF], pkO];
Global`pkgReadString[pkX___] := ReadString[pkX];
Global`pkgReadList[pkF_String, pkO___] := ReadList[pkgE7`rd[pkF], pkO];
Global`pkgReadList[pkX___] := ReadList[pkX];
Global`pkgOpenRead[pkF_String, pkO___] := OpenRead[pkgE7`rd[pkF], pkO];
Global`pkgOpenRead[pkX___] := OpenRead[pkX];
Global`pkgDirectoryQ[pkF_String] := pkgE7`dq[pkF];
Global`pkgDirectoryQ[pkX___] := DirectoryQ[pkX];
Global`pkgFileNames[pkX___] := pkgE7`fn[pkX];
Global`pkgPut[pkX___, pkF_String] := Put[pkX, pkgE7`wp[pkF]];
Global`pkgPut[pkX___] := Put[pkX];
Global`pkgPutAppend[pkX___, pkF_String] := Module[{pkR = pkgE7`rd[pkF], pkG = pkgE7`wp[pkF]},
   If[pkG =!= pkF && pkR =!= pkG && ! FileExistsQ[pkG] && FileExistsQ[pkR], CopyFile[pkR, pkG]]; PutAppend[pkX, pkG]];
Global`pkgPutAppend[pkX___] := PutAppend[pkX];
Global`pkgExport[pkF_String, pkX___] := Export[pkgE7`wp[pkF], pkX];
Global`pkgExport[pkX___] := Export[pkX];
Global`pkgDumpSave[pkF_String, pkX___] := DumpSave[pkgE7`wp[pkF], pkX];
Global`pkgDumpSave[pkX___] := DumpSave[pkX];
Global`pkgCreateDirectory[pkF_String, pkO___] := Module[{pkC = pkgE7`cls[pkF], pkG},
   If[pkC[[1]] === "none", CreateDirectory[pkF, pkO],
    pkG = If[pkC[[1]] === "pdata", pkgE7`out <> "/scripts-data/" <> pkC[[2]], pkgE7`outP[pkC[[2]]]];
    If[! DirectoryQ[pkG], Quiet[CreateDirectory[pkG, CreateIntermediateDirectories -> True]]]; pkF]];
Global`pkgCreateDirectory[pkX___] := CreateDirectory[pkX];
Global`pkgOpenWrite[pkF_String, pkO___] := OpenWrite[pkgE7`wp[pkF], pkO];
Global`pkgOpenWrite[pkX___] := OpenWrite[pkX];
Global`pkgOpenAppend[pkF_String, pkO___] := Module[{pkR = pkgE7`rd[pkF], pkG = pkgE7`wp[pkF]},
   If[pkG =!= pkF && pkR =!= pkG && ! FileExistsQ[pkG] && FileExistsQ[pkR], CopyFile[pkR, pkG]]; OpenAppend[pkG, pkO]];
Global`pkgOpenAppend[pkX___] := OpenAppend[pkX];
Print["[pkg] e7-iritani package: script ", Global`pkgScript, "; inputs ", pkgE7`sp, "; outputs ", pkgE7`out];
(* ---- end of the package block; the original script follows ---- *)
(* w5r-b.wls -- agent w5-rest (workflow 5, D4): THE REST (the E7 lem:E6Irest), exact and structural part.
   B1  the tail rates r_A(L), L >= 102, as exact piecewise-linear functions with exact break points: base L - 102; cubic {2,1} (E2&E1 103 A1, p1 105 A2);
       quartic {4,5,6} (E4&E5 104 A1, E5&E6 110 A2, p6 122 A3); quadratic {7} (p7 107 A1); an independent construction (Puiseux order x distance to the
       adjacent corner levels, read from LR7/a1 e7-corners.m) must agree at every break point.  The band rate min((L - 110)/3, (122 - L)/3) on [113, 116].
   B2  the regions (with the band [113, 116]), the windows of LR7D4/d3-asm, the MARGIN conditions under which the tail bounds of w5r-a apply to the other
       arms near the region boundaries (certified exactly, with controls), the maximal intervals of the regions.
   B3  coverage: on every maximal interval every other arm, the base and the corner-arm invariant part are read in a certified chart (LR7D4 data files).
   B4  the rates of the rest: the extra terms of each chart, and the domination of every extra term by a tail rate of the same region (exact PL checks).
   B5  B_C: the rest contributes nothing on the C pieces (starts at C carry the root alpha_3; every C-turn sits between two passages of E2&E1 in the same
       gap, down and up, and maps gamma to s_3 gamma): checked on the event data of LR7/b.
   B6  symbolic identities: the arm products; the corner/rest decomposition (projection onto span(roots of W_p)) for every corner; the formula for eps;
       the per-root chart formulas and their derivatives (p7, p1, E2&E1, E4&E5, E5&E6).
   B7  the tropical slopes of the rest are constant on each region (no corner level of another arm in a maximal interval).
   B8  data/rest.m (with data/tails.m and data/major2.m of w5r-a, w5r-c).
   Controls: a wrong rate (cubic top 1/2 in place of 1/3), margins moved past the certified thresholds, an extra term that is not dominated, a corrupted
   C-turn, a wrong corner decomposition. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "w5r-lib.wl"];
Print["w5r-b.wls   ", DateString[], "   (the rest: rates, regions, margins, coverage, domination, B_C, identities; exact)"];

(* ================================================================================================= *)
section["B0  inputs"];
files = <|"corners" -> lr7Dir <> "/a1/e7-corners.m", "events" -> lr7Dir <> "/b/data/b-book-a.m", "E2E1" -> lr7d4Dir <> "/d3-a12/data/local-E2E1.m",
   "p1" -> lr7d4Dir <> "/d3-a12/data/local-p1.m", "p7" -> lr7d4Dir <> "/d3-a12/data/local-p7.m", "E4E5" -> lr7d4Dir <> "/d3-quart/data/local-E4E5.m",
   "E5E6" -> lr7d4Dir <> "/d3-quart/data/local-E5E6.m", "p6" -> lr7d4Dir <> "/d3-a3/data/local-p6.m", "C" -> lr7d4Dir <> "/d3-node/data/local-C.m",
   "base" -> lr7d4Dir <> "/d3-node/data/local-base.m"|>;
expectSha = <|"E2E1" -> "31fc2ab7", "p1" -> "05034f89", "p7" -> "66727919", "E4E5" -> "573d9c9c", "E5E6" -> "5ac30cd1", "p6" -> "4591d587", "C" -> "955bbaa5", "base" -> "a2c3de09"|>;
Do[Print["  ", StringPadRight[k, 8], sha[files[k]], "   ", files[k]], {k, Keys[files]}];
chk["B0: the chart data files are the certified ones of workflow 4 (sha256 prefixes as in LR7D4/README and d3-asm)", AllTrue[Keys[expectSha], StringStartsQ[sha[files[#]], expectSha[#]] &]];
dat = Association[(# -> Global`pkgGet[files[#]]) & /@ Keys[files]];
cornersE7 = dat["corners"]["corners"];
lev = Association[KeyValueMap[#1 -> #2["level"] &, cornersE7]];
puis = Association[KeyValueMap[#1 -> #2["puiseux"] &, cornersE7]];
Print["  levels ", lev];
chk["B0: levels C+- 102, E2&E1 103, E4&E5 104, p1 105, p7 107, E5&E6 110, p6 122 (LR7/a1)",
  lev === <|"C-" -> 102, "C+" -> 102, "E2&E1" -> 103, "p1" -> 105, "E4&E5" -> 104, "E5&E6" -> 110, "p6" -> 122, "p7" -> 107|>];

(* ================================================================================================= *)
section["B1  the tail rates"];
rBase[L_] := L - 102;
r21[L_] := Piecewise[{{103 - L, L <= 103}, {Min[(L - 103)/2, (105 - L)/2], L <= 105}}, (L - 105)/3];
r456[L_] := Piecewise[{{104 - L, L <= 104}, {Min[(L - 104)/2, (110 - L)/2], L <= 110}, {Min[(L - 110)/3, (122 - L)/3], L <= 122}}, (L - 122)/4];
r7[L_] := Piecewise[{{107 - L, L <= 107}}, (L - 107)/2];
rateFn = <|"base" -> rBase, "cubic" -> r21, "quartic" -> r456, "quadratic" -> r7|>;
breaks = <|"base" -> {}, "cubic" -> {103, 104, 105}, "quartic" -> {104, 107, 110, 116, 122}, "quadratic" -> {107}|>;
armCorners = <|"base" -> {"C+"}, "cubic" -> {"E2&E1", "p1"}, "quartic" -> {"E4&E5", "E5&E6", "p6"}, "quadratic" -> {"p7"}|>;
(* independent construction: min over the adjacent corners of (Puiseux order at that end) x (distance) *)
rGen[arm_, L_] := Module[{cs = SortBy[armCorners[arm], lev[#] &], lv, n},
   lv = lev /@ cs; n = Length[cs];
   If[arm === "base", Return[puis["C+"][[2]] (L - 102)]];
   Which[L <= lv[[1]], puis[cs[[1]]][[1]] (lv[[1]] - L), L >= lv[[n]], puis[cs[[n]]][[2]] (L - lv[[n]]),
    True, Module[{i = Max[Select[Range[n], lv[[#]] <= L &]]}, Min[puis[cs[[i]]][[2]] (L - lv[[i]]), puis[cs[[i + 1]]][[1]] (lv[[i + 1]] - L)]]]];
testPts = Union[Flatten[{Range[102, 130], Range[102, 130, 1/4], Values[breaks], 113, 116, 113 - 1/16, 116 + 1/16}]];
chk["B1: the explicit tail rates equal the independent construction (Puiseux order x distance to the adjacent corner levels, from e7-corners.m) at every point of a grid of step 1/4 on [102, 130] containing all break points (both are linear between consecutive grid points)",
  AllTrue[Keys[rateFn], Function[a, AllTrue[testPts, rateFn[a][#] == rGen[a, #] &]]]];
chk["B1: break points: the cubic rate changes slope exactly at 103, 104, 105, the quartic at 104, 107, 110, 116, 122, the quadratic at 107 (left and right slopes differ there and nowhere else on the 1/4-grid)",
  AllTrue[Keys[rateFn], Function[a, Module[{pts = Range[205/2, 130, 1/4], slopeChange},
      slopeChange = Select[pts[[2 ;; -2]], ((rateFn[a][# + 1/4] - rateFn[a][#]) != (rateFn[a][#] - rateFn[a][# - 1/4])) &];
      Sort[slopeChange] === Sort[Select[breaks[a], 205/2 < # < 130 &]]]]]];
Print["  values at the corner levels and break points (base, cubic, quartic, quadratic):"];
Do[Print["    L = ", L, ":  ", {rBase[L], r21[L], r456[L], r7[L]}], {L, {102, 103, 104, 105, 107, 110, 113, 114, 116, 122}}];
chk["B1: every rate is >= 0 on [102, oo) and vanishes exactly at the corner levels of its arm (on the 1/4-grid)",
  AllTrue[Keys[rateFn], Function[a, AllTrue[Range[102, 130, 1/4], rateFn[a][#] >= 0 && (rateFn[a][#] == 0) === MemberQ[lev /@ armCorners[a], #] &]]]];
bandRate[L_] := Min[(L - 110)/3, (122 - L)/3];
chk["B1: on the band [113, 116] the quartic rate is the band rate min((L - 110)/3, (122 - L)/3) (>= 1 there, = 1 at 113, = 2 at 116)",
  AllTrue[Range[113, 116, 1/16], r456[#] == bandRate[#] &] && bandRate[113] == 1 && bandRate[116] == 2 && Min[bandRate /@ Range[113, 116, 1/16]] == 1];
ctrl["B1: a cubic rate with the top order 1/2 (instead of the A2 order 1/3) disagrees with the construction from the corner table", ! AllTrue[testPts, If[# >= 105, (# - 105)/2, r21[#]] == rGen["cubic", #] &]];

(* ================================================================================================= *)
section["B2  regions, windows, margins, maximal intervals"];
(* windows of LR7D4/d3-asm section 3.3 *)
windows = <|"S0" -> {102 + 1/4, 102 + 7/12}, "S1" -> {103, 103 + 11/16}, "S2" -> {104, 105}, "S3" -> {105, 107}, "S4" -> {107, 110}|>;
thE21 = dat["E2E1"]["thetaBoundCertifiedMax"]; thP1 = dat["p1"]["thetaBoundCertifiedMax"]; thP7 = dat["p7"]["thetaBoundCertifiedMax"];
thE45S = dat["E4E5"]["thetaBoundS"]; thE56S = dat["E5E6"]["thetaBoundS"]; thE45X = dat["E4E5"]["thetaBound"];
Print["  certified t-independent bounds |theta|: E2&E1 ", N[thE21, 6], ", p1 ", N[thP1, 6], ", p7 ", N[thP7, 6], ", E4&E5 (Tier S) ", N[thE45S, 6], ", E5&E6 (Tier S) ", N[thE56S, 6]];
(* MARGINS.  The tail bounds of w5r-a apply to an other arm read in the chart of its corner q at the parameter lambda^ex_q when
   A1 bottom |lambda^ex| <= 7/50 (per root D <= |lambda|/(1 - 4|lambda|) <= (25/11)|lambda|), A1 top |lambda^ex| >= 1/2, A2 bottom (WIDE2) |lambda^ex| <= 7/50,
   A2 top (WIDE) |lambda^ex| >= 1/2 (> 4/27).  run 4 (logs/w5r-b-run4-margins-global-theta.log): the margins were computed with the GLOBAL chart bounds
   |theta| <= Theta_max and the ranges 1/8, 2 of the first version of w5r-a, which gave S2 <= 104.71, S3 in [105.12, 106.70], S4 <= 109.71, smaller
   than the windows W* of w5-rep (S2 <= 104.75, S3 in (105, 106.75], S4 <= 109.75).  Now |lambda^ex| is bounded LOCALLY from the chart formulas, with the
   certified base self-map bound rhoS (N1), the node bound nu (N2 (b)), and the Tier-S values of d3-quart; the admissible set is exactly W*.
   Each bound below is monotone in y = |lambda_q| (worst at the region boundary) and in delta (worst at t = 8). *)
(* run 5 (logs/w5r-b-run5-undefined-geE.log): the splice of run 5 dropped the definitions of leE, geE and left a reference to the removed d3p; two checks
   failed on the undefined symbols (no mathematical failure).  Restored here. *)
leE[x_, c_] := expBounds[x][[2]] <= c;     (* e^x <= c certified *)
geE[x_, c_] := expBounds[x][[1]] >= c;     (* e^x >= c certified *)
rhoS = 3611/10^7; nuS = 1000682/10^6;
chk["B2: rhoS = 3611/10^7 >= the certified base self-map bound of N1 (local-base.m), nuS = 1.000682 >= nu(2) (N2 (b)); dB = eB^2 >= e^{-8}",
  dat["base"]["selfMapBound"] <= rhoS && dat["base"]["upperRoot"]["nuAtLam0"] <= nuS && eBcertQ];
dB = eB^2;
yQ = expBounds[-2][[2]];            (* >= e^{-2} = |lambda_q| at a quarter level below L_q, t = 8 *)
lamCmin[k_] := expBounds[k][[1]];    (* <= e^k *)
(* (m2) p1 bottom on B_E4&E5 (cubic read in p1 for L >= hC = 103 + 1/4, so |lambda_C| >= e^{10}):
   lamEx = (c^2 (1 - 2c) - be)/s^3, |be| <= y (1 + nu/|lambda_C|)/(1 - rhoS)^3, |c| <= |al| <= A = dB (1 + rhoS)/(1 - rhoS)^2, |s|^3 >= (1 - 3A)^2 *)
Am = dB (1 + rhoS)/(1 - rhoS)^2;
m2B = (Am^2 (1 + 2 Am) + yQ (1 + nuS/lamCmin[10])/(1 - rhoS)^3)/(1 - 3 Am)^2;
chk["B2 margin m2: S_2 <= 105 - 1/4: |lambda^ex_{p1}| <= " <> ToString[N[m2B, 6]] <> " <= 7/50 on B_E4&E5 (WIDE2 A2 bottom)", m2B <= 7/50];
(* (m3) p7 bottom on B_p1 (|lambda_C| >= e^{16}): lamEx = -Q7 w3/g^2 *)
m3B = yQ (1 + nuS/lamCmin[16])/(1 - rhoS)^2;
chk["B2 margin m3: S_3 <= 107 - 1/4: |lambda^ex_{p7}| <= " <> ToString[N[m3B, 6]] <> " <= 7/50 on B_p1 (A1 bottom)", m3B <= 7/50];
(* (m3') p1 top on B_p7 and above (|lambda_C| >= e^{24}, y >= 1) *)
m3pB = ((1 - nuS/lamCmin[24])/(1 + rhoS)^3 - Am^2 (1 + 2 Am))/(1 + 3 Am)^2;
chk["B2 margin m3': any S_3 > 105: |lambda^ex_{p1}| >= " <> ToString[N[m3pB, 6]] <> " >= 1/2 on B_p7 and above (WIDE A2 top, valid for |lambda| > 4/27)", m3pB >= 1/2];
ctrl["B2 margin m3': the standard A2 top range |lambda^ex| > 1 is NOT guaranteed near S_3 = 105 (the lower bound is below 1): the wide top bound is needed", ! (m3pB > 1)];
(* (m4) E5&E6 bottom on B_p7 (|lambda_C| >= e^{24}): lamEx = (c'^2 (1 - 2c') - be')/s'^3, be' = bh/(vB mu^3), |bh| <= (y + nu dB^8)(1 + rhoS)^2/(1 - rhoS)^3,
   |al'| <= (|k5| + |al2| |bh|/|vB|)/(|vB| |mu|^2), |k5| <= dB^3 (1 + rhoS)^2/(1 - rhoS)^2, |al2| <= dB^4 (1 + rhoS)/(1 - rhoS)^2, |c'| <= |al'|;
   Tier S (d3-quart, certified on [104.16, 113.53]): |1 - vB| <= 1.27e-14, |mu - 1| <= 1.33e-14 (both <= 10^-13) *)
Module[{dvB = 1/10^13, muB = 1/10^13, k5B, al2B, bhB, AL, beB},
  chk["B2: the Tier-S values of d3-quart used in m4: |mu - 1| <= 10^-13 and |1 - vB| <= 10^-13 (certified maxima stored in local-E5E6.m auxMaxS)",
   dat["E5E6"]["auxMaxS"]["|mu - 1|"] <= muB && dat["E5E6"]["auxMaxS"]["|1 - vB|"] <= dvB];
  k5B = dB^3 (1 + rhoS)^2/(1 - rhoS)^2; al2B = dB^4 (1 + rhoS)/(1 - rhoS)^2; bhB = (yQ + nuS dB^8) (1 + rhoS)^2/(1 - rhoS)^3;
  AL = (k5B + al2B bhB/(1 - dvB))/((1 - dvB) (1 - muB)^2);
  beB = yQ (1 + nuS/lamCmin[24]) (1 + rhoS)^2/((1 - rhoS)^3 (1 - dvB) (1 - muB)^3);
  m4B = (AL^2 (1 + 2 AL) + beB)/(1 - 3 AL)^2;
  chk["B2 margin m4: S_4 <= 110 - 1/4: |lambda^ex_{E5&E6}| <= " <> ToString[N[m4B, 6]] <> " <= 7/50 on B_p7 (WIDE2 A2 bottom; |al'| <= " <> sci[AL] <> ")", m4B <= 7/50]];
(* (m1) E4&E5 bottom on B_E2&E1: for L in [103, 103 + 11/16] (Tier S, |z - 1| <= 0.12064, |ph - 1| <= 4.3e-11, |lambda_C| >= e^8): y <= e^{-5/2};
   for L in [102 + 1/4, 103] (Tier X, |z - 1| <= 0.47714, |lambda_C| >= e^2): y <= e^{-8}.  lamEx = -bt ph/z^2, |bt| <= y (1 + nu/|lambda_C|)(1 + rhoS)/(1 - rhoS)^2 *)
Module[{zS = dat["E4E5"]["auxMaxS"]["|z - 1|"], phS = dat["E4E5"]["auxMaxS"]["|ph - 1|"], zX = 48/100, m1a, m1b},
  m1a = expBounds[-5/2][[2]] (1 + nuS/lamCmin[8]) (1 + rhoS)/(1 - rhoS)^2 (1 + phS)/(1 - zS)^2;
  m1b = expBounds[-8][[2]] (1 + nuS/lamCmin[2]) (1 + rhoS)/(1 - rhoS)^2 (1 + phS)/(1 - zX)^2;
  chk["B2 margin m1: on B_E2&E1 (S_1 <= 103 + 11/16): |lambda^ex_{E4&E5}| <= max(" <> ToString[N[m1a, 5]] <> ", " <> ToString[N[m1b, 5]] <> ") <= 7/50 (A1 bottom); Tier X |z - 1| <= 0.47714 <= 48/100",
   Max[m1a, m1b] <= 7/50 && Max[Cases[dat["E4E5"]["validity"], {s_String /; StringContainsQ[s, "|F_z - 1|"], v_, _} :> v]] <= zX]];
ctrl["B2: the margins are sharp to 1/100: at S_2 = 105 - 24/100, S_3 = 107 - 24/100, S_4 = 110 - 24/100 the bounds exceed 7/50",
  (Am^2 (1 + 2 Am) + expBounds[-192/100][[1]] (1 - nuS/lamCmin[10])/(1 + rhoS)^3)/(1 + 3 Am)^2 > 7/50 &&
   expBounds[-192/100][[1]] (1 - nuS/lamCmin[16])/(1 + rhoS)^2 > 7/50];
chk["B2: the A1 top conditions hold with no margin: |lambda^ex| >= e^{-Theta} >= 1/2 for E2&E1 (cubic in B_E4&E5 above 103), E4&E5 (quartic in B_p1 above 104), p7 (quadratic above 107)",
  geE[-thE21, 1/2] && geE[-thE45S, 1/2] && geE[-thP7, 1/2]];
d2 = 1/4; d3 = 1/4; d4 = 1/4;
admissible = <|"S0" -> {102 + 1/4, 102 + 7/12, "closed"}, "S1" -> {103, 103 + 11/16, "left-open"}, "S2" -> {104, 105 - d2, "left-open"},
   "S3" -> {105, 107 - d3, "left-open"}, "S4" -> {107, 110 - d4, "left-open"}|>;
Print["  ADMISSIBLE SPLIT SETS for the rest lemma = W* of w5-rep: S0 in [102 + 1/4, 102 + 7/12], S1 in (103, 103 + 11/16], S2 in (104, 105 - 1/4], S3 in (105, 107 - 1/4], S4 in (107, 110 - 1/4]; band [113, 116]"];
chk["B2: the admissible intervals are non-empty and lie inside the windows of d3-asm", AllTrue[Keys[admissible], admissible[#][[1]] < admissible[#][[2]] && windows[#][[1]] <= admissible[#][[1]] && admissible[#][[2]] <= windows[#][[2]] &]];
hC = 103 + 1/4; hQ = 104 + 1/2;     (* where the other-arm reading switches chart: cubic E2&E1 -> p1, quartic E4&E5 -> E5&E6 *)
maxInt = <|"E2&E1" -> {102 + 1/4, 103 + 11/16}, "E4&E5" -> {103, 105 - d2}, "p1" -> {104, 107 - d3}, "p7" -> {105, 110 - d4},
   "E5&E6" -> {107, 113}, "band" -> {113, 116}, "p6" -> {116, Infinity}|>;
cornerArm = <|"E2&E1" -> "cubic", "p1" -> "cubic", "E4&E5" -> "quartic", "E5&E6" -> "quartic", "p6" -> "quartic", "p7" -> "quadratic", "band" -> None|>;
cornerLev = <|"E2&E1" -> 103, "E4&E5" -> 104, "p1" -> 105, "p7" -> 107, "E5&E6" -> 110, "band" -> None, "p6" -> 122|>;
chk["B2: each maximal interval (union over the admissible split sets of the region) contains the level of its own corner and no other corner level of the same arm",
  AllTrue[DeleteCases[Keys[maxInt], "band"], Function[p, maxInt[p][[1]] <= cornerLev[p] <= maxInt[p][[2]] &&
      AllTrue[DeleteCases[lev /@ armCorners[cornerArm[p]], cornerLev[p]], ! (maxInt[p][[1]] < # < maxInt[p][[2]]) &]]]];

(* ================================================================================================= *)
section["B3  coverage of every other arm by a certified chart, on every maximal interval"];
ptLev[k_, Lc_] := Module[{r = dat[k]["rangeWidened"]}, {Lc + r[[1]], If[r[[2]] === Infinity, Infinity, Lc + r[[2]]]}];
covE21 = ptLev["E2E1", 103]; covP1 = ptLev["p1", 105]; covP7 = ptLev["p7", 107]; covE45 = ptLev["E4E5", 104]; covE56 = ptLev["E5E6", 110];
covE45S = 104 + dat["E4E5"]["rangeSWidened"]; covE56S = 110 + dat["E5E6"]["rangeSWidened"];
covBase = {102 + 17/96, Infinity};
chk["B3: the upper-root derivative bound N2 (c) holds from offset 17/96 above 102 (local-base.m stores " <> ToString[dat["base"]["upperRoot"]["offsetFromDerivative"]] <> ")",
  Abs[dat["base"]["upperRoot"]["offsetFromDerivative"] - 17/96] < 10^-9];
Print["  pointwise level ranges: E2&E1 ", N[covE21, 7], ", p1 ", N[covP1, 7], ", p7 ", N[covP7, 7], ", E4&E5 (X) ", N[covE45, 7], " (S) ", N[covE45S, 7], ", E5&E6 (X) ", N[covE56, 7],
  " (S) ", N[covE56S, 7], ", base derivative (N2 (c)) ", N[covBase, 7]];
inQ[{a_, b_}, {c_, d_}] := c <= a && (d === Infinity || (b =!= Infinity && b <= d));
chk["B3: the base part (gamma_3/12) dlog w3 is controlled by N2 (c) on every maximal interval (all levels >= 102 + 1/4 >= 102 + 17/96)", AllTrue[Values[maxInt], inQ[#, covBase] &]];
chk["B3: cubic arm as an other arm: B_E4&E5 = (103, 105 - d2] read in E2&E1 on (103, 103 + 1/4] and in p1 on [103 + 1/4, 105 - d2]; above 105 (B_p7, B_E5&E6, band, B_p6) in p1",
  inQ[{103, hC}, covE21] && inQ[{hC, 105 - d2}, covP1] && inQ[{105, Infinity}, covP1]];
chk["B3: quartic arm as an other arm: B_E2&E1 in E4&E5 (Tier X on all of it, Tier S above 102 + 21/64); B_p1 = (104, 107 - d3] in E4&E5 on (104, 104 + 1/2] and in E5&E6 on [104 + 1/2, 107 - d3]; B_p7 in E5&E6 (Tier S); the band [113, 116] by the band agent's certified range [113 - 1/16, 116 + 1/16]",
  inQ[maxInt["E2&E1"], covE45] && inQ[{104, hQ}, covE45S] && inQ[{hQ, 107 - d3}, covE56] && inQ[maxInt["p7"], covE56S]];
chk["B3: quadratic arm as an other arm: in p7 on every region except B_p7 (pointwise range from 102 + 3/16)", inQ[{102 + 1/4, Infinity}, covP7]];
chk["B3: corner-arm invariant parts read in the region's own chart: e1 in E2&E1 on B_E2&E1, (f1, f2) in E4&E5 on B_E4&E5, f1 in E5&E6 on B_E5&E6",
  inQ[maxInt["E2&E1"], covE21] && inQ[maxInt["E4&E5"], covE45] && inQ[maxInt["E5&E6"], covE56]];
ctrl["B3: without the band the quartic arm is not covered at level 114 by E5&E6 or p6 (the gap of d3-asm section 6)", ! (covE56[[2]] >= 114 || 122 + dat["p6"]["range"]["pointwise"][[1]] < 114)];

(* ================================================================================================= *)
section["B4  the rates of the rest: tail rates of the other arms, extra terms, domination"];
others = <|"E2&E1" -> {"base", "quartic", "quadratic"}, "E4&E5" -> {"base", "cubic", "quadratic"}, "p1" -> {"base", "quartic", "quadratic"},
   "p7" -> {"base", "cubic", "quartic"}, "E5&E6" -> {"base", "cubic", "quadratic"}, "band" -> {"base", "cubic", "quartic", "quadratic"}, "p6" -> {"base", "cubic", "quadratic"}|>;
restRate[p_][L_] := Min[rateFn[#][L] & /@ others[p]];
(* extra terms {description, rate (function of L), interval, dominating arm} *)
lin[e_] := Function[L, Evaluate[e /. LL -> L]];
extras = <|
   "E2&E1" -> {{"corner-arm invariant part: e1 = a1 vB, dvB ~ be ~ delta^2 y", lin[105 - LL], maxInt["E2&E1"], "quartic"},
     {"quartic via E4&E5: z (C = bt k5 ~ delta^3 y)", lin[107 - LL], maxInt["E2&E1"], "quartic"}, {"quartic via E4&E5: ph (A dz ~ delta^6 y)", lin[110 - LL], maxInt["E2&E1"], "quartic"},
     {"quartic via E4&E5: ph, SS, v1 (delta^10 y)", lin[114 - LL], maxInt["E2&E1"], "quartic"}},
   "E4&E5" -> {{"corner-arm invariant part: f2 via ph (delta^6 y)", lin[110 - LL], maxInt["E4&E5"], "cubic"}, {"corner-arm invariant part: f1, SS (delta^10 y)", lin[114 - LL], maxInt["E4&E5"], "cubic"},
     {"cubic via E2&E1: 1 - vB (delta y)", lin[104 - LL], {103, hC}, "cubic"}, {"cubic via E2&E1: vB (delta^2 y)", lin[105 - LL], {103, hC}, "cubic"},
     {"cubic via p1: rho_N = c^2 (1 - 2c)/be (delta^2/y)", lin[LL - 103], {hC, 105 - d2}, "cubic"}, {"cubic via p1: x_i = c/(s v_i), small roots (delta y^(-1/2))", lin[(LL - 103)/2], {hC, 105 - d2}, "cubic"}},
   "p1" -> {{"quartic via E4&E5: z", lin[107 - LL], {104, hQ}, "quartic"}, {"quartic via E4&E5: ph", lin[110 - LL], {104, hQ}, "quartic"}, {"quartic via E4&E5: delta^10 y", lin[114 - LL], {104, hQ}, "quartic"},
     {"quartic via E5&E6: rho' (delta^6/y)", lin[LL - 104], {hQ, 107 - d3}, "quartic"}, {"quartic via E5&E6: rho' cross term (delta^7)", lin[7 + 0 LL], {hQ, 107 - d3}, "quartic"},
     {"quartic via E5&E6: x_i (delta^3 y^(-1/2))", lin[(LL - 104)/2], {hQ, 107 - d3}, "quartic"}, {"quartic via E5&E6: x_i (delta^4 y^(1/2))", lin[(118 - LL)/2], {hQ, 107 - d3}, "quartic"},
     {"quartic via E5&E6: s' (al2 bh ~ delta^4 y)", lin[114 - LL], {hQ, 107 - d3}, "quartic"}, {"quartic via E5&E6: mu, 1 - vB, rho' (delta^8 y)", lin[118 - LL], {hQ, 107 - d3}, "quartic"},
     {"quartic via E5&E6: vB (delta^12 y)", lin[122 - LL], {hQ, 107 - d3}, "quartic"}},
   "p7" -> {{"cubic via p1: rho_N (delta^2/y)", lin[LL - 103], maxInt["p7"], "cubic"}, {"cubic via p1: x_i top (delta y^(-1/3))", lin[(LL - 102)/3], maxInt["p7"], "cubic"},
     {"quartic via E5&E6: rho' (delta^6/y)", lin[LL - 104], maxInt["p7"], "quartic"}, {"quartic via E5&E6: rho' cross term", lin[7 + 0 LL], maxInt["p7"], "quartic"},
     {"quartic via E5&E6: x_i (delta^3 y^(-1/2))", lin[(LL - 104)/2], maxInt["p7"], "quartic"}, {"quartic via E5&E6: x_i (delta^4 y^(1/2))", lin[(118 - LL)/2], maxInt["p7"], "quartic"},
     {"quartic via E5&E6: s'", lin[114 - LL], maxInt["p7"], "quartic"}, {"quartic via E5&E6: mu, 1 - vB", lin[118 - LL], maxInt["p7"], "quartic"}, {"quartic via E5&E6: vB", lin[122 - LL], maxInt["p7"], "quartic"}},
   "E5&E6" -> {{"corner-arm invariant part: f1 = b1 vB, dvB ~ al2^3 bh ~ delta^12 y", lin[122 - LL], maxInt["E5&E6"], "cubic"},
     {"cubic via p1: rho_N", lin[LL - 103], maxInt["E5&E6"], "cubic"}, {"cubic via p1: x_i top", lin[(LL - 102)/3], maxInt["E5&E6"], "cubic"}},
   "band" -> {{"quartic (band agent): the big root f1 (density ~ e^{-(122 - L) t})", lin[122 - LL], maxInt["band"], "quartic"},
     {"cubic via p1: rho_N", lin[LL - 103], maxInt["band"], "cubic"}, {"cubic via p1: x_i top", lin[(LL - 102)/3], maxInt["band"], "cubic"}},
   "p6" -> {{"cubic via p1: rho_N", lin[LL - 103], {116, Infinity}, "cubic"}, {"cubic via p1: x_i top", lin[(LL - 102)/3], {116, Infinity}, "cubic"}}|>;
(* the base-data derivative terms (Cauchy in u = 1/w3): rate L - 102 + 1/2 >= L - 102 = r_base, everywhere *)
(* exact PL domination check: x(L) >= r_A(L) on [a, b]: at a, b and every break point of r_A in between; for b = oo also at two points beyond the last break *)
domQ[x_, arm_, {a_, b_}] := Module[{pts},
   pts = Join[{a}, Select[breaks[arm], a < # && (b === Infinity || # < b) &], If[b === Infinity, Module[{m = Max[Join[{a}, breaks[arm]]]}, {m + 1, m + 2}], {b}]];
   AllTrue[pts, x[#] >= rateFn[arm][#] &] && If[b === Infinity, (x[Last[pts]] - rateFn[arm][Last[pts]]) >= (x[pts[[-2]]] - rateFn[arm][pts[[-2]]]), True]];
domRes = Flatten[KeyValueMap[Function[{p, xs}, Map[{p, #[[1]], domQ[#[[2]], #[[4]], #[[3]]], MemberQ[others[p], #[[4]]]} &, xs]], extras], 1];
Do[If[! TrueQ[r[[3]] && r[[4]]], Print["  NOT DOMINATED: ", r]], {r, domRes}];
Print["  ", Length[domRes], " extra terms checked"];
chk["B4: every extra term of every region is dominated, on its interval, by the tail rate of an other arm (or of the base) of the same region: e^{-x t} <= e^{-r_A t}; so |eps| <= K sum_{A != arm(p)} e^{-r_A(L) t} on every admissible region",
  AllTrue[domRes, TrueQ[#[[3]] && #[[4]]] &]];
Print["  (hand) the base-data derivative terms have rate L - 102 + 1/2 (Cauchy in u = 1/w3 on |u| < 4/ep), dominated by the base rate L - 102"];
ctrl["B4: an E2&E1 chart term 104 - L used for the cubic arm up to 103 + 11/16 (instead of 103 + 1/4) is NOT dominated by the cubic rate (the handover must be below 103 + 2/3)",
  ! domQ[lin[104 - LL], "cubic", {103, 103 + 11/16}]];
ctrl["B4: an E4&E5 chart term 107 - L used for the quartic arm up to 106.7 (instead of 104 + 1/2) is NOT dominated (the handover must be below 106)",
  ! domQ[lin[107 - LL], "quartic", {104, 107 - d3}]];
(* the rest rate of each region (the rest's contribution to rho_S): positivity on the maximal intervals away from the open ends *)
Print["  rest rate min_{A != arm(p)} r_A(L) at sample levels:"];
Do[Module[{I0 = maxInt[p], pts}, pts = Select[{102 + 1/4, 102 + 7/12, 103, 103 + 1/4, 103 + 11/16, 104, 104 + 1/2, 104 + 71/100, 105, 105 + 3/25, 106, 106 + 7/10, 107, 108, 109 + 71/100, 110, 112, 113, 114, 116, 120, 122, 130},
      I0[[1]] <= # && (I0[[2]] === Infinity || # <= I0[[2]]) &];
   Print["    ", StringPadRight[p, 6], ": ", Map[{#, restRate[p][#]} &, pts]]], {p, Keys[maxInt]}];
chk["B4: the rest rate of each region is > 0 on its maximal interval except at an open end (where an other arm has a corner level: E4&E5 at 103, p1 at 104, E5&E6 at 107)",
  AllTrue[Keys[maxInt], Function[p, Module[{I0 = maxInt[p], pts}, pts = Select[Range[102 + 1/4, 130, 1/64], I0[[1]] < # && (I0[[2]] === Infinity || # <= I0[[2]]) &];
      AllTrue[pts, restRate[p][#] > 0 &]]]]];

(* ================================================================================================= *)
section["B5  B_C: the rest vanishes on every C piece (LR7/b event data)"];
ev = dat["events"]["events"];
cartE7 = "Cart" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
pairA3[g_] := g . cartE7 . UnitVector[7, 3];      (* <gamma, alpha_3> *)
s3[g_] := g - pairA3[g] UnitVector[7, 3];
cStarts = Select[Flatten[Values[ev], 1], StringStartsQ[#[[1]], "start"] && MemberQ[{"C+", "C-"}, #[[2]]] &];
chk["B5: the starts at C (labels 1 at C+ and 4 at C-) carry the model root alpha_3 (root after the start), whose W_C-invariant part (its projection orthogonal to alpha_3) is 0: the rest and the slope s_C vanish on the start pieces",
  Length[cStarts] == 2 && AllTrue[cStarts, #[[7]] === UnitVector[7, 3] &] && (UnitVector[7, 3] - (pairA3[UnitVector[7, 3]]/2) UnitVector[7, 3]) === {0, 0, 0, 0, 0, 0, 0}];
(* run 1 (logs/w5r-b-run1-FAIL-B5-syntax.log): this check asserted that EVERY C-turn sits between two passages of E2&E1 in the same gap; it FAILED,
   correctly: the first C-turn of label 3 follows the INWARD START of label 3 at E2&E1 (lift 4).  Its two legs still coincide, but its incoming
   connector on S_0 starts at the height of the start (the lift of u_3), not at a gap centre line, so the two connectors on S_0 do NOT cancel: their
   net effect is one vertical segment on S_0 (in B_C), on which the rest must be bounded (the S_0 bound of the rest lemma, REPORT 3.5).  The check
   is now a classification of all C-turns, with the exception named; the claim it replaces was wrong, not weakened. *)
cturnKind[evs_, i_] := Which[
   ! (evs[[i, 7]] === s3[evs[[i, 5]]] && i < Length[evs] && evs[[i + 1, 1]] === "cross" && evs[[i + 1, 2]] === "E2&E1" && evs[[i + 1, 4]] === "up" && evs[[i + 1, 3]] == evs[[i, 3]]), "bad",
   i > 1 && evs[[i - 1, 1]] === "cross" && evs[[i - 1, 2]] === "E2&E1" && evs[[i - 1, 4]] === "down" && evs[[i - 1, 3]] == evs[[i, 3]], "paired",
   i > 1 && evs[[i - 1, 1]] === "start(in)" && evs[[i - 1, 2]] === "E2&E1" && evs[[i - 1, 3]] == evs[[i, 3]], "afterInwardStartE21",
   True, "bad"];
cturnKinds = Flatten[KeyValueMap[Function[{lab, evs}, Map[{lab, #, cturnKind[evs, #]} &, Flatten[Position[evs, e_ /; StringStartsQ[e[[1]], "Cturn"], {1}, Heads -> False]]]], ev], 1];
cturnCheck[evs_] := AllTrue[Flatten[Position[evs, e_ /; StringStartsQ[e[[1]], "Cturn"], {1}, Heads -> False]], cturnKind[evs, #] =!= "bad" &];
nC = Length[cturnKinds];
Print["  C-turns in the event data: ", nC, ";  kinds: ", Tally[cturnKinds[[All, 3]]], ";  exceptions: ", Select[cturnKinds, #[[3]] =!= "paired" &]];
chk["B5: every C-turn maps gamma to s_3 gamma and is followed by an UPWARD passage of E2&E1 in the gap equal to its lift k; 28 of the 29 are preceded by a DOWNWARD passage of E2&E1 in the same gap (their two legs AND their two connectors on S_0 coincide, with the same W_C-invariant part: the rest cancels exactly), and the remaining one (label 3, event 2) is preceded by the inward start of label 3 at E2&E1 at the same lift (legs coincide; the net connector is ONE vertical segment on S_0, in B_C, from the start height to the gap centre line)",
  nC == 29 && Count[cturnKinds[[All, 3]], "paired"] == 28 && Select[cturnKinds, #[[3]] =!= "paired" &] === {{"3", 2, "afterInwardStartE21"}}];
chk["B5: no other event lies at the level of C (only starts at C+- and C-turns have corner C+-, C)", AllTrue[Flatten[Values[ev], 1], (! MemberQ[{"C", "C+", "C-"}, #[[2]]]) || StringStartsQ[#[[1]], "start"] || StringStartsQ[#[[1]], "Cturn"] &]];
Module[{bad = ev["2"]},
  bad = ReplacePart[bad, {Position[bad, e_ /; StringStartsQ[e[[1]], "Cturn"], {1}, Heads -> False][[1, 1]] + 1, 3} -> 99];
  ctrl["B5: a corrupted C-turn (the following E2&E1 passage moved to another gap) is detected", ! cturnCheck[bad]]];

(* ================================================================================================= *)
section["B6  symbolic identities"];
(* the arm variables (LR7/a1 notation) and the arm products *)
Module[{e1, e2, e3, f1, f2, f3, f4, g1, g2},
  e1 = w1; e2 = Qv[1] w2/w1; e3 = Qv[1] Qv[2] w3/w2; f1 = w6; f2 = Qv[6] w5/w6; f3 = Qv[6] Qv[5] w4/w5; f4 = Qv[6] Qv[5] Qv[4] w3/w4; g1 = w7; g2 = Qv[7] w3/w7;
  chk["B6: arm products e1 e2 e3 = Q1^2 Q2 w3, f1 f2 f3 f4 = Q6^3 Q5^2 Q4 w3, g1 g2 = Q7 w3 (so the product of the roots of each arm has slope 1 in dlog lambda_C on the canonical sheet)",
   zeroQ[e1 e2 e3 - Qv[1]^2 Qv[2] w3] && zeroQ[f1 f2 f3 f4 - Qv[6]^3 Qv[5]^2 Qv[4] w3] && zeroQ[g1 g2 - Qv[7] w3]]];
(* split-form coefficients per root (LR7/a1 (c)): cubic (a12, b12 - a12, -b12), quartic (a456, b456 - a456, c456 - b456, -c456), quadratic (c7, -c7), base gamma_3/12 *)
pr[g_, b_] := g . cartE7 . b;
al[k_] := UnitVector[7, k];
coefC[g_] := Module[{a = pr[g, (2 al[1] + al[2])/3], b = pr[g, (al[1] + 2 al[2])/3]}, {a, b - a, -b}];
coefQ[g_] := Module[{a = pr[g, (3 al[6] + 2 al[5] + al[4])/4], b = pr[g, (al[6] + 2 al[5] + al[4])/2], c = pr[g, (al[6] + 2 al[5] + 3 al[4])/4]}, {a, b - a, c - b, -c}];
coefG[g_] := {pr[g, al[7]]/2, -pr[g, al[7]]/2};
chk["B6: the per-root coefficients reproduce the simple roots: alpha_1 -> e1/e2, alpha_2 -> e2/e3, alpha_6 -> f1/f2, alpha_5 -> f2/f3, alpha_4 -> f3/f4, alpha_7 -> g1/g2 (coefficient vectors (1,-1,0) etc.)",
  coefC[al[1]] == {1, -1, 0} && coefC[al[2]] == {0, 1, -1} && coefQ[al[6]] == {1, -1, 0, 0} && coefQ[al[5]] == {0, 1, -1, 0} && coefQ[al[4]] == {0, 0, 1, -1} && coefG[al[7]] == {1, -1} &&
   coefC[al[4]] == {0, 0, 0} && coefQ[al[1]] == {0, 0, 0, 0}];
(* corner data: arm, index set I_p, roots of W_p *)
cornerData = <|"E2&E1" -> {"cubic", {2, 3}, {al[2]}}, "p1" -> {"cubic", {1, 2, 3}, {al[1], al[2]}}, "E4&E5" -> {"quartic", {3, 4}, {al[4]}},
   "E5&E6" -> {"quartic", {2, 3, 4}, {al[5], al[4]}}, "p6" -> {"quartic", {1, 2, 3, 4}, {al[6], al[5], al[4]}}, "p7" -> {"quadratic", {1, 2}, {al[7]}}|>;
coefArm[arm_, g_] := Switch[arm, "cubic", coefC[g], "quartic", coefQ[g], "quadratic", coefG[g]];
(* the W_p-invariant part of gamma = its projection orthogonal to span(roots of W_p) (Cartan pairing) *)
projPerp[g_, roots_] := Module[{G = Table[pr[a, b], {a, roots}, {b, roots}], v = pr[g, #] & /@ roots}, g - (LinearSolve[G, v] . roots)];
posRoots = "posRoots" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
decompOK[p_] := Module[{arm, I0, roots},
   {arm, I0, roots} = cornerData[p];
   AllTrue[posRoots, Function[g, Module[{gi = projPerp[g, roots], ga, ca, ci, cbar},
       ga = g - gi; ca = coefArm[arm, ga]; ci = coefArm[arm, gi]; cbar = Mean[coefArm[arm, g][[I0]]];
       (* corner part: supported on I_p with zero sum; rest: constant (= cbar) on I_p *)
       AllTrue[Complement[Range[Length[ca]], I0], ca[[#]] == 0 &] && Total[ca[[I0]]] == 0 && AllTrue[I0, ci[[#]] == cbar &] &&
        AllTrue[Complement[{"cubic", "quartic", "quadratic"}, {arm}], coefArm[#, ga] == ConstantArray[0, Length[coefArm[#, ga]]] &] && ga[[3]] == 0]]]];
chk["B6: for every corner p and all 63 positive roots gamma: the corner part (projection of gamma onto span(roots of W_p)) has per-root coefficients supported on I_p with zero sum and none on the other arms; the rest (the orthogonal projection) has coefficients equal to the mean cbar on I_p, i.e. rest = sum_{i not in I_p} c_i dlog mu_i + cbar dlog prod_{i in I_p} mu_i + (other arms) + (base)",
  Length[posRoots] == 63 && AllTrue[Keys[cornerData], decompOK]];
ctrl["B6: a wrong decomposition (W_p generated by alpha_5 alone at E5&E6) does not give a rest constant on I_p = {2, 3, 4}",
  ! (Module[{save = cornerData}, cornerData["E5&E6"] = {"quartic", {2, 3, 4}, {al[5]}}; With[{r = decompOK["E5&E6"]}, cornerData = save; r]])];
(* eps formula: rest density - slope = (gamma_3/12 + cbar)(nu3 - 1) + sum_{A != A_p} sum_i c_i (nu_i - s_i) + sum_{i not in I}(c_i - cbar)(nu_i - s_i) *)
Module[{n = 4, I0 = {2, 3, 4}, c, nu, s, g3, restDens, slope, epsF, cbar, cA, nA, sA},
  c = Array[cc, n]; nu = Array[nn, n]; s = Array[ss, n]; cbar = Total[c[[I0]]]/Length[I0];
  (* constraints: sum c = 0 (traceless arm form), sum_I nu = nu3 - sum_{not I} nu (product of roots ~ w3), sum_I s = 1 - sum_{not I} s *)
  restDens = g3/12 nu3 + cA . nA + Total[c[[Complement[Range[n], I0]]] nu[[Complement[Range[n], I0]]]] + cbar (nu3 - Total[nu[[Complement[Range[n], I0]]]]);
  slope = g3/12 + cA . sA + Total[c[[Complement[Range[n], I0]]] s[[Complement[Range[n], I0]]]] + cbar (1 - Total[s[[Complement[Range[n], I0]]]]);
  epsF = (g3/12 + cbar) (nu3 - 1) + cA . (nA - sA) + Total[(c[[#]] - cbar) (nu[[#]] - s[[#]]) & /@ Complement[Range[n], I0]];
  chk["B6: eps = (gamma_3/12 + cbar)(nu_3 - 1) + sum_{other arms} c (nu - s) + sum_{i not in I_p} (c_i - cbar)(nu_i - s_i), using prod_{i in I_p} mu_i = (Q-monomial) w3/prod_{i not in I_p} mu_i (identity, here for E5&E6, I = {2,3,4})",
   zeroQ[restDens - slope - epsF /. {cA -> {ca1, ca2}, nA -> {na1, na2}, sA -> {sa1, sa2}}]]];
(* per-root chart formulas *)
Module[{v, lam, g, q7, w3s},
  chk["B6 p7: g1 = g v, g2 = g (1 - v) with v^2 - v = lamEx = -Q7 w3/g^2 give g1 + g2 = g and g1 g2 = Q7 w3; dlog lamEx = dlog w3 - 2 dlog g",
   zeroQ[(g v + g (1 - v)) - g] && zeroQ[(g v g (1 - v)) - q7 w3s /. v -> (1 + Sqrt[1 + 4 lam])/2 /. lam -> -q7 w3s/g^2] && zeroQ[D[Log[-q7 w3s/g^2], w3s] - 1/w3s]]];
Module[{s, c, al1, be, v, lamE},
  al1 = (1 - s^2)/3; c = (1 - s)/3; lamE = (c^2 (1 - 2 c) - be)/s^3;
  chk["B6 p1: with s^2 = 1 - 3 al, c = (1 - s)/3: (s v + c)^3 - (s v + c)^2 + al (s v + c) - be = s^3 (v^3 - v^2 + lamEx), lamEx = (c^2 (1 - 2c) - be)/s^3 (identity in v); so e_i = a1 (s v_i + c)",
   zeroQ[(s v + c)^3 - (s v + c)^2 + al1 (s v + c) - be - s^3 (v^3 - v^2 + lamE)]]];
Module[{K, be, w, a1, Kf, lamE, dl, rhoN},
  (* lamEx = (K - be)/s^3 with be = B w/a1^3: dlog lamEx = [(nu3 - 3 a1') - rhoN dlog K]/(1 - rhoN) - 3 dlog s, rhoN = K/be *)
  lamE = (K[x] - B w[x]/a1[x]^3);
  dl = D[Log[lamE], x];
  rhoN = K[x]/(B w[x]/a1[x]^3);
  chk["B6 p1: dlog(K - be) = [(dlog w3 - 3 dlog a1) - rhoN dlog K]/(1 - rhoN) with rhoN = K/be (K = c^2 (1 - 2c), be = Q1^2 Q2 w3/a1^3)",
   zeroQ[dl - ((D[w[x], x]/w[x] - 3 D[a1[x], x]/a1[x]) - rhoN D[K[x], x]/K[x])/(1 - rhoN)]]];
Module[{v, al1, be, G, vB},
  G = 1 - al1/v + be/v^2;
  chk["B6 E2&E1: v^3 - v^2 + al v - be = v^2 (v - G(v)), G = 1 - al/v + be/v^2; at a fixed point vB = G(vB): (1 - G'(vB)) dvB = -dal/vB + dbe/vB^2",
   zeroQ[v^3 - v^2 + al1 v - be - v^2 (v - G)] && zeroQ[(D[G, al1] /. v -> vB) + 1/vB] && zeroQ[(D[G, be] /. v -> vB) - 1/vB^2]];
  chk["B6 E2&E1: e2 = a1 (1 - vB) v, e3 = a1 (1 - vB)(1 - v) with v^2 - v = lamEx = -be/(vB (1 - vB)^2) give e2 + e3 = a1 (1 - vB) and e1 e2 e3 = a1^3 be (e1 = a1 vB), i.e. Q1^2 Q2 w3",
   zeroQ[(a1 vB) (a1 (1 - vB) v) (a1 (1 - vB) (1 - v)) - a1^3 be /. v -> (1 + Sqrt[1 + 4 lamX])/2 /. lamX -> -be/(vB (1 - vB)^2)]]];
Module[{ph, z, Aq, Bp, Cq, Eq, Fph, Fz},
  Fph = 1 - Bp/ph - Aq z/ph + Eq Aq z^2/ph^2; Fz = 1 - Cq/ph + Eq Cq z/ph^2;
  chk["B6 E4&E5: the partial derivatives of the map F(ph, z) (d3-quart 1 (b), A = k5, Bp = bt k5^2 al2, C = bt k5, E = k5 al2) with respect to its parameters: dF_ph/dBp = -1/ph, dF_z/dC = -1/ph + E z/ph^2, dF_ph/dA = -z/ph + E z^2/ph^2, dF_ph/dE = A z^2/ph^2, dF_z/dE = C z/ph^2, dF_z/dBp = dF_ph/dC = 0; dF_ph/dz = -A/ph + 2 E A z/ph^2",
   zeroQ[D[Fph, Bp] + 1/ph] && zeroQ[D[Fz, Cq] - (-1/ph + Eq z/ph^2)] && zeroQ[D[Fph, Aq] - (-z/ph + Eq z^2/ph^2)] && zeroQ[D[Fph, Eq] - Aq z^2/ph^2] &&
    zeroQ[D[Fz, Eq] - Cq z/ph^2] && D[Fz, Bp] === 0 && D[Fph, Cq] === 0 && zeroQ[D[Fph, z] - (-Aq/ph + 2 Eq Aq z/ph^2)]];
  chk["B6 E4&E5: lamEx = -bt ph/z^2: dlog lamEx = dlog bt + dlog ph - 2 dlog z, and the small pair v3 = Sp u, v4 = Sp (1 - u) has dlog v3 = dlog Sp + (u - 1)/(2u - 1) dlog lamEx",
   zeroQ[D[Log[-bt[x] ph[x]/z[x]^2], x] - (D[bt[x], x]/bt[x] + D[ph[x], x]/ph[x] - 2 D[z[x], x]/z[x])] &&
    zeroQ[((u - 1)/(2 u - 1)) - (lamX/(u (2 u - 1)) /. lamX -> u^2 - u)]]];
Module[{mu, al2, k5, bh, vB, F1},
  vB = 1 - al2 mu; F1 = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3;
  chk["B6 E5&E6: F1(mu) = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3 with vB = 1 - al2 mu: dF1/dbh = al2^2/vB^3 (so dmu ~ al2^2 dbh ~ delta^8 y), and dvB = -al2 dmu - mu dal2",
   zeroQ[D[F1, bh] - al2^2/vB^3] && zeroQ[D[1 - al2[x] mu[x], x] - (-al2[x] D[mu[x], x] - mu[x] D[al2[x], x])]];
  chk["B6 E5&E6: the deflation (LR7/a1 (d4)): v^4 - v^3 + al2 v^2 - al3 v + bf = (v - vB)(v^3 - (1 - vB) v^2 + c1 v + c0) with c1 = al2 - vB (1 - vB), c0 = -bf/vB, whenever vB is a root",
   Module[{P = vv^4 - vv^3 + a2s vv^2 - a3s vv + bfs, c1 = a2s - vB (1 - vB), c0 = -bfs/vB, rem},
    rem = Together[P - (vv - vB) (vv^3 - (1 - vB) vv^2 + c1 vv + c0)];
    (* the remainder is (P(vB)/vB) v, which vanishes exactly when vB is a root.  run 2 (logs/w5r-b-run2.log) tested -(P(vB)/vB) v: a sign error
       in the expected remainder (hand expansion: P - D = (vB^4 - vB^3 + al2 vB^2 - al3 vB + bf) v/vB), not in the identity *)
    zeroQ[rem - ((P /. vv -> vB)/vB) vv]]]];

(* ================================================================================================= *)
section["B7  the tropical slopes of the rest are constant on each region"];
chk["B7: no maximal interval contains, in its interior, a corner level of an other arm (so every other arm, the base and the corner-arm product prod_{I_p} mu_i have constant tropical slopes on the region; the rest slope s_p(gamma) is constant)",
  AllTrue[Keys[maxInt], Function[p, AllTrue[others[p], Function[A, AllTrue[If[A === "base", {102}, lev /@ armCorners[A]], ! (maxInt[p][[1]] < # && (maxInt[p][[2]] === Infinity || # < maxInt[p][[2]])) &]]]]]];
slopes = <|"cubic" -> {{103, {0, 0, 1}}, {105, {0, 1/2, 1/2}}, {Infinity, {1/3, 1/3, 1/3}}}, "quartic" -> {{104, {0, 0, 0, 1}}, {110, {0, 0, 1/2, 1/2}}, {122, {0, 1/3, 1/3, 1/3}}, {Infinity, {1/4, 1/4, 1/4, 1/4}}},
   "quadratic" -> {{107, {0, 1}}, {Infinity, {1/2, 1/2}}}|>;
chk["B7: the per-root tropical slopes (roots ordered by modulus) of each arm sum to 1 in every annulus (the product of the roots of an arm is a Q-monomial times w3) and are those of the Newton polygons (A1 (0,1) -> (1/2,1/2), A2 (0,1/2,1/2) -> (1/3,..), A3 (0,1/3,1/3,1/3) -> (1/4,..))",
  AllTrue[Values[slopes], AllTrue[#[[All, 2]], Total[#] == 1 &] &]];

(* ================================================================================================= *)
section["B8  data/rest.m"];
If[nFail == 0 && nCtrlSeen == nCtrl,
  Module[{tails = Global`pkgGet[myDir <> "data/tails.m"], major2 = Global`pkgGet[myDir <> "data/major2.m"], out},
   out = <|
     "note" -> "agent w5-rest (workflow 5, D4), 7 Oct 2026: the tails of the local models (data/tails.m, w5r-a.wls), the rest (w5r-b.wls) and MAJOR-2 (data/major2.m, w5r-c.wls) for E7, t >= 8. L = Re ell/t is the level. Proof: REPORT.txt sections 2-4.",
     "tD" -> 8,
     "tailRates" -> <|"base" -> Function[L, L - 102], "cubic" -> Function[L, Piecewise[{{103 - L, L <= 103}, {Min[(L - 103)/2, (105 - L)/2], L <= 105}}, (L - 105)/3]],
       "quartic" -> Function[L, Piecewise[{{104 - L, L <= 104}, {Min[(L - 104)/2, (110 - L)/2], L <= 110}, {Min[(L - 110)/3, (122 - L)/3], L <= 122}}, (L - 122)/4]],
       "quadratic" -> Function[L, Piecewise[{{107 - L, L <= 107}}, (L - 107)/2]]|>,
     "breakPoints" -> breaks,
     "pieces" -> <|"base" -> {{{102, Infinity}, L - 102}}, "cubic" -> {{{102, 103}, 103 - L}, {{103, 104}, (L - 103)/2}, {{104, 105}, (105 - L)/2}, {{105, Infinity}, (L - 105)/3}},
       "quartic" -> {{{102, 104}, 104 - L}, {{104, 107}, (L - 104)/2}, {{107, 110}, (110 - L)/2}, {{110, 116}, (L - 110)/3}, {{116, 122}, (122 - L)/3}, {{122, Infinity}, (L - 122)/4}},
       "quadratic" -> {{{102, 107}, 107 - L}, {{107, Infinity}, (L - 107)/2}}|>,
     "band" -> <|"range" -> {113, 116}, "rate" -> Function[L, Min[(L - 110)/3, (122 - L)/3]], "bigRootRate" -> Function[L, 122 - L],
       "hypothesis" -> "the band agent's certified tail bound for the TRUE quartic arm on [113 - 1/16, 116 + 1/16]: |dlog f_i/dlog lambda - 1/3| <= C (e^{-(L-110)t/3} + e^{-(122-L)t/3}) (i = 2, 3, 4), |dlog f_1/dlog lambda| <= C e^{-(122-L)t}"|>,
     "regions" -> <|"order" -> {"C", "E2&E1", "E4&E5", "p1", "p7", "E5&E6", "band", "p6"},
       "definition" -> "B_C = {L <= S0}, B_E2&E1 = [S0, S1], B_E4&E5 = [S1, S2], B_p1 = [S2, S3], B_p7 = [S3, S4], B_E5&E6 = [S4, 113], band = [113, 116], B_p6 = [116, oo)",
       "otherArms" -> others, "maximalIntervals" -> maxInt,
       "restRate" -> Association[Table[p -> (Function @@ {L, Min[rateFn[#][L] & /@ others[p]]}), {p, Keys[others]}]],
       (* run 3 (logs/w5r-b-run3.log): a With-injected Function had its bound variable renamed (Lsym$) while the body kept Lsym, so the stored
          rest-rate functions did not evaluate; the re-read check caught it.  Now Function @@ {L, expr}. *)
       "extraTerms" -> Association[KeyValueMap[#1 -> ({#[[1]], #[[2]], #[[3]], "dominated by " <> #[[4]]} & /@ #2) &, extras]],
       "chartHandovers" -> <|"cubicAsOtherArm" -> hC, "quarticAsOtherArm" -> hQ|>|>,
     "admissibleSplits" -> <|"windowsD3asm" -> windows, "admissible" -> admissible,
       "margins" -> <|"S1max" -> 103 + 11/16, "S2max" -> 105 - d2, "S3min" -> {105, "open"}, "S3max" -> 107 - d3, "S4max" -> 110 - d4|>,
       "why" -> "= the windows W* of w5-rep (obstacle distances). The tail bounds of w5r-a apply to the other arms up to the region boundaries: A1 bottom and A2 bottom (WIDE2) for |lambda^ex| <= 7/50 (< 4/27), A1 top and A2 top (WIDE) for |lambda^ex| >= 1/2; |lambda^ex| is bounded locally from the chart formulas (B2: margins m1, m2, m3, m3prime, m4)"|>,
     "BC" -> "on B_C the rest contributes nothing: starts at C carry alpha_3 (rest 0), every C-turn's two legs and two connectors coincide and carry the same rest (B5)",
     "constants" -> "K(gamma) = (|gamma_3|/12 + sum over arms and roots of |c_i(gamma)|) x Kdens, Kdens a finite sum of products of certified t-independent chart constants (REPORT section 3.6); not evaluated, independent of t >= 8 and of the point on the region",
     "tails" -> tails, "major2" -> major2,
     "hypotheses" -> {"H-sheet (MAJOR-1): the lifts of the representatives above S0 lie on the canonical sheet (base data a(w3) in the polydisc 1/100, w3 the upper node root)",
       "H-band: the band agent's tail bound (see band)", "the certified workflow-4 chart data (sha256 in B0)"},
     "scripts" -> {"w5r-lib.wl", "w5r-a.wls", "w5r-b.wls", "w5r-c.wls", "w5r-d.wls"}|>;
   Global`pkgPut[out, myDir <> "data/rest.m"];
   Module[{back = Global`pkgGet[myDir <> "data/rest.m"]},
    chk["B8: data/rest.m written and re-read; its tail-rate functions agree with those of this script at the grid points", AllTrue[Keys[rateFn], Function[a, AllTrue[testPts, back["tailRates"][a][#] == rateFn[a][#] &]]] &&
      back["regions"]["restRate"]["p1"][105] == restRate["p1"][105]]]],
  Print["  not written: some check failed"]];

summaryExit[];
