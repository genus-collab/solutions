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
(* comb-e.wls -- agent comb, item 4: supporting exact identities and the INTERFACE to the validated tracker.
   (1) EXACT (symbolic): the arm closed forms used by comb-b.  With a = Q1 A2/A1^2, s^2 = 1 - 3a:
       E-branch e = A1 (1 - s)/3, P-branch e = A1 (1 + s)/3, e1 = A1 - 2e, Z = e1 e^2/(Q1^2 Q2):  (mu - e1)(mu - e)^2 equals the arm cubic
       mu^3 - A1 mu^2 + Q1 A2 mu - Q1^2 Q2 Z modulo s^2 - (1 - 3a);  Q2 (S - Z) = -(1/4) H G (E1^E2) and Q1^2 Q2 (S - Z) = (4/27) F (p1) with the
       H, G, F of comb-b; arm 6: Z = G1^2/(4 Q6) is the double-root condition and Q6 (S - Z) = -(1/4) G1^2 (1 - 4 Q6 S/G1^2).
   (2) EXACT: the corner scales kappa_p = e^{<kv_p, X>} (kv from conventions.md) have Re <kv_p, d> = L_p and Im <kv_p, xi> = phi_p (the
       levels and phases of comb-lib), and kappa_p/E3 = 1/Q2, 1/Q4, 1/(Q1^2 Q2), 1/Q6, 1/(Q4 Q5^2) (the monomials used in comb-b).
   (3) the LIFT convention of comb-lib against the tracked continued logs (NUMERICAL, not a certificate): target's wall-Newton polished
       continued logs at t = 10, 15, 20 (e6lr-geometry.m) and the tracker's reference track (e6-ref.m, stage-1 continued logs).
   (4) the INTERFACE CHECK for the tracker's certificate (rigorous, exact ball containment): for a time t1 in [10, 20] and the tracker's balls
       {c_b, r_b} of the continued logs, |c_b - centre_b(t1)| + r_b <= radius_b(t1) with the discs of comb-b (E1 for the arm labels, the
       refined C discs for 1 and 3).  Then, by continuity and the disjointness of the discs, label b and its lift stay in disc b for all
       t >= t1, which is the position lemma's identification of labels and lifts.  Dry run on the 50-digit critical values of comb-b (exact
       rationals, radius 10^-40) and a control with one lift shifted by 2 pi i.  Writes data/comb-e.m. *)
$HistoryLength = 0;
Global`pkgGet[Global`pkgSP <> "/route2/lr4/comb/comb-lib.wl"];
Print["comb-e.wls  ", DateString[], "  ", $Version];

section["(1) the arm closed forms (symbolic)"];
Module[{a, s, e, e1, Z, cubic, red, H, G, F, SS},
  a = Q1 A2/A1^2;
  red[x_] := Module[{num = Numerator[Together[x]]}, PolynomialRemainder[Expand[num], s^2 - (1 - 3 a) // Together // Numerator, s]];
  (* E-branch *)
  e = A1 (1 - s)/3; e1 = A1 - 2 e; Z = e1 e^2/(Q1^2 Q2);
  cubic = mu^3 - A1 mu^2 + Q1 A2 mu - Q1^2 Q2 Z;
  chk["E-branch: (mu - e1)(mu - e)^2 = arm cubic modulo s^2 = 1 - 3a (e = A1 (1 - s)/3 is a double root)",
   Simplify[Expand[Numerator[Together[(mu - e1) (mu - e)^2 - cubic]]] /. s^k_ :> (1 - 3 a)^Quotient[k, 2] s^Mod[k, 2]] === 0];
  H = 4 A2^2 (1 + 2 s)/(3 A1 (1 + s)^2); G = 1 - 3 A1 (1 + s)^2 Q2 SS/(A2^2 (1 + 2 s));
  chk["E-branch: Z = A2^2 (1 + 2s)/(3 A1 (1 + s)^2 Q2) and Q2 (S - Z) = -(1/4) H G (comb-b's E1^E2 form), modulo s^2 = 1 - 3a",
   Simplify[(Numerator[Together[Z - A2^2 (1 + 2 s)/(3 A1 (1 + s)^2 Q2)]] // Expand) /. s^k_ :> (1 - 3 a)^Quotient[k, 2] s^Mod[k, 2]] === 0 &&
    Simplify[Together[-(1/4) H G - (Q2 SS - Q2 A2^2 (1 + 2 s)/(3 A1 (1 + s)^2 Q2))]] === 0];
  (* P-branch *)
  e = A1 (1 + s)/3; e1 = A1 - 2 e; Z = e1 e^2/(Q1^2 Q2);
  cubic = mu^3 - A1 mu^2 + Q1 A2 mu - Q1^2 Q2 Z;
  chk["P-branch: (mu - e1)(mu - e)^2 = arm cubic modulo s^2 = 1 - 3a (e = A1 (1 + s)/3)",
   Simplify[Expand[Numerator[Together[(mu - e1) (mu - e)^2 - cubic]]] /. s^k_ :> (1 - 3 a)^Quotient[k, 2] s^Mod[k, 2]] === 0];
  F = (A1^3 (2 s - 1) (1 + s)^2/4) (1 + 27 Q1^2 Q2 SS/(A1^3 (2 s - 1) (1 + s)^2));
  chk["P-branch: Z = A1^3 (1 - 2s)(1 + s)^2/(27 Q1^2 Q2) and Q1^2 Q2 (S - Z) = (4/27) F (comb-b's p1 form)",
   Simplify[Z - A1^3 (1 - 2 s) (1 + s)^2/(27 Q1^2 Q2)] === 0 && Simplify[Together[(4/27) F - Q1^2 Q2 (SS - Z)]] === 0];
  (* arm 6 *)
  chk["arm 6: mu^2 - G1 mu + Q6 Z has a double root iff Z = G1^2/(4 Q6), and Q6 (S - Z) = -(1/4) G1^2 (1 - 4 Q6 S/G1^2)",
   Simplify[Discriminant[mu^2 - G1 mu + Q6 Z6, mu] /. Z6 -> G1^2/(4 Q6)] === 0 && Simplify[Q6 (SS - G1^2/(4 Q6)) + (1/4) G1^2 (1 - 4 Q6 SS/G1^2)] === 0];
  (* control: the other root of the quadratic in the E-branch formula for Z (a sign error) is detected *)
  e = A1 (1 - s)/3; e1 = A1 - 2 e; Z = e1 e^2/(Q1^2 Q2);
  ctrl["the E-branch closed form with (1 - 2s) in place of (1 + 2s) fails the identity Z = e1 e^2/(Q1^2 Q2)",
   Simplify[(Numerator[Together[Z - A2^2 (1 - 2 s)/(3 A1 (1 + s)^2 Q2)]] // Expand) /. s^k_ :> (1 - 3 a)^Quotient[k, 2] s^Mod[k, 2]] =!= 0]];

section["(2) the corner scales: levels, phases and the monomials kappa_p/E3 (exact)"];
kv = <|"C" -> {2, 4, 6, 4, 2, 3}, "E1^E2" -> {2, 5, 6, 4, 2, 3}, "E4^E5" -> {2, 4, 6, 5, 2, 3}, "p1" -> {4, 5, 6, 4, 2, 3}, "p6" -> {2, 4, 6, 4, 2, 4}, "p5" -> {2, 4, 6, 5, 4, 3}|>;
xOf = Table[-2 Pi I mMarks[[k]]/24 + tt ddv[[k]], {k, 6}];
colOfJ = {"p6", "E1^E2", "E4^E5", "C", "p5", "p1", "C"};
chk["Re <kv_p, X> = L_p t and Im <kv_p, X> = phi_p for every label (kv of conventions.md, X = xi + t d)",
  AllTrue[Range[7], Module[{v = kv[colOfJ[[#]]] . xOf}, Expand[ComplexExpand[Re[v]] - Lv[[#]] tt] === 0 && Expand[ComplexExpand[Im[v]] - {-23/6, -23/6, -23/6, -11/3, -4, -4, -11/3}[[#]] Pi] === 0] &]];
chk["kappa_p/E3 = e^{<kv_p - kv_C, X>} = 1/Q2, 1/Q4, 1/(Q1^2 Q2), 1/Q6, 1/(Q4 Q5^2)  (Q_k = e^{-x_k})",
  (kv["E1^E2"] - kv["C"]) === {0, 1, 0, 0, 0, 0} && (kv["E4^E5"] - kv["C"]) === {0, 0, 0, 1, 0, 0} && (kv["p1"] - kv["C"]) === {2, 1, 0, 0, 0, 0} &&
   (kv["p6"] - kv["C"]) === {0, 0, 0, 0, 0, 1} && (kv["p5"] - kv["C"]) === {0, 0, 0, 1, 2, 0}];

section["(3) the lift convention against the tracked continued logs (numerical)"];
geo = Global`pkgGet[scrDir <> "/route2/lr/target/data/e6lr-geometry.m"];
pred[j_, t_] := N[Lv[[j]] t + logVal[avecOf[[j]]] + I Pi bq[[j]] + phi1[j, t], 30];
Module[{devs = Table[Module[{jt = geo["jtab"][t]}, Table[Abs[(jt[[j]]["re"] + I Pi jt[[j]]["im/pi"]) - pred[j, t]], {j, 7}]], {t, {10, 15, 20}}]},
  Print["  |ell(target, polished, continued) - prediction| at t = 10, 15, 20: ", Map[e3, devs, {2}]];
  chk["target's continued logs lie within 1e-6 of the model positions with the lifts of comb-lib at t = 10, 15, 20 (same lift integers)", Max[devs] < 10^-6]];
ref = Global`pkgGet[scrDir <> "/route2/vtrack/build/data/e6-ref.m"];
Module[{rows = Select[ref, MemberQ[{10, 15, 20}, Round[#[[1]], 10^-9]] || Abs[#[[1]] - 10] < 10^-9 || Abs[#[[1]] - 15] < 10^-9 || Abs[#[[1]] - 20] < 10^-9 &], devs},
  If[rows === {}, rows = Table[First[SortBy[ref, Abs[#[[1]] - t] &]], {t, {10, 15, 20}}]];
  devs = Table[Module[{t = Rationalize[r[[1]], 0]}, Max[Table[Abs[(r[[1 + j]] + I r[[8 + j]]) - pred[j, t]], {j, 7}]]], {r, rows}];
  Print["  tracker reference track rows at t = ", N[rows[[All, 1]]], ": max |ell - prediction| = ", e3 /@ devs];
  chk["the tracker's reference continued logs (e6-ref.m, stage-1 track) have the lifts of comb-lib at the sampled t (deviation < 1e-3)", Max[devs] < 10^-3]];

section["(4) the interface check for the tracker's certified balls (rigorous)"];
cbD = Global`pkgGet[combDir <> "/data/comb-b-T8.m"];
upR[x_] := Ceiling[x 2^64]/2^64;
(* two-sided rational bounds of e^{-t} for rational t in [0, 30] *)
expNegIv[t_] := Module[{S = Sum[t^k/k!, {k, 0, 80}], tail}, tail = t^81/81!/(1 - t/82); rOut[{1/(S + tail), 1/S}]];
(* the certified disc of label j at rational t1: centre (interval Re, Im) and radius (rational upper bound) *)
discOf[j_, t1_] := Module[{dI = expNegIv[t1], eI, re, im, rad, arm},
   eI = ivSqrt[dI];
   re = ivAdd[iv[Lv[[j]] t1], ivLogVec[avecOf[[j]]]]; im = ivScale[ivPiC, bq[[j]]];
   If[MemberQ[{4, 7}, j],
    (* 2 log(1 -+ r) = -+2 r - r^2 + R3, |R3| <= (2/3) eps^3/(1 - eps);  r = eps e^{i pi/8}, r^2 = eps^2 e^{i pi/4} *)
    Module[{sg = If[j == 4, 1, -1], c8 = ivCosPiQ[1/8], s8 = ivSinPiQ[1/8], c4 = ivCosPiQ[1/4], s4 = ivSinPiQ[1/4], e2 = ivMul[eI, eI]},
     re = ivAdd[re, ivSub[ivScale[ivMul[eI, c8], 2 sg], ivMul[e2, c4]]];
     im = ivAdd[im, ivSub[ivScale[ivMul[eI, s8], 2 sg], ivMul[e2, s4]]];
     rad = upR[cbD["C"]["EC3"]] eI[[2]]^3 + (2/3) eI[[2]]^3/(1 - eI[[2]])],
    (* arm labels: the first-order disc |ell - lead| <= E1 (radius << pi; disjoint from every other disc) *)
    arm = <|1 -> "p6", 2 -> "E1^E2", 3 -> "E4^E5", 5 -> "p5", 6 -> "p1"|>[j];
    rad = upR[cbD["arms"][arm]["K1"]] dI[[2]]^cbD["arms"][arm]["order"]];
   {re, im, rad}];
(* ball {c, r} (c exact complex, r exact >= 0) inside the disc: |c - centre| + r <= rad, with |c - centre| bounded via the intervals *)
ballInDisc[{c_, r_}, {re_, im_, rad_}] := Module[{dx = Max[Abs[Re[c] - re[[1]]], Abs[Re[c] - re[[2]]]], dy = Max[Abs[Im[c] - im[[1]]], Abs[Im[c] - im[[2]]]]},
   (dx^2 + dy^2) <= (rad - r)^2 && r < rad];
interfaceCheck[t1_, balls_] := Table[ballInDisc[balls[[j]], discOf[j, t1]], {j, 7}];
(* dry run: the 50-digit critical values of comb-b (continued with the lifts matched there) as exact balls of radius 10^-40 *)
Do[Module[{ells = cbD["numerics"][{t, "ells"}], balls, okL, bad},
   balls = Table[{Rationalize[Re[ells[[j]]], 10^-45] + I Rationalize[Im[ells[[j]]], 10^-45], 10^-40}, {j, 7}];
   okL = interfaceCheck[t, balls];
   Print["  t = ", t, ": balls inside their discs: ", okL, ";  disc radii ", e3 /@ Table[discOf[j, t][[3]], {j, 7}]];
   chk["dry run t = " <> ToString[t] <> ": every label's ball lies in its certified disc (labels and lifts identified)", And @@ okL];
   bad = balls;
   bad[[2]] = {Rationalize[Re[balls[[2, 1]]], 10^-45] + I (Rationalize[Im[balls[[2, 1]]] + N[2 Pi, 60], 10^-45]), 10^-40};
   ctrl["dry run t = " <> ToString[t] <> ": the ball of 2'' with its lift shifted by 2 pi i is rejected", ! interfaceCheck[t, bad][[2]]]], {t, {10, 15, 20}}];
chk["the certified discs are pairwise disjoint at t = 10 (their union identifies labels and lifts)",
  Module[{ds = Table[discOf[j, 10], {j, 7}]}, AllTrue[Subsets[Range[7], {2}], Function[pr, Module[{a = ds[[pr[[1]]]], b = ds[[pr[[2]]]], gapRe, gapIm},
       gapRe = Max[a[[1, 1]] - b[[1, 2]], b[[1, 1]] - a[[1, 2]], 0]; gapIm = Max[a[[2, 1]] - b[[2, 2]], b[[2, 1]] - a[[2, 2]], 0];
       gapRe^2 + gapIm^2 > (a[[3]] + b[[3]])^2]]]]];

Global`pkgPut[<|"note" -> "agent comb, comb-e: exact arm identities; corner scales; lift convention vs tracked logs; interface check for the tracker's balls: interfaceCheck[t1, balls] (balls = 7 exact {centre, radius} of the continued logs, label order 2, 2'', 2', 1, 1', 1'', 3) must be all True at one t1 in [10, 20].",
   "discsAt10" -> Table[discOf[j, 10], {j, 7}]|>, combDir <> "/data/comb-e.m"];
summaryExit[];
