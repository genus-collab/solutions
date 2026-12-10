(* band-maj.wl -- agent w5-band (E7 large radius, workflow 5, stage D part 2), 7 Oct 2026.
   THE CORNER-FREE BAND OF THE QUARTIC ARM AROUND LEVEL 114: the majorants of the true quartic arm in its tail regime, as expressions
   of the monotone majorant language of d3q-lib.wl (byte copy of LR7D4/d3-quart/d3q-lib.wl, sha256 ce5badd8...), organised as a DAG of
   named nodes (def/nd of d3q-maj.wl, byte copy, sha256 c3fc38bd...).  Loaded AFTER d3q-lib.wl and d3q-maj.wl.

   NORMALISATION (that of the E5&E6 chart):  lambda := Lambda/kappa_{E5&E6} = Q4 Q5^2 lambda_C,  y := |lambda| = e^{(L - 110) t},
   offset s := L - 110 (the band [113, 116] is s in [3, 6]),  delta = e^{-t},  |lambda_C| = y/delta^8 (baseExprs[8] of d3q-maj.wl).
   Quartic arm: f_i = B1 v_i, v_i the roots of P(v) = v^4 - v^3 + al2 v^2 - al3 v + bf, al2 = Q6 B2/B1^2, k5 = Q5 B3 B1/B2^2, al3 = k5 al2^2,
   bh = Q5^2 Q4 w3 B1^2/B2^3, bf = bh al2^3.  q' := -w3/lambda_C - 1, so Q5^2 Q4 w3 = -lambda (1 + q') and bh = -lambda (1 + q') B1^2/B2^3.

   (i)  DEFLATION (the mu-map of chart (d4)): F1(mu) = (vB^2 - k5 al2 vB + al2^2 bh)/vB^3, vB = 1 - al2 mu, on {|mu - 1| <= rmu}.
        |al2^2 bh| <= Kaab = (dl^8 yy + nuBar dl^16) Ka2n^2 Kbhn is kept as ONE monomial group (d3-quart's split |al2| |al2 bh| is unbounded
        above level 114).  P(vB) = 0 and P = (v - vB)(cubic); at v = (1 - vB) y = al2 mu y the cubic is (al2 mu)^3 (y^3 - y^2 + al' y - be'),
        al' = (k5 - al2 bh/vB)/(vB mu^2), be' = bh/(vB mu^3)  (band-a A1).
   (ii) CUBE-ROOT LOCALISATION: for each cube root c of be' put g := 1/c, h := al'/c^2; the map
           T(r) = (1 + g (1 + r)^2 - h (1 + r))^(1/3) - 1   (principal cube root)
        on {|r| <= rr}: |w| := |g (1 + r)^2 - h (1 + r)| <= zB, |T(r)| <= 1 - (1 - zB)^(1/3) <= zB/(3 (1 - zB)), Lip(T) <= (1/3)(1 - zB)^(-1) (2|g|(1 + rr) + |h|).
        A fixed point gives the root y = c (1 + r) of y^3 - y^2 + al' y - be' (band-a A2).  With
           |g| = |be'|^(-1/3) <= yy^(-1/3) G0,     |h| = |al'| |be'|^(-2/3) <= yy^(-1/3) Hs + dl^4 yy^(1/3) H1,
        and the RATE FUNCTION rho := yy^(-1/3) + dl^4 yy^(1/3) = e^{-(L - 110) t/3} + e^{-(122 - L) t/3}:  zB = rho Z0, |r| <= rho R0.
   (iii) PRIMITIVES (for the Cauchy estimates).  With the branch c_k := e^{(ell_E56 + i pi (2k + 1))/3} (B1/(B2 mu)) ((1 + q')/(B1 vB))^(1/3)
        (principal cube root of a number near 1; c_k^3 = be'), the small roots are f_k = Q6 e^{(ell_E56 + i pi (2k+1))/3} ((1+q')/(B1 vB))^(1/3) (1 + r_k):
           log f_k = const_k + ell/3 + E_k,   E_k := (1/3) Log(1 + q') - (1/3) (P1 - c0) + Log(1 + r_k),
        and log f_1 = P1 := Log B1 + Log vB (the big root f1 = B1 vB).  c0 := Log B1^0 + Log vB^0 is the CONSTANT obtained at U = 1/w3 = 0
        (base B^0, the fixed point of B -> sigma - R(B, 0)) and bh = 0 (vB^0 the deflated root of v^4 - v^3 + al2^0 v^2 - al3^0 v).
           |B - B^0|_max <= DBv = Ue LUm/(1 - kap)  (kap = max_j LB_j, LUm = max_j LU_j, of baseExprs[8]),
           |vB - vB^0| <= DvB = Dal2 (1 + mu1) + Ka2 dF/(1 - Lmu),   |P1 - c0| <= DP1 = DBv/(1 - e5) + DvB/(1 - dvF) = dl^12 yy W1p,
           |E_k| <= rho KE.
   (iv) DENSITIES (Cauchy, radius 1/2 in log lambda; on such a disc |lambda| moves by e^{+-1/2}, the level by <= 1/16 for t >= 8):
           |dlog f_1/dlog lambda| <= 2 e^{1/2} (sup W1p) e^{-(122 - L) t},    |dlog f_k/dlog lambda - 1/3| <= 2 e^{1/6} (sup KE) rho.
   All nodes are monotone expressions (non-negative rationals, +, x, positive integer powers, monomials dl^al yy^be and non-decreasing heads),
   so the box evaluator supB of d3q-lib.wl bounds their suprema over {t >= tD, s in [a, b]} in exact rational arithmetic.
   Derivations: REPORT.txt, section 2. *)

(* ---------------- the band ---------------- *)
bandLevels = {113, 116};                                 (* the band in levels *)
bandOff = bandLevels - 110;                              (* offsets s = L - 110: {3, 6} *)
wid = 1/16;                                              (* Cauchy margin: 1/(2 t) <= 1/16 for t >= 8 *)
bandOffW = {bandOff[[1]] - wid, bandOff[[2]] + wid};     (* widened: {47/16, 97/16} *)

(* ---------------- the band majorants ---------------- *)
bandExprs[rmu_, rr_] := bandExprs[rmu, rr] = Module[{tg = "band[" <> ToString[InputForm[{rmu, rr}]] <> "]/", b, q, Ue, e3, e4, e5, kap, LUm,
    K5n, Ka2n, Kbhn, K5, Ka2, Kaab, dv, idv, Pmu, Lmu, mu1, dvF, idvF, imu,
    Ibh, Ibe, G0, H1, Hs, rho, Z0, zB, R0, rB, Lr, Ube, vsmall, ratioS,
    DBn, A2f, K5f, Fa, W1p, W1r, KE, nlq},
   b = baseExprs[8]; q = b["q"]; Ue = b["Ue"];
   {e3, e4, e5} = b["e"][[{3, 4, 5}]];
   (* base: B-Lipschitz (max norm) and U-derivative bounds of the base map B -> sigma - R(B, U) on D *)
   kap = def[tg <> "kap", maxF @@ Table[nd["b8/LB" <> ToString[j]], {j, 6}]];
   LUm = def[tg <> "LUm", maxF @@ Table[nd["b8/LU" <> ToString[j]], {j, 6}]];
   (* the arm coefficients *)
   K5n = def[tg <> "K5n", (1 + e3) (1 + e5) inv1m[e4]^2];                       (* |k5| <= dl^3 K5n *)
   Ka2n = def[tg <> "Ka2n", (1 + e4) inv1m[e5]^2];                              (* |al2| <= dl^4 Ka2n *)
   Kbhn = def[tg <> "Kbhn", (1 + e5)^2 inv1m[e4]^3];                            (* |bh| <= (yy + nuBar dl^8) Kbhn *)
   K5 = def[tg <> "K5", dl^3 K5n]; Ka2 = def[tg <> "Ka2", dl^4 Ka2n];
   Kaab = def[tg <> "Kaab", (dl^8 yy + nuBar dl^16) Ka2n^2 Kbhn];               (* |al2^2 bh| *)
   (* (i) the mu-map *)
   dv = def[tg <> "dv", Ka2 (1 + rmu)]; idv = def[tg <> "idv", inv1m[dv]];        (* |1 - vB| <= dv on the mu-disc *)
   Pmu = def[tg <> "Pmu", dv idv + K5 Ka2 idv^2 + Kaab idv^3];                   (* |F1 - 1| *)
   Lmu = def[tg <> "Lmu", Ka2 idv^2 + 2 K5 Ka2^2 idv^3 + 3 Ka2 Kaab idv^4];      (* |F1'| *)
   mu1 = Pmu;                                                                     (* |mu - 1| at the fixed point *)
   dvF = def[tg <> "dvF", Ka2 (1 + mu1)]; idvF = def[tg <> "idvF", inv1m[dvF]];   (* |1 - vB| at the fixed point *)
   imu = def[tg <> "imu", inv1m[mu1]];
   (* (ii) the cube-root localisation *)
   Ibh = def[tg <> "Ibh", inv1m[q] (1 + e4)^3 inv1m[e5]^2];                      (* >= y/|bh|  (|w3| >= |lambda_C| - nuBar) *)
   Ibe = def[tg <> "Ibe", Ibh (1 + dvF) (1 + mu1)^3];                            (* >= y/|be'| *)
   G0 = def[tg <> "G0", cbrtU[Ibe]];                                             (* |g| <= yy^(-1/3) G0 *)
   H1 = def[tg <> "H1", Ka2n cbrtU[Kbhn] idvF cbrtU[idvF]];                       (* |h| <= yy^(-1/3) Hs + dl^4 yy^(1/3) H1 *)
   Hs = def[tg <> "Hs", dl^3 yy^(-1/3) K5n cbrtU[idvF] cbrtU[Ibh^2] + dl^(20/3) yy^(1/3) cbrtU[nuBar] Ka2n cbrtU[Kbhn] idvF cbrtU[idvF]];
   rho = def[tg <> "rho", yy^(-1/3) + dl^4 yy^(1/3)];                             (* the rate function *)
   Z0 = def[tg <> "Z0", maxF[G0 (1 + rr)^2 + Hs (1 + rr), H1 (1 + rr)]];          (* |w| <= rho Z0 on |r| <= rr *)
   zB = def[tg <> "zB", rho Z0];
   R0 = def[tg <> "R0", (1/3) Z0 inv1m[zB]];                                     (* |r_k| <= rho R0 *)
   rB = def[tg <> "rB", rho R0];                                                 (* = (1/3) zB/(1 - zB): the self-map bound *)
   Lr = def[tg <> "Lr", (1/3) inv1m[zB] rho maxF[2 G0 (1 + rr) + Hs, H1]];        (* Lipschitz constant of T *)
   (* root scales: |small root of P| = |al2 mu c (1 + r)| <= vsmall; |vB| >= 1 - dvF *)
   Ube = def[tg <> "Ube", (1 + nuBar dl^8 yy^(-1)) Kbhn idvF imu^3];              (* >= |be'|/y *)
   vsmall = def[tg <> "vsmall", (dl^4 yy^(1/3) + dl^(20/3) cbrtU[nuBar]) Ka2n (1 + mu1) (1 + rr) cbrtU[Kbhn idvF imu^3]];
   ratioS = def[tg <> "ratioS", vsmall idvF];                                    (* max |small root|/|vB| *)
   (* (iii) the variation of the base (U = 1/w3 -> 0) and of the big root (bh -> 0) *)
   DBn = def[tg <> "DBn", inv1m[q] LUm inv1m[kap]];                               (* DBv = dl^8 yy^-1 DBn >= max_j |B_j - B_j^0| *)
   A2f = def[tg <> "A2f", inv1m[e5]^2 + 2 (1 + e4) inv1m[e5]^3];                  (* Lipschitz of B2/B1^2 (sum of the partials) *)
   K5f = def[tg <> "K5f", ((1 + e5) + (1 + e3)) inv1m[e4]^2 + 2 (1 + e3) (1 + e5) inv1m[e4]^3];   (* Lipschitz of B3 B1/B2^2 *)
   Fa = def[tg <> "Fa", (1 + rmu + K5) idv^2 + 2 K5 Ka2 (1 + rmu) idv^3];        (* |dF1/dal2| at bh = 0 *)
   W1p = def[tg <> "W1p", dl^(-4) yy^(-2) DBn inv1m[e5] +
      (yy^(-2) DBn A2f (1 + mu1) + inv1m[Lmu] ((1 + nuBar dl^8 yy^(-1)) Ka2n^3 Kbhn idv^3 + dl^4 yy^(-2) Ka2n Fa DBn A2f +
          dl^7 yy^(-2) Ka2n^2 idv^2 DBn K5f)) idvF];                              (* |P1 - c0| <= dl^12 yy W1p *)
   W1r = def[tg <> "W1r", dl^8 yy^(2/3) W1p];                                    (* the same normalised by rho: dl^12 yy W1p <= rho W1r *)
   nlq = def[tg <> "nlq", (1/3) nuBar dl^8 yy^(-2/3) inv1m[q]];                  (* (1/3)|Log(1 + q')| <= rho nlq *)
   KE = def[tg <> "KE", nlq + (1/3) W1r + R0 inv1m[rB]];                         (* |E_k| <= rho KE *)
   <|"base" -> b, "q" -> q, "e3" -> e3, "e4" -> e4, "e5" -> e5, "kap" -> kap, "LUm" -> LUm, "Ka2" -> Ka2, "K5" -> K5, "Kaab" -> Kaab,
     "Pmu" -> Pmu, "Lmu" -> Lmu, "mu1" -> mu1, "dvF" -> dvF, "idvF" -> idvF, "G0" -> G0, "H1" -> H1, "Hs" -> Hs, "rho" -> rho, "Z0" -> Z0,
     "zB" -> zB, "R0" -> R0, "rB" -> rB, "Lr" -> Lr, "Ube" -> Ube, "vsmall" -> vsmall, "ratioS" -> ratioS, "DBn" -> DBn, "W1p" -> W1p,
     "W1r" -> W1r, "nlq" -> nlq, "KE" -> KE, "Ibh" -> Ibh, "Kbhn" -> Kbhn, "Ka2n" -> Ka2n, "K5n" -> K5n, "rmu" -> rmu, "rr" -> rr,
     "A2f" -> A2f, "K5f" -> K5f, "Fa" -> Fa, "dv" -> dv, "idv" -> idv, "imu" -> imu|>];

(* the validity conditions of the band chart: {name, expression, threshold} *)
bandConds[bx_] := Join[baseConds[bx["base"]],
   {{"q = nuBar delta^8/y (|q'| <= q)", bx["q"], 1/8},
    {"base: B-Lipschitz kap = max_j LB_j <= 1/2", bx["kap"], 1/2},
    {"(i) mu self-map: |F1 - 1| <= rmu", bx["Pmu"], bx["rmu"]},
    {"(i) mu contraction: |F1'| <= 1/2", bx["Lmu"], 1/2},
    {"(ii) cube-root map: |w| <= zB <= 1/2", bx["zB"], 1/2},
    {"(ii) cube-root self-map: zB/(3 (1 - zB)) <= rr", bx["rB"], bx["rr"]},
    {"(ii) cube-root contraction: Lip(T) <= 1/2", bx["Lr"], 1/2},
    {"root scales: max |small root|/|vB| <= 1/2", bx["ratioS"], 1/2},
    {"(iii) W1p finite (uniformly in t): |P1 - c0| <= dl^12 yy W1p (the normalisation holds)", bx["W1p"], Infinity},
    {"(iii) KE finite (uniformly in t): |E_k| <= rho KE", bx["KE"], Infinity}}];

(* argument bound: |Arg(1 + z)| <= arcsin|z| <= |z|/(1 - |z|) for |z| < 1 *)
argB[e_] := phiF[e];

(* (v) MATCHING AT THE LOWER END with the E5&E6 chart (d4)+(d2) of d3-quart (ex56 = e56Exprs[1/100] of d3q-maj.wl):
   the E5&E6 root with top label t_k is f = B1 (1 - vB)(s' t_k + c'), t_k the A2-model root u^3 - u^2 + lamEx = 0 near
   ct_k := e^{(ell_E56 + theta + i pi (2k+1))/3} (lamEx = lambda e^theta, |theta| <= Theta_E56).  With eta := 1/((1 - epsU) |ct|) the map
   u -> ct (1 - 1/u)^(-1/3) maps {|u/ct - 1| <= epsU} into itself (|u/ct - 1| <= eta/(3 (1 - eta)) =: eu <= epsU) and contracts it
   ((1/3)(1 - eta)^(-4/3)/((1 - epsU)^2 |ct|) <= (1/3) eta/((1 - epsU)(1 - eta)^2)), so t_k = ct_k (1 + ru), |ru| <= eu.  The band root of sector k is
   f_B = B1 (1 - vB) c_k (1 + r_k).  Exactly, s' ct_k/c_k = s' e^{theta/3} (B2 mu/B1) e^{-(1/3) Log((1 + q')/(B1 vB))}, so
   |Arg(f/f_B)| <= Alo := (1/2) arg(1 - 3al') + Theta/3 + arg B2 + arg mu + arg B1 + (1/3)(arg(1+q') + arg B1 + arg vB) + arg(1 + ru) + arg(1 + c'/(s' t_k)) + arg(1 + r_k).
   If Alo + 2 arcsin(rho R0) < 2 pi/3 then f is the sector-k root (the other two band roots are at angle 2 pi/3 +- 2 arcsin(rho R0)). *)
epsU = 1/10;
matchLoExprs[bx_, ex56_] := Module[{tg = "matchLo/", eta, eu, xk, Alo},
   eta = def[tg <> "eta", yy^(-1/3) cbrtU[expF[ex56["Theta"]]] (1/(1 - epsU))];      (* >= 1/((1 - epsU)|ct|), |ct| >= y^(1/3) e^{-Theta/3} *)
   eu = def[tg <> "eu", (1/3) phiF[eta]];                                             (* |t_k/ct_k - 1| *)
   xk = def[tg <> "xk", ex56["Kc"] invSqrt1m[ex56["Kal3"]] eta];                       (* |c'/(s' t_k)| <= |c'| |1/s'| /((1 - epsU)|ct|) *)
   Alo = def[tg <> "Alo", (1/2) argB[ex56["Kal3"]] + (1/3) ex56["Theta"] + argB[bx["e4"]] + argB[bx["mu1"]] + argB[bx["e5"]] +
      (1/3) (argB[bx["q"]] + argB[bx["e5"]] + argB[bx["dvF"]]) + argB[eu] + argB[xk] + argB[bx["rB"]]];
   <|"eta" -> eta, "eu" -> eu, "xk" -> xk, "Alo" -> Alo,
     "contrU" -> def[tg <> "contrU", (1/3) eta inv1m[eta]^2 (1/(1 - epsU))]|>];

(* (v) MATCHING AT THE UPPER END with the p6 chart (d5) of d3-a3: f = b1 M(u), M(u) = S (u + c1)/(1 + c2 u), u_{j+2} the A3-model small
   root near mu_j = e^{(ell_p6 + theta_p6 + i pi (2j+1))/3} = Q6 e^{(ell_E56 + i pi (2j+1))/3} e^{theta_p6/3} (ell_p6 = ell_E56 - 3 x6, Q6 = e^{-x6}).
   For |lam| <= 1/64 (d3a3-c): u = mu_j (1 - u)^(-1/3), |u| <= (6/5)|lam|^(1/3), so |u/mu_j - 1| <= (2/5)|lam|^(1/3)/(1 - (6/5)|lam|^(1/3)).
   |lam| <= |lambda_p6| e^{Theta_p6} = dl^12 yy e^{thB}.  The p6 constants (t-independent maxima over o >= -8, t >= 8; data/local-p6.m):
   thB >= |theta_p6|, Sm1 >= |S - 1|, X1 >= |c1/u|, X2 >= |c2 u| (every model root), b1m >= |b1 - 1|.
   |Arg(f/f_B)| <= Ahi := arg b1 + arg S + thB/3 + arg(1 + ru') + arg(1 + c1/u) + arg(1 + c2 u) + (1/3)(arg(1+q') + arg B1 + arg vB) + arg(1 + r_j). *)
matchHiExprs[bx_, pc_] := Module[{tg = "matchHi/", lamB, l13, rup, Ahi},
   lamB = def[tg <> "lamB", dl^12 yy pc["expTh"]];                                (* >= |lam| = |lamEx_p6| *)
   l13 = def[tg <> "l13", cbrtU[lamB]];
   rup = def[tg <> "rup", (2/5) l13 inv1m[(6/5) l13]];
   Ahi = def[tg <> "Ahi", argB[pc["b1m"]] + argB[pc["Sm1"]] + (1/3) pc["thB"] + argB[rup] + argB[pc["X1"]] + argB[pc["X2"]] +
      (1/3) (argB[bx["q"]] + argB[bx["e5"]] + argB[bx["dvF"]]) + argB[bx["rB"]]];
   (* the big model root: |u_1 - 1| <= (11/10)|lam| (d3a3-c), so |M(u_1)| >= (1 - Sm1)(1 - (11/10) sup lamB)(1 - X1)/(1 + X2)
      (evaluated in the script with the rational constants; not a node, since it is a lower bound) *)
   <|"lamB" -> lamB, "rup" -> rup, "Ahi" -> Ahi|>];
