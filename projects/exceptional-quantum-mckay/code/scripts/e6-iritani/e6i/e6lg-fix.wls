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
(* e6lg-fix.wls : Part A, step A0 -- the C^x-fixed-point data of the minimal resolution Z of C^2/2T (type E6) and the large-radius monomials.
   Conventions (as in main_D.tex): C^x acts on C^2 by (t, t), with equivariant parameter nu (the E chapters' lambda); the holomorphic
   2-form has weight 2 nu. Exceptional curves E_1..E_6 in the ordering of the E6 chapter (Cart of e6-group-data.m: chain 1-2-3-4-5 with
   node 6 attached to node 3; node 3 is trivalent, C := E_3 is the unique pointwise-fixed curve; marks (1,2,3,2,1,2)).
   Weight rules: (W1) the two tangent weights at any fixed point sum to 2 nu; (W2) the tangent weights of a curve with two fixed points
   are opposite; the normal bundle of C is O(-2) with weight 2 nu, so along a curve E_i meeting C the tangent weight at E_i ∩ C is 2 nu.
   Fixed locus: C = E_3 pointwise; isolated points E_1∩E_2, p_1 (the free point of E_1), E_4∩E_5, p_5 (free point of E_5), p_6 (free point of E_6).
   Localised basis (P_1, P_2, P_3, P_4, P_5, 1_C, omega_C) := (E_1∩E_2, p_1, E_4∩E_5, p_5, p_6, 1_C, omega_C); pairings
   (P, P) = 1/(w_1 w_2), (1_C, 1_C) = 1/(2 nu^2), (1_C, omega_C) = 1/(2 nu), (omega_C, omega_C) = 0.
   psi_i := c_1^{C^x}(O(E_i)): at an isolated p, psi_i|_p = the normal weight to E_i at p if p in E_i, else 0; psi_3|_C = 2 nu - 2 omega_C,
   psi_i|_C = omega_C for the neighbours i of 3, else 0. Dual basis phi := -psi C^{-1} (int_{E_j} phi_k = delta_{jk}).
   J-monomials: with t_k = -<alpha_k, x> the Kaehler parameters, J_p ~ z exp(sum_k t_k phi_k|_p / z) = z exp((h/2) <lambda_p, x>),
   lambda_p := -sum_k (phi_k|_p/nu) alpha_k, h = 2 nu/z; on C: J_C ~ z exp((h/2) <lambda_C, x>) (1_C - (<alpha_3, x>/z) omega_C ...).
   Checks: 7 fixed-point classes; the equivariant volume sum_p 1/(w_1 w_2) + 1/(2 nu^2) = 1/(24 nu^2) = int_{[C^2/G]} 1; localisation of
   phi_k phi_l reproduces the intersection form -C^{-1} exactly (no nu left); the dual-basis property on C (the omega_C coefficient of
   phi_k|_C is delta_{k3}); controls (a perturbed weight breaks the volume and the intersection form).
   Writes data/e6lg-fix.m. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
spDir = Global`pkgSP <> "/e6i";
dataDir = spDir <> "/data"; proj = Global`pkgProj; E6DIR = proj <> "/scripts/data/e6";
Print["e6lg-fix.wls   ", DateString[]];
data = Global`pkgGet[E6DIR <> "/e6-group-data.m"];
{Cart, marks, nodeChar, irrNames} = {"Cart", "marks", "nodeChar", "irrNames"} /. data;
Cinv = Inverse[Cart];
chk["the Cartan matrix is the E6 one with node 3 trivalent (neighbours 2, 4, 6) and marks (1,2,3,2,1,2)",
  Cart === {{2, -1, 0, 0, 0, 0}, {-1, 2, -1, 0, 0, 0}, {0, -1, 2, -1, 0, -1}, {0, 0, -1, 2, -1, 0}, {0, 0, 0, -1, 2, 0}, {0, 0, -1, 0, 0, 2}} && marks === {1, 2, 3, 2, 1, 2}];
Print["  node characters E1..E6 = ", irrNames[[nodeChar]]];

(* ============================== S1  the fixed locus and the weights ============================== *)
section["S1  the fixed locus and the tangent weights"];
(* isolated fixed points: {name, curves through it, {tangent weight along the first curve, along the second}} in units of nu;
   at a free point the second "curve" is the normal direction. Derived from the rules: along E_2 the weight is 2 at E_2∩C (normal to C),
   hence -2 at E_1∩E_2 (W2) and 4 along E_1 there (W1); at p_1: -4 along E_1 (W2), 6 normal (W1); the arm E_4-E_5 likewise; E_6: 2 at
   E_6∩C, so -2 along E_6 at p_6 and 4 normal (W1). *)
pts = {{"E1∩E2", {1, 2}, {4, -2}}, {"p1", {1, 0}, {-4, 6}}, {"E4∩E5", {5, 4}, {4, -2}}, {"p5", {5, 0}, {-4, 6}}, {"p6", {6, 0}, {-2, 4}}};
chk["five isolated fixed points and one pointwise fixed curve: seven localised classes", Length[pts] + 2 == 7];
chk["(W1) at every isolated point the two weights sum to 2 nu", And @@ (Total[#[[3]]] == 2 & /@ pts)];
(* (W2) along each arm curve: the weights at its two fixed points are opposite *)
wAlong[i_] := Flatten[Table[If[MemberQ[p[[2]], i], {p[[3, Position[p[[2]], i][[1, 1]]]]}, {}], {p, pts}]];
chk["(W2) along E_1, E_5 (two isolated fixed points each) the weights are opposite: E_1: {4, -4}, E_5: {4, -4}", Sort[wAlong[1]] === {-4, 4} && Sort[wAlong[5]] === {-4, 4}];
chk["(W2) along E_2, E_4, E_6 (one isolated point and one point on C, where the weight is 2 nu) the isolated-point weight is -2 nu", wAlong[2] === {-2} && wAlong[4] === {-2} && wAlong[6] === {-2}];
w1w2 = Table[nu^2 p[[3, 1]] p[[3, 2]], {p, pts}];
vol = Total[1/w1w2] + 1/(2 nu^2);
Print["  weights (units of nu): ", Table[p[[1]] -> p[[3]], {p, pts}], ";  equivariant volume sum_p 1/(w1 w2) + 1/(2 nu^2) = ", Simplify[vol]];
chk["the equivariant volume of Z is 1/(24 nu^2) = int_{[C^2/G]} 1 = 1/(|G| nu^2)", Simplify[vol - 1/(24 nu^2)] === 0];
ctrl["with the normal weight at p_1 changed from 6 to 5 the volume is not 1/(24 nu^2)", Simplify[Total[1/w1w2] - 1/(nu^2 (-4) 6) + 1/(nu^2 (-4) 5) + 1/(2 nu^2) - 1/(24 nu^2)] =!= 0];

(* ============================== S2  the classes psi_i, phi_k, the pairing ============================== *)
section["S2  the localised classes and the pairing"];
(* psi_i at the isolated points: the normal weight to E_i if p in E_i *)
psiAt = Table[Table[Module[{pos = Position[p[[2]], i]}, If[pos === {}, 0, nu p[[3, 3 - pos[[1, 1]]]]]], {i, 6}], {p, pts}];    (* psiAt[[p, i]] *)
(* on C = E_3: psi_3 = 2 nu - 2 omega, psi_i = omega for i in {2, 4, 6}, else 0; represented as {coefficient of 1_C, coefficient of omega_C} *)
psiC = Table[Which[i == 3, {2 nu, -2}, MemberQ[{2, 4, 6}, i], {0, 1}, True, {0, 0}], {i, 6}];
phiAt = Table[-Sum[Cinv[[i, k]] psiAt[[p, i]], {i, 6}], {p, 5}, {k, 6}];                   (* phi_k|_p, k = 1..6 *)
phiC = Table[-Sum[Cinv[[i, k]] psiC[[i]], {i, 6}], {k, 6}];                                 (* {1_C part, omega_C part} of phi_k|_C *)
Print["  phi_k at the isolated points (rows p, columns k): ", Simplify[phiAt]];
Print["  phi_k on C: ", Simplify[phiC]];
chk["on C the omega_C coefficient of phi_k|_C is delta_{k3} (the dual-basis property) and the 1_C part is -2 nu (C^{-1})_{3k}",
  Simplify[phiC[[All, 2]] - UnitVector[6, 3]] === {0, 0, 0, 0, 0, 0} && Simplify[phiC[[All, 1]] + 2 nu Cinv[[3]]] === {0, 0, 0, 0, 0, 0}];
(* the equivariant integral of a class a = (a_p at the points, {a_C0 + a_C1 omega} on C): sum a_p/(w1 w2) + int_C a/(2 nu - 2 omega), omega^2 = 0 *)
intC[{a0_, a1_}] := Module[{}, (* int_C (a0 + a1 omega)/(2 nu - 2 omega) = int_C (a0 + a1 omega)(1/(2 nu))(1 + omega/nu) = a0/(2 nu^2) + a1/(2 nu) *) a0/(2 nu^2) + a1/(2 nu)];
prodC[{a0_, a1_}, {b0_, b1_}] := {a0 b0, a0 b1 + a1 b0};
locInt[ap_, aC_] := Total[ap/w1w2] + intC[aC];
form = Table[Simplify[locInt[Table[phiAt[[p, k]] phiAt[[p, l]], {p, 5}], prodC[phiC[[k]], phiC[[l]]]]], {k, 6}, {l, 6}];
Print["  localisation of int_Z phi_k phi_l: ", form];
chk["localisation reproduces the intersection form: int_Z phi_k phi_l = -(C^{-1})_{kl} exactly, with no nu left", Simplify[form + Cinv] === ConstantArray[0, {6, 6}]];
chk["and int_Z phi_k = 0 for every k (a compactly supported degree-2 class on a surface has no equivariant integral of degree -2)",
  And @@ Table[Simplify[locInt[phiAt[[All, k]], phiC[[k]]]] === 0, {k, 6}]];
ctrl["with the weight -2 at E_1∩E_2 replaced by -3 the intersection form is not reproduced",
  Module[{w2 = w1w2, pA = psiAt, phA, f}, w2[[1]] = nu^2 4 (-3); pA[[1, 2]] = -3 nu; phA = Table[-Sum[Cinv[[i, k]] pA[[p, i]], {i, 6}], {p, 5}, {k, 6}];
   f = Table[Simplify[Total[Table[phA[[p, k]] phA[[p, l]], {p, 5}]/w2] + intC[prodC[phiC[[k]], phiC[[l]]]]], {k, 6}, {l, 6}]; Simplify[f + Cinv] =!= ConstantArray[0, {6, 6}]]];
(* the pairing eta_Z in the localised basis (P_1..P_5, 1_C, omega_C) *)
etaZ = DiagonalMatrix[Join[1/w1w2, {0, 0}]]; etaZ[[6, 6]] = 1/(2 nu^2); etaZ[[6, 7]] = etaZ[[7, 6]] = 1/(2 nu); etaZ[[7, 7]] = 0;
Print["  eta_Z = ", etaZ];

(* ============================== S3  the large-radius monomials ============================== *)
section["S3  the large-radius monomials J_p"];
(* lambda_p := -sum_k (phi_k|_p / nu) alpha_k, a weight; J_p ~ z e^{(h/2) <lambda_p, x>} with x the Cartan coordinates (X = xi + x) *)
lamP = Table[Simplify[-phiAt[[p, All]]/nu], {p, 5}];                                        (* coefficients of alpha_1..alpha_6 *)
lamC = Simplify[-phiC[[All, 1]]/nu];
inFW[v_] := Cinv . v;                                                                          (* hmm: v in the root basis -> Dynkin labels are Cart.v; fundamental-weight coordinates *)
dynkin[v_] := Cart . v;
Print["  lambda_p in the root basis: ", Table[pts[[p, 1]] -> lamP[[p]], {p, 5}], ";  lambda_C = ", lamC];
Print["  their Dynkin labels <lambda, alpha_k^v>: ", Table[pts[[p, 1]] -> dynkin[lamP[[p]]], {p, 5}], ";  C: ", dynkin[lamC]];
chk["lambda_C = 2 omega_3 (twice the fundamental weight of the trivalent node), and lambda_{p_1} = 6 omega_1, lambda_{p_5} = 6 omega_5, lambda_{p_6} = 4 omega_6",
  dynkin[lamC] === {0, 0, 2, 0, 0, 0} && dynkin[lamP[[2]]] === {6, 0, 0, 0, 0, 0} && dynkin[lamP[[4]]] === {0, 0, 0, 0, 6, 0} && dynkin[lamP[[5]]] === {0, 0, 0, 0, 0, 4}];
chk["lambda_{E1∩E2} = -2 omega_1 + 4 omega_2 and lambda_{E4∩E5} = 4 omega_4 - 2 omega_5", dynkin[lamP[[1]]] === {-2, 4, 0, 0, 0, 0} && dynkin[lamP[[3]]] === {0, 0, 0, 4, -2, 0}];
Print["  the seven monomials: J_p = z e^{(h/2) <lambda_p, x>} at the five points, J_C = z e^{(h/2) <lambda_C, x>} (1_C - (<alpha_3, x>/z) omega_C), h = 2 nu/z"];
Global`pkgPut[{"pts" -> pts, "weights" -> Table[nu p[[3]], {p, pts}], "w1w2" -> w1w2, "psiAt" -> psiAt, "psiC" -> psiC, "phiAt" -> phiAt, "phiC" -> phiC, "etaZ" -> etaZ,
   "lamP" -> lamP, "lamC" -> lamC, "Cinv" -> Cinv,
   "note" -> "E6 resolution fixed-point data, nu symbolic: pts = {name, curves, weights/nu} for E1∩E2, p1, E4∩E5, p5, p6; C = E_3 pointwise fixed with N_C of weight 2 nu; psiAt[[p,i]] = psi_i|_p, psiC[[i]] = {1_C, omega_C} parts of psi_i|_C; phi = -psi C^-1; etaZ in the basis (P1..P5, 1_C, omega_C); lamP/lamC the weights of the LR monomials J_p ~ z e^{(h/2)<lambda_p, x>} in the root basis (x the Cartan coordinates of the E6 chapter, t_k = -<alpha_k, x>)"},
  dataDir <> "/e6lg-fix.m"];
Print["  written ", dataDir, "/e6lg-fix.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
