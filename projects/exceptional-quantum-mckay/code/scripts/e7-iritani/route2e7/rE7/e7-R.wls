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
Global`pkgDepth = 2;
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
(* [pkg] line 1 of the archived source, the work/ location block (fatal variant), was removed by the packer: Global`TCWork and Global`TCProj are set by the package header above *)
(* [pkg] line 2 of the archived source (the location block) was removed by the packer *)
(* e7-R.wls -- exact R_E7, STEP 6: R recomputed from the CERTIFIED files of the final run (E7 analogue of E6's links/F6/f6-R.wls).
   Inputs: the final run's copy-back PROJECT/cluster/e7-track-final (results/start.m, results/start-theory.m, results/jobs/*/result.m,
   results/jobs/assembly.m, results/VERDICT.txt, the pinned e7-defdata.m), Step 1's exact table work/route2e7/rE7/data/e7-orb.m, op7's R.
   (0) INTEGRITY: the assembly is certified on (0, 6] and records the sha256 of the start, the theory and the 25 job results: each file present
       has exactly that hash; the verdict reads CERTIFIED (0, 6]; the definitions data are the pinned file.
   (1) HEIGHT INDICES: kStart(b) := sigma_{jo(b)} + 2 nStart(b) (sigma from the certified start, nStart from the definitions) equals the basis
       height index k0(b) (0 over +2, 1 over -2) for all eight labels.
   (2) CLASS REPLAY (an implementation independent of the assembler's): from the straight strings at t = 1/10000 (the start's end lists), apply the
       certified string events of every task in time order (single inserts at position `edge`, group inserts in foot order from `edge`, releases of the bend at position `bend`); every
       event's recorded bendsBefore must equal the replayed list; every task must start from and end with the replayed lists; at t = 5/4 the lists
       must be the canonical lists of the definitions data; the fixed tasks on [5/4, 6] carry no string event.  So, by the taut-string lemma, the
       continued class of the straight string S_b is the canonical class for t in [5/4, 6].
   (3) R: R[(k,m), b(beta)] = m_beta sign<beta, v> q^(m - kStart(b)) from Step 1's exact table and the certified kStart; equal to Step 1's R and to
       op7's R (64 entries); det R = 16 q^22.  R involves only labels and height indices, not bend lists: it is a class invariant (independent of the
       far-end constant 50, which fixes only the representatives).
   CONTROLS (each must be detected): a side flipped in one insert record; one insert record removed; two labels' sigma exchanged; two strings'
   canonical lists exchanged; Step 1's table with omega^+ data (m_beta negated). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  " <> info]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
PJ = Global`TCProj; WK = Global`TCWork;
sha[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
Print["e7-R.wls   ", DateString[]];
FR = PJ <> "/cluster/e7-track-final/";
asm = Global`pkgGet[FR <> "results/jobs/assembly.m"]; st = Global`pkgGet[FR <> "results/start.m"];
ddF = FR <> "work/route2e7/cert7/tracker/data/e7-defdata.m"; defd = Global`pkgGet[ddF];
jobNames = asm["inputs"]["jobs"][[All, 1]];
(* ---------------- (0) integrity ---------------- *)
chk["(0) the final assembly is certified on (0, 6] (version tracker-v3-e7r)", TrueQ[asm["certified"]] && asm["range"] === {0, 6} && asm["version"] === "tracker-v3-e7r"];
chk["(0) the start, the start theory and the 25 job results present have exactly the sha256 the assembly recorded",
  sha[FR <> "results/start.m"] === asm["inputs"]["start"] && sha[FR <> "results/start-theory.m"] === asm["inputs"]["theory"] && Length[jobNames] == 25 &&
   AllTrue[asm["inputs"]["jobs"], sha[FR <> "results/jobs/" <> #[[1]]] === #[[2]] &]];
chk["(0) results/VERDICT.txt reads 'VERDICT: CERTIFIED (0, 6]'", StringStartsQ[Global`pkgImport[FR <> "results/VERDICT.txt", "Text"], "VERDICT: CERTIFIED (0, 6]"]];
chk["(0) the definitions data are the pinned e7-defdata.m (sha256 371b13bb...)", sha[ddF] === "371b13bba8e72a6203bb413d71cd13dd907ed57434aef8f1b88810c5417d65f0"];
labT = defd["labels"]; strings = defd["strings"]; canon = strings[[All, "canon"]];
cluster = AssociationThread[labT -> (If[MemberQ[{"2", "4", "2'"}, #], -2, 2] & /@ labT)];
k0Of[b_] := If[cluster[b] == 2, 0, 1];
(* ---------------- (1) height indices ---------------- *)
kStartOf[sig_] := AssociationThread[labT -> Table[sig[[sp["jo"]]] + 2 sp["nStart"], {sp, strings}]];
kStart = kStartOf[st["sigma"]];
chk["(1) kStart(b) = sigma_jo + 2 nStart(b) = k0(b) (0 over +2, 1 over -2) for all eight labels (sigma from the certified start)",
  AllTrue[labT, kStart[#] == k0Of[#] &], ToString[Normal[kStart]]];
chk["(1) the strings' recorded k0 are the basis height indices", AllTrue[strings, #["k0"] == k0Of[#["label"]] &]];
(* ---------------- (2) the class replay ---------------- *)
jobs = SortBy[Table[Global`pkgGet[FR <> "results/jobs/" <> nm], {nm, jobNames}], #["T1"] &];
replay[jobsIn_, start_] := Module[{cur = start, ok = True, why = {}, nEv = 0, nExp = 0, nGrp = 0, nRel = 0, at54 = None, fixedEvents = 0},
   Do[Module[{sev},
     If[j["startBends"] =!= cur, ok = False; AppendTo[why, {"start lists of the task at T1 = " <> ToString[j["T1"]]}]];
     sev = SortBy[Select[j["events"], MemberQ[{"insert", "release"}, #["type"]] &], {#["tlo"], #["thi"]} &];
     If[j["mode"] === "fixed" && sev =!= {}, fixedEvents += Length[sev]];
     Do[Module[{s = Position[labT, e["string"]][[1, 1]], bl},
        bl = cur[[s]];
        If[e["bendsBefore"] =!= bl, ok = False; AppendTo[why, {"bendsBefore", e["string"], N[e["tlo"], 8]}]];
        Which[
         e["type"] === "insert" && ListQ[e["obstacle"]] && ListQ[e["obstacle"][[1]]],
          nGrp++; nEv++; nExp += Length[e["obstacle"]];
          bl = Join[Take[bl, e["edge"] - 1], Transpose[{e["obstacle"], e["side"]}], Drop[bl, e["edge"] - 1]],
         e["type"] === "insert",
          nEv++; nExp++; bl = Join[Take[bl, e["edge"] - 1], {{e["obstacle"], e["side"]}}, Drop[bl, e["edge"] - 1]],
         e["type"] === "release",
          nEv++; nExp++; nRel++;
          If[! (1 <= e["bend"] <= Length[bl] && bl[[e["bend"]]] === {e["obstacle"], e["side"]}), ok = False; AppendTo[why, {"release record does not match the bend", e["string"], N[e["tlo"], 8]}]];
          bl = Delete[bl, e["bend"]],
         True, ok = False; AppendTo[why, {"unhandled event type", e["type"]}]];
        cur[[s]] = bl], {e, sev}];
     If[j["endBends"] =!= cur, ok = False; AppendTo[why, {"end lists of the task ending at T2 = " <> ToString[j["T2"]]}]];
     If[j["T2"] === 5/4, at54 = cur]], {j, jobsIn}];
   <|"ok" -> ok, "why" -> why, "nEv" -> nEv, "nExp" -> nExp, "nGrp" -> nGrp, "nRel" -> nRel, "at54" -> at54, "end" -> cur, "fixedEvents" -> fixedEvents|>];
chk["(2) the start piece ends with the straight strings (empty lists) at t = 1/10000", st["endBends"] === ConstantArray[{}, 8] && st["tEnd"] === 1/10000];
chk["(2) the tasks tile [1/10000, 6]: consecutive T2 = T1", jobs[[1, "T1"]] === 1/10000 && jobs[[-1, "T2"]] === 6 && AllTrue[Range[24], jobs[[#, "T2"]] === jobs[[# + 1, "T1"]] &]];
rp = replay[jobs, st["endBends"]];
chk["(2) THE REPLAY: every event's bendsBefore, every task's start and end lists agree with the replayed lists", TrueQ[rp["ok"]], ToString[Take[rp["why"], UpTo[3]]]];
chk["(2) 61 string-event records (60 inserts, 7 of them group inserts, and 1 release), 72 events with the groups expanded", rp["nEv"] == 61 && rp["nExp"] == 72 && rp["nGrp"] == 7 && rp["nRel"] == 1,
  ToString[{rp["nEv"], rp["nExp"], rp["nGrp"], rp["nRel"]}]];
chk["(2) at t = 5/4 the replayed lists are the canonical lists of the definitions data", rp["at54"] === canon];
chk["(2) the fixed tasks on [5/4, 6] carry no string event, and the lists at t = 6 are the canonical lists", rp["fixedEvents"] == 0 && rp["end"] === canon];
farSw = Flatten[Select[#["events"], #["type"] === "farSwitch" &] & /@ jobs];
chk["(2) one far-end switch, from label " <> If[farSw === {}, "?", labT[[farSw[[1, "from"]]]]] <> " to " <> If[farSw === {}, "?", labT[[farSw[[1, "to"]]]]] <> " (it changes no class)",
  Length[farSw] == 1 && labT[[farSw[[1, "from"]]]] === "1" && labT[[farSw[[1, "to"]]]] === "1'"];
(* ---------------- (3) R ---------------- *)
orb = Global`pkgGet[WK <> "/route2e7/rE7/data/e7-orb.m"]; tab = orb["table"]; cols = orb["columns"];
Rfrom[tabIn_, kSt_] := Table[Module[{row = AssociationThread[cols -> ConstantArray[0, 8]]},
     Do[If[r["mb"][[l]] != 0, row[r["labels"][[l]]] += r["mb"][[l]] Sign[r["pv"][[l]]] Global`qQ^(r["m"] - kSt[r["labels"][[l]]])], {l, Length[r["posS"]]}];
     Values[row]], {r, tabIn}];
Rcert = Rfrom[tab, kStart];
op7 = Global`pkgGet[WK <> "/route2e7/op7/route2e7-op.m"];
chk["(3) the rows are Part B's chosen rays in order and the columns op7's", tab[[All, "k"]] === orb["chosen"][[All, 1]] && tab[[All, "m"]] === orb["chosen"][[All, 2]] && cols === op7["Rcolumns"]];
chk["(3) R from the certified height indices EQUALS Step 1's R and op7's R (64 entries)", Expand[Rcert - orb["R"]] === ConstantArray[0, {8, 8}] && Expand[Rcert - op7["R"]] === ConstantArray[0, {8, 8}]];
chk["(3) det R = 16 q^22", Expand[Factor[Det[Rcert]] - 16 Global`qQ^22] === 0];
Print["  R (qQ = q = e^{i pi h}; rows ", orb["chosen"], ", columns ", cols, "):"]; Do[Print["    ", InputForm[r]], {r, Rcert}];
(* ---------------- controls ---------------- *)
flipJobs = Module[{js = jobs, i = Position[jobs[[All, "T1"]], 1/1000][[1, 1]], evs, p},
   evs = js[[i, "events"]]; p = FirstPosition[evs, e_ /; e["type"] === "insert" && ! ListQ[e["obstacle"][[1]]], None, {1}][[1]];
   evs[[p, "side"]] = -evs[[p, "side"]]; js[[i, "events"]] = evs; js];
ctrl["a side flipped in one insert record of the task [1/1000, 1/4]: the replay fails", ! TrueQ[replay[flipJobs, st["endBends"]]["ok"]]];
dropJobs = Module[{js = jobs, i = Position[jobs[[All, "T1"]], 1/1000][[1, 1]], evs, p},
   evs = js[[i, "events"]]; p = FirstPosition[evs, e_ /; e["type"] === "insert", None, {1}][[1]];
   js[[i, "events"]] = Delete[evs, p]; js];
ctrl["one insert record removed: the replay fails", ! TrueQ[replay[dropJobs, st["endBends"]]["ok"]]];
ctrl["the sigma of labels 2 and 4 exchanged: some kStart differs from k0 (and R changes)",
  Module[{sg = st["sigma"]}, sg[[{1, 2}]] = sg[[{2, 1}]]; Module[{ks = kStartOf[sg]}, ! AllTrue[labT, ks[#] == k0Of[#] &] && Expand[Rfrom[tab, ks] - op7["R"]] =!= ConstantArray[0, {8, 8}]]]];
ctrl["the canonical lists of strings 2 and 4 exchanged (3' and 3 would be vacuous: their lists coincide): the lists at 5/4 differ", canon[[1]] =!= canon[[2]] && rp["at54"] =!= canon[[{2, 1, 3, 4, 5, 6, 7, 8}]]];
ctrl["Step 1's table with m_beta negated (the omega^+ data): R differs", Module[{t2 = Map[Append[#, "mb" -> -#["mb"]] &, tab]}, Expand[Rfrom[t2, kStart] - op7["R"]] =!= ConstantArray[0, {8, 8}]]];
Global`pkgPut[<|"note" -> "e7-R.wls: R_E7 from the certified files of the final run (Step 6)", "R" -> Rcert, "kStart" -> kStart, "replay" -> KeyDrop[rp, {"at54", "end"}],
   "assemblySha" -> sha[FR <> "results/jobs/assembly.m"], "checks" -> {nPass, nFail}|>, WK <> "/route2e7/rE7/data/e7-R.m"];
Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
