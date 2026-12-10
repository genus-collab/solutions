(* rev-sheet-indep.wls -- REVIEWER's independent checks of the bundle e8-sheet (review round 1, 10 Oct 2026).  Reads the pristine unpack
   review-sheet-r1/unpack/e8-sheet (its vt-arith.wl, e8sheet-lib.wl, curveE8-op.m, e8lg-asv0.m); writes nothing but its log.
   C1  the windows file and the curve file describe the same polynomial: e8lg-asv0.m "A0lists" (the curve at tau = 0) = the coefficient
       lists of P(mu, Lambda; y0) built from curveE8-op.m as the assembly builds it (control: Lambda -> -Lambda differs).
   C2  the obstruction set of the library (zeros of A_9 and coincidences of Lambda_30 with another sheet) equals the zero set of
       dP/dLambda(mu, Lambda_30(mu); y0) computed from the CURVE (not from the factorisation): the numerator is stripped of all cyclotomic
       factors and must leave c mu^k (control: a curve with C_12 in place of one C_15 gives another set).
   C3  dmin and eps per ray by brute force (the semicircle sampled, the obstruction and critical angles from C2), against esGeom.
   C4  the cover: random points of the tube N_m (|Re u| <= 2) lie in a TUBE box of esCover, random points of the closed upper half-disc
       (clean rays, boundary included) in a cover box (control: one box removed is detected); and no box ball |u - c| <= 71 h/100 of any
       of the nine covers meets an obstruction.
   C5  per-box soundness against the curve: for 40 delicate boxes, at 13 points of the ball each, the box bounds A, min B, APB, L, Lup,
       re, dP, dM, r_s, C_s against the true values computed from the curve's coefficient lists at 50 digits (the other eight roots by
       NSolve, |P_Lambda(Lambda_30)| from the coefficients); control: the centre-point bound (h = 0) fails as a box bound somewhere.
   C6  the inequality of both constant sets on the actual curve: e8lg-asv0.m "rouche" samples (exact curves at y = y0 + v), |Delta A_e| <=
       |v| S_e(set 1) max(R^nu, R^nu') and <= |v| S_e(vmax = |v|) max(..) on a grid of mu (control: |v|^2 in place of |v| fails).
   C7  the end bounds: at |Re u| in {2, 2.2, 3, 4}, both signs, Im u in {-0.99 eps, 0, 0.99 eps}, on all nine rays: the true r, C, rRe, rD
       against esEnd's rEnd, cEnd e^{-6 |Re u|}, reEnd, dEnd (set 1 and 2).
   C8  Put's line breaking: 2000 random block-result associations; does '"status" -> "PASSED"' ever split across lines (status.sh greps
       it)?
   C9  the two constant sets recomputed from the raw window table; every exponent nu_e >= 0 (the box bound evaluates max(R^nu, R^nu') at
       the upper bound of |mu| only). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
scr = ExpandFileName[First[$ScriptCommandLine]]; R = ParentDirectory[DirectoryName[scr]];
B = FileNameJoin[{R, "unpack", "e8-sheet"}]; sd = FileNameJoin[{B, "work", "route2e8", "sheet"}];
Print["rev-sheet-indep.wls   ", DateString[], "   ", $Version, ";  bundle ", B];
Get[FileNameJoin[{sd, "vt-arith.wl"}]]; Get[FileNameJoin[{sd, "e8sheet-lib.wl"}]];
asvFile = FileNameJoin[{B, "scripts", "data", "e8", "e8lg-asv0.m"}];
W = esWindows[asvFile]; asv = Get[asvFile];
cd0 = Get[FileNameJoin[{B, "scripts", "data", "e8", "curveE8-op.m"}]]; Pe = "Pe" /. cd0;
P0L = Expand[Sum[(-Lam)^(e - 1) Pe[[e]], {e, Length[Pe]}]];
Acl = Table[PadRight[CoefficientList[Coefficient[P0L, Lam, e], mu], 241], {e, 0, 9}];   (* A_e(mu; y0), e = 0..9 *)
Print["  curve: Lambda-degree ", Exponent[P0L, Lam], ", mu-degree ", Exponent[P0L, mu], tm[]];

(* ---------------- C1 ---------------- *)
Print[""]; Print["=== C1  the windows file and the curve file: the same polynomial at y0", tm[]];
A0 = "A0lists" /. asv; Print["  A0lists dimensions ", Dimensions[A0]];
chk["C1 e8lg-asv0.m A0lists (the curve at tau = 0) = the coefficient lists of P(mu, Lambda; y0) from curveE8-op.m in the assembly's convention", Dimensions[A0] == {10, 241} && A0 === Acl];
ctrl["C1 the lists of P(mu, -Lambda; y0) differ from A0lists", Module[{alt = Table[(-1)^e Acl[[e + 1]], {e, 0, 9}]}, alt =!= A0]];

(* ---------------- C2 ---------------- *)
Print[""]; Print["=== C2  the obstruction set from the curve (dP/dLambda on the sheet Lambda_30)", tm[]];
cycSet[P_] := Module[{g, k, rem, mult = <||>, n, q, ok},
   g = Expand[Numerator[Together[D[P, Lam] /. Lam -> mu^30 + mu^-30]]];
   k = Exponent[g, mu, Min]; rem = Expand[g/mu^k];
   Do[While[Exponent[rem, mu] >= EulerPhi[n] && (q = PolynomialQuotientRemainder[rem, Cyclotomic[n, mu], mu])[[2]] === 0,
       rem = q[[1]]; mult[n] = Lookup[mult, n, 0] + 1], {n, 1, 600}];
   ok = Exponent[rem, mu] == 0;
   {ok, mult, Union[Flatten[Table[Select[Range[0, n - 1], GCD[#, n] == 1 &] 2/n, {n, Keys[mult]}]]]}];
{okC, multC, Scurve} = cycSet[P0L];
Print["  cyclotomic orders and multiplicities in dP/dLambda(Lambda_30): ", Normal[multC], tm[]];
Slib = Union[esQA9, esQCo];
chk["C2 dP/dLambda(mu, Lambda_30; y0) is c mu^k times cyclotomic polynomials only (every zero on |mu| = 1)", okC];
chk["C2 its zero set (" <> ToString[Length[Scurve]] <> " angles) equals the library's obstruction angles esQA9 u esQCo (" <> ToString[Length[Slib]] <> ")", Scurve === Slib];
chk["C2 the library's Lambda_30 = 0 and Lambda_30 = +-2 angles are the zeros of mu^60 + 1 and mu^60 - 1", esQZero === Sort[Table[(2 l + 1)/60, {l, 0, 59}]] && esQCrit === Sort[Table[2 l/60, {l, 0, 59}]]];
ctrl["C2 a curve with C_12 in place of one C_15 factor gives a different zero set",
  Module[{Pm = Expand[Together[P0L (Lam - (-1) (mu^12 + mu^-12))/(Lam - (-1) (mu^15 + mu^-15))]]}, ! TrueQ[cycSet[Pm][[3]] === Slib]]];
Sobst = Union[Scurve, esQZero]; Sall = Union[Sobst, esQCrit];

(* ---------------- C3 ---------------- *)
Print[""]; Print["=== C3  dmin and eps per ray by brute force", tm[]];
relQ[m_, qs_] := Union[Mod[# - m/30 + 1, 2] - 1 & /@ qs];
phis = N[Range[0, 200000] Pi/200000];
coverOf[m_] := coverOf[m] = esCover[esGeom[m]];
bruteD[m_] := Module[{r = esRadius[m], qs = relQ[m, Sall], semi, ds},
   semi = Transpose[{r Cos[phis], r Sin[phis]}];
   ds = Table[Module[{a = N[Pi q, 30]}, Min[Sqrt[r^2 + a^2], Min[Sqrt[(semi[[All, 1]])^2 + (semi[[All, 2]] - a)^2]]]], {q, Select[qs, Abs[#] < 1/5 &]}];
   Min[ds]];
c3 = Table[Module[{g = esGeom[m], db, epsB}, db = bruteD[m]; epsB = Floor[Min[g["r"]/4, db/4, 1/300] 10^6]/10^6;
     Print["  ray ", m, ": dmin library ", N[g["dmin"], 10], ", brute force ", N[db, 10], "; eps library ", g["eps"], ", from the brute-force dmin ", epsB];
     Abs[db - g["dmin"]] < 10^-9 && epsB == g["eps"]], {m, esRaysChosen}];
chk["C3 the least distance from the path to a special point and eps by the E7 rule agree with esGeom on all nine rays", And @@ c3];

(* ---------------- C4 ---------------- *)
Print[""]; Print["=== C4  the cover against random points; no box ball meets an obstruction", tm[]];
SeedRandom[20261010];
randTubePt[g_] := Module[{r = g["r"], eps = g["eps"], L1, L2, s, p, th, rho},
   L1 = 2 - r; L2 = Pi r;
   s = RandomReal[{0, 2 L1 + L2}];
   p = Which[s < L1, {-2 + s, 0}, s < L1 + L2, Module[{ph = Pi - (s - L1)/r}, {r Cos[ph], r Sin[ph]}], True, {r + (s - L1 - L2), 0}];
   th = RandomReal[{0, 2 Pi}]; rho = 0.999 eps Sqrt[RandomReal[]];
   p + rho {Cos[th], Sin[th]}];
randDiscPt[g_] := Module[{r = g["r"], k = RandomInteger[{1, 4}], ph, rho},
   Which[k == 1, {RandomReal[{-r, r}], 0}, k == 2, Module[{a = RandomReal[{0, Pi}]}, {r Cos[a], r Sin[a]}],
     True, (ph = RandomReal[{0, Pi}]; rho = r Sqrt[RandomReal[]]; {rho Cos[ph], rho Sin[ph]})]];
boxesOf[g_, p_] := Module[{h = g["h"], x0, y0, i, j, pts},
   x0 = -esX0 - h; y0 = -g["eps"] - h; i = (p[[1]] - x0)/h; j = (p[[2]] - y0)/h;
   pts = Tuples[{Union[{Floor[i], If[IntegerQ[i], i - 1, Floor[i]]}], Union[{Floor[j], If[IntegerQ[j], j - 1, Floor[j]]}]}];
   Table[{x0 + (ij[[1]] + 1/2) h, y0 + (ij[[2]] + 1/2) h}, {ij, pts}]];
c4 = Table[Module[{g = esGeom[m], bx, kindOf, nT = 0, nD = 0, badT = 0, badD = 0, firstBox = None},
     bx = coverOf[m]; kindOf = Association[Thread[bx[[All, 1 ;; 2]] -> bx[[All, 3]]]];
     Do[Module[{p = Rationalize[randTubePt[g], 10^-14], cs},
        If[Abs[p[[1]]] <= 2, nT++; cs = boxesOf[g, p];
         If[firstBox === None, firstBox = {p, cs}];
         If[! AnyTrue[cs, Lookup[kindOf, Key[#], 0] == 1 &], badT++]]], {4000}];
     If[g["clean"], Do[Module[{p = Rationalize[randDiscPt[g], 10^-14], cs},
         If[p[[2]] < 0, p = {p[[1]], 0}]; If[p[[1]]^2 + p[[2]]^2 > g["r"]^2, p = p (1 - 10^-12)];
         nD++; cs = boxesOf[g, p]; If[! AnyTrue[cs, Lookup[kindOf, Key[#], 0] > 0 &], badD++]], {4000}]];
     Print["  ray ", m, ": ", nT, " tube points (", badT, " outside a tube box), ", nD, " half-disc points (", badD, " outside the cover)", tm[]];
     {badT == 0 && badD == 0 && nT > 3000, firstBox, kindOf}], {m, {0, 17, 49, 35, 8}}];
chk["C4 every random point of the tube (|Re u| <= 2) lies in a tube box and every random point of the closed half-disc in a cover box (rays 0, 17, 49, 35, 8)", And @@ c4[[All, 1]]];
ctrl["C4 the cover of ray 0 with the box of the first sampled tube point removed misses that point",
  Module[{fb = c4[[1, 2]], ko = c4[[1, 3]]}, ko = KeyDrop[ko, fb[[2]]]; ! AnyTrue[fb[[2]], Lookup[ko, Key[#], 0] == 1 &]]];
c4b = Table[Module[{g = esGeom[m], bx, qs, cx, cy, h, rr, dmin2 = Infinity, rat},
     bx = coverOf[m]; h = g["h"]; qs = Select[relQ[m, Sobst], Abs[#] < 1/2 &];
     cx = N[bx[[All, 1]]]; cy = N[bx[[All, 2]]]; rr = N[71 h/100];
     Do[dmin2 = Min[dmin2, Min[cx^2 + (cy - N[Pi q])^2]], {q, qs}];
     rat = Sqrt[dmin2]/rr;
     Print["  ray ", m, ": ", Length[bx], " boxes; least distance from a box centre to an obstruction = ", N[rat, 6], " x the ball radius 71 h/100", tm[]];
     rat > 1.001], {m, esRaysChosen}];
chk["C4 no box ball |u - c| <= 71 h/100 of the nine covers contains an obstruction (zeros of A_9, coincidences, Lambda_30 = 0), with margin", And @@ c4b];

(* ---------------- C5 ---------------- *)
Print[""]; Print["=== C5  per-box soundness against the curve (50 digits)", tm[]];
hornerN[cl_, z_] := Fold[#1 z + #2 &, 0, Reverse[cl]];
SE = W["SE"]; nuLo = W["nuLo"]; nuHi = W["nuHi"];
truth[m_, u_] := Module[{muN = N[Exp[I Pi m/30 + u], 90], a, L30, roots, others, Pd, A9v, Lmin, Fv, rho0, r, Cs, rRe, dP, dM, R},
   a = Table[hornerN[N[Acl[[e + 1]], 90], muN], {e, 0, 9}]; L30 = muN^30 + muN^-30; R = Abs[muN];
   roots = Lam /. NSolve[Sum[a[[e + 1]] Lam^e, {e, 0, 9}] == 0, Lam, WorkingPrecision -> 80];
   others = Drop[roots, {First[Ordering[Abs[roots - L30], 1]]}];
   Pd = Abs[Sum[e a[[e + 1]] L30^(e - 1), {e, 1, 9}]]; A9v = Abs[a[[10]]];
   Lmin = Min[Abs[others - L30]];
   Fv = Table[Sum[(6/5)^e Abs[L30]^e SE[[s, e + 1]] Max[R^nuLo[[e + 1]], R^nuHi[[e + 1]]], {e, 0, 8}], {s, 2}];
   rho0 = Min[Abs[L30]/5, Lmin/3];
   r = Table[rho0 (2/3)^8 Pd/Fv[[s]], {s, 2}];
   Cs = Table[(3/2)^8 Fv[[s]]/Pd/Abs[L30], {s, 2}];
   dP = Abs[L30 - (-1)^m 2]; dM = Abs[L30 + (-1)^m 2];
   <|"A" -> A9v, "Bmin" -> Lmin, "Pd" -> Pd, "L" -> Abs[L30], "re" -> Re[(-1)^m L30], "dP" -> dP, "dM" -> dM, "r" -> r, "C" -> Cs,
     "prodCheck" -> Abs[A9v Times @@ Abs[others - L30]/Pd - 1], "rRe" -> Table[(Re[(-1)^m L30] - 1/4)/((3/2)^8 Fv[[s]]/Pd), {s, 2}],
     "rDraw" -> Table[(Min[dP, dM])/((3/2)^8 Fv[[s]]/Pd), {s, 2}]|>];
pickBoxes[m_] := Module[{g = esGeom[m], bx, qn, tube, disc, sel},
   bx = coverOf[m]; tube = Select[bx, #[[3]] == 1 &]; disc = Select[bx, #[[3]] == 2 &];
   qn = g["qObstNearest"];
   sel = {First[MinimalBy[tube, N[(#[[1]])^2 + (#[[2]] - Pi g["qmin"])^2] &]], First[MinimalBy[tube, N[(#[[1]])^2 + (#[[2]] - Pi qn)^2] &]],
     First[MinimalBy[tube, N[Abs[#[[1]]] + Abs[#[[2]] - g["r"] - g["eps"]]] &]], First[tube], Last[tube]};
   If[disc =!= {}, sel = Join[sel, {First[MinimalBy[disc, N[Norm[#[[1 ;; 2]]]] &]], First[MinimalBy[disc, N[(#[[1]])^2 + (#[[2]] - Pi qn)^2] &]]}]];
   {g, DeleteDuplicates[sel]}];
c5rows = {}; ctrlHits = 0; ratios = {};
Do[Module[{gs = pickBoxes[m], g, sel},
   {g, sel} = gs;
   Do[Module[{c = b[[1 ;; 2]], h = g["h"], bb, bb0, pts, tr, okb, rmin, rminC},
      bb = esBoxBound[m, c, h, W]; bb0 = esBoxBound[m, c, 0, W];
      pts = Join[{c}, Table[c + (71/100) h {Cos[2 Pi k/4 + 1/7], Sin[2 Pi k/4 + 1/7]} 999/1000, {k, 0, 3}],
        Table[Rationalize[c + (71/100) h RandomReal[{0, 0.999}] {Cos[#], Sin[#]} &[RandomReal[{0, 2 Pi}]], 10^-20], {8}]];
      tr = Table[truth[m, N[p[[1]] + I p[[2]], 90]], {p, pts}];
      cmpNames = {"A", "minB", "APB", "L", "Lup", "re", "dP", "dM", "r1", "r2", "C1", "C2", "rRe1", "rRe2", "rD1", "rD2", "prod"};
      cmpOf[t_] := {bb["A"] <= t["A"], Min[bb["B"]] <= t["Bmin"], bb["APB"] <= t["Pd"], bb["L"] <= t["L"], t["L"] <= bb["Lup"],
            bb["re"] <= t["re"], bb["dP"] <= t["dP"], bb["dM"] <= t["dM"],
            bb["r"][[1]] <= t["r"][[1]], bb["r"][[2]] <= t["r"][[2]], bb["C"][[1]] >= t["C"][[1]], bb["C"][[2]] >= t["C"][[2]],
            bb["rRe"][[1]] <= t["rRe"][[1]], bb["rRe"][[2]] <= t["rRe"][[2]], bb["rD"][[1]] <= t["rDraw"][[1]]/2, bb["rD"][[2]] <= t["rDraw"][[2]]/2, t["prodCheck"] < 10^-12};
      cmpAll = cmpOf /@ tr;
      okb = AllTrue[Flatten[cmpAll], TrueQ];
      If[! okb, Print["    failing comparisons: ", Union[Flatten[Table[If[TrueQ[cmpAll[[i, j]]], {}, cmpNames[[j]]], {i, Length[cmpAll]}, {j, Length[cmpNames]}]]], ";  prodCheck max ", N[Max[tr[[All, "prodCheck"]]], 3]]];
      rmin = Min[tr[[All, "r", 1]]]; AppendTo[ratios, rmin/bb["r"][[1]]];
      If[AnyTrue[tr, #["r"][[1]] < bb0["r"][[1]] &], ctrlHits++];
      AppendTo[c5rows, okb];
      If[! okb, Print["    BOX FAILS: ray ", m, ", centre ", N[c, 8], ", kind ", b[[3]], "; box ", N[{bb["A"], Min[bb["B"]], bb["L"], bb["r"]}, 4], "; true min ", N[{Min[tr[[All, "A"]]], Min[tr[[All, "Bmin"]]], Min[tr[[All, "L"]]], rmin}, 4]]]],
     {b, sel}];
   Print["  ray ", m, ": ", Length[sel], " boxes checked", tm[]]], {m, esRaysChosen}];
Print["  true min r / box r (set 1) over the ", Length[ratios], " boxes: from ", N[Min[ratios], 4], " to ", N[Max[ratios], 4]];
chk["C5 on " <> ToString[Length[c5rows]] <> " boxes x 13 points of the ball: every box bound is on the safe side of the true value computed from the curve (A, min B, A prod B = |P_Lambda|, L <= |Lambda_30| <= Lup, re, dP, dM, r_1, r_2, C_1, C_2, rRe, rD); prod over the numeric roots = |P_Lambda|/|A_9| to 1e-12 (80-digit roots; the double roots Lambda_10, Lambda_15 lose half the digits)",
  Length[c5rows] >= 40 && And @@ c5rows];
Print["  (information) the box bound loses at most a factor ", N[Max[ratios], 4], " against the least true r of its sampled points"];
ctrl["C5 the centre-point bound (ball radius 0) is NOT a box bound: it exceeds the true r somewhere in the ball (" <> ToString[ctrlHits] <> " boxes)", ctrlHits > 0];

(* ---------------- C6 ---------------- *)
Print[""]; Print["=== C6  the two constant sets against the actual curve at the rouche samples of e8lg-asv0.m", tm[]];
rs = "rouche" /. asv; Print["  ", Length[rs], " samples; the first: direction ", rs[[1, 1]], ", 1/s = ", rs[[1, 2]], ", dimensions of its lists ", Dimensions[rs[[1, 4]]]];
xs = {-21/10, -1, -3/10, 0, 3/10, 1, 21/10}; ths = {0, 7/10, 21/10, 3, 47/10};
c6 = {}; c6c = {}; maxRat1 = 0; maxRat2 = 0;
Do[Module[{v = smp[[3]], lists = smp[[4]], vinf, SEv},
   vinf = Max[Abs[v]];
   SEv = Table[W["Sm"][[e, 1]] + W["Sm"][[e, 2]] vinf + W["Sm"][[e, 3]] vinf^2 + W["Sm"][[e, 4]] vinf^3, {e, 9}];
   AppendTo[c6, lists[[10]] === Acl[[10]]];
   Do[Module[{muN = N[Exp[x + I th], 50], Rr = N[Exp[x], 50], dA, b1, b2, bq},
      Do[dA = Abs[hornerN[N[lists[[e + 1]] - Acl[[e + 1]], 50], muN]];
        b1 = vinf SE[[1, e + 1]] Max[Rr^nuLo[[e + 1]], Rr^nuHi[[e + 1]]];
        b2 = vinf SEv[[e + 1]] Max[Rr^nuLo[[e + 1]], Rr^nuHi[[e + 1]]];
        bq = vinf^2 SEv[[e + 1]] Max[Rr^nuLo[[e + 1]], Rr^nuHi[[e + 1]]];
        maxRat1 = Max[maxRat1, dA/b1]; maxRat2 = Max[maxRat2, dA/b2];
        AppendTo[c6, dA <= b1 && dA <= b2]; AppendTo[c6c, dA > bq], {e, 0, 8}]], {x, xs}, {th, ths}]], {smp, rs}];
Print["  max |Delta A_e| / bound: set 1 ", N[maxRat1, 4], ", the v0-scaled form with vmax = |v| ", N[maxRat2, 4], tm[]];
chk["C6 at every rouche sample (A_9 unchanged) and every grid point, |Delta A_e| <= |v| S_e(set 1) max(R^nu, R^nu') and <= |v| S_e(vmax = |v|) max(R^nu, R^nu') (" <> ToString[Length[c6]] <> " comparisons)", And @@ c6];
ctrl["C6 with |v|^2 in place of |v| the bound fails somewhere (the samples are in the first-order regime and the comparison can fail)", Or @@ c6c];

(* ---------------- C7 ---------------- *)
Print[""]; Print["=== C7  the end bounds against the true quantities at |Re u| >= 2", tm[]];
Dtest = 9/100;
c7 = {}; worst = {Infinity, Infinity, Infinity, Infinity};
Do[Module[{g = esGeom[m], E = Table[esEnd[SE[[s]], nuHi, esGeom[m]["eps"], Dtest], {s, 2}]},
   Do[Module[{u = N[sg X + I y, 90], t, aX = X},
      t = truth[m, u];
      Do[Module[{ok},
         ok = t["r"][[s]] >= E[[s]]["rEnd"] && t["C"][[s]] <= E[[s]]["cEnd"] Exp[-6 aX] && t["rRe"][[s]] >= E[[s]]["reEnd"] &&
           (Min[t["dP"], t["dM"]] - Dtest/2)/(t["C"][[s]] t["L"]) >= E[[s]]["dEnd"];
         worst = MapThread[Min, {worst, {t["r"][[s]]/E[[s]]["rEnd"], E[[s]]["cEnd"] Exp[-6 aX]/t["C"][[s]], t["rRe"][[s]]/E[[s]]["reEnd"],
              (Min[t["dP"], t["dM"]] - Dtest/2)/(t["C"][[s]] t["L"])/E[[s]]["dEnd"]}}];
         AppendTo[c7, ok]], {s, 2}]], {X, {2, 22/10, 3, 4}}, {sg, {-1, 1}}, {y, {-99/100 g["eps"], 0, 99/100 g["eps"]}}]], {m, esRaysChosen}];
Print["  least ratios true/end bound over the points {r, C (bound/true), rRe, rD}: ", N[worst, 4], tm[]];
chk["C7 the exact end bounds hold at the sampled end points of all nine rays (" <> ToString[Length[c7]] <> " comparisons, both sets)", And @@ c7];

(* ---------------- C8 ---------------- *)
Print[""]; Print["=== C8  Put's line breaking of the block result (status.sh greps '\"status\" -> \"PASSED\"')", tm[]];
tmpF = FileNameJoin[{$TemporaryDirectory, "rev-put-" <> ToString[$ProcessID] <> ".m"}]; splits = 0;
rr[] := RandomInteger[{1, 10^RandomInteger[{1, 40}]}]/RandomInteger[{1, 10^RandomInteger[{0, 40}]}];
Do[Module[{a = <|"id" -> RandomInteger[112], "name" -> "blk-" <> IntegerString[RandomInteger[112], 10, 3], "m" -> 49, "kind" -> "clean", "r" -> 1/75,
      "eps" -> 951/500000, "h" -> 951/1000000, "block" -> 2, "nblocks" -> 6, "first" -> RandomInteger[30000], "last" -> RandomInteger[30000],
      "nBoxesRay" -> 25561, "mode" -> "FULL", "nBoxes" -> RandomInteger[5000], "nTube" -> RandomInteger[5000], "nDisc" -> RandomInteger[300],
      "nFailedBall" -> 0, "nBadA" -> 0, "nBadC" -> 0, "rTube" -> {rr[], rr[]}, "rDisc" -> If[RandomInteger[1] == 1, {rr[], rr[]}, None],
      "cTube" -> {rr[], rr[]}, "cDisc" -> None, "rRe" -> {rr[], rr[]}, "rD" -> {rr[], rr[]}, "reMin" -> rr[], "dMin" -> rr[], "Amin" -> rr[], "Bmin" -> rr[],
      "Lmin" -> rr[], "argMinR" -> RandomInteger[40000], "control" -> {RandomChoice[{0, 1/90, -1/210, 1/150}], {rr[], 0, rr[], {0, 0}}},
      "checks" -> {RandomChoice[{10, 14}], 0, RandomChoice[{1, 3}], RandomChoice[{1, 3}]}, "status" -> "PASSED", "secondsPerBox" -> RandomReal[], "seconds" -> RandomReal[1000]|>, txt},
   Put[a, tmpF]; txt = Import[tmpF, "Text"]; If[! StringContainsQ[txt, "\"status\" -> \"PASSED\""], splits++]], {2000}];
Quiet[DeleteFile[tmpF]];
Print["  in 2000 random associations '\"status\" -> \"PASSED\"' was split across lines ", splits, " times"];
chk["C8 (information) Put kept '\"status\" -> \"PASSED\"' on one line in all 2000 trials (otherwise status.sh can misreport a passed block as failed)", splits == 0];

(* ---------------- C9 ---------------- *)
Print[""]; Print["=== C9  the constant sets from the raw table; the exponents", tm[]];
win = "windows" /. asv; v0 = 1/10^12;
raw = Table[Module[{S = Table[Select[win, #[[1]] == mm && #[[2]] == e &][[1, 5]], {mm, 4}]}, {Total[S], S[[1]] + S[[2]] v0 + S[[3]] v0^2 + S[[4]] v0^3}], {e, 0, 8}];
chk["C9 set 1 and set 2 of the library equal the raw-table sums (set 1: sum of the four orders; set 2: the v0-polynomial)", raw[[All, 1]] === SE[[1]] && raw[[All, 2]] === SE[[2]]];
Print["  set 1: ", ScientificForm[N[SE[[1]], 4]]]; Print["  set 2: ", ScientificForm[N[SE[[2]], 4]]];
chk["C9 every window exponent of every order is >= 0 (so max(R^nu, R^nu') is increasing in R and its value at the upper bound of |mu| is safe)", Min[Cases[win[[All, 3]], _Integer]] >= 0];
chk["C9 the S_e^(m) of set 2 are dominated by the first order (S_e(v0)/S_e^(1) < 1 + 10^-6)", AllTrue[Range[9], SE[[2, #]]/W["Sm"][[#, 1]] < 1 + 10^-6 &]];

Print[""]; Print["=== SUMMARY", tm[]];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
