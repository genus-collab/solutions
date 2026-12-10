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
Global`pkgVerbatim = {"route2e7/lr7/p3/e7-JZ-leading.m", "route2e7/lr7d4/d12/data/d12-a.m", "route2e7/lr7d4/d12/data/d12.m", "route2e7/lr7d5/w5-rep/data/rep-paths.m", "route2e7/lr7d5/w5-split/data/split.m", "route2e7/lr7m6/m6-K/data/K.m", "route2e7/lr7c23/c2-link/data/link.m", "route2e7/lr7c23/c2-link/", "route2e7/lr7c23/c3-one/", "route2e7/lr7c23/c3-two/"};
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
(* asm-a.wls : agent c3-asm (E7 large radius, workflow 3, assembly of stages C2 and C3).
   S0 the inputs (sha256 of every file of the three agent folders and of the project inputs; the final logs);
   S1 the hypothesis on N of both stability implementations is the conclusion (L2) of the link (c2-link);
   S2 the condition sets of the two implementations in canonical form;
   S3 the relations and expected signs on all common conditions, and every difference;
   S4 both implementations certify every condition on covers of [5, infinity) (from their certificate files);
   S5 the two compilations agree: weights, leading normalised forms; exact leading coefficients of the crossings and turns from the
      link's y and the C1 levels;
   controls.  No kernel computation of the certificate itself is repeated here: the certificates are the agents' runs. *)

Global`pkgGet[FileNameJoin[{DirectoryName[First[$ScriptCommandLine]], "asm-lib.wl"}]];
Print["asm-a.wls  ", DateString[], "   E7C3 = ", e7c3];

Global`pkgGet[FileNameJoin[{DirectoryName[First[$ScriptCommandLine]], "asm-data.wl"}]];   (* link, one, conds1, cert20, cert12, two, t12, t20, c1, def, geom and helpers *)

(* ================================================================================================ *)
section["S0  inputs"];
Do[Module[{sums = readSums[e7c3 <> "/" <> ag <> "/SHA256SUMS.txt"], bad},
   bad = Select[Keys[sums], sha[e7c3 <> "/" <> ag <> "/" <> #] =!= sums[#] &];
   check["S0 every file listed in " <> ag <> "/SHA256SUMS.txt (" <> ToString[Length[sums]] <> " files) has its listed sha256", bad === {}];
   If[bad =!= {}, info["mismatch: ", bad]]], {ag, {"c2-link", "c3-one", "c3-two"}}];
projFiles = {
   {"defdata (canonical strings)", deffile, "371b13bba8e72a6203bb413d71cd13dd907ed57434aef8f1b88810c5417d65f0"},
   {"C1 enclosure file", c1file, "01c527bfe2397009895f5593d39b5d623cc3a46b4a8d9687e8ac59b7d9237c6e"},
   {"LR7/b skeleton (Appendix A)", lr7 <> "/b/data/b-skeleton.txt", "6a87c23bf7d96da2b24b7d09152363065cf9a035370673ed1c6bb77838586453"},
   {"LR7/b event table (Appendix B)", lr7 <> "/b/data/b-events.txt", "cad2c1dcf78ccc7ba21cbdb371479a6d657175bc2ec7f64ee94680ae8859af05"},
   {"LR7/a1 corner table", lr7 <> "/a1/e7-corners.m", "4c84fc0166933627077cd60eb41695a8b90e55cb1c41f5c454186718e7281c58"},
   {"LR7/b geometry file b-geom.m", lr7 <> "/b/data/b-geom.m", "e5d62083"},
   {"C1 truth roots (numerical sanity only)", lr7c1 <> "/c1-asm/data/steps156-c-truth.m", "625be662"}};
Do[Module[{h = sha[pf[[2]]]}, check["S0 sha256 of the " <> pf[[1]] <> " = " <> StringTake[h, 16] <> "... (expected " <> StringTake[pf[[3]], 8] <> "...)",
    StringStartsQ[h, pf[[3]]]]], {pf, projFiles}];
check["S0 the link (data/link.m) records the same C1 file, defdata and LR7/a1 corner table",
  link["inputs"]["C1"] === projFiles[[2, 3]] && link["inputs"]["defdata"] === projFiles[[1, 3]] && link["inputs"]["LR7corners"] === projFiles[[5, 3]]];
check["S0 c3-two's two runs record the same inputs: defdata, C1 file, skeleton, events, corners",
  t12["inputs"] === t20["inputs"] && t12["inputs"]["defdata"] === projFiles[[1, 3]] && t12["inputs"]["enclosures"] === projFiles[[2, 3]] &&
   t12["inputs"]["skeleton"] === projFiles[[3, 3]] && t12["inputs"]["events"] === projFiles[[4, 3]] && t12["inputs"]["corners"] === projFiles[[5, 3]]];
check["S0 c3-two's assembly stab-two.m is bound to its two run files (sources = their sha256)",
  two["sources"]["T12"] === sha[t12file] && two["sources"]["T20"] === sha[t20file]];
check["S0 c3-one's data name the same C1 file and defdata",
  StringContainsQ[one["hypotheses"]["enclosures"], "01c527bf"] && StringContainsQ[one["hypotheses"]["strings"], "371b13bb"]];
logSpecs = {
   {"c2-link/logs/link-a.log", "checks passed 163, failed 0;  controls refused 99 of 99"},
   {"c2-link/logs/link-c.log", "checks passed 16, failed 0;  controls refused 2 of 2"},
   {"c3-one/logs/s1-a.log", "checks: 66 passed, 0 failed;  controls: 2 of 2 detected"},
   {"c3-one/logs/s1-b-T20.log", "checks: 19 passed, 0 failed"},
   {"c3-one/logs/s1-b-T12.log", "checks: 19 passed, 0 failed"},
   {"c3-one/logs/s1-c.log", "checks: 16 passed, 0 failed;  controls: 12 of 12 detected"},
   {"c3-one/logs/s1-d.log", "checks: 10 passed, 0 failed"},
   {"c3-two/logs/st2-a-T12.log", "checks: 56 passed, 0 failed;  controls: 10 of 10 detected"},
   {"c3-two/logs/st2-a-T20.log", "checks: 56 passed, 0 failed;  controls: 10 of 10 detected"},
   {"c3-two/logs/st2-b.log", "checks: 10 passed, 0 failed;  controls: 3 of 3 detected"}};
logText = AssociationMap[Global`pkgImport[e7c3 <> "/" <> #, "Text"] &, logSpecs[[All, 1]]];
Do[check["S0 final log " <> ls[[1]] <> ": ALL CHECKS PASSED, no FAIL line, '" <> ls[[2]] <> "'", logOK[logText[ls[[1]]], ls[[2]]]], {ls, logSpecs}];
check["S0 the certificate's verdict re-derived by c2-link (verdict-recheck.txt): VERDICT: CERTIFIED (0, 6]",
  StringContainsQ[Global`pkgImport[e7c3 <> "/c2-link/logs/verdict-recheck.txt", "Text"], "VERDICT: CERTIFIED (0, 6]"]];
check["S0 the tiling checks of the certificate runs passed: c3-one s1-b (T1 = 20, 12), c3-two st2-a (T1 = 12, 20)",
  StringContainsQ[logText["c3-one/logs/s1-b-T20.log"], "PASS  for every segment the certified pieces tile [lo, min(hi, T1)] exactly"] &&
   StringContainsQ[logText["c3-one/logs/s1-b-T12.log"], "PASS  for every segment the certified pieces tile [lo, min(hi, T1)] exactly"] &&
   StringContainsQ[logText["c3-two/logs/st2-a-T12.log"], "PASS  for every condition the certified pieces tile [5, 12] exactly"] &&
   StringContainsQ[logText["c3-two/logs/st2-a-T20.log"], "PASS  for every condition the certified pieces tile [5, 20] exactly"]];

(* ================================================================================================ *)
section["S1  discharge: the hypothesis on N of C3 is the conclusion (L2) of the link C2"];
Nlink = link["Nlist"];
check["S1 the link certifies N = (5,4,4,0,4,4,4,4) in tracker order (2, 4, 2', 1, 1', 2'', 3', 3), at t1 = 5",
  Nlink === {5, 4, 4, 0, 4, 4, 4, 4} && Keys[link["N"]] === trk && Values[link["N"]] === Nlink && link["t1"] === 5];
check["S1 the link's proof conditions (others, lift) and consistency conditions hold at t1 = 5 (fx-15 startBalls) and at the eight further ball sets",
  TrueQ[link["linkAt5"]["proof"]] && TrueQ[link["linkAt5"]["consistent"]] && Length[link["checks"]] == 9 && AllTrue[Values[link["checks"]], TrueQ[#["ok"]] &]];
check["S1 one tracker order everywhere: link, C1 file, defdata labels, c3-one, b-geom",
  link["trackerOrder"] === trk && c1["trackerOrder"] === trk && def["labels"] === trk && one["hypotheses"]["trackerOrder"] === trk && geom["labels"] === trk];
check["S1 c3-one's hypothesis NHyp (stab-one.m, s1-conds.m, both certificate files) is the link's N",
  one["hypotheses"]["NHyp"] === Nlink && conds1["NHyp"] === Nlink && cert20["NHyp"] === Nlink && cert12["NHyp"] === Nlink];
check["S1 c3-two's hypothesis N (both runs) is the link's N, and its stated hypotheses name N and the C1 file",
  (trk /. t12["hypN"]) === Nlink && (trk /. t20["hypN"]) === Nlink && AnyTrue[two["hypotheses"], StringContainsQ[#, "N = (5,4,4,0,4,4,4,4)"] &] &&
   AnyTrue[two["hypotheses"], StringContainsQ[#, "01c527bf"] &]];
check["S1 the corner of every tracker label: link = C1 file = b-geom (2 p1, 4 C-, 2' E5&E6, 1 C+, 1' p6, 2'' p7, 3' E4&E5, 3 E2&E1)",
  AllTrue[trk, link["cornerOfTrackerLabel"][#] === c1["cornerOfLabel"][#] &] && (link["cornerOfTrackerLabel"] /@ trk) === geom["corners"] &&
   (link["cornerOfTrackerLabel"] /@ trk) === {"p1", "C-", "E5&E6", "C+", "p6", "p7", "E4&E5", "E2&E1"}];
lamStar0 = AssociationMap[(c1["bounds"][#]["lamstar"] /. Global`r -> 0) &, trk];
check["S1 lambda*_p at r = 0 is a nonzero rational for every corner (so arg lambda*_p is 0 or pi)", AllTrue[Values[lamStar0], Element[#, Rationals] && # != 0 &]];
yC1[lab_String, nn_Association] := c1["bounds"][lab]["phaseOverPi"] + If[lamStar0[lab] > 0, 0, 1] + 2 nn[lab];
check["S1 y_b = phaseOverPi_p + arg(lambda*_p)/pi + 2 N_b from the C1 file with the link's N equals the link's y (exact, all eight)",
  AllTrue[trk, yC1[#, link["N"]] === link["y"][#] &]];
check["S1 l_p = log|lambda*_p| at r = 0 equals the link's lp (exp compared exactly)", AllTrue[trk, Exp[link["lp"][#]] === Abs[lamStar0[#]] &]];
levT = c1["bounds"][#]["level"] & /@ trk;
check["S1 the levels L_p of the C1 file are (105, 102, 110, 102, 122, 107, 104, 103) = b-geom's", levT === {105, 102, 110, 102, 122, 107, 104, 103} && levT === geom["levels"]];
info["DISCHARGE.  c3-one's hypothesis (H) and c3-two's (H1)+(H2) read: for t >= 5 the continued logarithms satisfy ell_b = ell1_b + 2 pi i N_b + theta_b,"];
info["|theta_b| <= E_b(t), with ell1_b, E_b of the C1 file 01c527bf and N = ", Nlink, ".  This is (L2) of the link (c2-link, link-a.wls), whose"];
info["ell_b is the continuation along u_b of the certificate's continued logarithm ell^trk_b (principal as t -> 0+), the logarithm in which the"];
info["obstacles (c, n) = ell_c + 2 pi i n of the canonical strings are labelled.  The checks above bind the three to the same files and data."];

(* ================================================================================================ *)
section["S2  the condition sets in canonical form"];
condsOne = one["conditions"]; condsTwo = two["conditions"];
byKind[cs_List, k_String] := Select[cs, #["kind"] === k &];
b1One = byKind[condsOne, "B1"]; s3One = byKind[condsOne, "S3"]; b2One = byKind[condsOne, "B2"]; aOne = byKind[condsOne, "A"]; b0One = byKind[condsOne, "B0"];
b1Two = byKind[condsTwo, "B1"]; b2Two = byKind[condsTwo, "B2"]; aTwo = byKind[condsTwo, "A"]; b0Two = byKind[condsTwo, "B0"];
info["c3-one: ", Length[condsOne], " = B1 ", Length[b1One], " + S3 ", Length[s3One], " + B2 ", Length[b2One], " + A ", Length[aOne], " + B0 ", Length[b0One]];
info["c3-two: ", Length[condsTwo], " = B1 ", Length[b1Two], " + B2 ", Length[b2Two], " + A ", Length[aTwo], " + B0 ", Length[b0Two]];
check["S2 c3-one has 1805 = 1600 + 59 + 62 + 56 + 28 conditions, c3-two 1746 = 1600 + 62 + 56 + 28",
  {Length[condsOne], Length[b1One], Length[s3One], Length[b2One], Length[aOne], Length[b0One]} === {1805, 1600, 59, 62, 56, 28} &&
   {Length[condsTwo], Length[b1Two], Length[b2Two], Length[aTwo], Length[b0Two]} === {1746, 1600, 62, 56, 28}];
kB1One = keyOne /@ b1One; kB1Two = keyTwo /@ b1Two;
setEq[a_List, b_List] := DuplicateFreeQ[a] && DuplicateFreeQ[b] && Sort[a] === Sort[b];
check["S2 (B1) the 1600 (string, edge, obstacle) triples: no repetition, the two sets equal", setEq[kB1One, kB1Two] && Length[kB1One] == 1600];
check["S2 (B2) the 62 (string, bend, vertex) triples: the two sets equal", setEq[keyOne /@ b2One, keyTwo /@ b2Two] && Length[b2One] == 62];
check["S2 (A) the 56 (pair, m | 2 pi - |m|) conditions: the two sets equal", setEq[keyOne /@ aOne, keyTwo /@ aTwo] && Length[aOne] == 56];
check["S2 (B0) the 28 pairs: the two sets equal", setEq[keyOne /@ b0One, keyTwo /@ b0Two] && Length[b0One] == 28];
kS3 = keyOne /@ s3One;
plateauOne = keyOne /@ Select[b1One, #["class"] === "plateau" &];
startOf4Key = {"B1", "4", 1, {"1", 5}};
check["S2 c3-one's 59 (S3) conditions sit on exactly the 60 plateau (edge, obstacle) pairs except the partner (1,5) of the start of 4",
  DuplicateFreeQ[kS3] && Length[kS3] == 59 && Length[plateauOne] == 60 && MemberQ[plateauOne, startOf4Key] && Sort[kS3] === Sort[DeleteCases[plateauOne, startOf4Key]]];
stringOf = AssociationMap[Function[lab, SelectFirst[def["strings"], #["label"] === lab &]], trk];
vertsOf[lab_String] := Join[{lbl[{stringOf[lab]["jo"], stringOf[lab]["nStart"]}]}, lbl /@ stringOf[lab]["canon"][[All, 1]], {"far"}];
check["S2 every defdata string has jo = its tracker index", AllTrue[trk, stringOf[#]["jo"] === idxOf[#] &]];
edgeEnds[lab_String, e_Integer] := vertsOf[lab][[{e, e + 1}]];
endsOne[c_Association] := {lbl[c["A"]], If[c["B"] === "far", "far", lbl[c["B"]]]};
endsTwo[c_Association] := {c["key"][[4]], If[MatchQ[c["key"][[5]], {"far", _}], "far", c["key"][[5]]]};
check["S2 every (B1), (S3) condition of c3-one has the end points of its edge in the canonical string, and its obstacle is neither end",
  AllTrue[Join[b1One, s3One], endsOne[#] === edgeEnds[#["string"], #["edge"]] && ! MemberQ[endsOne[#], lbl[#["obstacle"]]] &]];
check["S2 every (B1) condition of c3-two likewise; its far end carries the string's k0",
  AllTrue[b1Two, endsTwo[#] === edgeEnds[#["key"][[2]], #["key"][[3]]] && ! MemberQ[endsTwo[#], #["key"][[6]]] &&
     If[MatchQ[#["key"][[5]], {"far", _}], #["key"][[5, 2]] === stringOf[#["key"][[2]]]["k0"], True] &]];
nBends = Total[Length[stringOf[#]["canon"]] & /@ trk];
hairpins = Flatten[Table[With[{vv = vertsOf[lab]}, Map[{lab, # - 1} &, Select[Range[2, Length[vv] - 1], vv[[# - 1]] === vv[[# + 1]] &]]], {lab, trk}], 1];
info["bends ", nBends, ", hairpins (string, bend index): ", hairpins];
check["S2 70 bends, 8 hairpins (V_{i-1} = V_{i+1}), and the (B2) bends of both implementations are exactly the 62 others, at the right vertex with the canonical side",
  nBends == 70 && Length[hairpins] == 8 &&
   Sort[{#[[2]], #[[3]]} & /@ (keyOne /@ b2One)] === Sort[Complement[Flatten[Table[{lab, i}, {lab, trk}, {i, Length[stringOf[lab]["canon"]]}], 1], hairpins]] &&
   AllTrue[b2One, lbl[#["at"]] === vertsOf[#["string"]][[#["bend"] + 1]] && #["side"] === stringOf[#["string"]]["canon"][[#["bend"], 2]] &] &&
   AllTrue[b2Two, #["key"][[4]] === vertsOf[#["key"][[2]]][[#["key"][[3]] + 1]] &]];
ownStartOne = Select[kB1One, Function[k, k[[4]] === vertsOf[k[[2]]][[1]]]];
ownStartTwo = keyTwo /@ Select[b1Two, TrueQ[#["ownStart"]] &];
check["S2 the own-start pairs (the start of a string against a later edge of the same string): 28 in both, the same", Length[ownStartOne] == 28 && setEq[ownStartOne, ownStartTwo]];
classMap = <|"regular" -> {"crossing"}, "same-level" -> {"same-level@A", "same-level@B"}, "far-behind" -> {"far-behind"},
   "far-beyond" -> {"far-beyond"}, "plateau" -> {"plateau@A", "plateau@B"}|>;
twoB1ByKey = AssociationThread[kB1Two -> b1Two];
check["S2 the classes agree pair by pair: regular = crossing (670), same-level (492), far-behind (267), far-beyond (111), plateau (60)",
  AllTrue[b1One, MemberQ[classMap[#["class"]], twoB1ByKey[keyOne[#]]["class"]] &] &&
   Sort[Tally[#["class"] & /@ b1One]] === Sort[{{"regular", 670}, {"same-level", 492}, {"far-behind", 267}, {"far-beyond", 111}, {"plateau", 60}}]];

(* ================================================================================================ *)
section["S3  relations and expected signs"];
ckOne = condOne /@ condsOne; ckTwo = condTwo /@ condsTwo;
check["S3 no (key, relation) repeats in either list", DuplicateFreeQ[ckOne] && DuplicateFreeQ[ckTwo]];
common = Intersection[ckOne, ckTwo];
check["S3 every condition of c3-two (key and relation) is a condition of c3-one: 1746 common conditions", Length[common] == 1746 && Complement[ckTwo, ckOne] === {}];
extraOne = Complement[ckOne, ckTwo];
check["S3 the 59 conditions of c3-one not in c3-two are the c-sides (relation c) of the 59 C-turn partner pairs; c3-one's (S3) foot relations on these pairs ARE c3-two's (B1) relations",
  Length[extraOne] == 59 && Sort[extraOne] === Sort[{#, "c"} & /@ kS3] && SubsetQ[ckTwo, condOne /@ s3One]];
sgnOne = AssociationThread[ckOne -> (#["expectedSign"] & /@ condsOne)];
sgnTwo = AssociationThread[ckTwo -> (#["expectedSign"] & /@ condsTwo)];
disagree = Select[common, sgnOne[#] =!= sgnTwo[#] &];
check["S3 the expected signs agree on all 1746 common conditions", disagree === {} && AllTrue[common, MemberQ[{-1, 1}, sgnOne[#]] &]];
If[disagree =!= {}, info["disagreements: ", Take[disagree, UpTo[10]]]];
relTally = Sort[Tally[#[[2]] & /@ common]];
info["common conditions by relation: ", relTally];
schedOne = AssociationThread[ckOne -> (#["schedule"] & /@ condsOne)];
cSignTwo = AssociationThread[kB1Two -> (#["cSign"] & /@ b1Two)];
const57 = Select[extraOne, Length[schedOne[#]] == 1 &]; sched2 = Select[extraOne, Length[schedOne[#]] == 2 &];
check["S3 plateau c-sides, 57 of 59: c3-one certified a constant side, c3-two certified the same constant sign of c (its field cSign)",
  Length[const57] == 57 && AllTrue[const57, cSignTwo[#[[1]]] === schedOne[#][[1, 3]] && schedOne[#][[1, {1, 2}]] === {5, Infinity} &]];
check["S3 plateau c-sides, the other 2 (T[3] e1 and T[3'] e1 against the partner (4,0)): c3-one certified -1 then +1 (two segments), c3-two's cSign is 0 (not constant)",
  Length[sched2] == 2 && Sort[sched2[[All, 1]]] === Sort[{{"B1", "3", 1, {"4", 0}}, {"B1", "3'", 1, {"4", 0}}}] &&
   AllTrue[sched2, cSignTwo[#[[1]]] === 0 && schedOne[#][[All, 3]] === {-1, 1} &]];
info["the two schedules: ", {#[[1]], schedOne[#]} & /@ sched2];
check["S3 the partner (1,5) of the start of 4: both certify c with the sign +1 (above the rising first edge)",
  sgnOne[{startOf4Key, "c"}] === 1 && sgnTwo[{startOf4Key, "c"}] === 1 && cSignTwo[startOf4Key] === 1];
check["S3 the C-turn partner relations: 29 incoming legs f - l > 0 (beyond the vertex), 29 outgoing legs and the start of 1 f < 0 (behind), in both",
  Module[{pr = Select[common, MemberQ[kS3, #[[1]]] &]}, Length[pr] == 59 &&
    Count[pr, x_ /; x[[2]] === "f-l" && sgnOne[x] === 1] == 29 && Count[pr, x_ /; x[[2]] === "f" && sgnOne[x] === -1] == 30]];
farKeys = keyTwo /@ Select[b1Two, MemberQ[{"far-behind", "far-beyond"}, #["class"]] &];
check["S3 (information certified by c3-two only) the sign of c of every one of the 378 far pairs is constant (cSign = +-1)",
  Length[farKeys] == 378 && AllTrue[farKeys, MemberQ[{-1, 1}, cSignTwo[#]] &]];
check["S3 c3-two's cSign of every crossing and same-level pair equals its expected sign",
  AllTrue[Select[b1Two, MemberQ[{"crossing", "same-level@A", "same-level@B"}, #["class"]] &], #["cSign"] === #["expectedSign"] &]];

(* ================================================================================================ *)
section["S4  both implementations certify every condition on covers of [5, infinity)"];
idsOne = #["id"] & /@ condsOne;
check["S4 c3-one: ids unique; both certificate files (T1 = 20, 12) list exactly these 1805 conditions",
  DuplicateFreeQ[idsOne] && Sort[idsOne] === Sort[#["id"] & /@ cert20["conditions"]] && Sort[idsOne] === Sort[#["id"] & /@ cert12["conditions"]] &&
   cert20["T1"] === 20 && cert12["T1"] === 12];
schedById = AssociationThread[idsOne -> (#["schedule"] & /@ condsOne)];
segOK[seg_Association, T1_] := Module[{pcs = SortBy[seg["pieces"], First], hiEff},
   hiEff = Min[seg["hi"], T1];
   Length[pcs] > 0 && pcs[[1, 1]] == seg["lo"] && pcs[[-1, 2]] == hiEff && AllTrue[Range[Length[pcs] - 1], pcs[[#, 2]] == pcs[[# + 1, 1]] &] &&
    AllTrue[pcs, #[[1]] < #[[2]] && #[[4]] > 0 &] && seg["fails"] === {} &&
    If[seg["hi"] === Infinity, AssociationQ[seg["tail"]] && TrueQ[seg["tail"]["ok"]] && seg["tail"]["lb"] > 0, seg["tail"] === None && seg["hi"] <= T1]];
condCovered[c_Association, T1_] := c["sched"] === schedById[c["id"]] && Length[c["segments"]] == Length[c["sched"]] &&
   AllTrue[Range[Length[c["sched"]]], Function[i, Module[{sg = c["segments"][[i]]}, {sg["lo"], sg["hi"], sg["sgn"]} === c["sched"][[i]] && segOK[sg, T1]]]];
check["S4 c3-one, cover of [5, 20] + tail t >= 20: every condition and every segment of its schedule: pieces tile [lo, min(hi, 20)] exactly, each certified (lower bound > 0, no failure), tail certified when hi = infinity",
  AllTrue[cert20["conditions"], condCovered[#, 20] &]];
check["S4 c3-one, cover of [5, 12] + tail t >= 12: the same", AllTrue[cert12["conditions"], condCovered[#, 12] &]];
check["S4 c3-one: every condition except the two plateau c-sides has the single segment {5, infinity, expected sign}",
  Module[{multi = Select[condsOne, Length[#["schedule"]] > 1 &]},
   AllTrue[Select[condsOne, Length[#["schedule"]] == 1 &], #["schedule"] === {{5, Infinity, #["expectedSign"]}} &] &&
    Sort[keyOne /@ multi] === Sort[sched2[[All, 1]]]]];
info["c3-one pieces: T1 = 20: ", Total[Length[#["pieces"]] & /@ Flatten[cert20["conditions"][[All, "segments"]]]],
  ", T1 = 12: ", Total[Length[#["pieces"]] & /@ Flatten[cert12["conditions"][[All, "segments"]]]]];
check["S4 c3-two: both run files list the 1746 conditions in the order of stab-two.m with the same keys, relations, expected signs; T1 = 12 and 20",
  t12["T1"] === 12 && t20["T1"] === 20 && Length[t12["conditions"]] == 1746 && Length[t20["conditions"]] == 1746 &&
   AllTrue[{t12, t20}, Function[tr, (#["key"] & /@ tr["conditions"]) === (#["key"] & /@ condsTwo) &&
      (#["relation"] & /@ tr["conditions"]) === (#["relation"] & /@ condsTwo) && (#["expectedSign"] & /@ tr["conditions"]) === (#["expectedSign"] & /@ condsTwo)]]];
twoRunOK[tr_Association] := AllTrue[tr["conditions"], TrueQ[#["allPiecesAndTailCertified"]] && #["maxDepth"] === 0 && #["relationsUsed"] === {#["relation"]} &&
     #["minLB"] > 0 && #["tailLB"] > 0 &];
check["S4 c3-two, cover of [5, 12] (14 half-unit pieces, no bisection) + tail t >= 12: every condition certified on every piece (tiling included in the flag) and on the tail, with its own relation",
  twoRunOK[t12]];
check["S4 c3-two, cover of [5, 20] (30 half-unit pieces) + tail t >= 20: the same", twoRunOK[t20]];
check["S4 c3-two: stab-two.m's recorded minima are the per-run minima",
  AllTrue[Range[1746], Function[i, condsTwo[[i]]["cover12"]["piecesMin"] == t12["conditions"][[i]]["minLB"] && condsTwo[[i]]["cover12"]["tailMin"] == t12["conditions"][[i]]["tailLB"] &&
      condsTwo[[i]]["cover20"]["piecesMin"] == t20["conditions"][[i]]["minLB"] && condsTwo[[i]]["cover20"]["tailMin"] == t20["conditions"][[i]]["tailLB"]]]];

(* ================================================================================================ *)
section["S5  the two compilations agree: weights, leading forms; exact leading coefficients from the link's y"];
idsC1 = #["id"] & /@ conds1["conds"];
check["S5 s1-conds.m lists the same 1805 ids as stab-one.m, with F0 and weights aligned",
  Sort[idsC1] === Sort[idsOne] && Length[conds1["F0"]] == 1805 && Length[conds1["weights"]] == 1805];
F0One = AssociationThread[idsC1 -> conds1["F0"]]; wOne = AssociationThread[idsC1 -> conds1["weights"]];
leadOne = AssociationThread[idsC1 -> (#["lead"] & /@ conds1["conds"])];
oneByCK = AssociationThread[ckOne -> condsOne]; twoByCK = AssociationThread[ckTwo -> condsTwo];
wDiff = Select[common, wOne[oneByCK[#]["id"]] =!= twoByCK[#]["weight"] &];
check["S5 the two implementations normalise each of the 1746 common conditions by the same weight t^k s^m", wDiff === {}];
If[wDiff =!= {}, info["weight differences: ", Length[wDiff], " e.g. ", Take[{#, wOne[oneByCK[#]["id"]], twoByCK[#]["weight"]} & /@ wDiff, UpTo[5]]]];
info["weights: ", Sort[Tally[twoByCK[#]["weight"] & /@ common]]];
psiPath[lab_String] := (c1["bounds"][lab]["logLamStarCan"] - (c1["bounds"][lab]["logLamStarCan"] /. Global`r -> 0)) /. Global`r -> Exp[I Pi/12] Global`s;
psiS[lab_String] := psiPath[lab] + Log[1 + c1["bounds"][lab]["cAlongPathS"]];
oOrd = Table[Module[{ser = Normal[Series[psiS[trk[[j]]], {Global`s, 0, 12}]]}, Min[Select[Range[0, 12], Simplify[Coefficient[ser, Global`s, #]] =!= 0 &]]], {j, 8}];
check["S5 the s-orders o_b of psi_b along the path (C1 file): (2, 1, 6, 1, 8, 10, 4, 2)", oOrd === {2, 1, 6, 1, 8, 10, 4, 2}];
D0 = Table[Simplify[Coefficient[Normal[Series[psiS[trk[[j]]], {Global`s, 0, oOrd[[j]]}]], Global`s, oOrd[[j]]]], {j, 8}];
info["D_b(0) = lim psi_b/s^o_b: ", Thread[trk -> D0]];
lfValue[str_String, dz_List] := N[ToExpression[str] /. {Global`pp -> Pi, Global`lg2 -> Log[2], Global`lg3 -> Log[3], Global`lg5 -> Log[5],
      Global`dx[jj_Integer] :> Re[dz[[jj]]], Global`dy[jj_Integer] :> Im[dz[[jj]]]}, 40];
lfCompare[dz_List, f0_Association] := Select[common, Module[{a = f0[oneByCK[#]["id"]], b = lfValue[twoByCK[#]["leadingForm"], dz]},
     ! (NumericQ[a] && NumericQ[b] && Abs[a - b] <= 10^-8 (1 + Abs[b]))] &];
lfDiff = lfCompare[D0, F0One];
check["S5 (numerical consistency) for all 1746 common conditions c3-one's certified leading normalised form F0 equals c3-two's exact t^0 s^0 coefficient evaluated at D_b(0), to 1e-8",
  lfDiff === {}];
If[lfDiff =!= {}, info["leading-form differences: ", Length[lfDiff], " e.g. ", Take[lfDiff, UpTo[5]]]];
check["S5 c3-one's F0 has the expected sign of every single-segment condition and the final sign of the two schedules",
  AllTrue[condsOne, Sign[F0One[#["id"]]] == #["schedule"][[-1, 3]] &]];
(* exact leading coefficients from the link's y and the C1 levels *)
yy[{lab_String, nn_Integer}] := link["y"][lab] + 2 nn; levv[{lab_String, nn_Integer}] := c1["bounds"][lab]["level"];
ptYL[lab_String, v_] := If[v === "far", {stringOf[lab]["k0"], 122}, {yy[v], levv[v]}];
cross1[lab_String, e_Integer, ob_] := Module[{pa = ptYL[lab, vertsOf[lab][[e]]], pb = ptYL[lab, vertsOf[lab][[e + 1]]], po = {yy[ob], levv[ob]}},
   (po[[1]] - pa[[1]]) (pb[[2]] - pa[[2]]) - (po[[2]] - pa[[2]]) (pb[[1]] - pa[[1]])];
turn1[lab_String, i_Integer] := Module[{pp0 = ptYL[lab, vertsOf[lab][[i]]], pv = ptYL[lab, vertsOf[lab][[i + 1]]], pw = ptYL[lab, vertsOf[lab][[i + 2]]]},
   (pw[[1]] - pv[[1]]) (pv[[2]] - pp0[[2]]) - (pw[[2]] - pv[[2]]) (pv[[1]] - pp0[[1]])];
crossTwo = Select[b1Two, #["class"] === "crossing" &];
crossC1 = cross1[#["key"][[2]], #["key"][[3]], #["key"][[6]]] & /@ crossTwo;
check["S5 the 670 crossing pairs: the exact leading coefficient C1 = (y_O - y_A)(L_B - L_A) - (L_O - L_A)(y_B - y_A) (link's y, C1 levels) is nonzero, its sign is the expected sign of both implementations, and c3-two's leading form is pi C1 exactly",
  Length[crossTwo] == 670 && AllTrue[crossC1, # != 0 &] && AllTrue[Range[670], Sign[crossC1[[#]]] == crossTwo[[#]]["expectedSign"] &] &&
   AllTrue[Range[670], Simplify[ToExpression[crossTwo[[#]]["leadingForm"]] - Global`pp crossC1[[#]]] === 0 &]];
info["smallest |C1| over the 670 crossings: ", Min[Abs[crossC1]], " (no crossing of order 1/t, none degenerate to all orders)"];
check["S5 c3-one's own leading data agree: lead C1 = this C1 for the 670 crossing pairs",
  AllTrue[Range[670], Function[i, Module[{ld = leadOne[oneByCK[{keyTwo[crossTwo[[i]]], "c"}]["id"]]}, AssociationQ[ld] && ld["C1"] === crossC1[[i]]]]]];
sameTwo = Select[b1Two, MemberQ[{"same-level@A", "same-level@B"}, #["class"]] && ! MatchQ[#["key"][[5]], {"far", _}] &];
sameC1 = cross1[#["key"][[2]], #["key"][[3]], #["key"][[6]]] & /@ sameTwo;
check["S5 the same-level pairs off the last edges (" <> ToString[Length[sameTwo]] <> "): C1 != 0, sign = expected sign, c3-two's leading form = pi C1",
  AllTrue[sameC1, # != 0 &] && AllTrue[Range[Length[sameTwo]], Sign[sameC1[[#]]] == sameTwo[[#]]["expectedSign"] &&
      Simplify[ToExpression[sameTwo[[#]]["leadingForm"]] - Global`pp sameC1[[#]]] === 0 &]];
turnT1 = turn1[#["key"][[2]], #["key"][[3]]] & /@ b2Two;
check["S5 the 62 turns: T1 = (y_W - y_V)(L_V - L_P) - (L_W - L_V)(y_V - y_P) (far end: y = k0, level 122) is nonzero, sign T1 = the canonical side = the expected sign of both, c3-two's leading form = pi T1",
  AllTrue[turnT1, # != 0 &] && AllTrue[Range[62], Sign[turnT1[[#]]] == b2Two[[#]]["expectedSign"] &&
      b2Two[[#]]["expectedSign"] === stringOf[b2Two[[#]]["key"][[2]]]["canon"][[b2Two[[#]]["key"][[3]], 2]] &&
      Simplify[ToExpression[b2Two[[#]]["leadingForm"]] - Global`pp turnT1[[#]]] === 0 &]];
info["smallest |T1| over the 62 turns: ", Min[Abs[turnT1]], " (no bounded turn)"];

(* ================================================================================================ *)
section["CONTROLS (each must be detected)"];
control["K1 a wrong listed sha256 (one file of c3-two) is detected by the hash comparison",
  Module[{sums = readSums[e7c3 <> "/c3-two/SHA256SUMS.txt"], k1},
   k1 = First[Keys[sums]]; sums[k1] = StringJoin[Table["0", 64]];
   Select[Keys[sums], sha[e7c3 <> "/c3-two/" <> #] =!= sums[#] &] === {k1}]];
control["K2 one (B1) pair removed from c3-two's list: the set comparison fails", ! setEq[kB1One, Delete[kB1Two, 777]]];
control["K2b a (B1) pair listed twice: the set comparison fails", ! setEq[kB1One, Append[Delete[kB1Two, 777], kB1Two[[778]]]]];
control["K3 one expected sign of c3-two flipped (a crossing): exactly one disagreement is found",
  Module[{sg2 = sgnTwo, kk = SelectFirst[common, StringStartsQ[twoByCK[#]["class"], "crossing"] &]}, sg2[kk] = -sg2[kk];
   Length[Select[common, sgnOne[#] =!= sg2[#] &]] == 1]];
control["K3b one plateau c-side of c3-two flipped: the plateau comparison fails",
  Module[{cs2 = cSignTwo}, cs2[const57[[5, 1]]] = -cs2[const57[[5, 1]]]; ! AllTrue[const57, cs2[#[[1]]] === schedOne[#][[1, 3]] &]]];
control["K4 c3-one: a middle piece removed from a segment is detected by the tiling test",
  Module[{c = SelectFirst[cert20["conditions"], Length[#["segments"][[1]]["pieces"]] >= 3 &], c2},
   c2 = c; c2["segments"] = ReplacePart[c["segments"], {1, "pieces"} -> Delete[c["segments"][[1]]["pieces"], 2]]; condCovered[c, 20] && ! condCovered[c2, 20]]];
control["K4b c3-one: a piece with a negative lower bound is detected",
  Module[{c = cert20["conditions"][[100]], c2}, c2 = c; c2["segments"] = ReplacePart[c["segments"], {1, "pieces", 3, 4} -> -1/1000];
   condCovered[c, 20] && ! condCovered[c2, 20]]];
control["K4c c3-one: a failed tail is detected",
  Module[{c = cert20["conditions"][[200]], c2}, c2 = c; c2["segments"] = ReplacePart[c["segments"], {1, "tail", "ok"} -> False];
   condCovered[c, 20] && ! condCovered[c2, 20]]];
control["K5 c3-two: a condition not certified on all pieces (flag False) is detected",
  Module[{tr = t12}, tr["conditions"] = ReplacePart[t12["conditions"], {300, "allPiecesAndTailCertified"} -> False]; ! twoRunOK[tr]]];
control["K5b c3-two: a condition certified through another relation than its own is detected",
  Module[{tr = t20, i = First[FirstPosition[t20["conditions"][[All, "relation"]], "fb"]]},
   tr["conditions"] = ReplacePart[t20["conditions"], {i, "relationsUsed"} -> {"c"}]; ! twoRunOK[tr]]];
control["K6 the link's N with N_2'' + 1: the N comparison with c3-one and c3-two fails",
  Module[{nn = Nlink}, nn[[6]] += 1; nn =!= one["hypotheses"]["NHyp"] && nn =!= (trk /. t12["hypN"])]];
control["K6b y from the C1 file with N_1' - 1 differs from the link's y",
  Module[{nn = link["N"]}, nn["1'"] -= 1; ! AllTrue[trk, yC1[#, nn] === link["y"][#] &]]];
control["K7 the corner map with 3 <-> 3' exchanged is refused",
  Module[{cm = link["cornerOfTrackerLabel"], tmp}, tmp = cm["3"]; cm["3"] = cm["3'"]; cm["3'"] = tmp; ! AllTrue[trk, cm[#] === c1["cornerOfLabel"][#] &]]];
control["K8 one F0 of c3-one perturbed by 1e-6: the leading-form comparison finds exactly that condition",
  Module[{f0 = F0One, id0 = oneByCK[common[[1000]]]["id"]}, f0[id0] = f0[id0] + 10^-6; lfCompare[D0, f0] === {common[[1000]]}]];
control["K8b D_b(0) computed with E6's branch r = e^{i pi/8} s: the leading forms of the degenerate conditions no longer agree",
  Module[{dz = D0}, dz[[2]] = -2 Exp[I Pi/8]; dz[[4]] = 2 Exp[I Pi/8]; Length[lfCompare[dz, F0One]] >= 60]];
control["K9 the exact crossing coefficients with y_2'' + 2 (the lift N_2'' + 1) contradict the expected signs of some crossings",
  Module[{yv = link["y"], bad}, Block[{yy}, yy[{lab_String, nn_Integer}] := (If[lab === "2''", yv[lab] + 2, yv[lab]] + 2 nn);
     bad = Count[Range[670], i_ /; Sign[cross1[crossTwo[[i]]["key"][[2]], crossTwo[[i]]["key"][[3]], crossTwo[[i]]["key"][[6]]]] != crossTwo[[i]]["expectedSign"]]];
   info["K9: ", bad, " crossing signs contradicted"]; bad > 0]];
control["K10 a final log with an added FAIL line is refused by the log test",
  ! logOK[StringReplace[logText["c3-two/logs/st2-b.log"], "ALL CHECKS PASSED" -> "FAIL  inserted\nALL CHECKS PASSED"], "checks: 10 passed, 0 failed;  controls: 3 of 3 detected"]];

finish[];
