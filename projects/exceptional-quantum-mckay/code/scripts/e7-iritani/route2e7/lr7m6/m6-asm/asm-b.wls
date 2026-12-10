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
(* asm-b.wls -- agent m6-asm (E7 Iritani form, workflow 6: the assembly of the main theorem), 8 Oct 2026.
   NUMERICAL SANITY ONLY (no step of any proof uses it): the assembled matrices evaluated at sample points of Omega with
   80-digit arithmetic, nu = 1, z = 2/h.
     N1  the reducer of asm-lib.wl against the Gamma-function forms: B Gamma_X = F OP, (R M) Gamma_Z D = F LR, and the framing
         isometry of Z, at h1 = -1/50 - i/3;
     N2  U1 := (R M)^{-1} B (that is A B with A^{-1} = R M) against U2 := Gamma_Z ch_Z M_K (Gamma_X ch_X)^{-1}, and U_K := (Gamma_Z ch_Z)^{-1}
         U1 Gamma_X ch_X against M_K, at h1, h2 = -3/10 + i/7, h4 = -7/10 - i/5;
     N3  U2(-z)^T eta_Z U2(z) = eta_X and U2(-z)^T eta_Z U1(z) = eta_X at h1, h2, h4;
     N4  the odd quarter h = -1/4 (a point of Omega where the framings are singular): U1 is finite there, and U2(-1/4 + d), d = 10^-20,
         agrees with U1(-1/4) to O(d) although its factors are of size 1/d.
   Tolerances fixed before the run: 1e-45 (row-relative) at the generic points; 1e-12 at the odd quarter.  Nothing is written. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "asm-lib.wl"}]];
Print["asm-b.wls  ", DateString[], "   Mathematica ", $VersionNumber, "   NUMERICAL SANITY ONLY"];

section["N0  inputs and the exact objects (as asm-a.wls)"];
inFiles = {
   {asmE7M6 <> "/m6-B/data/B.m", "d317517b805a9b6555bfd9adf52b5866cad517a64d22ae534399d17285faf4f3"},
   {asmE7M6 <> "/m6-K/data/K.m", "4706fe88e4fda103bf76d124c9234690c8b9d717ee3a51646075d46009b86f61"},
   {asmRoute <> "/lr7d4/d12/data/d12.m", "cbfc89bc73a55060bdacdb70486ca9b4075e47207a532704109ddd17a2266cb8"},
   {asmRoute <> "/rE7/data/e7-R.m", "ebd6f9a653b7f3f1972509258d4e9f13ae4a3e00d1b13a5037d3e420b2918af0"},
   {asmProj <> "/work/eki/data/e7lg-frame.m", "81c03ae3865ecbe7fffc70efa35bd693a9927609e37fe6e316ab1585a4fe4cdb"},
   {asmRoute <> "/lr7/p2/data/e7k1x-result.m", "d81a5dbb51334d978f2d6c38dfd6e190ecdb064fc6d79a54608e078f7cd2f79d"}};
chk["N0: the six input files have the sha256 of asm-a.wls S0", AllTrue[inFiles, asmHash[#[[1]]] === #[[2]] &]];
B6 = Global`pkgGet[inFiles[[1, 1]]]; K6 = Global`pkgGet[inFiles[[2, 1]]]; d12 = Global`pkgGet[inFiles[[3, 1]]]; eR = Global`pkgGet[inFiles[[4, 1]]]; fr = Global`pkgGet[inFiles[[5, 1]]];
mk = Global`pkgGet[inFiles[[6, 1]]];
Rm = eR["R"] /. qQ -> q; Mm = cvD[d12["M"]]; RM = Rm.Mm;
Bmat = normG[cvF["BofNuZ" /. B6]];
GammaX = cvF["GammaX" /. fr]; GammaZ = cvF["GammaZ" /. fr]; chZ = cvF["chZ" /. fr]; chX = "chX" /. K6;
etaX = "etaX" /. fr; etaZ = "etaZ" /. fr; chiZ = "chiZ" /. fr; MK = "MK" /. mk;
Dm = DiagonalMatrix[{1, 1, 1, 1, 1, 1, 1, Pi hh/(2 nu)}]; chZq = Together[Inverse[Dm].chZ];
Fz = Pi^2 hh/(2 nu Gamma[-hh]); cz = -Pi^2 hh^2/(nu^2 q);
OPm = redMatrix[Bmat.GammaX, 1/Fz]; LRm = redMatrix[RM.GammaZ.Dm, 1/Fz];
chk["N0: the reductions of asm-a.wls S4 recomputed (no refusal)", failedCount[OPm] == 0 && failedCount[LRm] == 0];

wp = 80;
numAt[expr_, hv_] := N[((expr /. {nu -> 1, zt -> Exp[I Pi/4]}) /. q -> Exp[I Pi hh]) /. hh -> hv, wp];
rowRel[d_, ref_] := Max[Table[Max[Abs[d[[i]]]]/Max[Abs[ref[[i]]], 10^-300], {i, Length[ref]}]];
(* one-line number format (run 1 used ScientificForm, which printed over two lines; the criteria are unchanged) *)
sci[x_] := Module[{y = N[x], e},
   If[y == 0, "0 (to " <> ToString[Round[Accuracy[x]]] <> " digits)",
    e = Floor[Log10[Abs[y]]]; ToString[NumberForm[N[Abs[y]/10^e], {3, 2}]] <> "e" <> ToString[e]]];
h1 = -1/50 - I/3; h2 = -3/10 + I/7; h4 = -7/10 - I/5;
flip[x_] := x /. {hh -> -hh, q -> 1/q};

section["N1  the reducer against the Gamma-function forms at h1 = -1/50 - i/3"];
d1 = rowRel[numAt[Bmat.GammaX, h1] - numAt[Fz OPm, h1], numAt[Bmat.GammaX, h1]];
chk["N1: B Gamma_X = F OP numerically, row-relative " <> ToString[sci[d1]] <> " < 1e-45", d1 < 10^-45];
d2 = rowRel[numAt[RM.GammaZ.Dm, h1] - numAt[Fz LRm, h1], numAt[RM.GammaZ.Dm, h1]];
chk["N1: (R M) Gamma_Z D = F LR numerically, row-relative " <> ToString[sci[d2]] <> " < 1e-45", d2 < 10^-45];
GZ = GammaZ.chZ;
izN = numAt[Transpose[flip[GZ]].etaZ.GZ, h1]; izE = numAt[cz chiZ, h1];
d3 = rowRel[izN - izE, izE];
chk["N1: (Gamma_Z ch_Z)(-z)^T eta_Z (Gamma_Z ch_Z)(z) = c(z) chi_Z numerically, row-relative " <> ToString[sci[d3]] <> " < 1e-45", d3 < 10^-45];

section["N2, N3  U = A B against Gamma_Z ch_Z M_K (Gamma_X ch_X)^{-1}; U_K; symplecticity"];
uPair[hv_, mkM_] := Module[{fgx = numAt[GammaX, hv].N[chX, wp], fgz = numAt[GammaZ, hv].numAt[chZ, hv], u1, u2},
   u1 = Inverse[numAt[RM, hv]].numAt[Bmat, hv];
   u2 = fgz.numAt[mkM, hv].Inverse[fgx];
   {u1, u2, Inverse[fgz].u1.fgx}];
uMinus[hv_, mkM_] := numAt[GammaZ, -hv].numAt[chZ, -hv].numAt[mkM, -hv].Inverse[numAt[GammaX, -hv].N[chX, wp]];
etaXn = numAt[etaX, h1]; etaZn = numAt[etaZ, h1];
Do[
  {u1, u2, uk} = uPair[hv, MK];
  dU = rowRel[u1 - u2, u2]; dK = rowRel[uk - numAt[MK, hv], numAt[MK, hv]];
  chk["N2: at h = " <> ToString[InputForm[hv]] <> ": (R M)^{-1} B = Gamma_Z ch_Z M_K (Gamma_X ch_X)^{-1}, row-relative " <> ToString[sci[dU]] <> " < 1e-45", dU < 10^-45];
  chk["N2: at h = " <> ToString[InputForm[hv]] <> ": U_K = (Gamma_Z ch_Z)^{-1} U Gamma_X ch_X = M_K, row-relative " <> ToString[sci[dK]] <> " < 1e-45", dK < 10^-45];
  um = uMinus[hv, MK];
  dS1 = Max[Abs[Transpose[um].etaZn.u2 - etaXn]]/Max[Abs[etaXn]];
  dS2 = Max[Abs[Transpose[um].etaZn.u1 - etaXn]]/Max[Abs[etaXn]];
  chk["N3: at h = " <> ToString[InputForm[hv]] <> ": U(-z)^T eta_Z U(z) = eta_X, relative " <> ToString[sci[dS1]] <> " (U2) and " <> ToString[sci[dS2]] <> " (U1 = A B) < 1e-45",
   dS1 < 10^-45 && dS2 < 10^-45],
  {hv, {h1, h2, h4}}];
mkSw = MK[[All, {1, 2, 4, 3, 5, 6, 7, 8}]];
{u1, u2s, uks} = uPair[h1, mkSw];
ctrl["N2: with M_K's columns 2, 2' exchanged, Gamma_Z ch_Z M_K (Gamma_X ch_X)^{-1} is not (R M)^{-1} B (row-relative > 1e-3)", rowRel[u1 - u2s, u2s] > 10^-3];
umSw = uMinus[h1, mkSw];
ctrl["N3: eta_Z without its off-diagonal 1/(2 nu): the symplectic form is not eta_X (> 1e-3)",
  Max[Abs[Transpose[uMinus[h1, MK]].numAt[ReplacePart[etaZ, {{7, 8} -> 0, {8, 7} -> 0}], h1].uPair[h1, MK][[2]] - etaXn]]/Max[Abs[etaXn]] > 10^-3];
ctrl["N2: R(1) in place of R(q): (R(1) M)^{-1} B is not Gamma_Z ch_Z M_K (Gamma_X ch_X)^{-1} (> 1e-3)",
  Module[{v1 = Inverse[numAt[(Rm /. q -> 1).Mm, h1]].numAt[Bmat, h1]}, rowRel[v1 - uPair[h1, MK][[2]], uPair[h1, MK][[2]]] > 10^-3]];

section["N4  the odd quarter h = -1/4: U = A B is finite although the framings are singular there"];
hq = -1/4; dd = 10^-20;
u1q = Inverse[numAt[RM, hq]].numAt[Bmat, hq];
chk["N4: U1 = (R M)^{-1} B at h = -1/4 exactly: finite (all Gamma arguments off the poles), max |U1| = " <> ToString[sci[Max[Abs[u1q]]]],
  AllTrue[Flatten[u1q], NumericQ] && Max[Abs[u1q]] < 10^10];
{u1d, u2d, ukd} = uPair[hq + dd, MK];
bigZ = Max[Abs[numAt[GammaZ, hq + dd]]]; bigX = Max[Abs[numAt[GammaX, hq + dd]]];
chk["N4: at h = -1/4 + 1e-20 the framings are singular: max |Gamma_Z| = " <> ToString[sci[bigZ]] <> " (Gamma(1 + 4h), p6), max |Gamma_X| = " <>
   ToString[sci[bigX]] <> " (Gamma(1/8 + h/2), [8]), both > 1e15", bigZ > 10^15 && bigX > 10^15];
dq1 = rowRel[u2d - u1q, u1q]; dq2 = rowRel[u1d - u1q, u1q];
chk["N4: Gamma_Z ch_Z M_K (Gamma_X ch_X)^{-1} at -1/4 + 1e-20 = U1(-1/4) to " <> ToString[sci[dq1]] <> " < 1e-12 (the singularities cancel; U is holomorphic at -1/4)",
  dq1 < 10^-12];
chk["N4: U1 is continuous there: U1(-1/4 + 1e-20) - U1(-1/4) row-relative " <> ToString[sci[dq2]] <> " < 1e-12", dq2 < 10^-12];
ctrl["N4: the factor Gamma_Z ch_Z M_K alone is not finite at -1/4 + 1e-20 (max > 1e15): the cancellation is real",
  Max[Abs[numAt[GammaZ, hq + dd].numAt[chZ, hq + dd].numAt[MK, hq + dd]]] > 10^15];

summaryExit[];
