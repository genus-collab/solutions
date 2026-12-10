#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   verify-JKallA.wls            STEP 1 OF THE ALL-DEGREE ARGUMENT: THE AMPLITUDE

   WHAT IS TESTED.  verify-JKmirror.wls established (test (b) of lem:JKcriterion,
   through y-degree 8) that, with J^OP = sum_n I_n(h) y^n (Formula A, prop:isum,
   isum-formula.wl), h = 2/z, and

       phi_alpha(y) = sum_i (|gamma_i| chi_alpha(gamma_i)/d_alpha) Delta_i(z)^{-1} J^i(y),

   one has  phi_alpha = z Delta_0(z)^{-1} e^{L_sigma(alpha)(y)/z} h_alpha(y, z)  with
   h_alpha in Q[[y]][[z]], h_alpha(0) = 1, where W is the superpotential of eq:Wy,
   W_beta(y) its critical values (beta in {0, +2+, +2-, -2+, -2-}) and
   L_beta = 2 log(W_beta/W_beta(0)).  Only h^(0) = [z^0] h_alpha and h^(1) were known.

   THIS SCRIPT gives h_alpha in CLOSED FORM as the Laplace (stationary-phase) series
   of the period Integral W^h dmu/mu = Integral e^{h F(v)} dv, F = log W, xi = mu + 1/mu
   = 2 cosh v, at the critical point v_beta over the root xi_beta of the quintic
   Q = (xi^2-4)^2 W'(xi), and tests it against h_alpha recomputed from Formula A at
   EVERY z-order 0..KMAX and every y-degree <= NDEG:

     A_beta(y; z) = [F''(v_beta(y))/F''(v_beta(0))]^(-1/2)
                    (1 + sum_k (z/2)^k P_k(y)) / (1 + sum_k (z/2)^k P_k(0)),
     h_alpha = A_sigma(alpha),   sigma = (-2,-; -2,+; +2,+; +2,-; 0),

   the P_k being the universal Laplace coefficients in the convention
     Integral e^{h F} dv ~ e^{h F(v_0)} Sqrt[2 Pi/(-h F''(v_0))] (1 + sum_k P_k h^{-k}),
   derived here by Wick contraction (Sec. 1) and validated against Stirling's series
   for Gamma(h+1) and against the exactly solvable model F = -a v^2 - b/v^2.
   Three closed forms for the Hessian are proved and checked as series:
     F''(v_beta) = (xi_beta^2-4) W''(xi_beta)/W_beta = Q'(xi_beta)/((xi_beta^2-4) W_beta)
                 = 2 prod_(beta'=/=beta) (xi_beta - xi_beta')/((xi_beta^2-4) W_beta),
   with F''(v_beta(0)) = 16 at the four clustered beta and 4 at beta = 0.

   HOW IT IS EVALUATED.  The four critical points near xi = +-2 collide with the double
   poles of W as tt = (y_b-y_ab)/2 -> 0 (resp. ss = (y_b+y_ab)/2 -> 0), so F_j = F^(j)(v_beta)
   has y-order 1 - j/2 (half-integral for odd j).  Two devices make everything integral
   and rational: (i) P_k is invariant under v -> c v (proved in Sec. 1), so the jet is taken
   in the rescaled local variable v - v_beta = (U/2) sigma, U^2 = xi_beta^2 - 4, in which
   xi(sigma) contains only EVEN powers of U (no square roots, no Puiseux series) and
   g_j := (U/2)^j F_j has y-valuation exactly 1 at every clustered beta; (ii) series are
   carried as graded Laurent series in the total y-degree, each carrying its own exact top,
   so the precision lost to the pole cancellations is tracked and never guessed.
   REGULARITY of the P_k (no poles at the coalescence locus y_b = +- y_ab) is therefore a
   statement TESTED here, order by order, not assumed.

   INPUT.   isum-formula.wl (Igen = I^c_n(h) of prop:isum).  Nothing else is read: the
            critical values, L_beta, sigma (via test (b)) and the h^(k) are all recomputed.
   OUTPUT.  PASS/FAIL per check; exit code 0 iff every check passes.  No file is written.
   USAGE.   wolframscript -file verify-JKallA.wls [NDEG] [KMAX] [SLACK]
            defaults NDEG = 6 (y-degree), KMAX = 4 (highest z-order), SLACK = 2.
            Runs: (6, 4) 102 checks in 174 s; (8, 1) 84 checks in 98 s -- both ALL CHECKS PASSED.

   STATUS OF THE RESULT.  The closed form is VERIFIED (exact, in the stated range), not
   proved: the P_k are proved to be the Laplace coefficients, and the Hessian closed forms
   are proved, but the identity h_alpha = A_sigma(alpha) is an exact check at finitely many
   (z-order, y-degree), and the regularity of P_k beyond its leading pole is OPEN (only the
   leading order is explained, by the exactly solvable local model of Sec. 1).

   PROVENANCE (scratchpad scripts packaged here, periods/alldeg/):
     s1-P.wls     -> Sec. 1        (Wick contraction, Stirling, local model, scaling)
     s1-cand.wls  -> Secs. 2-5, 8  (series ring, critical points, sigma-jet, candidate, controls)
     s1-hz.wls    -> Sec. 6        (h^(k) from Formula A; machinery copied from verify-JKmirror.wls,
                                    cited there as VJKM l. 103-124, 127-134, 140-188, 198-226, 281-289)
     s1-cmp.wls   -> Secs. 7-8     (comparison at every z-order, controls, the Gamma identification)
   ========================================================================== *)

$HistoryLength = 0;
fmt[t_] := ToString[NumberForm[N[t], {10, 1}]];
T0 = AbsoluteTime[]; tm[] := fmt[AbsoluteTime[] - T0];
$nFail = 0; $nPass = 0; failed = {};
check[label_, cond_] := Module[{ok = TrueQ[cond]},
  If[ok, $nPass++, $nFail++; AppendTo[failed, label]]; Print[If[ok, "PASS  ", "FAIL  "], label]; ok];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 70 - StringLength[s]]], "  [", tm[], " s]"]);
timings = {};
SetAttributes[timed, HoldRest];
timed[label_, expr_] := Module[{t, r}, {t, r} = AbsoluteTiming[expr];
   AppendTo[timings, label -> t]; Print["    [", label, ": ", fmt[t], " s]"]; r];
istr[e_] := ToString[e, InputForm];
arg[i_, def_] := If[Length[$ScriptCommandLine] > i, ToExpression[$ScriptCommandLine[[i + 1]]], def];

NDEG = arg[1, 6]; KMAX = arg[2, 4]; SLACK = arg[3, 2];
If[! (IntegerQ[NDEG] && NDEG >= 1 && IntegerQ[KMAX] && KMAX >= 1 && IntegerQ[SLACK] && SLACK >= 0),
   Print["usage: verify-JKallA.wls [NDEG >= 1] [KMAX >= 1] [SLACK >= 0]"]; Exit[2]];
JSG = 2 KMAX + 2;                 (* sigma-order of the Laplace jet: P_k uses F_2..F_{2k+2} *)
MAXDEG = NDEG + KMAX + SLACK;     (* y-degree to which the graded series are carried *)
ZMAX = NDEG + KMAX + 2;           (* weight bound for the h-side (VJKM's ZMAX = N + 2 extended by KMAX) *)
HERE = If[StringQ[$InputFileName] && $InputFileName =!= "", DirectoryName[$InputFileName], Directory[]];
INF = FileNameJoin[{HERE, "isum-formula.wl"}];
labels = {"0", "+2,+", "+2,-", "-2,+", "-2,-"};
sigmaExp = {"-2,-", "-2,+", "+2,+", "+2,-", "0"};        (* the sigma of verify-JKmirror.wls; re-derived in Sec. 6 *)
Print["verify-JKallA.wls: the closed-form amplitude A_beta and h_alpha = A_sigma(alpha)"];
Print["  NDEG = ", NDEG, " (y-degree), KMAX = ", KMAX, " (z-orders 0..", KMAX, "), sigma-order JSG = ", JSG,
  ", MAXDEG = ", MAXDEG, ", ZMAX = ", ZMAX];
Print["  ", $Version, "   ", DateString[]];
If[! check["isum-formula.wl present in the project directory", FileExistsQ[INF]], Exit[1]];
Print["  SHA256 isum-formula.wl ", FileHash[INF, "SHA256", All, "HexString"]];

(* ==========================================================================
   1. THE LAPLACE COEFFICIENTS P_k                                (s1-P.wls)

   With s = v - v_0,  h F(v) = h F_0 + (h F_2/2) s^2 + h sum_{j>=3} F_j s^j/j!.  Writing the
   Gaussian weight as e^{-a s^2}, a = -h F_2/2, one has Integral e^{-a s^2} ds = Sqrt[2Pi/(-h F_2)]
   and the normalised moments <s^(2m)> = (2m-1)!! (-1/(h F_2))^m, <s^odd> = 0.  So the series is
   < exp(h sum_{j>=3} F_j s^j/j!) >, and grading F_j by gw^(j-2) collects P_k as h^k [gw^(2k)]
   (a term prod_i F_{j_i} carries h^r <s^(sum j_i)> = h^{r - (sum j_i)/2}, and sum_i (j_i-2) = 2k
   is equivalent to r - (sum j_i)/2 = -k).
   ========================================================================== *)
section["1. The Laplace coefficients P_1..P_" <> ToString[KMAX] <> " by Wick contraction"];

mom[m_] := If[OddQ[m], 0, Factorial2[m - 1] (-1/(hh f[2]))^(m/2)];        (* Factorial2[-1] = 1 covers m = 0 *)
wickP[e_] := Module[{cl = CoefficientList[Expand[e], sw]},
   Sum[cl[[m + 1]] mom[m], {m, 0, Length[cl] - 1}]];
trGw[e_] := Module[{cl = CoefficientList[Expand[e], gw]},
   Sum[cl[[m + 1]] gw^m, {m, 0, Min[Length[cl] - 1, 2 KMAX]}]];
Yarg = hh Sum[f[j] gw^(j - 2) sw^j/j!, {j, 3, JSG}];
Etot = timed["exp(h sum_{j>=3} F_j s^j/j!) truncated at gw^(2 KMAX)",
   Module[{r = 1, t = 1}, Do[t = trGw[Expand[t Yarg/n]]; r = r + t, {n, 1, 2 KMAX}]; Expand[r]]];
Pgw = timed["Wick contraction", Table[Together[wickP[Coefficient[Etot, gw, m]]], {m, 0, 2 KMAX}]];
check["the gw^0 part of the contracted series is 1 (the Gaussian itself)", Together[Pgw[[1]] - 1] === 0];
check["all odd powers of gw vanish after contraction (" <> ToString[KMAX] <> " of them)",
  AllTrue[Range[1, 2 KMAX - 1, 2], Together[Pgw[[# + 1]]] === 0 &]];
PK = Table[Together[hh^k Pgw[[2 k + 1]]], {k, 1, KMAX}];
check["P_k := h^k [gw^(2k)] is free of h for k = 1.." <> ToString[KMAX] <>
   " (the h-counting r - (sum j_i)/2 = -k)", AllTrue[PK, FreeQ[#, hh] &]];
PK = Expand[Together[#]] & /@ PK;
Do[Print["    P_", k, " = ", istr[Together[PK[[k]]]]], {k, 1, Min[KMAX, 2]}];
Print["    number of monomials of numerator(P_k): ",
  istr[Length[Expand[Numerator[Together[#]]]] & /@ PK]];
check["P_1 = F''''/(8 F''^2) - 5 F'''^2/(24 F''^3), the form quoted in the plan",
  Together[PK[[1]] - (f[4]/(8 f[2]^2) - 5 f[3]^2/(24 f[2]^3))] === 0];
check["P_k involves exactly f[2], ..., f[2k+2] and every one of them really occurs, k = 1.." <> ToString[KMAX],
  AllTrue[Range[KMAX], Union[Cases[PK[[#]], f[_], Infinity]] === Table[f[j], {j, 2, 2 # + 2}] &]];

(* ---- validation 1: Stirling's series for Gamma(h+1) ---- *)
stirF = Table[(-1)^(j - 1) (j - 1)!, {j, 2, JSG}];              (* F_j of F = log v - v at v_0 = 1 *)
subSt = Thread[Table[f[j], {j, 2, JSG}] -> stirF];
stirTarget = {1/12, 1/288, -139/51840, -571/2488320, 163879/209018880, 5246819/75246796800};
If[KMAX > Length[stirTarget], stirTarget = Join[stirTarget,
   Table[SeriesCoefficient[Series[Gamma[hv + 1]/(Sqrt[2 Pi hv] (hv/E)^hv), {hv, Infinity, k}], k],
     {k, Length[stirTarget] + 1, KMAX}]]];
Pst = Table[Together[PK[[k]] /. subSt], {k, 1, KMAX}];
Print["    P_k at F_j = (-1)^(j-1)(j-1)!: ", istr[Pst]];
Print["    Stirling target            : ", istr[Take[stirTarget, KMAX]]];
check["STIRLING: the P_k reproduce the asymptotic series of Gamma(h+1)/(Sqrt[2 Pi h](h/e)^h), k = 1.." <>
   ToString[KMAX] <> " (F = log v - v at v_0 = 1)", Pst === Take[stirTarget, KMAX]];
check["non-vacuity of the Stirling check: the " <> ToString[KMAX] <>
   " matched values are nonzero and pairwise distinct", AllTrue[Pst, # =!= 0 &] && DuplicateFreeQ[Pst]];
momBad1[m_] := If[OddQ[m], 0, (-1/(hh f[2]))^(m/2)];                      (* (2m-1)!! dropped *)
momBad2[m_] := If[OddQ[m], 0, Factorial2[m - 1] (1/(hh f[2]))^(m/2)];     (* propagator sign flipped *)
badP[mf_] := Module[{w = Function[e, Module[{cl = CoefficientList[Expand[e], sw]},
      Sum[cl[[m + 1]] mf[m], {m, 0, Length[cl] - 1}]]]},
   Table[Together[hh^k w[Coefficient[Etot, gw, 2 k]]], {k, 1, KMAX}]];
Do[Module[{bp = badP[ctl[[2]]]},
   check["CONTROL detected -- " <> ctl[[1]] <> ": the Stirling values come out wrong",
     Together[bp /. subSt] =!= Take[stirTarget, KMAX]]],
 {ctl, {{"double factorial (2m-1)!! dropped from the moments", momBad1},
        {"propagator sign -1/(h F'') replaced by +1/(h F'')", momBad2}}}];
check["CONTROL detected -- P_1 without the F'''^2 term fails Stirling (gives " <>
   istr[Together[f[4]/(8 f[2]^2) /. subSt]] <> " instead of 1/12)",
  Together[f[4]/(8 f[2]^2) /. subSt] =!= 1/12];

(* ---- validation 2: the exactly solvable local model of the coalescing pair ---- *)
(* F = -a v^2 - b/v^2 at v_0^4 = b/a: Integral_0^inf e^{h F} dv = (1/2) Sqrt[Pi/(h a)] e^{-2 h Sqrt[ab]}
   exactly (a Bessel K_(1/2)), so every P_k vanishes identically.  This is the mechanism that forces
   the LEADING pole of P_k at the coalescence locus to cancel. *)
Fmod[v_] := -aa v^2 - aa vv^4/v^2;
FjMod = Table[Expand[Together[D[Fmod[v], {v, j}] /. v -> vv]], {j, 1, JSG}];
check["the local model is at a critical point (F'(v_0) = 0 at v_0 = (b/a)^(1/4)) and is nondegenerate " <>
   "(F''(v_0) = -8a, F'''(v_0) =/= 0)",
  Together[FjMod[[1]]] === 0 && Together[FjMod[[2]] + 8 aa] === 0 && Together[FjMod[[3]]] =!= 0];
subMod = Thread[Table[f[j], {j, 2, JSG}] -> Take[FjMod, {2, JSG}]];
Pmod = timed["P_k on the local model", Table[Together[PK[[k]] /. subMod], {k, 1, KMAX}]];
check["LOCAL MODEL: P_k = 0 identically in (a, b) for k = 1.." <> ToString[KMAX] <>
   " -- the exactly solvable model has no 1/h corrections", AllTrue[Pmod, # === 0 &]];
check["non-vacuity: each P_k has >= 2 monomials, so the vanishing on the local model is a cancellation",
  AllTrue[Range[KMAX], Length[Expand[Numerator[Together[PK[[#]]]]]] >= 2 &]];
check["CONTROL detected -- perturbing the local model's F_4 by +1 makes P_1 nonzero",
  Together[PK[[1]] /. Thread[Table[f[j], {j, 2, JSG}] ->
     (Take[FjMod, {2, JSG}] + UnitVector[JSG - 1, 3])]] =!= 0];

(* ---- validation 3: invariance under rescaling the local variable ---- *)
subSc = Thread[Table[f[j], {j, 2, JSG}] -> Table[cc^j f[j], {j, 2, JSG}]];
check["SCALING INVARIANCE: P_k(c^j F_j) = P_k(F_j) identically, k = 1.." <> ToString[KMAX] <>
   " -- this licenses the rescaled local variable sigma used in Sec. 4",
  AllTrue[Range[KMAX], Together[(PK[[#]] /. subSc) - PK[[#]]] === 0 &]];
check["CONTROL detected -- the same substitution is NOT a symmetry of the individual monomial f[4]/f[2], " <>
   "so the invariance is a property of the assembled P_k",
  Together[((f[4]/f[2]) /. subSc) - f[4]/f[2]] =!= 0];
check["CONTROL detected -- a wrong numerical coefficient (4 in place of 5 in P_1), still scaling " <>
   "invariant, fails Stirling",
  Together[(f[4]/(8 f[2]^2) - 4 f[3]^2/(24 f[2]^3)) /. subSt] =!= 1/12];

(* ==========================================================================
   2. GRADED LAURENT SERIES IN THE TOTAL y-DEGREE                 (s1-cand.wls Sec. 0)

   A series is {offset, top, {entries}}: entries[[i]] is the homogeneous part of y-degree
   offset+i-1, a rational function of (ya, ss, tt, ym1) polynomial in sg of degree <= JSG,
   and "top" is the largest y-degree to which the series is exact.  Every operation
   propagates the top, so precision lost to cancellation is tracked, not assumed.
   ========================================================================== *)
section["2. The graded Laurent series ring (self-tests)"];

yv4 = {ya, ss, tt, ym1};
INFTOP = 10^6;
trSg[e_] := Module[{cl = CoefficientList[Expand[e], sg]},
   If[Length[cl] > JSG + 1, cl = Take[cl, JSG + 1]];
   cl . Table[sg^i, {i, 0, Length[cl] - 1}]];
sOf[A_] := A[[1]]; sTp[A_] := A[[2]]; sLs[A_] := A[[3]];
sLast[A_] := A[[1]] + Length[A[[3]]] - 1;
sGet[A_, d_] := With[{i = d - A[[1]] + 1}, If[i < 1 || i > Length[A[[3]]], 0, A[[3]][[i]]]];
sCon[c_, d_] := {d, INFTOP, {c}};
sZ = {0, INFTOP, {}};
sNrm[A_] := Module[{l = Expand /@ sLs[A], nz},
   If[l === {}, Return[A]];
   nz = Flatten[Position[l, x_ /; x =!= 0, {1}, Heads -> False]];
   If[nz === {}, {sOf[A], sTp[A], {}}, {sOf[A] + First[nz] - 1, sTp[A], Take[l, {First[nz], Last[nz]}]}]];
sAdd2[A_, B_] := sNrm@Module[{o = Min[sOf[A], sOf[B]], t = Min[sTp[A], sTp[B]], lst},
   lst = Min[t, MAXDEG, Max[sLast[A], sLast[B]]];
   {o, t, If[lst < o, {}, Table[sGet[A, d] + sGet[B, d], {d, o, lst}]]}];
sAdd[l__] := Fold[sAdd2, {l}];
sNeg[A_] := {sOf[A], sTp[A], -sLs[A]};
sSc[A_, c_, dc_] := sNrm@{sOf[A] + dc, sTp[A] + dc, trSg[Expand[c #]] & /@ sLs[A]};
sMul[A_, B_] := sNrm@Module[{o = sOf[A] + sOf[B], t = Min[sTp[A] + sOf[B], sTp[B] + sOf[A]], lst},
   lst = Min[t, MAXDEG, sLast[A] + sLast[B]];
   {o, t, If[lst < o, {},
     Table[trSg[Expand[Sum[sGet[A, i] sGet[B, d - i],
        {i, Max[sOf[A], d - sLast[B]], Min[sLast[A], d - sOf[B]]}]]], {d, o, lst}]]}];
invEntry[e_] := Module[{c0 = e /. sg -> 0, u, r, p},
   If[Expand[c0] === 0, Print["  invEntry: the sigma^0 part vanishes"]; Abort[]];
   u = trSg[Expand[e/c0]] - 1; r = 1; p = 1;
   Do[p = trSg[Expand[-p u]]; If[Expand[p] === 0, Break[]]; r = r + p, {m, 1, JSG}];
   trSg[Expand[r/c0]]];
sInv[A_] := Module[{o, c, ic, nmax, u, b},
   o = SelectFirst[Range[sOf[A], Min[sLast[A], sTp[A]]], Expand[sGet[A, #]] =!= 0 &];
   If[MissingQ[o], Print["  sInv: the series vanishes to its top"]; Abort[]];
   c = sGet[A, o]; ic = invEntry[c];
   nmax = Max[Min[sTp[A] - o, MAXDEG + o], 0];
   u = Table[trSg[Expand[ic sGet[A, o + n]]], {n, 1, nmax}];
   b = {1}; Do[AppendTo[b, trSg[Expand[-Sum[u[[i]] b[[n - i + 1]], {i, 1, n}]]]], {n, 1, nmax}];
   sNrm@{-o, sTp[A] - 2 o, trSg[Expand[ic #]] & /@ b}];
sPow[A_, n_Integer] := Which[n == 0, sCon[1, 0], n == 1, A, True, Nest[sMul[#, A] &, A, n - 1]];
sProd[l_List] := If[l === {}, sCon[1, 0], Fold[sMul, l]];
nilpQ[U_] := AllTrue[Range[sOf[U], Min[0, sLast[U]]], Expand[sGet[U, #] /. sg -> 0] === 0 &];
sBin[U_, p_] := Module[{mm = MAXDEG + JSG + 2, acc = sCon[1, 0], pw = sCon[1, 0]},
   If[! nilpQ[U], Print["  sBin: U is not nilpotent"]; Abort[]];
   Do[pw = sMul[pw, U]; If[sLs[pw] === {} || Union[Expand[sLs[pw]]] === {0}, Break[]];
      acc = sAdd2[acc, sSc[pw, Binomial[p, m], 0]], {m, 1, mm}]; acc];
sLog1p[U_] := Module[{mm = MAXDEG + JSG + 2, acc = sZ, pw = sCon[1, 0]},
   If[! nilpQ[U], Print["  sLog1p: U is not nilpotent"]; Abort[]];
   Do[pw = sMul[pw, U]; If[sLs[pw] === {} || Union[Expand[sLs[pw]]] === {0}, Break[]];
      acc = sAdd2[acc, sSc[pw, (-1)^(m + 1)/m, 0]], {m, 1, mm}]; acc];
sgC[A_, j_] := sNrm@{sOf[A], sTp[A], Expand[Coefficient[#, sg, j]] & /@ sLs[A]};
sg0[A_] := sgC[A, 0];
sZeroQ[A_] := (sLs[A] === {}) || Union[Expand[sLs[A]]] === {0};
sVal[A_] := Module[{p = SelectFirst[Range[sOf[A], Min[sLast[A], sTp[A]]], Expand[sGet[A, #]] =!= 0 &]},
   If[MissingQ[p], Infinity, p]];
nMon[e_] := Which[e === 0, 0, NumberQ[e], 1, Head[Expand[e]] === Plus, Length[List @@ Expand[e]], True, 1];
homQ[e_, d_] := Module[{ex, num, den, dn, dd},
   If[Expand[e] === 0, Return[True]];
   ex = Together[e]; num = Expand[Numerator[ex]]; den = Expand[Denominator[ex]];
   dn = Union[Total[Exponent[#, yv4]] & /@ If[Head[num] === Plus, List @@ num, {num}]];
   dd = Union[Total[Exponent[#, yv4]] & /@ If[Head[den] === Plus, List @@ den, {den}]];
   Length[dn] == 1 && Length[dd] == 1 && dn[[1]] - dd[[1]] == d];
sHomQ[A_] := AllTrue[Range[Length[sLs[A]]], homQ[sLs[A][[#]] /. sg -> 0, sOf[A] + # - 1] &];
sPolyQ[A_] := AllTrue[sLs[A], PolynomialQ[#, yv4] &];
sTrunc[A_, d_] := {sOf[A], Min[sTp[A], d],
   If[Min[sTp[A], d] < sOf[A], {}, Take[sLs[A], UpTo[Min[sTp[A], d] - sOf[A] + 1]]]};
sPoly[A_, d_] := Sum[sGet[A, k], {k, Max[sOf[A], 0], Min[d, sTp[A]]}];
sNegPart[A_] := Table[sGet[A, k], {k, sOf[A], -1}];
Module[{A, B, C1, C2, U, S, L},
  A = {0, MAXDEG, Table[If[k == 0, 2, ya^k/tt^k], {k, 0, Min[3, MAXDEG]}]};
  B = sInv[A]; C1 = sMul[A, B];
  check["series-ring self-test: A A^(-1) = 1 for A = 2 + ya/tt + ... (a unit with a tt-denominator)",
   sOf[C1] == 0 && sGet[C1, 0] === 1 && AllTrue[Range[1, Min[3, sTp[C1]]], Expand[sGet[C1, #]] === 0 &]];
  A = {1, MAXDEG, Table[tt^(k + 1), {k, 0, Min[4, MAXDEG - 1]}]};
  B = sInv[A]; C2 = sMul[A, B];
  check["series-ring self-test: offsets add and invert (offset 1 -> offset -1, A A^(-1) = 1)",
   sOf[B] == -1 && sOf[C2] == 0 && sGet[C2, 0] === 1 && AllTrue[Range[1, Min[3, sTp[C2]]], Expand[sGet[C2, #]] === 0 &]];
  U = sCon[ya, 1]; S = sBin[U, -1/2]; L = sLog1p[U];
  check["series-ring self-test: (1+U)^(-1/2) squares to 1/(1+U) and log(1+U) = U - U^2/2 + ...",
   AllTrue[Range[0, Min[5, MAXDEG]], Expand[sGet[sMul[sMul[S, S], sAdd2[sCon[1, 0], U]], #] - If[# == 0, 1, 0]] === 0 &] &&
    AllTrue[Range[1, Min[5, MAXDEG]], Expand[sGet[L, #] - (-1)^(# + 1) ya^#/#] === 0 &]];
  check["series-ring self-test: the tracked top is the true one -- the square of a series of offset -1 " <>
    "known to top T is exact only to T - 1",
   Module[{X = {-1, 5, Table[1/tt^1, {k, 0, 6}]}}, sTp[sMul[X, X]] == 4]]];

(* ==========================================================================
   3. W OF eq:Wy, THE QUINTIC Q, THE FIVE CRITICAL POINTS         (s1-cand.wls Sec. 1)
   ========================================================================== *)
section["3. W (eq:Wy), the quintic Q, the five critical points and L_beta(y)"];

Wy[xi_] := xi^2 - 2 - ya xi + ym1 + (yb^2 + yab^2 - yb yab xi)/(xi^2 - 4);      (* eq:Wy *)
Wst[xi_] := xi^2 - 2 - ya xi + ym1 + tt^2/(xi - 2) - ss^2/(xi + 2);
stRule = {ss -> (yb + yab)/2, tt -> (yb - yab)/2};
check["W in the (y_a, s, t, y_-1) form used here equals eq:Wy, s = (y_b+y_ab)/2, t = (y_b-y_ab)/2 " <>
   "(so t^2/(xi-2) - s^2/(xi+2) = omega_+/(xi-2) + omega_-/(xi+2), VJKM l. 406-409)",
  Together[(Wst[X] /. stRule) - Wy[X]] === 0];
QyX = Together[(X^2 - 4)^2 D[Wy[X], X]];
Qst[xi_] := (2 xi - ya) (xi^2 - 4)^2 - tt^2 (xi + 2)^2 + ss^2 (xi - 2)^2;        (* VJKM l. 407 *)
Fp[d_] := (4 + 2 tt d - ya) d^2 (4 + tt d)^2 - (4 + tt d)^2 + ss^2 d^2;          (* VJKM l. 408 *)
Fm[e_] := (-4 + 2 ss e - ya) e^2 (ss e - 4)^2 - tt^2 e^2 + (ss e - 4)^2;         (* VJKM l. 409 *)
check["Q := (xi^2-4)^2 W'(xi) = Qst, and Q(2 + t d) = t^2 Fp(d), Q(-2 + s e) = s^2 Fm(e) (VJKM l. 410-417)",
  Expand[(Qst[X] /. stRule) - QyX] === 0 && Expand[Qst[2 + tt dd] - tt^2 Fp[dd]] === 0 &&
   Expand[Qst[-2 + ss ee] - ss^2 Fm[ee]] === 0];
check["at y = 0 the five roots are SIMPLE in the branch variables: Fp = 64 d^2 - 16, Fm = 16 - 64 e^2 " <>
   "(d, e = +-1/2) and Q'(0) = 32, so the five branches are analytic at the orbifold point",
  Expand[(Fp[dd] /. {ya -> 0, ss -> 0, tt -> 0}) - (64 dd^2 - 16)] === 0 &&
   Expand[(Fm[ee] /. {ya -> 0, ss -> 0, tt -> 0}) - (16 - 64 ee^2)] === 0 &&
   (D[Qst[X], X] /. {X -> 0, ya -> 0, ss -> 0, tt -> 0}) === 32];
gr3 = {ya -> gg ya, ss -> gg ss, tt -> gg tt};                                    (* VJKM l. 424 *)
solveOrd[FV_, v0_, dmax_] := Module[{v = v0, dF0},                                (* VJKM l. 425-428 *)
   dF0 = (D[FV, VV] /. gg -> 0) /. VV -> v0;
   Do[v = v - Coefficient[Expand[FV /. VV -> v], gg, k] gg^k/dF0, {k, 1, dmax}];
   Expand[v]];
serFromGg[p_, off_, mono_] := {off, MAXDEG, Table[Expand[mono Coefficient[p, gg, m]], {m, 0, MAXDEG - off}]};
serFromPoly[p_] := Module[{e = Expand[p /. Thread[yv4 -> gg yv4]], dm},
   dm = If[Expand[p] === 0, 0, Exponent[e, gg]];
   {0, INFTOP, Table[Coefficient[e, gg, d], {d, 0, dm}]}];
rootSer = timed["the five critical points as graded series (VJKM l. 429-436)",
  Module[{xi0, dP, eM, r = <||>},
   xi0 = solveOrd[Qst[VV] /. gr3, 0, MAXDEG];
   Do[dP[s] = solveOrd[Fp[VV] /. gr3, s/2, MAXDEG]; eM[s] = solveOrd[Fm[VV] /. gr3, s/2, MAXDEG], {s, {1, -1}}];
   r["0"] = serFromGg[xi0, 0, 1];
   Do[r[{"+2,+", "+2,-"}[[(3 - s)/2]]] = sAdd2[sCon[2, 0], serFromGg[dP[s], 1, tt]];
      r[{"-2,+", "-2,-"}[[(3 - s)/2]]] = sAdd2[sCon[-2, 0], serFromGg[eM[s], 1, ss]], {s, {1, -1}}];
   r]];
Print["    xi_beta through y-degree 1: ", istr[AssociationMap[sPoly[rootSer[#], 1] &, labels]]];
check["the five xi_beta(y) are graded series with leading terms (0, 2, 2, -2, -2) and homogeneous entries",
  Table[sGet[rootSer[b], 0], {b, labels}] === {0, 2, 2, -2, -2} && AllTrue[labels, sHomQ[sTrunc[rootSer[#], 6]] &]];
serHorner[cs_List, A_] := Fold[sAdd2[sMul[#1, A], #2] &, Last[cs], Reverse[Most[cs]]];
qcl = Table[serFromPoly[Coefficient[Expand[Qst[X]], X, i]], {i, 0, 5}];
qRes = AssociationMap[serHorner[qcl, rootSer[#]] &, labels];
Print["    residual Q(xi_beta): {top, nonzero entries} per beta: ",
  istr[AssociationMap[{sTp[qRes[#]], Count[Expand[sLs[qRes[#]]], x_ /; x =!= 0]} &, labels]]];
check["CERTIFICATE: Q(xi_beta(y)) = 0 as a graded series for all five beta (the five series really are " <>
   "roots of Q = (xi^2-4)^2 W'(xi))", AllTrue[labels, sZeroQ[qRes[#]] &]];
check["VIETA: prod_beta (X - xi_beta(y)) = Q(X)/2 through y-degree " <> ToString[Min[6, MAXDEG]] <>
   ", so the five series are the five distinct roots of Q, not repetitions",
  Module[{d = Min[6, MAXDEG], pr, tg, df},
   pr = Expand[Product[XX - sPoly[rootSer[c], d], {c, labels}]]; tg = Expand[Qst[XX]/2];
   AllTrue[Range[0, 5], (df = Expand[Coefficient[pr - tg, XX, #] /. Thread[yv4 -> gg yv4]];
      AllTrue[Range[0, d], Coefficient[df, gg, #] === 0 &]) &]]];

(* ==========================================================================
   4. THE LAPLACE JET AT xi_beta IN THE RESCALED VARIABLE sigma   (s1-cand.wls Sec. 2)

   v - v_beta = (U/2) sigma, U^2 = xi_beta^2 - 4, so that
      xi(sigma) = xi_beta cosh((U/2) sigma) + U sinh((U/2) sigma)
                = xi_beta C(R sigma^2) + 2 R sigma S(R sigma^2),  R = U^2/4,
   which involves only EVEN powers of U: no square roots anywhere.  g_j := (U/2)^j F_j.
   ========================================================================== *)
section["4. The Laplace jet g_j = (U/2)^j F^(j)(v_beta) and the Hessian closed forms"];

muOf[beta_] := Switch[beta, "0", {1, 0}, "+2,+" | "+2,-", {tt, 1}, "-2,+" | "-2,-", {ss, 1}];
jetOf[beta_] := Module[{XI, R2, R2p, CH, SH, XIs, Gm, Gp, Wser, Wc, V, Fser, g, G, F2, mu, dmu},
   {mu, dmu} = muOf[beta];
   XI = rootSer[beta];
   R2 = sSc[sMul[sAdd2[XI, sCon[-2, 0]], sAdd2[XI, sCon[2, 0]]], 1/4, 0];              (* R = (xi^2-4)/4 *)
   R2p = NestList[sMul[#, R2] &, sCon[1, 0], Ceiling[JSG/2] + 1];
   CH = sAdd @@ Table[sSc[R2p[[m + 1]], sg^(2 m)/(2 m)!, 0], {m, 0, Ceiling[JSG/2]}];
   SH = sAdd @@ Table[sSc[R2p[[m + 1]], sg^(2 m)/(2 m + 1)!, 0], {m, 0, Ceiling[JSG/2]}];
   XIs = sAdd2[sMul[XI, CH], sSc[sMul[R2, SH], 2 sg, 0]];                               (* xi(sigma) *)
   Gm = sAdd2[XIs, sCon[-2, 0]]; Gp = sAdd2[XIs, sCon[2, 0]];
   Wser = sAdd[sMul[XIs, XIs], sCon[-2, 0], sSc[XIs, -ya, 1], sCon[ym1, 1],
               sSc[sInv[Gm], tt^2, 2], sSc[sInv[Gp], -ss^2, 2]];
   Wc = sg0[Wser];                                                                      (* W_beta(y) *)
   V = sMul[sAdd2[Wser, sNeg[Wc]], sInv[Wc]];
   Fser = sLog1p[V];                                                                    (* F(sigma) - F(0) *)
   g = Table[sSc[sgC[Fser, j], j!, 0], {j, 0, JSG}];
   G = Table[sSc[g[[j + 1]], 1/mu, -dmu], {j, 0, JSG}];                                 (* rescaled: G_j = g_j/mu *)
   F2 = sMul[G[[3]], sInv[sSc[R2, 1/mu, -dmu]]];                                        (* F''(v_beta) = g_2/(U/2)^2 *)
   <|"XI" -> XI, "R2" -> R2, "W" -> Wc, "g" -> g, "G" -> G, "mu" -> {mu, dmu}, "F2" -> F2|>];
jets = timed["Laplace jets g_j, j <= " <> ToString[JSG] <> ", at the five beta", AssociationMap[jetOf, labels]];
Print["    tops (largest exact y-degree): xi_beta ", istr[Table[sTp[jets[b]["XI"]], {b, labels}]],
  ", W_beta ", istr[Table[sTp[jets[b]["W"]], {b, labels}]], ", g_j (j>=2) ",
  istr[Table[Union[Table[sTp[jets[b]["g"][[j + 1]]], {j, 2, JSG}]], {b, labels}]], ", F'' ",
  istr[Table[sTp[jets[b]["F2"]], {b, labels}]]];
Print["    y-valuations of g_2..g_", JSG, " per beta: ",
  istr[AssociationMap[Table[sVal[jets[#]["g"][[j + 1]]], {j, 2, JSG}] &, labels]]];
check["CRITICAL POINT: g_1 = (U/2) F'(v_beta) = 0 identically, all five beta -- computed from the jet, " <>
   "not imposed; this is the check that xi_beta is a critical point of F = log W in v and that " <>
   "xi(sigma) is the right parametrisation", AllTrue[labels, sZeroQ[jets[#]["g"][[2]]] &]];
check["g_0 = 0 (the sigma^0 part of log(W(sigma)/W_beta) vanishes by construction)",
  AllTrue[labels, sZeroQ[jets[#]["g"][[1]]] &]];
Do[check["  jet non-vacuous, beta = " <> b <> ": g_2, ..., g_" <> ToString[JSG] <> " are all nonzero",
   AllTrue[Range[2, JSG], ! sZeroQ[jets[b]["g"][[# + 1]]] &]], {b, labels}];
check["all g_j (j >= 2) have y-valuation exactly 1 at the four clustered beta -- the intrinsic scale of " <>
   "the coalescence (F_j itself is of y-order 1 - j/2 there, half-integral for odd j).  At beta = 0: " <>
   "valuation 0 for even j and >= 1 for odd j (F is even in v at y = 0)",
  AllTrue[Rest[labels], Function[b, AllTrue[Range[2, JSG], sVal[jets[b]["g"][[# + 1]]] == 1 &]]] &&
   AllTrue[Range[2, JSG], If[EvenQ[#], sVal[jets["0"]["g"][[# + 1]]] == 0, sVal[jets["0"]["g"][[# + 1]]] >= 1] &]];
Do[check["  rescaled jet G_j = g_j/mu_beta (mu = t, s, 1), beta = " <> b <> ": y-valuation 0 for every " <>
    "even j >= 2, so every inversion below is loss-free",
   AllTrue[Range[2, JSG], If[EvenQ[#], sVal[jets[b]["G"][[# + 1]]] == 0, sVal[jets[b]["G"][[# + 1]]] >= 0] &]],
 {b, labels}];
Print["    F''(v_beta) at y = 0 per beta: ", istr[AssociationMap[sGet[jets[#]["F2"], 0] &, labels]]];
check["F''(v_beta(0)) = 16 at the four clustered beta and 4 at beta = 0, all nonzero, so the " <>
   "normalisation of the amplitude exists.  (16 is lim_{y->0} F'' at the MOVING critical point, not the " <>
   "value 4 of F'' at the y = 0 critical point xi = 2: the pair collides with the double pole.)",
  AssociationMap[sGet[jets[#]["F2"], 0] &, labels] ===
   <|"0" -> 4, "+2,+" -> 16, "+2,-" -> 16, "-2,+" -> 16, "-2,-" -> 16|>];
check["CLOSED FORM 1 (symbolic): with xi = 2 cosh v, d^2/dv^2 log W(xi(v)) = (xi^2-4) W''(xi)/W(xi) at " <>
   "any v with W'(xi) = 0, since (dxi/dv)^2 = xi^2 - 4 and d^2xi/dv^2 = xi",
  Module[{e = D[Log[Wf[2 Cosh[v]]], {v, 2}] /. Derivative[1][Wf][_] -> 0},
   Simplify[e - 4 Sinh[v]^2 Wf''[2 Cosh[v]]/Wf[2 Cosh[v]]] === 0]];
check["CLOSED FORM 2 (symbolic): Q'(xi) = (xi^2-4)^2 W''(xi) + 4 xi (xi^2-4) W'(xi), so at a critical " <>
   "point F''(v_beta) = Q'(xi_beta)/((xi_beta^2-4) W_beta)",
  Together[D[Qst[X], X] - ((X^2 - 4)^2 D[Wst[X], {X, 2}] + 4 X (X^2 - 4) D[Wst[X], X])] === 0];
qpcl = Table[serFromPoly[Coefficient[Expand[D[Qst[X], X]], X, i]], {i, 0, 4}];
F2alt = AssociationMap[Function[b, Module[{XI = rootSer[b]},
    sMul[serHorner[qpcl, XI], sInv[sMul[sMul[sAdd2[XI, sCon[-2, 0]], sAdd2[XI, sCon[2, 0]]], jets[b]["W"]]]]]], labels];
check["CLOSED FORM 2 as graded series: the F''(v_beta) computed from the sigma-jet equals " <>
   "Q'(xi_beta)/((xi_beta^2-4) W_beta) through y-degree " <> ToString[NDEG] <> ", all five beta -- so " <>
   "A^(0)_beta lies in the ring generated by xi_beta, W_beta and the coefficients of W",
  AllTrue[labels, Module[{d = Min[NDEG, sTp[jets[#]["F2"]], sTp[F2alt[#]]]},
     d >= NDEG && sZeroQ[sTrunc[sAdd2[jets[#]["F2"], sNeg[F2alt[#]]], d]]] &]];
F2vie = AssociationMap[Function[b, Module[{XI = rootSer[b], others},
    others = sProd[Table[sAdd2[XI, sNeg[rootSer[c]]], {c, DeleteCases[labels, b]}]];
    sMul[sSc[others, 2, 0], sInv[sMul[sMul[sAdd2[XI, sCon[-2, 0]], sAdd2[XI, sCon[2, 0]]], jets[b]["W"]]]]]], labels];
check["CLOSED FORM 3 as graded series (Vieta): F''(v_beta) = 2 prod_(beta'=/=beta)(xi_beta - xi_beta')/" <>
   "((xi_beta^2-4) W_beta) through y-degree " <> ToString[Min[NDEG, 4]] <> ", all five beta.  This " <>
   "exhibits the coalescence: at a clustered beta both the product and xi_beta^2 - 4 vanish to first " <>
   "order in y and the quotient tends to 16",
  AllTrue[labels, Module[{d = Min[NDEG, sTp[jets[#]["F2"]], sTp[F2vie[#]]]},
     d >= Min[NDEG, 4] && sZeroQ[sTrunc[sAdd2[jets[#]["F2"], sNeg[F2vie[#]]], d]]] &]];
(* the critical values and L_beta = 2 log(W_beta/W_beta(0)), used by the h-side in Sec. 6 *)
toY[e_] := Expand[Together[e] /. stRule];
hpY[e_, d_] := Coefficient[Expand[e /. Thread[{ya, yb, yab, ym1} -> gg {ya, yb, yab, ym1}]], gg, d];
cutY[e_, d_] := Sum[hpY[e, k], {k, 0, d}];
W0v = AssociationMap[sGet[jets[#]["W"], 0] &, labels];
Print["    W_beta(0) per beta: ", istr[W0v]];
check["W_beta(0) = (-2, 2, 2, 2, 2) for beta = (0, +2+, +2-, -2+, -2-), as in verify-JKmirror.wls",
  Values[W0v] === {-2, 2, 2, 2, 2}];
LY = timed["L_beta(y) = 2 log(W_beta(y)/W_beta(0)) through degree " <> ToString[NDEG],
   AssociationMap[Function[b, toY[sPoly[sSc[sLog1p[sAdd2[sSc[jets[b]["W"], 1/W0v[b], 0], sCon[-1, 0]]], 2, 0],
      Min[NDEG, sTp[jets[b]["W"]]]]]], labels]];
check["L_beta(0) = 0, L_beta is a nonzero rational polynomial in y of degree <= " <> ToString[NDEG] <>
   " for all five beta, and the five are pairwise distinct",
  AllTrue[labels, (LY[#] /. Thread[{ya, yb, yab, ym1} -> 0]) === 0 && PolynomialQ[LY[#], {ya, yb, yab, ym1}] &&
     Expand[LY[#]] =!= 0 &] && DuplicateFreeQ[Expand /@ Values[LY]]];
check["exp/log consistency: W_beta(0) e^{L_beta/2} = W_beta(y) through degree " <> ToString[NDEG] <>
   ", all five beta (so L_beta is the logarithm of the critical value, not of something else)",
  AllTrue[labels, Module[{d = Min[NDEG, sTp[jets[#]["W"]]], ex = 1, tp = 1},
     Do[tp = cutY[Expand[tp LY[#]/(2 m)], d]; ex = ex + tp, {m, 1, d}];
     Expand[cutY[W0v[#] ex - toY[sPoly[jets[#]["W"], d]], d]] === 0] &]];

(* ==========================================================================
   5. THE CANDIDATE A^cand_beta                                   (s1-cand.wls Sec. 3)
   ========================================================================== *)
section["5. The candidate: P_k(y), its regularity, the prefactor, [z^k] A^cand"];

monsOf[expr_] := Module[{tg = Together[expr], num},
   num = Expand[Numerator[tg]]; {If[Head[num] === Plus, List @@ num, {num}],
   Denominator[tg] /. f[_] -> 1, Exponent[Denominator[tg], f[2]]}];
serMon[t_, gl_] := sSc[sProd[Table[sPow[gl[[j + 1]], Exponent[t, f[j]]], {j, 2, JSG}]], (t /. f[_] -> 1), 0];
check["structural: in every monomial of every P_k, (number of f-factors in the numerator) - (power of " <>
   "f_2 in the denominator) = -k, k = 1.." <> ToString[KMAX] <> " (the h-counting of the Wick expansion); " <>
   "hence P_k = mu_beta^(-k) x (the same expression in the rescaled G_j) and the only unavoidable " <>
   "precision loss is those k orders",
  AllTrue[Range[KMAX], Function[k, Module[{mm = monsOf[PK[[k]]]},
     AllTrue[mm[[1]], Total[Table[Exponent[#, f[j]], {j, 2, JSG}]] - mm[[3]] == -k &]]]]];
evalP[expr_, gl_] := Module[{mm = monsOf[expr]},
   sMul[sSc[sAdd @@ (serMon[#, gl] & /@ mm[[1]]), 1/mm[[2]], 0], sPow[sInv[gl[[3]]], mm[[3]]]]];
Pser = timed["P_k(y) at the five critical points",
   Association @ Table[b -> Table[Module[{mu = jets[b]["mu"]},
      sSc[evalP[PK[[k]], jets[b]["G"]], mu[[1]]^(-k), -k mu[[2]]]], {k, 1, KMAX}], {b, labels}]];
(* the y-valuation of an individual monomial of P_k, by additivity of the valuation (the entries live in
   an integral domain), cross-checked against the direct computation for k = 1 below *)
valMon[t_, b_, k_] := Module[{mm = monsOf[PK[[k]]], gl = jets[b]["G"], mu = jets[b]["mu"]},
   Sum[Exponent[t, f[j]] sVal[gl[[j + 1]]], {j, 2, JSG}] - mm[[3]] sVal[gl[[3]]] - k mu[[2]]];
monOff = AssociationMap[Function[b, Table[Sort[Union[valMon[#, b, k] & /@ monsOf[PK[[k]]][[1]]]], {k, KMAX}]],
   labels];
Print["    y-valuations of the individual monomials of P_k BEFORE summation (beta -> {k = 1, ...}): ",
  istr[monOff]];
check["the additivity used for those valuations is correct: for k = 1 the two monomials of P_1, " <>
   "evaluated as full graded series, have exactly the printed valuations, at all five beta",
  AllTrue[labels, Function[b, Module[{mm = monsOf[PK[[1]]], mu = jets[b]["mu"], gl = jets[b]["G"]},
     Sort[Union[Table[sVal[sSc[sMul[serMon[t, gl], sPow[sInv[gl[[3]]], mm[[3]]]], mu[[1]]^(-1), -mu[[2]]]],
        {t, mm[[1]]}]]] === monOff[b][[1]]]]]];
Print["    P_k(y): {valuation, top} per beta: ",
  istr[AssociationMap[Table[{sVal[Pser[#][[k]]], sTp[Pser[#][[k]]]}, {k, KMAX}] &, labels]]];
Do[check["REGULARITY of P_" <> ToString[k] <> ": at all five beta, P_" <> ToString[k] <> "(y) has no entry " <>
    "of negative y-degree and no tt- or ss-denominator, i.e. it is a power series in y through degree " <>
    ToString[NDEG] <> " -- while its individual monomials have poles of order " <> ToString[k] <>
    " at the coalescence locus y_b = +-y_ab (valuations printed above)",
   AllTrue[labels, Count[Expand[sNegPart[Pser[#][[k]]]], x_ /; x =!= 0] == 0 &&
      sPolyQ[sTrunc[Pser[#][[k]], NDEG]] && sTp[Pser[#][[k]]] >= NDEG &]], {k, KMAX}];
check["non-vacuity of the regularity checks: at each of the four clustered beta at least one monomial of " <>
   "P_1 really does have a pole (valuation < 0), so the vanishing of the negative-degree part is a " <>
   "genuine cancellation", AllTrue[Rest[labels], Min[monOff[#][[1]]] < 0 &]];
Pref = AssociationMap[Function[b,
    sBin[sAdd2[sSc[jets[b]["F2"], 1/sGet[jets[b]["F2"], 0], 0], sCon[-1, 0]], -1/2]], labels];
Print["    prefactor [F''(v_beta)/F''(v_beta(0))]^(-1/2): {valuation, value at y = 0, top, polynomial?, " <>
  "homogeneous?} per beta:"];
Do[Print["      ", istr[{b, sVal[Pref[b]], sGet[Pref[b], 0], sTp[Pref[b]], sPolyQ[sTrunc[Pref[b], NDEG]],
   sHomQ[sTrunc[Pref[b], Min[NDEG, 6]]]}]], {b, labels}];
check["the prefactor is a power series in y with constant term 1, no negative degrees, no tt- or " <>
   "ss-denominators and homogeneous entries, all five beta",
  AllTrue[labels, sVal[Pref[#]] == 0 && sGet[Pref[#], 0] === 1 && sTp[Pref[#]] >= NDEG &&
     Count[Expand[sNegPart[Pref[#]]], x_ /; x =!= 0] == 0 &&
     sPolyQ[sTrunc[Pref[#], NDEG]] && sHomQ[sTrunc[Pref[#], Min[NDEG, 6]]] &]];
Acoef = AssociationMap[Function[b, Module[{P0, Q},
    P0 = Table[sGet[Pser[b][[k]], 0], {k, KMAX}];
    Q = {sCon[1, 0]};
    Do[AppendTo[Q, sAdd2[Pser[b][[k]], sNeg[sAdd @@ Table[sSc[Q[[k - i + 1]], P0[[i]], 0], {i, 1, k}]]]], {k, 1, KMAX}];
    Table[sSc[sMul[Pref[b], Q[[k + 1]]], 1/2^k, 0], {k, 0, KMAX}]]], labels];
P0tab = AssociationMap[Table[sGet[Pser[#][[k]], 0], {k, KMAX}] &, labels];
Print["    P_k(0) per beta: ", istr[P0tab]];
check["the P_k(0) are rational numbers and [z^k] A^cand(0) = delta_(k,0) (the normalisation at y = 0)",
  AllTrue[labels, AllTrue[P0tab[#], NumberQ] &] &&
   AllTrue[labels, Table[sGet[Acoef[#][[k + 1]], 0], {k, 0, KMAX}] === Join[{1}, ConstantArray[0, KMAX]] &]];
check["the candidate is exact to y-degree >= " <> ToString[NDEG] <> " at every z-order and every beta " <>
   "(tracked tops " <> istr[AssociationMap[Table[sTp[Acoef[#][[k + 1]]], {k, 0, KMAX}] &, labels]] <> ")",
  AllTrue[labels, AllTrue[Table[sTp[Acoef[#][[k + 1]]], {k, 0, KMAX}], # >= NDEG &] &]];
Acan = AssociationMap[Function[b, Table[toY[sPoly[Acoef[b][[k + 1]], NDEG]], {k, 0, KMAX}]], labels];
Do[Print["    beta = ", b, ": [z^0] A = ", istr[cutY[Acan[b][[1]], Min[1, NDEG]]], " + O(y^2)"], {b, labels}];

(* ==========================================================================
   6. THE h-SIDE: J^OP FROM FORMULA A, Delta^{-1}, TEST (b), sigma, h^(k)   (s1-hz.wls)

   Machinery copied from verify-JKmirror.wls (VJKM), with its line citations:
     l. 103-124 group data and component map;  l. 127-134 polynomial helpers;
     l. 140-188 the weight-graded series ring;  l. 198-218 the projection phi_alpha and the
     normalisation at y = 0;  l. 222-226 test (b);  l. 281-289 Delta^{-1} at lambda = 1.
   ========================================================================== *)
section["6. h_alpha^(k) from Formula A: test (b), sigma, and the z-truncation control"];

chi = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1},
       {1, 1, -1, -1, 1}, {2, -2, 0, 0, 0}};                                 (* VJKM l. 103-104 *)
dims = chi[[All, 1]]; clSize = {1, 1, 2, 2, 2}; nG = 8;                      (* VJKM l. 105 *)
compNames = {"[a]", "[b]", "[ab]", "[-1]", "0"};                             (* VJKM l. 118 *)
compIdx = {3, 4, 5, 2, 1};                                                   (* VJKM l. 119-121 *)
toMainTex[l_List] := Module[{r = ConstantArray[0, 5]}, Do[r[[compIdx[[c]]]] = l[[c]], {c, 5}]; r];
yv = {ya, yb, yab, ym1};                                                     (* VJKM l. 127-134 *)
termsOf[e_] := With[{ex = Expand[e]}, Which[ex === 0, {}, Head[ex] === Plus, List @@ ex, True, {ex}]];
cutZ[e_] := Total[Select[termsOf[e], Exponent[#, z] <= ZMAX &]];
cutYz[e_, d_] := Total[Select[termsOf[e], Total[Exponent[#, yv]] <= d &]];
nT[e_] := Length[termsOf[e]];
toG[e_, vars_, nn_, zm_] := Module[{ex, lo},                                 (* VJKM l. 140-145 *)
   ex = Expand[(e /. Thread[vars -> gD eW vars]) /. z -> eW];
   If[ex === 0, Return[ConstantArray[0, {nn + 1, zm + 1}]]];
   lo = Exponent[ex, eW, Min];
   If[lo < 0, Print["  toG: a term of negative weight ", lo]; Abort[]];
   PadRight[CoefficientList[ex, {gD, eW}], {nn + 1, zm + 1}]];
numArrQ[S_] := MatrixQ[S, NumberQ];                                          (* VJKM l. 152-160 *)
monF[S_, d_] := If[numArrQ[S], sR^d, 1];
zc[S_, k_] := Expand[Sum[If[0 <= d + k <= Length[S[[1]]] - 1, S[[d + 1, d + k + 1]] monF[S, d], 0],
   {d, 0, Length[S] - 1}]];
unitLike[S_] := ReplacePart[ConstantArray[0, Dimensions[S]], {1, 1} -> 1];
degree0[p_, nn_, zm_] := Module[{c = CoefficientList[p, z]},
   ReplacePart[ConstantArray[0, {nn + 1, zm + 1}], {1} -> PadRight[c, zm + 1]]];
linS[cs_List, arrs_List] := Map[Expand, Sum[cs[[i]] arrs[[i]], {i, Length[arrs]}], {2}];
nzPos[A_] := Position[A, x_ /; x =!= 0, {2}, Heads -> False];
mulG[A_, B_] := Module[{dm = Dimensions[A], Cm, pa = nzPos[A], pb = nzPos[B]},             (* VJKM l. 161-165 *)
   Cm = ConstantArray[0, dm];
   Do[Do[With[{i = p[[1]] + q[[1]] - 1, j = p[[2]] + q[[2]] - 1},
       If[i <= dm[[1]] && j <= dm[[2]], Cm[[i, j]] += A[[p[[1]], p[[2]]]] B[[q[[1]], q[[2]]]]]], {q, pb}], {p, pa}];
   Map[Expand, Cm, {2}]];
mulR[A_, B_] := Module[{nd = Length[A], nw = Length[A[[1]]]},
   Table[Take[Sum[ListConvolve[A[[i]], B[[d - i + 1]], {1, -1}, 0], {i, 1, d}], nw], {d, 1, nd}]];
mulS[A_, B_] := If[numArrQ[A] && numArrQ[B], mulR[A, B], mulG[A, B]];
convRaw[a_List, b_List] := If[VectorQ[a, NumberQ] && VectorQ[b, NumberQ],                  (* VJKM l. 174-177 *)
   Take[ListConvolve[a, b, {1, -1}, 0], Length[a]],
   Module[{nw = Length[a], res = ConstantArray[0, Length[a]], ia, ib},
     ia = Flatten[Position[a, x_ /; x =!= 0, {1}, Heads -> False]];
     ib = Flatten[Position[b, x_ /; x =!= 0, {1}, Heads -> False]];
     Do[If[i + j - 1 <= nw, res[[i + j - 1]] += a[[i]] b[[j]]], {i, ia}, {j, ib}]; res]];
expE[A_] := Module[{nn = Length[A] - 1, G},                                                (* VJKM l. 182-185 *)
   G = ConstantArray[0, Dimensions[A]]; G[[1]] = unitLike[A][[1]];
   Do[G[[d + 1]] = Expand /@ (Sum[convRaw[i A[[i + 1]], G[[d - i + 1]]], {i, 1, d}]/d), {d, 1, nn}];
   G];
negCount[S_] := Sum[If[w < d, nMon[S[[d + 1, w + 1]]], 0], {d, 0, Length[S] - 1}, {w, 0, Length[S[[1]]] - 1}];
gco[0, k_] := 2 BernoulliB[k + 1]/(k (k + 1));                                             (* VJKM l. 281-289 *)
gco[1, k_] := 2 (2^-k - 1) BernoulliB[k + 1]/(k (k + 1));
gco[i_, k_] := (4^-k - 2^-k) BernoulliB[k + 1]/(k (k + 1));
expTrunc[s_] := Module[{r = 1, t = 1}, Do[t = cutZ[Expand[t s/m]]; r += t, {m, 1, ZMAX}]; Expand[r]];
dInv[g_] := Table[If[i == 0, 1/lam, 1] expTrunc[-Sum[g[i, k] (z/lam)^k, {k, ZMAX}]], {i, 0, 4}];
invSer[P_] := Module[{p0 = Coefficient[P, z, 0], r, s = 1, t = 1},
   r = Expand[(P - p0)/p0]; Do[t = cutZ[Expand[-t r]]; s += t, {m, 1, ZMAX}]; Expand[s/p0]];
check["copied group data: sum_i |gamma_i| chi_a chi_b = |G| delta_ab, sum_a d_a^2 = |G|, compIdx = (3,4,5,2,1)",
  Table[Sum[clSize[[i]] chi[[a, i]] chi[[b, i]], {i, 5}], {a, 5}, {b, 5}] === nG IdentityMatrix[5] &&
   Total[dims^2] === nG && toMainTex[compNames] === {"0", "[-1]", "[a]", "[b]", "[ab]"}];

Get[INF];
check["isum-formula.wl defines Igen (Formula A, prop:isum)", DownValues[Igen] =!= {}];
nsUpTo[d_] := Select[Tuples[Range[0, d], 4], Total[#] <= d &];                             (* VJKM l. 235-240 *)
nsN = nsUpTo[NDEG]; monsN = Times @@ (yv^#) & /@ nsN;
IgenTab = timed["I^c_n(h) for |n| <= " <> ToString[NDEG] <> ", five components",
   Table[Igen[c, n, 0], {c, compNames}, {n, nsN}]];
Jmd = Table[Expand[(IgenTab[[c]] . monsN) /. h -> 2/z], {c, 5}];
Jmt = toMainTex[Jmd];                       (* main.tex order (J^0, J^[-1], J^[a], J^[b], J^[ab]) *)
check["normalisation (VJKM l. 248-250): the linear parts of (J^0, J^[-1], J^[a], J^[b], J^[ab]) are " <>
   "(z, y_-1, y_a, y_b, y_ab)",
  Expand[cutYz[Jmt[[1]], 1] - z] === 0 &&
   Expand[Table[cutYz[Jmt[[i + 1]], 1] - {ym1, ya, yb, yab}[[i]], {i, 4}]] === {0, 0, 0, 0}];
ddI = dInv[gco] /. lam -> 1;
JzN = toG[#/z, yv, NDEG, ZMAX] & /@ Jmt;
vv5 = Table[mulS[degree0[ddI[[i]], NDEG, ZMAX], JzN[[i]]], {i, 5}];
phiA = Table[linS[Table[clSize[[i]] chi[[a, i]]/dims[[a]], {i, 5}], vv5], {a, 5}];         (* VJKM l. 199-201 *)
Pval = Table[Sum[phiA[[a, 1, w + 1]] z^w, {w, 0, ZMAX}], {a, 5}];
check["phi_alpha/z at y = 0 equals Delta_0(z)^{-1} for all five alpha (VJKM l. 315-316)",
  AllTrue[Pval, Expand[# - ddI[[1]]] === 0 &]];
Fnrm = Table[mulS[degree0[invSer[Pval[[a]]], NDEG, ZMAX], phiA[[a]]], {a, 5}];   (* F = Delta_0 phi_alpha/z *)
Egr = AssociationMap[expE[toG[-LY[#]/z, yv, NDEG, ZMAX]] &, labels];            (* e^{-L_c/z} *)
tbMat = timed["test (b) for all 25 pairs (alpha, c): negative powers of z in e^{-L_c/z} Delta_0 phi_alpha/z",
   Table[negCount[mulS[Egr[c], Fnrm[[a]]]], {a, 5}, {c, labels}]];
Print["    test (b) matrix (rows alpha = 1..5, columns c = ", istr[labels],
  "): number of forbidden coefficients"];
Do[Print["      alpha = ", a, ": ", istr[tbMat[[a]]]], {a, 5}];
sigmaHere = Table[Module[{p = Flatten[Position[tbMat[[a]], 0]]}, If[Length[p] == 1, labels[[p[[1]]]], None]], {a, 5}];
check["TEST (b) determines sigma: for each alpha exactly one label c makes " <>
   "e^{-L_c/z} Delta_0(z) phi_alpha/z free of negative powers of z, and the resulting map is the " <>
   "bijection sigma = (-2,-; -2,+; +2,+; +2,-; 0) of verify-JKmirror.wls",
  FreeQ[sigmaHere, None] && Sort[sigmaHere] === Sort[labels] && sigmaHere === sigmaExp];
check["CONTROL (wrong sigma) detected by test (b) itself: all 20 pairs (alpha, c) with c =/= sigma(alpha) " <>
   "have forbidden coefficients (counts printed above)",
  Count[Flatten[tbMat], 0] == 5 && AllTrue[Flatten[tbMat], IntegerQ]];
check["non-vacuity of test (b): both factors do have negative powers of z before multiplication (counts " <>
   istr[Table[{negCount[Fnrm[[a]]], negCount[Egr[sigmaHere[[a]]]]}, {a, 5}]] <> "), so the cancellation " <>
   "is non-trivial",
  AllTrue[Range[5], negCount[Fnrm[[#]]] > 0 && negCount[Egr[sigmaHere[[#]]]] > 0 &]];
hkOf[zmax_] := Block[{ZMAX = zmax}, Module[{ddL, JzL, vL, phL, res},
   ddL = dInv[gco] /. lam -> 1;
   JzL = toG[#/z, yv, NDEG, zmax] & /@ Jmt;
   vL = Table[mulS[degree0[ddL[[i]], NDEG, zmax], JzL[[i]]], {i, 5}];
   phL = Table[linS[Table[clSize[[i]] chi[[a, i]]/dims[[a]], {i, 5}], vL], {a, 5}];
   res = Table[Module[{P, F, Lg, H},
      P = Sum[phL[[a, 1, w + 1]] z^w, {w, 0, zmax}];
      F = mulS[degree0[invSer[P], NDEG, zmax], phL[[a]]];
      Lg = toG[-LY[sigmaHere[[a]]]/z, yv, NDEG, zmax];
      H = mulS[expE[Lg], F];
      <|"nForb" -> negCount[H], "h" -> Table[zc[H, k], {k, 0, KMAX}]|>], {a, 5}];
   res]];
hzA = timed["h_alpha^(k), k = 0.." <> ToString[KMAX] <> ", at ZMAX = " <> ToString[ZMAX], hkOf[ZMAX]];
hk = Table[hzA[[a]]["h"], {a, 5}];
check["h_alpha^(k)(0) = delta_(k,0) for k = 0.." <> ToString[KMAX] <> " (the normalisation of h at y = 0)",
  AllTrue[Range[5], Table[hk[[#, k + 1]] /. Thread[yv -> 0], {k, 0, KMAX}] ===
     Join[{1}, ConstantArray[0, KMAX]] &]];
Print["    number of monomials of h^(k) per alpha (k = 0..", KMAX, "):"];
Do[Print["      alpha = ", a, ": ", istr[Table[nMon[hk[[a, k + 1]]], {k, 0, KMAX}]]], {a, 5}];
hzB = timed["control: the same with ZMAX + 2 = " <> ToString[ZMAX + 2], hkOf[ZMAX + 2]];
check["CONTROL (z-truncation): raising ZMAX from " <> ToString[ZMAX] <> " to " <> ToString[ZMAX + 2] <>
   " leaves every h^(k) unchanged and test (b) still passes, so the h^(k) are exact, not truncation artefacts",
  AllTrue[Range[5], Expand[hzB[[#]]["h"] - hk[[#]]] === ConstantArray[0, KMAX + 1] && hzB[[#]]["nForb"] == 0 &]];
check["non-vacuity of that control: Delta_i^{-1} itself changes when ZMAX is raised (new terms at z^" <>
   ToString[ZMAX + 1] <> ", z^" <> ToString[ZMAX + 2] <> ")",
  Module[{dA = Block[{ZMAX = ZMAX}, dInv[gco] /. lam -> 1], dB = Block[{ZMAX = ZMAX + 2}, dInv[gco] /. lam -> 1]},
   AllTrue[Range[5], Exponent[dB[[#]], z] == ZMAX + 2 && Expand[dB[[#]] - dA[[#]]] =!= 0 &]]];
hzNoD = timed["control: Delta^{-1} omitted",
   Module[{phL},
     phL = Table[linS[Table[clSize[[i]] chi[[a, i]]/dims[[a]], {i, 5}], JzN], {a, 5}];
     Table[Module[{P, F, H},
        P = Sum[phL[[a, 1, w + 1]] z^w, {w, 0, ZMAX}];
        F = mulS[degree0[invSer[P], NDEG, ZMAX], phL[[a]]];
        H = mulS[Egr[sigmaHere[[a]]], F];
        <|"nForb" -> negCount[H], "h" -> Table[zc[H, k], {k, 0, KMAX}]|>], {a, 5}]]];
check["CONTROL detected -- omitting Delta^{-1} altogether: test (b) fails and/or the h^(k) change, for " <>
   "every alpha (negative-z counts " <> istr[#["nForb"] & /@ hzNoD] <> ")",
  AllTrue[Range[5], hzNoD[[#]]["nForb"] > 0 || Expand[hzNoD[[#]]["h"] - hk[[#]]] =!= ConstantArray[0, KMAX + 1] &]];

(* ==========================================================================
   7. THE TEST: h_alpha^(k) = [z^k] A^cand_sigma(alpha)           (s1-cmp.wls Sec. 1)
   ========================================================================== *)
section["7. TEST: h_alpha^(k)(y) = [z^k] A^cand_sigma(alpha)(y), k = 0.." <> ToString[KMAX]];

hcut = Table[cutY[hk[[a, k + 1]], NDEG], {a, 5}, {k, 0, KMAX}];
dif = Table[Table[Expand[hpY[Acan[sigmaHere[[a]]][[k + 1]] - hcut[[a, k + 1]], d]], {d, 0, NDEG}],
   {a, 5}, {k, 0, KMAX}];
Do[Print["    z^", k, ": first nonzero difference at degree ",
   istr[Table[Module[{p = Position[dif[[a, k + 1]], x_ /; x =!= 0, {1}]}, If[p === {}, None, p[[1, 1]] - 1]], {a, 5}]],
   ";  monomials of h^(", k, ") per alpha ", istr[Table[nMon[hcut[[a, k + 1]]], {a, 5}]]], {k, 0, KMAX}];
Do[check["THEOREM A at z^" <> ToString[k] <> ": h_alpha^(" <> ToString[k] <> ")(y) = [z^" <> ToString[k] <>
    "] A^cand_sigma(alpha)(y) exactly through total y-degree " <> ToString[NDEG] <> ", all five alpha (" <>
    ToString[Total[Table[nMon[hcut[[a, k + 1]]], {a, 5}]]] <> " nonzero monomials matched)",
   AllTrue[Range[5], Union[dif[[#, k + 1]]] === {0} &]], {k, 0, KMAX}];
Do[check["  non-vacuity at z^" <> ToString[k] <> ": h_alpha^(" <> ToString[k] <> ") is nonzero in every " <>
    "degree 1.." <> ToString[NDEG] <> ", all five alpha (monomials per degree " <>
    istr[Table[Table[nMon[hpY[hcut[[a, k + 1]], d]], {d, 1, NDEG}], {a, 5}]] <> ")",
   AllTrue[Range[5], Function[a, AllTrue[Range[1, NDEG], nMon[hpY[hcut[[a, k + 1]], #]] > 0 &]]]], {k, 0, KMAX}];
check["the " <> ToString[KMAX + 1] <> " z-orders are genuinely different data: the h_alpha^(k) are " <>
   "pairwise distinct for every alpha",
  AllTrue[Range[5], DuplicateFreeQ[Expand /@ hcut[[#]]] &]];

(* ==========================================================================
   8. CONTROLS                                        (s1-cand.wls Sec. 5, s1-cmp.wls Sec. 2)
   ========================================================================== *)
section["8. Controls"];

misC[mine_, target_] := nMon[Expand[cutY[mine, NDEG] - cutY[target, NDEG]]];
Do[Module[{mis = Table[Table[misC[Acan[b][[k + 1]], hcut[[a, k + 1]]], {a, 5}], {b, labels}]},
   Print["    z^", k, " control matrix (rows beta = ", istr[labels], ", columns alpha = 1..5), " <>
     "mismatched monomials of h_alpha^(k) - [z^k] A^cand_beta:"];
   Do[Print["      ", labels[[i]], ": ", istr[mis[[i]]]], {i, 5}];
   check["CONTROL (wrong sigma) at z^" <> ToString[k] <> ": of the 25 pairs (alpha, beta) exactly the five " <>
      "with beta = sigma(alpha) match; all 20 others are detected",
    Table[Flatten[Position[mis[[All, a]], 0]], {a, 5}] ===
      Table[Flatten[Position[labels, sigmaHere[[a]]]], {a, 5}] && Count[Flatten[mis], 0] == 5];
   If[k == 0, check["CONTROL (wrong sigma, all bijections): exactly one of the 120 bijections alpha -> beta " <>
      "matches h^(0) for all five alpha, namely sigma",
     Count[Permutations[Range[5]], p_ /; AllTrue[Range[5], mis[[p[[#]], #]] == 0 &]] == 1]]],
 {k, 0, KMAX}];
PrefP = AssociationMap[Function[b,
    sBin[sAdd2[sSc[jets[b]["F2"], 1/sGet[jets[b]["F2"], 0], 0], sCon[-1, 0]], +1/2]], labels];
misE = Table[misC[toY[sPoly[PrefP[sigmaHere[[a]]], Min[NDEG, sTp[PrefP[sigmaHere[[a]]]]]]], hcut[[a, 1]]], {a, 5}];
check["CONTROL (amplitude exponent): replacing [F''/F''(0)]^(-1/2) by [F''/F''(0)]^(+1/2) is detected at " <>
   "z^0 for all five alpha (mismatched monomials " <> istr[misE] <> ")", AllTrue[misE, # > 0 &]];
dropP[b_, k_] := Expand[Acan[b][[k + 1]] - Acan[b][[1]] (toY[sPoly[Pser[b][[k]], NDEG]] - P0tab[b][[k]])/2^k];
Do[check["CONTROL (P_" <> ToString[k] <> " dropped) at z^" <> ToString[k] <> ": omitting P_" <> ToString[k] <>
    " changes [z^" <> ToString[k] <> "] A^cand by (prefactor)(P_k - P_k(0))/2^k and is detected for all " <>
    "five alpha (mismatched monomials " <>
    istr[Table[misC[dropP[sigmaHere[[a]], k], hcut[[a, k + 1]]], {a, 5}]] <> ")",
   AllTrue[Range[5], misC[dropP[sigmaHere[[#]], k], hcut[[#, k + 1]]] > 0 &]], {k, 1, KMAX}];
unnorm[b_, k_] := Expand[Acan[b][[1]] toY[sPoly[Pser[b][[k]], NDEG]]/2^k];
Do[check["CONTROL (normalisation at y = 0) at z^" <> ToString[k] <> ": using the unnormalised " <>
    "(prefactor)(1 + sum_j (z/2)^j P_j) is detected for all five alpha (mismatched monomials " <>
    istr[Table[misC[unnorm[sigmaHere[[a]], k], hcut[[a, k + 1]]], {a, 5}]] <> ")",
   AllTrue[Range[5], misC[unnorm[sigmaHere[[#]], k], hcut[[#, k + 1]]] > 0 &]], {k, 1, KMAX}];
Wpp = AssociationMap[Function[b, Module[{XI = rootSer[b], Gm, Gp},
    Gm = sAdd2[XI, sCon[-2, 0]]; Gp = sAdd2[XI, sCon[2, 0]];
    sAdd[sCon[2, 0], sSc[sPow[sInv[Gm], 3], 2 tt^2, 2], sSc[sPow[sInv[Gp], 3], -2 ss^2, 2]]]], labels];
Print["    W''(xi_beta): {offset, leading entry} per beta: ",
  istr[AssociationMap[{sOf[Wpp[#]], sGet[Wpp[#], sOf[Wpp[#]]]} &, labels]]];
misW = Table[Module[{b = sigmaHere[[a]], A, lead},
    lead = sGet[Wpp[b], sOf[Wpp[b]]];
    A = sBin[sAdd2[sSc[Wpp[b], 1/lead, -sOf[Wpp[b]]], sCon[-1, 0]], -1/2];
    misC[toY[sPoly[A, Min[NDEG, sTp[A]]]], hcut[[a, 1]]]], {a, 5}];
check["CONTROL (F'' -> W''): using W''(xi_beta) in place of F''(v_beta) = (xi^2-4) W''(xi)/W(xi) -- " <>
   "normalised by its leading term, since at the clustered beta W'' has a pole and no value at y = 0 -- " <>
   "is detected at z^0 for all five alpha (mismatched monomials " <> istr[misW] <> ")", AllTrue[misW, # > 0 &]];
misSw = Table[misC[Acan[sigmaHere[[a]] /. {"+2,+" -> "+2,-", "+2,-" -> "+2,+"}][[1]], hcut[[a, 1]]], {a, 5}];
check["CONTROL (sigma composed with the transposition +2,+ <-> +2,-): detected for the two affected alpha " <>
   "(mismatched monomials " <> istr[misSw] <> ")", misSw[[3]] > 0 && misSw[[4]] > 0];
symPart = Table[Module[{b = labels[[i]], A1},
    A1 = toY[sPoly[Pref[b], Min[NDEG, sTp[Pref[b]]]]];
    {b, Select[labels, misC[A1, (toY[sPoly[Pref[#], Min[NDEG, sTp[Pref[#]]]]] /. {ya -> -ya, yab -> -yab})] == 0 &]}],
   {i, 5}];
Print["    xi -> -xi symmetry: {beta, partners with matching prefactor after (y_a, y_ab) -> (-y_a, -y_ab)}: ",
  istr[symPart]];
check["POSITIVE CONTROL: W(-xi; y_a, y_ab) = W(xi; -y_a, -y_ab) exchanges s and t, hence the clustered " <>
   "critical points near xi = +2 and xi = -2; the prefactors match under this involution exactly " <>
   "(0 <-> 0, +2,+ <-> -2,-, +2,- <-> -2,+)",
  Sort[symPart] === Sort[{{"0", {"0"}}, {"+2,+", {"-2,-"}}, {"+2,-", {"-2,+"}}, {"-2,+", {"+2,-"}},
     {"-2,-", {"+2,+"}}}]];
check["the P_k(0) are the same rational numbers for all five beta: the y = 0 normalisation is universal " <>
   "(at y = 0 the five jets differ only by a rescaling of the local variable, and P_k is scaling invariant)",
  SameQ @@ Values[P0tab]];
Module[{ser, cs},
  ser = Normal[Series[Sqrt[x] Gamma[x]/Gamma[x + 1/2], {x, Infinity, KMAX}]];
  cs = Table[Coefficient[Expand[ser /. x -> 1/uu], uu, k], {k, 1, KMAX}];
  check["non-vacuity: the asymptotic expansion of Sqrt[x] Gamma[x]/Gamma[x+1/2] is 1 + O(1/x) with " <>
     "nonzero coefficients at every order 1.." <> ToString[KMAX],
   (ser /. x -> Infinity) === 1 && AllTrue[cs, # =!= 0 &]];
  Print["    [x^-k] of Sqrt[x] Gamma[x]/Gamma[x+1/2], k = 1..", KMAX, ": ", istr[cs]];
  Print["    (-2)^k times these: ", istr[Table[(-2)^k cs[[k]], {k, 1, KMAX}]], ";  P_k(0) = ",
    istr[First[Values[P0tab]]]];
  (* at y = 0, W = xi^2 - 2 = 2 cosh 2v and Integral (2 cosh 2v)^h dv = 2^h Sqrt[Pi] Gamma(-h/2)/Gamma(1/2-h/2),
     while the leading Laplace factor at the critical point (v = 0, W = 2, F'' = 4) is 2^h Sqrt[2Pi/(-4h)];
     with x = -h/2 = -1/z the ratio is 2 Sqrt[x] Gamma(x)/Gamma(x+1/2), the 2 dropping out of the
     normalised amplitude. *)
  check["IDENTIFICATION: P_k(0) = (-2)^k [x^(-k)] (Sqrt[x] Gamma[x]/Gamma[x+1/2]) for k = 1.." <>
     ToString[KMAX] <> ", i.e. 1 + sum_k (z/2)^k P_k(0) is the asymptotic series of " <>
     "Sqrt[x] Gamma(x)/Gamma(x+1/2) at x = -h/2 = -1/z.  This is forced by the y = 0 period of " <>
     "W = 2 cosh 2v, and is an independent closed-form check of the whole Laplace series at y = 0",
   Table[(-2)^k cs[[k]], {k, 1, KMAX}] === First[Values[P0tab]]]];

(* ========================================================================== *)
section["9. Summary"];
Print["  THE CLOSED FORM (verified above, in the stated range):"];
Print["    A_beta(y; z) = [F''(v_beta(y))/F''(v_beta(0))]^(-1/2) (1 + sum_k (z/2)^k P_k(y))/(1 + sum_k (z/2)^k P_k(0))"];
Print["    F''(v_beta) = (xi_beta^2-4) W''(xi_beta)/W_beta = Q'(xi_beta)/((xi_beta^2-4) W_beta),  Q = (xi^2-4)^2 W'"];
Print["    F''(v_beta(0)) = 16 (clustered), 4 (beta = 0);  P_k(0) = ", istr[First[Values[P0tab]]]];
Print["    h_alpha = A_sigma(alpha),  sigma = ", istr[sigmaHere]];
Do[Print["    beta = ", b, ": [z^", k, "] A = ", istr[cutY[Acan[b][[k + 1]], Min[1, NDEG]]], " + O(y^2)"],
 {k, 0, Min[1, KMAX]}, {b, labels}];
Print["  timings: ", istr[{#[[1]], fmt[#[[2]]]} & /@ timings]];
Print["  checks: ", $nPass, " passed, ", $nFail, " failed   [", tm[], " s]"];
If[$nFail > 0, Print["  failed checks:"]; Do[Print["    ", ff], {ff, failed}]];
Print[StringRepeat["=", 70]];
If[$nFail == 0, Print["ALL CHECKS PASSED"], Print[$nFail, " CHECK(S) FAILED"]];
Print[StringRepeat["=", 70]];
Exit[If[$nFail == 0, 0, 1]];
