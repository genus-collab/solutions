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
(* global-b.wls (agent "global", 29 Sep 2026): numerical checks, by quadrature along the actual local paths, of the closed forms used by the
   rules of global-lib.wl (they are derived there by Beta integrals and the reflection / duplication formulas; these are independent
   evaluations at two values of h):
     A1 passage, gap 0, sheet T_L (lambda > 0, real log):       FP int lambda^h dlog(T/(1-T)) = -2 g1,        g1 = Gamma(h) Gamma(-2h)/Gamma(-h)
     A2 passage, gap 0 (lambda = -s, log lambda = log s + i pi): FP int lambda^h dlog T_i = -(1+q^2) g2, q^2 g2, g2  for T_1, T_2 (Im > 0), T_3,
                                                                  g2 = Gamma(2h) Gamma(-3h)/Gamma(-h)
     K_A1^in = (1 + q^2) g1,   K_A2^in = (q^2 + 1 + q^-2) g2      (the inward halves of conventions.md section 4)
     K_C+(h;Q) -> x_3 - 2 H_{-1-h},  K_C-(h;Q) -> x_3 - 2 H_{-1-h} + 2 pi i   as Q = r^2 -> 0 (r = e^{-x_3/2}, x_3 = t - i pi/4)
   FP: at each infinite end the leading power is subtracted and its analytic continuation added. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sfE[x_] := ToString[ScientificForm[N[Abs[x], 3], NumberFormat -> (Row[{#1, "e", #3}] &)]];
Print["global-b.wls  ", DateString[]];
wp = 40; tolQ = 10^-20;
nint[f_, {v_, a_, b_}, brk_: {}] := NIntegrate[f, Evaluate[Join[{v, a}, brk, {b}]], WorkingPrecision -> wp, PrecisionGoal -> 25, AccuracyGoal -> 30,
   MaxRecursion -> 60, Method -> "GlobalAdaptive"];
rel[a_, b_] := Abs[a/b - 1];
results = <||>;

Do[Module[{h = hh, q, g1, g2, PA1, V1, V2, V3, KA1in, KA2in, f},
  section["h = " <> ToString[hh, InputForm]];
  q = Exp[I Pi h]; g1 = Gamma[h] Gamma[-2 h]/Gamma[-h]; g2 = Gamma[2 h] Gamma[-3 h]/Gamma[-h];
  (* A1 passage on T_L, gap 0: T in (1, oo), lambda = T (T - 1), integrand lambda^h dT/(T (1 - T)) = -(T (T-1))^(h-1) dT *)
  PA1 = nint[-((T (T - 1))^(h - 1) - (T - 1)^(h - 1)), {T, 1, 2}] - 1/h + nint[-(T (T - 1))^(h - 1), {T, 2, Infinity}];
  chk["A1 passage (gap 0, T_L) = -2 g1:  rel. dev. " <> sfE[rel[PA1, -2 g1]], rel[PA1, -2 g1] < tolQ];
  ctrl["A1 passage is not -2 q^2 g1 (the gap-1 value)", rel[PA1, -2 q^2 g1] > 10^-3];
  (* A2 passage, gap 0: lambda = -s; T_1 real > 1: s = T^3 - T^2, lambda^h dlog T = q (T^3 - T^2)^h dT/T *)
  (* top: subtract T^(3h-1) on (2, oo) and add its continuation -2^(3h)/(3h) *)
  V1 = q (nint[(T^3 - T^2)^h/T, {T, 1, 2}] + nint[(T^3 - T^2)^h/T - T^(3 h - 1), {T, 2, Infinity}] - 2^(3 h)/(3 h));
  (* T_2, T_3: the complex roots of T^3 - T^2 - s = 0 (Im > 0, Im < 0 along the whole path), parametrised by s;
     dlog T/ds = 1/(T^2 (3 T - 2));  bottom: ~ s^(h-1)/2, top: ~ s^(h-1)/3 *)
  (* run 1 subtracted only the leading power at each end: the remainders s^(h-1/2) (bottom) and s^(h-4/3) (top) were too singular / too slow for
     the quadrature (agreement only 1e-6 .. 1e-16).  Run 2 subtracts two terms at each end (T^3 - T^2 = s gives T^2 (3T - 2) = 3 s + T^2):
       bottom (T = sg i s^(1/2) - s/2 + ..):  f = q s^(h-1)/2 + sg i q s^(h-1/2)/4 + O(s^h),  and s = u^4 on (0, 1);
       top (T = w s^(1/3) + 1/3 + .., w = e^(2 pi i/3) for T_2, e^(-2 pi i/3) for T_3):  f = q s^(h-1)/3 - q w^2 s^(h-4/3)/9 + O(s^(h-5/3)). *)
  Module[{rt, fB, fT},
   rt[s_?NumericQ, sg_] := Module[{r = T /. NSolve[T^3 - T^2 - SetPrecision[s, wp] == 0, T, WorkingPrecision -> wp]}, First[Select[r, sg Im[#] > 0 &]]];
   fB[u_?NumericQ, sg_] := With[{s = SetPrecision[u, wp]^4}, With[{T = rt[s, sg]}, (q s^h/(3 s + T^2) - q s^(h - 1)/2 - sg I q s^(h - 1/2)/4) 4 u^3]];
   fT[s_?NumericQ, sg_] := With[{T = rt[s, sg], w = Exp[sg 2 Pi I/3]}, q s^h/(3 s + T^2) - q s^(h - 1)/3 + q w^2 s^(h - 4/3)/9];
   V2 = nint[fB[u, 1], {u, 0, 1}] + q/(2 h) + I q/(4 (h + 1/2)) + nint[fT[s, 1], {s, 1, Infinity}, {10, 10^3}] - q/(3 h) - q Exp[2 Pi I/3]^2/(9 (1/3 - h));
   V3 = nint[fB[u, -1], {u, 0, 1}] + q/(2 h) - I q/(4 (h + 1/2)) + nint[fT[s, -1], {s, 1, Infinity}, {10, 10^3}] - q/(3 h) - q Exp[-2 Pi I/3]^2/(9 (1/3 - h))];
  chk["A2 passage gap 0, dlog T_1 = -(1 + q^2) g2:  rel. dev. " <> sfE[rel[V1, -(1 + q^2) g2]], rel[V1, -(1 + q^2) g2] < tolQ];
  chk["A2 passage gap 0, dlog T_2 (Im > 0) = q^2 g2:  rel. dev. " <> sfE[rel[V2, q^2 g2]], rel[V2, q^2 g2] < tolQ];
  chk["A2 passage gap 0, dlog T_3 (Im < 0) = g2:  rel. dev. " <> sfE[rel[V3, g2]], rel[V3, g2] < tolQ];
  chk["A2: the three passages sum to 0 (T_1 T_2 T_3 = lambda, FP of a pure power):  |sum|/|g2| = " <> sfE[(V1 + V2 + V3)/g2], Abs[(V1 + V2 + V3)/g2] < tolQ];
  ctrl["the T_2 and T_3 values are not exchanged (V(T_2) differs from g2)", rel[V2, g2] > 10^-3];
  (* inward halves *)
  KA1in = q (nint[(T (1 - T))^(h - 1) - (1 - T)^(h - 1), {T, 1/2, 1}] + (1/2)^h/h);
  chk["K_A1^in = (1 + q^2) g1:  rel. dev. " <> sfE[rel[KA1in, (1 + q^2) g1]], rel[KA1in, (1 + q^2) g1] < tolQ];
  (* run 2: two terms subtracted at T -> 0 (T^(2h-1) (1 - h T)) *)
  KA2in = nint[(T^2 (1 - T))^h/T, {T, 2/3, 1}] + nint[(T^2 (1 - T))^h/T - T^(2 h - 1) (1 - h T), {T, 0, 2/3}] + (2/3)^(2 h)/(2 h) -
    h (2/3)^(2 h + 1)/(2 h + 1);
  chk["K_A2^in = (q^2 + 1 + q^-2) g2:  rel. dev. " <> sfE[rel[KA2in, (q^2 + 1 + q^-2) g2]], rel[KA2in, (q^2 + 1 + q^-2) g2] < tolQ];
  ctrl["K_A2^in is not the outward K_A2 = (q^2 - q^-2) g2", rel[KA2in, (q^2 - q^-2) g2] > 10^-3];
  (* the consistency of the halves with the passages (the identities used in the report) *)
  chk["-K_A1^in + K_A1 = passage gap 0 on T_L and -K_A1^in - K_A1 = passage gap 1 (exact identities in q)",
   Simplify[-(1 + q^2) + (q^2 - 1) - (-2)] === 0 && Simplify[-(1 + q^2) - (q^2 - 1) - (-2 q^2)] === 0];
  results[hh] = <|"PA1" -> PA1, "V" -> {V1, V2, V3}, "KA1in" -> KA1in, "KA2in" -> KA2in|>],
 (* two generic h with -1/2 < Re h < 0: the subtracted integrals then converge fast at both ends (the identities are analytic in h) *)
 {hh, {-3/10 + I/5, -2/5 - 7 I/10}}];

(* ---------- the C integrals as Q -> 0 ---------- *)
section["K_C+- as Q -> 0"];
KC[h_, sgn_, tq_] := Module[{x3 = tq - I Pi/4, r, Q, lst, lgl, Zof, f, g, sM = 2, i1, i2, br},
   r = Exp[-x3/2]; Q = r^2; lst = (1 + sgn r)^2; lgl = 2 Log[1 + sgn r];
   (* the root of Z^2 - (1 + Q - lambda) Z + Q = 0 with |Z| > |r| *)
   Zof[lam_] := Module[{b = 1 + Q - lam, d}, d = Sqrt[b^2 - 4 Q]; First[MaximalBy[{(b + d)/2, (b - d)/2}, Abs]]];
   (* lambda = lst s, s = 1 + u^2;  2 lambda^h dlog Z = 2 lambda^h (-Z/(Z^2 - Q)) lst ds *)
   f[u_?NumericQ] := Module[{s = 1 + SetPrecision[u, wp]^2, Z}, Z = Zof[lst s]; 2 Exp[h (lgl + Log[s])] (-Z/(Z^2 - Q)) lst 2 u];
   br = Select[Sqrt[Abs[r]] {1/10, 1, 3, 10, 100, 1000}, # < 1 &];
   i1 = NIntegrate[f[u], Evaluate[Join[{u, 0}, br, {1}]], WorkingPrecision -> wp, PrecisionGoal -> 20, AccuracyGoal -> 30, MaxRecursion -> 80];
   (* run 1 wrote this integrand inline: NIntegrate evaluated it symbolically first and MaximalBy then fixed ONE root formula for all s (the wrong
      one for large s).  Run 2: a numeric-only function. *)
   g[s_?NumericQ] := Module[{sp = SetPrecision[s, wp], Z}, Z = Zof[lst sp]; 2 Exp[h (lgl + Log[sp])] (-Z/(Z^2 - Q)) lst - 2 Exp[h lgl] sp^(h - 1)];
   i2 = NIntegrate[g[s], {s, 2, 10, 100, Infinity}, WorkingPrecision -> wp, PrecisionGoal -> 20, AccuracyGoal -> 30, MaxRecursion -> 80] - 2 Exp[h lgl] 2^h/h;
   <|"K" -> i1 + i2, "x3" -> x3, "r" -> r|>];
Do[Module[{Hh = HarmonicNumber[-1 - hh], kp, km, tgt, devs = {}},
   Do[kp = KC[hh, 1, tq]; km = KC[hh, -1, tq]; tgt = kp["x3"] - 2 Hh;
    Print["  h = ", hh, ", t = ", tq, " (|r| = ", sfE[kp["r"]], "):  |K_C+ - (x3 - 2H)| = ", sfE[kp["K"] - tgt], ";  |K_C- - (x3 - 2H + 2 pi i)| = ",
     sfE[km["K"] - tgt - 2 Pi I], ";  |K_C- - (x3 - 2H - 2 pi i)| = ", sfE[km["K"] - tgt + 2 Pi I]];
    AppendTo[devs, {tq, Abs[kp["r"]], Abs[kp["K"] - tgt], Abs[km["K"] - tgt - 2 Pi I], Abs[km["K"] - tgt + 2 Pi I]}], {tq, {30, 40}}];
   results[{"KC", hh}] = devs;
   chk["h = " <> ToString[hh, InputForm] <> ": K_C+ = x_3 - 2 H_{-1-h} + O(r) (deviation < 20 |r| at t = 30 and 40)", AllTrue[devs, #[[3]] < 20 #[[2]] &]];
   chk["h = " <> ToString[hh, InputForm] <> ": K_C- = x_3 - 2 H_{-1-h} + 2 pi i + O(r) (deviation < 20 |r| at t = 30 and 40)", AllTrue[devs, #[[4]] < 20 #[[2]] &]];
   ctrl["h = " <> ToString[hh, InputForm] <> ": K_C- is not x_3 - 2 H - 2 pi i (the other orientation of the plateau half-turn)", AllTrue[devs, #[[5]] > 1 &]]],
 {hh, {-1/50 - I, -3/10 + I/5}}];
Global`pkgPut[results, Global`pkgSP <> "/route2/lr/global/data/global-b.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
