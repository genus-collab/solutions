(* trk-m3.wls : E8S0/trk, measurement 3.  The E7 character layer (track7-lib.wl, read only) timed on THIS desktop, for the scaling of the
   E7 cluster timings (thim7, track7) to E8: one evalUJ (758 exponentials + Jacobian) at 60, 100, 300 digits, one discSeries7 (order 8) at
   100 digits, and one wall Newton at a real E7 critical point (the segment lift of track7-init-small.m at t = 1e-4, perturbed by 1e-6).
   The laptop values of track7-s0.log (26 Sep 2026): evalUJ 0.0603 s (100 digits), 0.0787 s (300), discSeries7 0.46 s (100). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
here = DirectoryName[First[$ScriptCommandLine]];
Get["G:/My Drive/Projects/TypeECRC/work/route2e7/track7/track7-lib.wl"];
Print["trk-m3.wls   ", DateString[], "   ", $Version];
SetAttributes[timeIt, HoldFirst]; timeIt[expr_, reps_: 5] := First[AbsoluteTiming[Do[expr, {reps}]]]/reps;
chk["E7 data loaded: 56 weights, 126 roots, 576-orbit", Length[W56] == 56 && Length[Rts] == 126 && Length[W576] == 576];
Module[{u0 = uOf[N[xi, 50], 50]}, chk["u(xi) = (-2, 3, -3, 0, 1, 0, 0) (track7-s0 E1)", Max[Abs[u0 - Wxi]] < 10^-40]];
e7t = Table[Module[{x = xOf[If[p <= 100, 5, 20], p], tim}, tim = timeIt[evalUJ[x, p]]; Print["MEASURE  E7 evalUJ (758 exponentials, u and du/dx) at ", p, " digits: ", Round[tim, 0.0001], " s"]; {p, tim}], {p, {60, 100, 300}}];
Module[{x = xOf[1, 100], tim}, tim = First[AbsoluteTiming[discSeries7[x, 100, 8]]]; Print["MEASURE  E7 discSeries7 (order 8) at 100 digits: ", Round[tim, 0.01], " s"]; e7disc = tim];
(* a wall Newton at a real E7 critical point: the lifts of track7-init-small.m (t = 1e-4, labels, x', beta, m, u) *)
Module[{v = Get[trkDir <> "/track7-init-small.m"], lf, xb, ub, pert, tims = {}, devs = {}, its = {}},
  lf = "lifts" /. v; xb = xOf[1/10000, 60]; ub = uOf[xb, 60];
  SeedRandom[5]; pert = RandomComplex[{-1 - I, 1 + I}, 7, WorkingPrecision -> 50];
  Do[Module[{x0 = lf[[a, 3]] + 10^-6 pert, wn, tim},
    tim = First[AbsoluteTiming[wn = wallNewtonTC[ub, lf[[a, 4]], lf[[a, 5]], x0, 60]]];
    AppendTo[tims, tim]; AppendTo[its, wn[[3]]]; AppendTo[devs, Abs[wn[[2]]/lf[[a, 6]] - 1]];
    Print["  label ", lf[[a, 1]], ": ", wn[[3]], " its, status ", wn[[5]], ", |u/u_lift - 1| = ", ToString[N[wn[[2]]/lf[[a, 6]] - 1, 3]], ", ", Round[tim, 0.001], " s = ", Round[tim/Max[wn[[3]], 1], 0.0001], " s per iteration"]], {a, Length[lf]}];
  Print["MEASURE  E7 wall Newton at t = 1e-4, 60 digits, from a 1e-6 perturbation of the lift: mean ", Round[Mean[tims], 0.001], " s per Newton, ", Round[Mean[tims/its], 0.0001], " s per iteration, iterations ", its];
  chk["the eight E7 wall Newtons at t = 1e-4 return the lifted critical values (relative 1e-40)", Max[devs] < 10^-40];
  e7wn = {Mean[tims], Mean[tims/its]}];
Put[{"e7evalUJ" -> e7t, "e7disc" -> e7disc, "e7wallNewton" -> e7wn, "note" -> "trk-m3: E7 timings on this desktop (seconds): evalUJ {p, s}; discSeries7 order 8 at 100 digits; wall Newton {s per Newton, s per iteration} at 60 digits"}, here <> "trk-m3.m"];
Print[""]; Print["=== SUMMARY", tm[]];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
