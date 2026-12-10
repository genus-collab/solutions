(* w8r-lib.wl -- agent w5-rest (E8 large radius, workflow 5 = lr8d5, stage D part 2, task D4), 18 Oct 2026.
   Shared definitions: the check framework, the pinned inputs (read only; full sha256 from BRIEF-LR8D5 section 1.6), exact rational helpers
   (enclosures of e^x, roots, sin/cos with outward rounding).  Adapted from the E7 role's w5r-lib.wl (P/work/route2e7/lr7d5/w5-rest).
   Every script that loads this file sets myDir from First[$ScriptCommandLine] BEFORE loading it.  Inputs are read by absolute path, never written.
   NOTE: never put a star right before a closing parenthesis inside a comment. *)
$HistoryLength = 0;
projDir = Global`pkgVProj;
lr8Dir = projDir <> "/work/route2e8/lr8";
lr8d4Dir = projDir <> "/work/route2e8/lr8d4";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  PASS lines: ", nPass, " (= ", nPass - nCtrlSeen, " checks + ", nCtrlSeen, " detected controls), FAIL lines: ", nFail, ";  controls: ", nCtrlSeen, " of ", nCtrl,
    " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
sci[x_] := Which[x === Infinity, "oo", x == 0, "0", True,
   Module[{e = Floor[Log10[Abs[N[x, 30]]]]}, ToString[NumberForm[N[x/10^e, 20], {5, 4}]] <> "e" <> ToString[e]]];
fmtQ[x_] := Which[x === Infinity, "oo", x === -Infinity, "-oo", True, ToString[x, InputForm] <> " (" <> ToString[N[x, 9]] <> ")"];
zeroQ[e_] := Together[e] === 0;

(* ---------------- pinned inputs (BRIEF-LR8D5 1.6; full sha256) ---------------- *)
pins = <|
   "d12" -> {lr8d4Dir <> "/d12/data/d12.m", "0c72a3bdd17c198e8f2b45af1eeee22a2efa195a6ee81da479e79b73e9f8d305"},
   "C" -> {lr8d4Dir <> "/d3-node/data/local-C.m", "e16101a3ac9203dc36d2c323f150d335013f529ac99c4ea9afbf937d2d64905a"},
   "base" -> {lr8d4Dir <> "/d3-node/data/local-base.m", "6d54d185f96071458a0524b869cadf168a1a16faa46a8c5377d10ab2997801f8"},
   "E2E1" -> {lr8d4Dir <> "/d3-cub/data/local-E2E1.m", "2b81f274fd2076d9ca2170c722983492612e745b5e09b6b6ebb9fea8540bbc1e"},
   "p1" -> {lr8d4Dir <> "/d3-cub/data/local-p1.m", "0c43776211f0b2d607cc9ed8158b536ea5d3bb28a4448379b519a659d3aaa407"},
   "p8" -> {lr8d4Dir <> "/d3-cub/data/local-p8.m", "cb5ea6e5dd2f2f61fe73ccaaa174ebdf3fb63be71b4c14cb83f5344e99a41e8b"},
   "E4E5" -> {lr8d4Dir <> "/d3-quint/data/local-E4E5.m", "e4ec048c0918247f02e1c4f4aee9535d325c87010067b5795c6debb23479e50a"},
   "E5E6" -> {lr8d4Dir <> "/d3-quint/data/local-E5E6.m", "cdaa80f713c9e2c0597a4cbcd7cf2dc60beec0ec9aa76455e1199cef93e6ce10"},
   "E6E7" -> {lr8d4Dir <> "/d3-a3/data/local-E6E7.m", "a8d4ab713e828c76275689ecf5121350269ba4cd397acae529ea2e7f248a356d"},
   "E6E7supp" -> {lr8d4Dir <> "/d3-a3/data/local-E6E7-supp.m", "eddddeb146bc1179abc08c4c1dac0f6e5041826ec7588373cb865f674c10d434"},
   "p7" -> {lr8d4Dir <> "/d3-a4/data/local-p7.m", "1fc590898df9a48e0de721a484696bdac0182fffc37ee4a6f794d365479d4d88"},
   "p7top" -> {lr8d4Dir <> "/d3-a4/data/local-p7-top.m", "acc8a8b39221740603ca5085b87d152bab1c3e6b6aa8d9a07e4305b7d0ad40b7"},
   "asm" -> {lr8d4Dir <> "/d3-asm/data/d8asm-a.m", "376c8f5d4a8d4fe79013efd02b4e96614e19978782d450ff526aa21d7f2a31fb"},
   "corners" -> {lr8Dir <> "/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   "ev1" -> {lr8Dir <> "/b1/data/b1-events.txt", "95b0237c5951dfcd0f30db6560363be3016257447037ec2adfe9ad40bfc36ee6"},
   "ev2" -> {lr8Dir <> "/b2/data/b2-events.txt", "89e30c984781f6413f63bb38a9d2a0a08aa81e6c6ab9e74d8d0d79559754036c"},
   "chart" -> {lr8Dir <> "/b1/data/b1-chart.m", "92589048f5b54a35f51cf0d47bb65434c1e4055723f3b9a12b687cf0a964091d"},
   "group" -> {projDir <> "/scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"}|>;
(* logs and frozen scripts of record that the tails lemma re-checks (sha256 as recorded by the agents) *)
pinsLog = <|
   "e67c.log" -> {lr8d4Dir <> "/d3-a3/logs/e67-c.log", "f3b19d52d062bec7387193487543f3dd7043ceeae6b1b04cc71883cb2d8647e4"},
   "e67c.wls" -> {lr8d4Dir <> "/d3-a3/scripts/e67-c.wls", "5bcf866ba8320004ba96251787ef6958c76c1f7c54c023c21cb8fa5f8475aa65"},
   "d3a4c.wls" -> {lr8d4Dir <> "/d3-a4/scripts/d3a4-c.wls", "8efd9ef5745916c56ae9d2e38dbd2ce78cf7f1a926868bd595e6f66f4217e9b8"},
   "d3a4e.wls" -> {lr8d4Dir <> "/d3-a4/scripts/d3a4-e.wls", "d9759b672c160599bc047c193e896b2e8b2ddf50bb9c79b8f9c4026e47db4e9a"},
   "d3a4c.log" -> {lr8d4Dir <> "/d3-a4/logs/d3a4-c.log", "2f0b693c394eab46e2f865b6c96b754992efafa6954f7fc6d259e17ee120244d"},
   "d3a4e.log" -> {lr8d4Dir <> "/d3-a4/logs/d3a4-e.log", "2025e640dc851fd6deb2753a75ef9e1cea0d1a7c1434205053f2cef2b6f8ec9b"},
   "d8nb.log" -> {lr8d4Dir <> "/d3-node/logs/d8n-b-t8.log", "ee00f2c5dcf4b4b292285adaf09d0acf8834e041e994aa20686ebf561a1cdf50"}|>;
pinOK[key_] := Module[{p = Lookup[pins, key, Lookup[pinsLog, key]], h}, h = sha[p[[1]]]; Print["  pin ", StringPadRight[key, 10], " ", h, If[h === p[[2]], "  ok", "  MISMATCH"], "   ", p[[1]]]; h === p[[2]]];
pinsOK[keys_List] := AllTrue[Map[pinOK, keys], TrueQ];
loadPin[key_] := Global`pkgGet[pins[key][[1]]];

(* ---------------- exact rational helpers ---------------- *)
expPartial[x_, k_] := 1 + Sum[x^j/j!, {j, 1, k}];
(* rational enclosure of e^x for rational x: for 0 <= u <= 1/2, P_K(u) <= e^u <= P_K(u) + 2 u^(K+1)/(K+1)!; squaring m times *)
expBounds[x_] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 40},
   While[ax/2^m > 1/2, m++];
   lo = expPartial[ax/2^m, kk]^(2^m); hi = (expPartial[ax/2^m, kk] + 2 (ax/2^m)^(kk + 1)/(kk + 1)!)^(2^m);
   If[x >= 0, {lo, hi}, {1/hi, 1/lo}]];
expUp[x_] := rndUp[expBounds[x][[2]], 20];
expLo[x_] := rndDn[expBounds[x][[1]], 20];
rndUp[x_, d_ : 12] := If[x == 0, 0, Module[{e = Floor[Log10[N[Abs[x], 50]]]}, Ceiling[x 10^(d - 1 - e)]/10^(d - 1 - e)]];
rndDn[x_, d_ : 12] := If[x == 0, 0, Module[{e = Floor[Log10[N[Abs[x], 50]]]}, Floor[x 10^(d - 1 - e)]/10^(d - 1 - e)]];
rootLo[x_, k_, d_ : 15] := Module[{q}, If[x == 0, Return[0]]; q = Floor[N[x^(1/k), d + 10] 10^d]/10^d; While[q^k > x, q -= 10^-d]; q];
rootHi[x_, k_, d_ : 15] := Module[{q}, If[x == 0, Return[0]]; q = Ceiling[N[x^(1/k), d + 10] 10^d]/10^d; While[q^k < x, q += 10^-d]; q];
sqrtLo[x_] := rootLo[x, 2]; sqrtHi[x_] := rootHi[x, 2];
ups[x_] := x/(1 - x);
(* certified rational bounds of pi, and of sin x, cos x for rational x in [0, 1] (alternating series with decreasing terms) *)
piLo = 3141592653589793/10^15; piHi = 3141592653589794/10^15;
sinS[x_, n_] := Sum[(-1)^k x^(2 k + 1)/(2 k + 1)!, {k, 0, n}];
cosS[x_, n_] := Sum[(-1)^k x^(2 k)/(2 k)!, {k, 0, n}];
sinLoX[x_] := sinS[x, 11]; sinHiX[x_] := sinS[x, 12];      (* odd partial sums below, even above: terms decrease for 0 <= x <= 1 *)
cosLoX[x_] := cosS[x, 11]; cosHiX[x_] := cosS[x, 12];
(* sin(pi/20), cos(pi/20): sin increasing and cos decreasing on [0, pi/2] *)
sin20Lo = sinLoX[piLo/20]; sin20Hi = sinHiX[piHi/20]; cos20Lo = cosLoX[piHi/20]; cos20Hi = cosHiX[piLo/20];

(* eB: certified rational upper bound of e^{-tD/2}, tD = 8: the value used by d3-node (18317/10^6); its square bounds delta = e^{-t} *)
tD = 8;
eB = 18317/10^6;
eBcertQ := expPartial[tD/2, 80] > 1/eB;           (* partial sum of e^{tD/2} > 1/eB, all terms positive *)
dB = eB^2;

(* ---------------- the monotone-in-ep test (as d3-node monoEpQ) ---------------- *)
laurentTerms[e_, x_] := Module[{y = Expand[e], ts},
   If[y === 0, Return[{}]];
   ts = If[Head[y] === Plus, List @@ y, {y}];
   Map[Module[{k = Exponent[#, x]}, {Simplify[#/x^k], k}] &, ts]];
monoEpQ[e_] := Module[{lt = laurentTerms[e, ep]}, AllTrue[lt, (Element[#[[1]], Rationals] && #[[1]] >= 0 && Element[#[[2]], Rationals] && #[[2]] >= 0) &]];
minEpExp[e_] := Module[{lt = laurentTerms[e, ep]}, If[lt === {}, Infinity, Min[lt[[All, 2]]]]];

(* ---------------- monomial rates of a stored majorant f(y, delta) (a sum of c delta^al y^be with c >= 0) ---------------- *)
(* returns {{c, al, be}, ...} or $Failed if the expression is not such a sum *)
monoList[f_Function] := Module[{e = PowerExpand[Expand[f[yy, dd]]], ts},
   ts = If[Head[e] === Plus, List @@ e, {e}];
   Module[{res = Map[Function[term, Module[{al = Exponent[term, dd], be = Exponent[term, yy], c},
          c = Simplify[term/(dd^al yy^be)]; {c, al, be}]], ts]},
    If[AllTrue[res, (NumericQ[#[[1]]] && Element[#[[1]], Rationals] && #[[1]] >= 0 && Element[#[[2]], Rationals] && Element[#[[3]], Rationals]) &], res, $Failed]]];
