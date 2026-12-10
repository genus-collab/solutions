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
(* trop-b.wls -- agent trop, step B: the local models (1b) and the tropical sheet structure (1c) against the EXACT family.
   The exact fibre over Lambda: Newton on Y_i(X') = Y_i(X) (i != 3), Y_3(X) - Y_3(X') = Lambda (E6TFibre of route2/thimble/e6thimble.wl),
   started from the Levi-model point; the Levi model point: node 3 Z from Z^2 - (S_3 - ell) Z + Q_3 S_2 S_4 S_6 = 0 (ell = Lambda/E_3),
   arm eigenvalues from their characteristic polynomials with the pinned symmetric functions (S_i = Y_i/E_i), z = (e1, e1 e2/Q1, Z, f1 f2/Q5, f1, g1).
   B1 (1b)  at each corner, on the canonical local ray Lambda = u_p s (u_p the tracked critical value), s - 1 in {1/100, 1, 9} (C: also |e^{-x_3/2}|),
            the CLEAN model (lambda = Lambda/kappa_p; A1: T^2 - T - lambda = 0, integrand log(T/(1-T)); A2: T^3 - T^2 + lambda = 0, integrand
            log(T_a/T_b); C: lambda = (1 - Z)(1 - Q3/Z), integrand log(Z^2/Q3)) on the CANONICAL half, against the exact <beta, X'> and d<beta,X'>/dLambda.
   B2 (1c)  in every annulus along d (and below the lowest level): the 27 sheets of the Levi model against the exact fibre, and the tropical
            slopes d log mu_omega / d log Lambda and d<beta, X'>/d log Lambda (36 positive roots) against the exact ones.
   Arguments: none.  t = 10 and 20. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/thimble/e6thimble.wl"];
Global`pkgGet[Global`pkgSP <> "/route2/lr/trop/trop-lib.wl"];
E6TInit[];
Print["trop-b.wls   ", DateString[]];
lv = Global`pkgGet[trDir <> "/data/trop-levi.m"]; a2 = Global`pkgGet[trDir <> "/data/trop-a2.m"];
S1Q = Table[Expand[SofQz[i] /. Thread[ZZ -> 1]], {i, 6}];
labels = a2["labels"]; corner = a2["corner"]; kv = a2["kv"];
trk = Global`pkgGet[Global`pkgSP <> "/route2/track/route2-track.m"];
smp = "samples" /. trk;
precOf[t_] := If[t <= 10, 80, 120];

(* ---------- the Levi-model point ---------- *)
(* ctx: numeric data at t *)
ctxOf[t_] := ctxOf[t] = Module[{p = precOf[t], x, Q, S},
   x = xOf[t, p]; Q = QofX[x]; S = Table[S1Q[[i]] /. Thread[QQ -> Q], {i, 6}];
   <|"t" -> t, "p" -> p, "x" -> x, "Q" -> Q, "S" -> S, "E" -> Eof[x], "cd" -> E6TCurveData[t, ddLR, p],
     "u" -> AssociationThread[labels -> SetPrecision[First[Select[smp, #[[1]] == t &]][[2]], p]]|>];
cubicRoots[s1_, s2_, s3_] := Module[{T}, T /. NSolve[T^3 - s1 T^2 + s2 T - s3 == 0, T, WorkingPrecision -> Precision[s1]]];
quadRoots[s1_, s2_] := Module[{d = Sqrt[s1^2 - 4 s2]}, {(s1 + d)/2, (s1 - d)/2}];
(* sort by decreasing modulus, ties (relative 1e-3) by increasing argument *)
stdSort[l_] := SortBy[l, {-Round[Log[Abs[#]], 10^-3] &, Arg}];
(* spec: <|"Z" -> "upper" | function, "e" -> function(roots) -> {e1,e2,e3}, "f" -> ..., "g" -> ...|> *)
modelPoint[ctx_, L_, spec_] := Module[{Q = ctx["Q"], S = ctx["S"], ell = L/ctx["E"][[3]], Zr, Z, er, fr, gr, e, f, g, z},
   Zr = quadRoots[S[[3]] - ell, Q[[3]] S[[2]] S[[4]] S[[6]]];
   Z = If[spec["Z"] === "upper", First[SortBy[Zr, -Abs[#] &]], spec["Z"][Zr]];
   er = cubicRoots[S[[1]], Q[[1]] S[[2]], Q[[1]]^2 Q[[2]] Z];
   fr = cubicRoots[S[[5]], Q[[5]] S[[4]], Q[[5]]^2 Q[[4]] Z];
   gr = quadRoots[S[[6]], Q[[6]] Z];
   e = Lookup[spec, "e", stdSort][er]; f = Lookup[spec, "f", stdSort][fr]; g = Lookup[spec, "g", stdSort][gr];
   z = {e[[1]], e[[1]] e[[2]]/Q[[1]], Z, f[[1]] f[[2]]/Q[[5]], f[[1]], g[[1]]};
   <|"x" -> ctx["x"] + Cart . Log[z], "Z" -> Z, "e" -> e, "f" -> f, "g" -> g|>];
exactPoint[ctx_, L_, xm_] := E6TFibre[ctx["cd"], L, xm, "ItMax" -> 60, "TimeLimit" -> 120];

(* ---------- B1: the clean local models on the canonical local ray ---------- *)
section["B1  the clean local models on the canonical local rays (t = 10, 20)"];
(* clean models: return {model <beta,X'> (mod 2 pi i), model d<beta,X'>/dLambda, spec for the Levi start} for Lambda *)
kapOf[ctx_, l_] := Exp[kv[l] . ctx["x"]];
cleanA1[ctx_, l_, L_, half_] := Module[{kap = kapOf[ctx, l], lam, T},
   lam = L/kap; T = SortBy[{1/2 + Sqrt[1/4 + lam], 1/2 - Sqrt[1/4 + lam]}, -half Im[#] &][[1]];
   <|"val" -> Log[T/(1 - T)], "der" -> -1/(kap lam (2 T - 1)), "T" -> T|>];
cleanA2[ctx_, l_, L_, half_] := Module[{kap = kapOf[ctx, l], lam, rts, third, pair, Ta, Tb},
   lam = L/kap; rts = cubicRoots[SetPrecision[1, Precision[lam]], 0, -lam];     (* T^3 - T^2 + lam = 0 *)
   third = First[SortBy[rts, Re]]; pair = DeleteCases[rts, third];
   {Ta, Tb} = SortBy[pair, -half Im[#] &];
   <|"val" -> Log[Ta/Tb], "der" -> (1/kap) (-1/(Ta^2 (3 Ta - 2)) + 1/(Tb^2 (3 Tb - 2))), "T" -> {Ta, Tb}|>];
cleanC[ctx_, L_, half_] := Module[{E3 = ctx["E"][[3]], Q3 = ctx["Q"][[3]], lam, Zr, Z},
   lam = L/E3; Zr = quadRoots[1 + Q3 - lam, Q3];
   Z = SortBy[Zr, -half Abs[#] &][[1]];
   <|"val" -> Log[Z^2/Q3], "der" -> (1/E3) 2 Z/(Q3 - Z^2), "Z" -> Z|>];
(* the Levi-model start on the half selected by the clean model *)
armOfLab = <|"2" -> "g", "2''" -> "e", "2'" -> "f", "1''" -> "e", "1'" -> "f"|>;
betaOf = <|"2" -> UnitVector[6, 6], "2''" -> UnitVector[6, 2], "2'" -> UnitVector[6, 4], "1''" -> UnitVector[6, 1], "1'" -> UnitVector[6, 5],
   "3" -> UnitVector[6, 3], "1" -> UnitVector[6, 3]|>;
startSpec[ctx_, l_, cm_] := Which[
   l == "2", <|"Z" -> "upper", "g" -> Function[rts, Module[{tot = Total[rts]}, SortBy[rts, Abs[#/tot - cm["T"]] &]]]|>,
   MemberQ[{"2''", "2'"}, l], <|"Z" -> "upper", armOfLab[l] -> (Module[{big = First[SortBy[#, -Abs[#] &]], sm}, sm = DeleteCases[#, big];
        Join[{big}, SortBy[sm, Abs[#/Total[sm] - cm["T"]] &]]] &)|>,
   MemberQ[{"1''", "1'"}, l], <|"Z" -> "upper", armOfLab[l] -> Function[rts, Module[{tot = Total[rts], srt},
        srt = SortBy[rts, Abs[#/tot - cm["T"][[1]]] &];
        Join[{srt[[1]]}, SortBy[Rest[srt], Abs[#/tot - cm["T"][[2]]] &]]]]|>,
   True, <|"Z" -> (First[SortBy[#, Abs[# - cm["Z"]] &]] &)|>];
cleanOf[ctx_, l_, L_, half_] := Which[MemberQ[{"2", "2''", "2'"}, l], cleanA1[ctx, l, L, half], MemberQ[{"1''", "1'"}, l], cleanA2[ctx, l, L, half], True, cleanC[ctx, L, half]];
modPi[z_] := z - 2 Pi I Round[Im[z]/(2 Pi)];
b1 = <||>;
Do[Module[{ctx = ctxOf[tt], sList, rows = {}},
   Do[rows = {}; sList = If[MemberQ[{"3", "1"}, l], {1 + Abs[Exp[-ctx["x"][[3]]/2]], 101/100, 2, 10}, {101/100, 2, 10}];
    Do[Module[{L = ctx["u"][l] s, cm, sp, mp, ex, b = betaOf[l], valE, derE, eV, eD},
       cm = cleanOf[ctx, l, L, 1];
       sp = startSpec[ctx, l, cm]; mp = modelPoint[ctx, L, sp];
       ex = exactPoint[ctx, L, mp["x"]];
       If[! TrueQ[ex["ok"]], Print["  ", l, " t = ", tt, " s = ", N[s, 5], ": exact Newton FAILED: ", ex["fail"]]; AppendTo[rows, {s, Infinity, Infinity}],
        valE = b . ex["x"]; derE = b . ex["v"];
        eV = Abs[modPi[valE - cm["val"]]]; eD = Abs[derE/cm["der"] - 1];
        AppendTo[rows, {s, eV, eD}]]], {s, sList}];
    b1[{tt, l}] = rows;
    Print["  t = ", tt, "  ", StringPadRight[l, 4], StringPadRight[corner[l], 7], " s-1 = ", N[rows[[All, 1]] - 1, 3], ":  |<beta,X'> - model| (mod 2 pi i) ",
     sfE /@ rows[[All, 2]], ";  |d<beta,X'>/dLambda / model - 1| ", sfE /@ rows[[All, 3]]], {l, labels}]], {tt, {10, 20}}];
predOrd = <|"2" -> 4, "2''" -> 1, "2'" -> 2, "1''" -> 1, "1'" -> 3, "3" -> 1, "1" -> 1|>;
chk["B1: at t = 20 every clean local model gives <beta,X'> and d<beta,X'>/dLambda on the canonical half to < 10^-6 at s - 1 = 1, 9 and < 10^-4 at s - 1 = 1/100",
  AllTrue[labels, Module[{r = b1[{20, #}]}, AllTrue[r, If[#[[1]] > 3/2, Max[#[[2]], #[[3]]] < 10^-6, Max[#[[2]], #[[3]]] < 10^-4] &]] &]];
chk["B1: the clean-model error decreases from t = 10 to t = 20 at least like e^{-10 c_p} x 10 with c_p = 4, 1, 2, 1, 3, 1, 1 (p6, E1^E2, E4^E5, p1, p5, C-, C+) at s - 1 = 1",
  AllTrue[labels, Module[{r10 = Select[b1[{10, #}], #[[1]] == 2 &][[1]], r20 = Select[b1[{20, #}], #[[1]] == 2 &][[1]], c = predOrd[#]},
     Max[r20[[2]], r20[[3]], 10^-60] <= 10 Exp[-10 c] Max[r10[[2]], r10[[3]], 10^-60] || Max[r20[[2]], r20[[3]]] < 10^-50] &]];
(* controls *)
Module[{ctx = ctxOf[20], L, cm, cmW, mp, ex},
  L = ctx["u"]["2''"] 2; cm = cleanOf[ctx, "2''", L, 1]; cmW = cleanOf[ctx, "2''", L, -1];
  mp = modelPoint[ctx, L, startSpec[ctx, "2''", cm]]; ex = exactPoint[ctx, L, mp["x"]];
  ctrl["B1: the other half (Im T < 0) gives the opposite integrand: mismatch O(1) against the exact canonical point", Abs[UnitVector[6, 2] . ex["v"]/cmW["der"] - 1] > 1];
  cmW = cleanA2[ctx, "2''", L, 1];
  ctrl["B1: the A2 model used at the A1 corner E1^E2 mismatches by O(1)", Abs[UnitVector[6, 2] . ex["v"]/cmW["der"] - 1] > 1/10];
  L = ctx["u"]["1''"] 2; cm = cleanOf[ctx, "1''", L, 1];
  mp = modelPoint[ctx, L, startSpec[ctx, "1''", cm]]; ex = exactPoint[ctx, L, mp["x"]];
  cmW = cleanA1[ctx, "1''", L, 1];
  ctrl["B1: the A1 model used at the A2 corner p1 mismatches by O(1)", Abs[UnitVector[6, 1] . ex["v"]/cmW["der"] - 1] > 1/10]];

(* ---------- B2: annuli ---------- *)
section["B2  the sheets in every annulus along d: Levi model vs exact, and the tropical slopes"];
sheets = lv["sheets27"]; rmono = lv["rootMono"];
(* regime slopes along d (units: d log|.| / d log|Lambda|), level L_t = log|Lambda|/t *)
regime[Lt_] := Module[{sZ = If[Lt > 38, 1, 0], se, sf, sg},
   se = Which[Lt < 39, {0, 0, sZ}, Lt < 41, {0, 1/2, 1/2}, True, {1/3, 1/3, 1/3}];
   sf = Which[Lt < 40, {0, 0, sZ}, Lt < 46, {0, 1/2, 1/2}, True, {1/3, 1/3, 1/3}];
   sg = Which[Lt < 42, {0, sZ}, True, {1/2, 1/2}];
   Join[se, sf, sg, {sZ}]];
vars9 = {ev[1], ev[2], ev[3], fv[1], fv[2], fv[3], gv[1], gv[2], Zv};
slopeOf[mono_, Lt_] := (Exponent[mono, #] & /@ vars9) . regime[Lt];
LtList = {37, 77/2, 79/2, 81/2, 83/2, 44, 48};
theta0 = 1/3;
b2 = <||>;
Do[Module[{ctx = ctxOf[tt], p = precOf[tt]},
   Do[Module[{L1, L2, dl = 2, mp1, mp2, ex1, ex2, muE1, muE2, muM1, errMu, slE, slP, rootSlE, rootSlP, errSl, errRootSl},
      L1 = SetPrecision[Exp[Lt tt + I theta0], p] Exp[I Arg[ctx["E"][[3]]]]; L2 = L1 Exp[dl];
      mp1 = modelPoint[ctx, L1, <|"Z" -> "upper"|>]; mp2 = modelPoint[ctx, L2, <|"Z" -> "upper"|>];
      ex1 = exactPoint[ctx, L1, mp1["x"]]; ex2 = exactPoint[ctx, L2, mp2["x"]];
      If[! (TrueQ[ex1["ok"]] && TrueQ[ex2["ok"]]), Print["  t = ", tt, " L = ", Lt, ": exact Newton FAILED"]; b2[{tt, Lt}] = <|"ok" -> False|>,
       muE1 = Exp[G27 . ex1["x"]]; muE2 = Exp[G27 . ex2["x"]]; muM1 = Exp[G27 . mp1["x"]];
       errMu = Max[Abs[muM1/muE1 - 1]];
       slE = (Log[Abs[muE2]] - Log[Abs[muE1]])/dl;
       slP = slopeOf[#["mono"], Lt] & /@ sheets;
       (* ordering of the sheets: G27 order = sheets27 order *)
       errSl = Max[Abs[slE - slP]];
       rootSlE = Re[L1 (posRoots . ex1["v"])];
       rootSlP = slopeOf[Select[rmono, Function[r, r["beta"] == #]][[1, "mono"]], Lt] & /@ posRoots;
       errRootSl = Max[Abs[rootSlE - rootSlP]];
       b2[{tt, Lt}] = <|"ok" -> True, "errMu" -> errMu, "errSl" -> errSl, "errRootSl" -> errRootSl, "slP" -> slP, "rootSlP" -> rootSlP|>;
       Print["  t = ", tt, "  log|Lambda|/t = ", N[Lt, 4], ":  27 sheets |mu_Levi/mu_exact - 1| max ", sfE[errMu], ";  sheet slopes |exact - tropical| max ", sfE[errSl],
        ";  root slopes Re(Lambda d<beta,X'>/dLambda) |exact - tropical| max ", sfE[errRootSl]]]], {Lt, LtList}]], {tt, {10, 20}}];
chk["B2: at t = 20 the Levi model gives all 27 sheets to relative < 10^-6 in every annulus (and below the lowest level)", AllTrue[LtList, TrueQ[b2[{20, #}]["ok"]] && b2[{20, #}]["errMu"] < 10^-6 &]];
(* run 2 (after run 1, logs/trop-b-run1.log): run 1 required the tropical SLOPES to hold to 10^-6 at t = 20 and to improve by 10^3 from t = 10 to 20;
   both FAILED (deviations up to 7e-3 at t = 20 in the annuli 39.5 .. 41.5).  The expectation was wrong, not the slopes: a pure monomial
   (tropical) slope is the limit of the local models, whose Puiseux corrections at log-distance D t from a level are e^{-r D t}, with r derived
   from the models: C (top and bottom) 1; A1 corner: bottom 1 (T = -lambda(1 + lambda + ..)), top 1/2 (T = 1/2 +- sqrt(lambda + 1/4));
   A2 corner: bottom 1/2 (T = +- sqrt(lambda)(1 +- sqrt(lambda)/2 + ..)), top 1/3 (T = lambda^{1/3}(..)).  The checks below use the bound
   10 x sum over the six levels of e^{-r D t} (r of the side of the level the point lies on).  The Levi model itself (errMu) keeps its 10^-6 check. *)
levelData = {{38, 1, 1}, {39, 1/2, 1}, {40, 1/2, 1}, {41, 1/3, 1/2}, {42, 1/2, 1}, {46, 1/3, 1/2}};   (* {level, r above, r below} *)
puiseuxBound[Lt_, tt_] := 10 Total[Table[Exp[-If[Lt > ld[[1]], ld[[2]], ld[[3]]] Abs[Lt - ld[[1]]] tt], {ld, levelData}]];
Do[Print["  t = ", tt, ": Puiseux bounds 10 sum e^{-r D t} at ", LtList, ": ", sfE /@ (puiseuxBound[#, tt] & /@ LtList)], {tt, {10, 20}}];
chk["B2: the tropical sheet slopes (27 sheets) hold within the Puiseux bound in every annulus, t = 10 and 20",
  AllTrue[Flatten[Table[{tt, Lt}, {tt, {10, 20}}, {Lt, LtList}], 1], b2[#]["errSl"] < puiseuxBound[#[[2]], #[[1]]] &]];
chk["B2: the tropical slopes of <beta, X'> (36 positive roots) hold within the Puiseux bound in every annulus, t = 10 and 20",
  AllTrue[Flatten[Table[{tt, Lt}, {tt, {10, 20}}, {Lt, LtList}], 1], b2[#]["errRootSl"] < puiseuxBound[#[[2]], #[[1]]] &]];
chk["B2: the Levi-model error on the 27 sheets decreases from t = 10 to t = 20 by at least 10^3 wherever it is above 10^-40",
  AllTrue[LtList, b2[{20, #}]["errMu"] < Max[10^-3 b2[{10, #}]["errMu"], 10^-40] &]];
ctrl["B2: with r = 1 on both sides of every level (no fractional Puiseux exponents) the bound is violated (the fractional exponents are needed)",
  Module[{bnd1 = 10 Total[Table[Exp[-Abs[#2 - ld[[1]]] #1], {ld, levelData}]] &},
   AnyTrue[Flatten[Table[{tt, Lt}, {tt, {10, 20}}, {Lt, LtList}], 1], Max[b2[#]["errSl"], b2[#]["errRootSl"]] > bnd1[#[[1]], #[[2]]] &]]];
ctrl["B2: the slope table of the neighbouring annulus fails in every annulus above the lowest level", AllTrue[Rest[LtList], Module[{Lt = #, wrong},
     wrong = Which[Lt < 38.9, 37, Lt < 39.9, 77/2, Lt < 40.9, 79/2, Lt < 41.9, 81/2, Lt < 45, 83/2, True, 44];
     Max[Abs[(slopeOf[#["mono"], wrong] & /@ sheets) - b2[{20, Lt}]["slP"]]] > 1/10 || Max[Abs[(slopeOf[Select[rmono, Function[r, r["beta"] == #]][[1, "mono"]], wrong] & /@ posRoots) - b2[{20, Lt}]["rootSlP"]]] > 1/10] &]];
(* the tables *)
slopeTable = Association[Table[Lt -> <|"sheets" -> AssociationThread[G27 -> (slopeOf[#["mono"], Lt] & /@ sheets)],
      "roots" -> AssociationThread[posRoots -> (slopeOf[Select[rmono, Function[r, r["beta"] == #]][[1, "mono"]], Lt] & /@ posRoots)]|>, {Lt, LtList}]];
Print["  slopes of the simple roots and theta per annulus (log|Lambda|/t in ", LtList, "):"];
Do[Print["    ", b, ": ", Table[slopeTable[Lt]["roots"][b], {Lt, LtList}]], {b, Join[IdentityMatrix[6], {theta}]}];
Global`pkgPut[<|"note" -> "agent trop, trop-b: B1 clean-model errors per corner {s, |<beta,X'> - model|, |d<beta,X'>/dLambda/model - 1|} at t = 10, 20; B2 annulus errors and the tropical slope tables along d (keys log|Lambda|/t).",
   "B1" -> b1, "B2" -> b2, "slopeTable" -> slopeTable, "LtList" -> LtList|>, trDir <> "/data/trop-b.m"];
Print["  wrote data/trop-b.m"];
summaryExit[];
