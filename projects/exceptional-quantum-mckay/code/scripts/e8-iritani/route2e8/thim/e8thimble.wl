(* [pkg] location block b8169082, line 1 of 2 (the archived source's work/ location block) was removed by the packer: Global`TCWork and Global`TCProj are set by the package header above *)
(* [pkg] location block b8169082, line 2 of 2 was removed by the packer *)
(* e8thimble.wl -- E8 Iritani form, Part A (plan row S1.7, role thim, day 0, 9 Oct 2026): the Lambda-plane thimble integrator for the E8 curve,
   ported from work/route2e7/thim7/e7thimble.wl (E7, 5 Oct 2026) to the E8 characters.  ASCII only.  Names start with e8t.

   THE MODEL (Section 15, eq:E8P; lem:E8disc).  x = x-coordinates of a torus point X, x_k = <alpha_k, X>; a weight with ROOT coordinates c pairs
   as <c, X> = c . x (E8 is unimodular, so every weight has integer root coordinates).  The family F_X = {X' : u_i(X') = u_i(X), i != 3};
   the curve is its image under X' -> (mu, Lambda) = (e^{<beta, X'>}, u_3(X) - u_3(X')) for the 240 roots beta.  u = F(S) with the eight power
   sums S = {a_1..a_5, b_1, b_2, c_1}: a_k = 8 + sum_roots e^{k beta}, b_k = 35 + 7 sum_roots e^{k beta} + sum_{W omega_1} e^{k w},
   c_1 = 370 + 111 sum_roots e^{beta} + 29 sum_{W omega_1} e^{w} + 6 sum_{W omega_6} e^{w} + sum_{W omega_8} e^{w}  (the weight systems of the
   248, 3875, 147250, regenerated from scripts/data/e8/e8-orbits.m by the shared module work/route2e8/coef/e8weights.wl, decision D7), and F the
   E8Char.nb formulas (work/roots/chars/e8torus.wl, E8TrFundFormulas; transcribed below and checked at x = 0 against the dimensions and at xi
   against eq:E8cfpt).  The 26400 nonzero weights' exponentials are obtained from the 240 root exponentials by one multiplication each (every
   nonzero weight is a root plus an earlier weight: a breadth-first table built at load and checked).  du = gradF(S) . dS/dx (8 x 8);
   d^2u[V, V] = gradF . d^2S[V, V] + (dS.V) . HessF(S) . (dS.V) (the 8 x 8 x 8 Hessian of F, symbolic once).  Base point X(t) = xi + t d,
   x(xi) = -2 pi i marks/120, d = (2,1,1,2,1,1,1,3) (decision D1).  Row scaling: every equation divided by its CANCELLATION SCALE (the
   formulas with absolute coefficients at the absolute power sums, computed in machine/20-digit arithmetic from Re x), at least |ub_i| and 1.

   THE THIMBLE of a critical point X'_b (on the wall <a, X'> = 2 pi i m, critical value Lb) along the direction e^{i phi}:
     I = int_{w = 0}^{infinity} Lambda^h d<a, X'(w)>/dw dw,   Lambda = Lb + w^2 e^{i phi},
   on the branch X'(w) fixed by <a, X'(w)> - 2 pi i m = q w + O(w^2) (q^2 = e^{i phi}/c2; the other branch gives -I); Lambda^h = e^{h ell},
   ell continued along the path from ellb.
   NORMALISATION (derived; the E7 analogue was /24 with K = 12): on the family line X' = X'_k + phi v at t = 0 (op F2: <v, v> = 30 = K,
   Lambda = Lambda_0 cosh(30 phi) up to the shift), <a, X'> - 2 pi i m = <a, v> phi and Lambda = +-2 cosh(30 phi), so the ONE-BRANCH thimble
   of a wall a with <a, v> = dim(b) > 0 is  T[b](0) = (dim/30) e^{i pi h k0} int_0^inf (2 cosh y)^h dy = dim(b) e^{i pi h k0(b)} G(-h, 0)/60,
   with G(s, b) = Gamma((s+b)/2) Gamma((s-b)/2)/(2 Gamma(s)) (int_0^inf (2 cosh y)^h dy = G(-h, 0)/2), k0 = 0 over +2 and 1 over -2.  Part B's
   ray periods (e8lg-rays.wls) are Pi_m(0) = e^{i pi h m} G(-h, 0)/30: the whole ray is two branches and the sum rule
   sum m_beta sign<beta,v> dim b(beta) = 2 (op F7) gives Pi = 2 x the dim-1 one-branch value; e8thim-prep.wls checks R(q)^-1 Pi(0) = T(0)
   for all nine labels to 1e-40 (and that /30 for T fails).  So "/30" is the normalisation of Pi; T carries /60.
   TAIL CONSTANTS (derived for the Coxeter number 30; E7: 24 A an integer, up to 12 turns).  As Lambda -> infinity the 240 mu-roots of
   P(mu, Lambda; u) tend to the roots of A_9(mu) = -mu^106 V(mu): 106 go to 0, 106 to infinity, 28 to the vertical lines; on the family line
   mu_beta = zeta^(-m_beta) e^{<beta, v> phi} and Lambda ~ e^{30 phi}, so the branches through 0 / infinity have mu ~ Lambda^{-+k/30},
   k = |<beta, v>| in {1..6} with 30, 30, 20, 15, 6, 5 branches (op F4: the census of <beta, v>).  HYPOTHESIS (stated, not derived here;
   review round 1, MINOR 6): the exponents k/30 and these branch counts, read off at t = 0, are those of the Newton polygon of P(mu, Lambda; u)
   at Lambda = infinity for every u = u(X(t)) used here (a coefficient vanishing at u(xi) but not at t > 0 could change the polygon).  Every
   integral checks its consequences below: the return test and the derived values; a failure is loud.  Hence along a thimble's end
   g = <a, X'(Lambda)> = A log Lambda + c + sum_j D_j Lambda^{-j/n} with 30 A an integer, |30 A| <= 6 (A = 0 on a vertical line), and the
   Puiseux cycle length n <= the number of branches of that exponent <= 30.  The return test is therefore: the derivative <a, dX'/dLambda>
   returns and 30 A is an integer of modulus <= 6, within at most MaxTurns = 30 turns (E7 needed up to 12 = its maximal cycle; for E8 label 1
   on C_30 needs 30).  (e8tTail computes A = Round[30 Ar]/30, so "30 A an integer" holds by construction once the return test passed.)
   THE DERIVED VALUES (e8tTailDerived, checked by every driver): for the thimble of a wall a with <a, v> = k at its line point (|k| = dim of
   the label) the end lies on a branch mu_a ~ Lambda^(k/30) (on the family line <a, X'> = k phi and Lambda ~ e^{30 phi}), so A = k/30, the
   cycle length n is a multiple of 30/gcd(|k|, 30) (n A an integer) and n <= the number of branches with exponent |k|/30:
   label 1: n = 30; 2, 2': 15 or 30; 3, 3': 10 or 20; 4, 4': 15; 5: 6; 6: 5 (measured: label 5 n = 6, A = 1/6; label 6 n = 5, A = 1/5).
   BRANCH OF q (e8tBranchCert, review round 1, MAJOR 1): the thimble is taken on the branch q -> k/30 as t -> 0; at the task's t the branch is
   followed down in t to the first-order regime (see e8tBranchCert).
   QUADRATURE, TAIL, CLASS: as e7thimble.wl (GL16 vs GL24 panels; the analytic Puiseux tail after n turns on |Lambda| = Rc by the DFT of the
   M samples per turn; the taut string in the ell = log Lambda plane for tracked classes).
   PANEL-LEVEL CHECKPOINT (risk R1, decision D11): with the option "Checkpoint" -> file, the integration state (the leg, the panel start and
   width, the partial sums of the legs, the error estimate, the counters, the current fibre point, and in the tail the samples of the
   finished turns and the current circle point) is written to the file after every accepted panel once "CheckpointEvery" seconds (default
   60) have passed since the last write, at the end of every leg, and after every tail turn (atomic: file.tmp, then rename; the previous
   copy kept as file.old until the new one is in place).  A later call with the same file resumes from it if its key (name, precision,
   options, library version) matches and its spec agrees with the new one to 10^-(p/3); otherwise it is ignored (printed).  "StopAfterPanels"
   -> n stops an invocation after n panels with the checkpoint written (for the TEST mode of the bundles; the checkpoint is written BEFORE
   the run is marked stopped, in the legs and in the tail, so that the next call resumes).  THE PRECISION GUARD ACROSS A RESUME (v4, review
   round 1, MAJOR 3): the largest loss to cancellation is e8tMaxLoss (this kernel's evaluations) and e8tMaxLossCkpt (the maxima saved in the
   checkpoints this kernel resumed from); e8tLossMax[] = the larger, is saved in every checkpoint ("maxLoss") and is what the drivers' guard
   (at most prec - 35 digits lost) tests, so the evaluations made before an interruption stay covered.
   All arithmetic at a FIXED precision p (Block[{$MinPrecision = p, $MaxPrecision = p}, ...]); every Newton iteration capped, every loop
   guarded. *)

If[! TrueQ[e8wOK] && ! ValueQ[e8wW], Global`pkgGet[Global`TCWork <> "/route2e8/coef/e8weights.wl"]];
e8tVersion = "e8thimble v4 (10 Oct 2026)";   (* v4: the loss maximum in the checkpoint, the tail-stop order, e8tBranchCert, e8tTailDerived (review round 1) *)
SetAttributes[e8tWithP, HoldRest];
e8tWithP[p_, body_] := Block[{$MinPrecision = p, $MaxPrecision = p}, body];
SetAttributes[e8tFree, HoldAll];
e8tFree[body_] := Block[{$MinPrecision = 0}, Block[{$MaxPrecision = Infinity}, body]];

(* ------------------------------ group data and the input ------------------------------ *)
e8tGD = Global`pkgGet[Global`TCProj <> "/scripts/data/e8/e8-group-data.m"];
{e8tCart, e8tMarks, e8tIrr, e8tDims, e8tCfpt, e8tUDims} = {"Cart", "marks", "irrNames", "dims", "cfpt", "uDims"} /. e8tGD;
e8tZeta = Exp[2 Pi I/120];
e8tToC[e_] := e /. s_Symbol /; SymbolName[s] === "w" :> e8tZeta;
e8tWch = e8tToC["wch" /. e8tGD]; e8tMm = e8tToC["Mmat" /. e8tGD]; e8tLW = e8tToC["LW" /. e8tGD];
e8tCinv = Inverse[e8tCart];
e8tXi = -2 Pi I e8tMarks/120;
e8tOthers = {1, 2, 4, 5, 6, 7, 8};
e8tIn = Global`pkgGet[Global`TCWork <> "/route2e8/thim/data/e8thim-input.m"];
e8tDD = e8tIn["d"];
e8tVX = e8tIn["vx"];
e8tDim[lab_] := e8tDims[[First[Flatten[Position[e8tIrr, lab]]]]];
e8tK0[lab_] := e8tIn["k0"][lab];

(* ------------------------------ the weights: roots and the three other orbits, root coordinates ------------------------------ *)
e8tR = e8wW[[1 ;; 240]]; e8tW2 = e8wW[[241 ;; 2400]]; e8tW6 = e8wW[[2401 ;; 9120]]; e8tW17 = e8wW[[9121 ;; 26400]];
e8tM38 = e8wMult[3875]; e8tM147 = e8wMult[147250];
e8tMultOK = (KeySort[e8tM38] === <|0 -> 35, 240 -> 7, 2160 -> 1|>) && (KeySort[e8tM147] === <|0 -> 370, 240 -> 111, 2160 -> 29, 6720 -> 6, 17280 -> 1|>) &&
   KeySort[e8wMult[248]] === <|0 -> 8, 240 -> 1|>;
(* breadth-first table: each nonzero non-root weight = a root + an earlier weight *)
e8tBuildRounds[] := Module[{P = 32^Range[0, 7], codes, lin, known, rem, rounds = {}, found, aIdx, cand, newPos, done},
   codes = (# + 16) . P & /@ e8wW; lin = e8tR . P;
   known = AssociationThread[codes[[1 ;; 240]], Range[240]];
   rem = Range[241, Length[e8wW]];
   While[rem =!= {},
    found = ConstantArray[0, Length[rem]]; aIdx = ConstantArray[0, Length[rem]];
    Do[cand = Lookup[known, codes[[rem]] - lin[[a]], 0];
     newPos = Flatten[Position[Unitize[cand] (1 - Unitize[found]), 1]];
     found[[newPos]] = cand[[newPos]]; aIdx[[newPos]] = a, {a, 240}];
    done = Flatten[Position[Unitize[found], 1]];
    If[done === {}, Return[$Failed]];
    AppendTo[rounds, Developer`ToPackedArray /@ {rem[[done]], aIdx[[done]], found[[done]]}];
    known = Join[known, AssociationThread[codes[[rem[[done]]]], rem[[done]]]];
    rem = Delete[rem, List /@ done]];
   rounds];
e8tRounds = e8tBuildRounds[];
e8tRoundsOK = e8tRounds =!= $Failed && Sort[Join @@ e8tRounds[[All, 1]]] === Range[241, 26400] &&
   AllTrue[e8tRounds, e8wW[[#[[1]]]] === e8wW[[#[[2]]]] + e8wW[[#[[3]]]] &] &&
   AllTrue[Range[Length[e8tRounds]], Function[r, Complement[Union[e8tRounds[[r, 2]], e8tRounds[[r, 3]]], Range[240], Join @@ e8tRounds[[1 ;; r - 1, 1]]] === {}]];

(* ------------------------------ u = F(S): the E8Char.nb formulas, gradient and Hessian in S (symbolic once) ------------------------------ *)
e8tSv = Array[e8tS, 8];
e8tFsym = Module[{a1 = e8tS[1], a2 = e8tS[2], a3 = e8tS[3], a4 = e8tS[4], a5 = e8tS[5], b1 = e8tS[6], b2 = e8tS[7], c1 = e8tS[8]},
   {b1,
    b1 + (1/2) (b1^2 - b2) - b1 a1 + c1,
    (1/120) (-20 a1^4 + a1^5 - 10 a1^3 (-12 + a2) - 20 a2 a3 + 20 a1^2 (-12 + 3 a2 + a3) + 5 a1 (24 - 24 a2 + 3 a2^2 - 8 a3 - 6 a4) + 24 a5),
    (1/24) (-12 a1^3 + a1^4 - 6 a1^2 (-6 + a2) + 4 a1 (-6 + 3 a2 + 2 a3) + 3 (-4 a2 + a2^2 - 2 a4)),
    (1/6) (-6 a1^2 + a1^3 - 3 a1 (-2 + a2) + 2 a3),
    (1/2) (-2 a1 + a1^2 - a2),
    a1,
    c1}];
e8tFF = Function[Evaluate[e8tFsym /. e8tS[i_] :> Slot[i]]];
e8tGradF = Function[Evaluate[D[e8tFsym, {e8tSv}] /. e8tS[i_] :> Slot[i]]];
e8tHessF = Function[Evaluate[D[e8tFsym, {e8tSv, 2}] /. e8tS[i_] :> Slot[i]]];
e8tFAbs = Function[Evaluate[Map[FromCoefficientRules[CoefficientRules[#, e8tSv] /. (e_ -> c_) :> (e -> Abs[c]), e8tSv] &, Expand[e8tFsym]] /. e8tS[i_] :> Slot[i]]];

(* ------------------------------ evaluation: exponentials, S, dS/dx, u, J = du/dx, the cancellation scale ------------------------------ *)
e8tNEval = 0; e8tMaxLoss = 0; e8tMaxLossCkpt = 0;
(* the precision guard's quantity: this kernel's largest loss and the largest loss saved in the checkpoints it resumed from (MAJOR 3) *)
e8tLossMax[] := Max[e8tMaxLoss, e8tMaxLossCkpt];
e8tExps[x_] := Module[{er = Exp[e8tR . x], vals},
   vals = Join[er, ConstantArray[0, 26160]];
   Do[vals[[rd[[1]]]] = vals[[rd[[2]]]] vals[[rd[[3]]]], {rd, e8tRounds}];
   vals];
(* the absolute power sums from Re x (machine precision, or 20 digits when an exponent is large) and the scale of each u_i *)
e8tScale[x_] := e8tFree[Module[{rx = N[Re[x]], ea, big, A2, A6, A17, pv},
    big = Max[Abs[e8wW . rx]] > 600;
    If[big, rx = N[Re[x], 20]];
    ea = Exp[e8wW . rx];
    A2 = ea[[241 ;; 2400]]; A6 = ea[[2401 ;; 9120]]; A17 = ea[[9121 ;; 26400]];
    pv = Join[Table[8 + Total[ea[[1 ;; 240]]^k], {k, 5}],
      {35 + 7 Total[ea[[1 ;; 240]]] + Total[A2], 35 + 7 Total[ea[[1 ;; 240]]^2] + Total[A2^2],
       370 + 111 Total[ea[[1 ;; 240]]] + 29 Total[A2] + 6 Total[A6] + Total[A17]}];
    e8tFAbs @@ pv]];
(* the transposed weight matrices (8 x n): the 8-vectors sum_w e^{w.x} w are W^T . E (twice as fast as E . W for bignum E) *)
{e8tRT, e8tW2T, e8tW6T, e8tW17T} = Developer`ToPackedArray[Transpose[#]] & /@ {e8tR, e8tW2, e8tW6, e8tW17};
e8tEval[x_, p_] := Module[{vals, er, ern, E2, E2s, E6, E17, pv, dpv, gF, u, J, sc, gR, g2, g2s, g6, g17, t},
   vals = e8tExps[x]; er = vals[[1 ;; 240]];
   ern = NestList[# er &, er, 4];
   E2 = vals[[241 ;; 2400]]; E2s = E2^2; E6 = vals[[2401 ;; 9120]]; E17 = vals[[9121 ;; 26400]];
   t = {Total[er], Total[ern[[2]]], Total[E2], Total[E2s]};
   pv = Join[{8 + t[[1]], 8 + t[[2]]}, Table[8 + Total[ern[[k]]], {k, 3, 5}],
     {35 + 7 t[[1]] + t[[3]], 35 + 7 t[[2]] + t[[4]], 370 + 111 t[[1]] + 29 t[[3]] + 6 Total[E6] + Total[E17]}];
   gR = Table[e8tRT . ern[[k]], {k, 5}]; g2 = e8tW2T . E2; g2s = e8tW2T . E2s; g6 = e8tW6T . E6; g17 = e8tW17T . E17;
   dpv = Join[Table[k gR[[k]], {k, 5}], {7 gR[[1]] + g2, 2 (7 gR[[2]] + g2s), 111 gR[[1]] + 29 g2 + 6 g6 + g17}];
   gF = e8tGradF @@ pv; u = e8tFF @@ pv; J = gF . dpv;
   sc = e8tScale[x];
   e8tNEval++;
   e8tMaxLoss = Max[e8tMaxLoss, e8tFree[Max[Log10[sc/Map[Max[#, 1] &, N[Abs[u]]]]]]];
   <|"er" -> er, "ern" -> ern, "E2" -> E2, "E2s" -> E2s, "E6" -> E6, "E17" -> E17, "pv" -> pv, "dpv" -> dpv, "gF" -> gF, "u" -> u, "J" -> J, "sc" -> sc, "x" -> x|>];
(* the second directional derivative d^2 u [V, V] at the evaluation ev *)
(* <w, V> for all 26400 weights by the breadth-first table (one addition per non-root weight) *)
e8tWV[V_] := Module[{wv = Join[e8tR . V, ConstantArray[0, 26160]]}, Do[wv[[rd[[1]]]] = wv[[rd[[2]]]] + wv[[rd[[3]]]], {rd, e8tRounds}]; wv];
e8tD2[ev_, V_] := Module[{wv2 = e8tWV[V]^2, rv2, w2v2, w6v2, w17v2, d2pv, dpvV, hF},
   rv2 = wv2[[1 ;; 240]]; w2v2 = wv2[[241 ;; 2400]]; w6v2 = wv2[[2401 ;; 9120]]; w17v2 = wv2[[9121 ;; 26400]];
   d2pv = Join[Table[k^2 Total[ev["ern"][[k]] rv2], {k, 5}],
     {7 Total[ev["er"] rv2] + Total[ev["E2"] w2v2], 4 (7 Total[ev["ern"][[2]] rv2] + Total[ev["E2s"] w2v2]),
      111 Total[ev["er"] rv2] + 29 Total[ev["E2"] w2v2] + 6 Total[ev["E6"] w6v2] + Total[ev["E17"] w17v2]}];
   dpvV = ev["dpv"] . V; hF = e8tHessF @@ ev["pv"];
   ev["gF"] . d2pv + Table[dpvV . hF[[i]] . dpvV, {i, 8}]];
e8tU[x_, p_] := e8tWithP[p, e8tEval[SetPrecision[x, p], p]["u"]];

(* ------------------------------ curve data at one t ------------------------------ *)
e8tCurveData[t_, prec_, d_: Automatic] := Module[{dd = If[d === Automatic, e8tDD, d], x, ev},
   x = SetPrecision[N[e8tXi + t dd, prec + 10], prec];
   ev = e8tWithP[prec, e8tEval[x, prec]];
   <|"t" -> t, "prec" -> prec, "d" -> dd, "x" -> x, "ub" -> ev["u"], "ubScale" -> ev["sc"]|>];
e8tLambdaOf[cd_, xp_] := e8tWithP[cd["prec"], cd["ub"][[3]] - e8tEval[SetPrecision[xp, cd["prec"]], cd["prec"]]["u"][[3]]];
e8tScaleRows[sc_, ub_, p_, L_: None] := SetPrecision[If[L === None,
    Table[Max[sc[[i]], Abs[ub[[i]]], 1], {i, e8tOthers}],
    Append[Table[Max[sc[[i]], Abs[ub[[i]]], 1], {i, e8tOthers}], Max[sc[[3]], Abs[ub[[3]]], Abs[L], 1]]], p];

(* ------------------------------ the wall Newton: u_i(x') = ub_i (i != 3), a . x' = 2 pi i m ------------------------------ *)
e8tWall[cd_, a_, m_, x0_, maxIt_: 30] := TimeConstrained[e8tWithP[cd["prec"], Module[{p = cd["prec"], x = SetPrecision[x0, cd["prec"]], ub = cd["ub"], ev, sc, F, J, dx,
     it = 0, nd = 1, ndPrev = Infinity, status = "maxit"},
     While[it < maxIt,
      ev = e8tEval[x, p]; sc = e8tScaleRows[ev["sc"], ub, p];
      F = Append[(ev["u"][[e8tOthers]] - ub[[e8tOthers]])/sc, a . x - 2 Pi I m];
      J = Append[ev["J"][[e8tOthers]]/sc, a];
      dx = Quiet[Check[LinearSolve[J, -F], $Failed]];
      If[dx === $Failed || ! VectorQ[dx, NumericQ], status = "singular"; Break[]];
      nd = Max[Abs[dx]]; If[nd > 1/2, dx = dx (1/2)/nd];
      x = x + dx; it++;
      If[Max[Abs[Re[x]]] > 10^4, status = "overflow"; Break[]];
      If[nd < 10^-(p - 15), status = "ok"; Break[]];
      If[it >= 3 && nd > ndPrev/8 && nd < 10^-(p/2), status = "ok-noise"; Break[]];
      ndPrev = nd];
     If[status === "maxit" && nd < 10^-(p/2), status = "ok-noise"];
     <|"x" -> x, "Lb" -> ub[[3]] - e8tEval[x, p]["u"][[3]], "it" -> it, "dx" -> nd, "status" -> status, "ok" -> MemberQ[{"ok", "ok-noise"}, status]|>]],
   600, <|"ok" -> False, "status" -> "timeout", "it" -> 0|>];

(* THE START OF THE WALL NEWTON NEAR A LINE POINT Xs (t small; the E8 analogue of e7tCritStart).  At Xs the roots phis (mutually orthogonal:
   5A1 over +2, 4A1 over -2, op F5) vanish; u is invariant under their reflections, so in y_g = g . (x' - Xs) it is even in each y_g and du(Xs)
   kills the coroot directions Cart.g (x-coordinates).  Local model: x' = Xs + N w + sum_g (y_g/2) Cart.g (N: a basis of the common kernel of
   the roots in phis), u(x') = u_* + du N w + sum_g c_g y_g^2, c_g = d^2u[Cart.g, Cart.g]/8.  The fibre over Lambda: du N w + sum_g c_g s_g =
   ub - Lambda e3 - u_* (s_g = y_g^2), linear in Lambda; the critical point of beta is s_beta = 0, which gives Lambda_beta to first order and
   y_g = sqrt(s_g) for the other roots (any signs: related by the reflections in the other roots, which fix the wall of beta).  The critical
   point lies at distance O(sqrt t) from Xs.  At the ray m = 0 the root beta^- is itself one of the walls (label 1): nothing changes here.
   Returns <|x0, Lpred, s, w, kappa3|>. *)
e8tCritStart[cd_, xs_, phis_, beta_] := e8tWithP[cd["prec"], Module[{p = cd["prec"], x = SetPrecision[xs, cd["prec"]], ev, Nt, gs, r = Length[phis], A, cv, Mx, s0, s1, jb, nb, Lb, sol, w, s, y, x0},
    ev = e8tEval[x, p];
    Nt = NullSpace[phis]; gs = e8tCart . # & /@ phis;
    A = ev["J"] . Transpose[Nt];
    cv = Table[e8tD2[ev, SetPrecision[g, p]]/8, {g, gs}];
    Mx = Transpose[Join[Transpose[A], cv]];
    s0 = LinearSolve[Mx, cd["ub"] - ev["u"]]; s1 = LinearSolve[Mx, UnitVector[8, 3]];
    jb = First[Flatten[Position[phis, beta | -beta, {1}]]]; nb = 8 - r + jb;
    Lb = s0[[nb]]/s1[[nb]];
    sol = s0 - Lb s1; w = sol[[1 ;; 8 - r]]; s = sol[[8 - r + 1 ;; 8]];
    y = Table[If[j == jb, 0, Sqrt[s[[j]]]], {j, r}];
    x0 = x + w . Nt + Sum[(y[[j]]/2) gs[[j]], {j, r}];
    <|"x0" -> x0, "Lpred" -> Lb, "s" -> s, "w" -> w, "kappa3" -> s1[[8 - r + 1 ;; 8]]|>]];

(* ------------------------------ Newton on the fibre: u_i(x') = ub_i (i != 3), Lambda(x') = ub_3 - u_3(x') = L ------------------------------ *)
Options[e8tFibre] = {"ItMax" -> 30, "StepCap" -> 1/2, "XBound" -> 2000, "TimeLimit" -> 120, "MaxDamp" -> 8};
e8tFibre[cd_, L_, x0_, OptionsPattern[]] := Module[{p = cd["prec"]},
   TimeConstrained[
    e8tWithP[p, e8tFibreCore[cd, SetPrecision[L, p], SetPrecision[x0, p], OptionValue["ItMax"], OptionValue["StepCap"], OptionValue["XBound"], OptionValue["MaxDamp"]]],
    OptionValue["TimeLimit"], <|"ok" -> False, "fail" -> "time", "it" -> 0, "x" -> x0, "L" -> L|>]];
e8tFibreCore[cd_, L_, x0_, itMax_, cap_, xbd_, maxDamp_] := Module[{x = x0, p = cd["prec"], ub = cd["ub"], it = 0, ev, F, J, sc, dx,
    nd = Infinity, ndPrev = Infinity, conv = False, fail = "", damp = 0, v = None, a2 = None, tolH, tolS, Q},
   (* as e7tFibre: after the converged step the point is evaluated again for v = dx'/dLambda and a2 (v2 reused the last Newton evaluation:
      16% faster, but the integrand noise rose from ~1e-55 to ~1e-32 relative (logs/basis-test-2.log); reverted in v3) *)
   tolH = 10^-(p/2); tolS = 10^-(p/3);
   While[it < itMax,
    If[! VectorQ[x, NumericQ] || Max[Abs[Re[x]]] > xbd, fail = "overflow"; Break[]];
    ev = e8tEval[x, p]; sc = e8tScaleRows[ev["sc"], ub, p, L];
    F = Append[ev["u"][[e8tOthers]] - ub[[e8tOthers]], -(ev["u"][[3]] - ub[[3]]) - L]/sc;
    J = Append[ev["J"][[e8tOthers]], -ev["J"][[3]]]/sc;
    dx = Quiet[Check[LinearSolve[J, -F], $Failed]];
    If[dx === $Failed || ! VectorQ[dx, NumericQ], fail = "singular"; Break[]];
    it++; ndPrev = nd; nd = Max[Abs[dx]];
    If[nd > cap, dx = dx cap/nd; damp++; If[damp > maxDamp, fail = "damping"; x = x + dx; Break[]]];
    x = x + dx;
    If[nd < tolH || (nd < tolS && nd > ndPrev^2 10^(p/4)), conv = True; Break[]]];
   If[! conv && fail === "", fail = "itmax"];
   If[conv,
    ev = e8tEval[x, p]; sc = e8tScaleRows[ev["sc"], ub, p, L];
    J = Append[ev["J"][[e8tOthers]], -ev["J"][[3]]]/sc;
    v = LinearSolve[J, UnitVector[8, 8]/sc];
    Q = e8tD2[ev, v]; a2 = LinearSolve[J, -Append[Q[[e8tOthers]], -Q[[3]]]/sc]];
   <|"x" -> x, "v" -> v, "a2" -> a2, "it" -> it, "ok" -> conv, "fail" -> fail, "dx" -> nd, "L" -> L|>];

(* ------------------------------ continuation along a straight segment (as e7tCont) ------------------------------ *)
Options[e8tCont] = {"Ratio" -> 1/10, "ItAccept" -> 8, "MaxSolve" -> 3000};
e8tCont[cd_, st0_, L1_, OptionsPattern[]] := Module[{p = cd["prec"], st = st0, nsolve = 0, nit = 0, nrej = 0, ok = True, fail = "",
    ratio = OptionValue["Ratio"], itAcc = OptionValue["ItAccept"], maxS = OptionValue["MaxSolve"]},
   e8tWithP[p, Module[{Lcur = SetPrecision[st0["L"], p], Lend = SetPrecision[L1, p], tgt, dL, pred, r, dev, stepN},
     tgt = Lend;
     While[Abs[Lend - Lcur] > 0,
      dL = tgt - Lcur;
      pred = st["x"] + st["v"] dL + st["a2"] dL^2/2;
      r = e8tFibre[cd, tgt, pred]; nsolve++; nit += r["it"];
      dev = If[TrueQ[r["ok"]], Max[Abs[r["x"] - pred]], Infinity]; stepN = Max[Abs[st["v"] dL]];
      If[TrueQ[r["ok"]] && r["it"] <= itAcc && dev <= ratio stepN + 10^-(p/2),
       st = r; Lcur = tgt; tgt = If[Abs[Lend - Lcur] <= 2 Abs[dL], Lend, Lcur + 2 dL],
       nrej++; tgt = Lcur + dL/2;
       If[Abs[dL] < 10^-(p/2) (1 + Abs[Lcur]), ok = False; fail = "step underflow"; Break[]]];
      If[nsolve > maxS, ok = False; fail = "too many solves"; Break[]]]]];
   <|"st" -> st, "ok" -> ok, "fail" -> fail, "nsolve" -> nsolve, "nit" -> nit, "nrej" -> nrej|>];

(* ------------------------------ the local expansion at a wall point ------------------------------ *)
(* the family through the wall point xb parametrised by z = a . (x' - xb): x' = xb + z V + z^2 X2/2 + ..., Lambda = Lb + dL1 z + c2 z^2 + ... *)
e8tLocal[cd_, a_, xb_] := e8tWithP[cd["prec"], Module[{p = cd["prec"], x = SetPrecision[xb, cd["prec"]], ev, sc, Jo, V, Q, X2},
    ev = e8tEval[x, p];
    sc = Append[e8tScaleRows[ev["sc"], cd["ub"], p], 1];
    Jo = Append[ev["J"][[e8tOthers]], a]/sc;
    V = LinearSolve[Jo, UnitVector[8, 8]];
    Q = e8tD2[ev, V];
    X2 = LinearSolve[Jo, Append[-Q[[e8tOthers]], 0]/sc];
    <|"V" -> V, "X2" -> X2, "dL1" -> -ev["J"][[3]] . V, "c2" -> -(ev["J"][[3]] . X2 + Q[[3]])/2, "cond" -> Max[Abs[V]]|>]];

(* ------------------------------ quadrature ------------------------------ *)
e8tGL[n_, prec_] := e8tGL[n, prec] = Module[{r = NIntegrate`GaussRuleData[n, prec]}, {r[[1]], r[[2]]}];
e8tPanel[cd_, Lf_, dLf_, pa_, pb_, start_, env_] := Module[{p = cd["prec"], g16, g24, nodes, st, kind, f16, f24, Ln, pn, tag, j, r, c, z, pred, ell = None,
    nsolve = 0, nit = 0, nrej = 0, ok = True, fail = "", stFirst = None, a = env["a"], h = env["h"]},
   e8tWithP[p,
    g16 = e8tGL[16, p]; g24 = e8tGL[24, p];
    nodes = SortBy[Join[Table[{pa + (pb - pa) g16[[1, i]], 16, i}, {i, 16}], Table[{pa + (pb - pa) g24[[1, i]], 24, i}, {i, 24}], {{pb, 0, 0}}], First];
    st = start["st"]; kind = start["kind"]; f16 = ConstantArray[0, 16]; f24 = ConstantArray[0, 24];
    Do[{pn, tag, j} = nd; Ln = Lf[pn];
     If[kind === "crit",
      z = env["q"] pn; pred = env["xb"] + z env["V"] + z^2 env["X2"]/2;
      r = e8tFibre[cd, Ln, pred]; nsolve++; nit += r["it"];
      If[! TrueQ[r["ok"]] || Abs[a . (r["x"] - env["xb"]) - z] > Abs[z]/10, ok = False; fail = "seed off the critical point failed"; Break[]];
      ell = env["ellb"] + Log[Ln/env["Lb"]]; st = Append[r, "ell" -> ell]; kind = "reg",
      c = e8tCont[cd, st, Ln]; nsolve += c["nsolve"]; nit += c["nit"]; nrej += c["nrej"];
      If[! c["ok"], ok = False; fail = "continuation: " <> c["fail"]; Break[]];
      ell = st["ell"] + Log[Ln/st["L"]]; st = Append[c["st"], "ell" -> ell]];
     If[stFirst === None, stFirst = st];
     Which[tag == 16, f16[[j]] = Exp[h ell] (a . st["v"]) dLf[pn], tag == 24, f24[[j]] = Exp[h ell] (a . st["v"]) dLf[pn]], {nd, nodes}];
    <|"ok" -> ok, "fail" -> fail, "I16" -> (pb - pa) g16[[2]] . f16, "I24" -> (pb - pa) g24[[2]] . f24, "st" -> st, "stFirst" -> stFirst,
     "nsolve" -> nsolve, "nit" -> nit, "nrej" -> nrej|>]];

(* ------------------------------ checkpoint files ------------------------------ *)
e8tCkWrite[file_, data_] := Module[{tmp = file <> ".tmp", old = file <> ".old"},
   Global`pkgPut[data, tmp];
   If[Global`pkgFileExistsQ[file], If[Global`pkgFileExistsQ[old], Global`pkgDeleteFile[old]]; Global`pkgRenameFile[file, old]];
   Global`pkgRenameFile[tmp, file];
   If[Global`pkgFileExistsQ[old], Global`pkgDeleteFile[old]];
   file];
e8tCkRead[file_] := Module[{d = $Failed},
   Do[If[d === $Failed && Global`pkgFileExistsQ[f], d = Quiet[Check[Global`pkgGet[f], $Failed]]; If[! AssociationQ[d], d = $Failed]], {f, {file, file <> ".old"}}];
   d];
e8tSpecClose[s1_, s2_, p_] := Module[{ks = {"Lb", "phi", "ellb", "h", "q", "xb"}},
   Keys[KeyDrop[s1, "seed"]] === Keys[KeyDrop[s2, "seed"]] && s1["mode"] === s2["mode"] && s1["a"] === s2["a"] &&
    AllTrue[Select[ks, KeyExistsQ[s1, #] &], Function[k, Max[Abs[Flatten[{N[s1[k], 30] - N[s2[k], 30]}]]] <= 10^-(p/3) Max[1, Max[Abs[Flatten[{N[s1[k], 30]}]]]]]]];

(* THE INTEGRAL I (see the header).  spec = <|Lb, a, phi, ellb, h, mode -> "crit", xb, q, Rmax|> or mode -> "far" with seed.
   Options as e7tThimble (EllPath -> ell-plane vertices for a tracked class, or None: straight ray, optional Waypoints), the E8 tail
   constants (MaxTurns 30, TailDen 30), and the checkpoint options. *)
Options[e8tThimble] = {"w1" -> 1/2, "Rc" -> Automatic, "RcFactor" -> 50, "M" -> 48, "MaxTurns" -> 30, "TailDen" -> 30, "TailMaxNum" -> 6, "Tol" -> 10^-27,
   "W0" -> 1, "WMax" -> 4, "LineW0" -> 1/4, "MaxPanels" -> 1500, "MinWidth" -> 10^-10, "Waypoints" -> {}, "EllPath" -> None, "TimeLimit" -> Infinity,
   "Checkpoint" -> None, "CheckpointEvery" -> 60, "Name" -> "thimble", "StopAfterPanels" -> Infinity, "Verbose" -> False};
e8tThimble[cd_, spec_, opts : OptionsPattern[]] := If[OptionValue["TimeLimit"] === Infinity, e8tThimbleCore[cd, spec, opts],
   TimeConstrained[e8tThimbleCore[cd, spec, opts], OptionValue["TimeLimit"], <|"ok" -> False, "fail" -> "time limit", "I" -> Indeterminate|>]];
Options[e8tThimbleCore] = Options[e8tThimble];
e8tThimbleCore[cd_, spec0_, OptionsPattern[]] := Module[{p = cd["prec"], T0 = AbsoluteTime[], spec = spec0, env, w1, tol, legs = {}, S, ckF = OptionValue["Checkpoint"],
    ckEvery = OptionValue["CheckpointEvery"], lastW = AbsoluteTime[], key, ck, loc = None, mode = spec0["mode"], Rc, B, rho0 = None, wps, Rmax, Pprev,
    resumed = False, maxP = OptionValue["MaxPanels"], minW = OptionValue["MinWidth"], stopAfter = OptionValue["StopAfterPanels"], nThis = 0, lg, qb,
    stSt, res, firstStart, writeCk, tailR, out, verbose = TrueQ[OptionValue["Verbose"]], optList, ellPath = OptionValue["EllPath"], ckWrites = 0},
   optList = {OptionValue["w1"], OptionValue["Rc"], OptionValue["RcFactor"], OptionValue["M"], OptionValue["MaxTurns"], OptionValue["TailDen"],
     OptionValue["TailMaxNum"], OptionValue["Tol"], OptionValue["W0"], OptionValue["WMax"], OptionValue["LineW0"], OptionValue["Waypoints"], ellPath};
   key = {OptionValue["Name"], p, ToString[N[optList, 30], InputForm], e8tVersion};
   (* resume? *)
   If[ckF =!= None,
    ck = e8tCkRead[ckF];
    If[AssociationQ[ck],
     If[ck["key"] === key && e8tSpecClose[ck["spec"], spec0, p],
      spec = ck["spec"]; resumed = True,
      Print["  [e8t] checkpoint ", ckF, " ignored: its key or spec does not match this thimble"]]]];
   e8tWithP[p,
    w1 = SetPrecision[OptionValue["w1"], p]; tol = OptionValue["Tol"];
    env = <|"a" -> spec["a"], "h" -> SetPrecision[spec["h"], p], "E" -> Exp[I SetPrecision[spec["phi"], p]], "Lb" -> SetPrecision[spec["Lb"], p],
      "ellb" -> SetPrecision[spec["ellb"], p]|>;
    If[ellPath =!= None,
     env["E"] = With[{d1 = SetPrecision[First[ellPath], p] - env["ellb"]}, env["Lb"] d1/Abs[env["Lb"] d1]]];
    If[mode === "crit",
     loc = e8tLocal[cd, spec["a"], spec["xb"]];
     env = Join[env, <|"xb" -> SetPrecision[spec["xb"], p], "q" -> SetPrecision[spec["q"], p], "V" -> loc["V"], "X2" -> loc["X2"]|>]];
    (* the legs, deterministic from spec and options *)
    If[ellPath === None,
     AppendTo[legs, <|"name" -> "w", "Lf" -> Function[q, env["Lb"] + q^2 env["E"]], "dLf" -> Function[q, 2 q env["E"]], "q0" -> 0, "q1" -> w1, "w0" -> w1, "wmax" -> w1, "first" -> True|>];
     wps = SetPrecision[OptionValue["Waypoints"], p]; Pprev = env["Lb"] + w1^2 env["E"];
     Do[With[{P0 = Pprev, P1 = wp}, AppendTo[legs, <|"name" -> "line", "Lf" -> Function[q, P0 + q (P1 - P0)], "dLf" -> Function[q, P1 - P0], "q0" -> 0, "q1" -> 1,
          "w0" -> OptionValue["LineW0"], "wmax" -> 1/2, "first" -> False|>]];
      rho0 = Abs[wp - Pprev]/4; Pprev = wp, {wp, wps}];
     B = If[wps === {}, env["Lb"], Last[wps] - rho0 env["E"]];
     Rmax = Lookup[spec, "Rmax", None];
     Rc = Which[OptionValue["Rc"] =!= Automatic, SetPrecision[OptionValue["Rc"], p], Rmax =!= None, SetPrecision[OptionValue["RcFactor"] Rmax + Abs[B], p], True, SetPrecision[100, p]];
     With[{BB = B}, AppendTo[legs, <|"name" -> "ray", "Lf" -> Function[q, BB + Exp[q] env["E"]], "dLf" -> Function[q, Exp[q] env["E"]],
        "q0" -> If[wps === {}, 2 Log[w1], Log[rho0]], "q1" -> Log[Rc], "w0" -> OptionValue["W0"], "wmax" -> OptionValue["WMax"], "first" -> False|>]],
     Module[{vs = SetPrecision[ellPath, p], ellA},
      AppendTo[legs, <|"name" -> "w", "Lf" -> Function[q, env["Lb"] + q^2 env["E"]], "dLf" -> Function[q, 2 q env["E"]], "q0" -> 0, "q1" -> w1, "w0" -> w1, "wmax" -> w1, "first" -> True|>];
      ellA = env["ellb"] + Log[(env["Lb"] + w1^2 env["E"])/env["Lb"]];
      Do[With[{e0 = ellA, e1 = v}, AppendTo[legs, <|"name" -> "ell", "Lf" -> Function[q, Exp[e0 + q (e1 - e0)]], "dLf" -> Function[q, Exp[e0 + q (e1 - e0)] (e1 - e0)],
           "q0" -> 0, "q1" -> 1, "w0" -> Min[OptionValue["LineW0"], 3/2/Abs[e1 - e0]], "wmax" -> 1/2, "first" -> False|>]]; ellA = v, {v, vs}];
      Rc = Abs[Exp[Last[vs]]]]];
    legs = Map[Join[#, <|"q0" -> SetPrecision[#["q0"], p], "q1" -> SetPrecision[#["q1"], p], "w0" -> SetPrecision[#["w0"], p], "wmax" -> SetPrecision[#["wmax"], p]|>] &, legs];
    firstStart[] := If[mode === "crit", <|"kind" -> "crit", "st" -> None|>, <|"kind" -> "reg", "st" -> S["inner"]|>];
    S = If[resumed, ck["S"],
      <|"phase" -> "legs", "leg" -> 1, "qa" -> legs[[1, "q0"]], "wd" -> legs[[1, "w0"]], "Ileg" -> 0, "np" -> 0, "pieces" -> {}, "errEst" -> 0, "nodes" -> 0,
       "solves" -> 0, "its" -> 0, "nP" -> 0, "scale" -> None, "stCur" -> None, "ok" -> True, "fail" -> "", "elapsed" -> 0, "tail" -> None, "nEval" -> 0,
       "maxLoss" -> 0, "inner" -> If[mode === "far", Append[spec["seed"], "ell" -> env["ellb"] + Log[spec["seed"]["L"]/env["Lb"]]], None]|>];
    (* MAJOR 3: the loss maximum of the interrupted run(s) joins the guard (a checkpoint without it -- impossible with the v4 key -- makes the
       guard fail: Infinity) *)
    If[resumed, e8tMaxLossCkpt = Max[e8tMaxLossCkpt, Lookup[S, "maxLoss", Infinity]]];
    If[resumed, Print["  [e8t] RESUMED ", ckF, ": phase ", S["phase"], ", leg ", S["leg"], " of ", Length[legs], ", panels done ", S["nP"],
       If[S["tail"] =!= None, ", tail turns done " <> ToString[S["tail"]["turn"] - 1], ""], ", elapsed before ", Round[S["elapsed"], 0.1], " s, digits lost before ",
       e8tFree[N[Lookup[S, "maxLoss", Infinity], 6]]]];
    writeCk[force_] := If[ckF =!= None && (force || AbsoluteTime[] - lastW >= ckEvery),
      e8tCkWrite[ckF, <|"key" -> key, "spec" -> spec, "S" -> Join[S, <|"elapsed" -> S["elapsed"] + AbsoluteTime[] - T0, "nEval" -> S["nEval"] + e8tNEval,
           "maxLoss" -> Max[Lookup[S, "maxLoss", 0], e8tLossMax[]]|>],
         "written" -> DateString[]|>]; lastW = AbsoluteTime[]; ckWrites++];
    (* the panels *)
    While[S["phase"] === "legs" && S["ok"],
     lg = legs[[S["leg"]]];
     If[S["qa"] >= lg["q1"],
      S["pieces"] = Append[S["pieces"], {lg["name"], S["np"], S["Ileg"]}];
      If[S["leg"] == Length[legs], S["phase"] = "tail",
       S["leg"]++; S["qa"] = legs[[S["leg"], "q0"]]; S["wd"] = legs[[S["leg"], "w0"]]; S["Ileg"] = 0; S["np"] = 0];
      writeCk[True]; Continue[]];
     If[nThis >= stopAfter, writeCk[True]; S["ok"] = False; S["fail"] = "stopped after " <> ToString[stopAfter] <> " panels (test limit)"; Break[]];
     qb = Min[S["qa"] + S["wd"], lg["q1"]];
     stSt = If[lg["first"] && S["qa"] == lg["q0"], firstStart[], <|"kind" -> "reg", "st" -> S["stCur"]|>];
     res = e8tPanel[cd, lg["Lf"], lg["dLf"], S["qa"], qb, stSt, env]; nThis++;
     S["nP"]++; S["np"]++; S["solves"] += res["nsolve"]; S["its"] += res["nit"]; S["nodes"] += 41;
     If[! res["ok"], S["ok"] = False; S["fail"] = lg["name"] <> "-panel: " <> res["fail"]; Break[]];
     If[lg["first"] && S["qa"] == lg["q0"] && mode === "far", S["inner"] = res["stFirst"]];
     If[S["scale"] === None, S["scale"] = Abs[res["I24"]]];
     If[Abs[res["I16"] - res["I24"]] <= tol S["scale"] || qb - S["qa"] < minW,
      If[qb - S["qa"] < minW, S["fail"] = S["fail"] <> " " <> lg["name"] <> "-panel width floor;"];
      S["Ileg"] = S["Ileg"] + res["I24"]; S["errEst"] = S["errEst"] + Abs[res["I16"] - res["I24"]]; S["stCur"] = res["st"]; S["qa"] = qb;
      S["wd"] = Min[3 S["wd"]/2, lg["wmax"]],
      S["wd"] = S["wd"]/2];
     If[verbose, Print["    [e8t] panel ", S["nP"], " (", lg["name"], ") qa = ", e8tFree[N[S["qa"], 6]], "  |I16-I24| ", e8tFree[N[Abs[res["I16"] - res["I24"]], 3]], ", solves ", res["nsolve"],
       ", Newton evaluations ", res["nit"], ", ", Round[AbsoluteTime[] - T0, 0.1], " s"]];
     If[S["nP"] > maxP, S["ok"] = False; S["fail"] = "too many panels"];
     writeCk[False]];
    (* the tail *)
    If[S["phase"] === "tail" && S["ok"],
     tailR = e8tTail[cd, S["stCur"], spec["a"], S["stCur"]["ell"], env["h"], OptionValue["M"], OptionValue["MaxTurns"], OptionValue["TailDen"], OptionValue["TailMaxNum"],
       S["tail"], Function[ts, S["tail"] = ts; writeCk[True];
        If[verbose, Print["    [e8t] tail turn ", ts["turn"] - 1, " done: circle solves ", ts["nsolve"], ", Newton evaluations ", ts["nit"], ", ", Round[AbsoluteTime[] - T0, 0.1], " s"]]],
       Function[ts, nThis >= stopAfter]];
     (* MINOR 1 (review round 1): the checkpoint is written BEFORE the run is marked stopped (as in the legs), so that the next call resumes *)
     If[tailR["stopped"], S["tail"] = tailR["state"]; writeCk[True]; S["ok"] = False; S["fail"] = "stopped in the tail (test limit)",
      S["tail"] = tailR["state"];
      If[! tailR["ok"], S["ok"] = False; S["fail"] = "tail: " <> tailR["fail"]]; S["phase"] = "done"; S["tailRes"] = KeyDrop[tailR, {"D", "stEnd", "state"}]; writeCk[True]]];
    out = <|"I" -> If[S["ok"] && S["phase"] === "done", Total[S["pieces"][[All, 3]]] + S["tailRes"]["value"], Indeterminate], "pieces" -> S["pieces"],
      "Itail" -> If[S["phase"] === "done", S["tailRes"]["value"], Indeterminate], "tail" -> Lookup[S, "tailRes", <||>],
      "nodes" -> S["nodes"], "solves" -> S["solves"] + If[AssociationQ[S["tail"]], S["tail"]["nsolve"], 0], "newtonIts" -> S["its"] + If[AssociationQ[S["tail"]], S["tail"]["nit"], 0],
      "panels" -> S["nP"], "time" -> AbsoluteTime[] - T0, "timeTotal" -> S["elapsed"] + AbsoluteTime[] - T0, "resumed" -> resumed, "ok" -> S["ok"], "fail" -> S["fail"],
      "errEst" -> S["errEst"], "scale" -> S["scale"], "Rc" -> Rc, "Lc" -> If[S["stCur"] =!= None, S["stCur"]["L"], None], "stEnd" -> S["stCur"], "local" -> loc,
      "checkpointWrites" -> ckWrites, "legs" -> Length[legs], "maxLoss" -> e8tLossMax[], "maxLossKernel" -> e8tMaxLoss, "maxLossCkpt" -> e8tMaxLossCkpt|>;
    out]];

(* THE ANALYTIC TAIL (as e7tTail, with the E8 return test: the derivative returns and den A is an integer of modulus <= maxNum, den = 30).
   state = None (fresh) or <|turn (the next turn to run), m (circle points done in it), g, st, st0, nsolve, nit|>; saveF[state] is called after
   every finished turn; stopF[state] -> True stops (test mode).  Returns <|value, ok, fail, n, A, negMax, Dsample, R, nsolve, nit, state, stopped|>. *)
e8tTail[cd_, st0in_, a_, ellc_, h_, M_, maxTurns_, den_, maxNum_, state0_, saveF_, stopF_] := Module[{p = cd["prec"], st, st0, R, th0, g, gp0, n = None, A = None,
    nsolve, nit, ok = True, fail = "", c, N0, hm, D, val, negMax, pk, turn0, ret, stopped = False, state},
   e8tWithP[p,
    If[AssociationQ[state0], st0 = state0["st0"]; st = state0["st"]; g = state0["g"]; nsolve = state0["nsolve"]; nit = state0["nit"]; turn0 = state0["turn"],
     st0 = st0in; st = st0in; g = {a . st0in["x"]}; nsolve = 0; nit = 0; turn0 = 1];
    R = Abs[st0["L"]]; th0 = Arg[st0["L"]]; gp0 = a . st0["v"];
    state = <|"turn" -> turn0, "g" -> g, "st" -> st, "st0" -> st0, "nsolve" -> nsolve, "nit" -> nit|>;
    (* a resumed state may already contain the returning turn *)
    ret[tn_] := With[{Ar = (Last[g] - First[g])/(2 Pi I tn)},
      Abs[a . st["v"] - gp0] <= 10^-(p/3) Abs[gp0] && Abs[den Ar - Round[Re[den Ar]]] < 10^-(p/3) && Abs[Round[Re[den Ar]]] <= maxNum];
    If[turn0 > 1 && ret[turn0 - 1], n = turn0 - 1; A = Round[Re[den (Last[g] - First[g])/(2 Pi I n)]]/den];
    If[n === None,
     Do[
      If[stopF[state], stopped = True; Break[]];
      Do[c = e8tCont[cd, st, R Exp[I (th0 + 2 Pi ((turn - 1) M + m)/M)]]; nsolve += c["nsolve"]; nit += c["nit"];
       If[! c["ok"], ok = False; fail = "circle continuation: " <> c["fail"]; Break[]]; st = c["st"]; AppendTo[g, a . st["x"]], {m, 1, M}];
      If[! ok, Break[]];
      state = <|"turn" -> turn + 1, "g" -> g, "st" -> st, "st0" -> st0, "nsolve" -> nsolve, "nit" -> nit|>;
      If[ret[turn], n = turn; A = Round[Re[den (Last[g] - First[g])/(2 Pi I turn)]]/den; saveF[state]; Break[]];
      saveF[state],
      {turn, turn0, maxTurns}]];
    If[stopped, <|"ok" -> False, "stopped" -> True, "fail" -> "stopped", "state" -> state, "value" -> Indeterminate, "nsolve" -> nsolve, "nit" -> nit|>,
    If[ok && n === None, ok = False; fail = "no return within " <> ToString[maxTurns] <> " turns (den A integer, |den A| <= " <> ToString[maxNum] <> ")"];
    If[ok,
     N0 = n M; hm = Table[g[[k + 1]] - A (ellc + 2 Pi I k/M), {k, 0, N0 - 1}];
     D = Fourier[hm, FourierParameters -> {-1, 1}];   (* D_j = (1/N0) sum_k hm_k e^{2 pi i j k/N0}, j = 0..N0-1 (as e7tTail, by the FFT) *)
     negMax = Max[Abs[D[[Floor[N0/2] + 2 ;; N0]]]];
     pk = Table[Abs[D[[j + 1]]], {j, {1, Floor[N0/8], Floor[N0/4], Floor[N0/2]}}];
     val = Exp[h ellc] (-A/h + Sum[(j/n) D[[j + 1]]/(h - j/n), {j, 1, Floor[N0/2]}]),
     val = Indeterminate];
    <|"value" -> val, "ok" -> ok, "fail" -> fail, "n" -> n, "A" -> A, "negMax" -> If[ok, negMax, None], "Dsample" -> If[ok, pk, None],
     "D" -> If[ok, D, None], "R" -> R, "nsolve" -> nsolve, "nit" -> nit, "stEnd" -> st, "state" -> state, "stopped" -> False|>]]];

(* ------------------------------ the class of the path: taut string in the ell-plane (e7thimble.wl, geometry only, unchanged) ------------------------------ *)
e8tTautVerts[bends_, pos_, eb_, ef_] := Join[{eb}, If[bends === {}, {}, pos[#] & /@ bends[[All, 1]]], {ef}];
e8tCross2[u_, v_] := Im[Conjugate[u] v];
e8tTautStep[bends0_, posOld_, posNew_, ebOld_, ebNew_, efOld_, efNew_] := Module[{bends = bends0, events = {}, vO, vN, ins = {}, changed, ids = Keys[posNew], v},
   vO = e8tTautVerts[bends, posOld, ebOld, efOld]; vN = e8tTautVerts[bends, posNew, ebNew, efNew];
   Do[Module[{A0 = vO[[e]], B0 = vO[[e + 1]], A1 = vN[[e]], B1 = vN[[e + 1]], endIds},
      endIds = {If[e > 1, bends[[e - 1, 1]], None], If[e <= Length[bends], bends[[e, 1]], None]};
      Do[If[! MemberQ[endIds, id],
        Module[{o0 = posOld[id], o1 = posNew[id], c0, c1, tau, A, B, o, lam},
         c0 = e8tCross2[B0 - A0, o0 - A0]; c1 = e8tCross2[B1 - A1, o1 - A1];
         If[c0 != 0 && Sign[c0] != Sign[c1],
          tau = c0/(c0 - c1); A = A0 + tau (A1 - A0); B = B0 + tau (B1 - B0); o = o0 + tau (o1 - o0);
          lam = Re[Conjugate[B - A] (o - A)]/Abs[B - A]^2;
          If[0 < lam < 1, AppendTo[ins, {e, lam, id, Sign[c0]}]]]]], {id, ids}]], {e, Length[vO] - 1}];
   ins = SortBy[ins, {-#[[1]], -#[[2]]} &];
   Do[bends = Insert[bends, {in[[3]], in[[4]]}, in[[1]]]; AppendTo[events, {"insert", in[[3]], in[[4]]}], {in, ins}];
   changed = True;
   While[changed, changed = False;
    v = e8tTautVerts[bends, posNew, ebNew, efNew];
    Do[With[{turn = e8tCross2[v[[k + 1]] - v[[k]], v[[k + 2]] - v[[k + 1]]]},
      If[Sign[turn] == -bends[[k, 2]], AppendTo[events, {"release", bends[[k, 1]], bends[[k, 2]]}]; bends = Delete[bends, k]; changed = True; Break[]]],
     {k, Length[bends]}]];
   {bends, events}];
e8tTautPolyline[bends_, pos_, eb_, ef_, dMax_] := Module[{v = e8tTautVerts[bends, pos, eb, ef], bIds = If[bends === {}, {}, bends[[All, 1]]], others2, dlt, segDist, pts = {}},
   segDist[o_, A_, B_] := Module[{lam = Clip[Re[Conjugate[B - A] (o - A)]/Abs[B - A]^2, {0, 1}]}, Abs[A + lam (B - A) - o]];
   others2 = Values[KeyDrop[pos, bIds]];
   dlt = Min[dMax,
     If[bIds === {}, Infinity, Min[Table[Min[Abs[Values[KeyDrop[pos, {b}]] - pos[b]]], {b, bIds}]]/4],
     If[others2 === {}, Infinity, Min[Table[segDist[o, v[[e]], v[[e + 1]]], {o, others2}, {e, Length[v] - 1}]]/4]];
   Do[Module[{P = v[[k]], o = v[[k + 1]], Q = v[[k + 2]], s = bends[[k, 2]], din, dout, nrm, um},
      din = (o - P)/Abs[o - P]; dout = (Q - o)/Abs[Q - o]; nrm = -I s;
      um = nrm din + nrm dout; um = If[Abs[um] < 10^-6, din, um/Abs[um]];
      pts = Join[pts, {o + dlt nrm din, o + dlt um, o + dlt nrm dout}]], {k, Length[bends]}];
   <|"verts" -> Append[pts, ef], "delta" -> dlt, "taut" -> v|>];

(* ------------------------------ Part B's closed forms (e8lg-rays.wls S2; tau = M Cinv x) and the basis jets through R(q) ------------------------------ *)
e8tGf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
e8tIotaB = e8tIn["iotaB"];
e8tPi0[m_, h_] := Exp[I Pi h m] e8tGf[-h, 0]/30;
e8tT0[lab_, h_] := e8tDim[lab] Exp[I Pi h e8tK0[lab]] e8tGf[-h, 0]/60;     (* the one-branch normalisation, derived in the header *)
e8tDPi[m_, c_, h_] := h Exp[I Pi (h - 1) m] Sum[tt[[2]] Exp[I Pi tt[[1]] m/30] e8tGf[1 - h, tt[[1]]/30], {tt, e8tIotaB[[c]]}]/30;
e8tTauDot[d_] := e8tMm . e8tCinv . d;
(* {Pi_m(0), d/dt Pi_m(0) along X = xi + t d} *)
e8tPiJet[m_, h_, d_, prec_] := N[{e8tPi0[m, h], Sum[e8tTauDot[d][[c]] e8tDPi[m, c, h], {c, 8}]}, prec];
e8tRmat[h_, prec_] := Module[{q = N[Exp[I Pi h], prec]}, Table[e8tIn["Rcoef"][[i, j]] q^e8tIn["Rpow"][[i, j]], {i, 9}, {j, 9}]];
(* the basis jets {T[b](0), T[b]'(0)} for all nine labels (columns e8tIrr) through T = R(q)^-1 Pi *)
e8tTJet[h_, d_, prec_] := Module[{Rn = e8tRmat[h, prec + 10], jets = Table[e8tPiJet[m, h, d, prec + 10], {m, e8tIn["chosen"]}]},
   N[{LinearSolve[Rn, jets[[All, 1]]], LinearSolve[Rn, jets[[All, 2]]]}, prec]];
(* exact first-order slopes of the nine critical values along d: (Lambda_0/2) w^(alpha) . tau'(0) *)
e8tSlope[lab_, d_] := Module[{b = First[Flatten[Position[e8tIrr, lab]]]}, If[e8tK0[lab] == 0, 1, -1] (e8tWch[[b, 2 ;; 9]] . e8tTauDot[d])];

(* ------------------------------ the critical points at a line point (shared by the drivers) ------------------------------ *)
(* the critical point on the wall beta near the line point with q-coordinates qpt (x = 2 pi i qpt), walls phis; returns <|wall, n, Lpred, dStart|> *)
e8tCritAt[cd_, qpt_, phis_, beta_] := Module[{xs = N[2 Pi I qpt, cd["prec"] + 10], cs, n, wn},
   cs = e8tCritStart[cd, xs, phis, beta];
   n = Round[Im[beta . cs["x0"]]/(2 Pi)];
   wn = e8tWall[cd, beta, n, cs["x0"]];
   <|"wall" -> wn, "n" -> n, "Lpred" -> cs["Lpred"], "dStart" -> If[TrueQ[wn["ok"]], Max[Abs[wn["x"] - cs["x0"]]], Infinity]|>];
(* the nine basis critical points at the two cluster points: label -> <|label, root (<root, v> > 0), pv, level, Lambda0, x, Lb, ok, status, it, dStart|> *)
e8tBasisCrit[cd_] := Association[Flatten[Table[Module[{cl = e8tIn["cluster"][L0], phis},
      phis = cl["walls"][[All, "beta"]];
      Table[Module[{w = cl["walls"][[j]], r, c},
        r = Sign[w["bv"]] w["beta"];
        c = e8tCritAt[cd, cl["q"], phis, w["beta"]];
        w["label"] -> <|"label" -> w["label"], "root" -> r, "pv" -> Abs[w["bv"]], "level" -> If[L0 == 2, 0, 1], "Lambda0" -> L0,
          "x" -> c["wall"]["x"], "Lb" -> c["wall"]["Lb"], "ok" -> TrueQ[c["wall"]["ok"]], "status" -> c["wall"]["status"], "it" -> c["wall"]["it"], "dStart" -> c["dStart"]|>],
       {j, Length[cl["walls"]]}]], {L0, {2, -2}}], 1]];
(* the label of a critical value at t by the nearest exact slope within its cluster *)
e8tLabelOf[L_, L0_, t_, d_] := Module[{sl = (L - L0)/t, lst = Select[e8tIrr, If[L0 == 2, e8tK0[#] == 0, e8tK0[#] == 1] &]},
   First[SortBy[lst, Abs[sl - N[e8tSlope[#, d], 30]] &]]];
(* the clearance of the straight ray Lb + s e^{i phi} (s > 0) from the other critical values *)
e8tClearance[Lb_, phi_, others_] := Min[Table[Module[{dd = (o - Lb) Exp[-I phi]}, If[Re[dd] <= 0, Abs[dd], Abs[Im[dd]]]], {o, others}]];
(* the spec of a straight thimble at level lev from the critical point x (value Lb) of the root a, branch q -> pvSigned/30 *)
e8tStraightSpec[cd_, a_, x_, Lb_, pvSigned_, lev_, h_, Rmax_] := Module[{loc, phi, q},
   loc = e8tLocal[cd, a, x];
   phi = If[EvenQ[lev], 0, Pi];
   q = Module[{qq = Sqrt[Exp[I phi]/loc["c2"]]}, If[Abs[qq - pvSigned/30] <= Abs[-qq - pvSigned/30], qq, -qq]];
   <|"spec" -> <|"Lb" -> Lb, "a" -> a, "phi" -> phi, "ellb" -> I Pi lev + Log[(-1)^lev Lb], "h" -> h, "mode" -> "crit", "xb" -> x, "q" -> q, "Rmax" -> Rmax|>,
     "dL1" -> Abs[loc["dL1"]], "c2" -> loc["c2"], "q30" -> 30 q/pvSigned|>];

(* THE BRANCH OF q, FOLLOWED IN t (review round 1, MAJOR 1).  The thimble of the wall a with <a, v> = k (k signed) is taken on the branch
   q -> k/30 as t -> 0 (on the family line c2 = (-1)^lev 900/k^2 at t = 0, so q^2 = e^{i phi}/c2 = k^2/900).  At one t the nearer of +-q
   (e8tStraightSpec) is only a proxy for that branch: outside the first-order regime it says nothing about continuity (label 1 at t = 1/1000:
   30 q/k = 0.94 + 0.36 i, |30 q/k - 1| = 0.36).  e8tBranchCert follows the critical point (the wall Newton on the wall a, integer m, started
   from the previous point) and q DOWN from the task's t: t_{j+1} = t_j/2, until |slope t_J| <= 1/50 (the first-order regime, as jetApplies);
   a step whose wall Newton fails, whose critical value loses its label (nearest exact slope in its cluster) or whose sign is ambiguous is
   shortened (its length halved, at most 8 times).  At every step the sign of q is the one nearer the previous q, and the choice must be
   unambiguous: sep = |q - q_prev|/|q + q_prev| < 1/5.  At the end |30 q_J/k - 1| < 1/10.  The start is the spec's q at the task's t, so
   ok = True says: the spec's branch is the continuation of q = k/30 (along the sampled t, each step unambiguous).  The continuation of -q is
   -(that of q), so the opposite branch ends at -q30End.  Returns <|ok, fail, steps -> {{t_j, 30 q_j/k, sep_j, wall Newton its, Lb_j, label_j},
   ...}, q30End, tEnd, n, slope|>. *)
e8tBranchCert[t_, prec_, a_, x_, q_, k_, lev_, lab_, d_: Automatic] := Module[{dd = If[d === Automatic, e8tDD, d], slope, L0, phi, m, tj = t, xj = x, qj = q,
    steps = {}, ok = True, fail = "", tn, cdn, wn, loc, qc, sep, tries, labn, nStep = 0, q30End, why},
   slope = Abs[N[e8tSlope[lab, dd], 20]]; L0 = If[e8tK0[lab] == 0, 2, -2]; phi = If[EvenQ[lev], 0, Pi];
   m = Round[Im[e8tFree[N[a . x, 30]]]/(2 Pi)];
   While[ok && slope Abs[tj] > 1/50,
    If[nStep >= 40, ok = False; fail = "more than 40 steps"; Break[]];
    tn = tj/2; tries = 0;
    While[True,
     cdn = e8tCurveData[tn, prec];
     wn = e8tWall[cdn, a, m, xj]; why = "the wall Newton " <> ToString[wn["status"]];
     If[TrueQ[wn["ok"]],
      loc = e8tLocal[cdn, a, wn["x"]];
      qc = e8tWithP[prec, Sqrt[Exp[I SetPrecision[phi, prec]]/loc["c2"]]];
      If[Abs[qc + qj] < Abs[qc - qj], qc = -qc];
      sep = e8tFree[N[Abs[qc - qj]/Abs[qc + qj], 20]];
      labn = e8tLabelOf[wn["Lb"], L0, tn, dd];
      If[sep < 1/5 && labn === lab, Break[]];
      why = "sep " <> ToString[N[sep, 4]] <> ", label " <> ToString[labn]];
     tries++;
     If[tries > 8, ok = False; fail = "no admissible step below t = " <> ToString[tj, InputForm] <> " (last try t = " <> ToString[tn, InputForm] <> ": " <> why <> ")"; Break[]];
     tn = (tj + tn)/2];
    If[! ok, Break[]];
    AppendTo[steps, {tn, e8tFree[N[30 qc/k, 20]], sep, wn["it"], e8tFree[N[wn["Lb"], 20]], labn}];
    tj = tn; xj = wn["x"]; qj = qc; nStep++];
   q30End = e8tFree[N[30 qj/k, 20]];
   If[ok && ! (Abs[q30End - 1] < 1/10), ok = False;
    fail = "the followed branch ends at 30 q/<a,v> = " <> ToString[N[q30End, 6]] <> " at t = " <> ToString[tj, InputForm] <> " (not within 1/10 of 1)"];
   <|"ok" -> ok, "fail" -> fail, "steps" -> steps, "q30End" -> q30End, "tEnd" -> tj, "n" -> Length[steps], "slope" -> slope|>];

(* THE DERIVED TAIL VALUES (review round 1, MINOR 5; the header): for a wall a with <a, v> = k, A = k/30, n A an integer (n a multiple of
   30/gcd(|k|, 30)), n <= the number of branches with exponent |k|/30 (op F4: 30, 30, 20, 15, 6, 5 for |k| = 1..6).  signed = False (the
   tracked classes, whose root is a W-image of op's with its own orientation): |A| = |k|/30. *)
e8tNBranch = {30, 30, 20, 15, 6, 5};
e8tTailDerived[tail_, k_Integer, signed_] := Module[{n = Lookup[tail, "n", None], A = Lookup[tail, "A", None]},
   TrueQ[IntegerQ[n] && 1 <= n <= 30 && 1 <= Abs[k] <= 6 && MatchQ[A, _Integer | _Rational] &&
     If[TrueQ[signed], A === k/30, Abs[A] === Abs[k]/30] && IntegerQ[n A] && n <= e8tNBranch[[Abs[k]]]]];
e8tTailDerivedText = "the derived tail values: A = <a, v>/30 (|A| = dim/30 for a tracked class), n A an integer, n <= the number of branches with that exponent (30, 30, 20, 15, 6, 5 for |<a,v>| = 1..6)";

(* the library self-checks, evaluated at load (the drivers print them as PASS/FAIL lines) *)
(* the dimensions from the regenerated data (an independent copy of the module's C4; the module's first version compared Sort[uDims][[{1, 2, 5}]],
   which is 2450240, not 147250, with {248, 3875, 147250}: fixed by coef in the version shipped here) *)
e8tDimOK = AllTrue[{248, 3875, 147250}, Function[d, Total[KeyValueMap[#2 If[#1 == 0, 1, Length[e8wRange[#1]]] &, e8wMult[d]]] == d]] &&
   Length /@ Values[e8wRange] === {240, 2160, 6720, 17280};
(* the SHA-256 of the regenerated sorted-row tables, recorded in e8thim-input.m by e8thim-prep.wls after its LOCAL row-for-row comparison with
   the user's roots/Weights*.dat (an independent record of the module's C6; both give d20a1f07..., dd36e930..., c9a19585...) *)
e8tHashOK = AssociationQ[e8tIn["weightsSHA256"]] && AllTrue[{248, 3875, 147250}, e8wHash[#] === e8tIn["weightsSHA256"][#] &];
e8tLoadChecks = {
   {"e8thimble: the shared weight module e8weights.wl loaded and all its checks hold (e8wOK: " <> StringRiffle[StringTake[#, 2] & /@ e8wChecks[[All, 1]], ", "] <> ")", TrueQ[e8wOK]},
   {"e8thimble: the dimensions sum mult x |orbit| = 248, 3875, 147250 and the orbit blocks have 240, 2160, 6720, 17280 rows", TrueQ[e8tDimOK]},
   {"e8thimble: the regenerated weight tables have the SHA-256 recorded by e8thim-prep.wls after its local row-for-row comparison with roots/Weights*.dat", TrueQ[e8tHashOK]},
   {"e8thimble: the multiplicities 248 = roots x1 + 0 x8; 3875 = O2160 x1 + roots x7 + 0 x35; 147250 = O17280 x1 + O6720 x6 + O2160 x29 + roots x111 + 0 x370", TrueQ[e8tMultOK]},
   {"e8thimble: every nonzero non-root weight is a root plus an earlier weight (the breadth-first table: " <> ToString[Length[e8tRounds]] <> " rounds, all 26160 weights, sums checked)", TrueQ[e8tRoundsOK]},
   {"e8thimble: the input file e8thim-input.m carries d = (2,1,1,2,1,1,1,3) (decision D1), the nine rays and R(q)", e8tDD === {2, 1, 1, 2, 1, 1, 1, 3} && Length[e8tIn["rays"]] == 9 && Dimensions[e8tIn["Rcoef"]] == {9, 9}}};
