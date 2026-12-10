(* link8-lib.wl -- agent c2-link (E8 large radius, stage C2, workflow 3 = lr8c23, 15 Oct 2026).
   The link of the C1 enclosures with the validated-tracker certificate: ball enclosures of the C1 first-order logs ell1_b(t1), exact
   bounds of E_b(t1), the link test (the E8 analogue of E6's asym-match.wl), the boundary test of the certificate's lemma H1, and the
   reconciliation with the principal-log lifts of LR8C1/v-kraw2.  Adapted from the E7 role's link-lib.wl (E7C3/c2-link/lib/link-lib.wl,
   sha256 2e12a69d...); every change is marked "e8".

   REQUIRES VTArith` (the pinned vt-arith.wl of the certified run, sha256 061327625220c84c..., loaded by the caller from the byte-identical
   copy lib/vt-arith.wl; the caller checks the hash).  Every quantity below is an exact rational / exact complex rational, or a VTArith
   ball {c, r} (closed disc |z - c| <= r, c exact, r exact >= 0, outward rounded).  The transcendental constants enter only through
   VTArith's certified series: pi (Machin), exp of an exact real (series + squaring), cos/sin (series, reduction by the pi ball),
   log of an exact positive rational (atanh series), each with an explicit remainder.  The principal Log(1 + w), |w| < 1/2, is the series
   sum_{k <= K} (-1)^(k+1) w^k/k with the remainder bound |w|^(K+1)/((K+1)(1 - |w|)) (lkLog1p).  No principal logarithm of a critical
   value is ever taken.
   Global symbols of the C1 data file: Global`s (the variable of Epoly), Global`r and Global`Qv[k] (the variables of c_b and of log
   lambda-star).  No Module local below is called s, r, t or Qv.                                                                      *)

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

(* e8: the path quantities as balls (C1 conventions, e8-enclosures-t5.m "conventions"): Q_k = e^{i pi marks_k/60} s^(2 d_k) =
   e^{2 pi i marks_k/120} e^{-d_k t}, r = e^{i pi/20} s = e^{2 pi i/40} e^{-t/2}; marks (2,4,6,5,4,3,2,3), d = (2,1,1,2,1,1,1,3) *)
lkMarks = {2, 4, 6, 5, 4, 3, 2, 3}; lkDD = {2, 1, 1, 2, 1, 1, 1, 3};
lkQBall[k_, tt_] := VTArith`bMul[VTArith`bCis2Pi[lkMarks[[k]]/120], VTArith`bExpR[-lkDD[[k]] tt]];
lkRBall[tt_] := VTArith`bMul[VTArith`bCis2Pi[1/40], VTArith`bExpR[-tt/2]];
lkEnv[tt_] := Association[Join[{Global`r -> lkRBall[tt]}, Table[Global`Qv[k] -> lkQBall[k, tt], {k, 8}]]];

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

(* THE LINK TEST at one time (unchanged from E7 but for the number of labels, which is read from the arguments).
   balls  : the nine tracker balls {z_j, rho_j} in tracker order;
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

(* e8: the certificate's continuity test at a piece boundary (lemma H1; the predicate okLFun of the pinned vtrack-assemble.wls, 9f008af4...,
   re-implemented here with the same vt-arith functions): for every label j the end ball of the earlier piece and the start ball of the later
   piece overlap with radii summing to < 1, and exp of different labels' balls are disjoint.  Returns {ok, the failing conditions}. *)
lkBoundary[ea_, sb_] := Module[{n = Length[ea], ov, ue, us, ex},
   If[! (ListQ[ea] && ListQ[sb] && Length[sb] == n), Return[{False, {"lengths"}}, Module]];
   ov = Table[{j, ! TrueQ[VTArith`bDisjoint[ea[[j]], sb[[j]]]] && TrueQ[ea[[j, 2]] + sb[[j, 2]] < 1]}, {j, n}];
   ue = VTArith`bExp /@ ea; us = VTArith`bExp /@ sb;
   If[MemberQ[Join[ue, us], $Failed], Return[{False, {"exp of a ball failed"}}, Module]];
   ex = Flatten[Table[If[i != j, {{i, j}, TrueQ[VTArith`bDisjoint[ue[[i]], us[[j]]]]}, Nothing], {i, n}, {j, n}], 1];
   {AllTrue[ov, Last] && AllTrue[ex, Last], Join[Map["overlap " <> ToString[#[[1]]] &, Select[ov, ! Last[#] &]], Map["exp-disjoint " <> ToString[#[[1]]] &, Select[ex, ! Last[#] &]]]}];

(* e8: the principal-log reconciliation.  For a ball {z, rho} and an integer k: is [Im z - rho, Im z + rho] - 2 pi k inside (-pi, pi)
   (certified with the pi ball)?  Then Arg exp(w) = Im w - 2 pi k for every w in the ball, i.e. Log exp(w) = w - 2 pi i k (principal). *)
lkPrincipalQ[{z_, rho_}, k_Integer] := Module[{piB = VTArith`bPi[], piLo, piHi, lo, hi},
   piLo = Re[piB[[1]]] - piB[[2]]; piHi = Re[piB[[1]]] + piB[[2]];
   lo = Im[z] - rho - 2 k piHi; hi = Im[z] + rho - 2 k piLo;     (* outward: 2 pi k enclosed by [2 k piLo, 2 k piHi] for k >= 0, swapped for k < 0 *)
   If[k < 0, lo = Im[z] - rho - 2 k piLo; hi = Im[z] + rho - 2 k piHi];
   TrueQ[lo > -piLo && hi < piLo]];
(* the shifted ball {z - 2 pi i k, rho} meets the exact closed rectangle reL x imL (exact; pi enclosed outward: the test passes only if
   the rectangle meets the ball for some value of pi in its enclosure, i.e. it is a NECESSARY condition when both enclose the same point) *)
lkMeetsRect[{z_, rho_}, k_Integer, reL_List, imL_List] := Module[{piB = VTArith`bPi[], cB, cx, cyLo, cyHi, dx, dyLo, dyHi, dy},
   cB = VTArith`bSub[{z, rho}, VTArith`bScale[piB, 2 I k]];           (* a ball containing z - 2 pi i k, radius rho + |2k| r_pi *)
   cx = Re[cB[[1]]];
   dx = Max[reL[[1]] - cx, 0, cx - reL[[2]]]; dy = Max[imL[[1]] - Im[cB[[1]]], 0, Im[cB[[1]]] - imL[[2]]];
   TrueQ[dx^2 + dy^2 <= cB[[2]]^2]];

(* e8: the majorant of |c_b(t)| along the path: c_b is a polynomial in Global`r, Global`Qv[1..8] with exact real coefficients;
   |r| = s, |Q_k| = s^(2 d_k), so |c_b| <= sum |a_e| s^(e_r + sum_k 2 d_k e_k) (a polynomial in s with non-negative coefficients) *)
lkCAbs[c_] := Module[{vars = Join[{Global`r}, Table[Global`Qv[k], {k, 8}]], cr},
   If[! (PolynomialQ[c, vars] && SubsetQ[vars, Variables[c]]), Print["ABORT  lkCAbs: c is not a polynomial in r, Qv[1..8] alone: ", InputForm[c]]; Abort[]];
   cr = CoefficientRules[c, vars];
   If[! AllTrue[cr[[All, 2]], MatchQ[#, _Integer | _Rational] &], Print["ABORT  lkCAbs: a coefficient is not an exact rational"]; Abort[]];
   Total[Map[Abs[#[[2]]] Global`s^(#[[1, 1]] + Sum[2 lkDD[[k]] #[[1, k + 1]], {k, 8}]) &, cr]]];

(* decimal rounding in a stated direction, for the data file and the log (the exponent is chosen numerically; the rounding is exact) *)
lkDown[x_, d_: 10] := If[x == 0, 0, Module[{k = d - 1 - Floor[Log10[Abs[N[x, 30]]]]}, Floor[x 10^k]/10^k]];
lkUp[x_, d_: 10] := If[x == 0, 0, Module[{k = d - 1 - Floor[Log10[Abs[N[x, 30]]]]}, Ceiling[x 10^k]/10^k]];
(* one-line scientific notation, for printing only *)
lkSci[x_, d_: 3] := If[x == 0, "0", Module[{e = Floor[Log10[Abs[N[x, 30]]]]}, ToString[N[x/10^e, d]] <> "e" <> ToString[e]]];

(* e8: the DATA reader of the pinned assembler (vtrack-assemble.wls 9f008af4..., e8s / e8s2, copied verbatim but for the names): the file
   is read as bytes and refused unless it is printable ASCII with no backslash but an escaped one or FormalZ/FormalV, and its inert parse
   has only System` data heads and atoms; else $Failed.  Used for the job results, start.m, start-theory.m and assembly.m. *)
lkSafeAllowed = {"HoldComplete", "List", "Association", "Rule", "Times", "Plus", "Power", "Rational", "Complex", "DirectedInfinity", "True", "False", "None", "Null", "I", "Infinity", SymbolName[\[FormalZ]], SymbolName[\[FormalV]]};
lkSafeFull = Map["System`" <> # &, lkSafeAllowed]; lkSafeCodes = Join[{9, 10, 13}, Range[32, 126]];
lkSafeParse[s0_] := Module[{s = s0, h}, If[! StringQ[s], Return[$Failed, Module]]; s = StringTrim[StringReplace[s, {"\\\r\n" -> "", "\\\n" -> "", "\r\n" -> "\n"}]];
   If[! SubsetQ[lkSafeCodes, Union[ToCharacterCode[s]]] || StringContainsQ[StringReplace[s, {"\\\\" -> "", "\\[FormalZ]" -> "", "\\[FormalV]" -> ""}], "\\"], Return[$Failed, Module]];
   h = Quiet[Check[ToExpression[s, InputForm, HoldComplete], $Failed]]; If[! MatchQ[h, HoldComplete[_]], Return[$Failed, Module]];
   If[! SubsetQ[lkSafeFull, Union[Cases[h, x_Symbol :> Context[Unevaluated[x]] <> SymbolName[Unevaluated[x]], {0, Infinity}, Heads -> True]]], Return[$Failed, Module]]; ReleaseHold[h]];
lkSafeGet[f_] := Module[{b = Quiet[Check[Global`pkgBinaryReadList[f, "Byte"], $Failed]]}, If[ListQ[b], lkSafeParse[FromCharacterCode[b]], $Failed]];
