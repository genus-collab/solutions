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
(* e7lr-charts.wls -- agent a1, stage A part 1 (d) and the exact identities of (e): the exact local charts at the six isolated corners of E7
   and the node chart, as identities of rational functions (with the stated root conditions), and the theta_p formulas lambda^ex_p = lambda e^{theta_p}.
   Notation: cubic arm {2,1}: C(v) = v^3 - v^2 + al v - be, al = Q1 a2/a1^2, be = Q1^2 Q2 w3/a1^3 (mu = a1 v);
             quartic arm {4,5,6}: P(v) = v^4 - v^3 + al2 v^2 - al3 v + bf, al2 = Q6 b2/b1^2, al3 = Q6^2 Q5 b3/b1^3, bf = Q6^3 Q5^2 Q4 w3/b1^4 (mu = b1 v);
             quadratic arm {7}: g1 + g2 = g, g1 g2 = Q7 w3;  lambda_C = Lambda e^{-<omega_3, X>} = sigma_3 - w3 - R_3;  lambda = Lambda/kappa_p = M_p lambda_C,
             M_p = Q^{varpi_p - omega_3}: M = Q2 (E2&E1), Q1^2 Q2 (p1), Q4 (E4&E5), Q4 Q5^2 (E5&E6), Q4 Q5^2 Q6^3 (p6), Q7 (p7), 1 (C).
   K1 models: A1 v^2 - v = lam, A2 v^3 - v^2 + lam = 0, A3 v^4 - v^3 - lam = 0 (lam = v^4 - v^3): critical points and values -1/4, 4/27, -27/256
      (the other critical value 0 of A2, A3 is the collapse of the lower corner); Puiseux orders at both ends (1, 1/2), (1/2, 1/3), (1/3, 1/4).
   K2 (d1) E2&E1, (d2) p1 (as E6), with theta.   K3 (d3) E4&E5: the A1 pair (f3, f4) after splitting off the two big roots, with theta.
   K4 (d4) E5&E6: the big root split off, the deflated cubic, (d2) on it, with theta.   K5 (d5) p6: THE A3 CHART (binary-quartic invariants).
   K6 p7 and the node chart. *)
Global`pkgGet[(Global`pkgVSP <> "/e7lr/a1/e7lr-lib.wl")];
Print["e7lr-charts.wls  ", DateString[]];
SeedRandom[61006];
zeroQ[e_] := Together[e] === 0;

(* ---------- K1: the models ---------- *)
section["K1  the local models: critical values, Puiseux orders"];
modA1[v_, lam_] := v^2 - v - lam; modA2[v_, lam_] := v^3 - v^2 + lam; modA3[v_, lam_] := v^4 - v^3 - lam;
lamA1[v_] := v^2 - v; lamA2[v_] := v^2 - v^3; lamA3[v_] := v^4 - v^3;
critA = {Solve[D[lamA1[v], v] == 0, v], Solve[D[lamA2[v], v] == 0, v], Solve[D[lamA3[v], v] == 0, v]};
Print["  critical points: A1 ", critA[[1]], ";  A2 ", critA[[2]], ";  A3 ", critA[[3]]];
chk["A1: the only critical point is v = 1/2, value -1/4", (v /. critA[[1]]) == {1/2} && lamA1[1/2] == -1/4];
chk["A2: critical points v = 0 (value 0) and v = 2/3 (value 4/27)", Sort[v /. critA[[2]]] == {0, 2/3} && lamA2[2/3] == 4/27 && lamA2[0] == 0];
chk["A3: critical points v = 0 (double, value 0) and v = 3/4 (value -27/256)", Sort[v /. critA[[3]]] == {0, 0, 3/4} && lamA3[3/4] == -27/256 && lamA3[0] == 0];
chk["A3 at lambda* = -27/256: u^4 - u^3 + 27/256 = (u - 3/4)^2 (u^2 + u/2 + 3/16); the double root 3/4 has the largest modulus (|other roots| = sqrt3/4)",
  Expand[modA3[u, -27/256] - (u - 3/4)^2 (u^2 + u/2 + 3/16)] === 0 && Abs[(-1 + I Sqrt[2])/4] == Sqrt[3]/4 && 3/4 > Sqrt[3]/4];
chk["A2 at lambda* = 4/27: v^3 - v^2 + 4/27 = (v - 2/3)^2 (v + 1/3); A1 at -1/4: (v - 1/2)^2", Expand[modA2[v, 4/27] - (v - 2/3)^2 (v + 1/3)] === 0 && Expand[modA1[v, -1/4] - (v - 1/2)^2] === 0];
ctrl["A3 with lambda* = +27/256 has no double root", Discriminant[modA3[u, 27/256], u] != 0];
chk["general pattern: the A_n model v^{n+1} - v^n + (-1)^n lam has the critical value (-1)^n n^n/(n+1)^{n+1} at v = n/(n+1) (n = 1, 2, 3)",
  And @@ Table[Module[{vv = n/(n + 1), lam0}, lam0 = (-1)^(n + 1) (vv^(n + 1) - vv^n);
     lam0 == (-1)^n n^n/(n + 1)^(n + 1) && Discriminant[w^(n + 1) - w^n + (-1)^n lam0, w] == 0], {n, 1, 3}]];
(* Puiseux orders: the deviation of the roots from their monomial (tropical) limits at the two ends *)
(* A3 bottom: v = 1 + lam + ..., and three roots v = (-lam)^{1/3} (1 + (1/3)(-lam)^{1/3} + ...); top: v = lam^{1/4} (1 + (1/4) lam^{-1/4} + ...) *)
Module[{eps},
  (* bottom small roots: lam = -eps^3, v = eps y: v^4 - v^3 - lam = eps^3 (eps y^4 - y^3 + 1) -> y^3 (1 - eps y) = 1 *)
  Print["  A3 bottom small roots: v = (-lam)^{1/3} y with y^3 (1 - (-lam)^{1/3} y) = 1: y = 1 + (1/3)(-lam)^{1/3} + ...  (order 1/3)"];
  chk["A1 (orders 1 at the bottom, 1/2 at the top): v = -lam + lam^2 + O(lam^3) and v = 1 + lam - lam^2 + O(lam^3) solve v^2 - v = lam; at the top v = 1/2 + T (1 + 1/(8 T^2)) + O(T^-3), lam = T^2",
   Normal[Series[modA1[-lam + lam^2, lam], {lam, 0, 2}]] === 0 && Normal[Series[modA1[1 + lam - lam^2, lam], {lam, 0, 2}]] === 0 &&
    Normal[Series[modA1[1/2 + T + 1/(8 T), T^2] /. T -> 1/Tinv, {Tinv, 0, 1}]] === 0];
  chk["A3 bottom: y(eps) = 1 + eps/3 + O(eps^2) solves y^3 (1 - eps y) = 1 to O(eps^2) (Puiseux order 1/3 in lam), and the big root v = 1 + lam + O(lam^2) (order 1)",
   Normal[Series[(1 + eps/3)^3 (1 - eps (1 + eps/3)) - 1, {eps, 0, 1}]] === 0 && Normal[Series[modA3[1 + lam, lam], {lam, 0, 1}]] === 0];
  chk["A3 top: v = lam^{1/4} (1 + (1/4) lam^{-1/4} + O(lam^{-1/2})) (order 1/4): with lam = T^4, (T + 1/4)^4 - (T + 1/4)^3 - T^4 = O(T^2)",
   Exponent[Expand[(T + 1/4)^4 - (T + 1/4)^3 - T^4], T] <= 2];
  chk["A2 (orders 1/2 at the bottom, 1/3 at the top) and A1 (1, 1/2): v = +-sqrt(lam)(1 +- sqrt(lam)/2) solves v^3 - v^2 + lam = O(lam^2); v = lam^{1/3} + 1/3 + O(lam^{-1/3}) at the top",
   Exponent[Expand[(S (1 + S/2))^3 - (S (1 + S/2))^2 + S^2], S] >= 0 && Normal[Series[(S (1 + S/2))^3 - (S (1 + S/2))^2 + S^2, {S, 0, 3}]] === 0 &&
    Exponent[Expand[(T + 1/3)^3 - (T + 1/3)^2 - T^3], T] <= 1];
  ctrl["A3 top with the wrong shift 1/3 (the A2 value) leaves an O(T^3) remainder", Exponent[Expand[(T + 1/3)^4 - (T + 1/3)^3 - T^4], T] == 3]];

(* ---------- K2: the cubic arm ---------- *)
section["K2  arm {2,1}: (d1) at E2&E1 and (d2) at p1, with theta"];
Cc[v_] := v^3 - v^2 + al v - be;
beOfVB = vB^3 - vB^2 + al vB;                        (* C(vB) = 0 *)
chk["(d1): C(v) = (v - vB)(v^2 - (1 - vB) v + be/vB) when C(vB) = 0, and at y = (1 - vB) v the quadratic is (1 - vB)^2 (v^2 - v - lamEx), lamEx = -be/(vB (1 - vB)^2)",
  zeroQ[(Cc[v] - (v - vB) (v^2 - (1 - vB) v + be/vB)) /. be -> beOfVB] &&
   zeroQ[((((1 - vB) v)^2 - (1 - vB)^2 v + be/vB) - (1 - vB)^2 (v^2 - v - (-be/(vB (1 - vB)^2))))]];
chk["(d1): lamEx = -e2 e3/(e2 + e3)^2 for e2 = a1 (1 - vB) v, e3 = a1 (1 - vB)(1 - v) with v^2 - v = lamEx; e2/e3 = v/(1 - v)",
  zeroQ[(-ee2 ee3/(ee2 + ee3)^2 /. {ee2 -> a1 (1 - vB) v, ee3 -> a1 (1 - vB) (1 - v)}) - (v^2 - v)]];
(* theta at E2&E1: lambda = Q2 lambda_C *)
thetaE2E1 = Log[-w3/lC] + Log[a1] - 2 Log[a2] + Log[vB] - 2 Log[1 - be/(al vB)];
chk["(e) E2&E1: lamEx = -be vB^3/(al vB - be)^2 when C(vB) = 0, and lamEx/lambda = (-w3/lC) a1 vB a2^-2 (1 - be/(al vB))^-2 for al = Q1 a2/a1^2, be = Q1^2 Q2 w3/a1^3, lambda = Q2 lC",
  zeroQ[(-be/(vB (1 - vB)^2) - (-be vB^3/(al vB - be)^2)) /. be -> beOfVB] &&
   zeroQ[((-be vB^3/(al vB - be)^2)/(Qv[2] lC) - (-w3/lC) a1 vB a2^-2 (1 - be/(al vB))^-2) /. {al -> Qv[1] a2/a1^2, be -> Qv[1]^2 Qv[2] w3/a1^3}]];
(* (d2) *)
sub2 = {al -> (1 - sS^2)/3, cC -> (1 - sS)/3};
chk["(d2): C(s v + c) = s^3 (v^3 - v^2 + lamEx) with s^2 = 1 - 3 al, c = (1 - s)/3, lamEx = (c^3 - c^2 + al c - be)/s^3",
  zeroQ[(Cc[sS v + cC] - sS^3 (v^3 - v^2 + (cC^3 - cC^2 + al cC - be)/sS^3)) /. sub2]];
chk["(d2): c^3 - c^2 + al c = c^2 (1 - 2c); e1/e2 = (s v1 + c)/(s v2 + c) = (v1/v2)(1 + c/(s v1))/(1 + c/(s v2))",
  zeroQ[(cC^3 - cC^2 + al cC - cC^2 (1 - 2 cC)) /. sub2] && zeroQ[(sS v1 + cC)/(sS v2 + cC) - (v1/v2) (1 + cC/(sS v1))/(1 + cC/(sS v2))]];
bPlus[a_] := (9 a - 2 - 2 (1 - 3 a)^(3/2))/27; bMinus[a_] := (9 a - 2 + 2 (1 - 3 a)^(3/2))/27;
chk["the double-root loci of C: 27 be^2 + (4 - 18 al) be - al^2 + 4 al^3 = 0 is disc(C) = 0, with roots be = b_-(al) = al^2/4 + O(al^3) and b_+(al) = -4/27 + ...",
  Expand[Discriminant[Cc[v], v] + (27 be^2 + (4 - 18 al) be - al^2 + 4 al^3)] === 0 &&
   Simplify[(27 be^2 + (4 - 18 al) be - al^2 + 4 al^3) /. be -> bPlus[al], 0 < al < 1/3] === 0 && Simplify[(27 be^2 + (4 - 18 al) be - al^2 + 4 al^3) /. be -> bMinus[al], 0 < al < 1/3] === 0 &&
   Normal[Series[bMinus[al], {al, 0, 2}]] === al^2/4 && bPlus[0] == -4/27];
chk["(d2) at the double roots: be = b_+(al) gives lamEx = 4/27 (the p1 collision), be = b_-(al) gives lamEx = 0 (the collapse of E2&E1)",
  Simplify[((cC^2 (1 - 2 cC) - bPlus[al])/sS^3) /. sub2 /. al -> (1 - sS^2)/3, 0 < sS < 1] === 4/27 &&
   Simplify[((cC^2 (1 - 2 cC) - bMinus[al])/sS^3) /. sub2 /. al -> (1 - sS^2)/3, 0 < sS < 1] === 0];
chk["(e) p1: lamEx/lambda = ((-w3/lC) + c^2 (1 - 2c) a1^3/lambda)/(a1 s)^3 for lambda = Q1^2 Q2 lC, be = Q1^2 Q2 w3/a1^3",
  zeroQ[((cC^2 (1 - 2 cC) - be)/sS^3/lam - ((-w3/lC) + cC^2 (1 - 2 cC) a1^3/lam)/(a1 sS)^3) /. be -> Qv[1]^2 Qv[2] w3/a1^3 /. lam -> Qv[1]^2 Qv[2] lC]];
ctrl["(d2) with c = (1 + s)/3 (the other root of 3c^2 - 2c + al = 0 is (1+s)/3, but then 1 - 3c = -s) does not give s^3 (v^3 - v^2 + .)",
  ! zeroQ[(Cc[sS v + cC] - sS^3 (v^3 - v^2 + (cC^3 - cC^2 + al cC - be)/sS^3)) /. {al -> (1 - sS^2)/3, cC -> (1 + sS)/3}]];

(* ---------- K3: E4&E5 ---------- *)
section["K3  arm {4,5,6}: (d3) the A1 chart at E4&E5 (pair f3, f4), with theta"];
Pq[v_] := v^4 - v^3 + al2 v^2 - al3 v + bf;
rootSub = {al2 -> SymmetricPolynomial[2, {v1, v2, v3, v4}], al3 -> SymmetricPolynomial[3, {v1, v2, v3, v4}], bf -> v1 v2 v3 v4};
rs4 = {v4 -> 1 - v1 - v2 - v3};
chk["P(v) = prod (v - v_i) for roots with v1 + v2 + v3 + v4 = 1 (the normalisation b1 = f1 + .. + f4)",
  Expand[(Pq[v] /. rootSub /. rs4) - ((v - v1) (v - v2) (v - v3) (v - v4) /. rs4)] === 0];
lamE4E5 = -bf/(PP (1 - SS)^2);
chk["(d3): for roots v1, v2 of P (PP = v1 v2, SS = v1 + v2): v3 + v4 = 1 - SS, v3 v4 = bf/PP, so lamEx := -bf/(PP (1 - SS)^2) = -v3 v4/(v3 + v4)^2 = v^2 - v at v = v3/(v3 + v4)",
  zeroQ[((lamE4E5 /. {PP -> v1 v2, SS -> v1 + v2}) /. rootSub /. rs4) - (-v3 v4/(v3 + v4)^2 /. rs4)] &&
   zeroQ[(-v3 v4/(v3 + v4)^2) - ((v3/(v3 + v4))^2 - v3/(v3 + v4))]];
chk["(d3): the alternative exact form lamEx = -bf PP^3/(al3 PP - SS bf)^2 (no cancellation; uses al3 = PP (1 - SS) + SS bf/PP)",
  zeroQ[((lamE4E5 - (-bf PP^3/(al3 PP - SS bf)^2)) /. {PP -> v1 v2, SS -> v1 + v2}) /. rootSub /. rs4]];
thetaE4E5form = (-w3/lC) (b2/b3^2) (PP/al2) (1 - SS bf/(al3 PP))^-2;
chk["(e) E4&E5: lamEx/lambda = (-w3/lC)(b2/b3^2)(PP/al2)(1 - SS bf/(al3 PP))^-2 for lambda = Q4 lC (so theta = log(-w3/lC) + log b2 - 2 log b3 + log(PP/al2) - 2 log(1 - SS bf/(al3 PP)))",
  zeroQ[((-bf PP^3/(al3 PP - SS bf)^2)/(Qv[4] lC) - thetaE4E5form) /. {al2 -> Qv[6] b2/b1^2, al3 -> Qv[6]^2 Qv[5] b3/b1^3, bf -> Qv[6]^3 Qv[5]^2 Qv[4] w3/b1^4}]];
ctrl["(d3) with lambda = Q4 Q5 lC (a wrong scale) the theta form fails",
  ! zeroQ[((-bf PP^3/(al3 PP - SS bf)^2)/(Qv[4] Qv[5] lC) - thetaE4E5form) /. {al2 -> Qv[6] b2/b1^2, al3 -> Qv[6]^2 Qv[5] b3/b1^3, bf -> Qv[6]^3 Qv[5]^2 Qv[4] w3/b1^4}]];

(* ---------- K4: E5&E6 ---------- *)
section["K4  arm {4,5,6}: (d4) the A2 chart at E5&E6 (triple f2, f3, f4), with theta"];
bfOfVB = -(vB^4 - vB^3 + al2 vB^2 - al3 vB);         (* P(vB) = 0 *)
c1d = (al3 - bf/vB)/vB; c0d = -bf/vB;
chk["(d4): P(v) = (v - vB)(v^3 - (1 - vB) v^2 + c1 v + c0) with c1 = (al3 - bf/vB)/vB = al2 - vB (1 - vB), c0 = -bf/vB, when P(vB) = 0",
  zeroQ[(Pq[v] - (v - vB) (v^3 - (1 - vB) v^2 + c1d v + c0d)) /. bf -> bfOfVB] && zeroQ[(c1d - (al2 - vB (1 - vB))) /. bf -> bfOfVB]];
alP = c1d/(1 - vB)^2; beP = bf/(vB (1 - vB)^3);
chk["(d4): at v = (1 - vB) y the cubic is (1 - vB)^3 (y^3 - y^2 + al' y - be'), al' = c1/(1 - vB)^2, be' = bf/(vB (1 - vB)^3); then (d2) applies to it",
  zeroQ[((((1 - vB) y)^3 - (1 - vB) ((1 - vB) y)^2 + c1d (1 - vB) y + c0d) - (1 - vB)^3 (y^3 - y^2 + alP y - beP))]];
(* theta: lambda = Q4 Q5^2 lC; lamEx = (c'^2 (1 - 2c') - be')/s'^3, be' = K w3 Q5^2 Q4, K = Q6^3/(b1^4 vB (1 - vB)^3) *)
Kd = Qv[6]^3/(b1^4 vB (1 - vB)^3);
chk["(e) E5&E6: lamEx/lambda = K ((-w3/lC) + c'^2 (1 - 2c')/(K lambda))/s'^3 with K = Q6^3/(b1^4 vB (1 - vB)^3), lambda = Q4 Q5^2 lC, bf = Q6^3 Q5^2 Q4 w3/b1^4",
  zeroQ[((cP^2 (1 - 2 cP) - beP)/sP^3/lam - Kd ((-w3/lC) + cP^2 (1 - 2 cP)/(Kd lam))/sP^3) /. bf -> Qv[6]^3 Qv[5]^2 Qv[4] w3/b1^4 /. lam -> Qv[4] Qv[5]^2 lC]];
chk["(e) E5&E6: with rho := (1 - vB)/al2, K = b1^2/(b2^3 vB rho^3) (so theta = log(-w3/lC + c'^2 (1 - 2c')/(K lambda)) + 2 log b1 - 3 log b2 - log vB - 3 log rho - 3 log s')",
  zeroQ[(Kd - b1^2/(b2^3 vB rho^3)) /. rho -> (1 - vB)/al2 /. al2 -> Qv[6] b2/b1^2]];

(* ---------- K5: the A3 chart at p6 ---------- *)
section["K5  arm {4,5,6}: (d5) THE A3 CHART at p6 (binary-quartic invariants)"];
Iinv[{a_, b_, c_, d_, e_}] := 12 a e - 3 b d + c^2;
Jinv[{a_, b_, c_, d_, e_}] := 72 a c e + 9 b c d - 27 a d^2 - 27 e b^2 - 2 c^3;
cfP = {1, -1, al2, -al3, bf};
IP = Iinv[cfP]; JP = Jinv[cfP];
Print["  I = ", InputForm[Expand[IP]], ";  J = ", InputForm[Expand[JP]]];
chk["27 disc(P) = 4 I^3 - J^2 identically in (al2, al3, bf)", Expand[27 Discriminant[Pq[v], v] - (4 IP^3 - JP^2)] === 0];
chk["for the generic quartic a v^4 + b v^3 + c v^2 + d v + e: 27 disc = 4 I^3 - J^2", Expand[27 Discriminant[qa v^4 + qb v^3 + qc v^2 + qd v + qe, v] - (4 Iinv[{qa, qb, qc, qd, qe}]^3 - Jinv[{qa, qb, qc, qd, qe}]^2)] === 0];
(* GL2 covariance: F(x, y) = sum c_k x^{4-k} y^k -> F(a x + b y, c x + d y); I -> det^4 I, J -> det^6 J *)
Module[{F, G, cG, dt, Ig, Jg},
  F = qa X^4 + qb X^3 Y + qc X^2 Y^2 + qd X Y^3 + qe Y^4;
  G = Expand[F /. {X -> ma X + mb Y, Y -> mc X + md Y}];
  cG = Table[Coefficient[Coefficient[G, X, 4 - k], Y, k], {k, 0, 4}];
  dt = ma md - mb mc;
  Ig = Expand[Iinv[cG] - dt^4 Iinv[{qa, qb, qc, qd, qe}]]; Jg = Expand[Jinv[cG] - dt^6 Jinv[{qa, qb, qc, qd, qe}]];
  chk["GL2 covariance: under (x, y) -> (a x + b y, c x + d y), I -> (ad - bc)^4 I and J -> (ad - bc)^6 J (symbolic, generic quartic); hence I^3/J^2 is invariant under Moebius maps of the roots and under scaling of the polynomial",
   Ig === 0 && Jg === 0]];
cfM = {1, -1, 0, 0, -lam};
chk["the model m(u) = u^4 - u^3 - lam has I = -12 lam, J = 27 lam, so -(27/64) I^3/J^2 = lam exactly", Expand[Iinv[cfM] + 12 lam] === 0 && Expand[Jinv[cfM] - 27 lam] === 0 &&
   zeroQ[-(27/64) Iinv[cfM]^3/Jinv[cfM]^2 - lam]];
lamExP6 = -(27/64) IP^3/JP^2;
chk["4 I^3 - J^2 = -(J^2/27)(256 lamEx + 27) with lamEx := -(27/64) I^3/J^2: so for J != 0, P has a multiple root iff lamEx = -27/256 = lambda*_A3",
  zeroQ[(4 IP^3 - JP^2) - (-(JP^2/27) (256 lamExP6 + 27))]];
chk["at (al2, al3) = (0, 0): lamEx = -bf exactly (the chart is the identity on the model family)", zeroQ[(lamExP6 /. {al2 -> 0, al3 -> 0}) + bf]];
(* Moebius chart near the identity: v = M(u) = s (u + c1)/(1 + c2 u); the polynomial with roots M(u_i), normalised to be monic *)
Qm = Expand[(v - sM c1M)^4 - (v - sM c1M)^3 (sM - c2M v) - lam (sM - c2M v)^4];
lcQ = Coefficient[Qm, v, 4];
qc = Table[Coefficient[Qm, v, k]/lcQ, {k, 3, 0, -1}];                (* coefficients of v^3, v^2, v, 1 *)
chk["the monic polynomial with roots M(u_i) (u_i roots of the model at lam, M(u) = s (u + c1)/(1 + c2 u)) has -(27/64) I^3/J^2 = lam (Moebius invariance, exact)",
  zeroQ[(-(27/64) Iinv[Prepend[qc, 1]]^3/Jinv[Prepend[qc, 1]]^2) - lam]];
jac = D[{qc[[1]], qc[[2]], qc[[3]], qc[[4]]}, {{sM, c1M, c2M, lam}}] /. {sM -> 1, c1M -> 0, c2M -> 0};
dj = Factor[Det[jac]];
Print["  Jacobian of (v^3, v^2, v, 1)-coefficients w.r.t. (s, c1, c2, lam) at the identity: det = ", InputForm[dj]];
chk["the Jacobian at (s, c1, c2) = (1, 0, 0) is invertible for lam != 0 (IFT: for (al2, al3) small and bf near -lam0, lam0 != 0, there is a unique analytic Moebius chart near the identity)",
  Factor[dj] =!= 0 && Union[Flatten[{v /. Solve[(dj /. lam -> v) == 0, v]}]] === {0}];
(* theta at p6: lambda = Q4 Q5^2 Q6^3 lC *)
iota = (al2^2 - 3 al3)/(12 bf); jota = (8/3) al2 + (9 al2 al3 - 27 al3^2 - 2 al2^3)/(27 bf);
chk["(e) p6: lamEx = -bf (1 + iota)^3/(1 - jota)^2 with iota = (al2^2 - 3 al3)/(12 bf), jota = (8/3) al2 + (9 al2 al3 - 27 al3^2 - 2 al2^3)/(27 bf)",
  zeroQ[lamExP6 - (-bf (1 + iota)^3/(1 - jota)^2)]];
chk["(e) p6: lamEx/lambda = (-w3/lC) b1^-4 (1 + iota)^3 (1 - jota)^-2 for lambda = Q4 Q5^2 Q6^3 lC (theta = log(-w3/lC) - 4 log b1 + 3 log(1 + iota) - 2 log(1 - jota))",
  zeroQ[((lamExP6/(Qv[4] Qv[5]^2 Qv[6]^3 lC)) - (-w3/lC) b1^-4 (1 + iota)^3 (1 - jota)^-2) /. bf -> Qv[6]^3 Qv[5]^2 Qv[4] w3/b1^4]];
(* the E6-type affine reduction does not exist for the quartic: with v -> s v + c (s != 0) the normalised polynomial is v^4 - v^3 + 0 v^2 + 0 v + const
   iff 1 - 4c = s, 6c^2 - 3c + al2 = 0 and 4c^3 - 3c^2 + 2 al2 c - al3 = 0: two conditions on c, incompatible for generic (al2, al3) *)
chk["the E6-type affine reduction does not exist for the quartic: for (al2, al3) = (1/50, 1/700) the system 6c^2 - 3c + al2 = 0 = 4c^3 - 3c^2 + 2 al2 c - al3 has no solution c",
  Solve[{6 cA^2 - 3 cA + al2 == 0, 4 cA^3 - 3 cA^2 + 2 al2 cA - al3 == 0} /. {al2 -> 1/50, al3 -> 1/700}, cA] === {}];
ctrl["the discriminant identity with 255 in place of 256 fails", ! zeroQ[(4 IP^3 - JP^2) - (-(JP^2/27) (255 lamExP6 + 27))]];
(* numerical confirmation of the Moebius chart at a sample point (not used in the proof) *)
Module[{a2n = 3/200 Exp[I/3], a3n = 1/900 Exp[-I], bn = 1/9 + I/31, lx, sol, rtsP, rtsM, Mof, match},
  lx = N[lamExP6 /. {al2 -> a2n, al3 -> a3n, bf -> bn}, 40];
  sol = FindRoot[Evaluate[Thread[qc == {-1, a2n, -a3n, bn}]], {{sM, 1}, {c1M, 0}, {c2M, 0}, {lam, -bn}}, WorkingPrecision -> 40];
  rtsP = v /. NSolve[(Pq[v] /. {al2 -> a2n, al3 -> a3n, bf -> bn}) == 0, v, WorkingPrecision -> 40];
  rtsM = u /. NSolve[modA3[u, lam /. sol] == 0, u, WorkingPrecision -> 40];
  Mof[uu_] := (sM (uu + c1M)/(1 + c2M uu)) /. sol;
  match = Max[Table[Min[Abs[rtsP - Mof[uu]]], {uu, rtsM}]];
  Print["  sample point: lamEx (invariant formula) = ", N[lx, 12], ";  lam of the Moebius solution = ", N[lam /. sol, 12], ";  (s, c1, c2) = ", N[{sM, c1M, c2M} /. sol, 6],
   ";  max |root of P - M(model root)| = ", sfE[match]];
  chk["numerical confirmation: at a sample point the Moebius solution near the identity has lam = lamEx of the invariant formula, and maps the model roots onto the roots of P (to 1e-30)",
   Abs[(lam /. sol) - lx] < 10^-30 && match < 10^-30]];

(* ---------- K6: p7 and the node chart ---------- *)
section["K6  arm {7}: the A1 chart at p7, and the node chart"];
chk["p7: v := g1/g satisfies v^2 - v = lamEx := -Q7 w3/g^2 = -g1 g2/(g1 + g2)^2 (g1 g2 = Q7 w3), and g1/g2 = v/(1 - v)",
  zeroQ[((g1/(g1 + g2))^2 - g1/(g1 + g2)) - (-g1 g2/(g1 + g2)^2)] && zeroQ[(-Qv[7] w3/gg^2 /. w3 -> g1 g2/Qv[7] /. gg -> g1 + g2) - (-g1 g2/(g1 + g2)^2)]];
chk["(e) p7: lamEx/lambda = (-w3/lC) g^-2 for lambda = Q7 lC (theta = log(-w3/lC) - 2 log g)", zeroQ[(-Qv[7] w3/gg^2)/(Qv[7] lC) - (-w3/lC) gg^-2]];
chk["node chart: sigma3 - w3 - R3 = (1 - w3)(1 - Q3/w3) + Delta_C, Delta_C = (sigma3 - 1 - Q3) - (R3 - Q3/w3); the model's critical points w3 = +-r (r^2 = Q3) with values (1 -+ r)^2",
  zeroQ[(sig3 - w3 - R3) - ((1 - w3) (1 - rr^2/w3) + (sig3 - 1 - rr^2) - (R3 - rr^2/w3))] &&
   (Sort[w3 /. Solve[D[(1 - w3) (1 - rr^2/w3), w3] == 0, w3]] === Sort[{rr, -rr}]) && zeroQ[((1 - w3) (1 - rr^2/w3) /. w3 -> rr) - (1 - rr)^2] && zeroQ[((1 - w3) (1 - rr^2/w3) /. w3 -> -rr) - (1 + rr)^2]];
chk["node chart in zeta = w3/r: (1 - w3)(1 - r^2/w3) = 1 + r^2 - r (zeta + 1/zeta)", zeroQ[((1 - w3) (1 - rr^2/w3) /. w3 -> rr zz) - (1 + rr^2 - rr (zz + 1/zz))]];
ctrl["the node model with Q3 in place of r^2 at w3 = r does not give (1 - r)^2 unless Q3 = r^2", ! zeroQ[((1 - w3) (1 - Q3x/w3) /. w3 -> rr) - (1 - rr)^2]];
summaryExit[];
