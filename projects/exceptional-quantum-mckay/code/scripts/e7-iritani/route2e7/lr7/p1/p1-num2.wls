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
(* p1-num2.wls RAYS [SCALE] -- NUMERICAL CONFIRMATION (not used in the proof) of P1 OFF the orbifold point: at X0 = xi + sum_i x_i alpha_i with
   a fixed complex direction scaled so that |u(X0) - y0|_max is about 5e-9, inside the certified sheet-lemma radius r_* = 8.76e-9
   (work/route2e7/rE7/logs/e7-sheet-3.log), Part B's ray periods, integrated along Part B's own paths on the sheet near Lambda_B (the root of the
   cubic found by Newton from Lambda_B at every node; its distance to Lambda_B is printed), satisfy the full QDE in all 28 components:
       z D_i D_j Pi(X0) = c^0_ij Pi(X0)/z + sum_k c^k_ij(X0) D_k Pi(X0)   (x-coordinates, constants at X0).
   At X0 the vertical lines mu = +-1, +-i of the orbifold-point curve have become sheets with a pole of Lambda over mu = mu_star (p_3(mu_star) = 0),
   and the crossings of components have smoothed out.  Derivatives under the integral sign by implicit differentiation, with the 2-jets of the
   characters at X0 (numerical, 120 digits).  Controls (must fail): z -> 2z; Theta -> -Theta; the constants taken at xi instead of X0 (the check
   resolves the dependence on X0); the second-order jets H dropped.
   RAYS: indices into Part B's chosen list {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2}; default "8,5,7" = {4,2}, {6,9}, {4,1}.
   PASS/FAIL, exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
sf[x_] := ToString[N[x, 3], InputForm];
PJ = Global`pkgVProj;
args = Rest[$ScriptCommandLine];
raySel = If[Length[args] >= 1, ToExpression["{" <> args[[1]] <> "}"], {8, 5, 7}];
target = If[Length[args] >= 2, ToExpression[args[[2]]], 5 10^-9];
zV = -10/7 + I/7; hV = 2/zV;
wp = 100;
Print["p1-num2.wls   ", DateString[], "   rays ", raySel, ", target |u(X0) - y0| = ", N[target], ", z = ", zV];
gd = Global`pkgGet[PJ <> "/scripts/data/e7/e7-group-data.m"];
of = Global`pkgGet[PJ <> "/scripts/data/e7/e7-orbits.m"];
raw = Global`pkgGet[PJ <> "/scripts/data/e7lg/curveE7-raw.m"];
chosen = "chosen" /. Global`pkgGet[PJ <> "/work/eki/data/e7lg-rays.m"];
{Cart, marks, posRoots} = {"Cart", "marks", "posRoots"} /. gd;
{orbs, dynk} = {"orbits", "dynkin"} /. of;
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}]; epsV = Table[ee[i], {i, 7}];
y0 = {-2, 3, -3, 0, 1, 0, 0};
(* numerical 2-jets of the characters at X = xi + x (x-coordinates) *)
xiPh[c_] := Exp[-2 Pi I (c . marks)/48];
jetsAt[x_] := Module[{E56, ER, E576, pw, bj, jm, pk, P1, P2, y, e2, e3, e4, p11, one = {1, 0, 0}, c7 = {7, 0, 0}},
   E56 = Table[N[xiPh[orbs[[6, r]]], wp + 30] Exp[dynk[[6, r]] . x], {r, 56}];
   ER = Table[N[xiPh[orbs[[1, r]]], wp + 30] Exp[dynk[[1, r]] . x], {r, 126}];
   E576 = Table[N[xiPh[orbs[[7, r]]], wp + 30] Exp[dynk[[7, r]] . x], {r, 576}];
   pw[A_] := Table[Table[Expand[(A[[r]] . epsV)^d], {d, 0, 2}], {r, Length[A]}];
   bj[pwA_, Ev_, k_] := Table[Expand[Sum[Ev[[r]]^k k^d pwA[[r, d + 1]], {r, Length[Ev]}]/d!], {d, 0, 2}];
   jm[a_, b_] := Table[Expand[Sum[a[[i + 1]] b[[d - i + 1]], {i, 0, d}]], {d, 0, 2}];
   With[{p56 = pw[dynk[[6]]], pR = pw[dynk[[1]]], p576 = pw[dynk[[7]]]},
    pk = Table[bj[p56, E56, k], {k, 4}]; P1 = bj[pR, ER, 1] + c7; P2 = bj[pR, ER, 2] + c7; y = bj[p576, E576, 1]];
   p11 = jm[pk[[1]], pk[[1]]];
   e2 = (p11 - pk[[2]])/2; e3 = (jm[p11, pk[[1]]] - 3 jm[pk[[1]], pk[[2]]] + 2 pk[[3]])/6;
   e4 = (jm[p11, p11] - 6 jm[p11, pk[[2]]] + 3 jm[pk[[2]], pk[[2]]] + 8 jm[pk[[1]], pk[[3]]] - 6 pk[[4]])/24;
   Expand /@ {P1, (jm[P1, P1] - P2)/2 - P1, e4 - e2, e3 - pk[[1]], e2 - one, pk[[1]], y + 6 pk[[1]]}];
cXat[x_, sgn_] := Module[{Qb = Table[Exp[2 Pi I (posRoots[[r]] . marks)/48] Exp[-(Cart . posRoots[[r]]) . x], {r, 63}], th},
   th = sgn N[(1 + Qb)/(1 - Qb), wp + 20];
   Table[Sum[(Cart . posRoots[[r]])[[i]] (Cart . posRoots[[r]])[[j]] posRoots[[r, kk]] th[[r]], {r, 63}], {i, 7}, {j, 7}, {kk, 7}]];
c0X = -48 Cart;
(* the direction and the scale *)
dir = {3/7 + I/5, -2/9 + I/3, 1/4 - I/6, -1/3 + I/8, 2/5 + I/7, -1/6 - I/4, 1/5 + I/9};
jet0 = jetsAt[N[0 dir, wp + 30]];
J0 = Table[Coefficient[jet0[[j, 2]], ee[i]], {j, 7}, {i, 7}];
sc = target/Max[Abs[J0 . dir]];
xX = N[sc dir, wp + 30];
jetX = jetsAt[xX];
uX = jetX[[All, 1]]; JX = Table[Coefficient[jetX[[j, 2]], ee[i]], {j, 7}, {i, 7}]; HX = Table[D[jetX[[j, 3]], ee[i], ee[k]], {j, 7}, {i, 7}, {k, 7}];
dy = Max[Abs[uX - y0]];
Print["  X0 = xi + x, |x| = ", sf[Max[Abs[xX]]], ": |u(X0) - y0|_max = ", sf[dy], tm[]];
chk["X0 lies inside the certified sheet-lemma radius: |u(X0) - y0|_max < r_* = 8.759e-9 and > 1e-9", dy < 8759/10^12 && dy > 10^-9];
cXX = cXat[xX, 1]; cXXm = cXat[xX, -1]; cXxi = cXat[0 xX, 1];
pairs7 = Flatten[Table[{i, j}, {i, 7}, {j, i, 7}], 1];
cm[p_] := Module[{q = Expand[p /. Thread[uS -> uX]]}, Table[Coefficient[Coefficient[q, Lam, n], mu, d], {n, 0, 3}, {d, 0, 56}]];
plist = Join[{PL, D[PL, Lam], D[PL, Lam, Lam]}, Table[D[PL, u[j]], {j, 7}], Table[D[PL, Lam, u[j]], {j, 7}], Table[D[PL, u[pr[[1]]], u[pr[[2]]]], {pr, pairs7}]];
bigM = Flatten[cm /@ plist, 1];
Print["  ", Length[plist], " polynomials at u(X0) as coefficient matrices", tm[]];
pairIdx = Association[Table[pairs7[[q]] -> q, {q, Length[pairs7]}]];
symIdx[i_, j_] := pairIdx[{Min[i, j], Max[i, j]}];
maxDev = 0;
integrand[k_, m_, uu_] := Module[{muv, LB, mp, cub, Lv, dL, it = 0, vals, FL, FLL, Fy, FLy, Fyy, Li, LijNoH, LijH, lamH, li, sec, secH},
   muv = Exp[I Pi m/k] Exp[uu]; LB = muv^k + muv^-k;
   mp = muv^Range[0, 56];
   cub = bigM[[1 ;; 4]] . mp;                                    (* the cubic in Lambda at this mu *)
   Lv = LB;
   While[it < 30, dL = (cub . (Lv^Range[0, 3]))/((cub[[2 ;; 4]] Range[3]) . (Lv^Range[0, 2])); Lv = Lv - dL; it++; If[Abs[dL] < 10^-(wp - 5) Abs[Lv], Break[]]];
   maxDev = Max[maxDev, Abs[Lv/LB - 1]];
   vals = Partition[bigM[[5 ;; -1]] . mp, 4] . (Lv^Range[0, 3]);
   FL = vals[[1]]; FLL = vals[[2]]; Fy = vals[[3 ;; 9]]; FLy = vals[[10 ;; 16]];
   Fyy = Table[vals[[16 + symIdx[i, j]]], {i, 7}, {j, 7}];
   Li = Table[-(Fy . JX[[All, i]])/FL, {i, 7}];
   LijNoH = Table[-(JX[[All, pr[[1]]]] . Fyy . JX[[All, pr[[2]]]] + FLy . (JX[[All, pr[[1]]]] Li[[pr[[2]]]] + JX[[All, pr[[2]]]] Li[[pr[[1]]]]) + FLL Li[[pr[[1]]]] Li[[pr[[2]]]])/FL, {pr, pairs7}];
   LijH = Table[-(Fy . HX[[All, pr[[1]], pr[[2]]]])/FL, {pr, pairs7}];
   lamH = Exp[I Pi hV m] Exp[hV Log[(-1)^m Lv]];
   li = Li/Lv;
   sec = Table[lamH (hV^2 li[[pairs7[[q, 1]]]] li[[pairs7[[q, 2]]]] + hV (LijNoH[[q]]/Lv - li[[pairs7[[q, 1]]]] li[[pairs7[[q, 2]]]])), {q, 28}];
   secH = Table[lamH hV LijH[[q]]/Lv, {q, 28}];
   Join[{lamH}, hV lamH li, sec + secH, secH]];
gl[n_] := gl[n] = Module[{g = NIntegrate`GaussRuleData[n, wp + 20]}, {g[[1]], g[[2]]}];
panelInt[f_, a_, b_, n_] := Module[{xw = gl[n]}, (b - a) Sum[xw[[2, q]] f[a + (b - a) xw[[1, q]]], {q, n}]];
rayIntegrals[{k_, m_}] := Module[{r = 6/(5 k), U = If[k == 4, 25/2, 17/2], wd = If[k == 4, 1/4, 1/5], bnds, nArc, arcF, realF},
   bnds = Union[Join[{r, r + 1/20, r + 1/10, r + 1/5, r + 7/20}, Range[r + 1/2, U, wd], {U}]];
   nArc = If[MemberQ[{{4, 2}, {6, 9}}, {k, m}], 128, 48];
   realF[x_] := integrand[k, m, SetPrecision[x, wp]];
   arcF[ph_] := Module[{uu = r Exp[I SetPrecision[ph, wp]]}, -I uu integrand[k, m, uu]];
   Sum[panelInt[realF, bnds[[q]], bnds[[q + 1]], 20], {q, Length[bnds] - 1}] + Sum[panelInt[realF, -bnds[[q + 1]], -bnds[[q]], 20], {q, Length[bnds] - 1}] +
    Sum[panelInt[arcF, Pi (q - 1)/nArc, Pi q/nArc, 16], {q, nArc}]];
Do[Module[{ray = chosen[[ri]], v, I0, I1, I2, I2H, qde, rel, relZ2, relTh, relXi, relNoH, t0 = AbsoluteTime[]},
   maxDev = 0;
   v = rayIntegrals[ray];
   I0 = v[[1]]; I1 = v[[2 ;; 8]]; I2 = v[[9 ;; 36]]; I2H = v[[37 ;; 64]];
   qde[zz_, cc_, i2_] := Table[Module[{i = pairs7[[q, 1]], j = pairs7[[q, 2]], a, b, c},
       a = zz i2[[q]]; b = c0X[[i, j]] I0/zz; c = Sum[cc[[i, j, kk]] I1[[kk]], {kk, 7}];
       Abs[a - b - c]/Max[Abs[a], Abs[b], Abs[c]]], {q, 28}];
   rel = Max[qde[zV, cXX, I2]]; relZ2 = Max[qde[2 zV, cXX, I2]]; relTh = Max[qde[zV, cXXm, I2]]; relXi = Max[qde[zV, cXxi, I2]];
   relNoH = Max[qde[zV, cXX, I2 - I2H]];
   Print["  ray ", ray, ": max |Lambda/Lambda_B - 1| on the path ", sf[maxDev], "; precision of the results ", Round[Min[Precision /@ v]],
     "; max relative QDE residual ", sf[rel], ";  controls: z -> 2z ", sf[relZ2], ", Theta -> -Theta ", sf[relTh], ", constants at xi ", sf[relXi],
     ", H dropped ", sf[relNoH], "   [", Round[AbsoluteTime[] - t0, 0.1], " s]"];
   chk["ray " <> ToString[ray] <> ": the root followed is the sheet of Lambda_B (|Lambda/Lambda_B - 1| < 1e-3 along the path)", maxDev < 10^-3];
   chk["ray " <> ToString[ray] <> ": at X0 != xi the QDE holds in all 28 components to relative residual < 1e-20", rel < 10^-20];
   ctrl["ray " <> ToString[ray] <> ": z -> 2z gives a residual of at least 1e-3", relZ2 > 10^-3];
   ctrl["ray " <> ToString[ray] <> ": Theta -> -Theta gives a residual of at least 1e-3", relTh > 10^-3];
   ctrl["ray " <> ToString[ray] <> ": the constants at xi instead of X0 give a residual above 1e-15 (the dependence on X0 is resolved)", relXi > 10^-15];
   ctrl["ray " <> ToString[ray] <> ": without the second-order jets H the residual is at least 1e-3", relNoH > 10^-3]], {ri, raySel}];
Print[""]; Print["=== SUMMARY", tm[]];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
