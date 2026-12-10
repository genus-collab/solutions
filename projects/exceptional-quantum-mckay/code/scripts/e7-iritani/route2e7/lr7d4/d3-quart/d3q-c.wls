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
(* d3q-c.wls -- agent d3-quart: NUMERICAL SANITY of the certified local bounds (NOT part of the proof; 60-digit floating point).
   Reads the certified ranges from data/local-E4E5.m, data/local-E5E6.m (written by d3q-b.wls) and rebuilds the same majorants
   (d3q-maj.wl), evaluated POINTWISE at (delta, y) (the pointwise statement |theta| <= Theta(y, delta) of the theorem).
   S1  the charts against the roots of the quartic (NSolve): the chart's lamEx equals the A1 parameter of the two smallest roots
       (E4&E5) resp. the A2 parameter of the affine shape of the three smallest roots (E5&E6); e^theta = lamEx/lambda.
   S2  domination: at t = 8, 10, 12, on a grid of offsets of the WIDENED Tier-S and Tier-X ranges and five phases of lambda, every true
       quantity is at most its majorant (ratio <= 1); also at points of the threshold-form ends.
   S2c controls (must be detected): majorants with a term dropped are exceeded by the true |theta| somewhere.
   S3  the first corrections: theta at the critical point equals -Log(1 + c_p) + O(delta^g_p) with the c_p of the corner table
       (E4&E5: c = -2 Q4 - Q5/2, g = 3; E5&E6: c = -3 Q5/2 - 2 Q6/3, g = 5); controls: wrong first corrections miss.
   S4  the leading forms of the majorants (Theta/leading -> 1 as delta -> 0 at fixed offset). *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-lib.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-maj.wl"}]];
Print["d3q-c.wls  ", DateString[]];
prec = 60; wid = 1/16;
d45 = Global`pkgGet[FileNameJoin[{myDir, "data", "local-E4E5.m"}]];
d56 = Global`pkgGet[FileNameJoin[{myDir, "data", "local-E5E6.m"}]];
Print["  certified ranges: E4&E5 X ", d45["range"], ", S ", d45["rangeS"], ";  E5&E6 X ", d56["range"], ", S ", d56["rangeS"]];
ex45S = e45Exprs[1/100, 1/8]; ex45X = e45Exprs[1/100, 1/2]; ex56 = e56Exprs[1/100];
nv[e_, d_, y_] := N[evalAt[e, d, y], 30];
phases = {0, Pi/2, Pi, 3 Pi/2, 1};
envs = Association[Table[t -> numEnv[t, prec], {t, {8, 10, 12}}]];

section["S1  the charts against the roots of the quartic"];
Module[{errs45 = {}, errs56 = {}},
  Do[Module[{env = envs[t]},
     Do[Module[{lam = Exp[off t + I ph], r, sm, lr},
        r = numE45[env, lam]; sm = r["rts"][[3 ;; 4]]; lr = -sm[[1]] sm[[2]]/(sm[[1]] + sm[[2]])^2;
        AppendTo[errs45, Max[Abs[r["lamEx"] - lr]/Abs[r["lamEx"]], Abs[Exp[r["theta"]] - r["lamEx"]/lam]]]], {off, {-3/2, 0, 2}}, {ph, {0, 2}}];
     Do[Module[{lam = Exp[off t + I ph], r, tri, a, b, lr},
        r = numE56[env, lam]; tri = r["rts"][[2 ;; 4]]/(1 - r["rts"][[1]]);
        a = tri[[1]] tri[[2]] + tri[[1]] tri[[3]] + tri[[2]] tri[[3]]; b = Times @@ tri;
        lr = 2/27 + (a/3 - b - 2/27)/(1 - 3 a)^(3/2);
        AppendTo[errs56, Max[Abs[r["lamEx"] - lr]/Abs[r["lamEx"]], Abs[Exp[r["theta"]] - r["lamEx"]/lam], Abs[Total[tri] - 1]]]], {off, {-3, 0, 3}}, {ph, {0, 2}}]],
   {t, {8, 12}}];
  Print["  E4&E5: max relative |lamEx(chart) - lamEx(two smallest roots)|, |e^theta - lamEx/lambda|: ", sci[Max[errs45]]];
  Print["  E5&E6: max |lamEx(chart) - lamEx(affine shape of the three smallest roots)|/|lamEx|, |e^theta - lamEx/lambda|: ", sci[Max[errs56]]];
  chk["S1 (sanity): the E4&E5 chart reproduces the A1 parameter of the two smallest roots of the quartic, and e^theta = lamEx/lambda (to 1e-25)", Max[errs45] < 10^-25];
  chk["S1 (sanity): the E5&E6 chart reproduces the A2 parameter of the three smallest roots, and e^theta = lamEx/lambda (to 1e-25)", Max[errs56] < 10^-25]];

domE45[ex_, offs_, ts_] := Module[{mx = <||>, add},
   add[k_, v_] := (mx[k] = Max[Lookup[mx, k, 0], v]);
   Do[Module[{env = envs[t], d = N[Exp[-t], 60]},
      Do[Module[{lam = Exp[off t + I ph], y = N[Exp[off t], 60], r, rts},
         r = numE45[env, lam]; rts = Abs[r["rts"]];
         add["theta", Abs[r["theta"]]/nv[ex["Theta"], d, y]];
         add["q", r["q"]/nv[ex["q"], d, y]];
         add["|ph-1|", Abs[r["ph"] - 1]/nv[ex["Pp"], d, y]];
         add["|z-1|", Abs[r["z"] - 1]/nv[ex["Pz"], d, y]];
         Do[add["|B" <> ToString[j] <> "-1|", Abs[r["B"][[j]] - 1]/nv[ex["base"]["e"][[j]], d, y]], {j, 6}];
         add["|v2/v1|", (rts[[2]]/rts[[1]])/nv[ex["ratio12"], d, y]];
         add["|v34|/|v2|", (Max[rts[[3 ;; 4]]]/rts[[2]])/nv[ex["ratio2"], d, y]]], {off, offs}, {ph, phases}]], {t, ts}];
   mx];
domE56[ex_, offs_, ts_] := Module[{mx = <||>, add},
   add[k_, v_] := (mx[k] = Max[Lookup[mx, k, 0], v]);
   Do[Module[{env = envs[t], d = N[Exp[-t], 60]},
      Do[Module[{lam = Exp[off t + I ph], y = N[Exp[off t], 60], r, rts},
         r = numE56[env, lam]; rts = Abs[r["rts"]];
         add["theta", Abs[r["theta"]]/nv[ex["Theta"], d, y]];
         add["q", r["q"]/nv[ex["q"], d, y]];
         add["|mu-1|", Abs[r["mu"] - 1]/nv[ex["Pmu"], d, y]];
         add["3|al'|", Abs[3 r["alp"]]/nv[ex["Kal3"], d, y]];
         add["|W-1|", Abs[r["W"] - 1]/nv[ex["w1"], d, y]];
         add["|x|", Abs[r["x"]]/nv[ex["Px"], d, y]];
         add["xPhi", Max[Abs[r["cp"]/(r["sp"] r["us"])]]/nv[ex["xPhi"], d, y]];
         add["|L_i|", Max[Abs[r["Phi"]]]/nv[ex["PhiBar"], d, y]];
         add["triple/vB", (Max[rts[[2 ;; 4]]]/rts[[1]])/nv[ex["ratioVB"], d, y]];
         Do[add["|B" <> ToString[j] <> "-1|", Abs[r["B"][[j]] - 1]/nv[ex["base"]["e"][[j]], d, y]], {j, 6}]], {off, offs}, {ph, phases}]], {t, ts}];
   mx];
gridOf[{lo_, hi_}] := Join[Subdivide[lo - wid, hi + wid, 10], {0}];

section["S2  domination of the true quantities by the majorants (t = 8, 10, 12; widened ranges; 5 phases)"];
Module[{m1 = domE45[ex45S, gridOf[d45["rangeS"]], {8, 10, 12}], m2 = domE45[ex45X, gridOf[d45["range"]], {8, 10, 12}]},
  Print["  E4&E5 Tier S max ratios true/majorant: ", KeyValueMap[#1 <> " " <> sci[#2] &, m1]];
  Print["  E4&E5 Tier X max ratios true/majorant: ", KeyValueMap[#1 <> " " <> sci[#2] &, m2]];
  chk["S2 (sanity): E4&E5: every true quantity <= its majorant at all sample points of both tiers (max ratio " <> sci[Max[Values[m1], Values[m2]]] <> ")", Max[Values[m1], Values[m2]] <= 1];
  chk["S2 (sanity): E4&E5: the Theta majorant is not grossly pessimistic (max |theta|/Theta >= 0.2)", Max[m1["theta"], m2["theta"]] >= 1/5]];
Module[{m1 = domE56[ex56, gridOf[d56["rangeS"]], {8, 10, 12}], m2 = domE56[ex56, gridOf[d56["range"]], {8, 10, 12}]},
  Print["  E5&E6 Tier S max ratios true/majorant: ", KeyValueMap[#1 <> " " <> sci[#2] &, m1]];
  Print["  E5&E6 Tier X max ratios true/majorant: ", KeyValueMap[#1 <> " " <> sci[#2] &, m2]];
  chk["S2 (sanity): E5&E6: every true quantity <= its majorant at all sample points of both tiers (max ratio " <> sci[Max[Values[m1], Values[m2]]] <> ")", Max[Values[m1], Values[m2]] <= 1];
  chk["S2 (sanity): E5&E6: the Theta majorant is not grossly pessimistic (max |theta|/Theta >= 0.2)", Max[m1["theta"], m2["theta"]] >= 1/5]];
Module[{m = <||>, add, pts},
  add[k_, v_] := (m[k] = Max[Lookup[m, k, 0], v]);
  (* threshold ends: E5&E6 upper at delta^4 y = 0.99 K e^{1/2} (K = 1/8, 1/5), E4&E5 upper at delta^3 y = 0.99 (1/4) e^{1/2}, lower at delta^2/y = 0.99 (1/3) e^{1/2} *)
  Do[Module[{env = envs[t], d = N[Exp[-t], 60], y, r},
     Do[y = N[(99/100) K Exp[1/2]/Exp[-4 t], 60];
      Do[r = numE56[env, y Exp[I ph]]; add["E56 upper K=" <> ToString[K, InputForm], Abs[r["theta"]]/nv[ex56["Theta"], d, y]], {ph, phases}], {K, {1/8, 1/5}}];
     y = N[(99/100) (1/4) Exp[1/2]/Exp[-3 t], 60];
     Do[r = numE45[env, y Exp[I ph]]; add["E45 upper K=1/4", Abs[r["theta"]]/nv[ex45X["Theta"], d, y]], {ph, phases}];
     y = N[Exp[-2 t]/((99/100) (1/3) Exp[1/2]), 60];
     Do[r = numE45[env, y Exp[I ph]]; add["E45 lower K=1/3", Abs[r["theta"]]/nv[ex45X["Theta"], d, y]], {ph, phases}]], {t, {8, 12}}];
  Print["  threshold ends, max |theta|/Theta: ", KeyValueMap[#1 <> " " <> sci[#2] &, m]];
  chk["S2 (sanity): at the threshold-form ends (E5&E6 upper K = 1/8, 1/5; E4&E5 upper K = 1/4, lower K = 1/3), |theta| <= Theta", Max[Values[m]] <= 1]];

section["S2c  controls: majorants with a term dropped are exceeded"];
Module[{viol, th45a, th45b, th56a, th56b},
  th45a = nlog1m[ex45S["q"]] + nlog1m[ex45S["e4"]] + nlog1m[ex45S["Pp"]] + 2 nlog1m[ex45S["Pz"]];          (* without 2 nlog1m(e3) *)
  th45b = nlog1m[ex45S["e4"]] + 2 nlog1m[ex45S["e3"]] + nlog1m[ex45S["Pp"]] + 2 nlog1m[ex45S["Pz"]];       (* without nlog1m(q) *)
  th56a = 2 nlog1m[ex56["e5"]] + nlog1m[ex56["dvF"]] + 3 nlog1m[ex56["mu1"]] + nlog1m[ex56["Px"]];          (* without (3/2) nlog1m(w1) *)
  th56b = 2 nlog1m[ex56["e5"]] + nlog1m[ex56["dvF"]] + 3 nlog1m[ex56["mu1"]] + (3/2) nlog1m[ex56["w1"]];    (* without nlog1m(Px) *)
  viol[chart_, th_, offs_] := Module[{v = 0},
    Do[Module[{env = envs[t], d = N[Exp[-t], 60]},
       Do[Module[{lam = Exp[off t + I ph], y = N[Exp[off t], 60], r},
          r = If[chart === "E45", numE45[env, lam], numE56[env, lam]];
          v = Max[v, Abs[r["theta"]]/nv[th, d, y]]], {off, offs}, {ph, phases}]], {t, {8, 12}}];
    v];
  Module[{v = viol["E45", th45a, {0, 1/2, 1}]}, ctrl["S2c (sanity): E4&E5: the majorant without 2 nlog1m(e3) (the own-rate part 2 Q4 from B3) is exceeded (max ratio " <> sci[v] <> ")", v > 1]];
  Module[{v = viol["E45", th45b, {d45["rangeS"][[1]], d45["rangeS"][[1]] + 1/8}]}, ctrl["S2c (sanity): E4&E5: the majorant without nlog1m(q) (the node term Q4/lambda) is exceeded at the lower end (max ratio " <> sci[v] <> ")", v > 1]];
  Module[{v = viol["E56", th56a, {0, 1/2, 1}]}, ctrl["S2c (sanity): E5&E6: the majorant without (3/2) nlog1m(w1) (the own-rate term 3 Q5/2) is exceeded (max ratio " <> sci[v] <> ")", v > 1]];
  Module[{v = viol["E56", th56b, {d56["rangeS"][[1]], d56["rangeS"][[1]] + 1/8}]}, ctrl["S2c (sanity): E5&E6: the majorant without nlog1m(|x|) is exceeded at the lower end (max ratio " <> sci[v] <> ")", v > 1]]];

section["S3  the first corrections at the critical points"];
Module[{res45 = {}, res56 = {}, wrong45 = {}, wrong56 = {}},
  Do[Module[{env = envs[t], Qs, d = N[Exp[-t], 60], lam, r, c, cw},
     Qs = env["Q"];
     lam = SetPrecision[-1/4, prec + 10]; Do[r = numE45[env, lam]; lam = (-1/4) Exp[-r["theta"]], {12}]; r = numE45[env, lam];
     c = -2 Qs[[4]] - Qs[[5]]/2; cw = -Qs[[4]] - Qs[[5]]/2;
     AppendTo[res45, Abs[r["theta"] + Log[1 + c]]/d^3]; AppendTo[wrong45, Abs[r["theta"] + Log[1 + cw]]/d^3];
     Print["  E4&E5 t = ", t, ": |lamEx(crit) + 1/4| = ", sci[Abs[r["lamEx"] + 1/4]], ", |theta + Log(1 + c)|/delta^3 = ", sci[Last[res45]], " (wrong c: ", sci[Last[wrong45]], ")",
      ";  the two smallest roots coincide to ", sci[Abs[r["rts"][[3]] - r["rts"][[4]]]/Abs[r["rts"][[3]]]]];
     lam = SetPrecision[4/27, prec + 10]; Do[r = numE56[env, lam]; lam = (4/27) Exp[-r["theta"]], {12}]; r = numE56[env, lam];
     c = -3 Qs[[5]]/2 - 2 Qs[[6]]/3; cw = -Qs[[5]] - 2 Qs[[6]]/3;
     AppendTo[res56, Abs[r["theta"] + Log[1 + c]]/d^5]; AppendTo[wrong56, Abs[r["theta"] + Log[1 + cw]]/d^5];
     Print["  E5&E6 t = ", t, ": |lamEx(crit) - 4/27| = ", sci[Abs[r["lamEx"] - 4/27]], ", |theta + Log(1 + c)|/delta^5 = ", sci[Last[res56]], " (wrong c: ", sci[Last[wrong56]], ")",
      ";  roots 2 and 3 coincide to ", sci[Abs[r["rts"][[2]] - r["rts"][[3]]]/Abs[r["rts"][[2]]]], ", moduli ", sci /@ Abs[r["rts"]]]], {t, {8, 10, 12}}];
  chk["S3 (sanity): E4&E5: theta(crit) = -Log(1 + c) + O(delta^3), c = -2 Q4 - Q5/2 (|.|/delta^3 <= 10 at t = 8, 10, 12)", Max[res45] <= 10];
  ctrl["S3 (sanity): E4&E5: the wrong first correction -Q4 - Q5/2 misses theta(crit) by more than 10 delta^3", Min[wrong45] > 10];
  chk["S3 (sanity): E5&E6: theta(crit) = -Log(1 + c) + O(delta^5), c = -3 Q5/2 - 2 Q6/3 (|.|/delta^5 <= 10 at t = 8, 10, 12)", Max[res56] <= 10];
  ctrl["S3 (sanity): E5&E6: the wrong first correction -Q5 - 2 Q6/3 misses theta(crit) by more than 10 delta^5", Min[wrong56] > 10]];

section["S4  the leading forms of the majorants at t = 30"];
Module[{d = N[Exp[-30], 60], r45, r56},
  r45 = Table[Module[{y = N[Exp[30 s], 60]}, nv[ex45X["Theta"], d, y]/(d^2 (2 + nuBar/y) + (200/99) d^3 y)], {s, {-3/2, -1/2, 0, 1, 5/2}}];
  r56 = Table[Module[{y = N[Exp[30 s], 60]}, nv[ex56["Theta"], d, y]/((3/2) d^3 + (9/2) d^4 y + d^6/(4 y))], {s, {-11/2, -3, 0, 2, 7/2}}];
  Print["  E4&E5: Theta/(delta^2 (2 + nuBar/y) + (200/99) delta^3 y) at offsets -3/2, -1/2, 0, 1, 5/2: ", sci /@ r45];
  Print["  E5&E6: Theta/((3/2) delta^3 + (9/2) delta^4 y + delta^6/(4 y)) at offsets -11/2, -3, 0, 2, 7/2: ", sci /@ r56];
  chk["S4 (sanity): the leading form of Theta_E45 is delta^2 (2 + nuBar/y) + (200/99) delta^3 y (the factor 100/99 = 1/(1 - rp) of the bound |1/ph| <= 1/(1 - rp); ratio within 1e-3 of 1 at t = 30)", Max[Abs[r45 - 1]] < 10^-3];
  chk["S4 (sanity): the leading form of Theta_E56 is (3/2) delta^3 + (9/2) delta^4 y + delta^6/(4 y) (ratio within 1e-3 of 1 at t = 30)", Max[Abs[r56 - 1]] < 10^-3]];
summaryExit[];
