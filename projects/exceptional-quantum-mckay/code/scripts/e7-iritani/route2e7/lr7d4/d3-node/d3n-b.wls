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
(* d3n-b.wls [tD] [c1] [c2] [out] -- agent d3-node (workflow 4, stage D part 1): CERTIFIED bounds for the base and the node chart C-+ of E7,
   the analogue of lem:E6Ilocal (b) and of the node row of (c), with lem:E6Itails (c).  EXACT RATIONAL ARITHMETIC in every decision
   (N[] only prints, and chooses candidate radii that are then verified exactly).  Arguments: tD (default 8), c1 (default 1/4), c2 (default
   1/16), out (write data/local-base-t<tD>.m and data/local-C-t<tD>.m only if the fourth argument is "out" and all checks pass).
   Notation: ep = e^{-t/2}, delta = ep^2, |Q_k| = ep^(2 dd_k) exactly along the path; eB a certified rational upper bound and eL a rational
   lower bound of e^{-tD/2}; z = |w3|; u = (a1, a2, b3, b2, b1, g) the base unknowns (S-index 1, 2, 4, 5, 6, 7); rho = 1/100 the radius of
   the base polydisc.  Every majorant is built from the exact Levi form (d3n-a) by replacing coefficients by their moduli; every claim
   "for all t >= tD" is reduced to polynomials in ep with non-negative coefficients and non-negative exponents (checked by monoEpQ, so
   non-decreasing in ep) evaluated at eB.
   B1  the base map Psi(u) = sigma - R(u, 1/w3): self-map of {|u_j - 1| <= rho} and contraction, for all |w3| >= c1 ep, t >= tD.
   B2  the node-3 equation: the upper root for |lambda_C| >= Lam0 (the unique root in the chart, |w3 + lambda_C| <= nu(|lambda_C|)), and
       |dlog w3/dlog lambda_C - 1| <= Kw/|lambda_C| for |lambda_C| >= Lamw.
   B3  the node chart c1 ep <= |w3| <= c2/delta: |Delta_C| <= DeltaBar, |L - L0| <= LBar (L = log(w2 w4 w7), L0 = log(sigma2 sigma4 sigma7)),
       the arm fixed points v1, v2 (cubic), v4, v5, v6 (quartic), v7, and the A1 parameters of the three arms at the bottom.
   B4  Cauchy bounds of radius 1/2 in log w3.
   B5  the tail of the C model (lem:E6Itails (c)).
   B6  the offset ranges (relative to level 102) and the frontiers in c1 and c2 (how wide the method goes).
   B7  exact controls (each must be detected): range ends moved past the certified ones, majorant terms dropped (Delta_C grade one, R_2
       grade one), a wrong reference (L0 -> 0), a tail constant below the true one, Lam0 and nu0 too small, a too-small eB.
   History: run 1 (logs/d3n-b-run1.log) failed one check, "kappa < 1/1000" for the node-3 contraction: kappa = 1.39e-3; the threshold
   1/1000 was an arbitrary choice of this script, the proof needs kappa < 1; now kappa <= 1/2 is checked (E6's loc-e E2 used 1/2) and the
   value is printed.  Run 1 also showed slow exact arithmetic (eL had thousands of digits: now rounded down to 9 digits) and 0^0 in the
   exponential partial sum at x = 0 (fixed in d3n-lib.wl); the c2 frontier is now found by solving for the radii instead of a slack-11/10
   iteration (which cannot converge near the frontier). *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "d3n-lib.wl"];
argsB = Rest[$ScriptCommandLine];
tD = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 8];
c1 = If[Length[argsB] >= 2, ToExpression[argsB[[2]]], 1/4];
c2 = If[Length[argsB] >= 3, ToExpression[argsB[[3]]], 1/16];
writeOut = Length[argsB] >= 4 && argsB[[4]] === "out";
(* mode "relaxed" (fifth argument; DIAGNOSTIC runs at tD < 8 only, never with out): the constants chosen for tD = 8 are replaced by
   nu0 = 101/100, Lipschitz target 1/100, tail constant 11/4, offset target 1/4, wall-point control factor 1/8 *)
relaxed = Length[argsB] >= 5 && argsB[[5]] === "relaxed";
If[relaxed && writeOut, Print["relaxed mode is diagnostic only: no data are written"]; writeOut = False];
rho = 1/100; Lam0 = 2; nu0 = If[relaxed, 101/100, 1001/1000]; Lamw = 4; LamT = 4;
lipTarget = If[relaxed, 1/100, 1/1000]; ktTarget = If[relaxed, 11/4, 67/25]; sigTarget = If[relaxed, 1/4, 1/2]; etaFactor = If[relaxed, 1/8, 1/4];
Print["  constants: nu0 = ", nu0, ", Lipschitz target ", lipTarget, ", tail constant ", ktTarget, ", offset target ", sigTarget, ", wall-point control factor ", etaFactor, If[relaxed, "   (RELAXED, diagnostic)", ""]];
Print["d3n-b.wls   ", DateString[], "   tD = ", tD, "   c1 = ", c1, "   c2 = ", c2, "   rho = ", rho, "   Lam0 = ", Lam0, "   nu0 = ", nu0, "   write: ", writeOut];

(* ================================================================================================================ *)
section["B0  eB >= e^{-tD/2} >= eL"];
eB = epZero[tD];
eL = Floor[10^9/expBounds[tD/2][[2]]]/10^9;                               (* rounded DOWN: eL <= 1/(upper enclosure of e^{tD/2}) <= e^{-tD/2} *)
Print["  eB = ", eB, " = ", N[eB, 10], ";  eL = ", eL, ";  e^{-tD/2} = ", N[Exp[-tD/2], 12]];
chk["B0: e^{-tD/2} < eB (partial sum of the exponential series exceeds 1/eB, all terms positive)", epCertQ[tD, eB]];
chk["B0: eL <= e^{-tD/2} (eL <= 1/(rational upper enclosure of e^{tD/2})) and eL < eB", eL <= 1/expBounds[tD/2][[2]] && eL < eB];
ctrl["B0: eB - 2/10^6 is not certified (the certificate can fail)", ! epCertQ[tD, eB - 2/10^6]];

(* ================================================================================================================ *)
section["B1  the base map: self-map and contraction for |w3| >= c1 e^{-t/2}"];
sdev = Table[qMajSym[sig7[[baseIdx[[j]]]] - 1], {j, 6}];                (* |sigma_{i_j} - 1| <= sdev_j(ep) *)
Mj = Table[majSym[RW[[baseIdx[[j]]]]] /. rh -> rho, {j, 6}];            (* |R_{i_j}(u, 1/w3)| <= Mj(ep, YY) on the polydisc, |1/w3| <= YY *)
Lj = Table[lipSym[RW[[baseIdx[[j]]]]] /. rh -> rho, {j, 6}];
M3 = majSym[RW[[3]]] /. rh -> rho;
R3rest = Expand[RW[[3]] - Qv[3] aS[2] bS[3] gS wv];
M3rest = majSym[R3rest] /. rh -> rho;
sdev3 = qMajSym[sig7[[3]] - 1]; sdev3p = qMajSym[sig7[[3]] - 1 - Qv[3]];
nonNegPolyQ[e_, vars_] := Module[{x = Expand[e]}, x === 0 || (PolynomialQ[x, vars] && AllTrue[CoefficientRules[x, vars][[All, 2]], (Element[#, Rationals] && # >= 0) &])];
chk["B1: all majorants Mj, Lj, M3, M3rest are polynomials in (ep, YY) with non-negative rational coefficients (so non-decreasing in ep and in YY >= 1/|w3|)",
  AllTrue[Join[Mj, Lj, {M3, M3rest}], nonNegPolyQ[#, {ep, YY}] &] && AllTrue[Join[sdev, {sdev3, sdev3p}], nonNegPolyQ[#, {ep}] &]];
b1Check[cc_] := Module[{inn, lip, mono, vIn, vLip},
   inn = Table[Expand[(sdev[[j]] + Mj[[j]]) /. YY -> 1/(cc ep)], {j, 6}];
   lip = Table[Expand[Lj[[j]] /. YY -> 1/(cc ep)], {j, 6}];
   mono = AllTrue[Join[inn, lip], monoEpQ];
   vIn = inn /. ep -> eB; vLip = lip /. ep -> eB;
   <|"mono" -> mono, "in" -> vIn, "lip" -> vLip, "ok" -> (mono && Max[vIn] < rho && Max[vLip] < 1)|>];
B1 = b1Check[c1];
Print["  sup |Psi_j - 1| on the polydisc, |w3| >= c1 e^{-t/2}, t >= tD (a1, a2, b3, b2, b1, g): ", sci /@ B1["in"]];
Print["  Lipschitz rows (sum_l sup |dR_j/du_l|): ", sci /@ B1["lip"]];
chk["B1: every majorant (|sigma_j - 1| + sup |R_j|, and the Lipschitz rows) at |w3| = c1 ep is a polynomial in ep with non-negative rational coefficients and non-negative exponents (so the values at eB bound all t >= tD, and all |w3| >= c1 e^{-t/2})", B1["mono"]];
chk["B1: Psi maps the polydisc {|u_j - 1| <= 1/100} into {|u_j - 1| <= rhoStar}, rhoStar = " <> sci[Max[B1["in"]]] <> " < 1/100, for all |w3| >= c1 e^{-t/2}, t >= tD", Max[B1["in"]] < rho];
LipB1 = Max[B1["lip"]];
chk["B1: Psi is a contraction in the max norm with Lipschitz constant <= " <> sci[LipB1] <> " (< " <> ToString[InputForm[lipTarget]] <> ")", LipB1 < lipTarget];
u1 = {1 + Qv[1] + Qv[1] Qv[2], 1 + Qv[2] + Qv[1] Qv[2], 1 + Qv[4] + Qv[4] Qv[5] + Qv[4] Qv[5] Qv[6],
   1 + Qv[5] + Qv[4] Qv[5] + Qv[5] Qv[6] + Qv[4] Qv[5] Qv[6] + Qv[4] Qv[5]^2 Qv[6], 1 + Qv[6] + Qv[5] Qv[6] + Qv[4] Qv[5] Qv[6], 1 + Qv[7]};
u1dev = Table[qMajSym[u1[[j]] - 1] /. ep -> eB, {j, 6}];
chk["B1: the base data at X' = X (w3 = 1), u(1) of d3n-a A2, lie in the polydisc: max |u_j(1) - 1| <= " <> sci[Max[u1dev]] <> " < 1/100 (so the fibre's base data along every path in the chart are the fixed point u(w3))", Max[u1dev] < rho];
eJ = Table[sdev[[j]] + Mj[[j]], {j, 6}];                                 (* |u_j - 1| <= eJ_j(ep, 1/|w3|) *)
Print["  leading forms at fixed |w3| (YY = 1/|w3|): |u_j - sigma_j| <= ", Table[Normal[Series[Mj[[j]], {ep, 0, Min[laurentTerms[Mj[[j]] /. YY -> 1, ep][[All, 2]]]}]], {j, 6}]];

(* ================================================================================================================ *)
section["B2  node 3: the upper root for |lambda_C| >= Lam0, and its derivative"];
nuLow = Expand[1 + sdev3 + (M3 /. YY -> 1/(c1 ep))];                      (* any chart root: |w3 + lambda_C| <= nuLow *)
nuOfL[LL_] := 1 + sdev3 + (M3 /. YY -> 1/(LL - nu0));                   (* the upper root at |lambda_C| = LL >= Lam0 *)
Zmin = Lam0 - nu0;
nuLowB = nuLow /. ep -> eB;
Module[{n1 = Expand[nuOfL[Lam0]], n2, kap, okR},
  n2 = Expand[1 + sdev3 + (M3 /. YY -> 1/(Lam0 - nuLowB))];
  kap = Expand[2 (M3 /. YY -> 2/Zmin)/Zmin];
  okR = monoEpQ[nuLow - 1] && monoEpQ[n1 - 1] && monoEpQ[n2 - 1] && monoEpQ[kap];
  Print["  nuLow (any chart root) <= ", N[nuLowB, 10], ";  nu(Lam0) <= ", N[n1 /. ep -> eB, 10], ";  refined bound for a chart root at |lambda_C| >= Lam0: ", N[n2 /. ep -> eB, 10],
   ";  contraction constant kappa <= ", sci[kap /. ep -> eB]];
  chk["B2: monotonicity: nuLow - 1, nu(Lam0) - 1, the refined bound - 1 and kappa are polynomials in ep with non-negative coefficients and exponents", okR];
  chk["B2: every root of the node-3 equation in the chart (|w3| >= c1 e^{-t/2}) has |w3 + lambda_C| <= nuLow, and for |lambda_C| >= Lam0 = 2 it lies in the disc D = {|w3 + lambda_C| <= nu0 = " <> ToString[InputForm[nu0]] <> "} (refined bound <= nu0)",
   (n2 /. ep -> eB) <= nu0 && Lam0 - nuLowB > c1 eB];
  chk["B2: the map Z -> sigma_3 - lambda_C - R_3(u(Z), 1/Z) sends D into itself (nu(Lam0) <= nu0) and contracts with kappa = 2 M_3(2/Zmin)/Zmin <= 1/2 (Cauchy on discs of radius |Z|/2 >= Zmin/2 >= c1 e^{-t/2}); so for |lambda_C| >= 2 the node-3 equation has exactly one root in the chart (the upper root)",
   (n1 /. ep -> eB) <= nu0 && (kap /. ep -> eB) <= 1/2 && Zmin/2 >= c1 eB];
  nuAtLam0 = n1 /. ep -> eB; kapB2 = kap /. ep -> eB];
(* derivative: Dw(LL) = (q + p + q p)/((1 - q)(1 - p)), q = nu(LL)/LL, p = 2 M3(2/(LL - nu0))/(LL - nu0).  LL Dw(LL) = (nu + LL p + nu p)/((1-q)(1-p)) is
   non-increasing in LL (nu, p, q non-increasing as M3 is a polynomial in YY with non-negative coefficients; LL p = 2 M3 LL/(LL - nu0) with
   LL/(LL - nu0) decreasing) and non-decreasing in ep (nu - 1, p polynomials in ep with non-negative coefficients). *)
pOfL[LL_] := 2 (M3 /. YY -> 2/(LL - nu0))/(LL - nu0);
DwOf[LL_] := Module[{q = nuOfL[LL]/LL, p = pOfL[LL]}, (q + p + q p)/((1 - q) (1 - p))];
Module[{qv = nuOfL[Lamw]/Lamw /. ep -> eB, pv = pOfL[Lamw] /. ep -> eB, Kw},
  Kw = Lamw DwOf[Lamw] /. ep -> eB;
  Print["  at |lambda_C| = Lamw = 4: q = ", N[qv, 8], ", p = ", sci[pv], ";  Kw = Lamw Dw(Lamw) = ", N[Kw, 8]];
  chk["B2: monotonicity of the derivative bound in ep: nu(Lamw) - 1 and p(Lamw) are polynomials in ep with non-negative coefficients and exponents",
   monoEpQ[Expand[nuOfL[Lamw] - 1]] && monoEpQ[Expand[pOfL[Lamw]]]];
  chk["B2: |dlog w3/dlog lambda_C - 1| <= Kw/|lambda_C| with Kw = " <> ToString[N[rndUp[Kw, 6], 6]] <> " for |lambda_C| >= 4, all t >= tD (q, p < 1)", qv < 1 && pv < 1 && Kw < 2];
  KwB2 = rndUp[Kw, 6]];
nuSym = Expand[1 + sdev3] + (M3 /. YY -> 1/(LL - nu0));                 (* stored: nu as an explicit function of ep and LL = |lambda_C| *)
(* E6 comparison: lem:E6Ilocal(b) states |w3 + lambda_C| <= 1.00035 for |lambda_C| >= e^{t/2}; here nu(e^{t/2}) for all t >= tD (nu decreasing in LL and in t) *)
Module[{LLlo = expBounds[tD/2][[1]], v},
  v = nuSym /. {LL -> LLlo, ep -> eB};
  Print["  nu(e^{t/2}) <= ", N[v, 10], " for all t >= tD (E6: 1.00035)"];
  chk["B2: for |lambda_C| >= e^{t/2}: |w3 + lambda_C| <= nu(e^{t/2}) <= 1.00035 (the E6 constant), all t >= tD", v <= 100035/100000 && monoEpQ[Expand[(nuSym /. LL -> LLlo) - 1]]];
  nuHalf = v];
Print["  nu(|lambda_C|) leading: 1 + ", Normal[Series[(nuSym - 1) /. LL -> 1/ii + nu0, {ep, 0, 4}]] /. ii -> 1/(LL - nu0)];

(* ================================================================================================================ *)
section["B3  the node chart: c1 e^{-t/2} <= |w3| <= c2 e^t"];
(* ---- Delta_C (valid for all |w3| >= c1 ep) ---- *)
eZ = eJ /. YY -> 1/zz;
E246 = (1 + eZ[[2]]) (1 + eZ[[3]]) (1 + eZ[[6]]) - 1;                    (* |a2 b3 g - 1| *)
DeltaBar = sdev3p + ep^2 E246/zz + (M3rest /. YY -> 1/zz);
Module[{dlo = Expand[(DeltaBar /. zz -> c1 ep)/ep^3]},
  chk["B3: DeltaBar(c1 ep)/ep^3 is a polynomial in ep with non-negative coefficients and exponents (and DeltaBar is non-increasing in |w3|): |Delta_C(w3)| <= DeltaBar(|w3|) <= KDelta e^{-3t/2} for all |w3| >= c1 e^{-t/2}, t >= tD", monoEpQ[dlo]];
  KDelta = rndUp[dlo /. ep -> eB, 6];
  Print["  KDelta = ", N[KDelta, 6], ";  DeltaBar at |w3| = c1 ep, ep, 1, 1/ep (t = tD, ep = eB): ", sci /@ ({DeltaBar /. zz -> c1 eB, DeltaBar /. zz -> eB, DeltaBar /. zz -> 1, DeltaBar /. zz -> 1/eB} /. ep -> eB)]];
Print["  DeltaBar leading at fixed |w3|: ", Collect[Normal[Series[DeltaBar, {ep, 0, 5}]], ep, Simplify]];
(* ---- the arm fixed points: phi(v) = 1 - P - B/v + G/v^2 - H/v^3 on |v - 1| <= ta: |phi - 1| <= P + B/(1-ta) + G/(1-ta)^2 + H/(1-ta)^3,
   |phi'| <= B/(1-ta)^2 + 2 G/(1-ta)^3 + 3 H/(1-ta)^4 ---- *)
imgG[{P_, B_, G_, H_}, ta_] := P + B/(1 - ta) + G/(1 - ta)^2 + H/(1 - ta)^3;
lipG[{P_, B_, G_, H_}, ta_] := B/(1 - ta)^2 + 2 G/(1 - ta)^3 + 3 H/(1 - ta)^4;
(* candidate radius: the smallest root of img(ta) = ta at the top end, found numerically (convex g(ta) = img(ta) - ta: ternary search for
   its minimum, bisection below it), rounded up; returns 1/2 if there is none in [0, 1/2).  The radius is then VERIFIED exactly. *)
radiusTop[cfT_] := Module[{g, lo = 0, hi = 1/2, a, b, m1, m2, it},
   g[x_?NumericQ] := N[imgG[cfT, x] - x, 40];
   a = 0; b = 499/1000;
   Do[m1 = a + (b - a)/3; m2 = b - (b - a)/3; If[g[m1] < g[m2], b = m2, a = m1], {120}];
   If[g[(a + b)/2] >= 0, Return[1/2]];
   lo = 0; hi = (a + b)/2;
   Do[If[g[(lo + hi)/2] > 0, lo = (lo + hi)/2, hi = (lo + hi)/2], {150}];
   Min[1/2, rndUp[hi (1 + 10^-6), 8]]];
b3Certify[cc_] := Module[{topC, cf2, cf4, cf7, t2, t4, t7, t1, t5, t6, x2, x4, x7, cfv1, cfv5, cfv6, x1, x5, x6, F4c, maps, okMaps, rows = {},
    LbBase, LbArm, LBar, baseLo, argsTop, vals, Lsup, xE21, xE45, lamE21, lamE45, lamP7, okA1, numT},
   topC[e_] := Expand[e /. zz -> cc/ep^2];
   numT[e_] := e /. zz -> cc/eB^2 /. ep -> eB;
   (* coefficient bounds (base in the polydisc, z = |w3|): {P, B, G, H} *)
   cf2 = {0, ep^2 zz (1 + rho)/(1 - rho)^2, ep^6 zz^2/(1 - rho)^3, 0};                         (* beta2, gamma2 *)
   cf4 = {0, ep^4 zz (1 + rho)/(1 - rho)^2, ep^14 zz^2 (1 + rho)/(1 - rho)^3, ep^32 zz^3/(1 - rho)^4};   (* beta4, gamma4, eta4 *)
   cf7 = {0, ep^10 zz/(1 - rho)^2, 0, 0};                                                        (* beta7 *)
   t2 = radiusTop[numT /@ cf2]; t4 = radiusTop[numT /@ cf4]; t7 = radiusTop[numT /@ cf7];
   x2 = imgG[cf2, t2]; x4 = imgG[cf4, t4]; x7 = imgG[cf7, t7];
   (* v1 = w1/a1: v1 = 1 - C - A/v1, A = Q1 a2 v2/a1^2, C = Q1 Q2 w3/(a1 a2 v2) *)
   cfv1 = {ep^4 zz/((1 - rho)^2 (1 - t2)), ep^2 (1 + rho) (1 + t2)/(1 - rho)^2, 0, 0};
   t1 = radiusTop[numT /@ cfv1]; x1 = imgG[cfv1, t1];
   (* v5 = w5/b2: v5 = 1 - P5 - A5/v5 + G5/v5^2 with f4 = Q4 Q5 Q6 w3/w4 *)
   F4c = ep^18 zz/((1 - rho) (1 - t4));
   cfv5 = {ep^10 zz ((1 + rho) + F4c)/((1 - rho)^2 (1 - t4)), ep^6 (1 + rho) (1 + t4) ((1 + rho) + F4c)/(1 - rho)^2, ep^20 (1 + rho)^2 (1 + t4)^2/(1 - rho)^3, 0};
   t5 = radiusTop[numT /@ cfv5]; x5 = imgG[cfv5, t5];
   (* v6 = w6/b1: v6 = 1 - C6 - F6 - A6/v6, A6 = Q6 b2 v5/b1^2, C6 = Q5 Q6 b3 v4/(b2 v5 b1), F6 = f4/b1 *)
   cfv6 = {ep^14 (1 + rho) (1 + t4)/((1 - rho)^2 (1 - t5)) + F4c/(1 - rho), ep^8 (1 + rho) (1 + t5)/(1 - rho)^2, 0, 0};
   t6 = radiusTop[numT /@ cfv6]; x6 = imgG[cfv6, t6];
   maps = {{"v2", cf2, t2}, {"v4", cf4, t4}, {"v7", cf7, t7}, {"v1", cfv1, t1}, {"v5", cfv5, t5}, {"v6", cfv6, t6}};
   okMaps = True;
   Do[Module[{imT = topC[imgG[m[[2]], m[[3]]]], liT = topC[lipG[m[[2]], m[[3]]]], okm},
      okm = monoEpQ[imT] && monoEpQ[liT] && m[[3]] < 1/2 && (imT /. ep -> eB) <= m[[3]] && (liT /. ep -> eB) < 1 &&
        AllTrue[m[[2]], nonNegPolyQ[# /. zz -> zt, {ep, zt}] &];
      AppendTo[rows, {m[[1]], N[m[[3]], 6], N[(imT /. ep -> eB)/m[[3]], 6], sci[liT /. ep -> eB], okm}];
      okMaps = okMaps && okm], {m, maps}];
   (* L *)
   LbBase = Sum[ups[(Mj[[j]] /. YY -> 1/zz)/(1 - sdev[[j]])], {j, {2, 3, 6}}];
   LbArm = {ups[x2], ups[x4], ups[x7]};
   LBar = LbBase + Total[LbArm];
   baseLo = Table[{Expand[Mj[[j]] /. YY -> 1/(c1 ep)], sdev[[j]]}, {j, {2, 3, 6}}];
   argsTop = topC /@ {x2, x4, x7};
   vals = Join[Table[(b[[1]]/(1 - b[[2]])) /. ep -> eB, {b, baseLo}], argsTop /. ep -> eB];
   Lsup = rndUp[Total[ups /@ vals], 6];
   (* the A1 parameters at the bottom *)
   xE21 = cf2[[2]] (1 + x1)/(1 - x2)^2; xE45 = cf4[[2]] (1 + x5)/(1 - x4)^2;
   lamE21 = xE21/(1 - xE21)^2; lamE45 = xE45/(1 - xE45)^2; lamP7 = cf7[[2]];
   (* monotone at the top end: beta-bound constant or a polynomial in ep, x1, x2, x4, x5 polynomials in ep (checked in okMaps) *)
   okA1 = (topC[xE21] /. ep -> eB) < 1 && (topC[xE45] /. ep -> eB) < 1 && monoEpQ[topC[cf2[[2]]]] && monoEpQ[topC[cf4[[2]]]];
   <|"c2" -> cc, "rows" -> rows, "okMaps" -> okMaps, "tau" -> <|"v1" -> t1, "v2" -> t2, "v4" -> t4, "v5" -> t5, "v6" -> t6, "v7" -> t7|>,
     "x" -> <|"v1" -> x1, "v2" -> x2, "v4" -> x4, "v5" -> x5, "v6" -> x6, "v7" -> x7|>,
     "LbBase" -> LbBase, "LbArm" -> LbArm, "LBar" -> LBar,
     "monoL" -> (AllTrue[Flatten[baseLo], monoEpQ] && AllTrue[argsTop, monoEpQ]), "vals" -> vals, "okL" -> (Max[vals] < 1), "Lsup" -> Lsup,
     "A1" -> <|"E2&E1 |e3/e2|" -> xE21, "E2&E1 |lamEx|" -> lamE21, "E4&E5 |f4/f3|" -> xE45, "E4&E5 |lamEx|" -> lamE45, "p7 |lamEx|" -> lamP7|>,
     "A1top" -> {topC[xE21] /. ep -> eB, topC[xE45] /. ep -> eB}, "okA1" -> okA1,
     "ok" -> (okMaps && Max[vals] < 1 && AllTrue[Flatten[baseLo], monoEpQ] && AllTrue[argsTop, monoEpQ] && okA1)|>];
B3 = b3Certify[c2];
Print["  {map, radius, image/radius at the top end, Lipschitz, ok}: ", B3["rows"]];
chk["B3: the arm maps for v2 = w2/a2 (cubic), v4 = w4/b3 (quartic), v7 = w7/g (quadratic), and v1 = w1/a1, v5 = w5/b2, v6 = w6/b1, map their discs into themselves and contract, for all c1 e^{-t/2} <= |w3| <= c2 e^t, t >= tD (coefficient bounds polynomials in (ep, |w3|) with non-negative coefficients; at |w3| = c2 e^t polynomials in ep with non-negative exponents)", B3["okMaps"]];
chk["B3: LBar monotonicity: the base arguments M_j/(1 - sdev_j) at |w3| = c1 ep and the arm arguments x2, x4, x7 at |w3| = c2 e^t are built from polynomials in ep with non-negative coefficients and exponents (base parts non-increasing, arm parts non-decreasing in |w3|)", B3["monoL"]];
Print["  arguments of ups at the range ends (t = tD): base (a2, b3, g) ", sci /@ B3["vals"][[1 ;; 3]], ", arms (v2, v4, v7) ", sci /@ B3["vals"][[4 ;; 6]]];
chk["B3: validity of the logarithm bounds: every argument of ups is <= 1/2 on the whole range, all t >= tD", Max[B3["vals"]] <= 1/2];
LsupB3 = B3["Lsup"]; LBar = B3["LBar"]; LbBase = B3["LbBase"]; LbArm = B3["LbArm"];
chk["B3: t-independent bound: |L - L0| <= LBar <= LBarSup := " <> ToString[N[LsupB3, 6]] <> " on the whole range c1 e^{-t/2} <= |w3| <= c2 e^t, all t >= tD (base parts at the lower end plus arm parts at the upper end)", LsupB3 < 1/10];
Print["  LBar at |w3| = c1 ep, ep, 1, 10, 1/(16 delta), c2/delta (t = tD): ", sci /@ ((LBar /. ep -> eB /. zz -> #) & /@ {c1 eB, eB, 1, 10, 1/(16 eB^2), c2/eB^2})];
Print["  LBar leading at fixed |w3|: ", Collect[Normal[Series[LBar, {ep, 0, 4}]], ep, Simplify]];
Print["  at the top end (t = tD): |e3/e2| <= ", sci[B3["A1top"][[1]]], ", |f4/f3| <= ", sci[B3["A1top"][[2]]], ";  |lamEx_{E2&E1}| <= ", sci[B3["A1"]["E2&E1 |lamEx|"] /. zz -> c2/eB^2 /. ep -> eB],
  ", |lamEx_{E4&E5}| <= ", sci[B3["A1"]["E4&E5 |lamEx|"] /. zz -> c2/eB^2 /. ep -> eB], ", |lamEx_p7| <= ", sci[B3["A1"]["p7 |lamEx|"] /. zz -> c2/eB^2 /. ep -> eB]];
chk["B3: the A1 parameters of the three arms at the bottom are bounded on the whole range (|e3/e2| < 1/10, |f4/f3| < 1/10 at the top end; monotone)", B3["okA1"] && Max[B3["A1top"]] < 1/10];
(* the start of the continuation: at X' = X (w3 = 1, inside the chart) the true arm data are v2 = 1/a2(1), v1 = 1/a1(1), v4 = 1/b3(1),
   v5 = 1/b2(1), v6 = 1/b1(1), v7 = 1/g(1) (all w_j = 1); each must lie in its disc |v - 1| <= tau, so that it IS the unique fixed point there:
   |1/u - 1| <= |u - 1|/(1 - |u - 1|) with |u(1) - 1| <= qMaj(u(1) - 1) (polynomials in ep, non-decreasing), evaluated at eB *)
startCheck[res_] := Module[{dv = Table[Module[{m = qMajSym[u1[[j]] - 1] /. ep -> eB}, m/(1 - m)], {j, 6}], tv},
   (* u1 order (a1, a2, b3, b2, b1, g) <-> (v1, v2, v4, v5, v6, v7) *)
   tv = {res["tau"]["v1"], res["tau"]["v2"], res["tau"]["v4"], res["tau"]["v5"], res["tau"]["v6"], res["tau"]["v7"]};
   <|"dv" -> dv, "tau" -> tv, "ok" -> And @@ Thread[dv <= tv]|>];
Module[{sc = startCheck[B3], scw},
  Print["  at X' = X: |v_j(1) - 1| <= ", sci /@ sc["dv"], " against the radii ", sci /@ sc["tau"], "  (v1, v2, v4, v5, v6, v7)"];
  chk["B3: at X' = X the true arm data v_j(1) = 1/u_j(1) lie in their discs (|v_j(1) - 1| <= tau_j, all t >= tD), so the continuation from X' = X identifies the arm data with the fixed points on the whole chart", sc["ok"]]];

(* ================================================================================================================ *)
section["B4  Cauchy bounds (radius 1/2 in log w3)"];
chk["B4: e^{1/2} <= 33/20 (rational enclosure), so a disc of radius 1/2 in log w3 about |w3| = z lies in 20 z/33 <= |w'| <= 33 z/20", expBounds[1/2][[2]] <= 33/20];
dDeltaBar = 2 (DeltaBar /. zz -> 20 zz/33);
dLBar = 2 ((LbBase /. zz -> 20 zz/33) + (Total[LbArm] /. zz -> 33 zz/20));
Print["  for (33/20) c1 e^{-t/2} <= |w3| <= (20/33) c2 e^t:  |dDelta_C/dlog w3| <= 2 DeltaBar(20|w3|/33),  |d(L - L0)/dlog w3| <= 2 (LBarBase(20|w3|/33) + LBarArms(33|w3|/20))"];
chk["B4: the Cauchy range is non-empty for all t >= tD", (33/20) c1 eB < (20/33) c2/eB^2];

(* ================================================================================================================ *)
section["B4c  the alpha_3-wall points (the critical points of the node) in the chart"];
(* zeta = w3/r.  The wall of alpha_3: e^{<alpha_3, X'>} = w3^2/(Q3 w2 w4 w7) = 1 (d3n-a A5), i.e. zeta^2 = e^L, L = log(w2 w4 w7) = L0 + (L - L0).
   |L0| <= ups(|sigma2 sigma4 sigma7 - 1|).  On the whole chart |L| <= lAll := ups(s247) + LBarSup, so every wall point has
   |zeta| in [e^{-lAll/2}, e^{lAll/2}] subset [1/2, 2]; on the annulus 1/2 <= |zeta| <= 2 (inside the chart for c1 <= 1/2), |L| <= lCrit :=
   ups(s247) + LBarBase(ep/2) + LBarArms(2 ep), so every wall point satisfies |zeta^2 - 1| <= eta := e^{lCrit} - 1, hence lies within eta of
   +1 or of -1.  On D_pm = {|zeta -+ 1| <= eta} the map T(zeta) = pm e^{L(r zeta)/2} (whose fixed points there are the wall points) maps D_pm
   into itself (|e^{L/2} - 1| <= e^{lCrit/2} - 1 <= eta) and contracts: |T'| <= e^{lCrit/2} |dL/dlog w3|/(2 |zeta|), with the Cauchy bound
   |dL/dlog w3| <= 4 (LBarBase(ep/2) + LBarArms(2 ep)) on discs of radius 1/4 in log w3 (inside the annulus).  Hence exactly one wall point
   zeta_pm in each D_pm and none elsewhere in the chart. *)
s2pM = qMajSym[sig7[[2]] - 1 - Qv[2]]; s2M = qMajSym[sig7[[2]] - 1]; s4M = qMajSym[sig7[[4]] - 1]; s7M = qMajSym[sig7[[7]] - 1];
rest247M = s2pM + (1 + s2M) ((1 + s4M) (1 + s7M) - 1); s247M = (1 + s2M) (1 + s4M) (1 + s7M) - 1;
Module[{l0, l1, lAll, lCrit, eta, Tp, mono},
  mono = monoEpQ[Expand[s247M]] && AllTrue[Table[Expand[Mj[[j]] /. YY -> 2/ep], {j, {2, 3, 6}}], monoEpQ] && AllTrue[sdev, monoEpQ] &&
    AllTrue[Expand[# /. zz -> 2 ep] & /@ {B3["x"]["v2"], B3["x"]["v4"], B3["x"]["v7"]}, monoEpQ];
  l0 = ups[s247M /. ep -> eB];
  l1 = (LbBase /. zz -> eB/2 /. ep -> eB) + (Total[LbArm] /. zz -> 2 eB /. ep -> eB);
  l1 = rndUp[l1, 10]; l0 = rndUp[l0, 10];
  lAll = l0 + LsupB3; lCrit = l0 + l1;
  eta = rndUp[expBounds[lCrit][[2]] - 1, 10];
  Tp = expBounds[lCrit/2][[2]] 4 l1/(2 (1 - eta));
  Print["  |L0| <= ", sci[l0], ";  |L - L0| on 1/2 <= |zeta| <= 2: <= ", sci[l1], ";  on the whole chart |L| <= ", N[lAll, 6], ";  eta = e^{lCrit} - 1 <= ", sci[eta], ";  |T'| <= ", sci[Tp]];
  chk["B4c: monotonicity: |sigma2 sigma4 sigma7 - 1| <= s247M, and the arguments of the L parts at |w3| = ep/2 (base) and |w3| = 2 ep (arms), are polynomials in ep with non-negative coefficients and exponents (ups increasing)", mono];
  chk["B4c: every alpha_3-wall point in the chart has 1/2 <= |zeta| <= 2 (e^{lAll/2} <= 2) and the annulus 1/2 <= |zeta| <= 2 lies in the chart (c1 <= 1/2, 2 e^{-t/2} <= c2 e^t)",
   expBounds[lAll/2][[2]] <= 2 && c1 <= 1/2 && 2 eB <= c2/eB^2];
  chk["B4c: the map T = pm e^{L/2} sends D_pm = {|zeta -+ 1| <= eta} into itself and contracts (|T'| < 1/2): exactly one alpha_3-wall point zeta_pm in each D_pm, none elsewhere in the chart, |zeta_pm -+ 1| <= eta = " <> sci[eta] <> ", all t >= tD",
   expBounds[lCrit/2][[2]] - 1 <= eta && Tp < 1/2 && eta < 1/4 && (1 - eta) >= expBounds[1/4][[2]]/2 && expBounds[1/4][[2]] (1 + eta) <= 2];
  etaCrit = eta; ellCrit = lCrit; l1Crit = l1];
(* the scaling in delta: |zeta_pm -+ 1| <= Keta e^{-t} for all t >= tD.  l0(ep) = ups(s247M) <= K0 ep^2/(1 - K0 eB^2) with K0 = s247M(eB)/eB^2
   (s247M/ep^2 non-decreasing), l1(ep) <= K1 ep^3 with K1 = l1(eB)/eB^3 (each ups-argument divided by ep^3 non-decreasing, and ups(x)/x
   increasing), so lCrit <= K ep^2, K = K0/(1 - K0 eB^2) + K1 eB, and e^{K ep^2} - 1 <= K ep^2 e^{K eB^2} *)
Module[{K0, K1, K, args, mono2, Keta},
  args = Join[Table[Expand[(Mj[[j]] /. YY -> 2/ep)/ep^3], {j, {2, 3, 6}}], Expand[(# /. zz -> 2 ep)/ep^3] & /@ {B3["x"]["v2"], B3["x"]["v4"], B3["x"]["v7"]}];
  mono2 = monoEpQ[Expand[s247M/ep^2]] && AllTrue[args, monoEpQ];
  K0 = (s247M /. ep -> eB)/eB^2; K1 = l1Crit/eB^3;
  K = K0/(1 - K0 eB^2) + K1 eB;
  Keta = rndUp[K expBounds[rndUp[K eB^2, 10]][[2]], 6];
  Print["  K0 = ", N[K0, 6], ", K1 = ", N[K1, 6], ", K = ", N[K, 6], ";  Keta = ", N[Keta, 6]];
  chk["B4c: the wall-point shift scales with delta: |zeta_pm -+ 1| <= Keta e^{-t} with Keta = " <> ToString[N[Keta, 6]] <> " for all t >= tD (monotonicity of s247M/ep^2 and of the l1 arguments/ep^3 checked; Keta delta <= eta at tD consistent)",
   mono2 && Keta eL^2 <= etaCrit (1 + 1/10)];
  KetaCrit = Keta];
Print["  (eta/delta at t = tD: ", N[etaCrit/eB^2, 6], ";  the C1 polydisc (lr7c1/c1-node) gave |om - sg| <= 1.449 delta for t >= 5)"];

(* ================================================================================================================ *)
section["B5  the tail of the C model (lem:E6Itails (c) for E7)"];
(* upper root w of lambda = (1 - w)(1 - Q3/w), |Q3| <= delta: |w + lambda| <= num := 1 + delta + 2 delta/(LamT - 1 - delta), |w| >= |lambda| - num,
   |w_C - 2| <= 2 (1 + delta + 2 delta/W0)/(W0 - delta/W0), W0 = |lambda| - num; |lambda| |w_C - 2| is non-increasing in |lambda| and
   non-decreasing in delta (report) *)
Module[{dB = eB^2, num, W0, Kt},
  num = 1 + dB + 2 dB/(LamT - 1 - dB); W0 = LamT - num;
  Kt = LamT 2 (1 + dB + 2 dB/W0)/(W0 - dB/W0);
  Print["  |Q3| <= delta_D = eB^2: num = ", N[num, 8], ", Kt = LamT sup|w_C - 2| = ", N[Kt, 8]];
  chk["B5: for |lambda| >= 4 the upper root of the C model satisfies |w + lambda| <= " <> ToString[N[num, 6]] <> " and |w_C - 2| <= Kt/|lambda| (Kt = " <> ToString[N[Kt, 6]] <> " <= " <> ToString[InputForm[ktTarget]] <> "), all t >= tD", W0 > 0 && Kt <= ktTarget];
  KtB5 = Kt];

(* ================================================================================================================ *)
section["B6  offset ranges relative to level 102, and the frontiers"];
(* the C chart covers the chart roots with |lambda_C| <= e^{sig t} if e^{-(1 - sig) t} + nuLow e^{-t} <= c2 (both terms decrease in t) *)
offOK[sig_, cc_] := Module[{hi = expBounds[-(1 - sig) tD][[2]]}, hi + nuLowB eB^2 <= cc];
sigMaxOf[cc_] := Module[{s0 = -1}, Do[If[offOK[k/96, cc], s0 = k/96], {k, 0, 95}]; s0];
sigMax = sigMaxOf[c2]; sigMaxC = sigMaxOf[(20/33) c2];
Print["  C chart: every chart root w3 of the node-3 equation with |lambda_C| <= e^{s t}, s <= sigMax = ", sigMax, " (= ", N[sigMax, 5], "), has |w3| <= c2 e^t, all t >= tD;  with the Cauchy margin: s <= ", sigMaxC, " (= ", N[sigMaxC, 5], ")"];
chk["B6: the C chart offset range (-oo, sigMax] relative to level 102 is certified at tD (and so for all t >= tD), sigMax >= " <> ToString[InputForm[sigTarget]], offOK[sigMax, c2] && sigMax >= sigTarget];
ctrl["B6: the offset end moved past the certified one (sigMax + 1/96) fails", ! offOK[sigMax + 1/96, c2]];
sII = Module[{s0 = 1}, Do[If[expBounds[k tD/96][[1]] >= Lam0, s0 = Min[s0, k/96]], {k, 95, 0, -1}]; s0];
sIIw = Module[{s0 = 1}, Do[If[expBounds[k tD/96][[1]] >= Lamw, s0 = Min[s0, k/96]], {k, 95, 0, -1}]; s0];
Print["  the upper root statement B2 (|lambda_C| >= 2) holds at every offset s >= sII = ", sII, " (= ", N[sII, 4], "), all t >= tD; the derivative bound (|lambda_C| >= 4) at s >= ", sIIw];
chk["B6: the C chart range and the upper-root range overlap: sII < sigMax", sII < sigMax];
c1front = Module[{m0 = 0}, Do[If[b1Check[2^-m]["ok"], m0 = m, Break[]], {m, 0, 40}]; 2^-m0];
Print["  frontier in c1 (rho = 1/100): B1 holds for c1 = ", c1front, " and fails for c1 = ", c1front/2];
ctrl["B6: B1 with c1 = (frontier)/2 = 1/" <> ToString[2/c1front] <> " fails (a range end moved past the certified one)", ! b1Check[c1front/2]["ok"]];
(* the frontier in c2: the node chart (all six arm maps, the L arguments < 1, the A1 parameters < 1) on the grid k/400 *)
c2grid = Range[25, 100]/400;
c2res = <||>;
c2front = Module[{last = None}, Do[Module[{r = b3Certify[cc]}, c2res[cc] = r; If[r["ok"], last = cc, Break[]]], {cc, c2grid}]; last];
Print["  frontier in c2 (grid k/400): the node chart is certified for c2 = ", c2front, " (= ", N[c2front, 5], ") and fails for c2 = ", c2front + 1/400];
Module[{r = c2res[c2front], rn = If[KeyExistsQ[c2res, c2front + 1/400], c2res[c2front + 1/400], b3Certify[c2front + 1/400]]},
  Print["    at the frontier: radii ", N[Values[r["tau"]], 5], ";  LBarSup = ", N[r["Lsup"], 5], ";  |e3/e2| at the top <= ", N[r["A1top"][[1]], 5], ";  offset range (-oo, ", sigMaxOf[c2front], "]"];
  Print["    one step beyond: maps ", rn["rows"][[All, {1, 2, 5}]]];
  ctrl["B6: the node chart with c2 = frontier + 1/400 fails (a range end moved past the certified one)", ! rn["ok"]]];
ctrl["B6: the node chart with c2 = 1/4 (the collision of the cubic arm, beta2 = 1/4) fails", ! b3Certify[1/4]["ok"]];
chk["B6: wide variant: at X' = X the true arm data lie in the discs of the frontier chart c2 = " <> ToString[InputForm[c2front]] <> " as well", startCheck[c2res[c2front]]["ok"]];
wideData = Module[{r = c2res[c2front]}, <|"c2" -> c2front, "offsetMax" -> sigMaxOf[c2front], "offsetMaxCauchy" -> sigMaxOf[(20/33) c2front],
     "tau" -> r["tau"], "LBarSup" -> r["Lsup"], "LBar" -> r["LBar"], "x" -> r["x"], "A1" -> r["A1"]|>];

(* ================================================================================================================ *)
section["B7  exact controls: dropped majorant terms and wrong references (each must be detected)"];
(* rigorous lower bounds at t = tD (ep0 = e^{-tD/2} in [eL, eB]), z = |w3| = c1 ep0: |Delta_C| >= delta |a2 b3 g - 1|/z - |sigma_3 - 1 - Q3| - |R3rest|,
   |a2 b3 g - 1| >= |sigma2 sigma4 sigma7 - 1| - |a2 b3 g - sigma2 sigma4 sigma7|, |sigma2 sigma4 sigma7 - 1| >= |Q2| - |sigma2 sigma4 sigma7 - 1 - Q2| *)
(* |sigma2 sigma4 sigma7 - 1 - Q2| <= s2p + (1 + s2)((1 + s4)(1 + s7) - 1) and |sigma2 sigma4 sigma7 - 1| <= (1 + s2)(1 + s4)(1 + s7) - 1,
   s2p = |sigma2 - 1 - Q2|, s_i = |sigma_i - 1| (majorants; the product is never expanded) *)
s2pM = qMajSym[sig7[[2]] - 1 - Qv[2]]; s2M = qMajSym[sig7[[2]] - 1]; s4M = qMajSym[sig7[[4]] - 1]; s7M = qMajSym[sig7[[7]] - 1];
rest247M = s2pM + (1 + s2M) ((1 + s4M) (1 + s7M) - 1); s247M = (1 + s2M) (1 + s4M) (1 + s7M) - 1;
chk["B7: sigma2 - 1 - Q2, sigma4 - 1 and sigma7 - 1 have delta-order >= 2, so sigma2 sigma4 sigma7 - 1 = Q2 + (delta-order >= 2), with |.| <= rest247M",
  Min[(#[[1]] . dd7) & /@ CoefficientRules[Expand[sig7[[2]] - 1 - Qv[2]], QQ]] >= 2 && Min[(#[[1]] . dd7) & /@ CoefficientRules[Expand[sig7[[4]] - 1], QQ]] >= 2 &&
   Min[(#[[1]] . dd7) & /@ CoefficientRules[Expand[sig7[[7]] - 1], QQ]] >= 2];
Module[{rest247 = rest247M, MZ, D246, lbDelta, dropped},
  MZ = Table[Mj[[j]] /. YY -> 1/(c1 eL) /. ep -> eB, {j, 6}];             (* 1/z <= 1/(c1 eL), ep <= eB *)
  D246 = (1 + (sdev[[2]] /. ep -> eB) + MZ[[2]]) (1 + (sdev[[3]] /. ep -> eB) + MZ[[3]]) (1 + (sdev[[6]] /. ep -> eB) + MZ[[6]]) -
    (1 + (sdev[[2]] /. ep -> eB)) (1 + (sdev[[3]] /. ep -> eB)) (1 + (sdev[[6]] /. ep -> eB));
  lbDelta = (eL/c1) (eL^2 - (rest247 /. ep -> eB) - D246) - (sdev3p /. ep -> eB) - (M3rest /. YY -> 1/(c1 eL) /. ep -> eB);   (* |Q3|/|w3| = ep0/c1 >= eL/c1 *)
  dropped = (sdev3p + (M3rest /. YY -> 1/zz)) /. zz -> c1 eL /. ep -> eB;
  Print["  at t = tD, |w3| = c1 e^{-tD/2}: |Delta_C| >= ", sci[lbDelta], ";  DeltaBar without the grade-one term <= ", sci[dropped], ";  DeltaBar <= ", sci[DeltaBar /. zz -> c1 eL /. ep -> eB]];
  ctrl["B7: DeltaBar with the grade-one term Q3 (a2 b3 g - 1)/w3 dropped is violated at t = tD, |w3| = c1 e^{-tD/2} (rigorous lower bound of |Delta_C| above it)", lbDelta > dropped];
  chk["B7: and the full DeltaBar is consistent there (lower bound <= DeltaBar)", lbDelta <= (DeltaBar /. zz -> c1 eL /. ep -> eB)]];
Module[{ylo, yhi, L0lo, Lb},
  ylo = eL^2 - (rest247M /. ep -> eB); yhi = s247M /. ep -> eB;
  L0lo = ylo - yhi^2/(1 - yhi);                                            (* |log(1 + y)| >= |y| - |y|^2/(1 - |y|) *)
  Lb = (LbBase /. zz -> eL /. ep -> eB) + (Total[LbArm] /. zz -> eB /. ep -> eB);   (* at |w3| = ep0 in [eL, eB]: base part at eL, arm part at eB *)
  Print["  |L0| = |log(sigma2 sigma4 sigma7)| >= ", sci[L0lo], " at t = tD;  LBar at |w3| = e^{-tD/2} <= ", sci[Lb]];
  ctrl["B7: the reference L0 -> 0 violates the bound at |w3| = e^{-tD/2}, t = tD (|L| >= |L0| - LBar > LBar)", L0lo - Lb > Lb];
  (* the wall point zeta_+ = e^{L/2} with |L| >= |L0| - l1Crit: |zeta_+ - 1| >= |x| - |x|^2, x = L/2 (|x| <= 1) *)
  Module[{xlo = (L0lo - l1Crit)/2, xhi = ellCrit/2},
   Print["  |zeta_+ - 1| >= ", sci[xlo - xhi^2], " at t = tD, against eta = ", sci[etaCrit]];
   ctrl["B7: a wall-point radius eta x " <> ToString[InputForm[etaFactor]] <> " (instead of eta) misses the true wall point zeta_+ at t = tD, so eta is not vacuous", xlo - xhi^2 > etaCrit etaFactor && xhi <= 1]]];
Module[{R2g1 = Qv[2] Qv[3] aS[1] bS[3] gS wv, R2rest, lb2, dr2},
  chk["B7: the grade-one part of R_2 is Q2 Q3 a1 b3 g/w3", Expand[Total[Select[List @@ Expand[RW[[2]]], Exponent[#, Qv[3]] == 1 &]] - R2g1] === 0];
  R2rest = majSym[Expand[RW[[2]] - R2g1]] /. rh -> rho;
  lb2 = (eL^3/c1) (1 - rho)^3 - (R2rest /. YY -> 1/(c1 eL) /. ep -> eB);   (* |a2 - sigma2| = |R_2| >= |Q2 Q3 a1 b3 g|/|w3| - |R2rest|, |Q2 Q3|/|w3| = ep0^3/c1 *)
  dr2 = R2rest /. YY -> 1/(c1 eL) /. ep -> eB;
  Print["  at t = tD, |w3| = c1 e^{-tD/2}: |a2 - sigma2| >= ", sci[lb2], ";  the majorant without the grade-one term: ", sci[dr2]];
  ctrl["B7: the majorant of |a2 - sigma2| with the grade-one term of R_2 dropped is violated at t = tD, |w3| = c1 e^{-tD/2}", lb2 > dr2]];
Module[{wq = -3, q3 = 1/10^4, lam, D0, wc},
  lam = (1 - wq) (1 - q3/wq); D0 = -wq + q3/wq; wc = 2 lam/D0;
  Print["  C model at w = -3, Q3 = 1/10^4: lambda = ", N[lam, 8], ", |lambda| |w_C - 2| = ", N[Abs[lam] Abs[wc - 2], 8]];
  chk["B7: there Q3 <= delta_D, |lambda| >= 4 and w is the upper root (|w| > |Q3/w|)", q3 <= eL^2 && Abs[lam] >= 4 && Abs[wq] > q3/Abs[wq]];
  ctrl["B7: a tail constant 13/5 below the true value fails (|lambda| |w_C - 2| > 13/5 at that point), so the certified 67/25 is not vacuous", Abs[lam] Abs[wc - 2] > 13/5]];
ctrl["B7: the upper-root statement with Lam0 = 1 fails (Lam0 - nu0 <= c1 e^{-t/2} or nu(Lam0) > nu0)", ! (1 - nu0 > c1 eB && (Expand[1 + sdev3 + (M3 /. YY -> 1/(1 - nu0))] /. ep -> eB) <= nu0)];
ctrl["B7: with nu0 = 1 the disc D does not contain the upper root bound (nu(Lam0) > 1)", ! (nuAtLam0 <= 1)];

(* ================================================================================================================ *)
section["B8  output"];
If[writeOut && nFail == 0 && nCtrlSeen == nCtrl,
  Module[{base, cdat},
   base = <|"corner" -> "base", "tD" -> tD, "eB" -> eB, "eL" -> eL, "rho" -> rho, "c1" -> c1,
     "range" -> <|"w3" -> "|w3| >= c1 e^{-t/2}", "c1" -> c1, "c1frontier" -> c1front|>,
     "selfMapBound" -> Max[B1["in"]], "Lipschitz" -> LipB1, "u1devMax" -> Max[u1dev],
     "sdev" -> sdev, "Mmaj" -> Mj, "emaj" -> eJ, "lipRows" -> Lj, "M3" -> M3, "sdev3" -> sdev3,
     "upperRoot" -> <|"Lam0" -> Lam0, "nu0" -> nu0, "nuOf" -> nuSym, "nuAtLam0" -> nuAtLam0, "nuLow" -> nuLow, "nuLowAtTD" -> nuLowB, "kappa" -> kapB2,
        "Lamw" -> Lamw, "Kw" -> KwB2, "DwNote" -> "Dw(LL) = (q + p + q p)/((1 - q)(1 - p)), q = nuOf(LL)/LL, p = 2 M3(YY -> 2/(LL - nu0))/(LL - nu0); |dlog w3/dlog lambda_C - 1| <= Dw(|lambda_C|) <= Kw/|lambda_C| for |lambda_C| >= Lamw",
        "offsetFrom" -> sII, "offsetFromDerivative" -> sIIw, "nuAtExpHalfT" -> nuHalf|>,
     "validity" -> <|"B1 self-map (max over j at |w3| = c1 e^{-tD/2}, t = tD)" -> {Max[B1["in"]], "<", rho}, "B1 Lipschitz" -> {LipB1, "<", 1/1000},
        "u(1) in the polydisc" -> {Max[u1dev], "<", rho}, "B2 nu(Lam0)" -> {nuAtLam0, "<=", nu0}, "B2 kappa" -> {kapB2, "<=", 1/2}|>,
     "symbols" -> "ep = e^{-t/2}; YY = an upper bound of 1/|w3|; LL = |lambda_C|; base order (a1, a2, b3, b2, b1, g)",
     "scripts" -> {"d3n-lib.wl", "d3n-a.wls", "d3n-b.wls"}, "note" -> "agent d3-node (workflow 4): base map contraction (B1) and upper root (B2); all values certified for t >= tD"|>;
   cdat = <|"corner" -> "C-+ (node chart)", "tD" -> tD, "eB" -> eB,
     "range" -> <|"w3" -> {c1 ep, c2/ep^2}, "c1" -> c1, "c2" -> c2, "offsetMax" -> sigMax, "offsetMaxCauchy" -> sigMaxC,
        "offsetNote" -> "offsets s = L - 102, |lambda_C| = e^{s t}: every chart root with s <= offsetMax has |w3| <= c2 e^t (all t >= tD); the lower end is a condition on the sheet (|w3| >= c1 e^{-t/2}), not on the offset; the upper-root statement (base file) holds for s >= offsetFrom",
        "c2frontier" -> c2front, "c1frontier" -> c1front|>,
     "Theta" -> <|"DeltaBar" -> DeltaBar, "LBar" -> LBar, "LBarBase" -> LbBase, "LBarArms" -> LbArm, "x" -> B3["x"], "tau" -> B3["tau"], "armA1parameters" -> B3["A1"]|>,
     "thetaBound" -> <|"LBarSup" -> LsupB3, "KDelta" -> KDelta, "note" -> "|L - L0| <= LBarSup and |Delta_C| <= KDelta e^{-3t/2} on the whole range, all t >= tD"|>,
     "validity" -> <|"arm maps {name, radius, image/radius at the top end, Lipschitz, ok}" -> B3["rows"], "ups arguments at the range ends" -> B3["vals"],
        "base map" -> {Max[B1["in"]], rho, LipB1}|>,
     "cauchyRadius" -> "1/2 in log w3", "cauchy" -> <|"dDeltaC" -> dDeltaBar, "dL" -> dLBar, "range" -> {(33/20) c1 ep, (20/33) c2/ep^2}|>,
     "tails" -> <|"C model top" -> "for |lambda| >= 4, |w_C - 2| <= (67/25)/|lambda| (w_C = dlog(w^2/Q3)/dlog lambda on the upper root), |Q3| <= e^{-tD}", "Kt" -> KtB5,
        "true node" -> "|dlog w3/dlog lambda_C - 1| <= Kw/|lambda_C| for |lambda_C| >= 4 (base file)"|>,
     "wide" -> wideData,
     "criticalPoints" -> <|"eta" -> etaCrit, "Keta" -> KetaCrit, "note" -> "in the chart the alpha_3-wall (the critical points of the node, zeta^2 = w2 w4 w7, zeta = w3/r) consists of exactly two points zeta_pm with |zeta_pm -+ 1| <= eta (a constant) and <= Keta e^{-t}, all t >= tD (B4c)"|>,
     "symbols" -> "ep = e^{-t/2}, zz = |w3|",
     "scripts" -> {"d3n-lib.wl", "d3n-a.wls", "d3n-b.wls", "d3n-c.wls"}, "note" -> "agent d3-node (workflow 4): the node chart C-+ of E7"|>;
   Global`pkgPut[base, myDir <> "data/local-base.m"];
   Global`pkgPut[cdat, myDir <> "data/local-C.m"];
   Print["  written data/local-base.m and data/local-C.m (tD = ", tD, ")"]],
  Print["  (no data written)"]];
summaryExit[];
