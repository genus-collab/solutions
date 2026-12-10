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
(* d3a3-c.wls -- agent d3-a3, step C: the TAILS of the A3 model v^4 - v^3 = lambda (the analogue of lem:E6Itails (a), (b)); exact rational arithmetic.
   Densities: dlog v_i = w_i dlog lambda, w_i = (v_i - 1)/(4 v_i - 3) (d3a3-a A5).
   C1  TOP (order 1/4): for |lambda| > 1 every root has |v| >= |lambda|^(1/4) - 1/4, hence |w_i - 1/4| = 1/(4|4 v_i - 3|) <= Dtop(|lambda|) := 1/(16 (|lambda|^(1/4) - 1)),
       and y^(1/4) Dtop(y) is non-increasing.
   C2  BOTTOM (orders 1 and 1/3): for |lambda| <= lam0 = 1/64:
       the big root: v -> 1 + lambda/v^3 is a contraction of {|v - 1| <= rho1 |lambda|} into itself (rho1 = 11/10): |v1 - 1| <= rho1 |lambda|, |w1| <= C1 |lambda|;
       the three small roots: for each cube root z of -lambda, v -> z (1 - v)^(-1/3) (principal branch) is a contraction of {|v| <= rho3 |lambda|^(1/3)} into
       itself (rho3 = 6/5); the three fixed points lie in disjoint sectors |arg v - arg z| <= pi/6, so with v1 they are the four roots;
       |w_k - 1/3| = |v_k|/(3 |4 v_k - 3|) <= C3 |lambda|^(1/3).
   C3  the consequence for the integrals along horizontal rays (as lem:E6Itails): with r_top = 1/4, r_bot = 1/3 (1 for the big root), the deviation of the
       integral against e^(hbar ell) from the pure-slope integral is <= |e^(hbar ell0)| |N| D(|lambda(ell0)|)/(r - Re hbar) (top), /(r + Re hbar) (bottom),
       finite for -1/3 < Re hbar < 1/4.  Slopes of the corner form a456 dlog(u1/u2) + b456 dlog(u2/u3) + c456 dlog(u3/u4): 0 at the top (all w_i -> 1/4,
       coefficients summing to 0), -kappa_big/3 at the bottom (kappa_big the coefficient of dlog of the big root).
   C4  numerical sanity at sample points (NOT part of the proof); controls. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/d3a3-lib.wl"];
Print["d3a3-c.wls   ", DateString[]];
zeroQ[e_] := Together[e] === 0;

section["C1  the top, |lambda| > 1"];
chk["C1: |lambda| = |v|^3 |v - 1| <= R^3 (R + 1) <= (R + 1/4)^4 with R = |v| ((R + 1/4)^4 - R^3 (R + 1) = (3/8) R^2 + R/16 + 1/256 >= 0), so |v| >= |lambda|^(1/4) - 1/4",
  Expand[(RR + 1/4)^4 - RR^3 (RR + 1) - ((3/8) RR^2 + RR/16 + 1/256)] === 0];
chk["C1: w - 1/4 = -1/(4 (4v - 3)) and |4v - 3| >= 4|v| - 3 >= 4 |lambda|^(1/4) - 4 > 0 for |lambda| > 1, so |w - 1/4| <= 1/(16 (|lambda|^(1/4) - 1))",
  zeroQ[(vm - 1)/(4 vm - 3) - 1/4 + 1/(4 (4 vm - 3))] && Expand[4 (YY - 1/4) - 3 - (4 YY - 4)] === 0];
chk["C1: y^(1/4) Dtop(y) = (1/16)/(1 - y^(-1/4)) is non-increasing in y > 1 (derivative in Y = y^(1/4) is -(1/16)/(Y - 1)^2 < 0)",
  Together[D[YY/(16 (YY - 1)), YY] + (1/16)/(YY - 1)^2] === 0];
ctrl["C1: with the A2 limit 1/3 in place of 1/4 the top deviation does not vanish: w - 1/3 = -v/(3 (4v - 3)) -> -1/12 as v -> oo", Limit[(vm - 1)/(4 vm - 3) - 1/3, vm -> Infinity] == -1/12];

section["C2  the bottom, |lambda| <= lam0"];
lam0 = 1/64; mu0 = 1/4;              (* mu0 = lam0^(1/3) *)
chk["C2: mu0^3 = lam0", mu0^3 == lam0];
bigRoot[r1_] := <|"self" -> ((1 - r1 lam0)^3 >= 1/r1), "contr" -> (3 lam0/(1 - r1 lam0)^4 < 1), "disc" -> (r1 lam0 < 1/4)|>;
smallRoots[r3_] := <|"self" -> (r3^3 (1 - r3 mu0) >= 1), "contr" -> ((mu0/3)^3 < (1 - r3 mu0)^4), "inside" -> (r3 mu0 < 1/2)|>;
rho1 = 11/10; rho3 = 6/5;
chk["C2: big root: for |lambda| <= 1/64, T(v) = 1 + lambda/v^3 maps |v - 1| <= (11/10)|lambda| into itself ((1 - rho1 lam0)^3 >= 1/rho1; the condition is monotone in |lambda|) and |T'| = 3|lambda|/|v|^4 <= 3 lam0/(1 - rho1 lam0)^4 < 1",
  AllTrue[Values[bigRoot[rho1]], TrueQ]];
chk["C2: small roots: for |lambda| <= 1/64 and each cube root z of -lambda, T(v) = z (1 - v)^(-1/3) maps |v| <= (6/5)|lambda|^(1/3) into itself (rho3^3 (1 - rho3 mu0) >= 1) and |T'| <= (mu0/3)(1 - rho3 mu0)^(-4/3) < 1",
  AllTrue[Values[smallRoots[rho3]], TrueQ]];
chk["C2: the four roots are distinct: |v| <= rho3 mu0 = 3/10 < 1/2 gives Re(1 - v) > 0, so |arg (1 - v)^(-1/3)| < pi/6 and the three small roots lie in disjoint sectors of opening pi/3 about the arguments of the cube roots of -lambda; the big root lies in |v - 1| <= rho1 lam0 < 1/4, disjoint from |v| <= 3/10",
  rho3 mu0 < 1/2 && rho1 lam0 + rho3 mu0 < 1];
C1c = rho1/(1 - 4 rho1 lam0); C3c = rho3/(3 (3 - 4 rho3 mu0));
chk["C2: |w1| = |v1 - 1|/|4 v1 - 3| <= rho1 |lambda|/(1 - 4 rho1 |lambda|) <= C1 |lambda| with C1 = " <> ToString[C1c] <> " (~" <> ToString[N[C1c, 5]] <> ")", C1c == 176/149 && 1 - 4 rho1 lam0 > 0];
chk["C2: |w_k - 1/3| = |v_k|/(3 |4 v_k - 3|) <= rho3 |lambda|^(1/3)/(3 (3 - 4 rho3 |lambda|^(1/3))) <= C3 |lambda|^(1/3) with C3 = " <> ToString[C3c], C3c == 2/9 && 3 - 4 rho3 mu0 > 0];
ctrl["C2: rho3 = 11/10 is too small (the small-root self-map fails)", ! TrueQ[smallRoots[11/10]["self"]]];
ctrl["C2: lam0 = 1/8 is too large for rho3 = 6/5 (the small-root self-map fails at mu0 = 1/2)", ! (rho3^3 (1 - rho3/2) >= 1)];

section["C3  the consequence along horizontal rays"];
(* E6 lem:E6Itails consequence: if y^r D(y) is non-increasing (top) [resp. y^(-r) D(y) non-decreasing (bottom)] then D(y e^x) <= D(y) e^(-r |x|) for x >= 0 [x <= 0]; the
   integral of |e^(hbar ell)| |N| D(|lambda|) along the ray ell0 + x (x from 0 to +oo [-oo]) is <= |e^(hbar ell0)| |N| D(y0) / (r -+ Re hbar). *)
chk["C3: integral of e^{(a - r) x} over x in [0, oo) is 1/(r - a) for a < r (top), and of e^{(a + r) x} over (-oo, 0] is 1/(r + a) for a > -r (bottom)",
  Integrate[Exp[(aa - rr) xx], {xx, 0, Infinity}, Assumptions -> aa < rr] === 1/(rr - aa) && Simplify[Integrate[Exp[(aa + rr) xx], {xx, -Infinity, 0}, Assumptions -> aa > -rr] - 1/(rr + aa)] === 0];
chk["C3: slopes of the corner form sum_i kappa_i dlog u_i (sum_i kappa_i = 0 for a456 dlog(u1/u2) + b456 dlog(u2/u3) + c456 dlog(u3/u4)): 0 at the top, -kappa_big/3 at the bottom",
  Module[{k1 = a4, k2 = b4 - a4, k3 = c4 - b4, k4 = -c4}, Expand[k1 + k2 + k3 + k4] === 0 && Expand[(k1 + k2 + k3 + k4)/4] === 0 && Expand[0 k1 + (k2 + k3 + k4)/3 + k1/3] === 0]];

section["C5  the root bounds used for the Phi terms (d3a3-b B6)"];
(* every root u of u^4 - u^3 = lam satisfies |u| <= 1 + |lam|^(1/4) and |u| >= min(1, (|lam|/2)^(1/3)):
   if |u| > 1 + Y (Y := |lam|^(1/4)) then |u|^3 |u - 1| >= |u|^3 (|u| - 1) > (1 + Y)^3 Y >= Y^4 = |lam|, a contradiction;
   if |u| < 1 then |lam| = |u|^3 |u - 1| <= 2 |u|^3. *)
chk["C5: (1 + Y)^3 Y - Y^4 = Y + 3 Y^2 + 3 Y^3 has non-negative coefficients, so |u| > 1 + |lam|^(1/4) is impossible: max |u_i| <= 1 + |lam|^(1/4)",
  Expand[(1 + YY)^3 YY - YY^4 - (YY + 3 YY^2 + 3 YY^3)] === 0];
Module[{ok = True},
  Do[Module[{lam = R0 Exp[I ph], rts},
     rts = vv /. NSolve[vv^4 - vv^3 - lam == 0, vv, WorkingPrecision -> 40];
     ok = ok && Max[Abs[rts]] <= 1 + R0^(1/4) && Min[Abs[rts]] >= Min[1, (R0/2)^(1/3)]], {R0, {10^-30, 10^-12, 10^-3, 1/10, 1, 7, 10^4, 10^20}}, {ph, Range[0, 2 Pi - 1/10, Pi/5]}];
  chk["C5 (sanity, NOT part of the proof): both root bounds hold at 80 sample points", ok]];

section["C4  numerical sanity (NOT part of the proof)"];
Module[{ok = True, worstTop = 0, worstB1 = 0, worstB3 = 0},
  Do[Module[{lam = R0 Exp[I ph], rts, ws},
     rts = vv /. NSolve[vv^4 - vv^3 - lam == 0, vv, WorkingPrecision -> 40];
     ws = (rts - 1)/(4 rts - 3);
     If[R0 > 1, Module[{d = Max[Abs[ws - 1/4]], b = 1/(16 (R0^(1/4) - 1))}, worstTop = Max[worstTop, d/b]; ok = ok && d <= b]];
     If[R0 <= 1/64, Module[{big = First[SortBy[rts, Abs[# - 1] &]], smalls}, smalls = DeleteCases[rts, big];
        worstB1 = Max[worstB1, Abs[(big - 1)/(4 big - 3)]/(C1c R0)]; worstB3 = Max[worstB3, Max[Abs[(smalls - 1)/(4 smalls - 3) - 1/3]]/(C3c R0^(1/3))];
        ok = ok && Abs[(big - 1)/(4 big - 3)] <= C1c R0 && Max[Abs[(smalls - 1)/(4 smalls - 3) - 1/3]] <= C3c R0^(1/3)]]],
   {R0, {10^-8, 10^-4, 1/100, 1/64, 2, 10, 10^3, 10^6}}, {ph, Range[0, 2 Pi - 1/10, Pi/7]}];
  Print["  max ratio of the observed deviation to the bound: top ", N[worstTop, 4], ", bottom big root ", N[worstB1, 4], ", bottom small roots ", N[worstB3, 4]];
  chk["C4 (sanity): the observed densities satisfy the bounds at 112 sample points", ok]];

summaryExit[];
