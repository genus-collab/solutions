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
(* d3-a.wls -- agent d3-a12: the EXACT part of the local bounds at E2&E1, p1, p7 (identities of rational functions; no numerics in a
   decision).  The E7 analogue of lem:E6Ilocal (a) for these charts, and the algebraic identities behind every majorant of d3charts.wl.
   A0  corner data (LR7/a1/e7-corners.m): levels, scales lambda = M_p lambda_C, |M_p| = delta^k, model critical values, c_p.
   A1  input consistency: the Levi form S_i = s_i + R_i equals the orbit sum S_i(Q, w) at a random rational point (LR7/a1 H1).
   A2  the charts: (d1) at E2&E1 with the root map G, (d2) at p1, the quadratic arm at p7; the theta formulas; the model facts
       (critical values, discriminants, which roots collide); the root lower bound used for Phi.
   A3  the split form, the Phi terms and N(gamma) for the 63 positive roots; the A1 corner parts.
   A4  the identities behind the second-order majorants (first-order parts x^(1)), and the leading forms against LR7/a1's thetaLeading.
   Controls: perturbed identities and wrong first-order parts are detected. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "d3lib.wl"];
Print["d3-a.wls  ", DateString[]];
zeroQ[e_] := Together[e] === 0;
SeedRandom[71007];

(* ================= A0 ================= *)
section["A0  corner data"];
Module[{rowE = cornerRow["E2&E1"], rowP = cornerRow["p1"], row7 = cornerRow["p7"], ok},
  Print["  E2&E1: level ", rowE["level"], ", kappa/kappaC ", rowE["kappaOverKappaC"], ", lambda* ", rowE["lamStar"], ", c ", rowE["c"], ", own rate ", rowE["ownRate"]];
  Print["  p1:    level ", rowP["level"], ", kappa/kappaC ", rowP["kappaOverKappaC"], ", lambda* ", rowP["lamStar"], ", c ", rowP["c"], ", own rate ", rowP["ownRate"]];
  Print["  p7:    level ", row7["level"], ", kappa/kappaC ", row7["kappaOverKappaC"], ", lambda* ", row7["lamStar"], ", c ", row7["c"], ", own rate ", row7["ownRate"]];
  ok = rowE["kappaOverKappaC"] === 1/Qv[2] && rowP["kappaOverKappaC"] === 1/(Qv[1]^2 Qv[2]) && row7["kappaOverKappaC"] === 1/Qv[7] &&
    {rowE["level"], rowP["level"], row7["level"]} === {103, 105, 107} && cornerRow["C-"]["level"] === 102 &&
    rowE["lamStar"] === -1/4 && rowP["lamStar"] === 4/27 && row7["lamStar"] === -1/4;
  chk["A0: lambda = Lambda/kappa_p = M_p lambda_C with M_p = Q2, Q1^2 Q2, Q7 (|M_p| = delta^k, k = 1, 3, 5 = L_p - L_C); levels 103, 105, 107 over L_C = 102; lambda* = -1/4, 4/27, -1/4", ok];
  chk["A0: k = level offset from C equals the delta-degree of M_p (dd = (1,1,1,2,3,4,5))",
   Exponent[(1/rowE["kappaOverKappaC"]) /. Qv[j_] :> dlt^ddE[[j]], dlt] == 1 && Exponent[(1/rowP["kappaOverKappaC"]) /. Qv[j_] :> dlt^ddE[[j]], dlt] == 3 &&
    Exponent[(1/row7["kappaOverKappaC"]) /. Qv[j_] :> dlt^ddE[[j]], dlt] == 5]];

(* ================= A1 ================= *)
section["A1  input consistency of the Levi form (LR7/a1, H1)"];
loadSigma[];
(* a random rational point (Q, w); arm variables from w; S_i(Q, w) = sum over the orbit of Q^{omega_i - omega} w^{Cart.omega} *)
armVals[qv_, wv_] := Module[{e1, e2, e3, f1, f2, f3, f4, g1, g2},
   e1 = wv[[1]]; e2 = qv[[1]] wv[[2]]/wv[[1]]; e3 = qv[[1]] qv[[2]] wv[[3]]/wv[[2]];
   f1 = wv[[6]]; f2 = qv[[6]] wv[[5]]/wv[[6]]; f3 = qv[[6]] qv[[5]] wv[[4]]/wv[[5]]; f4 = qv[[6]] qv[[5]] qv[[4]] wv[[3]]/wv[[4]];
   g1 = wv[[7]]; g2 = qv[[7]] wv[[3]]/wv[[7]];
   {aS[1] -> e1 + e2 + e3, aS[2] -> (e1 e2 + e1 e3 + e2 e3)/qv[[1]], bS[1] -> f1 + f2 + f3 + f4,
    bS[2] -> SymmetricPolynomial[2, {f1, f2, f3, f4}]/qv[[6]], bS[3] -> SymmetricPolynomial[3, {f1, f2, f3, f4}]/(qv[[6]]^2 qv[[5]]), gS -> g1 + g2,
    W3 -> wv[[3]], Qv[j_] :> qv[[j]]}];
Module[{qv, wv, aVal, aOne, Sorb, Slevi, bad},
  qv = Table[RandomInteger[{1, 9}]/RandomInteger[{11, 29}], {7}];
  wv = Table[RandomInteger[{2, 19}]/RandomInteger[{3, 23}], {7}];
  aVal = armVals[qv, wv]; aOne = armVals[qv, ConstantArray[1, 7]];
  Sorb = Table[Total[(Times @@ (qv^(fwE[[i]] - #))) (Times @@ (wv^(CartE . #))) & /@ orbsE[[i]]], {i, 7}];
  Slevi = Table[(levE["s"][[i]] + RR[[i]]) /. aVal, {i, 7}];
  chk["A1: s_i + R_i = S_i(Q, w) exactly at a random rational point, i = 1..7 (the Levi form of LR7/a1)", Slevi === Sorb];
  bad = (levE["s"][[3]] + RR[[3]] + Qv[2] Qv[3]/W3^2) /. aVal;
  ctrl["A1: a perturbed Levi term (Q2 Q3/w3^2 added to S_3) is detected", bad =!= Sorb[[3]]];
  chk["A1: sigma_i (orbit sum at w = 1) equals the Levi form s_i + R_i evaluated at w = 1 (X' = X), i = 1..7, at the same Q",
   Table[(levE["s"][[i]] + RR[[i]]) /. aOne, {i, 7}] === (sigE /. Qv[j_] :> qv[[j]])]];

(* ================= A2 ================= *)
section["A2  the charts and the theta formulas"];
Cc[v_] := v^3 - v^2 + al v - be;
beOfVB = vB^3 - vB^2 + al vB;                 (* C(vB) = 0 *)
(* (d1) *)
chk["(d1): C(v) = (v - vB)(v^2 - (1 - vB) v + be/vB) on the curve C(vB) = 0; the quadratic at v = (1 - vB) x is (1 - vB)^2 (x^2 - x - lamEx), lamEx = -be/(vB (1 - vB)^2)",
  zeroQ[(Cc[v] - (v - vB) (v^2 - (1 - vB) v + be/vB)) /. be -> beOfVB] && zeroQ[(((1 - vB) x)^2 - (1 - vB)^2 x + be/vB) - (1 - vB)^2 (x^2 - x + be/(vB (1 - vB)^2))]];
chk["(d1): lamEx = -be vB^3/(al vB - be)^2 on the curve (the form used, free of the factor 1 - vB)",
  zeroQ[(-be/(vB (1 - vB)^2) - (-be vB^3/(al vB - be)^2)) /. be -> beOfVB]];
chk["(d1): e2 = a1 (1 - vB) v, e3 = a1 (1 - vB)(1 - v) with v^2 - v = lamEx give e2 + e3 = a1 (1 - vB), e2 e3 = a1^2 be/vB, lamEx = -e2 e3/(e2 + e3)^2, e2/e3 = v/(1 - v)",
  zeroQ[(a1 (1 - vB) v + a1 (1 - vB) (1 - v)) - a1 (1 - vB)] && zeroQ[Expand[(a1 (1 - vB) v) (a1 (1 - vB) (1 - v)) - a1^2 be/vB] /. v^2 -> v + (-be/(vB (1 - vB)^2))] &&
   zeroQ[(-(a1 (1 - vB) v) (a1 (1 - vB) (1 - v))/(a1 (1 - vB))^2) - (v^2 - v)]];
chk["(e) E2&E1: lamEx/lambda = (-w3/lC) a1 vB a2^-2 (1 - be/(al vB))^-2 for lambda = Q2 lC, al = Q1 a2/a1^2, be = Q1^2 Q2 w3/a1^3 (theta = log(-w3/lC) + log a1 - 2 log a2 + log vB - 2 log(1 - be/(al vB)))",
  zeroQ[((-be vB^3/(al vB - be)^2)/(Qv[2] lC) - (-w3/lC) a1 vB a2^-2 (1 - be/(al vB))^-2) /. {al -> Qv[1] a2/a1^2, be -> Qv[1]^2 Qv[2] w3/a1^3}]];
ctrl["(e) E2&E1: with lambda = Q1 lC (a wrong scale) the theta identity fails",
  ! zeroQ[((-be vB^3/(al vB - be)^2)/(Qv[1] lC) - (-w3/lC) a1 vB a2^-2 (1 - be/(al vB))^-2) /. {al -> Qv[1] a2/a1^2, be -> Qv[1]^2 Qv[2] w3/a1^3}]];
(* the root map G of (d1) *)
Gm[v_] := 1 - al/v + be/v^2;
chk["(d1) root map: C(v) = v^2 (v - G(v)) with G(v) = 1 - al/v + be/v^2, and C'(v) = 2 v (v - G(v)) + v^2 (1 - G'(v)); so at a root C'(vB) = vB^2 (1 - G'(vB)) != 0 when |G'| < 1 (vB simple)",
  zeroQ[Cc[v] - v^2 (v - Gm[v])] && zeroQ[D[Cc[v], v] - (2 v (v - Gm[v]) + v^2 (1 - D[Gm[v], v]))]];
chk["(d1) root map: at a fixed point vB = G(vB): vB - 1 + al = G(vB) - 1 + al = al (vB - 1)/vB + be/vB^2 (the second-order bound of log vB)",
  zeroQ[(Gm[vB] - 1 + al) - (al (vB - 1)/vB + be/vB^2)]];
ctrl["(d1) root map: the same identity with be/vB (in place of be/vB^2) fails", ! zeroQ[(Gm[vB] - 1 + al) - (al (vB - 1)/vB + be/vB)]];
(* (d2) *)
sub2 = {al -> (1 - sS^2)/3, cC -> (1 - sS)/3};
chk["(d2): C(s v + c) = s^3 (v^3 - v^2 + lamEx), s^2 = 1 - 3 al, c = (1 - s)/3, lamEx = (c^2 (1 - 2c) - be)/s^3 (c^3 - c^2 + al c = c^2 (1 - 2c))",
  zeroQ[(Cc[sS v + cC] - sS^3 (v^3 - v^2 + (cC^2 (1 - 2 cC) - be)/sS^3)) /. sub2]];
chk["(d2): c = al/(1 + s) and c (2 - 3c) = al (so c = al/2 + 3c^2/2)", zeroQ[(cC - al/(1 + sS)) /. sub2] && zeroQ[(cC (2 - 3 cC) - al) /. sub2]];
chk["(e) p1: lamEx/lambda = ((-w3/lC) + c^2 (1 - 2c) a1^3/lambda)/(a1 s)^3 for lambda = Q1^2 Q2 lC (theta = log(-w3/lC + c^2 (1 - 2c) a1^3/lambda) - 3 log(a1 s))",
  zeroQ[((cC^2 (1 - 2 cC) - be)/sS^3/lam - ((-w3/lC) + cC^2 (1 - 2 cC) a1^3/lam)/(a1 sS)^3) /. be -> Qv[1]^2 Qv[2] w3/a1^3 /. lam -> Qv[1]^2 Qv[2] lC]];
chk["(e) p1: (a1 s)^2 = a1^2 - 3 Q1 a2 (so -3 log(a1 s) = -(3/2) log(1 + W), W = a1^2 - 3 Q1 a2 - 1, principal branches near 1)",
  zeroQ[((a1 sS)^2 - (a1^2 - 3 Qv[1] a2)) /. sS -> Sqrt[1 - 3 Qv[1] a2/a1^2]]];
chk["(d2): e_i/e_j = (s v_i + c)/(s v_j + c) = (v_i/v_j)(1 + c/(s v_i))/(1 + c/(s v_j))", zeroQ[(sS vi + cC)/(sS vj + cC) - (vi/vj) (1 + cC/(sS vi))/(1 + cC/(sS vj))]];
ctrl["(d2): c = (1 + s)/3 does not give s^3 (v^3 - v^2 + .)", ! zeroQ[(Cc[sS v + cC] - sS^3 (v^3 - v^2 + (cC^2 (1 - 2 cC) - be)/sS^3)) /. {al -> (1 - sS^2)/3, cC -> (1 + sS)/3}]];
(* p7 *)
chk["p7: v = g1/g satisfies v^2 - v = -g1 g2/(g1 + g2)^2 = -Q7 w3/g^2 (g1 g2 = Q7 w3), g1/g2 = v/(1 - v); lamEx/lambda = (-w3/lC) g^-2 for lambda = Q7 lC",
  zeroQ[((g1/(g1 + g2))^2 - g1/(g1 + g2)) + g1 g2/(g1 + g2)^2] && zeroQ[(-Qv[7] w3/gg^2 /. w3 -> g1 g2/Qv[7] /. gg -> g1 + g2) + g1 g2/(g1 + g2)^2] &&
   zeroQ[(-Qv[7] w3/gg^2)/(Qv[7] lC) - (-w3/lC) gg^-2]];
(* the models: critical values and which roots collide *)
chk["A1 model v^2 - v = lam: discriminant 1 + 4 lam; double root only at lam = -1/4, v = 1/2 (so e2 = e3 iff lamEx = -1/4 in (d1), g1 = g2 iff lamEx = -1/4 at p7)",
  Expand[Discriminant[v^2 - v - lam, v] - (1 + 4 lam)] === 0 && Expand[(v^2 - v + 1/4) - (v - 1/2)^2] === 0];
chk["A2 model v^3 - v^2 + lam: discriminant -lam (27 lam - 4); at lam = 4/27 it is (v - 2/3)^2 (v + 1/3), at lam = 0 it is v^2 (v - 1)",
  Expand[Discriminant[v^3 - v^2 + lam, v] + lam (27 lam - 4)] === 0 && Expand[(v^3 - v^2 + 4/27) - (v - 2/3)^2 (v + 1/3)] === 0 && Expand[(v^3 - v^2) - v^2 (v - 1)] === 0];
chk["A2: at lam = 4/27 the double root 2/3 has the larger modulus: with e = a1 (s v + c), |2s/3 + c| >= 2|s|/3 - |c| > |s|/3 + |c| >= |-s/3 + c| when |s| > 6 |c| (sa = |s|, cc = |c|)",
  Simplify[(2 sa/3 - cc) - (sa/3 + cc) > 0, sa > 6 cc && cc >= 0] === True];
ctrl["A2 model: lam = -4/27 is not a critical value (the discriminant is non-zero there)", (Discriminant[v^3 - v^2 + lam, v] /. lam -> -4/27) != 0];
(* the root lower bound: every root of v^3 - v^2 + lamEx has |v| >= rs(L), rs^2 (1 + rs) = L = |lamEx|, and 1/rs(L) <= L^(-1/2) + 1/2 *)
Module[{xs, r0, num},
  r0 = xs/(1 + xs/2);
  num = Together[(1 + xs/2)^2 - (1 + r0)];
  chk["root bound: with r0 = sqrt(L)/(1 + sqrt(L)/2) (x = sqrt L > 0): (1 + x/2)^2 - (1 + r0) = x^2 (6 + x)/(8 (1 + x/2)) > 0, hence r0^2 (1 + r0) <= L, rs(L) >= r0, 1/rs(L) <= L^(-1/2) + 1/2",
   zeroQ[num - xs^2 (6 + xs)/(8 (1 + xs/2))] && zeroQ[(1/r0) - (1/xs + 1/2)] && zeroQ[r0^2 (1 + r0) - xs^2 (1 + r0)/(1 + xs/2)^2]]];
chk["root bound: |lamEx| = |v|^2 |1 - v| <= |v|^2 (1 + |v|) for a root v (since lamEx = v^2 - v^3 = v^2 (1 - v)) and r -> r^2 (1 + r) is increasing on r >= 0",
  zeroQ[(v^2 - v^3) - v^2 (1 - v)] && Simplify[D[r^2 (1 + r), r] > 0, r > 0]];

(* ================= A3 ================= *)
section["A3  the split form, the Phi terms, N(gamma)"];
(* LR7/a1 (c): a12 = <gamma, (2 a1 + a2)/3>, b12 = <gamma, (a1 + 2 a2)/3> (Cartan pairing gamma.Cart.beta) *)
pairC[c1_, c2_] := c1 . CartE . c2;
u7[k_] := UnitVector[7, k];
a12[g_] := pairC[g, (2 u7[1] + u7[2])/3]; b12[g_] := pairC[g, (u7[1] + 2 u7[2])/3]; c7[g_] := pairC[g, u7[7]]/2;
chk["A3: (a12, b12) = (1, 0) for alpha_1, (0, 1) for alpha_2, (-1/3, -2/3) for alpha_3, (0, 0) for alpha_4..alpha_7; c7(alpha_7) = 1",
  {a12[u7[1]], b12[u7[1]]} === {1, 0} && {a12[u7[2]], b12[u7[2]]} === {0, 1} && {a12[u7[3]], b12[u7[3]]} === {-1/3, -2/3} &&
   AllTrue[Range[4, 7], {a12[u7[#]], b12[u7[#]]} === {0, 0} &] && c7[u7[7]] === 1];
(* the cubic-arm part in the A2 chart: a12 dlog(e1/e2) + b12 dlog(e2/e3) = a12 dlog(v1/v2) + b12 dlog(v2/v3) + dPhi, Phi = a12 (phi1 - phi2) + b12 (phi2 - phi3):
   this is the identity e_i/e_j = (v_i/v_j) e^{phi_i - phi_j} of A2 for (i, j) = (1, 2), (2, 3), combined linearly (logs modulo 2 pi i) *)
chk["A3: e1/e2 = (v1/v2) (1 + c/(s v1))/(1 + c/(s v2)) and e2/e3 = (v2/v3) (1 + c/(s v2))/(1 + c/(s v3)) for e_i = a1 (s v_i + c)",
  zeroQ[(aa1 (sS vv[1] + cC))/(aa1 (sS vv[2] + cC)) - (vv[1]/vv[2]) (1 + cC/(sS vv[1]))/(1 + cC/(sS vv[2]))] &&
   zeroQ[(aa1 (sS vv[2] + cC))/(aa1 (sS vv[3] + cC)) - (vv[2]/vv[3]) (1 + cC/(sS vv[2]))/(1 + cC/(sS vv[3]))]];
(* N(gamma) = (|a12| + |b12 - a12| + |b12|)/2 bounds Phi_gamma = a12 phi1 + (b12 - a12) phi2 - b12 phi3 by N 2 max|phi_i| *)
Module[{Ns = Table[{g, (Abs[a12[g]] + Abs[b12[g] - a12[g]] + Abs[b12[g]])/2}, {g, posRootsE}]},
  Print["  N(gamma) over the 63 positive roots: values ", Union[Ns[[All, 2]]], ";  N(alpha_1) = ", (Abs[a12[u7[1]]] + Abs[b12[u7[1]] - a12[u7[1]]] + Abs[b12[u7[1]]])/2,
   ", N(alpha_2) = ", (Abs[a12[u7[2]]] + Abs[b12[u7[2]] - a12[u7[2]]] + Abs[b12[u7[2]]])/2];
  chk["A3: Phi_gamma = a12 phi1 + (b12 - a12) phi2 - b12 phi3, so |Phi_gamma| <= N(gamma) PhiBar with N = (|a12| + |b12 - a12| + |b12|)/2 and PhiBar = 2 Ups(xPhi); N(alpha_1) = N(alpha_2) = 1; N <= 1 on all 63 positive roots",
   Expand[A12 (p1 - p2) + B12 (p2 - p3) - (A12 p1 + (B12 - A12) p2 - B12 p3)] === 0 && Max[Ns[[All, 2]]] <= 1 &&
    (Abs[a12[u7[1]]] + Abs[b12[u7[1]] - a12[u7[1]]] + Abs[b12[u7[1]]])/2 == 1 && (Abs[a12[u7[2]]] + Abs[b12[u7[2]] - a12[u7[2]]] + Abs[b12[u7[2]]])/2 == 1]];
chk["A3: the A1 corner part at E2&E1: a12 log(e1/e2) + b12 log(e2/e3) = (b12 - a12/2) log(e2/e3) + (3 a12/2) log e1 - (a12/2) log(e1 e2 e3) (anti-invariant part under e2 <-> e3: (b12 - a12/2) log(v/(1 - v)))",
  Expand[(A12 (l1 - l2) + B12 (l2 - l3)) - ((B12 - A12/2) (l2 - l3) + (3 A12/2) l1 - (A12/2) (l1 + l2 + l3))] === 0];

(* ================= A4 ================= *)
section["A4  the first-order parts and the identities behind the second-order majorants"];
chk["A4 E2&E1: -be/(al vB) - Q1 lambda = Q1 Q2 lC ((-w3/lC)/(a1 a2 vB) - 1) for lambda = Q2 lC (|Q1 Q2 lC| = delta y)",
  zeroQ[((-be/(al vB)) - Qv[1] Qv[2] lC) - Qv[1] Qv[2] lC ((-w3/lC)/(a1 a2 vB) - 1) /. {al -> Qv[1] a2/a1^2, be -> Qv[1]^2 Qv[2] w3/a1^3}]];
chk["A4 E2&E1: al - Q1 = Q1 (a2 - a1^2)/a1^2 and a2 - a1^2 = (a2 - 1) - (a1^2 - 1)", zeroQ[(Qv[1] a2/a1^2 - Qv[1]) - Qv[1] (a2 - a1^2)/a1^2]];
chk["A4 p1: with a1 = 1 + Q1 + z: W = a1^2 - 3 Q1 a2 - 1 = -Q1 + 2 z + (Q1 + z)^2 - 3 Q1 (a2 - 1)",
  Expand[((1 + Qv[1] + z)^2 - 3 Qv[1] a2 - 1) - (-Qv[1] + 2 z + (Qv[1] + z)^2 - 3 Qv[1] (a2 - 1))] === 0];
chk["A4 p1: with c = Q1/2 + eta and F = (1 - 2c) a1^3: c^2 (1 - 2c) a1^3 - Q1^2/4 = (Q1^2/4)(F - 1) + (Q1 eta + eta^2) F; and c - Q1/2 = (al - Q1)/2 + (3/2) c^2 when c (2 - 3c) = al",
  Expand[((Qv[1]/2 + eta)^2 (1 - 2 (Qv[1]/2 + eta)) a1^3 - Qv[1]^2/4) - ((Qv[1]^2/4) ((1 - 2 (Qv[1]/2 + eta)) a1^3 - 1) + (Qv[1] eta + eta^2) (1 - 2 (Qv[1]/2 + eta)) a1^3)] === 0 &&
   zeroQ[(cC - Qv[1]/2) - ((cC (2 - 3 cC) - Qv[1])/2 + (3/2) cC^2)]];
chk["A4 p1: X^(1) = Q1^2/(4 lambda): the leading part of c^2 (1 - 2c) a1^3/lambda (c = al/2 + O(al^2), al = Q1 + O(delta^2))",
  Normal[Series[((cC^2 (1 - 2 cC)) /. cC -> (1 - Sqrt[1 - 3 alx])/3), {alx, 0, 2}]] === alx^2/4];
(* the leading forms against LR7/a1's thetaLeading (computed there by a different method: exact series of the fibre) *)
Module[{mine = <|"E2&E1" -> -(2 Qv[1] lam + 2 Qv[2] + Qv[2]/lam), "p1" -> (3/2) Qv[1] + Qv[1]^2/(4 lam), "p7" -> -Qv[7] (2 + 1/lam)|>, ok = True, fo, tl},
  Do[tl = cornerRow[nm]["thetaLeading"] /. Global`lambda -> lam;
   fo = Expand[Normal[Series[(mine[nm] - tl) /. Qv[k_] :> eta^ddE[[k]] Qv[k], {eta, 0, cornerRow[nm]["ownRate"]}]]];
   Print["  ", nm, ": my thetaLead = ", InputForm[mine[nm]], ";  LR7/a1 thetaLeading = ", InputForm[tl], ";  difference to own order: ", fo];
   ok = ok && fo === 0, {nm, {"E2&E1", "p1", "p7"}}];
  chk["A4: the leading forms used here agree with LR7/a1's thetaLeading (computed there from the exact series of the fibre) to the own order", ok];
  ctrl["A4: a wrong leading form at E2&E1 (2 Q2 -> Q2) is detected against LR7/a1",
   Expand[Normal[Series[((-(2 Qv[1] lam + Qv[2] + Qv[2]/lam)) - (cornerRow["E2&E1"]["thetaLeading"] /. Global`lambda -> lam)) /. Qv[k_] :> eta^ddE[[k]] Qv[k], {eta, 0, 1}]]] =!= 0]];
(* the logarithm inequalities (hand proofs in REPORT section 3; here the exact series identities) *)
chk["A4: log(1 + z) - z = sum_{n >= 2} (-1)^(n+1) z^n/n (so |log(1 + z) - z| <= |z|^2/(2(1 - |z|)), |log(1 + z)| <= |z|/(1 - |z|) for |z| < 1)",
  Normal[Series[Log[1 + z] - z, {z, 0, 8}]] === Sum[(-1)^(n + 1) z^n/n, {n, 2, 8}]];
chk["A4: sqrt(1 - z) = 1 - sum_{k >= 1} c_k z^k with c_k > 0 (k = 1..30), hence Re sqrt(1 - z) >= sqrt(1 - |z|) >= 1 - |z| for |z| < 1",
  AllTrue[CoefficientList[Normal[Series[Sqrt[1 - z], {z, 0, 30}]], z][[2 ;;]], # < 0 &] &&
   AllTrue[Range[1, 30], (Binomial[1/2, #] (-1)^# < 0) &]];
summaryExit[];
