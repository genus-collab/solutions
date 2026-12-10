(* d3charts.wl -- agent d3-cub (E8).  The bound functions of the base, the node-3 root and the three charts E2&E1, p1, p8, as
   monotone expressions in ep = e^{-t/2}, yP = y, yM = 1/y (y = |lambda|, lambda = Lambda/kappa_p), built from the exact majorants of
   d3lib.wl.  Port of the E7 d3charts.wl (d3-a12, fdc94f94..) with the E8 degrees: |Q1| = delta^2, |Q2| = delta, |Q8| = delta^3.
   Every formula below is derived in REPORT.txt, section 3; the comments give the inequality each expression bounds.

   Common, for a corner at level L_C + k (L_C = 199; k = 1 for E2&E1, 5 for p1, 3 for p8; lambda = M_p lambda_C with |M_p| = delta^k,
   M_p = Q2, Q1^2 Q2, Q8, so |lambda_C| = y/delta^k):
     Yc  = kapY ep^(2k) yM      bound of |1/w3| on the disc D = {|w3 + lambda_C| <= nu}, valid when q <= 1 - 1/kapY  (kapY = 2)
     Yb  = 2 kapY ep^(2k) yM    bound of |1/w| on the Cauchy discs {|w - w3| <= |w3|/2}, w3 in D
     e_j = S_j + M_j(rho0, Yc)  >= |u_j - 1|  (u_j: a1, a2, b4, b3, b2, b1, g) at the base fixed point
     nu  = 1 + S_3 + M_3(rho0, Yc) >= |sigma_3 - R_3| = |w3 + lambda_C|
     q   = nu ep^(2k) yM        >= |w3 + lambda_C|/|lambda_C| = |-w3/lambda_C - 1|
   validity of the base and node lemma (B):  S_j + M_j(rho0, Yb) <= rho0 and lip_j(rho0, Yb) <= 1/2 (base contraction for |w3| >= 1/Yb);
     q <= 1/2;  nodeLip := 2 kapY ep^(2k) yM M_3(rho0, Yb) <= 1/2 (the map w3 -> sigma_3 - lambda_C - R_3(u(w3), 1/w3) contracts D). *)

kapY = 2;
(* raw majorants (exact, all t) and tidied ones (valid for t >= tD: delta <= dBt; used in every evaluation) *)
buildBase[mcap_, dBt_] := (
   rawM = <|"S" -> Table[sigMaj[baseIdx[[j]], {}], {j, 7}], "M" -> Table[majP[RW[[baseIdx[[j]]]]], {j, 7}],
     "L" -> Table[lipP[RW[[baseIdx[[j]]]]], {j, 7}], "S3" -> sigMaj[3, {}], "M3" -> majP[RW[[3]]],
     "S1p" -> sigMaj[1, {UnitVector[8, 1]}], "S2p" -> sigMaj[2, {UnitVector[8, 2]}], "S8p" -> sigMaj[8, {UnitVector[8, 8]}]|>;
   SjM = tidyM[#, mcap, dBt] & /@ rawM["S"];
   MjM = tidyM[#, mcap, dBt] & /@ rawM["M"];
   LjM = tidyM[#, mcap, dBt] & /@ rawM["L"];
   S3M = tidyM[rawM["S3"], mcap, dBt];
   M3M = tidyM[rawM["M3"], mcap, dBt];
   S1pM = tidyM[rawM["S1p"], mcap, dBt];
   S2pM = tidyM[rawM["S2p"], mcap, dBt];
   S8pM = tidyM[rawM["S8p"], mcap, dBt];);
toEY[m_, k_, kap_] := Expand[m /. {dl -> ep^2, YY -> kap ep^(2 k) yM}];

(* the common part for level offset k; returns an Association *)
commonPart[k_] := Module[{e, nu, q, valid = <||>},
   e = Table[toEY[SjM[[j]] + MjM[[j]], k, kapY], {j, 7}];
   nu = 1 + toEY[S3M + M3M, k, kapY];
   q = Expand[nu ep^(2 k) yM];
   Do[valid["baseIn_" <> baseNames[[j]]] = {toEY[SjM[[j]] + MjM[[j]], k, 2 kapY], rho0}, {j, 7}];
   Do[valid["baseLip_" <> baseNames[[j]]] = {toEY[LjM[[j]], k, 2 kapY], 1/2}, {j, 7}];
   valid["q"] = {q, 1 - 1/kapY};
   valid["nodeLip"] = {Expand[2 kapY ep^(2 k) yM toEY[M3M, k, 2 kapY]], 1/2};
   (* uniqueness of the upper root among |w3| >= e^{-t/2}/4 (d3-b B6 (ii)): |lambda_C| >= 2 nu1, nu1 = 1 + S_3 + M_3(rho0, 4/ep) >= |sigma_3 - R_3|
      on |w3| >= ep/4; written as uniq := 2 nu1 delta^k/y <= 1 (every M_3 term K dl^m YY^n gives K 4^n ep^(2m - n), 2m - n >= 1, B6 (i)) *)
   valid["uniq"] = {Expand[2 (1 + Expand[(S3M + M3M) /. {dl -> ep^2, YY -> 4/ep}]) ep^(2 k) yM], 1};
   <|"k" -> k, "e" -> e, "nu" -> nu, "q" -> q, "valid" -> valid|>];

(* ---------------- E2&E1 (A1, pair (e2, e3), E7's chart (d1) verbatim) ----------------
   theta = log(-w3/lC) + log a1 - 2 log a2 + log vB - 2 log(1 - be/(al vB))          (LR8/a1 2.2.1; d3-a A2)
   A    = ep^4 (1 + e2)/(1 - e1)^2                         >= |al| = |Q1 a2/a1^2|   (|Q1| = delta^2)
   boa  = ep^4 y (1 + q)/((1 - e1)(1 - e2))                >= |be/al| = |Q1 Q2 w3/(a1 a2)|   (|w3| <= |lambda_C|(1 + q), |Q1 Q2| = delta^3,
                                                              |lambda_C| = y/delta)
   tau  = (100/81)(A + A boa)                              >= |vB - 1| if tau <= 1/10 (G(v) = 1 - al/v + be/v^2 maps |v - 1| <= tau into itself)
   LipG = (100/81) A + 2 (1000/729) A boa                  >= sup |G'| on that disc (unique simple root vB there)
   beta = boa/(1 - tau)                                    >= |be/(al vB)|
   Theta = Ups(q) + Ups(e1) + 2 Ups(e2) + Ups(tau) + 2 Ups(beta)
   leading form (uniform grading of the Q_k):  theta = thetaLead + O2,  thetaLead = -(2 Q1 lambda + 2 Q2 + Q2/lambda), with the
   first-order parts  x1 = -w3/lC - 1 -> -Q2/lambda;  a1 - 1 -> Q1;  a2 - 1 -> Q2;  vB - 1 -> -Q1;  -be/(al vB) -> Q1 lambda;
   |x - x^(1)| <= X2 (below) and |log(1 + x) - x| <= |x|^2/(2(1 - |x|)). *)
chartE2E1[] := Module[{c = commonPart[1], e1, e2, q, A, boa, tau, LipG, beta, Th, X2, Xs, ns, Th2, v},
   {e1, e2} = c["e"][[{1, 2}]]; q = c["q"];
   A = ep^4 (1 + e2) Inv1m[e1]^2;
   boa = ep^4 yP (1 + q) Inv1m[e1] Inv1m[e2];
   tau = (100/81) (A + A boa);
   LipG = (100/81) A + 2 (1000/729) A boa;
   beta = boa Inv1m[tau];
   Th = Ups[q] + Ups[e1] + 2 Ups[e2] + Ups[tau] + 2 Ups[beta];
   X2 = {Expand[toEY[S3M + M3M, 1, kapY] ep^2 yM],
     toEY[S1pM + MjM[[1]], 1, kapY],
     toEY[S2pM + MjM[[2]], 1, kapY],
     A tau Inv1m[tau] + A boa Inv1m[tau]^2 + ep^4 (2 e1 + e1^2 + e2) Inv1m[e1]^2,
     ep^4 yP (q + e1 + e2 + tau + e1 e2 + e1 tau + e2 tau + e1 e2 tau) Inv1m[e1] Inv1m[e2] Inv1m[tau]};
   Xs = {q, e1, e2, tau, beta}; ns = {1, 1, 2, 1, 2};
   Th2 = Sum[ns[[i]] (X2[[i]] + (1/2) Xs[[i]]^2 Inv1m[Xs[[i]]]), {i, 5}];
   v = c["valid"];
   v["tau"] = {tau, 1/10}; v["LipG"] = {LipG, 1/2}; v["beta"] = {beta, 1/2};
   v["Theta"] = {Th, 1/3};
   <|"name" -> "E2&E1", "k" -> 1, "common" -> c, "Theta" -> Th, "Theta2" -> Th2, "valid" -> v,
     "aux" -> <|"q" -> q, "e1" -> e1, "e2" -> e2, "A" -> A, "boa" -> boa, "tau" -> tau, "beta" -> beta|>,
     "thetaLead" -> -(2 Qv[1] lam + 2 Qv[2] + Qv[2]/lam), "ownRate" -> 1|>];

(* ---------------- p1 (A2, E7's chart (d2) verbatim) ----------------
   theta = log(1 + X) - (3/2) log(1 + W),  1 + X = -w3/lC + c^2 (1 - 2c) a1^3/lambda,  1 + W = (a1 sA)^2 = a1^2 - 3 Q1 a2,
   sA = sqrt(1 - 3 al), c = (1 - sA)/3 = al/(1 + sA)                                       (LR8/a1 2.2.1; d3-a A2)
   A   = ep^4 (1 + e2)/(1 - e1)^2 >= |al|;   C = (A/2)/(1 - 3A/2) = A/(2 - 3A) >= |c|   (Re sA >= sqrt(1 - 3|al|) >= 1 - 3|al|)
   kcY = C^2 (1 + 2C)/y (the leaf ep^8 yM kept together)  >= |c^2 (1 - 2c)|/|lambda|
   Xb  = q + kcY (1 + e1)^3 >= |X|;  w1 = ep^4 + 2 (S1' + M1) + (ep^4 + S1' + M1)^2 + 3 ep^4 e2 >= |W|   (S1' = |sigma_1 - 1 - Q1|)
   Theta = Ups(Xb) + (3/2) Ups(w1)
   Phi: e_i = a1 (sA v_i + c), phi_i := log(1 + c/(sA v_i)).  Every root of v^3 - v^2 + lamEx has |v| >= rs(L), rs^2 (1 + rs) = L = |lamEx|
     (L = |v|^2 |1 - v| <= |v|^2 (1 + |v|)), and 1/rs(L) <= L^{-1/2} + 1/2;  L >= y e^{-Theta} >= y e^{-1/3} (Theta <= 1/3, certified),
     so 1/min|v_i| <= 1/2 + K6 y^{-1/2} (K6 = 11814/10000 >= e^{1/6}, checked);  1/|sA| <= 1/(1 - 3A).
   xPhi = C/(1 - 3A) (1/2 + K6 y^{-1/2})  >= |c/(sA v_i)| for all i
   PhiBar = 2 Ups(xPhi):  |Phi_gamma| <= N(gamma) PhiBar,  N(gamma) = (|a12| + |b12 - a12| + |b12|)/2.
   leading form: thetaLead = (3/2) Q1 + Q1^2/(4 lambda);  X^(1) = Q1^2/(4 lambda), W^(1) = -Q1;
     |X - X^(1)| <= q + [ (ep^8/4)((1 + 2C)(1 + e1)^3 - 1) + (ep^4 H + H^2)(1 + 2C)(1 + e1)^3 ]/y,
        H = |al - Q1|/2 + (3/2) C^2 >= |c - Q1/2|  (c = al/2 + 3c^2/2),  |al - Q1| <= ep^4 (2 e1 + e1^2 + e2)/(1 - e1)^2;
        H = ep^4 Hr with Hr = (1/2)(2 e1 + e1^2 + e2)/(1 - e1)^2 + (3/8) ep^4 (1 + e2)^2/((1 - e1)^4 (1 - 3A/2)^2)  (ep-power explicit);
     |W - W^(1)| <= 2 (S1' + M1) + (ep^4 + S1' + M1)^2 + 3 ep^4 e2. *)
K6 = 11814/10000;
chartP1[] := Module[{c = commonPart[5], e1, e2, q, A, C, Cy, kcY, Xb, z1, w1, Th, xPhi, Hr, X2, W2, Th2, v},
   {e1, e2} = c["e"][[{1, 2}]]; q = c["q"];
   A = ep^4 (1 + e2) Inv1m[e1]^2;
   C = (1/2) A Inv1m[(3/2) A];
   Cy = (1/2) ep^4 yM^(1/2) (1 + e2) Inv1m[e1]^2 Inv1m[(3/2) A];        (* = C y^{-1/2} *)
   kcY = (1/4) ep^8 yM (1 + e2)^2 Inv1m[e1]^4 Inv1m[(3/2) A]^2 (1 + 2 C);   (* = C^2 (1 + 2C)/y *)
   Xb = q + kcY (1 + e1)^3;
   z1 = toEY[S1pM + MjM[[1]], 5, kapY];                                     (* >= |a1 - 1 - Q1| *)
   w1 = ep^4 + 2 z1 + (ep^4 + z1)^2 + 3 ep^4 e2;
   Th = Ups[Xb] + (3/2) Ups[w1];
   xPhi = (1/2) C Inv1m[3 A] + K6 Cy Inv1m[3 A];
   Hr = (1/2) (2 e1 + e1^2 + e2) Inv1m[e1]^2 + (3/8) ep^4 (1 + e2)^2 Inv1m[e1]^4 Inv1m[(3/2) A]^2;
   X2 = q + (1/4) ep^8 yM (2 C + (1 + 2 C) (3 e1 + 3 e1^2 + e1^3)) +
     (ep^8 yM Hr + ep^8 yM Hr^2) (1 + 2 C) (1 + e1)^3;
   W2 = 2 z1 + (ep^4 + z1)^2 + 3 ep^4 e2;
   Th2 = X2 + (1/2) Xb^2 Inv1m[Xb] + (3/2) (W2 + (1/2) w1^2 Inv1m[w1]);
   v = c["valid"];
   v["threeA"] = {3 A, 1/2}; v["Xb"] = {Xb, 1/2}; v["w1"] = {w1, 1/2}; v["xPhi"] = {xPhi, 1/2};
   v["Theta"] = {Th, 1/3};
   <|"name" -> "p1", "k" -> 5, "common" -> c, "Theta" -> Th, "Theta2" -> Th2, "valid" -> v,
     "PhiBar" -> 2 Ups[xPhi], "xPhi" -> xPhi,
     "aux" -> <|"q" -> q, "e1" -> e1, "e2" -> e2, "A" -> A, "C" -> C, "Xb" -> Xb, "w1" -> w1|>,
     "thetaLead" -> (3/2) Qv[1] + Qv[1]^2/(4 lam), "ownRate" -> 2|>];

(* ---------------- p8 (A1 on the quadratic arm {8}) ----------------
   theta = log(-w3/lC) - 2 log g  (LR8/a1 2.2.1: v = g1/g, v^2 - v = -Q8 w3/g^2);  Theta = Ups(q) + 2 Ups(e_g)
   leading form: thetaLead = -Q8 (2 + 1/lambda);  x1 -> -Q8/lambda (|x1 - x1^(1)| <= (S3 + M3) ep^6/y),  g - 1 -> Q8 (|.| <= S8' + M_g). *)
chartP8[] := Module[{c = commonPart[3], eg, q, Th, X2, Th2, v},
   eg = c["e"][[7]]; q = c["q"];
   Th = Ups[q] + 2 Ups[eg];
   X2 = {Expand[toEY[S3M + M3M, 3, kapY] ep^6 yM], toEY[S8pM + MjM[[7]], 3, kapY]};
   Th2 = X2[[1]] + (1/2) q^2 Inv1m[q] + 2 (X2[[2]] + (1/2) eg^2 Inv1m[eg]);
   v = c["valid"];
   v["Theta"] = {Th, 1/3};
   <|"name" -> "p8", "k" -> 3, "common" -> c, "Theta" -> Th, "Theta2" -> Th2, "valid" -> v,
     "aux" -> <|"q" -> q, "eg" -> eg|>,
     "thetaLead" -> -Qv[8] (2 + 1/lam), "ownRate" -> 3|>];
