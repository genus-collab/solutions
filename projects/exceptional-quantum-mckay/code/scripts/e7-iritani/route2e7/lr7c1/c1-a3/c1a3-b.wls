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
(* c1a3-b.wls [T0] -- agent c1-a3, step B: the CERTIFIED enclosure of the critical value of the A3 corner p6 (label 1'), EXACT RATIONAL ARITHMETIC
   ONLY in every proof step.  Default t0 = 5.  s = e^{-t/2}; s0 is a certified rational upper bound of e^{-t0/2}, so t >= t0 <=> s in (0, s0].
   B0  s0.
   B1  the quantitative region of the A3 chart at p6: for (al2, al3, bf) in D6 = {|al2| <= A, |al3| <= B, |bf - 27/256| <= C}:
       J != 0; every root of P lies in 1/4 < |v| < 2; every multiple root v* of P satisfies |v* - 3/4| <= rho, is a double root, and the other
       two roots are simple, distinct, of modulus <= m < 3/4 - rho (so the multiple root is unique and is the top pair, i.e. the collision
       f1 = f2 of the two roots of largest modulus; the lower collisions f2 = f3, f3 = f4 do not occur in D6); hence lamEx = -27/256 in D6 iff P has
       this double root; |iota|, |jota| <= 1/10 (theta_p6 of LR7/a1 (e) is defined with principal logarithms).
   B2  the wall map F (base -> sigma - R(base, M_p nu); v -> 3/4 + (al3 - 2 al2 v)/(4 v^2); nu -> 1/(B1^4 bfv(v))) maps an explicit polydisc
       P(s) (radii K_j s^{n_j}) into itself for EVERY s in (0, s0], and is continuous there; Brouwer gives a fixed point; it lies in D6.
   B3  the value: graded Taylor model of num = (1 + c)(rho - 1) (c1a3-lib numP6, identity checked in c1a3-a A6) exact to s-order 14 = 2 g_p6;
       all terms of order < 14 cancel EXACTLY (this certifies c_p6 = -4 Q6/3); |rho - 1| <= epsBar(s), E(t) := epsBar(s)/(1 - epsBar(s0)).
   B4  the compact E polynomial (dominance proved), the data file data/enc-p6.m (t0 = 5) or data/enc-p6-t<t0>.m.
   B5  controls: a wrong c, a wrong lambda*, polydisc radii too small (v and nu), a region too large. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/c1a3-lib.wl"];
argsB = Rest[$ScriptCommandLine];
t0 = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 5];
Print["c1a3-b.wls   ", DateString[], "   t0 = ", t0];
rnd[x_] := If[IntegerQ[x] || Head[x] === Rational, Ceiling[x 10^8]/10^8, Print["rnd: not a rational: ", Short[x, 2]]; Abort[]];   (* round a rational UP *)

asec["B0  s0"];
s0 = epZero[t0];
Print["  s0 = ", s0, " >= e^{-t0/2} = ", N[Exp[-t0/2], 12], "  (certified: sum_{k<=60} (t0/2)^k/k! > 1/s0, all terms positive)"];
achk["B0: e^{-t0/2} < s0 (exact rational certificate: a partial sum of e^{t0/2} exceeds 1/s0)", Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0];

(* ---------------------------------------------------------------- B1 ---------------------------------------------------------------- *)
asec["B1  the quantitative region D6 of the A3 chart at p6"];
regionData[A_, B_, C_] := Module[{bfMin = 27/256 - C, bfMax = 27/256 + C, rl = 1/4, rh = 2, rho1, vlo, rho, P2dev, pd, qd, Dd, m, iotaB, jotaB, ok},
   rho1 = (B/rl^2 + 2 A/rl)/4;                                     (* |v* - 3/4| <= rho1 from |v*|^2 |4v* - 3| = |al3 - 2 al2 v*| and |v*| > rl *)
   vlo = 3/4 - rho1;
   rho = If[vlo > 0, Min[rho1, (B/vlo^2 + 2 A/vlo)/4], rho1];     (* second pass with |v*| >= 3/4 - rho1 *)
   P2dev = 12 rho + 12 rho^2 + 2 A;                                (* the deviation of the second derivative of P at the double root from 9/4 *)
   pd = 2 rho; qd = (5/2) rho + 3 rho^2 + A;                       (* |p - 1/2|, |q - 3/16| for the quadratic factor v^2 + p v + q *)
   Dd = pd/4 + pd^2/4 + qd;                                        (* |p^2/4 - q + 1/8| *)
   m = Ceiling[100 ((1/2 + pd)/2 + Sqrt[N[1/8 + Dd, 30]])]/100 + 1/100;   (* a float PROPOSES m; it is certified below by squaring *)
   If[bfMin > 0, iotaB = (A^2 + 3 B)/(12 bfMin); jotaB = (8/3) A + (9 A B + 27 B^2 + 2 A^3)/(27 bfMin), iotaB = Infinity; jotaB = Infinity];
   ok = <|
     "J != 0: |J + 27 bf| <= 72 A |bf| + 9 A B + 27 B^2 + 2 A^3 < 27 |bf|" -> (bfMin > 0 && 72 A bfMax + 9 A B + 27 B^2 + 2 A^3 < 27 bfMin),
     "no root of P in |v| <= 1/4: |bf| - r^4 - r^3 - A r^2 - B r > 0 at r = 1/4 (the subtracted terms increase with r)" -> (bfMin - rl^4 - rl^3 - A rl^2 - B rl > 0),
     "no root of P in |v| >= 2: 1 - 1/r - A/r^2 - B/r^3 - |bf|/r^4 > 0 at r = 2 (increasing in r)" -> (1 - 1/rh - A/rh^2 - B/rh^3 - bfMax/rh^4 > 0),
     "multiple root: |v* - 3/4| <= rho with 3/4 - rho > 1/4" -> (3/4 - rho > rl && rho <= rho1),
     "double, not triple: |P''(v*) - 9/4| <= 12 rho + 12 rho^2 + 2A < 9/4" -> (P2dev < 9/4),
     "the other two roots are distinct: |p^2/4 - q + 1/8| <= Dd < 1/8" -> (Dd < 1/8),
     "the other two roots have modulus <= |p|/2 + |p^2/4 - q|^(1/2) <= m (certified by squaring)" -> (m - (1/2 + pd)/2 >= 0 && (m - (1/2 + pd)/2)^2 >= 1/8 + Dd),
     "top pair: m < 3/4 - rho <= |v*|" -> (m < 3/4 - rho),
     "|iota| <= (A^2 + 3B)/(12 |bf|) <= 1/10 and |jota| <= (8/3) A + (9AB + 27B^2 + 2A^3)/(27 |bf|) <= 1/10" -> (iotaB <= 1/10 && jotaB <= 1/10)|>;
   <|"A" -> A, "B" -> B, "C" -> C, "rho" -> rho, "m" -> m, "iota" -> iotaB, "jota" -> jotaB, "ok" -> ok|>];
{regA, regB, regC} = {1/100, 1/100, 1/20};
reg = regionData[regA, regB, regC];
Print["  D6: |al2| <= ", regA, ", |al3| <= ", regB, ", |bf - 27/256| <= ", regC, ";  rho = ", sci[reg["rho"]], ", m = ", reg["m"], ", |iota| <= ", sci[reg["iota"]], ", |jota| <= ", sci[reg["jota"]]];
KeyValueMap[achk["B1 (D6): " <> #1, #2] &, reg["ok"]];
Module[{bad = regionData[regA, regB, 27/256 - 1/1000]},
  actrl["B1: the region with C = 27/256 - 1/1000 (bf down to 1/1000, towards the lower collisions at bf -> 0) is NOT certified (root localisation fails)",
   ! TrueQ[bad["ok"]["no root of P in |v| <= 1/4: |bf| - r^4 - r^3 - A r^2 - B r > 0 at r = 1/4 (the subtracted terms increase with r)"]]]];

(* ---------------------------------------------------------------- B2 ---------------------------------------------------------------- *)
asec["B2  the wall map: self-map of a polydisc for every s in (0, s0]"];
sdev = Table[majPoly[sig[[baseIdx[[j]]]] - 1, Qbnd], {j, 6}];     (* |sigma_j - 1| (j over the base: S1, S2, S4, S5, S6, S7) *)
sdev3 = majPoly[sig[[3]] - 1, Qbnd];
Print["  |sigma - 1| leading orders (A1, A2, B3, B2, B1, G): ", epMin /@ sdev, ";  at s0: ", sci /@ (epAt[#, s0] & /@ sdev)];
achk["B2: the majorants of sigma_j - 1 are s-polys with non-negative rational coefficients", AllTrue[Append[sdev, sdev3], epCheck]];
udevOf[rad_] := Table[epAt[sdev[[j]], s0] + rad[[j, 1]] s0^rad[[j, 2]], {j, 6}];      (* |base_j - 1| <= udev_j, constants valid for all s <= s0 *)
Rmaj[i_, udev_, KU_] := majPoly[Rpoly[[i]], Join[Table[{baseSyms[[j]], 1 + udev[[j]], 0}, {j, 6}], {{Uu, KU, 40}}, Qbnd]];
(* index map: base j = 1..6 <-> (A1, A2, B3, B2, B1, G); B3 = 3, B2 = 4, B1 = 5 *)
mapsP6[rad_, Kv_, Knu_] := Module[{udev, KU, M, vmax, vmin, Kal2, Kal3, Mv, u1, B14, bfdev, bfMaxC, bfMinC, denNu, Mnu},
   udev = udevOf[rad];
   KU = 256/27 + Knu s0^8;                                         (* |Uu| = |1/w3| = |M_p| |nu| <= KU s^40 *)
   M = Table[Rmaj[baseIdx[[j]], udev, KU], {j, 6}];                (* |F_base_j - sigma_j| = |R_j| <= M_j(s) *)
   vmax = 3/4 + Kv s0^8; vmin = 3/4 - Kv s0^8;
   Kal2 = (1 + udev[[4]])/(1 - udev[[5]])^2;                      (* |al2| = |Q6 B2/B1^2| <= Kal2 s^8 *)
   Kal3 = (1 + udev[[3]])/(1 - udev[[5]])^3;                      (* |al3| = |Q6^2 Q5 B3/B1^3| <= Kal3 s^22 *)
   Mv = <|8 -> 2 vmax Kal2/(4 vmin^2), 22 -> Kal3/(4 vmin^2)|>;   (* |F_v - 3/4| <= (|al3| + 2 |al2| |v|)/(4 |v|^2) *)
   u1 = epAdd[sdev[[5]], <|rad[[5, 2]] -> rad[[5, 1]]|>];          (* |B1 - 1| <= u1(s) *)
   B14 = epAdd[epScale[u1, 4], epScale[epMul[u1, u1], 6], epScale[epMul[epMul[u1, u1], u1], 4], epMul[epMul[u1, u1], epMul[u1, u1]]];   (* |B1^4 - 1| <= (1+u1)^4 - 1 *)
   bfdev = <|16 -> Kv^2 (vmax^2 + vmax/2 + 3/16), 8 -> Kal2 vmax^2, 22 -> Kal3 vmax|>;   (* |bfv(v) - 27/256| <= |dv|^2 |v^2 + v/2 + 3/16| + |al2| |v|^2 + |al3| |v| *)
   bfMaxC = 27/256 + epAt[bfdev, s0]; bfMinC = 27/256 - epAt[bfdev, s0];
   denNu = (1 - epAt[u1, s0])^4 bfMinC;                            (* |B1^4 bfv(v)| >= denNu *)
   Mnu = epScale[epAdd[epScale[B14, bfMaxC], bfdev], (256/27)/denNu];   (* |F_nu - 256/27| = (256/27) |B1^4 bfv - 27/256|/|B1^4 bfv| *)
   <|"udev" -> udev, "KU" -> KU, "M" -> M, "Mv" -> Mv, "Mnu" -> Mnu, "vmax" -> vmax, "vmin" -> vmin, "Kal2" -> Kal2, "Kal3" -> Kal3, "u1" -> u1,
     "bfdev" -> bfdev, "bfMinC" -> bfMinC, "bfMaxC" -> bfMaxC, "denNu" -> denNu|>];
(* the radii are PROPOSED by iterating the majorant maps (factor 2 of slack, rounded up); they are VERIFIED by verifyP6 below.
   Pass 0 fixes the orders n_j of the base radii (with order-0 provisional radii the nu-majorant has order 0, so it is not used there). *)
selfMapP6[] := Module[{rad = ConstantArray[{1/100, 0}, 6], Kv = 1, Knu = 1000, mp, it},
   mp = mapsP6[rad, Kv, Knu];
   rad = Table[{rnd[2 epBound[mp["M"][[j]], epMin[mp["M"][[j]]], s0]], epMin[mp["M"][[j]]]}, {j, 6}];
   Do[mp = mapsP6[rad, Kv, Knu];
    If[! (epMin[mp["Mv"]] >= 8 && epMin[mp["Mnu"]] >= 8), Print["selfMapP6: a v- or nu-majorant has order < 8 at iteration ", it]; Abort[]];
    rad = Table[{rnd[2 epBound[mp["M"][[j]], epMin[mp["M"][[j]]], s0]], epMin[mp["M"][[j]]]}, {j, 6}];
    Kv = rnd[2 epBound[mp["Mv"], 8, s0]]; Knu = rnd[2 epBound[mp["Mnu"], 8, s0]], {it, 4}];
   {rad, Kv, Knu}];
verifyP6[rad_, Kv_, Knu_] := Module[{mp = mapsP6[rad, Kv, Knu], oks},
   oks = <|
     "base: epMin[M_j] >= n_j and M_j(s) <= K_j s^n_j for all s <= s0, j = 1..6" ->
       AllTrue[Table[epMin[mp["M"][[j]]] >= rad[[j, 2]] && epBound[mp["M"][[j]], rad[[j, 2]], s0] <= rad[[j, 1]], {j, 6}], TrueQ],
     "v: |F_v - 3/4| <= Kv s^8 for all s <= s0" -> (epMin[mp["Mv"]] >= 8 && epBound[mp["Mv"], 8, s0] <= Kv),
     "nu: |F_nu - 256/27| <= Knu s^8 for all s <= s0" -> (epMin[mp["Mnu"]] >= 8 && epBound[mp["Mnu"], 8, s0] <= Knu),
     "domain: |B1 - 1| < 1/10 (B1 != 0: al2, al3 and F_nu divide by powers of B1; the other base variables enter only polynomially)" -> (mp["udev"][[5]] < 1/10),
     "domain: |v - 3/4| <= Kv s0^8 < 1/4 (v != 0)" -> (Kv s0^8 < 1/4),
     "domain: |nu - 256/27| <= Knu s0^8 < 256/27 (nu != 0, w3 = 1/(M_p nu) defined)" -> (Knu s0^8 < 256/27),
     "domain: |bfv(v)| >= 27/256 - bfdev(s0) > 0 and |B1^4 bfv(v)| >= denNu > 0 (F_nu finite)" -> (mp["bfMinC"] > 0 && 1 - epAt[mp["u1"], s0] > 0 && mp["denNu"] > 0)|>;
   <|"mp" -> mp, "ok" -> oks|>];
{rad, Kv, Knu} = selfMapP6[];
ver = verifyP6[rad, Kv, Knu];
mp = ver["mp"];
Print["  radii of base - sigma {K_j, n_j} (A1, A2, B3, B2, B1, G): ", rad];
Print["  |v - 3/4| <= ", Kv, " s^8;  |nu - 256/27| <= ", Knu, " s^8;  |1/w3| <= ", sci[mp["KU"]], " s^40;  |al2| <= ", sci[mp["Kal2"]], " s^8;  |al3| <= ", sci[mp["Kal3"]], " s^22"];
Print["  udev at s0: ", sci /@ mp["udev"], ";  |bfv - 27/256| <= ", sci[epAt[mp["bfdev"], s0]], " at s0"];
KeyValueMap[achk["B2 (self-map): " <> #1, #2] &, ver["ok"]];
achk["B2: F is continuous on the polydisc (its components are polynomials and quotients by v^2, B1^2, B1^3, B1^4 bfv(v), all bounded away from 0 there); with the self-map, Brouwer's theorem gives a fixed point for every s in (0, s0]",
  AllTrue[Values[ver["ok"]], TrueQ]];
achk["B2: the fixed point lies in D6: |al2| <= Kal2 s0^8 <= A, |al3| <= Kal3 s0^22 <= B, |bf - 27/256| <= bfdev(s0) <= C (bf = bfv(v) at a fixed point)",
  mp["Kal2"] s0^8 <= regA && mp["Kal3"] s0^22 <= regB && epAt[mp["bfdev"], s0] <= regC];
achk["B2: at the fixed point the double root v satisfies |v - 3/4| <= Kv s^8 <= rho of D6 (by the region lemma B1 it is the top double root)", Kv s0^8 <= reg["rho"]];

asec["B2b  contraction of the wall map on the polydisc (uniqueness of the fixed point, continuity in t; NOT needed for Brouwer)"];
(* weighted max norm ||x|| = max_i |x_i|/r_i(s), r_i = K_i s^n_i, x = (base 1..6, v, nu).  L_i(s) := sum_k sup_P |dF_i/dx_k| r_k(s)/r_i(s), an s-poly;
   if every exponent of every L_i is >= 0 then L_i(s) <= L_i(s0), and max_i L_i(s0) < 1 makes F a contraction of P(s) for every s in (0, s0]
   (P(s) convex, F holomorphic: |F_i(x) - F_i(y)| <= sum_k sup |dF_i/dx_k| |x_k - y_k|). *)
lipP6[rad_, Kv_, Knu_, mp_] := Module[{udev = mp["udev"], KU = mp["KU"], bnds, u5, vmax = mp["vmax"], vmin = mp["vmin"], Kal2 = mp["Kal2"], Kal3 = mp["Kal3"],
    dmat, rr, L, denNu = mp["denNu"], bfMaxC = mp["bfMaxC"], Pp, XB1},
   u5 = mp["udev"][[5]];
   bnds = Join[Table[{baseSyms[[j]], 1 + udev[[j]], 0}, {j, 6}], {{Uu, KU, 40}}, Qbnd];
   rr = Join[rad, {{Kv, 8}, {Knu, 8}}];
   dmat = ConstantArray[<||>, {8, 8}];
   Do[dmat[[j, l]] = majPoly[D[Rpoly[[baseIdx[[j]]]], baseSyms[[l]]], bnds], {j, 6}, {l, 6}];         (* d(sigma_j - R_j)/d base_l *)
   Do[dmat[[j, 8]] = epMul[<|40 -> 1|>, majPoly[D[Rpoly[[baseIdx[[j]]]], Uu], bnds]], {j, 6}];      (* d/dnu = M_p d/dUu, |M_p| = s^40 *)
   (* F_v = 3/4 + al3/(4 v^2) - al2/(2 v), al2 = Q6 B2/B1^2, al3 = Q6^2 Q5 B3/B1^3 *)
   dmat[[7, 5]] = <|22 -> 3 Kal3/((1 - u5) 4 vmin^2), 8 -> 2 Kal2/((1 - u5) 2 vmin)|>;
   dmat[[7, 4]] = <|8 -> 1/((1 - u5)^2 2 vmin)|>;
   dmat[[7, 3]] = <|22 -> 1/((1 - u5)^3 4 vmin^2)|>;
   dmat[[7, 7]] = <|22 -> Kal3/(2 vmin^3), 8 -> Kal2/(2 vmin^2)|>;
   (* F_nu = 1/X, X = B1^4 bfv(v), |X| >= denNu: dX/dv = -B1^4 P'(v), dX/dB1 = 4 B1^3 bfv + B1^3 (2 al2 v^2 - 3 al3 v), dX/dB2 = -B1^2 Q6 v^2, dX/dB3 = B1 Q6^2 Q5 v *)
   Pp = <|8 -> 4 vmax^2 Kv + 2 Kal2 vmax, 22 -> Kal3|>;             (* |P'(v)| <= 4 |v|^2 |dv| + 2 |al2| |v| + |al3| *)
   dmat[[8, 7]] = epScale[Pp, (1 + u5)^4/denNu^2];
   XB1 = <|0 -> 4 (1 + u5)^3 bfMaxC, 8 -> (1 + u5)^3 2 Kal2 vmax^2, 22 -> (1 + u5)^3 3 Kal3 vmax|>;
   dmat[[8, 5]] = epScale[XB1, 1/denNu^2];
   dmat[[8, 4]] = <|8 -> (1 + u5)^2 vmax^2/denNu^2|>;
   dmat[[8, 3]] = <|22 -> (1 + u5) vmax/denNu^2|>;
   L = Table[Fold[epAdd, <||>, Table[If[Length[dmat[[i, k]]] == 0, <||>, epMul[dmat[[i, k]], <|rr[[k, 2]] - rr[[i, 2]] -> rr[[k, 1]]/rr[[i, 1]]|>]], {k, 8}]], {i, 8}];
   <|"L" -> L, "minOrd" -> Min[epMin /@ L], "Lip" -> If[Min[epMin /@ L] >= 0, Max[Table[epBound[L[[i]], 0, s0], {i, 8}]], $Failed]|>];
lip = lipP6[rad, Kv, Knu, mp];
Print["  weighted Lipschitz bound of F on P(s): min exponent ", lip["minOrd"], ", max_i L_i(s0) = ", If[lip["Lip"] === $Failed, "n/a", sci[lip["Lip"]]],
  ";  rows at s0: ", If[lip["Lip"] === $Failed, "n/a", sci /@ Table[epBound[lip["L"][[i]], 0, s0], {i, 8}]]];
achk["B2b: every L_i(s) is an s-poly with all exponents >= 0 and max_i L_i(s0) < 1: F is a contraction of P(s) for every s in (0, s0]; so the fixed point x*(t) is UNIQUE in P(s(t)), and (I - DF invertible) by the implicit function theorem and uniqueness it depends continuously (analytically) on t >= t0",
  lip["Lip"] =!= $Failed && lip["Lip"] < 1 && AllTrue[lip["L"], epCheck]];

(* ---------------------------------------------------------------- B3 ---------------------------------------------------------------- *)
asec["B3  the value: graded Taylor model of (1 + c)(rho - 1) to s-order 14 = 2 g_p6"];
R3maj = Rmaj[3, mp["udev"], mp["KU"]];
T3maj = epMul[<|40 -> 1|>, epAdd[<|0 -> 1|>, sdev3, R3maj]];      (* |T3| = |M_p| |sigma_3 - R_3| <= s^40 (1 + |sigma_3 - 1| + |R_3|) *)
KT3 = epBound[T3maj, 40, s0];
Print["  |T3| = |M_p (sigma_3 - R_3)| <= ", sci[KT3], " s^40;  |R_3| <= ", sci[epBound[R3maj, epMin[R3maj], s0]], " s^", epMin[R3maj]];
nmax = 2 gP6;
gs = Join[Qbnd, Table[{vv[j], rad[[j, 1]], rad[[j, 2]]}, {j, 6}], {{dvS, Kv, 8}, {T3S, KT3, 40}}];
achk["B3: every graded symbol has a non-negative rational bound K and an integer order n (|symbol| <= K s^n on (0, s0])",
  AllTrue[gs, (Element[#[[2]], Rationals] && #[[2]] >= 0 && IntegerQ[#[[3]]] && #[[3]] >= 0) &]];
g[e_] := gtm[e, gs, nmax];
(* GTM evaluation of a polynomial in (B1, B2, B3, dv, T3, Q) with B1 = sigma_6 + vv[5], B2 = sigma_5 + vv[4], B3 = sigma_4 + vv[3]: monomial by monomial *)
gtmOfNum[num_] := Module[{vars = {bS[1], bS[2], bS[3], dv, T3}, cr, atoms, powT, res = {0, <||>}},
   atoms = {g[sig[[6]] + vv[5]], g[sig[[5]] + vv[4]], g[sig[[4]] + vv[3]], g[dvS], g[T3S]};
   powT[k_, 0] := {1, <||>}; powT[k_, e_] := powT[k, e] = gtmPow[atoms[[k]], e, gs, nmax];
   If[! PolynomialQ[num, Join[vars, QA]], Print["gtmOfNum: not a polynomial"]; Abort[]];
   cr = CoefficientRules[num, vars];
   Do[Module[{ex = term[[1]], co = term[[2]], f},
      f = g[co];                                                 (* the coefficient: a polynomial in Q with rational coefficients *)
      Do[If[ex[[k]] > 0, f = gtmMul[f, powT[k, ex[[k]]], gs, nmax]], {k, 5}];
      res = gtmAdd[res, f]], {term, cr}];
   res];
num0 = numP6[lamStarP6, cP6];
N0 = gtmOfNum[num0];
epN = gtmBound[N0, gs];
Print["  exact part of (1 + c)(rho - 1) up to s-order 14: ", InputForm[N0[[1]]], ";  remainder min order ", epMin[N0[[2]]]];
achk["B3: all terms of (1 + c)(rho - 1) of s-order < 14 cancel EXACTLY (the first correction c_p6 = -4 Q6/3 is right)", epMin[epN] >= 14];
achk["B3: the exact order-14 part is -(4/3) Q5 Q6 (= LR7/a1 remainderLeading of p6)", Expand[N0[[1]] + (4/3) Qv[5] Qv[6]] === 0];
achk["B3: the bound of (1 + c)(rho - 1) is an s-poly with non-negative rational coefficients", epCheck[epN]];
denL = 1 - (4/3) s0^8;                                            (* |1 + c| = |1 - (4/3) Q6| >= 1 - (4/3) s^8 >= denL *)
epsBar = epScale[epN, 1/denL];
e0 = epAt[epsBar, s0];
achk["B3: epsBar(s0) < 1/2 (so |rho - 1| <= epsBar(s) <= epsBar(s0) < 1/2 and |Log rho| <= |rho - 1|/(1 - |rho - 1|) <= epsBar(s)/(1 - epsBar(s0)))", e0 < 1/2];
Efull = epScale[epsBar, 1/(1 - e0)];
Kstar = epBound[Efull, 14, s0];
Print["  |rho - 1| <= epsBar(s) = ", sci[epBound[epsBar, 14, s0]], " s^14 (bound valid on (0, s0]);  E(t) <= ", sci[Kstar], " e^{-7 t} (t >= ", t0, ");  E(t0) = ", sci[epAt[Efull, s0]],
  ";  s^14-coefficient of E: ", sci[Efull[14]]];
achk["B3: E(s) = epsBar(s)/(1 - epsBar(s0)) has non-negative rational coefficients and all exponents >= 14 = 2 g_p6", epCheck[Efull] && epMin[Efull] >= 14];

(* ---------------------------------------------------------------- B4 ---------------------------------------------------------------- *)
asec["B4  the compact E polynomial and the data file"];
restE = KeyDrop[Efull, 14];
c14 = rnd[Efull[14]]; c16 = rnd[epBound[restE, 16, s0]];
Ecomp = <|14 -> c14, 16 -> c16|>;
achk["B4: dominance on (0, s0]: E(s) = E_14 s^14 + rest(s) <= c14 s^14 + c16 s^16, since E_14 <= c14, every exponent of rest is >= 16 and rest(s) <= rest(s0)/s0^16 s^16 <= c16 s^16",
  Efull[14] <= c14 && epMin[restE] >= 16 && epBound[restE, 16, s0] <= c16];
EcompT0 = epAt[Ecomp, s0];
Print["  E_1'(t) <= ", c14, " s^14 + ", c16, " s^16  (s = e^{-t/2}, t >= ", t0, ");  E_1'(t0) <= ", sci[EcompT0]];
achk["B4: E_1'(t0) < 10^-3 (the E6 criterion; in particular E <= E(t0) < 1/2 < pi for t >= t0)", EcompT0 < 10^-3];
Epoly = c14 Global`s^14 + c16 Global`s^16;
EpolyFull = Total[KeyValueMap[#2 Global`s^#1 &, Efull]];
encOut = <|"corner" -> "p6", "label" -> "1'", "t0" -> t0, "s0" -> s0,
   "Epoly" -> Epoly, "EpolyFullFile" -> If[t0 === 5, "data/enc-p6-fullmajorant.m", "not written for t0 != 5"], "E0" -> EcompT0, "E0approx" -> sci[EcompT0], "Estar" -> rnd[epBound[Ecomp, 14, s0]],
   "EstarMeaning" -> "E(t) <= Estar e^{-7 t} for t >= t0", "lipschitzF" -> sci[lip["Lip"]], "uniqueFixedPoint" -> True,
   "gb" -> gP6, "cb" -> cP6, "cbAlongPath" -> -(4/3) Exp[I Pi/24] Global`s^8, "lamstar" -> lamStarP6, "logLamStarCan" -> Log[27/256] + I Pi,
   "level" -> levelP6, "phase" -> phaseP6, "kappaLog" -> Function[{Global`t}, 122 Global`t - 6 Pi I],
   "ell1" -> Function[{Global`t}, 122 Global`t - 6 Pi I + Log[27/256] + I Pi + Log[1 - (4/3) Exp[I Pi/24] Exp[-4 Global`t]]],
   "polydisc" -> <|"unknowns" -> "x = (A1, A2, B3, B2, B1, G; v; nu) = (a1, a2, b3, b2, b1, g; the double root of P; (1/w3)/M_p)",
     "centre" -> "(sigma_1, sigma_2, sigma_4, sigma_5, sigma_6, sigma_7; 3/4; 256/27), sigma_i = S_i(Q, 1)",
     "baseRadii" -> rad, "vRadius" -> {Kv, 8}, "nuRadius" -> {Knu, 8}, "meaning" -> "{K, n}: |x_j - centre_j| <= K s^n for every s in (0, s0]"|>,
   "region" -> <|"A" -> regA, "B" -> regB, "C" -> regC, "rho" -> reg["rho"], "m" -> reg["m"],
     "meaning" -> "D6 = {|al2| <= A, |al3| <= B, |bf - 27/256| <= C}: J != 0; every multiple root of P = v^4 - v^3 + al2 v^2 - al3 v + bf is the double root v* with |v* - 3/4| <= rho, the other roots simple of modulus <= m < 3/4 - rho; lamEx = -27/256 in D6 iff P has this double root"|>,
   "Q" -> "Q_k = e^{2 pi i marks_k/48} s^{2 dd_k}, marks = (2,3,4,3,2,1,2), dd = (1,1,1,2,3,4,5); Q6 = e^{i pi/24} s^8",
   "scripts" -> {"c1a3-lib.wl", "c1a3-a.wls (exact identities)", "c1a3-b.wls " <> ToString[t0] <> " (certified, exact rational)", "c1a3-c.wls (numerical sanity, not a proof)", "c1a3-d.wls (the quantitative Moebius chart (d5), certified)", "c1a3-e.wls 5 (the chart along the fibre near lambda*, certified)"},
   "note" -> "agent c1-a3 (stage C1, 7 Oct 2026): certified enclosure of the critical value u_1'(t) of the A3 corner p6 for t >= t0: for every t >= t0 the closed set exp(ell1(t) + closed disc(0, E(t))) contains a root of D(.; t) (the Lambda-value of a fixed point of the p6 wall map, a point of the fibre on the alpha_6 wall with the collision f1 = f2 of the two largest roots of the A3 arm), and |Log rho| <= E(t), rho = u/(kappa_p lambda* (1 + c)). E(t) = Epoly with s = e^{-t/2}; the exact majorant it dominates on (0, s0] is in EpolyFullFile. The wall map is a contraction of the polydisc (Lipschitz lipschitzF), so the fixed point is unique there and u_1'(t) := its Lambda-value is continuous (analytic) in t >= t0. In D6 every multiple root of the A3 arm is the top double root (no lower collision). Re(ell1_1' - ell1_b) >= 54 for every other label b and t >= t0 (c1a3-b B6). The count of all roots, simple roots and the lift integer N_1' (Steps 5-7, C2) are not part of this corner file."|>;
outFile = c1Dir <> "/data/" <> If[t0 === 5, "enc-p6.m", "enc-p6-info-t" <> ToString[t0] <> ".m"];
Global`pkgPut[encOut, outFile];
If[t0 =!= 5, Print["  (information run, t0 != 5: the file above is for comparison only)"]];
If[t0 === 5, Global`pkgPut[<|"note" -> "agent c1-a3: the exact majorant E(s) = epsBar(s)/(1 - epsBar(s0)) of |Log rho| for p6 (an s-poly n -> K: E(s) = sum K s^n on (0, s0]); the compact Epoly of the enc file dominates it (c1a3-b.wls B4).", "t0" -> t0, "s0" -> s0, "Efull" -> Efull|>,
  c1Dir <> "/data/enc-p6-fullmajorant.m"]];
Print["  written ", outFile, "  (", Global`pkgFileByteCount[outFile], " bytes)"];
achk["B4: the data file reads back identically", Global`pkgGet[outFile] === encOut];

(* ---------------------------------------------------------------- B5 ---------------------------------------------------------------- *)
asec["B6  the p6 part of Step 5: D_1'(t) is far from the other seven sets in Re log Lambda (conditional on their E_b)"];
(* Re ell1_1'(t) - Re ell1_b(t) = (122 - L_b) t + log|lambda*_1'| - log|lambda*_b| + Re Log(1 + c_1') - Re Log(1 + c_b), for the corner data of
   LR7/a1 e7-corners.m (levels, lambda*, c).  |log|lambda*||: log(256/27) < 3 (e^3 > 256/27), log 4 < 2 and log(27/4) < 2 (e^2 > 7, partial sums),
   |log|1 -+ r|^2| <= 2 s/(1 - s) at C; |Re Log(1 + c)| <= cbar/(1 - cbar), cbar >= |c_b| for all b on (0, s0].  The bound increases with t (122 - L_b >= 12). *)
Module[{corn = Global`pkgGet[lr7Dir <> "/a1/e7-corners.m"]["corners"], others, cbar, lstarLog, sep, expPS},
  expPS[k_] := Sum[k^j/j!, {j, 0, 30}];                        (* e^k > partial sum (k > 0, all terms positive) *)
  achk["B6: e^3 > 256/27, e^2 > 27/4 > 4 (partial sums of the exponential series)", expPS[3] > 256/27 && expPS[2] > 27/4 && 27/4 > 4];
  achk["B6: the corner table (files rule): p6 has level 122, lambda* = -27/256, c = -4 Q6/3, g = 7, label 1'",
   corn["p6"]["level"] == 122 && corn["p6"]["lamStar"] === -27/256 && Expand[corn["p6"]["c"] - cP6] === 0 && corn["p6"]["g"] == 7 && corn["p6"]["label"] === "1'"];
  others = DeleteCases[Keys[corn], "p6"];
  cbar = Max[Table[epAt[majPoly[corn[b]["c"] /. Global`r -> rS, Append[Qbnd, {rS, 1, 1}]], s0], {b, Keys[corn]}]];      (* |r| = s *)
  lstarLog[b_] := Switch[corn[b]["model"], "C", 2 s0/(1 - s0), "A1", 2, "A2", 2, "A3", 3];
  sep = Table[b -> (122 - corn[b]["level"]) t0 - lstarLog["p6"] - lstarLog[b] - 2 cbar/(1 - cbar), {b, others}];
  Print["  cbar = ", sci[cbar], ";  lower bounds of Re(ell1_1' - ell1_b) for t >= t0: ", Map[#[[1]] -> N[#[[2]], 5] &, sep]];
  achk["B6: all levels of the other corners are <= 110 (so 122 - L_b >= 12 > 0)", AllTrue[others, corn[#]["level"] <= 110 &]];
  achk["B6: for every other label b and every t >= t0, Re(ell1_1'(t) - ell1_b(t)) >= " <> ToString[Floor[Min[sep[[All, 2]]]]] <> "; hence D_1'(t) and D_b(t) are disjoint whenever E_1'(t) + E_b(t) is smaller (e.g. E_b(t0) <= 1)",
   Min[sep[[All, 2]]] > 2]];

asec["B5  controls"];
Module[{Nw = gtmOfNum[numP6[lamStarP6, -Qv[6]]]},
  actrl["B5: the wrong first correction c = -Q6: the terms of order < 14 do NOT cancel (order " <> ToString[epMin[gtmBound[Nw, gs]]] <> ")", epMin[gtmBound[Nw, gs]] < 14]];
Module[{Nw = gtmOfNum[numP6[lamStarP6, -(4/3) Qv[6] + Qv[5] Qv[6]]]},
  actrl["B5: c = -4 Q6/3 + Q5 Q6 (wrong at order 14 only): the exact order-14 part is NOT -(4/3) Q5 Q6", Expand[Nw[[1]] + (4/3) Qv[5] Qv[6]] =!= 0]];
Module[{Nw = gtmOfNum[numP6[-1/4, cP6]]},
  actrl["B5: the wrong lambda* = -1/4: the terms of order < 14 do NOT cancel (order " <> ToString[epMin[gtmBound[Nw, gs]]] <> ")", epMin[gtmBound[Nw, gs]] < 14]];
Module[{v1 = verifyP6[rad, epBound[mp["Mv"], 8, s0]/2, Knu]},
  actrl["B5: the v-radius halved below the bound of F_v (Kv -> bound/2): the self-map inequality for v FAILS", ! TrueQ[v1["ok"]["v: |F_v - 3/4| <= Kv s^8 for all s <= s0"]]]];
Module[{v1 = verifyP6[rad, Kv, epBound[mp["Mnu"], 8, s0]/2]},
  actrl["B5: the nu-radius halved below the bound of F_nu: the self-map inequality for nu FAILS", ! TrueQ[v1["ok"]["nu: |F_nu - 256/27| <= Knu s^8 for all s <= s0"]]]];
Module[{radW = ReplacePart[rad, 2 -> {rad[[2, 1]], rad[[2, 2]] + 2}], v1},
  v1 = verifyP6[radW, Kv, Knu];
  actrl["B5: a base radius with too high an order (A2: s^(n+2)): the base self-map inequality FAILS", ! TrueQ[v1["ok"]["base: epMin[M_j] >= n_j and M_j(s) <= K_j s^n_j for all s <= s0, j = 1..6"]]]];

aSummaryExit[];
