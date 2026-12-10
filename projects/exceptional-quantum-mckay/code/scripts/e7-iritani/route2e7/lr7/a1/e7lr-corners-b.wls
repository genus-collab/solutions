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
(* e7lr-corners-b.wls -- agent a1, stage A part 1 (f): the leading behaviour against track7, the labels at large radius, the lift offsets N_b,
   and the corner table e7-corners.m for the bookkeeping agent.
   N1  the exact critical values of the fibre at each corner (fixed-point maps of e7lr-corner-lib.wl, full R_i, 120 digits) at t = 10, 15, 20;
       at the converged critical point the exact chart parameter lamEx_p (e7lr-charts.wls, computed by its own fixed point at the critical lambda)
       equals the model critical value lambda*_p (the critical-point maps and the charts agree).
   N2  the labels: each corner's exact critical value equals exactly one of track7's eight tracked critical values (state-A.m, 40 digits), and the
       assignment is the bijection C- -> 4, C+ -> 1, E2&E1 -> 3, p1 -> 2, E4&E5 -> 3', E5&E6 -> 2', p6 -> 1', p7 -> 2'' (NUMERICAL evidence; the
       rigorous identification is stage C).
   N3  the leading behaviour u_p = kappa_p lambda*_p (1 + c_p + O(delta^g_p)): residuals and observed exponents (exact fibre values).
   N4  the lift offsets: N_b = (ell_b - L_p t - i phi_p - log lambda*_can - Log(1 + c_p))/(2 pi i) from track7's continued logarithms
       (log|u| + i args, principal as t -> 0+) at t = 10, 15, 20: integers, the same at the three times.
   Output: e7-corners.m (the table, with a note), data/e7-corners-num.m. *)
Global`pkgGet[(Global`pkgVSP <> "/e7lr/a1/e7lr-lib.wl")];
Global`pkgGet[a1Dir <> "/e7lr-corner-lib.wl"];
Print["e7lr-corners-b.wls  ", DateString[]];
ser = Global`pkgGet[a1Dir <> "/data/e7-corner-series.m"];
st7 = Global`pkgGet[projDir <> "/work/route2e7/track7/state-A.m"];
defd = Global`pkgGet[projDir <> "/work/route2e7/cert7/tracker/data/e7-defdata.m"];
trkLabels = st7["names"];
chk["track7's branch names are the certificate's labels in tracker order {2, 4, 2', 1, 1', 2'', 3', 3}", trkLabels === ("labels" /. Normal[defd]) && trkLabels === {"2", "4", "2'", "1", "1'", "2''", "3'", "3"}];
tList = {10, 15, 20};
cOf[nm_, Qs_, rv_] := ser["series"][nm]["cGen"] /. {Qv[k_] :> Qs[[k]], r -> rv};   (* the parameter is not called r: it would capture Global`r in the body *)
res0[d_] := If[d == 0, 10^-Accuracy[d], Abs[d]];

(* ---------- N1 ---------- *)
section["N1  the exact critical values of the fibre at t = 10, 15, 20"];
num = <||>;
Do[Module[{env = envNum[tt, 120], out},
   out = Table[Module[{ex = solveNum[nm, env], lamEx, fb},
      fb = If[MemberQ[{"C-", "C+"}, nm], Null, fibreAtLam[nm, env, ex["lambda"]]];
      lamEx = If[fb === Null, Null, fb["lamEx"]];
      nm -> <|"lambda" -> ex["lambda"], "u" -> ex["u"], "its" -> ex["its"], "dev" -> ex["dev"], "lamEx" -> lamEx,
        "kappa" -> Exp[varpiOf[nm] . env["x"]], "logKappa" -> varpiOf[nm] . env["x"], "Q" -> env["Q"], "r" -> env["r"]|>], {nm, cornerNames}];
   num[tt] = Association[out];
   Print["  t = ", tt, ": iterations ", Table[nm -> num[tt][nm]["its"], {nm, cornerNames}], ";  |lamEx - lambda*| at the critical point: ",
    Table[nm -> If[num[tt][nm]["lamEx"] === Null, "-", sfE[res0[num[tt][nm]["lamEx"] - lamStarOf[nm, 0]]]], {nm, Drop[cornerNames, 2]}], tmL[]]], {tt, tList}];
chk["the fixed-point maps converged (change < 1e-105) at every corner and time", AllTrue[Flatten[Table[num[tt][nm]["dev"] < 10^-105, {tt, tList}, {nm, cornerNames}]], TrueQ]];
chk["at the six isolated critical points the exact chart parameter equals the model critical value: |lamEx_p - lambda*_p| < 1e-90 (t = 10, 15, 20)",
  AllTrue[Flatten[Table[res0[num[tt][nm]["lamEx"] - lamStarOf[nm, 0]] < 10^-90, {tt, tList}, {nm, Drop[cornerNames, 2]}]], TrueQ]];
ctrl["the chart parameter at lambda = 1.01 lambda_crit (not critical) differs from lambda* (E4&E5, t = 15)",
  Module[{env = envNum[15, 120]}, Abs[fibreAtLam["E4&E5", env, 101/100 num[15]["E4&E5"]["lambda"]]["lamEx"] - lamStarOf["E4&E5", 0]] > 10^-4]];

(* ---------- N2 ---------- *)
section["N2  labels: the exact critical values against track7"];
match = <||>;
Do[Module[{smp = SelectFirst[st7["samples"], #[[1]] == tt &], us, rows},
   us = smp[[2]];
   rows = Table[Module[{d = Table[res0[us[[a]]/num[tt][nm]["u"] - 1], {a, 8}], ord},
      ord = Ordering[d];
      nm -> <|"label" -> trkLabels[[ord[[1]]]], "best" -> d[[ord[[1]]]], "second" -> d[[ord[[2]]]], "idx" -> ord[[1]]|>], {nm, cornerNames}];
   match[tt] = Association[rows];
   Print["  t = ", tt, ": ", Table[Row[{nm, " -> ", match[tt][nm]["label"], " (", sfE[match[tt][nm]["best"]], "; next ", sfE[match[tt][nm]["second"]], ")"}], {nm, cornerNames}]]], {tt, tList}];
(* run 1 (logs/e7lr-corners-b-run1.log) required the second-best tracked value to differ by more than 1e-2; that expectation was wrong for the
   C pair, whose two critical values differ by the factor (1 - r)^2/(1 + r)^2 = 1 - 4r + ..., i.e. by about 4 e^{-t/2} (2.7e-2, 2.2e-3, 1.8e-4 at
   t = 10, 15, 20, as observed).  The separation is now required to exceed 2 e^{-t/2} (half the C-pair separation) and 1e30 times the best match. *)
chk["at t = 10, 15, 20 each corner's exact critical value agrees with exactly one tracked value to relative 1e-30, every other tracked value differs by more than 2 e^{-t/2} and by more than 1e30 times the best match, and the assignment is a bijection",
  AllTrue[tList, Function[tt, AllTrue[cornerNames, match[tt][#]["best"] < 10^-30 && match[tt][#]["second"] > Max[2 Exp[-tt/2], 10^30 match[tt][#]["best"]] &] && Sort[match[tt][#]["idx"] & /@ cornerNames] == Range[8]]]];
labelOfCorner = AssociationThread[cornerNames -> (match[20][#]["label"] & /@ cornerNames)];
Print["  labels at large radius: ", labelOfCorner];
chk["the labels are C- -> 4, C+ -> 1, E2&E1 -> 3, p1 -> 2, E4&E5 -> 3', E5&E6 -> 2', p6 -> 1', p7 -> 2'' at all three times (the McKay labels of E3, E0, E2, E1, E4, E5, E6, E7)",
  AllTrue[tList, Function[tt, AllTrue[cornerNames, match[tt][#]["label"] === cornerInfo[#]["label"] &]]]];
chk["the root of each label's tracked wall (certificate) is the corner root for the isolated corners (2: a1, 2': a5, 1': a6, 2'': a7, 3': a4, 3: a2) and a3 (label 4) / theta (label 1) at C",
  Module[{walls = "walls" /. Normal[defd]}, AllTrue[Range[8], Function[a, Module[{lab = trkLabels[[a]], nm}, nm = First[Keys[Select[labelOfCorner, # === lab &]]];
       If[nm === "C+", walls[[a]] == {fwE[[1]], -1}, walls[[a]] == {cornerInfo[nm]["root"], 0}]]]]]];
ctrl["swapping the labels 3 and 3' (the two A1 corners with the same phase) is detected by the levels",
  match[20]["E2&E1"]["label"] =!= "3'" && match[20]["E4&E5"]["label"] =!= "3"];

(* ---------- N3 ---------- *)
section["N3  the leading behaviour u_p = kappa_p lambda*_p (1 + c_p + O(delta^g_p))"];
resid = Table[Module[{e = num[tt][nm], lead, first},
     lead = Abs[e["lambda"]/lamStarOf[nm, e["r"]] - 1];
     first = Abs[e["lambda"]/(lamStarOf[nm, e["r"]] (1 + cOf[nm, e["Q"], e["r"]])) - 1];
     {tt, nm} -> {lead, first}], {tt, tList}, {nm, cornerNames}];
resid = Association[Flatten[resid]];
obsExp[nm_, k_] := Log[resid[{20, nm}][[k]]/resid[{15, nm}][[k]]]/(-5);
Do[Print["  ", StringPadRight[nm, 6], " |u/(kappa lambda*) - 1| at t = 10, 15, 20: ", sfE /@ Table[resid[{tt, nm}][[1]], {tt, tList}], " (exponent ", N[obsExp[nm, 1], 5],
   ");  with c_p: ", sfE /@ Table[resid[{tt, nm}][[2]], {tt, tList}], " (exponent ", N[obsExp[nm, 2], 5], "; g_p = ", ser["series"][nm]["g"], ")"], {nm, cornerNames}];
leadOrd = <|"C-" -> 3/2, "C+" -> 3/2, "E2&E1" -> 1, "p1" -> 1, "E4&E5" -> 2, "E5&E6" -> 3, "p6" -> 4, "p7" -> 5|>;
chk["observed exponents (t = 15 -> 20) of |u/(kappa lambda*) - 1| equal the order of c_p (3/2, 3/2, 1, 1, 2, 3, 4, 5) within 0.02",
  AllTrue[cornerNames, Abs[obsExp[#, 1] - leadOrd[#]] < 1/50 &]];
chk["observed exponents (t = 15 -> 20) of |u/(kappa lambda* (1 + c_p)) - 1| equal g_p (5/2, 5/2, 2, 2, 3, 5, 7, 6) within 0.02",
  AllTrue[cornerNames, Abs[obsExp[#, 2] - ser["series"][#]["g"]] < 1/50 &]];
ctrl["with c_p6 = -3/2 Q6 (the A2 value) the p6 residual at t = 20 is of order delta^4, not delta^7",
  Module[{e = num[20]["p6"]}, Abs[e["lambda"]/(lamStarOf["p6", 0] (1 - 3/2 e["Q"][[6]])) - 1] > 10^-36]];

(* ---------- N4 ---------- *)
section["N4  the lift offsets N_b from track7's continued logarithms"];
Nres = Table[Module[{smp = SelectFirst[st7["samples"], #[[1]] == tt &], e = num[tt][nm], a, ell, ell1, Nb},
     a = match[tt][nm]["idx"];
     ell = Log[Abs[smp[[2, a]]]] + I SetPrecision[smp[[5, a]], 20];
     ell1 = e["logKappa"] + logLamStarCan[nm, e["r"]] + Log[1 + cOf[nm, e["Q"], e["r"]]];
     Nb = (ell - ell1)/(2 Pi I);
     {tt, nm} -> Nb], {tt, tList}, {nm, cornerNames}];
Nres = Association[Flatten[Nres]];
Do[Print["  ", StringPadRight[nm, 6], " (label ", labelOfCorner[nm], "): N_b at t = 10, 15, 20: ", Table[N[Nres[{tt, nm}], 12], {tt, tList}]], {nm, cornerNames}];
chk["N_b is an integer to 1e-9 (the continued args carry 20 digits; the O(delta^g) remainder is below 1e-10 at t >= 10) and the same at t = 10, 15, 20",
  AllTrue[cornerNames, Function[nm, AllTrue[tList, Abs[Nres[{#, nm}] - Round[Re[Nres[{#, nm}]]]] < 10^-9 &] && Length[Union[Table[Round[Re[Nres[{tt, nm}]]], {tt, tList}]]] == 1]]];
Nb = AssociationThread[cornerNames -> (Round[Re[Nres[{20, #}]]] & /@ cornerNames)];
Print["  lift offsets: ", Table[labelOfCorner[nm] -> Nb[nm], {nm, cornerNames}]];
ctrl["with the canonical log of the A3 critical value taken as log(27/256) (no i pi) the p6 offset is not an integer",
  Abs[FractionalPart[Re[Nres[{20, "p6"}] + 1/2]] - 0] > 10^-3 && Abs[FractionalPart[Re[Nres[{20, "p6"}] + 1/2]] - 1] > 10^-3];
(* the continued logs relative to log kappa: ell_b - log kappa_p at t = 20, for the record *)
Do[Print["  ", nm, ": Im(ell_b - <varpi_p, X>)/pi at t = 20 = ", N[Im[(Log[Abs[SelectFirst[st7["samples"], #[[1]] == 20 &][[2, match[20][nm]["idx"]]]]] +
        I SetPrecision[SelectFirst[st7["samples"], #[[1]] == 20 &][[5, match[20][nm]["idx"]]], 20]) - num[20][nm]["logKappa"]]/Pi, 10]], {nm, cornerNames}];

(* ---------- the table ---------- *)
section["the corner table e7-corners.m"];
trk = AssociationThread[trkLabels -> Range[8]];
cornerOfLabel = AssociationThread[Values[labelOfCorner] -> Keys[labelOfCorner]];
modelRoots = <|"C-" -> {al[3]}, "C+" -> {al[3]}, "E2&E1" -> {al[2]}, "p1" -> {al[1], al[2]}, "E4&E5" -> {al[4]}, "E5&E6" -> {al[5], al[4]}, "p6" -> {al[6], al[5], al[4]}, "p7" -> {al[7]}|>;
chartText = <|
   "C-" -> "node chart: lambda_C = (1 - w3)(1 - Q3/w3) + Delta_C(w3), Delta_C = (sigma3 - 1 - Q3) - (R3 - Q3/w3); in zeta = w3/r: 1 + r^2 - r(zeta + 1/zeta); critical point zeta = +1",
   "C+" -> "node chart as for C-; critical point zeta = -1",
   "E2&E1" -> "(d1): vB root of v^3 - v^2 + al v - be (al = Q1 a2/a1^2, be = Q1^2 Q2 w3/a1^3), e1 = a1 vB, v = e2/(e2+e3), v^2 - v = lamEx = -be vB^3/(al vB - be)^2",
   "p1" -> "(d2): s = sqrt(1 - 3 al), c = (1 - s)/3, e_i = a1 (s v_i + c), v^3 - v^2 + lamEx = 0, lamEx = (c^2 (1 - 2c) - be)/s^3; e1/e2 = (v1/v2) e^Phi",
   "E4&E5" -> "(d3): v1, v2 the two big roots of P(v) = v^4 - v^3 + al2 v^2 - al3 v + bf (al2 = Q6 b2/b1^2, al3 = Q6^2 Q5 b3/b1^3, bf = Q6^3 Q5^2 Q4 w3/b1^4), PP = v1 v2, SS = v1 + v2; v = f3/(f3+f4), v^2 - v = lamEx = -bf PP^3/(al3 PP - SS bf)^2",
   "E5&E6" -> "(d4): vB the big root of P, f1 = b1 vB; the deflated cubic (1 - vB)^3 (y^3 - y^2 + al' y - be'), al' = (al3 - bf/vB)/(vB (1 - vB)^2), be' = bf/(vB (1 - vB)^3); then (d2): lamEx = (c'^2 (1 - 2c') - be')/s'^3",
   "p6" -> "(d5) A3 chart: I = 12 bf - 3 al3 + al2^2, J = 72 al2 bf + 9 al2 al3 - 27 al3^2 - 27 bf - 2 al2^3, lamEx = -(27/64) I^3/J^2 (Moebius invariant; = lam on the model u^4 - u^3 - lam); 27 disc P = -(J^2/27)(256 lamEx + 27); roots f_i = b1 M(u_i), M(u) = s (u + c1)/(1 + c2 u) near the identity (IFT, Jacobian 12 lam). A near-identity chart only in the region of p6, |bf| >> |al2|^2 + |al3|: the identity 27 disc P = -(J^2/27)(256 lamEx + 27) is global, and the collisions of the lower corners E5&E6, E4&E5 also have lamEx = -27/256 (as bf -> 0, I^3/J^2 -> 1/4), but lie outside that region",
   "p7" -> "v = g1/g, v^2 - v = lamEx = -Q7 w3/g^2"|>;
thetaText = <|"E2&E1" -> "log(-w3/lC) + log a1 - 2 log a2 + log vB - 2 log(1 - be/(al vB))", "p1" -> "log(-w3/lC + c^2 (1 - 2c) a1^3/lambda) - 3 log(a1 s)",
   "E4&E5" -> "log(-w3/lC) + log b2 - 2 log b3 + log(PP/al2) - 2 log(1 - SS bf/(al3 PP))",
   "E5&E6" -> "log(-w3/lC + c'^2 (1 - 2c')/(K lambda)) + 2 log b1 - 3 log b2 - log vB - 3 log rho - 3 log s', K = b1^2/(b2^3 vB rho^3), rho = (1 - vB)/al2",
   "p6" -> "log(-w3/lC) - 4 log b1 + 3 log(1 + iota) - 2 log(1 - jota), iota = (al2^2 - 3 al3)/(12 bf), jota = (8/3) al2 + (9 al2 al3 - 27 al3^2 - 2 al2^3)/(27 bf)",
   "p7" -> "log(-w3/lC) - 2 log g"|>;
ptsWOf[nm_] := ("pts" /. fixData)[[First[Flatten[Position[fixNames, nm]]], 3]];
table = Association[Table[nm -> <|"corner" -> nm, "label" -> labelOfCorner[nm], "model" -> cornerInfo[nm]["model"], "arm" -> cornerInfo[nm]["arm"],
      "fixedPointWeights" -> If[MemberQ[{"C-", "C+"}, nm], "C = E_3 pointwise fixed, N_C weight 2 nu", ptsWOf[nm]],
      "varpi" -> varpiOf[nm], "varpiDynkin" -> CartE . varpiOf[nm], "varpiMinusOmega3" -> mExpOf[nm], "kappaOverKappaC" -> (Times @@ (Array[Qv, 7]^(-mExpOf[nm]))),
      "level" -> levelOf[nm], "phaseOverPi" -> phaseOf[nm]/Pi, "cornerArm" -> cornerInfo[nm]["cornerArm"], "root" -> cornerInfo[nm]["root"], "modelRoots" -> modelRoots[nm],
      "lamStar" -> lamStarOf[nm, Global`r], "logLamStarCan" -> logLamStarCan[nm, Global`r], "c" -> ser["series"][nm]["cGen"], "g" -> ser["series"][nm]["g"],
      "remainderLeading" -> ser["series"][nm]["remLeadGen"],
      "ownRate" -> If[MemberQ[{"C-", "C+"}, nm], ser["own"]["C"]["ownRate"], ser["own"][nm]["ownRate"]],
      "thetaLeading" -> If[MemberQ[{"C-", "C+"}, nm], {"L" -> ser["own"]["C"]["leadingL"], "DeltaC" -> ser["own"]["C"]["leadingDeltaC"]}, ser["own"][nm]["leading"] /. lamS -> Global`lambda],
      "puiseux" -> cornerInfo[nm]["puiseux"], "N" -> Nb[nm], "chart" -> chartText[nm], "theta" -> Lookup[thetaText, nm, "-"],
      "trackerIndex" -> match[20][nm]["idx"]|>, {nm, cornerNames}]];
Print["  table rows: ", Length[table], ";  tracker order labels ", trkLabels, " -> corners ", cornerOfLabel /@ trkLabels, ";  N in tracker order ", Nb /@ (cornerOfLabel /@ trkLabels)];
out = <|"note" -> StringJoin["agent a1 (stage A part 1, e7lr-corners-a/b.wls, 6 Oct 2026): the eight corners of the E7 Lambda-projection at large radius along X(t) = xi + t d ",
     "(<alpha_k, xi> = -2 pi i marks_k/48, marks = (2,3,4,3,2,1,2), dd = (1,1,1,2,3,4,5)). Q_k = e^{-<alpha_k, X>} = e^{2 pi i marks_k/48} delta^{dd_k}, delta = e^{-t}, ",
     "r = e^{-x_3/2} = e^{pi i/12} e^{-t/2} (Global`r), kappa_p = e^{<varpi_p, X>} with <varpi_p, X> = level t + i pi phaseOverPi EXACTLY (log kappa_p := varpi_p . x). ",
     "lambda := Lambda/kappa_p; the critical value u_b of label b satisfies u_b = kappa_p lambda*_p (1 + c_p + O(delta^g_p)) (exact series to s^16 in data/e7-corner-series.m; ",
     "the series agree with the exact fibre values to O(s^17) at t = 15, 20), and ell_b = level t + i pi phaseOverPi + logLamStarCan + Log(1 + c_p) + 2 pi i N + O(delta^g) ",
     "for the continued logarithm ell_b (principal as t -> 0+), with N from track7 (numerical; t = 10, 15, 20). Labels: numerical identification against track7 (agreement to 1e-30 ",
     "at t = 10, 15, 20); the rigorous identification is stage C. Models: A1 v^2 - v = lambda (lambda* = -1/4), A2 v^3 - v^2 + lambda = 0 (4/27), A3 v^4 - v^3 - lambda = 0 ",
     "(-27/256), C lambda = (1 - w3)(1 - Q3/w3) (lambda* = (1 -+ r)^2). modelRoots: the roots whose exponentials are the consecutive root ratios of the corner arm ",
     "(A2: log(T1/T2), log(T2/T3); A3: log(T1/T2), log(T2/T3), log(T3/T4)). ownRate: order in delta of theta_p = log(lamEx_p/lambda) at |lambda| ~ 1 (C: of L(W)); ",
     "thetaLeading: its leading term as a function of lambda (Global`lambda); at C the leading terms of L(W) = log(w2 w4 w7/(sigma2 sigma4 sigma7)) and of Delta_C(W) at w3 = W (Global`Wsym). ",
     "Puiseux orders (bottom, top) of the model."],
   "conventions" -> <|"Q" -> "Qv[k] = Q_k = e^{-<alpha_k, X>}", "r" -> "r = e^{-<alpha_3, X>/2}, r^2 = Q_3", "kappa" -> "kappa_p = e^{<varpi_p, X>}, varpi_p = lambda_p/2 (e7lg-fix.m)",
     "Lambda" -> "Lambda = Y_3(X) - Y_3(X') = u_3(X) - u_3(X') on F_X (orbit sums Y or characters u: the same family and the same Lambda)",
     "levi" -> "w_j = e^{<omega_j, X' - X>}; e1 = w1, e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2; f1 = w6, f2 = Q6 w5/w6, f3 = Q6 Q5 w4/w5, f4 = Q6 Q5 Q4 w3/w4; g1 = w7, g2 = Q7 w3/w7"|>,
   "corners" -> table, "trackerOrder" -> trkLabels, "cornerOfLabel" -> cornerOfLabel, "NtrackerOrder" -> (Nb /@ (cornerOfLabel /@ trkLabels)),
   "evidence" -> <|"matchBest" -> Table[{tt, nm} -> match[tt][nm]["best"], {tt, tList}, {nm, cornerNames}], "residuals" -> resid, "Nraw" -> Nres|>|>;
Global`pkgPut[out, a1Dir <> "/e7-corners.m"];
Global`pkgPut[<|"num" -> num, "match" -> match, "resid" -> resid, "N" -> Nres|>, a1Dir <> "/data/e7-corners-num.m"];
Print["  wrote e7-corners.m and data/e7-corners-num.m"];
chk["e7-corners.m re-reads with eight corners, eight distinct labels and integer N", Module[{rr = Global`pkgGet[a1Dir <> "/e7-corners.m"]},
   Length[rr["corners"]] == 8 && Length[Union[Values[rr["corners"]][[All, "label"]]]] == 8 && AllTrue[Values[rr["corners"]][[All, "N"]], IntegerQ]]];
summaryExit[];
