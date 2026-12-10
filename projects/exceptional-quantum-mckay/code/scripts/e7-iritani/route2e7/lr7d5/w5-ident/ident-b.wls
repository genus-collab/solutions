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
(* ident-b.wls -- agent w5-ident (E7 large radius, workflow 5), 8 Oct 2026.
   CERTIFICATE FOR THE LABEL IDENTIFICATIONS (I1) AND (I2) OF LR7/b SECTION 2 (open item O1 of w5-rep; H1 of w5-split), for all t >= 8.
     (I1) cubic arm, 103 < L < 105:  the root labelled v+ (v-) by the E2&E1 chart (d1) is the root labelled v2 (v3) by the p1 chart (d2);
     (I2) quartic arm, 104 < L < 110: the root labelled v+ (v-) by the E4&E5 chart (d3) is the root labelled v2 (v3) by the E5&E6 chart (d4).
   Method (REPORT.txt section 5): on ONE vertical line L = L0 of the overlap of the two certified charts, for all heights and all t >= 8,
   the root given by the upper chart's label v2 lies in the disc |e/U - 1| <= rB, the lower chart's v- root in |e/U + 1| <= rA, and the
   remaining roots outside |e/U| <= 1 + rB, where U = (common scale) e^{ell/2}; rA + rB < 2 then forces v2 = v+.  The identification then
   holds on the whole overlap strip by continuity (both labellings are continuous there and the roots are distinct).
     (I1): L0 = 103 + 1/2 (E2&E1 offset 1/2, p1 offset -3/2), U = a1 Q1 e^{ell_E2E1/2} (e^{ell_p1/2} = Q1 e^{ell_E2E1/2} exactly);
     (I2): L0 = 105       (E4&E5 offset 1,   E5&E6 offset -5),  U = B1 Q5 al2 e^{ell_E4E5/2} (e^{ell_E5E6/2} = Q5 e^{ell_E4E5/2} exactly).
   Inputs: the CERTIFIED majorants of LR7D4: d3-a12 (data/local-E2E1.m, local-p1.m: the stored monotone forms and the base bounds) and
   d3-quart (the majorant DAG rebuilt by byte copies of its d3q-lib.wl and d3q-maj.wl, the same code that wrote data/local-E4E5.m and
   local-E5E6.m).  Evaluation: supB of d3q-lib.wl (exact rationals, outward rounding; every monomial checked to be non-increasing in t at
   the offset, so the value at t = 8 bounds all t >= 8).  Nothing is written. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-lib.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-maj.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "ident-lib.wl"}]];     (* the check framework (same semantics as d3q-lib's) and paths *)
Print["ident-b.wls  ", DateString[]];
d4 = idRoute <> "/lr7d4";

(* ======================================================================================================================== *)
section["B0  inputs, the copied libraries, the evaluator"];
chk["B0: d3q-lib.wl and d3q-maj.wl in this folder are byte copies of LR7D4/d3-quart (sha256 ce5badd8..., c3fc38bd...)",
  idHash[FileNameJoin[{myDir, "d3q-lib.wl"}]] === idHash[d4 <> "/d3-quart/d3q-lib.wl"] === "ce5badd89c0832a3e0139bc542984dc8c80bbc149a7aa5ce89c9c694c4dbb4b4" &&
   idHash[FileNameJoin[{myDir, "d3q-maj.wl"}]] === idHash[d4 <> "/d3-quart/d3q-maj.wl"] === "c3fc38bd3dedac3fbf8f18cb00dd50dfdd0402ada735f627fb8859579305a621"];
dataFiles = {{d4 <> "/d3-a12/data/local-E2E1.m", "31fc2ab71b4d2c3da5c81c7d051fd818b25f6a9644a0e40a86074197d29053b1"},
   {d4 <> "/d3-a12/data/local-p1.m", "05034f894029eed974dc9c1f5f06b93611667b64ace179c2c9e61ce5741d0158"},
   {d4 <> "/d3-quart/data/local-E4E5.m", "573d9c9c4e7ada5186a54eca468b36b680260281b5c77817a03f3edeec4111d9"},
   {d4 <> "/d3-quart/data/local-E5E6.m", "5ac30cd1e5a92380200efe5af16ca296f1816986bc8006256d28f1a79ec0685a"},
   {idRoute <> "/lr7/a1/data/e7-levi.m", "230bcf28fb580660f0ac72615f82de11accf5e25d5a06cb73977d5e2343e15cd"},
   {idRoute <> "/lr7/a1/e7-corners.m", "4c84fc0166933627077cd60eb41695a8b90e55cb1c41f5c454186718e7281c58"}};
Do[chk["B0: sha256 of " <> StringReplace[df[[1]], idRoute -> "ROUTE"] <> " = " <> StringTake[df[[2]], 8] <> "...", idHash[df[[1]]] === df[[2]]], {df, dataFiles}];
e21 = Global`pkgGet[dataFiles[[1, 1]]]; p1d = Global`pkgGet[dataFiles[[2, 1]]]; e45d = Global`pkgGet[dataFiles[[3, 1]]]; e56d = Global`pkgGet[dataFiles[[4, 1]]];
corners = Global`pkgGet[dataFiles[[6, 1]]];
chk["B0: the evaluator: sup over t >= 8 at the single offset 1/2 of delta y + y^{-1/2} is e^{-4} + e^{-2} (to the outward rounding)",
  Module[{v = supB[dl yy + yy^(-1/2), regOff[1/2, 1/2]]}, v >= expLo[-4] + expLo[-2] && v <= (expUp[-4] + expUp[-2]) (1 + 10^-20)]];
ctrl["B0: the evaluator rejects a monomial that increases with t at the offset (y alone at offset 1/2)", supT[yy, regOff[1/2, 1/2]] === $Failed];
(* the phases and the exact relations between the local logarithms *)
phOf[nm_] := corners["corners"][nm]["phaseOverPi"]; lvOf[nm_] := corners["corners"][nm]["level"];
chk["B0: <varpi_p1 - varpi_E2E1, X(t)> = 2 x_1 exactly (levels 105 - 103 = 2 dd_1, phases (phi_p1 - phi_E2E1)/pi = -1/6 = -2 marks_1/24): e^{ell_p1/2} = Q1 e^{ell_E2E1/2}",
  lvOf["p1"] - lvOf["E2&E1"] == 2 && phOf["p1"] - phOf["E2&E1"] == -1/6];
chk["B0: <varpi_E5E6 - varpi_E4E5, X(t)> = 2 x_5 exactly (levels 110 - 104 = 2 dd_5, phases -1/6 = -2 marks_5/24): e^{ell_E5E6/2} = Q5 e^{ell_E4E5/2}",
  lvOf["E5&E6"] - lvOf["E4&E5"] == 6 && phOf["E5&E6"] - phOf["E4&E5"] == -1/6];

(* ======================================================================================================================== *)
(* conversion of the d3-a12 monotone language (ep = e^{-t/2}, yP = y, yM = 1/y, Ups, Inv1m) to the d3q language (dl, yy, phiF, inv1m) *)
(* the heads are replaced as SYMBOLS (rules Ups -> phiF, Inv1m -> inv1m), so that nested occurrences are replaced too (run 1 used the
   pattern Inv1m[x_] :> inv1m[x], which ReplaceAll does not apply inside an already replaced part: an abort, logs/ident-b-run1.log) *)
conv[e_] := (e /. {Power[ep, a_] :> dl^(a/2), ep :> dl^(1/2), Power[yP, b_] :> yy^b, yP :> yy, Power[yM, c_] :> yy^(-c), yM :> yy^(-1)}) /.
   {Ups -> phiF, Inv1m -> inv1m};
(* numerical value of a converted expression at a point (exact rationals; used only to compare forms) *)
valAt[e_, yv_, dv_] := ((e //. {phiF[x_] :> x/(1 - x), inv1m[x_] :> 1/(1 - x)}) /. {dl -> dv, yy -> yv});
validExpr[rec_, k_] := Module[{v = rec["monotone"]["valid"][k]}, If[ListQ[v], First[v], v]];
validThr[rec_, k_] := rec["validity"][k]["threshold"];

section["B1  (I1), E2&E1 side: the A1 chart (d1) at the offset 1/2 (level 103 + 1/2), all t >= 8"];
regE = regOff[1/2, 1/2];
keysE = Keys[e21["validity"]];
resE = Table[Module[{v = supT[conv[validExpr[e21, k]], regE]}, {k, v, validThr[e21, k]}], {k, keysE}];
Do[Print["    ", r[[1]], ": ", If[r[[2]] === $Failed, "SINGULAR", sci[r[[2]]]], "  (<= ", r[[3]], ")"], {r, resE}];
chk["B1: all " <> ToString[Length[keysE]] <> " validity conditions of the E2&E1 chart (base self-map and contraction, node, tau, LipG, beta, Theta, pairSmall) hold at the offset 1/2 for all t >= 8",
  AllTrue[resE, (#[[2]] =!= $Failed && #[[2]] <= #[[3]]) &]];
ThE = supB[conv[validExpr[e21, "Theta"]], regE];
tauE = supB[conv[validExpr[e21, "tau"]], regE];
betaE = supB[conv[validExpr[e21, "beta"]], regE];
e1E = supB[e21["aux"]["e1"][yy, dl], regE];      (* >= |a1 - 1| *)
e2E = supB[e21["aux"]["e2"][yy, dl], regE];      (* >= |a2 - 1| *)
chk["B1: the converted monotone forms equal the stored majorant Functions at the rational test point (y, delta) = (9/4, 1/4096): Theta, tau, beta",
  AllTrue[{"Theta", "tau", "beta"}, valAt[conv[validExpr[e21, #]], 9/4, 1/4096] == e21["validity"][#]["majorant"][9/4, 1/4096] &]];
chk["B1: the point values do not exceed the stored maxima over the range (Theta <= 0.315103, tau <= 4.71e-4)",
  ThE <= e21["thetaBoundCertifiedMax"] && tauE <= e21["validity"]["tau"]["maxOverRange"]];
Print["    Theta_E2E1 <= ", sci[ThE], ",  tau <= ", sci[tauE], ",  beta <= ", sci[betaE], ",  |a1 - 1| <= ", sci[e1E], ",  |a2 - 1| <= ", sci[e2E]];
(* kappa = (1 - vB)/Q1 = (a2/(a1^2 vB)) (1 - be/(al vB)) (exact, from v^2 (v - 1) = -al v + be at v = vB):  |kappa - 1| <= Kk *)
KkE = rUp[(1 + e2E) rUp[1/(1 - e1E)]^2 rUp[1/(1 - tauE)] (1 + betaE) - 1];
wE = rUp[expUp[ThE] supB[yy^(-1), regE]/4];      (* >= |1/(4 lamEx)| *)
hE = supB[yy^(-1/2), regE];                       (* >= |e^{-ell_E2E1/2}| = y^{-1/2} *)
rA1 = rUp[(1 + KkE) (expUp[rUp[ThE/2]] (1 + wE) + hE/2) - 1];
Print["    |kappa - 1| <= ", sci[KkE], ",  |1/(4 lamEx)| <= ", sci[wE], ",  y^{-1/2} <= ", sci[hE], ",  rA = ", sci[rA1]];
chk["B1: w = e^Theta/(4 y) < 1 (the binomial series of S = (1 + 1/(4 lamEx))^{1/2} converges, |S - 1| <= w) and tau < 1, beta < 1", wE < 1 && tauE < 1 && betaE < 1];

section["B2  (I1), p1 side: the A2 chart (d2) at the offset -3/2 (level 103 + 1/2), all t >= 8"];
regP = regOff[-3/2, -3/2];
keysP = Keys[p1d["validity"]];
resP = Table[Module[{v = supT[conv[validExpr[p1d, k]], regP]}, {k, v, validThr[p1d, k]}], {k, keysP}];
Do[Print["    ", r[[1]], ": ", If[r[[2]] === $Failed, "SINGULAR", sci[r[[2]]]], "  (<= ", r[[3]], ")"], {r, resP}];
chk["B2: all " <> ToString[Length[keysP]] <> " validity conditions of the p1 chart (base, node, 3A, Xb, w1, xPhi, Theta, pairLarge) hold at the offset -3/2 for all t >= 8",
  AllTrue[resP, (#[[2]] =!= $Failed && #[[2]] <= #[[3]]) &]];
ThP = supB[conv[validExpr[p1d, "Theta"]], regP];
e1P = p1d["aux"]["e1"][yy, dl]; e2P = p1d["aux"]["e2"][yy, dl];
AexP = dl (1 + e2P) inv1m[e1P]^2;                                  (* >= |al| = |Q1 a2/a1^2| *)
CexP = (1/2) AexP inv1m[(3/2) AexP];                               (* >= |c|, c = (1 - sA)/3 = al/(1 + sA), |1 + sA| >= 2 - 3|al| *)
CyexP = (1/2) dl yy^(-1/2) (1 + e2P) inv1m[e1P]^2 inv1m[(3/2) AexP];  (* = C y^{-1/2} >= |c/(Q1 e^{ell_E2E1/2})| = |c| |e^{-ell_p1/2}| *)
chk["B2: my A and C equal the stored aux majorants of local-p1.m, and the converted Theta, Xb equal the stored majorant Functions, at the rational test point (y, delta) = (1/10^6, 1/4096)",
  valAt[AexP, 1/10^6, 1/4096] == p1d["aux"]["A"][1/10^6, 1/4096] && valAt[CexP, 1/10^6, 1/4096] == p1d["aux"]["C"][1/10^6, 1/4096] &&
   AllTrue[{"Theta", "Xb"}, valAt[conv[validExpr[p1d, #]], 1/10^6, 1/4096] == p1d["validity"][#]["majorant"][1/10^6, 1/4096] &]];
CP = supB[CexP, regP]; CyP = supB[CyexP, regP];
sqP = supB[yy^(1/2), regP];                                         (* >= |e^{ell_p1/2}| = y_p1^{1/2} *)
mP = rUp[expUp[rUp[ThP/2]] sqP];                                    (* >= |m|, m = e^{(ell_p1 + theta_p1)/2}, m^2 = lamEx *)
RP = 2 mP;
rB1 = rUp[(1 + 3 CP) expUp[rUp[ThP/2]] rUp[1/sqrtLo[1 - RP]] - 1 + CyP];
Print["    Theta_p1 <= ", sci[ThP], ",  |c| <= ", sci[CP], ",  |c|/y^{1/2} <= ", sci[CyP], ",  |m| <= ", sci[mP], ",  rB = ", sci[rB1]];
chk["B2: |m| <= 1/4, so v -> m (1 - v)^{-1/2} maps |v| <= 2|m| into itself and contracts (constant <= (|m|/2)(1 - 2|m|)^{-3/2} < 1/2): the A2 bottom roots v2, v3 are its fixed points for +m, -m",
  mP <= 1/4 && rUp[(mP/2) rUp[1/sqrtLo[1 - 2 mP]]^3] < 1/2];

section["B3  (I1): the identification v2 (p1) = v+ (E2&E1), v3 (p1) = v- (E2&E1), at L = 103 + 1/2 for all heights and all t >= 8"];
chk["B3: rA + rB < 2: the p1 root of label v2 (in |e/U - 1| <= rB) is not the E2&E1 root of label v- (in |e/U + 1| <= rA); symmetrically v3 is not v+",
  rA1 + rB1 < 2];
chk["B3: the big root e1 = a1 vB is excluded: |e1/U| >= (1 - tau)/y_p1^{1/2} > 1 + rB  (|Q1 e^{ell_E2E1/2}| = y_p1^{1/2})",
  (1 + rB1) sqP < 1 - tauE];
Print["    margins: 2 - (rA + rB) = ", sci[2 - rA1 - rB1], ",  (1 - tau) - (1 + rB) y_p1^{1/2} = ", sci[1 - tauE - (1 + rB1) sqP]];
(* controls *)
ctrl["B3: the E2&E1 chart is NOT valid at the offset 1 (level 104, beyond its certified range 3/4): some validity condition fails there",
  Module[{r = Table[supT[conv[validExpr[e21, k]], regOff[1, 1]], {k, keysE}]}, AnyTrue[Transpose[{r, validThr[e21, #] & /@ keysE}], (#[[1]] === $Failed || #[[1]] > #[[2]]) &]]];
ctrl["B3: at the p1 offset 0 (level 105) the A2 small-root contraction does not apply (|m| > 1/4 there)",
  Module[{th = supT[conv[validExpr[p1d, "Theta"]], regOff[0, 0]]}, th =!= $Failed && rDown[expLo[-th/2] supB[1, regOff[0, 0]]] > 1/4]];

(* ======================================================================================================================== *)
section["B4  (I2), E4&E5 side: the A1 chart (d3), Tier S (rp = 1/100, rz = 1/8), at the offset 1 (level 105), all t >= 8"];
ex45S = e45Exprs[1/100, 1/8]; cond45S = e45Conds[ex45S, 1/8, 1/3];
regF = regOff[1, 1];
res45 = evalConds[cond45S, regF];
printRegionRes[Append[#, {}] & /@ res45];
chk["B4: all " <> ToString[Length[cond45S]] <> " Tier-S conditions of the E4&E5 chart hold at the offset 1 for all t >= 8 (base, node, (ph, z) self-map and contraction, root scales, Theta <= 1/3)",
  condsOK[res45]];
chk["B4: the rebuilt Tier-S Theta node equals the stored one of local-E4E5.m (the same DAG node name and definition)",
  e45d["ThetaS"]["top"] === ex45S["Theta"] && Module[{nds = e45d["ThetaS"]["nodes"]}, AllTrue[Keys[nds], (ndDef[#] === nds[#]) &]]];
Th45 = supB[ex45S["Theta"], regF];
{e3F, e4F, e5F} = supB[#, regF] & /@ {ex45S["e3"], ex45S["e4"], ex45S["e5"]};    (* |B3 - 1|, |B2 - 1|, |B1 - 1| *)
PpF = supB[ex45S["Pp"], regF]; PzF = supB[ex45S["Pz"], regF];                     (* |ph - 1|, |z - 1| at the fixed point *)
rat2F = supB[ex45S["ratio2"], regF];                                               (* max(|v3|, |v4|)/|v2| *)
(* kappa' = Sp/(Q5 al2) = (B3 B1/B2^2)(z/ph):  |kappa' - 1| <= Kk' *)
KkF = rUp[(1 + e3F) (1 + e5F) rUp[1/(1 - e4F)]^2 (1 + PzF) rUp[1/(1 - PpF)] - 1];
wF = rUp[expUp[Th45] supB[yy^(-1), regF]/4];
hF = supB[yy^(-1/2), regF];
rA2 = rUp[(1 + KkF) (expUp[rUp[Th45/2]] (1 + wF) + hF/2) - 1];
Print["    Theta_E4E5 <= ", sci[Th45], ",  |B_j - 1| <= ", sci /@ {e3F, e4F, e5F}, ",  |ph - 1| <= ", sci[PpF], ",  |z - 1| <= ", sci[PzF],
  ",  max(|v3|,|v4|)/|v2| <= ", sci[rat2F]];
Print["    |kappa' - 1| <= ", sci[KkF], ",  |1/(4 lamEx)| <= ", sci[wF], ",  y^{-1/2} <= ", sci[hF], ",  rA = ", sci[rA2]];

section["B5  (I2), E5&E6 side: the A2 chart (d4) (rmu = 1/100), Tier S, at the offset -5 (level 105), all t >= 8"];
ex56 = e56Exprs[1/100]; cond56S = e56Conds[ex56, 1/8, 1/8, 1/8, 1/3];
regG = regOff[-5, -5];
res56 = evalConds[cond56S, regG];
printRegionRes[Append[#, {}] & /@ res56];
chk["B5: all " <> ToString[Length[cond56S]] <> " Tier-S conditions of the E5&E6 chart hold at the offset -5 for all t >= 8 (base, node, mu-map, 3|al'|, |W - 1|, |x|, xPhi, root scales, Theta <= 1/3)",
  condsOK[res56]];
chk["B5: the rebuilt Theta node equals the stored one of local-E5E6.m",
  e56d["Theta"]["top"] === ex56["Theta"] && Module[{nds = e56d["Theta"]["nodes"]}, AllTrue[Keys[nds], (ndDef[#] === nds[#]) &]]];
Th56 = supB[ex56["Theta"], regG];
mu1G = supB[ex56["mu1"], regG];                   (* |mu - 1| at the fixed point; 1 - vB = al2 mu *)
KcG = supB[ex56["Kc"], regG];                     (* |c'|, c' = (1 - s')/3: |s' - 1| = 3 |c'| *)
KchG = supB[ex56["Kch"], regG];                   (* |c'| y^{-1/2} = |c'/(Q5 e^{ell_E4E5/2})| *)
sqG = supB[yy^(1/2), regG];
mG = rUp[expUp[rUp[Th56/2]] sqG];
RG = 2 mG;
rB2 = rUp[(1 + mu1G) ((1 + 3 KcG) expUp[rUp[Th56/2]] rUp[1/sqrtLo[1 - RG]] + KchG) - 1];
Print["    Theta_E5E6 <= ", sci[Th56], ",  |mu - 1| <= ", sci[mu1G], ",  |c'| <= ", sci[KcG], ",  |c'|/y^{1/2} <= ", sci[KchG], ",  |m| <= ", sci[mG], ",  rB = ", sci[rB2]];
chk["B5: |m| <= 1/4 (the A2 small-root contraction applies at the E5&E6 offset -5)", mG <= 1/4 && rUp[(mG/2) rUp[1/sqrtLo[1 - 2 mG]]^3] < 1/2];

section["B6  (I2): the identification v2 (E5&E6) = v+ (E4&E5), v3 (E5&E6) = v- (E4&E5), at L = 105 for all heights and all t >= 8"];
chk["B6: rA + rB < 2: the E5&E6 root of label v2 is not the E4&E5 root of label v- (and v3 is not v+)", rA2 + rB2 < 2];
chk["B6: the big pair f1, f2 of E4&E5 is excluded: |f2/U| >= (1 - rA)/ratio2 > 1 + rB, and |f1| > 2 |f2|", (1 - rA2) > (1 + rB2) rat2F];
Print["    margins: 2 - (rA + rB) = ", sci[2 - rA2 - rB2], ",  (1 - rA)/ratio2 - (1 + rB) = ", sci[(1 - rA2)/rat2F - (1 + rB2)]];
ctrl["B6: the E4&E5 Tier-S chart is NOT valid at the offset 3 (level 107, beyond its range 175/64): some condition fails", ! condsOK[evalConds[cond45S, regOff[3, 3]]]];
ctrl["B6: the E5&E6 Tier-S chart is NOT valid at the offset -6 (level 104, below its range -189/32): some condition fails", ! condsOK[evalConds[cond56S, regOff[-6, -6]]]];
ctrl["B6: at the E5&E6 offset 0 (level 110) the A2 small-root contraction does not apply (|m| > 1/4)",
  Module[{th = supT[ex56["Theta"], regOff[0, 0]]}, th =!= $Failed && rDown[expLo[-th/2]] > 1/4]];

(* ======================================================================================================================== *)
section["B7  the overlap strips: both labellings are defined and holomorphic there and the arm roots are distinct (all t >= 8)"];
(* (I1): the pointwise (widened) ranges are E2&E1 [-13/16, 3/4] (levels up to 103 + 3/4) and p1 [-125/64, oo) (levels from 103 + 3/64).
   On the strip {(103 + 3/64) t <= Re ell <= (103 + 3/4) t}: the E2&E1 top labels need |lamEx| > 1/4 (then (1 + 1/(4 lamEx))^{1/2} is
   holomorphic and lamEx != -1/4, the only collision of that chart, D3-e); the p1 bottom labels need |m| <= 1/4 (B2's contraction), and
   lamEx != 4/27 (the only collision of that chart).  |lambda| = e^{s t}: increasing in t for s > 0, decreasing for s < 0. *)
ThEmax = e21["thetaBoundCertifiedMax"]; ThPmax = p1d["thetaBoundCertifiedMax"];
chk["B7: (I1) the strip [103 + 3/64, 103 + 3/4] is the intersection of the certified pointwise ranges (E2&E1 widened [-13/16, 3/4], p1 widened [-125/64, oo))",
  e21["rangeWidened"] == {-13/16, 3/4} && p1d["rangeWidened"] == {-125/64, Infinity} && 105 - 125/64 == 103 + 3/64 && ThEmax <= 1/3 && ThPmax <= 1/3];
chk["B7: (I1) on the strip the E2&E1 top labels are defined: |lamEx| >= e^{(3/64) 8 - Theta_max} > 1/4 (lower end, t = 8)", rDown[expLo[3/8 - ThEmax]] > 1/4];
chk["B7: (I1) on the strip the p1 bottom labels are defined and no p1 collision occurs: |m| <= e^{Theta_max/2} e^{-5} < 1/4 and |lamEx| <= e^{Theta_max - 10} < 4/27 (upper end s = -5/4, t = 8)",
  rUp[expUp[ThPmax/2 - 5]] < 1/4 && rUp[expUp[ThPmax - 10]] < 4/27];
(* (I2): Tier-S widened ranges E4&E5 [-111/64, 175/64] (levels to 104 + 175/64 = 106.734375), E5&E6 [-189/32, 115/32] (levels from 104.09375) *)
Th45max = e45d["thetaBoundS"]; Th56max = e56d["thetaBoundS"];
chk["B7: (I2) the strip [110 - 189/32, 104 + 175/64] = [104.09375, 106.734375] is the intersection of the certified Tier-S widened ranges",
  e45d["rangeSWidened"] == {-111/64, 175/64} && e56d["rangeSWidened"] == {-189/32, 115/32} && Th45max <= 1/3 && Th56max <= 1/3];
chk["B7: (I2) on the strip the E4&E5 top labels are defined: |lamEx| >= e^{(3/32) 8 - Theta_max} > 1/4 (lower end, t = 8)", rDown[expLo[3/4 - Th45max]] > 1/4];
chk["B7: (I2) on the strip the E5&E6 bottom labels are defined and no E5&E6 collision occurs: |m| <= e^{Theta_max/2} e^{(-209/64) 4} < 1/4 and |lamEx| <= e^{Theta_max} e^{(-209/64) 8} < 4/27 (upper end, t = 8)",
  rUp[expUp[Th56max/2 - 209/16]] < 1/4 && rUp[expUp[Th56max - 209/8]] < 4/27];
ctrl["B7: the claim that the E2&E1 top labels are defined at the offset -1/4 (level 102.75) is refuted: there, at t = 8, |lamEx| <= e^{-2 + Theta_max} < 1/4",
  rUp[expUp[-2 + ThEmax]] < 1/4];

summaryExit[];
