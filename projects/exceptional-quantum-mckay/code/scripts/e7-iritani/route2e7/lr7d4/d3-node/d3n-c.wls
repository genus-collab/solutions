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
(* d3n-c.wls [t] -- agent d3-node: NUMERICAL SANITY of the stored bounds (data/local-C.m, data/local-base.m) against the exact fibre at
   X = X(t).  NOT PART OF THE PROOF (the proof is d3n-a, d3n-b); it tests that the stored expressions bound the true quantities, that the
   bounds are not vacuous, and that controls (a wrong model, a wrong reference, dropped majorant terms) are violated.
   The fibre point at a given w3 = W is computed at 60 digits from the exact Levi equations: the base fixed point u = sigma - R(u, 1/W), then
   the arm fixed points w2, w1 (cubic), w4, w5, w6 (quartic), w7.  It is then VERIFIED INDEPENDENTLY by the orbit sums: with these
   w = (w1, .., w7), S_i(Q, w) = sum over W(omega_i) of Q^(omega_i - omega) w^(Cart.omega) must equal sigma_i for i != 3 (relative to the sum of
   the moduli of the terms), and lambda_C = sigma_3 - S_3(Q, w) must equal sigma_3 - W - R_3(u, 1/W).
   Compared (ratio actual/bound must be <= 1 at every sample; NON-VACUITY, fixed in advance: max ratio >= 1/10 for Delta, L, |a2 - sigma2|,
   |v2 - 1|, |w3 + lambda_C|):
     chart samples |W| log-spaced on [c1 ep, c2/delta], 4 phases: |u_j - sigma_j| (Mmaj), |Delta_C| (DeltaBar), |L - L0| (LBar), |v_j - 1|
       (x_j), the A1 parameters of the arms (E2&E1, E4&E5, p7);
     upper root samples |lambda_C| in {2, 3, 4, 10, e^{t/4}, e^{t/2}, e^{3t/4}, e^t, e^{2t}, e^{5t}}, 3 phases: |w3 + lambda_C| <= nu(|lambda_C|),
       |dlog w3/dlog lambda_C - 1| <= Dw(|lambda_C|) and <= Kw/|lambda_C| (|lambda_C| >= 4);
     wall points zeta_pm (iteration zeta -> pm e^{L(r zeta)/2}): |zeta_pm -+ 1| <= eta, and dlambda_C/dw3 = 0 there (the wall points are the
       critical points of the node), lambda_C(zeta_pm) against (1 -+ r)^2 (1 + c_-+) (residual O(ep^5));
     the C model tail: |lambda| |w_C - 2| <= 67/25 for |lambda| >= 4.
   CONTROLS (each must be violated at >= 1 sample): Delta_C of the model without + Q3; L with the reference 0; DeltaBar without the grade-one
   term; the majorant of |a2 - sigma2| without the grade-one term of R_2; |w3 + lambda_C| <= 1 (nu0 = 1).
   STABILITY: 4 chart samples re-solved at 90 digits; every compared quantity must agree to relative 1e-20. *)
myDir = DirectoryName[First[$ScriptCommandLine]];
Global`pkgGet[myDir <> "d3n-lib.wl"];
tt = ToExpression[$ScriptCommandLine[[2]]];
Print["d3n-c.wls   ", DateString[], "   t = ", tt, "   (numerical sanity, not part of the proof)"];
cdat = Global`pkgGet[myDir <> "data/local-C.m"]; bdat = Global`pkgGet[myDir <> "data/local-base.m"];
Print["  bounds from data/local-C.m and data/local-base.m (tD = ", cdat["tD"], ")"];
c1 = cdat["range"]["c1"]; c2 = cdat["range"]["c2"];
rhoB = bdat["rho"];
M3restSym = majSym[Expand[RW[[3]] - Qv[3] aS[2] bS[3] gS wv]] /. rh -> rhoB;
sdev3pSym = qMajSym[sig7[[3]] - 1 - Qv[3]];
M2dropSym = majSym[Expand[RW[[2]] - Qv[2] Qv[3] aS[1] bS[3] gS wv]] /. rh -> rhoB;
orbA = Table[(fw7[[i]] - #) & /@ orbs7[[i]], {i, 7}];
orbB = Table[(Cart7 . #) & /@ orbs7[[i]], {i, 7}];

ctx[pr_] := ctx[pr] = Module[{x, Qn, sg, Rn},
   x = SetPrecision[-2 Pi I marks7/48 + tt dd7, pr + 20];
   Qn = Exp[-x];
   sg = sig7 /. Thread[QQ -> Qn];
   Rn = Table[Expand[RW[[i]] /. Thread[QQ -> Qn]], {i, 7}];
   <|"pr" -> pr, "x" -> x, "Q" -> Qn, "r" -> Exp[-x[[3]]/2], "sig" -> sg, "R" -> Rn, "ep" -> N[Exp[-tt/2], pr + 20]|>];
tol[c_] := 10^-(c["pr"] - 8);
fixIt[f_, x0_, c_] := Module[{x = x0, xn, it = 0}, While[it < 400, xn = f[x]; If[Max[Abs[Flatten[{xn - x}]]] < tol[c] Max[1, Max[Abs[Flatten[{x}]]]], x = xn; Break[]]; x = xn; it++]; x];
baseFix[c_, W_] := Module[{Rb, sb = c["sig"][[baseIdx]]},
   Rb = c["R"][[baseIdx]];
   fixIt[Function[u, sb - (Rb /. Thread[baseSyms -> u] /. wv -> 1/W)], ConstantArray[SetPrecision[1, c["pr"] + 10], 6], c]];
armFix[c_, u_, W_] := Module[{a1, a2, b3, b2, b1, g, Q = c["Q"], w1, w2, w4, w5, w6, w7, f4},
   {a1, a2, b3, b2, b1, g} = u;
   w2 = fixIt[Function[v, a2 - Q[[2]] W a1/v + Q[[1]] Q[[2]]^2 W^2/v^2], a2, c];
   w1 = fixIt[Function[v, a1 - Q[[1]] w2/v - Q[[1]] Q[[2]] W/w2], a1, c];
   w4 = fixIt[Function[v, b3 - Q[[4]] b2 W/v + Q[[4]]^2 Q[[5]] b1 W^2/v^2 - Q[[4]]^3 Q[[5]]^2 Q[[6]] W^3/v^3], b3, c];
   f4 = Q[[4]] Q[[5]] Q[[6]] W/w4;
   w5 = fixIt[Function[v, b2 - Q[[4]] Q[[5]] W (b1 - f4)/w4 - Q[[5]] w4 (b1 - f4)/v + Q[[6]] Q[[5]]^2 w4^2/v^2], b2, c];
   w6 = fixIt[Function[v, b1 - Q[[6]] w5/v - Q[[5]] Q[[6]] w4/w5 - Q[[4]] Q[[5]] Q[[6]] W/w4], b1, c];
   w7 = fixIt[Function[v, g - Q[[7]] W/v], g, c];
   {w1, w2, W, w4, w5, w6, w7}];
orbitCheck[c_, w_] := Module[{lw = Log[w], lq = -c["x"], terms, S, res},
   S = Table[terms = Exp[orbA[[i]] . lq + orbB[[i]] . lw]; {Total[terms], Total[Abs[terms]]}, {i, 7}];
   res = Max[Table[Abs[S[[i, 1]] - c["sig"][[i]]]/S[[i, 2]], {i, {1, 2, 4, 5, 6, 7}}]];
   <|"res" -> res, "lamOrb" -> c["sig"][[3]] - S[[3, 1]]|>];
lamLevi[c_, u_, W_] := c["sig"][[3]] - W - (c["R"][[3]] /. Thread[baseSyms -> u] /. wv -> 1/W);
bnd[e_, c_, z_] := N[e /. {zz -> z, ep -> c["ep"]}, 30];
bndY[e_, c_, Y_] := N[e /. {YY -> Y, ep -> c["ep"]}, 30];
cmp[a_, b_] := {N[Abs[a], 30], b};   (* {actual, bound} *)
xs = cdat["Theta"]["x"]; A1p = cdat["Theta"]["armA1parameters"];
chartSample[c_, W_] := Module[{u, w, oc, lam, lamO, Q = c["Q"], sg = c["sig"], z = Abs[W], out = <||>, Del, Lz, e2, e3, f3, f4, mod},
   u = baseFix[c, W]; w = armFix[c, u, W];
   oc = orbitCheck[c, w]; lam = lamLevi[c, u, W]; lamO = oc["lamOrb"];
   out["orbitRes"] = oc["res"]; out["lamAgree"] = Abs[lam - lamO]/Abs[lam];
   Do[out["u" <> baseNames[[j]]] = cmp[u[[j]] - sg[[baseIdx[[j]]]], bndY[bdat["Mmaj"][[j]], c, 1/z]], {j, 6}];
   mod = (1 - W) (1 - Q[[3]]/W);
   Del = lam - mod;
   out["Delta"] = cmp[Del, bnd[cdat["Theta"]["DeltaBar"], c, z]];
   Lz = Log[w[[2]] w[[4]] w[[7]]/(sg[[2]] sg[[4]] sg[[7]])];
   out["L"] = cmp[Lz, bnd[cdat["Theta"]["LBar"], c, z]];
   out["v1"] = cmp[w[[1]]/u[[1]] - 1, bnd[xs["v1"], c, z]]; out["v2"] = cmp[w[[2]]/u[[2]] - 1, bnd[xs["v2"], c, z]];
   out["v4"] = cmp[w[[4]]/u[[3]] - 1, bnd[xs["v4"], c, z]]; out["v5"] = cmp[w[[5]]/u[[4]] - 1, bnd[xs["v5"], c, z]];
   out["v6"] = cmp[w[[6]]/u[[5]] - 1, bnd[xs["v6"], c, z]]; out["v7"] = cmp[w[[7]]/u[[6]] - 1, bnd[xs["v7"], c, z]];
   e2 = Q[[1]] w[[2]]/w[[1]]; e3 = Q[[1]] Q[[2]] W/w[[2]];
   out["lamE21"] = cmp[-e2 e3/(e2 + e3)^2, bnd[A1p["E2&E1 |lamEx|"], c, z]];
   f3 = Q[[6]] Q[[5]] w[[4]]/w[[5]]; f4 = Q[[6]] Q[[5]] Q[[4]] W/w[[4]];
   out["lamE45"] = cmp[-f3 f4/(f3 + f4)^2, bnd[A1p["E4&E5 |lamEx|"], c, z]];
   out["lamP7"] = cmp[-w[[7]] (Q[[7]] W/w[[7]])/(w[[7]] + Q[[7]] W/w[[7]])^2, bnd[A1p["p7 |lamEx|"], c, z]];
   (* controls *)
   out["ctl-model"] = cmp[Del + Q[[3]], bnd[cdat["Theta"]["DeltaBar"], c, z]];
   out["ctl-L0"] = cmp[Lz + Log[sg[[2]] sg[[4]] sg[[7]]], bnd[cdat["Theta"]["LBar"], c, z]];
   out["ctl-DeltaDrop"] = cmp[Del, N[(sdev3pSym + (M3restSym /. YY -> 1/zz)) /. {zz -> z, ep -> c["ep"]}, 30]];
   out["ctl-a2Drop"] = cmp[u[[2]] - sg[[2]], bndY[M2dropSym, c, 1/z]];
   out];
upperSample[c_, lamC_] := Module[{W, u, h = SetPrecision[10^-22, c["pr"]], W1, dl, absL = Abs[lamC], out = <||>, nu},
   W = fixIt[Function[Z, c["sig"][[3]] - lamC - (c["R"][[3]] /. Thread[baseSyms -> baseFix[c, Z]] /. wv -> 1/Z)], -lamC, c];
   nu = N[bdat["upperRoot"]["nuOf"] /. {LL -> absL, ep -> c["ep"]}, 30];
   out["nu"] = cmp[W + lamC, nu];
   out["ctl-nu0"] = cmp[W + lamC, 1];
   W1 = fixIt[Function[Z, c["sig"][[3]] - lamC (1 + h) - (c["R"][[3]] /. Thread[baseSyms -> baseFix[c, Z]] /. wv -> 1/Z)], W, c];
   dl = (Log[W1/W])/Log[1 + h];
   If[absL >= 2, Module[{q, p, M3 = bdat["M3"], nu0 = bdat["upperRoot"]["nu0"], Dw},
      q = nu/absL; p = N[2 (M3 /. {YY -> 2/(absL - nu0), ep -> c["ep"]})/(absL - nu0), 30];
      Dw = (q + p + q p)/((1 - q) (1 - p));
      out["Dw"] = cmp[dl - 1, Dw]]];
   If[absL >= 4, out["Kw"] = cmp[dl - 1, bdat["upperRoot"]["Kw"]/absL]];
   out["W"] = W; out];
wallPoint[c_, sgn_] := Module[{zeta, Lof, W, u, w, lam, h, dlam, rr = c["r"]},
   Lof[zz0_] := Module[{uu = baseFix[c, rr zz0], ww}, ww = armFix[c, uu, rr zz0]; Log[ww[[2]] ww[[4]] ww[[7]]]];
   zeta = fixIt[Function[z0, sgn Exp[Lof[z0]/2]], SetPrecision[sgn, c["pr"] + 10], c];
   W = rr zeta;
   h = SetPrecision[10^-24, c["pr"]] W;
   dlam = (lamLevi[c, baseFix[c, W + h], W + h] - lamLevi[c, baseFix[c, W - h], W - h])/(2 h);
   u = baseFix[c, W]; lam = lamLevi[c, u, W];
   <|"zeta" -> zeta, "dist" -> Abs[zeta - sgn], "dlam" -> Abs[dlam], "lam" -> lam,
     "rel" -> Abs[lam/((1 - sgn rr)^2 (1 - sgn rr (c["Q"][[2]] + c["Q"][[4]] + c["Q"][[7]]))) - 1]|>];

c0 = ctx[60]; c1x = ctx[90];
epv = c0["ep"];
zGrid = Table[c1 epv (c2/(c1 epv^3))^(k/12), {k, 0, 12}];
phases = {Pi/8, 5 Pi/8, 9 Pi/8, -Pi/3};
T0 = AbsoluteTime[];
chart = Flatten[Table[chartSample[c0, z Exp[I ph]], {z, zGrid}, {ph, phases}]];
Print["  chart samples: ", Length[chart], "   [", Round[AbsoluteTime[] - T0], " s]"];
upper = Flatten[Table[upperSample[c0, L Exp[I ph]], {L, {2, 3, 4, 10, Exp[tt/4], Exp[tt/2], Exp[3 tt/4], Exp[tt], Exp[2 tt], Exp[5 tt]}}, {ph, {3/10, 2, -5/2}}]];
Print["  upper-root samples: ", Length[upper], "   [", Round[AbsoluteTime[] - T0], " s]"];
walls = {wallPoint[c0, 1], wallPoint[c0, -1]};
Print["  wall points   [", Round[AbsoluteTime[] - T0], " s]"];

section["results at t = " <> ToString[tt]];
okOrbit = Max[#["orbitRes"] & /@ chart]; okLam = Max[#["lamAgree"] & /@ chart];
Print["  orbit-sum residuals (i != 3, relative to the sum of moduli): max ", sci[okOrbit], ";  lambda_C (Levi) vs (orbit sums): max relative ", sci[okLam]];
chk["t = " <> ToString[tt] <> ": every chart sample is a point of the fibre (orbit-sum residual < 1e-40) and lambda_C agrees with the orbit sums (< 1e-40)", okOrbit < 10^-40 && okLam < 10^-40];
nonVac = {"Delta", "L", "ua2", "v2"};
Do[Module[{v = Lookup[#, k, Nothing] & /@ chart, ratios, rm, isCtl = StringStartsQ[k, "ctl"]},
   ratios = (#[[1]]/#[[2]]) & /@ v;
   rm = Max[ratios];
   If[isCtl,
    ctrl["t = " <> ToString[tt] <> ": " <> k <> " violates its bound at " <> ToString[Count[ratios, _?(# > 1 &)]] <> " of " <> ToString[Length[v]] <> " chart samples", rm > 1],
    Print["  ", StringPadRight[k, 8], " max actual/bound = ", sci[rm], "  (actual ", sci[Min[v[[All, 1]]]], " .. ", sci[Max[v[[All, 1]]]], ")"];
    chk["t = " <> ToString[tt] <> ": " <> k <> ": actual <= bound at all " <> ToString[Length[v]] <> " chart samples", rm <= 1];
    If[MemberQ[nonVac, k], chk["t = " <> ToString[tt] <> ": " <> k <> ": non-vacuous (max ratio >= 1/10)", rm >= 1/10]]]],
  {k, {"ua1", "ua2", "ub3", "ub2", "ub1", "ug", "Delta", "L", "v1", "v2", "v4", "v5", "v6", "v7", "lamE21", "lamE45", "lamP7", "ctl-model", "ctl-L0", "ctl-DeltaDrop", "ctl-a2Drop"}}];
Do[Module[{v = Lookup[#, k, Nothing] & /@ upper, ratios, rm, isCtl = StringStartsQ[k, "ctl"]},
   ratios = (#[[1]]/#[[2]]) & /@ v; rm = Max[ratios];
   If[isCtl,
    ctrl["t = " <> ToString[tt] <> ": " <> k <> " (|w3 + lambda_C| <= 1) is violated at " <> ToString[Count[ratios, _?(# > 1 &)]] <> " of " <> ToString[Length[v]] <> " upper-root samples", rm > 1],
    Print["  ", StringPadRight[k, 8], " max actual/bound = ", sci[rm], "  over ", Length[v], " upper-root samples"];
    chk["t = " <> ToString[tt] <> ": upper root " <> k <> ": actual <= bound at all samples", rm <= 1];
    If[k === "nu", chk["t = " <> ToString[tt] <> ": upper root nu: non-vacuous (max ratio >= 1/10)", rm >= 1/10]]]], {k, {"nu", "Dw", "Kw", "ctl-nu0"}}];
Print["  wall points: |zeta_pm -+ 1| = ", sci /@ (#["dist"] & /@ walls), " (eta = ", sci[cdat["criticalPoints"]["eta"]], ");  |dlambda_C/dw3| there = ", sci /@ (#["dlam"] & /@ walls),
  ";  |lambda_C/((1 -+ r)^2 (1 + c)) - 1| = ", sci /@ (#["rel"] & /@ walls), " (ep^5 = ", sci[epv^5], ")"];
chk["t = " <> ToString[tt] <> ": wall points within eta of pm 1, critical (|dlambda_C/dw3| < 1e-30), and lambda_C(zeta_pm) = (1 -+ r)^2 (1 + c_-+) up to < 10 ep^5",
  AllTrue[walls, #["dist"] <= cdat["criticalPoints"]["eta"] && #["dlam"] < 10^-30 && #["rel"] < 10 epv^5 &]];
Print["  wall-point shift / (Keta e^{-t}) = ", N[(#["dist"] & /@ walls)/(cdat["criticalPoints"]["Keta"] epv^2), 6]];
chk["t = " <> ToString[tt] <> ": |zeta_pm -+ 1| <= Keta e^{-t}, and the ratio is >= 1/10 (non-vacuous)", AllTrue[walls, 1/10 <= #["dist"]/(cdat["criticalPoints"]["Keta"] epv^2) <= 1 &]];
(* the C model tail *)
Module[{q3 = c0["Q"][[3]], pts, rat},
  pts = Flatten[Table[L Exp[I ph], {L, {4, 5, 8, 20, 100}}, {ph, {0, 1/2, 2, Pi, -1}}]];
  rat = Table[Module[{s1 = 1 + q3 - lam, wr, wv0, D0},
      wr = (s1 + {1, -1} Sqrt[s1^2 - 4 q3])/2; wv0 = First[SortBy[wr, -Abs[#] &]];
      D0 = -wv0 + q3/wv0; Abs[lam] Abs[2 lam/D0 - 2]], {lam, pts}];
  Print["  C model tail: max |lambda| |w_C - 2| over ", Length[pts], " points with |lambda| >= 4: ", N[Max[rat], 8], " (bound 67/25 = 2.68)"];
  chk["t = " <> ToString[tt] <> ": C model tail |lambda| |w_C - 2| <= 67/25 at all sample points, and the max is >= 2.6 (non-vacuous)", Max[rat] <= 67/25 && Max[rat] >= 26/10]];
(* stability *)
Module[{idx = {1, 18, 35, 52}, dev = {}},
  Do[Module[{s0 = chart[[i]], z = zGrid[[Quotient[i - 1, 4] + 1]] Exp[I phases[[Mod[i - 1, 4] + 1]]], s1},
     s1 = chartSample[c1x, SetPrecision[z, 90]];
     Do[If[ListQ[s0[k]] && s0[k][[1]] > 0, AppendTo[dev, Abs[s0[k][[1]] - s1[k][[1]]]/s0[k][[1]]]], {k, {"Delta", "L", "ua2", "v2", "v4", "lamE21"}}]], {i, idx}];
  Print["  stability (4 samples re-solved at 90 digits): max relative change ", sci[Max[dev]]];
  chk["t = " <> ToString[tt] <> ": stable under +30 digits (relative change < 1e-20)", Max[dev] < 10^-20]];
summaryExit[];
