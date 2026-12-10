(* d3q-maj.wl -- agent d3-quart: the MAJORANTS of the two quartic-arm charts, as expressions of the monotone language of d3q-lib.wl
   (symbols dl = delta = e^{-t}, yy = y = |lambda|), organised as a DAG of named nodes nd[name] (ndDef[name] = definition), and the BOX
   evaluation over offset pieces.  Loaded after d3q-lib.wl.  Each bound is derived in REPORT.txt, section 3; the comments give the
   inequality each node majorises.  Logarithms are bounded by |Log(1 + z)| <= nlog1m(|z|) = -log(1 - |z|) (|z| < 1).

   Common part (base and node).  On D = {|B_j - 1| <= rho} x {|w3 + lambda_C| <= nuBar}, with |lambda_C| = y/delta^m (m = 2 at E4&E5,
   8 at E5&E6): |w3| >= |lambda_C| - nuBar, so |Uu| = 1/|w3| <= Ue := (delta^m/y)/(1 - q), q := nuBar delta^m/y.  The map
     (B, w3) -> (sigma_base - R_base(B, 1/w3), sigma_3 - lambda_C - R_3(B, 1/w3))
   sends D into itself if e_j := S_j + M_j <= rho (S_j = |sigma_{i_j} - 1| majorised with |Q_k| = delta^dd_k, M_j = majorant of
   R_{i_j} on D) and 1 + S_3 + M_3 <= nuBar; it is a contraction in the norm max(|dB|_max, Ue |dw3|) with constant
   max_j(LB_j + Ue LU_j, Ue LB_3 + Ue^2 LU_3) (LB: sum over k of the majorants of |dR/dB_k|, LU: of |dR/dUu|; |1/w3 - 1/w3'| <= Ue^2 |w3 - w3'|).
   At the fixed point |B_j - 1| <= e_j and |w3/(-lambda_C) - 1| <= q.

   BOX EVALUATION.  A range of offsets [a, b] (with t >= tD) is covered by pieces [a_i, a_{i+1}]; on each piece every monomial
   dl^al yy^be is bounded by its supremum (attained at t = tD and at an end of the piece, after the check al - be off >= 0 at both ends,
   i.e. the monomial is non-increasing in t at every offset of the piece); the bound of a quantity on the range is the maximum over the
   pieces.  Threshold pieces {off >= s1, delta^a y <= K} (upper) and {off <= s0, delta^a/y <= K} (lower) cover the t-dependent ends. *)

tD = 8;            (* t >= tD *)
rho = 1/100;       (* base polydisc radius *)
nuBar = 1001/1000; (* bound of |sigma_3 - R_3| on D *)

(* ValueQ[ndDef[key]] is True in 13.0 as soon as ndDef has any definition, so the defined names are tracked in an association *)
ndKnown = <||>;
def[name_String, expr_] := (If[KeyExistsQ[ndKnown, name] && ndDef[name] =!= expr, Print["def: node ", name, " redefined"]; Abort[]];
   ndKnown[name] = True; ndDef[name] = expr; nd[name]);
rTermsC[i_] := rTermsC[i] = rTerms[i];
rMajC[i_] := rMajC[i] = Merge[(({#[[4]], #[[3]]} -> #[[1]] (1 + rho)^#[[2]]) & /@ rTermsC[i]), Total];
rLipBC[i_] := rLipBC[i] = Merge[(({#[[4]], #[[3]]} -> #[[1]] #[[2]] (1 + rho)^(#[[2]] - 1)) & /@ Select[rTermsC[i], #[[2]] > 0 &]), Total];
rLipUC[i_] := rLipUC[i] = Merge[(({#[[4]], #[[3]] - 1} -> #[[1]] #[[3]] (1 + rho)^#[[2]]) & /@ Select[rTermsC[i], #[[3]] > 0 &]), Total];
sigMajC[i_] := sigMajC[i] = sigMaj[i];
sig5p = Expand[(sigE7[[5]] - 1 - Qv[5]) /. Thread[QQ -> dl^dd]];     (* |sigma_5 - 1 - Q5| majorant *)

baseExprs[m_] := baseExprs[m] = Module[{tg = "b" <> ToString[m] <> "/", q, Ue, S, M, LB, LU, e, contr, nu},
   q = def[tg <> "q", nuBar dl^m yy^-1];
   Ue = def[tg <> "Ue", dl^m yy^-1 inv1m[q]];
   S = Table[def[tg <> "S" <> ToString[j], sigMajC[baseIdx[[j]]]], {j, 6}];
   M = Table[def[tg <> "M" <> ToString[j], assocToExpr[rMajC[baseIdx[[j]]], Ue]], {j, 6}];
   LB = Table[def[tg <> "LB" <> ToString[j], assocToExpr[rLipBC[baseIdx[[j]]], Ue]], {j, 6}];
   LU = Table[def[tg <> "LU" <> ToString[j], assocToExpr[rLipUC[baseIdx[[j]]], Ue]], {j, 6}];
   e = Table[def[tg <> "e" <> ToString[j], S[[j]] + M[[j]]], {j, 6}];
   contr = Join[Table[def[tg <> "contr" <> ToString[j], LB[[j]] + Ue LU[[j]]], {j, 6}],
     {def[tg <> "contr7", Ue assocToExpr[rLipBC[3], Ue] + Ue^2 assocToExpr[rLipUC[3], Ue]]}];
   nu = def[tg <> "nu", 1 + sigMajC[3] + assocToExpr[rMajC[3], Ue]];
   <|"q" -> q, "Ue" -> Ue, "S" -> S, "M" -> M, "e" -> e, "nu" -> nu, "contr" -> contr|>];

(* ================= E4&E5 (chart (d3), unknowns (ph, z)) =================
   |k5| <= dl^3 K5n, |al2| <= dl^4 Ka2n, |bt| <= (y + nuBar delta^2) Kbtn  (|Q4 w3| <= delta^2 (|lambda_C| + nuBar)).
   AA = k5, Bp = bt k5^2 al2, CC = bt k5, EE = k5 al2;  F_ph = 1 - Bp/ph - AA z/ph + EE AA z^2/ph^2, F_z = 1 - CC/ph + EE CC z/ph^2 (d3q-a A1).
   On {|ph - 1| <= rp, |z - 1| <= rz}: |F_ph - 1| <= Pp, |F_z - 1| <= Pz, row sums of the Jacobian <= Lph, Lz.
   theta = Log(-w3/lambda_C) + Log B2 - 2 Log B3 + Log ph - 2 Log z:  |theta| <= Theta. *)
e45Exprs[rp_, rz_] := e45Exprs[rp, rz] = Module[{tg = "e45[" <> ToString[InputForm[{rp, rz}]] <> "]/", b, q, e3, e4, e5, K5n, Ka2n, Kbtn, AA, CC, Bp, EE, ip,
    Pp, Pz, Lph, Lz, Theta, Sp, xBig, ratio12, ratio2},
   b = baseExprs[2]; q = b["q"];
   {e3, e4, e5} = b["e"][[{3, 4, 5}]];
   K5n = def[tg <> "K5n", (1 + e3) (1 + e5) inv1m[e4]^2];            (* |k5| = |Q5| |B3| |B1|/|B2|^2 <= dl^3 K5n *)
   Ka2n = def[tg <> "Ka2n", (1 + e4) inv1m[e5]^2];                   (* |al2| = |Q6| |B2|/|B1|^2 <= dl^4 Ka2n *)
   Kbtn = def[tg <> "Kbtn", (1 + e4) inv1m[e3]^2];                   (* |bt| = |Q4 w3| |B2|/|B3|^2 <= (yy + nuBar dl^2) Kbtn *)
   AA = def[tg <> "A", dl^3 K5n];
   CC = def[tg <> "C", (dl^3 yy + nuBar dl^5) K5n Kbtn];
   Bp = def[tg <> "Bp", (dl^10 yy + nuBar dl^12) K5n^2 Ka2n Kbtn];
   EE = def[tg <> "E", dl^7 K5n Ka2n];
   ip = 1/(1 - rp);
   Pp = def[tg <> "Pp", Bp ip + (1 + EE (1 + rz) ip) AA (1 + rz) ip];
   Pz = def[tg <> "Pz", (1 + EE (1 + rz) ip) CC ip];
   Lph = def[tg <> "Lph", Bp ip^2 + AA (1 + rz) ip^2 + 2 EE AA (1 + rz)^2 ip^3 + AA ip + 2 EE AA (1 + rz) ip^2];
   Lz = def[tg <> "Lz", CC ip^2 + 2 EE CC (1 + rz) ip^3 + EE CC ip^2];
   Theta = def[tg <> "Theta", nlog1m[q] + nlog1m[e4] + 2 nlog1m[e3] + nlog1m[Pp] + 2 nlog1m[Pz]];
   (* root scales: v1, v2 roots of v^2 - SS v + PP, v3, v4 of v^2 - Sp v + Pr (d3q-a A1); PP = al2 ph, Sp = k5 al2 z/ph, Pr = k5^2 al2^2 bt/ph *)
   Sp = def[tg <> "Sp", EE (1 + rz) ip];                             (* |Sp| *)
   xBig = def[tg <> "xBig", 4 dl^4 Ka2n (1 + rp) inv1m[Sp]^2];         (* |x| = 4 |PP|/|SS|^2 *)
   ratio12 = def[tg <> "ratio12", xBig inv1m[xBig/2]^2/4];             (* |v2|/|v1| <= |x|/(2 - |x|)^2 *)
   (* max(|v3|, |v4|) <= |Sp| + sqrt|Pr|;  1/|v2| <= |SS| (2 + |x|/2)/(2 |PP|), |PP| >= dl^4 (1 - e4)(1 - rp)/(1 + e5)^2; the factor dl^-4 is absorbed *)
   ratio2 = def[tg <> "ratio2", (dl^3 K5n Ka2n (1 + rz) ip + sqrtU[(dl^6 yy + nuBar dl^8) K5n^2 Ka2n^2 Kbtn ip]) (1 + Sp) (2 + xBig/2) (1 + e5)^2 inv1m[e4] ip/2];
   <|"base" -> b, "q" -> q, "Pp" -> Pp, "Pz" -> Pz, "Lph" -> Lph, "Lz" -> Lz, "Theta" -> Theta, "ratio12" -> ratio12, "ratio2" -> ratio2,
     "Sp" -> Sp, "xBig" -> xBig, "rp" -> rp, "rz" -> rz, "e3" -> e3, "e4" -> e4, "e5" -> e5,
     "aux" -> <|"|w3/(-lambda_C) - 1|" -> q, "|ph - 1|" -> Pp, "|z - 1|" -> Pz, "|B3 - 1|" -> e3, "|B2 - 1|" -> e4, "|B1 - 1|" -> e5,
       "|Sp| = |v3 + v4|" -> Sp, "|x| = 4|PP|/|SS|^2 (v1, v2)" -> xBig, "|v2/v1|" -> ratio12, "max(|v3|,|v4|)/|v2|" -> ratio2|>|>];

(* ================= E5&E6 (chart (d4), unknown mu) =================
   |k5| <= dl^3 K5n, |al2| <= dl^4 Ka2n, |bh| <= (y + nuBar delta^8) Kbhn (|bh| = delta^8 |w3| |B1|^2/|B2|^3), |al2 bh| <= Kah.
   On {|mu - 1| <= rmu}: |1 - vB| <= dv = dl^4 Ka2n (1 + rmu); F1(mu) - 1 = (1/vB - 1) - k5 al2/vB^2 + al2^2 bh/vB^3: |F1 - 1| <= Pmu, Lip <= Lmu.
   At the fixed point: |mu - 1| <= mu1 := Pmu, |1 - vB| <= dvF := dl^4 Ka2n (1 + mu1).
   |al'| <= Kal = (|k5| + |al2 bh|/|vB|)/(|vB| |mu|^2);  |c'| = |al'|/|1 + s'| <= Kc = Kal/(1 + sqrt(1 - 3 Kal));  Kch := Kc y^(-1/2), Kc13 := Kc y^(-1/3).
   |K'| <= KK;  |x| <= Px = q + Kch^2 (1 + 2 Kc) KK;  |W - 1| <= w1 (the exact identity of d3q-a A2);
   theta = 2 Log B1 - Log vB - 3 Log mu - (3/2) Log W + Log(1 + x):  |theta| <= Theta.
   Phi: L_i = Log(1 + c'/(s' u_i)), u_i the A2 model roots at lamEx, |lamEx| >= y e^{-Theta};  1/|u| <= max(2, sqrt(3/(2|lamEx|))) and
   1/|u| <= max(sqrt(2/|lamEx|), (2/|lamEx|)^(1/3)) (REPORT 3.4); |1/s'| <= (1 - 3 Kal)^(-1/2):  |c'/(s' u_i)| <= xPhi, |L_i| <= PhiBar = nlog1m(xPhi).
   Root scales: every root y of y^3 - y^2 + al' y - be' (|al'| <= 1/3) has |y| < max(2, 2|be'|^(1/3)); the triple is (1 - vB) y_i:
   max |triple| <= tripleMax, |vB| >= 1 - dvF. *)
e56Exprs[rmu_] := e56Exprs[rmu] = Module[{tg = "e56[" <> ToString[InputForm[rmu]] <> "]/", b, q, e3, e4, e5, K5n, Ka2n, Kbhn, K5, Ka2, Kah, dv, idv, Pmu, Lmu,
    mu1, dvF, idvF, imuF, Kal, Kc, Kalh, Kch, Kal13, Kc13, KK, Px, w1, Theta, eT, xPhi, PhiBar, tripleMax, ratioVB},
   b = baseExprs[8]; q = b["q"];
   {e3, e4, e5} = b["e"][[{3, 4, 5}]];
   K5n = def[tg <> "K5n", (1 + e3) (1 + e5) inv1m[e4]^2];
   Ka2n = def[tg <> "Ka2n", (1 + e4) inv1m[e5]^2];
   Kbhn = def[tg <> "Kbhn", (1 + e5)^2 inv1m[e4]^3];
   K5 = def[tg <> "K5", dl^3 K5n]; Ka2 = def[tg <> "Ka2", dl^4 Ka2n]; Kah = def[tg <> "Kah", (dl^4 yy + nuBar dl^12) Ka2n Kbhn];
   dv = def[tg <> "dv", Ka2 (1 + rmu)]; idv = def[tg <> "idv", inv1m[dv]];
   Pmu = def[tg <> "Pmu", dv idv + K5 Ka2 idv^2 + Ka2 Kah idv^3];
   Lmu = def[tg <> "Lmu", Ka2 idv^2 + 2 K5 Ka2^2 idv^3 + 3 Ka2^2 Kah idv^4];
   mu1 = Pmu; dvF = def[tg <> "dvF", Ka2 (1 + mu1)]; idvF = def[tg <> "idvF", inv1m[dvF]]; imuF = def[tg <> "imuF", inv1m[mu1]];
   Kal = def[tg <> "Kal", (K5 + Kah idvF) idvF imuF^2];
   Kc = def[tg <> "Kc", Kal opsInv[3 Kal]];
   Kalh = def[tg <> "Kalh", (dl^3 yy^(-1/2) K5n + (dl^4 yy^(1/2) + nuBar dl^12 yy^(-1/2)) Ka2n Kbhn idvF) idvF imuF^2];      (* Kal y^(-1/2) *)
   Kch = def[tg <> "Kch", Kalh opsInv[3 Kal]];
   Kal13 = def[tg <> "Kal13", (dl^3 yy^(-1/3) K5n + (dl^4 yy^(2/3) + nuBar dl^12 yy^(-1/3)) Ka2n Kbhn idvF) idvF imuF^2];     (* Kal y^(-1/3) *)
   Kc13 = def[tg <> "Kc13", Kal13 opsInv[3 Kal]];
   KK = def[tg <> "KK", (1 + e4)^3 (1 + dvF) (1 + mu1)^3 inv1m[e5]^2];
   Px = def[tg <> "Px", q + Kch^2 (1 + 2 Kc) KK];
   w1 = def[tg <> "w1", dl^3 + 2 (sig5p + b["M"][[4]]) + e4^2 + 3 dl^3 (dvF + 2 mu1 + mu1^2 + 2 dvF mu1 + dvF mu1^2 + e3 + e5 + e3 e5) idvF imuF^2 +
     3 (1 + e4)^2 Kah idvF^2 imuF^2];
   Theta = def[tg <> "Theta", 2 nlog1m[e5] + nlog1m[dvF] + 3 nlog1m[mu1] + (3/2) nlog1m[w1] + nlog1m[Px]];
   eT = def[tg <> "eT", expF[Theta]];
   xPhi = def[tg <> "xPhi", minF[maxF[2 Kc, (1225/1000) Kch sqrtU[eT]], maxF[(1415/1000) Kch sqrtU[eT], (126/100) Kc13 cbrtU[eT]]] invSqrt1m[3 Kal]];
   PhiBar = def[tg <> "PhiBar", nlog1m[xPhi]];
   tripleMax = def[tg <> "tripleMax", 2 dvF + 2 cbrtU[(dl^12 yy + nuBar dl^20) Ka2n^3 (1 + mu1)^3 Kbhn idvF imuF^3]];   (* dvF^3 |be'| = dvF^3 |bh|/(|vB| |mu|^3) *)
   ratioVB = def[tg <> "ratioVB", tripleMax idvF];
   <|"base" -> b, "q" -> q, "Pmu" -> Pmu, "Lmu" -> Lmu, "Kal3" -> def[tg <> "Kal3", 3 Kal], "w1" -> w1, "Px" -> Px, "Theta" -> Theta, "xPhi" -> xPhi,
     "PhiBar" -> PhiBar, "ratioVB" -> ratioVB, "rmu" -> rmu, "Kc" -> Kc, "Kch" -> Kch, "e3" -> e3, "e4" -> e4, "e5" -> e5, "mu1" -> mu1, "dvF" -> dvF,
     "aux" -> <|"|w3/(-lambda_C) - 1|" -> q, "|mu - 1|" -> mu1, "|1 - vB|" -> dvF, "|B3 - 1|" -> e3, "|B2 - 1|" -> e4, "|B1 - 1|" -> e5,
       "|al'|" -> Kal, "|c'|" -> Kc, "|W - 1|" -> w1, "|x|" -> Px, "|c'/(s' u_i)|" -> xPhi, "|L_i|" -> PhiBar, "max|triple|/|vB|" -> ratioVB|>|>];

(* the named conditions of a chart: {name, expression, threshold} (each must satisfy sup <= threshold on every piece) *)
baseConds[b_] := Join[Table[{"base self-map: |B_" <> ToString[j] <> " - 1| bound e_j <= rho", b["e"][[j]], rho}, {j, 6}],
   Table[{"base/node contraction constant " <> ToString[j], b["contr"][[j]], 1/2}, {j, 7}],
   {{"node: 1 + |sigma_3 - 1| + |R_3| <= nuBar", b["nu"], nuBar}}];
e45Conds[ex_, thrQ_, thrT_] := Join[baseConds[ex["base"]],
   {{"q = nuBar delta^2/y (|Log(-w3/lambda_C)| <= -log(1 - q))", ex["q"], thrQ},
    {"(ph, z) self-map: |F_ph - 1| <= rp", ex["Pp"], ex["rp"]}, {"(ph, z) self-map: |F_z - 1| <= rz", ex["Pz"], ex["rz"]},
    {"(ph, z) contraction: ph-row", ex["Lph"], 1/2}, {"(ph, z) contraction: z-row", ex["Lz"], 1/2},
    {"root scales: |v2|/|v1| <= 1/2", ex["ratio12"], 1/2}, {"root scales: max(|v3|, |v4|)/|v2| <= 1/2", ex["ratio2"], 1/2},
    {"Theta (t-independent bound)", ex["Theta"], thrT}}];
e56Conds[ex_, thrX_, thrW_, thrA_, thrT_] := Join[baseConds[ex["base"]],
   {{"q = nuBar delta^8/y", ex["q"], thrX},
    {"mu self-map: |F1 - 1| <= rmu", ex["Pmu"], ex["rmu"]}, {"mu contraction", ex["Lmu"], 1/2},
    {"3 |al'| (s' = sqrt(1 - 3 al'))", ex["Kal3"], thrA},
    {"|W - 1| bound w1", ex["w1"], thrW}, {"|x| bound Px", ex["Px"], thrX},
    {"Phi argument xPhi", ex["xPhi"], 1/2},
    {"root scales: max |triple root|/|vB| <= 1/2", ex["ratioVB"], 1/2},
    {"Theta (t-independent bound)", ex["Theta"], thrT}}];

(* evaluation on one region: list of {name, value or $Failed, threshold, pass} *)
evalConds[conds_, reg_] := Table[Module[{v = supT[c[[2]], reg]}, {c[[1]], v, c[[3]], v =!= $Failed && TrueQ[v <= c[[3]]]}], {c, conds}];
condsOK[res_] := AllTrue[res[[All, 4]], TrueQ];
failing[res_] := Select[res, ! TrueQ[#[[4]]] &][[All, 1]];
regOff[lo_, hi_] := <|"tD" -> tD, "lo" -> {"off", lo}, "hi" -> {"off", hi}|>;
regThrHi[s1_, a_, K_] := <|"tD" -> tD, "lo" -> {"off", s1}, "hi" -> {"thr", a, K}|>;
regThrLo[a_, K_, s0_] := <|"tD" -> tD, "lo" -> {"thr", a, K}, "hi" -> {"off", s0}|>;
(* pieces covering [a, b]: width hf within dEdge of either end, width hc in between (all rational) *)
piecesOf[a_, b_, hc_, hf_, dEdge_] := Module[{cuts = {a}, x = a},
   While[x < b, x = Which[x < a + dEdge || x >= b - dEdge, Min[x + hf, b], True, Min[x + hc, b - dEdge]]; AppendTo[cuts, x]];
   Partition[cuts, 2, 1]];
(* evaluation over a list of regions: per condition the maximum value (or $Failed), and pass iff every region passes *)
evalRegions[conds_, regs_] := Module[{all = evalConds[conds, #] & /@ regs},
   Table[Module[{vals = all[[All, k, 2]], oks = all[[All, k, 4]]},
      {conds[[k, 1]], If[MemberQ[vals, $Failed], $Failed, Max[vals]], conds[[k, 3]], AllTrue[oks, TrueQ], Flatten[Position[oks, False]]}], {k, Length[conds]}]];
printRegionRes[res_] := Do[Print["    ", If[r[[4]], "ok   ", "FAIL "], r[[1]], ": ", If[r[[2]] === $Failed, "singular (a head argument reached its limit)", sci[r[[2]]]],
    "  (<= ", sci[r[[3]]], ")", If[r[[4]], "", "  failing pieces " <> ToString[r[[5]]]]], {r, res}];
supMaxRegions[e_, regs_] := Module[{vs = supT[e, #] & /@ regs}, If[MemberQ[vs, $Failed], $Failed, Max[vs]]];
