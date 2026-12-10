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
(* band-a.wls -- agent w5-band: THE EXACT ALGEBRA of the corner-free band of the quartic arm (identities of rational functions,
   exact integer/rational computations; no inequality is decided by floating point).
   A0  inputs: the corner data (scales, levels, varpi) of E5&E6 and p6 from LR7/a1 e7-corners.m; varpi_p6 - varpi_E5E6 = 3 alpha6.
   A1  the deflation: P(vB) = al2 vB^3 (F1(mu) - mu); P = (v - vB)(v^3 - (1 - vB) v^2 + (al2 - vB (1 - vB)) v - bf/vB) when P(vB) = 0;
       the cubic at v = (1 - vB) y = al2 mu y is (al2 mu)^3 (y^3 - y^2 + al' y - be') with al' = (k5 - al2 bh/vB)/(vB mu^2), be' = bh/(vB mu^3).
   A2  the cube-root map: c^3 [(1 + r)^3 - 1 - g (1 + r)^2 + h (1 + r)] = y^3 - y^2 + al' y - be' for y = c (1 + r), g = 1/c, h = al'/c^2, be' = c^3.
   A3  the branch of the small roots: c_k^3 = be' and f_k = B1 al2 mu c_k (1 + r_k) = Q6 E_k W (1 + r_k) (E_k^3 = -lambda, W^3 = (1 + q')/(B1 vB));
       the product relation f1 f2 f3 f4 = -Q6^3 lambda (1 + q'); prod_k (1 + r_k) = 1.
   A4  the quartic-arm coefficients of the split form (LR7/a1 (c)) for all 126 roots: c(gamma) = (a456, b456 - a456, c456 - b456, -c456),
       sum 0, the band slope -c_1/3; the maxima of |c_1| and N_s = |c_2| + |c_3| + |c_4| over the roots.
   A5  the matching identities: (s' ct)^3 = be' - c'^2 (1 - 2 c') for ct^3 = -lamEx; the cube of s' ct_k/c_k; the A2/A3 model fixed-point equations.
   A6  the elementary inequalities used by the majorants (exact binomial-coefficient signs; derivative identities; sample checks).
   Every identity has a control (a perturbed formula that must fail). *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-lib.wl"}]];
Print["band-a.wls  ", DateString[]];
zeroQ[e_] := Together[e] === 0;

section["A0  inputs: corner data"];
Module[{corn = Global`pkgGet[lr7Dir <> "/a1/e7-corners.m"]["corners"], v56, v6},
  Print["  E5&E6: ", Normal[KeyTake[corn["E5&E6"], {"level", "kappaOverKappaC", "lamStar"}]]];
  Print["  p6:    ", Normal[KeyTake[corn["p6"], {"level", "kappaOverKappaC", "lamStar"}]]];
  chk["A0: kappa_{E5&E6} = kappa_C/(Q4 Q5^2), kappa_{p6} = kappa_C/(Q4 Q5^2 Q6^3), levels 110 and 122 (LR7/a1 e7-corners.m)",
   corn["E5&E6"]["kappaOverKappaC"] === 1/(Qv[4] Qv[5]^2) && corn["p6"]["kappaOverKappaC"] === 1/(Qv[4] Qv[5]^2 Qv[6]^3) &&
    corn["E5&E6"]["level"] == 110 && corn["p6"]["level"] == 122];
  chk["A0: hence lambda_p6 = Q6^3 lambda_E56 and ell_p6 = ell_E56 - 3 x6 with Q6 = e^{-x6} (kappa_p6/kappa_E56 = Q6^-3), and |Q6|^3 = delta^12: 122 = 110 + 3 dd_6",
   Together[corn["p6"]["kappaOverKappaC"]/corn["E5&E6"]["kappaOverKappaC"] - 1/Qv[6]^3] === 0 && 110 + 3 dd[[6]] == 122];
  ctrl["A0: kappa_p6/kappa_E56 is not Q6^-2", Together[corn["p6"]["kappaOverKappaC"]/corn["E5&E6"]["kappaOverKappaC"] - 1/Qv[6]^2] =!= 0];
  chk["A0: the levels in the E5&E6 normalisation: |lambda_C| = y delta^-8 (level 102 = 110 - 8) and the band offsets s = L - 110 in [3, 6] for L in [113, 116]",
   dd[[4]] + 2 dd[[5]] == 8 && fw[[3]] . dd == 102];
  chk["A0: lambda*_{E5&E6} = 4/27 and lambda*_{p6} = -27/256", corn["E5&E6"]["lamStar"] == 4/27 && corn["p6"]["lamStar"] == -27/256]];

section["A1  the deflation of the big root"];
(* free symbols: k5, al2, bh, mu (al3 = k5 al2^2, bf = bh al2^3, vB = 1 - al2 mu) *)
Module[{vB = 1 - al2 mu, al3 = k5 al2^2, bf = bh al2^3, P, F1, bhSol, cub, alP, beP},
  P[vv_] := vv^4 - vv^3 + al2 vv^2 - al3 vv + bf;
  F1 = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3;
  chk["A1: P(vB) = al2 vB^3 (F1(mu) - mu) identically (vB = 1 - al2 mu): vB is a root of P iff mu is a fixed point of F1", zeroQ[P[vB] - al2 vB^3 (F1 - mu)]];
  ctrl["A1: with al2 bh in place of al2^2 bh in F1 the identity fails", ! zeroQ[P[vB] - al2 vB^3 ((vB^2 - k5 al2 vB + al2 bh)/vB^3 - mu)]];
  bhSol = (mu vB^3 - vB^2 + k5 al2 vB)/al2^2;                       (* mu = F1(mu) solved for bh *)
  cub[vv_] := vv^3 - (1 - vB) vv^2 + (al2 - vB (1 - vB)) vv - bf/vB;
  chk["A1: at a fixed point, P(v) = (v - vB)(v^3 - (1 - vB) v^2 + (al2 - vB (1 - vB)) v - bf/vB) identically in v",
   zeroQ[(P[v] - (v - vB) cub[v]) /. bh -> bhSol]];
  ctrl["A1: with the cubic coefficient al2 + vB (1 - vB) the factorisation fails", ! zeroQ[(P[v] - (v - vB) (cub[v] + 2 vB (1 - vB) v)) /. bh -> bhSol]];
  alP = (k5 - al2 bh/vB)/(vB mu^2); beP = bh/(vB mu^3);
  chk["A1: at a fixed point, cub(al2 mu y) = (al2 mu)^3 (y^3 - y^2 + al' y - be') with al' = (k5 - al2 bh/vB)/(vB mu^2), be' = bh/(vB mu^3) (1 - vB = al2 mu)",
   zeroQ[(cub[al2 mu yy1] - (al2 mu)^3 (yy1^3 - yy1^2 + alP yy1 - beP)) /. bh -> bhSol]];
  ctrl["A1: with be' = bh/(vB mu^2) the cubic identity fails", ! zeroQ[(cub[al2 mu yy1] - (al2 mu)^3 (yy1^3 - yy1^2 + alP yy1 - bh/(vB mu^2))) /. bh -> bhSol]];
  chk["A1: the definitions al2 = Q6 B2/B1^2, k5 = Q5 B3 B1/B2^2, bh = Q5^2 Q4 w3 B1^2/B2^3 give al3 = Q6^2 Q5 B3/B1^3 and bf = Q6^3 Q5^2 Q4 w3/B1^4 (LR7/a1 (b))",
   zeroQ[(k5 al2^2 - Qv[6]^2 Qv[5] B3/B1^3) /. {k5 -> Qv[5] B3 B1/B2^2, al2 -> Qv[6] B2/B1^2}] &&
    zeroQ[(bh al2^3 - Qv[6]^3 Qv[5]^2 Qv[4] w3/B1^4) /. {bh -> Qv[5]^2 Qv[4] w3 B1^2/B2^3, al2 -> Qv[6] B2/B1^2}]];
  chk["A1: with lambda = Q4 Q5^2 lambda_C and w3 = -lambda_C (1 + qp): Q5^2 Q4 w3 = -lambda (1 + qp), so bh = -lambda (1 + qp) B1^2/B2^3",
   zeroQ[(Qv[5]^2 Qv[4] w3 + lam (1 + qp)) /. {w3 -> -lC (1 + qp), lam -> Qv[4] Qv[5]^2 lC}]];
  ctrl["A1: with lambda = Q4 Q5 lambda_C the relation fails", ! zeroQ[(Qv[5]^2 Qv[4] w3 + lam (1 + qp)) /. {w3 -> -lC (1 + qp), lam -> Qv[4] Qv[5] lC}]];
  (* bh = 0: the deflated root vB0 of v^4 - v^3 + al2 v^2 - al3 v, mu0 = F1 at bh = 0 *)
  chk["A1: at bh = 0, P0(vB) = al2 vB^3 (F1(mu)|_{bh=0} - mu) for P0 = v^4 - v^3 + al2 v^2 - al3 v (the comparison root vB0)",
   zeroQ[(vB^4 - vB^3 + al2 vB^2 - al3 vB) - al2 vB^3 ((F1 /. bh -> 0) - mu)]];
  (* derivatives used in the majorants of the comparison (Fa, Fk, Lmu) *)
  Module[{phi = 1/(1 - aa mu) - kk aa/(1 - aa mu)^2, F1g = ((1 - aa mu)^2 - kk aa (1 - aa mu) + aa^2 bb)/(1 - aa mu)^3},
   chk["A1: dF1/dal2 at bh = 0 is mu/vB^2 - k5/vB^2 - 2 k5 al2 mu/vB^3, dF1/dk5 = -al2/vB^2 (the majorants Fa, Fk)",
    zeroQ[D[phi, aa] - (mu/(1 - aa mu)^2 - kk/(1 - aa mu)^2 - 2 kk aa mu/(1 - aa mu)^3)] && zeroQ[D[phi, kk] + aa/(1 - aa mu)^2] && zeroQ[F1g - (phi + aa^2 bb/(1 - aa mu)^3)]];
   chk["A1: dF1/dmu = al2/vB^2 - 2 k5 al2^2/vB^3 + 3 al2^3 bh/vB^4 (the majorant Lmu)",
    zeroQ[D[F1g, mu] - (aa/(1 - aa mu)^2 - 2 kk aa^2/(1 - aa mu)^3 + 3 aa^3 bb/(1 - aa mu)^4)]];
   ctrl["A1: the coefficient 3 of the bh term of dF1/dmu is not 2", ! zeroQ[D[F1g, mu] - (aa/(1 - aa mu)^2 - 2 kk aa^2/(1 - aa mu)^3 + 2 aa^3 bb/(1 - aa mu)^4)]]]];

section["A2  the cube-root map of the deflated cubic"];
Module[{yv = cc (1 + rr1), gg = 1/cc, hh = alq/cc^2},
  chk["A2: c^3 [(1 + r)^3 - 1 - g (1 + r)^2 + h (1 + r)] = y^3 - y^2 + al' y - be' for y = c (1 + r), g = 1/c, h = al'/c^2, be' = c^3",
   zeroQ[cc^3 ((1 + rr1)^3 - 1 - gg (1 + rr1)^2 + hh (1 + rr1)) - (yv^3 - yv^2 + alq yv - cc^3)]];
  ctrl["A2: with h = al'/c the identity fails", ! zeroQ[cc^3 ((1 + rr1)^3 - 1 - gg (1 + rr1)^2 + (alq/cc) (1 + rr1)) - (yv^3 - yv^2 + alq yv - cc^3)]];
  chk["A2: the derivative of w(r) = g (1 + r)^2 - h (1 + r) is 2 g (1 + r) - h (the Lipschitz majorant of T)",
   zeroQ[D[gg (1 + rr1)^2 - hh (1 + rr1), rr1] - (2 gg (1 + rr1) - hh)]];
  chk["A2: the three cube roots c, c omega, c omega^2 (omega = e^{2 pi i/3}) are pairwise at distance sqrt(3)|c|: |1 - omega|^2 = 3",
   Simplify[Abs[1 - Exp[2 Pi I/3]]^2 == 3] && Simplify[ComplexExpand[(1 - Exp[2 Pi I/3]) (1 - Exp[-2 Pi I/3])]] == 3]];

section["A3  the branch of the small roots and the primitives"];
(* symbols: EE (EE^3 = -lambda), WW (WW^3 = (1 + qp)/(B1 vB)); c_k := EE (B1/(B2 mu)) WW *)
Module[{ck = EE (B1/(B2 mu)) WW, bhv = -lam (1 + qp) B1^2/B2^3, rel},
  rel = {EE^3 -> -lam, WW^3 -> (1 + qp)/(B1 vBs)};
  chk["A3: c_k^3 = be' = bh/(vB mu^3) for c_k = e^{(ell_E56 + i pi (2k+1))/3} (B1/(B2 mu)) ((1 + q')/(B1 vB))^(1/3) and bh = -lambda (1 + q') B1^2/B2^3",
   zeroQ[(Expand[ck^3] /. rel /. vBs -> vBv) - bhv/(vBv mu^3)]];
  ctrl["A3: with B1/(B2 mu)^2 the branch identity fails", ! zeroQ[(Expand[(EE (B1/(B2 mu)^2) WW)^3] /. rel /. vBs -> vBv) - bhv/(vBv mu^3)]];
  chk["A3: f_k = B1 v_k = B1 al2 mu c_k (1 + r_k) = Q6 E_k W (1 + r_k) for al2 = Q6 B2/B1^2",
   zeroQ[B1 (Qv[6] B2/B1^2) mu ck (1 + rk) - Qv[6] EE WW (1 + rk)]];
  chk["A3: hence f_k^3 = -Q6^3 lambda (1 + q') (1 + r_k)^3/(B1 vB) (the three small roots carry the cube roots of -lambda)",
   zeroQ[(Expand[(Qv[6] EE WW (1 + rk))^3] /. rel /. vBs -> vBv) + Qv[6]^3 lam (1 + qp) (1 + rk)^3/(B1 vBv)]];
  (* product relation and prod (1 + r_k) = 1 *)
  chk["A3: f1 f2 f3 f4 = B1^4 bf = Q6^3 Q5^2 Q4 w3 = -Q6^3 lambda (1 + q') (product of the roots of the arm quartic)",
   zeroQ[(B1^4 Qv[6]^3 Qv[5]^2 Qv[4] w3/B1^4 + Qv[6]^3 lam (1 + qp)) /. {w3 -> -lC (1 + qp), lam -> Qv[4] Qv[5]^2 lC}]];
  chk["A3: with y_k = c_k (1 + r_k) the roots of y^3 - y^2 + al' y - be' and c_k = c_0 omega^k: prod c_k = c_0^3 = be' = prod y_k, so prod (1 + r_k) = 1 (Vieta)",
   Simplify[Product[Exp[2 Pi I k/3], {k, 0, 2}] == 1]];
  chk["A3: log f_k = const + ell/3 + E_k with E_k = (1/3) Log(1 + q') - (1/3)(P1 - c0) + Log(1 + r_k), P1 = Log B1 + Log vB: the logarithmic form of f_k = Q6 E_k W (1 + r_k), W^3 = (1 + q')/(B1 vB) (symbolic, on positive reals)",
   Simplify[Log[(1 + qp)/(B1 vBv)]/3 == (Log[1 + qp] - Log[B1] - Log[vBv])/3, qp > -1 && B1 > 0 && vBv > 0]]];

section["A4  the quartic-arm coefficients of the split form (LR7/a1 (c)) over the 126 roots"];
Module[{roots, pos, pair, cof, cofA2, c1s, Nss, NsMax, c1Max, totMax, slopeOK},
  (* positive roots in root coordinates: n >= 0 with n.Cart.n = 2 (simply laced, (alpha_i, alpha_i) = 2) *)
  pos = Select[Tuples[Range[0, 4], 7], (Total[#] > 0 && # . Cart . # == 2) &];
  roots = Join[pos, -pos];
  chk["A4: E7 has 63 positive roots (126 roots), and the highest root is (2,3,4,3,2,1,2) (marks)", Length[pos] == 63 && MemberQ[pos, marks] &&
    AllTrue[pos, AllTrue[marks - #, NonNegative] &]];
  pair[g_] := Cart . g;                                   (* <gamma, alpha_k> = (Cart gamma)_k *)
  cof[g_] := Module[{p = pair[g], a456, b456, c456}, a456 = (3 p[[6]] + 2 p[[5]] + p[[4]])/4; b456 = (p[[6]] + 2 p[[5]] + p[[4]])/2; c456 = (p[[6]] + 2 p[[5]] + 3 p[[4]])/4;
     {a456, b456 - a456, c456 - b456, -c456}];
  cofA2[g_] := Module[{p = pair[g], a = pair[g][[6]], b = pair[g][[5]], c = pair[g][[4]]}, {(3 a + 2 b + c)/4, (-a + 2 b + c)/4, (-a - 2 b + c)/4, -(a + 2 b + 3 c)/4}];
  chk["A4: the coefficients of dlog f_i in a456 dlog(f1/f2) + b456 dlog(f2/f3) + c456 dlog(f3/f4) (LR7/a1 (c)) equal LR7/a2 Lemma A3.2 (e)'s c(gamma) for all 126 roots, and sum to 0",
   AllTrue[roots, (cof[#] == cofA2[#] && Total[cof[#]] == 0) &]];
  chk["A4: alpha6 -> dlog(f1/f2), alpha5 -> dlog(f2/f3), alpha4 -> dlog(f3/f4): c = (1,-1,0,0), (0,1,-1,0), (0,0,1,-1); alpha3 -> (-1/4,-1/4,-1/4,3/4)",
   cof[UnitVector[7, 6]] == {1, -1, 0, 0} && cof[UnitVector[7, 5]] == {0, 1, -1, 0} && cof[UnitVector[7, 4]] == {0, 0, 1, -1} && cof[UnitVector[7, 3]] == {-1/4, -1/4, -1/4, 3/4}];
  ctrl["A4: with a456 = <gamma, (2 a6 + 2 a5 + a4)/4> the alpha6 coefficients are not (1,-1,0,0)", Module[{p = pair[UnitVector[7, 6]]}, (2 p[[6]] + 2 p[[5]] + p[[4]])/4 =!= 1]];
  (* the band slope: f1 slope 0, f2, f3, f4 slope 1/3: sum_i c_i slope_i = (c2 + c3 + c4)/3 = -c1/3 *)
  slopeOK = AllTrue[roots, Module[{c = cof[#]}, c . {0, 1/3, 1/3, 1/3} == -c[[1]]/3] &];
  chk["A4: the tropical slope of the quartic-arm part in the band (110 < L < 122: dlog f1 -> 0, dlog f_{2,3,4} -> 1/3) is -c_1(gamma)/3 for every root", slopeOK];
  c1s = Abs[cof[#][[1]]] & /@ roots; Nss = (Total[Abs[cof[#][[2 ;; 4]]]]) & /@ roots;
  c1Max = Max[c1s]; NsMax = Max[Nss]; totMax = Max[c1s + Nss];
  Print["  max over the 126 roots: |c_1| ", c1Max, ", N_s = |c_2| + |c_3| + |c_4| ", NsMax, ", |c_1| + N_s ", totMax];
  Print["  distribution of N_s: ", Sort[Tally[Nss]]];
  chk["A4: max |c_1| = 1 and max N_s = 2 over the 126 roots (the constants of the forms' bound)", c1Max == 1 && NsMax == 2];
  Global`pkgExport[FileNameJoin[{myDir, "data", "band-coefficients.m"}], <|"c1Max" -> c1Max, "NsMax" -> NsMax, "totMax" -> totMax,
     "coefficients" -> "c(gamma) = (a456, b456 - a456, c456 - b456, -c456), a456 = <gamma,(3a6+2a5+a4)/4>, b456 = <gamma,(a6+2a5+a4)/2>, c456 = <gamma,(a6+2a5+3a4)/4>",
     "table" -> Table[{r, cof[r]}, {r, pos}]|>]];

section["A5  the matching identities"];
Module[{ct, lamExv},
  lamExv = (cpr^2 (1 - 2 cpr) - bep)/spr^3;
  chk["A5: if ct^3 = -lamEx and lamEx = (c'^2 (1 - 2c') - be')/s'^3 then (s' ct)^3 = be' - c'^2 (1 - 2c')", zeroQ[(spr^3 (-lamExv)) - (bep - cpr^2 (1 - 2 cpr))]];
  (* ct_k/c_k = e^{theta/3} (B2 mu/B1) W^-1 with ct_k^3 = -lambda e^theta, c_k = EE (B1/(B2 mu)) WW; cube check *)
  chk["A5: (e^{theta/3} (B2 mu/B1)/W)^3 = (-lambda e^theta)/be' for W^3 = (1 + q')/(B1 vB) and be' = -lambda (1 + q') B1^2/(B2^3 vB mu^3)",
   zeroQ[(eth (B2 mu/B1)^3 (B1 vBv/(1 + qp))) - (-lam eth)/(-lam (1 + qp) B1^2/(B2^3 vBv mu^3))]];
  ctrl["A5: with (B2 mu/B1)^2 the cube check fails", ! zeroQ[(eth (B2 mu/B1)^2 (B1 vBv/(1 + qp))) - (-lam eth)/(-lam (1 + qp) B1^2/(B2^3 vBv mu^3))]];
  chk["A5: the A2 model at the top: u^3 - u^2 + lamEx = 0 iff u^3 (1 - 1/u) = -lamEx (u != 0): the map u -> ct (1 - 1/u)^(-1/3), ct^3 = -lamEx",
   zeroQ[(uu^3 - uu^2 + lamE) - (uu^3 (1 - 1/uu) + lamE)]];
  chk["A5: the A3 model at the bottom: u^4 - u^3 - lam = 0 iff u^3 = -lam/(1 - u): the map u -> m (1 - u)^(-1/3), m^3 = -lam (d3a3-c)",
   zeroQ[(uu^4 - uu^3 - lamE) - (-(1 - uu) (uu^3 + lamE/(1 - uu)))]];
  chk["A5: the Moebius chart: M(u) = S (u + c1)/(1 + c2 u) = S u (1 + c1/u)/(1 + c2 u)", zeroQ[Sv (uu + c1v)/(1 + c2v uu) - Sv uu (1 + c1v/uu)/(1 + c2v uu)]];
  chk["A5: e^{(ell_p6 + i pi (2j+1))/3} = Q6 e^{(ell_E56 + i pi (2j+1))/3} for ell_p6 = ell_E56 - 3 x6 and Q6 = e^{-x6}",
   Simplify[Exp[(le - 3 x6 + I Pi (2 jj + 1))/3] == Exp[-x6] Exp[(le + I Pi (2 jj + 1))/3]]]];

section["A6  elementary inequalities used by the majorants"];
Module[{b13, bm13, ok1, ok2, f1, f2, f3, xs},
  b13 = Table[Binomial[1/3, k], {k, 1, 60}]; bm13 = Table[Binomial[-1/3, k] (-1)^k, {k, 1, 60}];
  ok1 = AllTrue[Range[60], (-1)^(# - 1) b13[[#]] >= 0 &];
  ok2 = AllTrue[bm13, # > 0 &];
  chk["A6: the coefficients of (1 + z)^(1/3) alternate in sign after the constant ((-1)^(k-1) binom(1/3, k) >= 0, k <= 60; in general binom(1/3,k) = (1/3)(1/3 - 1)..(1/3 - k + 1)/k!),"
     <> " so |(1 + w)^(1/3) - 1| <= 1 - (1 - |w|)^(1/3); those of (1 - z)^(-1/3) are positive, so |(1 - z)^(-1/3) - 1| <= (1 - |z|)^(-1/3) - 1", ok1 && ok2];
  (* phi1(x) = x/(3(1 - x)) - 1 + (1 - x)^(1/3) >= 0: phi1(0) = 0 and phi1' = (1/3)((1 - x)^-2 - (1 - x)^(-2/3)) >= 0 *)
  f1 = x/(3 (1 - x)) - 1 + (1 - x)^(1/3);
  chk["A6: d/dx [x/(3(1 - x)) - 1 + (1 - x)^(1/3)] = (1/3)((1 - x)^-2 - (1 - x)^(-2/3)) (>= 0 on [0, 1)), value 0 at 0: so 1 - (1 - x)^(1/3) <= x/(3(1 - x))",
   Simplify[D[f1, x] - (1/3) ((1 - x)^-2 - (1 - x)^(-2/3)), 0 < x < 1] === 0 && (f1 /. x -> 0) == 0];
  f2 = x/(3 (1 - x)) - (1 - x)^(-1/3) + 1;
  chk["A6: d/dx [x/(3(1 - x)) - (1 - x)^(-1/3) + 1] = (1/3)((1 - x)^-2 - (1 - x)^(-4/3)) (>= 0), value 0 at 0: so (1 - x)^(-1/3) - 1 <= x/(3(1 - x))",
   Simplify[D[f2, x] - (1/3) ((1 - x)^-2 - (1 - x)^(-4/3)), 0 < x < 1] === 0 && (f2 /. x -> 0) == 0];
  f3 = 1 - (1 - x)^(1/3) - x/3;
  chk["A6: d^2/dx^2 [1 - (1 - x)^(1/3) - x/3] = (2/9)(1 - x)^(-5/3), value and slope 0 at 0: so 1 - (1 - x)^(1/3) - x/3 <= x^2/(9 (1 - x)^2) (Taylor, used for lower bounds of |r|)",
   Simplify[D[f3, {x, 2}] - (2/9) (1 - x)^(-5/3), 0 < x < 1] === 0 && (f3 /. x -> 0) == 0 && (D[f3, x] /. x -> 0) == 0];
  chk["A6: arcsin x <= x/sqrt(1 - x^2) <= x/(1 - x) on [0, 1) (so |Arg(1 + z)| <= |z|/(1 - |z|)): derivative identity and sqrt((1 - x)(1 + x)) >= 1 - x",
   Simplify[D[ArcSin[x], x] - 1/Sqrt[1 - x^2], 0 < x < 1] === 0 && Simplify[(1 - x) (1 + x) - (1 - x)^2 - 2 x (1 - x)] === 0];
  xs = {1/1000, 1/10, 1/3, 1/2, 9/10};
  chk["A6 (numerical sample, 30 digits): the four inequalities at x = 0.001, 0.1, 1/3, 1/2, 0.9",
   AllTrue[xs, (N[1 - (1 - #)^(1/3), 30] <= N[#/(3 (1 - #)), 30] && N[(1 - #)^(-1/3) - 1, 30] <= N[#/(3 (1 - #)), 30] &&
       N[1 - (1 - #)^(1/3) - #/3, 30] <= N[#^2/(9 (1 - #)^2), 30] && N[ArcSin[#], 30] <= N[#/(1 - #), 30]) &]];
  ctrl["A6: the bound 1 - (1 - x)^(1/3) <= x/3 (without the factor 1/(1 - x)) is false at x = 1/2", N[1 - (1/2)^(1/3), 30] > N[1/6, 30]];
  ctrl["A6: the coefficients of (1 + z)^(1/3) are not all positive", ! AllTrue[b13, # > 0 &]]];

summaryExit[];
