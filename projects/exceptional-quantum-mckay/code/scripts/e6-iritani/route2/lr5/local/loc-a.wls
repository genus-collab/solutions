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
(* loc-a.wls -- agent local, step A: the EXACT structure behind the local bounds (symbolic; no numerics except controls).
   A1  the Levi form in normalised base variables: R_i has non-negative Q-exponents and Z-exponents k <= 0; delta-orders along d.
   A2  sigma_i := S_i(Q, z = 1) from the normalised form equals the orbit sum at z = 1 (independent computation from trop-lib's SofQz).
   A3  the exact arm decomposition:  <gamma, X'> = (gamma_3/6) log Z + (arm 12 traceless part) + (arm 45 traceless part) + (arm 6 part)
       + const, for every gamma (identity of log-monomials, using e1 e2 e3 = Q1^2 Q2 Z, f1 f2 f3 = Q5^2 Q4 Z, g1 g2 = Q6 Z).
   A4  the exact reductions of the arm polynomials to the local models (polynomial identities):
       arm 6   mu^2 - G1 mu + Q6 Z = G1^2 (T^2 - T - lamEx6),  mu = G1 T,  lamEx6 = -Q6 Z/G1^2;
       arm 12  mu^3 - A1 mu^2 + Q1 A2 mu - Q1^2 Q2 Z = A1^3 (T^3 - T^2 + a T - b),  mu = A1 T, a = Q1 A2/A1^2, b = Q1^2 Q2 Z/A1^3;
               A1-chart (E1^E2): T^3 - T^2 + a T - b = (T - TB)(v^2 (T''^2 - T'' - lamExE)),  T = v T'', v = 1 - TB, lamExE = -b TB^3/(a TB - b)^2,
                 for any root TB (the identity holds on the curve TB^3 - TB^2 + a TB - b = 0);
               A2-chart (p1):    T^3 - T^2 + a T + lam = s^3 (Tt^3 - Tt^2 + lamT),  T = s Tt + c,  c = (1 - sqrt(1 - 3a))/3, s = sqrt(1 - 3a),
                 lamT = (lam + c^3 - c^2 + a c)/s^3;
       arm 45  the same with (B1, B2, Q5, Q4).
   A5  the node-3 equation: lambda_C = Lambda/E3 = sigma_3 - Z - R_3(u, 1/Z), and the C model is its truncation.
   Controls: a perturbed Levi coefficient breaks A2; a wrong slope (gamma_3/5) breaks A3; the wrong sign of c breaks A4. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/trop/trop-lib.wl"];
Global`pkgGet[Global`pkgSP <> "/route2/lr5/local/loc-lib.wl"];
Print["loc-a.wls   ", DateString[]];

section["A1  the Levi form in normalised base variables"];
tl = termList /@ Rpart;
Do[Module[{t = tl[[i]], qneg, kpos, ord0, ordR, nT},
   nT = Length[t];
   qneg = Select[t, Min[#[[4]]] < 0 &];
   kpos = Select[t, #[[3]] > 0 &];
   ord0 = Min[#[[4]] . ddLoc & /@ t];                        (* delta-order for |Z| >= 1 *)
   ordR = Min[(#[[4]] . ddLoc + #[[3]]/2) & /@ t];          (* delta-order at |Z| = delta^{1/2} *)
   Print["  S_", i, ": grade-0 part ", grade0[[i]], ";  R_", i, " has ", nT, " terms;  Z-exponents ", Union[#[[3]] & /@ t],
    ";  min delta-order for |Z| >= 1: ", ord0, ";  at |Z| = |r| = delta^(1/2): ", ordR, ";  negative Q-exponents: ", Length[qneg], ";  positive Z-exponents: ", Length[kpos]];
   chk["A1: R_" <> ToString[i] <> " has only non-negative Q-exponents and Z-exponents k <= 0", qneg === {} && kpos === {}]], {i, 6}];
(* the terms of R_3 of order < 3/2 at |Z| = |r| (these are the ones the C model keeps or that dominate its error) *)
Print["  R_3 terms of delta-order <= 2 at |Z| = |r|: ", Select[tl[[3]], (#[[4]] . ddLoc + #[[3]]/2) <= 2 &]];
Print["  R_i (i != 3) terms of delta-order <= 2 at |Z| = |r|: ", Table[{i, Select[tl[[i]], (#[[4]] . ddLoc + #[[3]]/2) <= 2 &]}, {i, {1, 2, 4, 5, 6}}]];
(* passive equations: every term of R_i (i != 3) is of delta-order >= 3/2 at |Z| = |r|? *)
passOrd = Table[Min[(#[[4]] . ddLoc + #[[3]]/2) & /@ tl[[i]]], {i, {1, 2, 4, 5, 6}}];
Print["  passive R_i, min delta-order at |Z| = |r|: ", passOrd];
chk["A1: the passive remainders R_i (i != 3) are o(1) uniformly on |Z| >= c |r| (min delta-order at |Z| = |r| is > 0)", Min[passOrd] > 0];
(* R_3 minus the C-model term Q3/Z *)
r3rest = Expand[Rpart[[3]] - Qv[3] A2 B2 G1/Zv];
chk["A1: the grade-1 part of R_3 is exactly Q3 A2 B2 G1/Z", Expand[Select[Rpart[[3]], Exponent[#, Qv[3]] == 1 &, Infinity] - Qv[3] A2 B2 G1/Zv] === 0 ||
   Expand[Total[Select[List @@ Rpart[[3]], Exponent[#, Qv[3]] == 1 &]] - Qv[3] A2 B2 G1/Zv] === 0];
Print["  R_3 - Q3 A2 B2 G1/Z: min delta-order at |Z| = |r|: ", Min[(#[[4]] . ddLoc + #[[3]]/2) & /@ termList[r3rest]], ", for |Z| >= 1: ", Min[#[[4]] . ddLoc & /@ termList[r3rest]]];

section["A2  sigma_i = S_i(Q, z = 1): normalised form against the orbit sums"];
sigDirect = Table[Expand[SofQz[i] /. Thread[ZZ -> 1]], {i, 6}];
chk["A2: S_i at z = 1 from the normalised Levi form (u at z = 1) equals the orbit sum, i = 1..6", And @@ Table[Expand[sigmaSym[[i]] - sigDirect[[i]]] === 0, {i, 6}]];
Module[{bad = Expand[(leviN[[3]] + Qv[2] Qv[3] Zv^-2) /. Thread[baseVars -> uAtOne] /. Zv -> 1]},
  ctrl["A2: a perturbed Levi term (Q2 Q3/Z^2 added to S_3) is detected", Expand[bad - sigDirect[[3]]] =!= 0]];
Print["  sigma (normalised) = ", sigmaSym /. Qv[k_] :> Subscript[Q, k]];

section["A3  the exact arm decomposition of <gamma, X'>"];
(* root monomials in the frame (conventions sec. 3): x'_1 = log(e1/e2), x'_2 = log(e2/e3), x'_3 = log(Z^2 Q1 Q5/(Q3 e1 e2 f1 f2 g1)),
   x'_4 = log(f2/f3), x'_5 = log(f1/f2), x'_6 = log(g1/g2).  Work with the logs as formal symbols le[i], lf[i], lg[i], lZ, lQ[k], eliminating
   le[3] = 2 lQ1 + lQ2 + lZ - le1 - le2, lf[3] = 2 lQ5 + lQ4 + lZ - lf1 - lf2, lg[2] = lQ6 + lZ - lg1. *)
elim = {le[3] -> 2 lQ[1] + lQ[2] + lZ - le[1] - le[2], lf[3] -> 2 lQ[5] + lQ[4] + lZ - lf[1] - lf[2], lg[2] -> lQ[6] + lZ - lg[1]};
xp = {le[1] - le[2], le[2] - le[3], 2 lZ + lQ[1] + lQ[5] - lQ[3] - le[1] - le[2] - lf[1] - lf[2] - lg[1], lf[2] - lf[3], lf[1] - lf[2], lg[1] - lg[2]};
gam = Array[gg, 6];
lhs = Expand[gam . xp /. elim];
(* claimed: (g3/6) lZ + [a12 (le1 - le2) + b12 (le2 - le3)] + [a45 (lf1 - lf2) + b45 (lf2 - lf3)] + c6 (lg1 - lg2) + (Q-constant) *)
a12 = gg[1] - gg[3]/3; b12 = gg[2] - 2 gg[3]/3; a45 = gg[5] - gg[3]/3; b45 = gg[4] - 2 gg[3]/3; c6 = gg[6] - gg[3]/2;
rhs = Expand[(gg[3]/6) lZ + a12 (le[1] - le[2]) + b12 (le[2] - le[3]) + a45 (lf[1] - lf[2]) + b45 (lf[2] - lf[3]) + c6 (lg[1] - lg[2]) /. elim];
diffA3 = Expand[lhs - rhs];
chk["A3: <gamma,X'> - [(gamma_3/6) log Z + arm parts] depends only on the log Q's (no le, lf, lg, lZ), for all gamma", FreeQ[diffA3, le | lf | lg | lZ]];
Print["  the constant: ", diffA3];
(* the arm coefficients in Cartan form: a12 = <gamma, (2 alpha1 + alpha2)/3>, b12 = <gamma, (alpha1 + 2 alpha2)/3>, c6 = <gamma, alpha6>/2 *)
pairC[c1_, c2_] := c1 . Cart . c2;
chk["A3: a12 = <gamma,(2a1+a2)/3>, b12 = <gamma,(a1+2a2)/3>, a45 = <gamma,(2a5+a4)/3>, b45 = <gamma,(a5+2a4)/3>, c6 = <gamma,a6>/2",
  And @@ (Expand[#[[1]] - #[[2]]] === 0 & /@ {{a12, pairC[gam, (2 UnitVector[6, 1] + UnitVector[6, 2])/3]}, {b12, pairC[gam, (UnitVector[6, 1] + 2 UnitVector[6, 2])/3]},
      {a45, pairC[gam, (2 UnitVector[6, 5] + UnitVector[6, 4])/3]}, {b45, pairC[gam, (UnitVector[6, 5] + 2 UnitVector[6, 4])/3]}, {c6, pairC[gam, UnitVector[6, 6]]/2}})];
Module[{rhsW = Expand[(gg[3]/5) lZ + a12 (le[1] - le[2]) + b12 (le[2] - le[3]) + a45 (lf[1] - lf[2]) + b45 (lf[2] - lf[3]) + c6 (lg[1] - lg[2]) /. elim]},
  ctrl["A3: the slope gamma_3/5 in place of gamma_3/6 fails", ! FreeQ[Expand[lhs - rhsW], lZ]]];
(* the alpha_3 integrand in the C-model form: 2 log Z - log(e1 e2 f1 f2 g1/(Q1 Q5)) + const *)
chk["A3: <alpha_3, X'> = 2 log Z - log(e1 e2/Q1) - log(f1 f2/Q5) - log g1 + (2 lQ1 + 2 lQ5 - lQ3 ... const)",
  FreeQ[Expand[(xp[[3]] - (2 lZ - (le[1] + le[2] - lQ[1]) - (lf[1] + lf[2] - lQ[5]) - lg[1])) /. elim], le | lf | lg | lZ]];

section["A4  exact reductions of the arm polynomials to the local models"];
(* arm 6 *)
chk["A4: mu^2 - G1 mu + Q6 Z = G1^2 (T^2 - T - lamEx6) at mu = G1 T, lamEx6 = -Q6 Z/G1^2",
  Simplify[(mu^2 - G1 mu + Qv[6] Zv /. mu -> G1 T) - G1^2 (T^2 - T - (-Qv[6] Zv/G1^2))] === 0];
(* arm 12 normalisation *)
chk["A4: mu^3 - A1 mu^2 + Q1 A2 mu - Q1^2 Q2 Z = A1^3 (T^3 - T^2 + a T - b) at mu = A1 T",
  Simplify[(mu^3 - A1 mu^2 + Qv[1] A2 mu - Qv[1]^2 Qv[2] Zv /. mu -> A1 T) - A1^3 (T^3 - T^2 + (Qv[1] A2/A1^2) T - Qv[1]^2 Qv[2] Zv/A1^3)] === 0];
(* A1 chart: with b = TB^3 - TB^2 + a TB (TB a root), v = 1 - TB *)
Module[{bb = TB^3 - TB^2 + aa TB, v = 1 - TB, lamE, id},
  lamE = -bb TB^3/(aa TB - bb)^2;
  id = Together[(T^3 - T^2 + aa T - bb /. T -> v Tpp) - (v Tpp - TB) v^2 (Tpp^2 - Tpp - lamE)];
  chk["A4: A1 chart: T^3 - T^2 + aT - b = (v T'' - TB) v^2 (T''^2 - T'' - lamExE) at T = v T'', v = 1 - TB, lamExE = -b TB^3/(a TB - b)^2 (b on the curve of TB)", id === 0];
  chk["A4: A1 chart: lamExE = -b/(TB (1 - TB)^2) on the curve", Together[lamE - (-bb/(TB v^2))] === 0]];
(* A2 chart *)
Module[{c = (1 - Sqrt[1 - 3 aa])/3, s = Sqrt[1 - 3 aa], lamT, id},
  lamT = (lam + c^3 - c^2 + aa c)/s^3;
  id = Simplify[Expand[(T^3 - T^2 + aa T + lam /. T -> s Tt + c) - s^3 (Tt^3 - Tt^2 + lamT)]];
  chk["A4: A2 chart: T^3 - T^2 + a T + lam = s^3 (Tt^3 - Tt^2 + lamT) at T = s Tt + c, c = (1 - sqrt(1-3a))/3, s = sqrt(1-3a)", id === 0];
  Module[{cW = (1 + Sqrt[1 - 3 aa])/3, sW, idW}, sW = 1 - 3 cW;
   idW = Simplify[Expand[(T^3 - T^2 + aa T + lam /. T -> sW Tt + cW) - sW^3 (Tt^3 - Tt^2 + (lam + cW^3 - cW^2 + aa cW)/sW^3)]];
   ctrl["A4: the other root c = (1 + sqrt(1-3a))/3 does not give s^3 (Tt^3 - Tt^2 + .) with s = sqrt(1-3a) (s = 1 - 3c is forced; checked with s = sqrt)",
    Simplify[Expand[(T^3 - T^2 + aa T + lam /. T -> s Tt + cW) - s^3 (Tt^3 - Tt^2 + (lam + cW^3 - cW^2 + aa cW)/s^3)]] =!= 0]];
  Print["  series: c = ", Normal[Series[c, {aa, 0, 3}]], ",  c^3 - c^2 + a c = ", Normal[Series[c^3 - c^2 + aa c, {aa, 0, 4}]], ",  s^-3 = ", Normal[Series[s^-3, {aa, 0, 2}]]]];

section["A5  the node-3 equation and the C model"];
(* lambda_C = Lambda/E_3 = sigma_3 - S_3(Q, z) = sigma_3 - Z - R_3;  C model: 1 + Q3 - Z - Q3/Z *)
Delta3 = Expand[(sigmaSym[[3]] - 1 - Qv[3]) - (Rpart[[3]] - Qv[3]/Zv)];
Print["  lambda_true(Z) - lambda_model(Z) = (sigma_3 - 1 - Q3) - (R_3 - Q3/Z);  sigma_3 - 1 - Q3 has min delta-order ",
  Min[#[[4]] . ddLoc & /@ termList[sigmaSym[[3]] - 1 - Qv[3]]], " (leading ", Select[termList[sigmaSym[[3]] - 1 - Qv[3]], #[[4]] . ddLoc <= 3 &], ")"];
Module[{tD = termList[Rpart[[3]] - Qv[3]/Zv /. Thread[baseVars -> 1]]},
  Print["  R_3 - Q3/Z at u = 1: terms of delta-order <= 5/2 at |Z| = |r|: ", Select[tD, (#[[4]] . ddLoc + #[[3]]/2) <= 5/2 &]]];

(* save the normalised Levi data for the bound scripts *)
Global`pkgPut[<|"note" -> "agent local, loc-a: the Levi form in normalised base variables (A1,A2,B1,B2,G1,Zv; Qv[k]); R = S - grade0; sigma = S at z = 1",
   "leviN" -> leviN, "Rpart" -> Rpart, "sigma" -> sigmaSym, "grade0" -> grade0, "uAtOne" -> uAtOne|>, locDir <> "/data/loc-levi-normalised.m"];
summaryExit[];
