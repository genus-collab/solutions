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
(* c1a3-e.wls [T0] -- agent c1-a3, step E: the chart (d5) along the FIBRE near the p6 critical value (exact rational arithmetic).
   For every t >= t0 (s <= s0) and every lambda in the closed disc |lambda + 27/256| <= Cl (Lambda = kappa_p lambda):
   E1  the base system over Lambda, in the unknowns x = (base 1..6, nu) with base -> sigma - R(base, M_p nu), nu -> 1/(T3(base, nu) - lambda),
       T3 = M_p (sigma_3 - R_3(base, M_p nu)), maps an explicit polydisc into itself and is a contraction there: a UNIQUE fibre point in that
       polydisc, holomorphic in lambda; at it lambda = T3 - 1/nu, i.e. Lambda = kappa_C lambda_C with w3 = 1/(M_p nu) (the fibre equations).
   E2  at that point the A3 arm has (al2, al3, bf) in the certified chart region D = {|al2| <= 1/1000, |al3| <= 1/1000, |bf - 27/256| <= 1/20}
       of c1a3-d.wls: the Moebius chart of LR7/a1 (d5) exists uniquely there with lam = lamEx, and (c1a3-b B1, D6 contains D) every multiple root
       of the A3 arm there is the top double root (the p6 collision f1 = f2); |iota|, |jota| <= 1/10, so theta_p6 = log(lamEx/lambda) is given by
       the formula of LR7/a1 (e) with principal logarithms; and |theta_p6| <= an explicit bound.
   Controls: a lambda-disc too large (reaching lambda = 0) is not certified; the base radii too small fail. *)
Global`pkgGet[StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"] <> "/c1a3-lib.wl"];
argsE = Rest[$ScriptCommandLine];
t0 = If[Length[argsE] >= 1, ToExpression[argsE[[1]]], 5];
Print["c1a3-e.wls   ", DateString[], "   t0 = ", t0];
rnd[x_] := If[IntegerQ[x] || Head[x] === Rational, Ceiling[x 10^8]/10^8, Print["rnd: not a rational: ", Short[x, 2]]; Abort[]];
s0 = epZero[t0];
achk["E0: e^{-t0/2} < s0 (exact certificate)", Sum[(t0/2)^k/k!, {k, 0, 60}] > 1/s0];
sdev = Table[majPoly[sig[[baseIdx[[j]]]] - 1, Qbnd], {j, 6}];
sdev3 = majPoly[sig[[3]] - 1, Qbnd];
udevOf[rad_] := Table[epAt[sdev[[j]], s0] + rad[[j, 1]] s0^rad[[j, 2]], {j, 6}];
bndsOf[udev_, KU_] := Join[Table[{baseSyms[[j]], 1 + udev[[j]], 0}, {j, 6}], {{Uu, KU, 40}}, Qbnd];
{chartA, chartB, chartC} = {1/1000, 1/1000, 1/20};               (* the certified chart region D of c1a3-d.wls *)

asec["E1  the base system over Lambda = kappa_p lambda, |lambda + 27/256| <= Cl"];
(* x = (base 1..6; nu).  |nu| <= numax (a disc centred at 0).  F_nu = 1/(T3 - lambda), |T3| <= KT3 s^40, |lambda| >= lmin := 27/256 - Cl. *)
fibreMaps[rad_, numax_, Cl_] := Module[{udev = udevOf[rad], bnds, M, R3m, T3maj, KT3, lmin = 27/256 - Cl},
   bnds = bndsOf[udev, numax];
   M = Table[majPoly[Rpoly[[baseIdx[[j]]]], bnds], {j, 6}];
   R3m = majPoly[Rpoly[[3]], bnds];
   T3maj = epMul[<|40 -> 1|>, epAdd[<|0 -> 1|>, sdev3, R3m]]; KT3 = epBound[T3maj, 40, s0];
   <|"udev" -> udev, "bnds" -> bnds, "M" -> M, "KT3" -> KT3, "lmin" -> lmin, "nuNew" -> 1/(lmin - KT3 s0^40)|>];
fibreRadii[Cl_] := Module[{rad = ConstantArray[{1/100, 0}, 6], numax, fm, it},
   numax = rnd[2/(27/256 - Cl)];
   Do[fm = fibreMaps[rad, numax, Cl]; rad = Table[{rnd[2 epBound[fm["M"][[j]], epMin[fm["M"][[j]]], s0]], epMin[fm["M"][[j]]]}, {j, 6}], {it, 4}];
   {rad, numax}];
fibreVerify[rad_, numax_, Cl_] := Module[{fm = fibreMaps[rad, numax, Cl], ok},
   ok = <|"base self-map: |R_j| <= K_j s^n_j for all s <= s0" -> AllTrue[Table[epMin[fm["M"][[j]]] >= rad[[j, 2]] && epBound[fm["M"][[j]], rad[[j, 2]], s0] <= rad[[j, 1]], {j, 6}], TrueQ],
     "nu self-map: |F_nu| <= 1/(|lambda| - |T3|) <= numax, and |lambda| - |T3| > 0 (F_nu continuous)" -> (fm["lmin"] - fm["KT3"] s0^40 > 0 && fm["nuNew"] <= numax),
     "B1 != 0: |B1 - 1| < 1/10" -> (fm["udev"][[5]] < 1/10)|>;
   <|"fm" -> fm, "ok" -> ok|>];
(* contraction in the weighted max norm (weights K_j s^n_j for the base, numax for nu) *)
fibreLip[rad_, numax_, Cl_, fm_] := Module[{bnds = fm["bnds"], dmat = ConstantArray[<||>, {7, 7}], rr, L, T3d, den = (fm["lmin"] - fm["KT3"] s0^40)^2},
   rr = Append[rad, {numax, 0}];
   Do[dmat[[j, l]] = majPoly[D[Rpoly[[baseIdx[[j]]]], baseSyms[[l]]], bnds], {j, 6}, {l, 6}];
   Do[dmat[[j, 7]] = epMul[<|40 -> 1|>, majPoly[D[Rpoly[[baseIdx[[j]]]], Uu], bnds]], {j, 6}];
   (* F_nu = 1/(T3 - lambda): dF_nu = -dT3/(T3 - lambda)^2, dT3/dbase_l = -M_p dR_3/dbase_l, dT3/dnu = -M_p^2 dR_3/dUu *)
   Do[dmat[[7, l]] = epScale[epMul[<|40 -> 1|>, majPoly[D[Rpoly[[3]], baseSyms[[l]]], bnds]], 1/den], {l, 6}];
   dmat[[7, 7]] = epScale[epMul[<|80 -> 1|>, majPoly[D[Rpoly[[3]], Uu], bnds]], 1/den];
   L = Table[Fold[epAdd, <||>, Table[If[Length[dmat[[i, k]]] == 0, <||>, epMul[dmat[[i, k]], <|rr[[k, 2]] - rr[[i, 2]] -> rr[[k, 1]]/rr[[i, 1]]|>]], {k, 7}]], {i, 7}];
   <|"minOrd" -> Min[epMin /@ L], "Lip" -> If[Min[epMin /@ L] >= 0, Max[Table[epBound[L[[i]], 0, s0], {i, 7}]], $Failed]|>];
(* the A3 arm at the fibre point: |al2| <= Kal2 s^8, |al3| <= Kal3 s^22, bf = 1/(nu B1^4) = (T3 - lambda)/B1^4 *)
armData[rad_, numax_, Cl_, fm_] := Module[{u5 = fm["udev"][[5]], Kal2, Kal3, u1, B14, bfdev, iotaB, jotaB, bfMin, thetaB},
   Kal2 = (1 + fm["udev"][[4]])/(1 - u5)^2; Kal3 = (1 + fm["udev"][[3]])/(1 - u5)^3;
   u1 = epAdd[sdev[[5]], <|rad[[5, 2]] -> rad[[5, 1]]|>];
   B14 = epAt[epAdd[epScale[u1, 4], epScale[epMul[u1, u1], 6], epScale[epMul[epMul[u1, u1], u1], 4], epMul[epMul[u1, u1], epMul[u1, u1]]], s0];   (* |B1^4 - 1| at s0 *)
   bfdev = (fm["KT3"] s0^40 + Cl + (27/256) B14)/(1 - u5)^4;      (* |bf - 27/256| <= (|T3| + |lambda + 27/256| + (27/256)|B1^4 - 1|)/|B1|^4 *)
   bfMin = 27/256 - bfdev;
   iotaB = (Kal2^2 s0^16 + 3 Kal3 s0^22)/(12 bfMin); jotaB = (8/3) Kal2 s0^8 + (9 Kal2 Kal3 s0^30 + 27 Kal3^2 s0^44 + 2 Kal2^3 s0^24)/(27 bfMin);
   (* theta_p6 = log(-w3/lC) - 4 log b1 + 3 log(1 + iota) - 2 log(1 - jota) (LR7/a1 (e)); -w3/lC = 1/(1 + Uu (R3 - sigma3)), |Uu (R3 - sigma3)| <= numax s^40 (1 + |sigma3 - 1| + |R3|) = numax |T3|/|M_p|... bounded by numax KT3 s0^40;
      |log(1 + x)| <= |x|/(1 - |x|) *)
   thetaB = Module[{x1 = numax fm["KT3"] s0^40, x2 = epAt[u1, s0]}, x1/(1 - x1) + 4 x2/(1 - x2) + 3 iotaB/(1 - iotaB) + 2 jotaB/(1 - jotaB)];
   <|"Kal2" -> Kal2, "Kal3" -> Kal3, "bfdev" -> bfdev, "iota" -> iotaB, "jota" -> jotaB, "theta" -> thetaB,
     "inD" -> (Kal2 s0^8 <= chartA && Kal3 s0^22 <= chartB && bfdev <= chartC && bfMin > 0)|>];
Cl = 1/25;
{radF, numaxF} = fibreRadii[Cl];
fv = fibreVerify[radF, numaxF, Cl];
Print["  Cl = ", Cl, ":  base radii ", radF, ";  |nu| <= ", numaxF, ";  |T3| <= ", sci[fv["fm"]["KT3"]], " s^40"];
KeyValueMap[achk["E1 (|lambda + 27/256| <= " <> ToString[Cl] <> "): " <> #1, #2] &, fv["ok"]];
flip = fibreLip[radF, numaxF, Cl, fv["fm"]];
Print["  weighted Lipschitz bound: min exponent ", flip["minOrd"], ", value at s0 ", If[flip["Lip"] === $Failed, "n/a", sci[flip["Lip"]]]];
achk["E1: the fibre map is a contraction of the polydisc for every s <= s0 and every such lambda: a UNIQUE fibre point there, holomorphic in lambda (and the fixed point of the wall map of c1a3-b is this point at lambda = the critical value)",
  flip["Lip"] =!= $Failed && flip["Lip"] < 1];

asec["E2  the A3 arm along the fibre: inside the certified chart region D"];
ad = armData[radF, numaxF, Cl, fv["fm"]];
Print["  |al2| <= ", sci[ad["Kal2"] s0^8], ", |al3| <= ", sci[ad["Kal3"] s0^22], ", |bf - 27/256| <= ", sci[ad["bfdev"]], ";  |iota| <= ", sci[ad["iota"]], ", |jota| <= ", sci[ad["jota"]],
  ";  |theta_p6| <= ", sci[ad["theta"]]];
achk["E2: for every t >= t0 and |lambda + 27/256| <= " <> ToString[Cl] <> ", the A3 arm of the fibre point lies in D (|al2| <= 1/1000, |al3| <= 1/1000, |bf - 27/256| <= 1/20): the Moebius chart (d5) exists uniquely (c1a3-d D2) with lam = lamEx, and every multiple root of the arm is the top double root (c1a3-b B1)",
  ad["inD"]];
achk["E2: |iota|, |jota| <= 1/10 there, so theta_p6 = log(-w3/lC) - 4 log b1 + 3 log(1 + iota) - 2 log(1 - jota) holds with principal logarithms; |theta_p6| <= " <> sci[ad["theta"]] <> " < 10^-6",
  ad["iota"] <= 1/10 && ad["jota"] <= 1/10 && ad["theta"] < 10^-6];

asec["E3  controls"];
Module[{Cbad = 27/256, r, fvb},
  r = Quiet[fibreRadii[27/256 - 1/10^6]]; fvb = Quiet[fibreVerify[r[[1]], r[[2]], 27/256 - 1/10^6]];
  actrl["E3: the lambda-disc of radius 27/256 - 10^-6 (reaching |lambda| = 10^-6) is NOT certified (the arm leaves D: bf can be ~10^-6)",
   ! TrueQ[armData[r[[1]], r[[2]], 27/256 - 1/10^6, fvb["fm"]]["inD"]]]];
Module[{radW = ReplacePart[radF, 3 -> {radF[[3, 1]]/4, radF[[3, 2]]}], fvb},
  fvb = fibreVerify[radW, numaxF, Cl];
  actrl["E3: the B3 radius divided by 4: the base self-map inequality FAILS", ! TrueQ[fvb["ok"]["base self-map: |R_j| <= K_j s^n_j for all s <= s0"]]]];

aSummaryExit[];
