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
Global`pkgVerbatim = {"route2e7/lr7/p3/e7-JZ-leading.m", "route2e7/lr7d4/d12/data/d12-a.m", "route2e7/lr7d4/d12/data/d12.m", "route2e7/lr7d5/w5-rep/data/rep-paths.m", "route2e7/lr7d5/w5-split/data/split.m", "route2e7/lr7m6/m6-K/data/K.m", "route2e7/lr7c23/c2-link/data/link.m", "route2e7/lr7c23/c2-link/", "route2e7/lr7c23/c3-one/", "route2e7/lr7c23/c3-two/"};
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
(* vr3-c.wls -- agent v-rev3 (C4 review): an INDEPENDENT re-check of the link inequalities of C2 (lem:E6Iencl (c) for E7) with my own
   arithmetic (not the pinned vt-arith.wl, not c2-link's lkEval): the certified tracker balls of the final run (fx-15 startBalls at t = 5;
   also fx-14 endBalls at t = 5 and fx-18 endBalls at t = 6) against MY enclosures of ell1_c(t) + 2 pi i Z + closed disc(0, E_c(t)).
   (others) real parts of ball b miss [Re ell1_c - E_c, Re ell1_c + E_c] for every c != b;  (lift) sup |Im(z_b - y)| + rho_b + E_b < pi over
   y in my enclosure of Im(ell1_b + 2 pi i N_b);  (own) consistency: the ball meets ell1_b + 2 pi i N_b + closed disc(0, E_b).
   Also: the balls are those of the job results recorded in the certified assembly, and they sit at T1 (start) / T2 (end). *)
$HistoryLength = 0;
myDir = DirectoryName[First[$ScriptCommandLine]];
e7c3 = ParentDirectory[myDir];
proj = Global`pkgVProj;
cert = proj <> "/cluster/e7-track-final";
c1file = proj <> "/work/route2e7/lr7c1/c1-asm/data/e7-enclosures-t5.m";
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
nP = 0; nF = 0; nC = 0; nCok = 0; failL = {};
chk[nm_, ok_] := (If[TrueQ[ok], nP++; Print["PASS  ", nm], nF++; AppendTo[failL, nm]; Print["FAIL  ", nm]]; TrueQ[ok]);
ctl[nm_, det_] := (nC++; If[TrueQ[det], nCok++; Print["PASS  CONTROL detected: ", nm], nF++; AppendTo[failL, "CONTROL " <> nm]; Print["FAIL  CONTROL NOT detected: ", nm]]);
T00 = AbsoluteTime[];
Print["vr3-c.wls  ", DateString[], "  ", $Version];

(* ---------- arithmetic and constants (as in vr3-b.wls: Gauss pi, Machin-like log 2, atanh log 3, log 5, cisPi, expNegI; 2^-160) ---------- *)
$Bt = 160; g2 = 2^$Bt;
dn[x_] := Floor[x g2]/g2; up[x_] := Ceiling[x g2]/g2;
ivR[{a_, b_}] := {dn[a], up[b]};
iAdd[{a_, b_}, {c_, d_}] := ivR[{a + c, b + d}];
iNeg[{a_, b_}] := {-b, -a};
iSub[x_, y_] := iAdd[x, iNeg[y]];
iMul[{a_, b_}, {c_, d_}] := With[{p = {a c, a d, b c, b d}}, ivR[{Min[p], Max[p]}]];
iSc[{a_, b_}, q_] := ivR[If[q >= 0, {q a, q b}, {q b, q a}]];
iWid[{a_, b_}, e_] := ivR[{a - e, b + e}];
iMax[{a_, b_}] := Max[Abs[a], Abs[b]];
isqrt[n_Integer] := Module[{x, y}, If[n < 2, Return[n]]; x = 2^(Quotient[BitLength[n], 2] + 1); y = Quotient[x + Quotient[n, x], 2];
   While[y < x, x = y; y = Quotient[x + Quotient[n, x], 2]]; If[! (x^2 <= n < (x + 1)^2), Abort[]]; x];
sqrtUp[q_] := (isqrt[Ceiling[q 4^$Bt]] + 1)/2^$Bt;
zAdd[{a_, b_}, {c_, d_}] := {iAdd[a, c], iAdd[b, d]};
zSub[{a_, b_}, {c_, d_}] := {iSub[a, c], iSub[b, d]};
zMul[{a_, b_}, {c_, d_}] := {iSub[iMul[a, c], iMul[b, d]], iAdd[iMul[a, d], iMul[b, c]]};
zSc[{a_, b_}, q_] := {iSc[a, q], iSc[b, q]};
zScI[{a_, b_}, x_] := {iMul[a, x], iMul[b, x]};
zWid[{a_, b_}, e_] := {iWid[a, e], iWid[b, e]};
zAbsUp[{a_, b_}] := sqrtUp[iMax[a]^2 + iMax[b]^2];
zZero = {{0, 0}, {0, 0}};
atanBr[x_, n_] := Module[{sm = Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, 2 n}]}, {sm - x^(4 n + 3)/(4 n + 3), sm}];
atanhBr[x_, n_] := Module[{sm = Sum[x^(2 k + 1)/(2 k + 1), {k, 0, n}]}, {sm, sm + x^(2 n + 3)/((2 n + 3) (1 - x^2))}];
Module[{a18 = atanBr[1/18, 30], a57 = atanBr[1/57, 25], a239 = atanBr[1/239, 15]},
  piI = ivR[{48 a18[[1]] + 32 a57[[1]] - 20 a239[[2]], 48 a18[[2]] + 32 a57[[2]] - 20 a239[[1]]}]];
Module[{h1 = atanhBr[1/26, 40], h2 = atanhBr[1/4801, 10], h3 = atanhBr[1/8749, 10]},
  lg2I = ivR[{18 h1[[1]] - 2 h2[[2]] + 8 h3[[1]], 18 h1[[2]] - 2 h2[[1]] + 8 h3[[2]]}]];
lg3I = iSc[atanhBr[1/2, 130], 2]; lg5I = iSc[atanhBr[2/3, 230], 2];
inQ[{a_, b_}, x_] := a <= x <= b;
cisPi[q0_] := cisPi[q0] = Module[{q = Mod[q0, 2], k, qq, th, thm, hw, K = 70, S, rem, z},
   k = Floor[2 q]; qq = q - k/2; th = iSc[piI, qq]; thm = (th[[1]] + th[[2]])/2; hw = (th[[2]] - th[[1]])/2;
   S = 1 + Sum[(I thm)^jj/jj!, {jj, 1, K}]; rem = 2 thm^(K + 1)/(K + 1)!;
   z = {ivR[{Re[S] - rem - hw, Re[S] + rem + hw}], ivR[{Im[S] - rem - hw, Im[S] + rem + hw}]};
   Do[z = {iNeg[z[[2]]], z[[1]]}, {k}]; z];
expNegI[x_] := expNegI[x] = Module[{m = 0, y = x, K = 50, S, elo, ehi},
   While[y > 1/2, y = y/2; m++];
   S = 1 + Sum[y^jj/jj!, {jj, 1, K}]; elo = dn[S]; ehi = up[S + 2 y^(K + 1)/(K + 1)!];
   Do[elo = dn[elo^2]; ehi = up[ehi^2], {m}];
   {dn[1/ehi], up[1/elo]}];
chk["(sanity) my constants contain the 100-digit values: pi, log 2, log 3, log 5, e^{i pi q} (q in (1/24) Z), e^{-5/2}, e^{-3}",
  inQ[piI, N[Pi, 100]] && inQ[lg2I, N[Log[2], 100]] && inQ[lg3I, N[Log[3], 100]] && inQ[lg5I, N[Log[5], 100]] &&
   AllTrue[Range[0, 47]/24, Function[q, inQ[cisPi[q][[1]], N[Cos[Pi q], 100]] && inQ[cisPi[q][[2]], N[Sin[Pi q], 100]]]] &&
   inQ[expNegI[5/2], N[Exp[-5/2], 100]] && inQ[expNegI[3], N[Exp[-3], 100]]];

(* ---------- inputs ---------- *)
chk["C1 file sha256 01c527bf...", sha[c1file] === "01c527bfe2397009895f5593d39b5d623cc3a46b4a8d9687e8ac59b7d9237c6e"];
chk["assembly.m sha256 4fe82fa1... (the certified assembly)", sha[cert <> "/results/jobs/assembly.m"] === "4fe82fa117d3ee1502d49e7a16e36ecc6fd968f417d92e535275c9175512b871"];
asm = Global`pkgGet[cert <> "/results/jobs/assembly.m"];
asmJobs = Association[Rule @@@ asm["inputs"]["jobs"]];
jobF[jn_] := cert <> "/results/jobs/" <> jn <> "/result.m";
chk["fx-14, fx-15, fx-18 result.m are the files recorded in the certified assembly (sha256), CERTIFIED, fixed, no events",
  AllTrue[{"fx-14", "fx-15", "fx-18"}, Function[jn, sha[jobF[jn]] === asmJobs[jn <> "/result.m"] &&
     Module[{j = Global`pkgGet[jobF[jn]]}, j["status"] === "CERTIFIED" && j["mode"] === "fixed" && j["events"] === {}]]] && asm["certified"] === True];
j14 = Global`pkgGet[jobF["fx-14"]]; j15 = Global`pkgGet[jobF["fx-15"]]; j18 = Global`pkgGet[jobF["fx-18"]];
chainQ[j_] := Module[{sb = j["subs"]}, sb[[1, "t"]] === j["T1"] && AllTrue[Range[Length[sb] - 1], sb[[#, "t"]] + sb[[#, "rho"]] === sb[[# + 1, "t"]] &] &&
    sb[[-1, "t"]] + sb[[-1, "rho"]] === j["T2"]];
chk["fx-15 runs from T1 = 5 (startBalls = the first subinterval's left balls, at s = -1/2, i.e. t = T1), fx-14 ends at 5, fx-18 ends at 6; the subintervals chain exactly",
  j15["T1"] === 5 && j14["T2"] === 5 && j18["T2"] === 6 && chainQ[j15] && chainQ[j14] && chainQ[j18]];
enc = Global`pkgGet[c1file]; link = Global`pkgGet[e7c3 <> "/c2-link/data/link.m"];
trk = {"2", "4", "2'", "1", "1'", "2''", "3'", "3"};
NN = {5, 4, 4, 0, 4, 4, 4, 4};
chk["the C1 tracker order is (2, 4, 2', 1, 1', 2'', 3', 3) (the tracker's defdata labels) and the link's N is the N tested here", enc["trackerOrder"] === trk && link["Nlist"] === NN];

(* ---------- my enclosure of ell1_b(t) (exact t), from the C1 data: L t + i pi phase + log lambda*_can + Log(1 + c) ---------- *)
bnd[j_] := enc["bounds"][trk[[j]]];
isCJ[j_] := MemberQ[{"C+", "C-"}, bnd[j]["corner"]];
logVec[q_] := Module[{v = {0, 0, 0}}, Do[v[[Position[{2, 3, 5}, f[[1]]][[1, 1]]]] += f[[2]], {f, If[Numerator[q] > 1, FactorInteger[Numerator[q]], {}]}];
   Do[v[[Position[{2, 3, 5}, f[[1]]][[1, 1]]]] -= f[[2]], {f, If[Denominator[q] > 1, FactorInteger[Denominator[q]], {}]}]; v];
sigC = Table[Which[! isCJ[j], 0, bnd[j]["logLamStarCan"] === 2 Log[1 + Global`r], 1, bnd[j]["logLamStarCan"] === 2 Log[1 - Global`r], -1, True, Abort[]], {j, 8}];
lvec = Table[If[isCJ[j], {0, 0, 0}, logVec[Abs[bnd[j]["lamstar"]]]], {j, 8}];
argq = Table[If[isCJ[j], 0, If[bnd[j]["lamstar"] < 0, 1, 0]], {j, 8}];
chk["log lambda*_can = log|lambda*| + i pi arg exactly at the arm corners, 2 Log(1 +- r) at C (C+: +, C-: -)",
  AllTrue[Range[8], Function[j, If[isCJ[j], True, Simplify[bnd[j]["logLamStarCan"] - (lvec[[j]] . Log[{2, 3, 5}] + I Pi argq[[j]])] === 0]]] &&
   sigC === {0, -1, 0, 1, 0, 0, 0, 0}];
marks7 = {2, 3, 4, 3, 2, 1, 2}; dd7 = {1, 1, 1, 2, 3, 4, 5};
cTermsJ = Table[Map[Function[cr, Module[{ev = cr[[1]], cf = cr[[2]]},
      {Abs[cf], Mod[Take[ev, 7] . marks7/24 + ev[[8]]/12 + If[cf < 0, 1, 0], 2], Take[ev, 7] . (2 dd7) + ev[[8]]}]],
    CoefficientRules[Expand[bnd[j]["c"]], Join[Array[Global`Qv, 7], {Global`r}]]], {j, 8}];
chk["the terms of c_b reproduce the C1 file's cAlongPathS exactly", AllTrue[Range[8],
   Simplify[ComplexExpand[Expand[bnd[#]["cAlongPathS"] - Total[Map[Function[tt, tt[[1]] Exp[I Pi tt[[2]]] Global`s^tt[[3]]], cTermsJ[[#]]]]]]] === 0 &]];
(* Log(1 + z) = sum_{k=1}^{K} (-1)^(k+1) z^k/k + R, |R| <= rho^(K+1)/((K+1)(1 - rho)), rho >= |z|, rho < 1/2; K = 60 (run 2 used K = 3,
   which is rigorous but leaves a remainder ~2e-5 at C at t = 5, too coarse for the comparison with c2-link's sharp margins) *)
log1pRect[z_] := Module[{rho = zAbsUp[z], K = 60, pw = z, acc = z},
   If[! (rho < 1/2), Print["log1pRect: |z| not < 1/2"]; Abort[]];
   Do[pw = zMul[pw, z]; acc = zAdd[acc, zSc[pw, (-1)^(k + 1)/k]], {k, 2, K}];
   zWid[acc, up[rho^(K + 1)/((K + 1) (1 - rho))]]];
psiRect[j_, sI_] := Module[{z, res},
   z = Fold[zAdd, zZero, Map[zScI[zSc[cisPi[#[[2]]], #[[1]]], {dn[sI[[1]]^#[[3]]], up[sI[[2]]^#[[3]]]}] &, cTermsJ[[j]]]];
   res = log1pRect[z];
   If[isCJ[j], res = zAdd[res, zSc[log1pRect[zSc[zScI[cisPi[1/12], sI], sigC[[j]]]], 2]]];
   res];
lgI[v_] := iAdd[iAdd[iSc[lg2I, v[[1]]], iSc[lg3I, v[[2]]]], iSc[lg5I, v[[3]]]];
ell1Rect[j_, tv_] := Module[{sI = expNegI[tv/2], ps},
   ps = psiRect[j, sI];
   {iAdd[iAdd[{bnd[j]["level"] tv, bnd[j]["level"] tv}, lgI[lvec[[j]]]], ps[[1]]], iAdd[iSc[piI, bnd[j]["phaseOverPi"] + argq[[j]]], ps[[2]]]}];
EupT[j_, tv_] := up[Total[Map[#[[2]] expNegI[tv/2][[2]]^#[[1, 1]] &, CoefficientRules[bnd[j]["Epoly"], {Global`s}]]]];
chk["(sanity) my ell1 rectangles contain the C1 Function's 80-digit values at t = 5 and 6",
  AllTrue[Flatten[Table[Module[{v = N[bnd[j]["ell1"][tv], 80], z = ell1Rect[j, tv]}, inQ[z[[1]], Re[v]] && inQ[z[[2]], Im[v]]], {j, 8}, {tv, {5, 6}}]], TrueQ]];

(* ---------- the link test ---------- *)
linkTest[balls_, tv_, Nv_, mapLab_] := Module[{E1 = Table[EupT[j, tv], {j, 8}], R = Table[ell1Rect[j, tv], {j, 8}], rows},
   rows = Table[Module[{bz = balls[[b]], c0 = mapLab[[b]], reB, others, gaps, imI, liftM, own},
      reB = {Re[bz[[1]]] - bz[[2]], Re[bz[[1]]] + bz[[2]]};
      gaps = Table[If[c == c0, Infinity, Module[{reC = iWid[R[[c, 1]], E1[[c]]]}, Max[reB[[1]] - reC[[2]], reC[[1]] - reB[[2]]]]], {c, 8}];
      others = Min[gaps] > 0;
      imI = iAdd[R[[c0, 2]], iSc[piI, 2 Nv[[c0]]]];
      liftM = piI[[1]] - (Max[Abs[Im[bz[[1]]] - imI[[1]]], Abs[Im[bz[[1]]] - imI[[2]]]] + bz[[2]] + E1[[c0]]);
      (* own: the distance from the ball's centre to the rectangle ell1 + 2 pi i N is at most rho + E (necessary for an enclosure of a root) *)
      own = Module[{rx = R[[c0, 1]], ry = imI, cx = Re[bz[[1]]], cy = Im[bz[[1]]], dx, dy},
        dx = Max[0, rx[[1]] - cx, cx - rx[[2]]]; dy = Max[0, ry[[1]] - cy, cy - ry[[2]]];
        dx^2 + dy^2 <= (bz[[2]] + E1[[c0]])^2];
      <|"b" -> trk[[b]], "others" -> others, "gap" -> Min[gaps], "lift" -> liftM > 0, "liftMargin" -> liftM, "own" -> own,
        "ratio" -> N[Abs[bz[[1]] - (Mean[R[[c0, 1]]] + I Mean[imI])]/E1[[c0]], 6]|>], {b, 8}];
   <|"proof" -> AllTrue[rows, #["others"] && #["lift"] &], "own" -> AllTrue[rows, #["own"] &], "rows" -> rows|>];
ballsOK[bl_] := ListQ[bl] && Length[bl] == 8 && AllTrue[bl, MatchQ[#, {c_, rr_} /; ExactNumberQ[c] && MatchQ[rr, _Integer | _Rational] && rr >= 0] &];
chk["the three ball sets are 8 exact balls each (tracker order)", ballsOK[j15["startBalls"]] && ballsOK[j14["endBalls"]] && ballsOK[j18["endBalls"]]];
res = <||>;
Do[Module[{bl = x[[2]], tv = x[[1]], r},
   r = linkTest[bl, tv, NN, Range[8]]; res[x[[3]]] = r;
   Print["  ", x[[3]], ": smallest real gap ", N[Min[r["rows"][[All, "gap"]]], 6], " (C pair: ", N[r["rows"][[2, "gap"]], 6], ", ", N[r["rows"][[4, "gap"]], 6],
    "); smallest lift margin ", N[Min[r["rows"][[All, "liftMargin"]]], 7], "; |centre - ell1 - 2 pi i N|/E: ", Thread[trk -> r["rows"][[All, "ratio"]]]];
   chk[x[[3]] <> ": (others) and (lift) hold for all eight tracker labels with N = (5,4,4,0,4,4,4,4) and the identity label map; (own) consistent",
    r["proof"] && r["own"]]],
  {x, {{5, j15["startBalls"], "t = 5, fx-15 startBalls (the proof)"}, {5, j14["endBalls"], "t = 5, fx-14 endBalls"}, {6, j18["endBalls"], "t = 6, fx-18 endBalls"}}}];
chk["my margins at t = 5 agree with c2-link's data/link.m (its exact bounds rounded down to 10 digits): real gaps and lift margins to 1e-8, |theta|/E to 1e-6 (eight labels)",
  Module[{rw = res["t = 5, fx-15 startBalls (the proof)"]["rows"], mg = link["linkAt5"]["margins"]},
   AllTrue[Range[8], Function[b, Module[{m = mg[trk[[b]]]},
      Abs[rw[[b, "gap"]] - m["othersMarginLow"]] < 10^-8 && Abs[rw[[b, "liftMargin"]] - m["liftMarginLow"]] < 10^-8 && Abs[rw[[b, "ratio"]] - m["thetaOverEUp"]] < 10^-6]]]]];
(* ---------- controls ---------- *)
Do[ctl["(K1) t = 5: N_" <> trk[[b]] <> " + 1 and - 1 refused by (lift)",
   ! linkTest[j15["startBalls"], 5, ReplacePart[NN, b -> NN[[b]] + 1], Range[8]]["rows"][[b, "lift"]] &&
    ! linkTest[j15["startBalls"], 5, ReplacePart[NN, b -> NN[[b]] - 1], Range[8]]["rows"][[b, "lift"]]], {b, 8}];
ctl["(K2) t = 5: every exchange of two tracker balls is refused by the proof conditions (28 pairs)",
  AllTrue[Subsets[Range[8], {2}], ! linkTest[Permute[j15["startBalls"], Cycles[{#}]], 5, NN, Range[8]]["proof"] &]];
ctl["(K3) t = 6: the C pair exchanged is refused", ! linkTest[Permute[j18["endBalls"], Cycles[{{2, 4}}]], 6, NN, Range[8]]["proof"]];
ctl["(K4) t = 5: the label map with 3 <-> 3' (equal y) is refused", ! linkTest[j15["startBalls"], 5, NN, {1, 2, 3, 4, 5, 6, 8, 7}]["proof"]];
Print["\n=== SUMMARY   [", Round[AbsoluteTime[] - T00, 0.1], " s]"];
Print["  checks: ", nP, " passed, ", nF, " failed;  controls: ", nCok, " of ", nC, " detected"];
If[nF == 0 && nCok == nC, Print["ALL CHECKS PASSED"]; Exit[0], Print["failed: ", failL]; Print["SOME CHECKS FAILED"]; Exit[1]];
