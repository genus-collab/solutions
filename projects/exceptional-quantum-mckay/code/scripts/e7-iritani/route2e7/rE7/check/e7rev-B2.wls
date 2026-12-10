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
(* e7rev-B2.wls -- INDEPENDENT REVIEW, task B2: a second implementation of Step 6's class replay.  From the straight strings at the end of
   the certified start piece, apply the certified string events of the 25 job results of the final run (single inserts at position
   "edge"; group inserts with the obstacles ordered by their certified FEET (not by the recorded order); releases of the bend at position
   "bend"), checking every recorded bendsBefore, every task's start and end lists, the hairpins announced by inserts, and the canonical
   lists at t = 5/4 and t = 6.  Own code; reads the copy-back by absolute path; writes only into its own folder.
   Vertex model of a string of label b: V_0 = (jo(b), nStart(b)), then the bends (c, n) with sides, then the far end.  Insert at edge e
   (the edge [V_{e-1}, V_e]) puts the new bends between V_{e-1} and V_e, i.e. before the e-th bend of the list. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  " <> ToString[info]]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
PJ = Global`pkgVProj;
FD = StringReplace[DirectoryName[First[$ScriptCommandLine]], "\\" -> "/"];
sha[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
Print["e7rev-B2.wls   ", DateString[]];
FR = PJ <> "/cluster/e7-track-final/";
asm = Global`pkgGet[FR <> "results/jobs/assembly.m"]; st = Global`pkgGet[FR <> "results/start.m"];
ddF = FR <> "work/route2e7/cert7/tracker/data/e7-defdata.m"; defd = Global`pkgGet[ddF];
(* ---------------- integrity ---------------- *)
jobRecs = asm["inputs"]["jobs"];
chk["integrity: assembly certified on (0, 6], 25 job files recorded, each present with the recorded sha256; start.m likewise; VERDICT CERTIFIED (0, 6]",
  TrueQ[asm["certified"]] && asm["range"] === {0, 6} && Length[jobRecs] == 25 && AllTrue[jobRecs, sha[FR <> "results/jobs/" <> #[[1]]] === #[[2]] &] &&
   sha[FR <> "results/start.m"] === asm["inputs"]["start"] && StringStartsQ[Global`pkgImport[FR <> "results/VERDICT.txt", "Text"], "VERDICT: CERTIFIED (0, 6]"]];
chk["integrity: the definitions data are the pinned file the assembly's manifest names", sha[ddF] === asm["manifest"]["defdata"]];
labT = defd["labels"]; strs = defd["strings"];
byLab = AssociationThread[labT -> strs];
canonL = Table[byLab[b]["canon"], {b, labT}];
Print["  labels ", labT, ";  string starts (label: jo, nStart, k0): ", Table[b -> {byLab[b]["jo"], byLab[b]["nStart"], byLab[b]["k0"]}, {b, labT}]];
jobs = SortBy[Table[Append[Global`pkgGet[FR <> "results/jobs/" <> r[[1]]], "file" -> r[[1]]], {r, jobRecs}], #["T1"] &];
chk["every task is CERTIFIED and reached its T2; the tasks tile [1/10000, 6]",
  AllTrue[jobs, #["status"] === "CERTIFIED" && #["tReached"] === #["T2"] &] && jobs[[1, "T1"]] === 1/10000 && jobs[[-1, "T2"]] === 6 &&
   And @@ Table[jobs[[i, "T2"]] === jobs[[i + 1, "T1"]], {i, Length[jobs] - 1}]];
chk["the start piece ends at t = 1/10000 with eight straight strings (empty bend lists)", st["tEnd"] === 1/10000 && st["endBends"] === ConstantArray[{}, 8]];
(* ---------------- the replay ---------------- *)
(* group order from the certified feet: each foot is an interval {lo, hi} (numbers); require pairwise disjoint and inside (0, 1) *)
footOrder[e_] := Module[{ft = e["feet"], ord},
   If[! (ListQ[ft] && Length[ft] == Length[e["obstacle"]]), Return[$Failed, Module]];
   ord = Ordering[ft[[All, 1]]];
   If[! (And @@ Table[ft[[ord[[i]], 2]] < ft[[ord[[i + 1]], 1]], {i, Length[ord] - 1}]) || ! AllTrue[ft, 0 < #[[1]] && #[[2]] < 1 &], Return[$Failed, Module]];
   ord];
hairpinQ[bl_, v0_, obs_] := Module[{verts = Join[{v0}, bl[[All, 1]], {"far"}]},
   AnyTrue[Range[2, Length[verts] - 1], verts[[#]] === obs && verts[[# - 1]] === verts[[# + 1]] &]];
replay[jobsIn_, groupMode_: "feet"] := Module[{cur = AssociationThread[labT -> st["endBends"]], bad = {}, nRec = 0, nIns = 0, nGrp = 0, nRel = 0, nExp = 0,
    nHair = 0, grpOrderSame = 0, at54 = None, overlap = {}, lastT = AssociationThread[labT -> 0], fixedEv = 0, farSw = {}, feetBad = 0},
   Do[Module[{evs, sEv},
     If[Values[cur] =!= j["startBends"], AppendTo[bad, {"start lists", j["file"]}]];
     evs = j["events"];
     farSw = Join[farSw, Select[evs, #["type"] === "farSwitch" &]];
     sEv = Select[evs, MemberQ[{"insert", "release"}, #["type"]] &];
     If[j["mode"] === "fixed", fixedEv += Length[sEv]];
     (* stable sort by the lower end of the certified time interval *)
     sEv = sEv[[Ordering[sEv[[All, "tlo"]]]]];
     Do[Module[{b = e["string"], bl, v0},
        bl = cur[b]; v0 = {byLab[b]["jo"], byLab[b]["nStart"]};
        nRec++;
        If[e["tlo"] < lastT[b], AppendTo[overlap, {b, N[e["tlo"], 10]}]]; lastT[b] = e["thi"];
        If[e["bendsBefore"] =!= bl, AppendTo[bad, {"bendsBefore", b, N[e["tlo"], 10], j["file"]}]];
        Which[
         e["type"] === "insert" && MatchQ[e["obstacle"], {{_Integer, _Integer} ..}],
          Module[{ord = If[groupMode === "feet", footOrder[e], Reverse[Range[Length[e["obstacle"]]]]], newB},
           If[ord === $Failed, feetBad++; ord = Range[Length[e["obstacle"]]]];
           If[ord === Range[Length[e["obstacle"]]], grpOrderSame++];
           newB = Transpose[{e["obstacle"][[ord]], e["side"][[ord]]}];
           If[! (1 <= e["edge"] <= Length[bl] + 1), AppendTo[bad, {"edge out of range", b}]];
           bl = Join[bl[[1 ;; e["edge"] - 1]], newB, bl[[e["edge"] ;;]]];
           nIns++; nGrp++; nExp += Length[newB]],
         e["type"] === "insert",
          If[! (1 <= e["edge"] <= Length[bl] + 1), AppendTo[bad, {"edge out of range", b}]];
          bl = Insert[bl, {e["obstacle"], e["side"]}, e["edge"]];
          nIns++; nExp++,
         e["type"] === "release",
          If[! (1 <= e["bend"] <= Length[bl]) || bl[[e["bend"]]] =!= {e["obstacle"], e["side"]}, AppendTo[bad, {"release does not match", b}]];
          bl = Drop[bl, {e["bend"]}];
          nRel++; nExp++];
        If[KeyExistsQ[e, "hairpinAt"], nHair++; If[! hairpinQ[bl, v0, e["hairpinAt"]], AppendTo[bad, {"announced hairpin missing", b, e["hairpinAt"]}]]];
        cur[b] = bl], {e, sEv}];
     If[Values[cur] =!= j["endBends"], AppendTo[bad, {"end lists", j["file"]}]];
     If[j["T2"] === 5/4, at54 = Values[cur]]], {j, jobsIn}];
   <|"bad" -> bad, "nRec" -> nRec, "nIns" -> nIns, "nGrp" -> nGrp, "nRel" -> nRel, "nExp" -> nExp, "nHair" -> nHair, "grpOrderSame" -> grpOrderSame,
     "at54" -> at54, "end" -> Values[cur], "overlap" -> overlap, "fixedEv" -> fixedEv, "farSw" -> farSw, "feetBad" -> feetBad|>];
rp = replay[jobs];
Print["  replay: ", KeyDrop[rp, {"at54", "end", "farSw"}], tm[]];
chk["THE REPLAY (own code): every recorded bendsBefore, every task's start and end lists, and every announced hairpin agree with the replayed lists",
  rp["bad"] === {}, ToString[Take[rp["bad"], UpTo[4]]]];
chk["the group inserts' obstacles are in the order of their certified, pairwise disjoint feet in (0, 1), which is the recorded order",
  rp["feetBad"] == 0 && rp["grpOrderSame"] == rp["nGrp"]];
chk["per string, the string events have nondecreasing certified time intervals (no ambiguity of order)", rp["overlap"] === {}, ToString[rp["overlap"]]];
chk["counts: 61 string-event records = 60 inserts (7 group inserts) + 1 release; 72 events with the groups expanded",
  rp["nRec"] == 61 && rp["nIns"] == 60 && rp["nGrp"] == 7 && rp["nRel"] == 1 && rp["nExp"] == 72, ToString[{rp["nRec"], rp["nIns"], rp["nGrp"], rp["nRel"], rp["nExp"]}]];
chk["at t = 5/4 the replayed lists are the canonical lists of the definitions data", rp["at54"] === canonL];
chk["the 19 fixed tasks on [5/4, 6] carry no string event; the lists at t = 6 are the canonical lists", rp["fixedEv"] == 0 && rp["end"] === canonL &&
   Count[jobs[[All, "mode"]], "fixed"] == 19];
chk["exactly one far-end switch, from label 1 to label 1'", Length[rp["farSw"]] == 1 && labT[[rp["farSw"][[1, "from"]]]] === "1" && labT[[rp["farSw"][[1, "to"]]]] === "1'"];
grpSizes = Flatten[Table[Select[j["events"], #["type"] === "insert" && MatchQ[#["obstacle"], {{_Integer, _Integer} ..}] &][[All, "obstacle"]], {j, jobs}], 1];
Print["  group inserts (sizes): ", Length /@ grpSizes, ";  hairpins announced: ", rp["nHair"]];
relEv = Flatten[Table[Select[j["events"], #["type"] === "release" &], {j, jobs}]];
Print["  the release: ", KeyTake[relEv[[1]], {"string", "bend", "obstacle", "side", "bendsBefore"}], " at t in ", N[{relEv[[1, "tlo"]], relEv[[1, "thi"]]}, 8]];
(* ---------------- controls ---------------- *)
modJobs[f_] := Module[{js = jobs, i = SelectFirst[Range[Length[jobs]], Function[ii, AnyTrue[jobs[[ii, "events"]], #["type"] === "insert" &]]], evs, p},
   evs = js[[i, "events"]]; js[[i, "events"]] = f[evs]; js];
flipSide[evs_] := Module[{p = FirstPosition[evs, e_ /; e["type"] === "insert" && MatchQ[e["obstacle"], {_Integer, _Integer}], None, {1}][[1]], ev = evs},
   ev[[p, "side"]] = -ev[[p, "side"]]; ev];
dropIns[evs_] := Module[{p = FirstPosition[evs, e_ /; e["type"] === "insert", None, {1}][[1]]}, Delete[evs, p]];
ctrl["a side flipped in the first single insert: the replay fails", rp["bad"] === {} && replay[modJobs[flipSide]]["bad"] =!= {}];
ctrl["the first insert record removed: the replay fails", replay[modJobs[dropIns]]["bad"] =!= {}];
ctrl["the group inserts applied in REVERSED foot order: the replay fails", replay[jobs, "reversed"]["bad"] =!= {}];
ctrl["the release applied at the neighbouring bend: the replay fails", Module[{js = jobs, i, p},
   i = SelectFirst[Range[Length[jobs]], Function[ii, AnyTrue[jobs[[ii, "events"]], #["type"] === "release" &]]];
   p = FirstPosition[js[[i, "events"]], e_ /; e["type"] === "release", None, {1}][[1]];
   js[[i, "events", p, "bend"]] = js[[i, "events", p, "bend"]] + 1; replay[js]["bad"] =!= {}]];
ctrl["the canonical lists of strings 2 and 2' exchanged differ from the replayed lists at 5/4", canonL[[1]] =!= canonL[[3]] && rp["at54"] =!= canonL[[{3, 2, 1, 4, 5, 6, 7, 8}]]];
(* ---------------- comparison with the author's log ---------------- *)
lgA = Global`pkgImport[PJ <> "/work/route2e7/rE7/logs/e7-R.log", "Text"];
chk["comparison with the author's logs/e7-R.log: it reports the same counts {61, 72, 7, 1}, the replay PASS and the canonical lists at 5/4 and 6",
  StringContainsQ[lgA, "PASS  (2) THE REPLAY"] && StringContainsQ[lgA, "{61, 72, 7, 1}"] && StringContainsQ[lgA, "PASS  (2) at t = 5/4 the replayed lists are the canonical lists"] &&
   StringContainsQ[lgA, "PASS  (2) the fixed tasks on [5/4, 6] carry no string event, and the lists at t = 6 are the canonical lists"]];
Global`pkgPut[<|"note" -> "e7rev-B2.wls: independent replay of the certified string events", "replay" -> KeyDrop[rp, {"farSw"}], "checks" -> {nPass, nFail}|>, FD <> "e7rev-B2-out.m"];
Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
