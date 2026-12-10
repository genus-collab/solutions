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
(* c1q-b.wls [T0] -- agent c1-quart (E7 stage C1): the CERTIFIED enclosures of the critical values of the quartic-arm corners
   E4&E5 (label 3', A1) and E5&E6 (label 2', A2) for all t >= t0 (default t0 = 5).  EXACT RATIONAL ARITHMETIC ONLY.
   s = e^{-t/2} <= s0, s0 a rational with e^{-t0/2} < s0 (certified by a partial sum of the exponential series).
   For each corner b:
   (1) STEP 3 (existence): a polydisc P_b(s) (radii K_j s^n_j) in the unknowns of the wall map F_b is mapped into itself for EVERY
       s in (0, s0]; F_b is continuous on it (all divisors bounded away from 0, |al'| < 1/3 for the h-series); Brouwer gives a fixed point;
       by c1q-a (A2/A3) and LR7/a1 (a), (b), (c), Lemma 0 its Lambda = kappa_p lambda is a root of D(.; t) (X' on the wall of alpha_4 resp. alpha_5).
   (2) the scales of the four roots of the quartic at the fixed point (which roots collide), for all s <= s0.
   (3) STEP 4 (value): rho_b = u_b/(kappa_p lambda*_p (1 + c_p)) satisfies den_b (rho_b - 1) = num_b (c1q-a A5); graded Taylor models of
       num_b in s, exact up to the order 2 g_b, with all lower orders cancelling EXACTLY (this certifies c_b; controls with wrong c_b), and
       the exact order-2g_b part equal to the leading remainder of the table; |rho_b - 1| <= epsBar_b(s), epsBar_b(s0) < 1/2,
       E_b(s) := epsBar_b(s)/(1 - epsBar_b(s0)) >= |Log rho_b|, a polynomial in s with non-negative rational coefficients, exponents >= 2 g_b.
   Wall maps (base = (A1, A2, B3, B2, B1, G) = sigma + v; al2 = Q6 B2/B1^2, k5 = Q5 B3 B1/B2^2):
     E4&E5: v = -R(sigma + v, Uu), Uu = Q4 nu, nu = 4 B2/(B3^2 D), D = sigp - (1 - Sp) k5 sigp^3/4, Sp = k5 al2 sigp,
            sigp = 1/(1 - X), X = (3/4) k5 sigp - (1/2) k5 sigp Sp.
     E5&E6: v = -R(sigma + v, Uu), Uu = Q4 Q5^2 nu, nu = B1^2/(B2^3 bh), vB = 1 - al2 mu, al' = (k5 - al2 bh/vB)/(vB mu^2),
            mu = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3, bh = vB mu^3 b_+(al'), b_+(a) = -4/27 + (2/3) a - (1/4) a^2 h(a).
   Output: data/enc-E4E5.m, data/enc-E5E6.m. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "c1q-lib.wl"}]];
argsB = Rest[$ScriptCommandLine];
t0 = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 5];
writeOut = ! (Length[argsB] >= 2 && argsB[[2]] === "nowrite");
Print["c1q-b.wls  ", DateString[], "   t0 = ", t0, "   write = ", writeOut];

section["B0  s0 and the sigma majorants"];
s0 = s0Of[t0];
Print["  s0 = ", s0, " >= e^{-t0/2} = ", N[Exp[-t0/2], 12], "  (certified: sum_{k<=60} (t0/2)^k/k! > 1/s0, all terms positive)"];
chk["B0: e^{-t0/2} < s0 (exact rational certificate: partial sum of the exponential series exceeds 1/s0)", Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0];
ctrl["B0: the same certificate for s0' = s0 - 2/10^6 (below e^{-t0/2}) fails", ! (Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/(s0 - 2/10^6))];
rnd[x_] := Ceiling[x 10^8]/10^8;                                       (* rounds a positive rational UP *)
sdev = Table[majPoly[sigBase[[j]] - 1, Qbnd], {j, 6}];                 (* |sigma_{i_j} - 1| <= sdev_j(s), j over the base *)
Print["  |sigma - 1| (base order A1, A2, B3, B2, B1, G): leading orders ", spMin /@ sdev, ";  at s0: ", sci /@ (spAt[#, s0] & /@ sdev)];
udevOf[rad_] := Table[rUp[spAt[sdev[[j]], s0] + rad[[j, 1]] s0^rad[[j, 2]]], {j, 6}];          (* |U_j - 1| <= udev_j for all s <= s0 *)
Rmaj[i_, udev_, {Kw_, nw_}] := majPoly[Rpoly[[i]], Join[Table[{baseSyms[[j]], 1 + udev[[j]], 0}, {j, 6}], {{Uu, Kw, nw}}, Qbnd]];
selfOK[M_, {K_, n_}] := (spMin[M] >= n && spBound[M, n, s0] <= K);
results = <||>;

(* ================================================================================================================ *)
(*                                              E4&E5 (label 3')                                                     *)
(* ================================================================================================================ *)
e45Map[rad_, ksp_] := Module[{udev, Kk5, Kal2, sp0, KSp, MX, X0, Msig, D0dev, Knu, M},
   udev = udevOf[rad];
   Kk5 = rUp[(1 + udev[[3]]) (1 + udev[[5]])/(1 - udev[[4]])^2];            (* |k5| <= Kk5 s^6 *)
   Kal2 = rUp[(1 + udev[[4]])/(1 - udev[[5]])^2];                           (* |al2| <= Kal2 s^8 *)
   sp0 = ksp s0^6;                                                      (* |sigp - 1| <= sp0 *)
   KSp = rUp[Kk5 Kal2 (1 + sp0)];                                            (* |Sp| <= KSp s^14 *)
   MX = spAdd[spMono[(3/4) Kk5 (1 + sp0), 6], spMono[(1/2) Kk5 (1 + sp0) KSp, 20]];   (* |X| <= MX(s) *)
   X0 = rUp[spAt[MX, s0]];
   Msig = spScale[MX, 1/(1 - X0)];                                      (* |1/(1 - X) - 1| = |X|/|1 - X| <= MX(s)/(1 - X0) *)
   D0dev = rUp[sp0 + (1 + KSp s0^14) Kk5 s0^6 (1 + sp0)^3/4];               (* |D - 1| <= D0dev *)
   Knu = rUp[4 (1 + udev[[4]])/((1 - udev[[3]])^2 (1 - D0dev))];             (* |nu| <= Knu, |Uu| = |Q4| |nu| <= Knu s^4 *)
   M = Table[Rmaj[baseIdx[[j]], udev, {Knu, 4}], {j, 6}];
   <|"udev" -> udev, "Kk5" -> Kk5, "Kal2" -> Kal2, "sp0" -> sp0, "KSp" -> KSp, "MX" -> MX, "X0" -> X0, "Msig" -> Msig, "D0dev" -> D0dev, "Knu" -> Knu, "M" -> M|>];
e45Check[rad_, ksp_] := Module[{mp = e45Map[rad, ksp], oks},
   oks = Join[Table[selfOK[mp["M"][[j]], rad[[j]]], {j, 6}], {selfOK[mp["Msig"], {ksp, 6}]},
     Thread[mp["udev"] < 1/10], {mp["X0"] < 1/10, mp["D0dev"] < 1/10}];
   <|"ok" -> AllTrue[oks, TrueQ], "oks" -> oks, "map" -> mp|>];

section["B1  E4&E5 (label 3'): the self-map of the polydisc (Step 3)"];
Module[{rad = ConstantArray[{1/100, 0}, 6], ksp = 1, mp, chkd},
  Do[mp = e45Map[rad, ksp];
   rad = Table[{rnd[2 spBound[mp["M"][[j]], spMin[mp["M"][[j]]], s0]], spMin[mp["M"][[j]]]}, {j, 6}];
   ksp = rnd[2 spBound[mp["Msig"], 6, s0]], {4}];
  chkd = e45Check[rad, ksp]; mp = chkd["map"];
  Print["  radii of v = base - sigma (K, s-order), base order (A1, A2, B3, B2, B1, G): ", rad];
  Print["  |sigp - 1| <= ", ksp, " s^6;  |k5| <= ", sci[mp["Kk5"]], " s^6;  |al2| <= ", sci[mp["Kal2"]], " s^8;  |Sp| <= ", sci[mp["KSp"]], " s^14;  |D - 1| <= ", sci[mp["D0dev"]],
   ";  |Uu| <= ", sci[mp["Knu"]], " s^4;  max udev = ", sci[Max[mp["udev"]]]];
  chk["B1 E4&E5: the wall map sends the polydisc {|v_j| <= K_j s^n_j, |sigp - 1| <= Ks s^6} into itself for every s in (0, s0], and |base - 1| < 1/10, |X| < 1/10, |D - 1| < 1/10 there (F continuous: B_j, 1 - X, D nonzero)",
   chkd["ok"]];
  results["E4&E5"] = <|"rad" -> rad, "ksp" -> ksp, "map" -> mp|>];

section["B2  E4&E5: the scales of the four roots at the fixed point (which roots collide)"];
(* at a fixed point P(v) = (v^2 - SS v + PP)(v - Sp/2)^2 (c1q-a A2), SS = 1 - Sp, PP = al2 D/sigp^2.  The roots of the first factor are
   v1 = SS (1 + sq)/2, v2 = SS (1 - sq)/2 = 2 PP/(SS (1 + sq)), sq = sqrt(1 - x) principal, x = 4 PP/SS^2, |x| < 1 (Re sq > 0, c1q-a A4):
   |v1| >= |SS| (2 - |x|)/2, 2|PP|/(|SS| (2 + |x|)) <= |v2| <= 2|PP|/(|SS| (2 - |x|)).  Lower bounds use |Q6| = s^8 (exact along the path). *)
Module[{mp = results["E4&E5"]["map"], udev, cPPlo, cPPhi, SSlo, SShi, x0, v1lo, v2hi, v2lo, okA, okB},
  udev = mp["udev"];
  cPPlo = ((1 - udev[[4]])/(1 + udev[[5]])^2) (1 - mp["D0dev"])/(1 + mp["sp0"])^2;     (* |PP| >= cPPlo s^8 *)
  cPPhi = mp["Kal2"] (1 + mp["D0dev"])/(1 - mp["sp0"])^2;                              (* |PP| <= cPPhi s^8 *)
  SSlo = 1 - mp["KSp"] s0^14; SShi = 1 + mp["KSp"] s0^14;
  x0 = 4 cPPhi s0^8/SSlo^2;
  v1lo = SSlo (2 - x0)/2; v2hi = 2 cPPhi/(SSlo (2 - x0)); v2lo = 2 cPPlo/(SShi (2 + x0));
  Print["  |x| <= ", sci[x0], ";  |v1| >= ", sci[v1lo], ";  ", sci[v2lo], " s^8 <= |v2| <= ", sci[v2hi], " s^8;  |v3| = |v4| = |Sp|/2 <= ", sci[mp["KSp"]/2], " s^14"];
  Print["    (12 digits) v1lo = ", N[v1lo, 12], ", v2lo = ", N[v2lo, 12], ", v2hi = ", N[v2hi, 12], ", KSp/2 = ", N[mp["KSp"]/2, 12], ", x0 = ", N[x0, 12]];
  okA = x0 < 1 && v1lo > v2hi s0^8;
  okB = v2lo > (mp["KSp"]/2) s0^6;
  chk["B2 E4&E5: |x| < 1 and |v1| > |v2| for all s <= s0 (v1 = 1 + O(s^8), v2 = al2 (1 + O(s^2)))", okA];
  chk["B2 E4&E5: |v2| > |Sp/2| = |v3| = |v4| for all s <= s0: the double root is the pair of the two SMALLEST roots, f3 = f4 (f_i = B1 v_i): the wall of alpha_4", okB];
  ctrl["B2 E4&E5: the reversed claim |v2| < |Sp/2| is refuted by the same bounds", ! (v2hi s0^8 < (mp["KSp"]/2) s0^14) && v2lo s0^8 > (mp["KSp"]/2) s0^14];
  results["E4&E5"] = Join[results["E4&E5"], <|"roots" -> <|"x0" -> x0, "v1lo" -> v1lo, "v2lo" -> v2lo, "v2hi" -> v2hi, "v34hi" -> mp["KSp"]/2|>|>]];

(* the value: num = (1/lamS)(Q4 B2 S3 - B3^2 D/4) - B2 (1 + c), den = B2 (1 + c)  (c1q-a A5 for lamS = -1/4) *)
e45Value[cc_, lamS_, nmax_] := Module[{st = results["E4&E5"], mp, rad, gs, g, gM, U, B3, B2, B1, iB2, iB1, k5, al2, sp0, Sp0, X0, sigp1, Sp1, D1, S3, num, M3, K3, n3},
   mp = st["map"]; rad = st["rad"];
   M3 = Rmaj[3, mp["udev"], {mp["Knu"], 4}]; n3 = spMin[M3]; K3 = rUp[spBound[M3, n3, s0]];
   gs = Join[Qbnd, Table[{vv[j], rad[[j, 1]], rad[[j, 2]]}, {j, 6}], {{sps, st["ksp"], 6}, {R3s, K3, n3}}];
   g[e_] := gtm[e, gs, nmax]; gM[a_, b_] := gtmMul[a, b, gs, nmax];
   U = Table[g[sigBase[[j]] + vv[j]], {j, 6}];
   {B3, B2, B1} = U[[{3, 4, 5}]];
   iB2 = gtmRecip[B2, gs, nmax, s0]; iB1 = gtmRecip[B1, gs, nmax, s0];
   k5 = gtmMulL[{g[Qv[5]], B3, B1, iB2, iB2}, gs, nmax];
   al2 = gtmMulL[{g[Qv[6]], B2, iB1, iB1}, gs, nmax];
   sp0 = g[1 + sps];                                                       (* level 0 *)
   Sp0 = gtmMulL[{k5, al2, sp0}, gs, nmax];
   X0 = gtmAdd[gtmScal[gM[k5, sp0], 3/4], gtmScal[gtmMulL[{k5, sp0, Sp0}, gs, nmax], -1/2]];
   sigp1 = gtmRecip[gtmAdd[g[1], gtmNeg[X0]], gs, nmax, s0];               (* level 1: sigp = 1/(1 - X), exact at the fixed point *)
   Sp1 = gtmMulL[{k5, al2, sigp1}, gs, nmax];
   D1 = gtmAdd[sigp1, gtmScal[gtmMulL[{gtmAdd[g[1], gtmNeg[Sp1]], k5, sigp1, sigp1, sigp1}, gs, nmax], -1/4]];
   S3 = g[sigE7[[3]] - R3s];
   num = gtmAdd[gtmScal[gtmAdd[gtmMulL[{g[Qv[4]], B2, S3}, gs, nmax], gtmScal[gtmMulL[{B3, B3, D1}, gs, nmax], -1/4]], 1/lamS],
     gtmNeg[gM[B2, g[1 + cc]]]];
   <|"num" -> num, "gs" -> gs, "K3" -> K3, "n3" -> n3, "sigp1" -> sigp1, "D1" -> D1|>];

section["B3  E4&E5: the value (Step 4): exact cancellation to order 2 g = 6 and the bound"];
Module[{st = results["E4&E5"], mp, vl, num, gs, low, ord, part6, epsN, cbar0, denMin, epsBar, e0, Ep, K},
  mp = st["map"];
  vl = e45Value[-2 Qv[4] - Qv[5]/2, -1/4, 6];
  num = vl["num"]; gs = vl["gs"];
  low = Expand[num[[1]]]; ord = gtmMinOrder[num, gs]; part6 = gtmOrderPart[num, gs, 6];
  Print["  |R_3| <= ", sci[vl["K3"]], " s^", vl["n3"], ";  sigp (level 1) exact part: ", InputForm[vl["sigp1"][[1]]], ";  D exact part: ", InputForm[vl["D1"][[1]]]];
  Print["  num: exact part (orders <= 6) = ", InputForm[low], ";  min order of the exact part ", ord, ";  min order of the remainder ", spMin[num[[2]]]];
  chk["B3 E4&E5: the exact part of num is a polynomial in Q1..Q7 only (the unknowns enter only through the remainder)", SubsetQ[QQ, Variables[low]]];
  chk["B3 E4&E5: all terms of num of s-order < 6 = 2 g_b cancel EXACTLY (lambda* = -1/4 and the Q4-term -2 Q4 of c_b are right)", ord >= 6 && spMin[num[[2]]] >= 6];
  chk["B3 E4&E5: the exact order-6 part of num is -2 Q3 Q4, the leading remainder of the table (so also the Q5-term -Q5/2 of c_b is exact: c_b = -2 Q4 - Q5/2 is the full first correction)",
   Expand[part6 - (-2 Qv[3] Qv[4])] === 0];
  epsN = gtmBound[num, gs];
  cbar0 = spAt[majPoly[-2 Qv[4] - Qv[5]/2, Qbnd], s0];                                       (* |c| <= 2 s^4 + s^6/2 *)
  denMin = (1 - mp["udev"][[4]]) (1 - cbar0);                                                (* |B2 (1 + c)| >= denMin *)
  epsBar = spScale[epsN, 1/denMin]; e0 = rUp[spAt[epsBar, s0]];
  Ep = spScale[epsBar, 1/(1 - e0)]; K = spBound[Ep, 6, s0];
  Print["  |num| <= ", sci[spBound[epsN, 6, s0]], " s^6 (s <= s0);  |B2 (1 + c)| >= ", sci[denMin], ";  epsBar(s0) = ", sci[e0], ";  E_b(t0) = ", sci[spAt[Ep, s0]],
   ";  E_b(t) <= ", sci[K], " e^{-3 t} (t >= t0);  first coefficients of E_b: ", Table[{n, sci[Lookup[Ep, n, 0]]}, {n, 6, 12, 2}]];
  Print["    (12 digits) denMin = ", N[denMin, 12], ", epsBar(s0) = ", N[e0, 12], ", E_b(t0) = ", N[spAt[Ep, s0], 12], ", K = ", N[K, 12]];
  chk["B3 E4&E5: epsBar(s0) < 1/2, E_b has non-negative rational coefficients and all exponents >= 6, and E_b(t0) < 10^-3", e0 < 1/2 && spOK[Ep] && spMin[Ep] >= 6 && spAt[Ep, s0] < 10^-3];
  results["E4&E5"] = Join[results["E4&E5"], <|"Ep" -> Ep, "K" -> K, "epsBar0" -> e0, "denMin" -> denMin, "numLow" -> low, "K3" -> vl["K3"], "n3" -> vl["n3"]|>];
  (* supplementary (not needed for the enclosure): with nmax = 8 the exact part is still free of the unknowns (the v's enter at order >= 10
     in num), so its order-8 part can be inspected: no term of Q-degree 1 (no Q6 term) *)
  Module[{vl8 = e45Value[-2 Qv[4] - Qv[5]/2, -1/4, 8], low8, deg1},
   low8 = Expand[vl8["num"][[1]]];
   deg1 = Select[DeleteCases[MonomialList[low8, QQ], 0], Total[Exponent[#, QQ]] == 1 &];
   Print["  num with nmax = 8: exact part = ", InputForm[low8]];
   chk["B3 E4&E5 (supplementary): with nmax = 8 the exact part of num is still a polynomial in the Q's only and contains no term of Q-degree 1 (no Q6 term at order 8)",
    SubsetQ[QQ, Variables[low8]] && deg1 === {} && gtmMinOrder[vl8["num"], vl8["gs"]] >= 6]]];

(* ================================================================================================================ *)
(*                                              E5&E6 (label 2')                                                     *)
(* ================================================================================================================ *)
e56Map[rad_, kmu_, kbh_, branch_ : "plus"] := Module[{udev, Kk5, Kal2, mu0, bh0, vdev0, Mmu, Mal, a0, hb, MvBmu, Mbp, Mbh, Knu, M},
   udev = udevOf[rad];
   Kk5 = rUp[(1 + udev[[3]]) (1 + udev[[5]])/(1 - udev[[4]])^2];            (* |k5| <= Kk5 s^6 *)
   Kal2 = rUp[(1 + udev[[4]])/(1 - udev[[5]])^2];                           (* |al2| <= Kal2 s^8 *)
   mu0 = kmu s0^8; bh0 = kbh s0^6;                                      (* |mu - 1| <= mu0, |bh + 4/27| <= bh0 *)
   vdev0 = rUp[Kal2 (1 + mu0) s0^8];                                         (* |1 - vB| = |al2 mu| <= vdev0 *)
   (* mu' - 1 = al2 mu/vB - k5 al2/vB^2 + al2^2 bh/vB^3 *)
   Mmu = spAdd[spMono[Kal2 (1 + mu0)/(1 - vdev0), 8], spMono[Kk5 Kal2/(1 - vdev0)^2, 14], spMono[Kal2^2 (4/27 + bh0)/(1 - vdev0)^3, 16]];
   (* |al'| = |k5 - al2 bh/vB|/(|vB| |mu|^2) *)
   Mal = spScale[spAdd[spMono[Kk5, 6], spMono[Kal2 (4/27 + bh0)/(1 - vdev0), 8]], 1/((1 - vdev0) (1 - mu0)^2)];
   a0 = rUp[spAt[Mal, s0]]; hb = hBounds[a0];
   If[hb === $Failed, Return[<|"fail" -> "a0 >= 1/3"|>, Module]];
   (* |vB mu^3 - 1| <= |1 - vB| |mu|^3 + |mu - 1| (|mu|^2 + |mu| + 1) *)
   MvBmu = spAdd[spMono[Kal2 (1 + mu0)^4, 8], spMono[kmu (3 + 3 mu0 + mu0^2), 8]];
   (* |b(al') + 4/27|:  b_+: (2/3)|a| + (1/4)|a|^2 |h(a)|;  control branch b_- = (1/4) a^2 h(a): |b_- + 4/27| <= 4/27 + (1/4)|a|^2 |h| *)
   Mbp = If[branch === "plus", spAdd[spScale[Mal, 2/3], spScale[spMul[Mal, Mal], hb["hAbsMax"]/4]], spAdd[spConst[4/27], spScale[spMul[Mal, Mal], hb["hAbsMax"]/4]]];
   (* bh' + 4/27 = vB mu^3 (b + 4/27) - (4/27)(vB mu^3 - 1) *)
   Mbh = spAdd[spScale[Mbp, (1 + vdev0) (1 + mu0)^3], spScale[MvBmu, 4/27]];
   Knu = rUp[(1 + udev[[5]])^2/((1 - udev[[4]])^3 (4/27 - bh0))];            (* |nu| <= Knu, |Uu| = |Q4 Q5^2 nu| <= Knu s^16 *)
   M = Table[Rmaj[baseIdx[[j]], udev, {Knu, 16}], {j, 6}];
   <|"udev" -> udev, "Kk5" -> Kk5, "Kal2" -> Kal2, "mu0" -> mu0, "bh0" -> bh0, "vdev0" -> vdev0, "Mmu" -> Mmu, "Mal" -> Mal, "a0" -> a0, "hb" -> hb,
     "Mbh" -> Mbh, "Knu" -> Knu, "M" -> M|>];
e56Check[rad_, kmu_, kbh_, branch_ : "plus"] := Module[{mp = e56Map[rad, kmu, kbh, branch], oks},
   If[KeyExistsQ[mp, "fail"], Return[<|"ok" -> False, "map" -> mp|>, Module]];
   oks = Join[Table[selfOK[mp["M"][[j]], rad[[j]]], {j, 6}], {selfOK[mp["Mmu"], {kmu, 8}], selfOK[mp["Mbh"], {kbh, 6}]},
     Thread[mp["udev"] < 1/10], {mp["vdev0"] < 1/10, mp["mu0"] < 1/10, mp["bh0"] < 1/100, mp["a0"] < 1/100}];
   <|"ok" -> AllTrue[oks, TrueQ], "oks" -> oks, "map" -> mp|>];

section["B4  E5&E6 (label 2'): the self-map of the polydisc (Step 3)"];
Module[{rad = ConstantArray[{1/100, 0}, 6], kmu = 1, kbh = 1, mp, chkd},
  Do[mp = e56Map[rad, kmu, kbh];
   rad = Table[{rnd[2 spBound[mp["M"][[j]], spMin[mp["M"][[j]]], s0]], spMin[mp["M"][[j]]]}, {j, 6}];
   kmu = rnd[2 spBound[mp["Mmu"], 8, s0]]; kbh = rnd[2 spBound[mp["Mbh"], 6, s0]], {4}];
  chkd = e56Check[rad, kmu, kbh]; mp = chkd["map"];
  Print["  radii of v (K, s-order), base order (A1, A2, B3, B2, B1, G): ", rad];
  Print["  |mu - 1| <= ", kmu, " s^8;  |bh + 4/27| <= ", kbh, " s^6;  |k5| <= ", sci[mp["Kk5"]], " s^6;  |al2| <= ", sci[mp["Kal2"]], " s^8;  |al'| <= ", sci[mp["a0"]],
   " at s0;  |Uu| <= ", sci[mp["Knu"]], " s^16;  max udev = ", sci[Max[mp["udev"]]]];
  chk["B4 E5&E6: the wall map sends the polydisc {|v_j| <= K_j s^n_j, |mu - 1| <= Kmu s^8, |bh + 4/27| <= Kbh s^6} into itself for every s in (0, s0], with |base - 1| < 1/10, |1 - vB| < 1/10, |al'| < 1/100 < 1/3 (F continuous: B_j, vB, mu, bh nonzero, h-series convergent)",
   chkd["ok"]];
  results["E5&E6"] = <|"rad" -> rad, "kmu" -> kmu, "kbh" -> kbh, "map" -> mp|>];

section["B5  E5&E6: the scales of the four roots at the fixed point (which roots collide)"];
(* at a fixed point P(v) = (v - vB)(v - (1 - vB) y_d)^2 (v - (1 - vB) y_3), y_d = (1 + s')/3, y_3 = (1 - 2 s')/3, s' = sqrt(1 - 3 al')
   (c1q-a A3); |s' - 1| <= 3 |al'| (c1q-a A4); |1 - vB| = |al2| |mu|; lower bounds use |Q6| = s^8 along the path. *)
Module[{mp = results["E5&E6"]["map"], udev, e3, dHi, dLo, sHi, ok1, ok2},
  udev = mp["udev"];
  e3 = 3 mp["a0"];
  dHi = mp["Kal2"] (1 + mp["mu0"]) (2 + e3)/3;                                         (* |double root| <= dHi s^8 *)
  dLo = ((1 - udev[[4]])/(1 + udev[[5]])^2) (1 - mp["mu0"]) (2 - e3)/3;                 (* |double root| >= dLo s^8 *)
  sHi = mp["Kal2"] (1 + mp["mu0"]) (1 + 2 e3)/3;                                       (* |third small root| <= sHi s^8 *)
  Print["  |vB| >= ", sci[1 - mp["vdev0"]], ";  ", sci[dLo], " s^8 <= |double root| <= ", sci[dHi], " s^8;  |(1 - vB) y_3| <= ", sci[sHi], " s^8;  |s' - 1| <= ", sci[e3]];
  Print["    (12 digits) |vB| >= ", N[1 - mp["vdev0"], 12], ", dLo = ", N[dLo, 12], ", dHi = ", N[dHi, 12], ", sHi = ", N[sHi, 12], ", e3 = ", N[e3, 12]];
  ok1 = (1 - mp["vdev0"]) > dHi s0^8;
  ok2 = e3 < 1/3 && (2 - e3) > (1 + 2 e3);
  chk["B5 E5&E6: |vB| > |(1 - vB) y_d| for all s <= s0 (the big root is simple)", ok1];
  chk["B5 E5&E6: |y_d| > |y_3| (|s' - 1| < 1/3): the double root is the pair of the 2nd and 3rd roots in modulus, f2 = f3 (f_i = B1 v_i): the wall of alpha_5", ok2];
  (* control: the same ordering test applied to the roots of the other branch b_- (double root (1 - s')/3, simple root (1 + 2 s')/3,
     c1q-a A3): the lower bound of |(1 - s')/3| is 0 and the upper bound of |(1 + 2 s')/3| is (3 + 2 e3)/3, so the test must fail *)
  ctrl["B5 E5&E6: for the other branch b_- the ordering test |double| > |simple| fails (there the double root is the SMALLEST pair)",
   ! (0 > (3 + 2 e3)/3)];
  results["E5&E6"] = Join[results["E5&E6"], <|"roots" -> <|"vBlo" -> 1 - mp["vdev0"], "dLo" -> dLo, "dHi" -> dHi, "sHi" -> sHi, "e3" -> e3|>|>]];

(* the value: num = (1/lamS)(Q4 Q5^2 B1^2 S3 - B2^3 bh) - B1^2 (1 + c), den = B1^2 (1 + c)  (c1q-a A5 for lamS = 4/27) *)
e56Value[cc_, lamS_, nmax_, branch_ : "plus", nLev_ : 3] := Module[{st = results["E5&E6"], mp, rad, gs, g, gM, U, B3, B2, B1, iB2, iB1, k5, al2, bG, lev, muG, bhG, alpG,
    S3, num, M3, K3, n3, levs = {}},
   mp = st["map"]; rad = st["rad"];
   M3 = Rmaj[3, mp["udev"], {mp["Knu"], 16}]; n3 = spMin[M3]; K3 = rUp[spBound[M3, n3, s0]];
   gs = Join[Qbnd, Table[{vv[j], rad[[j, 1]], rad[[j, 2]]}, {j, 6}], {{mus, st["kmu"], 8}, {bhs, st["kbh"], 6}, {R3s, K3, n3}}];
   g[e_] := gtm[e, gs, nmax]; gM[a_, b_] := gtmMul[a, b, gs, nmax];
   U = Table[g[sigBase[[j]] + vv[j]], {j, 6}];
   {B3, B2, B1} = U[[{3, 4, 5}]];
   iB2 = gtmRecip[B2, gs, nmax, s0]; iB1 = gtmRecip[B1, gs, nmax, s0];
   k5 = gtmMulL[{g[Qv[5]], B3, B1, iB2, iB2}, gs, nmax];
   al2 = gtmMulL[{g[Qv[6]], B2, iB1, iB1}, gs, nmax];
   (* b(a): b_+(a) = -4/27 + (2/3) a - (1/4) a^2 h(a), |h| <= hAbsMax(a0); the last term is pure remainder (order >= 12 > nmax) *)
   bG[aG_] := Module[{Ma = gtmBound[aG, gs], a0, hb},
     a0 = rUp[spAt[Ma, s0]]; hb = hBounds[a0];
     If[hb === $Failed, Print["  b(a): |a| bound >= 1/3"]; Abort[]];
     If[branch === "plus", gtmAdd[g[-4/27], gtmScal[aG, 2/3], {0, spScale[spMul[Ma, Ma], hb["hAbsMax"]/4]}], {0, spScale[spMul[Ma, Ma], hb["hAbsMax"]/4]}]];
   lev[{mG_, bG0_}] := Module[{vB, ivB, imu, alp, muN, bhN},
     vB = gtmAdd[g[1], gtmNeg[gM[al2, mG]]];
     ivB = gtmRecip[vB, gs, nmax, s0]; imu = gtmRecip[mG, gs, nmax, s0];
     alp = gtmMulL[{gtmAdd[k5, gtmNeg[gtmMulL[{al2, bG0, ivB}, gs, nmax]]], ivB, imu, imu}, gs, nmax];
     muN = gtmAdd[ivB, gtmNeg[gtmMulL[{k5, al2, ivB, ivB}, gs, nmax]], gtmMulL[{al2, al2, bG0, ivB, ivB, ivB}, gs, nmax]];
     bhN = gtmMulL[{vB, mG, mG, mG, bG[alp]}, gs, nmax];
     {muN, bhN, alp}];
   muG = g[1 + mus]; bhG = g[-4/27 + bhs];                                  (* level 0: the polydisc symbols *)
   Do[{muG, bhG, alpG} = lev[{muG, bhG}]; AppendTo[levs, {muG, bhG, alpG}], {nLev}];   (* levels 1..nLev: exact identities at the fixed point *)
   S3 = g[sigE7[[3]] - R3s];
   num = gtmAdd[gtmScal[gtmAdd[gtmMulL[{g[Qv[4] Qv[5]^2], B1, B1, S3}, gs, nmax], gtmNeg[gtmMulL[{B2, B2, B2, bhG}, gs, nmax]]], 1/lamS],
     gtmNeg[gtmMulL[{B1, B1, g[1 + cc]}, gs, nmax]]];
   <|"num" -> num, "gs" -> gs, "K3" -> K3, "n3" -> n3, "levels" -> levs|>];

section["B6  E5&E6: the value (Step 4): exact cancellation to order 2 g = 10 and the bound"];
Module[{st = results["E5&E6"], mp, vl, num, gs, low, ord, part10, epsN, cbar0, denMin, epsBar, e0, Ep, K, lv},
  mp = st["map"];
  vl = e56Value[-3 Qv[5]/2 - 2 Qv[6]/3, 4/27, 10];
  num = vl["num"]; gs = vl["gs"]; lv = vl["levels"];
  low = Expand[num[[1]]]; ord = gtmMinOrder[num, gs]; part10 = gtmOrderPart[num, gs, 10];
  Print["  |R_3| <= ", sci[vl["K3"]], " s^", vl["n3"], ";  mu (levels 1..3) exact parts: ", InputForm[Expand[#[[1, 1]]] & /@ lv]];
  Print["  bh (levels 1..3) exact parts: ", InputForm[Expand[#[[2, 1]]] & /@ lv]];
  Print["  al' (levels 1..3) exact parts: ", InputForm[Expand[#[[3, 1]]] & /@ lv]];
  Print["  num: exact part (orders <= 10) = ", InputForm[low], ";  min order of the exact part ", ord, ";  min order of the remainder ", spMin[num[[2]]]];
  chk["B6 E5&E6: the exact part of num is a polynomial in Q1..Q7 only (mu, bh enter after two substitutions only through the remainder)", SubsetQ[QQ, Variables[low]]];
  chk["B6 E5&E6: all terms of num of s-order < 10 = 2 g_b cancel EXACTLY (lambda* = 4/27 and c_b = -3 Q5/2 - 2 Q6/3 are right)", ord >= 10 && spMin[num[[2]]] >= 10];
  chk["B6 E5&E6: the exact order-10 part of num is -3 Q4 Q5/2, the leading remainder of the table", Expand[part10 - (-3 Qv[4] Qv[5]/2)] === 0];
  epsN = gtmBound[num, gs];
  cbar0 = spAt[majPoly[-3 Qv[5]/2 - 2 Qv[6]/3, Qbnd], s0];
  denMin = (1 - mp["udev"][[5]])^2 (1 - cbar0);                                              (* |B1^2 (1 + c)| >= denMin *)
  epsBar = spScale[epsN, 1/denMin]; e0 = rUp[spAt[epsBar, s0]];
  Ep = spScale[epsBar, 1/(1 - e0)]; K = spBound[Ep, 10, s0];
  Print["  |num| <= ", sci[spBound[epsN, 10, s0]], " s^10 (s <= s0);  |B1^2 (1 + c)| >= ", sci[denMin], ";  epsBar(s0) = ", sci[e0], ";  E_b(t0) = ", sci[spAt[Ep, s0]],
   ";  E_b(t) <= ", sci[K], " e^{-5 t} (t >= t0);  first coefficients of E_b: ", Table[{n, sci[Lookup[Ep, n, 0]]}, {n, 10, 16, 2}]];
  Print["    (12 digits) denMin = ", N[denMin, 12], ", epsBar(s0) = ", N[e0, 12], ", E_b(t0) = ", N[spAt[Ep, s0], 12], ", K = ", N[K, 12]];
  chk["B6 E5&E6: epsBar(s0) < 1/2, E_b has non-negative rational coefficients and all exponents >= 10, and E_b(t0) < 10^-3", e0 < 1/2 && spOK[Ep] && spMin[Ep] >= 10 && spAt[Ep, s0] < 10^-3];
  results["E5&E6"] = Join[results["E5&E6"], <|"Ep" -> Ep, "K" -> K, "epsBar0" -> e0, "denMin" -> denMin, "numLow" -> low, "K3" -> vl["K3"], "n3" -> vl["n3"]|>]];

(* ================================================================================================================ *)
section["B7  controls (each must FAIL the corresponding check)"];
Module[{vl, r},
  vl = e45Value[-Qv[4] - Qv[5]/2, -1/4, 6];
  ctrl["B7 E4&E5: c = -Q4 - Q5/2 (wrong Q4 coefficient): terms of order < 6 do not cancel", gtmMinOrder[vl["num"], vl["gs"]] < 6];
  vl = e45Value[-2 Qv[4] - Qv[5], -1/4, 6];
  ctrl["B7 E4&E5: c = -2 Q4 - Q5 (wrong Q5 coefficient): the order-6 part is not -2 Q3 Q4", Expand[gtmOrderPart[vl["num"], vl["gs"], 6] + 2 Qv[3] Qv[4]] =!= 0];
  vl = e45Value[-2 Qv[4] - Qv[5]/2, 1/4, 6];
  ctrl["B7 E4&E5: lambda* = +1/4 (wrong sign): the order-0 term does not cancel", gtmMinOrder[vl["num"], vl["gs"]] < 6];
  r = e45Check[results["E4&E5"]["rad"], results["E4&E5"]["ksp"]/4];
  ctrl["B7 E4&E5: the polydisc with |sigp - 1| <= (Ks/4) s^6 (radius too small) is NOT mapped into itself", ! r["ok"]];
  r = e45Check[ReplacePart[results["E4&E5"]["rad"], 3 -> {results["E4&E5"]["rad"][[3, 1]]/4, results["E4&E5"]["rad"][[3, 2]]}], results["E4&E5"]["ksp"]];
  ctrl["B7 E4&E5: the polydisc with the B3-radius divided by 4 is NOT mapped into itself", ! r["ok"]];
  vl = e56Value[-Qv[5] - 2 Qv[6]/3, 4/27, 10];
  ctrl["B7 E5&E6: c = -Q5 - 2 Q6/3 (wrong Q5 coefficient): terms of order < 10 do not cancel", gtmMinOrder[vl["num"], vl["gs"]] < 10];
  vl = e56Value[-3 Qv[5]/2 - Qv[6]/3, 4/27, 10];
  ctrl["B7 E5&E6: c = -3 Q5/2 - Q6/3 (wrong Q6 coefficient): terms of order < 10 do not cancel", gtmMinOrder[vl["num"], vl["gs"]] < 10];
  vl = e56Value[-3 Qv[5]/2 - 2 Qv[6]/3, -4/27, 10];
  ctrl["B7 E5&E6: lambda* = -4/27 (wrong sign): the order-0 term does not cancel", gtmMinOrder[vl["num"], vl["gs"]] < 10];
  vl = e56Value[-3 Qv[5]/2 - 2 Qv[6]/3, 4/27, 10, "minus"];
  ctrl["B7 E5&E6: the wrong branch b_- in the wall map: the order-0 term does not cancel", gtmMinOrder[vl["num"], vl["gs"]] < 10];
  vl = e56Value[-3 Qv[5]/2 - 2 Qv[6]/3, 4/27, 10, "plus", 1];
  ctrl["B7 E5&E6: with ONE substitution level only, the exact part still contains the polydisc symbols (mu - 1 at order 8): the second level is needed",
   ! SubsetQ[QQ, Variables[Expand[vl["num"][[1]]]]]];
  r = e56Check[results["E5&E6"]["rad"], results["E5&E6"]["kmu"], results["E5&E6"]["kbh"], "minus"];
  ctrl["B7 E5&E6: the wall map with b_- does NOT pass the self-map check of the polydisc around bh = -4/27", ! r["ok"]];
  r = e56Check[results["E5&E6"]["rad"], results["E5&E6"]["kmu"], results["E5&E6"]["kbh"]/4];
  ctrl["B7 E5&E6: the polydisc with |bh + 4/27| <= (Kbh/4) s^6 (radius too small) is NOT mapped into itself", ! r["ok"]];
  r = e56Check[results["E5&E6"]["rad"], results["E5&E6"]["kmu"]/4, results["E5&E6"]["kbh"]];
  ctrl["B7 E5&E6: the polydisc with |mu - 1| <= (Kmu/4) s^8 (radius too small) is NOT mapped into itself", ! r["ok"]]];

(* ================================================================================================================ *)
section["B8  the compact enclosure polynomials, the table and the output files"];
compactE[Ep_, nKeep_] := Module[{rUp, lo, hi, tailN, tailK, comp},
   rUp[x_] := Ceiling[x 10^12]/10^12;
   lo = KeySelect[Ep, # <= nKeep &]; hi = KeySelect[Ep, # > nKeep &];
   tailN = spMin[hi]; tailK = If[Length[hi] == 0, 0, spBound[hi, tailN, s0]];
   comp = Merge[{Map[rUp, lo], If[Length[hi] == 0, <||>, <|tailN -> rUp[tailK]|>]}, Total];
   <|"comp" -> comp, "tailN" -> tailN, "tailK" -> tailK, "lo" -> lo, "hi" -> hi|>];
cornerSpec = <|"E4&E5" -> <|"label" -> "3'", "file" -> "enc-E4E5.m", "gb" -> 3, "cb" -> -2 Qv[4] - Qv[5]/2, "lamstar" -> -1/4, "logLamStarCan" -> -Log[4] + I Pi,
     "level" -> 104, "phaseOverPi" -> -137/24, "Mp" -> Qv[4], "model" -> "A1", "pair" -> "f3 = f4 (the two smallest roots of the quartic), wall of alpha_4", "remLead" -> -2 Qv[3] Qv[4]|>,
   "E5&E6" -> <|"label" -> "2'", "file" -> "enc-E5E6.m", "gb" -> 5, "cb" -> -3 Qv[5]/2 - 2 Qv[6]/3, "lamstar" -> 4/27, "logLamStarCan" -> Log[4/27],
     "level" -> 110, "phaseOverPi" -> -47/8, "Mp" -> Qv[4] Qv[5]^2, "model" -> "A2", "pair" -> "f2 = f3 (the 2nd and 3rd roots in modulus; the A2 triple f2, f3, f4), wall of alpha_5",
     "remLead" -> -3 Qv[4] Qv[5]/2|>|>;
QalongPath = Table[Qv[k] -> Exp[2 Pi I marks[[k]]/48] Exp[-dd[[k]] Global`t], {k, 7}];
Print["  corner  label  g_b  K_b (E_b <= K_b e^{-g_b t}, t >= t0)  E_b(t0)       E_b(6)        E_b(8)        E_b(10)       [compact form]"];
Do[Module[{res = results[cn], sp = cornerSpec[cn], ce, comp, dom, Ecomp, ell1, polyd, encA, Kc, sz},
   ce = compactE[res["Ep"], 2 sp["gb"] + 6]; comp = ce["comp"];
   dom = AllTrue[Keys[ce["lo"]], comp[#] >= ce["lo"][#] &] && (Length[ce["hi"]] == 0 || (comp[ce["tailN"]] >= ce["tailK"] && spMin[ce["hi"]] >= ce["tailN"])) && spMin[comp] >= 2 sp["gb"] && spOK[comp];
   chk["B8 " <> cn <> ": the compact E_b (orders <= 2 g_b + 6 rounded up, the tail bounded by monotonicity by one monomial) dominates the full E_b on (0, s0], with exponents >= 2 g_b", dom];
   Module[{lo1 = First[Keys[ce["lo"]]], compW},
    compW = ReplacePart[comp, Key[lo1] -> Floor[ce["lo"][lo1] 10^12]/10^12 - 10^-12];
    ctrl["B8 " <> cn <> ": the dominance test detects a compact form whose leading coefficient is rounded DOWN", ! AllTrue[Keys[ce["lo"]], compW[#] >= ce["lo"][#] &]]];
   Kc = spBound[comp, 2 sp["gb"], s0];
   Print["  ", StringPadRight[cn, 7], StringPadRight[sp["label"], 6], sp["gb"], "    ", sci[Kc], "                          ", sci[spAt[comp, s0]], "   ", sci[spAt[comp, Exp[-3]]], "   ",
    sci[spAt[comp, Exp[-4]]], "   ", sci[spAt[comp, Exp[-5]]]];
   chk["B8 " <> cn <> ": E_b(t0) < 10^-3 for the compact form, and E_b(t) <= E_b(t0) for t >= t0 (non-negative coefficients)", spAt[comp, s0] < 10^-3 && spOK[comp]];
   Ecomp = spToPoly[comp, Global`s];
   ell1 = sp["level"] Global`t + I sp["phaseOverPi"] Pi + sp["logLamStarCan"] + Log[1 + (sp["cb"] /. QalongPath)];
   polyd = Join[Table[{"v[" <> ToString[baseSyms[[j]], InputForm] <> "] = base - sigma", res["rad"][[j, 1]], res["rad"][[j, 2]]}, {j, 6}],
     If[cn === "E4&E5", {{"sigp - 1", res["ksp"], 6}}, {{"mu - 1", res["kmu"], 8}, {"bh + 4/27", res["kbh"], 6}}]];
   encA = <|"corner" -> cn, "label" -> sp["label"], "t0" -> t0, "s0" -> s0, "Epoly" -> Ecomp, "gb" -> sp["gb"], "cb" -> sp["cb"], "lamstar" -> sp["lamstar"],
     "ell1" -> ell1, "polydisc" -> polyd,
     "scripts" -> {"c1q-lib.wl", "c1q-a.wls (logs/c1q-a.log)", "c1q-b.wls " <> ToString[t0] <> " (logs/c1q-b-t" <> ToString[t0] <> ".log)", "c1q-c.wls (logs/c1q-c.log, numerical sanity only)"},
     "note" -> "agent c1-quart (stage C1, workflow 2, 7 Oct 2026). For every t >= t0 (s = e^{-t/2} <= s0, s0 > e^{-t0/2} certified): the wall map of the corner has a fixed point in the polydisc " <>
       "(radii K s^n, see polydisc: {unknown, K, n}), which gives a root u_b(t) of D(.; t) (X' on the wall " <> sp["pair"] <> "), and rho_b := u_b/(kappa_p lambda*_p (1 + c_b)) satisfies " <>
       "|Log rho_b| <= Epoly(s) (principal Log), i.e. u_b lies in exp(ell1(t) + closed disc(0, Epoly)). kappa_p = e^{<varpi_p, X>}, <varpi_p, X(t)> = level t + i pi phaseOverPi exactly; " <>
       "ell1(t) = level t + i phi + log lambda*_can + Log(1 + c_b(t)) with Q_k = e^{2 pi i marks_k/48} e^{-dd_k t} (QalongPath). Epoly is the compact rounded-up form " <>
       "(dominance of the full exact majorant checked in c1q-b B8); K: Epoly(s) <= K s^(2 g_b) on (0, s0]. Exact rational arithmetic in every proof step; c_b certified by exact cancellation " <>
       "of all orders < 2 g_b and by the exact order-2g_b part (= remLead). The count of all roots, the disjointness of the eight sets and the lifts N_b are not part of this file.",
     "K" -> Kc, "Et0" -> spAt[comp, s0], "level" -> sp["level"], "phaseOverPi" -> sp["phaseOverPi"], "logLamStarCan" -> sp["logLamStarCan"], "Mp" -> sp["Mp"], "model" -> sp["model"],
     "collidingPair" -> sp["pair"], "remLead" -> sp["remLead"], "QalongPath" -> QalongPath, "epsBar0" -> res["epsBar0"], "denMin" -> res["denMin"],
     "rootScales" -> res["roots"], "EpolyFullTerms" -> Length[res["Ep"]], "EpolyFull" -> spToPoly[res["Ep"], Global`s],
     "cbarS0" -> rUp[spAt[majPoly[sp["cb"], Qbnd], s0]], "cbarNote" -> "|c_b(t)| <= cbarS0 for t >= t0 (majorant |Q_k| = s^(2 dd_k) at s0), hence |Log(1 + c_b)| <= cbarS0/(1 - cbarS0)"|>;
   sz = ByteCount[encA];
   Print["    ", cn, ": ByteCount of the record ", sz, ";  full E_b has ", Length[res["Ep"]], " terms (orders ", spMin[res["Ep"]], "..", Max[Keys[res["Ep"]]], ")"];
   If[writeOut, Global`pkgPut[encA, FileNameJoin[{myDir, "data", sp["file"]}]]; Print["    written data/", sp["file"]]];
   results[cn] = Join[res, <|"comp" -> comp, "Kc" -> Kc|>]], {cn, {"E4&E5", "E5&E6"}}];
summaryExit[];
