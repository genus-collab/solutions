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
(* loc-b.wls -- agent w5-loc (E7 large radius, workflow 5, task D5), 8 Oct 2026.
   THE EXACT INEQUALITIES OF THE PROOF OF THE LOCATED BOUND (exact rational arithmetic, every bound for all t >= 8):
   B0 certified constants (e^{-4}, e^{-1}, e^{x} bounds by partial sums);
   B1 the last runs at p6 (levels L >= 122 + 1/2, y = |lambda_p6| >= e^{t/2}): the decaying bound |Phi_ij| <= KPhi delta^4 y^{-1/4} from the
      certified chart bounds of LR7D4/d3-a3 (c1, c2, thetaBound) and the A3 root bounds (d3a3-c (a), (e));
   B2 the A3 top density there: |w_i - 1/4| <= Kw y^{-1/4}; B3 Theta_p6 <= 10 delta^4 for y >= 1;
   B4 the C pieces: |w3| <= 34/10 e^{(L - 102) t}, |w3| >= (3/4) e^{-t/2}, Re ell >= 102 t - 0.112, |lambda^ex| >= 0.89;
   B5 the tail bounds at the crossings: D(y) <= K y^{-r} (tops) and D(y) <= K y^{r} (bottoms) on the ranges of S_opt;
   B6 the strip factors on -1/70 < Re h < 0.
   Usage: run-wl-par.sh 300 loc-b.wls *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "loc-lib.wl"}]];
proj = Global`pkgVProj;
lr7d4 = proj <> "/work/route2e7/lr7d4";
e7d5 = (Global`pkgVSP <> "/e7lr5");
Print["loc-b.wls  ", DateString[], "  (w5-loc, D5: the exact inequalities of the located bound)"];
fp6 = lr7d4 <> "/d3-a3/data/local-p6.m"; fC = lr7d4 <> "/d3-node/data/local-C.m"; fRest = e7d5 <> "/w5-rest/data/rest.m";
fBase = lr7d4 <> "/d3-node/data/local-base.m";
Print["  sha256 local-p6.m ", sha256[fp6], "\n  sha256 local-C.m  ", sha256[fC], "\n  sha256 rest.m     ", sha256[fRest], "\n  sha256 local-base.m ", sha256[fBase]];
chk["inputs are the certified versions (sha256 prefixes 4591d587, 955bbaa5, eda05297, a2c3de09)",
  StringStartsQ[sha256[fp6], "4591d587"] && StringStartsQ[sha256[fC], "955bbaa5"] && StringStartsQ[sha256[fRest], "eda05297"] && StringStartsQ[sha256[fBase], "a2c3de09"]];
dp6 = Global`pkgGet[fp6]; dC = Global`pkgGet[fC]; rest = Global`pkgGet[fRest]; base = Global`pkgGet[fBase];

(* ======================================================================================================== *)
section["B0. certified constants"];
expLo[x_, n_: 20] := Sum[x^k/k!, {k, 0, n}];          (* e^x >= expLo for x >= 0 *)
(* e^x <= expHi for 0 <= x <= 1: the partial sum plus the tail x^(n+1)/(n+1)! * e *)
expHi[x_, n_: 20] := Sum[x^k/k!, {k, 0, n}] + 3 x^(n + 1)/(n + 1)!;
eM4 = 18317/10^6;  eM1 = 36788/10^5;
chk["18317/10^6 >= e^{-4} and 36788/10^5 >= e^{-1} (times a partial sum of e^4, e^1 is >= 1)", eM4 expLo[4] >= 1 && eM1 expLo[1] >= 1];
ctrl["18315/10^6 >= e^{-4} is refuted (18315/10^6 * e^4 < 1 by the upper bound of e^4)", 18315/10^6 (expLo[4, 30] + 4^31/31! 60) < 1];
dB = eM4^2;   (* >= e^{-8} >= delta for t >= 8 *)

(* ======================================================================================================== *)
section["B1. the last runs at p6: |Phi_ij| <= KPhi delta^4 y^{-1/4} for y >= e^{t/2} (levels L >= 122 + 1/2), all t >= 8"];
c1F = dp6["chart"]["c1"]; c2F = dp6["chart"]["c2"]; thB = dp6["thetaBound"];
Print["  c1 majorant: ", ts[c1F[Global`y, Global`delta]], "\n  c2 majorant: ", ts[c2F[Global`y, Global`delta]], "\n  thetaBound ", thB, " = ", nf[thB]];
c1max = Coefficient[c1F[Global`y, Global`delta], Global`delta^4];
chk["c1 majorant = c1max delta^4 (independent of y), c1max = 0.36111..", FreeQ[c1F[Global`y, Global`delta], Global`y] && Expand[c1F[Global`y, Global`delta] - c1max Global`delta^4] === 0];
c2terms = List @@ Expand[c2F[Global`y, Global`delta]];
(* term C delta^a y^(-b): after y -> 1/yi it is C delta^a yi^b (run 1 had the sign of b wrong; caught by the reconstruction check) *)
c2data = Table[{tt /. {Global`y -> 1, Global`delta -> 1}, Exponent[tt, Global`delta], Exponent[tt /. Global`y -> 1/Global`yi, Global`yi]}, {tt, c2terms}];
Print["  c2 = sum C delta^a y^(-b): {C, a, b} = ", N[c2data, 6]];
chk["c2 majorant = sum of C delta^a y^-b with C > 0, a >= 8, b >= 1", AllTrue[c2data, (#[[1]] > 0 && #[[2]] >= 8 && #[[3]] >= 1) &] &&
   Expand[Total[(#[[1]] Global`delta^#[[2]] Global`y^-#[[3]]) & /@ c2data] - c2F[Global`y, Global`delta]] === 0];
(* the bounds: y >= e^{t/2} >= e^4; |lam| = y e^{Re theta}, |theta| <= thB;
   m := (y e^{-thB})^{1/4} >= m0 := e^{(4 - thB)/4};  min|u| >= m - 1/4 >= m (1 - 1/(4 m0));  max|u| <= 1 + (y e^{thB})^{1/4} <= y^{1/4} (1/e + eTh4)
   (y^{1/4} >= e), eTh4 >= e^{thB/4}; so X1 = |c1|/min|u| <= c1max eTh4/(1 - 1/(4 m0)) delta^4 y^{-1/4} and
   X2 = |c2| max|u| <= sum C delta^a y^(-b) y^{1/4} (eM1 + eTh4) *)
m0 = expLo[(4 - thB)/4, 12];              (* a lower bound of e^{(4 - thB)/4} *)
eTh4 = expHi[thB/4, 12];                   (* an upper bound of e^{thB/4} *)
A1c = c1max eTh4/(1 - 1/(4 m0));
Print["  m0 >= ", nf[m0], ",  e^{thB/4} <= ", nf[eTh4], ",  X1 <= A1c delta^4 y^{-1/4}, A1c = ", nf[A1c]];
(* X1 at most A1c e^{-32} e^{-1}; X2 y^{1/4}/delta^4 <= sum C delta^{a-4} y^{-b + 1/2} (eM1 + eTh4) with y^{-b+1/2} <= (e^{-1})^{4b - 2} at y >= e^4 *)
X1max = A1c dB^4 eM1;
X2n = Total[Table[d[[1]] dB^(d[[2]] - 4) eM1^(4 d[[3]] - 2) (eM1 + eTh4), {d, c2data}]];   (* >= X2 y^{1/4}/delta^4 *)
X2max = X2n dB^4 eM1;                                                                        (* >= X2 *)
KPhi = 2 A1c/(1 - X1max) + 2 X2n/(1 - X2max);
Print["  X1 <= ", N[X1max, 4], ",  X2 y^{1/4}/delta^4 <= ", N[X2n, 4], ",  X2 <= ", N[X2max, 4], ";  KPhi = ", nf[KPhi]];
chk["the monotonicity used: every term of X2 y^{1/4}/delta^4 has a non-negative delta exponent (a - 4 >= 4) and a negative y exponent (1/2 - b <= -1/2)",
  AllTrue[c2data, (#[[2]] - 4 >= 4 && 1/2 - #[[3]] <= -1/2) &]];
chk["X1, X2 <= 1/2 (so 2 Ups(X) <= 2 X/(1 - Xmax)) and KPhi <= 1: |Phi_ij| <= delta^4 y^{-1/4} at levels L >= 122 + 1/2, all t >= 8",
  X1max <= 1/2 && X2max <= 1/2 && m0 >= 2 && KPhi <= 1];
ctrl["claim 'the root bound applies already from the level 122 (y >= 1)' fails: there |lam| >= e^{-thB} < 1 and m0 = e^{-thB/4} < 2",
  Module[{m0bad = 1/expLo[thB/4, 12]}, ! (m0bad >= 2)]];

(* ======================================================================================================== *)
section["B2. the A3 top density on the last runs: |w_i - 1/4| <= Kw y^{-1/4} for y >= e^{t/2}"];
(* d3a3-c (a): |w_i - 1/4| <= 1/(16 (|lam|^{1/4} - 1)) for |lam| > 1; |lam|^{1/4} >= m >= m0, |lam|^{1/4} - 1 >= (1 - 1/m0) |lam|^{1/4} >= (1 - 1/m0) e^{-thB/4} y^{1/4} *)
Kw = eTh4/(16 (1 - 1/m0));
Print["  Kw = ", nf[Kw]];
chk["Kw <= 1/8: the corner form at the A3 top has density |sum c_i w_i| <= (sum |c_i|) y^{-1/4}/8 on the last runs (sum c_i = 0)", Kw <= 1/8];

(* ======================================================================================================== *)
section["B3. Theta_p6 <= 10 delta^4 for y >= 1 (the stored majorant is decreasing in y)"];
thF = dp6["Theta"][Global`y, Global`delta];
chk["Theta_p6 = A delta^4 + B delta^8/y with A + B dB^4 <= 10", Module[{A = Coefficient[thF, Global`delta^4], B = Coefficient[thF, Global`delta^8/Global`y]},
   Expand[thF - A Global`delta^4 - B Global`delta^8/Global`y] === 0 && A > 0 && B > 0 && A + B dB^4 <= 10]];

(* ======================================================================================================== *)
section["B4. the C pieces: |w3| bounds, the lowest level, |lambda^ex|"];
kap0 = rest["major2"]["kap0"]; nu = 1000682/1000000; KDelta = 216221/50000;
Print["  kap0 = ", nf[kap0], " (|lambda*_t - 1| <= kap0, w5-rest M3);  nu = 1.000682 (|w3 + lambda_C| <= nu for |lambda_C| >= 2, d3-node N2 (b));  KDelta = ", nf[KDelta]];
chk["upper root bound: the certified d3-node value nuAtLam0 (nu at |lambda_C| = Lam0 = 2, t = tD; nu non-increasing in |lambda_C|) is <= 1.000682",
  base["upperRoot"]["Lam0"] == 2 && base["upperRoot"]["nuAtLam0"] <= nu];
(* (i) |lambda_C| <= 2 on the node sheet (|zeta| >= 3/4, w5-rest M4): |r||zeta + 1/zeta| = |1 + r^2 + Delta - lambda_C| <= 3 + e^{-8} + KDelta e^{-12};
   |zeta + 1/zeta| >= |zeta| - 4/3, so |w3| = |r||zeta| <= 3 + e^{-8} + KDelta e^{-12} + (4/3) e^{-4} *)
w3hi = 3 + dB + KDelta eM4^3 + 4/3 eM4;
Print["  |w3| <= ", nf[w3hi], " where |lambda_C| <= 2"];
chk["|w3| <= 3.025 on the C pieces where |lambda_C| <= 2, and |w3| <= |lambda_C| + nu <= 151/100 |lambda_C| where |lambda_C| >= 2", w3hi <= 3025/1000 && 2 + nu <= 151/100 2];
(* (ii) the lowest level: Re ell >= 102 t + log|lambda*_t| - (loop radius) >= 102 t - 0.038 - 4 e^{-4} *)
lowShift = 38/1000 + 4 eM4;
chk["log(1 - kap0) >= -0.038 (e^{-0.038} <= 1 - kap0) and the loops (radius < 4 e^{-t/2} in ell) give Re ell >= 102 t - 0.112 on all C pieces",
  1/expLo[38/1000, 12] <= 1 - kap0 && lowShift <= 112/1000];
chk["hence |w3| <= (34/10) e^{(L - 102) t} on all C pieces (3.025 e^{0.112} <= 3.4; 1.51 <= 3.4) and |w3| >= (3/4) e^{-t/2} (w5-rest M4)",
  3025/1000 expHi[112/1000, 12] <= 34/10];
(* (iii) |lambda^ex| = |lambda_C - Delta_C| >= (1 - kap0) e^{-4 e^{-4}} - KDelta e^{-12} *)
lexLo = (1 - kap0) (1 - 4 eM4) - KDelta eM4^3;
chk["|lambda^ex| >= 0.89 on the C pieces (e^{-x} >= 1 - x)", lexLo >= 89/100];

(* ======================================================================================================== *)
section["B5. the tail bounds at the crossings of S_opt: D(y) <= K y^{-r} at the tops, K y^{r} at the bottoms, on the ranges"];
(* A1 top (4y - 1)^{-1/2} <= (2y)^{-1/2} for y >= 1/2; A2 top 1/(9 (y^{1/3} - 1)) <= y^{-1/3}/(9 (1 - 2^{-1/3})) for y >= 2;
   A1 bottom 2y/(1 - 4y) <= (50/11) y for y <= 7/50; A2 bottom (E6 constants, y <= 1/16) 17/10 y + 57/100 y^{1/2} <= (17/40 + 57/100) y^{1/2};
   A3 bottom (y <= 1/64) 176/149 y + 2/9 y^{1/3} <= (176/149/16 + 2/9) y^{1/3}; C top 67/25/y *)
cbrt2Lo = 125/100;  (* 2^{1/3} >= 1.25 *)
chk["2^{1/3} >= 5/4", cbrt2Lo^3 <= 2];
chk["A1 top: 4y - 1 >= 2y for y >= 1/2", Reduce[Global`yv >= 1/2 && 4 Global`yv - 1 < 2 Global`yv, Global`yv, Reals] === False];
chk["A2 top: y^{1/3} - 1 >= (1 - 4/5) y^{1/3} for y^{1/3} >= 5/4 (y >= 2)", Reduce[Global`zv >= 5/4 && Global`zv - 1 < (1 - 4/5) Global`zv, Global`zv, Reals] === False];
chk["A1 bottom: 2y/(1 - 4y) <= (50/11) y for 0 <= y <= 7/50", 2/(1 - 4 7/50) <= 50/11];
chk["A2 bottom: 17/10 y <= 17/40 y^{1/2} for y <= 1/16", (17/10) (1/16)^(1/2) <= 17/40];
chk["A3 bottom: (176/149) y <= (176/149)(1/64)^{2/3} y^{1/3} = (176/149)/16 y^{1/3} for y <= 1/64", (1/64)^(2/3) == 1/16];
(* the wider ranges used on the box B* (loc-a A7): A1 bottom y <= 1/5: 2y/(1 - 4y) <= 10 y; A2 bottom y <= 1/8 (w5-rest bottomWide:
   |w_1| <= 4 y, |w_{2,3} - 1/2| <= 1.8337 y^{1/2}): 4 y <= 4 (1/8)^{1/2} y^{1/2} <= (3/2) y^{1/2} *)
chk["A1 bottom on y <= 1/5: 2/(1 - 4/5) = 10", 2/(1 - 4/5) == 10];
chk["A2 bottom on y <= 1/8: 4 y <= (3/2) y^{1/2} (since 4 (1/8)^{1/2} <= 3/2) and the WIDE constants of w5-rest are 4 and 1.8337",
  (4)^2 (1/8) <= (3/2)^2 && rest["tails"]["A2"]["bottomWide"]["bigRoot"][1] == 4 && rest["tails"]["A2"]["bottomWide"]["smallRoots"][1] == 18337/10000];
ctrl["claim 'A1 top: 4y - 1 >= 3y for y >= 1/2' fails", Reduce[Global`yv >= 1/2 && 4 Global`yv - 1 < 3 Global`yv, Global`yv, Reals] =!= False];

(* ======================================================================================================== *)
section["B5'. sharpness controls: each certified constant is close to its threshold (the checks are not vacuous)"];
ctrl["claim 'KPhi <= 85/100' fails (KPhi = 0.8576)", ! (KPhi <= 85/100)];
ctrl["claim 'Kw <= 1/10' fails (Kw = 0.1104)", ! (Kw <= 1/10)];
ctrl["claim '|w3| <= 3.02 where |lambda_C| <= 2' fails (bound 3.0248)", ! (w3hi <= 302/100)];
ctrl["claim 'the lowest level is above 102 t - 0.1' fails (shift 0.1113)", ! (lowShift <= 1/10)];
ctrl["claim '|lambda^ex| >= 0.9' fails (bound 0.8925)", ! (lexLo >= 9/10)];
ctrl["claim 'A1 bottom constant 2/(1 - 4 7/50) <= 45/10' fails (= 50/11)", ! (2/(1 - 4 7/50) <= 45/10)];
ctrl["claim 'Theta_p6 <= 9 delta^4 for y >= 1' fails (delta^4 coefficient 28/3)", ! (Coefficient[thF, Global`delta^4] <= 9)];
ctrl["claim 'the A3 root bound gives m0 >= 3' fails (m0 = 2.539)", ! (m0 >= 3)];

(* ======================================================================================================== *)
section["B6. the strip factors on -1/70 < Re h < 0"];
rTops = {1, 1/2, 1/2, 1/3, 1/2, 1/3}; rBots = {1, 1, 1/2, 1, 1/2, 1/3};
chk["r_top - Re h >= 1/3 and r_bot + Re h >= 1/3 - 1/70 = 67/210 > 0 for every crossing (orders at S0..S4, 113 / S0..S4, 116)",
  Min[rTops] == 1/3 && Min[rBots] - 1/70 == 67/210 && 67/210 > 0];
chk["the strip -1/70 < Re h < 0 lies in the splitting strip -1/3 < Re h < 0 and in Omega (min |h| over P_J = 1/3, D2 (e))", 1/70 < 1/3];
ctrl["claim 'the A3 bottom tail converges at Re h = -1/2' fails (r_bot + Re h = 1/3 - 1/2 < 0)", ! (Min[rBots] - 1/2 > 0)];
summaryExit[];
