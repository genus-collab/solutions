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
(* f4-b.wls -- agent F4, part B: the EXACT proof (multi-modular, with rigorous bounds) of the identity of polynomials in (Lambda, q)
       D_trk(Lambda; t) = Disc(Y_1(X(t)), Y_2(X(t)), Y_3(X(t)) - Lambda, Y_4(X(t)), Y_5(X(t)), Y_6(X(t))),   q = e^{t/3},
   where
     D_trk = sum_m a_m Lambda^m, a_m(t) = B_{m,0} + sum_{M=1}^{K_m} (B_{m,M} e^{Mt} + conj(B_{m,M}) e^{-Mt})   (the tracker's formula,
             vt-core.wl / e6-coef.m note), with the EXACT B_{m,M}, M >= 0, of coefcert/data/e6-coef-exact.m (inside the tracker's balls: f4-a A10);
     Disc  = sum_{n in S} c_n y^n of coefcert/data/e6-disc-exact.m (the polynomial with Disc(Y(X)) = prod_beta (1 - e^beta));
     Y_i(X(t)) = sum_{c in W omega_i} e^{<c, X(t)>} with ITEM 4's orbits (trop-lib orbs) and ITEM 4's line x(t) = xiX + t ddLR, i.e.
             e^{<c, X(t)>} = zeta72^e_c q^f_c, e_c = 72 <c, xiX>/(2 pi i), f_c = 3 <c, ddLR> (f4EF, from item 4's own variables).
   The substitution y_3 -> Y_3 - Lambda is applied LITERALLY (Disc evaluated at the shifted point); no binomial formula is used.
   ARGUMENT.  G(Lambda, q) := D_trk - Disc(...) = sum_{m=0}^{7} sum_{|e| <= E} phi_{m,e} Lambda^m q^e with phi_{m,e} in Z[zeta72] (Disc has degree
   <= 7 in y_3; E = a priori bound of all q-exponents, both sides).  For a prime p = 1 mod 72 and g in F_p of order 72, the 24 maps
   psi_u : zeta72 -> g^u (u a unit mod 72) are ring maps Z[zeta72] -> F_p.  If psi_u(G)(Lambda_l, q_j) = 0 mod p for Lambda_l = 0..7 and
   N = 2E + 1 distinct q_j in F_p^*, then (Vandermonde in Lambda, then in q) psi_u(phi_{m,e}) = 0 for all u, m, e, and (Vandermonde in the
   24 distinct g^u) every power-basis coordinate of every phi_{m,e} is 0 mod p.  Every coordinate is bounded by Bnd = max_m BndP_m + BndB
   (BndP_m = sum_n |c_n| binom(n_3, m) prod_i |W omega_i|^(n_i - m delta_{i3}): each expanded term is an integer times a root of unity, whose
   coordinates lie in {-1, 0, 1} (checked); BndB = the largest coordinate on the tracker side), so if the product of the primes exceeds
   2 Bnd + 1 every coordinate is 0 and G = 0 identically: the identity holds for every complex t (q = e^{t/3}) and every Lambda.
   Controls (first prime, 40 points): Lambda -> -Lambda, Lambda in the slot of node 6, d permuted, xi conjugated, the tracker's t read as 3t,
   one B coordinate changed; and the predicted symmetry X -> -X (Disc is sigma-symmetric) must NOT change anything. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/links/F4/f4-lib.wl"];
Print["f4-b.wls   ", DateString[]];
fsec["B0  inputs, exponents, bounds, primes"];
f4CheckHashes[];
f4LoadItem4[];
discE = Global`pkgGet[f4In <> "e6-disc-exact.m"]; Sd = discE["S"]; cd = discE["c"];
exC = Global`pkgGet[f4In <> "e6-coef-exact.m"]; Kl = exC["K"]; Bx = exC["B"];
EF = f4EF[xiX, ddLR];
fchk["B0: every e^{<c, X(t)>} (c in item 4's W omega_i, x(t) = xiX + t ddLR) is zeta72^e q^f with integer e, f (q = e^{t/3})", EF =!= $Failed];
fchk["B0: Disc: integer coefficients, exponent vectors in Z_{>=0}^6, max n_3 = 7, 4679 monomials", VectorQ[cd, IntegerQ] && MatrixQ[Sd, IntegerQ[#] && # >= 0 &] && Max[Sd[[All, 3]]] == 7 && Length[Sd] == 4679];
fchk["B0: exact B: integer coordinates, K = (284, 246, 208, 169, 129, 88, 46, 0), lengths 2 K_m + 1", Kl === {284, 246, 208, 169, 129, 88, 46, 0} && Length /@ Bx === 2 Kl + 1 && AllTrue[Flatten[Bx], IntegerQ]];
fmaxI = Table[Max[Abs[EF[[i, All, 2]]]], {i, 6}];
EqP = Max[Sd . fmaxI]; EqB = 3 Max[Kl]; Eq = Max[EqP, EqB]; Npts = 2 Eq + 1;
Print["  max |q-exponent| over W omega_i: ", fmaxI, ";  a priori |q-exponent| <= ", EqP, " (Disc side), ", EqB, " (tracker side);  points N = ", Npts];
fchk["B0: Phi_72 = x^24 - x^12 + 1 and every zeta72^k (k = 0..71) has power-basis coordinates in {-1, 0, 1}",
  Cyclotomic[72, xx] === xx^24 - xx^12 + 1 && AllTrue[Range[0, 71], SubsetQ[{-1, 0, 1}, cycZ[#]] &]];
orbSz = Length /@ orbs;
BndP = Table[Total[MapThread[If[#2[[3]] >= m, Abs[#1] Binomial[#2[[3]], m] Times @@ (orbSz^(#2 - m UnitVector[6, 3])), 0] &, {cd, Sd}]], {m, 0, 7}];
trkCoord = Flatten[Table[Module[{K = Kl[[m + 1]], b = Bx[[m + 1]]},
     Join[Table[emb24[b[[K + 1 + M]]], {M, 0, K}], Table[conj72[emb24[b[[K + 1 + M]]]], {M, 1, K}]]], {m, 0, 7}]];
BndB = Max[Abs[trkCoord]];
Bnd = Max[BndP] + BndB;
Print["  coordinate bounds: log2 BndP_m = ", N[Log2[BndP], 5], ";  BndB = ", BndB, ";  log2(2 Bnd + 1) = ", N[Log2[2 Bnd + 1], 6]];
primes = {}; Module[{k = Floor[(2^24 - 2)/72]}, While[Times @@ primes <= 2 Bnd + 1, If[PrimeQ[72 k + 1], AppendTo[primes, 72 k + 1]]; k--]];
Print["  primes (p = 1 mod 72, p < 2^24): ", primes, ";  log2 of the product ", N[Log2[Times @@ primes], 6]];
fchk["B0: distinct primes p = 1 mod 72, p < 2^24 (no machine overflow: all dot products < 2^58), product > 2 Bnd + 1, and N + 1 < min p (the points 2..N+1 are distinct and nonzero mod p)",
  DuplicateFreeQ[primes] && AllTrue[primes, PrimeQ[#] && Mod[#, 72] == 1 && # < 2^24 &] && Times @@ primes > 2 Bnd + 1 && Npts + 1 < Min[primes]];
units = Select[Range[71], CoprimeQ[#, 72] &];
fchk["B0: 24 units mod 72", Length[units] == 24];

(* ---------- the Disc side: Disc(Y_1, .., Y_node - sgn Lambda, .., Y_6) at Lambda = 0..7, under the 24 embeddings, at the points qs ---------- *)
pSide[p_, g_, EFv_, qs_, node_, sgn_] := Module[{G = PowerMod[g, Range[0, 71], p], nq = Length[qs], fm, QP, qinv, Yv, mx, Ypow, grp, R, others = Delete[Range[6], node], one},
   one = ConstantArray[1, {24, nq}];
   fm = Max[Abs[Flatten[EFv[[All, All, 2]]]]];
   qinv = PowerMod[qs, -1, p];
   QP = Join[Reverse[Rest[NestList[Mod[# qinv, p] &, ConstantArray[1, nq], fm]]], NestList[Mod[# qs, p] &, ConstantArray[1, nq], fm]];   (* QP[[f + fm + 1]] = q^f *)
   Yv = Table[Module[{fl = Union[EFv[[i, All, 2]]], posOf, Gm},
      posOf = AssociationThread[fl -> Range[Length[fl]]];
      Gm = ConstantArray[0, {24, Length[fl]}];
      Do[Gm[[All, posOf[ef[[2]]]]] += G[[Mod[units ef[[1]], 72] + 1]], {ef, EFv[[i]]}];
      Mod[Mod[Gm, p] . QP[[fl + fm + 1]], p]], {i, 6}];
   mx = Table[Max[Sd[[All, i]]], {i, 6}];
   Ypow = Table[NestList[Mod[# Yv[[i]], p] &, one, mx[[i]]], {i, 6}];
   grp = GroupBy[Transpose[{Sd, cd}], Delete[#[[1]], node] &];
   R = Table[ConstantArray[0, {24, nq}], {mx[[node]] + 1}];
   KeyValueMap[Function[{k, lst}, Module[{pr = one, nf = Insert[k, 0, node]},
      Do[If[nf[[i]] > 0, pr = Mod[pr Ypow[[i, nf[[i]] + 1]], p]], {i, others}];
      Do[R[[e[[1, node]] + 1]] = Mod[R[[e[[1, node]] + 1]] + Mod[e[[2]], p] pr, p], {e, lst}]]], grp];
   Table[Module[{Z = Mod[Yv[[node]] - sgn lam, p], Zp, acc = ConstantArray[0, {24, nq}]},
     Zp = NestList[Mod[# Z, p] &, one, mx[[node]]];
     Do[acc = Mod[acc + R[[j + 1]] Zp[[j + 1]], p], {j, 0, mx[[node]]}];
     acc], {lam, 0, 7}]];
(* ---------- the tracker side: sum_m Lambda^m a_m(q), a_m = B_{m,0} + sum_{M>=1} (B_{m,M} q^{sc M} + conj(B_{m,M}) q^{-sc M}) (sc = 3: e^{Mt} = q^{3M}) ---------- *)
bSide[p_, g_, Bd_, qs_, sc_] := Module[{G = PowerMod[g, Range[0, 71], p], nq = Length[qs], Kmax = Max[Kl], qs3, qi3, QMp, QMn, psi, am},
   qs3 = PowerMod[qs, sc, p]; qi3 = PowerMod[qs3, -1, p];
   QMp = NestList[Mod[# qs3, p] &, ConstantArray[1, nq], Kmax];
   QMn = NestList[Mod[# qi3, p] &, ConstantArray[1, nq], Kmax];
   psi[v_] := Mod[Table[Total[v G[[Mod[u Range[0, 23], 72] + 1]]], {u, units}], p];
   am = Table[Module[{K = Kl[[m + 1]], b = Bd[[m + 1]], Pp, Pn},
      Pp = Transpose[Table[psi[emb24[b[[K + 1 + M]]]], {M, 0, K}]];
      If[K == 0, Mod[Pp . QMp[[1 ;; 1]], p],
       Pn = Transpose[Table[psi[conj72[emb24[b[[K + 1 + M]]]]], {M, 1, K}]];
       Mod[Mod[Pp . QMp[[1 ;; K + 1]], p] + Mod[Pn . QMn[[2 ;; K + 1]], p], p]]], {m, 0, 7}];
   Table[Mod[Sum[If[m == 0, 1, lam^m] am[[m + 1]], {m, 0, 7}], p], {lam, 0, 7}]];
gOf[p_] := Module[{g = PowerMod[PrimitiveRoot[p], (p - 1)/72, p]}, If[PowerMod[g, 72, p] == 1 && PowerMod[g, 36, p] != 1 && PowerMod[g, 24, p] != 1, g, $Failed]];
mismatch[a_, b_, p_] := Total[Table[Total[Unitize[Mod[a[[l]] - b[[l]], p]], 2], {l, Length[a]}]];

fsec["B1  the identity modulo every prime (" <> ToString[Length[primes]] <> " primes, " <> ToString[Npts] <> " points, 24 embeddings, Lambda = 0..7)"];
qsAll = Range[2, Npts + 1];
perPrime = {};
Do[Module[{p = primes[[ip]], g, dp, db, mm, t1 = AbsoluteTime[], nz, nd},
   g = gOf[p];
   If[g === $Failed, fchk["B1: element of order 72 mod " <> ToString[p], False]; Continue[]];
   dp = pSide[p, g, EF, qsAll, 3, 1];
   db = bSide[p, g, Bx, qsAll, 3];
   mm = mismatch[dp, db, p];
   nz = Total[Table[Total[Unitize[db[[l]]], 2], {l, 8}]]; nd = Length[Union[Flatten[db[[2]]]]];
   AppendTo[perPrime, <|"p" -> p, "g" -> g, "mismatches" -> mm, "values" -> 8 24 Npts, "nonzero" -> nz, "distinctAtLambda1" -> nd, "sec" -> Round[AbsoluteTime[] - t1, 0.1]|>];
   fchk["B1: p = " <> ToString[p] <> ": D_trk = Disc(Y(X(t)) - Lambda e_3) at all " <> ToString[8 24 Npts] <> " values (Lambda, embedding, point)", mm == 0,
    ToString[mm] <> " mismatches; " <> ToString[nz] <> " nonzero values, " <> ToString[nd] <> " distinct residues at Lambda = 1; " <> ToString[Round[AbsoluteTime[] - t1, 0.1]] <> " s"]],
  {ip, Length[primes]}];
fchk["B1: CONCLUSION: all " <> ToString[Length[primes]] <> " primes agree and their product exceeds 2 Bnd + 1, so G = D_trk - Disc(Y(X(t)) - Lambda e_3) = 0 in Z[zeta72][Lambda, q, 1/q]",
  Length[perPrime] == Length[primes] && AllTrue[perPrime, #["mismatches"] == 0 &] && Times @@ primes > 2 Bnd + 1];

fsec["B2  controls (first prime, 40 points) and the predicted symmetry X -> -X"];
Module[{p = primes[[1]], g, qs = Range[2, 41], ref, dB, k6, EFd, EFx, EFneg},
  g = gOf[p];
  dB = bSide[p, g, Bx, qs, 3];
  fctl["B2: Lambda -> -Lambda (Disc(Y(X) + Lambda e_3))", mismatch[pSide[p, g, EF, qs, 3, -1], dB, p] > 0, mismatch[pSide[p, g, EF, qs, 3, -1], dB, p]];
  fctl["B2: Lambda in the slot of node 6", mismatch[pSide[p, g, EF, qs, 6, 1], dB, p] > 0];
  fctl["B2: Lambda in the slot of node 1", mismatch[pSide[p, g, EF, qs, 1, 1], dB, p] > 0];
  EFd = f4EF[xiX, ddLR[[{1, 2, 3, 4, 6, 5}]]];
  fctl["B2: d permuted (dd5 <-> dd6)", mismatch[pSide[p, g, EFd, qs, 3, 1], dB, p] > 0];
  EFd = f4EF[xiX, ddLR[[{6, 5, 4, 3, 2, 1}]]];
  fctl["B2: d reversed (4, 3, 2, 1, 1, 1)", mismatch[pSide[p, g, EFd, qs, 3, 1], dB, p] > 0];
  EFx = f4EF[-xiX, ddLR];
  fctl["B2: xi conjugated (xiX -> -xiX)", mismatch[pSide[p, g, EFx, qs, 3, 1], dB, p] > 0];
  EFx = f4EF[2 xiX, ddLR];
  fctl["B2: xi doubled (marks/12 instead of marks/24)", mismatch[pSide[p, g, EFx, qs, 3, 1], dB, p] > 0];
  fctl["B2: the tracker's t read as 3t (e^{Mt} = q^M)", mismatch[pSide[p, g, EF, qs, 3, 1], bSide[p, g, Bx, qs, 1], p] > 0];
  k6 = ReplacePart[Bx, {4, 50 + Kl[[4]] + 1, 1} -> Bx[[4, 50 + Kl[[4]] + 1, 1]] + 1];
  fctl["B2: B_{3,50} with its first coordinate + 1", mismatch[pSide[p, g, EF, qs, 3, 1], bSide[p, g, k6, qs, 3], p] > 0];
  (* predicted symmetry: Y_i(-X) = Y_sigma(i)(X), Disc(y_sigma) = Disc(y), sigma fixes node 3: X -> -X (Q_k = e^{+x_k}) must not change D *)
  fchk["B2: Disc is sigma-symmetric exactly: c_{sigma n} = c_n, sigma = (1 5)(2 4) (so D(Lambda; -X) = D(Lambda; X))",
   Module[{as = AssociationThread[Sd -> cd]}, AllTrue[Transpose[{Sd, cd}], Lookup[as, Key[#[[1, {5, 4, 3, 2, 1, 6}]]], Missing[]] === #[[2]] &]]];
  EFneg = f4EF[-xiX, -ddLR];
  fchk["B2: as predicted, X -> -X (xi -> -xi AND d -> -d) leaves D unchanged (first prime, 40 points)", mismatch[pSide[p, g, EFneg, qs, 3, 1], dB, p] == 0]];

fSummary[];
Global`pkgPut[<|"agent" -> "F4", "part" -> "B", "statement" -> "D_trk(Lambda; t) = Disc(Y(X(t)) - Lambda e_3) in Z[zeta72][Lambda, q, 1/q], q = e^{t/3}, item 4's Y and line",
   "primes" -> primes, "log2Product" -> N[Log2[Times @@ primes]], "Bnd" -> Bnd, "log2TwoBndPlus1" -> N[Log2[2 Bnd + 1]], "BndP" -> BndP, "BndB" -> BndB,
   "EqP" -> EqP, "EqB" -> EqB, "points" -> Npts, "perPrime" -> perPrime, "pass" -> fPass, "fail" -> fFail, "controls" -> {fCtlSeen, fCtl}, "date" -> DateString[]|>,
  f4Dir <> "data/f4-b-result.m"];
