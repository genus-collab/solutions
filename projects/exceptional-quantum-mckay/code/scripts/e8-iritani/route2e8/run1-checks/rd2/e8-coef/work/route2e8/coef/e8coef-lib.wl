(* [pkg] location block 26f753b1, line 1 of 2 (the archived source's work/ location block) was removed by the packer: Global`TCWork and Global`TCProj are set by the package header above *)
(* [pkg] location block 26f753b1, line 2 of 2 was removed by the packer *)
(* e8coef-lib.wl : E8 Iritani form, Part A, stage 2, the bundle e8-coef (coef agent, day 0, 9 Oct 2026).  The library of the exact-coefficient
   reconstruction: D(Lambda; X) = sum_m a_m(t) Lambda^m along X = j xi + t d, a_m = sum_k b_{m,k} q^k (q = e^t, |k| <= K_m), b_{m,k} in Z[zeta120],
   by the FAMILY ROUTE modulo primes p = 1 mod N (the E8 analogue of work/route2e7/cert7/e7coef-lib.wl; the Stage 0 prototype is
   E8S0/coef/e8coef-lib.wl, whose algorithm is kept unchanged here; this version takes the weights from the shared module e8weights.wl, the
   direction, the K_m and N from data/e8-size.m, and evaluates the same recursion with vectorised bookkeeping -- cached block totals, a
   vectorised Jacobian and a tree product of the 240 root series; dev/famcmp.wls compared it with the prototype bit for bit).
   MATHEMATICS.  D(Lambda; X) = Delta(X'(Lambda)) = Disc(u(X) - Lambda e_3), Delta = prod over the 240 roots of (1 - e^beta) (lem:E8disc), X'(Lambda)
   the formal family with u_i(X') = u_i(X) (i != 3), u_3(X') = u_3(X) - Lambda; the Taylor coefficients of X' are found order by order from the
   8 x 8 Jacobian J = du/dx (Dynkin-label coordinates x_k, e^{x_k} = e^{<alpha_k, X>}), which must be invertible mod p.  u_7, u_1, u_8 come from the
   power sums p_1..p_5 of the 248, p_1, p_2 of the 3875 and p_1 of the 147250 through E8TrFundFormulas (E8Char.nb; divisions by 2, 6, 24, 120 as
   modular inverses), the other five u_i by the same formulas (the Stage 0 code, verified there: u(0) = dims, u(xi) = (1,3,0,3,-3,3,-2,-2)).
   The weights (root coordinates c_w) of the 248, 3875, 147250 are the 240 roots, the orbits W omega_1 (2160), W omega_6 (6720), W omega_8 (17280)
   with the multiplicities of e8weights.wl (regenerated from scripts/data/e8/e8-orbits.m and checked there, decision D7).
   THE SAMPLE CIRCLE.  e^{<w, X>} = zeta120^(-j m_w) q^(b_w) with m_w = c_w . marks (<alpha_k, xi> = -2 pi i marks_k/120, eq:E8cfpt) and
   b_w = c_w . d.  Mod p: zeta120 -> zp120 = g^((p-1)/120), q -> c0 omega^i (i = 0..N-1), omega = g^((p-1)/N), c0 = g, g = PrimitiveRoot[p].
   No sample lies on a wall: e^beta = 1 would need c0^b in mu_N (zeta^a omega^(i b) is an N-th root of unity since 120 | N), i.e. (p-1)/N | b,
   impossible for 0 < |b| <= <theta, d> = 42 < (p-1)/N.  The inverse DFT over the N samples gives b_{m,k}(zp120^j) c0^k for the N frequencies
   k = -(N/2 - 1) .. N/2 (N even); since |k| <= K_m <= K_0 and 2 K_0 + 1 <= N there is no aliasing, and the coefficients outside |k| <= K_m
   must vanish (a check of every sample value).  Names start with e8c.  ASCII only. *)
e8cVersion = "e8coef-lib.wl 2026-10-09 (coef day 0)";
Global`pkgGet[Global`TCWork <> "/route2e8/coef/e8weights.wl"];
e8cDir = Global`TCWork <> "/route2e8/coef/";
e8cSize = Global`pkgGet[e8cDir <> "data/e8-size.m"];
e8cBoundData = Global`pkgGet[e8cDir <> "data/e8-bound.m"];
e8cDD = e8cSize["dd"]; e8cK = e8cSize["Kb"]; e8cN = e8cSize["N120"];
e8cKLo = -Floor[(e8cN - 1)/2]; e8cKs = Range[e8cKLo, e8cKLo + e8cN - 1];        (* the N frequencies of the full inverse DFT *)
e8cW = e8wW; e8cMarks = e8wMarks; e8cUDims = e8wUDims;
e8cA = Mod[-e8cW . e8cMarks, 120];                                                (* zeta120 exponent of e^{<w, xi>} *)
e8cB = e8cW . e8cDD;                                                              (* q exponent of e^{<w, X>} *)
e8cUnits = Select[Range[120], GCD[#, 120] == 1 &];
e8cRR = e8wRange[240]; e8cR2 = e8wRange[2160]; e8cR6 = e8wRange[6720]; e8cR17 = e8wRange[17280];
e8cBlocks = {{e8cRR, 1}, {e8cRR, 2}, {e8cRR, 3}, {e8cRR, 4}, {e8cRR, 5}, {e8cR2, 1}, {e8cR2, 2}, {e8cR6, 1}, {e8cR17, 1}};   (* (weights, power) *)
e8cBlkIdx = e8cBlocks[[All, 1]]; e8cBlkK = e8cBlocks[[All, 2]];
e8cKW = Table[e8cBlkK[[b]] e8cW[[e8cBlkIdx[[b]]]], {b, 9}];                      (* k x the block's weights: d/dx of e^{k <w, X>} = k w e^{k <w, X>} *)
(* the multiplicities, from the module (C5 there: equal to the independent record) *)
e8cM248 = {e8wMult[248][0], e8wMult[248][240]};
e8cM3875 = {e8wMult[3875][0], e8wMult[3875][240], e8wMult[3875][2160]};
e8cM147 = {e8wMult[147250][0], e8wMult[147250][240], e8wMult[147250][2160], e8wMult[147250][6720], e8wMult[147250][17280]};
e8cThetaD = e8cMarks . e8cDD;
e8cUXi = {1, 3, 0, 3, -3, 3, -2, -2};
e8cC9 = -337500;
e8cDXi = Module[{L}, CoefficientList[337500 (2 - L)^5 (2 + L)^4, L]];            (* D(Lambda; xi) = eq:E8P0 at mu = 1 *)
e8cChecks = {
   {"lib: the weight module e8weights.wl passed all its checks (C0-C7)", TrueQ[e8wOK]},
   {"lib: data/e8-size.m has d = (2,1,1,2,1,1,1,3) (decision D1), K = (1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0), N = 3720 = 120 Ceiling[(2 K_0 + 1)/120]",
    e8cDD === {2, 1, 1, 2, 1, 1, 1, 3} && e8cK === {1824, 1625, 1426, 1226, 1025, 823, 620, 416, 210, 0} && e8cN == 3720 && e8cN == 120 Ceiling[(2 e8cK[[1]] + 1)/120]},
   {"lib: data/e8-bound.m was made for the same d, K and N, and lists 22 primes", e8cBoundData["dd"] === e8cDD && e8cBoundData["K"] === e8cK && e8cBoundData["N"] == e8cN && Length[e8cBoundData["primes"]] == 22},
   {"lib: the multiplicities are 248: (0 -> 8, roots -> 1); 3875: (35, 7, 1); 147250: (370, 111, 29, 6, 1)", e8cM248 === {8, 1} && e8cM3875 === {35, 7, 1} && e8cM147 === {370, 111, 29, 6, 1}},
   {"lib: the q-exponents of the 240 roots lie in [-42, 42] with <theta, d> = 42, none is 0 (d regular), and the full-window frequencies are -1859..1860",
    e8cThetaD == 42 && Max[Abs[e8cB[[e8cRR]]]] == 42 && FreeQ[e8cB[[e8cRR]], 0] && e8cKs === Range[-1859, 1860]}};
e8cOK = AllTrue[e8cChecks[[All, 2]], TrueQ];
(* ---- arithmetic mod p ---- *)
e8cSetPrime[p_] := Module[{g},
   e8cp = p; g = PrimitiveRoot[p]; e8cG = g;
   e8cz120 = PowerMod[g, (p - 1)/120, p];
   e8czTab = FoldList[Mod[#1 e8cz120, p] &, 1, ConstantArray[0, 119]];         (* zp120^a, a = 0..119 *)
   {e8cInv2, e8cInv6, e8cInv24, e8cInv120} = PowerMod[#, -1, p] & /@ {2, 6, 24, 120};
   If[Mod[p - 1, e8cN] == 0,
    e8cOm = PowerMod[g, (p - 1)/e8cN, p]; e8cC0 = g;
    e8cOmTab = FoldList[Mod[#1 e8cOm, p] &, 1, ConstantArray[0, e8cN - 1]];  (* omega^k, k = 0..N-1 *)
    e8cCB = PowerMod[e8cC0, e8cB, p];                                          (* c0^b_w *)
    e8cC0Unscale = PowerMod[e8cC0, -e8cKs, p];                                  (* c0^-k on the N frequencies *)
    e8cInvN = PowerMod[e8cN, -1, p],
    e8cOm = None];
   p];
(* the setup checks of a prime (one {label, value} per check) *)
e8cPrimeChecks[] := Module[{p = e8cp, fp = FactorInteger[e8cp - 1][[All, 1]], fN = FactorInteger[e8cN][[All, 1]]},
   {{"p is prime, p < 2^31, p = 1 mod N = " <> ToString[e8cN], PrimeQ[p] && p < 2^31 && Mod[p - 1, e8cN] == 0},
    {"g = c0 = PrimitiveRoot[p] = " <> ToString[e8cG] <> " has order p - 1 (g^((p-1)/r) != 1 for every prime r | p - 1)", AllTrue[fp, PowerMod[e8cG, (p - 1)/#, p] != 1 &]},
    {"zp120 = " <> ToString[e8cz120] <> " has order exactly 120", PowerMod[e8cz120, 120, p] == 1 && AllTrue[{2, 3, 5}, PowerMod[e8cz120, 120/#, p] != 1 &]},
    {"omega = " <> ToString[e8cOm] <> " has order exactly N", PowerMod[e8cOm, e8cN, p] == 1 && AllTrue[fN, PowerMod[e8cOm, e8cN/#, p] != 1 &]},
    {"(p - 1)/N = " <> ToString[(p - 1)/e8cN] <> " > <theta, d> = 42: no sample of the circle c0 omega^i lies on a wall", (p - 1)/e8cN > e8cThetaD}}];
(* the exponentials at (embedding j, sample i): e^{<w, X>} = zeta^(-j m_w) (c0 omega^i)^b_w; at the torsion point j xi (q = 1); at X = 0 *)
e8cE0[j_, i_] := Mod[Mod[e8czTab[[Mod[j e8cA, 120] + 1]] e8cCB, e8cp] e8cOmTab[[Mod[i e8cB, e8cN] + 1]], e8cp];
e8cExi[j_] := e8czTab[[Mod[j e8cA, 120] + 1]];
e8cOne[] := ConstantArray[1, Length[e8cW]];
(* ---- truncated power series mod p (lists of coefficients, all of the same length) ---- *)
e8csMul[a_, b_] := Module[{n = Length[a]}, Mod[Table[Take[a, k] . Reverse[Take[b, k]], {k, n}], e8cp]];
e8csc[c_, s_] := Mod[Mod[c, e8cp] s, e8cp];
(* u from the power sums (E8TrFundFormulas; the Stage 0 code verbatim) *)
e8cuSer[t7_, t1_, t8_] := Module[{p = e8cp, m = e8csMul, a1, a2, a3, a4, a5, b1, b2, c1, a11, a111, a1111, u1, u2, u3, u4, u5, u6, u7, u8},
   {a1, a2, a3, a4, a5} = t7; {b1, b2} = t1; c1 = t8[[1]];
   a11 = m[a1, a1]; a111 = m[a11, a1]; a1111 = m[a11, a11];
   u7 = a1;
   u6 = e8csc[e8cInv2, a11 - 2 a1 - a2];
   u5 = e8csc[e8cInv6, a111 - 6 a11 - 3 m[a1, a2] + 6 a1 + 2 a3];
   u4 = e8csc[e8cInv24, a1111 - 12 a111 - 6 m[a11, a2] + 36 a11 + 12 m[a1, a2] + 8 m[a1, a3] - 24 a1 + 3 m[a2, a2] - 12 a2 - 6 a4];
   u3 = e8csc[e8cInv120, m[a1111, a1] - 20 a1111 - 10 m[a111, a2] + 120 a111 - 20 m[a2, a3] + 60 m[a11, a2] + 20 m[a11, a3] - 240 a11 + 120 a1 - 120 m[a1, a2] + 15 m[a1, m[a2, a2]] - 40 m[a1, a3] - 30 m[a1, a4] + 24 a5];
   u1 = b1;
   u2 = Mod[b1 + e8csc[e8cInv2, m[b1, b1] - b2] - m[b1, a1] + c1, p];
   u8 = c1;
   Mod[{u1, u2, u3, u4, u5, u6, u7, u8}, p]];
(* the power sums from the nine block series A[[b]] (sums over the block of e^{k <w, X>}, as series) with the multiplicities *)
e8cuFromBlocks[A_] := Module[{nn = Length[A[[1]]] - 1, p = e8cp, one, t7, t1, t8},
   one = UnitVector[nn + 1, 1];
   t7 = Table[Mod[e8cM248[[1]] one + e8cM248[[2]] A[[k]], p], {k, 1, 5}];
   t1 = {Mod[e8cM3875[[1]] one + e8cM3875[[2]] A[[1]] + e8cM3875[[3]] A[[6]], p], Mod[e8cM3875[[1]] one + e8cM3875[[2]] A[[2]] + e8cM3875[[3]] A[[7]], p]};
   t8 = {Mod[e8cM147[[1]] one + e8cM147[[2]] A[[1]] + e8cM147[[3]] A[[6]] + e8cM147[[4]] A[[8]] + e8cM147[[5]] A[[9]], p]};
   e8cuSer[t7, t1, t8]];
e8cPowers[E0_] := Table[PowerMod[E0[[e8cBlkIdx[[b]]]], e8cBlkK[[b]], e8cp], {b, 9}];
e8cuAt[E0_] := e8cuFromBlocks[Table[{Mod[Total[e], e8cp]}, {e, e8cPowers[E0]}]][[All, 1]];
(* the Jacobian du/dx (rows u_i, columns x_k): the first-order series of the power sums along e_k, vectorised over the 8 directions *)
e8cJac[Ek_] := Module[{p = e8cp, tot0, dirs},
   tot0 = Table[Mod[Total[Ek[[b]]], p], {b, 9}];
   dirs = Table[Mod[Ek[[b]] . e8cKW[[b]], p], {b, 9}];
   Transpose[Table[e8cuFromBlocks[Table[{tot0[[b]], dirs[[b, kk]]}, {b, 9}]][[All, 2]], {kk, 8}]]];
(* the product of the 240 truncated series (rows of a 240 x (nn+1) matrix) by a balanced tree, vectorised over the pairs *)
e8cSerProd[rows0_] := Module[{rows = rows0, p = e8cp, n1 = Length[rows0[[1]]], h, a, b, c},
   While[Length[rows] > 1,
    h = Floor[Length[rows]/2]; a = rows[[1 ;; 2 h ;; 2]]; b = rows[[2 ;; 2 h ;; 2]];
    c = Transpose[Table[Mod[Sum[Mod[a[[All, i + 1]] b[[All, k - i + 1]], p], {i, 0, k}], p], {k, 0, n1 - 1}]];
    rows = If[OddQ[Length[rows]], Append[c, Last[rows]], c]];
   First[rows]];
(* D(Lambda; X) mod p from the exponentials E0 (26400 values): the order-nn Taylor series in Lambda of prod_roots (1 - e^beta) along the family
   (moving coordinate u_mv, mv = 3 for the curve); returns {coefficients of Lambda^0..nn, det J}, or {$Failed, 0} when J is singular mod p.
   Order n: the series coefficient E^(k)_n of e^{k <w, X'>} is (1/n) sum_{m=1}^{n} m k S_m E^(k)_{n-m} with S_m = <w, z_m> (exp of a series); the
   part without z_n gives the residual R of u at order n, and J z_n = -R - [n = 1] e_mv. *)
e8cFamD[E0_, nn_, mv_: 3] := Module[{p = e8cp, Ek, J, dJ, Eb, Tot, Sn, rb, A, R, zn, invn, rows},
   Ek = e8cPowers[E0]; J = e8cJac[Ek];
   dJ = Det[J, Modulus -> p];
   If[dJ == 0, Return[{$Failed, 0}, Module]];
   Eb = Table[Join[{Ek[[b]]}, ConstantArray[0, {nn, Length[Ek[[b]]]}]], {b, 9}];
   Tot = Table[Join[{Mod[Total[Ek[[b]]], p]}, ConstantArray[0, nn]], {b, 9}];
   Sn = ConstantArray[0, {nn, Length[E0]}];
   Do[
    invn = PowerMod[n, -1, p];
    rb = Table[If[n == 1, ConstantArray[0, Length[Ek[[b]]]],
       Mod[Mod[Sum[Mod[Mod[m e8cBlkK[[b]] Sn[[m, e8cBlkIdx[[b]]]], p] Eb[[b, n - m + 1]], p], {m, 1, n - 1}], p] invn, p]], {b, 9}];
    A = Table[Append[Tot[[b, 1 ;; n]], Mod[Total[rb[[b]]], p]], {b, 9}];
    R = e8cuFromBlocks[A][[All, n + 1]];
    zn = LinearSolve[J, Mod[-R - If[n == 1, UnitVector[8, mv], 0], p], Modulus -> p];
    Sn[[n]] = Mod[e8cW . zn, p];
    Do[Eb[[b, n + 1]] = Mod[rb[[b]] + Mod[Mod[e8cBlkK[[b]] Sn[[n, e8cBlkIdx[[b]]]], p] Eb[[b, 1]], p], p];
     Tot[[b, n + 1]] = Mod[Total[Eb[[b, n + 1]]], p], {b, 9}], {n, 1, nn}];
   rows = Mod[Transpose[Join[{1 - Eb[[1, 1]]}, -Eb[[1, 2 ;; nn + 1]]]], p];   (* 240 x (nn + 1): the series 1 - e^beta(X'(Lambda)) of the roots *)
   {e8cSerProd[rows], dJ}];
(* the full inverse DFT: vals = nm x N values f_m(c0 omega^i), i = 0..N-1  ->  nm x N coefficients of q^k for k in e8cKs: e8cInvDFTRaw gives
   them times c0^k (the circle is scaled by c0), e8cInvDFT unscales them (times c0^-k).
   The values are split into 16-bit halves so that every machine dot product stays below 2^63 (entries < 2^31, N = 3720 terms). *)
e8cInvDFTRaw[vals_, chunk_: 400] := Module[{p = e8cp, V = Transpose[vals], vLo, vHi, out = {}, rows},
   vLo = Mod[V, 2^16]; vHi = Quotient[V, 2^16];
   Do[Module[{kk = e8cKs[[a ;; Min[a + chunk - 1, e8cN]]]},
     rows = e8cOmTab[[#]] & /@ (Mod[-Outer[Times, kk, Range[0, e8cN - 1]], e8cN] + 1);
     out = Join[out, Mod[Mod[2^16 Mod[rows . vHi, p] + rows . vLo, p] e8cInvN, p]]], {a, 1, e8cN, chunk}];
   Transpose[out]];                                                              (* the coefficients times c0^k (scaled) *)
e8cInvDFT[vals_] := Mod[# e8cC0Unscale, e8cp] & /@ e8cInvDFTRaw[vals];         (* unscaled: b_{m,k}(zp120^j) mod p *)
(* the window |k| <= K of a full-frequency vector, and the part outside it *)
e8cWin[v_, K_] := v[[(-K - e8cKLo + 1) ;; (K - e8cKLo + 1)]];
e8cOut[v_, K_] := Join[v[[1 ;; (-K - e8cKLo)]], v[[(K - e8cKLo + 2) ;; -1]]];
(* the circle values of a Laurent polynomial (coefficients for k = -K..K): sum_k c_k (c0 omega^i)^k, i = 0..N-1 *)
e8cCircleValues[coef_, K_, chunk_: 400] := Module[{p = e8cp, ks = Range[-K, K], cs, cLo, cHi, out = {}, rows},
   cs = Mod[coef PowerMod[e8cC0, ks, p], p]; cLo = Mod[cs, 2^16]; cHi = Quotient[cs, 2^16];
   Do[Module[{ii = Range[a - 1, Min[a + chunk - 1, e8cN] - 1]},
     rows = e8cOmTab[[#]] & /@ (Mod[Outer[Times, ii, ks], e8cN] + 1);
     out = Join[out, Mod[2^16 Mod[rows . cHi, p] + rows . cLo, p]]], {a, 1, e8cN, chunk}];
   out];
(* the exact a_0 = prod over the 240 roots of (1 - zeta120^(j a) q^b) mod p, as the coefficients of q^k, k = -K_0..K_0 *)
e8cA0modp[j_] := Module[{p = e8cp, kmax = e8cK[[1]], poly},
   poly = Normal[SparseArray[{kmax + 1 -> 1}, 2 kmax + 1]];
   Do[Module[{a = Mod[j e8cA[[r]], 120], b = e8cB[[r]], c, sh},
      c = e8czTab[[a + 1]];
      sh = If[b >= 0, Join[ConstantArray[0, b], Drop[poly, -b]], Join[Drop[poly, -b], ConstantArray[0, -b]]];
      poly = Mod[poly - c sh, p]], {r, e8cRR}];
   poly];
(* exact arithmetic in Z[zeta120] (for the CRT): elements as 32-vectors in the power basis zeta^l, l < 32; Phi_120 = Cyclotomic[120, x] *)
e8cPhi = Module[{x}, CoefficientList[Cyclotomic[120, x], x]];
e8cZPow = Module[{x}, Table[PadRight[CoefficientList[PolynomialRemainder[x^a, Cyclotomic[120, x], x], x], 32], {a, 0, 119}]];   (* zeta^a in the basis *)
e8cMulZ[a_] := Transpose[Table[e8cZPow[[Mod[a + l, 120] + 1]], {l, 0, 31}]];   (* multiplication by zeta^a *)
e8cConjMat = Transpose[Table[e8cZPow[[Mod[-l, 120] + 1]], {l, 0, 31}]];   (* complex conjugation zeta^l -> zeta^-l on coordinate vectors *)
