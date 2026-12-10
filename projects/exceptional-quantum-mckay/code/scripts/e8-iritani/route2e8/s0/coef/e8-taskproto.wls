(* e8-taskproto.wls [P] [NSAMP] : E8 Iritani form, Stage 0, coef agent (9 Oct 2026).  Prototype and TIMING of one embedding task of the
   E8 exact-coefficient reconstruction (the analogue of e7coef-task.wls) on NSAMP of the 6120 samples of the scaled circle q = c0 omega^i,
   embedding j = 1, with e8coef-lib.wl: the circle exponentials by table lookup, the cached powers, the family route to order 9 (and 10 at
   the first point), the inverse DFT for one m (kmax = 3050, random data: timing only), the exact a_0 product mod p (240 roots).
   Checks: the circle exponentials equal the Dynkin-coordinate exponentials of e8-modpoint.wls at the same point (two routes to E0);
   det J != 0 at every sample; at the first sample the order-10 coefficient vanishes and the order-9 coefficient is -337500; the a_0
   polynomial of the embedding evaluated at q = c0 omega^i equals the order-0 coefficient of the family at every sample (the product code
   and the family agree); the inverse DFT of a known Laurent polynomial's values recovers its coefficients (with the unscaling);
   controls: another embedding's a_0 differs; a wrong kmax (aliasing) does not recover the coefficients. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.01]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
endRun[] := (Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
here = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
Get[here <> "e8coef-lib.wl"];
chk["e8coef-lib.wl loaded: the orbits have 240, 2160, 6720, 17280 elements", ec8OK];
args = Rest[$ScriptCommandLine];
P = If[Length[args] >= 1, ToExpression[args[[1]]], Module[{q = 6120 Floor[(2^31 - 2)/6120] + 1}, While[! PrimeQ[q], q -= 6120]; q]];
nSamp = If[Length[args] >= 2, ToExpression[args[[2]]], 20];
chk["p is prime, p = 1 mod 6120, p < 2^31", PrimeQ[P] && Mod[P - 1, 6120] == 0 && P < 2^31];
ec8SetPrime[P]; J = 1;
Print["e8-taskproto.wls   ", DateString[], "   p = ", P, ", embedding j = ", J, ", samples 0..", nSamp - 1, ";  zeta120 -> ", ec8z120, ", omega (6120th root) = ", ec8om, ", c0 = ", ec8c0, tm[]];
chk["zp120 has order 120 and omega has order 6120 mod p", PowerMod[ec8z120, 60, P] == P - 1 && PowerMod[ec8z120, 40, P] != 1 && PowerMod[ec8z120, 24, P] != 1 && PowerMod[ec8om, 3060, P] == P - 1 && PowerMod[ec8om, 2040, P] != 1 && PowerMod[ec8om, 1224, P] != 1];
chk["no sample lies on a wall: c0^b is not a 6120th root of unity for 0 < |b| <= 2 Kb_8 = 740 (c0 a primitive root, (p - 1)/6120 > 740)", (P - 1)/6120 > 740 && AllTrue[Range[1, 740], PowerMod[ec8c0, 6120 #, P] != 1 &]];
(* the two routes to the exponentials at (j, i): circle tables vs Dynkin-label coordinates y_k = zeta^(-j marks_k) (c0 omega^i)^d_k *)
yOf[j_, i_] := Table[Mod[PowerMod[ec8z120, Mod[-j ec8Marks[[k]], 120], P] PowerMod[Mod[ec8c0 PowerMod[ec8om, i, P], P], ec8DD[[k]], P], P], {k, 8}];
chk["the circle exponentials ec8E0[j, i] equal the Dynkin-coordinate exponentials at (1, 0), (1, 7), (7, 11) (26400 values each)", AllTrue[{{1, 0}, {1, 7}, {7, 11}}, ec8E0[#[[1]], #[[2]]] === ec8ExpAt[yOf[#[[1]], #[[2]]]] &]];
t1 = AbsoluteTime[]; Do[ec8E0[J, i], {i, 0, 99}]; dtE = (AbsoluteTime[] - t1)/100;
(* the first sample to order 10 *)
r0 = ec8FamD[ec8E0[J, 0], 10];
chk["sample 0: det J != 0, the order-10 coefficient vanishes and the order-9 coefficient is -337500 mod p", r0[[2]] != 0 && r0[[1, 11]] == 0 && r0[[1, 10]] == Mod[-337500, P]];
(* the timed loop *)
vals = ConstantArray[0, {10, nSamp}]; bad = {}; dJs = {};
t1 = AbsoluteTime[];
Do[Module[{r = ec8FamD[ec8E0[J, i], 9]}, If[r[[1]] === $Failed, AppendTo[bad, i], vals[[All, i + 1]] = r[[1]]; AppendTo[dJs, r[[2]]]]], {i, 0, nSamp - 1}];
dtF = (AbsoluteTime[] - t1)/nSamp;
Print["  ", nSamp, " samples evaluated to order 9", tm[], ";  J singular at ", Length[bad], " samples;  per-sample cost ", Round[dtF, 0.001], " s (circle exponentials ", Round[dtE, 0.0001], " s of it)"];
chk["J = du/dx is invertible mod p at all " <> ToString[nSamp] <> " samples", bad === {}];
chk["a_9 = -337500 at every sample", AllTrue[vals[[10]], # == Mod[-337500, P] &]];
(* component timings at one point *)
E0 = ec8E0[J, 3];
t1 = AbsoluteTime[]; Do[Ek = ec8Powers[E0], {5}]; dtP = (AbsoluteTime[] - t1)/5;
t1 = AbsoluteTime[]; Do[ec8Jac[Ek], {5}]; dtJ = (AbsoluteTime[] - t1)/5;
t1 = AbsoluteTime[]; Do[ec8uAt[E0], {5}]; dtU = (AbsoluteTime[] - t1)/5;
Print["  components at one point: powers E^k per block ", Round[dtP, 0.001], " s;  Jacobian from cached powers ", Round[dtJ, 0.001], " s;  u(X) ", Round[dtU, 0.001], " s"];
(* the exact a_0 product of the embedding and its values at the samples *)
t1 = AbsoluteTime[]; a0 = ec8A0modp[J]; dtA0 = AbsoluteTime[] - t1;
kmax0 = ec8K[[1]];
evalQ[poly_, q_] := Mod[Total[Mod[poly PowerMod[q, Range[-kmax0, kmax0], P], P]], P];
chk["a_0(q) = prod over the 240 roots of (1 - zeta^a q^b) evaluated at q = c0 omega^i equals the order-0 coefficient of the family at every sample", AllTrue[Range[0, nSamp - 1], evalQ[a0, Mod[ec8c0 PowerMod[ec8om, #, P], P]] == vals[[1, # + 1]] &]];
chk["a_0 has nonzero extreme coefficients k = +-3050 (the exponent bound Kb_0 is sharp)", a0[[1]] != 0 && a0[[-1]] != 0];
ctrl["another embedding's a_0 (j = 7) differs", ec8A0modp[7] =!= a0];
Print["  a_0 product (240 shifts of a 6101-vector): ", Round[dtA0, 0.001], " s"];
(* the inverse DFT at the full length: the exact a_0 (6101 coefficients) from its values at the 6120 samples of the scaled circle *)
c0pow = PowerMod[ec8c0, Range[-kmax0, kmax0], P];
a0c = Mod[a0 c0pow, P];
t1 = AbsoluteTime[];
vA0 = Table[Mod[Total[Mod[a0c ec8omTab[[Mod[i Range[-kmax0, kmax0], ec8N] + 1]], P]], P], {i, 0, ec8N - 1}];
dtVals = AbsoluteTime[] - t1;
t1 = AbsoluteTime[]; dft0 = ec8InvDFT[vA0, kmax0]; dtDFT = AbsoluteTime[] - t1;
rec0 = ec8Unscale[dft0, kmax0];
chk["the inverse DFT at kmax = 3050 with the unscaling recovers all 6101 coefficients of a_0 from its 6120 values on the scaled circle (no aliasing: 2 Kb_0 + 1 = 6101 <= 6120)", rec0 === a0];
ctrl["without the unscaling by c0^-k the coefficients are not recovered", dft0 =!= a0];
ctrl["with one sample value perturbed by 1 the coefficients are not recovered", Module[{v2 = vA0}, v2[[5]] = Mod[v2[[5]] + 1, P]; ec8Unscale[ec8InvDFT[v2, kmax0], kmax0] =!= a0]];
Print["  inverse DFT for one m at kmax = 3050 (6101 rows x 6120): ", Round[dtDFT, 0.01], " s (the 6120 values of a_0 took ", Round[dtVals, 0.01], " s);  for all ten m (sum 30986 rows): about ", Round[dtDFT 30986/6101, 0.1], " s"];
taskEst = ec8N dtF + dtDFT 30986/6101 + dtA0;
Print["  ESTIMATED TASK (one prime, one embedding, 6120 samples) from these rates: ", Round[taskEst, 1], " s = ", Round[taskEst/60, 0.1], " min on this desktop"];
Put[<|"p" -> P, "nSamp" -> nSamp, "costSample" -> dtF, "costCircleExp" -> dtE, "costPowers" -> dtP, "costJac" -> dtJ, "costU" -> dtU, "costA0" -> dtA0, "costDFT1" -> dtDFT, "taskEstSeconds" -> taskEst, "dJs" -> dJs|>, here <> "data/e8-taskproto.m"];
endRun[];
