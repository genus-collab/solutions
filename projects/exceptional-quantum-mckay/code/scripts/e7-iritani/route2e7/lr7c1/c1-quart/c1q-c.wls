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
(* c1q-c.wls -- agent c1-quart (E7 stage C1): NUMERICAL SANITY CHECKS ONLY.  Nothing here is part of the proof (machine and bignum
   floating point; no outward rounding).  At sample times t:
   S1  the fixed point of each wall map, solved by iteration at high precision with the full sigma_i, R_i, lies in the certified polydisc;
   S2  |Log rho_b| <= E_b(t) (the enclosure of data/enc-*.m), and the ratio |Log rho_b|/E_b(t);
   S3  the quartic at the fixed point has the double root predicted by c1q-b (E4&E5: the two smallest roots; E5&E6: the 2nd and 3rd);
   S4  INDEPENDENT of the Levi reduction: the roots of D(.; t) from the tracker's coefficient file (work/route2e7/cert7/tracker/data/e7-coef.m,
       centres of the coefficient balls) -- exactly one root of D lies in D_b(t) = exp(ell1_b + closed disc(0, E_b)), it agrees with u_b, and the
       other seven roots are far from the disc (in log scale);
   S5  agreement with LR7/a1's exact fibre values at t = 10 (data/e7-corners-num.m).
   Arguments: none. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[FileNameJoin[{myDir, "c1q-lib.wl"}]];
Print["c1q-c.wls  ", DateString[], "  (NUMERICAL SANITY ONLY)"];
prec = 120;
(* a floating zero (accuracy-limited) is printed as "< 10^-acc" *)
sciZ[x_] := If[x == 0 && Precision[x] =!= Infinity, "< 1e-" <> ToString[Floor[Accuracy[x]]], sci[x]];
enc = <|"E4&E5" -> Global`pkgGet[FileNameJoin[{myDir, "data", "enc-E4E5.m"}]], "E5&E6" -> Global`pkgGet[FileNameJoin[{myDir, "data", "enc-E5E6.m"}]]|>;
coefD = Global`pkgGet[projDir <> "/work/route2e7/cert7/tracker/data/e7-coef.m"];
Print["  D: degree ", coefD["deg"], ", exponent step ", coefD["step"], ", K = ", coefD["K"]];
(* a_m(t) = B_{m,0} + sum_{M=1..K_m} (B_{m,M} e^{step M t} + conj(B_{m,M}) e^{-step M t})  (as VTCCoefNum of vt-core.wl) *)
Dcoefs[t_, p_] := Module[{deg = coefD["deg"], K = coefD["K"], B = coefD["B"], st = coefD["step"]},
   Table[Module[{Km = K[[m + 1]], Bm = N[B[[m + 1, All, 1]], p]}, Bm[[1]] + Sum[Bm[[M + 1]] Exp[st M t] + Conjugate[Bm[[M + 1]]] Exp[-st M t], {M, 1, Km}]], {m, 0, deg}]];
Droots[t_, p_] := Module[{c = Dcoefs[SetPrecision[t, p + 40], p + 40]}, LL /. NSolve[c . LL^Range[0, Length[c] - 1] == 0, LL, WorkingPrecision -> p]];
Rnum[base_, UuV_, Qs_] := Rpoly /. Join[Thread[baseSyms -> base], {Uu -> UuV}, Thread[QQ -> Qs]];
Qnum[t_, p_] := N[Table[Exp[2 Pi I marks[[k]]/48] Exp[-dd[[k]] t], {k, 7}], p];
bplusNum[a_] := (9 a - 2 - 2 (1 - 3 a)^(3/2))/27;

solve45[t_, p_] := Module[{Qs = Qnum[t, p], sig, base, sigp = N[1, p], it = 0, dev = 1, B3, B2, B1, k5, al2, Sp, X, Dd, nu, UuV, baseN, sigpN, R},
   sig = sigE7 /. Thread[QQ -> Qs]; base = sig[[baseIdx]];
   While[it < 300 && dev > 10^-(p - 20),
    {B3, B2, B1} = base[[{3, 4, 5}]];
    k5 = Qs[[5]] B3 B1/B2^2; al2 = Qs[[6]] B2/B1^2; Sp = k5 al2 sigp;
    X = (3/4) k5 sigp - (1/2) k5 sigp Sp; sigpN = 1/(1 - X);
    Dd = sigp - (1 - Sp) k5 sigp^3/4; nu = 4 B2/(B3^2 Dd); UuV = Qs[[4]] nu;
    R = Rnum[base, UuV, Qs]; baseN = sig[[baseIdx]] - R[[baseIdx]];
    dev = Max[Abs[Join[baseN - base, {sigpN - sigp}]]]; base = baseN; sigp = sigpN; it++];
   {B3, B2, B1} = base[[{3, 4, 5}]];
   k5 = Qs[[5]] B3 B1/B2^2; al2 = Qs[[6]] B2/B1^2; Sp = k5 al2 sigp;
   Dd = sigp - (1 - Sp) k5 sigp^3/4; nu = 4 B2/(B3^2 Dd); UuV = Qs[[4]] nu; R = Rnum[base, UuV, Qs];
   <|"Q" -> Qs, "sig" -> sig, "base" -> base, "sigp" -> sigp, "Uu" -> UuV, "lambda" -> Qs[[4]] (sig[[3]] - R[[3]]) - 1/nu, "its" -> it, "dev" -> dev,
     "al2" -> al2, "al3" -> k5 al2^2, "bf" -> Qs[[6]]^3 Qs[[5]]^2 Qs[[4]]/(UuV B1^4), "Sp" -> Sp, "B1" -> B1|>];
solve56[t_, p_] := Module[{Qs = Qnum[t, p], sig, base, mu = N[1, p], bh = N[-4/27, p], it = 0, dev = 1, B3, B2, B1, k5, al2, vB, alp, muN, bhN, nu, UuV, baseN, R},
   sig = sigE7 /. Thread[QQ -> Qs]; base = sig[[baseIdx]];
   While[it < 300 && dev > 10^-(p - 20),
    {B3, B2, B1} = base[[{3, 4, 5}]];
    k5 = Qs[[5]] B3 B1/B2^2; al2 = Qs[[6]] B2/B1^2; vB = 1 - al2 mu;
    alp = (k5 - al2 bh/vB)/(vB mu^2);
    muN = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3; bhN = vB mu^3 bplusNum[alp];
    nu = B1^2/(B2^3 bh); UuV = Qs[[4]] Qs[[5]]^2 nu;
    R = Rnum[base, UuV, Qs]; baseN = sig[[baseIdx]] - R[[baseIdx]];
    dev = Max[Abs[Join[baseN - base, {muN - mu, bhN - bh}]]]; base = baseN; mu = muN; bh = bhN; it++];
   {B3, B2, B1} = base[[{3, 4, 5}]];
   k5 = Qs[[5]] B3 B1/B2^2; al2 = Qs[[6]] B2/B1^2; vB = 1 - al2 mu; alp = (k5 - al2 bh/vB)/(vB mu^2);
   nu = B1^2/(B2^3 bh); UuV = Qs[[4]] Qs[[5]]^2 nu; R = Rnum[base, UuV, Qs];
   <|"Q" -> Qs, "sig" -> sig, "base" -> base, "mu" -> mu, "bh" -> bh, "alp" -> alp, "vB" -> vB, "Uu" -> UuV, "lambda" -> Qs[[4]] Qs[[5]]^2 (sig[[3]] - R[[3]]) - 1/nu,
     "its" -> it, "dev" -> dev, "al2" -> al2, "al3" -> k5 al2^2, "bf" -> Qs[[6]]^3 Qs[[5]]^2 Qs[[4]]/(UuV B1^4), "B1" -> B1|>];

tList = {5, 11/2, 6, 8, 10};
Do[Module[{e = enc[cn], solv, sN, svN, rad, inPoly, lam, cN, rho, logRho, Ev, ratio, ell1v, kappa, u, rtsP, rtsD, inD, dist, nearest, lnear, others},
    sN = N[Exp[-t/2], prec];
    solv = If[cn === "E4&E5", solve45[t, prec], solve56[t, prec]];
    (* S1: the polydisc *)
    rad = e["polydisc"];
    svN = If[cn === "E4&E5", Join[solv["base"] - solv["sig"][[baseIdx]], {solv["sigp"] - 1}], Join[solv["base"] - solv["sig"][[baseIdx]], {solv["mu"] - 1, solv["bh"] + 4/27}]];
    inPoly = Table[Abs[svN[[j]]]/(rad[[j, 2]] sN^rad[[j, 3]]), {j, Length[rad]}];
    chk["S1 " <> cn <> " t = " <> ToString[t, InputForm] <> ": the numerical fixed point (" <> ToString[solv["its"]] <> " iterations, last step " <> sci[solv["dev"]] <>
      ") lies in the certified polydisc (max |x_j|/radius_j = " <> sci[Max[inPoly]] <> ")", Max[inPoly] < 1];
    (* S2: the value *)
    lam = solv["lambda"];
    cN = e["cb"] /. Thread[QQ -> solv["Q"]];
    rho = lam/(e["lamstar"] (1 + cN)); logRho = Log[rho];
    Ev = e["Epoly"] /. Global`s -> sN;
    ratio = Abs[logRho]/Ev;
    chk["S2 " <> cn <> " t = " <> ToString[t, InputForm] <> ": |Log rho_b| = " <> sci[Abs[logRho]] <> " <= E_b(t) = " <> sci[Ev] <> "  (ratio " <> ToString[NumberForm[N[ratio], 6]] <> ")", ratio < 1];
    (* S3: the quartic's roots *)
    rtsP = SortBy[v /. NSolve[v^4 - v^3 + solv["al2"] v^2 - solv["al3"] v + solv["bf"] == 0, v, WorkingPrecision -> prec - 20], -Abs[#] &];
    If[cn === "E4&E5",
     chk["S3 E4&E5 t = " <> ToString[t, InputForm] <> ": the two SMALLEST roots of the quartic coincide (|v3 - v4|/|v3| = " <> sci[Abs[rtsP[[3]] - rtsP[[4]]]/Abs[rtsP[[3]]]] <>
        ") and equal Sp/2 (rel. dev. " <> sci[Abs[rtsP[[3]] - solv["Sp"]/2]/Abs[rtsP[[3]]]] <> "); moduli " <> ToString[sci /@ Abs[rtsP]],
      Abs[rtsP[[3]] - rtsP[[4]]]/Abs[rtsP[[3]]] < 10^-25 && Abs[rtsP[[3]] - solv["Sp"]/2]/Abs[rtsP[[3]]] < 10^-25 && Abs[rtsP[[2]]] > 10 Abs[rtsP[[3]]]],
     chk["S3 E5&E6 t = " <> ToString[t, InputForm] <> ": the 2nd and 3rd roots of the quartic coincide (|v2 - v3|/|v2| = " <> sci[Abs[rtsP[[2]] - rtsP[[3]]]/Abs[rtsP[[2]]]] <>
        ") at (1 - vB)(1 + s')/3 (rel. dev. " <> sci[Abs[rtsP[[2]] - (1 - solv["vB"]) (1 + Sqrt[1 - 3 solv["alp"]])/3]/Abs[rtsP[[2]]]] <> "); moduli " <> ToString[sci /@ Abs[rtsP]],
      Abs[rtsP[[2]] - rtsP[[3]]]/Abs[rtsP[[2]]] < 10^-25 && Abs[rtsP[[2]] - (1 - solv["vB"]) (1 + Sqrt[1 - 3 solv["alp"]])/3]/Abs[rtsP[[2]]] < 10^-25 &&
       Abs[rtsP[[1]]] > 10 Abs[rtsP[[2]]] && Abs[rtsP[[2]]] > 1.5 Abs[rtsP[[4]]]]];
    (* S4: the roots of D from the tracker's coefficients *)
    ell1v = N[e["ell1"] /. Global`t -> t, prec];
    kappa = Exp[N[e["level"] t + I Pi e["phaseOverPi"], prec]];
    u = kappa lam;
    rtsD = Droots[t, 90];
    inD = Select[rtsD, Abs[Log[# Exp[-ell1v]]] <= Ev &];
    dist = Abs[Log[# Exp[-ell1v]]] & /@ rtsD;      (* principal log: the distance to the closest lift ell1 + 2 pi i n is at most this, and equals it when |Im| <= pi *)
    nearest = First[SortBy[rtsD, Abs[#/u - 1] &]];
    others = Select[rtsD, # =!= nearest &];
    lnear = Min[Abs[Re[Log[#]] - Re[ell1v]] & /@ others];
    chk["S4 " <> cn <> " t = " <> ToString[t, InputForm] <> ": exactly one root of D(.; t) (tracker coefficients, 90 digits) lies in D_b(t); it agrees with u_b to rel. " <> sciZ[Abs[nearest/u - 1]] <>
      "; the other roots are >= " <> ToString[NumberForm[N[lnear], 5]] <> " away in Re log",
     Length[inD] == 1 && Abs[inD[[1]]/u - 1] < 10^-40 && lnear > 1]], {cn, {"E4&E5", "E5&E6"}}, {t, tList}];

(* S5: LR7/a1's exact fibre values at t = 10 *)
Module[{a1num = Global`pkgGet[lr7Dir <> "/a1/data/e7-corners-num.m"], s45, s56},
  s45 = solve45[10, prec]; s56 = solve56[10, prec];
  chk["S5: lambda(E4&E5) at t = 10 agrees with LR7/a1 data/e7-corners-num.m (rel. " <> sci[Abs[s45["lambda"]/a1num["num"][10]["E4&E5"]["lambda"] - 1]] <> ")",
   Abs[s45["lambda"]/a1num["num"][10]["E4&E5"]["lambda"] - 1] < 10^-60];
  chk["S5: lambda(E5&E6) at t = 10 agrees with LR7/a1 data/e7-corners-num.m (rel. " <> sci[Abs[s56["lambda"]/a1num["num"][10]["E5&E6"]["lambda"] - 1]] <> ")",
   Abs[s56["lambda"]/a1num["num"][10]["E5&E6"]["lambda"] - 1] < 10^-60]];
(* S6: the exact low-order parts found by c1q-b (logs/c1q-b-t5.log) against LR7/a1's independent exact series (data/e7-corner-series.m,
   path grading Q_k -> s^(2 dd_k) qh[k], Q_3 -> s^2 rh^2): lambda/lambda* - 1 = c + (1 + c)(rho - 1), rho - 1 = num/den with den = 1 + O(s^4)
   (E4&E5) resp. 1 + O(s^6) (E5&E6): through s^8 (E4&E5) this is c - 2 Q3 Q4 - 2 Q2 Q3 Q4 + Q4^2, through s^10 (E5&E6) c - 3 Q4 Q5/2. *)
Module[{ser = Global`pkgGet[lr7Dir <> "/a1/data/e7-corner-series.m"], gr, trunc, p45, p56},
  gr = Join[Table[Qv[k] -> Global`s^(2 dd[[k]]) Global`qh[k], {k, {1, 2, 4, 5, 6, 7}}], {Qv[3] -> Global`s^2 Global`rh^2}];
  trunc[e_, n_] := Sum[Coefficient[Expand[e], Global`s, k] Global`s^k, {k, 0, n}];
  p45 = (-2 Qv[4] - Qv[5]/2 - 2 Qv[3] Qv[4] - 2 Qv[2] Qv[3] Qv[4] + Qv[4]^2) /. gr;
  p56 = (-3 Qv[5]/2 - 2 Qv[6]/3 - 3 Qv[4] Qv[5]/2) /. gr;
  chk["S6: LR7/a1's exact series of lambda/lambda* - 1 at E4&E5 through s^8 equals c_b + (the exact order-<=8 part of num found by c1q-b)",
   Expand[trunc[ser["series"]["E4&E5"]["relSeries"], 8] - p45] === 0];
  chk["S6: LR7/a1's exact series of lambda/lambda* - 1 at E5&E6 through s^10 equals c_b + (the exact order-10 part of num found by c1q-b)",
   Expand[trunc[ser["series"]["E5&E6"]["relSeries"], 10] - p56] === 0];
  Print["  a1 series E4&E5 through s^10: ", InputForm[trunc[ser["series"]["E4&E5"]["relSeries"], 10]]];
  Print["  a1 series E5&E6 through s^12: ", InputForm[trunc[ser["series"]["E5&E6"]["relSeries"], 12]]]];
summaryExit[];
