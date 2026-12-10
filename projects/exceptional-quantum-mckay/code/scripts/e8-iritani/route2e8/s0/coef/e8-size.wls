(* e8-size.wls [d1 d2 d3 d4 d5 d6 d7 d8] : E8 Iritani form, Stage 0, coef agent (9 Oct 2026).  The E8 analogue of
   work/route2e7/cert7/e7-size.wls and of the exponent-range part of e7-bound.wls, for the exact coefficients of
   D(Lambda; xi + t d) = sum_m a_m(t) Lambda^m = Disc(u(X) - Lambda e_3), Disc = prod over the 240 roots of (1 - e^beta).
   (1) S = the dominant weights kappa (Dynkin labels n, kappa = sum n_i omega_i) with 2 rho - kappa >= 0 in root coordinates
       (for E8 the weight lattice is the root lattice, so S = the real cone P' of e7-size): the possible monomials u^n of Disc;
       enumerated exactly by a recursion over the labels (the slack vector 2 rho - kappa is passed along, the last label is
       counted in closed form).  |S|, the counts by n_3, the largest n_3 (= the Lambda-degree 9).
   (2) The exponent bounds Kb_m := max over n in S with n_3 >= m of <(n - m e_3).omega, d> (|M| <= Kb_m for every exponent M of
       a_m along X = xi + t d, d dominant: e7-bound.wls (1)), for the direction d given on the command line (default: the
       E7-style choice d = (1,1,1,2,3,4,5,6) in Dynkin-label coordinates), and the level sums Kl_m = the sum of the (9 - m)
       largest levels, the levels being <lambda_p, d>/2 for the nine corner vectors lamC (twice) and lamP of
       work/eki/data/e8lg-fix.m (the E7 rule, which reproduces e7lg-fix's {102,102,103,104,105,107,110,122} for d = (1,1,1,2,3,4,5)).
   (3) The dictionary DictFileRed.bin of the T_k data (949468 exponent vectors, bytes) read from the project root (READ ONLY):
       its vectors are distinct, all lie in S, and their number is |S| (so the support of the T_k is exactly S).
   Writes data/e8-size.m next to this script.  One PASS/FAIL line per check, controls that must be detected, SUMMARY, exit 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
endRun[] := (Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
proj = "G:/My Drive/Projects/TypeECRC";
here = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
If[! DirectoryQ[here <> "data"], CreateDirectory[here <> "data"]];
args = Rest[$ScriptCommandLine];
dd = If[Length[args] >= 8, ToExpression /@ args[[1 ;; 8]], {1, 1, 1, 2, 3, 4, 5, 6}];
Print["e8-size.wls   ", DateString[], ";  d (Dynkin-label coordinates) = ", dd];
chk["d is regular dominant (all entries positive integers)", VectorQ[dd, IntegerQ] && Min[dd] > 0];
gd = Get[proj <> "/scripts/data/e8/e8-group-data.m"];
{Cart, marks, posRoots} = {"Cart", "marks", "posRoots"} /. gd;
Cinv = Inverse[Cart];
chk["E8 group data: 120 positive roots, the inverse Cartan matrix is integral, marks = (2,4,6,5,4,3,2,3)", Length[posRoots] == 120 && MatrixQ[Cinv, IntegerQ] && marks === {2, 4, 6, 5, 4, 3, 2, 3}];
rho2 = Total[posRoots];
chk["2 rho = sum of the positive roots has Dynkin labels (2,...,2) and equals twice the row sums of the inverse Cartan matrix", Cart . rho2 === ConstantArray[2, 8] && rho2 === 2 Total[Cinv]];
Print["  2 rho in root coordinates: ", rho2, ";  <2 rho, d> = ", rho2 . dd];
cols = Transpose[Cinv];                   (* cols[[i]] = omega_i in root coordinates *)
omegaD = cols . dd;                       (* <omega_i, d> *)
Print["  <omega_i, d> = ", omegaD];
nmax = Table[Floor[Min[rho2/cols[[i]]]], {i, 8}];
Print["  label bounds nmax = ", nmax, " (box size ", Times @@ (nmax + 1), ");  nmax_3 = the Lambda-degree bound = ", nmax[[3]]];
chk["the largest n_3 on S is 9 (the Lambda-degree of the curve, eq:E8P)", nmax[[3]] == 9 && Min[rho2 - 9 cols[[3]]] >= 0 && Min[rho2 - 10 cols[[3]]] < 0];
(* ---------- (1)+(2) the enumeration ---------- *)
count = 0; Kb = ConstantArray[-10^9, 10]; cntN3 = ConstantArray[0, 10]; nodes = 0;
rec[i_, slack_, n3_, val_] := Module[{kmax = Floor[Min[slack/cols[[i]]]]}, nodes++;
   If[i == 8,
    count += kmax + 1; cntN3[[n3 + 1]] += kmax + 1;
    Do[Kb[[m + 1]] = Max[Kb[[m + 1]], val + kmax omegaD[[8]] - m omegaD[[3]]], {m, 0, n3}],
    Do[rec[i + 1, slack - k cols[[i]], If[i == 3, k, n3], val + k omegaD[[i]]], {k, 0, kmax}]]];
rec[1, rho2, 0, 0];
Print["  |S| = ", count, ";  recursion nodes ", nodes, ";  counts by n_3 (n_3 = 0..9): ", cntN3, tm[]];
chk["the counts by n_3 add up to |S| and n_3 = 9 occurs", Total[cntN3] == count && cntN3[[10]] > 0];
chk["Kb_0 = <2 rho, d> (the maximum of <kappa, d> over S is at kappa = 2 rho)", Kb[[1]] == rho2 . dd];
chk["Kb_9 = 0 (the only kappa in S with n_3 = 9 is 9 omega_3 itself)", Kb[[10]] == 0 && cntN3[[10]] == 1];
chk["the exponent bounds decrease strictly: Kb_0 > Kb_1 > ... > Kb_9", And @@ Table[Kb[[m]] > Kb[[m + 1]], {m, 9}]];
(* the levels *)
fx = Get[proj <> "/work/eki/data/e8lg-fix.m"];
{lamP, lamC} = {"lamP", "lamC"} /. fx;
levels = Join[{lamC . dd/2, lamC . dd/2}, Table[l . dd/2, {l, lamP}]];
Print["  levels <lambda_p, d>/2 (node pair C+-, then the seven lamP of e8lg-fix.m): ", levels, ";  sorted: ", Sort[levels]];
chk["the nine levels are integers whose sum is <2 rho, d> (2 lamC + sum lamP = 2 x 2 rho in root coordinates)", VectorQ[levels, IntegerQ] && Total[levels] == rho2 . dd && 2 lamC + Total[lamP] === 2 rho2];
chk["the levels are pairwise distinct except for the node pair (the E7 condition on d)", Length[Union[levels]] == 8 && levels[[1]] == levels[[2]]];
Kl = Table[Total[Take[Sort[levels, Greater], 9 - m]], {m, 0, 9}];
Print["  rigorous exponent bounds Kb_m (m = 0..9) = ", Kb, ";  level sums Kl_m = ", Kl];
chk["Kb_m = the sum of the (9 - m) largest levels for every m (the E7 pattern, e7-bound.wls)", Kb === Kl];
nCoef = Total[2 Kb + 1];
Print["  number of coefficients B_{m,M}: sum_m (2 Kb_m + 1) = ", nCoef, " (E7: 7897);  DFT length needed: 2 Kb_0 + 1 = ", 2 Kb[[1]] + 1, ", smallest multiple of 120 at least that: ", 120 Ceiling[(2 Kb[[1]] + 1)/120]];
(* E7 cross-check of the level rule, from e7lg-fix.m and d = (1,1,1,2,3,4,5) *)
Module[{fx7 = Get[proj <> "/work/eki/data/e7lg-fix.m"], lv7, dd7 = {1, 1, 1, 2, 3, 4, 5}},
  lv7 = Join[{("lamC" /. fx7) . dd7/2, ("lamC" /. fx7) . dd7/2}, Table[l . dd7/2, {l, "lamP" /. fx7}]];
  chk["the level rule <lambda_p, d>/2 reproduces the E7 levels {102,102,103,104,105,107,110,122} of e7-size.wls from e7lg-fix.m", Sort[lv7] === {102, 102, 103, 104, 105, 107, 110, 122}]];
(* ---------- (3) the dictionary of the T_k data ---------- *)
M = Partition[BinaryReadList[proj <> "/DictFileRed.bin"], 8];
Print["  DictFileRed.bin: ", Length[M], " exponent vectors (bytes), max entry per coordinate ", Max /@ Transpose[M], ", max n_3 = ", Max[M[[All, 3]]], tm[]];
chk["the dictionary has 949468 vectors, all distinct", Length[M] == 949468 && Length[DeleteDuplicates[M]] == 949468];
rc = M . Cinv;                            (* root coordinates of kappa = sum n_i omega_i, row by row *)
chk["every dictionary vector lies in S (2 rho - kappa >= 0 in root coordinates)", Min[ConstantArray[rho2, Length[M]] - rc] >= 0];
dictN3 = Table[Count[M[[All, 3]], m], {m, 0, 9}];
Print["  |S| - |dictionary| = ", count - Length[M], " dominant weights below 2 rho carry no monomial of any T_k;  dictionary counts by n_3: ", dictN3, ";  S minus dictionary by n_3: ", cntN3 - dictN3];
chk["the dictionary (the union of the supports of T_1..T_120) is a subset of S, so the exponent bounds Kb_m taken over S are valid for Disc", Length[M] <= count && Min[cntN3 - dictN3] >= 0];
ctrl["a vector with n_3 raised to 10 is not in S (the dominance test is not vacuous)", Module[{v = ConstantArray[0, 8]}, v[[3]] = 10; Min[rho2 - Cinv . v] < 0]];
ctrl["the enumeration with 2 rho - alpha_1 in place of 2 rho gives fewer than |S| points (the count is not vacuous)", Module[{c2 = 0, rec2},
   rec2[i_, slack_] := Module[{kmax = Floor[Min[slack/cols[[i]]]]}, If[kmax < 0, Return[Null, Module]]; If[i == 8, c2 += kmax + 1, Do[rec2[i + 1, slack - k cols[[i]]], {k, 0, kmax}]]];
   rec2[1, rho2 - UnitVector[8, 1]]; Print["    count with 2 rho - alpha_1: ", c2]; 0 < c2 < count]];
Put[<|"note" -> "e8-size.wls (E8 Iritani form, stage 0): S = dominant kappa <= 2 rho, exponent bounds Kb_m along d, levels <lambda_p, d>/2",
   "dd" -> dd, "rho2" -> rho2, "omegaD" -> omegaD, "nmax" -> nmax, "S" -> count, "cntN3" -> cntN3, "dict" -> Length[M], "dictN3" -> dictN3, "Kb" -> Kb, "Kl" -> Kl, "levels" -> levels, "nCoef" -> nCoef, "N120" -> 120 Ceiling[(2 Kb[[1]] + 1)/120]|>, here <> "data/e8-size.m"];
Print["  wrote data/e8-size.m"];
endRun[];
