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
(* d3a3-d.wls -- agent d3-a3, step D: NUMERICAL SANITY (NOT part of any proof).  High-precision fibre points along X(t) at t = 8, 10, 12 and at offsets
   o = L - 122 from -8 to +6, several arguments of lambda; compared with the certified majorants of data/local-p6.m:
   D1  the fibre point: the base system (base, nh) iterated to convergence; the fibre equations re-checked through the RAW ORBIT SUMS at a few points;
   D2  theta_p6 from the formula (principal logs) and lamEx = lambda e^theta from the invariants; |theta| <= Theta(y, delta); |theta - (4/3) Q6| <= ThetaSharp;
   D3  the Hessian-root Moebius chart: A, gam, S', c2, c1, lam; lam = lamEx; the roots of P are M(u_i); |c2|, |c1|, |S - 1| within their majorants;
   D4  Phi_ij for all pairs <= PhiBar; the leading form theta ~ (4/3) Q6 + 3 iota.  Ratios observed/bound are printed. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/d3a3-lib.wl"];
Print["d3a3-d.wls   ", DateString[]];
loc = Global`pkgGet[d3Dir <> "/data/local-p6.m"];
ThF = loc["Theta"]; Th2F = loc["ThetaSharp"]; PhF = loc["PhiBar"]; c2F = loc["chart"]["c2"]; c1F = loc["chart"]["c1"]; sSF = loc["chart"]["Sminus1"];
wp = 400;
Iinv[{a0_, b0_, c0_, d0_, e0_}] := 12 a0 e0 - 3 b0 d0 + c0^2;
Jinv[{a0_, b0_, c0_, d0_, e0_}] := 72 a0 c0 e0 + 9 b0 c0 d0 - 27 a0 d0^2 - 27 e0 b0^2 - 2 c0^3;
acc[x_] := If[x == 0, 10.^-Accuracy[x], Abs[x]];
fibre[t_, o_, ph_] := Module[{ep = SetPrecision[Exp[-t/2], wp], Qn, sub, lam, sgn, base, nh, Uu0, T3, it, B1, B2, B3, al2, al3, bf, x, io, jo, th, lamEx, MpN, w3},
   Qn = Table[SetPrecision[Exp[2 Pi I marks[[k]]/48], wp] ep^(2 ddE[[k]]), {k, 7}];
   sub = Thread[QA -> Qn];
   MpN = Mp /. sub;
   lam = SetPrecision[Exp[o t + I ph], wp];
   sgn = (sig /. sub);
   base = sgn[[baseIdx]]; nh = -1;
   Do[Uu0 = MpN nh/lam;
    T3 = MpN (sgn[[3]] - (Rpoly[[3]] /. Thread[baseSyms -> base] /. Uu -> Uu0 /. sub));
    base = sgn[[baseIdx]] - Table[Rpoly[[baseIdx[[j]]]] /. Thread[baseSyms -> base] /. Uu -> Uu0 /. sub, {j, 6}];
    nh = lam/(T3 - lam), {it, 6}];
   Uu0 = MpN nh/lam; T3 = MpN (sgn[[3]] - (Rpoly[[3]] /. Thread[baseSyms -> base] /. Uu -> Uu0 /. sub));
   B1 = base[[5]]; B2 = base[[4]]; B3 = base[[3]];
   al2 = Qn[[6]] B2/B1^2; al3 = Qn[[6]]^2 Qn[[5]] B3/B1^3; w3 = (T3 - lam)/MpN; bf = MpN w3/B1^4;
   x = -T3/lam; io = (al2^2 - 3 al3)/(12 bf); jo = (8/3) al2 + (9 al2 al3 - 27 al3^2 - 2 al2^3)/(27 bf);
   th = Log[1 + x] - 4 Log[B1] + 3 Log[1 + io] - 2 Log[1 - jo];
   lamEx = -(27/64) Iinv[{1, -1, al2, -al3, bf}]^3/Jinv[{1, -1, al2, -al3, bf}]^2;
   <|"ep" -> ep, "Qn" -> Qn, "sub" -> sub, "lam" -> lam, "base" -> base, "nh" -> nh, "w3" -> w3, "T3" -> T3, "al2" -> al2, "al3" -> al3, "bf" -> bf, "x" -> x,
     "iota" -> io, "jota" -> jo, "theta" -> th, "lamEx" -> lamEx, "sgn" -> sgn, "Uu" -> Uu0|>];
chart[al2_, al3_, bf_] := Module[{P, pk, A, Tm, it, p0, p1, p2, p3, gm, Qg, Qd, Sp, lam, c2, S, c1},
   P[v_] := v^4 - v^3 + al2 v^2 - al3 v + bf;
   pk[AA_] := {P[AA], 4 AA^3 - 3 AA^2 + 2 al2 AA - al3, 6 AA^2 - 3 AA + al2, 4 AA - 1};
   Tm[AA_] := Module[{q = pk[AA]}, al2/3 + 2 AA^2 - q[[2]]^2/(8 q[[1]])];
   A = al2/3; Do[A = Tm[A], {it, 8}];
   {p0, p1, p2, p3} = pk[A]; gm = -p1/(4 p0);
   Qg = p0 gm^4 + p1 gm^3 + p2 gm^2 + p3 gm + 1; Qd = 4 p0 gm^3 + 3 p1 gm^2 + 2 p2 gm + p3;
   Sp = -Qd/Qg; lam = -p0/(Sp^4 Qg); c2 = gm Sp; S = Sp + A c2; c1 = A/S;
   <|"A" -> A, "hres" -> 8 p0 p2 - 3 p1^2, "gam" -> gm, "Sp" -> Sp, "lam" -> lam, "c2" -> c2, "S" -> S, "c1" -> c1, "P" -> P|>];

nOK = 0; nBad = 0; ratios = <|"theta" -> 0, "theta2" -> 0, "phi" -> 0, "c2" -> 0, "c1" -> 0, "S" -> 0|>;
upd[k_, r_] := (ratios[k] = Max[ratios[k], r]);
section["D1-D4  sample points"];
Do[Module[{fb, y, dl, ch, rtsP, us, modelRes, phis, ThV, Th2V, PhV, lead, okp},
    fb = fibre[t, o, ph];
    y = Abs[fb["lam"]]; dl = fb["ep"]^2;
    ch = chart[fb["al2"], fb["al3"], fb["bf"]];
    rtsP = vv /. NSolve[ch["P"][vv] == 0, vv, WorkingPrecision -> wp];
    rtsP = SortBy[rtsP, -Abs[#] &];
    us = (rtsP - ch["A"])/(ch["S"] - ch["c2"] rtsP);              (* u_i = M^{-1}(v_i) *)
    modelRes = Max[Abs[us^4 - us^3 - ch["lam"]]]/Max[1, Abs[ch["lam"]]];
    phis = Flatten[Table[Abs[Log[(1 + ch["c1"]/us[[i]])/(1 + ch["c1"]/us[[j]])] - Log[(1 + ch["c2"] us[[i]])/(1 + ch["c2"] us[[j]])]], {i, 4}, {j, i + 1, 4}]];
    ThV = ThF[y, dl]; Th2V = Th2F[y, dl]; PhV = PhF[y, dl];
    lead = (4/3) fb["Qn"][[6]] + 3 fb["iota"];
    okp = Abs[fb["theta"]] <= ThV && Abs[fb["theta"] - (4/3) fb["Qn"][[6]]] <= Th2V && Max[phis] <= PhV && Abs[ch["c2"]] <= c2F[y, dl] && Abs[ch["c1"]] <= c1F[y, dl] &&
      Abs[ch["S"] - 1] <= sSF[y, dl] && Abs[ch["lam"] - fb["lamEx"]] <= 10^-100 Abs[fb["lamEx"]] && Abs[fb["lamEx"] - fb["lam"] Exp[fb["theta"]]] <= 10^-100 Abs[fb["lamEx"]] &&
      modelRes < 10^-100;
    If[okp, nOK++, nBad++];
    upd["theta", N[Abs[fb["theta"]]/ThV]]; upd["theta2", N[Abs[fb["theta"] - (4/3) fb["Qn"][[6]]]/Th2V]]; upd["phi", N[Max[phis]/PhV]];
    upd["c2", N[Abs[ch["c2"]]/c2F[y, dl]]]; upd["c1", N[Abs[ch["c1"]]/c1F[y, dl]]]; upd["S", N[Abs[ch["S"] - 1]/sSF[y, dl]]];
    If[ph == 3/10,
     Print["  t = ", t, ", o = ", N[o, 5], ": |theta| = ", sci[Abs[fb["theta"]]], " (Theta ", sci[ThV], "), |theta - (4/3)Q6 - 3 iota| = ", sci[Abs[fb["theta"] - lead]],
      ", |c2| = ", sci[Abs[ch["c2"]]], ", |c1| = ", sci[Abs[ch["c1"]]], ", max|Phi| = ", sci[Max[phis]], " (PhiBar ", sci[PhV], "), |lam - lamEx|/|lam| = ", sci[acc[ch["lam"] - fb["lamEx"]]/Abs[fb["lamEx"]]],
      ", model residual ", sci[modelRes], If[okp, "", "   <-- BOUND VIOLATED"]]]],
  {t, {8, 10, 12}}, {o, {-8, -127/16, -79/10, -15/2, -7, -6, -4, -2, -1/2, 1/2, 2, 6}}, {ph, {3/10, 17/10, 31/10, 9/2}}];
Print["  max ratios observed/bound: ", N[ratios, 5]];
chk["D (sanity): at all " <> ToString[nOK + nBad] <> " sample points |theta| <= Theta, |theta - (4/3) Q6| <= ThetaSharp, |Phi_ij| <= PhiBar, the chart bounds hold, lam = lamEx = lambda e^theta and the roots of P are M(model roots)", nBad == 0];

section["D5  the fibre equations through the raw orbit sums (one point per t)"];
Do[Module[{fb, ch, rtsP, f, w, wL, Sraw, scale, devs},
   fb = fibre[t, -7, 3/10];
   rtsP = SortBy[vv /. NSolve[(vv^4 - vv^3 + fb["al2"] vv^2 - fb["al3"] vv + fb["bf"]) == 0, vv, WorkingPrecision -> wp], -Abs[#] &];
   f = fb["base"][[5]] rtsP;                                                     (* f_i = b1 v_i *)
   (* arm a {2,1}: e roots of mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3; arm {7}: g roots of mu^2 - g mu + Q7 w3 *)
   Module[{e, g, Qn = fb["Qn"], a1 = fb["base"][[1]], a2 = fb["base"][[2]], gg = fb["base"][[6]], w3 = fb["w3"], wv},
    e = SortBy[mu /. NSolve[mu^3 - a1 mu^2 + Qn[[1]] a2 mu - Qn[[1]]^2 Qn[[2]] w3 == 0, mu, WorkingPrecision -> wp], -Abs[#] &];
    g = SortBy[mu /. NSolve[mu^2 - gg mu + Qn[[7]] w3 == 0, mu, WorkingPrecision -> wp], -Abs[#] &];
    (* w1 = e1, w2 = e1 e2/Q1, w4 = f1 f2 f3/(Q6^2 Q5), w5 = f1 f2/Q6, w6 = f1, w7 = g1 *)
    wv = {e[[1]], e[[1]] e[[2]]/Qn[[1]], w3, f[[1]] f[[2]] f[[3]]/(Qn[[6]]^2 Qn[[5]]), f[[1]] f[[2]]/Qn[[6]], f[[1]], g[[1]]};
    Sraw = Table[Total[(Times @@ (Qn^(fw[[i]] - #))) (Times @@ (wv^(Cart . #))) & /@ orbs[[i]]], {i, 7}];
    scale = Table[Total[Abs[(Times @@ (Qn^(fw[[i]] - #))) (Times @@ (wv^(Cart . #)))] & /@ orbs[[i]]], {i, 7}];
    devs = Table[acc[Sraw[[i]] - fb["sgn"][[i]]]/scale[[i]], {i, {1, 2, 4, 5, 6, 7}}];
    Print["  t = ", t, ", o = -7: relative deviations of S_i(Q, w) - sigma_i (i != 3), raw orbit sums: ", sci /@ devs, ";  Lambda/kappa_C - (sigma3 - S3) = ",
     sci[acc[fb["lam"]/(Mp /. fb["sub"]) - (fb["sgn"][[3]] - Sraw[[3]])]/scale[[3]]]];
    chk["D5 (sanity): t = " <> ToString[t] <> ": the fibre point satisfies the fibre equations through the raw orbit sums to 1e-200 relative to the scale of the terms",
     Max[devs] < 10^-200 && acc[fb["lam"]/(Mp /. fb["sub"]) - (fb["sgn"][[3]] - Sraw[[3]])]/scale[[3]] < 10^-200]]], {t, {8, 12}}];

summaryExit[];
