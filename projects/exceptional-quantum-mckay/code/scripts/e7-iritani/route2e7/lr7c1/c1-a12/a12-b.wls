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
(* a12-b.wls [T0] [nowrite] -- agent c1-a12 (E7 stage C1): the CERTIFIED enclosures at the corners E2&E1 (label 3), p1 (label 2), p7 (label 2'').
   Exact rational arithmetic only (the E7 analogue of asym-b.wls, Steps 3 and 4 of the proof of lem:E6Iencl).  Default T0 = 5.
   For each corner b and EVERY s = e^{-t/2} in (0, s0], s0 a certified rational upper bound of e^{-T0/2}:
   STEP 3 (existence).  Unknowns v = u - sigma (u = (a1, a2, b3, b2, b1, g), sigma = (sigma_1, sigma_2, sigma_4, sigma_5, sigma_6, sigma_7)).
     Wall map F_b(v) = -R(sigma + v, 1/w3) (R = (R_1, R_2, R_4, R_5, R_6, R_7)), with the corner wall 1/w3 = Ww_b(u):
       E2&E1: 1/w3 = 4 Q2 a1/(a2^2 h(al)),  al = Q1 a2/a1^2, h(al) = 4 b_-(al)/al^2       (double root e2 = e3 of the cubic arm)
       p1   : 1/w3 = Q1^2 Q2/(a1^3 b_+(al)), b_+(al) = -4/27 + 2al/3 - al^2 h(al)/4      (double root e1 = e2)
       p7   : 1/w3 = 4 Q7/g^2                                                         (double root g1 = g2 of the quadratic arm)
     The polydisc P_b(s) = {|v_j| <= K_j s^n_j} is mapped into itself (majorants, monotonicity on (0, s0]); F_b is continuous on it.
     Brouwer => a fixed point => a point X' of the fibre over Lambda = e^{<omega_3, X>} lambda_C, lambda_C = sigma_3 - w3 - R_3, on a reflection
     wall (LR7/a1 (b), (c)) => Lambda is a root of D(.; t).
   STEP 4 (value).  rho_b := u_b/(kappa_p lambda*_p (1 + c_p)) = M_p lambda_C/(lambda*_p (1 + c_p)); exact identities (a12-a.wls A3)
       E2&E1: (rho - 1) a1^3 (1 + c) = a1^2 a2^2 h(al) - a1^3 (4 Q2 sigma_3 - 4 Q2 R_3 + 1 + c)
       p1   : (rho - 1) a1 (1 + c) = (27/4) a1 Q1^2 Q2 sigma_3 + a1^4 - (9/2) Q1 a2 a1^2 + (27/16) Q1^2 a2^2 h(al) - (27/4) a1 Q1^2 Q2 R_3 - a1 (1 + c)
       p7   : (rho - 1)(1 - 2 Q7) = g^2 - 4 Q7 sigma_3 + 4 Q7 R_3 - (1 - 2 Q7)
     Graded Taylor models of num, exact to order 2 g_b + 2 (option "extra" -> 2); all terms of order < 2 g_b (4, 4, 12) cancel EXACTLY (this
     certifies c_b; controls); the order-2 g_b part is a polynomial in Q only, and along the path its modulus is bounded by a certified rational
     (option "phase"); majorants for the rest: |rho - 1| <= epsBar(s), epsBar(s0) < 1/2, |Log rho| <= E_b(s) := epsBar(s)/(1 - epsBar(s0)).
   Output (unless "nowrite"): data/enc-E2E1.m, data/enc-p1.m, data/enc-p7.m.
   History: run1 (logs/a12-b-t5-run1.log) hit the 540 s limit: the remainder majorants carried s-exponents up to ~400 (the E7 orbit sums) and
   exact rationals with thousands of digits; the GTM layer now tidies them (cap and round UP, a12-lib.wl), which only enlarges the bounds.
   run2 (logs/a12-b-t5-run2.log, the E6 settings: fac 2, no extra orders, triangle inequality) passed 36/36 with 10/10 controls; the final
   settings keep two more orders exact and bound the leading coefficient along the path (exploration: exp1.wls, logs/exp1.log). *)
$HistoryLength = 0;
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Global`pkgGet[FileNameJoin[{myDir, "a12-lib.wl"}]];
argsB = Rest[$ScriptCommandLine];
t0 = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 5];
doWrite = ! MemberQ[argsB, "nowrite"];
optsFinal = {"fac" -> 2, "extra" -> 2, "phase" -> True};
myCorners = {"E2&E1", "p1", "p7"};
Print["a12-b.wls   ", DateString[], "   t0 = ", t0, "   write = ", doWrite, "   options ", optsFinal];

section["B0  s0, pi, cos(pi d/24)"];
s0 = sZero[t0];
Print["  s0 = ", s0, " = ", N[s0, 12], " >= e^{-t0/2} = ", N[Exp[-t0/2], 12], "  (certified: sum_{k<=60} (t0/2)^k/k! > 1/s0, all terms positive)"];
chk["B0: e^{-t0/2} < s0 (exact rational certificate: a partial sum of e^{t0/2} exceeds 1/s0)", Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0];
ctrl["B0: the candidate s0 - 2/10^6 (< e^{-t0/2}) fails the same certificate", ! (Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/(s0 - 2/10^6))];
(* Machin: (5 + i)^4 (239 - i) = 114244 (1 + i), so 4 arctan(1/5) - arctan(1/239) = pi/4 + 2 pi k; since 0 < arctan(1/239) < arctan(1/5) < 1/5,
   the left side lies in (0, 4/5) inside (-3 pi/4 + .., 5 pi/4), hence k = 0 *)
chk["B0: Machin's identity pi/4 = 4 arctan(1/5) - arctan(1/239): (5 + i)^4 (239 - i) = 114244 (1 + i) exactly", Expand[(5 + I)^4 (239 - I)] === 114244 (1 + I)];
chk["B0: certified pi enclosure piLo < piHi (alternating partial sums), width < 10^-25, and piHi 23/24 < piLo (so pi d/24 in (0, pi) for 0 < d < 24)",
  piLo < piHi && piHi - piLo < 10^-25 && piHi 23/24 < piLo && piLo > 3 && piHi < 22/7];
chk["B0: numerical sanity: N[Pi] lies in [piLo, piHi] (not part of the proof)", piLo <= N[Pi, 50] <= piHi];
(* cosEncl[d] encloses cos(2 pi d/48) = cos(pi d/24).  run3 called cosEncl[2 d] here (an enclosure of cos(pi d/12)) and compared it with
   cos(pi d/24): a bug of this sanity test only (phaseAbsBound uses cosEncl[k - k'] for cos(2 pi (k - k')/48), as defined); fixed in run4. *)
Module[{encs = Table[cosEncl[d], {d, 1, 23}]},
  chk["B0: cos(pi d/24), d = 1..23: rational enclosures lo <= hi with hi - lo < 10^-20", AllTrue[encs, #[[1]] <= #[[2]] && #[[2]] - #[[1]] < 10^-20 &]];
  chk["B0: numerical sanity: N[cos(pi d/24)] lies in each enclosure (not part of the proof)", AllTrue[Range[23], encs[[#, 1]] <= N[Cos[Pi #/24], 50] <= encs[[#, 2]] &]]];
ctrl["B0: the enclosure test is not vacuous: with the evaluation points swapped (lower sum at piLo, upper sum at piHi; cos decreases) lo <= hi fails for d = 1",
  Module[{d = 1}, ! (cosPS[piLo d/24, 21] <= cosPS[piHi d/24, 20])]];

Global`pkgGet[FileNameJoin[{myDir, "a12-corner.wl"}]];
Print["  |sigma - 1| (a1, a2, b3, b2, b1, g): leading orders ", epMin /@ sdev, ";  at s0: ", sci /@ (epAt[#, s0] & /@ sdev)];
chk["B0: every ep-poly |sigma_i - 1| has non-negative rational coefficients and integer exponents", AllTrue[sdev, epCheck]];

results = <||>;
section["B1  E2&E1 (label 3): A1 corner on the cubic arm {2,1}, 2 g_b = 4"];
results["E2&E1"] = corner["E2&E1", Sequence @@ optsFinal];
section["B2  p1 (label 2): A2 corner on the cubic arm, 2 g_b = 4"];
results["p1"] = corner["p1", Sequence @@ optsFinal];
section["B3  p7 (label 2''): A1 corner on the quadratic arm {7}, 2 g_b = 12"];
results["p7"] = corner["p7", Sequence @@ optsFinal];

section["B4  controls (each must FAIL the certified check it targets)"];
wrongC = <|"E2&E1" -> -Qv[1]/2 - Qv[2], "p1" -> -Qv[1], "p7" -> -Qv[7]|>;
Do[Module[{rw = Quiet[corner[cor, "c" -> wrongC[cor], "reg" -> False, Sequence @@ optsFinal]]},
   ctrl["B4 " <> cor <> ": with the wrong first correction c = " <> ToString[InputForm[wrongC[cor]]] <> " the terms below order 2 g_b do NOT cancel", rw["ok"] === False && rw["cancel"] === False]],
  {cor, myCorners}];
Do[Module[{rr = results[cor]["rad"], sm},
   sm = selfMap[cor, Map[{#[[1]]/4, #[[2]]} &, rr]];
   ctrl["B4 " <> cor <> ": the polydisc with all radii divided by 4 is NOT mapped into itself (the self-map check is not vacuous)", sm =!= $Failed && ! sm["ok"]]],
  {cor, myCorners}];
Module[{rw = Quiet[corner["E2&E1", "lamW" -> 1/4, "reg" -> False, Sequence @@ optsFinal]]},
  ctrl["B4 E2&E1: with lambda* = +1/4 (wrong sign) the low-order terms do not cancel", rw["ok"] === False && rw["cancel"] === False]];
Module[{rw = Quiet[corner["p7", "lamW" -> -27/256, "reg" -> False, Sequence @@ optsFinal]]},
  ctrl["B4 p7: with the A3 value lambda* = -27/256 the low-order terms do not cancel", rw["ok"] === False && rw["cancel"] === False]];
Module[{rw = Quiet[corner["p1", "branchW" -> True, "reg" -> False, Sequence @@ optsFinal]]},
  ctrl["B4 p1: with the wrong branch (b_- in place of b_+) the low-order terms do not cancel", rw["ok"] === False && rw["cancel"] === False]];
Do[Module[{pb = results[cor]["phase"], zD},
   zD = Floor[pb["zNum"] (1 - 10^-6) 10^10]/10^10;
   ctrl["B4 " <> cor <> ": the leading-coefficient certificate rejects a value 10^-6 below |z| (zD^2 >= U fails)", ! (zD^2 >= pb["U"])]],
  {cor, myCorners}];

section["B5  the enclosure table and the comparison with the E6 settings"];
cmpE6 = Association[Table[cor -> Quiet[corner[cor, "reg" -> False]], {cor, myCorners}]];
Print[""];
Print["  corner  label  2g_b   E_b(t) <= K e^{-g_b t} (t >= ", t0, ")   E_b(t0)      E_b(6)       E_b(10)      E_b(20)     | E6 settings: K, E_b(t0)"];
Do[Module[{rs = results[cor], e6 = cmpE6[cor]},
   Print["  ", StringPadRight[cor, 6], "  ", StringPadRight[rs["label"], 4], "   ", StringPadRight[ToString[rs["target"]], 4], "  K = ", StringPadRight[sci[rs["K"]], 26],
    sci[epAt[rs["Epoly"], s0]], "   ", If[t0 <= 6, sci[epAt[rs["Epoly"], 1/E^3]], "-"], "   ", sci[epAt[rs["Epoly"], 1/E^5]], "   ", sci[epAt[rs["Epoly"], 1/E^10]],
    "   | ", If[TrueQ[e6["ok"]], sci[e6["K"]] <> ", " <> sci[epAt[e6["Epoly"], s0]], "failed"]]], {cor, myCorners}];
chk["B5: every corner has a certified enclosure at t0 = " <> ToString[t0], AllTrue[myCorners, TrueQ[results[#]["ok"]] &]];
chk["B5: the final enclosures are at least as small as with the E6 settings (fac 2, no extra orders, triangle inequality), which also pass",
  AllTrue[myCorners, TrueQ[cmpE6[#]["ok"]] && results[#]["K"] <= cmpE6[#]["K"] &]];

(* ---------------- output ---------------- *)
If[doWrite && AllTrue[myCorners, TrueQ[results[#]["ok"]] &],
  section["B6  data files"];
  Module[{fileOf = <|"E2&E1" -> "enc-E2E1.m", "p1" -> "enc-p1.m", "p7" -> "enc-p7.m"|>, capOrd},
   Do[Module[{rs = results[cor], row = cornerRow[cor], Ecap, Ecap0, Epol, cT, ell1, out},
      capOrd = rs["target"] + 8;
      Ecap0 = epCap[rs["Epoly"], capOrd, s0];
      Ecap = epRoundUp[Ecap0, 12];                                     (* still an upper bound on (0, s0]; coefficients rounded UP *)
      Epol = epToPoly[Ecap, Global`s];
      chk["B6 " <> cor <> ": the stored E_b (capped at s^" <> ToString[capOrd] <> ", coefficients rounded up) dominates the computed one on (0, s0], has exponents >= 2 g_b, and E_b(s0) < 10^-3",
       AllTrue[Keys[Ecap0], Ecap[#] >= Ecap0[#] &] && epMin[Ecap] >= rs["target"] && epCheck[Ecap] && epAt[Ecap, s0] < 10^-3];
      cT = row["c"] /. Qv[kk_] :> Exp[2 Pi I marksE[[kk]]/48] Exp[-ddE[[kk]] Global`t];
      ell1 = Function @@ {Global`t, row["level"] Global`t + I Pi row["phaseOverPi"] + row["logLamStarCan"] + Log[1 + cT]};
      out = <|"corner" -> cor, "label" -> rs["label"], "model" -> row["model"], "arm" -> row["arm"], "t0" -> t0, "s0" -> s0,
        "s0certificate" -> "Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0 (exact; all terms positive), hence e^{-t0/2} < s0",
        "Epoly" -> Epol,
        "EpolyNote" -> "E_b(t) = Epoly with s = e^{-t/2}; non-negative rational coefficients, exponents >= 2 g_b; a bound for |theta_b(t)| = |Log rho_b(t)| valid for 0 < s <= s0 (t >= t0) along X(t) = xi + t d; capped at s^" <> ToString[capOrd] <> " and rounded up from the computed polynomial",
        "EbAtT0" -> epAt[Ecap, s0], "EbAtT0Upper" -> rndUp[epAt[Ecap, s0], 6], "K" -> rndUp[epBound[Ecap, rs["target"], s0], 8],
        "KNote" -> "E_b(t) <= K e^{-g_b t} for t >= t0",
        "gb" -> row["g"], "cb" -> row["c"], "lamstar" -> row["lamStar"], "logLamStarCan" -> row["logLamStarCan"], "level" -> row["level"],
        "phaseOverPi" -> row["phaseOverPi"], "Mp" -> Times @@ (QQ^row["varpiMinusOmega3"]),
        "ell1" -> ell1, "ell1Note" -> "ell1_b(t) = L_p t + i phi_p + log lambda*_can + Log(1 + c_p(t)), Q_k = e^{2 pi i marks_k/48} e^{-dd_k t}, principal Log; exp(ell1_b) = kappa_p lambda*_p (1 + c_p)",
        "polydisc" -> <|"unknowns" -> {"a1 - sigma_1", "a2 - sigma_2", "b3 - sigma_4", "b2 - sigma_5", "b1 - sigma_6", "g - sigma_7"},
          "radii" -> rs["rad"], "meaning" -> "|u_j - sigma_{i_j}| <= K_j s^n_j for all s in (0, s0] ({K_j, n_j})",
          "wall" -> Switch[cor, "E2&E1", "1/w3 = 4 Q2 a1/(a2^2 h(al)), al = Q1 a2/a1^2", "p1", "1/w3 = Q1^2 Q2/(a1^3 b_+(al))", "p7", "1/w3 = 4 Q7/g^2"],
          "wallBound" -> KeyMap[ToString, rs["wall"]], "udev" -> rs["udev"], "R3bound" -> rs["R3"], "selfMapMargins" -> rs["selfMapMargins"]|>,
        "rhoBound" -> <|"epsBarAtS0" -> rs["epsBar0"], "den0" -> rs["den0"], "numLeading" -> rs["lowT"], "leadingModulusBound" -> rs["phase"]["zU"],
          "leadingModulusNumeric" -> rs["phase"]["zNum"], "leadingTriangleBound" -> rs["phase"]["triangle"]|>,
        "method" -> "a12-b.wls options " <> ToString[optsFinal] <> " (fac: radius safety factor; extra: exact orders beyond 2 g_b; phase: certified modulus of the order-2 g_b coefficient along the path)",
        "scripts" -> {"a12-lib.wl", "a12-corner.wl", "a12-a.wls", "a12-b.wls " <> ToString[t0], "a12-c.wls (numerical sanity only)"},
        "note" -> "agent c1-a12 (E7 stage C1, 7 Oct 2026). For every t >= t0 the closed set D_b(t) = exp(ell1_b(t) + closed disc(0, E_b(t))) contains a root of D(.; t): the critical value u_b(t) = kappa_p lambda*_p (1 + c_p) rho_b obtained from a fixed point of the wall map in the polydisc (Brouwer), with |Log rho_b| <= E_b(t). Steps 2-4 of lem:E6Iencl for this corner; Steps 1, 5, 6 (exact reduction, all roots, continuity and lifts) and the link (C2) are not in this file."|>;
      Global`pkgPut[out, FileNameJoin[{myDir, "data", fileOf[cor]}]];
      Print["  wrote data/", fileOf[cor], ":  E_b = ", InputForm[Epol], ";  E_b(t0) <= ", sci[epAt[Ecap, s0]]]], {cor, myCorners}]]];

summaryExit[];
