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
(* d3asm-b.wls [t ...] -- agent d3-asm (workflow 4): NUMERICAL CROSS-CHART SANITY (not part of any proof).
   Purpose: check that the chart agents use ONE convention (lambda = Lambda/kappa_p = M_p lambda_C with M_p from the corner table, the
   upper node root, base data in the polydisc 1/100), by evaluating ALL their majorants at the SAME fibre points.
   At t = 8, 12 (or the t given as arguments) and levels L from 102.2 to 126, phases of lambda_C, the upper-sheet fibre point over
   lambda_C = e^{(L - 102) t + i phi} is computed by iterating the exact base system and node equation (Levi form of LR7/a1), the arm roots by
   NSolve, and then, from the ROOTS ONLY (independently of every chart formula), the exact parameter of every corner:
     E2&E1  -e2 e3/(e2 + e3)^2 (e1 the largest cubic root);   p1  -v1 v2 v3, v_i = (e_i/a1 - c)/s, s = sqrt(1 - 3 Q1 a2/a1^2), c = (1 - s)/3;
     p7     -g1 g2/(g1 + g2)^2;                                 E4&E5  -f3 f4/(f3 + f4)^2 (f3, f4 the two smallest quartic roots);
     E5&E6  (c'^2 (1 - 2c') - be')/s'^3 for the cubic y^3 - y^2 + al' y - be' of the three small roots y_i = v_i/(1 - vB), v = f/b1;
     p6     -(27/64) I^3/J^2 (the Moebius invariant of the quartic arm);
   and theta_p = Log(lamEx_p/lambda_p).  On the pointwise range of each chart the check is |theta_p| <= Theta_p(|lambda_p|, delta) with the
   majorant AS STORED in the agent's data file; at the node, |Delta_C| <= DeltaBar(|w3|) and |L - L0| <= LBar(|w3|) at the same fibre points.
   The fibre points are verified against the RAW orbit sums (independent of the Levi form).  Diagnostics in the quartic gap 113.5 .. 114.1:
   theta of E5&E6 and of p6, |3 al'| |iota|, and the density of the true small roots of the quartic arm against the slope 1/3.
   Controls: wrong normalisations (E2&E1 with the scale of E4&E5; E5&E6 with Q4 Q5; p6 with the scale of E5&E6) must violate the
   bounds; the node's L with L0 -> 0 must violate LBar somewhere. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
e7d4 = StringReplace[ParentDirectory[myDir], "\\" -> "/"] <> "/";
Global`pkgGet[myDir <> "d3asm-lib.wl"];
tArgs = If[Length[$ScriptCommandLine] >= 2, ToExpression /@ Rest[$ScriptCommandLine], {8, 12}];
Print["d3asm-b.wls  ", DateString[], "   t = ", tArgs, "   (numerical cross-chart sanity; not part of the proof)"];
prec = 200;
loadLevi[];
cornersE7 = Global`pkgGet[lr7Dir <> "/a1/e7-corners.m"]["corners"];
files = <|"C" -> "d3-node/data/local-C.m", "E2E1" -> "d3-a12/data/local-E2E1.m", "p1" -> "d3-a12/data/local-p1.m", "p7" -> "d3-a12/data/local-p7.m",
   "p6" -> "d3-a3/data/local-p6.m", "E4E5" -> "d3-quart/data/local-E4E5.m", "E5E6" -> "d3-quart/data/local-E5E6.m"|>;
dat = Association[KeyValueMap[#1 -> Global`pkgGet[e7d4 <> #2] &, files]];
Do[Print["  ", StringPadRight[k, 5], " ", files[k], "   sha256 ", sha[e7d4 <> files[k]]], {k, Keys[files]}];

(* ---------- the majorants as stored by the agents (numerical evaluation) ---------- *)
headRules = {inv1m[x_] :> 1/(1 - x), nlog1m[x_] :> -Log[1 - x], phiF[x_] :> x/(1 - x), invSqrt1m[x_] :> 1/Sqrt[1 - x],
   opsInv[x_] :> 1/(1 + Sqrt[1 - x]), sqrtU[x_] :> Sqrt[x], cbrtU[x_] :> CubeRoot[x], expF[x_] :> Exp[x], maxF[x__] :> Max[x], minF[x__] :> Min[x]};
dagVal[dag_, dlv_, yyv_] := Module[{tab = <||>, f},
   f[n_] := If[KeyExistsQ[tab, n], tab[n],
      tab[n] = N[((dag["nodes"][n] /. nd[m_] :> f[m]) /. {dl -> dlv, yy -> yyv}) //. headRules, 60]];
   f[First[dag["top"]]]];
ThetaOf = <|
   "E2E1" -> Function[{yv, dv}, N[dat["E2E1"]["Theta"][yv, dv], 60]],
   "p1" -> Function[{yv, dv}, N[dat["p1"]["Theta"][yv, dv], 60]],
   "p7" -> Function[{yv, dv}, N[dat["p7"]["Theta"][yv, dv], 60]],
   "p6" -> Function[{yv, dv}, N[dat["p6"]["Theta"][yv, dv], 60]],
   "E4E5X" -> Function[{yv, dv}, dagVal[dat["E4E5"]["Theta"], dv, yv]],
   "E4E5S" -> Function[{yv, dv}, dagVal[dat["E4E5"]["ThetaS"], dv, yv]],
   "E5E6" -> Function[{yv, dv}, dagVal[dat["E5E6"]["Theta"], dv, yv]]|>;
(* pointwise (widened) ranges in offsets from the corner level, and the corner of each check *)
rangePt = <|"E2E1" -> dat["E2E1"]["rangeWidened"], "p1" -> dat["p1"]["rangeWidened"], "p7" -> dat["p7"]["rangeWidened"],
   "p6" -> dat["p6"]["range"]["pointwise"], "E4E5X" -> dat["E4E5"]["rangeWidened"], "E4E5S" -> dat["E4E5"]["rangeSWidened"],
   "E5E6" -> dat["E5E6"]["rangeWidened"]|>;
cornerOf = <|"E2E1" -> "E2&E1", "p1" -> "p1", "p7" -> "p7", "p6" -> "p6", "E4E5X" -> "E4&E5", "E4E5S" -> "E4&E5", "E5E6" -> "E5&E6"|>;
chartKeys = Keys[rangePt];
inRange[k_, off_] := rangePt[k][[1]] <= off && (rangePt[k][[2]] === Infinity || off <= rangePt[k][[2]]);

(* ---------- the exact fibre (upper sheet) ---------- *)
setT[t_] := (tt = t;
   Qn = Table[N[Exp[2 Pi I marksE[[k]]/48 - ddE[[k]] t], prec + 40], {k, 7}];
   sigN = sigE /. Qv[k_] :> Qn[[k]];
   RtN = Expand[RW /. Qv[k_] :> Qn[[k]]];
   MpN = Association[(# -> N[(1/cornersE7[#]["kappaOverKappaC"]) /. Qv[k_] :> Qn[[k]], prec]) & /@ {"E2&E1", "p1", "p7", "E4&E5", "E5&E6", "p6"}];);
fibre[lC_] := Module[{u = ConstantArray[N[1, prec + 40], 6], w3, un, w3n, rr, it = 0, err = 1},
   w3 = -lC;
   While[err > 10^-(prec - 10) && it < 400,
    rr = RtN /. Thread[baseSyms -> u] /. Ww -> 1/w3;
    un = sigN[[eqIdx]] - rr[[eqIdx]];
    w3n = sigN[[3]] - lC - (RtN[[3]] /. Thread[baseSyms -> un] /. Ww -> 1/w3);
    err = Max[Abs[un - u], Abs[w3n - w3]/Max[1, Abs[w3]]]; u = un; w3 = w3n; it++];
   <|"u" -> u, "w3" -> w3, "lC" -> lC, "it" -> it, "err" -> err|>];
rootsOf[poly_, x_] := x /. NSolve[poly == 0, x, WorkingPrecision -> prec];
armRoots[fb_] := Module[{a1, a2, b3, b2, b1, g, w3 = fb["w3"]},
   {a1, a2, b3, b2, b1, g} = fb["u"];
   <|"e" -> SortBy[rootsOf[mu^3 - a1 mu^2 + Qn[[1]] a2 mu - Qn[[1]]^2 Qn[[2]] w3, mu], -Abs[#] &],
     "f" -> SortBy[rootsOf[mu^4 - b1 mu^3 + Qn[[6]] b2 mu^2 - Qn[[6]]^2 Qn[[5]] b3 mu + Qn[[6]]^3 Qn[[5]]^2 Qn[[4]] w3, mu], -Abs[#] &],
     "g" -> SortBy[rootsOf[mu^2 - g mu + Qn[[7]] w3, mu], -Abs[#] &]|>];
(* the exact parameters from the roots *)
lamExAll[fb_, rt_] := Module[{e = rt["e"], f = rt["f"], gg = rt["g"], a1 = fb["u"][[1]], a2 = fb["u"][[2]], b1 = fb["u"][[5]], al, sA, cA, vv,
    v, vB, ys, alp, bep, sp, cp, aa, bb, cc, dd, ee, II, JJ},
   al = Qn[[1]] a2/a1^2; sA = Sqrt[1 - 3 al]; cA = (1 - sA)/3; vv = (e/a1 - cA)/sA;
   v = f/b1; vB = v[[1]]; ys = Rest[v]/Total[Rest[v]];          (* 1 - vB = v2 + v3 + v4 (Vieta: the v_i sum to 1) *)
   alp = ys[[1]] ys[[2]] + ys[[1]] ys[[3]] + ys[[2]] ys[[3]]; bep = Times @@ ys; sp = Sqrt[1 - 3 alp]; cp = (1 - sp)/3;
   {aa, bb, cc, dd, ee} = {1, -1, Qn[[6]] fb["u"][[4]]/b1^2, -Qn[[6]]^2 Qn[[5]] fb["u"][[3]]/b1^3, Qn[[6]]^3 Qn[[5]]^2 Qn[[4]] fb["w3"]/b1^4};
   II = 12 aa ee - 3 bb dd + cc^2; JJ = 72 aa cc ee + 9 bb cc dd - 27 aa dd^2 - 27 ee bb^2 - 2 cc^3;
   <|"E2&E1" -> -e[[2]] e[[3]]/(e[[2]] + e[[3]])^2, "p1" -> -Times @@ vv, "p7" -> -gg[[1]] gg[[2]]/(gg[[1]] + gg[[2]])^2,
     "E4&E5" -> -f[[3]] f[[4]]/(f[[3]] + f[[4]])^2, "E5&E6" -> (cp^2 (1 - 2 cp) - bep)/sp^3, "p6" -> -(27/64) II^3/JJ^2,
     "alp" -> alp, "iota" -> (cc^2 - 3 (-dd))/(12 ee), "vsum" -> Total[v]|>];
(* the node chart quantities at the fibre point *)
nodeQ[fb_, rt_] := Module[{e = rt["e"], f = rt["f"], gg = rt["g"], w3 = fb["w3"], dC, LL0, LLz},
   dC = fb["lC"] - (1 - w3) (1 - Qn[[3]]/w3);
   LL0 = Log[(e[[1]] e[[2]]/Qn[[1]]) (f[[1]] f[[2]] f[[3]]/(Qn[[6]]^2 Qn[[5]])) gg[[1]]/(sigN[[2]] sigN[[4]] sigN[[7]])];
   LLz = Log[(e[[1]] e[[2]]/Qn[[1]]) (f[[1]] f[[2]] f[[3]]/(Qn[[6]]^2 Qn[[5]])) gg[[1]]];
   <|"absW3" -> Abs[w3], "DeltaC" -> Abs[dC], "LminusL0" -> Abs[LL0], "Lwrong" -> Abs[LLz]|>];
(* raw orbit sums (independent of the Levi form): relative defect *)
orbitDefect[fb_, rt_] := Module[{e = rt["e"], f = rt["f"], gg = rt["g"], w, terms},
   w = {e[[1]], e[[1]] e[[2]]/Qn[[1]], fb["w3"], f[[1]] f[[2]] f[[3]]/(Qn[[6]]^2 Qn[[5]]), f[[1]] f[[2]]/Qn[[6]], f[[1]], gg[[1]]};
   Max[Table[terms = ((Times @@ (Qn^(fwE[[i]] - #))) (Times @@ (w^(CartE . #)))) & /@ orbsE[[i]];
     Abs[Total[terms] - If[i == 3, sigN[[3]] - fb["lC"], sigN[[i]]]]/Total[Abs[terms]], {i, 7}]]];

(* ---------- samples ---------- *)
levels = {102 + 1/5, 102 + 3/10, 102 + 9/20, 102 + 3/5, 103, 103 + 2/5, 103 + 7/10, 104, 104 + 1/2, 105, 105 + 1/2, 106, 106 + 1/2, 106 + 9/10,
   107 + 1/2, 108 + 1/2, 110, 111 + 1/2, 113, 113 + 1/2, 113 + 3/4, 113 + 9/10, 114, 114 + 1/10, 114 + 1/2, 116, 120, 122, 126};
phis = {2/5, 21/10, -13/10};
orbitLevels = {102 + 1/5, 103 + 2/5, 106, 110, 114, 122};
rows = {};
section["samples: fibre points and all charts at the same points"];
Do[setT[t0];
  Do[Module[{lC, fb, rt, lex, row = <||>, nq},
     lC = N[Exp[(L - 102) t0 + I ph], prec + 40];
     fb = fibre[lC]; rt = armRoots[fb]; lex = lamExAll[fb, rt];
     row["t"] = t0; row["L"] = L; row["ph"] = ph; row["err"] = fb["err"]; row["it"] = fb["it"]; row["vsum"] = Abs[lex["vsum"] - 1];
     Do[Module[{cn = cornerOf[k], off = L - cornersE7[cornerOf[k]]["level"], lam, th, bd},
        lam = MpN[cn] lC; th = Log[lex[cn]/lam];
        row["theta_" <> k] = Abs[th];
        If[inRange[k, off], bd = ThetaOf[k][Abs[lam], N[Exp[-t0], 60]]; row["ratio_" <> k] = Abs[th]/bd]], {k, chartKeys}];
     (* wrong normalisations (controls) *)
     row["wrongE2E1"] = Abs[Log[lex["E2&E1"]/(MpN["E4&E5"] lC)]];
     row["wrongE5E6"] = Abs[Log[lex["E5&E6"]/(Qn[[4]] Qn[[5]] lC)]];
     row["wrongp6"] = Abs[Log[lex["p6"]/(MpN["E5&E6"] lC)]];
     row["al'iota"] = Abs[3 lex["alp"] lex["iota"]];
     If[L - 102 <= dat["C"]["range"]["offsetMax"],
      nq = nodeQ[fb, rt];
      row["nodeW3"] = nq["absW3"];
      row["ratio_DeltaC"] = nq["DeltaC"]/N[dat["C"]["Theta"]["DeltaBar"] /. {ep -> Exp[-t0/2], zz -> nq["absW3"]}, 60];
      row["ratio_LBar"] = nq["LminusL0"]/N[dat["C"]["Theta"]["LBar"] /. {ep -> Exp[-t0/2], zz -> nq["absW3"]}, 60];
      row["ratio_Lwrong"] = nq["Lwrong"]/N[dat["C"]["Theta"]["LBar"] /. {ep -> Exp[-t0/2], zz -> nq["absW3"]}, 60]];
     If[t0 == First[tArgs] && ph == First[phis] && MemberQ[orbitLevels, L], row["orbitDefect"] = orbitDefect[fb, rt]];
     AppendTo[rows, row]],
   {L, levels}, {ph, phis}];
  Print["  t = ", t0, ": ", Count[rows, r_ /; r["t"] == t0], " fibre points;  max iteration error ", ScientificForm[N[Max[Select[rows, #["t"] == t0 &][[All, "err"]]], 3]],
   ", max iterations ", Max[Select[rows, #["t"] == t0 &][[All, "it"]]]],
  {t0, tArgs}];
chk["the base/node iteration converged at every sample (error < 1e-180)", Max[rows[[All, "err"]]] < 10^-180];
chk["Vieta: the normalised quartic roots v = f/b1 sum to 1 at every sample (to 1e-150)", Max[rows[[All, "vsum"]]] < 10^-150];
od = Select[rows, KeyExistsQ[#, "orbitDefect"] &][[All, "orbitDefect"]];
Print["  raw orbit-sum defects (t = ", First[tArgs], ", phase ", First[phis], ", levels ", N[orbitLevels, 5], "): max ", ScientificForm[N[Max[od], 3]]];
chk["the fibre points satisfy the RAW orbit-sum equations S_i(Q, w) = sigma_i (i != 3), S_3 = sigma_3 - lambda_C (independent of the Levi form) to 1e-150", Max[od] < 10^-150];

section["every chart's majorant at the common fibre points (pointwise ranges)"];
Do[Module[{rs = Select[rows, KeyExistsQ[#, "ratio_" <> k] &][[All, "ratio_" <> k]], lv},
   lv = Union[Select[rows, KeyExistsQ[#, "ratio_" <> k] &][[All, "L"]]];
   Print["  ", StringPadRight[k, 6], ": ", Length[rs], " samples at levels ", N[Min[lv], 6], " .. ", N[Max[lv], 6], ";  max |theta|/Theta = ", N[Max[rs], 5]];
   chk[k <> ": |theta| <= Theta (the stored majorant) at every common sample in its pointwise range", Length[rs] > 0 && Max[rs] <= 1];
   chk[k <> ": non-vacuity: max |theta|/Theta >= 1/10", Length[rs] > 0 && Max[rs] >= 1/10]], {k, chartKeys}];
Module[{rD = Select[rows, KeyExistsQ[#, "ratio_DeltaC"] &], lv},
  lv = Union[rD[[All, "L"]]];
  Print["  node  : ", Length[rD], " samples at levels ", N[lv, 6], ";  |w3| from ", N[Min[rD[[All, "nodeW3"]]], 4], " to ", N[Max[rD[[All, "nodeW3"]]], 4],
   ";  max |Delta_C|/DeltaBar = ", N[Max[rD[[All, "ratio_DeltaC"]]], 5], ", max |L - L0|/LBar = ", N[Max[rD[[All, "ratio_LBar"]]], 5]];
  chk["node chart: |Delta_C| <= DeltaBar(|w3|) and |L - L0| <= LBar(|w3|) at the upper-root fibre points of the corner charts (levels <= 102 + 31/48)",
   Length[rD] > 0 && Max[rD[[All, "ratio_DeltaC"]]] <= 1 && Max[rD[[All, "ratio_LBar"]]] <= 1];
  chk["node chart: non-vacuity (max ratios >= 1/10)", Max[rD[[All, "ratio_DeltaC"]]] >= 1/10 && Max[rD[[All, "ratio_LBar"]]] >= 1/10];
  ctrl["node chart: L with L0 -> 0 violates LBar at " <> ToString[Count[rD[[All, "ratio_Lwrong"]], x_ /; x > 1]] <> " of " <> ToString[Length[rD]] <> " samples",
   Count[rD[[All, "ratio_Lwrong"]], x_ /; x > 1] >= 1]];
(* controls: wrong normalisations give theta of order t, far above the majorants (which are <= 1/3 resp. < 7) *)
Module[{inE21 = Select[rows, KeyExistsQ[#, "ratio_E2E1"] &], inE56 = Select[rows, KeyExistsQ[#, "ratio_E5E6"] &], inP6 = Select[rows, KeyExistsQ[#, "ratio_p6"] &]},
  ctrl["E2&E1 normalised with the scale of E4&E5 (Q4 instead of Q2): |theta| > 1/3 at every sample of its range (min " <> ToString[N[Min[inE21[[All, "wrongE2E1"]]], 4]] <> ")",
   Min[inE21[[All, "wrongE2E1"]]] > 1/3];
  ctrl["E5&E6 normalised with Q4 Q5 instead of Q4 Q5^2: |theta| > 7 at every sample of its range (min " <> ToString[N[Min[inE56[[All, "wrongE5E6"]]], 4]] <> ")",
   Min[inE56[[All, "wrongE5E6"]]] > 7];
  ctrl["p6 normalised with the scale of E5&E6 (Q6^3 missing): |theta| > 1 at every sample of its range (min " <> ToString[N[Min[inP6[[All, "wrongp6"]]], 4]] <> ")",
   Min[inP6[[All, "wrongp6"]]] > 1]];

section["diagnostics in the quartic gap (levels 113.5 .. 114.1; NOT a proof)"];
gapRows = Select[rows, 113 + 1/2 <= #["L"] <= 114 + 1/10 &];
Do[Print["  t = ", r["t"], "  L = ", N[r["L"], 6], "  phi = ", N[r["ph"], 3], ":  |theta_E5E6| = ", N[r["theta_E5E6"], 4], ",  |theta_p6| = ", N[r["theta_p6"], 4],
   ",  |3 al'| |iota| = ", N[r["al'iota"], 6]], {r, gapRows}];
chk["(sanity) |3 al'| |iota| = 1/4 up to 1% at every gap sample (the reciprocal defects of the A2 and A3 charts)",
  AllTrue[gapRows[[All, "al'iota"]], Abs[# - 1/4] < 1/400 &]];
chk["(sanity) at level 114 BOTH charts have theta of order 1 at every sample: |theta_E5E6| > 1 and |theta_p6| > 1/5 (d3-a3 certified >= 0.2386)",
  Length[Select[gapRows, #["L"] == 114 &]] > 0 && AllTrue[Select[gapRows, #["L"] == 114 &], #["theta_E5E6"] > 1 && #["theta_p6"] > 1/5 &]];
(* the TRUE quartic arm at the gap: densities of the roots in log lambda by central differences (step 1e-30), against the tropical slopes *)
dens = {};
Do[setT[t0];
  Do[Module[{lC = N[Exp[(L - 102) t0 + I 2/5], prec + 40], hh = N[10^-30, prec + 40], fp, fm, rp, rm, dd},
     fp = armRoots[fibre[lC Exp[hh]]]["f"]; fm = armRoots[fibre[lC Exp[-hh]]]["f"];
     dd = Table[Log[fp[[i]]/First[MinimalBy[fm, Abs[# - fp[[i]]] &]]]/(2 hh), {i, 4}];
     AppendTo[dens, {t0, L, Abs[dd[[1]]], Max[Abs[Rest[dd] - 1/3]], N[Exp[-(L - 110) t0/3] + Exp[-(122 - L) t0/3], 10]}]],
   {L, {113 + 1/2, 114, 114 + 1/2}}], {t0, tArgs}];
Do[Print["  t = ", d[[1]], "  L = ", N[d[[2]], 5], ":  |dlog f1/dlog lambda| = ", ScientificForm[N[d[[3]], 3]], ",  max_i |dlog f_i/dlog lambda - 1/3| (small roots) = ",
   ScientificForm[N[d[[4]], 3]], "   vs e^{-(L-110)t/3} + e^{-(122-L)t/3} = ", ScientificForm[N[d[[5]], 3]]], {d, dens}];
chk["(sanity) in the gap the TRUE quartic arm is in its tail regime: the small roots have density 1/3 up to 2 (e^{-(L-110)t/3} + e^{-(122-L)t/3}), the big root density below e^{-2t}",
  AllTrue[dens, #[[4]] <= 2 #[[5]] && #[[3]] <= Exp[-2 #[[1]]] &]];
summaryExit[];
