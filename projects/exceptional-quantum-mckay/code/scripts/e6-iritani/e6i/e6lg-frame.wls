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
(* e6lg-frame.wls : Part K, step K0 -- the integral-structure framings, the pairings and the Euler pairings for [C^2/2T] and its resolution Z
   (type E6), following main_D.tex (eq:GammaX_chX_general, eq:GammaZ_general, eq:chZ_general, eq:etaZ_general, eq:etaX_general,
   eq:Euler_pairings, eq:chiZ_localisation, lem:framing_isometry).
   Conventions: C^x acts on C^2 with weights (nu, nu) on the tangent space at 0 (functions x, y of weight -nu); h := 2 nu/z (the E chapters' h
   with lambda = nu; main_D's hbar), q := e^{i pi h} = e^{2 pi i nu/z}; the class of the weight-w character in K_{C^x}(pt) is q^{w/nu}.
   Bases: H(X) = (1_0, 1_[-1], 1_[4], 1_[3], 1_[3'], 1_[6], 1_[6']) (the E6 chapter's class order; the orbifold flat coordinates tau_c are the
   coordinates along 1_c); K(X) = (O_1, O_1', O_1'', O_2, O_2', O_2'', O_3), O_rho = O_{C^2} (x) rho (the irrNames order);
   H(Z) = (P_1, ..., P_5, 1_C, omega_C) with P = (E1&E2, p1, E4&E5, p5, p6) and C = E_3 (e6lg-fix.m); K(Z) = (O(phi_1), ..., O(phi_6), O_Z).
   Matrices, as in prop:integral_structure_matrix_formula (main_D eq:MtoU): (delta) Gamma_X, (delta) ch_X, (phi) Gamma_Z, (phi) ch_Z, i.e.
   the column of ch_Z indexed by O(phi_k) holds the components of (2 pi i/z)^{deg_0/2} ch(O(phi_k)) = e^{2 pi i i^*(phi_k)/z} in the basis of H(Z).
     Gamma_X = diag(Gamma(1 + nu/z)^2, {Gamma(f1 + nu/z) Gamma(f2 + nu/z)/z}_c),   (ch_X)_{c,rho} = chi_rho(c^-1),
     Gamma_Z = diag({Gamma(1 + w1/z) Gamma(1 + w2/z)}_p, Gamma(1+h) [[1, 0], [-(2/z) H_h, 1]] on (1_C, omega_C)),   H_h = psi(1+h) - psi(1),
     (ch_Z)_{p,k} = q^{phi_k|_p / nu},  (ch_Z)_{1_C,k} = q^{w_k/nu},  (ch_Z)_{omega_C,k} = (2 pi i/z) d_k q^{w_k/nu}  where phi_k|_C = w_k + d_k omega_C,
     eta_Z = the localised Poincare pairing (e6lg-fix.m), eta_X = the Chen-Ruan pairing: (1_g, 1_h) = delta_{[h],[g^-1]}/|C(g)|, (1_0, 1_0) = 1/(24 nu^2),
     chi_Z(V, W) = chi_{C^x}(Z, V^v (x) W) by localisation (eq:chiZ_localisation),  chi_X(rho, sigma) = (1/24) sum_g chi_rho(g) conj(chi_sigma(g))/det(1 - g q^-1).
   Checks: chi_X is symmetric and rational (the roots of unity cancel), its q^-1-expansion is the graded multiplicity of sigma in rho (x) Sym Q
   (exact, to order 12); chi_Z expands with integer coefficients; lem:framing_isometry for Z and for X at three generic (nu, z), 40 digits;
   controls: a tangent weight violating w1 + w2 = 2 nu, a wrong age, the harmonic-number term dropped.
   Writes data/e6lg-frame.m (the exact matrices as expressions in nu, z, q).  PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Global`pkgSP <> "/e6i";   (* package: the run folder e6i/ of the original runs (inputs under data/e6i/data) *)
dataDir = spDir <> "/data"; E6DIR = If[FileExistsQ[dataDir <> "/e6-group-data.m"], dataDir, Global`pkgData <> "/e6"];
Print["e6lg-frame.wls   ", DateString[], "   script directory ", spDir];
gd = Global`pkgGet[E6DIR <> "/e6-group-data.m"];
{classNames, irrNames, clSize, centOrd, invClass, dims, chi, ages, etaJK, nodeChar, Cart} =
  {"classNames", "irrNames", "clSize", "centOrd", "invClass", "dims", "chi", "ages", "etaJK", "nodeChar", "Cart"} /. gd;
fx = Global`pkgGet[dataDir <> "/e6lg-fix.m"];
{pts, weights, phiAt, phiC, etaZ} = {"pts", "weights", "phiAt", "phiC", "etaZ"} /. fx;
cyc = w^8 - w^4 + 1; red[e_] := PolynomialRemainder[Expand[e], cyc, w]; conjQ[e_] := red[Expand[e] /. w -> w^23];
wN = Exp[2 Pi I/24]; toC[e_] := Expand[e /. w -> wN];
Print["  classes ", classNames, ";  irreps ", irrNames, ";  fixed points ", pts[[All, 1]], " with weights ", weights, ";  C = E_3"];
chk["seven classes with inverse-class map (1,2,3,5,4,7,6), seven irreps of degrees (1,1,1,2,2,2,3)", invClass === {1, 2, 3, 5, 4, 7, 6} && dims === {1, 1, 1, 2, 2, 2, 3}];
chk["the fixed-point data: five isolated points with weights summing to 2 nu each, eta_Z 7 x 7 with the (1_C, omega_C) block {{1/(2 nu^2), 1/(2 nu)}, {1/(2 nu), 0}}",
  Length[pts] == 5 && And @@ Table[Simplify[Total[weights[[p]]] - 2 nu] === 0, {p, 5}] && Dimensions[etaZ] === {7, 7} && Simplify[etaZ[[6 ;; 7, 6 ;; 7]] - {{1/(2 nu^2), 1/(2 nu)}, {1/(2 nu), 0}}] === {{0, 0}, {0, 0}}];

(* ============================== S1  the framings and the pairings ============================== *)
section["S1  the framings Gamma_X, ch_X, Gamma_Z, ch_Z and the pairings eta_X, eta_Z"];
hh = 2 nu/z; qq = Exp[I Pi hh];                                                        (* q = e^{2 pi i nu/z} *)
GammaX = DiagonalMatrix[Table[If[c == 1, Gamma[1 + nu/z]^2, Gamma[ages[[c, 1]] + nu/z] Gamma[ages[[c, 2]] + nu/z]/z], {c, 7}]];
chX = Table[toC[chi[[r, invClass[[c]]]]], {c, 7}, {r, 7}];                            (* (ch_X)_{c, rho} = chi_rho(c^-1) *)
etaX = etaJK; etaX[[1, 1]] = 1/(24 nu^2);
chk["ch_X: the identity row is the vector of degrees and ch_X(-z) = ch_X(z) (it is z-independent)", chX[[1]] === dims];
chk["eta_X pairs [3] with [3'] and [6] with [6'] (1/6), [-1] and [4] with themselves (1/24, 1/4), and the identity with 1/(24 nu^2)",
  etaX[[4, 5]] == 1/6 && etaX[[4, 4]] == 0 && etaX[[6, 7]] == 1/6 && etaX[[2, 2]] == 1/24 && etaX[[3, 3]] == 1/4 && etaX[[1, 1]] === 1/(24 nu^2)];
wOver[e_] := Module[{r = Cancel[e/nu]}, If[IntegerQ[r], r, Print["  non-integer weight/nu: ", e]; $Failed]];
GammaZ = DiagonalMatrix[Join[Table[Gamma[1 + weights[[p, 1]]/z] Gamma[1 + weights[[p, 2]]/z], {p, 5}], {Gamma[1 + hh], Gamma[1 + hh]}]];
GammaZ[[7, 6]] = -(2/z) HarmonicNumber[hh] Gamma[1 + hh];                              (* Gamma-hat cup 1_C = Gamma(1+h) (1_C - (2/z) H_h omega_C) *)
expAt = Table[wOver[phiAt[[p, k]]], {p, 5}, {k, 6}];                                  (* phi_k|_p / nu *)
expC = Table[wOver[phiC[[k, 1]]], {k, 6}]; degC = Table[phiC[[k, 2]], {k, 6}];        (* phi_k|_C = expC nu + degC omega_C *)
chk["the localised classes phi_k have integer weights/nu at the points and on C, and degree delta_{k3} on C",
  FreeQ[{expAt, expC}, $Failed] && degC === {0, 0, 1, 0, 0, 0}];
chZ = Table[Which[k == 7, If[c == 7, 0, 1], c <= 5, qq^expAt[[c, k]], c == 6, qq^expC[[k]], True, (2 Pi I/z) degC[[k]] qq^expC[[k]]], {c, 7}, {k, 7}];
Print["  weights/nu of phi_k at the points (rows p, columns k): ", expAt, ";  on C: ", expC, " with degrees ", degC];
Print["  Gamma_X = diag", Table[GammaX[[c, c]], {c, 7}]];
Print["  Gamma_Z = diag", Table[GammaZ[[c, c]], {c, 7}], " plus the (omega_C, 1_C) entry ", GammaZ[[7, 6]]];

(* ============================== S2  the Euler pairings ============================== *)
section["S2  the Euler pairings chi_Z (localisation) and chi_X (class sum), exactly"];
(* K(Z) basis data: at the point p the weight/nu of V_k; on C the pair {weight/nu, degree} *)
kAt = Table[If[k == 7, 0, expAt[[p, k]]], {p, 5}, {k, 7}]; kC = Table[If[k == 7, {0, 0}, {expC[[k]], degC[[k]]}], {k, 7}];
wts = Table[wOver /@ weights[[p]], {p, 5}];
curveTerm[wA_, dA_, wB_, dB_] := q^(wB - wA) ((dB - dA + 1)/(1 - q^-2) + 2 q^-2/(1 - q^-2)^2);   (* chi(C, O(dB - dA) chi_{wB - wA} (x) Sym N^v), N^v = O(2) chi_{-2 nu} *)
chiZ = Table[Together[Sum[q^(kAt[[p, l]] - kAt[[p, k]])/((1 - q^-wts[[p, 1]]) (1 - q^-wts[[p, 2]])), {p, 5}] + curveTerm[kC[[k, 1]], kC[[k, 2]], kC[[l, 1]], kC[[l, 2]]]], {k, 7}, {l, 7}];
(* equivariant Serre duality on Z (K_Z of weight 2 nu, two tangent factors (1 - q^w) = -q^w (1 - q^-w) at every point): chi(F)(1/q) = q^-2 chi(F^v)(q) *)
chk["equivariant Serre duality: chi_Z(W, V)(q) = q^2 chi_Z(V, W)(1/q) for all 49 pairs", And @@ Flatten[Table[Together[chiZ[[l, k]] - q^2 (chiZ[[k, l]] /. q -> 1/q)] === 0, {k, 7}, {l, 7}]]];
ctrl["the untwisted relation chi_Z(W, V)(q) = chi_Z(V, W)(1/q) fails (the q^2 is needed)", Together[chiZ[[7, 7]] - (chiZ[[7, 7]] /. q -> 1/q)] =!= 0];
serInt[e_, n_] := Module[{s = Series[e /. q -> 1/u, {u, 0, n}]}, And @@ (IntegerQ /@ Table[SeriesCoefficient[s, j], {j, 0, n}])];
chk["every entry of chi_Z expands in q^-1 with integer coefficients to order 12 (the equivariant Euler characteristic of a sheaf on Z)", And @@ Flatten[Map[serInt[#, 12] &, chiZ, {2}]]];
Print["  chi_Z(O_Z, O_Z) = ", chiZ[[7, 7]], " = ", Normal[Series[chiZ[[7, 7]] /. q -> 1/u, {u, 0, 6}]] /. u -> 1/q, " + ..."];
(* chi_X: (1/24) sum over classes |c| chi_rho(c) conj(chi_sigma(c)) / (1 - chi_2(c)/q + 1/q^2), exact in Q(zeta_24)(q); the w's must cancel *)
chi2 = chi[[4]];
chiXraw = Table[Sum[clSize[[c]] red[chi[[r, c]] conjQ[chi[[s, c]]]]/(1 - chi2[[c]]/q + 1/q^2), {c, 7}]/24, {r, 7}, {s, 7}];
wFree[e_] := Module[{t = Together[e], num, den}, num = red[Numerator[t]]; den = Denominator[t]; If[FreeQ[den, w] && FreeQ[num, w], Together[num/den], $Failed]];
chiX = Map[wFree, chiXraw, {2}];
chk["chi_X is a matrix of rational functions of q (the roots of unity cancel in every entry) and is symmetric", FreeQ[chiX, $Failed] && And @@ Flatten[Table[Together[chiX[[r, s]] - chiX[[s, r]]] === 0, {r, 7}, {s, 7}]]];
(* the graded multiplicities mult(sigma, rho (x) Sym^d Q) from the characters: Sym^d Q has character s_d with s_{d+1} = chi_2 s_d - s_{d-1} *)
symChar = Module[{s0 = ConstantArray[1, 7], s1 = chi2, lst}, lst = {s0, s1}; Do[AppendTo[lst, red /@ (chi2 lst[[-1]] - lst[[-2]])], {12}]; lst];
multRS[r_, s_, d_] := red[Sum[clSize[[c]] chi[[r, c]] symChar[[d + 1, c]] conjQ[chi[[s, c]]], {c, 7}]/24];
chk["the q^-1-expansion of chi_X(rho, sigma) to order 12 equals sum_d q^-d mult(sigma, rho (x) Sym^d Q) for all 49 pairs (integers, from the characters)",
  And @@ Flatten[Table[Module[{ser = Series[chiX[[r, s]] /. q -> 1/u, {u, 0, 12}]}, And @@ Table[Module[{m = multRS[r, s, d]}, IntegerQ[m] && SeriesCoefficient[ser, d] == m], {d, 0, 12}]], {r, 7}, {s, 7}]]];
Print["  chi_X(1, 1) = ", chiX[[1, 1]], ";  chi_X(2, 2) = ", chiX[[4, 4]], ";  chi_X(3, 3) = ", chiX[[7, 7]]];
Print["  Sym^d Q decompositions, d = 0..11: ", Table[Select[Table[{irrNames[[r]], multRS[r, 1, d]}, {r, 7}], #[[2]] > 0 &], {d, 0, 11}]];
chk["chi_X(1/q) = q^-2 chi_X(q)^T (the same duality on the orbifold side: chi_X(sigma, rho)(q) = q^2 chi_X(rho, sigma)(1/q))", And @@ Flatten[Table[Together[(chiX[[r, s]] /. q -> 1/q) - q^-2 chiX[[s, r]]] === 0, {r, 7}, {s, 7}]]];
ctrl["with the class size of [3] alone changed to 3 (breaking the Galois symmetry [3] <-> [3']) the roots of unity do not cancel in chi_X(1', 1)",
  Module[{cs = clSize}, cs[[4]] = 3; wFree[Sum[cs[[c]] red[chi[[2, c]] conjQ[chi[[1, c]]]]/(1 - chi2[[c]]/q + 1/q^2), {c, 7}]/24] === $Failed]];

(* ============================== S3  lem:framing_isometry numerically ============================== *)
section["S3  the framing isometries (Gamma ch)(-z)^T eta (Gamma ch)(z) = -4 pi^2/(z^2 q) chi at three generic (nu, z), 40 digits"];
prec = 50;
ev[e_, nu0_, z0_] := N[e /. {nu -> nu0, z -> z0}, prec];
evq[e_, nu0_, z0_] := N[e /. q -> Exp[2 Pi I nu0/z0], prec];
isoRes[GZ_, cZ_, eZ_, cZloc_, GX_, cX_, eX_, cXcl_, nu0_, z0_] := Module[{FZ, FZm, FX, FXm, cnst, rZ, rX, LZ, LX},
   FZ = ev[GZ . cZ, nu0, z0]; FZm = ev[GZ . cZ, nu0, -z0]; FX = ev[GX . cX, nu0, z0]; FXm = ev[GX . cX, nu0, -z0];
   cnst = N[-4 Pi^2/(z0^2 Exp[2 Pi I nu0/z0]), prec];
   LZ = Transpose[FZm] . ev[eZ, nu0, z0] . FZ; LX = Transpose[FXm] . ev[eX, nu0, z0] . FX;
   rZ = Max[Abs[LZ - cnst evq[cZloc, nu0, z0]]]/Max[Abs[LZ]]; rX = Max[Abs[LX - cnst evq[cXcl, nu0, z0]]]/Max[Abs[LX]];
   {rZ, rX, Max[Abs[LZ - evq[cZloc, nu0, z0]]]/Max[Abs[LZ]], Max[Abs[LX - evq[cXcl, nu0, z0]]]/Max[Abs[LX]]}];
ptsNZ = {{3/10, 1}, {-2/10 + I/20, 1}, {23/100, -3/2 + I/3}};
res = Table[isoRes[GammaZ, chZ, etaZ, chiZ, GammaX, chX, etaX, chiX, p[[1]], p[[2]]], {p, ptsNZ}];
Do[Print["  (nu, z) = ", ptsNZ[[i]], ": relative residual on Z ", sf[res[[i, 1]]], ", on X ", sf[res[[i, 2]]], ";  without the factor -4 pi^2/(z^2 q): ", sf[res[[i, 3]]], ", ", sf[res[[i, 4]]]], {i, 3}];
chk["(Gamma_Z ch_Z)(-z)^T eta_Z (Gamma_Z ch_Z)(z) = -4 pi^2/(z^2 q) chi_Z at the three points to 1e-35 (relative)", Max[res[[All, 1]]] < 10^-35];
chk["(Gamma_X ch_X)(-z)^T eta_X (Gamma_X ch_X)(z) = -4 pi^2/(z^2 q) chi_X at the three points to 1e-35 (relative)", Max[res[[All, 2]]] < 10^-35];
chk["non-vacuity: without the factor -4 pi^2/(z^2 q) the two sides differ by O(1)", Min[res[[All, 3]]] > 10^-2 && Min[res[[All, 4]]] > 10^-2];
ctrl["the tangent weights (-4, 6) at p1 replaced by (-4, 5) (violating w1 + w2 = 2 nu) in Gamma_Z, eta_Z and chi_Z together: the Z isometry fails",
  Module[{GZ = GammaZ, eZ = etaZ, cZ, w2 = wts}, GZ[[2, 2]] = Gamma[1 - 4 nu/z] Gamma[1 + 5 nu/z]; eZ[[2, 2]] = 1/((-4 nu) (5 nu)); w2[[2]] = {-4, 5};
    cZ = Table[Together[Sum[q^(kAt[[p, l]] - kAt[[p, k]])/((1 - q^-w2[[p, 1]]) (1 - q^-w2[[p, 2]])), {p, 5}] + curveTerm[kC[[k, 1]], kC[[k, 2]], kC[[l, 1]], kC[[l, 2]]]], {k, 7}, {l, 7}];
    isoRes[GZ, chZ, eZ, cZ, GammaX, chX, etaX, chiX, 3/10, 1][[1]] > 10^-3]];
ctrl["the age 1/4 of [4] replaced by 1/5 in Gamma_X: the X isometry fails",
  Module[{GX = GammaX}, GX[[3, 3]] = Gamma[1/5 + nu/z] Gamma[4/5 + nu/z]/z; isoRes[GammaZ, chZ, etaZ, chiZ, GX, chX, etaX, chiX, 3/10, 1][[2]] > 10^-3]];
ctrl["the harmonic-number entry of Gamma_Z dropped: the Z isometry fails", Module[{GZ = GammaZ}, GZ[[7, 6]] = 0; isoRes[GZ, chZ, etaZ, chiZ, GammaX, chX, etaX, chiX, 3/10, 1][[1]] > 10^-3]];
ctrl["eta_X made diagonal ([3] paired with itself): the X isometry fails", Module[{eX = etaX}, eX[[4, 4]] = 1/6; eX[[5, 5]] = 1/6; eX[[4, 5]] = 0; eX[[5, 4]] = 0; eX[[6, 6]] = 1/6; eX[[7, 7]] = 1/6; eX[[6, 7]] = 0; eX[[7, 6]] = 0;
    isoRes[GammaZ, chZ, etaZ, chiZ, GammaX, chX, eX, chiX, 3/10, 1][[2]] > 10^-3]];

Global`pkgPut[{"GammaX" -> GammaX, "chX" -> chX, "etaX" -> etaX, "GammaZ" -> GammaZ, "chZ" -> chZ, "etaZ" -> etaZ, "chiZ" -> chiZ, "chiX" -> chiX,
   "kAt" -> kAt, "kC" -> kC, "wts" -> wts, "classNames" -> classNames, "irrNames" -> irrNames, "ptNames" -> pts[[All, 1]],
   "note" -> "E6 integral-structure framings (Part K0). Symbols nu, z; h = 2 nu/z, q = Exp[2 Pi I nu/z] (chiZ, chiX in the symbol q). Bases: H(X) = (1_0, 1_[-1], 1_[4], 1_[3], 1_[3'], 1_[6], 1_[6']); K(X) = (O_rho) for rho = 1, 1', 1'', 2, 2', 2'', 3; H(Z) = (P_1..P_5, 1_C, omega_C) with P = (E1&E2, p1, E4&E5, p5, p6); K(Z) = (O(phi_1..6), O_Z). GammaX/GammaZ/chX/chZ are the matrices of prop:integral_structure_matrix_formula ((delta) Gamma_X etc.); chiZ(V,W) = chi(Z, V^v (x) W), chiX(rho,sigma) = graded dim Hom_G(sigma, rho (x) C[x,y]); kAt[[p,k]] = weight/nu of the K(Z) basis element k at the point p, kC[[k]] = {weight/nu, degree} on C, wts = tangent weights/nu."},
  dataDir <> "/e6lg-frame.m"];
Print["  written ", dataDir, "/e6lg-frame.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
