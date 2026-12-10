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
(* b-chart.wls -- agent b (E7 large radius, stage B), 6 Oct 2026.  The IDENTIFICATIONS of the canonical chart between consecutive corners of one arm.
   Statement (hand proof in REPORT.txt, section 2): in the annulus between two consecutive corner levels of an arm, the top labels of the lower corner and the
   bottom labels of the upper corner are the same roots:
     (I1) arm {2,1}, 103 < L < 105: the top label v+ (v-) of E2&E1 is the bottom label v2 (v3) of p1    [e^{ell_p1/2} = Q1 e^{ell_E2E1/2}];
     (I2) arm {4,5,6}, 104 < L < 110: the top label v+ (v-) of E4&E5 is the bottom label v2 (v3) of E5&E6 [e^{ell_E5E6/2} = Q5 e^{ell_E4E5/2}];
     (I3) arm {4,5,6}, 110 < L < 122: the top label t_k of E5&E6 is the bottom label v_{k+2} of p6       [e^{ell_p6/3} = Q6 e^{ell_E5E6/3}],
   because the normalisations of the two descriptions agree to leading order with a POSITIVE ratio: e2 + e3 ~ Q1 a2/a1 (I1), f3 + f4 ~ Q6 Q5 b3/b2 (I2),
   1 - vB = (f2 + f3 + f4)/b1 ~ Q6 b2/b1^2 (I3).  Here we check this numerically on the arm polynomials (coefficients: the orbit sums sigma_i = S_i(Q, 1)
   for the normalised symmetric functions, w3 = sigma_3 - lambda_C; the Levi corrections R_i are dropped: they change the coefficients by relative O(Q3)
   and cannot move a root by a cube or square root of unity) along the path at t = 10 and 15, at levels strictly between the two corners and 12 phases:
   (the levels: where both asymptotic forms hold -- I1 103.25..103.75, I2 105..106, I3 112..116; above the midpoint of two corners the lower
   corner's top-label form loses its normalisation, the labels there being defined by continuity in the annulus)
   at every point the root of the lower corner's top-label asymptotics and the root of the upper corner's bottom-label asymptotics are the SAME root (each
   within relative distance 1/4 of its asymptotic value, every other root farther than 1/2).  Control: the identification shifted by one label fails.
   This is a numerical confirmation of a hand argument, not a proof. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 1}]] <> "e" <> ToString[ex]]]];
proj = Global`pkgVProj;
Print["b-chart.wls  ", DateString[], "  ", $Version];
gd = Global`pkgGet[proj <> "/scripts/data/e7/e7-group-data.m"]; Cm = "Cart" /. gd; marks = "marks" /. gd;
orbs = "orbits" /. Global`pkgGet[proj <> "/scripts/data/e7/e7-orbits.m"];
fw = Inverse[Cm]; dd = {1, 1, 1, 2, 3, 4, 5};
chk["orbit data: the seven W-orbits of the fundamental weights have sizes 126, 2016, 10080, 4032, 756, 56, 576", Length /@ orbs === {126, 2016, 10080, 4032, 756, 56, 576}];
prec = 260;
envAt[t_] := Module[{x = N[-2 Pi I marks/48 + t dd, prec], Q, sig},
   Q = Exp[-x]; sig = Table[Total[(Times @@ (Q^(fw[[i]] - #))) & /@ orbs[[i]]], {i, 7}];
   <|"x" -> x, "Q" -> Q, "sig" -> sig|>];
varpi = <|"C" -> fw[[3]], "E2&E1" -> fw[[3]] + UnitVector[7, 2], "p1" -> fw[[3]] + 2 UnitVector[7, 1] + UnitVector[7, 2], "E4&E5" -> fw[[3]] + UnitVector[7, 4],
   "E5&E6" -> fw[[3]] + UnitVector[7, 4] + 2 UnitVector[7, 5], "p6" -> fw[[3]] + UnitVector[7, 4] + 2 UnitVector[7, 5] + 3 UnitVector[7, 6]|>;
chk["the scale weights: levels <varpi, d> = 102, 103, 105, 104, 110, 122 for C, E2&E1, p1, E4&E5, E5&E6, p6",
  (varpi[#] . dd & /@ {"C", "E2&E1", "p1", "E4&E5", "E5&E6", "p6"}) === {102, 103, 105, 104, 110, 122}];
(* a point of the fibre over Lambda = kappa_C lambda_C, ell = <varpi_C, X> + log lambda_C (any branch: ell is a chosen continuous logarithm) *)
pointAt[env_, ell_] := Module[{Q = env["Q"], s = env["sig"], lamC, w3, fR, eR},
   lamC = Exp[ell - varpi["C"] . env["x"]]; w3 = s[[3]] - lamC;
   fR = mu /. NSolve[mu^4 - s[[6]] mu^3 + Q[[6]] s[[5]] mu^2 - Q[[6]]^2 Q[[5]] s[[4]] mu + Q[[6]]^3 Q[[5]]^2 Q[[4]] w3 == 0, mu, WorkingPrecision -> prec - 20];
   eR = mu /. NSolve[mu^3 - s[[1]] mu^2 + Q[[1]] s[[2]] mu - Q[[1]]^2 Q[[2]] w3 == 0, mu, WorkingPrecision -> prec - 20];
   <|"f" -> fR, "e" -> eR, "w3" -> w3|>];
ellLoc[env_, ell_, p_] := ell - varpi[p] . env["x"];
(* the root of a list nearest to a target, with the relative distance of the nearest and of the next one *)
nearest[roots_, z_] := Module[{d = Abs[roots - z]/Abs[z], o}, o = Ordering[d]; {roots[[o[[1]]]], d[[o[[1]]]], d[[o[[2]]]]}];
results = <|"I1" -> {}, "I2" -> {}, "I3" -> {}|>; ctl = <|"I1" -> {}, "I2" -> {}, "I3" -> {}|>;
phases = Table[2 Pi k/12 + 1/7, {k, 0, 11}];
Do[Module[{env = envAt[t], Q},
   Q = env["Q"];
   Print["  t = ", t, ": |Q| = ", e2 /@ Q, "   sigma_i - 1 = ", e2 /@ (env["sig"] - 1)];
   (* I3: levels 112 .. 120 *)
   Do[Module[{ell = varpi["p6"] . env["x"] + (L - 122) t + I ph, pt, f, big, small, vB, b1 = env["sig"][[6]], b2 = env["sig"][[5]], ok = True, okC = True, ratio},
      pt = pointAt[env, ell]; f = pt["f"]; big = First[MaximalBy[f, Abs]]; small = DeleteCases[f, big];
      vB = big/b1; ratio = (1 - vB)/(Q[[6]] b2/b1^2);
      Do[Module[{zE = b1 (1 - vB) Exp[(ellLoc[env, ell, "E5&E6"] + I Pi (2 k + 1))/3], zP = b1 Exp[(ellLoc[env, ell, "p6"] + I Pi (2 k + 1))/3],
          zPc = b1 Exp[(ellLoc[env, ell, "p6"] + I Pi (2 Mod[k + 1, 3] + 1))/3], nE, nP, nPc},
         nE = nearest[small, zE]; nP = nearest[small, zP]; nPc = nearest[small, zPc];
         If[! (nE[[1]] == nP[[1]] && nE[[2]] < 1/4 && nP[[2]] < 1/4 && nE[[3]] > 1/2 && nP[[3]] > 1/2), ok = False];
         If[nE[[1]] == nPc[[1]], okC = False]], {k, 0, 2}];
      AppendTo[results["I3"], {t, L, N[ph], ok, N[Abs[ratio - 1], 3]}]; AppendTo[ctl["I3"], okC]],
    {L, {112, 113, 114, 115, 116}}, {ph, phases}];
   (* I2: levels 105 .. 109 *)
   Do[Module[{ell = varpi["E4&E5"] . env["x"] + (L - 104) t + I ph, pt, f, srt, b1 = env["sig"][[6]], f34, vB, ok = True, okC = True},
      pt = pointAt[env, ell]; f = pt["f"]; srt = SortBy[f, -Abs[#] &];   (* f1 ~ b1 > f2 ~ Q6 > the pair (f3, f4) *)
      vB = srt[[1]]/b1; f34 = srt[[3]] + srt[[4]];
      Do[Module[{zA = f34 sg Exp[ellLoc[env, ell, "E4&E5"]/2], zB = b1 (1 - vB) sg Exp[ellLoc[env, ell, "E5&E6"]/2], zBc = -b1 (1 - vB) sg Exp[ellLoc[env, ell, "E5&E6"]/2], nA, nB, nBc},
         nA = nearest[srt[[3 ;; 4]], zA]; nB = nearest[srt[[3 ;; 4]], zB]; nBc = nearest[srt[[3 ;; 4]], zBc];
         If[! (nA[[1]] == nB[[1]] && nA[[2]] < 1/4 && nB[[2]] < 1/4 && nA[[3]] > 1/2 && nB[[3]] > 1/2), ok = False];
         If[nA[[1]] == nBc[[1]], okC = False]], {sg, {1, -1}}];
      AppendTo[results["I2"], {t, L, N[ph], ok, N[Abs[f34/(Q[[6]] Q[[5]] env["sig"][[4]]/env["sig"][[5]]) - 1], 3]}]; AppendTo[ctl["I2"], okC]],
    {L, {105, 211/2, 106}}, {ph, phases}];
   (* I1: levels 103.5, 104, 104.5 *)
   Do[Module[{ell = varpi["E2&E1"] . env["x"] + (L - 103) t + I ph, pt, e, srt, a1 = env["sig"][[1]], e23, ok = True, okC = True},
      pt = pointAt[env, ell]; e = pt["e"]; srt = SortBy[e, -Abs[#] &];
      e23 = srt[[2]] + srt[[3]];
      Do[Module[{zA = e23 sg Exp[ellLoc[env, ell, "E2&E1"]/2], zB = a1 sg Exp[ellLoc[env, ell, "p1"]/2], zBc = -a1 sg Exp[ellLoc[env, ell, "p1"]/2], nA, nB, nBc},
         nA = nearest[srt[[2 ;; 3]], zA]; nB = nearest[srt[[2 ;; 3]], zB]; nBc = nearest[srt[[2 ;; 3]], zBc];
         If[! (nA[[1]] == nB[[1]] && nA[[2]] < 1/4 && nB[[2]] < 1/4 && nA[[3]] > 1/2 && nB[[3]] > 1/2), ok = False];
         If[nA[[1]] == nBc[[1]], okC = False]], {sg, {1, -1}}];
      AppendTo[results["I1"], {t, L, N[ph], ok, N[Abs[e23/(Q[[1]] env["sig"][[2]]/env["sig"][[1]]) - 1], 3]}]; AppendTo[ctl["I1"], okC]],
    {L, {413/4, 207/2, 415/4}}, {ph, phases}]], {t, {10, 15}}];
(* run 1: the three controls below tested the negation of okC (okC = True means: the shifted identification gives a different root for every k,
   i.e. it is refuted at that point); the predicate is corrected, the test itself is unchanged *)
section["results"];
Do[Print["  ", id, ": ", Length[results[id]], " points; failures: ", Select[results[id], ! #[[4]] &], ";  max |normalisation ratio - 1| = ", e2[Max[results[id][[All, 5]]]]], {id, {"I1", "I2", "I3"}}];
chk["(I3) at t = 10, 15, levels 112..116, 12 phases: the top label t_k of E5&E6 (b1 (1 - vB) e^{(ell_E5E6 + i pi (2k+1))/3}) and the bottom label v_{k+2} of p6 (b1 e^{(ell_p6 + i pi(2k+1))/3}) are the same root, k = 0, 1, 2; and (1 - vB)/(Q6 b2/b1^2) -> 1",
  AllTrue[results["I3"], #[[4]] &] && Max[results["I3"][[All, 5]]] < 10^-2];
chk["(I2) at t = 10, 15, levels 105..106: the top label v+- of E4&E5 ((f3 + f4)(+-e^{ell_E4E5/2})) and the bottom label v2, v3 of E5&E6 (b1 (1 - vB)(+-e^{ell_E5E6/2})) are the same root",
  AllTrue[results["I2"], #[[4]] &]];
chk["(I1) at t = 10, 15, levels 103.25..103.75: the top label v+- of E2&E1 and the bottom label v2, v3 of p1 (a1 (+-e^{ell_p1/2})) are the same root", AllTrue[results["I1"], #[[4]] &]];
Print["  normalisation ratios: max |(f3 + f4)/(Q6 Q5 b3/b2) - 1| = ", e2[Max[results["I2"][[All, 5]]]], " (levels 105..106);",
  "  max |(e2 + e3)/(Q1 a2/a1) - 1| = ", e2[Max[results["I1"][[All, 5]]]]];
ctrl["(I3) the identification shifted by one label (t_k <-> v_{k+3}) is refuted at every point", AllTrue[ctl["I3"], # &]];
ctrl["(I2) the identification with the opposite sign (v+ <-> v3) is refuted at every point", AllTrue[ctl["I2"], # &]];
ctrl["(I1) the identification with the opposite sign is refuted at every point", AllTrue[ctl["I1"], # &]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
