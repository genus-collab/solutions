(* ---- TypeECRC scripts package, folder e6-iritani (Section 16 of main_E_backup.tex: the Iritani form of the CRC for E6).
   This block was inserted by the packer (pack-e6i.pl); the script below it is the original one with the path replacements listed in
   e6-iritani/PACKAGE.txt.  The package is located from this script's own path (the first element of $ScriptCommandLine, under
   "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth folders below scripts/e6-iritani:
     pkgIRoot = scripts/e6-iritani,  pkgRoot = scripts,  pkgProj = the folder that contains scripts/
     pkgData  = scripts/data              the shared data of the package (data/e6/e6-group-data.m)
     pkgSP    = scripts/e6-iritani/data   the inputs, in the folder layout of the original runs: every path that pointed into the scratch
                                           folder of the original runs now starts with pkgSP
     pkgCode  = scripts/e6-iritani        the code (the scripts and the libraries they load), in the same layout
     pkgOut   = scripts/out/e6-iritani    everything this script writes
   Writes (Put, PutAppend, Export, DumpSave, CreateDirectory) go through pkgPut, pkgPutAppend, ...: a target under pkgSP (or pkgData) is
   moved to the same relative path under pkgOut (pkgData: under pkgOut/scripts-data), so the shipped inputs are never overwritten; each
   redirection is printed as a line "[pkg] write -> ...".  Reads (Get, Import) go through pkgGet, pkgImport: a file that THIS run has
   written is read back from pkgOut; pkgGet loads a Wolfram library (.wl, .wls) under pkgSP from its packaged copy under pkgCode when
   there is one (the copy with the same path replacements); everything else is read where it is (Import, FileHash and the like always
   read the shipped, unmodified files).  pkgArgPath[s] reads a file argument relative to pkgSP unless it is an absolute path.  ---- *)
Global`pkgDepth = 3;
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e6-iritani";
If[! DirectoryQ[Global`pkgSP] || ! FileExistsQ[Global`pkgData <> "/e6/e6-group-data.m"],
  Print["FAIL  package data not found (", Global`pkgSP, ", ", Global`pkgData, "/e6/e6-group-data.m)"]; Exit[2]];
If[! DirectoryQ[Global`pkgOut], Quiet[CreateDirectory[Global`pkgOut, CreateIntermediateDirectories -> True]]];
Global`pkgWritten = {};
Global`pkgW[f_String] := Module[{g = StringReplace[f, "\\" -> "/"]}, Which[
    StringStartsQ[g, Global`pkgSP <> "/"], Global`pkgOut <> StringDrop[g, StringLength[Global`pkgSP]],
    StringStartsQ[g, Global`pkgData <> "/"], Global`pkgOut <> "/scripts-data" <> StringDrop[g, StringLength[Global`pkgData]],
    True, f]];
Global`pkgW[f_] := f;
Global`pkgPrep[f_String] := Module[{g = Global`pkgW[f]},
   If[g =!= f, Quiet[CreateDirectory[DirectoryName[g], CreateIntermediateDirectories -> True]]; Print["[pkg] write -> ", g]];
   Global`pkgWritten = Union[Global`pkgWritten, {g}]; g];
Global`pkgPrep[f_] := f;
Global`pkgPut[x___, f_String] := Put[x, Global`pkgPrep[f]];
Global`pkgPut[x___] := Put[x];
Global`pkgPutAppend[x___, f_String] := PutAppend[x, Global`pkgPrep[f]];
Global`pkgPutAppend[x___] := PutAppend[x];
Global`pkgExport[f_String, x___] := Export[Global`pkgPrep[f], x];
Global`pkgExport[x___] := Export[x];
Global`pkgDumpSave[f_String, x___] := DumpSave[Global`pkgPrep[f], x];
Global`pkgDumpSave[x___] := DumpSave[x];
Global`pkgCreateDirectory[f_String, ___] := With[{g = Global`pkgW[f]}, If[DirectoryQ[g], g, CreateDirectory[g, CreateIntermediateDirectories -> True]]];
Global`pkgCreateDirectory[x___] := CreateDirectory[x];
Global`pkgWrittenQ[f_String] := MemberQ[Global`pkgWritten, Global`pkgW[f]];
Global`pkgWrittenQ[_] := False;
Global`pkgCodeOf[f_String] := Module[{g = StringReplace[f, "\\" -> "/"], c},
   If[StringStartsQ[g, Global`pkgSP <> "/"] && StringEndsQ[g, {".wl", ".wls"}],
    c = Global`pkgCode <> StringDrop[g, StringLength[Global`pkgSP]]; If[FileExistsQ[c], c, f], f]];
Global`pkgGet[f_String, o___] := Get[If[Global`pkgWrittenQ[f], Global`pkgW[f], Global`pkgCodeOf[f]], o];
Global`pkgGet[x___] := Get[x];
Global`pkgImport[f_String, o___] := Import[If[Global`pkgWrittenQ[f], Global`pkgW[f], f], o];
Global`pkgImport[x___] := Import[x];
Global`pkgArgPath[s_String] := With[{u = StringTrim[s]}, If[StringStartsQ[u, "/"] || StringMatchQ[u, RegularExpression["^[A-Za-z]:[/\\\\].*"]], u, Global`pkgSP <> "/" <> u]];
Print["[pkg] e6-iritani package: script ", Global`pkgScript, "; inputs ", Global`pkgSP, "; outputs ", Global`pkgOut];
(* ---- end of the package block; the original script follows ---- *)
(* target-b.wls (agent "target", item 3b, 29 Sep 2026): NUMERICAL confirmation of the per-thimble target M = R^{-1} A^{-1}_pred(B) (target-a.wls,
   data/e6lr-target.m) on the cluster data.
   B0  the thimbles T(t) = R(Q)^{-1} Pi(t) from route2/prod/main-results/data/e6-ray-periods.m (h = -1/50 - i, t = 5/4 .. 20 step 1/4); cross-check against the
       per-label terms stored in the same file (term_{k,b} = R_kb T_b(t)); control: R with Q^2 in place of Q^4 in ray 4 gives other thimbles.
   B1  for each thimble b, the fit of fit.wls (the seven functions e^{E_p t}, e^{E_C t}, t e^{E_C t} and the instanton corrections, the same functions times
       e^{-m t}, m = 1..mMax; samples scaled by e^{-Re E_C t}) on t in [Tmin, 20]; windows [8, 20] mMax 4 (PRIMARY), [6, 20] mMax 5, [10, 20] mMax 3,
       [8, 20] mMax 3; conversion to the J-basis (toJ of fit.wls); entry-by-entry comparison with M(h) and, after dividing out the column factors,
       with C_target(q) (the Laurent values at q = e^{i pi h}), including R_b = (z M_{b,1C} - 2 W_b H_{-1-h})/pi.
       Thresholds fixed BEFORE the run: primary window, every entry of every thimble within 1e-10 of M, entry-relative; R_b for b != 3 below 1e-10 of
       |2 W_b H_{-1-h}/pi|; T[3]'s R within 1e-10 of 2 i q^6.
   B2  controls (each must miss by more than 1e-3, or raise the residual by a factor > 100): the p1/p5 columns divided by the (4,-2) Gamma factor; the 1_C
       column with H_h instead of H_{-1-h}; one leading exponent shifted by h/2; each own-column coefficient replaced by the base coefficient beta_b;
       labelling A's target.
   B3  consistency: the per-thimble fit equals R^{-1} times the per-ray fit (the least-squares problem is linear with a common design matrix): 1e-35.
   Writes data/e6lr-thimble-fit.m.  Exit 0 = all checks passed. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 1}]] <> "e" <> ToString[ex]]]];
scr = Global`pkgSP;
dir = scr <> "/route2/lr/target"; dataDir = dir <> "/data";
Print["target-b.wls  ", DateString[], "  ", $Version];
PR = 60;
tg = Global`pkgGet[dataDir <> "/e6lr-target.m"];
{labels, Rsym, Msym, CT, CTA, beta, Gp} = tg /@ {"labels", "R", "M", "Ctarget", "CtargetA", "beta", "colFactors"};
gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"]; {Cart, marks} = {"Cart", "marks"} /. gd;
fx = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"]; {lamP, lamC} = {"lamP", "lamC"} /. fx;
hV = -1/50 - I; z0 = 2/hV; dd = {1, 1, 1, 2, 3, 4}; qN = N[Exp[I Pi hV], 200];
colNames = {"P1 E1^E2", "P2 p1", "P3 E4^E5", "P4 p5", "P5 p6", "1_C", "omega_C"};
num[e_] := N[e /. {hh -> hV, zz -> z0, q -> Exp[I Pi hV]}, PR + 20];
MN = num[Msym];
Module[{ap = Global`pkgGet[scr <> "/e6i/data/e6lg-apred2.m"]}, MAN = num[tg["Rinv"] . ("A" /. ("AinvClosed" /. ap))]];
RN = N[Rsym /. q -> Exp[I Pi hV], 200]; RiN = Inverse[RN];
CTN = N[CT /. q -> Exp[I Pi hV], PR + 20];
GpN = N[Gp /. {hh -> hV, zz -> z0}, PR + 20];
Hm = N[HarmonicNumber[-1 - hV], PR + 20]; Hp = N[HarmonicNumber[hV], PR + 20];

(* ============================== B0  the thimbles ============================== *)
section["B0  T(t) = R^{-1} Pi(t) from e6-ray-periods.m"];
rp = Global`pkgGet[scr <> "/route2/prod/main-results/data/e6-ray-periods.m"]; perRay = "perRay" /. rp;
chk["the ray-period file: h = -1/50 - i, d = {1,1,1,2,3,4}, rays 0..6, 76 samples per ray on the common grid 5/4..20 step 1/4",
  ("h" /. rp) === hV && ("dd" /. rp) === dd && ("rays" /. rp) === Range[0, 6] && AllTrue[perRay, Length["samples" /. #] == 76 &] &&
   AllTrue[perRay, (#["t"] & /@ ("samples" /. #)) === Range[5, 80]/4 &]];
chk["the file's R is the R of target-a (Q = q)", (("R" /. rp) /. Global`Q -> q) === Rsym];
grid = Range[5, 80]/4;
PiT = Table[Table[("samples" /. perRay[[k + 1]])[[i]]["period"], {k, 0, 6}], {i, Length[grid]}];      (* PiT[[i]] = the 7 rays at grid[[i]] *)
Print["  precision of the samples: min ", Round[Min[Precision /@ Flatten[PiT]], 0.1], ", max ", Round[Max[Precision /@ Flatten[PiT]], 0.1]];
TT = Table[RiN . PiT[[i]], {i, Length[grid]}];                                                         (* TT[[i, b]] *)
(* the direct terms: term_{k,b} = R_kb T_b *)
dirDev = Table[Module[{devs = {}},
    Do[Module[{s = ("samples" /. perRay[[k + 1]])[[i]], tr},
       tr = s["terms"];
       Do[Module[{b = First[First[Position[labels, lb]]], v = lb /. tr},
          AppendTo[devs, Abs[v/RN[[k + 1, b]] - TT[[i, b]]]/Abs[TT[[i, b]]]]], {lb, s["labels"]}]], {k, 0, 6}];
    Max[devs]], {i, Length[grid]}];
Print["  max over (ray, label) of |term_{k,b}/R_kb - (R^{-1} Pi)_b| / |T_b| per t: largest ", e2[Max[dirDev]], " (at t = ", grid[[First[Ordering[dirDev, -1]]]], ")"];
chk["R^{-1} Pi reproduces every stored per-label term (term/R_kb) to 1e-40 relative at every t", Max[dirDev] < 10^-40];
ctrl["with R's ray-4 row taken as Q^2 (T[1] + T[1'']) instead of Q^4 (..) the recovered T[1] misses the stored term by more than 1e-3",
  Module[{Rb = RN, Tb}, Rb[[5]] = Rb[[5]]/qN^2; Tb = Inverse[Rb] . PiT[[40]];
   Abs[("1" /. ("samples" /. perRay[[5]])[[40]]["terms"])/RN[[5, 1]] - Tb[[1]]]/Abs[Tb[[1]]] > 10^-3]];
Print["  |T_b(t)| at t = 5/4, 10, 20: ", Table[labels[[b]] -> e2 /@ {Abs[TT[[1, b]]], Abs[TT[[36, b]]], Abs[TT[[76, b]]]}, {b, 7}]];

(* ============================== B1  the fits ============================== *)
Ep = (hV/2) (# . dd) & /@ lamP; EC = (hV/2) (lamC . dd); aXi = -2 Pi I marks/24;
basisFns[m_] := Join[Table[With[{e = Ep[[j]] - m}, Function[t, Exp[e t]]], {j, 5}], {With[{e = EC - m}, Function[t, Exp[e t]]], With[{e = EC - m}, Function[t, t Exp[e t]]]}];
shiftFn[j_] := With[{e = If[j <= 5, Ep[[j]], EC] + hV/2}, Function[t, Exp[e t]]];
toJ[row_] := Module[{ep = Table[Exp[(hV/2) lamP[[p]] . aXi], {p, 5}], eC = Exp[(hV/2) lamC . aXi], bb, aa},
   bb = -row[[7]]/(eC dd[[3]]); aa = (row[[6]]/eC + bb aXi[[3]])/z0; Join[Table[row[[p]]/(z0 ep[[p]]), {p, 5}], {aa, bb}]];
design[ts_, fns_] := Block[{$MinPrecision = PR, $MaxPrecision = PR}, Module[{sc = N[Exp[-Re[EC] ts], PR]}, {sc, N[Table[sc[[i]] f[ts[[i]]], {i, Length[ts]}, {f, fns}], PR]}]];
fitVec[ys_, ts_, fns_] := Block[{$MinPrecision = PR, $MaxPrecision = PR}, Module[{d = design[ts, fns], c, res, y},
    y = SetPrecision[d[[1]] ys, PR]; c = LeastSquares[d[[2]], y]; res = d[[2]] . c - y; {c, Norm[res]/Norm[y]}]];
Cof[rowJ_, H_] := Join[Table[rowJ[[p]]/GpN[[p]], {p, 5}], {rowJ[[7]], (z0 rowJ[[6]] - 2 rowJ[[7]] H)/Pi}];   (* the Laurent values (P1..P5, W, R) *)
windows = {{8, 4}, {6, 5}, {10, 3}, {8, 3}};
fits = <||>;
Do[Module[{Tmin = w[[1]], mMax = w[[2]], idx, ts, fX, rows, resid, cmpM, cmpC, rDev},
   idx = Flatten[Position[grid, _?(# >= Tmin &)]]; ts = grid[[idx]];
   fX = Join @@ Table[basisFns[m], {m, 0, mMax}];
   section["B1  window [" <> ToString[Tmin] <> ", 20], mMax " <> ToString[mMax] <> ": " <> ToString[Length[ts]] <> " samples, " <> ToString[Length[fX]] <> " functions per thimble"];
   rows = Table[fitVec[TT[[idx, b]], ts, fX], {b, 7}];
   resid = rows[[All, 2]];
   rowsJ = Table[toJ[Take[rows[[b, 1]], 7]], {b, 7}];
   cmpM = Table[Abs[rowsJ[[b, c]] - MN[[b, c]]]/Abs[MN[[b, c]]], {b, 7}, {c, 7}];
   cmpC = Table[Module[{cf = Cof[rowsJ[[b]], Hm]}, Table[If[c == 7 && CT[[b, 7]] === 0, Abs[cf[[7]]]/Abs[2 cf[[6]] Hm/Pi], Abs[cf[[c]] - CTN[[b, c]]]/Abs[CTN[[b, c]]]], {c, 7}]], {b, 7}];
   Do[Print["  T[", labels[[b]], "]: extended residual ", e2[resid[[b]]], ";  |fit - M|/|M| per column ", colNames, ": ", e2 /@ cmpM[[b]]], {b, 7}];
   Print["  in the Laurent normalisation (fit / column factor against C_target(q = e^{i pi h}); R: |R_fit - R|/|R|, or for R = 0: |R_fit|/|2 W H_{-1-h}/pi|):"];
   Do[Print["    T[", labels[[b]], "]: ", e2 /@ cmpC[[b]], ";  C_fit (P1..P5, W, R) = ", ToString[N[Cof[rowsJ[[b]], Hm], 8], InputForm]], {b, 7}];
   fits[w] = <|"resid" -> resid, "rowsJ" -> rowsJ, "cmpM" -> cmpM, "cmpC" -> cmpC, "rowsMono" -> rows[[All, 1]], "ts" -> ts, "fX" -> fX, "idx" -> idx|>;
   Print["  window summary: max entry-relative |fit - M|/|M| = ", e2[Max[cmpM]], ", max Laurent-normalised deviation ", e2[Max[cmpC]], ", largest residual ", e2[Max[resid]]]], {w, windows}];
prim = fits[{8, 4}];
chk["PRIMARY window [8, 20], mMax 4: the extended fit residual is below 1e-15 for every thimble", Max[prim["resid"]] < 10^-15];
chk["PRIMARY window: every entry of every thimble equals M = R^{-1} A^{-1}_pred(B) to 1e-10 entry-relative (P1..P5, 1_C, omega_C)", Max[prim["cmpM"]] < 10^-10];
chk["PRIMARY window: in the Laurent normalisation every entry equals C_target(q) to 1e-10; R_b = 0 (b != 3) to 1e-10 of |2 W_b H_{-1-h}/pi|; R_3 = 2 i q^6 to 1e-10", Max[prim["cmpC"]] < 10^-10];
chk["the three other windows agree with M to 1e-8 entry-relative (stability in Tmin and mMax)", Max[Table[Max[fits[w]["cmpM"]], {w, Rest[windows]}]] < 10^-8];

(* ============================== B2  controls ============================== *)
section["B2  controls on the PRIMARY window"];
Module[{rJ = prim["rowsJ"], wrongP, wrongH, own, ownDev, labA},
  (* wrong column factor: the p1 and p5 columns divided by the (4,-2) factor Gamma(-2h) Gamma(h)/(z Gamma(-h)) *)
  wrongP = Min[Table[Abs[rJ[[b, c]]/GpN[[1]] - CTN[[b, c]]]/Abs[CTN[[b, c]]], {b, 7}, {c, {2, 4}}]];
  Print["  p1/p5 columns divided by the (4,-2) factor: smallest miss ", e2[wrongP]];
  ctrl["a wrong column factor (the (4,-2) Gamma factor on the p1 and p5 columns) misses C_target by more than 1e-3 for every thimble", wrongP > 10^-3];
  wrongH = Min[Table[Module[{cf = Cof[rJ[[b]], Hp]}, If[CT[[b, 7]] === 0, Abs[cf[[7]]]/Abs[2 cf[[6]] Hm/Pi], Abs[cf[[7]] - CTN[[b, 7]]]/Abs[CTN[[b, 7]]]]], {b, 7}]];
  Print["  H_h in place of H_{-1-h}: smallest miss of R ", e2[wrongH]];
  ctrl["H_h in place of H_{-1-h} in the 1_C column gives R_b away from C_target by more than 1e-3 for every thimble", wrongH > 10^-3];
  own = {{2, 4}, {3, 2}, {5, 5}, {6, 3}, {6, 4}, {7, 1}, {7, 2}};                (* (thimble, column) of the own-column corrections *)
  ownDev = Table[Abs[rJ[[o[[1]], o[[2]]]]/GpN[[o[[2]]]] - N[beta[[o[[1]]]] /. q -> Exp[I Pi hV], PR]]/Abs[N[beta[[o[[1]]]] /. q -> Exp[I Pi hV], PR]], {o, own}];
  Print["  own-column coefficient replaced by beta_b: misses ", Table[labels[[own[[i, 1]]]] <> "/" <> colNames[[own[[i, 2]]]] -> e2[ownDev[[i]]], {i, Length[own]}]];
  ctrl["every own-column correction is seen: replacing the coefficient by the base beta_b misses by more than 1e-3", Min[ownDev] > 10^-3];
  labA = Table[Max[Table[Abs[rJ[[b, c]] - MAN[[b, c]]]/Abs[MAN[[b, c]]], {c, 7}]], {b, 7}];
  Print["  labelling A's target R^{-1} A^{-1}_pred(A): max entry-relative miss per thimble ", Table[labels[[b]] -> e2[labA[[b]]], {b, 7}]];
  ctrl["labelling A's target misses by more than 1e-3 for the four thimbles whose rows differ (1', 1'', 2', 2'')", Min[labA[[{2, 3, 6, 7}]]] > 10^-3];
  Print["  (labelling A's target coincides with B's for T[1], T[3], T[2]: max miss ", e2[Max[labA[[{1, 4, 5}]]]], ")"];
 ];
Module[{ts = prim["ts"], fX = prim["fX"], idx = prim["idx"], ratios},
  ratios = Table[Min[Table[fitVec[TT[[idx, b]], ts, ReplacePart[fX, j -> shiftFn[j]]][[2]], {j, 6}]]/prim["resid"][[b]], {b, 7}];
  Print["  one leading exponent shifted by h/2: smallest residual ratio per thimble ", Table[labels[[b]] -> e2[ratios[[b]]], {b, 7}]];
  ctrl["shifting any one leading exponent by h/2 raises the extended residual by a factor > 100 for every thimble", Min[ratios] > 100]];

(* ============================== B3  linearity ============================== *)
section["B3  the per-thimble fit is R^{-1} times the per-ray fit (common design matrix)"];
Module[{ts = prim["ts"], fX = prim["fX"], idx = prim["idx"], rayRows, dev},
  rayRows = Table[fitVec[PiT[[idx, k]], ts, fX][[1]], {k, 7}];
  dev = Max[Table[Max[Abs[(RiN . rayRows)[[b]] - prim["rowsMono"][[b]]]]/Max[Abs[prim["rowsMono"][[b]]]], {b, 7}]];
  Print["  max per-row relative difference ", e2[dev]];
  chk["per-thimble fit = R^{-1} per-ray fit to 1e-35 (a consistency check of the code, not independent evidence)", dev < 10^-35]];

Global`pkgPut[<|"note" -> "per-thimble large-radius fits of T = R^{-1} Pi (cluster data e6-ray-periods.m, h = -1/50 - i); keys: windows {Tmin, mMax} -> <|resid, rowsJ (J-basis rows, labels order), cmpM (entry-relative deviation from M), cmpC (Laurent-normalised deviation from C_target)|>",
   "labels" -> labels, "columns" -> colNames, "fits" -> Association[Table[w -> KeyTake[fits[w], {"resid", "rowsJ", "cmpM", "cmpC"}], {w, windows}]], "M" -> MN|>, dataDir <> "/e6lr-thimble-fit.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[failList =!= {}, Print["  failed: ", failList]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
