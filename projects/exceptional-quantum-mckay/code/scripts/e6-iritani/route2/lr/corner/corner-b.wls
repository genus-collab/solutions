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
(* corner-b.wls -- agent corner, item 2(b): the C plateau (labels 3 = C-, 1 = C+), exact in h and in Q.
   Model (conventions.md sec. 3): lambda = Lambda/E_3 = (1 - Z)(1 - Q/Z), Q = e^{-x3}, r = e^{-x3/2}; 1-form d log(Z^2/Q).
   DERIVED (report): with log Q := -x3,
     K_C+(h;Q) = sum_{k>=0} ((-h)_k/k!)^2 Q^k [x3 + 2 psi(k+1) - 2 psi(k-h)]          (Euler integral DLMF 15.6.5 + log case 15.8.10)
     K_C-(h;Q) = K_C+(h;Q) + 2 pi i 2F1(-h,-h;1;Q)                                       (the two full thimbles differ by the loop around Z = 0)
     loop  = 4 pi i 2F1(-h,-h;1;Q),   passage P_C,0[Z_X] = 2 q Gamma(-h) Gamma(1+h) 2F1(-h,-h;1;Q) = -4 pi i q^2/(q^2-1) 2F1.
   B1  the intermediate steps of the derivation (Euler integral on the negative real axis; DLMF 15.8.10 series) numerically;
   B2  quadrature of the DEFINITIONS K_C-, K_C+ (ray from (1 -+ r)^2, root |Z| > |r|) at 4 h x 3 values of Q along d (t = 20, 5, 6/5),
       the loop and the passage, against the closed forms (tolerance 1e-30, fixed in advance);
   B3  Q -> 0: the leading terms x3 + {2 pi i, 0} - 2 H_{-1-h}, and the J-basis columns (omega_C, 1_C): W = -1, R = 2i (C-), 0 (C+);
   B4  main_D's constants: pi i - H_h - H_{-1-h} = -2 H_{-1-h} + 2 pi i q^2/(q^2 - 1) (non-Laurent part = half a passage);
   B5  the closed form (labelling B, e6lg-apred2.m): (W_k, R_k) per ray -> coefficients c_-, c_+ of K_C-, K_C+ per ray and per label (R(Q)^{-1});
   B6  controls. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr/corner/corner-lib.wl"];
Print["corner-b.wls   ", DateString[]];
hs = {-1/50 - I, -3/10 + I/5, -2/5 + 7 I/10, -1/8 - 3 I/2};
ts = {20, 5, 6/5};
x3Of[t_] := t - I Pi/4;              (* x_3 = <alpha_3, xi + t d> = -2 pi i 3/24 + t *)
Kser = 60;

section["B1  the steps of the derivation"];
(* B1a: the full C+ thimble deformed onto the negative real Z-axis: 2 K_C+ = 2 int_0^inf y^{-h-1} (1+y)^h (y+Q)^h dy  (Re h < 0) *)
(* B1b: that integral = B(-h,-h) 2F1(-h,-h;-2h;1-Q) (DLMF 15.6.5), = the log series (DLMF 15.8.10) *)
b1 = Table[Module[{x3 = x3Of[t], Q, eul, dl, ser},
     Q = Exp[-x3];
     eul = NIntegrate[y^(-h - 1) (1 + y)^h (y + Q)^h, {y, 0, Abs[Q], 1, 10, Infinity}, WorkingPrecision -> 50, PrecisionGoal -> 30, MaxRecursion -> 40, Method -> "DoubleExponential"];
     dl = N[Beta[-h, -h] Hypergeometric2F1[-h, -h, -2 h, 1 - Q], 60];
     ser = N[KCpSer[h, Q, x3], 60];
     {h, t, relErr[eul, ser], relErr[dl, ser]}], {h, hs[[2 ;; 3]]}, {t, {5, 6/5}}];
Do[Print["  h = ", InputForm[r[[1]]], ", t = ", r[[2]], ":  |Euler integral/series - 1| = ", sfE[r[[3]]], ",  |B(-h,-h) 2F1(-h,-h;-2h;1-Q)/series - 1| = ", sfE[r[[4]]]], {r, Flatten[b1, 1]}];
chk["B1: the Euler integral on the negative axis and the DLMF 15.6.5 form both equal the log series K_C+ (to 1e-25)", AllTrue[Flatten[b1, 1], #[[3]] < 10^-25 && #[[4]] < 10^-25 &]];

section["B2  quadrature of the definitions"];
(* K_C-+ : lambda = lamStar s (s >= 1), log lambda = 2 Log(1 -+ r) + log s, Z = the root with |Z| > |r|; s = 1 + u^2 *)
kCnum[h_, t_, sgn_, rootPick_: "big"] := Module[{x3 = x3Of[t], Q, r, lamStar, logc, f, pick, ubr, U2 = 8, s2, main, Z2},
   Q = N[Exp[-x3], 80]; r = N[Exp[-x3/2], 80];
   lamStar = (1 + sgn r)^2; logc = 2 Log[1 + sgn r];
   pick = If[rootPick === "big", First[SortBy[#, -Abs[#] &]] &, First[SortBy[#, Abs[#] &]] &];
   f[u_?NumericQ] := Module[{s = 1 + u^2, Z}, Z = pick[rootsC[lamStar s, Q]]; Exp[h (logc + Log[s])] omC[Z, Q] lamStar 2 u];
   ubr = Union[Select[Sqrt[Abs[r]] 2^Range[-4, 12], # < 1 &], {0, 1, 2, 4, U2}];
   main = nint[f, ubr];
   s2 = 1 + U2^2; Z2 = pick[rootsC[N[lamStar s2, wp + 20], Q]];
   main + If[rootPick === "big",
     topTail[h, logc, 1, {{2, Function[{y, ee}, y^2 + lamStar y - (1 + Q) ee y + Q ee^2], {-lamStar, N[0, 100]}, Z2}}, 0, s2, Kser],
     topTail[h, logc, 1, {{2, Function[{y, ee}, y^2 + lamStar y - (1 + Q) ee y + Q ee^2], {-lamStar, N[0, 100]}, Z2}}, -4, s2, Kser]]];
(* passage, gap 0 (centre Im ell = pi): lambda = -sigma, sheet Z_X (Z -> 1 at the bottom, -> sigma at the top) *)
pCnum[h_, t_] := Module[{x3 = x3Of[t], Q, c = -1, logc = I Pi, f, s1 = 1/10, s2 = 64, bot, mid, Z1, Z2},
   Q = N[Exp[-x3], 80];
   f[s_?NumericQ] := Module[{Z = First[SortBy[rootsC[c s, Q], -Abs[#] &]]}, Exp[h (logc + Log[s])] omC[Z, Q] c];
   Z1 = First[SortBy[rootsC[N[c s1, wp + 20], Q], -Abs[#] &]]; Z2 = First[SortBy[rootsC[N[c s2, wp + 20], Q], -Abs[#] &]];
   bot = bottomFP[h, logc, 1, {{2, 0, Function[{y, mu}, y^2 - (1 + Q - c mu) y + Q], {N[1, 100], Q}, Z1}}, 0, s1, Kser];
   mid = nint[f, {s1, 1/2, 1, 2, 4, 8, 16, 32, s2}];
   bot + mid + topTail[h, logc, 1, {{2, Function[{y, ee}, y^2 + c y - (1 + Q) ee y + Q ee^2], {N[-c, 100], N[0, 100]}, Z2}}, 0, s2, Kser]];
(* the loop |Z| = rho, sqrt|Q| < ... : trapezoidal rule (periodic analytic integrand) *)
loopNum[h_, t_, N0_: 512] := Module[{x3 = x3Of[t], Q, rho, zs},
   Q = N[Exp[-x3], 80]; rho = Sqrt[Abs[Q]];
   zs = Table[rho Exp[2 Pi I (j + 1/3)/N0], {j, 0, N0 - 1}];
   Total[Exp[h Log[(1 - #) (1 - Q/#)]] & /@ zs] 2 I (2 Pi/N0)];

res = <||>;
Do[Module[{t0 = AbsoluteTime[], x3 = x3Of[t], Q, v, cf},
   Q = Exp[-x3];
   v = <|"KCm" -> kCnum[h, t, -1], "KCp" -> kCnum[h, t, 1], "loop" -> loopNum[h, t], "PC" -> pCnum[h, t]|>;
   cf = <|"KCm" -> KCmSer[h, N[Q, 80], x3], "KCp" -> KCpSer[h, N[Q, 80], x3], "loop" -> loopCf[h, N[Q, 80]], "PC" -> PCcf[h, N[Q, 80]]|>;
   res[{h, t}] = <|"num" -> v, "cf" -> cf|>;
   Print["  h = ", InputForm[h], ", t = ", t, " (|Q| = ", sfE[Abs[N[Q]]], ")   (", Round[AbsoluteTime[] - t0, 0.1], " s)"];
   Do[Print["     ", StringPadRight[k, 5], " quadrature ", s12[v[k]], "   closed form ", s12[cf[k]], "   rel. error ", sfE[relErr[v[k], cf[k]]],
      "  (tracked precision ", Round[Precision[v[k]]], ")"], {k, Keys[v]}]], {h, hs}, {t, ts}];
Do[chk["B2: " <> k <> " quadrature = closed form to 1e-30 at all 4 h x 3 Q (tracked precision >= 35)",
   AllTrue[Keys[res], relErr[res[#]["num"][k], res[#]["cf"][k]] < 10^-30 && Precision[res[#]["num"][k]] >= 35 &]], {k, {"KCm", "KCp", "loop", "PC"}}];
chk["B2: K_C- - K_C+ = 2 pi i 2F1(-h,-h;1;Q) = loop/2 on the quadrature values (1e-30)",
  AllTrue[Keys[res], relErr[res[#]["num"]["KCm"] - res[#]["num"]["KCp"], res[#]["num"]["loop"]/2] < 10^-30 &]];

section["B3  Q -> 0: leading terms and the J-basis columns"];
Do[Module[{x3 = x3Of[20], rm, rp},
   rm = relErr[res[{h, 20}]["num"]["KCm"], KCmLead[h, x3]]; rp = relErr[res[{h, 20}]["num"]["KCp"], KCpLead[h, x3]];
   res[{"lead", h}] = {rm, rp};
   Print["  t = 20, h = ", InputForm[h], ": |K_C-/(x3 + 2 pi i - 2 H_{-1-h}) - 1| = ", sfE[rm], ",  |K_C+/(x3 - 2 H_{-1-h}) - 1| = ", sfE[rp],
    "   (|Q x3| = ", sfE[Abs[N[Exp[-x3] x3]]], ")"]], {h, hs}];
chk["B3: at t = 20 the leading terms hold to 1e-6 relative (the first omitted term is (-h)^2 Q (x3 + ...), |Q x3| = 4e-8)",
  AllTrue[hs, Max[res[{"lead", #}]] < 10^-6 &]];
(* J-basis: J_omega = -x3 kappa^h, J_1C = z kappa^h (z = 2/h): kappa^h (x3 + c) = aW J_omega + a1 J_1C  ->  aW = -1, a1 = c/z *)
Module[{kap, x3, c, zz, sol, aW, a1, W, R, HH},
  (* run 2: run 1 used SolveAlways[.., x3], which also solved for c (test bug, logs/corner-b-run1.log); now the x3-coefficients are matched for aW, a1 only *)
  sol = First[Solve[Thread[CoefficientList[aW (-x3) + a1 zz - (x3 + c), x3] == 0], {aW, a1}]];
  Print["  kappa^h (x3 + c) = aW J_omega + a1 J_1C  =>  ", sol];
  (* closed-form structure: aW = W, z a1 = 2 W H_{-1-h} + pi R; with c = 2 pi i delta - 2 H_{-1-h} *)
  chk["B3: kappa^h K_C-+ -> (omega_C, 1_C) components (-1, (2 pi i [C-] - 2 H_{-1-h})/z), i.e. W = -1 and R = 2i (C-), R = 0 (C+) in z A_1C = 2 W H + pi R",
   (aW /. sol) == -1 && Simplify[(zz a1 /. sol) - c] == 0 &&
    Simplify[2 (-1) HH + Pi (2 I) - (2 Pi I - 2 HH)] == 0 && Simplify[2 (-1) HH + Pi 0 - (0 - 2 HH)] == 0]];

section["B4  main_D's logarithmic constants"];
Module[{hh, lhs, rhs, rnd},
  lhs = Pi I - HarmonicNumber[hh] - HarmonicNumber[-1 - hh];
  rhs = -2 HarmonicNumber[-1 - hh] + 2 Pi I qq[hh]^2/(qq[hh]^2 - 1);
  Print["  FullSimplify[(pi i - H_h - H_{-1-h}) - (-2 H_{-1-h} + 2 pi i q^2/(q^2-1))] = ", FullSimplify[FunctionExpand[lhs - rhs]]];
  SeedRandom[7]; rnd = Table[RandomReal[{-2, 2}, WorkingPrecision -> 50] + I RandomReal[{-2, 2}, WorkingPrecision -> 50], {8}];
  chk["B4: pi i - H_h - H_{-1-h} = -2 H_{-1-h} + 2 pi i q^2/(q^2 - 1) (8 random h, 1e-40): main_D's c-entry = K_C+-type constant + a non-Laurent term = -(1/2) P_C/F",
   AllTrue[rnd, Abs[(lhs - rhs) /. hh -> #] < 10^-40 &] && AllTrue[rnd, Abs[(2 Pi I qq[#]^2/(qq[#]^2 - 1)) - (-(1/2) PCcf[#, 0])] < 10^-40 &]];
  Print["  main_D d-entry: -2 q^n H_{-1-h}/z with omega-entry -q^n  <->  q^n x (K_C+ in the J-basis) exactly (W = -q^n, R = 0)."]];

section["B5  the closed form (labelling B): coefficients of K_C- and K_C+ per ray and per label"];
ap = Global`pkgGet[Global`pkgSP <> "/e6i/data/e6lg-apred2.m"];
LW = "B" /. ("LW" /. ap); LR = "B" /. ("LR" /. ap);
Print["  LW (omega_C column, rays 0..6) = ", InputForm[LW]];
Print["  LR (pi R part of z A_1C)       = ", InputForm[LR]];
cm = Expand[LR/(2 I)]; cp = Expand[-LW - cm];
Print["  per ray: c_- = R/(2i) = ", InputForm[cm], ";   c_+ = -W - c_- = ", InputForm[cp]];
laurentZ[p_] := Module[{e = Expand[p q^40]}, PolynomialQ[e, q] && AllTrue[CoefficientList[e, q], IntegerQ]];
chk["B5: per ray, c_- = R/(2i) and c_+ = -W - c_- are integer Laurent polynomials in q", AllTrue[Join[cm, cp], laurentZ]];
labs = {"1", "1'", "1''", "3", "2", "2'", "2''"};
Rm = {{0, 1, 1, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 1, 0}, {0, 0, -q^2, q^2, 0, 0, 0}, {0, 0, 0, 0, q^2, 0, 0}, {q^4, 0, q^4, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 0, q^4}, {-q^6, 0, 0, q^6, 0, 0, 0}};
Print["  det R(q) = ", Factor[Det[Rm]]];
cmT = Expand[Simplify[Inverse[Rm] . cm]]; cpT = Expand[Simplify[Inverse[Rm] . cp]];
Do[Print["    label ", StringPadRight[labs[[i]], 4], ": c_-(T) = ", InputForm[cmT[[i]]], ",  c_+(T) = ", InputForm[cpT[[i]]]], {i, 7}];
chk["B5: per label (T = R^{-1} Pi), c_-(T_b) and c_+(T_b) are integer Laurent polynomials in q", AllTrue[Join[cmT, cpT], laurentZ]];
chk["B5 (observed): c_-(T_b) = q^6 for b = 3 and 0 for the other six labels: exactly the start of label 3 (eps = +1, N = 3) on K_C-",
  cmT == {0, 0, 0, q^6, 0, 0, 0}];
chk["B5 (observed): c_+(T_1) = 1: exactly the start of label 1 (eps = +1, N = 0) on K_C+, nothing else on its path", cpT[[1]] === 1];
res["B5"] = <|"cmRay" -> cm, "cpRay" -> cp, "cmT" -> AssociationThread[labs -> cmT], "cpT" -> AssociationThread[labs -> cpT]|>;

section["B6  controls"];
ctrl["dropping the loop term: the K_C- quadrature against the K_C+ closed form misses by > 1e-20 at all (h, Q)",
  AllTrue[Flatten[Table[{h, t}, {h, hs}, {t, ts}], 1], relErr[res[#]["num"]["KCm"], res[#]["cf"]["KCp"]] > 10^-20 &]];
Module[{bad = Table[relErr[res[{h, 20}]["num"]["KCp"], x3Of[20] - 2 HarmonicNumber[h]], {h, hs}]},
  Print["  K_C+ at t = 20 against x3 - 2 H_h (H_h in place of H_{-1-h}): rel. miss ", sfE /@ bad];
  ctrl["H_h in place of H_{-1-h}: the leading form misses K_C+ at t = 20 by > 1e-6 at every h", AllTrue[bad, # > 10^-6 &]]];
Module[{wl = Table[kCnum[h, 5, -1, "small"], {h, Take[hs, 2]}]},
  Print["  K_C- on the other half (|Z| < |r|): ratio to the closed form ", s12 /@ Table[wl[[i]]/res[{hs[[i]], 5}]["cf"]["KCm"], {i, 2}]];
  ctrl["the other half (|Z| < |r|) gives -K_C- (misses K_C- by > 1e-20, equals -K_C- to 1e-30)",
   AllTrue[Range[2], relErr[wl[[#]], res[{hs[[#]], 5}]["cf"]["KCm"]] > 10^-20 && relErr[-wl[[#]], res[{hs[[#]], 5}]["cf"]["KCm"]] < 10^-30 &]]];
ctrl["the other lift of log lambda (log lambda + 2 pi i, factor q^2) misses by > 1e-20",
  AllTrue[hs, relErr[qq[#]^2 res[{#, 5}]["num"]["KCm"], res[{#, 5}]["cf"]["KCm"]] > 10^-20 &]];

Global`pkgPut[<|"note" -> "agent corner, corner-b: the C plateau integrals (quadrature vs closed forms; keys {h, t}), the leading terms, and the closed-form coefficients of K_C-+ per ray and per label (B5).",
   "hs" -> hs, "ts" -> ts, "res" -> res|>, cnDir <> "/data/corner-b.m"];
Print["  wrote data/corner-b.m"];
summaryExit[];
