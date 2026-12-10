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
(* f4-a.wls -- agent F4, part A: the exact convention links between item 4 and the tracker's coefficient file, and the exact identities
   that do not need the full modular computation (part B, f4-b.wls).  All checks exact (integers, rationals, Z[zeta72], rational intervals).
   A0  hashes of every input.
   A1  group data: the files read by item 4, by the tracker and by coefcert are the same expression (Cartan matrix, marks, roots).
   A2  orbits W omega_i and the 72 roots: item 4 (trop-lib) = coefcert (e6lie), as sets; node 3 is the trivalent node.
   A3  the line: item 4's xiX, ddLR = tracker e6-def.wl (qxi, dd) = item 4's bounds file (Q_k along d) = asym-match.wl's Q_k.
   A4  item 4's variables: E_i Q^(fw_i - c) z^(Cart c) = e^{<c, X'>} (Q_k = e^{-x_k}, z_j = e^{<omega_j, X'-X>}), every orbit weight.
   A5  the Lambda slot: item 4's Lambda = E_3 lambda_C = Y_3(X) - Y_3(X'); u_b = kappa_b lambda_p = E_3 lambda_C for all 7 corners.
   A6  a_0(t) of the tracker = prod over item 4's 72 roots of (1 - e^{<beta, X(t)>}) along item 4's line: all 569 coefficients (exact).
   A7  normalisation: a_7 = 2916; D(Lambda; 0) = 2916 (Lambda-2)^4 (Lambda+2)^3 from the tracker data AND from Disc(Y(xi) - Lambda e_3)
       with item 4's Y (exact in Z[zeta72]).
   A8  the whole polynomial at the real point t = 3 log 2 (q = e^{t/3} = 2): Disc(Y(X(t)) - Lambda e_3) with item 4's Y = the tracker's
       formula a_m = B_{m,0} + sum_{M>=1} (B_{m,M} e^{Mt} + conj(B_{m,M}) e^{-Mt}), at Lambda = 0..7 (exact in Q(zeta72)).
   A9  B_{m,-M} = conj(B_{m,M}) exactly (the tracker stores M >= 0 only).
   A10 every ball of the tracker's e6-coef.m contains the exact B_{m,M} (own rational-interval code).
   A11 Disc(Y(X')) = prod_beta (1 - e^{<beta, X'>}) at three exact rational torus points with item 4's orbits and roots.
   Controls: Lambda -> -Lambda, Lambda in the slot of node 6, d permuted, xi conjugated, t -> 3t, a perturbed B, a perturbed Disc. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/links/F4/f4-lib.wl"];
Print["f4-a.wls   ", DateString[]];

fsec["A0  provenance"];
f4CheckHashes[];

fsec["A1  group data"];
(* coefcert's conventions FIRST (e6lie.wl defines Cm, marks, posRootsFile, Cinv, orbitDL, toRoot); saved under new names *)
Global`pkgGet[f4In <> "e6lie-coefcert.wl"];
ccCart = Cm; ccMarks = marks; ccPos = posRootsFile; ccCinv = Cinv;
ccOrbs = Table[Sort[toRoot /@ orbitDL[UnitVector[6, i]]], {i, 6}];
ccRoots = Sort[toRoot /@ (Union @@ Table[orbitDL[Cm[[j]]], {j, 6}])];
Clear[marks];
(* item 4 *)
f4LoadItem4[];
gdG = Global`pkgGet[f4In <> "e6-group-data-G.m"]; gdT = Global`pkgGet[f4In <> "e6-group-data-tracker.m"]; gdC = Global`pkgGet[f4In <> "data/e6-group-data.m"];
fchk["A1: the group-data files of item 4 (G:/.../scripts/data/e6), the tracker (tracker-v3/data) and coefcert (rigour/coef/data) are the same expression",
  gdG === gdT && gdT === gdC];
fchk["A1: Cartan matrix, marks, positive roots: item 4 (as loaded by trop-lib) = tracker file = coefcert (as loaded by e6lie)",
  Cart === ("Cart" /. gdT) === ccCart && marks === ("marks" /. gdT) === ccMarks && posRoots === ("posRoots" /. gdT) === ccPos, ToString[marks]];

fsec["A2  orbits and roots"];
fchk["A2: item 4's fundamental weights fw = Inverse[Cart] = coefcert's Cinv (rows = root coordinates of omega_i)", fw === ccCinv && fw . Cart === IdentityMatrix[6]];
fchk["A2: item 4's orbit sizes (27, 216, 720, 216, 27, 72)", Length /@ orbs === {27, 216, 720, 216, 27, 72}];
fchk["A2: W omega_i as sets of root-coordinate vectors: item 4 (orbitOf on fw[[i]]) = coefcert (orbitDL of the unit Dynkin label, toRoot), i = 1..6",
  (Sort /@ orbs) === ccOrbs];
fchk["A2: the 72 roots: item 4's roots72 = coefcert's (orbits of the simple roots) = +- posRoots of the group data, no duplicates",
  Sort[roots72] === ccRoots === Sort[Join[posRoots, -posRoots]] && Length[roots72] == 72 && DuplicateFreeQ[roots72]];
fchk["A2: node 3 is the unique trivalent node (three -1 in its Cartan row), omega_3 = (2,4,6,4,2,3), |W omega_3| = 720; the tracker's nu = 3 and coefcert's slot n_3 are this node",
  Select[Range[6], Count[Cart[[#]], -1] == 3 &] === {3} && fw[[3]] === {2, 4, 6, 4, 2, 3} && Length[orbs[[3]]] == 720];
fchk["A2: -W omega_i = W omega_sigma(i), sigma = (1 5)(2 4) (so Y_i(-X) = Y_sigma(i)(X))",
  AllTrue[Range[6], Sort[-orbs[[#]]] === Sort[orbs[[{5, 4, 3, 2, 1, 6}[[#]]]]] &]];

fsec["A3  the line X(t) = xi + t d"];
fchk["A3: item 4 (trop-lib): xiX = -2 pi i marks/24, ddLR = (1,1,1,2,3,4)", xiX === -2 Pi I marks/24 && ddLR === {1, 1, 1, 2, 3, 4}];
Global`pkgGet[f4In <> "e6-def-tracker.wl"]; vg = VTDefGroup[];
fchk["A3: tracker e6-def.wl (dc2c1b61): 2 pi i qxi = xiX, dd = ddLR, nu = 3, same Cartan matrix",
  Simplify[2 Pi I vg["qxi"] - xiX] === {0, 0, 0, 0, 0, 0} && vg["dd"] === ddLR && vg["nu"] === 3 && vg["Cart"] === Cart];
bd5 = Global`pkgGet[f4In <> "asym-bounds-t5.m"];
fchk["A3: item 4's bounds file asym-bounds-t5.m: Q_k along d = e^{-x_k(t)}, x(t) = xiX + t ddLR (k = 1..6, exact)",
  Length[bd5["QalongD"]] == 6 && AllTrue[Range[6], Simplify[(Qv[#] /. bd5["QalongD"]) Exp[xiX[[#]] + tt ddLR[[#]]]] === 1 &]];
fchk["A3: bounds file: r^2 = Q_3 along d (r = e^{i pi/8} e^{-t/2})", Simplify[(rr /. bd5["rAlongD"])^2/(Qv[3] /. bd5["QalongD"])] === 1];
Module[{am = Global`pkgImport[f4R2 <> "lr4/asym/asym-match.wl", "Text"], asm = Global`pkgImport[f4R2 <> "vtrack/final/trule/tracker-v3/vtrack-assemble.wls", "Text"]},
  fchk["A3: asym-match.wl (fe8ccea3) evaluates Q_k = bCis2Pi[marks_k/24] bExpR[-dd_k t] = e^{2 pi i marks_k/24} e^{-dd_k t}, the same as above",
   StringContainsQ[am, "asymQBall[k_, t_] := VTArith`bMul[VTArith`bCis2Pi[marks[[k]]/24], VTArith`bExpR[-ddA[[k]] t]]"] &&
    AllTrue[Range[6], Simplify[Exp[2 Pi I marks[[#]]/24 - ddLR[[#]] tt] Exp[xiX[[#]] + tt ddLR[[#]]]] === 1 &]];
  fchk["A3: the assembler (tracker-v3) sets marks = -24 qxi and ddA = dd from e6-def.wl before calling asymMatch",
   StringContainsQ[asm, "gd = VTDefGroup[]; Global`marks = -24 gd[\"qxi\"]; Global`ddA = gd[\"dd\"];"]]];

fsec["A4  item 4's variables E, Q, z"];
xs = Array[xsym, 6]; lz = Array[lzsym, 6];
Module[{bad = 0, n = 0},
  Do[Module[{c = orbs[[i, j]], tq = termQz[i, orbs[[i, j]]], qe, ze},
     qe = Table[Exponent[tq, Qv[k]], {k, 6}]; ze = Table[Exponent[tq, zv[k]], {k, 6}]; n++;
     If[! (tq === (Times @@ (Array[Qv, 6]^qe)) (Times @@ (Array[zv, 6]^ze)) && Expand[fw[[i]] . xs - qe . xs + ze . lz - c . (xs + Cart . lz)] === 0), bad++]],
   {i, 6}, {j, Length[orbs[[i]]]}];
  fchk["A4: every weight c of every orbit (1278): E_i x termQz = e^{<c, X'>} with E_i = e^{<omega_i, X>}, Q_k = e^{-x_k}, z_j = e^{<omega_j, X'-X>}, x' = x + Cart . log z (exponents equal exactly)",
   bad == 0 && n == 1278, ToString[bad] <> " of " <> ToString[n] <> " differ"]];
fchk["A4: z = 1 is X' = X: item 4's sigma_i = S_i(Q, 1), so Y_i(X) = E_i sigma_i(Q)", sigA === Table[Expand[SofQz[i] /. zv[_] -> 1], {i, 6}]];

fsec["A5  the Lambda slot"];
fchk["A5: item 4's fibre equation S_3(Q, z) = sigma_3 - lambda_C gives Y_3(X') = E_3 S_3 = Y_3(X) - E_3 lambda_C: Lambda := E_3 lambda_C = Y_3(X) - Y_3(X'), the tracker's Lambda (D = Disc(Y(X) - Lambda e_3))",
  Expand[eE3 (sS3 /. sS3 -> sig3 - lamC) - (eE3 sig3 - eE3 lamC)] === 0];
fchk["A5: the bounds file's corner data are item 4's (kv, corner labels)", bd5["kv"] === kvA && bd5["corner"] === cornerOf];
Module[{ok = True},
  Do[Module[{ev = Table[Exponent[scaleQ[cor], Qv[k]], {k, 6}]},
     If[! (scaleQ[cor] === Times @@ (Array[Qv, 6]^ev) && kvA[cor] - ev === fw[[3]]), ok = False]], {cor, Keys[kvA]}];
  fchk["A5: u_b = kappa_b lambda_p with lambda_p = scaleQ_b lambda_C (item 4's A5 identities) equals E_3 lambda_C = Lambda: kv_b - (Q-exponents of scaleQ_b) = omega_3 for all 7 corners",
   ok]];
fchk["A5: the bounds file's level and phase of kappa_b are <kv_b, d> and Im <kv_b, xi> on item 4's line",
  AllTrue[Keys[kvA], bd5["level"][#] === kvA[#] . ddLR && Simplify[I bd5["phase"][#] - kvA[#] . xiX] === 0 &]];

fsec["A6  a_0(t) = prod over the 72 roots of (1 - e^{<beta, X(t)>}) along item 4's line"];
exC = Global`pkgGet[f4In <> "e6-coef-exact.m"]; Kl = exC["K"]; Bx = exC["B"];
a0Assoc[xiv_, ddv_] := Module[{acc = 1, e, f},
   Do[e = 24 (b . xiv)/(2 Pi I); f = b . ddv;
    If[! (IntegerQ[e] && IntegerQ[f] && f != 0), Print["A6: bad root exponent ", {b, e, f}]; Return[$Failed, Module]];
    acc = PolynomialRemainder[Expand[acc - zz^Mod[e, 24] ww^f acc], zz^8 - zz^4 + 1, zz], {b, roots72}];
   acc = Expand[acc];
   Association[Map[{Exponent[#, ww], Exponent[#, zz]} -> (# /. {ww -> 1, zz -> 1}) &, List @@ acc]]];
trkA0 = Association[Flatten[Table[If[Bx[[1, M + Kl[[1]] + 1, j + 1]] != 0, {{M, j} -> Bx[[1, M + Kl[[1]] + 1, j + 1]]}, {}], {M, -Kl[[1]], Kl[[1]]}, {j, 0, 7}]]];
fchk["A6: zz^8 - zz^4 + 1 is Phi_24 (coordinates of e6-coef-exact.m are in zeta24^0..7, zeta24 = e^{i pi/12})", Cyclotomic[24, zz] === zz^8 - zz^4 + 1];
a0Item4 = a0Assoc[xiX, ddLR];
fchk["A6: tracker a_0(t) (all 569 w-coefficients, w = e^t) = prod over item 4's roots72 of (1 - e^{<beta, xiX + t ddLR>}), exact in Z[zeta24][w, 1/w]",
  AssociationQ[a0Item4] && Sort[Normal[a0Item4]] === Sort[Normal[trkA0]], ToString[Length[trkA0]] <> " nonzero integer coordinates, w-exponents " <> ToString[MinMax[Keys[trkA0][[All, 1]]]]];
fctl["A6: d permuted (dd5 <-> dd6) changes a_0", Sort[Normal[a0Assoc[xiX, ddLR[[{1, 2, 3, 4, 6, 5}]]]]] =!= Sort[Normal[trkA0]]];
fctl["A6: xi conjugated (xiX -> -xiX) changes a_0", Sort[Normal[a0Assoc[-xiX, ddLR]]] =!= Sort[Normal[trkA0]]];
fctl["A6: t -> 3t (d -> 3d) changes a_0", Sort[Normal[a0Assoc[xiX, 3 ddLR]]] =!= Sort[Normal[trkA0]]];

fsec["A7  normalisation: a_7 and t = 0"];
discE = Global`pkgGet[f4In <> "e6-disc-exact.m"]; Sd = discE["S"]; cd = discE["c"];
fchk["A7: Disc (e6-disc-exact.m): max n_3 = 7, the only monomial with n_3 = 7 is Y_3^7 with coefficient -2916, so a_7 = (-1)^7 (-2916) = 2916 is constant",
  Max[Sd[[All, 3]]] == 7 && Select[Transpose[{Sd, cd}], #[[1, 3]] == 7 &] === {{{0, 0, 7, 0, 0, 0}, -2916}}];
trkBalls = Global`pkgGet[f4In <> "e6-coef-tracker.m"];
fchk["A7: tracker data: K_7 = 0, exact B_{7,0} = 2916, the tracker's ball for a_7 is {2916, 0}, deg = 7",
  Kl[[8]] == 0 && Bx[[8]] === {{2916, 0, 0, 0, 0, 0, 0, 0}} && trkBalls["B"][[8]] === {{2916, 0}} && trkBalls["deg"] === 7 && trkBalls["K"] === Kl];
target0 = Table[2916 (l - 2)^4 (l + 2)^3, {l, 0, 7}];
fchk["A7: tracker polynomial at t = 0: sum_M B_{m,M} are the coefficients of 2916 (Lambda - 2)^4 (Lambda + 2)^3",
  Table[Total[Bx[[m + 1]]], {m, 0, 7}] === (UnitVector[8, 1] # & /@ CoefficientList[2916 (lam - 2)^4 (lam + 2)^3, lam])];
(* Disc(Y(X) - Lambda e_node) evaluated literally (y_node -> Y_node - sgn Lambda) at the Lambda values lams, in Z[zeta72] coordinates *)
evalPcyc[Yv_, lams_, node_ : 3, sgn_ : 1] := Module[{mx = Table[Max[Sd[[All, i]]], {i, 6}], Ypow, R, grp, others = Delete[Range[6], node]},
   Ypow = Table[NestList[cycMul[#, Yv[[i]]] &, cycOne, mx[[i]]], {i, 6}];
   R = Table[ConstantArray[0, 24], {mx[[node]] + 1}];
   grp = GroupBy[Transpose[{Sd, cd}], Delete[#[[1]], node] &];
   KeyValueMap[Function[{k, lst}, Module[{nf = Insert[k, 0, node], pr = cycOne},
      Do[If[nf[[i]] > 0, pr = cycMul[pr, Ypow[[i, nf[[i]] + 1]]]], {i, others}];
      Do[R[[e[[1, node]] + 1]] += e[[2]] pr, {e, lst}]]], grp];
   Table[Module[{Z = Yv[[node]] - sgn lam cycOne, Zp},
     Zp = NestList[cycMul[#, Z] &, cycOne, mx[[node]]];
     Sum[cycMul[R[[j + 1]], Zp[[j + 1]]], {j, 0, mx[[node]]}]], {lam, lams}]];
fchk["A7: Z[zeta72] arithmetic: zeta^36 = -1, zeta^30 zeta^50 = zeta^8, every zeta^k has coordinates in {-1,0,1}, conj(zeta^5) = zeta^67",
  cycZ[36] === -cycOne && cycMul[cycZ[30], cycZ[50]] === cycZ[8] && AllTrue[Range[0, 71], SubsetQ[{-1, 0, 1}, cycZ[#]] &] && conj72[cycZ[5]] === cycZ[67] &&
   Cyclotomic[72, xx] === xx^24 - xx^12 + 1];
EF0 = f4EF[xiX, ddLR];
Yxi = Table[Total[cycZ[#[[1]]] & /@ EF0[[i]]], {i, 6}];
Print["  item 4's Y_i(xi) in Z[zeta72] coordinates (nonzero entries): ", Table[Select[Transpose[{Range[0, 23], Yxi[[i]]}], #[[2]] != 0 &], {i, 6}]];
v0 = evalPcyc[Yxi, Range[0, 7]];
fchk["A7: item 4's side at t = 0: Disc(Y(xi) - Lambda e_3) = 2916 (Lambda - 2)^4 (Lambda + 2)^3 at Lambda = 0..7 (exact; degree <= 7 in Lambda, so as polynomials)",
  v0 === (# cycOne & /@ target0)];
fctl["A7: Lambda -> -Lambda: Disc(Y(xi) + Lambda e_3) is not 2916 (Lambda-2)^4 (Lambda+2)^3", evalPcyc[Yxi, Range[0, 7], 3, -1] =!= (# cycOne & /@ target0)];
fctl["A7: Lambda in the slot of node 6: Disc(Y(xi) - Lambda e_6) is not 2916 (Lambda-2)^4 (Lambda+2)^3", evalPcyc[Yxi, Range[0, 7], 6, 1] =!= (# cycOne & /@ target0)];

fsec["A8  the whole polynomial at t = 3 log 2 (q = e^{t/3} = 2), exact in Q(zeta72)"];
aTrk[m_, qv_, Bd_] := Module[{K = Kl[[m + 1]], b = Bd[[m + 1]]},
   emb24[b[[K + 1]]] + Sum[qv^(3 M) emb24[b[[K + 1 + M]]] + qv^(-3 M) conj72[emb24[b[[K + 1 + M]]]], {M, 1, K}]];
trkVals[qv_, Bd_] := Module[{am = Table[aTrk[m, qv, Bd], {m, 0, 7}]}, Table[Sum[If[m == 0, 1, l^m] am[[m + 1]], {m, 0, 7}], {l, 0, 7}]];
Yq2 = Table[Total[(2^#[[2]]) cycZ[#[[1]]] & /@ EF0[[i]]], {i, 6}];
vP2 = evalPcyc[Yq2, Range[0, 7]];
vB2 = trkVals[2, Bx];
fchk["A8: at t = 3 log 2: Disc(Y(X(t)) - Lambda e_3) with item 4's Y = the tracker's formula (B_{m,M}, M >= 0, and conj for M < 0), Lambda = 0..7, exact",
  vP2 === vB2, "max |coordinate| of the values: 2^" <> ToString[N[Log2[Max[Abs[Flatten[vB2]]]], 4]]];
fctl["A8: Lambda -> -Lambda breaks it", evalPcyc[Yq2, Range[0, 7], 3, -1] =!= vB2];
fctl["A8: Lambda in the slot of node 6 breaks it", evalPcyc[Yq2, Range[0, 7], 6, 1] =!= vB2];
Module[{EFd = f4EF[xiX, ddLR[[{1, 2, 3, 4, 6, 5}]]], EFx = f4EF[-xiX, ddLR]},
  fctl["A8: d permuted (dd5 <-> dd6) breaks it", evalPcyc[Table[Total[(2^#[[2]]) cycZ[#[[1]]] & /@ EFd[[i]]], {i, 6}], Range[0, 7]] =!= vB2];
  fctl["A8: xi conjugated breaks it", evalPcyc[Table[Total[(2^#[[2]]) cycZ[#[[1]]] & /@ EFx[[i]]], {i, 6}], Range[0, 7]] =!= vB2]];
fctl["A8: the tracker's t read as 3t (e^{Mt} -> q^M instead of q^{3M}) breaks it",
  vP2 =!= Module[{am = Table[Module[{K = Kl[[m + 1]], b = Bx[[m + 1]]}, emb24[b[[K + 1]]] + Sum[2^M emb24[b[[K + 1 + M]]] + 2^(-M) conj72[emb24[b[[K + 1 + M]]]], {M, 1, K}]], {m, 0, 7}]},
    Table[Sum[If[m == 0, 1, l^m] am[[m + 1]], {m, 0, 7}], {l, 0, 7}]]];
fctl["A8: B_{3,50} with its first coordinate + 1 breaks it", vP2 =!= trkVals[2, ReplacePart[Bx, {4, 50 + Kl[[4]] + 1, 1} -> Bx[[4, 50 + Kl[[4]] + 1, 1]] + 1]]];

fsec["A9  conjugation symmetry of the exact coefficients"];
fchk["A9: B_{m,-M} = conj(B_{m,M}) for all m and 0 <= M <= K_m (exact, Z[zeta72] coordinates)",
  AllTrue[Range[0, 7], Function[m, AllTrue[Range[0, Kl[[m + 1]]], conj72[emb24[Bx[[m + 1, Kl[[m + 1]] + 1 + #]]]] === emb24[Bx[[m + 1, Kl[[m + 1]] + 1 - #]]] &]]]];
fchk["A9: conj72 is complex conjugation under zeta72 = e^{2 pi i/72}: conj72(zeta^e) = zeta^(-e), e = 0..71", AllTrue[Range[0, 71], conj72[cycZ[#]] === cycZ[-#] &]];

fsec["A10  the tracker's balls contain the exact coefficients (rational interval arithmetic)"];
kb = 1200;
isq[n_] := Module[{a = Floor[Sqrt[n 4^kb]]}, While[a^2 > n 4^kb, a--]; While[(a + 1)^2 <= n 4^kb, a++]; {a, Interval[{a/2^kb, (a + 1)/2^kb}]}];
{s2, s3, s6} = isq /@ {2, 3, 6};
fchk["A10: sqrt enclosures: a^2 <= n 4^1200 < (a+1)^2 for n = 2, 3, 6 (exact integers)", AllTrue[{{s2, 2}, {s3, 3}, {s6, 6}}, #[[1, 1]]^2 <= #[[2]] 4^kb < (#[[1, 1]] + 1)^2 &]];
cosF[r2_, r3_, r6_] := {1, (r6 + r2)/4, r3/2, r2/2, 1/2, (r6 - r2)/4, 0, -(r6 - r2)/4};
sinF[r2_, r3_, r6_] := {0, (r6 - r2)/4, 1/2, r2/2, r3/2, (r6 + r2)/4, 1, (r6 + r2)/4};
fchk["A10: cos(pi l/12), sin(pi l/12), l = 0..7, equal the radical formulas (exact symbolic)",
  AllTrue[Range[0, 7], FullSimplify[Cos[Pi #/12] - cosF[Sqrt[2], Sqrt[3], Sqrt[6]][[# + 1]]] === 0 && FullSimplify[Sin[Pi #/12] - sinF[Sqrt[2], Sqrt[3], Sqrt[6]][[# + 1]]] === 0 &]];
cosI = cosF[s2[[2]], s3[[2]], s6[[2]]]; sinI = sinF[s2[[2]], s3[[2]], s6[[2]]];
d2I[b8_, cen_] := Module[{re = b8 . cosI, im = b8 . sinI}, (re - Re[cen])^2 + (im - Im[cen])^2];
fchk["A10: tracker ball file: K = exact K_m, M = 0..K_m, exact rational centres and radii", trkBalls["K"] === Kl && Length /@ trkBalls["B"] === Kl + 1 &&
  AllTrue[Flatten[trkBalls["B"], 1], MatchQ[#, {c_, r_} /; (Head[r] === Integer || Head[r] === Rational) && r >= 0 && FreeQ[c, _Real]] &]];
Module[{fails = {}, ctlMiss = {}, ratio = {}},
  Do[Module[{b8 = Bx[[m + 1, Kl[[m + 1]] + 1 + M]], ball = trkBalls["B"][[m + 1, M + 1]], d2},
     d2 = d2I[b8, ball[[1]]];
     If[! (Max[d2] <= ball[[2]]^2), AppendTo[fails, {m, M}]];
     If[ball[[2]] > 0, AppendTo[ratio, Sqrt[N[Max[d2], 30]]/ball[[2]]]];
     If[! (Min[d2I[b8 + UnitVector[8, 1], ball[[1]]]] > ball[[2]]^2), AppendTo[ctlMiss, {m, M}]]], {m, 0, 7}, {M, 0, Kl[[m + 1]]}];
  fchk["A10: every one of the 1178 balls of e6-coef.m contains the exact B_{m,M} (|B - centre|^2 <= radius^2 in exact interval arithmetic)", fails === {},
   "failures " <> ToString[Take[fails, UpTo[5]]] <> "; max |B - centre|/radius <= " <> ToString[ScientificForm[Max[ratio], 3]]];
  fctl["A10: B_{m,M} with its first coordinate + 1 is excluded from its ball, for all 1178 balls", ctlMiss === {}, ToString[Length[ctlMiss]] <> " not excluded"]];

fsec["A11  Disc(Y(X')) = prod_beta (1 - e^{<beta, X'>}) at exact rational torus points (item 4's orbits and roots)"];
(* V_j = e^{<omega_j, X'>}; for a weight c (root coordinates), e^{<c, X'>} = prod_j V_j^{(Cart . c)_j} (Dynkin labels) *)
YofV[V_] := Table[Total[Times @@ (V^(Cart . #)) & /@ orbs[[i]]], {i, 6}];
DelV[V_] := Times @@ ((1 - Times @@ (V^(Cart . #))) & /@ roots72);
PofY[Yv_, cc_] := Total[MapThread[#1 Times @@ (Yv^#2) &, {cc, Sd}]];
i22 = First[FirstPosition[Sd, ConstantArray[2, 6]]];
Do[Module[{V = pt, Yv, dv, pv},
   Yv = YofV[V]; dv = DelV[V]; pv = PofY[Yv, cd];
   fchk["A11: at V = " <> ToString[InputForm[V]] <> ": Disc(Y(X')) = Delta(X') exactly (Delta != 0, all Y_i != 0)", AllTrue[Yv, # != 0 &] && dv != 0 && pv === dv,
    "Delta has " <> ToString[IntegerLength[Numerator[dv]]] <> "-digit numerator"];
   (* Disc with the coefficient of Y^(2,..,2) changed by 1 is pv + prod Y_i^2 *)
   fctl["A11: at this point Disc with the coefficient of Y^(2,..,2) changed by 1 differs from Delta", pv + Times @@ (Yv^2) =!= dv]],
  {pt, {{2, 3, 5/2, 1/3, 7/2, 2/7}, {3/2, -2, 5, 4/3, -1/2, 3}, {-3, 1/5, 2/3, 7, 5/4, -2}}}];

fSummary[];
Global`pkgPut[<|"agent" -> "F4", "part" -> "A", "pass" -> fPass, "fail" -> fFail, "controls" -> {fCtlSeen, fCtl}, "date" -> DateString[],
   "a0Coefficients" -> Length[trkA0], "Yxi" -> Yxi|>, f4Dir <> "data/f4-a-result.m"];
