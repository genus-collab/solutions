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
(* e7-jz-b.wls -- agent p3 (E7 large radius, workflow 1), 6 Oct 2026.  The instanton corrections of the E7 J^Z, column by column, EXACTLY.
   Setting (nu = 1, h = 2/z): X = sum_l y_l alpha_l, x_k = <alpha_k, X>, Q_k = e^{-x_k}, Q^b = e^{-<b, X>}; the QDE of Z (Bryan-Gholampour,
   eq:cres, |G| = 48) z d_a d_b Phi = c0_ab Phi/z + sum_c c^c_ab(Q) d_c Phi, d_a = d/dy_a, c0 = -48 C, c^c_ab = sum_{g>0} <a_a,g><a_b,g> g_c Theta(Q^g).
   The column of a fixed component F is  Phi_F = e^{<lambda_F, X>/z} sum_b Q^b (A_b + B_b x_3),  b in N^7, with
      points and 1_C: A_0 = z, B_0 = 0  (J^Z_e = z kappa_e (1 + delta_e), [Q^b] delta_e = A_b/z);
      omega_C:        A_0 = 0, B_0 = -1 (J^Z_omega = -x_3 kappa_C (1 + delta_C) + z kappa_C delta'_C: B_b = -[Q^b] delta_C, A_b = z [Q^b] delta'_C).
   The coefficient of e^{<lambda/z - b, X>} gives, for each of the 28 pairs a <= b (w = lambda h/2 - b, w' = lambda h/2 - (b - m g)):
      L(w) A_b + D(w) B_b = sum_{g>0, m>=1} 2 K(g) [<g, w'> A_{b-mg} + <g, a_3> B_{b-mg}],   L(w) B_b = sum 2 K(g) <g, w'> B_{b-mg},
      L_ab(w) = z <a_a,w><a_b,w> + 48 C_ab/z - sum_g K_ab(g) <g,w>,  D_ab(w) = z (<a_a,w> C_3b + <a_b,w> C_3a) - sum_g K_ab(g) <g,a_3>.
   B1  base case b = 0 (eikonal and Jordan identity) for the eight columns; B2 the recursion through path degree b.dd <= nMax, EXACT rational
       functions of h: all 28 pair equations hold identically (one is used to solve, 27 check); control: the opposite quantum sign fails.
   B3  poles: every pole of every coefficient [Q^b] delta is h = 0 or a resonance point of the column, h (lambda_F - lambda_F')/2 in N^7 \ 0;
       and every coefficient [Q^b] delta is O(h^2) at h = 0 (the z^{-2} of the J-function).
   B4  the support rule of virtual localisation (proved by hand): [Q^b] delta_F = 0 unless supp(b) is connected in the Dynkin diagram and
       contains a curve E_k meeting F; with controls.  B5 the first instanton orders n_e (rates e^{-n_e t} along the path) and the exact
       leading coefficients; B5b the degree-one coefficients against virtual-localisation formulas derived by hand (independent of the QDE).  B6 a second implementation (the matrix recursion of the proof of lem:E6Iinst, adapted: P_b in the coordinates
       x_k, K_j(Q) = K_j(0) + sum_g g_j (Theta(Q^g) - 1) G_g) at two exact h, |b| <= 2: the delta's agree with B2.  B7 a third check, the QDE
       residual of the truncated series computed by direct differentiation at an exact h, through path degree 4.
   Arguments: [nMax] (default 5).  Writes data/e7-jz-b.m.  PASS/FAIL per check, controls that must fail, exit 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
myDir = DirectoryName[First[$ScriptCommandLine]];
PROJ = Global`pkgVProj;
args = Rest[$ScriptCommandLine]; nMax = If[Length[args] >= 1, ToExpression[args[[1]]], 5];
Print["e7-jz-b.wls   ", DateString[], "   nMax = ", nMax];

gd = Global`pkgGet[PROJ <> "/scripts/data/e7/e7-group-data.m"]; {Cart, marks} = {"Cart", "marks"} /. gd;
fx = Global`pkgGet[PROJ <> "/work/eki/data/e7lg-fix.m"]; {lamP, lamC, pts} = {"lamP", "lamC", "pts"} /. fx;
rk = 7; nG = 48; dd = {1, 1, 1, 2, 3, 4, 5}; simple = IdentityMatrix[rk];
pr[u_, v_] := u . Cart . v;
refl[i_, b_] := b - (Cart . b)[[i]] simple[[i]];
posR = SortBy[Select[FixedPoint[Union[#, Flatten[Table[refl[i, b], {i, rk}, {b, #}], 1]] &, simple], Min[#] >= 0 &], {Total[#] &, Identity}];
chk["63 positive roots of E7 (reflection closure)", Length[posR] == 63];
pairs = Flatten[Table[{a, b}, {a, rk}, {b, a, rk}], 1];
KP = Association[Table[g -> Table[(Cart . g)[[p[[1]]]] (Cart . g)[[p[[2]]]], {p, pairs}], {g, posR}]];
Cpair = Table[Cart[[p[[1]], p[[2]]]], {p, pairs}];
C3A = Table[Cart[[3, p[[2]]]], {p, pairs}]; C3B = Table[Cart[[3, p[[1]]]], {p, pairs}];
Kb3 = Sum[KP[g] pr[g, simple[[3]]], {g, posR}];
bList[n_] := SortBy[Select[Tuples[Table[Range[0, Floor[n/dd[[k]]]], {k, rk}]], # . dd <= n &], {# . dd &, Identity}];
colNames = Join[pts[[All, 1]], {"1_C", "omega_C"}];
colLam = Join[lamP, {lamC, lamC}];
lam7 = Join[lamP, {lamC}];
colF = {1, 2, 3, 4, 5, 6, 7, 7};                      (* the fixed component of each column (7 = C) *)
types = Join[Table[{lamP[[p]], 2/hh, 0}, {p, 6}], {{lamC, 2/hh, 0}, {lamC, 0, -1}}];
(* one step of the recursion; generic in h (symbol hh) or exact numeric hv; qs = sign of the quantum corrections *)
stepB[lam_, b_, A_, B_, hv_, qs_] := Module[{z = 2/hv, w, aw, Lv, Dv, rA = ConstantArray[0, 28], rB = ConstantArray[0, 28], bp, m, k, Ab, Bb, wp},
   w = lam hv/2 - b; aw = Cart . w;
   Lv = Together[z aw[[pairs[[All, 1]]]] aw[[pairs[[All, 2]]]] + nG Cpair/z - Sum[KP[g] pr[g, w], {g, posR}]];
   Dv = Together[z (aw[[pairs[[All, 1]]]] C3A + aw[[pairs[[All, 2]]]] C3B) - Kb3];
   Do[m = 1; bp = b - g;
    While[Min[bp] >= 0, wp = lam hv/2 - bp;
     rA += 2 qs KP[g] (pr[g, wp] A[bp] + pr[g, simple[[3]]] B[bp]); rB += 2 qs KP[g] pr[g, wp] B[bp]; m++; bp = b - m g], {g, posR}];
   rA = Together[rA]; rB = Together[rB];
   k = SelectFirst[Range[28], Lv[[#]] =!= 0 &];
   Bb = Together[rB[[k]]/Lv[[k]]]; Ab = Together[(rA[[k]] - Dv[[k]] Bb)/Lv[[k]]];
   {Ab, Bb, Count[Together[Join[Lv Ab + Dv Bb - rA, Lv Bb - rB]], x_ /; x =!= 0], k}];
runCol[{lam_, A0_, B0_}, n_, hv_, qs_] := Module[{A = <||>, B = <||>, bad = 0, r},
   A[ConstantArray[0, rk]] = A0 /. hh -> hv; B[ConstantArray[0, rk]] = B0;
   Do[If[b . dd > 0, r = stepB[lam, b, A, B, hv, qs]; A[b] = r[[1]]; B[b] = r[[2]]; bad += r[[3]]], {b, bList[n]}];
   <|"A" -> A, "B" -> B, "bad" -> bad|>];

(* ============================== B1  base case ============================== *)
section["B1  the base case b = 0 for the eight columns (eikonal and Jordan identity)"];
base = Table[Module[{lam = types[[e, 1]], A0 = types[[e, 2]], B0 = types[[e, 3]], w, aw, Lv, Dv},
    w = lam hh/2; aw = Cart . w;
    Lv = Together[(2/hh) aw[[pairs[[All, 1]]]] aw[[pairs[[All, 2]]]] + nG Cpair hh/2 - Sum[KP[g] pr[g, w], {g, posR}]];
    Dv = Together[(2/hh) (aw[[pairs[[All, 1]]]] C3A + aw[[pairs[[All, 2]]]] C3B) - Kb3];
    Count[Together[Join[Lv A0 + Dv B0, Lv B0]], x_ /; x =!= 0]], {e, 8}];
chk["at b = 0 the 28 pair equations (both parts) hold identically in h for all eight columns", base === ConstantArray[0, 8]];
ctrl["with lambda_p1 replaced by lambda_p1 + 2 alpha_1 the base case fails", Module[{lam = lamP[[2]] + 2 simple[[1]], w, aw, Lv},
   w = lam hh/2; aw = Cart . w; Lv = Together[(2/hh) aw[[pairs[[All, 1]]]] aw[[pairs[[All, 2]]]] + nG Cpair hh/2 - Sum[KP[g] pr[g, w], {g, posR}]];
   Count[Together[Lv (2/hh)], x_ /; x =!= 0] > 0]];

(* ============================== B2  the recursion ============================== *)
section["B2  the recursion through path degree " <> ToString[nMax] <> ", exact rational functions of h (" <> ToString[Length[bList[nMax]]] <> " multi-indices)"];
sols = Table[Module[{s = runCol[types[[e]], nMax, hh, 1]}, Print["  column ", colNames[[e]], ": inconsistent pair equations ", s["bad"], tm[]]; s], {e, 8}];
chk["all 28 pair equations hold identically in h for every multi-index with b.dd <= " <> ToString[nMax] <> ", all eight columns (one solves, the others check)",
  AllTrue[sols, #["bad"] == 0 &]];
negS = runCol[types[[2]], 2, hh, -1];
ctrl["with the opposite sign of the quantum corrections some pair equation fails identically (column p1, degree <= 2)", negS["bad"] > 0];
chk["the omega_C column's B-part is -1/z times the 1_C column's A-part (both are -[Q^b] delta_C)",
  AllTrue[bList[nMax], Together[sols[[8]]["B"][#] + sols[[7]]["A"][#] hh/2] === 0 &]];
chk["the point and 1_C columns have no x_3-part (B_b = 0)", AllTrue[Flatten[Table[sols[[e]]["B"] /@ bList[nMax], {e, 7}]], # === 0 &]];
(* the coefficients [Q^b] delta: points, 1_C: A_b/z; omega_C: delta_C = -B_b, delta'_C = A_b/z *)
coefD[e_, b_] := Which[e <= 7, Together[sols[[e]]["A"][b] hh/2], True, {Together[-sols[[8]]["B"][b]], Together[sols[[8]]["A"][b] hh/2]}];
nz[e_, b_] := If[e <= 7, coefD[e, b] =!= 0, coefD[e, b] =!= {0, 0}];
bNZ = Rest[bList[nMax]];

(* ============================== B3  poles and the order at h = 0 ============================== *)
section["B3  the poles of the coefficients, and their order at h = 0"];
colRes[F_, r_] := r != 0 && AnyTrue[Range[7], Function[Fp, Fp != F && Module[{v = r (lam7[[F]] - lam7[[Fp]])/2}, AllTrue[v, IntegerQ] && Min[v] >= 0 && Max[v] > 0]]];
polesOf[c_] := Module[{den = Denominator[Together[c]], fac}, fac = FactorList[den][[2 ;;, 1]];
   Join @@ Table[If[Exponent[f, hh] == 1, {-Coefficient[f, hh, 0]/Coefficient[f, hh, 1]}, If[FreeQ[f, hh], {}, {"nonlinear factor " <> ts[f]}]], {f, fac}]];
poleTab = Table[Union[Flatten[Table[polesOf /@ Flatten[{coefD[e, b]}], {b, bNZ}]]], {e, 8}];
Do[Print["  column ", colNames[[e]], ": poles of the coefficients [Q^b] delta (b.dd <= ", nMax, "): ", poleTab[[e]]], {e, 8}];
chk["every pole of every coefficient is a rational number r != 0 with r (lambda_F - lambda_F')/2 in N^7 \\ 0 for some other fixed component F' (the column's own resonance points; in particular in P_J), and h = 0 is not a pole",
  AllTrue[Range[8], Function[e, AllTrue[poleTab[[e]], NumericQ[#] && colRes[colF[[e]], #] &]]]];
ctrl["the pole test is sharper than membership in Z/2 minus {0}: the E5&E6 column has the pole -1/3, which is not in Z/2", MemberQ[poleTab[[4]], -1/3] && ! IntegerQ[2 (-1/3)]];
ordOK = AllTrue[Flatten[Table[Function[c, c === 0 || ! MatchQ[Denominator[Together[c/hh^2]] /. hh -> 0, 0]] /@ Flatten[{coefD[e, b]}], {e, 8}, {b, bNZ}]], TrueQ];
chk["every coefficient [Q^b] delta is O(h^2) at h = 0 (the J-function's corrections start at z^-2)", ordOK];
ctrl["the coefficient of Q_1 in delta_p1 is not O(h^3) (so the order test is sharp)", Module[{c = coefD[2, UnitVector[rk, 1]], d0}, d0 = Denominator[Together[c/hh^3]] /. hh -> 0; c =!= 0 && d0 === 0]];

(* ============================== B4  the support rule ============================== *)
section["B4  the support rule of virtual localisation"];
adj[i_] := Select[Range[rk], # != i && Cart[[i, #]] == -1 &];
connectedQ[s_] := Module[{seen = {First[s]}, front = {First[s]}, nx}, While[front =!= {}, nx = Complement[Intersection[Union @@ (adj /@ front), s], seen]; seen = Union[seen, nx]; front = nx]; Sort[seen] === Sort[s]];
meet = Join[Table[DeleteCases[p[[2]], 0], {p, pts}], {{2, 3, 4, 7}, {2, 3, 4, 7}}];   (* the curves E_k meeting the fixed component *)
allowed[e_, b_, mt_] := Module[{s = Flatten[Position[b, _?Positive]]}, connectedQ[s] && Intersection[s, mt[[e]]] =!= {}];
forb = Table[Select[bNZ, ! allowed[e, #, meet] &], {e, 8}];
viol = Table[Select[forb[[e]], nz[e, #] &], {e, 8}];
alw = Table[Select[bNZ, allowed[e, #, meet] &], {e, 8}];
nzAllowed = Table[Count[alw[[e]], b_ /; nz[e, b]], {e, 8}];
Print["  multi-indices predicted zero (forbidden) per column: ", Length /@ forb, ";  allowed: ", Length /@ alw, ";  allowed with a nonzero coefficient: ", nzAllowed];
chk["every coefficient that the support rule predicts to vanish (supp b disconnected, or no curve of supp b meets F) vanishes identically in h, all eight columns",
  AllTrue[viol, # === {} &] && Min[Length /@ forb] > 0];
(* Run 1 (logs/e7-jz-b-1.log) also had a pre-registered heuristic "at least 2/3 of the allowed coefficients are nonzero in every column",
   which FAILED for p1 (16 of 26) and 1_C (21 of 52): the support rule is necessary, not sufficient (diagnosed by diag-supp.wls: for 1_C,
   19 of the 31 zeros are the classes without E_3, which the refined rule below explains; the others are individual zeros, e.g. the
   non-root classes alpha_2 + 2 alpha_3 at E2&E1 and alpha_1 + 2 alpha_2 at p1).  Its control "C attributed only to E_3" was not a negative
   control for the 1_C column, since the refined rule is TRUE there; it is replaced by the same control on the delta'_C part. *)
chk["non-vacuity: in every column the support rule predicts some zeros and some allowed coefficients are nonzero (counts printed above)",
  AllTrue[Length /@ forb, # > 0 &] && AllTrue[nzAllowed, # > 0 &]];
noE3 = Select[bNZ, #[[3]] == 0 &];
chk["refined rule (hand-proved: a class supported at a point of C restricts to C as a multiple of omega_C): [Q^b] delta_C = 0 unless E_3 lies in supp(b); checked on the 1_C column and on the delta_C part of omega_C (" <> ToString[Length[noE3]] <> " multi-indices without E_3)",
  AllTrue[noE3, coefD[7, #] === 0 && coefD[8, #][[1]] === 0 &] && Length[noE3] > 0];
ctrl["the refined rule is false for the delta'_C part: the coefficient of Q_2 in delta'_C is nonzero", coefD[8, UnitVector[rk, 2]][[2]] =!= 0];
wrongMeet = ReplacePart[meet, 5 -> {5}];   (* attribute p6 to E_5 instead of E_6 *)
ctrl["with p6 attributed to the curve E_5 instead of E_6 the support rule is violated (the coefficient of Q_6 in delta_p6 is nonzero)",
  Select[Select[bNZ, ! allowed[5, #, wrongMeet] &], nz[5, #] &] =!= {}];
ctrl["with C attributed only to E_3 (forgetting the curves E_2, E_4, E_7 that meet it) the support rule is violated by the omega_C column (delta'_C)",
  Select[Select[bNZ, ! allowed[8, #, ReplacePart[meet, 8 -> {3}]] &], nz[8, #] &] =!= {}];

(* ============================== B5  rates and leading coefficients ============================== *)
section["B5  the first instanton order of each column along the path and its exact coefficients"];
rates = Table[Min[(# . dd) & /@ Select[bNZ, nz[e, #] &]], {e, 8}];
Print["  first orders n_e (delta_e = O(e^{-n_e t}) along the path): ", Thread[colNames -> rates]];
chk["the first orders are (E2&E1, p1, E4&E5, E5&E6, p6, p7, 1_C, omega_C) = (1, 1, 2, 3, 4, 5, 1, 1): the smallest <b, d> over the allowed b",
  rates === {1, 1, 2, 3, 4, 5, 1, 1} && rates === Table[Min[(# . dd) & /@ alw[[e]]], {e, 8}]];
ctrl["with p6 attributed to E_5 the predicted first order of p6 would be 3, not the observed 4", Min[(# . dd) & /@ Select[bNZ, allowed[5, #, ReplacePart[meet, 5 -> {5}]] &]] == 3 && rates[[5]] == 4];
lead = Table[Select[bNZ, # . dd == rates[[e]] && nz[e, #] &], {e, 8}];
leadCoef = Table[Table[b -> Factor[coefD[e, b]], {b, lead[[e]]}], {e, 8}];
Do[Print["  ", colNames[[e]], ": ", Table[ts[l[[1]]] -> ts[l[[2]]], {l, leadCoef[[e]]}]], {e, 8}];
qPhase[b_] := Exp[2 Pi I (b . marks)/48];       (* Q^b at X(t) = q^b e^{-<b, d> t}, q^b = e^{2 pi i b.marks/48} *)
leadPath = Table[Total[Table[(Flatten[{coefD[e, b]}]) qPhase[b], {b, lead[[e]]}]], {e, 8}];
Print["  leading relative corrections along the path, delta_e(X(t)) = e^{-n_e t} x (these) + O(e^{-(n_e + 1) t}) (omega_C: {delta_C, delta'_C}): "];
Do[Print["    ", colNames[[e]], ": ", ts[Simplify[leadPath[[e]]]]], {e, 8}];

(* ============================== B5b  degree-one localisation (independent of the QDE) ============================== *)
section["B5b  the degree-one coefficients against the virtual-localisation formulas derived by hand (report, lemma P3.2(e))"];
(* M_{0,1}(Z, [E_k]) = E_k (position of the marked point), obstruction H^1(E_k, O(-2)) of weight 2.  At an isolated fixed point p of E_k with
   tangent weight w along E_k and w' = 2 - w normal to it: [Q_k] delta_p = 2 w'/(z (z + w)).  For the fixed curve C = E_3:
   [Q_3] delta_C = 4/z^2, [Q_3] delta'_C = -(4/z^2)(1 + 2/z) (psi = -2 omega_C, e(N_C) = 2 - 2 omega_C); for E_k meeting C (k = 2, 4, 7;
   tangent weight 2 at the point of C): [Q_k] delta_C = 0, [Q_k] delta'_C = 2/(z (z + 2)). *)
zS = 2/hh;
locPairs = Flatten[Table[Module[{p = pts[[e]]}, Table[{e, p[[2, i]], p[[3, i]]}, {i, Select[{1, 2}, p[[2, #]] != 0 &]}]], {e, 6}], 1];
locPt = Table[Together[coefD[lp[[1]], UnitVector[rk, lp[[2]]]] - 2 (2 - lp[[3]])/(zS (zS + lp[[3]]))], {lp, locPairs}];
Print["  point/curve pairs (column, k, tangent weight of E_k at the point): ", locPairs];
chk["for all 9 pairs (isolated fixed point p, curve E_k through p) the recursion gives [Q_k] delta_p = 2 w'/(z (z + w)) exactly (degree-one localisation)",
  Length[locPairs] == 9 && AllTrue[locPt, # === 0 &]];
locC = {Together[coefD[7, UnitVector[rk, 3]] - 4/zS^2], Together[coefD[8, UnitVector[rk, 3]] - {4/zS^2, -(4/zS^2) (1 + 2/zS)}],
   Table[Together[coefD[8, UnitVector[rk, k]] - {0, 2/(zS (zS + 2))}], {k, {2, 4, 7}}]};
chk["for C: [Q_3] delta_C = 4/z^2, [Q_3] delta'_C = -(4/z^2)(1 + 2/z), and [Q_k] (delta_C, delta'_C) = (0, 2/(z(z+2))) for k = 2, 4, 7, exactly",
  AllTrue[Flatten[locC], # === 0 &]];
ctrl["with w' and w exchanged in the point formula (2 w/(z (z + w')))) the comparison fails",
  ! AllTrue[Table[Together[coefD[lp[[1]], UnitVector[rk, lp[[2]]]] - 2 lp[[3]]/(zS (zS + 2 - lp[[3]]))], {lp, locPairs}], # === 0 &]];
ctrl["with the obstruction weight 1 instead of 2 (half the formula) the C comparison fails", Together[coefD[7, UnitVector[rk, 3]] - 2/zS^2] =!= 0];

(* ============================== B6  second implementation: the matrix recursion ============================== *)
section["B6  the matrix recursion (proof of lem:E6Iinst adapted to E7) at two exact h, |b| <= 2"];
Kab[a_, b_, g_] := (Cart . g)[[a]] (Cart . g)[[b]];
Cm0 = Table[Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[1, c + 1]] = KroneckerDelta[a, c], {c, rk}];
     Do[m[[b + 1, 1]] = -nG Cart[[a, b]]; Do[m[[b + 1, c + 1]] = Sum[Kab[a, b, g] g[[c]], {g, posR}], {c, rk}], {b, rk}]; m], {a, rk}];
Cinv = Inverse[Cart]; K0 = Table[Sum[Cinv[[j, a]] Cm0[[a]], {a, rk}], {j, rk}];
Gm[g_] := Module[{m = ConstantArray[0, {8, 8}]}, Do[m[[b + 1, c + 1]] = (Cart . g)[[b]] g[[c]], {b, rk}, {c, rk}]; m];
GmA = Association[Table[g -> Gm[g], {g, posR}]];
Dyn = Join[Cart . # & /@ lamP, {Cart . lamC}];
matRec[hv_, nb_] := Module[{P = <|ConstantArray[0, rk] -> IdentityMatrix[8]|>, bs, ops, rhs, X, sys, vec, bad = 0},
   bs = SortBy[Select[Tuples[Range[0, nb], rk], 0 < Total[#] <= nb &], Total];
   Do[ops = Table[-b[[j]] IdentityMatrix[64] - (hv/2) (KroneckerProduct[K0[[j]], IdentityMatrix[8]] - KroneckerProduct[IdentityMatrix[8], Transpose[K0[[j]]]]), {j, rk}];
    rhs = Table[(hv/2) Sum[Module[{s = 0, m = 1, bp = b - g}, While[Min[bp] >= 0, s += 2 g[[j]] GmA[g] . P[bp]; m++; bp = b - m g]; s], {g, posR}], {j, rk}];
    sys = Join @@ ops; vec = Join @@ (Flatten /@ rhs);
    X = LinearSolve[sys, vec];
    If[Count[sys . X - vec, x_ /; x =!= 0] > 0 || MatrixRank[sys] < 64, bad++];
    P[b] = Partition[X, 8], {b, bs}];
   <|"P" -> P, "bad" -> bad, "bs" -> bs|>];
deltaFromP[Pb_, e_] := Which[e <= 7, Pb[[1]] . Prepend[Dyn[[colF[[e]]]], 1], True, {Pb[[1]] . Prepend[Dyn[[7]], 1], Pb[[1]] . Prepend[-Cart[[3]], 0]}];
hTest = {-1/50 - I, 3/7 + 2 I/5};
Do[Module[{mr = matRec[hv, 2], cmp, sc},
   cmp = Table[Module[{dm = deltaFromP[mr["P"][b], e], ds = Flatten[{coefD[e, b]}] /. hh -> hv}, Flatten[{dm}] - ds], {e, 8}, {b, Select[mr["bs"], # . dd <= nMax &]}];
   sc = Select[mr["bs"], # . dd <= nMax &];
   Print["  h = ", ts[hv], ": ", Length[mr["bs"]], " multi-indices, ", Length[sc], " of them compared; inconsistent or singular systems: ", mr["bad"], tm[]];
   chk["h = " <> ts[hv] <> ": every P_b (|b| <= 2) is the unique solution of its 7 x 64 overdetermined system, exactly", mr["bad"] == 0];
   chk["h = " <> ts[hv] <> ": the delta's from P_b (delta_p = (P_b)_{0.} (1, D_p), delta'_C = (P_b)_{0.} (0, -C_3.)) equal those of the scalar recursion, all eight columns",
    AllTrue[Flatten[cmp], # === 0 &]];
   If[hv === hTest[[1]], ctrl["with the formula for delta'_C using (0, +C_3.) the matrix and scalar results differ",
     ! AllTrue[Flatten[Table[(mr["P"][b][[1]] . Prepend[Cart[[3]], 0]) - (coefD[8, b][[2]] /. hh -> hv), {b, sc}]], # === 0 &]]]], {hv, hTest}];

(* ============================== B7  third check: the QDE residual by direct differentiation ============================== *)
section["B7  the QDE residual of the truncated series, by direct differentiation, at h = -1/50 - i, through path degree 4"];
n7 = Min[4, nMax]; hv7 = -1/50 - I; z7 = 2/hv7; Qv = Array[qv, rk];
wdeg[mono_] := Exponent[mono /. Thread[Qv -> s7^dd Qv], s7];
truncP[expr_] := Module[{ex = Expand[expr]}, If[ex === 0, 0, Total[Select[If[Head[ex] === Plus, List @@ ex, {ex}], Exponent[# /. Thread[Qv -> s7^dd Qv], s7] <= n7 &]]]];
ccQ = Table[truncP[Sum[Kab[a, b, g] g[[c]] (1 + 2 Sum[Times @@ (Qv^(m g)), {m, 1, n7}]), {g, posR}]], {a, rk}, {b, rk}, {c, rk}];
dOp[a_, F_, lam_] := (hv7/2) (Cart . lam)[[a]] F + Sum[-Cart[[k, a]] Qv[[k]] D[F, Qv[[k]]], {k, rk}] + Cart[[3, a]] D[F, x3];
res7 = Table[Module[{lam = colLam[[e]], F, r},
    F = Sum[Times @@ (Qv^b) ((sols[[e]]["A"][b] /. hh -> hv7) + (sols[[e]]["B"][b] /. hh -> hv7) x3), {b, bList[n7]}];
    r = Table[truncP[z7 dOp[a, dOp[b, F, lam], lam] - (-nG Cart[[a, b]]) F/z7 - Sum[ccQ[[a, b, c]] dOp[c, F, lam], {c, rk}]], {a, rk}, {b, a, rk}];
    Count[Flatten[r], x_ /; x =!= 0]], {e, 8}];
Print["  nonzero residual entries per column: ", res7, tm[]];
chk["the truncated series of all eight columns solve the QDE exactly through path degree " <> ToString[n7] <> " (residual computed by direct differentiation)", res7 === ConstantArray[0, 8]];
ctrl["with the coefficient of Q_1 in the p1 column changed by 1 the residual through degree " <> ToString[n7] <> " is nonzero",
  Module[{lam = colLam[[2]], F, r}, F = Sum[Times @@ (Qv^b) (sols[[2]]["A"][b] /. hh -> hv7), {b, bList[n7]}] + qv[1];
   r = Table[truncP[z7 dOp[a, dOp[b, F, lam], lam] - (-nG Cart[[a, b]]) F/z7 - Sum[ccQ[[a, b, c]] dOp[c, F, lam], {c, rk}]], {a, rk}, {b, a, rk}];
   Count[Flatten[r], x_ /; x =!= 0] > 0]];

Global`pkgPut[<|"nMax" -> nMax, "colNames" -> colNames, "bList" -> bList[nMax],
   "coef" -> Table[colNames[[e]] -> Association[Table[b -> coefD[e, b], {b, bNZ}]], {e, 8}],
   "rates" -> rates, "leadCoef" -> leadCoef, "leadPath" -> leadPath, "poles" -> Thread[colNames -> poleTab], "meet" -> meet,
   "note" -> "e7-jz-b.wls: coef[[col]][b] = [Q^b] delta_e (points, 1_C) or {[Q^b] delta_C, [Q^b] delta'_C} (omega_C), exact rational functions of hh (= hbar); Q^b = e^{-<b, X>}; along X(t), Q^b = e^{2 pi i b.marks/48} e^{-b.dd t}; rates = first instanton order n_e; leadPath = coefficient of e^{-n_e t} in delta_e(X(t))"|>,
  FileNameJoin[{myDir, "data", "e7-jz-b.m"}]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
