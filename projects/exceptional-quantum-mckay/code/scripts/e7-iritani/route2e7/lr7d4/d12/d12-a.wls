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
(* d12-a.wls -- E7 large radius, stage D part 1 (workflow 4, agent d12), 7 Oct 2026.
   EXACT CHECKS of the E7-specific identities that enter D1 (the E7 analogue of lem:E6Iqde: the quantum differential equation for
   Lambda-plane integrals) and D2 (the E7 analogue of prop:E6Iexact: the exact relation).
   S1  the QDE of the resolution (eq:QDEtau for 2O): Cartan data, the 63 positive roots, ages, the pairing, M^T eta M = -C over Q(zeta_48),
       so that C^0 = 48 eta in the tau-coordinates is c0 = -48 C in the x-coordinates.
   S2  flatness on the tube: potentiality and commutativity identically (symbolic in the 63 values Theta(Q^g) and their derivatives); the
       blocks of [Cal_a, Cal_b] with an index 0 vanish identically; the remaining (associativity, WDVV) block is a CITED theorem
       (Bryan-Gholampour's product is a quantum product), and is here in addition PROVED as an identity of functions off the walls by an
       exact reduction to the 336 A2 planes of E7 (the addition formula of Theta), with three controls.
   S3  the tube W = {X(t) + Y : t >= 0, |<beta, Y>| < 2 pi/48 for all beta in R+}: 1 <= m_beta <= 47, <beta, d> >= 1, wall-freeness.
   S4  the eight columns: levels, phases, x_3 on the path; the leading terms solve the Q = 0 system (eikonal and Jordan identities); det W0.
   S5  the resonance set P_J = (Z/2 u Z/3) \ {0} from the fixed-point weights (the 42 ordered pairs).
   S6  R(q): det R = 16 q^22, R^{-1} has Laurent-polynomial entries (entire in h); R(q) M(h) = A^{-1}_pred(h) in all 64 entries
       (Laurent identities and the closed meromorphic forms), with controls.
   S7  the poles of M(h) and A^{-1}_pred(h) in Re h < 0 lie in P_J (structure of the Gamma and harmonic-number factors).
   S8  the 56 weights span the weight space and are integral; the tail coefficients A_0(b) = dim(b)/12 > 0 from the final roots of lr7/b.
   S9  the integration by parts of D1 with the E7 normalisation, symbolically for a generic function f(ell, tau_1..tau_7).
   Writes data/d12-a.m (the exact data of S4-S7 for data/d12.m).
   Reads (read only): PROJECT/scripts/data/e7/{e7-group-data.m, e7-orbits.m}, PROJECT/work/eki/data/{e7lg-fix.m, e7lg-k2.m},
   PROJECT/work/route2e7/rE7/data/e7-R.m, PROJECT/work/route2e7/lr7/b/data/b-book-a.m, PROJECT/work/route2e7/lr7/p3/e7-JZ-leading.m.
   PASS/FAIL per check; every control must be detected; exit 1 on any failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
allZero[lst_] := AllTrue[Flatten[{lst}], # === 0 &];
myDir = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
PJ = Global`pkgVProj;
Print["d12-a.wls   ", DateString[], "   folder ", myDir];
fGD = PJ <> "/scripts/data/e7/e7-group-data.m"; fOR = PJ <> "/scripts/data/e7/e7-orbits.m";
fFX = PJ <> "/work/eki/data/e7lg-fix.m"; fK2 = PJ <> "/work/eki/data/e7lg-k2.m";
fRR = PJ <> "/work/route2e7/rE7/data/e7-R.m"; fBK = PJ <> "/work/route2e7/lr7/b/data/b-book-a.m";
fJZ = PJ <> "/work/route2e7/lr7/p3/e7-JZ-leading.m";
inFiles = {fGD, fOR, fFX, fK2, fRR, fBK, fJZ};
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
inHashes = Table[f -> sha[f], {f, inFiles}];
Do[Print["  input ", f[[1]], "  sha256 ", f[[2]]], {f, inHashes}];
gd = Global`pkgGet[fGD]; orf = Global`pkgGet[fOR]; fx = Global`pkgGet[fFX]; k2 = Global`pkgGet[fK2]; rrD = Global`pkgGet[fRR]; bk = Global`pkgGet[fBK]; jz = Global`pkgGet[fJZ];

(* ================================================================ S1 ================================================================ *)
section["S1  the quantum differential equation of the resolution (eq:QDEtau for 2O)"];
{Cart, marks, posRoots, mBeta, Mmat, etaJK, cyc, nG, ages, centOrd, clSize, dims, irrNames, classNames} =
  {"Cart", "marks", "posRoots", "mBeta", "Mmat", "etaJK", "cyclotomic", "nG", "ages", "centOrd", "clSize", "dims", "irrNames", "classNames"} /. gd;
dd = {1, 1, 1, 2, 3, 4, 5};
red[p_] := PolynomialRemainder[Expand[p], cyc, w];
chk["Cart is symmetric, positive definite, det 2 (E7; chain 1-2-3-4-5-6 with 7 on the trivalent node 3)",
  SymmetricMatrixQ[Cart] && PositiveDefiniteMatrixQ[Cart] && Det[Cart] == 2 && Cart[[3, 7]] == -1 && Count[Cart[[3]], -1] == 3];
chk["63 distinct positive roots: non-negative integer coordinates and <beta, beta> = 2 (hence all positive roots of E7)",
  Length[posRoots] == 63 && DuplicateFreeQ[posRoots] && AllTrue[Flatten[posRoots], IntegerQ[#] && # >= 0 &] && AllTrue[posRoots, # . Cart . # == 2 &]];
chk["the highest root is marks = (2,3,4,3,2,1,2) and dominates every positive root", marks == {2, 3, 4, 3, 2, 1, 2} && MemberQ[posRoots, marks] &&
   AllTrue[posRoots, AllTrue[marks - #, NonNegative] &]];
chk["mBeta = posRoots . marks", mBeta == posRoots . marks];
chk["cyclotomic = Phi_48(w) = w^16 - w^8 + 1 (Q(zeta_48), w = e^{2 pi i/48}: i = w^12)", Expand[cyc - Cyclotomic[48, w]] === 0 && red[w^24] === -1 && red[w^12 w^12] === -1];
chk["|G| = 48 = sum of the class sizes; centraliser orders 48/clSize; every class self-inverse", nG == 48 && Total[clSize] == 48 && centOrd == 48/clSize &&
   ("invClass" /. gd) == Range[8]];
chk["all seven twisted sectors have age 1 (f1 + f2 = 1): the QDE at lambda = nu is the QDE at lambda = 1 with z -> z/nu (rmk:E6Ihomog)",
  AllTrue[Rest[ages], Total[#] == 1 &] && First[ages] == {0, 0}];
etaT = etaJK[[2 ;; 8, 2 ;; 8]];
chk["the pairing on the twisted sectors is diag(1/|C(g)|) = diag(1/48, 1/8, 1/6, 1/6, 1/8, 1/8, 1/4)", etaT == DiagonalMatrix[1/centOrd[[2 ;; 8]]]];
MtEM = Map[red, Transpose[Mmat] . etaT . Mmat, {2}];
chk["M^T eta M = -C exactly in Q(zeta_48) (lem:E6dict(ii) for 2O); hence C^0_gk = 48 eta_gk is c0_ij = (M^T C^0 M)_ij = -48 C_ij in x-coordinates",
  MtEM === -Cart && Map[red, Transpose[Mmat] . (48 etaT) . Mmat, {2}] === -48 Cart];
Module[{etaBad = etaT},
  etaBad[[2, 2]] = etaT[[7, 7]]; etaBad[[7, 7]] = etaT[[2, 2]];
  ctrl["the pairing with the [4] and [4'] entries exchanged: M^T eta M != -C", Map[red, Transpose[Mmat] . etaBad . Mmat, {2}] =!= -Cart]];
ctrl["the identity matrix in place of eta: M^T M != -C", Map[red, Transpose[Mmat] . Mmat, {2}] =!= -Cart];
Print["  the QDE in x-coordinates (X = xi + sum_a y_a alpha_a, d_a = d/dy_a): z d_a d_b Phi = c0_ab Phi/z + sum_c c^c_ab(Q) d_c Phi, c0 = -48 C,"];
Print["  c^c_ab = sum_{g in R+} <alpha_a,g><alpha_b,g> g_c Theta(Q^g), Theta(Q) = (1+Q)/(1-Q), Q^g = e^{-<g,X>}"];

(* ================================================================ S2 ================================================================ *)
section["S2  flatness on the tube: potentiality and commutativity identically; associativity (cited) proved by reduction to the A2 planes"];
Gm = Table[(Cart . posRoots[[r0]])[[a0]], {a0, 7}, {r0, 63}];   (* Gm[[a, r]] = <alpha_a, g_r> *)
c0x = -48 Cart;
cS[a_, b_, c_] := cS[a, b, c] = Sum[Gm[[a, r0]] Gm[[b, r0]] posRoots[[r0, c]] TT[r0], {r0, 63}];
derivLin[ex_, d_] := Sum[Coefficient[ex, TT[r0]] (-Gm[[d, r0]]) DT[r0], {r0, 63}];   (* d/dy_d of a linear form in the TT: d_d Q^g = -<alpha_d, g> Q^g *)
potOK = AllTrue[Flatten[Table[Expand[derivLin[cS[a, b, c], d] - derivLin[cS[d, b, c], a]], {a, 7}, {d, a + 1, 7}, {b, 7}, {c, 7}]], # === 0 &];
chk["potentiality: d_d c^c_ab = d_a c^c_db identically (all a, d, b, c), i.e. d_d Cal_a = d_a Cal_d", potOK];
Module[{cBad, bad},
  cBad[a_, b_, c_] := Sum[posRoots[[r0, a]] Gm[[b, r0]] posRoots[[r0, c]] TT[r0], {r0, 63}];
  bad = Table[Expand[derivLin[cBad[a, b, c], d] - derivLin[cBad[d, b, c], a]], {a, 1, 2}, {d, a + 1, 7}, {b, 7}, {c, 7}];
  ctrl["the coefficient g_a (root coordinate) in place of <alpha_a, g>: potentiality fails", ! allZero[bad]]];
chk["commutativity: c^c_ab = c^c_ba identically", allZero[Table[Expand[cS[a, b, c] - cS[b, a, c]], {a, 7}, {b, a + 1, 7}, {c, 7}]]];
CalS[a_, c0m_] := Table[Which[i0 == 1 && j0 == 1, 0, i0 == 1, If[j0 - 1 == a, 1, 0], j0 == 1, c0m[[a, i0 - 1]], True, cS[a, i0 - 1, j0 - 1]], {i0, 8}, {j0, 8}];
unitBlocks[c0m_] := Flatten[Table[Module[{A = CalS[a, c0m], B = CalS[b, c0m]},
     {Expand[A[[1]] . B - B[[1]] . A], Expand[A . B[[All, 1]] - B . A[[All, 1]]]}], {a, 7}, {b, a + 1, 7}]];
chk["the row and the column of index 0 of [Cal_a, Cal_b] vanish identically (unit axiom, and sum_e c^e_ad c0_eb totally symmetric)", allZero[unitBlocks[c0x]]];
ctrl["c0 = -48 Id in place of -48 C: the column of index 0 of some [Cal_a, Cal_b] is nonzero", ! allZero[unitBlocks[-48 IdentityMatrix[7]]]];
(* THE ASSOCIATIVITY BLOCK, as an identity of functions on the complement of the walls (an exact proof by reduction to A2 planes).
   The (d,c) entry of [Cal_a, Cal_b] is c0_ad delta_bc - c0_bd delta_ac + sum_e (c^e_ad c^c_be - c^e_bd c^c_ae), and
   sum_e c^e_ad c^c_be = sum_{r,s} <a_a,g_r><a_d,g_r><a_b,g_s> (g_s)_c <g_r,g_s> Th_r Th_s  (as sum_e (g_r)_e <alpha_e, g_s> = <g_r, g_s>).
   So the coefficient of the monomial Th_r Th_s (r != s) is K_rs(a,b,d,c) = <g_r,g_s> (G_ar G_bs - G_br G_as)((g_s)_c G_dr - (g_r)_c G_ds), and
   r = s contributes nothing.  Two distinct positive roots with <g_r,g_s> != 0 span an A2 plane with positive roots al, be, ga = al + be;
   Th_g = Theta(Q^g) = coth(<g,X>/2) and Theta(xy)(Theta(x) + Theta(y)) = Theta(x) Theta(y) + 1 give Th_al Th_be - Th_al Th_ga - Th_be Th_ga = -1.
   If K_alga = K_bega = -K_albe on every plane, the quadratic part is the constant -sum_planes K_albe, and associativity is the vanishing of
   c0_ad delta_bc - c0_bd delta_ac - sum_planes K_albe(a,b,d,c) for all a, b, d, c. *)
chk["Theta(xy)(Theta(x) + Theta(y)) = Theta(x) Theta(y) + 1 identically (Theta(x) = (1+x)/(1-x)); with Q^{al+be} = Q^al Q^be this is Th_al Th_be - Th_al Th_ga - Th_be Th_ga = -1",
  Together[((1 + xs ys)/(1 - xs ys)) ((1 + xs)/(1 - xs) + (1 + ys)/(1 - ys)) - ((1 + xs)/(1 - xs)) ((1 + ys)/(1 - ys)) - 1] === 0];
ctrl["the same identity with Theta(x) = (1+x)/(1-x)^2 fails", Together[((1 + xs ys)/(1 - xs ys)^2) ((1 + xs)/(1 - xs)^2 + (1 + ys)/(1 - ys)^2) -
     ((1 + xs)/(1 - xs)^2) ((1 + ys)/(1 - ys)^2) - 1] =!= 0];
ipM = Table[posRoots[[r0]] . Cart . posRoots[[s0]], {r0, 63}, {s0, 63}];
Kpair[r_, s_, ipf_] := ipf[ipM[[r, s]]] Outer[Times, Table[Gm[[a, r]] Gm[[b, s]] - Gm[[b, r]] Gm[[a, s]], {a, 7}, {b, 7}],
    Table[posRoots[[s, c]] Gm[[d, r]] - posRoots[[r, c]] Gm[[d, s]], {d, 7}, {c, 7}]];
(* the pair-coefficient formula against the direct matrix commutator at random independent rational values of the 63 Th (no relations imposed) *)
Module[{thR, calR, direct, viaK, sr},
  sr = SeedRandom[20261007];
  thR = Table[RandomInteger[{-40, 40}]/RandomInteger[{1, 9}], {63}];
  calR = Table[CalS[a, c0x] /. TT[r0_] :> thR[[r0]], {a, 7}];
  direct = Table[(calR[[a]] . calR[[b]] - calR[[b]] . calR[[a]])[[2 ;; 8, 2 ;; 8]], {a, 7}, {b, 7}];
  viaK = Table[c0x[[a, d]] KroneckerDelta[b, c] - c0x[[b, d]] KroneckerDelta[a, c], {a, 7}, {b, 7}, {d, 7}, {c, 7}] +
    Sum[If[ipM[[r0, s0]] != 0, Kpair[r0, s0, Identity] thR[[r0]] thR[[s0]], 0], {r0, 63}, {s0, r0 + 1, 63}];
  chk["the pair-coefficient formula K_rs reproduces the direct commutator [Cal_a, Cal_b] (d,c)-blocks at random independent values of the 63 Theta's",
    viaK === direct];
  chk["  (non-vacuity) at such values the commutator is NOT zero: the identities between the Theta's are needed", ! allZero[direct]]];
(* the same comparison EXACTLY, coefficient by coefficient, as a polynomial identity in the 63 independent symbols Th_r: for fixed (a, b, d, c) the
   ordered-pair coefficients of sum_e (c^e_ad c^c_be - c^e_bd c^c_ae) form the 63 x 63 integer matrix Qm = P(a,d,b,c) - P(b,d,a,c),
   P(a,d,b,c)[r,s] = sum_e vv[a,d,e,r] vv[b,e,c,s], vv[a,d,e,r] = G_ar G_dr (g_r)_e (the coefficient of Th_r in c^e_ad); the monomial Th_r Th_s has
   coefficient (Qm + Qm^T)[r,s] for r < s and Qm[r,r] for r = s; the formula's is K_rs for r < s and 0 for r = s.  Both are captured by
   Qm + Qm^T = Kmat (Kmat symmetric with zero diagonal). *)
Module[{vv, gcol, okAll = True, nCmp = 0, nBad = 0, Kmat, Kbad, Qm, Pm},
  vv = Table[Gm[[a, r0]] Gm[[d, r0]] posRoots[[r0, e]], {a, 7}, {d, 7}, {e, 7}, {r0, 63}];
  gcol = Table[posRoots[[r0, c]], {c, 7}, {r0, 63}];
  Pm[a_, d_, b_, c_] := Transpose[vv[[a, d]]] . vv[[b, All, c]];
  Do[Qm = Pm[a, d, b, c] - Pm[b, d, a, c];
   Kmat = ipM (Outer[Times, Gm[[a]], Gm[[b]]] - Outer[Times, Gm[[b]], Gm[[a]]]) (Outer[Times, Gm[[d]], gcol[[c]]] - Outer[Times, gcol[[c]], Gm[[d]]]);
   Kbad = ipM (Outer[Times, Gm[[a]], Gm[[b]]] - Outer[Times, Gm[[b]], Gm[[a]]]) (Outer[Times, Gm[[d]], gcol[[c]]] + Outer[Times, gcol[[c]], Gm[[d]]]);
   nCmp++; If[Qm + Transpose[Qm] =!= Kmat, okAll = False]; If[Qm + Transpose[Qm] =!= Kbad, nBad++], {a, 7}, {b, a + 1, 7}, {d, 7}, {c, 7}];
  chk["EXACT: for all 1029 index tuples (a < b, d, c) the quadratic part of [Cal_a, Cal_b]_(d,c) equals sum_{r<s} K_rs Th_r Th_s coefficient by coefficient " <>
     "(63 x 63 integer matrices; the Th_r^2 coefficients vanish)", okAll && nCmp == 1029];
  Print["  control: tuples on which the wrong-sign formula differs from the commutator: ", nBad, " of ", nCmp];
  ctrl["the formula with (g_s)_c G_dr + (g_r)_c G_ds (wrong sign) differs from the commutator's coefficients", nBad > 0]];
planes = Select[Flatten[Table[{r0, s0, FirstPosition[posRoots, posRoots[[r0]] + posRoots[[s0]], {0}][[1]]}, {r0, 63}, {s0, r0 + 1, 63}], 1], #[[3]] > 0 &];
pairsNZ = Select[Flatten[Table[{r0, s0}, {r0, 63}, {s0, r0 + 1, 63}], 1], ipM[[#[[1]], #[[2]]]] != 0 &];
Print["  A2 planes (positive triples al, be, al+be): ", Length[planes], ";  unordered pairs of positive roots with <g_r, g_s> != 0: ", Length[pairsNZ]];
chk["every non-orthogonal pair of distinct positive roots lies in exactly one A2 triple (336 planes, 1008 pairs)",
  Length[planes] == 336 && Length[pairsNZ] == 1008 && Sort[Flatten[Table[Sort /@ {{p[[1]], p[[2]]}, {p[[1]], p[[3]]}, {p[[2]], p[[3]]}}, {p, planes}], 1]] == Sort[pairsNZ]];
wdvv[c0m_, ipf_] := Module[{patOK = True, const},
   const = Table[c0m[[a, d]] KroneckerDelta[b, c] - c0m[[b, d]] KroneckerDelta[a, c], {a, 7}, {b, 7}, {d, 7}, {c, 7}];
   Do[Module[{kab = Kpair[p[[1]], p[[2]], ipf], kag = Kpair[p[[1]], p[[3]], ipf], kbg = Kpair[p[[2]], p[[3]], ipf]},
      If[! (kag === -kab && kbg === -kab), patOK = False];
      const = const - kab], {p, planes}];
   <|"pattern" -> patOK, "constZero" -> allZero[const], "nonzeroConst" -> Count[Flatten[const], x_ /; x =!= 0]|>];
wd = wdvv[c0x, Identity];
Print["  plane pattern K_alga = K_bega = -K_albe on all planes: ", wd["pattern"], ";  nonzero entries of the constant: ", wd["nonzeroConst"], tm[]];
chk["ASSOCIATIVITY (WDVV) PROVED as an identity of functions off the walls: on all 336 A2 planes K_alga = K_bega = -K_albe, and the remaining constant " <>
   "c0_ad delta_bc - c0_bd delta_ac - sum_planes K_albe vanishes for all a, b, d, c (c0 = -48 C)", wd["pattern"] && wd["constZero"]];
Module[{w1 = wdvv[-24 Cart, Identity], w2 = wdvv[48 Cart, Identity], w3 = wdvv[c0x, Abs]},
  ctrl["|G| = 24 (c0 = -24 C): the constant does not vanish", w1["pattern"] && ! w1["constZero"]];
  ctrl["c0 = +48 C: the constant does not vanish", w2["pattern"] && ! w2["constZero"]];
  ctrl["|<g_r, g_s>| in place of <g_r, g_s>: the plane pattern fails", ! w3["pattern"]]];

(* ================================================================ S3 ================================================================ *)
section["S3  the tube W around the path X(t) = xi + t d (<alpha_j, xi> = -2 pi i marks_j/48, <alpha_j, d> = (1,1,1,2,3,4,5))"];
chk["1 <= m_beta <= 47 for all 63 positive roots (Im <beta, X(t)> = -2 pi m_beta/48 is constant along the path)", AllTrue[mBeta, 1 <= # <= 47 &]];
chk["<beta, d> = beta . (1,1,1,2,3,4,5) >= 1 for all 63 positive roots, with equality exactly for alpha_1, alpha_2, alpha_3 (so |Q_beta(X(t))| <= e^{-t})",
  AllTrue[posRoots . dd, # >= 1 &] && Sort[Select[posRoots, # . dd == 1 &]] == Sort[IdentityMatrix[7][[{1, 2, 3}]]]];
wallFree[mlist_] := AllTrue[mlist, Function[m0, Select[Range[-200, 200], -(m0 + 1) < 48 # < -(m0 - 1) &] === {}]];
chk["wall-freeness of W: for |<beta, Y>| < 2 pi/48 the number Im <beta, X(t) + Y>/(2 pi/48) lies in (-(m_beta+1), -(m_beta-1)), which contains no multiple of 48",
  wallFree[mBeta]];
ctrl["marks raised so that the highest root has m = 48: its interval contains -48 (a wall)", ! wallFree[ReplacePart[mBeta, 63 -> 48]]];
ctrl["the direction d' = (1,1,1,2,3,4,-5): some positive root has <beta, d'> <= 0 (no large-radius limit)", ! AllTrue[posRoots . {1, 1, 1, 2, 3, 4, -5}, # >= 1 &]];
Print["  hence W is convex (Minkowski sum of a half-line and a convex symmetric open set), open, wall-free, contains a neighbourhood of xi,"];
Print["  and |Q_k| <= e^{-t + 2 pi/48} on its slice through X(t)."];

(* ================================================================ S4 ================================================================ *)
section["S4  the eight columns (E2&E1, p1, E4&E5, E5&E6, p6, p7, 1_C, omega_C): levels, phases, leading terms"];
{lamP, lamC} = {"lamP", "lamC"} /. fx;
colNames = {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7", "1_C", "omega_C"};
chk["column order of e7lg-fix.m (ptNames) and of e7-JZ-leading.m agree with (E2&E1, p1, E4&E5, E5&E6, p6, p7, 1_C, omega_C)",
  (("pts" /. fx)[[All, 1]]) == colNames[[1 ;; 6]] && jz["columnOrder"] == colNames && ("ptNames" /. k2) == colNames[[1 ;; 6]]];
vpw = Join[lamP, {lamC, lamC}]/2;
levels = vpw . dd; phasesOverPi = -(vpw . marks)/24;
Print["  levels ", levels, ";  phases/pi ", phasesOverPi];
chk["levels <varpi_c, d> = (103, 105, 104, 110, 122, 107; 102, 102)", levels == {103, 105, 104, 110, 122, 107, 102, 102}];
chk["phases Im<varpi_c, xi>/pi = (-137/24, -47/8, -137/24, -47/8, -6, -17/3; -67/12, -67/12)", phasesOverPi == {-137/24, -47/8, -137/24, -47/8, -6, -17/3, -67/12, -67/12}];
chk["levels and phases equal those of e7-JZ-leading.m", levels == (#["level"] & /@ jz["columns"]) && phasesOverPi == (#["phaseOverPi"] & /@ jz["columns"])];
chk["x_3 = <alpha_3, X(t)> = t - i pi/6 (marks_3 = 4)", Simplify[-2 Pi I marks[[3]]/48 + dd[[3]] tvar - (tvar - I Pi/6)] === 0];
chk["the six point levels are pairwise distinct integers > 102; differences to 102: (1, 3, 2, 8, 20, 5); largest gap 20 (p6)",
  DuplicateFreeQ[levels[[1 ;; 6]]] && AllTrue[levels, IntegerQ] && AllTrue[levels[[1 ;; 6]], # > 102 &] && levels[[1 ;; 6]] - 102 == {1, 3, 2, 8, 20, 5}];
(* the Q = 0 system: Dynkin labels D_F = C lambda_F solve the eikonal system D_a D_b = c0_ab + sum_c c^c_ab(0) D_c; Jordan identity at C *)
c0S = Table[Sum[Gm[[a, r0]] Gm[[b, r0]] posRoots[[r0, c]], {r0, 63}], {a, 7}, {b, 7}, {c, 7}];   (* c^c_ab(0): Theta(0) = 1 *)
eik[Dv_] := Flatten[Table[Dv[[a]] Dv[[b]] - c0x[[a, b]] - Sum[c0S[[a, b, c]] Dv[[c]], {c, 7}], {a, 7}, {b, 7}]];
DF = Table[Cart . lam, {lam, Join[lamP, {lamC}]}];
chk["the seven Dynkin vectors D_F = C lambda_F solve the Q = 0 eikonal system exactly (v(J_F) = kappa_F (1, D_F) solves the Q = 0 QDE)", AllTrue[DF, allZero[eik[#]] &]];
ctrl["lambda_p1 + 2 alpha_1 in place of lambda_p1: the eikonal system fails", ! allZero[eik[Cart . (lamP[[2]] + {2, 0, 0, 0, 0, 0, 0})]]];
jordan[Dv_] := Flatten[Table[Sum[c0S[[a, b, c]] Cart[[3, c]], {c, 7}] - Cart[[3, a]] Dv[[b]] - Cart[[3, b]] Dv[[a]], {a, 7}, {b, 7}]];
chk["Jordan identity sum_c c^c_ab(0) C_3c = C_3a D_C,b + C_3b D_C,a (J_omega = -x_3 kappa_C^h solves the Q = 0 QDE)", allZero[jordan[DF[[7]]]]];
ctrl["the Jordan identity with D_p1 in place of D_C fails", ! allZero[jordan[DF[[2]]]]];
W0 = Transpose[Join[Table[Prepend[DF[[F]], 1], {F, 7}], {Prepend[-Cart[[3]], 0]}]];
detW0 = Det[W0]; Print["  det W0 = ", detW0];
chk["det W0 = +-1536 != 0 (columns (1, D_F) for the 6 points and C, and (0, -C_3.) for omega_C): the eight v(J_e) are independent at every X", Abs[detW0] == 1536];

(* ================================================================ S5 ================================================================ *)
section["S5  the resonance set P_J"];
comps = Join[lamP, {lamC}]; compNames = {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7", "C"};
pjAnalysis[cmp_] := Module[{op = Select[Tuples[Range[7], 2], #[[1]] != #[[2]] &], uu, nn, np, mx},
   uu[pr_] := (cmp[[pr[[1]]]] - cmp[[pr[[2]]]])/2;
   nn = Select[op, AllTrue[uu[#], NonNegative] && ! allZero[uu[#]] &];
   np = Select[op, AllTrue[uu[#], NonPositive] && ! allZero[uu[#]] &];
   mx = Complement[op, nn, np];
   <|"op" -> op, "nonneg" -> nn, "nonpos" -> np, "mixed" -> mx, "integral" -> AllTrue[Flatten[uu /@ op], IntegerQ],
     "gcds" -> (GCD @@ uu[#] & /@ nn), "u" -> (uu /@ nn)|>];
(* P_J by its definition: h != 0 with h (lambda_F - lambda_F')/2 in N^7 \ 0 for some ordered pair; all 42 ordered pairs are tested *)
pjWindow[cmp_] := Module[{cand = Select[Range[-36, 36]/6, # != 0 &], op = Select[Tuples[Range[7], 2], #[[1]] != #[[2]] &]},
   Select[cand, Function[hv, AnyTrue[op, Function[pr, Module[{uv = hv (cmp[[pr[[1]]]] - cmp[[pr[[2]]]])/2},
       AllTrue[uv, IntegerQ[#] && # >= 0 &] && ! allZero[uv]]]]]]];
pja = pjAnalysis[comps];
Print["  ordered pairs (F, F') with u = (lambda_F - lambda_F')/2 in N^7 \\ 0:"];
Do[Print["    ", compNames[[pja["nonneg"][[i0, 1]]]], " over ", compNames[[pja["nonneg"][[i0, 2]]]], ":  u = ", pja["u"][[i0]], "  gcd ", pja["gcds"][[i0]]], {i0, Length[pja["nonneg"]]}];
chk["42 ordered pairs: 10 with u in N^7 \\ 0, their 10 reverses with u in -N^7, 22 with coordinates of both signs; u integral for all 42",
  Length[pja["op"]] == 42 && Length[pja["nonneg"]] == 10 && Length[pja["nonpos"]] == 10 && Length[pja["mixed"]] == 22 &&
   Sort[Reverse /@ pja["nonneg"]] == Sort[pja["nonpos"]] && pja["integral"]];
chk["the ten u are alpha_2, 2a1+a2, a4, a4+2a5, a4+2a5+3a6, a7 (C to the points), 2a1 (p1 over E2&E1), 2a5 (E5&E6 over E4&E5), 2a5+3a6 (p6 over E4&E5), 3a6 (p6 over E5&E6)",
  Sort[pja["u"]] == Sort[{{0, 1, 0, 0, 0, 0, 0}, {2, 1, 0, 0, 0, 0, 0}, {0, 0, 0, 1, 0, 0, 0}, {0, 0, 0, 1, 2, 0, 0}, {0, 0, 0, 1, 2, 3, 0}, {0, 0, 0, 0, 0, 0, 1},
     {2, 0, 0, 0, 0, 0, 0}, {0, 0, 0, 0, 2, 0, 0}, {0, 0, 0, 0, 2, 3, 0}, {0, 0, 0, 0, 0, 3, 0}}]];
(* h u in N^7 \ 0 with u = g u', u' primitive  <=>  h in (1/g) Z_{>0}; reversed pair: (1/g) Z_{<0}; mixed signs: never.
   So P_J is contained in (1/6) Z, and the window [-6, 6] of (1/6) Z decides it. *)
pjW = pjWindow[comps];
target = Select[Range[-36, 36]/6, # != 0 && (IntegerQ[2 #] || IntegerQ[3 #]) &];
chk["P_J n [-6, 6] = ((Z/2 u Z/3) \\ {0}) n [-6, 6] (and P_J is contained in (1/6) Z by the gcd argument, so P_J = (Z/2 u Z/3) \\ {0})", pjW == target];
chk["P_J n {Re h < 0} n [-2, 0) = {-2, -5/3, -3/2, -4/3, -1, -2/3, -1/2, -1/3}; min |h| over P_J is 1/3", Select[pjW, -2 <= # < 0 &] == {-2, -5/3, -3/2, -4/3, -1, -2/3, -1/2, -1/3} &&
   Min[Abs[pjW]] == 1/3];
Module[{cBad = comps},
  cBad[[5]] = cBad[[5]] + {0, 0, 0, 0, 0, 2, 0};
  ctrl["lambda_p6 + 2 alpha_6 in place of lambda_p6: the resonance set changes", pjWindow[cBad] =!= target]];

(* ================================================================ S6 ================================================================ *)
section["S6  R(q), det R, and the identity R(q) M(h) = A^{-1}_pred(h)"];
Rq = rrD["R"] /. qQ -> q;
Print["  R(q) (rows = rays {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2}; columns = labels 1, 1', 2, 2', 2'', 3, 3', 4):"];
Do[Print["    ", Rq[[i0]]], {i0, 8}];
chk["rows of A^{-1}_pred are the rays {4,0},{4,3},{6,0},{6,6},{6,9},{4,4},{4,1},{4,2} (the rows of R)", ("rays" /. k2) == {{4, 0}, {4, 3}, {6, 0}, {6, 6}, {6, 9}, {4, 4}, {4, 1}, {4, 2}}];
chk["the labels of lr7/b are R's column order 1, 1', 2, 2', 2'', 3, 3', 4 (= irrNames); its columns are E2&E1, p1, E4&E5, E5&E6, p6, p7, c+, c-, W, R",
  bk["labels"] == irrNames == {"1", "1'", "2", "2'", "2''", "3", "3'", "4"} && bk["columns"] == {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7", "c+", "c-", "W", "R"}];
detR = Factor[Det[Rq]];
chk["det R(q) = 16 q^22 (nonzero for every h)", Expand[detR - 16 q^22] === 0];
Rinv = Together[Inverse[Rq]];
chk["R(q)^{-1} has Laurent-polynomial entries with rational coefficients (denominators 2^k q^m): R and R^{-1} are entire in h",
  AllTrue[Flatten[Rinv], Function[e0, Module[{dn = Denominator[Together[e0]]}, PolynomialQ[Numerator[Together[e0]], q] && MatchQ[Factor[dn], (_Integer | (q^_.) | (_Integer q^_.))]]]]];
rowsB = bk["rows"];
chk["lr7/b table C7: W_b = -(c+_b + c-_b) and R_b = 2 i c-_b for all eight labels", allZero[Expand[rowsB[[All, 9]] + rowsB[[All, 7]] + rowsB[[All, 8]]]] &&
   allZero[Expand[rowsB[[All, 10]] - 2 I rowsB[[All, 8]]]]];
Cpts = rowsB[[All, 1 ;; 6]]; Wb = rowsB[[All, 9]]; Rb = rowsB[[All, 10]];
{LP, LW, LR, AinvC, wtsK} = {"LP", "LW", "LR", "AinvClosed", "wts"} /. k2;
Gp = Table[Gamma[-wtsK[[p0, 1]] hh/2] Gamma[-wtsK[[p0, 2]] hh/2]/Gamma[-hh], {p0, 6}];
chk["the Gamma factors: G1 = G(h)G(-2h)/G(-h) at E2&E1, E4&E5, p7; G2 = G(2h)G(-3h)/G(-h) at p1, E5&E6; G3 = G(3h)G(-4h)/G(-h) at p6",
  Gp == {Gamma[hh] Gamma[-2 hh], Gamma[2 hh] Gamma[-3 hh], Gamma[hh] Gamma[-2 hh], Gamma[2 hh] Gamma[-3 hh], Gamma[3 hh] Gamma[-4 hh], Gamma[hh] Gamma[-2 hh]}/Gamma[-hh]];
AinvBuilt = Table[Join[Table[LP[[p0, k0]] Gp[[p0]]/zz, {p0, 6}], {(2 LW[[k0]] HarmonicNumber[-1 - hh] + Pi LR[[k0]])/zz, LW[[k0]]}], {k0, 8}];
chk["A^{-1}_pred (AinvClosed of e7lg-k2.m) has the stated column form: LP[[p,k]] G_p/z, (2 LW_k H_{-1-h} + pi LR_k)/z, LW_k", allZero[Expand[AinvC - AinvBuilt]]];
Mclosed[cp_, wv_, rv_] := Table[Join[Table[cp[[b0, p0]] Gp[[p0]]/zz, {p0, 6}], {(2 wv[[b0]] HarmonicNumber[-1 - hh] + Pi rv[[b0]])/zz, wv[[b0]]}], {b0, 8}];
Mh = Mclosed[Cpts, Wb, Rb];
lauRes[Rm_, cp_, wv_, rv_] := Join[Flatten[Table[Expand[Sum[Rm[[k0, b0]] cp[[b0, p0]], {b0, 8}] - LP[[p0, k0]]], {p0, 6}, {k0, 8}]],
   Table[Expand[Sum[Rm[[k0, b0]] wv[[b0]], {b0, 8}] - LW[[k0]]], {k0, 8}], Table[Expand[Sum[Rm[[k0, b0]] rv[[b0]], {b0, 8}] - LR[[k0]]], {k0, 8}]];
lr0 = lauRes[Rq, Cpts, Wb, Rb];
chk["the 64 Laurent identities sum_b R_kb C_bp = LP_pk (48), sum_b R_kb W_b = LW_k (8), sum_b R_kb R_b = LR_k (8) hold in Z[i][q, 1/q]", Length[lr0] == 64 && allZero[lr0]];
merRes = Expand[Rq . Mh - AinvC];
chk["R(q) M(h) - A^{-1}_pred(h) = 0 in all 64 entries as expressions in q, z, Gamma(c h), H_{-1-h} (hence as meromorphic functions of h, q = e^{i pi h}, z = 2/h)",
  Dimensions[merRes] == {8, 8} && allZero[merRes]];
Module[{perm = {1, 2, 4, 3, 5, 6, 7, 8}},
  ctrl["the rows of T_2 and T_2' exchanged in M: some of the 64 identities fail", ! allZero[lauRes[Rq, Cpts[[perm]], Wb[[perm]], Rb[[perm]]]]]];
Module[{cB = Cpts}, cB[[2, 5]] = q^10;
  ctrl["C_{1', p6} = q^10 in place of q^12: some identity fails", ! allZero[lauRes[Rq, cB, Wb, Rb]]]];
Module[{RB = Rq}, RB[[2, 3]] = q^4;
  ctrl["R_{{4,3}, 2} = q^4 in place of q^2: some identity fails", ! allZero[lauRes[RB, Cpts, Wb, Rb]]]];
Print["  consequence (logic): A^{-1} = R N and A^{-1}_pred = R M with R invertible for every h, so A^{-1} = A^{-1}_pred  <=>  N = M."];

(* ================================================================ S7 ================================================================ *)
section["S7  the poles of M(h) and A^{-1}_pred(h) in Re h < 0"];
gArgs = Union[Cases[{AinvC, Mh}, Gamma[a_] :> a, Infinity]];
hArgs = Union[Cases[{AinvC, Mh}, HarmonicNumber[a_] :> a, Infinity]];
(* run 1 (logs/d12-a-1.log) listed the head Complex here: Cases also matched the numeric constant 2 I = Complex[0, 2] of R_b and LR_k.
   Numeric constants are now excluded by NumericQ (they are not functions of h); every non-numeric compound subexpression is inspected. *)
otherHeads = Complement[Union[Cases[{AinvC, Mh} /. {Gamma[_] -> 1, HarmonicNumber[_] -> 1}, ex_ /; ! AtomQ[ex] && ! NumericQ[ex] :> Head[ex], {0, Infinity}]],
   {Plus, Times, Power, List}];
Print["  Gamma arguments ", gArgs, ";  harmonic-number arguments ", hArgs, ";  other heads ", otherHeads];
chk["the only special functions are Gamma(c h), c in {-4,-3,-2,-1,1,2,3}, and H_{-1-h}; no other function of h occurs (q, z, pi are entire or constant)",
  Sort[gArgs] == Sort[{-4 hh, -3 hh, -2 hh, -hh, hh, 2 hh, 3 hh}] && hArgs == {-1 - hh} && otherHeads === {}];
Module[{gg, sub, ent, okPos},
  sub = {Gamma[cc_. hh] :> gg[cc]};
  ent = Flatten[{AinvC, Mh}] /. sub;
  okPos = AllTrue[ent, Function[e0, Exponent[e0, gg[-1], Min] >= -1 && Exponent[e0, gg[-1]] <= 0 &&
       AllTrue[{gg[1], gg[2], gg[3], gg[-2], gg[-3], gg[-4]}, Exponent[e0, #, Min] >= 0 &]]];
  chk["Gamma(-h) occurs only in denominators and the other Gamma factors only in numerators", okPos]];
Print["  Hence, in Re h < 0: Gamma(c h), c = 1, 2, 3, has its poles at (1/c) Z_{<0}; Gamma(-c h), c = 2, 3, 4, has none (poles at (1/c) Z_{>=0});"];
Print["  1/Gamma(-h) is entire; H_{-1-h} = psi(-h) + gamma has its poles at h in Z_{>=0}; 1/z = h/2 and q = e^{i pi h} are entire."];
polesLeft = Union[Flatten[Table[Range[-6 c0, -1]/c0, {c0, {1, 2, 3}}]]];
chk["the possible poles of M and A^{-1}_pred in Re h < 0, (Z u Z/2 u Z/3)_{<0}, lie in P_J (window [-6, 0), against the P_J computed in S5)",
  SubsetQ[pjW, polesLeft] && Length[polesLeft] == Length[Select[pjW, # < 0 &]]];
Print["  So M and A^{-1}_pred are holomorphic on Omega = {Re h < 0} \\ P_J."];

(* ================================================================ S8 ================================================================ *)
section["S8  the 56 weights; the tail coefficients"];
{orbsR, orbsD} = {"orbits", "dynkin"} /. orf;
A56 = orbsR[[6]]; D56 = orbsD[[6]];
chk["the orbit of omega_6 has 56 weights, Dynkin labels integral (weights), = Cart . (root coordinates), and spans the weight space (rank 7)",
  Length[A56] == 56 && AllTrue[Flatten[D56], IntegerQ] && D56 == (Cart . # & /@ A56) && MatrixRank[A56] == 7];
chk["the 56 is self-dual: W(omega_6) = -W(omega_6)", Sort[A56] == Sort[-A56]];
fr = bk["finalRoots"];
chk["final roots of the eight canonical strings (lr7/b): alpha_3-coefficient = dim(b), so A_0(b) = dim(b)/12 = (1,1,2,2,2,3,3,4)/12 > 0",
  Table[fr[lb][[3]], {lb, irrNames}] == dims == {1, 1, 2, 2, 2, 3, 3, 4} && AllTrue[Values[fr], MemberQ[posRoots, #] &]];
Print["  (the tail coefficient lies in (1/n) Z, n the ramification order at the far end; A_0(1) = 1/12 gives 12 | n)"];

(* ================================================================ S9 ================================================================ *)
section["S9  the integration by parts of D1 (symbolic, generic f(ell, tau_1..tau_7), z h = 2)"];
tvs = Table[ToExpression["tv" <> ToString[i0]], {i0, 7}];
ibp[cA_, cB_, zv_, hv_] := Module[{f0, Eg, Bd, lhs, gI = 1, kI = 2},
   f0 = ff[ell, Sequence @@ tvs];
   Eg = D[f0, tvs[[gI]], tvs[[kI]]] - cA C0s D[f0, {ell, 2}] + cB Sum[Cms[m0] D[f0, tvs[[m0]], ell], {m0, 7}];
   Bd = zv (cA C0s (Exp[hv ell] D[f0, {ell, 2}] - hv Exp[hv ell] D[f0, ell]) - cB Sum[Cms[m0] Exp[hv ell] D[f0, ell, tvs[[m0]]], {m0, 7}]);
   lhs = zv Exp[hv ell] D[D[f0, tvs[[gI]], tvs[[kI]]], ell] - (C0s Exp[hv ell] D[f0, ell]/zv + Sum[Cms[m0] Exp[hv ell] D[D[f0, tvs[[m0]]], ell], {m0, 7}]);
   Simplify[lhs - zv Exp[hv ell] D[Eg, ell] - D[Bd, ell]]];
chk["z e^{h l} d_l(d_g d_k f) = C^0 e^{h l} d_l f/z + sum_m C^m e^{h l} d_l(d_m f) + z e^{h l} d_l E_gk(f) + d_l B_gk, with E_gk = d_g d_k - (1/4) C^0 d_l^2 + (1/2) sum_m C^m d_m d_l and z = 2/h",
  ibp[1/4, 1/2, 2/hs, hs] === 0];
ctrl["with 1/2 in place of 1/4 in E_gk (and in B): the identity fails (the C^0 coefficient becomes 2/z)", ibp[1/2, 1/2, 2/hs, hs] =!= 0];
ctrl["with z h = 1 in place of 2: the identity fails", ibp[1/4, 1/2, 1/hs, hs] =!= 0];
Print["  So, if E_gk(f) = 0 along Gamma and the boundary terms B_gk vanish at both ends, z d_g d_k I = C^0_gk I/z + sum_m C^m_gk d_m I (eq:QDEtau)."];

(* ================================================================ output ================================================================ *)
section["output data/d12-a.m"];
Module[{out},
  out = <|"note" -> "d12-a.wls (agent d12, workflow 4, 7 Oct 2026): exact data checked in d12-a.wls; see d12/REPORT.txt",
    "inputs" -> inHashes, "columnOrder" -> colNames, "rowOrderLabels" -> irrNames, "rayOrder" -> ("rays" /. k2),
    "levels" -> levels, "phasesOverPi" -> phasesOverPi, "x3Path" -> (tt - I Pi/6),
    "leadingTermsPath" -> Join[Table[(2/hh) Exp[hh (levels[[c0]] tt + I Pi phasesOverPi[[c0]])], {c0, 7}], {-(tt - I Pi/6) Exp[hh (102 tt + I Pi (-67/12))]}],
    "R" -> Rq, "detR" -> detR, "Rinv" -> Rinv, "Mlaurent" -> <|"Cpoints" -> Cpts, "W" -> Wb, "R" -> Rb|>, "M" -> Mh, "AinvPred" -> AinvC,
    "GammaFactors" -> Gp, "PJwindow" -> pjW, "PJ" -> "(Z/2 u Z/3) \\ {0}", "resonancePairs" -> Transpose[{Map[compNames[[#]] &, pja["nonneg"], {2}], pja["u"], pja["gcds"]}],
    "detW0" -> detW0, "tailCoefficients" -> AssociationThread[irrNames, dims/12],
    "tube" -> "W = {X(t) + Y : t >= 0, |<beta, Y>| < 2 pi/48 for all 63 positive roots beta}; |Q_k| <= e^{-t + 2 pi/48} on its slice through X(t)",
    "checks" -> {nPass, nFail, nCtrlSeen, nCtrl}|>;
  Global`pkgPut[out, FileNameJoin[{myDir, "data", "d12-a.m"}]];
  Print["  written ", FileNameJoin[{myDir, "data", "d12-a.m"}], "  sha256 ", sha[FileNameJoin[{myDir, "data", "d12-a.m"}]]]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
