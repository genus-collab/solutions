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
(* c1n-b.wls [t0] [slack] [out] -- agent c1-node, stage C1, step B: the CERTIFIED enclosures of the two node corners of E7.
   EXACT RATIONAL ARITHMETIC ONLY (no machine or arbitrary-precision floats in any check; N[] is used only to print).
   Arguments: t0 (default 5), slack (default 11/10; E6's asym-b used 2: the factor by which a radius exceeds the majorant that produced
   it in the iteration that constructs the polydisc; the proof is the final verification, whatever the slack), out (write the
   data files data/enc-Cminus.m, data/enc-Cplus.m only if this third argument is "out" and all checks pass).

   For each node corner p in {C- (label 4, sg = +1), C+ (label 1, sg = -1)} and every t >= t0 (ep = s = e^{-t/2} <= ep0, ep0 a certified
   rational upper bound of e^{-t0/2}):
   B1 [Step 3] The wall map F_p (c1n-a A2) in the unknowns v_j = u_j - sigma_{i_j} (u = (a1, a2, b3, b2, b1, g), i = (1, 2, 4, 5, 6, 7)),
      w2, w4, w7, om (w3 = r om):
        v_j -> -R_{i_j}(u, 1/w3);  w2 -> a2 - Q2 w3 a1/w2 + Q1 Q2^2 w3^2/w2^2;  w4 -> b3 - Q4 b2 w3/w4 + Q4^2 Q5 b1 w3^2/w4^2 - Q4^3 Q5^2 Q6 w3^3/w4^3;
        w7 -> g - Q7 w3/w7;  om -> sg sqrt(w2 w4 w7) (principal root),
      maps the polydisc P_p(ep) = {|v_j| <= K_j ep^n_j, |w2 - 1| <= Ke ep^ne, |w4 - 1| <= Kf ep^nf, |w7 - 1| <= Kg ep^ng, |om - sg| <= Kw ep^nw}
      into itself for EVERY ep in (0, ep0]; F_p is continuous there (all radii at ep0 < 1/10, so w2, w4, w7, om != 0 and
      |w2 w4 w7 - 1| < 1/10: the principal square root is analytic there).  Brouwer: a fixed point; by c1n-a A2 a point X' of the fibre
      F_X on the wall of alpha_3, so Lambda = kappa_C lambda_C, lambda_C = sigma_3 - w3 - R_3, is a root of D(.; t).
   B2 [Step 4] At any fixed point in P_p(ep): N := lambda_C - lambda*(1 + c) = sigma3 - sg r (2 + y + F) - R3rest - lambda*(1 + c) (c1n-a A3),
      expanded as a graded Taylor model exact to ep-order 5 = 2 g_C; all terms of order < 5 cancel EXACTLY (this certifies
      c = -+ r (Q2 + Q4 + Q7) and lambda* = (1 -+ r)^2); |rho - 1| <= epsBar(ep) := epN(ep)/den, den <= |lambda*(1 + c)|, and
      E_b(t) := epsBar(ep)/(1 - epsBar(ep0)) >= |Log rho| (|Log(1 + z)| <= |z|/(1 - |z|)).
   B3 The separation of the C pair: Re(ell1_1 - ell1_4) - E_1 - E_4 >= c ep for all t >= t0, c > 0 an explicit rational.
   B4 Controls: wrong c (sign; coefficient), wrong lambda*, wrong branch, radii too small, ep0 below e^{-t0/2}, a wrong cos bound. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "c1n-lib.wl"];
argsB = Rest[$ScriptCommandLine];
t0 = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 5];
slack = If[Length[argsB] >= 2, ToExpression[argsB[[2]]], 11/10];
writeOut = Length[argsB] >= 3 && argsB[[3]] === "out";
Print["c1n-b.wls   ", DateString[], "   t0 = ", t0, "   slack = ", slack, "   write data files: ", writeOut];

(* ================================================================================================================ *)
section["B0  ep0"];
ep0 = epZero[t0];
Print["  ep0 = ", ep0, " >= e^{-t0/2} = ", N[Exp[-t0/2], 12], "  (certified: sum_{k<=60} (t0/2)^k/k! > 1/ep0, all terms positive)"];
chk["B0: e^{-t0/2} < ep0 (exact rational certificate by a partial sum of the exponential series)", epZeroCert[t0, ep0]];
ctrl["B0: a candidate ep0 - 2/10^6 is NOT certified (the certificate can fail)", ! epZeroCert[t0, ep0 - 2/10^6]];
(* (an earlier development version also checked "ep0 < 1/10"; no proof step uses it, and it was removed: see logs/c1n-b-t4-s1.1-diag.log) *)

Qb = Table[{Qv[k], 1, 2 dd7[[k]]}, {k, 7}];                                   (* |Q_k| = ep^(2 dd_k) exactly along the path *)
sdev = Table[majPoly[sig7[[baseIdx[[j]]]] - 1, Qb], {j, 6}];                   (* |sigma_{i_j} - 1| <= sdev_j(ep) *)
chk["B0: the sigma-deviation majorants are ep-polys with non-negative rational coefficients and positive exponents",
  AllTrue[sdev, epCheck[#] && epMin[#] >= 1 &]];
Print["  |sigma - 1| (a1, a2, b3, b2, b1, g): leading orders ", epMin /@ sdev, ";  at ep0: ", sci /@ (epAt[#, ep0] & /@ sdev)];

(* ---------------- helpers ---------------- *)
rnd[x_] := Ceiling[x 10^8]/10^8;                                                (* round a positive rational UP *)
udevOf[rad_] := Table[epAt[sdev[[j]], ep0] + rad[[j, 1]] ep0^rad[[j, 2]], {j, 6}];   (* |u_j - 1| <= udev_j for all ep <= ep0 *)
bndBase[udev_, wb_] := Join[Table[{baseSyms[[j]], 1 + udev[[j]], 0}, {j, 6}], {{wv, wb[[1]], wb[[2]]}}, Qb];
Rmaj[i_, udev_, wb_] := majPoly[RW[[i]], bndBase[udev, wb]];
Rmaj3rest[udev_, wb_] := majPoly[RW[[3]] - Qv[3] aS[2] bS[3] gS wv, bndBase[udev, wb]];
one = <|0 -> 1|>;
(* the majorants of the node wall map on the polydisc with the given radii *)
nodeMaps[rad_, re_, rf_, rg_, rw_] := Module[{udev, rw0, re0, rf0, rg0, wb, M, Mpe, Mpf, Mg, Mw},
   udev = udevOf[rad];
   {rw0, re0, rf0, rg0} = (#[[1]] ep0^#[[2]]) & /@ {rw, re, rf, rg};
   wb = {1/(1 - rw0), -1};                                                       (* |1/w3| = 1/(|r| |om|) <= ep^-1/(1 - rw0) *)
   M = Table[Rmaj[baseIdx[[j]], udev, wb], {j, 6}];                             (* |v_j'| = |R_{i_j}(u, 1/w3)| *)
   (* |w2' - 1| <= |a2 - 1| + |Q2||w3||a1|/|w2| + |Q1||Q2|^2|w3|^2/|w2|^2,  |w3| <= ep (1 + rw0) *)
   Mpe = epAdd[sdev[[2]], epOfRad[rad[[2]]], <|3 -> (1 + udev[[1]]) (1 + rw0)/(1 - re0)|>, <|8 -> (1 + rw0)^2/(1 - re0)^2|>];
   (* |w4' - 1| <= |b3 - 1| + |Q4||b2||w3|/|w4| + |Q4|^2|Q5||b1||w3|^2/|w4|^2 + |Q4|^3|Q5|^2|Q6||w3|^3/|w4|^3 *)
   Mpf = epAdd[sdev[[3]], epOfRad[rad[[3]]], <|5 -> (1 + udev[[4]]) (1 + rw0)/(1 - rf0)|>, <|16 -> (1 + udev[[5]]) (1 + rw0)^2/(1 - rf0)^2|>,
     <|35 -> (1 + rw0)^3/(1 - rf0)^3|>];
   (* |w7' - 1| <= |g - 1| + |Q7||w3|/|w7| *)
   Mg = epAdd[sdev[[6]], epOfRad[rad[[6]]], <|11 -> (1 + rw0)/(1 - rg0)|>];
   (* |om' - sg| = |sqrt(P) - 1| <= |P - 1| <= (1 + |w2-1|)(1 + |w4-1|)(1 + |w7-1|) - 1  (|sqrt(1+x) - 1| = |x|/|1 + sqrt(1+x)| <= |x|) *)
   Mw = epAdd[epMul[epMul[epAdd[one, epOfRad[re]], epAdd[one, epOfRad[rf]]], epAdd[one, epOfRad[rg]]], <|0 -> -1|>];
   <|"udev" -> udev, "wb" -> wb, "M" -> M, "Mpe" -> Mpe, "Mpf" -> Mpf, "Mg" -> Mg, "Mw" -> Mw, "r0" -> {rw0, re0, rf0, rg0}|>];
upd[M_] := {rnd[slack epBound[M, epMin[M], ep0]], epMin[M]};
okIn[M_, {K_, n_}] := epCheck[M] && epMin[M] >= n && epBound[M, n, ep0] <= K;
verifyNode[rads_] := Module[{rad, re, rf, rg, rw, mp, oks, small},
   {rad, re, rf, rg, rw} = rads;
   mp = nodeMaps[rad, re, rf, rg, rw];
   oks = Join[Table[okIn[mp["M"][[j]], rad[[j]]], {j, 6}], {okIn[mp["Mpe"], re], okIn[mp["Mpf"], rf], okIn[mp["Mg"], rg], okIn[mp["Mw"], rw]}];
   small = Join[Thread[mp["r0"] < 1/10], Thread[mp["udev"] < 1/10], {epAt[mp["Mw"], ep0] < 1/10}];
   <|"maps" -> mp, "oks" -> oks, "small" -> small, "ok" -> (And @@ oks) && (And @@ small)|>];

(* ================================================================================================================ *)
section["B1  the self-map of the node wall map (Step 3)"];
rads = {ConstantArray[{1/100, 0}, 6], {1/100, 0}, {1/100, 0}, {1/100, 0}, {1/100, 0}};
Do[Module[{mp = nodeMaps @@ rads},
   rads = {Table[upd[mp["M"][[j]]], {j, 6}], upd[mp["Mpe"]], upd[mp["Mpf"]], upd[mp["Mg"]], upd[mp["Mw"]]}], {it, 8}];
ver = verifyNode[rads];
{radV, radE, radF, radG, radW} = rads;
Print["  radii {K, ep-order}:  v (a1, a2, b3, b2, b1, g) ", radV, ";  |w2-1| ", radE, ", |w4-1| ", radF, ", |w7-1| ", radG, ", |om - sg| ", radW];
Print["  at ep0: |v_j| <= ", sci /@ (#[[1]] ep0^#[[2]] & /@ radV), ";  |w2-1|, |w4-1|, |w7-1|, |om-sg| <= ", sci /@ (#[[1]] ep0^#[[2]] & /@ {radE, radF, radG, radW})];
Print["  margins (image bound/radius at ep0): ", N[Join[Table[epAt[ver["maps"]["M"][[j]], ep0]/(radV[[j, 1]] ep0^radV[[j, 2]]), {j, 6}],
     {epAt[ver["maps"]["Mpe"], ep0]/(radE[[1]] ep0^radE[[2]]), epAt[ver["maps"]["Mpf"], ep0]/(radF[[1]] ep0^radF[[2]]), epAt[ver["maps"]["Mg"], ep0]/(radG[[1]] ep0^radG[[2]]),
      epAt[ver["maps"]["Mw"], ep0]/(radW[[1]] ep0^radW[[2]])}], 4]];
chk["B1: the node wall map sends the polydisc P(ep) into itself for every ep in (0, ep0] (10 inequalities, monotone majorants; the same radii serve C- and C+, the map depends on sg only through om -> sg sqrt(.))",
  And @@ ver["oks"]];
chk["B1: continuity and branch: the radii of w2, w4, w7, om at ep0 are < 1/10 (divisors w2, w4, w7, om, w3 = r om nonzero), |u_j - 1| < 1/10, and |w2 w4 w7 - 1| <= Mw(ep0) < 1/10 (principal sqrt analytic)",
  And @@ ver["small"]];
chk["B1: all majorants used are ep-polys with non-negative rational coefficients and integer exponents (monotonicity applies)",
  AllTrue[Join[ver["maps"]["M"], {ver["maps"]["Mpe"], ver["maps"]["Mpf"], ver["maps"]["Mg"], ver["maps"]["Mw"]}], epCheck]];
(* controls: radii too small *)
Module[{rr2 = rads, v2},
  rr2[[5]] = {rads[[5, 1]]/4, rads[[5, 2]]};
  v2 = verifyNode[rr2];
  ctrl["B1: with the om-radius divided by 4 the self-map check FAILS", ! (And @@ v2["oks"])];
  rr2 = rads; rr2[[1, 2]] = {rads[[1, 2, 1]]/4, rads[[1, 2, 2]]};
  v2 = verifyNode[rr2];
  ctrl["B1: with the a2-radius divided by 4 the self-map check FAILS", ! (And @@ v2["oks"])];
  rr2 = rads; rr2[[1, 2]] = {rads[[1, 2, 1]], rads[[1, 2, 2]] + 1};
  v2 = verifyNode[rr2];
  ctrl["B1: with the a2-radius of one order higher (K ep^4 instead of K ep^3) the self-map check FAILS", ! (And @@ v2["oks"])]];

(* ================================================================================================================ *)
section["B2  the value (Step 4)"];
udevF = ver["maps"]["udev"]; wbF = ver["maps"]["wb"];
R3r = Rmaj3rest[udevF, wbF];
xPoly = ver["maps"]["Mw"];                                                     (* |x| = |w2 w4 w7 - 1| at the fixed point *)
xK = {epBound[xPoly, epMin[xPoly], ep0], epMin[xPoly]};
yPoly = epAdd[epMul[epMul[epAdd[one, sdev[[2]], epOfRad[radV[[2]]]], epAdd[one, sdev[[3]], epOfRad[radV[[3]]]]], epAdd[one, sdev[[6]], epOfRad[radV[[6]]]]], <|0 -> -1|>];
yK = {epBound[yPoly, epMin[yPoly], ep0], epMin[yPoly]};                        (* |y| = |a2 b3 g - 1| *)
e0x = xK[[1]] ep0^xK[[2]];
R3K = {epBound[R3r, epMin[R3r], ep0], epMin[R3r]};
Print["  |x| = |w2 w4 w7 - 1| <= ", sci[xK[[1]]], " ep^", xK[[2]], ";  |y| = |a2 b3 g - 1| <= ", sci[yK[[1]]], " ep^", yK[[2]], ";  |R3rest| <= ", sci[R3K[[1]]], " ep^", R3K[[2]]];
chk["B2: |x| <= xK ep^2 with xK ep0^2 < 1 (so T1, T2 series converge: |T1| <= (1/8)|x|^2/(1-|x|), |T2| <= (3/8)|x|^2/(1-|x|)), and R3rest is O(ep^9) (order > 5: a bounded symbol suffices)",
  e0x < 1 && xK[[2]] >= 2 && yK[[2]] >= 2 && R3K[[2]] >= 6 && epCheck[xPoly] && epCheck[yPoly] && epCheck[R3r]];
gsN = Join[DeleteCases[Qb, {Qv[3], _, _}], {{rr, 1, 1}}, Table[{vv[j], radV[[j, 1]], radV[[j, 2]]}, {j, 6}],
   {{T1s, (1/8) xK[[1]]^2/(1 - e0x), 2 xK[[2]]}, {T2s, (3/8) xK[[1]]^2/(1 - e0x), 2 xK[[2]]}, {xs, xK[[1]], xK[[2]]}, {ys, yK[[1]], yK[[2]]},
    {R3rs, R3K[[1]], R3K[[2]]}}];
nmaxN = 5;
gN[e_] := gtm[e /. Qv[3] -> rr^2, gsN, nmaxN];                                  (* at C: Q3 = r^2 exactly (r = e^{-x_3/2}) *)
gMN[a_, b_] := gtmMul[a, b, gsN, nmaxN];
(* a2 = sigma2 - R_2(u, 1/w3) EXACTLY, with 1/w3 = sg (1 - x/2 + T2)/r and Q3 = r^2: every monomial Q3^m3 w3^-k becomes sg^k r^(2 m3 - k) (1 - x/2 + T2)^k *)
R2gtm[sg_] := R2gtm[sg] = Module[{cr = CoefficientRules[RW[[2]], RWvars], U, IZ},
   U = Table[gN[sig7[[baseIdx[[j]]]] + vv[j]], {j, 6}]; IZ = gN[sg (1 - xs/2 + T2s)];
   Fold[gtmAdd, {0, <||>}, Map[Function[term, Module[{ex = term[[1]], mono},
       mono = term[[2]] (Times @@ (QQ^ReplacePart[ex[[8 ;; 14]], 3 -> 0])) rr^(2 ex[[10]] - ex[[7]]);
       gtmMulL[Join[{gN[mono]}, Flatten[Table[ConstantArray[U[[j]], ex[[j]]], {j, 6}], 1], ConstantArray[IZ, ex[[7]]]], gsN, nmaxN]]], cr]]];
(* N = sigma3 - sg r (2 + y + F) - R3rest - lamS (1 + cc), y = a2 b3 g - 1 (a2 exact, b3 = sigma4 + v3, g = sigma7 + v6), F = T1 + (1 + y) T2 - x y/2 *)
sig3G = gN[sig7[[3]]]; sig2G = gN[sig7[[2]]];
nodeInner[sg_] := nodeInner[sg] = Module[{A2g, B3g, Gg, Ym},
   A2g = gtmAdd[sig2G, gtmNeg[R2gtm[sg]]];
   B3g = gN[sig7[[4]] + vv[3]]; Gg = gN[sig7[[7]] + vv[6]];
   Ym = gtmAdd[gMN[gMN[A2g, B3g], Gg], gN[-1]];
   gtmScal[gMN[gN[rr], gtmAdd[gN[2 + T1s + (1 + ys) T2s - xs ys/2], Ym]], -sg]];    (* -sg r (2 + y + F) *)
nodeNum[sg_, lamS_, cc_] := gtmAdd[sig3G, nodeInner[sg], gN[-R3rs], gN[-(lamS (1 + cc))]];
cornerData = <|"C-" -> <|"sg" -> 1, "label" -> "4", "file" -> "enc-Cminus.m"|>, "C+" -> <|"sg" -> -1, "label" -> "1", "file" -> "enc-Cplus.m"|>|>;
den0 = (1 - ep0)^2 (1 - ep0 (ep0^2 + ep0^4 + ep0^10));                         (* |(1 - sg r)^2 (1 - sg r y1)| >= den0 for ep <= ep0 *)
chk["B2: den0 = (1 - ep0)^2 (1 - ep0 (ep0^2 + ep0^4 + ep0^10)) > 0 bounds |lambda*(1 + c)| from below on (0, ep0] (|r| = ep, |y1| <= ep^2 + ep^4 + ep^10)", den0 > 0];
(* compact dominating polynomial: N[] only chooses the decimal scale; Ceiling makes every stored coefficient >= the exact one *)
nKeep = 14;
roundUpSig[x_, d_] := If[x == 0, 0, Module[{e = Floor[Log10[N[x, 50]]]}, Ceiling[x 10^(d - 1 - e)]/10^(d - 1 - e)]];
tailOf[a_Association, nk_] := Total[KeyValueMap[#2 ep0^(#1 - nk - 1) &, KeySelect[a, # > nk &]]];
compactUp[a_Association, nk_] := epClean[Join[Map[roundUpSig[#, 8] &, KeySelect[a, # <= nk &]], <|nk + 1 -> roundUpSig[tailOf[a, nk], 8]|>]];
dominates[c_Association, a_Association, nk_] := epCheck[c] && AllTrue[Keys[c], 5 <= # <= nk + 1 &] &&
   AllTrue[Keys[KeySelect[a, # <= nk &]], Lookup[c, #, 0] >= a[#] &] && Lookup[c, nk + 1, 0] >= tailOf[a, nk];
results = <||>;
Do[Module[{sg = cornerData[cn]["sg"], lab = cornerData[cn]["label"], lamS, cc, N0, epN, low, epsBar, e0, Epoly, Ecomp, Kb},
   lamS = cornC[cn]["lamStar"] /. r -> rr; cc = cornC[cn]["c"] /. r -> rr;
   N0 = nodeNum[sg, lamS, cc];
   low = N0[[1]]; epN = gtmBound[N0, gsN];
   Print["  ", cn, " (label ", lab, ", sg = ", sg, "): lambda* = ", lamS, ", c = ", cc];
   Print["    N: exact part up to ep-order 5 = ", low /. Qv[k_] :> Subscript[Q, k], ";  remainder min order ", epMin[N0[[2]]]];
   chk["B2 " <> cn <> ": all terms of N of ep-order < 5 cancel EXACTLY (certifies c = " <> ToString[InputForm[cc /. rr -> r]] <> " and lambda* = " <> ToString[InputForm[lamS /. rr -> r]] <> " to this order)",
    epMin[epN] >= 5 && epCheck[epN]];
   chk["B2 " <> cn <> ": the exact order-5 part contains -sg r Q1 Q2 (the Q1 Q2 part of LR7's leading remainder -+(r Q1 Q2 - r Q2^2/4)); the bound is not vacuous: N is not O(ep^6)",
    Coefficient[Coefficient[Coefficient[low, rr, 1], Qv[1], 1], Qv[2], 1] === -sg && epMin[epN] == 5];
   chk["B2 " <> cn <> ": the exact part of N is exactly -sg r (T1 + T2 - x y/2 + Q1 Q2) (order 5; in particular no r Q4 term survives, so the r Q4 term of c is confirmed at order 5 as well; r Q7 is of order 11)",
    Expand[low - (-sg) rr (T1s + T2s - xs ys/2 + Qv[1] Qv[2])] === 0];
   epsBar = epScale[epN, 1/den0];
   e0 = epAt[epsBar, ep0];
   Epoly = epScale[epsBar, 1/(1 - e0)];                                       (* |Log rho| <= |rho - 1|/(1 - |rho - 1|) <= epsBar(ep)/(1 - epsBar(ep0)) *)
   Print["    |rho - 1| <= epsBar(ep) <= ", sci[epBound[epsBar, 5, ep0]], " ep^5;  epsBar(ep0) = ", sci[e0], ";  exact E_b: ", Length[Epoly], " terms, exponents ", epMin[Epoly], "..",
    Max[Keys[Epoly]], ", ", ByteCount[Epoly], " bytes;  E_b(t0) = ", sci[epAt[Epoly, ep0]]];
   chk["B2 " <> cn <> ": epsBar(ep0) < 1/2, and the exact E_b is an ep-poly with non-negative rational coefficients and all exponents >= 5 = 2 g_C",
    e0 < 1/2 && epCheck[Epoly] && epMin[Epoly] >= 5];
   (* the COMPACT E_b used from here on (and stored): coefficients of s^5..s^14 rounded UP to 8 significant digits, and the tail
      sum_{n > 14} E_n s^n <= s^15 sum_{n > 14} E_n ep0^(n - 15) (monotonicity, s <= ep0) folded, rounded up, into the s^15 coefficient *)
   Ecomp = compactUp[Epoly, nKeep];
   chk["B2 " <> cn <> ": the compact E_b (" <> ToString[Length[Ecomp]] <> " terms, exponents 5.." <> ToString[nKeep + 1] <> ") dominates the exact E_b on (0, ep0]: coefficientwise for n <= " <>
     ToString[nKeep] <> ", and its s^" <> ToString[nKeep + 1] <> " coefficient >= the tail bound sum_{n>" <> ToString[nKeep] <> "} E_n ep0^(n-" <> ToString[nKeep + 1] <> ") (exact)",
    dominates[Ecomp, Epoly, nKeep] && epMin[Ecomp] >= 5];
   Kb = epBound[Ecomp, 5, ep0];
   Print["    compact E_b(s) = ", InputForm[epPoly[Ecomp, Global`s]]];
   Print["    E_b(t) <= ", sci[Kb], " e^{-5 t/2}  (t >= ", t0, ");  E_b(t0) = ", sci[epAt[Ecomp, ep0]], " (exact E_b(t0) = ", sci[epAt[Epoly, ep0]], ")"];
   chk["B2 " <> cn <> ": E_b(t0) < 10^-3 (compact E_b)", epAt[Ecomp, ep0] < 10^-3];
   If[cn === "C-", EexactCm = Epoly];
   results[cn] = <|"sg" -> sg, "label" -> lab, "lamS" -> lamS, "c" -> cc, "low" -> low, "epsBar0" -> e0, "Epoly" -> Ecomp, "Kb" -> Kb, "Et0" -> epAt[Ecomp, ep0],
     "exactStats" -> {Length[Epoly], epMin[Epoly], Max[Keys[Epoly]], ByteCount[Epoly], N[epAt[Epoly, ep0], 10]}|>],
  {cn, {"C-", "C+"}}];
Module[{bad = results["C-"]["Epoly"]},
  bad[5] = Floor[EexactCm[5] 10^3]/10^3;
  ctrl["B2: a compact polynomial whose s^5 coefficient is rounded DOWN (" <> sci[bad[5]] <> " < exact " <> sci[EexactCm[5]] <> ") fails the dominance check", ! dominates[bad, EexactCm, nKeep]];
  bad = results["C-"]["Epoly"]; bad[nKeep + 1] = bad[nKeep + 1]/2;
  ctrl["B2: a compact polynomial whose tail coefficient is halved fails the dominance check", ! dominates[bad, EexactCm, nKeep]]];
Clear[EexactCm];

(* ---------------- controls of Step 4 ---------------- *)
Module[{sg = 1, lamS = (1 - rr)^2, y1 = Qv[2] + Qv[4] + Qv[7], cases},
  cases = {
    {"C-: c with the wrong sign (+r (Q2 + Q4 + Q7))", nodeNum[1, lamS, rr y1]},
    {"C-: c with the wrong Q2 coefficient (-r (Q2/2 + Q4 + Q7))", nodeNum[1, lamS, -rr (Qv[2]/2 + Qv[4] + Qv[7])]},
    {"C-: no first correction (c = 0)", nodeNum[1, lamS, 0]},
    {"C-: wrong lambda* (1 - 2 r, the r^2 dropped)", nodeNum[1, 1 - 2 rr, -rr y1]},
    {"C-: wrong branch (the C+ fixed point, om = -sqrt(P), against the C- value (1 - r)^2 (1 - r y1))", nodeNum[-1, lamS, -rr y1]},
    {"C+: c with the wrong sign (-r (Q2 + Q4 + Q7))", nodeNum[-1, (1 + rr)^2, -rr y1]}};
  Do[Module[{epN = gtmBound[cs[[2]], gsN]},
     Print["    control ", cs[[1]], ": min order of N = ", epMin[epN], ";  lowest terms ", Short[Select[MonomialList[cs[[2, 1]], Join[{rr}, QQ]], (Exponent[#, rr] + Exponent[#, QQ] . (2 dd7)) < 5 &], 3]];
     ctrl["B2: " <> cs[[1]] <> ": the exact cancellation below order 5 FAILS", ! (epMin[epN] >= 5)]], {cs, cases}]];

(* ================================================================================================================ *)
section["B3  the separation of the C pair"];
(* Re(ell1_1 - ell1_4) = 2 Re(Log(1 + r) - Log(1 - r)) + Re(Log(1 + r y1) - Log(1 - r y1)) = 4 Re artanh(r) + Re(...)  (same level and phase);
   4 Re artanh r >= 4 ep cos(pi/12) - (4/3) ep^3/(1 - ep^2)  (artanh r = sum r^(2k+1)/(2k+1), arg r = pi/12);
   |Log(1 +- r y1)| <= cb/(1 - cb), cb = ep (ep^2 + ep^4 + ep^10) >= |r y1|.
   Hence Re(ell1_1 - ell1_4) - E_1 - E_4 >= ep [4 cos(pi/12) - (4/3) ep^2/(1 - ep^2) - 2 (ep^2 + ep^4 + ep^10)/(1 - cb) - (E_1 + E_4)(ep)/ep],
   and every subtracted term is non-decreasing in ep (E_b has non-negative coefficients and exponents >= 5), so the bracket is >= its value at ep0. *)
kap = 9659/10000;
certCos[k_] := k > 0 && 4 k^2 - 2 > 0 && (4 k^2 - 2)^2 < 3;                    (* 4k^2 - 2 < sqrt3 <=> k^2 < (2 + sqrt3)/4 = cos^2(pi/12) *)
chk["B3: cos(pi/12) > 9659/10000 (exact: 4 k^2 - 2 > 0 and (4 k^2 - 2)^2 < 3, cos^2(pi/12) = (2 + sqrt 3)/4)", certCos[kap]];
ctrl["B3: the false bound cos(pi/12) > 97/100 is rejected by the same certificate", ! certCos[97/100]];
cb0 = ep0 (ep0^2 + ep0^4 + ep0^10);
sepC = 4 kap - (4/3) ep0^2/(1 - ep0^2) - 2 (ep0^2 + ep0^4 + ep0^10)/(1 - cb0) - epAt[results["C+"]["Epoly"], ep0]/ep0 - epAt[results["C-"]["Epoly"], ep0]/ep0;
cSep = Floor[sepC 1000]/1000;
Print["  (Re(ell1_1 - ell1_4) - E_1 - E_4)/ep >= ", N[sepC, 8], " >= c = ", cSep, "  for all t >= t0"];
chk["B3: the C pair is separated: Re(ell1_1 - ell1_4) - E_1 - E_4 >= c ep with c = " <> ToString[cSep, InputForm] <> " > 0, for all t >= t0 (real parts: all lifts by 2 pi i at once)",
  sepC >= cSep && cSep > 0 && cb0 < 1 && AllTrue[{results["C+"]["Epoly"], results["C-"]["Epoly"]}, epMin[#] >= 1 &]];
chk["B3: E_b(t) <= E_b(t0) < pi for t >= t0 (non-negative coefficients, positive exponents)", results["C-"]["Et0"] < 3 && results["C+"]["Et0"] < 3];
(* for Step 5 (separation from the other levels): |Re ell1_b(t) - 102 t| <= 2 s/(1 - s) + cb/(1 - cb) for C-+, since Re 2 Log(1 -+ r) = 2 log|1 -+ r|
   lies in [2 log(1 - s), 2 log(1 + s)] and -log(1 - s) = sum s^k/k <= s/(1 - s); |Re Log(1 + c)| <= |c|/(1 - |c|) <= cb/(1 - cb); increasing in s. *)
offC = 2 ep0/(1 - ep0) + cb0/(1 - cb0);
Print["  |Re ell1_b(t) - 102 t| <= offC = ", N[offC, 8], "  (C-+, all t >= t0);  with E_b: |Re log u_b - 102 t| <= ", N[offC + results["C-"]["Et0"], 8]];
chk["B3: |Re ell1_b(t) - 102 t| <= offC = 2 s0/(1 - s0) + cb0/(1 - cb0) < 1/5 for C- and C+ and all t >= t0 (exact rational; for the level separation of Step 5)", offC < 1/5];

(* ================================================================================================================ *)
section["B4  the enclosure data"];
sSym = Global`s; tSym = Global`t;
Print["  label  corner  E_b(t0)       K (E_b <= K s^5)   E_b(6)        E_b(10)"];
Do[Module[{rs = results[cn]},
   Print["  ", StringPadRight[rs["label"], 5], "  ", StringPadRight[cn, 6], "  ", sci[rs["Et0"]], "     ", sci[rs["Kb"]], "          ", sci[epAt[rs["Epoly"], Exp[-3]]], "     ", sci[epAt[rs["Epoly"], Exp[-5]]]]], {cn, {"C-", "C+"}}];
If[writeOut && nFail == 0 && nCtrlSeen == nCtrl,
  Do[Module[{rs = results[cn], sg = cornerData[cn]["sg"], cExpr, ell1, note},
     cExpr = cornC[cn]["c"];                                                 (* in Global`r, Qv *)
     ell1 = Function[Evaluate[tSym], Evaluate[102 tSym - 67 I Pi/12 + 2 Log[1 - sg Exp[I Pi/12 - tSym/2]] +
         Log[1 - sg Exp[I Pi/12 - tSym/2] (Exp[I Pi/8 - tSym] + Exp[I Pi/8 - 2 tSym] + Exp[I Pi/12 - 5 tSym])]]];
     note = "agent c1-node (stage C1, c1n-b.wls " <> ToString[t0, InputForm] <> " " <> ToString[slack, InputForm] <> " out): certified enclosure of the node corner " <> cn <>
       " (label " <> rs["label"] <> ") of E7 for all t >= t0.  s = e^{-t/2} <= s0 (s0 rational, certified >= e^{-t0/2}).  For every t >= t0 the node wall map " <>
       "(unknowns v = (a1,a2,b3,b2,b1,g) - sigma, w2, w4, w7, om; w3 = r om) has a fixed point in the polydisc |v_j| <= K s^n, |w2-1|, |w4-1|, |w7-1| <= K s^n, |om - sg| <= K s^n " <>
       "(\"polydisc\", sg = " <> ToString[sg] <> "), which lies on the wall of alpha_3; its value u_b = kappa_C lambda_C is a root of D(.; t) with " <>
       "|Log rho_b| <= E_b(t) = Epoly(s), rho_b = u_b/(kappa_C lambda* (1 + c)), kappa_C = e^{<omega_3, X(t)>} = e^{102 t - 67 i pi/12}.  So u_b lies in " <>
       "exp(ell1_b(t) + closed disc(0, E_b(t))).  ell1_b(t) = 102 t - 67 i pi/12 + 2 Log(1 -+ r) + Log(1 + c), r = e^{i pi/12} s, Q_k = e^{2 pi i marks_k/48} s^(2 dd_k) " <>
       "(Q2 = e^{i pi/8} s^2, Q4 = e^{i pi/8} s^4, Q7 = e^{i pi/12} s^10), principal Log.  Epoly has exponents >= 5 = 2 g_b; E_b(t) <= E_b(t0).  " <>
       "The C pair separation: Re(ell1_1 - ell1_4) - E_1 - E_4 >= separationC s for t >= t0.  Uniqueness of the root in the disc, simplicity and continuity in t " <>
       "(Steps 5, 6) are NOT part of this file: they need all eight corners.";
     Global`pkgPut[<|"corner" -> cn, "label" -> rs["label"], "t0" -> t0, "s0" -> ep0,
        "s0certificate" -> "Sum_{k=0..60} (t0/2)^k/k! > 1/s0 (exact), hence e^{-t0/2} < s0",
        "Epoly" -> epPoly[rs["Epoly"], sSym], "EpolyAssoc" -> rs["Epoly"], "Et0" -> rs["Et0"], "Kb" -> rs["Kb"], "Et0up" -> roundUpSig[rs["Et0"], 6], "Kbup" -> roundUpSig[rs["Kb"], 6],
        "EpolyNote" -> "compact form: dominates on (0, s0] the exact majorant epsBar(s)/(1 - epsBar(s0)) (" <> ToString[rs["exactStats"][[1]]] <>
          " terms, exponents " <> ToString[rs["exactStats"][[2]]] <> ".." <> ToString[rs["exactStats"][[3]]] <> "; exact value at s0 " <> ToString[rs["exactStats"][[5]]] <>
          "): coefficients of s^5..s^14 rounded up, tail above s^14 bounded at s0 into the s^15 coefficient; dominance checked exactly in c1n-b.wls",
        "gb" -> 5/2, "cb" -> cExpr, "lamstar" -> cornC[cn]["lamStar"],
        "logLamStarCan" -> cornC[cn]["logLamStarCan"], "level" -> 102, "phaseOverPi" -> -67/12, "ell1" -> ell1,
        "QalongPath" -> Table[Qv[k] -> Exp[2 Pi I marks7[[k]]/48] Exp[-dd7[[k]] tSym], {k, 7}], "rAlongPath" -> (Global`r -> Exp[I Pi/12] Exp[-tSym/2]),
        "polydisc" -> <|"sg" -> sg, "v_a1" -> radV[[1]], "v_a2" -> radV[[2]], "v_b3" -> radV[[3]], "v_b2" -> radV[[4]], "v_b1" -> radV[[5]], "v_g" -> radV[[6]],
          "w2-1" -> radE, "w4-1" -> radF, "w7-1" -> radG, "om-sg" -> radW, "format" -> "{K, n}: |unknown| <= K s^n for all s in (0, s0]"|>,
        "separationC" -> cSep, "ReOffsetBound" -> offC, "ReOffsetBoundUp" -> roundUpSig[offC, 6],
        "ReOffsetNote" -> "|Re ell1_b(t) - 102 t| <= 2 s/(1-s) + cb/(1-cb) <= ReOffsetBound for all t >= t0, cb = s (s^2 + s^4 + s^10)",
        "slack" -> slack,
        "scripts" -> {"c1n-lib.wl", "c1n-a.wls", "c1n-b.wls"}, "note" -> note|>,
      myDir <> "data/" <> cornerData[cn]["file"]];
     Print["  written data/", cornerData[cn]["file"]]], {cn, {"C-", "C+"}}],
  Print["  data files NOT written (third argument \"out\" absent, or a check failed)"]];

summaryExit[];
