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
(* e7rev-C.wls RAY=<1..8> [N=<random samples>] [KTEST=1] -- INDEPENDENT REVIEW, task C: try to BREAK the certified inequalities of the
   E7 sheet lemma (work/route2e7/rE7/e7-sheet-body.wls) for one of Part B's chosen rays.
   (1) the special points: all zeros of p_3, Lambda_k - Lambda_j, Lambda_k, Lambda_k^2 - 4 found NUMERICALLY (NSolve of one product
       polynomial) and their distance to the path, against the script's eps (eps < dmin/4);
   (2) box cover: random points of the tube (|Re u| <= 2) and targeted points (nearest to every special point, the corners, the top) must lie
       in a SELECTED box (the script's grid and selection rule, replicated);
   (3) box bounds: for each sample, the box bounds (the script's per-box formulas, replicated with the pinned ball arithmetic, copied
       into this folder) against the TRUE values at 50 digits: |p_3|, |Lambda_k - Lambda_j|, |Lambda_k| (both sides), |mu|, F, Re((-1)^m Lambda_B),
       |(-1)^m Lambda_B -+ 2|, and the derived r(u), C(u);
   (4) the sampled extremes against the certified per-ray constants of the author's run (snapshot e7-sheet-run2-snapshot.m):
       rMid <= min r_true, cMid >= max C_true, reMin <= min Re_true, dMin <= min |.-+2|_true;
   (5) the zero: at random y with |y - y0|_max = r_*/2 and = 0.9 r_box(u) (random complex directions), the three roots of the cubic
       P(mu, . ; y) at 100+ digits: exactly one within rho0_box of Lambda_B, at distance <= rho1 = |y - y0| (9/4) F/(A B B'); Re((-1)^m Lambda) > 1/4;
   (6) the ends |Re u| = 2, 3, 5 (both signs; Re u < 0 through mu' = 1/mu as in the script): true values against the monomial bounds, and the
       zero at |y - y0| = rEnd/2 directly at mu (no palindromy used) against |Lambda/Lambda_B - 1| <= cEnd |y - y0| R^-gap;
   (7) KTEST=1: (E2), (E3), (E4) independently: |c_{n,i}(y) - c_{n,i}(y0)| <= K_{n,i} |y - y0| at random y with |y - y0| = 10^-3, 1/2, 1.
   Writes only into its own folder. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  " <> ToString[info]]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
sf[x_] := ToString[N[x, 4], InputForm];
PJ = Global`pkgVProj;
FD = StringReplace[DirectoryName[First[$ScriptCommandLine]], "\\" -> "/"];
args = Rest[$ScriptCommandLine]; opt = Association[Map[Rule @@ StringSplit[#, "=", 2] &, args]];
iRay = ToExpression[Lookup[opt, "RAY", "1"]]; nS = ToExpression[Lookup[opt, "N", "300"]]; doK = Lookup[opt, "KTEST", "0"] === "1";
Print["e7rev-C.wls   ", DateString[], "   RAY = ", iRay, ", N = ", nS, ", KTEST = ", doK];
Global`pkgGet[FD <> "vt-arith-copy.wl"];
chk["the ball arithmetic loaded is the pinned vt-arith.wl (sha256 06132762...)", Global`pkgFileHash[FD <> "vt-arith-copy.wl", "SHA256", All, "HexString"] === "061327625220c84c644ce355010f6c279d99e86114a5c38be5503a0b92859086"];
(* ---------------- the curve and the coefficient data ---------------- *)
raw = Global`pkgGet[PJ <> "/scripts/data/e7lg/curveE7-raw.m"];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}]; dV = Table[dd[i], {i, 7}];
y0 = {-2, 3, -3, 0, 1, 0, 0};
chk["P has degree 3 in Lambda and 56 in mu, and depends on u[1..7] only", Exponent[PL, Lam] == 3 && Exponent[PL, mu] == 56 &&
   Complement[Variables[PL], Join[{mu, Lam}, uS]] === {}];
cf = Table[CoefficientList[Coefficient[PL, Lam, n], mu], {n, 0, 3}];   (* cf[[n + 1, i + 1]] = coefficient of Lam^n mu^i *)
cf = Table[PadRight[cf[[n]], 57], {n, 4}];
p3ex = -mu^22 (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4;
chk["(E1) p_3 = -mu^22 (mu-1)^2 (mu+1)^2 (mu^2+1)^4 (independent of y)", Expand[cf[[4]] . mu^Range[0, 56] - p3ex] === 0];
Jn = Table[Flatten[Position[cf[[n + 1]], c_ /; ! FreeQ[c, u], {1}, Heads -> False]] - 1, {n, 0, 2}];
Print["  y-dependent mu-powers: n = 0: ", MinMax[Jn[[1]]], ", n = 1: ", MinMax[Jn[[2]]], ", n = 2: ", MinMax[Jn[[3]]]];
Kn = Table[Association[Table[i -> Module[{c = cf[[n + 1, i + 1]], e}, e = Expand[(c /. Thread[uS -> y0 + dV]) - (c /. Thread[uS -> y0])];
        Total[Abs[Flatten[CoefficientRules[e, dV][[All, 2]]]]]], {i, Jn[[n + 1]]}]], {n, 0, 2}];
En[n_, R_] := Total[Table[Kn[[n + 1]][i] R^i, {i, Jn[[n + 1]]}]];
snap = Global`pkgGet[FD <> "e7-sheet-run2-snapshot.m"];
chk["K_{n,i} and J_n replicated equal the author's stored K and J", AllTrue[Range[0, 2], Jn[[# + 1]] === snap["J"][#] && Kn[[# + 1]] === snap["K"][#] &]];
Print["  coefficient data", tm[]];
(* numerical evaluation of P at (mu, Lambda) for a numeric y *)
cfAt[y_] := Table[cf[[n]] /. Thread[uS -> y], {n, 4}];
polyAt[cv_, muv_] := Table[Fold[#1 muv + #2 &, 0, Reverse[cv[[n]]]], {n, 4}];   (* p_0..p_3 at mu *)
(* ---------------- (7) KTEST ---------------- *)
SeedRandom[7000 + iRay];
rndDir[] := Module[{r = RandomInteger[{0, 10^6}, 7]/10^6, ph = RandomInteger[{0, 10^6}, 7]/10^6, i0 = RandomInteger[{1, 7}]}, r[[i0]] = 1; r Exp[2 Pi I ph]];
If[doK, Module[{worst = 0, worstInfo = None, tight = 0, cv0 = N[cfAt[y0], 60], p1, p2},
   Do[Module[{z = N[rndDir[], 60], y, cv},
      y = y0 + del z; cv = N[cfAt[y], 60];
      Do[Module[{dlt = Abs[cv[[n + 1, i + 1]] - cv0[[n + 1, i + 1]]], bnd = Kn[[n + 1]][i] del},
         If[dlt/bnd > worst, worst = dlt/bnd; worstInfo = {n, i, del}]], {n, 0, 2}, {i, Jn[[n + 1]]}]], {del, {1/1000, 1/2, 1}}, {rep, 4}];
   chk["(E4) KTEST: |c_{n,i}(y) - c_{n,i}(y0)| <= K_{n,i} |y - y0| at 12 random complex y with |y - y0|_max in {10^-3, 1/2, 1} (all n, i in J_n; equality is attained by coefficients linear in one u_j, so a rounding tolerance 10^-40 relative)", worst <= 1 + 10^-40,
    "largest ratio " <> sf[worst] <> " at " <> ToString[worstInfo]];
   (* an aligned perturbation (phases chosen against the linear part) shows the bound is not vacuous for the largest K *)
   Module[{n0, i0, c, g, z, del = 10^-6, dlt},
    {n0, i0} = First[SortBy[Flatten[Table[{n, i}, {n, 0, 2}, {i, Jn[[n + 1]]}], 1], -Kn[[#[[1]] + 1]][#[[2]]] &]];
    c = cf[[n0 + 1, i0 + 1]]; g = D[c, {uS}] /. Thread[uS -> y0];
    z = Table[If[g[[l]] == 0, 0, Sign[g[[l]]]], {l, 7}];
    dlt = Abs[N[(c /. Thread[uS -> y0 + del z]) - (c /. Thread[uS -> y0]), 40]];
    Print["  aligned perturbation of the coefficient with the largest K (n = ", n0, ", i = ", i0, ", K = ", Kn[[n0 + 1]][i0], "): |dc|/(K |dy|) = ", sf[dlt/(Kn[[n0 + 1]][i0] del)]]];
   (* (E2) palindromy and (E3) at a random numeric y *)
   Module[{y = N[y0 + rndDir[]/3, 50], m0 = N[7/5 + 3 I/4, 50], l0 = N[2 - I, 50], cv, a, b},
    cv = cfAt[y];
    a = polyAt[cv, m0] . l0^Range[0, 3]; b = m0^56 polyAt[cv, 1/m0] . l0^Range[0, 3];
    chk["(E2) numerically at a random y: P(mu, Lambda; y) = mu^56 P(1/mu, Lambda; y)", Abs[a - b]/Abs[a] < 10^-35, sf[Abs[a - b]/Abs[a]]]];
   chk["(E3) the y-independent coefficients outside J_n equal their values at y0 for p_0, p_1, p_2 (exact)",
    AllTrue[Range[0, 2], Function[n, AllTrue[Complement[Range[0, 56], Jn[[n + 1]]], FreeQ[cf[[n + 1, # + 1]], u] &]]] && Min[Jn[[3]]] >= 13 && Max[Jn[[3]]] <= 43 &&
     Min[Jn[[2]]] >= 6 && Max[Jn[[2]]] <= 50 && Min[Jn[[1]]] >= 1 && Max[Jn[[1]]] <= 55];
   Print["  KTEST done", tm[]]]];
(* ---------------- the ray ---------------- *)
chosen = "chosen" /. Global`pkgGet[PJ <> "/work/eki/data/e7lg-rays.m"];
{k, m} = chosen[[iRay]]; rk = 6/(5 k); Jc = DeleteCases[{4, 6, 12}, k];
sr = SelectFirst[snap["rays"], #["k"] == k && #["m"] == m &];
Print["  RAY {", k, ", ", m, "}: author's constants eps = ", sr["eps"], ", rMid = ", sf[sr["rMid"]], ", rEnd = ", sf[sr["rEnd"]], ", rStar = ", sf[sr["rStar"]],
  ", cMid = ", sf[sr["cMid"]], ", cEnd = ", sf[sr["cEnd"]], ", reMin = ", sf[sr["reMin"]], ", dMin = ", sf[sr["dMin"]], ", boxes = ", sr["boxes"]];
(* replicate the script's eps *)
th = Join[{0, Pi, Pi/2, -Pi/2}, Flatten[Table[Join[2 Pi Range[0, Abs[k - j] - 1]/Abs[k - j], 2 Pi Range[0, k + j - 1]/(k + j)], {j, Jc}]], Pi Range[0, 2 k - 1]/k, Pi (2 Range[0, 2 k - 1] + 1)/(2 k)];
dth = Union[Mod[# - Pi m/k + Pi, 2 Pi] - Pi & /@ th];
dminS = Min[Table[Which[d == 0, rk, d > 0, Abs[d - rk], True, Sqrt[rk^2 + d^2]], {d, dth}]];
eps = Floor[Min[rk/4, dminS/4, 1/(10 k)] 10^6]/10^6;
chk["the replicated eps equals the author's stored eps", eps === sr["eps"], ToString[eps]];
(* (1) the special points found numerically: all zeros of mu^N p_3 (Lambda_k - Lambda_j)(Lambda_j') Lambda_k (Lambda_k^2 - 4) *)
Module[{f, zs, us, dists, dPath},
  f = Numerator[Together[p3ex Product[(mu^k + mu^-k) - (mu^j + mu^-j), {j, Jc}] (mu^k + mu^-k) ((mu^k + mu^-k)^2 - 4)]];
  f = PolynomialQuotient[f, PolynomialGCD[f, D[f, mu]], mu];   (* the squarefree part: simple roots, full accuracy *)
  zs = mu /. NSolve[f == 0, mu, WorkingPrecision -> 60];
  zs = Select[zs, Abs[#] > 10^-20 &];
  (* u = log(mu / mustar) on the branches with |Im u| < 4 *)
  us = Flatten[Table[Log[z Exp[-I Pi m/k]] + 2 Pi I n, {z, zs}, {n, -1, 1}]];
  us = Select[us, Abs[Im[#]] < 4 &];
  dPath[w_] := Module[{x = Re[w], y = Im[w]}, Min[If[Abs[x] >= rk, Abs[y], Sqrt[(Abs[x] - rk)^2 + y^2]], If[y >= 0, Abs[Sqrt[x^2 + y^2] - rk], Sqrt[(Abs[x] - rk)^2 + y^2]]]];
  dists = dPath /@ us;
  Print["  special points found numerically: ", Length[zs], " zeros (all on |mu| = 1: ", AllTrue[zs, Abs[Abs[#] - 1] < 10^-30 &], "), least distance to the path ", sf[Min[dists]],
   " (script's dmin ", sf[dminS], ")"];
  chk["(1) every special point (numerical zeros of p_3, Lambda_k - Lambda_j, Lambda_k, Lambda_k^2 - 4) is at distance > 4 eps from the path, and the least distance equals the script's dmin",
   Min[dists] > 4 eps && Abs[Min[dists] - dminS] < 10^-20]];
(* ---------------- the grid, the selection rule, the box bounds (replicated from e7-sheet-body.wls) ---------------- *)
h = eps/2; X0 = 2;
xs = Range[-X0 - h, X0 + h, h]; ys = Range[-eps - h, rk + eps + h, h];
distS[{x_, y_}, r_] := Min[If[Abs[x] >= r, Abs[y], Sqrt[(Abs[x] - r)^2 + y^2]], If[y >= 0, Abs[Sqrt[x^2 + y^2] - r], Sqrt[(Abs[x] - r)^2 + y^2]]];
selQ[c_] := distS[N[c], N[rk]] <= N[eps + h];
boxOf[w_] := Module[{ix = Floor[(Re[w] - (-X0 - h))/h], iy = Floor[(Im[w] - (-eps - h))/h]},
   If[0 <= ix <= Length[xs] - 1 && 0 <= iy <= Length[ys] - 1, {xs[[ix + 1]] + h/2, ys[[iy + 1]] + h/2}, $Failed]];
rootsOf1[n_] := rootsOf1[n] = Table[bCis2Pi[l/n], {l, 0, n - 1}];
rootsOfM1[n_] := rootsOfM1[n] = Table[bCis2Pi[(2 l + 1)/(2 n)], {l, 0, n - 1}];
lowProd[muB_, zs_] := Times @@ (bAbsLow[bSub[muB, #]] & /@ zs);
expLo[x_] := Module[{b = bExpR[x]}, Re[b[[1]]] - b[[2]]]; expUp[x_] := Module[{b = bExpR[x]}, Re[b[[1]]] + b[[2]]];
zI = bCis2Pi[1/4]; zMI = bCis2Pi[3/4];
boxBounds[b_, mm_: m] := Module[{rad = 71 h/100, U, xlo, xup, muB, A, Bj, Lup, Llow, mAbs, F, rho0, kU2, eP, eM, ch, sh, re, dP, dM},
   U = {b[[1]] + I b[[2]], rad}; xlo = b[[1]] - rad; xup = b[[1]] + rad;
   muB = bMul[bCis2Pi[mm/(2 k)], bExp[U]];
   A = expLo[22 xlo] bAbsLow[bSub[muB, {1, 0}]]^2 bAbsLow[bAdd[muB, {1, 0}]]^2 bAbsLow[bSub[muB, zI]]^4 bAbsLow[bSub[muB, zMI]]^4;
   Bj = Table[lowProd[muB, rootsOf1[Abs[k - j]]] lowProd[muB, rootsOf1[k + j]]/expUp[Max[k, j] xup], {j, Jc}];
   Llow = lowProd[muB, rootsOfM1[2 k]]/expUp[k xup]; Lup = expUp[k xup] + expUp[-k xlo];
   mAbs = expUp[xup];
   F = 36/25 En[2, mAbs] Lup^2 + 6/5 En[1, mAbs] Lup + En[0, mAbs];
   rho0 = Min[Llow/5, Bj[[1]]/3, Bj[[2]]/3];
   kU2 = bScale[U, k/2]; eP = bExp[kU2]; eM = bExp[bNeg[kU2]];
   ch = bScale[bAdd[eP, eM], 1/2]; sh = bScale[bSub[eP, eM], 1/2];
   re = bLowRe[bScale[bAdd[bMul[eP, eP], bMul[eM, eM]], 1]];
   dP = 4 bAbsLow[sh]^2; dM = 4 bAbsLow[ch]^2;
   <|"A" -> A, "B" -> Bj, "Llow" -> Llow, "Lup" -> Lup, "mAbs" -> mAbs, "F" -> F, "rho0" -> rho0, "re" -> re, "dP" -> dP, "dM" -> dM,
     "r" -> If[F > 0, 4/9 A Bj[[1]] Bj[[2]] rho0/F, Infinity], "C" -> If[A Bj[[1]] Bj[[2]] Llow > 0, 9/4 F/(A Bj[[1]] Bj[[2]] Llow), Infinity],
     "rho1PerDy" -> If[A Bj[[1]] Bj[[2]] > 0, 9/4 F/(A Bj[[1]] Bj[[2]]), Infinity]|>];
trueVals[w_, prec_: 50] := Module[{mu0 = N[Exp[I Pi m/k + w], prec], LB, A, Bt, L, mA, Ft, rho0, re, dP, dM},
   LB = mu0^k + mu0^-k;
   A = Abs[-mu0^22 (mu0 - 1)^2 (mu0 + 1)^2 (mu0^2 + 1)^4]; Bt = Table[Abs[LB - (mu0^j + mu0^-j)], {j, Jc}];
   L = Abs[LB]; mA = Abs[mu0]; Ft = 36/25 En[2, mA] L^2 + 6/5 En[1, mA] L + En[0, mA];
   rho0 = Min[L/5, Bt[[1]]/3, Bt[[2]]/3];
   re = Re[(-1)^m LB]; dP = Abs[(-1)^m LB - 2]; dM = Abs[(-1)^m LB + 2];
   <|"mu" -> mu0, "LB" -> LB, "A" -> A, "B" -> Bt, "L" -> L, "mAbs" -> mA, "F" -> Ft, "rho0" -> rho0, "re" -> re, "dP" -> dP, "dM" -> dM,
     "r" -> 4/9 A Bt[[1]] Bt[[2]] rho0/Ft, "C" -> 9/4 Ft/(A Bt[[1]] Bt[[2]] L)|>];
cmp[tv_, bb_] := Module[{v = {}},
   If[! (tv["A"] >= bb["A"]), AppendTo[v, "A"]]; If[! (tv["B"][[1]] >= bb["B"][[1]] && tv["B"][[2]] >= bb["B"][[2]]), AppendTo[v, "B"]];
   If[! (bb["Llow"] <= tv["L"] <= bb["Lup"]), AppendTo[v, "L"]]; If[! (tv["mAbs"] <= bb["mAbs"]), AppendTo[v, "mu"]]; If[! (tv["F"] <= bb["F"]), AppendTo[v, "F"]];
   If[! (tv["re"] >= bb["re"]), AppendTo[v, "re"]]; If[! (tv["dP"] >= bb["dP"] && tv["dM"] >= bb["dM"]), AppendTo[v, "d"]];
   If[! (tv["r"] >= bb["r"]), AppendTo[v, "r"]]; If[! (tv["C"] <= bb["C"]), AppendTo[v, "C"]]; v];
(* ---------------- samples ---------------- *)
pathDist[w_] := distS[{Re[w], Im[w]}, rk];
randTube[] := Module[{w}, While[True, w = RandomInteger[{-2 10^9, 2 10^9}]/10^9 + I RandomInteger[{Floor[-eps 10^9], Ceiling[(rk + eps) 10^9]}]/10^9;
     If[N[pathDist[w], 30] < eps - 10^-12, Return[w]]]];
targ = Module[{t = {}, near},
   (* nearest tube points to every special point i d (relative angle d), and to the special point u = 0 along several directions *)
   Do[Which[
      d == 0, t = Join[t, Table[Rationalize[N[(rk - 999 eps/1000) Exp[I phi], 30], 10^-25], {phi, {0, Pi/6, Pi/3, Pi/2, 2 Pi/3, 5 Pi/6, Pi}}]],
      d > 0, t = Join[t, {I Rationalize[N[rk + 999 eps/1000 Sign[d - rk], 30], 10^-25]}],
      True, Module[{s = I d, p}, Do[p = {rk, -rk}[[sg]]; t = Join[t, {Rationalize[N[p + 999 eps/1000 (s - p)/Abs[s - p], 30], 10^-25]}], {sg, 2}]]], {d, dth}];
   (* corners, top, bottom, the ends of the middle region *)
   t = Join[t, {rk + 999 eps/1000 I, -rk + 999 eps/1000 I, rk - 999 eps/1000 I, -rk - 999 eps/1000 I, I (rk + 999 eps/1000), I (rk - 999 eps/1000),
      2 + 999 eps/1000 I, 2 - 999 eps/1000 I, -2 + 999 eps/1000 I, -2 - 999 eps/1000 I, Rationalize[N[(rk + 999 eps/1000) Exp[I Pi/4], 30], 10^-25],
      Rationalize[N[(rk + 999 eps/1000) Exp[3 I Pi/4], 30], 10^-25]}];
   Select[t, Abs[Re[#]] <= 2 && N[pathDist[#], 30] < eps &]];
samples = Join[targ, Table[randTube[], {nS}]];
Print["  samples: ", Length[targ], " targeted + ", nS, " random", tm[]];
(* (2) cover, (3) bounds *)
cache = <||>;
bbOf[c_] := If[KeyExistsQ[cache, c], cache[c], cache[c] = boxBounds[c]];
rows = Table[Module[{c = boxOf[w], tv, bb, sel},
     If[c === $Failed, <|"w" -> w, "cover" -> False|>,
      sel = selQ[c]; tv = trueVals[w]; bb = bbOf[c];
      <|"w" -> w, "cover" -> sel, "c" -> c, "tv" -> tv, "bb" -> bb, "viol" -> cmp[tv, bb]|>]], {w, samples}];
Print["  bounds evaluated at ", Length[rows], " samples (", Length[cache], " distinct boxes)", tm[]];
chk["(2) COVER: every sample of the tube (|Re u| <= 2), targeted and random, lies in a box selected by the script's rule",
  AllTrue[rows, TrueQ[#["cover"]] &], ToString[Select[rows, ! TrueQ[#["cover"]] &][[All, "w"]] /. x_?NumericQ :> N[x, 6]]];
chk["(3) BOUNDS: at every sample the certified box bounds hold for the true values (|p_3|, |Lambda_k - Lambda_j|, |Lambda_k| both sides, |mu|, F, Re, |.-+2|, r, C)",
  AllTrue[rows, #["viol"] === {} &], ToString[Take[Select[rows, #["viol"] =!= {} &][[All, {"w", "viol"}]], UpTo[5]] /. x_?NumericQ :> N[x, 6]]];
ratio[tk_, bk_] := Min[Table[Min[Flatten[{r["tv"][tk]/r["bb"][bk]}]], {r, Select[rows, KeyExistsQ[#, "c"] &]}]];
Print["  tightness (min over samples of true/bound): A ", sf[ratio["A", "A"]], ", B ", sf[ratio["B", "B"]], ", L/Llow ", sf[ratio["L", "Llow"]],
  ", r ", sf[ratio["r", "r"]], ";  (max of true/bound) F ", sf[Max[Table[r["tv"]["F"]/r["bb"]["F"], {r, Select[rows, KeyExistsQ[#, "c"] &]}]]],
  ", C ", sf[Max[Table[r["tv"]["C"]/r["bb"]["C"], {r, Select[rows, KeyExistsQ[#, "c"] &]}]]]];
ctrl["(3) non-vacuity: the box bounds computed with the WRONG phase mu_* = e^{i pi (m+1)/k} are violated by the true values at some sample",
  AnyTrue[Take[Select[rows, KeyExistsQ[#, "c"] &], UpTo[60]], cmp[#["tv"], boxBounds[#["c"], m + 1]] =!= {} &]];
ctrl["(2) non-vacuity: a grid point at distance 2.5 eps from the path (inside the half-circle, below its top) lies in an unselected box",
  Module[{w = I (rk - 5 eps/2), c}, c = boxOf[w]; c =!= $Failed && ! selQ[c]]];
(* (4) sampled extremes against the certified constants *)
minR = Min[Table[r["tv"]["r"], {r, rows}]]; maxC = Max[Table[r["tv"]["C"], {r, rows}]];
minRe = Min[Table[r["tv"]["re"], {r, rows}]]; minD = Min[Table[Min[r["tv"]["dP"], r["tv"]["dM"]], {r, rows}]];
Print["  sampled true extremes: min r ", sf[minR], " (certified rMid ", sf[sr["rMid"]], "), max C ", sf[maxC], " (cMid ", sf[sr["cMid"]], "), min Re ", sf[minRe],
  " (reMin ", sf[sr["reMin"]], "), min |.-+2| ", sf[minD], " (dMin ", sf[sr["dMin"]], ")"];
chk["(4) the certified per-ray constants are on the safe side of the sampled true extremes: rMid <= min r, cMid >= max C, reMin <= min Re, dMin <= min |.-+2|, reMin > 1/4",
  sr["rMid"] <= minR && sr["cMid"] >= maxC && sr["reMin"] <= minRe && sr["dMin"] <= minD && sr["reMin"] > 1/4];
(* (5) the zero *)
zeroTest[w_, del_, bb_, prec_: 110, zIn_: None] := Module[{mu0 = N[Exp[I Pi m/k + w], prec], z, y, cv, pp, roots, LB, ds, ord, near, far, dy},
   z = If[zIn === None, N[rndDir[], prec], N[zIn, prec]];
   y = y0 + del z; dy = Max[Abs[y - y0]];
   cv = N[cfAt[y], prec]; pp = polyAt[cv, mu0];
   roots = Lam /. NSolve[pp . Lam^Range[0, 3] == 0, Lam, WorkingPrecision -> prec - 10];
   LB = mu0^k + mu0^-k; ds = Abs[roots - LB]; ord = Ordering[ds];
   near = roots[[ord[[1]]]]; far = ds[[ord[[2 ;; 3]]]];
   <|"dy" -> dy, "dist" -> ds[[ord[[1]]]], "rho1" -> dy bb["rho1PerDy"], "rho0" -> bb["rho0"], "far" -> Min[far], "rel" -> Abs[near/LB - 1], "C" -> bb["C"],
     "re" -> Re[(-1)^m near], "pm2" -> Min[Abs[near - 2], Abs[near + 2]]|>];
zSamples = Join[targ, Take[samples[[Length[targ] + 1 ;;]], UpTo[20]]];
zres = Table[Module[{c = boxOf[w], bb, a, b},
     bb = bbOf[c];
     a = zeroTest[w, sr["rStar"]/2, bb]; b = zeroTest[w, 9 bb["r"]/10, bb];
     {a, b}], {w, zSamples}];
zOK[z_] := z["dist"] <= z["rho1"] && z["far"] > z["rho0"] && z["rel"] <= z["C"] z["dy"];
chk["(5) at |y - y0| = r_*/2 (random complex directions), at " <> ToString[Length[zSamples]] <> " tube points: exactly one root within rho0 of Lambda_B, at distance <= rho1, |Lambda/Lambda_B - 1| <= C |y - y0|",
  AllTrue[zres[[All, 1]], zOK], "max dist/rho1 " <> sf[Max[Table[z["dist"]/z["rho1"], {z, zres[[All, 1]]}]]]];
chk["(5) the same at the box-local radius |y - y0| = 0.9 r_box(u) (the strongest local test)", AllTrue[zres[[All, 2]], zOK],
  "max dist/rho1 " <> sf[Max[Table[z["dist"]/z["rho1"], {z, zres[[All, 2]]}]]] <> ", max |y-y0| used " <> sf[Max[zres[[All, 2, "dy"]]]]];
chk["(5) at |y - y0| = r_*/2: Re((-1)^m Lambda) > 1/4 and |Lambda -+ 2| > dMin/2 at every tested point", AllTrue[zres[[All, 1]], #["re"] > 1/4 && #["pm2"] > sr["dMin"]/2 &],
  "min Re " <> sf[Min[zres[[All, 1, "re"]]]]];
ctrl["(5) sensitivity: at the point where dist/rho1 was largest (box-local radius), the SAME direction scaled so that the predicted displacement is 3 rho1 moves the root beyond rho1 of the original size",
  Module[{i = First[Ordering[Table[-z["dist"]/z["rho1"], {z, zres[[All, 2]]}], 1]], w, bb, zdir = N[rndDir[], 110], z0, z1, del0, scale},
   w = zSamples[[i]]; bb = bbOf[boxOf[w]]; del0 = 9 bb["r"]/10;
   z0 = zeroTest[w, del0, bb, 110, zdir];
   scale = 3/Max[z0["dist"]/z0["rho1"], 10^-30];
   z1 = zeroTest[w, scale del0, bb, 110, zdir];
   Print["    sensitivity control at u = ", N[w, 6], ": dist/rho1 = ", sf[z0["dist"]/z0["rho1"]], ", after scaling by ", sf[scale], ": dist = ", sf[z1["dist"]], " vs rho1(original) ", sf[z0["rho1"]]];
   z1["dist"] > z0["rho1"]]];
Print["  zero tests done", tm[]];
(* (6) the ends *)
R0 = 7; G = Max[Table[Max[Jn[[n + 1]]] + n k, {n, 0, 2}]]; gap = 34 + k + Total[Max[k, #] & /@ Jc] - G;
alpha = (1 - 1/R0)^4 (1 - 1/R0^2)^4; beta = Table[(1 - R0^-Abs[k - j]) (1 - R0^-(k + j)), {j, Jc}];
lm = 1 - R0^(-2 k); lp = 1 + R0^(-2 k); gam = Min[lm/5, beta[[1]]/3, beta[[2]]/3];
Phi = 36/25 Total[Table[Kn[[3]][i] lp^2 R0^(i + 2 k - G), {i, Jn[[3]]}]] + 6/5 Total[Table[Kn[[2]][i] lp R0^(i + k - G), {i, Jn[[2]]}]] + Total[Table[Kn[[1]][i] R0^(i - G), {i, Jn[[1]]}]];
rEnd = 4/9 alpha beta[[1]] beta[[2]] gam/Phi R0^gap; cEnd = 9/4 Phi/(alpha beta[[1]] beta[[2]] lm);
chk["the replicated end constants equal the author's (rEnd, cEnd, gap)", rEnd === sr["rEnd"] && cEnd === sr["cEnd"] && gap === sr["gap"], "gap " <> ToString[gap]];
endPts = Flatten[Table[s X + I yy, {X, {2, 3, 5}}, {s, {1, -1}}, {yy, {0, eps/2, -99 eps/100}}]];
endRows = Table[Module[{Rv, tv, mu1, viol = {}, A, Bt, L, Ft, LB, rTrue},
     mu1 = N[Exp[I Pi m/k + w], 60]; If[Re[w] < 0, mu1 = 1/mu1];
     Rv = Abs[mu1]; LB = mu1^k + mu1^-k;
     A = Abs[-mu1^22 (mu1 - 1)^2 (mu1 + 1)^2 (mu1^2 + 1)^4]; Bt = Table[Abs[LB - (mu1^j + mu1^-j)], {j, Jc}]; L = Abs[LB];
     Ft = 36/25 En[2, Rv] L^2 + 6/5 En[1, Rv] L + En[0, Rv];
     If[! (A >= alpha Rv^34), AppendTo[viol, "A"]]; If[! And @@ Table[Bt[[i]] >= beta[[i]] Rv^Max[k, Jc[[i]]], {i, 2}], AppendTo[viol, "B"]];
     If[! (lm Rv^k <= L <= lp Rv^k), AppendTo[viol, "L"]]; If[! (Ft <= Phi Rv^G), AppendTo[viol, "F"]];
     rTrue = 4/9 A Bt[[1]] Bt[[2]] Min[L/5, Bt[[1]]/3, Bt[[2]]/3]/Ft;
     If[! (rTrue >= rEnd), AppendTo[viol, "r"]];
     <|"w" -> w, "R" -> Rv, "viol" -> viol, "rTrue" -> rTrue|>], {w, endPts}];
chk["(6) END BOUNDS at |Re u| = 2, 3, 5 (both signs, Re u < 0 through 1/mu), |Im u| in {0, eps/2, 0.99 eps}: A >= alpha R^34, B_j >= beta_j R^max(k,j), L in [lm, lp] R^k, F <= Phi R^G, r_true >= rEnd",
  AllTrue[endRows, #["viol"] === {} &], ToString[Select[endRows, #["viol"] =!= {} &][[All, {"w", "viol"}]]]];
Print["  end: min r_true/rEnd ", sf[Min[endRows[[All, "rTrue"]]]/rEnd]];
endZ = Table[Module[{Rv = Exp[Abs[Re[w]]], z, bbE},
     bbE = <|"rho1PerDy" -> 9/4 Phi Rv^(G - 34 - Total[Max[k, #] & /@ Jc])/(alpha beta[[1]] beta[[2]]), "rho0" -> gam Rv^k, "C" -> cEnd Rv^-gap|>;
     z = zeroTest[w, rEnd/2, bbE, 130];
     <|"w" -> w, "ok" -> (zOK[z] && z["re"] > 1/4), "ratio" -> z["rel"]/(cEnd z["dy"] Rv^-gap), "z" -> z|>], {w, endPts}];
chk["(6) END ZEROS at |y - y0| = rEnd/2, directly at mu (Re u < 0 included, no palindromy): one root within gam R^k of Lambda_B, |Lambda/Lambda_B - 1| <= cEnd |y - y0| e^(-gap |Re u|), Re((-1)^m Lambda) > 1/4",
  AllTrue[endZ, #["ok"] &], "max ratio to the bound " <> sf[Max[endZ[[All, "ratio"]]]]];
Global`pkgPut[<|"ray" -> {k, m}, "nSamples" -> Length[rows], "targeted" -> Length[targ], "minR" -> minR, "maxC" -> maxC, "minRe" -> minRe, "minD" -> minD,
   "zeroMaxRatio" -> {Max[Table[z["dist"]/z["rho1"], {z, zres[[All, 1]]}]], Max[Table[z["dist"]/z["rho1"], {z, zres[[All, 2]]}]]}, "checks" -> {nPass, nFail}|>,
  FD <> "e7rev-C-out-" <> ToString[iRay] <> ".m"];
Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
