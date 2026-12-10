(* d3qi-maj.wl -- agent d3-quint: the MAJORANTS of the two quintic-arm charts of E8, as expressions of the monotone language of
   d3qi-lib.wl (symbols dl = delta = e^{-t}, yy = y = |lambda|), organised as a DAG of named nodes nd[name] (ndDef[name] = definition),
   and the BOX evaluation over offset pieces.  Loaded after d3qi-lib.wl.  The exact identities behind every bound are checked in
   d3qi-a.wls; the derivations are in REPORT.txt section 2.  Logarithms: |Log(1 + z)| <= nlog1m(|z|) = -log(1 - |z|) (|z| < 1).

   Common part (base and node; E8 port of E7 d3q-maj.wl).  On D = {|B_j - 1| <= rho (7 base unknowns)} x {|w3 + lambda_C| <= nuBar},
   with |lambda_C| = y/delta^m (m = 2 at E4&E5: |Q4| = delta^2; m = 4 at E5&E6: |Q4 Q5^2| = delta^4): |w3| >= |lambda_C| - nuBar, so
   |Uu| = 1/|w3| <= Ue := (delta^m/y)/(1 - q), q := nuBar delta^m/y.  The map
     (B, w3) -> (sigma_base - R_base(B, 1/w3), sigma_3 - lambda_C - R_3(B, 1/w3))
   sends D into itself if e_j := S_j + M_j <= rho (S_j = majorant of |sigma_{i_j} - 1| with |Q_k| = delta^{d_k}, M_j = majorant of R_{i_j}
   on D) and 1 + S_3 + M_3 <= nuBar; it is a contraction in the norm max(|dB|_max, Ue |dw3|) with constant
   max_j(LB_j + Ue LU_j, Ue LB_3 + Ue^2 LU_3) (LB: sum over k of the majorants of |dR/dB_k|; LU: of |dR/dUu|; |1/w - 1/w'| <= Ue^2 |w - w'|).
   At the fixed point |B_j - 1| <= e_j and |w3/(-lambda_C) - 1| <= q.

   Chart maps (NEW for E8): each is a Laurent polynomial in its unknowns u (|u - 1| <= r) and a polynomial in the parameters
   k5, k6, a, bt (E4&E5) resp. k5, k6, a, bh (E5&E6); the bounds come from lmaj/lmajD of d3qi-lib.wl:
     self-map  |F_i - 1| <= P_i := lmaj[F_i - 1] <= r_i;
     contraction in the scaled norm max_i |du_i|/r_i: row_i := (1/r_i) sum_j r_j lmajD[F_i, j] <= 1/2;
     at the fixed point |u_i - 1| <= P_i (the image bound), used in every later bound (lmaj with the radii replaced by the P_i). *)

tD = 8;             (* t >= tD *)
rho = 1/100;        (* base polydisc radius *)
nuBar = 201/200;    (* bound of |sigma_3 - R_3| on D (E7 used 1001/1000; E8's R_3 has the term c Q3 Uu with sum |c| (1 + rho)^3 = 1.0303) *)

ndKnown = <||>;
def[name_String, expr_] := (If[KeyExistsQ[ndKnown, name] && ndDef[name] =!= expr, Print["def: node ", name, " redefined"]; Abort[]];
   ndKnown[name] = True; ndDef[name] = expr; nd[name]);
rMajC[i_] := rMajC[i] = Merge[(({#[[4]], #[[3]]} -> #[[1]] (1 + rho)^#[[2]]) & /@ rTerms[i]), Total];
rLipBC[i_] := rLipBC[i] = Merge[(({#[[4]], #[[3]]} -> #[[1]] #[[2]] (1 + rho)^(#[[2]] - 1)) & /@ Select[rTerms[i], #[[2]] > 0 &]), Total];
rLipUC[i_] := rLipUC[i] = Merge[(({#[[4]], #[[3]] - 1} -> #[[1]] #[[3]] (1 + rho)^#[[2]]) & /@ Select[rTerms[i], #[[3]] > 0 &]), Total];
(* TAIL LUMPING (NEW for E8, a cost reduction): in every majorant polynomial c dl^n Ue^k the terms of delta-order n > nCut are replaced by
   ONE term dl^nCut Ctail, Ctail = sum c D0^(n - nCut) Umax^k (rounded up), D0 = expUp[-tD] >= e^{-tD} >= delta.  Valid on every piece on
   which Ue <= Umax (a condition of every chart, baseConds).  The lumped tails are below 10^-30 of the bounds (dl^12 <= e^{-96}). *)
nCut = 12; Umax = 16;
D0 = expUp[-tD];
D0pow[j_] := D0pow[j] = If[j == 0, 1, rUp[D0pow[j - 1] D0]];
lumpAssoc[as_Association, Ue_] := assocToExpr[KeySelect[as, #[[1]] <= nCut &], Ue] +
   Module[{tl = KeySelect[as, #[[1]] > nCut &]}, If[Length[tl] == 0, 0, dl^nCut rUp[Total[KeyValueMap[#2 D0pow[#1[[1]] - nCut] Umax^#1[[2]] &, tl]]]]];
lumpPoly[p_] := lumpAssoc[Association[(({#[[1, 1]], 0} -> #[[2]]) & /@ CoefficientRules[p, dl])], 1];
sigMajL[i_] := sigMajL[i] = lumpPoly[sigMaj[i]];
sig5p = lumpPoly[sigMaj[5] - dl];    (* |sigma_5 - 1 - Q5| majorant: the only delta-order-1 term of sigma_5 - 1 is Q5 (d3qi-a A0) *)
sig6p = lumpPoly[sigMaj[6] - dl];    (* |sigma_6 - 1 - Q6| majorant *)

baseExprs[m_] := baseExprs[m] = Module[{tg = "b" <> ToString[m] <> "/", q, Ue, S, M, LB, LU, e, contr, nu},
   q = def[tg <> "q", nuBar dl^m yy^-1];
   Ue = def[tg <> "Ue", dl^m yy^-1 inv1m[q]];
   S = Table[def[tg <> "S" <> ToString[j], sigMajL[baseIdx[[j]]]], {j, 7}];
   M = Table[def[tg <> "M" <> ToString[j], lumpAssoc[rMajC[baseIdx[[j]]], Ue]], {j, 7}];
   LB = Table[def[tg <> "LB" <> ToString[j], lumpAssoc[rLipBC[baseIdx[[j]]], Ue]], {j, 7}];
   LU = Table[def[tg <> "LU" <> ToString[j], lumpAssoc[rLipUC[baseIdx[[j]]], Ue]], {j, 7}];
   e = Table[def[tg <> "e" <> ToString[j], S[[j]] + M[[j]]], {j, 7}];
   contr = Join[Table[def[tg <> "contr" <> ToString[j], LB[[j]] + Ue LU[[j]]], {j, 7}],
     {def[tg <> "contr8", Ue lumpAssoc[rLipBC[3], Ue] + Ue^2 lumpAssoc[rLipUC[3], Ue]]}];
   nu = def[tg <> "nu", 1 + sigMajL[3] + lumpAssoc[rMajC[3], Ue]];
   <|"q" -> q, "Ue" -> Ue, "S" -> S, "M" -> M, "e" -> e, "nu" -> nu, "contr" -> contr|>];
(* e[[j]] for j = 1..7 bounds |A1 - 1|, |A2 - 1|, |B4 - 1|, |B3 - 1|, |B2 - 1|, |B1 - 1|, |G - 1| (S-index 1, 2, 4, 5, 6, 7, 8) *)

(* the parameter majorants: {symbol, monomial part, normalised factor} *)
parsCommon[b_, tg_] := Module[{eB4 = b["e"][[3]], eB3 = b["e"][[4]], eB2 = b["e"][[5]], eB1 = b["e"][[6]]},
   {{k5s, dl, def[tg <> "K5n", (1 + eB4) (1 + eB2) inv1m[eB3]^2]},      (* |k5| = |Q5| |B4| |B2|/|B3|^2 *)
    {k6s, dl, def[tg <> "K6n", (1 + eB3) (1 + eB1) inv1m[eB2]^2]},      (* |k6| = |Q6| |B3| |B1|/|B2|^2 *)
    {as, dl, def[tg <> "Kan", (1 + eB2) inv1m[eB1]^2]}}];              (* |a| = |Q7| |B2|/|B1|^2 *)

(* ================= E4&E5 (A1, collision f4 = f5; unknowns X2, X3, W) =================
   P = C(v) Qd(v), C = v^3 - T1 v^2 + T2 v - T3, Qd = v^2 - p1 v + p2: T1 = 1 - p1, T2 = a X2, T3 = k6 a^2 X3, p1 = k5 k6 a W/X3,
   p2 = bt k5^2 k6^2 a^2/X3 (d3qi-a A2).  lamEx = -p2/p1^2 = -bt X3/W^2;  theta = Log(-w3/lambda_C) + Log(B3 X3) - 2 Log B4 - 2 Log W.
   |bt| = |Q4 w3| |B3|/|B4|^2 <= (y + nuBar delta^2) Kbtn. *)
e45Fmaps = Module[{p1 = k5s k6s as Ws/X3s},
   {1 - (1 - p1) k5s k6s Ws/X3s - bts k5s^2 k6s^2 as/X3s,
    1 - X2s k5s Ws/X3s - (1 - p1) bts k5s^2 k6s/X3s,
    1 - X2s bts k5s/X3s}];
e45Exprs[r2_, r3_, rW_] := e45Exprs[r2, r3, rW] = Module[{tg = "e45[" <> ToString[InputForm[{r2, r3, rW}]] <> "]/", b, q, eB4, eB3, eB2, eB1, par, unk, unkF,
    Pv, rows, P2, P3, PW, pp1F, G, Theta, uT2n, uT3n, iT2, iT3, rA = 4, rB = 4, condA, condB, ratio45, ratio12, sc2, sc4},
   b = baseExprs[2]; q = b["q"];
   {eB4, eB3, eB2, eB1} = b["e"][[{3, 4, 5, 6}]];
   par = Join[parsCommon[b, "c2/"], {{bts, yy + nuBar dl^2, def["c2/Kbtn", (1 + eB3) inv1m[eB4]^2]}}];
   unk = {{X2s, r2}, {X3s, r3}, {Ws, rW}};
   Pv = Table[def[tg <> "P" <> ToString[i], lmaj[e45Fmaps[[i]] - 1, unk, par]], {i, 3}];
   rows = Table[def[tg <> "row" <> ToString[i], (1/unk[[i, 2]]) Total[Table[unk[[j, 2]] lmajD[e45Fmaps[[i]], unk, par, j], {j, 3}]]], {i, 3}];
   {P2, P3, PW} = Pv;
   unkF = {{X2s, P2}, {X3s, P3}, {Ws, PW}};
   pp1F = def[tg <> "pp1F", lmaj[k5s k6s as Ws/X3s, unkF, par]];                       (* |p1| at the fixed point *)
   (* |B3 X3 - 1| = |d5 + Q5 (1 - B4 B2 X2 W/(B3 X3)) - B3 (1 - p1) bt k5^2 k6/X3|  (d3qi-a A2), d5 = B3 - 1 - Q5 = (sigma_5 - 1 - Q5) - R_5 *)
   G = def[tg <> "G", sig5p + b["M"][[4]] + dl (prodm1[{eB4, eB2, P2, PW}] + prodm1[{eB3, P3}]) inv1m[eB3] inv1m[P3] +
      (1 + eB3) lmaj[(1 - k5s k6s as Ws/X3s) bts k5s^2 k6s/X3s, unkF, par]];
   Theta = def[tg <> "Theta", nlog1m[q] + nlog1m[G] + 2 nlog1m[eB4] + 2 nlog1m[PW]];
   (* root scales: C has one root in |v| < rB delta^2, two in |v| < rA delta (Rouche); the small pair below half the smallest root of C *)
   uT2n = def[tg <> "uT2n", (1 + eB2) (1 + P2) inv1m[eB1]^2];                          (* |T2| <= delta uT2n *)
   uT3n = def[tg <> "uT3n", (1 + eB3) (1 + eB1) inv1m[eB2]^2 (1 + eB2)^2 inv1m[eB1]^4 (1 + P3)];   (* |T3| <= delta^3 uT3n *)
   iT2 = def[tg <> "iT2", (1 + eB1)^2 inv1m[eB2] inv1m[P2]];                           (* |T2| >= delta/iT2 (|Q7| = delta exactly) *)
   iT3 = def[tg <> "iT3", (1 + eB2)^2 inv1m[eB3] inv1m[eB1] (1 + eB1)^4 inv1m[eB2]^2 inv1m[P3]];   (* |T3| >= delta^3/iT3 *)
   condA = def[tg <> "rouA", (rA dl + uT2n/rA + uT3n dl/rA^2) inv1m[pp1F]];           (* < 1: |T1| R^2 > R^3 + |T2| R + |T3| at R = rA delta *)
   condB = def[tg <> "rouB", (rB^2 dl^3 + (1 + pp1F) rB dl + uT3n/rB) iT2];            (* < 1: |T2| R > R^3 + |T1| R^2 + |T3| at R = rB delta^2 *)
   ratio12 = def[tg <> "ratio12", rA dl inv1m[pp1F + 2 rA dl]];                         (* |v2|/|v1| (|v2| < rA delta, |v1| >= |T1| - |v2| - |v3|) *)
   (* (|p1| + sqrt|p2|)/|v3|, |v3| >= |T3|/(R^2 + |T1| R + |T2|) at R = rB delta^2; the delta powers cancelled by the scaling parameters *)
   ratio45 = def[tg <> "ratio45", (lmaj[sc2 k5s k6s as Ws/X3s, unkF, Append[par, {sc2, dl^-2, 1}]] + sqrtU[lmaj[sc4 bts k5s^2 k6s^2 as^2/X3s, unkF, Append[par, {sc4, dl^-4, 1}]]]) *
      (rB^2 dl^3 + (1 + pp1F) rB dl + uT2n) iT3];
   <|"base" -> b, "q" -> q, "P" -> Pv, "rows" -> rows, "G" -> G, "Theta" -> Theta, "rouA" -> condA, "rouB" -> condB, "ratio12" -> ratio12, "ratio45" -> ratio45,
     "r" -> {r2, r3, rW}, "eB4" -> eB4, "eB3" -> eB3, "eB2" -> eB2, "eB1" -> eB1, "PW" -> PW, "pp1F" -> pp1F,
     "aux" -> <|"|w3/(-lambda_C) - 1|" -> q, "|X2 - 1|" -> P2, "|X3 - 1|" -> P3, "|W - 1|" -> PW, "|B3 X3 - 1|" -> G, "|B4 - 1|" -> eB4, "|B3 - 1|" -> eB3,
       "|B2 - 1|" -> eB2, "|B1 - 1|" -> eB1, "|p1| = |v4 + v5|" -> pp1F, "|v2|/|v1|" -> ratio12, "max(|v4|,|v5|)/|v3|" -> ratio45|>|>];

(* ================= E5&E6 (A2, collision f3 = f4 of the triple f3, f4, f5; unknowns p, P = p q) =================
   P = Qd(v) Cu(v), Qd = v^2 - D1 v + D2, Cu = v^3 - t1 v^2 + t2 v - t3: D1 = 1 - t1, D2 = a p, t1 = k6 a q, t2 = t1^2 al', t3 = t1^3 be',
   q = P/p, al' = k5 p/P^2 - k6 bh/P^2 + k6^2 a bh/(p P), be' = bh p^2/P^3 (d3qi-a A3);
   theta = 2 Log(B2 p) - 3 Log P - (3/2) Log W + Log(1 + x), W = B3^2 (1 - 3 al'), x = (-w3/lambda_C - 1) + c'^2 (1 - 2c') K'/lambda,
   K' = P^3 B3^3/(p^2 B2^2), c' = (1 - s')/3, s' = sqrt(1 - 3 al').  |bh| = |Q4 Q5^2 w3| |B2|^2/|B3|^3 <= (y + nuBar delta^4) Kbhn. *)
e56Fmaps = Module[{qq = Ps/ps, t1 = k6s as Ps/ps, alp = k5s ps/Ps^2 - k6s bhs/Ps^2 + k6s^2 as bhs/(ps Ps)},
   {1 - (1 - t1) k6s qq - k6s^2 as qq^2 alp,
    1 - (1 - t1) k6s qq^2 alp - k6s^2 as bhs/ps}];
e56alp = k5s ps/Ps^2 - k6s bhs/Ps^2 + k6s^2 as bhs/(ps Ps);
e56Exprs[rp_, rP_] := e56Exprs[rp, rP] = Module[{tg = "e56[" <> ToString[InputForm[{rp, rP}]] <> "]/", b, q, eB4, eB3, eB2, eB1, par, unk, unkF, Pv, rows, Pp, PP,
    Kal, Kalh, Kal13, Kc, Kch, Kc13, t1F, qF, BP, w1, KK, Px, Theta, eT, Ibe, Lam, xPhi, PhiBar, t1n, xQ, ratio12, ratioVB, parX},
   b = baseExprs[4]; q = b["q"];
   {eB4, eB3, eB2, eB1} = b["e"][[{3, 4, 5, 6}]];
   par = Join[parsCommon[b, "c4/"], {{bhs, yy + nuBar dl^4, def["c4/Kbhn", (1 + eB2)^2 inv1m[eB3]^3]}}];
   unk = {{ps, rp}, {Ps, rP}};
   Pv = Table[def[tg <> "P" <> ToString[i], lmaj[e56Fmaps[[i]] - 1, unk, par]], {i, 2}];
   rows = Table[def[tg <> "row" <> ToString[i], (1/unk[[i, 2]]) Total[Table[unk[[j, 2]] lmajD[e56Fmaps[[i]], unk, par, j], {j, 2}]]], {i, 2}];
   {Pp, PP} = Pv;
   unkF = {{ps, Pp}, {Ps, PP}};
   parX = Join[par, {{yh, yy^(-1/2), 1}, {y3, yy^(-1/3), 1}, {sc3, dl^3, 1}}];
   Kal = def[tg <> "Kal", lmaj[e56alp, unkF, par]];                                     (* |al'| *)
   Kalh = def[tg <> "Kalh", lmaj[yh e56alp, unkF, parX]];                               (* |al'| y^(-1/2) *)
   Kal13 = def[tg <> "Kal13", lmaj[y3 e56alp, unkF, parX]];                             (* |al'| y^(-1/3) *)
   Kc = def[tg <> "Kc", Kal opsInv[3 Kal]];                                             (* |c'| = |al'|/|1 + s'| *)
   Kch = def[tg <> "Kch", Kalh opsInv[3 Kal]]; Kc13 = def[tg <> "Kc13", Kal13 opsInv[3 Kal]];
   t1F = def[tg <> "t1F", lmaj[k6s as Ps/ps, unkF, par]];                               (* |t1| *)
   qF = def[tg <> "qF", (Pp + PP) inv1m[Pp]];                                            (* |q - 1| = |P - p|/|p| *)
   (* |B2 p - 1| = |Q6 (1 - (1 - t1) q B3 B1/B2) + d6 - B2 k6^2 a q^2 al'| (d3qi-a A3), d6 = (sigma_6 - 1 - Q6) - R_6 *)
   BP = def[tg <> "BP", dl (eB2 + prodm1[{t1F, qF, eB3, eB1}]) inv1m[eB2] + sig6p + b["M"][[5]] +
      (1 + eB2) lmaj[k6s^2 as (Ps/ps)^2 e56alp, unkF, par]];
   (* |W - 1| = |-Q5 + 2 d5 + (B3 - 1)^2 + 3 Q5 (1 - B4 B2 p/P^2) + 3 B3^2 (1 - t1) k6 bh/P^2| (d3qi-a A3) *)
   w1 = def[tg <> "w1", dl + 2 (sig5p + b["M"][[4]]) + eB3^2 + 3 dl (prodm1[{eB4, eB2, Pp}] + prodm1[{PP, PP}]) inv1m[PP]^2 +
      3 (1 + eB3)^2 lmaj[(1 - k6s as Ps/ps) k6s bhs/Ps^2, unkF, par]];
   KK = def[tg <> "KK", (1 + PP)^3 (1 + eB3)^3 inv1m[Pp]^2 inv1m[eB2]^2];                (* |K'| *)
   Px = def[tg <> "Px", q + Kch^2 (1 + 2 Kc) KK];                                       (* |x| *)
   Theta = def[tg <> "Theta", 2 nlog1m[BP] + 3 nlog1m[PP] + (3/2) nlog1m[w1] + nlog1m[Px]];
   eT = def[tg <> "eT", expF[Theta]];
   (* Phi: |c'/(s' u_i)| (E7 d3q-maj.wl, REPORT 2.2): 1/|u| <= max(2, sqrt(3/(2|lam|))), <= max(sqrt(2/|lam|), (2/|lam|)^(1/3)) for the roots of
      u^3 - u^2 + lam, with two lower bounds of |lam| = |lamEx|: (a) |lamEx| >= y e^{-Theta} (E7); (b) NEW: |lamEx| >= (|be'| - |c'|^2 (1 + 2|c'|))/|s'|^3,
      |s'|^3 <= (1 + 3|al'|)^(3/2), |be'| = |bh| |p|^2/|P|^3 >= y/Ibe (|bh| >= y (1 - q) (1 - eB2)^2/(1 + eB3)^3), so 1/|lamEx| <= Lam/y with
      Lam := Ibe (1 + 3 Kal)^(3/2)/(1 - Kch^2 (1 + 2 Kc) Ibe); (b) is the sharper one near the top, where Re theta > 0. *)
   Ibe = def[tg <> "Ibe", inv1m[q] (1 + eB3)^3 inv1m[eB2]^2 (1 + PP)^3 inv1m[Pp]^2];
   Lam = def[tg <> "Lam", Ibe (1 + 3 Kal) sqrtU[1 + 3 Kal] inv1m[Kch^2 (1 + 2 Kc) Ibe]];
   xPhi = def[tg <> "xPhi", minF[maxF[2 Kc, (1225/1000) Kch sqrtU[eT]], maxF[(1415/1000) Kch sqrtU[eT], (126/100) Kc13 cbrtU[eT]],
      maxF[2 Kc, (1225/1000) Kch sqrtU[Lam]], maxF[(1415/1000) Kch sqrtU[Lam], (126/100) Kc13 cbrtU[Lam]]] invSqrt1m[3 Kal]];
   PhiBar = def[tg <> "PhiBar", nlog1m[xPhi]];
   (* root scales: Qd's roots v1, v2 (x := 4 D2/D1^2), the triple t1 y_i with |y_i| < max(2, 2|be'|^(1/3)) (|al'| <= 1/3) *)
   xQ = def[tg <> "xQ", lmaj[4 as ps, unkF, par] inv1m[t1F]^2];
   ratio12 = def[tg <> "ratio12", (xQ/4) inv1m[xQ/2]^2];                                  (* |v2/v1| <= |x|/(2 - |x|)^2 *)
   t1n = def[tg <> "t1n", lmaj[sc1 k6s as Ps/ps, unkF, Join[par, {{sc1, dl^-1, 1}}]]];   (* |t1|/delta *)
   ratioVB = def[tg <> "ratioVB", (2 t1n + 2 lmaj[sc5 k6s as Ps/ps, unkF, Join[par, {{sc5, dl^-2, 1}}]] cbrtU[lmaj[sc3 bhs ps^2/Ps^3, unkF, parX]]) *
      (1 + eB1)^2 (1 + t1F) (2 + xQ) inv1m[eB2] inv1m[Pp]/2];                           (* max|triple|/|v2|, |v2| >= 2|D2|/(|D1| (2 + |x|)) *)
   <|"base" -> b, "q" -> q, "P" -> Pv, "rows" -> rows, "Kal3" -> def[tg <> "Kal3", 3 Kal], "w1" -> w1, "BP" -> BP, "Px" -> Px, "Theta" -> Theta, "xPhi" -> xPhi,
     "PhiBar" -> PhiBar, "xQ" -> xQ, "ratio12" -> ratio12, "ratioVB" -> ratioVB, "r" -> {rp, rP}, "Kal" -> Kal, "Kc" -> Kc, "Kch" -> Kch,
     "eB4" -> eB4, "eB3" -> eB3, "eB2" -> eB2, "eB1" -> eB1, "Pp" -> Pp, "PP" -> PP, "t1F" -> t1F,
     "aux" -> <|"|w3/(-lambda_C) - 1|" -> q, "|p - 1|" -> Pp, "|P - 1| = |pq - 1|" -> PP, "|q - 1|" -> qF, "|t1|" -> t1F, "|B4 - 1|" -> eB4, "|B3 - 1|" -> eB3,
       "|B2 - 1|" -> eB2, "|B1 - 1|" -> eB1, "|al'|" -> Kal, "|c'|" -> Kc, "|B2 p - 1|" -> BP, "|W - 1|" -> w1, "|x|" -> Px, "|c'/(s' u_i)|" -> xPhi,
       "|L_i|" -> PhiBar, "|v2/v1|" -> ratio12, "max|triple|/|v2|" -> ratioVB|>|>];

(* the named conditions of a chart: {name, expression, threshold} (each must satisfy sup <= threshold on every piece) *)
baseConds[b_] := Join[Table[{"base self-map: |base_" <> ToString[j] <> " - 1| bound e_j <= rho", b["e"][[j]], rho}, {j, 7}],
   Table[{"base/node contraction constant " <> ToString[j], b["contr"][[j]], 1/2}, {j, 8}],
   {{"node: 1 + |sigma_3 - 1| + |R_3| <= nuBar", b["nu"], nuBar}, {"Ue <= Umax (validity of the lumped tails)", b["Ue"], Umax}}];
e45Conds[ex_, thrQ_, thrT_] := Join[baseConds[ex["base"]],
   {{"q = nuBar delta^2/y (|Log(-w3/lambda_C)| <= -log(1 - q))", ex["q"], thrQ},
    {"(X2, X3, W) self-map: |F_X2 - 1| <= r2", ex["P"][[1]], ex["r"][[1]]}, {"(X2, X3, W) self-map: |F_X3 - 1| <= r3", ex["P"][[2]], ex["r"][[2]]},
    {"(X2, X3, W) self-map: |F_W - 1| <= rW", ex["P"][[3]], ex["r"][[3]]},
    {"(X2, X3, W) contraction: X2-row", ex["rows"][[1]], 1/2}, {"(X2, X3, W) contraction: X3-row", ex["rows"][[2]], 1/2},
    {"(X2, X3, W) contraction: W-row", ex["rows"][[3]], 1/2},
    {"|B3 X3 - 1| bound G", ex["G"], 1/2},
    {"root scales: Rouche at |v| = 4 delta (2 roots of C inside)", ex["rouA"], 1/2}, {"root scales: Rouche at |v| = 4 delta^2 (1 root of C inside)", ex["rouB"], 1/2},
    {"root scales: |v2|/|v1| <= 1/2", ex["ratio12"], 1/2}, {"root scales: max(|v4|, |v5|)/|v3| <= 1/2", ex["ratio45"], 1/2},
    {"Theta (t-independent bound)", ex["Theta"], thrT}}];
e56Conds[ex_, thrX_, thrW_, thrA_, thrT_] := Join[baseConds[ex["base"]],
   {{"q = nuBar delta^4/y", ex["q"], thrX},
    {"(p, P) self-map: |F_p - 1| <= rp", ex["P"][[1]], ex["r"][[1]]}, {"(p, P) self-map: |F_P - 1| <= rP", ex["P"][[2]], ex["r"][[2]]},
    {"(p, P) contraction: p-row", ex["rows"][[1]], 1/2}, {"(p, P) contraction: P-row", ex["rows"][[2]], 1/2},
    {"3 |al'| (s' = sqrt(1 - 3 al'))", ex["Kal3"], thrA},
    {"|B2 p - 1| bound BP", ex["BP"], 1/2},
    {"|W - 1| bound w1", ex["w1"], thrW}, {"|x| bound Px", ex["Px"], thrX},
    {"Phi argument xPhi", ex["xPhi"], 1/2},
    {"root scales: x = 4 D2/D1^2 of the big pair", ex["xQ"], 1/2}, {"root scales: |v2|/|v1| <= 1/2", ex["ratio12"], 1/2},
    {"root scales: max |triple root|/|v2| <= 1/2", ex["ratioVB"], 1/2},
    {"Theta (t-independent bound)", ex["Theta"], thrT}}];

(* evaluation on one region: list of {name, value or $Failed, threshold, pass}  [verbatim from E7 d3q-maj.wl] *)
evalConds[conds_, reg_] := Table[Module[{v = supT[c[[2]], reg]}, {c[[1]], v, c[[3]], v =!= $Failed && TrueQ[v <= c[[3]]]}], {c, conds}];
condsOK[res_] := AllTrue[res[[All, 4]], TrueQ];
failing[res_] := Select[res, ! TrueQ[#[[4]]] &][[All, 1]];
regOff[lo_, hi_] := <|"tD" -> tD, "lo" -> {"off", lo}, "hi" -> {"off", hi}|>;
regThrHi[s1_, a_, K_] := <|"tD" -> tD, "lo" -> {"off", s1}, "hi" -> {"thr", a, K}|>;
regThrLo[a_, K_, s0_] := <|"tD" -> tD, "lo" -> {"thr", a, K}, "hi" -> {"off", s0}|>;
piecesOf[a_, b_, hc_, hf_, dEdge_] := Module[{cuts = {a}, x = a},
   While[x < b, x = Which[x < a + dEdge || x >= b - dEdge, Min[x + hf, b], True, Min[x + hc, b - dEdge]]; AppendTo[cuts, x]];
   Partition[cuts, 2, 1]];
evalRegions[conds_, regs_] := Module[{all = evalConds[conds, #] & /@ regs},
   Table[Module[{vals = all[[All, k, 2]], oks = all[[All, k, 4]]},
      {conds[[k, 1]], If[MemberQ[vals, $Failed], $Failed, Max[vals]], conds[[k, 3]], AllTrue[oks, TrueQ], Flatten[Position[oks, False]]}], {k, Length[conds]}]];
printRegionRes[res_] := Do[Print["    ", If[r[[4]], "ok   ", "FAIL "], r[[1]], ": ", If[r[[2]] === $Failed, "singular (a head argument reached its limit)", sci[r[[2]]]],
    "  (<= ", sci[r[[3]]], ")", If[r[[4]], "", "  failing pieces " <> ToString[r[[5]]]]], {r, res}];
supMaxRegions[e_, regs_] := Module[{vs = supT[e, #] & /@ regs}, If[MemberQ[vs, $Failed], $Failed, Max[vs]]];
