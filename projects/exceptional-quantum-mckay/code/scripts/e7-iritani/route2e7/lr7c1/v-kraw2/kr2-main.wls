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
(* kr2-main.wls -- agent v-kraw2 (E7 large radius, stage C1, workflow 2), 7 Oct 2026.
   INDEPENDENT CERTIFIED CONFIRMATION, PART 2: CONTAINMENT.
   For each tested time t in {5, 11/2, 6, 7, 8, 10, 12, 15, 20} (all >= t0 = 5) and each label b, certify that the Krawczyk square
   X_b(t) of part 1 (v-kraw/data/kraw-squares.m: it contains exactly one root of D(.; t), simple, l = principal log) lies in
        ell1_b(t) + 2 pi i N + closed disc(0, E_b(t))
   for an integer N, with ell1_b and E_b of the assembly c1-asm/data/e7-enclosures-t5.m.  Then exp(X_b(t)) lies in
   D_b(t) = exp(ell1_b(t) + closed disc(0, E_b(t))).  Exact rational interval arithmetic only (kr2-lib.wl, written for this check).
   Sections: A inputs; B conventions and ell1 against LR7/a1 (exact); C containment (certified); D controls (must fail);
             I information (not pass/fail); S numerical sanity (NOT part of the proof); O output data/kr2-containment.m.
   Run: bash "[PROJECT]/work/e6i/run-wl-par.sh" 540 kr2-main.wls > logs/kr2-main.log 2>&1 *)

here = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{here, "kr2-lib.wl"}]];
proj = Global`pkgVProj;
inDir = FileNameJoin[{here, "in"}];
outFile = FileNameJoin[{here, "data", "kr2-containment.m"}];
clock0 = AbsoluteTime[];
Print["kr2-main.wls (agent v-kraw2: containment of the part-1 Krawczyk squares in the C1 enclosures)  ", DateString[]];
Print["folder ", here, ";  rounding grid 2^-", kbits, ";  series truncation <= 2^-", kbits + 20];

nPass = 0; nFail = 0; nCtrl = 0; nCtrlOK = 0; failList = {};
chk[name_, cond_] := If[TrueQ[cond], nPass++; Print["PASS  ", name], nFail++; AppendTo[failList, name]; Print["FAIL  ", name]];
ctrl[name_, detected_] := (nCtrl++;
   If[TrueQ[detected], nCtrlOK++; Print["CONTROL detected:  ", name],
    nFail++; AppendTo[failList, "control: " <> name]; Print["FAIL  CONTROL NOT DETECTED:  ", name]]);
info[x__] := Print["      ", x];
section[x_] := Print["\n==== ", x];
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
sf[x_, d_ : 6] := Module[{y = N[Abs[x], d + 12], ex, m},
   If[y == 0, "0", ex = Floor[Log10[y]]; m = y/10^ex;
    StringJoin[If[TrueQ[x < 0], "-", ""], ToString[NumberForm[m, {d, d - 1}]], "e", ToString[ex]]]];
sfix[x_, d_] := If[TrueQ[Abs[N[x]] >= 10^-3], ToString[NumberForm[N[x, d + 12], {d + 3, d}]], sf[x, 4]];
evalEll[expr_] := Catch[evC[expr], kr2fail, Function[{val, tag}, Print["      EVALUATION REFUSED: ", Short[val, 4]]; $Failed]];

(* ======================================================================================================================== *)
section["A  inputs: frozen copies in in/ (sha256 pinned to the producing agents' own lists), LR7/a1 read in place"];
pinned = {
   {"kraw-squares.m", "73992602cbe75e902e292b5c9a3dbfd84246e7cf303a5e0f27d6ae537461fa1a", "v-kraw REPORT section 4"},
   {"e7-enclosures-t5.m", "01c527bfe2397009895f5593d39b5d623cc3a46b4a8d9687e8ac59b7d9237c6e", "c1-asm SHA256SUMS.txt"},
   {"e7-enclosures-compact-t5.m", "6d114e9a2de2de3c1301f14b0fba6ee7fac721dd0ea1306e86fd8f38e39855f1", "c1-asm SHA256SUMS.txt"},
   {"corner/enc-Cminus.m", "4b22d5d691c22bc4af7083df475cf1453e439128281f11a4512737ed1dc45ad9", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-Cplus.m", "1876eeed9a3246c2124c7792a5b6b24e0717a59c3718e15e16f5d8e365f7c355", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-E2E1.m", "9d8c06267700e4d124883d7692fed97a2b008f1f27f032cb2eda7d30f8838f00", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-p1.m", "958fd0e24a7220fee2f0447e5bbedd04a524c645e1b8a45ba941d70fdeef125f", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-E4E5.m", "f060d07820ad8afeaa28a5cd40ece57882880de1eba427fdf686b9df8c77b5d4", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-E5E6.m", "060586839117b1183868d150cbb707c01b67b0ad38f3771aa1231c3f21d4fabd", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-p6.m", "44618927338508575cd0d5757e204887fdf1209ed283cd0d0e78c0fe646b0c6a", "c1-asm final/SHA256-final.txt"},
   {"corner/enc-p7.m", "5430b413f1496362804552b4ac0225303d28702650eba553a00f608c80aa5ff6", "c1-asm final/SHA256-final.txt"}};
Do[chk["in/" <> pp[[1]] <> " has the pinned sha256 " <> StringTake[pp[[2]], 16] <> "... (" <> pp[[3]] <> ")",
   sha[FileNameJoin[{inDir, pp[[1]]}]] === pp[[2]]], {pp, pinned}];
lr7File = proj <> "/work/route2e7/lr7/a1/e7-corners.m";
lr7LibFile = proj <> "/work/route2e7/lr7/a1/e7lr-lib.wl";
lr7CLibFile = proj <> "/work/route2e7/lr7/a1/e7lr-corner-lib.wl";
gdFile = proj <> "/scripts/data/e7/e7-group-data.m";
chk["PROJECT/work/route2e7/lr7/a1/e7-corners.m (the corner table) has the sha256 4c84fc0166933627... pinned by v-kraw",
  sha[lr7File] === "4c84fc0166933627077cd60eb41695a8b90e55cb1c41f5c454186718e7281c58"];
info["sha256 (recorded): e7lr-lib.wl ", sha[lr7LibFile], "; e7lr-corner-lib.wl ", sha[lr7CLibFile], "; scripts/data/e7/e7-group-data.m ", sha[gdFile]];
sq = Global`pkgGet[FileNameJoin[{inDir, "kraw-squares.m"}]];
asm = Global`pkgGet[FileNameJoin[{inDir, "e7-enclosures-t5.m"}]];
cmp = Global`pkgGet[FileNameJoin[{inDir, "e7-enclosures-compact-t5.m"}]];
lr7 = Global`pkgGet[lr7File];
gd = Global`pkgGet[gdFile];
lr7c = lr7["corners"];
cornerFileOf = <|"C-" -> "enc-Cminus.m", "C+" -> "enc-Cplus.m", "E2&E1" -> "enc-E2E1.m", "p1" -> "enc-p1.m",
   "E4&E5" -> "enc-E4E5.m", "E5&E6" -> "enc-E5E6.m", "p6" -> "enc-p6.m", "p7" -> "enc-p7.m"|>;
cf = Association[Table[cn -> Global`pkgGet[FileNameJoin[{inDir, "corner", cornerFileOf[cn]}]], {cn, Keys[cornerFileOf]}]];
labels = asm["labels"]; cornerOf = asm["cornerOfLabel"]; times = sq["times"]; t0 = asm["t0"]; s0 = asm["s0"];
chk["the assembly: t0 = 5, s0 = 41043/500000, labels {4, 1, 3, 2, 3', 2', 1', 2''}, eight bounds entries",
  t0 === 5 && s0 === 41043/500000 && labels === {"4", "1", "3", "2", "3'", "2'", "1'", "2''"} && Sort[Keys[asm["bounds"]]] === Sort[labels]];
chk["the tested times of part 1 are {5, 11/2, 6, 7, 8, 10, 12, 15, 20}: all >= t0 = 5", times === {5, 11/2, 6, 7, 8, 10, 12, 15, 20} && AllTrue[times, # >= t0 &]];
chk["certified: e^{-t/2} <= s0 at every tested t (upper end of the enclosure of e^{-t/2}), so the C1 bounds apply there",
  AllTrue[times, TrueQ[iHi[expRat[-#/2]] <= s0] &]];
chk["the squares file: corners = the eight corners of LR7/a1, and labelOf = LR7/a1's labels",
  Sort[sq["corners"]] === Sort[Keys[lr7c]] && AllTrue[Keys[lr7c], sq["labelOf"][#] === lr7c[#]["label"] &]];
sqOK = Flatten[Table[Module[{en = sq["squares"][tv][cn]},
     {en["corner"] === cn, en["label"] === lr7c[cn]["label"], en["level"] === lr7c[cn]["level"], en["krawczyk"] === True,
      AllTrue[Join[en["reL"], en["imL"]], exactRatQ], TrueQ[en["reL"][[1]] < en["reL"][[2]]], TrueQ[en["imL"][[1]] < en["imL"][[2]]],
      TrueQ[en["imL"][[1]] > -iLo[piIv]], TrueQ[en["imL"][[2]] < iLo[piIv]]}], {tv, times}, {cn, Keys[cornerFileOf]}]];
chk["the 72 squares: corner, label and level as in LR7/a1's table, Krawczyk flag True, exact rational ends with lo < hi, and -pi < Im < pi (certified with the pi enclosure: the stored root is the principal log)",
  Length[sqOK] == 72*9 && AllTrue[sqOK, TrueQ]];

(* ======================================================================================================================== *)
section["B  the ell1_b and the conventions of the assembly against LR7/a1 (exact symbolic checks)"];
chk["labels, cornerOfLabel, trackerOrder: assembly = compact file = LR7/a1",
  Sort[labels] === Sort[Keys[lr7["cornerOfLabel"]]] && asm["cornerOfLabel"] === lr7["cornerOfLabel"] && asm["trackerOrder"] === lr7["trackerOrder"] &&
   cmp["labels"] === labels && cmp["cornerOfLabel"] === lr7["cornerOfLabel"] && cmp["trackerOrder"] === lr7["trackerOrder"] &&
   AllTrue[Keys[lr7c], lr7["cornerOfLabel"][lr7c[#]["label"]] === # &]];
fieldPairs = {{"corner", "corner"}, {"label", "label"}, {"model", "model"}, {"varpi", "varpi"}, {"level", "level"},
   {"phaseOverPi", "phaseOverPi"}, {"lamstar", "lamStar"}, {"logLamStarCan", "logLamStarCan"}, {"c", "c"}, {"g", "g"},
   {"remainderLeading", "remainderLeading"}};
Do[With[{ab = asm["bounds"][lb], ee = lr7c[cornerOf[lb]]},
   chk["label " <> lb <> " (" <> cornerOf[lb] <> "): the assembly's corner, label, model, varpi, level, phaseOverPi, lamstar, logLamStarCan, c, g, remainderLeading are identical (===) to LR7/a1's; so are the compact file's level, phaseOverPi, logLamStarCan, c, g, remainderLeading",
    AllTrue[fieldPairs, ab[#[[1]]] === ee[#[[2]]] &] &&
     cmp["level"][lb] === ee["level"] && cmp["phaseOverPi"][lb] === ee["phaseOverPi"] && cmp["logLamStarCan"][lb] === ee["logLamStarCan"] &&
     cmp["c"][lb] === ee["c"] && cmp["g"][lb] === ee["g"] && cmp["remainderLeading"][lb] === ee["remainderLeading"]]], {lb, labels}];
Do[With[{ff = cf[cornerOf[lb]], ee = lr7c[cornerOf[lb]]},
   chk["label " <> lb <> ": the corner agent's file (frozen copy) has corner, label, t0 = 5, s0, gb, cb, lamstar, logLamStarCan, level and phase identical to LR7/a1's",
    ff["corner"] === cornerOf[lb] && ff["label"] === lb && ff["t0"] === 5 && ff["s0"] === s0 && ff["gb"] === ee["g"] && ff["cb"] === ee["c"] &&
     ff["lamstar"] === ee["lamStar"] && ff["logLamStarCan"] === ee["logLamStarCan"] && ff["level"] === ee["level"] &&
     If[KeyExistsQ[ff, "phaseOverPi"], ff["phaseOverPi"] === ee["phaseOverPi"], ff["phase"] === ee["phaseOverPi"] Pi]]], {lb, labels}];

marks = "marks" /. gd;
dd = {1, 1, 1, 2, 3, 4, 5};
libText = Global`pkgImport[lr7LibFile, "Text"]; clibText = Global`pkgImport[lr7CLibFile, "Text"];
lr7note = StringReplace[lr7["note"], Whitespace -> " "];
chk["LR7/a1's path convention, read from its scripts and its table: marks = (2,3,4,3,2,1,2) (scripts/data/e7/e7-group-data.m), dd = (1,1,1,2,3,4,5), x = xi + t dd with <alpha_k, xi> = -2 pi i marks_k/48, Q = e^{-x}, r = e^{-x_3/2}",
  marks === {2, 3, 4, 3, 2, 1, 2} && StringContainsQ[libText, "dd = {1, 1, 1, 2, 3, 4, 5}; nn = 48"] &&
   StringContainsQ[libText, "xiOf[g_] := -2 Pi I g[\"marks\"]/g[\"nn\"];"] && StringContainsQ[libText, "N[xiOf[g] + t g[\"dd\"]"] &&
   StringContainsQ[clibText, "Qs = Exp[-x]; r = Exp[-x[[3]]/2];"] &&
   StringContainsQ[lr7note, "<alpha_k, xi> = -2 pi i marks_k/48, marks = (2,3,4,3,2,1,2), dd = (1,1,1,2,3,4,5)"] &&
   StringContainsQ[lr7note, "r = e^{-x_3/2} = e^{pi i/12} e^{-t/2}"]];
xS = -2 Pi I marks/48 + tS dd;
(* run 1: rPathS = Exp[-xS[[3]]/2] kept the unexpanded exponent (i pi/6 - t)/2, so the structural === test below failed although
   it is the same function; the exponents are now expanded (the test itself is unchanged) *)
QpathS[k_Integer] := Exp[Expand[-xS[[k]]]];
rPathS = Exp[Expand[-xS[[3]]/2]];
chk["along the path (exact): Q_k = e^{-x_k} = e^{i pi marks_k/24 - dd_k t}, r = e^{-x_3/2} = e^{i pi/12 - t/2} (x_3 = t - i pi/6), r^2 = Q_3",
  AllTrue[Range[7], QpathS[#] === Exp[I Pi marks[[#]]/24 - dd[[#]] tS] &] && rPathS === Exp[I Pi/12 - tS/2] &&
   Expand[xS[[3]] - (tS - I Pi/6)] === 0 && Expand[rPathS^2 - QpathS[3]] === 0];
chk["the assembly's stated conventions are LR7/a1's: Q_k = e^{i pi marks_k/24} s^(2 dd_k), r = e^{-x_3/2} = e^{i pi/12} s (x_3 = t - i pi/6), principal Log, ell1 = L t + i pi phi + log lambda*_can + Log(1 + c)",
  With[{cv = StringReplace[#, Whitespace -> " "] & /@ asm["conventions"]},
   StringContainsQ[cv["Q"], "e^{i pi marks_k/24} s^(2 dd_k)"] && StringContainsQ[cv["r"], "r = e^{-x_3/2} = e^{i pi/12} s"] &&
    StringContainsQ[cv["r"], "x_3 = t - i pi/6"] && cv["Log"] === "principal" &&
    StringContainsQ[cv["ell1"], "ell1_b(t) = L_b t + i pi phaseOverPi_b + logLamStarCan_b + Log(1 + c_b(t))"] &&
    StringContainsQ[cv["path"], "marks = (2,3,4,3,2,1,2)"] && StringContainsQ[cv["path"], "dd_k = (1,1,1,2,3,4,5)"]]];
Do[With[{ee = lr7c[cn]},
   chk["LR7/a1 corner " <> cn <> ": <varpi, X(t)> = varpi . x = L t + i pi phi exactly, and exp(logLamStarCan) = lamStar; so exp(ell1) = kappa lambda* (1 + c), kappa = e^{<varpi, X>}",
    Expand[ee["varpi"] . xS - (ee["level"] tS + I Pi ee["phaseOverPi"])] === 0 && FullSimplify[Exp[ee["logLamStarCan"]] - ee["lamStar"]] === 0]],
  {cn, Keys[lr7c]}];
cPathCanon[lb_] := canonPoly[lr7c[cornerOf[lb]]["c"] /. {Qv[k_] :> QpathS[k], r -> rPathS}];
Do[chk["label " <> lb <> ": the assembly's and the compact file's cAlongPathS equal LR7/a1's c with Q_k, r along the path (exact, in Q(e^{i pi/24})[s], reduced mod Phi_48)",
   canonPoly[asm["bounds"][lb]["cAlongPathS"] /. s -> Exp[-tS/2]] === cPathCanon[lb] &&
    canonPoly[cmp["cAlongPathS"][lb] /. s -> Exp[-tS/2]] === cPathCanon[lb]], {lb, labels}];

(* ell1 built here from LR7/a1's table, and the stored forms *)
lr7BodyGen[lb_, cNew_, rr_, qf_] := With[{ee = lr7c[cornerOf[lb]]},
   ee["level"] tS + I Pi ee["phaseOverPi"] + (ee["logLamStarCan"] /. r -> rr) + Log[1 + (cNew /. {Qv[k_] :> qf[k], r -> rr})]];
lr7Body[lb_] := lr7BodyGen[lb, lr7c[cornerOf[lb]]["c"], rPathS, QpathS];
bodyWithC[lb_, cNew_] := lr7BodyGen[lb, cNew, rPathS, QpathS];
asmBody[lb_] := asm["bounds"][lb]["ell1"][tS];
cmpBody[lb_] := cmp["ell1"][lb][tS];
cfBody[lb_] := With[{f = cf[cornerOf[lb]]["ell1"]}, If[Head[f] === Function, f[tS], f /. Global`t -> tS]];
canonLR7 = Association[Table[lb -> Catch[canonEll1[lr7Body[lb]], kr2fail], {lb, labels}]];
canonOKQ[x_] := ! ListQ[x] && FreeQ[x, Log | E | canonZX | canonPoly] && ! FreeQ[x, LL] && ! FreeQ[x, tS];
Do[info["canonical ell1, label ", lb, " (zz = e^{i pi/24}, XX = e^{-t/2}, lg[p] = log p, LL[P] = Log P): ", InputForm[canonLR7[lb]]], {lb, labels}];
chk["the eight canonical forms of LR7/a1's ell1 were built (no refusal; each is A t + i pi B + sum e_p lg[p] + sum m LL[poly])", AllTrue[labels, canonOKQ[canonLR7[#]] &]];
Do[chk["label " <> lb <> ": the assembly's ell1 (the Function in e7-enclosures-t5.m) is EXACTLY L t + i pi phi + log lambda*_can + Log(1 + c(t)) of LR7/a1 (identical canonical form)",
   canonOKQ[canonLR7[lb]] && Catch[canonEll1[asmBody[lb]], kr2fail] === canonLR7[lb]], {lb, labels}];
Do[chk["label " <> lb <> ": the compact file's ell1 and the corner agent's own ell1 have the same canonical form as LR7/a1's",
   canonOKQ[canonLR7[lb]] && Catch[canonEll1[cmpBody[lb]], kr2fail] === canonLR7[lb] && Catch[canonEll1[cfBody[lb]], kr2fail] === canonLR7[lb]], {lb, labels}];
rejects[expr_, lb_] := With[{cc = Catch[canonEll1[expr], kr2fail]}, canonOKQ[cc] && cc =!= canonLR7[lb]];
ctrl["canonical comparison: ell1 + 2 pi i is rejected (8 of 8 labels)", AllTrue[labels, rejects[lr7Body[#] + 2 Pi I, #] &]];
ctrl["canonical comparison: Log(1 - c) in place of Log(1 + c) is rejected (8 of 8 labels)",
  AllTrue[labels, rejects[bodyWithC[#, -lr7c[cornerOf[#]]["c"]], #] &]];
ctrl["canonical comparison: the other branch of r (r -> -r, i.e. x_3 = t + 11 i pi/6) is rejected (labels 4, 1)",
  AllTrue[{"4", "1"}, rejects[lr7BodyGen[#, lr7c[cornerOf[#]]["c"], -rPathS, QpathS], #] &]];
QpathE6[k_Integer] := Exp[2 Pi I marks[[k]]/24 - dd[[k]] tS];
ctrl["canonical comparison: the path phases 2 pi i marks_k/24 (the E6 normalisation n = 24) in place of /48 are rejected (8 of 8 labels)",
  AllTrue[labels, rejects[lr7BodyGen[#, lr7c[cornerOf[#]]["c"], Exp[2 Pi I marks[[3]]/48 - tS/2], QpathE6], #] &]];
ctrl["canonical comparison: the label of the other node corner (C- <-> C+) is rejected", rejects[lr7Body["1"], "4"] && rejects[lr7Body["4"], "1"]];

(* ======================================================================================================================== *)
section["C  CONTAINMENT (certified): X_b(t) in ell1_b(t) + 2 pi i N + closed disc(0, E_b(t)), all 9 times x 8 labels"];
epOf[lb_] := asm["bounds"][lb]["Epoly"];
epValid[lb_] := With[{ep = epOf[lb], g = asm["bounds"][lb]["g"]},
   PolynomialQ[ep, s] && Variables[ep] === {s} && AllTrue[CoefficientList[ep, s], exactRatQ[#] && # >= 0 &] &&
    Min[Exponent[ep, s, List]] >= 2 g && ep =!= 0];
chk["each Epoly (assembly) is a nonzero polynomial in s with exact non-negative rational coefficients and exponents >= 2 g_b (so E_b(t) = Epoly(e^{-t/2}) is increasing in s: E_b(t) in [Epoly(s_lo), Epoly(s_hi)]), and equals the corner agent's own Epoly (===)",
  AllTrue[labels, epValid[#] && epOf[#] === cf[cornerOf[#]]["Epoly"] &]];
chk["the compact file's Epoly dominates the exact Epoly coefficient by coefficient (same exponents), so every containment below also holds for the compact file",
  AllTrue[labels, Function[lb, With[{ce = CoefficientList[cmp["Epoly"][lb], s], ex = CoefficientList[epOf[lb], s]},
      Length[ce] === Length[ex] && AllTrue[Transpose[{ce, ex}], #[[1]] >= #[[2]] &]]]]];

sqOf[tv_, lb_] := With[{en = sq["squares"][tv][cornerOf[lb]]}, {en["reL"], en["imL"]}];
sIv = Association[Table[tv -> expRat[-tv/2], {tv, times}]];
eiOf[tv_, lb_] := With[{ep = epOf[lb]}, iv[rdn[ep /. s -> iLo[sIv[tv]]], rup[ep /. s -> iHi[sIv[tv]]]]];
ellA = <||>; ellL = <||>; ellF = <||>; eiA = <||>; nA = <||>; r2A = <||>; okA = <||>; okL = <||>; okF = <||>;
Do[Do[Module[{sqr = sqOf[tv, lb], ei = eiOf[tv, lb], ea, el, ef, nn},
     ea = evalEll[asmBody[lb] /. tS -> tv];
     el = evalEll[lr7Body[lb] /. tS -> tv];
     ef = evalEll[cfBody[lb] /. tS -> tv];
     nn = If[cValidQ[ea], nOf[sqr, ea], Missing[]];
     ellA[{tv, lb}] = ea; ellL[{tv, lb}] = el; ellF[{tv, lb}] = ef; eiA[{tv, lb}] = ei; nA[{tv, lb}] = nn;
     okA[{tv, lb}] = If[IntegerQ[nn], containQ[sqr, ea, ei, nn], $Failed];
     okL[{tv, lb}] = If[IntegerQ[nn], containQ[sqr, el, ei, nn], $Failed];
     okF[{tv, lb}] = If[IntegerQ[nn], containQ[sqr, ef, ei, nn], $Failed];
     r2A[{tv, lb}] = If[IntegerQ[nn], ratioSqBounds[sqr, ea, ei, nn], $Failed]], {lb, labels}], {tv, times}];
info["enclosures computed in ", Round[AbsoluteTime[] - clock0], " s; widest ell1 enclosure (Re, Im): ",
  sf[Max[Flatten[Table[{iHi[ellA[k][[1]]] - iLo[ellA[k][[1]]], iHi[ellA[k][[2]]] - iLo[ellA[k][[2]]]}, {k, Keys[ellA]}]]], 3],
  "; widest E_b(t) enclosure (relative): ", sf[Max[Table[(iHi[eiA[k]] - iLo[eiA[k]])/iLo[eiA[k]], {k, Keys[eiA]}]], 3]];
Print["\n  t     label corner  N   E_b(t)        sharpness = sup over the square of |l - ell1_b - 2 pi i N|/E_b (certified bounds)   1 - sharpness"];
Do[Do[With[{k = {tv, lb}},
    Print["  ", StringPadRight[ToString[tv, InputForm], 5], " ", StringPadRight[lb, 5], " ", StringPadRight[cornerOf[lb], 7], " ",
     StringPadRight[ToString[nA[k]], 3], " ", StringPadRight[sf[iLo[eiA[k]], 6], 13], " [",
     sfix[Sqrt[r2A[k][[1]]], 15], ", ", sfix[Sqrt[r2A[k][[2]]], 15], "]   ", sf[1 - Sqrt[r2A[k][[2]]], 4],
     If[okA[k] === True, "", "   <-- NOT CONTAINED"]]], {lb, labels}], {tv, times}];
chk["CONTAINMENT (certified, exact rationals): for all 9 times and all 8 labels the square X_b(t) lies in ell1_b(t) + 2 pi i N + closed disc(0, E_b(t)), with the assembly's ell1_b and E_b (72 of 72)",
  Length[okA] == 72 && AllTrue[Values[okA], # === True &]];
chk["the same containment with ell1_b built here from LR7/a1's table and with the corner agents' own ell1, same N (72 + 72)",
  AllTrue[Values[okL], # === True &] && AllTrue[Values[okF], # === True &]];
ivMeetQ[u_iv, v_iv] := TrueQ[iLo[u] <= iHi[v] && iLo[v] <= iHi[u]];
cxMeetQ[u_cx, v_cx] := ivMeetQ[u[[1]], v[[1]]] && ivMeetQ[u[[2]], v[[2]]];
chk["(self-consistency, exact) the three enclosures of ell1_b(t) (assembly's Function, LR7/a1's formula built here, corner agent's own form) are valid rectangles and meet pairwise (72 of 72), as they must for one function",
  AllTrue[Keys[ellA], cValidQ[ellA[#]] && cValidQ[ellL[#]] && cValidQ[ellF[#]] && cxMeetQ[ellA[#], ellL[#]] && cxMeetQ[ellA[#], ellF[#]] && cxMeetQ[ellL[#], ellF[#]] &]];
nByLabel = Association[Table[lb -> Union[Table[nA[{tv, lb}], {tv, times}]], {lb, labels}]];
chk["the integer N is the same at the 9 times for each label (N is unique: E_b(t) < pi, so the lifts are disjoint)",
  AllTrue[labels, Length[nByLabel[#]] == 1 && IntegerQ[First[nByLabel[#]]] &] && AllTrue[Keys[eiA], TrueQ[iHi[eiA[#]] < iLo[piIv]] &]];
info["N (principal log of u_b(t) = ell1_b(t) + 2 pi i N + theta): ", Table[lb <> " (" <> cornerOf[lb] <> ") " <> ToString[First[nByLabel[lb]]], {lb, labels}]];
sharpMax = Association[Table[lb -> Max[Table[r2A[{tv, lb}][[2]], {tv, times}]], {lb, labels}]];
sharpMin = Association[Table[lb -> Min[Table[r2A[{tv, lb}][[1]], {tv, times}]], {lb, labels}]];
Do[info["label ", StringPadRight[lb, 4], StringPadRight[cornerOf[lb], 7], " sharpness over the 9 times in [", sfix[Sqrt[sharpMin[lb]], 12], ", ",
   sfix[Sqrt[sharpMax[lb]], 12], "];  1 - max >= ", sf[1 - Sqrt[sharpMax[lb]], 4]], {lb, labels}];
overall = MaximalBy[Keys[r2A], r2A[#][[2]] &][[1]];
info["LARGEST sharpness: label ", overall[[2]], " at t = ", overall[[1]], ": <= ", sfix[Sqrt[r2A[overall][[2]]], 15],
  ", i.e. 1 - sharpness >= ", sf[1 - Sqrt[r2A[overall][[2]]], 4], "  (E6: up to 1 - 3.9e-9)"];
chk["every sharpness is < 1 with a certified margin (this is the containment, restated)", AllTrue[Values[r2A], TrueQ[#[[2]] < 1] &]];

(* disjointness at the tested times: the Re log-intervals [Re ell1 - E, Re ell1 + E] *)
reIvOf[tv_, lb_] := iv[iLo[ellA[{tv, lb}][[1]]] - iHi[eiA[{tv, lb}]], iHi[ellA[{tv, lb}][[1]]] + iHi[eiA[{tv, lb}]]];
orderOK = Table[Module[{ivs = Table[{lb, reIvOf[tv, lb]}, {lb, labels}], srt},
    srt = SortBy[ivs, iLo[#[[2]]] &];
    {srt[[All, 1]] === asm["orderByModulus"], AllTrue[Range[7], TrueQ[iHi[srt[[#, 2]]] < iLo[srt[[# + 1, 2]]]] &]}], {tv, times}];
chk["at each tested t the eight sets D_b(t) are pairwise disjoint: their log-modulus intervals are disjoint and ordered 4 < 1 < 3 < 3' < 2 < 2'' < 2' < 1' (the assembly's certified order); with part 1 (eight disjoint squares = all eight roots, simple) each D_b(t) contains exactly ONE root, the one in X_b(t)",
  AllTrue[Flatten[orderOK], TrueQ]];
info["smallest gap between consecutive log-modulus intervals at each t (C pair): ",
  Table[ToString[tv, InputForm] <> ": " <> sf[iLo[reIvOf[tv, "1"]] - iHi[reIvOf[tv, "4"]], 4], {tv, times}]];

(* ======================================================================================================================== *)
section["D  CONTROLS: each must break containment (certified non-containment for EVERY lift N, and the containment test says no)"];
breaks[sqr_, ell_, ei_] := TrueQ[cValidQ[ell] && containQ[sqr, ell, ei, nOf[sqr, ell]] === False && nonContainAllQ[sqr, ell, ei]];
(* D1 wrong c_b *)
cWrongLead = <|"4" -> -r (Qv[2]/2 + Qv[4] + Qv[7]), "1" -> r (Qv[2]/2 + Qv[4] + Qv[7]), "3" -> -2 Qv[1] - Qv[2]/2,
   "2" -> -3 Qv[2]/2, "3'" -> -Qv[4] - Qv[5]/2, "2'" -> -3 Qv[5]/4 - 2 Qv[6]/3, "1'" -> -Qv[6], "2''" -> -Qv[7]|>;
info["wrong c_b (lowest order changed): ", Table[lb <> ": " <> ToString[InputForm[cWrongLead[lb]]], {lb, labels}]];
chk["(control set-up) every wrong c_b differs from the true c_b", AllTrue[labels, Expand[cWrongLead[#] - lr7c[cornerOf[#]]["c"]] =!= 0 &]];
d1a = Table[breaks[sqOf[tv, lb], evalEll[bodyWithC[lb, 0] /. tS -> tv], eiA[{tv, lb}]], {tv, times}, {lb, labels}];
ctrl["wrong c_b: c_b = 0 (omitted) breaks containment at all 9 times for all 8 labels (" <> ToString[Count[Flatten[d1a], True]] <> " of 72)",
  AllTrue[Flatten[d1a], TrueQ]];
d1b = Table[breaks[sqOf[tv, lb], evalEll[bodyWithC[lb, cWrongLead[lb]] /. tS -> tv], eiA[{tv, lb}]], {tv, times}, {lb, labels}];
ctrl["wrong c_b: the lowest-order coefficient changed (list above) breaks containment at all 9 times for all 8 labels (" <>
   ToString[Count[Flatten[d1b], True]] <> " of 72)", AllTrue[Flatten[d1b], TrueQ]];
d1c = Table[breaks[sqOf[tv, lb], evalEll[bodyWithC[lb, -lr7c[cornerOf[lb]]["c"]] /. tS -> tv], eiA[{tv, lb}]], {tv, times}, {lb, labels}];
ctrl["wrong c_b: the sign of c_b flipped breaks containment at all 9 times for all 8 labels (" <> ToString[Count[Flatten[d1c], True]] <> " of 72)",
  AllTrue[Flatten[d1c], TrueQ]];
(* D2 halved E_b where the sharpness exceeds 1/2 (certified lower bound) *)
halfCases = Select[Keys[r2A], TrueQ[r2A[#][[1]] > 1/4] &];
info["(t, label) with certified sharpness > 1/2: ", Length[halfCases], " of 72; labels: ", Union[halfCases[[All, 2]]]];
d2 = Table[breaks[sqOf @@ k, ellA[k], iScale[1/2, eiA[k]]], {k, halfCases}];
ctrl["halved E_b breaks containment wherever the certified sharpness exceeds 1/2 (" <> ToString[Count[d2, True]] <> " of " <> ToString[Length[halfCases]] <> ")",
  Length[halfCases] > 0 && AllTrue[d2, TrueQ]];
eighthCases = Select[Keys[r2A], MemberQ[{"4", "1"}, #[[2]]] && TrueQ[r2A[#][[1]] > 1/64] &];
d2b = Table[breaks[sqOf @@ k, ellA[k], iScale[1/8, eiA[k]]], {k, eighthCases}];
ctrl["(node labels 4, 1, whose sharpness is below 1/2) E_b/8 breaks containment wherever the certified sharpness exceeds 1/8 (" <>
   ToString[Count[d2b, True]] <> " of " <> ToString[Length[eighthCases]] <> ")", Length[eighthCases] == 18 && AllTrue[d2b, TrueQ]];
(* D3 labels exchanged *)
d3c = Flatten[Table[{breaks[sqOf[tv, "4"], ellA[{tv, "1"}], eiA[{tv, "1"}]], breaks[sqOf[tv, "1"], ellA[{tv, "4"}], eiA[{tv, "4"}]]}, {tv, times}]];
ctrl["labels exchanged, the C pair: the square of C- (label 4) is not in D_1(t) and the square of C+ (label 1) is not in D_4(t), for every lift, at all 9 times (" <>
   ToString[Count[d3c, True]] <> " of 18)", AllTrue[d3c, TrueQ]];
d3all = Flatten[Table[If[la === lb, Nothing, breaks[sqOf[tv, la], ellA[{tv, lb}], eiA[{tv, lb}]]], {tv, times}, {la, labels}, {lb, labels}]];
ctrl["labels exchanged, all ordered pairs: the square of label a is not in D_b(t) for every lift, a != b, all 9 times (" <>
   ToString[Count[d3all, True]] <> " of 504)", Length[d3all] == 504 && AllTrue[d3all, TrueQ]];
(* D4 wrong lift *)
d4 = Flatten[Table[{containQ[sqOf @@ k, ellA[k], eiA[k], nA[k] + 1], containQ[sqOf @@ k, ellA[k], eiA[k], nA[k] - 1]}, {k, Keys[ellA]}]];
ctrl["the lifts N + 1 and N - 1 are rejected by the containment test (" <> ToString[Count[d4, False]] <> " of 144)", AllTrue[d4, # === False &]];
(* D5 a wrong value of pi (an enclosure that misses pi by 1e-50): the test is sensitive to the constants *)
piGood = piIv;
d5 = Block[{piIv = iv[iLo[piGood] + 10^-50, iHi[piGood] + 10^-50]},
   Table[With[{ell = evalEll[asmBody[k[[2]]] /. tS -> k[[1]]]}, {k, cValidQ[ell] && containQ[sqOf @@ k, ell, eiA[k], nA[k]] === False}], {k, Keys[ellA]}]];
d5hits = Select[d5, TrueQ[#[[2]]] &][[All, 1]];
ctrl["pi replaced by an interval shifted by 1e-50 (not containing pi): the containment test fails where E_b(t) is small (" <> ToString[Length[d5hits]] <>
   " of 72: " <> StringRiffle[(ToString[#[[1]], InputForm] <> "/" <> #[[2]]) & /@ d5hits, " "] <> ")", Length[d5hits] > 0];
chk["(D5 set-up) the exact pi enclosure was restored after the control", piIv === piGood];

(* ======================================================================================================================== *)
section["I  INFORMATION (not pass/fail): changes of c_b at the order 2 g_b"];
iRows = Table[Module[{rl = lr7c[cornerOf[lb]]["remainderLeading"], cc = lr7c[cornerOf[lb]]["c"], resP, resM},
    resP = Table[With[{ell = evalEll[bodyWithC[lb, cc + rl] /. tS -> tv], k = {tv, lb}},
       If[cValidQ[ell], With[{nn = nOf[sqOf @@ k, ell]}, {containQ[sqOf @@ k, ell, eiA[k], nn], Sqrt[ratioSqBounds[sqOf @@ k, ell, eiA[k], nn][[2]]]}], {$Failed, 0}]], {tv, times}];
    resM = Table[With[{ell = evalEll[bodyWithC[lb, cc - rl] /. tS -> tv], k = {tv, lb}},
       If[cValidQ[ell], With[{nn = nOf[sqOf @@ k, ell]}, {containQ[sqOf @@ k, ell, eiA[k], nn], Sqrt[ratioSqBounds[sqOf @@ k, ell, eiA[k], nn][[1]]]}], {$Failed, 0}]], {tv, times}];
    info["label ", StringPadRight[lb, 4], " c + remainderLeading: contained at ", Count[resP[[All, 1]], True], "/9 times, sharpness at t = 5, 20: ",
     sfix[resP[[1, 2]], 6], ", ", sfix[resP[[-1, 2]], 6], ";   c - remainderLeading: contained at ", Count[resM[[All, 1]], True],
     "/9 times, sharpness (lower bound) at t = 5, 20: ", sfix[resM[[1, 2]], 6], ", ", sfix[resM[[-1, 2]], 6]];
    {lb, Count[resP[[All, 1]], True], Count[resM[[All, 1]], True]}], {lb, labels}];
iq = Table[With[{ell = evalEll[bodyWithC["3'", -2 Qv[4] - Qv[5]] /. tS -> tv], k = {tv, "3'"}},
    If[cValidQ[ell], With[{nn = nOf[sqOf @@ k, ell]}, {containQ[sqOf @@ k, ell, eiA[k], nn], Sqrt[ratioSqBounds[sqOf @@ k, ell, eiA[k], nn][[2]]]}], {$Failed, 0}]], {tv, times}];
info["label 3' with c1-quart's control c = -2 Q4 - Q5 (Q5 coefficient wrong at the order 6 = 2 g): contained at ", Count[iq[[All, 1]], True],
  "/9 times; sharpness at the 9 times: ", sfix[#, 6] & /@ iq[[All, 2]]];

(* ======================================================================================================================== *)
section["S  NUMERICAL SANITY (NOT part of the proof)"];
inIv[x_?NumericQ, i_iv] := TrueQ[iLo[i] <= x <= iHi[i]];
nums = {{"pi", N[Pi, 400], piIv}, {"log 2", N[Log[2], 400], log2Iv}, {"log(27/4)", N[Log[27/4], 400], logRat[27/4]},
   {"log(256/27)", N[Log[256/27], 400], logRat[256/27]}, {"e^{-5/2}", N[Exp[-5/2], 400], expRat[-5/2]}, {"e^{-110}", N[Exp[-110], 400], expRat[-110]},
   {"cos(pi/12)", N[Cos[Pi/12], 400], cosIv[iScale[1/12, piIv]]}, {"sin(5 pi/24)", N[Sin[5 Pi/24], 400], sinIv[iScale[5/24, piIv]]}};
chk["(sanity) the enclosures of pi, log 2, log(27/4), log(256/27), e^{-5/2}, e^{-110}, cos(pi/12), sin(5 pi/24) contain the 400-digit values and are narrower than 2^-600 (relative for e^{-110})",
  AllTrue[nums, inIv[#[[2]], #[[3]]] && (iHi[#[[3]]] - iLo[#[[3]]]) < 2^-600 Max[1, If[#[[1]] === "e^{-110}", #[[2]], 1]] &]];
chk["(self-consistency, exact) the series enclosure and the binary-power enclosure of e^{-5/2} intersect; cos(pi/2) contains 0; sin(pi/6) and cos(pi/3) contain 1/2",
  Module[{a1 = expRatSeries[-5/2], a2 = quarterPow[10]}, iLo[a1] <= iHi[a2] && iLo[a2] <= iHi[a1]] &&
   iLo[cosIv[iScale[1/2, piIv]]] <= 0 <= iHi[cosIv[iScale[1/2, piIv]]] &&
   iLo[sinIv[iScale[1/6, piIv]]] <= 1/2 <= iHi[sinIv[iScale[1/6, piIv]]] && iLo[cosIv[iScale[1/3, piIv]]] <= 1/2 <= iHi[cosIv[iScale[1/3, piIv]]]];
numEll = Table[Module[{z = N[asmBody[lb] /. tS -> tv, 300]}, inIv[Re[z], ellA[{tv, lb}][[1]]] && inIv[Im[z], ellA[{tv, lb}][[2]]]], {tv, times}, {lb, labels}];
chk["(sanity) every ell1 enclosure contains the 300-digit value of the assembly's ell1 (72 of 72)", AllTrue[Flatten[numEll], TrueQ]];
chk["(sanity) N equals part 1's numerical lift M at all 72 (C+- 3, E2&E1 2, p1 3, E4&E5 2, E5&E6 3, p6 3, p7 2)",
  AllTrue[Keys[nA], nA[#] === sq["squares"][#[[1]]][cornerOf[#[[2]]]]["M"] &]];
relDev = Table[With[{k = {tv, lb}, en = sq["squares"][tv][cornerOf[lb]]},
    Abs[N[Sqrt[r2A[k][[2]]], 20] - en["thetaNum"]/N[epOf[lb] /. s -> Exp[-tv/2], 20]]/N[Sqrt[r2A[k][[2]]], 20]], {tv, times}, {lb, labels}];
chk["(sanity) the sharpness agrees with part 1's numerical |theta|/E_b (machine precision) to relative 1e-8 (max deviation " <> sf[Max[relDev], 2] <> ")",
  Max[relDev] < 10^-8];

(* ======================================================================================================================== *)
section["O  output data/kr2-containment.m"];
rup256[x_] := Ceiling[x 2^256]/2^256; rdn256[x_] := Floor[x 2^256]/2^256;
out = <|"note" -> "agent v-kraw2 (E7 stage C1, independent confirmation part 2: containment; kr2-main.wls, " <> DateString[] <>
     "). CERTIFIED (exact rational interval arithmetic, kr2-lib.wl): for each tested t and label b the Krawczyk square X_b(t) of part 1 \
(v-kraw/data/kraw-squares.m, sha256 73992602...) lies in ell1_b(t) + 2 pi i N + closed disc(0, E_b(t)), with ell1_b and E_b of \
c1-asm/data/e7-enclosures-t5.m (sha256 01c527bf...); so exp(X_b(t)) lies in D_b(t) and, with part 1, D_b(t) contains exactly one root of \
D(.; t), namely the one in X_b(t). N: the lift of the PRINCIPAL log of u_b(t) (not the N_b of the continued logarithms, stage C2). \
ratioSq: certified bounds {lo, hi} for (sup over X_b(t) of |l - ell1_b(t) - 2 pi i N|/E_b(t))^2, rounded outward to 2^-256.",
   "inputs" -> (#[[1]] -> #[[2]] & /@ pinned), "lr7Corners" -> "work/route2e7/lr7/a1/e7-corners.m sha256 4c84fc0166933627077cd60eb41695a8b90e55cb1c41f5c454186718e7281c58",
   "times" -> times, "labels" -> labels, "cornerOfLabel" -> cornerOf,
   "N" -> Association[Table[lb -> First[nByLabel[lb]], {lb, labels}]],
   "results" -> Association[Table[tv -> Association[Table[lb -> <|"corner" -> cornerOf[lb], "N" -> nA[{tv, lb}], "contained" -> okA[{tv, lb}],
         "containedLR7form" -> okL[{tv, lb}], "containedCornerFileForm" -> okF[{tv, lb}],
         "ratioSq" -> {rdn256[r2A[{tv, lb}][[1]]], rup256[r2A[{tv, lb}][[2]]]}, "sharpness" -> sfix[Sqrt[r2A[{tv, lb}][[2]]], 15],
         "Eb" -> sf[iLo[eiA[{tv, lb}]], 8]|>, {lb, labels}]], {tv, times}]],
   "controls" -> <|"cZero" -> Count[Flatten[d1a], True], "cLeadWrong" -> Count[Flatten[d1b], True], "cSignFlipped" -> Count[Flatten[d1c], True],
     "halvedE" -> {Count[d2, True], Length[halfCases]}, "eighthEnode" -> {Count[d2b, True], Length[eighthCases]},
     "swapCpair" -> Count[d3c, True], "swapAll" -> Count[d3all, True], "liftPm1" -> Count[d4, False], "piShifted" -> Length[d5hits]|>|>;
Global`pkgPut[out, outFile];
chk["data/kr2-containment.m written and re-read identically", Global`pkgGet[outFile] === out];
info["sha256 data/kr2-containment.m: ", sha[outFile]];

(* ======================================================================================================================== *)
Print["\nSUMMARY: ", nPass, " checks passed, ", nFail, " failed; controls detected ", nCtrlOK, " of ", nCtrl, ";  ", Round[AbsoluteTime[] - clock0], " s"];
If[nFail == 0, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED: ", failList]; Exit[1]];
