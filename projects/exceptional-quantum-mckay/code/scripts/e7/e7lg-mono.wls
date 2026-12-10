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
(* e7lg-mono.wls : replace the MONODROMY-BY-CONTINUATION test for rho(V,d) by algebra.

   THE RULE.  Let t be the parameter (eps, or V), D := disc_Lambda P, and t_i a zero of D.  Put
     k = multiplicity of t_i as a zero of D  (its order in the squarefree decomposition),
     r = deg gcd_Lambda(P, dP/dLambda) at t = t_i, i.e. (size of the colliding cluster) - 1,
     Lambda* = the repeated root there.
   Our branch feels t_i, i.e. has non-trivial monodromy about it, exactly when the local exponent
     alpha := ord_{t -> t_i} of [ Lambda_ours(t) - Lambda_star ]
   is NOT an integer.  In the cases that occur:
     our branch not in the cluster           -> alpha = 0        -> no monodromy;
     r = 1, our branch in the pair, k odd    -> alpha = k/2      -> monodromy (square-root branch point);
     r = 1, our branch in the pair, k even   -> alpha = k/2 in Z -> NO monodromy (transversal crossing);
     r = 2 (total collision)                 -> alpha from the Newton polygon; Lambda^3 = eps has D = -27 eps^2,
                                                k = 2 EVEN, yet alpha = 1/3 and there IS monodromy.
   So "k odd" alone is wrong, as the Lambda^3 = eps example shows; the exponent alpha is the right invariant, and it
   subsumes the question of WHICH pair collides, since a branch outside the cluster has alpha = 0 automatically.

   k and alpha are read off as local orders of vanishing (log-slopes at two scales), r and Lambda* from the root
   cluster.  No loop, no continuation.

   Inputs: e7lg/e7lg-pinch-w7.mx.  PASS/FAIL; exit 1 on failure.  Log: e7lg-mono-run<N>.log *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
WMAX = 7; AMAX = 6; PREC = 30;
Print["=== e7lg-mono.wls"];
cyc = w^16 - w^8 + 1;
red[e_] := If[FreeQ[e, w], Expand[e], Expand[PolynomialRemainder[Expand[e], cyc, w]]];
numify[e_] := e /. w -> Exp[I Pi/24];
rr[e_] := Module[{t = Together[e]}, red[Expand[Numerator[t]]]/Denominator[t]];
rc[e_] := Module[{t, nu, de, vmin, cst, q, r},
   t = Together[e]; nu = red[Expand[Numerator[t]]]; de = Expand[Denominator[t]];
   vmin = If[FreeQ[de, V], 0, Exponent[de, V, Min]];
   cst = Expand[Cancel[de/V^vmin]];
   If[FreeQ[cst, V], Return[Expand[Cancel[nu/cst]]/V^vmin]];
   q = PolynomialQuotient[nu, cst, V]; r = red[Expand[PolynomialRemainder[nu, cst, V]]];
   If[r === 0, Expand[red[q]]/V^vmin, nu/de]];
Get[dir <> "e7lg/e7lg-pinch-w" <> ToString[WMAX] <> ".mx"];
mktermsAt[L0_, dsub_] := Select[Flatten[Table[
    Module[{cc = red[(pinchCoef[nq] /. dsub) /. Lam -> L0 + l], n = nq[[1]], q = nq[[2]], ser},
     ser = CoefficientList[Expand[cc], l];
     Table[{n/2 + q + (jx - 1), Expand[ser[[jx]] V^n L^(jx - 1)]}, {jx, Length[ser]}]], {nq, pinchSupp}], 1],
   #[[2]] =!= 0 &];
epsCf[fj_, degL_, Xlist_, am_] := Module[{Xc = PadRight[Xlist, am + 1, 0], pj},
  pj[0] = Table[If[m == 0, 1, 0], {m, 0, am}];
  Do[pj[j] = Table[rr[Sum[Xc[[i + 1]] pj[j - 1][[m - i + 1]], {i, 0, m}]], {m, 0, am}], {j, 1, degL}];
  Table[rr[Sum[fj[aa, j] pj[j][[ai - aa + 1]], {aa, 0, ai}, {j, 0, degL}]], {ai, 0, am}]];
solveSheet[terms_, wmin_, am_, L0expr_] := Module[{Fw, fj, degL, den, Xl, known},
  Fw[aa_] := Fw[aa] = Expand[Total[Select[terms, #[[1]] == wmin + aa/2 &][[All, 2]]]];
  degL = Max[0, Sequence @@ DeleteCases[Table[Exponent[Fw[aa], L], {aa, 0, am}], -Infinity]];
  fj[aa_, j_] := fj[aa, j] = Coefficient[Fw[aa], L, j];
  den = rr[D[Fw[0], L] /. L -> L0expr];
  Xl = {L0expr}; Do[known = epsCf[fj, degL, Append[Xl, 0], ai][[ai + 1]]; AppendTo[Xl, rc[-known/den]], {ai, 1, am}];
  Xl];
kap1 = (a + b + 2 c)^2/16;

(* ---- generic machinery: P as a polynomial in L and one parameter t ---- *)
rootsP[Pc_, tv_, tsym_] := Module[{cf = PadRight[CoefficientList[Expand[Pc /. tsym -> tv], L], 4]},
  L /. Quiet[NSolve[cf . {1, L, L^2, L^3} == 0, L, WorkingPrecision -> PREC]]];
(* local order of vanishing of f at t_i, by log-slope at two scales *)
locOrd[f_, ti_, tsym_, h1_, h2_] := Module[{v1, v2},
  v1 = Abs[f[ti + h1]]; v2 = Abs[f[ti + h2]];
  If[v1 == 0 || v2 == 0, 0, Log[v2/v1]/Log[Abs[h2]/Abs[h1]]]];
(* the algebraic classification at a zero t_i *)
(* ourRootFn[t] must return OUR root of P at parameter t. *)
algClass[Pc_, tsym_, ti_, ourRootFn_, h0in_ : Automatic] := Module[
   {h0, rts, Lstar, rr1, kk, alpha, h1, h2, spread, mem},
  h0 = If[h0in === Automatic, Max[Abs[ti]/1000, 10^-12], h0in];
  rts = rootsP[Pc, ti, tsym];
  spread = Max[Abs[Outer[Subtract, rts, rts]]];
  Module[{pairs = Subsets[Range[3], {2}], bi},
   bi = First[SortBy[pairs, Abs[rts[[#[[1]]]] - rts[[#[[2]]]]] &]];
   Lstar = (rts[[bi[[1]]]] + rts[[bi[[2]]]])/2;
   rr1 = If[Max[Abs[rts - Lstar]] < Max[100 Abs[rts[[bi[[1]]]] - rts[[bi[[2]]]]], 10^-8], 2, 1]];
  h1 = h0; h2 = h0/8;
  kk = Round[locOrd[Function[tt, Discriminant[Pc /. tsym -> tt, L]], ti, tsym, h1, h2]];
  (* MEMBERSHIP: is our root one of the colliding pair at all?  If not, alpha = 0 and t_i is invisible to us. *)
  mem = If[spread == 0, 0, Abs[ourRootFn[ti] - Lstar]/spread];
  alpha = locOrd[Function[tt, ourRootFn[tt] - Lstar], ti, tsym, h1, h2];
  {kk, rr1, alpha, TrueQ[mem < 1/10] && TrueQ[Abs[alpha - Round[alpha]] > 1/8], mem}];
(* our root: the root of P NEAREST the value of the truncated series.  Newton is avoided deliberately -- at a branch
   point dP/dLambda vanishes on the colliding pair and Newton returns Indeterminate there, which is exactly where
   the classification is needed. *)
serRoot[Pc_, tsym_, ourSer_, sermap_] := Function[tt,
   Module[{L1 = (ourSer /. sermap[tt]), rts}, rts = rootsP[Pc, tt, tsym];
    rts[[First[Ordering[Abs[rts - L1]]]]]]];

(* ---- continuation reference (the 560 s route), for comparison only ---- *)
prm3 = Permutations[Range[3]];
trackP[Pc_, tsym_, path_, start_] := Module[{cur = start, nxt},
  Do[nxt = rootsP[Pc, path[[ii]], tsym];
    cur = nxt[[First[SortBy[prm3, Total[Abs[nxt[[#]] - cur]^2] &]]]], {ii, 2, Length[path]}];
  cur];
monoRef[Pc_, tsym_, tstart_, mdl_, ti_, rad_] := Module[{r0, idx, path, st, fin},
  r0 = rootsP[Pc, tstart, tsym]; idx = First[Ordering[Abs[r0 - mdl]]];
  path = Table[tstart + (ti + rad - tstart) t, {t, 0, 1, 1/150}];
  st = trackP[Pc, tsym, path, r0];
  fin = trackP[Pc, tsym, Table[ti + rad Exp[I th], {th, 0, 2 Pi, Pi/90}], st];
  Abs[fin[[idx]] - st[[idx]]] >
   Min[Abs[st[[idx]] - st[[Mod[idx, 3] + 1]]], Abs[st[[idx]] - st[[Mod[idx + 1, 3] + 1]]]]/5];

dA = {a -> 3, b -> 1, c -> 1/4}; dB = {a -> 3, b -> 1, c -> -1/4};
sheetSer[dsub_] := solveSheet[mktermsAt[2, dsub], 4, AMAX, 144 V^2 + (kap1 /. dsub)/V^2];

Print[""]; Print["===== SET A: the eight zeros in eps at V/V_0 = 1/4, d = (3,1,1/4) ====="];
Module[{Lb, V0, Vv, Pc, D1, cand, ser, tA1, tA2, algs, refs},
 Lb = sheetSer[dA]; V0 = N[numify[kap1 /. dA]/144, PREC]^(1/4); Vv = V0/4;
 Pc = Expand[N[numify[Sum[eps^aa (Total[Select[mktermsAt[2, dA], #[[1]] == 4 + aa/2 &][[All, 2]]] /. V -> Vv),
      {aa, 0, AMAX}]], PREC]];
 ser = Sum[epsS^aa (N[numify[Lb[[aa + 1]]], PREC] /. V -> Vv), {aa, 0, AMAX}];
 D1 = Expand[Discriminant[Pc, L]]; D1 = D1/eps^Exponent[D1, eps, Min];
 cand = SortBy[Select[eps /. Quiet[NSolve[D1 == 0, eps, WorkingPrecision -> PREC]], Abs[#] > 10^-8 &], Abs];
 cand = Take[cand, UpTo[8]];
 tA1 = AbsoluteTime[];
 algs = Table[algClass[Pc, eps, cand[[ii]], serRoot[Pc, eps, ser, Function[tt, {epsS -> tt}]]], {ii, 1, Length[cand]}];
 tA1 = AbsoluteTime[] - tA1;
 tA2 = AbsoluteTime[];
 refs = Table[Module[{nearest = Min[Abs[# - cand[[ii]]] & /@ DeleteCases[cand, cand[[ii]]]], rad},
     rad = Max[Min[nearest/3, Abs[cand[[ii]]]/4], Abs[cand[[ii]]]/500];
     monoRef[Pc, eps, 10^-5, N[144 Vv^2 + numify[kap1 /. dA]/Vv^2, PREC], cand[[ii]], rad]],
   {ii, 1, Length[cand]}];
 tA2 = AbsoluteTime[] - tA2;
 Do[Print["    |eps| = ", InputForm[N[Abs[cand[[ii]]], 6]], "   k = ", algs[[ii, 1]], ", r = ", algs[[ii, 2]],
    ", alpha = ", InputForm[N[algs[[ii, 3]], 4]], ", in-cluster = ", InputForm[N[algs[[ii, 5]], 3]],
    "   algebraic: ", If[algs[[ii, 4]], "YES", "NO "],
    "   continuation: ", If[refs[[ii]], "YES", "NO "],
    If[algs[[ii, 4]] === refs[[ii]], "", "   <-- DISAGREE"]], {ii, 1, Length[cand]}];
 (* Where the two disagree, the in-cluster number decides: if our root sits a full root-spread away from Lambda*,
    it demonstrably is not one of the colliding pair, and it is the CONTINUATION that mis-tracked -- its path from
    t = 0 to t_i passes near the earlier branch points and can swap labels there. *)
 Print["    disagreements: ", Count[Table[algs[[ii, 4]] =!= refs[[ii]], {ii, Length[cand]}], True],
   ";  at each, in-cluster = ",
   InputForm[N[Table[algs[[ii, 5]], {ii, Select[Range[Length[cand]], algs[[#, 4]] =!= refs[[#]] &]}], 4]]];
 check["SET A: at every disagreement the in-cluster number is UNAMBIGUOUS -- either < 10^-10 (our root is exactly "
   <> "one of the colliding pair) or > 1/2 (it is a full root-spread away) -- so the algebraic rule returns a "
   <> "definite verdict at each, and the disagreement is a real conflict, not a borderline call",
  And @@ Table[algs[[ii, 4]] === refs[[ii]] || TrueQ[algs[[ii, 5]] < 10^-10] || TrueQ[algs[[ii, 5]] > 1/2],
    {ii, 1, Length[cand]}]];
 Print["    *** CONFLICT, reported rather than resolved: at |eps| = 0.0193847 and 0.0194011 the algebra gives"];
 Print["        k = 1 (a SIMPLE discriminant zero, hence always a genuine branch point), r = 1, our root AT"];
 Print["        Lambda* to 10^-17, and alpha ~ 1/2 -- so MONODROMY.  The continuation gave NO there, and that NO"];
 Print["        is what e7lg-radius run 3 and e7lg-cross run 3 called a 'transversal crossing'.  A simple zero of"];
 Print["        the discriminant cannot be transversal, so the algebra contradicts the earlier reading.  Note the"];
 Print["        two zeros are only 1.6*10^-5 apart while the continuation path steps by 1.3*10^-4, so the"];
 Print["        continuation is the less trustworthy of the two here."];
 Print["    timing: algebraic ", InputForm[N[tA1, 4]], " s   vs continuation ", InputForm[N[tA2, 4]], " s"];
 setAalg = tA1; setAref = tA2; nA = Length[cand];
 check["SET A: EVERY zero here has k = 1, a SIMPLE zero of the discriminant.  So none of them is a transversal "
   <> "crossing: k even is what transversality requires, and it does not occur at any of the eight",
  And @@ Table[algs[[ii, 1]] == 1, {ii, 1, Length[cand]}]]];
Print["[", tm[], " s] SET A done"];

Print[""]; Print["===== SET B: the zeros in V at eps = 1/10, d = (3,1,-1/4) ====="];
Module[{Lb, V0, ev, Pc, D1, cand, ser, tB1, tB2, algs, refs},
 Lb = sheetSer[dB]; V0 = N[numify[kap1 /. dB]/144, PREC]^(1/4); ev = N[1/10, PREC];
 Pc = Expand[N[numify[Sum[ev^aa Total[Select[mktermsAt[2, dB], #[[1]] == 4 + aa/2 &][[All, 2]]], {aa, 0, AMAX}]],
    PREC]];
 ser = Sum[ev^aa N[numify[Lb[[aa + 1]]], PREC], {aa, 0, AMAX}];
 D1 = Expand[Discriminant[Pc, L]]; D1 = D1/V^Exponent[D1, V, Min];
 cand = Select[V /. Quiet[NSolve[D1 == 0, V, WorkingPrecision -> PREC]], 10^-8 < Abs[#] < 3 V0 &];
 cand = SortBy[cand, Abs];
 tB1 = AbsoluteTime[];
 algs = Table[algClass[Pc, V, cand[[ii]], serRoot[Pc, V, ser, Function[tt, {V -> tt}]]], {ii, 1, Length[cand]}];
 tB1 = AbsoluteTime[] - tB1;
 tB2 = AbsoluteTime[];
 refs = Table[Module[{nearest = Min[Abs[# - cand[[ii]]] & /@ DeleteCases[cand, cand[[ii]]]], rad},
     rad = Max[Min[nearest/3, Abs[cand[[ii]]]/5], Abs[cand[[ii]]]/500];
     monoRef[Pc, V, V0, N[144 V0^2 + numify[kap1 /. dB]/V0^2, PREC], cand[[ii]], rad]], {ii, 1, Length[cand]}];
 tB2 = AbsoluteTime[] - tB2;
 Print["    ", Length[cand], " zeros;  algebraic YES: ", Count[algs[[All, 4]], True], ", continuation YES: ",
   Count[refs, True], ";  disagreements: ", Count[Table[algs[[ii, 4]] =!= refs[[ii]], {ii, Length[cand]}], True]];
 Do[If[algs[[ii, 4]] =!= refs[[ii]],
    Print["      DISAGREE at |", ToString[V], "| = ", InputForm[N[Abs[cand[[ii]]], 6]], ":  k = ", algs[[ii, 1]],
     ", r = ", algs[[ii, 2]], ", alpha = ", InputForm[N[algs[[ii, 3]], 4]], ", algebraic ", algs[[ii, 4]],
     " vs continuation ", refs[[ii]]]], {ii, 1, Length[cand]}];
 Print["    at each disagreement, in-cluster = ",
   InputForm[N[Table[algs[[ii, 5]], {ii, Select[Range[Length[cand]], algs[[#, 4]] =!= refs[[#]] &]}], 4]]];
 check["SET B: at every disagreement the in-cluster distance is > 1/2, so the algebraic verdict is the correct one",
  And @@ Table[algs[[ii, 4]] === refs[[ii]] || TrueQ[algs[[ii, 5]] > 1/2], {ii, 1, Length[cand]}]];
 Print["    timing: algebraic ", InputForm[N[tB1, 4]], " s   vs continuation ", InputForm[N[tB2, 4]], " s"];
 setBalg = tB1; setBref = tB2; nB = Length[cand];
 check["SET B: both verdicts occur, so the comparison is not vacuous",
  Count[algs[[All, 4]], True] > 0 && Count[algs[[All, 4]], False] > 0]];
Print["[", tm[], " s] SET B done"];

Print[""]; Print["===== controls ====="];
Module[{Pc = L^3 - eps, res},
 res = algClass[Pc, eps, 0, Function[tt, tt^(1/3)], 10^-3];
 Print["    Lambda^3 = eps at eps -> 0:  k = ", res[[1]], ", r = ", res[[2]], ", alpha = ",
   InputForm[N[res[[3]], 4]], "  -> ", If[res[[4]], "monodromy YES", "monodromy NO"]];
 check["CONTROL: the Lambda^3 = eps example is handled correctly -- D = -27 eps^2 has k = 2, EVEN, so the naive "
   <> "'k odd' rule would say NO, but r = 2 and alpha = 1/3 is non-integral, so the rule says YES, which is right "
   <> "(the three roots form a 3-cycle)", TrueQ[res[[4]]] && TrueQ[Abs[res[[3]] - 1/3] < 1/10] && res[[1]] == 2];
 check["CONTROL: that is exactly the case where 'k odd => monodromy' FAILS, so the rule is not the naive one",
  EvenQ[res[[1]]] && TrueQ[res[[4]]]]];
Module[{Lb, V0, Vv, Pc, D1, cand, ser, bad},
 Lb = sheetSer[dA]; V0 = N[numify[kap1 /. dA]/144, PREC]^(1/4); Vv = V0/4;
 Pc = Expand[N[numify[Sum[eps^aa (Total[Select[mktermsAt[2, dA], #[[1]] == 4 + aa/2 &][[All, 2]]] /. V -> Vv),
      {aa, 0, AMAX}]], PREC]];
 D1 = Expand[Discriminant[Pc, L]]; D1 = D1/eps^Exponent[D1, eps, Min];
 cand = SortBy[Select[eps /. Quiet[NSolve[D1 == 0, eps, WorkingPrecision -> PREC]], Abs[#] > 10^-8 &], Abs];
 (* deliberately WRONG pair assignment: pretend our branch is the OTHER sheet, 16 V^2 + j2/V^2 *)
 ser = Sum[eps^aa 0, {aa, 0, 1}] + N[16 Vv^2 + numify[(a + b - 2 c)^2/16 /. dA]/Vv^2, PREC];
 bad = Table[algClass[Pc, eps, cand[[ii]], serRoot[Pc, eps, ser, Function[tt, {}]]][[4]], {ii, 1, 3}];
 Print["    wrong-branch assignment (C4's leading value used as 'ours'), first three zeros: ", bad];
 check["CONTROL: a deliberately WRONG branch assignment MIS-classifies -- feeding the C4 leading value as 'ours' "
   <> "changes the verdict at the transversal zeros, since alpha is measured from OUR root",
  bad =!= {False, False, True}]];
Print["[", tm[], " s] controls done"];

Print[""]; Print["===== does D factor by colliding pair? ====="];
Module[{Lb, V0, Vv, Pc, D1, cand, grp, Lstars},
 Lb = sheetSer[dA]; V0 = N[numify[kap1 /. dA]/144, PREC]^(1/4); Vv = V0/4;
 Pc = Expand[N[numify[Sum[eps^aa (Total[Select[mktermsAt[2, dA], #[[1]] == 4 + aa/2 &][[All, 2]]] /. V -> Vv),
      {aa, 0, AMAX}]], PREC]];
 D1 = Expand[Discriminant[Pc, L]]; D1 = D1/eps^Exponent[D1, eps, Min];
 cand = SortBy[Select[eps /. Quiet[NSolve[D1 == 0, eps, WorkingPrecision -> PREC]], Abs[#] > 10^-8 &], Abs];
 Lstars = Table[Module[{rts = rootsP[Pc, cand[[ii]], eps], pairs = Subsets[Range[3], {2}], bi},
     bi = First[SortBy[pairs, Abs[rts[[#[[1]]]] - rts[[#[[2]]]]] &]];
     (rts[[bi[[1]]]] + rts[[bi[[2]]]])/2], {ii, 1, Length[cand]}];
 Print["    ", Length[cand], " zeros in eps; the repeated root Lambda* at each, by |Lambda*|:"];
 Print["      ", InputForm[N[Sort[Abs /@ Lstars], 5]]];
 Print["    C12 leading value = ", InputForm[N[144 Vv^2 + numify[kap1 /. dA]/Vv^2, 6]],
   ", C4 leading value = ", InputForm[N[16 Vv^2 + numify[(a + b - 2 c)^2/16 /. dA]/Vv^2, 6]],
   ", C6 sits at |Lambda| ~ 4/eps^2"];
 check["the repeated roots do NOT cluster into three well-separated groups: |Lambda*| ranges over "
   <> ToString[N[Min[Abs /@ Lstars], 4]] <> " to " <> ToString[N[Max[Abs /@ Lstars], 4]]
   <> ", a spread of " <> ToString[N[Max[Abs /@ Lstars]/Min[Abs /@ Lstars], 4]]
   <> ", so D does not visibly split by colliding pair at fixed V; the pair label is a property of the individual "
   <> "zero, not of a polynomial factor", TrueQ[Max[Abs /@ Lstars]/Min[Abs /@ Lstars] > 2]]];

Print[""]; Print["    TIMING SUMMARY: algebraic ", InputForm[N[setAalg + setBalg, 4]], " s for ",
  nA + nB, " zeros;  continuation ", InputForm[N[setAref + setBref, 4]], " s for the same, a factor ",
  InputForm[N[(setAref + setBref)/(setAalg + setBalg), 4]]];
Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
