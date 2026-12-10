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
(* c1a3-c.wls -- agent c1-a3, step C: NUMERICAL SANITY of the p6 enclosure (high-precision floats; NOT part of the proof).
   For t in {5, 11/2, 6, 8, 10, 15, 20}:
   C1  the fixed point of the p6 wall map (iterated at 200 digits): it lies in the certified polydisc; |Log rho| <= E(t) (data/enc-p6.m) and the
       ratio |Log rho|/E(t); rho - 1 against c-free leading remainder -(4/3) Q5 Q6.
   C2  the quartic at the fixed point: its roots (NSolve), the double root b1 v (|v - 3/4|), the other two (moduli), lamEx = -27/256, J != 0.
   C3  the fibre point X' rebuilt from the fixed point (roots of the three arm polynomials, w's): the ORBIT SUMS S_i(Q, w) (not the Levi form)
       satisfy S_i = sigma_i (i != 3) and sigma_3 - S_3 = lambda_C (relative to the scale sum_omega |term|); e^{<alpha_6, X'>} = 1; the smallest
       |1 - e^{<beta, X'>}| over the other 124 roots.
   C4  the value u = kappa_p lambda against track7 (state-A.m samples, tracker label 1') and LR7/a1 (e7-corners-num.m, t = 10, 15, 20).
   The PASS/FAIL lines are sanity checks of the proof's conclusions at sample times, with the stated numerical tolerances. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/c1a3-lib.wl"];
Print["c1a3-c.wls   ", DateString[]];
enc = Global`pkgGet[c1Dir <> "/data/enc-p6.m"];
prec = 250;
nAbs[x_] := If[x == 0, 10^(-Floor[Accuracy[x]]), Abs[x]];        (* an upper bound of |x| for an inexact number, also when it prints as 0 *)
Ecomp[t_] := enc["Epoly"] /. Global`s -> Exp[-t/2];
posRoots = "posRoots" /. gd7;
st7 = Global`pkgGet[projDir <> "/work/route2e7/track7/state-A.m"];
smpTimes = st7["samples"][[All, 1]];
Print["  track7 sample times available: ", Short[smpTimes, 3], " (", Length[smpTimes], " samples); tracker names ", st7["names"]];
num7 = Global`pkgGet[lr7Dir <> "/a1/data/e7-corners-num.m"];
idx1p = First[FirstPosition[st7["names"], "1'"]];

solveP6[t_] := Module[{x, Qs, sigN, Rf, base, v, nu, it = 0, dev = 1, baseN, vN, nuN, al2, al3, B1, B2, B3, Mpn, Rv, lam, rhoN, c, devs},
   x = SetPrecision[-2 Pi I marks/48 + t ddE, prec + 20];
   Qs = Exp[-x];
   sigN = Table[sig[[i]] /. Thread[QA -> Qs], {i, 7}];
   Mpn = Qs[[4]] Qs[[5]]^2 Qs[[6]]^3;
   Rf[bs_, U_] := Table[Rpoly[[i]] /. Join[Thread[baseSyms -> bs], {Uu -> U}, Thread[QA -> Qs]], {i, 7}];
   base = sigN[[baseIdx]]; v = SetPrecision[3/4, prec + 20]; nu = SetPrecision[256/27, prec + 20];
   While[it < 200 && dev > 10^-(prec + 5),
    {B3, B2, B1} = base[[{3, 4, 5}]];
    al2 = Qs[[6]] B2/B1^2; al3 = Qs[[6]]^2 Qs[[5]] B3/B1^3;
    Rv = Rf[base, Mpn nu];
    baseN = sigN[[baseIdx]] - Rv[[baseIdx]];
    vN = 3/4 + (al3 - 2 al2 v)/(4 v^2);
    nuN = 1/(B1^4 (-(v^4 - v^3 + al2 v^2 - al3 v)));
    dev = Max[Abs[Join[baseN - base, {vN - v, nuN - nu}]]];
    base = baseN; v = vN; nu = nuN; it++];
   Rv = Rf[base, Mpn nu];
   {B3, B2, B1} = base[[{3, 4, 5}]]; al2 = Qs[[6]] B2/B1^2; al3 = Qs[[6]]^2 Qs[[5]] B3/B1^3;
   Module[{bfv = -(v^4 - v^3 + al2 v^2 - al3 v), dv = v - 3/4, Xd},
    Xd = (B1^4 - 1) bfv + (-dv^2 (v^2 + v/2 + 3/16) - al2 v^2 + al3 v);
    devs = {-Rv[[baseIdx]], (al3 - 2 al2 v)/(4 v^2), -(256/27) Xd/(B1^4 bfv)}];
   lam = Mpn (sigN[[3]] - Rv[[3]]) - 1/nu;
   c = -(4/3) Qs[[6]];
   rhoN = lam/((-27/256) (1 + c));
   <|"t" -> t, "x" -> x, "Q" -> Qs, "sig" -> sigN, "base" -> base, "v" -> v, "nu" -> nu, "its" -> it, "dev" -> dev, "lambda" -> lam, "rho" -> rhoN,
     "Mp" -> Mpn, "w3" -> 1/(Mpn nu), "u" -> Exp[varpiP6 . x] lam, "R3" -> Rv[[3]], "dBase" -> devs[[1]], "dV" -> devs[[2]], "dNu" -> devs[[3]]|>];

okAll = True;
Do[Module[{sol, s, theta, Et, inPD, rad, al2, al3, bf, rts, dbl, others, II, JJ, lamEx, ev, fv, gv, ww, Sw, scale, devS, lamC, aRat, minW, track, cmp},
   sol = solveP6[t]; s = Exp[-t/2];
   theta = Log[sol["rho"]]; Et = Ecomp[t];
   Print[""]; Print["--- t = ", t, ":  iterations ", sol["its"], ", last step ", sci[sol["dev"]], ";  lambda = ", N[sol["lambda"], 20], atm[]];
   (* C1 *)
   rad = enc["polydisc"];
   Module[{dB = sol["dBase"], dV = sol["dV"], dNu = sol["dNu"], rB, rV, rN},
    rB = Table[nAbs[dB[[j]]]/(rad["baseRadii"][[j, 1]] s^rad["baseRadii"][[j, 2]]), {j, 6}]; rV = nAbs[dV]/(rad["vRadius"][[1]] s^8); rN = nAbs[dNu]/(rad["nuRadius"][[1]] s^8);
    inPD = Max[rB] <= 1 && rV <= 1 && rN <= 1;
    Print["  deviations from the centre (cancellation-free: -R_j, (al3 - 2 al2 v)/(4 v^2), -(256/27) X/(B1^4 bfv)) over the radii: base ", N[rB, 4], ";  v ", N[rV, 4], ";  nu ", N[rN, 4],
     ";  agreement with the plain differences: ", sci[Max[Table[nAbs[(sol["base"][[j]] - sol["sig"][[baseIdx[[j]]]]) - dB[[j]]], {j, 6}]]]]];
   okAll = achk["C1 t = " <> ToString[t] <> ": the numerical fixed point lies in the certified polydisc", inPD] && okAll;
   Print["  |Log rho| = ", sci[nAbs[theta]], ",  E(t) = ", sci[Et], ",  ratio ", N[Abs[theta]/Et, 6], ";  (rho (1 + c) - 1 - c)/(Q5 Q6) = ",
    N[(sol["rho"] (1 - (4/3) sol["Q"][[6]]) - 1 + (4/3) sol["Q"][[6]])/(sol["Q"][[5]] sol["Q"][[6]]), 8], "  (expected -4/3 + O(s^2))"];
   okAll = achk["C1 t = " <> ToString[t] <> ": |Log rho| <= E(t)", Abs[theta] <= Et] && okAll;
   (* C2 *)
   {al2, al3} = {sol["Q"][[6]] sol["base"][[4]]/sol["base"][[5]]^2, sol["Q"][[6]]^2 sol["Q"][[5]] sol["base"][[3]]/sol["base"][[5]]^3};
   bf = 1/(sol["nu"] sol["base"][[5]]^4);
   rts = vv /. NSolve[Pq[vv, al2, al3, bf] == 0, vv, WorkingPrecision -> prec];
   dbl = Select[rts, Abs[# - sol["v"]] < 10^-(prec/3) &]; others = Select[rts, Abs[# - sol["v"]] >= 10^-(prec/3) &];
   II = Iinv[{1, -1, al2, -al3, bf}]; JJ = Jinv[{1, -1, al2, -al3, bf}]; lamEx = -(27/64) II^3/JJ^2;
   Print["  quartic: |al2| = ", sci[Abs[al2]], ", |al3| = ", sci[Abs[al3]], ", |bf - 27/256| = ", sci[Abs[bf - 27/256]], ";  roots near v: ", Length[dbl],
    ", |v - 3/4| = ", sci[Abs[sol["v"] - 3/4]], ";  other moduli ", N[Abs[others], 6], ";  |lamEx + 27/256| <= ", sci[nAbs[lamEx + 27/256]], ", |J| = ", N[Abs[JJ], 6]];
   okAll = achk["C2 t = " <> ToString[t] <> ": P has the double root v (two roots within 1e-66 of v), the other two roots have modulus < 3/4 and differ; lamEx = -27/256 to 1e-100",
     Length[dbl] == 2 && Length[others] == 2 && Max[Abs[others]] < 3/4 && Abs[others[[1]] - others[[2]]] > 1/10 && nAbs[lamEx + 27/256] < 10^-100] && okAll;
   (* C3: the fibre point from the arm roots *)
   ev = mu /. NSolve[mu^3 - sol["base"][[1]] mu^2 + sol["Q"][[1]] sol["base"][[2]] mu - sol["Q"][[1]]^2 sol["Q"][[2]] sol["w3"] == 0, mu, WorkingPrecision -> prec];
   fv = sol["base"][[5]] Join[{sol["v"], sol["v"]}, others];
   gv = mu /. NSolve[mu^2 - sol["base"][[6]] mu + sol["Q"][[7]] sol["w3"] == 0, mu, WorkingPrecision -> prec];
   ww = {ev[[1]], ev[[1]] ev[[2]]/sol["Q"][[1]], sol["w3"], fv[[1]] fv[[2]] fv[[3]]/(sol["Q"][[6]]^2 sol["Q"][[5]]), fv[[1]] fv[[2]]/sol["Q"][[6]], fv[[1]], gv[[1]]};
   devS = Table[Module[{terms = (Times @@ (sol["Q"]^(fw[[i]] - #))) (Times @@ (ww^(Cart . #))) & /@ orbs[[i]]},
      scale = Total[Abs[terms]];
      If[i == 3, nAbs[(sol["sig"][[3]] - Total[terms]) - sol["lambda"]/sol["Mp"]]/scale, nAbs[Total[terms] - sol["sig"][[i]]]/scale]], {i, 7}];
   aRat = Table[(1/sol["Q"][[j]]) Times @@ (ww^Cart[[j]]), {j, 7}];
   Module[{allW = Table[Abs[1 - Times @@ (Exp[posRoots[[k]] . Log[1/sol["Q"]]] (Times @@ (ww^(Cart . posRoots[[k]]))))], {k, Length[posRoots]}], sorted},
    sorted = Sort[N[allW, 10]];
    Print["  orbit sums at X': relative deviations |S_i - sigma_i|/scale (i != 3), |sigma_3 - S_3 - lambda_C|/scale: ", sci /@ devS];
    Print["  e^{<alpha_j, X'>} - 1 (j = 1..7): ", sci /@ (nAbs /@ (aRat - 1)), ";  the two smallest |1 - e^{<beta, X'>}| over the 63 positive roots: ", sci /@ Take[sorted, 2]];
    okAll = achk["C3 t = " <> ToString[t] <> ": the rebuilt X' satisfies the fibre equations through the raw orbit sums (relative 1e-60), e^{<alpha_6, X'>} = 1, and alpha_6 is the only positive root with e^{<beta, X'>} = 1 (next |1 - e^beta| > 1e-3)",
      Max[devS] < 10^-60 && nAbs[aRat[[6]] - 1] < 10^-60 && nAbs[First[SortBy[allW, N]]] < 10^-60 && sorted[[2]] > 10^-3] && okAll];
   (* C4 *)
   track = SelectFirst[st7["samples"], #[[1]] == t &, None];
   If[track =!= None,
    cmp = nAbs[track[[2, idx1p]]/sol["u"] - 1];
    Print["  track7 (state-A.m) at t = ", t, ": |u_track(1')/u - 1| = ", sci[cmp], ";  other labels: ", Table[st7["names"][[k]] -> sci[Abs[track[[2, k]]/sol["u"] - 1]], {k, 8}]];
    okAll = achk["C4 t = " <> ToString[t] <> ": track7's value of label 1' equals the p6 fixed-point value (relative 1e-30)", cmp < 10^-30] && okAll,
    Print["  (no track7 sample at t = ", t, ")"]];
   If[KeyExistsQ[num7["num"], t],
    cmp = nAbs[num7["num"][t]["p6"]["u"]/sol["u"] - 1];
    Print["  LR7/a1 e7-corners-num.m at t = ", t, ": |u_a1/u - 1| = ", sci[cmp]];
    okAll = achk["C4 t = " <> ToString[t] <> ": LR7/a1's exact fibre value of p6 equals the fixed-point value (relative 1e-60)", cmp < 10^-60] && okAll]],
  {t, {5, 11/2, 6, 8, 10, 15, 20}}];
Print[""]; Print["  (all sanity checks at the sample times: ", okAll, ")"];
aSummaryExit[];
