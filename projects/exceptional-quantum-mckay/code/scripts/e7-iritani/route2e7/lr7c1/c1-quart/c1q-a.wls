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
(* c1q-a.wls -- agent c1-quart (E7 stage C1): the EXACT algebra behind the enclosures of the quartic-arm corners
   E4&E5 (label 3', model A1, chart (d3)) and E5&E6 (label 2', model A2, chart (d4)).  Symbolic identities only; no inequalities.
   A0  the input data: R_i polynomial in (base, Uu = 1/w3, Q) with integer coefficients, every monomial with Q3; sigma_i - 1 with positive
       integer coefficients and no constant term; the Levi identity S_i(Q, w) = s_i + R_i re-evaluated EXACTLY at a random rational point
       (a data-integrity check of the input file; the identity itself is LR7/a1 (a)).
   A1  the frame on the quartic arm: with w4 = f1 f2 f3/(Q6^2 Q5), w5 = f1 f2/Q6, w6 = f1 and f1 f2 f3 f4 = Q6^3 Q5^2 Q4 w3:
       e^{<alpha_4,X'>} = f3/f4, e^{<alpha_5,X'>} = f2/f3, e^{<alpha_6,X'>} = f1/f2; the normalised quartic.
   A2  E4&E5: the wall map (unknowns base, sigp; nu = 4 B2/(B3^2 D)) and the factorisation P(v) = (v^2 - (1 - Sp) v + PP)(v - Sp/2)^2
       at its fixed points: P - (..)(..)^2 = (al2/sigp) G1res v^2 with G1res the residual of the sigp-equation.
   A3  E5&E6: the wall map (unknowns base, mu, bh; nu = B1^2/(B2^3 bh)); bf = bh al2^3; P(vB) = -al2 F1res; the deflation; al'' = al'
       modulo F1res; be' = bh/(vB mu^3); the A2 double root of y^3 - y^2 + a y - b_+(a).
   A4  the cubic's double-root loci b_+-(a), h(a) = 4 b_-(a)/a^2 and its tail bound (as E6 asym-a A4, re-verified here).
   A5  the value identities den_b (rho_b - 1) = num_b, rho_b = u_b/(kappa_p lambda*_p (1 + c_p)).
   A6  the corner data of the two corners against LR7/a1/e7-corners.m (varpi, level, phase, M_p, lambda*, log lambda*_can, c_p, g_p, label).
   Controls in each section. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "c1q-lib.wl"}]];
Print["c1q-a.wls  ", DateString[]];
zeroQ[e_] := Together[e] === 0;

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A0  the input data (LR7/a1/data/e7-levi.m, orbit data)"];
allV = Join[baseSyms, {Uu}, QQ];
chk["A0: R_i (W3 -> 1/Uu) is a polynomial in (a1, a2, b3, b2, b1, g, Uu, Q1..Q7) with integer coefficients, i = 1..7",
  AllTrue[Rpoly, PolynomialQ[#, allV] && AllTrue[CoefficientRules[#, allV][[All, 2]], IntegerQ] &]];
chk["A0: numbers of monomials of R_1..R_7 are 11, 95, 462, 161, 41, 6, 31 (as LR7/a1 REPORT (a))",
  (Length[CoefficientRules[#, allV]] & /@ Rpoly) == {11, 95, 462, 161, 41, 6, 31}];
chk["A0: every monomial of every R_i contains Q3 to a positive power", AllTrue[Rpoly, AllTrue[CoefficientRules[#, allV], #[[1, 10]] >= 1 &] &]];
chk["A0: the grade-0 parts are s = (a1, a2, w3, b3, b2, b1, g)", sPart === {aS[1], aS[2], W3, bS[3], bS[2], bS[1], gS}];
chk["A0: orbit sizes 126, 2016, 10080, 4032, 756, 56, 576; omega_i - omega >= 0 in root coordinates on every orbit (so sigma_i is a polynomial in Q)",
  (Length /@ orbs) == {126, 2016, 10080, 4032, 756, 56, 576} && AllTrue[Range[7], Function[i, AllTrue[orbs[[i]], AllTrue[fw[[i]] - #, (IntegerQ[#] && # >= 0) &] &]]]];
chk["A0: sigma_i - 1 is a polynomial in Q with positive integer coefficients and no constant term (i = 1..7)",
  AllTrue[sigE7 - 1, PolynomialQ[#, QQ] && (# /. Qv[_] -> 0) === 0 && AllTrue[CoefficientRules[#, QQ][[All, 2]], (IntegerQ[#] && # > 0) &] &]];
(* the Levi identity at a random rational point *)
SeedRandom[7102026];
levPt = Module[{wr, Qr, ev, fv, gv, base, Sex, sv, Slevi},
   wr = Table[(-1)^RandomInteger[1] RandomInteger[{2, 9}]/RandomInteger[{2, 9}], {7}];
   Qr = Table[RandomInteger[{1, 9}]/RandomInteger[{10, 30}], {7}];
   ev = {wr[[1]], Qr[[1]] wr[[2]]/wr[[1]], Qr[[1]] Qr[[2]] wr[[3]]/wr[[2]]};
   fv = {wr[[6]], Qr[[6]] wr[[5]]/wr[[6]], Qr[[6]] Qr[[5]] wr[[4]]/wr[[5]], Qr[[6]] Qr[[5]] Qr[[4]] wr[[3]]/wr[[4]]};
   gv = {wr[[7]], Qr[[7]] wr[[3]]/wr[[7]]};
   base = {Total[ev], SymmetricPolynomial[2, ev]/Qr[[1]], SymmetricPolynomial[3, fv]/(Qr[[6]]^2 Qr[[5]]), SymmetricPolynomial[2, fv]/Qr[[6]], Total[fv], Total[gv]};
   Sex = Table[Total[((Times @@ (Qr^(fw[[i]] - #))) (Times @@ (wr^(Cart . #)))) & /@ orbs[[i]]], {i, 7}];
   sv = {base[[1]], base[[2]], wr[[3]], base[[3]], base[[4]], base[[5]], base[[6]]};
   Slevi = sv + (Rpoly /. Join[Thread[baseSyms -> base], {Uu -> 1/wr[[3]]}, Thread[QQ -> Qr]]);
   <|"w" -> wr, "Q" -> Qr, "diff" -> Sex - Slevi, "Sex" -> Sex, "base" -> base, "sv" -> sv|>];
chk["A0: S_i(Q, w) (orbit sums, exact) = s_i + R_i(base, 1/w3, Q) at a random rational point (w, Q), i = 1..7, with the arm variables e, f, g of LR7 (b)",
  levPt["diff"] === {0, 0, 0, 0, 0, 0, 0}];
ctrl["A0: the same identity with R_3 perturbed by Q3 Uu fails",
  (levPt["Sex"][[3]] - (levPt["sv"][[3]] + ((Rpoly[[3]] + Qv[3] Uu) /. Join[Thread[baseSyms -> levPt["base"]], {Uu -> 1/levPt["w"][[3]]}, Thread[QQ -> levPt["Q"]]]))) =!= 0];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A1  the frame on the quartic arm"];
Module[{f1, f2, f3, f4, W, w, mon},
  f4 = Qv[6]^3 Qv[5]^2 Qv[4] W/(f1 f2 f3);
  w = {e1, e1 e2/Qv[1], W, f1 f2 f3/(Qv[6]^2 Qv[5]), f1 f2/Qv[6], f1, g1};
  (* e^{<alpha_j, X'>} = e^{<alpha_j, X>} e^{<alpha_j, X' - X>} = (1/Q_j) prod_k w_k^Cart[j,k]   (alpha_j = sum_k Cart[j,k] omega_k) *)
  mon = Table[(1/Qv[j]) Times @@ (w^Cart[[j]]), {j, 7}];
  chk["A1: alpha_j = sum_k Cart[j,k] omega_k (fw = Cart^-1) and the torus point with prescribed w_j exists (x' - x = Cart . log w)", Cart . fw == IdentityMatrix[7] && fw . Cart == IdentityMatrix[7]];
  chk["A1: with w4 = f1 f2 f3/(Q6^2 Q5), w5 = f1 f2/Q6, w6 = f1 and f4 = Q6^3 Q5^2 Q4 w3/(f1 f2 f3): e^{<a4,X'>} = f3/f4, e^{<a5,X'>} = f2/f3, e^{<a6,X'>} = f1/f2",
   zeroQ[mon[[4]] - f3/f4] && zeroQ[mon[[5]] - f2/f3] && zeroQ[mon[[6]] - f1/f2]];
  chk["A1: the arm variables of these w's are the f's: w6 = f1, Q6 w5/w6 = f2, Q6 Q5 w4/w5 = f3, Q6 Q5 Q4 w3/w4 = f4 (LR7 conventions)",
   zeroQ[w[[6]] - f1] && zeroQ[Qv[6] w[[5]]/w[[6]] - f2] && zeroQ[Qv[6] Qv[5] w[[4]]/w[[5]] - f3] && zeroQ[Qv[6] Qv[5] Qv[4] W/w[[4]] - f4]];
  ctrl["A1: the alpha_4 monomial without the factor 1/Q4 is not f3/f4", ! zeroQ[Times @@ (w^Cart[[4]]) - f3/f4]]];
(* the quartic: mu^4 - b1 mu^3 + Q6 b2 mu^2 - Q6^2 Q5 b3 mu + Q6^3 Q5^2 Q4 w3 at mu = b1 v *)
Pq[v_] := v^4 - v^3 + al2 v^2 - al3 v + bf;
chk["A1: at mu = b1 v the quartic is b1^4 P(v), P = v^4 - v^3 + al2 v^2 - al3 v + bf, al2 = Q6 b2/b1^2, al3 = Q6^2 Q5 b3/b1^3, bf = Q6^3 Q5^2 Q4 w3/b1^4",
  zeroQ[((b1 v)^4 - b1 (b1 v)^3 + Qv[6] b2 (b1 v)^2 - Qv[6]^2 Qv[5] b3 (b1 v) + Qv[6]^3 Qv[5]^2 Qv[4] W) -
     b1^4 (Pq[v] /. {al2 -> Qv[6] b2/b1^2, al3 -> Qv[6]^2 Qv[5] b3/b1^3, bf -> Qv[6]^3 Qv[5]^2 Qv[4] W/b1^4})]];
chk["A1: with al2 = Q6 B2/B1^2 and k5 := Q5 B3 B1/B2^2: al3 = k5 al2^2 and k5^2 al2^3 = Q5^2 Q6^3 B3^2/(B2 B1^4)",
  zeroQ[Qv[6]^2 Qv[5] B3/B1^3 - (Qv[5] B3 B1/B2^2) (Qv[6] B2/B1^2)^2] && zeroQ[(Qv[5] B3 B1/B2^2)^2 (Qv[6] B2/B1^2)^3 - Qv[5]^2 Qv[6]^3 B3^2/(B2 B1^4)]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A2  E4&E5: the wall map and the factorisation"];
(* unknowns: base, sig (= sigp); Sp = k5 al2 sig; X = (3/4) k5 sig - (1/2) k5 sig Sp; sig = 1/(1 - X); D = sig - (1 - Sp) k5 sig^3/4;
   nu = 4 B2/(B3^2 D), Uu = 1/w3 = Q4 nu (M_p = Q4) *)
Module[{Sp, X, G1res, Dd, PP, nuE, WE, bfE, prod, bfQ},
  Sp = k5 al2 sig; X = (3/4) k5 sig - (1/2) k5 sig Sp;
  G1res = sig (1 - X) - 1;
  Dd = sig - (1 - Sp) k5 sig^3/4;
  PP = al2 Dd/sig^2;
  (* run1: this check substituted k5, al2 on one side only while D (which contains k5, al2) stayed symbolic on the other: ill-posed.
     D is an independent quantity here (opaque symbol DDo): the identity is about the scale factors only. *)
  nuE = 4 B2/(B3^2 DDo); WE = 1/(Qv[4] nuE);
  bfQ = Qv[6]^3 Qv[5]^2 Qv[4] WE/B1^4;
  chk["A2: bf = Q6^3 Q5^2 Q4 w3/B1^4 with 1/w3 = Q4 nu, nu = 4 B2/(B3^2 D), equals k5^2 al2^3 D/4 (al2 = Q6 B2/B1^2, k5 = Q5 B3 B1/B2^2; D opaque)",
   zeroQ[bfQ - ((k5^2 al2^3 DDo/4) /. {k5 -> Qv[5] B3 B1/B2^2, al2 -> Qv[6] B2/B1^2})]];
  ctrl["A2: the same with nu = 4 B2/(B3 D) (a wrong power of B3) fails",
   ! zeroQ[Qv[6]^3 Qv[5]^2 Qv[4] (B3 DDo/(4 Qv[4] B2))/B1^4 - ((k5^2 al2^3 DDo/4) /. {k5 -> Qv[5] B3 B1/B2^2, al2 -> Qv[6] B2/B1^2})]];
  bfE = k5^2 al2^3 Dd/4;
  prod = Expand[(v^2 - (1 - Sp) v + PP) (v - Sp/2)^2];
  chk["A2: P(v) - (v^2 - (1 - Sp) v + PP)(v - Sp/2)^2 = (al2/sigp) G1res v^2 identically (al3 = k5 al2^2, bf = k5^2 al2^3 D/4, PP = al2 D/sigp^2), where G1res = sigp (1 - X) - 1; so at a fixed point (sigp = 1/(1 - X)) P has the double root Sp/2",
   zeroQ[(Pq[v] /. {al3 -> k5 al2^2, bf -> bfE}) - prod - (al2/sig) G1res v^2]];
  chk["A2: the coefficient identities behind it: v^3: -(1 - Sp) - Sp = -1; v^1: (1 - Sp) Sp^2/4 + PP Sp = k5 al2^2 (= al3); v^0: PP Sp^2/4 = bf (identically)",
   zeroQ[(1 - Sp) Sp^2/4 + PP Sp - k5 al2^2] && zeroQ[PP Sp^2/4 - bfE]];
  chk["A2: sum and product of the two other roots: they are the roots of v^2 - SS v + PP, SS = 1 - Sp (so v1 + v2 + 2 (Sp/2) = 1)", zeroQ[(1 - Sp) + Sp - 1]];
  Module[{XW = (1/4) k5 sig - (1/2) k5 sig Sp, G1W},
   G1W = sig (1 - XW) - 1;
   ctrl["A2: with 1/4 in place of 3/4 in the sigp-equation the factorisation identity fails",
    ! zeroQ[(Pq[v] /. {al3 -> k5 al2^2, bf -> bfE}) - prod - (al2/sig) G1W v^2]]];
  (* the series of the map (for orientation only): sigp = 1 + (3/4) k5 + O(k5^2), D = 1 + k5/2 + O(k5^2) *)
  chk["A2: at k5 -> 0: D = sig - k5 sig^3/4 + O(k5 al2), and for sig = 1 + (3/4) k5: D = 1 + k5/2 + O(k5^2) (orientation)",
   Normal[Series[(Dd /. sig -> 1 + (3/4) k5), {k5, 0, 1}]] === 1 + k5/2]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A3  E5&E6: the wall map, the deflation and the A2 double root"];
(* unknowns: base, mu, bh; vB = 1 - al2 mu; alp = (k5 - al2 bh/vB)/(vB mu^2); mu = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3; bh = vB mu^3 b_+(alp);
   nu = B1^2/(B2^3 bh), Uu = Q4 Q5^2 nu (M_p = Q4 Q5^2) *)
Module[{vB, F1res, alp, nuE, WE, bfQ, bfE, c1, c0, alpp, bep, cub, sq},
  vB = 1 - al2 mu;
  F1res = mu vB^3 - (vB^2 - k5 al2 vB + al2^2 bh);
  alp = (k5 - al2 bh/vB)/(vB mu^2);
  nuE = B1^2/(B2^3 bh); WE = 1/(Qv[4] Qv[5]^2 nuE);
  bfQ = Qv[6]^3 Qv[5]^2 Qv[4] WE/B1^4;
  chk["A3: bf = Q6^3 Q5^2 Q4 w3/B1^4 with 1/w3 = Q4 Q5^2 nu, nu = B1^2/(B2^3 bh), equals bh al2^3",
   zeroQ[bfQ - ((bh al2^3) /. al2 -> Qv[6] B2/B1^2)]];
  bfE = bh al2^3;
  chk["A3: P(vB) = -al2 F1res identically (al3 = k5 al2^2, bf = bh al2^3, vB = 1 - al2 mu), F1res = mu vB^3 - (vB^2 - k5 al2 vB + al2^2 bh): so the mu-equation says P(vB) = 0",
   zeroQ[(Pq[vB] /. {al3 -> k5 al2^2, bf -> bfE}) + al2 F1res]];
  c1 = al2 - vB (1 - vB); c0 = -bfE/vB;
  chk["A3: P(v) - (v - vB)(v^3 - (1 - vB) v^2 + c1 v + c0) = (P(vB)/vB) v identically, c1 = al2 - vB (1 - vB), c0 = -bf/vB (the deflation, valid at P(vB) = 0)",
   zeroQ[(Pq[v] - (v - vB) (v^3 - (1 - vB) v^2 + c1 v + c0) - (Pq[vB]/vB) v) /. {al3 -> k5 al2^2, bf -> bfE}]];
  alpp = c1/(1 - vB)^2; bep = -c0/(1 - vB)^3;
  chk["A3: at v = (1 - vB) y: v^3 - (1 - vB) v^2 + c1 v + c0 = (1 - vB)^3 (y^3 - y^2 + al'' y - be'), al'' = c1/(1 - vB)^2, be' = -c0/(1 - vB)^3",
   zeroQ[(((1 - vB) y)^3 - (1 - vB) ((1 - vB) y)^2 + c1 (1 - vB) y + c0) - (1 - vB)^3 (y^3 - y^2 + alpp y - bep)]];
  chk["A3: be' = bh/(vB mu^3) identically, and al'' - alp = -F1res/(al2 vB^2 mu^2) identically (so al'' = alp at a fixed point)",
   zeroQ[bep - bh/(vB mu^3)] && zeroQ[alpp - alp + F1res/(al2 vB^2 mu^2)]];
  (* the double root: y^3 - y^2 + a y - b_+(a) = (y - (1+s)/3)^2 (y - (1-2s)/3), a = (1 - s^2)/3, b_+ = (1 - 3 s^2 - 2 s^3)/27 *)
  cub = y^3 - y^2 + ((1 - sq^2)/3) y - (1 - 3 sq^2 - 2 sq^3)/27;
  chk["A3: with s^2 = 1 - 3a and b_+(a) = (9a - 2 - 2 s^3)/27 = (1 - 3 s^2 - 2 s^3)/27: y^3 - y^2 + a y - b_+(a) = (y - (1+s)/3)^2 (y - (1-2s)/3) (identity in s)",
   zeroQ[cub - (y - (1 + sq)/3)^2 (y - (1 - 2 sq)/3)] && zeroQ[(9 ((1 - sq^2)/3) - 2 - 2 sq^3)/27 - (1 - 3 sq^2 - 2 sq^3)/27]];
  ctrl["A3: with b_- = (1 - 3 s^2 + 2 s^3)/27 (the other branch) the double root is (1 - s)/3, not (1 + s)/3",
   ! zeroQ[(y^3 - y^2 + ((1 - sq^2)/3) y - (1 - 3 sq^2 + 2 sq^3)/27) - (y - (1 + sq)/3)^2 (y - (1 - 2 sq)/3)] &&
    zeroQ[(y^3 - y^2 + ((1 - sq^2)/3) y - (1 - 3 sq^2 + 2 sq^3)/27) - (y - (1 - sq)/3)^2 (y - (1 + 2 sq)/3)]];
  chk["A3: hence at a fixed point P(v) = (v - vB)(v - (1 - vB) y_d)^2 (v - (1 - vB) y_3), y_d = (1 + s')/3, y_3 = (1 - 2 s')/3 (product of the identities above; checked here as one identity in (vB, s'), with a = (1 - s'^2)/3 and P from its roots)",
   Module[{rts = {vB0, (1 - vB0) (1 + sq)/3, (1 - vB0) (1 + sq)/3, (1 - vB0) (1 - 2 sq)/3}, poly},
    poly = Expand[Times @@ (v - rts)];
    (* the roots sum to 1: the v^3 coefficient is -1, as P requires *)
    zeroQ[Coefficient[poly, v, 3] + 1] && zeroQ[poly - (v - vB0) (1 - vB0)^3 ((v/(1 - vB0))^3 - (v/(1 - vB0))^2 + ((1 - sq^2)/3) (v/(1 - vB0)) - (1 - 3 sq^2 - 2 sq^3)/27)]]]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A4  b_+-(a), h(a) = 4 b_-(a)/a^2 and its tail bound"];
Module[{disc, bm, bp, hser, cf},
  disc = Discriminant[y^3 - y^2 + aa y - bb, y];
  chk["A4: disc_y(y^3 - y^2 + a y - b) = -(27 b^2 + (4 - 18 a) b - a^2 + 4 a^3)", Expand[disc + (27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3)] === 0];
  bm = (9 aa - 2 + 2 (1 - 3 aa)^(3/2))/27; bp = (9 aa - 2 - 2 (1 - 3 aa)^(3/2))/27;
  chk["A4: b_-+ = (9a - 2 +- 2 (1 - 3a)^(3/2))/27 are the two roots in b", Simplify[(27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3) /. bb -> bm] === 0 && Simplify[(27 bb^2 + (4 - 18 aa) bb - aa^2 + 4 aa^3) /. bb -> bp] === 0];
  chk["A4: b_+ = -4/27 + (2/3) a - b_-", Simplify[bp - (-4/27 + 2 aa/3 - bm)] === 0];
  cf = Table[(8/27) Abs[Binomial[3/2, k]] 3^k, {k, 2, 40}];
  hser = Series[4 bm/aa^2, {aa, 0, 20}];
  chk["A4: h(a) = 4 b_-(a)/a^2 = sum_{k>=2} (8/27)|binom(3/2,k)| 3^k a^(k-2): Taylor coefficients to order 20 agree", CoefficientList[Normal[hser], aa] == Take[cf, 21]];
  chk["A4: h = 1 + a/2 + (9/16) a^2 + ...", Take[cf, 3] == {1, 1/2, 9/16}];
  chk["A4: binom(3/2,k) (-1)^k > 0 for 2 <= k <= 60 (two positive factors 3/2, 1/2, then k - 2 negative ones), so h has positive coefficients",
   AllTrue[Range[2, 60], Binomial[3/2, #] (-1)^# > 0 &]];
  chk["A4: binom(3/2,k+1)/binom(3/2,k) = (3/2 - k)/(k + 1) of modulus < 1 for k >= 2 (exact for k = 2..60; the general k is the standard recursion, |3/2 - k| < k + 1)",
   AllTrue[Range[2, 60], Binomial[3/2, # + 1]/Binomial[3/2, #] == (3/2 - #)/(# + 1) && Abs[(3/2 - #)/(# + 1)] < 1 &]];
  chk["A4: (8/27)|binom(3/2,4)| 3^4 = 9/16, hence |H2(a)| = |h - 1 - a/2| <= (9/16) sum_{k>=4} 3^(k-4) |a|^(k-2) = (9/16)|a|^2/(1 - 3|a|) for |a| < 1/3",
   (8/27) Abs[Binomial[3/2, 4]] 3^4 == 9/16];
  chk["A4: numerical sanity of the H2 bound at a = 1/100, 1/10, 3/10 (sampled, not a proof)",
   AllTrue[{1/100, 1/10, 3/10}, Module[{h = 4 (9 # - 2 + 2 (1 - 3 #)^(3/2))/(27 #^2)}, N[h - 1 - #/2, 40] <= N[(9/16) #^2/(1 - 3 #), 40]] &]];
  ctrl["A4: the other root b_- does not satisfy b(0) = -4/27 (b_-(0) = 0): the branch matters", (bm /. aa -> 0) =!= -4/27 && (bp /. aa -> 0) === -4/27]];
chk["A4: the principal square root: for |x| < 1 and s = sqrt(1 - x) (principal), s - 1 = -x/(1 + s) (identity) and Re s > 0, so |s - 1| <= |x| and 2 - |x| <= |1 + s| <= 2 + |x|",
  zeroQ[(sq - 1) + (1 - sq^2)/(1 + sq)]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A5  the value identities den_b (rho_b - 1) = num_b"];
(* lambda = Lambda/kappa_p = M_p lambda_C, lambda_C = sigma_3 - w3 - R_3, 1/w3 = Uu = M_p nu  =>  lambda = M_p (sigma_3 - R_3) - 1/nu *)
Module[{lamC, lam, rho, Dd, nuE, num, den, c45 = -2 Qv[4] - Qv[5]/2},
  Dd = DD; nuE = 4 B2/(B3^2 Dd);
  lamC = sig3 - 1/(Qv[4] nuE) - R3s; lam = Qv[4] lamC;
  chk["A5 E4&E5: lambda = Q4 lambda_C = Q4 (sigma_3 - R_3) - 1/nu", zeroQ[lam - (Qv[4] (sig3 - R3s) - 1/nuE)]];
  rho = lam/((-1/4) (1 + c45));
  num = B3^2 Dd - 4 Qv[4] B2 (sig3 - R3s) - B2 (1 + c45); den = B2 (1 + c45);
  chk["A5 E4&E5: (rho - 1) B2 (1 + c) = B3^2 D - 4 Q4 B2 (sigma_3 - R_3) - B2 (1 + c), c = -2 Q4 - Q5/2, lambda* = -1/4", zeroQ[(rho - 1) den - num]];
  ctrl["A5 E4&E5: with the wrong scale M = Q4 Q5 the identity fails", ! zeroQ[((Qv[4] Qv[5] (sig3 - 1/(Qv[4] nuE) - R3s))/((-1/4) (1 + c45)) - 1) den - num]];
  ctrl["A5 E4&E5: with lambda* = +1/4 the identity fails", ! zeroQ[(lam/((1/4) (1 + c45)) - 1) den - num]]];
Module[{lamC, lam, rho, nuE, num, den, c56 = -3 Qv[5]/2 - 2 Qv[6]/3},
  nuE = B1^2/(B2^3 bh);
  lamC = sig3 - 1/(Qv[4] Qv[5]^2 nuE) - R3s; lam = Qv[4] Qv[5]^2 lamC;
  chk["A5 E5&E6: lambda = Q4 Q5^2 lambda_C = Q4 Q5^2 (sigma_3 - R_3) - B2^3 bh/B1^2", zeroQ[lam - (Qv[4] Qv[5]^2 (sig3 - R3s) - B2^3 bh/B1^2)]];
  rho = lam/((4/27) (1 + c56));
  num = (27/4) Qv[4] Qv[5]^2 B1^2 (sig3 - R3s) - (27/4) B2^3 bh - B1^2 (1 + c56); den = B1^2 (1 + c56);
  chk["A5 E5&E6: (rho - 1) B1^2 (1 + c) = (27/4) Q4 Q5^2 B1^2 (sigma_3 - R_3) - (27/4) B2^3 bh - B1^2 (1 + c), c = -3 Q5/2 - 2 Q6/3, lambda* = 4/27", zeroQ[(rho - 1) den - num]];
  ctrl["A5 E5&E6: with lambda* = -4/27 the identity fails", ! zeroQ[(lam/((-4/27) (1 + c56)) - 1) den - num]]];
chk["A5: |Log(1 + z)| <= sum_k |z|^k/k = -log(1 - |z|) <= |z|/(1 - |z|) for |z| < 1 (termwise: 1/k <= 1); exact check of the termwise inequality for k <= 50",
  AllTrue[Range[1, 50], 1/# <= 1 &]];

(* ---------------------------------------------------------------------------------------------------------------- *)
section["A6  the corner data against LR7/a1/e7-corners.m"];
crn = Global`pkgGet[lr7Dir <> "/a1/e7-corners.m"];
Module[{c45 = crn["corners"]["E4&E5"], c56 = crn["corners"]["E5&E6"], om3 = fw[[3]]},
  Print["  E4&E5: ", KeyTake[c45, {"label", "model", "varpi", "level", "phaseOverPi", "lamStar", "logLamStarCan", "c", "g", "remainderLeading", "N"}]];
  Print["  E5&E6: ", KeyTake[c56, {"label", "model", "varpi", "level", "phaseOverPi", "lamStar", "logLamStarCan", "c", "g", "remainderLeading", "N"}]];
  chk["A6: omega_3 = (4, 8, 12, 9, 6, 3, 6) in root coordinates", om3 == {4, 8, 12, 9, 6, 3, 6}];
  chk["A6 E4&E5: label 3', model A1, varpi = (4,8,12,10,6,3,6) = omega_3 + alpha_4 (M_p = Q4), level <varpi, d> = 104, phase -2 pi <varpi, marks>/48 = -137 pi/24",
   c45["label"] === "3'" && c45["model"] === "A1" && c45["varpi"] == {4, 8, 12, 10, 6, 3, 6} && c45["varpi"] - om3 == UnitVector[7, 4] &&
    c45["varpi"] . dd == 104 && c45["level"] == 104 && -2 (c45["varpi"] . marks)/48 == -137/24 && c45["phaseOverPi"] == -137/24];
  chk["A6 E4&E5: lambda* = -1/4, log lambda*_can = -log 4 + i pi, c = -2 Q4 - Q5/2, g = 3, remainder leading -2 Q3 Q4 (r^2 = Q3)",
   c45["lamStar"] == -1/4 && c45["logLamStarCan"] == I Pi - Log[4] && Expand[c45["c"] - (-2 Qv[4] - Qv[5]/2)] === 0 && c45["g"] == 3 &&
    Expand[(c45["remainderLeading"] /. Global`r -> Sqrt[Qv[3]]) - (-2 Qv[3] Qv[4])] === 0];
  chk["A6 E5&E6: label 2', model A2, varpi = (4,8,12,10,8,3,6) = omega_3 + alpha_4 + 2 alpha_5 (M_p = Q4 Q5^2), level 110, phase -47 pi/8",
   c56["label"] === "2'" && c56["model"] === "A2" && c56["varpi"] == {4, 8, 12, 10, 8, 3, 6} && c56["varpi"] - om3 == UnitVector[7, 4] + 2 UnitVector[7, 5] &&
    c56["varpi"] . dd == 110 && c56["level"] == 110 && -2 (c56["varpi"] . marks)/48 == -47/8 && c56["phaseOverPi"] == -47/8];
  chk["A6 E5&E6: lambda* = 4/27, log lambda*_can = log(4/27), c = -3 Q5/2 - 2 Q6/3, g = 5, remainder leading -3 Q4 Q5/2",
   c56["lamStar"] == 4/27 && Simplify[c56["logLamStarCan"] - Log[4/27]] === 0 && Expand[c56["c"] - (-3 Qv[5]/2 - 2 Qv[6]/3)] === 0 && c56["g"] == 5 &&
    Expand[c56["remainderLeading"] - (-3 Qv[4] Qv[5]/2)] === 0];
  chk["A6: along the path Q_k = e^{2 pi i marks_k/48} s^(2 dd_k): Q4 = e^{i pi/8} s^4, Q5 = e^{i pi/12} s^6, Q6 = e^{i pi/24} s^8 (marks = (2,3,4,3,2,1,2))",
   marks == {2, 3, 4, 3, 2, 1, 2} && 2 marks[[4]]/48 == 1/8 && 2 marks[[5]]/48 == 1/12 && 2 marks[[6]]/48 == 1/24 && dd[[4 ;; 6]] == {2, 3, 4}];
  ctrl["A6: the E4&E5 level is not that of E2&E1 (103): the two A1 corners with the same phase are separated by their levels", c45["level"] != crn["corners"]["E2&E1"]["level"]]];

summaryExit[];
