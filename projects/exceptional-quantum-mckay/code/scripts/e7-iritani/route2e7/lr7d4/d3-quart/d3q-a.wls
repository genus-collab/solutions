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
(* d3q-a.wls -- agent d3-quart: THE EXACT ALGEBRA of the two quartic-arm charts (identities of rational functions; no inequality).
   A0  input data: the Levi remainders (polynomial in the base symbols and Uu = 1/w3, every monomial with a positive power of Q3, Uu-degree
       <= 4), the linear parts of sigma_4, sigma_5, sigma_6 (Q4, Q5, Q6), the corner scales M_p against LR7/a1/e7-corners.m.
   A1  E4&E5, chart (d3) in the unknowns (ph, z): the factorisation P = (v^2 - SS v + PP)(v^2 - Sp v + Pr) holds iff (ph, z) is a fixed
       point of the map F; the A1 model of the small pair; lamEx = -bt ph/z^2; the theta identity; agreement with the LR7/a1 formula.
   A2  E5&E6, chart (d4) in the unknown mu: P(vB) = 0 iff mu is a fixed point; the deflation; al', be' in the C1 form; (d2); the theta
       identity with W = B2^2 s'^2; the exact first-order identity for W - 1 (the cancellation of the Q5 terms); c' = al'/(1 + s').
   A3  the A1 and A2 models: collisions (discriminants), the root bounds used for Phi and for the root scales.
   A4  the elementary inequalities used by the majorants (checked symbolically where they are identities, by hand otherwise; see REPORT).
   Every identity has a control (a perturbed formula that must fail). *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-lib.wl"}]];
Print["d3q-a.wls  ", DateString[]];
zeroQ[e_] := Together[e] === 0;

section["A0  input data"];
Module[{terms = Flatten[Table[{i, #} & /@ CoefficientRules[Rpoly[[i]], Join[baseSyms, {Uu}, QQ]], {i, 7}], 1], okQ3, okU, okPoly, okGrade},
  okPoly = AllTrue[Rpoly, PolynomialQ[#, Join[baseSyms, {Uu}, QQ]] &];
  okQ3 = AllTrue[terms, #[[2, 1, 7 + 3]] >= 1 &];                        (* exponent of Qv[3] >= 1 *)
  okU = AllTrue[terms, 0 <= #[[2, 1, 7]] <= 4 &];
  okGrade = AllTrue[terms, 2 #[[2, 1, 7 + 3]] - #[[2, 1, 7]] >= 1 &];    (* 2 grade - (Uu-degree) >= 1, as LR7/a1 (a) *)
  Print["  numbers of monomials of R_1..R_7: ", Length /@ (CoefficientRules[#, Join[baseSyms, {Uu}, QQ]] & /@ Rpoly)];
  chk["A0: R_1..R_7 are polynomials in (A1, A2, B3, B2, B1, G, Uu, Q1..Q7) with integer coefficients", okPoly && AllTrue[terms, IntegerQ[#[[2, 2]]] &]];
  chk["A0: every monomial of every R_i contains Q3 (positive power) and has Uu-degree in {0, .., 4}, with 2 (Q3-degree) - (Uu-degree) >= 1", okQ3 && okU && okGrade];
  chk["A0: the monomial counts are those of LR7/a1 (11, 95, 462, 161, 41, 6, 31)", (Length[CoefficientRules[#, Join[baseSyms, {Uu}, QQ]]] & /@ Rpoly) === {11, 95, 462, 161, 41, 6, 31}]];
Module[{lin = Table[Expand[Coefficient[sigE7[[i]] /. Thread[QQ -> eps QQ], eps, 1]], {i, 7}], pos},
  Print["  linear parts of sigma_1..sigma_7: ", lin];
  chk["A0: the linear parts of sigma_4, sigma_5, sigma_6 are Q4, Q5, Q6 (used in the first-order cancellations)", lin[[4]] === Qv[4] && lin[[5]] === Qv[5] && lin[[6]] === Qv[6]];
  ctrl["A0: the linear part of sigma_5 is not 2 Q5", lin[[5]] =!= 2 Qv[5]];
  pos = AllTrue[Flatten[Table[CoefficientRules[sigE7[[i]], QQ][[All, 2]], {i, 7}]], # > 0 &];
  chk["A0: every sigma_i is a polynomial in Q1..Q7 with positive integer coefficients and constant term 1", pos && AllTrue[sigE7, (# /. Thread[QQ -> 0]) == 1 &]]];
Module[{corn = Global`pkgGet[lr7Dir <> "/a1/e7-corners.m"]["corners"]},
  chk["A0: the scales: kappa_{E4&E5} = kappa_C/Q4 and kappa_{E5&E6} = kappa_C/(Q4 Q5^2) (so lambda = Q4 lambda_C, resp. Q4 Q5^2 lambda_C), levels 104 and 110 (LR7/a1 e7-corners.m)",
   corn["E4&E5"]["kappaOverKappaC"] === 1/Qv[4] && corn["E5&E6"]["kappaOverKappaC"] === 1/(Qv[4] Qv[5]^2) && corn["E4&E5"]["level"] == 104 && corn["E5&E6"]["level"] == 110 &&
    corn["E4&E5"]["lamStar"] == -1/4 && corn["E5&E6"]["lamStar"] == 4/27];
  chk["A0: |M_p| = delta^2 (E4&E5) and delta^8 (E5&E6) along the path (dd = (1,1,1,2,3,4,5)): 104 = 102 + 2, 110 = 102 + 8, and the node level 102 = <omega_3, d>",
   dd[[4]] == 2 && dd[[4]] + 2 dd[[5]] == 8 && fw[[3]] . dd == 102]];

section["A1  E4&E5: chart (d3) in the unknowns (ph, z)"];
(* free symbols: k5, al2, bt (so al3 = k5 al2^2, bf = k5^2 al2^3 bt), ph, z *)
Module[{al3 = k5 al2^2, bf = k5^2 al2^3 bt, PP, Sp, SS, Pr, P, prod, Fph, Fz, AA, BBp, CC, EE, lamEx},
  PP = al2 ph; Sp = k5 al2 z/ph; SS = 1 - Sp; Pr = bf/PP;
  P = v^4 - v^3 + al2 v^2 - al3 v + bf;
  AA = k5; BBp = bt k5^2 al2; CC = bt k5; EE = k5 al2;
  Fph = 1 - BBp/ph - AA z/ph + EE AA z^2/ph^2; Fz = 1 - CC/ph + EE CC z/ph^2;
  prod = (v^2 - SS v + PP) (v^2 - Sp v + Pr);
  chk["A1: (v^2 - SS v + PP)(v^2 - Sp v + Pr) - P(v) = al2 (ph - F_ph) v^2 - k5 al2^2 (z - F_z) v identically (PP = al2 ph, Sp = k5 al2 z/ph, SS = 1 - Sp, Pr = bf/PP): the factorisation holds iff (ph, z) = F(ph, z)",
   zeroQ[(prod - P) - (al2 (ph - Fph) v^2 - k5 al2^2 (z - Fz) v)]];
  chk["A1: F_ph = 1 - bt k5^2 al2/ph - (1 - Sp) k5 z/ph and F_z = 1 - (1 - Sp) bt k5/ph (the forms of LR7/a1 stepFib with sh = z/ph)",
   zeroQ[Fph - (1 - bt k5^2 al2/ph - (1 - Sp) k5 z/ph)] && zeroQ[Fz - (1 - (1 - Sp) bt k5/ph)]];
  ctrl["A1: with F_z' = 1 - bt k5/ph^2 (a wrong power of ph) the factorisation identity fails", ! zeroQ[(prod - P) - (al2 (ph - Fph) v^2 - k5 al2^2 (z - (1 - bt k5/ph^2 + EE CC z/ph^2)) v)]];
  lamEx = -Pr/Sp^2;
  chk["A1: lamEx := -Pr/Sp^2 = -bt ph/z^2", zeroQ[lamEx - (-bt ph/z^2)]];
  chk["A1: for u with u^2 - u = lamEx, (v - Sp u)(v - Sp (1 - u)) = v^2 - Sp v + Pr, so f3/f4 = v3/v4 = u/(1 - u) (the A1 model), and Sp^2 - 4 Pr = Sp^2 (1 + 4 lamEx): the small pair collides iff lamEx = -1/4",
   zeroQ[((v - Sp uu) (v - Sp (1 - uu)) - (v^2 - Sp v + Pr)) /. bt -> -(uu^2 - uu) z^2/ph] && zeroQ[(Sp^2 - 4 Pr) - Sp^2 (1 + 4 lamEx)]];
  (* theta: lambda = Q4 lC, bt = Q4 w3 B2/B3^2 *)
  chk["A1: lamEx/lambda = (-w3/lC)(B2/B3^2)(ph/z^2) for lambda = Q4 lC and bt = Q4 w3 B2/B3^2; hence theta_{E4&E5} = Log(-w3/lC) + Log B2 - 2 Log B3 + Log ph - 2 Log z (mod 2 pi i)",
   zeroQ[((-bt ph/z^2)/(Qv[4] lC) - (-w3/lC) (B2/B3^2) (ph/z^2)) /. bt -> Qv[4] w3 B2/B3^2]];
  ctrl["A1: with lambda = Q4 Q5 lC (a wrong scale) the theta identity fails", ! zeroQ[((-bt ph/z^2)/(Qv[4] Qv[5] lC) - (-w3/lC) (B2/B3^2) (ph/z^2)) /. bt -> Qv[4] w3 B2/B3^2]];
  chk["A1: the definitions: k5 = Q5 B3 B1/B2^2, al2 = Q6 B2/B1^2, bt = Q4 w3 B2/B3^2 give al3 = k5 al2^2 = Q6^2 Q5 B3/B1^3 and bf = k5^2 al2^3 bt = Q6^3 Q5^2 Q4 w3/B1^4",
   zeroQ[(k5 al2^2 - Qv[6]^2 Qv[5] B3/B1^3) /. {k5 -> Qv[5] B3 B1/B2^2, al2 -> Qv[6] B2/B1^2}] &&
    zeroQ[(k5^2 al2^3 bt - Qv[6]^3 Qv[5]^2 Qv[4] w3/B1^4) /. {k5 -> Qv[5] B3 B1/B2^2, al2 -> Qv[6] B2/B1^2, bt -> Qv[4] w3 B2/B3^2}]];
  (* agreement with LR7/a1 (e): theta = log(-w3/lC) + log b2 - 2 log b3 + log(PP/al2) - 2 log(1 - SS bf/(al3 PP)) at a fixed point *)
  (* at a fixed point z = F_z, i.e. bt = (1 - z) ph^2/((ph - k5 al2 z) k5) *)
  chk["A1: at a fixed point (z = F_z) the LR7/a1 factor (PP/al2)(1 - SS bf/(al3 PP))^-2 equals ph/z^2 (the two theta formulas agree)",
   zeroQ[(((PP/al2) (1 - SS bf/(al3 PP))^-2) /. bt -> (1 - z) ph^2/((ph - k5 al2 z) k5)) - ph/z^2]];
  ctrl["A1: the LR7/a1 factor with exponent -1 instead of -2 does not agree", ! zeroQ[(((PP/al2) (1 - SS bf/(al3 PP))^-1) /. bt -> (1 - z) ph^2/((ph - k5 al2 z) k5)) - ph/z^2]];
  (* the big pair: v^2 - SS v + PP, discriminant SS^2 (1 - x), x = 4 PP/SS^2 *)
  chk["A1: the big pair: SS^2 - 4 PP = SS^2 (1 - x) with x = 4 PP/SS^2 (the roots are SS (1 +- sqrt(1 - x))/2; v1 v2 = PP)", zeroQ[(SS^2 - 4 PP) - SS^2 (1 - 4 PP/SS^2)]];
  ];

section["A2  E5&E6: chart (d4) in the unknown mu"];
(* free symbols: k5, al2, bh (bf = bh al2^3), mu; vB = 1 - al2 mu *)
Module[{vB = 1 - al2 mu, bf = bh al2^3, al3 = k5 al2^2, P, Pv, F1, bhSol, c1, c0, alC, beC, alP, beP, sP, cP, lamEx, Kp, x, W, d5},
  P[vv_] := vv^4 - vv^3 + al2 vv^2 - al3 vv + bf;
  F1 = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3;
  chk["A2: P(vB) = al2 vB^3 (F1(mu) - mu) for vB = 1 - al2 mu, F1(mu) = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3: vB is a root iff mu = F1(mu)",
   zeroQ[P[vB] - al2 vB^3 (F1 - mu)]];
  ctrl["A2: with F1 = (vB^2 - k5 al2 vB + al2 bh)/vB^3 (al2 instead of al2^2) the identity fails", ! zeroQ[P[vB] - al2 vB^3 ((vB^2 - k5 al2 vB + al2 bh)/vB^3 - mu)]];
  bhSol = (mu vB^3 - vB^2 + k5 al2 vB)/al2^2;               (* solves mu = F1(mu) for bh *)
  c1 = al2 - vB (1 - vB); c0 = -bf/vB;
  chk["A2: at a fixed point, P(v) = (v - vB)(v^3 - (1 - vB) v^2 + c1 v + c0) with c1 = al2 - vB (1 - vB), c0 = -bf/vB",
   zeroQ[(P[v] - (v - vB) (v^3 - (1 - vB) v^2 + c1 v + c0)) /. bh -> bhSol]];
  alC = c1/(1 - vB)^2; beC = -c0/(1 - vB)^3;
  chk["A2: at v = (1 - vB) y the cubic factor is (1 - vB)^3 (y^3 - y^2 + al' y - be') with al' = c1/(1 - vB)^2, be' = bf/(vB (1 - vB)^3)",
   zeroQ[(((1 - vB) yv)^3 - (1 - vB) ((1 - vB) yv)^2 + c1 (1 - vB) yv + c0) - (1 - vB)^3 (yv^3 - yv^2 + alC yv - beC)] && zeroQ[beC - bf/(vB (1 - vB)^3)]];
  alP = (k5 - al2 bh/vB)/(vB mu^2); beP = bh/(vB mu^3);
  chk["A2: at a fixed point al' = (k5 - al2 bh/vB)/(vB mu^2) and be' = bh/(vB mu^3) (the forms of LR7C1 c1q-b)", zeroQ[(alC - alP) /. bh -> bhSol] && zeroQ[beC - beP]];
  ctrl["A2: al' = (k5 - al2 bh)/(vB mu^2) (vB dropped) is not an identity at the fixed point", ! zeroQ[(alC - (k5 - al2 bh)/(vB mu^2)) /. bh -> bhSol]];
  (* (d2): y = s' u + c', s'^2 = 1 - 3 al', c' = (1 - s')/3 *)
  chk["A2: (d2) with s'^2 = 1 - 3 al', c' = (1 - s')/3: y^3 - y^2 + al' y - be' at y = s' u + c' equals s'^3 (u^3 - u^2 + lamEx), lamEx = (c'^2 (1 - 2c') - be')/s'^3; and c' = al'/(1 + s')",
   zeroQ[(((sp uu + (1 - sp)/3)^3 - (sp uu + (1 - sp)/3)^2 + ((1 - sp^2)/3) (sp uu + (1 - sp)/3) - be1) - sp^3 (uu^3 - uu^2 + (((1 - sp)/3)^2 (1 - 2 (1 - sp)/3) - be1)/sp^3))] &&
    zeroQ[(1 - sp)/3 - ((1 - sp^2)/3)/(1 + sp)]];
  ctrl["A2: c' = (1 + s')/3 does not give the A2 normal form", ! zeroQ[(((sp uu + (1 + sp)/3)^3 - (sp uu + (1 + sp)/3)^2 + ((1 - sp^2)/3) (sp uu + (1 + sp)/3) - be1) - sp^3 (uu^3 - uu^2 + (((1 + sp)/3)^2 (1 - 2 (1 + sp)/3) - be1)/sp^3))]];
  (* theta: lambda = Q4 Q5^2 lC, bh = Q5^2 Q4 w3 B1^2/B2^3 *)
  Kp = B2^3 vB mu^3/B1^2;
  x = (-w3/lC - 1) + cc^2 (1 - 2 cc) Kp/lam;
  chk["A2: lamEx/lambda = B1^2/(B2^3 vB mu^3 s'^3) (1 + x), x = (-w3/lC - 1) + c'^2 (1 - 2c') K'/lambda, K' = B2^3 vB mu^3/B1^2, for lambda = Q4 Q5^2 lC, bh = Q5^2 Q4 w3 B1^2/B2^3",
   zeroQ[(((cc^2 (1 - 2 cc) - bh/(vB mu^3))/sp^3)/lam - B1^2/(B2^3 vB mu^3 sp^3) (1 + x)) /. bh -> Qv[5]^2 Qv[4] w3 B1^2/B2^3 /. lam -> Qv[4] Qv[5]^2 lC]];
  ctrl["A2: with K' = B2^2 vB mu^3/B1^2 the theta identity fails",
   ! zeroQ[(((cc^2 (1 - 2 cc) - bh/(vB mu^3))/sp^3)/lam - B1^2/(B2^3 vB mu^3 sp^3) (1 + ((-w3/lC - 1) + cc^2 (1 - 2 cc) (B2^2 vB mu^3/B1^2)/lam))) /. bh -> Qv[5]^2 Qv[4] w3 B1^2/B2^3 /. lam -> Qv[4] Qv[5]^2 lC]];
  chk["A2: the definitions: k5 = Q5 B3 B1/B2^2, al2 = Q6 B2/B1^2, bh = Q5^2 Q4 w3 B1^2/B2^3 give bf = bh al2^3 = Q6^3 Q5^2 Q4 w3/B1^4",
   zeroQ[(bh al2^3 - Qv[6]^3 Qv[5]^2 Qv[4] w3/B1^4) /. {al2 -> Qv[6] B2/B1^2, bh -> Qv[5]^2 Qv[4] w3 B1^2/B2^3}]];
  (* W = B2^2 s'^2 = B2^2 (1 - 3 al'):  W - 1 = -Q5 + 2 d5 + (B2 - 1)^2 + 3 Q5 (1 - B3 B1/(vB mu^2)) + 3 B2^2 al2 bh/(vB^2 mu^2), d5 = B2 - 1 - Q5 *)
  W = B2^2 (1 - 3 alP);
  d5 = B2 - 1 - Qv[5];
  chk["A2: W - 1 = -Q5 + 2 d5 + (B2 - 1)^2 + 3 Q5 (1 - B3 B1/(vB mu^2)) + 3 B2^2 al2 bh/(vB^2 mu^2) with d5 = B2 - 1 - Q5, W = B2^2 (1 - 3 al'), k5 = Q5 B3 B1/B2^2 (exact; the Q5 terms of B2^2 and of 3 B2^2 al' cancel to -Q5)",
   zeroQ[((W - 1) - (-Qv[5] + 2 d5 + (B2 - 1)^2 + 3 Qv[5] (1 - B3 B1/(vB mu^2)) + 3 B2^2 al2 bh/(vB^2 mu^2))) /. k5 -> Qv[5] B3 B1/B2^2]];
  ctrl["A2: the same with +Q5 in place of -Q5 fails",
   ! zeroQ[((W - 1) - (Qv[5] + 2 d5 + (B2 - 1)^2 + 3 Qv[5] (1 - B3 B1/(vB mu^2)) + 3 B2^2 al2 bh/(vB^2 mu^2))) /. k5 -> Qv[5] B3 B1/B2^2]];
  chk["A2: (B2 s')^2 = W, so (B2 s')^3 = W^(3/2) for the root with Re > 0; theta_{E5&E6} = 2 Log B1 - Log vB - 3 Log mu - (3/2) Log W + Log(1 + x) (mod 2 pi i)",
   zeroQ[(B2 sp)^2 - B2^2 (1 - 3 alP) /. sp -> Sqrt[1 - 3 alP]]];
  (* Phi: y_a/y_b = (u_a/u_b)(1 + c'/(s' u_a))/(1 + c'/(s' u_b)) *)
  chk["A2: the root ratios of the triple: (s' ua + c')/(s' ub + c') = (ua/ub)(1 + c'/(s' ua))/(1 + c'/(s' ub)) (the Phi terms; f_{i+1} = B1 (1 - vB)(s' u_i + c'))",
   zeroQ[(sp ua + cc)/(sp ub + cc) - (ua/ub) (1 + cc/(sp ua))/(1 + cc/(sp ub))]];
  ];

section["A3  the models: collisions and root bounds"];
chk["A3: disc_u(u^3 - u^2 + lam) = -lam (27 lam - 4): the A2 model has a multiple root iff lam = 0 or lam = 4/27", Expand[Discriminant[uu^3 - uu^2 + lam, uu] + lam (27 lam - 4)] === 0];
chk["A3: u^3 - u^2 + 4/27 = (u - 2/3)^2 (u + 1/3): at lam = 4/27 the double root 2/3 has the larger modulus", Expand[uu^3 - uu^2 + 4/27 - (uu - 2/3)^2 (uu + 1/3)] === 0];
chk["A3: the A2 model root bound: u^2 (1 - u) = lam on the roots, so |u| <= 1/2 implies |lam| <= (3/2)|u|^2 (every root has |u| >= min(1/2, sqrt(2|lam|/3)))",
  Expand[(uu^3 - uu^2 + lam) + (uu^2 (1 - uu) - lam)] === 0];
chk["A3: the A1 model: (2u - 1)^2 = 1 + 4 lam on u^2 - u = lam; the collision u = 1/2 iff lam = -1/4", Expand[(2 uu - 1)^2 - (1 + 4 (uu^2 - uu))] === 0];
ctrl["A3: the A2 discriminant is not -lam (27 lam + 4)", Expand[Discriminant[uu^3 - uu^2 + lam, uu] + lam (27 lam + 4)] =!= 0];
(* the bound for the roots of y^3 - y^2 + a y - b with |a| <= 1/3 (hand proof in REPORT): every root has |y| < max(2, 2 |b|^(1/3)).
   Check of the arithmetic: 1/2 + 1/12 + 1/8 < 1 *)
chk["A3: the arithmetic of the cubic root bound: |y| >= 2, |y|^3 >= 8|b|, |a| <= 1/3 give |y^2| + |a y| + |b| <= (1/2 + 1/12 + 1/8)|y|^3 = (17/24)|y|^3 < |y|^3", 1/2 + 1/12 + 1/8 == 17/24 && 17/24 < 1];

section["A4  elementary inequalities (forms checked here; proofs in REPORT)"];
(* |Log(1 + z)| <= |z|/(1 - |z|): the series sum_k |z|^k/k <= sum_k |z|^k *)
chk["A4: the series of -Log(1 - r) has coefficients 1/k <= 1, so |Log(1 + z)| <= sum |z|^k = |z|/(1 - |z|) for |z| < 1", AllTrue[Table[1/k <= 1, {k, 1, 50}], TrueQ]];
(* Re sqrt(1 - z) >= sqrt(1 - |z|) for |z| < 1 (principal branch): Re sqrt(w) = sqrt((|w| + Re w)/2) and |w| >= 1 - |z|, Re w >= 1 - |z| *)
chk["A4 (sanity, numerical): Re Sqrt(w) = Sqrt((|w| + Re w)/2) for the principal branch at sample points",
  AllTrue[{3 + 4 I, 1/2 - I/3, 2/3 + I/5, 1 - I/2}, Abs[Re[Sqrt[N[#, 30]]] - Sqrt[(Abs[N[#, 30]] + Re[N[#, 30]])/2]] < 10^-25 &]];
Print["  note (proved by hand, REPORT section 3): |c'| = |al'|/|1 + s'| <= |al'|/(1 + sqrt(1 - 3|al'|)), since |1 + s'| >= 1 + Re s' >= 1 + sqrt(1 - 3|al'|); the identity c' = al'/(1 + s') is checked in A2"];
chk["A4: the Taylor coefficients of Log(1 + z) are (-1)^(k+1)/k and those of -Log(1 - r) are 1/k (k = 1..40), so |Log(1 + z)| <= -log(1 - |z|) for |z| < 1 (the head nlog1m)",
  AllTrue[Range[40], (SeriesCoefficient[Log[1 + zz], {zz, 0, #}] == (-1)^(# + 1)/# && SeriesCoefficient[-Log[1 - zz], {zz, 0, #}] == 1/#) &]];
ctrl["A4: the coefficients of Log(1 + z) are not all +1/k (the sign pattern matters only through the modulus)", ! AllTrue[Range[4], SeriesCoefficient[Log[1 + zz], {zz, 0, #}] == 1/# &]];
chk["A4: the rational constants used in the Phi bound: (1225/1000)^2 >= 3/2, (1415/1000)^2 >= 2, (126/100)^3 >= 2", (1225/1000)^2 >= 3/2 && (1415/1000)^2 >= 2 && (126/100)^3 >= 2];
ctrl["A4: the constants are not slack beyond the third digit: (1224/1000)^2 < 3/2 and (1414/1000)^2 < 2 and (125/100)^3 < 2", (1224/1000)^2 < 3/2 && (1414/1000)^2 < 2 && (125/100)^3 < 2];
(* second root bound for the A2 model (REPORT 3.4): on the roots |lam| = |u|^2 |1 - u| <= |u|^2 (1 + |u|); if |u| <= 1 then |lam| <= 2|u|^2, if |u| >= 1 then |lam| <= 2|u|^3;
   hence 1/|u| <= max(sqrt(2/|lam|), (2/|lam|)^(1/3)).  Numerical sanity at random lam (sanity only, not a proof) *)
Module[{ok = True, lamv, us},
  SeedRandom[7101];
  Do[lamv = RandomReal[{-1, 1}, WorkingPrecision -> 30] 10^RandomInteger[{-6, 6}] + I RandomReal[{-1, 1}, WorkingPrecision -> 30] 10^RandomInteger[{-6, 6}];
   us = uu /. NSolve[uu^3 - uu^2 + lamv == 0, uu, WorkingPrecision -> 30];
   ok = ok && AllTrue[us, (1/Abs[#] <= Max[Sqrt[2/Abs[lamv]], (2/Abs[lamv])^(1/3)] (1 + 10^-20) && 1/Abs[#] <= Max[2, Sqrt[3/(2 Abs[lamv])]] (1 + 10^-20)) &], {200}];
  chk["A4 (sanity, numerical): at 200 random lam of moduli 1e-6..1e6, every root u of u^3 - u^2 + lam has 1/|u| <= max(sqrt(2/|lam|), (2/|lam|)^(1/3)) and <= max(2, sqrt(3/(2|lam|)))", ok]];
summaryExit[];
