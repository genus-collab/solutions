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
(* a2-quad-a3.wls SET -- agent a2: quadrature of the DEFINITIONS of the A3 corner integrals (the new corner p6 of E7), against the closed forms.
   Model: v^4 - v^3 - lambda = 0 (lambda = v^3 (v - 1)), lambda* = -27/256 at v = 3/4; G3(h) = Gamma(3h) Gamma(-4h)/Gamma(-h).
   Definitions (REPORT.txt, section 3):
     K_A3     := int_{s=1}^{inf} lambda^h dlog(va/vb),  lambda = -27 s/256, log lambda = log(27 s/256) + i pi (lift 0),
                 va = the root continued from 3/4 with Im va > 0 (selection: Im > 0 and Re > 1/4), vb = conj(va);
     K_A3^in  := FP int_{s=1}^{0} lambda^h dlog(va/vb), same lambda and branch, va in (3/4, 1), vb in (0, 3/4) (the two real roots);
     P_0[v_i] := FP int lambda^h dlog v_i along the gap-0 centre line Im ell = 0 (lambda = sigma > 0, log real), bottom to top, on the sheet
                 v1 (real > 1), v2 (Im > 0), v3 (real < 0), v4 (Im < 0); bottom labels v1 = 1 + lambda + .., v_{j+2} = e^{(ell + i pi(2j+1))/3}(1 + ..).
   FP ends: exact Puiseux series of the model roots, integrated term by term (a2-lib.wl).  Tolerance 1e-30 relative, fixed in advance.
   SET = 1: h in {-1/50 - i, -3/10 + i/5, -3/20 (real)};  SET = 2: h in {-2/5 + 7i/10, -1/8 - 3i/2, -9/20 (real)};
   SET = 3: the convergent definitions outside -1 < Re h < 0: K_A3 at h = -13/10 + 2i/5 and h = 1/10 + i/3 (Re h < 1/4), K_A3^in at
            h = 1/5 + i/2 (Re h > 0, no FP needed), and the derivation steps (bank integrals, Beta integrals) at one h.
   Controls: wrong Gamma factor, wrong lift, the inward prefactor, a wrong power of q, swapped labels v2 <-> v4. *)
$HistoryLength = 0;
a2Dir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
Global`pkgGet[a2Dir <> "a2-lib.wl"];
set = If[Length[$ScriptCommandLine] >= 2, $ScriptCommandLine[[2]], "1"];
Print["a2-quad-a3.wls  SET = ", set, "   ", DateString[]];
Kser = 80;
pyA3top[c_] := Function[{y, ee}, y^4 - ee y^3 - c];          (* T = y/eps, eps = sigma^(-1/4), lambda = c sigma *)
pyA3bot1[c_] := Function[{y, mu}, y^4 - y^3 - c mu^3];        (* T = y (p = 0), mu = sigma^(1/3) *)
pyA3botS[c_] := Function[{y, mu}, mu y^4 - y^3 - c];          (* T = mu y (p = 1) *)
cStar = -27/256; logcStar = Log[27/256] + I Pi;
pickPair[rts_] := {First[SortBy[Select[rts, Im[#] > 0 &], -Re[#] &]], First[SortBy[Select[rts, Im[#] < 0 &], -Re[#] &]]};   (* {va, vb}, s > 1 *)
realPair[rts_] := Sort[Re[Take[SortBy[rts, Abs[Im[#]] &], 2]]];                                                              (* the two real roots, ascending *)
pickGap0[rts_, i_] := Switch[i, 1, Last[realPair[rts]], 3, First[realPair[rts]], 2, First[SortBy[rts, -Im[#] &]], 4, First[SortBy[rts, Im[#] &]]];

(* ---- K_A3 (outward, canonical): s = 1 + u^2 ---- *)
kA3num[h_, logc_: logcStar] := Module[{c = cStar, f, U2 = 16, s2, main, pr2},
   f[u_?NumericQ] := Module[{s = 1 + u^2, p}, p = pickPair[rootsA3[c s]]; Exp[h (logc + Log[s])] (dlA3[p[[1]]] - dlA3[p[[2]]]) c 2 u];
   main = nint[f, {0, 1/8, 1/4, 1/2, 1, 2, 4, 8, U2}];
   s2 = 1 + U2^2; pr2 = pickPair[rootsA3[N[c s2, wp + 20]]];
   main + topTail[h, logc, 4, {{1, pyA3top[c], rootsOfUnityTimes[c, 4], pr2[[1]]}, {-1, pyA3top[c], rootsOfUnityTimes[c, 4], pr2[[2]]}}, 0, s2, Kser]];
(* ---- K_A3^in (inward): s from 1 down to 0;  K^in = -(int_{s1}^{1} + FP int_0^{s1}) ---- *)
kA3inNum[h_] := Module[{c = cStar, logc = logcStar, f, s1 = 1/100, top, bot, rp1},
   f[s_?NumericQ] := Module[{rp = realPair[rootsA3[c s]]}, Exp[h (logc + Log[s])] (dlA3[rp[[2]]] - dlA3[rp[[1]]]) c];
   rp1 = realPair[rootsA3[N[c s1, wp + 20]]];
   bot = bottomFP[h, logc, 3, {{1, 0, pyA3bot1[c], {N[1, 100]}, rp1[[2]]}, {-1, 1, pyA3botS[c], rootsOfUnityTimes[-c, 3], rp1[[1]]}}, 0, s1, Kser];
   top = nint[Function[u, f[1 - u^2] 2 u], {0, 1/4, 1/2, 3/4, 9/10, Sqrt[1 - s1]}];
   -(top + bot)];
(* ---- P_0[v_i] (gap 0): lambda = sigma > 0, log real ---- *)
pA3num[h_, i_] := Module[{c = 1, logc = 0, f, s1 = 1/1000, s2 = 64, bot, mid, T1, T2},
   f[s_?NumericQ] := Exp[h Log[s]] dlA3[pickGap0[rootsA3[s], i]];
   T1 = pickGap0[rootsA3[N[s1, wp + 20]], i]; T2 = pickGap0[rootsA3[N[s2, wp + 20]], i];
   bot = If[i == 1, bottomFP[h, logc, 3, {{1, 0, pyA3bot1[c], {N[1, 100]}, T1}}, 0, s1, Kser],
     bottomFP[h, logc, 3, {{1, 1, pyA3botS[c], rootsOfUnityTimes[-c, 3], T1}}, 0, s1, Kser]];
   mid = nint[f, {s1, 1/100, 1/10, 1/2, 1, 2, 4, 16, s2}];
   bot + mid + topTail[h, logc, 4, {{1, pyA3top[c], rootsOfUnityTimes[c, 4], T2}}, 0, s2, Kser]];

keys = {"KA3", "KA3in", "PA3_1", "PA3_2", "PA3_3", "PA3_4"};
res = <||>;
runAt[h_, ks_] := Module[{t0 = AbsoluteTime[], v = <||>},
   Do[v[k] = Switch[k, "KA3", kA3num[h], "KA3in", kA3inNum[h], "PA3_1", pA3num[h, 1], "PA3_2", pA3num[h, 2], "PA3_3", pA3num[h, 3], "PA3_4", pA3num[h, 4]], {k, ks}];
   res[h] = v;
   Print["  h = ", InputForm[h], "   (", Round[AbsoluteTime[] - t0, 0.1], " s)"];
   Do[Print["     ", StringPadRight[k, 6], " quadrature ", s12[v[k]], "   closed form ", s12[cfL[k][h]], "   rel. error ", sfE[relErr[v[k], cfL[k][h]]],
      "  (tracked precision ", Round[Precision[v[k]]], ")"], {k, Keys[v]}]];

Which[
 set === "1" || set === "2",
 hs = If[set === "1", {-1/50 - I, -3/10 + I/5, -3/20}, {-2/5 + 7 I/10, -1/8 - 3 I/2, -9/20}];
 section["A3 quadrature of the six definitions at h = " <> ToString[InputForm[hs]]];
 Do[runAt[h, keys], {h, hs}];
 Do[chk["SET " <> set <> ": " <> k <> " = " <> ToString[InputForm[cfL[k][hh]]] <> " to 1e-30 at every tested h (tracked precision >= 35)",
    AllTrue[hs, relErr[res[#][k], cfL[k][#]] < 10^-30 && Precision[res[#][k]] >= 35 &]], {k, keys}];
 section["contour relations on the quadrature values"];
 rel = Table[Module[{v = res[h], q = qq[h]},
     {relErr[-(v["PA3_2"] + v["PA3_3"] + v["PA3_4"]), v["PA3_1"]],          (* sum of the four passages = FP of d ell over a line = 0 *)
      relErr[v["KA3"] - v["KA3in"] + v["PA3_4"], v["PA3_1"]],               (* P0[v1] - P0[v4] = K - K^in (slide the gap-0 line up to o_0) *)
      relErr[-(q^2 - 1) v["PA3_1"], v["KA3"]],                              (* hairpin around o_0 on v1: P_1[v1] - P_0[v1] = -K *)
      relErr[q^2 v["PA3_2"] - v["PA3_4"], v["KA3"]],                        (* hairpin around o_0 on v4: P_1[v4] - P_0[v4] = q^2 P0[v2] - P0[v4] = +K *)
      relErr[q^2 v["PA3_3"], v["PA3_2"]]}], {h, hs}];                       (* hairpin on v2: P_1[v2] - P_0[v2] = q^2 P0[v3] - P0[v2] = 0 *)
 Print["  relative residuals {sum P0 = 0, P0[v1] - P0[v4] = K - Kin, (q^2-1) P0[v1] = -K, q^2 P0[v2] - P0[v4] = K, q^2 P0[v3] = P0[v2]}:"];
 Do[Print["    h = ", InputForm[hs[[i]]], ": ", sfE /@ rel[[i]]], {i, Length[hs]}];
 chk["SET " <> set <> ": the five contour relations hold on the quadrature values to 1e-30 at every h", Max[rel] < 10^-30];
 section["controls"];
 ctrl["wrong Gamma factor: K_A3 against (q^4 - q^-2) G2 misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["KA3"], (qq[#]^4 - qq[#]^-2) G2[#]] > 10^-20 &]];
 ctrl["wrong Gamma factor: P0[v3] against Gamma(3h)Gamma(-4h)/Gamma(-2h) misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["PA3_3"], Gamma[3 #] Gamma[-4 #]/Gamma[-2 #]] > 10^-20 &]];
 Module[{wb = Table[kA3num[h, Log[27/256] - I Pi], {h, Take[hs, 2]}]},
  Print["  K_A3 with the other lift log lambda = log(27 s/256) - i pi: rel. miss of the closed form = ", sfE /@ Table[relErr[wb[[i]], cfL["KA3"][hs[[i]]]], {i, 2}]];
  ctrl["wrong lift: K_A3 with log lambda = log(27 s/256) - i pi misses the closed form by > 1e-20", AllTrue[Range[2], relErr[wb[[#]], cfL["KA3"][hs[[#]]]] > 10^-20 &]]];
 ctrl["the inward prefactor (q^4 + q^2 + 1 + q^-2) G3 for the outward K_A3 misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["KA3"], cfL["KA3in"][#]] > 10^-20 &]];
 ctrl["a wrong power of q: P0[v2] against G3 (q^0 instead of q^2) misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["PA3_2"], G3[#]] > 10^-20 &]];
 ctrl["swapped labels v2 <-> v4: P0[v4] against q^2 G3 misses by > 1e-20 at every h", AllTrue[hs, relErr[res[#]["PA3_4"], qq[#]^2 G3[#]] > 10^-20 &]];
 Global`pkgPut[<|"note" -> "agent a2, a2-quad-a3 SET " <> set <> ": quadrature of the A3 corner integrals (definitions in the header) at the listed h; keys as cfL in a2-lib.wl.",
    "hs" -> hs, "res" -> res|>, a2Dir <> "data/a2-quad-a3-set" <> set <> ".m"];
 Print["  wrote data/a2-quad-a3-set", set, ".m"],

 set === "3",
 section["convergent definitions outside -1 < Re h < 0"];
 Module[{hA = -13/10 + 2 I/5, hB = 1/10 + I/3, hC = 1/5 + I/2, vA, vB, vC, vCdirect, f, c = cStar},
  vA = kA3num[hA]; vB = kA3num[hB]; vC = kA3inNum[hC];
  (* K^in at Re h > 0 directly (no FP): substitution s = 1 - u^2 near 1, plain NIntegrate down to 0 (integrable singularity s^(h - 2/3)) *)
  f[s_?NumericQ] := Module[{rp = realPair[rootsA3[c s]]}, Exp[hC (logcStar + Log[s])] (dlA3[rp[[2]]] - dlA3[rp[[1]]]) c];
  vCdirect = -(nint[Function[u, f[1 - u^2] 2 u], {0, 1/4, 1/2, 3/4, 9/10, Sqrt[99/100]}] +
      NIntegrate[f[s], {s, 0, 1/10^6, 1/10^4, 1/100}, WorkingPrecision -> wp, PrecisionGoal -> 30, MaxRecursion -> 80, Method -> "DoubleExponential"]);
  Print["  K_A3(h = ", InputForm[hA], "): quadrature ", s12[vA], ", closed form ", s12[cfL["KA3"][hA]], ", rel. error ", sfE[relErr[vA, cfL["KA3"][hA]]]];
  Print["  K_A3(h = ", InputForm[hB], "): quadrature ", s12[vB], ", closed form ", s12[cfL["KA3"][hB]], ", rel. error ", sfE[relErr[vB, cfL["KA3"][hB]]]];
  Print["  K_A3^in(h = ", InputForm[hC], "): FP quadrature ", s12[vC], ", direct (convergent) ", s12[vCdirect], ", closed form ", s12[cfL["KA3in"][hC]],
   ", rel. errors ", sfE[relErr[vC, cfL["KA3in"][hC]]], ", ", sfE[relErr[vCdirect, cfL["KA3in"][hC]]]];
  chk["SET 3: K_A3 = (q^4 - q^-2) G3 at h = -13/10 + 2i/5 and h = 1/10 + i/3 (the integral converges for Re h < 1/4) to 1e-30",
   relErr[vA, cfL["KA3"][hA]] < 10^-30 && relErr[vB, cfL["KA3"][hB]] < 10^-30];
  chk["SET 3: K_A3^in = (q^4 + q^2 + 1 + q^-2) G3 at h = 1/5 + i/2, both with the FP engine (1e-30) and as a plain convergent integral (1e-25)",
   relErr[vC, cfL["KA3in"][hC]] < 10^-30 && relErr[vCdirect, cfL["KA3in"][hC]] < 10^-25];
  ctrl["K_A3 at h = 1/10 + i/3 against (q^4 - q^-2) G2 misses by > 1e-20", relErr[vB, (qq[hB]^4 - qq[hB]^-2) G2[hB]] > 10^-20]];
 section["the steps of the derivation (one h)"];
 Module[{h0 = -3/10 + I/5, bank, beta1, mid1, fp2, beta2},
  (* step K_A3: the path deformed onto the cut [1, inf): K = q (q^-1 - q) int_1^inf x^{3h-1} (x-1)^h dx *)
  bank = qq[h0] (qq[h0]^-1 - qq[h0]) NIntegrate[x^(3 h0 - 1) (x - 1)^h0, {x, 1, 2, 10, Infinity}, WorkingPrecision -> 50, PrecisionGoal -> 30, MaxRecursion -> 60, Method -> "DoubleExponential"];
  beta1 = N[qq[h0] (qq[h0]^-1 - qq[h0]) Beta[-4 h0, 1 + h0], 50];
  (* step P0[v2]: rotated onto the negative axis, q^2 FP int_0^inf x^{3h-1}(1+x)^h dx: FP int_0^1 = int_0^1 x^{3h-1}((1+x)^h - 1) dx + 1/(3h)
     (valid for Re 3h > -1), int_1^inf numerically *)
  mid1 = NIntegrate[x^(3 h0 - 1) (1 + x)^h0, {x, 1, 10, Infinity}, WorkingPrecision -> 50, PrecisionGoal -> 30, MaxRecursion -> 60, Method -> "DoubleExponential"];
  fp2 = NIntegrate[x^(3 h0 - 1) ((1 + x)^h0 - 1), {x, 0, 1}, WorkingPrecision -> 50, PrecisionGoal -> 30, MaxRecursion -> 60, Method -> "DoubleExponential"] +
    1/(3 h0) + mid1;
  beta2 = N[Beta[3 h0, -4 h0], 50];
  Print["  bank integral vs q(q^-1 - q) B(-4h,1+h): rel. ", sfE[relErr[bank, beta1]], ";  FP int_0^inf x^{3h-1}(1+x)^h vs B(3h,-4h): rel. ", sfE[relErr[fp2, beta2]]];
  chk["SET 3: derivation steps at h = -3/10 + i/5: the bank integral equals q(q^-1 - q) B(-4h,1+h), and FP int_0^inf x^{3h-1}(1+x)^h dx = B(3h,-4h) (1e-25)",
   relErr[bank, beta1] < 10^-25 && relErr[fp2, beta2] < 10^-25 && relErr[beta1, cfL["KA3"][h0]] < 10^-40 && relErr[qq[h0]^2 beta2, cfL["PA3_2"][h0]] < 10^-40]];
 Global`pkgPut[<|"note" -> "agent a2, a2-quad-a3 SET 3", "done" -> True|>, a2Dir <> "data/a2-quad-a3-set3.m"],

 True, Print["FAIL  unknown SET ", set]; Exit[2]];
summaryExit[];
