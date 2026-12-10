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
(* p1-exact-c.wls -- prerequisite P1 (E7 Part B ray periods are twisted periods).  EXACT CHECKS, PART C: at the orbifold point X = xi.
   Arithmetic in Q(zeta_48) (w = e^{2 pi i/48}, reduction modulo w^16 - w^8 + 1); e^{<omega, xi>} = w^{-c . marks} (c = root coordinates).
   S4  the characters at xi from the recipe (power sums over the 56, the roots, the 576-orbit), as exact 2-jets in the x-coordinates:
       u(xi) = y0 = (-2, 3, -3, 0, 1, 0, 0) and du/dtau = J(xi) M^-1 = LW (Part B's linear parts, used for its insertions).
   S9  THE EXACT FORM AT THE ORBIFOLD POINT, on the three components through which Part B's rays and the clean rays run: at tau = 0 the curve is
       p_3 (Lambda - Lambda_4)(Lambda - Lambda_6)(Lambda - Lambda_12); at a rational mu0 and Lambda = Lambda_k(mu0) (k = 4, 6, 12) every
       derivative of Lambda (implicit differentiation, with the exact 2-jets of the characters at xi) lies in Q(zeta_48), the divisions being by
       the rational numbers F_Lambda, Lambda and D log Lambda; and D Psi_ij = 2 D_i D_j log Lambda must hold exactly for all 28 pairs (x-coordinates,
       c^0 = -48 C, c^k_ij(xi) = sum_beta <a_i,b><a_j,b> b_k Theta(q^beta)).  Three mu0 per component.  Controls: Theta -> -Theta; 4 l l -> 2 l l;
       the second-order jets H of the characters set to zero (the second-order insertions matter).
   Reads (read only): [PROJECT]/scripts/data/e7/{e7-group-data.m, e7-orbits.m}, scripts/data/e7lg/curveE7-raw.m.
   PASS/FAIL, controls must be detected, exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
PJ = Global`pkgVProj;
Print["p1-exact-c.wls   ", DateString[]];
gd = Global`pkgGet[PJ <> "/scripts/data/e7/e7-group-data.m"];
of = Global`pkgGet[PJ <> "/scripts/data/e7/e7-orbits.m"];
raw = Global`pkgGet[PJ <> "/scripts/data/e7lg/curveE7-raw.m"];
{Cart, marks, posRoots, Minv} = {"Cart", "marks", "posRoots", "Minv"} /. gd;
{orbs, dynk} = {"orbits", "dynkin"} /. of;
PhiW = w^16 - w^8 + 1;
redW[e_List] := redW /@ e;      (* run 1 lacked this list rule: PolynomialRemainder received a matrix (logs/p1-exact-c-1.log) *)
redW[e_] := PolynomialRemainder[Expand[e], PhiW, w];
invW[p_] := Module[{gg = PolynomialExtendedGCD[redW[p], PhiW, w]}, If[FreeQ[gg[[1]], w] && gg[[1]] =!= 0, redW[gg[[2, 1]]/gg[[1]]], $Failed]];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}];
epsV = Table[ee[i], {i, 7}];
y0 = {-2, 3, -3, 0, 1, 0, 0};
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3}, {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};

(* ---------------- exact 2-jets over Q(zeta_48) ---------------- *)
chk["<omega, xi> = -2 pi i c.marks/48 with c.marks an integer for every weight of the three orbits used (so e^{<omega, xi>} is in mu_48)",
  AllTrue[Flatten[Table[orbs[[i, j]] . marks, {i, {1, 6, 7}}, {j, Length[orbs[[i]]]}]], IntegerQ]];
phase[c_] := w^Mod[-c . marks, 48];
E56 = phase /@ orbs[[6]]; ERt = phase /@ orbs[[1]]; E576 = phase /@ orbs[[7]];
A56 = dynk[[6]]; ARt = dynk[[1]]; A576 = dynk[[7]];
NJ = 2;
powTab[A_, N_] := Table[Table[Expand[(A[[r]] . epsV)^d], {d, 0, N}], {r, Length[A]}];
blockJet[pw_, Ev_, k_, N_] := Table[redW[Sum[Ev[[r]]^k k^d pw[[r, d + 1]], {r, Length[Ev]}]/d!], {d, 0, N}];
jMul[a_, b_, N_] := Table[redW[Sum[a[[i + 1]] b[[d - i + 1]], {i, 0, d}]], {d, 0, N}];
jConst[c_, N_] := Join[{c}, ConstantArray[0, N]];
jet = Module[{pw56, pwR, pw576, pk, P1, P2, y, e2, e3, e4, p11, one = jConst[1, NJ]},
   pw56 = powTab[A56, NJ]; pwR = powTab[ARt, NJ]; pw576 = powTab[A576, NJ];
   pk = Table[blockJet[pw56, E56, k, NJ], {k, 4}];
   P1 = blockJet[pwR, ERt, 1, NJ] + jConst[7, NJ]; P2 = blockJet[pwR, ERt, 2, NJ] + jConst[7, NJ]; y = blockJet[pw576, E576, 1, NJ];
   p11 = jMul[pk[[1]], pk[[1]], NJ];
   e2 = (p11 - pk[[2]])/2;
   e3 = (jMul[p11, pk[[1]], NJ] - 3 jMul[pk[[1]], pk[[2]], NJ] + 2 pk[[3]])/6;
   e4 = (jMul[p11, p11, NJ] - 6 jMul[p11, pk[[2]], NJ] + 3 jMul[pk[[2]], pk[[2]], NJ] + 8 jMul[pk[[1]], pk[[3]], NJ] - 6 pk[[4]])/24;
   Map[redW, {P1, (jMul[P1, P1, NJ] - P2)/2 - P1, e4 - e2, e3 - pk[[1]], e2 - one, pk[[1]], y + 6 pk[[1]]}, {2}]];
Print["  2-jets of the characters at xi built", tm[]];

(* ============================== S4 ============================== *)
section["S4  the characters at xi: values and linear parts"];
u0 = jet[[All, 1]];
J = Table[redW[Coefficient[jet[[j, 2]], ee[i]]], {j, 7}, {i, 7}];
H = Table[redW[D[jet[[j, 3]], ee[i], ee[k]]], {j, 7}, {i, 7}, {k, 7}];
Print["  u(xi) = ", u0];
chk["u(xi) = y0 = (-2, 3, -3, 0, 1, 0, 0) exactly", u0 === y0];
chk["du/dtau at xi = J(xi) M^-1 = LW exactly (Part B's linear parts; also scripts/e7/verify-E7-group.wls S9)", redW[J . Minv] === LW];
ctrl["with the phases e^{+c.marks} (the point -xi) the linear part of u_6 = p_1(56) is not the row LW_6",
  Module[{E56m = (w^Mod[# . marks, 48]) & /@ orbs[[6]], dp},
   dp = redW[Total[Table[E56m[[r]] A56[[r]], {r, 56}]]];             (* the gradient of p_1 = u_6 at -xi in the x-coordinates *)
   Print["  control: the linear part of u_6 at -xi is ", redW[dp . Minv], " against LW_6 = ", LW[[6]]];
   VectorQ[redW[dp . Minv], FreeQ[#, PolynomialRemainder] &] && redW[dp . Minv] =!= LW[[6]]]];
chk["(non-vacuity) the Hessians of the characters at xi are not all zero", Count[Flatten[H], x_ /; x =!= 0] > 0];

(* ============================== S9 ============================== *)
section["S9  the exact form of lem:E6exact at tau = 0 on C_4, C_6, C_12 (exact in Q(zeta_48))"];
mB = posRoots . marks;
thetaQ = Association[Table[m -> redW[(1 + w^m) invW[1 - w^m]], {m, Union[mB]}]];
dynB = Table[Cart . b, {b, posRoots}];
cX[sgn_] := Table[redW[Sum[dynB[[r, i]] dynB[[r, j]] posRoots[[r, kk]] sgn thetaQ[mB[[r]]], {r, 63}]], {i, 7}, {j, 7}, {kk, 7}];
cXp = cX[1]; cXm = cX[-1];
c0X = -48 Cart;
pairs = Flatten[Table[{i, j}, {i, 7}, {j, i, 7}], 1];
dv = <|"FL" -> D[PL, Lam], "Fm" -> D[PL, mu], "Fy" -> Table[D[PL, u[j]], {j, 7}], "FLL" -> D[PL, Lam, Lam], "FLm" -> D[PL, Lam, mu], "Fmm" -> D[PL, mu, mu],
   "FLy" -> Table[D[PL, Lam, u[j]], {j, 7}], "Fmy" -> Table[D[PL, mu, u[j]], {j, 7}], "Fyy" -> Table[D[PL, u[j], u[k]], {j, 7}, {k, 7}]|>;
Print["  derivatives of P built", tm[]];
efAt0[k_, mu0_, cc_, a4_, HH_] := Module[{L0 = mu0^k + mu0^-k, sub, ev, FL, Fm, Fy, FLL, FLm, Fmm, FLy, Fmy, Fyy, Fval, Li, Lmu, Lij, Limu, Lmumu, li, Dli, del, Ddel, res},
   sub = Join[{mu -> mu0, Lam -> L0}, Thread[uS -> y0]];
   ev[e_] := e /. sub;
   Fval = PL /. sub;
   FL = ev[dv["FL"]]; Fm = ev[dv["Fm"]]; Fy = ev /@ dv["Fy"]; FLL = ev[dv["FLL"]]; FLm = ev[dv["FLm"]]; Fmm = ev[dv["Fmm"]];
   FLy = ev /@ dv["FLy"]; Fmy = ev /@ dv["Fmy"]; Fyy = Map[ev, dv["Fyy"], {2}];
   Li = Table[redW[-(Fy . J[[All, i]])/FL], {i, 7}];
   Lmu = -Fm/FL;
   Lij = Table[redW[-(J[[All, i]] . Fyy . J[[All, j]] + Fy . HH[[All, i, j]] + FLy . (J[[All, i]] Li[[j]] + J[[All, j]] Li[[i]]) + FLL Li[[i]] Li[[j]])/FL], {i, 7}, {j, 7}];
   Limu = Table[redW[-(Fmy . J[[All, i]] + (FLy . J[[All, i]]) Lmu + FLm Li[[i]] + FLL Li[[i]] Lmu)/FL], {i, 7}];
   Lmumu = -(Fmm + 2 FLm Lmu + FLL Lmu^2)/FL;
   li = Li/L0;
   Dli = Table[redW[mu0 (Limu[[i]]/L0 - Li[[i]] Lmu/L0^2)], {i, 7}];
   del = mu0 Lmu/L0;
   Ddel = mu0 Lmu/L0 + mu0^2 Lmumu/L0 - mu0^2 Lmu^2/L0^2;
   res = Table[Module[{i = pr[[1]], j = pr[[2]], R, DR, DPsi, Tij},
       R = a4 li[[i]] li[[j]] - c0X[[i, j]] - 2 Sum[cc[[i, j, kk]] li[[kk]], {kk, 7}];
       DR = a4 (Dli[[i]] li[[j]] + li[[i]] Dli[[j]]) - 2 Sum[cc[[i, j, kk]] Dli[[kk]], {kk, 7}];
       DPsi = DR/(2 del) - R Ddel/(2 del^2);
       Tij = 2 (Lij[[i, j]]/L0 - Li[[i]] Li[[j]]/L0^2);
       {redW[DPsi - Tij], redW[Tij] =!= 0}], {pr, pairs}];
   <|"ok" -> (Fval === 0 && FL =!= 0 && L0 =!= 0 && del =!= 0), "res" -> res[[All, 1]], "nz" -> Count[res[[All, 2]], True]|>];
Do[Module[{r},
   r = efAt0[k, mu0, cXp, 4, H];
   chk["C_" <> ToString[k] <> ", mu0 = " <> ToString[mu0, InputForm] <> ": Lambda_k(mu0) is a simple root, and D Psi_ij = 2 D_i D_j log Lambda EXACTLY for all 28 pairs (" <>
      ToString[r["nz"]] <> " of 28 right-hand sides nonzero)", r["ok"] && AllTrue[r["res"], # === 0 &] && r["nz"] >= 1]], {k, {4, 6, 12}}, {mu0, {2, 3/5, 7/4}}];
Module[{r1, r2, r3, H0 = ConstantArray[0, {7, 7, 7}]},
  r1 = efAt0[4, 2, cXm, 4, H];
  ctrl["C_4, mu0 = 2, Theta -> -Theta: the exact form fails", r1["ok"] && Count[r1["res"], x_ /; x =!= 0] > 0];
  r2 = efAt0[6, 2, cXp, 2, H];
  ctrl["C_6, mu0 = 2, 4 l l -> 2 l l: the exact form fails", r2["ok"] && Count[r2["res"], x_ /; x =!= 0] > 0];
  r3 = efAt0[4, 3/5, cXp, 4, H0];
  ctrl["C_4, mu0 = 3/5, the Hessians of the characters replaced by 0: the exact form fails", r3["ok"] && Count[r3["res"], x_ /; x =!= 0] > 0]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
