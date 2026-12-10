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
(* band-b.wls -- agent w5-band: THE CERTIFIED TAIL BOUND OF THE TRUE QUARTIC ARM ON THE CORNER-FREE BAND [113, 116] (levels), for all
   t >= tD = 8 and all phases of lambda.  EXACT RATIONAL ARITHMETIC ONLY (the box evaluator supB of d3q-lib.wl, byte copy of LR7D4/d3-quart;
   floating point only in printing).  Majorants: band-maj.wl (derivations in REPORT.txt section 2); identities behind them: band-a.wls.

   B0  helpers (exponential enclosures, the evaluator, the Cauchy margin, e^{1/6}, e^{1/2}).
   B1  the band, widened by 1/16 at both ends (levels [113 - 1/16, 116 + 1/16], offsets s = L - 110 in [47/16, 97/16]), covered by pieces;
       on every piece, for all t >= 8: base/node self-map and contraction (unique fibre point, the upper-sheet point), the mu-map of the
       deflation (i), the cube-root map of the deflated cubic (ii), the root scales, and the finiteness of the rate-normalised majorants.
       Structural: the U = 0 base B^0 and the bh = 0 deflated root vB^0 exist with the same bounds (monotonicity of the majorants).
   B2  the constants: C1 (big root), C3 (small roots), the forms' constant K (iv); profile over the pieces.
   B3  matching at the lower end with the E5&E6 chart (levels [113 - 1/16, 113 + 17/32], inside its Tier-S range).
   B4  matching at the upper end with the p6 chart (levels [114 + 1/16, 116 + 1/16], inside its Cauchy range).
   B5  the maximal band of the method (information) and the band-end controls.
   B6  controls: rate function with a term dropped; majorant terms dropped refuted by certified lower bounds at a point; wrong root labels;
       the evaluator rejects a bound without its decay factor.
   Writes data/band.m (argument "nowrite" suppresses it). *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-lib.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-maj.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "band-maj.wl"}]];
writeOut = ! (Length[$ScriptCommandLine] >= 2 && $ScriptCommandLine[[2]] === "nowrite");
Print["band-b.wls  ", DateString[], "   write = ", writeOut];
rmuB = 1/100; rrB = 1/10;
bx = bandExprs[rmuB, rrB];
regsBand = regOff @@@ piecesOf[bandOffW[[1]], bandOffW[[2]], 1/8, 1/64, 1/4];
coefData = Global`pkgGet[FileNameJoin[{myDir, "data", "band-coefficients.m"}]];

(* ================================================================================================================ *)
section["B0  helpers"];
chk["B0: exponential enclosures: expLo(u) <= expUp(u), relative width <= 1e-20, at u = -64, -9/2, 1/6, 1/2, 4, 388",
  AllTrue[{-64, -9/2, 1/6, 1/2, 4, 388}, (expLo[#] <= expUp[#] && (expUp[#] - expLo[#]) <= 10^-20 expUp[#]) &]];
ctrl["B0: 1830/10^5 >= e^{-4} is refuted by the enclosure (1830/10^5 < expLo[-4])", 1830/10^5 < expLo[-4]];
chk["B0: the Cauchy margin: for t >= 8 a disc of radius 1/2 in log lambda changes the level by at most 1/(2t) <= 1/16", 1/(2*8) <= wid];
chk["B0: the widened band is [47/16, 97/16] in offsets (levels [113 - 1/16, 116 + 1/16])", bandOffW == {47/16, 97/16}];
chk["B0: the evaluator on a known case: sup over s in [3, 6], t >= 8 of y^(-1/3) + delta^4 y^(1/3) is e^{-8} + e^{-16} (to the outward rounding)",
  Module[{v = supB[yy^(-1/3) + dl^4 yy^(1/3), regOff[3, 6]]}, v >= expLo[-8] + expLo[-16] && v <= (expUp[-8] + expUp[-16]) (1 + 10^-20)]];
ctrl["B0: the evaluator rejects a monomial that increases with t on the region (y^(1/3) alone on s in [3, 6])", supT[yy^(1/3), regOff[3, 6]] === $Failed];
e16 = expUp[1/6]; e12 = expUp[1/2];
chk["B0: e^{1/6} <= " <> sci[e16] <> " and e^{1/2} <= " <> sci[e12] <> " (enclosures; on a disc of radius 1/2 in log lambda, y^(-1/3) and delta^4 y^(1/3) change by at most e^{1/6}, delta^12 y by e^{1/2})",
  expLo[1/6] <= e16 && e16 - expLo[1/6] < 10^-20 && expLo[1/2] <= e12 && e12 - expLo[1/2] < 10^-20];

(* ================================================================================================================ *)
section["B1  the band: validity of the chart on the widened band, all t >= 8 (" <> ToString[Length[regsBand]] <> " pieces)"];
condsBand = bandConds[bx];
resBand = evalRegions[condsBand, regsBand];
printRegionRes[resBand];
chk["B1: on every piece of the widened band [47/16, 97/16] (levels [113 - 1/16, 116 + 1/16]), for all t >= 8 and all phases: the base/node map is a self-map and a contraction of D (unique fibre point, |q'| <= q),"
   <> " the mu-map (deflation, rmu = 1/100) and the cube-root map (rr = 1/10) are self-maps and contractions, max|small root| < |vB|/2, and the rate-normalised majorants W1p, KE are finite",
  AllTrue[resBand[[All, 4]], TrueQ]];
(* structural: B^0 (U = 0) and vB^0 (bh = 0) *)
Module[{okM, okL, uu, okP, kaabName = "band[" <> ToString[InputForm[{rmuB, rrB}]] <> "]/Kaab", pmuName, lmuName},
  okM = AllTrue[Range[6], Module[{ex = Expand[ndDef["b8/M" <> ToString[#]] /. nd["b8/Ue"] -> uu]}, PolynomialQ[ex, {uu, dl}] && AllTrue[CoefficientRules[ex, {uu, dl}][[All, 2]], # > 0 &]] &];
  okL = AllTrue[Range[6], Module[{ex = Expand[ndDef["b8/LB" <> ToString[#]] /. nd["b8/Ue"] -> uu]}, PolynomialQ[ex, {uu, dl}] && AllTrue[CoefficientRules[ex, {uu, dl}][[All, 2]], # > 0 &]] &];
  chk["B1: the base majorants M_j (self-map) and LB_j (B-Lipschitz) are polynomials in Ue and delta with positive coefficients, so at U = 0 they are smaller:"
     <> " the base B^0 of U = 0 (fixed point of B -> sigma - R(B, 0)) exists in the polydisc with |B^0_j - 1| <= e_j", okM && okL];
  ctrl["B1: the positivity test is not vacuous: M_1 - Ue (a negative Ue-coefficient) is rejected, and M_1 does depend on Ue (B differs from B^0)",
   Module[{ex = Expand[(ndDef["b8/M1"] - nd["b8/Ue"]) /. nd["b8/Ue"] -> uu], ex1 = Expand[ndDef["b8/M1"] /. nd["b8/Ue"] -> uu]},
    ! AllTrue[CoefficientRules[ex, {uu, dl}][[All, 2]], # > 0 &] && ! FreeQ[ex1, uu]]];
  pmuName = "band[" <> ToString[InputForm[{rmuB, rrB}]] <> "]/Pmu"; lmuName = "band[" <> ToString[InputForm[{rmuB, rrB}]] <> "]/Lmu";
  okP = (Together[ndDef[pmuName] - (ndDef[pmuName] /. nd[kaabName] -> 0) - nd[kaabName] Power[nd["band[" <> ToString[InputForm[{rmuB, rrB}]] <> "]/idv"], 3]] === 0) &&
    (Together[ndDef[lmuName] - (ndDef[lmuName] /. nd[kaabName] -> 0) - 3 nd["band[" <> ToString[InputForm[{rmuB, rrB}]] <> "]/Ka2"] nd[kaabName] Power[nd["band[" <> ToString[InputForm[{rmuB, rrB}]] <> "]/idv"], 4]] === 0);
  chk["B1: the mu-map majorants Pmu, Lmu are Kaab-free terms plus a positive multiple of Kaab (>= |al2^2 bh|): at bh = 0 and B = B^0 the mu-map is a self-map and contraction with the same bounds,"
     <> " so vB^0 exists with |1 - vB^0| <= dvF (the comparison constant c0 = Log B1^0 + Log vB^0)", okP]];

(* ================================================================================================================ *)
section["B2  the constants (maxima over the pieces of the widened band)"];
supW[e_] := supMaxRegions[e, regsBand];
W1pMax = supW[bx["W1p"]]; KEmax = supW[bx["KE"]]; W1rMax = supW[bx["W1r"]]; R0max = supW[bx["R0"]]; rhoMax = supW[bx["rho"]];
G0max = supW[bx["G0"]]; H1max = supW[bx["H1"]]; Hsmax = supW[bx["Hs"]]; Z0max = supW[bx["Z0"]]; rBmax = supW[bx["rB"]]; nlqMax = supW[bx["nlq"]];
dvFmax = supW[bx["dvF"]]; mu1max = supW[bx["mu1"]]; vsmallMax = supW[bx["vsmall"]]; qMax = supW[bx["q"]];
Print["  sup W1p (|P1 - c0| <= delta^12 y W1p)            = ", sci[W1pMax]];
Print["  sup W1r (= delta^8 y^(2/3) W1p)                  = ", sci[W1rMax]];
Print["  sup R0  (|r_k| <= rho R0)                        = ", sci[R0max], "   (G0 <= ", sci[G0max], ", H1 <= ", sci[H1max], ", Hs <= ", sci[Hsmax], ", Z0 <= ", sci[Z0max], ")"];
Print["  sup KE  (|E_k| <= rho KE)                        = ", sci[KEmax], "   (nlq <= ", sci[nlqMax], ")"];
Print["  sup rho = e^{-(L-110)t/3} + e^{-(122-L)t/3}      = ", sci[rhoMax], ";  sup rho R0 = ", sci[rBmax]];
Print["  sup |mu - 1| <= ", sci[mu1max], ", sup |1 - vB| <= ", sci[dvFmax], ", sup max|small root| <= ", sci[vsmallMax], ", sup q <= ", sci[qMax]];
C1 = rUp[2 e12 W1pMax]; C3 = rUp[2 e16 KEmax];
KformGen[c1_, ns_] := rUp[2 e16 (c1 W1rMax + ns KEmax)];
Kroots = KformGen[coefData["c1Max"], coefData["NsMax"]];
Print["  C1 = 2 e^{1/2} sup W1p = ", sci[C1], "   (|dlog f1/dlog lambda| <= C1 e^{-(122 - L) t})"];
Print["  C3 = 2 e^{1/6} sup KE  = ", sci[C3], "   (|dlog f_k/dlog lambda - 1/3| <= C3 (e^{-(L-110)t/3} + e^{-(122-L)t/3}), k = 2, 3, 4)"];
Print["  K(gamma) = 2 e^{1/6} (|c_1| sup W1r + N_s sup KE); over the 126 roots (|c_1| <= ", coefData["c1Max"], ", N_s <= ", coefData["NsMax"], "): K = ", sci[Kroots]];
chk["B2: the constants are finite exact rationals: C1 = " <> sci[C1] <> ", C3 = " <> sci[C3] <> ", K = " <> sci[Kroots] <> " (all t >= 8, all phases)",
  AllTrue[{W1pMax, KEmax, W1rMax, C1, C3, Kroots}, (Head[#] === Rational || Head[#] === Integer) && # > 0 &]];
chk["B2: the localisation is sharp to leading order: sup R0 <= 1/2 and sup Z0 <= 13/10 (true |r_k| ~ |g - h|/3 <= rho/3)", R0max <= 1/2 && Z0max <= 13/10];
chk["B2: the three sector windows are disjoint with margin: 2 rr < sqrt 3 and 2 arcsin(rho R0) <= 2 rho R0/(1 - rho R0) < 1/100 (so the three small roots are distinct and each lies within angle 1/200 of its sector centre)",
  4 rrB^2 < 3 && 2 rBmax/(1 - rBmax) < 1/100];
profile = Table[{rg["lo"][[2]], rg["hi"][[2]], supT[bx["KE"], rg], supT[bx["W1p"], rg], supT[bx["R0"], rg], supT[bx["rho"], rg], supT[bx["Pmu"], rg], supT[bx["zB"], rg]}, {rg, regsBand}];
Print["  profile (s range, KE, W1p, R0, rho, Pmu, zB) at selected pieces:"];
Do[Print["    [", N[p[[1]], 6], ", ", N[p[[2]], 6], "]  ", StringRiffle[sci /@ p[[3 ;;]], "  "]], {p, profile[[{1, 2, 10, 20, 30, 40, -2, -1}]]}];

(* ================================================================================================================ *)
section["B3  matching at the lower end with the E5&E6 chart (levels [113 - 1/16, 113 + 17/32])"];
ex56 = e56Exprs[1/100];
cond56S = e56Conds[ex56, 1/8, 1/8, 1/8, 1/3];
loOv = {47/16, 113/32};
regsLo = regOff @@@ piecesOf[loOv[[1]], loOv[[2]], 1/8, 1/64, 1/4];
chk["B3: the lower overlap offsets [47/16, 113/32] lie in the E5&E6 widened Tier-S range [-189/32, 115/32] of d3-quart and in the widened band",
  loOv[[1]] >= -189/32 && loOv[[2]] <= 115/32 && loOv[[1]] >= bandOffW[[1]] && loOv[[2]] <= bandOffW[[2]]];
res56 = evalRegions[cond56S, regsLo];
Print["  the E5&E6 Tier-S conditions of d3-quart on the overlap (" <> ToString[Length[regsLo]] <> " pieces):"]; printRegionRes[res56];
chk["B3: on the lower overlap the E5&E6 chart (d4)+(d2) holds with its Tier-S bounds (re-evaluated here): s' = sqrt(1 - 3al'), 3|al'| <= 1/8, |theta_E56| <= Theta_E56 <= 1/3",
  AllTrue[res56[[All, 4]], TrueQ]];
ml = matchLoExprs[bx, ex56];
condsLo = {{"A2 model top root: eta <= 1/10", ml["eta"], 1/10}, {"A2 model top root: self-map |t_k/ct_k - 1| <= eu <= epsU", ml["eu"], epsU},
   {"A2 model top root: contraction <= 1/2", ml["contrU"], 1/2}, {"|c'/(s' t_k)| <= xk <= 1/2", ml["xk"], 1/2},
   {"band root: rho R0 <= 1/100", bx["rB"], 1/100}, {"angle sum Alo <= 1 (< 2 pi/3 - 2 arcsin(rho R0))", ml["Alo"], 1}};
resLo = evalRegions[condsLo, regsLo];
printRegionRes[resLo];
AloMax = resLo[[-1, 2]];
chk["B3: on every piece of the lower overlap, for all t >= 8: the E5&E6 root with A2 top label t_k is f = B1 (1 - vB)(s' t_k + c') with t_k = ct_k (1 + ru), |ru| <= eu,"
   <> " and |Arg(f/f_{B,k})| <= Alo <= " <> sci[AloMax] <> " < 2 pi/3 - 2 arcsin(rho R0): f is the band root of sector k (t_k of E5&E6 = sector k), and f1 = B1 vB is the same big root (same mu-map, rmu = 1/100)",
  AllTrue[resLo[[All, 4]], TrueQ]];
ctrl["B3: WRONG LABEL t_{k+1} <-> sector k is refuted: the angle of the shifted pairing is >= 2 pi/3 - Alo - 2 arcsin(rho R0) >= " <>
   sci[rDown[2*3141/3000 - AloMax - 2 rBmax/(1 - rBmax)]] <> " > 1 >= Alo",
  2*3141/3000 - AloMax - 2 rBmax/(1 - rBmax) > 1];

(* ================================================================================================================ *)
section["B4  matching at the upper end with the p6 chart (levels [114 + 1/16, 116 + 1/16])"];
p6File = projDir <> "/work/route2e7/lr7d4/d3-a3/data/local-p6.m";
p6hash = Global`pkgFileHash[p6File, "SHA256", All, "HexString"];
Print["  local-p6.m sha256 ", p6hash];
chk["B4: the p6 data file is d3-a3's final file (sha256 4591d587...)", StringStartsQ[p6hash, "4591d5877941dbb6"]];
p6 = Global`pkgGet[p6File];
pc = <|"thB" -> p6["thetaBound"], "Sm1" -> p6["validity"]["|S - 1|"]["lowerEnd"], "X1" -> p6["validity"]["X1 = |c1|/min|u|"]["lowerEnd"],
   "X2" -> p6["validity"]["X2 = |c2| max|u|"]["lowerEnd"], "b1m" -> p6["validity"]["|b1 - 1|"]["lowerEnd"]|>;
pc["expTh"] = expUp[pc["thB"]];
Print["  p6 constants (t-independent maxima over o = L - 122 >= -8, t >= 8): |theta_p6| <= ", sci[pc["thB"]], ", |S - 1| <= ", sci[pc["Sm1"]], ", X1 <= ", sci[pc["X1"]],
  ", X2 <= ", sci[pc["X2"]], ", |b1 - 1| <= ", sci[pc["b1m"]]];
chk["B4: the p6 constants are exact non-negative rationals below their thresholds (Theta <= 1/3, |S - 1| <= 1/8, X1, X2 <= 1/2)",
  AllTrue[Values[pc], (Head[#] === Rational || Head[#] === Integer) && # >= 0 &] && pc["thB"] <= 1/3 && pc["Sm1"] <= 1/8 && pc["X1"] <= 1/2 && pc["X2"] <= 1/2];
hiOv = {65/16, 97/16};
regsHi = regOff @@@ piecesOf[hiOv[[1]], hiOv[[2]], 1/8, 1/64, 1/4];
chk["B4: the upper overlap offsets [65/16, 97/16] (p6 offsets o = s - 12 in [-127/16, -95/16]) lie in the p6 Cauchy range [-127/16, oo) and in the widened band",
  hiOv[[1]] - 12 >= p6["range"]["cauchy"][[1]] && hiOv[[1]] - 12 >= p6["range"]["pointwise"][[1]] && hiOv[[2]] <= bandOffW[[2]]];
mh = matchHiExprs[bx, pc];
condsHi = {{"A3 model: |lam| <= dl^12 y e^{thB} <= 1/64 (d3a3-c bottom localisation applies)", mh["lamB"], 1/64},
   {"A3 model small root: |u/mu_j - 1| <= rup <= 1/10", mh["rup"], 1/10}, {"band root: rho R0 <= 1/100", bx["rB"], 1/100},
   {"angle sum Ahi <= 1 (< 2 pi/3 - 2 arcsin(rho R0))", mh["Ahi"], 1}};
resHi = evalRegions[condsHi, regsHi];
printRegionRes[resHi];
AhiMax = resHi[[-1, 2]];
lamHiMax = resHi[[1, 2]];
Mlo = rDown[(1 - pc["Sm1"]) (1 - (11/10) lamHiMax) (1 - pc["X1"])/(1 + pc["X2"])];
vsHi = supMaxRegions[bx["vsmall"], regsHi];
chk["B4: on every piece of the upper overlap, for all t >= 8: the p6 root with A3 bottom label v_{j+2} is f = b1 M(u_{j+2}), u_{j+2} = mu_j (1 + ru'), |ru'| <= rup,"
   <> " and |Arg(f/f_{B,j})| <= Ahi <= " <> sci[AhiMax] <> " < 2 pi/3 - 2 arcsin(rho R0): f is the band root of sector j (v_{j+2} of p6 = sector j)",
  AllTrue[resHi[[All, 4]], TrueQ]];
chk["B4: the p6 big model root u_1 (|u_1 - 1| <= (11/10)|lam|) gives |M(u_1)| >= " <> sci[Mlo] <> " > 1/2 > " <> sci[vsHi] <> " >= every small band root: v1 of p6 = f1 = B1 vB",
  Mlo > 1/2 && vsHi < 1/2];
ctrl["B4: WRONG LABEL v_{j+3} <-> sector j is refuted: the angle of the shifted pairing is >= 2 pi/3 - Ahi - 2 arcsin(rho R0) >= " <>
   sci[rDown[2*3141/3000 - AhiMax - 2 rBmax/(1 - rBmax)]] <> " > 1 >= Ahi",
  2*3141/3000 - AhiMax - 2 rBmax/(1 - rBmax) > 1];
ctrl["B4: WRONG LABEL f1 <-> a small root is refuted: |vB| >= 1 - dvF >= " <> sci[rDown[1 - dvFmax]] <> " > " <> sci[vsmallMax] <> " >= max |small root| (and |M(u_1)| > 1/2)",
  1 - dvFmax > vsmallMax];

(* ================================================================================================================ *)
section["B5  the maximal band of the method (information) and the band-end controls"];
scanTo[dir_] := Module[{s = If[dir > 0, bandOffW[[2]], bandOffW[[1]]], ok = True, r, why = {}},
   While[ok && -20 < s < 20,
    r = evalConds[condsBand, If[dir > 0, regOff[s, s + 1/16], regOff[s - 1/16, s]]];
    ok = condsOK[r];
    If[ok, s = s + dir/16, why = failing[r]]];
   {s, why}];
{sHiW, whyHi} = scanTo[1]; {sLoW, whyLo} = scanTo[-1];
Print["  maximal widened band (steps of 1/16): offsets [", sLoW, ", ", sHiW, "] = levels [", N[110 + sLoW, 8], ", ", N[110 + sHiW, 8], "]; usable (Cauchy) levels [",
  N[110 + sLoW + wid, 8], ", ", N[110 + sHiW - wid, 8], "]"];
Print["  failing above: ", whyHi]; Print["  failing below: ", whyLo];
chk["B5: the certified band [113, 116] (widened [47/16, 97/16]) lies inside the maximal band of the method", sLoW <= bandOffW[[1]] && sHiW >= bandOffW[[2]]];
Module[{rUpX = evalConds[condsBand, regOff[sHiW, sHiW + 1/16]], rDnX = evalConds[condsBand, regOff[sLoW - 1/16, sLoW]]},
  ctrl["B5: BAND END MOVED PAST the maximal certified upper end (widened " <> ToString[sHiW, InputForm] <> ", level " <> ToString[N[110 + sHiW, 7]] <> ") by 1/16 makes a condition fail: " <> ToString[failing[rUpX]],
   ! condsOK[rUpX]];
  ctrl["B5: BAND END MOVED PAST the maximal certified lower end (widened " <> ToString[sLoW, InputForm] <> ", level " <> ToString[N[110 + sLoW, 7]] <> ") by 1/16 makes a condition fail: " <> ToString[failing[rDnX]],
   ! condsOK[rDnX]]];
(* the localisation alone (without the rate normalisation of the big root) reaches lower: information *)
Module[{condsLoc = Select[condsBand, ! StringStartsQ[#[[1]], "(iii)"] &], s = bandOffW[[1]], ok = True, r, why = {}},
  While[ok && s > -10, r = evalConds[condsLoc, regOff[s - 1/16, s]]; ok = condsOK[r]; If[ok, s = s - 1/16, why = failing[r]]];
  sLocW = s;
  Print["  (information) the deflation and the cube-root localisation alone hold down to widened offset ", s, " (level ", N[110 + s, 7], "); then fails: ", why]];

(* ================================================================================================================ *)
section["B6  controls: the rate function, majorant terms dropped, the decay factor"];
ctrl["B6: RATE WITH THE TERM e^{-(122-L)t/3} DROPPED: the al'-part of |h| normalised by e^{-(L-110)t/3} alone, delta^4 y^(2/3) H1, is not bounded uniformly in t on the top piece [6, 97/16]",
  supT[dl^4 yy^(2/3) bx["H1"], regOff[6, 97/16]] === $Failed];
ctrl["B6: RATE WITH THE TERM e^{-(L-110)t/3} DROPPED: the g-part normalised by e^{-(122-L)t/3} alone, delta^-4 y^(-2/3) G0, is not bounded uniformly in t on the band [47/16, 97/16]",
  supT[dl^(-4) yy^(-2/3) bx["G0"], regOff[bandOffW[[1]], bandOffW[[2]]]] === $Failed];
ctrl["B6: the bound of |al2^2 bh| without its decay factor delta^8 (y (1 + q)) is rejected by the evaluator on the band",
  supT[yy (1 + bx["q"]) bx["Ka2n"]^2 bx["Kbhn"], regOff[bandOffW[[1]], bandOffW[[2]]]] === $Failed];
ctrl["B6: the big-root density at the rate e^{-(122-L)t} cannot be normalised below level 112 by this method (the base-variation term delta^8/y = e^{-(L-102)t}): delta^-4 y^-2 is rejected on [15/8, 2]",
  supT[dl^(-4) yy^(-2), regOff[15/8, 2]] === $Failed];

(* certified lower bounds at a point (t0, s0): every majorant node evaluated on the one-point region {t >= t0, s = s0} gives its value at t0 *)
ptReg[t0_, s0_] := <|"tD" -> t0, "lo" -> {"off", s0}, "hi" -> {"off", s0}|>;
cbrtLo[r_] := icbrtN[Floor[r rootScale^3]]/rootScale;          (* <= r^(1/3) *)
pointData[t0_, s0_] := Module[{rg = ptReg[t0, s0], U},
   U[e_] := supB[e, rg];
   <|"dLo" -> expLo[-t0], "dUp" -> expUp[-t0], "yLo" -> expLo[s0 t0], "yUp" -> expUp[s0 t0],
     "e3" -> U[bx["e3"]], "e4" -> U[bx["e4"]], "e5" -> U[bx["e5"]], "q" -> U[bx["q"]], "mu1" -> U[bx["mu1"]], "dvF" -> U[bx["dvF"]],
     "K5n" -> U[bx["K5n"]], "Ka2n" -> U[bx["Ka2n"]], "G0" -> U[bx["G0"]], "H1" -> U[bx["H1"]], "Hs" -> U[bx["Hs"]], "zB" -> U[bx["zB"]], "Ube" -> U[bx["Ube"]],
     "DBn" -> U[bx["DBn"]], "A2f" -> U[bx["A2f"]], "K5f" -> U[bx["K5f"]], "Fa" -> U[bx["Fa"]], "dv" -> U[bx["dv"]], "idv" -> U[bx["idv"]], "Lmu" -> U[bx["Lmu"]]|>];
(* (a) the al'-term dropped from |w| <= |g|(1 + rr)^2 + |h|(1 + rr): refuted at (t0, s0) = (64, 97/16) *)
Module[{pd = pointData[64, 97/16], al2Lo, bhLo, alpLo, beUp, hLo, gUp, wLo, rLo, ubd},
  al2Lo = rDown[pd["dLo"]^4 (1 - pd["e4"])/(1 + pd["e5"])^2];
  bhLo = rDown[pd["yLo"] (1 - pd["q"]) (1 - pd["e5"])^2/(1 + pd["e4"])^3];
  alpLo = rDown[(al2Lo bhLo/(1 + pd["dvF"]) - pd["dUp"]^3 pd["K5n"])/((1 + pd["dvF"]) (1 + pd["mu1"])^2)];
  beUp = rUp[pd["yUp"] pd["Ube"]];
  hLo = rDown[alpLo/cbrtUp[beUp^2]];
  gUp = rUp[pd["G0"]/cbrtLo[pd["yLo"]]];
  wLo = rDown[hLo (1 - rrB) - gUp (1 + rrB)^2];
  rLo = rDown[wLo/3 - pd["zB"]^2/(9 (1 - pd["zB"])^2)];
  ubd = rUp[(1/3) gUp (1 + rrB)^2/(1 - gUp (1 + rrB)^2)];
  Print["  (64, 97/16): |h| >= ", sci[hLo], ", |g| <= ", sci[gUp], ", certified |r_k| >= ", sci[rLo], " > ", sci[ubd], " = the bound without the al'-term"];
  ctrl["B6: MAJORANT TERM DROPPED (the al' term of the deflated cubic, i.e. the rate (122 - L)/3): at t = 64, level 116 + 1/16 the certified lower bound of |r_k| exceeds the bound (1/3)|g|(1+rr)^2/(1 - |g|(1+rr)^2)",
   rLo > ubd]];
(* (b) the g-term (the y^2 term of the cubic) dropped: refuted at (8, 47/16) *)
Module[{pd = pointData[8, 47/16], gLo, hUp, wLo, rLo, ubd},
  gLo = rDown[1/cbrtUp[pd["yUp"] pd["Ube"]]];
  hUp = rUp[pd["Hs"]/cbrtLo[pd["yLo"]] + pd["dUp"]^4 cbrtUp[pd["yUp"]] pd["H1"]];
  wLo = rDown[gLo (1 - rrB)^2 - hUp (1 + rrB)];
  rLo = rDown[wLo/3 - pd["zB"]^2/(9 (1 - pd["zB"])^2)];
  ubd = rUp[(1/3) hUp (1 + rrB)/(1 - hUp (1 + rrB))];
  Print["  (8, 47/16): |g| >= ", sci[gLo], ", |h| <= ", sci[hUp], ", certified |r_k| >= ", sci[rLo], " > ", sci[ubd], " = the bound without the g-term"];
  ctrl["B6: MAJORANT TERM DROPPED (the g term, i.e. the rate (L - 110)/3): at t = 8, level 113 - 1/16 the certified lower bound of |r_k| exceeds the bound (1/3)|h|(1+rr)/(1 - |h|(1+rr))",
   rLo > ubd]];
(* (c) the bh-term (Kaab) dropped from the big-root variation DP1: refuted at (8, 97/16) *)
Module[{pd = pointData[8, 97/16], al2Lo, bhLo, aabLo, DBvU, Dal2U, Dk5U, FkU, dmuLo, dvBLo, P1Lo, dp1d},
  al2Lo = rDown[pd["dLo"]^4 (1 - pd["e4"])/(1 + pd["e5"])^2];
  bhLo = rDown[pd["yLo"] (1 - pd["q"]) (1 - pd["e5"])^2/(1 + pd["e4"])^3];
  aabLo = rDown[al2Lo^2 bhLo];
  DBvU = rUp[pd["dUp"]^8/pd["yLo"] pd["DBn"]];
  Dal2U = rUp[pd["dUp"]^4 DBvU pd["A2f"]]; Dk5U = rUp[pd["dUp"]^3 DBvU pd["K5f"]]; FkU = rUp[pd["dUp"]^4 pd["Ka2n"] pd["idv"]^2];
  dmuLo = rDown[(aabLo/(1 + pd["dv"])^3 - pd["Fa"] Dal2U - FkU Dk5U)/(1 + pd["Lmu"])];
  dvBLo = rDown[al2Lo dmuLo - Dal2U (1 + pd["mu1"])];
  P1Lo = rDown[dvBLo/(1 + pd["dvF"]) - DBvU/(1 - pd["e5"])];
  dp1d = rUp[DBvU/(1 - pd["e5"]) + (Dal2U (1 + pd["mu1"]) + pd["dUp"]^4 pd["Ka2n"] (pd["Fa"] Dal2U + FkU Dk5U)/(1 - pd["Lmu"]))/(1 - pd["dvF"])];
  Print["  (8, 97/16): |al2^2 bh| >= ", sci[aabLo], ", |mu - mu0| >= ", sci[dmuLo], ", certified |P1 - c0| >= ", sci[P1Lo], " > ", sci[dp1d], " = DP1 without the bh-term"];
  ctrl["B6: MAJORANT TERM DROPPED (the bh term of the big root, i.e. the rate 122 - L): at t = 8, level 116 + 1/16 the certified lower bound of |P1 - c0| exceeds DP1 with Kaab = 0", P1Lo > dp1d]];

(* ================================================================================================================ *)
section["B7  summary of the certified statements"];
Print["  BAND [113, 116] (levels; E5&E6 normalisation lambda = Q4 Q5^2 lambda_C, y = |lambda| = e^{(L-110)t}), all t >= 8, all phases:"];
Print["   (i)   deflation: |mu - 1| <= ", sci[mu1max], ", |1 - vB| <= ", sci[dvFmax], "; f1 = B1 vB is a simple root, the three others are small: |v| <= ", sci[vsmallMax]];
Print["   (ii)  y_k = c_k (1 + r_k), c_k = e^{(ell_E56 + i pi (2k+1))/3} (B1/(B2 mu)) ((1 + q')/(B1 vB))^(1/3), |r_k| <= ", sci[R0max], " rho  (rho <= ", sci[rhoMax], ")"];
Print["   (iii) |dlog f1/dlog lambda| <= ", sci[C1], " e^{-(122-L)t};  |dlog f_k/dlog lambda - 1/3| <= ", sci[C3], " (e^{-(L-110)t/3} + e^{-(122-L)t/3})"];
Print["   (iv)  quartic-arm part of <gamma, dX'> = -(c_1/3) dell + eps dell, |eps| <= 2 e^{1/6} (|c_1| ", sci[W1rMax], " + N_s ", sci[KEmax], ") rho <= ", sci[Kroots], " rho over the 126 roots"];
Print["   (v)   labels: f1 = B1 vB; sector k = t_k of E5&E6 (levels [113 - 1/16, 113 + 17/32]) = v_{k+2} of p6 (levels [114 + 1/16, 116 + 1/16]);",
  " canonical chart: f3 = sector 0, f4 = sector 1, f2 = sector 2"];

(* ================================================================================================================ *)
If[writeOut, Module[{topNodes, dag, file = FileNameJoin[{myDir, "data", "band.m"}], data},
   topNodes = {"KE", "W1p", "W1r", "R0", "rho", "Z0", "G0", "H1", "Hs", "Pmu", "Lmu", "zB", "Lr", "rB", "vsmall", "ratioS", "DBn", "nlq", "mu1", "dvF", "q"};
   dag = Association[# -> ndDef[#] & /@ nodesOf[bx /@ topNodes]];
   data = <|
     "agent" -> "w5-band (E7 large radius, workflow 5, stage D part 2)", "date" -> "7 Oct 2026", "tD" -> 8,
     "band" -> <|"levels" -> bandLevels, "offsets" -> bandOff, "widenedLevels" -> 110 + bandOffW, "widenedOffsets" -> bandOffW,
        "normalisation" -> "lambda = Lambda/kappa_{E5&E6} = Q4 Q5^2 lambda_C, y = |lambda| = e^{(L - 110) t}, offset s = L - 110, delta = e^{-t}; the pointwise bounds hold on the widened band, the density (Cauchy) bounds on the band",
        "meaning" -> "a region of levels without a corner between the region of E5&E6 (below 113) and the region of p6 (above 116); the quartic arm {4,5,6} is compared there with its tropical slope"|>,
     "rate" -> <|"rho" -> Function[{L, t}, Exp[-(L - 110) t/3] + Exp[-(122 - L) t/3]], "rhoYDelta" -> Function[{y, delta}, y^(-1/3) + delta^4 y^(1/3)],
        "bigRoot" -> Function[{L, t}, Exp[-(122 - L) t]], "bigRootYDelta" -> Function[{y, delta}, delta^12 y],
        "rateExponent" -> "rho <= 2 e^{-r t} with r(L) = min((L - 110)/3, (122 - L)/3) (piecewise linear, break point 116); r >= 1 on [113, 116]; the big root has rate 122 - L >= r"|>,
     "constants" -> <|"C1" -> C1, "C3" -> C3, "KE" -> KEmax, "W1p" -> W1pMax, "W1r" -> W1rMax, "R0" -> R0max, "e16" -> e16, "e12" -> e12,
        "Kroots" -> Kroots, "c1Max" -> coefData["c1Max"], "NsMax" -> coefData["NsMax"],
        "Kformula" -> "K(gamma) = 2 e^{1/6} (|c_1(gamma)| W1r + N_s(gamma) KE), c(gamma) = (a456, b456 - a456, c456 - b456, -c456) (LR7/a1 (c)), N_s = |c_2| + |c_3| + |c_4|"|>,
     "statements" -> <|
        "i" -> "deflation: the mu-map F1(mu) = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3, vB = 1 - al2 mu, is a self-map and contraction of {|mu - 1| <= 1/100}; vB is a root of P, f1 = B1 vB; |mu - 1| <= Pmu, |1 - vB| <= dvF",
        "ii" -> "for each k = 0, 1, 2 the cube-root map T(r) = (1 + g(1 + r)^2 - h(1 + r))^(1/3) - 1, g = 1/c_k, h = al'/c_k^2, is a self-map and contraction of {|r| <= 1/10}; the small roots are v_k = al2 mu c_k (1 + r_k) with |r_k| <= rho R0, distinct, |v_k| <= vsmall < |vB|/2",
        "iii" -> "|dlog f1/dlog lambda| <= C1 e^{-(122 - L) t} and |dlog f_k/dlog lambda - 1/3| <= C3 rho (k = the three small roots), on the band, all t >= 8, all phases",
        "iv" -> "for every root gamma the quartic-arm part sum_i c_i(gamma) dlog f_i of <gamma, dX'> equals -(c_1(gamma)/3) dell + eps dell with |eps| <= K(gamma) rho; its primitive F_q = sum_i c_i log f_i + (c_1/3) ell - const is holomorphic on the widened band with |F_q| <= (|c_1| W1r + N_s KE) rho, so |d^k F_q/dell^k| <= k! 2^k e^{1/6} (|c_1| W1r + N_s KE) rho on the band (Cauchy, radius 1/2)",
        "v" -> "labels: f1 = B1 vB is v1 of p6 and f1 of E5&E6; the small root of sector k (the root near Q6 e^{(ell_E56 + i pi (2k+1))/3}) is t_k of E5&E6 on the lower overlap and v_{k+2} of p6 on the upper overlap; in the canonical chart f3 = sector 0, f4 = sector 1, f2 = sector 2 ((I3) of LR7/b, now certified)"|>,
     "validity" -> ({#[[1]], #[[2]], #[[3]]} & /@ resBand),
     "profile" -> profile, "profileKeys" -> {"sLo", "sHi", "KE", "W1p", "R0", "rho", "Pmu", "zB"},
     "matching" -> <|"lower" -> <|"overlapOffsets" -> loOv, "overlapLevels" -> 110 + loOv, "AloMax" -> AloMax, "validity" -> ({#[[1]], #[[2]], #[[3]]} & /@ resLo),
           "e56TierS" -> ({#[[1]], #[[2]], #[[3]]} & /@ res56)|>,
        "upper" -> <|"overlapOffsets" -> hiOv, "overlapLevels" -> 110 + hiOv, "AhiMax" -> AhiMax, "MbigLower" -> Mlo, "p6constants" -> pc, "validity" -> ({#[[1]], #[[2]], #[[3]]} & /@ resHi)|>|>,
     "labels" -> <|"big" -> "f1 = B1 vB", "sector" -> "sector k (k = 0, 1, 2): f = Q6 e^{(ell_E56 + i pi (2k+1))/3} ((1 + q')/(B1 vB))^(1/3) (1 + r_k) = e^{(ell_p6 + i pi (2k+1))/3} ((1 + q')/(B1 vB))^(1/3) (1 + r_k)",
        "E5E6" -> "sector k = t_k (A2 top label of E5&E6)", "p6" -> "sector k = v_{k+2} (A3 bottom label of p6)", "canonical" -> "f2 = sector 2 (t2, v4), f3 = sector 0 (t0, v2), f4 = sector 1 (t1, v3)"|>,
     "maximalBand" -> <|"widenedOffsets" -> {sLoW, sHiW}, "usableLevels" -> {110 + sLoW + wid, 110 + sHiW - wid}, "failAbove" -> whyHi, "failBelow" -> whyLo,
        "localisationAloneDownTo" -> sLocW, "note" -> "steps of 1/16 at fixed parameters rmu = 1/100, rr = 1/10; the lower end is that of the normalisation of the big-root bound by e^{-(122-L)t} (below level 112 the base variation e^{-(L-102)t} dominates)"|>,
     "majorants" -> <|"top" -> (bx /@ topNodes), "names" -> topNodes, "nodes" -> dag, "language" -> "d3q-lib.wl (d3-quart): inv1m[e] = 1/(1 - e), phiF[e] = e/(1 - e), invSqrt1m[e] = 1/sqrt(1 - e), opsInv[e] = 1/(1 + sqrt(1 - e)), sqrtU, cbrtU, maxF, minF, expF, nlog1m[e] = -log(1 - e); dl = delta, yy = y"|>,
     "parameters" -> <|"rmu" -> rmuB, "rr" -> rrB, "rhoPolydisc" -> rho, "nuBar" -> nuBar, "epsU" -> epsU|>,
     "inputs" -> <|"d3q-lib.wl" -> "ce5badd8 (byte copy of LR7D4/d3-quart)", "d3q-maj.wl" -> "c3fc38bd (byte copy)", "local-p6.m" -> p6hash,
        "e7-levi.m" -> "LR7/a1/data/e7-levi.m", "e7-corners.m" -> "LR7/a1/e7-corners.m"|>,
     "scripts" -> {"band-maj.wl", "band-a.wls", "band-b.wls", "band-c.wls (sanity)"},
     "note" -> "agent w5-band, workflow 5 (7 Oct 2026): certified tail bound of the true quartic arm on the corner-free band [113, 116]; all bounds exact rationals rounded outward, for all t >= 8 by the box method with proved monotonicity in t"|>;
   Global`pkgPut[data, file];
   Print["  wrote ", file, "  (sha256 ", Global`pkgFileHash[file, "SHA256", All, "HexString"], ")"]]];

summaryExit[];
