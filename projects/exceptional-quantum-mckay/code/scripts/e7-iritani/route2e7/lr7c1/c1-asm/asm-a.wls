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
(* asm-a.wls [nowrite] -- agent c1-asm (E7 large radius, stage C1, workflow 2), 7 Oct 2026.
   THE EXACT ASSEMBLY OF STAGE C1 (the E7 analogue of lem:E6Iencl (a), (b)) from the eight final corner files.
   Every decision is made in exact rational arithmetic; transcendental constants enter only through certified rational bounds
   (partial sums of the exponential series with positive terms; the squaring certificate of cos(pi/12)).  Floating point is used only
   to PROPOSE a rational (then certified exactly), for printing, and in the numerical sanity lines marked as such.
   A0  inputs: the group data (marks), the corner table LR7/a1/e7-corners.m, the FROZEN copies final/data/enc-*.m of the eight corner
       files (sha256 checked against the list below and against the corner agents' own files at run time), c1-pre's data/e7-steps156.m.
   A1  each file against the table: corner, label, t0 = 5, s0 = 41043/500000 (certificate), Epoly (one symbol s, exact non-negative
       rational coefficients, exponents >= 2 g_b), gb, cb, lamstar, logLamStarCan, level, phase, the path conventions (QalongPath,
       rAlongPath, cbAlongPath where present) and ell1 EXACTLY equal to L t + i pi phi + log lambda*_can + Log(1 + c(t)) with
       Q_k = e^{i pi marks_k/24 - dd_k t}, r = e^{i pi/12 - t/2}; the table itself: L = varpi.dd, phi = -(varpi.marks)/24,
       exp(log lambda*_can) = lambda*, r = e^{-x_3/2}, r^2 = Q_3; the brief's table.
   A2  constants: Ebar_b := E_b(s0) >= E_b(t) for t >= 5; Estar_b := E_b(s0)/s0^(2 g_b), so E_b(t) <= Estar_b e^{-g_b t} for t >= 5;
       E_b at s0(6) = 49789/1000000 (certified >= e^{-3}); the corner files' own stated constants compared (NOTE lines, not checks).
   A3  Step 5: (i) the 27 pairs on different levels: margins m_ab recomputed exactly (equal to c1-pre's data/e7-steps156.m),
       Ebar_a + Ebar_b < m_ab; (ii) the C pair: Re(ell1_1 - ell1_4) - E_1 - E_4 >= LB(s0) s >= (96/25) s on (0, s0];
       (iii) the order by modulus; the Step 6 constants E_b(5) < 3 < pi, cbar_b(s0) < 1/2, s0 < 1/2.
   A4  the combined exact file data/e7-enclosures-t5.m (re-read and compared).
   A5  the compact file data/e7-enclosures-compact-t5.m: every coefficient rounded UP to 8 significant digits, exact dominance check,
       Step 5 re-verified with the compact polynomials.
   A6  controls (each must fail the check it targets).
   Run: bash "[PROJECT]/work/e6i/run-wl-par.sh" 540 asm-a.wls > logs/asm-a.log 2>&1   (one kernel; seconds) *)

$HistoryLength = 0;
projDir = Global`pkgVProj;
asmDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[asmDir, "/"], asmDir = asmDir <> "/"];
If[! Global`pkgFileExistsQ[asmDir <> "asm-a.wls"], Print["FAIL  cannot locate the script folder (", asmDir, ")"]; Exit[3]];
e7c1Dir = StringReplace[ParentDirectory[asmDir], "\\" -> "/"] <> "/";
writeFiles = ! MemberQ[Rest[$ScriptCommandLine], "nowrite"];

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0abs = AbsoluteTime[];
section[x_] := (Print[""]; Print["=== ", x, "   [", Round[AbsoluteTime[] - T0abs, 0.1], " s]"]);
sfE[x_] := If[x == 0, "0", ToString[NumberForm[N[x, 12], 6, ExponentFunction -> (If[-3 <= # <= 3, Null, #] &), NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];
upR[x_, nd_] := If[x == 0, 0, Module[{ex = Floor[Log10[x]] - (nd - 1)}, Ceiling[x/10^ex] 10^ex]];      (* exact rational >= x, nd significant digits *)
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0abs, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
Print["asm-a.wls   ", DateString[], "   exact assembly of stage C1 (E7)   write files: ", writeFiles];

(* ================================================================================================================================ *)
section["A0  inputs"];
gd7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
marks = "marks" /. gd7;
dd = {1, 1, 1, 2, 3, 4, 5};
chk["A0: marks = (2,3,4,3,2,1,2) (scripts/data/e7/e7-group-data.m); dd = (1,1,1,2,3,4,5) (the brief)", marks === {2, 3, 4, 3, 2, 1, 2}];
corTab = Global`pkgGet[projDir <> "/work/route2e7/lr7/a1/e7-corners.m"];
cornerNames = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"};
cor[p_] := corTab["corners"][p];
labelOf = AssociationThread[cornerNames, cor[#]["label"] & /@ cornerNames];
chk["A0: the corner table (LR7/a1/e7-corners.m) has exactly the eight corners, with labels 4, 1, 3, 2, 3', 2', 1', 2''",
  Sort[Keys[corTab["corners"]]] === Sort[cornerNames] && Values[labelOf] === {"4", "1", "3", "2", "3'", "2'", "1'", "2''"}];
(* the brief's table: label, level, lambda*, c, g *)
briefTab = <|"C-" -> {"4", 102, (1 - Global`r)^2, -Global`r (Qv[2] + Qv[4] + Qv[7]), 5/2}, "C+" -> {"1", 102, (1 + Global`r)^2, Global`r (Qv[2] + Qv[4] + Qv[7]), 5/2},
   "E2&E1" -> {"3", 103, -1/4, -Qv[1]/2 - 2 Qv[2], 2}, "p1" -> {"2", 105, 4/27, -3 Qv[1]/2, 2}, "E4&E5" -> {"3'", 104, -1/4, -2 Qv[4] - Qv[5]/2, 3},
   "E5&E6" -> {"2'", 110, 4/27, -3 Qv[5]/2 - 2 Qv[6]/3, 5}, "p6" -> {"1'", 122, -27/256, -4 Qv[6]/3, 7}, "p7" -> {"2''", 107, -1/4, -2 Qv[7], 6}|>;
chk["A0: the corner table agrees with the brief's table (label, L_p, lambda*, c_p, g_p) in all eight rows",
  AllTrue[cornerNames, Function[p, Module[{bt = briefTab[p], ct = cor[p]}, ct["label"] === bt[[1]] && ct["level"] === bt[[2]] && Expand[ct["lamStar"] - bt[[3]]] === 0 &&
       Expand[ct["c"] - bt[[4]]] === 0 && ct["g"] === bt[[5]]]]]];
(* the eight final corner files: agent folder, file name, sha256 (recorded 7 Oct 2026 09:38 from the agents' folders) *)
fileTab = <|
   "C-" -> {"c1-node", "enc-Cminus.m", "4b22d5d691c22bc4af7083df475cf1453e439128281f11a4512737ed1dc45ad9"},
   "C+" -> {"c1-node", "enc-Cplus.m", "1876eeed9a3246c2124c7792a5b6b24e0717a59c3718e15e16f5d8e365f7c355"},
   "E2&E1" -> {"c1-a12", "enc-E2E1.m", "9d8c06267700e4d124883d7692fed97a2b008f1f27f032cb2eda7d30f8838f00"},
   "p1" -> {"c1-a12", "enc-p1.m", "958fd0e24a7220fee2f0447e5bbedd04a524c645e1b8a45ba941d70fdeef125f"},
   "E4&E5" -> {"c1-quart", "enc-E4E5.m", "f060d07820ad8afeaa28a5cd40ece57882880de1eba427fdf686b9df8c77b5d4"},
   "E5&E6" -> {"c1-quart", "enc-E5E6.m", "060586839117b1183868d150cbb707c01b67b0ad38f3771aa1231c3f21d4fabd"},
   "p6" -> {"c1-a3", "enc-p6.m", "44618927338508575cd0d5757e204887fdf1209ed283cd0d0e78c0fe646b0c6a"},
   "p7" -> {"c1-a12", "enc-p7.m", "5430b413f1496362804552b4ac0225303d28702650eba553a00f608c80aa5ff6"}|>;
hex[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
enc = <||>;
Do[Module[{fd = fileTab[p], cp, org, aa},
   cp = asmDir <> "final/data/" <> fd[[2]]; org = e7c1Dir <> fd[[1]] <> "/data/" <> fd[[2]];
   chk["A0 " <> p <> ": the frozen copy final/data/" <> fd[[2]] <> " and the agent's file " <> fd[[1]] <> "/data/" <> fd[[2]] <> " both have sha256 " <> StringTake[fd[[3]], 16] <> "...",
    Global`pkgFileExistsQ[cp] && Global`pkgFileExistsQ[org] && hex[cp] === fd[[3]] && hex[org] === fd[[3]]];
   aa = Global`pkgGet[cp];
   If[! AssociationQ[aa], Print["FAIL  A0 ", p, ": the file is not an Association; stop"]; Exit[1]];
   enc[p] = aa], {p, cornerNames}];
stepsData = Global`pkgGet[e7c1Dir <> "c1-pre/data/e7-steps156.m"];
chk["A0: c1-pre's data/e7-steps156.m read (t0 = 5, s0 = 41043/500000, 27 pairs)", AssociationQ[stepsData] && stepsData["t0"] === 5 && stepsData["s0"] === 41043/500000 && Length[stepsData["pairs"]] == 27];

(* ================================================================================================================================ *)
section["A1  each corner file against the corner table; conventions; the first-order logs ell1 (exact)"];
t0 = 5; s0 = 41043/500000;
s0cert[tt0_, ss0_] := (IntegerQ[ss0] || Head[ss0] === Rational) && 0 < ss0 < 1 && Sum[(tt0/2)^k/k!, {k, 0, 60}] > 1/ss0;
chk["A1: s0 = 41043/500000 >= e^{-5/2}: sum_{k<=60} (5/2)^k/k! > 1/s0 (exact; positive terms, so the partial sum is a lower bound of e^{5/2})", s0cert[5, s0]];
userSym[e_] := Union[Cases[e, _Symbol?(Context[#] =!= "System`" &), {0, Infinity}, Heads -> False]];
validEpoly[Ep_, g_] := Module[{sv = userSym[Ep], cr},
   sv === {Global`s} && PolynomialQ[Ep, Global`s] && Ep =!= 0 &&
    (cr = CoefficientRules[Ep, {Global`s}]; AllTrue[cr, (IntegerQ[#[[2]]] || Head[#[[2]]] === Rational) && #[[2]] >= 0 && IntegerQ[#[[1, 1]]] && #[[1, 1]] >= 2 g &])];
QP[x_] := Table[Qv[k] -> Exp[I Pi marks[[k]]/24 - dd[[k]] x], {k, 7}];
rP[x_] := Global`r -> Exp[I Pi/12 - x/2];
ell1Canon[p_, x_] := cor[p]["level"] x + I Pi cor[p]["phaseOverPi"] + (cor[p]["logLamStarCan"] /. rP[x]) + Log[1 + ((cor[p]["c"] /. QP[x]) /. rP[x])];
fileEll1[aa_, x_] := If[Head[aa["ell1"]] === Function, aa["ell1"][x], aa["ell1"] /. Global`t -> x];
canonForm[e_] := Expand[(e /. Log[z_] :> LL[Expand[z]]) /. LL[q_Rational /; q < 1] :> -LL[1/q]];
cAlongS[p_] := Expand[(cor[p]["c"] /. Table[Qv[k] -> Exp[I Pi marks[[k]]/24] Global`s^(2 dd[[k]]), {k, 7}]) /. Global`r -> Exp[I Pi/12] Global`s];
chk["A1: the branch of r: x_3 = <alpha_3, X(t)> = dd_3 t - 2 pi i marks_3/48 = t - i pi/6, and r = e^{-x_3/2} = e^{i pi/12 - t/2}, r^2 = e^{-x_3} = Q_3",
  Expand[-(dd[[3]] tt - 2 Pi I marks[[3]]/48)/2 - (I Pi/12 - tt/2)] === 0 && Expand[2 (I Pi/12 - tt/2) - (I Pi marks[[3]]/24 - dd[[3]] tt)] === 0];
chk["A1: the table: L_p = varpi_p . dd and phi_p/pi = -(varpi_p . marks)/24 for all eight corners (<varpi_p, X(t)> = L_p t + i phi_p exactly)",
  AllTrue[cornerNames, cor[#]["varpi"] . dd === cor[#]["level"] && -(cor[#]["varpi"] . marks)/24 === cor[#]["phaseOverPi"] &]];
chk["A1: the table: exp(log lambda*_can) = lambda* exactly for all eight corners", AllTrue[cornerNames, Expand[Exp[cor[#]["logLamStarCan"]] - cor[#]["lamStar"]] === 0 &]];
Do[Module[{aa = enc[p], ct = cor[p], tg, phOK, dEll, numDev},
   tg = p <> " (label " <> ct["label"] <> ")";
   chk["A1 " <> tg <> ": corner and label as in the table", aa["corner"] === p && aa["label"] === ct["label"]];
   chk["A1 " <> tg <> ": t0 = 5 and s0 = 41043/500000 (the common certified s0)", aa["t0"] === 5 && aa["s0"] === s0];
   chk["A1 " <> tg <> ": Epoly is a nonzero polynomial in the one symbol s with exact non-negative rational coefficients and all exponents >= 2 g_b = " <> ToString[2 ct["g"]],
    validEpoly[aa["Epoly"], ct["g"]]];
   chk["A1 " <> tg <> ": gb = " <> ToString[ct["g"], InputForm] <> " (the table)", aa["gb"] === ct["g"]];
   chk["A1 " <> tg <> ": cb = c_p of the table, exactly: " <> ToString[ct["c"], InputForm], Expand[aa["cb"] - ct["c"]] === 0];
   chk["A1 " <> tg <> ": lamstar = lambda*_p of the table, exactly: " <> ToString[ct["lamStar"], InputForm], Expand[aa["lamstar"] - ct["lamStar"]] === 0];
   If[KeyExistsQ[aa, "logLamStarCan"], chk["A1 " <> tg <> ": logLamStarCan = the table's canonical log of lambda*", canonForm[aa["logLamStarCan"] - ct["logLamStarCan"]] === 0]];
   If[KeyExistsQ[aa, "level"], chk["A1 " <> tg <> ": level = " <> ToString[ct["level"]], aa["level"] === ct["level"]]];
   phOK = Which[KeyExistsQ[aa, "phaseOverPi"], aa["phaseOverPi"] === ct["phaseOverPi"], KeyExistsQ[aa, "phase"], Expand[aa["phase"] - ct["phaseOverPi"] Pi] === 0, True, Missing[]];
   If[! MissingQ[phOK], chk["A1 " <> tg <> ": phase = " <> ToString[ct["phaseOverPi"], InputForm] <> " pi", phOK]];
   If[KeyExistsQ[aa, "QalongPath"], chk["A1 " <> tg <> ": QalongPath is Q_k = e^{i pi marks_k/24 - dd_k t}",
      Expand[((Qv /@ Range[7]) /. aa["QalongPath"] /. Global`t -> tt) - ((Qv /@ Range[7]) /. QP[tt])] === ConstantArray[0, 7]]];
   If[KeyExistsQ[aa, "rAlongPath"], chk["A1 " <> tg <> ": rAlongPath is r = e^{i pi/12 - t/2}", Expand[(Global`r /. aa["rAlongPath"] /. Global`t -> tt) - (Global`r /. rP[tt])] === 0]];
   If[KeyExistsQ[aa, "cbAlongPath"], chk["A1 " <> tg <> ": cbAlongPath is c_p with Q_k = e^{i pi marks_k/24} s^(2 dd_k)", Expand[aa["cbAlongPath"] - cAlongS[p]] === 0]];
   dEll = canonForm[fileEll1[aa, tt] - ell1Canon[p, tt]];
   chk["A1 " <> tg <> ": the file's ell1 is EXACTLY L t + i pi phi + log lambda*_can + Log(1 + c_p(t)) of the table (same Q, r, branches; principal Log)", dEll === 0];
   numDev = Max[Table[Abs[N[fileEll1[aa, x], 60] - N[ell1Canon[p, x], 60]], {x, {5, 6, 10, 20}}]];
   chk["A1 " <> tg <> ": numerical sanity of the same at t = 5, 6, 10, 20 (60 digits): |difference| < 1e-50 (not part of the proof)", numDev < 10^-50]],
  {p, cornerNames}];
t0Asm = Max[enc[#]["t0"] & /@ cornerNames];
chk["A1: t0 := the largest corner t0 = " <> ToString[t0Asm] <> " <= 6 (all eight corners: t0 = 5, s0 = 41043/500000)", t0Asm === 5 && t0Asm <= 6];

(* ================================================================================================================================ *)
section["A2  constants: E_b(t0), Estar_b (E_b(t) <= Estar_b e^{-g_b t}), E_b at t = 6"];
s06 = 49789/1000000;
chk["A2: s0(6) = 49789/1000000 >= e^{-3}: sum_{k<=60} 3^k/k! > 1/s0(6) (exact)", s0cert[6, s06]];
Ebar = <||>; Estar = <||>; E6v = <||>;
Do[Module[{Ep = enc[p]["Epoly"], g = cor[p]["g"], qq},
   Ebar[p] = Ep /. Global`s -> s0;
   qq = Expand[Ep/Global`s^(2 g)];
   chk["A2 " <> p <> ": E_b/s^(2 g_b) is a polynomial in s with non-negative coefficients and exponents >= 0, so E_b(s) <= (E_b(s0)/s0^(2 g_b)) s^(2 g_b) on (0, s0]",
    PolynomialQ[qq, Global`s] && AllTrue[CoefficientRules[qq, {Global`s}], #[[1, 1]] >= 0 && #[[2]] >= 0 &]];
   Estar[p] = Ebar[p]/s0^(2 g);
   E6v[p] = Ep /. Global`s -> s06], {p, cornerNames}];
chk["A2: all values Ebar_b, Estar_b, E_b(s0(6)) are exact non-negative rationals", AllTrue[Join[Values[Ebar], Values[Estar], Values[E6v]], (IntegerQ[#] || Head[#] === Rational) && # >= 0 &]];
Print["  label  corner  g_b   2g_b  leading coeff E_{b,2g}   E_b(5) <= (6 digits up)   Estar_b <= (6 digits up)   E_b(6) <= (6 digits up)"];
Do[Print["  ", StringPadRight[labelOf[p], 6], " ", StringPadRight[p, 7], StringPadRight[ToString[cor[p]["g"], InputForm], 6], StringPadRight[ToString[2 cor[p]["g"]], 6],
   StringPadRight[sfE[Coefficient[enc[p]["Epoly"], Global`s, 2 cor[p]["g"]]], 25], StringPadRight[sfE[upR[Ebar[p], 6]], 26], StringPadRight[sfE[upR[Estar[p], 6]], 27], sfE[upR[E6v[p], 6]]], {p, cornerNames}];
(* the corner files' own stated constants (NOTE lines: not used by the assembly, compared for consistency only) *)
statedTab = {{"C-", "Et0up", "E_b(t0) upper"}, {"C-", "Kbup", "E_b <= K s^5"}, {"C+", "Et0up", "E_b(t0) upper"}, {"C+", "Kbup", "E_b <= K s^5"},
   {"E2&E1", "EbAtT0Upper", "E_b(t0) upper"}, {"E2&E1", "K", "E_b <= K e^{-g t}"}, {"p1", "EbAtT0Upper", "E_b(t0) upper"}, {"p1", "K", "E_b <= K e^{-g t}"},
   {"p7", "EbAtT0Upper", "E_b(t0) upper"}, {"p7", "K", "E_b <= K e^{-g t}"}, {"E4&E5", "K", "Epoly <= K s^(2g)"}, {"E5&E6", "K", "Epoly <= K s^(2g)"},
   {"p6", "Estar", "E <= Estar e^{-7t}"}};
Do[Module[{p = row[[1]], key = row[[2]], v, mine},
   v = enc[p][key];
   mine = If[StringContainsQ[row[[3]], "t0"], Ebar[p], Estar[p]];
   Print["  NOTE (consistency of a stated constant, not a check): ", StringPadRight[p, 6], " ", StringPadRight[key, 12], " (", row[[3]], ") = ", sfE[v], If[v >= mine, "  >= ", "  < "],
    sfE[mine], " (the value for the stored Epoly)", If[v >= mine, "", "   *** the stated constant is BELOW the value of the stored Epoly ***"]]], {row, statedTab}];

(* ================================================================================================================================ *)
section["A3  Step 5: pairwise disjointness of the eight sets D_b(t), t >= 5 (all 28 pairs; real parts, hence all lifts)"];
lev = AssociationThread[cornerNames, cor[#]["level"] & /@ cornerNames];
isC[p_] := MemberQ[{"C-", "C+"}, p];
absLam = <|"C-" -> 1, "C+" -> 1, "E2&E1" -> 1/4, "p1" -> 4/27, "E4&E5" -> 1/4, "E5&E6" -> 4/27, "p6" -> 27/256, "p7" -> 1/4|>;
chk["A3: |lambda*_p| at r = 0 is 1 (C+-), 1/4 (A1), 4/27 (A2), 27/256 (A3); Re log lambda*_can = log|lambda*_p| at A1, A2, A3 and 2 log|1 -+ r| at C+-",
  AllTrue[cornerNames, Abs[cor[#]["lamStar"] /. Global`r -> 0] === absLam[#] &] &&
   AllTrue[Complement[cornerNames, {"C-", "C+"}], Expand[ComplexExpand[Re[cor[#]["logLamStarCan"]]] - Log[absLam[#]]] === 0 || Simplify[ComplexExpand[Re[cor[#]["logLamStarCan"]]] == Log[absLam[#]]] &]];
majS[pp_] := Module[{ex = Expand[pp], cr}, If[ex === 0, 0, cr = CoefficientRules[ex, Join[Array[Qv, 7], {Global`r}]]; Total[Abs[#[[2]]] Global`s^(#[[1]] . Join[2 dd, {1}]) & /@ cr]]];
cbar = AssociationThread[cornerNames, majS[cor[#]["c"]] & /@ cornerNames];
cb0 = Map[(# /. Global`s -> s0) &, cbar];
chk["A3: every cbar_p (|Q_k| = s^(2 dd_k), |r| = s along the path) is a polynomial in s with non-negative rational coefficients and positive exponents; cbar_p(s0) < 1/2 and s0 < 1/2",
  AllTrue[Values[cbar], PolynomialQ[#, Global`s] && AllTrue[CoefficientRules[#, {Global`s}], #[[1, 1]] >= 1 && #[[2]] >= 0 &] &] && AllTrue[Values[cb0], # < 1/2 &] && s0 < 1/2];
delta = Association[Table[p -> cb0[p]/(1 - cb0[p]) + If[isC[p], 2 s0/(1 - s0), 0], {p, cornerNames}]];
expLower[x_] := Sum[x^k/k!, {k, 0, 60}];
logUpper[y_] := If[y == 1, 0, Module[{x = Ceiling[N[Log[y], 30] 10^6 + 1]/10^6}, If[! (expLower[x] > y), Print["FAIL  logUpper: certificate failed for ", y]; Abort[]]; x]];
pairs = Flatten[Table[If[Sort[{cornerNames[[i]], cornerNames[[j]]}] =!= Sort[{"C-", "C+"}],
     Module[{pa, pb, y, uu},
      {pa, pb} = SortBy[{cornerNames[[i]], cornerNames[[j]]}, lev];
      y = absLam[pb]/absLam[pa];
      uu = logUpper[Max[y, 1/y]];
      {<|"a" -> pa, "b" -> pb, "La" -> lev[pa], "Lb" -> lev[pb], "y" -> y, "U" -> uu, "margin" -> (lev[pb] - lev[pa]) t0 - uu - delta[pa] - delta[pb]|>}], {}], {i, 8}, {j, i + 1, 8}], 2];
chk["A3: 27 pairs other than {C-, C+}, all on different levels; each U_ab certified (U = 0 if y = 1, else sum_{k<=60} U^k/k! > max(y, 1/y))",
  Length[pairs] == 27 && AllTrue[pairs, #["La"] < #["Lb"] &] && AllTrue[pairs, If[#["y"] == 1, #["U"] == 0, expLower[#["U"]] > Max[#["y"], 1/#["y"]]] &]];
chk["A3: the 27 margins m_ab = (L_b - L_a) t0 - U_ab - delta_a(s0) - delta_b(s0) equal those of c1-pre's data/e7-steps156.m exactly",
  AllTrue[pairs, Function[pr, Module[{mm = Select[stepsData["pairs"], (#["a"] === pr["a"] && #["b"] === pr["b"]) &]}, Length[mm] == 1 && mm[[1]]["margin"] === pr["margin"]]]]];
Print["  pair (lower -> higher level)      L_a  L_b   margin m_ab    Ebar_a + Ebar_b   slack m_ab - Ebar_a - Ebar_b"];
slackTab = {};
Do[Module[{ss = Ebar[pr["a"]] + Ebar[pr["b"]], sl},
   sl = pr["margin"] - ss; AppendTo[slackTab, sl];
   Print["  ", StringPadRight[pr["a"] <> " (" <> labelOf[pr["a"]] <> ") -> " <> pr["b"] <> " (" <> labelOf[pr["b"]] <> ")", 32], StringPadRight[ToString[pr["La"]], 5], StringPadRight[ToString[pr["Lb"]], 6],
    StringPadRight[sfE[pr["margin"]], 15], StringPadRight[sfE[ss], 18], sfE[sl]];
   chk["A3 level pair " <> pr["a"] <> " / " <> pr["b"] <> ": Ebar_a + Ebar_b < m_ab (exact), so every point of D_b(t) has larger modulus than every point of D_a(t), for all t >= 5", ss < pr["margin"]]],
  {pr, SortBy[pairs, #["margin"] &]}];
Print["  smallest slack over the 27 pairs: ", sfE[Min[slackTab]]];
(* the C pair *)
kc = 9659/10000;
chk["A3 C pair: cos(pi/12) > k = 9659/10000, certified by squaring: cos^2(pi/12) = (2 + sqrt 3)/4, and 4 k^2 - 2 > 0, (4 k^2 - 2)^2 < 3", 4 kc^2 - 2 > 0 && (4 kc^2 - 2)^2 < 3];
chk["A3 C pair: cbar_{C-} = cbar_{C+} = s^3 + s^5 + s^11 = s (s^2 + s^4 + s^10) (a bound of |r (Q2 + Q4 + Q7)|)", Expand[cbar["C-"] - (Global`s^3 + Global`s^5 + Global`s^11)] === 0 && Expand[cbar["C+"] - cbar["C-"]] === 0];
EEc = Expand[(enc["C+"]["Epoly"] + enc["C-"]["Epoly"])/Global`s];
chk["A3 C pair: (E_1 + E_4)/s is a polynomial in s with non-negative coefficients and exponents >= 4, hence non-decreasing on (0, s0]",
  PolynomialQ[EEc, Global`s] && AllTrue[CoefficientRules[EEc, {Global`s}], #[[2]] >= 0 && #[[1, 1]] >= 4 &]];
LBat[x_, ee_] := 4 kc - (4/3) x^2/(1 - x^2) - 2 (x^2 + x^4 + x^10)/(1 - x (x^2 + x^4 + x^10)) - (ee /. Global`s -> x);
chk["A3 C pair: 1 - s0^2 > 0 and 1 - s0 (s0^2 + s0^4 + s0^10) > 0 (the subtracted terms of LB are non-decreasing positive functions of s on (0, s0])", 1 - s0^2 > 0 && 1 - s0 (s0^2 + s0^4 + s0^10) > 0];
LB0 = LBat[s0, EEc];
Print["  C pair: LB(s0) = 4 k - (4/3) s0^2/(1 - s0^2) - 2 (s0^2 + s0^4 + s0^10)/(1 - cb(s0)) - (E_1 + E_4)(s0)/s0 = ", sfE[LB0], " (exact rational)"];
chk["A3 C pair: Re(ell1_1(t) - ell1_4(t)) - E_1(t) - E_4(t) >= LB(s0) s >= (96/25) s > 0 for every t >= 5 (LB(s0) >= 96/25, exact): D_1(t) (C+) lies strictly outside the modulus range of D_4(t) (C-)", LB0 >= 96/25];
chk["A3 C pair: the node agent's stored separation constant is 96/25 in both node files (consistent)", enc["C-"]["separationC"] === 96/25 && enc["C+"]["separationC"] === 96/25];
(* the order by modulus *)
order = SortBy[cornerNames, {lev[#], If[# === "C-", 0, 1]} &];
Print["  order of the eight sets by modulus (increasing), for every t >= 5: ", StringRiffle[(# <> " (" <> labelOf[#] <> ", L = " <> ToString[lev[#]] <> ")") & /@ order, "  <  "]];
chk["A3: all 28 pairs are separated in modulus (27 by levels, the C pair by the node bound): the sets D_b(t), and in the log-plane the sets ell1_b(t) + 2 pi i Z + closed disc(0, E_b(t)), are pairwise disjoint for all t >= 5",
  Length[pairs] + 1 == 28 && AllTrue[pairs, Ebar[#["a"]] + Ebar[#["b"]] < #["margin"] &] && LB0 >= 96/25];
chk["A3 Step 6 constants: E_b(t) <= E_b(5) < 3 < pi for every b (pi > 3: the inscribed regular hexagon has perimeter 6 < 2 pi), so the discs of one label at different lifts are disjoint and Log rho_b is principal",
  AllTrue[Values[Ebar], # < 3 &]];
chk["A3: E_b(5) < 10^-3 for every b (the E6 design criterion); indeed E_b(5) < 10^-4 for every b", AllTrue[Values[Ebar], # < 1/1000 &] && AllTrue[Values[Ebar], # < 1/10000 &]];

(* ================================================================================================================================ *)
section["A4  the combined exact file data/e7-enclosures-t5.m"];
ell1Fun[p_] := Function @@ {Global`t, ell1Canon[p, Global`t]};
labelsOrder = labelOf /@ cornerNames;
statementText = StringJoin[
   "For every t >= t0 = 5 (s = e^{-t/2} <= s0 = 41043/500000, certified >= e^{-5/2}): (a) the eight closed sets D_b(t) = exp(ell1_b(t) + closed disc(0, E_b(t))) ",
   "are pairwise disjoint and each contains exactly one root of D(.; t) = Disc(u(X(t)) - Lambda e_3); these eight roots are all the roots, they are simple, ",
   "and D(Lambda; t) = -27648 prod_b (Lambda - u_b(t)).  (b) The root u_b(t) in D_b(t) depends continuously on t in [5, infinity), and for every continuous ",
   "logarithm ell_b of u_b on [5, infinity) there is an integer N_b with ell_b(t) = ell1_b(t) + 2 pi i N_b + theta_b(t), |theta_b(t)| <= E_b(t) <= E_b(5) < 10^-4, ",
   "and E_b(t) <= Estar_b e^{-g_b t}.  ell1_b(t) = L_b t + i pi phaseOverPi_b + logLamStarCan_b + Log(1 + c_b(t)) (principal Log), Q_k = e^{i pi marks_k/24} s^(2 dd_k), ",
   "r = e^{i pi/12} s.  The eight sets are ordered by modulus: 4 < 1 < 3 < 3' < 2 < 2'' < 2' < 1'.  The values of N_b for the continued logarithms are stage C2."];
encOut = <|
   "note" -> StringJoin["agent c1-asm (E7 large radius, stage C1, asm-a.wls, 7 Oct 2026): the COMBINED EXACT enclosure data of the eight critical values for t >= t0 = 5, ",
     "assembled from the eight corner files (frozen copies in c1-asm/final/data, sha256 under each label's source).  Exact rationals throughout.  ",
     "Epoly: E_b as a polynomial in s = e^{-t/2} (the corner agent's certified polynomial, unchanged).  Et0 = E_b(s0) >= E_b(t) for t >= 5; Estar = Et0/s0^(2 g): ",
     "E_b(t) <= Estar e^{-g t}; Et6 = E_b(s0(6)), s0(6) = 49789/1000000 >= e^{-3}: E_b(t) <= Et6 for t >= 6.  ell1: the first-order log as a Function of t.  ",
     "step5: the 27 level pairs (exact margins, slack) and the C pair (LB(s0) s >= (96/25) s).  The statement: ", statementText],
   "t0" -> 5, "s0" -> s0, "s0Certificate" -> "sum_{k=0}^{60} (5/2)^k/k! > 1/s0 (exact rationals, positive terms): e^{-5/2} < s0",
   "s0at6" -> s06, "s0at6Certificate" -> "sum_{k=0}^{60} 3^k/k! > 1/s0at6: e^{-3} < s0at6",
   "conventions" -> <|"s" -> "s = e^{-t/2}", "path" -> "X(t) = xi + t d, <alpha_k, xi> = -2 pi i marks_k/48, marks = (2,3,4,3,2,1,2), <alpha_k, d> = dd_k = (1,1,1,2,3,4,5)",
     "Q" -> "Q_k = e^{-<alpha_k, X(t)>} = e^{i pi marks_k/24} s^(2 dd_k)", "r" -> "r = e^{-x_3/2} = e^{i pi/12} s, r^2 = Q_3 (x_3 = t - i pi/6)",
     "kappa" -> "kappa_b = e^{<varpi_b, X(t)>} = e^{L_b t + i pi phaseOverPi_b} exactly", "Log" -> "principal",
     "ell1" -> "ell1_b(t) = L_b t + i pi phaseOverPi_b + logLamStarCan_b + Log(1 + c_b(t)); exp(ell1_b) = kappa_b lambda*_b (1 + c_b)",
     "rho" -> "rho_b = u_b/(kappa_b lambda*_b (1 + c_b)), theta_b = Log rho_b, |theta_b| <= E_b(t)",
     "D" -> "D(Lambda; t) = Disc(u(X(t)) - Lambda e_3), degree 8, leading coefficient -27648; D_b(t) = exp(ell1_b(t) + closed disc(0, E_b(t)))"|>,
   "labels" -> labelsOrder, "cornerOfLabel" -> AssociationThread[labelsOrder, cornerNames], "trackerOrder" -> corTab["trackerOrder"],
   "orderByModulus" -> (labelOf /@ order),
   "bounds" -> Association[Table[labelOf[p] -> <|"corner" -> p, "label" -> labelOf[p], "model" -> cor[p]["model"], "arm" -> cor[p]["arm"], "varpi" -> cor[p]["varpi"],
        "level" -> cor[p]["level"], "phaseOverPi" -> cor[p]["phaseOverPi"], "lamstar" -> cor[p]["lamStar"], "logLamStarCan" -> cor[p]["logLamStarCan"],
        "c" -> cor[p]["c"], "cAlongPathS" -> cAlongS[p], "cbar" -> cbar[p], "g" -> cor[p]["g"], "remainderLeading" -> cor[p]["remainderLeading"],
        "Epoly" -> enc[p]["Epoly"], "Et0" -> Ebar[p], "Estar" -> Estar[p], "Et6" -> E6v[p], "Et0Up6" -> upR[Ebar[p], 6], "EstarUp6" -> upR[Estar[p], 6], "Et6Up6" -> upR[E6v[p], 6],
        "ell1" -> ell1Fun[p], "polydisc" -> enc[p]["polydisc"],
        "source" -> <|"agent" -> fileTab[p][[1]], "file" -> fileTab[p][[1]] <> "/data/" <> fileTab[p][[2]], "sha256" -> fileTab[p][[3]], "frozenCopy" -> "c1-asm/final/data/" <> fileTab[p][[2]]|>|>,
       {p, cornerNames}]],
   "step5" -> <|"levelPairs" -> Table[Join[KeyTake[pr, {"a", "b", "La", "Lb", "y", "U", "margin"}], <|"labelA" -> labelOf[pr["a"]], "labelB" -> labelOf[pr["b"]],
        "EbarSum" -> Ebar[pr["a"]] + Ebar[pr["b"]], "slack" -> pr["margin"] - Ebar[pr["a"]] - Ebar[pr["b"]]|>], {pr, pairs}],
     "delta" -> delta, "minSlack" -> Min[slackTab],
     "cPair" -> <|"k" -> kc, "kCertificate" -> "4 k^2 - 2 > 0, (4 k^2 - 2)^2 < 3, cos^2(pi/12) = (2 + sqrt 3)/4", "LBats0" -> LB0, "constant" -> 96/25,
       "statement" -> "Re(ell1_1(t) - ell1_4(t)) - E_1(t) - E_4(t) >= LB(s0) s >= (96/25) s for all t >= 5"|>|>,
   "statement" -> statementText,
   "scripts" -> {"c1-asm/asm-a.wls (this file; logs/asm-a.log)", "c1-node: c1n-a.wls, c1n-b.wls 5 11/10 out (logs/c1n-a.log, c1n-b.log)",
     "c1-a12: a12-a.wls, a12-b.wls 5 (logs/a12-a.log, a12-b-t5.log)", "c1-quart: c1q-a.wls, c1q-b.wls 5 (logs/c1q-a.log, c1q-b-t5.log)",
     "c1-a3: c1a3-a.wls, c1a3-b.wls 5 (logs/c1a3-a.log, c1a3-b.log)", "c1-pre: steps156-a.wls, steps156-b.wls (logs/steps156-a.log, steps156-b.log)"}|>;
If[writeFiles,
  Global`pkgPut[encOut, asmDir <> "data/e7-enclosures-t5.m"];
  Module[{rb = Global`pkgGet[asmDir <> "data/e7-enclosures-t5.m"]},
   chk["A4: data/e7-enclosures-t5.m written and re-read: the eight Epoly, Et0, Estar, c, lamstar agree exactly with the assembly",
    AssociationQ[rb] && AllTrue[cornerNames, Function[p, Module[{bb = rb["bounds"][labelOf[p]]}, Expand[bb["Epoly"] - enc[p]["Epoly"]] === 0 && bb["Et0"] === Ebar[p] &&
          bb["Estar"] === Estar[p] && Expand[bb["c"] - cor[p]["c"]] === 0 && Expand[bb["lamstar"] - cor[p]["lamStar"]] === 0 &&
          canonForm[bb["ell1"][tt] - ell1Canon[p, tt]] === 0]]]]];
  Print["  sha256 of data/e7-enclosures-t5.m: ", hex[asmDir <> "data/e7-enclosures-t5.m"]],
  Print["  (nowrite: data/e7-enclosures-t5.m not written)"]];

(* ================================================================================================================================ *)
section["A5  the compact file: coefficients rounded UP to 8 significant digits, dominance, Step 5 again"];
ndC = 8;
Ecomp = Association[Table[p -> Total[(upR[#[[2]], ndC] Global`s^#[[1, 1]]) & /@ CoefficientRules[enc[p]["Epoly"], {Global`s}]], {p, cornerNames}]];
domOK[Ec_, Ex_] := Module[{rc = CoefficientRules[Ec, {Global`s}], rx = CoefficientRules[Ex, {Global`s}]},
   Sort[rc[[All, 1]]] === Sort[rx[[All, 1]]] && AllTrue[rx, Function[rr, Coefficient[Ec, Global`s, rr[[1, 1]]] >= rr[[2]]]]];
Do[chk["A5 " <> p <> ": the compact E_b has the same exponents and every coefficient >= the exact one (so it dominates E_b for all s > 0), non-negative rationals, exponents >= 2 g_b",
   domOK[Ecomp[p], enc[p]["Epoly"]] && validEpoly[Ecomp[p], cor[p]["g"]]], {p, cornerNames}];
EbarC = Map[(# /. Global`s -> s0) &, Ecomp];
EstarC = Association[Table[p -> EbarC[p]/s0^(2 cor[p]["g"]), {p, cornerNames}]];
chk["A5: with the compact polynomials all 27 level pairs still satisfy Ebar_a + Ebar_b < m_ab (exact)", AllTrue[pairs, EbarC[#["a"]] + EbarC[#["b"]] < #["margin"] &]];
chk["A5: with the compact polynomials the C pair still satisfies LB(s0) >= 96/25 (exact)", LBat[s0, Expand[(Ecomp["C+"] + Ecomp["C-"])/Global`s]] >= 96/25];
chk["A5: with the compact polynomials E_b(5) < 10^-3 for every b", AllTrue[Values[EbarC], # < 1/1000 &]];
compOut = <|
   "note" -> StringJoin["agent c1-asm (E7 stage C1, asm-a.wls, 7 Oct 2026): COMPACT enclosure data, the E7 analogue of E6's asym-enclosures.m.  ",
     "Every coefficient of the certified E_b (data/e7-enclosures-t5.m) is rounded UP to 8 significant digits (same exponents; dominance checked exactly, ",
     "so these E_b are valid enclosure radii as well).  For every label b and every t >= t0 = 5: ell_b(t) = ell1_b(t) + 2 pi i N_b + theta_b(t), ",
     "|theta_b(t)| <= E_b(t) <= Et0Up <= 10^-4, E_b(t) <= EstarUp e^{-g t}; E_b(t) <= Et6Up for t >= 6; E_b(t) = Epoly with s = e^{-t/2}.  ",
     "ell1_b(t) = level t + i pi phaseOverPi + logLamStarCan + Log(1 + c_b(t)) (principal Log), Q_k = e^{i pi marks_k/24} e^{-dd_k t}, marks = (2,3,4,3,2,1,2), ",
     "dd = (1,1,1,2,3,4,5), r = e^{i pi/12} e^{-t/2} (Q_3 = r^2).  The eight sets exp(ell1_b + closed disc(0, E_b)) are pairwise disjoint (by modulus), each contains ",
     "exactly one root of D(.; t), these are all the roots and they are simple.  N_b for the continued logarithms: stage C2 (not in this file)."],
   "t0" -> 5, "s0" -> s0, "roundedTo" -> "8 significant digits, upward", "labels" -> labelsOrder, "cornerOfLabel" -> AssociationThread[labelsOrder, cornerNames],
   "trackerOrder" -> corTab["trackerOrder"], "orderByModulus" -> (labelOf /@ order),
   "level" -> Association[Table[labelOf[p] -> cor[p]["level"], {p, cornerNames}]],
   "phaseOverPi" -> Association[Table[labelOf[p] -> cor[p]["phaseOverPi"], {p, cornerNames}]],
   "logLamStarCan" -> Association[Table[labelOf[p] -> cor[p]["logLamStarCan"], {p, cornerNames}]],
   "c" -> Association[Table[labelOf[p] -> cor[p]["c"], {p, cornerNames}]],
   "cAlongPathS" -> Association[Table[labelOf[p] -> cAlongS[p], {p, cornerNames}]],
   "g" -> Association[Table[labelOf[p] -> cor[p]["g"], {p, cornerNames}]],
   "remainderLeading" -> Association[Table[labelOf[p] -> cor[p]["remainderLeading"], {p, cornerNames}]],
   "ell1" -> Association[Table[labelOf[p] -> ell1Fun[p], {p, cornerNames}]],
   "Epoly" -> Association[Table[labelOf[p] -> Ecomp[p], {p, cornerNames}]],
   "Et0Up" -> Association[Table[labelOf[p] -> upR[EbarC[p], 6], {p, cornerNames}]],
   "EstarUp" -> Association[Table[labelOf[p] -> upR[EstarC[p], 6], {p, cornerNames}]],
   "Et6Up" -> Association[Table[labelOf[p] -> upR[Ecomp[p] /. Global`s -> s06, 6], {p, cornerNames}]],
   "cPairConstant" -> 96/25,
   "source" -> "c1-asm/data/e7-enclosures-t5.m"|>;
If[writeFiles,
  Global`pkgPut[compOut, asmDir <> "data/e7-enclosures-compact-t5.m"];
  Module[{rb = Global`pkgGet[asmDir <> "data/e7-enclosures-compact-t5.m"]},
   chk["A5: data/e7-enclosures-compact-t5.m written and re-read: its Epoly dominate the exact ones, and Et0Up >= E_b(s0), EstarUp >= E_b(s0)/s0^(2 g) for the compact Epoly",
    AssociationQ[rb] && AllTrue[cornerNames, Function[p, Module[{ec = rb["Epoly"][labelOf[p]]}, domOK[ec, enc[p]["Epoly"]] &&
          rb["Et0Up"][labelOf[p]] >= (ec /. Global`s -> s0) && rb["EstarUp"][labelOf[p]] >= (ec /. Global`s -> s0)/s0^(2 cor[p]["g"]) &&
          rb["Et6Up"][labelOf[p]] >= (ec /. Global`s -> s06)]]]]];
  Print["  sha256 of data/e7-enclosures-compact-t5.m: ", hex[asmDir <> "data/e7-enclosures-compact-t5.m"]],
  Print["  (nowrite: the compact file not written)"]];
Print["  label  corner  compact E_b (8 digits, up)"];
Do[Print["  ", StringPadRight[labelOf[p], 6], " ", StringPadRight[p, 7],
   StringRiffle[(sfE[#[[2]]] <> " s^" <> ToString[#[[1, 1]]]) & /@ SortBy[CoefficientRules[Ecomp[p], {Global`s}], #[[1, 1]] &], " + "]], {p, cornerNames}];

(* ================================================================================================================================ *)
section["A6  controls (each must fail the check it targets)"];
ctrl["A6: a wrong first correction (C-: c = +r (Q2 + Q4 + Q7), the C+ one) is rejected by the cb check", Expand[(Global`r (Qv[2] + Qv[4] + Qv[7])) - cor["C-"]["c"]] =!= 0];
ctrl["A6: a wrong critical value (E2&E1: lambda* = +1/4) is rejected by the lamstar check", Expand[1/4 - cor["E2&E1"]["lamStar"]] =!= 0];
ctrl["A6: an ell1 shifted by 2 pi i (another lift convention, E2&E1) is rejected by the exact ell1 check", canonForm[(fileEll1[enc["E2&E1"], tt] + 2 Pi I) - ell1Canon["E2&E1", tt]] =!= 0];
ctrl["A6: an ell1 with Log(1 - c) in place of Log(1 + c) (p1) is rejected by the exact ell1 check",
  canonForm[(fileEll1[enc["p1"], tt] /. Log[z_ /; ! FreeQ[z, tt]] :> Log[2 - z]) - ell1Canon["p1", tt]] =!= 0];
ctrl["A6: an ell1 with the phase convention Q_k = e^{i pi marks_k/12 - dd_k t} (the E6 one) is rejected (p7)",
  canonForm[(cor["p7"]["level"] tt + I Pi cor["p7"]["phaseOverPi"] + cor["p7"]["logLamStarCan"] + Log[1 + (cor["p7"]["c"] /. Table[Qv[k] -> Exp[I Pi marks[[k]]/12 - dd[[k]] tt], {k, 7}])]) - ell1Canon["p7", tt]] =!= 0];
ctrl["A6: an Epoly with an extra term of order 2 g_b - 1 (E4&E5: + s^5) is rejected", ! validEpoly[enc["E4&E5"]["Epoly"] + Global`s^5, cor["E4&E5"]["g"]]];
ctrl["A6: an Epoly with a negative coefficient (p6: - s^17) is rejected", ! validEpoly[enc["p6"]["Epoly"] - Global`s^17, cor["p6"]["g"]]];
ctrl["A6: s0 = 82084/1000000 (below e^{-5/2}) is not certified for t0 = 5", ! s0cert[5, 82084/1000000]];
Module[{pm = First[MinimalBy[pairs, #["margin"] &]]},
  ctrl["A6: with Ebar = m_ab/2 on both corners of the smallest margin (" <> pm["a"] <> ", " <> pm["b"] <> ") the strict separation inequality fails", ! (pm["margin"]/2 + pm["margin"]/2 < pm["margin"])]];
ctrl["A6: the false bound cos(pi/12) > 97/100 is rejected by the squaring certificate", ! (4 (97/100)^2 - 2 > 0 && (4 (97/100)^2 - 2)^2 < 3)];
ctrl["A6: with E_1, E_4 both enlarged by 10 s^5 the C-pair inequality LB(s0) >= 96/25 fails (the check is not vacuous)",
  ! (LBat[s0, Expand[(enc["C+"]["Epoly"] + enc["C-"]["Epoly"] + 20 Global`s^5)/Global`s]] >= 96/25)];
ctrl["A6: a compact E_b whose leading coefficient is rounded DOWN (C-) fails the dominance check",
  ! domOK[Ecomp["C-"] - (Coefficient[Ecomp["C-"], Global`s, 5] - (Coefficient[enc["C-"]["Epoly"], Global`s, 5] - 1/10^9)) Global`s^5, enc["C-"]["Epoly"]]];
ctrl["A6: the label/corner check rejects a swapped C pair (the C+ file read as C-)", ! (enc["C+"]["corner"] === "C-" && enc["C+"]["label"] === cor["C-"]["label"])];

summaryExit[];
