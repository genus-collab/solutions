(* trk-m5.wls [NSTEPS] : E8S0/trk, measurement 5.  (a) NSTEPS (default 12) steps of the E8 track from the nine segment lifts of trk-m4-1.m and
   trk-m4-5.m (T = 1e-4) with the step rules of track7-run.wls: h0 = T/4, the quadratic predictor through the last three points, the wall Newton
   for all nine labels, acceptance only if all converge, the correction from the predictor is < 1/50, every |Delta arg u| <= 1/10, the u_a are
   pairwise distinct (relative 1e-12), the product relation prod u_a = -D(0; X)/c holds to 1e-30 (c = -337500, trk-m2) and the iterations are
   <= 12; the step grows by 3/2 after an easy step and shrinks by 7/10 after a hard one.  The cost per step; a checkpoint at the end (the
   nine tracked u_a against the roots of the degree-9 polynomial at 115 digits, a bijection to 1e-30).  (b) the costs at 600 and 1000 digits
   (E8CharsJac, cfEval, discSeries8 order 9) for the precision schedule at large t.  PASS/FAIL, SUMMARY. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
here = DirectoryName[First[$ScriptCommandLine]];
Get[here <> "trk-lib.wl"];
args = Rest[$ScriptCommandLine]; nSteps = If[Length[args] >= 1, ToExpression[args[[1]]], 12];
Print["trk-m5.wls   ", DateString[], "   steps ", nSteps];
c9 = "c9" /. Get[here <> "trk-m2.m"];
lifts = Join["lifts" /. Get[here <> "trk-m4-1.m"], "lifts" /. Get[here <> "trk-m4-5.m"]];
chk["nine segment lifts at T = 1e-4 are available (trk-m4-1.m, trk-m4-5.m), none failed, labels distinct", Length[lifts] == 9 && AllTrue[lifts, #[[3]] =!= $Failed &] && Length[Union[lifts[[All, 1]]]] == 9];
chk["the leading coefficient c = -337500 of trk-m2 is available (a 60-digit complex number: |c + 337500| < 1e-40)", NumericQ[c9] && Abs[c9 + 337500] < 10^-40];
names = lifts[[All, 1]]; betas = lifts[[All, 4]]; ms = lifts[[All, 5]];
st = <|"t" -> 1/10000, "h" -> 1/40000, "zs" -> lifts[[All, 3]], "us" -> lifts[[All, 6]], "args" -> Arg[lifts[[All, 6]]], "hist" -> {{1/10000, lifts[[All, 3]]}}, "nAcc" -> 0, "nRej" -> 0, "prodMax" -> 0|>;
Print["  start at t = ", N[st["t"]], " with branches ", names, ", wall roots (root coordinates) ", rootCoordsOf /@ betas, ", m ", ms];
precOf[t_] := 60 + Ceiling[18 t];                     (* the measured TrFund loss 17.5 digits per unit t (trk-m1 E5) plus the 60-digit base *)
roundSig[h_] := Module[{e = Floor[Log10[N[h]]]}, Max[Round[h, 10^(e - 2)], 10^(e - 2)]];
hmaxOf[t_] := Which[t < 1, 1/50, True, 1/20];
predict[hist_, tn_] := Module[{n = Length[hist]},
   Which[n == 1, hist[[1, 2]],
    n == 2, hist[[2, 2]] + (tn - hist[[2, 1]]) (hist[[2, 2]] - hist[[1, 2]])/(hist[[2, 1]] - hist[[1, 1]]),
    True, Module[{ts = hist[[-3 ;;, 1]], xs = hist[[-3 ;;, 2]]}, Sum[xs[[i]] Product[If[j == i, 1, (tn - ts[[j]])/(ts[[i]] - ts[[j]])], {j, 3}], {i, 3}]]]];

(* ============================== (a) ============================== *)
section["(a) " <> ToString[nSteps] <> " track steps from T = 1e-4"];
stepTimes = {}; stepIts = {}; aborted = False;
Do[Module[{t = st["t"], hTry, tn, p, zb, ub, preds, rs, okN, dev, us, dArg, sep, prodRel, disc, accept, why = "", tt0 = AbsoluteTime[], tim},
   hTry = Min[st["h"], hmaxOf[t], t/2];
   tn = t + hTry; p = precOf[tn];
   zb = zPath[tn, p]; ub = Block[{$MinPrecision = p, $MaxPrecision = p}, uTF[zb, p]];
   preds = predict[st["hist"], tn];
   rs = Table[wallNewton8TC[ub, betas[[a]], ms[[a]], preds[[a]], p, 14, 200 + 150 tn], {a, 9}];
   okN = AllTrue[rs, MemberQ[{"ok", "ok-noise"}, #[[5]]] &];
   If[okN,
    dev = Max[Table[Max[Abs[rs[[a, 1]] - preds[[a]]]], {a, 9}]];
    us = rs[[All, 2]]; dArg = Abs[Arg[us/st["us"]]];
    sep = Min[Flatten[Table[If[a < b, Abs[us[[a]] - us[[b]]]/Max[Abs[us[[a]]], Abs[us[[b]]]], Infinity], {a, 9}, {b, 9}]]];
    disc = weylDen[zb, p]; prodRel = Abs[-(Times @@ us) c9/disc - 1];
    accept = dev < 1/50 && Max[dArg] <= 1/10 && sep > 10^-12 && prodRel < 10^-30 && Max[rs[[All, 3]]] <= 12;
    If[! accept, why = "dev " <> sf[dev] <> ", dArg " <> sf[Max[dArg]] <> ", sep " <> sf[sep] <> ", prod " <> sf[prodRel] <> ", its " <> ToString[Max[rs[[All, 3]]]]],
    accept = False; why = "Newton: " <> ToString[rs[[All, 5]]]];
   tim = AbsoluteTime[] - tt0;
   If[accept,
    st["t"] = tn; st["zs"] = rs[[All, 1]]; st["args"] = st["args"] + Arg[us/st["us"]]; st["us"] = us;
    st["hist"] = Append[If[Length[st["hist"]] >= 3, Rest[st["hist"]], st["hist"]], {tn, rs[[All, 1]]}];
    st["nAcc"] = st["nAcc"] + 1; st["prodMax"] = Max[st["prodMax"], prodRel];
    st["h"] = roundSig[Which[Max[rs[[All, 3]]] <= 6 && dev < 1/400 && Max[dArg] < 1/25, 3 hTry/2, dev > 1/100 || Max[dArg] > 7/100, 7 hTry/10, True, hTry]];
    AppendTo[stepTimes, tim]; AppendTo[stepIts, Max[rs[[All, 3]]]];
    Print["  step ", st["nAcc"], ": t = ", N[tn, 6], ", h = ", N[hTry, 3], ", p = ", p, ", its ", rs[[All, 3]], ", dev ", sf[dev], ", max dArg ", sf[Max[dArg]], ", prod ", sf[prodRel], ", ", Round[tim, 0.01], " s"],
    st["nRej"] = st["nRej"] + 1; st["h"] = roundSig[hTry/2];
    Print["  rejected at t = ", N[t, 8], " h = ", N[hTry, 3], ": ", why, ", ", Round[tim, 0.01], " s"];
    If[st["h"] < 10^-13, aborted = True]]], {nSteps}];
Print["  reached t = ", N[st["t"], 8], " with ", st["nAcc"], " accepted and ", st["nRej"], " rejected steps; max product-relation deviation ", sf[st["prodMax"]], ";  unwrapped args ", Round[N[st["args"]], 0.001]];
chk["all " <> ToString[nSteps] <> " steps accepted (all nine wall Newtons converge, predictor correction < 1/50, |Delta arg u| <= 1/10, distinct, product relation 1e-30, its <= 12)", st["nAcc"] == nSteps && st["nRej"] == 0];
chk["the product relation prod u_a = -D(0; X)/c held at every accepted step (1e-30)", st["prodMax"] < 10^-30];
Print["MEASURE  one track step (nine wall Newtons + u(X(t)) + the Weyl denominator) at ", precOf[st["t"]], " digits, t ~ 1e-4: mean ", Round[Mean[stepTimes], 0.01], " s (", Round[Min[stepTimes], 0.01], " .. ", Round[Max[stepTimes], 0.01], "), max iterations per step ", stepIts];
(* checkpoint *)
Module[{pp = 115, rts, match, dev, usN = st["us"]},
  rts = discRoots[zPath[st["t"], pp], pp][[1]];
  match = Table[First[Ordering[Abs[rts - u], 1]], {u, usN}];
  dev = Max[Table[res[usN[[a]]/rts[[match[[a]]]] - 1], {a, 9}]];
  Print["  CHECKPOINT t = ", N[st["t"], 6], ": tracked u vs the polynomial roots (", pp, " digits): matching ", match, ", max rel dev ", sf[dev]];
  chk["at the end of the steps the nine tracked critical values are a bijection onto the roots of the degree-9 discriminant polynomial (relative 1e-30)", Sort[match] === Range[9] && dev < 10^-30];
  ctrl["the tracked values against the roots at a different t (t + 1e-4) are not a bijection to 1e-30", Module[{r2 = discRoots[zPath[st["t"] + 1/10000, pp], pp][[1]], m2, d2},
     m2 = Table[First[Ordering[Abs[r2 - u], 1]], {u, usN}]; d2 = Max[Table[res[usN[[a]]/r2[[m2[[a]]]] - 1], {a, 9}]]; Sort[m2] =!= Range[9] || d2 > 10^-30]]];
Put[{"state" -> st, "names" -> names, "betas" -> betas, "ms" -> ms, "stepTimes" -> stepTimes, "stepIts" -> stepIts, "note" -> "trk-m5: the state after the track steps (omega-coordinates), step times in seconds"}, here <> "trk-m5.m"];

(* ============================== (b) ============================== *)
section["(b) costs at high precision (X(1)): E8CharsJac, cfEval, discSeries8 order 9"];
hp = Table[Module[{z = zPath[1, p], tj, tc, td},
    tj = timeIt[evalTF[z, p], 2]; tc = timeIt[evalCF[z, p], 1]; td = First[AbsoluteTiming[discSeries8[z, p, 9]]];
    Print["MEASURE  p = ", p, ": E8CharsJac ", Round[tj, 0.001], " s;  cfEval {u, du/dz} ", Round[tc, 0.001], " s;  discSeries8 order 9 ", Round[td, 0.01], " s"];
    {p, tj, tc, td}], {p, {600, 1000}}];
Put[{"hp" -> hp, "note" -> "trk-m5 (b): {p, E8CharsJac, cfEval {u,J}, discSeries8 order 9} seconds at X(1)"}, here <> "trk-m5-hp.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
