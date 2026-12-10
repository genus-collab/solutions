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
(* p1-num.wls RAYS [Z] -- NUMERICAL CONFIRMATION (not used in the proof) of P1 at the orbifold point: Part B's ray periods, integrated along
   Part B's own detoured paths, satisfy the full quantum differential equation at tau = 0 in all 28 components (x-coordinates):
       z d_i d_j Pi(0) = c^0_ij Pi(0)/z + sum_k c^k_ij(xi) d_k Pi(0),
   with the derivatives taken under the integral sign.  At tau = 0 the sheet is Lambda_B = mu^k + mu^-k, D_i Lambda = Lambda_i and D_i D_j Lambda =
   Lambda_ij by implicit differentiation of P(mu, Lambda; u(X)) = 0 with the exact jets of the characters at xi (p1-exact-c.wls); Lambda_ij has
   poles at the special point u = 0 (which the detour avoids) and at the crossings of components (0.0142 from the path of {4,2}, 0.0255 for {6,9}).
   Integrands:  Lambda^h,  h Lambda^h l_i,  Lambda^h (h^2 l_i l_j + h (Lambda_ij/Lambda - Lambda_i Lambda_j/Lambda^2)),  branch
   Lambda^h = e^{i pi h m} ((-1)^m Lambda)^h (principal power); path (-U, -r] + upper half-circle |u| = r + [r, U), r = 6/(5k).
   Composite Gauss-Legendre quadrature (panels), working precision 90.  Also compared: Pi(0)/z and d_i Pi(0) with Part B's closed forms
   (work/eki/data/e7lg-rays.m, BclosedX, at z = -10/7 + i/7).
   Controls (must fail): z -> 2z in the equation; Theta -> -Theta in c^k_ij; the second-order jets H of the characters dropped from Lambda_ij.
   RAYS = comma-separated indices into Part B's chosen list {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2} (e.g. "1,2"), or "all".
   Reads (read only) the project data.  PASS/FAIL, exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
sf[x_] := ToString[N[x, 3], InputForm];
PJ = Global`pkgVProj;
args = Rest[$ScriptCommandLine];
raySel = If[Length[args] >= 1 && args[[1]] =!= "all", ToExpression["{" <> args[[1]] <> "}"], Range[8]];
zV = If[Length[args] >= 2, ToExpression[args[[2]]], -10/7 + I/7]; hV = 2/zV;
wp = 90;
Print["p1-num.wls   ", DateString[], "   rays ", raySel, ", z = ", zV, ", h = ", N[hV, 8]];
gd = Global`pkgGet[PJ <> "/scripts/data/e7/e7-group-data.m"];
of = Global`pkgGet[PJ <> "/scripts/data/e7/e7-orbits.m"];
raw = Global`pkgGet[PJ <> "/scripts/data/e7lg/curveE7-raw.m"];
rays = Global`pkgGet[PJ <> "/work/eki/data/e7lg-rays.m"];
{Cart, marks, posRoots, Minv} = {"Cart", "marks", "posRoots", "Minv"} /. gd;
{orbs, dynk} = {"orbits", "dynkin"} /. of;
{chosen, BX, zPB} = {"chosen", "BclosedX", "z"} /. rays;
PhiW = w^16 - w^8 + 1;
redW[e_List] := redW /@ e;
redW[e_] := PolynomialRemainder[Expand[e], PhiW, w];
invW[p_] := Module[{gg = PolynomialExtendedGCD[redW[p], PhiW, w]}, redW[gg[[2, 1]]/gg[[1]]]];
toN[e_] := N[e /. w -> Exp[2 Pi I/48], wp + 20];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}]; epsV = Table[ee[i], {i, 7}];
y0 = {-2, 3, -3, 0, 1, 0, 0};
(* exact 2-jets of the characters at xi (as in p1-exact-c.wls) *)
phase[c_] := w^Mod[-c . marks, 48];
E56 = phase /@ orbs[[6]]; ERt = phase /@ orbs[[1]]; E576 = phase /@ orbs[[7]];
NJ = 2;
powTab[A_, N_] := Table[Table[Expand[(A[[r]] . epsV)^d], {d, 0, N}], {r, Length[A]}];
blockJet[pw_, Ev_, k_, N_] := Table[redW[Sum[Ev[[r]]^k k^d pw[[r, d + 1]], {r, Length[Ev]}]/d!], {d, 0, N}];
jMul[a_, b_, N_] := Table[redW[Sum[a[[i + 1]] b[[d - i + 1]], {i, 0, d}]], {d, 0, N}];
jConst[c_, N_] := Join[{c}, ConstantArray[0, N]];
jet = Module[{pw56, pwR, pw576, pk, P1, P2, y, e2, e3, e4, p11, one = jConst[1, NJ]},
   pw56 = powTab[dynk[[6]], NJ]; pwR = powTab[dynk[[1]], NJ]; pw576 = powTab[dynk[[7]], NJ];
   pk = Table[blockJet[pw56, E56, k, NJ], {k, 4}];
   P1 = blockJet[pwR, ERt, 1, NJ] + jConst[7, NJ]; P2 = blockJet[pwR, ERt, 2, NJ] + jConst[7, NJ]; y = blockJet[pw576, E576, 1, NJ];
   p11 = jMul[pk[[1]], pk[[1]], NJ];
   e2 = (p11 - pk[[2]])/2; e3 = (jMul[p11, pk[[1]], NJ] - 3 jMul[pk[[1]], pk[[2]], NJ] + 2 pk[[3]])/6;
   e4 = (jMul[p11, p11, NJ] - 6 jMul[p11, pk[[2]], NJ] + 3 jMul[pk[[2]], pk[[2]], NJ] + 8 jMul[pk[[1]], pk[[3]], NJ] - 6 pk[[4]])/24;
   Map[redW, {P1, (jMul[P1, P1, NJ] - P2)/2 - P1, e4 - e2, e3 - pk[[1]], e2 - one, pk[[1]], y + 6 pk[[1]]}, {2}]];
chk["u(xi) = y0 from the exact jets", jet[[All, 1]] === y0];
Jn = toN[Table[redW[Coefficient[jet[[j, 2]], ee[i]]], {j, 7}, {i, 7}]];
Hn = toN[Table[redW[D[jet[[j, 3]], ee[i], ee[k]]], {j, 7}, {i, 7}, {k, 7}]];
mB = posRoots . marks; dynB = Table[Cart . b, {b, posRoots}];
thetaQ = Association[Table[m -> redW[(1 + w^m) invW[1 - w^m]], {m, Union[mB]}]];
cXn = toN[Table[redW[Sum[dynB[[r, i]] dynB[[r, j]] posRoots[[r, kk]] thetaQ[mB[[r]]], {r, 63}]], {i, 7}, {j, 7}, {kk, 7}]];
c0X = -48 Cart;
Print["  jets and constants at xi", tm[]];
(* coefficient matrices of the partial derivatives of P at y0 (exact integers): rows (n, Lambda^n), columns mu^0..mu^56 *)
cm[p_] := Module[{q = Expand[p /. Thread[uS -> y0]]}, Table[Coefficient[Coefficient[q, Lam, n], mu, d], {n, 0, 3}, {d, 0, 56}]];
pairs7 = Flatten[Table[{i, j}, {i, 7}, {j, i, 7}], 1];
plist = Join[{D[PL, Lam], D[PL, Lam, Lam]}, Table[D[PL, u[j]], {j, 7}], Table[D[PL, Lam, u[j]], {j, 7}], Table[D[PL, u[pr[[1]]], u[pr[[2]]]], {pr, pairs7}]];
bigM = N[Flatten[cm /@ plist, 1], wp + 20];          (* (44 * 4) x 57 *)
nP = Length[plist];
Print["  ", nP, " partial derivatives of P at y0 as coefficient matrices", tm[]];
pairIdx = Association[Table[pairs7[[q]] -> q, {q, Length[pairs7]}]];
symIdx[i_, j_] := pairIdx[{Min[i, j], Max[i, j]}];
(* the integrand vector at a node: {Pi-integrand, 7 first, 28 second (with H), 28 second (H part only)} *)
integrand[k_, m_, uu_] := Module[{muv, L0, mp, vals, ev, FL, FLL, Fy, FLy, Fyy, Li, LijNoH, LijH, lamH, li, sec, secH},
   muv = Exp[I Pi m/k] Exp[uu]; L0 = muv^k + muv^-k;
   mp = muv^Range[0, 56];
   vals = Partition[bigM . mp, 4] . (L0^Range[0, 3]);
   FL = vals[[1]]; FLL = vals[[2]]; Fy = vals[[3 ;; 9]]; FLy = vals[[10 ;; 16]];
   Fyy = Table[vals[[16 + symIdx[i, j]]], {i, 7}, {j, 7}];
   Li = Table[-(Fy . Jn[[All, i]])/FL, {i, 7}];
   LijNoH = Table[-(Jn[[All, pr[[1]]]] . Fyy . Jn[[All, pr[[2]]]] + FLy . (Jn[[All, pr[[1]]]] Li[[pr[[2]]]] + Jn[[All, pr[[2]]]] Li[[pr[[1]]]]) + FLL Li[[pr[[1]]]] Li[[pr[[2]]]])/FL, {pr, pairs7}];
   LijH = Table[-(Fy . Hn[[All, pr[[1]], pr[[2]]]])/FL, {pr, pairs7}];
   lamH = Exp[I Pi hV m] Exp[hV Log[(-1)^m L0]];
   li = Li/L0;
   sec = Table[lamH (hV^2 li[[pairs7[[q, 1]]]] li[[pairs7[[q, 2]]]] + hV (LijNoH[[q]]/L0 - li[[pairs7[[q, 1]]]] li[[pairs7[[q, 2]]]])), {q, 28}];
   secH = Table[lamH hV LijH[[q]]/L0, {q, 28}];
   Join[{lamH}, hV lamH li, sec + secH, secH]];
gl[n_] := gl[n] = Module[{g = NIntegrate`GaussRuleData[n, wp + 20]}, {g[[1]], g[[2]]}];
panelInt[f_, a_, b_, n_] := Module[{xw = gl[n]}, (b - a) Sum[xw[[2, q]] f[a + (b - a) xw[[1, q]]], {q, n}]];
rayIntegrals[{k_, m_}] := Module[{r = 6/(5 k), U = If[k == 4, 25/2, 17/2], wd = If[k == 4, 1/4, 1/5], bnds, nArc, arcF, realF, sR, sL, sA},
   bnds = Union[Join[{r, r + 1/20, r + 1/10, r + 1/5, r + 7/20}, Range[r + 1/2, U, wd], {U}]];
   nArc = If[MemberQ[{{4, 2}, {6, 9}}, {k, m}], 128, 48];
   realF[x_] := integrand[k, m, SetPrecision[x, wp]];
   sR = Sum[panelInt[realF, bnds[[q]], bnds[[q + 1]], 20], {q, Length[bnds] - 1}];
   sL = Sum[panelInt[realF, -bnds[[q + 1]], -bnds[[q]], 20], {q, Length[bnds] - 1}];
   arcF[ph_] := Module[{uu = r Exp[I SetPrecision[ph, wp]]}, -I uu integrand[k, m, uu]];      (* phi from pi down to 0: du = i u dphi, reversed *)
   sA = Sum[panelInt[arcF, Pi (q - 1)/nArc, Pi q/nArc, 16], {q, nArc}];
   sL + sA + sR];
Do[Module[{ray = chosen[[ri]], v, I0, I1, I2, I2H, res, scale, rel, relZ2, relTh, relNoH, pbDev, t0 = AbsoluteTime[], qde},
   v = rayIntegrals[ray];
   I0 = v[[1]]; I1 = v[[2 ;; 8]]; I2 = v[[9 ;; 36]]; I2H = v[[37 ;; 64]];
   qde[zz_, cc_, i2_] := Table[Module[{i = pairs7[[q, 1]], j = pairs7[[q, 2]], a, b, c},
       a = zz i2[[q]]; b = c0X[[i, j]] I0/zz; c = Sum[cc[[i, j, kk]] I1[[kk]], {kk, 7}];
       Abs[a - b - c]/Max[Abs[a], Abs[b], Abs[c]]], {q, 28}];
   rel = Max[qde[zV, cXn, I2]];
   relZ2 = Max[qde[2 zV, cXn, I2]]; relTh = Max[qde[zV, -cXn, I2]]; relNoH = Max[qde[zV, cXn, I2 - I2H]];
   Print["  ray ", ray, ": precision of the results ", Round[Min[Precision /@ v]], " digits; max relative QDE residual over the 28 components ", sf[rel],
     ";  controls: z -> 2z ", sf[relZ2], ", Theta -> -Theta ", sf[relTh], ", H dropped ", sf[relNoH], "   [", Round[AbsoluteTime[] - t0, 0.1], " s]"];
   If[zV === zPB,
     pbDev = Max[Abs[Join[{I0/zV}, I1] - BX[[ri]]]/Max[Abs[BX[[ri]]]]];
     chk["ray " <> ToString[ray] <> ": Pi(0)/z and the seven x-derivatives d_i Pi(0) agree with Part B's closed forms (BclosedX) to 1e-25 relative (deviation " <> sf[pbDev] <> ")", pbDev < 10^-25]];
   chk["ray " <> ToString[ray] <> ": the QDE at tau = 0 holds in all 28 components to relative residual < 1e-20", rel < 10^-20];
   ctrl["ray " <> ToString[ray] <> ": with z -> 2z the residual is O(1e-3) or larger", relZ2 > 10^-3];
   ctrl["ray " <> ToString[ray] <> ": with Theta -> -Theta the residual is O(1e-3) or larger", relTh > 10^-3];
   ctrl["ray " <> ToString[ray] <> ": without the second-order jets H of the characters the residual is O(1e-3) or larger", relNoH > 10^-3]], {ri, raySel}];
Print[""]; Print["=== SUMMARY", tm[]];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
