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
(* s1-c.wls -- agent c3-one, step C: CONTROLS of the certificate (each must be detected where pre-registered).
   The certificate's decision procedure (certOnBoxS: the sign of the normalised margin certified on a box) is applied to altered positions,
   with the EXPECTED signs and schedules of data/s1-conds.m (the correct model), on three boxes: A = [5, 51/10], M = [10, 11], T = the tail
   box of all t >= 20.  Baseline: with the correct positions every condition is certified on A, M and T with its scheduled sign.
     C1  every expected sign flipped: refused on A and on T (all conditions);
     C2  psi omitted (H_b = 0): the degenerate conditions (3 same-argument pairs, the C pair, 60 plateau pairs, 59 (S3)) are refused on A and T;
     C3  a wrong first correction where a condition is degenerate:
         (a) c of p1 (label 2) with the opposite sign: the pair (2, 2') is refused on A and T;
         (b) c of E2&E1 (label 3) with the opposite sign: the pair (3', 3) is refused on A and T;
         (c) the C first corrections 2 Log(1 - r), 2 Log(1 + r) exchanged: the C pair (B0 and A), all 60 plateau pairs and all 59 (S3) are
             refused on A and T;
         (d) the E6 branch arg r = pi/8 in place of pi/12: the side of T[3'] at (1,4) is refused on A and the side of T[3] at (1,4) on M
             (their sign changes would move to t* = 4.01 and 8.02);
     C4  a wrong N_b: N_2'' + 1, and N_1' - 1: conditions are refused, every one of them involving a lift of that label;
     C5  a wrong far end: log(1/50) in place of log 50, and the far end over 2' (level 110) in place of 1' (level 122): conditions are refused,
         every one of them on a last edge (B = far end) or at a last bend;
     C6  every enclosure radius E_b multiplied by 100: some conditions are refused on A (the enclosure errors are used);
     C7  the tiling test detects a gap (one piece removed from a recorded cover of s1-b). *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "s1-lib.wl"}]];
Print["s1-c.wls  ", DateString[], "  ", $Version];

section["C0  the conditions and the baseline"];
{conds, okLoad, condData} = loadConditions[FileNameJoin[{myDir, "data", "s1-conds.m"}]];
chk["a fresh enumeration reproduces data/s1-conds.m (" <> ToString[Length[conds]] <> " conditions)", okLoad];
sigAt[c_, tv_] := Module[{sg = Select[c["sched"], #[[1]] <= tv <= #[[2]] &]}, If[sg === {}, 0, sg[[1, 3]]]];
sigLast[c_] := c["sched"][[-1, 3]];
byId = Association[Map[#["id"] -> # &, conds]];
mkBoxes[] := {boxPiece[5, 51/10], boxPiece[10, 11], boxTail[20]};
{bxA, bxM, bxT} = mkBoxes[];
(* refused[list, boxes]: the ids not certified with the correct schedule sign on box A (at t = 5), M (t = 10) or T (last segment) *)
refusedOnA[lst_, bA_] := Select[lst, ! certOnBoxS[#, bA, sigAt[#, 5]]["ok"] &][[All, "id"]];
refusedOnM[lst_, bM_] := Select[lst, ! certOnBoxS[#, bM, sigAt[#, 10]]["ok"] &][[All, "id"]];
refusedOnT[lst_, bT_] := Select[lst, ! certOnBoxS[#, bT, sigLast[#]]["ok"] &][[All, "id"]];
tb = AbsoluteTime[];
base = {refusedOnA[conds, bxA], refusedOnM[conds, bxM], refusedOnT[conds, bxT]};
Print["  baseline evaluated in ", Round[AbsoluteTime[] - tb, 0.1], " s"];
chk["BASELINE: with the correct positions every condition is certified with its scheduled sign on A = [5, 51/10], M = [10, 11] and the tail T = [20, infinity)",
  base === {{}, {}, {}}];
degenSet = Select[conds, (#["kind"] === "A" && #["class"] === "same limiting argument") || (#["kind"] === "B0" && #["class"] === "C pair") ||
     (#["kind"] === "B1" && #["class"] === "plateau") || #["kind"] === "S3" &][[All, "id"]];
cSet = Select[conds, (#["kind"] === "B0" && #["class"] === "C pair") || #["id"] === "arg 4,1 (m)" || (#["kind"] === "B1" && #["class"] === "plateau") || #["kind"] === "S3" &][[All, "id"]];
Print["  degenerate set: ", Length[degenSet], " conditions;  C set: ", Length[cSet]];
involvesLabel[c_, j_] := Module[{ids = Cases[Lookup[c, {"A", "B", "O"}, None], {_Integer, _Integer}]},
   MemberQ[ids[[All, 1]], j] || (KeyExistsQ[c, "pair"] && MemberQ[c["pair"], j]) ||
    (c["kind"] === "B2" && Module[{v = vertIds[stringOf[c["string"]]]}, MemberQ[Cases[v[[c["bend"] ;; c["bend"] + 2]], {_Integer, _Integer}][[All, 1]], j]])];

section["C1  every expected sign flipped"];
Module[{nA, nT},
  nA = Count[conds, _?(certOnBoxS[#, bxA, -sigAt[#, 5]]["ok"] &)];
  nT = Count[conds, _?(certOnBoxS[#, bxT, -sigLast[#]]["ok"] &)];
  ctrl["every one of the " <> ToString[Length[conds]] <> " conditions with its sign FLIPPED is refused on A (" <> ToString[nA] <> " accepted) and on T (" <> ToString[nT] <> " accepted)", nA == 0 && nT == 0]];

section["C2  psi omitted (leading positions and enclosure errors only)"];
Module[{bA0 = Join[bxA, <|"H" -> ConstantArray[cZero, nL]|>], bT0 = Join[bxT, <|"H" -> ConstantArray[cZero, nL]|>], sel, rA, rT},
  sel = Map[byId, degenSet];
  rA = refusedOnA[sel, bA0]; rT = refusedOnT[sel, bT0];
  ctrl["with psi omitted all " <> ToString[Length[sel]] <> " degenerate conditions (3 same-argument pairs, the C pair, 60 plateau pairs, 59 (S3)) are refused on A (" <> ToString[Length[rA]] <>
    ") and on T (" <> ToString[Length[rT]] <> ")", Length[sel] == 123 && Length[rA] == Length[sel] && Length[rT] == Length[sel]]];

section["C3  a wrong first correction where a condition is degenerate"];
(* (a) c of p1 (label 2, tracker index 1) with the opposite sign *)
Module[{save = cExprV, res, bA, bM, bT},
  cExprV[[1]] = -cExprV[[1]]; {bA, bM, bT} = mkBoxes[];
  res = {refusedOnA[conds, bA], refusedOnT[conds, bT]};
  cExprV = save;
  Print["  (a) refused on A: ", res[[1]], ";  on T: ", res[[2]]];
  ctrl["(a) with c_p1 of the opposite sign the same-argument pair (2, 2') is refused on A and on T", MemberQ[res[[1]], "arg 2,2' (m)"] && MemberQ[res[[2]], "arg 2,2' (m)"]]];
(* (b) c of E2&E1 (label 3, tracker index 8) with the opposite sign *)
Module[{save = cExprV, res, bA, bM, bT},
  cExprV[[8]] = -cExprV[[8]]; {bA, bM, bT} = mkBoxes[];
  res = {refusedOnA[conds, bA], refusedOnT[conds, bT]};
  cExprV = save;
  Print["  (b) refused on A: ", res[[1]], ";  on T: ", res[[2]]];
  ctrl["(b) with c_E2&E1 of the opposite sign the same-argument pair (3', 3) is refused on A and on T", MemberQ[res[[1]], "arg 3',3 (m)"] && MemberQ[res[[2]], "arg 3',3 (m)"]]];
(* (c) the C first corrections exchanged: 2 Log(1 - r) at C+ and 2 Log(1 + r) at C- *)
Module[{save = sigCV, res, bA, bM, bT},
  sigCV = -sigCV; {bA, bM, bT} = mkBoxes[];
  res = {refusedOnA[Map[byId, cSet], bA], refusedOnT[Map[byId, cSet], bT], refusedOnA[conds, bA]};
  sigCV = save;
  Print["  (c) refused on A: ", Length[res[[3]]], " conditions in all, ", Length[res[[1]]], " of the ", Length[cSet], " of the C set;  on T: ", Length[res[[2]]], " of the C set"];
  ctrl["(c) with the C corrections 2 Log(1 -+ r) exchanged all " <> ToString[Length[cSet]] <> " conditions of the C set (the C pair in (B0) and (A), 60 plateau pairs, 59 (S3)) are refused on A and on T",
   Length[cSet] == 121 && Length[res[[1]]] == Length[cSet] && Length[res[[2]]] == Length[cSet]]];
(* (d) the E6 branch arg r = pi/8 *)
Module[{res, bA, bM, bT, i3p = "T[3'] e1 (3',0)->(1,4) / (4,0)", i3 = "T[3] e1 (3,0)->(1,4) / (4,0)"},
  rPh = 1/8; {bA, bM, bT} = mkBoxes[];
  res = {refusedOnA[conds, bA], refusedOnM[conds, bM], refusedOnT[conds, bT]};
  rPh = 1/12;
  Print["  (d) refused on A: ", res[[1]], ";  on M: ", res[[2]], ";  on T: ", res[[3]]];
  ctrl["(d) with arg r = pi/8 (E6's branch) the side of T[3'] at (1,4) is refused on A = [5, 5.1] and the side of T[3] at (1,4) on M = [10, 11]", MemberQ[res[[1]], i3p] && MemberQ[res[[2]], i3]]];
{bxA, bxM, bxT} = mkBoxes[];
chk["the model is restored after C3 (baseline again on A)", refusedOnA[conds, bxA] === {}];

section["C4  a wrong lift N_b"];
wrongN[j_, dn_] := Module[{save = NV, cN, common, rA, rT, bad},
   NV = ReplacePart[NV, j -> NV[[j]] + dn];
   cN = loadConditionsAltered[];
   NV = save;
   common = Select[cN, KeyExistsQ[byId, #["id"]] &];
   common = Map[Join[#, <|"sgn" -> byId[#["id"]]["sgn"], "sched" -> byId[#["id"]]["sched"]|>] &, common];
   rA = refusedOnA[common, bxA]; rT = refusedOnT[common, bxT];
   bad = Union[rA, rT];
   {Length[common], bad, AllTrue[bad, involvesLabel[byId[#], j] &]}];
(* the altered model's conditions: fresh enumeration and margins, plus the (A) second margins and (S3) with the ORIGINAL m-signs *)
loadConditionsAltered[] := Module[{c0 = buildConditions[], cA2, cS3},
   c0 = Select[c0, KeyExistsQ[byId, #["id"]] &];
   cA2 = Map[mkSecondA[#, byId[#["id"]]["sgn"]] &, Select[c0, #["kind"] === "A" &]];
   cS3 = Map[mkS3, Select[c0, #["kind"] === "B1" && #["class"] === "plateau" && If[#["at"] === "A", #["A"], #["B"]][[1]] == 4 &]];
   Join[c0, cA2, cS3]];
Module[{r6 = wrongN[6, 1]},
  Print["  N_2'' + 1: ", r6[[1]], " common conditions, ", Length[r6[[2]]], " refused, e.g. ", Take[r6[[2]], UpTo[6]]];
  ctrl["with N_2'' + 1 conditions are refused (" <> ToString[Length[r6[[2]]]] <> "), every one of them involving a lift of 2''", Length[r6[[2]]] > 0 && r6[[3]]]];
Module[{r5 = wrongN[5, -1]},
  Print["  N_1' - 1: ", r5[[1]], " common conditions, ", Length[r5[[2]]], " refused, e.g. ", Take[r5[[2]], UpTo[6]]];
  ctrl["with N_1' - 1 conditions are refused (" <> ToString[Length[r5[[2]]]] <> "), every one of them involving a lift of 1'", Length[r5[[2]]] > 0 && r5[[3]]]];

section["C5  a wrong far end"];
SetAttributes[wrongFar, HoldAll];
lastQ[c_] := Module[{st = stringOf[c["string"]]}, (c["kind"] === "B1" || c["kind"] === "S3") && c["B"] === "far" || c["kind"] === "B2" && c["bend"] == Length[st["canon"]]];
wrongFar[setup_, restore_] := Module[{cN, common, rA, rT, bad},
   setup; cN = loadConditionsAltered[]; restore;
   common = Map[Join[#, <|"sgn" -> byId[#["id"]]["sgn"], "sched" -> byId[#["id"]]["sched"]|>] &, Select[cN, KeyExistsQ[byId, #["id"]] &]];
   rA = refusedOnA[common, bxA]; rT = refusedOnT[common, bxT];
   bad = Union[rA, rT];
   {Length[common], bad, AllTrue[bad, lastQ[byId[#]] &]}];
Module[{rf = wrongFar[farLogVec = -farLogVec, farLogVec = -farLogVec]},
  Print["  log(1/50): ", rf[[1]], " common conditions, ", Length[rf[[2]]], " refused, e.g. ", Take[rf[[2]], UpTo[6]]];
  ctrl["with the far end at log(1/50) + Re ell_1' conditions are refused (" <> ToString[Length[rf[[2]]]] <> "), every one of them on a last edge or at a last bend", Length[rf[[2]]] > 0 && rf[[3]]]];
Module[{rf = wrongFar[farJ = 3, farJ = 5]},
  Print["  far end over 2': ", rf[[1]], " common conditions, ", Length[rf[[2]]], " refused, e.g. ", Take[rf[[2]], UpTo[6]]];
  ctrl["with the far end log 50 + Re ell_2' (level 110) conditions are refused (" <> ToString[Length[rf[[2]]]] <> "), every one of them on a last edge or at a last bend", Length[rf[[2]]] > 0 && rf[[3]]]];
chk["the model is restored after C4, C5 (N, far end)", NV === NHyp && farLogVec === {1, 0, 2} && farJ == 5 && refusedOnA[conds, bxA] === {}];

section["C6  enclosure radii E_b x 100"];
Module[{bA, bM, bT, rA},
  Escale = 100; {bA, bM, bT} = mkBoxes[]; rA = refusedOnA[conds, bA]; Escale = 1;
  Print["  refused on A with E x 100: ", rA];
  ctrl["with every E_b multiplied by 100 some conditions are refused on A (" <> ToString[Length[rA]] <> "): the enclosure errors are really used", Length[rA] > 0]];

section["C7  the tiling test"];
Module[{cert = Global`pkgGet[FileNameJoin[{myDir, "data", "s1-cert-T20.m"}]], p},
  p = cert["conditions"][[1, "segments", 1, "pieces"]];
  ctrl["the tiling test detects a gap (one piece removed from the recorded cover of the first condition)", tilesQ[p, 5, 20] && ! tilesQ[Delete[p, Ceiling[Length[p]/2]], 5, 20]]];
summaryExit[];
