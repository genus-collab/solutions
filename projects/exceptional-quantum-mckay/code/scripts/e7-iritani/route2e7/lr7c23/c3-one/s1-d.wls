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
(* s1-d.wls -- agent c3-one, step D: ASSEMBLY.  Reads data/s1-conds.m (s1-a) and the certificates data/s1-cert-T20.m, data/s1-cert-T12.m (s1-b),
   checks that every condition is certified on [5, infinity) with its schedule (both covers), extracts the certified minimal normalised margins
   per class and the combinatorial type (vertex lifts, crossing lift intervals, plateau sides, (S3)), compares the type with LR7/b's skeleton
   (b-geom.m), and writes data/stab-one.m and data/stab-one-type.txt. *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "s1-lib.wl"}]];
Print["s1-d.wls  ", DateString[], "  ", $Version];

section["D0  inputs"];
cd = Global`pkgGet[FileNameJoin[{myDir, "data", "s1-conds.m"}]];
recs = cd["conds"];
certs = Association[Table[T -> Global`pkgGet[FileNameJoin[{myDir, "data", "s1-cert-T" <> ToString[T] <> ".m"}]], {T, {20, 12}}]];
Do[Module[{cr = certs[T]["conditions"]},
   chk["s1-cert-T" <> ToString[T] <> ".m: the same " <> ToString[Length[recs]] <> " conditions in the same order, with the same schedules",
    cr[[All, "id"]] === recs[[All, "id"]] && cr[[All, "sched"]] === recs[[All, "sched"]] && certs[T]["T1"] == T && certs[T]["NHyp"] === NHyp];
   chk["s1-cert-T" <> ToString[T] <> ".m: every segment of every condition certified on every piece (no failed piece), the pieces tile [lo, min(hi, " <> ToString[T] <> ")], and the tail box [" <> ToString[T] <> ", infinity) is certified",
    AllTrue[cr, Function[c, AllTrue[c["segments"], #["fails"] === {} && tilesQ[#["pieces"], #["lo"], Min[#["hi"], T]] &] && c["segments"][[-1, "tail"]]["ok"] === True]]]], {T, {20, 12}}];
kc[c_] := {c["kind"], c["class"]};

section["D1  the certified minimal normalised margins per class (lower bounds of sign * M/(t^k s^m); cover T1 = 20, and the cover T1 = 12)"];
classMin = Association[Table[Module[{idx = Flatten[Position[kc /@ recs, k]], c20 = certs[20]["conditions"], c12 = certs[12]["conditions"], pcs, p56, tl20, tl12, w},
     pcs = Flatten[Table[Map[Append[#, c20[[i, "id"]]] &, Flatten[c20[[i, "segments", All, "pieces"]], 1]], {i, idx}], 1];
     p56 = Select[pcs, #[[2]] <= 6 &];
     tl20 = Min[Table[c20[[i, "segments", -1, "tail", "lb"]], {i, idx}]];
     tl12 = Min[Table[c12[[i, "segments", -1, "tail", "lb"]], {i, idx}]];
     w = First[SortBy[pcs, #[[4]] &]];
     k -> <|"number" -> Length[idx], "weights" -> Union[Table[c20[[i, "weight"]], {i, idx}]], "min56" -> If[p56 === {}, None, Min[p56[[All, 4]]]],
       "minCover" -> w[[4]], "argmin" -> {w[[6]], w[[1]], w[[2]]}, "minTail20" -> tl20, "minTail12" -> tl12, "maxRatio" -> Max[pcs[[All, 5]]]|>], {k, Union[kc /@ recs]}]];
Do[Print["  ", StringPadRight[StringRiffle[k, " "], 40], StringPadLeft[ToString[classMin[k]["number"]], 5], "  weights ", classMin[k]["weights"], "  [5,6]: ", sci[classMin[k]["min56"]],
   "  [5,20]: ", sci[classMin[k]["minCover"]], "  tail(>=20): ", sci[classMin[k]["minTail20"]], "  tail(>=12): ", sci[classMin[k]["minTail12"]], "  max R/expl ", sci[classMin[k]["maxRatio"]]], {k, Keys[classMin]}];
Module[{c20 = certs[20]["conditions"], platConst, platExc, minOf, fb},
  minOf[idx_, test_] := Min[Flatten[Table[Select[Flatten[c20[[i, "segments", All, "pieces"]], 1], test][[All, 4]], {i, idx}]]];
  platConst = Flatten[Position[recs, _?(#["kind"] === "B1" && #["class"] === "plateau" && Length[#["sched"]] == 1 &), {1}, Heads -> False]];
  platExc = Flatten[Position[recs, _?(#["kind"] === "B1" && #["class"] === "plateau" && Length[#["sched"]] > 1 &), {1}, Heads -> False]];
  Print["  plateau pairs of constant side (", Length[platConst], "): min on [5, 6] ", sci[minOf[platConst, #[[2]] <= 6 &]], ", on [5, 20] ", sci[minOf[platConst, True &]],
   ";  the two with a side change: min on their certified segments ", sci[minOf[platExc, True &]]];
  fb = SortBy[Table[{Min[Select[Flatten[c20[[i, "segments", All, "pieces"]], 1], #[[2]] <= 6 &][[All, 4]]], recs[[i, "id"]]},
      {i, Flatten[Position[recs, _?(#["kind"] === "B1" && #["class"] === "far-behind" &), {1}, Heads -> False]]}], First];
  Print["  the three smallest far-behind margins f/t^k on [5, 6]: ", Map[{sci[#[[1]]], #[[2]]} &, Take[fb, 3]]]];
chk["every class has a positive certified minimum on [5, 20], on the tail t >= 20 and on the tail t >= 12",
  AllTrue[Values[classMin], #["minCover"] > 0 && #["minTail20"] > 0 && #["minTail12"] > 0 &]];

section["D2  the combinatorial type (certified for all t >= 5)"];
bg = Global`pkgGet[bgeomFile];
model[j_] := bnd[j]["model"];
gapOf[j_, nBelow_] := Module[{kB = nBelow + NV[[j]]}, If[model[j] === "A2", kB, kB + 1]];
cornerShort[j_] := StringReplace[cornerJ[j], {"E2&E1" -> "E21", "E4&E5" -> "E45", "E5&E6" -> "E56"}];
recBy = GroupBy[Select[recs, #["kind"] === "B1" &], {#["string"], #["edge"]} &];
(* the sign of a B1 record on the whole of [5, infinity) if constant, else its schedule *)
sideRec[r_] := If[Length[r["sched"]] == 1, r["sched"][[1, 3]], r["sched"]];
typeOf[st_] := Module[{ids = vertIds[st], k0 = st["k0"], nb = Length[st["canon"]], edges, verts, start},
   start = <|"id" -> ids[[1]], "corner" -> cornerJ[ids[[1, 1]]], "k" -> ids[[1, 2]] + NV[[ids[[1, 1]]]],
     "dir" -> If[ptLead[ids[[2]], k0]["L"] > levJ[ids[[1, 1]]], "out", "in"],
     "partner" -> Module[{p = SelectFirst[recBy[{st["label"], 1}], #["class"] === "plateau" && #["at"] === "A" &, None]}, If[p === None, None, {p["O"], sideRec[p]}]]|>;
   edges = Table[Module[{A = ids[[e]], B = ids[[e + 1]], dir, rows, js},
      dir = If[B === "far", 1, Sign[ptLead[B, k0]["L"] - ptLead[A, k0]["L"]]];
      rows = Select[recBy[{st["label"], e}], #["class"] === "regular" &];
      js = SortBy[Union[#["O"][[1]] & /@ rows], dir levJ[#] &];
      <|"edge" -> e, "A" -> A, "B" -> B, "dir" -> dir,
        "crossings" -> Table[Module[{rj = Select[rows, #["O"][[1]] == j &], nBelow},
           nBelow = Max[Select[rj, sideRec[#] dir < 0 &][[All, "O", 2]]];
           <|"label" -> labT[[j]], "j" -> j, "corner" -> cornerJ[j], "nBelow" -> nBelow, "gap" -> gapOf[j, nBelow],
             "consistent" -> (AllTrue[rj, (sideRec[#] dir < 0) == (#["O"][[2]] <= nBelow) &])|>], {j, js}]|>], {e, nb + 1}];
   verts = Table[Module[{V = ids[[k + 1]], P = ids[[k]], Nx = ids[[k + 2]], dIn, dOut, ty, pin, pout, s3in, s3out},
      dIn = Sign[ptLead[V, k0]["L"] - ptLead[P, k0]["L"]]; dOut = If[Nx === "far", 1, Sign[ptLead[Nx, k0]["L"] - ptLead[V, k0]["L"]]];
      ty = Which[isC[V[[1]]], "Cturn", dIn != dOut, "Uturn", True, "pass"];
      If[ty === "Cturn",
       pin = SelectFirst[recBy[{st["label"], k}], #["class"] === "plateau" && #["at"] === "B" &];
       pout = SelectFirst[recBy[{st["label"], k + 1}], #["class"] === "plateau" && #["at"] === "A" &];
       s3in = SelectFirst[recs, #["kind"] === "S3" && #["id"] === pin["id"] <> " (beyond)" &, None];
       s3out = SelectFirst[recs, #["kind"] === "S3" && #["id"] === pout["id"] <> " (behind)" &, None]];
      <|"bend" -> k, "id" -> V, "side" -> st["canon"][[k, 2]], "corner" -> cornerJ[V[[1]]], "k" -> V[[2]] + NV[[V[[1]]]], "dIn" -> dIn, "dOut" -> dOut, "type" -> ty,
        "hairpin" -> (P === Nx),
        "plateau" -> If[ty === "Cturn", <|"partner" -> pin["O"], "sideIn" -> sideRec[pin], "sideOut" -> sideRec[pout],
            "behindBoth" -> (s3in =!= None && s3out =!= None && s3in["sched"] === {{5, Infinity, 1}} && s3out["sched"] === {{5, Infinity, -1}})|>, None]|>], {k, nb}];
   <|"label" -> st["label"], "k0" -> k0, "start" -> start, "edges" -> edges, "verts" -> verts|>];
types = Association[Map[#["label"] -> typeOf[#] &, stringsS]];
chk["every crossing lift interval is consistent (the lifts below the line are exactly those n <= nBelow, inside the window)",
  AllTrue[Flatten[Values[types][[All, "edges", All, "crossings"]]], #["consistent"] &]];
chk["every C-turn has its partner behind the vertex on both legs, certified on [5, infinity) ((S3): f > |B - A|^2 on the incoming edge, f < 0 on the outgoing)",
  AllTrue[Select[Flatten[Values[types][[All, "verts"]]], #["type"] === "Cturn" &], #["plateau"]["behindBoth"] &]];
(* the comparison with LR7/b *)
okB = AllTrue[stringsS, Function[st, Module[{ty = types[st["label"]], sk = bg["skeleton"][st["label"]]},
     ty["start"]["id"] === sk["start"]["id"] && ty["start"]["k"] == sk["start"]["k"] && ty["start"]["corner"] === sk["start"]["corner"] && ty["start"]["dir"] === sk["start"]["dir"] &&
      AllTrue[Range[Length[ty["edges"]]], Function[e, ty["edges"][[e, "dir"]] == sk["edges"][[e, 1]] &&
          Sort[Map[{#["j"], #["corner"], #["gap"], #["nBelow"]} &, ty["edges"][[e, "crossings"]]]] === Sort[sk["edges"][[e, 2]]]]] &&
      AllTrue[Range[Length[ty["verts"]]], Function[k, Module[{v = ty["verts"][[k]], w = sk["verts"][[k]]},
          v["id"] === w["id"] && v["k"] == w["k"] && v["side"] == w["side"] && v["dIn"] == w["dIn"] && v["dOut"] == w["dOut"] && v["type"] === w["type"] && v["hairpin"] === w["hairpin"] &&
           v["corner"] === w["corner"]]]]]]];
chk["the certified combinatorial type equals LR7/b's skeleton (b-geom.m): every start (id, corner, local lift, out/in), every edge (direction; crossing lift intervals with corner, gap and nBelow), every vertex (id, corner, local lift, side, dIn, dOut, type, hairpin)", okB];
platRows = Flatten[Table[Map[{st["label"], #["bend"], #["id"], #["side"], #["plateau"]} &, Select[types[st["label"]]["verts"], #["type"] === "Cturn" &]], {st, stringsS}], 1];
platNonConst = Select[platRows, ListQ[#[[5, "sideIn"]]] || ListQ[#[[5, "sideOut"]]] &];
Print["  plateau sides (sideIn, sideOut) at the 29 C-turns: ", Tally[Map[{#[[5, "sideIn"]], #[[5, "sideOut"]]} &, platRows]]];
Print["  C-turns whose plateau side is NOT constant on [5, infinity): ", Map[{#[[1]], #[[2]], idStr[#[[3]]], #[[5, "sideIn"]]} &, platNonConst]];
chk["the plateau sides are constant (+1 w.r.t. the incoming edge, -1 w.r.t. the outgoing edge) at 27 of the 29 C-turns; at the C-turn (1,4) of T[3] and of T[3'] the side w.r.t. the incoming first edge is -1 before and +1 after a certified change interval",
  Length[platNonConst] == 2 && Sort[platNonConst[[All, 1]]] === {"3", "3'"} && AllTrue[platNonConst, #[[3]] === {4, 4} && #[[2]] == 1 && #[[5, "sideOut"]] === -1 &] &&
   Count[platRows, _?(#[[5, "sideIn"]] === 1 && #[[5, "sideOut"]] === -1 &)] == 27];
startPartners = Map[{#["label"], #["start"]["id"], #["start"]["partner"]} &, Values[types]];
Print["  partners at the starts at C: ", Select[startPartners, #[[3]] =!= None &]];
chk["the starts at C: the partner (1,5) of the start (4,1) of T[4] lies on the side +1 (left, above) of the first edge, the partner (4,-4) of the start (1,0) of T[1] on the side -1, both for all t >= 5",
  Select[startPartners, #[[3]] =!= None &] === {{"4", {2, 1}, {{4, 5}, 1}}, {"1", {4, 0}, {{2, -4}, -1}}}];

section["D3  data/stab-one.m and data/stab-one-type.txt"];
canon[r_] := Module[{base = <|"kind" -> r["kind"], "class" -> r["class"], "id" -> r["id"], "expectedSign" -> r["sgn"], "schedule" -> r["sched"]|>},
   Join[base, Switch[r["kind"],
     "B1" | "S3", <|"string" -> r["string"], "edge" -> r["edge"], "A" -> r["A"], "B" -> r["B"], "obstacle" -> r["O"], "margin" -> Switch[r["alt"], "c", "c = Im[(O - A) conj(B - A)]", "fb", "f = Re[(O - A) conj(B - A)]", "fa", "f - |B - A|^2 = Re[(O - B) conj(B - A)]"]|>,
     "B2", <|"string" -> r["string"], "bend" -> r["bend"], "at" -> r["at"], "side" -> r["side"], "margin" -> "T = Im[(V_{k+1} - V_k) conj(V_k - V_{k-1})]"|>,
     "A", <|"pair" -> labT[[r["pair"]]], "n" -> r["n"], "margin" -> If[r["alt"] === "m", "m_ab = Im(ell_a - ell_b) - 2 pi n_ab", "2 pi - sign * m_ab"]|>,
     "B0", <|"pair" -> labT[[r["pair"]]], "margin" -> "Re(ell_a - ell_b)"|>]]];
sideStr[x_] := If[IntegerQ[x], ToString[x], StringRiffle[Map[ToString[#[[3]]] <> " on [" <> ToString[#[[1]], InputForm] <> ", " <> If[#[[2]] === Infinity, "oo", ToString[#[[2]], InputForm]] <> "]" &, x], " / "]];
typeText = StringRiffle[Map[Function[ty, ty["label"] <> ": start " <> idStr[ty["start"]["id"]] <> " " <> ty["start"]["corner"] <> " k=" <> ToString[ty["start"]["k"]] <> " " <> ty["start"]["dir"] <>
      If[ty["start"]["partner"] === None, "", " [partner " <> idStr[ty["start"]["partner"][[1]]] <> " side " <> ToString[ty["start"]["partner"][[2]]] <> "]"] <>
      StringJoin[Table[" | " <> If[ty["edges"][[e, "dir"]] == 1, "up", "dn"] <> If[ty["edges"][[e, "crossings"]] === {}, "", " [" <> StringRiffle[Map[cornerShort[#["j"]] <> ":" <> ToString[#["gap"]] &, ty["edges"][[e, "crossings"]]], " "] <> "]"] <>
         If[e <= Length[ty["verts"]], Module[{v = ty["verts"][[e]]}, " | " <> idStr[v["id"]] <> If[v["side"] == 1, "+", "-"] <> " " <> v["corner"] <> " k=" <> ToString[v["k"]] <> " " <> v["type"] <>
            If[v["hairpin"], "(hairpin)", ""] <> If[v["type"] === "Cturn", " [partner " <> idStr[v["plateau"]["partner"]] <> " in " <> sideStr[v["plateau"]["sideIn"]] <> " out " <> sideStr[v["plateau"]["sideOut"]] <> " behind]", ""]], " | far"],
        {e, Length[ty["edges"]]}]]], Values[types]], "\n"];
Global`pkgExport[FileNameJoin[{myDir, "data", "stab-one-type.txt"}], typeText <> "\n", "Text"];
Global`pkgPut[<|"note" -> "agent c3-one (E7 stage C3, first implementation, 7 Oct 2026): the stability theorem for t >= 5 (E7 analogue of thm:E6Istab) under the hypothesis N = NHyp (tracker order 2, 4, 2', 1, 1', 2'', 3', 3) and C1's enclosures.  conditions: every condition in canonical form with its expected sign (the sign at t = infinity) and its certified sign schedule {lo, hi, sign} (one segment [5, infinity) except the two plateau pairs whose side changes); classMinima: certified lower bounds of sign * M/(t^k s^m) per class (on [5, 6], on [5, 20], on the tails t >= 20 and t >= 12) and the largest error-to-margin ratio; type: the combinatorial type (starts, edges with crossing lift intervals {label, corner, nBelow, gap}, vertices with local lifts, sides, types, plateau sides and the (S3) property), certified for all t >= 5; exceptions: the plateau pairs whose side is not constant.",
   "hypotheses" -> <|"NHyp" -> NHyp, "trackerOrder" -> labT, "enclosures" -> "LR7C1/c1-asm/data/e7-enclosures-t5.m (sha256 01c527bf...)", "strings" -> "CERT e7-defdata.m (sha256 371b13bb...)"|>,
   "conditions" -> Map[canon, recs], "classMinima" -> Map[Map[If[NumericQ[#], N[#, 10], #] &, #] &, classMin], "type" -> types,
   "exceptions" -> Map[<|"id" -> #[[1]], "zeroOfLargeTForm" -> #[[2]], "schedule" -> SelectFirst[recs, Function[r, r["id"] === #[[1]]]]["sched"]|> &, cd["exceptions"]],
   "counts" -> Tally[kc /@ recs],
   "scripts" -> {"s1-lib.wl", "s1-a.wls", "s1-b.wls (T1 = 20, 12)", "s1-c.wls (controls)", "s1-d.wls (this assembly)"}|>, FileNameJoin[{myDir, "data", "stab-one.m"}]];
Print["  wrote data/stab-one.m and data/stab-one-type.txt"];
Print[typeText];
summaryExit[];
