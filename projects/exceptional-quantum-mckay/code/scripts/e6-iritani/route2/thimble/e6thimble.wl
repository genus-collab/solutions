(* ::Package:: *)
(* e6thimble.wl -- Route 2 (agent thimble): a Lambda-plane thimble integrator for the E6 curve P(mu, Lambda; t) = 0 of eq:E6P.

   THE MODEL (e6lg-lrmodel.wls, V1): the curve is the image of the family F_X = {X' : Y_i(X') = Y_i(X), i != 3} under
   X' -> (mu, Lambda) = (e^{<omega, X'>}, sigma (Y_3(X') - Y_3(X))), omega in the 27 = W(omega_1), sigma = -1.
   Coordinates: x'_k = <alpha_k, X'> (Dynkin coordinates); a weight / root with root coordinates c pairs as <c, X'> = c . x'.
   Y_i(x') = sum over the W-orbit of omega_i of e^{c . x'}; dY_i/dx'_k = sum c_k e^{c . x'} (exact).
   The base point: x_k = <alpha_k, X> = -2 pi i n_k/24 + t dd_k (n = the marks, dd = the Dynkin labels of the direction d).

   THE THIMBLE of a critical point X'_b (on the wall e^{<alpha, X'>} = 1, critical value Lambda_b) along the direction e^{i phi}:
     T = int_{w = 0}^{infinity} Lambda^h d<alpha, X'(w)>/dw dw,   Lambda = Lambda_b + w^2 e^{i phi},
   on the branch X'(w) of the family through X'_b fixed by <alpha, X'(w)> - 2 pi i m = q w + O(w^3) (the other branch is the
   reflection s_alpha X'(w) and gives -T); Lambda^h = e^{h ell(Lambda)}, ell continued along the path from ell_b at Lambda_b.
   For a ray at the orbifold point the root is alpha = omega_+ - omega_- (the weight of the half with mu -> infinity minus the
   weight of the half with mu -> 0), and T = Pi_k.
   QUADRATURE: [0, w1] in w (the integrand is analytic in w at w = 0), then panels in s = log|Lambda - Lambda_b| up to Rc;
   Gauss-Legendre 16 and 24 on every panel, a panel accepted when they agree to Tol (relative to the scale of the first
   panel), else bisected; the fibre point is continued node to node (second-order predictor + Newton, step validation).
   THE TAIL beyond Lambda_c = Lambda_b + Rc e^{i phi} (|Lambda_c| above all critical values): <alpha, X'> = A ell + B +
   sum_{j >= 1} C_j e^{-(j/n) ell} (Puiseux at infinity); the fibre is continued n times around the circle |Lambda| = |Lambda_c|
   (n = the first number of turns after which d<alpha,X'>/dLambda returns, 6 A integer), the coefficients D_j = C_j e^{-(j/n) ell_c}
   from the discrete Fourier transform, and the tail is e^{h ell_c} (-A/h + sum_j (j/n) D_j/(h - j/n)) in closed form.

   GUARDS (every Newton): iteration cap, step cap (damped steps counted, capped), overflow |Re x'| < XBound, TimeConstrained;
   continuation: validated steps (Newton iterations <= ItAccept and |x' - predictor| <= Ratio |v dLambda|), bisection with a
   cap on the number of solves and on the step size; quadrature: cap on the number of panels and on the panel width.
   All arithmetic at a FIXED precision (Block[{$MinPrecision = p, $MaxPrecision = p}, ...]).

   THE CLASS OF THE PATH ALONG t (why a straight Lambda-ray is not enough): along X = xi + t d the critical values move and circle
   around Lambda = 0 (ray 3's winds once by t = 0.25), so the straight ray from Lambda_b(t) is crossed by other critical values and by 0.
   The class is carried in the ell = log Lambda plane (0 is at Re ell = -infinity, Lambda^h = e^{h ell} single valued, the obstacles
   are the lifts ell_j + 2 pi i n of the seven critical values): E6TTautStep evolves a taut string from ell_b(t) to a far end
   X_far(t) + i pi k (X_far = log(50 max|Lambda_j|)) step by step in t, E6TTautPolyline gives an integration polyline in its class,
   and E6TThimble[..., "EllPath" -> verts] integrates along it (w-leg in the direction of the first edge, then straight segments in ell).

   USE BY OTHER AGENTS (read-only: Global`pkgGet["<this folder>/e6thimble.wl"] on a line of its own, then E6TInit[]):
     cd = E6TCurveData[t, dd, prec];  st = E6TFibre[cd, 0, cd["x"]] (X' = X over Lambda = 0);  E6TCont[cd, st, L1] continues it;
     E6TMatch / E6TWallCandidates identify weights / walls;  E6TWall + E6TLocal give a critical point, its value and c2;
     E6TCritPoints[cd, R0] gives all seven critical points at one t;  E6TTrack tracks wall points in t;
     E6TThimble[cd, <|Lb, a, phi, ellb, h, mode -> crit, xb, q, Rmax|>, opts] (straight ray) or with "EllPath" (tracked class).
   The driver scripts of this folder show complete uses: track5.wls (critical points at t0 = 1e-3 and their tracking, saved in
   data/track5.m: rays -> <|a, m, x, Lb, q, c2, ellb, omegaPlus, omegaMinus|> per odd ray, crits -> the seven <|Lc, a, m, x, ray|>, steps ->
   {{t, {x'_j}, {Lambda_j}}..}), taut5.wls (the taut string per odd ray, data/taut5-k<k>.m: events, samples -> <|t, Lb, xb, ellb, q, E,
   verts, delta, w1, bends, ...|>), thimble5.wls (the thimble at the sample times), jet5.wls (t = 0, +-1e-3, +-5e-4 against Part B),
   e6thimble-selftest.wls (a quick verification of this package). *)

BeginPackage["E6Thimble`"];

E6TInit::usage = "E6TInit[] loads the E6 group data and returns (and stores in E6TData) an association: Cart, marks, fw (fundamental weights in root coordinates), orbs (the W-orbits of the fundamental weights), G1 (the 27 weights), posRoots, roots (all 72), q1c (coefficients of Q^[1] as functions of Y), iotaB, Mmat (numeric), sigma = -1.";
E6TData::usage = "E6TData: the association set by E6TInit[].";
E6TCurveData::usage = "E6TCurveData[t, dd, prec] = <|t, dd, prec, x -> the Dynkin coordinates of X = xi + t d, Yx -> the six Y_i(X)|> at precision prec.";
E6TChars::usage = "E6TChars[xp, prec] = {Y, dY}: the six orbit sums Y_i(x') and the 6x6 Jacobian dY_i/dx'_k (exact derivative formula), at precision prec.";
E6TLambdaOf::usage = "E6TLambdaOf[cd, xp] = sigma (Y_3(x') - Y_3(X)).";
E6TFibre::usage = "E6TFibre[cd, Lambda, x0, opts] solves Y_i(x') = Y_i(X) (i != 3), sigma (Y_3(x') - Y_3(X)) = Lambda by Newton from x0 at fixed precision; returns <|x, v -> dx'/dLambda, a2 -> d^2x'/dLambda^2, it, ok, fail, dx -> last correction, L|>. Options ItMax, StepCap, XBound, TimeLimit, MaxDamp.";
E6TCont::usage = "E6TCont[cd, st, L1, opts] continues the fibre state st (an E6TFibre result) along the straight segment from st[L] to L1 with validated sub-steps; returns <|st, ok, fail, nsolve, nit, nrej|>. Options Ratio, ItAccept, MaxSolve.";
E6TWall::usage = "E6TWall[cd, a, m, x0, opts] solves the wall system Y_i(x') = Y_i(X) (i != 3), a . x' = 2 pi i m by Newton; returns <|x, Lb -> the critical value, it, ok, fail, dx|>.";
E6TLocal::usage = "E6TLocal[cd, a, xb] = <|V, X2, c2, dL1|>: the family through the wall point xb parametrised by z = a . (x' - xb): x' = xb + z V + z^2 X2/2 + ..., Lambda = Lb + dL1 z + c2 z^2 + ... (dL1 = 0 at a critical point).";
E6TThimble::usage = "E6TThimble[cd, spec, opts]: the thimble integral T = int Lambda^h d<alpha, X'> from the critical value along the path. spec = <|Lb (critical value), a (root coordinates of alpha), phi (the direction e^{i phi} of the path at Lb and to infinity), ellb (the branch of log Lambda at Lb), h, mode -> crit | far, (crit:) xb (the wall point), q (the branch: a.(x' - xb) = q w + O(w^3), q^2 = e^{i phi}/c2), (far:) seed (an E6TFibre state at a point of the first straight piece of the path), Rmax (optional: the largest |critical value|)|>. Options w1 (the w-leg covers |Lambda - Lb| <= w1^2), Rc (Automatic: RcFactor Rmax + |B|), RcFactor (50), M (48 tail points per turn), MaxTurns (6), Tol (1e-27, GL16 vs GL24 per panel relative to the first panel), W0, WMax (widths of the log panels), Waypoints ({} or {P1,..,Pk}: a polyline between the w-leg and the final ray), LineW0, MaxPanels, MinWidth. Returns <|T, pieces -> {{leg, panels, integral}..}, Itail, tail, nodes, solves, newtonIts, panels, time, ok, fail, errEst, scale, Rc, Lc, stEnd|>.";
E6TCritPoints::usage = "E6TCritPoints[cd, R0, opts] = <|delta -> E6TDeltaPoly result on |Lambda| = R0, crit -> {<|Lc, a, m, x, dmin|> ..}|>: the seven critical values (roots of the discriminant along the family) and a wall point for each (approached from Lambda = 0).";
E6TTrack::usage = "E6TTrack[dd, prec, t0, crits, tSamples, opts] tracks the wall points crits = {<|a, m, x|>..} (at t0) in t by the wall Newton with adaptive steps through the sample times; returns <|ok, fail, steps -> {{t, {x'_j}, {Lambda_j}}..}, nsteps, nrej, time|>. Options dt0, dtMax, Grow, MaxSteps, Ratio, FirstDev, TimeLimit.";
E6TTautStep::usage = "E6TTautStep[bends, posOld, posNew, ebOld, ebNew, efOld, efNew] = {bends, events}: one step of the taut string in the ell = log Lambda plane (bends = {{id, side}..}, pos = <|id -> ell-position|>, eb = ell_b, ef = the far end): obstacles crossing an edge are inserted as bends on the side they came from, bends whose turn changes sign are released.";
E6TTautPolyline::usage = "E6TTautPolyline[bends, pos, eb, ef, dMax] = <|verts (the ell-plane vertices after eb, ending at ef), delta, taut|>: an integration polyline in the class of the taut string, passing each bend obstacle at distance delta.";
E6TTail::usage = "E6TTail[cd, st, a, ellc, h, M, maxTurns] the analytic tail from the state st at Lambda_c outward along the ray (see the header).";
E6TDelta::usage = "E6TDelta[xp, prec] = prod over the 36 positive roots of (e^{a.x'} + e^{-a.x'} - 2) (W-invariant; zero exactly on the walls).";
E6TDeltaPoly::usage = "E6TDeltaPoly[cd, R0, N0, st] continues the fibre around |Lambda| = R0 from the state st (on that circle) and returns <|coef -> the coefficients of Delta(Lambda) (degree < N0), deg7tail -> max relative size of the degree >= 8 part, roots -> the roots of the degree-7 truncation|>.";
E6TCurveP::usage = "E6TCurveP[cd, mu, L] = {P(mu, L), scale}: the curve polynomial p_a L^2 + p_b L + p_c of eq:E6P at X and the sum of the moduli of its three terms.";
E6TMatch::usage = "E6TMatch[xp, mu] = {j, rel, ratio}: the index j of the weight G1[[j]] with e^{G1[[j]] . x'} nearest to mu, the relative distance, and the ratio nearest/second nearest.";
E6TWallCandidates::usage = "E6TWallCandidates[xp, n] = the n roots beta (of the 72) with the smallest |e^{beta.x'} - 1|, as {beta, m, |z|} with z = beta.x' - 2 pi i m.";
E6TPartB::usage = "E6TPartB[k, h, dd, prec] = {Pi_k(0), d/dt Pi_k(0) along dd}: the closed forms of Part B (e6lg-rays.wls, e6lg-lr.wls).";
E6TGL::usage = "E6TGL[n, prec] = {nodes, weights} of the n-point Gauss-Legendre rule on [0, 1].";

Begin["`Private`"];

$scr = Global`pkgSP;
$E6DIR = Global`pkgData <> "/e6";
$OPFILE = $scr <> "/e6i/data/e6lg-op.m";

SetAttributes[withP, HoldRest];
withP[p_, body_] := Block[{$MinPrecision = p, $MaxPrecision = p}, body];

wN = Exp[2 Pi I/24];
(* replace the symbols named w (resp. Y1..Y6) of the data files, whatever their context *)
toCw[e_] := e /. s_Symbol /; SymbolName[s] === "w" :> wN;

E6TInit[] := Module[{gd, op, cart, marks, pos, mm, q1c, iotaB, fw, orbs, G1, sizes, ends, q1f},
  gd = Global`pkgGet[$E6DIR <> "/e6-group-data.m"]; op = Global`pkgGet[$OPFILE];
  {cart, marks, pos, mm} = {"Cart", "marks", "posRoots", "Mmat"} /. gd;
  {q1c, iotaB} = {"q1c", "iotaB"} /. op;
  fw = Inverse[cart];
  orbs = Table[orbitOf[fw[[i]], cart], {i, 6}]; G1 = orbs[[1]];
  sizes = Length /@ orbs; ends = Accumulate[sizes];
  q1f = Function[Evaluate[q1c /. s_Symbol /; StringMatchQ[SymbolName[s], "Y" ~~ DigitCharacter] :> Slot[ToExpression[StringDrop[SymbolName[s], 1]]]]];
  E6TData = <|"Cart" -> cart, "marks" -> marks, "fw" -> fw, "orbs" -> orbs, "G1" -> G1, "posRoots" -> pos, "roots" -> Join[pos, -pos],
     "q1f" -> q1f, "iotaB" -> toCw[iotaB], "Mmat" -> toCw[mm], "sigma" -> -1, "sizes" -> sizes,
     "segs" -> Transpose[{ends - sizes + 1, ends}], "omat" -> Join @@ orbs|>;
  E6TData];
orbitOf[v0_, cart_] := FixedPoint[Union[#, Flatten[Table[(# - (cart . #)[[i]] UnitVector[6, i]) & /@ #, {i, 6}], 1]] &, {v0}];

E6TCurveData[t_, dd_, prec_] := withP[prec, Module[{x, Y},
   x = SetPrecision[-2 Pi I E6TData["marks"]/24 + t dd, prec];
   Y = charsYdY[expW[x, prec], prec][[1]];
   <|"t" -> t, "dd" -> dd, "prec" -> prec, "x" -> x, "Yx" -> Y|>]];

(* the orbit matrices as numbers of precision p (a dot product with the rational matrices costs twice as much), cached per precision *)
numOmat[p_] := numOmat[p] = N[E6TData["omat"], p];
numOrbs[p_] := numOrbs[p] = N[E6TData["orbs"], p];
expW[x_, p_] := Exp[numOmat[p] . x];
(* the orbit sums and their derivatives from the vector e of the 1278 exponentials *)
charsYdY[e_, p_] := Module[{sg = E6TData["segs"], ob = numOrbs[p]},
   {Table[Total[e[[sg[[i, 1]] ;; sg[[i, 2]]]]], {i, 6}], Table[e[[sg[[i, 1]] ;; sg[[i, 2]]]] . ob[[i]], {i, 6}]}];
(* the second directional derivatives v^T (d^2 Y_i) v *)
charsQ[e_, v_, p_] := Module[{sg = E6TData["segs"], ob = numOrbs[p]},
   Table[Total[e[[sg[[i, 1]] ;; sg[[i, 2]]]] (ob[[i]] . v)^2], {i, 6}]];
E6TChars[xp_, prec_] := withP[prec, charsYdY[expW[SetPrecision[xp, prec], prec], prec]];
E6TLambdaOf[cd_, xp_] := withP[cd["prec"], E6TData["sigma"] (charsYdY[expW[SetPrecision[xp, cd["prec"]], cd["prec"]], cd["prec"]][[1, 3]] - cd["Yx"][[3]])];

(* ------------------------------ Newton on the fibre ------------------------------ *)
Options[E6TFibre] = {"ItMax" -> 30, "StepCap" -> 1/2, "XBound" -> 500, "TimeLimit" -> 60, "MaxDamp" -> 8};
E6TFibre[cd_, L_, x0_, OptionsPattern[]] := Module[{p = cd["prec"]},
   TimeConstrained[
    withP[p, fibreCore[cd, SetPrecision[L, p], SetPrecision[x0, p], OptionValue["ItMax"], OptionValue["StepCap"], OptionValue["XBound"], OptionValue["MaxDamp"]]],
    OptionValue["TimeLimit"], <|"ok" -> False, "fail" -> "time", "it" -> 0, "x" -> x0, "L" -> L|>]];
fibreCore[cd_, L_, x0_, itMax_, cap_, xb_, maxDamp_] := Module[{x = x0, Yx = cd["Yx"], p = cd["prec"], sig = E6TData["sigma"], omat = E6TData["omat"],
    it = 0, e, Y, dY, F, J, dx, nd = Infinity, ndPrev = Infinity, conv = False, fail = "", damp = 0, v = None, a2 = None, tolH, tolS, q},
   tolH = 10^-(p/2); tolS = 10^-(p/3);
   While[it < itMax,
    If[! VectorQ[x, NumericQ] || Max[Abs[Re[x]]] > xb, fail = "overflow"; Break[]];
    e = expW[x, p]; {Y, dY} = charsYdY[e, p];
    F = Append[Delete[Y - Yx, 3], sig (Y[[3]] - Yx[[3]]) - L];
    J = Append[Delete[dY, 3], sig dY[[3]]];
    dx = Quiet[Check[LinearSolve[J, -F], $Failed]];
    If[dx === $Failed || ! VectorQ[dx, NumericQ], fail = "singular"; Break[]];
    it++; ndPrev = nd; nd = Max[Abs[dx]];
    If[nd > cap, dx = dx cap/nd; damp++; If[damp > maxDamp, fail = "damping"; x = x + dx; Break[]]];
    x = x + dx;
    (* converged: the correction is below the hard tolerance, or below the soft one and no longer shrinking quadratically (noise floor) *)
    If[nd < tolH || (nd < tolS && nd > ndPrev^2 10^(p/4)), conv = True; Break[]]];
   If[! conv && fail === "", fail = "itmax"];
   If[conv,
    v = LinearSolve[J, {0, 0, 0, 0, 0, 1}];
    q = charsQ[e, v, p]; a2 = LinearSolve[J, -Append[Delete[q, 3], sig q[[3]]]]];
   <|"x" -> x, "v" -> v, "a2" -> a2, "it" -> it, "ok" -> conv, "fail" -> fail, "dx" -> nd, "L" -> L|>];

(* ------------------------------ continuation along a straight segment ------------------------------ *)
Options[E6TCont] = {"Ratio" -> 1/10, "ItAccept" -> 8, "MaxSolve" -> 3000};
E6TCont[cd_, st0_, L1_, OptionsPattern[]] := Module[{p = cd["prec"], st = st0, nsolve = 0, nit = 0, nrej = 0, ok = True, fail = "",
    ratio = OptionValue["Ratio"], itAcc = OptionValue["ItAccept"], maxS = OptionValue["MaxSolve"]},
   withP[p, Module[{Lcur = SetPrecision[st0["L"], p], Lend = SetPrecision[L1, p], tgt, dL, pred, r, dev, stepN},
     tgt = Lend;
     While[Abs[Lend - Lcur] > 0,
      dL = tgt - Lcur;
      pred = st["x"] + st["v"] dL + st["a2"] dL^2/2;
      r = E6TFibre[cd, tgt, pred]; nsolve++; nit += r["it"];
      dev = If[TrueQ[r["ok"]], Max[Abs[r["x"] - pred]], Infinity]; stepN = Max[Abs[st["v"] dL]];
      If[TrueQ[r["ok"]] && r["it"] <= itAcc && dev <= ratio stepN + 10^-(p/2),
       st = r; Lcur = tgt; tgt = If[Abs[Lend - Lcur] <= 2 Abs[dL], Lend, Lcur + 2 dL],
       nrej++; tgt = Lcur + dL/2;
       If[Abs[dL] < 10^-(p/2) (1 + Abs[Lcur]), ok = False; fail = "step underflow"; Break[]]];
      If[nsolve > maxS, ok = False; fail = "too many solves"; Break[]]]]];
   <|"st" -> st, "ok" -> ok, "fail" -> fail, "nsolve" -> nsolve, "nit" -> nit, "nrej" -> nrej|>];

(* ------------------------------ the wall system ------------------------------ *)
Options[E6TWall] = {"ItMax" -> 40, "StepCap" -> 1/4, "XBound" -> 500, "TimeLimit" -> 60, "MaxDamp" -> 12};
E6TWall[cd_, a_, m_, x0_, OptionsPattern[]] := Module[{p = cd["prec"]},
   TimeConstrained[withP[p, Module[{x = SetPrecision[x0, p], Yx = cd["Yx"], sig = E6TData["sigma"], omat = E6TData["omat"], it = 0, e, Y, dY, F, J, dx,
       nd = Infinity, ndPrev = Infinity, conv = False, fail = "", damp = 0, tolH = 10^-(p/2), tolS = 10^-(p/3), Lb = None},
      While[it < OptionValue["ItMax"],
       If[! VectorQ[x, NumericQ] || Max[Abs[Re[x]]] > OptionValue["XBound"], fail = "overflow"; Break[]];
       e = expW[x, p]; {Y, dY} = charsYdY[e, p];
       F = Append[Delete[Y - Yx, 3], a . x - 2 Pi I m]; J = Append[Delete[dY, 3], a];
       dx = Quiet[Check[LinearSolve[J, -F], $Failed]];
       If[dx === $Failed || ! VectorQ[dx, NumericQ], fail = "singular"; Break[]];
       it++; ndPrev = nd; nd = Max[Abs[dx]];
       If[nd > OptionValue["StepCap"], dx = dx OptionValue["StepCap"]/nd; damp++; If[damp > OptionValue["MaxDamp"], fail = "damping"; Break[]]];
       x = x + dx;
       If[nd < tolH || (nd < tolS && nd > ndPrev^2 10^(p/4)), conv = True; Break[]]];
      If[! conv && fail === "", fail = "itmax"];
      If[conv, Lb = sig (charsYdY[expW[x, p], p][[1, 3]] - Yx[[3]])];
      <|"x" -> x, "Lb" -> Lb, "it" -> it, "ok" -> conv, "fail" -> fail, "dx" -> nd|>]],
    OptionValue["TimeLimit"], <|"ok" -> False, "fail" -> "time", "x" -> x0, "Lb" -> None, "it" -> 0|>]];

E6TLocal[cd_, a_, xb_] := withP[cd["prec"], Module[{e, Y, dY, J5, V, Q, X2, sig = E6TData["sigma"], x = SetPrecision[xb, cd["prec"]]},
    e = expW[x, cd["prec"]]; {Y, dY} = charsYdY[e, cd["prec"]]; J5 = Delete[dY, 3];
    V = LinearSolve[Append[J5, a], {0, 0, 0, 0, 0, 1}];
    Q = charsQ[e, V, cd["prec"]];
    X2 = LinearSolve[Append[J5, a], Append[-Delete[Q, 3], 0]];
    <|"V" -> V, "X2" -> X2, "dL1" -> sig dY[[3]] . V, "c2" -> sig (dY[[3]] . X2 + Q[[3]])/2|>]];

(* ------------------------------ quadrature ------------------------------ *)
E6TGL[n_, prec_] := E6TGL[n, prec] = Module[{r = NIntegrate`GaussRuleData[n, prec]}, {r[[1]], r[[2]]}];

(* one panel [pa, pb] of a leg Lambda = Lf[q] (dLambda/dq = dLf[q]): GL16 and GL24; the fibre is continued from
   start = <|kind -> crit | reg, st|> through the sorted nodes to pb; every state carries ell = the log of Lambda continued along the path *)
evalPanel[cd_, Lf_, dLf_, pa_, pb_, start_, env_] := Module[{p = cd["prec"], g16, g24, nodes, st, kind, f16, f24, Ln, pn, tag, j, r, c, z, pred, ell = None,
    nsolve = 0, nit = 0, nrej = 0, ok = True, fail = "", stFirst = None, a = env["a"], h = env["h"]},
   withP[p,
    g16 = E6TGL[16, p]; g24 = E6TGL[24, p];
    nodes = SortBy[Join[Table[{pa + (pb - pa) g16[[1, i]], 16, i}, {i, 16}], Table[{pa + (pb - pa) g24[[1, i]], 24, i}, {i, 24}], {{pb, 0, 0}}], First];
    st = start["st"]; kind = start["kind"]; f16 = ConstantArray[0, 16]; f24 = ConstantArray[0, 24];
    Do[{pn, tag, j} = nd; Ln = Lf[pn];
     If[kind === "crit",
      (* the first step off the critical point: the local expansion x' = xb + z V + z^2 X2/2, z = q w *)
      z = env["q"] pn; pred = env["xb"] + z env["V"] + z^2 env["X2"]/2;
      r = E6TFibre[cd, Ln, pred]; nsolve++; nit += r["it"];
      If[! TrueQ[r["ok"]] || Abs[a . (r["x"] - env["xb"]) - z] > Abs[z]/10, ok = False; fail = "seed off the critical point failed"; Break[]];
      ell = env["ellb"] + Log[Ln/env["Lb"]]; st = Append[r, "ell" -> ell]; kind = "reg",
      c = E6TCont[cd, st, Ln]; nsolve += c["nsolve"]; nit += c["nit"]; nrej += c["nrej"];
      If[! c["ok"], ok = False; fail = "continuation: " <> c["fail"]; Break[]];
      ell = st["ell"] + Log[Ln/st["L"]]; st = Append[c["st"], "ell" -> ell]];
     If[stFirst === None, stFirst = st];
     Which[tag == 16, f16[[j]] = Exp[h ell] (a . st["v"]) dLf[pn], tag == 24, f24[[j]] = Exp[h ell] (a . st["v"]) dLf[pn]], {nd, nodes}];
    <|"ok" -> ok, "fail" -> fail, "I16" -> (pb - pa) g16[[2]] . f16, "I24" -> (pb - pa) g24[[2]] . f24, "st" -> st, "stFirst" -> stFirst,
     "nsolve" -> nsolve, "nit" -> nit, "nrej" -> nrej|>]];

(* THE THIMBLE. Legs: (1) w in [0, w1], Lambda = Lb + w^2 E; then either (2) the ray Lambda = Lb + e^s E, s in [2 log w1, log Rc], or, with
   Waypoints {P1, .., Pk}, straight lines Lb + w1^2 E -> P1 -> .. -> Pk (linear parameter) and the ray Lambda = B + e^s E from Pk (B = Pk - rho0 E,
   rho0 = |Pk - P_{k-1}|/4) to |Lambda - B| = Rc; then the analytic tail.  Rc Automatic = RcFactor Rmax + |B| (Rmax from spec, the largest
   modulus of a critical value), so that the circle |Lambda| = |Lambda_c| encloses all critical values with the ratio 1/RcFactor. *)
Options[E6TThimble] = {"w1" -> 1/2, "Rc" -> Automatic, "RcFactor" -> 50, "M" -> 48, "MaxTurns" -> 6, "Tol" -> 10^-27, "W0" -> 1, "WMax" -> 4,
   "LineW0" -> 1/4, "MaxPanels" -> 800, "MinWidth" -> 10^-10, "Waypoints" -> {}, "EllPath" -> None};
E6TThimble[cd_, spec_, OptionsPattern[]] := Module[{p = cd["prec"], T0 = AbsoluteTime[], env, w1, Rc, tol, pieces = {}, errEst = 0, nodes = 0,
    solves = 0, its = 0, nP = 0, ok = True, fail = "", scale = None, stCur = None, inner = None, tail, loc, legs, wps, B, rho0, Pprev, runLeg, firstStart,
    maxP = OptionValue["MaxPanels"], minW = OptionValue["MinWidth"], mode = spec["mode"], Rmax},
   withP[p,
    w1 = SetPrecision[OptionValue["w1"], p]; tol = OptionValue["Tol"];
    env = <|"a" -> spec["a"], "h" -> SetPrecision[spec["h"], p], "E" -> Exp[I SetPrecision[spec["phi"], p]], "Lb" -> SetPrecision[spec["Lb"], p],
      "ellb" -> SetPrecision[spec["ellb"], p]|>;
    If[OptionValue["EllPath"] =!= None,
     env["E"] = With[{d1 = SetPrecision[First[OptionValue["EllPath"]], p] - env["ellb"]}, env["Lb"] d1/Abs[env["Lb"] d1]]];
    If[mode === "crit",
     loc = E6TLocal[cd, spec["a"], spec["xb"]];
     env = Join[env, <|"xb" -> SetPrecision[spec["xb"], p], "q" -> SetPrecision[spec["q"], p], "V" -> loc["V"], "X2" -> loc["X2"]|>]];
    If[mode === "far", inner = Append[spec["seed"], "ell" -> env["ellb"] + Log[spec["seed"]["L"]/env["Lb"]]]];
    firstStart[] := If[mode === "crit", <|"kind" -> "crit", "st" -> None|>, <|"kind" -> "reg", "st" -> inner|>];
    (* one leg, adaptive panel widths: accepted panels grow by 3/2 up to wmax, rejected ones are halved *)
    runLeg[name_, Lf_, dLf_, q0_, q1_, w0_, wmax_, first_] := Module[{qa = SetPrecision[q0, p], qb, wd = SetPrecision[w0, p], res, stSt, Ileg = 0, np = 0},
      While[ok && qa < q1,
       qb = Min[qa + wd, q1];
       stSt = If[first && qa == q0, firstStart[], <|"kind" -> "reg", "st" -> stCur|>];
       res = evalPanel[cd, Lf, dLf, qa, qb, stSt, env]; nP++; np++;
       solves += res["nsolve"]; its += res["nit"]; nodes += 41;
       If[! res["ok"], ok = False; fail = name <> "-panel: " <> res["fail"]; Break[]];
       If[first && qa == q0 && mode === "far", inner = res["stFirst"]];
       If[scale === None, scale = Abs[res["I24"]]];
       If[Abs[res["I16"] - res["I24"]] <= tol scale || qb - qa < minW,
        If[qb - qa < minW, fail = fail <> " " <> name <> "-panel width floor;"];
        Ileg += res["I24"]; errEst += Abs[res["I16"] - res["I24"]]; stCur = res["st"]; qa = qb; wd = Min[3 wd/2, wmax],
        wd = wd/2];
       If[nP > maxP, ok = False; fail = "too many panels"]];
      AppendTo[pieces, {name, np, Ileg}]];
    If[OptionValue["EllPath"] === None,
     (* the w-leg *)
     runLeg["w", Function[q, env["Lb"] + q^2 env["E"]], Function[q, 2 q env["E"]], 0, w1, w1, w1, True];
     wps = SetPrecision[OptionValue["Waypoints"], p]; Pprev = env["Lb"] + w1^2 env["E"];
     Do[With[{P0 = Pprev, P1 = wp}, If[ok, runLeg["line", Function[q, P0 + q (P1 - P0)], Function[q, P1 - P0], 0, 1, OptionValue["LineW0"], 1/2, False]]];
      rho0 = Abs[wp - Pprev]/4; Pprev = wp, {wp, wps}];
     B = If[wps === {}, env["Lb"], Last[wps] - rho0 env["E"]];
     Rmax = Lookup[spec, "Rmax", None];
     Rc = Which[OptionValue["Rc"] =!= Automatic, SetPrecision[OptionValue["Rc"], p], Rmax =!= None, SetPrecision[OptionValue["RcFactor"] Rmax + Abs[B], p], True, SetPrecision[100, p]];
     If[ok, With[{BB = B}, runLeg["ray", Function[q, BB + Exp[q] env["E"]], Function[q, Exp[q] env["E"]], If[wps === {}, 2 Log[w1], Log[rho0]], Log[Rc],
         OptionValue["W0"], OptionValue["WMax"], False]]],
     (* THE PATH IN THE ell = log Lambda PLANE: the w-leg in the Lambda-direction of the first edge (E = Lb d1/|Lb d1|, set above), then
        straight segments in ell (Lambda = e^{ell}) through the vertices; the last vertex is ell_c (|e^{ell_c}| above all critical values) *)
     Module[{vs = SetPrecision[OptionValue["EllPath"], p], ellA},
      runLeg["w", Function[q, env["Lb"] + q^2 env["E"]], Function[q, 2 q env["E"]], 0, w1, w1, w1, True];
      ellA = env["ellb"] + Log[(env["Lb"] + w1^2 env["E"])/env["Lb"]];
      Do[With[{e0 = ellA, e1 = v}, If[ok, runLeg["ell", Function[q, Exp[e0 + q (e1 - e0)]], Function[q, Exp[e0 + q (e1 - e0)] (e1 - e0)], 0, 1,
           Min[OptionValue["LineW0"], 3/2/Abs[e1 - e0]], 1/2, False]]]; ellA = v, {v, vs}];
      Rc = Abs[Exp[Last[vs]]]]];
    (* the tail *)
    If[ok,
     tail = E6TTail[cd, stCur, spec["a"], stCur["ell"], env["h"], OptionValue["M"], OptionValue["MaxTurns"]];
     solves += tail["nsolve"]; its += tail["nit"];
     If[! tail["ok"], ok = False; fail = "tail: " <> tail["fail"]],
     tail = <|"value" -> Indeterminate|>];
    <|"T" -> If[ok, Total[pieces[[All, 3]]] + tail["value"], Indeterminate], "pieces" -> pieces, "Itail" -> tail["value"], "tail" -> tail, "nodes" -> nodes,
     "solves" -> solves, "newtonIts" -> its, "panels" -> nP, "time" -> AbsoluteTime[] - T0, "ok" -> ok, "fail" -> fail,
     "errEst" -> errEst, "scale" -> scale, "Rc" -> Rc, "Lc" -> If[ok, stCur["L"], None], "stEnd" -> stCur|>]];

(* ------------------------------ the critical points at one t, and their tracking in t ------------------------------ *)
(* all seven critical values from the discriminant polynomial on |Lambda| = R0, and for each a wall point: approach from 0 to
   Lc + (dmin/10) i e^{i arg Lc}, try the six roots with the smallest |e^{beta.x'} - 1| in the wall Newton, keep the one whose value is Lc *)
Options[E6TCritPoints] = {"N0" -> 32, "ThetaS" -> Pi/2 + 1/10};
E6TCritPoints[cd_, R0_, OptionsPattern[]] := Module[{p = cd["prec"], st0, stc, dp, rts, out},
   withP[p,
    st0 = E6TFibre[cd, 0, cd["x"]];
    stc = E6TCont[cd, st0, SetPrecision[R0, p] Exp[I SetPrecision[OptionValue["ThetaS"], p]]]["st"];
    dp = E6TDeltaPoly[cd, R0, OptionValue["N0"], stc];
    rts = dp["roots"];
    out = Table[Module[{dmin = Min[Abs[Delete[rts, jj] - rts[[jj]]]], Lc = rts[[jj]], Ln, c, cands, found = None, w},
       Ln = Lc + (dmin/10) I Exp[I Arg[Lc]];
       c = E6TCont[cd, st0, Ln];
       If[c["ok"],
        cands = E6TWallCandidates[c["st"]["x"], 6];
        Do[w = E6TWall[cd, cand[[1]], cand[[2]], c["st"]["x"]];
         If[TrueQ[w["ok"]] && Abs[w["Lb"] - Lc] < 10^-(p/4) Max[1, Abs[Lc]], found = <|"Lc" -> w["Lb"], "a" -> cand[[1]], "m" -> cand[[2]], "x" -> w["x"], "dmin" -> dmin|>; Break[]], {cand, cands}]];
       found], {jj, Length[rts]}];
    <|"delta" -> dp, "crit" -> out|>]];

(* tracking of wall points {<|a, m, x|>} in t from t0 through the sample times, adaptive steps: linear predictor from the last two accepted
   points, a step accepted when every wall Newton converges (<= 12 iterations) and deviates from its predictor by <= Ratio times the
   predicted displacement (first step: <= FirstDev); returns every accepted step {t, xs, Ls} *)
Options[E6TTrack] = {"dt0" -> 1/5000, "dtMax" -> 1/50, "Grow" -> 3/2, "MaxSteps" -> 4000, "Ratio" -> 1/5, "FirstDev" -> 1/20, "TimeLimit" -> 3000};
E6TTrack[dd_, prec_, t0_, crits_, tSamples_, OptionsPattern[]] := Module[{t = t0, dt = OptionValue["dt0"], xs, xsPrev = None, tPrev = None, steps = {}, targets,
    n = Length[crits], cd, tn, preds, res, good, nsteps = 0, nrej = 0, ok = True, fail = "", Tst = AbsoluteTime[]},
   xs = SetPrecision[#["x"] & /@ crits, prec];
   targets = Sort[Select[tSamples, # > t0 &]];
   AppendTo[steps, {t0, xs, Table[E6TLambdaOf[E6TCurveData[t0, dd, prec], xs[[j]]], {j, n}]}];
   While[targets =!= {} && ok,
    tn = Min[t + dt, First[targets]];
    cd = E6TCurveData[tn, dd, prec];
    preds = If[xsPrev === None, xs, withP[prec, xs + (xs - xsPrev) SetPrecision[(tn - t)/(t - tPrev), prec]]];
    res = Table[E6TWall[cd, crits[[j]]["a"], crits[[j]]["m"], preds[[j]]], {j, n}];
    good = AllTrue[res, TrueQ[#["ok"]] && #["it"] <= 12 &] &&
      If[xsPrev === None, Max[Table[Max[Abs[res[[j]]["x"] - xs[[j]]]], {j, n}]] <= OptionValue["FirstDev"],
       And @@ Table[Max[Abs[res[[j]]["x"] - preds[[j]]]] <= OptionValue["Ratio"] Max[Abs[preds[[j]] - xs[[j]]]] + 10^-(prec/3), {j, n}]];
    nsteps++;
    If[good,
     xsPrev = xs; tPrev = t; xs = #["x"] & /@ res; t = tn; AppendTo[steps, {t, xs, #["Lb"] & /@ res}];
     If[t == First[targets], targets = Rest[targets]]; dt = Min[OptionValue["Grow"] dt, OptionValue["dtMax"]],
     nrej++; dt = dt/2; If[dt < 10^-12, ok = False; fail = "dt underflow at t = " <> ToString[N[t]]]];
    If[nsteps > OptionValue["MaxSteps"], ok = False; fail = "too many steps"];
    If[AbsoluteTime[] - Tst > OptionValue["TimeLimit"], ok = False; fail = "time limit"]];
   <|"ok" -> ok, "fail" -> fail, "steps" -> steps, "nsteps" -> nsteps, "nrej" -> nrej, "time" -> AbsoluteTime[] - Tst|>];

E6TTail[cd_, st0_, a_, ellc_, h_, M_, maxTurns_] := Module[{p = cd["prec"], st = st0, R, th0, g, gp0, n = None, A = None, nsolve = 0, nit = 0, ok = True,
    fail = "", c, turn, m, N0, hm, D, val, negMax, pk},
   withP[p,
    R = Abs[st0["L"]]; th0 = Arg[st0["L"]];
    g = {a . st0["x"]}; gp0 = a . st0["v"];
    Do[
     Do[c = E6TCont[cd, st, R Exp[I (th0 + 2 Pi ((turn - 1) M + m)/M)]]; nsolve += c["nsolve"]; nit += c["nit"];
      If[! c["ok"], ok = False; fail = "circle continuation: " <> c["fail"]; Break[]]; st = c["st"]; AppendTo[g, a . st["x"]], {m, 1, M}];
     If[! ok, Break[]];
     (* returned: the derivative d<alpha,X'>/dLambda equals the initial one, and the increment is 2 pi i turn A with 6 A an integer *)
     With[{Ar = (Last[g] - First[g])/(2 Pi I turn)},
      If[Abs[a . st["v"] - gp0] <= 10^-(p/3) Abs[gp0] && Abs[6 Ar - Round[Re[6 Ar]]] < 10^-(p/3), n = turn; A = Round[Re[6 Ar]]/6; Break[]]],
     {turn, 1, maxTurns}];
    If[ok && n === None, ok = False; fail = "no return within " <> ToString[maxTurns] <> " turns"];
    If[ok,
     N0 = n M; hm = Table[g[[k + 1]] - A (ellc + 2 Pi I k/M), {k, 0, N0 - 1}];
     D = Table[Sum[hm[[k + 1]] Exp[2 Pi I j k/N0], {k, 0, N0 - 1}]/N0, {j, 0, N0 - 1}];
     negMax = Max[Abs[D[[Floor[N0/2] + 2 ;; N0]]]];                    (* the frequencies of positive powers of Lambda^{1/n}: must vanish *)
     pk = Table[Abs[D[[j + 1]]], {j, {1, Floor[N0/8], Floor[N0/4], Floor[N0/2]}}];
     val = Exp[h ellc] (-A/h + Sum[(j/n) D[[j + 1]]/(h - j/n), {j, 1, Floor[N0/2]}]),
     val = Indeterminate];
    <|"value" -> val, "ok" -> ok, "fail" -> fail, "n" -> n, "A" -> A, "negMax" -> If[ok, negMax, None], "Dsample" -> If[ok, pk, None],
     "D" -> If[ok, D, None], "R" -> R, "nsolve" -> nsolve, "nit" -> nit, "stEnd" -> st|>]];

(* ------------------------------ the homotopy class of the path: a taut string in the ell = log Lambda plane ------------------------------ *)
(* In the ell-plane Lambda = 0 is at Re ell = -infinity and Lambda^h = e^{h ell} is single valued; the obstacles are the lifts ell_j + 2 pi i n
   of the critical values. The class of the path from ell_b to the obstacle-free region Re ell > log max|Lambda_j| is represented by the
   taut string from ell_b through bend obstacles to a far end ef: bends = {{id, side}..}, side = +1 when the obstacle lies to the left of
   the directed string (which then turns left around it); pos = <|id -> position|> (ids are strings). One step of the evolution: an obstacle
   that crosses an edge (sign change of the cross product, the crossing point inside the edge, positions interpolated linearly) is
   inserted as a bend on the side it came from; a bend whose turn changes sign is released. *)
tautVerts[bends_, pos_, eb_, ef_] := Join[{eb}, If[bends === {}, {}, pos[#] & /@ bends[[All, 1]]], {ef}];
cross2[u_, v_] := Im[Conjugate[u] v];
E6TTautStep[bends0_, posOld_, posNew_, ebOld_, ebNew_, efOld_, efNew_] := Module[{bends = bends0, events = {}, vO, vN, ins = {}, changed, ids = Keys[posNew], v},
   vO = tautVerts[bends, posOld, ebOld, efOld]; vN = tautVerts[bends, posNew, ebNew, efNew];
   Do[Module[{A0 = vO[[e]], B0 = vO[[e + 1]], A1 = vN[[e]], B1 = vN[[e + 1]], endIds},
      endIds = {If[e > 1, bends[[e - 1, 1]], None], If[e <= Length[bends], bends[[e, 1]], None]};
      Do[If[! MemberQ[endIds, id],
        Module[{o0 = posOld[id], o1 = posNew[id], c0, c1, tau, A, B, o, lam},
         c0 = cross2[B0 - A0, o0 - A0]; c1 = cross2[B1 - A1, o1 - A1];
         If[c0 != 0 && Sign[c0] != Sign[c1],
          tau = c0/(c0 - c1); A = A0 + tau (A1 - A0); B = B0 + tau (B1 - B0); o = o0 + tau (o1 - o0);
          lam = Re[Conjugate[B - A] (o - A)]/Abs[B - A]^2;
          If[0 < lam < 1, AppendTo[ins, {e, lam, id, Sign[c0]}]]]]], {id, ids}]], {e, Length[vO] - 1}];
   ins = SortBy[ins, {-#[[1]], -#[[2]]} &];
   Do[bends = Insert[bends, {in[[3]], in[[4]]}, in[[1]]]; AppendTo[events, {"insert", in[[3]], in[[4]]}], {in, ins}];
   changed = True;
   While[changed, changed = False;
    v = tautVerts[bends, posNew, ebNew, efNew];
    Do[With[{turn = cross2[v[[k + 1]] - v[[k]], v[[k + 2]] - v[[k + 1]]]},
      If[Sign[turn] == -bends[[k, 2]], AppendTo[events, {"release", bends[[k, 1]], bends[[k, 2]]}]; bends = Delete[bends, k]; changed = True; Break[]]],
     {k, Length[bends]}]];
   {bends, events}];
(* an integration polyline in the class of the taut string: each bend obstacle o is passed at distance delta on the side away from it
   (three points: the normals of the incoming and outgoing edges and their bisector); delta = min(dMax, a quarter of the distance from a
   bend obstacle to any other obstacle, a quarter of the distance from any other obstacle to the string) *)
E6TTautPolyline[bends_, pos_, eb_, ef_, dMax_] := Module[{v = tautVerts[bends, pos, eb, ef], bIds = If[bends === {}, {}, bends[[All, 1]]], others, dlt, segDist, pts = {}},
   segDist[o_, A_, B_] := Module[{lam = Clip[Re[Conjugate[B - A] (o - A)]/Abs[B - A]^2, {0, 1}]}, Abs[A + lam (B - A) - o]];
   others = Values[KeyDrop[pos, bIds]];
   dlt = Min[dMax,
     If[bIds === {}, Infinity, Min[Table[Min[Abs[Values[KeyDrop[pos, {b}]] - pos[b]]], {b, bIds}]]/4],
     If[others === {}, Infinity, Min[Table[segDist[o, v[[e]], v[[e + 1]]], {o, others}, {e, Length[v] - 1}]]/4]];
   Do[Module[{P = v[[k]], o = v[[k + 1]], Q = v[[k + 2]], s = bends[[k, 2]], din, dout, nrm, um},
      din = (o - P)/Abs[o - P]; dout = (Q - o)/Abs[Q - o]; nrm = -I s;
      um = nrm din + nrm dout; um = If[Abs[um] < 10^-6, din, um/Abs[um]];
      pts = Join[pts, {o + dlt nrm din, o + dlt um, o + dlt nrm dout}]], {k, Length[bends]}];
   <|"verts" -> Append[pts, ef], "delta" -> dlt, "taut" -> v|>];

(* ------------------------------ the discriminant along the family ------------------------------ *)
E6TDelta[xp_, prec_] := withP[prec, Module[{x = SetPrecision[xp, prec]}, Times @@ Table[Exp[b . x] + Exp[-b . x] - 2, {b, E6TData["posRoots"]}]]];
E6TDeltaPoly[cd_, R0_, N0_, st0_] := Module[{p = cd["prec"], st = st0, th0, vals, c, ok = True, fail = "", coef, top, rts, Lsym},
   withP[p,
    th0 = Arg[st0["L"]]; vals = {E6TDelta[st0["x"], p]};
    Do[c = E6TCont[cd, st, R0 Exp[I (th0 + 2 Pi m/N0)]]; If[! c["ok"], ok = False; fail = c["fail"]; Break[]]; st = c["st"];
     If[m < N0, AppendTo[vals, E6TDelta[st["x"], p]]], {m, 1, N0}];
    If[! ok, Return[<|"ok" -> False, "fail" -> fail|>]];
    coef = Table[Sum[vals[[m + 1]] Exp[-2 Pi I k m/N0], {m, 0, N0 - 1}]/N0 Exp[-I k th0]/R0^k, {k, 0, N0 - 1}];
    top = Max[Table[Abs[coef[[k + 1]]] R0^k, {k, 0, 7}]];
    rts = Lsym /. NSolve[Sum[coef[[k + 1]] Lsym^k, {k, 0, 7}] == 0, Lsym, WorkingPrecision -> p];
    <|"ok" -> True, "coef" -> coef, "deg7tail" -> Max[Table[Abs[coef[[k + 1]]] R0^k, {k, 8, N0 - 1}]]/top, "roots" -> rts, "stEnd" -> st,
     "closure" -> Abs[E6TDelta[st["x"], p] - vals[[1]]]/Abs[vals[[1]]]|>]];

(* ------------------------------ helpers ------------------------------ *)
E6TCurveP[cd_, mu_, L_] := withP[cd["prec"], Module[{m = SetPrecision[mu, cd["prec"]], LL = SetPrecision[L, cd["prec"]], pa, pb, pc, cf},
    cf = E6TData["q1f"] @@ cd["Yx"];
    pa = m^9 (m^3 - 1)^3; pb = m^3 Sum[cf[[k + 1]] m^k, {k, 0, Length[cf] - 1}];
    pc = Times @@ (Exp[E6TData["G1"] . cd["x"]] - m);
    {pa LL^2 + pb LL + pc, Abs[pa LL^2] + Abs[pb LL] + Abs[pc]}]];
E6TMatch[xp_, mu_] := Module[{d = Abs[Exp[E6TData["G1"] . xp] - mu]/Abs[mu], o},
   o = Ordering[d]; {o[[1]], d[[o[[1]]]], d[[o[[1]]]]/d[[o[[2]]]]}];
E6TWallCandidates[xp_, n_] := Module[{rs = E6TData["posRoots"], z, m, o},
   m = Round[Im[rs . xp]/(2 Pi)]; z = Abs[rs . xp - 2 Pi I m]; o = Ordering[z];
   Table[{rs[[o[[i]]]], m[[o[[i]]]], z[[o[[i]]]]}, {i, n}]];

E6TPartB[k_, h_, dd_, prec_] := Module[{Gf, P0, dP, MN, dR, iotaB = E6TData["iotaB"]},
   Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
   P0 = Exp[I Pi h k] Gf[-h, 0]/6;
   dP[c_] := h Exp[I Pi (h - 1) k] Sum[tt[[2]] Exp[I Pi tt[[1]] k/6] Gf[1 - h, tt[[1]]/6], {tt, iotaB[[c]]}]/6;
   MN = E6TData["Mmat"]; dR = E6TData["fw"] . dd;
   N[{P0, Sum[(MN . dR)[[c]] dP[c], {c, 6}]}, prec]];

End[];
EndPackage[];
