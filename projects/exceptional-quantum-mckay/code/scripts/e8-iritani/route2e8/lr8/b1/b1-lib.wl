(* b1-lib.wl -- agent b1 (E8 large radius, stage B, workflow lr8), 15 Oct 2026.  THE E8 BOOKKEEPING ENGINE (slot formulation).
   Ported from E7's lr7/v/v-book.wl (slot engine) and lr7/b/b-lib-a.wl (string runner), generalised to the E8 arms and to the A4 corner p7.
   A corner p acts on m consecutive slots of one arm (simple roots beta_1..beta_{m-1} between consecutive slots).  The model one-form of a root
   gamma at p is sum_s c_s dlog(slot s), c_s - c_{s+1} = <gamma, beta_s>, sum c_s = 0.  The canonical chart gives each slot of p a bottom label B(s)
   (region just below the level of p) and a top label T(s) (just above).  An upward passage in the gap n has the value sum_s c_s P_n[B(s)] (units
   G_p kappa_p^h) and carries slot s to pi_n(s) = T^{-1}(rho_n(B(s))) (rho_n = the model relabelling bottom -> top along the centre line of the gap n);
   the new root gamma' has c'_{pi_n(s)} = c_s (gamma' = gamma + sum_i D_i beta_i, D = partial sums of c' - c).  A downward passage is the inverse.
   ARMS of E8 (Cart of scripts/data/e8/e8-group-data.m: chain 1-2-3-4-5-6-7, node 8 on 3; node 3 trivalent):
     "12": slots (e1, e2, e3), e1 = w1, e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2; betas (alpha1, alpha2).
     "Q":  slots (f1, .., f5), f1 = w7, f2 = Q7 w6/w7, .., f5 = Q7 Q6 Q5 Q4 w3/w4; betas (alpha7, alpha6, alpha5, alpha4).
     "8":  slots (g1, g2), g1 = w8, g2 = Q8 w3/w8; beta alpha8.
   CORNERS: E2&E1 (A1, slots 2-3 of "12"), p1 (A2, 1-3 of "12"), E4&E5 (A1, 4-5 of "Q"), E5&E6 (A2, 3-5), E6&E7 (A3, 2-5), p7 (A4, 1-5), p8 (A1, "8").
   CANONICAL CHART: derived by bkCharts[] from (i) the bottom chart (vL, vs) of the lowest corner of each arm, (ii) the convention T = rho_0(B)
   (the gap-0 passage is the identity on canonical labels; E6's choice), (iii) the IDENTIFICATION of the top label t_k of an A_m corner with the
   bottom label v_{k+2} of the next corner A_{m+1} of the same arm (A1: v+ -> v2, v- -> v3), whose new slot (the lower index) is v1.
   Local data (HAND; E6 lem:E6Icorner for A1, A2; E7 lem:E7IA3 for A3; a2's Lemma A4 for A4), Laurent polynomials in q in units of G_p:
     P0: A1 (vL, vs) = (-1, 1) [form dlog v]; A2 (v1, v2, v3) = (-(1+q^2), q^2, 1); A3 (v1..v4) = (-(q^2+1+q^-2), q^2, 1, q^-2);
         A4 (v1..v5) = (-(q^4+q^2+1+q^-2), q^4, q^2, 1, q^-2).
     P_n[x] = q^{2n} P0[sheet_n(x)]: A1 sheet = id; A2: v1 -> v1, (v2, v3) swapped for odd n; A3: v_{j+2} -> v_{Mod[j+n,3]+2};
         A4: v_{j+2} -> v_{Mod[j+n,4]+2}.
     rho_n (top labels t_k = v^(k)): A1: (vL, vs) -> (+, -) n even, (-, +) n odd; A2: v1 -> t_{2-n}, (v2, v3) -> (t_{-n}, t_{1-n}) n even,
         (t_{1-n}, t_{-n}) n odd; A3: v1 -> t_{-n mod 4}, v_{j+2} -> t_{Mod[Mod[j+n,3]+1-n,4]}; A4: v1 -> t_{Mod[-n-1,5]}, v_{j+2} -> t_{Mod[Mod[j+n,4]-n,5]}.
     Gaps: A1, A3 (canonical log lambda* with i pi): gap n between the lifts n-1 and n (vertex at lift k: above k+1, below k);
           A2, A4 (canonical log real): gap n between the lifts n and n+1 (vertex at lift k: above k, below k-1).
     Starts at lift k: A1 in (q^2+1) q^{2k}, root beta; A1 out (q^2-1) q^{2k}, root (-1)^k beta; A2 in (q^2+1+q^-2) q^{2k}, (v1, v2 | v3 for k even | odd);
       A2 out (q^2-q^-2) q^{2k}, (t_{-k}, t_{2-k}); A3 in (q^4+q^2+1+q^-2) q^{2k}, (v1, v_{Mod[2-k,3]+2}); A3 out (q^4-q^-2) q^{2k}, (t_{-k}, t_{3-k});
       A4 in (q^4+q^2+1+q^-2+q^-4) q^{2k}, (v1, v_{Mod[-k,4]+2}); A4 out (q^4-q^-4) q^{2k}, (t_{-k}, t_{4-k}) (indices of t mod m+1);
       the start root is x with e^x = va/vb on the canonical chart.  C+ / C-: q^{2k} K_C+ / K_C-, root alpha3.
     C-turn at the lift k: -<gamma, alpha3> q^{2k} K_C+, root s3 gamma.
   bkOpt switches single rules to plausible wrong ones (controls); bkOpt = bkOpt0 gives the rules as stated. *)
BKproj = Global`pkgVProj;
BKgd = Global`pkgGet[BKproj <> "/scripts/data/e8/e8-group-data.m"];
bkCart = "Cart" /. BKgd; bkPos = "posRoots" /. BKgd; bkAll = Join[bkPos, -bkPos];
bkDim = AssociationThread[("irrNames" /. BKgd) -> ("dims" /. BKgd)];
bkAl[i_] := UnitVector[8, i];
bkPr[a_, b_] := a . bkCart . b;
bkS[i_][g_] := g - bkPr[g, bkAl[i]] bkAl[i];
bkOpt0 = <|"A1relabel" -> True, "A2mode" -> "true", "A3mode" -> "true", "A4mode" -> "true", "A4sheets" -> "true", "A4relabelShift" -> 0,
   "naive" -> {}, "liftShift" -> 0, "cturnShift" -> 0, "uturnSwap" -> False, "transport" -> True, "startRelabel" -> True, "A4inShift" -> False, "A4relabelSign" -> False,
   "topAlt" -> {}, "A4startOutAlt" -> False|>;
bkOpt = bkOpt0;

(* ---------------- arms and corners ---------------- *)
bkArm = <|"12" -> {bkAl[1], bkAl[2]}, "Q" -> {bkAl[7], bkAl[6], bkAl[5], bkAl[4]}, "8" -> {bkAl[8]}|>;
bkArmChain = <|"12" -> {"E2&E1", "p1"}, "Q" -> {"E4&E5", "E5&E6", "E6&E7", "p7"}, "8" -> {"p8"}|>;
bkPointCols = {"E2&E1", "p1", "E4&E5", "E5&E6", "E6&E7", "p7", "p8"};          (* = ptNames of e8lg-k2.m *)
bkCornerBase = <|
   "E2&E1" -> <|"arm" -> "12", "idx" -> {2, 3}, "model" -> "A1"|>,
   "p1" -> <|"arm" -> "12", "idx" -> {1, 2, 3}, "model" -> "A2"|>,
   "E4&E5" -> <|"arm" -> "Q", "idx" -> {4, 5}, "model" -> "A1"|>,
   "E5&E6" -> <|"arm" -> "Q", "idx" -> {3, 4, 5}, "model" -> "A2"|>,
   "E6&E7" -> <|"arm" -> "Q", "idx" -> {2, 3, 4, 5}, "model" -> "A3"|>,
   "p7" -> <|"arm" -> "Q", "idx" -> {1, 2, 3, 4, 5}, "model" -> "A4"|>,
   "p8" -> <|"arm" -> "8", "idx" -> {1, 2}, "model" -> "A1"|>|>;
bkBeta[p_] := bkArm[bkCornerBase[p]["arm"]][[bkCornerBase[p]["idx"][[1 ;; -2]]]];
bkModelSize = <|"A1" -> 2, "A2" -> 3, "A3" -> 4, "A4" -> 5|>;

(* ---------------- local model data ---------------- *)
bkP0[m_] := Switch[m,
   "A1", <|"L" -> -1, "s" -> 1|>,
   "A2", <|1 -> -(1 + q^2), 2 -> q^2, 3 -> 1|>,
   "A3", <|1 -> -(q^2 + 1 + q^-2), 2 -> q^2, 3 -> 1, 4 -> q^-2|>,
   "A4", <|1 -> -(q^4 + q^2 + 1 + q^-2), 2 -> q^4, 3 -> q^2, 4 -> 1, 5 -> q^-2|>];
bkSheet[m_, n_, lab_] := Switch[m,
   "A1", lab,
   "A2", If[lab === 1, 1, If[EvenQ[n] || bkOpt["A2mode"] =!= "true", lab, 5 - lab]],
   "A3", If[lab === 1, 1, If[bkOpt["A3mode"] =!= "true", lab, Mod[lab - 2 + n, 3] + 2]],
   "A4", If[lab === 1, 1, If[bkOpt["A4sheets"] =!= "true", lab, Mod[lab - 2 + n, 4] + 2]]];
bkPn[m_, n0_, lab_] := Module[{nn = n0 + bkOpt["liftShift"]}, q^(2 nn) bkP0[m][bkSheet[m, n0, lab]]];
bkRho[m_, n0_, lab_] := Module[{n = n0},
   Switch[m,
    "A1", If[EvenQ[n] || ! bkOpt["A1relabel"], If[lab === "L", "+", "-"], If[lab === "L", "-", "+"]],
    "A2", (If[bkOpt["A2mode"] =!= "true", n = 0];
      If[lab === 1, Mod[2 - n, 3], If[EvenQ[n], If[lab === 2, Mod[-n, 3], Mod[1 - n, 3]], If[lab === 2, Mod[1 - n, 3], Mod[-n, 3]]]]),
    "A3", (If[bkOpt["A3mode"] =!= "true", n = 0]; If[lab === 1, Mod[-n, 4], Mod[Mod[lab - 2 + n, 3] + 1 - n, 4]]),
    "A4", (If[bkOpt["A4mode"] =!= "true", n = 0];
      If[bkOpt["A4relabelSign"],                                                   (* control: the shift in n with the wrong sign *)
       If[lab === 1, Mod[n - 1, 5], Mod[Mod[lab - 2 + n, 4] + n, 5]],
       If[lab === 1, Mod[-n - 1 + bkOpt["A4relabelShift"], 5], Mod[Mod[lab - 2 + n, 4] - n + bkOpt["A4relabelShift"], 5]]])]];
(* identification of the top label of an A_m corner with the bottom label of the next corner A_{m+1} of the arm *)
bkIdent[m_, top_] := If[m === "A1", If[top === "+", 2, 3], top + 2];

(* ---------------- the canonical chart ---------------- *)
bkCharts[] := Module[{res = <||>},
   Do[Module[{chain = bkArmChain[arm], B, T, m},
      Do[m = bkCornerBase[chain[[i]]]["model"];
       B = If[i == 1, {"L", "s"},
         If[MemberQ[bkOpt["naive"], chain[[i]]], Range[bkModelSize[m]],        (* control: the naive identification v_i <-> slot i *)
          Join[{1}, bkIdent[bkCornerBase[chain[[i - 1]]]["model"], #] & /@ res[chain[[i - 1]]][[2]]]]];
       T = If[MemberQ[bkOpt["topAlt"], chain[[i]]], bkRho[m, 1, #] & /@ B, bkRho[m, 0, #] & /@ B];   (* topAlt: another convention *)
       res[chain[[i]]] = {B, T}, {i, Length[chain]}]], {arm, Keys[bkArmChain]}];
   res];
bkChartCache = bkCharts[];
bkRefresh[] := (bkChartCache = bkCharts[]);
bkChart[p_] := bkChartCache[p];

(* ---------------- one-form coefficients and passages ---------------- *)
bkCoef[p_, g_] := Module[{bs = bkBeta[p], m, pr, c1},
   m = Length[bs] + 1; pr = bkPr[g, #] & /@ bs;
   c1 = Sum[(m - i) pr[[i]], {i, m - 1}]/m;
   FoldList[#1 - #2 &, c1, pr]];
bkFromCoef[p_, g_, cNew_] := Module[{bs = bkBeta[p], c = bkCoef[p, g], D},
   D = Accumulate[cNew - c];
   g + Sum[D[[i]] bs[[i]], {i, Length[bs]}]];
bkPerm[p_, n_] := Module[{m = bkCornerBase[p]["model"], B, T}, {B, T} = bkChart[p];
   Table[First[FirstPosition[T, bkRho[m, n, B[[s]]]]], {s, Length[B]}]];
bkUp[p_, n_, g_] := Module[{m = bkCornerBase[p]["model"], B, T, c, val, pi, cNew},
   {B, T} = bkChart[p]; c = bkCoef[p, g];
   val = Sum[c[[s]] bkPn[m, n, B[[s]]], {s, Length[B]}];
   pi = bkPerm[p, n];
   cNew = ConstantArray[0, Length[B]]; Do[cNew[[pi[[s]]]] = c[[s]], {s, Length[B]}];
   If[! bkOpt["transport"], cNew = c];
   {Expand[val], bkFromCoef[p, g, cNew]}];
bkDown[p_, n_, gTop_] := Module[{B, T, c, pi, c0, g0, up},
   {B, T} = bkChart[p]; c = bkCoef[p, gTop]; pi = bkPerm[p, n];
   c0 = Table[c[[pi[[s]]]], {s, Length[B]}];
   If[! bkOpt["transport"], c0 = c];
   g0 = bkFromCoef[p, gTop, c0];
   up = bkUp[p, n, g0];
   If[bkOpt["transport"] && up[[2]] =!= gTop, Throw[{"bkDown is not the inverse of bkUp", p, n, gTop}]];
   {Expand[-up[[1]]], g0}];

(* ---------------- starts ---------------- *)
bkSlotRoot[p_, s1_, s2_] := Module[{bs = bkBeta[p]}, If[s1 < s2, Total[bs[[s1 ;; s2 - 1]]], -Total[bs[[s2 ;; s1 - 1]]]]];
bkStart[p_, k_, dir_] := Module[{m, B, T, pos, va, vb},
   If[p === "C+" || p === "C-", Return[{q^(2 k), If[p === "C+", "KCp", "KCm"], bkAl[3]}]];
   m = bkCornerBase[p]["model"]; {B, T} = bkChart[p];
   pos[lab_, lst_] := First[FirstPosition[lst, lab]];
   Switch[{m, dir},
    {"A1", "in"}, {q^(2 k) (q^2 + 1), p, bkBeta[p][[1]]},
    {"A1", "out"}, {q^(2 k) (q^2 - 1), p, If[OddQ[k] && bkOpt["startRelabel"], -1, 1] bkSlotRoot[p, pos["+", T], pos["-", T]]},
    {"A2", "in"}, (vb = If[EvenQ[k] || ! bkOpt["startRelabel"], 2, 3]; {q^(2 k) (q^2 + 1 + q^-2), p, bkSlotRoot[p, pos[1, B], pos[vb, B]]}),
    {"A2", "out"}, ({va, vb} = If[bkOpt["startRelabel"], {Mod[-k, 3], Mod[2 - k, 3]}, {0, 2}];
      {q^(2 k) (q^2 - q^-2), p, bkSlotRoot[p, pos[va, T], pos[vb, T]]}),
    {"A3", "in"}, (vb = If[bkOpt["startRelabel"], Mod[2 - k, 3] + 2, 4]; {q^(2 k) (q^4 + q^2 + 1 + q^-2), p, bkSlotRoot[p, pos[1, B], pos[vb, B]]}),
    {"A3", "out"}, ({va, vb} = If[bkOpt["startRelabel"], {Mod[-k, 4], Mod[3 - k, 4]}, {0, 3}];
      {q^(2 k) (q^4 - q^-2), p, bkSlotRoot[p, pos[va, T], pos[vb, T]]}),
    {"A4", "in"}, (vb = Which[bkOpt["A4inShift"], Mod[-k - 1, 4] + 2, bkOpt["startRelabel"], Mod[-k, 4] + 2, True, 2];
      {q^(2 k) (q^4 + q^2 + 1 + q^-2 + q^-4), p, bkSlotRoot[p, pos[1, B], pos[vb, B]]}),
    {"A4", "out"}, ({va, vb} = If[bkOpt["startRelabel"], {Mod[-k, 5], Mod[4 - k, 5]}, {0, 4}];
      If[bkOpt["A4startOutAlt"], {va, vb} = {Mod[-k, 5], Mod[1 - k, 5]}];
      {q^(2 k) (q^4 - q^-4), p, bkSlotRoot[p, pos[va, T], pos[vb, T]]})]];

(* ---------------- C-turn ---------------- *)
bkCturn[k_, g_] := {-bkPr[g, bkAl[3]] q^(2 (k + bkOpt["cturnShift"])), bkS[3][g]};

(* ---------------- one string: the skeleton of b1-geom.wls -> events, row, final root ---------------- *)
bkGapsAt[m_, k_] := If[MemberQ[{"A2", "A4"}, m], {k, k - 1}, {k + 1, k}];          (* {gap above, gap below} the obstacle at the local lift k *)
bkRun[sk_, eps_] := Catch[Module[{acc, g, ev = {}, st, u, v, m, above, below, doPass, verts = sk["verts"], edges = sk["edges"]},
    acc = Association[Join[Table[p -> 0, {p, bkPointCols}], {"KCp" -> 0, "KCm" -> 0}]];
    doPass[p_, n_, d_, tag_] := Module[{r = If[d === 1, bkUp[p, n, g], bkDown[p, n, g]]},
      If[! MemberQ[bkAll, r[[2]]], Throw[{"not a root", p, n, r[[2]]}]];
      AppendTo[ev, {tag, p, n, If[d === 1, "up", "down"], g, r[[1]], r[[2]]}]; acc[p] += r[[1]]; g = r[[2]]];
    st = sk["start"];
    u = bkStart[st["corner"], st["k"], st["dir"]];
    acc[u[[2]]] += eps u[[1]]; g = eps u[[3]];
    If[! MemberQ[bkAll, g], Throw[{"start root is not a root", st, g}]];
    AppendTo[ev, {"start(" <> st["dir"] <> ")", st["corner"], st["k"], u[[2]], eps, Expand[eps u[[1]]], g}];
    Do[
     Do[doPass[c[[2]], c[[3]], edges[[i, 1]], "cross"], {c, edges[[i, 2]]}];
     If[i <= Length[verts],
      v = verts[[i]];
      If[v["type"] === "Cturn",
       Module[{r = bkCturn[v["k"], g]}, AppendTo[ev, {"Cturn" <> If[v["side"] === -1, "(cw)", ""] <> If[TrueQ[v["hairpin"]], "(hairpin)", ""], "C", v["k"], "KCp", g, Expand[r[[1]]], r[[2]]}];
        acc["KCp"] += r[[1]]; g = r[[2]]],
       m = bkCornerBase[v["corner"]]["model"]; {above, below} = bkGapsAt[m, v["k"]];
       If[bkOpt["uturnSwap"], {above, below} = {below, above}];
       Which[
        v["dIn"] === 1 && v["dOut"] === -1, If[v["side"] === -1, doPass[v["corner"], above, 1, "Uturn"]; doPass[v["corner"], below, -1, "Uturn"],
         doPass[v["corner"], below, 1, "Uturn"]; doPass[v["corner"], above, -1, "Uturn"]],
        v["dIn"] === -1 && v["dOut"] === 1, If[v["side"] === 1, doPass[v["corner"], above, -1, "Uturn"]; doPass[v["corner"], below, 1, "Uturn"],
         doPass[v["corner"], below, -1, "Uturn"]; doPass[v["corner"], above, 1, "Uturn"]],
        v["dIn"] === 1 && v["dOut"] === 1, doPass[v["corner"], If[v["side"] === 1, below, above], 1, "pass"],
        v["dIn"] === -1 && v["dOut"] === -1, doPass[v["corner"], If[v["side"] === 1, above, below], -1, "pass"]]]],
     {i, Length[edges]}];
    <|"acc" -> Map[Expand, acc], "events" -> ev, "gEnd" -> g|>]];
(* the row of a label: C_{b,p} (p in bkPointCols), c+, c-, W = -(c+ + c-), R = 2 i c- *)
bkRow[r_] := Expand[Join[Table[r["acc"][p], {p, bkPointCols}], {r["acc"]["KCp"], r["acc"]["KCm"], -(r["acc"]["KCp"] + r["acc"]["KCm"]), 2 I r["acc"]["KCm"]}]];
