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
(* v4-scan.wls t SET [nPhi] -- reviewer v-rev4: NUMERICAL STRESS TEST of the pointwise bounds |theta_p| <= Theta_p (and the Phi bounds of
   p1 and E5&E6) on the exact fibre (NOT a proof; see v4lib.wl).  For each level L of the set SET and each phase of lambda_C on a grid of nPhi
   values, the upper-sheet fibre point is computed and |theta_p|/Theta_p is evaluated for every chart whose POINTWISE (widened) range contains
   the offset L - L_p, with Theta_p AS STORED in the agents' data files.  For each (level, chart) the worst phase is refined by golden-section
   search, and the refined worst point is recomputed with the Newton polish on the raw orbit sums (independent of the Levi form); the
   upper-sheet properties are checked on every point.  Levels are chosen at the range ends of the charts (the binding places). *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/v4lib.wl"];
argv = Rest[$ScriptCommandLine];
tArg = ToExpression[argv[[1]]]; setName = argv[[2]]; nPhi = If[Length[argv] >= 3, ToExpression[argv[[3]]], 36];
precT = Which[tArg <= 12, 110, tArg <= 16, 150, True, 220];
Print["v4-scan.wls  ", DateString[], "   t = ", tArg, "   set ", setName, "   nPhi = ", nPhi, "   prec ", precT, "   (NUMERICAL stress test, not a proof)"];
Do[Print["  data ", f, "  sha256 ", sha[cpDir <> f]], {f, datFiles}];
setT[tArg, precT];

(* level sets (levels L = L_p + offset; exact where the offset is a range end) *)
lv = <|
  "lowA" -> {102 + 3/32, 102 + 5/32, 102 + 3/16, 102 + 1/4, 102 + 17/64, 102 + 21/64},
  "midA1" -> {103 + Log[1/4]/tArg, 103 + 3/64, 103 + 7/64, 103 + 11/16, 103 + 3/4},
  "midA2" -> {104 + 5/64, 104 + 3/32, 104 + 9/64, 104 + 5/32, 105 + Log[4/27]/tArg},
  "midB" -> {106 + 43/64, 106 + 47/64, 106 + 27/32, 106 + 29/32, 107 + Log[1/4]/tArg, 108},
  "hiA" -> {110 + Log[4/27]/tArg, 111 + 1/2, 113 + 17/32, 113 + 19/32, 113 + 45/64, 113 + 49/64},
  "hiB" -> {114, 114 + 1/16, 115, 122 + Log[27/256]/tArg, 126},
  "endsLo" -> {102 + 3/32, 102 + 3/16, 102 + 17/64, 103 + 3/64, 103 + 3/4},
  "endsHi" -> {104 + 5/64, 104 + 3/32, 106 + 47/64, 106 + 29/32, 113 + 19/32, 113 + 49/64, 114},
  "smoke" -> {102 + 3/16, 113 + 49/64}|>;
nGold = If[Length[argv] >= 4, ToExpression[argv[[4]]], 34];
levels = lv[setName];
phis = Table[N[2 Pi (j + 1/7)/nPhi, prec], {j, 0, nPhi - 1}];

ratiosAll[pt_] := Association[Table[k -> ratioAt[pt, k], {k, chartKeys}]];
phiAll[pt_] := <|"p1" -> phiRatioAt[pt, "p1"], "E5E6X" -> phiRatioAt[pt, "E5E6X"]|>;
lCof[L_, ph_] := N[Exp[(L - 102) tt + I ph], prec + 40];

best = <||>; bestPhi = <||>; sheetOK = True; nPts = 0; worstSheet = 0; worstNode = 0;
recordPt[pt_] := (nPts++;
   worstSheet = Max[worstSheet, pt["baseDev"]];
   If[Abs[pt["lC"]] >= 2, worstNode = Max[worstNode, pt["nodeDev"]]];
   If[! TrueQ[pt["baseDev"] <= 1/100 && (Abs[pt["lC"]] < 2 || pt["nodeDev"] <= 1001/1000)], sheetOK = False]);

section["phase scans"];
Do[Module[{L = Lv, rows},
   rows = Table[Module[{pt = pointAt[lCof[L, ph], False], rs, ps}, recordPt[pt]; rs = ratiosAll[pt]; ps = phiAll[pt];
      {ph, rs, ps}], {ph, phis}];
   Do[Module[{vals = Select[Table[{r[[1]], r[[2]][k]}, {r, rows}], NumericQ[#[[2]]] &]},
      If[vals =!= {}, Module[{m = MaximalBy[vals, #[[2]] &][[1]]}, best[{L, k}] = m]]], {k, chartKeys}];
   Do[Module[{vals = Select[Table[{r[[1]], r[[3]][k]}, {r, rows}], NumericQ[#[[2]]] &]},
      If[vals =!= {}, Module[{m = MaximalBy[vals, #[[2]] &][[1]]}, bestPhi[{L, k}] = m]]], {k, {"p1", "E5E6X"}}];
   Print["  L = ", nf[L, 8], ": ", StringRiffle[KeyValueMap[#1[[2]] <> " " <> nf[#2[[2]], 6] &, KeySelect[best, #[[1]] === L &]], ", "],
    If[Length[KeySelect[bestPhi, #[[1]] === L &]] > 0, "   Phi: " <> StringRiffle[KeyValueMap[#1[[2]] <> " " <> nf[#2[[2]], 6] &, KeySelect[bestPhi, #[[1]] === L &]], ", "], ""],
    tmL[]]],
  {Lv, levels}];

(* golden-section refinement of the worst phase, then the raw-orbit Newton polish at the refined point *)
section["refinement of the worst phase and Newton polish on the raw orbit sums"];
gold[f_, a0_, b0_, n_] := Module[{a = a0, b = b0, g = (Sqrt[5] - 1)/2, c, d, fc, fd},
   c = b - g (b - a); d = a + g (b - a); fc = f[c]; fd = f[d];
   Do[If[fc >= fd, b = d; d = c; fd = fc; c = b - g (b - a); fc = f[c], a = c; c = d; fc = fd; d = a + g (b - a); fd = f[d]], {n}];
   If[fc >= fd, {c, fc}, {d, fd}]];
final = <||>; finalPhi = <||>; margins = <||>; polishOK = True; maxDefect = 0; maxShift = 0; maxDiff = 0;
Do[Module[{L = key[[1]], k = key[[2]], ph0 = best[key][[1]], dph = 2 Pi/nPhi, fr, ptP, rP, rU, mrg},
   fr = gold[Function[ph, Module[{pt = pointAt[lCof[L, ph], False], v}, recordPt[pt]; v = ratioAt[pt, k]; If[NumericQ[v], v, -1]]], ph0 - dph, ph0 + dph, nGold];
   ptP = pointAt[lCof[L, fr[[1]]], True]; recordPt[ptP];
   rP = ratioAt[ptP, k]; rU = fr[[2]];
   (* the absolute margin Theta - |theta| at the refined point *)
   mrg = Module[{cn = cornerOf[k], lam = MpN[cornerOf[k]] ptP["lC"]}, ThetaOf[thetaKey[k]][Abs[lam], N[Exp[-tt], 40]] - Abs[thetaOf[ptP, cn]]];
   margins[key] = mrg;
   maxDefect = Max[maxDefect, ptP["newton"]["defect"]]; maxShift = Max[maxShift, ptP["shift"]];
   If[NumericQ[rP] && NumericQ[rU], maxDiff = Max[maxDiff, Abs[rP - rU]]];
   If[! TrueQ[ptP["newton"]["defect"] < 10^-(prec - 30)], polishOK = False];
   final[key] = {fr[[1]], Max[rU, If[NumericQ[rP], rP, 0]], best[key][[2]]};
   Print["  L = ", nf[L, 8], "  ", StringPadRight[k, 6], " grid max ", nf[best[key][[2]], 8], "  refined ", nf[rU, 14], "  polished ", nf[rP, 14],
    "  margin Theta - |theta| ", sf[mrg], "  at arg lambda_C = ", nf[fr[[1]], 10], "  (Newton its ", ptP["newton"]["it"], ", raw defect ", sf[ptP["newton"]["defect"]],
    ", max log10 term ", nf[ptP["newton"]["maxLog10Term"], 4], ", shift ", sf[ptP["shift"]], ")"]],
  {key, Keys[best]}];
Do[Module[{L = key[[1]], k = key[[2]], ph0 = bestPhi[key][[1]], dph = 2 Pi/nPhi, fr},
   fr = gold[Function[ph, Module[{pt = pointAt[lCof[L, ph], False], v}, recordPt[pt]; v = phiRatioAt[pt, k]; If[NumericQ[v], v, -1]]], ph0 - dph, ph0 + dph, 12];
   finalPhi[key] = Max[fr[[2]], bestPhi[key][[2]]];
   Print["  L = ", nf[L, 8], "  Phi ", StringPadRight[k, 6], " grid max ", nf[bestPhi[key][[2]], 8], "  refined ", nf[fr[[2]], 10]]],
  {key, Keys[bestPhi]}];

section["results (numerical sanity; not part of any proof)"];
Print["  fibre points computed: ", nPts, ";  max |base - 1| ", sf[worstSheet], ";  max |w3 + lambda_C| (|lambda_C| >= 2) ", nf[worstNode, 10]];
chk["SANITY: every computed fibre point is on the upper sheet (base data within 1/100 of 1 and |w3 + lambda_C| <= 1001/1000 when |lambda_C| >= 2)", sheetOK];
chk["SANITY: the Newton on the RAW orbit sums, started 10^-6 away, converges back to the point at every refined worst point (relative defect < 10^-(prec - 30)); max defect " <> sf[maxDefect] <>
   ", max relative change of w " <> sf[maxShift] <> ", max change of the ratio " <> sf[maxDiff], polishOK && maxDiff < 10^-20 && maxShift < 10^-40];
Do[Module[{ks = Select[Keys[final], #[[2]] === k &], mx},
   If[ks =!= {}, mx = Max[final[#][[2]] & /@ ks];
    chk["SANITY: " <> k <> ": |theta|/Theta <= 1 at all " <> ToString[Length[ks]] <> " levels of the set (max " <> nf[mx, 14] <> " at L = " <>
      nf[MaximalBy[ks, final[#][[2]] &][[1, 1]], 8] <> "; smallest margin Theta - |theta| " <> sf[Min[margins /@ ks]] <> ")", mx <= 1 && Min[margins /@ ks] > 0]]], {k, chartKeys}];
Do[Module[{ks = Select[Keys[finalPhi], #[[2]] === k &], mx},
   If[ks =!= {}, mx = Max[finalPhi /@ ks];
    chk["SANITY: Phi bound at " <> k <> " (max_i |phi_i| against the stored PhiBar) holds at all levels of the set (max ratio " <> nf[mx, 8] <> ")", mx <= 1]]],
  {k, {"p1", "E5E6X"}}];
(* controls: the test is sensitive *)
Module[{mx = Max[Join[{0}, Values[final][[All, 2]]]]},
  ctrl["the stress test is not vacuous: some refined ratio exceeds 0.9, so a majorant 10% smaller would be refuted (max " <> nf[mx, 8] <> ")", mx > 9/10]];
Module[{L = levels[[1]], pt, bad = 0},
  pt = pointAt[lCof[L, phis[[1]]], False];
  Do[Module[{cn = cornerOf[k], lamW, th},
     lamW = MpN[cn] Qn[[1]] pt["lC"];          (* a wrong normalisation: an extra factor Q1 *)
     th = Abs[Log[pt["lex"][cn]/lamW]];
     If[th > 1, bad++]], {k, chartKeys}];
  ctrl["a wrong normalisation lambda -> Q1 lambda gives |theta| > 1 for every chart at the first point (" <> ToString[bad] <> " of " <> ToString[Length[chartKeys]] <> ")",
   bad == Length[chartKeys]]];
summaryExit[];
