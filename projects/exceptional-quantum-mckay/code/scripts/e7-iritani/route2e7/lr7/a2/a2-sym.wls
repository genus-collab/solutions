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
(* a2-sym.wls -- agent a2, E7 corner integrals: the EXACT part (symbolic identities; no quadrature).
   S1  the A3 arm of E7 (nodes 4,5,6) and the local equation of the corner p6: root monomials, arm product, the grade-zero orbit sums
       (arm polynomial = quartic), the scale weight varpi_p6 = lamP(p6)/2 = 4 omega_6 = omega_3 + alpha_4 + 2 alpha_5 + 3 alpha_6, the exact
       affine chart of the quartic, lambda^ex = -lambda e^theta, the model v^4 - v^3 - lambda = 0, its critical values (0 and -27/256),
       the double root 3/4 = the root of largest modulus (collision f1 = f2, wall of alpha_6).
   S2  the model one-forms of every positive root gamma at the eight E7 corners (anti-invariant parts), from the root monomials.
   S3  the closed forms: Beta forms = Laurent polynomial x G (A1, A2 of E6; A3 new), FullSimplify and 60-digit spot checks; the uniform
       A_n Beta forms reproduce E6's A1, A2 and give the A3 forms; Laurent integrality; the column factor of A^{-1}_pred for (-6,8) is G3/z.
   S4  the relations: sum of the four gap-0 passages = 0; P0[v1] - P0[v4] = K - Kin; hairpins (P_{k+1} - P_k)[x] for k = 0..11;
       the passage of a root for n = 0..11 (symbolic in a, b, c); E6's relations re-derived.
   S5  controls (wrong Gamma factor, wrong relabelling, wrong coefficients) must be detected.
   Inputs (read only): PROJECT/scripts/data/e7/e7-group-data.m (Cart, marks), PROJECT/work/eki/data/e7lg-fix.m (lamP, lamC, Cinv),
   PROJECT/work/eki/data/e7lg-k2.m (the p6 column factor of A^{-1}_pred). *)
$HistoryLength = 0;
a2Dir = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
Global`pkgGet[a2Dir <> "a2-lib.wl"];
proj = Global`pkgVProj;
Print["a2-sym.wls   ", DateString[]];
gd = Global`pkgGet[proj <> "/scripts/data/e7/e7-group-data.m"];
fx = Global`pkgGet[proj <> "/work/eki/data/e7lg-fix.m"];
k2 = Global`pkgGet[proj <> "/work/eki/data/e7lg-k2.m"];
Cart = "Cart" /. gd; marks = "marks" /. gd; dd = {1, 1, 1, 2, 3, 4, 5};
Cinv = Inverse[Cart];
omega[i_] := Cinv[[i]];                                  (* fundamental weight in root coordinates *)
dyn[r_] := r . Cart;                                     (* Dynkin labels of a weight given in root coordinates *)
refl[k_, r_] := r - dyn[r][[k]] UnitVector[7, k];
orbitUnder[gens_, r0_] := FixedPoint[Union[#, Flatten[Table[refl[k, x], {k, gens}, {x, #}], 1]] &, {r0}];
posRoots = "posRoots" /. gd;

section["S1  the A3 arm and the local equation of the corner p6"];
chk["S1a: Cart is the E7 Cartan matrix of the project labelling (chain 1-2-3-4-5-6, node 7 on node 3), Cinv = e7lg-fix.m Cinv, marks (2,3,4,3,2,1,2)",
  Cart == {{2, -1, 0, 0, 0, 0, 0}, {-1, 2, -1, 0, 0, 0, 0}, {0, -1, 2, -1, 0, 0, -1}, {0, 0, -1, 2, -1, 0, 0}, {0, 0, 0, -1, 2, -1, 0}, {0, 0, 0, 0, -1, 2, 0}, {0, 0, -1, 0, 0, 0, 2}} &&
   Cinv == ("Cinv" /. fx) && marks == {2, 3, 4, 3, 2, 1, 2}];
(* root monomials: e^{<alpha_k, X'>} = (1/Q_k) prod_j w_j^{C_kj} *)
rm[k_] := (1/Q[k]) Product[w[j]^Cart[[k, j]], {j, 7}];
ee = {w[1], Q[1] w[2]/w[1], Q[1] Q[2] w[3]/w[2]};
ff = {w[6], Q[6] w[5]/w[6], Q[6] Q[5] w[4]/w[5], Q[6] Q[5] Q[4] w[3]/w[4]};
gg = {w[7], Q[7] w[3]/w[7]};
chk["S1b: root monomials: e^<a1,X'> = e1/e2, e^<a2,X'> = e2/e3, e^<a6,X'> = f1/f2, e^<a5,X'> = f2/f3, e^<a4,X'> = f3/f4, e^<a7,X'> = g1/g2, e^<a3,X'> = w3^2/(Q3 w2 w4 w7)",
  Simplify[{rm[1] - ee[[1]]/ee[[2]], rm[2] - ee[[2]]/ee[[3]], rm[6] - ff[[1]]/ff[[2]], rm[5] - ff[[2]]/ff[[3]], rm[4] - ff[[3]]/ff[[4]], rm[7] - gg[[1]]/gg[[2]],
     rm[3] - w[3]^2/(Q[3] w[2] w[4] w[7])}] === {0, 0, 0, 0, 0, 0, 0}];
chk["S1c: arm products e1 e2 e3 = Q1^2 Q2 w3, f1 f2 f3 f4 = Q6^3 Q5^2 Q4 w3, g1 g2 = Q7 w3",
  Simplify[{Times @@ ee - Q[1]^2 Q[2] w[3], Times @@ ff - Q[6]^3 Q[5]^2 Q[4] w[3], Times @@ gg - Q[7] w[3]}] === {0, 0, 0}];
(* grade-zero orbit sums: sum over W_A3 omega_i of Q^{m} w^{dyn} *)
orbSum[i_, gens_] := Module[{orb = orbitUnder[gens, omega[i]]},
   {Length[orb], Total[(Product[Q[k]^(omega[i] - #)[[k]], {k, 7}] Product[w[j]^dyn[#][[j]], {j, 7}]) & /@ orb],
    AllTrue[orb, (AllTrue[omega[i] - #, IntegerQ[#] && # >= 0 &] && (omega[i] - #)[[3]] == 0) &]}];
o6 = orbSum[6, {4, 5, 6}]; o5 = orbSum[5, {4, 5, 6}]; o4 = orbSum[4, {4, 5, 6}];
esym[k_, l_] := SymmetricPolynomial[k, l];
Print["  W(A3)-orbit sizes of omega_6, omega_5, omega_4: ", {o6[[1]], o5[[1]], o4[[1]]}];
chk["S1d: the W(A3)-orbits of omega_6, omega_5, omega_4 (sizes 4, 6, 4, alpha_3-grade 0, m >= 0) sum to e1(f), e2(f)/Q6, e3(f)/(Q6^2 Q5)",
  {o6[[1]], o5[[1]], o4[[1]]} == {4, 6, 4} && o6[[3]] && o5[[3]] && o4[[3]] &&
   Simplify[{o6[[2]] - esym[1, ff], o5[[2]] - esym[2, ff]/Q[6], o4[[2]] - esym[3, ff]/(Q[6]^2 Q[5])}] === {0, 0, 0}];
(* hence the arm polynomial prod (mu - f_i) = mu^4 - b1 mu^3 + Q6 b2 mu^2 - Q6^2 Q5 b3 mu + Q6^3 Q5^2 Q4 w3 *)
chk["S1e: prod_i (mu - f_i) = mu^4 - s6 mu^3 + Q6 s5 mu^2 - Q6^2 Q5 s4 mu + Q6^3 Q5^2 Q4 w3 with (s6, s5, s4) the grade-zero orbit sums",
  Simplify[Expand[Times @@ (mu - # & /@ ff)] - (mu^4 - o6[[2]] mu^3 + Q[6] o5[[2]] mu^2 - Q[6]^2 Q[5] o4[[2]] mu + Q[6]^3 Q[5]^2 Q[4] w[3])] === 0];
(* the scale weight *)
lamP = "lamP" /. fx; ptN = "pts" /. fx;
vp6 = lamP[[5]]/2;
Print["  pts[[5]] = ", ptN[[5]], ";  varpi_p6 = lamP/2 = ", vp6, ";  omega_3 = ", omega[3], ";  4 omega_6 = ", 4 omega[6]];
chk["S1f: varpi_p6 = lamP(p6)/2 = 4 omega_6 = omega_3 + alpha_4 + 2 alpha_5 + 3 alpha_6 (root coordinates); kappa_p6 = kappa_C/(Q4 Q5^2 Q6^3)",
  ptN[[5, 1]] === "p6" && ptN[[5, 3]] == {-6, 8} && vp6 == 4 omega[6] && vp6 - omega[3] == {0, 0, 0, 1, 2, 3, 0} && ("lamC" /. fx)/2 == omega[3]];
Module[{lev = vp6 . dd, ph = -(2 Pi/48) vp6 . marks},
  Print["  level <varpi_p6, d> = ", lev, ",  phase Im<varpi_p6, xi> = ", ph, ";  level of C = ", omega[3] . dd, ", phase of C = ", -(2 Pi/48) omega[3] . marks];
  chk["S1g: level of p6 = 122, phase = -6 pi (kappa_p6 real positive along the path); C: level 102, phase -67 pi/12", lev == 122 && ph == -6 Pi && omega[3] . dd == 102 && -(2 Pi/48) omega[3] . marks == -67 Pi/12]];
(* the exact affine chart: mu = b1 (s v + c), s = 1 - 4c, 6c^2 - 3c + al = 0; quartic/b1^4 = v^4 - v^3 + al v^2 - be v + ga *)
Module[{v, quart, sub, lex, eps, cc, s, al, be, ga, res},
  quart = v^4 - v^3 + al v^2 - be v + ga;
  s = 1 - 4 cc;
  sub = Expand[(quart /. v -> s v + cc)];
  lex = (cc^4 - cc^3 + al cc^2 - be cc + ga)/s^4; eps = (4 cc^3 - 3 cc^2 + 2 al cc - be)/s^3;
  res = Simplify[(sub - s^4 (v^4 - v^3 + eps v + lex)) /. al -> 3 cc - 6 cc^2];
  chk["S1h: exact chart: with s = 1 - 4c and 6c^2 - 3c + alpha = 0, quartic(s v + c) = s^4 (v^4 - v^3 + eps v + lambda^ex), eps = (4c^3 - 3c^2 + 2 alpha c - beta)/s^3, lambda^ex = (c^4 - c^3 + alpha c^2 - beta c + gamma)/s^4",
   res === 0];
  (* small-alpha root c = alpha/3 + ..., so eps = alpha^2/3 - beta + O(alpha^3) *)
  Module[{cS = Normal[Series[(3 - Sqrt[9 - 24 al])/12, {al, 0, 4}]]},
   chk["S1i: the root c(alpha) = (3 - sqrt(9 - 24 alpha))/12 = alpha/3 + ... solves 6c^2 - 3c + alpha = 0; eps is linear in beta with eps = alpha^2/3 + O(alpha^3) - beta (1 + O(alpha))",
    Simplify[6 ((3 - Sqrt[9 - 24 al])/12)^2 - 3 (3 - Sqrt[9 - 24 al])/12 + al] === 0 &&
     Simplify[Normal[Series[(eps /. be -> 0) /. cc -> cS, {al, 0, 2}]] - al^2/3] === 0 &&
     Simplify[(D[eps, be] /. cc -> cS) /. al -> 0] === -1 && Simplify[D[eps, {be, 2}]] === 0]];
  Print["  along the path |alpha| ~ |Q6| = delta^4, |beta| ~ |Q6^2 Q5| = delta^11: the term eps v is O(delta^8); the model drops it (a1: exact charts and rates)."]];
(* lambda^ex versus lambda: gamma b1^4 = Q6^3 Q5^2 Q4 w3 and lambda = Q4 Q5^2 Q6^3 lambda_C  =>  gamma b1^4 = -lambda (w3/(-lambda_C)) *)
Module[{lam, lamC, b1, ga},
  ga = Q[6]^3 Q[5]^2 Q[4] w[3]/b1^4; lam = Q[4] Q[5]^2 Q[6]^3 lamC;
  chk["S1j: gamma = -lambda (w3/(-lambda_C))/b1^4 exactly (lambda = Lambda/kappa_p6, lambda_C = Lambda/kappa_C); lambda_C = -w3 + O(1) at the top gives lambda^ex = -lambda e^theta, theta -> 0",
   Simplify[ga - (-lam (w[3]/(-lamC))/b1^4)] === 0]];
(* theta_p6 (the analogue of eq:E6Itheta): lambda^ex = -lambda e^theta, theta = log(-w3/lambda_C - c^3(2 - 5c) b1^4/lambda + beta c b1^4/lambda) - 4 log(b1 s) *)
Module[{lam, lamC, b1, al, be, ga, cc, s, lex, th},
  al = 3 cc - 6 cc^2; s = 1 - 4 cc;
  ga = Q[6]^3 Q[5]^2 Q[4] w[3]/b1^4; lam = Q[4] Q[5]^2 Q[6]^3 lamC;
  lex = (cc^4 - cc^3 + al cc^2 - be cc + ga)/s^4;
  th = (-w[3]/lamC - cc^3 (2 - 5 cc) b1^4/lam + be cc b1^4/lam)/(b1 s)^4;
  chk["S1j2: with alpha = 3c - 6c^2: lambda^ex = -lambda e^theta_p6, e^theta_p6 = (-w3/lambda_C - (c^3 (2 - 5c) - beta c) b1^4/lambda)/(b1 s)^4 (exact; cf. eq:E6Itheta for p1)",
   Simplify[lex - (-lam th)] === 0]];
(* the model *)
Module[{v, lam, disc, crit},
  disc = Discriminant[v^4 - v^3 - lam, v];
  crit = Union[(v^4 - v^3) /. Solve[D[v^4 - v^3, v] == 0, v]];
  Print["  model A3: lambda = v^4 - v^3;  critical values ", crit, ";  discriminant in v: ", Factor[disc]];
  chk["S1k: model v^4 - v^3 - lambda = 0 (lambda = v^3 (v - 1)): critical values exactly {0, -27/256}; discriminant = -lambda^2 (256 lambda + 27)",
   crit == {-27/256, 0} && Expand[disc + lam^2 (256 lam + 27)] === 0];
  chk["S1l: at lambda* = -27/256: v^4 - v^3 + 27/256 = (v - 3/4)^2 (v^2 + v/2 + 3/16); |3/4| > |other roots| = sqrt3/4; lambda - lambda* = (9/8)(v - 3/4)^2 + O((v-3/4)^3)",
   Expand[(v - 3/4)^2 (v^2 + v/2 + 3/16) - (v^4 - v^3 + 27/256)] === 0 && Abs[-1/4 + I/(2 Sqrt[2])] == Sqrt[3]/4 &&
    Expand[Normal[Series[(v^4 - v^3) + 27/256, {v, 3/4, 2}]] - 9/8 (v - 3/4)^2] === 0];
  chk["S1m: min over real v of v^4 - v^3 is -27/256 (so no real root for lambda < -27/256); examples: two real roots in (0,3/4), (3/4,1) at lambda = -1/20, in (-inf,0), (1,inf) at lambda = 1/3, none at -1/5",
   Length[NSolve[v^4 - v^3 == -1/5, v, Reals]] == 0 && (Sort[v /. NSolve[v^4 - v^3 == -1/20, v, Reals]] /. {x_, y_} :> (0 < x < 3/4 < y < 1)) &&
    (Sort[v /. NSolve[v^4 - v^3 == 1/3, v, Reals]] /. {x_, y_} :> (x < 0 && y > 1)) &&
    MinValue[v^4 - v^3, v] == -27/256]];
Print["  ==> the local model of p6 in lambda = Lambda/kappa_p6 is A3: v^4 - v^3 - lambda = 0, lambda* = -27/256 (NOT +27/256);",
  " with w = 1 - v it is w(1-w)^3 = -lambda (the 29 Sep prediction up to the sign of lambda)."];

section["S2  model one-forms of the positive roots at the eight E7 corners (anti-invariant parts)"];
(* <gamma, X'> = sum_j L_j log w_j + const, L = dyn(gamma); log w in terms of the independent arm variables (e1,e2,f1,f2,f3,g1,w3):
   w1 = e1, w2 = e1 e2/Q1, w4 = f1 f2 f3/(Q6^2 Q5), w5 = f1 f2/Q6, w6 = f1, w7 = g1 *)
xCoef[g_] := Module[{L = dyn[g]}, <|"e" -> {L[[1]] + L[[2]], L[[2]], 0}, "f" -> {L[[4]] + L[[5]] + L[[6]], L[[4]] + L[[5]], L[[4]], 0}, "g" -> {L[[7]], 0}|>];
anti[x_] := x - Mean[x];
pair[g_, k_] := g . Cart[[All, k]];                                       (* <gamma, alpha_k> *)
Module[{okA3 = True, okA2p1 = True, okA2p56 = True, okA1 = True},
  Do[Module[{x = xCoef[g]},
     If[anti[x["f"]] =!= cA3[{pair[g, 6], pair[g, 5], pair[g, 4]}], okA3 = False];
     If[anti[x["e"]] =!= cA2[{pair[g, 1], pair[g, 2]}], okA2p1 = False];
     If[anti[Rest[x["f"]]] =!= cA2[{pair[g, 5], pair[g, 4]}], okA2p56 = False];
     If[{(x["e"][[2]] - x["e"][[3]])/2, (x["f"][[3]] - x["f"][[4]])/2, (x["g"][[1]] - x["g"][[2]])/2} =!= {pair[g, 2], pair[g, 4], pair[g, 7]}/2, okA1 = False]],
   {g, posRoots}];
  chk["S2a: p6 (A3, (f1,f2,f3,f4)): anti-invariant part = sum c_i dlog f_i, c = ((3a+2b+c)/4, (-a+2b+c)/4, (-a-2b+c)/4, -(a+2b+3c)/4), (a,b,c) = (<g,a6>,<g,a5>,<g,a4>), all 63 positive roots", okA3];
  chk["S2b: p1 (A2, (e1,e2,e3)): c = ((2a+b)/3, (b-a)/3, -(a+2b)/3), (a,b) = (<g,a1>,<g,a2>); E5&E6 (A2, (f2,f3,f4)): the same with (a,b) = (<g,a5>,<g,a4>)", okA2p1 && okA2p56];
  chk["S2c: E2&E1 (A1, (e2,e3)), E4&E5 (A1, (f3,f4)), p7 (A1, (g1,g2)): coefficient (1/2)<g,beta_p> of dlog(x/y), beta_p = a2, a4, a7", okA1]];
chk["S2d: for gamma = beta_p the A3 one-form is dlog(v1/v2): cA3(<a6,a6>,<a6,a5>,<a6,a4>) = (1,-1,0,0); c1-c2 = a, c2-c3 = b, c3-c4 = c, sum 0 (symbolic)",
  cA3[{2, -1, 0}] == {1, -1, 0, 0} && Simplify[Module[{c = cA3[{aa, bb, cc}]}, {c[[1]] - c[[2]] - aa, c[[2]] - c[[3]] - bb, c[[3]] - c[[4]] - cc, Total[c]}]] === {0, 0, 0, 0}];

section["S3  closed forms: Beta forms = Laurent polynomial x Gamma ratio"];
Module[{ok = True, rnd, ratios},
  Do[Module[{r = FullSimplify[FunctionExpand[cfB[k][hh]/cfL[k][hh]]]}, Print["  ", StringPadRight[k, 7], " Beta form / Laurent form, FullSimplify: ", InputForm[r]];
     If[r =!= 1, ok = False]], {k, Keys[cfL]}];
  Print["  (FullSimplify proves all fifteen identities: ", ok, ")"];
  SeedRandom[20261006];
  rnd = Table[RandomReal[{-3, 3}, WorkingPrecision -> 60] + I RandomReal[{-2, 2}, WorkingPrecision -> 60], {12}];
  ratios = Flatten[Table[Abs[cfB[k][h0]/cfL[k][h0] - 1], {k, Keys[cfL]}, {h0, rnd}]];
  Print["  max |Beta/Laurent - 1| over 12 random complex h (60 digits): ", sfE[Max[ratios]]];
  chk["S3a: the Beta and Laurent forms agree to 1e-45 at 12 random complex h (all fifteen integrals: A1, A2 of E6 and the six A3 ones)", Max[ratios] < 10^-45]];
(* uniform A_n Beta forms (the derivation of REPORT.txt for general n; eps_n = n mod 2 = the canonical lift):
   K = q^eps (q^-1 - q) B(-(n+1)h, 1+h),  Kin = q^eps B(nh, 1+h),  P0[v1] (d log v) = q^(1-eps) B(-(n+1)h, 1+h) *)
Module[{Bt, gen, n, okn},
  Bt[x_, y_] := Gamma[x] Gamma[y]/Gamma[x + y];
  gen[n_] := Module[{e = Mod[n, 2]}, {qq[hh]^e (qq[hh]^-1 - qq[hh]) Bt[-(n + 1) hh, 1 + hh], qq[hh]^e Bt[n hh, 1 + hh], qq[hh]^(1 - e) Bt[-(n + 1) hh, 1 + hh]}];
  okn = {gen[1][[1]]/cfL["KA1"][hh], gen[1][[2]]/cfL["KA1in"][hh], gen[2][[1]]/cfL["KA2"][hh], gen[2][[2]]/cfL["KA2in"][hh], gen[2][[3]]/cfL["PA2_1"][hh],
     gen[3][[1]]/cfL["KA3"][hh], gen[3][[2]]/cfL["KA3in"][hh], gen[3][[3]]/cfL["PA3_1"][hh], Bt[-2 hh, 1 + hh]/(-G1[hh]), Bt[hh, -2 hh]/G1[hh]};
  Print["  uniform A_n forms / closed forms (A1 K, Kin; A2 K, Kin, P0[v1]; A3 K, Kin, P0[v1]; A1 dlog v on vL, vs), FullSimplify: ", InputForm[FullSimplify[FunctionExpand[#]] & /@ okn]];
  SeedRandom[6102026];
  Module[{rnd = Table[RandomReal[{-3, 3}, WorkingPrecision -> 60] + I RandomReal[{-2, 2}, WorkingPrecision -> 60], {12}], dev},
   dev = Max[Flatten[Table[Abs[(okn /. hh -> h0) - 1], {h0, rnd}]]];
   Print["  max deviation from 1 over 12 random complex h (60 digits): ", sfE[dev]];
   chk["S3b: the uniform A_n derivation (canonical lift i pi (n mod 2)) reproduces E6's K_A1, K_A1^in, K_A2, K_A2^in, P0_A2[v1] and gives the A3 forms (12 random h, 1e-45)",
    dev < 10^-45];
   (* A1 passage of v1 with the form d log v (not d log v/(1-v)) = -G1, and of v_s = G1: P0[vL](dlog(v/(1-v))) = -2 G1 *)
   chk["S3c: A1 with d log v: P0[v_L] = B(-2h,1+h) = -G1 and P0[v_s] = B(h,-2h) = G1, so P0[v_L](dlog(v/(1-v))) = -2 G1 = E6's value (in S3b's sample)", dev < 10^-45]]];
(* Laurent integrality and the predicted Gamma ratio *)
laurentZ[p_] := Module[{e = Expand[p q^40]}, PolynomialQ[e, q] && AllTrue[CoefficientList[e, q], IntegerQ]];
lp = <|"KA3" -> q^4 - q^-2, "KA3in" -> q^4 + q^2 + 1 + q^-2, "PA3_1" -> -(q^2 + 1 + q^-2), "PA3_2" -> q^2, "PA3_3" -> 1, "PA3_4" -> q^-2|>;
chk["S3d: the six A3 closed forms are (integer Laurent polynomials in q) x G3, and cfL agrees with these polynomials",
  AllTrue[Values[lp], laurentZ] && AllTrue[Keys[lp], Simplify[cfL[#][hh] - (lp[#] /. q -> qq[hh]) G3[hh]] === 0 &]];
Module[{cf = "AinvClosed" /. k2, wts = "wts" /. k2, col},
  col = Union[Simplify[cf[[All, 5]]/("LP" /. k2)[[5]]] /. zz -> 2/hh];
  Print["  e7lg-k2.m: point 5 = ", ("ptNames" /. k2)[[5]], ", weights ", wts[[5]], ";  A^{-1}_pred column / LP = ", InputForm[col]];
  chk["S3e: the predicted Gamma ratio of the 29 Sep note, Gamma(3h) Gamma(-4h)/Gamma(-h) = G3, is z x the column factor of A^{-1}_pred at p6 (weights (-6,8)) [e7lg-k2.m]",
   ("ptNames" /. k2)[[5]] === "p6" && wts[[5]] == {-6, 8} && Length[col] == 1 && Simplify[First[col] - G3[hh]/(2/hh)] === 0 &&
    Simplify[colF[{-6, 8}, hh] - G3[hh] hh/2] === 0]];

section["S4  relations, gap-n passages, hairpins, passages of a root (A3), and E6's relations"];
Module[{P0, K = q^4 - q^-2, Kin = q^4 + q^2 + 1 + q^-2, Pn, ok1, ok2, ok3},
  P0 = {-(q^2 + 1 + q^-2), q^2, 1, q^-2};          (* P0[v1..v4]/G3 *)
  Pn[n_, i_] := q^(2 n) If[i == 1, P0[[1]], P0[[Mod[i - 2 + n, 3] + 2]]];
  chk["S4a: sum_i P0[v_i] = 0;  P0[v1] - P0[v4] = K_A3 - K_A3^in (slide up to o_0);  P0[v1] - P0[v2] = -q^-2 (K_A3 + K_A3^in) (slide down to o_-1);  (q^2 - 1) P0[v1] = -K_A3  (exact in q)",
   Simplify[Total[P0]] === 0 && Simplify[P0[[1]] - P0[[4]] - (K - Kin)] === 0 && Simplify[P0[[1]] - P0[[2]] + q^-2 (K + Kin)] === 0 &&
    Simplify[(q^2 - 1) P0[[1]] + K] === 0];
  (* hairpin around o_k: (P_{k+1} - P_k)[x] = -q^{2k} K on v1, + q^{2k} K on v_{j+2} with j = Mod[2 - k, 3], 0 on the other two *)
  ok1 = AllTrue[Range[0, 11], Function[k, Simplify[Pn[k + 1, 1] - Pn[k, 1] + q^(2 k) K] === 0 &&
       AllTrue[{2, 3, 4}, Function[i, Simplify[Pn[k + 1, i] - Pn[k, i] - If[i - 2 == Mod[2 - k, 3], q^(2 k) K, 0]] === 0]]]];
  chk["S4b: hairpins, k = 0..11: (P_{k+1} - P_k)[v1] = -q^{2k} K_A3, (P_{k+1} - P_k)[v_{j+2}] = +q^{2k} K_A3 for j = 2 - k mod 3, 0 for the other two small labels", ok1];
  ok2 = AllTrue[Range[0, 11], Function[n, Simplify[(Sum[cA3[{aa, bb, cc}][[i]] Pn[n, i], {i, 4}] /. q -> Exp[I Pi hh]) - passA3[n, {aa, bb, cc}, hh]/G3[hh]] === 0]];
  chk["S4c: the passage of a root, n = 0..11: sum_i c_i(gamma) P_n[v_i] = q^{2n} G3 x {-a q^2 - (a+b) - (a+b+c) q^-2 | -a - (a+b) q^-2 - (a+b+c) q^2 | -a q^-2 - (a+b) q^2 - (a+b+c)} for n = 0, 1, 2 mod 3 (symbolic in a, b, c)", ok2];
  ok3 = AllTrue[Range[0, 11], Function[n, Simplify[passA3[n, {2, -1, 0}, hh]/G3[hh] - ((Pn[n, 1] - Pn[n, 2]) /. q -> Exp[I Pi hh])] === 0]];
  chk["S4d: for gamma = alpha_6 = beta_p the passage is P_n[v1] - P_n[v2] (n = 0..11)", ok3];
  (* the passage in the gap n equals q^{2n} times a gap-0 passage of a cyclically relabelled sheet: the relabelling has period 3 in the small labels *)
  chk["S4e: P_{n+3}[x] = q^6 P_n[x] for all x and n = 0..8 (the small labels return after three gaps); P_n is not q^{2n} P_0 on the small labels for n = 1, 2",
   AllTrue[Flatten[Table[Simplify[Pn[n + 3, i] - q^6 Pn[n, i]] === 0, {n, 0, 8}, {i, 4}]], TrueQ] &&
    AllTrue[{1, 2}, Function[n, Or @@ Table[Simplify[Pn[n, i] - q^(2 n) P0[[i]]] =!= 0, {i, 2, 4}]]]];
  (* top relabelling: index k (mod 4) of v^{(k)} reached by v_i in gap n *)
  Print["  top labels v^(k) reached in the gap n (n = 0..11) by (v1, v2, v3, v4): ", Table[topLabelA3[n, i], {n, 0, 11}, {i, 4}]];
  chk["S4f: the top relabelling is a bijection onto Z/4 in every gap n = 0..11 and has period 12 in n", AllTrue[Range[0, 11], Sort[Table[topLabelA3[#, i], {i, 4}]] == {0, 1, 2, 3} &] &&
    Table[topLabelA3[n + 12, i], {n, 0, 11}, {i, 4}] == Table[topLabelA3[n, i], {n, 0, 11}, {i, 4}]]];
(* E6's relations (lem:E6Icorner (d)) re-derived from the closed forms *)
chk["S4g: E6 (d): P0[vL] = K_A1 - K_A1^in, P0[v1] - P0[v2] = -(K_A2 + K_A2^in), sum P0_A2 = 0; E6 (e) passval for A2 from c(gamma) (n even and odd)",
  Simplify[{-2 - ((q^2 - 1) - (q^2 + 1)), -(1 + q^2) - q^2 + ((q^2 - q^-2) + (q^2 + 1 + q^-2)), -(1 + q^2) + q^2 + 1}] === {0, 0, 0} &&
   Simplify[Module[{c = cA2[{aa, bb}]}, {-(1 + q^2) c[[1]] + q^2 c[[2]] + c[[3]] - (-(aa + bb) - aa q^2), -(1 + q^2) c[[1]] + c[[2]] + q^2 c[[3]] - (-aa - (aa + bb) q^2)}]] === {0, 0}];

section["S5  controls"];
(* a Laurent polynomial in q = e^{i pi h} is invariant under h -> h + 2; the Beta form of K_A3 divided by a WRONG Gamma ratio is not *)
Module[{h0 = -3/10 + I/7, per},
  per[f_] := Abs[f[N[h0 + 2, 80]]/f[N[h0, 80]] - 1];
  Print["  |r(h+2)/r(h) - 1| at h = -3/10 + i/7 for r = Beta(K_A3)/G:  G3: ", sfE[per[cfB["KA3"][#]/G3[#] &]], ",  G2: ", sfE[per[cfB["KA3"][#]/G2[#] &]],
   ",  Gamma(3h)Gamma(-4h)/Gamma(-2h): ", sfE[per[cfB["KA3"][#]/(Gamma[3 #] Gamma[-4 #]/Gamma[-2 #]) &]]];
  chk["S5a: Beta(K_A3)/G3, Beta(K_A3^in)/G3 and Beta(P0[v1])/G3 are 2-periodic in h (Laurent in q) to 1e-35",
   per[cfB["KA3"][#]/G3[#] &] < 10^-35 && per[cfB["KA3in"][#]/G3[#] &] < 10^-35 && per[cfB["PA3_1"][#]/G3[#] &] < 10^-35];
  ctrl["wrong Gamma factor: Beta(K_A3)/G2 is not 2-periodic (> 1e-3)", per[cfB["KA3"][#]/G2[#] &] > 10^-3];
  ctrl["wrong Gamma factor: Beta(K_A3)/(Gamma(3h)Gamma(-4h)/Gamma(-2h)) is not 2-periodic (> 1e-3)", per[cfB["KA3"][#]/(Gamma[3 #] Gamma[-4 #]/Gamma[-2 #]) &] > 10^-3];
  ctrl["wrong Gamma factor: Beta(K_A3^in)/(Gamma(2h)Gamma(-4h)/Gamma(-h)) is not 2-periodic (> 1e-3)", per[cfB["KA3in"][#]/(Gamma[2 #] Gamma[-4 #]/Gamma[-#]) &] > 10^-3]];
Module[{P0 = {-(q^2 + 1 + q^-2), q^2, 1, q^-2}, K = q^4 - q^-2, PnWrong},
  (* a wrong relabelling: no cyclic shift of the small labels (as if they were functions of lambda) *)
  PnWrong[n_, i_] := q^(2 n) P0[[i]];
  ctrl["wrong relabelling (no shift of the small labels): the hairpin relation fails for some k in 0..2",
   ! AllTrue[Range[0, 2], Function[k, AllTrue[{2, 3, 4}, Function[i, Simplify[PnWrong[k + 1, i] - PnWrong[k, i] - If[i - 2 == Mod[2 - k, 3], q^(2 k) K, 0]] === 0]]]]];
  (* the E6 A2-type parity swap applied to A3 (swap v2 and v4 for odd n) *)
  PnWrong[n_, i_] := q^(2 n) If[OddQ[n] && i == 2, P0[[4]], If[OddQ[n] && i == 4, P0[[2]], P0[[i]]]];
  ctrl["wrong relabelling (E6-like parity swap of the small labels): the hairpin relation fails for some k in 0..2",
   ! AllTrue[Range[0, 2], Function[k, AllTrue[{2, 3, 4}, Function[i, Simplify[PnWrong[k + 1, i] - PnWrong[k, i] - If[i - 2 == Mod[2 - k, 3], q^(2 k) K, 0]] === 0]]]]];
  ctrl["wrong coefficients (the A1 pattern (1/2)<g,beta> (1,-1,0,0) for beta_p): sum c_i P0[v_i] differs from the passage of alpha_6",
   Simplify[((P0[[1]] - P0[[2]]) /. q -> Exp[I Pi hh]) - passA3[0, {2, -1, 0}, hh]/G3[hh]] === 0 &&
    Simplify[(Module[{c = {1/2, -1/2, 0, 0}}, c . P0] /. q -> Exp[I Pi hh]) - passA3[0, {2, -1, 0}, hh]/G3[hh]] =!= 0];
  ctrl["the sign of lambda*: the model v^4 - v^3 + lambda = 0 (lambda = v^3(1-v)) has critical value +27/256, not the derived -27/256",
   Union[(v^3 (1 - v)) /. Solve[D[v^3 (1 - v), v] == 0, v]] == {0, 27/256}]];
summaryExit[];
