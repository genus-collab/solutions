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
(* d12-b.wls -- E7 large radius, stage D part 1 (workflow 4, agent d12), 7 Oct 2026.
   THE SHEET EQUATION OF D1 THROUGH ORDER 4 IN LAMBDA, exactly, at generic points X0 of the torus (rational s_k = e^{<omega_k, X0>}).
   D1 (the E7 analogue of lem:E6Iqde) rests on the sheet equation E_gk(<omega, X'(X, Lambda)>) = 0, X'(X, Lambda) = u^{-1}(u(X) - Lambda e_3)
   (lr7/p1 Lemma P1, Step 1, the E7 form of lem:E6sheet).  Its proof expands X'(X, Lambda) = sum_n (-Lambda)^n/n! F_n(X), F_n := e^n X, e = d/du_3,
   and the order-n identity is that F_n is twisted of weight -n/2 (the cited shift lemma with the E7 constant c = 2):
        D_i D_j F_n = (n^2/4) c0_ij F_n - (n/2) sum_k c^k_ij D_k F_n      (x-coordinates, c0 = -48 C, c^k_ij of eq:cres at lambda = 1),
   for all 56 weights at once (F_n is the vector).  lr7/p1 (S8) checked n = 1, 2 at three points; here n = 1, 2, 3, 4 (degree 4, CLAUDE.md
   rule 3), from exact (N+2)-jets of the characters, N = 4 (orders 1..4 need the 6-jet).  The jets of V = J^{-1} e_3 are exact to the degree
   used: the Neumann series of (J0 + (J - J0))^{-1} truncated at the jet degree is exact, as J - J0 has no constant term.
   Characters (u_1..u_7 = W_133, W_8645, W_365750, W_27664, W_1539, W_56, W_912): the recipe of lr7/p1 p1-exact-b.wls (power sums over the 56,
   the 126 roots and the 576-orbit), re-implemented here.  Controls: the coefficient n/4 in place of n^2/4 at n = 3, 4; d/du_2 in place of d/du_3;
   Theta -> -Theta.  Usage: d12-b.wls [NMAX]  (NMAX = highest order n, default 4).
   Reads (read only): PROJECT/scripts/data/e7/{e7-group-data.m, e7-orbits.m}.  PASS/FAIL; controls must be detected; exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
allZero[lst_] := AllTrue[Flatten[{lst}], # === 0 &];
PJ = Global`pkgVProj;
argv = Rest[$ScriptCommandLine];
nMax = If[Length[argv] >= 1, ToExpression[argv[[1]]], 4];
NJ = nMax + 2;   (* jet degree of the characters *)
Print["d12-b.wls   ", DateString[], "   orders n = 1..", nMax, ", character jets of degree ", NJ];
fGD = PJ <> "/scripts/data/e7/e7-group-data.m"; fOR = PJ <> "/scripts/data/e7/e7-orbits.m";
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
Do[Print["  input ", f, "  sha256 ", sha[f]], {f, {fGD, fOR}}];
gd = Global`pkgGet[fGD]; orf = Global`pkgGet[fOR];
{Cart, posRoots} = {"Cart", "posRoots"} /. gd;
{orbsD} = {"dynkin"} /. orf;
A56 = orbsD[[6]]; ARt = orbsD[[1]]; A576 = orbsD[[7]];
chk["orbit sizes 56, 126, 576 (omega_6, the roots, omega_7)", {Length[A56], Length[ARt], Length[A576]} == {56, 126, 576}];
epsV = Table[ee[i0], {i0, 7}];

(* ---------------- exact jets: lists of homogeneous components of degree 0..N in ee ---------------- *)
powTab[A_, N_] := Table[Table[Expand[(A[[r0]] . epsV)^d0], {d0, 0, N}], {r0, Length[A]}];
blockJet[pw_, Ev_, k_, N_] := Table[Expand[Sum[Ev[[r0]]^k k^d0 pw[[r0, d0 + 1]], {r0, Length[Ev]}]/d0!], {d0, 0, N}];
jMul[a_, b_, N_] := Table[Expand[Sum[a[[i0 + 1]] b[[d0 - i0 + 1]], {i0, 0, d0}]], {d0, 0, N}];
jConst[c_, N_] := Join[{c}, ConstantArray[0, N]];
charJets[s_, N_] := Module[{E56, ERt, E576, pw56, pwR, pw576, pk, Pa, Pb, yv, e2, e3, e4, p11, one},
   E56 = Table[Times @@ (s^a), {a, A56}]; ERt = Table[Times @@ (s^a), {a, ARt}]; E576 = Table[Times @@ (s^a), {a, A576}];
   pw56 = powTab[A56, N]; pwR = powTab[ARt, N]; pw576 = powTab[A576, N];
   pk = Table[blockJet[pw56, E56, k, N], {k, 4}];
   Pa = blockJet[pwR, ERt, 1, N] + jConst[7, N]; Pb = blockJet[pwR, ERt, 2, N] + jConst[7, N]; yv = blockJet[pw576, E576, 1, N];
   one = jConst[1, N];
   p11 = jMul[pk[[1]], pk[[1]], N];
   e2 = (p11 - pk[[2]])/2;
   e3 = (jMul[p11, pk[[1]], N] - 3 jMul[pk[[1]], pk[[2]], N] + 2 pk[[3]])/6;
   e4 = (jMul[p11, p11, N] - 6 jMul[p11, pk[[2]], N] + 3 jMul[pk[[2]], pk[[2]], N] + 8 jMul[pk[[1]], pk[[3]], N] - 6 pk[[4]])/24;
   Expand /@ {Pa, (jMul[Pa, Pa, N] - Pb)/2 - Pa, e4 - e2, e3 - pk[[1]], e2 - one, pk[[1]], yv + 6 pk[[1]]}];
dynB = Table[Cart . b, {b, posRoots}];
cXat[s_, sgn_] := Module[{Qb = Table[Times @@ (s^(-dynB[[r0]])), {r0, 63}], th},
   th = sgn (1 + Qb)/(1 - Qb);
   Table[Sum[dynB[[r0, i]] dynB[[r0, j]] posRoots[[r0, kk]] th[[r0]], {r0, 63}], {i, 7}, {j, 7}, {kk, 7}]];
c0X = -48 Cart;
pairs = Flatten[Table[{i, j}, {i, 7}, {j, i, 7}], 1];
offWallQ[s_] := AllTrue[Table[Times @@ (s^(-Cart . b)), {b, posRoots}], # =!= 1 &];

(* F_n = e^n X as jets; e = d/du_node.  V = J^{-1} e_node with J_ji = D_i u_j. *)
fJets[jet_, node_, N_] := Module[{Jjet, J0, iJ0, K, V0, vn, Vj, Fl, deg},
   Jjet = Table[Table[D[jet[[j, d0 + 2]], ee[i]], {d0, 0, N - 1}], {j, 7}, {i, 7}];
   J0 = Jjet[[All, All, 1]];
   If[Det[J0] === 0, Return[$Failed, Module]];
   iJ0 = Inverse[J0];
   K = Table[Expand[Sum[iJ0[[a, j]] Jjet[[j, i]], {j, 7}]] - Join[{iJ0[[a]] . J0[[All, i]]}, ConstantArray[0, N - 1]], {a, 7}, {i, 7}];
   V0 = iJ0 . UnitVector[7, node];
   vn = Table[jConst[V0[[a]], N - 1], {a, 7}]; Vj = vn;
   Do[vn = Table[-Sum[jMul[K[[a, i]], vn[[i]], N - 1], {i, 7}], {a, 7}]; Vj = Vj + vn, {N - 1}];
   (* Fl[[n]]: the jet of F_n, of degree N - n (F_1 = V of degree N - 1) *)
   Fl = {Vj};
   Do[Module[{Fp = Fl[[-1]], dg = N - n0, DF},
      DF = Table[Table[D[Fp[[a, d0 + 2]], ee[i]], {d0, 0, dg - 1}], {a, 7}, {i, 7}];
      AppendTo[Fl, Table[Expand[Sum[jMul[Take[Vj[[i]], dg], DF[[a, i]], dg - 1], {i, 7}]], {a, 7}]]], {n0, 1, N - 2}];
   Fl];
(* the order-n identity at the point, with the coefficients (cA n^2/4, n/2) *)
twistRes[F_, cc_, n_, cA_] := Flatten[Table[Module[{i = pr[[1]], j = pr[[2]]},
     Table[D[F[[a, 3]], ee[i], ee[j]] - cA (n^2/4) c0X[[i, j]] F[[a, 1]] + (n/2) Sum[cc[[i, j, kk]] Coefficient[F[[a, 2]], ee[kk]], {kk, 7}], {a, 7}]], {pr, pairs}]];

(* development run logs/d12-b-dev-n2.log: the candidate {3/2, 5/4, 2/3, 7/3, 4/5, 5/2, 3/7} lies ON A WALL (caught by the off-walls check);
   the first point is now the first off-wall point of a fixed candidate list; the second is p1-exact-b's first point *)
cand1 = {{3/2, 5/4, 2/3, 7/3, 4/5, 5/2, 3/7}, {11/7, 13/5, 2/9, 17/4, 5/11, 9/2, 7/13}, {5/3, 7/2, 3/8, 9/4, 2/7, 11/3, 4/9}};
Print["  candidates on a wall: ", Select[cand1, ! offWallQ[#] &]];
pts = {SelectFirst[cand1, offWallQ], {2, 3/2, 5/3, 7/5, 1/2, 4/3, 3}};
chk["a first off-wall point exists in the candidate list", ListQ[pts[[1]]]];
Do[Module[{s = pts[[ip]], jet, Fl, ccP, ccM, res, nz},
   section["point s = " <> ToString[s, InputForm]];
   If[! chk["s = " <> ToString[s, InputForm] <> " is off the walls (Q_beta != 1 for all 63 positive roots)", offWallQ[s]], Continue[]];
   jet = charJets[s, NJ];
   Print["  character jets of degree ", NJ, " computed", tm[]];
   Fl = fJets[jet, 3, NJ];
   chk["the Jacobian of the characters is invertible at the point", Fl =!= $Failed];
   If[Fl === $Failed, Continue[]];
   Print["  jets of F_1..F_", Length[Fl], " computed (degrees ", Table[Length[Fl[[n0, 1]]] - 1, {n0, Length[Fl]}], ")", tm[]];
   ccP = cXat[s, 1]; ccM = cXat[s, -1];
   Do[Module[{F = Fl[[n0]]},
      res = twistRes[F, ccP, n0, 1];
      nz = Count[Flatten[Table[D[F[[a, 3]], ee[pr[[1]]], ee[pr[[2]]]], {pr, pairs}, {a, 7}]], x_ /; x =!= 0];
      Print["  n = ", n0, ": ", Count[res, x_ /; x =!= 0], " nonzero residuals among ", Length[res], "; nonzero second derivatives of F_n: ", nz, " of 196", tm[]];
      chk["n = " <> ToString[n0] <> ": F_n = e^n X is twisted of weight -n/2: D_i D_j F_n = (n^2/4) c0_ij F_n - (n/2) sum_k c^k_ij D_k F_n EXACTLY (28 pairs x 7 components)",
        allZero[res]];
      chk["  (non-vacuity) n = " <> ToString[n0] <> ": the second derivatives of F_n are nonzero in most entries, and F_n(X0) != 0", nz > 150 && ! allZero[F[[All, 1]]]];
      If[ip == 1 && n0 >= 3,
       ctrl["n = " <> ToString[n0] <> ": the coefficient n/4 in place of n^2/4 fails", ! allZero[twistRes[F, ccP, n0, 1/n0]]]];
      If[ip == 1 && n0 == nMax, ctrl["n = " <> ToString[n0] <> ": Theta -> -Theta fails", ! allZero[twistRes[F, ccM, n0, 1]]]]], {n0, 1, Min[nMax, Length[Fl]]}];
   If[ip == 1, Module[{Fl2 = fJets[jet, 2, NJ]},
      ctrl["d/du_2 in place of d/du_3 (wrong node): the order-" <> ToString[nMax] <> " identity fails", Fl2 =!= $Failed && ! allZero[twistRes[Fl2[[nMax]], ccP, nMax, 1]]];
      ctrl["d/du_2 in place of d/du_3: the order-1 identity fails", Fl2 =!= $Failed && ! allZero[twistRes[Fl2[[1]], ccP, 1, 1]]]]]], {ip, Length[pts]}];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
