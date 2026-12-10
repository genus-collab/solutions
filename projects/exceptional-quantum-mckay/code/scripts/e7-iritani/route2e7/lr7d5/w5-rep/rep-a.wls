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
(* rep-a.wls -- agent w5-rep (E7 large radius, workflow 5, stage D part 2), 7 Oct 2026.
   THE CANONICAL REPRESENTATIVES Gamma*_b OF THE EIGHT E7 STRINGS, WITH THE BAND (the E7 analogue of def:E6Irep and of the machine-checked
   facts listed after it), built for a SYMBOLIC split set S = (S0, .., S4) and the fixed band lines 113, 116.
   0. Inputs, sha256, and the corner data (levels, phases, models, lift offsets) against the corner table, C1 and the link.
   1. The event lists derived here from the CERTIFIED type of LR7C23 (asm-type.m) against LR7/b's event lists (b-book-a.m), event by event;
      the totals; roots and values attached from b-book-a.m.
   2. The representatives (rep-lib buildRep): items, pieces, crossings, for every string; the facts F1-F10 (see the report).
   3. data/rep-paths.m.
   Exact arithmetic throughout; every check has a control that must fail. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "rep-lib.wl"}]];
Print["rep-a.wls  ", DateString[], "  ", $Version, "  folder ", myDir];
out = <||>;

(* =========================================================================================== *)
section["0. inputs and corner data"];
Do[Print["  ", f, "  sha256 ", sha[f]], {f, inputFiles}];
chk["sha256 of link.m, local-C.m, local-base.m equal the values recorded in LR7C23 and LR7D4",
  AllTrue[Keys[expectedSha], expectedSha[#] === None || sha[#] === expectedSha[#] &]];
bgeom = Global`pkgGet[lr7 <> "/b/data/b-geom.m"];
trk = at["trackerOrder"];
chk["tracker order (2, 4, 2', 1, 1', 2'', 3', 3) and N = (5,4,4,0,4,4,4,4) in asm-type, link and b-geom",
  trk === {"2", "4", "2'", "1", "1'", "2''", "3'", "3"} && at["N"] === {5, 4, 4, 0, 4, 4, 4, 4} && (NOf /@ trk) === at["N"] && bgeom["N"] === at["N"]];
chk["corners of the labels: asm-type = link = C1 = rep-lib",
  AllTrue[labels, cornerOf[at["corners"][#]] === labelCorner[#] && cornerOf[lk["cornerOfTrackerLabel"][#]] === labelCorner[#] &&
     cornerOf[enc["cornerOfLabel"][#]] === labelCorner[#] &]];
chk["levels and phases/pi of the eight labels equal C1's (level, phaseOverPi) and LR7/a1's corner table",
  AllTrue[labels, enc["level"][#] == cLevel[labelCorner[#]] && enc["phaseOverPi"][#] == cPhase[labelCorner[#]] &] &&
   AllTrue[Keys[cornTab["corners"]], cornTab["corners"][#]["level"] == cLevel[cornerOf[#]] && cornTab["corners"][#]["phaseOverPi"] == cPhase[cornerOf[#]] &]];
chk["model types: rep-lib = b-geom (tracker order: A2, C, A2, C, A3, A1, A1, A1)",
  (cType[labelCorner[#]] & /@ trk) === bgeom["types"]];
chk["arg(lambda*_p)/pi of the canonical logarithm (C1 logLamStarCan at r = 0): A1, A3 -> 1, A2, C -> 0",
  AllTrue[labels, Im[enc["logLamStarCan"][#] /. Global`r -> 0]/Pi == cArg[labelCorner[#]] &]];
chk["y_b = phase/pi + arg/pi + 2 N_b for all eight labels (link y)", AllTrue[labels, yOf[#] == cPhase[labelCorner[#]] + cArg[labelCorner[#]] + 2 NOf[#] &]];
chk["l_b of the positions (asm.m) = log|lambda*_p| at r = 0: 0 (C), -log 4 (A1), -log(27/4) (A2), -log(256/27) (A3)",
  AllTrue[labels, FullSimplify[lOf[#] - Re[enc["logLamStarCan"][#] /. Global`r -> 0]] === 0 &]];
chk["the E7 Cartan matrix: symmetric, det 2, chain 1-2-3-4-5-6 with 7 on 3", Cart === Transpose[Cart] && Det[Cart] == 2 && Cart[[3, 7]] == -1 && Cart[[2, 3]] == -1];

(* =========================================================================================== *)
section["1. the event lists from the certified type, against LR7/b"];
evType = Association[Table[b -> evFromType[b, at["type"]], {b, labels}]];
mism[evs_, b_] := Module[{e1 = myKey /@ evs, e2 = bkKey /@ bk["events"][b]},
   If[Length[e1] != Length[e2], 10^6, Count[MapThread[#1 === #2 &, {e1, e2}], False]]];
mm = Table[b -> mism[evType[b], b], {b, labels}];
Print["  events per string: ", Table[b -> Length[evType[b]], {b, labels}], "   mismatches: ", mm];
chk["the event lists derived from the certified type (start; per edge the crossings in order; per vertex: C-turn, U-turn = two passages, pass) equal LR7/b's event lists event by event (kind, corner, gap or lift, direction), all eight strings",
  AllTrue[mm[[All, 2]], # === 0 &]];
allEv = Flatten[Values[evType], 1];
cnt[k_] := Count[allEv, e_ /; e["kind"] === k];
tot = <|"events" -> Length[allEv], "starts" -> cnt["start"], "crossings" -> cnt["cross"], "Cturns" -> cnt["cturn"],
   "CturnsCW" -> Count[allEv, e_ /; e["kind"] === "cturn" && TrueQ[e["cw"]]], "Uturns" -> cnt["uturn1"], "UturnPassages" -> cnt["uturn1"] + cnt["uturn2"],
   "passes" -> cnt["pass"], "CturnHairpins" -> Count[allEv, e_ /; e["kind"] === "cturn" && TrueQ[e["hairpin"]]],
   "UturnHairpins" -> Count[allEv, e_ /; e["kind"] === "uturn1" && TrueQ[e["hairpin"]]]|>;
Print["  totals: ", tot];
chk["365 events: 8 starts, 261 crossings, 29 C-turns (1 clockwise, 7 hairpins), 26 U-turns (52 passages, 1 hairpin), 15 passes; equal to asm-type's totals",
  tot["events"] == 365 && tot["starts"] == 8 && tot["crossings"] == 261 && tot["Cturns"] == 29 && tot["CturnsCW"] == 1 &&
   tot["Uturns"] == 26 && tot["UturnPassages"] == 52 && tot["passes"] == 15 && tot["CturnHairpins"] == 7 && tot["UturnHairpins"] == 1 &&
   at["totals"]["events"] == 365 && at["totals"]["crossings"] == 261 && at["totals"]["Uturns"] == 26 && at["totals"]["passes"] == 15];
vertsAll = Flatten[Table[at["type"][b]["verts"], {b, labels}], 1];
chk["every vertex has local lift k = n + N_label; every C-turn is at a lift (1, k) of u_1 (C+), legs to the right (dIn = -1, dOut = +1)",
  AllTrue[vertsAll, #["k"] == #["id"][[2]] + NOf[#["id"][[1]]] &] &&
   AllTrue[Select[vertsAll, #["type"] === "Cturn" &], #["id"][[1]] === "1" && #["corner"] === "C+" && #["dIn"] == -1 && #["dOut"] == 1 &]];
chk["U-turns reverse the direction (dOut = -dIn), passes keep it (dOut = dIn); the starts have k = nStart + N_b",
  AllTrue[Select[vertsAll, #["type"] === "Uturn" &], #["dOut"] == -#["dIn"] &] && AllTrue[Select[vertsAll, #["type"] === "pass" &], #["dOut"] == #["dIn"] &] &&
   AllTrue[labels, at["type"][#]["start"]["k"] == at["type"][#]["start"]["id"][[2]] + NOf[#] && at["type"][#]["start"]["id"][[1]] === # &]];
chk["the clockwise C-turn flag of the type equals LR7/b's marking Cturn(cw) (the first (1,4) of T[1'])",
  AllTrue[labels, Module[{e1 = Select[evType[#], #["kind"] === "cturn" &], e2 = Select[bk["events"][#], MatchQ[#[[1]], "Cturn" | "Cturn(cw)"] &]},
      (TrueQ[#["cw"]] & /@ e1) === ((#[[1]] === "Cturn(cw)") & /@ e2)] &]];
(* controls *)
flipType = Association[Table[b -> Append[at["type"][b], "verts" -> Map[If[#["type"] === "Uturn", Append[#, "side" -> -#["side"]], #] &,
       at["type"][b]["verts"]]], {b, labels}]];
ctrl["the U-turn rule with the first passage on the wrong side of the obstacle is refused (event lists differ from LR7/b's)",
  Total[Table[mism[evFromType[b, flipType], b], {b, labels}]] > 0];
shiftType = Association[Table[b -> Append[at["type"][b], "verts" -> Map[If[#["corner"] === "p7", Append[#, "k" -> #["k"] + 1], #] &,
       at["type"][b]["verts"]]], {b, labels}]];
ctrl["the lifts of the p7 vertices shifted by one (a wrong N_2'') are refused", Total[Table[mism[evFromType[b, shiftType], b], {b, labels}]] > 0];
(* roots and values *)
evR = Association[Table[b -> attachBook[evType[b], b], {b, labels}]];
chk["the roots are continuous between consecutive events and the last root is LR7/b's final root (all eight strings)",
  AllTrue[labels, Function[b, Module[{ev = evR[b]}, AllTrue[Range[Length[ev] - 1], Function[i, ev[[i]]["rootAfter"] === ev[[i + 1]]["rootBefore"]]] &&
       Last[ev]["rootAfter"] === bk["finalRoots"][b]]]]];

(* =========================================================================================== *)
section["2. the representatives Gamma*_b (symbolic split set S0..S4, band [113, 116])"];
reps = Association[Table[b -> buildRep[b, evR[b]], {b, labels}]];
okBuild = AllTrue[Values[reps], MatchQ[#, {__Association}] &];
chk["every string gives a representative: consecutive events are in the same region (only the two passages of a U-turn), in adjacent regions, or at E5&E6 and p6 with the band between (F1)", okBuild];
If[! okBuild, Print["  ", Select[Values[reps], ! MatchQ[#, {__Association}] &]]; summaryExit[]];
pieces = Association[Table[b -> piecesOf[reps[b]], {b, labels}]];
crossings = Association[Table[b -> crossingsOf[reps[b]], {b, labels}]];

(* F1: the transitions between consecutive events *)
trans = Flatten[Table[Module[{ev = evR[b]}, Table[{b, i, cRegion[ev[[i]]["corner"]], cRegion[ev[[i + 1]]["corner"]]}, {i, Length[ev] - 1}]], {b, labels}], 1];
trClass[{_, _, R1_, R2_}] := Which[R1 == R2, "same region (U-turn)", Abs[R1 - R2] == 1, "adjacent regions", Sort[{R1, R2}] === {5, 7}, "E5&E6 - band - p6", True, "OTHER"];
trCounts = Counts[trClass /@ trans];
Print["  transitions between consecutive events: ", trCounts];
chk["F1: no transition other than U-turn / adjacent / through the band; the same-region transitions are exactly the 26 U-turns",
  ! KeyExistsQ[trCounts, "OTHER"] && trCounts["same region (U-turn)"] == 26];
ctrl["F1 is not vacuous: 'consecutive events are always in the same or adjacent regions, the band counted as a region' is FALSE (the strings cross the band)",
  ! AllTrue[trans, Abs[#[[3]] - #[[4]]] <= 1 &]];
dropEv = Delete[evR["2'"], 5];   (* T[2'] event 5 = the E2&E1 crossing (value 0, root unchanged) before the first C-turn: E4&E5 next to C *)
Print["  control input: T[2'] event 5 = ", KeyTake[evR["2'"][[5]], {"kind", "corner", "gap", "dir", "rootBefore", "rootAfter", "value"}]];
ctrl["an event list with one crossing removed (T[2'] event 5, E2&E1, root unchanged) is refused by the construction as non-adjacent",
  MatchQ[buildRep["2'", dropEv], {"non-adjacent events", ___}]];

(* F2: the end *)
chk["F2: every string ends with an upward pass at p6 whose run continues to Re ell = +oo (last piece in the region of p6, exit at infinity)",
  AllTrue[labels, Module[{ev = Last[evR[#]], pc = Last[pieces[#]]}, ev["kind"] === "pass" && ev["corner"] === "p6" && ev["dir"] == 1 &&
      pc["region"] == 7 && pc["exit"] === "infinity"] &]];

(* F3: the U-turns *)
uts = Flatten[Table[Module[{ev = evR[b]}, Table[With[{e = ev[[i]]}, <|"string" -> b, "event" -> i, "corner" -> e["corner"], "vertex" -> e["id"],
        "firstDir" -> e["dir"], "farLine" -> If[e["dir"] == 1, regionHi[cRegion[e["corner"]]], regionLo[cRegion[e["corner"]]]],
        "hairpin" -> e["hairpin"], "gaps" -> {e["gap"], ev[[i + 1]]["gap"]}|>], {i, Select[Range[Length[ev]], ev[[#]]["kind"] === "uturn1" &]}]], {b, labels}], 1];
upFirst = Select[uts, #["firstDir"] == 1 &]; downFirst = Select[uts, #["firstDir"] == -1 &];
Print["  U-turns: ", Length[uts], " (", Length[upFirst], " upward first, ", Length[downFirst], " downward first); by corner ",
  Counts[#["corner"] & /@ uts], ";  at Re ell = +oo (p6): ", Count[uts, u_ /; u["farLine"] === Infinity]];
Print["  downward-first U-turns: ", downFirst];
chk["F3: all U-turns turn upwards first except ONE, the hairpin (2,0) of T[1'] at p1 (first passage down in gap 5, then up in gap 4): its vertical segment lies on the LOWER line S2 of the region of p1",
  Length[uts] == 26 && Length[downFirst] == 1 && downFirst[[1]]["string"] === "1'" && downFirst[[1]]["vertex"] === {"2", 0} &&
   downFirst[[1]]["corner"] === "p1" && downFirst[[1]]["gaps"] === {5, 4} && TrueQ[downFirst[[1]]["hairpin"]] && downFirst[[1]]["farLine"] === Global`S2];
uSegs = Flatten[Table[Select[reps[b], #["item"] === "seg" && MemberQ[{"vert", "atInfinity"}, #["kind"]] && (#["kind"] === "atInfinity" || #["role"] === "U-turn") &], {b, labels}], 1];
chk["F3: every U-turn segment lies in the region of its corner (on its far line, or at +oo for p6), so that every U-turn is a single piece",
  Length[uSegs] == 26 && AllTrue[labels, Module[{ev = evR[#], pc = pieces[#]}, AllTrue[Select[pc, Length[#["events"]] == 2 &],
        ev[[#["events"][[1]]]]["kind"] === "uturn1" && ev[[#["events"][[2]]]]["kind"] === "uturn2" &]] &] &&
   Count[Flatten[Table[Select[pieces[b], Length[#["events"]] == 2 &], {b, labels}], 1], _] == 26];

(* F4: counts *)
pcCount = Table[b -> Length[pieces[b]], {b, labels}]; crCount = Table[b -> Length[crossings[b]], {b, labels}];
crByLine = Counts[Flatten[Table[#["lineIndex"] & /@ crossings[b], {b, labels}]]];
bandPieces = Table[b -> Count[pieces[b], p_ /; p["region"] == 6], {b, labels}];
Print["  pieces per string: ", pcCount, "  total ", Total[pcCount[[All, 2]]]];
Print["  crossings per string: ", crCount, "  total ", Total[crCount[[All, 2]]], ";  by line (0..6 = S0..S4, 113, 116): ", KeySort[crByLine]];
Print["  band pieces per string: ", bandPieces, "  total ", Total[bandPieces[[All, 2]]]];
chk["F4: pieces = crossings + 1 for every string; the crossings of 113 and of 116 are equal in number (every band piece crosses the band)",
  AllTrue[labels, Length[pieces[#]] == Length[crossings[#]] + 1 &] && crByLine[5] == crByLine[6] == Total[bandPieces[[All, 2]]]];

(* F5: vertical moves; F6: heights *)
devY[b_] := dbarUp[b]/piLow;
devOf[Y_] := If[Y[[2]] === None, 0, devY[Y[[2]]]];
vMove[sg_] := Abs[sg["Y2"][[1]] - sg["Y1"][[1]]] + devOf[sg["Y1"]] + devOf[sg["Y2"]];
vsegs = Flatten[Table[Select[reps[b], #["item"] === "seg" && #["kind"] === "vert" &], {b, labels}], 1];
maxV = Max[vMove /@ vsegs]; maxVlead = Max[Abs[#["Y2"][[1]] - #["Y1"][[1]]] & /@ vsegs];
Print["  vertical segments: ", Length[vsegs], ";  largest |Delta Y| (units of pi): leading ", maxVlead, " = ", nd[maxVlead], ", with the deviations ", nd[maxV, 8]];
chk["F5: every vertical move is at most 2 pi (|Delta Im ell| <= pi (|Delta lead| + dbar_a/pi + dbar_b/pi), dbar certified for t >= 8)", maxV <= 2];
repsShift = Block[{cPhase = Append[cPhase, "p6" -> cPhase["p6"] + 2]}, Association[Table[b -> buildRep[b, evR[b]], {b, labels}]]];
maxVshift = Max[vMove /@ Flatten[Table[Select[repsShift[b], #["item"] === "seg" && #["kind"] === "vert" &], {b, labels}], 1]];
ctrl["F5 is not vacuous: with the gap heights at p6 one lift higher (a wrong N_1') some vertical move exceeds 2 pi (max " <> nd[maxVshift] <> ")", maxVshift > 2];
heightsOf[sg_] := Switch[sg["kind"], "vert" | "atInfinity", {sg["Y1"], sg["Y2"]}, _, {sg["Y"]}];
allY = Flatten[Table[heightsOf /@ Select[reps[b], #["item"] === "seg" &], {b, labels}], 2];
yMin = Min[(#[[1]] - devOf[#]) - cPhase["C"] & /@ allY]; yMax = Max[(#[[1]] + devOf[#]) - cPhase["C"] & /@ allY];
yMinLead = Min[#[[1]] - cPhase["C"] & /@ allY]; yMaxLead = Max[#[[1]] - cPhase["C"] & /@ allY];
devMax = Max[devOf /@ allY];
Print["  heights (Im ell - phi_C)/pi: leading in [", yMinLead, ", ", yMaxLead, "] = [", nd[yMinLead], ", ", nd[yMaxLead], "];  with the deviations in [",
  nd[yMin, 8], ", ", nd[yMax, 8], "];  largest deviation ", nd[devMax, 6]];
chk["F6: all heights lie in the bounded window [lead min - 1/10, lead max + 1/10] (units of pi): every deviation Im(psi + theta)/pi is at most 1/10 for t >= 8",
  devMax <= 1/10 && yMin >= yMinLead - 1/10 && yMax <= yMaxLead + 1/10];

(* F7: the rest is unchanged by every event; at a start it vanishes *)
restOK = AllTrue[labels, Module[{ev = evR[#]}, AllTrue[ev, Function[e, If[e["kind"] === "start",
         projInv[e["rootAfter"], e["corner"]] === Table[0, {7}],
         Expand[projInv[e["rootBefore"], e["corner"]] - projInv[e["rootAfter"], e["corner"]]] === Table[0, {7}]]]]] &];
chk["F7: at every event at a corner p the W_p-invariant part of the root is unchanged (the rest is single-valued near the obstacles of p), and at every start it is zero (s_p = 0 at the starts)", restOK];
restCtl = AllTrue[labels, Module[{ev = evR[#]}, AllTrue[Select[ev, #["corner"] === "p6" && #["kind"] =!= "start" &],
       Expand[projInv[#["rootBefore"], "E5&E6"] - projInv[#["rootAfter"], "E5&E6"]] === Table[0, {7}] &]] &];
ctrl["F7 is not vacuous: with the Weyl group of E5&E6 in place of that of p6 at the p6 events the rest is NOT invariant", ! restCtl];

(* F8: pieces, regions, roots *)
pcOK = AllTrue[labels, Module[{pc = pieces[#], cr = crossings[#], ev = evR[#]},
     AllTrue[pc, IntegerQ[#["region"]] &] &&
      AllTrue[Range[Length[cr]], Function[j, cr[[j]]["lower"] == Min[pc[[j]]["region"], pc[[j + 1]]["region"]] &&
         cr[[j]]["upper"] == Max[pc[[j]]["region"], pc[[j + 1]]["region"]] && Abs[pc[[j]]["region"] - pc[[j + 1]]["region"]] == 1 &&
         cr[[j]]["dir"] == Sign[pc[[j + 1]]["region"] - pc[[j]]["region"]]]] &&
      AllTrue[pc, Function[p, Which[p["region"] == 6, p["events"] === {}, Length[p["events"]] == 1, True,
          Length[p["events"]] == 2, ev[[p["events"][[1]]]]["kind"] === "uturn1", True, False]]]] &];
chk["F8: every piece lies in one region; consecutive pieces are in adjacent regions and meet at their crossing (direction = sign of the region step); a piece holds one event, the two passages of a U-turn, or (in the band) none",
  pcOK];
rootAtCross = AllTrue[labels, Module[{cr = crossings[#], items = reps[#], ev = evR[#], ok = True, lastRoot = None},
     Do[Which[it["item"] === "seg" && KeyExistsQ[it, "event"], lastRoot = ev[[it["event"]]]["rootAfter"],
        it["item"] === "seg", If[it["root"] =!= lastRoot, ok = False],
        it["item"] === "cross", If[it["root"] =!= lastRoot, ok = False]], {it, items}]; ok] &];
chk["F8: the root carried by every vertical segment, band run and crossing is the root after the preceding event (no root changes off the events)", rootAtCross];

(* F9: tropical slopes *)
finSl = Table[b -> slopeAt[bk["finalRoots"][b], 123], {b, labels}];
Print["  slopes above 122 of the final roots: ", finSl];
chk["F9: the top slope of the final root is gamma_3/12 = dim(b)/12 = A_0(b) for all eight strings", AllTrue[labels, slopeAt[bk["finalRoots"][#], 123] == dimOf[#]/12 == bk["finalRoots"][#][[3]]/12 &]];
ctrl["F9 is not vacuous: with E6's base coefficient 1/6 the top slopes are not dim(b)/12",
  ! AllTrue[labels, (slopeAt[bk["finalRoots"][#], 123] + bk["finalRoots"][#][[3]]/12) == dimOf[#]/12 &]];
midBelow[c_] := (cLevel[c] + Max[Select[cornerLevels, # < cLevel[c] &]])/2;
midAbove[c_] := If[c === "p6", 123, (cLevel[c] + Min[Select[cornerLevels, # > cLevel[c] &]])/2];
armEv = Flatten[Table[Select[evR[b], #["corner"] =!= "C" &], {b, labels}], 1];
restSlopeOK = AllTrue[armEv, Function[e, With[{g = projInv[e["rootAfter"], e["corner"]]}, slopeAt[g, midBelow[e["corner"]]] == slopeAt[g, midAbove[e["corner"]]]]]];
chk["F9: at every arm corner p the slope of the W_p-invariant part (the rest) is the same on both sides of L_p, for the root of every event at p (the rest slope s_p(gamma) is constant on B_p)",
  restSlopeOK];
restSlopeCtl = AllTrue[armEv, Function[e, slopeAt[e["rootAfter"], midBelow[e["corner"]]] == slopeAt[e["rootAfter"], midAbove[e["corner"]]]]];
ctrl["F9 is not vacuous: the FULL slope (corner part included) changes across L_p for some event", ! restSlopeCtl];
crSl = Association[Table[b -> (crossingSlope /@ crossings[b]), {b, labels}]];
bandPairOK = AllTrue[labels, Module[{cr = crossings[#], sl = crSl[#]}, AllTrue[Range[Length[cr] - 1],
       Function[j, If[MemberQ[{5, 6}, cr[[j]]["lineIndex"]] && MemberQ[{5, 6}, cr[[j + 1]]["lineIndex"]] && cr[[j]]["lineIndex"] != cr[[j + 1]]["lineIndex"],
         sl[[j]] == sl[[j + 1]] && cr[[j]]["root"] === cr[[j + 1]]["root"], True]]]] &];
chk["F9: the two crossings of every band traversal (113 and 116) carry the same root and the same slope s_sigma (the slope of the annulus 110 < L < 122)",
  bandPairOK];

(* F10: the values reproduce LR7/b's rows *)
colPos = <|"E2&E1" -> 1, "p1" -> 2, "E4&E5" -> 3, "E5&E6" -> 4, "p6" -> 5, "p7" -> 6|>;
rowOf[b_, valFun_] := Module[{ev = evR[b], row = Table[0, {8}]},
   Do[Which[e["kind"] === "cturn", row[[7]] += valFun[e],
     e["kind"] === "start" && e["corner"] === "C", If[b === "4", row[[8]] += valFun[e], row[[7]] += valFun[e]],
     True, row[[colPos[e["corner"]]]] += valFun[e]], {e, ev}]; Expand[row]];
rowsOK = AllTrue[labels, Expand[rowOf[#, #["value"] &] - bk["rows"][[First[FirstPosition[labels, #]], 1 ;; 8]]] === Table[0, {8}] &];
chk["F10: the event values summed per corner (G_p columns, c+ and c- of K_C+-) reproduce LR7/b's rows (table C7) for all eight strings", rowsOK];
ctrl["F10 is not vacuous: one altered event value (q^2 added at the first crossing of T[2'']) changes the row",
  Expand[rowOf["2''", If[#["i"] == 2, #["value"] + q^2, #["value"]] &] - bk["rows"][[5, 1 ;; 8]]] =!= Table[0, {8}]];

(* F11: the region of C, and the two exceptional bends *)
seg0 = Flatten[Table[Select[reps[b], #["item"] === "seg" && #["region"] == 0 &], {b, labels}], 1];
chk["F11: in the region of C every segment is a start run from u_1 or u_4 (outward, to S0), a run folded onto the ray from a lift (1, k) of u_1 (a C-turn), or a vertical segment on S0; no run crosses the level of C",
  AllTrue[seg0, Function[sg, Switch[sg["kind"], "startRun", sg["to"] === Global`S0 && sg["dir"] == 1, "fold", sg["Y"][[2]] === "1", "vert", sg["line"] === Global`S0, _, False]]] &&
   Count[seg0, sg_ /; sg["kind"] === "startRun"] == 2 && Count[seg0, sg_ /; sg["kind"] === "fold"] == 29];
dfEv = evR["1'"][[13 ;; 14]]; cwEv = Select[evR["1'"], #["kind"] === "cturn" && TrueQ[#["cw"]] &];
chk["F11: the downward-first U-turn (T[1'] events 13, 14 at p1) carries the root alpha_6, orthogonal to alpha_1, alpha_2 (its corner part vanishes identically, values 0); the clockwise C-turn carries alpha_6, orthogonal to alpha_3 (value 0)",
  AllTrue[dfEv, #["rootBefore"] === alpha[6] && #["rootAfter"] === alpha[6] && pr[alpha[6], alpha[1]] == 0 && pr[alpha[6], alpha[2]] == 0 && #["value"] === 0 &] &&
   Length[cwEv] == 1 && cwEv[[1]]["rootBefore"] === alpha[6] && pr[alpha[6], alpha[3]] == 0 && cwEv[[1]]["value"] === 0 &&
   projInv[alpha[6], "p1"] === alpha[6]];
ctrl["F11 is not vacuous: alpha_6 is NOT orthogonal to the roots of W_p6 (so the p6 events of T[1'] do carry corner parts)", projInv[alpha[6], "p6"] =!= alpha[6]];

(* =========================================================================================== *)
section["3. tables and data/rep-paths.m"];
Do[Module[{pc = pieces[b], cr = crossings[b], ev = evR[b]},
   Print["  T[", b, "]: ", Length[ev], " events, ", Length[pc], " pieces, ", Length[cr], " crossings;  piece regions: ",
    StringRiffle[(rName[#["region"]] <> If[#["events"] === {}, "", ":" <> StringRiffle[ToString /@ #["events"], ","]]) & /@ pc, " "]]], {b, labels}];
pieceKind[p_, ev_] := Which[p["region"] == 6, "band", p["events"] === {}, "empty",
   Length[p["events"]] == 2, "uturn",
   True, With[{e = ev[[p["events"][[1]]]]}, Switch[e["kind"], "start", If[e["corner"] === "C", "startC", If[e["dir"] == 1, "startOut", "startIn"]],
      "cturn", "cturn", "pass", If[p["exit"] === "infinity", "final pass", "pass"], "cross", "crossing", _, e["kind"]]]];
(* the rest slope s_p(gamma) of a root on the region of p: the slope of its W_p-invariant part (constant on B_p, F9; at C the invariant part has no
   dlog w3 term and every arm is at its bottom, slope as in 102 < L < 103); in the band the full slope of 110 < L < 122 *)
restSlope[g_, R_] := Which[R == 6, slopeAt[g, 116], R == 0, slopeAt[projInv[g, "C"], 205/2], True, slopeAt[projInv[g, regionCorner[R]], midAbove[regionCorner[R]]]];
pieceRoots[p_, ev_, cr_, b_] := DeleteDuplicates[Join[{If[p["entry"] === "start", Nothing, cr[[p["entry"]]]["root"]]},
    Flatten[Table[{If[ev[[i]]["rootBefore"] === None, Nothing, ev[[i]]["rootBefore"]], ev[[i]]["rootAfter"]}, {i, p["events"]}], 1],
    {If[p["exit"] === "infinity", bk["finalRoots"][b], cr[[p["exit"]]]["root"]]}]];
chk["the rest slope at C is 0 for every root carried in the region of C (the W_C-invariant part involves only w1, w2, w4, .., w7 and the arms at their bottoms)",
  AllTrue[labels, Function[b, AllTrue[Select[pieces[b], #["region"] == 0 &], Function[p, AllTrue[pieceRoots[p, evR[b], crossings[b], b], restSlope[#, 0] == 0 &]]]]]];
stringsOut = Association[Table[b -> Module[{pc = pieces[b], cr = crossings[b], ev = evR[b]},
      <|"events" -> ev,
       "items" -> reps[b],
       "pieces" -> Table[Join[KeyDrop[p, {"regions"}], <|"kind" -> pieceKind[p, ev], "corner" -> regionCorner[p["region"]],
           "rootIn" -> If[p["entry"] === "start", None, cr[[p["entry"]]]["root"]], "rootOut" -> If[p["exit"] === "infinity", bk["finalRoots"][b], cr[[p["exit"]]]["root"]],
           "restSlopes" -> Table[{g, restSlope[g, p["region"]]}, {g, pieceRoots[p, ev, cr, b]}]|>],
          {p, pc}],
       "crossings" -> Table[Append[cr[[j]], "slope" -> crSl[b][[j]]], {j, Length[cr]}],
       "counts" -> <|"events" -> Length[ev], "pieces" -> Length[pc], "crossings" -> Length[cr]|>|>], {b, labels}]];
pkCounts = Counts[Flatten[Table[pieceKind[#, evR[b]] & /@ pieces[b], {b, labels}]]];
Print["  piece kinds (all strings): ", pkCounts];
out = <|"note" -> "agent w5-rep (E7 workflow 5, stage D part 2), rep-a.wls: the canonical representatives Gamma*_b of the eight E7 strings with the band, for a SYMBOLIC split set (S0, .., S4) and the band lines 113, 116.  See REPORT.txt section 2 for the definition.",
   "conventions" -> <|"Y" -> "Y = Im ell/pi; a height {lead, label} is exact if label = None, otherwise the true height is lead + Im(psi_label + theta_label)/pi with |psi + theta| <= dbar_label (t >= 8)",
     "levels" -> "levels L = Re ell/t; S0..S4 symbols (split points), 113 and 116 the band lines; crit = the real part of the critical value of the start or of the C-turn lift",
     "regions" -> "0 C = {L <= S0}, 1 E2&E1 = [S0, S1], 2 E4&E5 = [S1, S2], 3 p1 = [S2, S3], 4 p7 = [S3, S4], 5 E5&E6 = [S4, 113], 6 band = [113, 116] (no corner), 7 p6 = [116, oo)",
     "lines" -> "line j (j = 0..6) = S0, S1, S2, S3, S4, 113, 116 separates region j (below) and region j + 1 (above)",
     "crossing" -> "the common end on a line of two consecutive pieces; dir +1 upwards (Re ell increasing); its height is that of the run of the piece above; root = the root of the string there; slope = the tropical slope of <root, dX'/d ell> in the annulus between the corner levels of the two regions (110 < L < 122 for the band lines)",
     "vertical" -> "vertical segments on lines: assigned to the lower region (role step), to the band (role band, line 116), or to the region of the corner (role U-turn, the far line in the direction of the first passage; atInfinity at p6)",
     "values" -> "event values of LR7/b (b-book-a.m): Laurent polynomials in q in the unit given (G_p kappa_p^h, K_C+- kappa_C^h)"|>,
   "inputs" -> Association[Table[f -> sha[f], {f, inputFiles}]],
   "regionNames" -> regionName, "lines" -> lineSym, "windowsD3" -> windowsD3, "handoverD3" -> handoverD3,
   "corners" -> Association[Table[c -> <|"level" -> cLevel[c], "type" -> cType[c], "phaseOverPi" -> cPhase[c], "argOverPi" -> cArg[c], "region" -> cRegion[c],
       "labels" -> cLabels[c], "WpSimpleRoots" -> cWp[c], "puiseuxBottomTop" -> cPuiseux[c]|>, {c, cornerNames}]],
   "labelData" -> Association[Table[b -> <|"corner" -> labelCorner[b], "y" -> yOf[b], "l" -> lOf[b], "N" -> NOf[b], "dbarT8" -> dbarUp[b]|>, {b, labels}]],
   "strings" -> stringsOut,
   "totals" -> <|"events" -> tot, "pieces" -> Total[pcCount[[All, 2]]], "crossings" -> Total[crCount[[All, 2]]], "crossingsByLine" -> KeySort[crByLine],
     "bandPieces" -> Total[bandPieces[[All, 2]]], "pieceKinds" -> pkCounts, "Uturns" -> uts, "transitions" -> trCounts|>,
   "facts" -> <|"maxVerticalMoveOverPi" -> maxV, "maxVerticalMoveLeadOverPi" -> maxVlead, "heightWindowOverPi" -> {yMin, yMax},
     "heightWindowLeadOverPi" -> {yMinLead, yMaxLead}, "finalSlopes" -> finSl|>,
   "distanceTable" -> distanceTable[]|>;
Global`pkgPut[out, FileNameJoin[{myDir, "data", "rep-paths.m"}]];
Print["  wrote data/rep-paths.m  sha256 ", sha[FileNameJoin[{myDir, "data", "rep-paths.m"}]]];
summaryExit[];
