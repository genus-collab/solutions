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
(* p1-exact-b.wls -- prerequisite P1 (E7 Part B ray periods are twisted periods).  EXACT CHECKS, PART B: the E7-specific identities of the
   chain lem:E6shift -> lem:E6sheet -> lem:E6exact, at generic points X0 of the torus, in exact rational arithmetic.
   Conventions: X0 is given by s_k = e^{<omega_k, X0>} (rational); for a weight omega with Dynkin labels a = Cart . c (c = root coordinates),
   e^{<omega, X0>} = prod_k s_k^{a_k}; D_i = the derivative along alpha_i (the x-coordinates of the long draft, X = xi + sum x_i alpha_i),
   D_i e^{<omega, X>} = a_i e^{<omega, X>}.  Characters (the curve's variables u_1..u_7 = W_133, W_8645, W_365750, W_27664, W_1539, W_56, W_912):
   the recipe of track7-lib.wl / verify-E7-group.wls from the power sums over the 56, the 126 roots and the 576-orbit.
   Resolution constants in x-coordinates (eq:cres at lambda = 1, |G| = 48): c^0_ij = -48 C_ij, c^k_ij = sum_{beta>0} <a_i,b><a_j,b> b_k Theta(Q_b),
   Q_b = e^{-<beta, X0>}, Theta(Q) = (1+Q)/(1-Q).
   S7  THE EXACT FORM ON THE E7 CURVE (lem:E6exact for E7): at (X0, mu0), for every root Lambda of the cubic P(mu0, Lambda; u(X0)) (exact arithmetic
       in Q[L]/(cubic)), D Psi_ij = 2 D_i D_j log Lambda for all 28 pairs, where l_i = D_i log Lambda at fixed mu, D = mu d/dmu,
       R_ij = 4 l_i l_j - c^0_ij - 2 sum_k c^k_ij l_k, Psi_ij = R_ij/(2 D log Lambda); all derivatives of Lambda by implicit differentiation of
       P(mu, Lambda; u(X)) = 0 with the exact 2-jets of the characters.  Two generic points.  Controls: the curve shifted through u_2 instead of
       u_3; Theta -> -Theta; 4 l l -> 2 l l.
   S8  THE SHIFT LEMMA IN THE E7 NORMALISATION, independent of the curve file: V := d X/d u_3 (J V = e_3, J_ji = D_i u_j) satisfies the twisted
       equation of weight -1/2,  D_i D_j V = (1/4) c^0_ij V - (1/2) sum_k c^k_ij D_k V  (f_1 = e <omega, X> for all weights at once), and
       W := D_V V satisfies the equation of weight -1,  D_i D_j W = c^0_ij W - sum_k c^k_ij D_k W  (f_2 = e^2 <omega, X>); exact 4-jets.
       Controls: d/du_2 in place of d/du_3; the weight +1/2 in place of -1/2; Theta -> -Theta.
   Reads (read only): [PROJECT]/scripts/data/e7/{e7-group-data.m, e7-orbits.m}, scripts/data/e7lg/curveE7-raw.m.
   PASS/FAIL, controls must be detected, exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
PJ = Global`pkgVProj;
Print["p1-exact-b.wls   ", DateString[]];
gd = Global`pkgGet[PJ <> "/scripts/data/e7/e7-group-data.m"];
of = Global`pkgGet[PJ <> "/scripts/data/e7/e7-orbits.m"];
raw = Global`pkgGet[PJ <> "/scripts/data/e7lg/curveE7-raw.m"];
{Cart, marks, posRoots} = {"Cart", "marks", "posRoots"} /. gd;
{orbs, dynk} = {"orbits", "dynkin"} /. of;
chk["the Dynkin labels of the orbit file are Cart . (root coordinates)", And @@ Flatten[Table[Cart . orbs[[i, j]] == dynk[[i, j]], {i, 7}, {j, Length[orbs[[i]]]}]]];
A56 = dynk[[6]]; ARt = dynk[[1]]; A576 = dynk[[7]];
chk["orbit sizes 56, 126, 576 for omega_6, omega_1 (the roots), omega_7", {Length[A56], Length[ARt], Length[A576]} == {56, 126, 576}];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}];
epsV = Table[ee[i], {i, 7}];

(* ---------------- exact jets (lists of homogeneous components of degree 0..N in ee) ---------------- *)
powTab[A_, N_] := Table[Table[Expand[(A[[r]] . epsV)^d], {d, 0, N}], {r, Length[A]}];
blockJet[pw_, Ev_, k_, N_] := Table[Expand[Sum[Ev[[r]]^k k^d pw[[r, d + 1]], {r, Length[Ev]}]/d!], {d, 0, N}];
jAdd[a__] := Plus[a];
jMul[a_, b_, N_] := Table[Expand[Sum[a[[i + 1]] b[[d - i + 1]], {i, 0, d}]], {d, 0, N}];
jConst[c_, N_] := Join[{c}, ConstantArray[0, N]];
charJets[s_, N_] := Module[{E56, ERt, E576, pw56, pwR, pw576, pk, P1, P2, y, e2, e3, e4, p11, one},
   E56 = Table[Times @@ (s^a), {a, A56}]; ERt = Table[Times @@ (s^a), {a, ARt}]; E576 = Table[Times @@ (s^a), {a, A576}];
   pw56 = powTab[A56, N]; pwR = powTab[ARt, N]; pw576 = powTab[A576, N];
   pk = Table[blockJet[pw56, E56, k, N], {k, 4}];
   P1 = blockJet[pwR, ERt, 1, N] + jConst[7, N]; P2 = blockJet[pwR, ERt, 2, N] + jConst[7, N]; y = blockJet[pw576, E576, 1, N];
   one = jConst[1, N];
   p11 = jMul[pk[[1]], pk[[1]], N];
   e2 = (p11 - pk[[2]])/2;
   e3 = (jMul[p11, pk[[1]], N] - 3 jMul[pk[[1]], pk[[2]], N] + 2 pk[[3]])/6;
   e4 = (jMul[p11, p11, N] - 6 jMul[p11, pk[[2]], N] + 3 jMul[pk[[2]], pk[[2]], N] + 8 jMul[pk[[1]], pk[[3]], N] - 6 pk[[4]])/24;
   Expand /@ {P1, (jMul[P1, P1, N] - P2)/2 - P1, e4 - e2, e3 - pk[[1]], e2 - one, pk[[1]], y + 6 pk[[1]]}];
(* resolution constants in x-coordinates at X0 *)
dynB = Table[Cart . b, {b, posRoots}];
cXat[s_, sgn_] := Module[{Qb = Table[Times @@ (s^(-dynB[[r]])), {r, 63}], th},
   th = sgn (1 + Qb)/(1 - Qb);
   Table[Sum[dynB[[r, i]] dynB[[r, j]] posRoots[[r, kk]] th[[r]], {r, 63}], {i, 7}, {j, 7}, {kk, 7}]];
c0X = -48 Cart;
pairs = Flatten[Table[{i, j}, {i, 7}, {j, i, 7}], 1];

(* ============================== S7 ============================== *)
section["S7  the exact form of lem:E6exact on the E7 curve at generic points (exact, all three roots at once)"];
derivs = Module[{G = PL},
   <|"F" -> G, "FL" -> D[G, Lam], "Fm" -> D[G, mu], "Fy" -> Table[D[G, u[j]], {j, 7}], "FLL" -> D[G, Lam, Lam], "FLm" -> D[G, Lam, mu], "Fmm" -> D[G, mu, mu],
    "FLy" -> Table[D[G, Lam, u[j]], {j, 7}], "Fmy" -> Table[D[G, mu, u[j]], {j, 7}], "Fyy" -> Table[D[G, u[j], u[k]], {j, 7}, {k, 7}]|>];
Print["  derivatives of P built", tm[]];
exactFormTest[curveDerivs_, s_, mu0_, cc_, a4_] := Module[{jet, u0, J, H, sub, ev, f, md, iv, FL, iFL, Fm, Fy, FLL, FLm, Fmm, FLy, Fmy, Fyy, iL,
    Li, Lmu, Lij, Limu, Lmumu, li, Dli, del, idel, Ddel, Rij, DRij, DPsi, Tij, res, info},
   jet = charJets[s, 2];
   u0 = jet[[All, 1]]; J = Table[Coefficient[jet[[j, 2]], ee[i]], {j, 7}, {i, 7}]; H = Table[D[jet[[j, 3]], ee[i], ee[k]], {j, 7}, {i, 7}, {k, 7}];
   sub = Join[{mu -> mu0}, Thread[uS -> u0]];
   ev[e_] := Expand[e /. sub /. Lam -> L];
   f = ev[curveDerivs["F"]];
   (* factors of positive degree in L (FactorList also lists the rational content, with multiplicity 1 or -1; run 3 counted those) *)
   info = <|"deg" -> Exponent[f, L], "factors" -> Count[FactorList[f], fa_ /; Exponent[fa[[1]], L] > 0], "disc" -> (Discriminant[f, L] =!= 0), "f0" -> ((f /. L -> 0) =!= 0)|>;
   md[p_] := PolynomialRemainder[Expand[p], f, L];
   iv[p_] := Module[{gg = PolynomialExtendedGCD[md[p], f, L]}, If[FreeQ[gg[[1]], L] && gg[[1]] =!= 0, md[gg[[2, 1]]/gg[[1]]], $Failed]];
   FL = ev[curveDerivs["FL"]]; iFL = iv[FL]; iL = iv[L];
   If[iFL === $Failed || iL === $Failed, Return[<|"info" -> info, "res" -> {"not invertible"}, "nonzeroT" -> 0, "status" -> "fail"|>, Module]];
   Fm = ev[curveDerivs["Fm"]]; Fy = ev /@ curveDerivs["Fy"]; FLL = ev[curveDerivs["FLL"]]; FLm = ev[curveDerivs["FLm"]]; Fmm = ev[curveDerivs["Fmm"]];
   FLy = ev /@ curveDerivs["FLy"]; Fmy = ev /@ curveDerivs["Fmy"]; Fyy = Map[ev, curveDerivs["Fyy"], {2}];
   Li = Table[md[-(Fy . J[[All, i]]) iFL], {i, 7}];
   Lmu = md[-Fm iFL];
   Lij = Table[md[-iFL (J[[All, i]] . Fyy . J[[All, j]] + Fy . H[[All, i, j]] + FLy . (J[[All, i]] Li[[j]] + J[[All, j]] Li[[i]]) + FLL Li[[i]] Li[[j]])], {i, 7}, {j, 7}];
   Limu = Table[md[-iFL (Fmy . J[[All, i]] + (FLy . J[[All, i]]) Lmu + FLm Li[[i]] + FLL Li[[i]] Lmu)], {i, 7}];
   Lmumu = md[-iFL (Fmm + 2 FLm Lmu + FLL Lmu^2)];
   li = Table[md[Li[[i]] iL], {i, 7}];
   Dli = Table[md[mu0 (Limu[[i]] iL - md[Li[[i]] Lmu] md[iL iL])], {i, 7}];
   del = md[mu0 Lmu iL]; idel = iv[del];
   If[idel === $Failed, Return[<|"info" -> info, "res" -> {"not invertible"}, "nonzeroT" -> 0, "status" -> "fail"|>, Module]];
   Ddel = md[mu0 Lmu iL + mu0^2 Lmumu iL - mu0^2 md[Lmu Lmu] md[iL iL]];
   res = Table[Module[{i = pr[[1]], j = pr[[2]], R, DR},
       R = a4 li[[i]] li[[j]] - c0X[[i, j]] - 2 Sum[cc[[i, j, kk]] li[[kk]], {kk, 7}];
       DR = a4 (Dli[[i]] li[[j]] + li[[i]] Dli[[j]]) - 2 Sum[cc[[i, j, kk]] Dli[[kk]], {kk, 7}];
       DPsi = md[DR idel/2 - md[R Ddel] md[idel idel]/2];
       Tij = md[2 (Lij[[i, j]] iL - md[Li[[i]] Li[[j]]] md[iL iL])];
       {md[DPsi - Tij], Tij =!= 0}], {pr, pairs}];
   <|"info" -> info, "res" -> res[[All, 1]], "nonzeroT" -> Count[res[[All, 2]], True], "u0" -> u0, "status" -> "ok"|>];
ctrlFail[r_] := r["status"] === "ok" && Count[r["res"], x_ /; x =!= 0] > 0;
(* mu0 is chosen with prime factors (11, 13) that occur in no s_k, so mu0 is not one of the 56 values e^{<omega, X0>} (Lambda = 0 is no root);
   run 1 used mu0 = 3/2 at the first point, which IS such a value (degenerate cubic: L = 0 a root, not squarefree) -- see logs/p1-exact-b-1.log *)
(* run 2: the third point {5/4, 2, 3/7, 6/5, 5/3, 1/3, 9/7} lies on a wall (some Q_beta = 1; the off-walls check caught it) -- see
   logs/p1-exact-b-2.log; the third point is now the first off-wall point of a fixed candidate list *)
offWallQ[s_] := AllTrue[Table[Times @@ (s^(-Cart . b)), {b, posRoots}], # =!= 1 &];
cand3 = {{5/4, 2, 3/7, 6/5, 5/3, 1/3, 9/7}, {7/3, 5/2, 2/7, 3/5, 11/4, 4/9, 13/6}, {2/3, 7/2, 5/9, 4, 3/11, 8/5, 6/7}, {9/2, 3/5, 7/4, 2/9, 5, 6/11, 4/7}};
s3 = SelectFirst[cand3, offWallQ];
Print["  third point: the first off-wall candidate is ", s3, " (candidates on a wall: ", Select[cand3, ! offWallQ[#] &], ")"];
pts = {{{2, 3/2, 5/3, 7/5, 1/2, 4/3, 3}, 11/13}, {{3, 1/2, 4/5, 5/2, 2/3, 7/4, 6/5}, 7/3}, {s3, 17/19}};
Do[Module[{s = pt[[1]], mu0 = pt[[2]], cc, r},
   If[! chk["s = " <> ToString[s, InputForm] <> " is off the walls: Q_beta = e^{-<beta, X0>} != 1 for all 63 positive roots", offWallQ[s]], Continue[]];
   cc = cXat[s, 1];
   Module[{u0 = charJets[s, 0][[All, 1]], eig = Table[Times @@ (s^a), {a, A56}], lhs},
     lhs = Expand[PL /. Lam -> 0 /. Thread[uS -> u0]];
     chk["s = " <> ToString[s, InputForm] <> ": P(mu, 0; u(X0)) = prod over the 56 weights of (e^{<omega, X0>} - mu), exactly as polynomials in mu (the curve's construction input; consistency evidence)",
       Expand[lhs - Product[ev - mu, {ev, eig}]] === 0];
     If[pt === pts[[1]], ctrl["one of the 56 values squared in the product: the identity fails",
        Expand[lhs - (eig[[1]]^2 - mu) Product[ev - mu, {ev, Rest[eig]}]] =!= 0]]];
   r = exactFormTest[derivs, s, mu0, cc, 4];
   Print["  point s = ", s, ", mu0 = ", mu0, ": cubic of degree ", r["info"]["deg"], " with ", r["info"]["factors"], " irreducible factor(s) over Q, squarefree ",
     r["info"]["disc"], ", Lambda = 0 not a root ", r["info"]["f0"], "; nonzero 2 D_i D_j log Lambda in ", r["nonzeroT"], " of 28 pairs", tm[]];
   chk["s = " <> ToString[s] <> ", mu0 = " <> ToString[mu0] <> ": the cubic is squarefree with nonzero constant term, and D Psi_ij = 2 D_i D_j log Lambda EXACTLY for all 28 pairs and all three roots",
     r["status"] === "ok" && r["info"]["disc"] && r["info"]["f0"] && AllTrue[r["res"], # === 0 &]];
   chk["  (non-vacuity) 2 D_i D_j log Lambda is nonzero for every pair at this point", r["nonzeroT"] == 28]], {pt, pts}];
Module[{s = pts[[1, 1]], mu0 = pts[[1, 2]], ccP, ccM, derivs2, Gw, r1, r2, r3},
  ccP = cXat[s, 1]; ccM = cXat[s, -1];
  r1 = exactFormTest[derivs, s, mu0, ccM, 4];
  ctrl["Theta -> -Theta: the exact form fails for some pair", ctrlFail[r1]];
  r2 = exactFormTest[derivs, s, mu0, ccP, 2];
  ctrl["4 l l -> 2 l l in R: the exact form fails for some pair", ctrlFail[r2]];
  Gw = Expand[(PL /. Lam -> 0) /. u[2] -> u[2] - Lam];
  derivs2 = <|"F" -> Gw, "FL" -> D[Gw, Lam], "Fm" -> D[Gw, mu], "Fy" -> Table[D[Gw, u[j]], {j, 7}], "FLL" -> D[Gw, Lam, Lam], "FLm" -> D[Gw, Lam, mu], "Fmm" -> D[Gw, mu, mu],
    "FLy" -> Table[D[Gw, Lam, u[j]], {j, 7}], "Fmy" -> Table[D[Gw, mu, u[j]], {j, 7}], "Fyy" -> Table[D[Gw, u[j], u[k]], {j, 7}, {k, 7}]|>;
  r3 = exactFormTest[derivs2, s, mu0, ccP, 4];
  Print["  control curve shifted through u_2: degree ", r3["info"]["deg"], " in Lambda, squarefree ", r3["info"]["disc"], tm[]];
  ctrl["the curve shifted through u_2 (wrong node): the exact form fails for some pair", ctrlFail[r3]]];

(* ============================== S8 ============================== *)
section["S8  the shift lemma in the E7 normalisation: e = d/du_3 lowers the twisted weight by 1/2 (orders 1 and 2), exact 4-jets"];
shiftTest[s_, node_, wsign_, sgnTheta_] := Module[{N = 4, jet, Jjet, J0, iJ0, K, V0, vn, Vj, cc, chk1, chk2, DV, Wj, DW, jMat, ok1, ok2},
   jet = charJets[s, N];
   (* Jjet[[j, i]]: the jet of D_i u_j, homogeneous components of degree 0..3 *)
   Jjet = Table[Table[D[jet[[j, d + 2]], ee[i]], {d, 0, N - 1}], {j, 7}, {i, 7}];
   J0 = Jjet[[All, All, 1]];
   If[Det[J0] === 0, Return[<|"ok1" -> False, "ok2" -> False, "nz1" -> 0, "nz2" -> 0|>, Module]];
   iJ0 = Inverse[J0];
   K = Table[Expand[Sum[iJ0[[a, j]] Jjet[[j, i]], {j, 7}]] - Join[{iJ0[[a]] . J0[[All, i]]}, ConstantArray[0, N - 1]], {a, 7}, {i, 7}];   (* J0^-1 (J - J0) *)
   V0 = iJ0 . UnitVector[7, node];
   vn = Table[jConst[V0[[a]], N - 1], {a, 7}]; Vj = vn;
   Do[vn = Table[-Sum[jMul[K[[a, i]], vn[[i]], N - 1], {i, 7}], {a, 7}]; Vj = Vj + vn, {3}];
   cc = cXat[s, sgnTheta];
   (* order 1: V twisted of weight -1/2, i.e. D_i D_j V = (1/4) c0 V + wsign (1/2) sum c D V, wsign = -1 *)
   chk1 = Table[Module[{i = pr[[1]], j = pr[[2]]},
       Table[D[Vj[[a, 3]], ee[i], ee[j]] - (1/4) c0X[[i, j]] Vj[[a, 1]] - wsign (1/2) Sum[cc[[i, j, kk]] Coefficient[Vj[[a, 2]], ee[kk]], {kk, 7}], {a, 7}]], {pr, pairs}];
   ok1 = AllTrue[Flatten[Together[chk1]], # === 0 &];
   (* order 2: W = sum_i V_i D_i V, twisted of weight -1: D_i D_j W = c0 W - sum c D W  (wsign = -1) *)
   DV = Table[Table[D[Vj[[a, d + 2]], ee[i]], {d, 0, 2}], {a, 7}, {i, 7}];
   Wj = Table[Expand[Sum[jMul[Take[Vj[[i]], 3], DV[[a, i]], 2], {i, 7}]], {a, 7}];
   chk2 = Table[Module[{i = pr[[1]], j = pr[[2]]},
       Table[D[Wj[[a, 3]], ee[i], ee[j]] - c0X[[i, j]] Wj[[a, 1]] - wsign Sum[cc[[i, j, kk]] Coefficient[Wj[[a, 2]], ee[kk]], {kk, 7}], {a, 7}]], {pr, pairs}];
   ok2 = AllTrue[Flatten[Together[chk2]], # === 0 &];
   <|"ok1" -> ok1, "ok2" -> ok2, "nz1" -> Count[Flatten[Table[D[Vj[[a, 3]], ee[pr[[1]]], ee[pr[[2]]]], {pr, pairs}, {a, 7}]], x_ /; x =!= 0],
     "nz2" -> Count[Flatten[Table[D[Wj[[a, 3]], ee[pr[[1]]], ee[pr[[2]]]], {pr, pairs}, {a, 7}]], x_ /; x =!= 0]|>];
Do[Module[{r = shiftTest[s, 3, -1, 1]},
   Print["  point s = ", s, ": nonzero second derivatives of V in ", r["nz1"], " of 196 entries, of W in ", r["nz2"], " of 196", tm[]];
   chk["s = " <> ToString[s] <> ": V = dX/du_3 is twisted of weight -1/2: D_i D_j V = (1/4) c0_ij V - (1/2) sum_k c^k_ij D_k V EXACTLY (196 identities)", r["ok1"]];
   chk["s = " <> ToString[s] <> ": W = D_V V is twisted of weight -1: D_i D_j W = c0_ij W - sum_k c^k_ij D_k W EXACTLY (196 identities)", r["ok2"]];
   chk["  (non-vacuity) the second derivatives of V and W are nonzero in most entries", r["nz1"] > 150 && r["nz2"] > 150]], {s, pts[[All, 1]]}];
Module[{s = pts[[1, 1]], r},
  r = shiftTest[s, 2, -1, 1];
  ctrl["d/du_2 in place of d/du_3 (wrong node): the weight -1/2 equation fails", ! r["ok1"]];
  r = shiftTest[s, 3, 1, 1];
  ctrl["the weight +1/2 in place of -1/2 (sign of the sum term flipped): the equation fails", ! r["ok1"]];
  r = shiftTest[s, 3, -1, -1];
  ctrl["Theta -> -Theta: the weight -1/2 equation fails", ! r["ok1"]]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
