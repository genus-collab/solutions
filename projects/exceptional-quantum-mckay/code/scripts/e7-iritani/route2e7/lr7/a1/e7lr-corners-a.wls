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
(* e7lr-corners-a.wls NN -- agent a1, stage A part 1 (e), (f): the corner table of E7 and the EXACT expansions of the critical values.
   A  the corner data, exactly: varpi_p = lambda_p/2 (e7lg-fix.m), varpi_p - omega_3, Dynkin labels, levels L_p = <varpi_p, d>, phases
      phi_p = Im <varpi_p, xi>, the model of each isolated corner from the weights of its fixed point ((-2n, 2n+2) <-> A_n).
   B  for each corner the exact expansion of lambda/lambda* - 1 (lambda = u_p/kappa_p) as a power series in s = e^{-t/2} under the path grading
      with GENERAL Q's (qh[k], rh), to order s^NN, from the exact fixed-point maps (base system with the full R_i + the double-root condition);
      stability of the series under one more iteration; the first correction c_p (lowest order under the uniform grading Q_k -> eta Q_k,
      r -> eta^{1/2} r, as in E6's trop-a2.wls), checked against the predicted closed forms; the next order g_p along the path (exact zero tests in
      Q(zeta_96)); the series against the exact critical values of the fibre at t = 15, 20 (agreement to O(s^{NN+1})).
   C  the own rates: theta_p(lambda) = log(lamEx_p/lambda) at a GENERIC lambda (symbolic), its leading order along the path; for C the deviations
      L(W) = log(w2 w4 w7/(sigma2 sigma4 sigma7)) and Delta_C(W) at a generic w3 = W.
   Output: data/e7-corner-series.m *)
Global`pkgGet[(Global`pkgVSP <> "/e7lr/a1/e7lr-lib.wl")];
Global`pkgGet[a1Dir <> "/e7lr-corner-lib.wl"];
args = Rest[$ScriptCommandLine];
NN = If[Length[args] >= 1, ToExpression[args[[1]]], 16];
Print["e7lr-corners-a.wls  ", DateString[], "  NN = ", NN];
chk["the remainders R_i of data/e7-levi.m are polynomials in (a1, a2, b3, b2, b1, g, 1/w3) and the Q's", chkPoly];

(* ---------- A ---------- *)
section["A  the corner data"];
fwI = fwE;
mexp = AssociationThread[cornerNames -> (mExpOf /@ cornerNames)];
predM = <|"C-" -> {0, 0, 0, 0, 0, 0, 0}, "C+" -> {0, 0, 0, 0, 0, 0, 0}, "E2&E1" -> al[2], "p1" -> 2 al[1] + al[2], "E4&E5" -> al[4], "E5&E6" -> al[4] + 2 al[5],
   "p6" -> al[4] + 2 al[5] + 3 al[6], "p7" -> al[7]|>;
chk["varpi_p - omega_3 = 0 (C-+), a2 (E2&E1), 2a1 + a2 (p1), a4 (E4&E5), a4 + 2a5 (E5&E6), a4 + 2a5 + 3a6 (p6), a7 (p7), with varpi = lambda_p/2, lambda_C/2 of e7lg-fix.m",
  AllTrue[cornerNames, mexp[#] == predM[#] &]];
dyn = AssociationThread[cornerNames -> (CartE . varpiOf[#] & /@ cornerNames)];
Print["  Dynkin labels of varpi_p: ", dyn];
chk["varpi_p as weights: omega_3, omega_3, 2 omega_2 - omega_1, 3 omega_1, 2 omega_4 - omega_5, 3 omega_5 - 2 omega_6, 4 omega_6, 2 omega_7",
  Values[dyn] == {al[3], al[3], 2 al[2] - al[1], 3 al[1], 2 al[4] - al[5], 3 al[5] - 2 al[6], 4 al[6], 2 al[7]}];
lev0 = AssociationThread[cornerNames -> (levelOf /@ cornerNames)];
ph0 = AssociationThread[cornerNames -> (phaseOf /@ cornerNames)];
Print["  levels: ", lev0, ";  phases/pi: ", Map[#/Pi &, ph0]];
chk["levels L_p = <varpi_p, d> = 102, 102, 103, 105, 104, 110, 122, 107 (C-, C+, E2&E1, p1, E4&E5, E5&E6, p6, p7), pairwise distinct except the C pair",
  Values[lev0] == {102, 102, 103, 105, 104, 110, 122, 107} && Length[Union[Values[lev0]]] == 7];
chk["phases phi_p/pi = -67/12 (C), -137/24 (E2&E1, E4&E5), -47/8 (p1, E5&E6), -6 (p6), -17/3 (p7)",
  Map[#/Pi &, Values[ph0]] == {-67/12, -67/12, -137/24, -47/8, -137/24, -47/8, -6, -17/3}];
ptsW = AssociationThread[("pts" /. fixData)[[All, 1]] -> ("pts" /. fixData)[[All, 3]]];
chk["the fixed point of each isolated corner has weights (-2n, 2n+2) for its model A_n: E2&E1, E4&E5, p7 (-2,4) A1; p1, E5&E6 (-4,6) A2; p6 (-6,8) A3",
  AllTrue[{"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"}, Module[{n = ToExpression[StringDrop[cornerInfo[#]["model"], 1]]}, ptsW[#] == {-2 n, 2 n + 2}] &]];
ctrl["the A3 corner p6 does not carry the A2 weights", ptsW["p6"] != {-4, 6}];

(* ---------- B ---------- *)
section["B  exact expansions of lambda/lambda* - 1 to s^" <> ToString[NN]];
envS = envSer[NN];
udeg[m_] := Total[Exponent[m, qh /@ {1, 2, 4, 5, 6, 7}]] + Exponent[m, rh]/2;
termsOf[p_] := If[p === 0, {}, MonomialList[Expand[p], Join[qh /@ {1, 2, 4, 5, 6, 7}, {rh}]]];
alongD[p_] := PolynomialRemainder[Expand[p /. {qh[k_] :> z^(2 marksE[[k]]), rh -> z^4}], z^32 - z^16 + 1, z];
zN = Exp[2 Pi I/96];
toGen[e_] := e /. {qh[k_] :> Qv[k], rh -> r};
(* the predictions come from the hand expansion of the theta_p formulas of e7lr-charts.wls at the critical point (REPORT.txt, (f)).
   Test run at NN = 10 (logs/e7lr-corners-a-NN10.log): the prediction -3/2 Q5 at E5&E6 omitted the Q6 terms; redone by hand:
   theta = 2 log b1 - 3 log b2 - log vB - 3 log rho - 3 log s' + O(delta^5) with b1 = 1 + Q6, b2 = 1 + Q5, vB = 1 - Q6, rho = 1 + Q6,
   al' = Q5 + (4/27) Q6 (to first order) gives theta = 3/2 Q5 + 2/3 Q6, so c = -3/2 Q5 - 2/3 Q6 (= the machine value of that run).
   The same run, and the first NN = 16 run (logs/e7lr-corners-a-run1.log), had a bug in FirstPosition (Heads -> True: the head List matched; g_p and the own rates printed as -1/2); replaced by SelectFirst over the index range. *)
predC = <|"C-" -> -r (Qv[2] + Qv[4] + Qv[7]), "C+" -> r (Qv[2] + Qv[4] + Qv[7]), "E2&E1" -> -Qv[1]/2 - 2 Qv[2], "p1" -> -3 Qv[1]/2, "E4&E5" -> -2 Qv[4] - Qv[5]/2,
   "E5&E6" -> -3 Qv[5]/2 - 2 Qv[6]/3, "p6" -> -4 Qv[6]/3, "p7" -> -2 Qv[7]|>;
serRes = <||>;
Do[Module[{tm0 = AbsoluteTime[], sol, sol1, lamS, lamS1, rel, coefs, allT, minD, cT, cGen, cByK, remK, gk, stab, lead, nmax, alongCoefs, firstOrd},
   sol = solveSer[nm, envS, NN + 3];
   lamS = sol["lambda"];
   (* stability: one more step *)
   sol1 = solveSer[nm, envS, NN + 4]; lamS1 = sol1["lambda"];
   stab = Expand[Normal[lamS - lamS1]] === 0 && lamS[[5]] == NN + 1;
   rel = expandSer[lamS/lamStarOf[nm, envS["r"]] - 1];
   nmax = rel[[5]] - 1;
   coefs = Table[Expand[SeriesCoefficient[rel, k]], {k, 0, nmax}];
   allT = Flatten[Table[{k - 1, #} & /@ termsOf[coefs[[k]]], {k, 1, Length[coefs]}], 1];
   minD = Min[udeg /@ allT[[All, 2]]];
   cT = Select[allT, udeg[#[[2]]] == minD &];
   cGen = Total[toGen /@ cT[[All, 2]]];
   cByK = Table[Total[Cases[cT, {k, t_} :> t]], {k, 0, nmax}];
   remK = Table[alongD[coefs[[k + 1]] - cByK[[k + 1]]], {k, 0, nmax}];
   gk = SelectFirst[Range[0, nmax], remK[[# + 1]] =!= 0 &, Infinity];
   firstOrd = Min[cT[[All, 1]]];
   alongCoefs = Table[alongD[coefs[[k + 1]]], {k, 0, nmax}];
   serRes[nm] = <|"lambdaSeries" -> Normal[lamS], "relSeries" -> Normal[rel], "order" -> nmax, "stable" -> stab, "cGen" -> cGen, "cUniformDegree" -> minD,
     "cOrdersAlongD" -> Union[cT[[All, 1]]]/2, "g" -> If[gk === Infinity, Infinity, gk/2], "remLeadGen" -> If[gk === Infinity, 0, toGen[coefs[[gk + 1]] - cByK[[gk + 1]]]],
     "remLeadAlongD" -> If[gk === Infinity, 0, remK[[gk + 1]]], "alongDcoefs" -> alongCoefs, "time" -> Round[AbsoluteTime[] - tm0, 0.1]|>;
   Print["  ", StringPadRight[nm, 6], " (", serRes[nm]["time"], " s): series to s^", nmax, ", stable ", stab, ";  c_p = ", InputForm[cGen], " (uniform degree ", minD,
    ", along d at delta^", serRes[nm]["cOrdersAlongD"], ");  next order g_p = ", serRes[nm]["g"], ", leading remainder (general Q) ", InputForm[serRes[nm]["remLeadGen"]],
    " = ", N[serRes[nm]["remLeadAlongD"] /. z -> zN, 6], " delta^g along d"];
   Print["      along d: lambda/lambda* - 1 = ", Table[If[alongCoefs[[k + 1]] === 0, Nothing, Row[{N[alongCoefs[[k + 1]] /. z -> zN, 5], " delta^", k/2}]], {k, 0, Min[nmax, 14]}]]],
  {nm, cornerNames}];
chk["every series is stable under one more iteration of the map and carries all orders up to s^NN", AllTrue[cornerNames, serRes[#]["stable"] &]];
chk["the first corrections: c_{C-+} = -+r(Q2 + Q4 + Q7), c_{E2&E1} = -Q1/2 - 2 Q2, c_p1 = -3/2 Q1, c_{E4&E5} = -2 Q4 - Q5/2, c_{E5&E6} = -3/2 Q5 - 2/3 Q6, c_p6 = -4/3 Q6, c_p7 = -2 Q7",
  AllTrue[cornerNames, Expand[serRes[#]["cGen"] - predC[#]] === 0 &]];
Print["  g_p: ", Table[nm -> serRes[nm]["g"], {nm, cornerNames}]];
chk["every corner has a finite next order g_p within the computed range (the remainder after c_p does not vanish to order s^NN)", AllTrue[cornerNames, serRes[#]["g"] =!= Infinity &]];
ctrl["with the E6 coefficient -3/2 Q6 (A2 top) in place of -4/3 Q6 at the A3 corner p6 the first correction disagrees", Expand[serRes["p6"]["cGen"] - (-3 Qv[6]/2)] =!= 0];
(* the series against the exact fibre at t = 15, 20 *)
cmpT = Table[Module[{env = envNum[tt, 140], out},
    out = Table[Module[{ex = solveNum[nm, env], ser},
       ser = serRes[nm]["lambdaSeries"] /. s -> 1 /. {qh[k_] :> env["Q"][[k]], rh -> env["r"]};
       nm -> <|"exact" -> ex["lambda"], "diff" -> Abs[ser/ex["lambda"] - 1], "its" -> ex["its"]|>], {nm, cornerNames}];
    tt -> Association[out]], {tt, {15, 20}}];
cmpT = Association[cmpT];
Do[Print["  t = ", tt, ": |lambda_series(s^", NN, ")/lambda_exact - 1| = ", Table[nm -> sfE[cmpT[tt][nm]["diff"]], {nm, cornerNames}], "  (s^", NN + 1, " = ", sfE[Exp[-(NN + 1) tt/2]], ")"], {tt, {15, 20}}];
chk["the truncated series agrees with the exact critical values of the fibre at t = 15 and 20 to 100 s^(NN+1)",
  AllTrue[Flatten[Table[cmpT[tt][nm]["diff"] < 100 Exp[-(NN + 1) tt/2], {tt, {15, 20}}, {nm, cornerNames}]], TrueQ]];
ctrl["the series truncated two orders earlier misses the exact value at t = 15 by more than 100 s^(NN+1) for some corner",
  Module[{env = envNum[15, 140]}, AnyTrue[cornerNames, Function[nm, Module[{ser2 = Normal[serRes[nm]["lambdaSeries"] + O[s]^(NN - 1)]},
       Abs[(ser2 /. s -> 1 /. {qh[k_] :> env["Q"][[k]], rh -> env["r"]})/cmpT[15][nm]["exact"] - 1] > 100 Exp[-(NN + 1) 15/2]]]]]];

(* ---------- C ---------- *)
section["C  own rates: theta_p(lambda) at a generic lambda, and the node deviations at a generic w3 = W"];
NNo = Min[NN, 12];
envO = envSer[NNo];
own = <||>;
Do[Module[{tm0 = AbsoluteTime[], fb, th, cf, k0, lead},
   fb = fibreAtLam[nm, envO, lamS, NNo + 3];
   th = fb["theta"];
   cf = Table[Together[SeriesCoefficient[th, k]], {k, 0, th[[5]] - 1}];
   k0 = SelectFirst[Range[0, Length[cf] - 1], cf[[# + 1]] =!= 0 &, Infinity];
   lead = If[k0 === Infinity, 0, Factor[toGen[cf[[k0 + 1]]]]];
   own[nm] = <|"ownRate" -> If[k0 === Infinity, Infinity, k0/2], "leading" -> lead, "thetaCoefs" -> cf, "time" -> Round[AbsoluteTime[] - tm0, 0.1]|>;
   Print["  ", StringPadRight[nm, 6], " (", own[nm]["time"], " s): theta_p(lambda) = O(delta^", own[nm]["ownRate"], "), leading term ", InputForm[lead]]],
  {nm, {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"}}];
chk["own rates (order in delta of theta_p at |lambda| ~ 1): 1 (E2&E1), 1 (p1), 2 (E4&E5), 3 (E5&E6), 4 (p6), 5 (p7)",
  {own["E2&E1"]["ownRate"], own["p1"]["ownRate"], own["E4&E5"]["ownRate"], own["E5&E6"]["ownRate"], own["p6"]["ownRate"], own["p7"]["ownRate"]} == {1, 1, 2, 3, 4, 5}];
(* consistency: at lambda = lambda*, theta = -c_p + O(delta^g): the leading term of theta at lambda* is minus the leading term of c_p *)
chk["at lambda = lambda*_p the leading term of theta_p is minus the leading part of c_p (for each isolated corner)",
  AllTrue[{"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"}, Module[{nm = #, k0 = 2 own[#]["ownRate"], cLead},
      cLead = Total[Select[termsOf[serRes[nm]["cGen"] /. {Qv[k_] :> qh[k] s^(2 ddE[[k]]), r -> rh s}], Exponent[#, s] == k0 &]] /. s -> 1;
      Expand[(own[nm]["thetaCoefs"][[k0 + 1]] /. lamS -> lamStarOf[nm, 0]) + cLead] === 0] &]];
fbC = fibreAtW[envO, Wsym, NNo + 3];
cfL = Table[Together[SeriesCoefficient[fbC["L"], k]], {k, 0, fbC["L"][[5]] - 1}];
cfD = Table[Together[SeriesCoefficient[fbC["DeltaC"], k]], {k, 0, fbC["DeltaC"][[5]] - 1}];
kL = SelectFirst[Range[0, Length[cfL] - 1], cfL[[# + 1]] =!= 0 &, Infinity]; kD = SelectFirst[Range[0, Length[cfD] - 1], cfD[[# + 1]] =!= 0 &, Infinity];
Print["  node: L(W) = O(delta^", kL/2, "), leading ", InputForm[Factor[toGen[cfL[[kL + 1]]]]], ";  Delta_C(W) = O(delta^", kD/2, "), leading ", InputForm[Factor[toGen[cfD[[kD + 1]]]]]];
chk["node corner: the own rate is 1 (L(W) - log(sigma2 sigma4 sigma7) = O(delta |W|)) and Delta_C(W) = O(delta^2)", kL == 2 && kD == 4];
own["C"] = <|"ownRate" -> kL/2, "leadingL" -> Factor[toGen[cfL[[kL + 1]]]], "DeltaCorder" -> kD/2, "leadingDeltaC" -> Factor[toGen[cfD[[kD + 1]]]]|>;

Global`pkgPut[<|"note" -> "agent a1 (e7lr-corners-a.wls): exact series of lambda/lambda* - 1 at the eight E7 corners (path grading: Q_k -> s^{2 d_k} qh[k], Q_3 -> s^2 rh^2, r -> s rh, s = e^{-t/2}, delta = s^2; setting s = 1, qh -> Q, rh -> r gives the multivariate expansion), first corrections c_p (general Q; r = e^{-x_3/2}), next orders g_p along the path, own rates and leading forms of theta_p(lambda) (lamS = lambda), node deviations (Wsym = w3).",
   "NN" -> NN, "series" -> serRes, "own" -> own, "cmp" -> cmpT|>, a1Dir <> "/data/e7-corner-series.m"];
Print["  wrote data/e7-corner-series.m"];
summaryExit[];
