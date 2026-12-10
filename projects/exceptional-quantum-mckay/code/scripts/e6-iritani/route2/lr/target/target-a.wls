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
(* target-a.wls (agent "target", item 3a, 29 Sep 2026): the EXACT per-thimble large-radius target.
   M(q, h) := R(Q)^{-1} A^{-1}_pred(B)(q, h), Q = q = e^{i pi h}, rows = the canonical thimbles in the column order of R (labels 1, 1', 1'', 3, 2, 2', 2''),
   columns = the J-basis (P1 = E1^E2, P2 = p1, P3 = E4^E5, P4 = p5, P5 = p6, 1_C, omega_C).
   Since R depends on Q only and the column structure of A^{-1}_pred(B) (e6lg-apred2.m) is
       A^{-1}_{kp} = L_{kp}(q) G_p(h)/z,  G_p = Gamma(-a1 h/2) Gamma(-a2 h/2)/Gamma(-h);   A^{-1}_{k,omega} = W_k(q);   z A^{-1}_{k,1C} = 2 W_k H_{-1-h} + pi R_k(q),
   M has the same column structure with C_target := R^{-1} [L^T | W | R] (7 x 7: columns P1..P5, W, R).  This script computes everything symbolically
   (exact in h, z, q), checks that C_target has Laurent-polynomial entries and whether the coefficients are integers (det R = 2 Q^18 allows halves),
   reconstructs A^{-1}_pred(B) = R . M exactly, decomposes each row as beta_b(q) u + delta_b with u = the row of T[1], and checks numerically at
   h = -1/50 - i.  Controls: labelling A, and a perturbed ray row, must produce non-integral (half-integer) entries; a wrong factorisation must leave
   h-dependence.  Writes data/e6lr-target.m.  Exit 0 = all checks passed. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 1}]] <> "e" <> ToString[ex]]]];
scr = Global`pkgSP;
dir = scr <> "/route2/lr/target"; dataDir = dir <> "/data"; If[! DirectoryQ[dataDir], Global`pkgCreateDirectory[dataDir]];
bundle = scr <> "/route2/prod/vlibfix/e6-thimble-prod";
Print["target-a.wls  ", DateString[], "  ", $Version];

(* ---- inputs ---- *)
ap = Global`pkgGet[scr <> "/e6i/data/e6lg-apred2.m"];
{LPall, LWall, LRall, Acl, wts, ptNames} = {"LP", "LW", "LR", "AinvClosed", "wts", "ptNames"} /. ap;
fx = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"];
chk["the tangent weights of e6lg-apred2.m are those of e6lg-fix.m", wts === ("pts" /. fx)[[All, 3]]];
(* R exactly as in the production bundle (pt-common.wl, ptRsym); read from the file itself *)
Module[{txt = Global`pkgImport[bundle <> "/pt-common.wl", "Text"], s},
  s = StringCases[txt, RegularExpression["ptRsym = (\\{\\{[^;]*\\}\\});"] -> "$1"];
  Rsym = ToExpression[First[s]] /. Global`Q -> q];
labels = {"1", "1'", "1''", "3", "2", "2'", "2''"};
colNames = {"P1 E1^E2", "P2 p1", "P3 E4^E5", "P4 p5", "P5 p6", "W (omega_C)", "R (pi part of z 1_C)"};
Print["  R (rows rays 0..6, columns ", labels, ", Q = q): ", Rsym];
chk["R is the decomposition of the brief: Pi_0 = T[1'] + T[1''], Pi_1 = T[2'], Pi_2 = Q^2 (T[3] - T[1'']), Pi_3 = Q^2 T[2], Pi_4 = Q^4 (T[1] + T[1'']), Pi_5 = Q^4 T[2''], Pi_6 = Q^6 (T[3] - T[1])",
  Rsym === {{0, 1, 1, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 1, 0}, {0, 0, -q^2, q^2, 0, 0, 0}, {0, 0, 0, 0, q^2, 0, 0}, {q^4, 0, q^4, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 0, q^4}, {-q^6, 0, 0, q^6, 0, 0, 0}}];
chk["det R = 2 Q^18 exactly", Expand[Det[Rsym]] === 2 q^18];
Rinv = Simplify[Inverse[Rsym]];
Print["  R^{-1} = ", InputForm[Rinv]];

(* ---- section 1: C_target from the Laurent data ---- *)
section["1  C_target = R^{-1} [L^T | W | R] from the Laurent data of labelling B"];
ray7[conv_] := Table[Join[Table[(conv /. LPall)[[p, k]], {p, 5}], {(conv /. LWall)[[k]], (conv /. LRall)[[k]]}], {k, 7}];   (* rows rays, columns P1..P5, W, R *)
VB = ray7["B"]; VA = ray7["A"];
CB = Map[Expand, Rinv . VB, {2}];
Do[Print["  T[", labels[[b]], "]: ", Table[colNames[[c]] <> " -> " <> ToString[CB[[b, c]], InputForm], {c, 7}]], {b, 7}];
laurentQ[e_] := PolynomialQ[Expand[e q^40], q] && FreeQ[e, hh | zz | Gamma | HarmonicNumber];
coeffs[e_] := If[e === 0, {}, DeleteCases[Flatten[CoefficientList[Expand[e q^40], q]], 0]];
gaussIntQ[c_] := IntegerQ[Re[c]] && IntegerQ[Im[c]];
chk["every entry of C_target (labelling B) is a Laurent polynomial in q", AllTrue[Flatten[CB], laurentQ]];
chk["every coefficient of C_target (labelling B) is an integer (P, W columns) or a Gaussian integer (R column): NO half-integers although det R = 2 Q^18",
  AllTrue[Flatten[CB[[All, 1 ;; 6]]], AllTrue[coeffs[#], IntegerQ] &] && AllTrue[CB[[All, 7]], AllTrue[coeffs[#], gaussIntQ] &]];
chk["R . C_target = [L^T | W | R] exactly (labelling B)", Expand[Rsym . CB - VB] === ConstantArray[0, {7, 7}]];
CA = Map[Expand, Rinv . VA, {2}];
Print["  (control data) labelling A: ", Table["T[" <> labels[[b]] <> "]: " <> ToString[CA[[b]], InputForm], {b, 7}]];
(* RUN 1 had here a control "labelling A gives non-integral coefficients"; it was ill-posed: A is B with the columns P1<->P3, P2<->P4 permuted, and R^{-1}
   acts on the rows, so C_target(A) is C_target(B) with the same columns permuted (integral as well).  Replaced by the statement itself: *)
chk["C_target(A) is C_target(B) with the columns P1<->P3, P2<->P4 permuted (so integrality does not distinguish A from B; the distinction is WHICH thimble carries which column correction)",
  Expand[CA - CB[[All, {3, 4, 1, 2, 5, 6, 7}]]] === ConstantArray[0, {7, 7}]];
ctrl["a perturbed ray row (ray 2, column P2: q^4 + q^6 + q^8 - q^10 -> q^4 + q^6 + q^8) gives NON-integral coefficients", Module[{V = VB}, V[[3, 2]] = q^4 + q^6 + q^8;
   ! AllTrue[Flatten[Map[Expand, Rinv . V, {2}]], AllTrue[coeffs[#], IntegerQ] &]]];
ctrl["a perturbed ray row (ray 4, column P1: q^4 + q^8 -> q^4 + q^6) gives NON-integral coefficients", Module[{V = VB}, V[[5, 1]] = q^4 + q^6;
   ! AllTrue[Flatten[Map[Expand, Rinv . V, {2}]], AllTrue[coeffs[#], IntegerQ] &]]];

(* ---- section 2: the full symbolic M and its column factorisation ---- *)
section["2  M = R^{-1} A^{-1}_pred(B) symbolically (exact in hh, zz, q) and its column factors"];
AB = "B" /. Acl;
M = Map[Simplify[Expand[#]] &, Rinv . AB, {2}];
Gp = Table[Gamma[-wts[[p, 1]] hh/2] Gamma[-wts[[p, 2]] hh/2]/(zz Gamma[-hh]), {p, 5}];
Print["  column factors G_p/z: ", Table[ptNames[[p]] -> InputForm[Gp[[p]]], {p, 5}]];
Cfromm = Table[Join[Table[Simplify[M[[b, p]]/Gp[[p]]], {p, 5}], {Simplify[M[[b, 7]]], Simplify[Expand[(zz M[[b, 6]] - 2 M[[b, 7]] HarmonicNumber[-1 - hh])/Pi]]}], {b, 7}];
chk["dividing the symbolic M by the column factors leaves no h, z, Gamma or HarmonicNumber, and gives C_target exactly",
  AllTrue[Flatten[Cfromm], FreeQ[#, hh | zz | Gamma | HarmonicNumber] &] && Expand[Cfromm - CB] === ConstantArray[0, {7, 7}]];
Mrec = Table[Join[Table[CB[[b, p]] Gp[[p]], {p, 5}], {(2 CB[[b, 6]] HarmonicNumber[-1 - hh] + Pi CB[[b, 7]])/zz, CB[[b, 6]]}], {b, 7}];
chk["R . M(C_target) reproduces e6lg-apred2.m's A^{-1}_pred(B) exactly (symbolic difference 0)", Simplify[Rsym . Mrec - AB] === ConstantArray[0, {7, 7}]];
ctrl["the factorisation with the p1 and E1^E2 Gamma factors exchanged leaves h-dependence (not a Laurent polynomial)",
  ! FreeQ[Simplify[M[[3, 2]]/Gp[[1]]], Gamma]];
ctrl["the 1_C column with H_h in place of H_{-1-h} leaves h-dependence for T[1]",
  ! FreeQ[Simplify[FunctionExpand[(zz M[[1, 6]] - 2 M[[1, 7]] HarmonicNumber[hh])/Pi]], hh]];

(* ---- section 3: structure ---- *)
section["3  structure: which columns each thimble sees; the decomposition C_b = beta_b(q) u + delta_b, u = the row of T[1]"];
u = CB[[1]];
chk["the row of T[1] is u = (1, 1, 1, 1, 1 | W = -1 | R = 0)", u === {1, 1, 1, 1, 1, -1, 0}];
zeroPat = Map[If[# === 0, 0, 1] &, CB, {2}];
Print["  nonzero pattern (rows ", labels, "; columns P1..P5, W, R): ", zeroPat];
chk["every thimble sees all five isolated columns and both C columns (P1..P5 and W nonzero in every row); the R column is nonzero ONLY for T[3]",
  zeroPat[[All, 1 ;; 6]] === ConstantArray[1, {7, 6}] && zeroPat[[All, 7]] === {0, 0, 0, 1, 0, 0, 0}];
beta = -CB[[All, 6]];
delta = Map[Expand, CB - Outer[Times, beta, u], {2}];
Do[Print["  T[", labels[[b]], "]: beta = ", InputForm[Factor[beta[[b]]]], ";  delta = ", Table[If[delta[[b, c]] === 0, Nothing, colNames[[c]] -> InputForm[Factor[delta[[b, c]]]]], {c, 7}]], {b, 7}];
ownCols = <|"1" -> {}, "1'" -> {4}, "1''" -> {2}, "3" -> {7}, "2" -> {5}, "2'" -> {3, 4}, "2''" -> {1, 2}|>;
chk["delta_b is supported exactly on: T[1] none; T[1'] P4 (p5); T[1''] P2 (p1); T[3] R; T[2] P5 (p6); T[2'] P3, P4 (E4^E5, p5); T[2''] P1, P2 (E1^E2, p1)",
  And @@ Table[Flatten[Position[delta[[b]], _?(# =!= 0 &), {1}, Heads -> False]] === ownCols[labels[[b]]], {b, 7}]];
chk["the corrections are  T[1'], T[1'']: q^6 (q^2 - q^-2);  T[2], T[2'], T[2'']: q^7 (q - q^-1);  T[3]: R = 2 i q^6",
  delta[[2, 4]] === Expand[q^6 (q^2 - q^-2)] && delta[[3, 2]] === Expand[q^6 (q^2 - q^-2)] && delta[[5, 5]] === Expand[q^7 (q - q^-1)] &&
   delta[[6, 3]] === delta[[6, 4]] === Expand[q^7 (q - q^-1)] && delta[[7, 1]] === delta[[7, 2]] === Expand[q^7 (q - q^-1)] && delta[[4, 7]] === 2 I q^6];
chk["beta = (1, q^4, q^4, q^2 + q^4 + q^6, q^2 + q^6, q^4 + q^6, q^4 + q^6) for (1, 1', 1'', 3, 2, 2', 2'')",
  Expand[beta - {1, q^4, q^4, q^2 + q^4 + q^6, q^2 + q^6, q^4 + q^6, q^4 + q^6}] === ConstantArray[0, 7]];
(* in terms of the Gamma factors: the corrections times the column factor *)
Print["  the corrections times their column factor: by the reflection formula (q = e^{i pi h}) (q^2 - q^-2) Gamma(2h) = 2 pi i/Gamma(1 - 2h) and (q - q^-1) Gamma(h) = 2 pi i/Gamma(1 - h), so"];
Print["    q^6 (q^2 - q^-2) Gamma(2h) Gamma(-3h)/(z Gamma(-h)) = 2 pi i q^6 Gamma(-3h)/(z Gamma(1 - 2h) Gamma(-h)),   q^7 (q - q^-1) Gamma(h) Gamma(-2h)/(z Gamma(-h)) = 2 pi i q^7 Gamma(-2h)/(z Gamma(1 - h) Gamma(-h))"];
chk["(numerical confirmation of the two reflection identities at h = 0.3 + 0.2 i, -0.7 + 0.1 i, 1.3 - 0.4 i to 1e-40)",
  Max[Table[With[{x = N[hx, 60]}, Max[Abs[(Exp[2 I Pi x] - Exp[-2 I Pi x]) Gamma[2 x] Gamma[1 - 2 x] - 2 Pi I], Abs[(Exp[I Pi x] - Exp[-I Pi x]) Gamma[x] Gamma[1 - x] - 2 Pi I]]],
     {hx, {3/10 + I/5, -7/10 + I/10, 13/10 - 2 I/5}}]] < 10^-40];

(* ---- section 4: numerical check at h = -1/50 - i ---- *)
section["4  numerical check at h = -1/50 - i (nu = 1, z = 2/h)"];
hV = -1/50 - I; PR = 50;
num[e_] := N[e /. {hh -> hV, zz -> 2/hV, q -> Exp[I Pi hV]}, PR];
MN = num[M]; ABN = num[AB]; RN = num[Rsym];
dN = Max[Abs[MN - Inverse[RN] . ABN]]/Max[Abs[MN]];
Print["  |M(closed) - R^{-1} A^{-1}_pred(B)| / max = ", e2[dN], ";  per-row scales |M_b|max: ", Table[labels[[b]] -> e2[Max[Abs[MN[[b]]]]], {b, 7}]];
chk["the closed-form M equals R^{-1} A^{-1}_pred(B) numerically at h = -1/50 - i to 1e-40", dN < 10^-40];
ctrl["M with labelling A differs from M(B) by more than 1e-3 per row scale", Max[Table[Max[Abs[num[Rinv . ("A" /. Acl)][[b]] - MN[[b]]]]/Max[Abs[MN[[b]]]], {b, 7}]] > 10^-3];

Global`pkgPut[<|"labels" -> labels, "columns" -> colNames, "note" -> "C_target[[b, c]]: rows = canonical thimbles T_b (labels), columns P1..P5 (E1^E2, p1, E4^E5, p5, p6), W, R.  M_{b,p} = C[[b,p]] Gamma(-a1 hh/2) Gamma(-a2 hh/2)/(zz Gamma(-hh)); M_{b,omega} = C[[b,6]]; zz M_{b,1C} = 2 C[[b,6]] HarmonicNumber[-1-hh] + Pi C[[b,7]]; q = Q = e^{i pi hh}; T_b ~ sum_c M_{bc} J_c.  beta, delta: C_b = beta_b u + delta_b, u = C_1.",
   "R" -> Rsym, "Rinv" -> Rinv, "Ctarget" -> CB, "CtargetA" -> CA, "M" -> M, "colFactors" -> Gp, "wts" -> wts, "ptNames" -> ptNames, "u" -> u, "beta" -> beta, "delta" -> delta,
   "zeroPattern" -> zeroPat|>, dataDir <> "/e6lr-target.m"];
Print["  wrote ", dataDir <> "/e6lr-target.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
