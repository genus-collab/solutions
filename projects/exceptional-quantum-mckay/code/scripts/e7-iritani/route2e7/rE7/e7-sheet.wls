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
Global`pkgDepth = 2;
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
(* [pkg] line 1 of the archived source, the work/ location block (fatal variant), was removed by the packer: Global`TCWork and Global`TCProj are set by the package header above *)
(* [pkg] line 2 of the archived source (the location block) was removed by the packer *)
(* e7-sheet.wls -- exact R_E7, STEP 2a: the E7 Part-B sheet lemma (E6 write-up lem:E6Irays (a), (b)) for Part B's eight chosen rays,
   with every inequality certified (exact integer / rational arithmetic; ball arithmetic of the pinned vt-arith.wl with outward rounding).

   SETTING.  P(mu, Lambda; y) = sum_{n=0}^{3} p_n(mu; y) Lambda^n, the E7 curve of Part B (scripts/data/e7lg/curveE7-raw.m, lambda = -Lambda, u_0 = 1),
   y in C^7 the values of the fundamental characters; y0 := u(xi) = (-2, 3, -3, 0, 1, 0, 0).  Lambda_j(mu) := mu^j + mu^-j (j = 4, 6, 12).
   Ray {k, m} (k in {4, 6}): mu = mu_* e^u, mu_* = e^{i pi m/k}; Lambda_B := Lambda_k = (-1)^m 2 cosh(k u); Part B's path P_u in the u-plane:
   (-inf, -r_k] + the upper half-circle |u| = r_k + [r_k, inf), r_k = 6/(5k); the TUBE N := {u : dist(u, P_u) < eps} (eps per ray, below).
   |y - y0| := max_i |y_i - y0_i|.

   EXACT FACTS.  (E1) p_3 = -mu^22 (mu-1)^2 (mu+1)^2 (mu^2+1)^4 does not depend on y, and P(mu, Lambda; y0) = p_3 prod_j (Lambda - Lambda_j).
   (E2) P(mu, Lambda; y) = mu^56 P(1/mu, Lambda; y) (palindromic).  (E3) the y-dependent coefficients of p_2, p_1, p_0 sit at the mu-powers
   J_2 in [13, 43], J_1 in [6, 50], J_0 in [1, 55].  (E4) for |y - y0| <= 1: |p_n(mu; y) - p_n(mu; y0)| <= |y - y0| E_n(|mu|),
   E_n(R) := sum_{i in J_n} K_{n,i} R^i, K_{n,i} := sum of |Taylor coefficients| of the coefficient polynomial at y0 (exact integers), K_{n,i} = K_{n,56-i}.
   (E5) the special points: zeros of p_3 (mu = 0, +-1, +-i), coincidences Lambda_k = Lambda_j (mu^{k-j} = 1 or mu^{k+j} = 1), Lambda_k = +-2
   (mu^{2k} = 1), Lambda_k = 0 (mu^{2k} = -1) all lie on |mu| = 1 at angles in pi Q; eps := a rational below a quarter of their least distance
   to P_u, below r_k/4 and below 1/(10k) (so 2 cos(k(r_k + eps)) >= 2 cos(1.3) > 1/2 at the top of the tube).

   ROUCHE (per point u of N).  Let A := |p_3|, B_j := |Lambda_k - Lambda_j| (j != k), L := |Lambda_k|, F := (36/25) E_2 L^2 + (6/5) E_1 L + E_0,
   rho0 := min(L/5, B_j/3, B_j'/3).  On |Lambda - Lambda_B| = rho <= rho0: |P(.; y0)| >= (4/9) A B_j B_j' rho and |P(.; y) - P(.; y0)| <= |y - y0| F.
   So if |y - y0| < r(u) := (4/9) A B_j B_j' rho0 / F, P(., mu; y) has exactly one zero Lambda(u; y) in |Lambda - Lambda_B| < rho0, it is simple,
   and |Lambda - Lambda_B| <= rho1 := (9/4) |y - y0| F/(A B_j B_j').  Certified:
     middle |Re u| <= 2: a cover of N by boxes, each enclosed in a ball, lower bounds of A, B, L, upper bounds of L, |mu| (ball arithmetic);
     ends |Re u| >= 2: R := e^{|Re u|} >= 7, explicit monomial bounds (A >= alpha R^34, B_j >= beta_j R^max(k,j), L in [l_-, l_+] R^k,
     F <= Phi R^G), giving r(u) >= r_end R0^gap, gap = 34 + k + max(k,j) + max(k,j') - G >= 1 (palindromy maps Re u <= -2 to Re u >= 2).
   Also certified: Re((-1)^m Lambda) > 1/4 (the decomposition lemma uses the half-plane U := {Re((-1)^m Lambda) > 1/4}, which contains the cluster at (-1)^m 2 and the path and excludes 0 and the other cluster) and |Lambda -+ 2| > D/2 on N (D := the least |Lambda_B -+ 2| over N) for |y - y0| < r_*.

   CONCLUSION (the lemma, per ray): for |y - y0| < r_* (an explicit rational), there is a unique function Lambda(u; y), holomorphic on N x {|y - y0| < r_*},
   with P(Lambda, mu_* e^u; y) = 0 and |Lambda - Lambda_B| < rho0(u) (so |Lambda/Lambda_B - 1| < 1/5); Lambda(u; y0) = Lambda_B;
   |Lambda/Lambda_B - 1| <= C_* |y - y0| on N and <= C_end |y - y0| e^{-gap |Re u|} for |Re u| >= 2; Re((-1)^m Lambda) > 1/4; |Lambda -+ 2| > D/2.
   (Part B (b): the ray period converges absolutely for Re h < 0 and is holomorphic, as |Lambda^h| <= e^{pi |m| |h| + |h|/2} |2 cosh k u|^{Re h} on the
   real part of the path and the half-circle is compact.)
   CONTROLS: a perturbed coefficient breaks (E2); a y-dependent term moved outside J_n is caught by (E3); a tube radius beyond a coincidence point
   gives a box with B = 0 (r = 0: the covering is not vacuous); a wrong component list breaks (E1). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  " <> info]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
PJ = Global`TCProj; WK = Global`TCWork;
Print["e7-sheet.wls   ", DateString[]];
Global`pkgGet[PJ <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/vt-arith.wl"]; $VTBits = 300;
raw = Global`pkgGet[PJ <> "/scripts/data/e7lg/curveE7-raw.m"];
mu = Global`mu; Lam = Global`Lam; uS = Table[Global`u[i], {i, 7}]; dV = Table[Global`d[i], {i, 7}];
PL = Expand[(raw /. Global`u[0] -> 1) /. Global`\[Lambda] -> -Lam /. Global`\[Mu] -> mu];
y0 = {-2, 3, -3, 0, 1, 0, 0};
LamJ[j_] := mu^j + mu^-j;
p3 = -mu^22 (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4;
(* ---------------- exact facts ---------------- *)
chk["(E1) p_3 = -mu^22 (mu-1)^2 (mu+1)^2 (mu^2+1)^4, independent of y", Expand[Coefficient[PL, Lam, 3] - p3] === 0];
chk["(E1) P(mu, Lambda; y0) = p_3 prod_{j = 4, 6, 12} (Lambda - Lambda_j) exactly", Expand[Together[(PL /. Thread[uS -> y0]) - p3 Product[Lam - LamJ[j], {j, {4, 6, 12}}]]] === 0];
ctrl["(E1) with the components {4, 6, 10} in place of {4, 6, 12} the factorisation fails", Expand[Together[(PL /. Thread[uS -> y0]) - p3 Product[Lam - LamJ[j], {j, {4, 6, 10}}]]] =!= 0];
chk["(E2) P(mu, Lambda; y) = mu^56 P(1/mu, Lambda; y) identically in y (palindromic)", Expand[PL - Expand[mu^56 (PL /. mu -> 1/mu)]] === 0];
ctrl["(E2) a perturbed coefficient (+ u_1 mu^3 Lambda) breaks the palindromy", Module[{P2 = PL + uS[[1]] mu^3 Lam}, Expand[P2 - Expand[mu^56 (P2 /. mu -> 1/mu)]] =!= 0]];
coef[n_] := CoefficientList[Coefficient[PL, Lam, n], mu];
depPow[n_] := Flatten[Position[coef[n], c_ /; ! FreeQ[c, Global`u], {1}, Heads -> False]] - 1;
Jn = Association[Table[n -> depPow[n], {n, 0, 3}]];
chk["(E3) the y-dependent coefficients: p_3 none, p_2 in [13, 43], p_1 in [6, 50], p_0 in [1, 55]",
  Jn[3] === {} && Min[Jn[2]] >= 13 && Max[Jn[2]] <= 43 && Min[Jn[1]] >= 6 && Max[Jn[1]] <= 50 && Min[Jn[0]] >= 1 && Max[Jn[0]] <= 55,
  ToString[Table[{n, MinMax[Jn[n]]}, {n, 0, 2}]]];
ctrl["(E3) a y-dependent term moved to the power mu^60 of p_0 is outside J_0", Module[{c0 = CoefficientList[Coefficient[PL + uS[[1]] mu^60, Lam, 0], mu]},
   Max[Flatten[Position[c0, c_ /; ! FreeQ[c, Global`u], {1}, Heads -> False]] - 1] > 55]];
Kn = Association[Table[n -> Association[Table[i -> Module[{c = coef[n][[i + 1]], e},
        e = Expand[(c /. Thread[uS -> y0 + dV]) - (c /. Thread[uS -> y0])];
        Total[Abs[Flatten[CoefficientRules[e, dV][[All, 2]]]]]], {i, Jn[n]}]], {n, 0, 2}]];
chk["(E4) the coefficient bounds K_{n,i} are positive integers and symmetric, K_{n,i} = K_{n,56-i}",
  AllTrue[Range[0, 2], Function[n, AllTrue[Jn[n], IntegerQ[Kn[n][#]] && Kn[n][#] > 0 && MemberQ[Jn[n], 56 - #] && Kn[n][#] == Kn[n][56 - #] &]]]];
Print["  max K_{n,i}: ", Table[{n, Max[Values[Kn[n]]]}, {n, 0, 2}], tm[]];
En[n_, R_] := Total[Table[Kn[n][i] R^i, {i, Jn[n]}]];
(* ---------------- per ray ---------------- *)
chosen = "chosen" /. Global`pkgGet[WK <> "/eki/data/e7lg-rays.m"];
dist[{x_, y_}, r_] := Min[If[Abs[x] >= r, Abs[y], Sqrt[(Abs[x] - r)^2 + y^2]], If[y >= 0, Abs[Sqrt[x^2 + y^2] - r], Sqrt[(Abs[x] - r)^2 + y^2]]];
bPow[b_, n_] := Which[n == 0, {1, 0}, n == 1, b, EvenQ[n], Module[{h = bPow[b, n/2]}, bMul[h, h]], True, bMul[b, bPow[b, n - 1]]];
X0 = 2; R0 = 7;   (* e^2 > 7: for |Re u| >= 2, R := e^{|Re u|} >= 7 *)
chk["e^2 > 7 (the end bounds use R0 = 7 for |Re u| >= 2)", Exp[2] > 7];
rayLemma[{k_, m_}, epsOverride_: None] := Module[{rk = 6/(5 k), J = DeleteCases[{4, 6, 12}, k], th, dth, dmin, eps, h, boxes, musb, res, G, gap, alpha, beta, lm, lp, gam, Phi,
    rEnd, cEnd, reEnd, dEnd, rMid, cMid, reMin, dMin, rRe, rD, rStar, cStar, xs, ys, nb},
   (* the special points: angles theta with mu = e^{i theta}; relative angles theta - pi m/k reduced to (-pi, pi] *)
   th = Join[{0, Pi, Pi/2, -Pi/2}, Flatten[Table[Join[2 Pi Range[0, Abs[k - j] - 1]/Abs[k - j], 2 Pi Range[0, k + j - 1]/(k + j)], {j, J}]],
     Pi Range[0, 2 k - 1]/k, Pi (2 Range[0, 2 k - 1] + 1)/(2 k)];
   dth = Union[Mod[# - Pi m/k + Pi, 2 Pi] - Pi & /@ th];
   dmin = Min[Table[Which[d == 0, rk, d > 0, Abs[d - rk], True, Sqrt[rk^2 + d^2]], {d, dth}]];
   eps = If[epsOverride === None, Floor[Min[rk/4, dmin/4, 1/(10 k)] 10^6]/10^6, epsOverride];
   (* the middle: boxes of side h covering N cap {|Re u| <= X0} *)
   h = eps/2;
   xs = Range[-X0 - h, X0 + h, h]; ys = Range[-eps - h, rk + eps + h, h];
   boxes = Select[Tuples[{xs + h/2, ys + h/2}], dist[N[#], N[rk]] <= N[eps + h] &];   (* selection in machine numbers with the margin h > h/Sqrt[2]; the centres stay exact *)
   musb = bCis2Pi[m/(2 k)];
   (* box bounds through factorisations into linear factors (no long ball products: each |mu - zeta| is one subtraction):
      |p_3| = |mu|^22 |mu-1|^2 |mu+1|^2 |mu-i|^4 |mu+i|^4;  |Lambda_k - Lambda_j| = |mu^|k-j| - 1| |mu^(k+j) - 1| / |mu|^max(k,j);
      |Lambda_k| = |mu^2k + 1| / |mu|^k;  |mu^n - 1| = prod_{zeta^n = 1} |mu - zeta|;  |mu^2k + 1| = prod_{zeta^2k = -1} |mu - zeta|;
      (-1)^m Lambda_B = 2 cosh(k u);  |Lambda_B - (-1)^m 2| = 4 |sinh(k u/2)|^2,  |Lambda_B + (-1)^m 2| = 4 |cosh(k u/2)|^2 *)
   rootsOf1[n_] := rootsOf1[n] = Table[bCis2Pi[l/n], {l, 0, n - 1}];
   rootsOfM1[n_] := rootsOfM1[n] = Table[bCis2Pi[(2 l + 1)/(2 n)], {l, 0, n - 1}];
   lowProd[muB_, zs_] := Times @@ (bAbsLow[bSub[muB, #]] & /@ zs);
   expLo[x_] := Module[{b = bExpR[x]}, Re[b[[1]]] - b[[2]]]; expUp[x_] := Module[{b = bExpR[x]}, Re[b[[1]]] + b[[2]]];
   zI = bCis2Pi[1/4]; zMI = bCis2Pi[3/4];
   res = Table[Module[{rad = 71 h/100, U, xlo, xup, muB, A, Bj, Lup, Llow, mAbs, F, rho0, kU2, eP, eM, ch, sh, re, dP, dM},
       U = {b[[1]] + I b[[2]], rad}; xlo = b[[1]] - rad; xup = b[[1]] + rad;
       muB = bMul[musb, bExp[U]];
       If[muB === $Failed, Return[<|"fail" -> True|>, Module]];
       A = expLo[22 xlo] bAbsLow[bSub[muB, {1, 0}]]^2 bAbsLow[bAdd[muB, {1, 0}]]^2 bAbsLow[bSub[muB, zI]]^4 bAbsLow[bSub[muB, zMI]]^4;
       Bj = Table[lowProd[muB, rootsOf1[Abs[k - j]]] lowProd[muB, rootsOf1[k + j]]/expUp[Max[k, j] xup], {j, J}];
       Llow = lowProd[muB, rootsOfM1[2 k]]/expUp[k xup]; Lup = expUp[k xup] + expUp[-k xlo];
       mAbs = expUp[xup];
       F = 36/25 En[2, mAbs] Lup^2 + 6/5 En[1, mAbs] Lup + En[0, mAbs];
       rho0 = Min[Llow/5, Bj[[1]]/3, Bj[[2]]/3];
       kU2 = bScale[U, k/2]; eP = bExp[kU2]; eM = bExp[bNeg[kU2]];
       If[eP === $Failed || eM === $Failed, Return[<|"fail" -> True|>, Module]];
       ch = bScale[bAdd[eP, eM], 1/2]; sh = bScale[bSub[eP, eM], 1/2];
       re = bLowRe[bScale[bAdd[bMul[eP, eP], bMul[eM, eM]], 1]];            (* 2 cosh(k u) = e^{ku} + e^{-ku} *)
       dP = 4 bAbsLow[sh]^2; dM = 4 bAbsLow[ch]^2;
       <|"r" -> If[F > 0, 4/9 A Bj[[1]] Bj[[2]] rho0/F, Infinity], "C" -> If[A Bj[[1]] Bj[[2]] Llow > 0, 9/4 F/(A Bj[[1]] Bj[[2]] Llow), Infinity],
         "rho1PerDy" -> If[A Bj[[1]] Bj[[2]] > 0, 9/4 F/(A Bj[[1]] Bj[[2]]), Infinity], "re" -> re, "dP" -> dP, "dM" -> dM, "fail" -> False|>], {b, boxes}];
   If[AnyTrue[res, TrueQ[#["fail"]] &], Return[<|"ok" -> False, "why" -> "bExp failed"|>, Module]];
   rMid = Min[res[[All, "r"]]]; cMid = Max[res[[All, "C"]]]; reMin = Min[res[[All, "re"]]]; dMin = Min[Join[res[[All, "dP"]], res[[All, "dM"]]]];
   (* the ends |Re u| >= 2 (R >= R0 = 7), by palindromy both ends *)
   G = Max[Table[Max[Jn[n]] + n k, {n, 0, 2}]]; gap = 34 + k + Total[Max[k, #] & /@ J] - G;
   alpha = (1 - 1/R0)^4 (1 - 1/R0^2)^4;
   beta = Table[(1 - R0^-Abs[k - j]) (1 - R0^-(k + j)), {j, J}];
   lm = 1 - R0^(-2 k); lp = 1 + R0^(-2 k);
   gam = Min[lm/5, beta[[1]]/3, beta[[2]]/3];
   Phi = 36/25 Total[Table[Kn[2][i] lp^2 R0^(i + 2 k - G), {i, Jn[2]}]] + 6/5 Total[Table[Kn[1][i] lp R0^(i + k - G), {i, Jn[1]}]] + Total[Table[Kn[0][i] R0^(i - G), {i, Jn[0]}]];
   rEnd = 4/9 alpha beta[[1]] beta[[2]] gam/Phi R0^gap;
   cEnd = 9/4 Phi/(alpha beta[[1]] beta[[2]] lm);                     (* |Lambda/Lambda_B - 1| <= cEnd |y - y0| R^-gap *)
   reEnd = 4/9 (alpha beta[[1]] beta[[2]]/Phi) ((1 - (k eps)^2/2) - 1/(4 R0^k)) R0^gap;   (* margin for Re((-1)^m Lambda) > 1/4 at the ends *)
   (* the |y - y0| bounds that keep Re((-1)^m Lambda) > 1/4 and |Lambda -+ 2| > dMin/2 in the middle *)
   rRe = Min[Table[If[r["rho1PerDy"] > 0, (r["re"] - 1/4)/r["rho1PerDy"], Infinity], {r, res}]];
   rD = Min[Table[If[r["rho1PerDy"] > 0, (Min[r["dP"], r["dM"]] - dMin/2)/r["rho1PerDy"], Infinity], {r, res}]];
   dEnd = 4/9 (alpha beta[[1]] beta[[2]]/Phi) (lm - (2 + dMin/2)/R0^k) R0^gap;
   rStar = Min[1, rMid, rEnd, rRe, reEnd, rD, dEnd]; cStar = Max[cMid, cEnd];
   <|"ok" -> True, "k" -> k, "m" -> m, "rk" -> rk, "dmin" -> N[dmin], "eps" -> eps, "boxes" -> Length[boxes], "rMid" -> rMid, "rEnd" -> rEnd, "rRe" -> rRe, "reEnd" -> reEnd,
     "rD" -> rD, "dEnd" -> dEnd, "rStar" -> rStar, "cMid" -> cMid, "cEnd" -> cEnd, "cStar" -> cStar, "gap" -> gap, "G" -> G, "reMin" -> reMin, "dMin" -> dMin|>];
out = Table[Module[{r = rayLemma[ray]}, Print["  ray ", ray, ": ", If[TrueQ[r["ok"]], StringJoin["eps = ", ToString[N[r["eps"], 4]], " (least distance of a special point ", ToString[N[r["dmin"], 4]],
       "), ", ToString[r["boxes"]], " boxes; r_mid = ", ToString[N[r["rMid"], 4]], ", r_end = ", ToString[N[r["rEnd"], 4]], ", r(Re) = ", ToString[N[Min[r["rRe"], r["reEnd"]], 4]],
       ", r(+-2) = ", ToString[N[Min[r["rD"], r["dEnd"]], 4]], "; r_* = ", ToString[N[r["rStar"], 4]], "; C_* = ", ToString[N[r["cStar"], 4]], ", decay gap ", ToString[r["gap"]],
       "; min Re((-1)^m Lambda_B) ", ToString[N[r["reMin"], 4]], ", min |Lambda_B -+ 2| ", ToString[N[r["dMin"], 4]]], r["why"]], tm[]]; r], {ray, chosen}];
chk["every chosen ray: the covering succeeded and r_* > 0 (the lemma holds for |y - y0| < r_*)", AllTrue[out, TrueQ[#["ok"]] && #["rStar"] > 0 &]];
chk["every chosen ray: the end bounds decay (gap >= 1: |Lambda/Lambda_B - 1| <= C_end |y - y0| e^{-gap |Re u|} for |Re u| >= 2)", AllTrue[out, #["gap"] >= 1 &],
  ToString[{#["k"], #["gap"]} & /@ out]];
chk["every chosen ray: Re((-1)^m Lambda_B) > 1/4 and Lambda_B != +-2 on the tube (certified minima over the box cover, which contains the tube)", AllTrue[out, #["reMin"] > 1/4 && #["dMin"] > 0 &]];
ctrl["a tube radius beyond the nearest special point (ray {4, 2}, eps = 1/50) meets a coincidence: some box has B = 0, r_* = 0",
  Module[{r = rayLemma[{4, 2}, 1/50]}, ! TrueQ[r["ok"]] || r["rMid"] == 0 || r["rStar"] == 0]];
rStarAll = Min[out[[All, "rStar"]]]; cStarAll = Max[out[[All, "cStar"]]];
Print["  ALL RAYS: r_* = ", N[rStarAll, 6], " (", InputForm[rStarAll], "),  C_* = ", N[cStarAll, 6]];
Global`pkgPut[<|"note" -> "e7-sheet.wls: the E7 Part-B sheet lemma for the 8 chosen rays; per ray eps (tube radius), r_* (radius in |y - y0|_max), C_* (|Lambda/Lambda_B - 1| <= C_* |y - y0|)",
   "rays" -> out, "rStar" -> rStarAll, "cStar" -> cStarAll, "J" -> Jn, "K" -> Kn, "checks" -> {nPass, nFail}|>, WK <> "/route2e7/rE7/data/e7-sheet.m"];
Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
