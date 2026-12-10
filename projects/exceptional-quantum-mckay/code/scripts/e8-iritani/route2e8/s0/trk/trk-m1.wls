(* trk-m1.wls : E8S0/trk, measurement 1.  The evaluators of u(X) and du/dX for E8 (E8Chars / E8CharsJac of e8torus.wl: power sums
   + the TrFund formulas; cfEval of cf-eval.wl: cancellation-free), their agreement, the Jacobian structure, the costs at 60, 100,
   200 and 400 digits at a generic torus point, and the precision losses along the provisional path X(t) = xi + t d.
   One PASS/FAIL line per check, controls that must fail, SUMMARY, exit 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
here = DirectoryName[First[$ScriptCommandLine]];
Get[here <> "trk-lib.wl"];
Print["trk-m1.wls   ", DateString[], "   ", $Version, "   $ProcessorCount ", $ProcessorCount];
Print["  conventions: x(xi) = -2 pi i marks/120, marks ", marks8, ";  PROVISIONAL d = ", dd8, " (x-coordinates);  <2 rho, d> = ", 2 Total[Cinv8] . dd8,
  ";  <theta, d> = ", Cinv8[[7]] . dd8, ", <omega_3, d> = ", Cinv8[[3]] . dd8, ";  u_3 level <omega_3, d> = ", Cinv8[[3]] . dd8];
chk["group data: Cartan matrix of E8 with the trivalent node 3 (row 3 has three -1), marks (2,4,6,5,4,3,2,3), det Cart = 1, cfpt = (1,3,0,3,-3,3,-2,-2) (eq:E8cfpt), det L_W = 1 (ssec:E8curve)",
  Count[Cart8[[3]], -1] == 3 && marks8 == {2, 4, 6, 5, 4, 3, 2, 3} && Det[Cart8] == 1 && cfpt8 == {1, 3, 0, 3, -3, 3, -2, -2} && Abs[Det[LW8]] == 1];
chk["weight tables: 240 roots, 120 positive; the 3875 and 147250 nonzero weights with their zero-weight multiplicities 35 and 370 (sums 3875, 147250)",
  Length[rootsDL] == 240 && Length[posRootsDL] == 120 && Total[CF$M38] + CF$m038 == 3875 && Total[CF$M147] + CF$m0147 == 147250 && CF$m0248 == 8];

(* ============================== E1 ============================== *)
section["E1  u(xi) by both evaluators"];
Module[{z0 = zPath[0, 60], uT, uC, zBad, uBad},
  uT = uTF[z0, 60]; uC = uCF[z0, 60];
  Print["  u(xi) (TrFund) = ", Chop[N[uT, 8], 10^-30]];
  chk["u(xi) = (1,3,0,3,-3,3,-2,-2) by E8Chars (TrFund route) at 60 digits, to 1e-40", Max[Abs[uT - cfpt8]] < 10^-40];
  chk["u(xi) = (1,3,0,3,-3,3,-2,-2) by cfEval (cancellation-free route) at 60 digits, to 1e-40", Max[Abs[uC - cfpt8]] < 10^-40];
  zBad = SetPrecision[N[Cinv8 . (-2 Pi I marks8/48), 70], 60]; uBad = uTF[zBad, 60];
  ctrl["with the E7 normalisation marks/48 the characters are not cfpt (max deviation > 1e-3)", Max[Abs[uBad - cfpt8]] > 10^-3]];

(* ============================== E2 ============================== *)
section["E2  the Jacobian: det(du/dz) = const x Weyl denominator; TrFund vs cancellation-free"];
SeedRandom[20261009];
pts = Table[SetPrecision[RandomComplex[{-1 - I, 1 + I}, 8, WorkingPrecision -> 50], 40], {3}];
jac2 = Table[Module[{T = evalTF[z, 40], C = evalCF[z, 40]}, {Det[T[[2]]]/weylDenHalf[z, 40], Max[Abs[T[[1]]/C[[1]] - 1]], Max[Abs[Flatten[T[[2]] - C[[2]]]]]/Max[Abs[Flatten[C[[2]]]]], Det[T[[2]]]/Block[{$MinPrecision = 40, $MaxPrecision = 40}, Times @@ (1 - Exp[posRootsDL . z])]}], {z, pts}];
Print["  det(du/dz) / prod_{beta > 0} (e^{beta/2} - e^{-beta/2}) at three random points: ", sf /@ jac2[[All, 1]]];
chk["det(du/dz) is a constant multiple of the Weyl denominator at three random points (ratios equal to 1e-25): the critical points of Lambda on the family are the torus points on walls (lem:E8disc)",
  Max[Abs[jac2[[All, 1]]/jac2[[1, 1]] - 1]] < 10^-25];
ctrl["against the non-W-invariant product over the positive roots only, the ratio is not constant", Max[Abs[jac2[[All, 4]]/jac2[[1, 4]] - 1]] > 10^-3];
chk["at the three random points E8CharsJac and cfEval agree: u to 1e-30 relative, du/dz to 1e-30 of the largest entry", Max[jac2[[All, 2]]] < 10^-30 && Max[jac2[[All, 3]]] < 10^-30];

(* ============================== E3 ============================== *)
section["E3  the generic torus point X(1) = xi + d: agreement, reference, cancellation"];
pRef = 300;
z1 = zPath[1, pRef]; refUJ = evalCF[z1, pRef];
cd1 = cancelDigits[z1];
Print["  X(1): log10|u_i| = ", Round[N[Log[10, Abs[refUJ[[1]]]]], 0.1], ";  TrFund cancellation digits per character (log10 scale/|u|): ", cd1,
  ";  predicted for u_3: (5 <theta, d> - <omega_3, d>) t / ln 10 = ", N[(5 Cinv8[[7]] . dd8 - Cinv8[[3]] . dd8)/Log[10], 4]];
agree = Table[Module[{zz = SetPrecision[z1, p], T, C, eT, eC, jT, jC},
    T = evalTF[zz, p]; C = evalCF[zz, p];
    eT = Table[res[T[[1, i]]/refUJ[[1, i]] - 1], {i, 8}]; eC = Table[res[C[[1, i]]/refUJ[[1, i]] - 1], {i, 8}];
    jT = Table[Max[res /@ (T[[2, i]]/refUJ[[2, i]] - 1)], {i, 8}]; jC = Table[Max[res /@ (C[[2, i]]/refUJ[[2, i]] - 1)], {i, 8}];
    Print["  p = ", p, ": TrFund u rel err (log10) ", Round[N[Log[10, eT]], 0.1], ", du/dz rows ", Round[N[Log[10, jT]], 0.1], ";  CF u ", Round[N[Log[10, eC]], 0.1], ", du/dz rows ", Round[N[Log[10, jC]], 0.1]];
    {p, Max[eT], Max[eC], Max[jT], Max[jC]}], {p, {60, 100, 200}}];
chk["cfEval at 60, 100, 200 digits reproduces the 300-digit reference (u and du/dz) to relative 1e-(p-10) at X(1): no cancellation loss",
  AllTrue[agree, #[[3]] < 10^-(#[[1]] - 10) && #[[5]] < 10^-(#[[1]] - 10) &]];
chk["E8CharsJac at 60, 100, 200 digits is accurate to relative 1e-(p - cancellation - 8) at X(1), the loss being the predicted cancellation of the TrFund formulas (u_3)",
  AllTrue[agree, #[[2]] < 10^-(#[[1]] - Max[cd1] - 8) && #[[4]] < 10^-(#[[1]] - Max[cd1] - 8) &]];
Module[{zz = zPath[2, 120], ref, T},
  ref = uCF[zz, 120]; T = uTF[SetPrecision[zz, 60], 60];
  ctrl["the TrFund route at 60 digits is NOT accurate to 1e-50 at X(2) (it loses the cancellation digits of u_3; run 1 showed the loss at X(1) is only 5.6 digits)", Max[Table[res[T[[i]]/ref[[i]] - 1], {i, 8}]] > 10^-50]];

(* ============================== E4 ============================== *)
section["E4  costs at X(1): one evaluation at 60, 100, 200, 400 digits (3 repetitions each)"];
costs = Table[Module[{zz = SetPrecision[z1, p], tu, tuj, tc, tcj},
    tu = timeIt[uTF[zz, p]]; tuj = timeIt[evalTF[zz, p]]; tc = timeIt[uCF[zz, p]]; tcj = timeIt[evalCF[zz, p]];
    Print["MEASURE  p = ", p, ": E8Chars (u, TrFund) ", Round[tu, 0.001], " s;  E8CharsJac ({u, du/dz}, TrFund) ", Round[tuj, 0.001], " s;  cfEval u only ", Round[tc, 0.001], " s;  cfEval {u, du/dz} ", Round[tcj, 0.001], " s"];
    {p, tu, tuj, tc, tcj}], {p, {60, 100, 200, 400}}];
Print["  Weyl denominator (240 exponentials) at 100 digits: ", Round[timeIt[weylDen[SetPrecision[z1, 100], 100]], 0.0001], " s;  scaleU at 20 digits: ", Round[timeIt[scaleU[z1, 20]], 0.001], " s"];

(* ============================== E5 ============================== *)
section["E5  precision losses along X(t) = xi + t d, t = 1, 2, 5, 10, 20"];
lossTab = Table[Module[{zz, cd, pT, ref, T, C60, eT, eC, lostT, tT, tR},
    cd = cancelDigits[zPath[t, 40]]; pT = 60 + Ceiling[Max[cd]] + 20;
    zz = zPath[t, pT + 60]; ref = uCF[zz, pT + 60]; tR = timeIt[uCF[zz, pT + 60], 1];
    T = uTF[SetPrecision[zz, pT], pT]; tT = timeIt[uTF[SetPrecision[zz, pT], pT], 1];
    C60 = uCF[SetPrecision[zz, 60], 60];
    eT = Table[res[T[[i]]/ref[[i]] - 1], {i, 8}]; eC = Table[res[C60[[i]]/ref[[i]] - 1], {i, 8}];
    lostT = pT + Log[10, Max[eT]];
    Print["  t = ", t, ": log10|u_3| = ", Round[N[Log[10, Abs[ref[[3]]]]], 0.1], ";  TrFund cancellation digits ", Round[Max[cd], 0.1], " (per character ", Round[cd, 0.1], ");  TrFund at ", pT, " digits: rel err (log10) ", Round[N[Log[10, eT]], 0.1], " -> digits lost ", Round[N[lostT], 0.1],
      ";  CF at 60 digits: rel err (log10) ", Round[N[Log[10, eC]], 0.1], ";  times: TrFund(", pT, ") ", Round[tT, 0.01], " s, CF(", pT + 60, ") ", Round[tR, 0.01], " s"];
    {t, Max[cd], pT, lostT, Max[eC]}], {t, {1, 2, 5, 10, 20}}];
lossRate = (lossTab[[5, 4]] - lossTab[[3, 4]])/15; predRate = N[(5 Cinv8[[7]] . dd8 - Cinv8[[3]] . dd8)/Log[10]];
Print["  measured loss rate of the TrFund route between t = 5 and t = 20: ", Round[lossRate, 0.01], " digits per unit t;  predicted (5 <theta, d> - <omega_3, d>)/ln 10 = ", Round[predRate, 0.01],
  ";  scale bound minus measured loss at t = 1, 2, 5, 10, 20: ", Round[lossTab[[All, 2]] - lossTab[[All, 4]], 0.1]];
chk["along the path the digits lost by the TrFund route (measured against the cancellation-free reference at +60 digits) never exceed the cancellation scale log10(scale/|u|) and grow at the predicted rate (5 <theta, d> - <omega_3, d>)/ln 10 = 17.4 per unit t (slope between t = 5 and 20 within 1.5)",
  AllTrue[lossTab, #[[4]] <= #[[2]] + 1 &] && Abs[lossRate - predRate] < 1.5];
chk["the cancellation-free evaluator at 60 digits is accurate to relative 1e-48 at every path point up to t = 20 (no precision schedule needed for u itself)", AllTrue[lossTab, #[[5]] < 10^-48 &]];
Module[{zz = zPath[10, 120], ref, T},
  ref = uCF[zz, 120]; T = uTF[SetPrecision[zz, 60], 60];
  ctrl["the TrFund route at 60 digits at t = 10 is wrong (relative error > 1e-10)", Max[Table[res[T[[i]]/ref[[i]] - 1], {i, 8}]] > 10^-10]];
Print["  loss rate of the TrFund route along this d: (5 <theta, d> - <omega_3, d>)/ln 10 = ", N[(5 Cinv8[[7]] . dd8 - Cinv8[[3]] . dd8)/Log[10], 4], " digits per unit t (E7, d = (1,1,1,2,3,4,5): 8.9)"];

(* ============================== E6 ============================== *)
section["E6  the tau convention at xi: du/dx(xi) against L_W M Cart^-1 and L_W M"];
Module[{Jz = evalTF[zPath[0, 50], 50][[2]], Jx, MmN, dev1, dev2},
  Jx = Jz . Cinv8;                                           (* du/dx = du/dz . dz/dx, z = Cart^-1 x *)
  MmN = N[toC8[Mm8], 50];
  dev1 = Max[Abs[Jx - LW8 . MmN . Cinv8]]; dev2 = Max[Abs[Jx - LW8 . MmN]];
  Print["  |du/dx(xi) - L_W M Cart^-1| = ", sf[dev1], ";  |du/dx(xi) - L_W M| = ", sf[dev2], ";  |M Minv - 1| = ", sf[Max[Abs[MmN . N[toC8[Minv8], 50] - IdentityMatrix[8]]]]];
  chk["the tau convention of E7 holds for E8: du/dx at xi = L_W . M . Cart^-1 (u = cfpt + L_W tau + O(tau^2), tau = M Cart^-1 (x - xi), x in x-coordinates), to 1e-40", dev1 < 10^-40];
  ctrl["without Cart^-1 (tau = M (x - xi)) the Jacobian does not match", dev2 > 10^-3];
  tauDot8 = N[MmN . Cinv8 . dd8, 40];
  Print["  tau'(0) = M Cart^-1 d = ", sf /@ tauDot8]];
Put[{"costs" -> costs, "lossTab" -> lossTab, "cancel1" -> cd1, "agree" -> agree, "tauDot" -> tauDot8, "d" -> dd8,
   "note" -> "trk-m1: costs = {p, E8Chars, E8CharsJac, cfEval u, cfEval {u,J}} seconds at X(1); lossTab = {t, cancellation digits, p used, digits lost (TrFund), CF rel err at 60 digits}"}, here <> "trk-m1.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
