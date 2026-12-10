(* b-lib-a.wl -- agent b (E7 large radius, stage B), 6 Oct 2026.  IMPLEMENTATION A of the E7 bookkeeping rules.
   State along a string: the ROOT gamma of the string (root coordinates), defined by <a_b, dX'> = <gamma, dX'_can> on the canonical chart:
     node 3 on the upper root (|w3| > |r|);
     arm {2,1}  (e1, e2, e3), e1/e2 = e^{a1}, e2/e3 = e^{a2}:  below 103 e1 ~ a1, (e2, e3) = (vL, vs) of E2&E1;  103..105 (e1, e2, e3) = (v1, v2, v3) of p1
                (= e1 and (v+, v-) of E2&E1);  above 105 (e1, e2, e3) = (t2, t0, t1) of p1 (t_k = v^(k), the top labels);
     arm {4,5,6} (f1, f2, f3, f4), f1/f2 = e^{a6}, f2/f3 = e^{a5}, f3/f4 = e^{a4}:  below 104 f1 ~ b1, f2 ~ Q6 b2/b1, (f3, f4) = (vL, vs) of E4&E5;
                104..110 (f2, f3, f4) = (v1, v2, v3) of E5&E6 (= f2 and (v+, v-) of E4&E5);  110..122 (f1, f2, f3, f4) = (v1, v4, v2, v3) of p6
                (= f1 and (t2, t0, t1) of E5&E6, since the top label t_j of E5&E6 is the bottom label v_{j+2} of p6: e^{ell_p6/3} = Q6 e^{ell_E5E6/3});
                above 122 (f1, f2, f3, f4) = (t0, t3, t1, t2) of p6 (chosen so that the gap-0 passage is the identity on the canonical labels);
     arm {7}    (g1, g2), g1/g2 = e^{a7}: (vL, vs) of p7 below 107, (v+, v-) above.
   The model one-form of gamma at a corner is sum_i c_i(gamma) dlog x_i over the corner's arm roots x_i, c the arm coefficient vector
   (c_i - c_{i+1} = <gamma, beta_i>, sum c_i = 0).  The passage values P_n[x] (form dlog x) and the relabellings rho_n are those of
   lem:E6Icorner (A1, A2) and of a2's Lemma A3.2 (A3), TRANSCRIBED HERE BY HAND (implementation B reads a2's data file instead).
   Values are Laurent polynomials in q in units of G_p kappa_p^h (points) and kappa_C^h K_C+- (node).
   $bkOpts switches single rules to plausible wrong ones (controls). *)
BAproj = Global`pkgVProj;
BAgd = Global`pkgGet[BAproj <> "/scripts/data/e7/e7-group-data.m"];
Cart = "Cart" /. BAgd; posRoots = "posRoots" /. BAgd; allRoots = Join[posRoots, -posRoots];
dimOf = AssociationThread[("irrNames" /. BAgd) -> ("dims" /. BAgd)];
al[i_] := UnitVector[7, i];
pr[a_, b_] := a . Cart . b;
sRef[b_][g_] := g - pr[g, b] b;
$bkOpts = <|"A1relabel" -> True, "A2mode" -> "true", "A3mode" -> "true", "p6bottom" -> "derived", "liftShift" -> 0, "cturnShift" -> 0,
   "uturnSwap" -> False, "transport" -> True, "startRelabel" -> True, "cturnCWsign" -> 1, "p6top" -> "canonical", "E5E6top" -> "canonical"|>;

(* ---------- arms ---------- *)
arms = <|"12" -> {al[1], al[2]}, "456" -> {al[6], al[5], al[4]}, "7" -> {al[7]}|>;
armSize = <|"12" -> 3, "456" -> 4, "7" -> 2|>;
cvec[g_, arm_] := Module[{bs = arms[arm], m = armSize[arm], d, c},
   d = pr[g, #] & /@ bs; c = Table[Sum[d[[j]], {j, i, m - 1}], {i, m}]; c - Total[c]/m];
fromC[g_, arm_, cn_] := Module[{bs = arms[arm], m = armSize[arm], dNew, dOld, Csub, x},
   dNew = Table[cn[[i]] - cn[[i + 1]], {i, m - 1}]; dOld = pr[g, #] & /@ bs;
   Csub = Table[pr[bs[[i]], bs[[j]]], {i, m - 1}, {j, m - 1}];
   x = LinearSolve[Csub, dNew - dOld]; g + x . bs];

(* ---------- corners: arm, positions of the corner's roots in the arm, model, canonical bottom labels B and top labels T ---------- *)
cornerData[] := <|
   "E2&E1" -> <|"arm" -> "12", "idx" -> {2, 3}, "model" -> "A1", "B" -> {"vL", "vs"}, "T" -> {"vp", "vm"}, "beta" -> al[2]|>,
   "p1" -> <|"arm" -> "12", "idx" -> {1, 2, 3}, "model" -> "A2", "B" -> {"v1", "v2", "v3"}, "T" -> {"t2", "t0", "t1"}, "beta" -> al[1]|>,
   "E4&E5" -> <|"arm" -> "456", "idx" -> {3, 4}, "model" -> "A1", "B" -> {"vL", "vs"}, "T" -> {"vp", "vm"}, "beta" -> al[4]|>,
   "E5&E6" -> <|"arm" -> "456", "idx" -> {2, 3, 4}, "model" -> "A2", "B" -> {"v1", "v2", "v3"},
     "T" -> If[$bkOpts["E5E6top"] === "canonical", {"t2", "t0", "t1"}, {"t0", "t1", "t2"}], "beta" -> al[5]|>,
   "p6" -> <|"arm" -> "456", "idx" -> {1, 2, 3, 4}, "model" -> "A3",
     "B" -> Which[$bkOpts["p6bottom"] === "derived" && $bkOpts["E5E6top"] === "canonical", {"v1", "v4", "v2", "v3"},
       $bkOpts["p6bottom"] === "derived", {"v1", "v2", "v3", "v4"},      (* with the E5&E6 top chart (t0, t1, t2): t_j = v_{j+2} gives (v1, v2, v3, v4) *)
       True, {"v1", "v2", "v3", "v4"}],                                  (* control: the naive identification v_i <-> f_i *)
     "T" -> If[$bkOpts["p6top"] === "canonical", {"t0", "t3", "t1", "t2"}, {"t0", "t1", "t2", "t3"}], "beta" -> al[6]|>,
   "p7" -> <|"arm" -> "7", "idx" -> {1, 2}, "model" -> "A1", "B" -> {"vL", "vs"}, "T" -> {"vp", "vm"}, "beta" -> al[7]|>|>;
pointCols = {"E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"};               (* the column order of A^{-1}_pred (ptNames of e7lg-k2.m) *)

(* ---------- model data (by hand: lem:E6Icorner (b), (c); a2 Lemma A3.2 (b), (c)) ---------- *)
P0[m_, x_] := Switch[m,
   "A1", Switch[x, "vL", -1, "vs", 1],                                  (* form dlog v alone; dlog(v/(1-v)) on vL gives -2 *)
   "A2", Switch[x, "v1", -(1 + q^2), "v2", q^2, "v3", 1],
   "A3", Switch[x, "v1", -(q^2 + 1 + q^-2), "v2", q^2, "v3", 1, "v4", q^-2]];
lab3[j_] := "v" <> ToString[j + 2];                                       (* A3 small label v_{j+2}, j = 0, 1, 2 *)
jOf3[x_] := ToExpression[StringDrop[x, 1]] - 2;
Pn[m_, n_, x_] := Module[{nn = n + $bkOpts["liftShift"]}, q^(2 nn) Switch[m,
     "A1", P0[m, x],
     "A2", Switch[x, "v1", P0[m, "v1"], "v2", P0[m, If[EvenQ[n] || $bkOpts["A2mode"] =!= "true", "v2", "v3"]], "v3", P0[m, If[EvenQ[n] || $bkOpts["A2mode"] =!= "true", "v3", "v2"]]],
     "A3", If[x === "v1", P0[m, "v1"], P0[m, lab3[Mod[jOf3[x] + If[$bkOpts["A3mode"] === "true", n, 0], 3]]]]]];
tlab[k_] := "t" <> ToString[k];
rho[m_, n0_, x_] := Module[{n = n0},
   Switch[m,
    "A1", If[EvenQ[n] || ! $bkOpts["A1relabel"], Switch[x, "vL", "vp", "vs", "vm"], Switch[x, "vL", "vm", "vs", "vp"]],
    "A2", (If[$bkOpts["A2mode"] =!= "true", n = 0]; Switch[x, "v1", tlab[Mod[2 - n, 3]], "v2", tlab[Mod[If[EvenQ[n], -n, 1 - n], 3]], "v3", tlab[Mod[If[EvenQ[n], 1 - n, -n], 3]]]),
    "A3", (If[$bkOpts["A3mode"] =!= "true", n = 0]; If[x === "v1", tlab[Mod[-n, 4]], tlab[Mod[Mod[jOf3[x] + n, 3] + 1 - n, 4]]])]];

(* ---------- passages (rules (a1)-(a3) and the A3 analogue) ---------- *)
permIndex[cr_, n_] := Table[First[FirstPosition[cr["T"], rho[cr["model"], n, cr["B"][[i]]]]], {i, Length[cr["idx"]]}];
passUp[p_, n_, g_] := Module[{cr = cornerData[][p], c, cs, val, cn, pi},
   c = cvec[g, cr["arm"]]; cs = c[[cr["idx"]]];
   val = Sum[cs[[i]] Pn[cr["model"], n, cr["B"][[i]]], {i, Length[cs]}];
   pi = permIndex[cr, n]; cn = c;
   Do[cn[[cr["idx"][[pi[[i]]]]]] = cs[[i]], {i, Length[cs]}];
   {Expand[val], If[$bkOpts["transport"], fromC[g, cr["arm"], cn], g]}];
passDown[p_, n_, gTop_] := Module[{cr = cornerData[][p], ct, c0, pi, g0, up},
   ct = cvec[gTop, cr["arm"]]; c0 = ct; pi = permIndex[cr, n];
   Do[c0[[cr["idx"][[i]]]] = ct[[cr["idx"][[pi[[i]]]]]], {i, Length[cr["idx"]]}];
   g0 = If[$bkOpts["transport"], fromC[gTop, cr["arm"], c0], gTop];
   up = passUp[p, n, g0];
   If[$bkOpts["transport"] && up[[2]] =!= gTop, Throw[{"passDown is not the inverse of passUp", p, n, gTop}]];
   {-up[[1]], g0}];
(* ---------- the C-turn (rule (a4)); sideSign = the side of the vertex (+1 counterclockwise, -1 clockwise) ---------- *)
cturn[k_, g_, side_] := {If[side === -1, $bkOpts["cturnCWsign"], 1] (-pr[g, al[3]]) q^(2 (k + $bkOpts["cturnShift"])), sRef[al[3]][g]};
(* ---------- starts (rule (a5)); returns {unit, value, gamma after} ---------- *)
armRootFromPair[arm_, a_, b_, eps_] := fromC[ConstantArray[0, 7], arm, eps (UnitVector[armSize[arm], a] - UnitVector[armSize[arm], b])];
startEv[p_, k_, dir_, eps_] := Module[{cr, posOf, va, vb, a, b},
   Which[
    p === "C+", {"KCp", eps q^(2 k), eps al[3]},
    p === "C-", {"KCm", eps q^(2 k), eps al[3]},
    True,
    cr = cornerData[][p];
    posOf[lbl_, lst_] := cr["idx"][[First[FirstPosition[lst, lbl]]]];
    Switch[{cr["model"], dir},
     {"A1", "out"}, {p, eps q^(2 k) (q^2 - 1), If[OddQ[k] && $bkOpts["startRelabel"], sRef[cr["beta"]][eps cr["beta"]], eps cr["beta"]]},
     {"A1", "in"}, {p, eps q^(2 k) (q^2 + 1), eps cr["beta"]},
     {"A2", "out"}, ({va, vb} = If[$bkOpts["startRelabel"], {tlab[Mod[-k, 3]], tlab[Mod[2 - k, 3]]}, {"t0", "t2"}];
       {p, eps q^(2 k) (q^2 - q^-2), armRootFromPair[cr["arm"], posOf[va, cr["T"]], posOf[vb, cr["T"]], eps]}),
     {"A2", "in"}, ({va, vb} = {"v1", If[EvenQ[k] || ! $bkOpts["startRelabel"], "v2", "v3"]};
       {p, eps q^(2 k) (q^2 + 1 + q^-2), armRootFromPair[cr["arm"], posOf[va, cr["B"]], posOf[vb, cr["B"]], eps]}),
     {"A3", "out"}, ({va, vb} = If[$bkOpts["startRelabel"], {tlab[Mod[-k, 4]], tlab[Mod[3 - k, 4]]}, {"t0", "t3"}];
       {p, eps q^(2 k) (q^4 - q^-2), armRootFromPair[cr["arm"], posOf[va, cr["T"]], posOf[vb, cr["T"]], eps]}),
     {"A3", "in"}, ({va, vb} = {"v1", If[$bkOpts["startRelabel"], lab3[Mod[2 - k, 3]], "v4"]};
       {p, eps q^(2 k) (q^4 + q^2 + 1 + q^-2), armRootFromPair[cr["arm"], posOf[va, cr["B"]], posOf[vb, cr["B"]], eps]})]]];

(* ---------- one string: the skeleton of b-geom.wls -> events, the row, the final root ---------- *)
gapsAt[model_, k_] := If[model === "A2", {k, k - 1}, {k + 1, k}];      (* {gap above, gap below} the obstacle of local lift k *)
runString[sk_, eps_] := Catch[Module[{acc, g, ev = {}, st, u, v, cr, above, below, doPass, verts = sk["verts"], edges = sk["edges"]},
    acc = Association[Join[Table[p -> 0, {p, pointCols}], {"KCp" -> 0, "KCm" -> 0}]];
    doPass[p_, n_, d_, tag_] := Module[{r = If[d === 1, passUp[p, n, g], passDown[p, n, g]]},
      If[! MemberQ[allRoots, r[[2]]], Throw[{"not a root", p, n, r[[2]]}]];
      AppendTo[ev, {tag, p, n, If[d === 1, "up", "down"], g, r[[1]], r[[2]]}]; acc[p] += r[[1]]; g = r[[2]]];
    st = sk["start"];
    u = startEv[st["corner"], st["k"], st["dir"], eps];
    acc[u[[1]]] += u[[2]]; g = u[[3]];
    If[! MemberQ[allRoots, g], Throw[{"start root is not a root", st, g}]];
    AppendTo[ev, {"start(" <> st["dir"] <> ")", st["corner"], st["k"], u[[1]], eps, Expand[u[[2]]], g}];
    Do[
     Do[doPass[c[[2]], c[[3]], edges[[i, 1]], "cross"], {c, edges[[i, 2]]}];
     If[i <= Length[verts],
      v = verts[[i]];
      If[v["type"] === "Cturn",
       Module[{r = cturn[v["k"], g, v["side"]]}, AppendTo[ev, {"Cturn" <> If[v["side"] === -1, "(cw)", ""], "C", v["k"], "KCp", g, Expand[r[[1]]], r[[2]]}];
        acc["KCp"] += r[[1]]; g = r[[2]]],
       cr = cornerData[][v["corner"]]; {above, below} = gapsAt[cr["model"], v["k"]];
       If[$bkOpts["uturnSwap"], {above, below} = {below, above}];
       Which[
        v["dIn"] === 1 && v["dOut"] === -1, If[v["side"] === -1, doPass[v["corner"], above, 1, "Uturn"]; doPass[v["corner"], below, -1, "Uturn"],
         doPass[v["corner"], below, 1, "Uturn"]; doPass[v["corner"], above, -1, "Uturn"]],
        v["dIn"] === -1 && v["dOut"] === 1, If[v["side"] === 1, doPass[v["corner"], above, -1, "Uturn"]; doPass[v["corner"], below, 1, "Uturn"],
         doPass[v["corner"], below, -1, "Uturn"]; doPass[v["corner"], above, 1, "Uturn"]],
        v["dIn"] === 1 && v["dOut"] === 1, doPass[v["corner"], If[v["side"] === 1, below, above], 1, "pass"],
        v["dIn"] === -1 && v["dOut"] === -1, doPass[v["corner"], If[v["side"] === 1, above, below], -1, "pass"]]]],
     {i, Length[edges]}];
    <|"acc" -> Map[Expand, acc], "events" -> ev, "gEnd" -> g|>]];
(* the row of the label: C_{b,p} (p in pointCols), c+, c-, W = -(c+ + c-), R = 2 i c- *)
rowOf[r_] := Expand[Join[Table[r["acc"][p], {p, pointCols}], {r["acc"]["KCp"], r["acc"]["KCm"], -(r["acc"]["KCp"] + r["acc"]["KCm"]), 2 I r["acc"]["KCm"]}]];
