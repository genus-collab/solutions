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
(* frame-a.wls (agent frame, item 5, 29 Sep 2026): numerical check of the LOGIC of the identification lemma.
   Data: the cluster ray periods at h1 = -1/50 - i (route2/prod/main-results/data/e6-ray-periods.m), T = R^{-1} Pi; the derived coefficients M
   (verify/data/v-assemble.m, "Mthimble": P columns in units G_p/z, column 6 = z x (1_C coefficient), column 7 = omega coefficient).
   J-basis: J_p = z e^{(h/2)<lambda_p,X>}, J_1C = z e^{(h/2)<lambda_C,X>}, J_omega = -<alpha_3,X> e^{(h/2)<lambda_C,X>}, X = xi + t d, kappaC^h := e^{(h/2)<lambda_C,X>}.
   Sections:
     0. levels and the column scales (exact);
     1. the resonance set (exact): the poles of M in Re h < 0 are resonance points of the J^Z Frobenius recursion; none in the strip;
     2. h1 (cluster): the remainder rate c_b relative to kappaC^h, the identifiability ratios rho_bc = |rem_b|/|M_bc J_c|, a blind least-squares identification;
     3. controls with synthetic errors at h1: rate c' = 0.08 < 8|Re h1| = 0.16 (identification of the p5 column MUST FAIL) and c' = 0.30 > 0.16 (must work);
     4. the strip margins c - 8|Re h| at h1, h2, h3, h4 = -3/10 + i/5, and the existing thimbles at h3 (verify/data/hthim-*-h3.m).
   All tolerances below were fixed before the first run.  PASS/FAIL per check; exit 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
f3[x_] := ToString[NumberForm[N[x], {5, 3}]];
scr = Global`pkgSP;
myDir = scr <> "/route2/lr5/frame";
Print["frame-a.wls  ", DateString[]];
prec = 50;
va = Global`pkgGet[scr <> "/route2/lr/verify/data/v-assemble.m"]; ML = va["Mthimble"]; Rsym = va["R"];
fx = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"]; {lamP, lamC} = {"lamP", "lamC"} /. fx;
gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"]; marks = "marks" /. gd;
labels = {"1", "1'", "1''", "3", "2", "2'", "2''"};
colNames = {"E1^E2", "p1", "E4^E5", "p5", "p6", "1_C", "omega"};
dd = {1, 1, 1, 2, 3, 4}; aXi = -2 Pi I marks/24;
G1 = Gamma[h] Gamma[-2 h]/Gamma[-h]; G2 = Gamma[2 h] Gamma[-3 h]/Gamma[-h]; Gcol = {G1, G2, G1, G2, G1};
(* the coefficient multiplying J_c in the prediction, and J_c itself *)
coef[Mrow_, c_, hv_] := N[Which[c <= 5, (Mrow[[c]] /. q -> Exp[I Pi hv]) (Gcol[[c]] /. h -> hv)/(2/hv), c == 6, (Mrow[[6]] /. {q -> Exp[I Pi hv], h -> hv})/(2/hv), True, Mrow[[7]] /. q -> Exp[I Pi hv]], prec];
Jf[c_, hv_, tv_] := Module[{x = aXi + tv dd, zv = 2/hv}, N[Which[c <= 5, zv Exp[(hv/2) lamP[[c]] . x], c == 6, zv Exp[(hv/2) lamC . x], True, -x[[3]] Exp[(hv/2) lamC . x]], prec]];
kC[hv_, tv_] := N[Exp[(hv/2) lamC . (aXi + tv dd)], prec];
levels = Join[lamP . dd/2, {lamC . dd/2, lamC . dd/2}];

section["0. levels and column scales (exact)"];
Print["  levels <lambda_c/2, d> in the column order ", colNames, ": ", levels];
chk["levels are 39, 41, 40, 46, 42 (E1^E2, p1, E4^E5, p5, p6) and 38 (C pair)", levels === {39, 41, 40, 46, 42, 38, 38}];
h4 = -3/10 + I/5; h1 = -1/50 - I; h2 = -1/50 + I/2; h3 = -1/30 + I/20;
rat4 = Abs[N[Exp[(h4/2) lamP[[4]] . (aXi + 10 dd)]/Exp[(h4/2) lamC . (aXi + 10 dd)], 30]];
Print["  |kappa_p5^h / kappa_C^h| at h4 = -3/10 + i/5, t = 10: ", e2[rat4], ";  exactly e^{8 Re(h) t} e^{(pi/3) Im h} = ", e2[Exp[-24 + (Pi/3) (1/5)]]];
chk["the verify agent's number 4.6e-11 is reproduced (to 5%)", Abs[rat4/(4.6 10^-11) - 1] < 0.05];
chk["exact form: |kappa_p5^h/kappa_C^h| = e^{8 Re h t + (pi/3) Im h} (the xi-phase of kv_p5 - kv_C = alpha_4 + 2 alpha_5 is -i pi/3)", Abs[rat4/N[Exp[-24 + (Pi/3) (1/5)], 30] - 1] < 10^-20];

section["1. the resonance set of the J^Z recursion versus the poles of M in Re h < 0 (exact)"];
(* corner vectors kv = lambda/2 in root coordinates: lamP, lamC are given in root coordinates (<c, X> = c . x) *)
kvs = Join[lamP/2, {lamC/2}]; kvNames = {"E1^E2", "p1", "E4^E5", "p5", "p6", "C"};
lowerOf = <|1 -> 6, 2 -> 1, 3 -> 6, 4 -> 3, 5 -> 6|>;   (* the adjacent lower corner: E1^E2, E4^E5, p6 sit above C; p1 above E1^E2; p5 above E4^E5 *)
Do[Print["  kv_", kvNames[[c]], " - kv_", kvNames[[lowerOf[c]]], " = ", kvs[[c]] - kvs[[lowerOf[c]]]], {c, 5}];
chk["kv differences to the lower neighbour: alpha_2, 2 alpha_1, alpha_4, 2 alpha_5, alpha_6",
  Table[kvs[[c]] - kvs[[lowerOf[c]]], {c, 5}] === {{0, 1, 0, 0, 0, 0}, {2, 0, 0, 0, 0, 0}, {0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, 2, 0}, {0, 0, 0, 0, 0, 1}}];
(* resonance: h v = -beta, beta in N^6 \ 0, v = kv_c - kv_c'.  For v >= 0 with gcd g the solutions are h in -(1/g) N. *)
resSet[v_, hmin_] := If[Min[v] < 0 || Max[v] == 0, {}, With[{g = GCD @@ v}, Table[-k/g, {k, 1, Floor[-hmin g]}]]];
polesInRange[G_, hmin_] := Select[Union[Flatten[{Table[-k, {k, 1, -hmin}], Table[-k/2, {k, 1, -2 hmin}]}]], Function[hh, ! NumericQ[Quiet[G /. h -> hh]] || Quiet[Abs[N[(G /. h -> hh + 10^-12)]]] > 10^8]];
okRes = Table[Module[{rs = resSet[kvs[[c]] - kvs[[lowerOf[c]]], -3], ps = polesInRange[Gcol[[c]], -3]},
    Print["  column ", colNames[[c]], ": resonance points in [-3, 0) ", rs, ";  poles of its Gamma factor in [-3, 0) ", ps]; Sort[rs] === Sort[ps]], {c, 5}];
chk["the poles of G_p in Re h < 0 (h in [-3,0)) are exactly the resonance points h v = -beta of p with its lower neighbour", And @@ okRes];
allPairs = Flatten[Table[If[i != j, kvs[[i]] - kvs[[j]], Nothing], {i, 6}, {j, 6}], 1];
minRes = Min[Flatten[Table[Abs[resSet[v, -3]], {v, allPairs}]] /. {} -> Infinity];
Print["  smallest |h| over all resonance points h v = -beta (all ordered pairs of the six corner vectors, beta in N^6 \\ 0): ", minRes];
chk["no resonance point with |h| < 1/2: the J^Z instanton coefficients and M are pole-free on the strip -1/8 < Re h < 0", minRes == 1/2];
(* informative: the closed form does have these poles, so T_b (holomorphic for Re h < 0) forces compensating poles in the corner-expansion error terms *)
Module[{hp = -1/2 + 10^-8, Mv},
 Mv = Table[Abs[coef[ML[[b]], 2, hp]], {b, 7}];
 Print["  informative: |M_{b,p1}| at h = -1/2 + 1e-8 for b = ", labels, ": ", e2 /@ Mv, "  (a genuine pole of the thimble coefficients at a resonance point)"]];

section["2. h1 = -1/50 - i: the cluster thimbles T = R^{-1} Pi"];
rp = Global`pkgGet[scr <> "/route2/prod/main-results/data/e6-ray-periods.m"]; perRay = "perRay" /. rp;
chk["the cluster data are at h1 = -1/50 - i", ("h" /. rp) === h1];
tAll = Sort[Intersection @@ Table[#["t"] & /@ ("samples" /. perRay[[k + 1]]), {k, 0, 6}]];
tGrid = Select[tAll, # >= 4 &];
Print["  common t grid: ", Length[tAll], " points in [", First[tAll], ", ", Last[tAll], "]; used t >= 4: ", Length[tGrid], " points"];
Rnum = N[Rsym /. q -> Exp[I Pi h1], 60];
Tclus = Association[Table[tv -> LinearSolve[Rnum, Table[SelectFirst["samples" /. perRay[[k + 1]], #["t"] == tv &]["period"], {k, 0, 6}]], {tv, tGrid}]];
coef1 = Table[coef[ML[[b]], c, h1], {b, 7}, {c, 7}];
Jt1 = Association[Table[tv -> Table[Jf[c, h1, tv], {c, 7}], {tv, tGrid}]];
rem1[b_, tv_] := Tclus[tv][[b]] - coef1[[b]] . Jt1[tv];
(* 2a: the column scales at h1 *)
Do[Print["  t = ", tv, ": |M_bc J_c| / |kappaC^h| for row T[1]: ", e2 /@ (Abs[coef1[[1]] Jt1[tv]]/Abs[kC[h1, tv]]), "  (8|Re h1| t = ", N[8/50 tv], ")"], {tv, {10, 20}}];
(* 2b: the remainder rate relative to kappaC^h: log(|rem|/(t |kappaC|)) = a - c t on t in [8, 20] *)
fitRate[pts_] := Module[{A = Table[{1, p[[1]]}, {p, pts}], y = pts[[All, 2]], sol}, sol = LeastSquares[N[A], N[y]]; -sol[[2]]];
fitRate3[pts_] := Module[{A = Table[{1, Log[p[[1]]], p[[1]]}, {p, pts}], y = pts[[All, 2]], sol}, sol = LeastSquares[N[A], N[y]]; {sol[[2]], -sol[[3]]}];
tFit = Select[tGrid, 8 <= # <= 20 &];
rates = Table[Module[{pts = Table[{tv, Log[Abs[rem1[b, tv]]/(tv Abs[kC[h1, tv]])]}, {tv, tFit}], pts3},
    pts3 = Table[{tv, Log[Abs[rem1[b, tv]]/Abs[kC[h1, tv]]]}, {tv, tFit}];
    {fitRate[pts], fitRate3[pts3]}], {b, 7}];
Do[Print["  T[", labels[[b]], "]: |rem|/|kappaC^h| at t = 8, 12, 16, 20: ", e2 /@ Table[Abs[rem1[b, tv]]/Abs[kC[h1, tv]], {tv, {8, 12, 16, 20}}],
   ";  fitted rate c (model t e^{-c t}) = ", f3[rates[[b, 1]]], ";  free fit t^m e^{-c t}: m = ", f3[rates[[b, 2, 1]]], ", c = ", f3[rates[[b, 2, 2]]]], {b, 7}];
chk["h1: every row's remainder decays like t e^{-c t} |kappaC^h| with c in [0.7, 1.3] (the C-level correction rate 1 of Lemma 1)", And @@ Table[0.7 <= rates[[b, 1]] <= 1.3, {b, 7}]];
(* 2c: identifiability ratios rho_bc = |rem_b| / |M_bc J_c| *)
rho[b_, c_, tv_] := Abs[rem1[b, tv]]/Abs[coef1[[b, c]] Jt1[tv][[c]]];
nz = Select[Flatten[Table[{b, c}, {b, 7}, {c, 7}], 1], Abs[coef1[[#[[1]], #[[2]]]]] > 10^-30 &];
Print["  nonzero coefficients: ", Length[nz], " of 49"];
Do[Print["  T[", labels[[b]], "]: rho_bc at t = 12 / 20 for columns ", colNames, ": ", Table[e2[rho[b, c, 12]] <> "/" <> e2[rho[b, c, 20]], {c, 7}]], {b, 7}];
Module[{slopes = Table[Module[{pts = Table[{tv, Log[rho[bc[[1]], bc[[2]], tv]]}, {tv, tFit}]}, {bc, -fitRate[pts]}], {bc, nz}]},
 Print["  fitted slopes d log(rho_bc)/dt on [8,20] for the p5 column: ", Table[labels[[s[[1, 1]]]] <> " " <> f3[s[[2]]], {s, Select[slopes, #[[1, 2]] == 4 &]}],
  ";  predicted -(c_b - |Re h1| (46 - 38)) = ", Table[f3[-(rates[[b, 1]] - 8/50)], {b, 7}]]];
(* a-priori estimate (from the calibration dev 5e-5 at t = 10 and the exact column scales): worst case T[1], p5 column, rho ~ 2e-3 at t = 20 *)
chk["h1: every column is visible above the remainder at t = 20: max rho_bc(20) < 0.1", Max[Table[rho[bc[[1]], bc[[2]], 20], {bc, nz}]] < 10^-1];
chk["h1: rho_bc(20) < rho_bc(12)/100 for every nonzero (b, c) (the ratios decay, as the lemma requires)", And @@ Table[rho[bc[[1]], bc[[2]], 20] < rho[bc[[1]], bc[[2]], 12]/100, {bc, nz}]];
(* 2d: BLIND identification: least squares of T_b(t) on the 7 functions J_c(t) over windows [t0, t0 + 4] (17 points), nothing about M used *)
blind[Tfun_, hv_, t0_] := Module[{tw = Select[tAll, t0 <= # <= t0 + 4 &], A, B},
   A = Table[Table[Jf[c, hv, tv], {c, 7}]/Abs[kC[hv, tv]], {tv, tw}];
   B = Table[Tfun[tv]/Abs[kC[hv, tv]], {tv, tw}];
   LeastSquares[A, B]];
blindErr = Table[Module[{fits = Table[t0 -> blind[Tclus[#][[b]] &, h1, t0], {t0, {6, 8, 12, 16}}]},
    Table[t0 -> Abs[(t0 /. fits) - coef1[[b]]]/Abs[coef1[[b]]], {t0, {6, 8, 12, 16}}]], {b, 7}];
Do[Print["  blind LS, T[", labels[[b]], "]: max over columns of |m_c - M_bc|/|M_bc| for windows t0 = 6, 8, 12, 16: ", Table[e2[Max[t0 /. blindErr[[b]]]], {t0, {6, 8, 12, 16}}],
   ";  p5 column: ", Table[e2[(t0 /. blindErr[[b]])[[4]]], {t0, {6, 8, 12, 16}}]], {b, 7}];
(* the blind-fit error scales like rho (the window geometry is shift-invariant up to the factor t of J_omega): predicted decrease from t0 = 8 to 16 ~ e^{-0.84 x 8} for p5 *)
chk["h1: the blind-fit error decreases by at least 10x from the window at t0 = 8 to t0 = 16, for every one of the 49 coefficients",
  And @@ Flatten[Table[(16 /. blindErr[[b]])[[c]] < (8 /. blindErr[[b]])[[c]]/10, {b, 7}, {c, 7}]]];
Print["  (informative) max blind-fit relative error over the 49 coefficients, windows t0 = 6, 8, 12, 16: ", Table[e2[Max[Table[(t0 /. blindErr[[b]]), {b, 7}]]], {t0, {6, 8, 12, 16}}]];

section["3. controls: synthetic errors of rate c' relative to kappaC^h added to the cluster thimbles at h1 (column gap for p5: 8|Re h1| = 0.16)"];
(* E_b(t) = eta S_b kappaC^h(t) e^{-c' t} e^{i t}, S_b = 10 |M_b,omega| (the row's scale: J_omega ~ t kappaC^h); eta chosen (a priori) so that E dominates the true remainder on [12, 20] *)
Srow = Table[10 Abs[coef1[[b, 7]]], {b, 7}];
synth[cp_, eta_] := Function[{b, tv}, Tclus[tv][[b]] + eta Srow[[b]] kC[h1, tv] Exp[-cp tv] Exp[I tv]];
Do[Module[{cp = cc[[1]], eta = cc[[2]], Ts, dom, slopes, pred = 8/50 - cc[[1]], bl},
   Ts = synth[cp, eta];
   dom = Min[Table[Abs[eta Srow[[b]] kC[h1, tv] Exp[-cp tv]]/Abs[rem1[b, tv]], {b, 7}, {tv, Select[tGrid, 12 <= # <= 20 &]}]];
   slopes = Table[-fitRate[Table[{tv, Log[Abs[Ts[b, tv] - coef1[[b]] . Jt1[tv]]/Abs[coef1[[b, 4]] Jt1[tv][[4]]]]}, {tv, Select[tGrid, 12 <= # <= 20 &]}]], {b, 7}];
   bl = Table[{Abs[blind[Ts[b, #] &, h1, 8][[4]] - coef1[[b, 4]]]/Abs[coef1[[b, 4]]], Abs[blind[Ts[b, #] &, h1, 16][[4]] - coef1[[b, 4]]]/Abs[coef1[[b, 4]]]}, {b, 7}];
   Print["  c' = ", N[cp], ", eta = ", N[eta], ": synthetic error / true remainder >= ", e2[dom], " on [12, 20];  slopes of log rho_{b,p5}: ", f3 /@ slopes, " (predicted ", f3[pred], ")"];
   Print["     blind-fit relative error of the p5 coefficient, windows t0 = 8 -> 16: ", Table[e2[bl[[b, 1]]] <> " -> " <> e2[bl[[b, 2]]], {b, 7}]];
   chk["c' = " <> ToString[N[cp]] <> ": the synthetic error dominates the true remainder by >= 100 on [12, 20] (the test measures the synthetic error)", dom >= 100];
   chk["c' = " <> ToString[N[cp]] <> ": fitted slopes of log rho_{b,p5} within 0.05 of the predicted 8|Re h1| - c' = " <> ToString[N[pred]], Max[Abs[slopes - pred]] < 0.05];
   If[cp < 8/50,
    ctrl["c' = 0.08 < 0.16 (errors larger than the column gap): identification of the p5 column FAILS -- rho_{b,p5} grows and the blind p5 error grows from t0 = 8 to 16, in every row",
     And @@ Table[slopes[[b]] > 0 && bl[[b, 2]] > bl[[b, 1]], {b, 7}]],
    chk["c' = 0.30 > 0.16: identification of the p5 column works -- rho_{b,p5} decays and the blind p5 error decreases from t0 = 8 to 16, in every row",
     And @@ Table[slopes[[b]] < 0 && bl[[b, 2]] < bl[[b, 1]], {b, 7}]]]],
  {cc, {{2/25, 1}, {3/10, 10}}}];

section["4. the strip margin c - 8|Re h| (c = 1) and the existing thimbles at h3 = -1/30 + i/20"];
Do[Module[{hv = hh[[2]]}, Print["  ", hh[[1]], " = ", ts[hv], ": 8|Re h| = ", f3[8 Abs[Re[hv]]], ", margin 1 - 8|Re h| = ", f3[1 - 8 Abs[Re[hv]]],
    ";  at t = 10: |kappa_p5^h/kappa_C^h| = ", e2[Abs[N[Exp[(hv/2) (lamP[[4]] - lamC) . (aXi + 10 dd)], 20]]], " versus a C-level remainder t e^{-t} = ", e2[10 Exp[-10.]]]],
  {hh, {{"h1", h1}, {"h2", h2}, {"h3", h3}, {"h4", h4}}}];
Module[{files = FileNames["hthim-*-h3.m", scr <> "/route2/lr/verify/data"], rows = {}},
 Do[Module[{d = Global`pkgGet[f], b, tv, cf, Jv, rem, rh},
    b = First[Flatten[Position[labels, d["label"]]]]; tv = d["t"];
    cf = Table[coef[ML[[b]], c, h3], {c, 7}]; Jv = Table[Jf[c, h3, tv], {c, 7}]; rem = d["T"] - cf . Jv;
    rh = Table[If[Abs[cf[[c]]] > 10^-30, Abs[rem]/Abs[cf[[c]] Jv[[c]]], 0], {c, 7}];
    Print["  h3, T[", d["label"], "], t = ", tv, ": |rem|/|kappaC^h| = ", e2[Abs[rem]/Abs[kC[h3, tv]]], ";  rho_c = ", e2 /@ rh];
    AppendTo[rows, Max[rh]]], {f, files}];
 chk["h3 (Re h = -1/30, margin 0.73): at t = 8-10 every column of every available thimble is already identifiable, max rho < 1e-2", Length[rows] >= 3 && Max[rows] < 10^-2]];

Global`pkgPut[<|"h1" -> h1, "rates" -> rates, "levels" -> levels, "minResonance" -> minRes,
   "rhoH1" -> Association[Table[bc -> {rho[bc[[1]], bc[[2]], 12], rho[bc[[1]], bc[[2]], 20]}, {bc, nz}]], "blindErr" -> blindErr|>, myDir <> "/data/frame-a.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
