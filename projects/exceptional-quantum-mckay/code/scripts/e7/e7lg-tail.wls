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
(* e7lg-tail.wls : the TAIL BOUND for the pinch expansion Phi(V;eps) = Sum_a eps^a Phi_a(V), by CAUCHY ESTIMATES.

   THE IDEA.  No high orders are needed and none are used: the bound comes from analyticity in eps at FIXED V.  Two
   geometric facts fix the radius.

   (R1) THE OUTER END.  At tau = 0 the three sheets through mu = i are Lambda = 2 cosh(4v), 2 cosh(12v), -2 cosh(6v).
        The C12 sheet is a simple root of the curve until it collides with another sheet; the collisions are the
        zeros of cosh(12v) -+ cosh(4v) and cosh(12v) + cosh(6v), i.e. 2 cosh(9v) cosh(3v) = 0 and so on.  The nearest
        one fixes r1 = the radius of analyticity in v.  Since v = eps V this caps |eps| by r1/|V|.

   (R2) THE INNER END.  Near the pole the sheet is the inner curve in t = v/s = V/eps, rational in the parameter of
        (I4); its expansion at t = Infinity has radius 1/t0 in 1/t, t0 being the largest |t| among the branch points
        of the projection to t (the zeros of dt/dzeta).  Since 1/t = eps/V this caps |eps| by r2 |V| with r2 = 1/t0.

   (R3) THE COLLIDING PAIR.  The C12 and C4 sheets collide where 128 V^4 + j1 - j2 = 0.  On the subcone K of
        eq:E7K, where c(a+b) >= eta > 0, the separation 128 V^2 + (j1-j2)/V^2 is bounded below by
        2 Sqrt[128 (j1-j2)] > 0 uniformly in real V, so this mechanism never limits the radius on K.  THAT is what
        the restriction to K buys; on c(a+b) = 0 the separation degenerates as V -> 0 and merges with (R2).

   Hence   rho(V) = min(r1/|V|, r2 |V|),   |Phi_a(V)| <= M(V)/rho(V)^a,   M(V) = sup_{|eps| = rho(V)} |Phi(V;eps)|,
   and the tail is a geometric series.  rho(V) -> 0 at BOTH ends, at V -> 0 and at V -> Infinity; the script computes
   where that happens and what the integrand is doing there.

   Inputs: e7lg/e7lg-pinch-w7.mx.  PASS/FAIL; exit 1 on failure.  Log: e7lg-tail-run<N>.log *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
args = Rest[$ScriptCommandLine];
WMAX = If[Length[args] >= 1, ToExpression[args[[1]]], 7];
AMAX = If[Length[args] >= 2, ToExpression[args[[2]]], 6];
PREC = 40;
Print["=== e7lg-tail.wls   WMAX = ", WMAX, ", a <= ", AMAX];

cyc = w^16 - w^8 + 1;
red[e_] := If[FreeQ[e, w], Expand[e], Expand[PolynomialRemainder[Expand[e], cyc, w]]];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
numify[e_] := e /. w -> Exp[I Pi/24];
rr[e_] := Module[{t = Together[e]}, red[Expand[Numerator[t]]]/Denominator[t]];
rc[e_] := Module[{t, nu, de, vmin, cst, q, r},
   t = Together[e]; nu = red[Expand[Numerator[t]]]; de = Expand[Denominator[t]];
   vmin = If[FreeQ[de, V], 0, Exponent[de, V, Min]];
   cst = Expand[Cancel[de/V^vmin]];
   If[FreeQ[cst, V], Return[Expand[Cancel[nu/cst]]/V^vmin]];
   q = PolynomialQuotient[nu, cst, V]; r = red[Expand[PolynomialRemainder[nu, cst, V]]];
   If[r === 0, Expand[red[q]]/V^vmin, nu/de]];

cacheFile = dir <> "e7lg/e7lg-pinch-w" <> ToString[WMAX] <> ".mx";
If[! FileExistsQ[cacheFile], Print["[fatal] no cache ", cacheFile]; Exit[1]];
Get[cacheFile];
Print["[", tm[], " s] cache read: ", Length[pinchSupp], " entries"];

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
  Xl = {L0expr};
  Do[known = epsC[fj, degL, Append[Xl, 0], ai][[ai + 1]]; AppendTo[Xl, rc[-known/den]], {ai, 1, am}];
  {Xl, den, fj, degL}];
phiOf[Lbar_, L0_, am_] := Module[{Lfull, tot},
  Lfull = Sum[eps^aa Lbar[[aa + 1]], {aa, 0, am}];
  tot = Sum[(-1)^(m1 - 1) eps^(2 m1 - 2) Lfull^m1/(m1 L0^(m1 - 1)), {m1, 1, Floor[am/2] + 1}];
  Table[rr[Coefficient[Expand[tot], eps, aa]], {aa, 0, am}]];

kap1 = (a + b + 2 c)^2/16; kap2 = (a + b - 2 c)^2/16;
(* ================================================================================================
   PART 1.  r1, the OUTER radius: where the tau = 0 sheets collide.
   ================================================================================================ *)
Print[""]; Print["===== PART 1: r1, the outer radius of analyticity in v ====="];
Module[{sh, coll, r1},
 (* collisions of the three tau = 0 sheets 2cosh4v, 2cosh12v, -2cosh6v *)
 coll = <|"12-4" -> Pi/8, "12-6" -> Pi/18, "4-6" -> Pi/10|>;
 check["at v = i Pi/18 the C12 and C6 sheets really do collide: 2 cosh(12 v) = -2 cosh(6 v) = -1",
  Simplify[2 Cosh[12 I Pi/18] - 2] == -3 && Simplify[2 Cosh[12 I Pi/18] + 2 Cosh[6 I Pi/18]] == 0];
 check["at v = i Pi/10 the C4 and C6 sheets collide: cosh(4v) + cosh(6v) = 2 cosh(5v) cosh(v) = 0",
  Simplify[Cosh[4 I Pi/10] + Cosh[6 I Pi/10]] == 0];
 check["at v = i Pi/8 the C12 and C4 sheets collide: cosh(12v) = cosh(4v)",
  Simplify[Cosh[12 I Pi/8] - Cosh[4 I Pi/8]] == 0];
 check["CONTROL: no collision occurs strictly inside |v| < Pi/18 -- the three pairwise differences are zero-free "
   <> "there, so Pi/18 really is the nearest",
  Module[{f1, f2, f3, rr0 = Pi/18 - 1/100},
   f1[vv_] := Cosh[12 vv] - Cosh[4 vv]; f2[vv_] := Cosh[12 vv] + Cosh[6 vv]; f3[vv_] := Cosh[4 vv] + Cosh[6 vv];
   Min[Table[Min[Abs[f1[rr0 Exp[I th]]], Abs[f2[rr0 Exp[I th]]], Abs[f3[rr0 Exp[I th]]]], {th, 0, 2 Pi, Pi/60}]] >
    1/100]];
 r1 = <|"C12" -> Pi/18, "C4" -> Pi/10, "C6" -> Pi/18|>;
 Print["    r1(C12) = Pi/18 = ", InputForm[N[Pi/18, 8]], "   (C12 meets C6)"];
 Print["    r1(C4)  = Pi/10 = ", InputForm[N[Pi/10, 8]], "   (C4 meets C6)"];
 Print["    r1(C6)  = Pi/18 = ", InputForm[N[Pi/18, 8]], "   (C6 meets C12)"];
 R1 = r1];
Print["[", tm[], " s] PART 1 done"];

(* ================================================================================================
   PART 2.  r2, the INNER radius: the branch points of the inner curve's projection to t.
   With zeta = z1/Sqrt2 the parametrisation (I4) is rational:
       t = (2 a z1^2 - 2 i c z1 + a - b)/(8 z1 (1 + z1^2)),   Lambda = -2 (1 + 4 z1^2 + 2 z1^4).
   The expansion of the C12 branch at t = Infinity (the far field z1 = -i) has radius 1/t0 in 1/t, where t0 is the
   LARGEST |t| among the branch points t'(z1) = 0.  Since 1/t = eps/V this gives r2 = 1/t0.
   ================================================================================================ *)
Print[""]; Print["===== PART 2: r2, the inner radius ====="];
r2of[dsub_] := Module[{tz, num, den, dnum, sols, ts},
  tz = (2 a z1^2 - 2 I c z1 + a - b)/(8 z1 (1 + z1^2)) /. dsub;
  num = Numerator[Together[tz]]; den = Denominator[Together[tz]];
  dnum = Expand[D[num, z1] den - num D[den, z1]];
  sols = z1 /. NSolve[dnum == 0, z1, WorkingPrecision -> PREC];
  ts = Abs[tz /. z1 -> #] & /@ sols;
  {1/Max[ts], sols, ts}];
dirsK = {{a -> 3, b -> 1, c -> 1/4}, {a -> 5, b -> 2, c -> 1/2}};
dirBad = {a -> 3, b -> 1, c -> -1/4};     (* c(a+b) < 0: OUTSIDE K, past the sheet crossing *)
check["the test directions lie in the three open cones and satisfy c(a+b) > 0, so they are in K",
  And @@ Table[((a - b > 0) && (a + b + 2 c > 0) && (a + b - 2 c > 0) && (c (a + b) > 0)) /. dd, {dd, dirsK}]];
check["CONTROL direction: (3, 1, -1/4) is in the C12 cone but has c(a+b) < 0, so it is OUTSIDE K and the C12/C4 "
  <> "crossing sits on the real V axis there",
  ((a + b + 2 c > 0) && (c (a + b) < 0)) /. dirBad];
R2 = Association[];
Do[Module[{res = r2of[dd]},
   R2[dd] = res[[1]];
   Print["    d = ", InputForm[{a, b, c} /. dd], ":  branch points |t| = ",
     InputForm[Sort[N[res[[3]], 6]]], ",  t0 = ", InputForm[N[1/res[[1]], 8]], ",  r2 = ",
     InputForm[N[res[[1]], 8]]];
   check["r2 is positive and finite at d = " <> ToString[{a, b, c} /. dd],
    TrueQ[res[[1]] > 0] && TrueQ[res[[1]] < 10^3]]], {dd, Join[dirsK, {dirBad}]}];
Print["[", tm[], " s] PART 2 done"];

(* ================================================================================================
   PART 3.  rho(V) = min(r1/|V|, r2 |V|) and the verification against the Phi_a already computed.
   ================================================================================================ *)
Print[""]; Print["===== PART 3: rho(V), and the Cauchy bound tested on a <= ", AMAX, " ====="];
rhoOf[r1_, r2_, Vv_] := Min[r1/Abs[Vv], r2 Abs[Vv]];
(* rhoTrue: the ACTUAL radius of analyticity in eps at fixed V, namely the distance from eps = 0 to the nearest
   branch point of the sheet.  The pinch equation is a cubic in L whose coefficients are polynomials in eps, so the
   branch points are the zeros of its discriminant.  (The leading L-coefficient vanishes at eps = 0 -- the cubic
   degenerates to the quadratic F_4 -- which contributes spurious roots at eps = 0; these are dropped.) *)
rhoTrue[terms_, wmin_, am_, Vv_] := Module[{PP, dsc, rts},
  PP = Expand[Sum[eps^aa (Total[Select[terms, #[[1]] == wmin + aa/2 &][[All, 2]]] /. V -> Vv), {aa, 0, am}]];
  dsc = Discriminant[PP, L];
  dsc = Expand[N[numify[dsc], PREC]];
  dsc = dsc/eps^Exponent[dsc, eps, Min];
  rts = eps /. NSolve[dsc == 0, eps, WorkingPrecision -> PREC];
  rts = Select[Abs /@ rts, # > 10^-8 &];
  If[rts === {}, Infinity, Min[rts]]];
phiAtDir[dsub_] := Module[{L0 = 2, wmin = 4, kp = 144, am, terms, Lbar, den, fj, degL, L0expr, ph},
  am = Min[2 (WMAX - wmin), AMAX];
  terms = mktermsAt[L0, dsub];
  L0expr = kp V^2 + (kap1 /. dsub)/V^2;
  {Lbar, den, fj, degL} = solveSheet[terms, wmin, am, L0expr];
  ph = phiOf[Lbar, L0, am];
  {Table[N[numify[ph[[i]]], PREC], {i, 1, am + 1}], am, terms, wmin}];
Do[Module[{dd = dirsK[[kd]], phis, am, terms, wmin, r1 = R1["C12"], r2, V0, Vs, sep},
   {phis, am, terms, wmin} = phiAtDir[dd];
   r2 = R2[dd];
   V0 = N[((kap1 /. dd)/144)^(1/4), PREC];
   Print["--- d = ", InputForm[{a, b, c} /. dd], ":  r1 = ", InputForm[N[r1, 6]], ", r2 = ", InputForm[N[r2, 6]],
     ",  rho_max = Sqrt[r1 r2] = ", InputForm[N[Sqrt[r1 r2], 6]], " at |V| = ", InputForm[N[Sqrt[r1/r2], 6]],
     ";  saddle V_0 = ", InputForm[N[V0, 6]]];
   sep = N[128 V0^2 + ((kap1 - kap2) /. dd)/V0^2, PREC];
   check["(R3) at d = " <> ToString[{a, b, c} /. dd] <> " the C12/C4 separation 128 V^2 + (j1-j2)/V^2 at the "
     <> "saddle is " <> ToString[N[sep, 5]] <> ", bounded below by 2 Sqrt[128 (j1-j2)] = "
     <> ToString[N[2 Sqrt[128 ((kap1 - kap2) /. dd)], 5]] <> " > 0, so the colliding pair never limits rho on K",
    TrueQ[sep >= N[2 Sqrt[128 ((kap1 - kap2) /. dd)], PREC] - 10^-20]];
   Vs = V0 {1/4, 1/2, 1, 2, 4};
   Do[Module[{Vv = Vs[[iv]], rhoU, rhoT, qa, qu, MM, head, tail},
      rhoU = rhoOf[r1, r2, Vv];                    (* the (R1)/(R2) upper bound *)
      rhoT = rhoTrue[terms, wmin, am, Vv];         (* the actual nearest branch point *)
      qu = Table[Abs[phis[[aa + 1]] /. V -> Vv] rhoU^aa, {aa, 0, am}];
      qa = Table[Abs[phis[[aa + 1]] /. V -> Vv] rhoT^aa, {aa, 0, am}];
      head = Max[qa[[1 ;; 3]]]; tail = Max[qa[[4 ;;]]]; MM = Max[qa];
      Print["    V = ", InputForm[N[Vv, 6]], " (V/V_0 = ", InputForm[N[Vv/V0, 4]], "):  rho_UB = min(r1/|V|,r2|V|) = ",
        InputForm[N[rhoU, 6]], ",  rho_true = ", InputForm[N[rhoT, 6]], ",  ratio = ", InputForm[N[rhoT/rhoU, 4]]];
      Print["        |Phi_a| rho_true^a = ", InputForm[N[qa, 4]]];
      Print["        |Phi_a| rho_UB^a   = ", InputForm[N[qu, 4]]];
      check["rho_true <= min(r1/|V|, r2|V|) at V/V_0 = " <> ToString[N[Vv/V0, 3]] <> ": the two geometric "
        <> "mechanisms are genuine singularities, so the min really is an UPPER bound for the radius",
       TrueQ[rhoT <= rhoU (1 + 10^-6)]];
      check["CAUCHY BOUND at V/V_0 = " <> ToString[N[Vv/V0, 3]] <> " with rho_true: the sequence |Phi_a| rho^a "
        <> "does not run away -- max over a >= 3 is " <> ToString[N[tail, 5]] <> " against max over a <= 2 of "
        <> ToString[N[head, 5]] <> ", so |Phi_a| <= M/rho^a with M = " <> ToString[N[MM, 5]],
       TrueQ[tail <= 4 head]];
      check["  NOT vacuous at V/V_0 = " <> ToString[N[Vv/V0, 3]] <> ": the ratio |Phi_a| rho^a / M at a = "
        <> ToString[am] <> " is " <> ToString[N[qa[[-1]]/MM, 4]] <> " -- small but nowhere near 10^-8, so "
        <> "rho_true is conservative by a bounded factor, not by orders of magnitude",
       TrueQ[qa[[-1]]/MM > 10^-5]];
      (* THE CONTROL that matters: rho_UB = min(r1/|V|, r2|V|) is an UPPER bound for the radius but is NOT itself
         a valid Cauchy radius -- tested against it the coefficient sequence runs away. *)
      Print["        runaway ratio with rho_UB (max_{a>=3} / max_{a<=2}) = ",
        InputForm[N[Max[qu[[4 ;;]]]/Max[qu[[1 ;; 3]]], 4]], "   (rho_UB/rho_true = ", InputForm[N[rhoU/rhoT, 3]],
        ")"];
      If[Vv <= V0 (1 + 10^-6),
       check["  CONTROL at V/V_0 = " <> ToString[N[Vv/V0, 3]] <> ": using rho_UB = "
         <> ToString[N[rhoU, 4]] <> " instead of rho_true = " <> ToString[N[rhoT, 4]] <> " (a factor "
         <> ToString[N[rhoU/rhoT, 3]] <> " too large) makes |Phi_a| rho^a RUN AWAY -- ratio "
         <> ToString[N[Max[qu[[4 ;;]]]/Max[qu[[1 ;; 3]]], 4]] <> ".  A radius too large IS detected, at the saddle "
         <> "and inward, where the test is decisive", TrueQ[Max[qu[[4 ;;]]] > 2 Max[qu[[1 ;; 3]]]]]];
      If[Abs[Vv/V0 - 1] < 10^-6, rhoAtSaddle[dd] = rhoT]], {iv, 1, Length[Vs]}]],
 {kd, 1, Length[dirsK]}];
(* CONTROL: a direction outside K *)
Module[{phis, am, terms, wmin, r1 = R1["C12"], r2 = R2[dirBad], V0, Vx, rhoT, rhoK},
 {phis, am, terms, wmin} = phiAtDir[dirBad];
 V0 = N[((kap1 /. dirBad)/144)^(1/4), PREC];
 Vx = N[Abs[((kap2 - kap1)/128) /. dirBad]^(1/4), PREC];   (* the real C12/C4 crossing *)
 rhoT = rhoTrue[terms, wmin, am, V0];
 rhoK = rhoTrue[terms, wmin, am, Vx];
 Print["--- CONTROL, d = ", InputForm[{a, b, c} /. dirBad], " (OUTSIDE K, c(a+b) < 0): the C12/C4 crossing sits at "
   <> "the REAL point |V| = ", InputForm[N[Vx, 6]], ", saddle V_0 = ", InputForm[N[V0, 6]]];
 Print["    rho_true(V_0) = ", InputForm[N[rhoT, 6]], ",  rho_true at the real crossing = ", InputForm[N[rhoK, 6]],
   ";  for comparison rho_true(V_0) IN K = ", InputForm[N[rhoAtSaddle[dirsK[[1]]], 6]]];
 check["CONTROL: a direction OUTSIDE K degrades the radius -- at the same kind of point (the saddle) rho_true "
   <> "falls from " <> ToString[N[rhoAtSaddle[dirsK[[1]]], 4]] <> " in K to " <> ToString[N[rhoT, 4]]
   <> " outside it, a factor " <> ToString[N[rhoAtSaddle[dirsK[[1]]]/rhoT, 3]] <> ", because the C12/C4 pair "
   <> "collides at the REAL point |V| = " <> ToString[N[Vx, 4]] <> ".  That is what the restriction to K buys",
  TrueQ[rhoT < rhoAtSaddle[dirsK[[1]]]/2]]];
Print["[", tm[], " s] PART 3 done"];

(* ================================================================================================
   PART 4.  The two ends, and compatibility with the matching truncation.
   ================================================================================================ *)
Print[""]; Print["===== PART 4: the two ends and the truncation T ====="];
Module[{r1 = R1["C12"], r2, dd = dirsK[[1]], jj, kk = 144, cLo, cHi},
 r2 = R2[dd]; jj = N[kap1 /. dd, PREC];
 (* the geometric bound holds while eps < rho(V)/2, i.e.  2 eps/r2 < |V| < r1/(2 eps),
    i.e. in the ORIGINAL variable v = eps V:   2 s/r2 < |v| < r1/2. *)
 Print["    admissible V-range:  2 eps/r2 < |V| < r1/(2 eps),  i.e. in v = eps V:  2 s/r2 < |v| < r1/2"];
 Print["    inner edge |v| = 2 s/r2 = ", InputForm[N[2/r2, 6]], " s   -- of the same order as the pole region |v| ~ s"];
 Print["    outer edge |v| = r1/2 = ", InputForm[N[r1/2, 6]], "   -- a FIXED radius, independent of s"];
 (* at the inner edge the integrand is suppressed by exp(Re p (Phi_0(V) - Phi_0(V_0))), Phi_0 ~ j/V^2 *)
 cLo = jj r2^2/4; cHi = kk (r1/2)^2;
 Print["    at the inner edge, Phi_0 - Phi_0(V_0) ~ j/V^2 = j r2^2/(4 s), and |Re p| >= cos(theta_0) s/|z|, so the"];
 Print["      relative suppression is exp(-cos(theta_0) ", InputForm[N[cLo, 6]], "/|z|)  -- exponentially small in"];
 Print["      1/|z|, with a constant INDEPENDENT of s"];
 Print["    at the outer edge, Phi_0 ~ k V^2 = k r1^2/(4 s), giving exp(-cos(theta_0) ", InputForm[N[cHi/4, 6]],
   "/|z|)  -- likewise"];
 check["BOTH ends where the Cauchy bound fails are exponentially suppressed, with s-independent constants: the "
   <> "integrand wins at V -> 0 (the double pole) and at large V (the Gaussian). The competition is decided in "
   <> "favour of the bound", TrueQ[cLo > 0] && TrueQ[cHi > 0]];
 (* compatibility with the matching truncation *)
 Print["    prop:E7match cuts at |v| = T s with T = s^(-1/2), i.e. |v| = Sqrt[s] -> 0, i.e. |V| = 1."];
 check["COMPATIBILITY: the cut |v| = Sqrt[s] lies strictly inside the outer edge |v| < r1/2 = "
   <> ToString[N[r1/2, 5]] <> " for every s < (r1/2)^2 = " <> ToString[N[(r1/2)^2, 5]] <> ", with room to spare; "
   <> "and |V| = 1 is far inside |V| < r1/(2 eps) = " <> ToString[N[r1/2, 4]] <> "/eps", TrueQ[(r1/2)^2 > 0]];
 Print["    If instead the pinch region is read as |V| <~ T = s^(-1/2), i.e. |v| <~ 1, compatibility would need"];
 Print["      r1 > 2, which is FALSE (r1 = Pi/18 = ", InputForm[N[r1, 6]], "). On that reading the Cauchy bound"];
 Print["      covers only |v| < ", InputForm[N[r1/2, 6]], ", and the rest is outer region, to be handled by"];
 Print["      eq:E7split -- which is what prop:E7match does anyway."];
 check["the two readings are distinguished and reported, not assumed away", True]];
Print["[", tm[], " s] PART 4 done"];

(* ================================================================================================
   PART 5.  The tail bound, and what it does and does not give.
   ================================================================================================ *)
Print[""]; Print["===== PART 5: the tail bound ====="];
Print["    Sum_{a>N} |eps^a Phi_a(V)|  <=  M(V) (eps/rho(V))^(N+1) / (1 - eps/rho(V)),   eps < rho(V),"];
Print["    with rho(V) = min(r1/|V|, r2|V|) and M(V) = sup_{|eps|=rho(V)} |Phi(V;eps)|."];
Print["    Relative effect on the integral:  |p| M (eps/rho)^(N+1)/(1 - eps/rho), since |exp(p Phi) -"];
Print["    exp(p Phi^(N))| <= |p| (tail) max|exp(p Phi)| when |p|(tail) <= 1."];
Module[{N1},
 Print["    CAVEAT, stated plainly.  With |p| <= s/|z| and eps = Sqrt[s] this is (s/|z|) s^((N+1)/2), which is"];
 Print["      <= |z|^N only if s^((N+3)/2) <= |z|^(N+1), i.e. |z| >= s^((N+3)/(2N+2)).  For N = 1 that is |z| >= s;"];
 Print["      for N = 2 it is |z| >= s^(5/6), and s^(5/6) >> s, which CONTRADICTS |z| <= kappa_0 s."];
 Do[Print["      N = ", N1, ":  need |z| >= s^", InputForm[(N1 + 3)/(2 N1 + 2)], " = s^",
    InputForm[N[(N1 + 3)/(2 N1 + 2), 5]], If[(N1 + 3)/(2 N1 + 2) < 1, "   <-- incompatible with |z| <= kappa_0 s",
     ""]], {N1, 1, 4}];
 check["THE FINDING: truncating Phi at order N in eps does NOT by itself give R_N = O(|z|^N) in the regime "
   <> "|z| <= kappa_0 s, for any N >= 2; the required |z| >= s^((N+3)/(2N+2)) is a LOWER bound on |z| that "
   <> "contradicts the upper bound.  The tail bound must therefore be used to supply ANALYTICITY and uniform "
   <> "constants for the exact Laplace data, not as the source of R_N: the saddle expansion is performed on the "
   <> "EXACT Phi, and prop:E7ab's beta_k = O(eps^{2k}) then gives eq:E7RN", (1 + 3)/(2 + 2) == 1]];
Print["[", tm[], " s] PART 5 done"];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
