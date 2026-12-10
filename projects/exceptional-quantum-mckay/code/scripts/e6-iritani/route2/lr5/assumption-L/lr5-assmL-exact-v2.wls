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
(* lr5-assmL-exact.wls -- certify Assumption (L) of Section 16 (assm:E6IL, before lem:E6Ilocal) in EXACT RATIONAL ARITHMETIC.

   STATUS: PREPARED IN THE FINAL WRITE-UP STEP, NOT YET RUN (Mathematica runs were not authorised in that step).
   Expected run time: well under a minute.  Run, for instance, with
       bash <scratchpad>/e6i/run-wl-par.sh 600 <this file>
   and judge the run by its log: it must end with ALL CHECKS PASSED, and the three controls must be detected.

   What it certifies.  For each isolated corner p and each FINITE end s of the WIDENED offset range
       p12 [-9/16, 35/48],  p45 [-25/16, 41/16],  p1 [-67/48, oo),  p5 [-57/16, oo),  p6 [-57/16, oo)
   (the ranges of tab:E6Ilocal widened by 1/16 at each finite end), at t = 8:
     (V) the validity conditions of the majorant bounds of lem:E6Ilocal(c):
           q <= 1/8, tau <= 1/10, |b/a| <= 1/8 (p12, p45);  X-argument <= 1/8, w1 <= 1/8, Phi-argument <= 1/2 (p1, p5);
           q <= 1/8 (p6);
     (T) Theta_p(lower end) + Theta_p(upper end) <= 1/3, where for p1, p5, p6 the upper end is s -> oo (limit value).
   The quantities are those of loc-b.wls (part B4) and g5-a.wls (part 6), with the conservative w1 of g5-a; their formulas
   are copied below from those scripts.  They are built from the majorant polynomials stored in loc-bounds.m (exact
   rational coefficients, non-negative), so they are INCREASING in ep = e^{-t/2} at fixed y = |lambda|; they are evaluated at
   ep = eB = 1832/10^5 >= e^{-4} (checked below).  Each is a sum of terms monotone in y (q-type terms decrease, |b/a|- and
   tau-type terms increase); every decreasing term is evaluated at a rational LOWER bound of y = e^{8 s} and every increasing
   term at a rational UPPER bound, so each printed value is an upper bound of the true value at t = 8.  e^x is enclosed by
   our own series (partial sums and an explicit remainder, then squaring); square roots are bounded below through
   IntegerSqrt.  No floating-point number and no built-in elementary function enters a decision; N[] is used only to print.

   Controls (each must be detected):
     C1  the upper end of p12 widened by 1/4 instead of 1/16 violates |b/a| <= 1/8;
     C2  the bound e^{-4} <= eB fails for eB = 1830/10^5;
     C3  the Theta sum at p12 is NOT below 1/4 (so the 1/3 test is not vacuous). *)

$HistoryLength = 0;
scr = Global`pkgSP;
lbFile = If[Length[$ScriptCommandLine] >= 2, $ScriptCommandLine[[2]], scr <> "/route2/lr5/local/data/loc-bounds.m"];
Print["lr5-assmL-exact.wls   ", DateString[], "   bounds file: ", lbFile];
Print["  sha256 of the bounds file: ", IntegerString[FileHash[lbFile, "SHA256"], 16, 64]];

nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
show[x_] := ToString[N[x, 6]];

(* ---------------- rigorous rational enclosures of e^x, x rational ---------------- *)
(* for 0 <= u <= 1/2: P_K(u) <= e^u <= P_K(u) + 2 u^(K+1)/(K+1)!, since e^u <= 2 there *)
expSeriesLo[u_, k_] := Sum[u^j/j!, {j, 0, k}];
expSeriesHi[u_, k_] := Sum[u^j/j!, {j, 0, k}] + 2 u^(k + 1)/(k + 1)!;
expBounds[x_Rational | x_Integer] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 40},
   While[ax/2^m > 1/2, m++];
   lo = expSeriesLo[ax/2^m, kk]^(2^m); hi = expSeriesHi[ax/2^m, kk]^(2^m);
   If[x >= 0, {lo, hi}, {1/hi, 1/lo}]];
(* self-test of the enclosure on a few values: lo <= hi, and the width is tiny *)
Module[{ok = True}, Do[Module[{b = expBounds[x]}, ok = ok && b[[1]] <= b[[2]] && (b[[2]] - b[[1]]) <= 10^-30 b[[2]]],
    {x, {-57/2, -67/6, -25/2, -9/2, -4, 35/6, 41/2, 1}}];
  chk["exponential enclosures: lo <= hi with relative width <= 1e-30 at all the arguments used", ok]];
(* v2 (1 Oct 2026): IntegerSqrt does not evaluate in Mathematica 13.0 (run 1 left it unevaluated, so two checks failed as non-Boolean); replaced by an exact integer Newton square root, each result verified by x^2 <= n < (x+1)^2. *)
isqrtN[n_Integer?NonNegative] := Module[{x, y}, If[n < 2, Return[n]]; x = 2^Ceiling[BitLength[n]/2]; While[True, y = Quotient[x + Quotient[n, x], 2]; If[y >= x, Break[]]; x = y]; If[!(x^2 <= n < (x + 1)^2), Print["isqrt self-check failed"]; Exit[1]]; x];
lowSqrt[r_] := Module[{nn = 10^40}, isqrtN[Floor[r nn^2]]/nn];      (* <= Sqrt[r] for rational r >= 0 *)
chk["v2: isqrtN is the exact integer square root on test values (x^2 <= n < (x+1)^2)", AllTrue[{0, 1, 2, 3, 4, 15, 16, 17, 10^80 + 12345, 2^200 - 1}, Module[{x = isqrtN[#]}, x^2 <= # < (x + 1)^2] &]];

(* ---------------- the bound eB >= e^{-4} = e^{-t/2} at t = 8 ---------------- *)
eB = 1832/10^5;
chk["eB = 1832/10^5 >= e^{-4} (eB * lower bound of e^4 >= 1)", eB*expBounds[4][[1]] >= 1];
ctrl["C2: 1830/10^5 is not >= e^{-4}", !((1830/10^5)*expBounds[4][[1]] >= 1)];

(* ---------------- the majorants (copied from loc-b.wls and g5-a.wls) ---------------- *)
lb = Global`pkgGet[lbFile];
eJ = lb["emaj"]; nuHi = lb["nuHi"];
phi[x_] := x/(1 - x);
eH = eJ /. YY -> 2 ep /. dl -> ep^2;
SH = lb["S"] /. dl -> ep^2; MHl = lb["Mmaj"] /. YY -> 2 ep /. dl -> ep^2;
S1p = SH[[1]] + MHl[[1]]; S5p = SH[[3]] + MHl[[3]];                       (* conservative, as in g5-a part 6 *)
at = {ep -> eB};
{e1H, e2H, e5H, e4H, e6H} = eH /. at;                                    (* order A1, A2, B1, B2, G1 *)
nu = nuHi /. at;
chk["the e-majorants at ep = eB are rationals in [0, 1/100]", AllTrue[{e1H, e2H, e5H, e4H, e6H}, Head[#] === Rational && 0 <= # <= 1/100 &]];
chk["nuHi at ep = eB is a rational <= 1001/1000", Head[nu] === Rational && nu <= 1001/1000];
tauOf[aa_, bb_] := (aa + bb) (10/9)^2;

(* p12 (E12): q = nuHi ep^2 / y (decreasing in y); boa, tau increasing in y *)
e12[ylo_, yhi_] := Module[{q, qhi, a, boa, tau},
   q = nu eB^2/ylo;                                         (* upper bound of q at y >= ylo *)
   qhi = nu eB^2/ylo;
   a = eB^2 (1 + e2H)/(1 - e1H)^2;
   boa = eB^4 (yhi/eB^2) (1 + qhi)/((1 - e1H) (1 - e2H));   (* upper bound: y <= yhi, (1+q) <= 1 + q(ylo) *)
   tau = tauOf[a, a boa];
   <|"q" -> q, "tau" -> tau, "boa" -> boa,
     "Theta" -> phi[q] + phi[e1H] + 2 phi[e2H] + phi[tau] + 2 phi[boa/(1 - tau)]|>];
(* p45 (E45) *)
e45[ylo_, yhi_] := Module[{q, a, boa, tau},
   q = nu eB^4/ylo;
   a = eB^6 (1 + e4H)/(1 - e5H)^2;
   boa = eB^10 (yhi/eB^4) (1 + q)/((1 - e5H) (1 - e4H));
   tau = tauOf[a, a boa];
   <|"q" -> q, "tau" -> tau, "boa" -> boa,
     "Theta" -> phi[q] + phi[e5H] + 2 phi[e4H] + phi[tau] + 2 phi[boa/(1 - tau)]|>];
(* p1, p5 (A2 corners): all y-dependent terms decrease in y *)
a2[p_, ylo_] := Module[{q, a, c, kc, w1, xarg, m, xphi, eA, sq},
   If[p === "p1", q = nu eB^6/ylo; a = eB^2 (1 + e2H)/(1 - e1H)^2; eA = e1H;
     w1 = eB^2 + 2 (S1p /. at) + (eB^2 + (S1p /. at))^2 + 3 eB^2 e2H,
     q = nu eB^16/ylo; a = eB^6 (1 + e4H)/(1 - e5H)^2; eA = e5H;
     w1 = eB^6 + 2 (S5p /. at) + (eB^6 + (S5p /. at))^2 + 3 eB^6 e4H];
   c = a/(2 - 3 a); kc = c^2 (1 + 2 c);
   xarg = q + kc (1 + eA)^3/ylo;
   m = Min[1/2, (9/10) lowSqrt[2 ylo/3]];                  (* lower bound of Min[1/2, Sqrt[2y/3](1-1/10)] *)
   sq = lowSqrt[1 - 3 a];                                  (* lower bound of Sqrt[1 - 3a] *)
   xphi = c/(sq m);
   <|"xarg" -> xarg, "w1" -> w1, "xphi" -> xphi, "ThetaLo" -> phi[xarg] + (3/2) phi[w1], "ThetaInf" -> (3/2) phi[w1]|>];
(* p6: q = nuHi ep^8 / y *)
p6[ylo_] := Module[{q = nu eB^8/ylo}, <|"q" -> q, "ThetaLo" -> phi[q] + 2 phi[e6H], "ThetaInf" -> 2 phi[e6H]|>];

(* y = e^{8 s} at the ends: lower and upper rational bounds *)
yB[s_] := expBounds[8 s];

(* ---------------- (V) and (T) ---------------- *)
Module[{lo, hi, rLo, rHi, okV, okT, th},
  (* p12: [-9/16, 35/48] *)
  lo = yB[-9/16]; hi = yB[35/48];
  rLo = e12[lo[[1]], lo[[2]]]; rHi = e12[hi[[1]], hi[[2]]];
  Print["  p12 lower end: q = ", show[rLo["q"]], ", tau = ", show[rLo["tau"]], ", |b/a| = ", show[rLo["boa"]], ", Theta = ", show[rLo["Theta"]]];
  Print["  p12 upper end: q = ", show[rHi["q"]], ", tau = ", show[rHi["tau"]], ", |b/a| = ", show[rHi["boa"]], ", Theta = ", show[rHi["Theta"]]];
  okV = And @@ Flatten[{#["q"] <= 1/8, #["tau"] <= 1/10, #["boa"] <= 1/8} & /@ {rLo, rHi}];
  chk["p12: q <= 1/8, tau <= 1/10, |b/a| <= 1/8 at both widened ends (t = 8)", okV];
  th = rLo["Theta"] + rHi["Theta"];
  chk["p12: Theta(lower end) + Theta(upper end) <= 1/3 (value " <> show[th] <> ")", th <= 1/3];
  ctrl["C3: the p12 Theta sum is not below 1/4 (the 1/3 test is not vacuous)", !(th < 1/4)];
  (* control C1: the upper end widened by 1/4 *)
  Module[{h2 = yB[2/3 + 1/4], r2}, r2 = e12[h2[[1]], h2[[2]]];
   ctrl["C1: at s = 2/3 + 1/4 the condition |b/a| <= 1/8 fails (value " <> show[r2["boa"]] <> ")", !(r2["boa"] <= 1/8)]];
  (* p45: [-25/16, 41/16] *)
  lo = yB[-25/16]; hi = yB[41/16];
  rLo = e45[lo[[1]], lo[[2]]]; rHi = e45[hi[[1]], hi[[2]]];
  Print["  p45 lower end: q = ", show[rLo["q"]], ", tau = ", show[rLo["tau"]], ", |b/a| = ", show[rLo["boa"]], ", Theta = ", show[rLo["Theta"]]];
  Print["  p45 upper end: q = ", show[rHi["q"]], ", tau = ", show[rHi["tau"]], ", |b/a| = ", show[rHi["boa"]], ", Theta = ", show[rHi["Theta"]]];
  okV = And @@ Flatten[{#["q"] <= 1/8, #["tau"] <= 1/10, #["boa"] <= 1/8} & /@ {rLo, rHi}];
  chk["p45: q <= 1/8, tau <= 1/10, |b/a| <= 1/8 at both widened ends (t = 8)", okV];
  th = rLo["Theta"] + rHi["Theta"];
  chk["p45: Theta(lower end) + Theta(upper end) <= 1/3 (value " <> show[th] <> ")", th <= 1/3];
  (* p1: [-67/48, oo) *)
  lo = yB[-67/48]; rLo = a2["p1", lo[[1]]];
  Print["  p1 lower end: X-argument = ", show[rLo["xarg"]], ", w1 = ", show[rLo["w1"]], ", Phi-argument = ", show[rLo["xphi"]],
   ", Theta = ", show[rLo["ThetaLo"]], ", Theta(oo) = ", show[rLo["ThetaInf"]]];
  chk["p1: X-argument <= 1/8, w1 <= 1/8, Phi-argument <= 1/2 at the widened lower end (t = 8)",
   rLo["xarg"] <= 1/8 && rLo["w1"] <= 1/8 && rLo["xphi"] <= 1/2];
  chk["p1: Theta(lower end) + Theta(oo) <= 1/3", rLo["ThetaLo"] + rLo["ThetaInf"] <= 1/3];
  (* p5: [-57/16, oo) *)
  lo = yB[-57/16]; rLo = a2["p5", lo[[1]]];
  Print["  p5 lower end: X-argument = ", show[rLo["xarg"]], ", w1 = ", show[rLo["w1"]], ", Phi-argument = ", show[rLo["xphi"]],
   ", Theta = ", show[rLo["ThetaLo"]], ", Theta(oo) = ", show[rLo["ThetaInf"]]];
  chk["p5: X-argument <= 1/8, w1 <= 1/8, Phi-argument <= 1/2 at the widened lower end (t = 8)",
   rLo["xarg"] <= 1/8 && rLo["w1"] <= 1/8 && rLo["xphi"] <= 1/2];
  chk["p5: Theta(lower end) + Theta(oo) <= 1/3", rLo["ThetaLo"] + rLo["ThetaInf"] <= 1/3];
  (* p6: [-57/16, oo) *)
  lo = yB[-57/16]; rLo = p6[lo[[1]]];
  Print["  p6 lower end: q = ", show[rLo["q"]], ", Theta = ", show[rLo["ThetaLo"]], ", Theta(oo) = ", show[rLo["ThetaInf"]]];
  chk["p6: q <= 1/8 at the widened lower end (t = 8)", rLo["q"] <= 1/8];
  chk["p6: Theta(lower end) + Theta(oo) <= 1/3", rLo["ThetaLo"] + rLo["ThetaInf"] <= 1/3];
];

(* cross-check against the stored Theta of loc-b (same formulas, there with loc-b's smaller w1): at the unwidened p12 upper end
   the stored Theta, evaluated exactly with ep = eB and the upper bound of y, must not exceed this script's bound *)
Module[{h = yB[2/3], stored, mine},
  stored = lb["Theta"]["E12"] /. ep -> eB /. y -> h[[2]];
  mine = e12[h[[1]], h[[2]]]["Theta"];
  Print["  p12 at s = 2/3: stored Theta (exact at ep = eB, y = upper bound) = ", show[stored], ", this script's bound = ", show[mine]];
  chk["consistency: the stored Theta_E12 at s = 2/3 is at most this script's upper bound there", stored <= mine]];

Print[""]; Print["=== SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
