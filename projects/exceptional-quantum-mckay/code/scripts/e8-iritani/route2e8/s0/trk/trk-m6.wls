(* trk-m6.wls : E8S0/trk, measurement 6.  (a) memory: MaxMemoryUsed after the tables, after {u, du/dz} at 450 and 1000 digits (both routes),
   after discSeries8 (order 9) at 300 and 1000 digits; (b) the polynomial roots at t = 10 and 20 at the checkpoint precision 70 + 45 t vs + 60
   digits (digits lost at the far end of the path); (c) nine wall Newtons at 450 digits from the T = 1e-4 lifts (the cost per iteration at the
   track's maximal precision).  PASS/FAIL, SUMMARY. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
mb[] := Round[MaxMemoryUsed[]/10.^6];
here = DirectoryName[First[$ScriptCommandLine]];
m0 = MemoryInUse[];
Get[here <> "trk-lib.wl"];
Print["trk-m6.wls   ", DateString[]];
Print["MEASURE  memory after loading the tables (e8torus.wl E8Init, cf-eval.wl CFload, group data): in use ", Round[MemoryInUse[]/10.^6], " MB, max ", mb[], " MB"];
section["(a) memory"];
Module[{z = zPath[1, 450]}, evalTF[z, 450]; Print["MEASURE  max memory after E8CharsJac at 450 digits: ", mb[], " MB"]; evalCF[z, 450]; Print["MEASURE  max memory after cfEval at 450 digits: ", mb[], " MB"]];
Module[{z = zPath[1, 1000]}, evalTF[z, 1000]; evalCF[z, 1000]; Print["MEASURE  max memory after E8CharsJac and cfEval at 1000 digits: ", mb[], " MB"]];
Module[{z = zPath[1, 300]}, discSeries8[z, 300, 9]; Print["MEASURE  max memory after discSeries8 order 9 at 300 digits: ", mb[], " MB"]];
Module[{z = zPath[1, 1000]}, discSeries8[z, 1000, 9]; Print["MEASURE  max memory after discSeries8 order 9 at 1000 digits: ", mb[], " MB"]];
section["(b) the polynomial roots at t = 10 and 20 at the checkpoint precision 70 + 45 t vs + 60 digits"];
polyFar = Table[Module[{p = 70 + 45 tt, ra, rb, dev, tim},
    tim = First[AbsoluteTiming[ra = discRoots[zPath[tt, p], p][[1]]]]; rb = discRoots[zPath[tt, p + 60], p + 60][[1]];
    dev = Max[Table[Min[Abs[r/rb - 1]], {r, ra}]];
    Print["  t = ", tt, ": roots at ", p, " vs ", p + 60, " digits agree to ", sf[dev], " (digits lost ", Round[N[p + Log[10, dev]]], ");  one order-9 series + roots at ", p, " digits: ", Round[tim, 0.01], " s;  roots log10|u|/t = ", Round[N[Log[10, Abs[ra]]/tt], 0.01], tm[]];
    {tt, p, dev, tim}], {tt, {10, 20}}];
chk["the polynomial roots at t = 10 and 20 are stable to 1e-30 under p -> p + 60 at the checkpoint precision p = 70 + 45 t", AllTrue[polyFar, #[[3]] < 10^-30 &]];
Print["MEASURE  max memory after the polynomial at ", 70 + 45 20 + 60, " digits: ", mb[], " MB"];
section["(c) nine wall Newtons at 450 digits from the T = 1e-4 lifts"];
lifts = Join["lifts" /. Get[here <> "trk-m4-1.m"], "lifts" /. Get[here <> "trk-m4-5.m"]];
Module[{p = 450, zb, ub, tims = {}, its = {}, devs = {}},
  zb = zPath[1/10000, p]; ub = uTF[zb, p];
  Do[Module[{wn, tim},
    tim = First[AbsoluteTiming[wn = wallNewton8[ub, lifts[[a, 4]], lifts[[a, 5]], SetPrecision[lifts[[a, 3]], p], p]]];
    AppendTo[tims, tim]; AppendTo[its, wn[[3]]]; AppendTo[devs, res[wn[[2]]/lifts[[a, 6]] - 1]]], {a, 9}];
  Print["MEASURE  wall Newton at 450 digits from the 60-digit lifts (T = 1e-4): ", Round[Mean[tims], 0.01], " s per Newton, ", Round[Mean[tims/its], 0.001], " s per iteration, iterations ", its, ";  |u/u_lift - 1| max ", sf[Max[devs]]];
  chk["the nine wall Newtons at 450 digits converge from the 60-digit lifts and reproduce the 60-digit critical values to 1e-55", AllTrue[its, # <= 14 &] && Max[devs] < 10^-55];
  Print["MEASURE  max memory at the end: ", mb[], " MB"]];
Put[{"polyFar" -> polyFar, "maxMemoryMB" -> mb[], "note" -> "trk-m6: polyFar = {t, p, root deviation p vs p+60, seconds}"}, here <> "trk-m6.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
