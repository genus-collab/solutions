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
(* a12-a.wls -- agent c1-a12 (E7 stage C1): the EXACT algebra behind Steps 2 and 4 for the corners E2&E1, p1, p7 (symbolic identities only).
   A0  the corner data (LR7/a1/e7-corners.m) against the brief's table; M_p = Q^{varpi_p - omega_3}; levels, phases, canonical logs; the path.
   A1  the structure of the E7 Levi form used by the majorants (data/e7-levi.m of LR7/a1, used as given) and an input-consistency test:
       s_i + R_i equals the orbit sum S_i(Q, w) at random rational points (Q, w) and at w = 1 (sigma_i).
   A2  the walls: the cubic arm (discriminant, b_-+, the function h with its exact coefficients and tail bound), the quadratic arm.
   A3  the corner identities  den_b (rho_b - 1) = num_b  (rho_b := u_b/(kappa_p lambda*_p (1 + c_p)) = M_p lambda_C/(lambda*_p (1 + c_p))).
   Controls: a perturbed Levi term breaks A1; the wrong sign of the square root in b_- breaks A2; a wrong lambda* and a wrong M_p break A3. *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "a12-lib.wl"}]];
Print["a12-a.wls   ", DateString[]];

myCorners = {"E2&E1", "p1", "p7"};

section["A0  the corner data"];
chk["A0: E7 Cartan matrix: chain 1-2-3-4-5-6 with 7 on 3 (symmetric, diagonal 2, the edges as stated)",
  CartE == Table[Which[i == j, 2, MemberQ[{{1, 2}, {2, 3}, {3, 4}, {4, 5}, {5, 6}, {3, 7}}, Sort[{i, j}]], -1, True, 0], {i, 7}, {j, 7}]];
chk["A0: marks (2,3,4,3,2,1,2) (group data) and dd = (1,1,1,2,3,4,5)", marksE == {2, 3, 4, 3, 2, 1, 2} && ddE == {1, 1, 1, 2, 3, 4, 5}];
(* the brief's table for the three corners *)
briefT = <|"E2&E1" -> <|"label" -> "3", "model" -> "A1", "arm" -> {2, 1}, "level" -> 103, "lamStar" -> -1/4, "c" -> -Qv[1]/2 - 2 Qv[2], "g" -> 2|>,
   "p1" -> <|"label" -> "2", "model" -> "A2", "arm" -> {2, 1}, "level" -> 105, "lamStar" -> 4/27, "c" -> -3 Qv[1]/2, "g" -> 2|>,
   "p7" -> <|"label" -> "2''", "model" -> "A1", "arm" -> {7}, "level" -> 107, "lamStar" -> -1/4, "c" -> -2 Qv[7], "g" -> 6|>|>;
Do[Module[{row = cornerRow[nm], bt = briefT[nm]},
   chk["A0 " <> nm <> ": e7-corners.m agrees with the brief: label " <> bt["label"] <> ", model " <> bt["model"] <> ", arm " <> ToString[bt["arm"]] <>
     ", level " <> ToString[bt["level"]] <> ", lambda* " <> ToString[InputForm[bt["lamStar"]]] <> ", c_p " <> ToString[InputForm[bt["c"]]] <> ", g_p " <> ToString[bt["g"]],
    row["label"] === bt["label"] && row["model"] === bt["model"] && row["arm"] === bt["arm"] && row["level"] === bt["level"] &&
     row["lamStar"] === bt["lamStar"] && Expand[row["c"] - bt["c"]] === 0 && row["g"] === bt["g"]]], {nm, myCorners}];
predM = <|"E2&E1" -> {0, 1, 0, 0, 0, 0, 0}, "p1" -> {2, 1, 0, 0, 0, 0, 0}, "p7" -> {0, 0, 0, 0, 0, 0, 1}|>;
Mp = <|"E2&E1" -> Qv[2], "p1" -> Qv[1]^2 Qv[2], "p7" -> Qv[7]|>;
Do[Module[{row = cornerRow[nm], vp},
   vp = row["varpi"];
   chk["A0 " <> nm <> ": varpi_p - omega_3 = " <> ToString[predM[nm]] <> " (so M_p = Q^{varpi_p - omega_3} = " <> ToString[InputForm[Mp[nm]]] <> " and kappa_p M_p = e^{<omega_3, X>})",
    vp - fwE[[3]] == predM[nm] && row["varpiMinusOmega3"] == predM[nm] && Expand[Times @@ (QQ^predM[nm]) - Mp[nm]] === 0 && Expand[row["kappaOverKappaC"] Mp[nm] - 1] === 0];
   chk["A0 " <> nm <> ": level L_p = <varpi_p, d> = " <> ToString[vp . ddE] <> " and phase phi_p/pi = Im<varpi_p, xi>/pi = -2 varpi.marks/48 = " <> ToString[InputForm[-2 vp . marksE/48]],
    vp . ddE == row["level"] && -2 vp . marksE/48 == row["phaseOverPi"]]], {nm, myCorners}];
chk["A0: phases phi/pi = -137/24 (E2&E1), -47/8 (p1), -17/3 (p7)", cornerRow["E2&E1"]["phaseOverPi"] == -137/24 && cornerRow["p1"]["phaseOverPi"] == -47/8 && cornerRow["p7"]["phaseOverPi"] == -17/3];
chk["A0: canonical logs of lambda*: -log 4 + i pi (A1: E2&E1, p7), log(4/27) (A2: p1); exp of each is lambda* exactly",
  cornerRow["E2&E1"]["logLamStarCan"] === I Pi - Log[4] && cornerRow["p7"]["logLamStarCan"] === I Pi - Log[4] && FullSimplify[cornerRow["p1"]["logLamStarCan"] - Log[4/27]] === 0 &&
   AllTrue[myCorners, Simplify[Exp[cornerRow[#]["logLamStarCan"]] - cornerRow[#]["lamStar"]] === 0 &]];
(* the path: x_k = <alpha_k, X(t)> = -2 pi i marks_k/48 + dd_k t; Q_k = e^{-x_k}; <c, X> = c . x for c in root coordinates *)
Module[{tt, xk, Qk},
  xk = Table[-2 Pi I marksE[[k]]/48 + ddE[[k]] tt, {k, 7}]; Qk = Exp[-xk];
  chk["A0: along the path Q_k = e^{2 pi i marks_k/48} s^(2 dd_k) (s = e^{-t/2}): Q1 = e^{i pi/12} e^{-t}, Q2 = e^{i pi/8} e^{-t}, Q7 = e^{i pi/12} e^{-5t}, r = e^{-x_3/2} = e^{i pi/12} e^{-t/2}",
   Simplify[Qk - Table[Exp[2 Pi I marksE[[k]]/48] Exp[-ddE[[k]] tt], {k, 7}]] === Table[0, {7}] &&
    Simplify[{Qk[[1]] - Exp[I Pi/12 - tt], Qk[[2]] - Exp[I Pi/8 - tt], Qk[[7]] - Exp[I Pi/12 - 5 tt], Exp[-xk[[3]]/2] - Exp[I Pi/12 - tt/2]}] === {0, 0, 0, 0}];
  chk["A0: <varpi_p, X(t)> = L_p t + i pi phaseOverPi exactly (E2&E1, p1, p7)",
   AllTrue[myCorners, Simplify[cornerRow[#]["varpi"] . xk - (cornerRow[#]["level"] tt + I Pi cornerRow[#]["phaseOverPi"])] === 0 &]]];

section["A1  the E7 Levi form (LR7/a1 data/e7-levi.m, used as given): structure and input consistency"];
chk["A1: the grade-0 parts are (a1, a2, w3, b3, b2, b1, g) = (aS[1], aS[2], W3, bS[3], bS[2], bS[1], gS)", sGrade0 === {aS[1], aS[2], W3, bS[3], bS[2], bS[1], gS}];
Module[{ok = True, okQ3 = True, info = {}},
  Do[Module[{cr = CoefficientRules[RW[[i]], Join[baseSyms, {Ww}, QQ]]},
     If[! (PolynomialQ[RW[[i]], Join[baseSyms, {Ww}, QQ]] && AllTrue[cr[[All, 2]], IntegerQ] && AllTrue[cr[[All, 1]], AllTrue[#, NonNegative] &]), ok = False];
     If[! AllTrue[cr[[All, 1]], #[[7 + 3]] >= 1 &], okQ3 = False];
     AppendTo[info, {i, Length[cr], Max[cr[[All, 1, 7]]], Max[Abs[cr[[All, 2]]]]}]], {i, 7}];
  Print["  {i, #monomials, max power of 1/w3, max |coefficient|}: ", info];
  chk["A1: every R_i (i = 1..7) is a polynomial in (a1, a2, b3, b2, b1, g, 1/w3, Q1..Q7) with non-negative exponents and integer coefficients", ok];
  chk["A1: every monomial of every R_i contains Q3 to a positive power", okQ3];
  chk["A1: numbers of monomials 11, 95, 462, 161, 41, 6, 31 (as LR7/a1 (a))", (Length /@ RW) == {11, 95, 462, 161, 41, 6, 31}]];
chk["A1: sigma_i - 1 (i = 1..7) is a polynomial in Q with non-negative integer exponents, positive integer coefficients and no constant term",
  AllTrue[Range[7], Module[{cr = CoefficientRules[Expand[sigE[[#]] - 1], QQ]}, AllTrue[cr[[All, 2]], IntegerQ[#] && # > 0 &] && FreeQ[cr[[All, 1]], -_Integer] && ! MemberQ[cr[[All, 1]], {0, 0, 0, 0, 0, 0, 0}]] &]];
(* input consistency: s_i + R_i = S_i(Q, w) at random rational points.  Levi variables from w (LR7/a1 notation) *)
leviAt[wv_List, Qs_List] := Module[{e1, e2, e3, f1, f2, f3, f4, g1, g2},
   e1 = wv[[1]]; e2 = Qs[[1]] wv[[2]]/wv[[1]]; e3 = Qs[[1]] Qs[[2]] wv[[3]]/wv[[2]];
   f1 = wv[[6]]; f2 = Qs[[6]] wv[[5]]/wv[[6]]; f3 = Qs[[6]] Qs[[5]] wv[[4]]/wv[[5]]; f4 = Qs[[6]] Qs[[5]] Qs[[4]] wv[[3]]/wv[[4]];
   g1 = wv[[7]]; g2 = Qs[[7]] wv[[3]]/wv[[7]];
   {aS[1] -> e1 + e2 + e3, aS[2] -> (e1 e2 + e1 e3 + e2 e3)/Qs[[1]], W3 -> wv[[3]], bS[1] -> f1 + f2 + f3 + f4,
    bS[2] -> (f1 f2 + f1 f3 + f1 f4 + f2 f3 + f2 f4 + f3 f4)/Qs[[6]], bS[3] -> (f1 f2 f3 + f1 f2 f4 + f1 f3 f4 + f2 f3 f4)/(Qs[[6]]^2 Qs[[5]]), gS -> g1 + g2}];
SofQw[i_, Qs_, wv_] := Total[(Times @@ (Qs^(fwE[[i]] - #))) (Times @@ (wv^(CartE . #))) & /@ orbsE[[i]]];
SeedRandom[71207];
Module[{pts = Table[{RandomInteger[{1, 9}, 7]/RandomInteger[{10, 19}, 7], RandomInteger[{1, 9}, 7]/RandomInteger[{2, 7}, 7]}, {2}], res},
  res = Table[Module[{Qs = pt[[1]], wv = pt[[2]], rl}, rl = leviAt[wv, Qs];
      Table[((sGrade0[[i]] + RR[[i]]) /. rl /. Thread[QQ -> Qs]) - SofQw[i, Qs, wv], {i, 7}]], {pt, pts}];
  chk["A1: s_i + R_i = S_i(Q, w) exactly at 2 random rational points (Q, w), i = 1..7 (the data file is the Levi form of the orbit sums)", Flatten[res] === Table[0, {14}]];
  Module[{Qs = pts[[1, 1]], wv = pts[[1, 2]], rl}, rl = leviAt[wv, Qs];
   ctrl["A1: with one Levi term perturbed (+Q2 Q3^2/w3 in R_3) the identity fails at the first point",
    (((sGrade0[[3]] + RR[[3]] + Qv[2] Qv[3]^2/W3) /. rl /. Thread[QQ -> Qs]) - SofQw[3, Qs, wv]) =!= 0]]];
Module[{rl1 = leviAt[ConstantArray[1, 7], QQ]},
  chk["A1: s_i + R_i at w = 1 equals sigma_i = S_i(Q, 1) as polynomials in Q (i = 1..7)", AllTrue[Range[7], Together[((sGrade0[[#]] + RR[[#]]) /. rl1) - sigE[[#]]] === 0 &]];
  Print["  at w = 1: (a1, a2, b3, b2, b1, g) = ", Together[baseSyms /. rl1]]];
Print["  low terms of sigma_i - 1 (s-order <= 12): ",
  Table[Module[{cr = CoefficientRules[Expand[sigE[[i]] - 1], QQ]}, FromCoefficientRules[Select[cr, #[[1]] . (2 ddE) <= 12 &], QQ]], {i, 7}]];

section["A2  the walls"];
Module[{disc, bm, bp, hser, okT},
  disc = Discriminant[T^3 - T^2 + aa T - bb, T];
  chk["A2: disc_T(T^3 - T^2 + a T - b) = -(27 b^2 + (4 - 18 a) b - a^2 + 4 a^3)", Expand[disc + (27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3)] === 0];
  bm = (9 aa - 2 + 2 (1 - 3 aa)^(3/2))/27; bp = (9 aa - 2 - 2 (1 - 3 aa)^(3/2))/27;
  chk["A2: b_-+(a) = (9a - 2 +- 2 (1 - 3a)^(3/2))/27 are the two roots of 27 b^2 + (4 - 18a) b - a^2 + 4a^3 (in b)",
   Simplify[(27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3) /. bb -> bm] === 0 && Simplify[(27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3) /. bb -> bp] === 0];
  chk["A2: b_+ = -4/27 + 2a/3 - b_-", Simplify[bp - (-4/27 + 2 aa/3 - bm)] === 0];
  ctrl["A2: the other sign of the square root is not O(a^2) (b_+(0) = -4/27 != 0), so b_- is the branch with b(0) = 0", (bp /. aa -> 0) =!= 0];
  hser = Series[4 bm/aa^2, {aa, 0, 30}];
  chk["A2: h(a) := 4 b_-(a)/a^2 = sum_{k>=2} (8/27)|binom(3/2,k)| 3^k a^(k-2): Taylor coefficients to order 30 agree exactly", CoefficientList[Normal[hser], aa] == Table[hCoef[k], {k, 2, 32}]];
  chk["A2: h = 1 + a/2 + (9/16) a^2 + (27/32) a^3 + ...", Table[hCoef[k], {k, 2, 5}] == {1, 1/2, 9/16, 27/32}];
  (* binom(3/2,k) = (3/2)(1/2)(-1/2)...(3/2-k+1)/k!: two positive factors, then k-2 negative ones, so (-1)^k binom(3/2,k) > 0 for k >= 2,
     and 2 (1-3a)^(3/2) = 2 - 9a + sum_{k>=2} 2 |binom(3/2,k)| 3^k a^k for |a| < 1/3 (principal branch). *)
  chk["A2: (-1)^k binom(3/2,k) > 0 for 2 <= k <= 80 (sign pattern of the binomial series; by hand for all k >= 2)", AllTrue[Range[2, 80], (-1)^# Binomial[3/2, #] > 0 &]];
  chk["A2: binom(3/2,k+1)/binom(3/2,k) = (3/2 - k)/(k+1) (symbolic in k), and 0 < (k - 3/2)/(k + 1) < 1 for k >= 2 (since k - 3/2 < k + 1)",
   FullSimplify[FunctionExpand[Binomial[3/2, kk + 1]/Binomial[3/2, kk]] - (3/2 - kk)/(kk + 1)] === 0 &&
    Reduce[kk >= 2 && ! (0 < (kk - 3/2)/(kk + 1) < 1), kk, Reals] === False];
  (* hence |binom(3/2,k)| is decreasing for k >= 2 and, for m >= 1, the tail sum_{k>m} hCoef[k] a^(k-2) is bounded by hCoef[m+1] |a|^(m-1)/(1 - 3|a|) *)
  (* a12-b keeps h to al^(Kh-2) with Kh = Floor[nmax/2] + 2 (nmax = 2 g_b + 2 = 6 at E2&E1 and p1, so Kh = 5) and bounds the tail by
     hCoef[Kh+1] |al|^(Kh-1)/(1 - 3|al|): this needs hCoef[k] <= hCoef[m+1] 3^(k-m-1) for k > m (m = Kh), which holds for every m >= 1 because
     hCoef[k]/3^k = (8/27)|binom(3/2,k)| decreases for k >= 2 (the ratio check above); checked exactly for m = 1..10, k <= 80 *)
  chk["A2: tail constants hCoef[4] = 9/16, hCoef[5] = 27/32, hCoef[6] = 189/128; hCoef[k] <= hCoef[m+1] 3^(k-m-1) for k > m, m = 1..10 (k <= 80)",
   hCoef[4] == 9/16 && hCoef[5] == 27/32 && hCoef[6] == 189/128 &&
    AllTrue[Flatten[Table[{m, k}, {m, 1, 10}, {k, m + 1, 80}], 1], hCoef[#[[2]]] <= hCoef[#[[1]] + 1] 3^(#[[2]] - #[[1]] - 1) &]];
  (* run1 used x^3/(1 - 3x) here, which is negative at x = -1/10: a bug in the sanity formula (the bound is |x|^3/(1 - 3|x|)), fixed in run2 *)
  okT = Table[Module[{x = a0, h = 4 (9 a0 - 2 + 2 (1 - 3 a0)^(3/2))/(27 a0^2)}, N[Abs[h - 1 - x/2 - (9/16) x^2], 40] <= N[(27/32) Abs[x]^3/(1 - 3 Abs[x]), 40]], {a0, {1/100, 1/10, 3/10, -1/10}}];
  chk["A2: numerical sanity of the tail bound |h - 1 - a/2 - (9/16)a^2| <= (27/32)|a|^3/(1 - 3|a|) at a = 1/100, 1/10, 3/10, -1/10 (sampled, not a proof)", And @@ okT];
  chk["A2: the double root at b = b_-(a) is O(a) and at b = b_+(a) is 2/3 + O(a) (a = 1/1000; illustration of which pair collides: e2 = e3 at E2&E1, e1 = e2 at p1)",
   Module[{rtm = T /. Solve[T^3 - T^2 + (1/1000) T - (bm /. aa -> 1/1000) == 0, T], rtp = T /. Solve[T^3 - T^2 + (1/1000) T - (bp /. aa -> 1/1000) == 0, T]},
    Count[N[rtm, 30], x_ /; Abs[x] < 1/100] == 2 && Count[N[rtp, 30], x_ /; Abs[x - 2/3] < 1/100] == 2]];
  chk["A2: the quadratic arm: disc_mu(mu^2 - g mu + Q7 w3) = g^2 - 4 Q7 w3, so w3 = g^2/(4 Q7) is the double root g1 = g2 = g/2",
   Expand[Discriminant[mu^2 - gS mu + Qv[7] W3, mu] - (gS^2 - 4 Qv[7] W3)] === 0 && Expand[(mu^2 - gS mu + Qv[7] W3) /. W3 -> gS^2/(4 Qv[7])] === Expand[(mu - gS/2)^2]];
  (* the cubic arm polynomial in v = mu/a1 (LR7/a1 (b), (d)): mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 = a1^3 (v^3 - v^2 + al v - be) *)
  chk["A2: mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 = a1^3 (v^3 - v^2 + al v - be) at mu = a1 v, al = Q1 a2/a1^2, be = Q1^2 Q2 w3/a1^3",
   Together[(mu^3 - aS[1] mu^2 + Qv[1] aS[2] mu - Qv[1]^2 Qv[2] W3 /. mu -> aS[1] vv0) - aS[1]^3 (vv0^3 - vv0^2 + (Qv[1] aS[2]/aS[1]^2) vv0 - Qv[1]^2 Qv[2] W3/aS[1]^3)] === 0];
  chk["A2: the wall maps: 1/w3 = 4 Q2 a1/(a2^2 h(al)) gives be = b_-(al) = al^2 h/4 (E2&E1); 1/w3 = Q1^2 Q2/(a1^3 b_+) gives be = b_+ (p1); 1/w3 = 4 Q7/g^2 gives g^2 = 4 Q7 w3 (p7)",
   Module[{al = Qv[1] aS[2]/aS[1]^2},
    Together[(Qv[1]^2 Qv[2] W3/aS[1]^3 /. W3 -> aS[2]^2 hh/(4 Qv[2] aS[1])) - al^2 hh/4] === 0 &&
     Together[(Qv[1]^2 Qv[2] W3/aS[1]^3 /. W3 -> aS[1]^3 bpp/(Qv[1]^2 Qv[2])) - bpp] === 0 && Together[(gS^2 - 4 Qv[7] W3) /. W3 -> gS^2/(4 Qv[7])] === 0]]];

section["A3  the corner identities den (rho - 1) = num"];
(* generic symbols: A1, A2, G (base values at the wall point), sig3 (sigma_3), R3s (R_3 at the wall point), hh (h(al)) *)
cE = cornerRow["E2&E1"]["c"]; cP1 = cornerRow["p1"]["c"]; cP7 = cornerRow["p7"]["c"];
numE[c_] := A1^2 A2^2 hh - A1^3 (4 Qv[2] sig3 - 4 Qv[2] R3s + 1 + c);
numP1[c_] := (27/4) A1 Qv[1]^2 Qv[2] sig3 + A1^4 - (9/2) Qv[1] A2 A1^2 + (27/16) Qv[1]^2 A2^2 hh - (27/4) A1 Qv[1]^2 Qv[2] R3s - A1 (1 + c);
numP7[c_] := G^2 - 4 Qv[7] sig3 + 4 Qv[7] R3s - (1 + c);
rhoOf[M_, lamS_, c_, Wv_] := M (sig3 - 1/Wv - R3s)/(lamS (1 + c));
Module[{al = Qv[1] A2/A1^2, WE, WP1, WP7, bpl},
  WE = 4 Qv[2] A1/(A2^2 hh);                        (* E2&E1: w3 = a1^3 b_-(al)/(Q1^2 Q2), b_- = al^2 h/4 *)
  bpl = -4/27 + 2 al/3 - al^2 hh/4;                 (* b_+ in terms of h (A2) *)
  WP1 = Qv[1]^2 Qv[2]/(A1^3 bpl);                   (* p1: w3 = a1^3 b_+(al)/(Q1^2 Q2) *)
  WP7 = 4 Qv[7]/G^2;                                (* p7: w3 = g^2/(4 Q7) *)
  chk["A3 E2&E1: (rho - 1) A1^3 (1 + c) = A1^2 A2^2 h(al) - A1^3 (4 Q2 sigma_3 - 4 Q2 R_3 + 1 + c), rho = Q2 lambda_C/(-(1/4)(1 + c)), c = -Q1/2 - 2 Q2",
   Together[(rhoOf[Qv[2], -1/4, cE, WE] - 1) A1^3 (1 + cE) - numE[cE]] === 0];
  chk["A3 p1: (rho - 1) A1 (1 + c) = (27/4) A1 Q1^2 Q2 sigma_3 + A1^4 - (9/2) Q1 A2 A1^2 + (27/16) Q1^2 A2^2 h - (27/4) A1 Q1^2 Q2 R_3 - A1 (1 + c), rho = Q1^2 Q2 lambda_C/((4/27)(1 + c)), c = -3 Q1/2",
   Together[(rhoOf[Qv[1]^2 Qv[2], 4/27, cP1, WP1] - 1) A1 (1 + cP1) - numP1[cP1]] === 0];
  chk["A3 p7: (rho - 1)(1 - 2 Q7) = G^2 - 4 Q7 sigma_3 + 4 Q7 R_3 - (1 - 2 Q7), rho = Q7 lambda_C/(-(1/4)(1 + c)), c = -2 Q7",
   Together[(rhoOf[Qv[7], -1/4, cP7, WP7] - 1) (1 + cP7) - numP7[cP7]] === 0 && Expand[1 + cP7 - (1 - 2 Qv[7])] === 0];
  (* the identities hold for a symbolic c as well (the cancellation that certifies c is the exact low-order part in a12-b.wls) *)
  chk["A3: the three identities hold with c a free symbol (c enters only through den and the constant)",
   Together[(rhoOf[Qv[2], -1/4, cc, WE] - 1) A1^3 (1 + cc) - numE[cc]] === 0 && Together[(rhoOf[Qv[1]^2 Qv[2], 4/27, cc, WP1] - 1) A1 (1 + cc) - numP1[cc]] === 0 &&
    Together[(rhoOf[Qv[7], -1/4, cc, WP7] - 1) (1 + cc) - numP7[cc]] === 0];
  ctrl["A3 E2&E1: with lambda* = +1/4 (wrong sign) the identity fails", Together[(rhoOf[Qv[2], 1/4, cE, WE] - 1) A1^3 (1 + cE) - numE[cE]] =!= 0];
  ctrl["A3 p1: with M_p = Q1 Q2 (wrong scale) the identity fails", Together[(rhoOf[Qv[1] Qv[2], 4/27, cP1, WP1] - 1) A1 (1 + cP1) - numP1[cP1]] =!= 0];
  ctrl["A3 p7: with the A3 value lambda* = -27/256 the identity fails", Together[(rhoOf[Qv[7], -27/256, cP7, WP7] - 1) (1 + cP7) - numP7[cP7]] =!= 0];
  ctrl["A3 p1: with the wrong branch b_- = al^2 h/4 in place of b_+ the identity fails",
   Together[(rhoOf[Qv[1]^2 Qv[2], 4/27, cP1, Qv[1]^2 Qv[2]/(A1^3 al^2 hh/4)] - 1) A1 (1 + cP1) - numP1[cP1]] =!= 0]];
(* the scale: u_b = kappa_p lambda_p with lambda_p = M_p lambda_C (LR7/a1 (e)); kappa_p M_p = e^{<varpi_p, X>} e^{-<varpi_p - omega_3, X>} = e^{<omega_3, X>}, and
   Lambda = e^{<omega_3, X>} lambda_C.  So rho_b = u_b/(kappa_p lambda*_p (1 + c_p)) = M_p lambda_C/(lambda*_p (1 + c_p)). *)
chk["A3: Q^m = e^{-<m, X>} for m in the root lattice (definition Q_k = e^{-x_k}), so kappa_p M_p = e^{<omega_3, X>} (by hand; checked symbolically for the three M_p)",
  AllTrue[myCorners, Simplify[Exp[cornerRow[#]["varpi"] . Array[xx, 7]] (Times @@ (Exp[-Array[xx, 7]]^predM[#])) - Exp[fwE[[3]] . Array[xx, 7]]] === 0 &]];

summaryExit[];
