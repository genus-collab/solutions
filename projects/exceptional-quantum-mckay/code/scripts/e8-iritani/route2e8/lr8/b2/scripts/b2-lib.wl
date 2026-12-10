(* b2-lib.wl -- agent b2 of lr8 (E8 large radius, stage B, SECOND independent implementation), 15 Oct 2026.
   The bookkeeping engine for E8, written from the rules (HAND); no code of E7's b-lib-a.wl, b-book-b.wls or v-book.wl is used.
   STATE along a string: the root gamma (root coordinates, project labelling: chain 1-..-7, node 8 on 3) with <a_b, dX'> = <gamma, dX'_can>
   on the CANONICAL CHART (REPORT section 2):
     node 3: the upper root (|w3| > |r|);
     cubic arm (e1, e2, e3), e1/e2 = e^{a1}, e2/e3 = e^{a2}:  L < 200 (e2, e3) = (vL, vs) of E2&E1;  200 < L < 204 (e1, e2, e3) = (v1, v2, v3) of p1
        (I1: v+, v- of E2&E1 = v2, v3 of p1);  L > 204 (e1, e2, e3) = (t2, t0, t1) of p1;
     quintic arm (f1, .., f5), f1/f2 = e^{a7}, f2/f3 = e^{a6}, f3/f4 = e^{a5}, f4/f5 = e^{a4}:
        L < 201 (f4, f5) = (vL, vs) of E4&E5;  201 < L < 203 (f3, f4, f5) = (v1, v2, v3) of E5&E6 (I2: v+, v- of E4&E5 = v2, v3 of E5&E6);
        203 < L < 206 (f2, f3, f4, f5) = (v1, v4, v2, v3) of E6&E7 (= f2 and the tops (t2, t0, t1) of E5&E6; I3: t_k of E5&E6 = v_{k+2} of E6&E7);
        206 < L < 210 (f1, .., f5) = (v1, v2, v5, v3, v4) of p7 (= f1 and the tops (t0, t3, t1, t2) of E6&E7; I4: t_k of E6&E7 = v_{k+2} of p7);
        L > 210 (f1, .., f5) = (t4, t0, t3, t1, t2) of p7 (the gap-0 passage is the identity on the canonical labels);
     arm {8} (g1, g2), g1/g2 = e^{a8}: (vL, vs) of p8 below 202, (v+, v-) above.
   ARM COEFFICIENTS: for an arm with simple roots beta_1..beta_{m-1} (x_i/x_{i+1} = e^{beta_i}) the coefficient vector c (eps-coordinates of the
   projection of gamma to the arm's A_{m-1}: c_i - c_{i+1} = <gamma, beta_i>, sum c = 0); the model one-form at a corner is sum_i c_i dlog x_i over
   the corner's positions.  A permutation of the arm variables (an element of the arm's Weyl group S_m) acts by c -> c', and
   gamma' = gamma + sum_{i<m} (D_1 + .. + D_i) beta_i, D = c' - c (closed form; the A_{m-1} Cartan matrix inverts the differences).
   MODEL DATA (transcribed by hand from lem:E6Icorner (A1, A2), E7's Lemma A3.2 (A3) and a2's Lemma A4 (A4); checked against a2's file in
   b2-book.wls): values P_n[label] in units of G_p kappa_p^h, and the top label rho_n[label] reached along the passage in the gap n.
   $b2opt switches single rules to plausible wrong ones (controls). *)
b2P = Global`pkgVProj;
b2gd = Global`pkgGet[b2P <> "/scripts/data/e8/e8-group-data.m"];
Cart = "Cart" /. b2gd; posR = "posRoots" /. b2gd; allR = Join[posR, -posR]; dimsE8 = "dims" /. b2gd;
al[i_] := UnitVector[8, i];
pr[a_, b_] := a . Cart . b;
refl[b_][g_] := g - pr[g, b] b;
$b2opt0 = <|"A1odd" -> True, "A2gap" -> True, "A3gap" -> True, "A4gap" -> True, "A4sheet" -> True, "E6E7B" -> "canonical", "p7B" -> "canonical",
    "E5E6T" -> "canonical", "E6E7T" -> "canonical", "p7T" -> "canonical", "p1T" -> "canonical",
    "liftShift" -> 0, "cShift" -> 0, "uSwapU" -> False, "uSwapP" -> False, "uLift" -> 0, "transport" -> True, "startRelabel" -> True, "A4inVb" -> "true"|>;
$b2opt = $b2opt0;

armRoots = <|"cub" -> {al[1], al[2]}, "qui" -> {al[7], al[6], al[5], al[4]}, "oct" -> {al[8]}|>;
armC[g_, arm_] := Module[{bs = armRoots[arm], m, d, c1},
   m = Length[bs] + 1; d = pr[g, #] & /@ bs;
   c1 = Sum[(m - k) d[[k]], {k, m - 1}]/m;
   FoldList[#1 - #2 &, c1, d]];
armSet[g_, arm_, cNew_] := Module[{bs = armRoots[arm], D, S},
   D = cNew - armC[g, arm]; S = Accumulate[D];
   g + Sum[S[[i]] bs[[i]], {i, Length[bs]}]];

(* corners: arm, the positions of the corner in its arm, model, canonical bottom chart B and top chart T (labels by position) *)
tL[k_] := "t" <> ToString[k]; vL[j_] := "v" <> ToString[j];
cornerTab[] := cTabMemo[$b2opt];
cTabMemo[o_] := cTabMemo[o] = buildCornerTab[];
buildCornerTab[] := <|
   "E2&E1" -> <|"arm" -> "cub", "idx" -> {2, 3}, "model" -> "A1", "B" -> {"vL", "vs"}, "T" -> {"vp", "vm"}, "beta" -> al[2]|>,
   "p1" -> <|"arm" -> "cub", "idx" -> {1, 2, 3}, "model" -> "A2", "B" -> {"v1", "v2", "v3"},
     "T" -> If[$b2opt["p1T"] === "canonical", {"t2", "t0", "t1"}, {"t0", "t1", "t2"}], "beta" -> al[1]|>,
   "E4&E5" -> <|"arm" -> "qui", "idx" -> {4, 5}, "model" -> "A1", "B" -> {"vL", "vs"}, "T" -> {"vp", "vm"}, "beta" -> al[4]|>,
   "E5&E6" -> <|"arm" -> "qui", "idx" -> {3, 4, 5}, "model" -> "A2", "B" -> {"v1", "v2", "v3"},
     "T" -> If[$b2opt["E5E6T"] === "canonical", {"t2", "t0", "t1"}, {"t0", "t1", "t2"}], "beta" -> al[5]|>,
   "E6&E7" -> <|"arm" -> "qui", "idx" -> {2, 3, 4, 5}, "model" -> "A3",
     "B" -> Which[$b2opt["E6E7B"] === "naive", {"v1", "v2", "v3", "v4"},
       True, Join[{"v1"}, vL[ToExpression[StringDrop[#, 1]] + 2] & /@ cornerTabT["E5&E6"]]],     (* I3: t_k of E5&E6 = v_{k+2} *)
     "T" -> cornerTabT["E6&E7"], "beta" -> al[6]|>,
   "p7" -> <|"arm" -> "qui", "idx" -> {1, 2, 3, 4, 5}, "model" -> "A4",
     "B" -> Which[$b2opt["p7B"] === "naive", {"v1", "v2", "v3", "v4", "v5"},
       True, Join[{"v1"}, vL[ToExpression[StringDrop[#, 1]] + 2] & /@ cornerTabT["E6&E7"]]],     (* I4: t_k of E6&E7 = v_{k+2} *)
     "T" -> cornerTabT["p7"], "beta" -> al[7]|>,
   "p8" -> <|"arm" -> "oct", "idx" -> {1, 2}, "model" -> "A1", "B" -> {"vL", "vs"}, "T" -> {"vp", "vm"}, "beta" -> al[8]|>|>;
(* top charts: "canonical" = the image of the bottom chart under the gap-0 relabelling (gap-0 passage = identity on the positions);
   "alt" = another convention (B5: must leave every row unchanged) *)
cornerTabT[c_] := Switch[c,
   "E5&E6", If[$b2opt["E5E6T"] === "canonical", {"t2", "t0", "t1"}, {"t0", "t1", "t2"}],
   "E6&E7", If[$b2opt["E6E7T"] === "canonical", rhoTop["A3", 0, #] & /@ e6e7B[], {"t0", "t1", "t2", "t3"}],
   "p7", If[$b2opt["p7T"] === "canonical", rhoTop["A4", 0, #] & /@ p7B[], {"t0", "t1", "t2", "t3", "t4"}]];
e6e7B[] := If[$b2opt["E6E7B"] === "naive", {"v1", "v2", "v3", "v4"}, Join[{"v1"}, vL[ToExpression[StringDrop[#, 1]] + 2] & /@ cornerTabT["E5&E6"]]];
p7B[] := If[$b2opt["p7B"] === "naive", {"v1", "v2", "v3", "v4", "v5"}, Join[{"v1"}, vL[ToExpression[StringDrop[#, 1]] + 2] & /@ cornerTabT["E6&E7"]]];
ptCols = {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};       (* ptNames of e8lg-k2.m *)

(* ---------- model values P_n[label] (units G_p) and relabellings rho_n[label] (top label) ---------- *)
jS[x_] := ToExpression[StringDrop[x, 1]] - 2;          (* small label v_{j+2} -> j *)
Pval[m_, n_, x_] := Switch[m,
   "A1", q^(2 n) Switch[x, "vL", -1, "vs", 1],
   "A2", q^(2 n) Switch[x, "v1", -(1 + q^2), "v2", If[EvenQ[n], q^2, 1], "v3", If[EvenQ[n], 1, q^2]],
   "A3", If[x === "v1", -q^(2 n) (q^2 + 1 + q^-2), q^(2 n + 2 - 2 Mod[jS[x] + n, 3])],
   "A4", If[x === "v1", -q^(2 n) (q^4 + q^2 + 1 + q^-2), q^(2 n + 4 - 2 Mod[jS[x] + If[$b2opt["A4sheet"], n, 0], 4])]];
rhoTop[m_, n0_, x_] := Module[{n = n0},
   Switch[m,
    "A1", If[EvenQ[n] || ! $b2opt["A1odd"], Switch[x, "vL", "vp", "vs", "vm"], Switch[x, "vL", "vm", "vs", "vp"]],
    "A2", (If[! $b2opt["A2gap"], n = 0];
      Switch[x, "v1", tL[Mod[2 - n, 3]], "v2", tL[Mod[If[EvenQ[n], -n, 1 - n], 3]], "v3", tL[Mod[If[EvenQ[n], 1 - n, -n], 3]]]),
    "A3", (If[! $b2opt["A3gap"], n = 0]; If[x === "v1", tL[Mod[-n, 4]], tL[Mod[Mod[jS[x] + n, 3] + 1 - n, 4]]]),
    "A4", (If[! $b2opt["A4gap"], n = 0]; If[x === "v1", tL[Mod[-n - 1, 5]], tL[Mod[Mod[jS[x] + n, 4] - n, 5]]])]];

(* ---------- passages: rules (a1)-(a3) ---------- *)
perm[cd_, n_] := Table[First[FirstPosition[cd["T"], rhoTop[cd["model"], n, cd["B"][[i]]]]], {i, Length[cd["idx"]]}];
up[p_, n0_, g_] := Module[{cd = cornerTab[][p], n = n0 + $b2opt["liftShift"], c, cs, val, pm, cn},
   c = armC[g, cd["arm"]]; cs = c[[cd["idx"]]];
   val = Sum[cs[[i]] Pval[cd["model"], n, cd["B"][[i]]], {i, Length[cs]}];
   pm = perm[cd, n]; cn = c;
   Do[cn[[cd["idx"][[pm[[i]]]]]] = cs[[i]], {i, Length[cs]}];
   {Expand[val], If[$b2opt["transport"], armSet[g, cd["arm"], cn], g]}];
down[p_, n0_, gT_] := Module[{cd = cornerTab[][p], n = n0 + $b2opt["liftShift"], c, c0, pm, g0, u},
   c = armC[gT, cd["arm"]]; pm = perm[cd, n]; c0 = c;
   Do[c0[[cd["idx"][[i]]]] = c[[cd["idx"][[pm[[i]]]]]], {i, Length[cd["idx"]]}];
   g0 = If[$b2opt["transport"], armSet[gT, cd["arm"], c0], gT];
   u = up[p, n0, g0];
   If[u[[2]] =!= gT, Throw[{"down is not the inverse of up", p, n0, gT}]];
   {-u[[1]], g0}];
(* ---------- the C-turn, rule (a4) ---------- *)
cturn[k_, g_] := {-pr[g, al[3]] q^(2 (k + $b2opt["cShift"])), refl[al[3]][g]};
(* ---------- the start, rule (a5): {unit, value, root after} ---------- *)
rootOfRatio[arm_, ia_, ib_, eps_] := Module[{m = Length[armRoots[arm]] + 1, c},   (* the root x with e^x = x_ia/x_ib on the arm *)
   c = ConstantArray[0, m]; c[[ia]] += eps; c[[ib]] -= eps; armSet[ConstantArray[0, 8], arm, c]];
startEv[p_, k_, dir_, eps_] := Module[{cd, pa, va, vb},
   Which[p === "C+", {"KCp", eps q^(2 k), eps al[3]}, p === "C-", {"KCm", eps q^(2 k), eps al[3]},
    True,
    cd = cornerTab[][p]; pa[l_, lst_] := cd["idx"][[First[FirstPosition[lst, l]]]];
    Switch[{cd["model"], dir},
     {"A1", "out"}, {p, eps q^(2 k) (q^2 - 1), If[OddQ[k] && $b2opt["startRelabel"], refl[cd["beta"]][eps cd["beta"]], eps cd["beta"]]},
     {"A1", "in"}, {p, eps q^(2 k) (q^2 + 1), eps cd["beta"]},
     {"A2", "out"}, ({va, vb} = If[$b2opt["startRelabel"], {tL[Mod[-k, 3]], tL[Mod[2 - k, 3]]}, {"t0", "t2"}];
       {p, eps q^(2 k) (q^2 - q^-2), rootOfRatio[cd["arm"], pa[va, cd["T"]], pa[vb, cd["T"]], eps]}),
     {"A2", "in"}, ({va, vb} = {"v1", If[EvenQ[k] || ! $b2opt["startRelabel"], "v2", "v3"]};
       {p, eps q^(2 k) (q^2 + 1 + q^-2), rootOfRatio[cd["arm"], pa[va, cd["B"]], pa[vb, cd["B"]], eps]}),
     {"A3", "out"}, ({va, vb} = If[$b2opt["startRelabel"], {tL[Mod[-k, 4]], tL[Mod[3 - k, 4]]}, {"t0", "t3"}];
       {p, eps q^(2 k) (q^4 - q^-2), rootOfRatio[cd["arm"], pa[va, cd["T"]], pa[vb, cd["T"]], eps]}),
     {"A3", "in"}, ({va, vb} = {"v1", If[$b2opt["startRelabel"], vL[Mod[2 - k, 3] + 2], "v4"]};
       {p, eps q^(2 k) (q^4 + q^2 + 1 + q^-2), rootOfRatio[cd["arm"], pa[va, cd["B"]], pa[vb, cd["B"]], eps]}),
     {"A4", "out"}, ({va, vb} = If[$b2opt["startRelabel"], {tL[Mod[-k, 5]], tL[Mod[4 - k, 5]]}, {"t0", "t4"}];
       {p, eps q^(2 k) (q^4 - q^-4), rootOfRatio[cd["arm"], pa[va, cd["T"]], pa[vb, cd["T"]], eps]}),
     {"A4", "in"}, ({va, vb} = {"v1", Which[$b2opt["A4inVb"] === "wrong", vL[Mod[1 - k, 4] + 2], $b2opt["startRelabel"], vL[Mod[-k, 4] + 2], True, "v2"]};
       {p, eps q^(2 k) (q^4 + q^2 + 1 + q^-2 + q^-4), rootOfRatio[cd["arm"], pa[va, cd["B"]], pa[vb, cd["B"]], eps]})]]];

(* ---------- one string: skeleton -> events, accumulated values, final root ---------- *)
gapsAround[m_, k_] := If[MemberQ[{"A2", "A4"}, m], {k, k - 1}, {k + 1, k}];      (* {gap above, gap below} the obstacle of local lift k *)
runStr[sk_, eps_] := Catch[Module[{acc, g, ev = {}, st, u, cd, ab, be, pass, verts = sk["verts"], edges = sk["edges"]},
    acc = Association[Join[Thread[ptCols -> 0], {"KCp" -> 0, "KCm" -> 0}]];
    pass[p_, n_, d_, tag_, vid_] := Module[{r = If[d === 1, up[p, n, g], down[p, n, g]]},
      If[! MemberQ[allR, r[[2]]], Throw[{"not a root", p, n, r[[2]]}]];
      AppendTo[ev, <|"type" -> tag, "corner" -> p, "n" -> n, "dir" -> If[d === 1, "up", "down"], "vertex" -> vid, "before" -> g, "value" -> r[[1]],
         "unit" -> p, "after" -> r[[2]]|>];
      acc[p] += r[[1]]; g = r[[2]]];
    st = sk["start"]; u = startEv[st["corner"], st["k"], st["dir"], eps];
    acc[u[[1]]] += u[[2]]; g = u[[3]];
    If[! MemberQ[allR, g], Throw[{"start root not a root", st, g}]];
    AppendTo[ev, <|"type" -> "start(" <> st["dir"] <> ")", "corner" -> st["corner"], "n" -> st["k"], "dir" -> "", "vertex" -> st["id"], "before" -> None,
       "value" -> Expand[u[[2]]], "unit" -> u[[1]], "after" -> g|>];
    Do[
     Do[pass[c[[2]], c[[3]], edges[[i, 1]], "crossing", None], {c, edges[[i, 2]]}];
     If[i <= Length[verts],
      With[{v = verts[[i]]},
       If[v["type"] === "Cturn",
        Module[{r = cturn[v["k"], g]}, AppendTo[ev, <|"type" -> "Cturn", "corner" -> "C", "n" -> v["k"], "dir" -> "", "vertex" -> v["id"], "before" -> g,
            "value" -> Expand[r[[1]]], "unit" -> "KCp", "after" -> r[[2]]|>]; acc["KCp"] += r[[1]]; g = r[[2]]],
        cd = cornerTab[][v["corner"]]; {ab, be} = gapsAround[cd["model"], v["k"]];
        (* fix round M2 (r2, 15 Oct 2026): r1 had one switch "uSwap" that exchanged the two gaps at the U-turns AND at the passes
           (LR8/v-book/REPORT.txt M2).  Split: "uSwapU" exchanges them at the U-turns only (dIn = -dOut), "uSwapP" at the passes only (dIn = dOut).
           The U-turn-only exchange is an exact symmetry (fix run 1: 0 of 81 entries change), so the U-turn rule gets its own wrong variant:
           "uLift" shifts both gaps of every U-turn by that many lifts. *)
        If[(v["dIn"] === -v["dOut"] && $b2opt["uSwapU"]) || (v["dIn"] === v["dOut"] && $b2opt["uSwapP"]), {ab, be} = {be, ab}];
        If[v["dIn"] === -v["dOut"], {ab, be} = {ab, be} + $b2opt["uLift"]];
        Which[
         v["dIn"] === 1 && v["dOut"] === -1,     (* coming up, going down: side +1 -> below then above; side -1 -> above then below *)
          If[v["side"] === 1, pass[v["corner"], be, 1, "Uturn", v["id"]]; pass[v["corner"], ab, -1, "Uturn", v["id"]],
           pass[v["corner"], ab, 1, "Uturn", v["id"]]; pass[v["corner"], be, -1, "Uturn", v["id"]]],
         v["dIn"] === -1 && v["dOut"] === 1,     (* coming down, going up: side +1 -> above then below; side -1 -> below then above *)
          If[v["side"] === 1, pass[v["corner"], ab, -1, "Uturn", v["id"]]; pass[v["corner"], be, 1, "Uturn", v["id"]],
           pass[v["corner"], be, -1, "Uturn", v["id"]]; pass[v["corner"], ab, 1, "Uturn", v["id"]]],
         v["dIn"] === 1 && v["dOut"] === 1, pass[v["corner"], If[v["side"] === 1, be, ab], 1, "pass", v["id"]],
         v["dIn"] === -1 && v["dOut"] === -1, pass[v["corner"], If[v["side"] === 1, ab, be], -1, "pass", v["id"]]]]]],
     {i, Length[edges]}];
    <|"acc" -> Expand /@ acc, "events" -> ev, "gEnd" -> g|>]];
rowOf[r_] := Expand[Join[Table[r["acc"][p], {p, ptCols}], {r["acc"]["KCp"], r["acc"]["KCm"]}]];
