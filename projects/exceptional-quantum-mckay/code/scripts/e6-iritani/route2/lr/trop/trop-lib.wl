(* trop-lib.wl -- agent trop (Route 2, item 1): shared exact definitions for the large-radius local models of the E6 Lambda-projection.
   Conventions (fixed by the project): weights and roots in ROOT coordinates c; x_k = <alpha_k, X>; <c, X> = c . x;
   Y_i = W-orbit sums of the fundamental weights omega_i; the family F_X = {X' : Y_i(X') = Y_i(X), i != 3}, Lambda = Y_3(X) - Y_3(X') (sigma = -1).
   Large-radius variables:  E_i = e^{<omega_i, X>},  Q_k = e^{-x_k},  z_j = e^{<omega_j, X' - X>}  (so x'_k = x_k + (Cart . log z)_k).
   Then, EXACTLY, e^{<omega, X'>} = E_i Q^{m(omega)} z^{lambda(omega)}  for omega in W omega_i, with m = fw_i - c (the root coordinates of
   omega_i - omega, non-negative integers) and lambda = Cart . c (the Dynkin labels of omega); hence Y_i(X') = E_i S_i(Q, z) with
   S_i(Q, z) = sum_{omega in W omega_i} Q^m z^lambda.
   Levi variables (the Levi subgroup of the nodes != 3: A2 {1,2} x A2 {4,5} x A1 {6}):
     arm 12: e1 = z1, e2 = Q1 z2/z1, e3 = Q1 Q2 z3/z2   (e1 e2 e3 = Q1^2 Q2 z3)
     arm 45: f1 = z5, f2 = Q5 z4/z5, f3 = Q5 Q4 z3/z4   (f1 f2 f3 = Q5^2 Q4 z3)
     arm 6 : g1 = z6, g2 = Q6 z3/z6                     (g1 g2 = Q6 z3)
     node 3: Z = z3.  *)

trDir = Global`pkgSP <> "/route2/lr/trop";
e6gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"];
Cart = "Cart" /. e6gd; marks = "marks" /. e6gd; posRoots = "posRoots" /. e6gd;
fw = Inverse[Cart];                                   (* rows: root coordinates of omega_1..omega_6 *)
reflC[i_][v_] := v - (Cart . v)[[i]] UnitVector[6, i];   (* s_i on root coordinates *)
orbitOf[v0_] := FixedPoint[Union[#, Flatten[Table[reflC[i] /@ #, {i, 6}], 1]] &, {v0}];
orbs = orbitOf /@ fw;
G27 = orbs[[1]];
roots72 = Join[posRoots, -posRoots];
theta = {1, 2, 3, 2, 1, 2};
ddLR = {1, 1, 1, 2, 3, 4};
xiX = -2 Pi I marks/24;                               (* x-coordinates of xi *)
(* s_i on x'-coordinates (x'_k = <alpha_k, X'>):  x' -> x' - x'_i Cart[[All, i]] *)
reflX[i_][x_] := x - x[[i]] Cart[[All, i]];

(* ---------- symbolic orbit sums ---------- *)
QQ = Array[Qv, 6]; ZZ = Array[zv, 6];
termQz[i_, c_] := (Times @@ (QQ^(fw[[i]] - c))) (Times @@ (ZZ^(Cart . c)));
SofQz[i_] := SofQz[i] = Total[termQz[i, #] & /@ orbs[[i]]];
gradeOf[i_, c_] := (fw[[i]] - c)[[3]];

(* ---------- Levi form ---------- *)
(* one weight c of orbit i -> {Q-prefactor, Z power k, {A,B,C} (e-exponents), {A2,B2,C2} (f-exponents), {P,R} (g-exponents)} *)
leviTerm[i_, c_] := Module[{lam = Cart . c, m = fw[[i]] - c, mnE, mnF, mnG, abc, abc2, pr, pref, k},
   mnE = Min[lam[[1]] + lam[[2]], lam[[2]], 0]; abc = {lam[[1]] + lam[[2]], lam[[2]], 0} - mnE;
   mnF = Min[lam[[5]] + lam[[4]], lam[[4]], 0]; abc2 = {lam[[5]] + lam[[4]], lam[[4]], 0} - mnF;
   mnG = Min[lam[[6]], 0]; pr = {lam[[6]], 0} - mnG;
   pref = (Times @@ (QQ^m)) Qv[1]^(-lam[[2]]) Qv[5]^(-lam[[4]]) (Qv[1]^2 Qv[2])^mnE (Qv[5]^2 Qv[4])^mnF Qv[6]^mnG;
   k = lam[[3]] + mnE + mnF + mnG;
   {pref, k, abc, abc2, pr, m[[3]]}];
monSym[ex_List, vars_List] := Total[Times @@ (vars^#) & /@ Permutations[ex]];
(* S_i in Levi form: a polynomial in s1e, s2e (elementary symmetric functions of e), s1f, s2f, s1g, Zv, with sigma3(e) = Q1^2 Q2 Zv etc.
   Each W_L-orbit of weights gives prefactor x Zv^k x m_abc(e) m_abc2(f) m_pr(g); gradeTag^g marks the alpha_3-grade g = m_3. *)
leviForm[i_] := leviForm[i] = Module[{tl, grp, out = 0, bad = {}},
   tl = leviTerm[i, #] & /@ orbs[[i]];
   grp = GatherBy[tl, {#[[1]], #[[2]], Sort[#[[3]]], Sort[#[[4]]], Sort[#[[5]]], #[[6]]} &];
   Do[Module[{g1 = First[gg], nexp, se, sf, sg},
      nexp = Length[Permutations[g1[[3]]]] Length[Permutations[g1[[4]]]] Length[Permutations[g1[[5]]]];
      If[Length[gg] =!= nexp, AppendTo[bad, {i, g1, Length[gg], nexp}]];
      se = SymmetricReduction[monSym[Sort[g1[[3]]], {ev[1], ev[2], ev[3]}], {ev[1], ev[2], ev[3]}, {s1e, s2e, s3e}];
      sf = SymmetricReduction[monSym[Sort[g1[[4]]], {fv[1], fv[2], fv[3]}], {fv[1], fv[2], fv[3]}, {s1f, s2f, s3f}];
      sg = SymmetricReduction[monSym[Sort[g1[[5]]], {gv[1], gv[2]}], {gv[1], gv[2]}, {s1g, s2g}];
      If[se[[2]] =!= 0 || sf[[2]] =!= 0 || sg[[2]] =!= 0, AppendTo[bad, {i, g1, "not symmetric"}]];
      out += g1[[1]] Zv^g1[[2]] se[[1]] sf[[1]] sg[[1]] gradeTag^g1[[6]]],
     {gg, grp}];
   <|"form" -> Expand[out /. {s3e -> Qv[1]^2 Qv[2] Zv, s3f -> Qv[5]^2 Qv[4] Zv, s2g -> Qv[6] Zv}], "bad" -> bad, "nOrbitsL" -> Length[grp],
     "orbitSizes" -> Sort[Length /@ grp]|>];
(* substitution z -> Levi variables (numeric checks) *)
zOfLevi[{e1_, e2_, f1_, f2_, g1_, Z_}] := {e1, e1 e2/Qv[1], Z, f1 f2/Qv[5], f1, g1};

(* ---------- numerics at X = xi + t d ---------- *)
xOf[t_, p_] := N[xiX + t ddLR, p];
Yof[x_] := Table[Total[Exp[(# . x) & /@ orbs[[i]]]], {i, 6}];
Eof[x_] := Exp[fw . x];                                (* E_i = e^{<omega_i, X>} *)
QofX[x_] := Exp[-x];

(* the A2 discriminant of mu^3 - a mu^2 + b mu - c *)
discA2[a_, b_, c_] := a^2 b^2 - 4 b^3 - 4 a^3 c + 18 a b c - 27 c^2;

(* checks *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0trop = AbsoluteTime[];
tmTrop[] := "   [" <> ToString[Round[AbsoluteTime[] - T0trop, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmTrop[]]);
sf5[x_] := ToString[N[x, 5], InputForm];
sfE[x_] := If[x == 0, "0", ToString[ScientificForm[N[Abs[x], 3], NumberFormat -> (Row[{#1, "e", #3}] &)]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0trop, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
