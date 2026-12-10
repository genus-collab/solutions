#!/usr/bin/env wolframscript
(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];
(* e7lg-close.wls : the checks behind the closing of assm:E7remainder (the E7 remainder bound eq:E7RN).

   THE ARGUMENT BEING CHECKED.  With A(eps,p) := e^{-p Phi_crit} Int_gamma e^{p Phi} dV / Sqrt[Pi/(-p k)] the
   full-contour Laplace amplitude on the EXACT curve, and alpha_k(eps) its Laplace coefficients (from the exact local
   jets at the saddles), r_N := A - Sum_{k<N} alpha_k p^-k.  The proof of eq:E7RN rests on
     (I)  every eps-derivative of r_N is O(p^-N) uniformly in eps in [0,rho]   (envelope mechanism, Lemma B);
     (II) the Taylor coefficients of r_N at eps = 0 vanish through eps^{2N-1}   (prop:E7ab(i));
   and concludes |r_N| <= C eps^{2N} |p|^-N = C |z|^N by Taylor's formula.  Lemma B needs, off the window, the
   overlap structure Phi = V^-2 phi(eps/V, V, d) with phi analytic on a polydisc (Lemma A), which rests on two facts
   about P: no monomial of weight below 4 (below 3 on C6) and none of total (v,s)-degree below 4.
   Sharper than exponents: (II) with lem:E7apex predicts r_N / eps^{2N} -> [z^N]R p^-N EXACTLY as eps -> 0 at fixed p,
   i.e. -1/(8p) for N = 1 and 1/(128 p^2) for N = 2, and (I)+(II) predict d^2_eps r_1 -> -1/(4p), d^4_eps r_2 -> 3/(16p^2).

   STAGE A (exact, on the cached pinch expansion and the raw curve):
     (A1) no monomial of total degree < 4 in (v,s);  (A2) no monomial of weight < 4 (C12,C4) / < 3 (C6);
     (A3) the weight-4 (weight-3) part is the model of lem:E7model, exactly;
     (A4) the Rouche condition of Lemma A sampled on the polydisc torus |u| = u0, |V| = V1 for the ACTUAL entire
          function G(u,V,phi,d) = u^-8 V^-8 P(i e^{u V^2}, 2 + u^2 phi; u^2 V^2 d): max|G - G0| / min|G0| < 1.
   STAGE B (quadrature on the exact curve, sixty digits, C12, d = (3,1,1/4)):
     (B0) the two half-lines carry the same exact critical value at finite eps (lem:E7even on the exact curve);
     (B1) at fixed p, r_N / eps^{2N} extrapolates in eps^2 to [z^N]R p^-N (N = 1,2): the Taylor step;
     (B2) at fixed eps, d^{2N}_eps r_N = O(p^-N), bounded as eps -> 0, with the predicted limits: claim (I);
     (B3) controls that must fail: alpha_k frozen at eps = 0; first-order eikonal term left in;
     (B4) alpha_k from the jets agree with alpha_k fitted on the large-|p| ladder.
   Inputs: e7lg/e7lg-pinch-w7.mx, e7lg/curveE7-raw.m, e7/e7-group-data.m, e7/e7-orbits.m.
   Usage: e7lg-close.wls [STAGE] [NEPS] [NLAD]   (STAGE 0 = both, 1 = A only, 2 = B only).  PASS/FAIL; exit 1 on failure. *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
args = Rest[$ScriptCommandLine];
STAGE = If[Length[args] >= 1, ToExpression[args[[1]]], 0];
NEPS = If[Length[args] >= 2, ToExpression[args[[2]]], 4];
NLAD = If[Length[args] >= 3, ToExpression[args[[3]]], 6];
PREC = 60;
Print["=== e7lg-close.wls   stage ", STAGE, ", eps centres ", NEPS, ", ladder ", NLAD, ", precision ", PREC];

cyc = w^16 - w^8 + 1;
red[e_] := If[FreeQ[e, w], Expand[e], Expand[PolynomialRemainder[Expand[e], cyc, w]]];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
kap1 = (a + b + 2 c)^2/16; kap2 = (a + b - 2 c)^2/16; kap6 = -(a - b)^2/8;

(* ---------- the exact curve: characters along d as exact exponential sums, P as a cubic in Lambda ---------- *)
data = Get[dir <> "e7/e7-group-data.m"]; {Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
orbF = Get[dir <> "e7/e7-orbits.m"]; orbs = "orbits" /. orbF; roots = "roots" /. orbF;
Wxi = {-2, 3, -3, 0, 1, 0, 0};
Praw = Get[dir <> "e7lg/curveE7-raw.m"];
P1 = Expand[Praw /. u[0] -> 1];
Acoef = Table[CoefficientList[Coefficient[P1, \[Lambda], jx], \[Mu]], {jx, 0, 3}];
Print["[", tm[], " s] curve loaded: degrees in mu ", Length /@ Acoef - 1, ", cubic in Lambda"];
wN = N[Exp[I Pi/24], PREC];
(* the group data carry the cyclotomic symbol w = e^{i pi/24} symbolically; numericise it once, or nothing below is numeric *)
CartN = N[Cart /. w -> Exp[I Pi/24], PREC]; MinvN = N[Minv /. w -> Exp[I Pi/24], PREC];
If[! (MatrixQ[CartN, NumericQ] && MatrixQ[MinvN, NumericQ]), Print["[fatal] group data not numeric after w -> e^{i pi/24}"]; Exit[1]];
charsAt[sv_, dv_] := Module[{lin, psum, pp, P133, y576, e1, e2, e3, e4, E2},
  lin[wt_] := (CartN . wt) . (MinvN . dv);
  psum[ws_, kx_] := Sum[wN^Mod[-kx (wt . marks), 48] Exp[kx sv lin[wt]], {wt, ws}];
  pp = Table[psum[orbs[[6]], kx], {kx, 4}];
  P133 = {psum[roots, 1] + 7, psum[roots, 2] + 7}; y576 = psum[orbs[[7]], 1];
  e1 = pp[[1]]; e2 = (pp[[1]]^2 - pp[[2]])/2; e3 = (pp[[1]]^3 - 3 pp[[1]] pp[[2]] + 2 pp[[3]])/6;
  e4 = (pp[[1]]^4 - 6 pp[[1]]^2 pp[[2]] + 3 pp[[2]]^2 + 8 pp[[1]] pp[[3]] - 6 pp[[4]])/24;
  E2 = (P133[[1]]^2 - P133[[2]])/2;
  {P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}];
horner[cl_, x_] := Fold[#1 x + #2 &, 0, Reverse[cl]];
(* numeric coefficient lists of the four A_j(mu) at the point tau = s d, and of their mu-derivatives *)
curveAt[sv_, dv_] := Module[{ch, sub, AN, dAN},
  ch = charsAt[SetPrecision[sv, PREC], dv];
  sub = Table[u[i] -> ch[[i]], {i, 7}];
  AN = Table[N[Acoef[[jx]] /. sub, PREC], {jx, 4}];
  dAN = Table[Table[kx AN[[jx, kx + 1]], {kx, 1, Length[AN[[jx]]] - 1}], {jx, 4}];
  <|"A" -> AN, "dA" -> dAN, "chars" -> ch|>];
(* the cubic at one mu: its four coefficients {c0,c1,c2,c3} IN LAMBDA, and those of dP/dmu.  The raw curve is
   written in lambda = -Lambda (the paper's Lambda is minus the raw variable, eq:E7A3), so the coefficient of
   Lambda^j is (-1)^j times the raw coefficient of lambda^j. *)
cubicAt[cv_, mu_] := Table[(-1)^(jx - 1) horner[cv["A"][[jx]], mu], {jx, 4}];
dcubicAt[cv_, mu_] := Table[(-1)^(jx - 1) horner[cv["dA"][[jx]], mu], {jx, 4}];
cub[cf_, L_] := cf[[1]] + L (cf[[2]] + L (cf[[3]] + L cf[[4]]));
dcub[cf_, L_] := cf[[2]] + L (2 cf[[3]] + 3 L cf[[4]]);
(* the root nearest to a predictor: Newton at fixed precision from an O(eps^2)-accurate start *)
rootNear[cf_, L0_] := Module[{L = L0}, Do[L = L - cub[cf, L]/dcub[cf, L], {8}]; L];
otherRoots[cf_, Ls_] := Module[{q2 = cf[[4]], q1, q0, disc},
  q1 = cf[[3]] + cf[[4]] Ls; q0 = cf[[2]] + q1 Ls;
  disc = Sqrt[q1^2 - 4 q2 q0]; {(-q1 + disc)/(2 q2), (-q1 - disc)/(2 q2)}];

check["the characters at s = 0 are those of the orbifold point (curve data and character sums are consistent)",
  Max[Abs[charsAt[0, {0, 0, 0, 0, 3, 1, 1/4}] - Wxi]] < 10^-40];
Module[{ch = charsAt[SetPrecision[1/100, PREC], N[{0, 0, 0, 0, 3, 1, 1/4}, PREC]], t1},
  check["the characters at s = 1/100 are NUMERIC (the cyclotomic symbol has been eliminated) and within O(s) of "
    <> "their orbifold-point values", VectorQ[ch, NumericQ] && Min[Precision /@ ch] >= PREC - 10 && Max[Abs[ch - Wxi]] < 1];
  t1 = AbsoluteTime[]; curveAt[SetPrecision[1/100, PREC], N[{0, 0, 0, 0, 3, 1, 1/4}, PREC]];
  Print["[", tm[], " s] one curveAt takes ", Round[AbsoluteTime[] - t1, 0.01], " s"]];

(* ================================================================================================ STAGE A *)
If[STAGE =!= 2,
 Print[""]; Print["===== STAGE A: the two divisibility facts, the model, and the polydisc Rouche condition ====="];
 Get[dir <> "e7lg/e7lg-pinch-w7.mx"];
 Print["[", tm[], " s] pinch cache: ", Length[pinchSupp], " (n,q) entries, n <= ", Max[pinchSupp[[All, 1]]],
   ", q <= ", Max[pinchSupp[[All, 2]]]];
 Module[{low, four},
  low = Select[pinchSupp, #[[1]] + #[[2]] <= 3 &];
  four = Select[pinchSupp, #[[1]] + #[[2]] == 4 &];
  Print["    entries with n + q <= 3: ", low, ";  with n + q = 4: ", four];
  check["(A1) P has no monomial of total degree below 4 in (v,s): no cached (n,q) with n + q <= 3 carries a nonzero "
    <> "coefficient (in Lambda, over the cyclotomic field, for symbolic a,b,c)",
   And @@ (zeroQ[pinchCoef[#]] & /@ low)];
  check["(A1) is not vacuous: the total degree 4 IS attained, with nonzero coefficients",
   four =!= {} && (Or @@ (! zeroQ[pinchCoef[#]] & /@ four))]];
 mkterms[L0_] := Select[Flatten[Table[
     Module[{cc = red[pinchCoef[nq] /. Lam -> L0 + l], n = nq[[1]], q = nq[[2]], ser},
      ser = CoefficientList[Expand[cc], l];
      Table[{n/2 + q + (jx - 1), {n, q, jx - 1}, Expand[ser[[jx]] V^n L^(jx - 1)]}, {jx, Length[ser]}]],
     {nq, pinchSupp}], 1], ! zeroQ[#[[3]]] &];
 Do[Module[{L0 = comp[[1]], wmin = comp[[2]], nm = comp[[3]], model = comp[[4]], terms, below, atmin, Fmin, ws},
    terms = mkterms[L0];
    below = Select[terms, #[[1]] < wmin &];
    atmin = Select[terms, #[[1]] == wmin &];
    ws = Union[terms[[All, 1]]];
    Print["    ", nm, " (Lambda_0 = ", L0, "): lowest weights present ", ws[[;; Min[6, Length[ws]]]],
      " ...;  monomials (n,q,j) below weight ", wmin, ": ", below[[All, 2]]];
    check["(A2) " <> nm <> ": no monomial v^n s^q (Lambda-Lambda_0)^j of weight n/2+q+j below " <> ToString[wmin],
     below === {}];
    check["(A2) " <> nm <> " is not vacuous: weight " <> ToString[wmin] <> " is attained by " <> ToString[Length[atmin]]
      <> " monomials", Length[atmin] > 0];
    Fmin = Total[atmin[[All, 3]]];
    check["(A3) " <> nm <> ": the weight-" <> ToString[wmin] <> " part equals the model of lem:E7model exactly, "
      <> "in the variable L = (Lambda-Lambda_0)/s", zeroQ[Fmin - model]]],
  {comp, {{2, 4, "C12/C4", 256 (V^2 L - 144 V^4 - kap1) (V^2 L - 16 V^4 - kap2)},
          {-2, 3, "C6", 128 V^2 8 (V^2 L + 36 V^4 - kap6)}}}];
 check["(A3) CONTROL: the model identity is sensitive -- with j_1 perturbed by 1 the weight-4 difference is NONZERO",
  ! zeroQ[Total[Select[mkterms[2], #[[1]] == 4 &][[All, 3]]] - 256 (V^2 L - 144 V^4 - kap1 - 1) (V^2 L - 16 V^4 - kap2)]];
 (* (A4) the Rouche condition of Lemma A on the polydisc torus, for the actual entire G *)
 Block[{$MinPrecision = PREC, $MaxPrecision = PREC},
  Do[Module[{dv, aa, bb, ccn, j1, j2, V0, Vx, V1, rr, G0of, NA = 6, ratio, mxG, mnG0},
     {aa, bb, ccn} = ddir; dv = N[{0, 0, 0, 0, aa, bb, ccn}, PREC];
     j1 = N[kap1 /. {a -> aa, b -> bb, c -> ccn}, PREC]; j2 = N[kap2 /. {a -> aa, b -> bb, c -> ccn}, PREC];
     V0 = (j1/144)^(1/4);
     Vx = ((j1 - j2)/128)^(1/4);                   (* crossing radius: 128 V^4 = j_1 - j_2, i.e. 256 V^4 = c(a+b) *)
     V1 = Min[V0/2, ((j1 - j2)/(4 128))^(1/4)];    (* keeps 128 V^4 <= (j_1-j_2)/4 on |V| <= V_1 *)
     rr = (j1 - j2)/4;                              (* Rouche circle radius in phi about phi_1(V) = j_1 + 144 V^4 *)
     G0of[VV_, ph_] := 256 (ph - 144 VV^4 - j1) (ph - 16 VV^4 - j2);
     Print["    direction ", {aa, bb, ccn}, ":  V_0 = ", N[V0, 6], ",  crossing radius = ", N[Vx, 6], ",  V_1 = ", N[V1, 6],
       ",  circle radius r = ", N[rr, 6]];
     Do[Module[{pts},
        pts = Flatten[Table[
           Module[{uu = u0 Exp[2 Pi I (ia + 1/2)/NA], VV = V1 Exp[2 Pi I ib/NA], cf},
            cf = cubicAt[curveAt[uu^2 VV^2, dv], I Exp[uu VV^2]];
            Table[Module[{ph = j1 + 144 VV^4 + rr Exp[2 Pi I ic/NA]},
              {Abs[cub[cf, 2 + uu^2 ph]/(uu^8 VV^8) - G0of[VV, ph]], Abs[G0of[VV, ph]]}], {ic, 0, NA - 1}]],
           {ia, 0, NA - 1}, {ib, 0, NA - 1}], 2];
        mxG = Max[pts[[All, 1]]]; mnG0 = Min[pts[[All, 2]]];
        ratio = mxG/mnG0;
        Print["      u_0 = ", N[u0, 3], ":  max|G - G_0| = ", N[mxG, 6], ",  min|G_0| = ", N[mnG0, 6],
          ",  ratio = ", N[ratio, 6], "   (", NA^3, " torus points, ", tm[], " s)"];
        If[u0 == 1/128,
         check["(A4) direction " <> ToString[{aa, bb, ccn}, InputForm] <> ", u_0 = 1/128: the Rouche condition "
           <> "|G - G_0| < |G_0| holds on the sampled polydisc torus, ratio " <> ToString[N[ratio, 4]]
           <> " (Lemma A needs some u_0 > 0; the ratio scales linearly in u_0)", ratio < 1]]],
       {u0, {1/256, 1/128, 1/64, 1/32}}]],
    {ddir, {{3, 1, 1/4}, {5, 2, 1/2}}}];
  (* the u -> 0 limit of G is G_0: a direct numerical check of the entire-ness at a generic complex point *)
  Module[{dv = N[{0, 0, 0, 0, 3, 1, 1/4}, PREC], j1, j2, VV, ph, g0, gOf},
   j1 = N[kap1 /. {a -> 3, b -> 1, c -> 1/4}, PREC]; j2 = N[kap2 /. {a -> 3, b -> 1, c -> 1/4}, PREC];
   VV = SetPrecision[13/100 + 2/100 I, PREC]; ph = j1 + 7/10 (j2 - j1) + I/10;
   g0 = 256 (ph - 144 VV^4 - j1) (ph - 16 VV^4 - j2);
   gOf[uu_] := cub[cubicAt[curveAt[uu^2 VV^2, dv], I Exp[uu VV^2]], 2 + uu^2 ph]/(uu^8 VV^8);
   Print["    G(u,V,phi) at u = 1/10, 1/100, 1/1000 vs G_0: |G - G_0| = ", N[Abs[gOf[1/10] - g0], 4], ", ",
     N[Abs[gOf[1/100] - g0], 4], ", ", N[Abs[gOf[1/1000] - g0], 4], "  (|G_0| = ", N[Abs[g0], 4], ")"];
   check["(A4) G(u,V,phi,d) -> G_0(V,phi,d) as u -> 0 at a generic complex point, linearly in u (the singular factor "
     <> "u^-8 V^-8 is exactly cancelled: G is entire)",
    Abs[gOf[1/10] - g0] < Abs[g0] && Abs[gOf[1/100] - g0] < (1/5) Abs[gOf[1/10] - g0] &&
     Abs[gOf[1/1000] - g0] < (1/5) Abs[gOf[1/100] - g0]]]];
 Print["[", tm[], " s] STAGE A done"]];

(* ================================================================================================ STAGE B *)
If[STAGE =!= 1,
 Print[""]; Print["===== STAGE B: quadrature on the EXACT curve, C12, d = (3, 1, 1/4) ====="];
 Block[{$MinPrecision = PREC, $MaxPrecision = PREC},
 Module[{aa = 3, bb = 1, ccn = 1/4, dv, kp = 144, j1, V0, delta, epsC, hrel = 1/50, epsOf, epsAll, stC, ladder, dat,
    prep, seg, Bhalf, Aof, rN, fitb, slope, stencil2, stencil4, D2, D4, nfit, cmodel, intercept},
  dv = N[{0, 0, 0, 0, aa, bb, ccn}, PREC];
  j1 = N[kap1 /. {a -> aa, b -> bb, c -> ccn}, PREC];
  V0 = (j1/kp)^(1/4);
  delta = -(3 aa - bb)/16;                          (* Phi_1 = delta i Phi_0' : the imaginary translation *)
  cmodel = 2 Sqrt[kp j1];                            (* the model critical value 2 Sqrt[k j] = w.d *)
  epsC = Table[SetPrecision[10^(-1 - (ie - 1)/(NEPS - 1)), PREC], {ie, NEPS}];       (* 10^-1 ... 10^-2 *)
  epsOf[ie_, kk_] := epsC[[ie]] (1 + kk hrel);
  stC = {1, NEPS};                                                                    (* stencil centres *)
  epsAll = DeleteDuplicates[Join[Table[epsOf[ie, 0], {ie, NEPS}], Flatten[Table[epsOf[ie, kk], {ie, stC}, {kk, {-2, -1, 1, 2}}]]]];
  ladder = Table[SetPrecision[-10^(2 + jl/2), PREC], {jl, 0, NLAD - 1}];
  Print["    eps centres ", N[epsC, 4], ";  stencil h = eps/50 at centres ", stC, ";  ladder p = -10^2 .. -10^",
    N[2 + (NLAD - 1)/2, 3], ";  ", Length[epsAll], " values of eps"];
  (* everything about one value of eps *)
  prep[ev_] := Module[{sv = ev^2, cv, pred, phi, dphi, saddle, Vc, cc, d2, d3, d4, al0, al1, hd = 10^-10, hs = 10^-12,
      sep, resid},
    cv = curveAt[sv, dv];
    pred[Vv_] := 2 + sv (kp Vv^2 + j1/Vv^2) + sv ev delta I (2 kp Vv - 2 j1/Vv^3);
    phi[Vv_] := Module[{cf = cubicAt[cv, I Exp[ev Vv]]}, (2/sv) Log[rootNear[cf, pred[Vv]]/2]];
    dphi[Vv_] := Module[{mu = I Exp[ev Vv], cf, dcf, L, Lp}, cf = cubicAt[cv, mu]; dcf = dcubicAt[cv, mu];
      L = rootNear[cf, pred[Vv]]; Lp = -cub[dcf, L] ev mu/dcub[cf, L]; (2/sv) Lp/L];
    saddle[Vs_] := Module[{Vv = Vs, f, df}, Do[f = dphi[Vv]; df = (dphi[Vv + hs] - dphi[Vv - hs])/(2 hs);
       Vv = SetPrecision[Vv - f/df, PREC], {14}]; Vv];
    (* the separation audit: at nine points of each half, the two other roots relative to the selected one *)
    sep = Min[Table[Module[{Vv = sg V0 (1/2 + 3/2 kx/8), cf, L, oth},
        cf = cubicAt[cv, I Exp[ev Vv]]; L = rootNear[cf, pred[Vv]]; oth = otherRoots[cf, L];
        Min[Abs[oth - L]]/Max[Abs[L - pred[Vv]], 10^-30]], {sg, {1, -1}}, {kx, 0, 8}]];
    resid = Max[Table[Module[{Vv = sg V0 (1/2 + 3/2 kx/8), cf, L}, cf = cubicAt[cv, I Exp[ev Vv]];
        L = rootNear[cf, pred[Vv]]; Abs[cub[cf, L]]/Max[Abs /@ cf]], {sg, {1, -1}}, {kx, 0, 8}]];
    (* jets of Phi at the saddle from Phi' by FOURTH-order central stencils (truncation h^4 = 10^-32, roundoff
       10^-60/h^3 = 10^-36): the second-order ones lose 10^-18, comparable to r_2 at the top of the ladder *)
    Table[Vc = saddle[sg V0]; cc = phi[Vc];
      Module[{fm3, fm2, fm1, f0, f1, f2, f3, h = 10^-8},
       {fm3, fm2, fm1, f0, f1, f2, f3} = Table[dphi[Vc + kk h], {kk, -3, 3}];
       d2 = (-f2 + 8 f1 - 8 fm1 + fm2)/(12 h);
       d3 = (-f2 + 16 f1 - 30 f0 + 16 fm1 - fm2)/(12 h^2);
       d4 = (fm3/8 - fm2 + 13 fm1/8 - 13 f1/8 + f2 - f3/8)/h^3];
      al0 = Sqrt[8 kp/d2]; al1 = al0 (d4/(8 d2^2) - 5 d3^2/(24 d2^3));
      <|"eps" -> ev, "sg" -> sg, "Vc" -> Vc, "c" -> cc, "d2" -> d2, "d3" -> d3, "d4" -> d4, "al0" -> al0, "al1" -> al1,
        "phi" -> phi, "sep" -> sep, "resid" -> resid|>, {sg, {1, -1}}]];
  seg[phiF_, pv_, z1_, z2_, cc_, cluster_] := Module[{ig, pts},
    ig[t_?NumericQ] := Exp[pv (phiF[z1 + t (z2 - z1)] - cc)] (z2 - z1);
    pts = If[cluster === "hi", {0, 1/2, 3/4, 7/8, 15/16, 31/32, 1}, {0, 1/32, 1/16, 1/8, 1/4, 1/2, 1}];
    NIntegrate[ig[t], Evaluate[Join[{t}, pts]], WorkingPrecision -> PREC, PrecisionGoal -> PREC - 20,
      MaxRecursion -> 25]];
  (* half-line amplitude, normalised by the half model integral, ONE common critical value cc *)
  Bhalf[h_, pv_, cc_] := If[h["sg"] == 1,
     (seg[h["phi"], pv, V0/2, h["Vc"], cc, "hi"] + seg[h["phi"], pv, h["Vc"], 2 V0, cc, "lo"]),
     (seg[h["phi"], pv, -2 V0, h["Vc"], cc, "hi"] + seg[h["phi"], pv, h["Vc"], -V0/2, cc, "lo"])]/((1/2) Sqrt[Pi/(-pv kp)]);
  Print["[", tm[], " s] preparing ", Length[epsAll], " values of eps (sheet, saddles, jets) ..."];
  dat = Association[];
  Do[Module[{hp = prep[ev], h1, h2},
     h1 = hp[[1]]; h2 = hp[[2]];
     dat[ev] = <|"h" -> hp, "al0" -> (h1["al0"] + h2["al0"])/2, "al1" -> (h1["al1"] + h2["al1"])/2, "c" -> h1["c"],
        "cdiff" -> Abs[h1["c"] - h2["c"]], "sep" -> h1["sep"], "resid" -> h1["resid"]|>;
     Print["      [", tm[], " s] prepared eps = ", N[ev, 6]]], {ev, epsAll}];
  Print["[", tm[], " s] prepared.  At the eps centres:"];
  Do[Module[{ec = epsOf[ie, 0], d0, h1, h2},
     d0 = dat[ec]; h1 = d0["h"][[1]]; h2 = d0["h"][[2]];
     Print["    eps = ", N[ec, 4], ":  V_c^+ = ", N[h1["Vc"], 8], ",  V_c^- = ", N[h2["Vc"], 8],
       ",  c^+ - c_model = ", N[h1["c"] - cmodel, 6], ",  |c^+ - c^-| = ", N[d0["cdiff"], 3],
       ",  Phi''(V_c^+) = ", N[h1["d2"], 8], ",  alpha_0 = ", N[d0["al0"], 10], ",  alpha_1 = ", N[d0["al1"], 10],
       ",  root separation ratio >= ", N[d0["sep"], 4], ",  max residual ", N[d0["resid"], 3]]], {ie, NEPS}];
  check["(B0) sheet selection is unambiguous: at every audited node the other two roots are more than 3 times farther "
    <> "from the selected root than the O(eps^2)-accurate predictor is (worst ratio "
    <> ToString[N[Min[Table[dat[ev]["sep"], {ev, epsAll}]], 4]] <> ", at eps = 0.1)", Min[Table[dat[ev]["sep"], {ev, epsAll}]] > 3];
  check["(B0) the selected root satisfies the exact curve equation at every audited node: residual below 10^-36 of the "
    <> "largest coefficient (worst " <> ToString[N[Max[Table[dat[ev]["resid"], {ev, epsAll}]], 3]] <> ")",
   Max[Table[dat[ev]["resid"], {ev, epsAll}]] < 10^-36];
  check["(B0) lem:E7even ON THE EXACT CURVE: at every eps the two half-lines carry the same critical value to 10^-40 "
    <> "(not merely through eps^7)",
   Max[Table[dat[ev]["cdiff"]/Abs[dat[ev]["c"]], {ev, epsAll}]] < 10^-40];
  check["(B0) the saddles sit off the real axis by O(eps), on the SAME side (the contour is lifted, as the arc H is)",
   And @@ Table[Module[{h1 = dat[ev]["h"][[1]], h2 = dat[ev]["h"][[2]]},
      Im[h1["Vc"]] Im[h2["Vc"]] > 0 && Abs[Im[h1["Vc"]]] < 3 ev && Abs[Im[h1["Vc"]]] > ev/100], {ev, epsAll}]];
  (* CONTROL for (B0): an odd perturbation of the phase separates the two critical values *)
  Module[{ev = epsOf[1, 0], h2, phiP, dphiP, Vv, f, df, hs = 10^-12, cP},
   h2 = dat[ev]["h"][[2]];
   phiP[Vx_] := h2["phi"][Vx] + ev^3/1000 Vx;
   dphiP[Vx_] := (phiP[Vx + hs] - phiP[Vx - hs])/(2 hs);
   Vv = h2["Vc"]; Do[f = dphiP[Vv]; df = (dphiP[Vv + hs] - dphiP[Vv - hs])/(2 hs); Vv = SetPrecision[Vv - f/df, PREC], {12}];
   cP = phiP[Vv];
   Print["    (B0) CONTROL: with eps^3 V/1000 added on the negative half, |c^+ - c^-| becomes ", N[Abs[dat[ev]["c"] - cP], 4]];
   check["(B0) CONTROL: the equality test is sensitive -- an odd perturbation of relative size 10^-3 eps^3 IS detected",
    Abs[dat[ev]["c"] - cP] > 10^-9]];
  (* the amplitudes *)
  Print["[", tm[], " s] quadrature: ", Length[epsAll] Length[ladder], " (eps, p) pairs, four segments each ..."];
  Aof[ev_, pv_] := Aof[ev, pv] = Module[{d0 = dat[ev]},
     (Bhalf[d0["h"][[1]], pv, d0["c"]] + Bhalf[d0["h"][[2]], pv, d0["c"]])/2];
  Do[Do[Aof[ev, pv], {pv, ladder}]; Print["      [", tm[], " s] eps = ", N[ev, 6], " done: A(eps, p) = ", N[Table[Aof[ev, pv], {pv, ladder}], 12]],
   {ev, epsAll}];
  Print["[", tm[], " s] quadrature done"];
  rN[ev_, pv_, nn_] := Aof[ev, pv] - Sum[{dat[ev]["al0"], dat[ev]["al1"]}[[kk + 1]] pv^-kk, {kk, 0, nn - 1}];
  slope[xs_, ys_] := Module[{n = Length[xs], sx, sy, sxx, sxy},
    sx = Total[xs]; sy = Total[ys]; sxx = xs . xs; sxy = xs . ys; Re[(n sxy - sx sy)/(n sxx - sx^2)]];
  intercept[ys_] := First[LeastSquares[Table[{1, ec^2, ec^4}, {ec, epsC}], ys]];
  (* (B4) the jets against a fit on the large-|p| end of the ladder *)
  nfit = Range[Max[1, NLAD - 3], NLAD];
  fitb[vals_] := LinearSolve[Table[(1/ladder[[i]])^kk, {i, nfit}, {kk, 0, Length[nfit] - 1}], Table[vals[[i]], {i, nfit}]];
  Do[Module[{ec = epsOf[ie, 0], bet},
     bet = fitb[Table[Aof[ec, pv], {pv, ladder}]];
     Print["    (B4) eps = ", N[ec, 4], ":  fitted alpha_0, alpha_1 = ", N[bet[[1]], 12], ", ", N[bet[[2]], 12],
       "   jets: ", N[dat[ec]["al0"], 12], ", ", N[dat[ec]["al1"], 12]];
     check["(B4) eps = " <> ToString[N[ec, 4]] <> ": the Laplace coefficients from the exact local jets agree with those "
       <> "fitted on the ladder (alpha_0 to 10^-12, alpha_1 to 10^-6 relative)",
      Abs[bet[[1]] - dat[ec]["al0"]] < 10^-12 && Abs[bet[[2]] - dat[ec]["al1"]] < 10^-6 Abs[dat[ec]["al1"]]]], {ie, NEPS}];
  (* (B1) the Taylor step at fixed p: r_N / eps^{2N} extrapolated to eps = 0 against [z^N]R p^-N *)
  Do[Module[{pred = {-1/8, 1/128}[[nn]], ints, sls},
     ints = Table[pv^nn intercept[Table[rN[epsOf[ie, 0], pv, nn]/epsOf[ie, 0]^(2 nn), {ie, NEPS}]], {pv, ladder}];
     sls = Table[slope[Log[epsC], Table[Log[Abs[rN[epsOf[ie, 0], pv, nn]]], {ie, NEPS}]], {pv, ladder}];
     Print["    (B1) N = ", nn, ":  p^N x (intercept of r_N/eps^2N in eps^2), over the ladder: ", N[ints, 8],
       "   (predicted ", pred, ")"];
     Print["         crude log-log eps-exponents of |r_N| over the decade: ", N[sls, 4]];
     check["(B1) N = " <> ToString[nn] <> ": at every p of the ladder, r_N/eps^" <> ToString[2 nn] <> " extrapolates in eps^2 "
       <> "to [z^" <> ToString[nn] <> "]R p^-" <> ToString[nn] <> " = " <> ToString[pred] <> " p^-" <> ToString[nn]
       <> " within 1% -- no lower power of eps survives, and the marginal coefficient is the apex value",
      Max[Abs[ints - pred]] < Abs[pred]/100];
     check["(B1) N = " <> ToString[nn] <> ": the crude eps-exponents lie within 0.2 of " <> ToString[2 nn],
      Max[Abs[sls - 2 nn]] < 0.2];
     check["(B1) CONTROL N = " <> ToString[nn] <> ": the exponents are far from " <> ToString[2 nn - 2] <> " and "
       <> ToString[2 nn + 2] <> ", so the law is discriminated", Min[Abs[sls - (2 nn - 2)]] > 1 && Min[Abs[sls - (2 nn + 2)]] > 1]],
   {nn, 1, 2}];
  (* (B2) the eps-derivatives at fixed p: 5-point stencils at the two stencil centres *)
  stencil2[f_, ie_] := Module[{h = epsOf[ie, 0] hrel},
    (-f[epsOf[ie, -2]] + 16 f[epsOf[ie, -1]] - 30 f[epsOf[ie, 0]] + 16 f[epsOf[ie, 1]] - f[epsOf[ie, 2]])/(12 h^2)];
  stencil4[f_, ie_] := Module[{h = epsOf[ie, 0] hrel},
    (f[epsOf[ie, -2]] - 4 f[epsOf[ie, -1]] + 6 f[epsOf[ie, 0]] - 4 f[epsOf[ie, 1]] + f[epsOf[ie, 2]])/h^4];
  D2[ie_, pv_] := stencil2[rN[#, pv, 1] &, ie];
  D4[ie_, pv_] := stencil4[rN[#, pv, 2] &, ie];
  Do[Module[{ec = epsOf[ie, 0], v2, v4, sl2, sl4, top = Range[Max[1, NLAD - 3], NLAD]},
     v2 = Table[D2[ie, pv], {pv, ladder}]; v4 = Table[D4[ie, pv], {pv, ladder}];
     sl2 = slope[Log[Abs[ladder[[top]]]], Log[Abs[v2[[top]]]]]; sl4 = slope[Log[Abs[ladder[[top]]]], Log[Abs[v4[[top]]]]];
     Print["    (B2) eps = ", N[ec, 4], ":  p d^2 r_1 over the ladder = ", N[ladder v2, 7], ";  p-exponent (top 4) = ", N[sl2, 5]];
     Print["                     p^2 d^4 r_2 over the ladder = ", N[ladder^2 v4, 7], ";  p-exponent (top 4) = ", N[sl4, 5]];
     check["(B2) eps = " <> ToString[N[ec, 4]] <> ": d^2_eps r_1 = O(p^-1) on the top of the ladder (exponent " <> ToString[N[sl2, 4]] <> ")",
      Abs[sl2 + 1] < 0.05];
     check["(B2) eps = " <> ToString[N[ec, 4]] <> ": d^4_eps r_2 = O(p^-2) on the top of the ladder (exponent " <> ToString[N[sl4, 4]] <> ")",
      Abs[sl4 + 2] < 0.05]], {ie, stC}];
  Module[{pv = ladder[[-1]], a2, b2, a4, b4},
   a2 = pv D2[1, pv]; b2 = pv D2[NEPS, pv]; a4 = pv^2 D4[1, pv]; b4 = pv^2 D4[NEPS, pv];
   Print["    (B2) at p = ", N[pv, 4], ":  p d^2 r_1 = ", N[a2, 8], " (eps = ", N[epsC[[1]], 3], "), ", N[b2, 8], " (eps = ",
     N[epsC[[-1]], 3], ");  predicted limit -1/4"];
   Print["                        p^2 d^4 r_2 = ", N[a4, 8], ", ", N[b4, 8], ";  predicted limit 3/16 = 0.1875"];
   check["(B2) the eps-derivatives of r_N are BOUNDED as eps -> 0 at fixed p: p d^2 r_1 and p^2 d^4 r_2 change by less "
     <> "than a factor 2 between the largest and the smallest eps", Abs[a2/b2] < 2 && Abs[a2/b2] > 1/2 && Abs[a4/b4] < 2 && Abs[a4/b4] > 1/2];
   check["(B2) at the smallest eps, p d^2_eps r_1 is within 3% of -1/4, twice the marginal coefficient [z]R = -1/8 of lem:E7apex",
    Abs[b2 + 1/4] < 3/400];
   check["(B2) at the smallest eps, p^2 d^4_eps r_2 is within 3% of 3/16 = 24 [z^2]R of lem:E7apex",
    Abs[b4 - 3/16] < 3/16 3/100]];
  (* (B3) the controls *)
  Module[{ie = 1, vals, sl, valsE, slE, top = Range[Max[1, NLAD - 3], NLAD]},
   vals = Table[stencil4[(Aof[#, pv] - 1) &, ie], {pv, ladder}];
   sl = slope[Log[Abs[ladder[[top]]]], Log[Abs[vals[[top]]]]];
   Print["    (B3) CONTROL alpha frozen at eps = 0 (r~_2 = A - 1): p^2 d^4 r~_2 over the ladder = ", N[ladder^2 vals, 6],
     ";  p-exponent = ", N[sl, 5]];
   check["(B3) CONTROL: with alpha_k frozen at their eps = 0 values the fourth derivative is O(1), not O(p^-2): the "
     <> "eps-dependence of the Laplace coefficients is essential", Abs[sl] < 0.3 && Abs[sl + 2] > 1];
   valsE = Table[stencil2[(Aof[#, pv] (1 + pv (dat[#]["c"] - cmodel)) - dat[#]["al0"]) &, ie], {pv, ladder}];
   slE = slope[Log[Abs[ladder[[top]]]], Log[Abs[valsE[[top]]]]];
   Print["    (B3) CONTROL first-order eikonal term left in (A (1 + p(c(eps) - c(0))) - alpha_0): p-exponent of d^2 = ", N[slE, 5]];
   check["(B3) CONTROL: with the first-order eikonal term p(c(eps)-c(0)) left in, the second derivative carries a term of "
     <> "order p^(+1): the exponent is about +1 instead of -1", Abs[slE - 1] < 0.3 && Abs[slE + 1] > 1]];
  Print["[", tm[], " s] STAGE B done"]]]];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
