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
(* loc-c.wls -- agent w5-loc (E7 large radius, workflow 5, task D5), 8 Oct 2026.
   NUMERICAL SANITY CHECK (NOT PART OF THE PROOF): the structural rates r(L) of the stored majorants (loc-a A2) are valid and sharp.
   At sample levels of each region of S_opt (the break points of r, the region ends and midpoints) and t = 16, 32, 64 the normalised
   majorant R(t) = M(e^{(L - Lp) t}, e^{-t}) e^{r(L) t} is evaluated in 60-digit arithmetic: it must stay bounded and change by a factor in
   [0.8, 1.25] from t = 32 to t = 64 (a rate too large would make R grow, a rate too small would make it decay).  At C the majorants depend
   on zz = |w3|; R uses the larger of the values at zz = (34/10) e^{(L - 102) t} and zz = (3/4) e^{-t/2} (the two ends of the range of |w3|).
   Controls: with r - 1/16 the ratio falls below 0.8 (the test detects a rate that is too small).
   Usage: run-wl-par.sh 540 loc-c.wls *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "loc-lib.wl"}]];
lr7d4 = (Global`pkgVProj <> "/work/route2e7/lr7d4");
Print["loc-c.wls  ", DateString[], "  (w5-loc: numerical sanity of the majorant rates; NOT part of the proof)"];
dE21 = Global`pkgGet[lr7d4 <> "/d3-a12/data/local-E2E1.m"]; dp1 = Global`pkgGet[lr7d4 <> "/d3-a12/data/local-p1.m"]; dp7 = Global`pkgGet[lr7d4 <> "/d3-a12/data/local-p7.m"];
dE45 = Global`pkgGet[lr7d4 <> "/d3-quart/data/local-E4E5.m"]; dE56 = Global`pkgGet[lr7d4 <> "/d3-quart/data/local-E5E6.m"]; dp6 = Global`pkgGet[lr7d4 <> "/d3-a3/data/local-p6.m"];
dC = Global`pkgGet[lr7d4 <> "/d3-node/data/local-C.m"];
prec = 60;
lev = <|"C" -> 102, "E2&E1" -> 103, "E4&E5" -> 104, "p1" -> 105, "p7" -> 107, "E5&E6" -> 110, "p6" -> 122|>;
RI = <|"C" -> {102, 205/2}, "E2&E1" -> {205/2, 311/3}, "E4&E5" -> {311/3, 209/2}, "p1" -> {209/2, 213/2}, "p7" -> {213/2, 217/2},
   "E5&E6" -> {217/2, 113}, "p6" -> {116, 130}|>;
(* numerical heads *)
numHeads = {Global`Ups -> (#/(1 - #) &), Global`Inv1m -> (1/(1 - #) &), Global`inv1m -> (1/(1 - #) &), Global`nlog1m -> (-Log[1 - #] &),
   Global`phiF -> (#/(1 - #) &), Global`invSqrt1m -> (1/Sqrt[1 - #] &), Global`opsInv -> (1/(1 + Sqrt[1 - #]) &), Global`sqrtU -> (Sqrt[#] &),
   Global`cbrtU -> (#^(1/3) &), Global`expF -> (Exp[#] &), Global`maxF -> (Max[Flatten[{##}]] &), Global`minF -> (Min[Flatten[{##}]] &)};
dagEval[top_, nodes_, dv_, yv_] := Module[{cache = <||>, ev},
   ev[name_] := If[KeyExistsQ[cache, name], cache[name],
     cache[name] = N[(nodes[name] /. {Global`dl -> dv, Global`yy -> yv}) /. Global`nd[n_] :> ev[n] /. numHeads, prec]];
   N[(top /. Global`nd[n_] :> ev[n]) /. numHeads, prec]];
monoEval[e_, tv_, yv_] := N[(e /. {Global`ep -> Exp[-tv/2], Global`yP -> yv, Global`yM -> 1/yv}) /. numHeads, prec];
funEval[f_, dv_, yv_] := N[f[yv, dv], prec];
evalM[key_, Lv_, tv_] := Module[{dv = N[Exp[-tv], prec], yv = N[Exp[(Lv - lev[key[[1]]]) tv], prec]},
   Switch[key,
    {"E2&E1", "Theta"}, monoEval[dE21["monotone"]["Theta"], tv, yv], {"p1", "Theta"}, monoEval[dp1["monotone"]["Theta"], tv, yv],
    {"p7", "Theta"}, monoEval[dp7["monotone"]["Theta"], tv, yv], {"p1", "PhiBar"}, funEval[dp1["PhiBar"], dv, yv],
    {"E4&E5", "Theta"}, dagEval[dE45["ThetaS"]["top"], dE45["ThetaS"]["nodes"], dv, yv],
    {"E5&E6", "Theta"}, dagEval[dE56["Theta"]["top"], dE56["Theta"]["nodes"], dv, yv],
    {"E5&E6", "PhiBar"}, dagEval[dE56["PhiBar"]["top"], dE56["PhiBar"]["nodes"], dv, yv],
    {"p6", "Theta"}, funEval[dp6["Theta"], dv, yv], {"p6", "PhiBar"}, funEval[dp6["PhiBar"], dv, yv],
    {"C", "DeltaBar"}, Max[N[dC["Theta"]["DeltaBar"] /. {Global`ep -> Exp[-tv/2], Global`zz -> 34/10 Exp[(Lv - 102) tv]}, prec],
      N[dC["Theta"]["DeltaBar"] /. {Global`ep -> Exp[-tv/2], Global`zz -> 3/4 Exp[-tv/2]}, prec]],
    {"C", "LBar"}, Max[N[dC["Theta"]["LBar"] /. {Global`ep -> Exp[-tv/2], Global`zz -> 34/10 Exp[(Lv - 102) tv]}, prec],
      N[dC["Theta"]["LBar"] /. {Global`ep -> Exp[-tv/2], Global`zz -> 3/4 Exp[-tv/2]}, prec]]]];
majExpr = <|{"E2&E1", "Theta"} -> {dE21["monotone"]["Theta"], <||>}, {"p1", "Theta"} -> {dp1["monotone"]["Theta"], <||>},
   {"p1", "PhiBar"} -> {dp1["PhiBar"][Global`y, Global`delta], <||>}, {"p7", "Theta"} -> {dp7["monotone"]["Theta"], <||>},
   {"E4&E5", "Theta"} -> {dE45["ThetaS"]["top"], dE45["ThetaS"]["nodes"]}, {"E5&E6", "Theta"} -> {dE56["Theta"]["top"], dE56["Theta"]["nodes"]},
   {"E5&E6", "PhiBar"} -> {dE56["PhiBar"]["top"], dE56["PhiBar"]["nodes"]}, {"p6", "Theta"} -> {dp6["Theta"][Global`y, Global`delta], <||>},
   {"p6", "PhiBar"} -> {dp6["PhiBar"][Global`y, Global`delta], <||>}, {"C", "DeltaBar"} -> {dC["Theta"]["DeltaBar"], <||>},
   {"C", "LBar"} -> {dC["Theta"]["LBar"], <||>}|>;
results = {}; ctrlRatios = {}; ctrlRatiosUp = {};
Do[Module[{iv = RI[key[[1]]], r, pts, rows},
   rateMemo = <||>;
   r = rateOf[majExpr[key][[1]], mkCtx[StringRiffle[key, "/"], iv[[1]], iv[[2]], lev[key[[1]]], majExpr[key][[2]]]];
   pts = Union[Join[Select[r["x"], # =!= Infinity &], {iv[[1]], (iv[[1]] + iv[[2]])/2, iv[[2]]}, Table[(r["x"][[j]] + If[r["x"][[j + 1]] === Infinity, r["x"][[j]] + 2, r["x"][[j + 1]]])/2, {j, Length[r["x"]] - 1}]]];
   rows = Table[Module[{rL = plEval[r, Lv], R16, R32, R64},
      {R16, R32, R64} = Table[evalM[key, Lv, tv] Exp[rL tv], {tv, {16, 32, 64}}];
      AppendTo[ctrlRatios, (R64 Exp[-64/16])/(R32 Exp[-32/16])];
      AppendTo[ctrlRatiosUp, (R64 Exp[64/16])/(R32 Exp[32/16])];
      {Lv, rL, R16, R32, R64, R64/R32}], {Lv, pts}];
   Print["  ", StringPadRight[StringRiffle[key, " "], 14], " rate ", plShow[r]];
   Do[Print["      L = ", StringPadRight[ToString[N[rw[[1]], 7]], 10], " r = ", StringPadRight[ToString[rw[[2]], InputForm], 9],
      " R(16), R(32), R(64) = ", nf[rw[[3]]], ", ", nf[rw[[4]]], ", ", nf[rw[[5]]],
      "   R(64)/R(32) = ", nf[rw[[6]]]], {rw, rows}];
   AppendTo[results, {key, rows}]], {key, Keys[majExpr]}];
allRatios = Flatten[Table[rw[[6]], {res, results}, {rw, res[[2]]}]];
allR = Flatten[Table[rw[[3 ;; 5]], {res, results}, {rw, res[[2]]}]];
Print["  ratio R(64)/R(32) over all ", Length[allRatios], " sample points: min ", N[Min[allRatios], 5], ", max ", N[Max[allRatios], 5]];
chk["SANITY: every normalised majorant is finite and positive at all samples (t = 16, 32, 64)", AllTrue[allR, (NumericQ[#] && # > 0 && # < 10^6) &]];
chk["SANITY: R(64)/R(32) in [0.8, 1.25] at every sample point: the rates are valid (no growth) and sharp (no decay)",
  AllTrue[allRatios, 8/10 <= # <= 125/100 &]];
ctrl["SANITY: with the rate lowered by 1/16 the ratio falls below 0.8 at every sample point (the test detects a rate that is too small)",
  AllTrue[ctrlRatios, # < 8/10 &]];
ctrl["SANITY: with the rate raised by 1/16 the ratio exceeds 1.25 at every sample point (the test detects a rate that is too large)",
  AllTrue[ctrlRatiosUp, # > 125/100 &]];
summaryExit[];
