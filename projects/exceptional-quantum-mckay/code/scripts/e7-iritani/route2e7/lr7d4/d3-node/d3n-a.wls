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
(* d3n-a.wls -- agent d3-node (workflow 4, stage D part 1): the EXACT structure behind the node and base bounds (symbolic; no numerics
   except random exact rational test points).  E7 analogue of loc-a.wls (E6) for the node chart and the base.
   A1  the Levi form (LR7/a1 data/e7-levi.m): every R_i is a polynomial in the base unknowns and wv = 1/w3 with non-negative Q-exponents,
       w3-exponents in {0,..,-4}, every monomial with 2 m3 - k >= 1 (m3 = Q3-exponent = alpha_3-grade, k = -(w3-exponent)); the grade-one
       part of R_3 is exactly Q3 a2 b3 g/w3; R3rest := R_3 - Q3 a2 b3 g/w3 has grade >= 2; spot check of S_i = s_i + R_i against the orbit
       sums at random exact rational points (independent of the Levi computation: the orbits are summed directly).
   A2  sigma_i = S_i(Q, 1); the base data at X' = X are u(1) = (1 + Q1 + Q1 Q2, 1 + Q2 + Q1 Q2, 1 + Q4 + Q4 Q5 + Q4 Q5 Q6,
       1 + Q5 + Q4 Q5 + Q5 Q6 + Q4 Q5 Q6 + Q4 Q5^2 Q6, 1 + Q6 + Q5 Q6 + Q4 Q5 Q6, 1 + Q7), and they solve the base system at w3 = 1.
   A3  the node chart: sigma_3 - w3 - R_3 = (1 - w3)(1 - Q3/w3) + Delta_C, Delta_C = (sigma_3 - 1 - Q3) - Q3 (a2 b3 g - 1)/w3 - R3rest.
   A4  the arm identities (the arm variables of LR7/a1 in terms of w1..w7, W = w3), exact identities of rational functions:
         w2 = a2 - Q2 W a1/w2 + Q1 Q2^2 W^2/w2^2;          w1 = a1 - Q1 w2/w1 - Q1 Q2 W/w2;
         w4 = b3 - Q4 b2 W/w4 + Q4^2 Q5 b1 W^2/w4^2 - Q4^3 Q5^2 Q6 W^3/w4^3;
         w5 = b2 - Q4 Q5 W (b1 - f4)/w4 - Q5 w4 (b1 - f4)/w5 + Q6 Q5^2 w4^2/w5^2,  f4 = Q4 Q5 Q6 W/w4;
         w6 = b1 - Q6 w5/w6 - Q5 Q6 w4/w5 - Q4 Q5 Q6 W/w4;   w7 = g - Q7 W/w7;
       the A1 parameters of the bottom pairs: -e2 e3/(e2 + e3)^2 = -x/(1 + x)^2 with x = e3/e2 = Q2 W w1/w2^2; -f3 f4/(f3 + f4)^2 with
       x = f4/f3 = Q4 W w5/w4^2; -g1 g2/(g1 + g2)^2 = -Q7 W/g^2.
   A5  the integrand: e^{<alpha_3, X'>} = w3^2/(Q3 w2 w4 w7) (row 3 of the E7 Cartan matrix), so <alpha_3, dX'> = dlog(w3^2/Q3) - dL with
       L = log(w2 w4 w7).
   A6  the C model: lambda = (1 - w)(1 - Q3/w), D := w dlambda/dw = -w + Q3/w, lambda = 1 + Q3 + D - 2 Q3/w, dlog(w^2/Q3)/dlog lambda = 2 lambda/D;
       the node-3 derivative: if lambda_C = sigma_3 - w3 - rho3(w3) then dlog w3/dlog lambda_C = -lambda_C/(w3 (1 + rho3')).
   Controls: a perturbed Levi coefficient fails the orbit-sum spot check; the sign of the W^3 term of the w4 identity flipped fails; the
   Q1 Q2^2 term of the w2 identity dropped fails; the E6-type Cartan row (w6 for w7) fails; a wrong u(1) (Q1 Q2 dropped) fails the base
   system; the model without + Q3 fails A3. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "d3n-lib.wl"];
Print["d3n-a.wls   ", DateString[]];

(* ================================================================================================================ *)
section["A1  the Levi form"];
Module[{tl, okQ, okK, okG},
  tl = Table[termsOf[RW[[i]]], {i, 7}];
  Print["  term counts R_1..R_7: ", Length /@ tl, ";  k-ranges: ", Table[Union[tl[[i]][[All, 3]]], {i, 7}]];
  okQ = AllTrue[Flatten[Table[tl[[i]][[All, 4]], {i, 7}]], # >= 0 &];
  okK = AllTrue[Flatten[Table[tl[[i]][[All, 3]], {i, 7}]], 0 <= # <= 4 &];
  okG = AllTrue[Flatten[Table[(2 #[[4]][[3]] - #[[3]]) & /@ tl[[i]], {i, 7}]], # >= 1 &];
  chk["A1: the term counts of R_1..R_7 are 11, 95, 462, 161, 41, 6, 31 (LR7/a1)", (Length /@ tl) === {11, 95, 462, 161, 41, 6, 31}];
  chk["A1: every R_i is a polynomial in the base unknowns and 1/w3 with non-negative Q-exponents and w3-exponents in {0,..,-4}", okQ && okK];
  chk["A1: every monomial of every R_i has 2 m3 - k >= 1 (m3 the Q3-exponent, k = -(w3-exponent))", okG];
  chk["A1: every monomial of every R_i has m3 >= 1 (positive alpha_3-grade)", AllTrue[Flatten[Table[tl[[i]][[All, 4, 3]], {i, 7}]], # >= 1 &]];
  Print["  min ep-order 2 m.dd - k at |w3| = e^{-t/2}: ", Table[Min[(2 #[[4]] . dd7 - #[[3]]) & /@ tl[[i]]], {i, 7}]]];
R3g1 = Total[Select[List @@ Expand[RW[[3]]], Exponent[#, Qv[3]] == 1 &]];
chk["A1: the grade-one part of R_3 is exactly Q3 a2 b3 g/w3", Expand[R3g1 - Qv[3] aS[2] bS[3] gS wv] === 0];
R3rest = Expand[RW[[3]] - Qv[3] aS[2] bS[3] gS wv];
chk["A1: R3rest = R_3 - Q3 a2 b3 g/w3 has alpha_3-grade >= 2", AllTrue[termsOf[R3rest][[All, 4, 3]], # >= 2 &]];
Print["  R3rest: ", Length[termsOf[R3rest]], " terms; min ep-order at |w3| = e^{-t/2}: ", Min[(2 #[[4]] . dd7 - #[[3]]) & /@ termsOf[R3rest]]];
(* spot check S_i(Q, w) = s_i + R_i at random exact rational points, the orbit sums computed directly *)
SofQw[i_, Qs_, ws_] := Total[(Times @@ (Qs^(fw7[[i]] - #))) (Times @@ (ws^(Cart7 . #))) & /@ orbs7[[i]]];
leviVals[Qs_, ws_] := Module[{e, f, gg, rules},
   e = {ws[[1]], Qs[[1]] ws[[2]]/ws[[1]], Qs[[1]] Qs[[2]] ws[[3]]/ws[[2]]};
   f = {ws[[6]], Qs[[6]] ws[[5]]/ws[[6]], Qs[[6]] Qs[[5]] ws[[4]]/ws[[5]], Qs[[6]] Qs[[5]] Qs[[4]] ws[[3]]/ws[[4]]};
   gg = {ws[[7]], Qs[[7]] ws[[3]]/ws[[7]]};
   {aS[1] -> Total[e], aS[2] -> (e[[1]] e[[2]] + e[[1]] e[[3]] + e[[2]] e[[3]])/Qs[[1]], bS[1] -> Total[f],
    bS[2] -> (f[[1]] f[[2]] + f[[1]] f[[3]] + f[[1]] f[[4]] + f[[2]] f[[3]] + f[[2]] f[[4]] + f[[3]] f[[4]])/Qs[[6]],
    bS[3] -> (f[[1]] f[[2]] f[[3]] + f[[1]] f[[2]] f[[4]] + f[[1]] f[[3]] f[[4]] + f[[2]] f[[3]] f[[4]])/(Qs[[6]]^2 Qs[[5]]), gS -> Total[gg]}];
grade0 = {aS[1], aS[2], W3, bS[3], bS[2], bS[1], gS};
SeedRandom[7072026];
pts = Table[{RandomInteger[{1, 9}, 7]/RandomInteger[{10, 19}, 7], RandomInteger[{5, 15}, 7]/RandomInteger[{5, 15}, 7]}, {2}];
okSpot = And @@ Flatten[Table[Module[{Qs = p[[1]], ws = p[[2]], lv, lhs, rhs},
      lv = Join[leviVals[Qs, ws], {W3 -> ws[[3]]}, Thread[QQ -> Qs]];
      Table[lhs = SofQw[i, Qs, ws]; rhs = (grade0[[i]] + RL[[i]]) /. lv; lhs - rhs === 0, {i, 7}]], {p, pts}]];
chk["A1: S_i(Q, w) (orbit sums, summed directly) = s_i + R_i(Levi variables) exactly at 2 random rational points, i = 1..7", okSpot];
Module[{Qs = pts[[1, 1]], ws = pts[[1, 2]], lv, bad},
  lv = Join[leviVals[Qs, ws], {W3 -> ws[[3]]}, Thread[QQ -> Qs]];
  bad = (grade0[[3]] + RL[[3]] + Qv[3]^2 Qv[2] aS[1]/W3^3) /. lv;
  ctrl["A1: a perturbed Levi form (Q3^2 Q2 a1/w3^3 added to S_3) fails the orbit-sum spot check", bad - SofQw[3, Qs, ws] =!= 0]];

(* ================================================================================================================ *)
section["A2  sigma_i and the base data at X' = X"];
u1 = {1 + Qv[1] + Qv[1] Qv[2], 1 + Qv[2] + Qv[1] Qv[2], 1 + Qv[4] + Qv[4] Qv[5] + Qv[4] Qv[5] Qv[6],
   1 + Qv[5] + Qv[4] Qv[5] + Qv[5] Qv[6] + Qv[4] Qv[5] Qv[6] + Qv[4] Qv[5]^2 Qv[6], 1 + Qv[6] + Qv[5] Qv[6] + Qv[4] Qv[5] Qv[6], 1 + Qv[7]};
Module[{lv1 = leviVals[QQ, ConstantArray[1, 7]]},
  chk["A2: the Levi variables at w = 1 are u(1) (in the order a1, a2, b3, b2, b1, g)", Expand[(baseSyms /. lv1) - u1] === ConstantArray[0, 6]]];
baseAt1 = Table[Expand[(RW[[baseIdx[[j]]]] /. Thread[baseSyms -> u1] /. wv -> 1) + u1[[j]] - sig7[[baseIdx[[j]]]]], {j, 6}];
chk["A2: u(1) solves the base system at w3 = 1: u_j(1) + R_{i_j}(u(1), 1) = sigma_{i_j} exactly (j = 1..6)", baseAt1 === ConstantArray[0, 6]];
chk["A2: and lambda_C = sigma_3 - 1 - R_3(u(1), 1) = 0 at X' = X", Expand[sig7[[3]] - 1 - (RW[[3]] /. Thread[baseSyms -> u1] /. wv -> 1)] === 0];
Module[{u1bad = ReplacePart[u1, 1 -> 1 + Qv[1]]},
  ctrl["A2: the wrong base data (Q1 Q2 dropped from a1) do not solve the base system", Expand[(RW[[1]] /. Thread[baseSyms -> u1bad] /. wv -> 1) + u1bad[[1]] - sig7[[1]]] =!= 0]];
Print["  |sigma_i - 1| leading: ", Table[Normal[Series[qMajSym[sig7[[i]] - 1], {ep, 0, 6}]], {i, 7}]];
chk["A2: every sigma_i - 1 is a polynomial in Q with non-negative integer coefficients and no constant term",
  AllTrue[Table[CoefficientRules[Expand[sig7[[i]] - 1], QQ], {i, 7}], AllTrue[#, (IntegerQ[#[[2]]] && #[[2]] > 0 && Total[#[[1]]] > 0) &] &]];

(* ================================================================================================================ *)
section["A3  the node chart"];
Module[{lhs, rhs, DeltaC},
  DeltaC = (sig7[[3]] - 1 - Qv[3]) - Qv[3] (aS[2] bS[3] gS - 1) wv - R3rest;
  lhs = sig7[[3]] - 1/wv - RW[[3]]; rhs = (1 - 1/wv) (1 - Qv[3] wv) + DeltaC;
  chk["A3: sigma_3 - w3 - R_3 = (1 - w3)(1 - Q3/w3) + Delta_C with Delta_C = (sigma_3 - 1 - Q3) - Q3 (a2 b3 g - 1)/w3 - R3rest (identity)", Expand[lhs - rhs] === 0];
  chk["A3: and Delta_C = (sigma_3 - 1 - Q3) - (R_3 - Q3/w3) (the form of LR7/a1)", Expand[DeltaC - ((sig7[[3]] - 1 - Qv[3]) - (RW[[3]] - Qv[3] wv))] === 0];
  ctrl["A3: the model (1 - w3) - Q3/w3 (without + Q3) does not give the same identity", Expand[lhs - ((1 - 1/wv) - Qv[3] wv + DeltaC)] =!= 0]];
Print["  sigma_3 - 1 - Q3 = ", Select[Expand[sig7[[3]] - 1 - Qv[3]], (Total[Exponent[#, QQ] dd7] <= 3) &] /. Qv[k_] :> Subscript[Q, k], " + (delta-order >= 4)"];
chk["A3: sigma_3 - 1 - Q3 has delta-order >= 2 (its leading part is Q2 Q3 + Q3 Q4 ... of order 2)",
  Min[(#[[1]] . dd7) & /@ CoefficientRules[Expand[sig7[[3]] - 1 - Qv[3]], QQ]] >= 2];

(* ================================================================================================================ *)
section["A4  the arm identities"];
wsym = {w1s, w2s, Ws, w4s, w5s, w6s, w7s};
lvA = leviVals[QQ, wsym];
{a1E, a2E, b3E, b2E, b1E, gE} = baseSyms /. lvA;
eV = {w1s, Qv[1] w2s/w1s, Qv[1] Qv[2] Ws/w2s};
fV = {w6s, Qv[6] w5s/w6s, Qv[6] Qv[5] w4s/w5s, Qv[6] Qv[5] Qv[4] Ws/w4s};
gV = {w7s, Qv[7] Ws/w7s};
f4E = Qv[4] Qv[5] Qv[6] Ws/w4s;
zeroQ[x_] := Together[x] === 0;
chk["A4: w2 = a2 - Q2 W a1/w2 + Q1 Q2^2 W^2/w2^2", zeroQ[w2s - (a2E - Qv[2] Ws a1E/w2s + Qv[1] Qv[2]^2 Ws^2/w2s^2)]];
ctrl["A4: with the Q1 Q2^2 W^2/w2^2 term dropped the w2 identity fails", ! zeroQ[w2s - (a2E - Qv[2] Ws a1E/w2s)]];
chk["A4: w1 = a1 - Q1 w2/w1 - Q1 Q2 W/w2", zeroQ[w1s - (a1E - Qv[1] w2s/w1s - Qv[1] Qv[2] Ws/w2s)]];
chk["A4: w4 = b3 - Q4 b2 W/w4 + Q4^2 Q5 b1 W^2/w4^2 - Q4^3 Q5^2 Q6 W^3/w4^3",
  zeroQ[w4s - (b3E - Qv[4] b2E Ws/w4s + Qv[4]^2 Qv[5] b1E Ws^2/w4s^2 - Qv[4]^3 Qv[5]^2 Qv[6] Ws^3/w4s^3)]];
ctrl["A4: with the sign of the W^3 term flipped the w4 identity fails",
  ! zeroQ[w4s - (b3E - Qv[4] b2E Ws/w4s + Qv[4]^2 Qv[5] b1E Ws^2/w4s^2 + Qv[4]^3 Qv[5]^2 Qv[6] Ws^3/w4s^3)]];
chk["A4: w5 = b2 - Q4 Q5 W (b1 - f4)/w4 - Q5 w4 (b1 - f4)/w5 + Q6 Q5^2 w4^2/w5^2 with f4 = Q4 Q5 Q6 W/w4",
  zeroQ[w5s - (b2E - Qv[4] Qv[5] Ws (b1E - f4E)/w4s - Qv[5] w4s (b1E - f4E)/w5s + Qv[6] Qv[5]^2 w4s^2/w5s^2)]];
chk["A4: w6 = b1 - Q6 w5/w6 - Q5 Q6 w4/w5 - Q4 Q5 Q6 W/w4", zeroQ[w6s - (b1E - Qv[6] w5s/w6s - Qv[5] Qv[6] w4s/w5s - Qv[4] Qv[5] Qv[6] Ws/w4s)]];
chk["A4: w7 = g - Q7 W/w7", zeroQ[w7s - (gE - Qv[7] Ws/w7s)]];
chk["A4: the arm products e1 e2 e3 = Q1^2 Q2 W, f1 f2 f3 f4 = Q6^3 Q5^2 Q4 W, g1 g2 = Q7 W, and f4 = Q4 Q5 Q6 W/w4",
  zeroQ[Times @@ eV - Qv[1]^2 Qv[2] Ws] && zeroQ[Times @@ fV - Qv[6]^3 Qv[5]^2 Qv[4] Ws] && zeroQ[Times @@ gV - Qv[7] Ws] && zeroQ[fV[[4]] - f4E]];
Module[{x2 = eV[[3]]/eV[[2]], x4 = fV[[4]]/fV[[3]]},
  chk["A4: e3/e2 = Q2 W w1/w2^2 and -e2 e3/(e2 + e3)^2 = -x/(1 + x)^2 for x = e3/e2", zeroQ[x2 - Qv[2] Ws w1s/w2s^2] &&
    zeroQ[-eV[[2]] eV[[3]]/(eV[[2]] + eV[[3]])^2 + x2/(1 + x2)^2]];
  chk["A4: f4/f3 = Q4 W w5/w4^2 and -f3 f4/(f3 + f4)^2 = -x/(1 + x)^2 for x = f4/f3", zeroQ[x4 - Qv[4] Ws w5s/w4s^2] &&
    zeroQ[-fV[[3]] fV[[4]]/(fV[[3]] + fV[[4]])^2 + x4/(1 + x4)^2]];
  chk["A4: -g1 g2/(g1 + g2)^2 = -Q7 W/g^2", zeroQ[-gV[[1]] gV[[2]]/(gV[[1]] + gV[[2]])^2 + Qv[7] Ws/gE^2]]];
(* the relative forms used by the bounds: v2 = w2/a2 etc. *)
Module[{v2 = w2s/a2E, v4 = w4s/b3E, v7 = w7s/gE, be2, ga2, be4, ga4, et4, be7},
  be2 = Qv[2] Ws a1E/a2E^2; ga2 = Qv[1] Qv[2]^2 Ws^2/a2E^3;
  be4 = Qv[4] b2E Ws/b3E^2; ga4 = Qv[4]^2 Qv[5] b1E Ws^2/b3E^3; et4 = Qv[4]^3 Qv[5]^2 Qv[6] Ws^3/b3E^4; be7 = Qv[7] Ws/gE^2;
  chk["A4: relative forms v2 = 1 - beta2/v2 + gamma2/v2^2, v4 = 1 - beta4/v4 + gamma4/v4^2 - eta4/v4^3, v7 = 1 - beta7/v7 (v2 = w2/a2, v4 = w4/b3, v7 = w7/g)",
   zeroQ[v2 - (1 - be2/v2 + ga2/v2^2)] && zeroQ[v4 - (1 - be4/v4 + ga4/v4^2 - et4/v4^3)] && zeroQ[v7 - (1 - be7/v7)]];
  chk["A4: relative forms v1 = 1 - (Q1 a2 v2/a1^2)/v1 - Q1 Q2 W/(a1 a2 v2) (v1 = w1/a1)",
   zeroQ[w1s/a1E - (1 - (Qv[1] a2E (w2s/a2E)/a1E^2)/(w1s/a1E) - Qv[1] Qv[2] Ws/(a1E a2E (w2s/a2E)))]]];

(* ================================================================================================================ *)
section["A5  the integrand"];
Module[{row3 = Cart7[[3]]},
  Print["  row 3 of the E7 Cartan matrix: ", row3];
  chk["A5: row 3 of the Cartan matrix is (0, -1, 2, -1, 0, 0, -1), so <alpha_3, X' - X> = 2 log w3 - log w2 - log w4 - log w7", row3 === {0, -1, 2, -1, 0, 0, -1}];
  ctrl["A5: the E6-type monomial (w6 in place of w7) is not the E7 row", row3 =!= {0, -1, 2, -1, 0, -1, 0}]];
Print["  hence e^{<alpha_3, X'>} = e^{x3} w3^2/(w2 w4 w7) = w3^2/(Q3 w2 w4 w7), and <alpha_3, dX'> = dlog(w3^2/Q3) - dlog(w2 w4 w7) (LR7/a1 (c))"];

(* ================================================================================================================ *)
section["A6  the C model and the node-3 derivative"];
Module[{lam = (1 - w) (1 - Qv[3]/w), dd0},
  dd0 = w D[lam, w];
  chk["A6: w dlambda/dw = -w + Q3/w for lambda = (1 - w)(1 - Q3/w)", Together[dd0 - (-w + Qv[3]/w)] === 0];
  chk["A6: lambda = 1 + Q3 + D - 2 Q3/w (D := w dlambda/dw)", Together[lam - (1 + Qv[3] + dd0 - 2 Qv[3]/w)] === 0];
  chk["A6: dlog(w^2/Q3)/dlog lambda = 2 lambda/D (as (2/w) / (lambda'/lambda))", Together[(2/w)/(D[lam, w]/lam) - 2 lam/dd0] === 0];
  chk["A6: the critical points are w = +-r (r^2 = Q3) with values (1 -+ r)^2", Together[(dd0 /. {w -> rr, Qv[3] -> rr^2})] === 0 &&
    Together[(dd0 /. {w -> -rr, Qv[3] -> rr^2})] === 0 && Expand[(lam /. {w -> rr, Qv[3] -> rr^2}) - (1 - rr)^2] === 0 && Expand[(lam /. {w -> -rr, Qv[3] -> rr^2}) - (1 + rr)^2] === 0]];
Module[{lc = s3 - w - rho3[w], dw},
  dw = 1/D[lc, w];                                       (* dw3/dlambda_C *)
  chk["A6: for lambda_C = sigma_3 - w3 - rho3(w3): dlog w3/dlog lambda_C = -lambda_C/(w3 (1 + rho3'))", Together[(lc/w) dw - (-lc/(w (1 + rho3'[w])))] === 0]];
summaryExit[];
