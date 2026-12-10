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
(* c1a3-a.wls -- agent c1-a3, step A: the EXACT algebra behind the enclosure of the A3 corner p6 (label 1') (symbolic identities only).
   A1  the E7 Levi form of LR7/a1 (data/e7-levi.m) re-verified as an identity of Laurent polynomials: S_i(Q, w) = s_i + R_i for i = 1..7, with the
       arm variables e, f, g written in w (e1 = w1, e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2; f1 = w6, f2 = Q6 w5/w6, f3 = Q6 Q5 w4/w5, f4 = Q6 Q5 Q4 w3/w4;
       g1 = w7, g2 = Q7 w3/w7).
   A2  the frame monomials e^{<alpha_j, X'>} in the arm variables (in particular alpha_6 -> f1/f2, alpha_5 -> f2/f3, alpha_4 -> f3/f4) and the
       arm polynomials (the quartic arm: mu^4 - b1 mu^3 + Q6 b2 mu^2 - Q6^2 Q5 b3 mu + Q6^3 Q5^2 Q4 w3 = b1^4 P(mu/b1)).
   A3  structure of R_i: polynomials in (base, Uu = 1/w3, Q) with non-negative exponents and integer coefficients; sigma_i - 1 has no constant term.
   A4  the p6 wall map: its fixed points are exactly the base solutions with a double root v of the quartic P (P(v) = P'(v) = 0); the factorisation
       at a double root; the invariants I, J and 27 disc P = 4 I^3 - J^2 = -(J^2/27)(256 lamEx + 27); lamEx = -bf (1 + iota)^3/(1 - jota)^2.
   A5  the corner data: varpi_p = 4 omega_6, M_p = Q4 Q5^2 Q6^3, kappa_p = kappa_C/M_p, level 122, phase -6 pi, Q_k along the path, and the
       first-order log ell1 (branch: lambda* = -27/256 = e^{log(27/256) + i pi}).
   A6  the exact corner identity (1 + c)(rho - 1) = num - (256/27) B1^4 dv P'(v), so (1 + c)(rho - 1) = num at a fixed point.
   A7  the Moebius chart algebra of LR7/a1 (d5): prod_i (v - M(u_i)) = N(v)/lc for the roots u_i of u^4 - u^3 - lam (symmetric functions).
   Controls: a perturbed Levi coefficient; a wrong frame monomial; the disc identity with 255; a wrong c; a wrong lambda*; a wrong branch;
   a wrong wall map (3/4 replaced by 2/3). *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/c1a3-lib.wl"];
Print["c1a3-a.wls   ", DateString[]];
zeroQ[e_] := Together[e] === 0;

asec["A1  the Levi form as an identity of Laurent polynomials in w"];
wv7 = Array[wv, 7];
evz = {wv[1], Qv[1] wv[2]/wv[1], Qv[1] Qv[2] wv[3]/wv[2]};
fvz = {wv[6], Qv[6] wv[5]/wv[6], Qv[6] Qv[5] wv[4]/wv[5], Qv[6] Qv[5] Qv[4] wv[3]/wv[4]};
gvz = {wv[7], Qv[7] wv[3]/wv[7]};
symRules = {aS[1] -> SymmetricPolynomial[1, evz], aS[2] -> SymmetricPolynomial[2, evz]/Qv[1], bS[1] -> SymmetricPolynomial[1, fvz],
   bS[2] -> SymmetricPolynomial[2, fvz]/Qv[6], bS[3] -> SymmetricPolynomial[3, fvz]/(Qv[6]^2 Qv[5]), gS -> SymmetricPolynomial[1, gvz], W3 -> wv[3]};
achk["A1: e1 e2 e3 = Q1^2 Q2 w3, f1 f2 f3 f4 = Q6^3 Q5^2 Q4 w3, g1 g2 = Q7 w3 (the product relations behind the normalised symbols)",
  zeroQ[Times @@ evz - Qv[1]^2 Qv[2] wv[3]] && zeroQ[Times @@ fvz - Qv[6]^3 Qv[5]^2 Qv[4] wv[3]] && zeroQ[Times @@ gvz - Qv[7] wv[3]]];
Print["  grade-0 parts s_i of the data: ", lev["s"]];
achk["A1: the grade-0 parts are (s_1, .., s_7) = (a1, a2, w3, b3, b2, b1, g)", lev["s"] === {aS[1], aS[2], W3, bS[3], bS[2], bS[1], gS}];
SofQw[i_] := Total[(Times @@ (QA^(fw[[i]] - #))) (Times @@ (wv7^(Cart . #))) & /@ orbs[[i]]];
leviOK = Table[Module[{lhs, rhs, d, tm = AbsoluteTime[]},
    lhs = Expand[(lev["s"][[i]] + lev["R"][[i]]) /. symRules]; rhs = SofQw[i];
    d = Expand[lhs - rhs];
    Print["  S_", i, ": orbit sum has ", Length[rhs], " terms; Levi form re-expanded: ", Length[lhs], " terms; difference ", If[d === 0, "0", Short[d, 2]],
     "  (", Round[AbsoluteTime[] - tm, 0.1], " s)", atm[]];
    d === 0], {i, 7}];
achk["A1: S_i(Q, w) = s_i + R_i exactly, i = 1..7 (Laurent polynomial identity in w and Q; LR7/a1 data/e7-levi.m)", And @@ leviOK];
Module[{bad = Expand[((lev["s"][[6]] + lev["R"][[6]] + Qv[3] Qv[6] bS[2]/W3) /. symRules) - SofQw[6]]},
  actrl["A1: a perturbed Levi term (+Q3 Q6 b2/w3 in S_6) breaks the identity", bad =!= 0]];
Module[{bfs},
  (* the W-orbit of omega_i regenerated from omega_i by the simple reflections s_k(v) = v - (Cart . v)_k alpha_k (root coordinates; Cart symmetric) *)
  bfs[v0_] := FixedPoint[Union[#, Flatten[Table[(# - (Cart . #)[[k]] UnitVector[7, k]) & /@ #, {k, 7}], 1]] &, {v0}];
  achk["A1: the orbit file holds exactly the W-orbits W(omega_i) (regenerated from omega_i by the simple reflections; sizes 126, 2016, 10080, 4032, 756, 56, 576)",
   AllTrue[Range[7], Sort[bfs[fw[[#]]]] === orbs[[#]] &] && (Length /@ orbs) == {126, 2016, 10080, 4032, 756, 56, 576}]];
achk["A1: Q-exponents of the orbit sums: omega_i - omega is a non-negative integer vector for every omega in W(omega_i) (so sigma_i is a polynomial in Q)",
  AllTrue[Flatten[Table[Map[(fw[[i]] - #) &, orbs[[i]]], {i, 7}], 1], (AllTrue[#, IntegerQ[#] && # >= 0 &]) &]];

asec["A2  frame monomials of the simple roots and the arm polynomials"];
Module[{e1, e2, f1, f2, f3, g1, Z, e3, f4, g2, wf, mon, claim},
  e3 = Qv[1]^2 Qv[2] Z/(e1 e2); f4 = Qv[6]^3 Qv[5]^2 Qv[4] Z/(f1 f2 f3); g2 = Qv[7] Z/g1;
  wf = {e1, e1 e2/Qv[1], Z, f1 f2 f3/(Qv[6]^2 Qv[5]), f1 f2/Qv[6], f1, g1};          (* w_j in the frame (LR7/a1 section 0) *)
  achk["A2: the frame inverts the arm variables: e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2, f2 = Q6 w5/w6, f3 = Q6 Q5 w4/w5, f4 = Q6 Q5 Q4 w3/w4, g2 = Q7 w3/w7",
   zeroQ[Qv[1] wf[[2]]/wf[[1]] - e2] && zeroQ[Qv[1] Qv[2] wf[[3]]/wf[[2]] - e3] && zeroQ[Qv[6] wf[[5]]/wf[[6]] - f2] && zeroQ[Qv[6] Qv[5] wf[[4]]/wf[[5]] - f3] &&
    zeroQ[Qv[6] Qv[5] Qv[4] wf[[3]]/wf[[4]] - f4] && zeroQ[Qv[7] wf[[3]]/wf[[7]] - g2]];
  (* e^{<alpha_j, X'>} = e^{<alpha_j, X>} e^{<alpha_j, X' - X>} = (1/Q_j) prod_k w_k^{Cart[j,k]}  (alpha_j = sum_k Cart[j,k] omega_k) *)
  mon = Table[(1/Qv[j]) Times @@ (wf^Cart[[j]]), {j, 7}];
  claim = {e1/e2, e2/e3, Z^2/(Qv[3] wf[[2]] wf[[4]] wf[[7]]), f3/f4, f2/f3, f1/f2, g1/g2};
  achk["A2: alpha_j = sum_k Cart[j,k] omega_k (Cart . fw = 1)", Cart . fw == IdentityMatrix[7]];
  achk["A2: e^{<alpha_j,X'>} = e1/e2, e2/e3, w3^2/(Q3 w2 w4 w7), f3/f4, f2/f3, f1/f2, g1/g2 (j = 1..7); in particular alpha_6 -> f1/f2",
   AllTrue[Table[zeroQ[mon[[j]] - claim[[j]]], {j, 7}], TrueQ]];
  actrl["A2: the claim f2/f1 (instead of f1/f2) for alpha_6 fails", ! zeroQ[mon[[6]] - f2/f1]]];
Module[{mu, quart, fl = {ff[1], ff[2], ff[3], ff[4]}, prodRel, b1x, b2x, b3x, wx},
  (* the quartic arm: with b1 = e1(f), b2 = e2(f)/Q6, b3 = e3(f)/(Q6^2 Q5), w3 = e4(f)/(Q6^3 Q5^2 Q4) the f_i are the roots of the quartic *)
  b1x = SymmetricPolynomial[1, fl]; b2x = SymmetricPolynomial[2, fl]/Qv[6]; b3x = SymmetricPolynomial[3, fl]/(Qv[6]^2 Qv[5]); wx = SymmetricPolynomial[4, fl]/(Qv[6]^3 Qv[5]^2 Qv[4]);
  quart = mu^4 - b1x mu^3 + Qv[6] b2x mu^2 - Qv[6]^2 Qv[5] b3x mu + Qv[6]^3 Qv[5]^2 Qv[4] wx;
  achk["A2: mu^4 - b1 mu^3 + Q6 b2 mu^2 - Q6^2 Q5 b3 mu + Q6^3 Q5^2 Q4 w3 = prod_i (mu - f_i) (the f_i are its roots)", zeroQ[quart - Times @@ (mu - fl)]];
  Module[{el = {ee[1], ee[2], ee[3]}, gl = {gg[1], gg[2]}},
   achk["A2: the cubic and the quadratic arm: mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 = prod (mu - e_i) and mu^2 - g mu + Q7 w3 = prod (mu - g_i) for a1 = e1(e), a2 = e2(e)/Q1, w3 = e3(e)/(Q1^2 Q2), g = g1 + g2, w3 = g1 g2/Q7",
    zeroQ[(mu^3 - SymmetricPolynomial[1, el] mu^2 + Qv[1] (SymmetricPolynomial[2, el]/Qv[1]) mu - Qv[1]^2 Qv[2] (SymmetricPolynomial[3, el]/(Qv[1]^2 Qv[2]))) - Times @@ (mu - el)] &&
     zeroQ[(mu^2 - Total[gl] mu + Qv[7] (Times @@ gl/Qv[7])) - Times @@ (mu - gl)]]];
  achk["A2: the same quartic = b1^4 P(mu/b1) with P(v) = v^4 - v^3 + al2 v^2 - al3 v + bf, al2 = Q6 b2/b1^2, al3 = Q6^2 Q5 b3/b1^3, bf = Q6^3 Q5^2 Q4 w3/b1^4",
   zeroQ[(mu^4 - bS[1] mu^3 + Qv[6] bS[2] mu^2 - Qv[6]^2 Qv[5] bS[3] mu + Qv[6]^3 Qv[5]^2 Qv[4] W3) -
     bS[1]^4 Pq[mu/bS[1], Qv[6] bS[2]/bS[1]^2, Qv[6]^2 Qv[5] bS[3]/bS[1]^3, Qv[6]^3 Qv[5]^2 Qv[4] W3/bS[1]^4]]]];

asec["A3  structure of R_i and sigma_i"];
Module[{ok = True, okInt = True, ordAt},
  ordAt[e_, nU_] := Module[{cr = CoefficientRules[e, Join[baseSyms, {Uu}, QA]]}, If[cr === {}, Infinity, Min[(#[[1, 7]] nU + #[[1, 8 ;; 14]] . (2 ddE)) & /@ cr]]];
  Do[Module[{e = Rpoly[[i]], vars = Join[baseSyms, {Uu}, QA], cr},
     If[! PolynomialQ[e, vars], ok = False];
     cr = CoefficientRules[e, vars];
     If[! AllTrue[cr[[All, 2]], IntegerQ], okInt = False];
     Print["  R_", i, ": ", Length[cr], " terms; max power of Uu = 1/w3: ", Max[cr[[All, 1, 7]]], "; min s-order at p6 (|base| ~ 1, |Uu| ~ s^40): ", ordAt[e, 40],
      "; of its Uu-free part: ", ordAt[e /. Uu -> 0, 40]]], {i, 7}];
  achk["A3: every R_i is a polynomial in (a1, a2, b3, b2, b1, g, Uu = 1/w3, Q1..Q7) with non-negative exponents", ok];
  achk["A3: every coefficient of every R_i is an integer", okInt]];
achk["A3: sigma_i - 1 is a polynomial in Q with no constant term, i = 1..7 (sigma_i = S_i(Q, 1))", AllTrue[sig - 1, PolynomialQ[#, QA] && (# /. Qv[_] -> 0) === 0 &]];
lowOrd[p_, m_] := Module[{cr = CoefficientRules[Expand[p], QA]}, FromCoefficientRules[Select[cr, (#[[1]] . (2 ddE)) <= m &], QA]];
Print["  sigma_6 - 1 to s-order 18: ", InputForm[lowOrd[sig[[6]] - 1, 18]], ";  sigma_5 - 1 to s-order 14: ", InputForm[lowOrd[sig[[5]] - 1, 14]]];

asec["A4  the p6 wall map and the quartic"];
(* unknowns: base (A1, A2, B3, B2, B1, G), nu = (1/w3)/M_p, v; al2 = Q6 B2/B1^2, al3 = Q6^2 Q5 B3/B1^3.
   F: base -> sigma[baseIdx] - R[baseIdx](base, Uu = M_p nu);   v -> 3/4 + (al3 - 2 al2 v)/(4 v^2);   nu -> 1/(B1^4 bfv(v)), bfv(v) = -(v^4 - v^3 + al2 v^2 - al3 v).
   Derivation: X' lies on the alpha_6 wall iff f1 = f2 (A2), and the f_i are b1 times the roots of P (A2); so a double root v of P is required:
   P(v) = 0 and P'(v) = 0.  The two equations are put in fixed-point form (the first about the model critical point 3/4 of v^4 - v^3). *)
Module[{v, a2, a3, b, B1, nu, w3},
  achk["A4: for v != 0:  4 v^2 (v - 3/4 - (al3 - 2 al2 v)/(4 v^2)) = P'(v) = 4v^3 - 3v^2 + 2 al2 v - al3  (the v-equation <=> P'(v) = 0)",
   zeroQ[4 v^2 (v - 3/4 - (a3 - 2 a2 v)/(4 v^2)) - dPq[v, a2, a3]] && zeroQ[D[Pq[v, a2, a3, b], v] - dPq[v, a2, a3]]];
  achk["A4: with w3 = 1/(M_p nu) the constant term of P is bf = Q6^3 Q5^2 Q4 w3/B1^4 = 1/(nu B1^4); so nu = 1/(B1^4 bfv(v)) <=> bf = bfv(v) <=> P(v) = 0",
   zeroQ[(Qv[6]^3 Qv[5]^2 Qv[4] w3/B1^4 /. w3 -> 1/(Mp nu)) - 1/(nu B1^4)] && zeroQ[Pq[v, a2, a3, b] - (b - (-(v^4 - v^3 + a2 v^2 - a3 v)))]];
  actrl["A4: the wrong centre 2/3 (the A2 critical point) does not give P'(v): 4 v^2 (v - 2/3 - ..) != P'(v)", ! zeroQ[4 v^2 (v - 2/3 - (a3 - 2 a2 v)/(4 v^2)) - dPq[v, a2, a3]]]];
Module[{v, vs, a2, a3, b, p, q},
  p = 2 vs - 1; q = 3 vs^2 - 2 vs + a2;
  achk["A4: P(v) = (v - v*)^2 (v^2 + (2v* - 1) v + 3v*^2 - 2v* + al2) + P(v*) + P'(v*) (v - v*) identically (so a double root v* splits off this quadratic)",
   Expand[Pq[v, a2, a3, b] - ((v - vs)^2 (v^2 + p v + q) + Pq[vs, a2, a3, b] + dPq[vs, a2, a3] (v - vs))] === 0];
  achk["A4: P''(v) = 12 v^2 - 6 v + 2 al2; at v = 3/4 + d: 9/4 + 12 d + 12 d^2 + 2 al2; and 3v^2 - 2v - 3/16 = (5/2) d + 3 d^2; 2v - 1 = 1/2 + 2 d",
   Expand[D[Pq[v, a2, a3, b], {v, 2}] - (12 v^2 - 6 v + 2 a2)] === 0 && Expand[(12 v^2 - 6 v + 2 a2 /. v -> 3/4 + dd) - (9/4 + 12 dd + 12 dd^2 + 2 a2)] === 0 &&
    Expand[(3 v^2 - 2 v - 3/16 /. v -> 3/4 + dd) - (5/2 dd + 3 dd^2)] === 0];
  achk["A4: the model: u^4 - u^3 + 27/256 = (u - 3/4)^2 (u^2 + u/2 + 3/16); the roots of u^2 + u/2 + 3/16 are -1/4 +- i sqrt2/4 (modulus sqrt3/4 < 3/4)",
   Expand[(u^4 - u^3 + 27/256) - (u - 3/4)^2 (u^2 + u/2 + 3/16)] === 0 && Expand[(x^2 + x/2 + 3/16) - (x + 1/4 - I Sqrt[2]/4) (x + 1/4 + I Sqrt[2]/4)] === 0];
  achk["A4: v^4 - v^3 + 27/256 = (v - 3/4)^2 (v^2 + v/2 + 3/16), so bfv(v) - 27/256 = -dv^2 (v^2 + v/2 + 3/16) - al2 v^2 + al3 v with dv = v - 3/4",
   Expand[(-(v^4 - v^3 + a2 v^2 - a3 v) - 27/256) - (-(v - 3/4)^2 (v^2 + v/2 + 3/16) - a2 v^2 + a3 v)] === 0]];
Module[{cfP = {1, -1, al2, -al3, bf}, IP, JP, lamEx, iota, jota},
  IP = Iinv[cfP]; JP = Jinv[cfP]; lamEx = -(27/64) IP^3/JP^2;
  Print["  I = ", InputForm[Expand[IP]], ";  J = ", InputForm[Expand[JP]]];
  achk["A4: 27 disc_v P = 4 I^3 - J^2 identically in (al2, al3, bf)", Expand[27 Discriminant[Pq[vv, al2, al3, bf], vv] - (4 IP^3 - JP^2)] === 0];
  achk["A4: 4 I^3 - J^2 = -(J^2/27)(256 lamEx + 27) with lamEx = -(27/64) I^3/J^2 (so, for J != 0: disc P = 0 <=> lamEx = -27/256)",
   zeroQ[(4 IP^3 - JP^2) + (JP^2/27) (256 lamEx + 27)]];
  actrl["A4: the disc identity with 255 in place of 256 fails", ! zeroQ[(4 IP^3 - JP^2) + (JP^2/27) (255 lamEx + 27)]];
  iota = (al2^2 - 3 al3)/(12 bf); jota = (8/3) al2 + (9 al2 al3 - 27 al3^2 - 2 al2^3)/(27 bf);
  achk["A4: I = 12 bf (1 + iota), J = -27 bf (1 - jota), lamEx = -bf (1 + iota)^3/(1 - jota)^2 (iota, jota of LR7/a1 (e))",
   zeroQ[IP - 12 bf (1 + iota)] && zeroQ[JP + 27 bf (1 - jota)] && zeroQ[lamEx + bf (1 + iota)^3/(1 - jota)^2]]];

asec["A5  the corner data and the first-order log"];
Module[{varpi = 4 fw[[6]], lvl, ph},
  achk["A5: varpi_p6 = 4 omega_6 = (4, 8, 12, 10, 8, 6, 6) (root coordinates), varpi - omega_3 = a4 + 2 a5 + 3 a6", varpi == varpiP6 && varpi - fw[[3]] == MpExp];
  achk["A5: M_p = Q^{varpi - omega_3} = Q4 Q5^2 Q6^3, so kappa_p = e^{<varpi, X>} = e^{<omega_3, X>} e^{<varpi - omega_3, X>} = kappa_C/M_p (e^{<alpha_k, X>} = 1/Q_k)",
   (Times @@ (QA^MpExp)) === Mp];
  lvl = varpi . ddE; ph = -2 Pi (varpi . marks)/48;
  achk["A5: <varpi, d> = 122 (the level) and Im <varpi, xi> = -2 pi (varpi . marks)/48 = -6 pi (the phase); marks = (2,3,4,3,2,1,2)", lvl == 122 && ph == -6 Pi && marks == {2, 3, 4, 3, 2, 1, 2}];
  achk["A5: |M_p| = s^40 along the path (2 (dd_4 + 2 dd_5 + 3 dd_6) = 40); |Q6| = s^8, |Q5| = s^6", 2 (MpExp . ddE) == 40 && 2 ddE[[6]] == 8 && 2 ddE[[5]] == 6]];
(* along the path: Q_k = e^{-x_k}, x_k = -2 pi i marks_k/48 + t dd_k, so Q_k = e^{2 pi i marks_k/48} e^{-dd_k t}; s = e^{-t/2} *)
Module[{tt, QofT, ell1, kap},
  QofT[k_] := Exp[2 Pi I marks[[k]]/48] Exp[-ddE[[k]] tt];
  kap = Exp[varpiP6 . (-2 Pi I marks/48 + tt ddE)];
  ell1 = 122 tt - 6 Pi I + (Log[27/256] + I Pi) + Log[1 - (4/3) QofT[6]];
  achk["A5: Q6 = e^{i pi/24} s^8 along the path (marks_6 = 1, dd_6 = 4)", Simplify[QofT[6] - Exp[I Pi/24] (Exp[-tt/2])^8] === 0];
  achk["A5: exp(ell1(t)) = kappa_p lambda* (1 + c_p) along the path, with ell1 = 122 t - 6 pi i + (log(27/256) + i pi) + Log(1 - (4/3) Q6)",
   Simplify[Exp[ell1] - kap (-27/256) (1 - (4/3) QofT[6])] === 0];
  actrl["A5: the wrong branch log(27/256) (without i pi) gives exp(..) = -kappa lambda* (1 + c), not kappa lambda* (1 + c)",
   Simplify[Exp[ell1 - I Pi] - kap (-27/256) (1 - (4/3) QofT[6])] =!= 0]];

asec["A6  the corner identity (1 + c)(rho - 1) = num at a fixed point"];
(* symbols: B1, B2, B3 (base), v, nu, T3 := M_p (sigma_3 - R_3); lambda = T3 - 1/nu with 1/nu = B1^4 bfv(v) (the nu-equation); dv = v - 3/4.
   numP6 (c1a3-lib.wl) is the numerator used by the certified Taylor model of c1a3-b.wls; it is checked here. *)
num0 = numP6[lamStarP6, cP6];
Print["  num = ", InputForm[num0]];
Module[{al2x = Qv[6] bS[2]/bS[1]^2, al3x = Qv[6]^2 Qv[5] bS[3]/bS[1]^3, v = 3/4 + dv, nuX, lam, rho, dP},
  nuX = 1/(bS[1]^4 (-(v^4 - v^3 + al2x v^2 - al3x v)));
  lam = T3 - 1/nuX;
  rho = lam/(lamStarP6 (1 + cP6));
  dP = dPq[v, al2x, al3x];
  achk["A6: (1 + c)(rho - 1) = num - (256/27) B1^4 dv P'(v) identically (rational functions; c = -4 Q6/3, lambda* = -27/256)",
   zeroQ[(1 + cP6) (rho - 1) - (num0 - (256/27) bS[1]^4 dv dP)]];
  achk["A6: num = B1^4 - 1 + (4/3) Q6 - (16/3) Q6 B2 B1^2 + (64/9) Q6^2 Q5 B3 B1 + (256/27)(B1^4 dv^2 (9/8 + 4 dv + 3 dv^2) + Q6 B2 B1^2 dv^2) - (256/27) T3",
   Expand[num0 - (bS[1]^4 - 1 + (4/3) Qv[6] - (16/3) Qv[6] bS[2] bS[1]^2 + (64/9) Qv[6]^2 Qv[5] bS[3] bS[1] +
        (256/27) (bS[1]^4 dv^2 (9/8 + 4 dv + 3 dv^2) + Qv[6] bS[2] bS[1]^2 dv^2) - (256/27) T3)] === 0]];
Module[{lead = Expand[num0 /. {bS[1] -> 1 + Qv[6] + Qv[5] Qv[6], bS[2] -> 1 + Qv[5], bS[3] -> 1, dv -> 0, T3 -> 0}], numW},
  Print["  num at B1 = 1 + Q6 + Q5 Q6, B2 = 1 + Q5 (the sigma's to s-order 14), dv = T3 = 0: ", InputForm[lead]];
  achk["A6: with B1 = 1 + Q6 + Q5 Q6, B2 = 1 + Q5 the Q6-linear terms cancel (4 + 4/3 - 16/3 = 0) and the Q5 Q6 term is -4/3",
   Expand[Coefficient[lead, Qv[6], 1]] === -(4/3) Qv[5]];
  numW = Expand[numP6[lamStarP6, -Qv[6]] /. {bS[1] -> 1 + Qv[6] + Qv[5] Qv[6], bS[2] -> 1 + Qv[5], bS[3] -> 1, dv -> 0, T3 -> 0}];
  actrl["A6: with the wrong c = -Q6 the Q6-linear term does not cancel", (Coefficient[numW, Qv[6], 1] /. Qv[5] -> 0) =!= 0];
  numW = Expand[numP6[-1/4, cP6] /. {bS[1] -> 1, bS[2] -> 1, bS[3] -> 1, dv -> 0, T3 -> 0, Qv[_] -> 0}];
  actrl["A6: with the wrong lambda* = -1/4 (the A1 value) num has a nonzero constant term", numW =!= 0]];

asec["A7  the Moebius chart algebra (LR7/a1 (d5))"];
Module[{ul = {uu[1], uu[2], uu[3], uu[4]}, symU, Mof, prodNum, prodDen, Nv, lc},
  (* the roots of m(u) = u^4 - u^3 - lam: e1(u) = 1, e2 = e3 = 0, e4 = -lam *)
  symU[expr_] := Module[{red = SymmetricReduction[Expand[expr], ul, {el1, el2, el3, el4}]}, If[red[[2]] =!= 0, $Failed, Expand[red[[1]] /. {el1 -> 1, el2 -> 0, el3 -> 0, el4 -> -lam}]]];
  prodNum = symU[Times @@ ((vv (1 + c2M #) - sM (# + c1M)) & /@ ul)];
  prodDen = symU[Times @@ ((1 + c2M #) & /@ ul)];
  Nv = (vv - sM c1M)^4 - (vv - sM c1M)^3 (sM - c2M vv) - lam (sM - c2M vv)^4; lc = 1 + c2M - lam c2M^4;
  achk["A7: prod_i (v (1 + c2 u_i) - s (u_i + c1)) = N(v) := (v - s c1)^4 - (v - s c1)^3 (s - c2 v) - lam (s - c2 v)^4 and prod_i (1 + c2 u_i) = lc := 1 + c2 - lam c2^4 (u_i the roots of u^4 - u^3 - lam)",
   prodNum =!= $Failed && Expand[prodNum - Nv] === 0 && Expand[prodDen - lc] === 0];
  achk["A7: hence prod_i (v - M(u_i)) = N(v)/lc with M(u) = s (u + c1)/(1 + c2 u), and the v^4 coefficient of N is lc", Expand[Coefficient[Nv, vv, 4] - lc] === 0];
  achk["A7: at (s, c1, c2) = (1, 0, 0): N(v) = v^4 - v^3 - lam (the model)", Expand[(Nv /. {sM -> 1, c1M -> 0, c2M -> 0}) - (vv^4 - vv^3 - lam)] === 0];
  Module[{cfN = Table[Coefficient[Nv, vv, k]/lc, {k, 4, 0, -1}], IN, JN},
   IN = Iinv[cfN]; JN = Jinv[cfN];
   achk["A7: lamEx of N(v)/lc is lam (Moebius invariance of I^3/J^2, exact)", zeroQ[-(27/64) IN^3/JN^2 - lam]]]];

aSummaryExit[];
