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
(* c1n-a.wls -- agent c1-node, stage C1, step A: the EXACT algebra behind the node-corner enclosures (symbolic identities only).
   The E7 analogue of the C-pair parts of asym-a.wls (E6: A5 C pair, A6, A7).
   A0  transcription of the inputs: orbits, Levi form R_i (counts, structure, grade-one parts, 2 m3 - k >= 1), the corner table rows C-, C+;
       and a spot check of the Levi identity S_i(Q, w) = s_i + R_i at two random rational points (the identity itself is LR7/a1's
       machine-verified result; this checks that it is read and used with the right conventions here).
   A1  the frame: e^{<alpha_3, X'>} = w3^2/(Q3 w2 w4 w7), w2 = e1 e2/Q1, w4 = f1 f2 f3/(Q6^2 Q5), w7 = g1 (Cartan row of alpha_3).
   A2  the node wall maps: the fixed-point equations for w2, w4, w7 make e3 = Q1 Q2 w3/w2, f4 = Q6 Q5 Q4 w3/w4, g1 = w7 roots of the arm
       polynomials, with e1 e2 = Q1 w2, f1 f2 f3 = Q6^2 Q5 w4, g2 = Q7 w3/w7; the arm variables of the torus point built from these roots
       are these roots; om^2 = w2 w4 w7 with w3 = r om, Q3 = r^2 puts X' on the wall of alpha_3.
   A3  the node identity: lambda_C - lambda*(1 + c) = (sigma3 - 1 - Q3) - sg r (F + y - y1) - R3rest - 2 Q3 y1 + sg r Q3 y1, with
       P0 = a2 b3 g, y = P0 - 1, y1 = Q2 + Q4 + Q7, R3 = Q3 P0/w3 + R3rest, w3 = r om, om = sg sq, sq = sqrt(P), P = w2 w4 w7 = 1 + x,
       F = sq + P0/sq - 2 - y = T1 + (1 + y) T2 - x y/2 (sqrt(1+x) = 1 + x/2 + T1, (1+x)^(-1/2) = 1 - x/2 + T2), and 1/w3 = sg (1 - x/2 + T2)/r.
   A4  the binomial-series constants used for T1, T2.
   A5  level, phase and kappa of the node corners along X = xi + t d; the branch of r.
   Controls: a wrong arm map, a wrong frame monomial, a wrong wall equation, a wrong c, a wrong lambda*, a perturbed Levi term. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "c1n-lib.wl"];
Print["c1n-a.wls   ", DateString[]];

(* ================================================================================================================ *)
section["A0  inputs"];
chk["A0: orbit sizes 126, 2016, 10080, 4032, 756, 56, 576 and omega_i in W(omega_i)", (Length /@ orbs7) == {126, 2016, 10080, 4032, 756, 56, 576} && AllTrue[Range[7], MemberQ[orbs7[[#]], fw7[[#]]] &]];
chk["A0: Cartan matrix of E7 (chain 1-2-3-4-5-6, node 7 on 3) and marks (2,3,4,3,2,1,2); Cart . fw = 1",
  Cart7 == {{2, -1, 0, 0, 0, 0, 0}, {-1, 2, -1, 0, 0, 0, 0}, {0, -1, 2, -1, 0, 0, -1}, {0, 0, -1, 2, -1, 0, 0}, {0, 0, 0, -1, 2, -1, 0}, {0, 0, 0, 0, -1, 2, 0}, {0, 0, -1, 0, 0, 0, 2}} &&
   marks7 == {2, 3, 4, 3, 2, 1, 2} && Cart7 . fw7 == IdentityMatrix[7]];
chk["A0: sigma_i - 1 has non-negative integer coefficients and no constant term (sigma_i = S_i(Q, 1))",
  AllTrue[sig7 - 1, Module[{cr = CoefficientRules[#, QQ]}, AllTrue[cr, IntegerQ[#[[2]]] && #[[2]] > 0 && Total[#[[1]]] > 0 &]] &]];
chk["A0: R_i = S_i(gradeTag -> 1) - s_i, with s = (a1, a2, w3, b3, b2, b1, g) (the stored Levi form)",
  Expand[(lev7["S"] /. gradeTag -> 1) - lev7["s"] - RL] === Table[0, {7}] && lev7["s"] === {aS[1], aS[2], W3, bS[3], bS[2], bS[1], gS} && FreeQ[RL, gradeTag]];
Module[{crs = Table[CoefficientRules[RW[[i]], RWvars], {i, 7}]},
  chk["A0: R_i (W3 -> 1/wv) are polynomials in (a1, a2, b3, b2, b1, g, 1/w3, Q1..Q7) with integer coefficients; 11, 95, 462, 161, 41, 6, 31 monomials",
   AllTrue[RW, PolynomialQ[#, RWvars] &] && (Length /@ crs) == {11, 95, 462, 161, 41, 6, 31} && AllTrue[Flatten[crs[[All, All, 2]]], IntegerQ]];
  chk["A0: every monomial of every R_i contains Q3 (m3 >= 1) and satisfies 2 m3 - k >= 1 (k = power of 1/w3)",
   AllTrue[Flatten[crs, 1], #[[1, 10]] >= 1 && 2 #[[1, 10]] - #[[1, 7]] >= 1 &]];
  chk["A0: grade-one parts: R1 Q1 Q2 Q3 b3 g/w3, R2 Q2 Q3 a1 b3 g/w3, R3 Q3 a2 b3 g/w3, R4 Q3 Q4 a2 b2 g/w3, R5 Q3 Q4 Q5 a2 b1 g/w3, R6 Q3 Q4 Q5 Q6 a2 g/w3, R7 Q3 Q7 a2 b3/w3",
   Table[Expand[Total[Select[MonomialList[RL[[i]], QQ], Exponent[#, Qv[3]] == 1 &]]], {i, 7}] ===
    Expand[{Qv[1] Qv[2] Qv[3] bS[3] gS/W3, Qv[2] Qv[3] aS[1] bS[3] gS/W3, Qv[3] aS[2] bS[3] gS/W3, Qv[3] Qv[4] aS[2] bS[2] gS/W3,
      Qv[3] Qv[4] Qv[5] aS[2] bS[1] gS/W3, Qv[3] Qv[4] Qv[5] Qv[6] aS[2] gS/W3, Qv[3] Qv[7] aS[2] bS[3]/W3}]]];
(* spot check of the Levi identity at random rational points *)
leviArm[Qs_, ws_] := Module[{e1, e2, e3, f1, f2, f3, f4, g1, g2},
   e1 = ws[[1]]; e2 = Qs[[1]] ws[[2]]/ws[[1]]; e3 = Qs[[1]] Qs[[2]] ws[[3]]/ws[[2]];
   f1 = ws[[6]]; f2 = Qs[[6]] ws[[5]]/ws[[6]]; f3 = Qs[[6]] Qs[[5]] ws[[4]]/ws[[5]]; f4 = Qs[[6]] Qs[[5]] Qs[[4]] ws[[3]]/ws[[4]];
   g1 = ws[[7]]; g2 = Qs[[7]] ws[[3]]/ws[[7]];
   {aS[1] -> e1 + e2 + e3, aS[2] -> (e1 e2 + e1 e3 + e2 e3)/Qs[[1]], bS[1] -> f1 + f2 + f3 + f4,
    bS[2] -> (f1 f2 + f1 f3 + f1 f4 + f2 f3 + f2 f4 + f3 f4)/Qs[[6]], bS[3] -> (f1 f2 f3 + f1 f2 f4 + f1 f3 f4 + f2 f3 f4)/(Qs[[6]]^2 Qs[[5]]),
    gS -> g1 + g2, W3 -> ws[[3]]}];
SofQw[i_, Qs_, ws_] := Total[(Times @@ (Qs^(fw7[[i]] - #))) (Times @@ (ws^(Cart7 . #))) & /@ orbs7[[i]]];
SeedRandom[70710];
Module[{ok = True, Qs, ws, rules, d},
  Do[Qs = RandomInteger[{1, 9}, 7]/RandomInteger[{2, 11}, 7]; ws = RandomInteger[{1, 9}, 7]/RandomInteger[{2, 11}, 7];
   rules = Join[leviArm[Qs, ws], Thread[QQ -> Qs]];
   d = Table[SofQw[i, Qs, ws] - (lev7["s"][[i]] + RL[[i]] /. rules), {i, 7}];
   Print["  point ", pt, ": S_i(Q, w) - (s_i + R_i) = ", d];
   If[d =!= Table[0, {7}], ok = False], {pt, 2}];
  chk["A0: spot check (2 random rational points): S_i(Q, w) = s_i + R_i(a1, a2, b3, b2, b1, g, w3) with the arm variables of LR7/a1", ok];
  Qs = {2/3, 3/5, 5/7, 1/2, 3/4, 4/9, 2/7}; ws = {3/2, 5/3, 2/5, 7/4, 3/7, 5/2, 4/3};
  rules = Join[leviArm[Qs, ws], Thread[QQ -> Qs]];
  ctrl["A0: a perturbed R_3 (one coefficient changed by 1) fails the spot check", SofQw[3, Qs, ws] =!= (lev7["s"][[3]] + RL[[3]] + Qv[3] aS[2]/W3^2 /. rules)]];
Module[{cm = cornC["C-"], cp = cornC["C+"]},
  chk["A0: corner table rows: C- label 4, C+ label 1, level 102, phase -67/12 pi, varpi = omega_3, lambda* = (1 -+ r)^2, log lambda*_can = 2 Log(1 -+ r), c = -+ r (Q2 + Q4 + Q7), g = 5/2",
   cm["label"] === "4" && cp["label"] === "1" && cm["level"] == 102 && cp["level"] == 102 && cm["phaseOverPi"] == -67/12 && cp["phaseOverPi"] == -67/12 &&
    cm["varpi"] == fw7[[3]] && cp["varpi"] == fw7[[3]] && Expand[cm["lamStar"] - (1 - r)^2] === 0 && Expand[cp["lamStar"] - (1 + r)^2] === 0 &&
    cm["logLamStarCan"] === 2 Log[1 - r] && cp["logLamStarCan"] === 2 Log[1 + r] &&
    Expand[cm["c"] + r (Qv[2] + Qv[4] + Qv[7])] === 0 && Expand[cp["c"] - r (Qv[2] + Qv[4] + Qv[7])] === 0 && cm["g"] == 5/2 && cp["g"] == 5/2]];

(* ================================================================================================================ *)
section["A1  the frame monomial of alpha_3"];
Module[{w, mon, e1, e2, e3, f1, f2, f3, f4, g1, g2, wFromArms},
  w = Array[ww, 7];
  mon = (1/Qv[3]) Times @@ (w^Cart7[[3]]);                     (* e^{<alpha_3, X'>} = e^{<alpha_3, X>} prod_k w_k^{Cart[3,k]}, alpha_3 = sum_k Cart[3,k] omega_k *)
  chk["A1: e^{<alpha_3, X'>} = w3^2/(Q3 w2 w4 w7) (row 3 of the Cartan matrix: (0, -1, 2, -1, 0, 0, -1))", Together[mon - ww[3]^2/(Qv[3] ww[2] ww[4] ww[7])] === 0];
  ctrl["A1: the E6-type monomial w3^2/(Q3 w2 w4 w6) is NOT e^{<alpha_3, X'>} for E7", Together[mon - ww[3]^2/(Qv[3] ww[2] ww[4] ww[6])] =!= 0];
  (* the definitions of the arm variables and their inverses *)
  e1 = ww[1]; e2 = Qv[1] ww[2]/ww[1]; e3 = Qv[1] Qv[2] ww[3]/ww[2];
  f1 = ww[6]; f2 = Qv[6] ww[5]/ww[6]; f3 = Qv[6] Qv[5] ww[4]/ww[5]; f4 = Qv[6] Qv[5] Qv[4] ww[3]/ww[4];
  g1 = ww[7]; g2 = Qv[7] ww[3]/ww[7];
  chk["A1: product relations e1 e2 e3 = Q1^2 Q2 w3, f1 f2 f3 f4 = Q6^3 Q5^2 Q4 w3, g1 g2 = Q7 w3; and w2 = e1 e2/Q1, w4 = f1 f2 f3/(Q6^2 Q5), w5 = f1 f2/Q6, w7 = g1",
   Together[{e1 e2 e3 - Qv[1]^2 Qv[2] ww[3], f1 f2 f3 f4 - Qv[6]^3 Qv[5]^2 Qv[4] ww[3], g1 g2 - Qv[7] ww[3], e1 e2/Qv[1] - ww[2], f1 f2 f3/(Qv[6]^2 Qv[5]) - ww[4], f1 f2/Qv[6] - ww[5], g1 - ww[7]}] === Table[0, {7}]];
  chk["A1: these agree with LR7/a1's wOfLevi and productRelations",
   Together[(lev7["wOfLevi"] /. {ev[1] -> e1, ev[2] -> e2, fv[1] -> f1, fv[2] -> f2, fv[3] -> f3, gv[1] -> g1, W3 -> ww[3]}) - w] === Table[0, {7}] &&
    Together[(lev7["productRelations"][[All, 2]] /. {ev[1] -> e1, ev[2] -> e2, fv[1] -> f1, fv[2] -> f2, fv[3] -> f3, gv[1] -> g1, W3 -> ww[3]}) - {e3, f4, g2}] === {0, 0, 0}]];

(* ================================================================================================================ *)
section["A2  the node wall maps"];
(* the maps, as in e7lr-corner-lib.wl stepC:  w3 = r om,
     w2 -> a2 - Q2 w3 a1/w2 + Q1 Q2^2 w3^2/w2^2,
     w4 -> b3 - Q4 b2 w3/w4 + Q4^2 Q5 b1 w3^2/w4^2 - Q4^3 Q5^2 Q6 w3^3/w4^3,
     w7 -> g - Q7 w3/w7,
     om -> sg sqrt(w2 w4 w7). *)
Phi2[a1_, a2_, w2_, w3_] := a2 - Qv[2] w3 a1/w2 + Qv[1] Qv[2]^2 w3^2/w2^2;
Phi4[b1_, b2_, b3_, w4_, w3_] := b3 - Qv[4] b2 w3/w4 + Qv[4]^2 Qv[5] b1 w3^2/w4^2 - Qv[4]^3 Qv[5]^2 Qv[6] w3^3/w4^3;
Phi7[g_, w7_, w3_] := g - Qv[7] w3/w7;
cubicE[mu_] := mu^3 - aS[1] mu^2 + Qv[1] aS[2] mu - Qv[1]^2 Qv[2] W3;
quartF[mu_] := mu^4 - bS[1] mu^3 + Qv[6] bS[2] mu^2 - Qv[6]^2 Qv[5] bS[3] mu + Qv[6]^3 Qv[5]^2 Qv[4] W3;
quadG[mu_] := mu^2 - gS mu + Qv[7] W3;
chk["A2: the arm polynomials are those of LR7/a1 (b): mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3, mu^4 - b1 mu^3 + Q6 b2 mu^2 - Q6^2 Q5 b3 mu + Q6^3 Q5^2 Q4 w3, mu^2 - g mu + Q7 w3: their coefficients are the normalised symmetric functions of the arm variables",
  Module[{e1, e2, e3, f1, f2, f3, f4, g1, g2, rules},
   e1 = ww[1]; e2 = Qv[1] ww[2]/ww[1]; e3 = Qv[1] Qv[2] ww[3]/ww[2]; f1 = ww[6]; f2 = Qv[6] ww[5]/ww[6]; f3 = Qv[6] Qv[5] ww[4]/ww[5]; f4 = Qv[6] Qv[5] Qv[4] ww[3]/ww[4];
   g1 = ww[7]; g2 = Qv[7] ww[3]/ww[7];
   rules = leviArm[QQ, Array[ww, 7]];
   Together[(cubicE[mu] /. rules) - (mu - e1) (mu - e2) (mu - e3)] === 0 && Together[(quartF[mu] /. rules) - (mu - f1) (mu - f2) (mu - f3) (mu - f4)] === 0 &&
    Together[(quadG[mu] /. rules) - (mu - g1) (mu - g2)] === 0]];
Module[{w2, w4, w7, w3, e3, f4, g1},
  e3 = Qv[1] Qv[2] W3/w2; f4 = Qv[6] Qv[5] Qv[4] W3/w4; g1 = w7;
  chk["A2: cubic(e3) = Q1 e3 (Phi2(w2) - w2) for e3 := Q1 Q2 w3/w2: the w2-equation makes e3 a root",
   Together[cubicE[e3] - Qv[1] e3 (Phi2[aS[1], aS[2], w2, W3] - w2)] === 0];
  chk["A2: and then cubic(mu) = (mu - e3)(mu^2 - (a1 - e3) mu + Q1 w2) + Q1 (Phi2(w2) - w2) mu: the other two roots have e1 e2 = Q1 w2 and e1 + e2 + e3 = a1",
   Together[cubicE[mu] - ((mu - e3) (mu^2 - (aS[1] - e3) mu + Qv[1] w2) + Qv[1] (Phi2[aS[1], aS[2], w2, W3] - w2) mu)] === 0];
  chk["A2: quartic(f4) = Q6^2 Q5 f4 (w4 - Phi4(w4)) for f4 := Q6 Q5 Q4 w3/w4: the w4-equation makes f4 a root",
   Together[quartF[f4] - Qv[6]^2 Qv[5] f4 (w4 - Phi4[bS[1], bS[2], bS[3], w4, W3])] === 0];
  chk["A2: and then the other three roots have f1 f2 f3 = (Q6^3 Q5^2 Q4 w3)/f4 = Q6^2 Q5 w4",
   Together[Qv[6]^3 Qv[5]^2 Qv[4] W3/f4 - Qv[6]^2 Qv[5] w4] === 0];
  chk["A2: quartic(mu) = (mu - f4) q(mu) + quartic(f4) with q monic cubic, q(mu) = mu^3 - (b1 - f4) mu^2 + ... and q(0) = quartic(f4)/f4 - Q6^2 Q5 w4: at the fixed point the other three roots have sum b1 - f4 and product -q(0) = Q6^2 Q5 w4",
   Module[{qq = PolynomialQuotient[quartF[mu], mu - f4, mu], rem = PolynomialRemainder[quartF[mu], mu - f4, mu]},
    Together[rem - quartF[f4]] === 0 && Together[Coefficient[qq, mu, 3] - 1] === 0 && Together[Coefficient[qq, mu, 2] + (bS[1] - f4)] === 0 &&
     Together[(qq /. mu -> 0) - (quartF[f4]/f4 - Qv[6]^2 Qv[5] w4)] === 0]];
  chk["A2: quad(g1) = w7 (w7 - Phi7(w7)) for g1 := w7: the w7-equation makes g1 a root; quad(mu) = (mu - g1)(mu - (g - g1)) + quad(g1), and g - Phi7(w7) = Q7 w3/w7, so g2 = g - g1 = Q7 w3/w7 at the fixed point",
   Together[quadG[g1] - w7 (w7 - Phi7[gS, w7, W3])] === 0 && Together[quadG[mu] - ((mu - g1) (mu - (gS - g1)) + quadG[g1])] === 0 &&
    Together[(gS - Phi7[gS, w7, W3]) - Qv[7] W3/w7] === 0];
  ctrl["A2: a wrong w4 map (sign of the w3^3 term flipped) does NOT make f4 a root",
   Together[quartF[f4] - Qv[6]^2 Qv[5] f4 (w4 - (bS[3] - Qv[4] bS[2] W3/w4 + Qv[4]^2 Qv[5] bS[1] W3^2/w4^2 + Qv[4]^3 Qv[5]^2 Qv[6] W3^3/w4^3))] =!= 0];
  ctrl["A2: a wrong w2 map (Q1 Q2^2 w3^2/w2^2 dropped) does NOT make e3 a root", Together[cubicE[e3] - Qv[1] e3 (aS[2] - Qv[2] W3 aS[1]/w2 - w2)] =!= 0]];
(* the torus point: the arm variables of X' built from the chosen roots are these roots *)
Module[{e1, e2, e3, f1, f2, f3, f4, g1, g2, w, armOfW},
  (* e1, e2: the two other roots of the cubic (any order), f1, f2, f3: the three other roots of the quartic (any order), g1 = w7;
     X' is defined by w_j := e^{<omega_j, X' - X>} = (e1, e1 e2/Q1, w3, f1 f2 f3/(Q6^2 Q5), f1 f2/Q6, f1, g1).  Given e1 e2 e3 = Q1^2 Q2 w3,
     f1 f2 f3 f4 = Q6^3 Q5^2 Q4 w3 (products of all roots) and g1 g2 = Q7 w3, the definitions of the arm variables return the roots: *)
  e3 = Qv[1]^2 Qv[2] W3/(e1 e2); f4 = Qv[6]^3 Qv[5]^2 Qv[4] W3/(f1 f2 f3); g2 = Qv[7] W3/g1;
  w = {e1, e1 e2/Qv[1], W3, f1 f2 f3/(Qv[6]^2 Qv[5]), f1 f2/Qv[6], f1, g1};
  armOfW = {w[[1]], Qv[1] w[[2]]/w[[1]], Qv[1] Qv[2] w[[3]]/w[[2]], w[[6]], Qv[6] w[[5]]/w[[6]], Qv[6] Qv[5] w[[4]]/w[[5]], Qv[6] Qv[5] Qv[4] w[[3]]/w[[4]], w[[7]], Qv[7] w[[3]]/w[[7]]};
  chk["A2: the arm variables of the torus point w = (e1, e1 e2/Q1, w3, f1 f2 f3/(Q6^2 Q5), f1 f2/Q6, f1, g1) are (e1, e2, e3, f1, f2, f3, f4, g1, g2)",
   Together[armOfW - {e1, e2, e3, f1, f2, f3, f4, g1, g2}] === Table[0, {9}]];
  chk["A2: e^{<alpha_3, X'>} = w3^2/(Q3 w2 w4 w7) = (r om)^2/(r^2 w2 w4 w7) = 1 when om^2 = w2 w4 w7 (w3 = r om, Q3 = r^2)",
   Together[(W3^2/(Qv[3] ww[2] ww[4] ww[7]) /. {W3 -> rS omS, Qv[3] -> rS^2}) /. omS -> Sqrt[ww[2] ww[4] ww[7]]] === 1 &&
    Together[(W3^2/(Qv[3] ww[2] ww[4] ww[7]) /. {W3 -> rS omS, Qv[3] -> rS^2}) /. omS -> -Sqrt[ww[2] ww[4] ww[7]]] === 1];
  ctrl["A2: with om^2 = w2 w4 (w7 omitted) the point is NOT on the wall", Together[(W3^2/(Qv[3] ww[2] ww[4] ww[7]) /. {W3 -> rS omS, Qv[3] -> rS^2}) /. omS -> Sqrt[ww[2] ww[4]]] =!= 1]];

(* ================================================================================================================ *)
section["A3  the node identity"];
Module[{y1 = Qv[2] + Qv[4] + Qv[7], P0, R3full, R3rest, lamC, lhs, Num, sq, w3, ok = True},
  P0 = aS[2] bS[3] gS;
  R3full = RL[[3]]; R3rest = Expand[R3full - Qv[3] P0/W3];
  chk["A3: R3 = Q3 a2 b3 g/w3 + R3rest, where R3rest has no term of grade one (every monomial of R3rest has Q3^m3 with m3 >= 2)",
   AllTrue[CoefficientRules[Expand[R3rest /. W3 -> 1/wv], RWvars], #[[1, 10]] >= 2 &]];
  Do[Module[{lab = If[sg == 1, "C-", "C+"], cc, lam, lamCC},
     cc = cornC[lab]["c"] /. r -> rS; lam = cornC[lab]["lamStar"] /. r -> rS;
     (* w3 = r om, om = sg sq, Q3 = r^2 *)
     lamCC = sig3S - rS sg sq - (rS^2 P0/(rS sg sq)) - R3r;                 (* lambda_C = sigma_3 - w3 - Q3 P0/w3 - R3rest *)
     Num = (sig3S - 1 - rS^2) - sg rS (Fs + yS - y1) - R3r - 2 rS^2 y1 + sg rS rS^2 y1;
     chk["A3 " <> lab <> ": lambda_C - lambda*(1 + c) = (sigma3 - 1 - Q3) - sg r (F + y - y1) - R3rest - 2 Q3 y1 + sg r Q3 y1 with F = sq + P0/sq - 2 - y, y = P0 - 1 (sg = " <> ToString[sg] <> ")",
      Together[(lamCC - lam (1 + cc)) - (Num /. {Fs -> sq + P0/sq - 2 - (P0 - 1), yS -> P0 - 1})] === 0];
     chk["A3 " <> lab <> ": with Q3 = r^2 and w3 = r om, Q3 P0/w3 = sg r P0/sq (sg^2 = 1)", Together[(rS^2 P0/(rS (sg sq))) - sg rS P0/sq] === 0];
     ctrl["A3 " <> lab <> ": the identity with the sign-swapped first correction (c -> -c) fails",
      Together[(lamCC - lam (1 - cc)) - (Num /. {Fs -> sq + P0/sq - 2 - (P0 - 1), yS -> P0 - 1})] =!= 0];
     ctrl["A3 " <> lab <> ": the identity with the other lambda* (1 +- r)^2 fails",
      Together[(lamCC - (1 + sg rS)^2 (1 + cc)) - (Num /. {Fs -> sq + P0/sq - 2 - (P0 - 1), yS -> P0 - 1})] =!= 0]], {sg, {1, -1}}];
  chk["A3: with sqrt(1+x) = 1 + x/2 + T1 and (1+x)^(-1/2) = 1 - x/2 + T2: F = T1 + (1 + y) T2 - x y/2",
   Expand[((1 + xx/2 + T1s) + (1 + yy) (1 - xx/2 + T2s) - 2 - yy) - (T1s + (1 + yy) T2s - xx yy/2)] === 0];
  chk["A3: 1/w3 = 1/(r sg sq) = sg (1 - x/2 + T2)/r when 1/sq = 1 - x/2 + T2 (sg = +-1)",
   AllTrue[{1, -1}, Together[1/(rS # sqq) - # (1/sqq)/rS] === 0 &]];
  chk["A3: every monomial Q3^m3 w3^-k of R_2 becomes sg^k r^(2 m3 - k) (1 - x/2 + T2)^k with 2 m3 - k >= 1 (a polynomial in r)",
   AllTrue[CoefficientRules[RW[[2]], RWvars], 2 #[[1, 10]] - #[[1, 7]] >= 1 &]]];

(* ================================================================================================================ *)
section["A4  the binomial-series constants"];
(* binom(a, k+1) = binom(a, k) (a - k)/(k + 1) is the definition binom(a, k) = a (a-1) ... (a-k+1)/k!; checked exactly for k <= 200 *)
chk["A4: binom(a, k+1) = binom(a, k) (a - k)/(k + 1) for a = 1/2, -1/2 (the definition; exact check k = 2..200)",
  AllTrue[Range[2, 200], Binomial[1/2, # + 1] == Binomial[1/2, #] (1/2 - #)/(# + 1) && Binomial[-1/2, # + 1] == Binomial[-1/2, #] (-1/2 - #)/(# + 1) &]];
chk["A4: |(1/2 - k)/(k + 1)| < 1 and |(-1/2 - k)/(k + 1)| < 1 for k >= 2 (so |binom(1/2,k)| <= |binom(1/2,2)| = 1/8, |binom(-1/2,k)| <= |binom(-1/2,2)| = 3/8)",
  Reduce[Abs[(1/2 - k)/(k + 1)] >= 1 && k >= 2, k, Reals] === False && Reduce[Abs[(-1/2 - k)/(k + 1)] >= 1 && k >= 2, k, Reals] === False &&
   Abs[Binomial[1/2, 2]] == 1/8 && Abs[Binomial[-1/2, 2]] == 3/8];
chk["A4: the Taylor coefficients: sqrt(1+x) = 1 + x/2 + sum_{k>=2} binom(1/2,k) x^k, (1+x)^(-1/2) = 1 - x/2 + sum_{k>=2} binom(-1/2,k) x^k (to order 30)",
  CoefficientList[Normal[Series[Sqrt[1 + x], {x, 0, 30}]], x] == Table[Binomial[1/2, k], {k, 0, 30}] &&
   CoefficientList[Normal[Series[1/Sqrt[1 + x], {x, 0, 30}]], x] == Table[Binomial[-1/2, k], {k, 0, 30}]];
ctrl["A4: the constant 1/8 is NOT a bound for |binom(-1/2, 2)| (so the two constants are not interchangeable)", ! (Abs[Binomial[-1/2, 2]] <= 1/8)];

(* ================================================================================================================ *)
section["A5  level, phase, kappa and the branch of r"];
Module[{xi = -2 Pi I marks7/48, x3},
  chk["A5: <omega_3, d> = 102 and Im <omega_3, xi> = -2 pi (omega_3 . marks)/48 = -67 pi/12 (omega_3 = (4, 8, 12, 9, 6, 3, 6) in root coordinates)",
   fw7[[3]] == {4, 8, 12, 9, 6, 3, 6} && fw7[[3]] . dd7 == 102 && -2 Pi (fw7[[3]] . marks7)/48 == -67 Pi/12];
  x3 = xi[[3]] + tS dd7[[3]];
  chk["A5: x_3 = <alpha_3, X(t)> = t - i pi/6, so r = e^{-x_3/2} = e^{i pi/12} e^{-t/2} (|r| = s, arg r = pi/12) and r^2 = e^{-x_3} = Q_3",
   Simplify[x3 - (tS - I Pi/6)] === 0 && Simplify[Exp[-x3/2] - Exp[I Pi/12] Exp[-tS/2]] === 0 && Simplify[Exp[-x3/2]^2 - Exp[-x3]] === 0];
  chk["A5: Q_k = e^{-x_k} = e^{2 pi i marks_k/48} e^{-dd_k t}: Q2 = e^{i pi/8} s^2, Q4 = e^{i pi/8} s^4, Q7 = e^{i pi/12} s^10",
   Simplify[Exp[-(xi[[2]] + tS dd7[[2]])] - Exp[I Pi/8] Exp[-tS]] === 0 && Simplify[Exp[-(xi[[4]] + tS dd7[[4]])] - Exp[I Pi/8] Exp[-2 tS]] === 0 &&
    Simplify[Exp[-(xi[[7]] + tS dd7[[7]])] - Exp[I Pi/12] Exp[-5 tS]] === 0];
  ctrl["A5: the other branch r = -e^{i pi/12} s does not satisfy r = e^{-x_3/2}", Simplify[Exp[-x3/2] + Exp[I Pi/12] Exp[-tS/2]] =!= 0]];

summaryExit[];
