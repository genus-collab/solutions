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
(* c1a3-d.wls -- agent c1-a3, step D: the QUANTITATIVE Moebius chart of LR7/a1 (d5) near the p6 critical point (exact rational arithmetic).
   LR7/a1 (d5) asserts, by the implicit function theorem, a unique Moebius map M(u) = S (u + c1)/(1 + c2 u) near the identity with
   {roots of P} = M({roots of u^4 - u^3 - lam}) and lam = lamEx(P), for (al2, al3) small and bf near -lam0 != 0; its region was OPEN.
   Here, for every (al2, al3, bf) in the polydisc D := {|al2| <= A, |al3| <= B, |bf - 27/256| <= C}:
   D1  (symbolic) the four coefficient equations G(y; p) = 0 of N(v) = lc P(v) (N, lc of c1a3-a A7) in y = (S - 1, c1, c2, lam + bf); G(0; p) =
       (0, -al2, al3, 0); the Jacobian J(bf) at y = 0, al2 = al3 = 0 and its exact inverse (det J = -12 bf); H := G - G(0) - J y has no part
       that is y-free or y-linear at al2 = al3 = 0.
   D2  (certified) F(y) := y - J(bf)^-1 G(y; p) maps the box Y = {|y_k| <= r_k} into itself and is a contraction there (weighted max norm),
       uniformly on D; hence a unique Moebius chart in Y, holomorphic in (al2, al3, bf); M is a Moebius map (S (1 - c1 c2) != 0), defined at the
       model roots (|c2| |u| < 1 for |u| <= 2), and lc != 0.
   D3  consequences: lam = lamEx(P) on D (J(P) != 0 there, c1a3-b B1; J(model) = 27 lam != 0); at the critical point (lamEx = -27/256) the double
       root of P is M(3/4), with |M(3/4) - 3/4| bounded.
   Controls: radii too small (self-map fails); a region reaching bf = 1/1000 (towards the lower collisions) is not certified. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/c1a3-lib.wl"];
Print["c1a3-d.wls   ", DateString[]];
rnd[x_] := If[IntegerQ[x] || Head[x] === Rational, Ceiling[x 10^8]/10^8, Print["rnd: not a rational: ", Short[x, 2]]; Abort[]];

asec["D1  the coefficient equations of the Moebius chart"];
Nv = (vv - sM c1M)^4 - (vv - sM c1M)^3 (sM - c2M vv) - lam (sM - c2M vv)^4;
lcM = 1 + c2M - lam c2M^4;
eqAll = Expand[Nv - lcM Pq[vv, al2, al3, bf]];
achk["D1: the v^4 coefficient of N(v) - lc P(v) vanishes identically (N has leading coefficient lc)", Coefficient[eqAll, vv, 4] === 0];
yv = {yS, y1, y2, yL};
subsY = {sM -> 1 + yS, c1M -> y1, c2M -> y2, lam -> -bf + yL};
G = Expand[Table[Coefficient[eqAll, vv, k], {k, 3, 0, -1}] /. subsY];          (* E3, E2, E1, E0 *)
G0 = Expand[G /. Thread[yv -> 0]];
achk["D1: G(0; p) = (0, -al2, al3, 0) (at the identity chart with lam = -bf)", G0 === {0, -al2, al3, 0}];
Jm = Expand[D[G, {yv}] /. Thread[yv -> 0] /. {al2 -> 0, al3 -> 0}];
achk["D1: J(bf) = {{-1, -4, 1, 0}, {0, 3, 0, 0}, {0, 0, -4 bf, 0}, {4 bf, 0, -bf, -1}} and det J = -12 bf (= 12 lam at lam = -bf; LR7/a1: Jacobian 12 lam)",
  Jm === {{-1, -4, 1, 0}, {0, 3, 0, 0}, {0, 0, -4 bf, 0}, {4 bf, 0, -bf, -1}} && Expand[Det[Jm] + 12 bf] === 0];
Ainv = {{-1, -4/3, -1/(4 bf), 0}, {0, 1/3, 0, 0}, {0, 0, -1/(4 bf), 0}, {-4 bf, -(16/3) bf, -3/4, -1}};
achk["D1: J(bf)^-1 = {{-1, -4/3, -1/(4 bf), 0}, {0, 1/3, 0, 0}, {0, 0, -1/(4 bf), 0}, {-4 bf, -(16/3) bf, -3/4, -1}} (exact)", Together[Ainv . Jm - IdentityMatrix[4]] === ConstantArray[0, {4, 4}]];
H = Expand[G - G0 - Jm . yv];
achk["D1: H = G - G(0) - J y has no y-free term, and its y-linear part vanishes at al2 = al3 = 0",
  Expand[H /. Thread[yv -> 0]] === {0, 0, 0, 0} && Expand[D[H, {yv}] /. Thread[yv -> 0] /. {al2 -> 0, al3 -> 0}] === ConstantArray[0, {4, 4}]];
DH = Expand[D[H, {yv}]];
Print["  H has ", Total[Length /@ (List @@@ H)], " monomials; max total degree ", Max[Exponent[#, {yS, y1, y2, yL}, Max] & /@ Flatten[MonomialList /@ H]]];

asec["D2  the certified chart on D = {|al2| <= A, |al3| <= B, |bf - 27/256| <= C}"];
(* majorant of a polynomial in (yS, y1, y2, yL, al2, al3, bf) with |y_k| <= r_k, |al2| <= A, |al3| <= B, |bf| <= bfMax (all orders 0) *)
majAt[p_, r_, A_, B_, bfMax_] := Module[{m = majPoly[p, Join[Table[{yv[[k]], r[[k]], 0}, {k, 4}], {{al2, A, 0}, {al3, B, 0}, {bf, bfMax, 0}}]]}, Lookup[m, 0, 0]];
chartData[A_, B_, C_, r_] := Module[{bfMin = 27/256 - C, bfMax = 27/256 + C, AinvMaj, G0maj, Hmaj, DHmaj, Fb, Lip, okMap, okLip, okDom},
   AinvMaj = {{1, 4/3, 1/(4 bfMin), 0}, {0, 1/3, 0, 0}, {0, 0, 1/(4 bfMin), 0}, {4 bfMax, (16/3) bfMax, 3/4, 1}};   (* entrywise |J(bf)^-1| on D *)
   G0maj = {0, A, B, 0};
   Hmaj = Table[majAt[H[[j]], r, A, B, bfMax], {j, 4}];
   DHmaj = Table[majAt[DH[[j, k]], r, A, B, bfMax], {j, 4}, {k, 4}];
   Fb = AinvMaj . (G0maj + Hmaj);                                      (* |F(y)_i| <= Fb_i on Y x D *)
   Lip = Table[Sum[(AinvMaj . DHmaj)[[i, k]] r[[k]], {k, 4}]/r[[i]], {i, 4}];   (* weighted max-norm Lipschitz bound of F on Y *)
   okMap = AllTrue[Range[4], Fb[[#]] <= r[[#]] &];
   okLip = Max[Lip] < 1;
   okDom = bfMin > 0 && r[[1]] < 1/2 && r[[2]] r[[3]] < 1/2 && 2 r[[3]] < 1 && r[[3]] + (bfMax + r[[4]]) r[[3]]^4 < 1 && r[[4]] < bfMin && bfMax + r[[4]] < 8;   (* |lam| < 8: no model root has |u| >= 2, since there |u^4 - u^3| >= 8 *)
   <|"r" -> r, "Fb" -> Fb, "Lip" -> Lip, "okMap" -> okMap, "okLip" -> okLip, "okDom" -> okDom, "bfMin" -> bfMin, "bfMax" -> bfMax,
     "M34" -> Abs[(1 + r[[1]]) r[[2]] + (3/4) r[[1]] + (9/16) r[[3]]]/(1 - (3/4) r[[3]])|>];
proposeR[A_, B_, C_] := Module[{r = {A + B, A, B, A + B}, cd, it},
   Do[cd = chartData[A, B, C, r]; r = Table[rnd[2 Max[cd["Fb"][[k]], 10^-30]], {k, 4}], {it, 6}];
   r];
regions = {{1/100, 1/100, 1/20}, {1/1000, 1/1000, 1/20}, {1/1000, 1/1000, 1/50}};
chosen = None;
Do[Module[{A = reg[[1]], B = reg[[2]], C = reg[[3]], r, cd},
   r = proposeR[A, B, C]; cd = chartData[A, B, C, r];
   Print["  D with A = ", A, ", B = ", B, ", C = ", C, ":  radii r = (|S - 1|, |c1|, |c2|, |lam + bf|) <= ", N[r, 6], ";  self-map bounds ", N[cd["Fb"], 6],
    ";  Lipschitz ", N[Max[cd["Lip"]], 6], ";  map ", cd["okMap"], ", contraction ", cd["okLip"], ", domain ", cd["okDom"]];
   If[chosen === None && cd["okMap"] && cd["okLip"] && cd["okDom"], chosen = <|"A" -> A, "B" -> B, "C" -> C, "cd" -> cd|>]], {reg, regions}];
If[chosen === None, Print["  no region certified"]];
achk["D2: on D (the first certified region of the list) F maps the box Y into itself: |F(y)_i| <= Fb_i <= r_i for all y in Y and all (al2, al3, bf) in D",
  chosen =!= None && chosen["cd"]["okMap"]];
achk["D2: F is a contraction on Y: weighted max-norm Lipschitz bound < 1 (so the chart is UNIQUE in Y and holomorphic in (al2, al3, bf))", chosen =!= None && chosen["cd"]["okLip"]];
achk["D2: M is a Moebius map defined at the model roots and lc != 0: |S - 1| < 1/2, |c1 c2| < 1/2, 2|c2| < 1 with |u_i| < 2 (as |lam| < 8), |lc - 1| < 1, |lam + bf| < |bf|",
  chosen =!= None && chosen["cd"]["okDom"]];
If[chosen =!= None,
  Print["  CERTIFIED: A = ", chosen["A"], ", B = ", chosen["B"], ", C = ", chosen["C"], ";  |S - 1| <= ", chosen["cd"]["r"][[1]], ", |c1| <= ", chosen["cd"]["r"][[2]], ", |c2| <= ", chosen["cd"]["r"][[3]],
   ", |lam + bf| <= ", chosen["cd"]["r"][[4]], ";  |M(3/4) - 3/4| <= ", sci[chosen["cd"]["M34"]]]];

asec["D3  consequences"];
achk["D3: the certified chart region D lies inside the region D6 of the collision lemma (c1a3-b.wls B1: A, B <= 1/100, C <= 1/20), where J(P) != 0; so lam = lamEx(P) by Moebius invariance (c1a3-a A7; J(model) = 27 lam != 0 since |lam| >= |bf| - |lam + bf| > 0)",
  chosen =!= None && chosen["A"] <= 1/100 && chosen["B"] <= 1/100 && chosen["C"] <= 1/20 && chosen["cd"]["r"][[4]] < chosen["cd"]["bfMin"]];
(* the fixed point of the p6 wall map (c1a3-b, t0 = 5) has |al2| <= 1.0001 s0^8 ~ 2.1e-9, |al3| <= s0^22, |bf - 27/256| <= 1.2e-9: inside every region of the list *)
achk["D3: the p6 critical point for t >= 5 lies in D (|al2| <= 2 s0^8, |al3| <= 2 s0^22, |bf - 27/256| <= 2 s0^8 with s0 = 41043/500000, from c1a3-b B2)",
  chosen =!= None && 2 (41043/500000)^8 <= chosen["A"] && 2 (41043/500000)^22 <= chosen["B"] && 2 (41043/500000)^8 <= chosen["C"]];

asec["D4  controls"];
If[chosen =!= None,
  Module[{cd = chartData[chosen["A"], chosen["B"], chosen["C"], chosen["cd"]["r"]/4]},
   actrl["D4: the radii divided by 4: the self-map inequality FAILS", ! cd["okMap"]]];
  Module[{r = proposeR[chosen["A"], chosen["B"], 27/256 - 1/1000], cd},
   cd = chartData[chosen["A"], chosen["B"], 27/256 - 1/1000, r];
   actrl["D4: the region with C = 27/256 - 1/1000 (bf down to 1/1000, towards the lower collisions) is NOT certified", ! (cd["okMap"] && cd["okLip"] && cd["okDom"])]]];

aSummaryExit[];
