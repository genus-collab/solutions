(* comb-lib.wl -- agent "comb" (item 4: the large-t stability of the E6 canonical strings and of the ray-to-thimble events).
   Shared definitions: the exact large-t obstacle model, the seven canonical strings, certified rational interval arithmetic,
   exact sign decisions for pi x (rational combinations of log 2, log 3, log 5).

   CONVENTIONS (those of trop/conventions.md, e6classes-fix3.wl and the tracker's e6-def.wl / vt-events.wl):
   - obstacle j:n = ell_j(t) + 2 pi i n, j = 1..7 = labels 2, 2'', 2', 1, 1', 1'', 3 (critical values u_j = Lambda at the walls);
   - ell_j(t) = L_j t + a_j + i b_j + phi_j(t),  phi_j -> 0 exponentially:
       L = (42, 39, 40, 38, 46, 41, 38), a = (log 1/4, log 1/4, log 1/4, 0, log 4/27, log 4/27, 0),
       b/pi = (19/6, 7/6, 7/6, -11/3, 2, 2, 7/3)   (= Im log kappa_p + arg lambda*_p + 2 pi N_j, N = (3,2,2,0,3,3,3));
   - first corrections (trop D5): phi_2 = -2 Q6 (p6), phi_2'' = -Q1/2 - 2 Q2 (E1^E2), phi_2' = -2 Q4 - Q5/2 (E4^E5),
     phi_1 = 2 Log(1 + r) (C+), phi_1' = -3 Q5/2 (p5), phi_1'' = -3 Q1/2 (p1), phi_3 = 2 Log(1 - r) (C-),
     Q_k = e^{-t dd_k} e^{i pi m_k/12}, m = (1,2,3,2,1,2), dd = (1,1,1,2,3,4), r = e^{-t/2} e^{i pi/8};
   - a string: start vertex jo:nStart (not an obstacle of its own string), bends {{j, n}, side} (side +1 = obstacle to the LEFT
     of the directed string), far end ef = log 50 + max_j Re ell_j + i pi k0 (= log 50 + Re ell_5 + i pi k0 for t large).
   - leading data of a point: {L, avec, yq} = L t + (avec . {log 2, log 3, log 5}) + i pi yq, avec and yq rational. *)

combDir = Global`pkgSP <> "/route2/lr4/comb";
scrDir = Global`pkgSP;

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failList = {};
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failList, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failList, "CONTROL " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0comb = AbsoluteTime[];
tmC[] := "   [" <> ToString[Round[AbsoluteTime[] - T0comb, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmC[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0comb, 0.1], " s"];
   If[failList =!= {}, Print["  failed: ", failList]];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
e3[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, If[x < 0, "-", ""] <> ToString[NumberForm[v/10.^ex, {4, 2}]] <> "e" <> ToString[ex]]]];

(* ---------------- the exact model ---------------- *)
labs = {"2", "2''", "2'", "1", "1'", "1''", "3"};
corner = {"p6", "E1^E2", "E4^E5", "C+", "p5", "p1", "C-"};
Lv = {42, 39, 40, 38, 46, 41, 38};
avecOf = {{-2, 0, 0}, {-2, 0, 0}, {-2, 0, 0}, {0, 0, 0}, {2, -3, 0}, {2, -3, 0}, {0, 0, 0}};   (* log(1/4), log(4/27), 0 *)
bq = {19/6, 7/6, 7/6, -11/3, 2, 2, 7/3};                                                     (* b_j / pi *)
Nlift = {3, 2, 2, 0, 3, 3, 3};
limArgQ = {-5/6, -5/6, -5/6, 1/3, 0, 0, 1/3};                                                (* limiting arg u_j / pi *)
log50vec = {1, 0, 2};
mMarks = {1, 2, 3, 2, 1, 2}; ddv = {1, 1, 1, 2, 3, 4};
logVal[v_] := v . {Log[2], Log[3], Log[5]};
(* exact symbolic Q_k(t), r(t) and the first corrections phi_j^(1)(t) *)
Qf[k_, t_] := Exp[-ddv[[k]] t] Exp[I Pi mMarks[[k]]/12];
rf[t_] := Exp[-t/2] Exp[I Pi/8];
phi1[j_, t_] := Switch[j, 1, -2 Qf[6, t], 2, -Qf[1, t]/2 - 2 Qf[2, t], 3, -2 Qf[4, t] - Qf[5, t]/2, 4, 2 Log[1 + rf[t]], 5, -3 Qf[5, t]/2, 6, -3 Qf[1, t]/2, 7, 2 Log[1 - rf[t]]];

(* ---------------- the seven canonical strings (e6-def.wl VTDefStrings = e6classes-fix3.wl canon) ---------------- *)
strings = {
   <|"label" -> "2", "jo" -> 1, "nStart" -> 0, "k0" -> 1, "canon" -> {{{4, 3}, 1}, {{5, 0}, -1}, {{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}, {{5, -1}, 1}}|>,
   <|"label" -> "2''", "jo" -> 2, "nStart" -> 1, "k0" -> 1, "canon" -> {{{1, 0}, -1}, {{4, 3}, 1}, {{5, 0}, -1}, {{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}, {{5, -1}, 1}}|>,
   <|"label" -> "2'", "jo" -> 3, "nStart" -> 1, "k0" -> 1, "canon" -> {{{1, 0}, -1}, {{4, 3}, 1}, {{5, 0}, -1}, {{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}, {{5, -1}, 1}}|>,
   <|"label" -> "1", "jo" -> 4, "nStart" -> 0, "k0" -> 0, "canon" -> {{{5, -2}, 1}}|>,
   <|"label" -> "1'", "jo" -> 5, "nStart" -> 0, "k0" -> 0, "canon" -> {{{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}}|>,
   <|"label" -> "1''", "jo" -> 6, "nStart" -> 0, "k0" -> 0, "canon" -> {{{1, -1}, -1}, {{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}}|>,
   <|"label" -> "3", "jo" -> 7, "nStart" -> 0, "k0" -> 0, "canon" -> {{{1, -1}, -1}, {{4, 2}, 1}, {{5, -1}, -1}, {{4, 1}, 1}}|>};
idS[{j_, n_}] := ToString[j] <> ":" <> ToString[n]; idS["far"] = "far";
(* the vertex ids and leading data of a string; the far end has id "far" *)
vertIds[s_] := Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]], {"far"}];
ptLead[{j_Integer, n_Integer}, k0_] := <|"L" -> Lv[[j]], "a" -> avecOf[[j]], "y" -> bq[[j]] + 2 n, "j" -> j, "n" -> n|>;
ptLead["far", k0_] := <|"L" -> 46, "a" -> avecOf[[5]] + log50vec, "y" -> k0, "j" -> "far", "n" -> None|>;
vertLead[s_] := ptLead[#, s["k0"]] & /@ vertIds[s];

(* ---------------- exact sign of  x = avec . (log 2, log 3, log 5)  (avec rational) ---------------- *)
logSign[v_] := Module[{d = LCM @@ Denominator[v], w},
   w = d v;   (* integers *)
   Sign[Times @@ MapThread[Power, {{2, 3, 5}, w}] - 1]];
(* sign of  cp pi + pi (avec . logs)  when cp = 0 or avec = 0 (the only forms that occur); returns {sign, "exact"} *)
signPiForm[cp_, v_] := Which[v === {0, 0, 0}, Sign[cp], cp == 0, logSign[v], True, $Failed];

(* ---------------- certified real intervals (exact rational endpoints, outward dyadic rounding) ---------------- *)
$ivBits = 220;
rOut[{a_, b_}] := {Floor[a 2^$ivBits]/2^$ivBits, Ceiling[b 2^$ivBits]/2^$ivBits};
iv[x_?(Element[#, Rationals] &)] := {x, x};
ivAdd[{a_, b_}, {c_, d_}] := rOut[{a + c, b + d}];
ivNeg[{a_, b_}] := {-b, -a};
ivSub[x_, y_] := ivAdd[x, ivNeg[y]];
ivMul[{a_, b_}, {c_, d_}] := Module[{p = {a c, a d, b c, b d}}, rOut[{Min[p], Max[p]}]];
ivScale[{a_, b_}, q_] := rOut[If[q >= 0, {q a, q b}, {q b, q a}]];
ivInv[{a_, b_}] := If[a > 0 || b < 0, rOut[{1/b, 1/a}], $Failed];
ivDiv[x_, y_] := ivMul[x, ivInv[y]];
ivAbsUp[{a_, b_}] := Max[Abs[a], Abs[b]];
ivPos[{a_, b_}] := a > 0; ivNegQ[{a_, b_}] := b < 0;
ivSignOf[{a_, b_}] := Which[a > 0, 1, b < 0, -1, True, 0];
ivHull[x_, y_] := {Min[x[[1]], y[[1]]], Max[x[[2]], y[[2]]]};
(* atan(x), atanh(x) for rational 0 < x < 1 *)
ivAtan[x_] := Module[{n = Ceiling[$ivBits/(2 Log2[1/x])] + 4, s0, s1},
   s0 = Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, 2 n}];          (* even number of sign changes: upper *)
   s1 = s0 - x^(4 n + 3)/(4 n + 3);                                 (* one more (negative) term: lower *)
   rOut[{s1, s0}]];
ivAtanh[x_] := Module[{n = Ceiling[$ivBits/(2 Log2[1/x])] + 4, s},
   s = Sum[x^(2 k + 1)/(2 k + 1), {k, 0, n}];
   rOut[{s, s + x^(2 n + 3)/((2 n + 3) (1 - x^2))}]];
ivPiC := ivPiC = ivSub[ivScale[ivAtan[1/5], 16], ivScale[ivAtan[1/239], 4]];
ivLog2C := ivLog2C = ivScale[ivAtanh[1/3], 2];
ivLog3C := ivLog3C = ivAdd[ivLog2C, ivScale[ivAtanh[1/5], 2]];
ivLog5C := ivLog5C = ivAdd[ivScale[ivLog2C, 2], ivScale[ivAtanh[1/9], 2]];
ivLogVec[v_] := ivAdd[ivAdd[ivScale[ivLog2C, v[[1]]], ivScale[ivLog3C, v[[2]]]], ivScale[ivLog5C, v[[3]]]];
(* sqrt of a rational q >= 0 *)
ivSqrtQ[q_] := Module[{N0 = Floor[q 4^$ivBits], s},
   s = Floor[Sqrt[N[N0, 3 $ivBits/2]]]; While[s^2 > N0, s--]; While[(s + 1)^2 <= N0, s++];
   {s/2^$ivBits, (s + 1)/2^$ivBits}];
ivSqrt[{a_, b_}] := {ivSqrtQ[Max[a, 0]][[1]], ivSqrtQ[b][[2]]};
(* sin, cos on an interval inside [0, 3/2] (monotone there): alternating Taylor series brackets *)
sinLo[x_] := Module[{n = 40}, Sum[(-1)^k x^(2 k + 1)/(2 k + 1)!, {k, 0, 2 n + 1}]];      (* ends with a negative term: lower *)
sinHi[x_] := Module[{n = 40}, Sum[(-1)^k x^(2 k + 1)/(2 k + 1)!, {k, 0, 2 n}]];
cosLo[x_] := Module[{n = 40}, Sum[(-1)^k x^(2 k)/(2 k)!, {k, 0, 2 n + 1}]];
cosHi[x_] := Module[{n = 40}, Sum[(-1)^k x^(2 k)/(2 k)!, {k, 0, 2 n}]];
ivSin[{a_, b_}] := If[0 <= a && b <= 3/2, rOut[{sinLo[a], sinHi[b]}], $Failed];
ivCos[{a_, b_}] := If[0 <= a && b <= 3/2, rOut[{cosLo[b], cosHi[a]}], $Failed];
ivSinPiQ[q_] := ivSin[ivScale[ivPiC, q]];   (* sin(q pi), 0 <= q pi <= 3/2 *)
ivCosPiQ[q_] := ivCos[ivScale[ivPiC, q]];
(* upper bound of e^{-t} for rational t >= 0 *)
expNegUp[t_] := 1/Sum[t^k/k!, {k, 0, 60}];
(* evaluator: exact real expression (rationals, Pi, Log[positive rational with factors 2,3,5], Sqrt[rational], Sin/Cos[q Pi]) -> interval *)
ivEval[x_?(Element[#, Rationals] &)] := {x, x};
ivEval[Pi] := ivPiC;
ivEval[Log[x_?(Element[#, Rationals] &)]] := Module[{f = FactorInteger[Numerator[x]], g = FactorInteger[Denominator[x]], v = {0, 0, 0}},
   Do[If[MemberQ[{2, 3, 5}, p[[1]]], v[[Position[{2, 3, 5}, p[[1]]][[1, 1]]]] += p[[2]], If[p[[1]] > 1, Return[$Failed, Module]]], {p, f}];
   Do[If[MemberQ[{2, 3, 5}, p[[1]]], v[[Position[{2, 3, 5}, p[[1]]][[1, 1]]]] -= p[[2]], If[p[[1]] > 1, Return[$Failed, Module]]], {p, g}];
   ivLogVec[v]];
ivEval[Sqrt[x_?(Element[#, Rationals] &)]] := ivSqrtQ[x];
ivEval[Sin[q_ Pi]] := ivSinPiQ[q]; ivEval[Cos[q_ Pi]] := ivCosPiQ[q];
ivEval[Sin[Pi]] := {0, 0}; ivEval[Cos[Pi]] := {-1, -1};
ivEval[Plus[a_, b__]] := ivAdd[ivEval[a], ivEval[Plus[b]]];
ivEval[Times[a_, b__]] := ivMul[ivEval[a], ivEval[Times[b]]];
ivEval[Power[a_, n_Integer?Positive]] := Nest[ivMul[#, ivEval[a]] &, ivEval[a], n - 1];
ivEval[Power[a_, -1]] := ivInv[ivEval[a]];
ivEval[Power[a_, n_Integer?Negative]] := ivInv[ivEval[Power[a, -n]]];
ivEval[Power[a_, 1/2]] := ivSqrt[ivEval[a]];

(* ---------------- leading-order margin forms (exact) ---------------- *)
(* for an edge A -> B and an obstacle O (leading data): with X = L t + a, Y = pi y:
   c(t)  = Im[(O - A) conj(B - A)] = C1 t + C0,  C1 = pi (dyOA dLBA - dLOA dyBA),  C0 = pi (dyOA daBA - daOA dyBA)
   v(t)  = Y_O - y*(t) = Vinf + W/(dLBA t + daBA)   (vertical offset of O from the line AB at Re = X_O; defined if dLBA != 0)
           Vinf = pi (dyOA - dyBA dLOA/dLBA),  W = -pi dyBA (daOA dLBA - dLOA daBA)/dLBA  *)
diffLead[P_, Q_] := <|"dL" -> P["L"] - Q["L"], "da" -> P["a"] - Q["a"], "dy" -> P["y"] - Q["y"]|>;
cForm[A_, B_, O_] := Module[{oa = diffLead[O, A], ba = diffLead[B, A]},
   <|"C1" -> oa["dy"] ba["dL"] - oa["dL"] ba["dy"], "C0vec" -> oa["dy"] ba["da"] - oa["da"] ba["dy"]|>];   (* c = pi (C1 t + C0vec . logs) *)
vForm[A_, B_, O_] := Module[{oa = diffLead[O, A], ba = diffLead[B, A]},
   If[ba["dL"] == 0, $Failed,
    <|"Vinf" -> oa["dy"] - ba["dy"] oa["dL"]/ba["dL"], "Wvec" -> -ba["dy"] (oa["da"] ba["dL"] - oa["dL"] ba["da"])/ba["dL"],
      "lamInf" -> oa["dL"]/ba["dL"]|>]];   (* v = pi (Vinf + (Wvec . logs)/(dLBA t + daBA . logs)) *)
(* turn at a bend V (prev P, next N): T = Im[(N - V) conj(V - P)] = pi (T1 t + T0vec . logs) *)
tForm[P_, V_, Nx_] := Module[{e1 = diffLead[V, P], e2 = diffLead[Nx, V]},
   <|"T1" -> e2["dy"] e1["dL"] - e2["dL"] e1["dy"], "T0vec" -> e2["dy"] e1["da"] - e2["da"] e1["dy"]|>];
