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
(* ident-a.wls -- agent w5-ident (E7 large radius, workflow 5, task D6), 8 Oct 2026.
   The finite facts behind the E7 analogue of lem:E6Iident (peeling, identification, continuation), checked in exact arithmetic,
   and the audit of the final logs of the chain (LR7, R_E7, CERT, LR7C1, LR7C23, LR7D4, workflow 5).
     A0  inputs and their sha256;
     A1  audit of the final logs (each must end with ALL CHECKS PASSED, no line starting with FAIL); development logs rejected (controls);
     A2  the eight columns: levels, phases, leading terms along the path, the level gaps (peeling, part (a));
     A3  the exceptional set P_J, the strips (located bound, splitting, tails), Omega;
     A4  the rate c_S(a) of the located bound against 20 a (identification, part (b)), a* = 1/70;
     A5  R(q) M(h) = A^{-1}_pred(h) in all 64 entries, det R = 16 q^22, R^{-1} (conclusion, part (c));
     A6  the algebraic identities of the proof of (b) and (c).
   Nothing is written. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "ident-lib.wl"}]];
Print["ident-a.wls  ", DateString[]];

(* ======================================================================================================================== *)
section["A0  inputs (read only) and their sha256"];
inputs = {
   {"d12.m (LR7D4/d12: D1, D2, R, M, A^{-1}_pred)", idRoute <> "/lr7d4/d12/data/d12.m", "cbfc89bc73a55060bdacdb70486ca9b4075e47207a532704109ddd17a2266cb8"},
   {"e7-JZ-leading.m (LR7/p3: J^Z, leading terms)", idRoute <> "/lr7/p3/e7-JZ-leading.m", "8d0a40f957a2c24fd851a4c3bb048716f50e559ef2c983672c48f85d3de9133a"},
   {"e7-corners.m (LR7/a1: corner table)", idRoute <> "/lr7/a1/e7-corners.m", "4c84fc0166933627077cd60eb41695a8b90e55cb1c41f5c454186718e7281c58"},
   {"b-book-a.m (LR7/b: bookkeeping, table C7)", idRoute <> "/lr7/b/data/b-book-a.m", "ab22bfa95de2a6b44ef95f8a541ee229b02b96cca29bd84ecd0025ccec8ef9e9"},
   {"loc.m (w5-loc: rho_S, a*, c_S)", idE7D5 <> "/w5-loc/data/loc.m", "4dda062ab9f12df45933fd9bdeb2536f867c6ebdfe9bf7e8be70d4c67259892c"},
   {"rep.m (w5-rep: representatives)", idE7D5 <> "/w5-rep/data/rep.m", "4aca10762d84573fe440b9f8f81dfca461f406e53f5b4bd293955cb717cbcc66"},
   {"split.m (w5-split: the splitting)", idE7D5 <> "/w5-split/data/split.m", "5248b958b87c39ce13edd7a04988c46fd7ffe5e1897f5c493d7943444a443d82"},
   {"rest.m (w5-rest: Lemma REST)", idE7D5 <> "/w5-rest/data/rest.m", "eda052973a9bada2d8dcdfc04f1c00f57713b3d130e090d487dacd48568870ec"},
   {"tails.m (w5-rest: Lemma TAILS)", idE7D5 <> "/w5-rest/data/tails.m", "9ecea81291859ed7c4cd3281db19d7ab8338cb887025d9553db479e0860cc6c0"},
   {"band.m (w5-band: Lemma BAND)", idE7D5 <> "/w5-band/data/band.m", "175e41c7dbfb9da1c47aea132c1377adf2e05f13e8d44fec29715b2a4b054d87"}};
Do[chk["A0: sha256 of " <> in[[1]] <> " = " <> StringTake[in[[3]], 8] <> "...", idHash[in[[2]]] === in[[3]]], {in, inputs}];
ctrl["A0: a wrong expected hash (last hex digit changed) is refused", idHash[inputs[[1, 2]]] =!= StringDrop[inputs[[1, 3]], -1] <> "9"];
d12 = Global`pkgGet[inputs[[1, 2]]]; jz = Global`pkgGet[inputs[[2, 2]]]; corners = Global`pkgGet[inputs[[3, 2]]]; loc = Global`pkgGet[inputs[[5, 2]]];

(* ======================================================================================================================== *)
section["A1  audit of the final logs of the chain"];
w5 = idE7D5;
finalLogs = {
   (* workflow 5 *)
   w5 <> "/w5-band/logs/band-a.log", w5 <> "/w5-band/logs/band-b.log", w5 <> "/w5-band/logs/band-c.log",
   w5 <> "/w5-rep/logs/rep-a.log", w5 <> "/w5-rep/logs/rep-b.log", w5 <> "/w5-rep/logs/rep-c.log", w5 <> "/w5-rep/logs/rep-table.log",
   w5 <> "/w5-rest/logs/w5r-a.log", w5 <> "/w5-rest/logs/w5r-b.log", w5 <> "/w5-rest/logs/w5r-c.log", w5 <> "/w5-rest/logs/w5r-d.log",
   w5 <> "/w5-rest/logs/w5r-e.log",
   w5 <> "/w5-split/logs/split-a.log", w5 <> "/w5-split/logs/split-b.log",
   w5 <> "/w5-loc/logs/loc-a.log", w5 <> "/w5-loc/logs/loc-b.log", w5 <> "/w5-loc/logs/loc-c.log",
   (* LR7D4 (workflow 4): D1, D2 and the assembly of D3 (d3asm-a audits the 23 final logs of the five D3 agents) *)
   idRoute <> "/lr7d4/d12/logs/d12-a-5.log", idRoute <> "/lr7d4/d12/logs/d12-b-1-n4.log", idRoute <> "/lr7d4/d12/logs/d12-c-3.log",
   idRoute <> "/lr7d4/d3-asm/logs/d3asm-a.log", idRoute <> "/lr7d4/d3-asm/logs/d3asm-b.log",
   (* LR7C23 (workflow 3): the link and stability; LR7C1 (workflow 2): the enclosures *)
   idRoute <> "/lr7c23/c2-link/logs/link-a.log", idRoute <> "/lr7c23/c3-asm/logs/asm-a.log", idRoute <> "/lr7c23/c3-asm/logs/asm-b.log",
   idRoute <> "/lr7c23/c3-asm/logs/asm-c.log",
   idRoute <> "/lr7c1/c1-asm/logs/asm-a.log", idRoute <> "/lr7c1/c1-asm/logs/asm-c.log",
   (* LR7 (workflow 1) *)
   idRoute <> "/lr7/p1/logs/p1-exact-a-2.log", idRoute <> "/lr7/p1/logs/p1-exact-b-5.log", idRoute <> "/lr7/p1/logs/p1-exact-c-2.log",
   idRoute <> "/lr7/p2/logs/e7k1x-build.log", idRoute <> "/lr7/p2/logs/e7k1x-charts-pred.log", idRoute <> "/lr7/p2/logs/e7k1x-charts-all.log",
   idRoute <> "/lr7/p2/logs/e7k1x-analyse.log", idRoute <> "/lr7/p2/logs/e7k2x-identity.log",
   idRoute <> "/lr7/p3/logs/e7-jz-a-4.log", idRoute <> "/lr7/p3/logs/e7-jz-b-6-n7.log", idRoute <> "/lr7/p3/logs/e7-jz-c-5.log",
   idRoute <> "/lr7/p3/logs/e7-jz-d-2-n450.log",
   idRoute <> "/lr7/a1/logs/e7lr-levi.log", idRoute <> "/lr7/a1/logs/e7lr-fibre.log", idRoute <> "/lr7/a1/logs/e7lr-charts.log",
   idRoute <> "/lr7/a1/logs/e7lr-corners-a.log", idRoute <> "/lr7/a1/logs/e7lr-corners-b.log",
   idRoute <> "/lr7/a2/logs/a2-sym.log", idRoute <> "/lr7/a2/logs/a2-quad-a3-set1.log", idRoute <> "/lr7/a2/logs/a2-quad-a3-set2.log",
   idRoute <> "/lr7/a2/logs/a2-quad-a3-set3.log", idRoute <> "/lr7/a2/logs/a2-quad-a12-set1.log", idRoute <> "/lr7/a2/logs/a2-quad-a12-set2.log",
   idRoute <> "/lr7/a2/logs/a2-gapn.log", idRoute <> "/lr7/a2/logs/a2-plateau.log", idRoute <> "/lr7/a2/logs/a2-out.log",
   idRoute <> "/lr7/b/logs/b-geom.log", idRoute <> "/lr7/b/logs/b-chart.log", idRoute <> "/lr7/b/logs/b-book-a.log",
   idRoute <> "/lr7/b/logs/b-book-b.log", idRoute <> "/lr7/b/logs/b-table.log", idRoute <> "/lr7/b/logs/b-skel.log",
   idRoute <> "/lr7/v/logs/v-levi.log", idRoute <> "/lr7/v/logs/v-a3.log", idRoute <> "/lr7/v/logs/v-book.log", idRoute <> "/lr7/v/logs/v-flipcheck.log",
   idRoute <> "/lr7/v/logs/v-thim-run-t8-A.log", idRoute <> "/lr7/v/logs/v-thim-run-t8-B.log", idRoute <> "/lr7/v/logs/v-thim-run-t10-A.log",
   idRoute <> "/lr7/v/logs/v-thim-run-t10-B.log", idRoute <> "/lr7/v/logs/v-thim-run-t12-A.log", idRoute <> "/lr7/v/logs/v-thim-run-t12-B.log",
   idRoute <> "/lr7/v/logs/v-thim-val-refine-t10-j1.log",
   (* R_E7: Pi = R(q) T on (0, 6] *)
   idRoute <> "/rE7/logs/e7-orb.log", idRoute <> "/rE7/logs/e7-sheet-3.log", idRoute <> "/rE7/logs/e7-basis.log", idRoute <> "/rE7/logs/e7-R.log"};
badLogs = Select[finalLogs, ! idLogOK[#] &];
Do[Print["    ", If[idLogOK[f], "ok   ", "BAD  "], StringReplace[f, {idRoute -> "ROUTE", idE7D5 -> "E7D5"}], "   ", idLogSummary[f]], {f, finalLogs}];
chk["A1: all " <> ToString[Length[finalLogs]] <> " final logs of the chain end with ALL CHECKS PASSED and have no line starting with FAIL" <>
   If[badLogs === {}, "", "  (bad: " <> ToString[badLogs] <> ")"], badLogs === {}];
verdict = Global`pkgImport[idProj <> "/cluster/e7-track-final/results/VERDICT.txt", "Text"];
chk["A1: the certified tracker run (CERT = cluster/e7-track-final) has VERDICT: CERTIFIED (0, 6]", StringStartsQ[verdict, "VERDICT: CERTIFIED (0, 6]"]];
devLogs = {w5 <> "/w5-split/logs/split-a-run1.log", idRoute <> "/lr7d4/d12/logs/d12-a-1.log", idRoute <> "/rE7/logs/e7-sheet.log",
   w5 <> "/w5-loc/logs/loc-b-run1-FAIL-c2-exponent-sign.log"};
Do[ctrl["A1: the development log " <> FileNameTake[f] <> " (a failed check, documented) is rejected by the same audit", Global`pkgFileExistsQ[f] && ! idLogOK[f]], {f, devLogs}];
ctrl["A1: LR7/v v-compare.log (3 failed numerical criteria, documented in LR7/v; NOT an input) is rejected by the same audit",
  ! idLogOK[idRoute <> "/lr7/v/logs/v-compare.log"]];

(* ======================================================================================================================== *)
section["A2  the eight columns (LR7/p3, d12.m): levels, phases, leading terms, gaps"];
cols = d12["columnOrder"];
Ls = d12["levels"]; phs = d12["phasesOverPi"];
chk["A2: column order (E2&E1, p1, E4&E5, E5&E6, p6, p7, 1_C, omega_C) in d12.m and e7-JZ-leading.m",
  cols === {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7", "1_C", "omega_C"} && jz["columnOrder"] === cols];
chk["A2: levels (103, 105, 104, 110, 122, 107, 102, 102) and phases/pi (-137/24, -47/8, -137/24, -47/8, -6, -17/3, -67/12, -67/12), the same in d12.m and e7-JZ-leading.m",
  Ls === {103, 105, 104, 110, 122, 107, 102, 102} && phs === {-137/24, -47/8, -137/24, -47/8, -6, -17/3, -67/12, -67/12} &&
   jz["levels"] === Ls && jz["phasesOverPi"] === phs];
cornerLevel[nm_] := corners["corners"][nm]["level"];
chk["A2: the point levels equal the corner levels of e7-corners.m (LR7/a1), and the level of C is 102",
  Quiet[Check[Table[cornerLevel[cols[[i]]], {i, 6}] === Ls[[1 ;; 6]], False]] || (Print["    (corner table keys: ", Keys[corners["corners"]], ")"]; False)];
chk["A2: the six point levels are pairwise distinct integers > 102; the two columns of C share the level 102",
  DuplicateFreeQ[Ls[[1 ;; 6]]] && AllTrue[Ls[[1 ;; 6]], IntegerQ[#] && # > 102 &] && Ls[[7]] == Ls[[8]] == 102];
chk["A2: the largest level gap to C is 20, attained only at p6 (column 5)", Max[Ls - 102] == 20 && Flatten[Position[Ls - 102, 20]] === {5}];
(* the peeling: for every possible least level L* of a column with D_c != 0 *)
peelOK = Table[Module[{atL = Flatten[Position[Ls, Lst]], above = Select[Ls, # > Lst &]},
    If[Lst > 102, Length[atL] == 1 && AllTrue[above, # - Lst >= 1 &] && 122 - Lst >= 0, atL === {7, 8} && AllTrue[above, # - 102 >= 1 &]]], {Lst, Union[Ls]}];
chk["A2: for every candidate least level L*: L* > 102 has exactly one column, L* = 102 exactly the two columns of C; every other column lies >= 1 level higher; 122 - L* >= 0",
  AllTrue[peelOK, TrueQ]];
ctrl["A2: with E4&E5 moved to level 105 (a fictitious coincidence with p1) the uniqueness at L* = 105 fails",
  Module[{Lf = ReplacePart[Ls, 3 -> 105]}, Length[Flatten[Position[Lf, 105]]] != 1]];
(* leading terms along the path: J_c = (2/h) e^{h (L_c t + i pi phi_c)} (c != omega), J_omega = -(t - i pi/6) e^{h (102 t + i pi phi_C)} *)
Jpath = d12["leadingTermsPath"];
Jexp = Join[Table[(2/hh) Exp[hh (Ls[[c]] tt + I Pi phs[[c]])], {c, 7}], {-(tt - I Pi/6) Exp[hh (102 tt + I Pi (-67/12))]}];
chk["A2: the stored leading terms along the path are J_c = z kappa_c^h = (2/h) e^{h (L_c t + i phi_c)} and J_omega = -(t - i pi/6) kappa_C^h (symbolic)",
  AllTrue[Range[8], Simplify[Jpath[[#]] - Jexp[[#]]] === 0 &]];
chk["A2: the same leading terms in e7-JZ-leading.m (leadingTermPath of all eight columns)",
  AllTrue[Range[8], Simplify[jz["columns"][[#]]["leadingTermPath"] - Jexp[[#]]] === 0 &]];
kapC = Exp[hh (102 tt + I Pi (-67/12))];
chk["A2: J_omega/kappa_C^h = -(t - i pi/6) and J_{1_C}/kappa_C^h = 2/h = z exactly",
  Simplify[Jexp[[8]]/kapC + (tt - I Pi/6)] === 0 && Simplify[Jexp[[7]]/kapC - 2/hh] === 0];
(* |J_p6/kappa_C^h| = |z| e^{(5 pi/12) Im h} e^{-20 a t}, h = -a + i b *)
ratio = Simplify[(Jexp[[5]]/kapC)/(2/hh)];
chk["A2: J_p6/kappa_C^h = z e^{h (20 t - 5 pi i/12)} (phi_p6 - phi_C = -5 pi/12), hence |J_p6/kappa_C^h| = |z| e^{(5 pi/12) Im h} e^{-20 a t} (|e^w| = e^{Re w}, h = -a + i b)",
  Simplify[ratio - Exp[hh (20 tt - 5 I Pi/12)]] === 0 &&
   Simplify[ComplexExpand[Re[(-aa + I bb) (20 tt - 5 I Pi/12)]] - (-20 aa tt + 5 Pi bb/12)] === 0];
ctrl["A2: the phase difference -5 pi/12 is essential: with phi_p6 = -71/12 pi the ratio is not z e^{h (20 t - 5 pi i/12)}",
  Simplify[(2/hh) Exp[hh (122 tt + I Pi (-71/12))]/kapC/(2/hh) - Exp[hh (20 tt - 5 I Pi/12)]] =!= 0];
(* for the least level Ls0 > 102 with column cs: J_c/J_cs = e^{h ((L_c - Ls0) t + i pi (phi_c - phi_cs))} for c, cs point columns or 1_C,
   of modulus e^{-a (L_c - Ls0) t} e^{-pi (phi_c - phi_cs) b} *)
chk["A2: for two columns c, cs other than omega_C, J_c/J_cs = e^{h ((L_c - L_cs) t + i pi (phi_c - phi_cs))} (all 49 ordered pairs, symbolic)",
  AllTrue[Flatten[Table[Simplify[Jexp[[c]]/Jexp[[cs]] - Exp[hh ((Ls[[c]] - Ls[[cs]]) tt + I Pi (phs[[c]] - phs[[cs]]))]] === 0, {c, 7}, {cs, 7}]], TrueQ]];

(* ======================================================================================================================== *)
section["A3  P_J, the strips, Omega"];
pjNeg = d12["PJnegativeWindow"];
chk["A3: the stored window P_J n [-6, 0) is (1/2 Z u 1/3 Z) n [-6, 0) (recomputed), all real rationals",
  Sort[pjNeg] === Sort[Union[Table[-k/2, {k, 1, 12}], Table[-k/3, {k, 1, 18}]]] && AllTrue[pjNeg, Element[#, Rationals] &]];
chk["A3: max(P_J n {Re h < 0}) = -1/3 (P_J subset (1/6) Z, so the window decides it); min |h| over P_J = 1/3", Max[pjNeg] == -1/3];
aStar = loc["aStar"];
chk["A3: a* = 1/70 (loc.m), and the identification strip E = {-1/70 < Re h < 0} lies in Omega (-1/3 < -1/70: no point of P_J)",
  aStar === 1/70 && -1/3 < -aStar];
chk["A3: the strips are nested: located bound (-1/70, 0) in the peeling strip (-1/20, 0) in the splitting strip (-1/3, 0) in the tail strip (-1/3, 1/4) of Lemma TAILS",
  -1/3 <= -1/20 <= -aStar && 1/4 > 0];
ctrl["A3: a fictitious resonance at h = -1/100 would lie in the strip E (so A3 is not vacuous)", -aStar < -1/100 < 0];

(* ======================================================================================================================== *)
section["A4  the located-bound rate c_S(a) against 20 a (w5-loc, loc.m)"];
cand = loc["candidates"];        (* {L, rho_S(L), kind} at the break points of rho_S, S = S_opt *)
linesC = loc["cS"]["lines"];     (* {rho, L - 102}: c_S(a) = min over lines of rho + a (L - 102) *)
chk["A4: the stored lines of c_S are the candidates {rho_S(L), L - 102} (15 break points incl. 102, the five splits, 113, 116, 122)",
  Sort[linesC] === Sort[{#[[2]], #[[1]] - 102} & /@ cand] && Length[cand] == 15];
cS[a_] := Min[#[[1]] + a #[[2]] & /@ linesC];
chk["A4: a* = min over the candidates with L < 122 of rho_S(L)/(122 - L) = 1/70, attained only at L = 209/2",
  Min[(#[[2]]/(122 - #[[1]])) & /@ Select[cand, #[[1]] < 122 &]] == 1/70 &&
   Select[cand, #[[1]] < 122 && #[[2]]/(122 - #[[1]]) == 1/70 &][[All, 1]] === {209/2}];
(* c_S(a) - 20 a = min_i (r_i + (g_i - 20) a): each line is positive on [0, 1/70) iff r_i > 0 and r_i + (g_i - 20)/70 >= 0 *)
chk["A4: c_S(a) > 20 a for every a in [0, 1/70): every line r + (g - 20) a has r > 0 and r + (g - 20)/70 >= 0 (linear in a)",
  AllTrue[linesC, (#[[1]] > 0 && #[[1]] + (#[[2]] - 20)/70 >= 0) &]];
chk["A4: min(c_S(a), 1) > 20 a on [0, 1/70) (1 - 20 a > 0 for a < 1/20), i.e. the peeling condition of (b) holds on all of E", 1 - 20/70 > 0];
chk["A4: c_S(a) = 1/4 + 5 a/2 on [0, 1/10] (the stored PL form), c_S(1/70) = 2/7 = 20/70, c_S(0) = 1/4",
  AllTrue[Range[0, 100]/1000, cS[#] == 1/4 + 5 #/2 &] && cS[1/70] == 2/7 && cS[0] == 1/4];
ctrl["A4: at a = 1/70 the strict inequality c_S(a) > 20 a fails (equality: a* is sharp for this bound)", ! (cS[1/70] > 20/70)];
ctrl["A4: at a = 1/20 the peeling condition min(c, 1) > 20 a fails", ! (Min[cS[1/20], 1] > 20/20)];

(* ======================================================================================================================== *)
section["A5  R(q) M(h) = A^{-1}_pred(h) (64 entries), det R, R^{-1}"];
RR = d12["R"]; MM = d12["M"]; AP = d12["AinvPred"]; Ri = d12["Rinv"];
(* the transcendental factors as independent symbols: Gamma(c h) and the harmonic number; zz = z, q, Pi kept as symbols *)
tsub = {Gamma[c_ hh] :> gG[c], Gamma[hh] :> gG[1], HarmonicNumber[-1 - hh] :> hH};
diffRM = Expand[Together[(RR . MM - AP) /. tsub]];
chk["A5: R . M - A^{-1}_pred = 0 identically in all 64 entries, with Gamma(c h), H_{-1-h}, z, q, pi as independent symbols",
  Dimensions[RR] == {8, 8} && Dimensions[MM] == {8, 8} && Dimensions[AP] == {8, 8} && AllTrue[Flatten[diffRM], # === 0 &]];
chk["A5: the entries of M and A^{-1}_pred are not trivially zero (64 nonzero entries of A^{-1}_pred after the substitution)",
  Count[Flatten[Expand[AP /. tsub]], 0] == 0];
chk["A5: det R = 16 q^22 (exact; R is entire in h and invertible for every h)", Expand[Det[RR] - 16 q^22] === 0 && Expand[d12["detR"] - 16 q^22] === 0];
chk["A5: R . R^{-1} = 1 with R^{-1} the stored Laurent-polynomial matrix (entire in h)", Expand[Together[RR . Ri]] === IdentityMatrix[8]];
ctrl["A5: M with one entry changed (row 1', column p6 multiplied by q) violates R . M = A^{-1}_pred",
  Module[{Mf = MapAt[q # &, MM, {2, 5}]}, AnyTrue[Flatten[Expand[Together[(RR . Mf - AP) /. tsub]]], # =!= 0 &]]];
ctrl["A5: two rows of R exchanged violate R . M = A^{-1}_pred", AnyTrue[Flatten[Expand[Together[(RR[[{2, 1, 3, 4, 5, 6, 7, 8}]] . MM - AP) /. tsub]]], # =!= 0 &]];

(* ======================================================================================================================== *)
section["A6  the algebra of the proof of (b) and (c)"];
(* (b): with T = N . JZ (D2 (d)) and Rem = T - M . J: (N - M) . J = Rem - N . (JZ - J), for symbolic vectors *)
nS = Array[nn, 8]; mS = Array[mm, 8]; jS = Array[jj, 8]; jzS = Array[jjz, 8];
Tdef = nS . jzS; RemDef = Tdef - mS . jS;
chk["A6: (N - M) . J = Rem - N . (J^Z - J) identically (T = N . J^Z, Rem = T - M . J)", Expand[(nS - mS) . jS - (RemDef - nS . (jzS - jS))] === 0];
(* (c): A^{-1} = R N (D2 (d)) and N = M give A^{-1} = R M = A^{-1}_pred; and Pi = A^{-1} J^Z = R M J^Z *)
chk["A6: with N = M: A^{-1} = R . N = R . M = A^{-1}_pred and Pi = R . M . J^Z = A^{-1}_pred . J^Z (exact, from A5)",
  AllTrue[Flatten[Expand[Together[(RR . MM - AP) /. tsub]]], # === 0 &]];
(* the exponent bookkeeping of (b): |sum_c D_c J_c|/|J_p6| <= K t^{max(m,1)} e^{-(min(c,1) - 20 a) t} -> 0 iff min(c, 1) > 20 a;
   min(c_S(a), 1) - 20 a = min(min_i (r_i + (g_i - 20) a), 1 - 20 a) is a minimum of linear functions of a (concave), positive on [0, 1/70)
   by A4 (each piece is positive at a = 0 and >= 0 at a = 1/70), and 0 at a = 1/70 *)
chk["A6: the exponent min(c_S(a), 1) - 20 a: every linear piece (the 15 lines and 1 - 20 a) is > 0 at a = 0 and >= 0 at a = 1/70, so the exponent is > 0 on [0, 1/70)",
  AllTrue[Append[linesC, {1, 0}], (#[[1]] > 0 && #[[1]] + (#[[2]] - 20)/70 >= 0) &] && Min[cS[1/70], 1] - 20/70 == 0];

summaryExit[];
