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
(* w5r-c.wls -- agent w5-rest (workflow 5): MAJOR-2, THE GEOMETRY OF THE TRUE C PIECES IN THE zeta-PLANE.  A perturbation certificate in exact
   rational arithmetic, for all t >= 8.
   Notation (LR7D4/d3-node): ep = e^{-t/2} <= eB = 1832/10^5, r = e^{i pi/12} ep, zeta = w3/r.  On the node sheet |w3| >= ep/4 the true node map is
     F(zeta) := lambda_C(r zeta) = 1 + r^2 - r (zeta + 1/zeta) + Delta(zeta),   Delta(zeta) := Delta_C(r zeta)   (d3-node 2.1 (iii), exact),
   with Delta_C analytic on |w3| > ep/4 (base fixed point, N1) and |Delta_C(w3)| <= DeltaBar(|w3|) (N3 (a); DeltaBar non-increasing in |w3|; the exact
   majorant of LR7D4/d3-node/data/local-C.m).  Put G(zeta) := (F - 1 - r^2)/(-r) = J(zeta) + eta(zeta), J(zeta) = zeta + 1/zeta, eta = -Delta/r:
     |eta(zeta)| <= etaBar(rho) := DeltaBar(ep rho)/ep  for |zeta| >= rho,
     |eta'(zeta)| = |dDelta_C/dw3| <= etaBarP(rho) := 2 DeltaBar(20 ep rho/33)/(ep rho)  for |zeta| >= rho >= 33/80
   (Cauchy on the disc of radius 1/2 in log w3, e^{1/2} <= 33/20; d3-node B4 extended to all |w3| >= (33/20) ep/4, where Delta_C is analytic).
   THE C PIECES (def:E6Irep for E7): the start of label 4 (C-, critical point near zeta = +1), the start of label 1 (C+, near zeta = -1) and every C-turn
   (lifts (1, k) of u_1: the same ray in the lambda_C-plane as the start of label 1) are the lifts, on the canonical sheet, of the rays
   lambda_C = lambda*_t e^x, x >= 0, from the true critical values lambda*_t = F(zeta_c) to the split line S_0.  Both legs of a C-turn lift to the
   same zeta-path (the canonical chart point does not depend on the leg; the root changes by s_3).  Parametrise by s := |lambda*_t| (e^x - 1)/ep, so that
     G(zeta(s)) = M(s) := M_0 + s u,   M_0 = G(zeta_c) = +-2 + mu_0,   u = e^{i 11 pi/12} lambda*_t/|lambda*_t|   (|u| = 1).
   STATEMENTS CERTIFIED (for all t >= 8; constants rho_c = 1/4, rho_b = 3/4, s_1 = 1/50, Kc = 2):
   M1 (critical points) G' (equivalently dlambda_C/dzeta) has exactly one zero zeta_c in each disc B(+-1, rho_c), and |zeta_c -+ 1| <= Kc e^{-t}
      (Rouche against 1 - 1/zeta^2; consistent with N5's alpha_3-wall points, |zeta_pm -+ 1| <= 1.08008 e^{-t}).
   M2 (local part) In D_c = B(+-1, rho_c), H := G - G(zeta_c) has exactly the double zero zeta_c, and |H| >= h_c on the boundary; so for 0 < s < h_c the
      equation G = M(s) has exactly two solutions in D_c, both simple, and no solution path can leave D_c while s < h_c.
   M3 (the exterior lift) For every s >= s_1, the map T(zeta) = phi(M(s) - eta(zeta)) (phi = the exterior inverse of J, |phi| > 1, analytic off [-2, 2])
      maps the disc D(s) = B(phi(M(s)), R(s)) into itself and contracts (|T'| <= 1/2), with R(s) <= R(s_1) and D(s) inside |zeta| >= rho_b.  Its fixed
      point zeta_b(s) solves F = lambda*_t e^x, depends continuously on s, and lies within R(s) of the exterior Joukowski preimage phi(M(s)).
   M4 (matching) D(s_1) is inside D_c and s_1 < h_c: zeta_b(s_1) is one of the two local solutions; the local branch through it runs back to zeta_c as
      s -> 0 inside D_c.  THE LIFT: zeta(s) = local branch (0 <= s <= s_1), zeta_b(s) (s >= s_1): continuous, from zeta_c, with |zeta(s)| >= 3/4 for all
      s >= 0; for |lambda_C| >= 2 it is the upper root (N2 (b): the unique root in the chart |w3| >= ep/4), hence it continues as the upper root up to S_0.
   M5 (length) for s >= s_1, |dzeta/ds| <= 2 Phi'(s); a certified bound of the log-length of the part s in [s_1, s_2], s_2 = (2 - |lambda*_t|)/ep.
   M6 numerical sanity at t = 8, 12 (NOT a proof): the true lift from the exact Levi form, against M1-M4.
   Controls: Kc = 3/2 fails M1; s_1 = 1/10 fails M2; s_1 = 1/400 fails the positivity of Im(M - eta); an inflated eta (x 200) fails M3; rho_c = 1/10
   fails M4. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "w5r-lib.wl"];
doNum = ! (Length[$ScriptCommandLine] >= 2 && $ScriptCommandLine[[2]] === "nonum");
Print["w5r-c.wls   ", DateString[], "   (MAJOR-2: the true C pieces in the zeta-plane; exact)   numerical sanity: ", doNum];

rhoC = 1/4; rhoB = 3/4; s1 = 1/50; Kc = 2;

(* ================================================================================================= *)
section["C0  inputs: eB and the node-chart majorant DeltaBar (LR7D4/d3-node/data/local-C.m)"];
chk["C0: eB = 1832/10^5 >= e^{-4}", eBcertQ];
fileC = lr7d4Dir <> "/d3-node/data/local-C.m";
Print["  local-C.m sha256 ", sha[fileC]];
chk["C0: local-C.m is the file certified by d3-node and re-run byte-identically by v-rev4 (sha256 955bbaa5...)", StringStartsQ[sha[fileC], "955bbaa5"]];
datC = Global`pkgGet[fileC];
DB = datC["Theta"]["DeltaBar"];
chk["C0: DeltaBar is a function of (ep, zz = |w3|) only; as a function of (ep, YY = 1/zz) it is a polynomial with non-negative rational coefficients (so non-decreasing in ep and non-increasing in |w3|)",
  Complement[Variables[DB], {ep, zz}] === {} && Module[{p = Expand[DB /. zz -> 1/YY]}, PolynomialQ[p, {ep, YY}] && AllTrue[CoefficientRules[p, {ep, YY}][[All, 2]], (# >= 0 && Element[#, Rationals]) &]]];
etaE[rho_] := Expand[(DB /. zz -> rho ep)/ep];                    (* etaBar(rho) as a function of ep *)
etaPE[rho_] := Expand[2 (DB /. zz -> 20 rho ep/33)/(ep rho)];      (* etaBarP(rho), rho >= 33/80 *)
rhoList = {1 - rhoC, rhoB};
monoOK = AllTrue[Join[etaE /@ rhoList, etaPE /@ rhoList], monoEpQ];
chk["C0: etaBar(rho) and etaBarP(rho) (rho = 3/4) are polynomials in ep with non-negative coefficients and exponents (non-decreasing in ep): their values at eB bound all t >= 8", monoOK];
Print["  min ep-exponents: etaBar(3/4) ", minEpExp[etaE[3/4]], ", etaBarP(3/4) ", minEpExp[etaPE[3/4]]];
chk["C0: the Cauchy bound for eta' is used only at |zeta| >= 3/4 >= 33/80 (the disc of radius 1/2 in log w3 stays in |w3| >= ep/4)", 3/4 >= 33/80 && expBounds[1/2][[2]] <= 33/20];
etaBc = rndUp[etaE[1 - rhoC] /. ep -> eB, 15];      (* = etaBar(3/4) at eB, used in D_c *)
etaBb = rndUp[etaE[rhoB] /. ep -> eB, 15];
etaPb = rndUp[etaPE[rhoB] /. ep -> eB, 15];
Print["  at t = 8: etaBar(3/4) <= ", sci[etaBb], ",  etaBarP(3/4) <= ", sci[etaPb]];

(* ================================================================================================= *)
section["C1 (M1)  the critical points of the node in the chart: Rouche for G' = 1 - 1/zeta^2 + eta'"];
(* on |zeta -+ 1| = eps <= rho_c: |1 - 1/zeta^2| = |zeta - 1||zeta + 1|/|zeta|^2 >= eps (2 - eps)/(1 + eps)^2, and |eta'| <= etaBarP(1 - eps) *)
lhsR[eps_] := eps (2 - eps)/(1 + eps)^2;
Module[{rhs = rndUp[etaPE[1 - rhoC] /. ep -> eB, 15]},
  chk["C1: on |zeta -+ 1| = 1/4: |1 - 1/zeta^2| >= " <> sci[lhsR[rhoC]] <> " > etaBarP(3/4) = " <> sci[rhs] <> ": G' has exactly one zero in each B(+-1, 1/4), all t >= 8", lhsR[rhoC] > rhs]];
(* eps = Kc ep^2: lhs/ep^2 = Kc (2 - Kc ep^2)/(1 + Kc ep^2)^2 decreases in ep; rhs/ep^2 <= etaBarP(1 - Kc eB^2)/ep^2, non-decreasing in ep *)
rhoK = 1 - Kc eB^2;
critCheck[kc_] := Module[{e2 = Expand[etaPE[1 - kc eB^2]/ep^2]}, {monoEpQ[e2], kc (2 - kc eB^2)/(1 + kc eB^2)^2, rndUp[e2 /. ep -> eB, 15]}];
Module[{cc = critCheck[Kc]},
  Print["  Kc = ", Kc, ": lhs/ep^2 >= ", N[cc[[2]], 8], ", rhs/ep^2 <= ", N[cc[[3]], 8]];
  chk["C1: on |zeta -+ 1| = Kc e^{-t} (Kc = 2): lhs > rhs for all t >= 8 (lhs/ep^2 non-increasing, rhs/ep^2 non-decreasing in ep): the zero zeta_c of G' in B(+-1, 1/4) satisfies |zeta_c -+ 1| <= 2 e^{-t}",
   cc[[1]] && cc[[2]] > cc[[3]]]];
Module[{cc = critCheck[3/2]},
  ctrl["C1: Kc = 3/2 is too small for this Rouche argument (lhs/ep^2 = " <> ToString[N[cc[[2]], 6]] <> " < rhs/ep^2 = " <> ToString[N[cc[[3]], 6]] <> ")", ! (cc[[2]] > cc[[3]])]];
Print["  (d3-node N5 certifies the alpha_3-wall points within 1.08008 e^{-t} of +-1; the wall points are the critical points, so both bounds hold.)"];
epsC = Kc eB^2;

(* ================================================================================================= *)
section["C2 (M2)  the local part D_c = B(+-1, 1/4)"];
(* H_m(zeta) = J(zeta) - J(zeta_c) = (zeta - zeta_c)(zeta zeta_c - 1)/(zeta zeta_c); on |zeta -+ 1| = rho_c: |zeta - zeta_c| >= rho_c - eps_c,
   |zeta zeta_c - 1| >= rho_c - (1 + rho_c) eps_c, |zeta zeta_c| <= (1 + rho_c)(1 + eps_c).  |H - H_m| = |eta(zeta) - eta(zeta_c)| <= 2 etaBar(3/4). *)
chk["C2: algebra: J(zeta) - J(zeta_c) = (zeta - zeta_c)(zeta zeta_c - 1)/(zeta zeta_c); J(zeta) -+ 2 = (zeta -+ 1)^2/zeta; zeta zeta_c - 1 = zeta (zeta_c -+ 1) +- (zeta -+ 1) (for zeta_c near +-1)",
  zeroQ[(zz1 + 1/zz1) - (zc + 1/zc) - (zz1 - zc) (zz1 zc - 1)/(zz1 zc)] && zeroQ[(zz1 + 1/zz1) - 2 - (zz1 - 1)^2/zz1] && zeroQ[(zz1 + 1/zz1) + 2 - (zz1 + 1)^2/zz1] &&
   Expand[zz1 zc - 1 - (zz1 (zc - 1) + (zz1 - 1))] === 0 && Expand[zz1 zc - 1 - (zz1 (zc + 1) - (zz1 + 1))] === 0];
mC[rc_, ec_] := (rc - ec) (rc - (1 + rc) ec)/((1 + rc) (1 + ec));
Module[{mc = mC[rhoC, epsC]},
  hC = mc - 2 etaBc;
  Print["  m_c >= ", N[mc, 8], ",  2 etaBar(3/4) <= ", sci[2 etaBc], ",  h_c := m_c - 2 etaBar >= ", N[hC, 8]];
  chk["C2: m_c > 2 etaBar(3/4) (m_c non-increasing in eps_c = 2 e^{-t}, etaBar non-decreasing in ep): Rouche gives exactly two zeros of H in D_c, counted with multiplicity; H(zeta_c) = H'(zeta_c) = 0, so zeta_c is the only zero",
   mc > 2 etaBc && epsC/(1 - epsC) < rhoC];
  chk["C2: |H| >= h_c on the boundary of D_c, and s_1 = 1/50 < h_c: for 0 < s <= s_1 the equation H = s u has exactly two solutions in D_c (Rouche with |s u| = s < h_c), both simple (G' vanishes in D_c only at zeta_c, where H = 0), and a solution path cannot reach the boundary",
   hC > s1];
  ctrl["C2: s_1 = 1/10 is not below h_c (the local part cannot be continued that far by this argument)", ! (hC > 1/10)]];

(* ================================================================================================= *)
section["C3  the target M(s) = M_0 + s u: the small quantities"];
(* |M_0 -+ 2| <= m0 := |J(zeta_c) -+ 2| + |eta(zeta_c)| <= eps_c^2/(1 - eps_c) + etaBar(1 - Kc eB^2);
   lambda*_t = F(zeta_c) = 1 + r^2 - r M_0 = (1 -+ r)^2 - r mu_0: |lambda*_t - 1| <= kap0 := 2 ep + ep^2 + ep m0;
   |arg lambda*_t| <= arcsin(kap0) <= kapU := kap0/sqrt(1 - kap0^2);  u = e^{i 11 pi/12} lambda*/|lambda*|, so |u - e^{i 11 pi/12}| <= kapU, Im u >= sigU,
   |Re u| <= cu = sqrt(1 - sigU^2). *)
Module[{eEtaK = etaE[rhoK]},
  chk["C3: etaBar(1 - Kc eB^2) is a polynomial in ep with non-negative coefficients and exponents (and etaBar(1 - Kc ep^2) <= etaBar(1 - Kc eB^2) since etaBar is non-increasing in rho)", monoEpQ[eEtaK]];
  m0 = rndUp[epsC^2/(1 - epsC) + (eEtaK /. ep -> eB), 15]];
kap0 = rndUp[2 eB + eB^2 + eB m0, 15];
kapU = rndUp[kap0/sqrtLo[1 - kap0^2], 15];
sigU = rndDn[sin12Lo (1 - kapU^2/2) - cos12Hi kapU, 15];
cu = rndUp[sqrtHi[1 - sigU^2], 15];
Print["  m0 <= ", sci[m0], ",  kap0 <= ", N[kap0, 8], ",  kapU <= ", N[kapU, 8], ",  Im u >= sigU = ", N[sigU, 8], ",  |Re u| <= cu = ", N[cu, 8]];
chk["C3: kapU < pi/12 (so 11 pi/12 + arg lambda* lies in (pi/2, pi)), sigU > 0, cu < 1", kapU < 2617/10000 && 31415/10000 < Pi && sigU > 0 && cu < 1];
chk["C3: the arcsin bound arcsin(x) <= x/sqrt(1 - x^2) (tan y >= y) and sin(pi/12 - k) >= sin(pi/12)(1 - k^2/2) - cos(pi/12) k: certified rational bounds sin(pi/12) >= " <> ToString[N[sin12Lo, 10]] <> ", cos(pi/12) <= " <> ToString[N[cos12Hi, 10]],
  sin12Lo <= Sin[Pi/12] && cos12Hi >= Cos[Pi/12] && sin12Lo > 0];

(* ================================================================================================= *)
section["C4 (M3, M4)  the exterior lift for s >= s_1: the contraction T(zeta) = phi(M(s) - eta(zeta)) on D(s) = B(phi(M(s)), R(s))"];
(* For m off [-2, 2]: phi(m) = (m + sqrt(m^2 - 4))/2 with |phi| > 1, phi + 1/phi = m, |phi'(m)| = |phi|/|m^2 - 4|^(1/2) <= 1/2 + |m|/(2 |m - 2|^(1/2) |m + 2|^(1/2)).
   For m in B(M(s), etaB): |m -+ 2| >= dn(s) = s - mP (near end), |m +- 2| >= df(s) = sqrt(s^2 - 8 cu s + 16) - mP (far end; for C+ the far distance is
   >= sqrt(16 + s^2) - mP, larger), |m| <= 2 + mP + s, mP := m0 + etaB.  Im(M(s) - eta) >= s sigU - mP > 0 for s >= s_1. *)
chk["C4: algebra: phi' = phi/sqrt(m^2 - 4) for phi = (m + sqrt(m^2 - 4))/2, and |phi| <= (|m| + |m^2 - 4|^(1/2))/2 gives |phi'| <= 1/2 + |m|/(2|m^2 - 4|^(1/2)); (phi -+ 1)^2 = (m -+ 2) phi",
  zeroQ[D[(mm + Sqrt[mm^2 - 4])/2, mm] - ((mm + Sqrt[mm^2 - 4])/2)/Sqrt[mm^2 - 4]] &&
   zeroQ[(((mm + Sqrt[mm^2 - 4])/2) - 1)^2 - (mm - 2) ((mm + Sqrt[mm^2 - 4])/2)] && zeroQ[(((mm + Sqrt[mm^2 - 4])/2) + 1)^2 - (mm + 2) ((mm + Sqrt[mm^2 - 4])/2)]];
mP = m0 + etaBb;
chk["C4 (b0): s_1 sigU > m0 + etaBar(3/4): Im(M(s) - eta) > 0 for all s >= s_1 (M(s) - eta never meets the cut [-2, 2])", s1 sigU > mP];
ctrl["C4 (b0): s_1 = 1/400 is too small for the positivity of Im(M - eta)", ! (1/400 sigU > mP)];
(* boxes in s *)
boxes = Module[{b = {}, a = s1, nx}, While[a < 64, nx = a 5/4; AppendTo[b, {a, nx}]; a = nx]; b];
Send = Last[boxes][[2]];
boxRes[{a_, b_}, etB_, etP_, mp_] := Module[{dn, sst, qv, df, php, R},
   dn = a - mp; sst = Min[Max[4 cu, a], b]; qv = sst^2 - 8 cu sst + 16; df = sqrtLo[qv] - mp;
   If[dn <= 0 || df <= 0, Return[<|"ok" -> False|>]];
   php = 1/2 + (2 + mp + b)/(2 sqrtLo[dn df]); R = etB php;
   <|"ok" -> True, "php" -> php, "R" -> R, "b1" -> (1 - R >= rhoB), "b2" -> (php etP <= 1/2), "dn" -> dn, "df" -> df|>];
tailRes[S_, etB_, etP_, mp_] := Module[{php = 1/2 + (2 + mp + S)/(2 (S - 4 - mp)), R}, R = etB php;
   <|"ok" -> (S - 4 - mp > 0), "php" -> php, "R" -> R, "b1" -> (1 - R >= rhoB), "b2" -> (php etP <= 1/2)|>];
res = boxRes[#, etaBb, etaPb, mP] & /@ boxes;
tres = tailRes[Send, etaBb, etaPb, mP];
Print["  ", Length[boxes], " boxes from s_1 = 1/50 to ", N[Send, 6], " (ratio 5/4), and the tail s >= ", N[Send, 6], ";  max Phi' = ", N[Max[Append[res[[All, "php"]], tres["php"]]], 6],
  ",  max R = ", sci[Max[Append[res[[All, "R"]], tres["R"]]]], ",  max contraction Phi' etaBarP = ", sci[Max[Append[res[[All, "php"]], tres["php"]]] etaPb]];
chk["C4 (b1, b2): on every box and on the tail: the disc D(s) lies in |zeta| >= 1 - R(s) >= rho_b = 3/4, T maps D(s) into itself (|T(zeta) - phi(M)| <= etaBar(3/4) Phi'(s) = R(s)) and contracts (Phi' etaBarP(3/4) <= 1/2)",
  AllTrue[res, TrueQ[#["ok"]] && TrueQ[#["b1"]] && TrueQ[#["b2"]] &] && TrueQ[tres["ok"]] && TrueQ[tres["b1"]] && TrueQ[tres["b2"]]];
chk["C4: on the tail s >= S_end the bound 1/2 + (2 + mP + s)/(2 (s - 4 - mP)) (using |m -+ 2| >= s - mP >= s - 4 - mP) is non-increasing in s, so its value at S_end bounds it",
  zeroQ[D[(2 + c + ss)/(2 (ss - 4 - c)), ss] + (6 + 2 c)/(2 (ss - 4 - c)^2)]];
R1 = res[[1]]["R"];
gUp[x_] := (x + sqrtHi[x^2 + 4 x])/2;     (* |phi(m) -+ 1| <= g(|m -+ 2|) *)
Module[{dist = gUp[m0 + s1] + R1},
  Print["  matching at s_1: |phi(M(s_1)) -+ 1| + R(s_1) <= ", N[dist, 8], " (against rho_c = 1/4)"];
  chk["C4 (M4): D(s_1) lies in D_c = B(+-1, 1/4): g(m0 + s_1) + R(s_1) < rho_c (with |phi -+ 1|^2 <= |m -+ 2| (1 + |phi -+ 1|)); together with s_1 < h_c the lift is matched",
   dist < rhoC];
  ctrl["C4 (M4): with rho_c = 1/10 the matching fails (the exterior preimage at s_1 is " <> ToString[N[gUp[m0 + s1], 4]] <> " from +-1)", ! (dist < 1/10)]];
Module[{bad = boxRes[#, 200 etaBb, 200 etaPb, m0 + 200 etaBb] & /@ boxes},
  ctrl["C4: an eta inflated by 200 (bounds etaBar, etaBarP x 200) fails the certificate (b0, b1 or b2 on some box)",
   ! (200 etaBb + m0 < s1 sigU && AllTrue[bad, TrueQ[#["ok"]] && TrueQ[#["b1"]] && TrueQ[#["b2"]] &])]];
Print["  CONCLUSION (M4): along every C piece |zeta| >= min(1 - rho_c, rho_b) = 3/4 (so |w3| >= (3/4) e^{-t/2} > e^{-t/2}/4, and every Cauchy disc of radius 1/2 in log w3",
  " about the piece lies in |w3| >= (3/4) e^{-1/2} e^{-t/2} >= (33/80) e^{-t/2}); for s >= s_1 the lift is within R(s) <= ", sci[R1], " of the exterior Joukowski preimage phi(M(s))."];
chk["C4: 3/4 e^{-1/2} >= 33/80 (Cauchy discs about the piece stay where the d3-node Cauchy bounds hold) and 3/4 > 1/4 (node sheet)", (3/4)/expBounds[1/2][[2]] >= 33/80];

(* ================================================================================================= *)
section["C5 (M5)  the length of the lift in log zeta (for the C-piece estimates of the located bound)"];
(* for s >= s_1: zeta = phi(M - eta(zeta)) gives dzeta/ds (1 + phi' eta') = phi' u, so |dzeta/ds| <= Phi'(s)/(1 - 1/2) = 2 Phi'(s); |zeta| >= max(rho_b, s - 3 - m0 - R)
   (|phi(m)| >= |m| - 1 and |M(s)| >= s - 2 - m0).  On the tail: |dlog zeta/ds| <= Kt/s with Kt = 2 Phi'(S) S/(S - 3 - m0 - R) (both factors non-increasing in s). *)
Module[{Lbox, Kt, Rt = tres["R"]},
  Lbox = Total[MapThread[Function[{bx, rr}, (bx[[2]] - bx[[1]]) 2 rr["php"]/Max[rhoB, bx[[1]] - 3 - m0 - rr["R"]]], {boxes, res}]];
  Kt = 2 tres["php"] Send/(Send - 3 - m0 - Rt);
  Lbox = rndUp[Lbox, 10]; Kt = rndUp[Kt, 10];
  Print["  log-length of the lift on [s_1, S_end] <= ", N[Lbox, 8], ";  on [S_end, s]: <= Kt log(s/S_end), Kt = ", N[Kt, 8]];
  Print["  so up to s_2 = (2 - |lambda*|)/ep <= (1 + kap0)/ep (|lambda_C| = 2): log-length <= ", N[Lbox, 6], " + ", N[Kt, 6], " (t/2 + log((1 + kap0)/S_end)); beyond, the upper root has |dlog w3/dlog lambda_C| <= 1 + Kw/2"];
  chk["C5: the log-length bounds are finite and Kt <= 5/2 (so the length of a C piece in log zeta is <= 5t/4 + O(1) below |lambda_C| = 2)", Lbox < 100 && Kt <= 5/2];
  lenBox = Lbox; lenKt = Kt];
Print["  In D_c (s <= s_1) the path may be replaced, for integrands analytic on D_c, by the segment from zeta_c to zeta(s_1) (Cauchy), of length <= rho_c + 2 e^{-t}."];

(* ================================================================================================= *)
If[doNum,
 section["C6  numerical sanity (NOT part of the proof): the true lift from the exact Levi form, t = 8 and 12 (machine precision, compiled)"];
 (* run 2 (logs/w5r-c-run2-VACUOUS-sanity.log): this section ran in significance arithmetic, lost all precision in the difference quotients,
    produced Indeterminate values, and the guards If[cond, ok = False] did nothing for non-boolean cond: the check passed VACUOUSLY.
    run 3 (logs/w5r-c-run3-timelimit.log): fixed precision 80 with uncompiled evaluation was too slow (540 s limit).
    run 4 (logs/w5r-c-run4-memlimit.log): N[] was applied before the base symbols were replaced (aS[1] became aS[1.], the known pitfall), so the
    compiled functions fell back to symbolic evaluation and exhausted memory.  Now: the base symbols are replaced first; Q-monomials below
    1e-200 are dropped (sanity only); machine precision (the tested quantities are >= 1e-6 at t <= 12); compiled Levi polynomials and Jacobians;
    the ANALYTIC derivative dF/dzeta = r dlambda_C/dw3 (implicit differentiation of the base system); every guard through TrueQ; the final check
    requires numeric results. *)
 Module[{gd, Cart, marks, fw, orbs, lev, RR, baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS}, eqIdx = {1, 2, 4, 5, 6, 7}, sig, okAll = True, nPts = 0,
   xs = {x1, x2, x3, x4, x5, x6}},
  gd = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"]; Cart = "Cart" /. gd; marks = "marks" /. gd; fw = Inverse[Cart];
  orbs = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
  lev = Global`pkgGet[lr7Dir <> "/a1/data/e7-levi.m"]; RR = Expand[lev["R"] /. gradeTag -> 1];
  sig = Table[Total[(Times @@ (Array[Qv, 7]^(fw[[i]] - #))) & /@ orbs[[i]]], {i, 7}];
  Do[Module[{Qn, sigN, RN, Rc, Ja, Jw, ep0 = N[Exp[-t0/2]], r0, baseAt, Fz, dFz, zc, lamS, M0, uu, zPrev, sGrid},
     Qn = Table[N[Exp[2 Pi I marks[[k]]/48 - {1, 1, 1, 2, 3, 4, 5}[[k]] t0], 30], {k, 7}];
     sigN = N[Chop[N[sig /. Qv[k_] :> Qn[[k]], 30], 10^-200]];
     RN = Expand[N[Chop[Expand[N[(RR /. Thread[baseSyms -> xs]) /. Qv[k_] :> Qn[[k]], 30]], 10^-200]]];
     Rc = Compile[{{x1, _Complex}, {x2, _Complex}, {x3, _Complex}, {x4, _Complex}, {x5, _Complex}, {x6, _Complex}, {w, _Complex}}, Evaluate[RN /. W3 -> w]];
     Ja = Compile[{{x1, _Complex}, {x2, _Complex}, {x3, _Complex}, {x4, _Complex}, {x5, _Complex}, {x6, _Complex}, {w, _Complex}},
       Evaluate[Table[D[RN[[i]], xs[[j]]], {i, 7}, {j, 6}] /. W3 -> w]];
     Jw = Compile[{{x1, _Complex}, {x2, _Complex}, {x3, _Complex}, {x4, _Complex}, {x5, _Complex}, {x6, _Complex}, {w, _Complex}}, Evaluate[D[RN, W3] /. W3 -> w]];
     r0 = N[Exp[I Pi/12]] ep0;
     baseAt[w3_] := Module[{u = ConstantArray[1. + 0. I, 6], un, it = 0, err = 1.},
        While[err > 10^-15 && it < 200, un = sigN[[eqIdx]] - (Rc @@ Append[u, w3])[[eqIdx]]; err = Max[Abs[un - u]]; u = un; it++]; u];
     Fz[z_] := Module[{w3 = r0 z, u}, u = baseAt[w3]; sigN[[3]] - w3 - (Rc @@ Append[u, w3])[[3]]];
     (* dlambda_C/dw3 = -1 - dR3/da . a' - dR3/dw3,  (I + dR_eq/da) a' = -dR_eq/dw3 *)
     dFz[z_] := Module[{w3 = r0 z, u, A, bw, ap},
        u = baseAt[w3]; A = Ja @@ Append[u, w3]; bw = Jw @@ Append[u, w3];
        ap = LinearSolve[IdentityMatrix[6] + A[[eqIdx]], -bw[[eqIdx]]];
        r0 (-1 - A[[3]] . ap - bw[[3]])];
     Do[Module[{z = N[sgn] + 0. I, it = 0, ok = True, worst = Infinity, devJ = 0., stp = 1., hh = 10^-6},
        (* critical point: Newton on dF = 0, with the second derivative by central differences of the analytic dF *)
        While[it < 60 && TrueQ[stp > 10^-15], Module[{f1 = dFz[z], f2}, f2 = (dFz[z + hh] - dFz[z - hh])/(2 hh); stp = Abs[f1/f2]; z = z - f1/f2; it++]];
        zc = z; lamS = Fz[zc]; M0 = (1 + r0^2 - lamS)/r0; uu = N[Exp[I 11 Pi/12]] lamS/Abs[lamS];
        ok = ok && TrueQ[Abs[zc - sgn] <= Kc Exp[-t0]] && TrueQ[Abs[dFz[zc]] < 10^-12];
        sGrid = Join[{10^-8, 10^-6, 10^-4, 10^-3, 10^-2, 1/50}, Table[1/50 (5/4)^k, {k, 1, 30}], {1/ep0}];
        zPrev = zc;
        Do[Module[{lamT = lamS - r0 s uu, zz0, zn, k = 0, phiM},
           zz0 = If[s <= 10^-3, Module[{c2 = (dFz[zc + hh] - dFz[zc - hh])/(2 hh), dd, z1, z2},
               dd = Sqrt[2 (lamT - lamS)/c2]; z1 = zc + dd; z2 = zc - dd; If[TrueQ[Im[z1] > Im[z2]], z1, z2]], zPrev];
           zn = zz0;
           Module[{st = 1.}, While[k < 60 && TrueQ[st > 10^-14 Max[1, Abs[zn]]], Module[{dz = (Fz[zn] - lamT)/dFz[zn]}, st = Abs[dz]; zn = zn - dz; k++]]];
           ok = ok && TrueQ[Abs[Fz[zn] - lamT] < 10^-10 Max[1, Abs[lamT]]];
           worst = Min[worst, Abs[zn]];
           phiM = Module[{m = M0 + s uu, sq}, sq = Sqrt[m^2 - 4]; If[TrueQ[Abs[(m + sq)/2] >= 1], (m + sq)/2, (m - sq)/2]];
           If[s >= s1, devJ = Max[devJ, Abs[zn - phiM]]];
           If[s <= s1, ok = ok && TrueQ[Abs[zn - sgn] <= rhoC]];
           nPts++;
           zPrev = zn], {s, sGrid}];
        Print["  t = ", t0, ", zeta_c near ", sgn, ": |zeta_c -+ 1| e^t = ", NumberForm[Abs[zc - sgn] Exp[t0], 5], ", |dF(zeta_c)| = ", ScientificForm[Abs[dFz[zc]], 3],
         ";  along the lift (", Length[sGrid], " points) min |zeta| = ", NumberForm[worst, 6], ", max |zeta - phi(M(s))| (s >= s_1) = ", ScientificForm[devJ, 3], " (bound R(s_1) = ", sci[R1], ")"];
        ok = ok && NumericQ[worst] && NumericQ[devJ] && TrueQ[worst >= 3/4] && TrueQ[devJ <= R1];
        okAll = okAll && ok], {sgn, {1, -1}}]],
   {t0, {8, 12}}];
  chk["C6 (sanity): at t = 8, 12 (" <> ToString[nPts] <> " lift points) the true critical points lie within 2 e^{-t} of +-1, the true lifts stay in |zeta| >= 3/4, inside D_c for s <= s_1, and within R(s_1) of phi(M(s)) for s >= s_1",
   TrueQ[okAll] && nPts == 4 37]]];

(* ================================================================================================= *)
section["C7  data/major2.m (written only if every check so far passed)"];
If[nFail == 0 && nCtrlSeen == nCtrl,
  Module[{out = <|
      "note" -> "agent w5-rest, w5r-c.wls (7 Oct 2026): MAJOR-2 of the workflow-4 review, the geometry of the true C pieces in the zeta-plane (zeta = w3/r), certified for all t >= 8 in exact rational arithmetic from LR7D4/d3-node (DeltaBar of local-C.m, N1, N2 (b), Cauchy bounds). Every C piece (the starts of labels 4 (C-) and 1 (C+) and every C-turn, whose two legs lift to the same zeta-path as the start of label 1) is the lift of the ray lambda_C = lambda*_t e^x, x >= 0, from the true critical point zeta_c. Parameter s = |lambda*_t| (e^x - 1)/ep.",
      "criticalPoint" -> <|"uniqueIn" -> "B(+-1, 1/4)", "Kc" -> Kc, "statement" -> "|zeta_c -+ 1| <= 2 e^{-t} (Rouche; N5: 1.08008 e^{-t} for the alpha_3-wall points)"|>,
      "localPart" -> <|"rhoC" -> rhoC, "hC" -> hC, "s1" -> s1, "statement" -> "for s <= s_1 the lift stays in B(+-1, 1/4) (|zeta| >= 3/4)"|>,
      "exteriorPart" -> <|"rhoB" -> rhoB, "R1" -> R1, "statement" -> "for s >= s_1 the lift is the fixed point of a contraction on B(phi(M(s)), R(s)), R(s) <= R(s_1); phi = the exterior Joukowski inverse; |zeta| >= 3/4"|>,
      "rhoMin" -> 3/4, "m0" -> m0, "kap0" -> kap0, "sigU" -> sigU, "etaBar34" -> etaBb, "etaBarP34" -> etaPb,
      "length" -> <|"boxes" -> lenBox, "Kt" -> lenKt, "statement" -> "log-length of the lift on [s_1, S_end] <= boxes, on [S_end, s] <= Kt log(s/S_end), S_end = 77.04; in B(+-1, 1/4) replace the path by a segment (Cauchy)"|>,
      "upperRoot" -> "for |lambda_C| >= 2 the lift is the upper root (N2 (b)), continued analytically up to S_0 <= 102 + 7/12 (node chart)",
      "scripts" -> {"w5r-c.wls", "w5r-lib.wl"}|>},
   Global`pkgPut[out, myDir <> "data/major2.m"];
   chk["C7: data/major2.m written and re-read", Global`pkgGet[myDir <> "data/major2.m"]["rhoMin"] === 3/4]],
  Print["  not written: some check failed"]];

summaryExit[];
