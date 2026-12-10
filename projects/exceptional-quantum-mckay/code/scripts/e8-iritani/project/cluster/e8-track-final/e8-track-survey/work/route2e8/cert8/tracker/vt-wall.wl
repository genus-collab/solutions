(* ::Package:: *)
(* vt-wall.wl -- the wall system of a critical point, RANK-GENERIC (E6, E7, E8: only the group data differ).

   SETTING (project conventions): roots/weights in root coordinates; x_j = <alpha_j, X>; <c, X> = c . x.  Base point
   X(t) = xi + t d with x-coordinates x(t) = 2 pi i qxi + t dd (qxi rational; for E6 qxi = -marks/24).  Y_i = sum over the W-orbit of
   the fundamental weight omega_i of e^{<c, X>}.  The family F_X = {X' : Y_i(X') = Y_i(X), i != nu}; Lambda = Y_nu(X) - Y_nu(X').
   A critical point with label b lies on the wall a_b . x' = 2 pi i m_b; its critical value is u_b = Y_nu(X) - Y_nu(x'_b).
   WALL SYSTEM  F(x') = ( Y_i(x') - Y_i(X), i != nu ;  a . x' - 2 pi i m ),   J = ( dY_i/dx', i != nu ; a ).
   Exponents: e^{c . x'} = prod_j z_j^(den c_j), z_j = e^{x'_j/den}, den = common denominator of the weight coordinates.

   RIGOROUS POINT KRAWCZYK (VTWKrawczyk): for a point t (exact, or a ball) and an approximate solution xt (exact rationals),
   B = polydisc(xt, delta).  With J(B) enclosing the Jacobian over B (entries: J(xt) plus sum_c |c_k| |e_c| (e^{eta_c} - 1),
   eta_c = sum_j |c_j| delta_j), C an (arbitrary) approximate inverse of J(xt):
        K = xt - C F(xt) + (I - C J(B)) (B - xt).
   If |K_i - xt_i| < delta_i for all i (certified upper bounds), there is exactly one solution in B, and it lies in the polydisc
   of radii kappa_i = the computed bounds (Krawczyk / Rump; the polydisc is convex, the entrywise disc enclosures contain the
   convex hull of J(B), so the mean-value inclusion holds; the strict inclusion gives uniqueness).  The critical value is then
   enclosed by  Y_nu(X(t)) - Y_nu(xt) + D(0, sum_{c in orbit nu} |e_c| (e^{eta'_c} - 1)),  eta'_c = sum_j |c_j| kappa_j.
   All arithmetic: VTArith (exact rationals + our own rounding); e^{c . xt} as products of the six e^{xt_j/den} (fgv vectors). *)

If[! MemberQ[$Packages, "VTArith`"], Global`pkgGet[DirectoryName[$InputFileName] <> "vt-arith.wl"]];

BeginPackage["VTWall`", {"VTArith`"}];
VTWInit::usage = "VTWInit[<|Cart, qxi, dd, nu, labels -> {name..}, walls -> {{a, m}..}|>] sets up the group data (orbits, exponent matrices, the cyclotomic coefficients of Y_i(X(t))). Returns VTW.";
VTW::usage = "VTW: the association set by VTWInit.";
VTWxBase::usage = "VTWxBase[t, p] = x(t) (bignum, precision p)."; VTWY::usage = "VTWY[x, p] = {Y, dY} (bignum)."; VTWYdt::usage = "VTWYdt[t, p] = {Y(X(t)), dY(X(t))/dt} (bignum)";
VTWNewton::usage = "VTWNewton[t, b, x0, p, opts] = <|x, u, ok, its, dx|>: Newton on the wall system of label index b at t (bignum, precision p).";
VTWTangent::usage = "VTWTangent[t, b, x, p] = dx'/dt on the solution curve.";
VTWCont::usage = "VTWCont[t1, t2, b, x1, p, opts] continues the solution of label b from t1 to t2 (complex) with tangent predictor and step control. Returns <|x, u, ok, steps|>.";
VTWYBaseBalls::usage = "VTWYBaseBalls[tBall] = list of balls of Y_i(X(t)) for t in the ball (rigorous; via e^{t/den} and the cyclotomic coefficients).";
VTWKrawczyk::usage = "VTWKrawczyk[tBall, b, xt, YbBalls, opts] = <|ok, u -> ball of the critical value, kappa -> radii, delta, contraction|> (rigorous).";
VTWMonomials::usage = "VTWMonomials[xt] = fgv of the e^{c . xt} for all orbit weights (rigorous).";

Begin["`Private`"];

VTWInit[gd_Association] := Module[{cart = gd["Cart"], fw, orbs, omat, segs, den, ints, sizes, ends, dd = gd["dd"], qxi = gd["qxi"], nu = gd["nu"], MM, Acoef, rngs},
   fw = Inverse[cart];
   orbs = Table[orbitOf[fw[[i]], cart], {i, Length[cart]}];
   sizes = Length /@ orbs; ends = Accumulate[sizes]; segs = Transpose[{ends - sizes + 1, ends}];
   omat = Join @@ orbs;
   den = LCM @@ Denominator[Flatten[omat]];
   ints = den omat;                                            (* integer exponent vectors *)
   (* Y_i(X(t)) = sum_M A_{i,M} q^M, q = e^{t/den}, M = den c . dd, A = sum of e^{2 pi i c . qxi} *)
   MM = den (omat . dd);
   Acoef = Table[Module[{idx = Range @@ segs[[i]], grp},
      grp = GroupBy[Transpose[{MM[[idx]], omat[[idx]] . qxi}], First -> Last];
      KeySort[Map[Function[qs, Tally[Mod[qs, 1]]], grp]]], {i, Length[cart]}];     (* M -> {{phase q, multiplicity}..} *)
   VTW = <|"Cart" -> cart, "fw" -> fw, "orbs" -> orbs, "omat" -> omat, "segs" -> segs, "den" -> den, "ints" -> ints, "dd" -> dd, "qxi" -> qxi, "nu" -> nu,
     "labels" -> gd["labels"], "walls" -> gd["walls"], "MM" -> MM, "Acoef" -> Acoef, "rank" -> Length[cart], "cache" -> <||>,
     "kmin" -> Table[Min[ints[[All, j]]], {j, Length[cart]}], "kmax" -> Table[Max[ints[[All, j]]], {j, Length[cart]}],
     "absInts" -> Abs[ints]|>;
   VTW];
orbitOf[v0_, cart_] := FixedPoint[Union[#, Flatten[Table[(# - (cart . #)[[i]] UnitVector[Length[cart], i]) & /@ #, {i, Length[cart]}], 1]] &, {v0}];

(* ------------------------------ bignum (non-rigorous) ------------------------------ *)
SetAttributes[withP, HoldRest];
withP[p_, body_] := Block[{$MinPrecision = p, $MaxPrecision = p}, body];
omatN[p_] := omatN[p] = N[VTW["omat"], p];
orbsN[p_] := orbsN[p] = N[VTW["orbs"], p];
VTWxBase[t_, p_] := SetPrecision[2 Pi I VTW["qxi"] + t VTW["dd"], p];
VTWY[x_, p_] := withP[p, Module[{e = Exp[omatN[p] . x], sg = VTW["segs"], ob = orbsN[p]},
    {Table[Total[e[[sg[[i, 1]] ;; sg[[i, 2]]]]], {i, Length[sg]}], Table[e[[sg[[i, 1]] ;; sg[[i, 2]]]] . ob[[i]], {i, Length[sg]}]}]];
VTWYdt[t_, p_] := withP[p, Module[{x = VTWxBase[t, p], e, sg = VTW["segs"], cdd},
    e = Exp[omatN[p] . x]; cdd = N[VTW["omat"] . VTW["dd"], p];
    {Table[Total[e[[sg[[i, 1]] ;; sg[[i, 2]]]]], {i, Length[sg]}], Table[Total[(e cdd)[[sg[[i, 1]] ;; sg[[i, 2]]]]], {i, Length[sg]}]}]];
sysFJ[x_, Yb_, b_, p_] := Module[{nu = VTW["nu"], a = VTW["walls"][[b, 1]], m = VTW["walls"][[b, 2]], Y, dY},
   {Y, dY} = VTWY[x, p];
   {Append[Delete[Y - Yb, nu], a . x - 2 Pi I m], Append[Delete[dY, nu], a], Y}];
Options[VTWNewton] = {"ItMax" -> 30, "StepCap" -> 1/2};
VTWNewton[t_, b_, x0_, p_, OptionsPattern[]] := withP[p, Module[{x = SetPrecision[x0, p], Yb = VTWYdt[t, p][[1]], F, J, Y, dx, it = 0, nd = Infinity, ok = False},
    While[it < OptionValue["ItMax"],
     {F, J, Y} = sysFJ[x, Yb, b, p];
     dx = Quiet[Check[LinearSolve[J, -F], $Failed]];
     If[dx === $Failed, Break[]];
     it++; nd = Max[Abs[dx]];
     If[nd > OptionValue["StepCap"], dx = dx OptionValue["StepCap"]/nd];
     x = x + dx;
     If[nd < 10^(-p/2 - 2), ok = True; Break[]]];
    If[ok, (* one more step to reach full precision *) {F, J, Y} = sysFJ[x, Yb, b, p]; x = x + LinearSolve[J, -F]; Y = VTWY[x, p][[1]]];
    <|"x" -> x, "u" -> If[ok, Yb[[VTW["nu"]]] - Y[[VTW["nu"]]], None], "ok" -> ok, "its" -> it, "dx" -> nd|>]];
VTWTangent[t_, b_, x_, p_] := withP[p, Module[{nu = VTW["nu"], a = VTW["walls"][[b, 1]], Yt, dY},
    Yt = VTWYdt[t, p]; dY = VTWY[x, p][[2]];
    LinearSolve[Append[Delete[dY, nu], a], Append[Delete[Yt[[2]], nu], 0]]]];
Options[VTWCont] = {"MaxSteps" -> 2000, "h0" -> 1/100, "Ratio" -> 1/20};
VTWCont[t1_, t2_, b_, x1_, p_, OptionsPattern[]] := Module[{t = t1, x = x1, h, steps = 0, r, v, pred, dev, ok = True, total = t2 - t1, done = 0},
   h = Min[OptionValue["h0"], 1];                                    (* fraction of the remaining path *)
   While[done < 1 && steps < OptionValue["MaxSteps"],
    Module[{hh = Min[h, 1 - done], tn},
     tn = t1 + (done + hh) total;
     v = VTWTangent[t, b, x, p]; pred = x + v (tn - t);
     r = VTWNewton[tn, b, pred, p, "ItMax" -> 8];
     dev = If[TrueQ[r["ok"]], Max[Abs[r["x"] - pred]], Infinity];
     If[TrueQ[r["ok"]] && r["its"] <= 6 && dev <= OptionValue["Ratio"] Max[Abs[v (tn - t)]] + 10^(-p/2),
      x = r["x"]; t = tn; done = done + hh; h = Min[2 hh, 1]; steps++,
      h = hh/2; If[h < 10^-8, ok = False; Break[]]]]];
   If[done < 1, ok = False];
   r = VTWNewton[t2, b, x, p];
   <|"x" -> r["x"], "u" -> r["u"], "ok" -> ok && TrueQ[r["ok"]], "steps" -> steps|>];

(* ------------------------------ rigorous ------------------------------ *)
(* balls of the cyclotomic coefficients A_{i,M} (cached) *)
aBalls[] := Lookup[VTW["cache"], "A" <> ToString[$VTBits], Module[{res},
    res = Table[Map[Function[lst, Fold[bAdd, {0, 0}, bScale[bCis2Pi[#[[1]]], #[[2]]] & /@ lst]], VTW["Acoef"][[i]]], {i, VTW["rank"]}];
    VTW["cache"]["A" <> ToString[$VTBits]] = res; res]];
VTWYBaseBalls[tb_] := Module[{A = aBalls[], q, qi, Ms, Mmax, Mmin, pw = <||>},
   q = bExp[bScale[tb, 1/VTW["den"]]]; qi = bExp[bScale[tb, -1/VTW["den"]]];
   Ms = Union[Flatten[Keys /@ A]]; Mmax = Max[Ms]; Mmin = Min[Ms];
   pw[0] = {1, 0};
   Do[pw[k] = bMul[pw[k - 1], q], {k, 1, Mmax}]; Do[pw[k] = bMul[pw[k + 1], qi], {k, -1, Mmin, -1}];
   Table[Fold[bAdd, {0, 0}, KeyValueMap[bMul[#2, pw[#1]] &, A[[i]]]], {i, VTW["rank"]}]];
(* e^{c . xt} for all orbit weights c, as an fgv: z_j = e^{xt_j/den}, powers, products *)
VTWMonomials[xt_] := Module[{r = VTW["rank"], den = VTW["den"], ints = VTW["ints"], z, zi, tab, cols, v},
   z = Table[bExp[{xt[[j]]/den, 0}], {j, r}]; zi = Table[bExp[{-xt[[j]]/den, 0}], {j, r}];
   tab = Table[Module[{t = <|0 -> {1, 0}|>}, Do[t[k] = bMul[t[k - 1], z[[j]]], {k, 1, VTW["kmax"][[j]]}];
      Do[t[k] = bMul[t[k + 1], zi[[j]]], {k, -1, VTW["kmin"][[j]], -1}]; t], {j, r}];
   (* convert each (short) power table to an fgv once, then gather by index *)
   cols = Table[Module[{ks = Range[VTW["kmin"][[j]], VTW["kmax"][[j]]], tv},
      tv = fgvFromBalls[tab[[j]] /@ ks];
      fgvPart[tv, ints[[All, j]] - VTW["kmin"][[j]] + 1]], {j, r}];
   v = cols[[1]]; Do[v = fgvMul[v, cols[[j]]], {j, 2, r}];
   v];
(* e^x - 1 <= x (1 + x) for 0 <= x <= 1/2; larger x via expUpR *)
em1Up[x_] := If[x <= 1/2, x (1 + x), expUpR[x] - 1];
Options[VTWKrawczyk] = {"Delta" -> Automatic, "Grow" -> 64};
VTWKrawczyk[tb_, b_, xt_, Yb_, OptionsPattern[]] := Module[{r = VTW["rank"], nu = VTW["nu"], a = VTW["walls"][[b, 1]], m = VTW["walls"][[b, 2]], den = VTW["den"],
    segs = VTW["segs"], ints = VTW["ints"], e, Yx, dYx, Fb, Jc, C, CF, absE, delta, eta, g, rad, JB, M, kappa, ok, Ynu, unu, contr, pi = bPi[], rows},
   e = VTWMonomials[xt];
   absE = fgvAbsList[e] + e[[4]];                                   (* exact upper bounds of |e_c| *)
   rows = Delete[Range[r], nu];
   Yx = Table[fgvTotal[fgvTake[e, segs[[i]]]], {i, r}];
   dYx = Table[bScale[fgvDotInt[ints[[segs[[i, 1]] ;; segs[[i, 2]], k]], fgvTake[e, segs[[i]]]], 1/den], {i, r}, {k, r}];
   Fb = Append[Table[bSub[Yx[[i]], Yb[[i]]], {i, rows}], bSub[{a . xt, 0}, bScale[pi, 2 I m]]];
   Jc = Append[dYx[[rows]], bOf /@ a];
   (* approximate inverse from the centres (any matrix is allowed) *)
   C = Module[{Jn = N[Map[#[[1]] &, Jc, {2}], 60], Ci}, Ci = Inverse[Jn]; Map[Function[z, bRound[{SetPrecision[z, Infinity], 0}][[1]]], Ci, {2}]];
   (* exact linear combinations with exact coefficients, one rounding per entry: centre sum_j C_ij c_j, radius sum_j |C_ij| r_j *)
   CF = Table[bRound[{C[[i]] . Fb[[All, 1]], (Abs[Re[C[[i]]]] + Abs[Im[C[[i]]]]) . Fb[[All, 2]]}], {i, r}];
   delta = If[OptionValue["Delta"] === Automatic, Table[rUp[OptionValue["Grow"] bAbsUp[CF[[i]]] + 2^(-$VTBits + 40) (1 + Abs[Re[xt[[i]]]] + Abs[Im[xt[[i]]]])], {i, r}], OptionValue["Delta"]];
   (* Jacobian over B: extra radius sum_c |c_k| |e_c| (e^{eta_c} - 1) *)
   eta = (VTW["absInts"] . delta)/den;
   g = em1Up /@ eta;
   JB = Table[Module[{idx = Range @@ segs[[i]]}, Table[{Jc0 = dYx[[i, k]]; Jc0[[1]], rUp[Jc0[[2]] + (VTW["absInts"][[idx, k]]/den) . (absE[[idx]] g[[idx]])]}, {k, r}]], {i, rows}];
   JB = Append[JB, bOf /@ a];
   (* M = I - C J(B) *)
   M = Table[bRound[{If[i == j, 1, 0] - C[[i]] . JB[[All, j, 1]], (Abs[Re[C[[i]]]] + Abs[Im[C[[i]]]]) . JB[[All, j, 2]]}], {i, r}, {j, r}];
   kappa = Table[rUp[bAbsUp[CF[[i]]] + Sum[bAbsUp[M[[i, j]]] delta[[j]], {j, r}]], {i, r}];
   contr = Max[Table[Sum[bAbsUp[M[[i, j]]] delta[[j]], {j, r}]/delta[[i]], {i, r}]];
   ok = And @@ Table[kappa[[i]] < delta[[i]], {i, r}];
   If[! ok, Return[<|"ok" -> False, "kappa" -> N[kappa], "delta" -> N[delta], "contraction" -> N[contr], "CF" -> N[bAbsUp /@ CF]|>]];
   (* the critical value: u = Y_nu(X) - Y_nu(xs), xs the solution, in the polydisc (xt, kappa) *)
   Module[{idx = Range @@ segs[[nu]], etak, extra},
    etak = (VTW["absInts"][[idx]] . kappa)/den;
    extra = (absE[[idx]]) . (em1Up /@ etak);
    Ynu = {Yx[[nu, 1]], rUp[Yx[[nu, 2]] + extra]};
    unu = bSub[Yb[[nu]], Ynu]];
   <|"ok" -> True, "u" -> unu, "kappa" -> kappa, "delta" -> delta, "contraction" -> N[contr], "x" -> xt|>];

End[];
EndPackage[];
