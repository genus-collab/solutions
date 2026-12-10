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
(* e6lg-apred2.wls : Part K2b (fast version of e6lg-apred.wls) -- the STRUCTURE of the predicted large-radius matrix
   A^{-1}_pred = B Gamma_X ch_X M_K^{-1} (Gamma_Z ch_Z)^{-1}  =  S Gamma_Z^{-1},   S := T_OP M_K^{-1} ch_Z^{-1},  T_OP := B Gamma_X ch_X.
   Geometric expectation (corner integrals at large radius, main_D lem:LR_general): at an isolated fixed point p with tangent weights (a1, a2) nu,
     A^{-1}_{kp} = L_{kp}(v) Gamma(-a1 h/2) Gamma(-a2 h/2)/(z Gamma(-h)),      v := e^{i pi h/2}, q = v^2, L a Laurent polynomial;
   on the fixed curve, by the block form of Gamma_Z^{-1} = Gamma(1+h)^{-1} [[1, 0], [(2/z) H_h, 1]] on (1_C, omega_C), EXACTLY
     A^{-1}_{k,omega} = S_{k,omega}/Gamma(1+h) =: W_k(v),    z A^{-1}_{k,1_C} = L1_k(v) + 2 W_k(v) H_h,   L1_k := z S_{k,1_C}/Gamma(1+h),
   with W_k and L1_k expected Laurent (L1_k/pi algebraic).  Method: N = 400 points h = x_j + i y0, x_j equispaced in [-2, 2), so that
   v_j = rho e^{i theta_0} e^{2 pi i j/N}: the Laurent coefficients with |exponent| <= J = 150 are the discrete Fourier coefficients
   c_m = (1/N) sum_j g_j v_j^{-m} (exact for a Laurent polynomial in that window); the residual of the reconstruction measures the
   deviation from a Laurent polynomial. If an entry fails, the same test is repeated for g (1 - v^24)^2 (poles at 12th roots of unity in q).
   Both labellings A, B of the clusters.  RUN 1 (log e6lg-apred2-run1.log) showed the 1_C entries need H_{-1-h} = H_h + pi cot(pi h) (as in main_D):
   the analysis now writes z A^{-1}_{k,1C} = 2 W_k H_{-1-h} + R_k and tests R_k/pi; integrality of all coefficients; the closed forms are checked at
   three independent h.  Controls: the unnormalised entry, a wrongly normalised one, and L1 without the cot correction are NOT Laurent.
   Writes data/e6lg-apred2.m.  PASS/FAIL, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 4], InputForm];
spDir = Global`pkgSP <> "/e6i";   (* package: the run folder e6i/ of the original runs (inputs under data/e6i/data) *)
dataDir = spDir <> "/data"; E6DIR = If[FileExistsQ[dataDir <> "/e6-group-data.m"], dataDir, Global`pkgData <> "/e6"];
Print["e6lg-apred2.wls   ", DateString[]];
op = Global`pkgGet[dataDir <> "/e6lg-op.m"]; iotaB = "iotaB" /. op;
rays = Global`pkgGet[dataDir <> "/e6lg-rays.m"]; chosen = "chosen" /. rays;
fr = Global`pkgGet[dataDir <> "/e6lg-frame.m"]; {GammaX, chX, GammaZ, chZ, wts} = {"GammaX", "chX", "GammaZ", "chZ", "wts"} /. fr;
cl = Global`pkgGet[dataDir <> "/e6lg-clusters.m"]; {MKA, MKB} = {"MK", "MKB"} /. cl;
fx = Global`pkgGet[dataDir <> "/e6lg-fix.m"]; ptNames = ("pts" /. fx)[[All, 1]];
wN = Exp[2 Pi I/24]; toC[e_] := Expand[e /. w -> wN];
prec = 60;
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0[k_, h_] := Exp[I Pi h k] Gf[-h, 0]/6;
dPi[k_, c_, h_] := h Exp[I Pi (h - 1) k] Sum[toC[t[[2]]] Exp[I Pi t[[1]] k/6] Gf[1 - h, t[[1]]/6], {t, iotaB[[c]]}]/6;
Btau[nu0_, z0_] := Module[{h = 2 nu0/z0}, N[Table[Join[{P0[k, h]/z0}, Table[dPi[k, c, h], {c, 6}]], {k, chosen}], prec]];
evNZ[e_, nu0_, z0_] := N[e /. {nu -> nu0, z -> z0}, prec];
evQ[e_, nu0_, z0_] := N[e /. q -> Exp[2 Pi I nu0/z0], prec];
(* S = T_OP M_K^{-1} ch_Z^{-1} and A^{-1} = S Gamma_Z^{-1}, at nu = 1, z = 2/h *)
SAt[mk_, h_] := Module[{nu0 = 1, z0 = 2/h}, Btau[nu0, z0] . evNZ[GammaX, nu0, z0] . evNZ[chX, nu0, z0] . Inverse[evQ[mk, nu0, z0]] . Inverse[evNZ[chZ, nu0, z0]]];
Print["  tangent weights/nu at the isolated points ", Thread[ptNames -> wts]];

Np = 240; Jw = 100; y0 = 3/20; x0 = 1/(7 Np);
hs = Table[N[-2 + 4 j/Np + x0 + I y0, prec], {j, 0, Np - 1}];
vs = Exp[I Pi hs/2];
chk["the sample points v_j are equispaced on a circle (v_{j+1}/v_j = e^{2 pi i/N} to 1e-50)", Max[Abs[Rest[vs]/Most[vs] - Exp[2 Pi I/Np]]] < 10^-50];
(* discrete Fourier coefficients and reconstruction residual *)
Vpow = Table[vs^m, {m, -Jw, Jw}]; VpowInv = 1/Vpow;                      (* (2 Jw + 1) x Np *)
dft[g_] := Module[{c = (VpowInv . g)/Np, rec, res}, rec = c . Vpow; res = Norm[rec - g]/Norm[g]; {c, res}];
terms[c_] := Select[Table[{m, c[[m + Jw + 1]]}, {m, -Jw, Jw}], Abs[#[[2]]] > 10^-30 Max[Abs[c]] &];
fmt[t_] := {t[[1]], NumberForm[N[Abs[t[[2]]], 12], 12], "arg/pi = " <> ToString[NumberForm[N[Arg[t[[2]]]/Pi, 12], 12]]};
Sdata = Association[Table[cv[[1]] -> Table[SAt[cv[[2]], h], {h, hs}], {cv, {{"A", MKA}, {"B", MKB}}}]];
Print["  S = T_OP M_K^{-1} ch_Z^{-1} evaluated at the ", Np, " points for the labellings A and B", tm[]];
den24 = (1 - vs^24)^2;
analyse[g_] := Module[{f = dft[g], f2}, If[f[[2]] < 10^-30, {f[[2]], terms[f[[1]]], None},
    f2 = dft[g den24]; {f[[2]], terms[f2[[1]]], f2[[2]]}]];
(* ---- the analysis (corrected 2026-09-24): isolated and omega entries Laurent in v with Gaussian-integer coefficients; the 1_C entry
   z A^{-1}_{k,1C} = L1_k + 2 W_k H_h = 2 W_k H_{-1-h} + R_k with R_k := L1_k - 2 pi W_k cot(pi h) (H_{-1-h} = H_h + pi cot(pi h)), R_k/pi Laurent ---- *)
cotV = I (1 + vs^4)/(vs^4 - 1);                                                   (* cot(pi h), e^{2 pi i h} = q^2 = v^4 *)
gInt[c_] := Round[Re[c]] + I Round[Im[c]];
laurentInfo[g_] := If[Max[Abs[g]] < 10^-35, {0, True, 0}, Module[{f = dft[g], tt, ok},
   tt = terms[f[[1]]];
   ok = f[[2]] < 10^-30 && And @@ Table[Abs[t[[2]] - gInt[t[[2]]]] < 10^-30 && EvenQ[t[[1]]], {t, tt}];
   {f[[2]], ok, Total[Table[gInt[t[[2]]] q^(t[[1]]/2), {t, tt}]]}]];               (* v^m = q^(m/2) *)
results = <||>;
Do[Module[{SS = Sdata[conv], LP, LW, LR, Wvals, L1vals},
   Print[""]; Print["  ===== labelling ", conv, " ====="];
   LP = Table[Module[{a1 = wts[[p, 1]], a2 = wts[[p, 2]]},
      Table[laurentInfo[Table[SS[[i]][[k, p]]/(Gamma[1 + a1 hs[[i]]/2] Gamma[1 + a2 hs[[i]]/2]) (2/hs[[i]]) Gamma[-hs[[i]]]/(Gamma[-a1 hs[[i]]/2] Gamma[-a2 hs[[i]]/2]), {i, Np}]], {k, Length[chosen]}]], {p, 5}];
   Wvals = Table[Table[SS[[i]][[k, 7]]/Gamma[1 + hs[[i]]], {i, Np}], {k, Length[chosen]}];
   L1vals = Table[Table[(2/hs[[i]]) SS[[i]][[k, 6]]/Gamma[1 + hs[[i]]], {i, Np}], {k, Length[chosen]}];
   LW = Table[laurentInfo[Wvals[[k]]], {k, Length[chosen]}];
   LR = Table[laurentInfo[(L1vals[[k]] - 2 Pi Wvals[[k]] cotV)/Pi], {k, Length[chosen]}];
   Print["  A^{-1}_{kp} = L_{kp}(q) Gamma(-a1 h/2) Gamma(-a2 h/2)/(z Gamma(-h));  A^{-1}_{k,omega} = W_k(q);  z A^{-1}_{k,1C} = 2 W_k(q) H_{-1-h} + pi R_k(q)"];
   Do[Print["    ray ", chosen[[k]], ":  ", Table[ptNames[[p]] -> LP[[p, k, 3]], {p, 5}], ";  W = ", LW[[k, 3]], ";  R = ", LR[[k, 3]]], {k, Length[chosen]}];
   Print["  largest DFT residual: isolated ", sf[Max[LP[[All, All, 1]]]], ", omega ", sf[Max[LW[[All, 1]]]], ", R ", sf[Max[LR[[All, 1]]]]];
   results[conv] = <|"LP" -> LP[[All, All, 3]], "LW" -> LW[[All, 3]], "LR" -> LR[[All, 3]], "ok" -> (And @@ Flatten[{LP[[All, All, 2]], LW[[All, 2]], LR[[All, 2]]}])|>], {conv, {"A", "B"}}];
Print[""];
chk["labelling A: every entry of A^{-1}_pred has the corner-integral form with integer coefficients (isolated: L(q) Gamma Gamma/(z Gamma(-h)); omega: W(q); 1_C: (2 W H_{-1-h} + pi R)/z), L, W, R in Z[i][q, 1/q], DFT residuals < 1e-30", results["A"]["ok"]];
chk["labelling B: the same", results["B"]["ok"]];
(* the closed forms, as expressions in h, z, q, checked against the full numerical prediction at two independent points *)
Aclosed[conv_] := Module[{r = results[conv]},
   Table[Join[Table[r["LP"][[p, k]] Gamma[-wts[[p, 1]] hh/2] Gamma[-wts[[p, 2]] hh/2]/(zz Gamma[-hh]), {p, 5}],
     {(2 r["LW"][[k]] HarmonicNumber[-1 - hh] + Pi r["LR"][[k]])/zz, r["LW"][[k]]}], {k, Length[chosen]}]];
AinvFull[mk_, h_] := SAt[mk, h] . Inverse[evNZ[GammaZ, 1, 2/h]];
Do[Module[{mk = If[conv === "A", MKA, MKB], errs},
   errs = Table[Module[{h0 = hp, num, cf}, num = AinvFull[mk, h0]; cf = N[Aclosed[conv] /. {hh -> h0, zz -> 2/h0, q -> Exp[I Pi h0]}, prec];
      Max[Abs[num - cf]]/Max[Abs[num]]], {hp, {-1/50 - I, 3/10 + I/5, -7/13 + 2 I/11}}];
   Print["  labelling ", conv, ": closed form vs the numerical prediction at h = -1/50 - i, 3/10 + i/5, -7/13 + 2i/11: relative deviations ", sf /@ errs];
   chk["labelling " <> conv <> ": the closed-form A^{-1} reproduces the numerical prediction at three independent h (not on the sample circle) to 1e-40", Max[errs] < 10^-40]], {conv, {"A", "B"}}];
flipCols = {3, 4, 1, 2, 5};
chk["labellings A and B differ exactly by the diagram flip of the isolated columns (E1&E2 <-> E4&E5, p1 <-> p5), with the same omega and 1_C columns",
  results["B"]["LP"] === results["A"]["LP"][[flipCols]] && results["B"]["LW"] === results["A"]["LW"] && results["B"]["LR"] === results["A"]["LR"]];
ctrl["without the Gamma normalisation the p1 entry of ray 3 is NOT a Laurent polynomial in v (residual > 1e-3)",
  Module[{r = dft[Table[Sdata["A"][[i]][[4, 2]]/(Gamma[1 - 2 hs[[i]]] Gamma[1 + 3 hs[[i]]]), {i, Np}]][[2]]}, Print["    residual ", sf[r]]; r > 10^-3]];
ctrl["with the wrong normalisation Gamma(2h + h/4) Gamma(-3h - h/4) the p1 entry of ray 3 is NOT Laurent (residual > 1e-3)",
  Module[{r = dft[Table[Sdata["A"][[i]][[4, 2]]/(Gamma[1 - 2 hs[[i]]] Gamma[1 + 3 hs[[i]]]) (2/hs[[i]]) Gamma[-hs[[i]]]/(Gamma[2 hs[[i]] + hs[[i]]/4] Gamma[-3 hs[[i]] - hs[[i]]/4]), {i, Np}]][[2]]}, Print["    residual ", sf[r]]; r > 10^-3]];
ctrl["the 1_C entry without the cot correction (L1/pi itself) is NOT Laurent for ray 0 (the digamma H_{-1-h}, not H_h, carries the entry)",
  Module[{r = dft[Table[(2/hs[[i]]) Sdata["A"][[i]][[1, 6]]/Gamma[1 + hs[[i]]]/Pi, {i, Np}]][[2]]}, Print["    residual ", sf[r]]; r > 10^-10]];
Global`pkgPut[{"LP" -> Table[c -> results[c]["LP"], {c, {"A", "B"}}], "LW" -> Table[c -> results[c]["LW"], {c, {"A", "B"}}], "LR" -> Table[c -> results[c]["LR"], {c, {"A", "B"}}],
   "AinvClosed" -> Table[c -> Aclosed[c], {c, {"A", "B"}}], "ptNames" -> ptNames, "wts" -> wts, "chosen" -> chosen,
   "note" -> "Closed form of the PREDICTED large-radius matrix A^{-1}_pred = B Gamma_X ch_X M_K^{-1} (Gamma_Z ch_Z)^{-1} (Part K2b), rows = rays chosen, columns (P1..P5, 1_C, omega_C) of the J-basis: A^{-1}_{kp} = LP[[p, k]](q) Gamma(-a1 hh/2) Gamma(-a2 hh/2)/(zz Gamma(-hh)); A^{-1}_{k,1C} = (2 LW[[k]] HarmonicNumber[-1 - hh] + Pi LR[[k]])/zz; A^{-1}_{k,omega} = LW[[k]]; symbols hh = h = 2 nu/z, zz = z, q = e^{i pi h}; labellings A, B of e6lg-clusters.m"},
  dataDir <> "/e6lg-apred2.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
