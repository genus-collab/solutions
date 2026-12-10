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
(* d3q-b.wls -- agent d3-quart: the CERTIFIED local bounds at the quartic-arm corners E4&E5 (level 104, A1, chart (d3)) and E5&E6
   (level 110, A2, chart (d4)) for all t >= tD = 8.  EXACT RATIONAL ARITHMETIC ONLY (the evaluator supB of d3q-lib.wl; floating point
   only in printing).  Majorants: d3q-maj.wl (derivations in REPORT.txt section 3); exact identities behind them: d3q-a.wls.

   For a certified fixed range R = [lo, hi] of the offset off = log|lambda|/t (lambda = Lambda/kappa_p) the WIDENED range
   R~ = [lo - 1/16, hi + 1/16] is covered by pieces (width 1/64 within 1/4 of its ends, 1/8 in between); on every piece, for all t >= 8,
   all the conditions below hold (box argument, d3q-maj.wl header).  Since 1/(2t) <= 1/16, a disc of radius 1/2 in log lambda about a
   point with offset in R lies in R~ (Cauchy margin).  On R~ x [8, oo):
     - the base/node map is a self-map and a contraction of D (unique (B, w3), analytic in lambda), and the chart map likewise;
     - every log argument of the theta formula is < 1, the tier thresholds hold, and |theta_p| <= Theta_p(y, delta);
     - the t-independent bound thetaBound := max over the pieces of sup Theta_p;
     - E5&E6: |L_i| = |Log(1 + c'/(s' u_i))| <= PhiBar <= phiBound for the three model roots u_i (every branch);
     - root scales: E4&E5 |v1| > 2|v2| > 4 max(|v3|, |v4|) (the A1 pair is the pair of the two smallest roots, f3 and f4);
       E5&E6 |vB| > 2 max |triple| (the A2 triple is the three smallest roots f2, f3, f4).
   Tiers: S (E6 thresholds: q, |z - 1|, |x|, w1, 3|al'| <= 1/8, xPhi <= 1/2, Theta <= 1/3) and X (wider: 1/2, 3|al'| <= 3/4, Theta finite).
   Threshold ends (t-dependent levels): pieces {off <= s0, delta^a/y <= K e^{1/2}} below and {off >= s1, delta^a y <= K e^{r}} above,
   with s0, s1 the widened Tier-X ends; then the Cauchy bounds of radius r hold on {delta^a/y <= K}, resp. {delta^a y <= K}.
   Controls: every certified end moved outward (1/8 for fixed ends, K enlarged for threshold ends) makes a condition fail; the evaluator
   rejects a bound without its decay factor; majorants with their own-rate terms dropped are refuted by the certified C1 enclosure at the
   critical point; the Tier-S Theta test is not vacuous.
   Argument: "write" (default) writes data/local-E4E5.m and data/local-E5E6.m; "nowrite" does not. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-lib.wl"}]];
Global`pkgGet[FileNameJoin[{myDir, "d3q-maj.wl"}]];
writeOut = ! (Length[$ScriptCommandLine] >= 2 && $ScriptCommandLine[[2]] === "nowrite");
Print["d3q-b.wls  ", DateString[], "   write = ", writeOut];
wid = 1/16;
c1Dir = projDir <> "/work/route2e7/lr7c1/c1-quart/data";

(* ---------------- the certified ranges (from d3q-search.wls, logs/d3q-search-e45.log and logs/d3q-search-e56-run3.log) ---------------- *)
rng = <|"E45S" -> {-107/64, 171/64}, "E45X" -> {-59/32, 91/32}, "E56S" -> {-187/32, 113/32}, "E56X" -> {-375/64, 237/64}|>;

section["B0  constants and the exact helpers"];
chk["B0: exponential enclosures: expLo(u) <= expUp(u), relative width <= 1e-20, at u = -64, -9/2, -1/4, 1/2, 4, 33/2",
  AllTrue[{-64, -9/2, -1/4, 1/2, 4, 33/2}, (expLo[#] <= expUp[#] && (expUp[#] - expLo[#]) <= 10^-20 expUp[#]) &]];
ctrl["B0: 1830/10^5 >= e^{-4} is refuted by the enclosure (1830/10^5 < expLo[-4])", 1830/10^5 < expLo[-4]];
chk["B0: integer square and cube roots exact on test values (isqrtN, icbrtN), and sqrtUp/sqrtLo/cbrtUp bracket 2, 3, 1/7",
  AllTrue[{0, 1, 2, 15, 16, 17, 10^60 + 12345, 2^201 - 1}, Module[{x = isqrtN[#]}, x^2 <= # < (x + 1)^2] &] &&
   AllTrue[{1, 7, 8, 9, 26, 27, 28, 10^60 + 12345, 3^120 - 1}, Module[{x = icbrtN[#]}, x^3 <= # < (x + 1)^3] &] &&
   AllTrue[{2, 3, 1/7}, (sqrtLo[#]^2 <= # <= sqrtUp[#]^2 && # <= cbrtUp[#]^3) &]];
chk["B0: -log(1 - v) upper bound nlog1mUp(v) >= -log(1 - v), and within 1e-20 of it at v = 1/8, 1/2, 9/10 (series with explicit tail)",
  AllTrue[{1/8, 1/2, 9/10}, (nlog1mUp[#] >= -Log[1 - N[#, 60]] && nlog1mUp[#] - (-Log[1 - N[#, 60]]) < 10^-20) &]];
chk["B0: the Cauchy margin: for t >= 8 a disc of radius 1/2 in log lambda changes the offset by at most 1/(2t) <= 1/16", 1/(2*8) <= wid];
chk["B0: the evaluator on a known case: sup over off in [-1, 1], t >= 8 of delta^3 y + delta^2/y is e^{-16} + e^{-8} (to the outward rounding)",
  Module[{v = supB[dl^3 yy + dl^2 yy^-1, regOff[-1, 1]]}, v >= expLo[-16] + expLo[-8] && v <= (expUp[-16] + expUp[-8]) (1 + 10^-20)]];
ctrl["B0: the evaluator rejects a monomial that increases with t on the region (y alone on offsets [0, 1])", supT[yy, regOff[0, 1]] === $Failed];

(* the regions of a fixed range and of its moved ends *)
regsOf[{lo_, hi_}] := regOff @@@ piecesOf[lo - wid, hi + wid, 1/8, 1/64, 1/4];
extUp[{lo_, hi_}] := regOff @@@ piecesOf[hi + wid, hi + wid + 1/8, 1/64, 1/64, 1/4];
extDn[{lo_, hi_}] := regOff @@@ piecesOf[lo - wid - 1/8, lo - wid, 1/64, 1/64, 1/4];
certFixed[name_, conds_, r_] := Module[{regs = regsOf[r], res, up, dn},
   res = evalRegions[conds, regs];
   Print["  ", name, ": certified range [", r[[1]], ", ", r[[2]], "] = [", N[r[[1]], 6], ", ", N[r[[2]], 6], "], widened [", r[[1]] - wid, ", ", r[[2]] + wid, "], ",
    Length[regs], " pieces; maxima over the pieces:"];
   printRegionRes[res];
   up = evalRegions[conds, extUp[r]]; dn = evalRegions[conds, extDn[r]];
   <|"ok" -> AllTrue[res[[All, 4]], TrueQ], "res" -> res, "regs" -> regs, "thetaBound" -> Last[res][[2]],
     "profile" -> Table[{rg["lo"][[2]], rg["hi"][[2]], supT[Last[conds][[2]], rg]}, {rg, regs}],
     "upFails" -> ! AllTrue[up[[All, 4]], TrueQ], "upWhy" -> Select[up, ! TrueQ[#[[4]]] &][[All, 1]],
     "dnFails" -> ! AllTrue[dn[[All, 4]], TrueQ], "dnWhy" -> Select[dn, ! TrueQ[#[[4]]] &][[All, 1]]|>];
certThr[name_, conds_, reg_] := Module[{res = evalConds[conds, reg]},
   Print["  ", name, ":"]; printRegionRes[Append[#, {}] & /@ res];
   <|"ok" -> condsOK[res], "res" -> res, "thetaBound" -> Last[res][[2]], "why" -> failing[res]|>];
auxMax[aux_, regs_] := Association[KeyValueMap[#1 -> supMaxRegions[#2, regs] &, aux]];

(* =========================================== E4&E5 =========================================== *)
ex45S = e45Exprs[1/100, 1/8]; ex45X = e45Exprs[1/100, 1/2];
cond45S = e45Conds[ex45S, 1/8, 1/3]; cond45X = e45Conds[ex45X, 1/2, 100];
section["B1  E4&E5 (label 3', A1, chart (d3)), Tier S"];
c45S = certFixed["E4&E5 S", cond45S, rng["E45S"]];
chk["B1 E4&E5 S: on every piece of the widened range, for all t >= 8: base/node self-map and contraction, (ph, z) self-map and contraction, q <= 1/8, |z - 1| <= 1/8, root scales, and Theta <= 1/3",
  c45S["ok"]];
chk["B1 E4&E5: Theta_E45 is non-decreasing in delta at fixed y (every monomial has a non-negative delta-exponent)", dlExpsOK[ex45S["Theta"]] && dlExpsOK[ex45X["Theta"]]];
ctrl["B1 E4&E5 S: the upper end moved up by 1/8 makes a condition fail (" <> ToString[c45S["upWhy"]] <> ")", c45S["upFails"]];
ctrl["B1 E4&E5 S: the lower end moved down by 1/8 makes a condition fail (" <> ToString[c45S["dnWhy"]] <> ")", c45S["dnFails"]];
ctrl["B1 E4&E5 S: the Theta <= 1/3 test is not vacuous (the certified maximum exceeds 1/12)", c45S["thetaBound"] > 1/12];
ctrl["B1 E4&E5: the bound of |bt k5| without its factor delta^3 (y (1 + q)) is rejected by the evaluator on the range (not a bound uniform in t)",
  supT[yy (1 + ex45S["q"]), regOff[rng["E45S"][[1]] - wid, rng["E45S"][[2]] + wid]] === $Failed];

section["B2  E4&E5, Tier X"];
c45X = certFixed["E4&E5 X", cond45X, rng["E45X"]];
chk["B2 E4&E5 X: on every piece of the widened range, for all t >= 8, all conditions hold (q, |z - 1| <= 1/2), with a finite t-independent Theta bound", c45X["ok"]];
ctrl["B2 E4&E5 X: the upper end moved up by 1/8 makes a condition fail (" <> ToString[c45X["upWhy"]] <> ")", c45X["upFails"]];
ctrl["B2 E4&E5 X: the lower end moved down by 1/8 makes a condition fail (" <> ToString[c45X["dnWhy"]] <> ")", c45X["dnFails"]];

section["B3  E4&E5, threshold ends beyond Tier X (Cauchy factor e^{1/2})"];
thr45 = <||>;
Module[{s0 = rng["E45X"][[1]] - wid, s1 = rng["E45X"][[2]] + wid, condLo = e45Conds[ex45X, 9/10, 100], condHi = e45Conds[ex45X, 1/2, 100]},
  Do[Module[{c = certThr["lower end {off <= " <> ToString[s0, InputForm] <> ", delta^2/y <= " <> ToString[K, InputForm] <> " e^{1/2}}", condLo, regThrLo[2, rUp[K expUp[1/2]], s0]]},
     chk["B3 E4&E5: on {off <= " <> ToString[s0, InputForm] <> ", delta^2/y <= " <> ToString[K, InputForm] <> " e^{1/2}} (i.e. |lambda_C| >= " <> ToString[1/K, InputForm] <> " e^{-1/2}), t >= 8, all conditions hold (q <= 9/10)", c["ok"]];
     thr45["lo" <> ToString[K, InputForm]] = <|"K" -> K, "side" -> "lower", "region" -> "off <= " <> ToString[s0, InputForm] <> " and delta^2/|lambda| <= K e^(1/2)", "cauchyRadius" -> 1/2,
       "cauchyValidOn" -> "delta^2/|lambda| <= K (i.e. |lambda_C| >= 1/K), offsets >= lower Tier-X end region", "thetaBound" -> c["thetaBound"],
       "validity" -> ({#[[1]], #[[2]], #[[3]]} & /@ c["res"])|>], {K, {1/8, 1/4, 1/3}}];
  Module[{c = certThr["moved: lower end with K = 2/5", condLo, regThrLo[2, rUp[(2/5) expUp[1/2]], s0]]},
   ctrl["B3 E4&E5: the lower threshold end moved to K = 2/5 makes a condition fail (" <> ToString[c["why"]] <> ")", ! c["ok"]]];
  Do[Module[{c = certThr["upper end {off >= " <> ToString[s1, InputForm] <> ", delta^3 y <= " <> ToString[K, InputForm] <> " e^{1/2}}", condHi, regThrHi[s1, 3, rUp[K expUp[1/2]]]]},
     chk["B3 E4&E5: on {off >= " <> ToString[s1, InputForm] <> ", delta^3 y <= " <> ToString[K, InputForm] <> " e^{1/2}}, t >= 8, all conditions hold (|z - 1| <= 1/2)", c["ok"]];
     thr45["hi" <> ToString[K, InputForm]] = <|"K" -> K, "side" -> "upper", "region" -> "off >= " <> ToString[s1, InputForm] <> " and delta^3 |lambda| <= K e^(1/2)", "cauchyRadius" -> 1/2,
       "cauchyValidOn" -> "delta^3 |lambda| <= K", "thetaBound" -> c["thetaBound"], "validity" -> ({#[[1]], #[[2]], #[[3]]} & /@ c["res"])|>], {K, {1/8, 1/4}}];
  Module[{c = certThr["moved: upper end with K = 1/3", condHi, regThrHi[s1, 3, rUp[(1/3) expUp[1/2]]]]},
   ctrl["B3 E4&E5: the upper threshold end moved to K = 1/3 makes a condition fail (" <> ToString[c["why"]] <> ")", ! c["ok"]]]];

(* =========================================== E5&E6 =========================================== *)
ex56 = e56Exprs[1/100];
cond56S = e56Conds[ex56, 1/8, 1/8, 1/8, 1/3]; cond56X = e56Conds[ex56, 1/2, 1/2, 3/4, 100];
section["B4  E5&E6 (label 2', A2, chart (d4)), Tier S"];
c56S = certFixed["E5&E6 S", cond56S, rng["E56S"]];
chk["B4 E5&E6 S: on every piece of the widened range, for all t >= 8: base/node, mu self-map and contraction, 3|al'|, w1, q, |x| <= 1/8, xPhi <= 1/2, root scales, Theta <= 1/3",
  c56S["ok"]];
chk["B4 E5&E6: Theta_E56 and PhiBar are non-decreasing in delta at fixed y", dlExpsOK[ex56["Theta"]] && dlExpsOK[ex56["PhiBar"]]];
phiS = supMaxRegions[ex56["PhiBar"], c56S["regs"]];
Print["  PhiBar on the widened Tier-S range <= ", sci[phiS]];
chk["B4 E5&E6 S: PhiBar (bound of every |L_i|) has a finite t-independent bound on the widened range (<= nlog1m(1/2) < 0.7)", phiS =!= $Failed && phiS < 7/10];
ctrl["B4 E5&E6 S: the upper end moved up by 1/8 makes a condition fail (" <> ToString[c56S["upWhy"]] <> ")", c56S["upFails"]];
ctrl["B4 E5&E6 S: the lower end moved down by 1/8 makes a condition fail (" <> ToString[c56S["dnWhy"]] <> ")", c56S["dnFails"]];
ctrl["B4 E5&E6: the bound of |al2 bh| without its factor delta^4 is rejected by the evaluator on the range",
  supT[yy (1 + ex56["q"]), regOff[rng["E56S"][[1]] - wid, rng["E56S"][[2]] + wid]] === $Failed];

section["B5  E5&E6, Tier X"];
c56X = certFixed["E5&E6 X", cond56X, rng["E56X"]];
chk["B5 E5&E6 X: on every piece of the widened range, for all t >= 8, all conditions hold (q, |x|, w1 <= 1/2, 3|al'| <= 3/4, xPhi <= 1/2), finite Theta bound", c56X["ok"]];
phiX = supMaxRegions[ex56["PhiBar"], c56X["regs"]];
Print["  PhiBar on the widened Tier-X range <= ", sci[phiX]];
ctrl["B5 E5&E6 X: the upper end moved up by 1/8 makes a condition fail (" <> ToString[c56X["upWhy"]] <> ")", c56X["upFails"]];
ctrl["B5 E5&E6 X: the lower end moved down by 1/8 makes a condition fail (" <> ToString[c56X["dnWhy"]] <> ")", c56X["dnFails"]];

section["B6  E5&E6, threshold ends beyond Tier X: upper (towards p6) with Cauchy radius r = 1/2 or 1/4, lower (towards E4&E5)"];
thr56 = <||>;
Module[{s0 = rng["E56X"][[1]] - wid, s1 = rng["E56X"][[2]] + wid, condHi = e56Conds[ex56, 1/2, 1, 1, 10^6], condLo = e56Conds[ex56, 1/2, 1/2, 3/4, 100]},
  Do[Module[{K = kr[[1]], r = kr[[2]], c, phib, reg},
     reg = regThrHi[s1, 4, rUp[K expUp[r]]];
     c = certThr["upper end {off >= " <> ToString[s1, InputForm] <> ", delta^4 y <= " <> ToString[K, InputForm] <> " e^{" <> ToString[r, InputForm] <> "}}", condHi, reg];
     phib = supT[ex56["PhiBar"], reg];
     chk["B6 E5&E6: on {off >= " <> ToString[s1, InputForm] <> ", delta^4 y <= " <> ToString[K, InputForm] <> " e^" <> ToString[r, InputForm] <> "}, t >= 8, all conditions hold (3|al'| < 1, w1 < 1, |x| <= 1/2, xPhi <= 1/2); Theta <= " <> sci[c["thetaBound"]],
      c["ok"] && phib =!= $Failed];
     thr56["hi" <> ToString[K, InputForm] <> "r" <> ToString[r, InputForm]] = <|"K" -> K, "side" -> "upper", "region" -> "off >= " <> ToString[s1, InputForm] <> " and delta^4 |lambda| <= K e^r",
       "cauchyRadius" -> r, "cauchyValidOn" -> "delta^4 |lambda| <= K (= delta^-8 |lambda_p6| <= K)", "thetaBound" -> c["thetaBound"], "phiBound" -> phib,
       "validity" -> ({#[[1]], #[[2]], #[[3]]} & /@ c["res"])|>], {kr, {{1/10, 1/2}, {1/8, 1/2}, {1/6, 1/2}, {1/5, 1/2}, {1/5, 1/4}, {1/4, 1/4}}}];
  Module[{c = certThr["moved: upper end with K = 21/100, r = 1/2", condHi, regThrHi[s1, 4, rUp[(21/100) expUp[1/2]]]]},
   ctrl["B6 E5&E6: the upper threshold end moved to K = 21/100 (r = 1/2) makes a condition fail (" <> ToString[c["why"]] <> ")", ! c["ok"]]];
  Module[{c = certThr["moved: upper end with K = 7/25, r = 1/4", condHi, regThrHi[s1, 4, rUp[(7/25) expUp[1/4]]]]},
   ctrl["B6 E5&E6: the upper threshold end moved to K = 7/25 (r = 1/4) makes a condition fail (" <> ToString[c["why"]] <> ")", ! c["ok"]]];
  Do[Module[{c = certThr["lower end {off <= " <> ToString[s0, InputForm] <> ", delta^6/y <= " <> ToString[K, InputForm] <> " e^{1/2}}", condLo, regThrLo[6, rUp[K expUp[1/2]], s0]], phib},
     phib = supT[ex56["PhiBar"], regThrLo[6, rUp[K expUp[1/2]], s0]];
     chk["B6 E5&E6: on {off <= " <> ToString[s0, InputForm] <> ", delta^6/y <= " <> ToString[K, InputForm] <> " e^{1/2}} (i.e. |lambda_{E4&E5}| >= " <> ToString[1/K, InputForm] <> " e^{-1/2}), t >= 8, all conditions hold", c["ok"]];
     thr56["lo" <> ToString[K, InputForm]] = <|"K" -> K, "side" -> "lower", "region" -> "off <= " <> ToString[s0, InputForm] <> " and delta^6/|lambda| <= K e^(1/2)", "cauchyRadius" -> 1/2,
       "cauchyValidOn" -> "delta^6/|lambda| <= K (= 1/|lambda_{E4&E5}| <= K)", "thetaBound" -> c["thetaBound"], "phiBound" -> phib,
       "validity" -> ({#[[1]], #[[2]], #[[3]]} & /@ c["res"])|>], {K, {1/4, 1/3}}];
  Module[{c = certThr["moved: lower end with K = 1/2", condLo, regThrLo[6, rUp[(1/2) expUp[1/2]], s0]]},
   ctrl["B6 E5&E6: the lower threshold end moved to K = 1/2 makes a condition fail (" <> ToString[c["why"]] <> ")", ! c["ok"]]]];

section["B7  majorants with their own-rate terms dropped are refuted by the certified C1 enclosures at the critical points (t = 8)"];
(* At the critical point of the corner (the unique root u_b of D(.; 8) in D_b(8), LR7C1 c1-quart), the chart's fixed point is the C1 one
   (same polydiscs), lamEx = lambda*, and e^{-theta_crit} = (1 + c_b) rho_b with |Log rho_b| <= E_b(8) <= Epoly(1832/10^5); so
   |theta_crit| >= |Log(1 + c_b)| - E_b(8) >= |c| - |c|^2/(2 (1 - |c|)) - E_b(8) with |c| bounded below/above by the triangle inequality
   (|Q_k| = delta^dd_k).  The offset of y_crit = |lambda*| |1 + c| |rho| at t = 8 lies in the piece P printed below (checked exactly).
   A majorant M' that is a valid bound would satisfy M'(y_crit, delta(8)) >= |theta_crit|; we show sup_P M' < lower bound. *)
Module[{d45 = Global`pkgGet[c1Dir <> "/enc-E4E5.m"], d56 = Global`pkgGet[c1Dir <> "/enc-E5E6.m"], sB = 1832/10^5, dLo = expLo[-8], dHi = expUp[-8]},
  Print["  C1 records: enc-E4E5.m sha256 ", IntegerString[Global`pkgFileHash[c1Dir <> "/enc-E4E5.m", "SHA256"], 16, 64], ", enc-E5E6.m sha256 ", IntegerString[Global`pkgFileHash[c1Dir <> "/enc-E5E6.m", "SHA256"], 16, 64]];
  chk["B7: 1832/10^5 >= e^{-4} (so E_b(8) <= Epoly(1832/10^5), Epoly increasing in s)", sB >= expUp[-4]];
  Module[{E = rUp[d45["Epoly"] /. s -> sB], cLo, cHi, Lb, P, ylo, yhi, Mdrop, Mfull},
   chk["B7 E4&E5: the C1 record is the corner E4&E5 with c_b = -2 Q4 - Q5/2 and lambda* = -1/4", d45["corner"] === "E4&E5" && d45["cb"] === -2 Qv[4] - Qv[5]/2 && d45["lamstar"] == -1/4];
   cLo = 2 dLo^2 - dHi^3/2; cHi = 2 dHi^2 + dHi^3/2;
   Lb = cLo - cHi^2/(2 (1 - cHi)) - E;
   P = {-87/500, -173/1000}; ylo = rDown[(1/4) (1 - cHi) expLo[-E]]; yhi = rUp[(1/4) (1 + cHi) expUp[E]];
   chk["B7 E4&E5: y_crit(8) in [" <> sci[ylo] <> ", " <> sci[yhi] <> "] and its offset lies in P = [-87/500, -173/1000] (e^{8 P} brackets it)", expUp[8 P[[1]]] <= ylo && yhi <= expLo[8 P[[2]]]];
   Mdrop = supT[nlog1m[ex45S["e4"]] + nlog1m[ex45S["Pp"]] + 2 nlog1m[ex45S["Pz"]], regOff @@ P];          (* Theta_E45 without nlog1m(q) + 2 nlog1m(e3) *)
   chk["B7 E4&E5: the coefficient of delta^2 in the majorant S_3 of |sigma_4 - 1| (so in e3) is >= 1", Coefficient[sigMajC[4], dl, 2] >= 1];
   Mfull = rDown[nuBar dLo^2/yhi + 2 dLo^2];
   Print["  E4&E5: |theta_crit(8)| >= ", sci[Lb], " (E_b(8) <= ", sci[E], ");  Theta without nlog1m(q) + 2 nlog1m(e3) <= ", sci[Mdrop], " on P;  full Theta >= q + 2 e3 >= ", sci[Mfull]];
   chk["B7 E4&E5 (consistency): the full Theta_E45 at the critical point is at least its two leading terms, which exceed the C1 lower bound of |theta_crit|", Mfull > Lb];
   ctrl["B7 E4&E5: Theta_E45 with its delta^2 terms (node and B3) dropped is below the certified lower bound of |theta_crit(8)|: not a majorant", Mdrop =!= $Failed && Mdrop < Lb]];
  Module[{E = rUp[d56["Epoly"] /. s -> sB], cLo, cHi, Lb, P, ylo, yhi, Mdrop, Mfull},
   chk["B7 E5&E6: the C1 record is the corner E5&E6 with c_b = -3 Q5/2 - 2 Q6/3 and lambda* = 4/27", d56["corner"] === "E5&E6" && d56["cb"] === -3 Qv[5]/2 - 2 Qv[6]/3 && d56["lamstar"] == 4/27];
   cLo = (3/2) dLo^3 - (2/3) dHi^4; cHi = (3/2) dHi^3 + (2/3) dHi^4;
   Lb = cLo - cHi^2/(2 (1 - cHi)) - E;
   P = {-239/1000, -1192/5000}; ylo = rDown[(4/27) (1 - cHi) expLo[-E]]; yhi = rUp[(4/27) (1 + cHi) expUp[E]];
   chk["B7 E5&E6: y_crit(8) in [" <> sci[ylo] <> ", " <> sci[yhi] <> "] and its offset lies in P = [-239/1000, -1192/5000]", expUp[8 P[[1]]] <= ylo && yhi <= expLo[8 P[[2]]]];
   Mdrop = supT[2 nlog1m[ex56["e5"]] + nlog1m[ex56["dvF"]] + 3 nlog1m[ex56["mu1"]] + nlog1m[ex56["Px"]], regOff @@ P];   (* Theta_E56 without (3/2) nlog1m(w1) *)
   Mfull = rDown[(3/2) dLo^3];
   Print["  E5&E6: |theta_crit(8)| >= ", sci[Lb], " (E_b(8) <= ", sci[E], ");  Theta without (3/2) nlog1m(w1) <= ", sci[Mdrop], " on P;  full Theta >= (3/2) w1 >= ", sci[Mfull]];
   chk["B7 E5&E6 (consistency): the full Theta_E56 is at least (3/2) delta^3 (its w1 term), which exceeds the C1 lower bound of |theta_crit|", Mfull > Lb];
   ctrl["B7 E5&E6: Theta_E56 with its own-rate term (3/2) nlog1m(w1) dropped is below the certified lower bound of |theta_crit(8)|: not a majorant", Mdrop =!= $Failed && Mdrop < Lb]]];

(* ---------------- outputs ---------------- *)
recRes[res_] := ({#[[1]], #[[2]], #[[3]]} & /@ res);
nodeTable[e_] := Association[(# -> ndDef[#]) & /@ nodesOf[e]];
If[writeOut,
  Module[{fE45 = FileNameJoin[{myDir, "data", "local-E4E5.m"}], fE56 = FileNameJoin[{myDir, "data", "local-E5E6.m"}], aux45S, aux45X, aux56S, aux56X},
   aux45S = auxMax[ex45S["aux"], c45S["regs"]]; aux45X = auxMax[ex45X["aux"], c45X["regs"]];
   aux56S = auxMax[ex56["aux"], c56S["regs"]]; aux56X = auxMax[ex56["aux"], c56X["regs"]];
   Global`pkgPut[<|"corner" -> "E4&E5", "label" -> "3'", "level" -> 104, "model" -> "A1 (v^2 - v = lambda, lambda* = -1/4)", "chart" -> "(d3) in the unknowns (ph, z)", "tD" -> 8,
     "range" -> rng["E45X"], "rangeWidened" -> rng["E45X"] + {-wid, wid}, "thetaBound" -> c45X["thetaBound"], "validity" -> recRes[c45X["res"]], "thetaProfile" -> c45X["profile"],
     "rangeS" -> rng["E45S"], "rangeSWidened" -> rng["E45S"] + {-wid, wid}, "thetaBoundS" -> c45S["thetaBound"], "validityS" -> recRes[c45S["res"]], "thetaProfileS" -> c45S["profile"],
     "thresholdEnds" -> thr45,
     "Theta" -> <|"top" -> ex45X["Theta"], "nodes" -> nodeTable[ex45X["Theta"]]|>, "ThetaS" -> <|"top" -> ex45S["Theta"], "nodes" -> nodeTable[ex45S["Theta"]]|>,
     "ThetaLeading" -> "delta^2 (2 + nuBar/y) + (200/99) delta^3 y + O(delta^3) (nuBar = 1001/1000; 200/99 = 2/(1 - rp)); own rate 2; the true theta has -(2 + 1/lambda) Q4 + 2 bt k5 + ...",
     "aux" -> nodeTable[Values[ex45X["aux"]]], "auxTop" -> ex45X["aux"], "auxMaxX" -> aux45X, "auxMaxS" -> aux45S,
     "language" -> "nd[name] -> nodes[name]; dl = delta = e^{-t}; yy = y = |lambda|; inv1m[e] = 1/(1-e); nlog1m[e] = -log(1-e); phiF[e] = e/(1-e); invSqrt1m[e] = 1/sqrt(1-e); opsInv[e] = 1/(1+sqrt(1-e)); sqrtU = sqrt; cbrtU = cube root; expF = exp; maxF = max; minF = min",
     "parameters" -> <|"rho" -> rho, "nuBar" -> nuBar, "rp" -> 1/100, "rzX" -> 1/2, "rzS" -> 1/8|>,
     "symbols" -> "lambda = Lambda/kappa_{E4&E5} = Q4 lambda_C; offset = log(y)/t = L - 104",
     "theta" -> "theta = Log(-w3/lambda_C) + Log B2 - 2 Log B3 + Log ph - 2 Log z (principal logs); lamEx = lambda e^theta = -bt ph/z^2 = -v3 v4/(v3 + v4)^2 exactly",
     "PhiTerms" -> "none (A1: f3/f4 = u/(1 - u) exactly, u^2 - u = lamEx)",
     "rootScales" -> "|v1| > 2|v2| > 4 max(|v3|, |v4|) on the widened ranges: the A1 pair is the pair of the two smallest roots (f3, f4)",
     "cauchyRadius" -> 1/2, "derivativeBound" -> "on the range: |d^k theta/d(log lambda)^k| <= k! 2^k thetaBound (theta holomorphic in lambda on the widened annulus)",
     "scripts" -> {"d3q-lib.wl", "d3q-maj.wl", "d3q-a.wls", "d3q-b.wls", "d3q-c.wls (sanity)"},
     "note" -> "agent d3-quart (workflow 4), d3q-b.wls. For every t >= 8 and every point of the widened range (all phases of lambda). See REPORT.txt."|>, fE45];
   Global`pkgPut[<|"corner" -> "E5&E6", "label" -> "2'", "level" -> 110, "model" -> "A2 (v^3 - v^2 + lambda = 0, lambda* = 4/27)", "chart" -> "(d4) in the unknown mu", "tD" -> 8,
     "range" -> rng["E56X"], "rangeWidened" -> rng["E56X"] + {-wid, wid}, "thetaBound" -> c56X["thetaBound"], "phiBound" -> phiX, "validity" -> recRes[c56X["res"]], "thetaProfile" -> c56X["profile"],
     "phiProfile" -> Table[{rg["lo"][[2]], rg["hi"][[2]], supT[ex56["PhiBar"], rg]}, {rg, c56X["regs"]}],
     "rangeS" -> rng["E56S"], "rangeSWidened" -> rng["E56S"] + {-wid, wid}, "thetaBoundS" -> c56S["thetaBound"], "phiBoundS" -> phiS, "validityS" -> recRes[c56S["res"]], "thetaProfileS" -> c56S["profile"],
     "thresholdEnds" -> thr56,
     "Theta" -> <|"top" -> ex56["Theta"], "nodes" -> nodeTable[ex56["Theta"]]|>, "PhiBar" -> <|"top" -> ex56["PhiBar"], "nodes" -> nodeTable[ex56["PhiBar"]]|>,
     "ThetaLeading" -> "(3/2) delta^3 + (9/2) delta^4 y + delta^6/(4 y) + O(delta^4); own rate 3",
     "aux" -> nodeTable[Values[ex56["aux"]]], "auxTop" -> ex56["aux"], "auxMaxX" -> aux56X, "auxMaxS" -> aux56S,
     "language" -> "nd[name] -> nodes[name]; dl = delta = e^{-t}; yy = y = |lambda|; inv1m[e] = 1/(1-e); nlog1m[e] = -log(1-e); phiF[e] = e/(1-e); invSqrt1m[e] = 1/sqrt(1-e); opsInv[e] = 1/(1+sqrt(1-e)); sqrtU = sqrt; cbrtU = cube root; expF = exp; maxF = max; minF = min",
     "parameters" -> <|"rho" -> rho, "nuBar" -> nuBar, "rmu" -> 1/100|>,
     "symbols" -> "lambda = Lambda/kappa_{E5&E6} = Q4 Q5^2 lambda_C; offset = log(y)/t = L - 110",
     "theta" -> "theta = 2 Log B1 - Log vB - 3 Log mu - (3/2) Log W + Log(1 + x) (principal logs), W = B2^2 (1 - 3 al'); lamEx = lambda e^theta = (c'^2 (1 - 2c') - be')/s'^3 exactly",
     "PhiTerms" -> "f_{i+1} = B1 (1 - vB)(s' u_i + c'), u_i the roots of u^3 - u^2 + lamEx; f_{a+1}/f_{b+1} = (u_a/u_b) e^{L_a - L_b}, L_i = Log(1 + c'/(s' u_i)), |L_i| <= PhiBar <= phiBound; Phi_gamma = sum_i c_i(gamma) L_i vanishes at the collision",
     "rootScales" -> "|vB| > 2 max|triple root| on the widened ranges: the A2 triple is the three smallest roots (f2, f3, f4); at the critical point the double root is the middle pair (f2 = f3)",
     "cauchyRadius" -> 1/2, "derivativeBound" -> "on the range: |d^k theta/d(log lambda)^k| <= k! 2^k thetaBound; for L_i the same with phiBound at points whose log-distance to the critical value exceeds 1/2",
     "scripts" -> {"d3q-lib.wl", "d3q-maj.wl", "d3q-a.wls", "d3q-b.wls", "d3q-c.wls (sanity)"},
     "note" -> "agent d3-quart (workflow 4), d3q-b.wls. For every t >= 8 and every point of the widened range (all phases of lambda). See REPORT.txt."|>, fE56];
   Print["  wrote ", fE45, " (sha256 ", IntegerString[Global`pkgFileHash[fE45, "SHA256"], 16, 64], ")"];
   Print["  wrote ", fE56, " (sha256 ", IntegerString[Global`pkgFileHash[fE56, "SHA256"], 16, 64], ")"];
   Print["  E4&E5 aux maxima (Tier X): ", KeyValueMap[#1 <> " " <> If[#2 === $Failed, "-", sci[#2]] &, aux45X]];
   Print["  E5&E6 aux maxima (Tier X): ", KeyValueMap[#1 <> " " <> If[#2 === $Failed, "-", sci[#2]] &, aux56X]]]];
summaryExit[];
