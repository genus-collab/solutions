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
(* global-e.wls (agent "global", 29 Sep 2026; run 2): the start sign of the INWARD thimbles (labels 1' and 2), at t = 10.
   The production half at the start (E6CPath branch q; production sign +1 for both at t = 10: tail A = +A0 in global-c, pilot records agree) is
   compared with the local model in two ways:
   (a) trop-c's procedure: carried from the first-edge direction E counter-clockwise by psi to the radial direction R at radius r0 = 1e-10 |u_b|,
       continued out to (3/2) u_b, compared with the model CANONICAL (outward) half there -> eps_R;
   (b) along E itself (inward) to u_b + (3/10) |u_b| E, compared with the model INWARD half there -> eps_E.
   Run 1 (logs/global-e-run1.log) continued with ONE call of E6TCont from radius r0 (as trop-c does) and found for 1': eps_R = -1, eps_E = +1, for 2:
   both +1 -- inconsistent, since the model inward half IS the canonical half rotated clockwise by psi.  E6TCont accepts a step when Newton
   converges near the second-order predictor within Ratio x |v dL|; next to a branch point |v| ~ |dL|^(-1/2) is huge, so one long step away from
   radius 1e-10 |u_b| can land on the other half.  Run 2 does each continuation both ways: one call (as run 1 / trop-c) and geometric steps
   (the distance to u_b doubled per call), and reports which halves they reach. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
scr = Global`pkgSP;
myDir = scr <> "/route2/lr/global";
tt = 10; p = 100; s1 = 3/10;
Print["global-e.wls  ", DateString[], "  t = ", tt, "  prec ", p];
Global`pkgGet[scr <> "/route2/thimble/e6thimble.wl"];
Global`pkgGet[scr <> "/route2/s2/fix3/fix3/e6classes-fix3.wl"];
E6TInit[]; E6CInit[];
cart = E6TData["Cart"]; fw = Inverse[cart];
kv = <|"1'" -> {2, 4, 6, 5, 4, 3}, "2" -> {2, 4, 6, 4, 2, 4}|>;
beta = <|"1'" -> UnitVector[6, 5], "2" -> UnitVector[6, 6]|>;
cubicRoots[s1_, s2_, s3_] := Module[{T, c = SetPrecision[{s1, s2, s3}, p]}, T /. NSolve[T^3 - c[[1]] T^2 + c[[2]] T - c[[3]] == 0, T, WorkingPrecision -> p]];
quadRoots[s1_, s2_] := Module[{d = Sqrt[s1^2 - 4 s2]}, {(s1 + d)/2, (s1 - d)/2}];
stdSort[l_] := SortBy[l, {-Round[Log[Abs[#]], 10^-3] &, Arg}];
nearestTo[rts_, tot_, w_] := First[SortBy[rts, Abs[#/tot - w] &]];
(* geometric continuation from Lb + r dir (r = rFrom) to Lb + rTo dir, doubling the distance per E6TCont call *)
contGeo[cd_, st_, Lb_, dir_, rFrom_, rTo_] := Module[{s = st, r = rFrom, c, ok = True, n = 0},
   While[r < rTo && ok, r = Min[2 r, rTo]; c = E6TCont[cd, s, Lb + r dir]; n++; ok = TrueQ[c["ok"]]; s = c["st"]];
   <|"st" -> s, "ok" -> ok, "calls" -> n|>];
pol = E6CPolish[tt, p];
res = <||>;
Do[Module[{path, spec, cd, x, Qx, Ex, Sx, a, Lb, xb, q, E, R, psi, r0, loc, st0R, st0E, LR, LE, lamR, lamE, cmR, cmE, modelAt, stMR, stME, stMEs,
    c1R, cGR, c1E, cGE, eps},
   path = E6CPath[lab, tt, "Prec" -> p, "Polish" -> pol];
   spec = path["spec"]; cd = path["cd"]; x = cd["x"]; Qx = Exp[-x]; Ex = Exp[fw . x]; Sx = cd["Yx"]/Ex;
   a = spec["a"]; Lb = spec["Lb"]; xb = spec["xb"]; q = spec["q"]; E = path["E"];
   R = Lb/Abs[Lb]; psi = Arg[R/E]; r0 = SetPrecision[10^-10, p] Abs[Lb];
   loc = E6TLocal[cd, a, xb];
   modelAt[L_, armRoots_] := Module[{Zr, Z, er, fr, gr, e, f, g, z, tot},
     Zr = quadRoots[Sx[[3]] - L/Ex[[3]], Qx[[3]] Sx[[2]] Sx[[4]] Sx[[6]]]; Z = First[MaximalBy[Zr, Abs]];
     er = cubicRoots[Sx[[1]], Qx[[1]] Sx[[2]], Qx[[1]]^2 Qx[[2]] Z]; fr = cubicRoots[Sx[[5]], Qx[[5]] Sx[[4]], Qx[[5]]^2 Qx[[4]] Z]; gr = quadRoots[Sx[[6]], Qx[[6]] Z];
     e = stdSort[er];
     If[lab === "1'",
      tot = Total[fr]; f = Module[{f1 = nearestTo[fr, tot, armRoots[[1]]], f2}, f2 = nearestTo[DeleteCases[fr, f1], tot, armRoots[[2]]]; {f1, f2, First[DeleteCases[fr, f1 | f2]]}];
      g = stdSort[gr],
      f = stdSort[fr]; tot = Total[gr]; g = Module[{g1 = nearestTo[gr, tot, armRoots[[1]]]}, {g1, First[DeleteCases[gr, g1]]}]];
     z = {e[[1]], e[[1]] e[[2]]/Qx[[1]], Z, f[[1]] f[[2]]/Qx[[5]], f[[1]], g[[1]]};
     E6TFibre[cd, L, x + cart . Log[z], "ItMax" -> 80]];
   (* the model halves *)
   LR = 3 Lb/2; lamR = LR/Exp[kv[lab] . x];
   cmR = If[lab === "1'", Module[{rts = cubicRoots[1, 0, -lamR], third, pair}, third = First[SortBy[rts, Re]]; pair = DeleteCases[rts, third]; SortBy[pair, -Im[#] &]],
     {First[SortBy[{1/2 + Sqrt[1/4 + lamR], 1/2 - Sqrt[1/4 + lamR]}, -Im[#] &]]}];
   stMR = modelAt[LR, cmR];
   LE = Lb + s1 Abs[Lb] E; lamE = LE/Exp[kv[lab] . x];
   cmE = If[lab === "1'", Module[{rts = SortBy[cubicRoots[1, 0, -lamE], -Re[#] &]}, {rts[[1]], rts[[2]]}], {First[SortBy[{1/2 + Sqrt[1/4 + lamE], 1/2 - Sqrt[1/4 + lamE]}, -Re[#] &]]}];
   stME = modelAt[LE, cmE];
   stMEs = modelAt[LE, If[lab === "1'", Reverse[cmE], {1 - cmE[[1]]}]];   (* the other half, for the control *)
   (* the production half: seeds at radius r0 *)
   st0R = E6TFibre[cd, Lb + r0 R, xb + (q Sqrt[r0] Exp[I psi/2]) loc["V"] + (q Sqrt[r0] Exp[I psi/2])^2 loc["X2"]/2];
   st0E = E6TFibre[cd, Lb + r0 E, xb + (q Sqrt[r0]) loc["V"] + (q Sqrt[r0])^2 loc["X2"]/2];
   c1R = E6TCont[cd, st0R, LR]; cGR = contGeo[cd, st0R, Lb, R, r0, Abs[Lb]/2];
   c1E = E6TCont[cd, st0E, LE]; cGE = contGeo[cd, st0E, Lb, E, r0, s1 Abs[Lb]];
   eps[st_, sm_] := (a . st["v"])/(beta[lab] . sm["v"]);
   res[lab] = <|"psi" -> N[psi, 10], "epsR1" -> eps[c1R["st"], stMR], "epsRG" -> eps[cGR["st"], stMR], "epsE1" -> eps[c1E["st"], stME], "epsEG" -> eps[cGE["st"], stME],
     "epsEGswap" -> eps[cGE["st"], stMEs], "callsR" -> cGR["calls"], "callsE" -> cGE["calls"],
     "sameR" -> Max[Abs[c1R["st"]["x"] - cGR["st"]["x"]]], "sameE" -> Max[Abs[c1E["st"]["x"] - cGE["st"]["x"]]]|>;
   Print["  ", lab, ":  psi = ", N[psi, 6], ";  model canonical half at (3/2) u_b ", N[cmR, 5], ";  model inward half at u_b + 0.3 |u_b| E ", N[cmE, 5]];
   Print["     (a) to the canonical ray:  one E6TCont call eps_R = ", N[res[lab]["epsR1"], 8], ";  geometric steps (", cGR["calls"], " calls) eps_R = ", N[res[lab]["epsRG"], 8],
    ";  |x(one call) - x(geometric)| = ", ScientificForm[N[res[lab]["sameR"], 3]]];
   Print["     (b) along the first edge:  one E6TCont call eps_E = ", N[res[lab]["epsE1"], 8], ";  geometric steps (", cGE["calls"], " calls) eps_E = ", N[res[lab]["epsEG"], 8],
    ";  |x(one call) - x(geometric)| = ", ScientificForm[N[res[lab]["sameE"], 3]]];
   chk[lab <> ": all Newton solves and continuations converged, and every eps is +-1 to 10^-20",
    TrueQ[st0R["ok"] && st0E["ok"] && c1R["ok"] && c1E["ok"] && cGR["ok"] && cGE["ok"] && stMR["ok"] && stME["ok"] && stMEs["ok"]] &&
     AllTrue[{res[lab]["epsR1"], res[lab]["epsRG"], res[lab]["epsE1"], res[lab]["epsEG"]}, Min[Abs[# - 1], Abs[# + 1]] < 10^-20 &]];
   chk[lab <> ": with geometric steps the two comparisons agree (eps_R = eps_E), as the local model requires", Abs[res[lab]["epsRG"] - res[lab]["epsEG"]] < 10^-20];
   ], {lab, {"2", "1'"}}];
chk["label 2: eps = +1 (trop-c: +1)", Abs[res["2"]["epsRG"] - 1] < 10^-20];
chk["label 1': eps = +1 with geometric steps, both ways (global-a's tail value; trop-c's dictionary has -1)", Abs[res["1'"]["epsRG"] - 1] < 10^-20 && Abs[res["1'"]["epsEG"] - 1] < 10^-20];
Print["  label 1', one E6TCont call from radius 1e-10 |u_b| (trop-c's procedure): eps_R = ", Round[Re[res["1'"]["epsR1"]]], " -- ",
  If[res["1'"]["sameR"] > 10^-10, "it ends on a DIFFERENT fibre point than the geometric continuation (a jump to the other half)", "same point as the geometric continuation"]];
ctrl["the other model inward half (colliding pair exchanged) gives -eps_E for both labels", Abs[res["1'"]["epsEGswap"] + res["1'"]["epsEG"]] < 10^-20 && Abs[res["2"]["epsEGswap"] + res["2"]["epsEG"]] < 10^-20];
Global`pkgPut[res, myDir <> "/data/global-e.m"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
