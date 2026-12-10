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
(* a2-gapn.wls -- agent a2: the passages in the gap n and the relabelling of the roots along a passage.
   G1  A3 (corner p6): for n = 0..11 the bottom labels v1 = 1 + lambda + .., v_{j+2} = e^{(ell + i pi (2j+1))/3}(1 + ..) on the gap-n centre line
       (ell = log sigma + 2 pi i n, lambda = sigma > 0) are matched to the roots at sigma0 = 1e-9, continued numerically along sigma up to 1e9
       (nearest-root continuation on a log grid, with a step-size test), and matched there to the top labels v^(k) = 1/4 + e^{(ell + 2 pi i k)/4}(1 + ..);
       the resulting map is compared with topLabelA3 (REPORT.txt), and the gap-0 sheet reached by each bottom label is recorded.
   G2  the same for E6's A1 (n = 0..5; v_L, v_s -> v_+-) and A2 (n = 0..5; eq:E6Irelabel, and the gap-0 sheets of the bottom labels).
   G3  P_n[v_i] for n = 0..11 from the quadrature values of a2-quad-a3 (6 values of h): q^{2n} x (the gap-0 passage of the sheet found in G1),
       against the closed form PA3gapn; the hairpins (P_{k+1} - P_k)[x] against -+ q^{2k} K_A3 (quadrature) or 0.
   G4  the passage of a root at p6 for all 63 positive roots of E7 and n = 0..11 (numerical P_n) against passA3; at the A1/A2 corners of E7
       (E2&E1, E4&E5, p7; p1, E5&E6) the passage of a root (eq:E6Ipassval with the E7 roots) from the a2-quad-a12 values and the G2 sheets.
   Controls: the identity relabelling, the unshifted P_n, the E6-like parity swap, n = 1 and n = 2 formulas exchanged, A2 without the swap. *)
$HistoryLength = 0;
a2Dir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
Global`pkgGet[a2Dir <> "a2-lib.wl"];
proj = Global`pkgVProj;
Print["a2-gapn.wls   ", DateString[]];
wpT = 40;
rts3[lam_] := Module[{T}, T /. NSolve[T^4 - T^3 - lam == 0, T, WorkingPrecision -> wpT]];
rts2[lam_] := Module[{T}, T /. NSolve[T^3 - T^2 + lam == 0, T, WorkingPrecision -> wpT]];
rts1[lam_] := Module[{T}, T /. NSolve[T^2 - T - lam == 0, T, WorkingPrecision -> wpT]];
(* nearest-root matching with a separation test *)
matchTo[targets_, roots_] := Module[{idx = Table[First[Ordering[Abs[roots - t]]], {t, targets}], sepOK},
   sepOK = AllTrue[targets, Module[{d = Sort[Abs[roots - #]]}, d[[1]] < d[[2]]/20] &];
   If[! sepOK || ! DuplicateFreeQ[idx], Print["  [match] ambiguous"]; $Failed, idx]];
(* continue a list of roots along lam(s), s on a grid; returns {final roots in the same order, max step/separation}, or $Failed *)
track[rootsF_, lamOf_, grid_, start_] := Module[{cur = start, ok = True, new, idx, minSep, maxStep = 0},
   Do[new = rootsF[lamOf[s]];
    idx = Table[First[Ordering[Abs[new - c]]], {c, cur}];
    minSep = Min[Flatten[Table[If[i < j, Abs[new[[i]] - new[[j]]], Infinity], {i, Length[new]}, {j, Length[new]}]]];
    maxStep = Max[maxStep, Max[Abs[new[[idx]] - cur]]/minSep];
    If[! DuplicateFreeQ[idx] || Max[Abs[new[[idx]] - cur]] > minSep/4, ok = False; Break[]];
    cur = new[[idx]], {s, grid}];
   If[ok, {cur, maxStep}, $Failed]];
s0 = 10^-9; s1 = 10^9;
grid = Table[10^x, {x, -9, 9, 1/100}];

section["G1  A3: bottom labels -> top labels along the gap-n centre line, n = 0..11"];
startRoots = rts3[N[s0, wpT]];
tr = track[rts3, N[#, wpT] &, Rest[grid], startRoots];
Print["  tracking from sigma = 1e-9 to 1e9 on ", Length[grid] - 1, " log steps: ", If[tr === $Failed, "FAILED", "ok, max step/min separation = " <> sfE[tr[[2]]]]];
finalRoots = If[tr === $Failed, startRoots, tr[[1]]];
(* gap-0 classes of the start roots (real > 1, Im > 0, real < 0, Im < 0) -> sheet 1, 2, 3, 4 *)
classOf[x_] := Which[Abs[Im[x]] < 10^-20 && Re[x] > 1/2, 1, Abs[Im[x]] < 10^-20 && Re[x] < 0, 3, Im[x] > 0, 2, True, 4];
mapA3 = Table[Module[{ell0 = Log[s0] + 2 Pi I n, ell1 = Log[s1] + 2 Pi I n, bot, top, ib, it},
    bot = Join[{1 + s0}, Table[Exp[(ell0 + I Pi (2 j + 1))/3], {j, 0, 2}]];
    top = Table[1/4 + Exp[(ell1 + 2 Pi I k)/4], {k, 0, 3}];
    ib = matchTo[N[bot, wpT], startRoots]; it = matchTo[N[top, wpT], finalRoots];
    If[ib === $Failed || it === $Failed, $Failed,
     {Table[Position[it, ib[[i]]][[1, 1]] - 1, {i, 4}], Table[classOf[startRoots[[ib[[i]]]]], {i, 4}]}]], {n, 0, 11}];
Print["  gap n -> top labels k of (v1, v2, v3, v4):   ", Table[mapA3[[n + 1, 1]], {n, 0, 11}]];
Print["  gap n -> gap-0 sheet of (v1, v2, v3, v4):     ", Table[mapA3[[n + 1, 2]], {n, 0, 11}]];
chk["G1a: the tracking is valid (bijective nearest-root continuation, steps < 1/4 of the root separation) and all label matchings are unambiguous",
  tr =!= $Failed && FreeQ[mapA3, $Failed]];
chk["G1b: the top relabelling in the gap n (n = 0..11) is v1 -> v^(-n), v_{j+2} -> v^(Mod[j+n,3] + 1 - n) (mod 4) (topLabelA3)",
  AllTrue[Range[0, 11], mapA3[[# + 1, 1]] == Table[topLabelA3[#, i], {i, 4}] &]];
chk["G1c: the bottom label v_{j+2} of the gap n lies on the gap-0 sheet v_{Mod[j+n,3]+2}, and v1 on v1 (n = 0..11)",
  AllTrue[Range[0, 11], mapA3[[# + 1, 2]] == Join[{1}, Table[Mod[j + #, 3] + 2, {j, 0, 2}]] &]];
ctrl["the identity relabelling (v_i -> v^(i-1) in every gap) is refuted for some n", ! AllTrue[Range[0, 11], mapA3[[# + 1, 1]] == {0, 1, 2, 3} &]];
ctrl["an E6-like parity rule (v2 <-> v4 for odd n, else gap 0's sheets) is refuted", ! AllTrue[Range[0, 11],
    mapA3[[# + 1, 2]] == If[OddQ[#], {1, 4, 3, 2}, {1, 2, 3, 4}] &]];

section["G2  E6's A1 and A2: the relabelling eq:E6Irelabel re-checked by tracking, n = 0..5"];
(* A1: lambda = sigma > 0; bottom v_L = 1 + lambda, v_s = -lambda (functions of lambda); top v_+- = 1/2 +- e^{ell/2} *)
st1 = rts1[N[s0, wpT]]; tr1 = track[rts1, N[#, wpT] &, Rest[grid], st1];
mapA1 = Table[Module[{ell1 = Log[s1] + 2 Pi I n, ib, it},
    ib = matchTo[N[{1 + s0, -s0}, wpT], st1]; it = matchTo[N[{1/2 + Exp[ell1/2], 1/2 - Exp[ell1/2]}, wpT], tr1[[1]]];
    Table[{"+", "-"}[[Position[it, ib[[i]]][[1, 1]]]], {i, 2}]], {n, 0, 5}];
Print["  A1: gap n -> top labels of (v_L, v_s): ", mapA1];
chk["G2a: A1: v_L -> v_+ and v_s -> v_- for n even, v_L -> v_-, v_s -> v_+ for n odd (n = 0..5)", tr1 =!= $Failed &&
  AllTrue[Range[0, 5], mapA1[[# + 1]] == {topLabelA1[#, "L"], topLabelA1[#, "s"]} &]];
(* A2: lambda = -sigma; bottom v1 = 1 - lambda, v_{2,3} = +-e^{ell/2}; top v^(k) = 1/3 + e^{(ell + i pi (2k+1))/3};
   gap-0 sheets of the start roots: 1 = real (> 1), 2 = Im > 0, 3 = Im < 0 *)
st2 = rts2[N[-s0, wpT]]; tr2 = track[rts2, N[-#, wpT] &, Rest[grid], st2];
classA2[x_] := Which[Abs[Im[x]] < 10^-20, 1, Im[x] > 0, 2, True, 3];
mapA2 = Table[Module[{ell0 = Log[s0] + I Pi (2 n + 1), ell1 = Log[s1] + I Pi (2 n + 1), ib, it},
    ib = matchTo[N[{1 + s0, Exp[ell0/2], -Exp[ell0/2]}, wpT], st2];
    it = matchTo[N[Table[1/3 + Exp[(ell1 + I Pi (2 k + 1))/3], {k, 0, 2}], wpT], tr2[[1]]];
    {Table[Position[it, ib[[i]]][[1, 1]] - 1, {i, 3}], Table[classA2[st2[[ib[[i]]]]], {i, 3}]}], {n, 0, 5}];
Print["  A2: gap n -> top labels k of (v1, v2, v3): ", mapA2[[All, 1]], ";  gap-0 sheets of (v1, v2, v3): ", mapA2[[All, 2]]];
chk["G2b: A2: eq:E6Irelabel, v1 -> v^(2-n), (v2, v3) -> (v^(-n), v^(1-n)) for n even and (v^(1-n), v^(-n)) for n odd (n = 0..5)", tr2 =!= $Failed &&
  AllTrue[Range[0, 5], mapA2[[# + 1, 1]] == Table[topLabelA2[#, i], {i, 3}] &]];
chk["G2c: A2: lem:E6Icorner (c), the bottom labels v2, v3 of the gap n lie on the gap-0 sheets v2, v3 for n even and v3, v2 for n odd (n = 0..5)",
  AllTrue[Range[0, 5], mapA2[[# + 1, 2]] == If[EvenQ[#], {1, 2, 3}, {1, 3, 2}] &]];
ctrl["A2 without the parity swap ((v2, v3) -> (v^(-n), v^(1-n)) for all n) is refuted", ! AllTrue[Range[0, 5], mapA2[[# + 1, 1, 2 ;; 3]] == {Mod[-#, 3], Mod[1 - #, 3]} &]];

section["G3  the gap-n passages and the hairpins from the quadrature values (6 values of h)"];
d1 = Global`pkgGet[a2Dir <> "data/a2-quad-a3-set1.m"]; d2 = Global`pkgGet[a2Dir <> "data/a2-quad-a3-set2.m"];
qa3 = Join[d1["res"], d2["res"]]; hsA3 = Keys[qa3];
Print["  h values: ", InputForm[hsA3]];
PnNum[h_, n_, i_] := qq[h]^(2 n) qa3[h]["PA3_" <> ToString[mapA3[[n + 1, 2, i]]]];
errG3 = Max[Flatten[Table[relErr[PnNum[h, n, i], PA3gapn[n, i, h]], {h, hsA3}, {n, 0, 11}, {i, 4}]]];
Print["  max rel. error of P_n[v_i] (n = 0..11, i = 1..4) against the closed form: ", sfE[errG3]];
chk["G3a: P_n[v_i] = q^{2n} P_0[v_{sheet}] (sheets from G1) equals the closed form PA3gapn to 1e-30 for n = 0..11, i = 1..4, at the 6 h", errG3 < 10^-30];
errHP = Max[Flatten[Table[Module[{K = qa3[h]["KA3"], q = qq[h]},
      Table[Abs[(PnNum[h, k + 1, i] - PnNum[h, k, i]) - Which[i == 1, -q^(2 k) K, i - 2 == Mod[2 - k, 3], q^(2 k) K, True, 0]]/Abs[q^(2 k) K], {k, 0, 10}, {i, 4}]], {h, hsA3}]]];
Print["  max |hairpin - prediction|/|q^{2k} K_A3| over k = 0..10, 4 sheets, 6 h: ", sfE[errHP]];
chk["G3b: hairpins on the quadrature values: (P_{k+1} - P_k)[v1] = -q^{2k} K_A3, = +q^{2k} K_A3 on v_{(2-k mod 3)+2}, 0 on the other two (k = 0..10) to 1e-30", errHP < 10^-30];
errSD = Max[Table[relErr[qa3[h]["PA3_1"] - qa3[h]["PA3_2"], -qq[h]^-2 (qa3[h]["KA3"] + qa3[h]["KA3in"])], {h, hsA3}]];
Print["  slide down to o_-1: max rel. error of P0[v1] - P0[v2] = -q^-2 (K_A3 + K_A3^in) on the quadrature values: ", sfE[errSD]];
chk["G3c: P0[v1] - P0[v2] = -q^-2 (K_A3 + K_A3^in) on the quadrature values (6 h) to 1e-30 (the A3 analogue of E6's P0[v1] - P0[v2] = -(K_A2 + K_A2^in))", errSD < 10^-30];
ctrl["the unshifted closed form q^{2n} P_0[v_i] misses the numerical P_n[v_i] for n = 1 and n = 2 by > 1e-10",
  AllTrue[{1, 2}, Function[n, AllTrue[hsA3, Function[h, Max[Table[relErr[PnNum[h, n, i], qq[h]^(2 n) PA3gap0[i, h]], {i, 2, 4}]] > 10^-10]]]]];

section["G4  the passage of a root: p6 (A3) for the 63 positive roots, n = 0..11; the A1/A2 corners of E7 (eq:E6Ipassval with E7 roots)"];
gd = Global`pkgGet[proj <> "/scripts/data/e7/e7-group-data.m"]; Cart = "Cart" /. gd; posRoots = "posRoots" /. gd;
pair[g_, k_] := g . Cart[[All, k]];
errP6 = Max[Flatten[Table[Module[{abc = {pair[g, 6], pair[g, 5], pair[g, 4]}, num, cf},
      num = Sum[cA3[abc][[i]] PnNum[h, n, i], {i, 4}]; cf = passA3[n, abc, h];
      Abs[num - cf]/Abs[qq[h]^(2 n) G3[h]]], {h, hsA3}, {n, 0, 11}, {g, posRoots}]]];
Print["  p6: max |sum c_i P_n[v_i] - passA3|/|q^{2n} G3| over 63 roots, n = 0..11, 6 h: ", sfE[errP6]];
chk["G4a: p6: the passage of every positive root gamma in the gap n (n = 0..11), sum_i c_i(gamma) P_n[v_i] (numerical), equals passA3 (closed form) to 1e-30 (relative to q^{2n} G3)",
  errP6 < 10^-30];
swapN[n_] := Which[Mod[n, 3] == 1, n + 1, Mod[n, 3] == 2, n - 1, True, n];
passSwap[n_, abc_, h_] := passA3[swapN[n], abc, h] qq[h]^(2 (n - swapN[n]));
ctrl["the n = 1 and n = 2 (mod 3) formulas exchanged miss the numerical passage of alpha_6 by > 1e-10 (n = 1, 2)",
  AllTrue[{1, 2}, Function[n, AllTrue[hsA3, Function[h, Abs[Sum[cA3[{2, -1, 0}][[i]] PnNum[h, n, i], {i, 4}] - passSwap[n, {2, -1, 0}, h]]/Abs[G3[h]] > 10^-10]]]]];
(* A1/A2 corners of E7: E2&E1 (beta = a2), E4&E5 (a4), p7 (a7): -<g,beta> q^{2n} G1;  p1 ((a,b) = (<g,a1>,<g,a2>)), E5&E6 ((<g,a5>,<g,a4>)):
   q^{2n}(-(a+b) - a q^2) G2 (n even), q^{2n}(-a - (a+b) q^2) G2 (n odd); the A2 gap-n sheets are those found in G2 *)
e1 = Global`pkgGet[a2Dir <> "data/a2-quad-a12-set1.m"]; e2 = Global`pkgGet[a2Dir <> "data/a2-quad-a12-set2.m"];
qa12 = Join[e1["res"], e2["res"]]; hs12 = Select[Keys[qa12], KeyExistsQ[qa12[#], "PA2_1"] &];
PnA2[h_, n_, i_] := qq[h]^(2 n) qa12[h]["PA2_" <> ToString[mapA2[[n + 1, 2, i]]]];
errA12 = Max[Flatten[Table[Module[{outA1, outA2},
      outA1 = Table[Abs[(1/2) pair[g, bk] qq[h]^(2 n) qa12[h]["PA1L"] - (-pair[g, bk] qq[h]^(2 n) G1[h])]/Abs[G1[h]], {bk, {2, 4, 7}}];
      outA2 = Table[Module[{a = ab[[1]], b = ab[[2]]}, Abs[Sum[cA2[{a, b}][[i]] PnA2[h, n, i], {i, 3}] -
           qq[h]^(2 n) If[EvenQ[n], -(a + b) - a qq[h]^2, -a - (a + b) qq[h]^2] G2[h]]/Abs[qq[h]^(2 n) G2[h]]], {ab, {{pair[g, 1], pair[g, 2]}, {pair[g, 5], pair[g, 4]}}}];
      Join[outA1, outA2]], {h, hs12}, {n, 0, 5}, {g, posRoots}]]];
Print["  A1/A2 corners of E7: max deviation over 63 roots, n = 0..5, 6 h: ", sfE[errA12]];
chk["G4b: E2&E1, E4&E5, p7 (A1) and p1, E5&E6 (A2): the passage of every positive root equals eq:E6Ipassval with the E7 roots, n = 0..5, to 1e-30", errA12 < 10^-30];
summaryExit[];
