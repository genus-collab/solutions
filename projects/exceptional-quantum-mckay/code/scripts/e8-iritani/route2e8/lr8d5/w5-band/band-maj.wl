(* band-maj.wl -- agent w5-band (E8 large radius, workflow lr8d5, stage D part 2), 18 Oct 2026.
   THE BAND [203 + 1/2, 204 + 1/2] OF THE QUINTIC ARM (inside B_p1): majorants of the TRUE quintic arm in its tail regime, as expressions of the
   monotone majorant language of d3qi-lib.wl (byte copy of LR8D4/d3-quint, sha256 5401c42b...) with the four heads of band-lang.wl, organised as a
   DAG of named nodes (def/nd of d3qi-maj.wl, byte copy, sha256 32156f76...).  Loaded AFTER d3qi-lib.wl, d3qi-maj.wl, band-lang.wl.

   NORMALISATION (that of the E5&E6 chart of d3-quint):  lambda := Lambda/kappa_{E5&E6} = Q4 Q5^2 lambda_C, y := |lambda| = e^{(L - 203) t},
   offset s := L - 203 (the band is s in [1/2, 3/2]; it is CERTIFIED on the widened band s in [7/16, 25/16] = levels [203 + 7/16, 204 + 9/16]),
   delta = e^{-t}, |lambda_C| = y/delta^4 (baseExprs[4] of d3qi-maj.wl: polydisc |B_j - 1| <= 1/100, |w3 + lambda_C| <= nuBar = 201/200).
   Quintic arm (d3-quint section 0, d3-a3 section 0): f_i = B1 v_i, v_i the roots of
      P(v) = v^5 - v^4 + al2 v^3 - al2^2 k6 v^2 + al2^3 K5 v - al2^4 Bt,
      al2 = Q7 B2/B1^2, k6 = Q6 B3 B1/B2^2, K5 = Q6^2 Q5 B4 B1^2/B2^3 (= k5 k6^2 of d3-quint), Bt = Q4 Q5^2 Q6^3 w3 B1^3/B2^4 = -Q6^3 lambda (1 + q') B1^3/B2^4,
      q' := -w3/lambda_C - 1 (|q'| <= q = nuBar delta^4/y).
   (i)   f1: the mu-map F1(mu) = 1/vB - al2 k6/vB^2 + al2^2 K5/vB^3 - al2^3 Bt/vB^4, vB = 1 - al2 mu (the mu-form of d3-a3's G-map), on {|mu - 1| <= rmu};
         P(vB) = al2 vB^4 (F1(mu) - mu); P = (v - vB)(v^4 - E1 v^3 + E2 v^2 - E3 v + E4), E1 = al2 mu = 1 - vB, and at v = E1 y
         Pn(y) = y^4 - y^3 + A2 y^2 - A3 y + A4,  A2 = X2/(vB mu^2) + Y, X2 = k6 - al2 K5/vB, Y = al2^2 Bt/(vB^3 mu^2),
         A3 = K5/(vB mu^3) - al2 Bt/(vB^2 mu^3), A4 = Bt/(vB mu^4)   (band-a A1; d3-a3 e67-a A2, A4).
   (ii)  f2: the m-map F2(m) = 1/yB - s3/yB^2 + s4/yB^3, yB = 1 - A2 m, s3 = A3/A2, s4 = A4/A2, on {|m - 1| <= rm} (E7's mu-map on Pn);
         Pn(yB) = A2 yB^3 (F2(m) - m); at a fixed point Pn(y) = (y - yB)(A2 m)^3 (z^3 - z^2 + al' z - be') at y = A2 m z, with
         al' = (s3 - s4/yB)/(A2 yB m^2), be' = s4/(A2^2 yB m^3) = -lambda Wfac, Wfac = (1 + q') B2^2/(B3^3 (A2/k6)^3 vB mu^4 yB m^3)  (band-a A2).
   (iii) the triple f3, f4, f5: for each cube root c_k of be' (c_k = e^{(ell + i pi (2k+1))/3} Gam, Gam = [B2/(B3 (A2/k6) mu m)] V^(1/3),
         V = (1 + q')/(B2 vB mu yB), principal cube root, ell = ell_E56 = log lambda) the map T(r) = (1 + g (1 + r)^2 - h (1 + r))^(1/3) - 1,
         g = 1/c_k, h = al'/c_k^2, on {|r| <= rr}: |w| <= zB, |T| <= om3(zB), Lip(T) <= (1/3)(1 - zB)^(-2/3)(2|g|(1 + rr) + |h|);
         |g| <= y^(-1/3) G0, |h| <= y^(-1/3) Hs + delta y^(1/3) H1, so zB = y^(-1/3) (G0 (1 + rr)^2 + Hs (1 + rr)) + delta y^(1/3) H1 (1 + rr).
         RATE FUNCTION rho := y^(-1/3) + delta y^(1/3) = e^{-(L - 203) t/3} + e^{-(206 - L) t/3}.  The root z_k = c_k (1 + r_k), |r_k| <= rB <= rho R0, and
         f_k = B1 E1 A2 m z_k = Q7 Q6 e^{(ell + i pi (2k+1))/3} V^(1/3) (1 + r_k)  (band-a A3).
   (iv)  COMPARISON (primitives for the Cauchy estimates): the fibre at U = 1/w3 = 0 (base B^0) and Bt = 0 (mu^0, vB^0, m^0, yB^0) is a CONSTANT;
           P1 := Log B1 + Log vB = log f1,  P2 := Log B2 - Log B1 + Log mu + Log yB = log f2 - log Q7,  E_k := (1/3)(Log V - Log V^0) + Log(1 + r_k),
         |P1 - P1^0| <= delta^7 y W1, |P2 - P2^0| <= delta^3 y W2, |E_k| <= rho KE.  Every comparison bound is carried as a MONOMIAL-TERM LIST
         (Association {a, b} -> node expression: the bound sum_{a,b} delta^a y^b N_{ab}) so that the decay factors stay attached to their monomials
         when a bound is normalised by delta^7 y, delta^3 y or rho (the box evaluator bounds the factors of a product separately).
   All nodes are expressions of the monotone language; the box evaluator supB bounds their suprema over {t >= 8, s in [lo, hi]} in exact rational
   arithmetic with outward rounding (non-increasing in t of every monomial checked at both ends of every piece).
   Derivations: REPORT.txt section 2.  Identities: band-a.wls. *)

(* ---------------- the band ---------------- *)
Lp = 203;                                                (* the E5&E6 level: offsets s = L - 203 *)
bandLevels = {203 + 1/2, 204 + 1/2};                     (* THE BAND (the user's decision of 18 Oct 2026) *)
bandOff = bandLevels - Lp;                               (* {1/2, 3/2} *)
wid = 1/16;                                              (* Cauchy margin: 1/(2 t) <= 1/16 for t >= 8 *)
bandOffW = {bandOff[[1]] - wid, bandOff[[2]] + wid};     (* certified (widened) band {7/16, 25/16}: levels [203 + 7/16, 204 + 9/16] *)
loOv = {7/16, 17/32};                                    (* lower matching: levels [203 + 7/16, 203 + 17/32] (E5&E6 Tier S usable end 203 + 17/32) *)
hiOv = {17/16, 25/16};                                   (* upper matching: levels [204 + 1/16, 204 + 9/16] (E6&E7 Tier S usable from 204 + 1/16) *)

(* ---------------- the base (baseExprs[4] of d3qi-maj.wl: the E5&E6 normalisation) ---------------- *)
b4 = baseExprs[4];
{eB4, eB3, eB2, eB1} = b4["e"][[{3, 4, 5, 6}]];          (* bounds of |B4 - 1|, |B3 - 1|, |B2 - 1|, |B1 - 1| (S-index 4, 5, 6, 7) *)
qN = b4["q"];                                            (* q = nuBar delta^4/y >= |q'| *)

(* ---------------- monomial-term lists ---------------- *)
mtlAdd[ms__] := Merge[{ms}, Total];
mtlScale[m_, c_, d_, F_] := Association[KeyValueMap[({#1[[1]] + c, #1[[2]] + d} -> #2 F) &, m]];
mtlExpr[m_] := Total[KeyValueMap[dl^#1[[1]] yy^#1[[2]] #2 &, m]];
monoValid[{a_, b_}, {s0_, s1_}] := If[b == 0, a >= 0, (a - b s0 >= 0) && (a - b s1 >= 0)];
mtlBadKeys[m_, {p_, r_}, band_] := Select[Keys[m], ! monoValid[# - {p, r}, band] &];
mtlNorm[m_, {p_, r_}, band_] := Module[{bad = mtlBadKeys[m, {p, r}, band]},
   If[bad =!= {}, Print["mtlNorm: terms not normalisable by dl^", p, " yy^", r, " on ", band, ": ", bad]; Throw[$Failed, "norm"]];
   Total[KeyValueMap[dl^(#1[[1]] - p) yy^(#1[[2]] - r) #2 &, m]]];
(* normalisation by rho = y^(-1/3) + delta y^(1/3): each term divided by y^(-1/3) if that monomial is admissible on the band, else by delta y^(1/3) *)
mtlNormRho[m_, band_] := Total[KeyValueMap[Function[{k, v}, Module[{okA = monoValid[{k[[1]], k[[2]] + 1/3}, band], okB = monoValid[{k[[1]] - 1, k[[2]] - 1/3}, band]},
      Which[okA && okB, minF[dl^k[[1]] yy^(k[[2]] + 1/3), dl^(k[[1]] - 1) yy^(k[[2]] - 1/3)] v,
       okA, dl^k[[1]] yy^(k[[2]] + 1/3) v,
       okB, dl^(k[[1]] - 1) yy^(k[[2]] - 1/3) v,
       True, Print["mtlNormRho: term not normalisable ", k]; Throw[$Failed, "norm"]]]], m]];

(* ---------------- the base comparison (U = 1/w3 -> 0): explicit delta-orders of the Lipschitz rows ---------------- *)
termsOf[e_] := Module[{x = Expand[e]}, If[Head[x] === Plus, List @@ x, {x}]];
minDl[e_] := Min[Exponent[#, dl] & /@ termsOf[e]];
n0U = Table[minDl[ndDef["b4/LU" <> ToString[j]]], {j, 7}];      (* LU_j = sum c dl^n Ue^k: majorant of |dR_j/dUu| on D; n0U_j its least dl-order *)
n0B = Table[minDl[ndDef["b4/LB" <> ToString[j]]], {j, 7}];      (* LB_j: majorant of sum_k |dR_j/dB_k| on D *)
n0Umin = Min[n0U];
LUx = Table[def["bd/LUx" <> ToString[j], Expand[ndDef["b4/LU" <> ToString[j]] dl^(-n0U[[j]])]], {j, 7}];
LBx = Table[def["bd/LBx" <> ToString[j], Expand[ndDef["b4/LB" <> ToString[j]] dl^(-n0B[[j]])]], {j, 7}];
kapN = def["bd/kap", maxF @@ Table[nd["b4/LB" <> ToString[j]], {j, 7}]];                       (* B-Lipschitz of the base map (max norm) *)
LUmx = def["bd/LUmx", maxF @@ Table[dl^(n0U[[j]] - n0Umin) LUx[[j]], {j, 7}]];                 (* max_j LU_j <= dl^n0Umin LUmx *)
DBvx = def["bd/DBvx", LUmx inv1m[kapN]];                                                        (* |B - B^0|_max <= dl^(4 + n0Umin) y^-1 inv1m[q] DBvx *)
ordB = Table[Min[n0B[[j]] + n0Umin, n0U[[j]]], {j, 7}];
DBx = Table[def["bd/DBx" <> ToString[j], dl^(n0B[[j]] + n0Umin - ordB[[j]]) LBx[[j]] DBvx + dl^(n0U[[j]] - ordB[[j]]) LUx[[j]]], {j, 7}];
(* |B_j - B_j^0| <= LB_j |B - B^0|_max + LU_j |U| <= dl^(4 + ordB_j) y^-1 inv1m[q] DBx_j  (|U| <= Ue = dl^4 y^-1 inv1m[q]) *)
DBm = Table[<|{4 + ordB[[j]], -1} -> inv1m[qN] DBx[[j]]|>, {j, 7}];

(* ---------------- the band majorants ---------------- *)
bandExprs[rmu_, rm_, rr_] := bandExprs[rmu, rm, rr] = Module[{tg = "band[" <> ToString[InputForm[{rmu, rm, rr}]] <> "]/",
    Kan, K6n, iK6, KK5n, KBtn, dv, idv, Pmu, Lmu, mu1, dvF, idvF, imu, RA, KA2u, iA2n, S3a, S3b, S4n,
    dy, idy, Pm, Lm, m1, dyF, idyF, imm, Ibe, Ube, G0, Ib23, H1, Hs, rho, zBof, zB, rk1, Lr, zB1, rk2, zB2, rB, Zf, R0,
    dV, ratio2, ratio3, vsBig,
    DB3, DB4, DB5, DB6, Dal2, Dk6, DK5, BtR, Fa, DF1, Dmu, DvB, DP1, W1, XB, DX2, YR, DA2, etaR, Da3, DA3, Ds3, Ds4, F2a, DF2, Dm, DyB, DP2, W2,
    qR, DV, DVn, KE, W1r, W2r, out},
   (* parameter majorants (|Q4| = delta^2, |Q5| = |Q6| = |Q7| = delta exactly along the path) *)
   Kan = def[tg <> "Kan", (1 + eB2) inv1m[eB1]^2];                              (* |al2| <= dl Kan *)
   K6n = def[tg <> "K6n", (1 + eB3) (1 + eB1) inv1m[eB2]^2];                    (* |k6| <= dl K6n *)
   iK6 = def[tg <> "iK6", (1 + eB2)^2 inv1m[eB3] inv1m[eB1]];                   (* 1/|k6| <= dl^-1 iK6 *)
   KK5n = def[tg <> "KK5n", (1 + eB4) (1 + eB1)^2 inv1m[eB2]^3];                (* |K5| <= dl^3 KK5n *)
   KBtn = def[tg <> "KBtn", (1 + qN) (1 + eB1)^3 inv1m[eB2]^4];                 (* |Bt| <= dl^3 y KBtn  (|w3| <= |lambda_C| (1 + q)) *)
   (* (i) the mu-map of f1 *)
   dv = def[tg <> "dv", dl Kan (1 + rmu)]; idv = def[tg <> "idv", inv1m[dv]];
   Pmu = def[tg <> "Pmu", dv idv + dl^2 Kan K6n idv^2 + dl^5 Kan^2 KK5n idv^3 + dl^6 yy Kan^3 KBtn idv^4];          (* >= |F1 - 1| *)
   Lmu = def[tg <> "Lmu", dl Kan idv^2 + 2 dl^3 Kan^2 K6n idv^3 + 3 dl^6 Kan^3 KK5n idv^4 + 4 dl^7 yy Kan^4 KBtn idv^5];  (* >= |F1'| *)
   mu1 = Pmu;                                                                    (* |mu - 1| at the fixed point *)
   dvF = def[tg <> "dvF", dl Kan (1 + mu1)]; idvF = def[tg <> "idvF", inv1m[dvF]]; imu = def[tg <> "imu", inv1m[mu1]];
   (* A2/k6 - 1 = [1 - al2 K5/(k6 vB) - vB mu^2]/(vB mu^2) + Y/k6 *)
   RA = def[tg <> "RA", (dvF (1 + mu1)^2 + mu1 (2 + mu1) + dl^3 Kan KK5n iK6 idvF) idvF imu^2 + dl^4 yy Kan^2 KBtn iK6 idvF^3 imu^2];
   KA2u = def[tg <> "KA2u", K6n (1 + RA)];                                       (* |A2| <= dl KA2u *)
   iA2n = def[tg <> "iA2n", iK6 inv1m[RA]];                                      (* 1/|A2| <= dl^-1 iA2n *)
   S3a = def[tg <> "S3a", KK5n idvF imu^3 iA2n];                                 (* |s3| <= dl^2 S3a + dl^3 y S3b *)
   S3b = def[tg <> "S3b", Kan KBtn idvF^2 imu^3 iA2n];
   S4n = def[tg <> "S4n", KBtn idvF imu^4 iA2n];                                 (* |s4| <= dl^2 y S4n *)
   (* (ii) the m-map of f2 *)
   dy = def[tg <> "dy", dl KA2u (1 + rm)]; idy = def[tg <> "idy", inv1m[dy]];
   Pm = def[tg <> "Pm", dy idy + (dl^2 S3a + dl^3 yy S3b) idy^2 + dl^2 yy S4n idy^3];                                  (* >= |F2 - 1| *)
   Lm = def[tg <> "Lm", dl KA2u idy^2 + 2 (dl^3 KA2u S3a + dl^4 yy KA2u S3b) idy^3 + 3 dl^3 yy KA2u S4n idy^4];        (* >= |F2'| *)
   m1 = Pm;
   dyF = def[tg <> "dyF", dl KA2u (1 + m1)]; idyF = def[tg <> "idyF", inv1m[dyF]]; imm = def[tg <> "imm", inv1m[m1]];
   (* (iii) the cubic of the triple *)
   Ibe = def[tg <> "Ibe", inv1m[qN] (1 + eB3)^3 inv1m[eB2]^2 (1 + RA)^3 (1 + dvF) (1 + mu1)^4 (1 + dyF) (1 + m1)^3];   (* y/|be'| <= Ibe *)
   Ube = def[tg <> "Ube", (1 + qN) (1 + eB2)^2 inv1m[eB3]^3 inv1m[RA]^3 idvF imu^4 idyF imm^3];                        (* |be'|/y <= Ube *)
   G0 = def[tg <> "G0", cbrtU[Ibe]];                                             (* |g| <= y^(-1/3) G0 *)
   Ib23 = def[tg <> "Ib23", cbrtU[Ibe^2]];
   H1 = def[tg <> "H1", (S4n idyF + dl S3b) iA2n idyF imm^2 Ib23];                 (* |h| <= y^(-1/3) Hs + dl y^(1/3) H1 *)
   Hs = def[tg <> "Hs", dl yy^(-1/3) S3a iA2n idyF imm^2 Ib23];
   rho = def["bd/rho", yy^(-1/3) + dl yy^(1/3)];
   zBof[r_] := yy^(-1/3) (G0 (1 + r)^2 + Hs (1 + r)) + dl yy^(1/3) H1 (1 + r);
   zB = def[tg <> "zB", zBof[rr]];                                               (* |w| on {|r| <= rr} *)
   rk1 = def[tg <> "rk1", om3[zB]];                                              (* |T(r)| <= om3(zB) <= rr: self-map *)
   Lr = def[tg <> "Lr", (1/3) cbrtU[inv1m[zB]^2] (yy^(-1/3) (2 G0 (1 + rr) + Hs) + dl yy^(1/3) H1)];   (* Lip(T) *)
   zB1 = def[tg <> "zB1", zBof[rk1]]; rk2 = def[tg <> "rk2", om3[zB1]];             (* refinement at the fixed point: |r_k| <= rk1, then rk2 *)
   zB2 = def[tg <> "zB2", zBof[rk2]]; rB = def[tg <> "rB", om3[zB2]];               (* |r_k| <= rB *)
   Zf = def[tg <> "Zf", maxF[G0 (1 + rk2)^2 + Hs (1 + rk2), H1 (1 + rk2)]];         (* zB2 <= rho Zf *)
   R0 = def[tg <> "R0", Zf phi3[zB2]];                                           (* |r_k| <= rB = zB2 phi3(zB2) <= rho R0 *)
   dV = def[tg <> "dV", prodm1[{qN, phiF[eB2], phiF[dvF], phiF[mu1], phiF[dyF]}]];   (* |V - 1| *)
   (* root scales: |f2|/|f1| = |E1 yB|/|vB| and max |triple root|/|f2| = |A2 m z_k|/|yB| *)
   ratio2 = def[tg <> "ratio2", dvF (1 + dyF) idvF];
   ratio3 = def[tg <> "ratio3", dl yy^(1/3) KA2u (1 + m1) cbrtU[Ube] (1 + rB) idyF];
   (* (iv) the comparison with the constant fibre (U = 0, Bt = 0): monomial-term lists *)
   {DB3, DB4, DB5, DB6} = DBm[[{3, 4, 5, 6}]];                                    (* B4, B3, B2, B1 *)
   Dal2 = mtlAdd[mtlScale[DB5, 1, 0, inv1m[eB1]^2], mtlScale[DB6, 1, 0, 2 (1 + eB2) inv1m[eB1]^3]];          (* |al2 - al2^0| *)
   Dk6 = mtlAdd[mtlScale[DB4, 1, 0, (1 + eB1) inv1m[eB2]^2], mtlScale[DB6, 1, 0, (1 + eB3) inv1m[eB2]^2],
      mtlScale[DB5, 1, 0, 2 (1 + eB3) (1 + eB1) inv1m[eB2]^3]];                                                  (* |k6 - k6^0| *)
   DK5 = mtlAdd[mtlScale[DB3, 3, 0, (1 + eB1)^2 inv1m[eB2]^3], mtlScale[DB6, 3, 0, 2 (1 + eB4) (1 + eB1) inv1m[eB2]^3],
      mtlScale[DB5, 3, 0, 3 (1 + eB4) (1 + eB1)^2 inv1m[eB2]^4]];                                                (* |K5 - K5^0| *)
   BtR = <|{3, 1} -> KBtn|>;                                                                                      (* |Bt - 0| *)
   (* partials of F1 on the mu-disc: dF1/dal2, dF1/dk6 = -al2/vB^2, dF1/dK5 = al2^2/vB^3, dF1/dBt = -al2^3/vB^4 *)
   Fa = def[tg <> "Fa", (1 + rmu) idv^2 + dl K6n idv^2 + 2 dl^2 Kan K6n (1 + rmu) idv^3 + 2 dl^4 Kan KK5n idv^3 + 3 dl^5 Kan^2 KK5n (1 + rmu) idv^4 +
      3 dl^5 yy Kan^2 KBtn idv^4 + 4 dl^6 yy Kan^3 KBtn (1 + rmu) idv^5];
   DF1 = mtlAdd[mtlScale[Dal2, 0, 0, Fa], mtlScale[Dk6, 1, 0, Kan idv^2], mtlScale[DK5, 2, 0, Kan^2 idv^3], mtlScale[BtR, 3, 0, Kan^3 idv^4]];
   Dmu = mtlScale[DF1, 0, 0, inv1m[Lmu]];                                                                         (* |mu - mu^0| *)
   DvB = mtlAdd[mtlScale[Dal2, 0, 0, 1 + mu1], mtlScale[Dmu, 1, 0, Kan]];                                         (* |vB - vB^0| = |al2 mu - al2^0 mu^0| *)
   DP1 = mtlAdd[mtlScale[DB6, 0, 0, inv1m[eB1]], mtlScale[DvB, 0, 0, idvF]];                                      (* |P1 - P1^0| *)
   (* A2 = X2/(vB mu^2) + Y;  |X2| <= dl XB *)
   XB = def[tg <> "XB", K6n + dl^3 Kan KK5n idvF];
   DX2 = mtlAdd[Dk6, mtlScale[Dal2, 3, 0, KK5n idvF], mtlScale[DK5, 1, 0, Kan idvF], mtlScale[DvB, 4, 0, Kan KK5n idvF^2]];
   YR = <|{5, 1} -> Kan^2 KBtn idvF^3 imu^2|>;                                                                    (* |Y - 0| *)
   DA2 = mtlAdd[mtlScale[DX2, 0, 0, idvF imu^2], mtlScale[DvB, 1, 0, XB idvF^2 imu^2], mtlScale[Dmu, 1, 0, 2 XB idvF imu^3], YR];
   etaR = <|{4, 1} -> Kan KBtn idvF^2 imu^3|>;                                                                    (* |eta - 0| *)
   Da3 = mtlAdd[mtlScale[DK5, 0, 0, idvF imu^3], mtlScale[DvB, 3, 0, KK5n idvF^2 imu^3], mtlScale[Dmu, 3, 0, 3 KK5n idvF imu^4]];
   DA3 = mtlAdd[Da3, etaR];
   Ds3 = mtlAdd[mtlScale[DA3, -1, 0, iA2n], mtlScale[DA2, 1, 0, KK5n idvF imu^3 iA2n^2]];                         (* |s3 - s3^0| *)
   Ds4 = <|{2, 1} -> S4n|>;                                                                                       (* |s4 - 0| *)
   F2a = def[tg <> "F2a", (1 + rm) (idy^2 + 2 (dl^2 S3a + dl^3 yy S3b) idy^3 + 3 dl^2 yy S4n idy^4)];             (* |dF2/dA2| *)
   DF2 = mtlAdd[mtlScale[DA2, 0, 0, F2a], mtlScale[Ds3, 0, 0, idy^2], mtlScale[Ds4, 0, 0, idy^3]];
   Dm = mtlScale[DF2, 0, 0, inv1m[Lm]];                                                                           (* |m - m^0| *)
   DyB = mtlAdd[mtlScale[DA2, 0, 0, 1 + m1], mtlScale[Dm, 1, 0, KA2u]];                                           (* |yB - yB^0| *)
   DP2 = mtlAdd[mtlScale[DB5, 0, 0, inv1m[eB2]], mtlScale[DB6, 0, 0, inv1m[eB1]], mtlScale[Dmu, 0, 0, imu], mtlScale[DyB, 0, 0, idyF]];
   qR = <|{4, -1} -> nuBar nlr[qN]|>;                                                                             (* |Log(1 + q')| <= q nlr(q) *)
   DV = mtlAdd[qR, mtlScale[DB5, 0, 0, inv1m[eB2]], mtlScale[DvB, 0, 0, idvF], mtlScale[Dmu, 0, 0, imu], mtlScale[DyB, 0, 0, idyF]];
   out = <|"tag" -> tg, "rmu" -> rmu, "rm" -> rm, "rr" -> rr, "Kan" -> Kan, "K6n" -> K6n, "iK6" -> iK6, "KK5n" -> KK5n, "KBtn" -> KBtn,
     "dv" -> dv, "idv" -> idv, "Pmu" -> Pmu, "Lmu" -> Lmu, "mu1" -> mu1, "dvF" -> dvF, "idvF" -> idvF, "imu" -> imu, "RA" -> RA, "KA2u" -> KA2u,
     "iA2n" -> iA2n, "S3a" -> S3a, "S3b" -> S3b, "S4n" -> S4n, "dy" -> dy, "idy" -> idy, "Pm" -> Pm, "Lm" -> Lm, "m1" -> m1, "dyF" -> dyF,
     "idyF" -> idyF, "imm" -> imm, "Ibe" -> Ibe, "Ube" -> Ube, "G0" -> G0, "H1" -> H1, "Hs" -> Hs, "rho" -> rho, "zB" -> zB, "rk1" -> rk1, "Lr" -> Lr,
     "zB1" -> zB1, "rk2" -> rk2, "zB2" -> zB2, "rB" -> rB, "Zf" -> Zf, "R0" -> R0, "dV" -> dV, "ratio2" -> ratio2, "ratio3" -> ratio3,
     "Fa" -> Fa, "F2a" -> F2a, "XB" -> XB,
     "mtl" -> <|"Dal2" -> Dal2, "Dk6" -> Dk6, "DK5" -> DK5, "Dmu" -> Dmu, "DvB" -> DvB, "DP1" -> DP1, "DA2" -> DA2, "DA3" -> DA3, "Ds3" -> Ds3,
        "Dm" -> Dm, "DyB" -> DyB, "DP2" -> DP2, "DV" -> DV|>|>;
   out];

(* the normalised comparison constants.  bandNormRho: the forms (iv) (every primitive normalised by rho); bandNormRate: the densities (iii) of f1 and f2
   normalised by their own rates delta^7 y = e^{-(210-L)t} and delta^3 y = e^{-(206-L)t} ($Failed if a term is not normalisable on the band) *)
bandNormRho[bx_, band_] := bandNormRho[bx, band, ""];
bandNormRho[bx_, band_, sfx_String] := Catch[Module[{tg = bx["tag"] <> sfx, DVn, KE, W1r, W2r},
     DVn = def[tg <> "DVn", mtlNormRho[bx["mtl"]["DV"], band]];                (* |Log V - Log V^0| <= rho DVn *)
     KE = def[tg <> "KE", (1/3) DVn + bx["R0"] nlr[bx["rB"]]];               (* |E_k| <= rho KE *)
     W1r = def[tg <> "W1r", mtlNormRho[bx["mtl"]["DP1"], band]];               (* |P1 - P1^0| <= rho W1r *)
     W2r = def[tg <> "W2r", mtlNormRho[bx["mtl"]["DP2"], band]];               (* |P2 - P2^0| <= rho W2r *)
     <|"DVn" -> DVn, "KE" -> KE, "W1r" -> W1r, "W2r" -> W2r|>], "norm"];
bandNormRate[bx_, band_] := bandNormRate[bx, band, ""];
bandNormRate[bx_, band_, sfx_String] := Catch[Module[{tg = bx["tag"] <> sfx, W1, W2},
     W1 = def[tg <> "W1", mtlNorm[bx["mtl"]["DP1"], {7, 1}, band]];            (* |P1 - P1^0| <= dl^7 y W1 *)
     W2 = def[tg <> "W2", mtlNorm[bx["mtl"]["DP2"], {3, 1}, band]];            (* |P2 - P2^0| <= dl^3 y W2 *)
     <|"W1" -> W1, "W2" -> W2|>], "norm"];

(* the validity conditions of the band: {name, expression, threshold} *)
bandConds[bx_] := Join[baseConds[b4],
   {{"q = nuBar delta^4/y (|q'| <= q)", qN, 1/8},
    {"base B-Lipschitz kap <= 1/2", kapN, 1/2},
    {"(i) mu self-map: |F1 - 1| <= rmu", bx["Pmu"], bx["rmu"]},
    {"(i) mu contraction: |F1'| <= 1/2", bx["Lmu"], 1/2},
    {"(i) |vB - 1| <= dvF <= 1/50 (inside d3-a3's G-disc: vB is d3-a3's root)", bx["dvF"], 1/50},
    {"|A2/k6 - 1| <= RA <= 1/8", bx["RA"], 1/8},
    {"(ii) m self-map: |F2 - 1| <= rm", bx["Pm"], bx["rm"]},
    {"(ii) m contraction: |F2'| <= 1/2", bx["Lm"], 1/2},
    {"(iii) cube-root map: |w| <= zB <= 9/10", bx["zB"], 9/10},
    {"(iii) cube-root self-map: om3(zB) <= rr", bx["rk1"], bx["rr"]},
    {"(iii) cube-root contraction: Lip(T) <= 1/2", bx["Lr"], 1/2},
    {"(iii) three disjoint sector discs: rB <= 4/5 (< sqrt(3)/2)", bx["rB"], 4/5},
    {"|V - 1| <= dV <= 1/2 (principal cube root of V)", bx["dV"], 1/2},
    {"root scales: |f2|/|f1| <= 1/2", bx["ratio2"], 1/2},
    {"root scales: max |triple root|/|f2| <= 1/2", bx["ratio3"], 1/2}}];
bandNormConds[bn_] := {{"(iv) KE finite uniformly in t (|E_k| <= rho KE)", bn["KE"], Infinity},
   {"(iv) W1r finite uniformly in t (|P1 - P1^0| <= rho W1r)", bn["W1r"], Infinity},
   {"(iv) W2r finite uniformly in t (|P2 - P2^0| <= rho W2r)", bn["W2r"], Infinity}};
bandRateConds[bw_] := {{"(iii) W1 finite uniformly in t (|P1 - P1^0| <= dl^7 y W1)", bw["W1"], Infinity},
   {"(iii) W2 finite uniformly in t (|P2 - P2^0| <= dl^3 y W2)", bw["W2"], Infinity}};

argB[e_] := phiF[e];         (* |Arg(1 + z)| <= arcsin|z| <= |z|/(1 - |z|) *)

(* (v) MATCHING AT THE LOWER END with the E5&E6 chart (Tier S, d3-quint; ex56 = e56Exprs[1/100, 1/100]).  Both charts factor P = (quadratic of the two
   largest roots)(cubic of the three smallest roots); the cubic factor is unique, so t1 = E1 A2 m, al'_{E56} = al', be'_{E56} = be' EXACTLY (root
   scales of both charts).  The E5&E6 root with top label t_k is y = s' u + c', u the A2-model root near ct_k = e^{(ell + theta + i pi (2k+1))/3}.
   zeta := s' ct_k/c_k satisfies zeta^3 = 1 - eps', eps' = c'^2 (1 - 2c')/be' (band-a A5), and |Arg zeta| <= Aj := (1/2) arg(1 - 3al') + Theta/3 + |arg Gam|;
   if Aj <= 1 < pi/3 then zeta = (1 - eps')^(1/3) (principal).  The model root: u -> ct (1 - 1/u)^(-1/3) on {|u/ct - 1| <= epsU}, eta := 1/((1 - epsU)|ct|):
   |u/ct - 1| <= om3m(eta) =: eu, Lip <= (1/3) eta (1 - eta)^(-4/3)/(1 - epsU).  Then |y/c_k - 1| <= dq := om3(|eps'|)(1 + eu) + eu + |c'/c_k|, and
   dq + rB <= 17/10 < sqrt 3 forces y = z_k (the other band roots are at distance >= (sqrt 3 - rB)|c_k| from c_k). *)
epsU = 1/4;
matchLoExprs[bx_, ex56_] := Module[{tg = bx["tag"] <> "lo/", eta, eu, contrU, epsP, Aj, dq, cOverC},
   eta = def[tg <> "eta", yy^(-1/3) cbrtU[expF[ex56["Theta"]]] (1/(1 - epsU))];
   eu = def[tg <> "eu", om3m[eta]];
   contrU = def[tg <> "contrU", (1/3) eta cbrtU[inv1m[eta]^4] (1/(1 - epsU))];
   epsP = def[tg <> "epsP", yy^(-1) ex56["Kc"]^2 (1 + 2 ex56["Kc"]) bx["Ibe"]];
   Aj = def[tg <> "Aj", (1/2) argB[ex56["Kal3"]] + (1/3) ex56["Theta"] + argB[eB2] + argB[eB3] + argB[bx["RA"]] + argB[bx["mu1"]] + argB[bx["m1"]] +
      (1/3) argB[bx["dV"]]];
   cOverC = def[tg <> "cOverC", yy^(-1/3) ex56["Kc"] bx["G0"]];
   dq = def[tg <> "dq", om3[epsP] (1 + eu) + eu + cOverC];
   <|"eta" -> eta, "eu" -> eu, "contrU" -> contrU, "epsP" -> epsP, "Aj" -> Aj, "cOverC" -> cOverC, "dq" -> dq,
     "dqrB" -> def[tg <> "dqrB", dq + bx["rB"]]|>];
matchLoConds[ml_] := {{"A2 model top root: eta <= 1/2", ml["eta"], 1/2}, {"A2 model top root: self-map eu <= epsU", ml["eu"], epsU},
   {"A2 model top root: contraction <= 1/2", ml["contrU"], 1/2}, {"|eps'| <= 1/2", ml["epsP"], 1/2},
   {"branch zeta = (1 - eps')^(1/3): Aj <= 1 (< pi/3)", ml["Aj"], 1}, {"identification: dq + rB <= 17/10 (< sqrt 3)", ml["dqrB"], 17/10}};

(* (v) MATCHING AT THE UPPER END with the E6&E7 chart (Tier S, d3-a3; constants pc from data/local-E6E7.m "validityS" and "thetaBoundS").
   The E6&E7 chart uses d3-a3's deflation, i.e. the same vB, mu, E1, Pn (unique fixed points); its four roots of Pn are M(u), M(u) = S u (1 + c1/u)/(1 + c2 u),
   u the roots of u^4 - u^3 - lam, lam = lambda_E67 e^{theta_E67}, |lam| <= delta^3 y e^{thB}.  Bottom labels: v1 = M(u_1), u_1 = 1 + lam/u_1^3 near 1;
   v_{j+2} = M(u_{j+2}), u_{j+2} = m_j (1 - u)^(-1/3), m_j = e^{(ell_E67 + theta_E67 + i pi (2j+1))/3} = Q6 e^{(ell + i pi (2j+1))/3} e^{theta_E67/3}.
   Exactly (band-a A6): M(u_{j+2})/(A2 m c_j) = S e^{theta_E67/3} (B2 mu/B1) V^(-1/3) (1 + ru')(1 + c1/u)/(1 + c2 u), so |ratio - 1| <= dhi :=
   prodm1(|S - 1|, e^{thB/3} - 1, |mu - 1|, |B2/B1 - 1|, om3m(dV), |ru'|, X1, X2/(1 - X2)); dhi + rB <= 17/10 forces M(u_{j+2}) = A2 m z_j. *)
matchHiExprs[bx_, pc_] := Module[{tg = bx["tag"] <> "hi/", lamB, l13, rup, selfU, contrU, dhi, bigRoot},
   lamB = def[tg <> "lamB", dl^3 yy pc["expTh"]];                                 (* >= |lam| *)
   l13 = def[tg <> "l13", cbrtU[lamB]];
   rup = def[tg <> "rup", om3m[(6/5) l13]];                                       (* |u/m_j - 1| = |(1 - u)^(-1/3) - 1| for |u| <= (6/5)|lam|^(1/3) *)
   selfU = def[tg <> "selfU", om3m[(6/5) l13]];                                   (* self-map of u -> m (1 - u)^(-1/3) on |u| <= (6/5)|lam|^(1/3): needs (1 - (6/5) l13)^(-1/3) <= 6/5 *)
   contrU = def[tg <> "contrU", (1/3) l13 cbrtU[inv1m[(6/5) l13]^4]];             (* its Lipschitz constant *)
   dhi = def[tg <> "dhi", prodm1[{pc["Sm1"], pc["eTh3m1"], bx["mu1"], (eB2 + eB1) inv1m[eB1], om3m[bx["dV"]], rup, pc["X1"], phiF[pc["X2"]]}]];
   bigRoot = def[tg <> "bigLam", (11/10) lamB];                                   (* |u_1 - 1| <= (11/10)|lam| *)
   <|"lamB" -> lamB, "l13" -> l13, "rup" -> rup, "selfU" -> selfU, "contrU" -> contrU, "dhi" -> dhi, "bigLam" -> bigRoot,
     "dhirB" -> def[tg <> "dhirB", dhi + bx["rB"]]|>];
matchHiConds[mh_] := {{"A3 model: |lam| <= 1/64 (bottom localisation)", mh["lamB"], 1/64},
   {"A3 bottom small root: self-map (1 - (6/5)|lam|^(1/3))^(-1/3) - 1 <= 1/5", mh["selfU"], 1/5},
   {"A3 bottom small root: contraction <= 1/2", mh["contrU"], 1/2}, {"A3 bottom big root: (11/10)|lam| <= 1/50", mh["bigLam"], 1/50},
   {"identification: dhi + rB <= 17/10 (< sqrt 3)", mh["dhirB"], 17/10}};
