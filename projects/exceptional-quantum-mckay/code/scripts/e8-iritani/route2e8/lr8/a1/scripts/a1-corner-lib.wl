(* a1-corner-lib.wl -- lr8/a1: the nine E8 corners at large radius and the exact fixed-point maps for their critical values (the E8 port
   of P/work/route2e7/lr7/a1/e7lr-corner-lib.wl, with the E8 arms {2,1}, {4,5,6,7}, {8} and the four quintic-arm corners derived new).
   The maps are the base system (Levi form of agent lr, all R_i) together with the double-root condition of the corner arm, written in
   NORMALISED unknowns of order 1, so that they run unchanged
     (num) on high-precision numbers at X = X(t) (NUMERICAL: the exact fibre, R_i pruned below 10^-(p+20) of its scale), and
     (ser) on truncated power series in s = e^{-t/2} under the path grading Q_k -> s^{2 d_k} qh[k] (k != 3), Q_3 -> s^2 rh^2, r -> s rh,
           with symbolic qh[k], rh (EXACT): the coefficient of s^m is the part of weighted degree m (delta = s^2).
   Isolated corner p (M_p = Q^{varpi_p - omega_3}): nu := (1/w3)/M_p; lambda = Lambda/kappa_p = M_p (sigma_3 - R_3) - 1/nu.
   Node corners C-+ (w3 = r om, om -> +-1): unknowns base, w2, w4, w8, om; lambda = lambda_C = sigma_3 - r om - R_3.
   base order: i = 1, 2, 4, 5, 6, 7, 8 <-> (aS[1], aS[2], bS[4], bS[3], bS[2], bS[1], gS) = (A1, A2, B4, B3, B2, B1, G).
   THE QUINTIC ARM.  P(v) = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf at mu = b1 v, with al2 = Q7 b2/b1^2, al3 = Q7^2 Q6 b3/b1^3,
   al4 = Q7^3 Q6^2 Q5 b4/b1^4, bf = Q4 Q5^2 Q6^3 Q7^4 w3/b1^5; the small ratios k6 := al3/al2^2 = Q6 b3 b1/b2^2, k5 := al4 al2/al3^2 =
   Q5 b4 b2/b3^2 (al3 = k6 al2^2, al4 = k5 k6^2 al2^3).
     E4&E5 (A1, pair f4 = f5): P = (v^3 - T1 v^2 + T2 v - T3)(v^2 - p1 v + p2), T2 = al2 x2, T3 = al3 x3, p1 = al2 k5 k6 y1, p2 = p1^2/4.
     E5&E6 (A2, f3 = f4 in the triple): P = (v^2 - D1 v + D2)(v^3 - t1 v^2 + t2 v - t3), D2 = al2 p, t1 = al2 k6 q, t2 = t1^2 ap,
            t3 = t1^3 be', be' = b_+(ap) (top double root of y^3 - y^2 + ap y - be').
     E6&E7 (A3, f2 = f3 in the quartic): P = (v - vB)(v^4 - E1 v^3 + E2 v^2 - E3 v + E4), E1 = 1 - vB = al2 mu, bf = al2^4 bh; the top double
            root y of the normalised quartic y^4 - y^3 + A2 y^2 - A3 y + A4, A_k = E_k/E1^k.
     p7    (A4, f1 = f2): the top double root v of P itself (P = P' = 0), the fixed-point form of the wall map. *)

lev = Table[leviR[i], {i, 8}];
Rpoly = Table[Expand[lev[[i]] /. W3 -> 1/Uu], {i, 8}];          (* polynomials in Uu = 1/w3 *)
chkPoly = AllTrue[Rpoly, PolynomialQ[#, Join[baseSyms, {Uu}, QQ]] &];

isCq[nm_] := MemberQ[{"C-", "C+"}, nm];
sgnC[nm_] := If[nm === "C-", 1, -1];
(* ---------------- environments ---------------- *)
xOf[t_, p_] := SetPrecision[-2 Pi I marks/120 + t dd, p + 10];
(* sigma_i: the orbit sum at w = 1, truncated to the weights with 2 (omega_i - omega) . d <= nmax (series) *)
sigTermsLow[i_, nmax_] := Select[orbitOf[i], 2 ((fw[[i]] - #) . dd) <= nmax &];
gradeQ = Join[Table[Qv[k] -> s^(2 dd[[k]]) qh[k], {k, {1, 2, 4, 5, 6, 7, 8}}], {Qv[3] -> s^2 rh^2}];
truncPoly[e_, nn_] := Module[{ex = Expand[e]}, Sum[Coefficient[ex, s, k] s^k, {k, 0, nn}]];
serOf[e_, nn_] := truncPoly[e, nn] + O[s]^(nn + 1);
sigTrunc[i_, nn_] := Total[(Times @@ (QQ^(fw[[i]] - #))) & /@ sigTermsLow[i, nn]] /. gradeQ;
envSer[nn_] := Module[{Qs},
   Qs = Table[If[k == 3, rh^2 s^2, qh[k] s^(2 dd[[k]])] + O[s]^(nn + 1), {k, 8}];
   <|"mode" -> "ser", "NN" -> nn, "Q" -> Qs, "r" -> rh s + O[s]^(nn + 1), "sig" -> Table[serOf[sigTrunc[i, nn], nn], {i, 8}]|>];
RtrIso[nm_, nn_] := Module[{L = levelOf[nm] - 199, Mh},
   Mh = (Times @@ (QQ^mExpOf[nm])) /. gradeQ /. s -> 1;
   Table[truncPoly[(Rpoly[[i]] /. gradeQ) /. Uu -> s^(2 L) Mh nuS, nn], {i, 8}]];
RtrC[nn_] := Table[truncPoly[(Rpoly[[i]] /. gradeQ) /. Uu -> 1/(s rh omS), nn], {i, 8}];
expandSer[x_] := If[Head[x] === SeriesData, MapAt[Expand, x, 3], x];
(* numeric environment at t (precision p): sigma_i truncated where the omitted terms are below 10^-(p+20) (NUMERICAL), and a fast
   evaluator of R_i with the Q-parts precomputed and pruned below 10^-(p+20) times the scale uBound^k of the 1/w3-power *)
rRules = Table[CoefficientRules[Rpoly[[i]], Join[baseSyms, {Uu}, QQ]], {i, 8}];
envNum[t_, p_, nm_] := Module[{x = xOf[t, p], Qs, r, sig, cut, lnQ, uB, ev, ok = True},
   Qs = Exp[-x]; r = Exp[-x[[3]]/2];
   cut = (p + 20) Log[10.];
   sig = Table[Module[{C = orbitOf[i], wts, keep}, wts = (ConstantArray[fw[[i]], Length[C]] - C) . dd;
      keep = Pick[C, Thread[t N[wts] <= cut/1. + 5]];
      Total[Exp[-(ConstantArray[fw[[i]], Length[keep]] - keep) . x]]], {i, 8}];
   uB = If[isCq[nm], 2/Abs[r], 2 Abs[Times @@ (Qs^mExpOf[nm])] 16];
   ev = Table[Module[{cr = rRules[[i]], E, cq, mag, sel},
      E = cr[[All, 1]];
      cq = cr[[All, 2]] Exp[E[[All, 9 ;; 16]] . (-x)];
      mag = Abs[cq] uB^E[[All, 8]];
      sel = Flatten[Position[Thread[mag > 10^-(p + 20)], True]];
      {E[[sel, 1 ;; 8]], cq[[sel]]}], {i, 8}];
   <|"mode" -> "num", "p" -> p, "t" -> t, "x" -> x, "Q" -> Qs, "r" -> r, "sig" -> sig, "uBound" -> uB, "nKept" -> Length /@ ev[[All, 2]],
     "Rfun" -> Function[{base, U}, Module[{lv = Log[Join[base, {U}]]}, Table[If[ev[[i, 2]] === {}, 0, ev[[i, 2]] . Exp[ev[[i, 1]] . lv]], {i, 8}]]]|>];

(* ---------------- b_+-(alpha), H(alpha) = b_-(alpha)/alpha^2 ---------------- *)
bPlusF[env_, a_] := (9 a - 2 - 2 (1 - 3 a)^(3/2))/27;
Hpoly[kmax_, a_] := (2/27) Sum[Binomial[3/2, k] (-3)^k a^(k - 2), {k, 2, kmax}];
HF[env_, a_] := If[env["mode"] === "num", (9 a - 2 + 2 (1 - 3 a)^(3/2))/(27 a^2), Hpoly[Ceiling[env["NN"]/2] + 3, a]];

(* ---------------- one step of the corner map ---------------- *)
Qq[env_, k_] := env["Q"][[k]];
stepIso[nm_, env_, st_, Rf_] := Module[{A1, A2, B4, B3, B2, B1, G, nu = st["nu"], aux = st["aux"], Q1, Q2, Q4, Q5, Q6, Q7, Q8, al0, al2, al3, al4, k5, k6,
    nuN, auxN = st["aux"], Rv, baseN, x2, x3, y1, p1, p2, T1, pp, qq, ap, bep, t1, D1, mu, y, vB, bh, e3h, e2h, A2q, A3q, A4c, v, bfc},
   {A1, A2, B4, B3, B2, B1, G} = st["base"];
   {Q1, Q2, Q4, Q5, Q6, Q7, Q8} = Qq[env, #] & /@ {1, 2, 4, 5, 6, 7, 8};
   al2 = Q7 B2/B1^2; k6 = Q6 B3 B1/B2^2; k5 = Q5 B4 B2/B3^2;
   Switch[nm,
    "p8", nuN = 4/G^2,
    "E2&E1", al0 = Q1 A2/A1^2; nuN = A1/(A2^2 HF[env, al0]),
    "p1", al0 = Q1 A2/A1^2; nuN = 1/(A1^3 bPlusF[env, al0]),
    "E4&E5", x2 = aux["x2"]; x3 = aux["x3"]; y1 = aux["y1"]; T1 = 1 - al2 k5 k6 y1;
     auxN = <|"x2" -> 1 - T1 k5 k6 y1 - al2 k5^2 k6^2 y1^2/4, "x3" -> 1 - x2 k5 y1 - T1 k5^2 k6 y1^2/4, "y1" -> (1 - x2 k5 y1^2/4)/x3|>;
     nuN = 4 B3/(B4^2 x3 y1^2),
    "E5&E6", pp = aux["p"]; qq = aux["q"]; ap = aux["ap"]; t1 = al2 k6 qq; D1 = 1 - t1; bep = bPlusF[env, ap];
     auxN = <|"p" -> 1 - D1 k6 qq - al2 k6^2 qq^2 ap, "q" -> (1 - D1 k6 qq^2 ap - al2 k6^2 qq^3 bep)/pp, "ap" -> k5/(pp qq^2) - D1 k6 qq bep/pp|>;
     nuN = B2^2/(B3^3 pp qq^3 bep),
    "E6&E7", mu = aux["mu"]; y = aux["y"]; vB = 1 - al2 mu; bh = B1^3/(nu B2^4);
     e3h = (k5 k6^2 - al2 bh/vB)/vB; e2h = (k6 - al2 e3h)/vB;
     A2q = e2h/mu^2; A3q = e3h/mu^3; A4c = -(y^4 - y^3 + A2q y^2 - A3q y);
     auxN = <|"mu" -> (1 - al2 e2h)/vB, "y" -> 3/4 + (A3q - 2 A2q y)/(4 y^2)|>;
     nuN = B1^3/(vB mu^4 A4c B2^4),
    "p7", v = aux["v"]; al3 = Q7^2 Q6 B3/B1^3; al4 = Q7^3 Q6^2 Q5 B4/B1^4;
     auxN = <|"v" -> 4/5 - (3 al2 v^2 - 2 al3 v + al4)/(5 v^3)|>;
     bfc = v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v;
     nuN = 1/(B1^5 bfc)];
   Rv = Rf[st["base"], nu];
   baseN = env["sig"][[baseIdx]] - Rv[[baseIdx]];
   <|"base" -> baseN, "nu" -> nuN, "aux" -> auxN, "R3" -> Rv[[3]]|>];
stepC[nm_, env_, st_, Rf_] := Module[{A1, A2, B4, B3, B2, B1, G, w2, w4, w8, om = st["om"], r = env["r"], w3, Q1, Q2, Q4, Q5, Q6, Q7, Q8, Rv, y4},
   {A1, A2, B4, B3, B2, B1, G} = st["base"]; {w2, w4, w8} = st["w"];
   {Q1, Q2, Q4, Q5, Q6, Q7, Q8} = Qq[env, #] & /@ {1, 2, 4, 5, 6, 7, 8};
   w3 = r om; y4 = w3/w4;
   Rv = Rf[st["base"], om];
   <|"base" -> env["sig"][[baseIdx]] - Rv[[baseIdx]],
     "w" -> {A2 - Q2 w3 A1/w2 + Q1 Q2^2 w3^2/w2^2,
       B4 - Q4 B3 y4 + Q4^2 Q5 B2 y4^2 - Q4^3 Q5^2 Q6 B1 y4^3 + Q4^4 Q5^3 Q6^2 Q7 y4^4,
       G - Q8 w3/w8},
     "om" -> sgnC[nm] Sqrt[w2 w4 w8], "R3" -> Rv[[3]]|>];
initState[nm_] := Switch[nm,
   "C-" | "C+", <|"base" -> ConstantArray[1, 7], "w" -> {1, 1, 1}, "om" -> sgnC[nm]|>,
   "E4&E5", <|"base" -> ConstantArray[1, 7], "nu" -> 4, "aux" -> <|"x2" -> 1, "x3" -> 1, "y1" -> 1|>|>,
   "E5&E6", <|"base" -> ConstantArray[1, 7], "nu" -> -27/4, "aux" -> <|"p" -> 1, "q" -> 1, "ap" -> 0|>|>,
   "E6&E7", <|"base" -> ConstantArray[1, 7], "nu" -> 256/27, "aux" -> <|"mu" -> 1, "y" -> 3/4|>|>,
   "p7", <|"base" -> ConstantArray[1, 7], "nu" -> -3125/256, "aux" -> <|"v" -> 4/5|>|>,
   _, <|"base" -> ConstantArray[1, 7], "nu" -> -1/lamStarOf[nm, 0], "aux" -> <||>|>];
lamOfIso[nm_, env_, st_] := Module[{M = Times @@ (env["Q"]^mExpOf[nm])}, M (env["sig"][[3]] - st["R3"]) - 1/st["nu"]];
lamOfC[env_, st_] := env["sig"][[3]] - env["r"] st["om"] - st["R3"];

(* ---------------- drivers ---------------- *)
mapSt[f_, st_] := Association[KeyValueMap[Function[{k, v}, k -> Which[ListQ[v], f /@ v, AssociationQ[v], f /@ v, True, f[v]]], st]];
flatSt[st_] := Flatten[{st["base"], Lookup[st, "nu", {}], Values[Lookup[st, "aux", <||>]], Lookup[st, "w", {}], Lookup[st, "om", {}]}];
solveNum[nm_, env_, maxIt_ : 400] := Module[{st = initState[nm], stN, it = 0, dev = 1, Rf, M, lam, p = env["p"]},
   st = mapSt[SetPrecision[#, p] &, st];
   If[isCq[nm],
    Rf = Function[{base, om}, env["Rfun"][base, 1/(env["r"] om)]],
    M = Times @@ (env["Q"]^mExpOf[nm]); Rf = Function[{base, nu}, env["Rfun"][base, M nu]]];
   While[it < maxIt && dev > 10^-(p - 15),
    stN = If[isCq[nm], stepC[nm, env, st, Rf], stepIso[nm, env, st, Rf]];
    dev = Max[Abs[flatSt[KeyDrop[stN, "R3"]] - flatSt[st]]];
    st = KeyDrop[stN, "R3"]; it++];
   stN = If[isCq[nm], stepC[nm, env, st, Rf], stepIso[nm, env, st, Rf]];
   lam = If[isCq[nm], lamOfC[env, stN], lamOfIso[nm, env, stN]];
   <|"lambda" -> lam, "u" -> Exp[varpiOf[nm] . env["x"]] lam, "state" -> stN, "its" -> it, "dev" -> dev|>];
solveSer[nm_, env_, nIt_] := Module[{st = initState[nm], Rtr, Rf, nn = env["NN"], lam, toS},
   toS[x_] := If[NumericQ[x], x + O[s]^(nn + 1), x];
   st = mapSt[toS, st];
   If[isCq[nm],
    Rtr = RtrC[nn]; Rf = Function[{base, om}, Table[serOf[0, nn] + (Rtr[[i]] /. Join[Thread[baseSyms -> base], {omS -> om}]), {i, 8}]],
    Rtr = RtrIso[nm, nn]; Rf = Function[{base, nu}, Table[serOf[0, nn] + (Rtr[[i]] /. Join[Thread[baseSyms -> base], {nuS -> nu}]), {i, 8}]]];
   Do[st = If[isCq[nm], stepC[nm, env, st, Rf], stepIso[nm, env, st, Rf]]; st = mapSt[expandSer, st], {nIt}];
   lam = If[isCq[nm], lamOfC[env, st], lamOfIso[nm, env, st]];
   <|"lambda" -> expandSer[lam], "state" -> st, "nTermsR" -> (nT /@ Rtr)|>];
