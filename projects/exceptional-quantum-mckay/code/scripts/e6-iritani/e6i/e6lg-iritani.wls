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
Global`pkgDepth = 1;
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
(* e6lg-iritani.wls : Part K, step K2 -- the Iritani identity B Gamma_X ch_X = A^{-1} Gamma_Z ch_Z M_K for [C^2/2T] (type E6), main_D.tex eq:MtoU.
   Inputs: data/e6lg-rays.m + data/e6lg-op.m (Part B: the seven rays 0..6 and the insertions iota_B), data/e6lg-frame.m (K0), data/e6lg-clusters.m (K1),
   data/e6lg-fix.m (A0), the group data; optionally the large-radius fit data/e6lg-lrfit<tag>.m (Part A3) and continuation files data/e6lg-lr-k<k><tag>.m.
   B is taken in the ORBIFOLD flat coordinates tau (the sector basis 1_c: the E chapters' tau, J^X = z 1_0 + sum_c tau_c 1_c + O(1/z)):
     B_{k,0} = Pi_k(0)/z,  B_{k,c} = d_{tau_c} Pi_k(0)  (the closed forms of Part B, before the conversion to the Cartan coordinates x stored in e6lg-rays.m).
   S1  B in tau-columns from the closed form; cross-checked against e6lg-rays.m (closed and numerical, x-columns) through tau = M x.
   S2  T_OP = B Gamma_X ch_X and the PREDICTION A^{-1}_pred = T_OP M_K^{-1} (Gamma_Z ch_Z)^{-1} for the two labellings of the clusters (A, B of
       e6lg-clusters.wls) and their duals (rho -> the dual of rho): the large-radius asymptotics Pi_k ~ sum_c (A^{-1})_{kc} J^Z_c with
       J_p = z e^{(h/2) <lambda_p, X>}, J_{1_C} = z e^{(h/2) <lambda_C, X>}, J_{omega_C} = -<alpha_3, X> e^{(h/2) <lambda_C, X>}, X = xi + t d, <alpha_k, xi> = -2 pi i n_k/24.
       Check: the predicted Pi_k depends on (nu, z) only through h (degree homogeneity).
   S3  early comparison with the continuation samples at t <= 3/2 (instanton corrections e^{-t} not controlled: informative only).
   S4  (if the fit exists) A^{-1}_fit converted to the J-basis, entrywise against A^{-1}_pred; U_K = (Gamma_Z ch_Z)^{-1} A B Gamma_X ch_X at the fit's h against M_K.
   Arguments: [fit tag, e.g. _h1] [list of continuation tags for S3, default {"k0_z3", "k2_z1", "k3_z2"}].  PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Global`pkgSP <> "/e6i";   (* package: the run folder e6i/ of the original runs (inputs under data/e6i/data) *)
dataDir = spDir <> "/data"; E6DIR = If[FileExistsQ[dataDir <> "/e6-group-data.m"], dataDir, Global`pkgData <> "/e6"];
args = Rest[$ScriptCommandLine];
fitTag = If[Length[args] >= 1, StringTrim[args[[1]]], ""];
lrTags = If[Length[args] >= 2 && StringTrim[args[[2]]] =!= "", ToExpression[args[[2]]], {"k0_z3", "k2_z1", "k3_z2"}];
Print["e6lg-iritani.wls   ", DateString[], "   fit tag \"", fitTag, "\";  continuation files for S3: ", lrTags];
gd = Global`pkgGet[E6DIR <> "/e6-group-data.m"];
{Cart, marks, M, irrNames, classNames} = {"Cart", "marks", "Mmat", "irrNames", "classNames"} /. gd;
op = Global`pkgGet[dataDir <> "/e6lg-op.m"]; iotaB = "iotaB" /. op;
rays = Global`pkgGet[dataDir <> "/e6lg-rays.m"]; {chosen, nuR, zR, BclR, BnumR} = {"chosen", "nu", "z", "Bclosed", "Bnum"} /. rays;
fr = Global`pkgGet[dataDir <> "/e6lg-frame.m"]; {GammaX, chX, GammaZ, chZ} = {"GammaX", "chX", "GammaZ", "chZ"} /. fr;
cl = Global`pkgGet[dataDir <> "/e6lg-clusters.m"]; {MKA, MKB} = {"MK", "MKB"} /. cl;
fx = Global`pkgGet[dataDir <> "/e6lg-fix.m"]; {pts, lamP, lamC} = {"pts", "lamP", "lamC"} /. fx; ptNames = pts[[All, 1]];
wN = Exp[2 Pi I/24]; toC[e_] := Expand[e /. w -> wN];
prec = 50;
dualPerm = {1, 3, 2, 4, 6, 5, 7};                                                      (* rho -> rho^*: 1' <-> 1'', 2' <-> 2'' *)
convs = {{"A", MKA}, {"B", MKB}, {"A*", MKA[[All, dualPerm]]}, {"B*", MKB[[All, dualPerm]]}};
colNames = Join[ptNames, {"1_C", "omega_C"}];

(* ============================== S1  B in the orbifold flat coordinates ============================== *)
section["S1  B in the orbifold flat coordinates tau (columns 1_0, 1_[-1], 1_[4], 1_[3], 1_[3'], 1_[6], 1_[6'])"];
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0[k_, h_] := Exp[I Pi h k] Gf[-h, 0]/6;
dPi[k_, c_, h_] := h Exp[I Pi (h - 1) k] Sum[toC[t[[2]]] Exp[I Pi t[[1]] k/6] Gf[1 - h, t[[1]]/6], {t, iotaB[[c]]}]/6;
Btau[nu0_, z0_] := Module[{h = 2 nu0/z0}, N[Table[Join[{P0[k, h]/z0}, Table[dPi[k, c, h], {c, 6}]], {k, chosen}], prec]];
MN = N[toC[M], prec];                                                                  (* tau_c = sum_g M_{cg} x_g *)
BR = Btau[nuR, zR];
BxR = Table[Join[{BR[[i, 1]]}, BR[[i, 2 ;; 7]] . MN], {i, Length[chosen]}];
relErr[a_, b_] := Max[Abs[a - b]]/Max[Abs[b]];
Print["  rays ", chosen, " at (nu, z) = ", {nuR, zR}, ":  |B_tau M - B_x(closed, e6lg-rays.m)| / |B| = ", sf[relErr[BxR, BclR]], ";  against the numerical B_x of Part B: ", sf[relErr[BxR, BnumR]]];
chk["B in tau-columns reproduces the Part B closed form in x-columns through tau = M x (to 1e-30 relative)", relErr[BxR, BclR] < 10^-30];
chk["and the numerical Part B Jacobian (central differences of the ray periods) to 1e-10", relErr[BxR, BnumR] < 10^-10];
chk["the [4]-column vanishes exactly on the odd (clean) rays and not on the even ones", And @@ Table[If[OddQ[chosen[[i]]], Abs[BR[[i, 3]]] < 10^-40, Abs[BR[[i, 3]]] > 10^-6 Max[Abs[BR[[i]]]]], {i, Length[chosen]}]];
ctrl["the x-columns are NOT the tau-columns (M is not the identity): using B_x in place of B_tau changes B by O(1)", relErr[BxR, BR] > 10^-2];

(* ============================== S2  T_OP and the predicted A^{-1} ============================== *)
section["S2  T_OP = B Gamma_X ch_X and the prediction A^{-1}_pred = T_OP M_K^{-1} (Gamma_Z ch_Z)^{-1}"];
evNZ[e_, nu0_, z0_] := N[e /. {nu -> nu0, z -> z0}, prec];
evQ[e_, nu0_, z0_] := N[e /. q -> Exp[2 Pi I nu0/z0], prec];
TOP[nu0_, z0_] := Btau[nu0, z0] . evNZ[GammaX, nu0, z0] . evNZ[chX, nu0, z0];
AinvPred[mk_, nu0_, z0_] := TOP[nu0, z0] . Inverse[evQ[mk, nu0, z0]] . Inverse[evNZ[GammaZ . chZ, nu0, z0]];
hS = -1/50 - I;                                                                           (* the h of the sweep *)
aXof[t_, dd_] := -2 Pi I marks/24 + t dd;                                                 (* (<alpha_k, X>)_k along X = xi + t d, <alpha_k, d> = dd_k *)
Jvec[t_, dd_, h_, z0_] := Module[{aX = aXof[t, dd]}, Join[Table[z0 Exp[(h/2) lamP[[p]] . aX], {p, 5}], {z0 Exp[(h/2) lamC . aX], -aX[[3]] Exp[(h/2) lamC . aX]}]];
PiPred[mk_, t_, dd_, nu0_, z0_] := AinvPred[mk, nu0, z0] . N[Jvec[t, dd, 2 nu0/z0, z0], prec];
Module[{p1, p2, d1 = {1, 1, 1, 2, 3, 4}},
  p1 = PiPred[MKA, 2, d1, 1, 2/hS]; p2 = PiPred[MKA, 2, d1, 3, 6/hS];
  Print["  predicted Pi_k(t = 2) at (nu, z) = (1, 2/h) and (3, 6/h), h = ", hS, ": relative difference ", sf[relErr[p1, p2]]];
  chk["degree homogeneity: the predicted periods depend on (nu, z) only through h = 2 nu/z (to 1e-35)", relErr[p1, p2] < 10^-35];
  ctrl["the omega_C column multiplied by z (the wrong degree): the predicted periods then depend on (nu, z) separately", Module[{a1 = AinvPred[MKA, 1, 2/hS], a2 = AinvPred[MKA, 3, 6/hS]},
     a1[[All, 7]] *= 2/hS; a2[[All, 7]] *= 6/hS; relErr[a1 . N[Jvec[2, d1, hS, 2/hS], prec], a2 . N[Jvec[2, d1, hS, 6/hS], prec]] > 10^-6]]];
Do[Module[{ap = AinvPred[cv[[2]], 1, 2/hS], sc},
   sc = Max[Abs[ap]];
   Print["  convention ", cv[[1]], ": A^{-1}_pred at h = ", hS, " (nu = 1, z = 2/h), rows rays ", chosen, ", columns ", colNames, " -- |entries|/max:"];
   Do[Print["    ray ", chosen[[i]], ": ", Table[NumberForm[N[Abs[ap[[i, j]]]/sc, 3], 3], {j, 7}]], {i, Length[chosen]}];
   Print["    |det A^{-1}_pred| = ", sf[Abs[Det[ap]]], ";  zero pattern (|entry| < 1e-30 max): ", Table[Boole[Abs[ap[[i, j]]] < 10^-30 sc], {i, Length[chosen]}, {j, 7}]]], {cv, convs}];

(* ============================== S3  early comparison with the continuation samples ============================== *)
section["S3  early comparison with the continuation samples (t <= 3/2; instanton corrections e^{-<beta, d> t} uncontrolled: informative only)"];
Do[Module[{f = dataDir <> "/e6lg-lr-" <> tg <> ".m", l, k, dd, h, smp},
   If[! FileExistsQ[f], Print["  (no file ", f, ")"]; Continue[]];
   l = Global`pkgGet[f]; {k, dd, h} = {"k", "dd", "h"} /. l; smp = Select["samples" /. l, #["t"] >= 1/2 - 10^-9 &];
   Print["  ray ", k, " (", tg, "), d = ", dd, ", h = ", h, ": ratio predicted/computed at t = ", N[#["t"]] & /@ smp];
   Do[Module[{i = First[First[Position[chosen, k]]]}, Print["    convention ", cv[[1]], ": ", Table[NumberForm[N[PiPred[cv[[2]], s["t"], dd, 1, 2/h][[i]]/s["period"], 6], 6], {s, smp}]]], {cv, convs}]], {tg, lrTags}];

(* ============================== S4  the identity against the large-radius fit ============================== *)
section["S4  the identity against the large-radius fit (Part A3)"];
fitFile = dataDir <> "/e6lg-lrfit" <> fitTag <> ".m";
If[fitTag === "" || ! FileExistsQ[fitFile], Print["  no fit file (", fitFile, "): S4 skipped until the sweep and its fit are available"],
  Module[{ft = Global`pkgGet[fitFile], rows, dd, h, nu0 = 1, z0, Ep, AinvFit, lamXi, aXi, E, conv},
   {rows, dd, h} = {"rays", "dd", "h"} /. ft; z0 = 2 nu0/h; AinvFit = "Ainv" /. ft;
   chk["the fit covers the seven rays of the basis, in order", rows === chosen];
   (* conversion of the fitted monomial coefficients {e^{E_p t}, e^{E_C t}, t e^{E_C t}} to the J-basis *)
   aXi = -2 Pi I marks/24;
   conv[row_] := Module[{ep = Table[Exp[(h/2) lamP[[p]] . aXi], {p, 5}], eC = Exp[(h/2) lamC . aXi], bb, aa},
     bb = -row[[7]]/(eC dd[[3]]); aa = (row[[6]]/eC + bb aXi[[3]])/z0;
     Join[Table[row[[p]]/(z0 ep[[p]]), {p, 5}], {aa, bb}]];
   AinvFitJ = conv /@ AinvFit;
   Do[Module[{ap = AinvPred[cv[[2]], nu0, z0], err},
      err = Table[Abs[AinvFitJ[[i, j]] - ap[[i, j]]]/Max[Abs[ap[[i]]]], {i, 7}, {j, 7}];
      Print["  convention ", cv[[1]], ": max relative deviation fit vs prediction per ray ", sf /@ (Max /@ err)]], {cv, convs}];
   Module[{best = First[SortBy[convs, Max[Abs[AinvFitJ - AinvPred[#[[2]], nu0, z0]]] &]], ap, UK, UKres},
     ap = AinvPred[best[[2]], nu0, z0];
     Print["  the convention closest to the fit: ", best[[1]]];
     chk["A^{-1}_fit = A^{-1}_pred entrywise to 1e-6 of the row scale in the closest convention", Max[Table[Abs[AinvFitJ[[i, j]] - ap[[i, j]]]/Max[Abs[ap[[i]]]], {i, 7}, {j, 7}]] < 10^-6];
     UK = Inverse[evNZ[GammaZ . chZ, nu0, z0]] . Inverse[AinvFitJ] . TOP[nu0, z0];
     UKres = relErr[UK, evQ[best[[2]], nu0, z0]];
     Print["  U_K = (Gamma_Z ch_Z)^{-1} A B Gamma_X ch_X from the FIT at h = ", h, " against M_K (", best[[1]], "): relative deviation ", sf[UKres]];
     chk["U_K from the fitted A equals the McKay matrix M_K to 1e-6", UKres < 10^-6];
     ctrl["U_K against a wrong McKay matrix (the other labelling) deviates by more than 1e-3", Module[{other = If[best[[1]] === "A", MKB, MKA]}, relErr[UK, evQ[other, nu0, z0]] > 10^-3]]]]];

Global`pkgPut[{"chosen" -> chosen, "convs" -> convs[[All, 1]], "AinvPredAtSweep" -> Table[cv[[1]] -> AinvPred[cv[[2]], 1, 2/hS], {cv, convs}], "hSweep" -> hS,
   "note" -> "Part K2 prediction: A^{-1}_pred = B_tau Gamma_X ch_X M_K^{-1} (Gamma_Z ch_Z)^{-1} at nu = 1, z = 2/h, rows the rays chosen, columns (P1..P5, 1_C, omega_C) in the J-basis J_p = z e^{(h/2)<lambda_p,X>}, J_1C = z e^{(h/2)<lambda_C,X>}, J_omega = -<alpha_3,X> e^{(h/2)<lambda_C,X>}; conventions A/B = labellings of the clusters, * = dual columns"},
  dataDir <> "/e6lg-iritani.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
