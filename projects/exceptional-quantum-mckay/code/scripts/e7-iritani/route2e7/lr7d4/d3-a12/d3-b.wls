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
(* d3-b.wls [search] -- agent d3-a12 (E7 stage D part 1, workflow 4): CERTIFIED local bounds at the corners E2&E1, p1, p7, for all
   t >= tD = 8, the E7 analogue of lem:E6Ilocal (b) (the part used by these charts), (c) and lem:E6IL.
   Every inequality that is claimed is decided in exact rational arithmetic (evUp/evLo of d3lib.wl: exact substitution of rational
   bounds, outward rounding); no floating-point number enters a decision.

   B0  constants: eB = 1832/10^5 >= e^{-4}, eBlo = 18315/10^6 <= e^{-4}, K6 >= e^{1/6}, e^{1/2} <= 33/20; the y-enclosures.
   B1  inputs and majorants: structure of the Levi form (integer coefficients, Q-exponents >= 0, every monomial of R_i contains Q3),
       sigma_i - 1 with non-negative integer coefficients; the tidied majorants dominate the raw ones for delta <= eB^2.
   B2  the monotone grammar (d3lib.wl) of every bound function and validity quantity on the widened range of its chart: proves that each
       is non-increasing in t at fixed offset, non-decreasing in delta at fixed y, and monotone in y term by term.
   B3  the boxes: each widened range is covered by boxes [s1, s2] of width 1/64 (and a last box [sTop, oo) for p1, p7); on every box all
       validity conditions and Theta <= 1/3 are certified at t = 8 (hence for all t >= 8 by B2).  Controls: each finite end moved past
       the certified one by 1/64 fails (certified LOWER bound of the majorant at that point, t = 8, above its threshold).
   B4  the leading form (first correction): theta = thetaLead + O2 with |O2| <= Theta2, Theta2 of second order (exact series check),
       thetaLead(lambdaStar) = -c_p to first order (exact; c_p from LR7/a1).  Controls: a wrong first-order part of a1 (or g) makes Theta2
       first order; a wrong c_p leaves a first-order term.
   B5  Cauchy bounds, the t-independent bounds, and the data files data/local-<corner>.m.
   F1  the colliding pairs along the ranges (C1 review finding F1), and the link with the C1 fixed points (read from LR7C1/c1-a12/data).
   With the argument "search" the script only searches the range ends (on the 1/64 grid) and prints them. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "d3lib.wl"];
Global`pkgGet[myDir <> "d3charts.wl"];
searchMode = Length[$ScriptCommandLine] >= 2 && MemberQ[{"search", "searchwide"}, $ScriptCommandLine[[2]]];
searchWide = Length[$ScriptCommandLine] >= 2 && $ScriptCommandLine[[2]] === "searchwide";
Print["d3-b.wls  ", DateString[], If[searchMode, "   SEARCH MODE (no certification, no data files)" <>
    If[searchWide, ", RELAXED thresholds Theta <= 1/2, xPhi <= 3/4 (information only)", ""], ""]];

tD = 8; eB = 1832/10^5; eBlo = 18315/10^6; mcap = 12; dBt = eB^2; hBox = 1/64;
(* the certified ranges (widened ranges R~ of the pointwise bounds; found by the search mode, fixed here) *)
rangeW = <|"E2&E1" -> {-13/16, 3/4}, "p1" -> {-125/64, Infinity}, "p7" -> {-77/16, Infinity}|>;
sTop = <|"p1" -> 1, "p7" -> -2|>;

(* ================= B0 ================= *)
section["B0  constants"];
chk["eB = 1832/10^5 >= e^{-4} = e^{-tD/2} (eB times a lower bound of e^4 is >= 1)", eB expBounds[4][[1]] >= 1];
ctrl["eB' = 1830/10^5 is not >= e^{-4}", ! (1830/10^5 expBounds[4][[1]] >= 1)];
chk["eBlo = 18315/10^6 <= e^{-4} (eBlo times an upper bound of e^4 is <= 1)", eBlo expBounds[4][[2]] <= 1];
chk["K6 = 11814/10000 >= e^{1/6}", K6 >= expBounds[1/6][[2]]];
ctrl["1181/1000 is not >= e^{1/6}", ! (1181/1000 >= expBounds[1/6][[1]])];
chk["33/20 >= e^{1/2} (the Cauchy discs: y e^{+-1/2})", 33/20 >= expBounds[1/2][[2]]];
Module[{ok = True, b},
  Do[b = yBox[s, tD]; ok = ok && b[[1]] <= b[[2]] && (b[[2]] - b[[1]]) <= 10^-25 b[[2]] &&
      Element[Sqrt[b[[1]]], Rationals] && Element[Sqrt[b[[2]]], Rationals], {s, {-309/64, -127/64, -53/64, 0, 3/4, 1}}];
  chk["y-enclosures: ylo <= e^{8 s} <= yhi with relative width <= 1e-25, both squares of rationals (sample offsets)", ok]];
Module[{b = expBounds[8 (-53/64)], yb = yBox[-53/64, tD]},
  chk["y-enclosure consistency: yBox[s] contains the direct enclosure of e^{8 s} (s = -53/64)", yb[[1]] <= b[[1]] && b[[2]] <= yb[[2]]]];

(* ================= B1 ================= *)
section["B1  inputs and majorants"];
buildBase[mcap, dBt];
Module[{okInt = True, okQ = True, okQ3 = True, okW = True, cr},
  Do[cr = CoefficientRules[RW[[i]], majVars];
    okInt = okInt && AllTrue[cr[[All, 2]], IntegerQ];
    okQ = okQ && AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &];
    okQ3 = okQ3 && AllTrue[cr[[All, 1]], #[[10]] >= 1 &], {i, 7}];
  okW = AllTrue[Range[7], PolynomialQ[RW[[#]], majVars] &];
  chk["H1 structure: every R_i is a polynomial in (a1, a2, b3, b2, b1, g, 1/w3, Q) with integer coefficients and non-negative exponents", okInt && okQ && okW];
  chk["H1 structure: every monomial of every R_i contains Q3 (alpha_3-grade >= 1)", okQ3]];
Module[{ok = True, cr},
  Do[cr = CoefficientRules[sigE[[i]] - 1, QQ]; ok = ok && AllTrue[cr[[All, 2]], IntegerQ[#] && # > 0 &] && ! MemberQ[cr[[All, 1]], {0, 0, 0, 0, 0, 0, 0}], {i, 7}];
  chk["sigma_i - 1 has positive integer coefficients and no constant term (i = 1..7)", ok]];
(* tidying dominance: for every raw term K dl^a YY^n, its image K dB^(a - min(a, mcap)) at (min(a, mcap), n), summed, is <= the tidied coefficient *)
tidyDom[raw_, tid_] := Module[{cr = If[Expand[raw] === 0, {}, CoefficientRules[Expand[raw], {dl, YY}]], crt, need},
   crt = Association[If[Expand[tid] === 0, {}, Rule @@@ CoefficientRules[Expand[tid], {dl, YY}]]];
   need = Merge[Map[{Min[#[[1, 1]], mcap], #[[1, 2]]} -> #[[2]] dBt^(#[[1, 1]] - Min[#[[1, 1]], mcap]) &, cr], Total];
   AllTrue[Keys[need], KeyExistsQ[crt, #] && need[#] <= crt[#] &] && AllTrue[Values[crt], # >= 0 &]];
chk["tidied majorants dominate the raw ones for 0 < delta <= eB^2 (S_j, M_j, lip_j, S3, M3, S1', S2', S7')",
  AllTrue[Range[6], tidyDom[rawM["S"][[#]], SjM[[#]]] && tidyDom[rawM["M"][[#]], MjM[[#]]] && tidyDom[rawM["L"][[#]], LjM[[#]]] &] &&
   tidyDom[rawM["S3"], S3M] && tidyDom[rawM["M3"], M3M] && tidyDom[rawM["S1p"], S1pM] && tidyDom[rawM["S2p"], S2pM] && tidyDom[rawM["S7p"], S7pM]];
ctrl["a tidied majorant with its dl^12 coefficient lowered by 1% does not dominate (S3)",
  ! tidyDom[rawM["S3"], S3M - (1/100) Coefficient[S3M, dl, 12] dl^12]];
Print["  delta-orders (raw): S_j ", dlOrder /@ rawM["S"], ", S3 ", dlOrder[rawM["S3"]], ", S1' ", dlOrder[rawM["S1p"]], ", S2' ", dlOrder[rawM["S2p"]],
  ", S7' ", dlOrder[rawM["S7p"]], ";  M_j at Y = 0: ", dlOrder[# /. YY -> 0] & /@ rawM["M"], ", M3 at Y = 0: ", dlOrder[rawM["M3"] /. YY -> 0]];
chk["first-order parts: sigma_1 - 1 - Q1, sigma_2 - 1 - Q2 have delta-order >= 2 and sigma_7 - 1 - Q7 has delta-order >= 6 (exact)",
  dlOrder[rawM["S1p"]] >= 2 && dlOrder[rawM["S2p"]] >= 2 && dlOrder[rawM["S7p"]] >= 6];

(* ================= charts ================= *)
chs = <|"E2&E1" -> chartE2E1[], "p1" -> chartP1[], "p7" -> chartP7[]|>;
(* F1 conditions (colliding pairs), added to the validity lists:
   E2&E1: at a collision e2 = e3 = a1 (1 - vB)/2, so |e2|/|e1| <= (1 + e1) tau/(2 (1 - e1)(1 - tau)) =: pairSmall <= 1/2;
   p1:    at lamEx = 4/27 the double root v = 2/3 and the simple root -1/3: |2 sA/3 + c| > |-sA/3 + c| iff |sA| > 6|c| <= 6 C/(1 - 3A) =: pairLarge <= 1/2. *)
Module[{ch = chs["E2&E1"]}, ch["valid"]["pairSmall"] = {(1/2) (1 + ch["aux"]["e1"]) ch["aux"]["tau"] Inv1m[ch["aux"]["e1"]] Inv1m[ch["aux"]["tau"]], 1/2}; chs["E2&E1"] = ch];
Module[{ch = chs["p1"]}, ch["valid"]["pairLarge"] = {6 ch["aux"]["C"] Inv1m[3 ch["aux"]["A"]], 1/2}; chs["p1"] = ch];

(* ================= B2 ================= *)
section["B2  the monotone grammar of every bound function on its widened range"];
Do[Module[{ch = chs[nm], rng = rangeW[nm], exprs, ok},
   exprs = Join[Values[ch["valid"]][[All, 1]], {ch["Theta2"]}, If[KeyExistsQ[ch, "PhiBar"], {ch["PhiBar"]}, {}], Values[ch["aux"]]];
   monoBad = {};
   ok = AllTrue[exprs, monoCheck[#, rng] &];
   chk[nm <> ": every bound function and validity quantity is a monotone expression on the widened range " <> ToString[rng, InputForm] <>
     " (" <> ToString[Length[exprs]] <> " expressions): non-increasing in t at fixed offset, non-decreasing in delta at fixed y, monotone in y term by term", ok];
   If[! ok, Print["   offending: ", Short[monoBad, 5]]];
   If[rng[[2]] === Infinity, chk[nm <> ": no bound function contains y with a positive exponent (needed for the last box [sTop, oo))", AllTrue[exprs, FreeQ[#, yP] &]]]],
  {nm, Keys[chs]}];
ctrl["the grammar rejects a bound with a separated factor y^{-1/2} (increasing in t at negative offsets): yM^(1/2) Ups[ep^2] on [-1, 1]",
  ! monoCheck[yM^(1/2) Ups[ep^2], {-1, 1}]];
ctrl["the grammar rejects the E2&E1 Theta on a range reaching offset 1 + 1/8 (the leaf delta y increases in t there)",
  ! monoCheck[chs["E2&E1"]["Theta"], {-53/64, 9/8}]];

(* ================= B3 ================= *)
yBoxM[s_] := yBoxM[s] = yBox[s, tD];
boxRulesUp[s1_, s2_] := {ep -> eB, yP -> If[s2 === Infinity, 0, yBoxM[s2][[2]]], yM -> 1/yBoxM[s1][[1]]};
pointRulesLo[s_] := {ep -> eBlo, yP -> yBoxM[s][[1]], yM -> 1/yBoxM[s][[2]]};
evalBox[ch_, s1_, s2_] := Module[{r = boxRulesUp[s1, s2], out = <||>},
   Do[out[kq] = evUp[ch["valid"][kq][[1]], r], {kq, Keys[ch["valid"]]}];
   out["Theta2"] = evUp[ch["Theta2"], r];
   If[KeyExistsQ[ch, "PhiBar"], out["PhiBar"] = evUp[ch["PhiBar"], r]];
   out];
boxPassQ[ch_, vals_] := AllTrue[Keys[ch["valid"]], (vals[#] =!= Infinity && vals[#] <= ch["valid"][#][[2]]) &];
failNames[ch_, vals_] := Select[Keys[ch["valid"]], ! (vals[#] =!= Infinity && vals[#] <= ch["valid"][#][[2]]) &];
evalPointLo[ch_, s_] := Module[{r = pointRulesLo[s], out = <||>}, Do[out[kq] = evLo[ch["valid"][kq][[1]], r], {kq, Keys[ch["valid"]]}]; out];

If[searchMode,
  section["SEARCH of the range ends (grid 1/64, boxes of width 1/64, t = 8)"];
  If[searchWide,
   Do[Module[{ch = chs[nm]}, ch["valid"]["Theta"] = {ch["valid"]["Theta"][[1]], 1/2};
      If[nm === "p1", ch["valid"]["xPhi"] = {ch["valid"]["xPhi"][[1]], 3/4}]; chs[nm] = ch], {nm, Keys[chs]}]];
  Do[Module[{ch = chs[nm], s, last, vals, start},
     start = Switch[nm, "E2&E1", -1/2, "p1", -3/2, "p7", -4];
     s = start; last = None;
     While[s > start - 2, vals = evalBox[ch, s, s + hBox]; If[boxPassQ[ch, vals], last = s; s = s - hBox, Break[]]];
     Print["  ", nm, ": lowest passing box [", last, ", ", last + hBox, "] = [", N[last], ", ...]; failing box below fails ", failNames[ch, vals],
      "  Theta there ", sci[vals["Theta"]]];
     Print["     point lower bounds at ", last - hBox, ": Theta >= ", sci[evalPointLo[ch, last - hBox]["Theta"]], ";  at ", last - 2 hBox, ": ",
      sci[evalPointLo[ch, last - 2 hBox]["Theta"]]];
     If[nm === "E2&E1",
      s = 1/2; last = None;
      While[s < 3/2, vals = evalBox[ch, s - hBox, s]; If[boxPassQ[ch, vals], last = s; s = s + hBox, Break[]]];
      Print["  ", nm, ": highest passing box [", last - hBox, ", ", last, "] = [..., ", N[last], "]; failing box above fails ", failNames[ch, vals],
       "  Theta there ", sci[vals["Theta"]]];
      Print["     point lower bounds at ", last + hBox, ": Theta >= ", sci[evalPointLo[ch, last + hBox]["Theta"]], ";  at ", last + 2 hBox, ": ",
       sci[evalPointLo[ch, last + 2 hBox]["Theta"]]]]], {nm, Keys[chs]}];
  Print[""]; Print["SEARCH DONE"]; Exit[0]];

section["B3  the boxes (t = 8; all t >= 8 by B2)"];
boxResults = <||>;
Do[Module[{ch = chs[nm], rng = rangeW[nm], boxes, res, allOK, maxima, nB},
   boxes = If[rng[[2]] === Infinity,
     Append[Table[{s, s + hBox}, {s, rng[[1]], sTop[nm] - hBox, hBox}], {sTop[nm], Infinity}],
     Table[{s, s + hBox}, {s, rng[[1]], rng[[2]] - hBox, hBox}]];
   nB = Length[boxes];
   res = Table[evalBox[ch, b[[1]], b[[2]]], {b, boxes}];
   allOK = AllTrue[res, boxPassQ[ch, #] &];
   maxima = Association[Table[k -> Max[Lookup[#, k] & /@ res], {k, Keys[res[[1]]]}]];
   boxResults[nm] = <|"boxes" -> boxes, "res" -> res, "max" -> maxima|>;
   chk[nm <> ": all " <> ToString[nB] <> " boxes covering the widened range " <> ToString[rng, InputForm] <>
     " satisfy every validity condition and Theta <= 1/3 (t = 8, exact)", allOK];
   If[! allOK, Print["   failing boxes: ", Select[Transpose[{boxes, res}], ! boxPassQ[ch, #[[2]]] &][[All, 1]]]];
   Print["   max over the boxes: ", KeyValueMap[#1 -> sci[#2] &, maxima]];
   Print["   end boxes: lower ", KeyValueMap[#1 -> sci[#2] &, KeyTake[res[[1]], {"Theta", "q", "Xb", "xPhi", "tau", "beta"}]],
    ";  upper ", KeyValueMap[#1 -> sci[#2] &, KeyTake[res[[-1]], {"Theta", "q", "Xb", "xPhi", "tau", "beta"}]]];
   Print["   the upper node root on the whole range: |w3 + lambda_C| <= nu <= ", sci[evUp[ch["common"]["nu"], boxRulesUp[rng[[1]], rng[[1]] + hBox]]],
    " (nu decreases in y; lower-end box);  |u_j - 1| <= ", sci /@ Table[evUp[ch["common"]["e"][[j]], boxRulesUp[rng[[1]], rng[[1]] + hBox]], {j, 6}],
    " (a1, a2, b3, b2, b1, g)"];
   (* controls: the finite ends moved past the certified ones by 1/64 fail (certified lower bounds of the majorant at the point, t = 8) *)
   Module[{pt = evalPointLo[ch, rng[[1]] - hBox], fl},
     fl = Select[Keys[ch["valid"]], (pt[#] === Infinity || pt[#] > ch["valid"][#][[2]]) &];
     ctrl[nm <> ": the lower end moved past the certified one, to " <> ToString[rng[[1]] - hBox, InputForm] <>
       ", fails at t = 8: " <> ToString[fl] <> " (Theta >= " <> sci[pt["Theta"]] <> ", certified lower bound)", fl =!= {}]];
   If[rng[[2]] =!= Infinity,
    Module[{pt = evalPointLo[ch, rng[[2]] + hBox], fl},
     fl = Select[Keys[ch["valid"]], (pt[#] === Infinity || pt[#] > ch["valid"][#][[2]]) &];
     ctrl[nm <> ": the upper end moved past the certified one, to " <> ToString[rng[[2]] + hBox, InputForm] <>
       ", fails at t = 8: " <> ToString[fl] <> " (Theta >= " <> sci[pt["Theta"]] <> ", certified lower bound)", fl =!= {}]]]],
  {nm, Keys[chs]}];

(* ================= B4 ================= *)
section["B4  the leading form of theta_p (first correction) and the second-order majorant Theta2"];
Do[Module[{ch = chs[nm], r, ser, ser2, row, lamS, cP, lead},
   r = ch["ownRate"];
   ser = Collect[Expand[Normal[Series[toAnalytic[ch["Theta"]], {ep, 0, 2 r + 1}]]], ep, Simplify];
   ser2 = Normal[Series[toAnalytic[ch["Theta2"]], {ep, 0, 2 r + 3}]];
   Print["  ", nm, ": Theta = ", InputForm[ser], " + O(delta^", r + 1, ");  Theta2 = ", InputForm[Collect[Expand[ser2], ep, Simplify]], " + O(delta^", r + 2, ")"];
   chk[nm <> ": Theta2 is of second order at fixed y: its expansion vanishes to order delta^" <> ToString[r] <> " (exact series)",
    Normal[Series[toAnalytic[ch["Theta2"]], {ep, 0, 2 r + 1}]] === 0];
   chk[nm <> ": Theta is of the own rate " <> ToString[r] <> " at fixed y: its expansion vanishes below delta^" <> ToString[r] <> " and not at delta^" <> ToString[r],
    Normal[Series[toAnalytic[ch["Theta"]], {ep, 0, 2 r - 1}]] === 0 && ! (Normal[Series[toAnalytic[ch["Theta"]], {ep, 0, 2 r}]] === 0)];
   row = cornerRow[nm]; lamS = row["lamStar"]; cP = row["c"];
   lead = ch["thetaLead"] /. lam -> lamS;
   (* first-order part (grading Q_k -> eta^dd_k Q_k; "first order" = up to eta^ownRate): must vanish *)
   Module[{fo = Expand[Normal[Series[(lead + cP) /. Qv[k_] :> eta^ddE[[k]] Qv[k], {eta, 0, r}]]]},
    Print["  ", nm, ": thetaLead(lambdaStar) + c_p = ", InputForm[Expand[lead + cP]], "  (c_p = ", InputForm[cP], " from LR7/a1)"];
    chk[nm <> ": the leading form at the model critical value gives the first correction: thetaLead(lambdaStar) = -c_p to first order (exact)", fo === 0]];
   Module[{cW = Switch[nm, "E2&E1", -Qv[1]/2 - Qv[2], "p1", -Qv[1], "p7", -Qv[7]], fo},
    fo = Expand[Normal[Series[(lead + cW) /. Qv[k_] :> eta^ddE[[k]] Qv[k], {eta, 0, Switch[nm, "p7", 5, _, 1]}]]];
    ctrl[nm <> ": a wrong first correction c_p' = " <> ToString[cW, InputForm] <> " leaves the first-order term " <> ToString[fo /. eta -> 1, InputForm], fo =!= 0]];
   ], {nm, Keys[chs]}];
(* control: a wrong first-order part makes Theta2 first order *)
Module[{S1save = S1pM, S7save = S7pM, okE, okP1, okP7},
  (* majorants of |sigma_1 - 1 - Q1/2| = |(sigma_1 - 1 - Q1) + Q1/2| and |sigma_7 - 1 - 2 Q7| = |(sigma_7 - 1 - Q7) - Q7| *)
  S1pM = S1save + (1/2) dl;
  okE = Normal[Series[toAnalytic[chartE2E1[]["Theta2"]], {ep, 0, 3}]] =!= 0;
  okP1 = Normal[Series[toAnalytic[chartP1[]["Theta2"]], {ep, 0, 3}]] =!= 0;
  S1pM = S1save;
  S7pM = S7save + dl^5;
  okP7 = Normal[Series[toAnalytic[chartP7[]["Theta2"]], {ep, 0, 11}]] =!= 0;
  S7pM = S7save;
  ctrl["E2&E1: with the wrong first-order part a1 - 1 -> Q1/2 the remainder majorant Theta2 is of first order (not second)", okE];
  ctrl["p1: with the wrong first-order part a1 - 1 -> Q1/2 the remainder majorant Theta2 is of first order (not second)", okP1];
  ctrl["p7: with the wrong first-order part g - 1 -> 2 Q7 the remainder majorant Theta2 is of order delta^5 (not delta^6)", okP7]];
(* CERTIFIED controls "a majorant term dropped": at a point lambda = y0 > 0 of the range (t = 8) the true theta satisfies
   |theta| >= |thetaLead(y0)| - Theta2(y0) (certified above), and |thetaLead| is bounded below by the triangle inequality with |Q_k| = delta^dd_k
   exactly (delta = e^{-8} in [eBlo^2, eB^2]); if this lower bound exceeds the truncated majorant, the truncated majorant is false there. *)
Module[{dLo = eBlo^2, dHi = eB^2, cases},
  cases = {
    {"E2&E1", "the node term Ups(q) dropped", chs["E2&E1"]["Theta"] - Ups[chs["E2&E1"]["aux"]["q"]], 1/10, (10 - 2/10 - 2) dLo},
    {"E2&E1", "the term 2 Ups(beta) (the factor (1 - be/(al vB))^-2) dropped", chs["E2&E1"]["Theta"] - 2 Ups[chs["E2&E1"]["aux"]["beta"]], 10, (20 - 2 - 1/10) dLo},
    {"p1", "the term Ups(Xb) dropped", chs["p1"]["Theta"] - Ups[chs["p1"]["aux"]["Xb"]], 1/1800^2, dLo^2/(4/1800^2) - (3/2) dHi},
    {"p7", "the node term Ups(q) dropped", chs["p7"]["Theta"] - Ups[chs["p7"]["aux"]["q"]], 1, 3 dLo^5}};
  Do[Module[{nmc = cs[[1]], y0 = cs[[4]], r, lb, th2, trunc, s0},
     r = {ep -> eB, yP -> y0, yM -> 1/y0};
     th2 = evUp[chs[nmc]["Theta2"], r]; trunc = evUp[cs[[3]], r]; lb = cs[[5]] - th2;
     s0 = N[Log[y0]/8, 4];
     ctrl[nmc <> ": " <> cs[[2]] <> ": at lambda = " <> ToString[y0, InputForm] <> " (offset " <> ToString[s0] <> "), t = 8, the certified |theta| >= " <> sci[lb] <>
       " exceeds the truncated majorant <= " <> sci[trunc] <> " (so the truncated majorant is false)",
      rangeW[nmc][[1]] <= Log[y0]/8 && lb > trunc]], {cs, cases}]];
(* Theta2 at the model critical value and its maximum over the boxes *)
Do[Module[{ch = chs[nm], y0 = Abs[cornerRow[nm]["lamStar"]], v},
   v = evUp[ch["Theta2"], {ep -> eB, yP -> y0, yM -> 1/y0}];
   Print["  ", nm, ": |theta(lambda) - thetaLead(lambda)| <= Theta2; at |lambda| = |lambda*| = ", y0, ", t >= 8: Theta2 <= ", sci[v],
    ";  max of Theta2 over the boxes: ", sci[boxResults[nm]["max"]["Theta2"]]];
   chk[nm <> ": Theta2 at |lambda*| is below the size of the first correction at t = 8 (Theta2 < |c_p|/10, |c_p| >= " <>
     ToString[Switch[nm, "E2&E1", "(2 - 1/2) delta", "p1", "(3/2) delta", "p7", "2 delta^5"]] <> ")",
    v < (1/10) Switch[nm, "E2&E1", (3/2) eBlo^2, "p1", (3/2) eBlo^2, "p7", 2 eBlo^10]]], {nm, Keys[chs]}];

(* ================= F1 ================= *)
section["F1  the colliding pairs along the ranges, and the link with the C1 fixed points"];
(* along the ranges: certified in B3 through tau <= 1/10, LipG <= 1/2, pairSmall <= 1/2 (E2&E1) and Theta <= 1/3, pairLarge <= 1/2 (p1) *)
chk["E2&E1: on every box tau <= 1/10, LipG <= 1/2 and pairSmall <= 1/2 (so vB is the unique, simple root in |v - 1| <= tau; a collision of the cubic arm is e2 = e3, the two smallest roots, at lamEx = -1/4 only)",
  boxResults["E2&E1"]["max"]["tau"] <= 1/10 && boxResults["E2&E1"]["max"]["LipG"] <= 1/2 && boxResults["E2&E1"]["max"]["pairSmall"] <= 1/2];
chk["p1: on every box Theta <= 1/3 and pairLarge <= 1/2 (so lamEx != 0; a collision of the cubic arm happens at lamEx = 4/27 only and is the pair of largest modulus)",
  boxResults["p1"]["max"]["Theta"] <= 1/3 && boxResults["p1"]["max"]["pairLarge"] <= 1/2];
Do[Module[{d = Global`pkgGet[lr7c1Dir <> "/c1-a12/data/" <> fn], rad, kw, nw, inPrho, k, ycMin, ycrit, yLoR, ok1, ok2, ok3, cbar, Eb},
   rad = d["polydisc"]["radii"]; kw = d["polydisc"]["wallBound"]["Kw"]; nw = d["polydisc"]["wallBound"]["nw"];
   k = Switch[nm, "E2&E1", 1, "p1", 3];
   (* (1) C1's base solution lies in P_rho: |u_j - 1| <= S_j(delta) + K_j s^n_j <= rho0 for s <= eB *)
   ok1 = AllTrue[Range[6], ((SjM[[#]] /. dl -> eB^2) + rad[[#, 1]] eB^rad[[#, 2]] <= rho0) &];
   (* (2) its 1/w3 satisfies |1/w3| <= Kw s^nw <= Yc = 2 delta^k/y at y = |lambda_crit| <= |lambda*| (1 + cbar) e^Eb *)
   cbar = Switch[nm, "E2&E1", (5/2) eB^2, "p1", (3/2) eB^2]; Eb = d["EbAtT0Upper"];
   ycrit = {Abs[d["lamstar"]] (1 - cbar) (1 - 2 Eb), Abs[d["lamstar"]] (1 + cbar) (1 + 2 Eb)};
   ok2 = nw == 2 k && kw <= 2/ycrit[[2]];                    (* Kw s^(2k) = Kw delta^k <= 2 delta^k/y = Yc *)
   (* (3) the offset log|lambda_crit|/t lies in the usable range R = R~ shrunk by 1/16, for all t >= 8 *)
   yLoR = yBoxM[rangeW[nm][[1]] + 1/16][[2]];
   ok3 = ycrit[[1]] >= yLoR && ycrit[[2]] < 1;
   Print["  ", nm, " (C1 file ", fn, "): C1 polydisc in P_rho: ", ok1, ";  |1/w3| <= Kw s^nw (Kw = ", sci[kw], ", nw = ", nw, ") <= Yc at |lambda_crit|: ", ok2,
    ";  |lambda_crit| in [", sci[ycrit[[1]]], ", ", sci[ycrit[[2]]], "] inside the usable range for all t >= 8: ", ok3];
   chk[nm <> ": the C1 fixed point (critical value of label " <> d["label"] <> ") is the upper-sheet fibre point of this chart (base in P_rho, w3 in D, offset in the range), so its double root is the colliding pair certified here",
    ok1 && ok2 && ok3];
   ctrl[nm <> ": the inclusion test is not vacuous: in a polydisc of radius 10^-4 (in place of rho0 = 1/100) it fails (|sigma_1 - 1| ~ delta > 10^-4)",
    ! AllTrue[Range[6], ((SjM[[#]] /. dl -> eB^2) + rad[[#, 1]] eB^rad[[#, 2]] <= 10^-4) &]];
   ctrl[nm <> ": with the wall bound Kw doubled twice (4 Kw) the bound |1/w3| <= Yc fails", ! (4 kw <= 2/ycrit[[2]])]],
  {nm, {"E2&E1", "p1"}}, {fn, {If[nm === "E2&E1", "enc-E2E1.m", "enc-p1.m"]}}];

(* ================= B6: the upper sheet ================= *)
section["B6  the upper sheet: base contraction for |w3| >= e^{-t/2}/4 and uniqueness of the node root there, on the ranges"];
(* (i) base on the region |w3| >= ep/4 (Y = 4/ep): S_j + M_j(rho0, 4/ep) <= rho0 and lip_j(rho0, 4/ep) <= 1/2 for all t >= 8.  A term K dl^m YY^n
   becomes K 4^n ep^(2m - n); every exponent 2m - n must be >= 0 (then the expression increases with ep and its value at eB bounds all t >= 8).
   (ii) uniqueness: if u in P_rho and ep/4 <= |w3| < |lambda_C|/2 solved the node equation, then |w3 + lambda_C| > |lambda_C|/2 >= nu1 >= |sigma_3 - R_3|,
   nu1 := 1 + S_3 + M_3(rho0, 4/ep): impossible.  So for |lambda_C| >= 2 nu1 every such solution has |w3| >= |lambda_C|/2, hence lies in D, where it is unique. *)
Module[{toEp, inEp, lipEp, nu1, expOK, vIn, vLip, vNu1, lamCmin, okLam, inCtl},
  toEp[m_] := Expand[m /. {dl -> ep^2, YY -> 4/ep}];
  inEp = Table[toEp[SjM[[j]] + MjM[[j]]], {j, 6}]; lipEp = Table[toEp[LjM[[j]]], {j, 6}]; nu1 = 1 + toEp[S3M + M3M];
  expOK = AllTrue[Join[inEp, lipEp, {nu1}], (Exponent[#, ep, Min] >= 0 && PolynomialQ[#, ep]) &];
  chk["B6 (i): after Y = 4/ep (|w3| >= e^{-t/2}/4) every base majorant term has a non-negative ep-exponent (2m - n >= 0), so it increases with ep", expOK];
  vIn = (# /. ep -> eB) & /@ inEp; vLip = (# /. ep -> eB) & /@ lipEp; vNu1 = nu1 /. ep -> eB;
  Print["   at |w3| >= e^{-t/2}/4, t >= 8: |sigma - 1| + sup|R| <= ", sci /@ vIn, ";  Lipschitz <= ", sci /@ vLip, ";  nu1 <= ", sci[vNu1]];
  chk["B6 (i): the base map is a self-map of P_rho (rho = 1/100) and a contraction (Lipschitz <= 1/2) for all |w3| >= e^{-t/2}/4, t >= 8", Max[vIn] <= rho0 && Max[vLip] <= 1/2];
  (* run6 used here the control "at |w3| >= e^{-t/2}/40 the self-map bound fails", which is false (the E7 base map is still a self-map there):
     an ill-posed control, replaced by a non-vacuity control of the same test *)
  ctrl["B6 (i): the self-map test is not vacuous: with radius 10^-4 in place of rho0 = 1/100 it fails (|sigma_1 - 1| ~ delta > 10^-4)", ! (Max[vIn] <= 10^-4)];
  (* (ii): |lambda_C| >= e^{(k + s_lo) 8} at the lower ends (and larger for t > 8 at fixed offset), against 2 nu1 *)
  okLam = AllTrue[Keys[rangeW], (expBounds[(chs[#]["k"] + rangeW[#][[1]]) 8][[1]] >= 2 vNu1) &];
  Print["   min |lambda_C| on the ranges at t = 8: ", Table[nmx -> sci[expBounds[(chs[nmx]["k"] + rangeW[nmx][[1]]) 8][[1]]], {nmx, Keys[rangeW]}], " against 2 nu1 = ", sci[2 vNu1]];
  chk["B6 (ii): on every range |lambda_C| >= 2 nu1 for all t >= 8, so the node equation has exactly one root with |w3| >= e^{-t/2}/4 (base data in P_rho): the upper root in D", okLam];
  ctrl["B6 (ii): at the C level (offset -k, |lambda_C| = 1) the uniqueness argument fails (1 < 2 nu1)", ! (1 >= 2 vNu1)]];

(* ================= B5: data files ================= *)
section["B5  Cauchy bounds, t-independent bounds, data files"];
toFun[e_] := Function @@ {{Global`y, Global`delta}, (e /. {ep -> Sqrt[Global`delta], yP -> Global`y, yM -> 1/Global`y}) //. {Ups[x_] :> x/(1 - x), Inv1m[x_] :> 1/(1 - x)}};
rUpNice[x_] := rndUpD[x, 6];
Do[Module[{ch = chs[nm], rng = rangeW[nm], rngC, br = boxResults[nm], thMax, dat, valid, lead, cauchyTh, file},
   rngC = {rng[[1]] + 1/(2 tD), If[rng[[2]] === Infinity, Infinity, rng[[2]] - 1/(2 tD)]};
   thMax = br["max"]["Theta"];
   chk[nm <> ": t-independent bound: Theta_p <= " <> sci[thMax] <> " <= 1/3 on the widened range for all t >= 8", thMax <= 1/3];
   (* the Cauchy majorant: sup of Theta over the disc |log lambda' - log lambda| <= 1/2 is <= Theta(y -> (33/20) y, 1/y -> (33/20)/y) *)
   cauchyTh = ch["Theta"] /. {yP -> (33/20) yP, yM -> (33/20) yM};
   chk[nm <> ": the Cauchy majorant ThetaC(y) = Theta(e^{1/2} y, e^{1/2}/y) is a monotone expression on the usable range " <> ToString[rngC, InputForm],
    monoCheck[cauchyTh, rngC]];
   (* ThetaC on boxes of the usable range: a t-independent bound for the Cauchy estimates *)
   Module[{boxesC, valsC},
    boxesC = If[rngC[[2]] === Infinity,
      Append[Table[{s, s + hBox}, {s, rngC[[1]], sTop[nm] - hBox, hBox}], {sTop[nm], Infinity}],
      Table[{s, s + hBox}, {s, rngC[[1]], rngC[[2]] - hBox, hBox}]];
    valsC = evUp[cauchyTh, boxRulesUp[#[[1]], #[[2]]]] & /@ boxesC;
    thCMax[nm] = Max[valsC];
    chk[nm <> ": t-independent Cauchy majorant: ThetaC <= " <> sci[thCMax[nm]] <> " <= 1/3 on all " <> ToString[Length[boxesC]] <>
      " boxes of the usable range, t >= 8 (so |d^k theta/d(log lambda)^k| <= k! 2^k/3 there)", thCMax[nm] <= 1/3]];
   lead = Collect[Expand[Normal[Series[toAnalytic[ch["Theta"]], {ep, 0, 2 ch["ownRate"] + 1}]]] /. {ep -> Sqrt[Global`delta], yy -> Global`y}, Global`delta];
   valid = Association[Table[k -> <|"threshold" -> ch["valid"][k][[2]], "maxOverRange" -> rUpNice[br["max"][k]],
        "atLowerEndBox" -> rUpNice[br["res"][[1]][k]], "atUpperEndBox" -> rUpNice[br["res"][[-1]][k]],
        "majorant" -> toFun[ch["valid"][k][[1]]]|>, {k, Keys[ch["valid"]]}]];
   dat = <|"corner" -> nm, "label" -> cornerRow[nm]["label"], "model" -> cornerRow[nm]["model"], "level" -> cornerRow[nm]["level"],
     "tD" -> tD, "range" -> rngC, "rangeWidened" -> rng,
     "rangeNote" -> "offsets s = log|lambda|/t, lambda = Lambda/kappa_p (|Lambda/kappa_p| = e^{s t}). rangeWidened: |theta_p| <= Theta and all validity conditions hold for all t >= tD (pointwise). range = rangeWidened shrunk by 1/(2 tD) = 1/16 at each finite end: there in addition the Cauchy bounds of radius 1/2 in log lambda hold.",
     "levels" -> {cornerRow[nm]["level"] + rngC[[1]], If[rngC[[2]] === Infinity, Infinity, cornerRow[nm]["level"] + rngC[[2]]]},
     "Theta" -> toFun[ch["Theta"]], "ThetaLeading" -> lead,
     "thetaBound" -> 1/3, "thetaBoundCertifiedMax" -> rUpNice[thMax],
     "thetaLead" -> (ch["thetaLead"] /. lam -> Global`lambda), "Theta2" -> toFun[ch["Theta2"]],
     "Theta2Note" -> "|theta_p(lambda) - thetaLead(lambda)| <= Theta2(|lambda|, delta) on rangeWidened, t >= tD; Theta2 = O(delta^(ownRate+1)) at fixed y; thetaLead(lambdaStar) = -c_p to first order.",
     "validity" -> valid,
     "cauchyRadius" -> 1/2,
     "cauchy" -> "for s in range and t >= tD: |d^k theta_p/d(log lambda)^k| <= k! 2^k ThetaC(y, delta) <= k! 2^k/3, ThetaC(y, delta) := Theta with y -> (33/20) y in the terms increasing in y and 1/y -> (33/20)/y in the terms decreasing in y (33/20 >= e^{1/2}); theta_p is holomorphic in lambda on the annulus of rangeWidened (single-valued on the upper sheet).",
     "ThetaC" -> toFun[cauchyTh], "ThetaCMax" -> rUpNice[thCMax[nm]],
     "logs" -> {"logs/d3-a.log", "logs/d3-b.log", "logs/d3-c-E2E1.log, logs/d3-c-p1.log, logs/d3-c-p7.log (numerical sanity)"},
     "monotone" -> <|"Theta" -> ch["Theta"], "valid" -> (#[[1]] & /@ ch["valid"]), "Theta2" -> ch["Theta2"],
       "note" -> "monotone expressions in ep = e^{-t/2} = delta^{1/2}, yP = y, yM = 1/y; Ups[x] = x/(1 - x), Inv1m[x] = 1/(1 - x); valid for t >= tD (tidied majorants, delta <= (1832/10^5)^2)."|>,
     "aux" -> (toFun /@ ch["aux"]),
     "ownRate" -> ch["ownRate"],
     "scripts" -> {"d3lib.wl", "d3charts.wl", "d3-a.wls (exact reduction)", "d3-b.wls (this certificate)", "d3-c.wls (numerical sanity, not proof)"},
     "note" -> ""|>;
   If[nm === "p1",
    dat["PhiBar"] = toFun[ch["PhiBar"]]; dat["PhiBarMax"] = rUpNice[br["max"]["PhiBar"]];
    dat["PhiNote"] = "Phi_gamma = a12(gamma) (phi_1 - phi_2) + b12(gamma) (phi_2 - phi_3), phi_i = Log(1 + c/(sA v_i)) (e_i = a1 (sA v_i + c), any labelling); |Phi_gamma| <= N(gamma) PhiBar(|lambda|, delta), N(gamma) = (|a12| + |b12 - a12| + |b12|)/2 (N(alpha_1) = N(alpha_2) = 1), on rangeWidened for all t >= tD; validity xPhi <= 1/2 so PhiBar <= 2. Phi_gamma has a square-root branch point in lambda at lambda* (Phi_alpha1 vanishes there): derivatives of Phi along a path are handled by parts from |Phi|; Cauchy bounds in log lambda hold for theta_p only."];
   dat["note"] = Switch[nm,
     "E2&E1", "chart (d1): vB the unique simple root of v^3 - v^2 + al v - be in |v - 1| <= tau; lamEx = -be vB^3/(al vB - be)^2 = lambda e^theta; a collision of the cubic arm on the range is e2 = e3 (the two smallest roots), exactly at lamEx = -1/4 (F1 certified on the range).",
     "p1", "chart (d2): sA = sqrt(1 - 3 al), c = (1 - sA)/3, e_i = a1 (sA v_i + c), v_i the roots of v^3 - v^2 + lamEx; lamEx = lambda e^theta; on the range lamEx != 0 and a collision of the cubic arm is the pair of largest modulus at lamEx = 4/27 (F1 certified on the range).",
     "p7", "quadratic arm: v = g1/g, v^2 - v = lamEx = -Q7 w3/g^2 = lambda e^theta exactly; no Phi term."];
   file = myDir <> "data/local-" <> StringReplace[nm, "&" -> ""] <> ".m";
   Global`pkgPut[dat, file];
   Print["  wrote ", file, "  (sha256 ", IntegerString[Global`pkgFileHash[file, "SHA256"], 16, 64], ")"];
   Print["  ", nm, ": usable range ", rngC, " (levels ", dat["levels"], "), widened ", rng, "; Theta <= ", sci[thMax]];
   chk[nm <> ": data file re-read: Theta evaluates at an interior point to the exact upper bound (consistency of the stored function)",
    Module[{dd = Global`pkgGet[file], sm = If[rng[[2]] === Infinity, rng[[1]] + 1/2, (rng[[1]] + rng[[2]])/2], yv, v1, v2},
     yv = yBoxM[sm][[1]];
     v1 = N[dd["Theta"][yv, eB^2], 20]; v2 = N[evNum[ch["Theta"], {ep -> eB, yP -> yv, yM -> 1/yv}], 20];
     Abs[v1 - v2] <= 10^-15 Abs[v2]]]],
  {nm, Keys[chs]}];
summaryExit[];
