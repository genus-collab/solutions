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
(* c1n-c.wls -- agent c1-node, stage C1: NUMERICAL SANITY ONLY (not part of the proof).
   Reads data/enc-Cminus.m, data/enc-Cplus.m (written by c1n-b.wls ... out) and, at sample times t:
   S1  solves the node wall map numerically (60 digits) by iteration and checks that the fixed point lies in the certified polydisc
       (ratios |unknown|/radius < 1), that it is a fixed point (residual), that e3, f4, g1 are roots of the arm polynomials and that
       w3^2/(Q3 w2 w4 w7) = 1 (the alpha_3 wall);
   S2  rho = lambda_C/(lambda*(1 + c)): |Log rho| <= E_b(t) (ratio < 1), and Exp[ell1(t) + Log rho] = u (the stored ell1);
   S3  compares u = kappa_C lambda_C with track7's tracked critical value of the same label (state-A.m samples, 40 digits; tracker order
       2, 4, 2', 1, 1', 2'', 3', 3) and with LR7/a1's exact fibre values (e7-corners-num.m, t = 10, 15, 20);
   S4  the separation Re(ell1_1 - ell1_4) - E_1 - E_4 >= c s and the tracked Re(log u_1 - log u_4) at the same times. *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "c1n-lib.wl"];
Print["c1n-c.wls   ", DateString[], "   (numerical sanity only)"];
enc = <|"C-" -> Global`pkgGet[myDir <> "data/enc-Cminus.m"], "C+" -> Global`pkgGet[myDir <> "data/enc-Cplus.m"]|>;
prec = 60;
st7 = Global`pkgGet[projDir <> "/work/route2e7/track7/state-A.m"];
smp = st7["samples"];
trkIdx = <|"C-" -> 2, "C+" -> 4|>;                       (* tracker order {2, 4, 2', 1, 1', 2'', 3', 3}: label 4 -> 2, label 1 -> 4 *)
chk["S0: track7 tracker order is {2, 4, 2', 1, 1', 2'', 3', 3}", st7["names"] === {"2", "4", "2'", "1", "1'", "2''", "3'", "3"}];
num1 = Global`pkgGet[lr7a1 <> "/data/e7-corners-num.m"]["num"];
smpT = smp[[All, 1]];
pickT[t_] := smpT[[First[Ordering[Abs[N[smpT - t]], 1]]]];
times = Union[pickT /@ {5, 11/2, 6, 7, 8, 10, 12, 15, 20}];
Print["  sample times used (exact track7 sample times): ", times];

solveNode[t_, sg_] := Module[{x, Q, r, sig, Rf, st, stN, it = 0, dev = 1, step, w3, lamC, kap, u},
   x = SetPrecision[N[-2 Pi I marks7/48 + t dd7, prec + 20], prec + 10];
   Q = Exp[-x]; r = Exp[-x[[3]]/2];
   sig = sig7 /. Thread[QQ -> Q];
   Rf[base_, wvv_] := RW /. Join[Thread[baseSyms -> base], {wv -> wvv}, Thread[QQ -> Q]];
   step[s_] := Module[{a1, a2, b3, b2, b1, g, w2, w4, w7, om, ww3, R},
     {a1, a2, b3, b2, b1, g} = s[[1 ;; 6]]; {w2, w4, w7, om} = s[[7 ;; 10]];
     ww3 = r om; R = Rf[s[[1 ;; 6]], 1/ww3];
     Join[sig[[baseIdx]] - R[[baseIdx]],
      {a2 - Q[[2]] ww3 a1/w2 + Q[[1]] Q[[2]]^2 ww3^2/w2^2, b3 - Q[[4]] b2 ww3/w4 + Q[[4]]^2 Q[[5]] b1 ww3^2/w4^2 - Q[[4]]^3 Q[[5]]^2 Q[[6]] ww3^3/w4^3,
       g - Q[[7]] ww3/w7, sg Sqrt[w2 w4 w7]}]];
   st = SetPrecision[Join[ConstantArray[1, 9], {sg}], prec + 10];
   While[it < 400 && dev > 10^-(prec - 5), stN = step[st]; dev = Max[Abs[stN - st]]; st = stN; it++];
   w3 = r st[[10]];
   lamC = sig[[3]] - w3 - (Rf[st[[1 ;; 6]], 1/w3])[[3]];
   kap = Exp[fw7[[3]] . x];
   u = kap lamC;
   <|"x" -> x, "Q" -> Q, "r" -> r, "sig" -> sig, "st" -> st, "its" -> it, "dev" -> dev, "resid" -> Max[Abs[step[st] - st]], "lamC" -> lamC, "u" -> u, "kap" -> kap|>];

okIn = True; okRho = True; okTrk = True; okWall = True; okSep = True; okEll = True; maxRatio = 0; maxRho = 0; maxTrk = 0;
Do[Module[{res = <||>, sv = Exp[-tt/2], smpRow = First[Select[smp, #[[1]] == tt &]]},
   Do[Module[{sg = enc[cn]["polydisc"]["sg"], sol, pdk, ratios, Q, r, w2, w4, w7, om, w3, e3, f4, g1, base, cub, quart, quad, lam, cc, rho, Eb, ell1v, uTrk, rel, a1, a2, b3, b2, b1, g},
      sol = solveNode[tt, sg]; Q = sol["Q"]; r = sol["r"];
      base = sol["st"][[1 ;; 6]]; {w2, w4, w7, om} = sol["st"][[7 ;; 10]]; w3 = r om;
      pdk = enc[cn]["polydisc"];
      ratios = Join[Table[Abs[base[[j]] - sol["sig"][[baseIdx[[j]]]]]/(pdk[{"v_a1", "v_a2", "v_b3", "v_b2", "v_b1", "v_g"}[[j]]][[1]] sv^pdk[{"v_a1", "v_a2", "v_b3", "v_b2", "v_b1", "v_g"}[[j]]][[2]]), {j, 6}],
        {Abs[w2 - 1]/(pdk["w2-1"][[1]] sv^pdk["w2-1"][[2]]), Abs[w4 - 1]/(pdk["w4-1"][[1]] sv^pdk["w4-1"][[2]]), Abs[w7 - 1]/(pdk["w7-1"][[1]] sv^pdk["w7-1"][[2]]),
         Abs[om - sg]/(pdk["om-sg"][[1]] sv^pdk["om-sg"][[2]])}];
      e3 = Q[[1]] Q[[2]] w3/w2; f4 = Q[[6]] Q[[5]] Q[[4]] w3/w4; g1 = w7;
      {a1, a2, b3, b2, b1, g} = base;
      cub = Abs[e3^3 - a1 e3^2 + Q[[1]] a2 e3 - Q[[1]]^2 Q[[2]] w3]/Abs[Q[[1]]^2 Q[[2]] w3];
      quart = Abs[f4^4 - b1 f4^3 + Q[[6]] b2 f4^2 - Q[[6]]^2 Q[[5]] b3 f4 + Q[[6]]^3 Q[[5]]^2 Q[[4]] w3]/Abs[Q[[6]]^3 Q[[5]]^2 Q[[4]] w3];
      quad = Abs[g1^2 - g g1 + Q[[7]] w3]/Abs[Q[[7]] w3];
      lam = (1 - sg r)^2; cc = -sg r (Q[[2]] + Q[[4]] + Q[[7]]);
      rho = sol["lamC"]/(lam (1 + cc));
      Eb = enc[cn]["Epoly"] /. Global`s -> sv;
      ell1v = enc[cn]["ell1"][tt];
      uTrk = smpRow[[2, trkIdx[cn]]];
      rel = Abs[sol["u"]/SetPrecision[uTrk, prec] - 1];   (* the 40-digit tracked value taken as exact, to show the size of the difference *)
      Print["  t = ", N[tt, 6], "  ", cn, ": its ", sol["its"], ", fixed-point residual ", sci[sol["resid"]], ";  max ratio |unknown|/radius = ", N[Max[ratios], 4],
       " (", Position[ratios, Max[ratios]][[1, 1]], ");  arm residuals ", sci /@ {cub, quart, quad}, ";  |w3^2/(Q3 w2 w4 w7) - 1| = ", sci[Abs[w3^2/(Q[[3]] w2 w4 w7) - 1]]];
      Print["        |Log rho| = ", sci[Abs[Log[rho]]], ",  E_b(t) = ", sci[Eb], ",  ratio ", N[Abs[Log[rho]]/Eb, 4], ";  (rho - 1)/s^5 = ", N[(rho - 1)/sv^5, 6],
       ";  |u/u_track7 - 1| = ", sci[rel], ";  |Exp[ell1 + Log rho]/u - 1| = ", sci[Abs[Exp[ell1v + Log[rho]]/sol["u"] - 1]]];
      If[MemberQ[{10, 15, 20}, tt], Module[{l1 = SetPrecision[num1[tt][cn]["lambda"], prec]},
         Print["        LR7/a1 exact fibre value at t = ", tt, ": |lambda_C/lambda_a1 - 1| = ", sci[Abs[sol["lamC"]/l1 - 1]]];
         If[! (Abs[sol["lamC"]/l1 - 1] < 10^-30), okTrk = False]]];
      maxRatio = Max[maxRatio, Max[ratios]]; maxRho = Max[maxRho, Abs[Log[rho]]/Eb]; maxTrk = Max[maxTrk, rel];
      If[! (Max[ratios] < 1), okIn = False]; If[! (Abs[Log[rho]] <= Eb), okRho = False]; If[! (rel < 10^-30), okTrk = False];
      If[! (Max[cub, quart, quad, Abs[w3^2/(Q[[3]] w2 w4 w7) - 1]] < 10^-40), okWall = False];
      If[! (Abs[Exp[ell1v + Log[rho]]/sol["u"] - 1] < 10^-40), okEll = False];
      res[cn] = <|"u" -> sol["u"], "Eb" -> Eb, "ell1" -> ell1v|>], {cn, {"C-", "C+"}}];
   Module[{sepN = Re[res["C+"]["ell1"] - res["C-"]["ell1"]] - res["C+"]["Eb"] - res["C-"]["Eb"], sepT, c = enc["C-"]["separationC"]},
    sepT = Re[Log[smpRow[[2, trkIdx["C+"]]]] - Log[smpRow[[2, trkIdx["C-"]]]]];
    Print["        separation: (Re(ell1_1 - ell1_4) - E_1 - E_4)/s = ", N[sepN/sv, 8], " (certified >= ", c, ");  tracked Re(log u_1 - log u_4)/s = ", N[sepT/sv, 8]];
    If[! (sepN >= c sv && sepT > 0), okSep = False]]], {tt, times}];
chk["S1 (numerical): at every sample time the numerical fixed point of the node wall map lies in the certified polydisc (max ratio " <> ToString[N[maxRatio, 4]] <> ")", okIn];
chk["S1 (numerical): e3, f4, g1 are roots of the arm polynomials and w3^2/(Q3 w2 w4 w7) = 1 at the fixed point (residuals < 1e-40)", okWall];
chk["S2 (numerical): |Log rho| <= E_b(t) at every sample time (max ratio " <> ToString[N[maxRho, 4]] <> ")", okRho];
chk["S2 (numerical): the stored ell1 satisfies Exp[ell1 + Log rho] = u (relative 1e-40)", okEll];
chk["S3 (numerical): u = kappa_C lambda_C agrees with track7's tracked root of the same label (max relative " <> sci[maxTrk] <> ") and with LR7/a1's fibre values at t = 10, 15, 20 (< 1e-30)", okTrk];
chk["S4 (numerical): Re(ell1_1 - ell1_4) - E_1 - E_4 >= c s at every sample time, and the tracked Re(log u_1 - log u_4) > 0", okSep];
summaryExit[];
