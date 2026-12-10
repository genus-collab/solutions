(* v8lib.wl -- agent v-ver (lr8d4 = E8 WF4, round-1 verifier), 17 Oct 2026.
   INDEPENDENT NUMERICAL STRESS TEST of the pointwise local bounds of the chart agents (NOT part of any proof; a sanity test of the
   certified statements, written from scratch; only the INPUT DATA are shared with the agents: the group data, the eight Levi forms (proved
   identities), the corner table, and the agents' data files of record read from the byte copies in v-ver/copies).

   THE TRUE FIBRE POINT over (t, lambda_C) on the upper sheet:
     (1) my own fixed-point iteration of the Levi system  base_j = sigma_{i_j} - R_{i_j}(base, 1/w3)  (i_j = 1, 2, 4, 5, 6, 7, 8) and the node
         equation w3 = sigma_3 - lambda_C - R_3(base, 1/w3), started at base = 1, w3 = -lambda_C (the upper root), in fixed precision;
         sigma_i from MY OWN Weyl-orbit enumeration (BFS by reflections, closure checked), grouped exactly by (delta-order, phase);
     (2) the arm roots as the roots of the three arm polynomials (cubic, quintic, quadratic) at high precision;
     (3) at selected points the RAW orbit sums S_i(Q, w) of all 881760 weights are evaluated at the w-vector rebuilt from the roots and compared
         with sigma_i (i != 3), sigma_3 - lambda_C (independent of the Levi form; a transcription check).
   THE EXACT MODEL PARAMETERS are computed from the ROOTS only (no chart formula): A1 pairs -r1 r2/(r1 + r2)^2; the A2 affine parameter of a triple;
   the A3 invariant -(27/64) I^3/J^2 of the four small quintic roots; for p7 the critical value lambda_c(t) (top double root, by my own iteration)
   and the optimal matching of the five roots with the model roots at lam = lambda lambdaS/lambda_c.
   THE MAJORANTS are evaluated from the agents' data files as stored (Functions of (y, delta); the d3-quint DAGs by my own evaluator, with the heads
   evaluated only inside their domains (outside: +Infinity, so a minF branch outside its domain is discarded, as the certificate's evaluator does)). *)
$HistoryLength = 0;
v8proj = Global`pkgVProj;
v8my = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
v8dir = StringReplace[v8my, RegularExpression["/scripts/?$"] -> ""];
v8cp = v8dir <> "/copies/";

nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
v8T0 = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - v8T0, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - v8T0, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
v8sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
sf[x_] := If[NumericQ[x], If[x == 0, "0", ToString[ScientificForm[N[x], 5, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]], ToString[x]];
nf[x_, k_ : 6] := If[NumericQ[x], ToString[NumberForm[N[x], k]], ToString[x]];

(* ---------------- inputs (read only), pinned ---------------- *)
v8pins = <|
   "group" -> {v8proj <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   "levi1" -> {v8proj <> "/work/route2e8/s0/lr/data/e8-levi-1.m", "9afc349f0624d80fe586c5bf4f26ed1968f008c524a84936ffe7032d73eba805"},
   "levi2" -> {v8proj <> "/work/route2e8/s0/lr/data/e8-levi-2.m", "4cd6d009abc4143835ddf7b4f41dc58dc4dc79cfbd3b9524446749bdb3f04707"},
   "levi3" -> {v8proj <> "/work/route2e8/s0/lr/data/e8-levi-3.m", "f28d8e189a2640ede54dff45b9e213516ae9da2763606775d0782687deab6b5a"},
   "levi4" -> {v8proj <> "/work/route2e8/s0/lr/data/e8-levi-4.m", "f87586e3db6732733f0c684eae81b338a5b8ae9046eade1cb6199e21aeab15c0"},
   "levi5" -> {v8proj <> "/work/route2e8/s0/lr/data/e8-levi-5.m", "0c188f6c15069551cadd260b6dee7c4005a249dfea2757f347a3be5441f38930"},
   "levi6" -> {v8proj <> "/work/route2e8/s0/lr/data/e8-levi-6.m", "3eb2101cdb893f9bfb6d33b540f21230da2add709a3d3ec5e1ca8f1b1d09c9c7"},
   "levi7" -> {v8proj <> "/work/route2e8/s0/lr/data/e8-levi-7.m", "e791ad6ff8bed7598fa5a425a9ddefa7c834fe4b64cb39d58de6ed7f0ad793d2"},
   "levi8" -> {v8proj <> "/work/route2e8/s0/lr/data/e8-levi-8.m", "886e6e24a14db5aa55451c48bd449df256b10c036e04da22531cf5172ea0ebea"},
   "corners" -> {v8proj <> "/work/route2e8/lr8/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"}|>;
v8dataFiles = <|"C" -> "d3-node/data/local-C.m", "base" -> "d3-node/data/local-base.m", "E2E1" -> "d3-cub/data/local-E2E1.m",
   "p1" -> "d3-cub/data/local-p1.m", "p8" -> "d3-cub/data/local-p8.m", "E4E5" -> "d3-quint/data/local-E4E5.m", "E5E6" -> "d3-quint/data/local-E5E6.m",
   "E6E7" -> "d3-a3/data/local-E6E7.m", "E6E7supp" -> "d3-a3/data/local-E6E7-supp.m", "p7" -> "d3-a4/data/local-p7.m", "p7top" -> "d3-a4/data/local-p7-top.m"|>;
v8dataPins = <|"C" -> "e16101a3ac9203dc36d2c323f150d335013f529ac99c4ea9afbf937d2d64905a", "base" -> "6d54d185f96071458a0524b869cadf168a1a16faa46a8c5377d10ab2997801f8",
   "E2E1" -> "2b81f274fd2076d9ca2170c722983492612e745b5e09b6b6ebb9fea8540bbc1e", "p1" -> "0c43776211f0b2d607cc9ed8158b536ea5d3bb28a4448379b519a659d3aaa407",
   "p8" -> "cb5ea6e5dd2f2f61fe73ccaaa174ebdf3fb63be71b4c14cb83f5344e99a41e8b", "E4E5" -> "e4ec048c0918247f02e1c4f4aee9535d325c87010067b5795c6debb23479e50a",
   "E5E6" -> "cdaa80f713c9e2c0597a4cbcd7cf2dc60beec0ec9aa76455e1199cef93e6ce10", "E6E7" -> "a8d4ab713e828c76275689ecf5121350269ba4cd397acae529ea2e7f248a356d",
   "E6E7supp" -> "eddddeb146bc1179abc08c4c1dac0f6e5041826ec7588373cb865f674c10d434", "p7" -> "1fc590898df9a48e0de721a484696bdac0182fffc37ee4a6f794d365479d4d88",
   "p7top" -> "acc8a8b39221740603ca5085b87d152bab1c3e6b6aa8d9a07e4305b7d0ad40b7"|>;
v8inputsOK := AllTrue[Values[v8pins], v8sha[#[[1]]] === #[[2]] &] && AllTrue[Keys[v8dataFiles], v8sha[v8cp <> v8dataFiles[#]] === v8dataPins[#] &];

(* ---------------- group data ---------------- *)
v8gd = Global`pkgGet[v8pins["group"][[1]]];
cartE8 = "Cart" /. v8gd; marksE8 = "marks" /. v8gd;
fwE8 = Inverse[cartE8];                               (* rows: root coordinates of the fundamental weights *)
ddE8 = {2, 1, 1, 2, 1, 1, 1, 3};
v8orbitSizes = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};

(* ---------------- MY Weyl-orbit enumeration (Dynkin labels; lowering simple reflections, bucketed by height) ---------------- *)
v8orbit[i_] := Module[{bk, lay = {}, h, L, sub, ch, dh},
   bk = <|Total[fwE8[[i]]] -> {UnitVector[8, i]}|>;
   While[Length[bk] > 0,
    h = Max[Keys[bk]]; L = DeleteDuplicates[bk[h]]; bk = KeyDrop[bk, h];
    AppendTo[lay, L];
    Do[sub = Pick[L, Positive[L[[All, k]]]];
     If[Length[sub] > 0,
      ch = sub - Outer[Times, sub[[All, k]], cartE8[[k]]];
      dh = sub[[All, k]];
      Do[Module[{sel = Pick[ch, dh, d0]}, bk[h - d0] = Join[Lookup[bk, h - d0, {}], sel]], {d0, Union[dh]}]], {k, 8}]];
   Developer`ToPackedArray[Join @@ lay]];
v8orb = Table[v8orbit[i], {i, 8}];
v8orbM = Table[Developer`ToPackedArray[ConstantArray[fwE8[[i]], Length[v8orb[[i]]]] - v8orb[[i]] . fwE8], {i, 8}];    (* omega_i - mu, root coords *)
v8orbMD = Table[v8orbM[[i]] . ddE8, {i, 8}];                       (* delta-order (m.d) *)
v8orbMP = Table[Mod[v8orbM[[i]] . marksE8, 120], {i, 8}];           (* phase (m.marks mod 120): Q^m = e^{2 pi i p/120} delta^n *)
v8closure[i_] := Module[{o = Sort[v8orb[[i]]]}, AllTrue[Range[8], Sort[v8orb[[i]] - Outer[Times, v8orb[[i]][[All, #]], cartE8[[#]]]] === o &]];
v8sigTally = Table[Tally[Transpose[{v8orbMD[[i]], v8orbMP[[i]]}]], {i, 8}];

(* ---------------- the Levi forms (proved identities; read only) ---------------- *)
v8baseSyms = {aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS};      (* base unknowns <- S-index 1, 2, 4, 5, 6, 7, 8 *)
v8baseIdx = {1, 2, 4, 5, 6, 7, 8};
v8levi = Table[Module[{d = Global`pkgGet[v8pins["levi" <> ToString[i]][[1]]]}, If[d["i"] =!= i, Print["FAIL  wrong Levi file ", i]; Exit[3]]; d["S"]], {i, 8}];
v8grade0 = Table[Coefficient[v8levi[[i]], gradeTag, 0], {i, 8}];
v8R = Table[Expand[(v8levi[[i]] - v8grade0[[i]]) /. gradeTag -> 1], {i, 8}];
v8vars = Join[v8baseSyms, {v8Ww}, Array[Qv, 8]];
v8RW = Table[Expand[v8R[[i]] /. W3 -> 1/v8Ww], {i, 8}];
v8CR = Table[CoefficientRules[v8RW[[i]], v8vars], {i, 8}];

(* ---------------- numerical environment at time t ---------------- *)
(* setT[t, wp, wmax]: Q_k, sigma_i, and the Levi polynomials with numerical coefficients, pruned to the terms of modulus > 10^-(wp + 12)
   when |base_j| <= 1.02 and |1/w3| <= wmax (a numerical truncation for the stress test only; the dropped part is bounded and printed) *)
setT[t_, wp_, wmax_] := Module[{lq, crs, keep, mag, dropped},
   v8t = t; v8wp = wp; v8wmax = wmax;
   v8logQ = N[2 Pi I marksE8/120 - ddE8 t, wp + 40];
   v8Q = Exp[v8logQ];
   v8sigma = Table[Total[(#[[2]] Exp[N[2 Pi I #[[1, 2]]/120 - #[[1, 1]] t, wp + 40]]) & /@ v8sigTally[[i]]], {i, 8}];
   v8droppedMax = 0;
   v8Rnum = Table[
     crs = v8CR[[i]];
     mag = (Log[10., Abs[#[[2]]]] - N[#[[1, 9 ;; 16]] . ddE8] t/Log[10.] + Total[#[[1, 1 ;; 7]]] Log[10., 1.02] + #[[1, 8]] Log[10., N[wmax]]) & /@ crs;
     keep = Pick[crs, Thread[mag > -(wp + 12)]];
     dropped = Total[10.^Select[Pick[mag, Thread[mag <= -(wp + 12)]], # > -300 &]];
     v8droppedMax = Max[v8droppedMax, dropped];
     <|"coef" -> ((#[[2]] Exp[#[[1, 9 ;; 16]] . v8logQ]) & /@ keep), "exp" -> Developer`ToPackedArray[keep[[All, 1, 1 ;; 8]]],
      "max" -> Max /@ Transpose[Join[keep[[All, 1, 1 ;; 8]], {ConstantArray[0, 8]}]], "n" -> Length[keep], "nAll" -> Length[crs]|>, {i, 8}];];
evalR[i_, x_] := Module[{d = v8Rnum[[i]], pw},
   If[d["n"] == 0, Return[0]];
   pw = Table[x[[j]]^Range[0, d["max"][[j]]], {j, 8}];
   d["coef"] . (Times @@ Table[pw[[j]][[d["exp"][[All, j]] + 1]], {j, 8}])];
fixP[expr_] := Block[{$MinPrecision = v8wp + 10, $MaxPrecision = v8wp + 10}, expr];
SetAttributes[fixP, HoldAll];

(* the upper-sheet fibre point over lambda_C: base and node by Gauss-Seidel fixed-point iteration (my own); x = (base (7), 1/w3) *)
fibre[lC0_, x0_ : Automatic] := fixP[Module[{lC = SetPrecision[lC0, v8wp + 10], x, xn, base, w3, err = 1, it = 0},
    x = If[x0 === Automatic, Append[ConstantArray[SetPrecision[1, v8wp + 10], 7], -1/lC], SetPrecision[x0, v8wp + 10]];
    While[err > 10^-(v8wp + 2) && it < 300,
     base = v8sigma[[v8baseIdx]] - Table[evalR[ii, x], {ii, v8baseIdx}];
     xn = Append[base, x[[8]]];
     w3 = v8sigma[[3]] - lC - evalR[3, xn];
     xn[[8]] = 1/w3;
     err = Max[Abs[(xn - x)[[1 ;; 7]]], Abs[(xn[[8]] - x[[8]])/xn[[8]]]];
     x = xn; it++];
    <|"x" -> x, "w3" -> 1/x[[8]], "lC" -> lC, "it" -> it, "err" -> err|>]];
(* the base at a FIXED w3 (node chart), and lambda_C(w3) *)
baseAt[w30_, x0_ : Automatic] := fixP[Module[{w3 = SetPrecision[w30, v8wp + 10], x, xn, err = 1, it = 0},
    x = If[x0 === Automatic, Append[ConstantArray[SetPrecision[1, v8wp + 10], 7], 1/w3], SetPrecision[x0, v8wp + 10]];
    x[[8]] = 1/w3;
    While[err > 10^-(v8wp + 2) && it < 300,
     xn = Append[v8sigma[[v8baseIdx]] - Table[evalR[ii, x], {ii, v8baseIdx}], 1/w3];
     err = Max[Abs[(xn - x)[[1 ;; 7]]]]; x = xn; it++];
    <|"x" -> x, "w3" -> w3, "lC" -> v8sigma[[3]] - w3 - evalR[3, x], "it" -> it, "err" -> err|>]];
(* the residual of the Levi system at a point (relative) *)
leviResidual[fb_] := fixP[Module[{x = fb["x"]}, Max[Join[Abs[x[[1 ;; 7]] - (v8sigma[[v8baseIdx]] - Table[evalR[ii, x], {ii, v8baseIdx}])],
     {Abs[(1/x[[8]]) - (v8sigma[[3]] - fb["lC"] - evalR[3, x])]/Abs[1/x[[8]]]}]]]];

(* the arm roots (sorted by decreasing modulus) *)
v8roots[cf_List] := Module[{z}, SortBy[z /. Quiet[NSolve[Sum[cf[[k]] z^(Length[cf] - k), {k, Length[cf]}] == 0, z, WorkingPrecision -> v8wp + 5], {NSolve::precw}], -Abs[#] &]];
armRoots[fb_] := Module[{x = SetPrecision[fb["x"], v8wp + 10], w3 = SetPrecision[fb["w3"], v8wp + 10], Q = SetPrecision[v8Q, v8wp + 10], a1, a2, b4, b3, b2, b1, g},
    {a1, a2, b4, b3, b2, b1, g} = x[[1 ;; 7]];
    <|"e" -> v8roots[{1, -a1, Q[[1]] a2, -Q[[1]]^2 Q[[2]] w3}],
     "f" -> v8roots[{1, -b1, Q[[7]] b2, -Q[[7]]^2 Q[[6]] b3, Q[[7]]^3 Q[[6]]^2 Q[[5]] b4, -Q[[7]]^4 Q[[6]]^3 Q[[5]]^2 Q[[4]] w3}],
     "g" -> v8roots[{1, -g, Q[[8]] w3}]|>];
wFromRoots[rt_, w3_] := Module[{e = rt["e"], f = rt["f"], g = rt["g"], Q = v8Q},
   {e[[1]], e[[1]] e[[2]]/Q[[1]], w3, f[[1]] f[[2]] f[[3]] f[[4]]/(Q[[7]]^3 Q[[6]]^2 Q[[5]]), f[[1]] f[[2]] f[[3]]/(Q[[7]]^2 Q[[6]]), f[[1]] f[[2]]/Q[[7]], f[[1]], g[[1]]}];
(* raw orbit sums: S_i(Q, w) = sum_{mu in W omega_i} Q^(omega_i - mu) w^(Dynkin(mu)); relative defect against sigma_i (i != 3), sigma_3 - lambda_C *)
rawDefect[w_, lC_] := fixP[Module[{lw = Log[SetPrecision[w, v8wp + 10]], res = {}, terms, tg},
    Do[terms = Exp[N[2 Pi I/120, v8wp + 10] v8orbMP[[i]] - v8t v8orbMD[[i]] + v8orb[[i]] . lw];
     tg = If[i == 3, v8sigma[[3]] - lC, v8sigma[[i]]];
     AppendTo[res, Abs[Total[terms] - tg]/Total[Abs[terms]]], {i, 8}];
    Max[res]]];

(* ---------------- the corners ---------------- *)
v8corn = Global`pkgGet[v8pins["corners"][[1]]]["corners"];
v8Mp = <|"E2E1" -> Qv[2], "p1" -> Qv[1]^2 Qv[2], "p8" -> Qv[8], "E4E5" -> Qv[4], "E5E6" -> Qv[4] Qv[5]^2, "E6E7" -> Qv[4] Qv[5]^2 Qv[6]^3,
   "p7" -> Qv[4] Qv[5]^2 Qv[6]^3 Qv[7]^4|>;
v8cornName = <|"E2E1" -> "E2&E1", "p1" -> "p1", "p8" -> "p8", "E4E5" -> "E4&E5", "E5E6" -> "E5&E6", "E6E7" -> "E6&E7", "p7" -> "p7"|>;
v8level = <|"E2E1" -> 200, "p1" -> 204, "p8" -> 202, "E4E5" -> 201, "E5E6" -> 203, "E6E7" -> 206, "p7" -> 210|>;
MpNum[k_] := v8Mp[k] /. Qv[j_] :> v8Q[[j]];

(* ---------------- exact model parameters from the ROOTS ---------------- *)
lamA1[r1_, r2_] := -r1 r2/(r1 + r2)^2;
a2Par[r_List, tot_ : Automatic] := Module[{y = r/If[tot === Automatic, Total[r], tot], al, be, s, c},   (* tot: the exact e1 of the triple when known (Vieta; no cancellation) *)
   al = y[[1]] y[[2]] + y[[1]] y[[3]] + y[[2]] y[[3]]; be = Times @@ y; s = Sqrt[1 - 3 al]; c = (1 - s)/3;
   <|"lamEx" -> (c^2 (1 - 2 c) - be)/s^3, "phi" -> Log[y/(y - c)], "al" -> al, "c" -> c, "s" -> s|>];
a2ParVieta[{e1_, e2_, e3_}, r_List] := Module[{al = e2/e1^2, be = e3/e1^3, s, c, y = r/e1},
   s = Sqrt[1 - 3 al]; c = (1 - s)/3;
   <|"lamEx" -> (c^2 (1 - 2 c) - be)/s^3, "phi" -> Log[y/(y - c)], "al" -> al, "c" -> c, "s" -> s|>];
a3Inv[f_List] := Module[{b = -Total[f], c = Total[Times @@@ Subsets[f, {2}]], d = -Total[Times @@@ Subsets[f, {3}]], e = Times @@ f, I4, J4},
   I4 = 12 e - 3 b d + c^2; J4 = 72 c e + 9 b c d - 27 d^2 - 27 e b^2 - 2 c^3; <|"lamEx" -> -(27/64) I4^3/J4^2, "I" -> I4, "J" -> J4|>];
(* the Moebius chart of the A3 corner, rebuilt from the roots: model roots u_k of u^4 - u^3 - lam, the matching sigma for which the Moebius map
   through three pairs sends the fourth correctly and is closest to a scaling; returns c1, c2 (M(u) = S (u + c1)/(1 + c2 u)) and max |Phi_ij| *)
a3Phi[f4_List, lam_] := Module[{u, best = {Infinity}, mob, cand},
   u = Module[{z}, z /. Quiet[NSolve[z^4 - z^3 - SetPrecision[lam, v8wp + 5] == 0, z, WorkingPrecision -> v8wp], {NSolve::precw}]];
   mob[ul_, yl_] := Module[{S, c1, c2, sol, eqs},
     (* y = S (u + c1)/(1 + c2 u)  <=>  y + c2 u y - S u - S c1 = 0: linear in (c2, S, Sc1) *)
     sol = Quiet[LinearSolve[Table[{ul[[k]] yl[[k]], -ul[[k]], -1}, {k, 3}], -yl[[1 ;; 3]]]];
     If[! VectorQ[sol, NumericQ], Return[{Infinity}]];
     {c2, S} = sol[[1 ;; 2]]; c1 = sol[[3]]/S;
     {Abs[S (ul[[4]] + c1)/(1 + c2 ul[[4]]) - yl[[4]]]/Abs[yl[[4]]] + Abs[c1] + Abs[c2], c1, c2, S}];
   Do[cand = mob[u[[p]], f4]; If[cand[[1]] < best[[1]], best = Join[cand, {p}]], {p, Permutations[Range[4]]}];
   Module[{c1 = best[[2]], c2 = best[[3]], up = u[[best[[5]]]], ph},
    ph = Log[1 + c1/up] - Log[1 + c2 up];                      (* phi_k up to the common factor S: Phi_ij = ph_i - ph_j *)
    <|"c1" -> c1, "c2" -> c2, "S" -> best[[4]], "fit" -> best[[1]] - Abs[c1] - Abs[c2], "maxPhi" -> Max[Abs[Flatten[Outer[Subtract, ph, ph]]]],
     "phi" -> ph|>]];

(* ---------------- the stored majorants ---------------- *)
v8dat = Association[(# -> Global`pkgGet[v8cp <> v8dataFiles[#]]) & /@ Keys[v8dataFiles]];
(* the d3-quint DAGs: heads evaluated inside their domains only *)
v8nI[a_] := NumericQ[a] || a === Infinity;
v8headRules = {inv1m[a_?v8nI] :> If[a < 1, 1/(1 - a), Infinity], nlog1m[a_?v8nI] :> If[a < 1, -Log[1 - a], Infinity],
   phiF[a_?v8nI] :> If[a < 1, a/(1 - a), Infinity], invSqrt1m[a_?v8nI] :> If[a < 1, 1/Sqrt[1 - a], Infinity],
   opsInv[a_?v8nI] :> If[a <= 1, 1/(1 + Sqrt[1 - a]), Infinity], sqrtU[a_?v8nI] :> Sqrt[a], cbrtU[a_?v8nI] :> If[a === Infinity, Infinity, CubeRoot[a]],
   expF[a_?v8nI] :> Exp[a], maxF[a__?v8nI] :> Max[a], minF[a__?v8nI] :> Min[a]};
dagVal[dag_, dlv_, yyv_] := Module[{tab = <||>, f},
   f[n_] := If[KeyExistsQ[tab, n], tab[n],
      tab[n] = Module[{ex = (dag["nodes"][n] /. nd[m_] :> f[m]) /. {Global`dl -> dlv, Global`yy -> yyv}},
        ex = ex //. v8headRules; If[NumericQ[ex], N[ex, 40], ex]]];
   f[dag["top"][[1]]]];
fnVal[fn_, yv_, dv_] := N[fn[yv, dv], 40];

(* ---------------- p7: the critical value lambda_c(t) (top double root of the quintic arm), by my own iteration ---------------- *)
(* given the base data, the double-root condition P(v) = P'(v) = 0 near v = 4/5 fixes bf = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v;
   bf = M_p w3/b1^5 and M_p w3 = T3 - lambda_p (T3 = M_p (sigma_3 - R_3)) give lambda_p = T3 - bf b1^5; iterate with the base at lambda_p *)
p7crit[] := Module[{Mp = MpNum["p7"], lamp, fb = Automatic, x, b1, b2, b3, b4, al2, al3, al4, v, bf, T3, it = 0, err = 1, lamn, Q = v8Q},
   lamp = N[256/3125 (1 - (5/4) Q[[7]]), v8wp + 10];
   While[err > 10^-(v8wp - 5) && it < 60,
    fb = fibre[lamp/Mp, If[fb === Automatic, Automatic, fb["x"]]];
    x = fb["x"]; {b4, b3, b2, b1} = x[[3 ;; 6]];
    al2 = Q[[7]] b2/b1^2; al3 = Q[[7]]^2 Q[[6]] b3/b1^3; al4 = Q[[7]]^3 Q[[6]]^2 Q[[5]] b4/b1^4;
    v = vv /. FindRoot[5 vv^4 - 4 vv^3 + 3 al2 vv^2 - 2 al3 vv + al4 == 0, {vv, 4/5}, WorkingPrecision -> v8wp + 5];
    bf = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v;
    T3 = Mp (v8sigma[[3]] - evalR[3, x]);
    lamn = T3 - bf b1^5;
    err = Abs[lamn/lamp - 1]; lamp = lamn; it++];
   <|"lambdaC" -> lamp, "it" -> it, "err" -> err, "vS" -> v, "fb" -> fb|>];
(* p7 at a point: v_i = f_i/b1 (b1 = e1(f)), model roots u_i at lam = lambda_p lambdaS/lambda_c, the optimal of the 120 matchings *)
v8perms5 = Permutations[Range[5]];
p7phi[rt_, lamp_, lamc_, b1_ : Automatic] := Module[{f = rt["f"], v, u, lam, best = Infinity, bp, ph},
   v = f/If[b1 === Automatic, Total[f], b1]; lam = lamp (256/3125)/lamc;   (* b1 = e1(f) exactly (Vieta; no cancellation at large |lambda|) *)
   u = Module[{z}, z /. NSolve[z^5 - z^4 + lam == 0, z, WorkingPrecision -> v8wp]];
   Do[Module[{m = Max[Abs[Log[v[[p]]/u]]]}, If[m < best, best = m; bp = p]], {p, v8perms5}];
   ph = Log[v[[bp]]/u];
   <|"maxPhi" -> best, "phi" -> ph, "c" -> Mean[ph], "maxDev" -> Max[Abs[ph - Mean[ph]]], "eta" -> (Times @@ v)/(Times @@ u) - 1|>];

(* ---------------- one chart at one point: the true quantities and the majorant ratios ---------------- *)
(* returns an Association with "theta", "Theta", "ratio" (|theta|/Theta), and Phi ratios where applicable *)
v8delta[] := N[Exp[-v8t], v8wp];
chartPoint[k_, o_, ph_, xw_ : Automatic, extra_ : <||>] := Module[{y, lamp, lC, fb, rt, e, f, g, lex, th, out, dl = v8delta[], par, Mp = MpNum[k]},
   y = N[Exp[o v8t], v8wp + 10]; lamp = y Exp[I SetPrecision[ph, v8wp + 10]]; lC = SetPrecision[lamp/Mp, v8wp + 10];
   fb = fibre[lC, xw]; rt = armRoots[fb]; e = rt["e"]; f = rt["f"]; g = rt["g"];
   out = <|"k" -> k, "o" -> o, "ph" -> ph, "y" -> y, "fb" -> fb, "baseDev" -> Max[Abs[fb["x"][[1 ;; 7]] - 1]], "nodeDev" -> fixP[Abs[v8sigma[[3]] - evalR[3, fb["x"]]]]|>;   (* = |w3 + lambda_C| at the fixed point (node equation); exact identity, no cancellation *)
   Switch[k,
    "E2E1", lex = lamA1[e[[2]], e[[3]]],
    "p1", par = a2ParVieta[{fb["x"][[1]], v8Q[[1]] fb["x"][[2]], v8Q[[1]]^2 v8Q[[2]] fb["w3"]}, e]; lex = par["lamEx"]; out["maxPhi"] = Max[Abs[par["phi"]]],
     (* p1: the triple is ALL three cubic roots, so its A2 parameter is a function of e1 = a1, e2 = Q1 a2, e3 = Q1^2 Q2 w3 (Vieta, exact; the roots
        are used only for the Phi terms): no cancellation at large |lambda| *)
    "p8", lex = lamA1[g[[1]], g[[2]]],
    "E4E5", lex = lamA1[f[[4]], f[[5]]],
    "E5E6", par = a2Par[f[[3 ;; 5]]]; lex = par["lamEx"]; out["maxPhi"] = Max[Abs[par["phi"]]]; out["al"] = par["al"],
    "E6E7", par = a3Inv[f[[2 ;; 5]]]; lex = par["lamEx"]; out["phiA3"] = a3Phi[f[[2 ;; 5]]/Total[f[[2 ;; 5]]], lex],
    "p7", lex = lamp (256/3125)/extra["lamc"]; out["p7"] = p7phi[rt, lamp, extra["lamc"], fb["x"][[6]]]];
   th = Log[lex/lamp];
   out["lamEx"] = lex; out["theta"] = th; out["roots"] = rt;
   out];

(* ---------------- the majorant ratios at a point (the stored majorants, evaluated at (y, delta) of the point) ---------------- *)
(* tier "X" or "S"; for E6E7 also "Sref" (the refined Tier S majorant of the supplement); for p7 "top" adds the PhiTop test (y >= 32) *)
ratios[pt_, tier_] := Module[{k = pt["k"], y = pt["y"], dl = v8delta[], d, r = <||>, Th, Ph},
   d = v8dat[k];
   Switch[k,
    "E2E1" | "p8", Th = fnVal[d["Theta"], y, dl]; r["theta"] = Abs[pt["theta"]]/Th,
    "p1", Th = fnVal[d["Theta"], y, dl]; r["theta"] = Abs[pt["theta"]]/Th; r["phi"] = pt["maxPhi"]/(fnVal[d["PhiBar"], y, dl]/2),
    "E4E5", Th = dagVal[If[tier === "S", d["ThetaS"], d["Theta"]], dl, y]; r["theta"] = Abs[pt["theta"]]/Th,
    "E5E6", Th = dagVal[If[tier === "S" && KeyExistsQ[d, "ThetaS"], d["ThetaS"], d["Theta"]], dl, y]; r["theta"] = Abs[pt["theta"]]/Th;
     Ph = dagVal[If[tier === "S" && KeyExistsQ[d, "PhiBarS"], d["PhiBarS"], d["PhiBar"]], dl, y]; r["phi"] = pt["maxPhi"]/Ph,
    "E6E7", Which[tier === "S", Th = fnVal[d["ThetaS"], y, dl]; Ph = fnVal[d["PhiBarS"], y, dl],
      tier === "Sref", Th = fnVal[v8dat["E6E7supp"]["refined"]["tierS"]["Theta"], y, dl]; Ph = fnVal[v8dat["E6E7supp"]["refined"]["tierS"]["PhiBar"], y, dl],
      True, Th = fnVal[d["Theta"], y, dl]; Ph = fnVal[d["PhiBar"], y, dl]];
     r["theta"] = Abs[pt["theta"]]/Th; r["phi"] = pt["phiA3"]["maxPhi"]/Ph,
    "p7", Th = fnVal[d["Theta"], y, dl]; r["theta"] = Abs[pt["theta"]]/Th; r["phi"] = pt["p7"]["maxPhi"]/fnVal[d["PhiBar"], y, dl];
     If[y >= 32, r["top"] = pt["p7"]["maxDev"]/fnVal[v8dat["p7top"]["PhiTop"], y, dl]]];
   r["Theta"] = Th; r];
(* the worst phase: a grid of nph phases, then a golden-section refinement of the worst one (ng steps) for the quantity key *)
worstPhase[k_, o_, tier_, key_, nph_, ng_, extra_ : <||>] := Module[{phs, vals, j0, a, b, c1, c2, f, gr = N[(Sqrt[5] - 1)/2, 50], best, xw = Automatic, pts, fv},
   phs = N[2 Pi Range[0, nph - 1]/nph, 50];
   f[phv_] := Module[{pt = chartPoint[k, o, phv, xw, extra], rr}, xw = pt["fb"]["x"]; rr = ratios[pt, tier]; {Lookup[rr, key, 0], pt, rr}];
   vals = f /@ phs;
   j0 = First[Ordering[vals[[All, 1]], -1]];
   best = vals[[j0]];
   If[ng > 0,
    a = phs[[j0]] - 2 Pi/nph; b = phs[[j0]] + 2 Pi/nph;
    c1 = b - gr (b - a); c2 = a + gr (b - a);
    fv[1] = f[c1]; fv[2] = f[c2];
    Do[If[fv[1][[1]] > fv[2][[1]], b = c2; c2 = c1; fv[2] = fv[1]; c1 = b - gr (b - a); fv[1] = f[c1],
       a = c1; c1 = c2; fv[1] = fv[2]; c2 = a + gr (b - a); fv[2] = f[c2]], {ng}];
    Do[If[fv[jj][[1]] > best[[1]], best = fv[jj]], {jj, 2}]];
   <|"max" -> best[[1]], "pt" -> best[[2]], "rr" -> best[[3]], "grid" -> vals[[All, 1]], "gridAll" -> vals[[All, 3]]|>];
