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
(* m6B-num.wls -- workflow 6, agent m6-B.  NUMERICAL CONFIRMATION (not used in the proof) of the closed forms of B (data/B.m, written by
   m6B-exact.wls): the eight Part B ray periods and their seven tau-derivatives at tau = 0 by quadrature along Part B's own detoured paths,
       Pi(0) = int Lambda^h du,   d_c Pi(0) = int h Lambda^h (Lambda_c/Lambda) du,
   with Lambda = Lambda_B = mu^k + mu^-k (mu = e^{i pi m/k} e^u), the branch Lambda^h = e^{i pi h m} ((-1)^m Lambda)^h (principal power), and the
   first-order derivative Lambda_c = -(sum_i dP/du_i LW_{i c})/(dP/dLambda) evaluated NUMERICALLY from the curve's partial derivatives at y0
   (not from the Laurent polynomials iota); path (-U, -r] + upper half-circle |u| = r (phi from pi to 0) + [r, U), r = 6/(5k), as in
   e7lg-rays.wls and LR7/p1 p1-num.wls; composite Gauss-Legendre quadrature.  Two values of h: Part B's h = 2/z, z = -10/7 + i/7 (also compared
   in x-columns with BclosedX, as p1-num.wls did), and h = -6/5 + 2i/5.  Controls (must fail): a wrong ray order, a wrong sector, a perturbed
   entry of Xi, the opposite branch e^{-i pi h m}.  Reads (read only) the project data and data/B.m.  PASS/FAIL, exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 3], InputForm];
PJ = Global`pkgVProj;
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]];
Print["m6B-num.wls   ", DateString[]];
gd = Global`pkgGet[PJ <> "/scripts/data/e7/e7-group-data.m"]; Mmat = "Mmat" /. gd;
raw = Global`pkgGet[PJ <> "/scripts/data/e7lg/curveE7-raw.m"];
rd = Global`pkgGet[PJ <> "/work/eki/data/e7lg-rays.m"]; {rdChosen, rdBclX, rdZ} = {"chosen", "BclosedX", "z"} /. rd;
bd = Global`pkgGet[spDir <> "/data/B.m"]; {rays, Bh, Xi, qExp, kOf, ages} = {"rays", "BofHbarZ", "Xi", "qExp", "kOfRay", "ages"} /. bd;
Print["  data/B.m sha256 ", IntegerString[Global`pkgFileHash[spDir <> "/data/B.m", "SHA256"], 16, 64]];
chk["data/B.m holds the eight Part B rays in the Part B order", rays === rdChosen];
wp = 60;
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3}, {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
y0 = {-2, 3, -3, 0, 1, 0, 0};
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}];
cm[p_] := Module[{qq = Expand[p /. Thread[uS -> y0]]}, Table[Coefficient[Coefficient[qq, Lam, n], mu, d], {n, 0, 3}, {d, 0, 56}]];
plist = Join[{D[PL, Lam]}, Table[D[PL, u[j]], {j, 7}], {PL}];
bigM = N[Flatten[cm /@ plist, 1], wp + 30];
Print["  coefficient matrices of P, dP/dLambda and dP/du_i at y0 built (exact integers)", tm[]];
absP = Abs[bigM[[33 ;; 36]]];
integrand[k_, m_, uu_, h_, br_] := Module[{muv, L0, vals, FL, Fy, Lc, lamH, scale},
   muv = Exp[I Pi m/k] Exp[uu]; L0 = muv^k + muv^-k;
   vals = Partition[bigM . (muv^Range[0, 56]), 4] . (L0^Range[0, 3]);
   FL = vals[[1]]; Fy = vals[[2 ;; 8]];
   Lc = Table[-(Fy . LW[[All, c]])/FL, {c, 7}];
   lamH = Exp[br I Pi h m] Exp[h Log[(-1)^m L0]];
   scale = (absP . (Abs[muv]^Range[0, 56])) . (Abs[L0]^Range[0, 3]);
   Join[{lamH}, h lamH Lc/L0, {vals[[9]]/scale}]];
gl[n_] := gl[n] = Module[{g = NIntegrate`GaussRuleData[n, wp + 20]}, {g[[1]], g[[2]]}];
panelInt[f_, a_, b_, n_] := Module[{xw = gl[n]}, (b - a) Sum[xw[[2, q]] f[a + (b - a) xw[[1, q]]], {q, n}]];
rayIntegrals[{k_, m_}, h_, br_] := Module[{r = 6/(5 k), U = If[k == 4, 15, 10], wd = If[k == 4, 1/4, 1/5], bnds, nArc, arcF, realF, sR, sL, sA, resid = 0},
   bnds = Union[Join[{r, r + 1/20, r + 1/10, r + 1/5, r + 7/20}, Range[r + 1/2, U, wd], {U}]];
   nArc = If[MemberQ[{{4, 2}, {6, 9}}, {k, m}], 128, 48];
   realF[x_] := Module[{v = integrand[k, m, SetPrecision[x, wp + 10], h, br]}, resid = Max[resid, Abs[v[[9]]]]; v[[1 ;; 8]]];
   sR = Sum[panelInt[realF, bnds[[q]], bnds[[q + 1]], 20], {q, Length[bnds] - 1}];
   sL = Sum[panelInt[realF, -bnds[[q + 1]], -bnds[[q]], 20], {q, Length[bnds] - 1}];
   arcF[ph_] := Module[{uu = r Exp[I SetPrecision[ph, wp + 10]], v}, v = integrand[k, m, uu, h, br]; resid = Max[resid, Abs[v[[9]]]]; -I uu v[[1 ;; 8]]];
   sA = Sum[panelInt[arcF, Pi (q - 1)/nArc, Pi q/nArc, 16], {q, nArc}];
   {sL + sA + sR, resid}];
MN = N[Mmat /. w -> Exp[2 Pi I/48], wp];
hList = {2/rdZ, -6/5 + 2 I/5};
cfRow[i_, h_] := N[Bh[[i]] /. {hbar -> h, z -> 2/h}, wp];
res = Association[];
Do[Module[{h = hList[[ih]], z0 = 2/hList[[ih]]},
   section["h = " <> ToString[h, InputForm] <> ", z = " <> ToString[z0, InputForm]];
   Do[Module[{ray = rays[[i]], t0 = AbsoluteTime[], out, v, row, cf, dv},
      out = rayIntegrals[ray, h, 1]; v = out[[1]];
      row = Join[{v[[1]]/z0}, v[[2 ;; 8]]]; cf = cfRow[i, h];
      dv = Max[Abs[row - cf]]/Max[Abs[cf]];
      res[{ih, i}] = row;
      Print["  ray ", ray, ": max |P(mu, Lambda_B; y0)|/(scale) on the path ", sf[out[[2]]], ";  precision of the nonzero entries ", Round[Min[Precision /@ Select[row, Abs[#] > 10^-50 &]]],
        " digits;  |quadrature - closed form|/max = ", sf[dv], "   [", Round[AbsoluteTime[] - t0, 0.1], " s]"];
      chk["h = " <> ToString[h, InputForm] <> ", ray " <> ToString[ray] <> ": Lambda_B = mu^k + mu^-k is a root of P(mu, . ; y0) along the whole path (|P|/sum|terms| < 1e-40)", out[[2]] < 10^-40];
      chk["h = " <> ToString[h, InputForm] <> ", ray " <> ToString[ray] <> ": Pi(0)/z and the seven d_c Pi(0) (tau-columns) agree with the closed form of data/B.m to 1e-20 relative", dv < 10^-20];
      If[ih == 1, Module[{dX = Max[Abs[Join[{row[[1]]}, row[[2 ;; 8]] . MN] - rdBclX[[i]]]]/Max[Abs[rdBclX[[i]]]]},
         Print["     x-columns against BclosedX: ", sf[dX]];
         chk["ray " <> ToString[ray] <> ": in x-columns (tau = M x) the quadrature agrees with Part B's BclosedX to 1e-20 relative (LR7/p1's comparison)", dX < 10^-20]]]],
    {i, Length[rays]}]], {ih, Length[hList]}];

section["Part B's own per-ray numerics (work/eki/data/e7lg-rays-num<i>.m: Pi(0) by quadrature, d_c Pi(0) by central differences eps = 1e-8 on the perturbed curve)"];
pbn = Table[Global`pkgGet[PJ <> "/work/eki/data/e7lg-rays-num" <> ToString[i] <> ".m"], {i, 8}];
Do[Module[{nr = First["numRes" /. pbn[[i]]], hB = "h" /. pbn[[i]], cf, hP0, d0, dc},
   cf = cfRow[i, hB]; hP0 = Abs[hB cf[[1]] (2/hB)];
   d0 = Abs[nr[[2]]/(cf[[1]] (2/hB)) - 1];
   dc = Max[Table[Abs[nr[[3, c, 1]] - cf[[c + 1]]], {c, 7}]]/hP0;
   Print["  ray ", nr[[1]], " (h = ", hB, "): |Pi(0)_num/closed - 1| = ", sf[d0], ";  max |central difference - closed form|/|h Pi(0)| = ", sf[dc]];
   chk["Part B numerics, ray " <> ToString[nr[[1]]] <> ": the ray and h are those of data/B.m, Pi(0) agrees with the closed form to 1e-22 and the seven central differences to 1e-9 |h Pi(0)|",
     nr[[1]] === rays[[i]] && hB === hList[[1]] && d0 < 10^-22 && dc < 10^-9]], {i, 8}];
Module[{nr = First["numRes" /. pbn[[2]]], cf = cfRow[2, hList[[1]]], hP0, d},
  hP0 = Abs[hList[[1]] cf[[1]] (2/hList[[1]])]; d = Abs[nr[[3, 5, 1]] - cf[[7]]]/hP0;
  ctrl["wrong sector: Part B's central difference along [8] on the ray {4,3} against the closed form of [8'] deviates by more than 1e-3 |h Pi(0)| (" <> sf[d] <> ")", d > 10^-3]];

section["controls (each must fail)"];
Module[{h = hList[[2]], perm = {1, 3, 2, 4, 5, 6, 7, 8}, devs},
  devs = Table[Max[Abs[res[{2, i}] - cfRow[perm[[i]], h]]]/Max[Abs[cfRow[perm[[i]], h]]], {i, {2, 3}}];
  ctrl["wrong ray order: the quadrature rows of {4,3} and {6,0} against the closed-form rows of each other deviate by more than 1e-3 (" <> ToString[sf /@ devs] <> ")", Min[devs] > 10^-3]];
Module[{h = hList[[2]], cperm = {1, 2, 3, 4, 5, 7, 6, 8}, devs},
  devs = Table[Max[Abs[res[{2, i}] - cfRow[i, h][[cperm]]]]/Max[Abs[cfRow[i, h]]], {i, {1, 2, 6, 7}}];
  ctrl["wrong sector: with the closed-form columns [8] and [8'] exchanged the C_4 rows {4,0},{4,3},{4,4},{4,1} deviate by more than 1e-3 (" <> ToString[sf /@ devs] <> ")", Min[devs] > 10^-3]];
Module[{h = hList[[2]], i = 2, k, m, Xp, rowP, d},
  {k, m} = rays[[i]]; Xp = ReplacePart[Xi, {2, 6} -> -Xi[[2, 6]]];
  rowP = N[Table[If[c == 1, Exp[I Pi h m] Gamma[-h/2]^2/(2 k (2/h) Gamma[-h]),
       Exp[I Pi h m] Xp[[i, c]] Gamma[ages[[c, 1]] - h/2] Gamma[ages[[c, 2]] - h/2]/(2 k Gamma[-h])], {c, 8}], wp];
  d = Max[Abs[res[{2, i}] - rowP]]/Max[Abs[rowP]];
  ctrl["perturbed entry: with Xi_{(4,3),[8]} = -sqrt2 replaced by +sqrt2 the closed form of row {4,3} deviates from the quadrature by more than 1e-3 (" <> sf[d] <> ")", d > 10^-3]];
Module[{h = hList[[2]], i = 2, out, row, d},
  out = rayIntegrals[rays[[i]], h, -1]; row = Join[{out[[1, 1]]/(2/h)}, out[[1, 2 ;; 8]]];
  d = Max[Abs[row - cfRow[i, h]]]/Max[Abs[cfRow[i, h]]];
  ctrl["the opposite branch e^{-i pi h m} on the ray {4,3} deviates from the closed form by more than 1e-3 (" <> sf[d] <> ")", d > 10^-3]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
