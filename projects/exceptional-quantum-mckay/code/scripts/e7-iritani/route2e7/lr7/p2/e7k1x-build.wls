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
(* e7k1x-build.wls : P2, stage 1 of the EXACT Part K1 for E7 (G = 2O, the binary octahedral group, |G| = 48).
   Re-does sections S0-S2 of PROJECT/work/eki/eklg-clustersp.wls (which works mod p = 1008001) over the exact field K = Q(zeta_8) = Q(i, sqrt2),
   the field generated by the entries of the SU(2) matrices of 2O (all eight irreducible representations are realised over K by the
   matrices below, so the whole computation lives in K; K is a subfield of Q(zeta_48), the field of the group data).
   S0  2O = <i, (1+i+j+k)/2, (1+i)/sqrt2> as unit quaternions, the SU(2) matrices mat[g], the conjugacy classes, the eight irreducible
       representations as matrices over K; identification with the group data PROJECT/scripts/data/e7/e7-group-data.m by EXACT comparison of
       the characters in Q(zeta_48) (zet -> w^6, reduction modulo Phi_48).
   S1  T_g on R_d = C[x,y]_d, d <= 18 (direct action T_g x = g11 x + g21 y, T_g y = g12 x + g22 y, columns = images), the invariants, the
       degree-d pieces of n (the ideal of the invariants of positive degree) and the Hilbert function of R/n.
   S2  multiplicities ms(d, rho), matrix units E_ij = (dim rho/|G|) sum_g rho(g^-1)_ji T_g, weight-1 spaces U_rho(R_d) = E_11 R_d, the
       multiplication transfer (the U-coordinates of E_1k(x u), E_1k(y u)), the vanishing of the non-adjacent projections, the central
       idempotents.  All exact (see e7k1x-lib.wl for the field arithmetic).
   Writes data/e7k1x-build.m.  PASS/FAIL lines, exit 1 on failure. *)
$HistoryLength = 0;
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
Global`pkgGet[spDir <> "/e7k1x-lib.wl"];
dataDir = spDir <> "/data";
Print["e7k1x-build.wls   ", DateString[], "   E7 (2O) Part K1 over K = Q(zeta_8), stage 1"];
gd = Global`pkgGet[PROJ <> "/scripts/data/e7/e7-group-data.m"];
{irrNames, clSize, dims, chiW, nodeChar, Cart, cyc, classNames, ordersD} = {"irrNames", "clSize", "dims", "chi", "nodeChar", "Cart", "cyclotomic", "classNames", "orders"} /. gd;
ncl = Length[dims]; rk = ncl - 1; nG = Total[dims^2]; Dmax = 18;
chk["group data: |G| = 48, 8 classes and 8 irreducible representations, cyclotomic = Phi_48", nG == 48 && ncl == 8 && Length[clSize] == 8 && Expand[cyc - Cyclotomic[48, w]] === 0];

(* ---------- controls of the field arithmetic ---------- *)
chk["field arithmetic: sqrt2^2 = 2, i^2 = -1, zet^8 = 1, (1/sqrt2) sqrt2 = 1, finv correct on 20 random elements", rd[s2K^2] === 2 && rd[iK^2] === -1 && rd[zet^8] === 1 && rd[is2K s2K] === 1 &&
   (SeedRandom[7]; andAll[Table[Module[{x = Sum[RandomInteger[{-9, 9}] zet^k/RandomInteger[{1, 9}], {k, 0, 3}]}, x === 0 || rd[x finv[x]] === 1], {20}]])];
ctrl["the zero test detects a nonzero element close to zero (sqrt2 - 1414213562373095/10^15)", ! ztK[s2K - 1414213562373095/10^15]];
chk["toK converts Mathematica's algebraic numbers: (1+I)/Sqrt[2] -> zet, (-1)^(1/4) -> zet, 3/Sqrt[2] + I -> 3 (zet - zet^3)/2 + zet^2", toK[(1 + I)/Sqrt[2]] === zet && toK[(-1)^(1/4)] === zet &&
   toK[3/Sqrt[2] + I] === rd[3 (zet - zet^3)/2 + zet^2]];

(* ============================== S0 ============================== *)
section["S0  2O as quaternions over K, classes, the eight irreducible representations over K, identification with the group data (exact)"];
qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := rd /@ {a1 a2 - b1 b2 - c1 c2 - d1 d2, a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2};
qconj[{a_, b_, c_, d_}] := rd /@ {a, -b, -c, -d};
mat[{a_, b_, c_, d_}] := Map[rd, {{a + iK b, c + iK d}, {-c + iK d, a - iK b}}, {2}];
e0 = {1, 0, 0, 0}; qi = {0, 1, 0, 0}; c6 = {1, 1, 1, 1}/2; c8 = rd /@ {is2K, is2K, 0, 0};
gens = {qi, c6, c8};
closure[gs_] := FixedPoint[Union[#, Flatten[Table[qmul[a, b], {a, #}, {b, #}], 1]] &, Union[gs, {e0}]];
GG = closure[gens]; nGG = Length[GG];
chk["the group generated by i, (1+i+j+k)/2, (1+i)/sqrt2 has 48 elements, all unit quaternions", nGG == 48 && andAll[Table[rd[g . g] === 1, {g, GG}]]];
gi = Association[Table[GG[[j]] -> j, {j, nGG}]];
chk["mat is a homomorphism (all 2304 pairs) into SU(2) (det 1, mat(g^-1) = conjugate transpose)", andAll[Table[Map[rd, mat[qmul[a, b]] - mat[a] . mat[b], {2}] === {{0, 0}, {0, 0}}, {a, GG}, {b, GG}]] &&
   andAll[Table[rd[Det[mat[g]]] === 1 && Map[rd, mat[qconj[g]] - Transpose[Map[cjK, mat[g], {2}]], {2}] === {{0, 0}, {0, 0}}, {g, GG}]]];
ordEl[g_] := Module[{k = 1, h = g}, While[h =!= e0, h = qmul[h, g]; k++]; k];
cls = DeleteDuplicates[Table[Union[Table[qmul[x, qmul[g, qconj[x]]], {x, GG}]], {g, GG}]];
chk["8 conjugacy classes with sizes {1, 1, 6, 8, 8, 6, 6, 12} (as a multiset)", Length[cls] == 8 && Sort[Length /@ cls] === Sort[clSize]];
T2 = closure[{qi, c6}];
chk["the subgroup 2T = <i, (1+i+j+k)/2> has 24 elements", Length[T2] == 24];
sg[g_] := If[MemberQ[T2, g], 1, -1];
TmSym[d_, g_] := Module[{m = mat[g]}, Transpose[Table[PadRight[CoefficientList[rd[(m[[1, 1]] + m[[2, 1]] yy)^(d - i) (m[[1, 2]] + m[[2, 2]] yy)^i], yy], d + 1], {i, 0, d}]]];
rotAbs[g_] := Table[qmul[g, qmul[UnitVector[4, j + 1], qconj[g]]][[i + 1]], {i, 3}, {j, 3}];
chk["each g acts on the pure quaternions by a signed permutation matrix (entries 0, +-1)", andAll[Table[SubsetQ[{-1, 0, 1}, Union[Flatten[rotAbs[g]]]], {g, GG}]]];
s3std[g_] := Module[{P = Abs[rotAbs[g]], b1 = {1, -1, 0}, b2 = {0, 1, -1}, co}, co[v_] := {v[[1]], -v[[3]]}; Transpose[{co[P . b1], co[P . b2]}]];
irrMats = {Function[g, {{1}}], Function[g, {{sg[g]}}], Function[g, mat[g]], Function[g, sg[g] mat[g]], Function[g, s3std[g]], Function[g, TmSym[2, g]],
   Function[g, Map[rd, sg[g] TmSym[2, g], {2}]], Function[g, Map[rd, KroneckerProduct[mat[g], s3std[g]], {2}]]};
chk["each of the eight matrix representations is a homomorphism: rho(e) = 1 and rho(g s) = rho(g) rho(s) for all 48 g and the three generators s (sufficient)",
  andAll[Table[irrMats[[a]][e0] === IdentityMatrix[Length[irrMats[[a]][e0]]] && andAll[Table[Map[rd, irrMats[[a]][qmul[g, s]] - irrMats[[a]][g] . irrMats[[a]][s], {2}] === 0 irrMats[[a]][g], {g, GG}, {s, gens}]], {a, 8}]]];
(* exact characters, mapped into Q(zeta_48) *)
cycW = Expand[cyc]; redW[e_] := PolynomialRemainder[Expand[e], cycW, w];
chiDataW = Map[redW, chiW, {2}];
chiMineW = Table[toW48[rd[Tr[irrMats[[a]][First[c]]]], cycW], {a, 8}, {c, cls}];
Vdata = First[First[Position[irrNames, "2"]]];
vMineW = Table[toW48[rd[Tr[mat[First[c]]]], cycW], {c, cls}];
classCand = Table[Select[Range[8], vMineW[[#]] === chiDataW[[Vdata, j]] && Length[cls[[#]]] == clSize[[j]] &], {j, 8}];
classOrders = Select[Permutations[Range[8]], Function[pm, andAll[Table[MemberQ[classCand[[j]], pm[[j]]], {j, 8}]] && Sort[chiMineW[[All, pm]]] === Sort[chiDataW]]];
chk["the class bijection (V-character = character of 2, class size, then all character rows, EXACT in Q(zeta_48)) exists and is unique", Length[classOrders] == 1];
If[Length[classOrders] != 1, hardFail["class identification"]];
classOrder = First[classOrders];                                      (* data class j <-> my class classOrder[[j]] *)
chk["element orders agree with the group data on every class", andAll[Table[ordEl[First[cls[[classOrder[[j]]]]]] == ordersD[[j]], {j, 8}]]];
irrMap = Table[Module[{c = Select[Range[8], chiMineW[[#, classOrder]] === chiDataW[[a]] &]}, If[Length[c] == 1, First[c], Missing[]]], {a, 8}];
chk["every data irrep is realised by exactly one constructed representation, characters EXACTLY equal (in Q(zeta_48))", FreeQ[irrMap, Missing] && Sort[irrMap] === Range[8]];
If[! (FreeQ[irrMap, Missing] && Sort[irrMap] === Range[8]), hardFail["irrep identification"]];
irrK = irrMats[[irrMap]];                                              (* irrK[[a]] realises irrNames[[a]] *)
clsD = cls[[classOrder]];                                              (* clsD[[j]] = the data class j *)
repsD = First /@ clsD;
chk["the data character table is orthonormal (exact): sum_c |c| chi_a(c) conj chi_b(c) = 48 delta_ab", andAll[Table[redW[Sum[clSize[[c]] chiDataW[[a, c]] (chiDataW[[b, c]] /. w -> w^47), {c, 8}]] === If[a == b, 48, 0], {a, 8}, {b, 8}]]];
ctrl["the Galois conjugate sqrt2 -> -sqrt2 of the representation 2 has the character of 2' (so the exact comparison distinguishes 2 from 2')",
  Module[{cG = Table[toW48[galK[rd[Tr[mat[First[c]]]], 5], cycW], {c, clsD}]}, cG =!= chiDataW[[Vdata]] && cG === chiDataW[[First[First[Position[irrNames, "2'"]]]]]]];

(* ============================== S1 ============================== *)
section["S1  T_g on R_d (d <= 18) in K4 form, the invariants, n and the Hilbert function of R/n"];
genT4 = Table[toK4[TmSym[d, s]], {s, gens}, {d, 0, Dmax}];
TT4 = Association[e0 -> Table[{IdentityMatrix[d + 1], 0 IdentityMatrix[d + 1], 0 IdentityMatrix[d + 1], 0 IdentityMatrix[d + 1]}, {d, 0, Dmax}]];
Module[{queue = {e0}, h, gnew},
  While[queue =!= {}, h = First[queue]; queue = Rest[queue];
   Do[gnew = qmul[h, gens[[s]]]; If[! KeyExistsQ[TT4, gnew], TT4[gnew] = Table[dot4[TT4[h][[d + 1]], genT4[[s, d + 1]]], {d, 0, Dmax}]; AppendTo[queue, gnew]], {s, Length[gens]}]]];
Print["  T_g built for ", Length[TT4], " elements", tm[]];
chk["T_g is defined for all 48 elements, and equals Sym^d(mat g) computed directly for 12 random (g, d) and for d = 1 (all g)", Length[TT4] == 48 &&
   (SeedRandom[11]; andAll[Table[Module[{g = RandomChoice[GG], d = RandomInteger[{2, Dmax}]}, Map[rd, fromK4[TT4[g][[d + 1]]] - TmSym[d, g], {2}] === 0 TmSym[d, g]], {12}]]) &&
   andAll[Table[Map[rd, fromK4[TT4[g][[2]]] - mat[g], {2}] === {{0, 0}, {0, 0}}, {g, GG}]]];
TTz[g_, d_] := fromK4[TT4[g][[d + 1]]];
chk["T_g T_h = T_gh on R_5 for 40 random pairs", SeedRandom[13]; andAll[Table[Module[{a = RandomChoice[GG], b = RandomChoice[GG]}, Map[rd, TTz[qmul[a, b], 5] - TTz[a, 5] . TTz[b, 5], {2}] === 0 TTz[a, 5]], {40}]]];
invSpace[d_] := rrefK[Transpose[fromK4[Total[Table[TT4[g][[d + 1]], {g, GG}]]/48]]][[1]];
invB = Table[invSpace[d], {d, 0, Dmax}];
invDegs = Select[Range[1, Dmax], invB[[# + 1]] =!= {} &];
Print["  degrees <= 18 carrying invariants: ", invDegs, " with dimensions ", Length /@ invB[[invDegs + 1]]];
chk["the invariants of degree <= 18: one each in degrees 8, 12, 16, 18 and none in other positive degrees (2O: f8, f12, f8^2, f18)", invDegs === {8, 12, 16, 18} && (Length /@ invB[[invDegs + 1]]) === {1, 1, 1, 1}];
shiftRow[v_, i_, k_] := Join[ConstantArray[0, i], v, ConstantArray[0, k - i]];      (* x^(k-i) y^i times the degree-e vector v *)
nRows = Table[Join @@ Table[If[e <= d && invB[[e + 1]] =!= {}, Flatten[Table[shiftRow[v, i, d - e], {v, invB[[e + 1]]}, {i, 0, d - e}], 1], {}], {e, invDegs}], {d, 0, Dmax}];
hilbN = Table[d + 1 - rkK[nRows[[d + 1]]], {d, 0, Dmax}];
Print["  Hilbert function of R/n, d = 0..18: ", hilbN, tm[]];
chk["R/n has Hilbert function (1,2,...,8,8,8,8,8,7,6,5,4,3,2,0) (as mod p): R/n vanishes in degree 18, so every cluster is determined by its pieces of degree <= 17",
  hilbN === {1, 2, 3, 4, 5, 6, 7, 8, 8, 8, 8, 8, 7, 6, 5, 4, 3, 2, 0}];
ctrl["without the invariant f18 the quotient does not vanish in degree 18 (the degree bound uses f18)",
  Module[{rows18 = Join @@ Table[Flatten[Table[shiftRow[v, i, Dmax - e], {v, invB[[e + 1]]}, {i, 0, Dmax - e}], 1], {e, {8, 12, 16}}]}, Dmax + 1 - rkK[rows18] > 0]];

(* ============================== S2 ============================== *)
section["S2  multiplicities, matrix units (K4), U_rho(R_d), transfer data, central idempotents"];
chiK = Table[rd[Tr[irrK[[a]][g]]], {a, 8}, {g, GG}];                    (* chiK[[a, gi[g]]] *)
trT[g_, d_] := rd[Tr[TTz[g, d]]];
msD = Table[rd[Sum[Length[clsD[[c]]] rd[Tr[irrK[[a]][qconj[repsD[[c]]]]]] trT[repsD[[c]], d], {c, 8}]/48], {d, 0, Dmax}, {a, 8}];
chk["ms(d, rho) are nonnegative integers with sum_rho dim(rho) ms(d, rho) = d + 1 (d <= 18), and R_1 = 2, R_2 = 3",
  andAll[Map[IntegerQ[#] && # >= 0 &, msD, {2}]] && andAll[Table[dims . msD[[d + 1]] == d + 1, {d, 0, Dmax}]] &&
   msD[[2]] === UnitVector[8, First[First[Position[irrNames, "2"]]]] && msD[[3]] === UnitVector[8, First[First[Position[irrNames, "3"]]]]];
Print["  multiplicities ms(d, rho), d = 0..18, columns ", irrNames, ": ", msD];
adj = Table[rd[Sum[Length[clsD[[c]]] rd[Tr[mat[repsD[[c]]]]] rd[Tr[irrK[[a]][repsD[[c]]]]] rd[Tr[irrK[[b]][qconj[repsD[[c]]]]]], {c, 8}]/48], {a, 8}, {b, 8}];
chk["the McKay graph of V = 2 is the affine E7 diagram: adj symmetric 0/1, 2 - adj on the nodes (nodeChar) = Cart, the trivial rep adjacent only to 2",
  andAll[Map[MemberQ[{0, 1}, #] &, adj, {2}]] && adj === Transpose[adj] && Table[2 KroneckerDelta[a, b] - adj[[nodeChar[[a]], nodeChar[[b]]]], {a, 7}, {b, 7}] === Cart &&
   adj[[1]] === UnitVector[8, First[First[Position[irrNames, "2"]]]]];
ctrl["the McKay graph of 2' (instead of V = 2) is not the E7 Cartan data on the nodes", Module[{i2p = First[First[Position[irrNames, "2'"]]], adj2},
   adj2 = Table[rd[Sum[Length[clsD[[c]]] rd[Tr[irrK[[i2p]][repsD[[c]]]]] rd[Tr[irrK[[a]][repsD[[c]]]]] rd[Tr[irrK[[b]][qconj[repsD[[c]]]]]], {c, 8}]/48], {a, 8}, {b, 8}];
   Table[2 KroneckerDelta[a, b] - adj2[[nodeChar[[a]], nodeChar[[b]]]], {a, 7}, {b, 7}] =!= Cart]];
irrInv = Table[Association[Table[g -> irrK[[a]][qconj[g]], {g, GG}]], {a, 8}];
Eunit4[d_, a_, i_, j_] := Module[{acc = 0 TT4[e0][[d + 1]]}, Do[Module[{c = irrInv[[a]][g][[j, i]]}, If[c =!= 0, acc += mulS4[scal4[c], TT4[g][[d + 1]]]]], {g, GG}]; dims[[a]] acc/48];
E11 = Table[fromK4[Eunit4[d, a, 1, 1]], {d, 0, Dmax}, {a, 8}];
UU = Table[rrefK[Transpose[E11[[d + 1, a]]]], {d, 0, Dmax}, {a, 8}];           (* {rows, pivots}: a basis of U_a(R_d) in reduced echelon form *)
chk["dim U_rho(R_d) = ms(d, rho) for all d <= 18 and all rho", andAll[Table[Length[UU[[d + 1, a, 1]]] == msD[[d + 1, a]], {d, 0, Dmax}, {a, 8}]]];
E1k = Table[If[k == 1, E11[[d + 1, a]], fromK4[Eunit4[d, a, 1, k]]], {d, 0, Dmax}, {a, 8}, {k, dims[[a]]}];
Ek1 = Table[If[k == 1, E11[[d + 1, a]], fromK4[Eunit4[d, a, k, 1]]], {d, 0, Dmax}, {a, 8}, {k, dims[[a]]}];
Print["  matrix units built", tm[]];
mm2[A_, B_] := Map[rd, A . B, {2}];
chk["matrix-unit relations on R_9 and R_13: E_1k E_k1 = E_11, E_k1 E_11 = E_k1, E_11^2 = E_11 (all rho, k)",
  andAll[Table[mm2[E1k[[d + 1, a, k]], Ek1[[d + 1, a, k]]] === E11[[d + 1, a]] && mm2[Ek1[[d + 1, a, k]], E11[[d + 1, a]]] === Ek1[[d + 1, a, k]] && mm2[E11[[d + 1, a]], E11[[d + 1, a]]] === E11[[d + 1, a]], {d, {9, 13}}, {a, 8}, {k, dims[[a]]}]]];
coordsU[d_, a_, v_] := Module[{R = UU[[d + 1, a, 1]], pv = UU[[d + 1, a, 2]], c}, c = v[[pv]]; If[Map[rd, v - c . R] =!= 0 v, Print["coordsU: vector not in U ", {d, a}]; Abort[]]; c];
trans = Association[]; nNonAdj = 0; nNonAdjBad = 0; nAdjNonzero = 0;
Do[If[msD[[d + 1, b]] > 0 && msD[[d + 2, a]] > 0,
   Do[trans[{d, b, i, a}] = Table[Module[{u = UU[[d + 1, b, 1, i]], v, img}, v = If[vv == 1, Append[u, 0], Prepend[u, 0]];     (* x u, y u in R_(d+1) *)
       img = Map[rd, E1k[[d + 2, a, k]] . v];
       If[adj[[a, b]] == 0, nNonAdj++; If[img =!= 0 img, nNonAdjBad++]; ConstantArray[0, msD[[d + 2, a]]],
        If[img =!= 0 img, nAdjNonzero++]; coordsU[d + 1, a, img]]], {vv, 2}, {k, dims[[a]]}], {i, msD[[d + 1, b]]}]], {d, 0, Dmax - 1}, {b, 8}, {a, 8}];
Print["  transfer data for ", Length[trans], " quadruples (d, beta, i, alpha)", tm[]];
chk["the multiplication R_1 (x) beta -> R_(d+1) projects to zero on every alpha not adjacent to beta (" <> ToString[nNonAdj] <> " projections) and is nonzero on adjacent ones (" <> ToString[nAdjNonzero] <> ")",
  nNonAdjBad == 0 && nNonAdj > 0 && nAdjNonzero > 0];
chk["x times U_beta and y times U_beta in R_(d+1): the projections are exact multiples of the U_alpha basis (coordsU raised no abort)", True];
Pcent = Table[fromK4[Module[{acc = 0 TT4[e0][[d + 1]]}, Do[acc += mulS4[scal4[rd[Tr[irrInv[[a]][g]]]], TT4[g][[d + 1]]], {g, GG}]; dims[[a]] acc/48]], {d, 0, Dmax}, {a, 8}];
chk["the central idempotents P_rho = (dim rho/48) sum_g chi_rho(g^-1) T_g on R_d sum to 1 and have rank dim(rho) ms(d, rho) (d = 7, 13)",
  andAll[Table[Map[rd, Total[Pcent[[d + 1]]], {2}] === IdentityMatrix[d + 1] && andAll[Table[rkK[Pcent[[d + 1, a]]] == dims[[a]] msD[[d + 1, a]], {a, 8}]], {d, {7, 13}}]]];
TTgens = Table[TTz[g, d], {g, gens}, {d, 0, Dmax}];
TTreps = Table[TTz[g, d], {g, repsD}, {d, 0, Dmax}];
Global`pkgPut[{"irrNames" -> irrNames, "dims" -> dims, "nodeChar" -> nodeChar, "Cart" -> Cart, "adj" -> adj, "msD" -> msD, "Dmax" -> Dmax, "UU" -> UU, "Ek1" -> Ek1,
   "trans" -> Normal[trans], "nRows" -> nRows, "invDegs" -> invDegs, "hilbN" -> hilbN, "gens" -> gens, "TTgens" -> TTgens, "repsD" -> repsD, "clSizeD" -> (Length /@ clsD),
   "TTreps" -> TTreps, "Pcent" -> Pcent, "irrAtGens" -> Table[irrK[[a]][g], {a, 8}, {g, gens}], "chiK" -> chiK, "GG" -> GG,
   "note" -> "E7 (2O) Part K1 stage 1 over K = Q(zet), zet = e^{i pi/4} (zet^4 = -1): UU[[d+1,a]] = {rows, pivots} of U_a(R_d); Ek1[[d+1,a,k]] matrix units; trans[{d,b,i,a}] = U-coordinates of E_1k(x u_i), E_1k(y u_i); nRows[[d+1]] rows of n_d; TTgens/TTreps: T_g on R_d (columns = images) for the generators / the data class representatives; Pcent central idempotents"},
  dataDir <> "/e7k1x-build.m"];
Print["  written ", dataDir, "/e7k1x-build.m", tm[]];
finish[];
