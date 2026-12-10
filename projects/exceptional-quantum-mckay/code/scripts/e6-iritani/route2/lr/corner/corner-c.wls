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
(* corner-c.wls -- agent corner, item 2(c): comparison of the corner integrals with the column factors of the closed form A^{-1}_pred.
   C1  the level monomials: kappa_p = e^{<kv_p, X>} (trop) with kv_p = lambda_p/2 (Part K, e6lg-fix.m), so kappa_p^h = J_p/z exactly;
       the model type matches the tangent weights (A1 <-> (4,-2), (-2,4); A2 <-> (-4,6));
   C2  K_p(h)/(column factor) exactly, for every isolated-point corner integral (outward, inward, passages): z x a Laurent polynomial in q;
       equivalently kappa_p^h K_p = L(q) x colF_p x J_p with L(q) = q^2 - 1, q^2 - q^-2, q^2 + 1, q^2 + 1 + q^-2, -2, 2, -(q^2+1), q^2, 1;
   C3  the closed form (labelling B) per LABEL: c_{b,p}(q) = (R(q)^{-1} LP_p)_b, integrality, and the start contribution
       eps_b q^{2 N_b} x L_start(q) of each label to its own column (dictionary of trop-c); the remainders are the targets of item 3. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/corner/corner-lib.wl"];
Print["corner-c.wls   ", DateString[]];
fix = Global`pkgGet[Global`pkgSP <> "/e6i/data/e6lg-fix.m"];
ap = Global`pkgGet[Global`pkgSP <> "/e6i/data/e6lg-apred2.m"];
a2 = Global`pkgGet[Global`pkgSP <> "/route2/lr/trop/data/trop-a2.m"];
kv = a2["kv"];
ptLab = {"2''", "1''", "2'", "1'", "2"};            (* the points E1^E2, p1, E4^E5, p5, p6 of e6lg-fix.m and the labels of their corners *)
ptName = {"E1^E2", "p1", "E4^E5", "p5", "p6"};
model = <|"2''" -> "A1", "2'" -> "A1", "2" -> "A1", "1''" -> "A2", "1'" -> "A2"|>;
lamP = "lamP" /. fix; lamC = "lamC" /. fix; wts = "wts" /. ap;

section["C1  level monomials and model types"];
Do[Print["  ", StringPadRight[ptName[[i]], 6], " label ", StringPadRight[ptLab[[i]], 4], " kv = ", kv[ptLab[[i]]], "   lambda_p/2 = ", lamP[[i]]/2,
   "   weights ", wts[[i]], "   model ", model[ptLab[[i]]]], {i, 5}];
Print["  C      labels 3, 1   kv = ", kv["3"], ", ", kv["1"], "   lambda_C/2 = ", lamC/2];
chk["C1: kv_p = lambda_p/2 exactly for the five isolated points and kv_3 = kv_1 = lambda_C/2 (so kappa_p^h = e^{(h/2)<lambda_p,X>} = J_p/z, constant 1)",
  And @@ Table[kv[ptLab[[i]]] == lamP[[i]]/2, {i, 5}] && kv["3"] == lamC/2 && kv["1"] == lamC/2];
chk["C1: the model type matches the tangent weights: A1 corners have weights (4,-2) or (-2,4), A2 corners (-4,6)",
  And @@ Table[If[model[ptLab[[i]]] === "A1", MemberQ[{{4, -2}, {-2, 4}}, wts[[i]]], wts[[i]] == {-4, 6}], {i, 5}]];
ctrl["C1: the neighbouring monomial (lambda_p of the next point) does not match kv_p", ! (And @@ Table[kv[ptLab[[i]]] == lamP[[Mod[i, 5] + 1]]/2, {i, 5}])];

section["C2  K_p(h)/(column factor) exactly"];
Module[{hh, tab, expect},
  expect = <|"KA1" -> (qq[hh]^2 - 1), "KA2" -> (qq[hh]^2 - qq[hh]^-2), "KA1in" -> (qq[hh]^2 + 1), "KA2in" -> (qq[hh]^2 + 1 + qq[hh]^-2),
    "PA1L" -> -2, "PA1s" -> 2, "PA2_1" -> -(qq[hh]^2 + 1), "PA2_2" -> qq[hh]^2, "PA2_3" -> 1|>;
  tab = Table[Module[{w = If[StringStartsQ[k, "KA1"] || StringStartsQ[k, "PA1"], {4, -2}, {-4, 6}], r},
      r = FullSimplify[cfL[k][hh]/colF[w, hh]];
      Print["  ", StringPadRight[k, 6], " / colF", w, " = ", InputForm[r], "    =  z x ", InputForm[Simplify[r hh/2]]];
      {k, Simplify[r hh/2 - expect[k]] === 0 && Simplify[cfL[k][hh]/colF[If[w == {4, -2}, {-2, 4}, w], hh] - r] === 0}], {k, Keys[cfL]}];
  chk["C2: every isolated-corner integral is z x (a Laurent polynomial in q) x the column factor; (4,-2) and (-2,4) give the same factor", AllTrue[tab, #[[2]] &]];
  Print["  Hence kappa_p^h K_p = L(q) colF_p J_p: the h-independent constant of the question is the Laurent polynomial L(q) (q^2 - 1 for the outward A1 thimble,"];
  Print["  q^2 - q^-2 for the outward A2 thimble), NOT a pure power of q; a pure power arises only for the passages (-2, 2, q^2, 1) and -(q^2+1)."];
  ctrl["C2: the A1 integral against the A2 column factor is not z x a Laurent polynomial (ratio depends on h beyond q)",
   Module[{r = cfL["KA1"][hh]/colF[{-4, 6}, hh]}, Abs[N[(r /. hh -> -1/3 + I/7)/(r /. hh -> -1/3 + I/7 + 2)] - N[((hh/2) /. hh -> -1/3 + I/7 + 2)/((hh/2) /. hh -> -1/3 + I/7)]] > 10^-3]]];
(* the last control uses h -> h + 2 (q invariant): for a z x Laurent(q) ratio, ratio(h)/ratio(h+2) = (h+2)/h exactly *)
chk["C2: the h -> h+2 test is exact on a true pair (K_A1 vs the (4,-2) factor)",
  Module[{r = cfL["KA1"][hh]/colF[{4, -2}, hh], h0 = -1/3 + I/7}, Abs[N[(r /. hh -> h0)/(r /. hh -> h0 + 2), 40] - N[(h0 + 2)/h0, 40]] < 10^-30]];

section["C3  the closed form per label, and the start of each label"];
LP = "B" /. ("LP" /. ap); LW = "B" /. ("LW" /. ap); LR = "B" /. ("LR" /. ap);
labs = {"1", "1'", "1''", "3", "2", "2'", "2''"};
Rm = {{0, 1, 1, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 1, 0}, {0, 0, -q^2, q^2, 0, 0, 0}, {0, 0, 0, 0, q^2, 0, 0}, {q^4, 0, q^4, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 0, q^4}, {-q^6, 0, 0, q^6, 0, 0, 0}};
Ri = Inverse[Rm];
perLab = Table[Expand[Simplify[Ri . LP[[p]]]], {p, 5}];     (* perLab[[p, b]] *)
laurentZ[pp_] := Module[{e = Expand[pp q^40]}, PolynomialQ[e, q] && AllTrue[CoefficientList[e, q], IntegerQ]];
Print["  isolated-point columns per label (units colF_p J_p), c_{b,p}(q) = (R^{-1} LP_p)_b:"];
Do[Print["    label ", StringPadRight[labs[[b]], 4], ": ", Table[ptName[[p]] <> " -> " <> ToString[InputForm[perLab[[p, b]]]], {p, 5}]], {b, 7}];
chk["C3: all 35 per-label coefficients c_{b,p}(q) are integer Laurent polynomials (R^{-1} has entries 1/2)", AllTrue[Flatten[perLab], laurentZ]];
(* the start of each label (dictionary of trop-c: eps_b, N_b; outward or inward), with eps_1' = +1 CORRECTED (corner-d, corner-d-diag) *)
start = <|"2''" -> {1, 3, qq0^2 - 1}, "2'" -> {1, 3, qq0^2 - 1}, "1''" -> {1, 3, qq0^2 - qq0^-2}, "2" -> {1, 3, qq0^2 + 1}, "1'" -> {1, 3, qq0^2 + 1 + qq0^-2}|>;
Print["  the start of each isolated-corner label in its own column: eps_b q^{2 N_b} L_start(q) (outward A1: q^2-1, outward A2: q^2-q^-2, inward A1: q^2+1, inward A2: q^2+1+q^-2):"];
remT = Table[Module[{l = ptLab[[p]], b, st, c},
     b = First[Flatten[Position[labs, l]]]; st = Expand[(start[l][[1]] qq0^(2 start[l][[2]]) start[l][[3]]) /. qq0 -> q]; c = perLab[[p, b]];
     Print["    ", StringPadRight[ptName[[p]], 6], " label ", StringPadRight[l, 4], ": closed form c = ", InputForm[c], ";  start = ", InputForm[st],
      ";  remainder (from the rest of the path, item 3) = ", InputForm[Expand[c - st]]];
     {l, c, st, Expand[c - st]}], {p, 5}];
Print["  C columns: see corner-b B5 (c_-(T_3) = q^6 = the start of label 3 on K_C-; c_+(T_1) = 1 = the start of label 1 on K_C+)."];
res = <|"perLabel" -> AssociationThread[labs -> Table[AssociationThread[ptName -> perLab[[All, b]]], {b, 7}]],
   "startVsClosed" -> remT, "Rm" -> Rm|>;
Global`pkgPut[<|"note" -> "agent corner, corner-c: per-label coefficients c_{b,p}(q) of the closed form (labelling B, units colF_p J_p) and the start contributions of each label.",
   "res" -> res|>, cnDir <> "/data/corner-c.m"];
Print["  wrote data/corner-c.m"];
summaryExit[];
