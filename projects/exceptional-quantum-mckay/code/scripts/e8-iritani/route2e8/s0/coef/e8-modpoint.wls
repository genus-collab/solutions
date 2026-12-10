(* e8-modpoint.wls [P] : E8 Iritani form, Stage 0, coef agent (9 Oct 2026).  The E8 analogue of work/route2e7/cert7/e7-modpoint.wls:
   D(Lambda; X) = P(1, Lambda; u(X)) = Disc(u(X) - Lambda e_3) modulo a prime p at a torus point X, EXACTLY and without the T_k data,
   by the FAMILY ROUTE: D(Lambda; X) = Delta(X'(Lambda)) with Delta = prod over the 240 roots of (1 - e^beta) (= P_0(1; u), lem:E8disc)
   and X'(Lambda) the formal family u_i(X') = u_i(X) (i != 3), u_3(X') = u_3(X) - Lambda, solved order by order (J = du/dx invertible
   at X); a polynomial of degree 9 in Lambda (n_3 <= 9 on S: e8-size.wls), so its order-9 Taylor series along the family is D exactly.
   Coordinates: Dynkin-label coordinates x_k = <alpha_k, X>, y_k = e^{x_k} in F_p; a weight w with root coordinates c has
   e^{<w, X>} = prod_k y_k^{c_k} (E8: integer root coordinates, no doubling).  The orbifold point: y_k = zeta120^(-marks_k)
   (<alpha_k, xi> = -2 pi i n_k/120, Section 15).
   u(X) = the eight fundamental characters (project order: dims 3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250)
   from the power sums of the 248 (zero weight x 8 + 240 roots, powers 1..5), of the 3875 (zero x 35, roots x 7, orbit of omega_1
   (2160) x 1, powers 1, 2) and of the 147250 (zero x 370, roots x 111, orbit 2160 x 29, orbit of omega_6 (6720) x 6, orbit of
   omega_8 (17280) x 1), through the E8Char.nb formulas (E8TrFundFormulas of work/roots/chars/e8torus.wl); the orbits are generated
   here by Weyl reflections and compared with the user's weight files roots/Weights*.dat (read only).
   Checks: u(0) = the dimensions; u(xi) = (1,3,0,3,-3,3,-2,-2) (eq:E8cfpt); at a random point det J != 0, the order-10 coefficient
   vanishes and the order-9 coefficient is +-337500 = +-A_9(1) (eq:E8A9; the sign is reported: eq:E8P0 at mu = 1 gives
   D(Lambda; xi) = 337500 (2 - Lambda)^5 (2 + Lambda)^4); D(Lambda; xi) equals that, all ten coefficients; Weyl invariance
   D(Lambda; s_3 X) = D(Lambda; X); controls: the wrong moving coordinate (u_4), a non-Weyl change of X; the cost of one evaluation. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.01]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
endRun[] := (Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
proj = "G:/My Drive/Projects/TypeECRC";
here = DirectoryName[ExpandFileName[First[$ScriptCommandLine]]];
If[! DirectoryQ[here <> "data"], CreateDirectory[here <> "data"]];
gd = Get[proj <> "/scripts/data/e8/e8-group-data.m"];
{Cart, marks, posRoots} = {"Cart", "marks", "posRoots"} /. gd;
Cinv = Inverse[Cart];
chk["E8 group data: 120 positive roots, integral inverse Cartan matrix, marks (2,4,6,5,4,3,2,3)", Length[posRoots] == 120 && MatrixQ[Cinv, IntegerQ] && marks === {2, 4, 6, 5, 4, 3, 2, 3}];
roots = Join[posRoots, -posRoots];
dims = {3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250};
(* ---------- the Weyl orbits (root coordinates; Dynkin labels = Cart . c; s_i c = c - (Cart . c)_i e_i) ---------- *)
orbit[w0_] := Module[{seen, frontier = {w0}, labs, new},
   seen = <|w0 -> True|>;
   While[frontier =!= {},
    labs = frontier . Cart;
    new = DeleteDuplicates[Join @@ Table[frontier - Outer[Times, labs[[All, i]], UnitVector[8, i]], {i, 8}]];
    new = Select[new, ! KeyExistsQ[seen, #] &];
    Do[seen[w] = True, {w, new}];
    frontier = new];
   Keys[seen]];
O240 = orbit[Cinv[[All, 7]]]; O2160 = orbit[Cinv[[All, 1]]]; O6720 = orbit[Cinv[[All, 6]]]; O17280 = orbit[Cinv[[All, 8]]];
Print["e8-modpoint.wls   ", DateString[], ";  orbit sizes of omega_7, omega_1, omega_6, omega_8: ", Length /@ {O240, O2160, O6720, O17280}, tm[]];
chk["the orbit of omega_7 is the root system (240 roots) and the orbits of omega_1, omega_6, omega_8 have 2160, 6720, 17280 elements", Sort[O240] === Sort[roots] && Length /@ {O2160, O6720, O17280} === {2160, 6720, 17280}];
(* the user's weight files (Dynkin labels, multiplicity): read only, compared with the generated orbits *)
wfile[name_] := Module[{rows = Select[Import[proj <> "/roots/" <> name, "Table"], Length[#] == 9 &]}, {rows[[All, 1 ;; 8]] . Cinv, rows[[All, 9]]}];
{wR, mR} = wfile["Weights248.dat"]; {wA, mA} = wfile["Weights3875.dat"]; {wB, mB} = wfile["Weights147250.dat"];
sel[w_, m_, k_] := Sort[Pick[w, m, k]];
zero = ConstantArray[0, 8];
chk["Weights248.dat = the 240 roots (mult 1) + the zero weight (mult 8); total 248", Total[mR] == 248 && sel[wR, mR, 1] === Sort[roots] && sel[wR, mR, 8] === {zero}];
chk["Weights3875.dat = orbit 2160 (mult 1) + roots (mult 7) + zero (mult 35); total 3875", Total[mA] == 3875 && sel[wA, mA, 1] === Sort[O2160] && sel[wA, mA, 7] === Sort[roots] && sel[wA, mA, 35] === {zero} && Union[mA] === {1, 7, 35}];
chk["Weights147250.dat = orbit 17280 (mult 1) + orbit 6720 (mult 6) + orbit 2160 (mult 29) + roots (mult 111) + zero (mult 370); total 147250", Total[mB] == 147250 && sel[wB, mB, 1] === Sort[O17280] && sel[wB, mB, 6] === Sort[O6720] && sel[wB, mB, 29] === Sort[O2160] && sel[wB, mB, 111] === Sort[roots] && sel[wB, mB, 370] === {zero} && Union[mB] === {1, 6, 29, 111, 370}];
(* the weight matrix and the blocks {indices, power} *)
W = Developer`ToPackedArray[Join[roots, O2160, O6720, O17280]];
rR = Range[1, 240]; r2 = Range[241, 2400]; r6 = Range[2401, 9120]; r17 = Range[9121, 26400];
blocks = {{rR, 1}, {rR, 2}, {rR, 3}, {rR, 4}, {rR, 5}, {r2, 1}, {r2, 2}, {r6, 1}, {r17, 1}};
emin = Min[W]; emax = Max[W];
Print["  26400 nonzero weights; root-coordinate range ", {emin, emax}, tm[]];
(* ---------- the prime ---------- *)
args = Rest[$ScriptCommandLine];
p = If[Length[args] >= 1, ToExpression[args[[1]]], Module[{q = 6120 Floor[(2^31 - 2)/6120] + 1}, While[! PrimeQ[q], q -= 6120]; q]];
chk["p is prime, p = 1 mod 6120 (so zeta120 and the 6120th roots of unity exist mod p), p < 2^31", PrimeQ[p] && Mod[p - 1, 6120] == 0 && p < 2^31];
Print["  p = ", p, " (p - 1 = ", FactorInteger[p - 1], ")"];
inv[a_] := PowerMod[a, -1, p]; {inv2, inv6, inv24, inv120} = inv /@ {2, 6, 24, 120};
(* exponentials e^{<w, X>} for the 26400 weights from y (Dynkin-label coordinates) *)
expAt[y_] := Module[{tab = Table[PowerMod[y[[k]], e, p], {k, 8}, {e, emin, emax}]},
   Fold[Mod[#1 #2, p] &, 1, Table[tab[[k, W[[All, k]] - emin + 1]], {k, 8}]]];
(* ---------- truncated series mod p (lists of the coefficients of orders 0..nn) ---------- *)
sMul[a_, b_] := Module[{nn = Length[a] - 1}, Mod[Table[Sum[Mod[a[[k + 1]] b[[n - k + 1]], p], {k, 0, n}], {n, 0, nn}], p]];
sc[c_, s_] := Mod[Mod[c, p] s, p];
(* u from the power-sum series t7 (5 series: trp[7, 1..5]), t1 (2: trp[1, 1..2]), t8 (1: trp[8, 1]) -- E8TrFundFormulas *)
uSerP[t7_, t1_, t8_] := Module[{a1, a2, a3, a4, a5, b1, b2, c1, a11, a111, a1111, u1, u2, u3, u4, u5, u6, u7, u8},
   {a1, a2, a3, a4, a5} = t7; {b1, b2} = t1; c1 = t8[[1]];
   a11 = sMul[a1, a1]; a111 = sMul[a11, a1]; a1111 = sMul[a11, a11];
   u7 = a1;
   u6 = sc[inv2, a11 - 2 a1 - a2];
   u5 = sc[inv6, a111 - 6 a11 - 3 sMul[a1, a2] + 6 a1 + 2 a3];
   u4 = sc[inv24, a1111 - 12 a111 - 6 sMul[a11, a2] + 36 a11 + 12 sMul[a1, a2] + 8 sMul[a1, a3] - 24 a1 + 3 sMul[a2, a2] - 12 a2 - 6 a4];
   u3 = sc[inv120, sMul[a1111, a1] - 20 a1111 - 10 sMul[a111, a2] + 120 a111 - 20 sMul[a2, a3] + 60 sMul[a11, a2] + 20 sMul[a11, a3] - 240 a11 + 120 a1 - 120 sMul[a1, a2] + 15 sMul[a1, sMul[a2, a2]] - 40 sMul[a1, a3] - 30 sMul[a1, a4] + 24 a5];
   u1 = b1;
   u2 = Mod[b1 + sc[inv2, sMul[b1, b1] - b2] - sMul[b1, a1] + c1, p];
   u8 = c1;
   Mod[{u1, u2, u3, u4, u5, u6, u7, u8}, p]];
(* from the nine block sums A[[b]] (series of equal length) to u: the multiplicities of the zero weight and of the orbits *)
uFromBlocks[A_] := Module[{nn = Length[A[[1]]] - 1, one, t7, t1, t8},
   one = UnitVector[nn + 1, 1];
   t7 = Table[Mod[8 one + A[[k]], p], {k, 1, 5}];
   t1 = {Mod[35 one + 7 A[[1]] + A[[6]], p], Mod[35 one + 7 A[[2]] + A[[7]], p]};
   t8 = {Mod[370 one + 111 A[[1]] + 29 A[[6]] + 6 A[[8]] + A[[9]], p]};
   uSerP[t7, t1, t8]];
uAt[E0_] := uFromBlocks[Table[{Mod[Total[PowerMod[E0[[blocks[[b, 1]]]], blocks[[b, 2]], p]], p]}, {b, 9}]][[All, 1]];
(* the Jacobian du/dx (Dynkin-label coordinates): d/dx_kk e^{k <w, X>} = k c_kk e^{k <w, X>}, through the first-order series *)
jacP[E0_] := Transpose[Table[Module[{A},
     A = Table[Module[{idx = blocks[[b, 1]], k = blocks[[b, 2]], Ek}, Ek = PowerMod[E0[[idx]], k, p]; {Mod[Total[Ek], p], Mod[Total[Mod[Mod[k W[[idx, kk]], p] Ek, p]], p]}], {b, 9}];
     uFromBlocks[A][[All, 2]]], {kk, 8}]];
(* the family: D(Lambda; X) mod p to order nn from the 26400 exponentials E0; returns {coefficients 0..nn, det J} or {$Failed, 0} *)
famDiscP[E0_, nn_, mv_: 3] := Module[{J = jacP[E0], dJ, Eb, Sn = {}, rb, A, R, zn, fac, invn},
   dJ = Det[J, Modulus -> p];
   If[dJ == 0, Return[{$Failed, 0}, Module]];
   Eb = Table[{PowerMod[E0[[blocks[[b, 1]]]], blocks[[b, 2]], p]}, {b, 9}];
   Do[
    invn = PowerMod[n, -1, p];
    rb = Table[Module[{k = blocks[[b, 2]], idx = blocks[[b, 1]]},
       If[n == 1, 0 Eb[[b, 1]], Mod[Mod[Sum[Mod[Mod[m k Sn[[m]][[idx]], p] Eb[[b, n - m + 1]], p], {m, 1, n - 1}], p] invn, p]]], {b, 9}];
    A = Table[Append[Table[Mod[Total[Eb[[b, jj]]], p], {jj, 1, n}], Mod[Total[rb[[b]]], p]], {b, 9}];
    R = uFromBlocks[A][[All, n + 1]];
    zn = LinearSolve[J, Mod[-R - If[n == 1, UnitVector[8, mv], 0], p], Modulus -> p];
    AppendTo[Sn, Mod[W . zn, p]];
    Do[Module[{k = blocks[[b, 2]], idx = blocks[[b, 1]]}, AppendTo[Eb[[b]], Mod[rb[[b]] + Mod[Mod[k Sn[[n]][[idx]], p] Eb[[b, 1]], p], p]]], {b, 9}], {n, 1, nn}];
   fac = Fold[sMul, UnitVector[nn + 1, 1], Table[Mod[Join[{1 - Eb[[1, 1, jj]]}, -Table[Eb[[1, n + 1, jj]], {n, 1, nn}]], p], {jj, 240}]];
   {fac, dJ}];
(* ---------- checks ---------- *)
E0one = ConstantArray[1, 26400];
chk["u(0) = the dimensions (3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250) mod p: the formulas and the multiplicities", uAt[E0one] === Mod[dims, p]];
g = PrimitiveRoot[p]; z120 = PowerMod[g, (p - 1)/120, p];
chk["zeta120 has exact order 120 mod p", PowerMod[z120, 60, p] == p - 1 && PowerMod[z120, 40, p] != 1 && PowerMod[z120, 24, p] != 1];
yXi = Table[PowerMod[z120, -marks[[k]], p], {k, 8}];
E0xi = expAt[yXi];
uXi = uAt[E0xi];
chk["u(xi) = (1, 3, 0, 3, -3, 3, -2, -2) mod p (eq:E8cfpt) at y_k = zeta120^(-marks_k)", uXi === Mod[{1, 3, 0, 3, -3, 3, -2, -2}, p]];
hm = posRoots . marks;
chk["xi is off the walls: e^beta(xi) = zeta120^(-m_beta) != 1 for every root; on R+ 1 <= m_beta <= 119 with 78 distinct values and exactly two roots with m_beta = 60 (Section 15)", AllTrue[E0xi[[rR]], # != 1 &] && Min[hm] >= 1 && Max[hm] <= 119 && Length[Union[hm]] == 78 && Count[hm, 60] == 2];
c9p = Mod[337500, p]; c9m = Mod[-337500, p];
SeedRandom[8];
yR = RandomInteger[{2, p - 2}, 8];
E0R = expAt[yR];
t1 = AbsoluteTime[]; resR = famDiscP[E0R, 10]; dtR = AbsoluteTime[] - t1;
Print["  random point: det J = ", resR[[2]], ";  D coefficients (orders 0..10) mod p: ", resR[[1]], ";  time (order 10) ", Round[dtR, 0.001], " s"];
chk["random point: det J != 0 mod p, the order-10 Taylor coefficient of Delta(X'(Lambda)) vanishes and the order-9 coefficient is +-337500 = +-A_9(1) (eq:E8A9 at mu = 1)", resR[[2]] != 0 && resR[[1, 11]] == 0 && MemberQ[{c9p, c9m}, resR[[1, 10]]]];
signA9 = Which[resR[[1, 10]] == c9p, "+337500", resR[[1, 10]] == c9m, "-337500", True, "neither"];
Print["  the measured top coefficient a_9 = [Lambda^9] D(Lambda; X) is ", signA9, " (eq:E8A9 as printed: +337500 at mu = 1; eq:E8P0 at mu = 1: -337500 (Lambda - 2)^5 (Lambda + 2)^4 = +337500 (2 - Lambda)^5 (2 + Lambda)^4)"];
resX = famDiscP[E0xi, 10];
target = Mod[CoefficientList[337500 (2 - L)^5 (2 + L)^4, L], p];
Print["  xi: det J = ", resX[[2]], ";  D mod p = ", resX[[1]], ";  target 337500 (2 - L)^5 (2 + L)^4: ", target];
chk["at xi: D(Lambda; xi) = 337500 (2 - Lambda)^5 (2 + Lambda)^4 mod p (eq:E8P0 at mu = 1; all ten coefficients) and the order-10 coefficient vanishes", resX[[1, 1 ;; 10]] === target && resX[[1, 11]] == 0];
(* Weyl invariance: s_3 X in Dynkin-label coordinates: x'_j = x_j - Cart[[j, 3]] x_3 *)
i0 = 3; yW = Table[Mod[yR[[j]] PowerMod[yR[[i0]], -Cart[[j, i0]], p], p], {j, 8}];
resW = famDiscP[expAt[yW], 9];
chk["Weyl invariance: D(Lambda; s_3 X) = D(Lambda; X) at the random point, all ten coefficients (u is W-invariant; every intermediate differs)", resW[[1]] === resR[[1, 1 ;; 10]]];
ctrl["a non-Weyl change of the point (y_1 -> y_1^2) changes D(Lambda; X)", Module[{yC = yR}, yC[[1]] = Mod[yR[[1]]^2, p]; famDiscP[expAt[yC], 9][[1]] =!= resR[[1, 1 ;; 10]]]];
ctrl["with u_4 instead of u_3 as the moving coordinate the order-10 coefficient does not vanish or the order-9 coefficient is not +-337500 (the degree test is not vacuous)", Module[{r = famDiscP[E0R, 10, 4]}, r[[1, 11]] != 0 || ! MemberQ[{c9p, c9m}, r[[1, 10]]]]];
(* ---------- timings ---------- *)
pts = Table[RandomInteger[{2, p - 2}, 8], {5}];
t1 = AbsoluteTime[]; Do[expAt[y], {y, pts}]; dtE = (AbsoluteTime[] - t1)/5;
t1 = AbsoluteTime[]; Do[uAt[expAt[y]], {y, pts}]; dtU = (AbsoluteTime[] - t1)/5;
t1 = AbsoluteTime[]; Do[jacP[expAt[y]], {y, pts}]; dtJ = (AbsoluteTime[] - t1)/5 - dtE;
t1 = AbsoluteTime[]; Do[famDiscP[expAt[y], 9], {y, pts}]; dtF = (AbsoluteTime[] - t1)/5;
t1 = AbsoluteTime[]; Do[famDiscP[expAt[y], 10], {y, pts}]; dtF10 = (AbsoluteTime[] - t1)/5;
Print["  COST per sample point (mean of 5, p = ", p, "): exponentials 26400 weights ", Round[dtE, 0.001], " s;  u(X) ", Round[dtU, 0.001], " s;  Jacobian ", Round[dtJ, 0.001], " s;  D(Lambda; X) to order 9 (family route, incl. exponentials and Jacobian) ", Round[dtF, 0.001], " s;  to order 10 ", Round[dtF10, 0.001], " s"];
(* a 26-bit prime for comparison (machine arithmetic either way) *)
p26 = Module[{q = 6120 Floor[(2^26 - 2)/6120] + 1}, While[! PrimeQ[q], q -= 6120]; q];
Module[{pSave = p},
  p = p26; {inv2, inv6, inv24, inv120} = inv /@ {2, 6, 24, 120};
  Module[{pts26 = Table[RandomInteger[{2, p - 2}, 8], {5}], tt},
    tt = AbsoluteTime[]; Do[famDiscP[expAt[y], 9], {y, pts26}]; dtF26 = (AbsoluteTime[] - tt)/5;
    chk["p26 = " <> ToString[p26] <> " (= 1 mod 6120, < 2^26): u(0) = the dimensions mod p26 too", uAt[E0one] === Mod[dims, p26]]];
  p = pSave; {inv2, inv6, inv24, inv120} = inv /@ {2, 6, 24, 120}];
Print["  COST per sample point with the 26-bit prime ", p26, ": D to order 9 ", Round[dtF26, 0.001], " s"];
Put[<|"p" -> p, "p26" -> p26, "costExp" -> dtE, "costU" -> dtU, "costJac" -> dtJ, "costFam9" -> dtF, "costFam10" -> dtF10, "costFam9p26" -> dtF26, "signA9" -> signA9, "DxiModp" -> resX[[1]], "DrandomModp" -> resR[[1]], "yR" -> yR|>, here <> "data/e8-modpoint.m"];
endRun[];
