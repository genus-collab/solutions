(* cub-corner.wl -- agent c1-cub (E8 stage C1): the corner machinery of Steps 3 and 4 (exact rational arithmetic only); the E8 port of
   P/work/route2e7/lr7c1/c1-a12/a12-corner.wl.
   Load after cub-lib.wl, with t0 and s0 set (s0 a certified rational upper bound of e^{-t0/2}); sets gS0 = s0.
   corner[cor, opts] runs Steps 3 and 4 for cor in {"E2&E1", "p1", "p8"} and registers its checks (unless "reg" -> False).
   Options: "fac" (safety factor of the radius iteration, default 2 as in E6), "extra" (keep orders up to 2 g_b + extra exactly in the Taylor
   models, default 0), "phase" (certified modulus of the order-2 g_b coefficient along the path), and for controls: "c" (a wrong c_b),
   "lamW" (a wrong value of lambda-star), "branchW" (p1 with b_- in place of b_+), "rad" (given radii).

   The arguments of the proof (all bounds on (0, s0], s = e^{-t/2}; |Q_k| = s^(2 d_k), d = (2,1,1,2,1,1,1,3): |Q1| = s^4, |Q2| = s^2, |Q8| = s^6):
   (i)   |sigma_i - 1| <= sdev_i(s) (the histogram of the orbit, cub-lib.wl), so on the polydisc |u_j - 1| <= udev_j := sdev_j(s0) + K_j s0^n_j
         (rounded UP); udev_j < 1/10 is checked, so u_j != 0.
   (ii)  the wall:  E2&E1: |al| = |Q1| |a2|/|a1|^2 <= Ka s^4 <= a0 := Ka s0^4, Ka = (1 + udev_2)/(1 - udev_1)^2, a0 < 1/3 checked;
                    |h(al) - 1| <= |al|/2 + (9/16)|al|^2/(1 - 3|al|) (cub-a A2), so |h| >= hLo := 1 - a0/2 - (9/16) a0^2/(1 - 3 a0) > 0 (checked);
                    |1/w3| = 4 |Q2| |a1|/(|a2|^2 |h|) <= Kw s^2, Kw = 4 (1 + udev_1)/((1 - udev_2)^2 hLo).
                    p1: |b_+(al)| = |-4/27 + 2 al/3 - al^2 h/4| >= bpLo := 4/27 - (2/3) a0 - a0^2 hHi/4 > 0 (checked), hHi = 1 + a0/2 + (9/16) a0^2/(1 - 3a0);
                    |1/w3| = |Q1^2 Q2|/(|a1|^3 |b_+|) <= Kw s^10, Kw = 1/((1 - udev_1)^3 bpLo).
                    p8: |1/w3| = 4 |Q8|/|g|^2 <= Kw s^6, Kw = 4/(1 - udev_7)^2.
         All these constants are increasing functions of the s-dependent bounds, so evaluating them at s0 bounds them on (0, s0].
   (iii) self-map: |F_j(v)| = |R_{i_j}(u, 1/w3)| <= M_j(s) := majorant of R_{i_j} with |u_k| <= 1 + udev_k, |1/w3| <= Kw s^nw, |Q_k| = s^(2 d_k);
         M_j is a polynomial in s with non-negative coefficients and all exponents >= n_j, so M_j(s) <= (M_j(s0)/s0^n_j) s^n_j; the check is
         M_j(s0)/s0^n_j <= K_j.  F_b is continuous on the polydisc (polynomial in u and 1/w3; 1/w3 continuous: a1, a2, g != 0, |al| < 1/3
         where h is analytic, h != 0, b_+ != 0).  The polydisc is a product of closed discs (compact, convex): Brouwer gives a fixed point.
   (iv)  value: the identity den (rho - 1) = num (cub-a A3) is evaluated with graded Taylor models in the symbols Q_k (|Q_k| = s^(2 d_k)),
         vv_j (|v_j| <= K_j s^n_j), R3s (|R_3| <= KR3 s^nR3, the majorant of R_3 as in (iii)); sigma_i from the orbit (gtmSigma); 1/a1 = 1/(1 + x1)
         by gtmInv1; al = Q1 a2 (1/a1)^2; h(al) = sum_{k=2}^{Kh} hCoef[k] al^(k-2) + tail, |tail| <= hCoef[Kh+1] |al|^(Kh-1)/(1 - 3|al|) (cub-a A2).
         The exact low part must vanish below order 2 g_b; |num| <= epN(s); |den| >= den0; |rho - 1| <= epsBar(s) = epN(s)/den0 with
         epsBar(s0) < 1/2; and |Log rho| <= |rho - 1|/(1 - |rho - 1|) <= epsBar(s)/(1 - epsBar(s0)) =: E_b. *)

gS0 = s0;
nB = 7;                                                                (* number of base unknowns *)
(* |sigma_{i_j} - 1| as ep-polys: the histogram of the orbit (exact), capped at s^60 and rounded UP (still majorants on (0, s0]) *)
sdev = Table[epRoundUp[epCap[sigHist[baseIdx[[j]], 0], 60, s0], 15], {j, nB}];
rnd[x_] := Ceiling[x 10^8]/10^8;                                       (* round a positive rational UP *)
udevOf[rad_] := Table[rndUp[epAt[sdev[[j]], s0] + rad[[j, 1]] s0^rad[[j, 2]], 15], {j, nB}];   (* |u_j - 1| <= udev_j on (0, s0] (rounded UP) *)
baseBnd[udev_] := Table[{baseSyms[[j]], 1 + udev[[j]], 0}, {j, nB}];
Rmaj[i_, udev_, {Kw_, nw_}] := majRules[RWcr[[i]], Join[baseBnd[udev], {{Ww, Kw, nw}}, Qbnd]];
hLoOf[a0_] := 1 - a0/2 - (9/16) a0^2/(1 - 3 a0);                       (* |h(al)| >= hLoOf[a0] for |al| <= a0 < 1/3 *)
hHiOf[a0_] := 1 + a0/2 + (9/16) a0^2/(1 - 3 a0);                       (* |h(al)| <= hHiOf[a0] *)
jG = 7;                                                                (* the index of g = s_8 among the base unknowns *)
(* the wall bound |1/w3| <= Kw s^nw on (0, s0], from |u_j - 1| <= udev_j *)
wallBound[cor_, ud_] := Switch[cor,
   "E2&E1", Module[{Ka = (1 + ud[[2]])/(1 - ud[[1]])^2, a0, hl},
     a0 = Ka s0^4; If[! (3 a0 < 1), Return[$Failed, Module]]; hl = hLoOf[a0]; If[! (hl > 0), Return[$Failed, Module]];
     <|"Kw" -> rndUp[4 (1 + ud[[1]])/((1 - ud[[2]])^2 hl), 15], "nw" -> 2, "a0" -> a0, "hLo" -> hl|>],
   "p1", Module[{Ka = (1 + ud[[2]])/(1 - ud[[1]])^2, a0, bpl},
     a0 = Ka s0^4; If[! (3 a0 < 1), Return[$Failed, Module]]; bpl = 4/27 - (2/3) a0 - a0^2 hHiOf[a0]/4; If[! (bpl > 0), Return[$Failed, Module]];
     <|"Kw" -> rndUp[1/((1 - ud[[1]])^3 bpl), 15], "nw" -> 10, "a0" -> a0, "bpLo" -> bpl|>],
   "p8", <|"Kw" -> rndUp[4/(1 - ud[[jG]])^2, 15], "nw" -> 6|>];
(* the self-map: radii rad = {{K_j, n_j}} (computed by nIt rounds of rad := fac x bound, or given); then VERIFIED with the final radii *)
selfMap[cor_, radIn_ : None, nIt_ : 4, fac_ : 2] := Module[{rad = ConstantArray[{1/100, 0}, nB], udev, wb, M, oks, margins},
   If[radIn =!= None, rad = radIn,
    Do[udev = udevOf[rad]; wb = wallBound[cor, udev];
     If[wb === $Failed, Print["  wall bound failed at iteration ", it]; Return[$Failed, Module]];
     M = Table[Rmaj[baseIdx[[j]], udev, {wb["Kw"], wb["nw"]}], {j, nB}];
     rad = Table[{rnd[fac epBound[M[[j]], epMin[M[[j]]], s0]], epMin[M[[j]]]}, {j, nB}], {it, nIt}]];
   udev = udevOf[rad]; wb = wallBound[cor, udev];
   If[wb === $Failed, Return[<|"ok" -> False, "rad" -> rad, "why" -> "wall bound"|>, Module]];
   M = Table[Rmaj[baseIdx[[j]], udev, {wb["Kw"], wb["nw"]}], {j, nB}];
   oks = Join[Table[epMin[M[[j]]] >= rad[[j, 2]] && epBound[M[[j]], rad[[j, 2]], s0] <= rad[[j, 1]], {j, nB}], Thread[udev < 1/10]];
   margins = Table[If[epMin[M[[j]]] >= rad[[j, 2]], N[1 - epBound[M[[j]], rad[[j, 2]], s0]/rad[[j, 1]], 6], -1], {j, nB}];
   <|"ok" -> AllTrue[oks, TrueQ], "rad" -> rad, "udev" -> udev, "wall" -> wb, "M" -> M, "margins" -> margins|>];
finalE[epN_, den0_, target_] := Module[{epsBar = epScale[epN, 1/den0], e0, Epoly},
   e0 = rndUp[epAt[epsBar, s0], 15];                                 (* rounded UP: a larger e0 only enlarges E_b *)
   If[! (e0 < 1/2), Return[<|"ok" -> False, "epsBar0" -> e0|>, Module]];
   Epoly = epScale[epsBar, 1/(1 - e0)];                               (* |Log(1 + z)| <= |z|/(1 - |z|) <= epsBar(s)/(1 - epsBar(s0)) *)
   <|"ok" -> True, "epsBar" -> epsBar, "epsBar0" -> e0, "Epoly" -> Epoly, "K" -> epBound[Epoly, target, s0]|>];
homPart[p_, gs_, n_] := Module[{e = Expand[p], vars = gs[[All, 1]], cr},
   If[e === 0, Return[0]]; cr = Select[CoefficientRules[e, vars], #[[1]] . gs[[All, 3]] == n &];
   If[cr === {}, 0, FromCoefficientRules[cr, vars]]];

corner[cor_, opts___Rule] := Module[{o = Association[opts], row = cornerRow[cor], target, c, lamS, reg, ck, sm, rad, udev, wb, R3b, nR3, KR3, gs, nmax,
    g, gM, A, S3, x1, nInv, ia1, al, alMaj, aG0, hG, Kh, N0, low, lowT, epN, den0, cmax, res, remLead, okCancel, kk, denG, pb = None, tC = AbsoluteTime[]},
   target = 2 row["g"]; nmax = target + Lookup[o, "extra", 0]; gCap = nmax + 24;     (* remainder majorants capped at s^(nmax+24) (cub-lib.wl) *)
   c = Lookup[o, "c", row["c"]]; lamS = row["lambdaStar"];
   reg = Lookup[o, "reg", True]; ck = If[reg, chk, (TrueQ[#2] &)];
   sm = selfMap[cor, Lookup[o, "rad", None], 4, Lookup[o, "fac", 2]];
   If[sm === $Failed || ! sm["ok"], If[reg, chk["B " <> cor <> ": self-map", False]]; Return[<|"ok" -> False, "selfMap" -> sm|>, Module]];
   {rad, udev, wb} = {sm["rad"], sm["udev"], sm["wall"]};
   Print["  ", cor, " (label ", row["label"], "): polydisc |v_j| <= K_j s^n_j for (a1, a2, b4, b3, b2, b1, g): ", rad];
   Print["    |u_j - 1| <= ", sci /@ udev, ";  |1/w3| <= ", sci[wb["Kw"]], " s^", wb["nw"], If[KeyExistsQ[wb, "a0"], ";  |al| <= " <> sci[wb["a0"]], ""],
    If[KeyExistsQ[wb, "hLo"], ", |h| >= " <> sci[wb["hLo"]], ""], If[KeyExistsQ[wb, "bpLo"], ", |b_+| >= " <> sci[wb["bpLo"]], ""], ";  self-map margins 1 - M_j(s0)/(K_j s0^n_j): ", sm["margins"]];
   ck["B " <> cor <> ": the wall map F_b sends the polydisc P_b(s) into itself for every s in (0, s0], and |u_j - 1| < 1/10 there" <>
     Switch[cor, "E2&E1", " (with |al| < 1/3, |h(al)| >= hLo > 0)", "p1", " (with |al| < 1/3, |b_+(al)| >= bpLo > 0)", _, ""] <> ": F_b continuous, Brouwer applies", sm["ok"]];
   (* R_3 at the wall point *)
   R3b = Rmaj[3, udev, {wb["Kw"], wb["nw"]}]; nR3 = epMin[R3b]; KR3 = rndUp[epBound[R3b, nR3, s0], 15];
   Print["    |R_3| <= ", sci[KR3], " s^", nR3, ";  Taylor models exact to s-order ", nmax];
   gs = Join[Qbnd, Table[{vv[j], rad[[j, 1]], rad[[j, 2]]}, {j, nB}], {{R3s, KR3, nR3}}];
   g[e_] := gtm[e, gs, nmax]; gM[a_, b_] := gtmMul[a, b, gs, nmax];
   A = Table[gtmAdd[gtmSigma[baseIdx[[j]], nmax], g[vv[j]]], {j, nB}];   (* u_j = sigma_{i_j} + v_j *)
   S3 = gtmSigma[3, nmax];
   If[MemberQ[{"E2&E1", "p1"}, cor],
    (* 1/a1 = 1/(1 + x1), x1 = sigma_1 - 1 + v_1; al = Q1 a2/a1^2; h(al) = sum_{k=2}^{Kh} hCoef[k] al^(k-2) + tail *)
    x1 = gtmAdd[A[[1]], {-1, <||>}];
    nInv = Floor[nmax/epMin[gtmBound[x1, gs]]];
    ia1 = gtmInv1[x1, gs, nmax, Max[nInv, 1], s0];
    al = gtmMulL[{g[Qv[1]], A[[2]], ia1, ia1}, gs, nmax];
    alMaj = epTidy[gtmBound[al, gs]]; aG0 = rndUp[epAt[alMaj, s0], 15];
    ck["B " <> cor <> ": the Taylor-model bound of al = Q1 a2/a1^2 satisfies |al| <= " <> sci[aG0] <> " < 1/3 on (0, s0] (h analytic; the tail bound applies), of s-order >= 4",
     aG0 < 1/3 && epMin[alMaj] >= 4];
    Kh = Floor[nmax/epMin[alMaj]] + 2;                                 (* keep al^0 .. al^(Kh-2); the tail is O(s^((Kh - 1) ord al)), beyond nmax *)
    hG = gtmAdd[g[1], Sequence @@ Table[gtmScal[gtmPow[al, k - 2, gs, nmax], hCoef[k]], {k, 3, Kh}],
      {0, epTidy[epScale[epPow[alMaj, Kh - 1], hTailConst[Kh]/(1 - 3 aG0)]]}]];
   N0 = Switch[cor,
     "E2&E1", gtmAdd[gtmMulL[{gtmPow[A[[1]], 2, gs, nmax], gtmPow[A[[2]], 2, gs, nmax], hG}, gs, nmax],
       gtmNeg[gM[gtmPow[A[[1]], 3, gs, nmax], gtmAdd[gM[g[4 Qv[2]], S3], g[-4 Qv[2] R3s + 1 + c]]]]],
     "p1", If[TrueQ[Lookup[o, "branchW", False]],
       (* control: b_- in place of b_+ (cub-a A3): (27/4) a1 Q1^2 Q2 w3 = (27/16) Q1^2 a2^2 h instead of -a1^4 + (9/2) Q1 a2 a1^2 - (27/16) Q1^2 a2^2 h *)
       gtmAdd[gtmMulL[{g[(27/4) Qv[1]^2 Qv[2]], A[[1]], S3}, gs, nmax], gtmNeg[gtmMulL[{g[(27/16) Qv[1]^2], gtmPow[A[[2]], 2, gs, nmax], hG}, gs, nmax]],
        gtmNeg[gM[g[(27/4) Qv[1]^2 Qv[2] R3s], A[[1]]]], gtmNeg[gM[A[[1]], g[1 + c]]]],
       gtmAdd[gtmMulL[{g[(27/4) Qv[1]^2 Qv[2]], A[[1]], S3}, gs, nmax], gtmPow[A[[1]], 4, gs, nmax],
        gtmNeg[gtmMulL[{g[(9/2) Qv[1]], A[[2]], gtmPow[A[[1]], 2, gs, nmax]}, gs, nmax]],
        gtmMulL[{g[(27/16) Qv[1]^2], gtmPow[A[[2]], 2, gs, nmax], hG}, gs, nmax],
        gtmNeg[gM[g[(27/4) Qv[1]^2 Qv[2] R3s], A[[1]]]], gtmNeg[gM[A[[1]], g[1 + c]]]]],
     "p8", gtmAdd[gtmPow[A[[jG]], 2, gs, nmax], gtmNeg[gM[g[4 Qv[8]], S3]], g[4 Qv[8] R3s], gtmNeg[g[1 + c]]]];
   denG = Switch[cor, "E2&E1", gM[gtmPow[A[[1]], 3, gs, nmax], g[1 + c]], "p1", gM[A[[1]], g[1 + c]], "p8", g[1 + c]];
   If[KeyExistsQ[o, "lamW"], kk = lamS/o["lamW"]; N0 = gtmAdd[gtmScal[N0, kk], gtmScal[denG, kk - 1]]];
   low = N0[[1]]; epN = gtmBound[N0, gs];
   lowT = homPart[low, gs, target];
   Print["    num: exact part of s-order ", target, " = ", InputForm[lowT], ";  terms of the exact part: ", Length[CoefficientRules[Expand[low], gs[[All, 1]]] /. {} -> {}],
    ";  remainder from order ", epMin[N0[[2]]]];
   If[TrueQ[Lookup[o, "verbose", False]], Print["    [diag] epN (first terms, order -> K): ", N[Take[KeySort[epN], UpTo[6]], 4]]];
   okCancel = epMin[epN] >= target;
   ck["B " <> cor <> ": all terms of num of s-order < " <> ToString[target] <> " cancel exactly (this certifies c_b = " <> ToString[InputForm[c]] <> ")", okCancel];
   If[! okCancel, Print["    num: exact part below order ", target, ": ", InputForm[Sum[homPart[low, gs, n], {n, 0, target - 1}]]];
    Return[<|"ok" -> False, "cancel" -> False, "low" -> low, "selfMap" -> sm|>, Module]];
   remLead = Expand[row["remainderLead"] /. r^2 -> Qv[3]];
   ck["B " <> cor <> ": the exact order-" <> ToString[target] <> " part of num equals the leading remainder of LR8/a1 (e8-corners.m, r^2 = Q3): " <> ToString[InputForm[remLead]],
    FreeQ[remLead, r] && Expand[lowT - remLead] === 0];
   (* option "phase": along the path the order-target part is z s^target with |z| <= zU (certified, cub-lib.wl phaseAbsBound); it replaces the
      triangle-inequality majorant of that part.  The rest of the exact part and the remainder keep their majorants. *)
   If[TrueQ[Lookup[o, "phase", False]],
    pb = phaseAbsBound[lowT];
    Print["    along the path: num = z s^", target, " + O(s^", target + 2, "), |z| <= zU = ", sci[pb["zU"]], " (numerically |z| = ", sci[pb["zNum"]], "; with independent |Q_k|: ", sci[pb["triangle"]], ")"];
    ck["B " <> cor <> ": along the path the order-" <> ToString[target] <> " part of num is z s^" <> ToString[target] <> " with |z| <= zU = " <> sci[pb["zU"]] <>
      " (certified: zU^2 >= U >= |z|^2, U from rational enclosures of pi and cos(pi d/60))", pb["zU"] > 0 && pb["zU"]^2 >= pb["U"] && pb["order"] == target];
    epN = epAdd[<|target -> pb["zU"]|>, majPoly[Expand[low - lowT], gs], N0[[2]]]];
   cmax = epAt[majPoly[c, Qbnd], s0];
   den0 = Switch[cor, "E2&E1", (1 - udev[[1]])^3 (1 - cmax), "p1", (1 - udev[[1]]) (1 - cmax), "p8", 1 - cmax];
   ck["B " <> cor <> ": |den| >= den0 = " <> sci[den0] <> " > 0 on (0, s0] (|a1 - 1| <= udev_1 < 1/10, |c| <= " <> sci[cmax] <> " < 1)", den0 > 0 && cmax < 1];
   res = finalE[epN, den0, target];
   If[! res["ok"], ck["B " <> cor <> ": epsBar(s0) < 1/2", False]; Return[<|"ok" -> False, "res" -> res|>, Module]];
   Print["    |rho - 1| <= epsBar(s) <= ", sci[epBound[res["epsBar"], target, s0]], " s^", target, ";  epsBar(s0) = ", sci[res["epsBar0"]],
    ";  E_b(t) <= ", sci[res["K"]], " e^{-", target/2, " t} (t >= ", t0, ");  E_b(t0) <= ", sci[epAt[res["Epoly"], s0]], "   [", Round[AbsoluteTime[] - tC, 0.1], " s]"];
   ck["B " <> cor <> ": epsBar(s0) < 1/2 (so Log rho is the principal log and |Log rho| <= E_b)", res["epsBar0"] < 1/2];
   ck["B " <> cor <> ": E_b is an ep-poly with non-negative rational coefficients and all exponents >= 2 g_b = " <> ToString[target], epCheck[res["Epoly"]] && epMin[res["Epoly"]] >= target];
   ck["B " <> cor <> ": E_b(t0) < 10^-3", epAt[res["Epoly"], s0] < 10^-3];
   Join[res, <|"ok" -> True, "corner" -> cor, "label" -> row["label"], "target" -> target, "nmax" -> nmax, "rad" -> rad, "udev" -> udev, "wall" -> wb, "R3" -> {KR3, nR3},
     "low" -> low, "lowT" -> lowT, "den0" -> den0, "cmax" -> cmax, "selfMapMargins" -> sm["margins"], "epN" -> epN, "phase" -> pb, "seconds" -> Round[AbsoluteTime[] - tC, 0.1]|>]];
