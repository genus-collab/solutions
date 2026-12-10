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
(* eklg-frame.wls : Part K, step K0 for type E_T (T = 6, 7, 8): the C^x-fixed-point data of the minimal resolution Z of C^2/G and the
   integral-structure framings, pairings and Euler pairings (main_D.tex eq:GammaX_chX_general -- lem:framing_isometry), as e6lg-fix.wls +
   e6lg-frame.wls did for E6 (T = 6 is the regression test: it must reproduce data/e6lg-frame.m of the E6 run).
   FIXED LOCUS (C^x acting by scalars, weights (nu, nu) on T_0 C^2): the curve C = E_c of the trivalent node c is pointwise fixed, with normal
   bundle O(-2) of weight 2 nu; on the arm E_{a_1} - E_{a_2} - ... - E_{a_L} leaving c (a_1 adjacent to c) the curve E_{a_j} has tangent weights
   (2j at the end towards c, -2j at the far end), so the isolated fixed points are E_{a_j} & E_{a_{j+1}} with weights (-2j along E_{a_j}, 2(j+1)
   along E_{a_{j+1}}) and the free point of E_{a_L} with (-2L along it, 2L + 2 normal): rules (W1) w1 + w2 = 2 nu, (W2) opposite weights at the
   two fixed points of a curve.  Checks: the equivariant volume is 1/(|G| nu^2); localisation reproduces -C^{-1}; the dual-basis property on C.
   Then, with q = e^{2 pi i nu/z}, h = 2 nu/z: Gamma_X, ch_X, eta_X (Chen-Ruan), Gamma_Z (with the (omega_C, 1_C) entry -(2/z) H_h Gamma(1+h)), ch_Z,
   eta_Z; chi_Z by localisation, chi_X by the class sum (exactly, rational in q); Serre duality on both sides; lem:framing_isometry on both sides
   at three generic (nu, z) to 1e-35; controls.  Arguments: T.  Writes data/e<T>lg-fix.m and data/e<T>lg-frame.m next to this script.
   PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Global`pkgSP <> "/eki";   (* package: the run folder eki/ of the original runs (inputs under data/eki/data) *)
dataDir = spDir <> "/data"; If[! DirectoryQ[dataDir], Global`pkgCreateDirectory[dataDir]];
args = Rest[$ScriptCommandLine]; TT = If[Length[args] >= 1, ToExpression[args[[1]]], 7];
gdFile = Global`pkgData <> "/e" <> ToString[TT] <> "/e" <> ToString[TT] <> "-group-data.m";
Print["eklg-frame.wls   ", DateString[], "   type E", TT, ";  group data ", gdFile];
gd = Global`pkgGet[gdFile];
{classNames, irrNames, clSize, centOrd, invClass, dims, chi, ages, etaJK, nodeChar, Cart, marks, cyc} =
  {"classNames", "irrNames", "clSize", "centOrd", "invClass", "dims", "chi", "ages", "etaJK", "nodeChar", "Cart", "marks", "cyclotomic"} /. gd;
If[! ListQ[classNames], classNames = Table["c" <> ToString[i], {i, Length[dims]}]];
rk = Length[Cart]; ncl = Length[dims]; nG = Total[dims^2];
Nw = Module[{n = 1}, While[Cyclotomic[n, w] =!= Expand[cyc] && n < 400, n++]; n];
Print["  |G| = ", nG, ", rank ", rk, ", classes ", classNames, ", irreps ", irrNames, ", field Q(zeta_", Nw, ")"];
chk["the group data are consistent: sum of squares of the degrees = |G| = sum of the class sizes, rank + 1 classes, the cyclotomic polynomial identified",
  nG == Total[clSize] && ncl == rk + 1 && Cyclotomic[Nw, w] === Expand[cyc]];
red[e_] := PolynomialRemainder[Expand[e], cyc, w]; conjQ[e_] := red[Expand[e] /. w -> w^(Nw - 1)];
wN = Exp[2 Pi I/Nw]; toC[e_] := Expand[e /. w -> wN];

(* ============================== S0  the fixed locus from the Dynkin diagram ============================== *)
section["S0  the fixed locus: C = E_c (trivalent node) and the isolated points on the arms"];
adjN[i_] := Select[Range[rk], # != i && Cart[[i, #]] == -1 &];
cN = First[Select[Range[rk], Length[adjN[#]] == 3 &]];
arms = Table[Module[{path = {a}, prev = cN, cur = a, nxt}, While[(nxt = DeleteCases[adjN[cur], prev]) =!= {}, prev = cur; cur = First[nxt]; AppendTo[path, cur]]; path], {a, adjN[cN]}];
Print["  trivalent node c = E", cN, " (character ", irrNames[[nodeChar[[cN]]]], ", mark ", marks[[cN]], ");  arms from c: ", Table["E" <> ToString[#] & /@ a, {a, arms}]];
chk["the Dynkin diagram has one trivalent node, and its arms cover all other nodes once", Length[Flatten[arms]] == rk - 1 && Sort[Append[Flatten[arms], cN]] == Range[rk]];
(* isolated points: {name, curves {first, second (0 = normal)}, weights/nu {along first, along second}} *)
pts = Join @@ Table[Module[{L = Length[a]}, Join[Table[{"E" <> ToString[a[[j]]] <> "&E" <> ToString[a[[j + 1]]], {a[[j]], a[[j + 1]]}, {-2 j, 2 (j + 1)}}, {j, L - 1}],
      {{"p" <> ToString[a[[L]]], {a[[L]], 0}, {-2 L, 2 L + 2}}}]], {a, arms}];
np = Length[pts];
Print["  isolated points: ", Table[p[[1]] -> p[[3]], {p, pts}]];
chk["rank + 1 = (isolated points) + 2 localised classes on C", np + 2 == rk + 1];
chk["(W1) the two weights sum to 2 nu at every isolated point", And @@ (Total[#[[3]]] == 2 & /@ pts)];
w1w2 = Table[nu^2 p[[3, 1]] p[[3, 2]], {p, pts}];
vol = Together[Total[1/w1w2] + 1/(2 nu^2)];
Print["  equivariant volume = ", vol];
chk["the equivariant volume of Z is 1/(|G| nu^2) = int over [C^2/G] of 1", Together[vol - 1/(nG nu^2)] === 0];
ctrl["with the arm weights ±(2j+1) instead of ±2j the volume is wrong", Module[{w2 = Table[nu^2 (p[[3, 1]] - Sign[p[[3, 1]]]) (p[[3, 2]] + 1), {p, pts}]}, Together[Total[1/w2] + 1/(2 nu^2) - 1/(nG nu^2)] =!= 0]];
psiAt = Table[Table[Module[{pos = Position[p[[2]], i]}, If[pos === {}, 0, nu p[[3, 3 - pos[[1, 1]]]]]], {i, rk}], {p, pts}];
psiC = Table[Which[i == cN, {2 nu, -2}, MemberQ[adjN[cN], i], {0, 1}, True, {0, 0}], {i, rk}];
Cinv = Inverse[Cart];
phiAt = Table[-Sum[Cinv[[i, k]] psiAt[[p, i]], {i, rk}], {p, np}, {k, rk}];
phiC = Table[-Sum[Cinv[[i, k]] psiC[[i]], {i, rk}], {k, rk}];
intC[{a0_, a1_}] := a0/(2 nu^2) + a1/(2 nu); prodC[{a0_, a1_}, {b0_, b1_}] := {a0 b0, a0 b1 + a1 b0};
locInt[ap_, aC_] := Total[ap/w1w2] + intC[aC];
form = Table[Simplify[locInt[Table[phiAt[[p, k]] phiAt[[p, l]], {p, np}], prodC[phiC[[k]], phiC[[l]]]]], {k, rk}, {l, rk}];
chk["localisation reproduces the intersection form int_Z phi_k phi_l = -(C^{-1})_{kl} exactly", Simplify[form + Cinv] === ConstantArray[0, {rk, rk}]];
chk["the dual-basis property on C: the omega_C coefficient of phi_k|_C is delta_{k c}", Simplify[phiC[[All, 2]] - UnitVector[rk, cN]] === ConstantArray[0, rk]];
etaZ = DiagonalMatrix[Join[1/w1w2, {0, 0}]]; etaZ[[np + 1, np + 1]] = 1/(2 nu^2); etaZ[[np + 1, np + 2]] = etaZ[[np + 2, np + 1]] = 1/(2 nu);
lamP = Table[Simplify[-phiAt[[p, All]]/nu], {p, np}]; lamC = Simplify[-phiC[[All, 1]]/nu];
chk["lambda_C = 2 omega_c (twice the fundamental weight of the trivalent node)", Cart . lamC === 2 UnitVector[rk, cN]];
Print["  lambda_p (Dynkin labels): ", Table[pts[[p, 1]] -> Cart . lamP[[p]], {p, np}], ";  lambda_C: ", Cart . lamC];
Global`pkgPut[{"pts" -> pts, "weights" -> Table[nu p[[3]], {p, pts}], "w1w2" -> w1w2, "psiAt" -> psiAt, "psiC" -> psiC, "phiAt" -> phiAt, "phiC" -> phiC, "etaZ" -> etaZ,
   "lamP" -> lamP, "lamC" -> lamC, "Cinv" -> Cinv, "cN" -> cN, "arms" -> arms,
   "note" -> "E" <> ToString[TT] <> " resolution fixed-point data, nu symbolic: pts = {name, curves, weights/nu}; C = E_cN pointwise fixed, N_C weight 2 nu; psiAt[[p,i]] = psi_i|_p; phi = -psi C^-1; etaZ in the basis (P_1..P_np, 1_C, omega_C); lamP/lamC in root coordinates (J_p ~ z e^{(h/2)<lambda_p, X>})"},
  dataDir <> "/e" <> ToString[TT] <> "lg-fix.m"];

(* ============================== S1  framings and pairings ============================== *)
section["S1  Gamma_X, ch_X, eta_X, Gamma_Z, ch_Z, eta_Z"];
hh = 2 nu/z; qq = Exp[I Pi hh];
GammaX = DiagonalMatrix[Table[If[c == 1, Gamma[1 + nu/z]^2, Gamma[ages[[c, 1]] + nu/z] Gamma[ages[[c, 2]] + nu/z]/z], {c, ncl}]];
chXw = Table[chi[[r, invClass[[c]]]], {c, ncl}, {r, ncl}];
chX = Map[toC, chXw, {2}];
etaX = etaJK; etaX[[1, 1]] = 1/(nG nu^2);
wOver[e_] := Module[{r = Cancel[e/nu]}, If[IntegerQ[r], r, $Failed]];
GammaZ = DiagonalMatrix[Join[Table[Gamma[1 + p[[3, 1]] nu/z] Gamma[1 + p[[3, 2]] nu/z], {p, pts}], {Gamma[1 + hh], Gamma[1 + hh]}]];
GammaZ[[np + 2, np + 1]] = -(2/z) HarmonicNumber[hh] Gamma[1 + hh];
expAt = Table[wOver[phiAt[[p, k]]], {p, np}, {k, rk}]; expC = Table[wOver[phiC[[k, 1]]], {k, rk}]; degC = phiC[[All, 2]];
chk["the phi_k have integer weights/nu at the points and on C", FreeQ[{expAt, expC}, $Failed]];
chZ = Table[Which[k == rk + 1, If[c == np + 2, 0, 1], c <= np, qq^expAt[[c, k]], c == np + 1, qq^expC[[k]], True, (2 Pi I/z) degC[[k]] qq^expC[[k]]], {c, rk + 1}, {k, rk + 1}];
chk["ch_X: the identity row is the vector of degrees", chXw[[1]] === dims];

(* ============================== S2  Euler pairings ============================== *)
section["S2  chi_Z (localisation) and chi_X (class sum), exactly"];
kAt = Table[If[k == rk + 1, 0, expAt[[p, k]]], {p, np}, {k, rk + 1}]; kC = Table[If[k == rk + 1, {0, 0}, {expC[[k]], degC[[k]]}], {k, rk + 1}];
wts = Table[p[[3]], {p, pts}];
curveTerm[wA_, dA_, wB_, dB_] := q^(wB - wA) ((dB - dA + 1)/(1 - q^-2) + 2 q^-2/(1 - q^-2)^2);
chiZ = Table[Together[Sum[q^(kAt[[p, l]] - kAt[[p, k]])/((1 - q^-wts[[p, 1]]) (1 - q^-wts[[p, 2]])), {p, np}] + curveTerm[kC[[k, 1]], kC[[k, 2]], kC[[l, 1]], kC[[l, 2]]]], {k, rk + 1}, {l, rk + 1}];
chk["equivariant Serre duality on Z: chi_Z(W, V)(q) = q^2 chi_Z(V, W)(1/q)", And @@ Flatten[Table[Together[chiZ[[l, k]] - q^2 (chiZ[[k, l]] /. q -> 1/q)] === 0, {k, rk + 1}, {l, rk + 1}]]];
serInt[e_, n_] := Module[{s = Series[e /. q -> 1/u, {u, 0, n}]}, And @@ (IntegerQ /@ Table[SeriesCoefficient[s, j], {j, 0, n}])];
chk["every entry of chi_Z expands in q^-1 with integer coefficients (order 12)", And @@ Flatten[Map[serInt[#, 12] &, chiZ, {2}]]];
chiV = chi[[First[First[Position[irrNames, "2"]]]]];
(* common denominator: the product over all classes of q^2 det(1 - g/q) = q^2 - chi_V(g) q + 1 (Galois-stable, hence rational) *)
denC = Table[q^2 - chiV[[c]] q + 1, {c, ncl}];
Dall = red[Expand[Times @@ denC]];
chk["the common denominator prod_g (q^2 - chi_V(g) q + 1) is rational (w-free after reduction)", FreeQ[Dall, w]];
numX[r_, s_] := red[Expand[Sum[clSize[[c]] red[chi[[r, c]] conjQ[chi[[s, c]]]] q^2 red[Expand[Times @@ Delete[denC, c]]], {c, ncl}]]];
chiX = Table[Module[{nm = numX[r, s]}, If[FreeQ[nm, w], Together[nm/(nG Dall)], $Failed]], {r, ncl}, {s, ncl}];
chk["chi_X is rational in q (the roots of unity cancel) and symmetric", FreeQ[chiX, $Failed] && And @@ Flatten[Table[Together[chiX[[r, s]] - chiX[[s, r]]] === 0, {r, ncl}, {s, ncl}]]];
chk["chi_X(1/q) = q^-2 chi_X(q)^T", And @@ Flatten[Table[Together[(chiX[[r, s]] /. q -> 1/q) - q^-2 chiX[[s, r]]] === 0, {r, ncl}, {s, ncl}]]];
symChar = Module[{lst = {ConstantArray[1, ncl], chiV}}, Do[AppendTo[lst, red /@ (chiV lst[[-1]] - lst[[-2]])], {14}]; lst];
multRS[r_, s_, d_] := red[Sum[clSize[[c]] chi[[r, c]] symChar[[d + 1, c]] conjQ[chi[[s, c]]], {c, ncl}]/nG];
chk["the q^-1-expansion of chi_X(rho, sigma) to order 14 is the graded multiplicity of sigma in rho (x) Sym Q", And @@ Flatten[Table[Module[{ser = Series[chiX[[r, s]] /. q -> 1/u, {u, 0, 14}]},
      And @@ Table[Module[{m = multRS[r, s, d]}, IntegerQ[m] && SeriesCoefficient[ser, d] == m], {d, 0, 14}]], {r, ncl}, {s, ncl}]]];

(* ============================== S3  the framing isometries ============================== *)
section["S3  (Gamma ch)(-z)^T eta (Gamma ch)(z) = -4 pi^2/(z^2 q) chi on both sides, three (nu, z), 50 digits"];
prec = 60; ev[e_, nu0_, z0_] := N[e /. {nu -> nu0, z -> z0}, prec]; evq[e_, nu0_, z0_] := N[e /. q -> Exp[2 Pi I nu0/z0], prec];
isoRes[GZ_, cZ_, eZ_, cZloc_, GX_, cX_, eX_, cXcl_, nu0_, z0_] := Module[{LZ, LX, cnst},
   cnst = N[-4 Pi^2/(z0^2 Exp[2 Pi I nu0/z0]), prec];
   LZ = Transpose[ev[GZ . cZ, nu0, -z0]] . ev[eZ, nu0, z0] . ev[GZ . cZ, nu0, z0]; LX = Transpose[ev[GX . cX, nu0, -z0]] . ev[eX, nu0, z0] . ev[GX . cX, nu0, z0];
   {Max[Abs[LZ - cnst evq[cZloc, nu0, z0]]]/Max[Abs[LZ]], Max[Abs[LX - cnst evq[cXcl, nu0, z0]]]/Max[Abs[LX]]}];
ptsNZ = {{29/100, 1}, {-2/10 + I/20, 1}, {23/100, -3/2 + I/3}};
res = Table[isoRes[GammaZ, chZ, etaZ, chiZ, GammaX, chX, etaX, chiX, p[[1]], p[[2]]], {p, ptsNZ}];
Print["  relative residuals (Z, X) at ", ptsNZ, ": ", Map[sf, res, {2}]];
chk["the framing isometry holds on Z at the three points to 1e-35", Max[res[[All, 1]]] < 10^-35];
chk["the framing isometry holds on X at the three points to 1e-35", Max[res[[All, 2]]] < 10^-35];
ctrl["the harmonic-number entry of Gamma_Z dropped: the Z isometry fails", Module[{GZ = GammaZ}, GZ[[np + 2, np + 1]] = 0; isoRes[GZ, chZ, etaZ, chiZ, GammaX, chX, etaX, chiX, 29/100, 1][[1]] > 10^-10]];
ctrl["the ages of the second twisted sector shifted by 1/20: the X isometry fails", Module[{GX = GammaX}, GX[[3, 3]] = Gamma[ages[[3, 1]] + 1/20 + nu/z] Gamma[ages[[3, 2]] - 1/20 + nu/z]/z; isoRes[GammaZ, chZ, etaZ, chiZ, GX, chX, etaX, chiX, 29/100, 1][[2]] > 10^-10]];

Global`pkgPut[{"GammaX" -> GammaX, "chX" -> chX, "chXw" -> chXw, "etaX" -> etaX, "GammaZ" -> GammaZ, "chZ" -> chZ, "etaZ" -> etaZ, "chiZ" -> chiZ, "chiX" -> chiX,
   "kAt" -> kAt, "kC" -> kC, "wts" -> wts, "classNames" -> classNames, "irrNames" -> irrNames, "ptNames" -> pts[[All, 1]], "cN" -> cN, "Nw" -> Nw,
   "note" -> "E" <> ToString[TT] <> " integral-structure framings (Part K0), symbols nu, z (h = 2 nu/z) and q = Exp[2 Pi I nu/z] in chiZ, chiX. H(X) = (1_0, twisted sectors in the group-data order); K(X) = (O_rho) in the irrNames order; H(Z) = (P_1..P_np, 1_C, omega_C); K(Z) = (O(phi_1..rk), O_Z); chZ omega row carries 2 pi i/z"},
  dataDir <> "/e" <> ToString[TT] <> "lg-frame.m"];
Print["  written ", dataDir, "/e", TT, "lg-fix.m and e", TT, "lg-frame.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
