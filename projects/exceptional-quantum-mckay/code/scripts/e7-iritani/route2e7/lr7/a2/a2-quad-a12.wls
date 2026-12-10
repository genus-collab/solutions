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
(* a2-quad-a12.wls SET -- agent a2: RE-VERIFICATION of E6's A1 and A2 corner integrals (lem:E6Icorner (a), (b), (d)), which are the local
   integrals of the E7 corners E2&E1, E4&E5, p7 (A1) and p1, E5&E6 (A2).  The definitions are those of sec16-06-corners.tex (eq:E6IKdef,
   eq:E6IPdef); the quadrature engine and the root rules are those of the E6 script work/route2/lr/corner/corner-a.wls (copied, not run).
   SET = 1: h in {-1/50 - i, -3/10 + i/5, -3/20 (real)};  SET = 2: h in {-2/5 + 7i/10, -1/8 - 3i/2, -9/20 (real)} and the outward thimbles
   at h = -13/10 + 2i/5.  Tolerance 1e-30 relative.  Controls: wrong exponent pair (G1 <-> G2, and G3), wrong lift, outward/inward prefactor,
   wrong power of q. *)
$HistoryLength = 0;
a2Dir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
Global`pkgGet[a2Dir <> "a2-lib.wl"];
set = If[Length[$ScriptCommandLine] >= 2, $ScriptCommandLine[[2]], "1"];
Print["a2-quad-a12.wls  SET = ", set, "   ", DateString[]];
Kser = 60;
pyA1top[c_] := Function[{y, ee}, y^2 - ee y - c];
pyA1botL[c_] := Function[{y, mu}, y^2 - y - c mu];
pyA1bots[c_] := Function[{y, mu}, mu y^2 - y - c];
pyA2top[c_] := Function[{y, ee}, y^3 - ee y^2 + c];
pyA2bot1[c_] := Function[{y, mu}, y^3 - y^2 + c mu^2];
pyA2bot23[c_] := Function[{y, mu}, mu y^3 - y^2 + c];
cubeRootsOf[w_] := Table[N[Abs[w]^(1/3) Exp[I (Arg[w] + 2 Pi k)/3], 100], {k, 0, 2}];
kA1num[h_, logc_: (-Log[4] + I Pi)] := Module[{c = -1/4, f, U2 = 8, s2, main, T2},
   f[u_?NumericQ] := Module[{s = 1 + u^2, T}, T = First[SortBy[rootsA1[c s], -Im[#] &]]; Exp[h (logc + Log[s])] omA1[T] c 2 u];
   main = nint[f, {0, 1/4, 1/2, 1, 2, 4, U2}];
   s2 = 1 + U2^2; T2 = First[SortBy[rootsA1[N[c s2, wp + 20]], -Im[#] &]];
   main + topTail[h, logc, 2, {{2, pyA1top[c], {N[Sqrt[c], 100], -N[Sqrt[c], 100]}, T2}}, -1, s2, Kser]];
pairA2[lam_] := Module[{rts = rootsA2[lam]}, SortBy[Take[SortBy[rts, -Re[#] &], 2], -Im[#] &]];
kA2num[h_] := Module[{c = 4/27, logc = Log[4/27], f, U2 = 8, s2, main, pr},
   f[u_?NumericQ] := Module[{s = 1 + u^2, p}, p = pairA2[c s]; Exp[h (logc + Log[s])] (dlA2[p[[1]]] - dlA2[p[[2]]]) c 2 u];
   main = nint[f, {0, 1/4, 1/2, 1, 2, 4, U2}];
   s2 = 1 + U2^2; pr = pairA2[N[c s2, wp + 20]];
   main + topTail[h, logc, 3, {{1, pyA2top[c], cubeRootsOf[-c], pr[[1]]}, {-1, pyA2top[c], cubeRootsOf[-c], pr[[2]]}}, 0, s2, Kser]];
kInNum[h_, model_] := Module[{c, logc, f, top, bot, s1, rts1},
   If[model === "A1",
    c = -1/4; logc = -Log[4] + I Pi; s1 = 1/10;
    f[s_?NumericQ] := Module[{T = First[SortBy[rootsA1[c s], -Re[#] &]]}, Exp[h (logc + Log[s])] omA1[T] c];
    rts1 = First[SortBy[rootsA1[N[c s1, wp + 20]], -Re[#] &]];
    bot = bottomFP[h, logc, 1, {{2, 0, pyA1botL[c], {N[1, 100]}, rts1}}, -1, s1, Kser],
    c = 4/27; logc = Log[4/27]; s1 = 1/100;
    f[s_?NumericQ] := Module[{rts = SortBy[Re[rootsA2[c s]], -# &]}, Exp[h (logc + Log[s])] (dlA2[rts[[1]]] - dlA2[rts[[2]]]) c];
    rts1 = SortBy[Re[rootsA2[N[c s1, wp + 20]]], -# &];
    bot = bottomFP[h, logc, 2, {{1, 0, pyA2bot1[c], {N[1, 100]}, rts1[[1]]}, {-1, 1, pyA2bot23[c], {N[Sqrt[c], 100], -N[Sqrt[c], 100]}, rts1[[2]]}}, 0, s1, Kser]];
   top = nint[Function[u, f[1 - u^2] 2 u], {0, 1/4, 1/2, 3/4, Sqrt[1 - s1]}];
   -(top + bot)];
pA1num[h_, sheet_] := Module[{f, s1 = 1/40, s2 = 64, bot, mid, pick, T1, T2},
   pick = If[sheet === "L", First[SortBy[#, -Re[#] &]] &, First[SortBy[#, Re[#] &]] &];
   f[s_?NumericQ] := Module[{T = pick[rootsA1[s]]}, Exp[h Log[s]] omA1[T]];
   T1 = pick[rootsA1[N[s1, wp + 20]]]; T2 = pick[rootsA1[N[s2, wp + 20]]];
   bot = If[sheet === "L", bottomFP[h, 0, 1, {{2, 0, pyA1botL[1], {N[1, 100]}, T1}}, -1, s1, Kser],
     bottomFP[h, 0, 1, {{2, 1, pyA1bots[1], {N[-1, 100]}, T1}}, -1, s1, Kser]];
   mid = nint[f, {s1, 1/4, 1, 4, 16, s2}];
   bot + mid + topTail[h, 0, 2, {{2, pyA1top[1], {N[1, 100], N[-1, 100]}, T2}}, -1, s2, Kser]];
pA2num[h_, sheet_] := Module[{c = -1, logc = I Pi, f, s1 = 1/1000, s2 = 64, bot, mid, pick, T1, T2},
   pick = Switch[sheet, 1, First[SortBy[#, Abs[Im[#]] &]] &, 2, First[SortBy[#, -Im[#] &]] &, 3, First[SortBy[#, Im[#] &]] &];
   f[s_?NumericQ] := Module[{T = pick[rootsA2[c s]]}, Exp[h (logc + Log[s])] dlA2[T] c];
   T1 = pick[rootsA2[N[c s1, wp + 20]]]; T2 = pick[rootsA2[N[c s2, wp + 20]]];
   bot = If[sheet === 1, bottomFP[h, logc, 2, {{1, 0, pyA2bot1[c], {N[1, 100]}, T1}}, 0, s1, Kser],
     bottomFP[h, logc, 2, {{1, 1, pyA2bot23[c], {N[I, 100], N[-I, 100]}, T1}}, 0, s1, Kser]];
   mid = nint[f, {s1, 1/100, 1/10, 1, 4, 16, s2}];
   bot + mid + topTail[h, logc, 3, {{1, pyA2top[c], cubeRootsOf[-c], T2}}, 0, s2, Kser]];

keys = {"KA1", "KA2", "KA1in", "KA2in", "PA1L", "PA1s", "PA2_1", "PA2_2", "PA2_3"};
hs = Which[set === "1", {-1/50 - I, -3/10 + I/5, -3/20}, set === "2", {-2/5 + 7 I/10, -1/8 - 3 I/2, -9/20}, True, Print["FAIL  unknown SET"]; Exit[2]];
res = <||>;
section["A1/A2 quadrature of the nine definitions at h = " <> ToString[InputForm[hs]]];
Do[Module[{t0 = AbsoluteTime[], v},
   v = <|"KA1" -> kA1num[h], "KA2" -> kA2num[h], "KA1in" -> kInNum[h, "A1"], "KA2in" -> kInNum[h, "A2"],
     "PA1L" -> pA1num[h, "L"], "PA1s" -> pA1num[h, "s"], "PA2_1" -> pA2num[h, 1], "PA2_2" -> pA2num[h, 2], "PA2_3" -> pA2num[h, 3]|>;
   res[h] = v;
   Print["  h = ", InputForm[h], "   (", Round[AbsoluteTime[] - t0, 0.1], " s)"];
   Do[Print["     ", StringPadRight[k, 6], " quadrature ", s12[v[k]], "   closed form ", s12[cfL[k][h]], "   rel. error ", sfE[relErr[v[k], cfL[k][h]]],
      "  (tracked precision ", Round[Precision[v[k]]], ")"], {k, Keys[v]}]], {h, hs}];
If[set === "2", Module[{hOut = -13/10 + 2 I/5, t0 = AbsoluteTime[]}, res[hOut] = <|"KA1" -> kA1num[hOut], "KA2" -> kA2num[hOut]|>;
   Print["  h = ", InputForm[hOut], " (outward thimbles only)   (", Round[AbsoluteTime[] - t0, 0.1], " s)"];
   Do[Print["     ", StringPadRight[k, 6], " quadrature ", s12[res[hOut][k]], "   closed form ", s12[cfL[k][hOut]], "   rel. error ", sfE[relErr[res[hOut][k], cfL[k][hOut]]]], {k, {"KA1", "KA2"}}]]];
Do[chk["SET " <> set <> ": " <> k <> " = " <> ToString[InputForm[cfL[k][hh]]] <> " to 1e-30 at every tested h (tracked precision >= 35)",
   AllTrue[Select[Keys[res], KeyExistsQ[res[#], k] &], relErr[res[#][k], cfL[k][#]] < 10^-30 && Precision[res[#][k]] >= 35 &]], {k, keys}];
section["contour relations (lem:E6Icorner (d) and the A1 hairpin) on the quadrature values"];
rel = Table[Module[{v = res[h], q = qq[h]},
    {relErr[v["KA1"] - v["KA1in"], v["PA1L"]], relErr[-v["PA1s"], v["PA1L"]], relErr[-(q^2 - 1) v["PA1L"]/2, v["KA1"]],
     relErr[-(v["PA2_2"] + v["PA2_3"]), v["PA2_1"]], relErr[-(v["PA2_1"] - v["PA2_2"]) - v["KA2in"], v["KA2"]]}], {h, hs}];
Do[Print["    h = ", InputForm[hs[[i]]], ": ", sfE /@ rel[[i]]], {i, Length[hs]}];
chk["SET " <> set <> ": the five contour relations hold to 1e-30 at every h", Max[rel] < 10^-30];
section["controls"];
ctrl["wrong exponent pair: K_A1 against (q^2 - 1) G2 misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["KA1"], (qq[#]^2 - 1) G2[#]] > 10^-20 &]];
ctrl["wrong exponent pair: K_A2 against (q^2 - q^-2) G3 (the (-6,8) ratio) misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["KA2"], (qq[#]^2 - qq[#]^-2) G3[#]] > 10^-20 &]];
Module[{wb = Table[kA1num[h, -Log[4] - I Pi], {h, Take[hs, 2]}]},
  ctrl["wrong lift: K_A1 with log lambda = log(s/4) - i pi misses the closed form by > 1e-20", AllTrue[Range[2], relErr[wb[[#]], cfL["KA1"][hs[[#]]]] > 10^-20 &]]];
ctrl["the outward prefactor (q^2 - 1) G1 for the inward K_A1^in misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["KA1in"], (qq[#]^2 - 1) G1[#]] > 10^-20 &]];
ctrl["a wrong power of q: P_A2[v2] against G2 misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["PA2_2"], G2[#]] > 10^-20 &]];
Global`pkgPut[<|"note" -> "agent a2, a2-quad-a12 SET " <> set <> ": quadrature of E6's A1/A2 corner integrals (keys as cfL in a2-lib.wl).", "hs" -> hs, "res" -> res|>,
  a2Dir <> "data/a2-quad-a12-set" <> set <> ".m"];
Print["  wrote data/a2-quad-a12-set", set, ".m"];
summaryExit[];
