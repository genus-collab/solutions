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
(* a2-out.wls -- agent a2: assemble the deliverable e7-corner-integrals.m (closed forms of the E7 corner integrals, exact in h, with a note) for
   the bookkeeping agent, and cross-check every entry against the library a2-lib.wl (whose closed forms were verified by a2-sym, a2-quad-a12,
   a2-quad-a3, a2-gapn, a2-plateau).  Symbols in the file: hh (the exponent h), q (= e^{i pi hh} in every Laurent polynomial), zz (= 2/hh),
   Q3, x3 (node data), n, k, i, j, a, b, c, gamma (formal). *)
$HistoryLength = 0;
a2Dir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
Global`pkgGet[a2Dir <> "a2-lib.wl"];
proj = Global`pkgVProj;
Print["a2-out.wls   ", DateString[]];
fx = Global`pkgGet[proj <> "/work/eki/data/e7lg-fix.m"];
Cinv = "Cinv" /. fx; lamP = "lamP" /. fx; om3 = Cinv[[3]];
g1 = Gamma[hh] Gamma[-2 hh]/Gamma[-hh]; g2 = Gamma[2 hh] Gamma[-3 hh]/Gamma[-hh]; g3 = Gamma[3 hh] Gamma[-4 hh]/Gamma[-hh];
toH[e_] := e /. q -> Exp[I Pi hh];
dd = {1, 1, 1, 2, 3, 4, 5}; marks = {2, 3, 4, 3, 2, 1, 2};
cornerRow[name_, model_, arm_, wts_, varpi_, beta_, pairText_, roots_, lst_, lcan_, labelObs_] := <|"corner" -> name, "model" -> model, "arm" -> arm,
   "tangentWeights" -> wts, "gammaFactor" -> Switch[wts, {-2, 4}, "G1", {-4, 6}, "G2", {-6, 8}, "G3", _, "none (fixed curve C)"],
   "varpi" -> varpi, "varpiMinusOmega3" -> varpi - om3, "kappaOverKappaC" -> Times @@ (Qs^(-(varpi - om3))),
   "level" -> varpi . dd, "phaseOverPi" -> -(2/48) varpi . marks, "betaP" -> beta, "collidingPair" -> pairText, "cornerRoots" -> roots,
   "lambdaStar" -> lst, "logLambdaStarCan" -> lcan, "labelObservedTrack7" -> labelObs|>;
Qs = Array[Qsym, 7];
corners = {
   cornerRow["C-", "C", "node 3", "fixed curve", om3, {0, 0, 1, 0, 0, 0, 0}, "w3 = +r (node root)", {3}, (1 - rr)^2, "2 Log[1 - r]", "4"],
   cornerRow["C+", "C", "node 3", "fixed curve", om3, {0, 0, 1, 0, 0, 0, 0}, "w3 = -r (node root)", {3}, (1 + rr)^2, "2 Log[1 + r]", "1"],
   cornerRow["E2&E1", "A1", "{2,1}", {-2, 4}, lamP[[1]]/2, {0, 1, 0, 0, 0, 0, 0}, "e2 = e3", {2}, -1/4, -Log[4] + I Pi, "3"],
   cornerRow["E4&E5", "A1", "{4,5,6}", {-2, 4}, lamP[[3]]/2, {0, 0, 0, 1, 0, 0, 0}, "f3 = f4", {4}, -1/4, -Log[4] + I Pi, "3'"],
   cornerRow["p1", "A2", "{2,1}", {-4, 6}, lamP[[2]]/2, {1, 0, 0, 0, 0, 0, 0}, "e1 = e2", {1, 2}, 4/27, Log[4/27], "2"],
   cornerRow["p7", "A1", "{7}", {-2, 4}, lamP[[6]]/2, {0, 0, 0, 0, 0, 0, 1}, "g1 = g2", {7}, -1/4, -Log[4] + I Pi, "2''"],
   cornerRow["E5&E6", "A2", "{4,5,6}", {-4, 6}, lamP[[4]]/2, {0, 0, 0, 0, 1, 0, 0}, "f2 = f3", {5, 4}, 4/27, Log[4/27], "2'"],
   cornerRow["p6", "A3", "{4,5,6}", {-6, 8}, lamP[[5]]/2, {0, 0, 0, 0, 0, 1, 0}, "f1 = f2", {6, 5, 4}, -27/256, Log[27/256] + I Pi, "1'"]};
Print["  corners (level, phase/pi, kappa/kappa_C):"];
Do[Print["    ", StringPadRight[c["corner"], 6], c["model"], "  level ", c["level"], "  phase/pi ", c["phaseOverPi"], "  kappa/kappa_C = ", InputForm[c["kappaOverKappaC"]],
   "  lambda* = ", InputForm[c["lambdaStar"]]], {c, corners}];
chk["O1: the levels of the eight corners are {102, 102, 103, 104, 105, 107, 110, 122} (track7-events V4) and the scale weights are lamP/2 of e7lg-fix.m",
  Sort[#["level"] & /@ corners] == {102, 102, 103, 104, 105, 107, 110, 122}];
chk["O2: varpi - omega_3 = alpha_2, alpha_4, 2 alpha_1 + alpha_2, alpha_7, alpha_4 + 2 alpha_5, alpha_4 + 2 alpha_5 + 3 alpha_6 for E2&E1, E4&E5, p1, p7, E5&E6, p6",
  (#["varpiMinusOmega3"] & /@ corners[[3 ;; 8]]) == {{0, 1, 0, 0, 0, 0, 0}, {0, 0, 0, 1, 0, 0, 0}, {2, 1, 0, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 0, 1}, {0, 0, 0, 1, 2, 0, 0}, {0, 0, 0, 1, 2, 3, 0}}];

(* the A_n data as Laurent polynomials in q times the Gamma factor *)
a1 = <|"model" -> "v^2 - v = lambda  (lambda = v (v - 1)); lambda* = -1/4 at v = 1/2",
   "gaps" -> "gap n = strip between o_{n-1} and o_n (o_k = log(1/4) + i pi (2k+1)), centre line Im ell_p = 2 pi n, lambda > 0 there, lambda^hh = q^{2n} |lambda|^hh",
   "labels" -> "bottom: vL = 1 + lambda + .., vs = 1 - vL (functions of lambda); top: v+- = 1/2 +- e^{ell_p/2}(1 + e^{-ell_p}/4)^{1/2}",
   "oneForm" -> "(1/2)<gamma, beta_p> dlog(v/(1-v)) on the sheet vL",
   "K" -> (q^2 - 1) g1, "Kin" -> (q^2 + 1) g1,
   "Kdef" -> "K: int_{s=1}^{inf} lambda^hh dlog(v/(1-v)), lambda = -s/4, log lambda = log(s/4) + i pi, v = 1/2 + (i/2) sqrt(s-1); Kin: FP int_{s=1}^{0}, v = 1/2 + sqrt(1-s)/2",
   "P0" -> <|"vL" -> -2 g1, "vs" -> 2 g1|>, "P0note" -> "with the form dlog(v/(1-v)); with dlog v alone: P0[vL] = -G1, P0[vs] = G1",
   "Pn" -> "P_n[x] = q^{2n} P_0[x] (x = vL, vs)",
   "relabelTop" -> "vL -> v+, vs -> v- (n even); vL -> v-, vs -> v+ (n odd)",
   "passRoot" -> -bb q^(2 n) g1, "passRootNote" -> "bb = <gamma, beta_p>; passage of (1/2)<gamma,beta_p> dlog(v/(1-v)) on vL in the gap n, bottom to top",
   "relations" -> {"P0[vL] = K - Kin", "(q^2 - 1) P0[vL] = -2 K (hairpin around o_0 on vL)"}|>;
a2 = <|"model" -> "v^3 - v^2 + lambda = 0  (lambda = v^2 (1 - v)); lambda* = 4/27 at v = 2/3",
   "gaps" -> "gap n = strip between o_n and o_{n+1} (o_k = log(4/27) + 2 pi i k), centre line Im ell_p = pi (2n+1), lambda < 0 there, lambda^hh = q^{2n+1} |lambda|^hh",
   "labels" -> "bottom: v1 = 1 - lambda + .., v2, v3 = +-e^{ell_p/2} + O(lambda); top: v^(k) = 1/3 + e^{(ell_p + i pi (2k+1))/3}(1 + ..), k in Z/3",
   "oneForm" -> "sum_i c_i dlog v_i, c = ((2a+b)/3, (b-a)/3, -(a+2b)/3), (a, b) = (<gamma, cornerRoots[[1]]>, <gamma, cornerRoots[[2]]>)",
   "K" -> (q^2 - q^-2) g2, "Kin" -> (q^2 + 1 + q^-2) g2,
   "Kdef" -> "K: int_{s=1}^{inf} lambda^hh dlog(va/vb), lambda = 4s/27 (real log), Im va > 0, vb = conj va; Kin: FP int_{s=1}^{0}, va in (2/3, 1), vb in (0, 2/3)",
   "P0" -> <|"v1" -> -(q^2 + 1) g2, "v2" -> q^2 g2, "v3" -> g2|>,
   "Pn" -> "P_n[v1] = q^{2n} P_0[v1]; P_n[v2] = q^{2n} P_0[v2], P_n[v3] = q^{2n} P_0[v3] (n even); P_n[v2] = q^{2n} P_0[v3], P_n[v3] = q^{2n} P_0[v2] (n odd)",
   "relabelTop" -> "v1 -> v^(2-n); (v2, v3) -> (v^(-n), v^(1-n)) (n even), (v^(1-n), v^(-n)) (n odd)",
   "passRootEven" -> q^(2 n) (-(aa + bb) - aa q^2) g2, "passRootOdd" -> q^(2 n) (-aa - (aa + bb) q^2) g2,
   "passRootNote" -> "aa, bb = a, b of oneForm; passage in the gap n (n even, resp. odd), bottom to top, on the sheet whose bottom labels (v1, v2, v3) carry (c1, c2, c3); top to bottom: minus this",
   "relations" -> {"P0[v1] - P0[v2] = -(K + Kin)", "P0[v1] + P0[v2] + P0[v3] = 0"}|>;
a3 = <|"model" -> "v^4 - v^3 - lambda = 0  (lambda = v^3 (v - 1)); lambda* = -27/256 at the double root v = 3/4; v^4 - v^3 + 27/256 = (v - 3/4)^2 (v^2 + v/2 + 3/16)",
   "gaps" -> "gap n = strip between o_{n-1} and o_n (o_k = log(27/256) + i pi (2k+1)), centre line Im ell_p = 2 pi n, lambda > 0 there, lambda^hh = q^{2n} |lambda|^hh",
   "labels" -> "bottom (|lambda| < 27/256): v1 = 1 + lambda + O(lambda^2); v_{j+2} = y(mu_j), mu_j = e^{(ell_p + i pi (2j+1))/3}, y = mu (1 - y)^{-1/3} = mu + mu^2/3 + .., j = 0, 1, 2 (on the gap-0 line: v2 upper, v3 negative real, v4 lower). top (|lambda| > 27/256): v^(k) = 1/4 + nu_k (1 + (3/32) nu_k^-2 + ..), nu_k = e^{(ell_p + 2 pi i k)/4}, k in Z/4",
   "oneForm" -> "sum_i c_i dlog v_i with v_i <-> f_i, c = ((3a+2b+c)/4, (-a+2b+c)/4, (-a-2b+c)/4, -(a+2b+3c)/4), (a, b, c) = (<gamma, alpha6>, <gamma, alpha5>, <gamma, alpha4>); for gamma = alpha6: dlog(v1/v2)",
   "K" -> (q^4 - q^-2) g3, "Kin" -> (q^4 + q^2 + 1 + q^-2) g3,
   "Kdef" -> "K: int_{s=1}^{inf} lambda^hh dlog(va/vb), lambda = -27 s/256, log lambda = log(27 s/256) + i pi (lift 0), va = the root continued from 3/4 with Im va > 0 (equivalently Im > 0 and Re > 1/4), vb = conj va; converges for Re hh < 1/4. Kin: FP int_{s=1}^{0}, same branch, va in (3/4, 1) (-> v1), vb in (0, 3/4) (-> v4 at lift 0); Kin is reached from K by rotating lambda - lambda* clockwise through pi",
   "KBeta" -> <|"K" -> q (q^-1 - q) Gamma[-4 hh] Gamma[1 + hh]/Gamma[1 - 3 hh], "Kin" -> q Gamma[3 hh] Gamma[1 + hh]/Gamma[1 + 4 hh]|>,
   "P0" -> <|"v1" -> -(q^2 + 1 + q^-2) g3, "v2" -> q^2 g3, "v3" -> g3, "v4" -> q^-2 g3|>,
   "P0Beta" -> <|"v1" -> Gamma[-4 hh] Gamma[1 + hh]/Gamma[1 - 3 hh], "v2" -> q^2 Gamma[3 hh] Gamma[-4 hh]/Gamma[-hh], "v3" -> Gamma[3 hh] Gamma[-4 hh]/Gamma[-hh], "v4" -> q^-2 Gamma[3 hh] Gamma[-4 hh]/Gamma[-hh]|>,
   "Pn" -> "P_n[v1] = q^{2n} P_0[v1];  P_n[v_{j+2}] = q^{2n} P_0[v_{Mod[j+n,3]+2}] = q^{2n + 2 - 2 Mod[j+n,3]} G3  (j = 0, 1, 2)",
   "PnExpr" -> q^(2 n) If[i == 1, -(q^2 + 1 + q^-2), q^(2 - 2 Mod[i - 2 + n, 3])] g3,
   "gapSheet" -> "the bottom label v_{j+2} of the gap n lies on the gap-0 sheet v_{Mod[j+n,3]+2}; v1 on v1",
   "relabelTop" -> "v1 -> v^(Mod[-n,4]);  v_{j+2} -> v^(Mod[Mod[j+n,3] + 1 - n, 4])  (j = 0, 1, 2; period 12 in n)",
   "relabelTopExpr" -> If[i == 1, Mod[-n, 4], Mod[Mod[i - 2 + n, 3] + 1 - n, 4]],
   "hairpin" -> "(P_{k+1} - P_k)[v1] = -q^{2k} K;  (P_{k+1} - P_k)[v_{j+2}] = +q^{2k} K for j = Mod[2-k, 3], 0 for the other two small labels",
   "relations" -> {"P0[v1] + P0[v2] + P0[v3] + P0[v4] = 0", "P0[v1] - P0[v4] = K - Kin (slide the gap-0 line up to o_0)",
     "P0[v1] - P0[v2] = -q^-2 (K + Kin) (slide it down to o_-1)", "(q^2 - 1) P0[v1] = -K (hairpin around o_0 on v1)"},
   "passRootMod3" -> {q^(2 n) (-aa q^2 - (aa + bb) - (aa + bb + cc) q^-2) g3, q^(2 n) (-aa - (aa + bb) q^-2 - (aa + bb + cc) q^2) g3,
     q^(2 n) (-aa q^-2 - (aa + bb) q^2 - (aa + bb + cc)) g3},
   "passRootNote" -> "entry m+1 for n = m mod 3 (m = 0, 1, 2); aa, bb, cc = a, b, c of oneForm; passage in the gap n (bottom to top) on the sheet whose bottom labels (v1, v2, v3, v4) carry (c1, c2, c3, c4); top to bottom: minus this. Equivalently -q^{2n} G3 sum_{j=0}^{2} m_{j+1} q^{2 - 2 Mod[j+n,3]}, (m1, m2, m3) = (a, a+b, a+b+c) = (c1-c2, c1-c3, c1-c4)",
   "coeffs" -> {(3 aa + 2 bb + cc)/4, (-aa + 2 bb + cc)/4, (-aa - 2 bb + cc)/4, -(aa + 2 bb + 3 cc)/4}|>;
cnode = <|"model" -> "lambda = lambda_C = (1 - w)(1 - Q3/w), w = w3; critical points w = +-r, values (1 -+ r)^2; upper root |w| > |r|, lower root Q3/w_up",
   "nodeData" -> "E7: x3 = <alpha3, X> = t - i pi/6, Q3 = e^{-x3} = e^{i pi/6} e^{-t}, r = e^{-x3/2} = e^{i pi/12} e^{-t/2}; s3 acts by w3 -> Q3 w2 w4 w7/w3; kappa_C = e^{<omega3, X>} (level 102, phase -67 pi/12)",
   "KCdef" -> "K_C+- := int over Sigma_+- = lambda*_+- [1, inf) of lambda^hh dlog(w_up^2/Q3), log lambda = 2 Log(1 +- r) + log s at lambda = lambda*_+- s",
   "KCpTerm" -> (Pochhammer[-hh, kk]/kk!)^2 Q3^kk (x3 + 2 PolyGamma[kk + 1] - 2 PolyGamma[kk - hh]),
   "KCp" -> "sum over kk = 0, 1, 2, .. of KCpTerm (convergent for |Q3| < 1)",
   "KCpIntegral" -> "int_0^inf y^{-hh-1} (1+y)^hh (y + Q3)^hh dy = (Gamma(-hh)^2/Gamma(-2hh)) 2F1(-hh,-hh;-2hh;1-Q3)",
   "F" -> Hypergeometric2F1[-hh, -hh, 1, Q3],
   "KCm" -> "K_C+ + 2 pi i F",
   "leading" -> <|"KCp" -> x3 - 2 HarmonicNumber[-1 - hh], "KCm" -> x3 + 2 Pi I - 2 HarmonicNumber[-1 - hh], "remainder" -> "O(|Q3| (1 + |x3|)), locally uniformly in hh off the poles"|>,
   "turn" -> "C-turn at lambda*_+ at the lift k (lem:E6Iplateau (c)): -<gamma, alpha3> q^{2k} K_C+; the carried root changes from the upper to the lower root (one-form of s3 gamma)",
   "loop" -> "counterclockwise loop around both lambda*_+- at lift k on the upper root: 4 pi i q^{2k} F = 2 q^{2k} (K_C- - K_C+)",
   "passage" -> "passage through the level of C in the gap k (Im ell_C = pi(2k+1)), sheet w ~ 1 - lambda at the bottom: 2 q^{2k+1} Gamma(-hh) Gamma(1+hh) F = -4 pi i q^{2k+2} F/(q^2 - 1) (not Laurent; does not occur along E6's strings)",
   "Jbasis" -> "with J_1C = zz kappa_C^hh and J_omegaC = -x3 kappa_C^hh (the E7 analogue of eq:E6Iscale: input P3): kappa_C^hh K_C+ = -J_omegaC - (2 H_{-1-hh}/zz) J_1C + kappa_C^hh rho_+, kappa_C^hh K_C- = -J_omegaC + ((2 pi i - 2 H_{-1-hh})/zz) J_1C + kappa_C^hh rho_-; i.e. (W, R) = (-1, 0) for K_C+ and (-1, 2i) for K_C- in A_{omega} = W, zz A_{1C} = 2 W H_{-1-hh} + pi R"|>;
pl = Global`pkgGet[a2Dir <> "data/a2-plateau.m"]["res"]["P5"];
cnode["closedFormPerRay"] = <|"rays" -> {{4, 0}, {4, 3}, {6, 0}, {6, 6}, {6, 9}, {4, 4}, {4, 1}, {4, 2}}, "cMinus" -> pl["cmRay"], "cPlus" -> pl["cpRay"],
   "note" -> "A^{-1}_pred (e7lg-k2.m) columns (omega_C, 1_C) of ray k = c_-(k) K_C- + c_+(k) K_C+ in the J-basis: c_- = LR/(2i), c_+ = -LW - c_-"|>;
cnode["closedFormPerLabel"] = <|"labels" -> {"1", "1'", "2", "2'", "2''", "3", "3'", "4"}, "cMinus" -> pl["cmT"], "cPlus" -> pl["cpT"],
   "note" -> "per label, T = R(q)^{-1} Pi with R(q) of R-E7-proof.txt (= work/route2e7/rE7/data/e7-R.m); an exact consequence of A^{-1}_pred, i.e. what the bookkeeping must reproduce (observed: K_C- enters only T_4, with q^10; K_C+ enters T_1 with coefficient 1)"|>;

section["cross-checks of the file entries against the verified library"];
chk["O3: A1/A2/A3 K, Kin, P0 entries = the verified closed forms cfL (symbolic)",
  Simplify[toH[{a1["K"], a1["Kin"], a1["P0"]["vL"], a1["P0"]["vs"], a2["K"], a2["Kin"], a2["P0"]["v1"], a2["P0"]["v2"], a2["P0"]["v3"],
       a3["K"], a3["Kin"], a3["P0"]["v1"], a3["P0"]["v2"], a3["P0"]["v3"], a3["P0"]["v4"]}] -
     (#[hh] & /@ {cfL["KA1"], cfL["KA1in"], cfL["PA1L"], cfL["PA1s"], cfL["KA2"], cfL["KA2in"], cfL["PA2_1"], cfL["PA2_2"], cfL["PA2_3"],
        cfL["KA3"], cfL["KA3in"], cfL["PA3_1"], cfL["PA3_2"], cfL["PA3_3"], cfL["PA3_4"]})] === ConstantArray[0, 15]];
chk["O4: A3 Beta forms in the file = cfB (the forms the derivation gives)",
  Simplify[toH[{a3["KBeta"]["K"], a3["KBeta"]["Kin"], a3["P0Beta"]["v1"], a3["P0Beta"]["v2"], a3["P0Beta"]["v3"], a3["P0Beta"]["v4"]}] -
     (#[hh] & /@ {cfB["KA3"], cfB["KA3in"], cfB["PA3_1"], cfB["PA3_2"], cfB["PA3_3"], cfB["PA3_4"]})] === ConstantArray[0, 6]];
chk["O5: A3 PnExpr, relabelTopExpr, passRootMod3, coeffs = PA3gapn, topLabelA3, passA3, cA3 (n = 0..11, i = 1..4, symbolic a, b, c)",
  AllTrue[Flatten[Table[Simplify[toH[a3["PnExpr"] /. {n -> nn, i -> ii}] - PA3gapn[nn, ii, hh]] === 0 && (a3["relabelTopExpr"] /. {n -> nn, i -> ii}) == topLabelA3[nn, ii],
      {nn, 0, 11}, {ii, 1, 4}]], TrueQ] &&
   AllTrue[Range[0, 11], Simplify[toH[a3["passRootMod3"][[Mod[#, 3] + 1]] /. n -> #] - passA3[#, {aa, bb, cc}, hh]] === 0 &] && a3["coeffs"] === cA3[{aa, bb, cc}]];
chk["O6: the A2 passRootEven/Odd entries reproduce eq:E6Ipassval (sum c_i P_n[v_i] with lem:E6Icorner (c)) and the A1 entry is (bb/2) P_n[vL] (n = 0..5)",
  AllTrue[Range[0, 5], Simplify[toH[(If[EvenQ[#], a2["passRootEven"], a2["passRootOdd"]] /. n -> #) -
         q^(2 #) (cA2[{aa, bb}] . {-(q^2 + 1), If[EvenQ[#], q^2, 1], If[EvenQ[#], 1, q^2]}) g2]] === 0 &] &&
   AllTrue[Range[0, 5], Simplify[toH[(a1["passRoot"] /. n -> #) - (bb/2) q^(2 #) (-2 g1)]] === 0 &]];
chk["O7: the node entries: leading terms = KCpLead, KCmLead; the series of KCpTerm (truncated at 400) = KCpSer at a sample point (1e-40)",
  Simplify[cnode["leading"]["KCp"] - KCpLead[hh, x3]] === 0 && Simplify[cnode["leading"]["KCm"] - KCmLead[hh, x3]] === 0 &&
   Module[{h0 = -3/10 + I/5, Q0 = N[Exp[-(5 - I Pi/6)], 60], x0 = N[5 - I Pi/6, 60]},
    Abs[Sum[cnode["KCpTerm"] /. {hh -> h0, Q3 -> Q0, x3 -> x0, kk -> k0}, {k0, 0, 400}] - KCpSer[h0, Q0, x0]] < 10^-40]];
ctrl["a wrong entry is detected: A3 K with the A2 polynomial (q^2 - q^-2) G3 differs from cfL KA3", Simplify[toH[(q^2 - q^-2) g3] - cfL["KA3"][hh]] =!= 0];

out = <|"note" -> StringJoin[
     "agent a2 (E7 large radius, stage A part 2), 6 Oct 2026: the corner integrals of E7 EXACTLY in hh, as Laurent polynomials in q = e^{i pi hh} times ",
     "G1 = Gamma(hh)Gamma(-2hh)/Gamma(-hh) [weights (-2,4)], G2 = Gamma(2hh)Gamma(-3hh)/Gamma(-hh) [(-4,6)], G3 = Gamma(3hh)Gamma(-4hh)/Gamma(-hh) [(-6,8)]. ",
     "Local variable lambda = Lambda/kappa_p, kappa_p = e^{<varpi_p, X>}, varpi_p = lamP/2 (e7lg-fix.m); the only branch rule: Lambda^hh = kappa_p^hh e^{hh ell_p}, ",
     "ell_p = ell - <varpi_p, X>; lift k of an obstacle o_k = log lambda*_can + 2 pi i k gives the factor q^{2k}. ",
     "A1, A2 = E6's lem:E6Icorner (re-verified); A3 NEW (corner p6, arm {4,5,6}, model v^4 - v^3 - lambda = 0, lambda* = -27/256: the sign is derived, ",
     "the 29 Sep prediction w(1-w)^3 = 27/256 is the same model with -lambda); C = lem:E6Iplateau with E7's node data. ",
     "FP = finite part (lem:E6IFP): top continued from Re hh < 0, bottom from Re hh > 0. ",
     "labelObservedTrack7 = the label whose critical value sits at the corner, read from the NUMERICAL track7 (track7-events.log V4) -- an observation, ",
     "not certified here (a1/stage C). The A3 chart is not exact: the quartic in the affine chart is v^4 - v^3 + eps v + lambda^ex with eps = alpha^2/3 - beta + .. = O(delta^8) ",
     "along the path; the model drops eps v (input for a1 and stage C). Verification: REPORT.txt (scripts a2-sym, a2-quad-a12, a2-quad-a3, a2-gapn, a2-plateau, a2-out; ",
     "all logs ALL CHECKS PASSED)."],
   "symbols" -> "hh = h (Re hh < 0); q = e^{i pi hh}; zz = 2/hh; Q3, x3 = node data; Qsym[k] = Q_k = e^{-<alpha_k, X>}; rr = r = e^{-x3/2}; aa, bb, cc = <gamma, .> as in oneForm; n = gap index, i = label index (1..4), k = lift",
   "Gamma" -> <|"G1" -> g1, "G2" -> g2, "G3" -> g3, "columnFactor" -> "G_p/zz is the column factor of A^{-1}_pred (e7lg-k2.m) for the fixed point p with tangent weights (-2,4), (-4,6), (-6,8)"|>,
   "corners" -> corners, "A1" -> a1, "A2" -> a2, "A3" -> a3, "C" -> cnode,
   "verification" -> {"logs/a2-sym.log", "logs/a2-quad-a12-set1.log", "logs/a2-quad-a12-set2.log", "logs/a2-quad-a3-set1.log", "logs/a2-quad-a3-set2.log",
     "logs/a2-quad-a3-set3.log", "logs/a2-gapn.log", "logs/a2-plateau.log", "logs/a2-out.log"}|>;
Global`pkgPut[out, a2Dir <> "e7-corner-integrals.m"];
Print["  wrote e7-corner-integrals.m (", Global`pkgFileByteCount[a2Dir <> "e7-corner-integrals.m"], " bytes)"];
chk["O8: the written file reads back identical", Global`pkgGet[a2Dir <> "e7-corner-integrals.m"] === out];
summaryExit[];
