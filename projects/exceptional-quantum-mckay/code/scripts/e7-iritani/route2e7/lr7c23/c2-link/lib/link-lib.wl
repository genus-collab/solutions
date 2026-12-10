(* link-lib.wl -- agent c2-link (E7 large radius, stage C2, workflow 3, 7 Oct 2026).
   The link of the C1 enclosures with the validated-tracker certificate: ball enclosures of the C1 first-order logs ell1_b(t1), exact
   bounds of E_b(t1), and the link test (the E7 analogue of E6's asym-match.wl).

   REQUIRES VTArith` (the pinned vt-arith.wl of the certified run, sha256 061327625220c84c..., loaded by the caller from the byte-identical
   copy lib/vt-arith.wl; the caller checks the hash).  Every quantity below is an exact rational / exact complex rational, or a VTArith
   ball {c, r} (closed disc |z - c| <= r, c exact, r exact >= 0, outward rounded).  The transcendental constants enter only through
   VTArith's certified series: pi (Machin), exp of an exact real (series + squaring), cos/sin (series, reduction by the pi ball),
   log of an exact positive rational (atanh series), each with an explicit remainder.  The principal Log(1 + w), |w| < 1/2, is the series
   sum_{k <= K} (-1)^(k+1) w^k/k with the remainder bound |w|^(K+1)/((K+1)(1 - |w|)) (lkLog1p).  No principal logarithm of a critical value
   is ever taken (C1 review finding F8).
   Global symbols of the C1 data file: Global`s (the variable of Epoly), Global`r and Global`Qv[k] (the variables of c_b and of log lambda-star).
   No Module local below is called s, r, t or Qv.                                                                                      *)

lkExactQ[x_] := MatchQ[x, _Integer | _Rational] ||
   (MatchQ[x, _Complex] && MatchQ[Re[x], _Integer | _Rational] && MatchQ[Im[x], _Integer | _Rational]);

(* Log(1 + w) for every w in the ball z, |w| <= zmax < 1/2 (principal branch: Re(1 + w) > 1/2) *)
lkLog1p[z_] := Module[{zmax, acc = {0, 0}, pw = {1, 0}, kk, tail},
   zmax = VTArith`bAbsUp[z];
   If[! TrueQ[zmax < 1/2], Print["ABORT  lkLog1p: the bound |w| <= ", N[zmax], " is not < 1/2"]; Abort[]];
   If[zmax == 0, Return[{0, 0}, Module]];
   kk = Max[2, Ceiling[(VTArith`$VTBits + 40) Log[2.]/(-Log[N[zmax]])] + 1];   (* a numerical CHOICE of the order; the tail bound is exact *)
   Do[pw = VTArith`bMul[pw, z]; acc = VTArith`bAdd[acc, VTArith`bScale[pw, (-1)^(k + 1)/k]], {k, 1, kk}];
   tail = zmax^(kk + 1)/((kk + 1) (1 - zmax));
   {acc[[1]], VTArith`rUp[acc[[2]] + tail]}];

(* e^y for y = p + i pi q, p and q exact rationals (checked exactly) *)
lkExpBall[y_] := Module[{p, q},
   p = Expand[y] /. Pi -> 0;
   q = Coefficient[Expand[y], Pi]/I;
   If[! (MatchQ[p, _Integer | _Rational] && MatchQ[q, _Integer | _Rational] && Expand[y - p - q I Pi] === 0),
    Print["ABORT  lkExpBall: exponent not of the form p + i pi q with p, q rational: ", InputForm[y]]; Abort[]];
   VTArith`bMul[VTArith`bExpR[p], VTArith`bCis2Pi[q/2]]];

(* a ball containing the value of the exact expression x; env: Association of sub-expressions -> balls (e.g. Global`r -> ball) *)
lkEval[x_, env_Association] := Which[
   KeyExistsQ[env, x], env[x],
   lkExactQ[x], {x, 0},
   x === Pi, VTArith`bPi[],
   Head[x] === Plus, Fold[VTArith`bAdd, {0, 0}, Map[lkEval[#, env] &, List @@ x]],
   Head[x] === Times, Module[{fs = List @@ x, ex, ot, v},
     ex = Select[fs, lkExactQ]; ot = Select[fs, ! lkExactQ[#] &];
     v = Fold[VTArith`bMul, {1, 0}, Map[lkEval[#, env] &, ot]];
     VTArith`bScale[v, Times @@ ex]],
   Head[x] === Power && x[[1]] === E, lkExpBall[x[[2]]],
   Head[x] === Power && x[[1]] === -1 && MatchQ[x[[2]], _Integer | _Rational], VTArith`bCis2Pi[x[[2]]/2],
   Head[x] === Power && IntegerQ[x[[2]]] && x[[2]] >= 1, VTArith`bPow[lkEval[x[[1]], env], x[[2]]],
   Head[x] === Log && Length[x] == 1 && MatchQ[x[[1]], _Integer | _Rational] && TrueQ[x[[1]] > 0], VTArith`bLogR[x[[1]]],
   Head[x] === Log && Length[x] == 1, lkLog1p[VTArith`bSub[lkEval[x[[1]], env], {1, 0}]],
   True, Print["ABORT  lkEval: unsupported sub-expression ", InputForm[x]]; Abort[]];

(* the path quantities as balls: Q_k = e^{i pi marks_k/24} e^{-dd_k t}, r = e^{i pi/12} e^{-t/2} (C1 conventions) *)
lkMarks = {2, 3, 4, 3, 2, 1, 2}; lkDD = {1, 1, 1, 2, 3, 4, 5};
lkQBall[k_, tt_] := VTArith`bMul[VTArith`bCis2Pi[lkMarks[[k]]/48], VTArith`bExpR[-lkDD[[k]] tt]];
lkRBall[tt_] := VTArith`bMul[VTArith`bCis2Pi[1/24], VTArith`bExpR[-tt/2]];
lkEnv[tt_] := Association[Join[{Global`r -> lkRBall[tt]}, Table[Global`Qv[k] -> lkQBall[k, tt], {k, 7}]]];

(* ell1_b(t1): (A) from the C1 file's own Function "ell1"; (B) from the components level, phaseOverPi, logLamStarCan, c *)
lkEll1Fun[bd_, tt_] := lkEval[bd["ell1"][tt], <||>];
lkEll1Comp[bd_, tt_] := Module[{env = lkEnv[tt]},
   Fold[VTArith`bAdd, {0, 0}, {{bd["level"] tt, 0}, VTArith`bScale[VTArith`bPi[], I bd["phaseOverPi"]], lkEval[bd["logLamStarCan"], env],
     lkLog1p[lkEval[bd["c"], env]]}]];

(* exact bounds of s = e^{-t1/2}: {lo, hi} with lo <= s <= hi *)
lkSBounds[tt_] := Module[{b = VTArith`bExpR[-tt/2]},
   If[Im[b[[1]]] =!= 0, Print["ABORT  lkSBounds: complex centre"]; Abort[]];
   {b[[1]] - b[[2]], b[[1]] + b[[2]]}];
(* E_b is a polynomial in s with non-negative coefficients (checked by the caller), so it is non-decreasing for s >= 0 *)
lkEBounds[ep_, tt_] := Module[{sb = lkSBounds[tt]}, {ep /. Global`s -> sb[[1]], ep /. Global`s -> sb[[2]]}];

(* THE LINK TEST at one time.
   balls  : the eight tracker balls {z_j, rho_j} in tracker order;
   mapLab : the C1 label assigned to tracker position j (the claim: mapLab = the tracker label itself, i.e. its corner);
   ell1B  : C1 label -> ball of ell1_c(t1);  Eup, Elow : C1 label -> exact upper / lower bounds of E_c(t1);  Nb : C1 label -> integer.
   For each tracker position j with c0 = mapLab[[j]]:
     others  (PROOF)       for every C1 label c != c0: [Re z_j - rho_j, Re z_j + rho_j] misses [Re m_c - r_c - Eup_c, Re m_c + r_c + Eup_c]
                           (m_c, r_c the ball of ell1_c); then the ball misses ell1_c(t1) + 2 pi i Z + closed disc(0, E_c(t1));
     lift    (PROOF)       |Im(z_j - z')| + rho_j + rho' + Eup_c0 < pi_low, {z', rho'} the ball of ell1_c0(t1) + 2 pi i N_c0;
     own     (CONSISTENCY) |z_j - z'| <= rho_j + rho' + Eup_c0 (necessary: the ball meets ell1_c0 + 2 pi i N + closed disc(0, E));
     inside  (CONSISTENCY) |z_j - z'| + rho_j + rho' <= Elow_c0 (the whole ball lies in ell1_c0(t1) + 2 pi i N_c0 + closed disc(0, E_c0(t1)));
   margins: othersMargin = min over c of the real-part gap (exact), liftMargin = pi_low - (...) (exact), thetaRatioUp = an exact upper bound
   of sup |w - v|/E_c0(t1) over w in the ball and v in {z', rho'}, hence of |theta_c0(t1)|/E_c0(t1). *)
lkLink[balls_, mapLab_, allLabs_, ell1B_, Eup_, Elow_, Nb_] := Module[{piB = VTArith`bPi[], piLow, rows},
   piLow = Re[piB[[1]]] - piB[[2]];
   rows = Table[Module[{bj = balls[[j]], c0 = mapLab[[j]], ctr, oList, oMarg, nearest, lMarg, dz2, own, inside, ratioUp, lowB, upB},
      ctr = VTArith`bAdd[ell1B[c0], VTArith`bScale[piB, 2 I Nb[c0]]];
      lowB = Re[bj[[1]]] - bj[[2]]; upB = Re[bj[[1]]] + bj[[2]];
      oList = Table[Module[{mc = ell1B[c], lowC, upC},
         lowC = Re[mc[[1]]] - mc[[2]] - Eup[c]; upC = Re[mc[[1]]] + mc[[2]] + Eup[c];
         {c, Max[lowB - upC, lowC - upB]}], {c, DeleteCases[allLabs, c0]}];
      oMarg = Min[oList[[All, 2]]]; nearest = First[SortBy[oList, Last]][[1]];
      lMarg = piLow - (Abs[Im[bj[[1]] - ctr[[1]]]] + bj[[2]] + ctr[[2]] + Eup[c0]);
      dz2 = Re[bj[[1]] - ctr[[1]]]^2 + Im[bj[[1]] - ctr[[1]]]^2;
      own = TrueQ[dz2 <= (bj[[2]] + ctr[[2]] + Eup[c0])^2];
      inside = TrueQ[Elow[c0] - bj[[2]] - ctr[[2]] >= 0 && dz2 <= (Elow[c0] - bj[[2]] - ctr[[2]])^2];
      ratioUp = (VTArith`sqrtUp[dz2] + bj[[2]] + ctr[[2]])/Elow[c0];
      <|"pos" -> j, "label" -> c0, "others" -> TrueQ[AllTrue[oList, #[[2]] > 0 &]], "othersMargin" -> oMarg, "nearest" -> nearest,
        "lift" -> TrueQ[lMarg > 0], "liftMargin" -> lMarg, "own" -> own, "inside" -> inside, "thetaRatioUp" -> ratioUp,
        "trkRadius" -> bj[[2]], "ctrRadius" -> ctr[[2]]|>], {j, Length[balls]}];
   <|"proof" -> AllTrue[rows, #["others"] && #["lift"] &], "consistent" -> AllTrue[rows, #["own"] && #["inside"] &],
     "ok" -> AllTrue[rows, #["others"] && #["lift"] && #["own"] && #["inside"] &], "rows" -> rows|>];
lkFailed[res_] := StringRiffle[Flatten[Map[Function[rw, Map[(rw["label"] <> ":" <> #) &, Select[{"others", "lift", "own", "inside"}, ! TrueQ[rw[#]] &]]], res["rows"]]], ", "];

(* decimal rounding in a stated direction, for the data file and the log (the exponent is chosen numerically; the rounding is exact) *)
lkDown[x_, d_: 10] := If[x == 0, 0, Module[{k = d - 1 - Floor[Log10[Abs[N[x, 30]]]]}, Floor[x 10^k]/10^k]];
lkUp[x_, d_: 10] := If[x == 0, 0, Module[{k = d - 1 - Floor[Log10[Abs[N[x, 30]]]]}, Ceiling[x 10^k]/10^k]];
(* one-line scientific notation, for printing only *)
lkSci[x_, d_: 3] := If[x == 0, "0", Module[{e = Floor[Log10[Abs[N[x, 30]]]]}, ToString[N[x/10^e, d]] <> "e" <> ToString[e]]];
