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
(* global-c.wls (agent "global", 29 Sep 2026): NUMERICAL CHECK of the frame transport of global-lib.wl along the actual canonical thimble path.
   Usage: global-c.wls LABEL [t = 10] [prec = 100].
   Walks the production path (E6CPath: the w-leg from the critical point with the branch q, then the ell-plane polyline, adaptive steps of at most
   1/3 of the distance to the nearest obstacle lift) with the exact fibre (E6TFibre / E6TCont).  At every crossing of a mid-annulus level
   m in {38.5, 39.5, 40.5, 41.5, 44} and at the far end it builds the CANONICAL Levi chart point of global-lib.wl at the same Lambda (node 3 upper,
   arm eigenvalues assigned by their asymptotic labels with the continued ell), polishes it with Newton, and reads off the Weyl element w relating
   the two points from the 27 sheets.  The numerical root w^{-1}(sgn a_b) (sgn = the production sign, fixed by the tail coefficient A = +A0) is
   compared with the root predicted by the rules (predGamma).  Also: the far-end tail coefficient against (alpha_3-coefficient)/6 of the predicted
   final root. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm]; sfE[x_] := ToString[ScientificForm[N[Abs[x], 3]]];
scr = Global`pkgSP;
myDir = scr <> "/route2/lr/global";
args = Rest[$ScriptCommandLine];
lab = args[[1]]; tt = If[Length[args] >= 2, ToExpression[args[[2]]], 10]; p = If[Length[args] >= 3, ToExpression[args[[3]]], 100];
Print["global-c.wls  ", DateString[], "  label ", lab, "  t = ", tt, "  prec ", p];
Global`pkgGet[scr <> "/route2/thimble/e6thimble.wl"];
Global`pkgGet[scr <> "/route2/s2/fix3/fix3/e6classes-fix3.wl"];
E6TInit[]; E6CInit[];
Global`pkgGet[myDir <> "/global-lib.wl"];
tg = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-target.m"];
gt = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-geometry-table.m"]; tab = gt["table"];
tmod = Global`pkgGet[scr <> "/route2/lr/trop/data/trop-models.m"]; corn = tmod["corners"];
dictTrop = Association[Table[With[{c = corn[key]}, c["label"] -> <|"eps" -> c["dictionary"]["eps"], "N" -> c["dictionary"]["N"]|>], {key, Keys[corn]}]];
dictPlus = Association[Table[l -> <|"eps" -> 1, "N" -> dictTrop[l]["N"]|>, {l, Keys[dictTrop]}]];
derT = deriveRow[lab, tab, dictTrop]; derP = deriveRow[lab, tab, dictPlus];
G27 = E6TData["G1"]; fw = Inverse[Cart];
kvP1 = {4, 5, 6, 4, 2, 3}; kvP5 = {2, 4, 6, 5, 4, 3}; kvP6 = {2, 4, 6, 4, 2, 4};
pilotDir = scr <> "/route2/prod/pilot-results/data/";
tagOf = <|"2" -> "2", "2''" -> "2pp", "2'" -> "2p", "1" -> "1", "1'" -> "1p", "1''" -> "1pp", "3" -> "3"|>;

section["the production path"];
pol = E6CPolish[tt, p];
path = E6CPath[lab, tt, "Prec" -> p, "Polish" -> pol];
chk["E6CPath ok (homotopy checks of the path)", TrueQ[path["ok"]]];
spec = path["spec"]; cd = path["cd"]; x = cd["x"]; verts = path["verts"]; w1 = path["w1"]; Ev = path["E"];
a = spec["a"]; Lb = spec["Lb"]; xb = spec["xb"]; qb = spec["q"]; ellb = spec["ellb"];
tautV = path["taut"]; bendPos = If[Length[tautV] > 2, tautV[[2 ;; -2]], {}];
Print["  bends ", path["bends"], "; ", Length[verts], " polyline vertices; delta = ", sfE[path["checks"]["delta"]]];
ellsN = N[pol["ell"]]; obs = Flatten[Table[ellsN[[j]] + 2 Pi I n, {j, 7}, {n, -8, 11}]];

(* ---------- helpers: the canonical chart ---------- *)
(* the roots are Newton seeds only (the chart point is polished by E6TFibre), so the coefficients are raised to the working precision *)
cubicRoots[s1_, s2_, s3_] := Module[{T, c = SetPrecision[{s1, s2, s3}, p]}, T /. NSolve[T^3 - c[[1]] T^2 + c[[2]] T - c[[3]] == 0, T, WorkingPrecision -> p]];
quadRoots[s1_, s2_] := Module[{d = Sqrt[s1^2 - 4 s2]}, {(s1 + d)/2, (s1 - d)/2}];
nearest[l_, w_] := First[SortBy[l, Abs[# - w] &]];
Qx = Exp[-x]; Ex = Exp[fw . x]; Sx = cd["Yx"]/Ex;
canPoint[L_, ell_] := Module[{lev = Re[ell]/tt, Zr, Z, er, fr, gr, e, f, g, e1P, e5P, e6P, z, xp, big, rest, w},
   Zr = quadRoots[Sx[[3]] - L/Ex[[3]], Qx[[3]] Sx[[2]] Sx[[4]] Sx[[6]]]; Z = First[MaximalBy[Zr, Abs]];
   er = cubicRoots[Sx[[1]], Qx[[1]] Sx[[2]], Qx[[1]]^2 Qx[[2]] Z]; fr = cubicRoots[Sx[[5]], Qx[[5]] Sx[[4]], Qx[[5]]^2 Qx[[4]] Z];
   gr = quadRoots[Sx[[6]], Qx[[6]] Z];
   e1P = ell - kvP1 . x; e5P = ell - kvP5 . x; e6P = ell - kvP6 . x;
   e = Which[lev < 39, SortBy[er, -Abs[#] &],
     lev < 41, big = First[MaximalBy[er, Abs]]; rest = DeleteCases[er, big]; w = Sx[[1]] Exp[e1P/2]; {big, nearest[rest, w], nearest[rest, -w]},
     True, Table[nearest[er, Sx[[1]] (1/3 + Exp[(e1P + I Pi (2 k + 1))/3])], {k, {2, 0, 1}}]];
   f = Which[lev < 40, SortBy[fr, -Abs[#] &],
     lev < 46, big = First[MaximalBy[fr, Abs]]; rest = DeleteCases[fr, big]; w = Sx[[5]] Exp[e5P/2]; {big, nearest[rest, w], nearest[rest, -w]},
     True, Table[nearest[fr, Sx[[5]] (1/3 + Exp[(e5P + I Pi (2 k + 1))/3])], {k, {2, 0, 1}}]];
   g = If[lev < 42, SortBy[gr, -Abs[#] &], {nearest[gr, Sx[[6]] (1/2 + Exp[e6P/2])], nearest[gr, Sx[[6]] (1/2 - Exp[e6P/2])]}];
   If[Length[Union[e]] < 3 || Length[Union[f]] < 3 || Length[Union[g]] < 2, Return[<|"ok" -> False, "fail" -> "ambiguous labels"|>]];
   z = {e[[1]], e[[1]] e[[2]]/Qx[[1]], Z, f[[1]] f[[2]]/Qx[[5]], f[[1]], g[[1]]};
   xp = x + Cart . Log[z];
   E6TFibre[cd, L, xp, "ItMax" -> 80]];
(* w^{-1} a from the 27 sheets: mu_g[i] = mu_c[perm[i]] *)
winvOf[stG_, stC_, aa_] := Module[{muG = Exp[G27 . stG["x"]], muC = Exp[G27 . stC["x"]], perm, dev, sep, pr, j2},
   perm = Table[First[Ordering[Abs[muC/muG[[i]] - 1], 1]], {i, 27}];
   dev = Max[Table[Abs[muC[[perm[[i]]]]/muG[[i]] - 1], {i, 27}]];
   sep = Min[Table[RankedMin[Abs[muC/muG[[i]] - 1], 2], {i, 27}]];
   pr = SelectFirst[Range[27], MemberQ[G27, G27[[#]] - aa] &]; j2 = First[Flatten[Position[G27, G27[[pr]] - aa]]];
   <|"winv" -> G27[[perm[[pr]]]] - G27[[perm[[j2]]]], "bij" -> (Sort[perm] === Range[27]), "dev" -> dev, "sep" -> sep|>];

(* ---------- the walk ---------- *)
section["walking the path"];
loc = E6TLocal[cd, a, xb];
zz = qb w1; st = E6TFibre[cd, Lb + w1^2 Ev, xb + zz loc["V"] + zz^2 loc["X2"]/2];
chk["the seed off the critical point (the branch q of E6CPath)", TrueQ[st["ok"]] && Abs[a . (st["x"] - xb) - zz] < Abs[zz]/10];
ellC = ellb + Log[(Lb + w1^2 Ev)/Lb];
mids = {38.5, 39.5, 40.5, 41.5, 44};
samples = {}; okWalk = True; nSteps = 0; edgeNo = 1; curB = 0; prevNear = False; bendWarn = {};
nearAny[v_] := bendPos =!= {} && Min[Abs[N[v] - bendPos]] < 1/2;
sampleAt[ellS_, stS_, m_] := Module[{stc = canPoint[Exp[ellS], ellS], wv},
   If[! TrueQ[stc["ok"]], AppendTo[samples, <|"edge" -> edgeNo, "m" -> m, "ok" -> False|>]; Return[]];
   wv = winvOf[stS, stc, a];
   AppendTo[samples, <|"edge" -> edgeNo, "m" -> m, "ok" -> True, "winvA" -> wv["winv"], "bij" -> wv["bij"], "dev" -> wv["dev"], "sep" -> wv["sep"],
      "ell" -> N[ellS, 12]|>]];
Do[
 Module[{vT = verts[[jv]], dir, dist, s, ellN, c, crossM, bk},
  While[okWalk && Abs[vT - ellC] > 10^-(p/2),
   dist = Min[Abs[N[obs] - N[ellC]]];
   s = Min[Abs[vT - ellC], 1/2, dist/3];
   ellN = ellC + s (vT - ellC)/Abs[vT - ellC];
   (* land exactly on a mid-annulus level if the step crosses one *)
   crossM = Select[mids, (Re[ellC]/tt - #) (Re[ellN]/tt - #) < 0 &];
   If[crossM =!= {}, Module[{m = First[crossM], lam},
      lam = (m tt - Re[ellC])/(Re[ellN] - Re[ellC]); ellN = ellC + lam (ellN - ellC)]];
   c = E6TCont[cd, st, Exp[ellN]]; nSteps++;
   If[! TrueQ[c["ok"]], okWalk = False; Print["  continuation failed at ell = ", N[ellN, 8], ": ", c["fail"]]; Break[]];
   st = c["st"]; ellC = ellN;
   If[crossM =!= {}, sampleAt[ellC, st, First[crossM]]]];
  (* the polyline vertices around one bend are consecutive: the first vertex near the NEXT bend (and not near the current one; consecutive bends
     are different obstacles) ends the current string edge.  (Run 2 required a vertex away from all bends in between: wrong, the polyline can
     go directly from the last vertex around one bend to the first around the next.) *)
  bk = nearAny[vT];
  If[curB < Length[bendPos] && Abs[N[vT] - bendPos[[curB + 1]]] < 1/2 && (curB == 0 || Abs[N[vT] - bendPos[[curB]]] >= 1/2),
   curB++; edgeNo = curB + 1,
   If[bk && ! (curB >= 1 && Abs[N[vT] - bendPos[[curB]]] < 1/2), AppendTo[bendWarn, {jv, curB}]]];
  prevNear = bk],
 {jv, Length[verts]}];
chk["the polyline vertices near bends follow the bend list in order (" <> ToString[curB] <> " bends reached of " <> ToString[Length[bendPos]] <> ")",
  bendWarn === {} && curB == Length[bendPos]];
chk["the walk reached the far end", okWalk];
Print["  ", nSteps, " continuation steps; ", Length[samples], " mid-annulus samples; edges ", edgeNo];
sampleAt[ellC, st, "far"];
Atail = Exp[ellC] (a . st["v"]); A0 = E6CTailA0[lab];
sgn = Which[Abs[Atail/A0 - 1] < 1/2, 1, Abs[Atail/A0 + 1] < 1/2, -1, True, 0];
Print["  far end: Re ell/t = ", N[Re[ellC]/tt, 6], ";  Lambda a.dX'/dLambda = ", N[Atail, 6], "  (A0 = ", A0, ")  -> production sign ", sgn];
pilotSign = Quiet[Check["sign" /. Global`pkgGet[pilotDir <> "th-" <> tagOf[lab] <> "-t" <> ToString[tt] <> ".m"], None]];
Print["  pilot record sign at t = ", tt, ": ", pilotSign];
chk["the production sign is determined (A = +-A0 within 50%)", sgn =!= 0];

section["comparison of the numerical frame with the rules"];
res = Table[Module[{m = smp["m"], i = smp["edge"], gN, gT, gP},
    If[! smp["ok"], {i, m, "canonical point failed", False, False},
     gN = sgn smp["winvA"];
     gT = If[m === "far", derT["gammaEnd"], predGamma[derT, i, m]]; gP = If[m === "far", derP["gammaEnd"], predGamma[derP, i, m]];
     Print["  edge ", i, "  m = ", m, ":  numerical w^-1(sgn a) = ", gN, ";  rules (trop eps) ", gT, If[gT === gN, " MATCH", " no"],
      ";  rules (eps = +1) ", gP, If[gP === gN, " MATCH", " no"], ";  27-sheet match dev ", sfE[smp["dev"]], ", separation ", sfE[smp["sep"]]];
     {i, m, gN, gT === gN, gP === gN}]], {smp, samples}];
(* run 1 (logs/global-c-1-t10-run1.log) required separation > 10^-3: that is a property of the geometry (two of the 27 sheets are 5.6e-5 apart
   at m = 44), not of the identification; the identification is unambiguous when the matched deviation is far below the separation *)
chk["every sample: the 27-sheet identification is a bijection, deviation < 10^-20 and deviation < 10^-20 x separation (unambiguous)",
  AllTrue[samples, #["ok"] && #["bij"] && #["dev"] < 10^-20 && #["dev"] < 10^-20 #["sep"] &]];
Print["  smallest separation over the samples: ", sfE[Min[Select[samples, #["ok"] &][[All, "sep"]]]], ";  largest deviation: ", sfE[Max[Select[samples, #["ok"] &][[All, "dev"]]]]];
nT = Count[res[[All, 4]], True]; nP = Count[res[[All, 5]], True];
Print["  samples matching the rules: trop eps ", nT, " of ", Length[res], ";  eps = +1 ", nP, " of ", Length[res]];
chk["the rules with eps = +1 predict the numerical root at every sample (" <> ToString[Length[res]] <> " samples)", nP == Length[res]];
Print["  (rules with the trop dictionary eps = ", dictTrop[lab]["eps"], ": ", If[nT == Length[res], "all match", ToString[Length[res] - nT] <> " samples differ"], ")"];
chk["far end: the predicted tail coefficient (alpha_3-coefficient of the final root)/6 equals the production A0 (eps = +1 rules)", tailA[derP["gammaEnd"]] == A0];
(* control (run 1 used s_1, which fixes alpha_3 and was vacuous for T[1]): a wrong canonical labelling -- the three arm pairs (e2,e3), (f2,f3),
   (g1,g2) exchanged, i.e. the chart s_2 s_4 s_6 X'_can -- turns the numerical root into s_2 s_4 s_6 w^{-1} a; it must disagree with the rules *)
ctrl["a wrong chart labelling (arm pairs exchanged: s_2 s_4 s_6) disagrees with the rules at some sample", Module[{bad = 0},
   Do[If[smp["ok"] && refl[al[2]][refl[al[4]][refl[al[6]][sgn smp["winvA"]]]] =!= If[smp["m"] === "far", derP["gammaEnd"], predGamma[derP, smp["edge"], smp["m"]]], bad++],
    {smp, samples}]; Print["    (disagreements: ", bad, " of ", Length[samples], ")"]; bad > 0]];
Global`pkgPut[<|"label" -> lab, "t" -> tt, "prec" -> p, "samples" -> samples, "sign" -> sgn, "Atail" -> N[Atail, 10], "pilotSign" -> pilotSign, "res" -> res, "nSteps" -> nSteps|>,
  myDir <> "/data/global-c-" <> tagOf[lab] <> "-t" <> ToString[tt] <> ".m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
