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
(* steps156-a.wls -- agent c1-pre, stage C1 (E7 large radius): the EXACT identities behind Step 1 (the reduction) and the facts about
   the polynomial D used in Step 5.  Exact symbolic / integer arithmetic only.
   A0  group data: Cart symmetric, fw = Cart^-1 with positive entries; the seven orbits and the 63 positive roots regenerated by reflections.
   A1  the bookkeeping identity e^{<omega, X'>} = e^{<omega_i, X>} Q^(omega_i - omega) w^(Cart . omega)  (so Y_i(X') = e^{<omega_i,X>} S_i(Q, w)).
   A2  the Levi form of LR7/a1 (data/e7-levi.m) RE-VERIFIED BY EXPANSION: S_i(Q, w) = s_i + R_i as identities of Laurent polynomials in
       w_1..w_7 with coefficients in Z[Q_1..Q_7], i = 1..7 (a1, a2, b1, b2, b3, g replaced by the normalised elementary symmetric
       functions of the arm variables e, f, g written as Laurent monomials in w); structure of R_i.
   A3  Vieta: the arm variables are the roots of the arm polynomials; the inverse construction of w from the roots.
   A4  the frame monomials e^{<alpha_j, X'>}; the 10 positive roots of the Levi subsystem A2 + A3 + A1 <-> the 10 pairs of arm variables
       of one arm; the node monomial.  (A multiple root of an arm polynomial, or the node condition, puts X' on a wall.)
   A5  Lemma 0 data (heights of the omega_i, positivity of Cart^-1).
   A6  the degree of D in Lambda (<= 8, the Lambda^8 coefficient is the constant y_3^8-coefficient of Disc), D(0; t) != 0 for t > 0,
       the certified coefficient file (sha256, K, a_8 = -27648), and the consistency c_8 = -1/prod_p lambda*_p with sum_p varpi_p = 2 rho.
   A7  the corner table (LR7/a1/e7-corners.m) against the brief, and its conventions (levels, phases, kappa, canonical logs, models, r).
   Controls: a perturbed R_3; a wrong frame monomial; a wrong Vieta coefficient; a wrong varpi; a wrong lambda*; a non-constant row. *)
Global`pkgGet[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]] <> "c1pre-lib.wl"];
Print["steps156-a.wls   ", DateString[], "   folder ", c1Dir];

(* ======================= A0 ======================= *)
section["A0  group data"];
chk["A0: Cart is symmetric, Cart . fw = 1, and every entry of fw = Cart^-1 is positive", Cart === Transpose[Cart] && Cart . fw === IdentityMatrix[7] && AllTrue[Flatten[fw], # > 0 &]];
reflC[c_, j_] := c - (Cart . c)[[j]] UnitVector[7, j];      (* s_j in root coordinates: <c, alpha_j> = (Cart . c)_j *)
orbitOf[v0_] := FixedPoint[Union[#, Flatten[Table[reflC[#, j] & /@ #, {j, 7}], 1]] &, {v0}];
orbsNew = Table[Sort[orbitOf[fw[[i]]]], {i, 7}];
chk["A0: the W-orbits of omega_1..omega_7 regenerated by reflections equal the stored orbits (sizes 126, 2016, 10080, 4032, 756, 56, 576)",
  orbsNew === orbs7 && (Length /@ orbs7) == {126, 2016, 10080, 4032, 756, 56, 576}];
rootsAll = Sort[orbitOf[UnitVector[7, 1]]];
posNew = Select[rootsAll, AllTrue[#, # >= 0 &] &];
chk["A0: the root system (orbit of alpha_1) has 126 roots, 63 positive, equal to the stored positive roots", Length[rootsAll] == 126 && Sort[posNew] === Sort[posRoots] && Length[posRoots] == 63];
chk["A0: marks = (2,3,4,3,2,1,2) = the highest root; dd = (1,1,1,2,3,4,5)", marks == {2, 3, 4, 3, 2, 1, 2} && MemberQ[posRoots, marks] && AllTrue[posRoots, AllTrue[marks - #, # >= 0 &] &]];

(* ======================= A1 ======================= *)
section["A1  the orbit-sum bookkeeping identity"];
Module[{c = Array[cc, 7], y = Array[yy, 7]},
  (* <omega, X'> = <omega_i, X> - <omega_i - omega, X> + <omega, X' - X>, and <omega, X' - X> = (Cart . omega) . (fw . (x' - x)) since Cart^T fw = 1 *)
  chk["A1: (Cart . c) . (fw . y) = c . y for symbolic c, y (so e^{<omega, X' - X>} = w^(Cart . omega) with w_j = e^{<omega_j, X' - X>})", Expand[(Cart . c) . (fw . y) - c . y] === 0];
  ctrl["A1: with fw replaced by Transpose[Cart] the identity fails", Expand[(Cart . c) . (Transpose[Cart] . y) - c . y] =!= 0]];
chk["A1: omega_i - omega has non-negative integer root coordinates for every omega in W(omega_i) (so S_i is a Laurent polynomial in w with coefficients in Z[Q])",
  AllTrue[Range[7], Function[i, AllTrue[orbs7[[i]], (AllTrue[fw[[i]] - #, IntegerQ[#] && # >= 0 &]) &]]]];

(* ======================= A2 ======================= *)
section["A2  the Levi form as an identity of Laurent polynomials (full expansion)"];
nT[e_] := Which[e === 0, 0, Head[e] === Plus, Length[e], True, 1];
leviOK = Table[Module[{tA = AbsoluteTime[], lhs, rhs, d},
    lhs = Expand[(S7[[i]] /. gradeTag -> 1) /. leviToW];
    rhs = SofQw[i];
    d = Expand[lhs - rhs];
    Print["  S_", i, ": orbit sum ", nT[rhs], " terms, expanded Levi form ", nT[lhs], " terms, difference ", If[d === 0, "0", Short[d, 2]], "  (", Round[AbsoluteTime[] - tA, 0.01], " s)"];
    d === 0], {i, 7}];
chk["A2: S_i(Q, w) = (s_i + R_i)(a1, a2, b1, b2, b3, g, w3) EXACTLY as Laurent polynomials in w (coefficients in Z[Q]), i = 1..7", And @@ leviOK];
Module[{bad = Expand[((S7[[3]] + Qv[3] aS[2] bS[3] gS/W3) /. gradeTag -> 1) /. leviToW] - SofQw[3]},
  ctrl["A2: a perturbed Levi term (R_3 + Q3 a2 b3 g/w3) breaks the identity", Expand[bad] =!= 0]];
Module[{bad = Expand[(S7[[6]] /. gradeTag -> 1) /. (leviToW /. (bS[2] -> x_) :> (bS[2] -> x Qv[6]/Qv[5]))] - SofQw[6]},
  ctrl["A2: a wrong normalisation (b2 = e_2(f)/Q5 instead of /Q6) breaks the identity for S_6", Expand[bad] =!= 0]];
chk["A2: the stored decomposition S_i = s_i + R_i holds (gradeTag -> 1) with s = (a1, a2, w3, b3, b2, b1, g)",
  Expand[(S7 /. gradeTag -> 1) - s7 - R7] === Table[0, {7}] && Expand[s7 - {aS[1], aS[2], W3, bS[3], bS[2], bS[1], gS}] === Table[0, {7}]];
levSyms = {aS[1], aS[2], bS[1], bS[2], bS[3], gS};
Module[{crs = Table[CoefficientRules[Expand[R7[[i]] /. W3 -> 1/wI], Join[levSyms, {wI}, QQ]], {i, 7}], cnt, okPoly, okQ3, okW, okC, w3e},
  okPoly = AllTrue[Range[7], PolynomialQ[Expand[R7[[#]] /. W3 -> 1/wI], Join[levSyms, {wI}, QQ]] &];
  cnt = Length /@ crs;
  okC = AllTrue[Flatten[crs[[All, All, 2]]], IntegerQ[#] && # != 0 &];
  okQ3 = AllTrue[Flatten[crs, 1], #[[1, 7 + 3]] >= 1 &];                  (* exponent of Q3 >= 1 in every monomial *)
  w3e = Union[-Flatten[crs[[All, All, 1, 7]]]];
  okW = AllTrue[Flatten[crs, 1], 2 #[[1, 7 + 3]] - #[[1, 7]] >= 1 &];      (* 2 (Q3-exponent) + (w3-exponent) >= 1 *)
  Print["  R_i: numbers of monomials ", cnt, ";  w3-exponents ", w3e];
  chk["A2: every R_i is a polynomial in (a1, a2, b1, b2, b3, g, 1/w3, Q_1..Q_7) with non-negative exponents and nonzero integer coefficients", okPoly && okC];
  chk["A2: numbers of monomials of R_1..R_7 = 11, 95, 462, 161, 41, 6, 31 (LR7/a1 (a))", cnt == {11, 95, 462, 161, 41, 6, 31}];
  chk["A2: every monomial of every R_i contains Q_3 (exponent >= 1); w3-exponents in {0, -1, -2, -3, -4}; 2 (Q3-exponent) + (w3-exponent) >= 1",
   okQ3 && SubsetQ[{0, -1, -2, -3, -4}, w3e] && okW]];

(* ======================= A3 ======================= *)
section["A3  Vieta: the arm polynomials, and the inverse construction"];
Module[{a1w, a2w, b1w, b2w, b3w, gw, Ep, Fp, Gp},
  {a1w, a2w, b1w, b2w, b3w, gw} = levSyms /. leviToW;
  Ep = Expand[Times @@ (mu - eW)]; Fp = Expand[Times @@ (mu - fW)]; Gp = Expand[Times @@ (mu - gW)];
  chk["A3: prod (mu - e_i) = mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 (identity in mu, w, Q)", Expand[Ep - (mu^3 - a1w mu^2 + Qv[1] a2w mu - Qv[1]^2 Qv[2] wv[3])] === 0];
  chk["A3: prod (mu - f_i) = mu^4 - b1 mu^3 + Q6 b2 mu^2 - Q6^2 Q5 b3 mu + Q6^3 Q5^2 Q4 w3", Expand[Fp - (mu^4 - b1w mu^3 + Qv[6] b2w mu^2 - Qv[6]^2 Qv[5] b3w mu + Qv[6]^3 Qv[5]^2 Qv[4] wv[3])] === 0];
  chk["A3: prod (mu - g_i) = mu^2 - g mu + Q7 w3", Expand[Gp - (mu^2 - gw mu + Qv[7] wv[3])] === 0];
  ctrl["A3: the quartic with Q6^2 Q5^2 Q4 w3 as constant term is wrong", Expand[Fp - (mu^4 - b1w mu^3 + Qv[6] b2w mu^2 - Qv[6]^2 Qv[5] b3w mu + Qv[6]^2 Qv[5]^2 Qv[4] wv[3])] =!= 0]];
(* inverse: arbitrary nonzero roots with the product relations; w from the roots; then the arm monomials of w return the roots *)
Module[{E1, E2, F1, F2, F3, G1, W, e3, f4, g2, wFromRoots, back},
  e3 = Qv[1]^2 Qv[2] W/(E1 E2); f4 = Qv[6]^3 Qv[5]^2 Qv[4] W/(F1 F2 F3); g2 = Qv[7] W/G1;     (* the constant terms of the arm polynomials *)
  wFromRoots = {wv[1] -> E1, wv[2] -> E1 E2/Qv[1], wv[3] -> W, wv[4] -> F1 F2 F3/(Qv[6]^2 Qv[5]), wv[5] -> F1 F2/Qv[6], wv[6] -> F1, wv[7] -> G1};
  back = Together[{eW, fW, gW} /. wFromRoots];
  chk["A3: with w1 = e1, w2 = e1 e2/Q1, w4 = f1 f2 f3/(Q6^2 Q5), w5 = f1 f2/Q6, w6 = f1, w7 = g1, w3 = w3, the arm monomials of w are (e1, e2, e3), (f1..f4), (g1, g2) (product relations: Vieta)",
   Together[back - {{E1, E2, e3}, {F1, F2, F3, f4}, {G1, g2}}] === {{0, 0, 0}, {0, 0, 0, 0}, {0, 0}}]];

(* ======================= A4 ======================= *)
section["A4  frame monomials and walls"];
Module[{E1, E2, F1, F2, F3, G1, W, e3, f4, g2, wFromRoots, armOfW, frame, claim, levi, pairMon, okPairs},
  e3 = Qv[1]^2 Qv[2] W/(E1 E2); f4 = Qv[6]^3 Qv[5]^2 Qv[4] W/(F1 F2 F3); g2 = Qv[7] W/G1;
  wFromRoots = {wv[1] -> E1, wv[2] -> E1 E2/Qv[1], wv[3] -> W, wv[4] -> F1 F2 F3/(Qv[6]^2 Qv[5]), wv[5] -> F1 F2/Qv[6], wv[6] -> F1, wv[7] -> G1};
  (* e^{<alpha_j, X'>} = e^{<alpha_j, X>} e^{<alpha_j, X' - X>} = (1/Q_j) prod_k w_k^Cart[j,k]  (alpha_j = sum_k Cart[j,k] omega_k) *)
  frame = Table[(1/Qv[j]) Times @@ (Array[wv, 7]^Cart[[j]]), {j, 7}];
  claim = {E1/E2, E2/e3, W^2/(Qv[3] wv[2] wv[4] wv[7]), F3/f4, F2/F3, F1/F2, G1/g2} /. wFromRoots;
  chk["A4: e^{<alpha_j, X'>} = e1/e2, e2/e3, w3^2/(Q3 w2 w4 w7), f3/f4, f2/f3, f1/f2, g1/g2 for j = 1..7", Together[(frame /. wFromRoots) - claim] === Table[0, {7}]];
  ctrl["A4: the node monomial without Q3 (w3^2/(w2 w4 w7)) is wrong", Together[(frame[[3]] /. wFromRoots) - (W^2/(wv[2] wv[4] wv[7]) /. wFromRoots)] =!= 0];
  (* the Levi subsystem: positive roots with alpha_3-coordinate 0; its monomials are ratios of two arm variables of one arm *)
  levi = Select[posRoots, #[[3]] == 0 &];
  pairMon[beta_] := Together[Times @@ ((frame /. wFromRoots)^beta)];
  Module[{arms = {{E1, E2, e3}, {F1, F2, F3, f4}, {G1, g2}}, pairs, mons, matched},
   pairs = Flatten[Table[{a, i, j}, {a, 3}, {i, Length[arms[[a]]]}, {j, i + 1, Length[arms[[a]]]}], 2];
   mons = pairMon /@ levi;
   matched = Table[Select[pairs, Together[mons[[k]] - arms[[#[[1]], #[[2]]]]/arms[[#[[1]], #[[3]]]]] === 0 &], {k, Length[levi]}];
   Print["  Levi positive roots and their pairs {arm, i, j} (e^{<beta, X'>} = x_i/x_j): ", Table[{levi[[k]], matched[[k]]}, {k, Length[levi]}]];
   chk["A4: the 10 positive roots of the Levi subsystem (alpha_3-coordinate 0) correspond bijectively to the 3 + 6 + 1 pairs i < j of arm variables of one arm, with e^{<beta, X'>} = x_i/x_j",
    Length[levi] == 10 && AllTrue[matched, Length[#] == 1 &] && Sort[Flatten[matched, 1]] === Sort[pairs]]];
  chk["A4: alpha_3 is the only simple root with alpha_3-coordinate 1, and e^{<alpha_3, X'>} = 1 iff w3^2 = Q3 w2 w4 w7 (the node condition)",
   Together[(frame[[3]] /. wFromRoots) - W^2/(Qv[3] (E1 E2/Qv[1]) (F1 F2 F3/(Qv[6]^2 Qv[5])) G1)] === 0];
  chk["A4: the node monomial in the inner roots: e^{<alpha_3, X'>} = e3 f4 g2/(Q1 Q2 Q3 Q4 Q5 Q6 Q7 w3), so the node condition reads e3 f4 g2 = Q1...Q7 w3",
   Together[(frame[[3]] /. wFromRoots) - e3 f4 g2/((Times @@ QQ) W)] === 0];
  ctrl["A4: the inner-root form without Q7 is wrong", Together[(frame[[3]] /. wFromRoots) - e3 f4 g2/((Times @@ Most[QQ]) W)] =!= 0]];

(* ======================= A5 ======================= *)
section["A5  Lemma 0 data (the character family equals the orbit-sum family)"];
Module[{ht = Total /@ fw},
  Print["  heights of omega_1..omega_7: ", ht];
  chk["A5: ht(omega_i) = 17, 33, 48, 75/2, 26, 27/2, 49/2; omega_3 has the largest height, so a dominant weight with a nonzero omega_3-coefficient has height >= 48 > ht(omega_i), i != 3",
   ht == {17, 33, 48, 75/2, 26, 27/2, 49/2} && Max[Delete[ht, 3]] < ht[[3]] && AllTrue[Flatten[fw], # > 0 &]]];

(* ======================= A6 ======================= *)
section["A6  the polynomial D: degree, leading coefficient, D(0; t), the certified coefficient file"];
twoRho = Total[posRoots];
Print["  2 rho (root coordinates) = ", twoRho, ";  (omega_i)_3 = ", fw[[All, 3]]];
chk["A6: 2 rho = sum of the 63 positive roots = 2 (omega_1 + ... + omega_7) = (34, 66, 96, 75, 52, 27, 49)", twoRho == 2 Total[fw] && twoRho == {34, 66, 96, 75, 52, 27, 49}];
chk["A6: (2 rho)_3 = 96 and (omega_i)_3 = (4, 8, 12, 9, 6, 3, 6) >= 3: every monomial y^n of Disc (n . omega <= 2 rho) has 12 n_3 <= 96, so n_3 <= 8, with n_3 = 8 only for n = 8 e_3",
  twoRho[[3]] == 96 && fw[[All, 3]] == {4, 8, 12, 9, 6, 3, 6} && Min[Delete[fw[[All, 3]], 3]] >= 1 && Quotient[96, fw[[3, 3]]] == 8 && Mod[96, fw[[3, 3]]] == 0];
ctrl["A6: the alpha_3-bound is not vacuous: n = 8 e_3 + e_6 violates it (96 + 3 > 96)", 8 fw[[3, 3]] + fw[[6, 3]] > twoRho[[3]]];
chk["A6: <beta, d> = beta . dd >= 1 for every positive root (so |e^{<beta, X(t)>}| = e^{t beta.dd} != 1 for t != 0 and D(0; t) = Delta(X(t)) != 0)", Min[posRoots . dd] == 1];
chk["A6: <2 rho, d> = 855", twoRho . dd == 855];
coefFile = projDir <> "/work/route2e7/cert7/data/e7-coef.m";
Module[{h = IntegerString[Global`pkgFileHash[coefFile, "SHA256"], 16, 64], cf},
  Print["  coefficient file sha256 ", h];
  chk["A6: the exact coefficient file is the certified one (sha256 359e0408...b406)", h === "359e04088bb6456ac0109c6397d6cb5222474eeb4d13b8dac06a65deeb5eb406"];
  cf = Global`pkgGet[coefFile];
  chk["A6: K = (855, 753, 651, 548, 444, 339, 232, 122, 0): a_m(t) has q-exponents |k| <= 2 K_m (q = e^{t/2}); K_0 = <2 rho, d>; K_8 = 0", cf["K"] == {855, 753, 651, 548, 444, 339, 232, 122, 0}];
  chk["A6: row m = 8 of the exact coefficients is the single coordinate vector -27648 e_1 at k = 0: a_8(t) = -27648 for all t (e7coef-crt check (3), re-read)",
   cf["coords"][[9]] === {UnitVector[32, 1] (-27648)}];
  (* consistency (not used in the proof): the exponent bound K_m of a_m (sharp: e7coef-crt check (6)) is the sum of the 8 - m largest levels,
     as the Newton polygon of D(Lambda; t) = c_8 prod (Lambda - u_b(t)) with |u_b| ~ e^{L_b t} requires *)
  Module[{lv = Sort[cor[#]["level"] & /@ cornerNames, Greater]},
   chk["A6: K_m = sum of the (8 - m) largest levels of the corner table, m = 0..8 (K_7 = 122, K_6 = 122 + 110, ..., K_0 = 855)", cf["K"] == Table[Total[Take[lv, 8 - m]], {m, 0, 8}]];
   ctrl["A6: with the level of p6 changed from 122 to 121 the K_m do not match", cf["K"] =!= Table[Total[Take[Sort[ReplacePart[lv, 1 -> 121], Greater], 8 - m]], {m, 0, 8}]]];
  ctrl["A6: row m = 7 is NOT constant in t (some coefficient with k != 0 is nonzero)", Count[cf["coords"][[8]], v_ /; v =!= ConstantArray[0, 32]] > 1]];
(* consistency: sum_p varpi_p = 2 rho and c_8 = -1/prod lambda*_p (r = 0); via Steps 3-5 this gives c_8 independently of the certificate *)
Module[{vs = cor[#]["varpi"] & /@ cornerNames, prodLam},
  chk["A6: sum over the eight corners of varpi_p = 2 rho (root coordinates), so prod_p kappa_p = e^{<2 rho, X>}", Total[vs] == twoRho];
  prodLam = Times @@ ((cor[#]["lamStar"] & /@ cornerNames) /. Global`r -> 0);
  Print["  prod_p lambda*_p at r = 0: ", prodLam];
  chk["A6: prod_p lambda*_p (r = 0) = 1/27648, so -1/prod lambda* = -27648 = c_8 (Delta(X(t)) = -e^{<2 rho, X>} (1 + o(1)) and D(0) = c_8 prod u_b)", prodLam == 1/27648 && -1/prodLam == -27648];
  ctrl["A6: with lambda*_{p6} = +27/256 the consistency fails", -1/(prodLam (-1)) =!= -27648];
  ctrl["A6: with varpi_{p6} replaced by varpi_{E5&E6} the sum is not 2 rho", Total[ReplacePart[vs, 7 -> cor["E5&E6"]["varpi"]]] =!= twoRho]];

(* ======================= A7 ======================= *)
section["A7  the corner table: entries and conventions"];
brief = <|"C-" -> {"4", "C", 102, (1 - Global`r)^2, -Global`r (Qv[2] + Qv[4] + Qv[7]), 5/2},
   "C+" -> {"1", "C", 102, (1 + Global`r)^2, Global`r (Qv[2] + Qv[4] + Qv[7]), 5/2},
   "E2&E1" -> {"3", "A1", 103, -1/4, -Qv[1]/2 - 2 Qv[2], 2}, "p1" -> {"2", "A2", 105, 4/27, -3 Qv[1]/2, 2},
   "E4&E5" -> {"3'", "A1", 104, -1/4, -2 Qv[4] - Qv[5]/2, 3}, "E5&E6" -> {"2'", "A2", 110, 4/27, -3 Qv[5]/2 - 2 Qv[6]/3, 5},
   "p6" -> {"1'", "A3", 122, -27/256, -4 Qv[6]/3, 7}, "p7" -> {"2''", "A1", 107, -1/4, -2 Qv[7], 6}|>;
chk["A7: the corner table of the brief (label, model, L_p, lambda*, c_p, g_p) equals LR7/a1/e7-corners.m in all eight rows",
  AllTrue[cornerNames, Module[{c = cor[#], b = brief[#]}, c["label"] === b[[1]] && c["model"] === b[[2]] && c["level"] === b[[3]] &&
      Expand[c["lamStar"] - b[[4]]] === 0 && Expand[c["c"] - b[[5]]] === 0 && c["g"] === b[[6]]] &]];
chk["A7: L_p = <varpi_p, d> = varpi . dd and phi_p/pi = -(varpi . marks)/24, i.e. <varpi_p, X(t)> = L_p t + i phi_p exactly",
  AllTrue[cornerNames, cor[#]["level"] == cor[#]["varpi"] . dd && cor[#]["phaseOverPi"] == -(cor[#]["varpi"] . marks)/24 &]];
chk["A7: varpi_p - omega_3 is as stored, with non-negative coordinates, and kappa_p/kappa_C = Q^-(varpi_p - omega_3)",
  AllTrue[cornerNames, cor[#]["varpiMinusOmega3"] == cor[#]["varpi"] - fw[[3]] && AllTrue[cor[#]["varpiMinusOmega3"], # >= 0 &] &&
      Together[cor[#]["kappaOverKappaC"] - 1/(Times @@ (QQ^cor[#]["varpiMinusOmega3"]))] === 0 &]];
chk["A7: exp(log lambda*_can) = lambda*_p exactly for all eight corners (A1: i pi - log 4, A2: -log(27/4), A3: i pi - log(256/27), C: 2 Log(1 -+ r))",
  AllTrue[cornerNames, Together[Exp[cor[#]["logLamStarCan"]] - cor[#]["lamStar"]] === 0 &]];
Module[{lam, v},
  chk["A7: lambda* is the critical value of the model: disc_v(v^2 - v - lam) = 0 at -1/4, disc_v(v^3 - v^2 + lam) = 0 at 4/27, disc_v(v^4 - v^3 - lam) = 0 at -27/256",
   (Discriminant[v^2 - v - lam, v] /. lam -> -1/4) == 0 && (Discriminant[v^3 - v^2 + lam, v] /. lam -> 4/27) == 0 && (Discriminant[v^4 - v^3 - lam, v] /. lam -> -27/256) == 0];
  chk["A7: A_n critical values (-1)^n n^n/(n+1)^(n+1): -1/4, 4/27, -27/256", Table[(-1)^n n^n/(n + 1)^(n + 1), {n, 3}] == {-1/4, 4/27, -27/256}];
  ctrl["A7: lambda = +27/256 is not a critical value of v^4 - v^3 - lam", (Discriminant[v^4 - v^3 - lam, v] /. lam -> 27/256) != 0]];
Module[{W, rr},
  chk["A7: the node model (1 - w3)(1 - Q3/w3) at Q3 = r^2 has the critical points w3 = +-r with values (1 - r)^2 (C-) and (1 + r)^2 (C+)",
   Together[(D[(1 - W) (1 - rr^2/W), W] /. W -> rr)] === 0 && Together[(D[(1 - W) (1 - rr^2/W), W] /. W -> -rr)] === 0 &&
    Expand[((1 - W) (1 - rr^2/W) /. W -> rr) - (1 - rr)^2] === 0 && Expand[((1 - W) (1 - rr^2/W) /. W -> -rr) - (1 + rr)^2] === 0]];
Module[{tt, xk, Qk, rr},
  xk = -2 Pi I marks/48 + dd tt; Qk = Exp[-xk]; rr = Exp[-xk[[3]]/2];
  chk["A7: x_3 = t - i pi/6, Q_k = e^{i pi marks_k/24} e^{-dd_k t}, r = e^{-x_3/2} = e^{i pi/12} e^{-t/2}, r^2 = Q_3",
   Simplify[xk[[3]] - (tt - I Pi/6)] === 0 && Simplify[Qk - Exp[I Pi marks/24] Exp[-dd tt]] === Table[0, {7}] && Simplify[rr - Exp[I Pi/12] Exp[-tt/2]] === 0 && Simplify[rr^2 - Qk[[3]]] === 0]];
chk["A7: label <-> corner map (cornerOfLabel) is the inverse of the table's labels; tracker order {2, 4, 2', 1, 1', 2'', 3', 3}",
  AllTrue[cornerNames, cornerOfLabel[labelOf[#]] === # &] && corTab["trackerOrder"] === {"2", "4", "2'", "1", "1'", "2''", "3'", "3"}];
chk["A7: the levels are 102 (C-, C+), 103, 104, 105, 107, 110, 122, pairwise distinct apart from the C pair", Module[{lv = cor[#]["level"] & /@ cornerNames},
   lv == {102, 102, 103, 105, 104, 110, 122, 107} && Length[Union[lv]] == 7]];
summaryExit[];
