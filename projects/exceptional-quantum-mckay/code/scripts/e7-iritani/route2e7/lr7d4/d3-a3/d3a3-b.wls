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
(* d3a3-b.wls [tD] -- agent d3-a3, step B: CERTIFIED local bounds of the A3 chart (d5) at p6, EXACT RATIONAL ARITHMETIC in every decision.
   Default tD = 8.  ep := e^{-t/2} <= epD (certified), offset o := L - 122, y := |lambda| = e^{o t}, yh := ep^16/y = e^{-(8 + o) t}.
   B0  constants.
   B1  the base system for |lambda| >= ep^24 (o >= -12), all t >= tD: unknowns (base, nh), nh := lambda/(T3 - lambda); polydisc
       |base_j - sigma_j| <= K_j ep^n_j, |nh + 1| <= q/(1 - q), q := KT ep^40/y; self-map and contraction (weighted max norm): a unique fixed point,
       holomorphic in lambda; it is the base data of the fibre over Lambda = kappa_p lambda (d3a3-a A4).
   B2  the A3 arm: |al2| <= abar, |al3| <= bbar, |bf| >= y (1 - q)/(1 + eB1)^4; as b-polys in (ep, yh) for o >= -8 (yh <= 1).
   B3  theta_p6 = log(1 + x) - 4 log b1 + 3 log(1 + iota) - 2 log(1 - jota) (principal logs), |theta| <= Theta := Ups(q) + 4 Ups(eB1) + 3 Ups(iota) + 2 Ups(jota).
   B4  the sharp form |theta - (4/3) Q6| <= Theta2 (certifies the first correction -c_p6 = (4/3) Q6 at the own rate delta^4).
   B5  the Moebius chart from the Hessian root (d3a3-a A2): the A-map contraction, gam, S', c2, c1, |S - 1|.
   B6  Phi_ij: |Phi_ij| <= PhiBar := 2 Ups(X1) + 2 Ups(X2), X1 >= |c1|/min|u_i|, X2 >= |c2| max|u_i| (u_i the model roots at lam = lamEx).
   B7  the validity conditions at the range ends (t = tD), the t-independent bound, compact forms.
   B8  certified LOWER bounds: |theta| >= thetaLo at o = -8 for every t >= tD (the majorant is sharp to 15%); |theta| > 1/3 at o = -8 - 1/16 for
       every t >= 64 (and |theta| -> oo for every fixed o < -8): no wider range than [-8, oo) is possible for this chart.
   B9  Cauchy bounds (radius 1/2 in log lambda) on [oC, oo), oC := -8 + 1/(2 tD) (= -127/16 for tD = 8).
   B10 consistency with LR7C1/c1-a3 (the fibre point of c1a3-e and the chart box of c1a3-d near the corner).
   B11 controls; the data file data/local-p6.m. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/d3a3-lib.wl"];
argsB = Rest[$ScriptCommandLine];
tD = If[Length[argsB] >= 1, ToExpression[argsB[[1]]], 8];
Print["d3a3-b.wls   ", DateString[], "   tD = ", tD];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B0  constants"];
epD = If[tD == 8, 1832/10^5, Ceiling[N[Exp[-tD/2], 30] 10^6 + 1]/10^6];
epLo = If[tD == 8, 1831/10^5, Floor[N[Exp[-tD/2], 30] 10^6 - 1]/10^6];
chk["B0: epD >= e^{-tD/2} (epD times a lower bound of e^{tD/2} is >= 1)", epD expBounds[tD/2][[1]] >= 1];
chk["B0: epLo <= e^{-tD/2} (epLo times an upper bound of e^{tD/2} is <= 1)", epLo expBounds[tD/2][[2]] <= 1];
ctrl["B0: 1830/10^5 is NOT >= e^{-4} (the epD test is not vacuous)", ! ((1830/10^5) expBounds[4][[1]] >= 1)];
KT = If[tD == 8, 1001/1000, rndUp[1 + 2 epD^2, 6]];       (* |T3|/ep^40 <= 1 + |sigma3 - 1| + |R3|, |sigma3 - 1| ~ ep^2 *)
oC = -8 + 1/(2 tD);                                        (* the lower end of the Cauchy range *)
Print["  epD = ", epD, ", epLo = ", epLo, ", KT = ", KT];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B1  the base system on |lambda| >= ep^24 (o >= -12), all t >= tD"];
sdev = Table[majPoly[sig[[baseIdx[[j]]]] - 1, Qbnd], {j, 6}];
sdev3 = majPoly[sig[[3]] - 1, Qbnd];
chk["B1: the majorants of sigma_j - 1 are s-polys with non-negative rational coefficients and integer exponents", AllTrue[Append[sdev, sdev3], epCheck]];
Print["  |sigma - 1| orders (A1, A2, B3, B2, B1, G; sigma3): ", epMin /@ sdev, ", ", epMin[sdev3]];
CqB = 1/(1 - KT epD^16);                 (* on |lambda| >= ep^24: q = KT ep^40/y <= KT ep^16 <= KT epD^16 *)
KU = CqB;                                (* |Uu| = |M_p nh/lambda| <= ep^40 (1 + q/(1 - q))/y = ep^40/(y (1 - q)) <= CqB ep^16 *)
udevOf[rad_] := Table[epAt[sdev[[j]], epD] + rad[[j, 1]] epD^rad[[j, 2]], {j, 6}];
bndsOf[rad_] := Join[Table[{baseSyms[[j]], 1 + udevOf[rad][[j]], 0}, {j, 6}], {{Uu, KU, 16}}, Qbnd];
baseMaj[rad_] := Module[{b = bndsOf[rad]}, {Table[majPoly[Rpoly[[baseIdx[[j]]]], b], {j, 6}], majPoly[Rpoly[[3]], b]}];
radB = ConstantArray[{1/100, 0}, 6];
Do[{Mj, M3} = baseMaj[radB]; radB = Table[{rndUp[2 epBound[Mj[[j]], epMin[Mj[[j]]], epD], 8], epMin[Mj[[j]]]}, {j, 6}], {it, 4}];
{Mj, M3} = baseMaj[radB];
Print["  base radii {K_j, n_j} (A1, A2, B3, B2, B1, G): ", radB];
chk["B1: base self-map: |R_j| <= M_j(ep) <= K_j ep^n_j for all ep <= epD (min exponent of M_j >= n_j; M_j(ep)/ep^n_j is non-decreasing)",
  AllTrue[Table[epMin[Mj[[j]]] >= radB[[j, 2]] && epBound[Mj[[j]], radB[[j, 2]], epD] <= radB[[j, 1]], {j, 6}], TrueQ]];
KTval = 1 + epAt[sdev3, epD] + epAt[M3, epD];
chk["B1: |T3| = |M_p| |sigma3 - R3| <= KT ep^40: 1 + |sigma3 - 1| + |R3| <= " <> sci[KTval] <> " <= KT = " <> ToString[KT] <> " (all majorants non-decreasing in ep)", KTval <= KT];
chk["B1: nh self-map: |F_nh + 1| = |T3/lambda|/|1 - T3/lambda| <= q/(1 - q) = r_nh, q = KT ep^40/y <= KT epD^16 < 1", KT epD^16 < 1];
chk["B1: domain: |B1 - 1| <= " <> sci[udevOf[radB][[5]]] <> " < 1/10 (b1 != 0)", udevOf[radB][[5]] < 1/10];
(* contraction: weighted max norm, weights r_j = K_j ep^n_j (base), r_nh = q/(1 - q) *)
Module[{bnds = bndsOf[radB], dB, dU, d3B, d3U, rows, L7, minOrd, lip},
  dB = Table[majPoly[D[Rpoly[[baseIdx[[j]]]], baseSyms[[l]]], bnds], {j, 6}, {l, 6}];
  dU = Table[majPoly[D[Rpoly[[baseIdx[[j]]]], Uu], bnds], {j, 6}];
  d3B = Table[majPoly[D[Rpoly[[3]], baseSyms[[l]]], bnds], {l, 6}];
  d3U = majPoly[D[Rpoly[[3]], Uu], bnds];
  (* row j: sum_l |dR_j/dbase_l| r_l/r_j  +  |dF_j/dnh| r_nh/r_j <= (ep^40/y)^2 KT CqB |dR_j/dUu|/r_j <= ep^32 KT CqB |dR_j/dUu|/r_j *)
  rows = Table[Fold[epAdd, <||>, Join[Table[If[Length[dB[[j, l]]] == 0, <||>, epMul[dB[[j, l]], <|radB[[l, 2]] - radB[[j, 2]] -> radB[[l, 1]]/radB[[j, 1]]|>]], {l, 6}],
       {If[Length[dU[[j]]] == 0, <||>, epMul[dU[[j]], <|32 - radB[[j, 2]] -> KT CqB/radB[[j, 1]]|>]]}]], {j, 6}];
  (* row nh: |dF_nh/dbase_l| r_l/r_nh <= |dR3/dbase_l| r_l CqB/KT;  |dF_nh/dnh| <= ep^80 |dR3/dUu|/(y^2 (1 - q)^2) <= ep^32 CqB^2 |dR3/dUu| *)
  L7 = Fold[epAdd, <||>, Join[Table[If[Length[d3B[[l]]] == 0, <||>, epMul[d3B[[l]], <|radB[[l, 2]] -> radB[[l, 1]] CqB/KT|>]], {l, 6}], {epMul[d3U, <|32 -> CqB^2|>]}]];
  rows = Append[rows, L7];
  minOrd = Min[epMin /@ rows];
  lip = If[minOrd >= 0, Max[epBound[#, 0, epD] & /@ rows], $Failed];
  Print["  weighted Lipschitz bound: min exponent ", minOrd, ", value ", If[lip === $Failed, "n/a", sci[lip]]];
  baseLip = lip;
  chk["B1: the map (base, nh) -> (sigma - R(base, M_p nh/lambda), lambda/(T3 - lambda)) is a contraction of the polydisc for every |lambda| >= ep^24 and t >= tD (weighted Lipschitz <= value at epD < 1/2): a UNIQUE fixed point, holomorphic in lambda",
   lip =!= $Failed && lip < 1/2]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B2  the A3 arm as b-polys in (ep, yh), o >= -8 (yh := ep^16/y <= 1)"];
(* compression: each yh-group of a b-poly bounded by one ep-monomial at its least exponent (valid for ep <= epD; exact at ep = epD) *)
bCompress[a_Association] := Module[{grp = GroupBy[Normal[a], #[[1, 2]] &]},
   Association[Table[Module[{kmin = Min[g[[All, 1, 1]]]}, {kmin, g[[1, 1, 2]]} -> rndUpRel[Total[(#[[2]] upPow[epD, #[[1, 1]] - kmin]) & /@ g]]], {g, Values[grp]}]]];
sCompress[s_Association] := <|epMin[s] -> rndUpRel[epBound[s, epMin[s], epD]]|>;
eB1s = sCompress[epAdd[sdev[[5]], <|radB[[5, 2]] -> radB[[5, 1]]|>]];        (* |b1 - 1| <= |sigma6 - 1| + |R6| *)
eB2s = sCompress[epAdd[sdev[[4]], <|radB[[4, 2]] -> radB[[4, 1]]|>]];        (* |b2 - 1| *)
eB3s = sCompress[epAdd[sdev[[3]], <|radB[[3, 2]] -> radB[[3, 1]]|>]];        (* |b3 - 1| *)
S6ps = sCompress[epAdd[majPoly[sig[[6]] - 1 - Qv[6], Qbnd], <|radB[[5, 2]] -> radB[[5, 1]]|>]];   (* |b1 - 1 - Q6| <= |sigma6 - 1 - Q6| + |R6| *)
Print["  {order -> coefficient}:  |b1 - 1| <= ", N[eB1s, 12], ";  |b2 - 1| <= ", N[eB2s, 12], ";  |b3 - 1| <= ", N[eB3s, 12], ";  |b1 - 1 - Q6| <= ", N[S6ps, 12]];
chk["B2: the orders of |b1 - 1|, |b2 - 1|, |b3 - 1|, |b1 - 1 - Q6| are 8, 6, 4, 14 (Q6, Q5, Q4, Q6 Q5)", Keys[eB1s] === {8} && Keys[eB2s] === {6} && Keys[eB3s] === {4} && Keys[S6ps] === {14}];
one = bConst[1];
eB1 = bFromS[eB1s]; eB2 = bFromS[eB2s]; eB3 = bFromS[eB3s]; S6p = bFromS[S6ps];
st[g_] := Module[{}, If[! bMonotone[g], Print["st: not monotone: ", Short[g, 3]]; Abort[]]; bAtUp[g, epD, 1]];
eB1st = st[eB1]; eB2st = st[eB2]; eB3st = st[eB3];
CB1 = rndUpRel[1/(1 - eB1st)];
Cq3 = rndUpRel[1/(1 - KT epD^24)];                                          (* q = KT ep^24 yh <= KT epD^24 on o >= -8 *)
abar = bScale[bMul[bMono[1, 8, 0], bAdd[one, eB2]], CB1^2];                  (* |al2| = |Q6 b2/b1^2| *)
bbar = bScale[bMul[bMono[1, 22, 0], bAdd[one, eB3]], CB1^3];                 (* |al3| = |Q6^2 Q5 b3/b1^3| *)
qbar = bMono[KT, 24, 1];                                                     (* |x| = |T3/lambda| <= KT ep^40/y = KT ep^24 yh *)
invF = bScale[bMul[bPow[bAdd[one, eB1], 4], bMono[1, -16, 1]], Cq3];        (* 1/|bf| <= (1 + eB1)^4/(y (1 - q)), 1/y = ep^-16 yh *)
iobar = bCompress[bScale[bMul[bAdd[bPow[abar, 2], bScale[bbar, 3]], invF], 1/12]];
jpp = bCompress[bScale[bMul[bAdd[bScale[bMul[abar, bbar], 9], bScale[bPow[bbar, 2], 27], bScale[bPow[abar, 3], 2]], invF], 1/27]];
jbar = bCompress[bAdd[bScale[abar, 8/3], jpp]];
chk["B2: abar, bbar, qbar, iota-bar, jota-bar are b-polys with non-negative coefficients and exponents (non-decreasing in ep and yh)", AllTrue[{abar, bbar, qbar, iobar, jbar, jpp}, bMonotone]];
Print["  at (epD, 1):  |al2| <= ", sci[st[abar]], ", |al3| <= ", sci[st[bbar]], ", |x| <= ", sci[st[qbar]], ", |iota| <= ", sci[st[iobar]], ", |jota| <= ", sci[st[jbar]]];
Print["  iota-bar = ", Normal[iobar] /. Rule[k_, c_] :> {k, N[c, 8]}];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B3  theta_p6 and its majorant Theta(y, delta)"];
UpsB[g_] := bUps[g, st[g]];
ThetaB = bCompress[bAdd[UpsB[qbar], bScale[UpsB[eB1], 4], bScale[UpsB[iobar], 3], bScale[UpsB[jbar], 2]]];
chk["B3: Theta is a b-poly with non-negative coefficients and exponents: non-decreasing in ep and yh, so at fixed offset o >= -8 non-increasing in t, and at fixed t non-increasing in y", bMonotone[ThetaB]];
chk["B3: validity of the principal logarithms (at the worst point (epD, yh = 1), hence everywhere): |x| <= 1/8, |b1 - 1| <= 1/8, |iota| <= 1/8, |jota| <= 1/8",
  st[qbar] <= 1/8 && eB1st <= 1/8 && st[iobar] <= 1/8 && st[jbar] <= 1/8];
ThLo = bAtUp[ThetaB, epD, 1]; ThInf = bAtUp[bPartY0[ThetaB], epD, 1];
Print["  Theta at the lower end o = -8 (yh = 1), t = tD: ", sci[ThLo], ";  at the upper end o -> oo (yh -> 0): ", sci[ThInf], ";  sum ", sci[ThLo + ThInf]];
chk["B3: the t-independent bound: Theta(lower end) + Theta(upper end) <= 1/3 at t = tD, hence sup |theta| <= Theta(epD, 1) <= 1/3 on o >= -8 for all t >= tD", ThLo + ThInf <= 1/3];
ThStar = rndUp[ThLo, 8];
Print["  Theta = ", Normal[ThetaB] /. Rule[k_, c_] :> {k, N[c, 8]}];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B4  the sharp form: |theta - (4/3) Q6| <= Theta2 (the first correction)"];
(* theta - (4/3) Q6 = log(1 + x) - 4 (b1 - 1 - Q6) + 4 [(b1 - 1) - log b1] + (16/3) Q6 (b2/b1^2 - 1) + 2 jota'' + 2 [-log(1 - jota) - jota] + 3 log(1 + iota),
   jota = (8/3) al2 + jota'', al2 = Q6 b2/b1^2;  |log(1 + z) - z| <= |z|^2/(2 (1 - |z|));  |b2/b1^2 - 1| <= (|b2 - 1| + 2|b1 - 1| + |b1 - 1|^2)/|b1|^2 *)
Theta2B = bCompress[bAdd[UpsB[qbar], bScale[S6p, 4], bScale[bPow[eB1, 2], 2 CB1], bScale[bMul[bMono[1, 8, 0], bAdd[eB2, bScale[eB1, 2], bPow[eB1, 2]]], (16/3) CB1^2],
    bScale[jpp, 2], bScale[bPow[jbar, 2], 1/(1 - st[jbar])], bScale[UpsB[iobar], 3]]];
chk["B4: Theta2 is a monotone b-poly", bMonotone[Theta2B]];
Th2Inf = bAtUp[bPartY0[Theta2B], epD, 1];
Print["  Theta2 yh-free part (the error of the first correction at large y): ", Normal[bPartY0[Theta2B]] /. Rule[k_, c_] :> {k, N[c, 8]}, ";  at epD: ", sci[Th2Inf], " vs (4/3) epD^8 = ", sci[(4/3) epD^8]];
chk["B4: the yh-free part of Theta2 has ep-order >= 14 (theta = (4/3) Q6 + O(delta^7) at large y, uniformly in t >= tD)", bMinE[bPartY0[Theta2B]] >= 14];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B5  the Moebius chart from the Hessian root, o >= -8"];
(* A in the disc |A - al2/3| <= rA = RA ep^16; Abar = abar/3 + rA; p1bar, p2bar, E0bar, E1bar of d3a3-a A2 *)
chartData[RA_] := Module[{rA = bMono[RA, 16, 0], Ab, p1b, p2b, E0b, E0F, C0, invP0, SA, LA, E1b, gb, eQ, eQd, CQ, Spb, Splo, Slo, c2b, c1b, sSp, sS},
   Ab = bAdd[bScale[abar, 1/3], rA];
   p1b = bCompress[bAdd[bScale[bPow[Ab, 2], 3], bScale[bPow[Ab, 3], 4], bScale[bMul[rA, Ab], 6], bbar]];
   p2b = bCompress[bAdd[bScale[bPow[Ab, 2], 6], bScale[rA, 3]]];
   E0b = bCompress[bAdd[bPow[Ab, 4], bPow[Ab, 3], bMul[abar, bPow[Ab, 2]], bMul[bbar, Ab]]];
   E0F = bCompress[bMul[E0b, invF]]; C0 = rndUpRel[1/(1 - st[E0F])];
   invP0 = bScale[invF, C0];
   SA = bCompress[bShiftE[bAdd[bScale[bPow[Ab, 2], 2], bScale[bMul[bPow[p1b, 2], invP0], 1/8]], -16]];
   LA = bCompress[bAdd[bScale[Ab, 4], bScale[bMul[p1b, p2b, invP0], 1/2], bScale[bMul[bPow[p1b, 3], bPow[invP0, 2]], 1/8]]];
   E1b = bCompress[bAdd[bScale[bMul[abar, rA], 2], bScale[bPow[rA, 2], 3], bScale[bPow[Ab, 3], 4], bScale[bMul[rA, Ab], 6]]];
   gb = bCompress[bScale[bAdd[iobar, bScale[bMul[E1b, invF], 1/4]], C0]];
   eQ = bCompress[bAdd[bScale[bMul[Ab, gb], 4], bMul[p2b, bPow[gb, 2]], bScale[bMul[p1b, bPow[gb, 3]], 3/4]]];
   eQd = bCompress[bAdd[bScale[Ab, 4], bScale[bMul[p2b, gb], 2], bScale[bMul[p1b, bPow[gb, 2]], 2]]];
   CQ = rndUpRel[1/(1 - st[gb] - st[eQ])];
   Spb = bCompress[bScale[bAdd[one, eQd], CQ]];
   Splo = rndDnRel[(1 - st[eQd])/(1 + st[gb] + st[eQ])];
   Slo = rndDnRel[Splo (1 - st[Ab] st[gb])];
   c2b = bCompress[bMul[gb, Spb]];
   c1b = bCompress[bScale[Ab, 1/Slo]];
   sSp = bCompress[bScale[bAdd[gb, bScale[Ab, 4], bScale[bMul[Ab, gb], 4], bScale[bMul[p2b, gb], 2], bMul[p2b, bPow[gb, 2]], bScale[bMul[p1b, bPow[gb, 2]], 2],
        bScale[bMul[p1b, bPow[gb, 3]], 3/4]], CQ]];
   sS = bCompress[bAdd[sSp, bMul[Spb, Ab, gb]]];
   <|"RA" -> RA, "Ab" -> Ab, "p1b" -> p1b, "p2b" -> p2b, "E0F" -> E0F, "SA" -> SA, "LA" -> LA, "gb" -> gb, "eQ" -> eQ, "eQd" -> eQd, "Spb" -> Spb, "Splo" -> Splo,
     "Slo" -> Slo, "c2b" -> c2b, "c1b" -> c1b, "sSp" -> sSp, "sS" -> sS|>];
(* proposal of RA (factor 2 of slack), then verification *)
RAprop = Module[{r = 1}, Do[r = rndUp[2 st[chartData[r]["SA"]], 6], {3}]; r];
cd = chartData[RAprop];
Print["  RA = ", RAprop, " (|A - al2/3| <= RA ep^16);  the A-map bound SA = ", sci[st[cd["SA"]]], ";  Lipschitz LA = ", sci[st[cd["LA"]]]];
chk["B5: all chart majorants are monotone b-polys (non-negative coefficients and exponents)", AllTrue[KeyDrop[cd, {"RA", "Splo", "Slo"}], bMonotone]];
chk["B5: p0 != 0: |E0|/|bf| <= " <> sci[st[cd["E0F"]]] <> " <= 1/2", st[cd["E0F"]] <= 1/2];
chk["B5: the A-map T maps the disc |A - al2/3| <= RA ep^16 into itself: (2|A|^2 + |p1|^2/(8|p0|))/ep^16 <= RA at (epD, 1), hence for all t >= tD, o >= -8", st[cd["SA"]] <= RAprop];
chk["B5: T is a contraction there: |T'(A)| <= 4|A| + |p1||p2|/(2|p0|) + |p1|^3/(8|p0|^2) <= " <> sci[st[cd["LA"]]] <> " <= 1/2: a UNIQUE Hessian root A in the disc, holomorphic in lambda",
  st[cd["LA"]] <= 1/2];
chk["B5: Q(gam) != 0, S' != 0, S != 0: |gam| + eQ <= 1/2, eQ' <= 1/2, |A||gam| <= 1/2 (so S' >= " <> sci[cd["Splo"]] <> ", |S| >= " <> sci[cd["Slo"]] <> ")",
  st[cd["gb"]] + st[cd["eQ"]] <= 1/2 && st[cd["eQd"]] <= 1/2 && st[cd["Ab"]] st[cd["gb"]] <= 1/2 && cd["Splo"] > 0 && cd["Slo"] > 0];
Print["  at (epD, 1): |gam| <= ", sci[st[cd["gb"]]], ", |c2| <= ", sci[st[cd["c2b"]]], ", |c1| <= ", sci[st[cd["c1b"]]], ", |S' - 1| <= ", sci[st[cd["sSp"]]], ", |S - 1| <= ", sci[st[cd["sS"]]]];
Print["  at (epD, 0): |gam| <= ", sci[bAtUp[bPartY0[cd["gb"]], epD, 1]], ", |c2| <= ", sci[bAtUp[bPartY0[cd["c2b"]], epD, 1]], ", |c1| <= ", sci[bAtUp[bPartY0[cd["c1b"]], epD, 1]],
  ", |S - 1| <= ", sci[bAtUp[bPartY0[cd["sS"]], epD, 1]]];
chk["B5: the chart is near the identity uniformly on o >= -8: |c2| <= 1/10, |S - 1| <= 1/8, |c1| <= 10^-6 at (epD, 1)", st[cd["c2b"]] <= 1/10 && st[cd["sS"]] <= 1/8 && st[cd["c1b"]] <= 10^-6];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B6  the Phi terms"];
eTh = expBounds[ThStar][[2]];                        (* >= e^Theta *)
KL3 = upPow[2 eTh, 1/3];                             (* >= (2 e^Theta)^(1/3) *)
KL4 = upPow[eTh, 1/4];                               (* >= e^(Theta/4) *)
(* model roots at lam = lamEx, |lam| in [y e^-Theta, y e^Theta]: min |u| >= min(1, (|lam|/2)^(1/3)), max |u| <= 1 + |lam|^(1/4) (d3a3-a A5, d3a3-c);
   1/min|u| <= 1 + KL3 y^(-1/3) = 1 + KL3 ep^(-16/3) yh^(1/3);  max|u| <= 1 + KL4 y^(1/4) = 1 + KL4 ep^4 yh^(-1/4) *)
X1B = bCompress[bMul[cd["c1b"], bAdd[one, bMono[KL3, -16/3, 1/3]]]];
X2B = bCompress[bMul[cd["c2b"], bAdd[one, bMono[KL4, 4, -1/4]]]];
chk["B6: X1 >= |c1|/min|u_i| and X2 >= |c2| max|u_i| are monotone b-polys (in particular every yh^(-1/4) is absorbed by c2 ~ yh: min yh-exponent of c2 >= 1)",
  bMonotone[X1B] && bMonotone[X2B] && bMinY[cd["c2b"]] >= 1];
chk["B6: validity: X1 <= 1/2, X2 <= 1/2 at (epD, 1) (principal logs; 1 + c2 u_i != 0, so M is defined at the model roots)", st[X1B] <= 1/2 && st[X2B] <= 1/2];
PhiB = bCompress[bAdd[bScale[UpsB[X1B], 2], bScale[UpsB[X2B], 2]]];
chk["B6: PhiBar := 2 Ups(X1) + 2 Ups(X2) >= |Phi_ij| is a monotone b-poly", bMonotone[PhiB]];
PhLo = bAtUp[PhiB, epD, 1]; PhInf = bAtUp[bPartY0[PhiB], epD, 1];
Print["  X1, X2 at (epD, 1): ", sci[st[X1B]], ", ", sci[st[X2B]], ";  PhiBar at the lower end ", sci[PhLo], ", upper end ", sci[PhInf]];
chk["B6: PhiBar <= 1/4 on o >= -8 for all t >= tD (value at (epD, 1))", PhLo <= 1/4];
Print["  PhiBar = ", Normal[PhiB] /. Rule[k_, c_] :> {k, N[c, 8]}];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B7  validity at the range ends (t = tD) and compact forms"];
valTab = {
   {"|x| = |T3/lambda| (q)", qbar, 1/8}, {"|b1 - 1|", eB1, 1/8}, {"|iota|", iobar, 1/8}, {"|jota|", jbar, 1/8},
   {"|E0/bf| (p0 != 0)", cd["E0F"], 1/2}, {"A-map (2|A|^2 + |p1|^2/(8|p0|))/ep^16 vs RA", cd["SA"], RAprop}, {"A-map Lipschitz", cd["LA"], 1/2},
   {"|gam| + eQ (Q(gam) != 0)", bAdd[cd["gb"], cd["eQ"]], 1/2}, {"eQ' (S' != 0)", cd["eQd"], 1/2}, {"|c2|", cd["c2b"], 1/10}, {"|S - 1|", cd["sS"], 1/8},
   {"X1 = |c1|/min|u|", X1B, 1/2}, {"X2 = |c2| max|u|", X2B, 1/2}, {"Theta", ThetaB, 1/3}, {"PhiBar", PhiB, 1/4}};
valOut = Table[{v[[1]], bAtUp[v[[2]], epD, 1], bAtUp[bPartY0[v[[2]]], epD, 1], v[[3]]}, {v, valTab}];
Do[Print["  ", StringPadRight[v[[1]], 46], " lower end o = -8: ", StringPadRight[sci[v[[2]]], 14], " upper end o = oo: ", StringPadRight[sci[v[[3]]], 14], " threshold ", v[[4]]], {v, valOut}];
chk["B7: every validity quantity is at most its threshold at the lower end (its maximum over o >= -8, t >= tD)", AllTrue[valOut, #[[2]] <= #[[4]] &]];
(* compact forms: Theta <= K0 delta^4 + K1 delta^8/y; PhiBar <= F0 delta^4 + F1 delta^4 y^(-1/3) + F3 delta^8 y^(-3/4) + F2 delta^8/y  (y >= delta^8) *)
compactTheta = Module[{K0 = 0, K1 = 0, ok = True},
   Do[Module[{kE = t[[1, 1]], kY = t[[1, 2]], c = t[[2]]},
      Which[kY == 0 && kE >= 8, K0 += c upPow[epD, kE - 8], kY >= 1 && kE >= 0, K1 += c upPow[epD, kE], True, ok = False]], {t, Normal[ThetaB]}];
   <|"K0" -> rndUp[K0, 10], "K1" -> rndUp[K1, 10], "ok" -> ok|>];
chk["B7: compact Theta: every term of Theta is c ep^k (k >= 8) or c ep^k yh^m (m >= 1), so Theta <= K0 delta^4 + K1 delta^8/y with K0 = " <> ToString[N[compactTheta["K0"], 8]] <>
   ", K1 = " <> ToString[N[compactTheta["K1"], 8]], compactTheta["ok"]];
compactPhi = Module[{F0 = 0, F1 = 0, F2 = 0, F3 = 0, ok = True},
   Do[Module[{kE = t[[1, 1]], kY = t[[1, 2]], c = t[[2]]},
      Which[kY == 0 && kE >= 8, F0 += c upPow[epD, kE - 8], kY == 1/3 && kE >= 8/3, F1 += c upPow[epD, kE - 8/3], 3/4 <= kY < 1 && kE >= 4, F3 += c upPow[epD, kE - 4],
       kY >= 1 && kE >= 0, F2 += c upPow[epD, kE], True, ok = False]], {t, Normal[PhiB]}];
   <|"F0" -> rndUp[F0, 10], "F1" -> rndUp[F1, 10], "F2" -> rndUp[F2, 10], "F3" -> rndUp[F3, 10], "ok" -> ok|>];
chk["B7: compact PhiBar: PhiBar <= F0 delta^4 + F1 delta^4 y^(-1/3) + F3 delta^8 y^(-3/4) + F2 delta^8/y (every term classified)", compactPhi["ok"]];
Print["  compact Theta: K0 = ", N[compactTheta["K0"], 8], ", K1 = ", N[compactTheta["K1"], 8], ";  compact PhiBar: F0 = ", N[compactPhi["F0"], 8], ", F1 = ", N[compactPhi["F1"], 8],
  ", F3 = ", N[compactPhi["F3"], 8], ", F2 = ", N[compactPhi["F2"], 8]];
(* Theta at sample offsets at t = tD (yh = e^{-(8 + o) tD}, rational upper bounds) *)
Module[{os = {-8, oC, -63/8, -31/4, -15/2, -7, -6, -4, -2, 0}},
  Print["  Theta at t = tD and offsets o = ", os, ":  ", sci /@ Table[bAtUp[ThetaB, epD, expBounds[-(8 + o) tD][[2]]], {o, os}]];
  Print["  PhiBar at t = tD and the same offsets:  ", sci /@ Table[bAtUp[PhiB, epD, expBounds[-(8 + o) tD][[2]]], {o, os}]]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B8  certified LOWER bounds: the lower end o = -8 is sharp and no wider range exists"];
(* |al2| >= ep^8 (1 - eB2)/(1 + eB1)^2, |bf| <= y (1 + q)/(1 - eB1)^4: |iota| >= (|al2|^2 - 3|al3|)/(12 |bf|) >= yh kIota, with (all factors at their worst value epD)
   kIota := [(1 - eB2st)^2/(1 + eB1st)^4 - 3 epD^6 (1 + eB3st) CB1^3] / (12 (1 + qst) CB1^4)  (qst bounds q on the region considered) *)
kIota[qs_] := ((1 - eB2st)^2/(1 + eB1st)^4 - 3 epD^6 (1 + eB3st) CB1^3)/(12 (1 + qs) CB1^4);
gLow[z_] := z - z^2/(2 (1 - z));                      (* |log(1 + w)| >= gLow(|w|), gLow increasing on [0, 1/4] *)
restAt[yv_] := bAtUp[UpsB[qbar], epD, yv] + 4 bAtUp[UpsB[eB1], epD, yv] + 2 bAtUp[UpsB[jbar], epD, yv];   (* >= |log(1+x)| + 4|log b1| + 2|log(1 - jota)| *)
kI1 = kIota[KT epD^24];
thLo = 3 gLow[kI1] - restAt[1];
Print["  o = -8 (every t >= tD, every arg lambda): |iota| >= ", sci[kI1], ", |theta| >= 3 gLow(|iota|) - (rest) >= ", sci[thLo], "  (majorant Theta = ", sci[ThLo], ", ratio ", N[thLo/ThLo, 4], ")"];
chk["B8: at o = -8, |theta| >= thetaLo > 1/5 for every t >= tD and every lambda with |lambda| = ep^16 (gLow increasing on [0, 1/4], |iota| <= 1/8)",
  thLo > 1/5 && kI1 <= st[iobar] && st[iobar] <= 1/4];
(* below o = -8: o = -8 - eta, yh = e^{eta t} > 1; the base (B1) holds for o >= -12.  log|lamEx/lambda| = log|1 + x| - 4 log|b1| + 3 log|1 + iota| - 2 log|1 - jota|
   (exact identity), so |Re theta| >= 3 log(|iota| - 1) - [Ups(q) + 4 Ups(eB1) + 2 Ups(jota)] whenever |iota| > 1 (any branch of theta). *)
Module[{eta = 1/16, tt = 64, yv, kI, qs, rest, Z, rhs, jAt},
  yv = expBounds[eta tt][[2]];                       (* yh = e^4, upper bound (for the upper-bounded rest terms) *)
  qs = KT epD^24 yv;
  kI = kIota[qs] expBounds[eta tt][[1]];             (* |iota| >= yh kIota >= e^4_lower kIota *)
  (* jota-bar at yh = yv > 1: invF there carries 1/(1 - KT ep^24 yv) instead of Cq3 = 1/(1 - KT epD^24): rescale the 1/bf part *)
  jAt = (8/3) st[abar] + bAtUp[jpp, epD, yv] (1 - KT epD^24)/(1 - KT epD^24 yv);
  rest = bAtUp[qbar, epD, yv]/(1 - bAtUp[qbar, epD, yv]) + 4 eB1st/(1 - eB1st) + 2 jAt/(1 - jAt);
  Z = kI - 1;
  rhs = expBounds[1/3 + rest][[2]];
  Print["  o = -8 - 1/16, t = 64: |iota| >= ", sci[kI], ", rest <= ", sci[rest], ";  certified: (|iota| - 1)^3 >= ", sci[Z^3], " > e^(1/3 + rest) <= ", sci[rhs]];
  chk["B8: at o = -8 - 1/16 and t = 64 (and, as yh = e^{t/16} grows, for every t >= 64): |theta| >= |Re theta| > 1/3 for every branch -- the t-independent bound fails below -8",
   Z > 0 && Z^3 > rhs];
  chk["B8: the base of B1 covers these points (o = -8 - 1/16 >= -12)", -8 - eta >= -12]];
Print["  For every fixed o < -8 (o >= -12): |Re theta| >= 3 log(kIota e^{(-8 - o) t} - 1) - C -> oo as t -> oo; at o = -8 exactly |iota| ~ 1/12 for every t (lamEx/lambda ~ (1 + iota)^3)."];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B9  Cauchy bounds (radius 1/2 in log lambda) on o >= oC = -8 + 1/(2 tD)"];
chk["B9: for t >= tD a disc of radius 1/2 in log lambda changes the offset by at most 1/(2t) <= 1/(2 tD) = oC + 8, so about every point of [oC, oo) it stays in [-8, oo), where theta, A, c1, c2, S are single-valued holomorphic and bounded as above",
  1/(2 tD) == oC + 8];
Module[{yhR = expBounds[-1/2][[2]]},
  (* about a point with yh0 = e^{-(8 + o0) t}, o0 >= oC, the disc has yh <= yh0 e^{1/2} <= e^{-t/(2 tD) + 1/2} <= 1 for t >= tD (exponent arithmetic); at o0 = oC, t = tD: yh0 = e^{-1/2} *)
  Print["  at the lower end o = oC = ", oC, " (t = tD, yh = e^{-1/2}): Theta = ", sci[bAtUp[ThetaB, epD, yhR]], ";  on its Cauchy disc (yh <= 1) Theta <= ", sci[ThLo],
   ", so |d theta/d log lambda| <= ", sci[2 ThLo]];
  chk["B9: on [oC, oo), t >= tD: the Cauchy disc has yh <= e^{-t/(2 tD) + 1/2} <= 1 (as -(oC + 8) tD + 1/2 <= 0), so |d^k theta/d(log lambda)^k| <= k! 2^k Theta(ep, e^{1/2} yh0) <= k! 2^k Theta(epD, 1); first derivative <= " <> sci[2 ThLo] <> " < 1",
   -(oC + 8) tD + 1/2 <= 0 && 2 ThLo < 1]];
(* the arm has a multiple root at exactly ONE point of |lambda| >= ep^16 (for each t >= tD): J = -27 bf (1 - jota) != 0, so a multiple root <=> lamEx = -27/256
   <=> lambda e^theta = -27/256.  (i) |lambda| <= yA: |lambda e^theta| <= yA e^Theta* < 27/256; (ii) |lambda| >= yA, |lambda + 27/256| >= 1/25:
   |lambda e^theta + 27/256| >= |lambda + 27/256| - |lambda| (e^Theta_b - 1) > 0; (iii) on |lambda + 27/256| = 1/25, Rouche against lambda + 27/256:
   |lambda| (e^Theta_c - 1) < 1/25, so exactly one zero in the disc.  It is the p6 critical value of LR7C1 (the chart maps it to the model double root 3/4). *)
Module[{yA = 2/25, Thb, Thc, db, dc},
  Thb = bAtUp[ThetaB, epD, epD^16/yA]; Thc = bAtUp[ThetaB, epD, epD^16 6400/419];
  db = expBounds[Thb][[2]] - 1; dc = expBounds[Thc][[2]] - 1;
  Print["  multiple roots: yA e^Theta* = ", sci[yA eTh], " < 27/256 = ", sci[27/256], ";  e^Theta - 1 <= ", sci[db], " on |lambda| >= yA, <= ", sci[dc], " on |lambda + 27/256| = 1/25"];
  chk["B9: on |lambda| >= ep^16 the arm has a multiple root at exactly one lambda (lamEx = -27/256 has exactly one solution, by (i) |lambda e^theta| < 27/256 for |lambda| <= 2/25, (ii) no zero outside |lambda + 27/256| < 1/25, (iii) Rouche on its boundary): the p6 critical value lambda*",
   yA eTh < 27/256 && db < 1/25 && db < 1 - 27/256 && (27/256 + 1/25) dc < 1/25 && 419/6400 >= epD^16]];
Print["  Phi_ij is holomorphic in (lambda, u) on the model curve; as a function of lambda it is holomorphic on every disc that avoids the p6 critical value lambda*"];
Print["  (the only point of o >= -8 where the model has a multiple root: lamEx = -27/256 forces |lambda| in (27/256) e^{+-Theta}, Theta ~ 1e-13 there); on such discs the"];
Print["  Cauchy bounds hold with PhiBar; near lambda*, dPhi_ij = sum_k (dPhi/du_k) u_k w_k dlog lam + (dPhi/dc1) dc1 + (dPhi/dc2) dc2 with |dPhi/du_k| u_k <= Ups-type bounds in X1, X2."];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B10  consistency with LR7C1/c1-a3 near the corner"];
(* (a) the c1a3-e polydisc (t >= 5, |lambda + 27/256| <= 1/25) has base radii (K, n) below; for ep <= epD they are <= ours, so its fixed point lies in our polydisc
       and, by uniqueness (B1), it is our fixed point (its nh is then automatically within r_nh). *)
radE = {{1527516121/25000000, 46}, {1400000429/100000000, 24}, {1409497351/100000000, 30}, {402713531/25000000, 44}, {6151510307/100000000, 60}, {800000943/50000000, 46}};
chk["B10: the base radii of c1a3-e are <= ours for every ep <= epD (n_e >= n_ours and K_e epD^(n_e - n_ours) <= K_ours): the fibre point of c1a3-e (and of the wall map c1a3-b) is ours",
  AllTrue[Table[radE[[j, 2]] >= radB[[j, 2]] && radE[[j, 1]] epD^(radE[[j, 2]] - radB[[j, 2]]) <= radB[[j, 1]], {j, 6}], TrueQ]];
(* (b) on |lambda + 27/256| <= 1/25: y >= 27/256 - 1/25, yh <= ep^16/(27/256 - 1/25) <= epD^16 (256*25/(27*25 - 256)): our chart lies in the box of c1a3-d *)
Module[{yhC = epD^16 6400/419, boxD = {2661405/10^8, 101734/10^8, 2225345/10^8, 884699/10^8}, sS, c1, c2, lamPlusBf},
  sS = bAtUp[cd["sS"], epD, yhC]; c1 = bAtUp[cd["c1b"], epD, yhC]; c2 = bAtUp[cd["c2b"], epD, yhC];
  (* |lam + bf| = |bf| |(1 + iota)^3/(1 - jota)^2 - 1| <= fHi ((1 + iota)^3/(1 - jota)^2 - 1), fHi <= (27/256 + 1/25)(1 + q) CB1^4 *)
  lamPlusBf = (27/256 + 1/25) (1 + KT epD^24) CB1^4 ((1 + bAtUp[iobar, epD, yhC])^3/(1 - bAtUp[jbar, epD, yhC])^2 - 1);
  Print["  on |lambda + 27/256| <= 1/25: |S - 1| <= ", sci[sS], ", |c1| <= ", sci[c1], ", |c2| <= ", sci[c2], ", |lam + bf| <= ", sci[lamPlusBf], "  (c1a3-d box ", N[boxD, 6], ")"];
  chk["B10: near the corner our chart lies in the box of c1a3-d, where that chart is unique: it is the chart of LR7/a1 (d5) and LR7C1", sS <= boxD[[1]] && c1 <= boxD[[2]] && c2 <= boxD[[3]] && lamPlusBf <= boxD[[4]]]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["B11  controls"];
ctrl["B11 (wrong first correction): if also |theta - Q6| <= Theta2, then (1/3)|Q6| <= 2 Theta2; but at large y and t = tD, (1/3) epLo^8 > 2 Theta2(epD, 0): the first correction Q6 (c = -Q6) is excluded",
  (1/3) epLo^8 > 2 Th2Inf];
ctrl["B11 (majorant term dropped): Theta without the term 3 Ups(iota) is BELOW the certified lower bound of |theta| at o = -8 (so it is not a majorant)",
  bAtUp[bAdd[UpsB[qbar], bScale[UpsB[eB1], 4], bScale[UpsB[jbar], 2]], epD, 1] < thLo];
ctrl["B11 (range end moved past): with the lower end at o = -8 - 1/16 the validity check |iota| <= 1/8 FAILS at t = 64 (yh = e^4: the iota majorant exceeds 1/8; B8 shows the true |theta| > 1/3 there)",
  ! (bAtUp[iobar, epD, expBounds[4][[1]]] (1 - KT epD^24)/(1 - KT epD^24 expBounds[4][[2]]) <= 1/8)];
ctrl["B11 (range end moved past): Theta evaluated at o = -8 - 1/16, t = 64 (yh = e^4) exceeds 1/3: the t-independent bound cannot be certified on [-8 - 1/16, oo)",
  ! (bAtUp[ThetaB, epD, expBounds[4][[1]]] <= 1/3)];
Module[{cdS = chartData[RAprop/4]},
  ctrl["B11: the A-disc radius divided by 4: the A self-map inequality FAILS", ! (st[cdS["SA"]] <= RAprop/4)]];
Module[{RAdrop = rndUp[st[bShiftE[bScale[bPow[cd["Ab"], 2], 2], -16]], 8]},
  ctrl["B11 (majorant term dropped): the A-radius computed without the term |p1|^2/(8|p0|) is too small: the true A-map bound exceeds it", st[cd["SA"]] > RAdrop]];
Module[{radW = ReplacePart[radB, 2 -> {radB[[2, 1]]/4, radB[[2, 2]]}], MjW},
  MjW = baseMaj[radW][[1]];
  ctrl["B11: the A2 base radius divided by 4: the base self-map inequality FAILS", ! (epMin[MjW[[2]]] >= radW[[2, 2]] && epBound[MjW[[2]], radW[[2, 2]], epD] <= radW[[2, 1]])]];

(* ---------------------------------------------------------------------------------------------------------------------------------- *)
section["the data file"];
toYD[a_Association] := Function[Evaluate[{Global`y, Global`delta}], Evaluate[Total[KeyValueMap[#2 Global`delta^(#1[[1]]/2) (Global`delta^8/Global`y)^#1[[2]] &, a]]]];
outFile = d3Dir <> "/data/" <> If[tD == 8, "local-p6.m", "local-p6-t" <> ToString[tD] <> ".m"];
Global`pkgPut[<|"corner" -> "p6", "label" -> "1'", "model" -> "A3: v^4 - v^3 - lambda = 0, lambda* = -27/256", "tD" -> tD, "epD" -> epD,
   "range" -> <|"pointwise" -> {-8, Infinity}, "cauchy" -> {oC, Infinity}, "base" -> {-12, Infinity},
     "meaning" -> "offsets o = L - 122 (levels L = 114 and 114 + 1/16 at the lower ends); y = |lambda| = |Lambda/kappa_p| = e^{o t}; the pointwise bounds hold for y >= delta^8, the Cauchy bounds for y >= delta^8 e^{t/16}; the base contraction holds for y >= delta^12"|>,
   "Theta" -> toYD[ThetaB], "ThetaCompact" -> Function[Evaluate[{Global`y, Global`delta}], Evaluate[compactTheta["K0"] Global`delta^4 + compactTheta["K1"] Global`delta^8/Global`y]],
   "ThetaSharp" -> toYD[Theta2B], "ThetaSharpNote" -> "|theta_p6 - (4/3) Q6| <= ThetaSharp(y, delta); its y-free part is O(delta^7)",
   "thetaBound" -> ThStar, "thetaBoundNote" -> "sup |theta_p6| over o >= -8, t >= tD (value of Theta at o = -8, t = tD); Theta(lower) + Theta(upper) <= 1/3",
   "PhiBar" -> toYD[PhiB], "PhiBarCompact" -> Function[Evaluate[{Global`y, Global`delta}], Evaluate[compactPhi["F0"] Global`delta^4 + compactPhi["F1"] Global`delta^4 Global`y^(-1/3) +
        compactPhi["F3"] Global`delta^8 Global`y^(-3/4) + compactPhi["F2"] Global`delta^8/Global`y]],
   "phiBound" -> rndUp[PhLo, 8], "phiNote" -> "|Phi_ij| <= PhiBar for every pair, Phi_gamma = a456 Phi_12 + b456 Phi_23 + c456 Phi_34, |Phi_gamma| <= (|a456| + |b456| + |c456|) PhiBar",
   "chart" -> <|"A" -> "the Hessian root of P in |A - al2/3| <= RA delta^8", "RA" -> RAprop, "gamma" -> toYD[cd["gb"]], "c2" -> toYD[cd["c2b"]], "c1" -> toYD[cd["c1b"]],
     "Sminus1" -> toYD[cd["sS"]], "formulas" -> "gam = -p1/(4 p0), S' = -Q'(gam)/Q(gam), c2 = gam S', S = S' + A c2, c1 = A/S, lam = -p0/(S'^4 Q(gam)) = lamEx; f_i = b1 M(u_i), M(u) = S (u + c1)/(1 + c2 u)"|>,
   "validity" -> (Association @@ Table[v[[1]] -> <|"lowerEnd" -> v[[2]], "upperEnd" -> v[[3]], "threshold" -> v[[4]]|>, {v, valOut}]),
   "lowerBounds" -> <|"thetaAtLowerEnd" -> thLo, "note" -> "|theta| >= thetaAtLowerEnd at o = -8 for every t >= tD and every arg lambda; |theta| > 1/3 at o = -8 - 1/16 for t >= 64"|>,
   "cauchyRadius" -> 1/2, "cauchyNote" -> "on o >= -8 + 1/(2 tD) (= -127/16 for tD = 8), t >= tD: |d^k theta/d(log lambda)^k| <= k! 2^k Theta(y e^{-1/2}, delta); same for A, c1, c2, S with their majorants; Phi_ij on discs avoiding the p6 critical value",
   "base" -> <|"radii" -> radB, "KT" -> KT, "KU" -> KU, "lipschitz" -> baseLip, "region" -> "|lambda| >= delta^12 (o >= -12)"|>,
   "scripts" -> {"d3a3-lib.wl", "d3a3-a.wls", "d3a3-b.wls", "d3a3-c.wls", "d3a3-d.wls (sanity)"},
   "note" -> "agent d3-a3 (workflow 4, 7 Oct 2026): local bounds of the A3 chart (d5) at p6. Theta, ThetaSharp, PhiBar and the chart bounds are functions of (y, delta), non-decreasing in delta at fixed offset and non-increasing in y (b-polys in ep = delta^(1/2), yh = delta^8/y with non-negative coefficients and exponents). Exact rational coefficients."|>, outFile];
chk["the data file was written", Global`pkgFileExistsQ[outFile]];
Print["  wrote ", outFile, "  (", Global`pkgFileByteCount[outFile], " bytes)"];

summaryExit[];
