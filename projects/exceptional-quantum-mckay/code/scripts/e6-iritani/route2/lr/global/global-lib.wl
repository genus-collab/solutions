(* global-lib.wl -- agent "global" (item 3, second half), 29 Sep 2026.
   The corner-composition rules for the large-t asymptotics of the seven canonical thimbles T_b, stated once and applied to every thimble.

   STATE along a string: a root gamma (root coordinates) with <a_b, dX'_global> = <gamma, dX'_can>, where X'_can is the CANONICAL Levi chart point of
   the annulus the path is in (node 3 on the upper root |Z| > |r|; arm eigenvalues assigned by their asymptotic labels, defined with the continued
   global ell):
     arm 12:  below 39: e1 ~ 1, e2 = T_L(E1^E2), e3 = T_s;   39..41: e1 = T_1(p1), e2 = T_+ = T_2(p1), e3 = T_- = T_3(p1);
              above 41: e1 = T^(2), e2 = T^(0), e3 = T^(1)   (T^(k) ~ 1/3 + e^{(ell_p1 + i pi (2k+1))/3})
     arm 45:  the same with E4^E5 (40) and p5 (46);  arm 6: below 42 g1 = T_L, g2 = T_s; above g1 = T_+, g2 = T_-.
   RULES (all exact; values in units of the corner's Gamma ratio g_p = Gamma(-a1 h/2) Gamma(-a2 h/2)/Gamma(-h), and for C in units of
   K_C+ = (x_3 - 2 H_{-1-h}) and K_C- = (x_3 - 2 H_{-1-h} + 2 pi i), times kappa_p^h):
   P1 (A1 passage, bottom -> top, gap n, root beta):  value -<gamma,beta> q^{2n};  gamma -> s_beta gamma if n odd.
   P2 (A2 passage, gap n, roots (a_, b_)):  a = <gamma,a_>, b = <gamma,b_>;  value q^{2n} (-(a+b) - a q^2) (n even), q^{2n} (-a - (a+b) q^2) (n odd);
      gamma -> w_pi gamma, pi = the passage relabelling of gap n (T_1 -> T^(2-n), T_2 -> T^(-n) / T^(1-n), T_3 -> T^(1-n) / T^(-n) for n even / odd).
   P3 (top -> bottom): the inverse relabelling, value = minus the bottom -> top value with the bottom root.
   H  (C-level U-turn around u_1 = 4:n alone, counter-clockwise, local lift k):  value -<gamma, alpha_3> q^{2k} K_C+;  gamma -> s_3 gamma.
   U  (arm-level vertex): a U-turn is the two passages on either side of the obstacle (gap above / below o_k), a pass is one passage in the gap on the
      side of the string.  A1: o_k at e = 2k+1, gap n centred at e = 2n (above o_k: k+1, below: k); A2: o_k at e = 2k, gap n centred at e = 2n+1
      (above: k, below: k-1).  A crossing between lifts e_low < e_high is gap (e_low+1)/2 (A1) or e_low/2 (A2).
   S  (start, from the corner dictionary: eps_b, N_b, gamma_model = eps_b beta_p): value eps q^{2N} x K with K_A1 = q^2 - 1, K_A2 = q^2 - q^-2,
      K_A1^in = 1 + q^2, K_A2^in = q^2 + 1 + q^-2, K_C+-; gamma_can = the model root re-expressed in the canonical chart (the model labels use
      ell~ = ell_p - 2 pi i N).
   T  (tubes, tail): nothing (FP).  *)

e6gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"];
Cart = "Cart" /. e6gd; posRoots = "posRoots" /. e6gd; roots72 = Join[posRoots, -posRoots];
al[i_] := UnitVector[6, i];
pr[a_, b_] := a . Cart . b;
refl[b_][g_] := g - pr[g, b] b;

cornerType = <|38 -> "C", 39 -> "A1", 40 -> "A1", 41 -> "A2", 42 -> "A1", 46 -> "A2"|>;
beta1 = <|39 -> al[2], 40 -> al[4], 42 -> al[6]|>;
pairA2 = <|41 -> {al[1], al[2]}, 46 -> {al[5], al[4]}|>;
colOfLevel = <|39 -> 1, 41 -> 2, 40 -> 3, 46 -> 4, 42 -> 5|>;
labelOfLevel = <|39 -> "2''", 40 -> "2'", 41 -> "1''", 42 -> "2", 46 -> "1'", 38 -> "C"|>;
(* obstacle index j = 1..7 for the labels 2, 2'', 2', 1, 1', 1'', 3 and their lift offsets N_j (conventions.md section 2) *)
obsLabel = {"2", "2''", "2'", "1", "1'", "1''", "3"};
obsN = {3, 2, 2, 0, 3, 3, 3};

(* ---------- the A2 relabelling ---------- *)
idxTop[k_] := {2, 3, 1}[[Mod[k, 3] + 1]];                      (* canonical index above the A2 corner: T^(0) -> 2, T^(1) -> 3, T^(2) -> 1 *)
piA2[n_, mode_: "true"] := Module[{nn = If[mode === "gap0", 0, n], k1, k2, k3},
   k1 = Mod[2 - nn, 3];
   If[EvenQ[nn], k2 = Mod[-nn, 3]; k3 = Mod[1 - nn, 3], k2 = Mod[1 - nn, 3]; k3 = Mod[-nn, 3]];
   idxTop /@ {k1, k2, k3}];
cOf[g_, {aa_, bb_}] := Module[{a = pr[g, aa], b = pr[g, bb]}, {(2 a + b)/3, (b - a)/3, -(a + 2 b)/3}];
fromC[g_, {aa_, bb_}, cn_] := Module[{a = pr[g, aa], b = pr[g, bb], da, db},
   da = (cn[[1]] - cn[[2]]) - a; db = (cn[[2]] - cn[[3]]) - b; g + (2 da + db)/3 aa + (da + 2 db)/3 bb];
permA2[g_, pair_, pi_] := Module[{c = cOf[g, pair], cn = {0, 0, 0}}, Do[cn[[pi[[i]]]] = c[[i]], {i, 3}]; fromC[g, pair, cn]];
permA2inv[g_, pair_, pi_] := Module[{c = cOf[g, pair]}, fromC[g, pair, Table[c[[pi[[i]]]], {i, 3}]]];

(* ---------- passages; opts: "A1relabel" (True: the (-1)^n rule), "A2mode" ("true" / "gap0"), "liftShift" (added to n in the q-power only) ---------- *)
$opts = <|"A1relabel" -> True, "A2mode" -> "true", "liftShift" -> 0, "hairpinShift" -> 0, "uturnSwap" -> False, "transport" -> True, "startRelabel" -> True|>;
passUp[L_, n_, g_] := Module[{nq = n + $opts["liftShift"], res},
   res = Switch[cornerType[L],
     "A1", With[{b = beta1[L]}, {-pr[g, b] q^(2 nq), If[OddQ[n] && $opts["A1relabel"], refl[b][g], g]}],
     "A2", With[{pair = pairA2[L]}, Module[{a = pr[g, pair[[1]]], bb = pr[g, pair[[2]]]},
        {q^(2 nq) If[EvenQ[n], -(a + bb) - a q^2, -a - (a + bb) q^2], permA2[g, pair, piA2[n, $opts["A2mode"]]]}]]];
   If[$opts["transport"], res, {res[[1]], g}]];
passDown[L_, n_, gTop_] := Module[{gb},
   gb = If[! $opts["transport"], gTop, Switch[cornerType[L],
      "A1", If[OddQ[n] && $opts["A1relabel"], refl[beta1[L]][gTop], gTop],
      "A2", permA2inv[gTop, pairA2[L], piA2[n, $opts["A2mode"]]]]];
   {-passUp[L, n, gb][[1]], gb}];

(* ---------- one string -> the row ---------- *)
parseId[s_String] := ToExpression[StringSplit[s, ":"]];
gapOfCrossing[L_, elo_, ehi_] := Module[{},
   If[ehi =!= elo + 2, Throw[{"bad crossing", L, elo, ehi}]];
   Switch[cornerType[L], "A1", If[! OddQ[elo], Throw[{"A1 crossing even", L, elo}]]; (elo + 1)/2,
     "A2", If[! EvenQ[elo], Throw[{"A2 crossing odd", L, elo}]]; elo/2]];
localLift[L_, e_] := Switch[cornerType[L], "A1", (e - 1)/2, "A2", e/2, "C", e/2];

deriveRow[lab_, tab_, dict_] := Catch[Module[{rec = tab[lab], verts, cross, nv, acc, g, v1, L1, dir1, eps, NN, gm, pi, log = {}, addC, addG, doPass,
     v, dIn, dOut, id, jn, k, above, below, side, e, L, n, res, row, edgeStart, edgeCross},
   verts = rec["vertices"]; cross = rec["crossings"]; nv = Length[verts];
   If[Length[cross] =!= nv, Throw[{"edges", lab}]];
   acc = <|1 -> 0, 2 -> 0, 3 -> 0, 4 -> 0, 5 -> 0, "KCp" -> 0, "KCm" -> 0|>;
   addG[L_, val_] := (acc[colOfLevel[L]] += val);
   doPass[L_, n_, dir_, tag_] := Module[{r},
     If[! MemberQ[{"A1", "A2"}, cornerType[L]], Throw[{"pass at", L}]];
     r = If[dir === 1, passUp[L, n, g], passDown[L, n, g]];
     If[! MemberQ[roots72, r[[2]]], Throw[{"not a root", lab, L, n, r[[2]]}]];
     AppendTo[log, {tag, L, n, If[dir === 1, "up", "down"], g, Expand[r[[1]]], r[[2]]}];
     addG[L, r[[1]]]; g = r[[2]]];
   (* ---- start ---- *)
   v1 = verts[[1]]; L1 = v1[[3]]; dir1 = cross[[1, 1]];
   eps = dict[lab]["eps"]; NN = dict[lab]["N"];
   jn = parseId[v1[[1]]];
   If[obsLabel[[jn[[1]]]] =!= lab || jn[[2]] + obsN[[jn[[1]]]] =!= NN, Throw[{"start lift", lab, jn, NN}]];
   Switch[cornerType[L1],
    "C", gm = eps al[3]; g = gm;
     If[lab === "1", acc["KCp"] += eps q^(2 NN), acc["KCm"] += eps q^(2 NN)],
    "A1", Module[{b = beta1[L1]}, gm = eps b;
      If[dir1 === 1, g = If[OddQ[NN] && $opts["startRelabel"], refl[b][gm], gm]; addG[L1, eps q^(2 NN) (q^2 - 1)],
       g = gm; addG[L1, eps q^(2 NN) (1 + q^2)]]],
    "A2", Module[{pair = pairA2[L1]}, gm = eps pair[[1]];
      If[dir1 === 1,
       pi = idxTop /@ {Mod[0 - NN, 3], Mod[2 - NN, 3], Mod[1 - NN, 3]}; If[! $opts["startRelabel"], pi = {2, 1, 3}];
       g = permA2[gm, pair, pi]; addG[L1, eps q^(2 NN) (q^2 - q^-2)],
       pi = If[EvenQ[NN] || ! $opts["startRelabel"], {1, 2, 3}, {1, 3, 2}];
       g = permA2[gm, pair, pi]; addG[L1, eps q^(2 NN) (q^2 + 1 + q^-2)]]]];
   AppendTo[log, {"start", L1, NN, If[dir1 === 1, "out", "in"], gm, "eps=" <> ToString[eps], g}];
   edgeStart = {}; edgeCross = {};
   (* ---- edges and vertices ---- *)
   Do[
    Module[{dir = cross[[i, 1]], cl = cross[[i, 2]], ec = {}},
     AppendTo[edgeStart, g];
     Do[Module[{Lc = c[[1]], nn},
        If[labelOfLevel[Lc] =!= c[[2]], Throw[{"crossing label", lab, c}]];
        nn = gapOfCrossing[Lc, c[[3]], c[[4]]];
        doPass[Lc, nn, dir, "cross(" <> c[[5]] <> ")"]; AppendTo[ec, {Lc, g}]], {c, cl}];
     AppendTo[edgeCross, {dir, ec}];
     If[i < nv,
      v = verts[[i + 1]]; {id, L, e, side} = {v[[1]], v[[3]], v[[5]], v[[6]]};
      dIn = dir; dOut = cross[[i + 1, 1]];
      jn = parseId[id]; k = localLift[L, e];
      If[labelOfLevel[L] =!= obsLabel[[jn[[1]]]] && ! (L == 38 && jn[[1]] == 4), Throw[{"vertex label", lab, v}]];
      If[k =!= jn[[2]] + obsN[[jn[[1]]]], Throw[{"vertex lift", lab, v, k}]];
      If[cornerType[L] === "C",
       If[! (dIn === -1 && dOut === 1 && side === 1 && jn[[1]] === 4), Throw[{"unexpected C vertex", lab, v, dIn, dOut}]];
       Module[{kk = k + $opts["hairpinShift"]},
        AppendTo[log, {"hairpin", L, k, "ccw u_1", g, Expand[-pr[g, al[3]] q^(2 kk)], refl[al[3]][g]}];
        acc["KCp"] += -pr[g, al[3]] q^(2 kk); g = refl[al[3]][g]],
       If[cornerType[L] === "A1", above = k + 1; below = k, above = k; below = k - 1];
       If[$opts["uturnSwap"], {above, below} = {below, above}];
       Which[
        dIn === 1 && dOut === -1, If[side === -1, doPass[L, above, 1, "uturn"]; doPass[L, below, -1, "uturn"],
         doPass[L, below, 1, "uturn"]; doPass[L, above, -1, "uturn"]],
        dIn === -1 && dOut === 1, If[side === 1, doPass[L, above, -1, "uturn"]; doPass[L, below, 1, "uturn"],
         doPass[L, below, -1, "uturn"]; doPass[L, above, 1, "uturn"]],
        dIn === 1 && dOut === 1, doPass[L, If[side === 1, below, above], 1, "pass"],
        dIn === -1 && dOut === -1, doPass[L, If[side === 1, above, below], -1, "pass"]]]]],
    {i, nv}];
   row = Expand[{acc[1], acc[2], acc[3], acc[4], acc[5], -(acc["KCp"] + acc["KCm"]), 2 I acc["KCm"]}];
   <|"row" -> row, "log" -> log, "gammaEnd" -> g, "KCp" -> Expand[acc["KCp"]], "KCm" -> Expand[acc["KCm"]],
     "edgeStart" -> edgeStart, "edgeCross" -> edgeCross|>]];
(* the predicted root at a point of edge i at level position m (in units of t; m not a level): the root at the start of the edge, updated by the
   crossings of that edge already passed *)
predGamma[d_, i_, m_] := Module[{g = d["edgeStart"][[i]], dir = d["edgeCross"][[i, 1]]},
   Do[If[dir (m - c[[1]]) > 0, g = c[[2]]], {c, d["edgeCross"][[i, 2]]}]; g];
(* the tail coefficient of a root relative to the canonical chart at the top: A = <gamma, omega_3^vee>/6 = (alpha_3-coefficient)/6 *)
tailA[g_] := g[[3]]/6;
