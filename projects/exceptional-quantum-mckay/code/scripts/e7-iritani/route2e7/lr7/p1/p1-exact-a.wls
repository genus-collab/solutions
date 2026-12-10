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
(* p1-exact-a.wls -- prerequisite P1 of the E7 Iritani programme: Part B's eight ray periods are twisted periods.
   EXACT CHECKS, PART A (cheap): the E7-specific inputs of the E6 chain lem:E6shift -> lem:E6sheet -> lem:E6exact -> lem:E6Irays(c).
   S1  lem:E7shift: P(mu, Lambda; y) = P(mu, 0; y_3 -> y_3 - Lambda) exactly (control: + Lambda); the mu^0 and mu^56 coefficients of P are 1,
       independent of y and Lambda (so the total space of the family is finite over the (tau, Lambda) space; used in the identity-theorem step).
   S2  walls: m_beta = <beta, marks> in [1, 47] for the 63 positive roots (no wall at tau = 0, hence none on a small ball U_r), and
       <beta, d> >= 1 for d = (1,1,1,2,3,4,5) (the path X(t) = xi + t d meets no wall; |Q_beta(X(t))| = e^{-t <beta, d>}).
   S3  the marked node: ht(omega_j) (row sums of the inverse Cartan matrix, project labelling) is maximal exactly at the trivalent node 3,
       so d/du_3 (characters) = d/dYhat_3 (orbit sums) = the unit field of the Dubrovin-Zhang structure; the flat coordinates T of
       EnDuality.nb (copied from scripts/e7/verify-E7-group.wls) contain W_3 only in T_3, linearly with coefficient 1.
   S5  the normalisation constant c of lem:E6shift for E7: (i) the class-sum structure constants of 2O and the central characters w^(alpha);
       (ii) the resolution constants in x-coordinates at xi, c^0_ij = -48 C_ij and c^k_ij = sum_beta <a_i,b><a_j,b> b_k Theta(q^beta),
       solve the x-eikonal system exactly with the eight vectors M^T w^(alpha) (control: Theta -> -Theta), and M^T eta M = -C;
       (iii) at the clean point mu_0 = e^{5 pi i/12} of C_12 (Lambda_0 = -2) the insertions iota_c = -(d_tau_c P)/(d_Lambda P) give
       [-1]-entry -c/2 and [4]-entry 0 for the read-off (c/Lambda_0) iota; the w^(alpha) with [4]-entry 0 all have [-1]-entry -1; so c = 2,
       and then the read-off is w^(2) in all seven sectors; on the line u = s w^(2) the eikonal system forces s = 1 (controls c = -2, 1, 4).
   S6  the calculus of lem:E6exact, curve-independent: for a generic function theta(t_1, t_2, t_3, Lambda) (a branch log mu = theta),
       D Psi_gk - 2 d_g d_k log Lambda = (2/(Lambda varpi)) E_gk(theta), and the exact form [z d_g d_k - C^0/z - sum C^m d_m] Lambda^h =
       D(Lambda^h Psi_gk) (h = 2/z) is equivalent to D Psi_gk = 2 d_g d_k log Lambda.  Controls: 1/4 -> 1/2 in E; 4 l l -> 2 l l in R.
   Reads (read only): [PROJECT]/scripts/data/e7/e7-group-data.m, e7-orbits.m, scripts/data/e7lg/curveE7-raw.m.
   PASS/FAIL per check, controls must be detected, exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
PJ = Global`pkgVProj;
Print["p1-exact-a.wls   ", DateString[]];
gd = Global`pkgGet[PJ <> "/scripts/data/e7/e7-group-data.m"];
of = Global`pkgGet[PJ <> "/scripts/data/e7/e7-orbits.m"];
raw = Global`pkgGet[PJ <> "/scripts/data/e7lg/curveE7-raw.m"];
{chiW, clSize, nG, clNames, irrNames, dims, Cart, marks, posRoots, mBetaG, Mm, Minv, etaJK, wchW} =
  {"chi", "clSize", "nG", "classNames", "irrNames", "dims", "Cart", "marks", "posRoots", "mBeta", "Mmat", "Minv", "etaJK", "wch"} /. gd;
PhiW = w^16 - w^8 + 1;                                   (* 48th cyclotomic polynomial; w = zeta_48 = e^{2 pi i/48} *)
redW[e_] := PolynomialRemainder[Together[Expand[e]] /. {}, PhiW, w];
redW[e_List] := redW /@ e;
invW[p_] := Module[{gg = PolynomialExtendedGCD[redW[p], PhiW, w]}, If[FreeQ[gg[[1]], w] && gg[[1]] =!= 0, redW[gg[[2, 1]]/gg[[1]]], $Failed]];
zeroW[e_] := redW[e] === 0;
wPow[n_] := w^Mod[n, 48];

(* ============================== S1 ============================== *)
section["S1  lem:E7shift and the extreme mu-coefficients of the curve"];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}];
chk["P has degree 3 in Lambda and 56 in mu", Exponent[PL, Lam] == 3 && Exponent[PL, mu] == 56];
chk["lem:E7shift: P(mu, Lambda; y) = P(mu, 0; y_3 -> y_3 - Lambda) exactly", Expand[PL - ((PL /. Lam -> 0) /. u[3] -> u[3] - Lam)] === 0];
ctrl["the opposite shift y_3 -> y_3 + Lambda does not reproduce P", Expand[PL - ((PL /. Lam -> 0) /. u[3] -> u[3] + Lam)] =!= 0];
ctrl["the shift through y_2 (y_2 -> y_2 - Lambda) does not reproduce P", Expand[PL - ((PL /. Lam -> 0) /. u[2] -> u[2] - Lam)] =!= 0];
chk["the mu^0 and mu^56 coefficients of P are both 1, independent of y and Lambda (P is monic of degree 56 in mu with constant term 1)",
  Coefficient[PL, mu, 0] === 1 && Coefficient[PL, mu, 56] === 1];
ctrl["(non-vacuity) the mu^28 coefficient of P depends on y and on Lambda", ! FreeQ[Coefficient[PL, mu, 28], u[3]] && ! FreeQ[Coefficient[PL, mu, 28], Lam]];
y0 = {-2, 3, -3, 0, 1, 0, 0};
P0 = Expand[PL /. Thread[uS -> y0]];
p3 = -mu^22 (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4;
LamJ[j_] := mu^j + mu^-j;
chk["at y0 = u(xi) = (-2,3,-3,0,1,0,0): P = p_3 (Lambda - Lambda_4)(Lambda - Lambda_6)(Lambda - Lambda_12), p_3 = -mu^22 (mu-1)^2 (mu+1)^2 (mu^2+1)^4",
  Expand[Together[P0 - p3 Product[Lam - LamJ[j], {j, {4, 6, 12}}]]] === 0];

(* ============================== S2 ============================== *)
section["S2  walls at the orbifold point and along the path"];
mB = posRoots . marks;
dd = {1, 1, 1, 2, 3, 4, 5};
chk["63 positive roots; m_beta = <beta, marks> agrees with the group data and 1 <= m_beta <= 47 (Q_beta(xi) = e^{2 pi i m_beta/48} != 1)",
  Length[posRoots] == 63 && mB === mBetaG && Min[mB] >= 1 && Max[mB] <= 47];
ctrl["the same test applied to m_beta + 1 detects the value 48 (a wall) at the highest root", Max[mB + 1] == 48];
chk["<beta, d> = beta . (1,1,1,2,3,4,5) >= 1 for every positive root (so |Q_beta(X(t))| = e^{-t <beta, d>} < 1 for t > 0)", Min[posRoots . dd] >= 1];
ctrl["for the non-dominant direction d' = (1,1,1,2,3,4,-5) some positive root has <beta, d'> <= 0", Min[posRoots . {1, 1, 1, 2, 3, 4, -5}] <= 0];
chk["Im <beta, X(t)> = -2 pi m_beta/48 is constant along the path and at distance >= 2 pi/48 from 2 pi Z (a uniform tube around the whole path avoids the walls)",
  Min[Table[Min[Mod[mm, 48], 48 - Mod[mm, 48]], {mm, mB}]] >= 1];
agesG = "ages" /. gd;
chk["every twisted sector of 2O has age f1 + f2 = 1 (so the QDE at lambda = nu is the QDE at lambda = 1 with z -> z/nu, rmk:E6Ihomog)",
  AllTrue[Total /@ agesG[[2 ;; 8]], # == 1 &] && Length[agesG] == 8];

(* ============================== S3 ============================== *)
section["S3  the marked node: heights of the fundamental weights; the flat coordinates T"];
Cinv = Inverse[Cart];
ht = Total /@ Cinv;
Print["  ht(omega_j), j = 1..7 (project labelling, node 3 trivalent): ", ht];
chk["the trivalent node 3 has the unique largest height, ht(omega_3) = 48 > ht(omega_j) for j != 3",
  ht[[3]] == 48 && Max[Delete[ht, 3]] < 48 && Cart[[3, 7]] == -1 && Count[Cart[[3]], -1] == 3];
ctrl["node 2 is not of maximal height", ht[[2]] < Max[ht]];
WW = Table[Unique["WW"], {7}];
Tf = {WW[[1]] + 2, -WW[[1]]^2 + 26 WW[[1]] + 6 WW[[2]] + 12 WW[[5]] + 26,
   3 WW[[1]]^2 + 2 WW[[1]] (WW[[5]] + 8) + 3 WW[[6]]^2 + 3 WW[[6]] WW[[7]] + 2 WW[[2]] + WW[[3]] + 7 WW[[5]] + 14,
   5 WW[[6]]^3 + 24 (6 WW[[1]] - WW[[5]] + 21) WW[[6]] + 96 WW[[4]] + 288 WW[[7]], -WW[[6]]^2 + 8 WW[[1]] + 4 WW[[5]] + 12, WW[[6]], 2 WW[[6]] + WW[[7]]};
chk["the flat coordinates T of EnDuality.nb (as in verify-E7-group.wls): W_3 occurs only in T_3, linearly with coefficient 1, so d/dW_3 = d/dT_3",
  Table[D[Tf[[A]], WW[[3]]], {A, 7}] === {0, 0, 1, 0, 0, 0, 0}];
Module[{dTW = Expand[Det[Table[D[Tf[[A]], WW[[B]]], {A, 7}, {B, 7}]]]},
  Print["  det dT/dW = ", dTW];
  chk["the Jacobian determinant of T with respect to W is a nonzero constant (T is a polynomial change of coordinates)", FreeQ[dTW, Alternatives @@ WW] && dTW =!= 0]];
ctrl["W_6 occurs in several T_A (the test can distinguish)", Count[Table[D[Tf[[A]], WW[[6]]], {A, 7}], 0] < 6];

(* ============================== S5 ============================== *)
section["S5  the normalisation constant c of the shift lemma for E7"];
chiR = redW[chiW];
chk["all eight classes of 2O are self-inverse ('invClass' = 1..8), so the characters are real and the pairing is diagonal", ("invClass" /. gd) === Range[8]];
aa = Table[redW[clSize[[g]] clSize[[h]]/nG Sum[chiR[[al, g]] chiR[[al, h]] chiR[[al, m]]/chiR[[al, 1]], {al, 8}]], {g, 8}, {h, 8}, {m, 8}];
chk["the class-sum structure constants a^m_{gh} are integers, with unit component a^1_{gh} = |C_g| delta_{gh} = |G| eta_{gh}",
  AllTrue[Flatten[aa], IntegerQ] && And @@ Flatten[Table[aa[[g, h, 1]] == If[g == h, clSize[[g]], 0], {g, 8}, {h, 8}]] &&
   And @@ Flatten[Table[aa[[g, h, 1]] == nG etaJK[[g, h]], {g, 8}, {h, 8}]]];
wT = redW[wchW[[All, 2 ;; 8]]];                          (* central characters on the seven twisted sectors, in Q(zeta_48) *)
eikRes[uu_] := Flatten[Table[redW[uu[[g - 1]] uu[[h - 1]] - aa[[g, h, 1]] - Sum[aa[[g, h, m]] uu[[m - 1]], {m, 2, 8}]], {g, 2, 8}, {h, 2, 8}]];
chk["the eight central characters solve the degree-zero eikonal system of the class algebra (lem:E7S)", AllTrue[Flatten[eikRes /@ wT], # === 0 &]];
(* the resolution constants in x-coordinates at xi *)
thetaQ = Association[Table[m -> redW[(1 + w^m) invW[1 - w^m]], {m, Union[mB]}]];
chk["Theta(q^beta) = (1 + w^m)/(1 - w^m) is well defined in Q(zeta_48) for every m_beta", AllTrue[Values[thetaQ], # =!= $Failed &]];
dyn = Table[Cart . b, {b, posRoots}];                    (* <alpha_i, beta> *)
cX[sgn_] := Table[redW[Sum[dyn[[r, i]] dyn[[r, j]] posRoots[[r, kk]] sgn thetaQ[mB[[r]]], {r, 63}]], {i, 7}, {j, 7}, {kk, 7}];
cXp = cX[1]; cXm = cX[-1];
c0X = -48 Cart;
eikX[cc_, L_] := Flatten[Table[redW[L[[i]] L[[j]] - c0X[[i, j]] - Sum[cc[[i, j, kk]] L[[kk]], {kk, 7}]], {i, 7}, {j, 7}]];
MtW = Table[redW[Transpose[Mm] . wT[[al]]], {al, 8}];
chk["M^T eta M = -C on the twisted sectors (lem:E6dict(ii) for 2O), exactly in Q(zeta_48)",
  AllTrue[Flatten[redW[Transpose[Mm] . etaJK[[2 ;; 8, 2 ;; 8]] . Mm + Cart]], # === 0 &]];
chk["the eight vectors M^T w^(alpha) solve the x-eikonal system at xi with c^0 = -48 C and c^k_ij(xi) = sum_beta <a_i,b><a_j,b> b_k Theta(q^beta)",
  AllTrue[Flatten[eikX[cXp, #] & /@ MtW], # === 0 &]];
ctrl["with Theta -> -Theta (the sign of the quantum corrections flipped) no M^T w^(alpha) solves the x-eikonal system",
  AllTrue[MtW, ! AllTrue[eikX[cXm, #], # === 0 &] &]];
(* the insertions on C_12 and the read-off at the clean point mu_0 = w^10 = e^{5 pi i/12} *)
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3}, {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
(* LW = du/dtau at tau = 0 (verified exactly in p1-exact-c.wls S4 and in scripts/e7/verify-E7-group.wls S9) *)
dPtau = Table[Expand[Sum[(D[PL, u[i]] /. Thread[uS -> y0]) LW[[i, c]], {i, 7}]], {c, 7}];
dPLam = D[P0, Lam];
ins12 = Table[Together[(-dPtau[[c]]/dPLam) /. Lam -> LamJ[12]], {c, 7}];
Print["  insertions on C_12: ", Table[clNames[[c + 1]] -> Expand[ins12[[c]]], {c, 7}]];
mu0 = w^10; Lam0 = -2;
chk["mu_0 = w^10 = e^{5 pi i/12} lies on C_12 with Lambda_12(mu_0) = -2 (mu_0^12 = -1)", zeroW[mu0^12 + 1]];
iota0 = Table[Module[{nn = Numerator[Together[ins12[[c]]]], dn = Denominator[Together[ins12[[c]]]]}, redW[(nn /. mu -> mu0) invW[dn /. mu -> mu0]]], {c, 7}];
Print["  iota(mu_0) = ", iota0];
chk["at mu_0: iota_[-1] = 1 and iota_[4] = 0", iota0[[1]] === 1 && iota0[[2]] === 0];
chk["every central character has [-1]-entry +1 or -1 (so (c/Lambda_0) iota_[-1] = -c/2 forces c = +2 or -2)", Sort[Union[wT[[All, 1]]]] === {-1, 1}];
chk["the central characters with [4]-entry 0 are exactly w^(2), w^(2'), w^(4), all with [-1]-entry -1 (so -c/2 = -1, c = 2)",
  irrNames[[Flatten[Position[wT[[All, 2]], 0]]]] === {"2", "2'", "4"} && Union[Select[wT, #[[2]] === 0 &][[All, 1]]] === {-1}];
readOff[c_] := redW[c iota0/Lam0];
chk["with c = 2 the read-off (2/Lambda_0) iota(mu_0) is w^(2) in all seven twisted sectors", readOff[2] === wT[[3]]];
chk["with c = 2 the read-off solves the degree-zero eikonal system", AllTrue[eikRes[readOff[2]], # === 0 &]];
ctrl["with c = -2 the read-off does not solve the eikonal system", ! AllTrue[eikRes[readOff[-2]], # === 0 &]];
ctrl["with c = 1 the read-off does not solve the eikonal system", ! AllTrue[eikRes[readOff[1]], # === 0 &]];
ctrl["with c = 4 the read-off does not solve the eikonal system", ! AllTrue[eikRes[readOff[4]], # === 0 &]];
Module[{eqA, eqB, sv},
  eqA = Expand[(s wT[[3, 1]])^2 - aa[[2, 2, 1]] - Sum[aa[[2, 2, m]] s wT[[3, m - 1]], {m, 2, 8}]];
  eqB = Expand[(s wT[[3, 1]]) (s wT[[3, 3]]) - aa[[2, 4, 1]] - Sum[aa[[2, 4, m]] s wT[[3, m - 1]], {m, 2, 8}]];
  sv = Solve[{eqA == 0, eqB == 0}, s];
  Print["  on the line u = s w^(2): the ([-1],[-1]) equation ", eqA, " = 0 and the ([-1],[3]) equation ", eqB, " = 0; solutions ", sv];
  chk["on the line u = s w^(2) the ([-1],[-1]) and ([-1],[3]) equations have the single common solution s = 1", sv === {{s -> 1}}]];
Module[{iotaI, okAll},
  iotaI = Table[Module[{nn = Numerator[Together[ins12[[c]]]], dn = Denominator[Together[ins12[[c]]]]}, redW[(nn /. mu -> w^12) invW[dn /. mu -> w^12]]], {c, 7}];
  okAll = Table[AllTrue[eikRes[redW[cc iotaI/2]], # === 0 &], {cc, {2, -2, 1, 4}}];
  ctrl["at the collision point mu = i of C_12 (Lambda = 2) the read-off (c/2) iota is no central character for c in {2, -2, 1, 4} (a clean point is needed)",
    ! Or @@ okAll]];

(* ============================== S6 ============================== *)
section["S6  the calculus of lem:E6exact (curve-independent, generic branch)"];
Clear[th, C0s, Cms];
tv = {t1, t2, t3};
thf = th[t1, t2, t3, L];
vv[g_] := D[thf, tv[[g]]];
varpi = D[thf, L];
fixmu[g_][f_] := D[f, tv[[g]]] - (vv[g]/varpi) D[f, L];          (* d_g at fixed mu on functions of (t, Lambda), mu = e^theta *)
Dmu[f_] := D[f, L]/varpi;                                        (* D = mu d/dmu at fixed t *)
lg[g_] := -vv[g]/(L varpi);                                      (* l_g = d_g log Lambda at fixed mu *)
dlog = 1/(L varpi);                                              (* D log Lambda *)
C0s[g_, k_] := C0s[Min[g, k], Max[g, k]] /; g > k;
Cms[m_, g_, k_] := Cms[m, Min[g, k], Max[g, k]] /; g > k;
Rg[g_, k_, a4_] := a4 lg[g] lg[k] - C0s[g, k] - 2 Sum[Cms[m, g, k] lg[m], {m, 3}];
Psi[g_, k_, a4_] := Rg[g, k, a4]/(2 dlog);
Eg[g_, k_, q4_] := D[thf, tv[[g]], tv[[k]]] - q4 L C0s[g, k] D[L D[thf, L], L] + (L/2) Sum[Cms[m, g, k] D[thf, tv[[m]], L], {m, 3}];
red6[g_, k_, a4_, q4_] := Simplify[Together[Dmu[Psi[g, k, a4]] - 2 fixmu[g][lg[k]] - (2/(L varpi)) Eg[g, k, q4]]];
pairs3 = {{1, 1}, {1, 2}, {1, 3}, {2, 2}, {2, 3}, {3, 3}};
chk["D Psi_gk - 2 d_g d_k log Lambda = (2/(Lambda varpi)) E_gk(theta) for all pairs (g, k), identically in the jets of a generic theta",
  AllTrue[pairs3, red6[#[[1]], #[[2]], 4, 1/4] === 0 &]];
ctrl["with 1/4 replaced by 1/2 in E_gk the identity fails", ! AllTrue[pairs3, red6[#[[1]], #[[2]], 4, 1/2] === 0 &]];
ctrl["with 4 l_g l_k replaced by 2 l_g l_k in R_gk the identity fails", ! AllTrue[pairs3, red6[#[[1]], #[[2]], 2, 1/4] === 0 &]];
(* the exact form: [z d_g d_k - C^0/z - sum C^m d_m] Lambda^h - D(Lambda^h Psi) = Lambda^h (2 d_g l_k - D Psi) when h = 2/z *)
exactForm[g_, k_, zz_, hh_] := Module[{lamh = L^hh, op, rhs},
   op = zz fixmu[g][fixmu[k][lamh]] - C0s[g, k] lamh/zz - Sum[Cms[m, g, k] fixmu[m][lamh], {m, 3}];
   rhs = Dmu[lamh Psi[g, k, 4]];
   Simplify[Together[(op - rhs)/lamh - (2 fixmu[g][lg[k]] - Dmu[Psi[g, k, 4]])]]];
chk["with h = 2/z: [z d_g d_k - C^0/z - sum_m C^m d_m] Lambda^h - D(Lambda^h Psi_gk) = Lambda^h (2 d_g d_k log Lambda - D Psi_gk) for all pairs",
  AllTrue[pairs3, exactForm[#[[1]], #[[2]], zz, 2/zz] === 0 &]];
ctrl["with h = 1/z in place of 2/z the reduction fails", ! AllTrue[pairs3, exactForm[#[[1]], #[[2]], zz, 1/zz] === 0 &]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
