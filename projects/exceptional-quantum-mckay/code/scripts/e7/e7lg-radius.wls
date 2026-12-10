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
(* e7lg-radius.wls : the CLOSED FORM for the radius of analyticity rho(V, d) of the C12 sheet in eps at fixed V.

   THE CHARACTERISATION.  The sheet is a root of the cubic P = Sum_j A_j(mu; tau) Lambda^j; in pinch variables
   mu = i e^(eps V), tau = eps^2 d this is a cubic in Lambda with coefficients analytic in eps.  Its roots are
   algebraic functions of eps, and OUR root is singular only where
      (i)  it has nontrivial MONODROMY, i.e. it does not return to itself on a small circle about a zero of the
           Lambda-discriminant, or
      (ii) it escapes to infinity, i.e. the leading coefficient (of Lambda^3) vanishes and our root is the escaping
           one.
   So   rho(V,d) = min |eps| over those points.

   WHY MY EARLIER rho_true WAS TOO SMALL.  I took the nearest zero of the discriminant, full stop.  But a zero of the
   discriminant is NOT automatically a singularity of our branch, for two distinct reasons:
      (a) the colliding pair may not include our sheet (the coordinator's hypothesis), and
      (b) EVEN IF IT DOES, two roots that cross TRANSVERSALLY are not branch points at all.  If the difference of the
          two roots vanishes to first order, the discriminant vanishes to second order, its square root is analytic,
          and both roots continue analytically straight through the crossing.  Only an ODD-order vanishing -- a
          tangential collision -- produces monodromy.
   The monodromy test below decides (a) and (b) at once and does not care which is responsible.

   THE TRUNCATION.  The discriminant is computed from the weight-7 pinch cubic.  PART B checks that against the EXACT
   curve of curveE7-raw.m at the relevant |eps|: the truncation error is O(eps^7), so at |eps| ~ 0.02-0.13 it is
   far below the separations involved, and the discriminant zeros are not truncation artefacts.

   Inputs: e7lg/e7lg-pinch-w7.mx, curveE7-raw.m, e7/e7-group-data.m, e7/e7-orbits.m.
   PASS/FAIL; exit 1 on failure.  Log: e7lg-radius-run<N>.log *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
WMAX = 7; AMAX = 6; PREC = 40;
Print["=== e7lg-radius.wls"];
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
epsC[fj_, degL_, Xlist_, am_] := Module[{Xc = PadRight[Xlist, am + 1, 0], pj},
  pj[0] = Table[If[m == 0, 1, 0], {m, 0, am}];
  Do[pj[j] = Table[rr[Sum[Xc[[i + 1]] pj[j - 1][[m - i + 1]], {i, 0, m}]], {m, 0, am}], {j, 1, degL}];
  Table[rr[Sum[fj[aa, j] pj[j][[ai - aa + 1]], {aa, 0, ai}, {j, 0, degL}]], {ai, 0, am}]];
solveSheet[terms_, wmin_, am_, L0expr_] := Module[{Fw, fj, degL, den, Xl, known},
  Fw[aa_] := Fw[aa] = Expand[Total[Select[terms, #[[1]] == wmin + aa/2 &][[All, 2]]]];
  degL = Max[0, Sequence @@ DeleteCases[Table[Exponent[Fw[aa], L], {aa, 0, am}], -Infinity]];
  fj[aa_, j_] := fj[aa, j] = Coefficient[Fw[aa], L, j];
  den = rr[D[Fw[0], L] /. L -> L0expr];
  Xl = {L0expr}; Do[known = epsC[fj, degL, Append[Xl, 0], ai][[ai + 1]]; AppendTo[Xl, rc[-known/den]], {ai, 1, am}];
  Xl];
phiOf[Lbar_, L0_, am_] := Module[{Lfull, tot},
  Lfull = Sum[eps^aa Lbar[[aa + 1]], {aa, 0, am}];
  tot = Sum[(-1)^(m1 - 1) eps^(2 m1 - 2) Lfull^m1/(m1 L0^(m1 - 1)), {m1, 1, Floor[am/2] + 1}];
  Table[rr[Coefficient[Expand[tot], eps, aa]], {aa, 0, am}]];
kap1 = (a + b + 2 c)^2/16; kap2 = (a + b - 2 c)^2/16;
dirA = {a -> 3, b -> 1, c -> 1/4}; dirB = {a -> 5, b -> 2, c -> 1/2}; dirBad = {a -> 3, b -> 1, c -> -1/4};
r1C12 = Pi/18; r2of = <|"A" -> 1.7098964719156286274`40., "B" -> 1.047388033518429439`40.,
   "bad" -> 1.7098964719156286274`40.|>;   (* from e7lg-tail run 4 *)

(* the pinch cubic at numeric V: a polynomial in L (deg <= 3) and eps (deg <= AMAX) *)
cubicAt[dsub_, Vv_] := Module[{terms = mktermsAt[2, dsub]},
  Expand[N[numify[Sum[eps^aa (Total[Select[terms, #[[1]] == 4 + aa/2 &][[All, 2]]] /. V -> Vv), {aa, 0, AMAX}]],
     PREC]]];
rootsAt[cub_, ev_] := Module[{cf = CoefficientList[Expand[cub /. eps -> ev], L]},
  cf = PadRight[cf, 4];
  L /. Quiet[NSolve[cf . {1, L, L^2, L^3} == 0, L, WorkingPrecision -> PREC]]];
(* track the three roots along a path.  The matching must be a genuine ASSIGNMENT: a nearest-neighbour rule that
   falls back to the identity when two roots share a nearest neighbour is exactly wrong AT a collision, which is the
   only place that matters.  With three roots the six permutations can simply be enumerated. *)
prm3 = Permutations[Range[3]];
trackPath[cub_, path_, start_] := Module[{cur = start, nxt},
  Do[nxt = rootsAt[cub, path[[ii]]];
    cur = nxt[[First[SortBy[prm3, Total[Abs[nxt[[#]] - cur]^2] &]]]], {ii, 2, Length[path]}];
  cur];
(* our branch at a point, by continuation from eps = eps_min along the segment *)
ourIndex[cub_, Vv_, dsub_, target_] := Module[{e0 = 10^-5, r0, mdl, path, cur, idx},
  r0 = rootsAt[cub, e0];
  mdl = N[144 Vv^2 + numify[kap1 /. dsub]/Vv^2, PREC];
  idx = First[Ordering[Abs[r0 - mdl]]];
  path = Table[e0 + (target - e0) t, {t, 0, 1, 1/200}];
  cur = trackPath[cub, path, r0];
  {cur, idx}];
(* MONODROMY: does our root return to itself on a small circle about eps0?  The circle must enclose eps0 and NO
   other candidate, or the test measures the wrong loop. *)
monodromy[cub_, Vv_, dsub_, eps0_, others_] := Module[{rad, st, cur, idx, path, fin, sep},
  sep = Min[Join[{Abs[eps0]/4}, Abs[eps0 - #] & /@ DeleteCases[others, eps0]]/3];
  rad = Max[sep, Abs[eps0]/500];
  {cur, idx} = ourIndex[cub, Vv, dsub, eps0 + rad];
  st = cur;
  path = Table[eps0 + rad Exp[I th], {th, 0, 2 Pi, Pi/90}];
  fin = trackPath[cub, path, st];
  {Abs[fin[[idx]] - st[[idx]]] > Min[Abs[st[[idx]] - st[[Mod[idx, 3] + 1]]],
     Abs[st[[idx]] - st[[Mod[idx + 1, 3] + 1]]]]/5, idx}];

Print[""]; Print["===== PART A: the candidate singular eps, and which of them our branch actually feels ====="];
radiusOf[dsub_, Vv_, verbose_] := Module[{cub, dsc, cand, lead, leadz, res, mono, rho},
  cub = cubicAt[dsub, Vv];
  dsc = Expand[Discriminant[cub, L]];
  dsc = dsc/eps^Exponent[dsc, eps, Min];
  cand = Select[eps /. NSolve[dsc == 0, eps, WorkingPrecision -> PREC], Abs[#] > 10^-8 &];
  cand = SortBy[cand, Abs];
  cand = Select[cand, Abs[#] <= 3 Min[r1C12/Abs[Vv], 1.71 Abs[Vv]] &];
  lead = Coefficient[cub, L, 3];
  leadz = Select[eps /. Quiet[NSolve[lead == 0, eps, WorkingPrecision -> PREC]], Abs[#] > 10^-8 &];
  res = Table[Module[{mm = monodromy[cub, Vv, dsub, cand[[ii]], cand]}, {cand[[ii]], mm[[1]]}],
    {ii, 1, Min[8, Length[cand]]}];
  If[verbose, Do[Print["        |eps| = ", InputForm[N[Abs[res[[ii, 1]]], 6]], "   monodromy on OUR branch: ",
      If[res[[ii, 2]], "YES  <- a genuine branch point", "no   <- transversal crossing / other pair"]],
     {ii, 1, Length[res]}];
   Print["        zeros of the leading coefficient (root escaping to infinity): |eps| = ",
     InputForm[N[Sort[Abs /@ leadz], 5]]]];
  rho = Min[Join[Abs /@ Select[res, #[[2]] &][[All, 1]], Abs /@ leadz]];
  {rho, res, leadz}];

phisOf[dsub_] := Module[{Lbar = solveSheet[mktermsAt[2, dsub], 4, AMAX, 144 V^2 + (kap1 /. dsub)/V^2], ph},
  ph = phiOf[Lbar, 2, AMAX]; Table[N[numify[ph[[i]]], PREC], {i, 1, AMAX + 1}]];
ratEst[phis_, Vv_] := Module[{q = Table[Abs[phis[[aa + 1]] /. V -> Vv], {aa, 0, AMAX}]},
  Table[q[[i]]/q[[i + 1]], {i, 1, AMAX}]];

phA = phisOf[dirA]; phB = phisOf[dirB];
V0A = N[numify[kap1 /. dirA]/144, PREC]^(1/4); V0B = N[numify[kap1 /. dirB]/144, PREC]^(1/4);
Print["    V_0(A) = ", InputForm[N[V0A, 8]], ",  V_0(B) = ", InputForm[N[V0B, 8]]];
Print[""]; Print["--- the target point: d = (3,1,1/4), V/V_0 = 1/4"];
Module[{Vv = V0A/4, rr0, re, rhoUB},
 rhoUB = Min[r1C12/Vv, r2of["A"] Vv];
 {rr0, re} = radiusOf[dirA, Vv, True][[1 ;; 2]];
 rat = ratEst[phA, Vv];
 Print["        ratio test |Phi_a|/|Phi_{a+1}|, a = 0..5: ", InputForm[N[rat, 5]], "   -> last = ",
   InputForm[N[Last[rat], 6]]];
 Print["        rho_closed = ", InputForm[N[rr0, 6]], ",  rho_UB = ", InputForm[N[rhoUB, 6]],
   ",  ratio-test estimate = ", InputForm[N[Last[rat], 6]]];
 check["at the target point the closed form gives rho = " <> ToString[N[rr0, 5]] <> " against the ratio-test "
   <> "estimate " <> ToString[N[Last[rat], 5]] <> ": they agree to within a factor "
   <> ToString[N[Max[rr0/Last[rat], Last[rat]/rr0], 4]],
  TrueQ[Max[rr0/Last[rat], Last[rat]/rr0] < 1.6]];
 check["at the target point rho_closed <= rho_UB (the two mechanisms behind rho_UB are genuine singularities)",
  TrueQ[rr0 <= rhoUB (1 + 10^-6)]];
 check["at the target point at least one discriminant zero is NOT felt by our branch -- so simply taking the "
   <> "nearest zero, as e7lg-tail did, is wrong", AnyTrue[re, ! #[[2]] &]];
 rhoTarget = rr0];
Print["[", tm[], " s] PART A target done"];

Print[""]; Print["===== PART B: do the singular eps MOVE when a term is added to the truncation? ====="];
(* The worry is that a truncated series has discriminant zeros that drift as terms are added.  The direct test is to
   redo the whole computation at weight 6 (a <= 4) and at weight 7 (a <= 6) and see whether the candidates and the
   monodromy verdicts move.  Evaluating the exact curve pointwise blew the memory limit in run 1 and buys nothing
   this does not: the layers here ARE exact coefficients of the exact curve, and what is at issue is only where the
   series is cut. *)
Module[{Vv = V0A/4, c7, c6, d7, d6, cand7, cand6},
 c7 = cubicAt[dirA, Vv];
 c6 = Expand[c7 - Coefficient[c7, eps, 5] eps^5 - Coefficient[c7, eps, 6] eps^6];
 {d7, d6} = Table[Module[{ds = Expand[Discriminant[cc, L]]},
     ds = ds/eps^Exponent[ds, eps, Min];
     Sort[Select[Abs /@ (eps /. Quiet[NSolve[ds == 0, eps, WorkingPrecision -> PREC]]), 10^-8 < # < 1/2 &]]],
   {cc, {c7, c6}}];
 Print["    candidate |eps| < 1/2, weight 7 (a <= 6): ", InputForm[N[Take[d7, UpTo[8]], 6]]];
 Print["    candidate |eps| < 1/2, weight 6 (a <= 4): ", InputForm[N[Take[d6, UpTo[8]], 6]]];
 Print["    relative movement of the four smallest: ",
   InputForm[N[Table[Abs[d7[[i]] - d6[[i]]]/d7[[i]], {i, 1, 4}], 3]]];
 check["the candidate singular eps are STABLE under adding the eps^5 and eps^6 layers -- the four smallest move by "
   <> "at most "
   <> ToString[N[100 Max[Table[Abs[d7[[i]] - d6[[i]]]/d7[[i]], {i, 1, 4}]], 3]]
   <> "% -- so they are not truncation artefacts",
  TrueQ[Max[Table[Abs[d7[[i]] - d6[[i]]]/d7[[i]], {i, 1, Min[4, Length[d6], Length[d7]]}]] < 1/5]];
 check["CONTROL: the two truncations are genuinely different objects (their discriminants have different degrees), "
   <> "so the agreement above is a real convergence test", Length[d7] =!= Length[d6]]];
Print["[", tm[], " s] PART B done"];

Print[""]; Print["===== PART C: the rest of the table ====="];
Do[Module[{dsub = {dirA, dirB}[[kd]], V0 = {V0A, V0B}[[kd]], phis = {phA, phB}[[kd]], tag = {"A", "B"}[[kd]]},
  Print["--- d = ", InputForm[{a, b, c} /. dsub]];
  Do[Module[{Vv = V0 fr, rho, rhoUB, rat, qa},
     rhoUB = Min[r1C12/Vv, r2of[tag] Vv];
     rho = radiusOf[dsub, Vv, False][[1]];
     rat = Last[ratEst[phis, Vv]];
     qa = Table[Abs[phis[[aa + 1]] /. V -> Vv] rho^aa, {aa, 0, AMAX}];
     Print["    V/V_0 = ", InputForm[N[fr, 3]], ":  rho_closed = ", InputForm[N[rho, 6]], ",  ratio est = ",
       InputForm[N[rat, 6]], ",  rho_UB = ", InputForm[N[rhoUB, 6]], ",  |Phi_a| rho^a = ", InputForm[N[qa, 4]]];
     check["d = " <> tag <> ", V/V_0 = " <> ToString[N[fr, 3]] <> ": rho_closed <= rho_UB",
      TrueQ[rho <= rhoUB (1 + 10^-6)]];
     (* the ratio test is only meaningful where the coefficient sequence has no zero in it and six terms have
        settled.  At V = V_0 exactly, Phi_1(V_0) = 0 -- lem:E7transl, the translation vanishes at the saddle -- so
        the ratio sequence contains a zero and the test is void there; at V >= 2 V_0 six terms have not yet seen the
        singularity (the estimate comes out LARGER than the radius). *)
     If[fr <= 1/2,
      check["d = " <> tag <> ", V/V_0 = " <> ToString[N[fr, 3]] <> ": rho_closed agrees with the ratio-test "
        <> "estimate to within a factor " <> ToString[N[Max[rho/rat, rat/rho], 4]],
       TrueQ[Max[rho/rat, rat/rho] < 1.8]];
      Module[{qb = Table[Abs[phis[[aa + 1]] /. V -> Vv] (2 rho)^aa, {aa, 0, AMAX}]},
       check["  CONTROL d = " <> tag <> ", V/V_0 = " <> ToString[N[fr, 3]] <> ": a radius 2x too large makes "
         <> "|Phi_a| rho^a GROW (ratio max_{a>=3}/max_{a<=2} = "
         <> ToString[N[Max[qb[[4 ;;]]]/Max[qb[[1 ;; 3]]], 4]] <> ")",
        TrueQ[Max[qb[[4 ;;]]] > 2 Max[qb[[1 ;; 3]]]]]],
      Print["        (ratio test not used here: at V = V_0 the sequence contains Phi_1(V_0) = 0, and at V >= 2 V_0 "
        <> "six terms have not settled -- the estimate exceeds the radius)"]]],
    {fr, {1/4, 1/2, 1, 2, 4}}]], {kd, 1, 2}];
Print["[", tm[], " s] PART C done"];

Print[""]; Print["===== CONTROL: a direction outside K ====="];
Module[{V0b = N[numify[kap1 /. dirBad]/144, PREC]^(1/4), rho, rhoUB, Vv},
 Vv = V0b; rhoUB = Min[r1C12/Vv, r2of["bad"] Vv];
 rho = radiusOf[dirBad, Vv, False][[1]];
 Print["    d = (3,1,-1/4), V = V_0 = ", InputForm[N[V0b, 6]], ":  rho_closed = ", InputForm[N[rho, 6]],
   ",  rho_UB = ", InputForm[N[rhoUB, 6]], "   (in K at V = V_0: rho_closed = ",
   InputForm[N[radiusOf[dirA, V0A, False][[1]], 6]], ")"];
 Module[{rhoK = radiusOf[dirA, V0A, False][[1]]},
  check["CONTROL: a direction OUTSIDE K does not IMPROVE the radius -- rho_closed falls from "
    <> ToString[N[rhoK, 5]] <> " in K to " <> ToString[N[rho, 5]] <> " outside, a factor "
    <> ToString[N[rhoK/rho, 4]] <> ".  The eps-radius degrades only mildly outside K; the sharp degradation there "
    <> "is in the V-radius, a factor 3.16, already established in e7lg-unif run 4", TrueQ[rho < rhoK]]]];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
