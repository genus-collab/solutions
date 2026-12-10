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
(* steps156-b.wls -- agent c1-pre, stage C1 (E7 large radius): Step 5, the separation of the sets D_b(t) of labels on DIFFERENT levels,
   for all t >= t0, in EXACT RATIONAL arithmetic.  Writes data/e7-steps156.m.
   Notation: s = e^{-t/2}; ell1_p(t) = L_p t + i phi_p + log lambda*_can,p + Log(1 + c_p(t)); D_p(t) = exp(ell1_p(t) + closed disc(0, E_p(t))).
   Re ell1_p(t) = L_p t + l_p + v_p(t) + Re Log(1 + c_p(t)),  l_p := log|lambda*_p|_{r=0} (C: 0, A1: -log 4, A2: -log(27/4), A3: -log(256/27)),
   v_p(t) := 2 log|1 -+ r| at C-+ (|v_p| <= 2 s/(1 - s)), 0 otherwise.
   Bounds (for every t >= t0, s = e^{-t/2} <= s0, s0 a certified rational >= e^{-t0/2}):
     |c_p(t)| <= cbar_p(s) := sum |coef| s^(order)  (|Q_k| = s^(2 dd_k), |r| = s; non-negative coefficients, so increasing in s);
     |Log(1 + z)| <= |z|/(1 - |z|) for |z| < 1 (principal branch; series);  delta_p(s) := cbar_p(s)/(1 - cbar_p(s)) [+ 2 s/(1 - s) at C-+].
   For L_a < L_b:  Re ell1_b - Re ell1_a >= (L_b - L_a) t - |l_b - l_a| - delta_a(s) - delta_b(s) >= m_ab := (L_b - L_a) t0 - U_ab - delta_a(s0) - delta_b(s0),
     U_ab a certified rational upper bound of |l_b - l_a| = |log y_ab| (y_ab rational): x = U_ab satisfies sum_{k<=60} x^k/k! > max(y, 1/y).
   Points of D_p(t) have log-modulus in [Re ell1_p - E_p(t), Re ell1_p + E_p(t)]; hence D_a(t), D_b(t) are disjoint for all t >= t0 if
     Ebar_a + Ebar_b < m_ab,  Ebar_p := Epoly_p(s0) >= sup_{t >= t0} E_p(t)  (E_p a polynomial in s with non-negative coefficients).
   Proved here for t0 = 5 (and t0 = 6) under the hypothesis Ebar_p <= 1/100 for every corner.  The C pair (same level 102) is NOT treated here.
   The margin computation marginsFor is in c1pre-lib.wl (shared with steps156-d.wls).
   Controls: an s0 below e^{-t0/2}; a log bound below the logarithm; a wrong (equal) level; t0 = 1. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1pre-lib.wl"];
Print["steps156-b.wls   ", DateString[]];
sS = Global`s;

section["B0  the corner data used"];
chk["B0: |lambda*_p| at r = 0 as stored: (1 -+ r)^2 -> 1, |-1/4|, 4/27, |-27/256|", AllTrue[cornerNames, Abs[cor[#]["lamStar"] /. Global`r -> 0] == absLam[#] &]];
Do[Print["  ", StringPadRight[p, 6], " label ", StringPadRight[labelOf[p], 4], " level ", levTab[p], "   |lambda*| = ", absLam[p], "   c_p = ", InputForm[cor[p]["c"]], "   cbar_p(s) = ", InputForm[cbarTab[p]]], {p, cornerNames}];
chk["B0: every cbar_p is a polynomial in s with non-negative rational coefficients and no constant term (so cbar_p is increasing on s > 0 and cbar_p(0) = 0)",
  AllTrue[cornerNames, PolynomialQ[cbarTab[#], sS] && AllTrue[CoefficientList[cbarTab[#], sS], (# >= 0 && Element[#, Rationals]) &] && (cbarTab[#] /. sS -> 0) == 0 &]];
chk["B0: the level table is (C-, C+, E2&E1, p1, E4&E5, E5&E6, p6, p7) -> (102, 102, 103, 105, 104, 110, 122, 107)", Values[levTab] == {102, 102, 103, 105, 104, 110, 122, 107}];

res = <||>;
Do[Module[{r = marginsFor[t0, levTab, chk], pmin},
   res[t0] = r;
   section["B2  t0 = " <> ToString[t0] <> ": the margins m_ab = (L_b - L_a) t0 - U_ab - delta_a(s0) - delta_b(s0)"];
   Print["  delta_p(s0): ", Table[p -> N[r["delta"][p], 6], {p, cornerNames}]];
   Print["  pair (lower level -> higher level)           L_a  L_b   y = |lam*_b/lam*_a|   U_ab (>= |log y|)   margin m_ab"];
   Do[Print["  ", StringPadRight[pr["a"] <> " (" <> pr["labelA"] <> ") -> " <> pr["b"] <> " (" <> pr["labelB"] <> ")", 40], pr["La"], "  ", pr["Lb"], "   ", StringPadRight[ToString[InputForm[pr["y"]]], 20],
     StringPadRight[ToString[N[pr["U"], 8]], 20], N[pr["margin"], 8]], {pr, r["pairs"]}];
   pmin = First[MinimalBy[r["pairs"], #["margin"] &]];
   Print["  smallest margin: ", N[pmin["margin"], 10], " for ", pmin["a"], " -> ", pmin["b"], ";  so the separation holds whenever Ebar_a + Ebar_b < m_ab, in particular for Ebar_p < ", N[pmin["margin"]/2, 8], " for all p"];
   chk["B2 t0 = " <> ToString[t0] <> ": every margin m_ab exceeds 2/100: under the hypothesis Ebar_p <= 1/100 for every corner, the sets D_a(t), D_b(t) of labels on different levels are disjoint for ALL t >= t0",
    AllTrue[r["pairs"], #["margin"] > 2/100 &]];
   chk["B2 t0 = " <> ToString[t0] <> ": the margins are exact rationals (no floating point entered a decision)", AllTrue[r["pairs"], Head[#["margin"]] === Rational || IntegerQ[#["margin"]] &]]],
  {t0, {5, 6}}];

section["B3  controls (each must FAIL the corresponding certified check)"];
Module[{t0 = 5, sBad},
  sBad = Floor[N[Exp[-t0/2], 30] 10^6]/10^6;                     (* just below e^{-5/2} *)
  ctrl["B3: s0 = " <> ToString[sBad, InputForm] <> " (below e^{-5/2}) fails the certificate sum (5/2)^k/k! > 1/s0", ! (Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/sBad)]];
Module[{y = 256/27, xBad},
  xBad = Floor[N[Log[y], 30] 10^6]/10^6;                           (* just below log(256/27) *)
  ctrl["B3: the bound x = " <> ToString[N[xBad, 8]] <> " < log(256/27) fails the certificate sum x^k/k! > 256/27", ! (expLower[xBad] > y)]];
Module[{levBad = levTab, r},
  levBad["E4&E5"] = 103;                                          (* wrong: E4&E5 on the level of E2&E1 *)
  r = Quiet[marginsFor[5, levBad, (TrueQ[#2] &)]];
  ctrl["B3: with the wrong level 103 for E4&E5 (= the level of E2&E1) the margin of the pair E2&E1, E4&E5 is negative and the separation check fails",
   ! AllTrue[r["pairs"], #["margin"] > 2/100 &] && AnyTrue[r["pairs"], Sort[{#["a"], #["b"]}] === Sort[{"E2&E1", "E4&E5"}] && #["margin"] < 0 &]]];
Module[{r = Quiet[marginsFor[1, levTab, (TrueQ[#2] &)]]},
  ctrl["B3: at t0 = 1 some margin is <= 2/100 (the check is not vacuous: the gap of one level must beat log 4 + ...)", ! AllTrue[r["pairs"], #["margin"] > 2/100 &]];
  Print["  at t0 = 1 the smallest margin is ", N[Min[#["margin"] & /@ r["pairs"]], 6]]];

section["B4  Step 6 constant and the hypothesis"];
chk["B4: under Ebar_p <= 1/100: E_p(t) <= 1/100 < 3 < pi for t >= t0 (pi > 3: the regular hexagon inscribed in the unit circle has perimeter 6 < 2 pi), so |Log rho_p| < pi and Log rho_p is continuous", 1/100 < 3];

section["B5  write data/e7-steps156.m"];
Module[{r5 = res[5], r6 = res[6], sepCheck, file = c1Dir <> "data/e7-steps156.m"},
  sepCheck = With[{pl = r5["pairs"]}, Function[{ebar}, Module[{bad = Select[pl, (ebar[#["a"]] + ebar[#["b"]] >= #["margin"]) &]},
       <|"ok" -> (bad === {}), "failing" -> ({#["a"], #["b"], #["margin"], ebar[#["a"]] + ebar[#["b"]]} & /@ bad)|>]]];
  Global`pkgPut[<|"note" -> "agent c1-pre (E7 large radius, stage C1, steps156-b.wls, 7 Oct 2026): Step 5 of the E7 analogue of lem:E6Iencl, the separation of the sets D_p(t) = exp(ell1_p(t) + closed disc(0, E_p(t))) for corners p on DIFFERENT levels, for all t >= t0. " <>
       "For corners a, b with L_a < L_b and every t >= t0: min log|D_b(t)| - max log|D_a(t)| >= margin_ab - Ebar_a - Ebar_b, where margin_ab = (L_b - L_a) t0 - U_ab - delta_a(s0) - delta_b(s0) (exact rational), " <>
       "U_ab >= |log|lambda*_b/lambda*_a|| (r = 0) certified by a partial sum of the exponential series, delta_p(s0) = cbar_p(s0)/(1 - cbar_p(s0)) (+ 2 s0/(1 - s0) at C-+) bounds |Re Log(1 + c_p)| (+ |2 log|1 -+ r||), " <>
       "cbar_p(s) = the majorant of c_p with |Q_k| = s^(2 dd_k), |r| = s, and Ebar_p := Epoly_p(s0) >= sup_{t >= t0} E_p(t) (E_p a polynomial in s = e^{-t/2} with non-negative coefficients, s0 >= e^{-t0/2} certified). " <>
       "CONDITION: Ebar_a + Ebar_b < margin_ab for all 27 pairs; it HOLDS under the hypothesis Ebar_p <= 1/100 (smallest margin > 3.4 at t0 = 5). The C pair (C-, C+: labels 4, 1, same level 102) is the node agent's and is NOT covered. " <>
       "sepCheck[ebar] (ebar: Association corner -> rational upper bound of sup_{t>=t0} E_p(t), evaluated at any certified s0' >= e^{-t0/2}) returns ok and the failing pairs (t0 = 5). For t0 = 6 see t0Alt; for other t0 use marginsFor of c1pre-lib.wl.",
     "t0" -> 5, "s0" -> r5["s0"], "s0Certificate" -> "sum_{k=0}^{60} (t0/2)^k/k! > 1/s0 (exact rationals)",
     "corners" -> cornerNames, "label" -> labelOf, "level" -> levTab, "absLamStar" -> absLam,
     "cbar" -> cbarTab, "deltaFormula" -> "delta_p(s) = cbar_p(s)/(1 - cbar_p(s)) + (2 s/(1 - s) at C-, C+)",
     "delta" -> r5["delta"], "pairs" -> r5["pairs"], "minMargin" -> Min[#["margin"] & /@ r5["pairs"]],
     "condition" -> "for every pair {a, b}: Ebar_a + Ebar_b < margin_ab", "hypothesis" -> "Ebar_p <= 1/100 for every corner p", "holdsUnderHypothesis" -> AllTrue[r5["pairs"], #["margin"] > 2/100 &],
     "sepCheck" -> sepCheck,
     "t0Alt" -> <|"t0" -> 6, "s0" -> r6["s0"], "delta" -> r6["delta"], "pairs" -> r6["pairs"], "minMargin" -> Min[#["margin"] & /@ r6["pairs"]]|>,
     "cPair" -> "NOT covered here: the two C sets on level 102 (labels 4 = C-, 1 = C+) must be separated by the node agent (c1-node)",
     "step5" -> "If each D_p(t) contains a root of D(.; t) (Steps 3-4), the eight sets are pairwise disjoint (this file + the node agent's C pair), deg_Lambda D <= 8 and D(0; t) = Delta(X(t)) != 0, then each D_p(t) contains exactly one root, it is simple, these are all the roots, deg D = 8, and D(Lambda; t) = c_8 prod_p (Lambda - u_p(t)).",
     "step1" -> "Step 1 (exact reduction, E7). For t > 0, X = X(t): let (a1, a2, b1, b2, b3, g, w3), w3 != 0, solve the base system (a1, a2, b3, b2, b1, g) = (sigma_1, sigma_2, sigma_4, sigma_5, sigma_6, sigma_7) - (R_1, R_2, R_4, R_5, R_6, R_7)(a1, a2, b1, b2, b3, g, w3) " <>
       "(R_i of LR7/a1 data/e7-levi.m, sigma_i = S_i(Q, 1)); let (e1, e2, e3), (f1, .., f4), (g1, g2) be the roots, in any order, of mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3, mu^4 - b1 mu^3 + Q6 b2 mu^2 - Q6^2 Q5 b3 mu + Q6^3 Q5^2 Q4 w3, mu^2 - g mu + Q7 w3; " <>
       "put w1 = e1, w2 = e1 e2/Q1, w4 = f1 f2 f3/(Q6^2 Q5), w5 = f1 f2/Q6, w6 = f1, w7 = g1, and let X' be the torus point with e^{<omega_j, X' - X>} = w_j. Then X' lies in the fibre of u over u(X) - Lambda e_3 with Lambda = e^{<omega_3, X>} (sigma_3 - w3 - R_3), " <>
       "D(Lambda; t) = Delta(X'), and e^{<alpha_j, X'>} = e1/e2, e2/e3, e3 f4 g2/(Q1 ... Q7 w3), f3/f4, f2/f3, f1/f2, g1/g2 (j = 1..7). A multiple root of an arm polynomial, or the node condition e3 f4 g2 = Q1 ... Q7 w3 (equivalently w3^2 = Q3 w2 w4 w7), " <>
       "puts X' on a reflection wall, so Lambda is a root of D(.; t). Conversely every point of the fibre arises in this way. Machine-verified identities: steps156-a.wls A1-A4; hand: Lemma 0 of LR7/a1 (characters vs orbit sums), lem:E6Icover(a) transferred (R-E7-proof.txt section 1).",
     "polynomialD" -> "D(Lambda; t) := Disc(u(X(t)) - Lambda e_3), u the fundamental characters, Disc in Z[y] with Disc(u) = Delta = prod over the 126 roots (1 - e^beta). deg_Lambda D <= 8 and the Lambda^8 coefficient is the constant coefficient c_8 of y_3^8 in Disc (hand: n . omega <= 2 rho and (2 rho)_3 = 96, (omega_i)_3 = 4, 8, 12, 9, 6, 3, 6); " <>
       "c_8 = -27648 (exact coefficient file sha256 359e0408..., e7coef-crt check (3); also -1/prod_p lambda*_p once C1 holds); D(0; t) = Delta(X(t)) != 0 for t != 0 (<beta, d> >= 1 for beta > 0); the certificate's a_m(t) = sum_{|M| <= K_m} B_{m,M} e^{M t}, K = (855, 753, 651, 548, 444, 339, 232, 122, 0).",
     "step6" -> "Step 6 (continuity and lifts, by hand). Given (a) for t >= t0 and E_p(t0) < pi: the coefficients of D are continuous in t with a_8 = c_8 != 0 constant, the root u_p(t1) is simple, and the sets D_c(t) move continuously (Hausdorff) and stay disjoint, so by Rouche the root in D_p(t) is continuous. " <>
       "exp(ell1_p) = kappa_p lambda*_p (1 + c_p) exactly, so u_p = exp(ell1_p + zeta) with |zeta| <= E_p(t) < pi and Log rho_p = zeta; for a continuous logarithm ell_p of u_p, (ell_p - ell1_p - Log rho_p)/(2 pi i) is a continuous integer-valued function on [t0, infinity), hence a constant N_p, and theta_p := Log rho_p satisfies |theta_p(t)| <= E_p(t) <= E_p(t0).",
     "scripts" -> {"steps156-a.wls (exact identities: Levi form by expansion, frame monomials, degree of D, a_8, conventions)", "steps156-b.wls (this file: the margins)", "c1pre-lib.wl (marginsFor)", "steps156-d.wls (the exact assembly from the corner agents' files)"}|>, file];
  Print["  wrote ", file];
  chk["B5: data/e7-steps156.m re-reads, and its sepCheck accepts Ebar_p = 1/100 for all p and rejects Ebar_p = 2 for the corners of the smallest margin",
   Module[{d = Global`pkgGet[file], e1, e2, pm},
    e1 = AssociationThread[cornerNames, ConstantArray[1/100, 8]];
    pm = First[MinimalBy[d["pairs"], #["margin"] &]];
    e2 = ReplacePart[e1, {Key[pm["a"]] -> 2, Key[pm["b"]] -> 2}];
    d["sepCheck"][e1]["ok"] === True && d["sepCheck"][e2]["ok"] === False]]];
summaryExit[];
