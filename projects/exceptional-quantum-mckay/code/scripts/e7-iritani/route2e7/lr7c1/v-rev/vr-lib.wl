(* vr-lib.wl -- agent v-rev (E7 large radius, stage C1, adversarial rigour review), 7 Oct 2026.
   Shared definitions for INDEPENDENT NUMERICAL STRESS TESTS of the eight corner proofs.  NOT part of any proof: high-precision floats.
   The wall maps and value numerators are re-implemented here from the formulas stated in the corner agents' reports, and evaluated at
   random points of the polydiscs stored in the frozen corner files (c1-asm/final/data), along the path X(t) = xi + t d.
   Inputs (read only): PROJECT/scripts/data/e7/e7-group-data.m, e7-orbits.m; LR7/a1/data/e7-levi.m; E7C1/c1-asm/final/data/enc-*.m. *)
$HistoryLength = 0;
projDir = Global`pkgVProj;
e7c1 = (Global`pkgVSP <> "/e7lr2");
finDir = e7c1 <> "/c1-asm/final/data/";

nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
section[x_] := (Print[""]; Print["=== ", x, "   [", Round[AbsoluteTime[] - T0lib, 0.1], " s]"]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sf[x_] := ToString[NumberForm[N[x, 8], 6]];

(* ---------------- group data, Levi form, orbit sums ---------------- *)
gd7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
Cart = "Cart" /. gd7; marks = "marks" /. gd7;
fw = Inverse[Cart];
orbs = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
dd = {1, 1, 1, 2, 3, 4, 5};
QQ = Array[Qv, 7];
lev = Global`pkgGet[projDir <> "/work/route2e7/lr7/a1/data/e7-levi.m"];
RL = lev["R"];
sigEx = Table[Total[(Times @@ (QQ^(fw[[i]] - #))) & /@ orbs[[i]]], {i, 7}];
baseIdx = {1, 2, 4, 5, 6, 7};
(* numeric R_i(a1, a2, b3, b2, b1, g; Uu = 1/w3; q = {Q1..Q7}) *)
xqs = {xq1, xq2, xq3, xq4, xq5, xq6, xq7};
(* built with Function @@ {params, body}: With[{ex = ..}, Function[{params}, ex]] would rename the parameters (xa1 -> xa1$) and leave
   the body unevaluated (found in a trial run, logs/vr-sample-try8.log) *)
Do[Rf[i] = Function @@ {{xa1, xa2, xb3, xb2, xb1, xg, xU, xq1, xq2, xq3, xq4, xq5, xq6, xq7},
     RL[[i]] /. {aS[1] -> xa1, aS[2] -> xa2, bS[3] -> xb3, bS[2] -> xb2, bS[1] -> xb1, gS -> xg, W3 -> 1/xU} /. Thread[QQ -> xqs]}, {i, 7}];
(* RN[i, u, uu, q]: R_i at the base values u = (a1, a2, b3, b2, b1, g), 1/w3 = uu, Q = q *)
RN[i_, u_List, uu_, q_List] := Rf[i] @@ Join[u, {uu}, q];
(* sigma_i as a function of q: CoefficientRules for fast numeric evaluation *)
sigCR = Table[CoefficientRules[sigEx[[i]], QQ], {i, 7}];
sigNum[q_] := Table[Total[(#[[2]] Times @@ (q^#[[1]])) & /@ sigCR[[i]]], {i, 7}];

(* ---------------- the path ---------------- *)
prec = 120;
qPath[s_] := Table[N[Exp[2 Pi I marks[[k]]/48], prec] SetPrecision[s, prec]^(2 dd[[k]]), {k, 7}];
rPath[s_] := N[Exp[I Pi/12], prec] SetPrecision[s, prec];

(* ---------------- random points ---------------- *)
(* a point of the closed disc |z - c| <= rad: mode "bd" on the circle, "in" uniformly inside *)
rndPhase[] := Exp[2 Pi I RandomReal[{0, 1}, WorkingPrecision -> prec]];
rpt[c_, rad_, mode_] := c + rad If[mode === "bd", 1, Sqrt[RandomReal[{0, 1}, WorkingPrecision -> prec]]] rndPhase[];

(* ---------------- the corner data (frozen files) ---------------- *)
encF[f_] := Global`pkgGet[finDir <> f];
s0 = 41043/500000;
