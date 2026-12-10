(* isum-formula.wl
   Closed form of the Taylor coefficients of J0 = J^OP of [C^2/Q8] (type D4) at the orbifold point OP, in the mirror
   coordinates y adapted to the superpotential:  J^c(x) = sum_n I^c_n(h) y(x)^n.  This is main.tex Section 11.4,
   "Closed form in mirror coordinates" (label ssec:isum): the coordinates are eq:ycoords, the mirror map is Lemma
   lem:mirrorA, the coefficients are Proposition prop:isum.  main_D.tex conventions, nu = 1, h = hbar = 2/z.
   NO J DATA ARE READ: this file reads no files at all.

   Provenance: everything after this comment is a VERBATIM copy of the working file a-formula.wl (Type E CRC scratchpad,
   periods/ansatz/), where it was checked exactly against all 1050 Taylor coefficients of J^OP of total degree <= 6 and
   against the period formula of Section 11.3 at degree 7.  Only this header comment was rewritten.  Verified here by
   verify-ISum.wls.

   Usage:   Get["isum-formula.wl"];  ansatzA["[a]", {1, 2, 0, 0}]
   c in {"[a]","[b]","[ab]","[-1]","0"};  m = {e_a, e_b, e_ab, e_m1}:  ansatzA[c, m] is the plain coefficient of the
   monomial x_[a]^e_a x_[b]^e_b x_[ab]^e_ab x_[-1]^e_m1 in the component of J0 along 1_c (no factorials), a Laurent
   polynomial in z.  Igen[c, n] = I^c_n(h), the coefficient of y_a^n_a y_b^n_b y_ab^n_ab y_m1^n_m1, n = {n_a, n_b, n_ab, n_m1}.
   aMirror[d] = y(x) = {y_a, y_b, y_ab, y_m1} through total degree d, in xA, xB, xAB, xM (= x_[a], x_[b], x_[ab], x_[-1]),
   graded by the degree marker aEp (set aEp -> 1).  aJpoly[c, d] = J^c through total degree d, in xA, xB, xAB, xM and h.

   MIRROR MAP (lem:mirrorA).  S_g = 2 sqrt2 sin(x_g/(2 sqrt2)) for g = a, b, ab;  s = cos(x_m1/4) + sin(x_m1/4);
     y_g  = s S_g + S_g' S_g''/2      ({g, g', g''} = {a, b, ab}),
     y_m1 = 2 sin(x_m1/2) + (S_a^2 + S_b^2 + S_ab^2)/2 + s S_a S_b S_ab/2.
   Equivalently (eq:ycoords): y_a = e1, y_m1 = e2 + 6, y_b = sqrt(-omega_-) + sqrt(omega_+),
   y_ab = sqrt(-omega_-) - sqrt(omega_+), square roots fixed by y_g = x_g + O(x^2); here K_i = k_i + 1/k_i (sans-serif K
   in main.tex), e1, e2 are elementary symmetric in K_1..K_4, omega_+ = prod_i (2 - K_i)/4, omega_- = -prod_i (2 + K_i)/4.
   With xi = mu + 1/mu the superpotential becomes (eq:Wy)
     W = xi^2 - 2 - y_a xi + y_m1 + (y_b^2 + y_ab^2 - y_b y_ab xi)/(xi^2 - 4).

   COEFFICIENTS (prop:isum).  n = (n_a, n_b, n_ab, n_m1).  For c in {[a], [-1], 0}: I^c_n = 0 unless n_b = n_ab mod 2;
   the components [b], [ab] are given by (iii) below.  For c in {[a], [-1], 0} and n_b = n_ab mod 2 put
     M = (n_b + n_ab)/2,  N = n_a + n_m1 + M;  n4 runs over 0..min(n_b, n_ab) with n4 = n_b mod 2, and
     j = n_a + n4,  P = j/2 + M,  Phi = n_a! n_m1! ((n_b - n4)/2)! ((n_ab - n4)/2)! n4!;
     (a)_k = Gamma(a + k)/Gamma(a) for every integer k, i.e. (a)_k = 1/((a-1)(a-2)...(a+k)) for k < 0.
   (i)   If n_a + n_b is odd:
           I^[a]_n = sum_n4 (-1)^(N+1)/Phi sum_{l=0}^{(j-1)/2} 2^(j-M-N-l) binom((j-1)/2, l) (1/2)_(l-M) (1/2 - h)_(N+M-l-1);
         otherwise I^[a]_n = 0.
   (ii)  A_r = 2^(P-2r-1) binom(P-r-1, r) for 0 <= r <= (P-1)/2;  At_r = 2^(P-2r-1) P/(P-r) binom(P-r, r) for 0 <= r <= P/2,
         with At_0 = 1 if P = 0;  (w_r, w'_r) = (A_r, At_r) if N is even and (At_r, A_r) if N is odd.
         (In main.tex: P is written calligraphic, and (w_r, w'_r) is written (varpi_r, varpi'_r).)
         If n_a = n_b = n_ab mod 2:
           I^[-1]_n = sum_n4 (-1)^(N+1) 2^(j/2-M)/Phi sum_r (1/2)_(r-M) w_r (1/2 - h/2)_floor(N/2) (1/2 - h/2)_(ceil(N/2)+M-r-1),
           I^0_n    = -(2/h) sum_n4 (-1)^(N+1) 2^(j/2-M)/Phi sum_r (1/2)_(r-M) w'_r (-h/2)_ceil(N/2) (-h/2)_(floor(N/2)+M-r),
         with r over the range of w_r, resp. w'_r;  otherwise I^[-1]_n = I^0_n = 0.
   (iii) I^[b]_(n_a,n_b,n_ab,n_m1) = I^[a]_(n_b,n_a,n_ab,n_m1)  and  I^[ab]_(n_a,n_b,n_ab,n_m1) = I^[a]_(n_ab,n_b,n_a,n_m1).
   In the code:  aPoch = (a)_k,  aAr = A_r,  aBr = At_r,  Igen = I^c_n.  The optional arguments Igen[c, n, sh] and
   aMirror[d, pert] (also ansatzA[c, m, pert, sh]) are used only by the negative controls of verify-ISum.wls:
   sh = 1 replaces (1/2 - h) by (3/2 - h) in (i);  pert adds pert x_[a] x_[-1] to y_a. *)

aPoch[a_, k_Integer] := If[k >= 0, Product[a + i, {i, 0, k - 1}], 1/Product[a - i, {i, 1, -k}]];
aAr[P_, r_] := 2^(P - 2 r - 1) Binomial[P - r - 1, r];
aBr[P_, r_] := If[P == 0, If[r == 0, 1, 0], 2^(P - 2 r - 1) P/(P - r) Binomial[P - r, r]];
(* options for negative controls only: "shiftA" shifts the argument of (1/2-h) in [a] by 1 *)
Igen["[a]", n_List, sh_: 0] := Igen["[a]", n, sh] = Module[{na, nb, nab, nm, M, NN, res = 0},
   {na, nb, nab, nm} = n;
   If[OddQ[nb + nab] || EvenQ[na + nb], Return[0]];
   M = (nb + nab)/2; NN = na + nm + M;
   Do[If[EvenQ[nb - n4], With[{i1 = (nb - n4)/2, i2 = (nab - n4)/2, j = na + n4},
       res += Sum[(-1)^(NN + 1) 2^(j - M - NN - l) Binomial[(j - 1)/2, l] aPoch[1/2, l - M] aPoch[1/2 + sh - h, NN + M - l - 1],
          {l, 0, (j - 1)/2}]/(na! nm! i1! i2! n4!)]], {n4, 0, Min[nb, nab]}];
   Expand[res]];
Igen["[b]", n_List, sh_: 0] := Igen["[a]", n[[{2, 1, 3, 4}]], sh];
Igen["[ab]", n_List, sh_: 0] := Igen["[a]", n[[{3, 2, 1, 4}]], sh];
Igen[c : ("[-1]" | "0"), n_List, sh_: 0] := Igen[c, n, sh] = Module[{na, nb, nab, nm, M, NN, res = 0},
   {na, nb, nab, nm} = n;
   If[OddQ[nb + nab] || OddQ[na + nb], Return[0]];
   M = (nb + nab)/2; NN = na + nm + M;
   Do[If[EvenQ[nb - n4], Module[{i1 = (nb - n4)/2, i2 = (nab - n4)/2, j = na + n4, P, coef, rmax},
       P = j/2 + M;
       If[c === "[-1]",
        coef = If[EvenQ[NN], aAr, aBr]; rmax = If[EvenQ[NN], Floor[(P - 1)/2], Floor[P/2]];
        res += Sum[(-1)^(NN + 1) 2^(j/2 - M) aPoch[1/2, r - M] coef[P, r] aPoch[1/2 - h/2, Floor[NN/2]]
             aPoch[1/2 - h/2, Ceiling[NN/2] + M - r - 1], {r, 0, rmax}]/(na! nm! i1! i2! n4!),
        coef = If[EvenQ[NN], aBr, aAr]; rmax = If[EvenQ[NN], Floor[P/2], Floor[(P - 1)/2]];
        res += Sum[(-1)^(NN + 1) 2^(j/2 - M) aPoch[1/2, r - M] coef[P, r] aPoch[-h/2, Ceiling[NN/2]]
             aPoch[-h/2, Floor[NN/2] + M - r], {r, 0, rmax}]/((-h/2) na! nm! i1! i2! n4!)]]], {n4, 0, Min[nb, nab]}];
   Expand[Together[res]]];

(* ---- mirror map as a truncated series (graded by total degree) ---- *)
aXv = {xA, xB, xAB, xM};
aMirror[dmax_Integer, pert_: 0] := aMirror[dmax, pert] = Module[{S, cc, y, ser},
   ser[f_] := Expand[Normal[Series[f /. Thread[aXv -> aEp aXv], {aEp, 0, dmax}]]];
   S = 2 Sqrt[2] Sin[# /(2 Sqrt[2])] & /@ aXv[[1 ;; 3]];
   cc = Cos[xM/4] + Sin[xM/4];
   y = {cc S[[1]] + S[[2]] S[[3]]/2, cc S[[2]] + S[[1]] S[[3]]/2, cc S[[3]] + S[[1]] S[[2]]/2,
     2 Sin[xM/2] + (S[[1]]^2 + S[[2]]^2 + S[[3]]^2)/2 + cc S[[1]] S[[2]] S[[3]]/2};
   y = ser /@ y;
   y[[1]] += pert aEp^2 xA xM;     (* control only: perturbs one mirror-map coefficient *)
   y];
aTr[p_, d_] := Expand[p] /. aEp^k_ /; k > d -> 0;
(* J^c as a polynomial in the x's through degree d: sum_{|n|<=d} I^c_n y(x)^n *)
aJpoly[c_String, d_Integer, pert_: 0, sh_: 0] := aJpoly[c, d, pert, sh] = Module[{y = aMirror[d, pert], ns, pw = <||>, res = 0},
   ns = SortBy[Select[Tuples[Range[0, d], 4], Total[#] <= d &], Total];
   pw[{0, 0, 0, 0}] = 1;
   Do[With[{i = FirstPosition[n, _?Positive][[1]]}, pw[n] = aTr[pw[n - UnitVector[4, i]] y[[i]], d]], {n, Rest[ns]}];
   Do[With[{ig = Igen[c, n, sh]}, If[ig =!= 0, res += ig pw[n]]], {n, ns}];
   Expand[aTr[res, d] /. aEp -> 1]];
ansatzA[c_String, m_List, pert_: 0, sh_: 0] := Module[{d = Total[m], p},
   p = aJpoly[c, d, pert, sh];
   Do[p = Coefficient[p, aXv[[k]], m[[k]]], {k, 4}];
   Expand[(p /. Thread[aXv -> 0]) /. h -> 2/z]];
