(* w5r-lib.wl -- agent w5-rest (E7 large radius, workflow 5, stage D part 2), 7 Oct 2026.
   Shared definitions: the check framework, input paths (read only), exact rational helpers (enclosures of e^x, square and cube roots
   with outward rounding), and loaders for the workflow-4 data files.  Inputs are read by absolute path and never written.
   NOTE: never put a star right before a closing parenthesis inside a comment. *)
$HistoryLength = 0;
projDir = Global`pkgVProj;
lr7Dir = projDir <> "/work/route2e7/lr7";
lr7d4Dir = projDir <> "/work/route2e7/lr7d4";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
sci[x_] := Which[x === Infinity, "oo", x == 0, "0", True,
   Module[{e = Floor[Log10[Abs[N[x, 30]]]]}, ToString[NumberForm[N[x/10^e, 20], {5, 4}]] <> "e" <> ToString[e]]];
fmtQ[x_] := Which[x === Infinity, "oo", x === -Infinity, "-oo", True, ToString[x, InputForm] <> " (" <> ToString[N[x, 9]] <> ")"];
zeroQ[e_] := Together[e] === 0;

(* ---------------- exact rational helpers ---------------- *)
expPartial[x_, k_] := 1 + Sum[x^j/j!, {j, 1, k}];
(* rational enclosure of e^x for rational x: for 0 <= u <= 1/2, P_K(u) <= e^u <= P_K(u) + 2 u^(K+1)/(K+1)!; squaring m times *)
expBounds[x_] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 40},
   While[ax/2^m > 1/2, m++];
   lo = expPartial[ax/2^m, kk]^(2^m); hi = (expPartial[ax/2^m, kk] + 2 (ax/2^m)^(kk + 1)/(kk + 1)!)^(2^m);
   If[x >= 0, {lo, hi}, {1/hi, 1/lo}]];
(* outward rounding to d significant digits *)
rndUp[x_, d_ : 12] := If[x == 0, 0, Module[{e = Floor[Log10[N[Abs[x], 50]]]}, Ceiling[x 10^(d - 1 - e)]/10^(d - 1 - e)]];
rndDn[x_, d_ : 12] := If[x == 0, 0, Module[{e = Floor[Log10[N[Abs[x], 50]]]}, Floor[x 10^(d - 1 - e)]/10^(d - 1 - e)]];
(* certified rational bounds of x^(1/k) for rational x >= 0 (verified by exact powers) *)
rootLo[x_, k_, d_ : 15] := Module[{q}, If[x == 0, Return[0]]; q = Floor[N[x^(1/k), d + 10] 10^d]/10^d; While[q^k > x, q -= 10^-d]; q];
rootHi[x_, k_, d_ : 15] := Module[{q}, If[x == 0, Return[0]]; q = Ceiling[N[x^(1/k), d + 10] 10^d]/10^d; While[q^k < x, q += 10^-d]; q];
sqrtLo[x_] := rootLo[x, 2]; sqrtHi[x_] := rootHi[x, 2];
(* sin(pi/12) = (sqrt6 - sqrt2)/4, cos(pi/12) = (sqrt6 + sqrt2)/4: certified rational bounds *)
sin12Lo = (sqrtLo[6] - sqrtHi[2])/4; sin12Hi = (sqrtHi[6] - sqrtLo[2])/4;
cos12Lo = (sqrtLo[6] + sqrtLo[2])/4; cos12Hi = (sqrtHi[6] + sqrtHi[2])/4;
ups[x_] := x/(1 - x);

(* eB: certified rational upper bound of e^{-tD/2}, tD = 8 (the value used by every workflow-4 chart: 1832/10^5) *)
tD = 8;
eB = 1832/10^5;
eBcertQ := expPartial[tD/2, 80] > 1/eB;           (* partial sum of e^{tD/2} > 1/eB, all terms positive *)

(* ---------------- the monotone-in-ep test (as d3-node monoEpQ) ---------------- *)
laurentTerms[e_, x_] := Module[{y = Expand[e], ts},
   If[y === 0, Return[{}]];
   ts = If[Head[y] === Plus, List @@ y, {y}];
   Map[Module[{k = Exponent[#, x]}, {Simplify[#/x^k], k}] &, ts]];
monoEpQ[e_] := Module[{lt = laurentTerms[e, ep]}, AllTrue[lt, (Element[#[[1]], Rationals] && #[[1]] >= 0 && Element[#[[2]], Rationals] && #[[2]] >= 0) &]];
minEpExp[e_] := Module[{lt = laurentTerms[e, ep]}, If[lt === {}, Infinity, Min[lt[[All, 2]]]]];
