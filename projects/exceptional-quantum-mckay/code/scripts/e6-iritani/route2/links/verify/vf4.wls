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
(* vf4.wls -- agent verify, link F4: the tracker's polynomial IS item 4's Weyl discriminant, re-derived with my own code.
   T(Lambda; t) := sum_m Lambda^m sum_{|M| <= K_m} B_{m,M} e^{M t},  B_{m,-M} := conj(B_{m,M})   (the tracker's reading, vt-core.wl)
   D(Lambda; t) := P(Y_1, Y_2, Y_3 - Lambda, Y_4, Y_5, Y_6)(X(t)),  X(t) = xi + t d, <alpha_k, xi> = -2 pi i marks_k/24, <alpha_k, d> = dd_k,
   P = coefcert's exact Disc polynomial (Disc(Y(X)) = prod_beta (1 - e^beta), the cited certificate).
   F1  pins; the exact B are conjugation-symmetric; every tracker ball contains its exact B (interval arithmetic, 150-digit cos/sin
       enclosures: a method different from F4's sqrt-radical one).
   F2  normalisation: a_7 = 2916, D(Lambda; 0) = 2916 (Lambda - 2)^4 (Lambda + 2)^3, P's only y_3^7 term is -2916 y_3^7.
   F3  P-INDEPENDENT: a_0(t) = prod over the 72 roots of (1 - e^{<beta, X(t)>}) exactly in Z[zeta_24][e^{+-t}] (at Lambda = 0 the point
       X' = X(t) itself is in the fibre, so the constant term of the true discriminant is Delta(X(t))).
   F4  FULL IDENTITY T = D by my own multi-modular proof: own exponent bound E, own coordinate bound, my own primes (p = 1 mod 72,
       just below 2^26: none of F4's), evaluation points q = 7 + 3j, all 24 embeddings of zeta_72, Lambda = 0..7; Vandermonde in Lambda, q
       and the 24 embeddings + CRT => every coordinate of every coefficient of T - D vanishes.
   F5  evidence only (not a proof): P(Y(X)) = Delta(X) at two further exact rational torus points.
   Controls must be detected. *)
t00 = AbsoluteTime[];
SP = Global`pkgSP <> "/";
TV = SP <> "route2/vtrack/final/trule/tracker-v3/"; OUT = SP <> "route2/links/verify/";
npass = 0; nfail = 0; nctl = 0; nctlDet = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]; TrueQ[ok]);
ctl[name_, detected_, info_: ""] := (nctl++; If[TrueQ[detected], nctlDet++; Print["CONTROL detected:     ", name, "  ", info], nfail++; Print["FAIL CONTROL NOT detected: ", name, "  ", info]]);
tm[] := ToString[Round[AbsoluteTime[] - t00, 0.1]] <> " s";
ts[x_] := ToString[x, InputForm];
sha[f_] := FileHash[f, "SHA256", All, "HexString"];

(* ---------------- inputs and own E6 data ---------------- *)
fCoef = TV <> "data/e6-coef.m"; fEx = TV <> "coefcert/data/e6-coef-exact.m"; fDisc = TV <> "coefcert/data/e6-disc-exact.m";
chk["F1 pins: e6-coef.m 894ab358, e6-coef-exact.m 2c62a7e9, e6-disc-exact.m 7518f301",
  StringTake[sha[fCoef], 8] === "894ab358" && StringTake[sha[fEx], 8] === "2c62a7e9" && StringTake[sha[fDisc], 8] === "7518f301"];
trk = Global`pkgGet[fCoef]; ex = Global`pkgGet[fEx]; ds = Global`pkgGet[fDisc];
K = ex["K"]; Bex = ex["B"]; trB = trk["B"]; S = ds["S"]; cc = ds["c"];
gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"]; cart = "Cart" /. gd;
reflR[b_, j_] := b - (cart . b)[[j]] UnitVector[6, j];
orbitOf[v0_] := Module[{seen = {v0}, front = {v0}, new},
   While[front =!= {}, new = Complement[Union[Flatten[Table[reflR[#, j] & /@ front, {j, 6}], 1]], seen]; seen = Union[seen, new]; front = new]; seen];
roots = orbitOf[UnitVector[6, 1]]; pos = Select[roots, AllTrue[#, # >= 0 &] &]; marks = First[MaximalBy[pos, Total]];
fw = Inverse[cart]; orbs = orbitOf /@ fw; dd = {1, 1, 1, 2, 3, 4};
chk["F1 own E6 data: 72 roots, marks (1,2,3,2,1,2), orbit sizes (27,216,720,216,27,72); the line xi = -2 pi i marks/24, d = (1,1,1,2,3,4) (x-coordinates) as in e6-def.wl",
  Length[roots] == 72 && marks === {1, 2, 3, 2, 1, 2} && Length /@ orbs === {27, 216, 720, 216, 27, 72}];
chk["F1 data shapes: K = (284,246,208,169,129,88,46,0); exact B has 2K+1 entries (M = -K..K) of 8 integers; tracker B has K+1 balls (M = 0..K)",
  K === {284, 246, 208, 169, 129, 88, 46, 0} && (Length /@ Bex) === 2 K + 1 && (Length /@ trB) === K + 1 && trk["K"] === K && trk["deg"] === 7];

(* ---------------- F1: conjugation symmetry and ball containment ---------------- *)
phi24 = y^8 - y^4 + 1;
toP[v_] := v . y^Range[0, 7];
red24[p_] := PolynomialRemainder[Expand[p], phi24, y];
conjP[v_] := red24[v . y^(24 - Range[0, 7])];
symOK = AllTrue[Range[0, 7], Function[m, AllTrue[Range[1, K[[m + 1]]], red24[toP[Bex[[m + 1, K[[m + 1]] + 1 - #]]] - conjP[Bex[[m + 1, K[[m + 1]] + 1 + #]]]] === 0 &]]];
chk["F1 the exact coefficients satisfy B_{m,-M} = conj(B_{m,M}) in Z[zeta_24] (so the tracker's B_0 + sum (B_M e^{Mt} + conj(B_M) e^{-Mt}) is the exact Laurent polynomial for every complex t)", symOK];
chk["F1 B_{m,0} is real (= its conjugate)", AllTrue[Range[0, 7], red24[toP[Bex[[# + 1, K[[# + 1]] + 1]]] - conjP[Bex[[# + 1, K[[# + 1]] + 1]]]] === 0 &]];
rlo[x_] := Rationalize[N[x, 160], 0] - 10^-145; rhi[x_] := Rationalize[N[x, 160], 0] + 10^-145;
exI[x_] := If[MatchQ[x, _Integer | _Rational], Interval[{x, x}], Interval[{rlo[x], rhi[x]}]];   (* exact where cos, sin are rational (radius-0 balls) *)
cosI = Table[exI[Cos[Pi l/12]], {l, 0, 7}]; sinI = Table[exI[Sin[Pi l/12]], {l, 0, 7}];
inBall[v_, ball_] := Module[{re = v . cosI, im = v . sinI, c = ball[[1]], r = ball[[2]]}, Max[(re - Re[c])^2 + (im - Im[c])^2] <= r^2];
ballRes = Table[inBall[Bex[[m + 1, K[[m + 1]] + 1 + M]], trB[[m + 1, M + 1]]], {m, 0, 7}, {M, 0, K[[m + 1]]}];
chk["F1 every one of the 1178 tracker balls (M >= 0) contains its exact B_{m,M} (rigorous interval enclosures of cos, sin(pi l/12))",
  And @@ Flatten[ballRes] && Length[Flatten[ballRes]] == 1178, ToString[Count[Flatten[ballRes], False]] <> " outside " <> ToString[({#[[1]] - 1, #[[2]] - 1} &) /@ Position[ballRes, False]] <> " (m, M)"];
Module[{v = Bex[[4, K[[4]] + 1 + 50]]}, v[[1]] += 1; ctl["F1-c B_{3,50} with its first coordinate + 1 lies outside its ball", ! inBall[v, trB[[4, 51]]]]];
Print["  (", tm[], ")"];

(* ---------------- F2: normalisation ---------------- *)
chk["F2 a_7 = 2916: K_7 = 0, exact B_{7,0} = 2916, tracker ball {2916, 0}", K[[8]] == 0 && Bex[[8]] === {{2916, 0, 0, 0, 0, 0, 0, 0}} && trB[[8]] === {{2916, 0}}];
Module[{a0 = Table[Total[Bex[[m + 1]]], {m, 0, 7}], target = CoefficientList[2916 (L - 2)^4 (L + 2)^3, L]},
  chk["F2 D(Lambda; 0) = sum_M B_{m,M} = 2916 (Lambda - 2)^4 (Lambda + 2)^3 exactly (the clusters at -+2)", a0 === (PadRight[{#}, 8] & /@ target), ts[a0[[All, 1]]]]];
chk["F2 P: largest exponent of y_3 is 7, attained only by y_3^7 with coefficient -2916 (so the Lambda^7 coefficient of P(y - Lambda e_3) is 2916)",
  Max[S[[All, 3]]] == 7 && Select[Transpose[{S, cc}], #[[1, 3]] == 7 &] === {{{0, 0, 7, 0, 0, 0}, -2916}}];

(* ---------------- F3: a_0(t) = Delta(X(t)), P-independent ---------------- *)
(* e^{<beta, X(t)>} = zeta_24^{-beta.marks} w^{beta.dd}, w = e^t *)
Module[{prod = 1, coefsDelta, ok},
  Do[prod = red24[Expand[prod (1 - y^Mod[-(b . marks), 24] w^(b . dd))]], {b, roots}];
  prod = Expand[prod w^284];
  coefsDelta = Table[CoefficientList[Coefficient[prod, w, M + 284], y], {M, -284, 284}];
  ok = AllTrue[Range[-284, 284], PadRight[coefsDelta[[# + 285]], 8] === Bex[[1, # + 285]] &] && Exponent[prod, w] <= 568;
  chk["F3 P-INDEPENDENT: a_0(t) = prod_beta (1 - e^{<beta, X(t)>}) exactly, all 569 coefficients w^-284 .. w^284 in Z[zeta_24]", ok];
  Module[{p2 = 1}, Do[p2 = red24[Expand[p2 (1 - y^Mod[+(b . marks), 24] w^(b . dd))]], {b, roots}]; p2 = Expand[p2 w^284];
   ctl["F3-c xi conjugated (marks -> -marks) changes a_0", AnyTrue[Range[-284, 284], PadRight[CoefficientList[Coefficient[p2, w, # + 284], y], 8] =!= Bex[[1, # + 285]] &]]];
  Module[{p3 = 1}, Do[p3 = red24[Expand[p3 (1 - y^Mod[-(b . marks), 24] w^(b . {1, 1, 1, 2, 4, 3}))]], {b, roots}]; p3 = Expand[p3 w^300];
   ctl["F3-c d with its last two entries swapped changes a_0", AnyTrue[Range[-284, 284], PadRight[CoefficientList[Coefficient[p3, w, # + 300], y], 8] =!= Bex[[1, # + 285]] &]]]];
Print["  (", tm[], ")"];

(* ---------------- F4: the full identity, own multi-modular proof ---------------- *)
eC = Table[-3 (orbs[[i]] . marks), {i, 6}];                         (* e^{<c, xi>} = zeta_72^{eC} *)
fC = Table[3 (orbs[[i]] . dd), {i, 6}];                             (* e^{t <c, d>} = q^{fC}, q = e^{t/3} *)
chk["F4 exponents on the line are integers (zeta_72 and q = e^{t/3})", AllTrue[Flatten[{eC, fC}], IntegerQ]];
Fi = Max[Abs[#]] & /@ fC;
Edisc = Max[Table[If[cc[[s]] == 0, 0, S[[s]] . Fi], {s, Length[S]}]]; Etrk = 3 Max[K]; Eq = Max[Edisc, Etrk];
Print["  q-exponent bounds: Disc side ", Edisc, ", tracker side ", Etrk, ";  E = ", Eq, ";  F_i = ", Fi];
(* coordinates of zeta_72^k mod Phi_72 *)
phi72 = Cyclotomic[72, x];
zcoord[k_] := CoefficientList[PolynomialRemainder[x^k, phi72, x], x];
kap = Max[Table[Max[Abs[zcoord[k]]], {k, 0, 71}]];
chk["F4 every zeta_72^k (k = 0..71) has power-basis coordinates in {-1, 0, 1}", kap == 1];
osz = Length /@ orbs;
BndP = Table[Sum[If[S[[s, 3]] >= m && cc[[s]] != 0, Abs[cc[[s]]] Binomial[S[[s, 3]], m] osz[[3]]^(S[[s, 3]] - m) Times @@ (osz[[{1, 2, 4, 5, 6}]]^S[[s, {1, 2, 4, 5, 6}]]), 0], {s, Length[S]}], {m, 0, 7}];
(* tracker side, exactly: coordinates of B_{m,M} (M >= 0: b_l at zeta_72^{3l}) and of conj(B_{m,M}) (zeta_72^{-3l} reduced) *)
BndB = Max[Table[Max[Abs[Bex[[m + 1, K[[m + 1]] + 1 + M]]]], {m, 0, 7}, {M, 0, K[[m + 1]]}],
   Table[Max[Abs[Total[MapThread[#1 PadRight[zcoord[Mod[-3 #2, 72]], 24] &, {Bex[[m + 1, K[[m + 1]] + 1 + M]], Range[0, 7]}]]]], {m, 0, 7}, {M, 1, K[[m + 1]]}]];
Bnd = Max[BndP] + BndB;
Print["  coordinate bounds: log2 max BndP = ", N[Log2[Max[BndP]], 6], ", BndB = ", BndB, ";  log2(2 Bnd + 1) = ", N[Log2[2 Bnd + 1], 6]];
primes = Module[{l = {}, p = 2^26}, While[(Times @@ l) <= 2 Bnd + 1, p = p - 1; While[! (PrimeQ[p] && Mod[p, 72] == 1), p--]; AppendTo[l, p]]; l];
f4primes = {16777153, 16776937, 16776289, 16776217, 16775497};
Nq = 2 Eq + 1; qs = 7 + 3 Range[0, Nq - 1];
chk["F4 my primes: p = 1 mod 72, below 2^26, none of F4's, product > 2 Bnd + 1; the " <> ToString[Nq] <> " points q = 7 + 3j are distinct and nonzero mod every p",
  AllTrue[primes, PrimeQ[#] && Mod[#, 72] == 1 && # < 2^26 &] && Intersection[primes, f4primes] === {} && (Times @@ primes) > 2 Bnd + 1 && Max[qs] < Min[primes],
  ts[primes] <> ", log2(product) = " <> ToString[N[Log2[Times @@ primes], 6]]];
units = Select[Range[1, 71], GCD[#, 72] == 1 &];
(* one prime: returns the mismatch count and diagnostics; options for the controls *)
(* power table: rows = points qv, columns = exponents lo, lo + step, .., (n entries) *)
powTab[qv_, lo_, step_, n_, p_] := Module[{st = PowerMod[#, step, p] & /@ qv}, Transpose[NestList[Mod[# st, p] &, PowerMod[#, lo, p] & /@ qv, n - 1]]];
evalPrime[p_, opt_: <||>] := Module[{g, GU, Fmax, Qtab, Q3tab, NP, Yv, pw, Cs, aT, mis = 0, nz = 0, distinct, lamSlot, lamSign, eCx, fCx, tScale, Bx, ccx,
    useQ = Lookup[opt, "nq", Nq], qv, polyC},
   g = PowerMod[PrimitiveRoot[p], (p - 1)/72, p];
   If[! (PowerMod[g, 72, p] == 1 && PowerMod[g, 36, p] != 1 && PowerMod[g, 24, p] != 1), Print["g has not order 72"]; Abort[]];
   GU = Table[PowerMod[g, Mod[u k, 72], p], {u, units}, {k, 0, 71}];               (* psi_u(zeta_72^k) = g^{u k} *)
   lamSlot = Lookup[opt, "slot", 3]; lamSign = Lookup[opt, "lamSign", 1]; eCx = Lookup[opt, "eC", eC]; fCx = Lookup[opt, "fC", fC];
   tScale = Lookup[opt, "tScale", 3]; Bx = Lookup[opt, "B", Bex]; ccx = Lookup[opt, "c", cc];
   qv = Take[qs, useQ];
   Fmax = Max[Abs[Flatten[fCx]]];
   Qtab = powTab[qv, -Fmax, 1, 2 Fmax + 1, p];                                    (* q^f, f = -Fmax..Fmax *)
   (* Y_i at all points (u-major, q-minor) *)
   Yv = Table[Flatten[Table[Module[{wv = ConstantArray[0, 2 Fmax + 1]},
         Do[wv[[fCx[[i, c]] + Fmax + 1]] += GU[[ui, Mod[eCx[[i, c]], 72] + 1]], {c, Length[orbs[[i]]]}];
         Mod[Qtab . Mod[wv, p], p]], {ui, Length[units]}]], {i, 6}];
   NP = Length[Yv[[1]]];
   (* P = sum_a y_3^a C_a(y_1, y_2, y_4, y_5, y_6) at all points, the Lambda slot at node slot *)
   polyC[yy_] := Module[{pw = Table[NestList[Mod[# yy[[i]], p] &, ConstantArray[1, NP], Max[S[[All, i]]]], {i, 6}], C0 = Table[ConstantArray[0, NP], {8}]},
     Do[If[ccx[[s]] != 0, Module[{n = S[[s]]},
        C0[[n[[3]] + 1]] = Mod[C0[[n[[3]] + 1]] + Mod[ccx[[s]], p] Mod[Mod[Mod[Mod[pw[[1, n[[1]] + 1]] pw[[2, n[[2]] + 1]], p] pw[[4, n[[4]] + 1]], p] pw[[5, n[[5]] + 1]], p] pw[[6, n[[6]] + 1]], p], p]]], {s, Length[S]}];
     C0];
   If[lamSlot == 3, Cs = polyC[Yv]];
   (* tracker side: a_m at all points, B_{m,M} for M >= 0 and conj(B_{m,|M|}) for M < 0 (the tracker's reading) *)
   Q3tab = powTab[qv, -tScale Max[K], tScale, 2 Max[K] + 1, p];                    (* q^{tScale M}, M = -Kmax..Kmax *)
   aT = Table[Flatten[Table[Module[{Km = K[[m + 1]], Bpos = Mod[Bx[[m + 1, K[[m + 1]] + 1 ;; K[[m + 1]] + 1 + K[[m + 1]]]], p], gv, gc, pv, cvv, cv},
        gv = GU[[ui, Mod[3 Range[0, 7], 72] + 1]]; gc = GU[[ui, Mod[-3 Range[0, 7], 72] + 1]];
        pv = Mod[Bpos . gv, p]; cvv = Mod[Bpos . gc, p];                              (* M = 0..Km and their conjugates *)
        cv = Join[Reverse[Rest[cvv]], pv];                                             (* M = -Km..Km *)
        Mod[Q3tab[[All, Max[K] + 1 - Km ;; Max[K] + 1 + Km]] . cv, p]], {ui, Length[units]}]], {m, 0, 7}];
   Do[Module[{acc, vT},
      If[lamSlot == 3,
       Module[{y3 = Mod[Yv[[3]] - lamSign lam, p]}, acc = Cs[[8]]; Do[acc = Mod[acc y3 + Cs[[a + 1]], p], {a, 6, 0, -1}]],
       Module[{yy = Yv, C2}, yy[[lamSlot]] = Mod[Yv[[lamSlot]] - lam, p]; C2 = polyC[yy]; acc = C2[[8]]; Do[acc = Mod[acc Yv[[3]] + C2[[a + 1]], p], {a, 6, 0, -1}]]];
      vT = Mod[Sum[If[m == 0, 1, PowerMod[lam, m, p]] aT[[m + 1]], {m, 0, 7}], p];
      mis += Count[Mod[vT - acc, p], _?(# != 0 &)]; nz += Count[acc, _?(# != 0 &)];
      If[lam == 1, distinct = Length[Union[acc]]]], {lam, 0, 7}];
   <|"p" -> p, "values" -> 8 NP, "mismatch" -> mis, "nonzero" -> nz, "distinct" -> distinct|>];
res = Table[Module[{r = evalPrime[p]}, Print["  p = ", p, ": ", r["values"], " values, mismatches ", r["mismatch"], ", nonzero ", r["nonzero"], ", distinct at Lambda = 1: ", r["distinct"], "  (", tm[], ")"]; r], {p, primes}];
chk["F4 for every prime: 0 mismatches in 8 x 24 x " <> ToString[Nq] <> " values (at least 99.9% nonzero, many distinct: non-vacuous) => T - D = 0 coordinatewise (Vandermonde in Lambda, q, the 24 embeddings; CRT with |coord| <= Bnd)",
  AllTrue[res, #["mismatch"] == 0 && #["nonzero"] == #["values"] &]];
(* controls at the first prime on 60 points *)
p1 = primes[[1]]; copt = <|"nq" -> 60|>;
ctlRun[name_, o_] := Module[{r = evalPrime[p1, Join[copt, o]]}, ctl[name, r["mismatch"] > 0, ToString[r["mismatch"]] <> " mismatches of " <> ToString[r["values"]]]];
ctlRun["F4-c Lambda -> -Lambda", <|"lamSign" -> -1|>];
ctlRun["F4-c the Lambda slot at node 6", <|"slot" -> 6|>];
ctlRun["F4-c the Lambda slot at node 1", <|"slot" -> 1|>];
ctlRun["F4-c xi conjugated", <|"eC" -> -eC|>];
ctlRun["F4-c xi doubled (marks/12)", <|"eC" -> 2 eC|>];
ctlRun["F4-c d with dd5, dd6 swapped", <|"fC" -> Table[3 (orbs[[i]] . {1, 1, 1, 2, 4, 3}), {i, 6}]|>];
ctlRun["F4-c the tracker's e^{Mt} read as q^M (t scale)", <|"tScale" -> 1|>];
Module[{b2 = Bex}, b2[[4, K[[4]] + 1 + 50, 1]] += 1; ctlRun["F4-c B_{3,50} + 1", <|"B" -> b2|>]];
Module[{c2 = cc, s0 = First[Flatten[Position[S, {2, 2, 2, 2, 2, 2}]]]}, c2[[s0]] += 1; ctlRun["F4-c the Disc coefficient of Y^(2,..,2) + 1", <|"c" -> c2|>]];
Module[{r = evalPrime[p1, Join[copt, <|"eC" -> -eC, "fC" -> -fC|>]]},
  chk["F4 orientation X -> -X (Q_k = e^{+x_k}) leaves D unchanged (Disc is sigma-symmetric, sigma fixes node 3): predicted 0 mismatches", r["mismatch"] == 0, ToString[r["mismatch"]]]];
Print["  (", tm[], ")"];

(* ---------------- F5: evidence only ---------------- *)
evid[wv_] := Module[{Yr, Pv, Dv},
   Yr = Table[Total[Times @@ (wv^(cart . #)) & /@ orbs[[i]]], {i, 6}];
   Pv = Sum[If[cc[[s]] == 0, 0, cc[[s]] Times @@ (Yr^S[[s]])], {s, Length[S]}];
   Dv = Times @@ (1 - Times @@ (wv^(cart . #)) & /@ roots);
   {Pv == Dv, Dv != 0}];
e1 = evid[{3/2, -2/5, 7/3, 5/4, -3, 2/7}]; e2 = evid[{-5/3, 4, 1/6, -7/2, 3/5, 9/4}];
Print["  EVIDENCE (not a proof; F4 relies on the cited exact-disc certificate): P(Y(X)) = Delta(X) at two exact rational torus points (fundamental-weight coordinates): ", {e1, e2}];

Global`pkgPut[<|"primes" -> primes, "Bnd" -> Bnd, "E" -> Eq, "res" -> res, "evidence" -> {e1, e2}|>, OUT <> "data/vf4.m"];
Print[""]; Print["SUMMARY vf4: ", npass, " PASS, ", nfail, " FAIL; controls detected ", nctlDet, " of ", nctl, "  (", tm[], ")"];
