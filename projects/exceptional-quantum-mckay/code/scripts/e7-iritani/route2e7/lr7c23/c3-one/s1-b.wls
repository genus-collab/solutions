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
(* s1-b.wls [T1] [MAXDEPTH] -- agent c3-one, step B: THE CERTIFICATE of the E7 stability theorem (first implementation).
   For every condition of data/s1-conds.m (s1-a) and every segment {lo, hi, sign} of its sign schedule, the normalised margin
   F = M/(t^k s^m) is evaluated in outward-rounded rational interval arithmetic
     - on a cover of [lo, min(hi, T1)] by pieces [ta, tb] (grid: lo, the integers in between, min(hi, T1); bisected up to MAXDEPTH times where
       needed): box (u, s, v) = (1/t, e^{-t/2}, t e^{-t/2}) in [1/tb, 1/ta] x [e^{-tb/2}, e^{-ta/2}] x [ta e^{-tb/2}, tb e^{-ta/2}];
     - if hi = infinity, on the tail box of ALL t >= T1: [0, 1/T1] x [0, e^{-T1/2}] x [0, T1 e^{-T1/2}] (t e^{-t/2} decreases for t >= 2);
   with ell_b = P0_b + psi_b + theta_b, psi_b = s^{o_b} H_b(s) enclosed, |theta_b| <= E_b(s) (C1's polynomials, valid for t >= 5).
   A segment is certified when sign(F) = its sign is certified on every piece and (hi = infinity) on the tail.
   Also: the window lemma again, margin against enclosure error (R/explicit), the per-class minima, the binding conditions, and the
   consequence for the two plateau pairs whose side changes: (B1) supplied by their (S3) partner condition.  Controls: s1-c.wls.
   Writes data/s1-cert-T<T1>.m. *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "s1-lib.wl"}]];
argsB = Rest[$ScriptCommandLine];
T1 = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 20];
maxDepth = If[Length[argsB] >= 2, ToExpression[argsB[[2]]], 12];
Print["s1-b.wls  ", DateString[], "  ", $Version, "   T1 = ", T1, ",  maxDepth = ", maxDepth];
chk["T1 is an integer >= 6 (tail box [T1, infinity); t e^{-t/2} decreases for t >= 2)", IntegerQ[T1] && T1 >= 6];

section["B0  the conditions"];
Do[chk["sha256 of " <> f <> " = " <> StringTake[shaExpected[f], 16] <> "...", sha256Hex[f] === shaExpected[f]], {f, {encFile, defFile}}];
{conds, okLoad, condData} = loadConditions[FileNameJoin[{myDir, "data", "s1-conds.m"}]];
chk["a fresh enumeration and compilation reproduces data/s1-conds.m exactly (the same " <> ToString[Length[conds]] <> " ids in the same order, kinds, classes, expected signs)", okLoad];
chk["every margin decomposes exactly (M00 + t A + B + Q) with an admissible weight", AllTrue[conds, #["nm"]["ok"] &]];
chk["the hypothesis N = (5, 4, 4, 0, 4, 4, 4, 4) is the one of data/s1-conds.m", condData["NHyp"] === NHyp && NV === NHyp];
kc[c_] := {c["kind"], c["class"]};
Print["  ", Length[conds], " conditions: ", Tally[kc /@ conds]];
Print["  schedules with more than one segment: ", Map[{#["id"], #["sched"]} &, Select[conds, Length[#["sched"]] > 1 &]]];
chk["every schedule starts at t = 5, its segments are disjoint and ordered, and the last one extends to infinity",
  AllTrue[conds, #["sched"][[1, 1]] == 5 && #["sched"][[-1, 2]] === Infinity && AllTrue[Range[Length[#["sched"]] - 1], Function[i, #["sched"][[i, 2]] < #["sched"][[i + 1, 1]]]] &]];

section["B1  the window lemma: sup_{t >= 5} |psi_b + theta_b| < pi/2 for every label (certified)"];
bxAll = mkBoxData[{0, 1/5}, {0, enc["s0"]}, {0, 5 enc["s0"]}, {5, Infinity}];
dBar = Table[upB[cAbsUp[psiHat[bxAll, j, 0]] + ehat[bxAll, j, 0]], {j, nL}];
chk["s0 >= e^{-5/2} and every |d_b| < pi/2 for all t >= 5 (so obstacles more than 2 pi outside the leading height range of an edge stay off it)",
  expNegUp[5/2] <= enc["s0"] && Max[dBar] < ivPi[[1]]/2];

section["B2  the cover of [5, T1] and the tail [T1, infinity)"];
tb0 = AbsoluteTime[];
Do[getPiece[k, k + 1], {k, 5, T1 - 1}];
tailBox = boxTail[T1];
Print["  unit boxes and the tail box built in ", Round[AbsoluteTime[] - tb0, 0.1], " s"];
tb0 = AbsoluteTime[];
res = Table[Map[certifySeg[c, #, T1, maxDepth, tailBox] &, c["sched"]], {c, conds}];
Print["  certification time ", Round[AbsoluteTime[] - tb0, 0.1], " s;  distinct piece boxes: ", Length[boxCache]];
allSegs = Flatten[res, 1];
nFailPieces = Total[Length /@ allSegs[[All, "fails"]]];
chk["every segment of every condition is certified on every piece of its cover (" <> ToString[Total[Length /@ allSegs[[All, "pieces"]]]] <> " pieces in total; failed pieces: " <> ToString[nFailPieces] <> ")", nFailPieces == 0];
If[nFailPieces > 0, Module[{bad = Select[Transpose[{conds, res}], AnyTrue[#[[2]], Function[sg, sg["fails"] =!= {}]] &]},
   Print["  FAILED: ", Take[Map[{#[[1, "id"]], Map[Function[sg, N[sg["fails"], 6]], #[[2]]]} &, bad], UpTo[20]]]]];
chk["for every segment the certified pieces tile [lo, min(hi, T1)] exactly", AllTrue[allSegs, tilesQ[#["pieces"], #["lo"], Min[#["hi"], T1]] &]];
chk["every condition is certified on the tail box (all t >= T1) with the sign of its last segment",
  AllTrue[res, #[[-1, "tail"]] =!= None && #[[-1, "tail"]]["ok"] &]];
If[! AllTrue[res, #[[-1, "tail"]] =!= None && #[[-1, "tail"]]["ok"] &], Print["  tail FAILED: ", Pick[conds[[All, "id"]], ! (#[[-1, "tail"]] =!= None && #[[-1, "tail"]]["ok"]) & /@ res]]];
chk["the certified signs are the scheduled ones (each segment carries its own sign; every piece and the tail were evaluated with it)",
  AllTrue[Transpose[{conds, res}], Function[x, MapThread[#1[[3]] == #2["sgn"] &, {x[[1, "sched"]], x[[2]]}] === ConstantArray[True, Length[x[[2]]]]]]];
(* per-class summaries: number of conditions, pieces, depth, min certified lower bound of sgn F on [5, 6] (pieces inside [5, 6]) and over the
   whole cover, and on the tail *)
Print["  per class: #conditions, pieces per condition (min, max), max bisection depth, min certified lower bound of sgn F on [5, 6] / on [5, T1] (where) / on the tail:"];
classStats = Association[Table[Module[{sel = Select[Transpose[{conds, res}], kc[#[[1]]] === k &], pcs, p56, mn, tl},
     pcs = Flatten[Table[Map[Append[#, x[[1, "id"]]] &, Flatten[x[[2, All, "pieces"]], 1]], {x, sel}], 1];
     p56 = Select[pcs, #[[2]] <= 6 &];
     mn = First[SortBy[pcs, #[[4]] &]];
     tl = Min[Map[#[[2, -1, "tail"]]["lb"] &, sel]];
     Print["    ", StringPadRight[StringRiffle[k, " "], 40], StringPadLeft[ToString[Length[sel]], 5], "   pieces ", MinMax[Map[Total[Length /@ #[[2, All, "pieces"]]] &, sel]],
      "  depth <= ", Max[pcs[[All, 3]]], "   [5,6]: ", If[p56 === {}, "-", sci[Min[p56[[All, 4]]]]], "   cover: ", sci[mn[[4]]], " (", mn[[6]], ", t in [", N[mn[[1]], 6], ", ", N[mn[[2]], 6], "])",
      "   tail: ", sci[tl]];
     k -> <|"number" -> Length[sel], "min56" -> If[p56 === {}, None, Min[p56[[All, 4]]]], "minCover" -> mn[[4]], "argminCover" -> {mn[[6]], mn[[1]], mn[[2]]}, "minTail" -> tl|>], {k, Union[kc /@ conds]}]];
bis = Select[Transpose[{conds, res}], Max[Flatten[#[[2, All, "pieces"]], 1][[All, 3]]] > 0 &];
Print["  conditions that needed bisection: ", Length[bis], If[bis =!= {}, ": " <> ToString[Map[{#[[1, "id"]], Max[Flatten[#[[2, All, "pieces"]], 1][[All, 3]]], Total[Length /@ #[[2, All, "pieces"]]]} &, bis]], ""]];

section["B3  margin against the enclosure error: R/(explicit part), worst per class over the cover and the tail"];
ratioWorst = Table[Module[{pcs = Flatten[x[[2, All, "pieces"]], 1]}, {Max[pcs[[All, 5]]], x[[2, -1, "tail"]]["ratio"]}], {x, Transpose[{conds, res}]}];
Do[Module[{idx = Flatten[Position[kc /@ conds, k]], w},
   w = First[SortBy[idx, -ratioWorst[[#, 1]] &]];
   Print["    ", StringPadRight[StringRiffle[k, " "], 40], " max R/explicit over the cover ", sci[ratioWorst[[w, 1]]], " (", conds[[w, "id"]], ");  on the tail ", sci[Max[ratioWorst[[idx, 2]]]]]], {k, Union[kc /@ conds]}];
worstAll = First[SortBy[Range[Length[conds]], -ratioWorst[[#, 1]] &]];
Print["  BINDING (largest error-to-margin ratio over [5, oo)): ", conds[[worstAll, "id"]], " (", StringRiffle[kc[conds[[worstAll]]], " "], "), ratio ", sci[ratioWorst[[worstAll, 1]]]];
chk["the enclosure errors are strictly smaller than the explicit margins everywhere (every ratio R/explicit < 1)", Max[ratioWorst[[All, 1]]] < 1 && Max[ratioWorst[[All, 2]]] < 1];
first = Table[Module[{p = SelectFirst[Flatten[res[[i, All, "pieces"]], 1], #[[1]] == 5 &]}, {p[[4]], conds[[i, "id"]], StringRiffle[kc[conds[[i]]], " "]}], {i, Length[conds]}];
Print["  the 10 smallest certified lower bounds of sgn F on the first piece at t = 5: ", Map[{sci[#[[1]]], #[[2]], #[[3]]} &, Take[SortBy[first, First], 10]]];

section["B4  the two plateau pairs whose side changes: (B1) from their (S3) conditions; the change certified"];
excC = Select[Transpose[{conds, res}], Length[#[[1, "sched"]]] > 1 &];
Do[Module[{c = x[[1]], r = x[[2]], s3},
   s3 = SelectFirst[Transpose[{conds, res}], #[[1, "kind"]] === "S3" && #[[1, "string"]] === c["string"] && #[[1, "edge"]] == c["edge"] && #[[1, "O"]] === c["O"] &];
   chk[c["id"] <> ": the side c of the partner is certified " <> ToString[c["sched"][[1, 3]]] <> " on [5, " <> ToString[N[c["sched"][[1, 2]], 6]] <> "] and " <> ToString[c["sched"][[2, 3]]] <>
      " on [" <> ToString[N[c["sched"][[2, 1]], 6]] <> ", infinity): the plateau side is NOT constant on [5, infinity); it changes in (" <> ToString[N[c["sched"][[1, 2]], 6]] <> ", " <> ToString[N[c["sched"][[2, 1]], 6]] <> ")",
    c["sched"][[1, 3]] == -c["sched"][[2, 3]] && AllTrue[r, #["fails"] === {} &] && r[[-1, "tail"]]["ok"]];
   chk[c["id"] <> ": its (S3) margin f - |B - A|^2 > 0 (the partner lies beyond the vertex B) is certified on all of [5, infinity), so the partner is never on the closed edge: (B1) holds for this pair",
    s3 =!= Missing["NotFound"] && Length[s3[[1, "sched"]]] == 1 && s3[[1, "sched"]][[1]] === {5, Infinity, 1} && s3[[2, 1, "fails"]] === {} && s3[[2, 1, "tail"]]["ok"] &&
     tilesQ[s3[[2, 1, "pieces"]], 5, T1]]], {x, excC}];
chk["exactly two conditions have a schedule with a sign change (the two plateau pairs at (1,4) on the first edges of T[3] and T[3'])",
  Length[excC] == 2 && Sort[excC[[All, 1, "string"]]] === {"3", "3'"}];
(* (B1) coverage: every (edge, obstacle) pair in the windows is excluded from the closed edge for every t >= 5 *)
b1c = Select[conds, #["kind"] === "B1" &];
chk["(B1) every one of the " <> ToString[Length[b1c]] <> " (edge, obstacle) pairs in the windows is off the closed edge for every t >= 5: c != 0 (crossing, same-level, plateau), f < 0 (far-behind) or f > |B - A|^2 (far-beyond) certified on [5, infinity), or (the two plateau pairs whose side changes) f > |B - A|^2 by their (S3) condition",
  AllTrue[b1c, Function[c, Module[{i = Position[conds[[All, "id"]], c["id"]][[1, 1]]},
     If[Length[c["sched"]] == 1, res[[i, 1, "fails"]] === {} && res[[i, 1, "tail"]]["ok"],
      Module[{j = Position[conds[[All, "id"]], c["id"] <> " (beyond)"][[1, 1]]}, res[[j, 1, "fails"]] === {} && res[[j, 1, "tail"]]["ok"]]]]]]];

section["B5  data"];
Global`pkgPut[<|"note" -> "agent c3-one, s1-b.wls: the certificate of the E7 stability theorem.  For every condition (in the order of data/s1-conds.m) and every segment {lo, hi, sign} of its sign schedule: the pieces {ta, tb, bisection depth, certified lower bound of sign*F (N), R/explicit (N)} covering [lo, min(hi, T1)] and, for hi = infinity, the tail box (all t >= T1).  F = M/(t^k s^m), s = e^{-t/2}; positions from C1's enclosures (t0 = 5) with N = NHyp.",
   "T1" -> T1, "maxDepth" -> maxDepth, "NHyp" -> NHyp, "dBar" -> N[dBar, 10], "classStats" -> Map[Map[If[NumericQ[#], N[#, 12], #] &, #] &, classStats],
   "conditions" -> Table[<|"id" -> conds[[i, "id"]], "kind" -> conds[[i, "kind"]], "class" -> conds[[i, "class"]], "sched" -> conds[[i, "sched"]],
      "weight" -> {conds[[i, "nm"]]["k"], conds[[i, "nm"]]["m"]},
      "segments" -> Map[<|"lo" -> #["lo"], "hi" -> #["hi"], "sgn" -> #["sgn"], "pieces" -> Map[{#[[1]], #[[2]], #[[3]], N[#[[4]], 12], N[#[[5]], 6]} &, #["pieces"]],
          "fails" -> #["fails"], "tail" -> If[#["tail"] === None, None, <|"ok" -> #["tail"]["ok"], "lb" -> N[#["tail"]["lb"], 12], "ratio" -> N[#["tail"]["ratio"], 6]|>]|> &, res[[i]]]|>, {i, Length[conds]}]|>,
  FileNameJoin[{myDir, "data", "s1-cert-T" <> ToString[T1] <> ".m"}]];
Print["  wrote data/s1-cert-T", T1, ".m"];
summaryExit[];
