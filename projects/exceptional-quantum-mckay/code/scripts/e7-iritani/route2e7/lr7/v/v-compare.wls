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
(* v-compare.wls -- agent v, task 2: the numerical thimbles T_b (v-thim-run.wls, data/thim-t*-p50-r2.6-n32.m) against the bookkeeping.
   C1 leading terms: rel_b(h, t) = |T_b - sum_e M_be J_e|/|T_b| with J_p = z kappa_p^h, J_1C = z kappa_C^h, J_omega = -x3 kappa_C^h and M from
      v-book.m (= b's table C7); decay rate c from t = 8, 10, 12 (least squares of log rel against t), per label and h.  Pre-registered:
      rel decreases from t = 8 to 10 to 12 at every (b, h), and the fitted c lies in [0.6, 1.4] (the remainder is O(t e^{-t}) relative,
      Lemma P3.2(c) of p3 and lem:E6Iplateau(a)).
   C2 exact J^Z: dev_b(h, t) = |T_b - sum_e M_be J^Z_e|/|T_b| with J^Z_e = J_e (1 + delta_e), J^Z_omega = J_omega (1 + delta_C) + J_1C delta'_C,
      the path series of the instanton corrections computed HERE from the BG product (one-variable recursion, as in p3's Lemma P3.2 (c);
      my own code).  Pre-registered tolerance 1e-15 (the quadrature is designed for ~1e-25).
   C3 the attack, numerically: every altered matrix of v-book.wls B4 (each changes the identity) gives max_b,h rel at t = 12 at least 100
      times the true one, i.e. the numerics see each wrong rule.
   Also: the size of the remainder against t e^{-t} |kappa_C^h| (as E6's Rem_b). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
myDir = DirectoryName[First[$ScriptCommandLine]];
proj = Global`pkgVProj;
args = Rest[$ScriptCommandLine];
pattern = If[Length[args] >= 1, args[[1]], "-p50-r2.6-n32"];
Print["v-compare.wls  ", DateString[], "  data pattern *", pattern];
gd = Association[Global`pkgGet[proj <> "/scripts/data/e7/e7-group-data.m"]]; Cart = gd["Cart"]; marks = gd["marks"]; posR = gd["posRoots"];
dd = {1, 1, 1, 2, 3, 4, 5}; Cinv = Inverse[Cart];
fx = Global`pkgGet[proj <> "/work/eki/data/e7lg-fix.m"]; lamP = "lamP" /. fx; lamC = "lamC" /. fx;
bk = Global`pkgGet[FileNameJoin[{myDir, "data", "v-book.m"}]];
order = bk["order"]; rows = bk["rows"];
files = Global`pkgFileNames["thim-t*" <> pattern <> ".m", FileNameJoin[{myDir, "data"}]];
res = Flatten[(Global`pkgGet[#]["results"]) & /@ files];
Print["  ", Length[files], " data files, ", Length[res], " thimbles: ", Sort[{#["label"], #["t"]} & /@ res]];
tList = Union[#["t"] & /@ res]; hs = res[[1]]["hs"];
chk["every label has a thimble at every t in " <> ToString[tList] <> " (same h list)", AllTrue[order, Function[b, AllTrue[tList, Function[t, Count[res, r_ /; r["label"] === b && r["t"] == t] == 1]]]] &&
   AllTrue[res, #["hs"] === hs &]];
Tof[b_, t_] := SelectFirst[res, #["label"] === b && #["t"] == t &]["T"];
prec = 40;

(* columns (E2&E1, p1, E4&E5, E5&E6, p6, p7, 1C, omega); levels and phases from <lambda_e/2, X(t)> computed from lamP, lamC *)
xiv = -2 Pi I marks/48;
levPh = Table[{lam . dd/2, Im[lam . xiv/2]/Pi}, {lam, Join[lamP, {lamC}]}];
Print["  levels/phases from lamP, lamC: ", levPh];
chk["levels (103, 105, 104, 110, 122, 107; 102) and phases/pi (-137/24, -47/8, -137/24, -47/8, -6, -17/3; -67/12) from e7lg-fix.m",
  levPh === {{103, -137/24}, {105, -47/8}, {104, -137/24}, {110, -47/8}, {122, -6}, {107, -17/3}, {102, -67/12}}];
Gp[h_] := {Gamma[h] Gamma[-2 h]/Gamma[-h], Gamma[2 h] Gamma[-3 h]/Gamma[-h], Gamma[h] Gamma[-2 h]/Gamma[-h], Gamma[2 h] Gamma[-3 h]/Gamma[-h], Gamma[3 h] Gamma[-4 h]/Gamma[-h], Gamma[h] Gamma[-2 h]/Gamma[-h]};
Jlead[h_, t_] := Module[{z = 2/h, kap = Table[Exp[h (levPh[[e, 1]] t + I Pi levPh[[e, 2]])], {e, 7}]},
   Join[z kap, {-(t - I Pi/6) kap[[7]]}]];
Mrow[r_, h_] := Module[{q = Exp[I Pi h], z = 2/h, W, R, rr = r /. qq -> Exp[I Pi h]},
   W = -(rr[[7]] + rr[[8]]); R = 2 I rr[[8]];
   Join[Table[rr[[p]] Gp[h][[p]]/z, {p, 6}], {(2 W HarmonicNumber[-1 - h] + Pi R)/z, W}]];

(* ---------------------------------------------------------------- the instanton path series (my implementation) ---------------------------------------------------------------- *)
nTop = 24;
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
Cm0 = Table[Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, 7}];
     Do[m[[b + 1, 1]] = -48 Cart[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, g] g[[c]], {g, posR}], {c, 7}], {b, 7}]; m], {a, 7}];
Kd0 = Sum[dd[[j]] Sum[Cinv[[j, a]] Cm0[[a]], {a, 7}], {j, 7}];
Gm[g_] := Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[b + 1, c + 1]] = (Cart . g)[[b]] g[[c]], {b, 7}, {c, 7}]; m];
GmL = Gm /@ posR; gdl = (# . dd) & /@ posR; gml = (# . marks) & /@ posR;
Dyn = Join[Table[Cart . lamP[[e]], {e, 6}], {Cart . lamC}];
colVec = Table[Prepend[Dyn[[e]], 1], {e, 7}]; omVec = Prepend[-Cart[[3]], 0];
(* check of the leading solutions: v(J_e) = kappa (1, D_e) is an eigenvector structure of K_d(0): Kd0 . (1, D_e) = (<lambda_e,d>/2 ... ) *)
pathSeries[h0_] := Module[{hv = SetPrecision[h0, 60], Kdm, M0, P, P0 = IdentityMatrix[8]},
   Kdm = Table[Sum[If[Mod[m, gdl[[i]]] == 0, 2 gdl[[i]] Exp[2 Pi I (m/gdl[[i]]) gml[[i]]/48] GmL[[i]], 0], {i, 63}], {m, nTop}];
   M0 = N[(hv/2) (KroneckerProduct[Kd0, IdentityMatrix[8]] - KroneckerProduct[IdentityMatrix[8], Transpose[Kd0]]), 60];
   P = Table[0, {nTop}];
   Do[Module[{rhs = (hv/2) (Kdm[[n]] . P0 + Sum[Kdm[[m]] . P[[n - m]], {m, 1, n - 1}])}, P[[n]] = Partition[LinearSolve[-n IdentityMatrix[64] - M0, Flatten[N[rhs, 60]]], 8]], {n, nTop}];
   Table[Join[Table[P[[n]][[1]] . colVec[[e]], {e, 7}], {P[[n]][[1]] . omVec}], {n, nTop}]];
section["the instanton path series (BG product, one-variable recursion), my implementation"];
ser = Association[Table[h -> pathSeries[h], {h, hs}]];
Print["  path series to n = ", nTop, " at the four h", tm[]];
(* checks against p3's lemma P3.2 (f): leading coefficients e^{-n_e t} with n = (1,1,2,3,4,5; 1, 1) *)
Module[{h = hs[[2]], s, nE = {1, 1, 2, 3, 4, 5, 1, 1}, lead},
  s = ser[h];
  lead = {2 h^2 Exp[I Pi/8]/(1 - h) - h^2 Exp[I Pi/12]/(1 + 2 h), 3 h^2 Exp[I Pi/12]/(1 - 2 h), 2 h^2 Exp[I Pi/8]/(1 - h), 3 h^2 Exp[I Pi/12]/(1 - 2 h),
    4 h^2 Exp[I Pi/24]/(1 - 3 h), 2 h^2 Exp[I Pi/12]/(1 - h), h^2 Exp[I Pi/6], -h^2 (1 + h) Exp[I Pi/6] + h^2 Exp[I Pi/8]/(2 (1 + h))};
  chk["my path series reproduces p3's first instanton orders and coefficients (Lemma P3.2 (e3), (f)) at h = " <> ToString[h, InputForm],
   AllTrue[Range[8], Function[e, Max[Abs[s[[1 ;; nE[[e]] - 1, e]]], 0] < 10^-40 && Abs[s[[nE[[e]], e]] - lead[[e]]] < 10^-40]]];
  ctrl["the same test with the p6 coefficient 4h^2 e^{i pi/24}/(1 - 2h) (a wrong pole) fails", Abs[s[[4, 5]] - 4 h^2 Exp[I Pi/24]/(1 - 2 h)] > 10^-10]];
JZ[h_, t_] := Module[{jl = N[Jlead[SetPrecision[h, 60], SetPrecision[t, 60]], 60], s = ser[h], dl},
   dl = Table[Sum[s[[n, e]] Exp[-n SetPrecision[t, 60]], {n, nTop}], {e, 8}];
   Join[Table[jl[[e]] (1 + dl[[e]]), {e, 7}], {jl[[8]] (1 + dl[[7]]) + jl[[7]] dl[[8]]}]];

section["C1 leading terms and the decay rate; C2 exact J^Z"];
Clear[h];
tab = Table[Module[{b = order[[ib]], h = hs[[ih]], rels, devs, kC, rem},
    rels = Table[Module[{T = SetPrecision[Tof[b, t][[ih]], prec], pred = N[Mrow[rows[[ib]], SetPrecision[h, prec]] . Jlead[SetPrecision[h, prec], t], prec]}, Abs[T - pred]/Abs[T]], {t, tList}];
    devs = Table[Module[{T = SetPrecision[Tof[b, t][[ih]], prec], pred = N[Mrow[rows[[ib]], SetPrecision[h, 60]] . JZ[h, t], prec]}, Abs[T - pred]/Abs[T]], {t, tList}];
    rem = Table[Module[{T = SetPrecision[Tof[b, t][[ih]], prec], pred = N[Mrow[rows[[ib]], SetPrecision[h, prec]] . Jlead[SetPrecision[h, prec], t], prec]},
       Abs[T - pred]/(Abs[Exp[SetPrecision[h, prec] (102 t - I Pi 67/12)]] t Exp[-t])], {t, tList}];
    <|"b" -> b, "h" -> h, "rel" -> rels, "dev" -> devs, "remOverTe" -> rem|>], {ib, 8}, {ih, Length[hs]}];
tab = Flatten[tab];
cfit[r_] := Module[{dat = Transpose[{tList, Log[N[r]]}], ab}, ab = LinearModelFit[dat, x, x]["BestFitParameters"]; -ab[[2]]];
Do[Print["  ", StringPadRight[r["b"], 3], " h = ", StringPadRight[ToString[r["h"], InputForm], 12], " rel(t = ", tList, ") = ", e2 /@ r["rel"], "  c = ", NumberForm[cfit[r["rel"]], 4],
   "  |T - M J^Z|/|T| = ", e2 /@ r["dev"], "  rem/(t e^-t |kappa_C^h|) = ", NumberForm[N[#], 3] & /@ r["remOverTe"]], {r, tab}];
cs = cfit[#["rel"]] & /@ tab;
Print["  fitted decay rates c over all (b, h): min ", NumberForm[Min[cs], 4], ", max ", NumberForm[Max[cs], 4], ", mean ", NumberForm[Mean[cs], 4]];
chk["C1: |T_b - sum_e M_be J_e|/|T_b| decreases from t = 8 to 10 to 12 for every label and h", AllTrue[tab, Greater @@ #["rel"] &]];
chk["C1: the fitted decay rate c (log rel against t, least squares over t = 8, 10, 12) lies in [0.6, 1.4] for every (b, h)", AllTrue[cs, 0.6 <= # <= 1.4 &]];
maxDev = Max[Flatten[#["dev"] & /@ tab]];
Print["  C2: max over (b, h, t) of |T_b - sum_e M_be J^Z_e|/|T_b| = ", e2[maxDev]];
chk["C2: T_b = sum_e M_be J^Z_e (exact J^Z) to 1e-15 relative for every label, h and t (the bookkeeping matrix M is exact)", maxDev < 10^-15];
ctrl["C2: with the instanton corrections dropped (leading terms) the 1e-15 test fails", Min[Flatten[#["rel"] & /@ tab]] > 10^-15];

section["C1b resolution: for each column e, min over (b, h) of |M_be J_e| / |T_b - sum M J| (leading terms), columns with M_be != 0"];
colNames = {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7", "1_C", "omega_C"};
resolOf[ihs_] := Table[Min[Flatten[Table[Module[{h = SetPrecision[hs[[ih]], prec], mr, jl, T, rem},
       mr = Mrow[rows[[ib]], h]; jl = Jlead[h, t]; T = SetPrecision[Tof[order[[ib]], t][[ih]], prec];
       rem = Abs[T - N[mr . jl, prec]];
       If[mr[[e]] == 0, Infinity, Abs[N[mr[[e]] jl[[e]], prec]]/rem]], {ib, 8}, {ih, ihs}]]], {t, tList}, {e, 8}];
resolAll = resolOf[Range[Length[hs]]]; resol3 = resolOf[{1, 2, 3}];
Print["  all four h:"]; Do[Print["  t = ", tList[[it]], ": ", StringRiffle[Table[colNames[[e]] <> " " <> e2[resolAll[[it, e]]], {e, 8}], ",  "]], {it, Length[tList]}];
Print["  the three h with |q| near 1 (-1/30, -1/50 + i/20, -1/25 - i/10):"]; Do[Print["  t = ", tList[[it]], ": ", StringRiffle[Table[colNames[[e]] <> " " <> e2[resol3[[it, e]]], {e, 8}], ",  "]], {it, Length[tList]}];
chk["C1b: at the three h with |q| near 1, at every t every column term exceeds the remainder by a factor > 10 for every label (each entry of M is resolved)", Min[Flatten[resol3]] > 10];

section["C3 the attack, numerically: the altered matrices of v-book.wls B4"];
relTrue12 = Max[#["rel"][[-1]] & /@ tab];
Do[Module[{name = a["name"], rowsA = a["rows"], relA},
   relA = Max[Flatten[Table[Module[{T = SetPrecision[Tof[order[[ib]], Last[tList]][[ih]], prec], pred},
        pred = N[Mrow[rowsA[[ib]], SetPrecision[hs[[ih]], prec]] . Jlead[SetPrecision[hs[[ih]], prec], Last[tList]], prec]; Abs[T - pred]/Abs[T]], {ib, 8}, {ih, Length[hs]}]]];
   ctrl["C3 " <> name <> ": max_b,h |T - M_alt J|/|T| at t = " <> ToString[Last[tList]] <> " is " <> e2[relA] <> " (true M: " <> e2[relTrue12] <> ")", relA > 100 relTrue12]],
  {a, bk["attack"]}];

(* ---------------------------------------------------------------- added after run 1 (logs/v-compare-run1.log) ----------------------------------------------------------------
   Run 1 failed two pre-registered C1 checks and one C3 control, all at h = -1/50 - i (|q| = e^pi): the checks above are kept UNCHANGED (they fail
   again).  The additions below are diagnostics and two further tests; none replaces a failed check.
   D1 the remainder measured against |kappa_C^h| (E6's normalisation of Rem_b, rmk:E6Iboundsnum): rate of |T - M J|/|kappa_C^h| and the ratio
      |T - M J|/(t e^{-t} |kappa_C^h|) at the three t.
   D2 |T_b|/|kappa_C^h| at the three t for the (b, h) of the failed C1 checks.
   C3b the attack with the exact J^Z: |T - M_alt J^Z|/|T| (max over b, h at t = 12) against the true deviation (C2). *)
section["D1 the remainder against |kappa_C^h| (diagnostic)"];
remK = Table[Module[{h = SetPrecision[r["h"], prec]}, Table[Module[{T = SetPrecision[Tof[r["b"], t][[Position[hs, r["h"]][[1, 1]]]], prec]},
       Abs[T - N[Mrow[rows[[Position[order, r["b"]][[1, 1]]]], h] . Jlead[h, t], prec]]/Abs[Exp[h (102 t - I Pi 67/12)]]], {t, tList}]], {r, tab}];
cK = cfit /@ remK;
Do[Print["  ", StringPadRight[tab[[i]]["b"], 3], " h = ", StringPadRight[ToString[tab[[i]]["h"], InputForm], 12], " |T - M J|/|kappa_C^h| = ", e2 /@ remK[[i]],
   "  rate ", NumberForm[cK[[i]], 4], "  ratio to t e^-t: ", NumberForm[N[#], 3] & /@ tab[[i]]["remOverTe"]], {i, Length[tab]}];
Print["  rates of |T - M J|/|kappa_C^h| over all (b, h): min ", NumberForm[Min[cK], 4], ", max ", NumberForm[Max[cK], 4],
  ";  max/min over t of |T - M J|/(t e^-t |kappa_C^h|) per (b, h): up to ", NumberForm[Max[(Max[#] / Min[#]) & /@ (#["remOverTe"] & /@ tab)], 4]];
section["D2 |T_b|/|kappa_C^h| for the (b, h) of the failed C1 checks (diagnostic)"];
Do[Module[{ih = Position[hs, r["h"]][[1, 1]]},
   If[! (Greater @@ r["rel"]) || ! (0.6 <= cfit[r["rel"]] <= 1.4),
    Print["  ", r["b"], " h = ", ToString[r["h"], InputForm], ": |T|/|kappa_C^h| at t = ", tList, " = ",
     e2 /@ Table[Abs[Tof[r["b"], t][[ih]]]/Abs[Exp[SetPrecision[r["h"], prec] (102 t - I Pi 67/12)]], {t, tList}],
     ";  largest column term |M_be J_e|/|kappa_C^h| (column) at t = 12: ",
     Module[{h = SetPrecision[r["h"], prec], terms}, terms = Abs[N[Mrow[rows[[Position[order, r["b"]][[1, 1]]]], h] Jlead[h, 12], prec]]/Abs[Exp[h (102*12 - I Pi 67/12)]];
      {e2[Max[terms]], colNames[[Ordering[terms, -1][[1]]]]}]]]], {r, tab}];
section["C3b the attack with the exact J^Z"];
maxDevTrue12 = Max[#["dev"][[-1]] & /@ tab];
Do[Module[{name = a["name"], rowsA = a["rows"], devA},
   devA = Max[Flatten[Table[Module[{T = SetPrecision[Tof[order[[ib]], Last[tList]][[ih]], prec], pred},
        pred = N[Mrow[rowsA[[ib]], SetPrecision[hs[[ih]], 60]] . JZ[hs[[ih]], Last[tList]], prec]; Abs[T - pred]/Abs[T]], {ib, 8}, {ih, Length[hs]}]]];
   ctrl["C3b " <> name <> ": max_b,h |T - M_alt J^Z|/|T| at t = " <> ToString[Last[tList]] <> " is " <> e2[devA] <> " (true M: " <> e2[maxDevTrue12] <> ")", devA > 10^10 maxDevTrue12]],
  {a, bk["attack"]}];
Global`pkgPut[<|"tab" -> tab, "tList" -> tList, "hs" -> hs, "maxDev" -> maxDev, "cfits" -> cs, "remOverKappaC" -> remK, "ratesKappaC" -> cK|>, FileNameJoin[{myDir, "data", "v-compare" <> pattern <> ".m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
