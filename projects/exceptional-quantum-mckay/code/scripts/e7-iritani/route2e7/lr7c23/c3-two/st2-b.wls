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
(* st2-b.wls -- agent c3-two (E7 stage C3, second implementation): assembly of the two certified covers into data/stab-two.m.
   Reads data/stab-two-T12.m (half-unit pieces of [5, 12] + tail t >= 12) and data/stab-two-T20.m (half-unit pieces of [5, 20] + tail
   t >= 20), both written by st2-a.wls; checks that they certify the SAME conditions (keys, kinds, classes, relations, expected signs,
   sign sources, weights) on complete covers; writes data/stab-two.m (canonical form, expected signs, certified minimal normalised
   margins) for the comparison with the first implementation.  Exact rationals only in the decisions. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "st2-lib.wl"}]];
Print["st2-b.wls  ", DateString[], "  ", $Version];
section["B0  the two runs"];
f12 = FileNameJoin[{myDir, "data", "stab-two-T12.m"}]; f20 = FileNameJoin[{myDir, "data", "stab-two-T20.m"}];
r12 = Global`pkgGet[f12]; r20 = Global`pkgGet[f20];
Print["  sha256 T12 ", sha256[f12], "\n  sha256 T20 ", sha256[f20]];
check["both files read; T1 = 12 and 20; the same hypothesis N = (5,4,4,0,4,4,4,4) and the same input hashes",
  AssociationQ[r12] && AssociationQ[r20] && r12["T1"] === 12 && r20["T1"] === 20 && r12["hypN"] === r20["hypN"] === Thread[labs -> hypN] &&
   r12["inputs"] === r20["inputs"] && r12["inputs"]["defdata"] === shaDef && r12["inputs"]["enclosures"] === shaEnc];
c12 = r12["conditions"]; c20 = r20["conditions"];
fields = {"key", "kind", "class", "start", "relation", "expectedSign", "signSource", "weight", "cSign", "leadingForm"};
sameQ[a_, b_] := Length[a] == Length[b] && AllTrue[Range[Length[a]], Function[i, AllTrue[fields, a[[i, #]] === b[[i, #]] &]]];
check["the two runs certify the same " <> ToString[Length[c12]] <> " conditions, in the same order, with the same kinds, classes, relations, expected signs, sign sources, weights and c signs",
  sameQ[c12, c20]];
check["every condition is certified on every piece and on the tail, in both runs", AllTrue[Join[c12, c20], #["allPiecesAndTailCertified"] === True &]];
check["keys distinct; counts B1 1600 (28 own start), B2 62, A 56, B0 28",
  DuplicateFreeQ[c12[[All, "key"]]] && Count[c12, _?(#["kind"] === "B1" &)] == 1600 && Count[c12, _?(#["kind"] === "B1" && #["start"] &)] == 28 &&
   Count[c12, _?(#["kind"] === "B2" &)] == 62 && Count[c12, _?(#["kind"] === "A" &)] == 56 && Count[c12, _?(#["kind"] === "B0" &)] == 28];
check["every certified lower bound is a positive exact rational (pieces and tails, both runs)",
  AllTrue[Join[c12, c20], Function[c, AllTrue[{c["minLB"], c["tailLB"], c["minLB56"]}, (Head[#] === Rational || Head[#] === Integer) && # > 0 &]]]];

section["B1  merge and write data/stab-two.m"];
covMin[c_] := Min[c["minLB"], c["tailLB"]];
merged = Table[Module[{a = c12[[i]], b = c20[[i]]},
    <|"key" -> a["key"], "kind" -> a["kind"], "class" -> a["class"], "ownStart" -> a["start"], "relation" -> a["relation"],
      "expectedSign" -> a["expectedSign"], "signSource" -> a["signSource"], "weight" -> a["weight"], "leadingForm" -> a["leadingForm"], "cSign" -> a["cSign"],
      "minLB56" -> a["minLB56"], "cover12" -> <|"piecesMin" -> a["minLB"], "piecesArgmin" -> a["minLBpiece"], "tailMin" -> a["tailLB"]|>,
      "cover20" -> <|"piecesMin" -> b["minLB"], "piecesArgmin" -> b["minLBpiece"], "tailMin" -> b["tailLB"]|>,
      "certifiedMinMargin" -> Max[covMin[a], covMin[b]], "maxDepth" -> Max[a["maxDepth"], b["maxDepth"]]|>], {i, Length[c12]}];
check["for every condition the certified minimal normalised margin over t >= 5 (best of the two covers) is positive",
  AllTrue[merged, #["certifiedMinMargin"] > 0 &]];
classOf[m_] := If[m["kind"] === "B1" && m["ownStart"], {m["kind"], m["class"], "own start"}, {m["kind"], m["class"]}];
classTab = Map[Function[k, Module[{sel = Select[merged, classOf[#] === k &]},
     <|"class" -> k, "number" -> Length[sel], "min56" -> Min[sel[[All, "minLB56"]]], "minAll" -> Min[sel[[All, "certifiedMinMargin"]]],
       "tail20" -> Min[sel[[All, "cover20", "tailMin"]]], "relations" -> Union[sel[[All, "relation"]]], "signSources" -> Union[sel[[All, "signSource"]]]|>]], Union[classOf /@ merged]];
Print["  class, number, min normalised margin on [5, 6], over t >= 5, on the tail t >= 20, relations:"];
Do[Print["    ", StringPadRight[StringRiffle[r["class"], " / "], 34], StringPadLeft[ToString[r["number"]], 5], "   ", StringPadRight[nd[r["min56"], 4], 10],
   StringPadRight[nd[r["minAll"], 4], 10], StringPadRight[nd[r["tail20"], 4], 10], r["relations"]], {r, classTab}];
sets = <|"B1" -> Sort[Map[{#["key"][[2]], #["key"][[3]], #["key"][[6]]} &, Select[merged, #["kind"] === "B1" &]]],
   "B2" -> Sort[Map[Rest[#["key"]] &, Select[merged, #["kind"] === "B2" &]]],
   "A" -> Sort[Map[Rest[#["key"]] &, Select[merged, #["kind"] === "A" &]]], "B0" -> Sort[Map[#["key"][[2]] &, Select[merged, #["kind"] === "B0" &]]]|>;
outF = FileNameJoin[{myDir, "data", "stab-two.m"}];
Global`pkgPut[<|"note" -> "agent c3-two (E7 stage C3, the SECOND, independent implementation of the stability certificate): the conditions (A), (B0), (B1) incl. every own-start pair, (B2) of the eight canonical strings, certified for ALL t >= 5 on two complete covers (half-unit pieces of [5, 12] + tail t >= 12; half-unit pieces of [5, 20] + tail t >= 20), by st2-a.wls; assembled by st2-b.wls.",
   "hypotheses" -> {"C1 enclosure lemma (a), (b) for t >= 5 with the exact polynomials of LR7C1/c1-asm/data/e7-enclosures-t5.m (sha256 01c527bf...)",
     "N = (5,4,4,0,4,4,4,4) in tracker order (2, 4, 2', 1, 1', 2'', 3', 3) for the continued logarithms (stage C2)",
     "the canonical strings of CERT/work/route2e7/cert7/tracker/data/e7-defdata.m (sha256 371b13bb...)"},
   "expectedSignInputs" -> "crossing sides and C-partner relations read from LR7/b/data/b-skeleton.txt (checked against b-events.txt); (B0) from C1's certified order by modulus; same-level, far, (A) derived (see signSource)",
   "positions" -> "ell_j = L_j t + l_j + i pi y_j + d_j, d_j = psi_j + theta_j, y_j = phaseOverPi_j + arg(lambda*_j)/pi + 2 N_j; obstacle (c, n) = ell_c + 2 pi i n; far end = log 50 + Re ell_1' + i pi k0",
   "canonicalForm" -> r12["canonicalForm"], "relations" -> r12["relations"],
   "normalisation" -> "F = margin/(t^k s^m), weight {k, m} = the dominant monomial of the exact expansion (minimal s-power m, maximal t-power k at it); margins listed are certified lower bounds of expectedSign * F, rounded down to 1e-8",
   "conditions" -> merged, "classes" -> classTab, "sets" -> sets,
   "window" -> <|"rule" -> "obstacles with leading Im within 2 pi of the edge's leading Im range (closed)", "minOutside" -> r12["windowMinOut"], "dSup" -> r12["dSup"]|>,
   "sources" -> <|"T12" -> sha256[f12], "T20" -> sha256[f20]|>|>, outF];
Print["  wrote ", outF];
back = Global`pkgGet[outF];
check["data/stab-two.m re-read: the same conditions and sets", back["conditions"] === merged && back["sets"] === sets && Length[back["sets"]["B1"]] == 1600];

section["B2  controls (each must be detected)"];
Module[{bad = c20}, bad[[17]] = Join[bad[[17]], <|"expectedSign" -> -bad[[17, "expectedSign"]]|>];
  control["the run comparison detects one flipped expected sign", ! sameQ[c12, bad]]];
Module[{bad = Delete[c20, 300]}, control["the run comparison detects a missing condition", ! sameQ[c12, bad]]];
Module[{bad = c20}, bad[[5]] = Join[bad[[5]], <|"allPiecesAndTailCertified" -> False|>];
  control["the certification check detects one uncertified condition", ! AllTrue[Join[c12, bad], #["allPiecesAndTailCertified"] === True &]]];
finish[];
