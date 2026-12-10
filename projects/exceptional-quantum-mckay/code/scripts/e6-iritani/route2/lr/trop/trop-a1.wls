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
(* trop-a1.wls -- agent trop, step A1: the exact large-radius variables and the Levi (A2 x A2 x A1 x node 3) form of the orbit sums.
   A1.1  Y_i(X') = E_i S_i(Q, z) numerically at a random (X, X') (an identity of the bookkeeping), with a control.
   A1.2  The Levi form: every S_i is a polynomial in the elementary symmetric functions of the arm eigenvalues (e, f, g) and Z^{+-1}
         (the W_L-orbits of weights give monomial symmetric functions); checked for completeness of the orbits and numerically.
   A1.3  The grade-0 parts (alpha_3-grade m_3 = 0) and the grade-1 part of S_3, exactly.
   A1.4  The 27 sheets e^{<omega, X'>} and the 72 root monomials e^{<beta, X'>} in Levi variables.
   Output: data/trop-levi.m. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/trop/trop-lib.wl"];
Print["trop-a1.wls   ", DateString[]];
SeedRandom[20260929];

section["A1.1  Y_i(X') = E_i S_i(Q, z) at a random point"];
Module[{x = RandomComplex[{-2 - 2 I, 2 + 2 I}, 6, WorkingPrecision -> 40], xp, Q, z, lhs, rhs, err, errC},
  xp = x + RandomComplex[{-1 - I, 1 + I}, 6, WorkingPrecision -> 40];
  Q = Exp[-x]; z = Exp[fw . (xp - x)];
  lhs = Yof[xp]; rhs = Table[Eof[x][[i]] (SofQz[i] /. Thread[QQ -> Q] /. Thread[ZZ -> z]), {i, 6}];
  err = Max[Abs[lhs/rhs - 1]];
  errC = Max[Abs[Yof[xp + {0, 0, 1/10, 0, 0, 0}]/rhs - 1]];
  chk["Y_i(X') = E_i S_i(Q, z) for i = 1..6 (relative " <> sfE[err] <> ")", err < 10^-30];
  ctrl["with X' shifted by 1/10 in x'_3 the identity fails (" <> sfE[errC] <> ")", errC > 10^-3]];

section["A1.2  the Levi form of S_1..S_6"];
lf = Table[leviForm[i], {i, 6}];
Do[Print["  S_", i, ": ", Length[orbs[[i]]], " weights in ", lf[[i]]["nOrbitsL"], " W_L-orbits;  incomplete / non-symmetric groups: ", Length[lf[[i]]["bad"]]], {i, 6}];
chk["every W_L-orbit group is complete and symmetric (the Levi form exists as written)", AllTrue[lf, #["bad"] === {} &]];
chk["the W_L-orbit sizes add up to the orbit sizes 27, 216, 720, 216, 27, 72", Table[Total[lf[[i]]["orbitSizes"]], {i, 6}] == Length /@ orbs];
(* numerical check of the Levi form against S_i(Q, z) *)
Module[{Qn = RandomReal[{1/10, 1/2}, 6, WorkingPrecision -> 40] Exp[I RandomReal[{0, 2 Pi}, 6, WorkingPrecision -> 40]],
    ln = RandomComplex[{1/2 - I/2, 2 + I/2}, 6, WorkingPrecision -> 40], zN, e3, f3, g2, s, errs, errC},
  (* ln = {e1, e2, f1, f2, g1, Z} *)
  zN = zOfLevi[ln] /. Thread[QQ -> Qn];
  e3 = Qn[[1]]^2 Qn[[2]] ln[[6]]/(ln[[1]] ln[[2]]); f3 = Qn[[5]]^2 Qn[[4]] ln[[6]]/(ln[[3]] ln[[4]]); g2 = Qn[[6]] ln[[6]]/ln[[5]];
  s = {s1e -> ln[[1]] + ln[[2]] + e3, s2e -> ln[[1]] ln[[2]] + ln[[1]] e3 + ln[[2]] e3, s1f -> ln[[3]] + ln[[4]] + f3,
     s2f -> ln[[3]] ln[[4]] + ln[[3]] f3 + ln[[4]] f3, s1g -> ln[[5]] + g2, Zv -> ln[[6]], gradeTag -> 1};
  errs = Table[Abs[(lf[[i]]["form"] /. Thread[QQ -> Qn] /. s)/(SofQz[i] /. Thread[QQ -> Qn] /. Thread[ZZ -> zN]) - 1], {i, 6}];
  errC = Abs[(lf[[3]]["form"] /. Thread[QQ -> Qn] /. (s /. (s1g -> v_) :> (s1g -> v + 1/100)))/(SofQz[3] /. Thread[QQ -> Qn] /. Thread[ZZ -> zN]) - 1];
  chk["the Levi form equals S_i(Q, z) at a random point (max relative " <> sfE[Max[errs]] <> ")", Max[errs] < 10^-30];
  ctrl["with s1g shifted by 1/100 the Levi form of S_3 differs (" <> sfE[errC] <> ")", errC > 10^-6]];

section["A1.3  the grade-0 and grade-1 parts"];
gradePart[i_, g_] := Coefficient[lf[[i]]["form"], gradeTag, g];
Do[Print["  S_", i, " grade 0 = ", InputForm[Factor[gradePart[i, 0]]]], {i, 6}];
chk["grade-0 parts: S_1 -> s1e, S_2 -> s2e/Q1, S_3 -> Z, S_4 -> s2f/Q5, S_5 -> s1f, S_6 -> s1g",
  Simplify[{gradePart[1, 0] - s1e, gradePart[2, 0] - s2e/Qv[1], gradePart[3, 0] - Zv, gradePart[4, 0] - s2f/Qv[5], gradePart[5, 0] - s1f, gradePart[6, 0] - s1g}] === {0, 0, 0, 0, 0, 0}];
g31 = gradePart[3, 1];
Print["  S_3 grade 1 = ", InputForm[Factor[g31]]];
chk["S_3 grade 1 = Q3 s2e s2f s1g/(Q1 Q5 Z) exactly (so kappa_1 kappa_2 = e^{<omega_3,X'>} e^{<omega_3 - alpha_3, X'>} summed over W_L)", Simplify[g31 - Qv[3] s2e s2f s1g/(Qv[1] Qv[5] Zv)] === 0];
Do[Print["  S_", i, " grade 1 = ", InputForm[Factor[gradePart[i, 1]]]], {i, {1, 2, 4, 5, 6}}];
maxGrade = Table[Exponent[lf[[i]]["form"], gradeTag], {i, 6}];
Print["  maximal alpha_3-grades: ", maxGrade];
(* the Z-exponents present in each grade *)
Do[Print["  S_", i, ": Z-exponents by grade: ", Table[{g, Union[Exponent[#, Zv] & /@ List @@ Expand[gradePart[i, g] Zv^20] - 20]}, {g, 0, maxGrade[[i]]}]], {i, 6}];

section["A1.4  the 27 sheets and the root monomials in Levi variables"];
(* a monomial Q^qe z^lam in Levi variables *)
leviMono[qe_, lam_] := Module[{mnE, mnF, mnG, abc, abc2, pr},
   mnE = Min[lam[[1]] + lam[[2]], lam[[2]], 0]; abc = {lam[[1]] + lam[[2]], lam[[2]], 0} - mnE;
   mnF = Min[lam[[5]] + lam[[4]], lam[[4]], 0]; abc2 = {lam[[5]] + lam[[4]], lam[[4]], 0} - mnF;
   mnG = Min[lam[[6]], 0]; pr = {lam[[6]], 0} - mnG;
   (Times @@ (QQ^qe)) Qv[1]^(-lam[[2]]) Qv[5]^(-lam[[4]]) (Qv[1]^2 Qv[2])^mnE (Qv[5]^2 Qv[4])^mnF Qv[6]^mnG
     Zv^(lam[[3]] + mnE + mnF + mnG) (Times @@ ({ev[1], ev[2], ev[3]}^abc)) (Times @@ ({fv[1], fv[2], fv[3]}^abc2)) (Times @@ ({gv[1], gv[2]}^pr))];
sheets27 = Table[<|"omega" -> c, "grade" -> (fw[[1]] - c)[[3]], "dynkin" -> Cart . c, "mono" -> leviMono[fw[[1]] - c, Cart . c]|>, {c, G27}];
Do[Print["  grade ", g, " (", Count[sheets27, s_ /; s["grade"] == g], " sheets): mu/E_1 = ", InputForm[Select[sheets27, #["grade"] == g &][[All, "mono"]]]], {g, 0, 4}];
chk["the 27 split by alpha_3-grade as 3 + 6 + 9 + 6 + 3", (Count[sheets27, s_ /; s["grade"] == #] & /@ Range[0, 4]) == {3, 6, 9, 6, 3}];
redL[ex_] := Simplify[ex /. {ev[3] -> Qv[1]^2 Qv[2] Zv/(ev[1] ev[2]), fv[3] -> Qv[5]^2 Qv[4] Zv/(fv[1] fv[2]), gv[2] -> Qv[6] Zv/gv[1]}];
chk["grade-0 sheets: mu/E_1 = e1, e2, e3 exactly (the arm-12 eigenvalues)",
  Sort[redL /@ Select[sheets27, #["grade"] == 0 &][[All, "mono"]]] === Sort[redL /@ {ev[1], ev[2], ev[3]}]];
Module[{g4 = redL /@ Select[sheets27, #["grade"] == 4 &][[All, "mono"]], ratios},
  ratios = Union[Simplify[g4 {fv[1], fv[2], redL[fv[3]]}[[#]] & /@ Permutations[{1, 2, 3}]]];
  Print["  grade-4 sheets mu/E_1 = ", InputForm[g4]];
  chk["grade-4 sheets: mu/E_1 = C/f1, C/f2, C/f3 with one constant C = Q1^2 Q2 Q3^2 ... (the arm-45 eigenvalues, inverted)",
   AnyTrue[Permutations[g4], Length[Union[Simplify[# {fv[1], fv[2], redL[fv[3]]}]]] == 1 && FreeQ[Simplify[First[#] fv[1]], ev | fv | gv | Zv] &]]];
rootMono = Table[<|"beta" -> c, "mono" -> leviMono[-c, Cart . c]|>, {c, roots72}];
rmOf[b_] := redL[Select[rootMono, #["beta"] == b &][[1, "mono"]]];
Do[Print["  e^{<", b, ", X'>} = ", InputForm[rmOf[b]]], {b, Join[IdentityMatrix[6], {theta}]}];
chk["the arm simple roots are eigenvalue ratios: alpha_1 -> e1/e2, alpha_2 -> e2/e3, alpha_5 -> f1/f2, alpha_4 -> f2/f3, alpha_6 -> g1/g2",
  Simplify[rmOf /@ IdentityMatrix[6][[{1, 2, 5, 4, 6}]] - redL /@ {ev[1]/ev[2], ev[2]/ev[3], fv[1]/fv[2], fv[2]/fv[3], gv[1]/gv[2]}] === {0, 0, 0, 0, 0}];
chk["alpha_3 -> Z^2 Q1 Q5/(Q3 e1 e2 f1 f2 g1) = kappa_1/kappa_2 (kappa_1 = Z, kappa_2 = Q3 z2 z4 z6/Z)",
  Simplify[rmOf[UnitVector[6, 3]] - Zv^2 Qv[1] Qv[5]/(Qv[3] ev[1] ev[2] fv[1] fv[2] gv[1])] === 0];
ctrl["alpha_2 is not e1/e2", Simplify[rmOf[UnitVector[6, 2]] - redL[ev[1]/ev[2]]] =!= 0];
Global`pkgPut[<|"note" -> "agent trop: exact Levi forms of the orbit sums (s1e, s2e, s1f, s2f, s1g, Zv; gradeTag^g marks the alpha_3-grade), the 27 sheets and the 72 root monomials in Levi variables (ev, fv, gv, Zv, Qv).",
   "leviForm" -> Table[lf[[i]]["form"], {i, 6}], "sheets27" -> sheets27, "rootMono" -> rootMono|>, trDir <> "/data/trop-levi.m"];
Print["  wrote data/trop-levi.m"];
summaryExit[];
