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
(* e6lg-clusters.wls : Part K, step K1 -- the C^x-fixed 2T-clusters of Z = 2T-Hilb(C^2), the tautological bundles R_rho and the McKay matrix.
   Method (the one of main_D.tex, prop:clusters_general / rmk:numerics_general, and of the D scripts the Dm_clusters folder): the C^x-fixed points of
   Z are the HOMOGENEOUS G-clusters, i.e. the graded G-stable ideals I of R = C[x,y] with R/I = C[G] (dimension 24). They are enumerated
   exhaustively: (S3) the quotient patterns q(d, alpha) = multiplicity of alpha in (R/I)_d (sum_d q = dim alpha, q(d) <= Q (x) q(d-1) by
   surjectivity of the multiplication, q <= the multiplicity ms(d, alpha) of alpha in R_d), (S4) for each pattern the Schubert charts of the
   Grassmannians of the isotypic multiplicity spaces (a G-submodule of the alpha-isotypic part alpha (x) C^ms is alpha (x) S, S a subspace
   of the weight-1 space U_alpha = E_11 R_d, E_ij = (dim alpha/|G|) sum_g alpha(g^-1)_ji T_g the matrix units), the ideal condition
   m I_d in I_{d+1} written as bilinear equations in the chart parameters and solved exactly; (S5) verification of every solution (ideal,
   G-stable, R/I the regular representation), deduplication including the closures of the one-parameter families; (S6) V(I) = I/(mI + n)
   (Ito-Nakamura: I lies on E_rho iff rho is a summand) and the tangent weights of Hom_R(I, R/I)^G, matched against the fixed-point data of
   e6lg-fix.m; (S7) the fixed-point data of R_rho (fibre = Hom_G(rho, R/I), C^x-weights -nu x degrees; on C the Plucker degrees of the family),
   the localisation solve for [R_rho] in the basis (O(phi_1..6), O_Z), the McKay matrix M_K, its classical limit (GSV: c_1(R_rho) = phi_rho)
   and the McKay isometry M_K(1/q)^T chi_Z M_K(q) = chi_X (with chi_Z, chi_X from e6lg-frame.m).
   Conventions: G = 2T as unit quaternions embedded in SU(2) as in verify-E6-group.wls (mat[q]); the DIRECT action on the coordinates,
   T_g x = g11 x + g21 y, T_g y = g12 x + g22 y (so R_1 = V = 2 with the matrices mat[g]; T_g T_h = T_gh); the contragredient convention
   differs by the outer automorphism (1' <-> 1'', 2' <-> 2'', E1 <-> E5, E2 <-> E4): both labellings of the clusters are written out (A =
   direct + Ito-Nakamura, B = the diagram flip), the identity of Part K2 selects the one compatible with the mirror's labelling.
   Field: Q(i, sqrt3) = Q(zeta_12) with explicit I and Sqrt[3] (omega = (-1 + I Sqrt[3])/2), own row reduction with canonical forms.
   Writes data/e6lg-clusters.m.  PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
spDir = Global`pkgSP <> "/e6i";   (* package: the run folder e6i/ of the original runs (inputs under data/e6i/data) *)
dataDir = spDir <> "/data"; E6DIR = If[FileExistsQ[dataDir <> "/e6-group-data.m"], dataDir, Global`pkgData <> "/e6"];
Print["e6lg-clusters.wls   ", DateString[], "   script directory ", spDir];
gd = Global`pkgGet[E6DIR <> "/e6-group-data.m"];
{classNames, irrNames, clSize, invClass, dims, chi, nodeChar, Cart} = {"classNames", "irrNames", "clSize", "invClass", "dims", "chi", "nodeChar", "Cart"} /. gd;
fx = Global`pkgGet[dataDir <> "/e6lg-fix.m"]; {pts, weights} = {"pts", "weights"} /. fx; ptNames = pts[[All, 1]];
fr = Global`pkgGet[dataDir <> "/e6lg-frame.m"]; {kAt, kC, chiZ, chiX} = {"kAt", "kC", "chiZ", "chiX"} /. fr;
wN = Exp[2 Pi I/24]; toC[e_] := e /. w -> wN;

(* ---------- the field Q(i, sqrt3): canonical forms, inverses, row reduction ---------- *)
om = (-1 + I Sqrt[3])/2; omPow[k_] := {1, om, Expand[om^2]}[[Mod[k, 3] + 1]];
ztE[e_] := Expand[e] === 0;                                                    (* zero test, no parameters *)
ztT[e_] := Expand[Numerator[Together[e]]] === 0;                               (* zero test with parameters (rational functions) *)
finv[x_] := Module[{e = Expand[x], c1, c2, c3, nm}, c1 = Expand[e /. Sqrt[3] -> -Sqrt[3]]; c2 = Expand[Conjugate[e]]; c3 = Expand[Conjugate[c1]];
   nm = Expand[e c1 c2 c3]; If[! (NumberQ[nm] && nm == Conjugate[nm]), Print["finv: bad norm ", nm, " of ", x]; Abort[]]; Expand[c1 c2 c3/nm]];
rrefF[M_, zt_, inv_, nrm_] := Module[{A, nr, nc, r = 1, piv = {}, p},
   If[M === {} || M[[1]] === {}, Return[{{}, {}}]];
   A = Map[nrm, M, {2}]; {nr, nc} = Dimensions[A];
   Do[If[r > nr, Break[]];
    p = SelectFirst[Range[r, nr], ! zt[A[[#, c]]] &, Missing[]];
    If[! MissingQ[p],
     A[[{r, p}]] = A[[{p, r}]]; A[[r]] = Map[nrm, A[[r]] inv[A[[r, c]]]];
     Do[If[i != r && ! zt[A[[i, c]]], A[[i]] = Map[nrm, A[[i]] - A[[i, c]] A[[r]]]], {i, nr}];
     AppendTo[piv, c]; r++], {c, nc}];
   {A[[1 ;; Length[piv]]], piv}];
rrefE[M_] := rrefF[M, ztE, finv, Expand]; rrefT[M_] := rrefF[M, ztT, 1/# &, Together];
rkE[M_] := Length[rrefE[M][[2]]]; rkT[M_] := Length[rrefT[M][[2]]];
nullE[M_] := Module[{R, piv, nc, free}, If[M === {}, Return[{}]]; {R, piv} = rrefE[M]; nc = Length[M[[1]]]; free = Complement[Range[nc], piv];
   Table[Module[{v = ConstantArray[0, nc]}, v[[f]] = 1; Do[v[[piv[[i]]]] = -R[[i, f]], {i, Length[piv]}]; v], {f, free}]];
nullT[M_] := Module[{R, piv, nc, free}, If[M === {}, Return[{}]]; {R, piv} = rrefT[M]; nc = Length[M[[1]]]; free = Complement[Range[nc], piv];
   Table[Module[{v = ConstantArray[0, nc]}, v[[f]] = 1; Do[v[[piv[[i]]]] = -R[[i, f]], {i, Length[piv]}]; v], {f, free}]];
(* solve A.s = b (A: columns = vectors) exactly; $Failed if inconsistent *)
solveE[A_, b_] := Module[{R, piv, nc, aug}, aug = Join[A, Transpose[{b}], 2]; {R, piv} = rrefE[aug]; nc = Length[A[[1]]];
   If[MemberQ[piv, nc + 1], Return[$Failed]]; Module[{s = ConstantArray[0, nc]}, Do[s[[piv[[i]]]] = R[[i, nc + 1]], {i, Length[piv]}]; s]];
trOn[W_, T_] := Module[{R, piv}, If[W === {}, Return[0]]; {R, piv} = rrefE[W]; If[piv === {}, 0, Tr[(R . Transpose[T])[[All, piv]]]]];   (* trace of T on the T-stable row space of W *)

(* ============================== S0  the group and its representations ============================== *)
section["S0  2T as quaternions, the SU(2) matrices, the seven irreducible representations as matrices"];
qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := {a1 a2 - b1 b2 - c1 c2 - d1 d2, a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2};
qconj[{a_, b_, c_, d_}] := {a, -b, -c, -d};
mat[{a_, b_, c_, d_}] := {{a + I b, c + I d}, {-c + I d, a - I b}};
e0 = {1, 0, 0, 0}; qi = {0, 1, 0, 0}; c6 = {1, 1, 1, 1}/2; c3 = qmul[c6, c6];
closure[gens_] := FixedPoint[Union[#, Flatten[Table[qmul[a, b], {a, #}, {b, #}], 1]] &, Union[gens, {e0}]];
GG = closure[{qi, c6}]; nG = Length[GG];
chk["2T = <i, (1+i+j+k)/2> has 24 elements and mat is a homomorphism (576 pairs), unitary, det 1", nG == 24 &&
   And @@ Flatten[Table[Map[ztE, mat[qmul[a, b]] - mat[a] . mat[b], {2}], {a, GG}, {b, GG}]] && And @@ Table[Expand[Det[mat[g]]] === 1, {g, GG}]];
Q8 = Select[GG, Count[#, 0] == 3 &];
kIdx[g_] := Which[MemberQ[Q8, g], 0, MemberQ[Q8, qmul[qconj[c3], g]], 1, MemberQ[Q8, qmul[qconj[c3], qmul[qconj[c3], g]]], 2, True, $Failed];
kOf = Association[Table[g -> kIdx[g], {g, GG}]];
chk["the coset index k(g) in 2T/Q8 = Z3 is defined for all elements, k(c3) = 1, k(c6) = 2", FreeQ[Values[kOf], $Failed] && kOf[c3] == 1 && kOf[c6] == 2];
mons[d_] := Table[{d - i, i}, {i, 0, d}];                                             (* x^{d-i} y^i, index i + 1 *)
Dmax = 12;
Tm[d_, g_] := Module[{m = mat[g]}, Transpose[Table[PadRight[CoefficientList[Expand[(m[[1, 1]] + m[[2, 1]] y)^(d - i) (m[[1, 2]] + m[[2, 2]] y)^i], y], d + 1], {i, 0, d}]]];
TT = Table[Table[Tm[d, g], {g, GG}], {d, 0, Dmax}];                                    (* TT[[d+1, gi]]: T_g on R_d, columns = images *)
gi[g_] := First[First[Position[GG, g]]];
chk["T_g T_h = T_gh on R_3 for all 576 pairs, and T_g = mat[g] on R_1", And @@ Flatten[Table[Map[ztE, TT[[4, gi[qmul[a, b]]]] - TT[[4, gi[a]]] . TT[[4, gi[b]]], {2}], {a, GG}, {b, GG}]] &&
   And @@ Table[TT[[2, gi[g]]] === mat[g], {g, GG}]];
alphaMat[a_, g_] := Switch[a, 1, {{1}}, 2, {{omPow[kOf[g]]}}, 3, {{omPow[-kOf[g]]}}, 4, mat[g], 5, omPow[kOf[g]] mat[g], 6, omPow[-kOf[g]] mat[g], 7, TT[[3, gi[g]]]];
chiF[a_, g_] := Expand[Tr[alphaMat[a, g]]];
reps = {e0, -e0, qi, c3, qconj[c3], c6, qconj[c6]};
chk["the traces of the seven matrix representations at the representatives 1, -1, i, c3, c3^-1, c6, c6^-1 reproduce the character table of e6-group-data.m",
  And @@ Flatten[Table[Abs[N[chiF[a, reps[[c]]] - toC[chi[[a, c]]], 40]] < 10^-30, {a, 7}, {c, 7}]]];
SeedRandom[20260923];
chk["each alpha is a homomorphism on 60 random pairs", And @@ Flatten[Table[Module[{g = RandomChoice[GG], h = RandomChoice[GG]}, And @@ Flatten[Map[ztE, alphaMat[a, qmul[g, h]] - alphaMat[a, g] . alphaMat[a, h], {2}]]], {a, 7}, {60}]]];
adj = Table[Expand[Sum[chiF[4, g] chiF[a, g] chiF[b, qconj[g]], {g, GG}]/24], {a, 7}, {b, 7}];
chk["the McKay graph V (x) alpha gives the affine E6 diagram: 2 - adj on the nodes E1..E6 = the Cartan matrix", And @@ Flatten[Map[IntegerQ, adj, {2}]] && Table[2 KroneckerDelta[a, b] - adj[[nodeChar[[a]], nodeChar[[b]]]], {a, 6}, {b, 6}] === Cart];
xMat[d_] := Table[If[r == c, 1, 0], {r, d + 2}, {c, d + 1}]; yMat[d_] := Table[If[r == c + 1, 1, 0], {r, d + 2}, {c, d + 1}];
mulMono[d_, {p_, q_}] := Module[{M = IdentityMatrix[d + 1], e = d}, Do[M = xMat[e] . M; e++, {p}]; Do[M = yMat[e] . M; e++, {q}]; M];
r1Times[d_, B_] := If[B === {}, {}, Join[B . Transpose[xMat[d]], B . Transpose[yMat[d]]]];                 (* rows x B, y B in degree d+1 *)

(* ============================== S1  the invariants and R/n ============================== *)
section["S1  the invariants of degrees 6, 8, 12 and the coinvariant-type algebra R/n"];
invSpace[d_] := Module[{P = Expand[Sum[TT[[d + 1, g]], {g, nG}]/24]}, rrefE[Transpose[P]][[1]]];
{f6, f8, f12s} = {invSpace[6], invSpace[8], invSpace[12]};
chk["the invariants: one in degree 6, one in degree 8, two in degree 12 (f6^2 and f12); none in degrees 1..5, 7, 9, 10, 11",
  Length[f6] == 1 && Length[f8] == 1 && Length[f12s] == 2 && And @@ Table[invSpace[d] === {}, {d, {1, 2, 3, 4, 5, 7, 9, 10, 11}}]];
polyOf[d_, v_] := Sum[v[[i + 1]] x^(d - i) y^i, {i, 0, d}];
Print["  f6 = ", polyOf[6, f6[[1]]], ";  f8 = ", polyOf[8, f8[[1]]]];
nRows[d_] := Module[{rows = {}}, If[d >= 6, rows = Join[rows, Module[{B = f6}, Do[B = r1Times[e, B], {e, 6, d - 1}]; B]]];
   If[d >= 8, rows = Join[rows, Module[{B = f8}, Do[B = r1Times[e, B], {e, 8, d - 1}]; B]]]; If[d >= 12, rows = Join[rows, f12s]]; rows];
nDim = Table[rkE[nRows[d]], {d, 0, Dmax}];
Print["  Hilbert function of R/n, d = 0..12: ", Table[d + 1 - nDim[[d + 1]], {d, 0, Dmax}]];
chk["R/n has Hilbert function (1,2,3,4,5,6,6,6,5,4,3,2,0), dimension 47: every G-cluster ideal contains n, so R/I lives in degrees <= 11",
  Table[d + 1 - nDim[[d + 1]], {d, 0, Dmax}] === {1, 2, 3, 4, 5, 6, 6, 6, 5, 4, 3, 2, 0}];

(* ============================== S2  the isotypic slots and the transfer data ============================== *)
section["S2  multiplicities, weight-1 spaces U_alpha(R_d), matrix units and the multiplication transfer"];
msD = Table[Expand[Sum[chiF[a, qconj[g]] Tr[TT[[d + 1, gi[g]]]], {g, GG}]/24], {d, 0, Dmax}, {a, 7}];        (* msD[[d+1, a]] *)
chk["the multiplicities of the irreps in R_d are nonnegative integers with sum_a dim_a ms = d + 1, and R_1 = 2, R_2 = 3, R_3 = 2' + 2'', R_4 = 3 + 1' + 1''",
  And @@ Flatten[Map[IntegerQ[#] && # >= 0 &, msD, {2}]] && And @@ Table[dims . msD[[d + 1]] == d + 1, {d, 0, Dmax}] &&
   msD[[2]] === {0, 0, 0, 1, 0, 0, 0} && msD[[3]] === {0, 0, 0, 0, 0, 0, 1} && msD[[4]] === {0, 0, 0, 0, 1, 1, 0} && msD[[5]] === {0, 1, 1, 0, 0, 0, 1}];
Print["  multiplicities ms(d, alpha), rows d = 0..12, columns ", irrNames, ": ", msD];
Eunit[d_, a_, i_, j_] := Expand[dims[[a]] Sum[alphaMat[a, qconj[g]][[j, i]] TT[[d + 1, gi[g]]], {g, GG}]/24];        (* E_ij: e_j -> e_i on every copy of alpha *)
E11 = Table[Eunit[d, a, 1, 1], {d, 0, Dmax}, {a, 7}];
UU = Table[Module[{R = rrefE[Transpose[E11[[d + 1, a]]]]}, R], {d, 0, Dmax}, {a, 7}];                             (* {rows, pivots} of U_alpha(R_d) *)
chk["dim U_alpha(R_d) = ms(d, alpha) for all d <= 12 and all alpha (E_11 is a projector of rank ms)", And @@ Flatten[Table[Length[UU[[d + 1, a, 1]]] == msD[[d + 1, a]], {d, 0, Dmax}, {a, 7}]]];
coords[d_, a_, v_] := Module[{R = UU[[d + 1, a, 1]], piv = UU[[d + 1, a, 2]], c}, c = v[[piv]]; If[! And @@ (ztE /@ (v - c . R)), Print["coords: vector not in U_alpha ", {d, a}]; Abort[]]; c];
E1k = Table[Table[Eunit[d, a, 1, k], {k, dims[[a]]}], {d, 0, Dmax}, {a, 7}];
Ek1 = Table[Table[Eunit[d, a, k, 1], {k, dims[[a]]}], {d, 0, Dmax}, {a, 7}];
chk["E_1k E_k1 = E_11 and E_k1 E_11 = E_k1 on R_6 for all alpha, k (the matrix-unit relations)",
  And @@ Flatten[Table[And @@ Flatten[Map[ztE, E1k[[7, a, k]] . Ek1[[7, a, k]] - E11[[7, a]], {2}]] && And @@ Flatten[Map[ztE, Ek1[[7, a, k]] . E11[[7, a]] - Ek1[[7, a, k]], {2}]], {a, 7}, {k, dims[[a]]}]]];
(* transfer: for u_i in U_beta(R_d), the U_alpha(R_{d+1}) coordinates of E_1k(x u_i), E_1k(y u_i) *)
trans = Association[]; nNonAdj = 0; nNonAdjBad = 0; nAdjNonzero = 0;
Do[If[msD[[d + 1, b]] > 0 && msD[[d + 2, a]] > 0,
   Do[trans[{d, b, i, a}] = Table[Module[{v = Expand[E1k[[d + 2, a, k]] . (mm . UU[[d + 1, b, 1, i]])]}, If[adj[[a, b]] == 0,
        nNonAdj++; If[! And @@ (ztE /@ v), nNonAdjBad++]; ConstantArray[0, msD[[d + 2, a]]],
        If[! And @@ (ztE /@ v), nAdjNonzero++]; coords[d + 1, a, v]]], {mm, {xMat[d], yMat[d]}}, {k, dims[[a]]}], {i, msD[[d + 1, b]]}]], {d, 0, Dmax - 1}, {b, 7}, {a, 7}];
chk["the multiplication R_1 (x) beta -> R_{d+1} projects to zero on every irrep alpha not adjacent to beta in the McKay graph (all d <= 11; " <> ToString[nNonAdj] <> " projections tested), and is nonzero on adjacent ones (" <> ToString[nAdjNonzero] <> " nonzero projections)",
  nNonAdjBad == 0 && nNonAdj > 0 && nAdjNonzero > 0];
Print["  transfer data computed for ", Length[trans], " (d, beta, i, alpha) quadruples", tm[]];

(* ============================== S3  the quotient patterns ============================== *)
section["S3  the quotient patterns q(d, alpha)"];
patterns = {};
recPat[d_, pat_, budget_] := Module[{slots, ranges, prev, pat2},
   If[Total[budget] == 0, AppendTo[patterns, pat]; Return[]];
   If[d > 11, Return[]];
   slots = Select[Range[7], msD[[d + 1, #]] > 0 &];
   prev = Table[Lookup[pat, Key[{d - 1, b}], 0], {b, 7}];
   ranges = Table[Range[0, Min[msD[[d + 1, a]], budget[[a]], Sum[adj[[a, b]] prev[[b]], {b, 7}]]], {a, slots}];
   Do[If[Total[ch] > 0, pat2 = Join[pat, Association[Thread[Table[{d, a}, {a, slots}] -> ch]]];
     recPat[d + 1, pat2, budget - Total[Table[ch[[i]] UnitVector[7, slots[[i]]], {i, Length[slots]}]]]], {ch, Tuples[ranges]}]];
recPat[1, <|{0, 1} -> 1|>, dims - UnitVector[7, 1]];
Print["  ", Length[patterns], " quotient patterns", tm[]];
chk["there are quotient patterns and every pattern has total dimension 24 and maximal degree <= 11", Length[patterns] > 0 &&
   And @@ Table[Total[Table[dims[[k[[2]]]] pat[k], {k, Keys[pat]}]] == 24 && Max[Keys[pat][[All, 1]]] <= 11, {pat, patterns}]];

(* ============================== S4  the charts and the ideal conditions ============================== *)
section["S4  Schubert charts, the ideal conditions m I_d in I_{d+1}, solved exactly"];
solveChart[pat_, piv_] := Module[{vars = {}, Psi = <||>, Ker = <||>, eqs = {}, sols, slotsAll, q, ms, pv, M},
   slotsAll = Table[{d, a}, {d, 0, 11}, {a, 7}] // Flatten[#, 1] &;
   Do[ms = msD[[s[[1]] + 1, s[[2]]]]; If[ms > 0, q = Lookup[pat, Key[s], 0];
     Which[q == ms, Psi[s] = IdentityMatrix[ms]; Ker[s] = {},
      q == 0, Psi[s] = {}; Ker[s] = IdentityMatrix[ms],
      True, pv = piv[s]; M = ConstantArray[0, {q, ms}]; Do[M[[r, pv[[r]]]] = 1, {r, q}];
       Do[If[! MemberQ[pv, c] && c > pv[[r]], M[[r, c]] = Unique["u"]; AppendTo[vars, M[[r, c]]]], {r, q}, {c, ms}];
       Psi[s] = M; Ker[s] = Table[UnitVector[ms, c] - Sum[M[[r, c]] UnitVector[ms, pv[[r]]], {r, q}], {c, Complement[Range[ms], pv]}]]], {s, slotsAll}];
   Do[If[msD[[d + 1, b]] > 0 && Ker[{d, b}] =!= {},
     Do[If[adj[[a, b]] == 1 && msD[[d + 2, a]] > 0 && Psi[{d + 1, a}] =!= {},
       Do[eqs = Join[eqs, Flatten[Psi[{d + 1, a}] . Sum[kr[[i]] trans[{d, b, i, a}][[vv, k]], {i, msD[[d + 1, b]]}]]], {kr, Ker[{d, b}]}, {vv, 2}, {k, dims[[a]]}]], {a, 7}]], {d, 0, 10}, {b, 7}];
   eqs = DeleteCases[Expand[eqs], 0];
   sols = If[eqs === {}, {{}}, Quiet[Solve[Thread[eqs == 0], vars]]];
   If[! ListQ[sols], Print["  Solve failed for a chart of ", pat]; Return[{}]];
   Table[Module[{free, tr, rules}, free = Complement[vars, sol[[All, 1]]]; tr = Thread[free -> Table[Symbol["t" <> ToString[i]], {i, Length[free]}]];
     rules = Join[Map[#[[1]] -> (#[[2]] /. tr) &, sol], tr];
     {pat, piv, Length[free], Table[Module[{s = {d, a}}, If[msD[[d + 1, a]] == 0 || Ker[s] === {}, {}, Together[Ker[s] /. rules]]], {d, 0, 11}, {a, 7}]}], {sol, sols}]];
raw = {};
Do[Module[{slots = Select[Keys[pat], 0 < pat[#] < msD[[#[[1]] + 1, #[[2]]]] &], chartsPer},
   chartsPer = Table[Subsets[Range[msD[[s[[1]] + 1, s[[2]]]]], {pat[s]}], {s, slots}];
   Do[raw = Join[raw, solveChart[pat, AssociationThread[slots -> pv]]], {pv, Tuples[chartsPer]}]], {pat, patterns}];
Print["  raw solutions: ", Length[raw], ";  free-parameter counts: ", Tally[raw[[All, 3]]], tm[]];
chk["no solution component has two or more free parameters (the fixed locus of Z is one-dimensional)", Max[raw[[All, 3]]] <= 1];

(* ============================== S5  verification and deduplication ============================== *)
section["S5  verification of the solutions and deduplication (closures of the families included)"];
tval = {t1 -> 3/7, t2 -> 5/11, t3 -> 7/13};
(* the ideal bases from the chart data: alpha (x) S = span of E_k1 s, s in the Ker rows (in U_alpha coordinates) *)
basesOf[kerT_] := Table[Join @@ Table[If[kerT[[d + 1, a]] === {}, {}, Module[{vecs = Together[kerT[[d + 1, a]] . UU[[d + 1, a, 1]]]}, Flatten[Table[Together[s . Transpose[Ek1[[d + 1, a, k]]]], {s, vecs}, {k, dims[[a]]}], 1]]], {a, 7}], {d, 0, 11}];
fullBases[b_] := Append[b, IdentityMatrix[Dmax + 1]];                                       (* degree 12: R_12 in full *)
quotDims[b_] := Table[d + 1 - rkE[b[[d + 1]]], {d, 0, 11}];
(* ideal: m I_d in I_{d+1} for d <= 10 (I_12 = R_12 because n_12 = R_12); a cluster contains n (the invariants of positive degree), checked separately *)
idealQ[b_] := And @@ Table[rkE[Join[b[[d + 2]], r1Times[d, b[[d + 1]]]]] == rkE[b[[d + 2]]], {d, 0, 10}];
containsNQ[b_] := And @@ Table[nRows[d] === {} || rkE[Join[b[[d + 1]], nRows[d]]] == rkE[b[[d + 1]]], {d, 0, 11}];
stableQ[b_] := And @@ Flatten[Table[b[[d + 1]] === {} || rkE[Join[b[[d + 1]], b[[d + 1]] . Transpose[TT[[d + 1, gi[g]]]]]] == rkE[b[[d + 1]]], {d, 0, 11}, {g, {qi, c6}}]];
charQ[b_] := And @@ Table[Expand[Sum[Tr[TT[[d + 1, gi[reps[[c]]]]]] - trOn[b[[d + 1]], TT[[d + 1, gi[reps[[c]]]]]], {d, 0, 11}] - If[c == 1, 24, 0]] === 0, {c, 7}];
canon[b_] := Table[Map[Expand, rrefE[b[[d + 1]]][[1]], {2}], {d, 0, 11}];
(* the limit of a family of subspaces (rows rational in s) as s -> 0, by saturation (from the D scripts) *)
limitSpace[M_] := Module[{A, A0, ns, c, i, norm},
   If[Length[M] == 0, Return[{}]];
   norm[row_] := Module[{r = Together[row], den, k}, den = PolynomialLCM @@ (Denominator /@ r); r = Cancel[Together[r den]];
     k = Min[Exponent[#, s, Min] & /@ DeleteCases[r, 0]]; Cancel[Together[r/s^k]]];
   A = norm /@ M;
   While[True, A0 = Expand[A /. s -> 0]; ns = nullE[Transpose[A0]];
    If[Length[ns] == 0, Return[A0]];
    c = ns[[1]]; i = FirstPosition[c, _?(! ztE[#] &)][[1]]; A[[i]] = norm[Cancel[Together[(c . A)/s]]]]];
closureMemberQ[P_, F_] := Module[{eqs = {}, cand = {}, dens, L},                        (* is the isolated ideal P a point of the closure of the family F(t1)? *)
   Do[If[Length[P[[d + 1]]] > 0 && 0 < Length[F[[d + 1]]] < d + 1, eqs = Join[eqs, Flatten[P[[d + 1]] . Transpose[nullT[F[[d + 1]]]]]]], {d, 0, 11}];
   eqs = DeleteCases[Expand[Numerator[Together[eqs]]], 0];
   If[eqs =!= {}, cand = t1 /. Quiet[Solve[Thread[eqs == 0], t1]]; If[! ListQ[cand], cand = {}]];
   dens = DeleteCases[Union[Flatten[Denominator[Together[F]]]], _?NumericQ];
   cand = Union[cand, Flatten[t1 /. Quiet[Solve[# == 0, t1]] & /@ dens], {Infinity}]; cand = Select[cand, NumericQ[#] || # === Infinity &];
   AnyTrue[cand, Function[tt, AllTrue[Range[0, 11], Function[d, L = limitSpace[F[[d + 1]] /. t1 -> If[tt === Infinity, 1/s, tt + s]];
       Length[L] == Length[P[[d + 1]]] && rkE[Join[L, P[[d + 1]]]] == Length[P[[d + 1]]]]]]]];
sols = raw; iso = {}; fam = {}; nBad = 0;
Do[Module[{b = basesOf[s[[4]]], bN, ok, kk, pos},
   bN = Map[Expand, b /. tval, {3}];
   ok = TrueQ[idealQ[bN] && stableQ[bN] && charQ[bN] && Total[quotDims[bN]] == 24 && containsNQ[bN]];
   If[! ok, nBad++; Print["  FAILED verification: pattern ", s[[1]], " chart ", s[[2]]]; Continue[]];
   If[s[[3]] == 0, kk = canon[bN]; If[! MemberQ[iso[[All, 1]], kk], AppendTo[iso, {kk, s, bN}]],
    pos = FirstPosition[fam, f_ /; closureMemberQ[bN, f[[3]]], Missing[], {1}, Heads -> False];
    If[MissingQ[pos], AppendTo[fam, {canon[bN], s, b}], Null]]], {s, sols}];
chk["every raw solution passes the verification (ideal, G-stable, contains the invariants n, R/I = C[G] as a G-module, dimension 24)", nBad == 0];
Print["  distinct isolated solutions before the closure test: ", Length[iso], ";  families: ", Length[fam], tm[]];
If[Length[iso] >= 1, Module[{b0 = iso[[1, 3]], b1, b2},
   b1 = b0; b1[[2]] = {{1, 0}};                                  (* I_1 = span(x): not G-stable *)
   b2 = b0; b2[[Max[Select[Range[12], b0[[#]] =!= {} &]]]] = {};  (* the top nonzero piece removed: m I_{d-1} no longer inside I_d *)
   ctrl["stableQ rejects I_1 = span(x) (non-vacuity of the G-stability test)", stableQ[b1] === False];
   ctrl["idealQ rejects a cluster with its top nonzero degree piece removed (non-vacuity of the ideal test)", idealQ[b2] === False]]];
If[Length[fam] < 1, Print["FAIL  no one-parameter family found: cannot continue"]; Print["SOME CHECKS FAILED"]; Exit[1]];
closureFlags = Table[AnyTrue[fam, closureMemberQ[p[[3]], #[[3]]] &], {p, iso}];
onCurve = Pick[iso, closureFlags]; iso = Pick[iso, closureFlags, False];
Print["  isolated clusters not on a family: ", Length[iso], ";  isolated solutions lying on the closure of a family: ", Length[onCurve], ";  families: ", Length[fam], tm[]];
chk["exactly one one-parameter family and exactly five isolated clusters off it (the fixed locus of Z: C = E_3 and five isolated points)", Length[fam] == 1 && Length[iso] == 5];
famB = fam[[1, 3]]; famPat = fam[[1, 2, 1]]; famBN = Map[Expand, famB /. tval, {3}];

(* ============================== S6  V(I), tangent weights, identification ============================== *)
section["S6  V(I) = I/(mI + n), the tangent weights of Hom_R(I, R/I)^G, and the identification with the fixed points"];
multW[W_, a_] := Expand[Sum[chiF[a, qconj[g]] trOn[W, TT[[Length[W[[1]]], gi[g]]]], {g, GG}]/24];
VofI[b_] := Module[{res = {}}, Do[Module[{J = Join[If[d == 0, {}, r1Times[d - 1, b[[d]]]], nRows[d]], mI, mJ},
     If[b[[d + 1]] === {}, Continue[]];
     Do[mI = multW[b[[d + 1]], a]; mJ = If[J === {}, 0, multW[J, a]]; If[mI - mJ > 0, AppendTo[res, {d, a, mI - mJ}]], {a, 7}]], {d, 0, 11}]; res];
minGens[b_, rk_: rkE] := Module[{fb = fullBases[b]}, Table[Module[{J = If[d == 0, {}, r1Times[d - 1, fb[[d]]]], B = fb[[d + 1]], gens = {}},
     Do[If[rk[Join[J, gens, {B[[i]]}]] > rk[Join[J, gens]], AppendTo[gens, B[[i]]]], {i, Length[B]}]; gens], {d, 0, Dmax}]];
tangentWeights[b_] := Module[{fb = fullBases[b], Dtop, gens, RR, PV, NP, quot, lift, qd, syzMat, res = {}, ng, cf},
   Dtop = Max[Select[Range[0, 11], quotDims[b][[# + 1]] > 0 &]];
   gens = Flatten[Table[{d, #} & /@ minGens[b][[d + 1]], {d, 0, Dmax}], 1]; ng = Length[gens];
   RR = Table[rrefE[fb[[d + 1]]], {d, 0, Dmax}]; PV = RR[[All, 2]]; NP = Table[Complement[Range[d + 1], PV[[d + 1]]], {d, 0, Dmax}];
   qd[d_] := If[0 <= d <= Dtop, Length[NP[[d + 1]]], 0];
   quot[d_, v_] := Module[{r = v}, Do[r = r - r[[PV[[d + 1, i]]]] RR[[d + 1, 1, i]], {i, Length[PV[[d + 1]]]}]; Expand[r[[NP[[d + 1]]]]]];
   lift[d_, cc_] := Module[{v = ConstantArray[0, d + 1]}, v[[NP[[d + 1]]]] = cc; v];
   syzMat[t_] := Module[{cols = {}, lab = {}}, Do[If[gens[[j, 1]] <= t, Do[AppendTo[cols, mulMono[gens[[j, 1]], mu] . gens[[j, 2]]]; AppendTo[lab, {j, mu}], {mu, mons[t - gens[[j, 1]]]}]], {j, ng}]; {cols, lab}];
   Do[Module[{vars = {}, eqs = {}, f, cols, lab, syz, sig, term},
     f[j_] := If[qd[gens[[j, 1]] + sh] > 0, Table[cf[j, i], {i, qd[gens[[j, 1]] + sh]}], {}];
     Do[vars = Join[vars, f[j]], {j, ng}];
     If[vars === {}, Continue[]];
     term[j_, mu_, deg_] := If[f[j] === {}, 0, quot[deg, mulMono[gens[[j, 1]] + sh, mu] . lift[gens[[j, 1]] + sh, f[j]]]];
     (* syzygies of every degree t with t + sh <= Dtop *)
     Do[{cols, lab} = syzMat[t]; syz = If[cols === {}, {}, nullE[Transpose[cols]]];
      Do[eqs = Join[eqs, Sum[If[ztE[sv[[m]]], 0, sv[[m]] term[lab[[m, 1]], lab[[m, 2]], t + sh]], {m, Length[lab]}]], {sv, syz}], {t, Min[gens[[All, 1]]], Dtop - sh}];
     (* equivariance under the generators i and c6: phi(T_g g_j) = T_g phi(g_j) *)
     Do[If[0 <= gens[[j, 1]] + sh <= Dtop, {cols, lab} = syzMat[gens[[j, 1]]]; sig = solveE[Transpose[cols], TT[[gens[[j, 1]] + 1, gi[g]]] . gens[[j, 2]]];
       If[sig === $Failed, Print["  equivariance: T_g g_j not in the span of the generator multiples"]; Abort[]];
       eqs = Join[eqs, Sum[If[ztE[sig[[m]]], 0, sig[[m]] term[lab[[m, 1]], lab[[m, 2]], gens[[j, 1]] + sh]], {m, Length[lab]}] - quot[gens[[j, 1]] + sh, TT[[gens[[j, 1]] + sh + 1, gi[g]]] . lift[gens[[j, 1]] + sh, f[j]]]]], {g, {qi, c6}}, {j, ng}];
     eqs = DeleteCases[Expand[Flatten[eqs]], 0];
     Module[{dim}, dim = If[eqs === {}, Length[vars], Length[vars] - rkE[Normal[CoefficientArrays[eqs, vars]][[2]]]]; res = Join[res, ConstantArray[-sh, dim]]]], {sh, -Dmax, 11}];
   res];
gensPoly[b_, rk_: rkE] := Flatten[Table[Together[polyOf[d, #]] & /@ minGens[b, rk][[d + 1]], {d, 0, Dmax}]];
viIso = Table[VofI[p[[3]]], {p, iso}]; twIso = Table[tangentWeights[p[[3]]], {p, iso}];
viFam = VofI[famBN]; twFam = tangentWeights[famBN];
viCurve = Table[VofI[p[[3]]], {p, onCurve}]; twCurve = Table[tangentWeights[p[[3]]], {p, onCurve}];
Do[Print["  isolated cluster ", i, ": generators ", gensPoly[iso[[i, 3]]], ";  V(I) = ", Table[{irrNames[[v[[2]]]], "degree " <> ToString[v[[1]]], v[[3]]}, {v, viIso[[i]]}], ";  tangent weights/nu ", twIso[[i]]], {i, Length[iso]}];
Print["  the family (t1 = 3/7): generators ", gensPoly[famBN], ";  V(I) = ", Table[{irrNames[[v[[2]]]], "degree " <> ToString[v[[1]]], v[[3]]}, {v, viFam}], ";  tangent weights/nu ", twFam];
Print["  family generators with the parameter: ", gensPoly[famB, rkT]];
Do[Print["  isolated solution on the closure of the family: generators ", gensPoly[onCurve[[i, 3]]], ";  V(I) = ", Table[{irrNames[[v[[2]]]], v[[1]]}, {v, viCurve[[i]]}], ";  tangent weights/nu ", twCurve[[i]]], {i, Length[onCurve]}];
chk["every cluster has a two-dimensional tangent space Hom_R(I, R/I)^G", And @@ (Length[#] == 2 & /@ Join[twIso, {twFam}])];
chk["the family has V(I) = 3 (the trivalent node, C = E_3) and tangent weights {0, 2 nu} (a point of a pointwise fixed curve with normal weight 2 nu)",
  Union[viFam[[All, 2]]] === {7} && Sort[twFam] === {0, 2}];
(* identification: V(I) -> the curves through the point (nodeChar: E_k carries irrep nodeChar[[k]]) -> the point of e6lg-fix.m *)
curvesOf[vi_] := Sort[Flatten[Position[nodeChar, #] & /@ Union[vi[[All, 2]]]]];
labelOf[vi_] := Module[{cv = curvesOf[vi]}, Which[cv === {1, 2}, 1, cv === {1}, 2, cv === {4, 5}, 3, cv === {5}, 4, cv === {6}, 5, True, 0]];
labels = labelOf /@ viIso;
Print["  identification (convention A): isolated clusters -> ", Table[If[labels[[i]] == 0, "?", ptNames[[labels[[i]]]]], {i, 5}]];
chk["the five isolated clusters are E1&E2 (V = 1' + 2'), p1 (1'), E4&E5 (1'' + 2''), p5 (1''), p6 (2), one each (Ito-Nakamura)", Sort[labels] === {1, 2, 3, 4, 5}];
chk["the tangent weights of the clusters equal the fixed-point weights of e6lg-fix.m at the identified points: (4,-2), (-4,6), (4,-2), (-4,6), (-2,4) in units of nu (the rules (W1), (W2) confirmed by the Hilbert scheme)",
  Sort[labels] === {1, 2, 3, 4, 5} && And @@ Table[Sort[twIso[[i]]] === Sort[Cancel[weights[[labels[[i]]]]/nu]], {i, 5}]];
(* Ito-Nakamura as an independent test of the closure computation: an isolated chart solution lies on C = E_3 iff 3 is a summand of V(I) *)
chk["the closure test and Ito-Nakamura agree: 3 is a summand of V(I) exactly for the isolated chart solutions on the closure of the family, and those have the weights {0, 2} of a point of C",
  (And @@ Table[MemberQ[v[[All, 2]], 7], {v, viCurve}]) && (And @@ Table[! MemberQ[v[[All, 2]], 7], {v, viIso}]) && And @@ Table[Sort[tw] === {0, 2}, {tw, twCurve}]];
Print["  the chart points on C (Schubert cells of dimension 0 inside the curve): ", Length[onCurve], "; their V(I): ", Table[irrNames[[Union[v[[All, 2]]]]], {v, viCurve}]];
ctrl["the family with its degree-8 part removed fails the regular-representation check", Module[{b = famBN}, b[[9]] = {}; ! charQ[b]]];
If[Sort[labels] =!= {1, 2, 3, 4, 5}, Print["FAIL  the isolated clusters could not be identified with the five fixed points: cannot continue to the K-theory"]; Print["SOME CHECKS FAILED"]; Exit[1]];

(* ============================== S7  K-theory: the tautological bundles and the McKay matrix ============================== *)
section["S7  fixed-point data of R_rho, [R_rho] in the basis (O(phi_k), O_Z), the McKay matrix and the McKay isometry"];
degList[pat_, a_] := Flatten[Table[ConstantArray[k[[1]], pat[k]], {k, Select[Keys[pat], #[[2]] == a && pat[#] > 0 &]}]];
restrict[pat_, a_] := Total[q^-degList[pat, a]];
patAt = Table[iso[[First[First[Position[labels, p]]], 2, 1]], {p, 5}];                     (* the pattern of the cluster at the point p (convention A) *)
chAt = Table[restrict[patAt[[p]], a], {p, 5}, {a, 7}];
(* the Plucker degree of the subbundle t1 -> span(rows) of the trivial bundle over P^1 *)
bundleDeg[rows_] := Module[{M, mins, g}, If[Length[rows] == 0, Return[0]];
   M = rrefT[rows][[1]]; If[Length[M] == 0, Return[0]];
   M = Cancel[Together[(# (PolynomialLCM @@ (Denominator /@ Together[#]))) & /@ M]];
   mins = DeleteCases[Expand[Flatten[Minors[M, Length[M]]]], 0]; If[mins === {}, Return[0]];
   g = PolynomialGCD[Sequence @@ mins, Extension -> Automatic];
   Max[Exponent[Cancel[#/g], t1] & /@ mins]];
famKer = fam[[1, 2, 4]];
cDeg = Table[If[msD[[d + 1, a]] == 0 || famKer[[d + 1, a]] === {} || Lookup[famPat, Key[{d, a}], 0] == 0, 0, bundleDeg[famKer[[d + 1, a]]]], {d, 0, 11}, {a, 7}];
chRankC = Table[restrict[famPat, a], {a, 7}]; chDegC = Table[Sum[q^-d cDeg[[d + 1, a]], {d, 0, 11}], {a, 7}];
Print["  R_rho at the points (rows ", ptNames, "; columns ", irrNames, "): ", chAt];
Print["  R_rho on C: rank parts ", chRankC, ";  degree parts ", chDegC, ";  nonzero Plucker degrees {d, alpha, deg}: ", Select[Flatten[Table[{d, irrNames[[a]], cDeg[[d + 1, a]]}, {d, 0, 11}, {a, 7}], 1], #[[3]] != 0 &]];
chk["every fibre of R_rho has rank dim rho (at the five points and on C), and only the trivial representation sits in degree 0",
  And @@ Flatten[Table[(chAt[[p, a]] /. q -> 1) == dims[[a]], {p, 5}, {a, 7}]] && And @@ Table[(chRankC[[a]] /. q -> 1) == dims[[a]], {a, 7}] && And @@ Table[Lookup[patAt[[p]], Key[{0, 1}], 0] == 1, {p, 5}]];
chk["deg(R_rho|_C) = delta_{rho, 3}: the tautological bundle of the trivalent node has degree one on C = E_3, all others are trivial", Table[chDegC[[a]] /. q -> 1, {a, 7}] === {0, 0, 0, 0, 0, 0, 1}];
(* localisation solve: sum_k c_k O(phi_k) + c_7 O_Z = R_rho at the five points and on C (rank and degree parts) *)
solveK[chP_, rk_, dg_] := Module[{rows, rhs, sol},
   rows = Join[Table[Table[q^kAt[[p, k]], {k, 7}], {p, 5}], {Table[q^kC[[k, 1]], {k, 7}]}, {Table[kC[[k, 2]] q^kC[[k, 1]], {k, 7}]}];
   rhs = Join[chP, {rk, dg}]; sol = LinearSolve[rows, rhs]; Map[Together, sol]];
MK = Transpose[Table[solveK[chAt[[All, a]], chRankC[[a]], chDegC[[a]]], {a, 7}]];                  (* rows (O(phi_1..6), O_Z), columns rho *)
laurentQ[e_] := PolynomialQ[Expand[e q^40], q];
chk["[R_rho] in the basis (O(phi_1),...,O(phi_6), O_Z): all 49 coefficients are Laurent polynomials in q (convention A)", And @@ Flatten[Map[laurentQ, MK, {2}]]];
detMK = Factor[Det[MK]];
Print["  M_K (rows O(phi_1..6), O_Z; columns rho = ", irrNames, "): "]; Do[Print["    ", MK[[r]]], {r, 7}];
Print["  det M_K = ", detMK];
chk["det M_K is a unit +-q^m of Z[q, q^-1]: M_K is in GL_7(Z[q, q^-1])", MatchQ[detMK, 1 | -1 | q^_. | -q^_.]];
nodeOf[a_] := Module[{p = Position[nodeChar, a]}, If[p === {}, 0, p[[1, 1]]]];
chk["classical limit q -> 1 (GSV): c_1(R_rho) = phi_rho, i.e. the O(phi_k)-coefficients become delta_{k, node(rho)}, the O_Z-coefficient dim rho - 1; R_1 = O_Z",
  And @@ Table[Table[MK[[k, a]] /. q -> 1, {k, 6}] === Table[If[nodeOf[a] == k, 1, 0], {k, 6}] && (MK[[7, a]] /. q -> 1) == If[a == 1, 1, dims[[a]] - 1], {a, 7}]];
isoRes[M_] := Map[Together, Transpose[M /. q -> 1/q] . chiZ . M - chiX, {2}];
chk["the McKay isometry M_K(1/q)^T chi_Z M_K(q) = chi_X holds exactly as rational functions of q (convention A)", And @@ Flatten[Map[# === 0 &, isoRes[MK], {2}]]];
ctrl["with the O(phi_3) coefficient of [R_3] multiplied by q the isometry fails", Module[{M = MK}, M[[3, 7]] = q M[[3, 7]]; ! (And @@ Flatten[Map[# === 0 &, isoRes[M], {2}]])]];
(* convention B: the diagram flip E1 <-> E5, E2 <-> E4 (the contragredient action / the other labelling of the mirror) *)
flipP = {3, 4, 1, 2, 5};
MKB = Transpose[Table[solveK[chAt[[flipP, a]], chRankC[[a]], chDegC[[a]]], {a, 7}]];
chk["convention B (the clusters relabelled by the diagram flip) also gives a Laurent M_K satisfying the McKay isometry (the flip is a symmetry of chi_Z and chi_X)",
  And @@ Flatten[Map[laurentQ, MKB, {2}]] && And @@ Flatten[Map[# === 0 &, isoRes[MKB], {2}]]];
chk["conventions A and B differ (the identity of Part K2 decides between them)", MK =!= MKB];
Print["  M_K in convention B: "]; Do[Print["    ", MKB[[r]]], {r, 7}];

Global`pkgPut[{"MK" -> MK, "MKB" -> MKB, "chAt" -> chAt, "chRankC" -> chRankC, "chDegC" -> chDegC, "labels" -> labels, "ptNames" -> ptNames, "irrNames" -> irrNames,
   "isoGens" -> Table[gensPoly[iso[[i, 3]]], {i, 5}], "isoV" -> Table[Table[{irrNames[[v[[2]]]], v[[1]], v[[3]]}, {v, viIso[[i]]}], {i, 5}], "isoWeights" -> twIso,
   "famGens" -> gensPoly[famB, rkT], "famV" -> Table[{irrNames[[v[[2]]]], v[[1]], v[[3]]}, {v, viFam}], "famWeights" -> twFam, "famPluecker" -> Select[Flatten[Table[{d, irrNames[[a]], cDeg[[d + 1, a]]}, {d, 0, 11}, {a, 7}], 1], #[[3]] != 0 &],
   "curvePointsV" -> Table[Table[{irrNames[[v[[2]]]], v[[1]]}, {v, viCurve[[i]]}], {i, Length[onCurve]}], "nPatterns" -> Length[patterns], "nRaw" -> Length[raw],
   "note" -> "E6 clusters (Part K1). MK: rows (O(phi_1..6), O_Z), columns rho = (1, 1', 1'', 2, 2', 2'', 3): [R_rho] = sum_k MK[[k, rho]] [O(phi_k)] + MK[[7, rho]] [O_Z]; convention A = direct action of 2T on (x, y) with the Ito-Nakamura labelling (cluster with V(I) = 1' + 2' at E1&E2 etc.), convention B = the diagram flip (E1 <-> E5, E2 <-> E4). chAt[[p, rho]] = fibre character sum q^-degree at the point p (convention A), chRankC/chDegC = the rank and degree parts of R_rho|_C in K(C) = Z[q^+-1] + Z[q^+-1](L - 1). q = Exp[2 Pi I nu/z]."},
  dataDir <> "/e6lg-clusters.m"];
Print["  written ", dataDir, "/e6lg-clusters.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
