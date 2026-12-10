(* trk-m4.wls FIRST COUNT : E8S0/trk, measurement 4.  The START of the E8 track (the analogue of track7-init.wls at T = 1e-4, 60 digits):
   the nine targets = the roots of D(Lambda; X(T)) (discSeries8 at 115 digits); the labels by the first-order prediction of cor:E8crit,
   u_a = Lambda0 + T (Lambda0/2) w^(a) . tau'(0), tau'(0) = M Cart^-1 d (the convention verified in trk-m1 E6); then the SEGMENT LIFTS
   (segLift8) of the roots FIRST .. FIRST + COUNT - 1 (in the order of the labels): the continuation of X'(Lambda) along [0, u_a] from
   X' = X(T), the nearest wall and the wall Newton there; the cost per lift; a wall Newton at each real critical point from a 1e-6
   perturbation (its cost per iteration).  Writes trk-m4-FIRST.m after every lift.  PASS/FAIL, controls, SUMMARY. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
here = DirectoryName[First[$ScriptCommandLine]];
Get[here <> "trk-lib.wl"];
args = Rest[$ScriptCommandLine];
first = If[Length[args] >= 1, ToExpression[args[[1]]], 1]; count = If[Length[args] >= 2, ToExpression[args[[2]]], 3];
tT = 1/10000; pW = 60; pPoly = 115;
Print["trk-m4.wls   ", DateString[], "   T = ", N[tT], ", p = ", pW, ", lifts ", first, "..", first + count - 1];

(* ============================== L1 ============================== *)
section["L1  the nine targets at T = 1e-4 and their labels (cor:E8crit)"];
zb = zPath[tT, pW]; ub = uTF[zb, pW];
{rts, csT} = discRoots[zPath[tT, pPoly], pPoly];
Print["  the nine roots of D(Lambda; X(T)) at ", pPoly, " digits: ", sf /@ rts];
MmN = N[toC8[Mm8], 50]; tauDot = N[MmN . Cinv8 . dd8, 40]; tauDotWrong = N[MmN . dd8, 40];
wchN = N[toC8[wch8], 40];
lam0 = Table[irrNames8[[a]] -> 2 chi8[[a, 2]]/dims8[[a]], {a, 9}];
chk["Lambda0 = 2 chi_a(-1)/dim_a is +2 for the branches 1, 3, 3', 4', 5 and -2 for 2, 2', 4, 6 (cor:E8crit)",
  Sort[Select[irrNames8, (# /. lam0) == 2 &]] === Sort[{"1", "3", "3'", "4'", "5"}] && Sort[Select[irrNames8, (# /. lam0) == -2 &]] === Sort[{"2", "2'", "4", "6"}]];
cPred = Table[irrNames8[[a]] -> ((irrNames8[[a]] /. lam0)/2) wchN[[a, 2 ;; 9]] . tauDot, {a, 9}];
cWrong = Table[irrNames8[[a]] -> ((irrNames8[[a]] /. lam0)/2) wchN[[a, 2 ;; 9]] . tauDotWrong, {a, 9}];
Print["  tau'(0) = M Cart^-1 d = ", sf /@ tauDot];
Print["  predicted slopes c_a = (Lambda0/2) w^(a) . tau'(0): ", Table[r[[1]] -> sf[r[[2]]], {r, cPred}]];
chk["the nine predicted slopes are pairwise distinct (the first order separates the branches)", Min[Flatten[Table[If[i < j, Abs[cPred[[i, 2]] - cPred[[j, 2]]], Infinity], {i, 9}, {j, 9}]]] > 10^-3];
labelsOf[cp_] := Module[{fo, labOf, margin, devRel},
   fo = Table[(cp[[a, 1]] /. lam0) + cp[[a, 2]] tT, {a, 9}];
   labOf = Table[First[Ordering[Abs[fo - r], 1]], {r, rts}];
   margin = Min[Table[Min[Abs[Delete[fo, labOf[[j]]] - rts[[j]]]]/Abs[fo[[labOf[[j]]]] - rts[[j]]], {j, 9}]];
   devRel = Max[Table[Abs[rts[[j]] - fo[[labOf[[j]]]]]/(tT Abs[cp[[labOf[[j]], 2]]]), {j, 9}]];
   {labOf, margin, devRel}];
{labOf, margin, devRel} = labelsOf[cPred];
Print["  labels of the polynomial roots by the nearest first-order prediction: ", cPred[[labOf, 1]], ";  min over roots of (distance to the nearest other prediction)/(distance to its own) = ", sf[margin], ";  max |u - prediction|/(T |c_a|) = ", sf[devRel], " (O(T) expected)"];
chk["the first-order predictions label the nine roots bijectively, each root at least 4 times nearer its own prediction than any other, and |u - prediction| <= 0.25 T |c_a| (run 1: 0.12, branch 1 with slope 7040; the E7 value at T = 1e-4 was 0.023 with slope 1337)", Sort[labOf] === Range[9] && margin > 4 && devRel < 0.25];
Module[{w = labelsOf[cWrong]}, Print["  control with tau'(0) = M d: bijective ", Sort[w[[1]]] === Range[9], ", margin ", sf[w[[2]]], ", max |u - prediction|/(T |c|) = ", sf[w[[3]]]];
  ctrl["with tau'(0) = M d (no Cart^-1) the predictions do not fit the roots (max |u - prediction|/(T |c|) > 0.5 or not bijective)", Sort[w[[1]]] =!= Range[9] || w[[3]] > 0.5]];
labels = cPred[[labOf, 1]];
weylOrbitRootName[b_] := Module[{c = rootCoordsOf[b]}, If[AllTrue[c, # >= 0 &], c, -c]];

(* ============================== L2 ============================== *)
section["L2  segment lifts " <> ToString[first] <> ".." <> ToString[first + count - 1] <> " at T = 1e-4, " <> ToString[pW] <> " digits"];
lifts = {}; wnTimes = {};
outF = here <> "trk-m4-" <> ToString[first] <> ".m";
Do[Module[{j = jj, r, tt0 = AbsoluteTime[], tim, wn, pert, dev},
   r = segLift8[zb, ub, SetPrecision[rts[[j]], pW], pW, Min[Abs[rts]]];
   tim = AbsoluteTime[] - tt0;
   If[r[[1]] === $Failed, Print["  ", labels[[j]], ": FAILED ", r[[2]], "  [", Round[tim, 0.1], " s]"]; AppendTo[lifts, {labels[[j]], rts[[j]], $Failed, $Failed, $Failed, $Failed, r[[2]], tim}],
    Print["  ", labels[[j]], ": target ", sf[rts[[j]]], " -> u = ", sf[r[[4]]], ", wall root ", weylOrbitRootName[r[[2]]], " (root coordinates; m = ", r[[3]], "), info ", Normal[Association[r[[5]]]] /. x_Real :> N[x, 3], "  [", Round[tim, 0.1], " s]"];
    AppendTo[lifts, {labels[[j]], rts[[j]], r[[1]], r[[2]], r[[3]], r[[4]], r[[5]], tim}];
    (* a wall Newton at the real critical point from a 1e-6 perturbation *)
    SeedRandom[100 + j]; pert = RandomComplex[{-1 - I, 1 + I}, 8, WorkingPrecision -> 50];
    tt0 = AbsoluteTime[]; wn = wallNewton8[ub, r[[2]], r[[3]], r[[1]] + 10^-6 SetPrecision[pert, pW], pW]; tim = AbsoluteTime[] - tt0;
    dev = res[wn[[2]]/r[[4]] - 1];
    Print["      wall Newton from a 1e-6 perturbation: ", wn[[3]], " its, status ", wn[[5]], ", |u/u_lift - 1| = ", sf[dev], ", ", Round[tim, 0.01], " s = ", Round[tim/Max[wn[[3]], 1], 0.001], " s per iteration"];
    AppendTo[wnTimes, {labels[[j]], wn[[3]], wn[[5]], dev, tim}]];
   Put[{"t" -> tT, "p" -> pW, "labels" -> labels, "polyRoots" -> rts, "cPred" -> cPred, "tauDot" -> tauDot, "lifts" -> lifts, "wallNewton" -> wnTimes,
     "note" -> "trk-m4: lifts {label, target, z' (critical point, omega-coordinates), beta (wall root, Dynkin labels), m, u, info, seconds}; wallNewton {label, its, status, |u/u_lift - 1|, seconds}"}, outF]],
  {jj, first, Min[first + count - 1, 9]}];
okL = AllTrue[lifts, #[[3]] =!= $Failed &];
chk["all attempted segment lifts reach a wall unambiguously (distance to the nearest wall < 1e-3 of the next) and the wall Newton converges",
  okL && AllTrue[lifts, ("wallDist" /. #[[7]]) < 10^-3 ("nextDist" /. #[[7]]) && MemberQ[{"ok", "ok-noise"}, ("wallNewton" /. #[[7]])[[3]]] &]];
If[okL,
  chk["the lifted critical values equal their targets, the roots of the degree-9 discriminant polynomial (relative 1e-40)", AllTrue[lifts, ("uRel" /. #[[7]]) < 10^-40 &]];
  chk["the wall Newtons at the lifted critical points return the critical values from a 1e-6 perturbation (relative 1e-40)", AllTrue[wnTimes, #[[4]] < 10^-40 && MemberQ[{"ok", "ok-noise"}, #[[3]]] &]];
  Print["MEASURE  segment lift at T = 1e-4, 60 digits: ", Round[Mean[lifts[[All, 8]]], 0.1], " s per lift (", Round[Min[lifts[[All, 8]]], 0.1], " .. ", Round[Max[lifts[[All, 8]]], 0.1], "), famNewton solves per lift ", ("famSolves" /. #[[7]]) & /@ lifts, ", continuation steps ", ("steps" /. #[[7]]) & /@ lifts];
  Print["MEASURE  wall Newton at a real critical point, T = 1e-4, 60 digits: ", Round[Mean[wnTimes[[All, 5]]], 0.01], " s per Newton, ", Round[Mean[wnTimes[[All, 5]]/wnTimes[[All, 2]]], 0.001], " s per iteration, iterations ", wnTimes[[All, 2]]];
  Print["  segment roots (root coordinates, positive form): ", Table[lifts[[a, 1]] -> weylOrbitRootName[lifts[[a, 4]]], {a, Length[lifts]}]]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
