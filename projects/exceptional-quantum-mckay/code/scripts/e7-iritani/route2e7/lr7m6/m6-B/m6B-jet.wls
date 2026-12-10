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
(* m6B-jet.wls -- workflow 6, agent m6-B.  NUMERICAL CONFIRMATION (not used in the proof) of Prop. B(i) of REPORT.txt:
       Pi_r(tau) = sum_c B_rc J^X_c(tau)   near tau = 0,
   order by order through total degree 4 in tau, with J^X = J^OP of the project (scripts/data/e7/jop-e7-NJ4.m: tau = M x, lambda = 1, sectors
   0,[-1],[4],[3],[6],[8],[8'],[4'], all terms of total degree <= 4) and B the closed form of data/B.m (written by m6B-exact.wls).
   Pi_r(tau) is computed by quadrature along Part B's detoured path of the ray r, on the sheet Lambda(u; tau) followed by Newton's method from
   Lambda_B = mu^k + mu^-k, at points tau with |u(X(tau)) - y0|_max below r_*/2 = 4.38e-9, r_* = 8.76e-9 the certified radius of the sheet
   lemma (work/route2e7/rE7, LR7/p1 Lemma P1), so that the sheet is the one of Lemma P1.  u(X) is evaluated directly from the weights
   (power sums over the 56, the roots and the 576-orbit, the recipe of verify-E7-group.wls) at X = xi + M^-1 tau, 150 digits.
   For d = 1..4 the residual D_d = |Pi_r(tau) - sum_c B_rc J^OP_c(<= d)(tau)|/|Pi_r(0)| must decrease like |tau|^(d+1), and D_4 must be at
   the level O(|tau|^5) of the terms absent from the data (the quadrature is calibrated at tau = 0 against the exact closed form).  Controls
   (must fail): J^OP truncated at degree 3 (the fourth-order terms are seen), a wrong ray order, a wrong sector ([-1] <-> [4] in tau on all
   rays; [8] <-> [8'] at first order on the C_4 rays with nonzero [8], [8'] entries and at third order on all rays), a perturbed entry of B.
   Argument: none, or a comma-separated list of ray indices (default all eight).  PASS/FAIL, exit 1 on failure.  ASCII only. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 3], InputForm];
PJ = Global`pkgVProj;
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]];
args = Rest[$ScriptCommandLine];
Print["m6B-jet.wls   ", DateString[], "   args ", args];
gd = Global`pkgGet[PJ <> "/scripts/data/e7/e7-group-data.m"]; {Mmat, Minv, marks} = {"Mmat", "Minv", "marks"} /. gd;
of = Global`pkgGet[PJ <> "/scripts/data/e7/e7-orbits.m"]; {orbs, dynk} = {"orbits", "dynkin"} /. of;
raw = Global`pkgGet[PJ <> "/scripts/data/e7lg/curveE7-raw.m"];
jd = Global`pkgGet[PJ <> "/scripts/data/e7/jop-e7-NJ4.m"]; {NJd, compNames, vars, Jop} = {"NJ", "compNames", "vars", "J"} /. jd;
bd = Global`pkgGet[spDir <> "/data/B.m"]; {rays, Bh} = {"rays", "BofHbarZ"} /. bd;
Print["  jop-e7-NJ4.m sha256 ", IntegerString[Global`pkgFileHash[PJ <> "/scripts/data/e7/jop-e7-NJ4.m", "SHA256"], 16, 64], ";  data/B.m sha256 ", IntegerString[Global`pkgFileHash[spDir <> "/data/B.m", "SHA256"], 16, 64]];
raySel = If[Length[args] >= 1, ToExpression["{" <> args[[1]] <> "}"], Range[8]];
wp = 100; hp = 150;
y0 = {-2, 3, -3, 0, 1, 0, 0};
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3}, {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
zN = Exp[2 Pi I/48];
chk["J^OP data: degree 4, components in the sector order 0,[-1],[4],[3],[6],[8],[8'],[4'], seven variables", NJd === 4 && compNames === {"0", "[-1]", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"} && Length[vars] == 7];
Jhom = Table[Expand[Coefficient[Expand[Jop /. Thread[vars -> sS vars]], sS, n]], {n, 0, 5}];
chk["J^OP data: the 1-jet is that of eq:E6IJX for E7 (J_0(0) = z, J_c(0) = 0, dJ_0(0) = 0, dJ_c/dtau_g(0) = delta_gc), and there is no term of degree 5",
  Simplify[Jhom[[1]] - Join[{z}, ConstantArray[0, 7]]] === ConstantArray[0, 8] &&
   Simplify[Table[D[Jhom[[2]][[c]], vars[[g]]], {c, 8}, {g, 7}] - Join[{ConstantArray[0, 7]}, IdentityMatrix[7]]] === ConstantArray[0, {8, 7}] &&
   Simplify[Jhom[[6]]] === ConstantArray[0, 8]];
(* the characters at X = xi + x, from the weights *)
phaseN[c_] := Exp[-2 Pi I (c . marks)/48];
ph56 = N[phaseN /@ orbs[[6]], hp + 20]; phR = N[phaseN /@ orbs[[1]], hp + 20]; ph576 = N[phaseN /@ orbs[[7]], hp + 20];
charsAt[x_] := Module[{e56 = ph56 Exp[dynk[[6]] . x], eR = phR Exp[dynk[[1]] . x], e576 = ph576 Exp[dynk[[7]] . x], p, PP1, PP2, yy, e2, e3, e4},
   p = Table[Total[e56^kk], {kk, 4}]; PP1 = 7 + Total[eR]; PP2 = 7 + Total[eR^2]; yy = Total[e576];
   e2 = (p[[1]]^2 - p[[2]])/2; e3 = (p[[1]]^3 - 3 p[[1]] p[[2]] + 2 p[[3]])/6;
   e4 = (p[[1]]^4 - 6 p[[1]]^2 p[[2]] + 3 p[[2]]^2 + 8 p[[1]] p[[3]] - 6 p[[4]])/24;
   {PP1, (PP1^2 - PP2)/2 - PP1, e4 - e2, e3 - p[[1]], e2 - 1, p[[1]], yy + 6 p[[1]]}];
u0N = charsAt[N[ConstantArray[0, 7], hp + 20]];
chk["the characters from the weights give u(xi) = y0 numerically (1e-120)", Max[Abs[u0N - y0]] < 10^-120];
MinvN = N[Minv /. w -> zN, hp + 20];
tauPts = {5 10^-10 {1/3 + I/5, -2/7 + I/4, 1/2 - I/6, -1/5 - I/3, 2/9 + I/7, -1/4 + I/3, 3/8 - I/5},
   8 10^-10 {-1/4 + I/6, 1/3 + I/7, -1/5 - I/4, 2/7 + I/3, -1/2 + I/5, 1/6 - I/3, -1/7 + I/2}};
uPts = Table[charsAt[MinvN . N[t, hp + 20]], {t, tauPts}];
dys = Table[Max[Abs[uPts[[i]] - y0]], {i, 2}];
lin = Table[Max[Abs[uPts[[i]] - y0 - LW . tauPts[[i]]]]/Max[Abs[LW . tauPts[[i]]]], {i, 2}];
Print["  |u(X(tau)) - y0|_max at the two points: ", sf /@ dys, ";  |u - y0 - LW tau|/|LW tau|: ", sf /@ lin];
chk["both points lie in P1's ball: |u(X(tau)) - y0|_max < r_*/2 = 4.38e-9 (the sheet of the certified sheet lemma)", Max[dys] < 438/100 10^-9];
chk["the first-order part of u(X(tau)) - y0 is LW tau (relative remainder below 1e-8, of order |tau|)", Max[lin] < 10^-8];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
uS = Table[u[i], {i, 7}];
coefTab = Table[Coefficient[Coefficient[PL, Lam, j], mu, d], {j, 0, 3}, {d, 0, 56}];
cfAt = {N[coefTab /. Thread[uS -> y0], hp], coefTab /. Thread[uS -> uPts[[1]]], coefTab /. Thread[uS -> uPts[[2]]]};
Print["  curve coefficients at tau = 0 and at the two points (minimal precision ", Round[Min[Precision /@ Flatten[cfAt[[2 ;; 3]]]]], " digits)", tm[]];
integrand[k_, m_, uu_, h_, cf_] := Module[{muv, L0, a, L, dL, it = 0, rel},
   muv = Exp[I Pi m/k] Exp[uu]; L0 = muv^k + muv^-k;
   a = cf . (muv^Range[0, 56]); L = L0;
   (* run 1 (logs/m6B-jet-1.log) stopped at |dL| < 10^-(wp+10) |L|, more digits than the root carries on the arcs of the C_6 rays (about 112):
      the loop ran to its cap of 40 iterations and eroded the precision of Lambda to about 46 digits (logs/m6B-jetdiag-1.log).  Now: stop
      at 10^-(wp-5) relative, or when the step is below the accuracy of the iterate; the number of iterations is recorded. *)
   While[it < 40, dL = (a[[1]] + a[[2]] L + a[[3]] L^2 + a[[4]] L^3)/(a[[2]] + 2 a[[3]] L + 3 a[[4]] L^2); L = L - dL; it++;
     If[Abs[dL] < 10^-(wp - 5) Abs[L] || Abs[dL] <= 10^-Accuracy[L], Break[]]];
   If[it > maxIt, maxIt = it]; If[Precision[L] < minPrec, minPrec = Precision[L]];
   rel = Abs[L/L0 - 1]; If[rel > maxRel, maxRel = rel];
   Exp[I Pi h m] Exp[h Log[(-1)^m L]]];
gl[n_] := gl[n] = Module[{g = NIntegrate`GaussRuleData[n, wp + 20]}, {g[[1]], g[[2]]}];
panelInt[f_, a_, b_, n_] := Module[{xw = gl[n]}, (b - a) Sum[xw[[2, q]] f[a + (b - a) xw[[1, q]]], {q, n}]];
rayPi[{k_, m_}, h_, cf_] := Module[{r = 6/(5 k), U = If[k == 4, 28, 19], wd = If[k == 4, 1/4, 1/5], bnds, nArc, realF, arcF, sR, sL, sA},
   bnds = Union[Join[{r, r + 1/20, r + 1/10, r + 1/5, r + 7/20}, Range[r + 1/2, U, wd], {U}]];
   nArc = If[MemberQ[{{4, 2}, {6, 9}}, {k, m}], 256, 96];
   realF[x_] := integrand[k, m, SetPrecision[x, wp + 20], h, cf];
   sR = Sum[panelInt[realF, bnds[[q]], bnds[[q + 1]], 30], {q, Length[bnds] - 1}];
   sL = Sum[panelInt[realF, -bnds[[q + 1]], -bnds[[q]], 30], {q, Length[bnds] - 1}];
   arcF[ph_] := Module[{uu = r Exp[I SetPrecision[ph, wp + 20]]}, -I uu integrand[k, m, uu, h, cf]];
   sA = Sum[panelInt[arcF, Pi (q - 1)/nArc, Pi q/nArc, 24], {q, nArc}];
   sL + sA + sR];
h0 = 2/(-10/7 + I/7); z0 = 2/h0;
Bn = N[Bh /. {hbar -> h0, z -> z0}, wp + 20];
JopN[t_, dmax_] := N[(Sum[Jhom[[n + 1]], {n, 0, dmax}] /. Thread[vars -> t]) /. {z -> z0, w -> zN}, wp + 20];
(* wrong-sector controls: tau_[-1] <-> tau_[4] (seen at first order on every ray, since B_{r,[-1]} != B_{r,[4]} for all eight rows), and
   tau_[8] <-> tau_[8'] (seen at first order only on the C_4 rays (4,0), (4,3), (4,4), (4,1), whose [8] and [8'] entries are nonzero; on the
   C_6 rays and on (4,2) both entries vanish, and the second-order terms of J^OP are class-algebra constants, invariant under the exchange of
   [8] and [8'] (the power map g -> g^5 exchanges these two classes, fixes the others, and induces an automorphism of the class algebra, whose
   structure constants are rational), so there the exchange is first seen at order 3, about |tau|^3 ~ 1e-28: run 1 used the threshold 1e-25
   on all rays and the control was, correctly, not detected on those rays) *)
JopNswap[t_, dmax_, perm_] := JopN[t[[perm]], dmax];
pSw1 = {2, 1, 3, 4, 5, 6, 7}; pSw8 = {1, 2, 3, 4, 6, 5, 7};
section["quadrature at h = " <> ToString[h0, InputForm] <> " (z = -10/7 + i/7)"];
results = Table[Module[{ray = rays[[i]], t0 = AbsoluteTime[], P0, Pt, cal, Ds, Dsw1, Dsw8, Dpert, Dperm},
    maxRel = 0; maxIt = 0; minPrec = Infinity; P0 = rayPi[ray, h0, cfAt[[1]]]; cal = Abs[P0 - z0 Bn[[i, 1]]]/Abs[P0];
    Pt = Table[maxRel = 0; {rayPi[ray, h0, cfAt[[1 + j]]], maxRel}, {j, 2}];
    Ds = Table[Abs[Pt[[j, 1]] - Bn[[i]] . JopN[tauPts[[j]], d]]/Abs[P0], {j, 2}, {d, 1, 4}];
    Dsw1 = Table[Abs[Pt[[j, 1]] - Bn[[i]] . JopNswap[tauPts[[j]], 4, pSw1]]/Abs[P0], {j, 2}];
    Dsw8 = Table[Abs[Pt[[j, 1]] - Bn[[i]] . JopNswap[tauPts[[j]], 4, pSw8]]/Abs[P0], {j, 2}];
    Dpert = Abs[Pt[[1, 1]] - (Bn[[i]] + 10^-6 Abs[Bn[[i, 2]]] UnitVector[8, 2]) . JopN[tauPts[[1]], 4]]/Abs[P0];
    Dperm = Abs[Pt[[1, 1]] - Bn[[If[i == 1, 2, 1]]] . JopN[tauPts[[1]], 4]]/Abs[P0];
    Print["  ray ", ray, ":  calibration at tau = 0 |Pi_quad(0) - Pi_closed(0)|/|Pi(0)| = ", sf[cal], ";  max |Lambda/Lambda_B - 1| on the paths ", sf /@ Pt[[All, 2]],
      ";  Newton: at most ", maxIt, " iterations, minimal precision of Lambda ", Round[minPrec], "   [", Round[AbsoluteTime[] - t0, 0.1], " s]"];
    Print["     D_1..D_4 at the first point ", sf /@ Ds[[1]], ";  at the second point ", sf /@ Ds[[2]], ";  precision of Pi(tau) ", Round[Min[Precision /@ Pt[[All, 1]]]]];
    Print["     wrong-sector residuals: [-1]<->[4] ", sf /@ Dsw1, ",  [8]<->[8'] ", sf /@ Dsw8];
    {ray, cal, Ds, Dsw1, Dsw8, Dpert, Dperm, maxIt, minPrec}], {i, raySel}];
section["checks"];
Do[Module[{ray = res[[1]], cal = res[[2]], Ds = res[[3]]},
   chk["ray " <> ToString[ray] <> ": Newton converged on every node (fewer than 12 iterations) and the root keeps at least 90 digits", res[[8]] < 12 && res[[9]] > 90];
   chk["ray " <> ToString[ray] <> ": the quadrature reproduces the closed form Pi(0) = z B_{r,0} at tau = 0 to 1e-60 (calibration of the quadrature)", cal < 10^-60];
   chk["ray " <> ToString[ray] <> ": Pi_r(tau) = sum_c B_rc J^OP_c(tau) through degree 4: D_4 < 1e-44 at both points (the degree-5 terms, absent from the data, are O(|tau|^5) ~ 1e-48)", Max[Ds[[All, 4]]] < 10^-44];
   chk["ray " <> ToString[ray] <> ": each order is seen: D_1 > D_2 > D_3 > D_4 by factors > 10^5 at both points", And @@ Flatten[Table[Ds[[j, d]] > 10^5 Ds[[j, d + 1]], {j, 2}, {d, 3}]]];
   ctrl["ray " <> ToString[ray] <> ": J^OP truncated at degree 3 leaves a residual D_3 > 1e-45 (the degree-4 terms of J^OP are tested)", Min[Ds[[All, 3]]] > 10^-45]], {res, results}];
ctrl["wrong sector: with the [-1] and [4] components of tau exchanged in J^OP the residual exceeds 1e-15 on every ray (first order)", Min[Flatten[results[[All, 4]]]] > 10^-15];
Module[{sel = Select[results, MemberQ[{{4, 0}, {4, 3}, {4, 4}, {4, 1}}, #[[1]]] &]},
  If[sel =!= {}, ctrl["wrong sector: with the [8] and [8'] components of tau exchanged in J^OP the residual exceeds 1e-15 on the C_4 rays with nonzero [8], [8'] entries (" <>
      ToString[sel[[All, 1]]] <> ")", Min[Flatten[sel[[All, 5]]]] > 10^-15]]];
ctrl["wrong sector: with the [8] and [8'] components of tau exchanged in J^OP the residual exceeds 1e-35 on every ray (at third order on the C_6 rays and on (4,2))",
  Min[Flatten[results[[All, 5]]]] > 10^-35];
ctrl["perturbed entry: with B_{r,[-1]} changed by 1e-6 |B_{r,[-1]}| the residual exceeds 1e-25 on every ray", Min[results[[All, 6]]] > 10^-25];
ctrl["wrong ray order: the row of another ray gives a residual above 1e-3 on every ray", Min[results[[All, 7]]] > 10^-3];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
