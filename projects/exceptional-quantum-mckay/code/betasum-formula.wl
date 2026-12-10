(* betasum-formula.wl
   The finite Beta-sum formula for the Taylor coefficients of J0 = J^OP of [C^2/Q8] (type D4) at the orbifold
   point OP, as stated in main.tex, Section 11 ("A finite Beta-sum formula for J0").  main_D.tex conventions,
   nu = 1, h = hbar = 2/z.  The formula comes from the period Pi_1 by the method of regions (outer region: FP
   integrals Ired -> Beta sums; inner region: kernels B(-j-1/2, h+1)/2), with the h4 insertion R4 = 1 + s4/(C+1)
   and the reflection Pi_1(x) = e^{-2 pi i h} Pi_4(x').   NO J DATA ARE READ: this file reads no files at all.

   Provenance: everything after this comment is a VERBATIM copy of the working file b-formula.wl (Type E CRC
   scratchpad, periods/ansatz/), where it was checked exactly against all 1050 Taylor coefficients of J^OP of
   total degree <= 6.  Only this header comment was rewritten.  Verified here by verify-BetaSum.wls.

   Usage:   bN = 6;  Get["betasum-formula.wl"];  ansatzB["[b]", {1, 2, 1, 2}]      (valid for total degree <= bN)
   c in {"[a]","[b]","[ab]","[-1]","0"};  m = {e_a, e_b, e_ab, e_m1}: ansatzB[c, m] is the plain coefficient of the
   monomial x_[a]^e_a x_[b]^e_b x_[ab]^e_ab x_[-1]^e_m1 in the component of J0 along 1_c (no factorials).
   Returns a Laurent polynomial in z at nu = 1.  Total degree > bN returns $Failed.

   Formula.  m4 = {p1,p4,q,r} <-> h1^p1 h4^p4 xa^q xm^r, where h1 = c(x_b + x_ab), h4 = c(x_b - x_ab), c = i/(2 sqrt2),
   xa = x_[a], xm = x_[-1];  PS[m4] := e^{2 pi i h} Pi_1[m4]:
     p4 odd:          0
     p1 even (outer): sum_{k=0}^{p1/2} sum_{n=0}^{p4/2} [h1^p1] binom(h,k)(-s1)^k  [h4^p4] binom(h,n) s4^n
                        sum_{J=0}^{q+r} sum_{j=0}^{J} c^{q,r}_{J,j}(h) Ired[h-J, C^j (C-1)^-k (C+1)^-n],
                      c^{q,r}_{J,j} = [xa^q xm^r A-degree J, C^j] of (1 + d2 A2)^h (1 + d3 A3)^h, A2 = (2C+sqrt2)E, A3 = (2C-sqrt2)E,
                      E = 1/(2cosh 2v), d2 = 2cosh L2 + sqrt2, d3 = 2cosh L3 - sqrt2 (L2, L3: log k2, log k3),
                      s1 = cosh h1 - 1, s4 = cosh h4 - 1, C = cosh v.
     p1 odd (inner):  sum_j [h1^(p1-1) h4^p4 xa^q xm^r w^(2j)] F  x  2^h Kin[j],  Kin[j] = B(-j-1/2, h+1)/2,
                      F = (1+dG)^h (1+dR)^h (1+dR4)^h, dG = G(h1 w)/2 - 1, dR = R1(h1 w,h1)/(1-w^-2) - 1, dR4 = s4/(cosh(h1 w)+1).
     Ired[a, r] = (1/2) FP int_R (2cosh 2v)^a r(cosh v) dv: two-level even/odd reduction -> finite Beta sum.
   Each Beta term is reduced (Gamma recursion) to one of E = e^{2 pi i h} x row 1 of B (main_D (5.81)), columns
   [a], [b](=[ab]), [-1], 0:  PS[m4] = E_a P_a + E_b P_b + E_m P_m + E_0 P_0, P rational in h.  Then
     row 1:  J_a = P_a[m4], J_b + J_ab = P_b[m4], J_-1 = P_m[m4], J_0 = P_0[m4];
     row 4 (reflection, Pi_4[m4] = (-1)^q PS[swap m4], row 4 of B = (-E_a, E_b, -E_b, E_m, E_0)):  J_b - J_ab = (-1)^q P_b[swap m4].
   Controls (argument ctl of the *c functions; default bCtl0), used only by the negative controls of verify-BetaSum.wls:
     "inner"->0 drops the inner region; "sheet"->1 principal sheet (Pi_1 without e^{-2 pi i h});
     "drop"->1 drops the lowest term of the even-even (v3) Laurent sum in every Ired with >= 2 such terms;
     "refl"->0 reflection without x_a -> -x_a; "rphase"->1 reflection with the wrong phase (extra e^{-4 pi i h});
     "sg4"->-1 wrong sign of s4; "ins"->0 drops the (C+1)^-n insertion (outer); "r4in"->0 drops R4 in the inner region. *)

If[! IntegerQ[bN], bN = 6];
bcc = I/(2 Sqrt[2]);
bComps = {"[a]", "[b]", "[ab]", "[-1]", "0"};
bCtl0 = <|"inner" -> 1, "sheet" -> 0, "drop" -> 0, "refl" -> 1, "rphase" -> 0, "sg4" -> 1, "ins" -> 1, "r4in" -> 1|>;
bBinom[x_, k_Integer] := Product[x - i, {i, 0, k - 1}]/k!;

(* ---------- Ired (copied from coll-h1-common.wl, symbols renamed; optional control "drop") ---------- *)
bLt[e_] := Module[{ex = Expand[e]}, Which[ex === 0, {}, Head[ex] === Plus, List @@ ex, True, {ex}]];
bLS[e_, x_, f_] := Total[(# /. x -> 1) f[Exponent[#, x]] & /@ bLt[e]];
bSubsL[e_, rule_, x_] := Module[{t = Together[e]},
   Expand[Apart[Together[Expand[Numerator[t] /. rule]/Expand[Denominator[t] /. rule]], x]]];
bIred[a_, r_, drop_: 0] := Module[{re, ro, rho, rhoe, rhoo, v1, v2, v3, l3},
   re = Together[(r + (r /. bC -> -bC))/2]; ro = Together[(r - (r /. bC -> -bC))/(2 bC)];
   v1 = bLS[bSubsL[ro, bC -> Sqrt[1 + bX^2], bX], bX, (1/2) 2^a 2^(-#/2 - 1/2) Beta[#/2 + 1/2, -a - #/2 - 1/2] &];
   rho = bSubsL[re, bC -> Sqrt[(1 + bD)/2], bD];
   rhoe = Together[(rho + (rho /. bD -> -bD))/2]; rhoo = Together[(rho - (rho /. bD -> -bD))/(2 bD)];
   v2 = bLS[bSubsL[rhoo, bD -> Sqrt[1 + bX^2], bX], bX, (1/4) 2^a Beta[#/2 + 1/2, -a/2 - #/2 - 1/2] &];
   l3 = bLt[bSubsL[rhoe, bD -> Sqrt[1 + bX], bX]];
   If[drop == 1 && Length[l3] > 1, l3 = Rest[SortBy[l3, Exponent[#, bX] &]]];
   v3 = Total[((# /. bX -> 1) (2^a/4) Beta[Exponent[#, bX] + 1/2, -a/2 - Exponent[#, bX]]) & /@ l3];
   v1 + v2 + v3];
bKin[j_] := 2^h Beta[-j - 1/2, h + 1]/2;          (* 2^h x FP int_{-inf}^{-1} (1 - w^-2)^h w^(2j) dw *)

(* ---------- reduction to the row-1 families (copied from coll-h1-exact-mixed.wls, renamed) ---------- *)
bPoch[a_, n_Integer] := If[n >= 0, Product[a + i, {i, 0, n - 1}], 1/Product[a - i, {i, 1, -n}]];
bGRed[arg_] := Module[{c = Coefficient[Expand[arg], h], y0 = Expand[arg] /. h -> 0, b0, n},
   If[c === 0, Gamma[arg], b0 = y0 - Floor[y0]; n = Floor[y0]; bGm[c, b0] bPoch[c h + b0, n]]];
bGform[e_] := e /. Beta[u_, v_] :> Gamma[u] bGRed[v]/bGRed[u + v] /. Gamma[a_] /; ! FreeQ[a, h] :> bGRed[a];
bErow = {-2^(h - 3/2) Sqrt[Pi] Gamma[1/2 - h]/Gamma[-h], -I 2^(h - 3/2) Sqrt[Pi] Gamma[1 + h]/Gamma[1/2 + h],
   -2^(h - 2) Sqrt[Pi] Gamma[1/2 - h/2]/Gamma[-h/2], -2^(h - 2) Sqrt[Pi] Gamma[1 - h/2]/Gamma[1/2 - h/2]};
bEG = bGform /@ bErow;
bFamily[g_] := Module[{f = Select[Range[4], FreeQ[Together[g/bEG[[#]]], bGm] &]}, If[Length[f] == 1, First[f], $Failed]];
bDecomp[e_] := Module[{p = {0, 0, 0, 0}, ok = True},
   Do[Module[{g = bGform[t], f}, f = bFamily[g];
      If[f === $Failed, ok = False, p[[f]] += Together[g/bEG[[f]]]]], {t, bLt[e]}];
   If[ok, Together /@ p, $Failed]];

bBlk[J_, j_, k_, n_, drop_] := bBlk[J, j, k, n, drop] = bIred[h - J, bC^j (bC - 1)^-k (bC + 1)^-n, drop];
bBlkV[J_, j_, k_, n_, drop_] := bBlkV[J, j, k, n, drop] = bDecomp[bBlk[J, j, k, n, drop]];
bKinV[j_] := bKinV[j] = bDecomp[bKin[j]];

(* ---------- outer region: x-expansion of G^h / (2cosh2v)^h ---------- *)
bL2 = -3 Pi I/4 + ep (bcc xa + I xm/4); bL3 = -Pi I/4 + ep (bcc xa - I xm/4);
bd2 = Expand[Normal[Series[2 Cosh[bL2] + Sqrt[2], {ep, 0, bN}]]];
bd3 = Expand[Normal[Series[2 Cosh[bL3] - Sqrt[2], {ep, 0, bN}]]];
bTrE[e_, n_] := Module[{cl = CoefficientList[Expand[e], ep]}, Expand[cl[[1 ;; Min[n + 1, Length[cl]]]] . (ep^Range[0, Min[n, Length[cl] - 1]])]];
bBinSer[d_, n_, tr_] := Module[{pw = NestList[tr[# d, n] &, 1, n]}, Expand[Sum[bBinom[h, k] pw[[k + 1]], {k, 0, n}]]];
bGxS := bGxS = bTrE[bBinSer[bd2 A2, bN, bTrE] bBinSer[bd3 A3, bN, bTrE], bN];
(* p_J(C) = coefficient of E^J (J = total A-degree), as a polynomial in C *)
bPJ[{q_, r_}] := bPJ[{q, r}] = Module[{e = Expand[Coefficient[Coefficient[Coefficient[bGxS, ep, q + r], xa, q], xm, r]], rules},
   If[e === 0, <||>,
    rules = CoefficientRules[e, {A2, A3}];
    GroupBy[rules, Total[First[#]] &, Expand[Total[(Last[#] (2 bC + Sqrt[2])^#[[1, 1]] (2 bC - Sqrt[2])^#[[1, 2]]) & /@ #]] &]]];
bsS = Sum[et^(2 i)/(2 i)!, {i, 1, Floor[bN/2] + 1}];                  (* cosh - 1, enough terms for degree bN *)
bCpk[p_, k_, sg_] := bCpk[p, k, sg] = Coefficient[Expand[bBinom[h, k] (sg bsS)^k], et, p];
(* generic outer sum; blk[J, j, k, n] is either the Beta block or its family vector *)
bOuterGen[{p_, p4_, q_, r_}, ctl_, blk_, zero_] := Module[{pj = bPJ[{q, r}], tot = zero},
   Do[Module[{c = Expand[bCpk[p, k, -1] bCpk[p4, n, ctl["sg4"]]]},
      If[c =!= 0,
       KeyValueMap[Function[{J, poly}, Do[Module[{cj = Coefficient[poly, bC, j]},
            If[cj =!= 0, tot += c cj blk[J, j, k, n ctl["ins"], ctl["drop"]]]], {j, 0, Exponent[poly, bC]}]], pj]]],
    {k, 0, Floor[p/2]}, {n, 0, Floor[p4/2]}];
   tot];

(* ---------- inner region: series in (h1 = et, h4 = e4, x-bookkeeping ep) to total degree bN - 1 ---------- *)
bNi = bN - 1;
bTrI[e_, n_] := Module[{cl = CoefficientList[Expand[e /. {et -> tt et, e4 -> tt e4, ep -> tt ep}], tt]},
   Expand[Total[cl[[1 ;; Min[n + 1, Length[cl]]]]]]];
bch[y_, n_] := Sum[2 y^(2 i)/(2 i)!, {i, 0, Floor[n/2]}];                   (* 2 cosh y, truncated *)
bdG := bdG = bTrI[(bch[et w, bNi] + bd2 - Sqrt[2]) (bch[et w, bNi] + bd3 + Sqrt[2])/2 - 1, bNi];
bdR := bdR = Module[{s = Normal[Series[(Cosh[et w] - Cosh[et])/((Cosh[et w] - 1) (1 - w^-2)) - 1, {et, 0, bNi}]]},
    Expand[Sum[Together[Coefficient[s, et, j]] et^j, {j, 1, bNi}]]];
bdR4[sg4_] := bdR4[sg4] = bTrI[sg4 (bch[e4, bNi]/2 - 1) Normal[Series[1/(Cosh[et w] + 1), {et, 0, bNi}]], bNi];
bFin[sg4_, r4in_] := bFin[sg4, r4in] = Module[{g = bBinSer[bdG, bNi, bTrI], rr = bBinSer[bdR, bNi, bTrI], r4},
    r4 = If[r4in == 1, bBinSer[bdR4[sg4], bNi, bTrI], 1];
    bTrI[bTrI[g rr, bNi] r4, bNi]];
bInnerCoef[{p_, p4_, q_, r_}, ctl_] := Expand[Coefficient[Coefficient[Coefficient[Coefficient[Coefficient[
         bFin[ctl["sg4"], ctl["r4in"]], et, p - 1], e4, p4], ep, q + r], xa, q], xm, r] /. {et -> 0, e4 -> 0, ep -> 0, xa -> 0, xm -> 0}];
bInnerGen[m_, ctl_, kin_, zero_] := Module[{e = bInnerCoef[m, ctl]},
   If[e === 0, zero, Sum[Coefficient[e, w, 2 j] kin[j], {j, 0, Exponent[e, w]/2}]]];

(* ---------- PS = e^{2 pi i h} Pi_1[m4]: family vector (P_a, P_b, P_m, P_0) and explicit Beta sum ---------- *)
bPV[m_, ctl_] := bPV[m, ctl] = Module[{v},
   v = Which[OddQ[m[[2]]], {0, 0, 0, 0},
     EvenQ[m[[1]]], Together /@ bOuterGen[m, ctl, bBlkV, {0, 0, 0, 0}],
     ctl["inner"] == 0, {0, 0, 0, 0},
     True, Together /@ bInnerGen[m, ctl, bKinV, {0, 0, 0, 0}]];
   If[ctl["sheet"] == 1, Exp[2 Pi I h] v, v]];
bPSbeta[m_] := Which[OddQ[m[[2]]], 0, EvenQ[m[[1]]], bOuterGen[m, bCtl0, bBlk[#1, #2, #3, #4, #5] &, 0],
   True, bInnerGen[m, bCtl0, bKin, 0]];

(* ---------- components in (h1, h4, xa, xm) and in x ---------- *)
bSwap[{p1_, p4_, q_, r_}] := {p4, p1, q, r};
bJh[c_, m_, ctl_] := bJh[c, m, ctl] = Module[{P = bPV[m, ctl], Q},
   Q = If[ctl["refl"] == 1, (-1)^m[[3]], 1] If[ctl["rphase"] == 1, Exp[-4 Pi I h], 1] bPV[bSwap[m], ctl];
   Switch[c, "[a]", P[[1]], "[-1]", P[[3]], "0", P[[4]],
     "[b]", Together[(P[[2]] + Q[[2]])/2], "[ab]", Together[(P[[2]] - Q[[2]])/2]]];
(* row-4 values of the components [a], [-1], 0 (must agree with row 1: target-free consistency) *)
bJh4[c_, m_] := Module[{Q = (-1)^m[[3]] bPV[bSwap[m], bCtl0]}, Switch[c, "[a]", -Q[[1]], "[-1]", Q[[3]], "0", Q[[4]]]];
bXcoef[p1_, p4_, eb_, eab_] := bXcoef[p1, p4, eb, eab] =
   Coefficient[Coefficient[Expand[(bcc (xb + xab))^p1 (bcc (xb - xab))^p4], xb, eb], xab, eab];
bToZ[s_] := Collect[Expand[Together[s /. h -> 2/z]], z, RootReduce];
ansatzBc[c_String, e_List, ctl_] := Module[{d = e[[2]] + e[[3]]},
   If[Total[e] > bN, Return[$Failed]];
   bToZ[Sum[Module[{x = bXcoef[p1, d - p1, e[[2]], e[[3]]]}, If[x === 0, 0, x bJh[c, {p1, d - p1, e[[1]], e[[4]]}, ctl]]], {p1, 0, d}]]];
ansatzB[c_String, e_List] := ansatzB[c, e] = ansatzBc[c, e, bCtl0];
