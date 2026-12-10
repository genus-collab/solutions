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
(* d12-c.wls -- E7 large radius, stage D part 1 (workflow 4, agent d12), 7 Oct 2026.
   ASSEMBLY of data/d12.m (the data of D1 and D2 that the later stages need), with consistency checks:
   C1  the final logs of d12-a (logs/d12-a-5.log) and d12-b (logs/d12-b-1-n4.log) report ALL CHECKS PASSED and 0 failures;
   C2  the leading terms of data/d12-a.m equal leadingTermPath of lr7/p3 e7-JZ-leading.m, column by column (exact);
   C3  read back: R(q) M(h) = A^{-1}_pred(h) in all 64 entries (exact), det R = 16 q^22;
   C4  (numerical sanity only, not a proof) M(h), A^{-1}_pred(h) and the leading terms are finite at h = -1/50 - i and -3/10 + i/5.
   Reads: data/d12-a.m, logs/d12-a-5.log, logs/d12-b-1-n4.log (this folder); PROJECT/work/route2e7/lr7/p3/e7-JZ-leading.m (read only).
   PASS/FAIL; controls must be detected; exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
allZero[lst_] := AllTrue[Flatten[{lst}], # === 0 &];
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
PJ = Global`pkgVProj;
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
Print["d12-c.wls   ", DateString[], "   folder ", myDir];
fA = FileNameJoin[{myDir, "data", "d12-a.m"}]; fLA = FileNameJoin[{myDir, "logs", "d12-a-5.log"}]; fLB = FileNameJoin[{myDir, "logs", "d12-b-1-n4.log"}];
fLA1 = FileNameJoin[{myDir, "logs", "d12-a-1.log"}];
fJZ = PJ <> "/work/route2e7/lr7/p3/e7-JZ-leading.m";
Do[Print["  input ", f, "  sha256 ", sha[f]], {f, {fA, fLA, fLB, fJZ}}];
da = Global`pkgGet[fA]; jz = Global`pkgGet[fJZ];

section["C1  the final logs"];
logOK[f_] := Module[{tx = Global`pkgImport[f, "Text"]},
   StringContainsQ[tx, "ALL CHECKS PASSED"] && ! StringContainsQ[tx, "SOME CHECKS FAILED"] && StringContainsQ[tx, " 0 failed;"] && ! StringContainsQ[tx, "\nFAIL "]];
chk["logs/d12-a-5.log: ALL CHECKS PASSED, 0 failed, no FAIL line", logOK[fLA]];
chk["logs/d12-b-1-n4.log: ALL CHECKS PASSED, 0 failed, no FAIL line", logOK[fLB]];
ctrl["the development log logs/d12-a-1.log (one failed check) is not accepted", ! logOK[fLA1]];
countsA = StringCases[Global`pkgImport[fLA, "Text"], "checks: " ~~ a : DigitCharacter .. ~~ " passed, " ~~ b : DigitCharacter .. ~~ " failed;  controls: " ~~ c : DigitCharacter .. ~~ " of " ~~ d : DigitCharacter .. :> ToExpression /@ {a, b, c, d}];
countsB = StringCases[Global`pkgImport[fLB, "Text"], "checks: " ~~ a : DigitCharacter .. ~~ " passed, " ~~ b : DigitCharacter .. ~~ " failed;  controls: " ~~ c : DigitCharacter .. ~~ " of " ~~ d : DigitCharacter .. :> ToExpression /@ {a, b, c, d}];
Print["  d12-a: ", countsA, ";  d12-b: ", countsB];
chk["the counts of d12-a's final log agree with those stored in data/d12-a.m", countsA === {da["checks"]}];

section["C2  the leading terms against lr7/p3"];
ltP3 = #["leadingTermPath"] & /@ jz["columns"];
chk["leadingTermsPath of data/d12-a.m equals leadingTermPath of e7-JZ-leading.m in all 8 columns (exact)",
  Length[ltP3] == 8 && allZero[Simplify[da["leadingTermsPath"] - ltP3]]];
ctrl["the columns E2&E1 and E4&E5 exchanged: the comparison fails", ! allZero[Simplify[da["leadingTermsPath"][[{3, 2, 1, 4, 5, 6, 7, 8}]] - ltP3]]];

section["C3  read back: R M = A^{-1}_pred, det R"];
Rq = da["R"]; Mq = da["M"]; Aq = da["AinvPred"];
chk["det R = 16 q^22", Expand[Det[Rq] - 16 q^22] === 0];
chk["R(q) M(h) - A^{-1}_pred(h) = 0 in all 64 entries (as read back from data/d12-a.m)", allZero[Expand[Rq . Mq - Aq]]];
ctrl["M with its first two rows exchanged: R M != A^{-1}_pred", ! allZero[Expand[Rq . Mq[[{2, 1, 3, 4, 5, 6, 7, 8}]] - Aq]]];

section["C4  numerical sanity (not a proof): finiteness at two points of Omega"];
subH[hv_] := {q -> Exp[I Pi hv], zz -> 2/hv, hh -> hv};
Do[Module[{Mn = N[Mq /. subH[hv], 30], An = N[Aq /. subH[hv], 30], Ln = N[da["leadingTermsPath"] /. {hh -> hv, tt -> 10}, 30]},
   chk["h = " <> ToString[hv, InputForm] <> ": M(h), A^{-1}_pred(h) and the leading terms at t = 10 are finite complex numbers",
     AllTrue[Flatten[{Mn, An, Ln}], NumericQ[#] && Abs[#] < 10^200 &]];
   Print["  h = ", hv, ":  max |M_bc| = ", ToString[N[Max[Abs[Flatten[Mn]]], 5], InputForm], ",  max |R M - A^{-1}_pred| = ",
     ToString[N[Max[Abs[Flatten[N[(Rq /. subH[hv]) . Mn - An, 30]]]], 3], InputForm]]], {hv, {-1/50 - I, -3/10 + I/5}}];

section["write data/d12.m"];
Module[{out, statD1, statD2, inputsList},
  statD1 = "LEMMA D1 (E7 analogue of lem:E6Iqde). Let X_0 be off the walls {Q_beta = 1} and Re h < 0. For X near X_0 let X' be a point of the fibre " <>
    "F_X = {X' in T : u_i(X') = u_i(X), i != 3} over Lambda = u_3(X) - u_3(X'), and ell = log Lambda. Let Gamma be a path in the ell-plane avoiding the points " <>
    "over the critical values of Lambda at X_0 (the roots of D(.; X_0)), whose two ends run to Re ell = +infinity inside a horizontal strip; let mu_* be a weight " <>
    "and f a branch of <mu_*, X'> continued along Gamma. Then for X in a neighbourhood U of X_0 and Gamma fixed, I(X) = int_Gamma e^{h ell} d_ell f d ell " <>
    "converges absolutely, is holomorphic on U (jointly with h on U x {Re h < 0}), and satisfies eq:QDEtau (z d_g d_k I = C^0_gk I/z + sum_m C^m_gk d_m I, z = 2/h, " <>
    "C^0 = 48 eta, C^m of eq:E6cres with |G| = 48) for all seven twisted sectors g, k of 2O. In particular every thimble T_b, as a function of X near any point " <>
    "X(t), t > 0, of the path, satisfies eq:QDEtau.";
  statD2 = "PROPOSITION D2 (E7 analogue of prop:E6Iexact). W = {X(t) + Y : t >= 0, |<beta, Y>| < 2 pi/48 for all beta in R+} (convex, open, wall-free). " <>
    "(a) For h != 0, V(h) := V_W(h) has dimension 8 and Phi -> v(Phi)(X) = (Phi/z, d_1 Phi, ..., d_7 Phi)(X) is an isomorphism onto C^8 for each X in W. " <>
    "(b) For h in Omega = {Re h < 0} \\ P_J, P_J = (Z/2 u Z/3) \\ {0}, the eight J^Z_c continued to W form a basis of V(h), and their restrictions to the path are " <>
    "linearly independent on every [t', infinity). (c) For Re h < 0 the ray periods Pi_k (rays {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2}) lie in V(h), and the " <>
    "thimbles T_b (continued classes of the straight strings S_b, = the canonical classes for t >= 5/4; tail coefficient dim(b)/12), holomorphic on a connected " <>
    "neighbourhood W_(0,inf) of the path inside W, extend to elements of V(h). (d) For h in Omega there are unique matrices A^{-1}(h), N(h), independent of X, with " <>
    "Pi = A^{-1} J^Z and T = N J^Z on W, and A^{-1} = R(q) N; A^{-1} and N are holomorphic on Omega; since A^{-1}_pred = R(q) M(h) exactly and det R = 16 q^22, " <>
    "A^{-1} = A^{-1}_pred on Omega if and only if N = M on Omega. (e) For fixed X = X(t), t > 0, T_b is holomorphic in h on Re h < 0 and extends meromorphically to C " <>
    "with simple poles at most at 0 and at j/n, j >= 1 (n the ramification order at the far end, a positive multiple of 12); J^Z_c is holomorphic in h on " <>
    "C \\ ({0} u P_J) for every X in W; M(h) and A^{-1}_pred(h) are meromorphic on C with their poles in Re h < 0 contained in (Z u Z/2 u Z/3)_{<0}, a subset of P_J, " <>
    "so they are holomorphic on Omega.";
  inputsList = {
    "lr7/p1 Lemma P1 (Step 1: the E7 sheet lemma = lem:E6sheet for E7, via the cited shift lemma with c = 2 at the clean point mu_0 = e^{5 pi i/12} and the node 3; (d): Pi_k in V_W(h))",
    "cited: Dubrovin-Zhang [MR1606165] for E7 with node 3; Dubrovin duality [brini2025dubrovin] for E7; shift of twisted periods [MR2070050]; Bryan-Gholampour [MR2411404, Thm 1]",
    "R-E7-proof.txt item 1 (lem:E6Icover for E7, rank-generic), item 3(a) (deg D = 8, constant leading coefficient -27648; lr7c1/c1-pre), items 4, 8, 9 (thimbles, normalisation dim(b)/12, continuation)",
    "cluster/e7-track-final (CERT): eight simple nonzero roots on (0, 6]; the continued classes = the canonical classes on [5/4, 6]",
    "lr7c1: for t >= 5 the eight roots are simple and nonzero (disjoint enclosures); lr7c23: the continued classes are the canonical classes for every t >= 5/4",
    "R-E7-proof.txt item 10: Pi = R(q) T near X(t), t in (0, 6], det R = 16 q^22 (rests on the construction input: the curve at Lambda = 0 is the characteristic polynomial of the 56)",
    "lr7/p3 Lemma P3.1, P3.2, Cor. P3.4: J^Z, its leading terms, convergence along the path for every t > 0, |delta_e(X(t))| <= C e^{-n_e t}, P_J",
    "lr7/b: R(q) M(h) = A^{-1}_pred(h) exactly (rechecked in d12-a S6)"};
  out = <|"note" -> ("data/d12.m (agent d12, workflow 4, 7 Oct 2026): D1 = E7 analogue of lem:E6Iqde, D2 = E7 analogue of prop:E6Iexact; statements, inputs, " <>
       "and the exact data the later stages (workflow 5: def:E6Irep, lem:E6Itails, lem:E6Irest, lem:E6Isplit, lem:E6Ilocated, lem:E6Iident) need. Proofs and " <>
       "checks: d12/REPORT.txt. Symbols: hh = h = hbar (nu = 1), zz = z = 2/hh, q = e^{i pi hh}, tt = t; columns (E2&E1, p1, E4&E5, E5&E6, p6, p7, 1_C, omega_C); " <>
       "rows of M and of the thimble vector T: labels (1, 1', 2, 2', 2'', 3, 3', 4); rows of R and A^{-1}: rays {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2}. " <>
       "M_{b,p} = C_{b,p}(q) G_p(h)/z, M_{b,1C} = (2 W_b H_{-1-h} + pi R_b)/z, M_{b,omega} = W_b (lr7/b table C7). Remainder of row b: Rem_b = T_b - sum_c M_bc J_c."),
    "statementD1" -> statD1, "statementD2" -> statD2, "inputs" -> inputsList, "inputHashes" -> da["inputs"],
    "scripts" -> <|"d12-a.wls" -> sha[FileNameJoin[{myDir, "d12-a.wls"}]], "d12-b.wls" -> sha[FileNameJoin[{myDir, "d12-b.wls"}]],
       "d12-c.wls" -> sha[FileNameJoin[{myDir, "d12-c.wls"}]]|>,
    "logs" -> <|"d12-a-5.log" -> sha[fLA], "d12-b-1-n4.log" -> sha[fLB]|>,
    "columnOrder" -> da["columnOrder"], "rowOrderLabels" -> da["rowOrderLabels"], "rayOrder" -> da["rayOrder"],
    "levels" -> da["levels"], "phasesOverPi" -> da["phasesOverPi"], "levelGapsToC" -> (da["levels"] - 102),
    "x3Path" -> da["x3Path"], "leadingTermsPath" -> da["leadingTermsPath"],
    "kappaAbsPath" -> "|kappa_c^h(X(t))| = e^{-phi_c Im h} e^{(Re h) L_c t}, phi_c = pi phasesOverPi_c, L_c = levels_c; J_c = z kappa_c^h (c != omega_C), J_omega = -x_3 kappa_C^h",
    "instantonRates" -> {1, 1, 2, 3, 4, 5, 1, 1},
    "R" -> Rq, "detR" -> da["detR"], "Rinv" -> da["Rinv"], "M" -> Mq, "Mlaurent" -> da["Mlaurent"], "AinvPred" -> Aq, "GammaFactors" -> da["GammaFactors"],
    "relations" -> {"Pi = Ainv . JZ on W (definition of Ainv, h in Omega)", "T = N . JZ on W (definition of N, h in Omega)", "Ainv = R(q) . N",
       "AinvPred = R(q) . M exactly (64/64)", "Ainv = AinvPred on Omega <=> N = M on Omega"},
    "PJ" -> "(Z/2 u Z/3) \\ {0} = {h != 0 : 2h in Z or 3h in Z}", "PJnegativeWindow" -> Select[da["PJwindow"], # < 0 &],
    "Omega" -> "{Re h < 0} \\ P_J, open and connected", "resonancePairs" -> da["resonancePairs"],
    "tube" -> da["tube"], "tailCoefficients" -> da["tailCoefficients"],
    "farEnd" -> "n = order of the monodromy at infinity of the covering F_X -> C (same for all lifts), a positive multiple of 12 (A_0(1) = 1/12 lies in (1/n) Z); T_b(X(t)) has simple poles at most at h = 0 and h = j/n, j >= 1",
    "polesLeftHalfPlane" -> "M(h), AinvPred(h): poles in Re h < 0 only from Gamma(h), Gamma(2h), Gamma(3h), i.e. in (Z u Z/2 u Z/3)_{<0} (a subset of P_J)",
    "checks" -> <|"d12-a" -> First[countsA], "d12-b" -> First[countsB]|>|>;
  Global`pkgPut[out, FileNameJoin[{myDir, "data", "d12.m"}]];
  Print["  written ", FileNameJoin[{myDir, "data", "d12.m"}], "  sha256 ", sha[FileNameJoin[{myDir, "data", "d12.m"}]]];
  chk["data/d12.m reads back as an Association with the statements, R, M, A^{-1}_pred and the column data", Module[{rb = Global`pkgGet[FileNameJoin[{myDir, "data", "d12.m"}]]},
     AssociationQ[rb] && rb["R"] === Rq && rb["M"] === Mq && StringQ[rb["statementD1"]] && Length[rb["levels"]] == 8]]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
