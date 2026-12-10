(* lr-a4.wls -- E8 Stage 0, agent lr: THE NEW A4 CORNER MODEL (the top corner p7 of the quintic arm {4,5,6,7}), derived from the E7 A3
   derivation (lr7/a2 REPORT section 3 and the uniform remark of section 4), as a PREDICTION for the large-radius stage:
   S1 the arm quintic from the grade-0 W(A4)-orbits (exact, from the E8 weights); the local model v^5 - v^4 + lambda = 0, lambda = v^4 (1 - v);
      the sign; lambda* = 256/3125 at the double root v = 4/5; the discriminant; which roots collide; Puiseux orders (1/4, 1/5);
   S2 the predicted corner integrals: K_A4 = (q^4 - q^-4) G4, K_A4^in = (q^4 + q^2 + 1 + q^-2 + q^-4) G4, P_0[v1] = -(q^4 + q^2 + 1 + q^-2) G4,
      G4 = Gamma(4h) Gamma(-5h)/Gamma(-h): Beta forms by the a2 derivation (deformation onto the banks of the cut), reduced to Laurent x G4 exactly;
   S3 quadrature of the DEFINITIONS (root tracking along the lambda-rays, 30 digits) against the closed forms at several h, with controls;
   S4 e8lg-k2.m: the p7 column of A^{-1}_pred carries exactly G4/z, the other columns G_m for the weights (-2m, 2m+2), none degenerate.
   PASS/FAIL per check, controls that must fail, SUMMARY, exit 1 on failure. *)
Get[StringReplace[DirectoryName[First[$ScriptCommandLine]], "\\" -> "/"] <> "lr-lib.wl"];
Print["lr-a4.wls  ", DateString[]];
g = grp["E8"]; cart = g["Cart"]; fw = g["fw"];
al[k_] := UnitVector[8, k];
reflC[c_, k_] := c - (cart . c)[[k]] al[k];
orbArm[v_, A_] := FixedPoint[Union[#, Flatten[Table[reflC[#, k] & /@ #, {k, A}], 1]] &, {v}];

(* ---------- S1: the arm quintic and the model ---------- *)
section["S1  the arm quintic of {4,5,6,7} from the grade-0 W(A4)-orbits; the A4 model"];
A = {4, 5, 6, 7};
(* arm variables f1..f5 as monomials: f_i = e^{<eps_i, X'>}/e^{<omega_7, X>}, eps = the arm string through omega_7;
   in Levi variables (a1's conventions): f1 = w7, f2 = Q7 w6/w7, f3 = Q7 Q6 w5/w6, f4 = Q7 Q6 Q5 w4/w5, f5 = Q7 Q6 Q5 Q4 w3/w4 *)
eps = Module[{cur = fw[[7]], out}, out = {cur}; Do[cur = cur - al[k]; AppendTo[out, cur], {k, {7, 6, 5, 4}}]; out];
chk["the arm string eps_1..eps_5 = omega_7 - (0, a7, a7+a6, a7+a6+a5, a7+a6+a5+a4) is the W(A4)-orbit of omega_7", Sort[eps] == orbArm[fw[[7]], A]];
(* a weight's monomial Q^{omega_i - c} w^{Cart.c}: as a function of X and X': e^{<c, X'>} e^{<omega_i - c, X>}; in terms of f_i and Q: *)
(* exact identity check: for each weight c of the grade-0 orbit of omega_j (j = 7,6,5,4), e^{<c, X'>} e^{<omega_j - c, X>} = (product of some f_i) x Q-normalisation *)
xs = Array[x, 8]; xps = Array[xp, 8];   (* symbolic x = <alpha_k, X>, x' = <alpha_k, X'> *)
fOf[i_] := Exp[eps[[i]] . xps - fw[[7]] . xs];
wtTerm[j_, c_] := Exp[c . xps - fw[[j]] . xs];    (* Q^{omega_j - c} w^{Cart.c} = e^{<c, X'>}/e^{<omega_j, X>} *)
Qs = Exp[-xs];
grade0Orbit[j_] := orbArm[fw[[j]], A];
chk["grade-0 orbit of omega_7 (5 weights): the sum is e_1(f) = f1 + .. + f5 exactly", Simplify[Total[wtTerm[7, #] & /@ grade0Orbit[7]] - Total[fOf /@ Range[5]]] === 0];
chk["grade-0 orbit of omega_6 (10 weights): the sum is e_2(f)/Q7 exactly", Simplify[Total[wtTerm[6, #] & /@ grade0Orbit[6]] - SymmetricPolynomial[2, fOf /@ Range[5]]/Qs[[7]]] === 0];
chk["grade-0 orbit of omega_5 (10 weights): the sum is e_3(f)/(Q7^2 Q6) exactly", Simplify[Total[wtTerm[5, #] & /@ grade0Orbit[5]] - SymmetricPolynomial[3, fOf /@ Range[5]]/(Qs[[7]]^2 Qs[[6]])] === 0];
chk["grade-0 orbit of omega_4 (5 weights): the sum is e_4(f)/(Q7^3 Q6^2 Q5) exactly", Simplify[Total[wtTerm[4, #] & /@ grade0Orbit[4]] - SymmetricPolynomial[4, fOf /@ Range[5]]/(Qs[[7]]^3 Qs[[6]]^2 Qs[[5]])] === 0];
chk["f1 f2 f3 f4 f5 = Q7^4 Q6^3 Q5^2 Q4 w3 exactly (w3 = e^{<omega_3, X' - X>})", Simplify[Times @@ (fOf /@ Range[5]) - Qs[[7]]^4 Qs[[6]]^3 Qs[[5]]^2 Qs[[4]] Exp[fw[[3]] . (xps - xs)]] === 0];
chk["e^{<a7,X'>} = f1/f2, e^{<a6,X'>} = f2/f3, e^{<a5,X'>} = f3/f4, e^{<a4,X'>} = f4/f5", And @@ Table[Simplify[Exp[xps[[A[[5 - k]]]]] - fOf[k]/fOf[k + 1]] === 0, {k, 4}]];
ctrl["S1: with the normalisation 1/Q6 instead of 1/Q7 the e_2 identity fails", Simplify[Total[wtTerm[6, #] & /@ grade0Orbit[6]] - SymmetricPolynomial[2, fOf /@ Range[5]]/Qs[[6]]] =!= 0];
Print["  hence f1..f5 are the roots of the ARM QUINTIC  mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q7^4 Q6^3 Q5^2 Q4 w3,"];
Print["  b1 = e_1(f), b2 = e_2(f)/Q7, b3 = e_3(f)/(Q7^2 Q6), b4 = e_4(f)/(Q7^3 Q6^2 Q5) (the grade-0 Levi coordinates of S_7, S_6, S_5, S_4; base-system values in stage A)."];
Print["  In v = mu/b1:  v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf5,  al2 = Q7 b2/b1^2, al3 = Q7^2 Q6 b3/b1^3, al4 = Q7^3 Q6^2 Q5 b4/b1^4, bf5 = Q7^4 Q6^3 Q5^2 Q4 w3/b1^5."];
Print["  With lambda := Lambda/kappa_p7 = Q4 Q5^2 Q6^3 Q7^4 lambda_C and lambda_C = sigma_3 - w3 - R_3 = -w3 (1 + O(delta^{>0})) at the p7 level (as E7's a2 S1):"];
Print["  bf5 = -(w3/(-lambda_C)) lambda/b1^5 -> -lambda, so the MODEL (al's -> 0, b1 -> 1, w3/(-lambda_C) -> 1) is  v^5 - v^4 + lambda = 0,  lambda = v^4 (1 - v)."];
(* the model *)
lam4[v_] := v^4 (1 - v);
chk["the model's constant term has the sign of the arm polynomial of A_n, (-1)^{n+1} prod(roots) with n = 4: lambda = (-1)^4 v^4 (1 - v) = +v^4 (1 - v) (A3: -v^3 (1 - v), A2: +v^2 (1 - v), A1: -v (1 - v))",
  Expand[v^5 - v^4 + lam4[v]] === 0 && Expand[v^4 - v^3 - (-v^3 (1 - v))] === 0 && Expand[v^3 - v^2 + v^2 (1 - v)] === 0 && Expand[v^2 - v - (-v (1 - v))] === 0];
crit = Solve[D[lam4[v], v] == 0, v];
chk["critical points of the model: v = 0 (triple, the bottom, lambda = 0) and v = 4/5 with lambda* = 256/3125", Sort[v /. crit] == {0, 0, 0, 4/5} && lam4[4/5] == 256/3125];
chk["uniform formula lambda*(A_n) = (-1)^n n^n/(n+1)^{n+1}: -1/4, 4/27, -27/256, 256/3125 for n = 1..4", Table[(-1)^n n^n/(n + 1)^(n + 1), {n, 4}] == {-1/4, 4/27, -27/256, 256/3125}];
chk["v^5 - v^4 + 256/3125 = (v - 4/5)^2 (v^3 + 3/5 v^2 + 8/25 v + 16/125) exactly", Expand[v^5 - v^4 + 256/3125 - (v - 4/5)^2 (v^3 + 3/5 v^2 + 8/25 v + 16/125)] === 0];
disc = Discriminant[v^5 - v^4 + lambda, v];
Print["  discriminant of the model in v: ", Factor[disc]];
chk["the discriminant in v is c lambda^3 (3125 lambda - 256): the only critical values are 0 and 256/3125", Expand[disc - (disc /. lambda -> 1)/(3125 - 256) lambda^3 (3125 lambda - 256)] === 0];
otherRoots = v /. NSolve[v^3 + 3/5 v^2 + 8/25 v + 16/125 == 0, v, WorkingPrecision -> 40];
Print["  the three other roots at lambda*: ", N[otherRoots, 10], ";  moduli ", N[Abs[otherRoots], 10]];
chk["at lambda* the double root 4/5 is the pair of LARGEST modulus (the other three roots have modulus < 4/5): on the canonical sheet f1 = f2 collide, X' on the wall of alpha_7 = beta_p7", Max[Abs[otherRoots]] < 4/5];
(* Puiseux orders *)
chk["Puiseux orders: bottom (|lambda| -> 0): v1 = 1 - lambda - 4 lambda^2 + O(lambda^3) (order 1) and four small roots v = w + w^2/4 + .. with w^4 = lambda (order 1/4); top (|lambda| -> oo): v^5 ~ -lambda (order 1/5)",
  Module[{v1s = 1 - lambda - 4 lambda^2, inv},
   inv = Normal[InverseSeries[Series[u (1 - u)^(1/4), {u, 0, 6}], w]];
   Normal[Series[lam4[v1s] - lambda, {lambda, 0, 2}]] === 0 && Normal[Series[inv, {w, 0, 2}]] === w + w^2/4 && Limit[lam4[v]/(-v^5), v -> Infinity] == 1]];
Print["  bottom: four small roots v = w + w^2/4 + .. with w^4 = lambda (angles 0, pi/2, pi, 3pi/2 on the lambda > 0 line; +-pi/4, +-3pi/4 on the gap-0 line lambda < 0), v1 = 1 - lambda - 4 lambda^2 + ..; top: v^5 ~ -lambda, five directions."];
Print["  A4 chart REMARK: the E7 A3 chart used the two invariants of the binary quartic (one modulus) to match the one-parameter model exactly; the binary"];
Print["  quintic has two moduli, so there is no Moebius-exact A4 chart (4 Moebius+lambda parameters against 5 coefficients): stage C must use the fixed-point wall map (P = P' = 0) directly, as lr7c1/c1-a3 did."];

(* ---------- S2: the predicted integrals (closed forms) ---------- *)
section["S2  the A4 corner integrals: Beta forms (a2 derivation with n = 4, eps = n mod 2 = 0) reduced to Laurent polynomials x G4"];
qq = Exp[I Pi h]; G4 = Gamma[4 h] Gamma[-5 h]/Gamma[-h]; G3 = Gamma[3 h] Gamma[-4 h]/Gamma[-h];
Bt[x_, y_] := Gamma[x] Gamma[y]/Gamma[x + y];
KA4beta = (qq^-1 - qq) Bt[-5 h, 1 + h];          (* outward thimble: lift 0 (lambda* > 0), banks of the cut [1, oo) of (1 - v)^h *)
KA4inBeta = Bt[4 h, 1 + h];                     (* inward ray: positive powers, lift 0 *)
P0v1Beta = qq Bt[-5 h, 1 + h];                   (* gap-0 line lambda < 0 (Im ell_p = pi): lambda^h = q |lambda|^h, v1 > 1 *)
KA4 = (qq^4 - qq^-4) G4; KA4in = (qq^4 + qq^2 + 1 + qq^-2 + qq^-4) G4; P0v1 = -(qq^4 + qq^2 + 1 + qq^-2) G4;
ident[a_, b_] := FullSimplify[a/b] === 1 || FullSimplify[a - b] === 0;
chk["K_A4 = (q^-1 - q) B(-5h, 1+h) = (q^4 - q^-4) G4 (exact identity of meromorphic functions)", ident[KA4beta, KA4]];
chk["K_A4^in = B(4h, 1+h) = (q^4 + q^2 + 1 + q^-2 + q^-4) G4", ident[KA4inBeta, KA4in]];
chk["P_0[v1] = q B(-5h, 1+h) = -(q^4 + q^2 + 1 + q^-2) G4", ident[P0v1Beta, P0v1]];
hTest = {-1/4 - I/3, -3/10, -2/5 + 7 I/10, 1/5 + I/2, -13/10 + 2 I/5};
numId[a_, b_] := Max[Table[Module[{na = N[a /. h -> h0, 50], nb = N[b /. h -> h0, 50]}, Abs[na - nb]/Abs[nb]], {h0, hTest}]];
sfA[x_] := If[x == 0, "0 (accuracy " <> ToString[Round[Accuracy[x]]] <> ")", sfE[x]];
Print["  numerical agreement of the three identities at five h: ", sfA /@ {numId[KA4beta, KA4], numId[KA4inBeta, KA4in], numId[P0v1Beta, P0v1]}];
chk["the three identities hold numerically at five values of h to 1e-40", Max[{numId[KA4beta, KA4], numId[KA4inBeta, KA4in], numId[P0v1Beta, P0v1]}] < 10^-40];
per[f_] := Max[Table[Module[{f2 = N[f /. h -> h0 + 2, 40], f0 = N[f /. h -> h0, 40]}, Abs[f2 - f0]/Abs[f0]], {h0, {-1/4 - I/3, -2/5 + 7 I/10}}]];
chk["K_A4beta/G4 is 2-periodic in h (a Laurent polynomial in q = e^{i pi h})", per[KA4beta/G4] < 10^-30];
ctrl["S2: K_A4beta/G3 (the A3 ratio) is NOT 2-periodic in h: the ratio is not a Laurent polynomial", per[KA4beta/G3] > 10^-3];
ctrl["S2: K_A4beta/(Gamma(4h)Gamma(-5h)/Gamma(-2h)) is NOT 2-periodic in h", per[KA4beta/(Gamma[4 h] Gamma[-5 h]/Gamma[-2 h])] > 10^-3];
ctrl["S2: with the A3 lift (an extra factor q) the Beta form of K_A4 does not equal (q^4 - q^-4) G4", numId[qq KA4beta, KA4] > 10^-3];
chk["uniform A_n check: for n = 3 the same formulas give a2's K_A3 = (q^4 - q^-2) G3, K_A3^in = (q^4 + q^2 + 1 + q^-2) G3, P_0[v1] = -(q^2 + 1 + q^-2) G3 (eps = 1)",
  ident[qq (qq^-1 - qq) Bt[-4 h, 1 + h], (qq^4 - qq^-2) G3] && ident[qq Bt[3 h, 1 + h], (qq^4 + qq^2 + 1 + qq^-2) G3] && ident[Bt[-4 h, 1 + h], -(qq^2 + 1 + qq^-2) G3]];
Print["  predicted hairpin/relabelling data (not derived here): bottom labels v_{j+2}, j = 0..3, with v^4 ~ lambda (period of the relabelling lcm(4,5) = 20 in the gap index); stage A2 for E8."];

(* ---------- S3: quadrature of the definitions ---------- *)
section["S3  quadrature of the DEFINITIONS against the closed forms (30 digits)"];
prec = 30; lamStar = 256/3125;
rootsAt[lam0_] := v /. NSolve[v^5 - v^4 + lam0 == 0, v, WorkingPrecision -> prec + 20];
dlogdlam[vv_] := -1/(vv (5 vv^4 - 4 vv^3));       (* dlog v / dlambda from v^5 - v^4 + lambda = 0 *)
(* outward: lambda = lambda* + u^2 (u > 0), va = the non-real root with Re > 0, Im > 0; vb its conjugate; lambda^h with lift 0 *)
integrandOut[u_?NumericQ, h0_] := Module[{lam0 = lamStar + u^2, rts, va, vb},
   rts = rootsAt[lam0]; va = First[Select[rts, Im[#] > 0 && Re[#] > 0 &]]; vb = First[Select[rts, Im[#] < 0 && Re[#] > 0 &]];
   lam0^h0 (dlogdlam[va] - dlogdlam[vb]) 2 u];
KA4num[h0_] := NIntegrate[integrandOut[u, h0], {u, 0, Infinity}, WorkingPrecision -> prec, PrecisionGoal -> 18, MaxRecursion -> 20];
(* inward (Re h > 0): lambda = lambda* w^4 from w = 1 to 0; va in (4/5, 1), vb in (0, 4/5) real; direction from s = 1 to 0 *)
integrandIn[w_?NumericQ, h0_] := Module[{lam0 = lamStar w^4, rts, va, vb},
   rts = Select[rootsAt[lam0], Abs[Im[#]] < 10^-20 && Re[#] > 0 &]; rts = Re /@ rts;
   va = Max[rts]; vb = Min[rts];
   -lam0^h0 (dlogdlam[va] - dlogdlam[vb]) 4 lamStar w^3];
KA4inNum[h0_] := NIntegrate[integrandIn[w, h0], {w, 0, 1}, WorkingPrecision -> prec, PrecisionGoal -> 18, MaxRecursion -> 20];
(* gap-0 line: lambda = -sigma, sigma = e^s, v1 the real root > 1 of v^5 - v^4 - sigma = 0; lambda^h = q sigma^h; integrate over s in R *)
integrandP0[s_?NumericQ, h0_] := Module[{sig = Exp[s], rts, v1},
   rts = v /. NSolve[v^5 - v^4 - sig == 0, v, WorkingPrecision -> prec + 20];
   v1 = Max[Re /@ Select[rts, Abs[Im[#]] < 10^-20 && Re[#] > 1 &]];
   Exp[I Pi h0] sig^h0 (1/(v1 (5 v1^4 - 4 v1^3))) sig];     (* dlog v1 = dsigma/(v1 (5 v1^4 - 4 v1^3)), dsigma = sigma ds *)
(* finite range: the integrand is ~ e^{(1 + h) s} as s -> -oo and ~ e^{h s}/5 as s -> +oo; with Re h in [-3/10, -1/4] the parts beyond
   s = -60 and s = 200 are below e^{-42} and e^{-50} of the scale, far below the tolerance 1e-15 *)
P0v1Num[h0_] := NIntegrate[integrandP0[s, h0], {s, -60, 0, 20, 200}, WorkingPrecision -> prec, PrecisionGoal -> 18, MaxRecursion -> 20];
hOut = {-1/4 - I/3, -3/10, -2/5 + 7 I/10};
resOut = Table[Module[{num = KA4num[h0], cf = N[KA4 /. h -> h0, prec]}, {h0, Abs[num - cf]/Abs[cf]}], {h0, hOut}];
Print["  K_A4 (outward thimble): relative deviations from (q^4 - q^-4) G4 at h = ", hOut, ": ", sfA /@ resOut[[All, 2]], tmL[]];
chk["K_A4 by quadrature of its definition = (q^4 - q^-4) G4 at three h (Re h < 0) to 1e-15", Max[resOut[[All, 2]]] < 10^-15];
resIn = Table[Module[{num = KA4inNum[h0], cf = N[KA4in /. h -> h0, prec]}, {h0, Abs[num - cf]/Abs[cf]}], {h0, {1/5 + I/2, 3/10}}];
Print["  K_A4^in (inward ray, Re h > 0, plain convergent integral): deviations at h = 1/5 + i/2, 3/10: ", sfA /@ resIn[[All, 2]], tmL[]];
chk["K_A4^in by quadrature of its definition = (q^4 + q^2 + 1 + q^-2 + q^-4) G4 at two h with Re h > 0 to 1e-15", Max[resIn[[All, 2]]] < 10^-15];
resP0 = Table[Module[{num = P0v1Num[h0], cf = N[P0v1 /. h -> h0, prec]}, {h0, Abs[num - cf]/Abs[cf]}], {h0, {-1/4 - I/3, -3/10}}];
Print["  P_0[v1] (gap-0 line): deviations at h = -1/4 - i/3, -3/10: ", sfA /@ resP0[[All, 2]], tmL[]];
chk["P_0[v1] by quadrature of its definition = -(q^4 + q^2 + 1 + q^-2) G4 at two h to 1e-15", Max[resP0[[All, 2]]] < 10^-15];
numK = KA4num[-3/10];   (* controls at the REAL h = -3/10, where |q| = 1 and the alternatives differ by order 1 (at h = -1/4 - i/3, |q| = e^{pi/3}, q^-4 is negligible against q^4 and a sign control would be weak) *)
ctrl["S3: the quadrature value of K_A4 misses (q^4 - q^-4) G3 (wrong Gamma ratio) by more than 1e-3", Abs[numK - N[(qq^4 - qq^-4) G3 /. h -> -3/10, prec]]/Abs[numK] > 10^-3];
ctrl["S3: the quadrature value of K_A4 misses q^2 (q^4 - q^-4) G4 (wrong lift) by more than 1e-3", Abs[numK - N[qq^2 KA4 /. h -> -3/10, prec]]/Abs[numK] > 10^-3];
ctrl["S3: the quadrature value of K_A4 misses (q^4 + q^-4) G4 (wrong sign of a term) by more than 1e-3", Abs[numK - N[(qq^4 + qq^-4) G4 /. h -> -3/10, prec]]/Abs[numK] > 10^-3];
ctrl["S3: the quadrature value of P_0[v1] misses the value with the other sign of the lift (q^-1 prefactor) by more than 1e-3",
  Module[{num = P0v1Num[-1/4 - I/3]}, Abs[num - N[qq^-1 Bt[-5 h, 1 + h] /. h -> -1/4 - I/3, prec]]/Abs[num] > 10^-3]];

(* ---------- S4: e8lg-k2.m ---------- *)
section["S4  the Part K prediction e8lg-k2.m: corner types and the Gamma factors"];
k2 = Get[projDir <> "/work/eki/data/e8lg-k2.m"];
Ainv = "AinvClosed" /. k2; LP = "LP" /. k2; wts = "wts" /. k2; pn = "ptNames" /. k2;
Print["  rays ", "rays" /. k2, ";  points ", pn, ";  weights ", wts];
gOf[m_] := Gamma[m hh] Gamma[-(m + 1) hh]/Gamma[-hh];
posOf = {1, 2, 1, 2, 3, 4, 1};
chk["e8lg-k2.m: the seven isolated columns carry Gamma(-a1 h/2) Gamma(-a2 h/2)/(z Gamma(-h)) = G_m/z with (a1,a2) = (-2m, 2m+2), m = 1,2,1,2,3,4,1: every entry = LP x G_m/z exactly",
  And @@ Flatten[Table[Simplify[Ainv[[k, p]] - LP[[p, k]] gOf[posOf[[p]]]/zz] === 0, {k, 9}, {p, 7}]]];
chk["e8lg-k2.m: the p7 column (weights (-8,10)) carries exactly G4/z = Gamma(4h)Gamma(-5h)/(z Gamma(-h)), the predicted A4 ratio",
  And @@ Table[Simplify[Ainv[[k, 6]] - LP[[6, k]] Gamma[4 hh] Gamma[-5 hh]/(zz Gamma[-hh])] === 0, {k, 9}] && wts[[6]] == {-8, 10} && pn[[6]] == "p7"];
chk["e8lg-k2.m: no isolated column is degenerate (every LP entry is a nonzero Laurent polynomial in q with integer coefficients)",
  And @@ Flatten[Table[LP[[p, k]] =!= 0 && PolynomialQ[LP[[p, k]] q^200, q] && AllTrue[CoefficientList[Expand[LP[[p, k]] q^200], q], IntegerQ], {k, 9}, {p, 7}]]];
Print["  p7 column Laurent polynomials per ray: ", Table[LP[[6, k]], {k, 9}]];
Print["  E6&E7 (A3) column: ", Table[LP[[5, k]], {k, 9}]];
ctrl["S4: the p7 column does not carry the A3 factor G3/z", ! (And @@ Table[Simplify[Ainv[[k, 6]] - LP[[6, k]] gOf[3]/zz] === 0, {k, 9}])];
chk["e8lg-k2.m: the omega_C column is LW (Laurent) and the 1_C column is (2 LW H_{-1-h} + pi LR)/z (the node-plateau form, as E7)",
  And @@ Table[Simplify[Ainv[[k, 9]] - ("LW" /. k2)[[k]]] === 0 && Simplify[Ainv[[k, 8]] - (2 ("LW" /. k2)[[k]] HarmonicNumber[-1 - hh] + Pi ("LR" /. k2)[[k]])/zz] === 0, {k, 9}]];
Put[<|"note" -> "agent lr (lr-a4.wls): the A4 corner model and its predicted integrals (PREDICTIONS for the E8 large-radius stage A2, derived as a2 did for A3). Symbols h (= hh), q = e^{i pi h}, z = 2/h.",
   "model" -> "v^5 - v^4 + lambda = 0, lambda = v^4 (1 - v); lambda* = 256/3125 at v = 4/5 (double root, the pair of largest modulus: f1 = f2, wall of alpha_7); lambda = Lambda/kappa_p7, kappa_p7 = kappa_C/(Q4 Q5^2 Q6^3 Q7^4)",
   "lambdaStar" -> 256/3125, "logLambdaStarCanonical" -> "log(256/3125) (real; lift 0)", "G4" -> Gamma[4 hh] Gamma[-5 hh]/Gamma[-hh],
   "KA4" -> (q^4 - q^-4) Gamma[4 hh] Gamma[-5 hh]/Gamma[-hh], "KA4in" -> (q^4 + q^2 + 1 + q^-2 + q^-4) Gamma[4 hh] Gamma[-5 hh]/Gamma[-hh],
   "P0v1" -> -(q^4 + q^2 + 1 + q^-2) Gamma[4 hh] Gamma[-5 hh]/Gamma[-hh],
   "BetaForms" -> <|"KA4" -> "(q^-1 - q) B(-5h, 1+h)", "KA4in" -> "B(4h, 1+h)", "P0v1" -> "q B(-5h, 1+h)"|>,
   "Puiseux" -> {1/4, 1/5}, "armQuintic" -> "mu^5 - b1 mu^4 + Q7 b2 mu^3 - Q7^2 Q6 b3 mu^2 + Q7^3 Q6^2 Q5 b4 mu - Q7^4 Q6^3 Q5^2 Q4 w3",
   "open" -> "P_0[v2..v5], the gap-n relabelling (period 20), the passage of a root, the hairpins: stage A2; the exact A4 chart (no Moebius-exact chart: two moduli of the binary quintic): stage C"|>,
  lrDir <> "/data/e8-a4-model.m"];
Print["  wrote data/e8-a4-model.m"];
summaryExit[];
