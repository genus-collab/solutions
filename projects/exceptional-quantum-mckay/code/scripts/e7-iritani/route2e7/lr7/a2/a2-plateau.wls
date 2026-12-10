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
(* a2-plateau.wls -- agent a2: the node plateau for E7 (lem:E6Iplateau with the E7 node data), exact in h and in Q3.
   E7 node data: C = E_3, neighbours 2, 4, 7 (e^{<a3,X'>} = w3^2/(Q3 w2 w4 w7)); x3 = <alpha_3, X> = t - i pi/6 (marks_3 = 4, d_3 = 1), Q3 = e^{-x3},
   r = e^{-x3/2} = e^{i pi/12} e^{-t/2}; kappa_C = e^{<omega_3, X>} (level 102, phase -67 pi/12).  Model lambda = (1 - w)(1 - Q3/w).
   CLOSED FORMS (as E6, eq:E6IKCp and lem:E6Iplateau (b)): K_C+ = sum_k ((-h)_k/k!)^2 Q3^k [x3 + 2 psi(k+1) - 2 psi(k-h)], K_C- = K_C+ + 2 pi i 2F1(-h,-h;1;Q3).
   P1  the derivation steps (Euler integral on the negative real axis, DLMF 15.6.5 form) against the log series, at E7's Q3;
   P2  quadrature of the DEFINITIONS K_C-, K_C+ (rays from (1 -+ r)^2, upper root) at 4 h x t in {20, 8, 5}, the loop and the passage of
       rmk:E6Iplateauother, against the closed forms (1e-30); and at t = 6/5 (outside the lemma's t >= 5; reported separately);
   P3  the geometry of lem:E6Iplateau (b) for arg r = pi/12, t >= 5; the leading terms at t = 20; the J-basis columns (W, R);
   P4  the C-turn (c): the turn around lambda*_+ exchanges the two roots; the folded outgoing leg on the lower root is -K_C+;
   P5  the closed form A^{-1}_pred (e7lg-k2.m: LW, LR) decomposed into K_C- and K_C+ per ray, and per label with R(q)^{-1} (R-E7-proof.txt);
   P6  controls. *)
$HistoryLength = 0;
a2Dir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
Global`pkgGet[a2Dir <> "a2-lib.wl"];
proj = Global`pkgVProj;
Print["a2-plateau.wls   ", DateString[]];
hs = {-1/50 - I, -3/10 + I/5, -3/20, -2/5 + 7 I/10};
ts = {20, 8, 5};
x3Of[t_] := t - I Pi/6;              (* x_3 = <alpha_3, xi + t d> = -2 pi i 4/48 + t *)
Kser = 60;

section["P1  the steps of the derivation at E7's Q3"];
b1 = Table[Module[{x3 = x3Of[t], Q, eul, dl, ser},
     Q = Exp[-x3];
     eul = NIntegrate[y^(-h - 1) (1 + y)^h (y + Q)^h, {y, 0, Abs[Q], 1, 10, Infinity}, WorkingPrecision -> 50, PrecisionGoal -> 30, MaxRecursion -> 40, Method -> "DoubleExponential"];
     dl = N[Beta[-h, -h] Hypergeometric2F1[-h, -h, -2 h, 1 - Q], 60];
     ser = N[KCpSer[h, Q, x3], 60];
     {h, t, relErr[eul, ser], relErr[dl, ser]}], {h, hs[[2 ;; 3]]}, {t, {5, 6/5}}];
Do[Print["  h = ", InputForm[r[[1]]], ", t = ", r[[2]], ":  |Euler integral/series - 1| = ", sfE[r[[3]]], ",  |B(-h,-h) 2F1(-h,-h;-2h;1-Q)/series - 1| = ", sfE[r[[4]]]], {r, Flatten[b1, 1]}];
chk["P1: the Euler integral on the negative axis and the DLMF 15.6.5 form both equal the log series K_C+ at E7's Q3 = e^{i pi/6 - t} (to 1e-25)",
  AllTrue[Flatten[b1, 1], #[[3]] < 10^-25 && #[[4]] < 10^-25 &]];

section["P2  quadrature of the definitions"];
kCnum[h_, t_, sgn_, rootPick_: "big"] := Module[{x3 = x3Of[t], Q, r, lamStar, logc, f, pick, ubr, U2 = 8, s2, main, Z2},
   Q = N[Exp[-x3], 80]; r = N[Exp[-x3/2], 80];
   lamStar = (1 + sgn r)^2; logc = 2 Log[1 + sgn r];
   pick = If[rootPick === "big", First[SortBy[#, -Abs[#] &]] &, First[SortBy[#, Abs[#] &]] &];
   f[u_?NumericQ] := Module[{s = 1 + u^2, Z}, Z = pick[rootsC[lamStar s, Q]]; Exp[h (logc + Log[s])] omC[Z, Q] lamStar 2 u];
   ubr = Union[Select[Sqrt[Abs[r]] 2^Range[-4, 12], # < 1 &], {0, 1, 2, 4, U2}];
   main = nint[f, ubr];
   s2 = 1 + U2^2; Z2 = pick[rootsC[N[lamStar s2, wp + 20], Q]];
   main + If[rootPick === "big",
     topTail[h, logc, 1, {{2, Function[{y, ee}, y^2 + lamStar y - (1 + Q) ee y + Q ee^2], {-lamStar, N[0, 100]}, Z2}}, 0, s2, Kser],
     topTail[h, logc, 1, {{2, Function[{y, ee}, y^2 + lamStar y - (1 + Q) ee y + Q ee^2], {-lamStar, N[0, 100]}, Z2}}, -4, s2, Kser]]];
(* run 1 (logs/a2-plateau-run1.log) used s1 = 1/10 at every t: at t = 6/5 the bottom Puiseux series (radius |lambda*_-| = 0.241 there) converged
   only to ~1e-28 at the junction (ratio 0.41, 60 terms), and the informational t = 6/5 check failed at 3.3e-28 > 1e-30; the junction is now
   s1 = min(1/10, |lambda*_-|/10): 0.085 at t = 5, 0.09999 at t = 20, 0.024 at t = 6/5 (run 2: the passage agrees to < 1e-63 at every t) *)
pCnum[h_, t_] := Module[{x3 = x3Of[t], Q, c = -1, logc = I Pi, f, s1, s2 = 64, bot, mid, Z1, Z2},
   Q = N[Exp[-x3], 80]; s1 = Min[1/10, Rationalize[N[Abs[(1 - Exp[-x3/2])^2]/10, 20], 10^-12]];
   f[s_?NumericQ] := Module[{Z = First[SortBy[rootsC[c s, Q], -Abs[#] &]]}, Exp[h (logc + Log[s])] omC[Z, Q] c];
   Z1 = First[SortBy[rootsC[N[c s1, wp + 20], Q], -Abs[#] &]]; Z2 = First[SortBy[rootsC[N[c s2, wp + 20], Q], -Abs[#] &]];
   bot = bottomFP[h, logc, 1, {{2, 0, Function[{y, mu}, y^2 - (1 + Q - c mu) y + Q], {N[1, 100], Q}, Z1}}, 0, s1, Kser];
   mid = nint[f, Union[{s1, 1/2, 1, 2, 4, 8, 16, 32, s2}, If[s1 < 1/10, {1/10}, {}]]];
   bot + mid + topTail[h, logc, 1, {{2, Function[{y, ee}, y^2 + c y - (1 + Q) ee y + Q ee^2], {N[-c, 100], N[0, 100]}, Z2}}, 0, s2, Kser]];
loopNum[h_, t_, N0_: 512] := Module[{x3 = x3Of[t], Q, rho, zs},
   Q = N[Exp[-x3], 80]; rho = Sqrt[Abs[Q]];
   zs = Table[rho Exp[2 Pi I (j + 1/3)/N0], {j, 0, N0 - 1}];
   Total[Exp[h Log[(1 - #) (1 - Q/#)]] & /@ zs] 2 I (2 Pi/N0)];
res = <||>;
runPl[h_, t_] := Module[{t0 = AbsoluteTime[], x3 = x3Of[t], Q, v, cf},
   Q = Exp[-x3];
   v = <|"KCm" -> kCnum[h, t, -1], "KCp" -> kCnum[h, t, 1], "loop" -> loopNum[h, t], "PC" -> pCnum[h, t]|>;
   cf = <|"KCm" -> KCmSer[h, N[Q, 80], x3], "KCp" -> KCpSer[h, N[Q, 80], x3], "loop" -> loopCf[h, N[Q, 80]], "PC" -> PCcf[h, N[Q, 80]]|>;
   res[{h, t}] = <|"num" -> v, "cf" -> cf|>;
   Print["  h = ", InputForm[h], ", t = ", t, " (|Q3| = ", sfE[Abs[N[Q]]], ")   (", Round[AbsoluteTime[] - t0, 0.1], " s)"];
   Do[Print["     ", StringPadRight[k, 5], " quadrature ", s12[v[k]], "   closed form ", s12[cf[k]], "   rel. error ", sfE[relErr[v[k], cf[k]]],
      "  (tracked precision ", Round[Precision[v[k]]], ")"], {k, Keys[v]}]];
Do[runPl[h, t], {h, hs}, {t, ts}];
main = Select[Keys[res], MemberQ[ts, #[[2]]] &];
Do[chk["P2: " <> k <> " quadrature = closed form to 1e-30 at all 4 h x t in {20, 8, 5} (tracked precision >= 35)",
   AllTrue[main, relErr[res[#]["num"][k], res[#]["cf"][k]] < 10^-30 && Precision[res[#]["num"][k]] >= 35 &]], {k, {"KCm", "KCp", "loop", "PC"}}];
chk["P2: K_C- - K_C+ = 2 pi i 2F1(-h,-h;1;Q3) = loop/2 on the quadrature values (1e-30)",
  AllTrue[main, relErr[res[#]["num"]["KCm"] - res[#]["num"]["KCp"], res[#]["num"]["loop"]/2] < 10^-30 &]];
Do[runPl[h, 6/5], {h, hs[[2 ;; 3]]}];
chk["P2 (outside the lemma's range t >= 5, informational): the four closed forms also hold at t = 6/5 (|Q3| = 0.30) to 1e-30 at 2 h",
  AllTrue[Select[Keys[res], #[[2]] == 6/5 &], Function[key, AllTrue[{"KCm", "KCp", "loop", "PC"}, relErr[res[key]["num"][#], res[key]["cf"][#]] < 10^-30 &]]]];

section["P3  geometry (arg r = pi/12), leading terms, J-basis"];
Module[{rho, th = Pi/12, aP, aM, ok},
  (* for r = rho e^{i pi/12}, 0 < rho <= e^{-5/2}: directions of Sigma_+- and of I, and the side of 0 *)
  aP[rho_] := 2 Arg[1 + rho Exp[I th]]; aM[rho_] := 2 Arg[1 - rho Exp[I th]];
  ok = AllTrue[Table[N[Exp[-5/2] k/200, 30], {k, 1, 200}], Function[p, 0 < aP[p] < 0.2 && -0.2 < aM[p] < 0 && aP[p] < th &&
       Re[(0 - (1 - p Exp[I th])^2) Conjugate[Exp[I th - I Pi/2]]] < 0]];
  chk["P3a: for |r| <= e^{-5/2}, arg r = pi/12: Sigma_+ leaves lambda*_+ at angle in (0, 0.2) (< pi/12, the direction of I), Sigma_- leaves lambda*_- at angle in (-0.2, 0), and 0 lies on the counterclockwise side of the line through I (200 sample radii)", ok]];
Do[Module[{x3 = x3Of[20], rm, rp},
   rm = relErr[res[{h, 20}]["num"]["KCm"], KCmLead[h, x3]]; rp = relErr[res[{h, 20}]["num"]["KCp"], KCpLead[h, x3]];
   res[{"lead", h}] = {rm, rp};
   Print["  t = 20, h = ", InputForm[h], ": |K_C-/(x3 + 2 pi i - 2 H_{-1-h}) - 1| = ", sfE[rm], ",  |K_C+/(x3 - 2 H_{-1-h}) - 1| = ", sfE[rp],
    "   (|Q3 x3| = ", sfE[Abs[N[Exp[-x3] x3]]], ")"]], {h, hs}];
chk["P3b: at t = 20 the leading terms hold to 1e-6 relative (first omitted term ~ h^2 Q3 (x3 + ..), |Q3 x3| = 4e-8)", AllTrue[hs, Max[res[{"lead", #}]] < 10^-6 &]];
Module[{sol, aW, a1, zz, x3, c},
  sol = First[Solve[Thread[CoefficientList[aW (-x3) + a1 zz - (x3 + c), x3] == 0], {aW, a1}]];
  chk["P3c: with J_{1_C} = z kappa_C^h and J_{omega_C} = -x3 kappa_C^h (the E7 analogue of eq:E6Iscale, P3's input): kappa_C^h (x3 + c) = -J_omega + (c/z) J_1C, so kappa^h K_C-+ have (W, z A_1C) = (-1, 2 pi i [C-] - 2 H_{-1-h}): W = -1, R = 2i (C-), 0 (C+) in z A_1C = 2 W H + pi R",
   (aW /. sol) == -1 && Simplify[(zz a1 /. sol) - c] === 0]];

section["P4  the C-turn at lambda*_+ (lem:E6Iplateau (c))"];
Module[{t = 5, Q, r, lp, Zup, path, cur, ok = True, nst = 4000, rad, Zend, other},
  Q = N[Exp[-x3Of[t]], 50]; r = N[Exp[-x3Of[t]/2], 50]; lp = (1 + r)^2;
  (* start on Sigma_+ at lambda = lambda*_+ (1 + eps) on the upper root, go once counterclockwise around lambda*_+ on |lambda - lambda*_+| = eps |lambda*_+| *)
  rad = Abs[r]/10;
  cur = First[SortBy[rootsC[lp + rad, Q], -Abs[#] &]];
  Do[Module[{lam = lp + rad Exp[2 Pi I k/nst], new}, new = rootsC[lam, Q]; cur = First[SortBy[new, Abs[# - cur] &]]], {k, 1, nst}];
  Zend = cur; other = Q/First[SortBy[rootsC[lp + rad, Q], -Abs[#] &]];
  Print["  after one turn around lambda*_+ (radius |r|/10, t = 5): |Z_end - Q3/Z_up| = ", sfE[Abs[Zend - other]], ",  |Z_end - Z_up| = ", sfE[Abs[Zend - Q/other]]];
  chk["P4a: one counterclockwise turn around lambda*_+ alone carries the upper root to the lower root Q3/Z_up", Abs[Zend - other] < 10^-30 && Abs[Zend - Q/other] > 10^-3];
  Module[{h0 = -3/10 + I/5, low, up},
   low = kCnum[h0, t, 1, "small"]; up = res[{h0, 5}]["num"]["KCp"];
   Print["  int over Sigma_+ on the lower root of lambda^h dlog(Z^2/Q3): ", s12[low], ";  -K_C+ = ", s12[-up], ";  rel. ", sfE[relErr[low, -up]]];
   chk["P4b: the folded outgoing leg: int_{Sigma_+} lambda^h dlog(Z_low^2/Q3) = -K_C+ (1e-30), so the C-turn of omega_gamma at lift k is -<gamma, alpha_3> q^{2k} K_C+",
    relErr[low, -up] < 10^-30]]];

section["P5  the closed form A^{-1}_pred decomposed into K_C- and K_C+ (per ray, and per label with R(q)^{-1})"];
k2 = Global`pkgGet[proj <> "/work/eki/data/e7lg-k2.m"];
LW = "LW" /. k2; LR = "LR" /. k2;
Print["  rays ", "rays" /. k2, ";  LW = ", InputForm[LW], ";  LR = ", InputForm[LR]];
cm = Expand[LR/(2 I)]; cp = Expand[-LW - cm];
Print["  per ray: c_- = R/(2i) = ", InputForm[cm], ";   c_+ = -W - c_- = ", InputForm[cp]];
laurentZ[p_] := Module[{e = Expand[p q^60]}, PolynomialQ[e, q] && AllTrue[CoefficientList[e, q], IntegerQ]];
chk["P5a: per ray, c_- = R/(2i) and c_+ = -W - c_- are integer Laurent polynomials in q (so the (omega_C, 1_C) columns are c_- K_C- + c_+ K_C+ in the J-basis)",
  AllTrue[Join[cm, cp], laurentZ]];
labs = {"1", "1'", "2", "2'", "2''", "3", "3'", "4"};
Rm = {{0, 1, 0, 0, 1, 0, 1, 0}, {0, 0, q^2, 0, 0, 0, 0, q^2}, {0, -1, 0, 0, 1, 0, 1, 0}, {-q^6, 0, 0, 0, q^6, q^6, 0, 0},
   {0, 0, q^8, q^8, 0, 0, 0, 0}, {q^4, 0, 0, 0, q^4, q^4, 0, 0}, {0, 0, 0, 1, 0, 0, 0, 1}, {0, 0, 0, 0, 0, q^2, q^2, 0}};
Print["  R(q) (R-E7-proof.txt section 10; columns 1, 1', 2, 2', 2'', 3, 3', 4): det = ", Factor[Det[Rm]]];
RmFile = Global`pkgGet[proj <> "/work/route2e7/rE7/data/e7-R.m"]["R"] /. qQ -> q;
chk["P5b: R(q) as typed from R-E7-proof.txt equals the certified-assembly file work/route2e7/rE7/data/e7-R.m, and det R(q) = 16 q^22",
  Expand[RmFile - Rm] === ConstantArray[0, {8, 8}] && Simplify[Det[Rm] - 16 q^22] === 0];
cmT = Expand[Simplify[Inverse[Rm] . cm]]; cpT = Expand[Simplify[Inverse[Rm] . cp]];
Do[Print["    label ", StringPadRight[labs[[i]], 4], ": c_-(T) = ", InputForm[cmT[[i]]], ",  c_+(T) = ", InputForm[cpT[[i]]]], {i, 8}];
chk["P5c (observed): per label (T = R^{-1} Pi), c_-(T_b) and c_+(T_b) are integer Laurent polynomials in q", AllTrue[Join[cmT, cpT], laurentZ]];
Print["  (observed, for the bookkeeping agent: the labels with c_-(T_b) != 0 are ", Pick[labs, (# =!= 0) & /@ cmT], "; with c_+(T_b) != 0: ", Pick[labs, (# =!= 0) & /@ cpT], ")"];
res["P5"] = <|"cmRay" -> cm, "cpRay" -> cp, "cmT" -> AssociationThread[labs -> cmT], "cpT" -> AssociationThread[labs -> cpT]|>;

section["P6  controls"];
ctrl["dropping the loop term: the K_C- quadrature against the K_C+ closed form misses by > 1e-20 at all (h, t)",
  AllTrue[main, relErr[res[#]["num"]["KCm"], res[#]["cf"]["KCp"]] > 10^-20 &]];
Module[{bad = Table[relErr[res[{h, 20}]["num"]["KCp"], x3Of[20] - 2 HarmonicNumber[h]], {h, hs}]},
  Print["  K_C+ at t = 20 against x3 - 2 H_h (H_h in place of H_{-1-h}): rel. miss ", sfE /@ bad];
  ctrl["H_h in place of H_{-1-h}: the leading form misses K_C+ at t = 20 by > 1e-6 at every h", AllTrue[bad, # > 10^-6 &]]];
Module[{wl = Table[kCnum[h, 5, -1, "small"], {h, Take[hs, 2]}]},
  ctrl["the other half (|Z| < |r|) gives -K_C- (misses K_C- by > 1e-20, equals -K_C- to 1e-30)",
   AllTrue[Range[2], relErr[wl[[#]], res[{hs[[#]], 5}]["cf"]["KCm"]] > 10^-20 && relErr[-wl[[#]], res[{hs[[#]], 5}]["cf"]["KCm"]] < 10^-30 &]]];
ctrl["the other lift of log lambda (log lambda + 2 pi i, factor q^2) misses by > 1e-20",
  AllTrue[hs, relErr[qq[#]^2 res[{#, 5}]["num"]["KCm"], res[{#, 5}]["cf"]["KCm"]] > 10^-20 &]];
ctrl["E6's node data (x3 = t - i pi/4) in place of E7's misses the E7 quadrature of K_C+ at t = 5 by > 1e-20",
  AllTrue[hs, relErr[res[{#, 5}]["num"]["KCp"], KCpSer[#, N[Exp[-(5 - I Pi/4)], 80], 5 - I Pi/4]] > 10^-20 &]];
Global`pkgPut[<|"note" -> "agent a2, a2-plateau: the E7 node plateau integrals (quadrature vs closed forms; keys {h, t}), leading terms, P5 decomposition.",
   "hs" -> hs, "ts" -> ts, "res" -> res|>, a2Dir <> "data/a2-plateau.m"];
Print["  wrote data/a2-plateau.m"];
summaryExit[];
