(* g5-lib.wl -- agent global5 (item 5 = G3, the global error bound for the E6 large-radius thimbles), 29 Sep 2026.
   Shared definitions for g5-a.wls (exact / combinatorial checks) and g5-b.wls (numerics).

   The canonical path.  For each canonical string (target-c geometry table; hypothesis G1) the event list of global-lib deriveRow (eps_b = +1)
   is: a start at the corner of the label (outward or inward), passages (bottom -> top or top -> bottom) through gap n of an arm corner,
   C-level hairpins around u_1 at lift k.  Consecutive events are at the same level (a U-turn at an arm vertex) or at adjacent levels
   (checked in g5-a).  The canonical representative of the class: horizontal runs at the gap-centre heights inside the level regions
     B_C = {Re ell <= S_0 t}, B_E12 = [S_0, S_1], B_E45 = [S_1, S_2], B_p1 = [S_2, S_3], B_p6 = [S_3, S_4], B_p5 = [S_4, oo)   (in units of t),
   vertical moves ON the split lines Re ell = S_i t (assigned to the lower region), the U-turn verticals on the far split line of the corner,
   the C-level pieces folded onto the ray from the critical value (hairpins: from u_1).  Heights: global Im ell = phi_p + pi e, phi_p = Im <kv_p, xi>,
   e = 2n (A1 gap n), 2n + 1 (A2 gap n), 2k (C obstacle at lift k), the vertex e of the start.

   The bound (see the report for the proof):  Rem_b = T_b - sum_c M_bc J_c = sum_P E_P - sum_sigma (+-tau_sigma) + r^J_b, with
     tau_sigma  the model tails of the two corners adjacent to the split crossing sigma (the pure-slope parts cancel exactly),
     E_P        the deviation of the true integrand from the corner model of the region (rest arms and base: explicit tails; corner arm: theta),
     r^J_b      kappa_C^h x (K_C+-(h; Q3) - leading J-basis form), computed exactly from the series.
   The numerical constants of the deviation functions below are the explicit model inequalities of the report (checked in g5-a); the corner's own
   theta uses agent local's leading forms (local L2), not its full majorant functions. *)

scr = Global`pkgSP;
g5Dir = scr <> "/route2/lr5/global5";
Global`pkgGet[scr <> "/route2/lr/global/global-lib.wl"];          (* Cart, pr, refl, al, cornerType, beta1, pairA2, cOf, deriveRow, e6gd ... *)
tg = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-target.m"];
gt = Global`pkgGet[scr <> "/route2/lr/target/data/e6lr-geometry-table.m"]; tab = gt["table"];
tmod = Global`pkgGet[scr <> "/route2/lr/trop/data/trop-models.m"]; corn = tmod["corners"];
labels = tg["labels"];
dictN = Association[Table[With[{c = corn[key]}, c["label"] -> c["dictionary"]["N"]], {key, Keys[corn]}]];
dict1 = Association[Table[l -> <|"eps" -> 1, "N" -> dictN[l]|>, {l, labels}]];
va = Global`pkgGet[scr <> "/route2/lr/verify/data/v-assemble.m"]; ML = va["Mthimble"]; Rsym = va["R"];
fx = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"]; {lamP, lamC} = {"lamP", "lamC"} /. fx;
marks = "marks" /. e6gd;
dd = {1, 1, 1, 2, 3, 4}; aXi = -2 Pi I marks/24;
colNames = {"E1^E2", "p1", "E4^E5", "p5", "p6", "1_C", "omega"};

(* ---------- checks and printing ---------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0g5 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0g5, 0.1]] <> " s]";
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
f3[x_] := ToString[NumberForm[N[x], {6, 3}]];
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0g5, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------- corners ---------- *)
levList = {38, 39, 40, 41, 42, 46};
cName = <|38 -> "C", 39 -> "E12", 40 -> "E45", 41 -> "p1", 42 -> "p6", 46 -> "p5"|>;
armOf = <|38 -> "base", 39 -> "12", 40 -> "45", 41 -> "12", 42 -> "6", 46 -> "45"|>;
kvOf = <|38 -> lamC/2, 39 -> lamP[[1]]/2, 41 -> lamP[[2]]/2, 40 -> lamP[[3]]/2, 46 -> lamP[[4]]/2, 42 -> lamP[[5]]/2|>;
phiOf = Association[Table[L -> Im[kvOf[L] . aXi], {L, levList}]];
colOfLev = <|39 -> 1, 41 -> 2, 40 -> 3, 46 -> 4, 42 -> 5, 38 -> 7|>;
rTop = <|38 -> 1, 39 -> 1/2, 40 -> 1/2, 41 -> 1/3, 42 -> 1/2, 46 -> 1/3|>;            (* Puiseux orders at the top of each model *)
rBot = <|39 -> 1, 40 -> 1, 41 -> 1/2, 42 -> 1, 46 -> 1/2|>;                          (* ... and at the bottom (C has none) *)
ownRate = <|38 -> 1, 39 -> 1, 40 -> 2, 41 -> 1, 42 -> 4, 46 -> 3|>;                   (* the corner's own model error along d (local L2) *)

(* ---------- split sets and regions ---------- *)
splitsHalf = {77/2, 79/2, 81/2, 83/2, 44};
splitsOpt = {77/2, 119/3, 81/2, 167/4, 44};
posL[L_] := First[First[Position[levList, L]]];
regLo[L_, spl_] := If[L == 38, -Infinity, spl[[posL[L] - 1]]];
regHi[L_, spl_] := If[L == 46, Infinity, spl[[posL[L]]]];
splitBetween[L1_, L2_, spl_] := spl[[Min[posL[L1], posL[L2]]]];
regionOf[L_, spl_] := Which[L < spl[[1]], 38, L < spl[[2]], 39, L < spl[[3]], 40, L < spl[[4]], 41, L < spl[[5]], 42, True, 46];

(* ---------- the tail rates (exponents in units of t) ---------- *)
tailRate["base", L_] := L - 38;
tailRate["12", L_] := Which[L <= 39, 39 - L, L <= 41, Min[(L - 39)/2, (41 - L)/2], True, (L - 41)/3];
tailRate["45", L_] := Which[L <= 40, 40 - L, L <= 46, Min[(L - 40)/2, (46 - L)/2], True, (L - 46)/3];
tailRate["6", L_] := If[L <= 42, 42 - L, (L - 42)/2];
baRate[L_, reg_] := Switch[reg, 39, 40 - L, 40, 43 - L, _, Infinity];   (* the non-corner coefficient of the corner arm (E-charts): |b/a| *)
(* the error-density rate at level L: tails of every arm that is not the corner arm of the region (all arms on a split line), the corner's own
   rate, the |b/a| term *)
rhoFun[L_, spl_] := Module[{reg = regionOf[L, spl], onSplit = MemberQ[spl, L]},
   Min[Join[Table[If[A === armOf[reg] && ! onSplit, Infinity, tailRate[A, L]], {A, {"base", "12", "45", "6"}}], {ownRate[reg], baRate[L, reg]}]]];

(* ---------- coefficient norms ---------- *)
nCor[L_, g_] := Switch[cornerType[L], "C", Abs[pr[g, al[3]]]/2, "A1", Abs[pr[g, beta1[L]]]/2, "A2", Total[Abs[cOf[g, pairA2[L]]]]];
nArm["12", g_] := Total[Abs[cOf[g, {al[1], al[2]}]]];
nArm["45", g_] := Total[Abs[cOf[g, {al[5], al[4]}]]];
nArm["6", g_] := Abs[pr[g, al[6]]]/2;
nArm["base", g_] := Abs[g[[3]]]/6;
nBA[39, g_] := Abs[pr[g, (2 al[1] + al[2])/3]];
nBA[40, g_] := Abs[pr[g, (2 al[5] + al[4])/3]];
nBA[_, g_] := 0;

(* ---------- explicit model deviation bounds (per unit coefficient; proofs in the report, checked in g5-a) ---------- *)
devA1bot[y_] := 2 y/(1 - 4 y);                (* |(1+4 lambda)^(-1/2) - 1|, |lambda| = y < 1/4 *)
devA1top[y_] := 1/Sqrt[4 y - 1];              (* |(1+4 lambda)^(-1/2)|, y > 1/4 *)
devA2bot[y_] := 57/100 Sqrt[y] + 17/10 y;     (* A2 roots at the bottom, y <= 1/16: |w_1| <= 1.7 y, |w_{2,3} - 1/2| <= 0.57 y^(1/2) *)
devA2top[y_] := 1/(9 (y^(1/3) - 1));          (* A2 roots at the top, y > 1: |w_i - 1/3| <= 1/(9 (y^(1/3) - 1)) *)
devCtop[y_] := 268/100/y;                     (* C model: |<alpha_3, dX'>/dell - 2| <= 2.68/|lambda_C|, |lambda_C| >= 4 *)

(* deviation of an arm that is NOT the corner arm of the region, per unit of its coefficient norm, at level L (t numeric) *)
Dother["12", L_, t_] := Module[{yE = Exp[(L - 39) t], yP = Exp[(L - 41) t], ba = 22/10 Exp[(L - 40) t], cT = 6/10 Exp[-(L - 39) t/2]},
   Which[L <= 39, devA1bot[yE] + ba, L < 79/2, devA1top[yE] + ba,                          (* E1^E2 chart below 39.5 *)
    L <= 41, devA2bot[yP] + cT, True, devA2top[yP] + cT]];                                  (* p1 chart from 39.5 up *)
Dother["45", L_, t_] := Module[{yE = Exp[(L - 40) t], yP = Exp[(L - 46) t], ba = 22/10 Exp[(L - 43) t], cT = 6/10 Exp[-(L - 40) t/2]},
   Which[L <= 40, devA1bot[yE] + ba, L <= 85/2, devA1top[yE] + ba, L <= 46, devA2bot[yP] + cT, True, devA2top[yP] + cT]];
Dother["6", L_, t_] := Module[{y = Exp[(L - 42) t]}, If[L < 42, devA1bot[y], devA1top[y]]];
Dother["base", L_, t_] := 3 Exp[-(L - 38) t];
thetaConst["12", t_] := 3/2 Exp[-t]; thetaConst["45", t_] := 2 Exp[-2 t]; thetaConst["6", t_] := 2 Exp[-4 t]; thetaConst["base", t_] := 0;
(* the corner's own theta (local L2 leading forms, y = |lambda_p|) *)
thetaHat[39, y_, t_] := Exp[-t] (343/81 + 1/y + 2 y);
thetaHat[40, y_, t_] := Exp[-2 t] (2 + 1/y) + Exp[-3 t] y;
thetaHat[41, y_, t_] := 3/2 Exp[-t] + Exp[-2 t]/(4 y) + Exp[-3 t]/y + 6/10 Exp[-t]/Sqrt[y];
thetaHat[42, y_, t_] := Exp[-4 t] (2 + 1/y);
thetaHat[46, y_, t_] := 3/2 Exp[-3 t] + Exp[-8 t]/y + 6/10 Exp[-3 t]/Sqrt[y];
(* the rest-deviation density of region reg for the root g, at level L: the other arms and the base (region C: the arms only), plus, in the two
   E-regions, the corner arm's non-corner coefficient (its |b/a| term and its theta') *)
dens[reg_, g_, L_, t_] := If[reg == 38,
   Sum[nArm[A, g] (Dother[A, L, t] + 2 thetaConst[A, t]), {A, {"12", "45", "6"}}],
   Sum[If[A === armOf[reg], 0, nArm[A, g] (Dother[A, L, t] + 2 thetaConst[A, t])], {A, {"base", "12", "45", "6"}}] +
    If[MemberQ[{39, 40}, reg], nBA[reg, g] (22/10 Exp[(L - If[reg == 39, 40, 43]) t] + 2 thetaHat[reg, Exp[(L - reg) t], t]), 0]];
(* the alpha_3-form deviation on the folded C pieces (local L3(c): the arm tails in L, the plateau value) *)
Dalpha3[L_, t_] := 22/10 Exp[(L - 39) t] + 6 Exp[-t];

(* ---------- the path of a string ---------- *)
evLevel[ev_] := Switch[ev[[1]], "start", ev[[2]], "hairpin", 38, _, ev[[2]]];
evE[ev_, lab_] := Switch[ev[[1]],
   "start", tab[lab]["vertices"][[1, 5]],
   "hairpin", 2 ev[[3]],
   _, If[cornerType[ev[[2]]] === "A1", 2 ev[[3]], 2 ev[[3]] + 1]];
evY[ev_, lab_] := phiOf[evLevel[ev]] + Pi evE[ev, lab];
evGin[ev_] := ev[[5]];
evGout[ev_] := ev[[7]];
evDir[ev_] := Switch[ev[[1]], "start", If[ev[[4]] === "out", 1, -1], "hairpin", 0, _, If[ev[[4]] === "up", 1, -1]];

(* the segments of the canonical path: runs {reg, lo, hi, Y, g (rest root), gc (corner root), kind}, verticals {reg, S, Y1, Y2, g},
   crossings {S, below, above, g, Y1, Y2, dir}, C pieces {kind, coefficient (q-polynomial), Y} *)
pathOf[lab_, spl_] := Catch[Module[{d = deriveRow[lab, tab, dict1], evs, runs = {}, verts = {}, cross = {}, cpcs = {}, n, ev, L, Y},
   evs = d["log"]; n = Length[evs];
   Do[ev = evs[[i]]; L = evLevel[ev]; Y = evY[ev, lab];
    Switch[ev[[1]],
     "start",
      If[L == 38,
       AppendTo[runs, <|"reg" -> 38, "lo" -> 38, "hi" -> spl[[1]], "Y" -> Y, "g" -> evGout[ev], "gc" -> ev[[5]], "kind" -> "startC"|>];
       AppendTo[cpcs, <|"kind" -> If[lab === "1", "KC+", "KC-"], "coef" -> q^(2 ev[[3]]), "Y" -> Y|>],
       AppendTo[runs, <|"reg" -> L, "lo" -> If[evDir[ev] == 1, L, regLo[L, spl]], "hi" -> If[evDir[ev] == 1, regHi[L, spl], L], "Y" -> Y,
          "g" -> evGout[ev], "gc" -> ev[[5]], "kind" -> If[evDir[ev] == 1, "startOut", "startIn"]|>]],
     "hairpin",
      AppendTo[runs, <|"reg" -> 38, "lo" -> 38, "hi" -> spl[[1]], "Y" -> Y, "g" -> evGin[ev], "gc" -> evGin[ev], "kind" -> "hairpin"|>];
      AppendTo[cpcs, <|"kind" -> "KC+", "coef" -> Expand[ev[[6]]], "Y" -> Y|>],
     _,
      AppendTo[runs, <|"reg" -> L, "lo" -> regLo[L, spl], "hi" -> regHi[L, spl], "Y" -> Y, "g" -> evGin[ev], "gc" -> evGin[ev],
         "kind" -> "passage", "value" -> Expand[ev[[6]]]|>]];
    (* the move to the next event *)
    If[i < n, Module[{ev2 = evs[[i + 1]], L2, Y2, g = evGout[ev], S},
       L2 = evLevel[ev2]; Y2 = evY[ev2, lab];
       Which[
        L2 == L && L != 38,                               (* U-turn at an arm vertex: vertical on the far split line, no crossing *)
         S = If[evDir[ev] == 1, regHi[L, spl], regLo[L, spl]];
         If[S =!= Infinity, AppendTo[verts, <|"reg" -> If[evDir[ev] == 1, L, levList[[posL[L] - 1]]], "S" -> S, "Y1" -> Y, "Y2" -> Y2, "g" -> g|>]],
        True,
         If[Abs[posL[L2] - posL[L]] =!= 1, Throw[{"non-adjacent events", lab, i, L, L2}]];
         S = splitBetween[L, L2, spl];
         AppendTo[verts, <|"reg" -> Min[L, L2], "S" -> S, "Y1" -> Y, "Y2" -> Y2, "g" -> g|>];
         AppendTo[cross, <|"S" -> S, "below" -> Min[L, L2], "above" -> Max[L, L2], "g" -> g, "Y1" -> Y, "Y2" -> Y2, "dir" -> Sign[L2 - L]|>]]]],
    {i, n}];
   <|"runs" -> runs, "verts" -> verts, "cross" -> cross, "cpieces" -> cpcs, "row" -> d["row"], "log" -> evs, "gEnd" -> d["gammaEnd"]|>]];

(* ---------- the J basis and M ---------- *)
G1f = Gamma[h] Gamma[-2 h]/Gamma[-h]; G2f = Gamma[2 h] Gamma[-3 h]/Gamma[-h]; Gcol = {G1f, G2f, G1f, G2f, G1f};
coefM[Mrow_, c_, hv_, prec_: 50] := N[Which[c <= 5, (Mrow[[c]] /. q -> Exp[I Pi hv]) (Gcol[[c]] /. h -> hv)/(2/hv),
     c == 6, (Mrow[[6]] /. {q -> Exp[I Pi hv], h -> hv})/(2/hv), True, Mrow[[7]] /. q -> Exp[I Pi hv]], prec];
Jf[c_, hv_, tv_, prec_: 50] := Module[{x = aXi + tv dd, zv = 2/hv},
   N[Which[c <= 5, zv Exp[(hv/2) lamP[[c]] . x], c == 6, zv Exp[(hv/2) lamC . x], True, -x[[3]] Exp[(hv/2) lamC . x]], prec]];
kC[hv_, tv_, prec_: 50] := N[Exp[(hv/2) lamC . (aXi + tv dd)], prec];
rowFromC[c_] := Join[c[[1 ;; 5]], {2 c[[6]] HarmonicNumber[-1 - h] + Pi c[[7]], c[[6]]}];

(* the exact J-basis correction of the C values: K_C+(h;Q3) - (x3 - 2 H_{-1-h}),  K_C-(h;Q3) - (x3 - 2 H_{-1-h} + 2 pi i) *)
KCcorr[kind_, hv_, tv_, prec_: 40] := Module[{x3 = tv - I Pi/4, Q3, s = 0, term, k = 1, poch = 1},
   Q3 = N[Exp[-x3], prec];
   While[True,
    poch = poch (-hv + k - 1)/k;                                (* (-h)_k/k! *)
    term = N[poch^2 Q3^k (x3 + 2 PolyGamma[0, k + 1] - 2 PolyGamma[0, k - hv]), prec];
    s += term; If[Abs[term] < 10^-(prec - 5) Max[1, Abs[s]] || k > 400, Break[]]; k++];
   N[If[kind === "KC+", s, s + 2 Pi I (Hypergeometric2F1[-hv, -hv, 1, Q3] - 1)], prec]];

(* ---------- the bound: all located terms of one string at (h, t) ---------- *)
(* each term: <|"kind", "loc" (level, units of t), "val" (absolute bound), "col" (charged column 1..7)|>.  |Lambda^h| at (Re ell = x t, Im ell = Y)
   is Exp[Re h x t - Im h Y]; verticals take the larger of their two end heights. *)
lamH[hv_, x_, t_, Y_] := Exp[Re[hv] x t - Im[hv] Y];
lamHmax[hv_, x_, t_, Y1_, Y2_] := Max[lamH[hv, x, t, Y1], lamH[hv, x, t, Y2]];
colCharge[x_] := colOfLev[Last[Select[levList, # <= x &]]];                (* the column at the highest level <= x (C -> omega) *)
topTail[L_, g_, y_, hv_] := nCor[L, g] Switch[cornerType[L], "C", devCtop[y], "A1", devA1top[y], "A2", devA2top[y]]/(rTop[L] - Re[hv]);
botTail[L_, g_, y_, hv_] := nCor[L, g] Switch[cornerType[L],
    "A1", devA1bot[y]/(1 + Re[hv]),
    "A2", 57/100 Sqrt[y]/(1/2 + Re[hv]) + 17/10 y/(1 + Re[hv])];
(* numeric-only integrand (no symbolic piecewise preprocessing: run 1 of g5-b hit spurious overflows there), explicit limits *)
intN[f_, lo_, hi_, brk_] := Module[{pts = N[Union[Select[Join[{lo, hi}, brk], lo <= # <= hi &]]], gN, xx},
   gN[xx_?NumericQ] := N[f[xx]];
   If[Length[pts] < 2 || hi <= lo, 0,
    Total[Table[With[{a = pts[[j]], b = pts[[j + 1]]},
       NIntegrate[gN[xx], {xx, a, b}, Method -> "GaussKronrodRule", WorkingPrecision -> MachinePrecision, PrecisionGoal -> 6, AccuracyGoal -> Infinity,
        MaxRecursion -> 30]], {j, Length[pts] - 1}]]]];
brkAll = {38, 77/2, 39, 79/2, 119/3, 40, 81/2, 41, 83/2, 167/4, 42, 85/2, 43, 44, 46};
boundTerms[path_, spl_, hv_, tv_] := Module[{terms = {}, t = tv},
   (* 1. split crossings: the model tails of the two adjacent corners *)
   Do[Module[{S = c["S"], p = c["below"], pp = c["above"], g = c["g"], hm, v},
      hm = lamHmax[hv, S, t, c["Y1"], c["Y2"]];
      v = hm (topTail[p, g, Exp[(S - p) t], hv] + botTail[pp, g, Exp[(S - pp) t], hv]);
      AppendTo[terms, <|"kind" -> "split tails", "loc" -> S, "val" -> v, "col" -> colCharge[S]|>]], {c, path["cross"]}];
   (* 2. verticals on split lines: rest deviation + the corner arm's theta *)
   Do[Module[{S = vv["S"], reg = vv["reg"], g = vv["g"], hm, dn},
      hm = lamHmax[hv, S, t, vv["Y1"], vv["Y2"]];
      dn = dens[reg, g, S, t] + nCor[reg, g] If[reg == 38, Dalpha3[S, t], 2 thetaHat[reg, Exp[(S - reg) t], t]];
      AppendTo[terms, <|"kind" -> "vertical", "loc" -> S, "val" -> Abs[vv["Y2"] - vv["Y1"]] hm dn, "col" -> colCharge[S]|>]], {vv, path["verts"]}];
   (* 3. runs: rest deviation (split at the corner level for the charge) and the corner's own theta error *)
   Do[Module[{reg = r["reg"], lo = r["lo"], hi = r["hi"], Y = r["Y"], g = r["g"], gc = r["gc"], hiE, restLo, restHi, own, ca3},
      hiE = If[hi === Infinity, 52, hi];
      If[reg == 38,
       ca3 = If[r["kind"] === "startC", 1, Abs[pr[gc, al[3]]]];
       own = ca3 intN[Function[x, lamH[hv, x, t, Y] Dalpha3[x, t] t], lo, hiE, brkAll] + ca3 lamH[hv, 38, t, Y] 3 Exp[-t] (t + 10);
       AppendTo[terms, <|"kind" -> "C piece", "loc" -> 38, "val" -> own, "col" -> 7|>],
       restLo = If[dens[reg, g, (lo + hiE)/2, t] == 0, 0, intN[Function[x, lamH[hv, x, t, Y] dens[reg, g, x, t] t], lo, Min[reg, hiE], brkAll]];
       restHi = If[dens[reg, g, (lo + hiE)/2, t] == 0, 0, intN[Function[x, lamH[hv, x, t, Y] dens[reg, g, x, t] t], Max[reg, lo], hiE, brkAll]];
       own = If[nCor[reg, gc] == 0, 0, nCor[reg, gc]] ((Abs[hv] + 2) If[nCor[reg, gc] == 0, 0, intN[Function[x, lamH[hv, x, t, Y] thetaHat[reg, Exp[(x - reg) t], t] t], lo, hiE, brkAll]] +
           If[StringStartsQ[r["kind"], "start"], 4 lamH[hv, reg, t, Y] thetaHat[reg, 1, t], 0] +
           If[hi === Infinity, 2 lamH[hv, hiE, t, Y] thetaHat[reg, Exp[(hiE - reg) t], t] (1 + Abs[hv])/Abs[hv], 0]);
       If[restLo > 0, AppendTo[terms, <|"kind" -> "rest", "loc" -> lo, "val" -> restLo, "col" -> colCharge[lo]|>]];
       If[restHi > 0, AppendTo[terms, <|"kind" -> "rest", "loc" -> Max[reg, lo], "val" -> restHi, "col" -> colOfLev[reg]|>]];
       AppendTo[terms, <|"kind" -> "corner theta", "loc" -> reg, "val" -> own, "col" -> colOfLev[reg]|>]]], {r, path["runs"]}];
   (* 4. the exact J-basis correction of the C values *)
   Do[Module[{cq = N[cp["coef"] /. q -> Exp[I Pi hv], 30], v},
      v = Abs[cq] Abs[kC[hv, tv, 30]] Abs[KCcorr[cp["kind"], hv, tv, 30]];
      AppendTo[terms, <|"kind" -> "KC series", "loc" -> 38, "val" -> v, "col" -> 7|>]], {cp, path["cpieces"]}];
   terms];
boundTotal[terms_] := Total[#["val"] & /@ terms];
boundByCol[terms_] := Table[Total[#["val"] & /@ Select[terms, #["col"] == c &]], {c, 7}];
