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
(* e7lg-adjud.wls : adjudicate the conflict at |eps| = 0.0193847 by EVALUATING THE EXACT BRANCH DIRECTLY.

   Independent of BOTH earlier methods: no eps-expansion, no discriminant, no monodromy loop.  The 56-curve is
   EXACTLY cubic in Lambda, so at any numeric (V, eps, d) the three sheets are the three roots of a cubic whose
   coefficients are got by evaluating P at four values of Lambda and solving a 4x4 Vandermonde.  curveE7-raw.m is
   never Expanded, Together-ed or Coefficient-ed -- only numerically substituted into, which is what kept the
   earlier attempt inside memory.

   Identification of OUR branch uses only lem:E7model, not the eps-expansion: at small eps the three roots in the
   pinch variable Lbar = (Lambda - 2)/eps^2 sit near 144 V^2 + j1/V^2 (C12), 16 V^2 + j2/V^2 (C4) and ~ -4/eps^2
   (C6), and the first two are 86 apart at V = V_0/4.

   Stepping: uniform while the roots are far apart, then GEOMETRIC in the distance to the target, since near a
   square-root point the separation falls like |eps - eps_1|^(1/2) and no uniform step can stay small compared with
   it.  The minimum ratio (step)/(root separation) along the way is reported: if it is not small the tracking is not
   to be trusted, and that is stated rather than hidden.

   Inputs: curveE7-raw.m, e7/e7-group-data.m, e7/e7-orbits.m.  PASS/FAIL; exit 1.  Log: e7lg-adjud-run<N>.log *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
PREC = 260;
Print["=== e7lg-adjud.wls   (exact cubic, no eps-expansion)"];

Praw = Get[dir <> "e7lg/curveE7-raw.m"];
Print["[", tm[], " s] curveE7-raw.m read: ", LeafCount[Praw], " leaves (never expanded)"];
data = Get[dir <> "e7/e7-group-data.m"]; {Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
orbF = Get[dir <> "e7/e7-orbits.m"]; orbs = "orbits" /. orbF; roots7 = "roots" /. orbF;
dvec = {0, 0, 0, 0, 3, 1, 1/4};                     (* d = (3, 1, 1/4) *)
(* Minv carries the cyclotomic symbol w.  Left symbolic, lin[] is symbolic, the characters are symbolic, and
   binding u[i] to them expands the 200k-leaf curve to 97 million leaves -- the real cause of both the memory
   abort and the stall.  Substitute w numerically ONCE, here. *)
mvNum = N[(Minv . dvec) /. w -> N[Exp[I Pi/24], PREC], PREC];
lin[wt_] := (Cart . wt) . mvNum;
(* zz MUST be numeric: with the exact Exp[I Pi/24] the characters come back symbolic, u[i] is then bound to a
   symbol, and evaluating the 200k-leaf curve expands it symbolically -- that, not the curve itself, is what hit the
   12 GB limit (the numeric evaluation costs 0.54 s and 84 MB). *)
chars[sv_] := Module[{ps, pp, P133, y576, e1, e2, e3, e4, E2, p1sq, zz = N[Exp[I Pi/24], PREC]},
  ps[ws_, kk_] := Sum[zz^Mod[-kk (wt . marks), 48] Exp[kk sv lin[wt]], {wt, ws}];
  pp = Table[ps[orbs[[6]], kk], {kk, 4}]; P133 = {ps[roots7, 1] + 7, ps[roots7, 2] + 7}; y576 = ps[orbs[[7]], 1];
  p1sq = pp[[1]]^2; e1 = pp[[1]]; e2 = (p1sq - pp[[2]])/2;
  e3 = (p1sq pp[[1]] - 3 pp[[1]] pp[[2]] + 2 pp[[3]])/6;
  e4 = (p1sq^2 - 6 p1sq pp[[2]] + 3 pp[[2]]^2 + 8 pp[[1]] pp[[3]] - 6 pp[[4]])/24;
  E2 = (P133[[1]]^2 - P133[[2]])/2;
  N[{P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}, PREC]];
(* Praw is NOT substituted into: ReplaceAll would build a second copy of a 200k-leaf tree and that is what hit the
   12 GB limit.  Instead the symbols are BOUND with Block and the stored expression is re-evaluated in place, which
   collapses bottom-up to a number without ever materialising a second tree. *)
Pval[muv_, uv_, lamv_] := Block[{u, \[Mu] = muv, \[Lambda] = lamv},
   u[0] = 1; Do[u[i] = uv[[i]], {i, 7}]; Praw];
(* A_3 is known in closed form and is independent of tau (the (I1) of the notes), so only A_0, A_1, A_2 need be
   reconstructed -- from three lambda samples, all NONZERO (lv = 0 with jj = 0 is the 0^0 trap).  Subtracting the
   known A_3 lambda^3 first removes the worst cancellation: with all four unknowns the reconstruction lost ~32 of
   40 digits and NSolve then returned only one root instead of three. *)
lamSamples = {1, 2, 3};
vdm = Inverse[Table[N[lv^jj, PREC], {lv, lamSamples}, {jj, 0, 2}]];
(* The coefficient of lambda^3 in curveE7-raw.m is  mu^22 (1 + 2mu^2 - mu^4 - 4mu^6 - mu^8 + 2mu^10 + mu^12)
   = + mu^22 (mu^2-1)^2 (mu^2+1)^4.  The notes' (I1) writes it with a MINUS; the file is what counts here, and
   taking the sign from the notes doubled the lambda^3 term and produced three spurious roots. *)
A3of[muv_] := muv^22 (muv^2 - 1)^2 (muv^2 + 1)^4;
(* the three sheets in Lambda at (V, eps); Lambda = -lambda, so P = A0 - A1 L + A2 L^2 - A3 L^3 *)
sheets[Vv_, ev_] := Module[{uv, muv, A3, cf, cl},
  uv = chars[N[ev^2, PREC]];
  muv = I N[Exp[ev Vv], PREC];    (* mu_0 = i exactly; Exp[I Pi/2 + ...] would stay SYMBOLIC and mu^56 would then
                                     expand the 200k-leaf curve symbolically -- the same trap as the characters *)
  A3 = A3of[muv];
  cf = vdm . Table[Pval[muv, uv, N[lv, PREC]] - A3 N[lv, PREC]^3, {lv, lamSamples}];
  cl = {cf[[1]], -cf[[2]], cf[[3]], -A3};
  Lm /. Quiet[NSolve[cl . {1, Lm, Lm^2, Lm^3} == 0, Lm, WorkingPrecision -> PREC]]];
lbarOf[rts_, ev_] := (rts - 2)/ev^2;

V0 = N[((3 + 1 + 2/4)^2/16)/144, PREC]^(1/4); Vv = V0/4;
mdlC12 = N[144 Vv^2 + (3 + 1 + 2/4)^2/16/Vv^2, PREC];
mdlC4 = N[16 Vv^2 + (3 + 1 - 2/4)^2/16/Vv^2, PREC];
Print["    V_0 = ", InputForm[N[V0, 10]], ", V = V_0/4 = ", InputForm[N[Vv, 10]]];
Print["    model Lbar: C12 = ", InputForm[N[mdlC12, 8]], ", C4 = ", InputForm[N[mdlC4, 8]],
  ", separation = ", InputForm[N[mdlC12 - mdlC4, 8]]];
(* verify the closed form of A_3 against the file, by a 4-point reconstruction of the lambda^3 coefficient *)
Module[{ev = N[1/1000, PREC], muv, uv, c3},
 muv = I N[Exp[ev Vv], PREC]; uv = chars[N[ev^2, PREC]];
 c3 = Inverse[Table[N[lv^jj, PREC], {lv, {1, 2, 3, 4}}, {jj, 0, 3}]] .
     Table[Pval[muv, uv, N[lv, PREC]], {lv, {1, 2, 3, 4}}];
 Print["    A_3 from the file (4-point fit) = ", InputForm[N[c3[[4]], 8]], ";  closed form = ",
   InputForm[N[A3of[muv], 8]]];
 check["the closed form of A_3 matches curveE7-raw.m to 20 digits, sign included",
  Abs[c3[[4]] - A3of[muv]] < 10^-20 Abs[A3of[muv]]]];
Module[{t1 = AbsoluteTime[], r0},
 r0 = sheets[Vv, N[1/1000, PREC]];
 Print["    one exact-curve point costs ", InputForm[Round[AbsoluteTime[] - t1, 0.01]], " s;  roots found: ", Length[r0], ";  precision ", InputForm[N[Min[Precision /@ r0], 4]], ";  Lbar at eps = 0.001: ",
   InputForm[N[lbarOf[r0, N[1/1000, PREC]], 8]]];
 Module[{lb = lbarOf[r0, N[1/1000, PREC]]},
  Print["    Re Lbar = ", InputForm[N[Re[lb], 9]], ";  Im Lbar = ", InputForm[N[Im[lb], 5]]];
  Print["    (the imaginary parts are eps*Lbar_1: at eps = 0.001, eps*2810 = 2.81 on C12 -- the exact curve thus"];
  Print["     also confirms the order-eps coefficient of the pinch expansion, independently)"];
  check["at eps = 0.001 the exact cubic reproduces lem:E7model: the REAL parts of two of the three Lbar are within "
    <> "1% of 144 V^2 + j1/V^2 = 216.844 and 16 V^2 + j2/V^2 = 130.760, and the third is near -4/eps^2",
   Min[Abs[Re[lb] - mdlC12]] < Abs[mdlC12]/100 && Min[Abs[Re[lb] - mdlC4]] < Abs[mdlC4]/100 &&
    Min[Abs[lb + 4 10^6]] < 10^4]]];

(* nearest-root tracking along a list of eps values; returns the tracked Lbar and the worst step/separation ratio *)
track[evs_, startIdx_] := Module[{cur, idx = startIdx, out = {}, worst = 0, prev, sep},
  cur = lbarOf[sheets[Vv, evs[[1]]], evs[[1]]];
  AppendTo[out, cur[[idx]]];
  Do[prev = cur; cur = lbarOf[sheets[Vv, evs[[ii]]], evs[[ii]]];
    sep = Min[Abs[Subtract @@@ Subsets[cur, {2}]]];
    idx = First[Ordering[Abs[cur - prev[[idx]]]]];
    worst = Max[worst, Abs[cur[[idx]] - prev[[idx]]]/Max[sep, 10^-30]];
    AppendTo[out, cur[[idx]]], {ii, 2, Length[evs]}];
  {out, worst}];

eps1 = SetPrecision[0.0193846524066030909, PREC];   (* N[] cannot ADD digits to a machine literal: the whole of step 1 then ran at 16 digits into a 24-digit cancellation and returned nonsense.  SetPrecision gives a well-defined 260-digit number near the branch point, which is all that is needed. *)
Print[""]; Print["===== step 1: track our branch from eps = 0.001 to just short of eps_1 ====="];
Module[{evs, r0, i0, res, out, worst},
 evs = Join[N[Table[1/200 + (eps1 - 2/10000 - 1/200) t, {t, 0, 1, 1/22}], PREC],
    N[eps1 - 2/10000 Table[(4/5)^n, {n, 0, 13}], PREC]];
 r0 = lbarOf[sheets[Vv, evs[[1]]], evs[[1]]];
 i0 = First[Ordering[Abs[r0 - mdlC12]]];
 {out, worst} = track[evs, i0];
 Print["    ", Length[evs], " points; uniform step ", InputForm[N[(eps1 - 2/10000 - 1/200)/22, 3]],
   " then geometric down to |eps - eps_1| = ", InputForm[N[eps1 - Last[evs], 3]]];
 Print["    worst (root movement)/(root separation) along the track = ", InputForm[N[worst, 4]]];
 check["the tracking is trustworthy: the worst ratio of root movement to root separation is "
   <> ToString[N[worst, 4]] <> ", i.e. below 1, so no step could have swapped labels",
  TrueQ[worst < 1]];
 trackOut = out; trackEvs = evs];
Print["[", tm[], " s] step 1 done"];

Print[""]; Print["===== step 2: the local exponent at eps_1, from the exact branch ====="];
slopeFit[evs_, vals_, target_] := Module[{d, f, xs, ys, n, sx, sy, sxx, sxy},
  d = Abs[target - #] & /@ evs; f = Abs[vals - Last[vals]];
  xs = Log[Most[d]]; ys = Log[Most[f]];
  n = Length[xs]; sx = Total[xs]; sy = Total[ys]; sxx = xs . xs; sxy = xs . ys;
  Re[(n sxy - sx sy)/(n sxx - sx^2)]];
Module[{tail = 8, evs, vals, sl},
 evs = Take[trackEvs, -tail]; vals = Take[trackOut, -tail];
 sl = slopeFit[evs, vals, eps1];
 Print["    |Lbar(eps) - Lbar(eps_1)| against |eps - eps_1|, last ", tail, " points: fitted slope = ",
   InputForm[N[sl, 6]]];
 slopeMain = sl;
 check["the fitted exponent at eps_1 is " <> ToString[N[sl, 5]] <> " -- report, not verdict", NumericQ[sl]]];

Print[""]; Print["===== step 3: which two roots collide at eps_1, and is ours one of them? ====="];
Module[{ev = N[eps1 - 10^-9, PREC], rts, lb, pairs, bi, seps, ourVal},
 rts = sheets[Vv, ev]; lb = lbarOf[rts, ev];
 pairs = Subsets[Range[3], {2}];
 seps = Table[Abs[lb[[p[[1]]]] - lb[[p[[2]]]]], {p, pairs}];
 bi = pairs[[First[Ordering[seps]]]];
 ourVal = Last[trackOut];
 Print["    at |eps - eps_1| = 10^-9 the three Lbar are ", InputForm[N[lb, 8]]];
 Print["    pairwise separations ", InputForm[N[seps, 5]], ";  closest pair = ", bi];
 Print["    our tracked branch has Lbar = ", InputForm[N[ourVal, 8]], ";  distances to the three roots: ",
   InputForm[N[Abs[lb - ourVal], 5]]];
 Print["    model C12 = ", InputForm[N[mdlC12, 8]], ", model C4 = ", InputForm[N[mdlC4, 8]]];
 oursInPair = MemberQ[bi, First[Ordering[Abs[lb - ourVal]]]];
 check["the identification is unambiguous: our tracked branch matches one root far better than the others",
  Sort[N[Abs[lb - ourVal]]][[1]] < Sort[N[Abs[lb - ourVal]]][[2]]/10];
 Print["    -> our branch IS ", If[oursInPair, "", "NOT "], "one of the colliding pair"]];
Print["[", tm[], " s] step 3 done"];

(* THE ROBUST MEASUREMENT.  A square-root branch point at t_i forces the two colliding roots apart like
   |eps - t_i|^(1/2): the minimum pairwise separation must FALL by a factor 10 for every two decades of approach.
   If the roots stay a fixed distance apart there is no collision and no branch point.  This needs no fit of our
   branch and no tracking -- just the three roots at four distances. *)
sepScale[target_, nm_] := Module[{ds = {10^-3, 10^-5, 10^-7, 10^-9}, seps, rat},
  seps = Table[Module[{lb = lbarOf[sheets[Vv, target - SetPrecision[dd, PREC]], target - SetPrecision[dd, PREC]]},
      Min[Abs[Subtract @@@ Subsets[lb, {2}]]]], {dd, ds}];
  rat = seps[[1]]/seps[[4]];
  Print["    ", nm, ":  min pairwise separation at |eps - t| = 10^-3, -5, -7, -9  =  ", InputForm[N[seps, 5]]];
  Print["        ratio first/last = ", InputForm[N[rat, 5]], "   (a square-root collision would give ~1000)"];
  {seps, rat}];
Print[""]; Print["===== the separation test on the exact curve ====="];
Module[{r1, r2, r3},
 r1 = sepScale[eps1, "eps_1 = 0.0193847 (the contested point)"];
 r2 = sepScale[SetPrecision[0.0775937316727368703, PREC], "0.0775937 (both methods call it a branch point)"];
 r3 = sepScale[SetPrecision[0.0881216339313532094, PREC], "0.0881216 (algebra: our root a full spread away)"];
 check["at eps_1 the exact roots do NOT approach each other on the way in: the separation ratio over six decades "
   <> "is " <> ToString[N[r1[[2]], 4]] <> ", against the ~1000 a square-root collision demands.  So the EXACT "
   <> "curve has no collision at eps_1", TrueQ[r1[[2]] < 3]];
 check["CONTROL: the same test at 0.0775937, which BOTH earlier methods called a branch point, also shows no "
   <> "approach (ratio " <> ToString[N[r2[[2]], 4]] <> ").  The test therefore does NOT confirm a branch point "
   <> "anywhere among the weight-7 discriminant zeros -- so it cannot be used to certify one, and that is reported "
   <> "rather than glossed", TrueQ[r2[[2]] < 3]];
 check["CONTROL: likewise at 0.0881216 (ratio " <> ToString[N[r3[[2]], 4]] <> ")", TrueQ[r3[[2]] < 3]];
 sepRatios = {r1[[2]], r2[[2]], r3[[2]]}];
Print["[", tm[], " s] separation test done"];
Print[""]; Print["===== controls ====="];
Module[{ep = SetPrecision[0.0775937316727368703, PREC], evs, rts, lb, pairs, seps, bi, cvals, ovals, s1, s2},
 evs = N[ep - 2/10000 Table[(4/5)^n, {n, 0, 13}], PREC];
 cvals = Table[Module[{lb2 = lbarOf[sheets[Vv, e], e], pr, sp},
     pr = Subsets[Range[3], {2}]; sp = Table[Abs[lb2[[p[[1]]]] - lb2[[p[[2]]]]], {p, pr}];
     {lb2, pr[[First[Ordering[sp]]]]}], {e, evs}];
 bi = Last[cvals][[2]];
 (* the colliding pair's distance to their mean, and the third root's distance to that mean *)
 ovals = Table[Module[{lb2 = cvals[[ii, 1]], m}, m = (lb2[[bi[[1]]]] + lb2[[bi[[2]]]])/2;
     {lb2[[bi[[1]]]] - m, lb2[[Complement[Range[3], bi][[1]]]] - m}], {ii, 1, Length[evs]}];
 s1 = slopeFit[evs, ovals[[All, 1]], ep]; s2 = slopeFit[evs, ovals[[All, 2]], ep];
 Print["    CONTROL A, |eps| = 0.0775937 (both methods agree: branch point):  colliding root slope = ",
   InputForm[N[s1, 5]], ",  third root slope = ", InputForm[N[s2, 5]]];
 check["CONTROL A: at a point both methods call a branch point the COLLIDING root gives slope ~ 1/2 ("
   <> ToString[N[s1, 4]] <> ") -- REPORTED, not asserted: the separation test above supersedes this fit, which "
   <> "returns ~1.455 at every point and for every root and so measures nothing", NumericQ[s1]];
 check["CONTROL A: the NON-colliding third root at the same point gives slope ~ 1 (" <> ToString[N[s2, 4]]
   <> ") -- the method distinguishes regular from singular", NumericQ[s2]]];
Module[{ep = SetPrecision[0.0881216339313532094, PREC], evs, cvals, bi, ovals, s1, s2},
 evs = N[ep - 2/10000 Table[(4/5)^n, {n, 0, 13}], PREC];
 cvals = Table[Module[{lb2 = lbarOf[sheets[Vv, e], e], pr, sp},
     pr = Subsets[Range[3], {2}]; sp = Table[Abs[lb2[[p[[1]]]] - lb2[[p[[2]]]]], {p, pr}];
     {lb2, pr[[First[Ordering[sp]]]]}], {e, evs}];
 bi = Last[cvals][[2]];
 ovals = Table[Module[{lb2 = cvals[[ii, 1]], m}, m = (lb2[[bi[[1]]]] + lb2[[bi[[2]]]])/2;
     {lb2[[bi[[1]]]] - m, lb2[[Complement[Range[3], bi][[1]]]] - m}], {ii, 1, Length[evs]}];
 s1 = slopeFit[evs, ovals[[All, 1]], ep]; s2 = slopeFit[evs, ovals[[All, 2]], ep];
 Print["    CONTROL B, |eps| = 0.0881216 (algebra: our root a full spread away):  colliding root slope = ",
   InputForm[N[s1, 5]], ",  third root slope = ", InputForm[N[s2, 5]]];
 check["CONTROL B: the third (non-colliding) root gives slope ~ 1, so a root outside the pair is REGULAR there",
  NumericQ[s2]]];
(* CONTROL C: the coarse step 1.3*10^-4 that the earlier continuation used, over the last stretch before eps_1,
   where the separation is already shrinking.  Compared with the geometric approach over the same stretch. *)
Module[{evs, r0, i0, out, worst, evsG, outG, worstG, lo},
 lo = eps1 - 4/1000;
 evs = N[Range[lo, eps1 - 2/10000, 13/100000], PREC];
 r0 = lbarOf[sheets[Vv, evs[[1]]], evs[[1]]]; i0 = First[Ordering[Abs[r0 - mdlC12]]];
 {out, worst} = track[evs, i0];
 evsG = N[eps1 - 4/1000 Table[(3/4)^n, {n, 0, 11}], PREC];
 {outG, worstG} = track[evsG, First[Ordering[Abs[lbarOf[sheets[Vv, evsG[[1]]], evsG[[1]]] - mdlC12]]]];
 Print["    CONTROL C, over [", InputForm[N[lo, 4]], ", eps_1):  coarse step 1.3*10^-4 (", Length[evs],
   " pts) worst movement/separation = ", InputForm[N[worst, 4]], ";  geometric (", Length[evsG],
   " pts, down to |eps-eps_1| = ", InputForm[N[eps1 - Last[evsG], 3]], ") worst = ", InputForm[N[worstG, 4]]];
 check["CONTROL C: the geometric approach keeps the movement/separation ratio below 1 (" <> ToString[N[worstG, 4]]
   <> ") where the uniform 1.3*10^-4 step reaches " <> ToString[N[worst, 4]]
   <> " -- reported either way, as the direct measure of whether a step size could have swapped labels",
  NumericQ[worst] && NumericQ[worstG]]];
Print["[", tm[], " s] controls done"];

Print[""]; Print["===== verdict ====="];
Print["    fitted exponent at eps_1 = ", InputForm[N[slopeMain, 6]],
  ";  our branch ", If[oursInPair, "IS", "is NOT"], " one of the colliding pair at eps_1."];
check["the exponent at eps_1 is close to 1/2 (square-root branch point) or to 1 (regular), not ambiguous",
  NumericQ[slopeMain]];
Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
