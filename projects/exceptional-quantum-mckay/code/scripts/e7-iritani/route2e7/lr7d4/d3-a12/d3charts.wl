(* d3charts.wl -- agent d3-a12.  The bound functions of the base, the node-3 root and the three charts E2&E1, p1, p7, as monotone
   expressions in ep = e^{-t/2}, yP = y, yM = 1/y (y = |lambda|, lambda = Lambda/kappa_p), built from the exact majorants of d3lib.wl.
   Every formula below is derived in REPORT.txt, section 3; the comments give the inequality each expression bounds.

   Common, for a corner at level L_C + k (k = 1 for E2&E1, 3 for p1, 5 for p7; lambda = M_p lambda_C with |M_p| = delta^k, so
   |lambda_C| = y/delta^k):
     Yc  = kapY ep^(2k) yM      bound of |1/w3| on the disc D = {|w3 + lambda_C| <= nu}, valid when q <= 1 - 1/kapY  (kapY = 2)
     Yb  = 2 kapY ep^(2k) yM    bound of |1/w| on the Cauchy discs {|w - w3| <= |w3|/2}, w3 in D
     e_j = S_j + M_j(rho0, Yc)  >= |u_j - 1|  (u_j: a1, a2, b3, b2, b1, g) at the base fixed point
     nu  = 1 + S_3 + M_3(rho0, Yc) >= |sigma_3 - R_3| = |w3 + lambda_C|
     q   = nu ep^(2k) yM        >= |w3 + lambda_C|/|lambda_C| = |-w3/lambda_C - 1|
   validity of the base and node lemma (B):  S_j + M_j(rho0, Yb) <= rho0 and lip_j(rho0, Yb) <= 1/2 (base contraction for |w3| >= 1/Yb);
     q <= 1/2;  nodeLip := 2 kapY ep^(2k) yM M_3(rho0, Yb) <= 1/2 (the map w3 -> sigma_3 - lambda_C - R_3(u(w3), 1/w3) contracts D). *)

kapY = 2;
(* raw majorants (exact, all t) and tidied ones (valid for t >= tD: delta <= dBt; used in every evaluation) *)
buildBase[mcap_, dBt_] := (
   loadSigma[];
   rawM = <|"S" -> Table[qMaj[sigE[[eqIdx[[j]]]] - 1], {j, 6}], "M" -> Table[majP[RW[[eqIdx[[j]]]]], {j, 6}],
     "L" -> Table[lipP[RW[[eqIdx[[j]]]]], {j, 6}], "S3" -> qMaj[sigE[[3]] - 1], "M3" -> majP[RW[[3]]],
     "S1p" -> qMaj[sigE[[1]] - 1 - Qv[1]], "S2p" -> qMaj[sigE[[2]] - 1 - Qv[2]], "S7p" -> qMaj[sigE[[7]] - 1 - Qv[7]]|>;
   SjM = tidyM[#, mcap, dBt] & /@ rawM["S"];
   MjM = tidyM[#, mcap, dBt] & /@ rawM["M"];
   LjM = tidyM[#, mcap, dBt] & /@ rawM["L"];
   S3M = tidyM[rawM["S3"], mcap, dBt];
   M3M = tidyM[rawM["M3"], mcap, dBt];
   S1pM = tidyM[rawM["S1p"], mcap, dBt];
   S2pM = tidyM[rawM["S2p"], mcap, dBt];
   S7pM = tidyM[rawM["S7p"], mcap, dBt];);
toEY[m_, k_, kap_] := Expand[m /. {dl -> ep^2, YY -> kap ep^(2 k) yM}];

(* the common part for level offset k; returns an Association *)
commonPart[k_] := Module[{e, nu, q, valid = <||>},
   e = Table[toEY[SjM[[j]] + MjM[[j]], k, kapY], {j, 6}];
   nu = 1 + toEY[S3M + M3M, k, kapY];
   q = Expand[nu ep^(2 k) yM];
   Do[valid["baseIn_" <> baseNames[[j]]] = {toEY[SjM[[j]] + MjM[[j]], k, 2 kapY], rho0}, {j, 6}];
   Do[valid["baseLip_" <> baseNames[[j]]] = {toEY[LjM[[j]], k, 2 kapY], 1/2}, {j, 6}];
   valid["q"] = {q, 1 - 1/kapY};
   valid["nodeLip"] = {Expand[2 kapY ep^(2 k) yM toEY[M3M, k, 2 kapY]], 1/2};
   <|"k" -> k, "e" -> e, "nu" -> nu, "q" -> q, "valid" -> valid|>];

(* ---------------- E2&E1, chart (d1) ----------------
   theta = log(-w3/lC) + log a1 - 2 log a2 + log vB - 2 log(1 - be/(al vB))          (LR7/a1 (e))
   A    = ep^2 (1 + e2)/(1 - e1)^2                         >= |al| = |Q1 a2/a1^2|
   boa  = ep^2 y (1 + q)/((1 - e1)(1 - e2))                >= |be/al| = |Q1 Q2 w3/(a1 a2)|   (|w3| <= |lambda_C|(1 + q), |Q1 Q2| = delta^2)
   tau  = (100/81)(A + A boa)                              >= |vB - 1| if tau <= 1/10 (G(v) = 1 - al/v + be/v^2 maps |v - 1| <= tau into itself)
   LipG = (100/81) A + 2 (1000/729) A boa                  >= sup |G'| on that disc (unique simple root vB there)
   beta = boa/(1 - tau)                                    >= |be/(al vB)|
   Theta = Ups(q) + Ups(e1) + 2 Ups(e2) + Ups(tau) + 2 Ups(beta)
   second order:  theta = thetaLead + O2,  thetaLead = -(2 Q1 lambda + 2 Q2 + Q2/lambda), with the first-order parts
     x1 = -w3/lC - 1 -> -Q2/lambda;  a1 - 1 -> Q1;  a2 - 1 -> Q2;  vB - 1 -> -Q1;  -be/(al vB) -> Q1 lambda;
   |x - x^(1)| <= X2 (below) and |log(1 + x) - x| <= |x|^2/(2(1 - |x|)). *)
chartE2E1[] := Module[{c = commonPart[1], e1, e2, q, A, boa, tau, LipG, beta, Th, X2, Xs, ns, Th2, v},
   {e1, e2} = c["e"][[{1, 2}]]; q = c["q"];
   A = ep^2 (1 + e2) Inv1m[e1]^2;
   boa = ep^2 yP (1 + q) Inv1m[e1] Inv1m[e2];
   tau = (100/81) (A + A boa);
   LipG = (100/81) A + 2 (1000/729) A boa;
   beta = boa Inv1m[tau];
   Th = Ups[q] + Ups[e1] + 2 Ups[e2] + Ups[tau] + 2 Ups[beta];
   X2 = {Expand[toEY[S3M + M3M, 1, kapY] ep^2 yM],
     toEY[S1pM + MjM[[1]], 1, kapY],
     toEY[S2pM + MjM[[2]], 1, kapY],
     A tau Inv1m[tau] + A boa Inv1m[tau]^2 + ep^2 (2 e1 + e1^2 + e2) Inv1m[e1]^2,
     ep^2 yP (q + e1 + e2 + tau + e1 e2 + e1 tau + e2 tau + e1 e2 tau) Inv1m[e1] Inv1m[e2] Inv1m[tau]};
   Xs = {q, e1, e2, tau, beta}; ns = {1, 1, 2, 1, 2};
   Th2 = Sum[ns[[i]] (X2[[i]] + (1/2) Xs[[i]]^2 Inv1m[Xs[[i]]]), {i, 5}];
   v = c["valid"];
   v["tau"] = {tau, 1/10}; v["LipG"] = {LipG, 1/2}; v["beta"] = {beta, 1/2};
   v["Theta"] = {Th, 1/3};
   <|"name" -> "E2&E1", "k" -> 1, "common" -> c, "Theta" -> Th, "Theta2" -> Th2, "valid" -> v,
     "aux" -> <|"q" -> q, "e1" -> e1, "e2" -> e2, "A" -> A, "boa" -> boa, "tau" -> tau, "beta" -> beta|>,
     "thetaLead" -> -(2 Qv[1] lam + 2 Qv[2] + Qv[2]/lam), "ownRate" -> 1|>];

(* ---------------- p1, chart (d2) ----------------
   theta = log(1 + X) - (3/2) log(1 + W),  1 + X = -w3/lC + c^2 (1 - 2c) a1^3/lambda,  1 + W = (a1 sA)^2 = a1^2 - 3 Q1 a2,
   sA = sqrt(1 - 3 al), c = (1 - sA)/3 = al/(1 + sA)                                       (LR7/a1 (e))
   A   = ep^2 (1 + e2)/(1 - e1)^2 >= |al|;   C = (A/2)/(1 - 3A/2) = A/(2 - 3A) >= |c|   (Re sA >= sqrt(1 - 3|al|) >= 1 - 3|al|)
   kcY = C^2 (1 + 2C)/y (the leaf ep^4 yM kept together)  >= |c^2 (1 - 2c)|/|lambda|
   Xb  = q + kcY (1 + e1)^3 >= |X|;  w1 = ep^2 + 2 (S1' + M1) + (ep^2 + S1' + M1)^2 + 3 ep^2 e2 >= |W|   (S1' = |sigma_1 - 1 - Q1|)
   Theta = Ups(Xb) + (3/2) Ups(w1)
   Phi: e_i = a1 (sA v_i + c), phi_i := log(1 + c/(sA v_i)).  Every root of v^3 - v^2 + lamEx has |v| >= rs(L), rs^2 (1 + rs) = L = |lamEx|
     (L = |v|^2 |1 - v| <= |v|^2 (1 + |v|)), and 1/rs(L) <= L^{-1/2} + 1/2;  L >= y e^{-Theta} >= y e^{-1/3} (Theta <= 1/3, certified),
     so 1/min|v_i| <= 1/2 + K6 y^{-1/2} (K6 = 11814/10000 >= e^{1/6}, checked);  1/|sA| <= 1/(1 - 3A).
   xPhi = C/(1 - 3A) (1/2 + K6 y^{-1/2})  >= |c/(sA v_i)| for all i
   PhiBar = 2 Ups(xPhi):  |Phi_gamma| <= N(gamma) PhiBar,  N(gamma) = (|a12| + |b12 - a12| + |b12|)/2.
   second order: thetaLead = (3/2) Q1 + Q1^2/(4 lambda);  X^(1) = Q1^2/(4 lambda), W^(1) = -Q1;
     |X - X^(1)| <= q + [ (ep^4/4)((1 + 2C)(1 + e1)^3 - 1) + (ep^2 H + H^2)(1 + 2C)(1 + e1)^3 ]/y,
        H = |al - Q1|/2 + (3/2) C^2 >= |c - Q1/2|  (c = al/2 + 3c^2/2),  |al - Q1| <= ep^2 (2 e1 + e1^2 + e2)/(1 - e1)^2;
        H = ep^2 Hr with Hr = (1/2)(2 e1 + e1^2 + e2)/(1 - e1)^2 + (3/8) ep^2 (1 + e2)^2/((1 - e1)^4 (1 - 3A/2)^2)  (ep-power explicit);
     |W - W^(1)| <= 2 (S1' + M1) + (ep^2 + S1' + M1)^2 + 3 ep^2 e2. *)
K6 = 11814/10000;
chartP1[] := Module[{c = commonPart[3], e1, e2, q, A, C, Cy, kcY, Xb, z1, w1, Th, xPhi, Hr, X2, W2, Th2, v},
   {e1, e2} = c["e"][[{1, 2}]]; q = c["q"];
   A = ep^2 (1 + e2) Inv1m[e1]^2;
   C = (1/2) A Inv1m[(3/2) A];
   Cy = (1/2) ep^2 yM^(1/2) (1 + e2) Inv1m[e1]^2 Inv1m[(3/2) A];        (* = C y^{-1/2} *)
   kcY = (1/4) ep^4 yM (1 + e2)^2 Inv1m[e1]^4 Inv1m[(3/2) A]^2 (1 + 2 C);   (* = C^2 (1 + 2C)/y *)
   Xb = q + kcY (1 + e1)^3;
   z1 = toEY[S1pM + MjM[[1]], 3, kapY];                                     (* >= |a1 - 1 - Q1| *)
   w1 = ep^2 + 2 z1 + (ep^2 + z1)^2 + 3 ep^2 e2;
   Th = Ups[Xb] + (3/2) Ups[w1];
   xPhi = (1/2) C Inv1m[3 A] + K6 Cy Inv1m[3 A];
   Hr = (1/2) (2 e1 + e1^2 + e2) Inv1m[e1]^2 + (3/8) ep^2 (1 + e2)^2 Inv1m[e1]^4 Inv1m[(3/2) A]^2;
   X2 = q + (1/4) ep^4 yM (2 C + (1 + 2 C) (3 e1 + 3 e1^2 + e1^3)) +
     (ep^4 yM Hr + ep^4 yM Hr^2) (1 + 2 C) (1 + e1)^3;
   W2 = 2 z1 + (ep^2 + z1)^2 + 3 ep^2 e2;
   Th2 = X2 + (1/2) Xb^2 Inv1m[Xb] + (3/2) (W2 + (1/2) w1^2 Inv1m[w1]);
   v = c["valid"];
   v["threeA"] = {3 A, 1/2}; v["Xb"] = {Xb, 1/2}; v["w1"] = {w1, 1/2}; v["xPhi"] = {xPhi, 1/2};
   v["Theta"] = {Th, 1/3};
   <|"name" -> "p1", "k" -> 3, "common" -> c, "Theta" -> Th, "Theta2" -> Th2, "valid" -> v,
     "PhiBar" -> 2 Ups[xPhi], "xPhi" -> xPhi,
     "aux" -> <|"q" -> q, "e1" -> e1, "e2" -> e2, "A" -> A, "C" -> C, "Xb" -> Xb, "w1" -> w1|>,
     "thetaLead" -> (3/2) Qv[1] + Qv[1]^2/(4 lam), "ownRate" -> 1|>];

(* ---------------- p7 ----------------
   theta = log(-w3/lC) - 2 log g  (LR7/a1 (e));  Theta = Ups(q) + 2 Ups(e_g)
   second order: thetaLead = -Q7 (2 + 1/lambda);  x1 -> -Q7/lambda (|x1 - x1^(1)| <= (S3 + M3) ep^10/y),  g - 1 -> Q7 (|.| <= S7' + M_g). *)
chartP7[] := Module[{c = commonPart[5], eg, q, Th, X2, Th2, v},
   eg = c["e"][[6]]; q = c["q"];
   Th = Ups[q] + 2 Ups[eg];
   X2 = {Expand[toEY[S3M + M3M, 5, kapY] ep^10 yM], toEY[S7pM + MjM[[6]], 5, kapY]};
   Th2 = X2[[1]] + (1/2) q^2 Inv1m[q] + 2 (X2[[2]] + (1/2) eg^2 Inv1m[eg]);
   v = c["valid"];
   v["Theta"] = {Th, 1/3};
   <|"name" -> "p7", "k" -> 5, "common" -> c, "Theta" -> Th, "Theta2" -> Th2, "valid" -> v,
     "aux" -> <|"q" -> q, "eg" -> eg|>,
     "thetaLead" -> -Qv[7] (2 + 1/lam), "ownRate" -> 5|>];
