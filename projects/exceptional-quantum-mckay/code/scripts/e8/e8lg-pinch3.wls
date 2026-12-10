(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-pinch3.wls : the pole structure of the pinch deviations at a tacnode, EXACTLY, in the slope parameter t of the conic.
   On the conic (M - A V^2)(M - B V^2) = kappa V^2 (M = LL - gamma/2, A = Lambda0 k1^2/2, B = Lambda0 k2^2/2) put t = M/V^2:
   V^2 = w(t) = kappa/((t - A)(t - B)), M = t w(t); every function on the conic is f(t) + V g(t) with f, g rational in t.
   The uniformising variable y = e^theta has y^2 = (t - B)/(t - A): the branch points y = +-i are t = (A + B)/2, the node
   y = +-1 is t = infinity, and an even Laurent polynomial in y is a rational function of t with poles only at t = A, B.
   The deviations LL1 (odd), LL2 (even) and the residual D2 = LL2 - (c1^2/2) LL0''(V) after the translation LL1 = c1 LL0'(V)
   are computed exactly (coefficients in Q(zeta_120) through the symbol w, reduced modulo Phi_120), and the Laurent
   coefficients of D2 at t = (A + B)/2 and at t = infinity are reduced: zero coefficients mean no pole.  Then the same
   for the order-3 odd residual D3 = LL3 - c1 c2 LL0'' - (c1^3/6) LL0''' - c1 D2' - c3 LL0' (c2, c3 the translation constants
   at orders 2, 3, determined by removing the pole of highest order at the branch points, if that is what they do).
   Reads the same data as e8lg-pinch.wls; one tacnode (j = 10 by default) and the census direction. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
istr[e_] := ToString[e, InputForm];
args = Rest[$ScriptCommandLine];
JT = If[Length[args] >= 1, ToExpression[args[[1]]], 10];
dvec = If[Length[args] >= 2, ToExpression[args[[2]]], {1, 3, -2, 5, 2, -7, 4, 3}];
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"]; pr = Get[dataDir <> "/e8-prep.m"]; tacd = Get[dataDir <> "/e8lg-tac.m"];
{LW, wch, cyc, irrNames} = {"LW", "wch", "cyclotomic", "irrNames"} /. gd;
{Pe0, d} = {"Pe", "d"} /. cd0; {D1, H2, C3} = {"D1", "H2", "C3"} /. pr; tacnodes = "tacnodes" /. tacd;
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
atW[poly_, j_] := redW[Expand[poly /. mu -> w^j] /. w^m_ :> w^Mod[m, 120]];
num[e_] := N[e /. w -> Exp[2 Pi I/120], 20];
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
D1get[i_] := If[i == 3, -D[PLam0, Lam], Select[D1, #[[1]] == i &][[1, 2]]];
H2get[i_, j_] := Module[{s = Sort[{i, j}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 2, D[PLam0, {Lam, 2}], n3 == 1, -D[D1get[o[[1]]], Lam], True, Select[H2, #[[1]] == s[[1]] && #[[2]] == s[[2]] &][[1, 3]]]];
C3get[i_, j_, k_] := Module[{s = Sort[{i, j, k}], n3, o}, n3 = Count[s, 3]; o = DeleteCases[s, 3];
   Which[n3 == 3, -D[PLam0, {Lam, 3}], n3 == 2, D[D1get[o[[1]]], {Lam, 2}], n3 == 1, -D[H2get[o[[1]], o[[2]]], Lam], True, Select[C3, #[[1 ;; 3]] == s &][[1, 4]]]];
rv = LW . dvec;
P1 = Expand[Sum[rv[[i]] D1get[i], {i, 8}]];
P2 = Expand[(1/2) Sum[rv[[i]] rv[[j]] H2get[i, j], {i, 8}, {j, 8}]];
P3 = Expand[(1/6) Sum[rv[[i]] rv[[j]] rv[[k]] C3get[i, j, k], {i, 8}, {j, 8}, {k, 8}]];
TAB = Table[Module[{Qb = D[{PLam0, P1, P2, P3}[[c + 1]], {Lam, b}]}, NestList[Expand[mu D[#, mu]] &, Qb, 7]], {c, 0, 3}, {b, 0, 3}];
tc[c_, a_, b_, j_, L0_] := atW[TAB[[c + 1, b + 1, a + 1]] /. Lam -> L0, j]/(a! b!);
Print["[", tm[], " s] tables ready"];
t0 = Select[tacnodes, #[[1]] == JT &][[1]]; {j, L0, k1, k2} = {t0[[1]], t0[[2]], t0[[3, 1]], t0[[3, 2]]};
Print["tacnode j=", j, " L0=", istr[L0], " k=", istr[{k1, k2}], "  direction ", dvec];
F = Sum[Sum[eps^(a + 2 b + 2 c - 4) V^a LL^b tc[c, a, b, j, L0], {a, 0, 7 - 2 b - 2 c}], {c, 0, 3}, {b, 0, 3 - c}];
F = Collect[Expand[F], {eps, V, LL}, redW];
{F2, F5, F3, F7} = Table[Coefficient[F, eps, m], {m, 0, 3}];
A = L0 k1^2/2; B = L0 k2^2/2;
R0 = Coefficient[F2, LL, 2]; gam = redW[-Coefficient[Coefficient[F2, LL, 1], V, 0]/R0]; del = redW[-Coefficient[Coefficient[F2, LL, 0], V, 2]/R0];
kap = redW[gam (A + B)/2 + del];
Print["  gamma = ", num[gam], "  delta = ", num[del], "  kappa = ", num[kap], "  (all in Q(zeta_120); R0 = ", num[R0], ")"];
(* exact arithmetic in Q(w)(t): reduce the w-coefficients of polynomials in t after every operation *)
redT[expr_] := Collect[Expand[expr], t, redW];
(* the conic in the slope parameter *)
wt = kap/((t - A) (t - B)); Mt = t wt; L0t = gam/2 + Mt;
(* substitute V^2 -> w(t), LL -> L0(t) into a polynomial Q(V, LL): returns {even part f(t), odd part g(t)} with Q = f + V g *)
evenOdd[Q_] := Module[{Qs = Expand[Q /. LL -> L0t], ev, od},
   ev = Sum[Coefficient[Qs, V, 2 a] wt^a, {a, 0, 4}]; od = Sum[Coefficient[Qs, V, 2 a + 1] wt^a, {a, 0, 3}];
   {Together[ev], Together[od]}];
check0 = evenOdd[F2];
Print["  F2 vanishes on the conic (even and odd parts): ", And @@ (redT[Numerator[Together[#]]] === 0 & /@ check0)];
dF2 = Together[R0 wt (2 t - A - B)];                                       (* d_LL F2 on the conic = R0 (2 LL0 - (A+B) w - gamma) *)
Print["  d_LL F2 on the conic equals R0 w (2t - A - B): ", redT[Numerator[Together[(evenOdd[D[F2, LL]][[1]]) - dF2]]] === 0];
{F5e, F5o} = evenOdd[F5]; {F3e, F3o} = evenOdd[F3]; {F7e, F7o} = evenOdd[F7];
{dF5e, dF5o} = evenOdd[D[F5, LL]]; {dF3e, dF3o} = evenOdd[D[F3, LL]]; d2F2 = 2 R0;
{d2F5e, d2F5o} = evenOdd[D[F5, {LL, 2}]];
Print["  parity: F5 and F7 are odd in V on the conic (even parts vanish): ", (redT[Numerator[F5e]] === 0) && (redT[Numerator[F7e]] === 0), ";  F3 is even: ", redT[Numerator[F3o]] === 0];
(* LL1 = V g1(t): -F5/dF2 *)
g1 = Together[-F5o/dF2];
(* LL0'(V) = V r(t) with r = 2 (dL0/dt)/(dw/dt) *)
r1 = Together[2 D[L0t, t]/D[wt, t]];
c1 = Together[g1/r1];
c1num = redT[Numerator[c1]]; c1den = redT[Denominator[c1]];
Print["  c1 = LL1/LL0' as a rational function of t: numerator degree ", Exponent[c1num, t], ", denominator degree ", Exponent[c1den, t], " (a constant iff both are 0 after reduction: proportional)"];
c1const = Module[{q = Together[c1num/c1den]}, If[FreeQ[redT[Numerator[q]], t] && FreeQ[redT[Denominator[q]], t], redW[redT[Numerator[q]]/redT[Denominator[q]] ], "not constant"]];
Print["  c1 = ", If[StringQ[c1const], c1const, num[c1const]]];
(* LL2 (even): -(F3 + dF5 LL1 + (1/2) d2F2 LL1^2)/dF2 with LL1 = V g1: dF5 LL1 -> V dF5o * V g1 = w dF5o g1 (dF5e V g1 is odd and must vanish: check), LL1^2 = w g1^2 *)
LL2 = Together[-(F3e + wt dF5o g1 + (1/2) d2F2 wt g1^2)/dF2];
Print["  the odd part at order eps^2 vanishes on the conic: ", redT[Numerator[Together[F3o + dF5e g1]]] === 0];
(* LL0'' = d(V r)/dV = r + 2 w r'/w' *)
r2 = Together[r1 + 2 wt D[r1, t]/D[wt, t]];
D2 = Together[LL2 - (c1const^2/2) r2];
D2num = redT[Numerator[D2]]; D2den = redT[Denominator[D2]];
Print["  D2 = LL2 - (c1^2/2) LL0'': denominator (reduced) = ", istr[Factor[D2den /. w -> 0] /. 0 -> "?"], " ... factored over Q ignoring w: ", istr[FactorList[D2den]]];
(* the Laurent coefficients at the branch points t = (A + B)/2 and at t = infinity, exactly *)
tb = (A + B)/2;
lauB = Table[redW[SeriesCoefficient[D2, {t, tb, -k}]], {k, 1, 6}];
Print["  Laurent coefficients of D2 at t = (A+B)/2 (the branch points), orders -1..-6, reduced: ", Table[If[lauB[[k]] === 0, 0, num[lauB[[k]]]], {k, 6}]];
lauI = Table[redW[SeriesCoefficient[D2, {t, Infinity, -k}]], {k, 1, 6}];     (* coefficient of t^k *)
Print["  coefficients of t^1..t^6 of D2 at t = infinity (the node), reduced: ", Table[If[lauI[[k]] === 0, 0, num[lauI[[k]]]], {k, 6}]];
lauA = Table[redW[SeriesCoefficient[D2, {t, A, -k}]], {k, 1, 6}]; lauBB = Table[redW[SeriesCoefficient[D2, {t, B, -k}]], {k, 1, 6}];
Print["  pole orders at t = A and t = B (allowed): ", {Max[Position[lauA, x_ /; x =!= 0][[All, 1]], 0], Max[Position[lauBB, x_ /; x =!= 0][[All, 1]], 0]}];
Print["  is D2 - c2 LL0' free of the branch-point pole for some constant c2?  (LL0' is odd, D2 even: no; the even residual must be regular by itself)"];
(* the same at order 3 (odd): LL3 = -(F7 + dF3 LL1 + dF5 LL2 + (1/2) d2F5 LL1^2 + d2F2 LL1 LL2)/dF2, odd part V g3 *)
g3 = Together[-(F7o + dF3e g1 + dF5o LL2 + (1/2) d2F5o wt g1^2 + d2F2 g1 LL2)/dF2];
Print["  the even part at order eps^3 vanishes on the conic: ", redT[Numerator[Together[F7e + wt dF3o g1 + dF5e LL2 + (1/2) d2F5e wt g1^2]]] === 0];
(* THE ADAPTED UNIFORMISATION.  The exact sheet has its two branch points at V_b(eps) = +-i c0 + O(eps); with
   V = m(eps) + c(eps)(Y - 1/Y)/2, m = -c1 eps + m3 eps^3 + ..., c = c0 (1 + c2 eps^2 + ...), the deviations in Y should be
   Laurent polynomials.  Expanding Phi(V(Y; eps); eps) in eps:  Phi~_1 = 0,  Phi~_2 = D2 + c2 V Phi0',
   Phi~_3 = Phi3 - c1 Phi2' + (c1^3/3) Phi0''' + m3 Phi0'  (the c2-terms cancel at order 3).  c2 and m3 are fixed by
   removing the branch-point pole; the residuals must then have poles only at t = A, B. *)
lauOf[f_, pt_] := Table[Module[{cc = redW[SeriesCoefficient[f, {t, pt, -k}]]}, If[cc === 0, 0, cc]], {k, 6}];
VPhi0p = Together[wt r1];                                                  (* V Phi0' = V . V r1 = w r1, even *)
resD2 = lauOf[D2, tb]; resVP = lauOf[VPhi0p, tb];
Print["  Laurent coefficients at t = (A+B)/2 of V Phi0' (even): ", num /@ resVP];
c2c = If[resVP[[1]] =!= 0, redW[-resD2[[1]]/resVP[[1]]], "undefined"];
Print["  dilation constant c2 = -res(D2)/res(V Phi0') = ", If[NumberQ[num[c2c]], num[c2c], c2c]];
Phi2t = Together[D2 + c2c VPhi0p];
Print["  Phi~_2 = D2 + c2 V Phi0': Laurent coefficients at t = (A+B)/2: ", num /@ lauOf[Phi2t, tb], ";  at t = infinity (t^1..t^6): ", num /@ lauOf[Phi2t, Infinity]];
Print["  Phi~_2 denominator (reduced), factored: ", istr[FactorList[redT[Denominator[Together[Phi2t]]]]]];
(* order 3 (odd): Phi3 = V g3; Phi2 = LL2 = D2 + (c1^2/2) Phi0'' so Phi2' = D2' + (c1^2/2) Phi0''', with D2' = V (2 D2_t/w'),
   Phi0''' = V r3; hence Phi~_3 - m3 Phi0' = Phi3 - c1 D2' - (c1^3/6) Phi0''' *)
D2p = Together[2 D[D2, t]/D[wt, t]]; r3 = Together[2 D[r2, t]/D[wt, t]];
q3 = Together[g3 - c1const D2p - (c1const^3/6) r3];                        (* the odd residual before the translation m3 *)
resq3 = lauOf[q3, tb]; resr1 = lauOf[r1, tb];
Print["  odd residual Phi3 - c1 Phi2' + (c1^3/3) Phi0''' (divided by V): Laurent coefficients at t = (A+B)/2: ", num /@ resq3];
Print["  Phi0'/V = r1: Laurent coefficients at t = (A+B)/2: ", num /@ resr1];
m3c = If[resr1[[1]] =!= 0, redW[-resq3[[1]]/resr1[[1]]], "undefined"];
Print["  translation constant m3 = -res(q3)/res(r1) = ", If[NumberQ[num[m3c]], num[m3c], m3c]];
Phi3t = Together[q3 + m3c r1];
Print["  Phi~_3/V: Laurent coefficients at t = (A+B)/2: ", num /@ lauOf[Phi3t, tb], ";  at t = infinity: ", num /@ lauOf[Phi3t, Infinity]];
Print["  Phi~_3/V denominator (reduced), factored: ", istr[FactorList[redT[Denominator[Together[Phi3t]]]]]];
(* ---- the moment test: does the 1/p expansion of <D2>/<1> - D2(Vc) terminate?  (needs kappa > 0: the real V-axis is Branch I) ---- *)
If[num[kap] > 0,
 Module[{PREC = 40, An = num[A], Bn = num[B], kn = num[kap], MI, Vc, Mc, tOf, D2n, weight, mom1, momD, Q, ps, Qs, fit, hp},
  MI[Vv_] := ((An + Bn) Vv^2 + Vv Sqrt[(An - Bn)^2 Vv^2 + 4 kn])/2;         (* Branch I of the conic in the shifted variable M *)
  Vc = Sqrt[kn/((k1 k2) (k1 + k2)^2)] Abs[k1 - k2] / Sqrt[Abs[An Bn]] ;      (* placeholder, replaced by the numerical root below *)
  Vc = Vv /. FindRoot[D[MI[Vv], Vv] == 0, {Vv, 0.3, 0.05, 5}, WorkingPrecision -> PREC, AccuracyGoal -> PREC - 5];
  Mc = MI[Vc];
  tOf[Vv_] := MI[Vv]/Vv^2;
  D2n = N[D2 /. w -> Exp[2 Pi I/120], PREC];
  Print["  moment test (kappa > 0, Branch I real): saddle Vc = ", N[Vc, 12], ", M(Vc) = ", N[Mc, 12], " = kappa/(k1+k2)^2 ? ", N[kn/(k1 + k2)^2, 12]];
  ps = {25, 50, 100, 200, 400};
  Qs = Table[Module[{m1, mD},
     m1 = NIntegrate[Exp[p (MI[Vv] - Mc)], {Vv, -Infinity, Infinity}, WorkingPrecision -> PREC, PrecisionGoal -> PREC - 10, MaxRecursion -> 30];
     mD = NIntegrate[(D2n /. t -> tOf[Vv]) Exp[p (MI[Vv] - Mc)], {Vv, -Infinity, Infinity}, WorkingPrecision -> PREC, PrecisionGoal -> PREC - 10, MaxRecursion -> 30];
     mD/m1 - (D2n /. t -> tOf[Vc])], {p, ps}];
  Print["  Q(p) = <D2>/<1> - D2(Vc) at p = ", ps, ": ", N[Qs, 15]];
  Print["  p Q(p): ", N[ps Qs, 15], "   (-> c1 if Q ~ c1/p + c2/p^2 + ...)"];
  Print["  p^2 Q(p) - p (p Q(p))|extrapolated: differences p^2 Q(p) between successive p (constant if terminating at 1/p^2): ", N[Table[ps[[i]]^2 Qs[[i]], {i, Length[ps]}], 15]];
  fit = LeastSquares[Table[{1/p, 1/p^2, 1/p^3, 1/p^4}, {p, ps}], Qs];
  Print["  least-squares fit Q(p) = c1/p + c2/p^2 + c3/p^3 + c4/p^4: ", N[fit, 10], "  (c3, c4 = 0 iff the expansion terminates at 1/p^2)"];
  (* calibration: the same for the even Laurent polynomial LL0^2, whose moments are elementary: its expansion must terminate *)
  Qs2 = Table[Module[{m1, mD, f},
     f[Vv_] := (gam/2 + MI[Vv])^2;
     m1 = NIntegrate[Exp[p (MI[Vv] - Mc)], {Vv, -Infinity, Infinity}, WorkingPrecision -> PREC, PrecisionGoal -> PREC - 10, MaxRecursion -> 30];
     mD = NIntegrate[f[Vv] Exp[p (MI[Vv] - Mc)], {Vv, -Infinity, Infinity}, WorkingPrecision -> PREC, PrecisionGoal -> PREC - 10, MaxRecursion -> 30];
     mD/m1 - f[Vc]], {p, ps}];
  fit2 = LeastSquares[Table[{1/p, 1/p^2, 1/p^3, 1/p^4}, {p, ps}], N[Qs2 /. w -> Exp[2 Pi I/120], PREC]];
  Print["  calibration with LL0^2 (a Laurent polynomial in y, elementary moments): fit ", N[fit2, 10], "  (c3, c4 should vanish)"]],
 Print["  moment test skipped: kappa < 0 for this direction (the real axis is not Branch I); rerun with a direction with kappa > 0, e.g. {1,3,2,5,2,3,-4,-3}"]];
Print["done in ", tm[], " s"];
