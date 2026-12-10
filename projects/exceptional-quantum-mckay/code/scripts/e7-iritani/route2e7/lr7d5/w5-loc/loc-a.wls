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
(* loc-a.wls -- agent w5-loc (E7 large radius, workflow 5, task D5), 8 Oct 2026.
   THE RATE FUNCTION rho_S, c_S(a), a*(S), THE OPTIMAL SPLIT SET (exact rational PL arithmetic).
   A0 inputs and hashes; A1 corner data, the split set S_opt, W*, chart coverage; A2 the rates of the FULL stored majorants of LR7D4
   (structural rate engine of loc-lib.wl) against the leading-form rates; A3 the rest rates of w5-rest re-derived from the tail rates,
   the extra terms re-verified dominated; A4 rho_S for S_opt (regions, split values, binding terms); A5 a*(S_opt), c_S(a), c_S(a) > 20a
   iff a < a*; A6 optimality over W* and the box of optimal split sets; A7 validity of the crossing-tail bounds at S_opt for all t >= 8;
   A8 controls; data/loc.m.  Usage: run-wl-par.sh 540 loc-a.wls [nowrite] *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "loc-lib.wl"}]];
writeData = ! MemberQ[Rest[$ScriptCommandLine], "nowrite"];
proj = Global`pkgVProj;
lr7d4 = proj <> "/work/route2e7/lr7d4";
e7d5 = (Global`pkgVSP <> "/e7lr5");
Print["loc-a.wls  ", DateString[], "  (w5-loc, D5: rate function, a*, optimal split set)"];

(* ======================================================================================================== *)
section["A0. inputs (read only) and their sha256"];
inFiles = <|
   "rest.m" -> {e7d5 <> "/w5-rest/data/rest.m", "eda05297"}, "band.m" -> {e7d5 <> "/w5-band/data/band.m", "175e41c7"},
   "rep.m" -> {e7d5 <> "/w5-rep/data/rep.m", "4aca1076"},
   "local-E2E1.m" -> {lr7d4 <> "/d3-a12/data/local-E2E1.m", "31fc2ab7"}, "local-p1.m" -> {lr7d4 <> "/d3-a12/data/local-p1.m", "05034f89"},
   "local-p7.m" -> {lr7d4 <> "/d3-a12/data/local-p7.m", "66727919"}, "local-E4E5.m" -> {lr7d4 <> "/d3-quart/data/local-E4E5.m", "573d9c9c"},
   "local-E5E6.m" -> {lr7d4 <> "/d3-quart/data/local-E5E6.m", "5ac30cd1"}, "local-p6.m" -> {lr7d4 <> "/d3-a3/data/local-p6.m", "4591d587"},
   "local-C.m" -> {lr7d4 <> "/d3-node/data/local-C.m", "955bbaa5"}, "e7-corners.m" -> {proj <> "/work/route2e7/lr7/a1/e7-corners.m", "4c84fc01"}|>;
hashes = Association[KeyValueMap[#1 -> sha256[#2[[1]]] &, inFiles]];
KeyValueMap[Print["  ", StringPadRight[#1, 14], hashes[#1]] &, inFiles];
chk["every input is the version certified by its agent (sha256 prefixes as quoted in the agents' reports)",
  And @@ KeyValueMap[StringStartsQ[hashes[#1], #2[[2]]] &, inFiles]];
rest = Global`pkgGet[inFiles["rest.m"][[1]]]; band = Global`pkgGet[inFiles["band.m"][[1]]]; rep = Global`pkgGet[inFiles["rep.m"][[1]]];
dE21 = Global`pkgGet[inFiles["local-E2E1.m"][[1]]]; dp1 = Global`pkgGet[inFiles["local-p1.m"][[1]]]; dp7 = Global`pkgGet[inFiles["local-p7.m"][[1]]];
dE45 = Global`pkgGet[inFiles["local-E4E5.m"][[1]]]; dE56 = Global`pkgGet[inFiles["local-E5E6.m"][[1]]]; dp6 = Global`pkgGet[inFiles["local-p6.m"][[1]]];
dC = Global`pkgGet[inFiles["local-C.m"][[1]]]; corn = Global`pkgGet[inFiles["e7-corners.m"][[1]]];

(* ======================================================================================================== *)
section["A1. corner data, the split set, W*, chart coverage"];
cornerByName = Association[Table[c["corner"] -> c, {c, Values[corn["corners"]]}]];
Print["  corners in e7-corners.m: ", Keys[cornerByName]];
names = {"E2&E1", "E4&E5", "p1", "p7", "E5&E6", "p6"};
lev = <|"C" -> 102, "E2&E1" -> 103, "E4&E5" -> 104, "p1" -> 105, "p7" -> 107, "E5&E6" -> 110, "p6" -> 122|>;
own = <|"C" -> 1, "E2&E1" -> 1, "E4&E5" -> 2, "p1" -> 1, "p7" -> 5, "E5&E6" -> 3, "p6" -> 4|>;
pui = <|"C" -> {1, 1}, "E2&E1" -> {1, 1/2}, "E4&E5" -> {1, 1/2}, "p1" -> {1/2, 1/3}, "p7" -> {1, 1/2}, "E5&E6" -> {1/2, 1/3}, "p6" -> {1/3, 1/4}|>;
chk["levels, own rates and Puiseux orders (bottom, top) agree with LR7/a1 e7-corners.m",
  And @@ Table[cornerByName[p]["level"] == lev[p] && cornerByName[p]["ownRate"] == own[p] && cornerByName[p]["puiseux"] == pui[p], {p, names}] &&
   cornerByName["C-"]["level"] == 102 && cornerByName["C-"]["ownRate"] == 1 && cornerByName["C+"]["ownRate"] == 1];
chk["the same data in w5-rep's rep.m (levels, Puiseux orders) and w5-rest's tails (Puiseux orders)",
  And @@ Table[rep["corners"][p]["level"] == lev[p] && rep["corners"][p]["puiseuxBottomTop"] == pui[p] && rest["tails"]["puiseux"][p] == pui[p], {p, names}]];
(* the split set *)
Sopt = {205/2, 311/3, 209/2, 213/2, 217/2};
Wst = rep["bounds"]["Wstar"];
inW[S_] := Wst[Global`S0][[1]] <= S[[1]] <= Wst[Global`S0][[2]] && Wst[Global`S1][[1]] < S[[2]] <= Wst[Global`S1][[2]] &&
   Wst[Global`S2][[1]] < S[[3]] <= Wst[Global`S2][[2]] && Wst[Global`S3][[1]] < S[[4]] <= Wst[Global`S3][[2]] && Wst[Global`S4][[1]] < S[[5]] <= Wst[Global`S4][[2]];
Print["  W* (rep.m; S0 closed, S1..S4 left-open): ", Normal[Wst]];
Print["  S_opt = ", Sopt, " = ", N[Sopt, 7]];
chk["S_opt lies in W* (the admissible set of w5-rep and w5-rest)", inW[Sopt] && rest["admissibleSplits"]["admissible"]["S2"][[2]] == 419/4];
regIv[S_] := <|"C" -> {102, S[[1]]}, "E2&E1" -> {S[[1]], S[[2]]}, "E4&E5" -> {S[[2]], S[[3]]}, "p1" -> {S[[3]], S[[4]]}, "p7" -> {S[[4]], S[[5]]},
   "E5&E6" -> {S[[5]], 113}, "band" -> {113, 116}, "p6" -> {116, Infinity}|>;
regOrder = {"C", "E2&E1", "E4&E5", "p1", "p7", "E5&E6", "band", "p6"};
RI = regIv[Sopt];
(* usable ranges (levels) of the corner charts used as corner charts *)
usable = <|"E2&E1" -> 103 + dE21["range"], "p1" -> 105 + dp1["range"], "p7" -> 107 + dp7["range"], "E4&E5" -> 104 + dE45["rangeS"],
   "E5&E6" -> 110 + dE56["rangeS"], "p6" -> 122 + dp6["range"]["cauchy"]|>;
Print["  usable ranges (levels; E4&E5, E5&E6 Tier S): ", Normal[usable]];
chk["every corner region of S_opt lies in the usable range (pointwise and Cauchy bounds) of its corner chart; B_C in the node chart (S0 <= 102 + 7/12)",
  (And @@ Table[usable[p][[1]] <= RI[p][[1]] && (usable[p][[2]] === Infinity || RI[p][[2]] <= usable[p][[2]]), {p, names}]) &&
   Sopt[[1]] <= 102 + dC["range"]["offsetMaxCauchy"] && dC["range"]["offsetMaxCauchy"] == 7/12];
chk["the band [113, 116] is the certified band of w5-band and of w5-rest", band["band"]["levels"] == {113, 116} && rest["band"]["range"] == {113, 116}];
chk["the chart handovers of the rest lemma (cubic 103 + 1/4, quartic 104 + 1/2) are compatible with S_opt (S1 >= 103 + 1/4, S2 >= 104 + 1/2)",
  rest["regions"]["chartHandovers"]["cubicAsOtherArm"] == 413/4 && rest["regions"]["chartHandovers"]["quarticAsOtherArm"] == 209/2 &&
   Sopt[[2]] >= 413/4 && Sopt[[3]] >= 209/2];

(* ======================================================================================================== *)
section["A2. the rates of the FULL stored majorants (structural rate engine) on the regions of S_opt and on the usable ranges"];
(* the majorants: Theta_p (|theta_p| <= Theta_p), PhiBar_p (|Phi| <= N PhiBar_p) at p1, E5&E6, p6; DeltaBar and LBar at C (zz = |w3|) *)
maj = <|
   {"E2&E1", "Theta"} -> {dE21["monotone"]["Theta"], <||>}, {"p1", "Theta"} -> {dp1["monotone"]["Theta"], <||>},
   {"p1", "PhiBar"} -> {dp1["PhiBar"][Global`y, Global`delta], <||>}, {"p7", "Theta"} -> {dp7["monotone"]["Theta"], <||>},
   {"E4&E5", "Theta"} -> {dE45["ThetaS"]["top"], dE45["ThetaS"]["nodes"]},
   {"E5&E6", "Theta"} -> {dE56["Theta"]["top"], dE56["Theta"]["nodes"]}, {"E5&E6", "PhiBar"} -> {dE56["PhiBar"]["top"], dE56["PhiBar"]["nodes"]},
   {"p6", "Theta"} -> {dp6["Theta"][Global`y, Global`delta], <||>}, {"p6", "PhiBar"} -> {dp6["PhiBar"][Global`y, Global`delta], <||>},
   {"C", "DeltaBar"} -> {dC["Theta"]["DeltaBar"], <||>}, {"C", "LBar"} -> {dC["Theta"]["LBar"], <||>}|>;
majRate[key_, iv_] := (rateMemo = <||>; rateOf[maj[key][[1]], mkCtx[StringRiffle[key, "/"] <> ToString[iv], iv[[1]], iv[[2]], lev[key[[1]]], maj[key][[2]]]]);
(* the leading-form rates (from the leading forms of the majorants, LR7D4 Table D3 and the agents' reports) *)
Lsym = Global`L;
lfRate = <|
   {"E2&E1", "Theta"} -> Min[1, Lsym - 102, 104 - Lsym], {"p1", "Theta"} -> Min[1, Lsym - 103], {"p1", "PhiBar"} -> Min[1, (Lsym - 103)/2],
   {"p7", "Theta"} -> Min[5, Lsym - 102], {"E4&E5", "Theta"} -> Min[2, Lsym - 102, 107 - Lsym],
   {"E5&E6", "Theta"} -> Min[3, Lsym - 104, 114 - Lsym],
   {"E5&E6", "PhiBar"} -> Max[Min[3, 114 - Lsym, (Lsym - 104)/2, (118 - Lsym)/2], Min[(Lsym - 104)/2, (118 - Lsym)/2, (Lsym - 101)/3, (232 - 2 Lsym)/3]],
   {"p6", "Theta"} -> Min[4, Lsym - 114], {"p6", "PhiBar"} -> Min[4, Lsym - 114, (Lsym - 110)/3],
   {"C", "DeltaBar"} -> 3/2, {"C", "LBar"} -> 103 - Lsym|>;
lfNote = <|{"E2&E1", "Theta"} -> "delta (343/81 + 1/y + 2y)", {"p1", "Theta"} -> "(3/2) delta [+ delta^2/(4y)]", {"p1", "PhiBar"} -> "2 Ups(C (1/2 + K6 y^(-1/2))/(1 - 3A)), C ~ delta",
   {"p7", "Theta"} -> "delta^5 (2 + 1/y)", {"E4&E5", "Theta"} -> "delta^2 (2 + nuBar/y) + (200/99) delta^3 y",
   {"E5&E6", "Theta"} -> "(3/2) delta^3 + (9/2) delta^4 y + delta^6/(4y)", {"E5&E6", "PhiBar"} -> "nlog1m(xPhi), xPhi = min(max(2 Kc, Kch), max(Kch, Kc13)), Kc ~ delta^3 + delta^4 y",
   {"p6", "Theta"} -> "(28/3) delta^4 + (3/11) delta^8/y", {"p6", "PhiBar"} -> "0.722 delta^4 + 0.997 delta^4 y^(-1/3) + 0.214 delta^8 y^(-3/4) + 0.2 delta^8/y",
   {"C", "DeltaBar"} -> "delta^2 (1 + 1/|w3|), |w3| >= (7/10) e^(-t/2)", {"C", "LBar"} -> "1.107 delta |w3| + ..., |w3| <= 3.1 e^((L - 102) t)"|>;
regOfKey[key_] := key[[1]];
fullRate = <||>; usableRate = <||>;
Do[Module[{iv = RI[regOfKey[key]], ivU, f, fU, g},
   f = majRate[key, iv]; fullRate[key] = f;
   ivU = If[key[[1]] === "C", {102, 102 + 7/12}, usable[key[[1]]]];
   fU = majRate[key, ivU]; usableRate[key] = fU;
   g = plFromExpr[lfRate[key], Lsym, iv[[1]], iv[[2]]];
   Print["  ", StringPadRight[StringRiffle[key, " "], 15], " on ", iv, ":  ", plShow[f]];
   Print["      on the usable range ", ivU, ":  ", plShow[fU]];
   Print["      leading form ", lfNote[key]];
   chk["rate of the full majorant " <> StringRiffle[key, " "] <> " = the leading-form rate on the region of S_opt", plEqual[f, g]]], {key, Keys[maj]}];
chk["every bounded head and denominator of the majorants has an argument of rate >= 0 (decaying or bounded) on its interval",
  AllTrue[rateRecord, (#[[3]] === Infinity || #[[3]] >= 0) &]];
Print["  bounded heads/denominators recorded: ", Length[rateRecord], ";  min rate of their arguments: ", Min[Select[#[[3]] & /@ rateRecord, NumericQ]]];

(* ======================================================================================================== *)
section["A3. the rest rates (w5-rest) re-derived from the tail rates; the extra terms re-verified dominated"];
tr = rest["tailRates"]; arms = {"base", "cubic", "quartic", "quadratic"};
trPL[A_, lo_, hi_] := plFromFunction[tr[A], lo, hi];
Print["  tail rates: ", Table[A -> plShow[trPL[A, 102, 130]], {A, arms}]];
chk["tail rates = the Puiseux order times the distance to the nearest corner level of the arm (E7 rmk:E6Itails), on [102, 130]",
  plEqual[trPL["base", 102, 130], plLine[-102, 1, 102, 130]] &&
   plEqual[trPL["cubic", 102, 130], plFromExpr[Piecewise[{{103 - Lsym, Lsym <= 103}, {Min[(Lsym - 103)/2, (105 - Lsym)/2], Lsym <= 105}}, (Lsym - 105)/3], Lsym, 102, 130]] &&
   plEqual[trPL["quartic", 102, 130], plFromExpr[Piecewise[{{104 - Lsym, Lsym <= 104}, {Min[(Lsym - 104)/2, (110 - Lsym)/2], Lsym <= 110},
       {Min[(Lsym - 110)/3, (122 - Lsym)/3], Lsym <= 122}}, (Lsym - 122)/4], Lsym, 102, 130]] &&
   plEqual[trPL["quadratic", 102, 130], plFromExpr[Piecewise[{{107 - Lsym, Lsym <= 107}}, (Lsym - 107)/2], Lsym, 102, 130]]];
others = rest["regions"]["otherArms"];
restPL[R_, lo_, hi_] := plFromFunction[rest["regions"]["restRate"][R], lo, hi];
chk["w5-rest's rest rate of every region = the minimum of the tail rates of the base and the arms other than the corner arm (all arms in the band)",
  And @@ Table[Module[{iv = If[R === "p6", {116, 140}, rest["regions"]["maximalIntervals"][R]]},
     plEqual[restPL[R, iv[[1]], iv[[2]]], plMin[trPL[#, iv[[1]], iv[[2]]] & /@ others[R]]]], {R, Keys[others]}]];
ext = rest["regions"]["extraTerms"];
domOK = True; nExt = 0;
Do[Do[Module[{iv = et[[3]], lo, hi, r = RI[R]},
     lo = Max[iv[[1]], r[[1]]];
     hi = Which[iv[[2]] === Infinity, r[[2]], r[[2]] === Infinity, iv[[2]], True, Min[iv[[2]], r[[2]]]];
     If[hi === Infinity || lo < hi, nExt++;
      If[! plGeq[plFromFunction[et[[2]], lo, hi], restPL[R, lo, hi]], domOK = False; Print["   NOT dominated: ", R, " ", et[[1]]]]]], {et, ext[R]}], {R, Keys[ext]}];
Print["  extra terms of w5-rest overlapping the regions of S_opt: ", nExt];
chk["every extra term of w5-rest (corner-arm invariant roots, other-arm chart terms) is >= the rest rate where it occurs in a region of S_opt", domOK];

(* ======================================================================================================== *)
section["A4. rho_S for S_opt: the terms of every region, the split values, the binding terms"];
(* the terms of each region (name -> PL on the region interval) *)
regTerms[S_] := Module[{ri = regIv[S], t = <||>, iv},
   (* B_C: the C pieces (own rate 1: critical-point shift and r^J; L-term and Delta-term), the arms in B_C (as in E6) *)
   iv = ri["C"];
   t["C"] = <|"own rate 1 (critical-point shift, r^J)" -> plConst[1, iv[[1]], iv[[2]]],
      "C L-term (LBar)" -> majRate[{"C", "LBar"}, iv], "C Delta-term (DeltaBar)" -> majRate[{"C", "DeltaBar"}, iv],
      "cubic tail" -> trPL["cubic", iv[[1]], iv[[2]]], "quartic tail" -> trPL["quartic", iv[[1]], iv[[2]]], "quadratic tail" -> trPL["quadratic", iv[[1]], iv[[2]]]|>;
   Do[iv = ri[p];
    t[p] = Join[<|"rest (other arms, base)" -> restPL[p, iv[[1]], iv[[2]]], "own rate " <> ToString[own[p]] -> plConst[own[p], iv[[1]], iv[[2]]],
       "Theta_" <> p -> majRate[{p, "Theta"}, iv]|>,
      If[MemberQ[{"p1", "E5&E6", "p6"}, p], <|"PhiBar_" <> p -> majRate[{p, "PhiBar"}, iv]|>, <||>]], {p, names}];
   iv = ri["band"];
   t["band"] = <|"rest (all arms in the band; quartic = band tail)" -> restPL["band", 113, 116],
      "band: true quartic arm (w5-band rho)" -> rateOfFunction[band["rate"]["rhoYDelta"], "bandrho", 113, 116, 110],
      "band: big root f1" -> rateOfFunction[band["rate"]["bigRootYDelta"], "bandbig", 113, 116, 110]|>;
   t];
TS = regTerms[Sopt];
rhoReg[terms_] := Association[KeyValueMap[#1 -> plMin[Values[#2]] &, terms]];
RS = rhoReg[TS];
Do[Print["  ", StringPadRight[R, 6], RI[R], ": ", plShow[RS[R]]], {R, regOrder}];
(* split values *)
splitLines[S_] := {S[[1]], S[[2]], S[[3]], S[[4]], S[[5]], 113, 116};
crossTails[S_] := Module[{x = splitLines[S]}, {
    <|"C top tail (S0 - 102)" -> pui["C"][[2]] (x[[1]] - 102), "E2&E1 bottom tail (103 - S0)" -> pui["E2&E1"][[1]] (103 - x[[1]]),
      "label-3 connector on S0: min(103 - S0, S0 - 101.5)" -> Min[103 - x[[1]], x[[1]] - 203/2]|>,
    <|"E2&E1 top tail (S1 - 103)/2" -> pui["E2&E1"][[2]] (x[[2]] - 103), "E4&E5 bottom tail (104 - S1)" -> pui["E4&E5"][[1]] (104 - x[[2]])|>,
    <|"E4&E5 top tail (S2 - 104)/2" -> pui["E4&E5"][[2]] (x[[3]] - 104), "p1 bottom tail (105 - S2)/2" -> pui["p1"][[1]] (105 - x[[3]])|>,
    <|"p1 top tail (S3 - 105)/3" -> pui["p1"][[2]] (x[[4]] - 105), "p7 bottom tail (107 - S3)" -> pui["p7"][[1]] (107 - x[[4]])|>,
    <|"p7 top tail (S4 - 107)/2" -> pui["p7"][[2]] (x[[5]] - 107), "E5&E6 bottom tail (110 - S4)/2" -> pui["E5&E6"][[1]] (110 - x[[5]])|>,
    <|"E5&E6 top tail (113 - 110)/3" -> pui["E5&E6"][[2]] (113 - 110)|>,
    <|"p6 bottom tail, small roots (122 - 116)/3" -> pui["p6"][[1]] (122 - 116), "p6 bottom tail, big root (122 - 116)" -> (122 - 116)|>}];
splitVals[S_, terms_] := Module[{x = splitLines[S], ct = crossTails[S], pairs = {{"C", "E2&E1"}, {"E2&E1", "E4&E5"}, {"E4&E5", "p1"}, {"p1", "p7"}, {"p7", "E5&E6"}, {"E5&E6", "band"}, {"band", "p6"}}},
   Table[Module[{lo = pairs[[i, 1]], hi = pairs[[i, 2]], all},
     all = Join[Association[KeyValueMap[("below: " <> #1) -> plEval[#2, x[[i]]] &, terms[lo]]],
       Association[KeyValueMap[("above: " <> #1) -> plEval[#2, x[[i]]] &, terms[hi]]],
       Association[Table[("tail rate " <> A) -> plEval[trPL[A, 102, 130], x[[i]]], {A, arms}]], ct[[i]]];
     <|"line" -> x[[i]], "value" -> Min[Values[all]], "binding" -> Keys[Select[all, # == Min[Values[all]] &]], "all" -> all|>], {i, 7}]];
SV = splitVals[Sopt, TS];
Do[Print["  split ", StringPadRight[ToString[sv["line"], InputForm], 6], " rho = ", sv["value"], "   binding: ", sv["binding"]], {sv, SV}];
chk["lower semicontinuity: every split value is <= the limits of rho_S from both adjacent regions",
  And @@ Table[Module[{i = k}, SV[[i]]["value"] <= plEval[RS[regOrder[[i]]], SV[[i]]["line"]] && SV[[i]]["value"] <= plEval[RS[regOrder[[i + 1]]], SV[[i]]["line"]]], {k, 7}]];
chk["rho_S > 0 on [102, oo): every region minimum and every split value is positive",
  (And @@ Table[plMinValue[RS[R]] > 0, {R, regOrder}]) && (And @@ Table[sv["value"] > 0, {sv, SV}])];
chk["on the last region [116, oo) rho_S has slope >= 0 on its unbounded last piece (so c_S(a) is attained)", Last[RS["p6"]["c"]][[2]] >= 0];

(* ======================================================================================================== *)
section["A5. a*(S_opt), the values of rho_S, c_S(a), and c_S(a) > 20a iff a < a*"];
(* candidates: the interior break points of the region functions and the split lines *)
cands[RSx_, SVx_] := Module[{pts = {{102, plEval[RSx["C"], 102], "level of C (left end of B_C)"}}},
   Do[Module[{f = RSx[R], lo, hi}, lo = plLo[f]; hi = plHi[f];
      pts = Join[pts, ({#, plEval[f, #], "interior of " <> R} & /@ Select[f["x"], (# =!= Infinity && lo < # && (hi === Infinity || # < hi)) &])]], {R, regOrder}];
   Join[pts, ({#["line"], #["value"], "split"} & /@ SVx)]];
CS = cands[RS, SV];
CS = SortBy[CS, First];
Print["  candidate points (level, rho_S, kind): ", Length[CS]];
Do[Print["     ", StringPadRight[ToString[c[[1]], InputForm], 7], " = ", StringPadRight[nf[c[[1]]], 9], " rho = ", StringPadRight[ToString[c[[2]], InputForm], 7], "  ", c[[3]]], {c, CS}];
aStarOf[CSx_] := Min[Table[c[[2]]/(122 - c[[1]]), {c, Select[CSx, #[[1]] < 122 &]}]];
aStar = aStarOf[CS];
argA = Select[CS, #[[1]] < 122 && #[[2]]/(122 - #[[1]]) == aStar &];
rhoMin = Min[CS[[All, 2]]];
Print["  a*(S_opt) = ", aStar, " = ", nf[aStar], ", attained at ", argA];
Print["  min rho_S = ", rhoMin, " at ", Select[CS, #[[2]] == rhoMin &][[All, 1]]];
chk["a*(S_opt) = 1/70, attained only at the split S2 = 209/2", aStar == 1/70 && argA[[All, 1]] == {209/2}];
chk["min rho_S = 1/4, attained only at S2 = 209/2", rhoMin == 1/4 && Select[CS, #[[2]] == rhoMin &][[All, 1]] == {209/2}];
sv2 = SV[[3]];
Print["  the terms at S2 = 209/2 with rate 1/4: ", sv2["binding"]];
chk["the binding terms at S2: the E4&E5 top tail and the p1 bottom tail (crossing terms), with the rest of B_E4&E5 (cubic tail) and of B_p1 (quartic tail)",
  SubsetQ[sv2["binding"], {"E4&E5 top tail (S2 - 104)/2", "p1 bottom tail (105 - S2)/2", "below: rest (other arms, base)", "above: rest (other arms, base)"}]];
(* values at the split points and corner levels *)
rhoAt[x_] := Module[{s = SelectFirst[SV, #["line"] == x &, None]}, If[s =!= None, s["value"],
    plEval[RS[SelectFirst[regOrder, (RI[#][[1]] <= x && (RI[#][[2]] === Infinity || x <= RI[#][[2]])) &]], x]]];
Print["  rho_S at the split lines ", splitLines[Sopt], ": ", rhoAt /@ splitLines[Sopt]];
Print["  rho_S at the corner levels 102, 103, 104, 105, 107, 110, 122: ", rhoAt /@ {102, 103, 104, 105, 107, 110, 122}];
chk["rho_S at the lines (S0, ..., S4, 113, 116) = (1/2, 1/3, 1/4, 1/2, 3/4, 1, 2) and at the levels (102, 103, 104, 105, 107, 110, 122) = (1, 1, 1/2, 1/2, 2/3, 3/2, 4)",
  (rhoAt /@ splitLines[Sopt]) == {1/2, 1/3, 1/4, 1/2, 3/4, 1, 2} && (rhoAt /@ {102, 103, 104, 105, 107, 110, 122}) == {1, 1, 1/2, 1/2, 2/3, 3/2, 4}];
(* c_S(a) as an exact PL concave function of a on [0, 1/3]: the minimum of the lines rho(x) + a (x - 102) over the candidates *)
cSlines = Table[{c[[2]] - 0, c[[1]] - 102}, {c, CS}];
cS[a_] := Min[Table[l[[1]] + l[[2]] a, {l, cSlines}]];
cSPL = plMin[Table[plLine[l[[1]], l[[2]], 0, 1/3], {l, cSlines}]];
Print["  c_S(a) on [0, 1/3]: ", StringReplace[plShow[cSPL], "L" -> "a"]];
Print["  c_S(a) at a = 0, 1/200, 1/100, 1/70: ", cS /@ {0, 1/200, 1/100, 1/70}];
(* c_S(a) - 20 a = min over candidates of (rho(x) - a (122 - x)) (candidates with x >= 122 have rho > 0); positive iff a < min rho/(122 - x) *)
chk["c_S(a) > 20 a for a = 0, 1/1000, 1/100, 1/71 and c_S(1/70) = 20/70 (equality at a*)",
  cS[0] > 0 && cS[1/1000] > 20/1000 && cS[1/100] > 20/100 && cS[1/71] > 20/71 && cS[1/70] == 20/70];
chk["c_S(a) - 20 a is a PL function of a that is positive on [0, 1/70) and vanishes at 1/70: the identity c_S(a) - 20a = min_x(rho(x) - a(122 - x))",
  Module[{g = plBin[cSPL, plLine[0, -20, 0, 1/3], Plus]}, plEval[g, 1/70] == 0 && plMinValue[plRestrict[g, 0, 1/70]] == 0 &&
    plArgMin[plRestrict[g, 0, 1/70]] == {1/70} && plEval[g, 0] > 0]];
chk["c_S(a) >= 1/4 for all a in [0, 1/3] (min rho_S = 1/4)", plMinValue[cSPL] >= 1/4];

(* ======================================================================================================== *)
section["A6. optimality: no split set in W* does better; the box of optimal split sets"];
(* the S2 crossing tails: a*(S) <= rho_S(S2)/(122 - S2) <= min((S2 - 104)/2, (105 - S2)/2)/(122 - S2) <= 1/70 *)
g2 = plFromExpr[Min[(Lsym - 104)/2, (105 - Lsym)/2], Lsym, 104, 419/4];
g2ratioMax = Max[Table[plEval[g2, x]/(122 - x), {x, g2["x"]}]];
chk["for every S2 in (104, 105 - 1/4]: min((S2 - 104)/2, (105 - S2)/2) <= (122 - S2)/70, with equality only at S2 = 209/2; hence a*(S) <= 1/70 on W*",
  g2ratioMax == 1/70 && Select[g2["x"], plEval[g2, #]/(122 - #) == 1/70 &] == {209/2} &&
   (* exact algebra: (x - 104)/2 <= (122 - x)/70 iff x <= 209/2 and (105 - x)/2 <= (122 - x)/70 iff x >= 209/2 *)
   Reduce[(Lsym - 104)/2 <= (122 - Lsym)/70, Lsym, Reals] === (Lsym <= 209/2) && Reduce[(105 - Lsym)/2 <= (122 - Lsym)/70, Lsym, Reals] === (Lsym >= 209/2)];
(* the box: for each other split i, the set of x in its window with (value of the split at x)/(122 - x) >= 1/70, where the value of a split at x
   is the minimum of the two adjacent region functions (on their maximal intervals), the tail rates and the crossing tails at x;
   and the region functions on the maximal intervals with ratio >= 1/70 *)
maxIv = <|"C" -> {102, 1231/12}, "E2&E1" -> {409/4, 1659/16}, "E4&E5" -> {103, 419/4}, "p1" -> {104, 427/4}, "p7" -> {105, 439/4}, "E5&E6" -> {107, 113}, "band" -> {113, 116}, "p6" -> {116, Infinity}|>;
Smax = {1231/12, 1659/16, 209/2, 427/4, 439/4};
(* region functions on the maximal intervals (the terms do not depend on S) *)
Tmax = Module[{t = regTerms[Smax]}, Join[t, <|"E2&E1" -> regTerms[{409/4, 1659/16, 209/2, 427/4, 439/4}]["E2&E1"],
     "E4&E5" -> Association[KeyValueMap[#1 -> plRestrict[#2, 103 + 1/1000000, 419/4] &, regTerms[{409/4, 103 + 1/1000000, 419/4, 427/4, 439/4}]["E4&E5"]]],
     "p1" -> regTerms[{409/4, 1659/16, 104 + 1/1000000, 427/4, 439/4}]["p1"], "p7" -> regTerms[{409/4, 1659/16, 209/2, 105 + 1/1000000, 439/4}]["p7"],
     "E5&E6" -> regTerms[{409/4, 1659/16, 209/2, 427/4, 107 + 1/1000000}]["E5&E6"]|>]];
RSmax = rhoReg[Tmax];
ratioSet[f_, lo_, hi_] := Module[{g = plRestrict[f, lo, hi], pts}, pts = Select[g["x"], # =!= Infinity && # < 122 &];
   {Min[Table[plEval[g, x]/(122 - x), {x, pts}]], pts}];
Print["  region functions on the maximal intervals: min of rho/(122 - L):"];
Do[Module[{iv = RSmax[R]["x"][[{1, -1}]], m}, m = ratioSet[RSmax[R], iv[[1]], iv[[2]]][[1]];
   Print["     ", StringPadRight[R, 6], {plLo[RSmax[R]], plHi[RSmax[R]]}, ": ", m, " = ", nf[m]]], {R, regOrder}];
(* the split-value function of split i at x (exact PL in x on the window) *)
splitFun[i_, lo_, hi_] := Module[{pairs = {{"C", "E2&E1"}, {"E2&E1", "E4&E5"}, {"E4&E5", "p1"}, {"p1", "p7"}, {"p7", "E5&E6"}}, fs, xx = Lsym},
   fs = Join[Values[plRestrict[#, lo, hi] & /@ Tmax[pairs[[i, 1]]]], Values[plRestrict[#, lo, hi] & /@ Tmax[pairs[[i, 2]]]],
     Table[trPL[A, lo, hi], {A, arms}],
     plFromExpr[#, xx, lo, hi] & /@ (Values[crossTails[{xx, xx, xx, xx, xx}][[i]]])];
   plMin[fs]];
win = {{409/4, 1231/12}, {103 + 1/1000000, 1659/16}, {104 + 1/1000000, 419/4}, {105 + 1/1000000, 427/4}, {107 + 1/1000000, 439/4}};
(* the set {x : h(x) >= 0}, h(x) := f(x) - (122 - x)/70 (f the split-value function): h is linear between consecutive break points, so
   the set is computed exactly from the break points and the zeros of h on the pieces *)
exactBox[i_] := Module[{f = splitFun[i, win[[i, 1]], win[[i, 2]]], h, xs, zs, goodPts},
   h = plBin[f, plLine[-122/70, 1/70, win[[i, 1]], win[[i, 2]]], Plus];
   zs = Flatten[Table[Module[{a = h["c"][[j, 1]], b = h["c"][[j, 2]], x0 = h["x"][[j]], x1 = h["x"][[j + 1]]},
       If[b != 0 && x0 <= -a/b <= x1, {-a/b}, {}]], {j, Length[h["c"]]}]];
   xs = Union[h["x"], zs];
   goodPts = Select[xs, plEval[h, #] >= 0 &];
   {Min[goodPts], Max[goodPts], And @@ Table[plEval[h, x] >= 0, {x, Select[xs, Min[goodPts] <= # <= Max[goodPts] &]}]}];
EB = Table[{i - 1, exactBox[i]}, {i, {1, 2, 4, 5}}];
Print["  optimal box (split i: {lo, hi, h >= 0 on [lo, hi]}): ", EB, " = ", N[EB, 7]];
chk["each optimal interval is an interval inside the window and contains the coordinate of S_opt",
  And @@ Table[Module[{i = e[[1]], b = e[[2]]}, b[[3]] && b[[1]] <= Sopt[[i + 1]] <= b[[2]]], {e, EB}]];
chk["the region functions on the maximal intervals have rho/(122 - L) >= 1/70 except possibly at the window ends (checked: the interior minima are attained at split ends)",
  Module[{ok = True}, Do[Module[{f = RSmax[R], pts}, pts = Select[f["x"], (# =!= Infinity && # < 122 && plLo[f] < # && (plHi[f] === Infinity || # < plHi[f])) &];
      If[pts =!= {} && Min[Table[plEval[f, x]/(122 - x), {x, pts}]] < 1/70, ok = False; Print["   interior ratio below 1/70 in ", R]]], {R, regOrder}]; ok]];
(* a* for some other split sets, for comparison *)
aStarS[S_] := Module[{T = regTerms[S], R2, SV2}, R2 = rhoReg[T]; SV2 = splitVals[S, T]; aStarOf[cands[R2, SV2]]];
Shalf = {205/2, 207/2, 209/2, 106, 217/2};
Print["  a* for the halfway splits ", Shalf, ": ", aStarS[Shalf]];
Print["  a* for the box corners: lower ", aStarS[{EB[[1, 2, 1]], EB[[2, 2, 1]], 209/2, EB[[3, 2, 1]], EB[[4, 2, 1]]}],
  ", upper ", aStarS[{EB[[1, 2, 2]], EB[[2, 2, 2]], 209/2, EB[[3, 2, 2]], EB[[4, 2, 2]]}]];
chk["a*(S) = 1/70 at the two extreme corners of the optimal box", aStarS[{EB[[1, 2, 1]], EB[[2, 2, 1]], 209/2, EB[[3, 2, 1]], EB[[4, 2, 1]]}] == 1/70 &&
   aStarS[{EB[[1, 2, 2]], EB[[2, 2, 2]], 209/2, EB[[3, 2, 2]], EB[[4, 2, 2]]}] == 1/70];

(* ======================================================================================================== *)
section["A7. the crossing-tail bounds apply at S_opt for all t >= 8 (the model variable lies in the range of each tail bound)"];
(* |lambda| = e^{(S - L_p) t}; at t >= 8: bottoms e^{-c t} <= 1/(1 + 8 c) (e^x >= 1 + x), tops e^{c t} >= 1 + 8 c *)
tailRanges = {
   {"S0: C top (|lambda_C| >= 4)", Sopt[[1]] - 102, ">=", 4}, {"S0: E2&E1 bottom (A1, |lambda| <= 7/50)", Sopt[[1]] - 103, "<=", 7/50},
   {"S1: E2&E1 top (A1, |lambda| >= 1/2)", Sopt[[2]] - 103, ">=", 1/2}, {"S1: E4&E5 bottom (A1, <= 7/50)", Sopt[[2]] - 104, "<=", 7/50},
   {"S2: E4&E5 top (A1, >= 1/2)", Sopt[[3]] - 104, ">=", 1/2}, {"S2: p1 bottom (A2, <= 1/16)", Sopt[[3]] - 105, "<=", 1/16},
   {"S3: p1 top (A2, > 1)", Sopt[[4]] - 105, ">=", 2}, {"S3: p7 bottom (A1, <= 7/50)", Sopt[[4]] - 107, "<=", 7/50},
   {"S4: p7 top (A1, >= 1/2)", Sopt[[5]] - 107, ">=", 1/2}, {"S4: E5&E6 bottom (A2, <= 1/16)", Sopt[[5]] - 110, "<=", 1/16},
   {"113: E5&E6 top (A2, > 1)", 113 - 110, ">=", 2}, {"116: p6 bottom (A3, <= 1/64)", 116 - 122, "<=", 1/64}};
(* e^x >= 1 + x + x^2/2 + x^3/6 =: ex3(x) for x >= 0; at t >= 8 a top value e^{c t} >= ex3(8 c), a bottom value e^{-|c| t} <= 1/ex3(8 |c|) *)
ex3[x_] := 1 + x + x^2/2 + x^3/6;
tailOK = Table[Module[{c = tr7[[2]]}, If[tr7[[3]] === ">=", c > 0 && ex3[8 c] >= tr7[[4]], c < 0 && 1/ex3[-8 c] <= tr7[[4]]]], {tr7, tailRanges}];
Do[Print["  ", tailRanges[[k, 1]], ": offset ", tailRanges[[k, 2]], "  ", tailOK[[k]]], {k, Length[tailRanges]}];
chk["all twelve crossing-tail bounds apply at S_opt for every t >= 8 (monotone in t: tops increase, bottoms decrease)", And @@ tailOK];
(* the same over the whole box B*, with the wider certified ranges of Lemma TAILS: A1 bottom |lambda| <= 1/5 (2y/(1 - 4y) <= 10 y),
   A2 bottom |lambda| <= 1/8 (w5-rest bottomWide), A3 bottom <= 1/64; tops A1 >= 1/2, A2 >= 2, C >= 4.  For each crossing the worst end of
   the interval of its split is taken (largest offset for a bottom, smallest for a top). *)
bl = {EB[[1, 2, 1]], EB[[2, 2, 1]], 209/2, EB[[3, 2, 1]], EB[[4, 2, 1]]}; bh = {EB[[1, 2, 2]], EB[[2, 2, 2]], 209/2, EB[[3, 2, 2]], EB[[4, 2, 2]]};
tailRangesBox = {
   {"S0: C top", bl[[1]] - 102, ">=", 4}, {"S0: E2&E1 bottom (A1)", bh[[1]] - 103, "<=", 1/5},
   {"S1: E2&E1 top (A1)", bl[[2]] - 103, ">=", 1/2}, {"S1: E4&E5 bottom (A1)", bh[[2]] - 104, "<=", 1/5},
   {"S2: E4&E5 top (A1)", bl[[3]] - 104, ">=", 1/2}, {"S2: p1 bottom (A2)", bh[[3]] - 105, "<=", 1/8},
   {"S3: p1 top (A2)", bl[[4]] - 105, ">=", 2}, {"S3: p7 bottom (A1)", bh[[4]] - 107, "<=", 1/5},
   {"S4: p7 top (A1)", bl[[5]] - 107, ">=", 1/2}, {"S4: E5&E6 bottom (A2)", bh[[5]] - 110, "<=", 1/8},
   {"113: E5&E6 top (A2)", 113 - 110, ">=", 2}, {"116: p6 bottom (A3)", 116 - 122, "<=", 1/64}};
tailOKbox = Table[Module[{c = tr7[[2]]}, If[tr7[[3]] === ">=", c > 0 && ex3[8 c] >= tr7[[4]], c < 0 && 1/ex3[-8 c] <= tr7[[4]]]], {tr7, tailRangesBox}];
Do[Print["  box: ", tailRangesBox[[k, 1]], ": worst offset ", tailRangesBox[[k, 2]], " = ", nf[tailRangesBox[[k, 2]]], "  ", tailOKbox[[k]]], {k, Length[tailRangesBox]}];
chk["all twelve crossing-tail bounds apply on the whole box B* for every t >= 8 (wider certified ranges: A1 bottom <= 1/5, A2 bottom <= 1/8)", And @@ tailOKbox];
ctrl["claim 'the A1 bottom range 7/50 suffices on the whole box' fails (p7 at S3 = 427/4: 1/ex3(2) > 7/50)", ! (1/ex3[2] <= 7/50)];
(* the obstacle distances of w5-rep at S_opt, t = 8 (the connectors of the pieces stay away from the critical values) *)
dist = Table[d["bound"] /. {Global`S0 -> Sopt[[1]], Global`S1 -> Sopt[[2]], Global`S2 -> Sopt[[3]], Global`S3 -> Sopt[[4]], Global`S4 -> Sopt[[5]], Global`t -> 8}, {d, rep["bounds"]["distances"]}];
Print["  obstacle distances from the bounding lines at S_opt, t = 8 (w5-rep formulas): ", N[dist, 4]];
chk["at S_opt every obstacle is at distance > 1 from every split line bounding its region, for all t >= 8 (the distances increase in t)",
  Min[dist] > 1 && AllTrue[rep["bounds"]["distances"], (Coefficient[#["bound"], Global`t] /. {Global`S0 -> Sopt[[1]], Global`S1 -> Sopt[[2]], Global`S2 -> Sopt[[3]], Global`S3 -> Sopt[[4]], Global`S4 -> Sopt[[5]]}) > 0 &]];
(* condition (D) of the proof of the located bound: in the model plane of the corner p a point of a split line, and the connector from it
   (log-length |theta_p| <= thetaBound_p), stay at log-distance >= dist - 2 thetaBound_p > 0 from the model critical values (the true
   obstacle sits at log lambda* - theta_p(obstacle)); so it suffices that dist > 2 thetaBound_p for all t >= 8.  The distances are linear
   in S (each in one S_i) with positive t-coefficient, so over the box B* the minimum is at an end of the S_i interval, at t = 8. *)
thB = <|"C" -> 1/100, "E2&E1" -> dE21["thetaBoundCertifiedMax"], "E4&E5" -> dE45["thetaBoundS"], "p1" -> dp1["thetaBoundCertifiedMax"],
   "p7" -> dp7["thetaBoundCertifiedMax"], "E5&E6" -> dE56["thetaBoundS"], "p6" -> dp6["thetaBound"]|>;
Print["  thetaBound per chart (Tier S where applicable; C: the connector length |Delta_C/lambda| <= 1.13 DeltaBar, threshold 1/100): ", N[Normal[thB], 6]];
boxEnds = {{EB[[1, 2, 1]], EB[[1, 2, 2]]}, {EB[[2, 2, 1]], EB[[2, 2, 2]]}, {209/2, 209/2}, {EB[[3, 2, 1]], EB[[3, 2, 2]]}, {EB[[4, 2, 1]], EB[[4, 2, 2]]}};
Ssym = {Global`S0, Global`S1, Global`S2, Global`S3, Global`S4};
distBoxMin = Table[Module[{b = d["bound"] /. Global`t -> 8, vals},
    vals = Flatten[Table[b /. Thread[Ssym -> Table[boxEnds[[i, j[[i]]]], {i, 5}]], {j, Tuples[{1, 2}, 5]}]];
    {d["corner"], d["side"], d["line"], N[Min[vals], 5], N[2 thB[d["corner"]], 5], Min[vals] > 2 thB[d["corner"]]}], {d, rep["bounds"]["distances"]}];
Print["  over B*, t = 8 (corner, side, line, min distance, 2 thetaBound, ok): "]; Do[Print["     ", r], {r, distBoxMin}];
tCoefBoxMin = Min[Flatten[Table[Coefficient[d["bound"], Global`t] /. Thread[Ssym -> Table[boxEnds[[i, j[[i]]]], {i, 5}]], {d, rep["bounds"]["distances"]}, {j, Tuples[{1, 2}, 5]}]]];
Print["  minimum t-coefficient of the distances over the corners of B*: ", tCoefBoxMin];
chk["condition (D) on the whole box B*: every obstacle distance from the split lines of its region exceeds 2 thetaBound of its chart at t = 8, and every distance increases in t on B* (so (D) holds for all t >= 8)",
  AllTrue[distBoxMin, Last] && tCoefBoxMin > 0];
ctrl["claim 'condition (D) holds with the crude bound 3 x 1/3 = 1 on the whole box' fails (p7 against S3 = 427/4: 0.6137 < 1)",
  ! AllTrue[distBoxMin, #[[4]] > 1 &]];

(* ======================================================================================================== *)
section["A8. controls (each must fail)"];
ctrl["a majorant with an added term delta y^2 (rate 1 - 2 (L - 103)) does NOT keep the E2&E1 rate on the region of S_opt",
  ! plEqual[(rateMemo = <||>; rateOf[dE21["monotone"]["Theta"] + Global`ep^2 Global`yP^2, mkCtx["ctrl1", RI["E2&E1"][[1]], RI["E2&E1"][[2]], 103]]), fullRate[{"E2&E1", "Theta"}]]];
ctrl["the rate engine refuses a majorant with a negative coefficient (it aborts)",
  CheckAbort[rateOf[Global`delta - Global`delta^2/Global`y, mkCtx["ctrl2", 104, 105, 104]]; False, True]];
ctrl["the rate engine refuses an unbounded denominator 1/(1 - y) on a range where y grows (it aborts)",
  CheckAbort[rateOf[Global`delta/(1 - Global`y), mkCtx["ctrl3", 104, 106, 104]]; False, True]];
ctrl["claim 'a*(S) = 1/70 also for S2 = 104.6' fails (a*(S) < 1/70 off the optimum)", aStarS[{205/2, 311/3, 523/5, 213/2, 217/2}] < 1/70];
ctrl["claim 'a*(S) = 1/70 for the halfway S1 = 103.5' fails (the split S1 then binds)", aStarS[Shalf] < 1/70];
ctrl["claim 'c_S(a) > 20 a at a = a* = 1/70' fails (equality)", ! (cS[1/70] > 20/70)];
ctrl["claim 'the rest rate of B_p7 uses the cubic top order 1/2' fails (it is 1/3)",
  ! plEqual[restPL["p7", 105 + 1/10, 439/4], plMin[{trPL["base", 105 + 1/10, 439/4], plFromExpr[(Lsym - 105)/2, Lsym, 105 + 1/10, 439/4], trPL["quartic", 105 + 1/10, 439/4]}]]];
ctrl["claim 'a PL function with a decreasing last piece on [116, oo) is >= a constant' fails (plGeq)", ! plGeq[plLine[120, -1, 116, Infinity], plConst[1, 116, Infinity]]];
ctrl["claim 'the infimum is attained' fails for a region term of slope -1 on [116, oo) (plMinValue = -oo)", plMinValue[plMin[{RS["p6"], plLine[120, -1, 116, Infinity]}]] === -Infinity];
ctrl["claim 'S2 = 105 is in W*' fails (obstacle condition)", ! inW[{205/2, 311/3, 105, 213/2, 217/2}]];
ctrl["claim 'S0 = 102.2 is in W*' fails", ! inW[{511/5, 311/3, 209/2, 213/2, 217/2}]];
ctrl["claim 'adding ep^2 zz^2 to LBar keeps the L-term rate 103 - L' fails (2 (102 - L) + 1 < 103 - L above 102)",
  ! plEqual[(rateMemo = <||>; rateOf[dC["Theta"]["LBar"] + Global`ep^2 Global`zz^2, mkCtx["ctrl4", 102, 205/2, 102]]), fullRate[{"C", "LBar"}]]];
ctrl["claim 'a* = 1/70 without the binding terms at S2' fails (with the S2 value replaced by 1, a* > 1/70: the S2 terms are what binds)",
  Module[{cs2 = CS /. {209/2, 1/4, "split"} -> {209/2, 1, "split"}}, aStarOf[cs2] > 1/70]];
ctrl["claim 'a wrong input hash prefix is accepted' fails", ! StringStartsQ[hashes["rest.m"], "eda05298"]];
ctrl["claim 'the own rate of p6 is 3 in e7-corners.m' fails", ! (cornerByName["p6"]["ownRate"] == 3)];
ctrl["claim 'B_E2&E1 = [S0, 103.7] lies in the usable range of the E2&E1 chart' fails (usable up to 103 + 11/16)", ! (103 + 7/10 <= usable["E2&E1"][[2]])];
ctrl["claim 'S0 just below the optimal interval (7262/71 - 1/1000) keeps a* = 1/70' fails",
  aStarS[{7262/71 - 1/1000, 311/3, 209/2, 213/2, 217/2}] < 1/70];
ctrl["claim 'S4 just above the optimal interval (1864/17 + 1/1000) keeps a* = 1/70' fails",
  aStarS[{205/2, 311/3, 209/2, 213/2, 1864/17 + 1/1000}] < 1/70];
ctrl["claim 'the p1 bottom tail range y <= 1/16 holds at S2 = 104.9 for t >= 8' fails (e^{-0.8} > 1/16 at t = 8: 1/ex3(0.8) > 1/16)",
  1/ex3[8/10] > 1/16];
ctrl["claim 'the obstacle distances stay > 1 at S2 = 104.8' fails (p1 against S2)",
  Module[{d = SelectFirst[rep["bounds"]["distances"], #["corner"] == "p1" && #["side"] == "lo" &]}, (d["bound"] /. {Global`S2 -> 524/5, Global`t -> 8}) < 1]];
ctrl["claim 'an extra term 104 - L on B_E4&E5 = [S1, S2] is dominated by its rest rate' fails (it is not, beyond 103 + 2/3; w5-rest's handover at 103 + 1/4 is needed)",
  ! plGeq[plFromExpr[104 - Lsym, Lsym, 103 + 2/3, 209/2], restPL["E4&E5", 103 + 2/3, 209/2]]];
ctrl["claim 'the lower semicontinuity check accepts a split value above a side limit' fails",
  ! (SV[[3]]["value"] + 1 <= plEval[RS["E4&E5"], 209/2])];

(* ======================================================================================================== *)
section["A9. data file data/loc.m"];
locData = <|"agent" -> "w5-loc (workflow 5, task D5), 8 Oct 2026", "script" -> "loc-a.wls", "Sopt" -> Sopt, "regions" -> RI, "regionOrder" -> regOrder,
   "lines" -> splitLines[Sopt], "terms" -> Association[KeyValueMap[#1 -> Association[KeyValueMap[#1 -> plShow[#2] &, #2]] &, TS]],
   "termsPL" -> TS, "rhoRegionPL" -> RS, "splitValues" -> (KeyDrop[#, "all"] & /@ SV), "splitAll" -> SV,
   "candidates" -> CS, "aStar" -> aStar, "aStarArg" -> argA, "rhoMin" -> rhoMin,
   "cS" -> <|"lines" -> cSlines, "PL on [0, 1/3] (variable a)" -> plShow[cSPL], "PL" -> cSPL, "values" -> {{0, cS[0]}, {1/200, cS[1/200]}, {1/100, cS[1/100]}, {1/70, cS[1/70]}}|>,
   "majorantRates" -> Association[KeyValueMap[StringRiffle[#1, " "] -> <|"region" -> plShow[#2], "usable" -> plShow[usableRate[#1]]|> &, fullRate]],
   "optimalBox" -> EB, "aStarHalfway" -> aStarS[Shalf], "inputs" -> hashes,
   "note" -> "rho_S per region = min of the listed terms (rates of e^{-r t}); at a split line the min over both adjacent regions, all tail rates and the crossing tails (and the label-3 connector on S0). PL functions: <|x -> break points, c -> {a, b} meaning a + b L|>."|>;
If[writeData, Global`pkgPut[locData, FileNameJoin[{myDir, "data", "loc.m"}]]; Print["  written data/loc.m, sha256 ", sha256[FileNameJoin[{myDir, "data", "loc.m"}]]];
  chk["data/loc.m re-read: a* and the split values", Module[{d = Global`pkgGet[FileNameJoin[{myDir, "data", "loc.m"}]]}, d["aStar"] == 1/70 && (#["value"] & /@ d["splitValues"]) == (#["value"] & /@ SV)]],
  Print["  (nowrite: data/loc.m not written)"]];
summaryExit[];
