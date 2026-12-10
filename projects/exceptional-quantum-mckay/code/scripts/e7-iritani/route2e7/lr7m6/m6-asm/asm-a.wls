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
(* asm-a.wls -- agent m6-asm (E7 Iritani form, workflow 6: the assembly of the main theorem), 8 Oct 2026.
   EXACT machine check of the assembled E7 main theorem (the E7 analogue of thm:E6Imain), from the exact objects of the chain:
     S0  inputs and their sha256;
     S1  conventions: orders of rays, sectors, points, representations; R, M_K, ch_X, ch_Z = D chZq, eta, chi, c(z) across the files;
     S2  the large-radius output: R(q) M(h) = A^{-1}_K (the closed corner form) in all 64 entries;
     S3  the orbifold side: B of m6-B (closed form) = Part B's Beta-integral recipe, 64 entries;
     S4  the Gamma-reflection reductions by this agent's own reducer (asm-lib.wl): B Gamma_X = F OP and (R M) Gamma_Z D = F LR with
         OP, LR rational in q over Q(zeta_8), F = pi^2/(z Gamma(-h)); and the ASSEMBLED IDENTITY
             (R M) Gamma_Z ch_Z M_K = B Gamma_X ch_X,  i.e.  LR chZq M_K = OP ch_X,   64/64;
     S5  U_K COMPUTED from the exact objects: V := ((R M) Gamma_Z ch_Z)^{-1} (B Gamma_X ch_X) = (LR chZq)^{-1} (OP ch_X), solved
         exactly over Q(q); V = M_K;
     S6  V in GL_8(Z[q, 1/q]), det V = -q^43;
     S7  symplecticity of the assembled U: the two framing isometries, the McKay isometry for V, and U(-z)^T eta_Z U(z) = eta_X for
         U = Gamma_Z ch_Z V (Gamma_X ch_X)^{-1}, as exact identities after reduction by c(z) = -4 pi^2/(z^2 q);
     S8  determinants (det B of m6-B and det A^{-1}_K of m6-K against the reduced matrices) and the exceptional sets of Step 2;
     S9  the labelling facts used (classes self-inverse, no Dynkin automorphism of E7);
     S10 the audit of the final logs of the chain (LR7, R_E7, CERT, LR7C1, LR7C23, LR7D4, LR7D5) and of workflow 6 (m6-B, m6-K).
   Every check prints one PASS or FAIL line; controls are false claims that must be refuted.  Nothing is written. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "asm-lib.wl"}]];
Print["asm-a.wls  ", DateString[], "   Mathematica ", $VersionNumber];

(* ======================================================================================================================== *)
section["S0  inputs (read only) and their sha256"];
inFiles = {
   {"B.m (m6-B: the closed form of B)", asmE7M6 <> "/m6-B/data/B.m", "d317517b805a9b6555bfd9adf52b5866cad517a64d22ae534399d17285faf4f3"},
   {"K.m (m6-K: Part K for the main theorem)", asmE7M6 <> "/m6-K/data/K.m", "4706fe88e4fda103bf76d124c9234690c8b9d717ee3a51646075d46009b86f61"},
   {"d12.m (LR7D4/d12: R, M, A^{-1}_pred)", asmRoute <> "/lr7d4/d12/data/d12.m", "cbfc89bc73a55060bdacdb70486ca9b4075e47207a532704109ddd17a2266cb8"},
   {"e7-R.m (R_E7: R from the certified run)", asmRoute <> "/rE7/data/e7-R.m", "ebd6f9a653b7f3f1972509258d4e9f13ae4a3e00d1b13a5037d3e420b2918af0"},
   {"e7lg-k2.m (Part K2: A^{-1}_K closed form)", asmProj <> "/work/eki/data/e7lg-k2.m", "72cc9c05bed2a6f24aae2ce6f66550a7da2eb7d81044993695a3f8738529cbbd"},
   {"e7lg-frame.m (Part K0: framings, pairings)", asmProj <> "/work/eki/data/e7lg-frame.m", "81c03ae3865ecbe7fffc70efa35bd693a9927609e37fe6e316ab1585a4fe4cdb"},
   {"e7k1x-result.m (LR7/p2: exact M_K)", asmRoute <> "/lr7/p2/data/e7k1x-result.m", "d81a5dbb51334d978f2d6c38dfd6e190ecdb064fc6d79a54608e078f7cd2f79d"},
   {"e7lg-rays.m (Part B: rays, insertions, recipe)", asmProj <> "/work/eki/data/e7lg-rays.m", "f4a72d236e8a4a2468ff6ee341dd28d6775cf13085ff335f0945ad2624576c20"},
   {"e7-group-data.m (2O group data)", asmProj <> "/scripts/data/e7/e7-group-data.m", "a9d82bee17787f5bbb5f283b81f245c75bc7ff55d84d9a67e71855c730003380"}};
Do[chk["S0: sha256 of " <> in[[1]] <> " = " <> StringTake[in[[3]], 8] <> "...", asmHash[in[[2]]] === in[[3]]], {in, inFiles}];
ctrl["S0: a wrong expected hash (last hex digit changed) is refused", asmHash[inFiles[[1, 2]]] =!= StringDrop[inFiles[[1, 3]], -1] <> "0"];
B6 = Global`pkgGet[inFiles[[1, 2]]]; K6 = Global`pkgGet[inFiles[[2, 2]]]; d12 = Global`pkgGet[inFiles[[3, 2]]]; eR = Global`pkgGet[inFiles[[4, 2]]]; k2 = Global`pkgGet[inFiles[[5, 2]]];
fr = Global`pkgGet[inFiles[[6, 2]]]; mk = Global`pkgGet[inFiles[[7, 2]]]; rayData = Global`pkgGet[inFiles[[8, 2]]]; gd = Global`pkgGet[inFiles[[9, 2]]];

(* ======================================================================================================================== *)
section["S1  conventions and the common symbols (z = 2 nu/hh, q = e^{i pi hh}, nu symbolic)"];
raysStd = {{4, 0}, {4, 3}, {6, 0}, {6, 6}, {6, 9}, {4, 4}, {4, 1}, {4, 2}};
chk["S1: the ray order {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2} in B.m, K.m, d12.m, e7lg-k2.m and e7lg-rays.m",
  ("rays" /. B6) === raysStd && ("rays" /. K6) === raysStd && d12["rayOrder"] === raysStd && ("rays" /. k2) === raysStd &&
   ("chosen" /. rayData) === raysStd];
ctrl["S1: a permuted ray order is told apart", Reverse[raysStd] =!= d12["rayOrder"]];
secStd = {"1", "-1", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"};
chk["S1: the sector order (1, [-1], [4], [3], [6], [8], [8'], [4']) in B.m, K.m, e7lg-frame.m and the group data",
  ("sectors" /. B6) === secStd && ("classNames" /. K6) === secStd && ("classNames" /. fr) === secStd && ("classNames" /. gd) === secStd];
ptStd = {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"};
chk["S1: the localised basis (E2&E1, p1, E4&E5, E5&E6, p6, p7, 1_C, omega_C) in d12.m, e7lg-k2.m, e7lg-frame.m, e7k1x-result.m, K.m",
  d12["columnOrder"] === Join[ptStd, {"1_C", "omega_C"}] && ("ptNames" /. k2) === ptStd && ("ptNames" /. fr) === ptStd &&
   ("ptNames" /. mk) === ptStd && ("ptNames" /. K6) === ptStd];
irrStd = {"1", "1'", "2", "2'", "2''", "3", "3'", "4"};
chk["S1: the representations (1, 1', 2, 2', 2'', 3, 3', 4) in e7lg-frame.m, e7k1x-result.m, K.m and the group data",
  ("irrNames" /. fr) === irrStd && ("irrNames" /. mk) === irrStd && ("irrNames" /. K6) === irrStd && ("irrNames" /. gd) === irrStd];
wtStd = {{-2, 4}, {-4, 6}, {-2, 4}, {-4, 6}, {-6, 8}, {-2, 4}};
chk["S1: the tangent weights/nu at the six points in e7lg-frame.m, e7lg-k2.m and K.m",
  ("wts" /. fr) === wtStd && ("wts" /. k2) === wtStd && ("weights" /. K6) === wtStd];
agesStd = ("ages" /. gd);
chk["S1: the ages (f1, f2) of B.m and K.m are those of the group data; f1 + f2 = 1 on the seven twisted sectors (all ages 1)",
  ("ages" /. B6) === agesStd && ("ages" /. K6) === agesStd && AllTrue[Rest[agesStd], Total[#] == 1 &]];
Rm = eR["R"] /. qQ -> q;
chk["S1: R of e7-R.m (the certified run; qQ -> q) = R of d12.m, and det R = 16 q^22",
  Expand[Rm - d12["R"]] === ConstantArray[0, {8, 8}] && Expand[Det[Rm]] === 16 q^22];
MK = "MK" /. mk;
chk["S1: M_K of e7k1x-result.m (exact clusters, LR7/p2) = M_K of K.m", Together[MK - ("MK" /. K6)] === ConstantArray[0, {8, 8}]];
chX = "chX" /. K6;
chk["S1: ch_X of K.m (with Sqrt[2]) = ch_X of e7lg-frame.m (roots of unity), exactly (RootReduce)",
  AllTrue[Flatten[RootReduce[("chX" /. fr) - chX]], # === 0 &]];
GammaX = cvF["GammaX" /. fr]; GammaZ = cvF["GammaZ" /. fr]; chZ = cvF["chZ" /. fr];
etaX = "etaX" /. fr; etaZ = "etaZ" /. fr; chiX = "chiX" /. fr; chiZ = "chiZ" /. fr;
Dm = DiagonalMatrix[{1, 1, 1, 1, 1, 1, 1, Pi hh/(2 nu)}];      (* D = diag(1,...,1, pi/z) *)
chZq = Together[Inverse[Dm].chZ];
chk["S1: ch_Z = D chZq with chZq = chZq of K.m, free of pi, hh, nu (entries in Q(i)[q, 1/q])",
  Together[chZq - ("chZq" /. K6)] === ConstantArray[0, {8, 8}] && FreeQ[chZq, Pi | hh | nu | E]];
chk["S1: eta_X, eta_Z, chi_X, chi_Z of e7lg-frame.m = those of K.m (exact)",
  Together[etaX - ("etaX" /. K6)] === ConstantArray[0, {8, 8}] && Together[etaZ - ("etaZ" /. K6)] === ConstantArray[0, {8, 8}] &&
   Together[chiX - ("chiX" /. K6)] === ConstantArray[0, {8, 8}] && Together[chiZ - ("chiZ" /. K6)] === ConstantArray[0, {8, 8}]];
cz = -Pi^2 hh^2/(nu^2 q);       (* c(z) = -4 pi^2/(z^2 q) at z = 2 nu/hh *)
chk["S1: c(z) of K.m at z = 2 nu/hh is -pi^2 hh^2/(nu^2 q)", Together[(("cz" /. K6) /. z -> 2 nu/hh) - cz] === 0];
Fz = Pi^2 hh/(2 nu Gamma[-hh]);  normF = 1/Fz;                  (* F = pi^2/(z Gamma(-h)) *)
chk["S1: the converted framing matrices contain only Gamma, HarmonicNumber, Pi, hh, nu, q (no z, no exponential)",
  FreeQ[{GammaX, GammaZ, chZ}, z | E] && Union[Cases[{GammaX, GammaZ, chZ}, _Symbol, Infinity]] === Sort[{hh, nu, q, Pi}]];
note["Gamma_X = diag ", InputForm[Diagonal[GammaX]]];
note["Gamma_Z (diagonal) = ", InputForm[Diagonal[GammaZ]], ";  (omega_C, 1_C) entry ", InputForm[GammaZ[[8, 7]]]];

(* ======================================================================================================================== *)
section["S2  the large-radius output: R(q) M(h) = A^{-1}_K (the closed corner form of e7lg-k2.m), 64 entries"];
Mm = cvD[d12["M"]]; AinvK = cvD["AinvClosed" /. k2]; AinvD12 = cvD[d12["AinvPred"]];
RM = Rm.Mm;
dRM = Expand[RM - AinvK];
chk["S2: R M = A^{-1}_K in all 64 entries (Gamma, HarmonicNumber, pi, nu, hh, q as independent symbols)",
  Count[Flatten[dRM], 0] == 64];
chk["S2: A^{-1}_K of e7lg-k2.m = A^{-1}_pred of d12.m (64 entries)", Count[Flatten[Expand[AinvK - AinvD12]], 0] == 64];
chk["S2: the special functions of A^{-1}_K are Gamma(c h) (c in {-4,-3,-2,-1,1,2,3}) and H_{-1-h} only",
  Union[Cases[AinvK, Gamma[y_] :> Expand[y/hh], Infinity]] === {-4, -3, -2, -1, 1, 2, 3} &&
   Union[Cases[AinvK, HarmonicNumber[y_] :> y, Infinity]] === {-1 - hh}];
ctrl["S2: R with the rows of {4,0} and {6,0} exchanged gives R M != A^{-1}_K",
  Count[Flatten[Expand[Rm[[{3, 2, 1, 4, 5, 6, 7, 8}]].Mm - AinvK]], 0] < 64];
ctrl["S2: M with one Laurent coefficient changed (M[1,1] times q) gives R M != A^{-1}_K",
  Count[Flatten[Expand[Rm.ReplacePart[Mm, {1, 1} -> q Mm[[1, 1]]] - AinvK]], 0] < 64];

(* ======================================================================================================================== *)
section["S3  the orbifold side: B of m6-B (closed form) = Part B's Beta-integral recipe"];
Bmat = normG[cvF["BofNuZ" /. B6]]; BmatH = normG[cvB["BofHbarZ" /. B6]];
chk["S3: B.m's BofNuZ (nu, z) and BofHbarZ (hbar, z) agree at hbar = 2 nu/z (64 entries)",
  Count[Flatten[Expand[Bmat - BmatH]], 0] == 64];
iotaB = "iotaB" /. rayData;
gG[s_, b_] := Gamma[Expand[(s + b)/2]] Gamma[Expand[(s - b)/2]]/(2 Gamma[s]);
recipeRow[{k_, m_}] := Module[{io = k /. iotaB, row, ph},
   ph[n_] := If[IntegerQ[4 n m/k], zt^(4 n m/k), $Failed];
   row = Join[{q^m gG[-hh, 0]/(k (2 nu/hh))},
     Table[hh (-1)^m q^m Sum[nk[[2]] ph[nk[[1]]] gG[1 - hh, nk[[1]]/k], {nk, io[[c]]}]/k, {c, 1, 7}]];
   row /. Gamma[1 - hh] -> -hh Gamma[-hh]];
recipe = normG[recipeRow /@ raysStd];
chk["S3: the recipe needs only roots of unity in Q(zeta_8) for the eight rays", FreeQ[recipe, $Failed]];
dRec = recipe - Bmat;
chk["S3: recipe = closed form of m6-B in all 64 entries (Gamma symbols independent; coefficients reduced modulo Phi_8)",
  AllTrue[Flatten[dRec], zeroQgen]];
chk["S3: non-vacuity: the numbers of nonzero entries per column of B are (8, 8, 3, 3, 3, 4, 4, 2)",
  Table[Count[Bmat[[All, c]], x_ /; x =!= 0], {c, 8}] === {8, 8, 3, 3, 3, 4, 4, 2}];
ctrl["S3: the closed form with the columns [8] and [8'] exchanged differs from the recipe",
  ! AllTrue[Flatten[recipe - Bmat[[All, {1, 2, 3, 4, 5, 7, 6, 8}]]], zeroQgen]];

(* ======================================================================================================================== *)
section["S4  the reductions (own reducer, field Q(zeta_8)(q)) and the assembled identity (R M) Gamma_Z ch_Z M_K = B Gamma_X ch_X"];
ut1 = redFull[Gamma[-hh/2]^2 Gamma[1 + hh/2]^2, 1/Pi^2];
chk["S4: reducer unit test (by hand: Gamma(-h/2) Gamma(1 + h/2) = -pi/sin(pi h/2), sin^2(pi h/2) = -(q - 1)^2/(4q)): Gamma(-h/2)^2 Gamma(1 + h/2)^2/pi^2 = -4q/(q - 1)^2",
  ut1 =!= $Failed && zeroQ[ut1 + 4 q/(q - 1)^2]];
ctrl["S4: reducer unit test, wrong value +4q/(q - 1)^2 refuted", ut1 =!= $Failed && ! zeroQ[ut1 - 4 q/(q - 1)^2]];
ut2 = redFull[Gamma[-hh] Gamma[1 + hh] (HarmonicNumber[-1 - hh] - HarmonicNumber[hh]), 1/Pi^2];
chk["S4: reducer unit test (by hand: H_{-1-h} - H_h = pi cot(pi h)): Gamma(-h) Gamma(1 + h) (H_{-1-h} - H_h)/pi^2 = -cot(pi h)/sin(pi h) = 2q(q^2 + 1)/(q^2 - 1)^2",
  ut2 =!= $Failed && zeroQ[ut2 - 2 q (q^2 + 1)/(q^2 - 1)^2]];
ctrl["S4: the pairing search refuses sin pi(1/8 - h/2) sin pi(1/6 - h/2) (no pairing keeps the cosines in Q(zeta_8))",
  trigToQ[Csc[Pi (1/8 - hh/2)] Csc[Pi (1/6 - hh/2)]] === $Failed];
ctrl["S4: the Gamma pairing refuses Gamma(1/8 - h/2) Gamma(1/6 + h/2) (no reflection pair)", pairGammas[Gamma[1/8 - hh/2] Gamma[1/6 + hh/2]] === $Failed];
BG = Bmat.GammaX;
OPm = redMatrix[BG, normF];
chk["S4: every entry of B Gamma_X reduces: its Gamma factors pair off under (G), and B Gamma_X = F OP with OP rational in q",
  failedCount[OPm] == 0];
OPk = "OPside" /. K6;
chk["S4: OP = (B Gamma_X)/F equals m6-K's OPside (64 entries; m6-K's routes used Phi_24 and Phi_48, this one Phi_8)",
  matZeroQ[OPm - OPk]];
xiP = "XiPrime" /. K6; chiV = "chiV" /. K6;
opHand = Table[(-2 q^(raysStd[[r, 2]] + 1)/raysStd[[r, 1]]) xiP[[r, c]]/(q^2 - chiV[[c]] q + 1), {r, 8}, {c, 8}];
chk["S4: the E7 eq:E6IOPside in q-form: (B Gamma_X)_{r,c} = F (-2 q^{m+1}/k) Xi'_{r,c}/(q^2 - chi_V(g_c) q + 1), 64 entries",
  matZeroQ[OPm - opHand]];
chk["S4: chi_V(g_c) = 2 cos(2 pi f1(c)) for the eight sectors (the character of the natural representation 2)",
  AllTrue[Range[8], RootReduce[chiV[[#]] - 2 Cos[2 Pi agesStd[[#, 1]]]] === 0 &]];
RMGD = RM.GammaZ.Dm;
LRm = redMatrix[RMGD, normF];
chk["S4: every entry of (R M) Gamma_Z D reduces (Gamma pairs, H_{-1-h} - H_h = pi cot(pi h), the harmonic numbers cancel): (R M) Gamma_Z D = F LR",
  failedCount[LRm] == 0];
chk["S4: LR = ((R M) Gamma_Z D)/F equals m6-K's LRside, computed there from A^{-1}_K (64 entries)", matZeroQ[LRm - ("LRside" /. K6)]];
lhsId = LRm.chZq.MK; rhsId = OPm.chX;
idOK = Table[zeroQ[lhsId[[i, j]] - rhsId[[i, j]]], {i, 8}, {j, 8}];
chk["S4: THE ASSEMBLED IDENTITY (R M) Gamma_Z ch_Z M_K = B Gamma_X ch_X: LR chZq M_K = OP ch_X in all 64 entries",
  Count[Flatten[idOK], True] == 64];
chk["S4: non-vacuity: all 64 entries of OP ch_X are nonzero", Count[Flatten[Map[zeroQ, rhsId, {2}]], True] == 0];
galFix[x_, ks_] := Module[{t = toW[x]}, AllTrue[ks, zeroQ[t - (t /. zt -> zt^#)] &]];
chk["S4: fields: OP lies in Q(sqrt2)(q) (fixed by zt -> zt^7), LR in Q(i)(q) (fixed by zt -> zt^5), both sides of the identity in Q(q)",
  AllTrue[Flatten[OPm], galFix[#, {7}] &] && AllTrue[Flatten[LRm], galFix[#, {5}] &] && AllTrue[Flatten[rhsId], galFix[#, {3, 5, 7}] &]];
chk["S4: OP is not in Q(q): its [8] column is moved by zt -> zt^3", ! AllTrue[OPm[[All, 6]], galFix[#, {3}] &]];
gxSw = ReplacePart[GammaX, {{6, 6} -> GammaX[[7, 7]], {7, 7} -> GammaX[[6, 6]]}];
ctrl["S4: Gamma_X with the Gamma factors of [8] and [8'] exchanged: the reducer REFUSES the columns [8], [8'] (no reflection pairs)",
  failedCount[redMatrix[Bmat[[All, {6, 7}]].gxSw[[{6, 7}, {6, 7}]], normF]] > 0];
gzNoH = ReplacePart[GammaZ, {8, 7} -> 0];
ctrl["S4: Gamma_Z without its harmonic entry: the harmonic numbers do not cancel in the column 1_C (the reduction fails)",
  failedCount[redMatrix[RM.gzNoH.Dm[[All, {7}]], normF]] > 0];
ctrl["S4: M_K with the columns 2 and 2' exchanged breaks the identity",
  ! matZeroQ[LRm.chZq.MK[[All, {1, 2, 4, 3, 5, 6, 7, 8}]] - rhsId]];
R1 = Rm /. q -> 1;
LR1 = redMatrix[R1.Mm.GammaZ.Dm, normF];
ctrl["S4: R(1) (the powers of q of R dropped) in place of R(q) breaks the identity", failedCount[LR1] > 0 || ! matZeroQ[LR1.chZq.MK - rhsId]];
ctrl["S4: chZq with its omega_C entry 2i replaced by 2 breaks the identity",
  ! matZeroQ[LRm.ReplacePart[chZq, {8, 3} -> 2 chZq[[8, 3]]/(2 I)].MK - rhsId]];
note["example (ray {4,0}, rho = 1): OP ch_X = ", InputForm[Factor[toQq[rhsId[[1, 1]]]]]];

(* ======================================================================================================================== *)
section["S5  U_K computed from the exact objects: V := ((R M) Gamma_Z ch_Z)^{-1} (B Gamma_X ch_X) = (LR chZq)^{-1} (OP ch_X)"];
Pq = Map[toQq, LRm.chZq, {2}]; Qq = Map[toQq, rhsId, {2}];
chk["S5: P := LR chZq and Q := OP ch_X lie in Q(q) entrywise (canonical forms by the norm of the denominators)",
  failedCount[Pq] == 0 && failedCount[Qq] == 0];
detP = Together[Det[Pq]];
chk["S5: det P != 0 (P invertible over Q(q))", detP =!= 0];
Vm = Together[LinearSolve[Pq, Qq]];
chk["S5: U_K = V = M_K EXACTLY: the solution of P V = Q over Q(q) equals the McKay matrix in all 64 entries",
  Together[Vm - MK] === ConstantArray[0, {8, 8}]];
chk["S5: P M_K = Q over Q(q) (the identity once more, in the Q(q)-forms)", Together[Pq.MK - Qq] === ConstantArray[0, {8, 8}]];
Rp = ReplacePart[Rm, {2, 3} -> q^4];
LRp = redMatrix[Rp.Mm.GammaZ.Dm, normF];
ctrl["S5: with one entry of R perturbed (R[{4,3}, 2] = q^2 -> q^4) the solution V is not M_K", failedCount[LRp] > 0 || ! matZeroQ[LRp.chZq.MK - rhsId]];

(* ======================================================================================================================== *)
section["S6  U_K in GL_8(Z[q, 1/q]), det U_K = -q^43"];
chk["S6: every entry of V is a Laurent polynomial in q with integer coefficients", AllTrue[Flatten[Vm], lpQ]];
chk["S6: det V = -q^43", Together[Det[Vm]] === -q^43];
Vinv = Together[Inverse[Vm]];
chk["S6: V^{-1} has integer Laurent polynomial entries, so V lies in GL_8(Z[q, 1/q])", AllTrue[Flatten[Vinv], lpQ]];
chk["S6: det Q = det P det M_K (the determinant of the identity)", Together[Det[Qq] - detP Det[MK]] === 0];
chk["S6: classical limit: V(1) sends O_rho to O(phi_{k(rho)}) + (dim rho - 1) O_Z (rho != 1) and O_1 to O_Z (Gonzalez-Sprinberg-Verdier)",
  Module[{v1 = Vm /. q -> 1, dims = ("dims" /. gd), nc = ("nodeChar" /. gd)},
   v1[[All, 1]] === UnitVector[8, 8] &&
    AllTrue[Range[2, 8], (v1[[All, #]] === (UnitVector[8, First[FirstPosition[nc, #]]] + (dims[[#]] - 1) UnitVector[8, 8])) &]]];
ctrl["S6: M_K with its entry (O_Z, O_1) changed from 1 to q has det -q^44, not -q^43", Together[Det[ReplacePart[MK, {8, 1} -> q]]] =!= -q^43];

(* ======================================================================================================================== *)
section["S7  symplecticity: the framing isometries, the McKay isometry for V, and U(-z)^T eta_Z U(z) = eta_X"];
flip[x_] := x /. {hh -> -hh, q -> 1/q};          (* z -> -z at fixed nu *)
GZ = GammaZ.chZ; GX = GammaX.chX;
IZ = redMatrix[Transpose[flip[GZ]].etaZ.GZ, 1/cz];
chk["S7: (Gamma_Z ch_Z)(-z)^T eta_Z (Gamma_Z ch_Z)(z) = c(z) chi_Z: every entry reduces, and the value is chi_Z (64 entries)",
  failedCount[IZ] == 0 && matZeroQ[IZ - chiZ]];
IX = redMatrix[Transpose[flip[GX]].etaX.GX, 1/cz];
chk["S7: (Gamma_X ch_X)(-z)^T eta_X (Gamma_X ch_X)(z) = c(z) chi_X (64 entries)", failedCount[IX] == 0 && matZeroQ[IX - chiX]];
chk["S7: the McKay isometry for the computed V: V(1/q)^T chi_Z V(q) = chi_X (64 entries)",
  Together[Transpose[Vm /. q -> 1/q].chiZ.Vm - chiX] === ConstantArray[0, {8, 8}]];
chXinv = Inverse[chX];
Ym = GammaZ.Expand[chZ.Vm.chXinv];                 (* U = Y Gamma_X^{-1}, Y := Gamma_Z ch_Z V ch_X^{-1} *)
SY = redMatrix[Transpose[flip[Ym]].etaZ.Ym, 1/cz];
GXd = redMatrix[flip[GammaX].etaX.GammaX, 1/cz];
chk["S7: Y(-z)^T eta_Z Y(z) and Gamma_X(-z) eta_X Gamma_X(z) reduce (both are c(z) times rational matrices)",
  failedCount[SY] == 0 && failedCount[GXd] == 0];
chk["S7: U(-z)^T eta_Z U(z) = eta_X for U = Gamma_Z ch_Z V (Gamma_X ch_X)^{-1}: Y(-z)^T eta_Z Y(z) = Gamma_X(-z) eta_X Gamma_X(z), 64 entries",
  matZeroQ[SY - GXd]];
chk["S7: Gamma_X(-z) eta_X Gamma_X(z)/c(z) = diag(1/(48 (1 - 1/q)^2), 1/(|C(g_c)| det(1 - g_c/q))) (diagonal, the class weights)",
  matZeroQ[GXd - DiagonalMatrix[Join[{1/(48 (1 - 1/q)^2)},
      Table[1/(("centOrd" /. gd)[[c]] (1 - chiV[[c]]/q + 1/q^2)), {c, 2, 8}]]]]];
etaZnoOff = ReplacePart[etaZ, {{7, 8} -> 0, {8, 7} -> 0}];
ctrl["S7: eta_Z without its off-diagonal 1/(2 nu) breaks the isometry of Z",
  Module[{r = redMatrix[Transpose[flip[GZ]].etaZnoOff.GZ, 1/cz]}, failedCount[r] > 0 || ! matZeroQ[r - chiZ]]];
ctrl["S7: c(z) without its factor 1/q: the reduced pairing of Z is not chi_Z", ! matZeroQ[q IZ - chiZ]];
ctrl["S7: V(q)^T in place of V(1/q)^T breaks the McKay isometry", Together[Transpose[Vm].chiZ.Vm - chiX] =!= ConstantArray[0, {8, 8}]];
Ysw = GammaZ.Expand[chZ.MK[[All, {1, 2, 4, 3, 5, 6, 7, 8}]].chXinv];
ctrl["S7: U built from M_K with the columns 2, 2' exchanged is not symplectic",
  Module[{r = redMatrix[Transpose[flip[Ysw]].etaZ.Ysw, 1/cz]}, failedCount[r] > 0 || ! matZeroQ[r - GXd]]];

(* ======================================================================================================================== *)
section["S8  determinants (m6-B's det B, m6-K's det A^{-1}_K) against the reduced matrices; the exceptional sets of Step 2"];
detChZq = Together[Det[chZq]];
pzK = "PZ" /. K6;
chk["S8: det chZq = 2i PZ(q), PZ = q^-116 (q-1)^6 (q+1)^6 (q^2+1)^2 (q^2+q+1)(q^2-q+1), so det ch_Z = (2 pi i/z) PZ",
  Together[detChZq - 2 I pzK] === 0 && Together[pzK - q^-116 (q - 1)^6 (q + 1)^6 (q^2 + 1)^2 (q^2 + q + 1) (q^2 - q + 1)] === 0];
chk["S8: det ch_X = 9216 sqrt2 (and its square is prod_c |C(g_c)| = 2^21 3^4)",
  RootReduce[Det[chX] - 9216 Sqrt[2]] === 0 && (Times @@ ("centOrd" /. gd)) == 2^21 3^4 && 9216^2 2 == 2^21 3^4];
detBc = normG[cvB["detB" /. B6]];
detGX = Times @@ Diagonal[GammaX];
rB = redFull[detBc detGX Det[chX], 1/Fz^8];
chk["S8: m6-B's closed det B: det(B) det(Gamma_X ch_X) = F^8 det Q (the reducer pairs all 32 Gamma factors)",
  rB =!= $Failed && zeroQ[rB - Together[Det[Qq]]]];
pa = "PA" /. K6;
detAKc = (2 Pi I/(2 nu/hh)) pa Product[Gamma[-wtStd[[p, 1]] hh/2] Gamma[-wtStd[[p, 2]] hh/2], {p, 6}]/((2 nu/hh)^6 Gamma[-hh]^6);
detGZ = Times @@ Diagonal[GammaZ];
chk["S8: Gamma_Z is block lower-triangular, so det Gamma_Z is the product of its diagonal", UpperTriangularize[GammaZ, 1] === ConstantArray[0, {8, 8}]];
rA = redFull[detAKc detGZ (Pi hh/(2 nu)) detChZq, 1/Fz^8];
chk["S8: m6-K's det A^{-1}_K = (2 pi i/z) PA prod_p Gamma(-a1 h/2) Gamma(-a2 h/2)/(z^6 Gamma(-h)^6): det(A^{-1}_K) det(Gamma_Z ch_Z) = F^8 det P",
  rA =!= $Failed && zeroQ[rA - detP]];
chk["S8: PA = -16 q^78 (q-1)^6 (q+1)^6 (q^2+1)^2 (q^2+q+1)(q^2-q+1)",
  Together[pa + 16 q^78 (q - 1)^6 (q + 1)^6 (q^2 + 1)^2 (q^2 + q + 1) (q^2 - q + 1)] === 0];
ctrl["S8: a wrong PA (a factor q^2 + 1 dropped) fails the determinant identity",
  Module[{r = redFull[(detAKc/(q^2 + 1)) detGZ (Pi hh/(2 nu)) detChZq, 1/Fz^8]}, r === $Failed || ! zeroQ[r - detP]]];
(* the poles of the framing matrices in Re h < 0, on the window [-6, 0) *)
polesOfArg[y_, lo_] := Module[{a, b}, {a, b} = affAB[y];
   If[b == 0, {}, Select[Table[(-n - a)/b, {n, 0, Ceiling[Abs[6 b]] + Ceiling[Abs[a]] + 2}], lo <= # < 0 &]]];
gArgs[m_] := Union[Cases[m, Gamma[y_] :> Expand[y], Infinity]];
hPoles = Select[Table[-1 - n, {n, 0, 6}], -6 <= # < 0 &];     (* H_h = psi(1 + h) + gamma *)
poleSet[gx_, gz_] := Union[Flatten[{polesOfArg[#, -6] & /@ gArgs[Diagonal[gx]], polesOfArg[#, -6] & /@ gArgs[Diagonal[gz]], hPoles}]];
win = Range[-72, -1]/12;
SX6 = Select[win, IntegerQ[4 #] || IntegerQ[3 #] &];
PJ6 = Select[win, IntegerQ[2 #] || IntegerQ[3 #] &];
oddQ4 = Select[win, IntegerQ[4 #] && ! IntegerQ[2 #] &];
chk["S8: the poles of Gamma_X and Gamma_Z in [-6, 0) are exactly S_X = -((1/4)Z_{>0} u (1/3)Z_{>0}) there (" <> ToString[Length[SX6]] <> " points)",
  poleSet[GammaX, GammaZ] === SX6];
chk["S8: the zeros of det(ch_Z) in Re h < 0 (q^4 = 1 or q^6 = 1: h in (1/2)Z u (1/3)Z) and P_J lie in S_X; S_X minus P_J = the odd quarters -(2n+1)/4",
  SubsetQ[SX6, PJ6] && Complement[SX6, PJ6] === oddQ4 && Max[SX6] == -1/4 && Max[PJ6] == -1/3];
chk["S8: the identification strip E = {-1/70 < Re h < 0} meets neither S_X nor P_J", Max[SX6] < -1/70 && Max[PJ6] < -1/70];
gxNo8 = ReplacePart[GammaX, {{6, 6} -> GammaX[[3, 3]], {7, 7} -> GammaX[[3, 3]]}];
gzNo6 = ReplacePart[GammaZ, {5, 5} -> GammaZ[[1, 1]]];
note["the odd quarters come from the sectors [8], [8'] (Gamma(1/8 + h/2), ..., Gamma(5/8 + h/2)) and from the point p6 (Gamma(1 + 4h))"];
ctrl["S8: with [8], [8'] given the ages of [4] and p6 the weights of p7, the pole set misses the odd quarters (e.g. -1/4)",
  ! MemberQ[poleSet[gxNo8, gzNo6], -1/4] && poleSet[gxNo8, gzNo6] =!= SX6];
chk["S8: either source alone produces all odd quarters: [8], [8'] in Gamma_X, and p6 in Gamma_Z",
  SubsetQ[poleSet[GammaX, gzNo6], oddQ4] && SubsetQ[poleSet[gxNo8, GammaZ], oddQ4]];

(* ======================================================================================================================== *)
section["S9  the labelling facts used (rmk:E7Ilabelling): self-inverse classes, no Dynkin automorphism"];
chk["S9: every class of 2O is self-inverse (invClass = identity), so rho^* = rho for all eight rho", ("invClass" /. gd) === Range[8]];
cart = "Cart" /. gd;
dynAut = Select[Permutations[Range[7]], cart[[#, #]] === cart &];
chk["S9: the E7 Cartan matrix has no automorphism other than the identity (5040 permutations tested)", dynAut === {Range[7]}];
chk["S9: the nodes E1..E7 carry the characters (2, 3, 4, 3', 2', 1', 2'') (nodeChar)", ("irrNames" /. gd)[[("nodeChar" /. gd)]] === {"2", "3", "4", "3'", "2'", "1'", "2''"}];
ctrl["S9: the A6 sub-diagram (nodes 1..6, a chain) does have the flip (the search is not vacuous)",
  Length[Select[Permutations[Range[6]], cart[[Range[6], Range[6]]][[#, #]] === cart[[Range[6], Range[6]]] &]] == 2];

(* ======================================================================================================================== *)
section["S10  the audit of the final logs of the chain and of workflow 6"];
w5 = asmRoute <> "/lr7d5";
finalLogs = {
   w5 <> "/w5-band/logs/band-a.log", w5 <> "/w5-band/logs/band-b.log", w5 <> "/w5-band/logs/band-c.log",
   w5 <> "/w5-rep/logs/rep-a.log", w5 <> "/w5-rep/logs/rep-b.log", w5 <> "/w5-rep/logs/rep-c.log", w5 <> "/w5-rep/logs/rep-table.log",
   w5 <> "/w5-rest/logs/w5r-a.log", w5 <> "/w5-rest/logs/w5r-b.log", w5 <> "/w5-rest/logs/w5r-c.log", w5 <> "/w5-rest/logs/w5r-d.log",
   w5 <> "/w5-rest/logs/w5r-e.log",
   w5 <> "/w5-split/logs/split-a.log", w5 <> "/w5-split/logs/split-b.log",
   w5 <> "/w5-loc/logs/loc-a.log", w5 <> "/w5-loc/logs/loc-b.log", w5 <> "/w5-loc/logs/loc-c.log",
   w5 <> "/w5-ident/logs/ident-a.log", w5 <> "/w5-ident/logs/ident-b.log", w5 <> "/w5-ident/logs/ident-c.log",
   asmRoute <> "/lr7d4/d12/logs/d12-a-5.log", asmRoute <> "/lr7d4/d12/logs/d12-b-1-n4.log", asmRoute <> "/lr7d4/d12/logs/d12-c-3.log",
   asmRoute <> "/lr7d4/d3-asm/logs/d3asm-a.log", asmRoute <> "/lr7d4/d3-asm/logs/d3asm-b.log",
   asmRoute <> "/lr7c23/c2-link/logs/link-a.log", asmRoute <> "/lr7c23/c3-asm/logs/asm-a.log", asmRoute <> "/lr7c23/c3-asm/logs/asm-b.log",
   asmRoute <> "/lr7c23/c3-asm/logs/asm-c.log",
   asmRoute <> "/lr7c1/c1-asm/logs/asm-a.log", asmRoute <> "/lr7c1/c1-asm/logs/asm-c.log",
   asmRoute <> "/lr7/p1/logs/p1-exact-a-2.log", asmRoute <> "/lr7/p1/logs/p1-exact-b-5.log", asmRoute <> "/lr7/p1/logs/p1-exact-c-2.log",
   asmRoute <> "/lr7/p2/logs/e7k1x-build.log", asmRoute <> "/lr7/p2/logs/e7k1x-charts-pred.log", asmRoute <> "/lr7/p2/logs/e7k1x-charts-all.log",
   asmRoute <> "/lr7/p2/logs/e7k1x-analyse.log", asmRoute <> "/lr7/p2/logs/e7k2x-identity.log",
   asmRoute <> "/lr7/p3/logs/e7-jz-a-4.log", asmRoute <> "/lr7/p3/logs/e7-jz-b-6-n7.log", asmRoute <> "/lr7/p3/logs/e7-jz-c-5.log",
   asmRoute <> "/lr7/p3/logs/e7-jz-d-2-n450.log",
   asmRoute <> "/lr7/a1/logs/e7lr-levi.log", asmRoute <> "/lr7/a1/logs/e7lr-fibre.log", asmRoute <> "/lr7/a1/logs/e7lr-charts.log",
   asmRoute <> "/lr7/a1/logs/e7lr-corners-a.log", asmRoute <> "/lr7/a1/logs/e7lr-corners-b.log",
   asmRoute <> "/lr7/a2/logs/a2-sym.log", asmRoute <> "/lr7/a2/logs/a2-quad-a3-set1.log", asmRoute <> "/lr7/a2/logs/a2-quad-a3-set2.log",
   asmRoute <> "/lr7/a2/logs/a2-quad-a3-set3.log", asmRoute <> "/lr7/a2/logs/a2-quad-a12-set1.log", asmRoute <> "/lr7/a2/logs/a2-quad-a12-set2.log",
   asmRoute <> "/lr7/a2/logs/a2-gapn.log", asmRoute <> "/lr7/a2/logs/a2-plateau.log", asmRoute <> "/lr7/a2/logs/a2-out.log",
   asmRoute <> "/lr7/b/logs/b-geom.log", asmRoute <> "/lr7/b/logs/b-chart.log", asmRoute <> "/lr7/b/logs/b-book-a.log",
   asmRoute <> "/lr7/b/logs/b-book-b.log", asmRoute <> "/lr7/b/logs/b-table.log", asmRoute <> "/lr7/b/logs/b-skel.log",
   asmRoute <> "/lr7/v/logs/v-levi.log", asmRoute <> "/lr7/v/logs/v-a3.log", asmRoute <> "/lr7/v/logs/v-book.log", asmRoute <> "/lr7/v/logs/v-flipcheck.log",
   asmRoute <> "/lr7/v/logs/v-thim-run-t8-A.log", asmRoute <> "/lr7/v/logs/v-thim-run-t8-B.log", asmRoute <> "/lr7/v/logs/v-thim-run-t10-A.log",
   asmRoute <> "/lr7/v/logs/v-thim-run-t10-B.log", asmRoute <> "/lr7/v/logs/v-thim-run-t12-A.log", asmRoute <> "/lr7/v/logs/v-thim-run-t12-B.log",
   asmRoute <> "/lr7/v/logs/v-thim-val-refine-t10-j1.log",
   asmRoute <> "/rE7/logs/e7-orb.log", asmRoute <> "/rE7/logs/e7-sheet-3.log", asmRoute <> "/rE7/logs/e7-basis.log", asmRoute <> "/rE7/logs/e7-R.log",
   asmE7M6 <> "/m6-B/logs/m6B-exact-2.log", asmE7M6 <> "/m6-B/logs/m6B-num-2.log", asmE7M6 <> "/m6-B/logs/m6B-jet-2.log",
   asmE7M6 <> "/m6-K/logs/k-main.log"};
badLogs = Select[finalLogs, ! asmLogOK[#] &];
Do[Print["    ", If[asmLogOK[f], "ok   ", "BAD  "], StringReplace[f, {asmRoute -> "ROUTE", asmE7M6 -> "E7M6"}], "   ", asmLogSummary[f]], {f, finalLogs}];
chk["S10: all " <> ToString[Length[finalLogs]] <> " final logs (the 75 of ident-a's audit, w5-ident's three, m6-B's three, m6-K's) end with ALL CHECKS PASSED and have no FAIL line" <>
   If[badLogs === {}, "", "  (bad: " <> ToString[badLogs] <> ")"], badLogs === {}];
verdict = Global`pkgImport[asmProj <> "/cluster/e7-track-final/results/VERDICT.txt", "Text"];
chk["S10: the certified tracker run (CERT = cluster/e7-track-final) has VERDICT: CERTIFIED (0, 6]", StringStartsQ[verdict, "VERDICT: CERTIFIED (0, 6]"]];
devLogs = {asmE7M6 <> "/m6-B/logs/m6B-jet-1.log", asmE7M6 <> "/m6-K/logs/k-main-run1.log", w5 <> "/w5-ident/logs/ident-b-run1.log",
   asmRoute <> "/lr7d4/d12/logs/d12-a-1.log"};
Do[ctrl["S10: the development log " <> FileNameTake[f] <> " (documented failures) is rejected by the same audit", Global`pkgFileExistsQ[f] && ! asmLogOK[f]], {f, devLogs}];

summaryExit[];
