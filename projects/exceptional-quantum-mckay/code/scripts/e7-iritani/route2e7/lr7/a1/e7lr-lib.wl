(* e7lr-lib.wl -- agent a1 (E7 large radius, stage A part 1), 6 Oct 2026.  Shared definitions; read-only use of project data.
   Conventions (as Section 16 / trop-lib.wl of E6, transferred to E7):
     weights and roots in ROOT coordinates c; x_k = <alpha_k, X>; <c, X> = c . x; Cart = the Cartan matrix of the group data
     (E7: chain 1-2-3-4-5-6, node 7 on 3; trivalent node 3; arms {2,1} (A2), {4,5,6} (A3), {7} (A1));
     Q_k = e^{-x_k}; w_j = e^{<omega_j, X' - X>}; S_i(Q, w) = sum over omega in W(omega_i) of Q^{m(omega)} w^{lambda(omega)}, m = omega_i - omega
     (root coordinates), lambda = Cart . omega (Dynkin labels);  Y_i(X') = e^{<omega_i, X>} S_i(Q, w).
   GENERIC LEVI MACHINERY: an arm A = {j_1, ..., j_n} is listed from the node adjacent to the trivalent node c outwards (j_n = the end).
     Arm variables x_1 = w_{j_n}, x_i = (Q_{j_{n+2-i}} ... Q_{j_n}) w_{j_{n+1-i}}/w_{j_{n+2-i}} (i = 2..n+1, w_{j_0} := w_c);
     x_1 ... x_{n+1} = P_A w_c, P_A = prod_l Q_{j_l}^l;  w_{j_k} = (x_1 ... x_{n+1-k})/D_k, D_k = prod_{l > k} Q_{j_l}^{l-k}.
     Normalised elementary symmetric functions: sym[A, k] = e_k(x_A)/N_k (k = 1..n), N_k = prod_{l >= n+2-k} Q_{j_l}^{k-(n+1-l)}.
   For E7 the symbols are aS[1], aS[2] (arm {2,1}: a1, a2), bS[1], bS[2], bS[3] (arm {4,5,6}: b1, b2, b3), gS (arm {7}: g), W3 (= w_3);
   the arm variables ev[1..3], fv[1..4], gv[1..2]. *)

$HistoryLength = 0;
a1Dir = (Global`pkgVSP <> "/e7lr/a1");
projDir = Global`pkgVProj;

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tmL[]]);
sfE[x_] := If[x == 0, "0", ToString[ScientificForm[N[Abs[x], 3], NumberFormat -> (Row[{#1, "e", #3}] &)]]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- group data ---------------- *)
(* grp["E7"] / grp["E6"]: Cart, marks, dd, fw (rows = root coordinates of the fundamental weights), orbits, arms, node c, symbols *)
orbitOfC[cart_, v0_] := Module[{n = Length[cart]}, FixedPoint[Union[#, Flatten[Table[(# - (cart . #)[[i]] UnitVector[n, i]) & /@ #, {i, n}], 1]] &, {v0}]];
grp[name_] := grp[name] = Module[{gd, cart, marks, posR, fw, orbs, arms, dd, nn, file},
   Which[
    name === "E7",
    gd = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
    cart = "Cart" /. gd; marks = "marks" /. gd; posR = "posRoots" /. gd;
    orbs = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
    arms = {{2, 1}, {4, 5, 6}, {7}}; dd = {1, 1, 1, 2, 3, 4, 5}; nn = 48,
    name === "E6",
    gd = Global`pkgGet[projDir <> "/scripts/data/e6/e6-group-data.m"];
    cart = "Cart" /. gd; marks = "marks" /. gd; posR = "posRoots" /. gd;
    fw = Inverse[cart]; orbs = orbitOfC[cart, #] & /@ fw;
    arms = {{2, 1}, {4, 5}, {6}}; dd = {1, 1, 1, 2, 3, 4}; nn = 24];
   fw = Inverse[cart];
   <|"name" -> name, "Cart" -> cart, "marks" -> marks, "posRoots" -> posR, "fw" -> fw, "orbits" -> (Sort /@ orbs), "arms" -> arms, "c" -> 3,
     "dd" -> dd, "nn" -> nn, "rank" -> Length[cart],
     "armSyms" -> If[name === "E7", {{aS[1], aS[2]}, {bS[1], bS[2], bS[3]}, {gS}}, {{aS[1], aS[2]}, {bS[1], bS[2]}, {gS}}],
     "armVars" -> If[name === "E7", {Array[ev, 3], Array[fv, 4], Array[gv, 2]}, {Array[ev, 3], Array[fv, 3], Array[gv, 2]}]|>];

(* ---------------- Levi machinery ---------------- *)
QQ[g_] := Array[Qv, g["rank"]];
(* arm data for arm A = {j_1..j_n} *)
armP[A_] := Times @@ Table[Qv[A[[l]]]^l, {l, Length[A]}];
armD[A_, k_] := Times @@ Table[Qv[A[[l]]]^(l - k), {l, k + 1, Length[A]}];
armN[A_, k_] := Module[{n = Length[A]}, Times @@ Table[Qv[A[[l]]]^(k - (n + 1 - l)), {l, n + 2 - k, n}]];
(* w_j in terms of the Levi variables (arm variables and W3) *)
wOfLevi[g_] := Module[{rk = g["rank"], out},
   out = Table[Null, {rk}]; out[[g["c"]]] = W3;
   Do[Module[{A = g["arms"][[a]], xs = g["armVars"][[a]], n},
      n = Length[A];
      Do[out[[A[[k]]]] = (Times @@ xs[[1 ;; n + 1 - k]])/armD[A, k], {k, n}]], {a, Length[g["arms"]]}];
   out];
(* the arm variables in terms of w (definition) *)
leviOfW[g_] := Module[{rows = {}},
   Do[Module[{A = g["arms"][[a]], xs = g["armVars"][[a]], n, wj},
      n = Length[A]; wj[0] = wv[g["c"]]; Do[wj[k] = wv[A[[k]]], {k, n}];
      AppendTo[rows, xs[[1]] -> wj[n]];
      Do[AppendTo[rows, xs[[i]] -> (Times @@ Table[Qv[A[[l]]], {l, n + 2 - i, n}]) wj[n + 1 - i]/wj[n + 2 - i]], {i, 2, n + 1}]], {a, Length[g["arms"]]}];
   rows];
(* the last arm variable eliminated through the product relation *)
lastVarRule[g_] := Table[Module[{A = g["arms"][[a]], xs = g["armVars"][[a]]}, Last[xs] -> armP[A] W3/(Times @@ Most[xs])], {a, Length[g["arms"]]}];
(* one weight c of orbit i -> {Q-prefactor, W3 power, {exponent vectors per arm}, grade} *)
leviTerm[g_, i_, c_] := Module[{lam = g["Cart"] . c, m = g["fw"][[i]] - c, pref, k, exps = {}},
   pref = Times @@ (QQ[g]^m); k = lam[[g["c"]]];
   Do[Module[{A = g["arms"][[a]], n, E, mn},
      n = Length[A];
      E = Append[Table[Sum[lam[[A[[kk]]]], {kk, 1, n + 1 - ii}], {ii, 1, n}], 0];
      mn = Min[E];
      AppendTo[exps, E - mn];
      pref = pref (Times @@ Table[armD[A, kk]^(-lam[[A[[kk]]]]), {kk, n}]) armP[A]^mn;
      k = k + mn], {a, Length[g["arms"]]}];
   {pref, k, exps, m[[g["c"]]]}];
monSym[ex_List, vars_List] := Total[Times @@ (vars^#) & /@ Permutations[ex]];
elSyms[n_] := Array[el, n];
(* reduction of the monomial symmetric function m_lambda(x_1..x_{n+1}) to elementary symmetric functions el[1..n+1] (memoised), with remainder *)
symRedKeys = {};
symRed[np1_, lamSorted_] := symRed[np1, lamSorted] = Module[{xs = Array[xx, np1], m, red},
   AppendTo[symRedKeys, {np1, lamSorted}];
   m = monSym[lamSorted, xs];
   red = SymmetricReduction[m, xs, elSyms[np1]];
   red];
(* substitution of the elementary symmetric functions of arm a by the normalised symbols *)
elToSym[g_, a_] := Module[{A = g["arms"][[a]], n},
   n = Length[A];
   Join[Table[el[k] -> armN[A, k] g["armSyms"][[a, k]], {k, n}], {el[n + 1] -> armP[A] W3}]];
(* the Levi form of S_i: returns association with the form (gradeTag^grade marks the alpha_c-grade), group data, bad groups *)
leviForm[g_, i_] := Module[{tl, grp0, out = 0, bad = {}, red},
   tl = Table[Append[leviTerm[g, i, c], c], {c, g["orbits"][[i]]}];
   grp0 = GatherBy[tl, {#[[1]], #[[2]], Sort /@ #[[3]], #[[4]]} &];
   Do[Module[{g1 = First[gg], sorted, tuplesWant, tuplesHave, prodRed = 1},
      sorted = Sort /@ g1[[3]];
      tuplesWant = Sort[Tuples[Permutations /@ sorted]];
      tuplesHave = Sort[gg[[All, 3]]];
      If[tuplesHave =!= tuplesWant, AppendTo[bad, {i, g1[[1 ;; 2]], sorted, Length[gg], Length[tuplesWant]}]];
      Do[red = symRed[Length[g["armVars"][[a]]], Reverse[Sort[sorted[[a]]]]];
       If[red[[2]] =!= 0, AppendTo[bad, {i, "remainder", a, sorted[[a]]}]];
       prodRed = prodRed (red[[1]] /. elToSym[g, a]), {a, Length[g["arms"]]}];
      out += g1[[1]] W3^g1[[2]] prodRed gradeTag^g1[[4]]],
     {gg, grp0}];
   <|"form" -> Expand[out], "bad" -> bad, "nGroups" -> Length[grp0], "groupSizes" -> Sort[Length /@ grp0],
     "groups" -> Table[{gg[[1, 1]], gg[[1, 2]], Sort /@ gg[[1, 3]], gg[[1, 4]], gg[[All, 5]]}, {gg, grp0}]|>];

(* ---------------- numerics along the path ---------------- *)
xiOf[g_] := -2 Pi I g["marks"]/g["nn"];
xOf[g_, t_, p_] := SetPrecision[N[xiOf[g] + t g["dd"], p + 10], p];
