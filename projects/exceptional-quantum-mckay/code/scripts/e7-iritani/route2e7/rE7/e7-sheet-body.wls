(* e7-sheet.wls -- exact R_E7, STEP 2a: the E7 Part-B sheet lemma (E6 write-up lem:E6Irays (a), (b)) for Part B's eight chosen rays,
   with every inequality certified (exact integer / rational arithmetic; ball arithmetic of the pinned vt-arith.wl with outward rounding).

   SETTING.  P(mu, Lambda; y) = sum_{n=0}^{3} p_n(mu; y) Lambda^n, the E7 curve of Part B (scripts/data/e7lg/curveE7-raw.m, lambda = -Lambda, u_0 = 1),
   y in C^7 the values of the fundamental characters; y0 := u(xi) = (-2, 3, -3, 0, 1, 0, 0).  Lambda_j(mu) := mu^j + mu^-j (j = 4, 6, 12).
   Ray {k, m} (k in {4, 6}): mu = mu_* e^u, mu_* = e^{i pi m/k}; Lambda_B := Lambda_k = (-1)^m 2 cosh(k u); Part B's path P_u in the u-plane:
   (-inf, -r_k] + the upper half-circle |u| = r_k + [r_k, inf), r_k = 6/(5k); the TUBE N := {u : dist(u, P_u) < eps} (eps per ray, below).
   |y - y0| := max_i |y_i - y0_i|.

   EXACT FACTS.  (E1) p_3 = -mu^22 (mu-1)^2 (mu+1)^2 (mu^2+1)^4 does not depend on y, and P(mu, Lambda; y0) = p_3 prod_j (Lambda - Lambda_j).
   (E2) P(mu, Lambda; y) = mu^56 P(1/mu, Lambda; y) (palindromic).  (E3) the y-dependent coefficients of p_2, p_1, p_0 sit at the mu-powers
   J_2 in [13, 43], J_1 in [6, 50], J_0 in [1, 55].  (E4) for |y - y0| <= 1: |p_n(mu; y) - p_n(mu; y0)| <= |y - y0| E_n(|mu|),
   E_n(R) := sum_{i in J_n} K_{n,i} R^i, K_{n,i} := sum of |Taylor coefficients| of the coefficient polynomial at y0 (exact integers), K_{n,i} = K_{n,56-i}.
   (E5) the special points: zeros of p_3 (mu = 0, +-1, +-i), coincidences Lambda_k = Lambda_j (mu^{k-j} = 1 or mu^{k+j} = 1), Lambda_k = +-2
   (mu^{2k} = 1), Lambda_k = 0 (mu^{2k} = -1) all lie on |mu| = 1 at angles in pi Q; eps := a rational below a quarter of their least distance
   to P_u, below r_k/4 and below 1/(10k) (so 2 cos(k(r_k + eps)) >= 2 cos(1.3) > 1/2 at the top of the tube).

   ROUCHE (per point u of N).  Let A := |p_3|, B_j := |Lambda_k - Lambda_j| (j != k), L := |Lambda_k|, F := (36/25) E_2 L^2 + (6/5) E_1 L + E_0,
   rho0 := min(L/5, B_j/3, B_j'/3).  On |Lambda - Lambda_B| = rho <= rho0: |P(.; y0)| >= (4/9) A B_j B_j' rho and |P(.; y) - P(.; y0)| <= |y - y0| F.
   So if |y - y0| < r(u) := (4/9) A B_j B_j' rho0 / F, P(., mu; y) has exactly one zero Lambda(u; y) in |Lambda - Lambda_B| < rho0, it is simple,
   and |Lambda - Lambda_B| <= rho1 := (9/4) |y - y0| F/(A B_j B_j').  Certified:
     middle |Re u| <= 2: a cover of N by boxes, each enclosed in a ball, lower bounds of A, B, L, upper bounds of L, |mu| (ball arithmetic);
     ends |Re u| >= 2: R := e^{|Re u|} >= 7, explicit monomial bounds (A >= alpha R^34, B_j >= beta_j R^max(k,j), L in [l_-, l_+] R^k,
     F <= Phi R^G), giving r(u) >= r_end R0^gap, gap = 34 + k + max(k,j) + max(k,j') - G >= 1 (palindromy maps Re u <= -2 to Re u >= 2).
   Also certified: Re((-1)^m Lambda) > 1/4 (the decomposition lemma uses the half-plane U := {Re((-1)^m Lambda) > 1/4}, which contains the cluster at (-1)^m 2 and the path and excludes 0 and the other cluster) and |Lambda -+ 2| > D/2 on N (D := the least |Lambda_B -+ 2| over N) for |y - y0| < r_*.

   CONCLUSION (the lemma, per ray): for |y - y0| < r_* (an explicit rational), there is a unique function Lambda(u; y), holomorphic on N x {|y - y0| < r_*},
   with P(Lambda, mu_* e^u; y) = 0 and |Lambda - Lambda_B| < rho0(u) (so |Lambda/Lambda_B - 1| < 1/5); Lambda(u; y0) = Lambda_B;
   |Lambda/Lambda_B - 1| <= C_* |y - y0| on N and <= C_end |y - y0| e^{-gap |Re u|} for |Re u| >= 2; Re((-1)^m Lambda) > 1/4; |Lambda -+ 2| > D/2.
   (Part B (b): the ray period converges absolutely for Re h < 0 and is holomorphic, as |Lambda^h| <= e^{pi |m| |h| + |h|/2} |2 cosh k u|^{Re h} on the
   real part of the path and the half-circle is compact.)
   CONTROLS: a perturbed coefficient breaks (E2); a y-dependent term moved outside J_n is caught by (E3); a tube radius beyond a coincidence point
   gives a box with B = 0 (r = 0: the covering is not vacuous); a wrong component list breaks (E1). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  " <> info]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
PJ = Global`TCProj; WK = Global`TCWork;
Print["e7-sheet.wls   ", DateString[]];
Get[PJ <> "/cluster/e7-track-final/work/route2e7/cert7/tracker/vt-arith.wl"]; $VTBits = 300;
raw = Get[PJ <> "/scripts/data/e7lg/curveE7-raw.m"];
mu = Global`mu; Lam = Global`Lam; uS = Table[Global`u[i], {i, 7}]; dV = Table[Global`d[i], {i, 7}];
PL = Expand[(raw /. Global`u[0] -> 1) /. Global`\[Lambda] -> -Lam /. Global`\[Mu] -> mu];
y0 = {-2, 3, -3, 0, 1, 0, 0};
LamJ[j_] := mu^j + mu^-j;
p3 = -mu^22 (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4;
(* ---------------- exact facts ---------------- *)
chk["(E1) p_3 = -mu^22 (mu-1)^2 (mu+1)^2 (mu^2+1)^4, independent of y", Expand[Coefficient[PL, Lam, 3] - p3] === 0];
chk["(E1) P(mu, Lambda; y0) = p_3 prod_{j = 4, 6, 12} (Lambda - Lambda_j) exactly", Expand[Together[(PL /. Thread[uS -> y0]) - p3 Product[Lam - LamJ[j], {j, {4, 6, 12}}]]] === 0];
ctrl["(E1) with the components {4, 6, 10} in place of {4, 6, 12} the factorisation fails", Expand[Together[(PL /. Thread[uS -> y0]) - p3 Product[Lam - LamJ[j], {j, {4, 6, 10}}]]] =!= 0];
chk["(E2) P(mu, Lambda; y) = mu^56 P(1/mu, Lambda; y) identically in y (palindromic)", Expand[PL - Expand[mu^56 (PL /. mu -> 1/mu)]] === 0];
ctrl["(E2) a perturbed coefficient (+ u_1 mu^3 Lambda) breaks the palindromy", Module[{P2 = PL + uS[[1]] mu^3 Lam}, Expand[P2 - Expand[mu^56 (P2 /. mu -> 1/mu)]] =!= 0]];
coef[n_] := CoefficientList[Coefficient[PL, Lam, n], mu];
depPow[n_] := Flatten[Position[coef[n], c_ /; ! FreeQ[c, Global`u], {1}, Heads -> False]] - 1;
Jn = Association[Table[n -> depPow[n], {n, 0, 3}]];
chk["(E3) the y-dependent coefficients: p_3 none, p_2 in [13, 43], p_1 in [6, 50], p_0 in [1, 55]",
  Jn[3] === {} && Min[Jn[2]] >= 13 && Max[Jn[2]] <= 43 && Min[Jn[1]] >= 6 && Max[Jn[1]] <= 50 && Min[Jn[0]] >= 1 && Max[Jn[0]] <= 55,
  ToString[Table[{n, MinMax[Jn[n]]}, {n, 0, 2}]]];
ctrl["(E3) a y-dependent term moved to the power mu^60 of p_0 is outside J_0", Module[{c0 = CoefficientList[Coefficient[PL + uS[[1]] mu^60, Lam, 0], mu]},
   Max[Flatten[Position[c0, c_ /; ! FreeQ[c, Global`u], {1}, Heads -> False]] - 1] > 55]];
Kn = Association[Table[n -> Association[Table[i -> Module[{c = coef[n][[i + 1]], e},
        e = Expand[(c /. Thread[uS -> y0 + dV]) - (c /. Thread[uS -> y0])];
        Total[Abs[Flatten[CoefficientRules[e, dV][[All, 2]]]]]], {i, Jn[n]}]], {n, 0, 2}]];
chk["(E4) the coefficient bounds K_{n,i} are positive integers and symmetric, K_{n,i} = K_{n,56-i}",
  AllTrue[Range[0, 2], Function[n, AllTrue[Jn[n], IntegerQ[Kn[n][#]] && Kn[n][#] > 0 && MemberQ[Jn[n], 56 - #] && Kn[n][#] == Kn[n][56 - #] &]]]];
Print["  max K_{n,i}: ", Table[{n, Max[Values[Kn[n]]]}, {n, 0, 2}], tm[]];
En[n_, R_] := Total[Table[Kn[n][i] R^i, {i, Jn[n]}]];
(* ---------------- per ray ---------------- *)
chosen = "chosen" /. Get[WK <> "/eki/data/e7lg-rays.m"];
dist[{x_, y_}, r_] := Min[If[Abs[x] >= r, Abs[y], Sqrt[(Abs[x] - r)^2 + y^2]], If[y >= 0, Abs[Sqrt[x^2 + y^2] - r], Sqrt[(Abs[x] - r)^2 + y^2]]];
bPow[b_, n_] := Which[n == 0, {1, 0}, n == 1, b, EvenQ[n], Module[{h = bPow[b, n/2]}, bMul[h, h]], True, bMul[b, bPow[b, n - 1]]];
X0 = 2; R0 = 7;   (* e^2 > 7: for |Re u| >= 2, R := e^{|Re u|} >= 7 *)
chk["e^2 > 7 (the end bounds use R0 = 7 for |Re u| >= 2)", Exp[2] > 7];
rayLemma[{k_, m_}, epsOverride_: None] := Module[{rk = 6/(5 k), J = DeleteCases[{4, 6, 12}, k], th, dth, dmin, eps, h, boxes, musb, res, G, gap, alpha, beta, lm, lp, gam, Phi,
    rEnd, cEnd, reEnd, dEnd, rMid, cMid, reMin, dMin, rRe, rD, rStar, cStar, xs, ys, nb},
   (* the special points: angles theta with mu = e^{i theta}; relative angles theta - pi m/k reduced to (-pi, pi] *)
   th = Join[{0, Pi, Pi/2, -Pi/2}, Flatten[Table[Join[2 Pi Range[0, Abs[k - j] - 1]/Abs[k - j], 2 Pi Range[0, k + j - 1]/(k + j)], {j, J}]],
     Pi Range[0, 2 k - 1]/k, Pi (2 Range[0, 2 k - 1] + 1)/(2 k)];
   dth = Union[Mod[# - Pi m/k + Pi, 2 Pi] - Pi & /@ th];
   dmin = Min[Table[Which[d == 0, rk, d > 0, Abs[d - rk], True, Sqrt[rk^2 + d^2]], {d, dth}]];
   eps = If[epsOverride === None, Floor[Min[rk/4, dmin/4, 1/(10 k)] 10^6]/10^6, epsOverride];
   (* the middle: boxes of side h covering N cap {|Re u| <= X0} *)
   h = eps/2;
   xs = Range[-X0 - h, X0 + h, h]; ys = Range[-eps - h, rk + eps + h, h];
   boxes = Select[Tuples[{xs + h/2, ys + h/2}], dist[N[#], N[rk]] <= N[eps + h] &];   (* selection in machine numbers with the margin h > h/Sqrt[2]; the centres stay exact *)
   musb = bCis2Pi[m/(2 k)];
   (* box bounds through factorisations into linear factors (no long ball products: each |mu - zeta| is one subtraction):
      |p_3| = |mu|^22 |mu-1|^2 |mu+1|^2 |mu-i|^4 |mu+i|^4;  |Lambda_k - Lambda_j| = |mu^|k-j| - 1| |mu^(k+j) - 1| / |mu|^max(k,j);
      |Lambda_k| = |mu^2k + 1| / |mu|^k;  |mu^n - 1| = prod_{zeta^n = 1} |mu - zeta|;  |mu^2k + 1| = prod_{zeta^2k = -1} |mu - zeta|;
      (-1)^m Lambda_B = 2 cosh(k u);  |Lambda_B - (-1)^m 2| = 4 |sinh(k u/2)|^2,  |Lambda_B + (-1)^m 2| = 4 |cosh(k u/2)|^2 *)
   rootsOf1[n_] := rootsOf1[n] = Table[bCis2Pi[l/n], {l, 0, n - 1}];
   rootsOfM1[n_] := rootsOfM1[n] = Table[bCis2Pi[(2 l + 1)/(2 n)], {l, 0, n - 1}];
   lowProd[muB_, zs_] := Times @@ (bAbsLow[bSub[muB, #]] & /@ zs);
   expLo[x_] := Module[{b = bExpR[x]}, Re[b[[1]]] - b[[2]]]; expUp[x_] := Module[{b = bExpR[x]}, Re[b[[1]]] + b[[2]]];
   zI = bCis2Pi[1/4]; zMI = bCis2Pi[3/4];
   res = Table[Module[{rad = 71 h/100, U, xlo, xup, muB, A, Bj, Lup, Llow, mAbs, F, rho0, kU2, eP, eM, ch, sh, re, dP, dM},
       U = {b[[1]] + I b[[2]], rad}; xlo = b[[1]] - rad; xup = b[[1]] + rad;
       muB = bMul[musb, bExp[U]];
       If[muB === $Failed, Return[<|"fail" -> True|>, Module]];
       A = expLo[22 xlo] bAbsLow[bSub[muB, {1, 0}]]^2 bAbsLow[bAdd[muB, {1, 0}]]^2 bAbsLow[bSub[muB, zI]]^4 bAbsLow[bSub[muB, zMI]]^4;
       Bj = Table[lowProd[muB, rootsOf1[Abs[k - j]]] lowProd[muB, rootsOf1[k + j]]/expUp[Max[k, j] xup], {j, J}];
       Llow = lowProd[muB, rootsOfM1[2 k]]/expUp[k xup]; Lup = expUp[k xup] + expUp[-k xlo];
       mAbs = expUp[xup];
       F = 36/25 En[2, mAbs] Lup^2 + 6/5 En[1, mAbs] Lup + En[0, mAbs];
       rho0 = Min[Llow/5, Bj[[1]]/3, Bj[[2]]/3];
       kU2 = bScale[U, k/2]; eP = bExp[kU2]; eM = bExp[bNeg[kU2]];
       If[eP === $Failed || eM === $Failed, Return[<|"fail" -> True|>, Module]];
       ch = bScale[bAdd[eP, eM], 1/2]; sh = bScale[bSub[eP, eM], 1/2];
       re = bLowRe[bScale[bAdd[bMul[eP, eP], bMul[eM, eM]], 1]];            (* 2 cosh(k u) = e^{ku} + e^{-ku} *)
       dP = 4 bAbsLow[sh]^2; dM = 4 bAbsLow[ch]^2;
       <|"r" -> If[F > 0, 4/9 A Bj[[1]] Bj[[2]] rho0/F, Infinity], "C" -> If[A Bj[[1]] Bj[[2]] Llow > 0, 9/4 F/(A Bj[[1]] Bj[[2]] Llow), Infinity],
         "rho1PerDy" -> If[A Bj[[1]] Bj[[2]] > 0, 9/4 F/(A Bj[[1]] Bj[[2]]), Infinity], "re" -> re, "dP" -> dP, "dM" -> dM, "fail" -> False|>], {b, boxes}];
   If[AnyTrue[res, TrueQ[#["fail"]] &], Return[<|"ok" -> False, "why" -> "bExp failed"|>, Module]];
   rMid = Min[res[[All, "r"]]]; cMid = Max[res[[All, "C"]]]; reMin = Min[res[[All, "re"]]]; dMin = Min[Join[res[[All, "dP"]], res[[All, "dM"]]]];
   (* the ends |Re u| >= 2 (R >= R0 = 7), by palindromy both ends *)
   G = Max[Table[Max[Jn[n]] + n k, {n, 0, 2}]]; gap = 34 + k + Total[Max[k, #] & /@ J] - G;
   alpha = (1 - 1/R0)^4 (1 - 1/R0^2)^4;
   beta = Table[(1 - R0^-Abs[k - j]) (1 - R0^-(k + j)), {j, J}];
   lm = 1 - R0^(-2 k); lp = 1 + R0^(-2 k);
   gam = Min[lm/5, beta[[1]]/3, beta[[2]]/3];
   Phi = 36/25 Total[Table[Kn[2][i] lp^2 R0^(i + 2 k - G), {i, Jn[2]}]] + 6/5 Total[Table[Kn[1][i] lp R0^(i + k - G), {i, Jn[1]}]] + Total[Table[Kn[0][i] R0^(i - G), {i, Jn[0]}]];
   rEnd = 4/9 alpha beta[[1]] beta[[2]] gam/Phi R0^gap;
   cEnd = 9/4 Phi/(alpha beta[[1]] beta[[2]] lm);                     (* |Lambda/Lambda_B - 1| <= cEnd |y - y0| R^-gap *)
   reEnd = 4/9 (alpha beta[[1]] beta[[2]]/Phi) ((1 - (k eps)^2/2) - 1/(4 R0^k)) R0^gap;   (* margin for Re((-1)^m Lambda) > 1/4 at the ends *)
   (* the |y - y0| bounds that keep Re((-1)^m Lambda) > 1/4 and |Lambda -+ 2| > dMin/2 in the middle *)
   rRe = Min[Table[If[r["rho1PerDy"] > 0, (r["re"] - 1/4)/r["rho1PerDy"], Infinity], {r, res}]];
   rD = Min[Table[If[r["rho1PerDy"] > 0, (Min[r["dP"], r["dM"]] - dMin/2)/r["rho1PerDy"], Infinity], {r, res}]];
   dEnd = 4/9 (alpha beta[[1]] beta[[2]]/Phi) (lm - (2 + dMin/2)/R0^k) R0^gap;
   rStar = Min[1, rMid, rEnd, rRe, reEnd, rD, dEnd]; cStar = Max[cMid, cEnd];
   <|"ok" -> True, "k" -> k, "m" -> m, "rk" -> rk, "dmin" -> N[dmin], "eps" -> eps, "boxes" -> Length[boxes], "rMid" -> rMid, "rEnd" -> rEnd, "rRe" -> rRe, "reEnd" -> reEnd,
     "rD" -> rD, "dEnd" -> dEnd, "rStar" -> rStar, "cMid" -> cMid, "cEnd" -> cEnd, "cStar" -> cStar, "gap" -> gap, "G" -> G, "reMin" -> reMin, "dMin" -> dMin|>];
out = Table[Module[{r = rayLemma[ray]}, Print["  ray ", ray, ": ", If[TrueQ[r["ok"]], StringJoin["eps = ", ToString[N[r["eps"], 4]], " (least distance of a special point ", ToString[N[r["dmin"], 4]],
       "), ", ToString[r["boxes"]], " boxes; r_mid = ", ToString[N[r["rMid"], 4]], ", r_end = ", ToString[N[r["rEnd"], 4]], ", r(Re) = ", ToString[N[Min[r["rRe"], r["reEnd"]], 4]],
       ", r(+-2) = ", ToString[N[Min[r["rD"], r["dEnd"]], 4]], "; r_* = ", ToString[N[r["rStar"], 4]], "; C_* = ", ToString[N[r["cStar"], 4]], ", decay gap ", ToString[r["gap"]],
       "; min Re((-1)^m Lambda_B) ", ToString[N[r["reMin"], 4]], ", min |Lambda_B -+ 2| ", ToString[N[r["dMin"], 4]]], r["why"]], tm[]]; r], {ray, chosen}];
chk["every chosen ray: the covering succeeded and r_* > 0 (the lemma holds for |y - y0| < r_*)", AllTrue[out, TrueQ[#["ok"]] && #["rStar"] > 0 &]];
chk["every chosen ray: the end bounds decay (gap >= 1: |Lambda/Lambda_B - 1| <= C_end |y - y0| e^{-gap |Re u|} for |Re u| >= 2)", AllTrue[out, #["gap"] >= 1 &],
  ToString[{#["k"], #["gap"]} & /@ out]];
chk["every chosen ray: Re((-1)^m Lambda_B) > 1/4 and Lambda_B != +-2 on the tube (certified minima over the box cover, which contains the tube)", AllTrue[out, #["reMin"] > 1/4 && #["dMin"] > 0 &]];
ctrl["a tube radius beyond the nearest special point (ray {4, 2}, eps = 1/50) meets a coincidence: some box has B = 0, r_* = 0",
  Module[{r = rayLemma[{4, 2}, 1/50]}, ! TrueQ[r["ok"]] || r["rMid"] == 0 || r["rStar"] == 0]];
rStarAll = Min[out[[All, "rStar"]]]; cStarAll = Max[out[[All, "cStar"]]];
Print["  ALL RAYS: r_* = ", N[rStarAll, 6], " (", InputForm[rStarAll], "),  C_* = ", N[cStarAll, 6]];
Put[<|"note" -> "e7-sheet.wls: the E7 Part-B sheet lemma for the 8 chosen rays; per ray eps (tube radius), r_* (radius in |y - y0|_max), C_* (|Lambda/Lambda_B - 1| <= C_* |y - y0|)",
   "rays" -> out, "rStar" -> rStarAll, "cStar" -> cStarAll, "J" -> Jn, "K" -> Kn, "checks" -> {nPass, nFail}|>, WK <> "/route2e7/rE7/data/e7-sheet.m"];
Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
