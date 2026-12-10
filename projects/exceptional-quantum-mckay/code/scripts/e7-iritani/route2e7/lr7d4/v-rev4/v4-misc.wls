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
(* v4-misc.wls t SECTIONS -- reviewer v-rev4: NUMERICAL stress tests (not a proof) of the remaining stored bounds, on the exact fibre.
   SECTIONS is a comma-free string of letters:
     N  node chart (d3-node N3): at |w3| = e^{-t/2}/4, e^{-t/2}/2, e^{-t/2}, 1, 4, e^t/64, e^t/16 and all phases: |Delta_C| <= DeltaBar(|w3|),
        |L - L0| <= LBar(|w3|), with lambda_C from the RAW orbit sum S_3 (the other six raw equations verified), Delta_C = lambda_C - (1 - w3)(1 - Q3/w3),
        L - L0 = Log(w2 w4 w7/(sigma_2 sigma_4 sigma_7)) in the chart labelling (e3, f4, g2 the smallest roots of their arms).
     W  the two alpha_3-wall points of the node chart (N5): |zeta -+ 1| <= Keta e^{-t}, and d lambda_C/d w3 = 0 there.
     U  the upper root (N2): |w3 + lambda_C| <= nu(|lambda_C|) at |lambda_C| = 2 and = e^{t/2} (1.000343); N2(c) at |lambda_C| = 4, 10.
     T  the threshold forms of E4&E5 and E5&E6 at their pointwise extreme points.
     C  the Cauchy bounds: |d theta/d log lambda| <= 2 ThetaC (E2&E1, p1, p7), <= 2 thetaBound (E4&E5, E5&E6), <= 2 Theta(y e^{-1/2}) (p6),
        at the ends of the usable ranges. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/v4lib.wl"];
argv = Rest[$ScriptCommandLine];
tArg = ToExpression[argv[[1]]]; secs = Characters[argv[[2]]];
precT = Which[tArg <= 12, 110, tArg <= 16, 150, True, 220];
Print["v4-misc.wls  ", DateString[], "   t = ", tArg, "   sections ", secs, "   prec ", precT, "   (NUMERICAL stress test, not a proof)"];
setT[tArg, precT];
ep0 = N[Exp[-tArg/2], 60]; dl0 = ep0^2;
gold[f_, a0_, b0_, n_] := Module[{a = a0, b = b0, g = (Sqrt[5] - 1)/2, c, d, fc, fd},
   c = b - g (b - a); d = a + g (b - a); fc = f[c]; fd = f[d];
   Do[If[fc >= fd, b = d; d = c; fd = fc; c = b - g (b - a); fc = f[c], a = c; c = d; fc = fd; d = a + g (b - a); fd = f[d]], {n}];
   If[fc >= fd, {c, fc}, {d, fd}]];
(* worst phase: grid of n, then golden refinement *)
worst[f_, n_, ng_] := Module[{grid = Table[{ph, f[ph]}, {ph, Table[N[2 Pi (j + 1/7)/n, prec], {j, 0, n - 1}]}], ph0},
   ph0 = MaximalBy[grid, #[[2]] &][[1, 1]];
   gold[f, ph0 - 2 Pi/n, ph0 + 2 Pi/n, ng]];

(* ---------------- node chart points, parametrised by w3 ---------------- *)
baseAtW3[w30_] := fixedP[Module[{w3 = SetPrecision[w30, prec + 20], u = ConstantArray[SetPrecision[1, prec + 20], 6], un, it = 0, err = 1},
   While[err > 10^-(prec + 10) && it < 600, un = sigN[[eqIdx]] - (RtF @@ Join[u, {1/w3}])[[eqIdx]]; err = Max[Abs[un - u]]; u = un; it++];
   u]];
(* raw = False: lambda_C from the Levi node equation (scanning); raw = True: the w-vector polished on the six RAW equations i != 3 with w3
   fixed, and lambda_C = sigma_3 - S_3 from the RAW orbit sum (verification at the worst points) *)
nodePoint[w30_, raw_: False] := fixedP[Module[{w3 = SetPrecision[w30, prec + 20], u, rt, e, f, g, w, nw, lC, dC, Lm, def = 0},
   u = baseAtW3[w3];
   rt = armRootsLevi[<|"u" -> u, "w3" -> w3|>];
   e = SortBy[rt["e"], -Abs[#] &]; f = SortBy[rt["f"], -Abs[#] &]; g = SortBy[rt["g"], -Abs[#] &];
   w = wFromRoots[e, f, g, w3];
   If[raw, nw = newtonRaw6[w]; w = nw["w"]; def = nw["defect"]; lC = sigN[[3]] - nw["S3"],
    lC = sigN[[3]] - w3 - (RtF @@ Join[u, {1/w3}])[[3]]];
   dC = lC - (1 - w3) (1 - Qn[[3]]/w3);
   Lm = Log[w[[2]] w[[4]] w[[7]]/(sigN[[2]] sigN[[4]] sigN[[7]])];
   <|"w" -> w, "lC" -> lC, "dC" -> dC, "Lm" -> Lm, "defect" -> def|>]];
DeltaBarF[z_] := N[dat["C"]["Theta"]["DeltaBar"] /. {Global`ep -> ep0, Global`zz -> z}, 40];
LBarF[z_] := N[dat["C"]["Theta"]["LBar"] /. {Global`ep -> ep0, Global`zz -> z}, 40];

If[MemberQ[secs, "N"],
 section["N  the node chart: |Delta_C| <= DeltaBar(|w3|), |L - L0| <= LBar(|w3|), lambda_C from the raw orbit sum"];
 Module[{zs = {ep0/4, ep0/2, ep0, 1, 4, 1/(64 dl0), 1/(16 dl0)}, okD = True, okL = True, okDef = True, mxD = 0, mxL = 0, mxDef = 0},
  Do[Module[{fD, fL, rD, rL, pD, pL, vD, vL},
     fD = Function[ph, Abs[nodePoint[N[z Exp[I ph], prec + 40]]["dC"]]/DeltaBarF[z]];
     fL = Function[ph, Abs[nodePoint[N[z Exp[I ph], prec + 40]]["Lm"]]/LBarF[z]];
     rD = worst[fD, 24, 26]; rL = worst[fL, 24, 26];
     pD = nodePoint[N[z Exp[I rD[[1]]], prec + 40], True]; pL = nodePoint[N[z Exp[I rL[[1]]], prec + 40], True];
     vD = Abs[pD["dC"]]/DeltaBarF[z]; vL = Abs[pL["Lm"]]/LBarF[z];
     mxDef = Max[mxDef, pD["defect"], pL["defect"]];
     mxD = Max[mxD, rD[[2]], vD]; mxL = Max[mxL, rL[[2]], vL];
     Print["  |w3| = ", sf[z], " (", If[z == ep0/4, "e^{-t/2}/4", If[z == 1/(16 dl0), "e^t/16", ""]], "):  max |Delta_C|/DeltaBar = ", nf[rD[[2]], 10], " (raw ", nf[vD, 10], "; arg w3 ", nf[rD[[1]], 6],
      ")   max |L - L0|/LBar = ", nf[rL[[2]], 10], " (raw ", nf[vL, 10], "; arg w3 ", nf[rL[[1]], 6], ")   DeltaBar ", sf[DeltaBarF[z]], "  LBar ", sf[LBarF[z]],
      "   raw defects ", sf[pD["defect"]], ", ", sf[pL["defect"]]]], {z, zs}];
  chk["SANITY (node): |Delta_C| <= DeltaBar(|w3|) at the worst phase of every |w3| on the sheet, from e^{-t/2}/4 to e^t/16 (max ratio " <> nf[mxD, 10] <> ")", mxD <= 1];
  chk["SANITY (node): |L - L0| <= LBar(|w3|) likewise (max ratio " <> nf[mxL, 10] <> ")", mxL <= 1];
  chk["SANITY (node): at every worst point the six RAW orbit-sum equations i != 3 hold after the polish (max relative defect " <> sf[mxDef] <>
    "), and the ratios recomputed with lambda_C from the raw S_3 are the ones above", mxDef < 10^-(prec - 30)];
  Module[{pt = nodePoint[N[ep0 Exp[I 3/10], prec + 40]], dCw},
   dCw = pt["lC"] - (1 - pt["w"][[3]]) (1 - 0 Qn[[3]]/pt["w"][[3]]) - 0;
   dCw = pt["lC"] - (1 - pt["w"][[3]]);
   ctrl["the wrong C model lambda_C = 1 - w3 (without the Q3 terms) violates DeltaBar at |w3| = e^{-t/2} (ratio " <> nf[Abs[dCw]/DeltaBarF[ep0], 6] <> ")",
    Abs[dCw] > DeltaBarF[ep0]]]]];

If[MemberQ[secs, "W"],
 section["W  the alpha_3-wall points of the node chart: |zeta -+ 1| <= Keta e^{-t}, Keta = 1.08008 (d3-node N5)"];
 Module[{rr = N[Exp[I Pi/12 - tArg/2], prec + 40], Keta = dat["C"]["criticalPoints"]["Keta"], okW = True},
  Do[Module[{w3, gfun, it = 0, step = 1, h = 10^-(prec/3), z, dlam, w3a, gv},
     (* the whole Newton runs in fixed precision (significance arithmetic would erode the difference quotients) *)
     fixedP[
      w3 = SetPrecision[sg rr, prec + 20];
      gfun[x_] := Module[{pt = nodePoint[x]}, Log[x^2/(Qn[[3]] pt["w"][[2]] pt["w"][[4]] pt["w"][[7]])]];
      While[it < 40 && Abs[step] > 10^-(prec - 20) Abs[w3],
       gv = gfun[w3]; step = gv/((gfun[w3 + h w3] - gfun[w3 - h w3])/(2 h w3)); w3 = w3 - step; it++];
      z = w3/rr;
      dlam = (nodePoint[w3 (1 + h)]["lC"] - nodePoint[w3 (1 - h)]["lC"])/(2 h w3)];
     Print["  wall point near zeta = ", sg, ": Newton its ", it, ", |zeta - (", sg, ")| = ", sf[Abs[z - sg]], " = ", nf[Abs[z - sg] Exp[tArg], 8],
      " e^{-t} (bound Keta = ", nf[Keta, 8], ");  |d lambda_C/d w3| there = ", sf[Abs[dlam]]];
     If[! TrueQ[Abs[z - sg] <= Keta Exp[-tArg] && Abs[dlam] < 10^-20], okW = False]], {sg, {1, -1}}];
  chk["SANITY (node): each alpha_3-wall point satisfies |zeta -+ 1| <= Keta e^{-t} and is a critical point of lambda_C(w3) (|d lambda_C/d w3| < 1e-20)", okW]]];

If[MemberQ[secs, "U"],
 section["U  the upper root: |w3 + lambda_C| <= nu(|lambda_C|) (N2(b)); |dlog w3/dlog lambda_C - 1| <= Kw/|lambda_C| (N2(c))"];
 Module[{nuF, okU = True, Kw = dat["base"]["upperRoot"]["Kw"]},
  nuF[LLv_] := N[dat["base"]["upperRoot"]["nuOf"] /. {Global`ep -> ep0, Global`LL -> LLv}, 40];
  Do[Module[{f, r},
     f = Function[ph, pointAt[N[LLv Exp[I ph], prec + 40], False]["nodeDev"]/nuF[LLv]];
     r = worst[f, 32, 30];
     Print["  |lambda_C| = ", sf[LLv], ": max |w3 + lambda_C| = ", nf[r[[2]] nuF[LLv], 12], " against nu = ", nf[nuF[LLv], 12], "  (ratio ", nf[r[[2]], 12], ")"];
     If[! TrueQ[r[[2]] <= 1], okU = False]], {LLv, {2, 3, N[Exp[tArg/2], 40]}}];
  Module[{r = worst[Function[ph, pointAt[N[Exp[tArg/2 + I ph], prec + 40], False]["nodeDev"]], 32, 30][[2]]},
   Print["  |lambda_C| = e^{t/2}: max |w3 + lambda_C| = ", nf[r, 12], "  against 1.000343 (and E6's 1.00035)"];
   If[! TrueQ[r <= 1000343/1000000], okU = False]];
  Do[Module[{f, r, h = 10^-20},
     f = Function[ph, Module[{lC = N[LLv Exp[I ph], prec + 40], wp, wm},
        wp = pointAt[lC Exp[h], False]["w"][[3]]; wm = pointAt[lC Exp[-h], False]["w"][[3]];
        Abs[(Log[wp] - Log[wm])/(2 h) - 1] LLv/Kw]];
     r = worst[f, 32, 26];
     Print["  |lambda_C| = ", LLv, ": max |dlog w3/dlog lambda_C - 1| |lambda_C|/Kw = ", nf[r[[2]], 10]];
     If[! TrueQ[r[[2]] <= 1], okU = False]], {LLv, {4, 10}}];
  chk["SANITY (upper root): nu(2), nu(3), nu(e^{t/2}), 1.000343 and the derivative bound Kw/|lambda_C| (|lambda_C| = 4, 10) hold at the worst phases", okU];
  ctrl["the bound |w3 + lambda_C| <= 1 (nu0 = 1) is violated at |lambda_C| = 2 (the control of d3-node)",
   worst[Function[ph, pointAt[N[2 Exp[I ph], prec + 40], False]["nodeDev"]], 32, 10][[2]] > 1]]];

If[MemberQ[secs, "T"],
 section["T  the threshold forms (d3-quart 4.2) at their pointwise extreme points"];
 Module[{cases, okT = True},
  (* {name, chart key for theta, the level as a function of t, the Theta DAG, the certified thetaBound of the threshold region} *)
  (* the threshold regions are {off >= s1, ...} (upper) and {off <= s0, ...} (lower), s1, s0 the widened Tier-X ends; a corner point is tested
     only if it lies in its region at this t (the upper E4&E5 regions are empty at t = 8: they start at t = 9.46 (K = 1/4), 16.8 (K = 1/8)) *)
  cases = {
    {"E4&E5 lower K = 1/3: |lambda_C| = 3 e^{-1/2}", "E4E5X", 102 + Log[3 Exp[-1/2]]/tt, dat["E4E5"]["thresholdEnds"]["lo1/3"]["thetaBound"], {"lo", 104 - 61/32}},
    {"E4&E5 lower K = 1/8: |lambda_C| = 8 e^{-1/2}", "E4E5X", 102 + Log[8 Exp[-1/2]]/tt, dat["E4E5"]["thresholdEnds"]["lo1/8"]["thetaBound"], {"lo", 104 - 61/32}},
    {"E4&E5 upper K = 1/4: delta^3 |lambda| = e^{1/2}/4", "E4E5X", 107 + Log[Exp[1/2]/4]/tt, dat["E4E5"]["thresholdEnds"]["hi1/4"]["thetaBound"], {"hi", 104 + 93/32}},
    {"E4&E5 upper K = 1/8: delta^3 |lambda| = e^{1/2}/8", "E4E5X", 107 + Log[Exp[1/2]/8]/tt, dat["E4E5"]["thresholdEnds"]["hi1/8"]["thetaBound"], {"hi", 104 + 93/32}},
    {"E5&E6 lower K = 1/3: |lambda_E4E5| = 3 e^{-1/2}", "E5E6X", 104 + Log[3 Exp[-1/2]]/tt, dat["E5E6"]["thresholdEnds"]["lo1/3"]["thetaBound"], {"lo", 110 - 379/64}},
    {"E5&E6 upper K = 1/5, r = 1/2: X = e^{1/2}/5", "E5E6X", 114 + Log[Exp[1/2]/5]/tt, dat["E5E6"]["thresholdEnds"]["hi1/5r1/2"]["thetaBound"], {"hi", 110 + 241/64}},
    {"E5&E6 upper K = 1/4, r = 1/4: X = e^{1/4}/4", "E5E6X", 114 + Log[Exp[1/4]/4]/tt, dat["E5E6"]["thresholdEnds"]["hi1/4r1/4"]["thetaBound"], {"hi", 110 + 241/64}}};
  nTested = 0;
  Do[Module[{nm = cs[[1]], k = cs[[2]], L = N[cs[[3]], prec + 40], tb = cs[[4]], cn, f, r, pt, lam, thPr, thMin, ThV},
     cn = cornerOf[k];
     If[! TrueQ[If[cs[[5, 1]] === "hi", L >= cs[[5, 2]], L <= cs[[5, 2]]]],
      Print["  ", nm, ": the region is empty or does not contain the corner point at t = ", tt, " (level ", nf[L, 8], " vs the fixed end ", nf[cs[[5, 2]], 8], "): not tested at this t"];
      Continue[]];
     nTested++;
     f = Function[ph, Module[{p = pointAt[N[Exp[(L - 102) tt + I ph], prec + 40], False], lm, th},
        lm = MpN[cn] p["lC"]; th = thetaOf[p, cn];
        Min[Abs[th + 2 Pi I #] & /@ {-2, -1, 0, 1, 2}]/ThetaOf[thetaKey[k]][Abs[lm], N[Exp[-tt], 40]]]];
     r = worst[f, 24, 24];
     pt = pointAt[N[Exp[(L - 102) tt + I r[[1]]], prec + 40], True];
     lam = MpN[cn] pt["lC"]; thPr = Abs[thetaOf[pt, cn]]; ThV = ThetaOf[thetaKey[k]][Abs[lam], N[Exp[-tt], 40]];
     Print["  ", nm, "  (level ", nf[L, 10], "): max over phases of min_k |theta + 2 pi i k|/Theta = ", nf[r[[2]], 10], ";  Theta there ", nf[ThV, 8],
      ", certified region bound ", nf[tb, 8], "  (Theta - bound = ", sf[ThV - tb], "; ratio <= 1: ", TrueQ[r[[2]] <= 1], ")", ";  |principal theta| ", nf[thPr, 8], ";  raw defect ", sf[pt["newton"]["defect"]]];
     If[! TrueQ[r[[2]] <= 1 && ThV <= tb], okT = False]], {cs, cases}];
  chk["SANITY (threshold forms): at every corner point inside its region (" <> ToString[nTested] <> " tested) the true theta (up to 2 pi i Z) is below the pointwise majorant, which is below the certified region bound", okT && nTested > 0]]];

If[MemberQ[secs, "C"],
 section["C  Cauchy bounds at the ends of the usable ranges: |d theta/d log lambda| against 2 x (the stored Cauchy majorant)"];
 Module[{h = 10^-25, okC = True, cases, mxC = 0},
  dTheta[lC_, cn_] := (thetaOf[pointAt[lC Exp[h], False], cn] - thetaOf[pointAt[lC Exp[-h], False], cn])/(2 h);
  cases = {
    {"E2E1", 103 + dat["E2E1"]["range"][[1]], Function[{y}, N[dat["E2E1"]["ThetaC"][y, N[Exp[-tt], 40]], 40]]},
    {"E2E1", 103 + dat["E2E1"]["range"][[2]], Function[{y}, N[dat["E2E1"]["ThetaC"][y, N[Exp[-tt], 40]], 40]]},
    {"p1", 105 + dat["p1"]["range"][[1]], Function[{y}, N[dat["p1"]["ThetaC"][y, N[Exp[-tt], 40]], 40]]},
    {"p7", 107 + dat["p7"]["range"][[1]], Function[{y}, N[dat["p7"]["ThetaC"][y, N[Exp[-tt], 40]], 40]]},
    {"E4E5X", 104 + dat["E4E5"]["range"][[1]], Function[{y}, N[dat["E4E5"]["thetaBound"], 40]]},
    {"E4E5X", 104 + dat["E4E5"]["range"][[2]], Function[{y}, N[dat["E4E5"]["thetaBound"], 40]]},
    {"E5E6X", 110 + dat["E5E6"]["range"][[1]], Function[{y}, N[dat["E5E6"]["thetaBound"], 40]]},
    {"E5E6X", 110 + dat["E5E6"]["range"][[2]], Function[{y}, N[dat["E5E6"]["thetaBound"], 40]]},
    {"p6", 122 + dat["p6"]["range"]["cauchy"][[1]], Function[{y}, N[dat["p6"]["Theta"][y Exp[-1/2], N[Exp[-tt], 40]], 40]]}};
  Do[Module[{k = cs[[1]], L = cs[[2]], cn, f, r},
     cn = cornerOf[k];
     f = Function[ph, Module[{lC = N[Exp[(L - 102) tt + I ph], prec + 40]}, Abs[dTheta[lC, cn]]/(2 cs[[3]][Abs[MpN[cn] lC]])]];
     r = worst[f, 24, 20];
     mxC = Max[mxC, r[[2]]];
     Print["  ", StringPadRight[k, 6], " at the usable-range end L = ", nf[L, 10], ": max |d theta/d log lambda| / (2 ThetaC) = ", nf[r[[2]], 8]];
     If[! TrueQ[r[[2]] <= 1], okC = False]], {cs, cases}];
  chk["SANITY (Cauchy): the first-derivative Cauchy bound holds at every usable-range end at the worst phase (max ratio " <> nf[mxC, 8] <> ")", okC]]];
summaryExit[];
