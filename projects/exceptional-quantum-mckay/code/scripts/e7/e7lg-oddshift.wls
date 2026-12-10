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
(* e7lg-oddshift.wls : is the ODD-in-eps part of the C12 pinch phase a pure TRANSLATION of an even phase?

   Phi(V; eps) = Phi_0 + Sum_{a>=1} eps^a Phi_a,  Phi_0 = k V^2 + j/V^2 (k = 144, j = (a+b+2c)^2/16), Phi_1 = c1 Phi_0'
   with c1 = -(1/16)(3a-b) i.  Phi_crit(eps) on the right half-line is known to be even in eps through eps^5 (numeric,
   e7lg-remainder.wls stage 1), with no all-orders proof.  HYPOTHESIS (Test 1): the whole odd part is a shift,
        Phi(V; eps) = Psi(V + c(eps); eps),  Psi even in eps,  c(eps) = c1 eps + c3 eps^3 + c5 eps^5 + ...  (constants),
   which would make Phi_crit = Psi_crit even at every order.  Psi(U; eps) := Phi(U - c(eps); eps) is expanded in eps
   and the odd orders are required to vanish: at order 2m-1 the residual R_{2m-1} (everything not involving c_{2m-1})
   must equal c_{2m-1} Phi_0', i.e. R/Phi_0' must be a CONSTANT.  If R/Phi_0' is a non-constant Laurent polynomial the
   odd part is only a V-DEPENDENT reparametrisation V -> V + c(V; eps); if R is not divisible by Phi_0' at all, not
   even that.  Test 2 is the same identity in the form Phi_odd = tanh(c d/dV) Phi_even (constant c), solved for the
   c's independently and compared.  The critical value of the ORIGINAL Phi is also computed EXACTLY in Q(w) (series
   Newton) and its odd coefficients reported, through eps^AMAX.

   Symmetry used in the reading of the result: the twist mu -> -1/mu, (V,d) -> (-V,-d), composed with the grading
   (V,d) -> (t^(1/2) V, t d) at t = -1 gives (V, eps) -> (iV, i eps), Phi -> -Phi at fixed d, i.e. every V-degree of
   Phi_a is = -(a+2) mod 4.  Checked here.  A pure shift then forces c_a = 0 unless a = 1 mod 4.

   Inputs: e7lg/e7lg-pinch-w<WMAX>.mx (built from curveE7-raw.m, e7/e7-group-data.m, e7/e7-orbits.m exactly as in
   e7lg-expand.wls if absent; the build is time-limited).
   Usage: e7lg-oddshift.wls [WMAX] [AMAX] [MODE]   MODE = num (d = (3,1,1/4) and (5,2,1/2) substituted, exact
   arithmetic in Q(w)) | sym (symbolic a, b, c).  Defaults 7 6 num.  PASS/FAIL; exit 1 on failure. *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
args = Rest[$ScriptCommandLine];
WMAX = If[Length[args] >= 1, ToExpression[args[[1]]], 7];
AMAX = If[Length[args] >= 2, ToExpression[args[[2]]], 6];
MODE = If[Length[args] >= 3, args[[3]], "num"];
BUILDLIMIT = 560; SOLVELIMIT = 900;
NVmax = 2 WMAX; KOmax = WMAX;
Print["=== e7lg-oddshift.wls   WMAX = ", WMAX, ", a <= ", AMAX, ", mode ", MODE];

cyc = w^16 - w^8 + 1;
red[e_] := If[FreeQ[e, w], Expand[e], Expand[PolynomialRemainder[Expand[e], cyc, w]]];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
sqrt2 = red[w^6 + w^42]; sqrt3 = red[w^4 + w^44]; ii = w^12;
numify[e_] := e /. w -> Exp[I Pi/24];
gauss[xx_] := Module[{y = Quiet[Check[red[xx], xx]] /. w^12 -> I},
   If[FreeQ[y, w], Quiet[Check[TimeConstrained[Factor[y, GaussianIntegers -> True], 60, Together[y]], y]],
    Quiet[Check[TimeConstrained[
       FullSimplify[ComplexExpand[Simplify[xx /. w -> Exp[I Pi/24]]], Element[{a, b, c}, Reals]], 90, y], y]]]];
rr[e_] := Module[{t = Together[e]}, red[Expand[Numerator[t]]]/Denominator[t]];
rc[e_] := Module[{t, nu, de, vmin, cst, q, r},
   t = Together[e]; nu = red[Expand[Numerator[t]]]; de = Expand[Denominator[t]];
   vmin = If[FreeQ[de, V], 0, Exponent[de, V, Min]];
   cst = Expand[Cancel[de/V^vmin]];
   If[FreeQ[cst, V], Return[Expand[Cancel[nu/cst]]/V^vmin]];
   q = PolynomialQuotient[nu, cst, V]; r = red[Expand[PolynomialRemainder[nu, cst, V]]];
   If[r === 0, Expand[red[q]]/V^vmin, nu/de]];
laur[G_] := Module[{t = Together[G], num, den, e, cst, cl},
  num = red[Expand[Numerator[t]]]; den = Expand[Denominator[t]];
  e = If[FreeQ[den, V], 0, Exponent[den, V, Min]];
  cst = Expand[Cancel[den/V^e]];
  If[! FreeQ[cst, V], Return[{{}, False}]];
  cl = CoefficientList[num, V];
  {DeleteCases[Table[{i - 1 - e, Expand[cl[[i]]/cst]}, {i, Length[cl]}], {_, 0}], True}];
degsOf[G_] := laur[G][[1]][[All, 1]];

(* ================================================================================================
   The pinch expansion of the curve to weight WMAX: read the cache, or build it exactly as e7lg-expand.wls does.
   ================================================================================================ *)
KOn[n_] := Max[0, Floor[WMAX - n/2]];
cacheFile = dir <> "e7lg/e7lg-pinch-w" <> ToString[WMAX] <> ".mx";
If[FileExistsQ[cacheFile],
  Print["[", tm[], " s] reading cache ", FileNameTake[cacheFile]]; Get[cacheFile],
  Print["[", tm[], " s] no cache for weight ", WMAX, ": building it (limit ", BUILDLIMIT, " s) ..."];
  buildResult = TimeConstrained[
   Module[{dvec, data, Cart, marks, Minv, orbF, orbs, roots, Praw, P1, Acoef, Sjn, uv, ddv, Wxi, uu, del, pw, dp,
    mIdx, taylorPoly, Staylor, Svals, tmul, truncS, toWc, Wdir, cf},
   dvec = {0, 0, 0, 0, a, b, c};
   data = Get[dir <> "e7/e7-group-data.m"]; {Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
   orbF = Get[dir <> "e7/e7-orbits.m"]; orbs = "orbits" /. orbF; roots = "roots" /. orbF;
   uv = Table[u[i], {i, 7}]; ddv = Table[dd[i], {i, 7}]; Wxi = {-2, 3, -3, 0, 1, 0, 0};
   Praw = Get[dir <> "e7lg/curveE7-raw.m"];
   P1 = Expand[Praw /. u[0] -> 1];
   Acoef = Table[CoefficientList[Coefficient[P1, \[Lambda], jx], \[Mu]], {jx, 0, 3}];
   Sjn = Table[Expand[Sum[Acoef[[jx + 1, kx + 1]] I^kx If[n == 0, 1, kx^n], {kx, 0, Length[Acoef[[jx + 1]]] - 1}]/n!],
     {jx, 0, 3}, {n, 0, NVmax}];
   Print["[", tm[], " s] S_jn built for n <= ", NVmax];
   taylorPoly[f_, K_] := Module[{cr, ex, cv, g, idx},
     cr = CoefficientRules[f, uv];
     If[cr === {}, Return[0]];
     ex = cr[[All, 1]]; cv = cr[[All, 2]];
     idx = Join @@ Table[Flatten[Permutations /@ (PadRight[#, 7] & /@ IntegerPartitions[tot, 7]), 1], {tot, 0, K}];
     g = Table[With[{col = ex[[All, i]]},
        If[Wxi[[i]] == 0, 1 - Unitize[col - kx], Binomial[col, kx] Wxi[[i]]^Clip[col - kx, {0, Infinity}]]],
       {i, 7}, {kx, 0, K}];
     Total[Table[(cv . (Times @@ Table[g[[i, kv[[i]] + 1]], {i, 7}])) (Times @@ (ddv^kv)), {kv, idx}]]];
   Staylor = Table[taylorPoly[Sjn[[jx + 1, n + 1]], KOn[n]], {jx, 0, 3}, {n, 0, NVmax}];
   Print["[", tm[], " s] Taylor data built; order in dd per n: ", Table[KOn[n], {n, 0, NVmax}]];
   truncS[e_] := Sum[Coefficient[e, s, jx] s^jx, {jx, 0, KOmax}];
   tmul[x1_, y1_] := red[truncS[Expand[x1 y1]]];
   toWc[x1_] := x1 /. Complex[pp_, qq_] :> pp + qq w^12;
   Wdir[dv_] := Module[{lin, psum, pp, P133, y576, e1, e2, e3, e4, E2, p1sq},
     lin[wt_] := (Cart . wt) . (Minv . dv);
     psum[ws_, kx_] := red[Sum[w^Mod[-kx (wt . marks), 48] (1 + Sum[(kx s lin[wt])^jx/jx!, {jx, 1, KOmax}]), {wt, ws}]];
     pp = Table[psum[orbs[[6]], kx], {kx, 4}]; P133 = {psum[roots, 1] + 7, psum[roots, 2] + 7}; y576 = psum[orbs[[7]], 1];
     p1sq = tmul[pp[[1]], pp[[1]]];
     e1 = pp[[1]]; e2 = (p1sq - pp[[2]])/2;
     e3 = (tmul[p1sq, pp[[1]]] - 3 tmul[pp[[1]], pp[[2]]] + 2 pp[[3]])/6;
     e4 = (tmul[p1sq, p1sq] - 6 tmul[p1sq, pp[[2]]] + 3 tmul[pp[[2]], pp[[2]]] + 8 tmul[pp[[1]], pp[[3]]] - 6 pp[[4]])/24;
     E2 = (tmul[P133[[1]], P133[[1]]] - P133[[2]])/2;
     red[Expand[#]] & /@ {P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}];
   uu = Wdir[dvec];
   check["the characters at s = 0 are those of the orbifold point", Expand[(uu /. s -> 0) - Wxi] === ConstantArray[0, 7]];
   del = uu - Wxi;
   pw = Table[NestList[tmul[#, del[[i]]] &, 1, KOmax], {i, 7}];
   mIdx = Join @@ Table[Flatten[Permutations /@ (PadRight[#, 7] & /@ IntegerPartitions[tot, 7]), 1], {tot, 0, KOmax}];
   Print["[", tm[], " s] multi-indices of degree <= ", KOmax, ": ", Length[mIdx]];
   dp = Association[Table[kv -> Fold[tmul, 1, DeleteCases[Table[pw[[i, kv[[i]] + 1]], {i, 7}], 1]], {kv, mIdx}]];
   Print["[", tm[], " s] dd-monomials along d built"];
   Svals = Table[red[Total[Map[toWc[#[[2]]] dp[#[[1]]] &, CoefficientRules[Staylor[[jx + 1, n + 1]], ddv]]]],
     {jx, 0, 3}, {n, 0, NVmax}];
   Print["[", tm[], " s] S_jn along d built"];
   cf = Association[];
   Do[Module[{e = red[Sum[(-Lam)^jx Coefficient[Svals[[jx + 1, n + 1]], s, q], {jx, 0, 3}]]},
      If[e =!= 0, cf[{n, q}] = e]], {n, 0, NVmax}, {q, 0, KOn[n]}];
   pinchCoef = cf; pinchSupp = Sort[Keys[cf]];
   DumpSave[cacheFile, {pinchCoef, pinchSupp}];
   Print["[", tm[], " s] wrote ", FileNameTake[cacheFile]]; "built"], BUILDLIMIT, $Failed];
  If[buildResult === $Failed,
   Print["[", tm[], " s] BUILD ABORTED: weight ", WMAX, " did not finish within ", BUILDLIMIT, " s"]; Exit[2]]];
Print["support: ", Length[pinchSupp], " entries, n <= ", Max[pinchSupp[[All, 1]]], ", q <= ", Max[pinchSupp[[All, 2]]]];
check["the expansion reaches v^" <> ToString[NVmax - 1] <> " at least, as weight " <> ToString[WMAX] <> " needs",
  Max[pinchSupp[[All, 1]]] >= NVmax - 1];
Module[{old, osupp, ocoef, common, agree, bad},
 old = Get[dir <> "e7lg/e7lg-inner-trans.m"];
 osupp = "support" /. Normal[old]; ocoef = "coef" /. Normal[old];
 common = Select[osupp, #[[1]] <= NVmax && #[[2]] <= KOn[#[[1]]] &];
 agree = And @@ Table[zeroQ[Lookup[pinchCoef, Key[nq], 0] - ocoef[nq]], {nq, common}];
 check["CONTROL: the weight-" <> ToString[WMAX] <> " expansion agrees with e7lg-inner-trans.m on all " <>
   ToString[Length[common]] <> " common (n,q)", agree];
 bad = common[[1]];
 check["CONTROL is not vacuous: a corrupted coefficient IS detected",
  ! zeroQ[Lookup[pinchCoef, Key[bad], 0] + 1 - ocoef[bad]]]];

(* ================================================================================================
   Sheet machinery (e7lg-remainder.wls, verbatim).
   ================================================================================================ *)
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
  Do[known = epsC[fj, degL, Append[Xl, 0], ai][[ai + 1]]; AppendTo[Xl, rc[-known/den]];
   Print["      [", tm[], " s] Lbar_", ai, " obtained"], {ai, 1, am}];
  {Xl, den, fj, degL}];
phiOf[Lbar_, L0_, am_] := Module[{Lfull, tot},
  Lfull = Sum[eps^aa Lbar[[aa + 1]], {aa, 0, am}];
  tot = Sum[(-1)^(m1 - 1) eps^(2 m1 - 2) Lfull^m1/(m1 L0^(m1 - 1)), {m1, 1, Floor[am/2] + 1}];
  Table[rr[Coefficient[Expand[tot], eps, aa]], {aa, 0, am}]];

(* ================================================================================================
   The shift calculus.
   ================================================================================================ *)
dV[e_, m_] := rr[D[e, {V, m}]];
(* Psi_n, n = 0..am, for Psi(U; eps) = Phi(U - c(eps); eps) = Sum_m (-c)^m/m! Phi^(m)(U), c = Sum_k cs[[k]] eps^(2k-1).
   The cs may contain the unknowns cc[3], cc[5], ... and may depend on V (substitution semantics: the derivatives are
   taken before the multiplication by c(V)^m). *)
psiCoeffs[Phis_, cs_, am_] := Module[{cshift, pwc},
  cshift = Sum[cs[[k]] eps^(2 k - 1), {k, Length[cs]}];
  pwc = Table[rr[Coefficient[Normal[Series[(-cshift)^m, {eps, 0, am}]], eps, n]], {m, 0, am}, {n, 0, am}];
  Table[rr[Sum[pwc[[m + 1, n - aa + 1]] dV[Phis[[aa + 1]], m]/m!, {aa, 0, n}, {m, 0, n - aa}]], {n, 0, am}]];
(* tanh(c d/dV) applied to f, c constant, through eps^am; tanh x = x - x^3/3 + 2x^5/15 - 17x^7/315 + 62x^9/2835 *)
tanhCoef = {1, -1/3, 2/15, -17/315, 62/2835};
tanhOp[f_, cshift_, am_] := Module[{tot},
  tot = Sum[tanhCoef[[k]] Normal[Series[cshift^(2 k - 1), {eps, 0, am}]] dV[f, 2 k - 1], {k, 1, Ceiling[am/2]}];
  Table[rr[Coefficient[Expand[tot], eps, n]], {n, 0, am}]];
(* is a Laurent polynomial divisible by kp V^4 - jj (i.e. does it vanish at ALL four saddles)? *)
saddleVanishQ[G_, kp_, jj_] := Module[{t = Together[G], nu},
  nu = red[Expand[Numerator[t]]]; zeroQ[PolynomialRemainder[nu, kp V^4 - jj, V]]];
(* fast printers: Q(i) exactly; otherwise radicals if RootReduce finds them quickly, else 12 digits *)
nice[e_] := Module[{y = red[e], z},
  If[FreeQ[y, w], Return[y]];
  z = y /. w^12 -> I;
  If[FreeQ[z, w], Return[Expand[z]]];
  Quiet[Check[TimeConstrained[ToRadicals[RootReduce[numify[y]]], 10, N[numify[y], 12]], N[numify[y], 12]]]];
niceV[e_] := Module[{t = Together[e], nu, de},
  nu = red[Expand[Numerator[t]]] /. w^12 -> I; de = Expand[Denominator[t]] /. w^12 -> I;
  If[FreeQ[nu, w], Factor[nu, GaussianIntegers -> True], nu]/If[FreeQ[de, w], Factor[de, GaussianIntegers -> True], de]];
showLaur[G_] := Map[{#[[1]], InputForm[nice[#[[2]]]]} &, laur[G][[1]]];

(* ================================================================================================
   Exact power series in eps with coefficients in Q(w) (lists of length am+1), for the critical value.
   ================================================================================================ *)
winv[x_] := Module[{p = red[x], g, rs}, If[FreeQ[p, w], 1/p, {g, rs} = PolynomialExtendedGCD[p, cyc, w]; red[rs[[1]]/g]]];
sMul[x_, y_, am_] := Table[red[Sum[x[[i + 1]] y[[n - i + 1]], {i, 0, n}]], {n, 0, am}];
sShift[x_, aa_, am_] := Join[ConstantArray[0, aa], Take[x, am + 1 - aa]];
sInv[x_, am_] := Module[{y = ConstantArray[0, am + 1], x0inv = winv[x[[1]]]},
  y[[1]] = x0inv;
  Do[y[[n + 1]] = red[-x0inv Sum[x[[i + 1]] y[[n - i + 1]], {i, 1, n}]], {n, 1, am}]; y];
sLaur[G_, Vs_, am_] := Module[{lp = laur[G][[1]], vinv, pw, res},
  If[lp === {}, Return[ConstantArray[0, am + 1]]];
  vinv = sInv[Vs, am];
  pw[0] = PadRight[{1}, am + 1, 0];
  pw[n_] := pw[n] = If[n > 0, sMul[pw[n - 1], Vs, am], sMul[pw[n + 1], vinv, am]];
  res = ConstantArray[0, am + 1];
  Do[res = res + lp[[i, 2]] pw[lp[[i, 1]]], {i, Length[lp]}];
  red /@ res];
(* exact linear algebra over Q(w): Gaussian elimination with winv.  Solve would treat w as transcendental and could
   declare a system inconsistent when the obstruction is 0 mod cyc.  Returns {consistent, solution, #free}. *)
linSolveQw[eqs_, vars_] := Module[{M, rhs, nr, nc, piv = {}, r = 1, k, f, sol, cons},
  M = Table[red[Coefficient[eq, v]], {eq, eqs}, {v, vars}];
  rhs = Table[red[-(eq /. Thread[vars -> 0])], {eq, eqs}];
  nr = Length[eqs]; nc = Length[vars];
  Do[k = SelectFirst[Range[r, nr], M[[#, c]] =!= 0 &, None];
   If[k === None, Continue[]];
   {M[[r]], M[[k]]} = {M[[k]], M[[r]]}; {rhs[[r]], rhs[[k]]} = {rhs[[k]], rhs[[r]]};
   f = winv[M[[r, c]]]; M[[r]] = red /@ (f M[[r]]); rhs[[r]] = red[f rhs[[r]]];
   Do[If[i != r && M[[i, c]] =!= 0, f = M[[i, c]]; M[[i]] = red /@ (M[[i]] - f M[[r]]);
     rhs[[i]] = red[rhs[[i]] - f rhs[[r]]]], {i, nr}];
   AppendTo[piv, {r, c}]; r++;
   If[r > nr, Break[]], {c, nc}];
  cons = And @@ Table[rhs[[i]] === 0, {i, r, nr}];
  sol = Table[vars[[c]] -> 0, {c, nc}];
  Do[sol[[pc[[2]]]] = vars[[pc[[2]]]] -> rhs[[pc[[1]]]], {pc, piv}];
  {cons, sol, nc - Length[piv]}];
critExact[Phis_, V0_, am_] := Module[{Vs, dPh, ddPh, dPhis, ddPhis, crit},
  dPhis = Table[dV[Phis[[aa + 1]], 1], {aa, 0, am}];
  ddPhis = Table[dV[Phis[[aa + 1]], 2], {aa, 0, am}];
  Vs = PadRight[{V0}, am + 1, 0];
  Do[dPh = Sum[sShift[sLaur[dPhis[[aa + 1]], Vs, am], aa, am], {aa, 0, am}];
   ddPh = Sum[sShift[sLaur[ddPhis[[aa + 1]], Vs, am], aa, am], {aa, 0, am}];
   Vs = red /@ (Vs - sMul[dPh, sInv[ddPh, am], am]), {4}];
  dPh = red /@ Sum[sShift[sLaur[dPhis[[aa + 1]], Vs, am], aa, am], {aa, 0, am}];
  crit = red /@ Sum[sShift[sLaur[Phis[[aa + 1]], Vs, am], aa, am], {aa, 0, am}];
  {crit, Vs, dPh}];

(* ================================================================================================
   MAIN: the C12 sheet.
   ================================================================================================ *)
kp = 144; jjS = (a + b + 2 c)^2/16; L0 = 2; wmin = 4;
am = Min[2 (WMAX - wmin), AMAX];
dirs = If[MODE === "sym", {{}}, {{a -> 3, b -> 1, c -> 1/4}, {a -> 5, b -> 2, c -> 1/2}}];
(* V_0 = (j/k)^(1/4) in Q(w) for the two numeric directions: V_0^2 = (a+b+2c)/48 = 3/32 resp. 1/6 *)
V0of = <|{a -> 3, b -> 1, c -> 1/4} -> sqrt2 sqrt3/8, {a -> 5, b -> 2, c -> 1/2} -> sqrt2 sqrt3/6|>;
check["sqrt2, sqrt3 in Q(w) square to 2 and 3, and w^12 = i squares to -1",
  zeroQ[sqrt2^2 - 2] && zeroQ[sqrt3^2 - 3] && zeroQ[ii^2 + 1]];
check["Q(w) inversion works: winv[x] x = 1 for x = 3 + 2 w^5 - w^13", zeroQ[winv[3 + 2 w^5 - w^13] (3 + 2 w^5 - w^13) - 1]];

Do[Module[{dsub = dirs[[kd]], jj, terms, Lbar, den, fj, degL, L0expr, Phis, Phi0p, ref, c1, cs, Psi, R3, q3, pure3,
   c3, R5, q5, pure5, c5, R7, q7, pure7, c7, tanhPred, oddC, PhiEven, PhiOdd, V0, crit, Vs, dPh, oddIdx, res},
  jj = jjS /. dsub; ref = kd == 1;
  Print[""]; Print["=================  C12,  d = ", If[dsub === {}, "(a, b, c) symbolic", InputForm[{a, b, c} /. dsub]],
   ",  a <= ", am, "   [", tm[], " s]  ================="];
  terms = mktermsAt[L0, dsub];
  L0expr = kp V^2 + jj/V^2;
  res = TimeConstrained[solveSheet[terms, wmin, am, L0expr], SOLVELIMIT, $Failed];
  If[res === $Failed, Print["   SOLVE ABORTED after ", SOLVELIMIT, " s"]; Exit[2]];
  {Lbar, den, fj, degL} = res;
  check["the sheet solve annihilates the pinch equation through eps^" <> ToString[am] <> " (verified, not assumed)",
   And @@ (zeroQ /@ epsC[fj, degL, Lbar, am])];
  Phis = phiOf[Lbar, L0, am];
  Print["   [", tm[], " s] Phi_0..Phi_", am, " built"];
  check["Phi_0 = k V^2 + j/V^2", zeroQ[Phis[[1]] - L0expr]];
  Do[Module[{lp = laur[Phis[[aa + 1]]], dg},
    check["Phi_" <> ToString[aa] <> " is a Laurent polynomial in V", lp[[2]]];
    dg = lp[[1]][[All, 1]];
    check["Phi_" <> ToString[aa] <> ": V-degrees " <> ToString[dg] <> " lie in [-(a+2), a+2] and have parity (-1)^a",
     dg =!= {} && Max[dg] <= aa + 2 && Min[dg] >= -(aa + 2) && And @@ (EvenQ[# - aa] & /@ dg)];
    check["Phi_" <> ToString[aa] <> ": every V-degree is = -(a+2) mod 4 (the twist symmetry composed with the "
      <> "grading: (V, eps) -> (iV, i eps), Phi -> -Phi)", And @@ (Mod[# + aa + 2, 4] == 0 & /@ dg)]],
   {aa, 0, am}];
  Phi0p = dV[Phis[[1]], 1];

  (* ---------------- TEST 1, order 1 ---------------- *)
  Print[""]; Print["--- TEST 1: Psi(U; eps) = Phi(U - c(eps); eps), odd orders must vanish ---"];
  c1 = rc[Phis[[2]]/Phi0p];
  check["a = 1: Phi_1/Phi_0' is a constant (an infinitesimal translation)", FreeQ[c1, V]];
  Print["   c1 = ", InputForm[nice[c1]]];
  check["CONTROL (i): c1 = -(1/16)(3a - b) i EXACTLY", zeroQ[c1 - (-(1/16) (3 a - b) ii /. dsub)]];
  Psi = psiCoeffs[Phis, {c1}, am];
  check["a = 1: Psi_1 = Phi_1 - c1 Phi_0' vanishes identically", zeroQ[Psi[[2]]]];

  (* ---------------- CONTROL (iii): the even part is not a shift ---------------- *)
  check["CONTROL (iii): Phi_2 is NOT a constant multiple of Phi_0'", ! FreeQ[rc[Phis[[3]]/Phi0p], V]];
  Print["   Psi_2 = Phi_2 - (c1^2/2) Phi_0'' : V-degrees ", degsOf[Psi[[3]]]];

  (* ---------------- TEST 1, order 3 ---------------- *)
  cs = {c1, cc[3], cc[5], cc[7]}; cs = Take[cs, Min[4, Ceiling[am/2]]];
  Psi = psiCoeffs[Phis, cs, am];
  R3 = rr[Psi[[4]] /. cc[3] -> 0];
  check["a = 3: cc[3] enters Psi_3 exactly as -cc[3] Phi_0'", zeroQ[Coefficient[Expand[Psi[[4]]], cc[3]] + Phi0p]];
  Print["   residual R3 := Psi_3 with c3 = 0  (= Phi_3 - c1 Phi_2' + (c1^2/2) Phi_1'' - (c1^3/6) Phi_0'''):"];
  Print["      Laurent coefficients {degree, coefficient}: ", showLaur[R3]];
  q3 = rc[R3/Phi0p];
  pure3 = FreeQ[q3, V];
  Print["      R3 / Phi_0' = ", InputForm[If[pure3, nice[q3], niceV[q3]]]];
  check["a = 3: R3 / Phi_0' is NOT a constant: the translation of lem:E7transl does not extend to order 3 (rmk:E7evenmech)",
   pure3 === False];
  If[pure3, c3 = q3; Print["   c3 = ", InputForm[nice[c3]], "   (numerically ", N[numify[c3], 12], ")"],
   Print["   a = 3: NOT a pure shift.  R3 vanishes at the saddles V^4 = j/k: ", saddleVanishQ[R3, kp, jj],
     ";  R3/Phi_0' is a Laurent polynomial (so a V-DEPENDENT shift c3(V) exists): ", laur[q3][[2]]];
   c3 = q3; Print["   continuing with the V-dependent c3(V) = ", InputForm[niceV[c3]]]];
  check["a = 3 (Z4 reading): if the shift is pure its c3 must vanish, since R3 has degrees = 3 mod 4 and Phi_0' "
    <> "has degrees = 1 mod 4", ! pure3 || zeroQ[c3]];

  (* ---------------- TEST 1, order 5 ---------------- *)
  If[am >= 5,
   Psi = psiCoeffs[Phis, ReplacePart[cs, 2 -> c3], am];
   R5 = rr[Psi[[6]] /. cc[5] -> 0];
   check["a = 5: cc[5] enters Psi_5 exactly as -cc[5] Phi_0'", zeroQ[Coefficient[Expand[Psi[[6]]], cc[5]] + Phi0p]];
   Print["   residual R5 := Psi_5 with c5 = 0:  Laurent coefficients ", showLaur[R5]];
   q5 = rc[R5/Phi0p]; pure5 = FreeQ[q5, V];
   Print["      R5 / Phi_0' = ", InputForm[If[pure5, nice[q5], niceV[q5]]]];
   check["a = 5: R5 / Phi_0' is NOT a constant either: no constant shift at order 5", pure5 === False];
   If[pure5, c5 = q5; Print["   c5 = ", InputForm[nice[c5]], "   (numerically ", N[numify[c5], 12], ")"],
    Print["   a = 5: NOT a pure shift.  R5 vanishes at the saddles: ", saddleVanishQ[R5, kp, jj],
      ";  R5/Phi_0' is a Laurent polynomial: ", laur[q5][[2]]];
    c5 = q5; Print["   V-dependent c5(V) = ", InputForm[niceV[c5]]]]];

  (* ---------------- TEST 1, order 7 ---------------- *)
  If[am >= 7,
   Psi = psiCoeffs[Phis, ReplacePart[cs, {2 -> c3, 3 -> c5}], am];
   R7 = rr[Psi[[8]] /. cc[7] -> 0];
   check["a = 7: cc[7] enters Psi_7 exactly as -cc[7] Phi_0'", zeroQ[Coefficient[Expand[Psi[[8]]], cc[7]] + Phi0p]];
   Print["   residual R7 := Psi_7 with c7 = 0:  Laurent coefficients ", showLaur[R7]];
   q7 = rc[R7/Phi0p]; pure7 = FreeQ[q7, V];
   Print["      R7 / Phi_0' = ", InputForm[If[pure7, nice[q7], niceV[q7]]]];
   check["a = 7: R7 / Phi_0' is NOT a constant either: no constant shift at order 7", pure7 === False];
   If[pure7, c7 = q7; Print["   c7 = ", InputForm[nice[c7]], "   (numerically ", N[numify[c7], 12], ")"],
    Print["   a = 7: NOT a pure shift.  R7 vanishes at the saddles: ", saddleVanishQ[R7, kp, jj],
      ";  R7/Phi_0' is a Laurent polynomial: ", laur[q7][[2]]];
    c7 = q7; Print["   V-dependent c7(V) = ", InputForm[niceV[c7]]]]];
  Module[{csFinal = ReplacePart[cs, Join[{2 -> c3}, If[am >= 5, {3 -> c5}, {}], If[am >= 7, {4 -> c7}, {}]]], PsiF},
   PsiF = psiCoeffs[Phis, csFinal, am];
   check["with the c's found (V-dependent where necessary) Psi = Phi(U - c) is EVEN in eps through eps^" <>
     ToString[am] <> " (all odd Psi_n vanish identically)",
    And @@ Table[zeroQ[PsiF[[n + 1]]], {n, 1, am, 2}]];
   Print["   Psi_even V-degrees: ", Table[degsOf[PsiF[[n + 1]]], {n, 0, am, 2}]]];

  (* ---------------- TEST 2: Phi_odd = tanh(c d/dV) Phi_even with CONSTANT c ---------------- *)
  Print[""]; Print["--- TEST 2: Phi_odd = tanh(c d/dV) Phi_even, c constant, solved independently ---"];
  PhiEven = Sum[eps^aa Phis[[aa + 1]], {aa, 0, am, 2}];
  PhiOdd = Table[If[OddQ[n], Phis[[n + 1]], 0], {n, 0, am}];
  Module[{cT = {}, ok = True, cshift, pred, resid, q, n},
   Do[n = 2 k - 1;
    cshift = Sum[cT[[i]] eps^(2 i - 1), {i, Length[cT]}];   (* the lower c's; c_n itself set to 0 *)
    pred = tanhOp[PhiEven, cshift, am];
    resid = rr[PhiOdd[[n + 1]] - pred[[n + 1]]];
    q = rc[resid/Phi0p];
    Print["   order ", n, ": [Phi_odd - tanh(c d/dV)Phi_even]_n / Phi_0' with c_", n, " = 0  ->  ",
     If[FreeQ[q, V], "constant " <> ToString[InputForm[nice[q]]], "NOT constant: " <> ToString[InputForm[niceV[q]]]]];
    If[FreeQ[q, V], AppendTo[cT, q], ok = False; AppendTo[cT, q]], {k, 1, Ceiling[am/2]}];
   check["TEST 2: the tanh form is NOT solvable with constant c's through odd order " <> ToString[am] <>
     " (the same refutation, solved independently)", ok === False];
   check["TEST 2 vs TEST 1: c1 agrees", zeroQ[cT[[1]] - c1]];
   If[Length[cT] >= 2, check["TEST 2 vs TEST 1: the a = 3 quotient agrees (R3 is the same object in both forms once "
      <> "Phi_1 = c1 Phi_0')", zeroQ[cT[[2]] - c3]]];
   If[Length[cT] >= 3 && am >= 5,
    If[pure3, check["TEST 2 vs TEST 1: c5 agrees", zeroQ[cT[[3]] - c5]],
     Print["   (c5 comparison between the two forms skipped: a = 3 is already not a pure shift, and for a "
       <> "V-dependent c the tanh operator form is not the substitution form)"]]];
   If[ok, cshift = Sum[cT[[i]] eps^(2 i - 1), {i, Length[cT]}];
    pred = tanhOp[PhiEven, cshift, am];
    check["TEST 2: with those c's, Phi_odd = tanh(c d/dV) Phi_even holds identically through eps^" <> ToString[am]
      <> " (the quadratic and cubic Taylor terms of the shift included)",
     And @@ Table[zeroQ[PhiOdd[[n + 1]] - pred[[n + 1]]], {n, 1, am, 2}]]]];

  (* ---------------- CONTROL (ii): Phi_3 + V^3 ---------------- *)
  If[ref, Module[{PhisB = Phis, PsiB, R3B, q3B},
    PhisB[[4]] = rr[PhisB[[4]] + V^3];
    PsiB = psiCoeffs[PhisB, cs, am];
    R3B = rr[PsiB[[4]] /. cc[3] -> 0];
    q3B = rc[R3B/Phi0p];
    Print["   CONTROL (ii): with V^3 added to Phi_3, R3/Phi_0' = ", InputForm[niceV[q3B]]];
    check["CONTROL (ii): with V^3 added to Phi_3 the a = 3 ratio is NOT constant (the test detects a non-shift)",
     ! FreeQ[q3B, V]];
    check["CONTROL (ii): the perturbation changes R3 by exactly V^3", zeroQ[R3B - R3 - V^3]]]];

  (* ---------------- TEST 4 (extra): is the saddle-swapping involution a Lambda-dependent twist? ----------------
     Phi_crit even <=> a formal involution sigma of the V-line exists with Phi(sigma(V); eps) = Phi(V; eps), swapping
     the saddles, sigma = -V - 2 c1 eps + ... .  ANSATZ: the correction to the twist V -> -V depends on the point
     only through Lambda:  sigma(V) = -V + T(Phi(V; eps); eps),  T = -2 c1 eps + Sum_{N>=2} eps^(2N-1) T_N(Phi),
     deg T_N <= N-1  (the general form of s S(Lambda; s) re-expanded with Lambda - 2 = s Lbar).  Order 2N-1 carries
     N unknowns against >= N+1 Laurent coefficients; the even orders carry none.  Exact linear algebra in Q(w). *)
  If[MODE =!= "sym", Module[{PhiFull, NN = Ceiling[am/2], Tser, Tpow, diffs, sol = {}, ok = True, eqs, vars, ls, nCons = 0, nOdd = 0},
    Print[""]; Print["--- TEST 4 (extra): sigma(V) = -V + T(Phi(V; eps); eps) with T a polynomial in Phi at each order? ---"];
    Print["    (the Z4 (V, eps, Phi) -> (iV, i eps, -Phi) and the uniqueness of sigma force T_N(-Phi) = (-1)^(N-1) T_N(Phi),"];
    Print["     so only r = N-1 mod 2 is allowed in T_N = Sum_r t_{N,r} Phi^r; the ansatz is imposed in that reduced form)"];
    PhiFull = Sum[eps^aa Phis[[aa + 1]], {aa, 0, am}];
    Tser = -2 c1 eps + Sum[eps^(2 N - 1) Sum[tt[N, r] PhiFull^r, {r, Mod[N - 1, 2], N - 1, 2}], {N, 2, NN}];
    Tpow = Table[Normal[Series[Tser^m, {eps, 0, am}]], {m, 0, am}];
    diffs = Table[rr[Sum[Coefficient[Expand[eps^aa Tpow[[m + 1]]], eps, n] (-1)^(aa + m) dV[Phis[[aa + 1]], m]/m!,
        {aa, 0, n}, {m, 0, n - aa}] - Phis[[n + 1]]], {n, 0, am}];
    Do[eqs = DeleteCases[red /@ (laur[Together[diffs[[n + 1]] /. sol]][[1]][[All, 2]]), 0];
     vars = If[OddQ[n] && n >= 3, With[{N = (n + 1)/2}, Table[tt[N, r], {r, Mod[N - 1, 2], N - 1, 2}]], {}];
     If[vars === {},
      If[eqs =!= {}, ok = False; Print["   order ", n, ": NOT satisfied (", Length[eqs], " nonzero Laurent coefficients)"],
       Print["   order ", n, ": satisfied identically"]],
      ls = linSolveQw[eqs, vars]; nOdd++;
      If[! ls[[1]], ok = False;
       Print["   order ", n, ": NO solution for ", vars, " (", Length[eqs], " equations, rank ", Length[vars] - ls[[3]],
         ") -- the involution is NOT a function of Lambda at this order"]; Break[],
       sol = Join[sol, ls[[2]]]; nCons += Length[eqs] - (Length[vars] - ls[[3]]);
       Print["   order ", n, ": solved, ", Length[eqs], " Laurent coefficients, ", Length[vars], " unknowns, rank ",
         Length[vars] - ls[[3]], " -> ", Length[eqs] - (Length[vars] - ls[[3]]),
         " consistency conditions satisfied (1 of them = evenness of Phi_crit at this order): ",
         Map[#[[1]] -> InputForm[nice[#[[2]]]] &, ls[[2]]]]]], {n, 1, am}];
    check["TEST 4: the saddle-swapping involution is of the form -V + T(Phi; eps) with T polynomial in Phi at every "
      <> "order <= " <> ToString[am] <> ": " <> ToString[nCons] <> " consistency conditions hold, of which " <>
      ToString[nOdd] <> " are the evenness of Phi_crit and " <> ToString[nCons - nOdd] <> " are NEW", ok];
    check["TEST 4 is not vacuous: it imposes conditions beyond the evenness of Phi_crit", nCons - nOdd > 0]]];

  (* ---------------- the critical value of the ORIGINAL Phi, exactly in Q(w) ---------------- *)
  If[MODE =!= "sym",
   V0 = V0of[dsub];
   check["V_0 = (j/k)^(1/4) in Q(w): V_0^4 = j/k and Phi_0'(V_0) = 0", zeroQ[V0^4 - jj/kp] && zeroQ[2 kp V0^4 - 2 jj]];
   {crit, Vs, dPh} = critExact[Phis, V0, am];
   check["the series saddle V_c(eps) satisfies Phi'(V_c) = 0 through eps^" <> ToString[am] <> " (exact)",
    And @@ (zeroQ /@ dPh)];
   check["V_c(eps) = V_0 - c1 eps + O(eps^2): the saddle moves by exactly -c1 at first order (Phi(V) = Psi(V + c))",
    zeroQ[Vs[[2]] + c1]];
   Print["   Phi_crit coefficients c_n, n = 0..", am, " (numeric): ", InputForm[N[numify[crit], 12]]];
   oddIdx = Range[2, am + 1, 2];
   Print["   ODD coefficients, exact: ", InputForm[crit[[oddIdx]]]];
   check["Phi_crit(eps) is EVEN in eps through eps^" <> ToString[am] <> ", EXACTLY in Q(w): c_1 = c_3 = c_5 " <>
     If[am >= 7, "= c_7 ", ""] <> "= 0", And @@ (zeroQ /@ crit[[oddIdx]])];
   check["not vacuous: the even coefficients c_0, c_2, c_4 are nonzero", ! zeroQ[crit[[1]]] && ! zeroQ[crit[[3]]] && ! zeroQ[crit[[5]]]];
   If[ref, Module[{PhisB = Phis, critB},
     PhisB[[4]] = rr[PhisB[[4]] + V^3];
     critB = critExact[PhisB, V0, am][[1]];
     Print["   CONTROL: with V^3 added to Phi_3 the odd coefficients become ", InputForm[N[numify[critB[[oddIdx]]], 8]]];
     check["CONTROL: a V^3 perturbation of Phi_3 DOES make Phi_crit odd at eps^3 (the exact evenness is a real cancellation)",
      ! zeroQ[critB[[4]]]]]]]],
 {kd, 1, Length[dirs]}];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
