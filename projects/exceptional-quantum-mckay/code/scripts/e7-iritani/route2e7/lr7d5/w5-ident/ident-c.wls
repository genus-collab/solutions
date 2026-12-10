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
(* ident-c.wls -- agent w5-ident, 8 Oct 2026.  NUMERICAL SANITY CHECK (NOT PART OF ANY PROOF) of the certificate ident-b.wls:
   at true upper-sheet fibre points (the exact Levi form, the base system and the node equation iterated at 60 digits by the sanity
   functions of d3q-lib.wl), on the lines L = 103 + 1/2 (I1) and L = 105 (I2), t = 8 and 12, six heights each:
     - the chart identities lamEx = lambda e^theta (E2&E1, p1 from LR7D4/d3-a12's formulas; E4&E5, E5&E6 from d3-quart's numE45/numE56);
     - the root labelled v+ by the lower chart and the root labelled v2 by the upper chart are the same root of the arm polynomial
       (v- and v3 likewise), with the labels read exactly as in ident-b: v+ = 1/2 + e^{(ell_p + theta)/2} (1 + 1/(4 lamEx))^{1/2},
       v2 = the fixed point of m (1 - v)^{-1/2}, m = e^{(ell_p + theta)/2};
     - the ratios to U lie inside the certified discs of ident-b (rA, rB).
   Controls: the v- root of the lower chart is far from the v2 root of the upper chart; on the lift ell + 2 pi i the label v+ of the lower
   chart is the root that was v- on ell (the labels depend on the lift, as they must). *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-lib.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "ident-lib.wl"}]];
Print["ident-c.wls  ", DateString[], "   (numerical sanity check, not a proof)"];
prec = 60;
cornerPh = <|"C" -> -67/12, "E2&E1" -> -137/24, "p1" -> -47/8, "E4&E5" -> -137/24, "E5&E6" -> -47/8|>;
cornerLv = <|"C" -> 102, "E2&E1" -> 103, "p1" -> 105, "E4&E5" -> 104, "E5&E6" -> 110|>;
(* the certified radii printed by ident-b.wls (logs/ident-b.log), rounded up *)
rAI1 = 1138/10000; rBI1 = 734/10000; rAI2 = 93/10000; rBI2 = 93/10000;
heights = {0, 3/10, 17/10, -12/5, 41/7, -7/3};
ellP[ell_, nm_, t_] := ell - (cornerLv[nm] t + I Pi cornerPh[nm]);
fixV[m_] := Module[{v = m}, Do[v = m (1 - v)^(-1/2), {300}]; v];
relErr[a_, b_] := Abs[a - b]/Max[Abs[b], 10^-200];

(* ---------------- (I1): the cubic arm at L = 103 + 1/2 ---------------- *)
caseI1[t_, Y_] := Module[{env, ell, lC, nb, B, w3, Q, a1, a2, al, be, rts, vB, lE, lP, lamE, lamP, thE, thP, vp, vm, e2E, e3E, sA, c, lamExP, m, v2, v3, rho, rho3, U, eRoots, ellE, ellPP},
   env = numEnv[t, prec]; Q = env["Q"];
   ell = SetPrecision[(103 + 1/2) t + I Pi Y, prec + 20];
   lC = Exp[ellP[ell, "C", t]];
   nb = numBaseNode[env, lC]; B = nb["B"]; w3 = nb["w3"];
   a1 = B[[1]]; a2 = B[[2]];
   al = Q[[1]] a2/a1^2; be = Q[[1]]^2 Q[[2]] w3/a1^3;
   rts = vCub /. NSolve[vCub^3 - vCub^2 + al vCub - be == 0, vCub, WorkingPrecision -> prec];
   eRoots = a1 rts;
   vB = First[SortBy[rts, Abs[# - 1] &]];
   ellE = ellP[ell, "E2&E1", t]; ellPP = ellP[ell, "p1", t];
   lamE = Exp[ellE]; lamP = Exp[ellPP];
   (* E2&E1 chart (d1) *)
   thE = Log[-w3/lC] + Log[a1] - 2 Log[a2] + Log[vB] - 2 Log[1 - be/(al vB)];
   vp = 1/2 + Exp[(ellE + thE)/2] Sqrt[1 + 1/(4 lamE Exp[thE])]; vm = 1 - vp;
   e2E = a1 (1 - vB) vp; e3E = a1 (1 - vB) vm;
   (* p1 chart (d2) *)
   sA = Sqrt[1 - 3 al]; c = (1 - sA)/3; lamExP = (c^2 (1 - 2 c) - be)/sA^3;
   thP = Log[-w3/lC + c^2 (1 - 2 c) a1^3/lamP] - (3/2) Log[(a1 sA)^2];
   m = Exp[(ellPP + thP)/2]; v2 = fixV[m]; v3 = fixV[-m];
   rho = a1 (sA v2 + c); rho3 = a1 (sA v3 + c);
   U = a1 Q[[1]] Exp[ellE/2];
   <|"lamEcons" -> relErr[-be vB^3/(al vB - be)^2, lamE Exp[thE]], "lamPcons" -> relErr[lamExP, lamP Exp[thP]],
     "lamCcons" -> relErr[lamE, Q[[2]] lC], "scaleCons" -> relErr[Exp[ellPP/2], Q[[1]] Exp[ellE/2]],
     "e2isRoot" -> Min[relErr[e2E, #] & /@ eRoots], "e3isRoot" -> Min[relErr[e3E, #] & /@ eRoots],
     "v2eq" -> relErr[rho, e2E], "v3eq" -> relErr[rho3, e3E], "ctrlFar" -> Abs[rho - e3E]/Abs[U],
     "rA" -> Max[Abs[e2E/U - 1], Abs[e3E/U + 1]], "rB" -> Max[Abs[rho/U - 1], Abs[rho3/U + 1]],
     "theta" -> {Abs[thE], Abs[thP]}, "liftSwap" -> Module[{vpL = 1/2 + Exp[(ellE + 2 Pi I + thE)/2] Sqrt[1 + 1/(4 lamE Exp[thE])]},
       relErr[a1 (1 - vB) vpL, e3E]]|>];

(* ---------------- (I2): the quartic arm at L = 105 ---------------- *)
caseI2[t_, Y_] := Module[{env, ell, Q, e45, e56, ell45, ell56, vp, vm, f3, f4, m, v2, v3, rho, rho3, U, B1, us},
   env = numEnv[t, prec]; Q = env["Q"];
   ell = SetPrecision[105 t + I Pi Y, prec + 20];
   ell45 = ellP[ell, "E4&E5", t]; ell56 = ellP[ell, "E5&E6", t];
   e45 = numE45[env, Exp[ell45]]; e56 = numE56[env, Exp[ell56]];
   B1 = e45["B"][[5]];
   vp = 1/2 + Exp[(ell45 + e45["theta"])/2] Sqrt[1 + 1/(4 e45["lamEx"])]; vm = 1 - vp;
   f3 = e45["Sp"] vp; f4 = e45["Sp"] vm;                         (* f/B1 *)
   m = Exp[(ell56 + e56["theta"])/2]; v2 = fixV[m]; v3 = fixV[-m];
   rho = (1 - e56["vB"]) (e56["sp"] v2 + e56["cp"]); rho3 = (1 - e56["vB"]) (e56["sp"] v3 + e56["cp"]);
   U = Q[[5]] e45["al2"] Exp[ell45/2];                               (* U/B1 *)
   <|"lamCcons" -> relErr[e45["lC"], e56["lC"]], "lamEx45" -> relErr[e45["lamEx"], Exp[ell45] Exp[e45["theta"]]],
     "lamEx56" -> relErr[e56["lamEx"], Exp[ell56] Exp[e56["theta"]]], "scaleCons" -> relErr[Exp[ell56/2], Q[[5]] Exp[ell45/2]],
     "f3isRoot" -> Min[relErr[f3, #] & /@ e45["rts"]], "f4isRoot" -> Min[relErr[f4, #] & /@ e45["rts"]],
     "v2eq" -> relErr[rho, f3], "v3eq" -> relErr[rho3, f4], "ctrlFar" -> Abs[rho - f4]/Abs[U],
     "rA" -> Max[Abs[f3/U - 1], Abs[f4/U + 1]], "rB" -> Max[Abs[rho/U - 1], Abs[rho3/U + 1]],
     "theta" -> {Abs[e45["theta"]], Abs[e56["theta"]]},
     "liftSwap" -> relErr[e45["Sp"] (1/2 + Exp[(ell45 + 2 Pi I + e45["theta"])/2] Sqrt[1 + 1/(4 e45["lamEx"])]), f4]|>];

section["C1  (I1) at L = 103 + 1/2: E2&E1 (d1) against p1 (d2), t = 8, 12, six heights"];
resI1 = Flatten[Table[caseI1[t, Y], {t, {8, 12}}, {Y, heights}]];
tol = 10^-40;
Print["    max chart-identity defects: ", N[Max[resI1[[All, #]]], 3] & /@ {"lamEcons", "lamPcons", "lamCcons", "scaleCons"}];
Print["    max root defects (e2, e3 roots; v2 = v+, v3 = v-): ", N[Max[resI1[[All, #]]], 3] & /@ {"e2isRoot", "e3isRoot", "v2eq", "v3eq"}];
Print["    observed max |e/U -+ 1| (lower chart) ", N[Max[resI1[[All, "rA"]]], 5], " against rA = ", N[rAI1, 4], ";  (upper chart) ", N[Max[resI1[[All, "rB"]]], 5],
  " against rB = ", N[rBI1, 4], ";  max |theta| ", N[Max /@ Transpose[resI1[[All, "theta"]]], 4]];
chk["C1: the chart identities lamEx = lambda e^theta (E2&E1 and p1), lambda_E2E1 = Q2 lambda_C and e^{ell_p1/2} = Q1 e^{ell_E2E1/2} hold to 1e-40 at all 12 points",
  Max[Flatten[Values /@ resI1[[All, {"lamEcons", "lamPcons", "lamCcons", "scaleCons"}]]]] < tol];
chk["C1: a1 (1 - vB) v+- are roots of the cubic arm, and the p1 roots of labels v2, v3 ARE the E2&E1 roots of labels v+, v- (to 1e-40) at all 12 points",
  Max[Flatten[Values /@ resI1[[All, {"e2isRoot", "e3isRoot", "v2eq", "v3eq"}]]]] < tol];
chk["C1: the observed ratios lie inside the certified discs of ident-b (|e2/U - 1|, |e3/U + 1| <= rA; |rho/U - 1|, |rho3/U + 1| <= rB)",
  Max[resI1[[All, "rA"]]] <= rAI1 && Max[resI1[[All, "rB"]]] <= rBI1];
ctrl["C1: the E2&E1 root of label v- is NOT the p1 root of label v2 (distance >= |U| at all 12 points)", Min[resI1[[All, "ctrlFar"]]] >= 1];
ctrl["C1: on the lift ell + 2 pi i the label v+ of E2&E1 gives the root that was v- on ell (to 1e-40): the labels depend on the lift", Max[resI1[[All, "liftSwap"]]] < tol];

section["C2  (I2) at L = 105: E4&E5 (d3) against E5&E6 (d4), t = 8, 12, six heights"];
resI2 = Flatten[Table[caseI2[t, Y], {t, {8, 12}}, {Y, heights}]];
Print["    max chart-identity defects: ", N[Max[resI2[[All, #]]], 3] & /@ {"lamCcons", "lamEx45", "lamEx56", "scaleCons"}];
Print["    max root defects (f3, f4 roots; v2 = v+, v3 = v-): ", N[Max[resI2[[All, #]]], 3] & /@ {"f3isRoot", "f4isRoot", "v2eq", "v3eq"}];
Print["    observed max |f/U -+ 1| (lower chart) ", N[Max[resI2[[All, "rA"]]], 5], " against rA = ", N[rAI2, 4], ";  (upper chart) ", N[Max[resI2[[All, "rB"]]], 5],
  " against rB = ", N[rBI2, 4], ";  max |theta| ", N[Max /@ Transpose[resI2[[All, "theta"]]], 4]];
chk["C2: the chart identities and lambda_C(E4&E5) = lambda_C(E5&E6), e^{ell_E5E6/2} = Q5 e^{ell_E4E5/2} hold to 1e-40 at all 12 points",
  Max[Flatten[Values /@ resI2[[All, {"lamCcons", "lamEx45", "lamEx56", "scaleCons"}]]]] < tol];
chk["C2: Sp v+- are roots of the quartic arm, and the E5&E6 roots of labels v2, v3 ARE the E4&E5 roots of labels v+, v- (to 1e-40) at all 12 points",
  Max[Flatten[Values /@ resI2[[All, {"f3isRoot", "f4isRoot", "v2eq", "v3eq"}]]]] < tol];
chk["C2: the observed ratios lie inside the certified discs of ident-b", Max[resI2[[All, "rA"]]] <= rAI2 && Max[resI2[[All, "rB"]]] <= rBI2];
ctrl["C2: the E4&E5 root of label v- is NOT the E5&E6 root of label v2 (distance >= |U| at all 12 points)", Min[resI2[[All, "ctrlFar"]]] >= 1];
ctrl["C2: on the lift ell + 2 pi i the label v+ of E4&E5 gives the root that was v- on ell (to 1e-40)", Max[resI2[[All, "liftSwap"]]] < tol];

summaryExit[];
