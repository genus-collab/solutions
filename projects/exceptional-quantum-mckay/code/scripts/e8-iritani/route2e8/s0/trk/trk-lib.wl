(* trk-lib.wl : E8S0/trk (agent trk, Stage 0 of the E8 Iritani form).  The E8 analogue of the character layer of
   PROJECT/work/route2e7/track7/track7-lib.wl, on top of the project's E8 tools (read only):
     PROJECT/work/roots/chars/e8torus.wl      E8Chars / E8CharsJac: u and du/dz by the power sums (TrFund formulas of E8Char.nb)
     PROJECT/work/roots/rev/verdict/cf-eval.wl cfEval: the cancellation-free evaluation (exterior-power recursion)
   CONVENTIONS (Section 15 of main_E_backup.tex, ssec:E8defs and ssec:E8curve):
     u_1..u_8 = the fundamental characters of dimensions 3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250
     (chain u_1..u_7, u_8 on the trivalent node u_3; u_3 is the marked node of the shift u_3 -> u_3 - Lambda, eq:E8P);
     x_k = <alpha_k, X> (x-coordinates, as track7); z_j = <omega_j, X> (the coordinates of e8torus.wl: e^{<w, X>} = e^{w . z}
     for a weight w in Dynkin labels); x = Cart . z, z = Cart^-1 . x;
     xi: x(xi) = -2 pi i marks/120, marks = (2,4,6,5,4,3,2,3);  u(xi) = (1,3,0,3,-3,3,-2,-2) (eq:E8cfpt);
     the path X(t) = xi + t d with d = (1,1,1,2,3,4,5,6) in x-coordinates: PROVISIONAL (the E7-style choice, as the brief says;
     lr delivers the real one).
   THE FAMILY (eq:E8P, lem:E8disc): F_X = {X' : u_i(X') = u_i(X), i != 3}, Lambda = u_3(X) - u_3(X'); the critical points of
   Lambda on F_X are the points X' on walls <beta, X'> in 2 pi i Z; D(Lambda; X) := prod_{beta in R} (1 - e^{<beta, X'(Lambda)>})
   = P_0(1; u(X) - Lambda e_3) = P(1, Lambda; u(X)), a polynomial of degree 9 in Lambda (lem:E8disc), leading coefficient A_9(1),
   |A_9(1)| = 2^2 3^3 5^5 = 337500 (eq:E8A9 at mu = 1).  ASCII only. *)

trkProj = Global`pkgVProj;
trkT0 = AbsoluteTime[];
Global`pkgGet[trkProj <> "/work/roots/chars/e8torus.wl"];                 (* runs E8Init[]: reads roots/Weights*.dat (read only) *)
Global`pkgGet[trkProj <> "/work/roots/rev/verdict/cf-eval.wl"]; cfInfo = CFload[];
gd8 = Global`pkgGet[trkProj <> "/scripts/data/e8/e8-group-data.m"];
{Cart8, marks8, cfpt8, LW8, Mm8, Minv8, wch8, irrNames8, dims8, chi8} = {"Cart", "marks", "cfpt", "LW", "Mmat", "Minv", "wch", "irrNames", "dims", "chi"} /. gd8;
Cinv8 = Inverse[Cart8];
w120 = Exp[2 Pi I/120]; toC8[e_] := (e /. w -> w120);
xiX8 = -2 Pi I marks8/120;                                      (* x-coordinates of xi *)
dd8 = {1, 1, 1, 2, 3, 4, 5, 6};                                 (* PROVISIONAL direction, x-coordinates *)
zOfX[x_] := Cinv8 . x;
xOfZ[z_] := Cart8 . z;
zPath[t_, p_] := SetPrecision[N[Cinv8 . (xiX8 + t dd8), p + 10], p];
others8 = {1, 2, 4, 5, 6, 7, 8};
rootsDL = CF$R;                                                 (* the 240 roots in Dynkin labels (Weights248.dat order) *)
rootCoordsOf[wv_] := wv . Cinv8;                                (* root coordinates c of a weight w = c . Cart *)
posRootsDL = Select[rootsDL, AllTrue[rootCoordsOf[#], # >= 0 &] &];
lam08 = Table[irrNames8[[a]] -> 2 chi8[[a, 2]]/dims8[[a]], {a, 9}];   (* Lambda0 = 2 chi_a(-1)/dim_a *)

(* ---- the two evaluators: {u, du/dz} at fixed precision p ---- *)
evalTF[z_, p_] := E8CharsJac[z, p];
evalCF[z_, p_] := cfEval[z, p, True];
uTF[z_, p_] := E8Chars[z, p];
uCF[z_, p_] := First[cfEval[z, p, False]];

(* ---- the cancellation scale of the TrFund route (the recipe of lr-common.wl LRScale: the same polynomials with every term
        replaced by its modulus), at p digits ---- *)
(* the precision bounds are relaxed first, so that the scale can be evaluated at p digits from inside a fixed-precision block of higher precision *)
scaleU[z_, p_: 20] := Block[{$MinPrecision = 0}, Block[{$MaxPrecision = Infinity}, Block[{$MinPrecision = p, $MaxPrecision = p}, Module[{zz = SetPrecision[z, p], er, vals},
    er = Abs[Exp[E8Torus`Private`rootsM . zz]];
    vals = Join[er, ConstantArray[0, E8Torus`Private`nAll - 240]];
    Do[vals[[rd[[1]]]] = vals[[rd[[2]]]] vals[[rd[[3]]]], {rd, E8Torus`Private`roundsT}];
    E8Torus`Private`fAbsFun @@ Join[E8Torus`Private`m0["248"] + Total /@ NestList[# er &, er, 4],
      {E8Torus`Private`m0["3875"] + E8Torus`Private`tM38 . vals[[E8Torus`Private`tIdx38]],
       E8Torus`Private`m0["3875"] + E8Torus`Private`tM38 . (vals[[E8Torus`Private`tIdx38]]^2),
       E8Torus`Private`m0["147250"] + E8Torus`Private`tM147 . vals[[E8Torus`Private`tIdx147]]}]]]]];
(* digits lost by cancellation in the TrFund route: log10(scale_i/|u_i|), from a 30-digit evaluation *)
(* |u| from the cancellation-free route (the TrFund value at 30 digits is noise once the cancellation exceeds 30 digits: trk-m1 run 1) *)
cancelDigits[z_] := Module[{s = scaleU[z, 30], u = uCF[SetPrecision[z, 30], 30]}, N[Log[10, Abs[s]/Abs[u]], 6]];

(* the Weyl denominator: prod over the 240 roots of (1 - e^{<beta, X>}) = P_0(1; u(X)) (eq:E8red at mu = 1) *)
weylDen[z_, p_] := Block[{$MinPrecision = p, $MaxPrecision = p}, Times @@ (1 - Exp[rootsDL . SetPrecision[z, p]])];
weylDenHalf[z_, p_] := Block[{$MinPrecision = p, $MaxPrecision = p}, Module[{zz = SetPrecision[z, p]}, Times @@ (Exp[posRootsDL . zz/2] - Exp[-posRootsDL . zz/2])]];

(* ---- truncated power series in Lambda (lists of coefficients, orders 0..nn) ---- *)
mulT[a_, b_, nn_] := Table[Sum[a[[k + 1]] b[[n - k + 1]], {k, 0, n}], {n, 0, nn}];
(* the eight characters from the eight power-sum series A = {a1..a5 (over the 240 roots, k = 1..5), b1, b2 (3875, k = 1, 2), c1 (147250)},
   the block totals WITHOUT the zero-weight constants (8, 35, 370 added here); the E8Char.nb formulas written out (E8TrFundFormulas) *)
uSer8[A_, nn_] := Module[{m = mulT[#1, #2, nn] &, one = UnitVector[nn + 1, 1], a1, a2, a3, a4, a5, b1, b2, c1, a11, a111, a1111, a11111, a22, a23, a12, a13, a14, a112, a113, a1112, a122, b11, b1a1},
   {a1, a2, a3, a4, a5} = (# + 8 one) & /@ A[[1 ;; 5]]; b1 = A[[6]] + 35 one; b2 = A[[7]] + 35 one; c1 = A[[8]] + 370 one;
   a11 = m[a1, a1]; a111 = m[a11, a1]; a1111 = m[a11, a11]; a11111 = m[a1111, a1]; a22 = m[a2, a2]; a23 = m[a2, a3];
   a12 = m[a1, a2]; a13 = m[a1, a3]; a14 = m[a1, a4]; a112 = m[a11, a2]; a113 = m[a11, a3]; a1112 = m[a111, a2]; a122 = m[a1, a22];
   b11 = m[b1, b1]; b1a1 = m[b1, a1];
   {b1,
    b1 + (b11 - b2)/2 - b1a1 + c1,
    (-20 a1111 + a11111 + 120 a111 - 10 a1112 - 20 a23 - 240 a11 + 60 a112 + 20 a113 + 120 a1 - 120 a12 + 15 a122 - 40 a13 - 30 a14 + 24 a5)/120,
    (-12 a111 + a1111 + 36 a11 - 6 a112 - 24 a1 + 12 a12 + 8 a13 - 12 a2 + 3 a22 - 6 a4)/24,
    (-6 a11 + a111 + 6 a1 - 3 a12 + 2 a3)/6,
    (-2 a1 + a11 - a2)/2,
    a1,
    c1}];
(* the blocks of exponentials: {weights (Dynkin labels), k, multiplicities} *)
blk8 = {{CF$R, 1, 1}, {CF$R, 2, 1}, {CF$R, 3, 1}, {CF$R, 4, 1}, {CF$R, 5, 1}, {CF$W38, 1, CF$M38}, {CF$W38, 2, CF$M38}, {CF$W147, 1, CF$M147}};
blkTot[b_, v_] := If[blk8[[b, 3]] === 1, Total[v], blk8[[b, 3]] . v];
(* D(Lambda; X) by the Taylor series of X'(Lambda) at Lambda = 0 (orders 0..nn), u(X'(Lambda)) = u(X) - sgn Lambda e_3 (sgn = +1: the
   convention of eq:E8P); the exponential series e^{k w . z'(Lambda)} by the recursion n E_n = sum_{m=1}^n m S_m E_{n-m}, S_m = k w . z_m;
   z_n = J^-1 (-R_n - delta_{n1} sgn e_3) with J = du/dz at X (E8CharsJac) and R_n the order-n coefficient of u with z_n = 0.
   which = "all": the product over the 240 roots (W-invariant: a polynomial of degree 9); "pos": over the 120 positive roots only (control).
   Returns {coefficient list of D (orders 0..nn), {z_1..z_nn}, the series of u(X'(Lambda)) recomputed from the final totals}. *)
discSeries8[z_, p_, nn_, sgn_: 1, which_: "all"] := Block[{$MinPrecision = p, $MaxPrecision = p},
   Module[{zz = SetPrecision[z, p], S0, Eb, J, zs = {}, Sn = {}, rb, A, R, zn, idxD, fac, nb = Length[blk8]},
    S0 = Table[blk8[[b, 2]] (blk8[[b, 1]] . zz), {b, nb}];
    Eb = Table[{Exp[S0[[b]]]}, {b, nb}];
    J = evalTF[zz, p][[2]];
    Do[
     rb = Table[If[n == 1, 0 Eb[[b, 1]], Sum[m Sn[[m]][[b]] Eb[[b, n - m + 1]], {m, 1, n - 1}]/n], {b, nb}];
     A = Table[Append[Table[blkTot[b, Eb[[b, j]]], {j, 1, n}], blkTot[b, rb[[b]]]], {b, nb}];
     R = uSer8[A, n][[All, n + 1]];
     zn = LinearSolve[J, -R - If[n == 1, sgn UnitVector[8, 3], 0]];
     AppendTo[zs, zn]; AppendTo[Sn, Table[blk8[[b, 2]] (blk8[[b, 1]] . zn), {b, nb}]];
     Do[AppendTo[Eb[[b]], rb[[b]] + Sn[[n]][[b]] Eb[[b, 1]]], {b, nb}], {n, 1, nn}];
    idxD = If[which === "all", Range[240], Flatten[Position[rootsDL, Alternatives @@ posRootsDL, {1}]]];
    fac = Fold[mulT[#1, #2, nn] &, UnitVector[nn + 1, 1], Table[Join[{1 - Eb[[1, 1, j]]}, -Table[Eb[[1, n + 1, j]], {n, 1, nn}]], {j, idxD}]];
    {fac, zs, uSer8[Table[Table[blkTot[b, Eb[[b, j]]], {j, 1, nn + 1}], {b, nb}], nn]}]];
polishRoot[cs_, u0_, p_] := Block[{$MinPrecision = p, $MaxPrecision = p}, Module[{u = SetPrecision[u0, p], f, fp, it = 0, du = 1},
    While[it < 80 && Abs[du] > 10^-(p - 10) Abs[u], f = Fold[#1 u + #2 &, 0, Reverse[cs]]; fp = Fold[#1 u + #2 &, 0, Reverse[Table[k cs[[k + 1]], {k, 1, Length[cs] - 1}]]];
     du = f/fp; u = u - du; it++]; u]];
polyRootsCs[cs_, p_] := Module[{L, sol}, sol = NSolve[Sum[cs[[k + 1]] L^k, {k, 0, Length[cs] - 1}] == 0, L, WorkingPrecision -> p]; polishRoot[cs, #, p] & /@ (L /. sol)];
discRoots[z_, p_] := Module[{cs = discSeries8[z, p, 9][[1]]}, {polyRootsCs[cs, p], cs}];

(* ---- the wall Newton: u_i(z') = ub_i (i != 3), beta . z' = 2 pi i m (beta in Dynkin labels); rows divided by the cancellation scale.
        Returns {z', u = ub_3 - u_3(z'), iterations, last |dz|, status} ---- *)
wallNewton8[ub_, b_, m_, z0_, p_, maxIt_: 14, guard_: 10^4, ev_: evalTF] := Block[{$MinPrecision = p, $MaxPrecision = p},
   Module[{z = SetPrecision[z0, p], ubp = SetPrecision[ub, p], YJ, F, JJ, dz, it = 0, nd = 1, ndPrev = Infinity, status = "maxit", bb = SetPrecision[b, p], sc, scl},
    scl = scaleU[z0, 20];
    sc = Table[Max[SetPrecision[scl[[i]], p], Abs[ubp[[i]]], 1], {i, others8}];
    While[it < maxIt,
     YJ = ev[z, p];
     F = Append[(YJ[[1, others8]] - ubp[[others8]])/sc, bb . z - 2 Pi I m];
     JJ = Append[YJ[[2, others8]]/sc, bb];
     dz = Quiet[Check[LinearSolve[JJ, -F], $Failed]];
     If[dz === $Failed || ! VectorQ[dz, NumericQ], status = "singular"; Break[]];
     nd = Max[Abs[dz]]; If[nd > 1/2, dz = dz (1/2)/nd];
     z = z + dz; it++;
     If[Max[Abs[Re[z]]] > guard, status = "overflow"; Break[]];
     If[nd < 10^-(p - 15), status = "ok"; Break[]];
     If[it >= 3 && nd > ndPrev/8 && nd < 10^-(p/2), status = "ok-noise"; Break[]];
     ndPrev = nd];
    If[status === "maxit" && nd < 10^-(p/2), status = "ok-noise"];
    {z, ubp[[3]] - ev[z, p][[1, 3]], it, nd, status}]];
wallNewton8TC[args__] := TimeConstrained[wallNewton8[args], 240, {$Failed, $Failed, 0, 1, "timeout"}];

(* ---- the point Newton on the family at fixed Lambda: u(z') = ub - L e_3; returns {z', its, |dz|, status, dz'/dLambda} ---- *)
famNewton8[ub_, L_, z0_, p_, maxIt_: 8, ev_: evalTF] := Block[{$MinPrecision = p, $MaxPrecision = p},
   Module[{z = SetPrecision[z0, p], ubp = SetPrecision[ub, p], Lp = SetPrecision[L, p], YJ, F, JJ, dz, it = 0, nd = 1, ndPrev = Infinity, status = "maxit", tg, scl, tgt, sc},
    tgt = ubp - Lp UnitVector[8, 3];
    scl = scaleU[z0, 20]; sc = Table[Max[SetPrecision[scl[[i]], p], Abs[tgt[[i]]], 1], {i, 8}];
    While[it < maxIt,
     YJ = ev[z, p]; F = (YJ[[1]] - tgt)/sc; JJ = YJ[[2]]/sc;
     dz = Quiet[Check[LinearSolve[JJ, -F], $Failed]];
     If[dz === $Failed || ! VectorQ[dz, NumericQ], status = "singular"; Break[]];
     nd = Max[Abs[dz]]; If[nd > 1/4, status = "bigstep"; Break[]];
     z = z + dz; it++;
     If[nd < 10^-(p - 15), status = "ok"; Break[]];
     If[it >= 3 && nd > ndPrev/8 && nd < 10^-(p/3), status = "ok-noise"; Break[]];
     ndPrev = nd];
    If[status === "maxit" && nd < 10^-(p/3), status = "ok-noise"];
    YJ = ev[z, p]; tg = Quiet[Check[LinearSolve[YJ[[2]]/sc, -UnitVector[8, 3]/sc], $Failed]];
    {z, it, nd, status, tg}]];
(* ---- the segment lift (track7-lib segLift): continuation of X'(Lambda) along [0, uT] from X' = X, then the nearest wall and the wall
        Newton there; returns {z' (critical point), beta (positive root, Dynkin labels), m, u, info} or {$Failed, reason} ---- *)
segLift8[zb_, ub_, uT_, p_, rmin_, delta_: 10^-12, ev_: evalTF] := Block[{$MinPrecision = p, $MaxPrecision = p},
   Module[{z, s, sNew, tg, r, zPred, nstep = 0, nrej = 0, dists, ord, b, m, wn, s0, ok, done = False, sEnd = 1 - delta, dsig = 1/4, nsolve = 0},
    s0 = Min[1/4, 10^-4 rmin/Abs[uT]];
    r = famNewton8[ub, s0 uT, zb, p, 16, ev]; nsolve++; If[! MemberQ[{"ok", "ok-noise"}, r[[4]]], Return[{$Failed, "start " <> r[[4]]}]];
    z = r[[1]]; tg = r[[5]]; s = s0;
    While[! done && nstep < 4000 && nrej < 200,
     sNew = If[s < 1/2, Min[s Exp[dsig], 1/2], Min[s + dsig (1 - s), sEnd]];
     zPred = z + (sNew - s) uT tg;
     r = famNewton8[ub, sNew uT, zPred, p, 16, ev]; nsolve++;
     ok = MemberQ[{"ok", "ok-noise"}, r[[4]]] && Max[Abs[r[[1]] - zPred]] < 1/20 && r[[5]] =!= $Failed;
     If[ok, z = r[[1]]; tg = r[[5]]; s = sNew; nstep++; If[Max[Abs[r[[1]] - zPred]] < 1/400, dsig = Min[1.5 dsig, If[s < 1/2, 1, 1/2]]]; If[s >= sEnd, done = True],
      nrej++; dsig = dsig/2]];
    If[! done, Return[{$Failed, "segment continuation stopped at s = " <> ToString[N[s, 6]]}]];
    dists = Table[Module[{v = bb . z}, Abs[v - 2 Pi I Round[Im[v]/(2 Pi)]]], {bb, posRootsDL}];
    ord = Ordering[dists];
    b = posRootsDL[[ord[[1]]]]; m = Round[Im[b . z]/(2 Pi)];
    wn = wallNewton8TC[ub, b, m, z, p, 14, 10^4, ev];
    {wn[[1]], b, m, wn[[2]], {"steps" -> nstep, "rejections" -> nrej, "famSolves" -> nsolve, "wallDist" -> dists[[ord[[1]]]], "nextDist" -> dists[[ord[[2]]]],
      "wallNewton" -> wn[[3 ;; 5]], "uRel" -> Abs[wn[[2]]/uT - 1]}}]];

(* ---- helpers ---- *)
sf[x_] := StringReplace[ToString[N[x, 6], InputForm], RegularExpression["`[0-9.]*"] -> ""];
res[x_] := If[x == 0, If[Accuracy[x] === Infinity, 10^-1000, 10^-Accuracy[x]], Abs[x]];
SetAttributes[timeIt, HoldFirst];
timeIt[expr_, reps_: 3] := First[AbsoluteTiming[Do[expr, {reps}]]]/reps;
Print["  [trk-lib] loaded in ", Round[AbsoluteTime[] - trkT0, 0.1], " s: E8Info ", Normal[E8Info], ";  cf tables ", Normal[cfInfo], ";  ", Length[posRootsDL], " positive roots"];
