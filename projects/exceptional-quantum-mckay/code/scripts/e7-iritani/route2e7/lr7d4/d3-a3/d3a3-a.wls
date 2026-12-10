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
(* d3a3-a.wls -- agent d3-a3, step A: EXACT IDENTITIES of the A3 chart (d5) at p6 (symbolic; no numerics).
   Notation: P(v) = v^4 - v^3 + pa v^2 - pb v + pf  (pa = al2, pb = al3, pf = bf of LR7/a1 (d4), (d5)).
   A1  the binary-quartic invariants: I(P) = 12 pf (1 + iota), J(P) = -27 pf (1 - jota), lamEx = -(27/64) I^3/J^2 = -pf (1 + iota)^3/(1 - jota)^2,
       27 disc P = 4 I^3 - J^2; GL2 covariance of I, J (generic quartic, generic linear substitution); the model F_m = X^4 - X^3 Y - lam Y^4 has
       I = -12 lam, J = 27 lam.
   A2  THE MOEBIUS CHART FROM A HESSIAN ROOT (new; replaces the implicit-function chart of LR7/a1 (d5) by explicit formulas):
       p_k(A) := Taylor coefficients of P at A (P(V + A) = V^4 + p3 V^3 + p2 V^2 + p1 V + p0);  h(A) := 8 p0 p2 - 3 p1^2 (the Hessian covariant at A,
       up to a constant);  T(A) := pa/3 + 2 A^2 - p1^2/(8 p0), so that T(A) - A = h(A)/(24 p0);  T'(A) = 4A - p1 p2/(2 p0) + p1^3/(8 p0^2).
       For a root A of h with p0 != 0:  gam := -p1/(4 p0),  Q(z) := p0 z^4 + p1 z^3 + p2 z^2 + p3 z + 1,  S' := -Q'(gam)/Q(gam),  c2 := gam S',
       S := S' + A c2,  c1 := A/S,  lam := -p0/(S'^4 Q(gam)).  THEN  P(v) = Q(gam) [ (v - A)^4 - (v - A)^3 (S - c2 v) - lam (S - c2 v)^4 ]
       identically in v, i.e. the binary form of P is Q(gam) F_m o g with g = ((1, -A), (-c2, S)), det g = S - A c2 = S'.  Hence (Q(gam), S' != 0,
       1 + c2 u_i != 0) the roots of P are M(u_i) = (S u_i + A)/(1 + c2 u_i) = S (u_i + c1)/(1 + c2 u_i), u_i the roots of u^4 - u^3 - lam, and by A1
       lam = lamEx(P) (when J(P) != 0).
       Simplified forms used by the bounds: Q(gam) = 1 + p3 gam + p2 gam^2 + (3/4) p1 gam^3, Q'(gam) = p3 + 2 p2 gam + 2 p1 gam^2 (from p0 gam = -p1/4);
       p1 = 4 pf iota + E1, E1 = 2 pa dl + 3 dl^2 + 4 A^3 - 6 dl A (dl := A - pa/3); p2 = 6 A^2 - 3 dl; p0 = pf + E0, E0 = A^4 - A^3 + pa A^2 - pb A;
       gam = -(iota + E1/(4 pf))/(1 + E0/pf);  -Q'(gam) - Q(gam) = gam - 4A - 4A gam - 2 p2 gam - p2 gam^2 - 2 p1 gam^2 - (3/4) p1 gam^3 (p3 = 4A - 1).
   A3  the Phi identity: M(u_i)/M(u_j) = (u_i/u_j) (1 + c1/u_i)/(1 + c1/u_j) (1 + c2 u_j)/(1 + c2 u_i).
   A4  theta: lamEx/lambda = (1 + x) B1^-4 (1 + iota)^3 (1 - jota)^-2 when pf = -lambda (1 + x)/B1^4; with T3 := M_p (sigma3 - R3), w3 := (T3 - lambda)/M_p,
       lambda_C := lambda/M_p: lambda_C = sigma3 - w3 - R3, -w3/lambda_C = 1 + x with x := -T3/lambda; nh := lambda/(T3 - lambda) = -1/(1 + x),
       1/w3 = M_p nh/lambda; pf = M_p w3/B1^4 (= Q6^3 Q5^2 Q4 w3/b1^4).
   A5  the A3 model v^4 - v^3 = lambda: dlog v/dlog lambda = (v - 1)/(4v - 3); w - 1/4 = -1/(4(4v - 3)); w - 1/3 = -v/(3(4v - 3));
       (R + 1/4)^4 - R^3 (R + 1) has non-negative coefficients; critical points 0, 3/4; lambda* = -27/256 with the double root 3/4 of largest modulus.
   A6  the first correction: as lambda -> oo, theta -> -4 log b1 - 2 log(1 - (8/3) al2) with b1 -> sigma6, and this is (4/3) Q6 + O(Q6 (Q5, Q6))
       = -c_p6 (LR7/a1 e7-corners.m: c = -4 Q6/3, thetaLeading = 4 Q6/3).
   Controls: a wrong Hessian condition, a wrong gamma, the A2 critical value, a wrong first correction. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/d3a3-lib.wl"];
Print["d3a3-a.wls   ", DateString[]];
zeroQ[e_] := Together[e] === 0;

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A1  the binary-quartic invariants"];
Iinv[{a0_, b0_, c0_, d0_, e0_}] := 12 a0 e0 - 3 b0 d0 + c0^2;
Jinv[{a0_, b0_, c0_, d0_, e0_}] := 72 a0 c0 e0 + 9 b0 c0 d0 - 27 a0 d0^2 - 27 e0 b0^2 - 2 c0^3;
Pq[v_] := v^4 - v^3 + pa v^2 - pb v + pf;
cfP = {1, -1, pa, -pb, pf};
IP = Iinv[cfP]; JP = Jinv[cfP];
iotaS = (pa^2 - 3 pb)/(12 pf); jotaS = (8/3) pa + (9 pa pb - 27 pb^2 - 2 pa^3)/(27 pf);
chk["A1: I(P) = 12 pf (1 + iota) and J(P) = -27 pf (1 - jota) (iota, jota of LR7/a1 (e))", zeroQ[IP - 12 pf (1 + iotaS)] && zeroQ[JP + 27 pf (1 - jotaS)]];
chk["A1: lamEx := -(27/64) I^3/J^2 = -pf (1 + iota)^3/(1 - jota)^2", zeroQ[-(27/64) IP^3/JP^2 + pf (1 + iotaS)^3/(1 - jotaS)^2]];
chk["A1: 27 disc P = 4 I^3 - J^2 = -(J^2/27)(256 lamEx + 27)", Expand[27 Discriminant[Pq[vv], vv] - (4 IP^3 - JP^2)] === 0 && zeroQ[(4 IP^3 - JP^2) + (JP^2/27) (256 (-(27/64) IP^3/JP^2) + 27)]];
Module[{F, G, cG, dt, Ig, Jg},
  F = qa X^4 + qb X^3 Y + qc X^2 Y^2 + qd X Y^3 + qe Y^4;
  G = Expand[F /. {X -> ma X + mb Y, Y -> mc X + md Y}];
  cG = Table[Coefficient[Coefficient[G, X, 4 - k], Y, k], {k, 0, 4}];
  dt = ma md - mb mc;
  Ig = Expand[Iinv[cG] - dt^4 Iinv[{qa, qb, qc, qd, qe}]]; Jg = Expand[Jinv[cG] - dt^6 Jinv[{qa, qb, qc, qd, qe}]];
  chk["A1: GL2 covariance: F(x, y) -> F(m_a x + m_b y, m_c x + m_d y) multiplies I by det^4 and J by det^6 (generic quartic, symbolic)", Ig === 0 && Jg === 0]];
chk["A1: I and J are homogeneous of degree 2 and 3 in the coefficients (so I^3/J^2 is invariant under scaling of the form)",
  Expand[Iinv[kk cfP] - kk^2 IP] === 0 && Expand[Jinv[kk cfP] - kk^3 JP] === 0];
chk["A1: the model form X^4 - X^3 Y - lam Y^4 has I = -12 lam, J = 27 lam, so -(27/64) I^3/J^2 = lam", Expand[Iinv[{1, -1, 0, 0, -lam}] + 12 lam] === 0 && Expand[Jinv[{1, -1, 0, 0, -lam}] - 27 lam] === 0];
ctrl["A1: with 255 in place of 256 the discriminant identity fails", ! zeroQ[(4 IP^3 - JP^2) + (JP^2/27) (255 (-(27/64) IP^3/JP^2) + 27)]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A2  the Moebius chart from a Hessian root"];
pk = {Pq[AA], D[Pq[vv], vv] /. vv -> AA, (D[Pq[vv], {vv, 2}] /. vv -> AA)/2, (D[Pq[vv], {vv, 3}] /. vv -> AA)/6};
{p0A, p1A, p2A, p3A} = pk;
chk["A2: P(V + A) = V^4 + p3 V^3 + p2 V^2 + p1 V + p0 with p0 = A^4 - A^3 + pa A^2 - pb A + pf, p1 = 4A^3 - 3A^2 + 2 pa A - pb, p2 = 6A^2 - 3A + pa, p3 = 4A - 1",
  Expand[Pq[VV + AA] - (VV^4 + p3A VV^3 + p2A VV^2 + p1A VV + p0A)] === 0 &&
   Expand[{p0A, p1A, p2A, p3A} - {AA^4 - AA^3 + pa AA^2 - pb AA + pf, 4 AA^3 - 3 AA^2 + 2 pa AA - pb, 6 AA^2 - 3 AA + pa, 4 AA - 1}] === {0, 0, 0, 0}];
hA = Expand[8 p0A p2A - 3 p1A^2];
chk["A2: h(A) := 8 p0 p2 - 3 p1^2 has degree 4 in A (the A^6 and A^5 terms cancel)", Exponent[hA, AA] == 4];
(* the Hessian covariant of F = a x^4 + 4 b x^3 y + 6 c x^2 y^2 + 4 d x y^3 + e y^4 is (ac - b^2) x^4 + 2(ad - bc) x^3 y + (ae + 2bd - 3c^2) x^2 y^2 + 2(be - cd) x y^3 + (ce - d^2) y^4 *)
Module[{a0 = 1, b0 = -1/4, c0 = pa/6, d0 = -pb/4, e0 = pf, H},
  H = (a0 c0 - b0^2) x^4 + 2 (a0 d0 - b0 c0) x^3 y + (a0 e0 + 2 b0 d0 - 3 c0^2) x^2 y^2 + 2 (b0 e0 - c0 d0) x y^3 + (c0 e0 - d0^2) y^4;
  chk["A2: h(A) = 48 H_P(A, 1), H_P the Hessian covariant of the binary form of P (so the roots of h are the Hessian points of P)", Expand[hA - 48 (H /. {x -> AA, y -> 1})] === 0]];
TA = pa/3 + 2 AA^2 - p1A^2/(8 p0A);
chk["A2: T(A) - A = h(A)/(24 p0): the roots of h with p0 != 0 are exactly the fixed points of T", zeroQ[TA - AA - hA/(24 p0A)]];
chk["A2: p0' = p1, p1' = 2 p2 (derivatives in A), hence T'(A) = 4A - p1 p2/(2 p0) + p1^3/(8 p0^2)",
  Expand[D[p0A, AA] - p1A] === 0 && Expand[D[p1A, AA] - 2 p2A] === 0 && zeroQ[D[TA, AA] - (4 AA - p1A p2A/(2 p0A) + p1A^3/(8 p0A^2))]];
(* the identity, in free symbols q0, q1, q3 with q2 := 3 q1^2/(8 q0) (the Hessian condition) *)
Module[{q2 = 3 q1^2/(8 q0), gm, Qz, Qg, Qdg, Sp, c2, S, lam, Nv, lhs},
  gm = -q1/(4 q0);
  Qz = q0 z^4 + q1 z^3 + q2 z^2 + q3 z + 1;
  Qg = Qz /. z -> gm; Qdg = D[Qz, z] /. z -> gm;
  Sp = -Qdg/Qg; c2 = gm Sp; S = Sp + AA c2; lam = -q0/(Sp^4 Qg);
  Nv = (vv - AA)^4 - (vv - AA)^3 (S - c2 vv) - lam (S - c2 vv)^4;
  lhs = (vv - AA)^4 + q3 (vv - AA)^3 + q2 (vv - AA)^2 + q1 (vv - AA) + q0;
  chk["A2: THE CHART IDENTITY: with q2 = 3 q1^2/(8 q0), gam = -q1/(4 q0), S' = -Q'(gam)/Q(gam), c2 = gam S', S = S' + A c2, lam = -q0/(S'^4 Q(gam)): sum_k q_k (v - A)^k = Q(gam) [(v - A)^4 - (v - A)^3 (S - c2 v) - lam (S - c2 v)^4] identically in v, A, q0, q1, q3",
   zeroQ[lhs - Qg Nv]];
  chk["A2: det g = S - A c2 = S' (g = ((1, -A), (-c2, S)) the linear map of the binary forms)", zeroQ[(S - AA c2) - Sp]];
  chk["A2: simplified forms: Q(gam) = 1 + q3 gam + q2 gam^2 + (3/4) q1 gam^3 and Q'(gam) = q3 + 2 q2 gam + 2 q1 gam^2 (from q0 gam = -q1/4)",
   zeroQ[Qg - (1 + q3 gm + q2 gm^2 + (3/4) q1 gm^3)] && zeroQ[Qdg - (q3 + 2 q2 gm + 2 q1 gm^2)]];
  chk["A2: lam = lamEx: by the chart identity the binary form of P is Q(gam) F_m o g, so by A1 (covariance, homogeneity) I(P)^3/J(P)^2 = I(m)^3/J(m)^2 and lamEx(P) = lam; checked directly: for V^4 + q3 V^3 + q2 V^2 + q1 V + q0 (I, J are translation invariant) -(27/64) I^3/J^2 = -q0/(S'^4 Q(gam)) identically",
   zeroQ[-(27/64) Iinv[{1, q3, q2, q1, q0}]^3/Jinv[{1, q3, q2, q1, q0}]^2 - lam] &&
    Expand[Iinv[CoefficientList[Expand[(vv - AA)^4 + q3 (vv - AA)^3 + q2 (vv - AA)^2 + q1 (vv - AA) + q0], vv] // Reverse] - Iinv[{1, q3, q2, q1, q0}]] === 0];
  (* controls *)
  Module[{q2w = q1^2/(8 q0), Qzw, Qgw, Qdgw, Spw, c2w, Sw, lamw, Nvw, lhsw},
   Qzw = q0 z^4 + q1 z^3 + q2w z^2 + q3 z + 1; Qgw = Qzw /. z -> gm; Qdgw = D[Qzw, z] /. z -> gm;
   Spw = -Qdgw/Qgw; c2w = gm Spw; Sw = Spw + AA c2w; lamw = -q0/(Spw^4 Qgw);
   Nvw = (vv - AA)^4 - (vv - AA)^3 (Sw - c2w vv) - lamw (Sw - c2w vv)^4;
   lhsw = (vv - AA)^4 + q3 (vv - AA)^3 + q2w (vv - AA)^2 + q1 (vv - AA) + q0;
   ctrl["A2: a wrong Hessian condition (q2 = q1^2/(8 q0)) breaks the chart identity", ! zeroQ[lhsw - Qgw Nvw]]];
  Module[{gmw = -q1/(3 q0), Qgw, Qdgw, Spw, c2w, Sw, lamw, Nvw},
   Qgw = Qz /. z -> gmw; Qdgw = D[Qz, z] /. z -> gmw; Spw = -Qdgw/Qgw; c2w = gmw Spw; Sw = Spw + AA c2w; lamw = -q0/(Spw^4 Qgw);
   Nvw = (vv - AA)^4 - (vv - AA)^3 (Sw - c2w vv) - lamw (Sw - c2w vv)^4;
   ctrl["A2: a wrong gamma (-q1/(3 q0)) breaks the chart identity", ! zeroQ[lhs - Qgw Nvw]]]];
(* the decompositions used by the bounds *)
Module[{dl = AA - pa/3, E1, E0},
  E1 = 2 pa dl + 3 dl^2 + 4 AA^3 - 6 dl AA; E0 = AA^4 - AA^3 + pa AA^2 - pb AA;
  chk["A2: p1 = 4 pf iota + E1 with E1 = 2 pa dl + 3 dl^2 + 4 A^3 - 6 dl A (dl = A - pa/3); p2 = 6 A^2 - 3 dl; p0 = pf + E0, E0 = A^4 - A^3 + pa A^2 - pb A",
   zeroQ[p1A - (4 pf iotaS + E1)] && Expand[p2A - (6 AA^2 - 3 dl)] === 0 && Expand[p0A - (pf + E0)] === 0];
  chk["A2: gam = -p1/(4 p0) = -(iota + E1/(4 pf))/(1 + E0/pf)", zeroQ[-p1A/(4 p0A) + (iotaS + E1/(4 pf))/(1 + E0/pf)]];
  chk["A2: the A-map: T(A) - pa/3 = 2 A^2 - p1^2/(8 p0) (so |T(A) - pa/3| <= 2|A|^2 + |p1|^2/(8|p0|))", zeroQ[(TA - pa/3) - (2 AA^2 - p1A^2/(8 p0A))]]];
Module[{gm = gg, q3 = 4 AA - 1, Qg, Qdg},
  Qg = 1 + q3 gm + p2s gm^2 + (3/4) p1s gm^3; Qdg = q3 + 2 p2s gm + 2 p1s gm^2;
  chk["A2: -Q'(gam) - Q(gam) = gam - 4A - 4A gam - 2 p2 gam - p2 gam^2 - 2 p1 gam^2 - (3/4) p1 gam^3 (with p3 = 4A - 1)",
   Expand[(-Qdg - Qg) - (gm - 4 AA - 4 AA gm - 2 p2s gm - p2s gm^2 - 2 p1s gm^2 - (3/4) p1s gm^3)] === 0]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A3  the Phi identity"];
Module[{M, S = SS, A = AAm, c2 = cc2},
  M[u_] := (S u + A)/(1 + c2 u);
  chk["A3: M(u) = (S u + A)/(1 + c2 u) = S (u + c1)/(1 + c2 u) with c1 = A/S", zeroQ[M[uu] - S (uu + A/S)/(1 + c2 uu)]];
  chk["A3: M(u_i)/M(u_j) = (u_i/u_j) (1 + c1/u_i)/(1 + c1/u_j) (1 + c2 u_j)/(1 + c2 u_i)  (so Phi_ij = log((1 + c1/u_i)/(1 + c1/u_j)) - log((1 + c2 u_i)/(1 + c2 u_j)) mod 2 pi i)",
   zeroQ[M[ui]/M[uj] - (ui/uj) (1 + (A/S)/ui)/(1 + (A/S)/uj) (1 + c2 uj)/(1 + c2 ui)]];
  chk["A3: M is a Moebius map with determinant S - A c2 (nonzero iff S' != 0)", zeroQ[Det[{{S, A}, {c2, 1}}] - (S - A c2)]]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A4  theta and the base map in the variable nh"];
chk["A4: lamEx/lambda = (1 + x) B1^-4 (1 + iota)^3 (1 - jota)^-2 when pf = -lambda (1 + x)/B1^4",
  zeroQ[((-pf (1 + iotaS)^3/(1 - jotaS)^2)/lmb - (1 + xx) B1s^-4 (1 + iotaS)^3 (1 - jotaS)^-2) /. pf -> -lmb (1 + xx)/B1s^4]];
Module[{T3 = MpS (sg3 - R3s), w3, lC, x, nh},
  w3 = (T3 - lmb)/MpS; lC = lmb/MpS; x = -T3/lmb; nh = lmb/(T3 - lmb);
  chk["A4: with T3 = M_p (sigma3 - R3) and w3 = (T3 - lambda)/M_p: lambda_C := lambda/M_p = sigma3 - w3 - R3 (the node equation)", zeroQ[lC - (sg3 - w3 - R3s)]];
  chk["A4: -w3/lambda_C = 1 + x, x = -T3/lambda; nh := lambda/(T3 - lambda) = -1/(1 + x); 1/w3 = M_p nh/lambda", zeroQ[-w3/lC - (1 + x)] && zeroQ[nh + 1/(1 + x)] && zeroQ[1/w3 - MpS nh/lmb]];
  chk["A4: pf = M_p w3/B1^4 = -lambda (1 + x)/B1^4", zeroQ[MpS w3/B1s^4 - (-lmb (1 + x)/B1s^4)]]];
chk["A4: M_p = Q4 Q5^2 Q6^3 and Q6^3 Q5^2 Q4 w3/b1^4 = M_p w3/b1^4 (LR7/a1 (d): bf); al2 = Q6 b2/b1^2, al3 = Q6^2 Q5 b3/b1^3 (|al2| <= ep^8 |b2|/|b1|^2, |al3| <= ep^22 |b3|/|b1|^3)",
  Mp === Qv[4] Qv[5]^2 Qv[6]^3 && 2 ddE[[6]] == 8 && 4 ddE[[6]] + 2 ddE[[5]] == 22 && 2 (ddE[[4]] + 2 ddE[[5]] + 3 ddE[[6]]) == 40];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A5  the A3 model v^4 - v^3 = lambda"];
Module[{lam = vm^4 - vm^3, w},
  w = lam/(vm D[lam, vm]);
  chk["A5: dlog v/dlog lambda = (v - 1)/(4v - 3)", zeroQ[w - (vm - 1)/(4 vm - 3)]];
  chk["A5: w - 1/4 = -1/(4 (4v - 3)) and w - 1/3 = -v/(3 (4v - 3))", zeroQ[(vm - 1)/(4 vm - 3) - 1/4 + 1/(4 (4 vm - 3))] && zeroQ[(vm - 1)/(4 vm - 3) - 1/3 + vm/(3 (4 vm - 3))]];
  chk["A5: (R + 1/4)^4 - R^3 (R + 1) = (3/8) R^2 + (1/16) R + 1/256 (non-negative coefficients; so |v| >= |lambda|^(1/4) - 1/4 for every root)",
   Expand[(RR + 1/4)^4 - RR^3 (RR + 1) - ((3/8) RR^2 + (1/16) RR + 1/256)] === 0];
  chk["A5: critical points v = 0 (value 0) and 3/4 (value -27/256); u^4 - u^3 + 27/256 = (u - 3/4)^2 (u^2 + u/2 + 3/16), the double root has the largest modulus (others sqrt3/4)",
   Sort[vm /. Solve[D[lam, vm] == 0, vm]] === {0, 0, 3/4} && (lam /. vm -> 3/4) == -27/256 && Expand[uu^4 - uu^3 + 27/256 - (uu - 3/4)^2 (uu^2 + uu/2 + 3/16)] === 0 &&
    Abs[(-1 + I Sqrt[2])/4]^2 == 3/16 && 3/16 < 9/16];
  ctrl["A5: the A2 critical value 4/27 is not a critical value of the A3 model (u^4 - u^3 - 4/27 has no double root)", Discriminant[uu^4 - uu^3 - 4/27, uu] != 0]];

(* ------------------------------------------------------------------------------------------------------------------------------- *)
section["A6  the first correction (own rate)"];
(* grading Q_k -> et^{dd_k} Q_k: Q6 has grade 4.  As lambda -> oo: x -> 0, iota -> 0, jota -> (8/3) al2, so theta -> -4 log b1 - 2 log(1 - (8/3) al2), and
   b1 = sigma6 - R6 with R6 proportional to 1/w3 (w3-exponent -1 only) -> 0, al2 = Q6 b2/b1^2 with b2 = sigma5 - R5. *)
Module[{grade, s6, s5, thInf, ser, corners, cP6},
  grade = Thread[QA -> et^ddE QA];
  chk["A6: R6 has w3-exponent -1 only (so R6 -> 0 as lambda -> oo, w3 ~ -lambda_C -> oo)", Union[Exponent[#, Uu] & /@ (List @@ Expand[Rpoly[[6]]])] === {1}];
  s6 = sig[[6]] /. grade; s5 = (sig[[5]] - (Rpoly[[5]] /. Uu -> 0)) /. grade;
  thInf = -4 Log[s6] - 2 Log[1 - (8/3) et^4 Qv[6] s5/s6^2];
  ser = Normal[Series[thInf, {et, 0, 6}]];
  Print["  theta_oo = -4 log sigma6 - 2 log(1 - (8/3) Q6 b2/sigma6^2) to grade 6: ", InputForm[Expand[ser /. et -> 1]]];
  corners = Global`pkgGet[lr7Dir <> "/a1/e7-corners.m"]; cP6 = corners["corners"]["p6"]["c"];
  Print["  LR7/a1 e7-corners.m: c_p6 = ", cP6, ", thetaLeading = ", corners["corners"]["p6"]["thetaLeading"], ", ownRate = ", corners["corners"]["p6"]["ownRate"]];
  chk["A6: theta_oo = (4/3) Q6 + O(grade 6): the grade-4 part is (4/3) Q6 = -c_p6 (c_p6 = -4 Q6/3 from LR7/a1) and grades < 4 vanish",
   Expand[Coefficient[ser, et, 4]] === (4/3) Qv[6] && Expand[Coefficient[ser, et, 4] + cP6] === 0 && Table[Expand[Coefficient[ser, et, k]], {k, 0, 3}] === {0, 0, 0, 0}];
  chk["A6: the grade-4 part comes from -4 Q6 (log b1) + (16/3) Q6 (-2 log(1 - jota)): -4 + 16/3 = 4/3", -4 + 16/3 == 4/3];
  ctrl["A6: a wrong first correction c = -Q6 does not match theta_oo at grade 4", Expand[Coefficient[ser, et, 4] - Qv[6]] =!= 0]];

summaryExit[];
