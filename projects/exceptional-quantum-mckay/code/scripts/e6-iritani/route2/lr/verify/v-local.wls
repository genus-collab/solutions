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
(* v-local.wls (agent verify, 29 Sep 2026): own quadratures of the local integrals whose branch choices carry the sign and phase information
   (the plateau integrals K_C-+ and the A2 pieces), from their DEFINITIONS in trop's conventions.md, at exponents not used by agents corner/global.
   (a) K_C-(h; Q), K_C+(h; Q): the ray lambda = (1 -+ r)^2 s, s >= 1, log lambda = 2 Log(1 -+ r) + log s, on the root Z of Z^2 - (1 + Q - lambda) Z + Q
       with |Z| > |r|, integrand lambda^h dlog(Z^2/Q); against (i) the y-integral int_0^oo y^(-h-1) (1+y)^h (y+Q)^h dy (my derivation of K_C+: Z = -y),
       (ii) K_C- - K_C+ = 2 pi i 2F1(-h,-h;1;Q), (iii) the leading forms x3 - 2 H_{-1-h} (+ 2 pi i) with x3 = t - i pi/4 (xi included), Q = e^{-x3}.
   (b) K_A2 (outward canonical, Im T_a > 0) and the passages P0[T_1], P0[T_2], P0[T_3] (lambda = -sigma, gap 0, FP ends), against the Beta forms of
       v-assemble.wls.
   Controls: the other root (|Z| < |r|) gives -K; H_h in place of H_{-1-h}; the principal log of lambda in place of the ray log for C- (misses when the
   branch matters); the lower complex root for P0[T_2]. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
WP = 40; PG = 24;
Print["v-local.wls  ", DateString[]];

section["(a) the plateau integrals K_C-+ from their definition"];
(* the root with |Z| > |r| (flag big = True) or |Z| < |r| *)
(* run 2: the small root is computed as Q/(big root) (run 1 took it from (b -+ dsc)/2 and lost it to cancellation at large s) *)
zRoot[lam_, Q_, big_] := Module[{b = 1 + Q - lam, dsc, z1, z2, zb}, dsc = Sqrt[b^2 - 4 Q]; z1 = (b + dsc)/2; z2 = (b - dsc)/2;
   zb = If[Abs[z1] >= Abs[z2], z1, z2];
   If[big, zb, Q/zb]];
(* K along the ray from lamStar: s in [1, 2] with s = 1 + u^2, then s >= 2 in v = log s with the pure slope 2 lambda^h ds/s subtracted and added exactly *)
KC[hv_, Q_, r_, sgn_, big_: True, logMode_: "ray"] := Module[{ls = (1 + sgn r)^2, L0, lg, f, g, I1, I2, tail},
   L0 = If[logMode === "ray", 2 Log[1 + sgn r], Log[(1 + sgn r)^2]];
   lg[s_] := L0 + Log[s];
   (* dlog(Z^2/Q)/ds = -2 lamStar/(Z - Q/Z) *)
   f[u_?NumericQ] := Module[{s = 1 + u^2, z}, z = zRoot[ls s, Q, big]; Exp[hv lg[s]] (-2 ls/(z - Q/z)) 2 u];
   g[v_?NumericQ] := Module[{s = Exp[v], z}, z = zRoot[ls s, Q, big]; (Exp[hv lg[s]] (-2 ls/(z - Q/z)) - If[big, 1, -1] 2 Exp[hv lg[s]]/s) s];
   I1 = NIntegrate[f[u], {u, 0, 1/1000, 1/10, 1}, WorkingPrecision -> WP, PrecisionGoal -> PG, MaxRecursion -> 30];
   I2 = NIntegrate[g[v], {v, Log[2], 5, 20, 80}, WorkingPrecision -> WP, PrecisionGoal -> PG, MaxRecursion -> 30];
   tail = If[big, 1, -1] (-2 Exp[hv lg[2]]/hv);
   I1 + I2 + tail];
(* int_0^oo y^(-h-1) phi(y) dy, phi = (1+y)^h (y+Q)^h: [0, A] with phi(0) = Q^h subtracted, [A, B] in log y, [B, oo) with y^(2h) subtracted *)
Ky[hv_, Q_] := Module[{A = Abs[Q], B = 10, phi, i1, i2, i3},
   phi[y_] := (1 + y)^hv (y + Q)^hv;
   i1 = NIntegrate[y^(-hv - 1) (phi[y] - Q^hv), {y, 0, A}, WorkingPrecision -> WP, PrecisionGoal -> PG, MaxRecursion -> 40] + Q^hv A^(-hv)/(-hv);
   i2 = NIntegrate[Exp[-hv v] phi[Exp[v]], {v, Log[A], Log[B]}, WorkingPrecision -> WP, PrecisionGoal -> PG, MaxRecursion -> 40];
   i3 = NIntegrate[Exp[-hv v] (phi[Exp[v]] - Exp[2 hv v]), {v, Log[B], 300}, WorkingPrecision -> WP, PrecisionGoal -> PG, MaxRecursion -> 40] - B^hv/hv;
   i1 + i2 + i3];
resC = {};
Do[Module[{x3 = tv - I Pi/4, Q, r, Kp, Km, Kpy, F, lead, KpOther, KmPrinc},
   Q = Exp[-x3]; r = Exp[-x3/2]; {Q, r} = SetPrecision[{Q, r}, 60];
   Kp = KC[hv, Q, r, +1]; Km = KC[hv, Q, r, -1]; Kpy = Ky[hv, Q];
   F = Hypergeometric2F1[-hv, -hv, 1, Q];
   lead = x3 - 2 HarmonicNumber[-1 - hv];
   Print["  h = ", ts[hv], ", t = ", tv, " (|Q| = ", e2[Q], "):  K_C+ = ", N[Kp, 15], ",  K_C- = ", N[Km, 15]];
   Print["     |K_C+(ray) - K_C+(y-integral)| / |K| = ", e2[Abs[Kp - Kpy]/Abs[Kp]], ";  |K_C- - K_C+ - 2 pi i F| / |K| = ", e2[Abs[Km - Kp - 2 Pi I F]/Abs[Kp]],
    ";  |K_C+ - (x3 - 2H)| = ", e2[Abs[Kp - lead]], ",  |K_C- - (x3 - 2H + 2 pi i)| = ", e2[Abs[Km - lead - 2 Pi I]], "  (|Q x3| = ", e2[Q x3], ")"];
   chk["h = " <> ts[hv] <> ", t = " <> ts[tv] <> ": the ray definition of K_C+ equals the y-integral (Z = -y deformation) to 1e-18", Abs[Kp - Kpy]/Abs[Kp] < 10^-18];
   chk["h = " <> ts[hv] <> ", t = " <> ts[tv] <> ": K_C- - K_C+ = +2 pi i 2F1(-h,-h;1;Q) to 1e-18 (the sign that gives R = +2i q^6)", Abs[Km - Kp - 2 Pi I F]/Abs[Kp] < 10^-18];
   chk["h = " <> ts[hv] <> ", t = " <> ts[tv] <> ": leading forms x3 - 2 H_{-1-h} and x3 - 2 H_{-1-h} + 2 pi i hold to 100 |Q x3|",
    Abs[Kp - lead] < 100 Abs[Q x3] && Abs[Km - lead - 2 Pi I] < 100 Abs[Q x3]];
   ctrl["h = " <> ts[hv] <> ", t = " <> ts[tv] <> ": H_h in place of H_{-1-h} misses K_C+ by more than 1e-3", Abs[Kp - (x3 - 2 HarmonicNumber[hv])] > 10^-3];
   If[tv == 12,
    KpOther = KC[hv, Q, r, +1, False];
    ctrl["h = " <> ts[hv] <> ": the other root |Z| < |r| gives -K_C+ (not K_C+)", Abs[KpOther + Kp]/Abs[Kp] < 10^-15 && Abs[KpOther - Kp]/Abs[Kp] > 1];
    KmPrinc = KC[hv, Q, r, -1, True, "principal"];
    Print["     principal-log control for K_C-: |difference| / |K| = ", e2[Abs[KmPrinc - Km]/Abs[Km]], " (the ray log 2 Log(1 - r) and the principal Log((1-r)^2) agree when |arg(1-r)| < pi/2, as here)"]];
   AppendTo[resC, <|"h" -> hv, "t" -> tv, "KCp" -> Kp, "KCm" -> Km, "KCpY" -> Kpy, "F" -> F|>]],
  {hv, {-1/30 + I/20, -2/5 + 3 I/5}}, {tv, {12, 16}}];

section["(b) K_A2 and the gap-0 passages of the A2 model from their definitions"];
(* run 2: the three roots by the radical formulas (Solve once), evaluated numerically (run 1 called NSolve at every node and ran out of time) *)
cubicSym = T /. Solve[T^3 - T^2 + LL == 0, T];
cubicRoots[lam_] := Module[{r = N[cubicSym /. LL -> SetPrecision[lam, WP + 10], WP + 10]}, r];
beta[a_, b_] := Gamma[a] Gamma[b]/Gamma[a + b];
resA = {};
Do[Module[{qv = Exp[I Pi hv], KA2, P1, P2, P3, P2wrong, fa, ga, fp, gp, fpw, sg, I1, I2, a0 = 1/100},
   (* K_A2: lambda = 4 s/27 real, T_a the root with Im > 0; dlog(T_a/T_b) = 2 i Im(T_a'/T_a) ds, T_a' = -(4/27)/(3 T_a^2 - 2 T_a) *)
   fa[u_?NumericQ] := Module[{s = 1 + u^2, ta}, ta = Last[SortBy[cubicRoots[4 s/27], Im]];
     (4 s/27)^hv 2 I Im[(-(4/27)/(3 ta^2 - 2 ta))/ta] 2 u];
   (* run 3: for large lambda the radical formulas cancel catastrophically; the upper root is Newton-polished from lambda^(1/3) e^(i pi/3) + 1/3 *)
   taBig[lam_] := Block[{$MinPrecision = WP + 10, $MaxPrecision = WP + 10}, Nest[# - (#^3 - #^2 + lam)/(3 #^2 - 2 #) &, SetPrecision[lam^(1/3) Exp[I Pi/3] + 1/3, WP + 10], 40]];
   ga[v_?NumericQ] := Module[{s = Exp[v], ta}, ta = If[v < 8, Last[SortBy[cubicRoots[4 s/27], Im]], taBig[SetPrecision[4 s/27, WP + 10]]];
     (4 s/27)^hv 2 I Im[(-(4/27)/(3 ta^2 - 2 ta))/ta] s];
   KA2 = NIntegrate[fa[u], {u, 0, 1/10, 1}, WorkingPrecision -> WP, PrecisionGoal -> PG] + NIntegrate[ga[v], {v, Log[2], 10, 40, 400}, WorkingPrecision -> WP, PrecisionGoal -> PG, MaxRecursion -> 30];
   (* passages: lambda = -sigma, lambda^h = q sigma^h; the sheet T_i solves T^3 - T^2 - sigma = 0: T_1 real > 1, T_2 Im > 0, T_3 Im < 0;
      dT/dsigma = 1/(3 T^2 - 2 T); FP at sigma -> 0 (continuation from Re h > 0) and the top slope subtracted *)
   sg[i_, sig_] := Module[{rts = cubicRoots[-sig]}, Switch[i, 1, First[SortBy[rts, Abs[Im[#]] &]], 2, Last[SortBy[rts, Im]], 3, First[SortBy[rts, Im]]]];
   (* bottom slopes of dlog T_i: T_1 -> 1 (slope 0), T_2, T_3 ~ -+ i sqrt(sigma) (slope 1/2); top slope 1/3 for all *)
   fp[i_, sig_?NumericQ] := Module[{tt = sg[i, sig]}, qv sig^hv (1/(3 tt^2 - 2 tt))/tt];
   P1 = Table[Module[{bs = If[i == 1, 0, 1/2]},
      NIntegrate[fp[i, sig] - qv bs sig^(hv - 1), {sig, 0, a0/100, a0}, WorkingPrecision -> WP, PrecisionGoal -> PG, MaxRecursion -> 40] + qv bs a0^hv/hv +
       NIntegrate[(fp[i, Exp[v]] - qv (1/3) Exp[v (hv - 1)]) Exp[v], {v, Log[a0], 0, 5, 20, 100, 400}, WorkingPrecision -> WP, PrecisionGoal -> PG, MaxRecursion -> 30] -
       qv (1/3) a0^hv/hv], {i, 3}];
   {P1, P2, P3} = P1;
   Print["  h = ", ts[hv], ":  K_A2 = ", N[KA2, 15], ";  P0[T_1], P0[T_2], P0[T_3] = ", N[{P1, P2, P3}, 12]];
   Module[{KA2b = -2 I Sin[Pi hv] Gamma[-3 hv] Gamma[1 + hv]/Gamma[1 - 2 hv], P1b = qv beta[-3 hv, 1 + hv], P2b = qv^2 beta[2 hv, -3 hv], P3b = beta[2 hv, -3 hv], d},
    d = {Abs[KA2/KA2b - 1], Abs[P1/P1b - 1], Abs[P2/P2b - 1], Abs[P3/P3b - 1]};
    Print["     relative deviations from the Beta forms (K_A2, P0[T_1], P0[T_2], P0[T_3]): ", e2 /@ d, ";  sum of the three passages / |P0[T_1]|: ", e2[Abs[P1 + P2 + P3]/Abs[P1]]];
    chk["h = " <> ts[hv] <> ": K_A2 and the three A2 passages equal their Beta forms to 1e-15", Max[d] < 10^-15];
    ctrl["h = " <> ts[hv] <> ": the conjugate sheet (T_3 for T_2) misses q^2 B(2h,-3h) by more than 1e-3 (the lift of the upper sheet is q^2)", Abs[P3/P2b - 1] > 10^-3]];
   AppendTo[resA, <|"h" -> hv, "KA2" -> KA2, "P0" -> {P1, P2, P3}|>]],
  {hv, {-1/30 + I/20}}];

Global`pkgPut[<|"C" -> resC, "A2" -> resA|>, Global`pkgSP <> "/route2/lr/verify/data/v-local.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
