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
(* fit.wls -- e6-thimble-prod (agent build, 28 Sep 2026; v2 the same day): THE LARGE-RADIUS FIT of the seven assembled ray periods and the COMPARISON with Part K's closed
   form of A^{-1}.  Short (seconds to a few minutes); runs after assemble.wls (assemble.sbatch) or anywhere on data/e6-ray-periods.m.
   F1  the fit, exactly as e6lg-lrfit.wls / eklg-lrfit.wls: for each ray k the samples Pi_k(t), t >= Tmin, are fitted by the seven functions e^{E_p t}
       (the five isolated fixed points p) and e^{E_C t}, t e^{E_C t} (the fixed curve C), E_p = (h/2) <lambda_p, d>, E_C = (h/2) <lambda_C, d> (in/e6lg-fix.m),
       every sample scaled by e^{-Re E_C t}; the "extended" fit adds the instanton corrections, the same functions times e^{-m t}, m = 1..mMax (their
       coefficients are discarded); the coefficients of the seven leading functions are the row k of A^{-1} in the monomial basis.  Reported: the plain and
       extended relative residuals, the largest per-sample residual (outliers), and the controls (dropping any one function, or shifting one exponent by
       h/2, raises the plain residual by a factor > 100).
   F2  stability: the extended fit again with Tmin -+ 2 and mMax -+ 1; the largest relative change of A^{-1} (J-basis, per row scale).  v2: a CHECK: the
       largest change over the variations with mMax >= the fit's mMax (default 2) must be at most 1e-7 (the variations with fewer instanton orders show the
       truncation and are printed only).
   F3  the comparison as e6lg-iritani.wls S4: A^{-1}_fit converted to the J-basis (J_p = z e^{(h/2)<lambda_p, X>}, J_1C = z e^{(h/2)<lambda_C, X>},
       J_omega = -<alpha_3, X> e^{(h/2)<lambda_C, X>}, X = xi + t d, nu = 1, z = 2/h) against Part K's closed form A^{-1}_pred of in/e6lg-apred2.m in BOTH
       labellings A and B (and, numerically by e6lg-iritani.wls's formula T_OP M_K^{-1} (Gamma_Z ch_Z)^{-1}, the duals A*, B*; the closed form is checked
       against that formula for A and B first); entrywise relative deviation per row scale; the labelling that matches to 1e-6 while every other one misses
       by more than 1e-3 is the VERDICT; U_K = (Gamma_Z ch_Z)^{-1} A B Gamma_X ch_X from the fit against M_K of that labelling (v2: printed, INFORMATIVE
       only, not a check: inverting A^{-1} amplifies the fit error by about 4e7, so a factor-100 test on U_K is far stricter than the 1e-6 verdict).
   Arguments: [source: data (default: data/e6-ray-periods.m) | synthA | synthB | a file in the e6-ray-periods.m format] [Tmin, default 10] [mMax, default 2]
     [synthetic only: instanton coefficient scale, default 10] [synthetic only: relative noise, default 10^-22]
     synthA / synthB: the SYNTHETIC TEST: Pi_k(t) = A^{-1}_pred(labelling A or B) . J(t) on the production grid t = 5/4, 3/2, .., 20, plus instanton terms
     (every function times e^{-m t}, m = 1, 2, 3, coefficients 10 x the row scale with fixed pseudo-random phases) and a relative noise of 1e-22; the fit must
     recover A^{-1} and pick that labelling.
   Output: data/e6-fit<suffix>.m (suffix "" for the data, "-synthA", "-synthB").  Exit 0 = all checks passed, 1 = a check failed, 2 = no data. *)
T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
tcNorm[d_] := If[StringQ[d], StringReplace[StringReplace[d, "\\" -> "/"], RegularExpression["/+$"] -> ""], ""];
tcOK[d_] := d =!= "" && FileExistsQ[d <> "/pt-common.wl"];
Global`$TCRoot = Global`pkgSP <> "/route2/prod/e6-thimble-prod-v2";   (* package: in/ = the bundle's inputs, data/e6-ray-periods.m = the main run's assembled periods *)
If[! tcOK[$TCRoot], $TCRoot = $Failed];
If[$TCRoot === $Failed, Print["FAIL  the bundle directory was not found"]; Exit[2]];
Global`pkgGet[$TCRoot <> "/pt-common.wl"];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
src = argS[1, "data"]; TminA = argOr[2, 10]; mMaxA = argOr[3, 2]; instS = argOr[4, 10]; noiseS = argOr[5, 10^-22];   (* 4, 5: synthetic mode only *)
PR = 60;
Print["fit.wls  ", DateString[], "  source ", src, ", Tmin ", TminA, ", mMax ", mMaxA, ", bundle ", $TCRoot];
(* ---- the group, fixed-point and Part K data ---- *)
gd = Global`pkgGet[tcIn["e6-group-data.m"]]; {Cart, marks, Mmat} = {"Cart", "marks", "Mmat"} /. gd;
fx = Global`pkgGet[tcIn["e6lg-fix.m"]]; {pts, lamP, lamC} = {"pts", "lamP", "lamC"} /. fx; ptNamesF = pts[[All, 1]];
ap = Global`pkgGet[tcIn["e6lg-apred2.m"]]; AclAll = "AinvClosed" /. ap; chosenAp = "chosen" /. ap;
hV = ptH; dd = {1, 1, 1, 2, 3, 4}; nu0 = 1; z0 = 2 nu0/hV;
chk["lambda_C = 2 omega_3 in root coordinates (e6lg-fix.m)", lamC == 2 Inverse[Cart][[3]]];
chk["Part K's closed form has the rows 0..6 in order and the fixed-point weights of e6lg-fix.m", chosenAp === Range[0, 6] && ("wts" /. ap) === pts[[All, 3]]];
Ep = (hV/2) (# . dd) & /@ lamP; EC = (hV/2) (lamC . dd);
Print["  exponents E_p - E_C = h/2 times ", Table[(Ep[[j]] - EC)/(hV/2), {j, 5}], ", E_C = ", N[EC, 8]];
colNames = {"P1 (E1^E2)", "P2 (p1)", "P3 (E4^E5)", "P4 (p5)", "P5 (p6)", "C 1", "C omega"};
aXi = -2 Pi I marks/24;
(* monomial row <-> J-basis row (e6lg-iritani.wls S4, conv) *)
toJ[row_] := Module[{ep = Table[Exp[(hV/2) lamP[[p]] . aXi], {p, 5}], eC = Exp[(hV/2) lamC . aXi], bb, aa},
   bb = -row[[7]]/(eC dd[[3]]); aa = (row[[6]]/eC + bb aXi[[3]])/z0; Join[Table[row[[p]]/(z0 ep[[p]]), {p, 5}], {aa, bb}]];
toMono[rowJ_] := Module[{ep = Table[Exp[(hV/2) lamP[[p]] . aXi], {p, 5}], eC = Exp[(hV/2) lamC . aXi]},
   Join[Table[rowJ[[p]] z0 ep[[p]], {p, 5}], {eC (z0 rowJ[[6]] - aXi[[3]] rowJ[[7]]), -eC dd[[3]] rowJ[[7]]}]];
(* ---- the prediction: the closed form (labellings A, B) and the numerical formula of e6lg-iritani.wls (A, B and the duals) ---- *)
AinvClosed[conv_] := N[(conv /. AclAll) /. {hh -> hV, zz -> z0, q -> Exp[I Pi hV]}, PR];
Module[{op = Global`pkgGet[tcIn["e6lg-op.m"]], rays = Global`pkgGet[tcIn["e6lg-rays.m"]], fr = Global`pkgGet[tcIn["e6lg-frame.m"]], cl = Global`pkgGet[tcIn["e6lg-clusters.m"]], iotaB, chosen, GammaX, chX, GammaZ, chZ, MKA, MKB,
   wN = Exp[2 Pi I/24], toC, Gf, P0, dPi, Btau, MN, evNZ, evQ, TOP, dualPerm = {1, 3, 2, 4, 6, 5, 7}},
  iotaB = "iotaB" /. op; chosen = "chosen" /. rays; {GammaX, chX, GammaZ, chZ} = {"GammaX", "chX", "GammaZ", "chZ"} /. fr; {MKA, MKB} = {"MK", "MKB"} /. cl;
  toC[e_] := Expand[e /. w -> wN];
  Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
  P0[k_, h_] := Exp[I Pi h k] Gf[-h, 0]/6;
  dPi[k_, c_, h_] := h Exp[I Pi (h - 1) k] Sum[toC[tt[[2]]] Exp[I Pi tt[[1]] k/6] Gf[1 - h, tt[[1]]/6], {tt, iotaB[[c]]}]/6;
  Btau[n0_, zz0_] := Module[{h = 2 n0/zz0}, N[Table[Join[{P0[k, h]/zz0}, Table[dPi[k, c, h], {c, 6}]], {k, chosen}], PR]];
  evNZ[e_] := N[e /. {nu -> nu0, z -> z0}, PR]; evQ[e_] := N[e /. q -> Exp[2 Pi I nu0/z0], PR];
  TOP = Btau[nu0, z0] . evNZ[GammaX] . evNZ[chX];
  predNum = Association[Table[cv[[1]] -> TOP . Inverse[evQ[cv[[2]]]] . Inverse[evNZ[GammaZ . chZ]], {cv, {{"A", MKA}, {"B", MKB}, {"A*", MKA[[All, dualPerm]]}, {"B*", MKB[[All, dualPerm]]}}}]];
  MKnum = Association[{"A" -> evQ[MKA], "B" -> evQ[MKB], "A*" -> evQ[MKA[[All, dualPerm]]], "B*" -> evQ[MKB[[All, dualPerm]]]}];
  TOPnum = TOP; GZchZ = evNZ[GammaZ . chZ];
  chk["the rays of Part B (e6lg-rays.m) are 0..6 in order", chosen === Range[0, 6]]];
Do[Module[{d = Max[Abs[AinvClosed[cv] - predNum[cv]]]/Max[Abs[predNum[cv]]]},
   Print["  labelling ", cv, ": |closed form (e6lg-apred2.m) - T_OP M_K^{-1} (Gamma_Z ch_Z)^{-1}| / max = ", e2[d]];
   chk["labelling " <> cv <> ": Part K's closed form equals the numerical prediction of e6lg-iritani.wls to 1e-30", d < 10^-30]], {cv, {"A", "B"}}];
pred = Association[{"A" -> AinvClosed["A"], "B" -> AinvClosed["B"], "A*" -> predNum["A*"], "B*" -> predNum["B*"]}];
Print["  the four predictions differ pairwise by (max relative, per row scale): ",
  Flatten[Table[If[i < j, {Keys[pred][[i]] <> "-" <> Keys[pred][[j]], e2[Max[Table[Max[Abs[pred[[i]][[r]] - pred[[j]][[r]]]]/Max[Abs[pred[[j]][[r]]]], {r, 7}]]]}, Nothing], {i, 4}, {j, 4}], 1]];
chk["the duals coincide with the other labelling: A* = B and B* = A (to 1e-30), so the verdict is between A and B", Max[Abs[pred["A*"] - pred["B"]]] < 10^-30 Max[Abs[pred["B"]]] && Max[Abs[pred["B*"] - pred["A"]]] < 10^-30 Max[Abs[pred["A"]]]];

(* ---- the samples ---- *)
grid = Range[5, 80]/4;
synth = MemberQ[{"synthA", "synthB"}, src];
If[synth,
 section["SYNTHETIC DATA: labelling " <> StringDrop[src, 5] <> " (A^{-1}_pred . J(t) + instantons m = 1..3 with coefficients " <> ToString[instS] <> " x the row scale + relative noise " <> e2[noiseS] <> ")"];
 Module[{conv = StringDrop[src, 5], rowsM, seed = 20260928, fns},
  rowsM = toMono /@ pred[conv];
  fns[m_] := Join[Table[With[{e = Ep[[j]] - m}, Function[t, Exp[e t]]], {j, 5}], {With[{e = EC - m}, Function[t, Exp[e t]]], With[{e = EC - m}, Function[t, t Exp[e t]]]}];
  SeedRandom[seed];
  perRay = Table[Module[{c = rowsM[[k + 1]], sc = Max[Abs[rowsM[[k + 1]]]], inst},
      inst = Table[instS sc Exp[2 Pi I RandomReal[{0, 1}, WorkingPrecision -> 30]], {m, 3}, {j, 7}];
      {"k" -> k, "samples" -> Table[Module[{v = c . Through[fns[0][t]] + Sum[inst[[m]] . Through[fns[m][t]], {m, 3}]},
          <|"t" -> t, "period" -> N[v (1 + noiseS Exp[2 Pi I RandomReal[{0, 1}, WorkingPrecision -> 30]]), PR]|>], {t, grid}]}], {k, 0, 6}];
  truth = pred[conv]],
 Module[{f = If[src === "data", tcData["e6-ray-periods.m"], src], d},
  If[! FileExistsQ[f], Print["FAIL  no ray-period file ", f, " (run assemble.wls first)"]; Print["SUMMARY  checks: ", nPass, " passed, ", nFail + 1, " failed"]; Exit[2]];
  d = Global`pkgGet[f]; perRay = "perRay" /. d; truth = None;
  chk["the ray-period file holds the seven rays 0..6 with h = -1/50 - I and d = {1,1,1,2,3,4}", ("rays" /. d) === Range[0, 6] && ("h" /. d) === hV && ("dd" /. d) === dd];
  If[! TrueQ["complete" /. d], Print["  NOTE: the ray-period file is INCOMPLETE (missing samples: ", Table[Length["missing" /. perRay[[k + 1]]], {k, 0, 6}], " per ray)"]]]];
smpOf[k_] := "samples" /. perRay[[k + 1]];

(* ============================== F1  the fit ============================== *)
basisFns[m_] := Join[Table[With[{e = Ep[[j]] - m}, Function[t, Exp[e t]]], {j, 5}], {With[{e = EC - m}, Function[t, Exp[e t]]], With[{e = EC - m}, Function[t, t Exp[e t]]]}];
fitRay[samples_, fns_] := Module[{ts = #["t"] & /@ samples, ys = #["period"] & /@ samples, sc, Phi, c, res},
   sc = N[Exp[-Re[EC] ts], PR];
   Phi = N[Table[sc[[i]] (f[ts[[i]]]), {i, Length[ts]}, {f, fns}], PR]; c = LeastSquares[Phi, sc ys];
   res = Phi . c - sc ys;
   {c, Norm[res]/Norm[sc ys], Max[Abs[res]/Abs[sc ys]], ts[[First[Ordering[Abs[res]/Abs[sc ys], -1]]]]}];
doFit[Tmin_, mMax_] := Module[{out = {}, bad = False},
   Do[Module[{s = Select[smpOf[k], #["t"] >= Tmin &], f0 = basisFns[0], fX, r0, rX},
      fX = Join @@ Table[basisFns[m], {m, 0, mMax}];
      If[Length[s] < Length[fX] + 3, bad = True; Break[]];
      r0 = fitRay[s, f0]; rX = fitRay[s, fX];
      AppendTo[out, <|"k" -> k, "n" -> Length[s], "tRange" -> {First[s]["t"], Last[s]["t"]}, "residPlain" -> r0[[2]], "residExt" -> rX[[2]], "maxSampleResid" -> rX[[3]], "worstT" -> rX[[4]],
        "rowMono" -> Take[rX[[1]], 7], "rowMonoPlain" -> r0[[1]], "rowJ" -> toJ[Take[rX[[1]], 7]], "f0" -> f0, "fX" -> fX, "s" -> s|>]], {k, 0, 6}];
   If[bad, $Failed, out]];
section["F1  the fit: Tmin = " <> ToString[TminA] <> ", instanton order mMax = " <> ToString[mMaxA]];
main = doFit[TminA, mMaxA];
If[main === $Failed || Length[main] < 7, Print["FAIL  too few samples with t >= ", TminA, " for ", 7 (mMaxA + 1), " functions (+3)"]; Print["SUMMARY  checks: ", nPass, " passed, ", nFail + 1, " failed"]; Exit[2]];
(* the controls of e6lg-lrfit.wls (one leading function dropped, one leading exponent shifted by h/2), on the plain fit (as there, printed) and on the
   extended fit (the checks: with the instanton corrections in the basis the residual is small enough for a factor 100 to be meaningful) *)
shiftFn[j_] := With[{e = If[j <= 5, Ep[[j]], EC] + hV/2}, Function[t, Exp[e t]]];
Do[Module[{r = main[[k + 1]], ctrlDrop, ctrlShift, ctrlDropX, ctrlShiftX},
   ctrlDrop = Table[fitRay[r["s"], Delete[r["f0"], j]][[2]], {j, 7}];
   ctrlShift = Table[fitRay[r["s"], ReplacePart[r["f0"], j -> shiftFn[j]]][[2]], {j, 6}];
   ctrlDropX = Table[fitRay[r["s"], Delete[r["fX"], j]][[2]], {j, 7}];
   ctrlShiftX = Table[fitRay[r["s"], ReplacePart[r["fX"], j -> shiftFn[j]]][[2]], {j, 6}];
   Print["  ray ", k, ": ", r["n"], " samples, t in ", r["tRange"], ";  residual plain ", e2[r["residPlain"]], ", extended ", e2[r["residExt"]], " (largest per-sample ", e2[r["maxSampleResid"]],
    " at t = ", ts[r["worstT"]], ")"];
   Print["      controls, plain fit: one function dropped ", e2 /@ ctrlDrop, ", one exponent shifted by h/2 ", e2 /@ ctrlShift];
   Print["      controls, extended fit: one leading function dropped ", e2 /@ ctrlDropX, ", one leading exponent shifted by h/2 ", e2 /@ ctrlShiftX];
   main[[k + 1]] = Join[r, <|"ctrlDrop" -> ctrlDrop, "ctrlShift" -> ctrlShift, "ctrlDropX" -> ctrlDropX, "ctrlShiftX" -> ctrlShiftX|>]], {k, 0, 6}];
chk["the extended fit has a relative residual below 1e-6 on every ray", AllTrue[main, #["residExt"] < 10^-6 &]];
chk["the extended fit improves on the plain fit on every ray (the instanton corrections are seen)", AllTrue[main, #["residExt"] < #["residPlain"]/10 &]];
ctrl["dropping any one of the seven leading functions raises the extended residual by a factor > 100 on every ray", AllTrue[main, Min[#["ctrlDropX"]] > 100 #["residExt"] &]];
ctrl["shifting any one leading exponent by h/2 raises the extended residual by a factor > 100 on every ray", AllTrue[main, Min[#["ctrlShiftX"]] > 100 #["residExt"] &]];
Print["  (the same controls on the plain fit, as in e6lg-lrfit.wls: factor > 100 on every ray for dropping ", AllTrue[main, Min[#["ctrlDrop"]] > 100 #["residPlain"] &],
  ", for shifting ", AllTrue[main, Min[#["ctrlShift"]] > 100 #["residPlain"] &], "; the plain residual contains the instanton corrections, so this is informative only)"];
AinvFitMono = #["rowMono"] & /@ main; AinvFitJ = #["rowJ"] & /@ main;
Print["  A^{-1}_fit (J-basis; rows rays 0..6, columns ", colNames, "):"];
Do[Print["    ray ", k, ": ", ToString[N[AinvFitJ[[k + 1]], 10], InputForm]], {k, 0, 6}];
(* invertibility, scale-free: the rows of A^{-1} differ by powers of |q| = e^pi (up to 1e14 between rays 0 and 6) and the columns by the Gamma factors, so
   rows and columns are normalised first; Part K's A^{-1} itself is badly conditioned in this sense (rays 1-4 share several entries), so the fit is
   required to be as well conditioned as the prediction (within a factor 10) *)
svRatio[m_] := Module[{a = N[m], sv}, a = #/Max[Abs[#]] & /@ a; a = Transpose[#/Max[Abs[#]] & /@ Transpose[a]]; sv = SingularValueList[a]; Min[sv]/Max[sv]];
Print["  smallest/largest singular value of the row- and column-normalised A^{-1}_fit ", e2[svRatio[AinvFitJ]], " (of the predictions: ", Table[cv -> e2[svRatio[pred[cv]]], {cv, {"A", "B"}}], ")"];
chk["the fitted A^{-1} is invertible and as well conditioned as Part K's (normalised singular-value ratio at least 1/10 of the prediction's)", svRatio[AinvFitJ] > Min[svRatio /@ {pred["A"], pred["B"]}]/10];

(* ============================== F2  stability ============================== *)
section["F2  stability of A^{-1}_fit under Tmin -+ 2, mMax -+ 1"];
relRow[a_, b_] := Max[Table[Max[Abs[a[[r]] - b[[r]]]]/Max[Abs[b[[r]]]], {r, Length[b]}]];
stab = {};
Do[If[{tm0, mm} =!= {TminA, mMaxA} && mm >= 0,
   Module[{f = doFit[tm0, mm]}, If[f =!= $Failed && Length[f] == 7,
     Module[{d = relRow[#["rowJ"] & /@ f, AinvFitJ]}, AppendTo[stab, {tm0, mm, d, Max[#["residExt"] & /@ f]}];
      Print["  Tmin ", tm0, ", mMax ", mm, ": max relative change of A^{-1} ", e2[d], ", largest extended residual ", e2[Max[#["residExt"] & /@ f]]]],
     Print["  Tmin ", tm0, ", mMax ", mm, ": too few samples"]]]], {tm0, {TminA - 2, TminA, TminA + 2}}, {mm, {mMaxA - 1, mMaxA, mMaxA + 1}}];
stabMax = With[{s2 = Select[stab, #[[2]] >= mMaxA &]}, If[s2 === {}, Indeterminate, Max[s2[[All, 3]]]]];
Print["  the largest change among the variations with mMax >= ", mMaxA, ": ", e2[stabMax], " (the variations with fewer instanton orders show the truncation)"];
(* v2 (review L1): the stability is a check *)
chk["the fit is STABLE: the largest relative change of A^{-1} over the " <> ToString[Count[stab, _?(#[[2]] >= mMaxA &)]] <> " variations Tmin -+ 2 with mMax >= " <>
   ToString[mMaxA] <> " is at most 1e-7 (" <> e2[stabMax] <> ")", NumericQ[stabMax] && stabMax <= 10^-7];

(* ============================== F3  the comparison with Part K ============================== *)
section["F3  A^{-1}_fit against Part K's closed form, labellings A and B (and the duals A*, B*)"];
dev = Association[Table[cv -> relRow[AinvFitJ, pred[cv]], {cv, Keys[pred]}]];
Do[Print["  labelling ", cv, ": max relative deviation fit vs prediction (per row scale) ", e2[dev[cv]], ";  per ray ",
   Table[e2[Max[Abs[AinvFitJ[[r]] - pred[cv][[r]]]]/Max[Abs[pred[cv][[r]]]]], {r, 7}]], {cv, Keys[pred]}];
(* the verdict is between the two labellings A and B; the duals coincide with them (A* = B, B* = A, checked above), so they carry no extra information *)
best = First[Keys[SortBy[KeyTake[dev, {"A", "B"}], Identity]]];
verdict = If[dev[best] < 10^-6 && dev[If[best === "A", "B", "A"]] > 10^-3, best, None];
If[verdict =!= None,
 Print["  VERDICT: labelling ", verdict, " holds: A^{-1}_fit = A^{-1}_pred(", verdict, ") to ", e2[dev[verdict]], "; the other labelling misses by ",
  e2[dev[If[verdict === "A", "B", "A"]]], " (the duals: A* = B, B* = A)"],
 Print["  VERDICT: NO labelling matches (closest ", best, " at ", e2[dev[best]], ")"]];
chk["A^{-1}_fit equals Part K's A^{-1}_pred entrywise to 1e-6 of the row scale in exactly one labelling, and every other labelling misses by more than 1e-3", verdict =!= None];
If[verdict =!= None,
 Module[{UK = Inverse[GZchZ] . Inverse[AinvFitJ] . TOPnum, UKp = Inverse[GZchZ] . Inverse[pred[verdict]] . TOPnum, other = If[verdict === "A", "B", "A"], dRow, dV, dO, dP},
  (* row-scaled deviation; inverting A^{-1} amplifies the fit error by its condition number, so U_K is compared by how much closer it is to M_K(verdict) *)
  dRow[m1_, m2_] := Max[Table[Max[Abs[m1[[r]] - m2[[r]]]]/Max[Abs[m2[[r]]]], {r, Length[m2]}]];
  dV = dRow[UK, MKnum[verdict]]; dO = dRow[UK, MKnum[other]]; dP = dRow[UKp, MKnum[verdict]];
  Print["  U_K = (Gamma_Z ch_Z)^{-1} A B Gamma_X ch_X (row-scaled deviations): from Part K's A^{-1}(", verdict, ") against M_K(", verdict, ") ", e2[dP], ";  from the FIT against M_K(", verdict, ") ",
   e2[dV], ", against M_K(", other, ") ", e2[dO]];
  chk["U_K from Part K's A^{-1}_pred(" <> verdict <> ") is M_K(" <> verdict <> ") to 1e-30 (the formula of e6lg-iritani.wls S4)", dP < 10^-30];
  (* v2 (review L2): informative only.  Inverting A^{-1} amplifies the fit error by about 4e7 (measured: 1.8e-13 -> 7.7e-6, 5.3e-15 -> 2.1e-7), so a
     correct verdict with A^{-1} good to 1e-9 could not pass a factor-100 test; the verdict rests on the A^{-1} comparison above *)
  Print["  INFO (not a check): U_K from the FITTED A is closer to M_K(", verdict, ") than to M_K(", other, ") by a factor ", If[dV > 0, e2[dO/dV], "(exact)"],
   ";  amplification of the fit error |U_K - M_K(", verdict, ")| / |A^{-1}_fit - A^{-1}_pred(", verdict, ")| = ", If[dev[verdict] > 0, e2[dV/dev[verdict]], "n/a"]]]];
If[synth,
 Module[{conv = StringDrop[src, 5], d = relRow[AinvFitJ, truth]},
  Print["  SYNTHETIC: the recovered A^{-1} against the one the data were built from (", conv, "): ", e2[d]];
  chk["SYNTHETIC: the fit recovers the A^{-1} the data were built from to 1e-6 of the row scale", d < 10^-6];
  chk["SYNTHETIC: the verdict is the labelling the data were built from (" <> conv <> ")", verdict === conv];
  Module[{f0 = doFit[TminA, 0]},
   ctrl["SYNTHETIC: without the instanton terms in the fit (mMax = 0) the residual is at least 100 times larger", Max[#["residExt"] & /@ f0] > 100 Max[#["residExt"] & /@ main]]]]];
ptPut[<|"source" -> src, "Tmin" -> TminA, "mMax" -> mMaxA, "h" -> hV, "dd" -> dd, "colNames" -> colNames, "AinvFitMono" -> AinvFitMono, "AinvFitJ" -> AinvFitJ,
   "fits" -> KeyDrop[#, {"f0", "fX", "s"}] & /@ main, "stability" -> stab, "deviation" -> dev, "verdict" -> verdict, "prediction" -> pred,
   "checks" -> <|"passed" -> nPass, "failed" -> nFail, "failList" -> failList|>, "date" -> DateString[]|>,
  Global`pkgPrep[tcData["e6-fit" <> If[synth, "-" <> src, ""] <> ".m"]]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  verdict: ", If[verdict === None, "NONE", "labelling " <> verdict], tm[]];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
