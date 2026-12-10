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
(* w5r-a.wls -- agent w5-rest (workflow 5, D4): THE TAILS OF THE LOCAL MODELS (the E7 lem:E6Itails), certified in exact arithmetic.
   Models (LR7/a1, LR7/a2):  A1  v^2 - v = lambda;   A2  v^3 - v^2 + lambda = 0;   A3  v^4 - v^3 - lambda = 0;   C  lambda = (1 - w)(1 - Q3/w), w the upper root.
   Densities with respect to dlog lambda (per root): A1 W(v) = (v - 1)/(2v - 1) for the root v and v/(2v - 1) for 1 - v; the form dlog(v/(1 - v)) has
   w = -1/(2v - 1), w^2 = 1/(1 + 4 lambda).  A2 w_i = (1 - v_i)/(2 - 3 v_i).  A3 w_i = (v_i - 1)/(4 v_i - 3).  C w_C = dlog(w^2/Q3)/dlog lambda = 2 lambda/D,
   D = -w + Q3/w.
   T1  A1: bottom |lambda| < 1/4 (per root |W - s| <= |lambda|/(1 - 4|lambda|), s = 0 for the root near 1 and 1 for its partner near 0; the form: 2|lambda|/(1 - 4|lambda|));
       top |lambda| > 1/4 (per root |W - 1/2| <= (1/2)(4|lambda| - 1)^(-1/2); the form: (4|lambda| - 1)^(-1/2)).  Orders 1 and 1/2.
   T2  A2: top |lambda| > 1: |w_i - 1/3| <= 1/(9 (|lambda|^(1/3) - 1)) (order 1/3); bottom |lambda| <= 1/16 (E6 constants): |w_1| <= 1.7 |lambda| (root near 1, order 1),
       |w_{2,3} - 1/2| <= 0.57 |lambda|^(1/2) (order 1/2); WIDE bottom |lambda| <= 1/8: constants C21w, C22w certified below.
   T3  A3 (re-check of LR7D4/d3-a3 C): top |lambda| > 1: |w_i - 1/4| <= 1/(16 (|lambda|^(1/4) - 1)) (order 1/4); bottom |lambda| <= 1/64: |w_1| <= (176/149)|lambda|
       (order 1), |w_k - 1/3| <= (2/9)|lambda|^(1/3) (order 1/3, three small roots); slopes of the corner form 0 (top) and -kappa_big/3 (bottom).
   T4  C (re-check of LR7D4/d3-node N6): |Q3| <= e^{-8}, |lambda| >= 4: |w + lambda| <= num, |w_C - 2| <= 2.68/|lambda| (order 1).
   T5  the consequence along horizontal rays (D(y e^x) <= D(y) e^{-r|x|}; the integral bound with 1/(r - Re h) at the top and 1/(r + Re h) at the bottom),
       and the strip: with the E7 Puiseux orders (LR7/a1 e7-corners.m) every tail integral converges for -1/3 < Re h < 1/4.
   T6  numerical sanity (NOT part of any proof): the bounds at sample points (NSolve, 40 digits).
   Controls: wrong orders and too-small radii/constants must fail. *)
myDir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[myDir, "/"], myDir = myDir <> "/"];
Global`pkgGet[myDir <> "w5r-lib.wl"];
Print["w5r-a.wls   ", DateString[], "   (tails of the local models; exact)"];

section["T0  constants"];
chk["T0: eB = 1832/10^5 >= e^{-4} (partial sum of e^4 exceeds 1/eB, all terms positive)", eBcertQ];
dB = eB^2;   (* >= e^{-8} >= |Q3| = delta for t >= 8 *)
ctrl["T0: 1830/10^5 is not certified as an upper bound of e^{-4}", ! (expPartial[4, 80] > 10^5/1830)];

(* ================================================================================================= *)
section["T1  the A1 model v^2 - v = lambda"];
Module[{W1, W2, w},
  W1 = lam/(v (2 v - 1)) /. lam -> v^2 - v;         (* dlog v/dlog lambda = lambda v'/v, (2v - 1) v' = 1 *)
  W2 = -lam/((1 - v) (2 v - 1)) /. lam -> v^2 - v;  (* dlog(1 - v)/dlog lambda *)
  w = -1/(2 v - 1);
  chk["T1: implicit differentiation: dlog v/dlog lambda = (v - 1)/(2v - 1), dlog(1 - v)/dlog lambda = v/(2v - 1), their sum is 1 (v (1 - v) = -lambda)",
   zeroQ[W1 - (v - 1)/(2 v - 1)] && zeroQ[W2 - v/(2 v - 1)] && zeroQ[W1 + W2 - 1]];
  chk["T1: the form dlog(v/(1 - v)) has density w = -1/(2v - 1), (2v - 1)^2 = 1 + 4 lambda, and per root W1 = (1 + w)/2, W2 = (1 - w)/2",
   zeroQ[W1 - W2 - w] && Expand[(2 v - 1)^2 - (1 + 4 (v^2 - v))] === 0 && zeroQ[W1 - (1 + w)/2] && zeroQ[W2 - (1 - w)/2]]];
(* the binomial coefficients of (1 + x)^(-1/2): |binom(-1/2, k)| = C(2k, k)/4^k, decreasing (ratio (2k + 1)/(2k + 2) < 1), = 1/2 at k = 1 *)
chk["T1: |binom(-1/2, k)| = C(2k, k)/4^k for k = 1..60, the ratio of consecutive moduli is (2k + 1)/(2k + 2) < 1 (identity in k), and the value at k = 1 is 1/2: so |binom(-1/2, k)| <= 1/2 for all k >= 1",
  AllTrue[Range[60], Abs[Binomial[-1/2, #]] == Binomial[2 #, #]/4^# &] &&
   zeroQ[FunctionExpand[Binomial[-1/2, kk + 1]/Binomial[-1/2, kk]] - (-1/2 - kk)/(kk + 1)] && Abs[Binomial[-1/2, 1]] == 1/2];
chk["T1: hence |(1 + x)^(-1/2) - 1| <= sum_{k >= 1} |x|^k/2 = |x|/(2 (1 - |x|)) for |x| < 1; with x = 4 lambda: |w -+ 1| <= 2|lambda|/(1 - 4|lambda|) (the form) and |W - s| <= |lambda|/(1 - 4|lambda|) per root at the bottom",
  zeroQ[Sum[xx^k/2, {k, 1, Infinity}] - xx/(2 (1 - xx))] && zeroQ[(4 yy)/(2 (1 - 4 yy)) - 2 yy/(1 - 4 yy)]];
Print["  T1 top (hand): |1 + 4 lambda| >= 4|lambda| - 1, so |w| <= (4|lambda| - 1)^(-1/2) and |W - 1/2| = |w|/2 <= (1/2)(4|lambda| - 1)^(-1/2) per root, for |lambda| > 1/4"];
(* the order conditions of the consequence (T5): bottom y^(-1) D(y) non-decreasing, top y^(1/2) D(y) non-increasing *)
chk["T1: order 1 at the bottom: y^(-1) (y/(1 - 4y)) = 1/(1 - 4y) has derivative 4/(1 - 4y)^2 >= 0 on [0, 1/4); order 1/2 at the top: y^(1/2) (4y - 1)^(-1/2) = (4 - 1/y)^(-1/2) has derivative -(1/2)(4 - 1/y)^(-3/2)/y^2 < 0 on (1/4, oo)",
  zeroQ[D[1/(1 - 4 yy), yy] - 4/(1 - 4 yy)^2] && zeroQ[D[(4 - 1/yy)^(-1/2), yy] + (1/2) (4 - 1/yy)^(-3/2)/yy^2]];
ctrl["T1: order 1 at the top is false: y (4y - 1)^(-1/2) increases (its value at y = 4 exceeds the value at y = 1)", 4 (15)^(-1/2) > 1 (3)^(-1/2)];

(* ================================================================================================= *)
section["T2  the A2 model v^3 - v^2 + lambda = 0"];
Module[{W},
  W = -lam/(v (3 v^2 - 2 v)) /. lam -> v^2 - v^3;      (* (3v^2 - 2v) v' = -1 *)
  chk["T2: implicit differentiation: dlog v/dlog lambda = (1 - v)/(2 - 3v); w - 1/3 = 1/(3 (2 - 3v)); w - 1/2 = v/(2 (2 - 3v))",
   zeroQ[W - (1 - v)/(2 - 3 v)] && zeroQ[(1 - v)/(2 - 3 v) - 1/3 - 1/(3 (2 - 3 v))] && zeroQ[(1 - v)/(2 - 3 v) - 1/2 - v/(2 (2 - 3 v))]]];
chk["T2 top: (R + 1/3)^3 - R^2 (R + 1) = R/3 + 1/27 >= 0, so every root has |v| >= |lambda|^(1/3) - 1/3; |2 - 3v| >= 3|lambda|^(1/3) - 3 > 0 for |lambda| > 1: |w - 1/3| <= 1/(9 (|lambda|^(1/3) - 1))",
  Expand[(RR + 1/3)^3 - RR^2 (RR + 1) - (RR/3 + 1/27)] === 0 && Expand[3 (YY - 1/3) - 2 - (3 YY - 3)] === 0];
chk["T2 top: order 1/3: y^(1/3) D(y) = 1/(9 (1 - y^(-1/3))) is non-increasing (derivative in Y = y^(1/3) of Y/(9 (Y - 1)) is -1/(9 (Y - 1)^2))",
  zeroQ[D[YY/(9 (YY - 1)), YY] + 1/(9 (YY - 1)^2)]];
(* bottom: big root T(v) = 1 - lambda/v^2 on |v - 1| <= k1 |lambda|; small roots T(v) = sigma (lambda/(1 - v))^(1/2) on |v| <= k2 |lambda|^(1/2), sigma = +-1.
   All conditions are monotone in |lambda| (worst at |lambda| = lam0, mu0 >= lam0^(1/2)). *)
a2Bottom[lam0_, mu0_, k1_, k2_] := Module[{c21, c22},
   c21 = k1/(1 - 3 k1 lam0); c22 = k2/(2 (2 - 3 k2 mu0));
   <|"bigSelf" -> ((1 - k1 lam0)^2 >= 1/k1), "bigContr" -> (2 lam0/(1 - k1 lam0)^3 < 1), "smallSelf" -> (1 - k2 mu0 >= 1/k2^2),
     "smallContr" -> ((mu0/2)^2 < (1 - k2 mu0)^3), "sep" -> (k1 lam0 + k2 mu0 < 1 && k2 mu0 < 1 && 3 k1 lam0 < 1 && 3 k2 mu0 < 2), "mu0" -> (mu0^2 >= lam0),
     "C21" -> c21, "C22" -> c22|>];
Module[{r = a2Bottom[1/16, 1/4, 1235/1000, 12248/10000]},
  chk["T2 bottom (E6 range |lambda| <= 1/16): big root: 1 - lambda/v^2 maps |v - 1| <= 1.235|lambda| into itself and contracts; small roots: +-(lambda/(1 - v))^(1/2) maps |v| <= 1.2248|lambda|^(1/2) into itself and contracts; the three discs are disjoint",
   AllTrue[KeyTake[r, {"bigSelf", "bigContr", "smallSelf", "smallContr", "sep", "mu0"}], TrueQ]];
  chk["T2 bottom: |w_1| = |1 - v_1|/|2 - 3 v_1| <= 1.235|lambda|/(1 - 3 (1.235)/16) = " <> fmtQ[r["C21"]] <> " |lambda| <= 1.7 |lambda|;  |w - 1/2| = |v|/(2|2 - 3v|) <= " <> fmtQ[r["C22"]] <> " |lambda|^(1/2) <= 0.57 |lambda|^(1/2)",
   r["C21"] <= 17/10 && r["C22"] <= 57/100];
  C21E6 = 17/10; C22E6 = 57/100];
mu8 = sqrtHi[1/8];
Module[{r = a2Bottom[1/8, mu8, 8/5, 3/2]},
  chk["T2 WIDE bottom (|lambda| <= 1/8, mu0 = " <> fmtQ[mu8] <> " >= 8^(-1/2)): radii 8/5 (big root), 3/2 (small roots): self-maps, contractions, disjoint discs",
   AllTrue[KeyTake[r, {"bigSelf", "bigContr", "smallSelf", "smallContr", "sep", "mu0"}], TrueQ]];
  C21w = rndUp[r["C21"], 6]; C22w = rndUp[r["C22"], 6];
  chk["T2 WIDE bottom: |w_1| <= C21w |lambda|, |w - 1/2| <= C22w |lambda|^(1/2) with C21w = " <> fmtQ[C21w] <> ", C22w = " <> fmtQ[C22w], C21w >= r["C21"] && C22w >= r["C22"]];
  ctrl["T2 WIDE bottom: the small-root radius 13/10 fails the self-map at |lambda| = 1/8", ! TrueQ[a2Bottom[1/8, mu8, 8/5, 13/10]["smallSelf"]]];
  ctrl["T2 WIDE bottom: the big-root radius 3/2 fails the self-map at |lambda| = 1/8", ! TrueQ[a2Bottom[1/8, mu8, 3/2, 3/2]["bigSelf"]]]];
chk["T2: distinctness of the two small roots: the fixed point of sigma (lambda/(1 - v))^(1/2) has argument arg(lambda)/2 + (pi if sigma = -1) - arg(1 - v)/2 with |arg(1 - v)| <= arcsin(k2 mu0) < pi/2 (k2 mu0 < 1): the two lie in disjoint sectors; with the big root they are the three roots",
  1235/1000/16 + 12248/10000/4 < 1 && 3/2 mu8 < 1];
(* WIDER bottom range |lambda| <= 7/50 (< 4/27 = 0.1481..., the critical value): needed by the rest lemma at split levels a quarter below the
   corner levels of p1 and E5&E6 (the windows W* of w5-rep) *)
mu750 = sqrtHi[7/50];
Module[{r = a2Bottom[7/50, mu750, 9/5, 17/10]},
  chk["T2 WIDE2 bottom (|lambda| <= 7/50 < 4/27, mu0 = " <> fmtQ[mu750] <> "): radii 9/5 (big root), 17/10 (small roots): self-maps, contractions, disjoint discs",
   AllTrue[KeyTake[r, {"bigSelf", "bigContr", "smallSelf", "smallContr", "sep", "mu0"}], TrueQ] && 7/50 < 4/27];
  C21w2 = rndUp[r["C21"], 6]; C22w2 = rndUp[r["C22"], 6];
  chk["T2 WIDE2 bottom: |w_1| <= C21w2 |lambda|, |w - 1/2| <= C22w2 |lambda|^(1/2) with C21w2 = " <> fmtQ[C21w2] <> ", C22w2 = " <> fmtQ[C22w2], C21w2 >= r["C21"] && C22w2 >= r["C22"]];
  ctrl["T2 WIDE2 bottom: the big-root radius 17/10 fails the self-map at |lambda| = 7/50", ! TrueQ[a2Bottom[7/50, mu750, 17/10, 17/10]["bigSelf"]]]];
(* WIDE top: for every root of v^3 - v^2 + lambda = 0 with |lambda| > 4/27: lambda - 4/27 = -(v - 2/3)^2 (v + 1/3), |v| < 1 + |lambda|^(1/3), so
   |v - 2/3|^2 >= (|lambda| - 4/27)/(4/3 + |lambda|^(1/3)) and |w - 1/3| = 1/(9 |v - 2/3|) <= D2tw(|lambda|) := (1/9) ((4/3 + y^(1/3))/(y - 4/27))^(1/2) *)
chk["T2 WIDE top: lambda - 4/27 = -(v - 2/3)^2 (v + 1/3) for lambda = v^2 - v^3; w - 1/3 = -1/(9 (v - 2/3)); (1 + Y)^2 Y - Y^3 = Y + 2 Y^2 > 0 (so |v| >= 1 + |lambda|^(1/3) is impossible): |w - 1/3| <= (1/9) ((4/3 + y^(1/3))/(y - 4/27))^(1/2) for every root, |lambda| = y > 4/27",
  Expand[(v^2 - v^3) - 4/27 + (v - 2/3)^2 (v + 1/3)] === 0 && zeroQ[(1 - v)/(2 - 3 v) - 1/3 + 1/(9 (v - 2/3))] && Expand[(1 + YY)^2 YY - YY^3 - (YY + 2 YY^2)] === 0];
chk["T2 WIDE top: order 1/3: y^(1/3) D2tw(y) = (1/9) f(y)^(1/2), f(y) = ((4/3) y^(2/3) + y)/(y - 4/27), f'(y) = -((4/9) y^(2/3) + (32/243) y^(-1/3) + 4/27)/(y - 4/27)^2 < 0: non-increasing on (4/27, oo) (so the ray consequence holds from any |lambda| > 4/27); D2tw(1/2) = " <> ToString[N[(1/9) Sqrt[(4/3 + (1/2)^(1/3))/(1/2 - 4/27)], 6]],
  zeroQ[D[((4/3) yy^(2/3) + yy)/(yy - 4/27), yy] + ((4/9) yy^(2/3) + (32/243) yy^(-1/3) + 4/27)/(yy - 4/27)^2]];
Print["  T2 (hand): orders at the bottom: y^(-1/2) (C22 y^(1/2)) and y^(-1) (C21 y) are constant (order 1/2 for the two small roots, 1 for the root near 1)"];
(* run 1: this control used the radius 1.2, which is NOT too small (the self-map threshold at |lambda| = 1/16 is about 1.198): an ill-posed
   control, replaced by 1.19 (below the threshold) *)
ctrl["T2: the small-root radius 1.19 is too small at |lambda| = 1/16 (threshold about 1.198; E6 uses 1.2248)", ! TrueQ[a2Bottom[1/16, 1/4, 1235/1000, 119/100]["smallSelf"]]];

(* ================================================================================================= *)
section["T3  the A3 model v^4 - v^3 - lambda = 0 (re-check of LR7D4/d3-a3 C)"];
Module[{W},
  W = lam/(v (4 v^3 - 3 v^2)) /. lam -> v^4 - v^3;     (* (4v^3 - 3v^2) v' = 1 *)
  chk["T3: implicit differentiation: dlog v/dlog lambda = (v - 1)/(4v - 3); w - 1/4 = -1/(4 (4v - 3)); w - 1/3 = -v/(3 (4v - 3))",
   zeroQ[W - (v - 1)/(4 v - 3)] && zeroQ[(v - 1)/(4 v - 3) - 1/4 + 1/(4 (4 v - 3))] && zeroQ[(v - 1)/(4 v - 3) - 1/3 + v/(3 (4 v - 3))]]];
chk["T3 top: (R + 1/4)^4 - R^3 (R + 1) = (3/8) R^2 + R/16 + 1/256 >= 0, so |v| >= |lambda|^(1/4) - 1/4; |4v - 3| >= 4|lambda|^(1/4) - 4 > 0 for |lambda| > 1: |w - 1/4| <= 1/(16 (|lambda|^(1/4) - 1)); order 1/4 (y^(1/4) D(y) = 1/(16 (1 - y^(-1/4))) non-increasing)",
  Expand[(RR + 1/4)^4 - RR^3 (RR + 1) - ((3/8) RR^2 + RR/16 + 1/256)] === 0 && Expand[4 (YY - 1/4) - 3 - (4 YY - 4)] === 0 && zeroQ[D[YY/(16 (YY - 1)), YY] + 1/(16 (YY - 1)^2)]];
a3Bottom[lam0_, mu0_, r1_, r3_] := <|"bigSelf" -> ((1 - r1 lam0)^3 >= 1/r1), "bigContr" -> (3 lam0/(1 - r1 lam0)^4 < 1),
   "smallSelf" -> (r3^3 (1 - r3 mu0) >= 1), "smallContr" -> ((mu0/3)^3 < (1 - r3 mu0)^4), "sep" -> (r3 mu0 < 1/2 && r1 lam0 + r3 mu0 < 1 && 4 r1 lam0 < 1 && 4 r3 mu0 < 3),
   "mu0" -> (mu0^3 >= lam0), "C1" -> r1/(1 - 4 r1 lam0), "C3" -> r3/(3 (3 - 4 r3 mu0))|>;
Module[{r = a3Bottom[1/64, 1/4, 11/10, 6/5]},
  chk["T3 bottom (|lambda| <= 1/64): big root 1 + lambda/v^3 contracts |v - 1| <= (11/10)|lambda| into itself; for each cube root z of -lambda, z (1 - v)^(-1/3) contracts |v| <= (6/5)|lambda|^(1/3) into itself; Re(1 - v) > 0 puts the three small roots in disjoint sectors |arg v - arg z| < pi/6",
   AllTrue[KeyTake[r, {"bigSelf", "bigContr", "smallSelf", "smallContr", "sep", "mu0"}], TrueQ]];
  chk["T3 bottom: |w_1| <= (11/10)|lambda|/(1 - (44/10)|lambda|) <= (176/149)|lambda| and |w_k - 1/3| = |v_k|/(3|4 v_k - 3|) <= (2/9)|lambda|^(1/3): the d3-a3 constants are reproduced",
   r["C1"] == 176/149 && r["C3"] == 2/9];
  ctrl["T3 bottom: the small-root radius 11/10 fails the self-map", ! TrueQ[a3Bottom[1/64, 1/4, 11/10, 11/10]["smallSelf"]]];
  ctrl["T3 bottom: |lambda| <= 1/8 is too large for the small-root radius 6/5 (mu0 = 1/2)", ! TrueQ[a3Bottom[1/8, 1/2, 11/10, 6/5]["smallSelf"]]]];
chk["T3: a fixed point of v = z (1 - v)^(-1/3) satisfies v^3 (1 - v) = z^3 = -lambda, i.e. v^4 - v^3 = lambda; a fixed point of v = 1 + lambda/v^3 satisfies v^4 - v^3 = lambda",
  zeroQ[(zz (1 - v)^(-1/3))^3 (1 - v) - zz^3] && zeroQ[(1 + lam/v^3 - v) /. lam -> v^4 - v^3]];
chk["T3: slopes of the corner form sum_i kappa_i dlog u_i with sum_i kappa_i = 0: at the top every w_i -> 1/4, slope (sum kappa_i)/4 = 0; at the bottom the big root has w -> 0 and the small ones 1/3, slope (sum_{small} kappa_i)/3 = -kappa_big/3",
  Module[{k1 = a4, k2 = b4 - a4, k3 = c4 - b4, k4 = -c4}, Expand[k1 + k2 + k3 + k4] === 0 && Expand[(k2 + k3 + k4)/3 + k1/3] === 0]];

(* ================================================================================================= *)
section["T4  the C model, the upper root of lambda = (1 - w)(1 - Q3/w) (re-check of LR7D4/d3-node N6)"];
chk["T4: lambda = 1 + Q3 - w - Q3/w; the roots of the quadratic in w are w and Q3/w (sum 1 + Q3 - lambda, product Q3); w dlambda/dw = D = -w + Q3/w; lambda - D = 1 + Q3 - 2 Q3/w; w + lambda = 1 + Q3 - Q3/w",
  Module[{la = (1 - w) (1 - q3/w)}, zeroQ[la - (1 + q3 - w - q3/w)] && zeroQ[w D[la, w] - (-w + q3/w)] && zeroQ[la - (-w + q3/w) - (1 + q3 - 2 q3/w)] && zeroQ[w + la - (1 + q3 - q3/w)]]];
(* bound: |S| >= |lambda| - 1 - |Q3| >= 3 - dB, upper root |w| >= |S|/2, |Q3/w| <= 2 dB/(3 - dB); num := 1 + dB + 2 dB/(3 - dB) >= |w + lambda|;
   W0 = |lambda| - num <= |w|; |w_C - 2| = 2|lambda - D|/|D| <= 2 (1 + dB + 2 dB/W0)/(W0 - dB/W0) =: f(|lambda|, dB)/|lambda| *)
numC[d_] := 1 + d + 2 d/(3 - d);
fG[u_, d_, n_] := Module[{x = u - n}, 2 u (1 + d + 2 d/x)/(x - d/x)];
fC[u_, d_] := fG[u, d, numC[d]];
Module[{xS, aS, bS, num = numC[dB], kt},
  (* f/2 = (1 + d) + (a x + b)/(x^2 - d), x = u - num, a = 2d + num (1 + d), b = 2 d num + d (1 + d) *)
  chk["T4: algebra: f(u, d)/2 = (1 + d) + (a x + b)/(x^2 - d) with x = u - num, a = 2d + num(1 + d), b = 2 d num + d(1 + d) (identity), and d/dx (a x + b)/(x^2 - d) = -(a x^2 + a d + 2 b x)/(x^2 - d)^2 < 0: f is non-increasing in u",
   zeroQ[fG[uu, dd, nn]/2 - ((1 + dd) + ((2 dd + nn (1 + dd)) (uu - nn) + 2 dd nn + dd (1 + dd))/((uu - nn)^2 - dd))] &&
    zeroQ[D[(aS xS + bS)/(xS^2 - dd), xS] + (aS xS^2 + aS dd + 2 bS xS)/(xS^2 - dd)^2]];
  chk["T4: f is non-decreasing in d on [0, 1]: num'(d) = 1 + 6/(3 - d)^2 > 0 (so x = u - num decreases, and f decreases in x), a'(d) = 2 + num + (1 + d) num' > 0, b'(d) = 2 num + 2 d num' + 1 + 2 d > 0, and x^2 - d decreases: so sup over |lambda| >= 4, |Q3| <= dB is f(4, dB)",
   zeroQ[D[numC[dd], dd] - (1 + 6/(3 - dd)^2)] && zeroQ[D[2 dd + numC[dd] (1 + dd), dd] - (2 + numC[dd] + (1 + dd) D[numC[dd], dd])] &&
    zeroQ[D[2 dd numC[dd] + dd (1 + dd), dd] - (2 numC[dd] + 2 dd D[numC[dd], dd] + 1 + 2 dd)]];
  kt = fC[4, dB];
  Print["  num = ", N[num, 10], ";  sup |lambda| |w_C - 2| <= f(4, dB) = ", N[kt, 10]];
  chk["T4: for |lambda| >= 4 and |Q3| <= e^{-8}: |w + lambda| <= " <> ToString[N[num, 8]] <> " and |w_C - 2| <= f(4, dB)/|lambda| <= (67/25)/|lambda| (E6 and d3-node constant 2.68)", kt <= 67/25 && 4 - num > 0];
  KtC = kt;
  Module[{ww = -3, q = 1/10^4, la, wc},
   la = (1 - ww) (1 - q/ww); wc = 2 la/(-ww + q/ww);
   ctrl["T4: the constant 13/5 is too small: at w = -3, Q3 = 10^-4 (|lambda| >= 4), |lambda| |w_C - 2| = " <> ToString[N[Abs[la] Abs[wc - 2], 8]] <> " > 13/5", Abs[la] Abs[wc - 2] > 13/5 && Abs[la] >= 4]]];

(* ================================================================================================= *)
section["T5  the consequence along horizontal rays, and the strip"];
chk["T5: if y^r D(y) is non-increasing then D(y e^x) <= D(y) e^{-r x} (x >= 0), and if y^(-r) D(y) is non-decreasing then D(y e^x) <= D(y) e^{r x} (x <= 0); then the integral of e^{(a - r) x} over [0, oo) is 1/(r - a) (a < r) and of e^{(a + r) x} over (-oo, 0] is 1/(r + a) (a > -r), a = Re h",
  Integrate[Exp[(aa - rr) xx], {xx, 0, Infinity}, Assumptions -> aa < rr] === 1/(rr - aa) &&
   Simplify[Integrate[Exp[(aa + rr) xx], {xx, -Infinity, 0}, Assumptions -> aa > -rr] - 1/(rr + aa)] === 0];
cornersE7 = Global`pkgGet[lr7Dir <> "/a1/e7-corners.m"]["corners"];
puis = Association[KeyValueMap[#1 -> #2["puiseux"] &, cornersE7]];
Print["  Puiseux orders (bottom, top) from LR7/a1 e7-corners.m: ", puis];
chk["T5: the corner table gives the orders of the models: C (1, 1), A1 (1, 1/2), A2 (1/2, 1/3), A3 (1/3, 1/4)",
  puis["C-"] == {1, 1} && puis["C+"] == {1, 1} && puis["E2&E1"] == {1, 1/2} && puis["E4&E5"] == {1, 1/2} && puis["p7"] == {1, 1/2} &&
   puis["p1"] == {1/2, 1/3} && puis["E5&E6"] == {1/2, 1/3} && puis["p6"] == {1/3, 1/4}];
rTop = Min[Values[puis][[All, 2]]]; rBot = Min[Values[puis][[All, 1]]];
Print["  min top order ", rTop, ", min bottom order ", rBot, ": every tail integral converges for ", -rBot, " < Re h < ", rTop];
chk["T5: the strip of convergence of all E7 tail integrals is -1/3 < Re h < 1/4 (min bottom order 1/3 from A3, min top order 1/4 from A3); so the splitting strip is -1/3 < Re h < 0",
  rBot == 1/3 && rTop == 1/4];
ctrl["T5: with the E6 orders (no A3 corner: A1, A2, C only) the strip would be -1/2 < Re h < 1/3, different from E7's", Min[{1, 1/2}] == 1/2 && Min[{1, 1/2, 1/3}] == 1/3 && {1/2, 1/3} =!= {rBot, rTop}];

(* ================================================================================================= *)
section["T6  numerical sanity (NOT part of the proof): the bounds at sample points"];
Module[{ok = True, worst = <||>, upd, phis = Range[0, 2 Pi - 1/10, Pi/7]},
  upd[k_, x_] := (worst[k] = Max[Lookup[worst, k, 0], x]);
  (* A1 *)
  Do[Module[{lam = R0 Exp[I ph], rts, ws, w},
     rts = vv /. NSolve[vv^2 - vv - lam == 0, vv, WorkingPrecision -> 40];
     If[R0 < 1/4,
      Module[{big = First[MaximalBy[rts, Abs]], b = R0/(1 - 4 R0)}, w = (big - 1)/(2 big - 1); upd["A1 bottom", Abs[w]/b]; ok = ok && Abs[w] <= b;
       w = big/(2 big - 1); upd["A1 bottom partner", Abs[w - 1]/b]; ok = ok && Abs[w - 1] <= b],
      Module[{b = (1/2) (4 R0 - 1)^(-1/2)}, Do[w = (x - 1)/(2 x - 1); upd["A1 top", Abs[w - 1/2]/b]; ok = ok && Abs[w - 1/2] <= b, {x, rts}]]]],
   {R0, {10^-6, 10^-3, 1/20, 1/5, 3/10, 1, 10, 10^4}}, {ph, phis}];
  (* A2 *)
  Do[Module[{lam = R0 Exp[I ph], rts, ws},
     rts = vv /. NSolve[vv^3 - vv^2 + lam == 0, vv, WorkingPrecision -> 40];
     ws = (1 - rts)/(2 - 3 rts);
     If[R0 > 1, Module[{b = 1/(9 (R0^(1/3) - 1))}, upd["A2 top", Max[Abs[ws - 1/3]]/b]; ok = ok && Max[Abs[ws - 1/3]] <= b]];
     If[R0 > 4/27, Module[{b = (1/9) Sqrt[(4/3 + R0^(1/3))/(R0 - 4/27)]}, upd["A2 top wide", Max[Abs[ws - 1/3]]/b]; ok = ok && Max[Abs[ws - 1/3]] <= b]];
     If[R0 <= 7/50, Module[{big = First[MinimalBy[rts, Abs[# - 1] &]], sm, c1, c2},
        sm = DeleteCases[rts, big]; {c1, c2} = Which[R0 <= 1/16, {C21E6, C22E6}, R0 <= 1/8, {C21w, C22w}, True, {C21w2, C22w2}];
        upd["A2 bottom big", Abs[(1 - big)/(2 - 3 big)]/(c1 R0)]; upd["A2 bottom small", Max[Abs[(1 - sm)/(2 - 3 sm) - 1/2]]/(c2 Sqrt[R0])];
        ok = ok && Abs[(1 - big)/(2 - 3 big)] <= c1 R0 && Max[Abs[(1 - sm)/(2 - 3 sm) - 1/2]] <= c2 Sqrt[R0]]]],
   {R0, {10^-8, 10^-4, 1/100, 1/16, 1/10, 1/8, 7/50, 1/5, 1/2, 1, 2, 10, 10^3, 10^6}}, {ph, phis}];
  (* A3 *)
  Do[Module[{lam = R0 Exp[I ph], rts, ws},
     rts = vv /. NSolve[vv^4 - vv^3 - lam == 0, vv, WorkingPrecision -> 40];
     ws = (rts - 1)/(4 rts - 3);
     If[R0 > 1, Module[{b = 1/(16 (R0^(1/4) - 1))}, upd["A3 top", Max[Abs[ws - 1/4]]/b]; ok = ok && Max[Abs[ws - 1/4]] <= b]];
     If[R0 <= 1/64, Module[{big = First[MinimalBy[rts, Abs[# - 1] &]], sm},
        sm = DeleteCases[rts, big];
        upd["A3 bottom big", Abs[(big - 1)/(4 big - 3)]/(176/149 R0)]; upd["A3 bottom small", Max[Abs[(sm - 1)/(4 sm - 3) - 1/3]]/(2/9 R0^(1/3))];
        ok = ok && Abs[(big - 1)/(4 big - 3)] <= 176/149 R0 && Max[Abs[(sm - 1)/(4 sm - 3) - 1/3]] <= 2/9 R0^(1/3)]]],
   {R0, {10^-8, 10^-4, 1/100, 1/64, 2, 10, 10^3, 10^6}}, {ph, phis}];
  (* C *)
  Do[Module[{q3 = N[Exp[-tq + I Pi/6], 40], lam = R0 Exp[I ph], rts, w, wc},
     rts = ww /. NSolve[(1 - ww) (1 - q3/ww) - lam == 0, ww, WorkingPrecision -> 40];
     w = First[MaximalBy[rts, Abs]]; wc = 2 lam/(-w + q3/w);
     upd["C top", Abs[wc - 2] R0/(67/25)]; ok = ok && Abs[wc - 2] <= (67/25)/R0],
   {R0, {4, 5, 10, 100, 10^5}}, {ph, phis}, {tq, {8, 12}}];
  Print["  max ratio observed/bound: ", N[worst, 4]];
  chk["T6 (sanity): every bound holds at every sample point", ok];
  chk["T6 (sanity): non-vacuity: the A1, A2, A3 and C bounds are reached to within a factor 4 somewhere (max ratio >= 1/4 for each)", AllTrue[Values[worst], # >= 1/4 &]]];

(* ================================================================================================= *)
section["T7  data/tails.m (written only if every check so far passed)"];
If[nFail == 0 && nCtrlSeen == nCtrl,
  Module[{out = <|
      "note" -> "agent w5-rest, w5r-a.wls (7 Oct 2026): the tails of the E7 local models (the E7 lem:E6Itails), exact constants. D(y) bounds the deviation of a root density dlog v/dlog lambda from its tropical slope at |lambda| = y; the consequence: |int over the horizontal ray from ell0 to the end of e^{h ell} N (density - slope) d ell| <= |e^{h ell0}| |N| D(|lambda(ell0)|)/(r - Re h) at the top, /(r + Re h) at the bottom.",
      "A1" -> <|"model" -> "v^2 - v = lambda", "density" -> "(v - 1)/(2v - 1) for v, v/(2v - 1) for 1 - v; the form dlog(v/(1 - v)) has -1/(2v - 1)",
         "bottom" -> <|"range" -> "|lambda| < 1/4", "perRoot" -> Function[yy, yy/(1 - 4 yy)], "form" -> Function[yy, 2 yy/(1 - 4 yy)], "order" -> 1, "slopes" -> "0 (root near 1), 1 (its partner near 0)"|>,
         "top" -> <|"range" -> "|lambda| > 1/4", "perRoot" -> Function[yy, (1/2) (4 yy - 1)^(-1/2)], "form" -> Function[yy, (4 yy - 1)^(-1/2)], "order" -> 1/2, "slopes" -> "1/2, 1/2"|>|>,
      "A2" -> <|"model" -> "v^3 - v^2 + lambda = 0", "density" -> "(1 - v)/(2 - 3v)",
         "top" -> <|"range" -> "|lambda| > 1", "perRoot" -> Function[yy, 1/(9 (yy^(1/3) - 1))], "order" -> 1/3, "slopes" -> "1/3 each"|>,
         "bottomE6" -> <|"range" -> "|lambda| <= 1/16", "bigRoot" -> Function[yy, Evaluate[C21E6 yy]], "smallRoots" -> Function[yy, Evaluate[C22E6 yy^(1/2)]], "orders" -> {1, 1/2}, "slopes" -> "0 (root near 1), 1/2, 1/2"|>,
         "bottomWide" -> <|"range" -> "|lambda| <= 1/8", "bigRoot" -> Function[yy, Evaluate[C21w yy]], "smallRoots" -> Function[yy, Evaluate[C22w yy^(1/2)]], "orders" -> {1, 1/2}|>,
         "bottomWide2" -> <|"range" -> "|lambda| <= 7/50 (< 4/27)", "bigRoot" -> Function[yy, Evaluate[C21w2 yy]], "smallRoots" -> Function[yy, Evaluate[C22w2 yy^(1/2)]], "orders" -> {1, 1/2}|>,
         "topWide" -> <|"range" -> "|lambda| > 4/27", "perRoot" -> Function[yy, (1/9) ((4/3 + yy^(1/3))/(yy - 4/27))^(1/2)], "order" -> 1/3, "note" -> "y^(1/3) D non-increasing on (4/27, oo)"|>|>,
      "A3" -> <|"model" -> "v^4 - v^3 - lambda = 0", "density" -> "(v - 1)/(4v - 3)",
         "top" -> <|"range" -> "|lambda| > 1", "perRoot" -> Function[yy, 1/(16 (yy^(1/4) - 1))], "order" -> 1/4, "slopes" -> "1/4 each"|>,
         "bottom" -> <|"range" -> "|lambda| <= 1/64", "bigRoot" -> Function[yy, 176/149 yy], "smallRoots" -> Function[yy, 2/9 yy^(1/3)], "orders" -> {1, 1/3}, "slopes" -> "0 (root near 1), 1/3 (three small roots)"|>,
         "cornerFormSlopes" -> "top 0; bottom -kappa_big/3"|>,
      "C" -> <|"model" -> "lambda = (1 - w)(1 - Q3/w), w the upper root, |Q3| <= e^{-8}", "density" -> "w_C = dlog(w^2/Q3)/dlog lambda = 2 lambda/(-w + Q3/w)",
         "top" -> <|"range" -> "|lambda| >= 4", "D" -> Function[yy, (67/25)/yy], "certifiedConstant" -> KtC, "order" -> 1, "slope" -> 2|>|>,
      "strip" -> {-1/3, 1/4}, "splittingStrip" -> {-1/3, 0}, "puiseux" -> puis, "scripts" -> {"w5r-a.wls", "w5r-lib.wl"}|>},
   Global`pkgPut[out, myDir <> "data/tails.m"];
   chk["T7: data/tails.m written and re-read", Global`pkgGet[myDir <> "data/tails.m"]["strip"] === {-1/3, 1/4}]],
  Print["  not written: some check failed"]];

summaryExit[];
