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
(* kr-recheck.wls -- agent v-kraw, 7 Oct 2026: RE-CHECK OF THE STORED FILE data/kraw-squares.m (written by kr-main.wls).
   From the FILE alone (and the pinned coefficient balls): for every t and corner the stored square is centre +- rho in Re and Im (exact),
   the Krawczyk test of kr-main.wls passes again on the stored centre and rho, the Re-intervals at each t are pairwise disjoint, every square
   lies in -pi < Im l < pi (the stored pi bounds are re-checked against the Machin ball), the stored eta/kappa/rstar are upper bounds of the
   recomputed ones, the corner of each square is its level (windows [L t - 3, L t + 1]; C+ the larger Re), the labels are the corner table's.
   TIGHTNESS CONTROL: with rho/8 (same centre) the Krawczyk test fails for every square (the stored squares are within a factor 8 of the
   smallest square this data and arithmetic certify at that centre).  Prints a compact table for the report. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "vt-arith.wl"}]];
T00 = AbsoluteTime[];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T00, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
Print["kr-recheck.wls  ", DateString[], "  ", $Version];
projDir = Global`pkgVProj;
coefFile = projDir <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/data/e7-coef.m";
pinCoef = "2e660f55a14f923347a37dd30f859b9fc7489b2b223e60638181ea8da4944734";
pinArith = "061327625220c84c644ce355010f6c279d99e86114a5c38be5503a0b92859086";
hashOf[f_] := Global`pkgFileHash[f, "SHA256", All, "HexString"];
dataFile = FileNameJoin[{myDir, "data", "kraw-squares.m"}];
Print["data file sha256 ", hashOf[dataFile]];
chk["pinned inputs: coefficient balls " <> pinCoef <> ", vt-arith.wl " <> pinArith,
  hashOf[coefFile] === pinCoef && hashOf[FileNameJoin[{myDir, "vt-arith.wl"}]] === pinArith];
dat = Global`pkgGet[dataFile];
cd = Global`pkgGet[coefFile]; Kst = cd["K"]; Bst = cd["B"];
times = dat["times"]; corners = dat["corners"];
cor = Global`pkgGet[projDir <> "/work/route2e7/lr7/a1/e7-corners.m"];
levelOf = AssociationMap[cor["corners"][#]["level"] &, corners];
chk["file structure: times {5, 11/2, 6, 7, 8, 10, 12, 15, 20}, eight corners per time, labels = the corner table's",
  times === {5, 11/2, 6, 7, 8, 10, 12, 15, 20} && Keys[dat["squares"]] === times && AllTrue[times, Sort[Keys[dat["squares"][#]]] === Sort[corners] &] &&
   AllTrue[corners, dat["labelOf"][#] === cor["corners"][#]["label"] &] &&
   AllTrue[Flatten[Table[Values[dat["squares"][t]], {t, times}]], #["label"] === cor["corners"][#["corner"]]["label"] &]];

coefBalls[t_, B_] := Module[{qb = bExpR[t/2], qi = bExpR[-t/2]},
   Table[Module[{Bm = B[[m + 1]], Km = Kst[[m + 1]], acc, acc2},
     acc = Bm[[Km + 1]];
     Do[acc = bAdd[bMul[acc, qb], Bm[[k + 1]]], {k, Km - 1, 0, -1}];
     If[Km >= 1,
      acc2 = bConj[Bm[[Km + 1]]];
      Do[acc2 = bAdd[bMul[acc2, qi], bConj[Bm[[k + 1]]]], {k, Km - 1, 1, -1}];
      acc = bAdd[acc, bMul[acc2, qi]]];
     acc], {m, 0, 8}]];
krawTest[A_, xc_, rho_] := Module[{e1, pw, aE, fx, fd, cpre, eta, tt, kap, ok},
   e1 = bExp[{xc, 0}];
   If[e1 === $Failed, Print["krawTest: bExp failed"]; Abort[]];
   pw = NestList[bMul[#, e1] &, {1, 0}, 8];
   aE = Table[bMul[A[[m + 1]], pw[[m + 1]]], {m, 0, 8}];
   fx = Fold[bAdd, {0, 0}, aE];
   fd = Fold[bAdd, {0, 0}, Table[bScale[aE[[m + 1]], m], {m, 1, 8}]];
   cpre = bRound[{1/fd[[1]], 0}][[1]];
   eta = bAbsUp[bMul[{cpre, 0}, fx]];
   tt = 3 rho Sum[m^2 bAbsUp[aE[[m + 1]]], {m, 1, 8}];
   kap = bAbsUp[bSub[{1, 0}, bMul[{cpre, 0}, fd]]] + bAbsUp[{cpre, 0}] tt;
   ok = TrueQ[rho > 0 && 12 rho <= 1/2 && eta + 3/2 rho kap < rho];
   <|"ok" -> ok, "eta" -> eta, "kappa" -> kap, "rstar" -> If[ok, eta/(1 - kap), Infinity]|>];
(* plain one-line number formats for the table (printing only) *)
sci[x_] := If[x == 0, "0", Module[{v = N[x, 30], e}, e = Floor[Log10[Abs[v]]]; ToString[NumberForm[v/10^e, {4, 3}]] <> "e" <> ToString[e]]];
fix[x_, d_] := ToString[NumberForm[N[x, 30], {20, d}]];
piB = bPi[]; piLo = Re[piB[[1]]] - piB[[2]]; piHi = Re[piB[[1]]] + piB[[2]];
chk["the stored pi bounds enclose the Machin pi ball: stored lo <= piLo and piHi <= stored hi", dat["piBounds"][[1]] <= piLo && piHi <= dat["piBounds"][[2]]];

section["re-check of every stored square"];
rows = {}; allOK = {}; ctrlCount = 0; ctrlTotal = 0;
Do[Module[{tq = t, A = coefBalls[t, Bst], sq = dat["squares"][t], recs},
   recs = Table[Module[{e = sq[p], xc, kr, kr8, shape, bounds},
      xc = e["centre"][[1]] + I e["centre"][[2]];
      shape = e["reL"] === {e["centre"][[1]] - e["rho"], e["centre"][[1]] + e["rho"]} && e["imL"] === {e["centre"][[2]] - e["rho"], e["centre"][[2]] + e["rho"]} &&
        AllTrue[Join[e["reL"], e["imL"], {e["rho"]}], MatchQ[#, _Integer | _Rational] &] && e["rho"] > 0;
      kr = krawTest[A, xc, e["rho"]];
      kr8 = krawTest[A, xc, e["rho"]/8];
      bounds = kr["ok"] && e["eta"] >= kr["eta"] && e["kappa"] >= kr["kappa"] && e["rstar"] >= kr["rstar"];
      AppendTo[rows, {ToString[tq, InputForm], p, e["label"], e["trackLabel"], fix[e["centre"][[1]], 14], fix[e["centre"][[2]], 14], sci[e["rho"]], fix[kr["eta"]/e["rho"], 3], sci[e["rstar"]], e["M"], sci[e["thetaNum"]], fix[e["thetaOverS2g"], 5]}];
      <|"p" -> p, "shape" -> shape, "ok" -> kr["ok"], "bounds" -> bounds, "fail8" -> ! kr8["ok"], "strip" -> (e["imL"][[1]] > -piLo && e["imL"][[2]] < piLo),
        "level" -> Select[Union[Values[levelOf]], (# tq - 3 <= e["reL"][[1]] && e["reL"][[2]] <= # tq + 1) &], "reL" -> e["reL"], "track" -> (e["trackLabel"] === e["label"])|>], {p, corners}];
   AppendTo[allOK, {tq, recs}];
   Print["  t = ", tq, ": Krawczyk ", Count[recs, _?(#["ok"] &)], "/8, shape ", Count[recs, _?(#["shape"] &)], "/8, stored bounds ", Count[recs, _?(#["bounds"] &)],
     "/8, strip ", Count[recs, _?(#["strip"] &)], "/8, rho/8 fails ", Count[recs, _?(#["fail8"] &)], "/8", tm[]]], {t, times}];
flat = Flatten[allOK[[All, 2]]];
chk["every stored square is exactly centre +- rho in Re and Im (exact rationals, rho > 0)", AllTrue[flat, #["shape"] &]];
chk["the Krawczyk test passes again on every stored square (72): a unique, simple zero of f(l) = D(e^l; t) in each", Length[flat] == 72 && AllTrue[flat, #["ok"] &]];
chk["the stored eta, kappa, rstar are upper bounds of the recomputed ones", AllTrue[flat, #["bounds"] &]];
chk["every stored square lies in -pi < Im l < pi", AllTrue[flat, #["strip"] &]];
chk["at every t the eight stored Re-intervals are pairwise disjoint (all roots, distinct moduli, degree 8 = Length[a] - 1 with a_8 = -27648 exactly)",
  Bst[[9]] === {{-27648, 0}} && AllTrue[allOK, Function[rec, Module[{iv = SortBy[rec[[2]][[All, "reL"]], First]}, AllTrue[Partition[iv, 2, 1], #[[1, 2]] < #[[2, 1]] &]]]]];
chk["every stored corner is the corner of its level (one window each); the C+ square lies to the right of the C- square",
  AllTrue[flat, #["level"] === {levelOf[#["p"]]} &] &&
   AllTrue[allOK, Function[rec, Module[{a = SelectFirst[rec[[2]], #["p"] == "C+" &], b = SelectFirst[rec[[2]], #["p"] == "C-" &]}, a["reL"][[1]] > b["reL"][[2]]]]]];
chk["NUMERICAL: the stored track7 label equals the stored label for every square", AllTrue[flat, #["track"] &]];
ctrl["with half-width rho/8 at the same centre the Krawczyk test fails for every one of the 72 squares (" <> ToString[Count[flat, _?(#["fail8"] &)]] <> " of 72)",
  Count[flat, _?(#["fail8"] &)] == 72];
Module[{e = dat["squares"][5]["C-"], A = coefBalls[5, Bst]},
  ctrl["the stored C- square at t = 5 tested against the t = 11/2 coefficient balls fails (the test reads the time)",
   ! krawTest[coefBalls[11/2, Bst], e["centre"][[1]] + I e["centre"][[2]], e["rho"]]["ok"]]];

section["compact table: t, corner, label, track7 label, Re l, Im l (principal), rho, eta/rho, r*, M (num.), |theta| (num.), |theta|/s^(2g) (num.)"];
Do[Print["  ", StringRiffle[ToString /@ r, "  "]], {r, rows}];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T00, 0.1], " s"];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
