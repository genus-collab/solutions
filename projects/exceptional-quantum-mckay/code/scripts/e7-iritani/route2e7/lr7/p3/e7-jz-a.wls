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
(* e7-jz-a.wls -- agent p3 (E7 large radius, workflow 1), 6 Oct 2026.
   Prerequisite P3: the E7 large-radius J-function J^Z in the localised basis (P_1..P_6, 1_C, omega_C) of H(Z), the columns of A^{-1}_pred.
   Exact arithmetic throughout (no floating-point number enters a decision, except the framing comparison S2d, which is ALSO done exactly).
   S0   the C^x-fixed locus of Z re-derived from the Dynkin diagram by the hand rules (W1) w1 + w2 = 2 nu at an isolated fixed point,
        (W2) opposite tangent weights at the two fixed points of an invariant P^1; lambda_F from the normal weights,
        i_F^* phi_k = -nu (lambda_F)_k; compared with work/eki/data/e7lg-fix.m; localisation identities (volume 1/48, int E_i E_j = -C_ij).
        The same code applied to E6 reproduces lamP, lamC of work/e6i/data/e6lg-fix.m (the data of the proven E6 theorem).
   S0b  regression of the generic Part K code on E6: e6i files (E6 run) versus eki files (eklg-frame.wls / eklg-k2.wls with T = 6).
   S1   the E7 equivariant quantum product of Bryan-Gholampour (main_E_backup eq:BGthm1/eq:cres, |G| = 48, lambda = nu = 1) in flat
        coordinates: the 63 positive roots; associativity [C_a, C_b] = 0 at random exact points; the Q = 0 eikonal system SOLVED exactly
        (its solutions are exactly the Dynkin labels of the seven lambda_F: the weights re-derived from the product alone); the Jordan
        identity of C; the block form W0^-1 K_j(0) W0 = Lambda_j + N_j, N_j = -delta_{j3} E_{1C,omega'}.
   S2   the leading terms J_e (z kappa_p, z kappa_C, -x_3 kappa_C) solve the Q = 0 QDE exactly; independence; levels, phases, kappa
        ratios along X(t) = xi + t d; e7lg-frame.m rebuilt from the E6 formulas (eq:E6IGammaZ, eq:E6IchZ) with the E7 data; the column
        structure of A^{-1}_pred in e7lg-k2.m (point columns L(q) G_p/z, 1_C column (2 W H_{-1-h} + pi R)/z, omega_C column W).
   S3   the resonance set P_J of the J^Z recursion (pairs of fixed components); the Gamma-factor poles of every A^{-1}_pred column in
        Re h < 0 lie in P_J and are the resonance points of the column with its lower neighbour.
   Writes data/e7-jz-a.m next to this script.  PASS/FAIL per check, controls that must fail, exit 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
myDir = DirectoryName[First[$ScriptCommandLine]];
PROJ = Global`pkgVProj;
Print["e7-jz-a.wls   ", DateString[], "   folder ", myDir];

gd = Global`pkgGet[PROJ <> "/scripts/data/e7/e7-group-data.m"];
{Cart, marks, posRootsGD, mBetaGD} = {"Cart", "marks", "posRoots", "mBeta"} /. gd;
fx = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-fix.m"];
fr = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-frame.m"];
k2 = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-k2.m"];
rk = 7; nG = 48; dd = {1, 1, 1, 2, 3, 4, 5};
Cinv = Inverse[Cart];
pr[u_, v_] := u . Cart . v;                 (* the Cartan pairing in root coordinates *)
simple = IdentityMatrix[rk];

(* ============================== S0  the fixed locus by the hand rules ============================== *)
section["S0  the fixed locus of Z from the Dynkin diagram (hand rules W1, W2), lambda_F, localisation"];
fixedLocus[Cm_] := Module[{n = Length[Cm], adj, cN, arms, pts, Ci, resAt, lamPts, lamCv, nbr},
   adj[i_] := Select[Range[Length[Cm]], # != i && Cm[[i, #]] == -1 &];
   cN = First[Select[Range[n], Length[adj[#]] == 3 &]];
   arms = Table[Module[{path = {a}, prev = cN, cur = a, nxt},
       While[(nxt = DeleteCases[adj[cur], prev]) =!= {}, prev = cur; cur = First[nxt]; AppendTo[path, cur]]; path], {a, adj[cN]}];
   (* along the arm a_1 .. a_L: E_{a_j} has tangent weight 2j at its fixed point towards C and -2j at the other one (W2, W1) *)
   pts = Join @@ Table[Module[{L = Length[a]},
       Join[Table[{"E" <> ToString[a[[j]]] <> "&E" <> ToString[a[[j + 1]]], {a[[j]], a[[j + 1]]}, {-2 j, 2 (j + 1)}}, {j, L - 1}],
        {{"p" <> ToString[a[[L]]], {a[[L]], 0}, {-2 L, 2 L + 2}}}]], {a, arms}];
   Ci = Inverse[Cm];
   (* restriction of [E_i] to an isolated point: the weight of the normal direction of E_i there (the tangent weight of the other direction) *)
   resAt = Table[Table[Which[p[[2, 1]] == i, p[[3, 2]], p[[2, 2]] == i, p[[3, 1]], True, 0], {i, n}], {p, pts}];
   lamPts = Table[Sum[resAt[[k, i]] Ci[[i]], {i, n}], {k, Length[pts]}];
   lamCv = 2 Ci[[cN]];
   nbr = adj[cN];
   <|"cN" -> cN, "arms" -> arms, "pts" -> pts, "resAt" -> resAt, "lamP" -> lamPts, "lamC" -> lamCv, "nbr" -> nbr|>];
FL = fixedLocus[Cart];
Print["  trivalent node ", FL["cN"], "; arms ", FL["arms"], "; isolated points ", Table[p[[1]] -> p[[3]], {p, FL["pts"]}]];
chk["the hand rules give the six isolated points with the names, curves and tangent weights of e7lg-fix.m (in its order)", FL["pts"] === ("pts" /. fx)];
chk["(W1) the two tangent weights sum to 2 at every isolated point", AllTrue[FL["pts"], Total[#[[3]]] == 2 &]];
chk["lambda_p re-derived from the normal weights = lamP of e7lg-fix.m (root coordinates)", FL["lamP"] === ("lamP" /. fx)];
chk["lambda_C = 2 omega_3 = lamC of e7lg-fix.m", FL["lamC"] === ("lamC" /. fx) && FL["cN"] == 3];
chk["phiAt, phiC of e7lg-fix.m are i_p^* phi_k = -nu (lambda_p)_k and i_C^* phi_k = -nu (lambda_C)_k 1_C + delta_{k3} omega_C",
  ("phiAt" /. fx) === -nu FL["lamP"] && ("phiC" /. fx) === Table[{-nu FL["lamC"][[k]], KroneckerDelta[k, 3]}, {k, rk}]];
w1w2 = Times @@@ FL["pts"][[All, 3]];
vol = Total[1/w1w2] + 1/2;
chk["localisation: int_Z 1 = sum_p 1/(w1 w2) + 1/2 = 1/48 = 1/|2O| (nu = 1)", vol === 1/48];
(* restriction of [E_i] to C: a_i 1_C + b_i omega_C with (a, b) = (2, -2) for i = 3 (c_1 of N_C = O(-2) of weight 2), (0, 1) for the three
   neighbours of 3, (0, 0) otherwise; int_C (a + b w)(a' + b' w)/(2 - 2 w) = (a a' + a b' + a' b)/2 *)
resC = Table[Which[i == FL["cN"], {2, -2}, MemberQ[FL["nbr"], i], {0, 1}, True, {0, 0}], {i, rk}];
intEE[i_, j_] := Sum[FL["resAt"][[p, i]] FL["resAt"][[p, j]]/w1w2[[p]], {p, Length[w1w2]}] +
   (resC[[i, 1]] resC[[j, 1]] + resC[[i, 1]] resC[[j, 2]] + resC[[j, 1]] resC[[i, 2]])/2;
chk["localisation: int_Z [E_i][E_j] = -C_ij for all i, j (the intersection form)", Table[intEE[i, j], {i, rk}, {j, rk}] === -Cart];
ctrl["with the arm weights +-(2j+1) instead of +-2j the volume is not 1/48",
  Module[{w2 = Table[(p[[3, 1]] - Sign[p[[3, 1]]]) (p[[3, 2]] + 1), {p, FL["pts"]}]}, Total[1/w2] + 1/2 =!= 1/48]];
ctrl["with the normal weights of p1 exchanged (along/normal) lambda_p1 differs from lamP", Module[{p = FL["pts"][[2]], l},
   l = p[[3, 1]] Cinv[[p[[2, 1]]]]; l =!= ("lamP" /. fx)[[2]]]];
(* E6: the same code reproduces the data of the proven theorem *)
gd6 = Global`pkgGet[PROJ <> "/scripts/data/e6/e6-group-data.m"]; Cart6 = "Cart" /. gd6;
fx6run = Global`pkgGet[PROJ <> "/work/e6i/data/e6lg-fix.m"];
FL6 = fixedLocus[Cart6];
chk["E6: the same derivation reproduces lamP, lamC of work/e6i/data/e6lg-fix.m (the data of the proven E6 theorem, lem:E6Ifixed)",
  FL6["lamP"] === ("lamP" /. fx6run) && FL6["lamC"] === ("lamC" /. fx6run)];

(* ============================== S0b  regression of the generic Part K code on E6 ============================== *)
section["S0b  the generic Part K code (eki, T = 6) against the E6 run (e6i): fixed data, framings, predicted A^{-1}"];
fx6gen = Global`pkgGet[PROJ <> "/work/eki/data/e6lg-fix.m"];
fr6run = Global`pkgGet[PROJ <> "/work/e6i/data/e6lg-frame.m"]; fr6gen = Global`pkgGet[PROJ <> "/work/eki/data/e6lg-frame.m"];
k26gen = Global`pkgGet[PROJ <> "/work/eki/data/e6lg-k2.m"]; ap6 = Global`pkgGet[PROJ <> "/work/e6i/data/e6lg-apred2.m"];
zeroQ[e_] := TrueQ[Simplify[e] === 0];
chk["E6: lamP, lamC, etaZ of the generic run equal those of the E6 run", ("lamP" /. fx6gen) === ("lamP" /. fx6run) &&
   ("lamC" /. fx6gen) === ("lamC" /. fx6run) && Simplify[("etaZ" /. fx6gen) - ("etaZ" /. fx6run)] === ConstantArray[0, {7, 7}]];
chk["E6: GammaZ and chZ of the generic run equal those of the E6 run, entry by entry (symbolic in nu, z)",
  AllTrue[Flatten[("GammaZ" /. fr6gen) - ("GammaZ" /. fr6run)], zeroQ] && AllTrue[Flatten[("chZ" /. fr6gen) - ("chZ" /. fr6run)], zeroQ]];
chk["E6: the generic K2 closed form (LP, LW, LR) equals the E6 run's prediction in labelling A (O_rho -> R_rho; the proven labelling B differs by the column permutation P_* of M_K only)",
  Expand[("LP" /. k26gen) - ("A" /. ("LP" /. ap6))] === ConstantArray[0, Dimensions["LP" /. k26gen]] &&
   Expand[("LW" /. k26gen) - ("A" /. ("LW" /. ap6))] === ConstantArray[0, 7] && Expand[("LR" /. k26gen) - ("A" /. ("LR" /. ap6))] === ConstantArray[0, 7]];
ctrl["E6: the generic K2 closed form differs from the labelling-B prediction (so the comparison above is not vacuous)",
  Expand[("LP" /. k26gen) - ("B" /. ("LP" /. ap6))] =!= ConstantArray[0, Dimensions["LP" /. k26gen]]];
Print["  (E7 has no labelling choice: all characters of 2O are real, every class is self-inverse, rho^* = rho, so O_rho -> R_rho* is O_rho -> R_rho.)"];
chk["E7: every conjugacy class of 2O is self-inverse (invClass = identity), so labellings A and B coincide", ("invClass" /. gd) === Range[8]];

(* ============================== S1  the Bryan-Gholampour product of type E7 ============================== *)
section["S1  the E7 quantum product (BG, eq:cres with |G| = 48) in flat coordinates; Q = 0 eikonal; Jordan block of C"];
refl[i_, b_] := b - (Cart . b)[[i]] simple[[i]];
allRoots = FixedPoint[Union[#, Flatten[Table[refl[i, b], {i, rk}, {b, #}], 1]] &, simple];
posR = SortBy[Select[allRoots, Min[#] >= 0 &], {Total[#] &, Identity}];
chk["the reflection closure of the simple roots has 126 roots, 63 positive, all of norm 2, highest root = marks (2,3,4,3,2,1,2)",
  Length[allRoots] == 126 && Length[posR] == 63 && AllTrue[allRoots, pr[#, #] == 2 &] && Last[SortBy[posR, Total]] === marks];
chk["the positive roots equal posRoots of the group data, and m_beta = beta . marks in [1, 47] equals mBeta",
  Sort[posR] === Sort[posRootsGD] && Sort[posR . marks] === Sort[mBetaGD] && Min[posR . marks] == 1 && Max[posR . marks] == 47];
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
c0 = -nG Cart;
(* the 8 x 8 matrices C_a(Q): (C_a)_{0c} = delta_{ac}, (C_a)_{b0} = c0_ab, (C_a)_{bc} = sum_g K_ab(g) g_c Theta_g; index 0 = row/column 1 *)
CmatTh[a_, th_, c0m_] := Module[{m = ConstantArray[0, {rk + 1, rk + 1}]},
   Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
   Do[m[[b + 1, 1]] = c0m[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, posR[[g]]] posR[[g, c]] th[[g]], {g, 63}], {c, rk}], {b, rk}]; m];
ThetaAt[Qv_] := Table[With[{x = Times @@ (Qv^g)}, (1 + x)/(1 - x)], {g, posR}];
SeedRandom[20261006];
qPts = Table[Table[RandomInteger[{1, 9}]/RandomInteger[{11, 29}] + I RandomInteger[{-5, 5}]/RandomInteger[{11, 29}], {rk}], {3}];
(* comm returns the number of nonzero entries of all commutators [C_a, C_b], a < b (exact Gaussian-rational arithmetic) *)
comm[Qv_, c0m_, thf_] := Module[{th = thf[Qv], ms}, ms = Table[CmatTh[a, th, c0m], {a, rk}];
   Count[Flatten[Table[ms[[a]] . ms[[b]] - ms[[b]] . ms[[a]], {a, rk}, {b, a + 1, rk}]], x_ /; x =!= 0]];
assoc = Table[comm[Qv, c0, ThetaAt], {Qv, qPts}];
Print["  nonzero commutator entries at the three random points: ", assoc, tm[]];
chk["associativity: [C_a(Q), C_b(Q)] = 0 exactly for all a < b at three random exact complex points Q (|Q_k| < 1)", assoc === {0, 0, 0}];
ctrl["with the sign of c^0 reversed the matrices do not commute", comm[qPts[[1]], -c0, ThetaAt] > 0];
ctrl["with Theta(Q) replaced by its first-order truncation 1 + 2Q the matrices do not commute (the check sees the instanton part)",
  comm[qPts[[1]], c0, Function[Qv, Table[1 + 2 Times @@ (Qv^g), {g, posR}]]] > 0];
ctrl["with |G| = 24 instead of 48 in c^0 the matrices do not commute", comm[qPts[[1]], -24 Cart, ThetaAt] > 0];
(* the E7 dictionary tau = M x (group data Mmat, rows = sectors [-1],[4],[3],[6],[8],[8'],[4'], columns = nodes) carries the unit
   constants c^0 = -48 C of the resolution to C^0 = 48 eta on the twisted sectors (lem:mckaydict(iii) for E7; the E7 analogue of eq:E6cres) *)
{Mmat, etaJK, cyc} = {"Mmat", "etaJK", "cyclotomic"} /. gd;
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
etaTw = etaJK[[2 ;;, 2 ;;]];
MtEtaM = Map[redW, Transpose[Mmat] . etaTw . Mmat, {2}];
chk["E7 dictionary: M^T eta M = -C exactly over Q(zeta_48) (eta = the Chen-Ruan pairing on the seven twisted sectors), so c^0 = -48 C becomes C^0 = 48 eta",
  MtEtaM === -Cart];
ctrl["with the pairing of the sector [4'] doubled, M^T eta M differs from -C", Map[redW, Transpose[Mmat] . ReplacePart[etaTw, {7, 7} -> 2 etaTw[[7, 7]]] . Mmat, {2}] =!= -Cart];
(* Q = 0 *)
th0 = ConstantArray[1, 63]; Cm0 = Table[CmatTh[a, th0, c0], {a, rk}];
cc0T = Table[Sum[Kab[a, b, g] g[[c]], {g, posR}], {a, rk}, {b, rk}, {c, rk}];
cc0[a_, b_, c_] := cc0T[[a, b, c]];
dv = Array[dvar, rk];
eik = Flatten[Table[dv[[a]] dv[[b]] == c0[[a, b]] + Sum[cc0[a, b, c] dv[[c]], {c, rk}], {a, rk}, {b, a, rk}]];
solEik = TimeConstrained[Solve[eik, dv], 300, $Failed];
DynF = Join[Cart . # & /@ FL["lamP"], {Cart . FL["lamC"]}];
Print["  Q = 0 eikonal system (28 quadratic equations in 7 unknowns) solved", tm[]];
If[solEik === $Failed, chk["the Q = 0 eikonal system was solved within 300 s", False],
 Module[{sv = Sort[dv /. solEik]},
  Print["  its solutions (Dynkin labels, with the multiplicities reported by Solve): ", sv];
  (* run 1 expected 7 solutions; Solve reports the solution of C twice (the eikonal scheme has length 8 = dim H(Z), the point of C
     being non-reduced, as the Jordan block of S1 shows); the distinct solutions are the statement, the multiplicities a further check *)
  chk["the Q = 0 eikonal system has exactly 7 DISTINCT solutions, the Dynkin labels C.lambda_F of the six points and of C (the weights of the fixed locus re-derived from the BG product alone)",
   Union[sv] === Sort[DynF] && Length[Union[sv]] == 7];
  chk["with multiplicities as reported by Solve: the six points once each and C twice (8 = dim H(Z); C non-reduced, matching its Jordan block)",
   Length[sv] == 8 && Count[sv, DynF[[7]]] == 2 && AllTrue[DynF[[1 ;; 6]], Count[sv, #] == 1 &]]]];
DC = Cart . FL["lamC"];
jord[Dv_] := AllTrue[Flatten[Table[Sum[cc0[a, b, c] Cart[[3, c]], {c, rk}] - (Cart[[3, a]] Dv[[b]] + Cart[[3, b]] Dv[[a]]), {a, rk}, {b, a, rk}]], # == 0 &];
chk["the Jordan identity of C: sum_c c^c_ab(0) C_3c = C_3a D_C,b + C_3b D_C,a for all a <= b (so -x_3 kappa_C solves the Q = 0 system)", jord[DC]];
ctrl["the Jordan identity fails with the Dynkin labels of p1 in place of those of C", ! jord[DynF[[2]]]];
W0 = Transpose[Join[Table[Prepend[DynF[[F]], 1], {F, 6}], {Prepend[DC, 1], Prepend[-Cart[[3]], 0]}]];
chk["the leading basis W0 (columns (1, D_F) for the six points and 1_C, (0, -C_3.) for omega') is invertible", Det[W0] != 0];
Kj0 = Table[Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
lamAll = Join[FL["lamP"], {FL["lamC"], FL["lamC"]}];
blockOK = Table[Inverse[W0] . Kj0[[j]] . W0 === DiagonalMatrix[lamAll[[All, j]]] - KroneckerDelta[j, 3] ReplacePart[ConstantArray[0, {8, 8}], {7, 8} -> 1], {j, rk}];
chk["block form: W0^-1 K_j(0) W0 = diag((lambda_F)_j) + N_j with N_j = -delta_{j3} E_{1C,omega'} for j = 1..7 (K_j = sum_a (C^-1)_ja C_a)", And @@ blockOK];
Print["  det W0 = ", Det[W0]];

(* ============================== S2  leading terms, levels, framings, A^{-1}_pred columns ============================== *)
section["S2  the leading terms J_e, levels and phases along X(t), framings and the columns of A^{-1}_pred"];
yv = Array[yvar, rk]; xs = Cart . yv;      (* X = sum_l y_l alpha_l, x_k = <alpha_k, X> *)
kap[l_] := Exp[(l . xs)/zs];               (* e^{<lambda, X>/z} = e^{(h/2)<lambda, X>}, nu = 1 *)
Jlead = Join[Table[zs kap[FL["lamP"][[p]]], {p, 6}], {zs kap[FL["lamC"]], -xs[[3]] kap[FL["lamC"]]}];
qdeRes[J_, lam_] := Table[Simplify[(zs D[J, yv[[a]], yv[[b]]] - c0[[a, b]] J/zs - Sum[cc0[a, b, c] D[J, yv[[c]]], {c, rk}])/kap[lam]], {a, rk}, {b, a, rk}];
resLead = Table[qdeRes[Jlead[[e]], lamAll[[e]]], {e, 8}];
chk["the eight leading terms z kappa_p (six points), z kappa_C, -x_3 kappa_C solve the Q = 0 QDE z d_a d_b J = c0_ab J/z + sum_c c^c_ab(0) d_c J exactly (28 pairs each)",
  AllTrue[Flatten[resLead], # === 0 &]];
ctrl["-x_3^2 kappa_C does not solve the Q = 0 QDE", ! AllTrue[Flatten[qdeRes[-xs[[3]]^2 kap[FL["lamC"]], FL["lamC"]]], # === 0 &]];
ctrl["z kappa with lambda_p1 + 2 alpha_1 does not solve the Q = 0 QDE", ! AllTrue[Flatten[qdeRes[zs kap[FL["lamP"][[2]] + 2 simple[[1]]], FL["lamP"][[2]] + 2 simple[[1]]]], # === 0 &]];
varpi = lamAll/2; om3 = Cinv[[3]];
levels = varpi . dd; phases = -(2 Pi/48) varpi . marks;
colNames = Join[("pts" /. fx)[[All, 1]], {"1_C", "omega_C"}];
Print["  columns ", colNames];
Print["  levels <varpi_e, d>: ", levels, ";  phases varpi_e . xi / (i pi): ", phases/Pi];
Print["  varpi_e - omega_3 (root coordinates): ", Table[colNames[[e]] -> varpi[[e]] - om3, {e, 8}]];
chk["levels = (103, 105, 104, 110, 122, 107, 102, 102): pairwise distinct for the six points, all above the level 102 of C",
  levels === {103, 105, 104, 110, 122, 107, 102, 102} && DuplicateFreeQ[levels[[1 ;; 6]]] && Min[levels[[1 ;; 6]]] > 102];
chk["the varpi_e - omega_3 are alpha_2, 2 alpha_1 + alpha_2, alpha_4, alpha_4 + 2 alpha_5, alpha_4 + 2 alpha_5 + 3 alpha_6, alpha_7, 0, 0",
  (varpi - ConstantArray[om3, 8]) === {simple[[2]], 2 simple[[1]] + simple[[2]], simple[[4]], simple[[4]] + 2 simple[[5]],
     simple[[4]] + 2 simple[[5]] + 3 simple[[6]], simple[[7]], 0 simple[[1]], 0 simple[[1]]}];
chk["the levels sum (C counted twice) to <2 rho, d> = 855", Total[levels] == 2 Total[Cinv] . dd == 855];
chk["the phases (units of pi): C -67/12; E2&E1 -137/24, p1 -47/8, E4&E5 -137/24, E5&E6 -47/8, p6 -6, p7 -17/3",
  phases/Pi === {-137/24, -47/8, -137/24, -47/8, -6, -17/3, -67/12, -67/12}];
(* along the path: x_k(t) = dd_k t - 2 pi i marks_k/48, so <varpi, X(t)> = L t + i phi *)
xPath = dd tt - 2 Pi I marks/48;
chk["along X(t) = xi + t d: <varpi_e, X(t)> = L_e t + i phi_e exactly, and x_3(t) = t - i pi/6",
  Simplify[varpi . xPath - (levels tt + I phases)] === ConstantArray[0, 8] && Simplify[xPath[[3]] - (tt - I Pi/6)] === 0];
JleadPath = Join[Table[(2/hh) Exp[hh (levels[[e]] tt + I phases[[e]])], {e, 7}], {-(tt - I Pi/6) Exp[hh (levels[[8]] tt + I phases[[8]])]}];
chk["the leading terms along the path, with z = 2/h: z e^{h(L_e t + i phi_e)} (points, 1_C) and -(t - i pi/6) e^{h(102 t + i phi_C)} (omega_C), agree with J_e(X(t))",
  Simplify[(Jlead /. zs -> 2/hh /. Thread[yv -> Cinv . xPath]) - JleadPath] === ConstantArray[0, 8]];
(* the framings rebuilt from the E6 formulas *)
wts = FL["pts"][[All, 3]]; np = 6;
myGZ = DiagonalMatrix[Join[Table[Gamma[1 + w[[1]] nu/z] Gamma[1 + w[[2]] nu/z], {w, wts}], {Gamma[1 + 2 nu/z], Gamma[1 + 2 nu/z]}]];
myGZ[[np + 2, np + 1]] = -(2/z) HarmonicNumber[2 nu/z] Gamma[1 + 2 nu/z];
qn = Exp[2 Pi I nu/z];
mychZ = Table[Which[k == rk + 1, If[c == np + 2, 0, 1], c <= np, qn^(-FL["lamP"][[c, k]]), c == np + 1, qn^(-FL["lamC"][[k]]),
     True, (2 Pi I/z) KroneckerDelta[k, 3] qn^(-FL["lamC"][[k]])], {c, rk + 1}, {k, rk + 1}];
myEta = DiagonalMatrix[Join[1/(nu^2 w1w2), {0, 0}]]; myEta[[7, 7]] = 1/(2 nu^2); myEta[[7, 8]] = myEta[[8, 7]] = 1/(2 nu);
chk["e7lg-frame.m: GammaZ = diag(Gamma(1 + a1 nu/z) Gamma(1 + a2 nu/z)), C block Gamma(1+h)(1, 0; -(2/z) H_h, 1) (eq:E6IGammaZ with the E7 data)",
  AllTrue[Flatten[myGZ - ("GammaZ" /. fr)], zeroQ]];
chk["e7lg-frame.m: chZ = q^{-(lambda_p)_k}, q^{-(lambda_C)_k}, (2 pi i/z) delta_k3 q^{-12}..., column O_Z = (1,..,1,1,0) (eq:E6IchZ with the E7 data)",
  AllTrue[Flatten[PowerExpand[mychZ - ("chZ" /. fr)]], zeroQ]];
chk["e7lg-frame.m and e7lg-fix.m: etaZ = diag(1/(w1 w2 nu^2)), (1/(2 nu^2), 1/(2 nu); 1/(2 nu), 0) on (1_C, omega_C)",
  Simplify[myEta - ("etaZ" /. fr)] === ConstantArray[0, {8, 8}] && Simplify[myEta - ("etaZ" /. fx)] === ConstantArray[0, {8, 8}]];
ctrl["with the omega_C row of chZ without the factor 2 pi i/z the rebuilt chZ differs from the file",
  ! AllTrue[Flatten[PowerExpand[ReplacePart[mychZ, {8, 3} -> qn^(-24)] - ("chZ" /. fr)]], zeroQ]];
(* the column structure of A^{-1}_pred *)
chk["e7lg-k2.m: the columns are (P_1..P_6, 1_C, omega_C) with ptNames and wts equal to the points and weights of e7lg-fix.m",
  ("ptNames" /. k2) === ("pts" /. fx)[[All, 1]] && ("wts" /. k2) === ("pts" /. fx)[[All, 3]]];
AC = "AinvClosed" /. k2; LP = "LP" /. k2; LW = "LW" /. k2; LR = "LR" /. k2;
Gp[w_] := Gamma[-w[[1]] hh/2] Gamma[-w[[2]] hh/2]/Gamma[-hh];
colOK = Table[And @@ Join[Table[Simplify[AC[[k, p]] - LP[[p, k]] Gp[wts[[p]]]/zz] === 0, {p, 6}],
      {Simplify[AC[[k, 7]] - (2 LW[[k]] HarmonicNumber[-1 - hh] + Pi LR[[k]])/zz] === 0, Simplify[AC[[k, 8]] - LW[[k]]] === 0}], {k, 8}];
chk["e7lg-k2.m: A^{-1}_{k,p} = LP[[p,k]] G_p/z with G_p = Gamma(-a1 h/2) Gamma(-a2 h/2)/Gamma(-h); A_{k,1C} = (2 LW_k H_{-1-h} + pi LR_k)/z; A_{k,omega} = LW_k (all 8 rays)",
  And @@ colOK];
Print["  G_p by column: ", Table[colNames[[p]] -> Gp[wts[[p]]], {p, 6}]];
chk["the Gamma factors are Gamma(h)Gamma(-2h)/Gamma(-h) for E2&E1, E4&E5, p7 (weights (-2,4)), Gamma(2h)Gamma(-3h)/Gamma(-h) for p1, E5&E6 ((-4,6)), Gamma(3h)Gamma(-4h)/Gamma(-h) for p6 ((-6,8))",
  Table[Gp[wts[[p]]], {p, 6}] === {Gamma[hh] Gamma[-2 hh], Gamma[2 hh] Gamma[-3 hh], Gamma[hh] Gamma[-2 hh], Gamma[2 hh] Gamma[-3 hh], Gamma[3 hh] Gamma[-4 hh], Gamma[hh] Gamma[-2 hh]}/Gamma[-hh]];

(* ============================== S3  the resonance set ============================== *)
section["S3  the resonance set P_J and the poles of the A^{-1}_pred columns in Re h < 0"];
comps = Join[("pts" /. fx)[[All, 1]], {"C"}];
lam7 = Join[FL["lamP"], {FL["lamC"]}]; u7 = lam7/2 - ConstantArray[om3, 7]; lev7 = (lam7/2) . dd;
nonneg = Select[Flatten[Table[If[F != Fp, {F, Fp, (lam7[[F]] - lam7[[Fp]])/2}, Nothing], {F, 7}, {Fp, 7}], 1], Min[#[[3]]] >= 0 && Max[#[[3]]] > 0 &];
Print["  the ordered pairs (F, F') with (lambda_F - lambda_F')/2 in N^7 \\ 0: ", Table[{comps[[x[[1]]]], comps[[x[[2]]]], x[[3]], GCD @@ x[[3]]}, {x, nonneg}]];
gens = Union[Table[GCD @@ x[[3]], {x, nonneg}]];
chk["exactly 10 ordered pairs have (lambda_F - lambda_F')/2 in N^7 \\ 0: from C to the six points, p1 over E2&E1 (2 alpha_1), E5&E6 and p6 over E4&E5 (2 alpha_5; 2 alpha_5 + 3 alpha_6), p6 over E5&E6 (3 alpha_6); the gcds are 1 (x7), 2 (x2), 3 (x1)",
  Length[nonneg] == 10 && Sort[Table[GCD @@ x[[3]], {x, nonneg}]] === {1, 1, 1, 1, 1, 1, 1, 2, 2, 3}];
(* P_J = { h != 0 : h (lambda_F - lambda_F')/2 in N^7 \ 0 for some ordered pair } = union over the pairs of (1/g) (Z \ 0) *)
PJin[x_] := x != 0 && AnyTrue[nonneg, Module[{v = #[[3]]}, AllTrue[x v, IntegerQ] && (Min[x v] >= 0 && Max[x v] > 0 || Max[x v] <= 0 && Min[x v] < 0)] &];
gridH = Range[-3, 3, 1/12];
PJgrid = Select[gridH, PJin];
chk["P_J = (Z/2 union Z/3) \\ {0} (tested exactly on the grid (1/12)Z in [-3, 3]); real; min |h| = 1/3; P_J in Re h < 0 = (Z/2 union Z/3)_{<0}",
  PJgrid === Select[gridH, # != 0 && (IntegerQ[2 #] || IntegerQ[3 #]) &] && gens === {1, 2, 3} && Min[Abs[PJgrid]] == 1/3];
(* lower neighbour of each point column: the component F' with u_p - u_F' in N^7 \ 0 of the highest level *)
lowerOf = Table[Module[{cand = Select[Range[7], # != p && Min[u7[[p]] - u7[[#]]] >= 0 && Max[u7[[p]] - u7[[#]]] > 0 &]}, Last[SortBy[cand, lev7[[#]] &]]], {p, 6}];
Print["  lower neighbours: ", Table[comps[[p]] -> comps[[lowerOf[[p]]]], {p, 6}], ";  differences ", Table[u7[[p]] - u7[[lowerOf[[p]]]], {p, 6}]];
resPts[p_, hmin_] := Module[{v = u7[[p]] - u7[[lowerOf[[p]]]], g}, g = GCD @@ v; Table[-k/g, {k, 1, Floor[-hmin g]}]];
gammaPoles[w_, hmin_] := Sort[Select[Union[Table[-2 n/(-w[[1]]), {n, 1, Ceiling[-hmin (-w[[1]])/2]}]], # >= hmin &]];  (* Gamma(-a1 h/2), a1 < 0 *)
okPoles = Table[Sort[resPts[p, -3]] === gammaPoles[wts[[p]], -3] && SubsetQ[PJgrid, gammaPoles[wts[[p]], -3]], {p, 6}];
Print["  poles of G_p in [-3, 0): ", Table[comps[[p]] -> gammaPoles[wts[[p]], -3], {p, 6}]];
chk["for every point column, the poles of G_p in [-3, 0) (from Gamma(-a1 h/2); Gamma(-a2 h/2) and 1/Gamma(-h) have none there) are exactly the resonance points h (varpi_p - varpi_lower) in -N^7 \\ 0, and lie in P_J",
  And @@ okPoles && AllTrue[wts, #[[1]] < 0 && #[[2]] > 0 &]];
chk["the 1_C column's H_{-1-h} = psi(-h) + gamma has no pole in Re h < 0, the omega_C column none at all: A^{-1}_pred is holomorphic on Omega = {Re h < 0} \\ P_J",
  TrueQ[FullSimplify[HarmonicNumber[-1 - hh] == EulerGamma + PolyGamma[0, -hh]]] &&
   AllTrue[{-1/3, -1/2, -7/5, -5/2}, TrueQ[FullSimplify[HarmonicNumber[-1 - #] == EulerGamma + PolyGamma[0, -#]]] &]];
ctrl["a Gamma(4h) factor would have the pole -1/4, which is not in P_J", ! PJin[-1/4]];
ctrl["with the p6 weights (-6, 8) replaced by (-4, 6) the p6 column's poles no longer match its resonance points", Sort[resPts[5, -3]] =!= gammaPoles[{-4, 6}, -3]];
colRes = Table[Module[{F = If[e <= 6, e, 7]}, Select[gridH, # != 0 && AnyTrue[Range[7], Function[Fp, Fp != F && Module[{v = (lam7[[F]] - lam7[[Fp]])/2}, AllTrue[# v, IntegerQ] && Min[# v] >= 0 && Max[# v] > 0]]] &]], {e, 8}];
Print["  column-wise resonance points in [-3, 3] (h with h (lambda_F - lambda_F')/2 in N^7 \\ 0 for the column's own F): ", Table[colNames[[e]] -> colRes[[e]], {e, 8}]];

Global`pkgPut[<|"colNames" -> colNames, "comps" -> comps, "pts" -> ("pts" /. fx), "lamAll" -> lamAll, "varpi" -> varpi, "varpiMinusOmega3" -> varpi - ConstantArray[om3, 8],
   "levels" -> levels, "phasesOverPi" -> phases/Pi, "Dynkin" -> Join[DynF, {DC}], "W0" -> W0, "posRoots" -> posR, "nonnegPairs" -> nonneg,
   "lowerOf" -> lowerOf, "Gp" -> Table[Gp[wts[[p]]], {p, 6}], "colRes" -> colRes, "JleadPath" -> JleadPath,
   "note" -> "e7-jz-a.wls output: symbols hh (= hbar = h), tt (= t); JleadPath = the leading terms along X(t) with z = 2/hh"|>,
  FileNameJoin[{myDir, "data", "e7-jz-a.m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
