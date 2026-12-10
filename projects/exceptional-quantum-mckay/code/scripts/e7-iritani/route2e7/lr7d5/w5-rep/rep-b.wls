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
(* rep-b.wls -- agent w5-rep (E7 large radius, workflow 5, stage D part 2), 7 Oct 2026.
   THE CERTIFIED INEQUALITIES OF STEP 1 OF THE SPLITTING (the homotopy) AND OF MAJOR-1, for every t >= 8 and every split set in the
   certified windows W*.  Exact rational arithmetic, outward rounding; every decision exact.
   B0. elementary constants: s8 = 18317/10^6 >= e^{-4}; pi, log 2, log 3, sqrt 2, sqrt 6 enclosures.
   B1. dbar_b >= sup_{t >= 8} |psi_b(t) + theta_b(t)| from the C1 enclosure polynomials (monotone in s = e^{-t/2}).
   B2. the distances of all obstacles from all split lines bounding their region: lower bounds linear in (S, t); positivity on W* for
       t >= 8; the band [113, 116] holds no obstacle.  W* = the d3-asm windows with S2 <= 105 - 1/4, S3 <= 107 - 1/4, S4 <= 110 - 1/4.
   B3. the vertical clearance of the runs on the centre lines of the gaps.
   B4. MAJOR-1: (a) |lambda_C| >= 2 on and above S0 (S0 >= 102 + 1/4); (b) the constants of the C-ray argument (REPORT section 4).
   B5. data/rep.m = data/rep-paths.m (rep-a) + the certified bounds. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "rep-lib.wl"}]];
Print["rep-b.wls  ", DateString[], "  ", $Version];
fPaths = FileNameJoin[{myDir, "data", "rep-paths.m"}];
paths = Global`pkgGet[fPaths];
Print["  data/rep-paths.m sha256 ", sha[fPaths]];
bounds = <||>;

(* =========================================================================================== *)
section["B0. elementary constants"];
chk["s8 = 18317/10^6 >= e^{-4}: s8 * sum_{k<=40} 4^k/k! >= 1 (positive terms, a lower bound of e^4)", s8 expLow[4, 40] >= 1];
eUp[x_, n_] := expLow[x, n] + x^(n + 1)/(n + 1)! /(1 - x/(n + 2));           (* upper bound of e^x, 0 <= x < n + 2 *)
ctrl["18315/10^6 is NOT certified >= e^{-4} (18315/10^6 times an upper bound of e^4 is < 1)", (18315/10^6) eUp[4, 40] < 1];
chk["pi enclosed by Machin's formula with alternating arctan series: piLow < piUp, width < 10^-14", piLow < piUp && piUp - piLow < 10^-14];
chk["log 2, log(3/2) enclosed by atanh series with remainders: widths < 10^-14", log2Up - log2Low < 10^-14 && log32Up - log32Low < 10^-14];
chk["sqrt 2 <= 14142136/10^7 and sqrt 6 >= 24494897/10^7 (exact squares), so sin(pi/12) = (sqrt 6 - sqrt 2)/4 >= sinPi12Low",
  sqrt2Up^2 > 2 && sqrt6Low^2 < 6 && sinPi12Low > 2588/10000];
Print["  numerical sanity only (not a decision): pi in [piLow, piUp] ", piLow <= N[Pi, 30] <= piUp, ";  log 2 ", log2Low <= N[Log[2], 30] <= log2Up,
  ";  log 3 ", log3Low <= N[Log[3], 30] <= log3Up, ";  sin(pi/12) >= low ", N[Sin[Pi/12], 30] >= sinPi12Low];
bounds["constants"] = <|"s8" -> s8, "piLow" -> piLow, "piUp" -> piUp, "log2" -> {log2Low, log2Up}, "log3" -> {log3Low, log3Up}, "logBox" -> logBox,
   "sinPi12Low" -> sinPi12Low|>;

(* =========================================================================================== *)
section["B1. dbar_b >= sup_{t >= 8} |psi_b + theta_b|"];
nonNegPoly[p_] := AllTrue[CoefficientList[Expand[p], Global`s], NonNegative];
chk["the majorants cbar_b(s) (moduli of the coefficients of c_b along the path) and E_b(s) (C1) are polynomials in s with non-negative rational coefficients, hence non-decreasing in s",
  AllTrue[labels, nonNegPoly[cbarPoly[#]] && nonNegPoly[EpolyOf[#]] && AllTrue[CoefficientList[cbarPoly[#], Global`s], Element[#, Rationals] &] &]];
dSupT5 = Association[st2["window"]["dSup"]];
Do[Print["  ", b, ":  cbar = ", cbarPoly[b], ";  E_b(s8) <= ", sci[EpolyOf[b] /. Global`s -> s8], ";  dbar(t >= 8) = ", sci[dbarUp[b]],
   ";  for comparison c3-two's sup_{t >= 5} = ", sci[dSupT5[b]]], {b, labels}];
chk["the arguments of Ups are < 1/2 (cbar_b(s8) and s8), so |Log(1 + z)| <= |z|/(1 - |z|) applies", AllTrue[labels, (cbarPoly[#] /. Global`s -> s8) < 1/2 &] && s8 < 1/2];
dbarTab = Association[Table[b -> dbarUp[b], {b, labels}]];
chk["dbar_b <= 1/25 for every label (C+-: 2 Ups(s) + Ups(s^3 + s^5 + s^11) + E_C; others: Ups(cbar) + E_b)", AllTrue[labels, dbarTab[#] <= 1/25 &]];
lowLog[z_] := z - z^2/(2 (1 - z));          (* |Log(1 + w)| >= |w| - |w|^2/(2 (1 - |w|)) for |w| = z < 1 *)
ctrl["the C term 2 Log(1 -+ r) of psi_C is essential: 2 (|r| - |r|^2/(2(1 - |r|))) at s8 exceeds the bound without it (Ups(cbar_C) + E_C)",
  2 lowLog[s8] > Ups[cbarPoly["1"] /. Global`s -> s8] + (EpolyOf["1"] /. Global`s -> s8)];
bounds["dbar"] = dbarTab;
Print["  largest dbar: ", sci[Max[Values[dbarTab]]], " (C+-);  in units of pi: ", sci[Max[Values[dbarTab]]/piLow]];

(* =========================================================================================== *)
section["B2. distances of the obstacles from the split lines; the windows W*"];
Wstar = <|Global`S0 -> {102 + 1/4, 102 + 7/12}, Global`S1 -> {103, 103 + 11/16}, Global`S2 -> {104, 105 - 1/4}, Global`S3 -> {105, 107 - 1/4},
   Global`S4 -> {107, 110 - 1/4}|>;
Print["  W*: S0 in [102 + 1/4, 102 + 7/12], S1 in (103, 103 + 11/16], S2 in (104, 105 - 1/4], S3 in (105, 107 - 1/4], S4 in (107, 110 - 1/4] (lower ends open except S0)"];
dt = distanceTable[];
(* the bound is (L_p - S) t - |l|up - dbar (lo) or (S - L_p) t + |l|low - dbar (hi): linear in t with slope |L_p - S| > 0 on W*, so its minimum
   over t >= 8 is at t = 8; linear in S, so its minimum over the window is at the end nearest L_p (an open end gives the infimum) *)
minOver[row_] := Module[{ln = row["line"], lo, hi, f},
   f = row["bound"] /. Global`t -> 8;
   If[NumericQ[ln], f, {lo, hi} = Wstar[ln]; Min[f /. ln -> lo, f /. ln -> hi]]];
slopeT[row_] := Module[{ln = row["line"], lo, hi, c},
   c = Coefficient[row["bound"], Global`t];
   If[NumericQ[ln], c, {lo, hi} = Wstar[ln]; Min[c /. ln -> lo, c /. ln -> hi]]];
distRows = Table[Join[KeyDrop[r, {"bound"}], <|"bound" -> r["bound"], "minT8OnWstar" -> minOver[r], "tCoefficientMin" -> slopeT[r]|>], {r, dt}];
Do[Print["  ", r["corner"], " (", r["label"], ") ", r["side"], " line ", r["line"], ":  bound ", r["bound"] /. {Global`t -> "t"},
   "  ->  min over W* at t = 8: ", nd[r["minT8OnWstar"], 6], ";  t-coefficient >= ", r["tCoefficientMin"]], {r, distRows}];
chk["the t-coefficient of every distance bound is >= 0 on W* (the bound is non-decreasing in t, so t = 8 is the worst case); for the open window ends the infimum is used",
  AllTrue[distRows, #["tCoefficientMin"] >= 0 &]];
chk["every obstacle lies at distance > 0 from every split line bounding the region of its corner, for every t >= 8 and every S in W* (minimum " <>
   nd[Min[#["minT8OnWstar"] & /@ distRows]] <> ")", AllTrue[distRows, #["minT8OnWstar"] > 0 &]];
chk["the band [113 t, 116 t] contains no obstacle and its lines are at distance >= 25 from every obstacle (E5&E6 below 113: 3t + log(27/4) - dbar; p6 above 116: 6t - log(256/27) - dbar)",
  AllTrue[Select[distRows, MemberQ[{113, 116}, #["line"]] &], #["minT8OnWstar"] >= 25 &]];
(* the restriction S2, S3, S4 <= next level - 1/4 is necessary at t = 8, not a weakness of the bound: with S2 = 105 - 1/5 the p1 obstacle lies on the
   wrong side of S2 *)
reUpper2 = 105 8 - logBox["log27/4"][[1]] + dbarTab["2"];
ctrl["with S2 = 105 - 1/5 at t = 8 the obstacles of p1 lie LEFT of the line S2 t (Re ell_2 <= 105 t - log(27/4) + dbar < S2 t): the region of p1 would not contain its corner's obstacles",
  reUpper2 < (105 - 1/5) 8];
ctrl["the same for E5&E6 with S4 = 110 - 1/5 and for p7 with S3 = 107 - 1/6 (log 4/8 = 0.173 > 1/6) at t = 8",
  107 8 - logBox["log4"][[1]] + dbarTab["2''"] < (107 - 1/6) 8 && 110 8 - logBox["log27/4"][[1]] + dbarTab["2'"] < (110 - 1/5) 8];
(* the exact admissible upper ends at t = 8 (rational lower bounds of the thresholds): the obstacles of p1, p7, E5&E6 lie right of S2 t, S3 t, S4 t
   for every t >= 8 as soon as 8 (L_p - S) > |l_b|up + dbar_b *)
thr = <|Global`S2 -> rDown[105 - (logBox["log27/4"][[2]] + dbarTab["2"])/8, 6], Global`S3 -> rDown[107 - (logBox["log4"][[2]] + dbarTab["2''"])/8, 6],
   Global`S4 -> rDown[110 - (logBox["log27/4"][[2]] + dbarTab["2'"])/8, 6]|>;
Print["  exact sufficient upper ends (t >= 8): S2 < ", nd[thr[Global`S2], 9], ", S3 < ", nd[thr[Global`S3], 9], ", S4 < ", nd[thr[Global`S4], 9],
  " (rounded down); every other window end of d3-asm is admissible as it stands"];
chk["the W* ends 105 - 1/4, 107 - 1/4, 110 - 1/4 lie below these thresholds; for S0, S1 the whole d3-asm windows are admissible (the minima above include their ends)",
  AllTrue[Keys[thr], Wstar[#][[2]] < thr[#] &]];
bounds["Wstar"] = Wstar; bounds["distances"] = distRows; bounds["thresholdsT8"] = thr;
(* B2b: every region lies in the usable range (pointwise bounds and Cauchy bounds of radius 1/2) of the chart of its corner (LR7D4 data files) *)
d4 = lr7d4;
usable = <|"C" -> {-Infinity, locC["range"]["offsetMaxCauchy"]}, "E2&E1" -> Global`pkgGet[d4 <> "/d3-a12/data/local-E2E1.m"]["range"],
   "p1" -> Global`pkgGet[d4 <> "/d3-a12/data/local-p1.m"]["range"], "p7" -> Global`pkgGet[d4 <> "/d3-a12/data/local-p7.m"]["range"],
   "E4&E5" -> Global`pkgGet[d4 <> "/d3-quart/data/local-E4E5.m"]["rangeS"], "E5&E6" -> Global`pkgGet[d4 <> "/d3-quart/data/local-E5E6.m"]["rangeS"],
   "p6" -> Global`pkgGet[d4 <> "/d3-a3/data/local-p6.m"]["range"]["cauchy"]|>;
wsLo[x_] := If[NumericQ[x], x, Wstar[x][[1]]]; wsHi[x_] := If[NumericQ[x], x, Wstar[x][[2]]];
cover = Table[Module[{R = cRegion[c], lo, hi, offLo, offHi},
    lo = regionLo[R]; hi = regionHi[R];
    offLo = If[lo === -Infinity, -Infinity, wsLo[lo] - cLevel[c]]; offHi = If[hi === Infinity, Infinity, wsHi[hi] - cLevel[c]];
    <|"corner" -> c, "offsets" -> {offLo, offHi}, "usable" -> usable[c], "ok" -> (usable[c][[1]] <= offLo && offHi <= usable[c][[2]])|>], {c, cornerNames}];
Do[Print["  ", r["corner"], ": offsets of its region over W* in ", r["offsets"], ", usable range (Tier S for the quartic corners) ", r["usable"], "  ", r["ok"]], {r, cover}];
chk["for every split set in W* the region of every corner lies in the usable range of its chart (LR7D4: node chart offset <= 7/12; E2&E1, p1, p7, p6 ranges; E4&E5, E5&E6 Tier S)",
  AllTrue[cover, TrueQ[#["ok"]] &]];
ctrl["the coverage check is not vacuous: with S0 = 102 + 1/8 the region of E2&E1 would leave the usable range of its chart", ! (usable["E2&E1"][[1]] <= (102 + 1/8) - 103)];
bounds["chartCoverage"] = cover;

(* =========================================================================================== *)
section["B3. vertical clearance of the runs"];
(* a run on the centre line of a gap of the corner p passes the vertical line of the obstacles of p at height exactly pi away from the leading
   heights of the two adjacent obstacles; the true heights deviate by at most dbar_b *)
clear = Min[piLow - #] & /@ dbarTab;
chk["every run on a gap centre line passes every obstacle of its corner at vertical distance >= pi - dbar_b > 3.1 (all t >= 8)", AllTrue[Values[clear], # > 31/10 &]];
Print["  vertical clearances pi - dbar_b: ", Table[b -> nd[clear[b]], {b, labels}]];
bounds["verticalClearance"] = clear;

(* =========================================================================================== *)
section["B4. MAJOR-1"];
(* (a) above and on S0 *)
chk["(a) S0 >= 102 + 1/4 and t >= 8 give |lambda_C| = e^{(L - 102) t} >= e^{t/4} >= e^2 > 2 at every point of level L >= S0 (sum_{k<=4} 2^k/k! = 7 > 2)",
  expLow[2, 4] > 2];
ctrl["(a) is not vacuous: with S0 = 102 + 1/16 the bound e^{8/16} = e^{1/2} < 2 (upper bound of e^{1/2})", eUp[1/2, 20] < 2];
chk["(a) the node chart covers the C pieces: S0 - 102 <= 7/12 < 31/48 (d3-node N3: every chart root with offset <= 31/48 has |w3| <= e^t/16)",
  7/12 < 31/48 && locC["range"]["offsetMax"] == 31/48];
chk["(a) the upper root of N2(b): Lam0 = 2, nu0 = 1001/1000 (local-base.m), so |w3| >= e^2 - 1001/1000 > 6 > e^{-t/2}/4 on and above S0 (e^2 >= sum_{k<=12} 2^k/k!)",
  locB["upperRoot"]["Lam0"] == 2 && locB["upperRoot"]["nu0"] == 1001/1000 && expLow[2, 12] - 1001/1000 > 6];
(* (b) the C rays *)
chk["KDelta = 216221/50000 (|Delta_C| <= KDelta e^{-3t/2} on the whole node chart) and Keta = 13501/12500 (|zeta_+- -+ 1| <= Keta e^{-t}) as stored by d3-node",
  KDelta == 216221/50000 && Keta == 13501/12500];
m8 = maj1[s8];
Print["  constants at s8: eta = ", sci[m8["eta"]], ", j0 = ", sci[m8["j0"]], ", e0 = ", sci[m8["e0"]], ", a0 = ", sci[m8["a0"]], ", phiMax = ", sci[m8["phiMax"]],
  ", sinLow = ", nd[m8["sinLow"]], ", rho1 = ", sci[m8["rho1"]], ", e1 = ", sci[m8["e1"]], ", 2(e1 + eta) = ", sci[m8["d1sq"]], ", rB = ", m8["rB"]];
condNames = {"condA0", "condPhi", "condOuter", "condRho2", "condFar", "condDisc", "condRoucheB", "condRoucheDeriv", "condCauchyDisc", "condModelInside"};
Do[Print["  ", k, ": ", m8[k]], {k, condNames}];
chk["(b) all conditions of the C-ray argument hold at s = s8, hence (each quantity monotone in s) for every t >= 8: a0 <= 1/2; sin(pi/12) - phiMax > 0; the outer circle; rho(x2) >= rho1; e1 + eta < 1/2; 2(e1 + eta) <= rB^2; the Rouche inequalities on |zeta - sigma| = rB for F - lambda and F'; the Cauchy discs inside the chart; the model root inside |zeta| < R",
  AllTrue[condNames, TrueQ[m8[#]] &]];
mBad = Block[{KDelta = 100 KDelta}, maj1[s8]];
ctrl["(b) is not vacuous: with |Delta_C| 100 times larger some condition fails (" <> StringRiffle[Select[condNames, ! TrueQ[mBad[#]] &], ", "] <> ")",
  ! AllTrue[condNames, TrueQ[mBad[#]] &]];
mBad2 = Module[{m = maj1[s8], rB = 1/10}, rB^2/(1 + rB) - m["e1"] > m["eta"] && 2 (m["e1"] + m["eta"]) <= rB^2];
ctrl["(b) the radius rB = 3/10 is not arbitrary: with rB = 1/10 the disc and Rouche conditions fail", ! mBad2];
(* the conclusion in numbers *)
chk["(b) consequence: along both C rays the canonical node root Z satisfies |Z| > 1 where rho >= rho1 and |Z - sigma| < 3/10 where rho <= rho1, so |w3| = e^{-t/2}|Z| >= (7/10) e^{-t/2} > e^{-t/2}/4",
  7/10 > 1/4 && m8["rB"] == 3/10];
bounds["major1"] = <|"statement" -> "see REPORT.txt section 4", "aboveS0" -> <|"S0min" -> 102 + 1/4, "lambdaCmin" -> "e^2 > 2", "N2b" -> "unique chart root, |w3 + lambda_C| <= 1001/1000"|>,
   "Crays" -> KeyDrop[m8, condNames], "conditions" -> KeyTake[m8, condNames], "KDelta" -> KDelta, "Keta" -> Keta, "wLow" -> "(7/10) e^{-t/2}"|>;

(* =========================================================================================== *)
section["B5. data/rep.m"];
rep = Join[paths, <|"note" -> "agent w5-rep (E7 workflow 5, stage D part 2): the canonical representatives Gamma*_b with the band (rep-a.wls, data/rep-paths.m) and the certified bounds (rep-b.wls): dbar_b (t >= 8), the obstacle distances from the split lines on the windows W*, the vertical clearances, the constants of MAJOR-1.  Definitions and statements: REPORT.txt.",
    "pathsFile" -> <|"file" -> "data/rep-paths.m", "sha256" -> sha[fPaths]|>, "bounds" -> bounds|>];
Global`pkgPut[rep, FileNameJoin[{myDir, "data", "rep.m"}]];
Print["  wrote data/rep.m  sha256 ", sha[FileNameJoin[{myDir, "data", "rep.m"}]]];
summaryExit[];
