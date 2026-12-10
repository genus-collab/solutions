(* loc-lib.wl -- agent local (item 5, local error bounds).  Shared definitions.
   The exact Levi form of agent trop (trop-levi.m; proved = S_i symbolically by agent verify, v-trop T1) is rewritten in the
   NORMALISED base variables
       A1 = s1e,  A2 = s2e/Q1,  B1 = s1f,  B2 = s2f/Q5,  G1 = s1g,  Z = z3,
   (s3e = Q1^2 Q2 Z, s3f = Q5^2 Q4 Z, s2g = Q6 Z substituted), so that Y_i(X')/E_i = S_i = (grade-0 part) + R_i with
   grade-0 parts A1, A2, Z, B2, B1, G1 for i = 1..6.  Everything here is exact algebra; numerics are in the scripts. *)

locDir = Global`pkgSP <> "/route2/lr5/local";
trDirL = Global`pkgSP <> "/route2/lr/trop";

(* ---------- checks ---------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0loc = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0loc, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmL[]]);
sfE[x_] := If[x == 0, "0", Module[{m = MantissaExponent[N[Abs[x], 20]]}, ToString[NumberForm[10 m[[1]], {3, 2}]] <> "e" <> ToString[m[[2]] - 1]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0loc, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------- the Levi form in normalised variables ---------- *)
levData = Global`pkgGet[trDirL <> "/data/trop-levi.m"];
leviRaw = levData["leviForm"];
normRules = {s1e -> A1, s2e -> Qv[1] A2, s1f -> B1, s2f -> Qv[5] B2, s1g -> G1};
leviN = Expand[leviRaw /. normRules /. gradeTag -> 1];
grade0 = {A1, A2, Zv, B2, B1, G1};
Rpart = Expand[leviN - grade0];                    (* R_i = S_i - grade-0 part *)
baseVars = {A1, A2, B1, B2, G1};
ddLoc = {1, 1, 1, 2, 3, 4};                        (* |Q_k| = delta^dd_k along d *)
(* the terms of a polynomial in (A1,A2,B1,B2,G1,Zv, Qv[1..6]) as {coef, uDeg (list), kZ, qExp (list)} *)
(* (CoefficientRules cannot be used: the Z-exponents are negative) *)
termList[p_] := Module[{vars = Join[baseVars, {Zv}, Array[Qv, 6]], e = Expand[p], ts},
   ts = Which[e === 0, {}, Head[e] === Plus, List @@ e, True, {e}];
   Map[Function[tm, Module[{ex = Exponent[tm, #] & /@ vars}, {tm /. Thread[vars -> 1], ex[[1 ;; 5]], ex[[6]], ex[[7 ;; 12]]}]], ts]];
(* the value at X' = X (z = 1): the normalised base variables at z = 1 *)
uAtOne = {1 + Qv[1] + Qv[1] Qv[2], 1 + Qv[2] + Qv[1] Qv[2], 1 + Qv[5] + Qv[5] Qv[4], 1 + Qv[4] + Qv[4] Qv[5], 1 + Qv[6]};   (* A1, A2, B1, B2, G1 *)
sigmaSym = Expand[leviN /. Thread[baseVars -> uAtOne] /. Zv -> 1];      (* sigma_i = S_i(Q, z = 1) *)
