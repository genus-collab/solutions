(* trk-m2.wls : E8S0/trk, measurement 2.  (D) the degree-9 polynomial D(Lambda; X) = P(1, Lambda; u(X)) by the Taylor series of the local
   inverse X'(Lambda) of the family (the Weyl denominator route of track7's discSeries7): the exact shape at xi (cor:E8crit:
   c (Lambda-2)^5 (Lambda+2)^4, |c| = A_9(1) = 337500 by eq:E8A9), degree 9 and the product relation at X(1/2), X(1), the precision loss of
   the roots, the costs at 60, 100, 200 digits; (W) the wall Newton at a generic wall point: iterations, cost per iteration, precision.
   One PASS/FAIL line per check, controls that must fail, SUMMARY, exit 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
here = DirectoryName[First[$ScriptCommandLine]];
Get[here <> "trk-lib.wl"];
Print["trk-m2.wls   ", DateString[]];
tailRel[cs_, rr_] := Max[Table[Abs[cs[[k + 1]]] rr^k, {k, 10, Length[cs] - 1}]]/Max[Table[Abs[cs[[k + 1]]] rr^k, {k, 0, 9}]];

(* ============================== D0 ============================== *)
section["D0  the series formulas uSer8 against E8TrFundFormulas (exact, at random rationals)"];
SeedRandom[7];
Module[{a = Table[RandomInteger[{-20, 20}]/RandomInteger[{1, 9}], {5}], b = Table[RandomInteger[{-20, 20}]/RandomInteger[{1, 9}], {2}], c = RandomInteger[{-20, 20}]/RandomInteger[{1, 9}], f, A0, ref, mine},
  f[7, n_] := a[[n]]; f[1, n_] := b[[n]]; f[8, 1] := c;
  ref = E8TrFundFormulas[f];
  A0 = Join[Table[{a[[k]] - 8}, {k, 5}], {{b[[1]] - 35}, {b[[2]] - 35}, {c - 370}}];
  mine = uSer8[A0, 0][[All, 1]];
  chk["uSer8 at order 0 reproduces E8TrFundFormulas exactly at random rational power sums (the written-out E8Char.nb formulas)", Together[mine - ref] === ConstantArray[0, 8]];
  ctrl["with the zero-weight constant of the 248 taken as 7 the formulas differ", Together[uSer8[Join[Table[{a[[k]] - 7}, {k, 5}], A0[[6 ;; 8]]], 0][[All, 1]] - ref] =!= ConstantArray[0, 8]]];

(* ============================== D1 ============================== *)
section["D1  at xi: consistency of the recursion, D(Lambda; xi) = c (Lambda-2)^5 (Lambda+2)^4, c against eq:E8A9"];
Module[{p = 60, z0, r, rm, ds, dsm, c9, tgt, tgtW, dev, W0, tim},
  z0 = zPath[0, p];
  tim = First[AbsoluteTiming[r = discSeries8[z0, p, 11, 1]]]; rm = discSeries8[z0, p, 11, -1];
  ds = r[[1]]; dsm = rm[[1]]; W0 = weylDen[z0, p];
  Print["  one discSeries8 (order 11) at xi, 60 digits: ", Round[tim, 0.01], " s"];
  Print["  series coefficients 0..11 at xi: ", sf /@ Chop[ds, 10^-40]];
  dev = Max[Abs[Flatten[r[[3]] - Table[Join[{cfpt8[[i]]}, {If[i == 3, -1, 0]}, ConstantArray[0, 10]], {i, 8}]]]];
  chk["the Taylor recursion is consistent at xi: u(X'(Lambda)) = u(xi) - Lambda e_3 through order 11 (to 1e-45), the characters of the series point recomputed from the final exponentials", dev < 10^-45];
  chk["D(0; xi) = prod over the 240 roots of (1 - e^{<beta, xi>}) = 2^10 3^3 5^5 = 172800000 (to 1e-40)", Abs[ds[[1]] - 172800000] < 10^-40 && Abs[W0 - 172800000] < 10^-40];
  c9 = ds[[10]];
  Print["  leading coefficient c = ", sf[c9], ";  A_9(1) of eq:E8A9 = 2^2 3^3 5^5 = 337500"];
  chk["the leading coefficient of D at xi has |c| = 337500 = A_9(1) (eq:E8A9 at mu = 1), to 1e-40; its sign is reported above", Abs[Abs[c9] - 337500] < 10^-40];
  tgt = CoefficientList[c9 (L - 2)^5 (L + 2)^4, L]; tgtW = CoefficientList[-c9 (L + 2)^5 (L - 2)^4, L];   (* the other sign: D(-Lambda), odd degree *)
  chk["D(Lambda; xi) = c (Lambda - 2)^5 (Lambda + 2)^4 (cor:E8crit: five branches at +2, four at -2): orders 0..9 match and orders 10, 11 vanish (1e-45 relative to c)",
   Max[Abs[ds[[1 ;; 10]] - tgt]] < 10^-45 Abs[c9] && Max[Abs[ds[[11 ;; 12]]]] < 10^-45 Abs[c9]];
  ctrl["the exchanged multiplicities (Lambda - 2)^4 (Lambda + 2)^5 do not match", Max[Abs[ds[[1 ;; 10]] - tgtW]] > 1];
  ctrl["with u_3(X') = u_3(X) + Lambda (the other sign) the series is D(-Lambda) = -c (Lambda + 2)^5 (Lambda - 2)^4 instead", Max[Abs[dsm[[1 ;; 10]] - tgt]] > 1 && Max[Abs[dsm[[1 ;; 10]] - tgtW]] < 10^-45 Abs[c9]];
  c9xi = c9];

(* ============================== D2 ============================== *)
section["D2  at X(1/2) and X(1): degree 9, leading coefficient, product relation; the non-invariant control"];
Do[Module[{tt = tp[[1]], pp = tp[[2]], z, ds, dc, rts, rr, tim, W},
   z = zPath[tt, pp];
   tim = First[AbsoluteTiming[ds = discSeries8[z, pp, 11, 1][[1]]]]; dc = discSeries8[z, pp, 11, 1, "pos"][[1]];
   rts = polyRootsCs[ds[[1 ;; 10]], pp]; rr = Min[Abs[rts]]; W = weylDen[z, pp];
   Print["  t = ", tt, " (", pp, " digits, one order-11 series ", Round[tim, 0.01], " s): roots log10|u| = ", Round[N[Log[10, Abs[rts]]], 0.01], ", args ", Round[N[Arg[rts]], 0.001]];
   Print["    relative tail (orders 10, 11) at r = min|u|: ", sf[tailRel[ds, rr]], ", at r = max|u|: ", sf[tailRel[ds, Max[Abs[rts]]]], ";  c_9/c - 1 = ", sf[ds[[10]]/c9xi - 1], ";  -(prod u) c / D(0) - 1 = ", sf[-(Times @@ rts) c9xi/W - 1]];
   Print["    non-invariant control (positive roots only): relative tail at r = min|u| ", sf[tailRel[dc, rr]]];
   chk["t = " <> ToString[tt] <> ": D along the family is a polynomial of degree 9 in Lambda (orders 10, 11 below 1e-50 of the scale at |Lambda| = min and max |u_a|), leading coefficient c (1e-50), prod u_a = -D(0; X)/c (odd degree; 1e-50)",
    tailRel[ds, rr] < 10^-50 && tailRel[ds, Max[Abs[rts]]] < 10^-50 && Abs[ds[[10]]/c9xi - 1] < 10^-50 && Abs[-(Times @@ rts) c9xi/W - 1] < 10^-50];
   ctrl["t = " <> ToString[tt] <> ": the product relation with the even-degree sign prod u_a = +D(0)/c fails", Abs[(Times @@ rts) c9xi/W - 1] > 1];
   ctrl["t = " <> ToString[tt] <> ": the non-W-invariant product over the positive roots is not a polynomial of degree 9 (tail > 1e-3)", tailRel[dc, rr] > 10^-3]], {tp, {{1/2, 100}, {1, 120}}}];

(* ============================== D3 ============================== *)
section["D3  precision loss of the polynomial roots: p vs p + 60"];
polyPrec = {};
Do[Module[{p = 100 + 30 tt, ra, rb, dev, tim},
   tim = First[AbsoluteTiming[ra = discRoots[zPath[tt, p], p][[1]]]]; rb = discRoots[zPath[tt, p + 60], p + 60][[1]];
   dev = Max[Table[Min[Abs[r/rb - 1]], {r, ra}]];
   Print["  discriminant polynomial at t = ", tt, ": roots at ", p, " vs ", p + 60, " digits agree to ", sf[dev], " (digits lost ", Round[N[p + Log[10, dev]]], ");  one order-9 series + roots at ", p, " digits: ", Round[tim, 0.01], " s", tm[]];
   AppendTo[polyPrec, {tt, p, dev, tim}]], {tt, {1, 2, 4}}];
chk["the polynomial roots at t = 1, 2, 4 are stable to 1e-30 under p -> p + 60 at p = 100 + 30 t", AllTrue[polyPrec, #[[3]] < 10^-30 &]];

(* ============================== D4 ============================== *)
section["D4  costs of discSeries8 (order 9) at X(1), 60, 100, 200 digits"];
dcosts = Table[Module[{z = zPath[1, p], tim}, tim = First[AbsoluteTiming[discSeries8[z, p, 9]]]; Print["MEASURE  discSeries8 order 9 at ", p, " digits: ", Round[tim, 0.01], " s"]; {p, tim}], {p, {60, 100, 200}}];
Module[{cs = discSeries8[zPath[1, 100], 100, 9][[1]], tim}, tim = First[AbsoluteTiming[polyRootsCs[cs, 100]]]; Print["MEASURE  NSolve + polish of the degree-9 polynomial at 100 digits: ", Round[tim, 0.01], " s"]];

(* ============================== W1 ============================== *)
section["W1  the wall Newton at a generic wall point (X(1) with x_1 -> 0: the wall of alpha_1, m = 0)"];
xstar = ReplacePart[xiX8 + dd8, 1 -> 0]; zstarX = Cinv8 . xstar; beta1 = Cart8[[1]]; beta2 = Cart8[[2]];
chk["the chosen point lies on the wall of alpha_1 exactly: <alpha_1, X*> = 0 and the other x_k generic", Simplify[beta1 . zstarX] === 0 && Simplify[beta2 . zstarX] =!= 0];
cdStar = cancelDigits[SetPrecision[N[zstarX, 50], 40]];
Print["  TrFund cancellation digits at X*: ", Round[Max[cdStar], 0.1]];
SeedRandom[11];
pert = RandomComplex[{-1 - I, 1 + I}, 8, WorkingPrecision -> 50];
wres = Table[Module[{zs = SetPrecision[N[zstarX, p + 10], p], ub, z0, wn, tim, dev},
    ub = uTF[zs, p]; z0 = zs + 10^-6 SetPrecision[pert, p];
    tim = First[AbsoluteTiming[wn = wallNewton8[ub, beta1, 0, z0, p]]];
    dev = Max[Abs[wn[[1]] - zs]];
    Print["  TrFund, p = ", p, ": status ", wn[[5]], ", ", wn[[3]], " iterations, |z - z*| = ", If[dev == 0, "0 (all " <> ToString[p] <> " digits of z* recovered)", sf[dev]], ", |Lambda|/|u_3| = ", sf[Abs[wn[[2]]]/Abs[ub[[3]]]], ";  ", Round[tim, 0.01], " s = ", Round[tim/Max[wn[[3]], 1], 0.001], " s per iteration (one {u, J} each, plus the final u)"];
    {p, wn[[5]], wn[[3]], dev, tim}], {p, {60, 100, 200}}];
chk["the wall Newton (TrFund evaluator) returns to the exact wall point from a 1e-6 perturbation at 60, 100, 200 digits, to |z - z*| < 10^-(p - cancellation - 10)",
  AllTrue[wres, MemberQ[{"ok", "ok-noise"}, #[[2]]] && #[[4]] < 10^-(#[[1]] - Max[cdStar] - 10) &]];
wresC = Table[Module[{zs = SetPrecision[N[zstarX, p + 10], p], ub, z0, wn, tim, dev},
    ub = uCF[zs, p]; z0 = zs + 10^-6 SetPrecision[pert, p];
    tim = First[AbsoluteTiming[wn = wallNewton8[ub, beta1, 0, z0, p, 14, 10^4, evalCF]]];
    dev = Max[Abs[wn[[1]] - zs]];
    Print["  cancellation-free, p = ", p, ": status ", wn[[5]], ", ", wn[[3]], " iterations, |z - z*| = ", If[dev == 0, "0 (all " <> ToString[p] <> " digits of z* recovered)", sf[dev]], ";  ", Round[tim, 0.01], " s = ", Round[tim/Max[wn[[3]], 1], 0.001], " s per iteration"];
    {p, wn[[5]], wn[[3]], dev, tim}], {p, {60, 100}}];
chk["the wall Newton with the cancellation-free evaluator returns to the wall point to |z - z*| < 10^-(p - 12) at 60 and 100 digits", AllTrue[wresC, MemberQ[{"ok", "ok-noise"}, #[[2]]] && #[[4]] < 10^-(#[[1]] - 12) &]];
Module[{p = 60, zs, ub, z0, wn},
  zs = SetPrecision[N[zstarX, 70], 60]; ub = uTF[zs, 60]; z0 = zs + 10^-6 SetPrecision[pert, 60];
  wn = wallNewton8[ub, beta2, 0, z0, 60];
  Print["  control (wrong wall alpha_2, m = 0): status ", wn[[5]], ", ", wn[[3]], " iterations, |z - z*| = ", sf[Max[Abs[wn[[1]] - zs]]]];
  ctrl["with the wrong wall root alpha_2 the Newton does not return to X* (|z - z*| > 1e-3 or no convergence)", ! MemberQ[{"ok", "ok-noise"}, wn[[5]]] || Max[Abs[wn[[1]] - zs]] > 10^-3]];
Put[{"polyPrec" -> polyPrec, "dcosts" -> dcosts, "wres" -> wres, "wresC" -> wresC, "c9" -> c9xi, "cancelStar" -> cdStar,
   "note" -> "trk-m2: polyPrec = {t, p, root deviation p vs p+60, seconds}; dcosts = {p, seconds of discSeries8 order 9}; wres/wresC = {p, status, iterations, |z - z*|, seconds} of the wall Newton (TrFund / cancellation-free)"}, here <> "trk-m2.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
