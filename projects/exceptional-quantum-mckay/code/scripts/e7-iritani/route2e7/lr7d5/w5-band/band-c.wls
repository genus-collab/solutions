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
(* band-c.wls -- agent w5-band: NUMERICAL SANITY of the certified band bounds (NOT part of the proof; high-precision floating point).
   Reads data/band.m (written by band-b.wls) and rebuilds the same majorant nodes (band-maj.wl), evaluated POINTWISE at (delta, y).
   S1  at t = 8, 12, 16, offsets s = L - 110 on the widened band [47/16, 97/16], six phases of lambda: the true fibre point (base, node,
       mu-map, the four roots of the arm quartic by NSolve); the band chart against the roots (vB a root; the sector roots); the true |r_k|,
       |P1 - c0|, |E_k| against their majorants rho R0, delta^12 y W1p, rho KE.
   S2  the densities by central differences in ell (step 1e-40): |dlog f1/dell| <= C1 e^{-(122-L)t}, |dlog f_k/dell - 1/3| <= C3 rho; the observed
       ratios (expected about 1/9 of rho for the small roots, about 1 times delta^12 y for the big root).
   S3  the labels: on the lower overlap, the E5&E6 chart's root with A2 top label t_k is the band root of sector k; on the upper overlap, the
       Moebius map of the p6 chart fitted on three pairs (u_1 <-> f1, u_2 <-> sector 0, u_3 <-> sector 1) maps u_4 onto sector 2 (the fourth pair is a
       test), and its parameters obey d3-a3's bounds.
   S4  controls (must be detected): the shifted pairing fails the Moebius test; at t = 64, level 116 + 1/16 the true |r_k| exceeds the bound without the
       al' term and the true density deviation exceeds C3 e^{-(L-110)t/3} (the rate with its second term dropped); at t = 8, level 113 - 1/16 the
       true |r_k| exceeds the bound without the g term. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-lib.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-maj.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "band-maj.wl"}]];
Print["band-c.wls  ", DateString[]];
bd = Global`pkgGet[FileNameJoin[{myDir, "data", "band.m"}]];
C1 = bd["constants"]["C1"]; C3 = bd["constants"]["C3"];
Print["  constants from data/band.m: C1 = ", N[C1, 8], ", C3 = ", N[C3, 8]];
bx = bandExprs[bd["parameters"]["rmu"], bd["parameters"]["rr"]];
nv[e_, d_, y_] := N[evalAt[e, d, y], 30];

(* the numerical fibre of the band chart *)
numBase0[env_] := Module[{B = SetPrecision[ConstantArray[1, 6], env["prec"] + 10], Rv, Bn, it = 0},
   While[it < 40, Rv = rNum[env, B, 0]; Bn = env["sig"][[baseIdx]] - Rv[[baseIdx]]; it++; If[Max[Abs[Bn - B]] < 10^-(env["prec"] + 5), B = Bn; Break[]]; B = Bn]; B];
numMu[al2_, k5_, bh_, p_] := Module[{mu = SetPrecision[1, p + 10], vB, mn, it = 0},
   While[it < 300, vB = 1 - al2 mu; mn = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3; it++; If[Abs[mn - mu] < 10^-(p + 8), mu = mn; Break[]]; mu = mn]; mu];
(* the U = 0, bh = 0 comparison data (depends on t only): B^0, vB^0, c0 = Log B1^0 + Log vB^0 *)
cmpData[env_] := cmpData[env] = Module[{Qs = env["Q"], p = env["prec"], B0, al20, k50, mu0, vB0},
   B0 = numBase0[env]; al20 = Qs[[6]] B0[[4]]/B0[[5]]^2; k50 = Qs[[5]] B0[[3]] B0[[5]]/B0[[4]]^2;
   mu0 = numMu[al20, k50, 0, p]; vB0 = 1 - al20 mu0;
   <|"B0" -> B0, "vB0" -> vB0, "c0" -> Log[B0[[5]]] + Log[vB0]|>];
bandPoint[env_, ell_, full_ : True] := Module[{Qs = env["Q"], p = env["prec"], lam, lC, nb, B, w3, k5, al2, al3, bh, bf, mu, vB, alp, bep, rts, qp, cks, small, sect, c0, P1, rk, Ek},
   lam = Exp[ell]; lC = lam/(Qs[[4]] Qs[[5]]^2); nb = numBaseNode[env, lC]; B = nb["B"]; w3 = nb["w3"];
   k5 = Qs[[5]] B[[3]] B[[5]]/B[[4]]^2; al2 = Qs[[6]] B[[4]]/B[[5]]^2; al3 = k5 al2^2; bh = Qs[[5]]^2 Qs[[4]] w3 B[[5]]^2/B[[4]]^3; bf = bh al2^3;
   mu = numMu[al2, k5, bh, p]; vB = 1 - al2 mu;
   alp = (k5 - al2 bh/vB)/(vB mu^2); bep = bh/(vB mu^3); qp = -w3/lC - 1;
   rts = xv /. NSolve[xv^4 - xv^3 + al2 xv^2 - al3 xv + bf == 0, xv, WorkingPrecision -> p];
   cks = Table[Exp[(ell + I Pi (2 k + 1))/3] (B[[5]]/(B[[4]] mu)) ((1 + qp)/(B[[5]] vB))^(1/3), {k, 0, 2}];
   small = Select[rts, Abs[#] < 1/2 &];
   sect = Table[First[MinimalBy[small, Abs[#/(al2 mu) - cks[[k + 1]]] &]], {k, 0, 2}];
   If[! full, Return[<|"f1" -> B[[5]] vB, "fk" -> B[[5]] sect|>, Module]];
   rk = Table[sect[[k + 1]]/(al2 mu cks[[k + 1]]) - 1, {k, 0, 2}];
   c0 = cmpData[env]["c0"]; P1 = Log[B[[5]]] + Log[vB];
   Ek = Table[(1/3) Log[1 + qp] - (1/3) (P1 - c0) + Log[1 + rk[[k]]], {k, 3}];
   <|"lam" -> lam, "B" -> B, "w3" -> w3, "mu" -> mu, "vB" -> vB, "al2" -> al2, "k5" -> k5, "bh" -> bh, "alp" -> alp, "bep" -> bep, "qp" -> qp, "rts" -> rts,
     "cks" -> cks, "sect" -> sect, "small" -> small, "rk" -> rk, "P1c0" -> P1 - c0, "Ek" -> Ek, "f1" -> B[[5]] vB, "fk" -> B[[5]] sect,
     "g" -> 1/cks[[1]], "h" -> alp/cks[[1]]^2, "Pres" -> Abs[vB^4 - vB^3 + al2 vB^2 - al3 vB + bf]|>];
(* log f_1 and log f_k at ell, tracked by the sector of ell (the small root nearest al2 mu c_k(ell)) *)
logFs[env_, ell_] := Module[{r = bandPoint[env, ell, False]}, {r["f1"], Sequence @@ r["fk"]}];

phases = {0, 2, 4};
offs = {47/16, 3, 7/2, 4, 9/2, 5, 11/2, 6, 97/16};
maxR = <||>; add[k_, v_] := (maxR[k] = Max[Lookup[maxR, k, 0], v]);

section["S1 + S2  the band chart against the true roots, the majorants and the densities (t = 8, 12, 16)"];
Do[Module[{env = numEnv[t, 200], d = N[Exp[-t], 60]},
   Do[Module[{ell = s t + I ph, y = N[Exp[s t], 60], r, rho, eps = 10^-60, fp, fm, w},
      r = bandPoint[env, ell]; rho = N[y^(-1/3) + d^4 y^(1/3), 30];
      add["|P(vB)| (vB is a root)", r["Pres"]];
      add["three distinct sector roots (min distance ratio^-1)", 1/Min[Abs[r["sect"][[1]] - r["sect"][[2]]], Abs[r["sect"][[2]] - r["sect"][[3]]], Abs[r["sect"][[1]] - r["sect"][[3]]]]*Abs[r["sect"][[1]]]];
      add["|r_k|/(rho R0)", Max[Abs[r["rk"]]]/(rho nv[bx["R0"], d, y])];
      add["|P1 - c0|/(delta^12 y W1p)", Abs[r["P1c0"]]/(d^12 y nv[bx["W1p"], d, y])];
      add["|E_k|/(rho KE)", Max[Abs[r["Ek"]]]/(rho nv[bx["KE"], d, y])];
      add["max|small|/vsmall", Max[Abs[r["small"]]]/nv[bx["vsmall"], d, y]];
      add["|mu - 1|/Pmu", Abs[r["mu"] - 1]/nv[bx["Pmu"], d, y]];
      fp = logFs[env, ell + eps]; fm = logFs[env, ell - eps];
      w = Log[fp/fm]/(2 eps);
      add["|w1|/(C1 delta^12 y)", Abs[w[[1]]]/(C1 d^12 y)];
      add["max|w_k - 1/3|/(C3 rho)", Max[Abs[w[[2 ;; 4]] - 1/3]]/(C3 rho)];
      add["observed |w1|/(delta^12 y)", Abs[w[[1]]]/(d^12 y)];
      add["observed max|w_k - 1/3|/rho", Max[Abs[w[[2 ;; 4]] - 1/3]]/rho];
      add["|sum_i w_i - 1| (= |dLog(1+q')/dell|, product relation)", Abs[Total[w[[2 ;; 4]]] - 1 + w[[1]]]]], {s, offs}, {ph, phases}]; Print["  t = ", t, " done", tmL[]]], {t, {8, 12, 16}}];
KeyValueMap[Print["  max ", #1, " = ", sci[#2]] &, maxR];
chk["S1 (sanity): vB is a root of the arm quartic and the three sector roots are distinct, at all 81 points", maxR["|P(vB)| (vB is a root)"] < 10^-80 && maxR["three distinct sector roots (min distance ratio^-1)"] < 1];
chk["S1 (sanity): the true |r_k|, |P1 - c0|, |E_k|, max|small root|, |mu - 1| are below their majorants (ratio <= 1)",
  AllTrue[{"|r_k|/(rho R0)", "|P1 - c0|/(delta^12 y W1p)", "|E_k|/(rho KE)", "max|small|/vsmall", "|mu - 1|/Pmu"}, maxR[#] <= 1 &]];
chk["S2 (sanity): the densities obey the certified bounds: |w1| <= C1 e^{-(122-L)t}, |w_k - 1/3| <= C3 rho (ratios <= 1)",
  maxR["|w1|/(C1 delta^12 y)"] <= 1 && maxR["max|w_k - 1/3|/(C3 rho)"] <= 1];
chk["S2 (sanity): the observed deviations are of the predicted size: |w_k - 1/3| <= rho/8 (leading term |g + h|/9) and |w1| <= 1.01 delta^12 y (leading term |bf|)",
  maxR["observed max|w_k - 1/3|/rho"] <= 1/8 && maxR["observed |w1|/(delta^12 y)"] <= 101/100];
chk["S2 (sanity): the densities satisfy the product relation sum_i dlog f_i/dell = 1 + dLog(1 + q')/dell to 1e-30", maxR["|sum_i w_i - 1| (= |dLog(1+q')/dell|, product relation)"] < 10^-30];

section["S3  the labels: E5&E6 top labels at the lower overlap, p6 bottom labels at the upper overlap"];
Module[{errLo = 0, sepLo = Infinity, errHi = 0, ctlHi = Infinity, ctlS = Infinity, pars = {}},
  Do[Module[{env = numEnv[t, 120], ell = s t + I ph, r, e56, us, sp, cp, ct, tk, vk},
     r = bandPoint[env, ell]; e56 = numE56[env, Exp[ell]];
     sp = e56["sp"]; cp = e56["cp"];
     Do[ct = Exp[(ell + e56["theta"] + I Pi (2 k + 1))/3];
      tk = First[MinimalBy[e56["us"], Abs[# - ct] &]];
      vk = (1 - e56["vB"]) (sp tk + cp);
      errLo = Max[errLo, Abs[vk - r["sect"][[k + 1]]]/Abs[vk]];
      sepLo = Min[sepLo, Min[Abs[vk - r["sect"][[Mod[k + 1, 3] + 1]]], Abs[vk - r["sect"][[Mod[k + 2, 3] + 1]]]]/Abs[vk]], {k, 0, 2}]],
   {t, {8, 12}}, {s, {47/16, 3, 13/4, 7/2}}, {ph, {0, 2, 4}}];
  Print["  lower overlap: max |v(t_k of E5&E6) - v(sector k)|/|v| = ", sci[errLo], ";  min distance to the other sectors (relative) = ", sci[sepLo]];
  chk["S3 (sanity): on the lower overlap the E5&E6 root with A2 top label t_k is the band root of sector k (to 1e-50), and is far from the other two", errLo < 10^-50 && sepLo > 1];
  Do[Module[{env = numEnv[t, 120], ell = s t + I ph, r, Qs, a2, a3, bfv, II, JJ, lamEx, lamP6, thP6, mus, us, uB, uS, fitTest, res, resShift, x6},
     env = numEnv[t, 120]; r = bandPoint[env, ell]; Qs = env["Q"];
     a2 = r["al2"]; a3 = r["k5"] a2^2; bfv = r["bh"] a2^3;
     II = 12 bfv - 3 a3 + a2^2; JJ = 72 a2 bfv + 9 a2 a3 - 27 a3^2 - 27 bfv - 2 a2^3;
     lamEx = -(27/64) II^3/JJ^2; lamP6 = Qs[[6]]^3 Exp[ell]; thP6 = Log[lamEx/lamP6];
     x6 = SetPrecision[t dd[[6]] - 2 Pi I marks[[6]]/48, 140];
     mus = Table[Exp[(ell - 3 x6 + thP6 + I Pi (2 j + 1))/3], {j, 0, 2}];
     us = uu /. NSolve[uu^4 - uu^3 - lamEx == 0, uu, WorkingPrecision -> 110];
     uB = First[MinimalBy[us, Abs[# - 1] &]];
     uS = Table[First[MinimalBy[us, Abs[# - mus[[j + 1]]] &]], {j, 0, 2}];
     (* Moebius fit v (1 + c2 u) = S u + T on three pairs, test on the fourth *)
     fitTest[pairs_] := Module[{sol, c2, S, T, eqs},
       eqs = (#[[2]] (1 + c2 #[[1]]) == S #[[1]] + T) & /@ pairs[[1 ;; 3]];
       sol = First[Solve[eqs, {c2, S, T}]];
       {Abs[(pairs[[4, 2]] (1 + c2 pairs[[4, 1]]) - S pairs[[4, 1]] - T)]/Abs[pairs[[4, 2]]], Abs[S - 1] /. sol, Abs[c2] /. sol, Abs[T/S] /. sol} /. sol];
     res = fitTest[{{uB, r["vB"]}, {uS[[1]], r["sect"][[1]]}, {uS[[2]], r["sect"][[2]]}, {uS[[3]], r["sect"][[3]]}}];
     resShift = fitTest[{{uB, r["vB"]}, {uS[[1]], r["sect"][[2]]}, {uS[[2]], r["sect"][[3]]}, {uS[[3]], r["sect"][[1]]}}];
     errHi = Max[errHi, res[[1]]]; ctlHi = Min[ctlHi, resShift[[1]]]; ctlS = Min[ctlS, resShift[[2]]];
     AppendTo[pars, {t, N[s, 4], ph, N[Abs[thP6], 6], N[res[[2]], 6], N[res[[3]], 6], N[res[[4]], 6]}]],
   {t, {8, 12}}, {s, {65/16, 9/2, 5, 6, 97/16}}, {ph, {0, 2, 4}}];
  Print["  upper overlap: Moebius fit on (u_1 <-> f1, u_2 <-> sector 0, u_3 <-> sector 1): max relative residual of the fourth pair (u_4 <-> sector 2) = ", sci[errHi]];
  Print["  the fitted chart parameters (t, s, phase, |theta_p6|, |S - 1|, |c2|, |c1|) at the lowest level and t = 8: ", pars[[1 ;; 3]]];
  chk["S3 (sanity): on the upper overlap the Moebius map determined by v1 <-> f1, v2 <-> sector 0, v3 <-> sector 1 maps v4 onto sector 2 (residual < 1e-50): v_{j+2} of p6 = sector j",
   errHi < 10^-50];
  chk["S3 (sanity): the fitted chart obeys d3-a3's bounds: |theta_p6| <= 0.2728, |S - 1| <= 0.0910, |c2| <= 0.0910",
   AllTrue[pars, (#[[4]] <= 0.2728 && #[[5]] <= 0.0910 && #[[6]] <= 0.0910) &]];
  ctrl["S4 (sanity): the shifted pairing (sector j <-> v_{j+3}) fails the Moebius test: min relative residual of the fourth pair " <> sci[ctlHi] <> " > 1e-30 (the correct pairing: < 1e-50; the near-equilateral small triangle makes the shifted residual only O(rho))", ctlHi > 10^-30];
  ctrl["S4 (sanity): the Moebius map fitted with the shifted pairing is NOT the p6 chart: min |S - 1| = " <> sci[ctlS] <> " > 1/2, against d3-a3's certified |S - 1| <= 0.0910 (it is a near-rotation by e^{2 pi i/3})", ctlS > 1/2]];

section["S4  controls at the extreme points"];
Module[{env = numEnv[64, 700], s = 97/16, ell, r, d, y, g, h, rbd, wdev, fp, fm, eps = 10^-120},
  ell = s 64 + I 1; r = bandPoint[env, ell]; d = N[Exp[-64], 700]; y = N[Exp[s 64], 700];
  g = Abs[r["g"]]; h = Abs[r["h"]];
  rbd = (1/3) g (11/10)^2/(1 - g (11/10)^2);
  fp = logFs[env, ell + eps]; fm = logFs[env, ell - eps];
  wdev = Max[Abs[Log[fp/fm][[2 ;; 4]]/(2 eps) - 1/3]];
  Print["  t = 64, level 116 + 1/16: |g| = ", sci[g], ", |h| = ", sci[h], ", max|r_k| = ", sci[Max[Abs[r["rk"]]]], ", bound without al' = ", sci[rbd],
   ";  max|w_k - 1/3| = ", sci[wdev], " vs C3 e^{-(L-110)t/3} = ", sci[C3 y^(-1/3)], " and C3 rho = ", sci[C3 (y^(-1/3) + d^4 y^(1/3))]];
  ctrl["S4 (sanity): at t = 64, level 116 + 1/16 the true |r_k| exceeds the localisation bound without the al' term", Max[Abs[r["rk"]]] > rbd];
  ctrl["S4 (sanity): at t = 64, level 116 + 1/16 the true density deviation exceeds C3 e^{-(L-110)t/3} (the rate with its term e^{-(122-L)t/3} dropped)", wdev > C3 y^(-1/3)];
  chk["S4 (sanity): ... while it obeys the certified bound C3 rho there", wdev <= C3 (y^(-1/3) + d^4 y^(1/3))]];
Module[{env = numEnv[8, 120], s = 47/16, ell, r, h, rbd},
  ell = s 8; r = bandPoint[env, ell]; h = Abs[r["h"]];
  rbd = (1/3) h (11/10)/(1 - h (11/10));
  Print["  t = 8, level 113 - 1/16: |h| = ", sci[h], ", max|r_k| = ", sci[Max[Abs[r["rk"]]]], ", bound without g = ", sci[rbd]];
  ctrl["S4 (sanity): at t = 8, level 113 - 1/16 the true |r_k| exceeds the localisation bound without the g term", Max[Abs[r["rk"]]] > rbd]];

summaryExit[];
