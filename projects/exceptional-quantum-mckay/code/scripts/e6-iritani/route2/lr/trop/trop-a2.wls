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
(* trop-a2.wls -- agent trop, step A2: the seven canonical coordinates at large radius, exactly.
   From the Levi form (trop-a1): in the model frame (the branch of the family through X' = X continued above the C level) the fibre is
     node 3 :  E_3 (Z + Q3 s2e s2f s1g/(Q1 Q5 Z)) = Y_3(X') - E_3 G3,        G3 = grade >= 2 part of S_3
     arm 12 :  mu^3 - E_1 s1e mu^2 + E_1^2 s2e mu - E_3 Z = 0   (mu = e^{<omega,X'>}, omega = omega_1, omega_1 - alpha_1, omega_1 - alpha_1 - alpha_2)
     arm 45 :  the same with E_5, s1f, s2f;   arm 6: nu^2 - E_6 s1g nu + E_3 Z = 0 (nu = e^{<theta,X'>}, e^{<theta - alpha_6,X'>})
   with the symmetric functions PINNED by the equations i != 3:  E_1 s1e = Y_1 - E_1 G1(Z), E_1^2 s2e = Y_2 - E_2 G2(Z), ... (G = grade >= 1 parts,
   carrying only Z^{<= 0}).  Dropping the G's gives the CHARACTER FORM of the critical values:
     C (labels 3, 1)  :  Lambda = Y_3 -+ 2 sqrt(Y_2 Y_4 Y_6)
     p6 (label 2)     :  Lambda = Y_3 - Y_6^2/4
     arm 12 (2'', 1''):  discA2(Y_1, Y_2, Y_3 - Lambda) = 0     (small root E1^E2, large root p1)
     arm 45 (2', 1')  :  discA2(Y_5, Y_4, Y_3 - Lambda) = 0     (small root E4^E5, large root p5)
   A2.1  exact: the product of these factors has degree 7 in Lambda and leading coefficient 2916 (= c7 of the Weyl discriminant D).
   A2.2  exact: the leading monomials u = kappa_p lambda*_p (1 + ...) and the first corrections, as series (general Q and along d).
   A2.3  the tropical error orders of the character form along d (valuations of the dropped terms G at each corner).
   A2.4  numerical: the tracked critical values (route2-track.m, 40 digits) at t = 5, 10, 15, 20 against the leading monomial, the monomial with
         its first correction, and the character form; the residual exponents; controls. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/trop/trop-lib.wl"];
Print["trop-a2.wls   ", DateString[]];
lv = Global`pkgGet[trDir <> "/data/trop-levi.m"]; LF = lv["leviForm"];
S1Q = Table[Expand[SofQz[i] /. Thread[ZZ -> 1]], {i, 6}];            (* S_i(Q, 1) = Y_i/E_i *)
labels = {"2", "2''", "2'", "1", "1'", "1''", "3"};                   (* the order of route2-track.m *)
corner = <|"3" -> "C-", "1" -> "C+", "2''" -> "E1^E2", "1''" -> "p1", "2'" -> "E4^E5", "1'" -> "p5", "2" -> "p6"|>;
(* kappa_p = e^{<kv_p, X>} = e^{(1/2) <lambda_p, X>}, kv in root coordinates *)
kv = <|"3" -> fw[[3]], "1" -> fw[[3]], "2''" -> fw[[3]] + UnitVector[6, 2], "1''" -> fw[[3]] + 2 UnitVector[6, 1] + UnitVector[6, 2],
   "2'" -> fw[[3]] + UnitVector[6, 4], "1'" -> fw[[3]] + UnitVector[6, 4] + 2 UnitVector[6, 5], "2" -> fw[[3]] + UnitVector[6, 6]|>;
chk["kappa exponents: omega_3 + alpha_2 = 2 omega_2 - omega_1, omega_3 + 2 alpha_1 + alpha_2 = 3 omega_1, omega_3 + alpha_4 = 2 omega_4 - omega_5, omega_3 + alpha_4 + 2 alpha_5 = 3 omega_5, omega_3 + alpha_6 = 2 omega_6",
  {kv["2''"], kv["1''"], kv["2'"], kv["1'"], kv["2"]} == {2 fw[[2]] - fw[[1]], 3 fw[[1]], 2 fw[[4]] - fw[[5]], 3 fw[[5]], 2 fw[[6]]}];
Print["  levels <kv_p, d> (d = ", ddLR, "): ", Table[l -> kv[l] . ddLR, {l, labels}]];

section["A2.1  the Levi discriminant: degree 7, leading coefficient 2916"];
Module[{y = Array[yy, 6], L, prod, cl},
  prod = ((y[[3]] - L)^2 - 4 y[[2]] y[[4]] y[[6]]) (y[[6]]^2 - 4 (y[[3]] - L)) discA2[y[[1]], y[[2]], y[[3]] - L] discA2[y[[5]], y[[4]], y[[3]] - L];
  cl = CoefficientList[Expand[prod], L];
  Print["  degree in Lambda: ", Length[cl] - 1, ";  leading coefficient: ", Last[cl]];
  chk["the product of the Levi discriminants is a polynomial of degree 7 in Lambda with leading coefficient 2916 = 4 x 27^2 (c7 of D)", Length[cl] - 1 == 7 && Last[cl] == 2916];
  ctrl["the node-3 factor alone with 4 -> 1 in the p6 factor gives 729 (the check sees the constants)", Last[CoefficientList[Expand[prod /. (y[[6]]^2 - 4 (y[[3]] - L)) -> (y[[6]]^2 - (y[[3]] - L))], L]] == 729]];
(* the exact identity kappa_p^h: E-ratios *)
chk["E_3^2 Q_3 = E_2 E_4 E_6, E_1^3 Q_1^2 Q_2 = E_3, E_1^2 Q_1 = E_2, E_6^2 Q_6 = E_3 (as exponents: exact identities of weights)",
  2 fw[[3]] - UnitVector[6, 3] == fw[[2]] + fw[[4]] + fw[[6]] && 3 fw[[1]] - 2 UnitVector[6, 1] - UnitVector[6, 2] == fw[[3]] &&
   2 fw[[1]] - UnitVector[6, 1] == fw[[2]] && 2 fw[[6]] - UnitVector[6, 6] == fw[[3]]];

section["A2.2  the character-form roots in normalised form ell = Lambda/E_3, and their expansions"];
(* exact closed forms: arm12 small/large root of discA2(a, b, c) in c: c = (9ab - 2a^3 +- 2 (a^2 - 3b)^{3/2})/27 *)
cSmall[a_, b_] := (9 a b - 2 a^3 + 2 (a^2 - 3 b)^(3/2))/27;
cLarge[a_, b_] := (9 a b - 2 a^3 - 2 (a^2 - 3 b)^(3/2))/27;
chk["discA2(a, b, cSmall) = discA2(a, b, cLarge) = 0 identically", Simplify[{discA2[a, b, cSmall[a, b]], discA2[a, b, cLarge[a, b]]}, a > 0 && b > 0] === {0, 0}];
(* ell_p as functions of the Q's (normalised by E_3): *)
ellChar = <|
   "3" -> S1Q[[3]] - 2 r3 Sqrt[S1Q[[2]] S1Q[[4]] S1Q[[6]]],           (* r3 = sqrt(Q3) = e^{-x_3/2} *)
   "1" -> S1Q[[3]] + 2 r3 Sqrt[S1Q[[2]] S1Q[[4]] S1Q[[6]]],
   "2" -> S1Q[[3]] - S1Q[[6]]^2/(4 Qv[6]),
   "2''" -> S1Q[[3]] - cSmall[S1Q[[1]], Qv[1] S1Q[[2]]]/(Qv[1]^2 Qv[2]),
   "1''" -> S1Q[[3]] - cLarge[S1Q[[1]], Qv[1] S1Q[[2]]]/(Qv[1]^2 Qv[2]),
   "2'" -> S1Q[[3]] - cSmall[S1Q[[5]], Qv[5] S1Q[[4]]]/(Qv[5]^2 Qv[4]),
   "1'" -> S1Q[[3]] - cLarge[S1Q[[5]], Qv[5] S1Q[[4]]]/(Qv[5]^2 Qv[4])|>;
(* the normalised leading constants: ell_p/(kappa_p/E_3) -> lambda*_p ; kappa_p/E_3 = Q^{-(kv_p - omega_3)} *)
kapOverE3[l_] := Times @@ (QQ^(-(kv[l] - fw[[3]])));
lamStar = <|"3" -> (1 - r3)^2, "1" -> (1 + r3)^2, "2" -> -1/4, "2''" -> -1/4, "1''" -> 4/27, "2'" -> -1/4, "1'" -> 4/27|>;
(* general expansion: Q_k -> eta Q_k (r3 -> sqrt(eta) r3); the relative correction u/(kappa lamStar) - 1 through order eta^2;
   firstOrder = its LOWEST non-vanishing order (eta^{1/2}, eta, eta^{3/2} or eta^2) *)
etaSer = Association[Table[l -> Module[{ex},
      ex = ellChar[l]/(kapOverE3[l] lamStar[l]) /. {Qv[k_] :> eta Qv[k]} /. {r3 -> Sqrt[eta] r3} /. {Qv[3] -> r3^2};
      Expand[Normal[Series[ex, {eta, 0, 2}]] - 1]], {l, labels}]];
etaCoef[l_, p_] := Simplify[Coefficient[etaSer[l], eta, p]];
firstOrder = Association[Table[l -> Module[{cs = Table[{p, etaCoef[l, p]}, {p, {0, 1/2, 1, 3/2, 2}}], nz},
      nz = Select[cs, #[[2]] =!= 0 &];
      If[nz === {}, 0, eta^nz[[1, 1]] nz[[1, 2]]]], {l, labels}]];
Do[Print["  ", l, " (", corner[l], "):  u/(kappa lambda*) = 1 + ", InputForm[firstOrder[l]], "  + (higher order)"], {l, labels}];
chk["the zeroth order is lambda*_p for all seven (the leading constants are exact)", AllTrue[labels, etaCoef[#, 0] === 0 &]];
(* along d: Q_k = w^{marks_k} delta^{dd_k} (delta = e^{-t}), r3 = W^3 delta^{1/2} (W = e^{i pi/24}); the expansion in eps = delta^{1/2} *)
Wc = Exp[I Pi/24];
alongD[l_, nEps_] := Module[{ex},
   ex = ellChar[l]/(kapOverE3[l] lamStar[l]) /. {r3 -> Wc^3 eps} /. {Qv[k_] :> Wc^(2 marks[[k]]) eps^(2 ddLR[[k]])};
   Series[ex, {eps, 0, nEps}]];
dSer = Association[Table[l -> alongD[l, 6], {l, labels}]];
Do[Print["  along d, ", l, ": u/(kappa lambda*) = ", InputForm[N[Normal[dSer[l]], 6]], "  (eps = e^{-t/2})"], {l, labels}];

section["A2.3  tropical error orders of the character form along d (valuations of the dropped terms)"];
(* pinned sizes: s1e ~ 1, s2e ~ Q1, s1f ~ 1, s2f ~ Q5, s1g ~ 1;  Z at the corner ~ delta^{-L}, L = level - 38 (C: Z ~ sqrt(Q3), L = -1/2) *)
Lcorner = <|"3" -> -1/2, "1" -> -1/2, "2''" -> 1, "2'" -> 2, "1''" -> 3, "2" -> 4, "1'" -> 8|>;
valTerm[term_, L_] := Module[{ex = term /. {Qv[k_] :> dl^(ddLR[[k]]) cQ[k]} /. {s1e -> a1, s2e -> dl a2, s1f -> a3, s2f -> dl^3 a4, s1g -> a5, Zv -> dl^(-L) a6}},
   Min[Exponent[#, dl, Min] & /@ (List @@ Expand[ex + zz0] /. zz0 -> 0 // DeleteCases[#, 0] &)]];
valPart[form_, L_, gmin_] := Module[{parts = Table[Coefficient[form, gradeTag, g], {g, gmin, Exponent[form, gradeTag]}]},
   Min[valTerm[#, L] & /@ DeleteCases[parts, 0]]];
(* relative error contributions: arm 12 uses S_1, S_2 (grade >= 1 over grade-0 scale 1), node 3 uses S_3 grade >= 1 over Z (arm corners)
   or grade >= 2 over the splitting sqrt(Q3) (C corners); arm 45 uses S_4, S_5; arm 6 uses S_6 *)
predErr = Association[Table[l -> Module[{L = Lcorner[l], vs},
      vs = Which[
        MemberQ[{"2''", "1''"}, l], {valPart[LF[[1]], L, 1], valPart[LF[[2]], L, 1], valPart[LF[[3]], L, 1] + L},
        MemberQ[{"2'", "1'"}, l], {valPart[LF[[5]], L, 1], valPart[LF[[4]], L, 1], valPart[LF[[3]], L, 1] + L},
        l == "2", {valPart[LF[[6]], L, 1], valPart[LF[[3]], L, 1] + L},
        True, {valPart[LF[[3]], L, 2] - 1/2, valPart[LF[[2]], L, 1] + 1/2, valPart[LF[[4]], L, 1] + 1/2, valPart[LF[[6]], L, 1] + 1/2}];
      <|"parts" -> vs, "min" -> Min[vs]|>], {l, labels}]];
Do[Print["  ", l, " (", corner[l], ", Z ~ delta^", -Lcorner[l], "): dropped-term valuations (relative) ", predErr[l]["parts"], "  -> character-form error O(delta^", predErr[l]["min"], ")"], {l, labels}];

section["A2.4  the tracked critical values against the formulas (t = 5, 10, 15, 20)"];
trk = Global`pkgGet[Global`pkgSP <> "/route2/track/route2-track.m"];
smp = "samples" /. trk;
tList = {5, 10, 15, 20};
res = Table[Module[{s = First[Select[smp, #[[1]] == tt &]], p = 80, x, Y, E, Q, uT, out},
    x = xOf[tt, p]; Y = Yof[x]; E = Eof[x]; Q = QofX[x];
    uT = AssociationThread[labels -> s[[2]]];
    out = Table[Module[{kap = Exp[kv[l] . x], lead, first, char, sub},
       sub = Join[Thread[QQ -> Q], {r3 -> Exp[-x[[3]]/2]}];
       lead = kap (lamStar[l] /. sub);
       first = lead (1 + (firstOrder[l] /. eta -> 1 /. sub));
       char = E[[3]] (ellChar[l] /. sub);
       l -> <|"lead" -> Abs[uT[l]/lead - 1], "first" -> Abs[uT[l]/first - 1], "char" -> Abs[uT[l]/char - 1],
         "Y3norm" -> Abs[uT[l]/(lead Y[[3]]/E[[3]]) - 1], "argLead" -> Arg[lead], "uT" -> uT[l]|>], {l, labels}];
    tt -> Association[out]], {tt, tList}];
res = Association[res];
Do[Print["  t = ", tt, ":"];
  Do[Module[{r = res[tt][l]}, Print["    ", StringPadRight[l, 4], StringPadRight[corner[l], 7], " |u/lead - 1| = ", sfE[r["lead"]], ";  with first correction ", sfE[r["first"]],
      ";  character form ", sfE[r["char"]], ";  (Y_3 instead of E_3 in lead: ", sfE[r["Y3norm"]], ")"]], {l, labels}], {tt, tList}];
(* observed exponents between t = 15 and 20 (units of t, i.e. delta-exponents) *)
noise = 10^-37;
obsExp[l_, key_] := If[res[20][l][key] < noise || res[15][l][key] < noise, "noise", N[Log[res[20][l][key]/res[15][l][key]]/(-5), 4]];
Print["  observed delta-exponents (from t = 15 -> 20): lead / first / char:"];
Do[Print["    ", StringPadRight[l, 4], obsExp[l, "lead"], "  ", obsExp[l, "first"], "  ", obsExp[l, "char"], "   (predicted char error exponent >= ", predErr[l]["min"], ")"], {l, labels}];
chk["leading constants and phases: |u/(kappa lambda*) - 1| < 10^-6 at t = 20 for all seven (kappa = e^{<kv, X>} with xi included)", AllTrue[labels, res[20][#]["lead"] < 10^-6 &]];
chk["the first correction improves every case by a factor >= 10 at t = 10 and 15 and >= 10^3 at t = 20 (or reaches the 40-digit noise)",
  AllTrue[Flatten[Table[{tt, l}, {tt, {10, 15, 20}}, {l, labels}], 1],
   (res[#[[1]]][#[[2]]]["first"] < If[#[[1]] == 20, 10^-3, 10^-1] res[#[[1]]][#[[2]]]["lead"] || res[#[[1]]][#[[2]]]["first"] < noise) &]];
(* run 2 (after run 1, logs/trop-a2-run1.log): run 1 checked "character form at least as accurate as the first-order monomial" for all seven; it FAILED
   for the C pair (char 4.3e-18 against first 1.5e-22 at t = 20), in agreement with A2.3's prediction O(delta^2) for the C character form (the Z-independent
   grade-1 terms of Y_3, e.g. Q3 Q2 E_3, enter Y_3 - 2 sqrt(Y2 Y4 Y6) but cancel in Y_3(X) - Y_3(X')), while the monomial with its first correction is
   O(delta^{5/2}).  The check is now restricted to the five arm corners (where A2.3 predicts the character form to be the finer one); the C pair is
   tested by the exponent check below.  Run 1's control on the wrong sign of the C square root had an auxiliary condition (label 1's residual < 1e-20)
   that is false by the same O(delta^2); it is replaced by the comparison of the two signs. *)
chk["arm corners: the character form is at least as accurate as the first-order monomial at t = 10, 15, 20 (or at the noise level)",
  AllTrue[Flatten[Table[{tt, l}, {tt, {10, 15, 20}}, {l, {"2", "2''", "2'", "1'", "1''"}}], 1], (res[#[[1]]][#[[2]]]["char"] <= 10 res[#[[1]]][#[[2]]]["first"] || res[#[[1]]][#[[2]]]["char"] < noise) &]];
chk["the character-form residual decays at least at the predicted rate between t = 15 and 20 (observed exponent >= predicted - 1/4, or noise)",
  AllTrue[labels, (res[20][#]["char"] < noise || obsExp[#, "char"] >= predErr[#]["min"] - 1/4) &]];
ctrl["swapping the constants -1/4 <-> 4/27 misses by O(1)", AllTrue[{"2''", "1''"}, Abs[res[20][#]["uT"]/(Exp[kv[#] . xOf[20, 80]] (lamStar[#] /. {-1/4 -> 4/27, 4/27 -> -1/4})) - 1] > 1/2 &]];
ctrl["the C pair with the wrong sign of the square root (u_3 against Y_3 + 2 sqrt(Y2 Y4 Y6)) misses by more than 10^6 times the right-sign residual",
   Abs[res[20]["3"]["uT"]/(Module[{x = xOf[20, 80]}, Eof[x][[3]] (ellChar["1"] /. Join[Thread[QQ -> QofX[x]], {r3 -> Exp[-x[[3]]/2]}])]) - 1] > 10^6 res[20]["3"]["char"]];
ctrl["kappa without xi (t d only) misses the phases", Abs[res[20]["2"]["uT"]/(Exp[kv["2"] . (20 ddLR)] (-1/4)) - 1] > 1/10];
Global`pkgPut[<|"note" -> "agent trop, trop-a2: character forms (ell = Lambda/E_3 in terms of S_i(Q,1) = Y_i/E_i and r3 = e^{-x_3/2}), kappa exponents kv (root coordinates), lambda*, first-order corrections (general Q), series along d (eps = e^{-t/2}), predicted error valuations, residuals.",
   "labels" -> labels, "corner" -> corner, "kv" -> kv, "lamStar" -> lamStar, "ellChar" -> ellChar, "firstOrder" -> (firstOrder /. eta -> 1),
   "seriesAlongD" -> Map[Normal, dSer], "predErr" -> predErr, "residuals" -> res|>, trDir <> "/data/trop-a2.m"];
Print["  wrote data/trop-a2.m"];
summaryExit[];
