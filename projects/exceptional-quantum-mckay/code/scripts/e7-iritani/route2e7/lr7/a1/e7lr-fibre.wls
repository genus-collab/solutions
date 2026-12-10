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
(* e7lr-fibre.wls -- agent a1, stage A part 1 (b), (c): the fibre and the integrand for E7.
   F0  the family: the character family of track7 / R-E7-proof (u_i(X') = u_i(X), i != 3; Lambda = u_3(X) - u_3(X')) equals the orbit-sum family
       (Y_i(X') = Y_i(X), i != 3; Lambda = Y_3(X) - Y_3(X')).  Hand proof by heights (stated in REPORT.txt); here: the height data (exact) and a
       numerical confirmation at track7's eight critical points at t = 10, 15, 20.
   F1  the arm polynomials: prod (mu - x_i) over each arm = the stated cubic, quartic, quadratic in the normalised symmetric functions (exact).
   F2  the W_L action: the arm variables are e^{<eps, X'>}/e^{<omega_end, X>} for the weights eps of the W_L-orbit of the end weight, and the
       simple reflections of the arms permute them (exact, on weights).
   F3  the simple roots as monomials in the arm variables (exact).
   F4  the split form of <gamma, dX'> along the fibre: coefficients gamma_3/12, <gamma,(2a1+a2)/3>, <gamma,(a1+2a2)/3>, <gamma,(3a6+2a5+a4)/4>,
       <gamma,(a6+2a5+a4)/2>, <gamma,(a6+2a5+3a4)/4>, <gamma,a7>/2, checked for all 126 roots (exact).  Controls throughout. *)
Global`pkgGet[(Global`pkgVSP <> "/e7lr/a1/e7lr-lib.wl")];
Print["e7lr-fibre.wls  ", DateString[]];
g7 = grp["E7"]; Cart = g7["Cart"]; fw = g7["fw"];
lev = Global`pkgGet[a1Dir <> "/data/e7-levi.m"];
pr[a_, b_] := a . Cart . b;
al[k_] := UnitVector[7, k];

(* ---------- F0 ---------- *)
section["F0  the character family = the orbit-sum family"];
hts = Total /@ fw;
Print["  heights <omega_i, rho^vee> (sum of root coordinates): ", hts];
chk["all entries of Cart^-1 are positive, and ht(omega_3) = 48 exceeds ht(omega_i), i != 3 (max 75/2): a dominant weight of height < 48 has no omega_3 component",
  AllTrue[Flatten[fw], # > 0 &] && hts[[3]] == 48 && Max[Delete[hts, 3]] == 75/2];
ctrl["the same statement fails for omega_2 in place of omega_3 (ht(omega_4) = 75/2 > ht(omega_2) = 33)", ! (Max[Delete[hts, 2]] < hts[[2]])];
(* numerical confirmation at track7's critical points *)
st = Global`pkgGet[projDir <> "/work/route2e7/track7/state-A.m"];
Yof[x_] := Table[Total[Exp[(# . x) & /@ g7["orbits"][[i]]]], {i, 7}];
(* run 1 (logs/e7lr-fibre-run1.log): the deviations are inexact zeros (0 with finite accuracy), for which "< 10^-25" is not True; they are now
   measured as 10^-Accuracy when zero (the convention res[] of track7-run.wls), so the check tests the accuracy actually carried *)
res0[d_] := If[d == 0, 10^-Accuracy[d], Abs[d]];
(* run 2 (logs/e7lr-fibre-run2.log): |Y_i(X') - Y_i(X)|/|Y_i(X)| reached 1e17 .. 1e71 at the critical points far above an arm's top corner
   (labels 1', 2', 2''): there the arm roots are huge and cancel in the orbit sums (at level 122 and t = 10, |g1| ~ e^{75} ~ 1e32 while
   g1 + g2 = g ~ 1), so 40-digit points cannot resolve Y_i(X') - Y_i(X) relative to |Y_i(X)|.  The deviation is now measured relative to the
   scale sum over omega of |e^{<omega, X'>}| of the terms (the most a 40-digit point can test; track7 scales its Newton residuals the same way);
   the condition number scale/|Y_i(X)| is printed.  The Lambda-equation (second column) is unchanged. *)
fam = Table[Module[{smp = SelectFirst[st["samples"], #[[1]] == tt &], x, Yx, devs, rel3},
     x = xOf[g7, tt, 40]; Yx = Yof[x];
     devs = Table[Module[{xp = SetPrecision[smp[[3, a]], 40], Yp, scl}, Yp = Yof[xp];
        scl = Table[Total[Abs[Exp[(# . xp) & /@ g7["orbits"][[i]]]]], {i, 7}];
        {Max[res0 /@ ((Yp - Yx)[[{1, 2, 4, 5, 6, 7}]]/scl[[{1, 2, 4, 5, 6, 7}]])], res0[(Yx[[3]] - Yp[[3]])/smp[[2, a]] - 1],
         Max[scl[[{1, 2, 4, 5, 6, 7}]]/Abs[Yx[[{1, 2, 4, 5, 6, 7}]]]]}], {a, 8}];
     {tt, devs}], {tt, {10, 15, 20}}];
Do[Print["  t = ", f[[1]], ": per critical point, |Y_i(X') - Y_i(X)|/scale_i (i != 3): ", sfE /@ f[[2, All, 1]], ";  |(Y_3(X) - Y_3(X'))/u - 1|: ",
   sfE /@ f[[2, All, 2]], ";  condition max scale_i/|Y_i(X)|: ", sfE /@ f[[2, All, 3]]], {f, fam}];
chk["at track7's 24 critical points (t = 10, 15, 20): Y_i(X') = Y_i(X) (i != 3) to 1e-30 of the scale of the terms, and Y_3(X) - Y_3(X') = u_a to relative 1e-30",
  AllTrue[Flatten[fam[[All, 2, All, 1 ;; 2]]], # < 10^-30 &]];
Module[{smp = SelectFirst[st["samples"], #[[1]] == 10 &], x, xp},
  x = xOf[g7, 10, 40]; xp = SetPrecision[smp[[3, 1]], 40];
  ctrl["the critical point of label 2 does not satisfy Y_3(X) - Y_3(X') = u of label 4", Abs[(Yof[x][[3]] - Yof[xp][[3]])/smp[[2, 2]] - 1] > 10^-3]];

(* ---------- F1 ---------- *)
section["F1  the arm polynomials"];
{e1, e2, e3} = Array[ev, 3]; {f1, f2, f3, f4} = Array[fv, 4]; {g1, g2} = Array[gv, 2];
symOf = {aS[1] -> e1 + e2 + e3, aS[2] -> (e1 e2 + e1 e3 + e2 e3)/Qv[1], bS[1] -> f1 + f2 + f3 + f4,
   bS[2] -> SymmetricPolynomial[2, {f1, f2, f3, f4}]/Qv[6], bS[3] -> SymmetricPolynomial[3, {f1, f2, f3, f4}]/(Qv[6]^2 Qv[5]), gS -> g1 + g2};
prodRel = {W3 -> e1 e2 e3/(Qv[1]^2 Qv[2])};
armPolE = mu^3 - aS[1] mu^2 + Qv[1] aS[2] mu - Qv[1]^2 Qv[2] W3;
armPolF = mu^4 - bS[1] mu^3 + Qv[6] bS[2] mu^2 - Qv[6]^2 Qv[5] bS[3] mu + Qv[6]^3 Qv[5]^2 Qv[4] W3;
armPolG = mu^2 - gS mu + Qv[7] W3;
chk["arm {2,1}: (mu - e1)(mu - e2)(mu - e3) = mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3 (with e1 e2 e3 = Q1^2 Q2 w3)",
  Expand[(armPolE /. symOf /. prodRel) - (mu - e1) (mu - e2) (mu - e3)] === 0];
chk["arm {4,5,6}: (mu - f1)...(mu - f4) = mu^4 - b1 mu^3 + Q6 b2 mu^2 - Q6^2 Q5 b3 mu + Q6^3 Q5^2 Q4 w3 (with f1 f2 f3 f4 = Q6^3 Q5^2 Q4 w3)",
  Expand[(armPolF /. symOf /. {W3 -> f1 f2 f3 f4/(Qv[6]^3 Qv[5]^2 Qv[4])}) - (mu - f1) (mu - f2) (mu - f3) (mu - f4)] === 0];
chk["arm {7}: (mu - g1)(mu - g2) = mu^2 - g mu + Q7 w3 (with g1 g2 = Q7 w3)", Expand[(armPolG /. symOf /. {W3 -> g1 g2/Qv[7]}) - (mu - g1) (mu - g2)] === 0];
ctrl["the quartic with Q6 b2 replaced by b2 is not the product", Expand[((armPolF /. Qv[6] bS[2] -> bS[2]) /. symOf /. {W3 -> f1 f2 f3 f4/(Qv[6]^3 Qv[5]^2 Qv[4])}) - (mu - f1) (mu - f2) (mu - f3) (mu - f4)] =!= 0];
(* consistency of the product relations with the definitions of the arm variables in terms of w *)
lw = leviOfW[g7];
Print["  arm variables in terms of w: ", InputForm[lw]];
chk["the products of the arm variables, from their definitions in w: e1 e2 e3 = Q1^2 Q2 w3, f1 f2 f3 f4 = Q6^3 Q5^2 Q4 w3, g1 g2 = Q7 w3",
  Simplify[{(e1 e2 e3 /. lw) - Qv[1]^2 Qv[2] wv[3], (f1 f2 f3 f4 /. lw) - Qv[6]^3 Qv[5]^2 Qv[4] wv[3], (g1 g2 /. lw) - Qv[7] wv[3]}] === {0, 0, 0}];
chk["the inverse map wOfLevi is consistent with the definitions (w_j -> Levi -> w_j is the identity)",
  Simplify[(lev["wOfLevi"] /. W3 -> wv[3] /. lw /. (lev["productRelations"] /. W3 -> wv[3]) /. lw) - Array[wv, 7]] === Table[0, {7}]];

(* ---------- F2 ---------- *)
section["F2  the W_L action on the arm variables"];
epsE = {fw[[1]], fw[[1]] - al[1], fw[[1]] - al[1] - al[2]};
epsF = {fw[[6]], fw[[6]] - al[6], fw[[6]] - al[6] - al[5], fw[[6]] - al[6] - al[5] - al[4]};
epsG = {fw[[7]], fw[[7]] - al[7]};
(* e^{<eps, X'>}/e^{<omega_end, X>} = Q^{omega_end - eps} w^{Cart . eps} *)
monoOf[end_, eps_] := (Times @@ (Array[Qv, 7]^(fw[[end]] - eps))) (Times @@ (Array[wv, 7]^(Cart . eps)));
chk["e_i = e^{<eps_i, X'>}/e^{<omega_1, X>} for eps = omega_1, omega_1 - a1, omega_1 - a1 - a2; f_i likewise from omega_6 (- a6 - a5 - a4), g_i from omega_7 (- a7)",
  Simplify[(monoOf[1, #] & /@ epsE) - ({e1, e2, e3} /. lw)] === {0, 0, 0} && Simplify[(monoOf[6, #] & /@ epsF) - ({f1, f2, f3, f4} /. lw)] === {0, 0, 0, 0} &&
   Simplify[(monoOf[7, #] & /@ epsG) - ({g1, g2} /. lw)] === {0, 0}];
refl[k_][v_] := v - pr[v, al[k]] al[k];
permOf[k_, eps_] := (First[Flatten[Position[eps, refl[k][#]]]] & /@ eps);
wlAct = {permOf[1, epsE], permOf[2, epsE], permOf[6, epsF], permOf[5, epsF], permOf[4, epsF], permOf[7, epsG]};
Print["  permutations of (e), (e), (f), (f), (f), (g) by s1, s2, s6, s5, s4, s7: ", wlAct];
chk["s1, s2 permute (e1,e2,e3) as (12), (23); s6, s5, s4 permute (f1..f4) as (12), (23), (34); s7 swaps (g1,g2)",
  wlAct == {{2, 1, 3}, {1, 3, 2}, {2, 1, 3, 4}, {1, 3, 2, 4}, {1, 2, 4, 3}, {2, 1}}];
chk["the reflections of one arm fix the weights of the other arms and omega_3 (so they fix the other arm variables and w3)",
  And @@ Flatten[{Table[refl[k] /@ epsF == epsF && refl[k] /@ epsG == epsG && refl[k][fw[[3]]] == fw[[3]], {k, {1, 2}}],
     Table[refl[k] /@ epsE == epsE && refl[k] /@ epsG == epsG && refl[k][fw[[3]]] == fw[[3]], {k, {4, 5, 6}}],
     {refl[7] /@ epsE == epsE, refl[7] /@ epsF == epsF, refl[7][fw[[3]]] == fw[[3]]}}]];
ctrl["s3 does not fix omega_3", refl[3][fw[[3]]] != fw[[3]]];

(* ---------- F3 ---------- *)
section["F3  the simple roots as monomials"];
rootMono[b_] := ((Times @@ (Array[Qv, 7]^(-b))) (Times @@ (lev["wOfLevi"]^(Cart . b)))) /. lev["productRelations"];
rmL = Table[Simplify[rootMono[al[k]]], {k, 7}];
Do[Print["  e^{<alpha_", k, ", X'>} = ", InputForm[rmL[[k]]]], {k, 7}];
lastR = lev["productRelations"];
target = {e1/e2, e2/e3, W3^2/(Qv[3] (e1 e2/Qv[1]) (f1 f2 f3/(Qv[6]^2 Qv[5])) g1), f3/f4, f2/f3, f1/f2, g1/g2} /. lastR;
chk["e^{<a1,X'>} = e1/e2, e^{<a2,X'>} = e2/e3, e^{<a6,X'>} = f1/f2, e^{<a5,X'>} = f2/f3, e^{<a4,X'>} = f3/f4, e^{<a7,X'>} = g1/g2, e^{<a3,X'>} = w3^2/(Q3 w2 w4 w7), w2 = e1 e2/Q1, w4 = f1 f2 f3/(Q6^2 Q5), w7 = g1",
  Simplify[rmL - target] === Table[0, {7}]];
ctrl["e^{<a5,X'>} is not f1/f2", Simplify[rmL[[5]] - (f1/f2 /. lastR)] =!= 0];

(* ---------- F4 ---------- *)
section["F4  the split form of <gamma, dX'> along the fibre"];
(* independent d-logs along the fibre: le1, le2, lf1, lf2, lf3, lg1, lw3 (e3, f4, g2 eliminated by the product relations; the Q's are constant) *)
dlogRule = {le3 -> lw3 - le1 - le2, lf4 -> lw3 - lf1 - lf2 - lf3, lg2 -> lw3 - lg1};
dl = <|ev[1] -> le1, ev[2] -> le2, ev[3] -> le3, fv[1] -> lf1, fv[2] -> lf2, fv[3] -> lf3, fv[4] -> lf4, gv[1] -> lg1, gv[2] -> lg2, W3 -> lw3|>;
(* d log of a monomial in (ev, fv, gv, W3) with Q-coefficient *)
dlogMono[m_] := Total[KeyValueMap[Function[{var, sym}, Exponent[m, var] sym], dl]];
monoFull = {e1/e2, e2/e3, W3^2/(Qv[3] (e1 e2/Qv[1]) (f1 f2 f3/(Qv[6]^2 Qv[5])) g1), f3/f4, f2/f3, f1/f2, g1/g2};
dAlpha = Expand[(dlogMono /@ monoFull) /. dlogRule];
splitCoef[gam_] := {gam[[3]]/12, pr[gam, (2 al[1] + al[2])/3], pr[gam, (al[1] + 2 al[2])/3], pr[gam, (3 al[6] + 2 al[5] + al[4])/4],
   pr[gam, (al[6] + 2 al[5] + al[4])/2], pr[gam, (al[6] + 2 al[5] + 3 al[4])/4], pr[gam, al[7]]/2};
basisForms = Expand[{lw3, le1 - le2, le2 - le3, lf1 - lf2, lf2 - lf3, lf3 - lf4, lg1 - lg2} /. dlogRule];
roots126 = Join[g7["posRoots"], -g7["posRoots"]];
splitOK = Table[Expand[(gam . dAlpha) - splitCoef[gam] . basisForms] === 0, {gam, roots126}];
chk["for all 126 roots gamma: <gamma, dX'> = (gamma_3/12) dlog w3 + a12 dlog(e1/e2) + b12 dlog(e2/e3) + a456 dlog(f1/f2) + b456 dlog(f2/f3) + c456 dlog(f3/f4) + c7 dlog(g1/g2)",
  AllTrue[splitOK, TrueQ]];
Print["  coefficients for alpha_3: ", splitCoef[al[3]], ";  for the highest root theta: ", splitCoef[g7["fw"][[1]]]];
chk["for gamma = alpha_3 the coefficients are (1/12, -1/3, -2/3, -1/4, -1/2, -3/4, -1/2), and 1/12 = 1/(omega_3, omega_3)",
  splitCoef[al[3]] == {1/12, -1/3, -2/3, -1/4, -1/2, -3/4, -1/2} && fw[[3, 3]] == 12];
ctrl["with gamma_3/6 (the E6 coefficient) in place of gamma_3/12 the split form fails for alpha_3",
  Expand[(al[3] . dAlpha) - (ReplacePart[splitCoef[al[3]], 1 -> 1/6]) . basisForms] =!= 0];
chk["the seven forms dlog w3, dlog(e1/e2), ..., dlog(g1/g2) are linearly independent along the fibre (rank 7)",
  MatrixRank[Table[Coefficient[bf, v], {bf, basisForms}, {v, {le1, le2, lf1, lf2, lf3, lg1, lw3}}]] == 7];
summaryExit[];
