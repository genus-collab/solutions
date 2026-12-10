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
(* vr5-rate.wls -- agent v-rev5 (adversarial review of workflow 5), 8 Oct 2026.
   INDEPENDENT RE-COMPUTATION of the E7 rate function rho_S, a*(S), c_S(a) and the optimal box B* of w5-loc, written from the
   STATEMENTS of the reports (w5-rest tail rates, LR7D4 leading-form majorant rates, w5-band band rate, w5-split crossing tails),
   not from w5-loc's code.  Exact rational arithmetic.  Two independent minimisations:
     (M1) candidates = all pairwise intersections of the elementary lines of every term (and the lines, region ends), where every
          piecewise-linear function changes slope; rho_S/(122 - L) and rho_S + a (L - 102) are monotone between them;
     (M2) a brute-force grid of step 1/1680 on [102, 130] (1680 = 2^4 3 5 7) together with the split lines.
   Usage: run-wl-par.sh 300 vr5-rate.wls *)
nP = 0; nF = 0; nC = 0; nCs = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nP++, nF++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, c_] := Module[{ok = TrueQ[c]}, nC++; If[ok, nCs++; nP++, nF++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
Print["vr5-rate.wls  ", DateString[]];

(* ---------- the terms, as functions of the level x (exact) ---------- *)
rBase[x_] := x - 102;
rCub[x_] := Which[x <= 103, 103 - x, x <= 105, Min[(x - 103)/2, (105 - x)/2], True, (x - 105)/3];
rQua[x_] := Which[x <= 104, 104 - x, x <= 110, Min[(x - 104)/2, (110 - x)/2], x <= 122, Min[(x - 110)/3, (122 - x)/3], True, (x - 122)/4];
rQdr[x_] := If[x <= 107, 107 - x, (x - 107)/2];
own = <|"C" -> 1, "E2&E1" -> 1, "E4&E5" -> 2, "p1" -> 1, "p7" -> 5, "E5&E6" -> 3, "p6" -> 4|>;
(* leading-form rates of the stored majorants (LR7D4 Table D3 and the agents' reports; w5-loc proved the full majorants have them) *)
thE21[x_] := Min[1, x - 102, 104 - x];
thE45[x_] := Min[2, x - 102, 107 - x];
thP1[x_] := Min[1, x - 103];  phP1[x_] := Min[1, (x - 103)/2];
thP7[x_] := Min[5, x - 102];
thE56[x_] := Min[3, x - 104, 114 - x];
phE56[x_] := Max[Min[3, 114 - x, (x - 104)/2, (118 - x)/2], Min[(x - 104)/2, (118 - x)/2, (x - 101)/3, (232 - 2 x)/3]];
thP6[x_] := Min[4, x - 114];  phP6[x_] := Min[4, x - 114, (x - 110)/3];
lBar[x_] := 103 - x;  dBar[x_] := 3/2;
bandRate[x_] := Min[(x - 110)/3, (122 - x)/3];  bigRoot[x_] := 122 - x;
(* region terms; bandQ = False replaces the band by the two corner charts meeting at 114 (the LR7D4 gap, E6 scheme): a control *)
regTerms[R_, x_, bandQ_] := Switch[R,
   "C", {1, lBar[x], dBar[x], rCub[x], rQua[x], rQdr[x]},
   "E2&E1", {rBase[x], rQua[x], rQdr[x], own["E2&E1"], thE21[x]},
   "E4&E5", {rBase[x], rCub[x], rQdr[x], own["E4&E5"], thE45[x]},
   "p1", {rBase[x], rQua[x], rQdr[x], own["p1"], thP1[x], phP1[x]},
   "p7", {rBase[x], rCub[x], rQua[x], own["p7"], thP7[x]},
   "E5&E6", {rBase[x], rCub[x], rQdr[x], own["E5&E6"], thE56[x], phE56[x]},
   "band", If[bandQ, {rBase[x], rCub[x], rQdr[x], bandRate[x], bigRoot[x]}, {If[x <= 114, 114 - x, x - 114]}],
   "p6", {rBase[x], rCub[x], rQdr[x], own["p6"], thP6[x], phP6[x]}];
regRho[R_, x_, bq_] := Min[regTerms[R, x, bq]];
regOrder = {"C", "E2&E1", "E4&E5", "p1", "p7", "E5&E6", "band", "p6"};
lines[S_] := Join[S, {113, 116}];
(* crossing tails at line i (Puiseux orders (bottom, top): C (1,1), A1 (1,1/2), A2 (1/2,1/3), A3 (1/3,1/4)); on S0 also the label-3 connector *)
crossT[S_, i_] := Module[{x = lines[S][[i]]}, Switch[i,
    1, {1 (x - 102), 1 (103 - x), Min[103 - x, x - 203/2]},
    2, {(1/2) (x - 103), 1 (104 - x)},
    3, {(1/2) (x - 104), (1/2) (105 - x)},
    4, {(1/3) (x - 105), 1 (107 - x)},
    5, {(1/2) (x - 107), (1/2) (110 - x)},
    6, {(1/3) (x - 110)},
    7, {(1/3) (122 - x), 122 - x}]];
rhoG[S_, x_, bq_] := Module[{ln = lines[S], i},
   i = FirstPosition[ln, x, {0}][[1]];
   If[i > 0,
    Min[regRho[regOrder[[i]], x, bq], regRho[regOrder[[i + 1]], x, bq], rBase[x], rCub[x], rQua[x], rQdr[x], crossT[S, i]],
    Module[{R = Which[x < ln[[1]], "C", x < ln[[2]], "E2&E1", x < ln[[3]], "E4&E5", x < ln[[4]], "p1", x < ln[[5]], "p7", x < 113, "E5&E6",
        x < 116, "band", True, "p6"]}, regRho[R, x, bq]]]];
rhoS[S_, x_] := rhoG[S, x, True];

(* ---------- (M1) candidates: intersections of the elementary lines ---------- *)
elem = {{-102, 1}, {103, -1}, {-103/2, 1/2}, {105/2, -1/2}, {-35, 1/3}, {104, -1}, {-52, 1/2}, {55, -1/2}, {-110/3, 1/3}, {122/3, -1/3},
   {-61/2, 1/4}, {107, -1}, {-107/2, 1/2}, {1, 0}, {2, 0}, {3, 0}, {4, 0}, {5, 0}, {3/2, 0}, {-103, 1}, {-104, 1}, {114, -1}, {59, -1/2},
   {-101/3, 1/3}, {232/3, -2/3}, {-114, 1}, {122, -1}};   (* {a, b}: the line a + b x *)
inter = Union[Flatten[Table[If[elem[[i, 2]] != elem[[j, 2]], {(elem[[j, 1]] - elem[[i, 1]])/(elem[[i, 2]] - elem[[j, 2]])}, {}], {i, Length[elem]}, {j, i + 1, Length[elem]}]]];
cands[S_] := Union[Select[inter, 102 <= # <= 140 &], lines[S], {102, 103, 104, 105, 107, 110, 113, 114, 116, 122, 140}];
aStarG[S_, bq_] := Module[{cs = Select[cands[S], # < 122 &]}, Min[Table[rhoG[S, x, bq]/(122 - x), {x, cs}]]];
aStarOf[S_] := aStarG[S, True];
argAStar[S_] := Module[{cs = Select[cands[S], # < 122 &], m}, m = aStarOf[S]; Select[cs, rhoS[S, #]/(122 - #) == m &]];
cSof[S_, a_] := Min[Table[rhoS[S, x] + a (x - 102), {x, cands[S]}]];

Sopt = {205/2, 311/3, 209/2, 213/2, 217/2};
Print["  S_opt = ", Sopt, ";  candidate points: ", Length[cands[Sopt]]];
rhoLines = rhoS[Sopt, #] & /@ lines[Sopt];
rhoLevels = rhoS[Sopt, #] & /@ {102, 103, 104, 105, 107, 110, 122};
Print["  rho_S at the lines: ", rhoLines, ";  at the levels 102, 103, 104, 105, 107, 110, 122: ", rhoLevels];
chk["(M1) rho_S at the lines (S0..S4, 113, 116) = (1/2, 1/3, 1/4, 1/2, 3/4, 1, 2) and at the levels = (1, 1, 1/2, 1/2, 2/3, 3/2, 4) (w5-loc's values)",
  rhoLines == {1/2, 1/3, 1/4, 1/2, 3/4, 1, 2} && rhoLevels == {1, 1, 1/2, 1/2, 2/3, 3/2, 4}];
aS = aStarOf[Sopt]; arg = argAStar[Sopt];
Print["  (M1) a*(S_opt) = ", aS, " attained at ", arg, ";  min rho_S over the candidates = ", Min[rhoS[Sopt, #] & /@ cands[Sopt]]];
chk["(M1) a*(S_opt) = 1/70, attained only at 209/2; min rho_S = 1/4", aS == 1/70 && arg == {209/2} && Min[rhoS[Sopt, #] & /@ cands[Sopt]] == 1/4];
(* the profile of rho_S between the lines, as stated in w5-loc REPORT 3.3 *)
prof = {{102, 205/2, (103 - #) &}, {205/2, 103, (# - 102) &}, {103, 311/3, (104 - #) &}, {311/3, 104, (# - 103)/2 &}, {104, 209/2, (105 - #)/2 &},
   {209/2, 106, (# - 104)/2 &}, {106, 213/2, (107 - #) &}, {213/2, 108, (# - 105)/3 &}, {108, 217/2, (110 - #)/2 &}, {217/2, 111, (# - 107)/2 &},
   {111, 447/4, (# - 105)/3 &}, {447/4, 113, (114 - #) &}, {113, 122, (# - 110)/3 &}, {122, 140, 4 &}};
profBad = Select[Flatten[Table[{p[[1]], p[[2]], x, rhoS[Sopt, x], p[[3]][x]}, {p, prof}, {x, Range[p[[1]], p[[2]], (p[[2]] - p[[1]])/24]}], 1], #[[4]] =!= #[[5]] &];
If[profBad =!= {}, Print["  profile mismatches: ", Take[profBad, UpTo[10]]]];
chk["(M1) rho_{S_opt} equals the piecewise-linear profile of w5-loc REPORT 3.3 at 25 points of each of its 14 pieces (so it is continuous)", profBad === {}];

(* ---------- (M2) brute force on the grid 1/1680 ---------- *)
grid = Union[Range[102, 130, 1/1680], lines[Sopt]];
gridLo = Select[grid, # < 122 &];
gridRat = Table[rhoS[Sopt, x]/(122 - x), {x, gridLo}];
gridRatio = Min[gridRat];
gridArg = Pick[gridLo, gridRat, gridRatio];
gridMinRho = Min[rhoS[Sopt, #] & /@ grid];
Print["  (M2) grid of ", Length[grid], " points: min rho/(122 - L) = ", gridRatio, " at ", gridArg, ";  min rho = ", gridMinRho];
chk["(M2) the brute-force grid gives the same a* = 1/70 at 209/2 only and min rho_S = 1/4 (no break point missed by (M1))",
  gridRatio == 1/70 && gridArg == {209/2} && gridMinRho == 1/4];

(* ---------- c_S(a) ---------- *)
aList = {0, 1/1000, 1/200, 1/100, 1/71, 1/70, 1/50, 1/30, 1/25, 1/10, 1/8, 1/7, 1/5, 1/3};
cvals = Table[{a, cSof[Sopt, a], Min[1/4 + 5 a/2, 1/3 + 5 a/3, 1/2 + a/2]}, {a, aList}];
Print["  c_S(a) (a, computed, w5-loc formula): ", cvals];
chk["c_S(a) = min(1/4 + 5a/2, 1/3 + 5a/3, 1/2 + a/2) at 14 values of a in [0, 1/3] (w5-loc's formula), = 1/4 + 5a/2 for a <= 1/10",
  AllTrue[cvals, #[[2]] == #[[3]] &] && AllTrue[Select[cvals, #[[1]] <= 1/10 &], #[[2]] == 1/4 + 5 #[[1]]/2 &]];
chk["c_S(a) > 20 a for a in {0, 1/1000, 1/200, 1/100, 1/71} and c_S(1/70) = 20/70",
  AllTrue[Select[cvals, #[[1]] < 1/70 &], #[[2]] > 20 #[[1]] &] && cSof[Sopt, 1/70] == 20/70];
ctrl["the claim c_S(1/50) > 20/50 is refuted (the identification strip ends at a* = 1/70)", ! (cSof[Sopt, 1/50] > 20/50)];
Print["  certified exponents c_S(a) at the LR7/v points a = 1/30, 1/50, 1/25 (h = -1/30, -1/50 + i/20, -1/25 - i/10): ", cSof[Sopt, #] & /@ {1/30, 1/50, 1/25},
  " = ", N[cSof[Sopt, #] & /@ {1/30, 1/50, 1/25}, 4]];

(* ---------- optimality and the box B* ---------- *)
g2[x_] := Min[(x - 104)/2, (105 - x)/2]/(122 - x);
chk["a*(S) <= min((S2-104)/2, (105-S2)/2)/(122 - S2) <= 1/70 for S2 in (104, 105 - 1/4], with equality only at 209/2 (exact Reduce)",
  g2[209/2] == 1/70 && Reduce[(xx - 104)/2 > (122 - xx)/70 && xx <= 209/2, xx, Reals] === False &&
   Reduce[(105 - xx)/2 > (122 - xx)/70 && xx >= 209/2, xx, Reals] === False];
boxLo = {7262/71, 3727/36, 209/2, 7716/73, 1289/12}; boxHi = {1231/12, 1659/16, 209/2, 427/4, 1864/17};
corners = Tuples[Transpose[{boxLo, boxHi}]];
aCorners = Union[aStarOf /@ corners];
Print["  a*(S) at the ", Length[corners], " corner tuples of B*: ", aCorners];
chk["a*(S) = 1/70 at every corner of the box B* (with S2 = 209/2)", aCorners == {1/70}];
mids = Table[boxLo + (boxHi - boxLo) k/7, {k, 0, 7}];
chk["a*(S) = 1/70 at 8 points of the main diagonal of B*", Union[aStarOf /@ mids] == {1/70}];
epsO = 1/1000;
outside = {ReplacePart[Sopt, 1 -> boxLo[[1]] - epsO], ReplacePart[Sopt, 2 -> boxLo[[2]] - epsO], ReplacePart[Sopt, 4 -> boxLo[[4]] - epsO],
   ReplacePart[Sopt, 5 -> boxLo[[5]] - epsO], ReplacePart[Sopt, 5 -> boxHi[[5]] + epsO], ReplacePart[Sopt, 3 -> 209/2 + epsO], ReplacePart[Sopt, 3 -> 209/2 - epsO]};
aOut = aStarOf /@ outside;
Print["  a*(S) just outside the faces of B* that are not ends of W*: ", aOut, " = ", N[aOut, 5]];
chk["a*(S) < 1/70 just outside every face of B* that is not an end of W* (7 points)", AllTrue[aOut, # < 1/70 &]];
Shalf = {205/2, 207/2, 209/2, 106, 217/2};
Print["  a*(halfway splits ", Shalf, ") = ", aStarOf[Shalf]];
chk["a* of the halfway splits = 1/74 (w5-loc)", aStarOf[Shalf] == 1/74];
aNoBand = aStarG[Sopt, False];
Print["  without the band (E5&E6 and p6 charts meeting at 114, rates 114 - L and L - 114): a* = ", aNoBand];
ctrl["the claim 'a* = 1/70 holds without the band' is refuted: with the two corner charts meeting at 114 the rate vanishes there and a* = 0",
  aNoBand == 0];

Print[""]; Print["=== SUMMARY  checks: ", nP, " passed, ", nF, " failed;  controls: ", nCs, " of ", nC, " detected"];
If[nF == 0 && nCs == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
