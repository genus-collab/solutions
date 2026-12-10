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
(* e7lg-expand.wls : the N-term Laplace expansion on an E7 pole contour -- establish or refute the condition of
   rmk:E7general, namely that only contributions of relative size eps^a p^(-b) with a >= 2b occur.

   THE OBJECT.  In the pinch scaling mu = i e^v, v = eps V, s = eps^2, Lambda = Lambda_0 + s Lbar, the period is
        Pi^P = Lambda_0^h eps Int_R exp(p Phi(V; eps)) dV,    p = h s/Lambda_0,
   where the MEASURE IS EXACT (dmu/mu = dv = eps dV, no expansion at all) and
        p Phi = h log(Lambda/Lambda_0),   Phi = Sum_{m>=1} (-1)^(m-1) eps^(2(m-1)) Lbar^m/(m Lambda_0^(m-1)),
        Lbar(V; eps) = Lbar_0(V) + Sum_{a>=1} eps^a Lbar_a(V),   Lbar_0 = k V^2 + j/V^2.
   Everything with a >= 1 is an INSERTION carrying one explicit power of p; the model Lbar_0 is exact.

   THE COUNTING.  Each Phi_a is a Laurent polynomial in V of top degree D_a and pole order W_a at V = 0.  A term with
   r insertions a_1..a_r, A = Sum a_i, is p^r times a model moment of V^m with |m| <= A + 2r and m = A mod 2.  On the
   FULL contour the odd moments vanish and the even ones, being half-integer Bessel, are POLYNOMIALS in 1/x (x ~ |p|)
   of degree m/2 (m > 0) resp. |m|/2 - 1 (m < 0).  Hence
        b = (degree in 1/x) - r <= (A + 2r)/2 - r = A/2,    i.e.  a >= 2b,
   PROVIDED D_a <= a + 2 and W_a <= a + 2.  Those two bounds are the whole content, and they are the outer and the
   inner matching respectively: the pinch expansion is a reorganisation of two expansions whose powers of s are
   nonnegative.  This script computes Lbar_1..Lbar_4 explicitly, verifies the bounds, the parity, the moment
   calculus, the (a,b) enumeration, and the first nonvanishing corrections to eq:E7leading, with controls throughout.

   THE a = 1 TERM AND THE IMAGINARY SHIFT.  Lbar_1 = -(1/16)(3a-b) i Lbar_0' is an infinitesimal translation by an
   IMAGINARY amount, and the double pole of the model sits ON the contour, so V -> V + eps c is NOT available as a
   contour deformation.  This script shows the deformation is inadmissible (the integrand blows up off the real
   axis) and replaces it by an EXACT integration by parts, Int Lbar_0' exp(p Lbar_0) dV = (1/p)[exp(p Lbar_0)] = 0,
   whose boundary terms vanish AT the double pole and at infinity.  No contour is moved and no pole is crossed.

   Inputs: curveE7-raw.m, e7/e7-group-data.m, e7/e7-orbits.m, e7lg/e7lg-inner-trans.m (control only).
   Caches e7lg/e7lg-pinch-w<WMAX>.mx.
   Usage: e7lg-expand.wls [WMAX]   (default 6: layers to weight 6, i.e. a <= 4 at Lambda_0 = 2).
   PASS/FAIL; exit code 1 on any failure. *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
args = Rest[$ScriptCommandLine];
WMAX = If[Length[args] >= 1, ToExpression[args[[1]]], 6];
NVmax = 2 WMAX; KOmax = WMAX; AMAX = 4;
Print["=== e7lg-expand.wls   WMAX = ", WMAX, "  (NV = ", NVmax, ", KO = ", KOmax, ", a <= ", AMAX, ")"];

cyc = w^16 - w^8 + 1;
red[e_] := If[FreeQ[e, w], Expand[e], Expand[PolynomialRemainder[Expand[e], cyc, w]]];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
sqrt2 = red[w^6 + w^42];
gauss[xx_] := Module[{y = Quiet[Check[red[xx], xx]] /. w^12 -> I},
   If[FreeQ[y, w], Quiet[Check[TimeConstrained[Factor[y, GaussianIntegers -> True], 60, Together[y]], y]],
    Quiet[Check[TimeConstrained[
       FullSimplify[ComplexExpand[Simplify[xx /. w -> Exp[I Pi/24]]], Element[{a, b, c}, Reals]], 90, y], y]]]];
(* rr: put a Laurent expression over its V-power denominator and reduce the numerator mod the cyclotomic relation.
   Without this reduction the powers of w grow without bound and the solve does not terminate. *)
rr[e_] := Module[{t = Together[e]}, red[Expand[Numerator[t]]]/Denominator[t]];
(* rc: divide by a denominator that may carry the sheet-crossing factor 128 V^4 + j_1 - j_2.  If the division is
   exact the result is a Laurent polynomial; if it is not, the quotient is returned unreduced and laur[] flags it. *)
rc[e_] := Module[{t, nu, de, vmin, cst, q, r},
   t = Together[e]; nu = red[Expand[Numerator[t]]]; de = Expand[Denominator[t]];
   vmin = If[FreeQ[de, V], 0, Exponent[de, V, Min]];
   cst = Expand[Cancel[de/V^vmin]];
   If[FreeQ[cst, V], Return[Expand[Cancel[nu/cst]]/V^vmin]];
   q = PolynomialQuotient[nu, cst, V]; r = red[Expand[PolynomialRemainder[nu, cst, V]]];
   If[r === 0, Expand[red[q]]/V^vmin, nu/de]];

(* ================================================================================================
   PART 1.  The pinch expansion of the curve to weight WMAX.
   The cached e7lg-inner-trans.m stops at n <= 9, q <= 4, which is complete only to weight 9/2: the weight-5 layer
   needs v^10 and s^5.  Rebuild with the order in s taken n-dependent, KOn[n] = Floor[WMAX - n/2], which is exactly
   what the weight needs and no more.
   ================================================================================================ *)
KOn[n_] := Max[0, Floor[WMAX - n/2]];
cacheFile = dir <> "e7lg/e7lg-pinch-w" <> ToString[WMAX] <> ".mx";
If[FileExistsQ[cacheFile],
  Print["[", tm[], " s] reading cache ", FileNameTake[cacheFile]]; Get[cacheFile],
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
   (* Taylor polynomial of f in dd = u - Wxi to total degree K.  0^0 guarded exactly as in e7lg-prep.wls. *)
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
   Print["[", tm[], " s] wrote ", FileNameTake[cacheFile]]]];

Print["support: ", Length[pinchSupp], " entries, n <= ", Max[pinchSupp[[All, 1]]], ", q <= ", Max[pinchSupp[[All, 2]]]];
check["the rebuilt expansion reaches v^" <> ToString[NVmax] <> ", which weight " <> ToString[WMAX] <> " needs",
  Max[pinchSupp[[All, 1]]] >= NVmax - 1];

Module[{old, osupp, ocoef, common, agree, bad},
 old = Get[dir <> "e7lg/e7lg-inner-trans.m"];
 osupp = "support" /. Normal[old]; ocoef = "coef" /. Normal[old];
 common = Select[osupp, #[[1]] <= NVmax && #[[2]] <= KOn[#[[1]]] &];
 agree = And @@ Table[zeroQ[Lookup[pinchCoef, Key[nq], 0] - ocoef[nq]], {nq, common}];
 check["CONTROL: the rebuilt coefficients agree with e7lg-inner-trans.m on all " <> ToString[Length[common]] <>
   " common (n,q) -- an independently built copy of the same object", agree];
 bad = common[[1]];
 check["CONTROL is not vacuous: a deliberately corrupted coefficient IS detected",
  ! zeroQ[Lookup[pinchCoef, Key[bad], 0] + 1 - ocoef[bad]]];
 check["CONTROL is not vacuous: the common range is nonempty and reaches n = 9",
  Length[common] >= 20 && Max[common[[All, 1]]] >= 9]];
Print["[", tm[], " s] PART 1 done"];

(* ================================================================================================
   PART 2.  The layers F_w, the sheets, and Lbar_a.
   ================================================================================================ *)
mkterms[L0_] := Select[Flatten[Table[Module[{cc = pinchCoef[nq] /. Lam -> L0 + l, n = nq[[1]], q = nq[[2]], ser},
     ser = CoefficientList[Expand[cc], l];
     Table[{n/2 + q + (jx - 1), Expand[ser[[jx]] V^n L^(jx - 1)]}, {jx, Length[ser]}]], {nq, pinchSupp}], 1],
   #[[2]] =!= 0 &];

(* Laurent data of a rational function of V.  {rules, ok}: ok is False if a pole OFF V = 0 survives -- for instance
   the crossing of the two pinch sheets, at which the naive implicit solution would blow up. *)
laur[G_] := Module[{t = Together[G], num, den, e, cst, cl},
  num = red[Expand[Numerator[t]]]; den = Expand[Denominator[t]];
  e = If[FreeQ[den, V], 0, Exponent[den, V, Min]];
  cst = Expand[Cancel[den/V^e]];
  If[! FreeQ[cst, V], Return[{{}, False}]];
  cl = CoefficientList[num, V];
  {DeleteCases[Table[{i - 1 - e, Expand[cl[[i]]/cst]}, {i, Length[cl]}], {_, 0}], True}];
degTop[G_] := Max[laur[G][[1]][[All, 1]]];
degBot[G_] := Min[laur[G][[1]][[All, 1]]];
(* value at V_0 of an EVEN Laurent polynomial, given V02 = V_0^2 (avoids introducing Sqrt) *)
evalEven[G_, V02_] := Module[{lp = laur[G][[1]]},
  If[! (And @@ (EvenQ[#[[1]]] & /@ lp)), $Failed, Total[Map[#[[2]] V02^(#[[1]]/2) &, lp]]]];

(* The sheet is solved order by order WITHOUT ever expanding a big rational expression: only the eps-coefficients
   of the powers Lser^j (j <= degree of the curve in Lambda, at most 3) are needed, and each is a short convolution.
   epsC[fj, degL, Xlist, amax] returns the eps^0..eps^amax coefficients of Sum_aa eps^aa F_aa(V, Sum_m eps^m X_m). *)
epsC[fj_, degL_, Xlist_, amax_] := Module[{Xc = PadRight[Xlist, amax + 1, 0], pj},
  pj[0] = Table[If[m == 0, 1, 0], {m, 0, amax}];
  Do[pj[j] = Table[rr[Sum[Xc[[i + 1]] pj[j - 1][[m - i + 1]], {i, 0, m}]], {m, 0, amax}], {j, 1, degL}];
  Table[rr[Sum[fj[aa, j] pj[j][[ai - aa + 1]], {aa, 0, ai}, {j, 0, degL}]], {ai, 0, amax}]];

solveSheet[terms_, wmin_, amax_, L0expr_] := Module[{Fw, fj, degL, den, Xl, known},
  Fw[aa_] := Fw[aa] = Expand[Total[Select[terms, #[[1]] == wmin + aa/2 &][[All, 2]]]];
  degL = Max[0, Sequence @@ DeleteCases[Table[Exponent[Fw[aa], L], {aa, 0, amax}], -Infinity]];
  fj[aa_, j_] := fj[aa, j] = Coefficient[Fw[aa], L, j];
  den = rr[D[Fw[0], L] /. L -> L0expr];
  Xl = {L0expr};
  Do[known = epsC[fj, degL, Append[Xl, 0], ai][[ai + 1]];
    AppendTo[Xl, rc[-known/den]];
    Print["      [", tm[], " s] Lbar_", ai, " obtained"], {ai, 1, amax}];
  {Xl, den, Fw, fj, degL}];

kap1 = (a + b + 2 c)^2/16; kap2 = (a + b - 2 c)^2/16; kap6 = -(a - b)^2/8;
sheets = {
  <|"nm" -> "C12", "L0" -> 2, "wmin" -> 4, "k" -> 144, "j" -> kap1, "V02" -> (a + b + 2 c)/48, "wd" -> 6 (a + b + 2 c),
    "tau0" -> 2 Cosh[12 vv] - 2|>,
  <|"nm" -> "C4", "L0" -> 2, "wmin" -> 4, "k" -> 16, "j" -> kap2, "V02" -> (a + b - 2 c)/16, "wd" -> 2 (a + b - 2 c),
    "tau0" -> 2 Cosh[4 vv] - 2|>,
  <|"nm" -> "C6", "L0" -> -2, "wmin" -> 3, "k" -> -36, "j" -> kap6, "V02" -> (a - b) sqrt2/24, "wd" -> 3 sqrt2 (a - b),
    "tau0" -> -2 Cosh[6 vv] + 2|>};

Print[""]; Print["===== PART 2: the pinch layers and the deviations Lbar_a ====="];
sheetData = Association[];
Do[Module[{sh = sheets[[is]], nm, L0, wmin, kk, jj, terms, amax, den, Fw, fj, degL, L0expr, Lbar, res, allw, Flead},
   nm = sh["nm"]; L0 = sh["L0"]; wmin = sh["wmin"]; kk = sh["k"]; jj = sh["j"];
   terms = mkterms[L0];
   allw = Union[terms[[All, 1]]];
   check[nm <> ": the minimal pinch weight is " <> ToString[wmin] <> ", as recorded in lem:E7model", Min[allw] == wmin];
   amax = Min[2 (WMAX - wmin), AMAX];
   check[nm <> ": every layer used, up to weight " <> ToString[wmin + amax/2] <> ", is COMPLETE in the rebuilt "
     <> "expansion (no layer beyond weight " <> ToString[WMAX] <> " is touched)", wmin + amax/2 <= WMAX];
   L0expr = kk V^2 + jj/V^2;
   Flead = Expand[Total[Select[terms, #[[1]] == wmin &][[All, 2]]]];
   check[nm <> ": Lbar_0 = k V^2 + j/V^2 solves the leading pinch equation (lem:E7model, re-derived)",
    zeroQ[Flead /. L -> L0expr]];
   Print["--- ", nm, "  (Lambda_0 = ", L0, ", k = ", kk, ", j = ", InputForm[jj], "),  a <= ", amax];
   {Lbar, den, Fw, fj, degL} = solveSheet[terms, wmin, amax, L0expr];
   Print["    dF/dL at Lbar_0 = ", InputForm[gauss[den]], ";  degree of the curve in Lambda used: ", degL];
   res = epsC[fj, degL, Lbar, amax];
   check[nm <> ": the solved sheet annihilates the pinch equation through order eps^" <> ToString[amax] <>
     " (the solve is verified, not assumed)", And @@ (zeroQ /@ res)];
   Module[{bad = ReplacePart[Lbar, 3 -> Lbar[[3]] + V]},
     check[nm <> ": CONTROL: perturbing Lbar_2 by V IS detected by the residual",
      ! (And @@ (zeroQ /@ epsC[fj, degL, bad, amax]))]];
   Do[Module[{La = Lbar[[ai + 1]], lp, Dtop, Wbot},
      lp = laur[La];
      check[nm <> ": Lbar_" <> ToString[ai] <> " is a LAURENT POLYNOMIAL in V -- its only pole is V = 0; in "
        <> "particular the crossing of the two pinch sheets produces NO pole", lp[[2]]];
      check[nm <> ": Lbar_" <> ToString[ai] <> " has V-parity (-1)^" <> ToString[ai] <> ", forced by the grading "
        <> "(a weight-w layer has V-degrees of the parity of 2w)", zeroQ[(La /. V -> -V) - (-1)^ai La]];
      If[lp[[2]],
       Dtop = Max[lp[[1]][[All, 1]]]; Wbot = -Min[lp[[1]][[All, 1]]];
       Print["    Lbar_", ai, ":  V-degrees ", lp[[1]][[All, 1]], "   (D_", ai, " = ", Dtop, " <= ", ai + 2,
         ",  W_", ai, " = ", Wbot, " <= ", ai + 2, ")"];
       check[nm <> ": D_" <> ToString[ai] <> " <= " <> ToString[ai] <> " + 2  (top-degree bound)", Dtop <= ai + 2];
       check[nm <> ": W_" <> ToString[ai] <> " <= " <> ToString[ai] <> " + 2  (pole-order bound)", Wbot <= ai + 2]]],
    {ai, 0, amax}];
   Do[Print["    Lbar_", ai, " = ", InputForm[gauss[Lbar[[ai + 1]]]]], {ai, 1, Min[amax, 3]}];
   Module[{ratio = rc[Lbar[[2]]/D[L0expr, V]]},
     Print["    Lbar_1 / Lbar_0' = ", InputForm[gauss[ratio]]];
     check[nm <> ": Lbar_1 is a CONSTANT multiple of Lbar_0' -- re-derived here from the layers, not quoted: the "
       <> "first deviation is an infinitesimal translation (lem:E7transl)", FreeQ[ratio, V] && ! zeroQ[ratio]];
     check[nm <> ": CONTROL: Lbar_2 is NOT a constant multiple of Lbar_0', so the translation structure genuinely "
       <> "stops at a = 1 and a = 2 is a real deviation",
      amax < 2 || ! FreeQ[rc[Lbar[[3]]/D[L0expr, V]], V]]];
   Module[{tau0, tc},
     tau0 = Table[SeriesCoefficient[sh["tau0"], {vv, 0, ai + 2}], {ai, 0, amax}];
     tc = Table[Total[Cases[laur[Lbar[[ai + 1]]][[1]], {ai + 2, cv_} :> cv]], {ai, 0, amax}];
     Print["    [V^(a+2)] Lbar_a          = ", InputForm[gauss /@ tc]];
     Print["    [v^(a+2)] tau=0 sheet     = ", InputForm[tau0]];
     check[nm <> ": OUTER MATCHING -- the V^(a+2) coefficient of Lbar_a is exactly the tau = 0 sheet's Taylor "
       <> "coefficient for every a <= " <> ToString[amax] <> ".  This is WHY D_a <= a+2: the pinch expansion is a "
       <> "reorganisation of the outer expansion, whose powers of s are nonnegative",
      And @@ Table[zeroQ[tc[[i]] - tau0[[i]]], {i, Length[tc]}]];
     check[nm <> ": OUTER MATCHING is not vacuous (some top coefficient is nonzero)", ! (And @@ (zeroQ /@ tau0))]];
   sheetData[nm] = <|"Lbar" -> Lbar, "amax" -> amax, "sh" -> sh|>],
 {is, 1, Length[sheets]}];
Print["[", tm[], " s] PART 2 done"];

(* --- INNER MATCHING at C12: the most singular part of Lbar_a is the large-t expansion of the inner curve, an
   independently computed input (the rational parametrisation (I4) of e7lg-plus2-check.wls). --- *)
Print[""]; Print["--- INNER MATCHING at C12 (the rational inner curve, an independent input) ---"];
(* zeta = z1/Sqrt[2] makes (I4) rational in z1: t = (2a z1^2 - 2 i c z1 + a - b)/(8 z1 (1 + z1^2)),
   Lambda = -2(1 + 4 z1^2 + 2 z1^4).  The C12 far field is z1 = -i, where 1 + z1^2 = 0 so t has a simple pole and the
   numerator is -(a + b + 2c), the C12 character.  No radical is ever introduced. *)
Module[{z1, tz, Lz, uu2, tser, Lsr, inv, lamT, coefs, sing, amax12, y},
 amax12 = sheetData["C12"]["amax"];
 tz = (2 a z1^2 - 2 I c z1 + a - b)/(8 z1 (1 + z1^2));
 Lz = -2 (1 + 4 z1^2 + 2 z1^4);
 check["INNER CURVE: at the C12 far field z1 = -i the numerator of t is -(a+b+2c), the C12 character (this fixes "
   <> "which branch of (I4) is being expanded)",
  Expand[((2 a z1^2 - 2 I c z1 + a - b) /. z1 -> -I) + (a + b + 2 c)] === 0];
 tser = Series[tz /. z1 -> -I + uu2, {uu2, 0, amax12 + 4}];
 Lsr = Series[Lz /. z1 -> -I + uu2, {uu2, 0, amax12 + 5}];
 inv = InverseSeries[Series[1/tser, {uu2, 0, amax12 + 4}], y];
 lamT = Series[Lsr /. uu2 -> inv, {y, 0, amax12 + 3}];
 coefs = Table[Expand[Simplify[SeriesCoefficient[lamT, m]] /. Complex[pp_, qq_] :> pp + qq w^12], {m, 0, amax12 + 3}];
 check["INNER MATCHING: the inner branch at zeta = -i/Sqrt2 tends to Lambda_0 = 2 as t -> Infinity (the C12 far "
   <> "field)", zeroQ[coefs[[1]] - 2]];
 sing = Table[Total[Cases[laur[sheetData["C12"]["Lbar"][[ai + 1]]][[1]], {-(ai + 2), cv_} :> cv]], {ai, 0, amax12}];
 Print["    [V^-(a+2)] Lbar_a        = ", InputForm[gauss[Factor[#]] & /@ sing]];
 Print["    [t^-(a+2)] Lambda^(0)(t) = ", InputForm[gauss[Factor[#]] & /@ Take[coefs, {3, amax12 + 3}]]];
 check["INNER MATCHING: the V^-(a+2) coefficient of Lbar_a equals the t^-(a+2) coefficient of the inner curve's "
   <> "large-t expansion for every a <= " <> ToString[amax12] <> ".  This is WHY W_a <= a+2: the inner expansion "
   <> "also runs in nonnegative powers of s",
  And @@ Table[zeroQ[sing[[ai + 1]] - coefs[[ai + 3]]], {ai, 0, amax12}]];
 check["INNER MATCHING is not vacuous (the matched coefficients are nonzero)", ! (And @@ (zeroQ /@ sing))];
 check["INNER MATCHING CONTROL: the shifted coefficients t^-(a+3) do NOT match",
  ! (And @@ Table[zeroQ[sing[[ai + 1]] - coefs[[ai + 4]]], {ai, 0, amax12 - 1}])]];
Print["[", tm[], " s] inner matching done"];

(* ================================================================================================
   PART 3.  The moment calculus of the model.
   ================================================================================================ *)
Print[""]; Print["===== PART 3: the model moments ====="];
RK[n_] := With[{m = If[n >= 0, n, -n - 1]}, Sum[(m + l)!/(l! (m - l)! (2 x)^l), {l, 0, m}]];
Module[{Amp = 37/10, Bmp = 83/100, ok, mint, v0n},
 check["RK[n] = K_{n+1/2}/K_{1/2} verified against BesselK for n = -5..5",
  And @@ Table[Simplify[BesselK[n + 1/2, x]/BesselK[1/2, x] - RK[n]] === 0, {n, -5, 5}]];
 check["its degree in 1/x is exactly max(n, |n|-1, 0): this is the bound the counting uses",
  And @@ Table[-Exponent[RK[n], x, Min] == If[n >= 0, n, -n - 1], {n, -5, 5}]];
 v0n = N[(Bmp/Amp)^(1/4), 35];
 (* mint[m] = Int over (0, +inf);  minm[m] = Int over (-inf, 0), both with the standard orientation *)
 mint[m_] := mint[m] = NIntegrate[vq^m Exp[-(Amp vq^2 + Bmp/vq^2)],
    Evaluate[{vq, 0, v0n/3, v0n, 3 v0n, Infinity}], WorkingPrecision -> 35, PrecisionGoal -> 25, MaxRecursion -> 40];
 minm[m_] := minm[m] = NIntegrate[vq^m Exp[-(Amp vq^2 + Bmp/vq^2)],
    Evaluate[{vq, -Infinity, -3 v0n, -v0n, -v0n/3, 0}], WorkingPrecision -> 35, PrecisionGoal -> 25,
    MaxRecursion -> 40];
 ok = And @@ Table[Abs[mint[m] - (Bmp/Amp)^((m + 1)/4) BesselK[(m + 1)/2, 2 Sqrt[N[Amp Bmp, 35]]]] <
     10^-15 Abs[mint[m]], {m, -6, 6}];
 check["Int_0^inf v^m exp(-(A v^2 + B/v^2)) dv = (B/A)^((m+1)/4) K_((m+1)/2)(2 Sqrt[AB]) for m = -6..6, including "
   <> "the NEGATIVE moments that the pole of Lbar_a produces", ok];
 check["on the FULL contour the ODD moments cancel between the two halves, exactly",
  And @@ Table[Abs[mint[m] + minm[m]] < 10^-15 Abs[mint[m]], {m, {1, 3, 5, -3, -5}}]];
 check["CONTROL: the EVEN moments do NOT cancel; they add to twice the half-line moment",
  And @@ Table[Abs[mint[m] + minm[m] - 2 mint[m]] < 10^-15 Abs[mint[m]], {m, {0, 2, -2, 4}}]]];
(* CONTROL: an ODD moment has INTEGER Bessel order and its 1/x series does NOT terminate *)
Module[{ak, xt, r, approx},
 ak[nu_, kk_] := Product[(4 nu^2 - (2 i - 1)^2), {i, 1, kk}]/(kk! 8^kk);
 Print["    CONTROL  asymptotic coefficients of K_1/K_{1/2} in 1/x, k = 0..6: ",
   InputForm[Table[ak[1, kk], {kk, 0, 6}]]];
 check["CONTROL: for an ODD moment the Bessel order is an INTEGER and every coefficient of its 1/x series is "
   <> "NONZERO (the series does not terminate) -- without removing the odd moments the counting would fail",
  And @@ Table[ak[1, kk] =!= 0, {kk, 1, 12}]];
 xt = 400; r = N[BesselK[1, xt]/BesselK[1/2, xt], 40];
 approx = Sum[ak[1, kk]/xt^kk, {kk, 0, 6}];
 check["CONTROL: that asymptotic series is the right one (it matches K_1/K_{1/2} at x = 400 to order x^-7)",
  Abs[r - approx] < 10^-16 && Abs[r - Sum[ak[1, kk]/xt^kk, {kk, 0, 5}]] > 10^-18];
 check["CONTROL: K_{1/2} itself has NO such tail (a_k(1/2) = 0 for k >= 1), which is why the EVEN moments "
   <> "terminate", And @@ Table[ak[1/2, kk] === 0, {kk, 1, 6}]]];
(* the model is EXACT: its Laplace series in 1/p terminates at the leading term *)
Module[{Aa = 53/10, Bb = 117/100, exact, lead, c1, c2, ph, v0, w0},
 w0 = N[(Bb/Aa)^(1/4), 40];
 exact = NIntegrate[Exp[-(Aa vq^2 + Bb/vq^2)], Evaluate[{vq, 0, w0/3, w0, 3 w0, Infinity}], WorkingPrecision -> 40,
    PrecisionGoal -> 30, MaxRecursion -> 40];
 lead = (1/2) Sqrt[Pi/Aa] Exp[-2 Sqrt[Aa Bb]];
 check["the model integral equals its LEADING Laplace term EXACTLY: the model carries no series in 1/p at all, so "
   <> "the row (a,b) = (0, b>=1) is empty", Abs[exact - N[lead, 40]] < 10^-25 Abs[exact]];
 ph[vq_] := Aa vq^2 + Bb/vq^2 + vq^3/10;
 c1 = NIntegrate[Exp[-ph[vq]], Evaluate[{vq, 0, w0/3, w0, 3 w0, Infinity}], WorkingPrecision -> 40,
    PrecisionGoal -> 30, MaxRecursion -> 40];
 v0 = vq /. FindRoot[ph'[vq] == 0, {vq, w0}, WorkingPrecision -> 40];
 c2 = Sqrt[2 Pi/ph''[v0]] Exp[-ph[v0]];
 check["CONTROL: for a perturbed phase the leading Laplace term is NOT exact, so the previous check is not vacuous",
  Abs[c1 - c2] > 10^-6 Abs[c1]]];
Print["[", tm[], " s] PART 3 done"];

(* ================================================================================================
   PART 4.  The (a,b) bookkeeping.
   ================================================================================================ *)
Print[""]; Print["===== PART 4: the (a,b) enumeration ====="];
lFull[m_] := If[OddQ[m], -Infinity, If[m >= 0, m/2, -m/2 - 1]];
lHalf[m_] := If[OddQ[m], Infinity, If[m >= 0, m/2, -m/2 - 1]];
parts[A_] := Join @@ Table[IntegerPartitions[A, {r}], {r, 1, A}];
bmax[A_, lf_] := Module[{best = -Infinity},
  Do[Module[{r = Length[pt], span, ms},
     span = A + 2 r;
     ms = Select[Range[-span, span], Mod[# - A, 2] == 0 &];
     Do[If[lf[m] =!= -Infinity, best = Max[best, lf[m] - r]], {m, ms}]], {pt, parts[A]}];
  best];
Print["    a : bmax (full contour) : a - 2 bmax : bmax (one half-contour)"];
Do[Print["    ", A, " : ", bmax[A, lFull], " : ",
   If[bmax[A, lFull] === -Infinity, "--", A - 2 bmax[A, lFull]], " : ", bmax[A, lHalf]], {A, 1, 10}];
check["ON THE FULL CONTOUR EVERY (a,b) THAT OCCURS HAS a >= 2b: the condition of rmk:E7general HOLDS "
  <> "(checked for a = 1..12, given D_a, W_a <= a+2)",
  And @@ Table[bmax[A, lFull] === -Infinity || A - 2 bmax[A, lFull] >= 0, {A, 1, 12}]];
check["the bound is SATURATED: for every even a the value b = a/2 is attained, so terms with a = 2b genuinely "
  <> "occur -- these are the pure powers of z with bounded coefficients",
  And @@ Table[bmax[A, lFull] == A/2, {A, 2, 12, 2}]];
check["every ODD a contributes nothing at all on the full contour (odd insertions, even model)",
  And @@ Table[bmax[A, lFull] === -Infinity, {A, 1, 11, 2}]];
check["CONTROL: on a SINGLE half-contour the counting FAILS -- odd a admits odd moments, whose Bessel order is an "
  <> "integer and whose 1/x series is infinite, so b is unbounded already at a = 1", bmax[1, lHalf] === Infinity];
Print["    So the two halves of the pole contour must be kept together.  The parity cancellation between them is"];
Print["    load-bearing, and exact: Lbar_0 is even and the contour is the whole real V axis."];
Print["[", tm[], " s] PART 4 done"];

(* ================================================================================================
   PART 5.  The a = 1 term: the imaginary shift, the double pole, and the integration by parts.
   ================================================================================================ *)
Print[""]; Print["===== PART 5: the a = 1 term, the imaginary shift and the double pole ====="];
Module[{kk = 144, jj = 1/4, pn = -5, L0f, dL0f, ibp, ctrl, shift = 1/20, onax, offax, V0n, gauss0, ee},
 L0f[vq_] := kk vq^2 + jj/vq^2; dL0f[vq_] := 2 kk vq - 2 jj/vq^3;
 V0n = N[(jj/kk)^(1/4), 40];
 (* normalised by exp(p Lbar_0(V_0)) so that the integrand is O(1) and the zero is meaningful *)
 ee[vq_] := Exp[pn (L0f[vq] - L0f[V0n])];
 ibp = NIntegrate[dL0f[vq] ee[vq], Evaluate[{vq, 0, V0n/3, V0n, 3 V0n, Infinity}], WorkingPrecision -> 40,
    PrecisionGoal -> 25, MaxRecursion -> 40];
 Print["    Int_0^inf Lbar_0' exp(p(Lbar_0 - Lbar_0(V_0))) dV = ", ScientificForm[N[ibp, 6]]];
 check["the translation is implemented by an EXACT integration by parts ON THE HALF-LINE: "
   <> "Int_0^inf Lbar_0' exp(p Lbar_0) dV = (1/p)[exp(p Lbar_0)]_0^inf = 0, the boundary terms vanishing AT the "
   <> "double pole (Lbar_0 -> +inf, Re p < 0) and at infinity.  No contour is moved and no pole is crossed",
  Abs[ibp] < 10^-22];
 ctrl = NIntegrate[vq ee[vq], Evaluate[{vq, 0, V0n/3, V0n, 3 V0n, Infinity}], WorkingPrecision -> 40,
    PrecisionGoal -> 25, MaxRecursion -> 40];
 Print["    CONTROL Int_0^inf V exp(p(Lbar_0 - Lbar_0(V_0))) dV      = ", ScientificForm[N[ctrl, 6]]];
 check["CONTROL: a non-exact insertion (V itself) does NOT integrate to zero, so the identity above is a real "
   <> "cancellation and not an artefact of the quadrature", Abs[ctrl] > 10^-3];
 onax = Abs[Exp[pn L0f[V0n]]];
 offax = Abs[Exp[N[pn (kk (I shift)^2 + jj/(I shift)^2), 30]]];
 gauss0 = Abs[Exp[N[pn kk (I shift)^2, 30]]];
 Print["    |exp(p Lbar_0)| at the saddle V_0 = ", N[V0n, 6], " on the real axis : ", ScientificForm[N[onax, 6]]];
 Print["    |exp(p Lbar_0)| at V = i/20, i.e. on a contour shifted off the axis : ", ScientificForm[N[offax, 6]]];
 Print["    |exp(p k V^2)| alone at V = i/20 (the Gaussian part only)          : ", ScientificForm[N[gauss0, 6]]];
 check["the imaginary shift V -> V + eps c is NOT an admissible contour deformation: the double pole sits ON the "
   <> "contour, off the real axis Lbar_0 -> -infinity, and |exp(p Lbar_0)| BLOWS UP.  Cauchy cannot be applied and "
   <> "lem:E7transl must NOT be used as a change of variable", offax > 10^30 onax];
 check["CONTROL: the blow-up comes from the pole term j/V^2 and not from the Gaussian part, which tolerates the "
   <> "shift (it stays O(1))", gauss0 < 10]];
Print["[", tm[], " s] PART 5 done"];

(* ================================================================================================
   PART 6.  The first corrections to eq:E7leading, explicitly.
   ================================================================================================ *)
Print[""]; Print["===== PART 6: the first corrections to eq:E7leading ====="];
avgFull[G_, V02_] := Module[{lp = laur[G]},
  If[! lp[[2]], Return[$Failed]];
  Total[Map[If[OddQ[#[[1]]], 0, #[[2]] V02^(#[[1]]/2) RK[#[[1]]/2]] &, lp[[1]]]]];

Do[Module[{sh = sheets[[is]], nm, sd, Lbar, L0, V02, wdv, amax, Phi, Phi1, Phi2, amp2, pol, cf, crit2, psgn},
  nm = sh["nm"]; sd = sheetData[nm]; Lbar = sd["Lbar"]; amax = sd["amax"];
  L0 = sh["L0"]; V02 = sh["V02"]; wdv = sh["wd"];
  (* only Phi_1 and Phi_2 are needed, so truncate Lbar at eps^2 and the log at m = 2 *)
  Module[{Lfull = Sum[eps^aa Lbar[[aa + 1]], {aa, 0, 2}], tot},
   tot = Sum[(-1)^(m - 1) eps^(2 m - 2) Lfull^m/(m L0^(m - 1)), {m, 1, 2}];
   Phi[aa_] := rr[Coefficient[Expand[tot], eps, aa]]];
  Phi1 = Phi[1]; Phi2 = Phi[2];
  Print["--- ", nm, "   V_0^2 = ", InputForm[gauss[V02]], ",  w.d = ", InputForm[gauss[wdv]]];
  check[nm <> ": Phi_1 = Lbar_1 (the log expansion first contributes at a = 2)", zeroQ[Phi1 - Lbar[[2]]]];
  check[nm <> ": Phi_2 = Lbar_2 - Lbar_0^2/(2 Lambda_0)", zeroQ[Phi2 - (Lbar[[3]] - Lbar[[1]]^2/(2 L0))]];
  check[nm <> ": Phi_a inherits the bounds of Lbar_a: D(Phi_2) <= 4 and W(Phi_2) <= 4",
   degTop[Phi2] <= 4 && -degBot[Phi2] <= 4];
  check[nm <> ": the eps^1 amplitude vanishes IDENTICALLY, to all orders in 1/p, because Phi_1 is odd.  So the "
    <> "O(Sqrt s) of eq:E7leading is in fact ABSENT and the first pinch correction is O(s)",
   avgFull[Phi1, V02] === 0];
  check[nm <> ": CONTROL: <Phi_1^2> is NOT zero, so the vanishing above is a parity statement, not an artefact of "
    <> "the averaging code", ! zeroQ[avgFull[rr[Phi1^2], V02]]];
  (* Work directly in p, not in x.  The two are related by x = 2 Sqrt[A B] = |p| (w.d), and the SIGN of p differs
     between the collision points: Re p < 0 at Lambda_0 = 2 and Re p > 0 at Lambda_0 = -2, so |p| = psgn p with
     psgn = -Sign[Lambda_0].  Getting this wrong flips the p^1 term, as run 2 detected at C6. *)
  psgn = -Sign[L0];
  amp2 = Expand[(p avgFull[Phi2, V02] + (p^2/2) avgFull[rr[Phi1^2], V02]) /. x -> psgn p wdv];
  pol = Expand[amp2 p^4];
  cf[n_] := cf[n] = rr[Coefficient[pol, p, 4 + n]];
  Do[Print["    eps^2 amplitude, coefficient of p^", n, " = ", InputForm[gauss[cf[n]]],
     Switch[n, 0, "        <-- the O(s) amplitude term", -1, "        <-- the O(z) amplitude term", _, ""]],
   {n, {2, 1, 0, -1, -2}}];
  check[nm <> ": no p^2 term at order eps^2 -- this is Phi_1(V_0) = 0 (lem:E7transl: the critical value is not "
    <> "shifted at order eps)", zeroQ[cf[2]]];
  crit2 = rr[evalEven[Phi2, V02]
      - evalEven[rr[D[Phi1, V]^2], V02]/(2 evalEven[D[Lbar[[1]], {V, 2}], V02])];
  check[nm <> ": the p^1 term is EXACTLY the eps^2 shift of the critical value, "
    <> "Phi_2(V_0) - Phi_1'(V_0)^2/(2 Phi_0''(V_0)).  The b < 0 terms exponentiate into the eikonal "
    <> "L(sd) = (w.d)s + O(s^2); they are not amplitude corrections", zeroQ[cf[1] - crit2]];
  check[nm <> ": CONTROL: that critical-value shift is NONZERO, so the previous check is not vacuous",
   ! zeroQ[crit2]];
  check[nm <> ": THE SHARP TEST -- the eps^2 amplitude has NO p^-2 term.  (a,b) = (2,2) would violate a >= 2b; it "
    <> "is excluded exactly because D(Phi_2) = 4, so the top moment V^4 has 1/x-degree 2 and b = 2 - 1 = 1",
   zeroQ[cf[-2]]];
  Module[{bad = rr[Phi2 + V^6], amp2b, polb},
    amp2b = Expand[(p avgFull[bad, V02] + (p^2/2) avgFull[rr[Phi1^2], V02]) /. x -> psgn p wdv];
    polb = Expand[amp2b p^4];
    check[nm <> ": CONTROL: adding a spurious V^6 to Phi_2 (which would break D_2 <= 4) DOES produce a p^-2 "
      <> "term, so the sharp test detects a violation when there is one", ! zeroQ[Coefficient[polb, p, 2]]]];
  check[nm <> ": the surviving corrections are (a,b) = (2,0) [size s] and (2,1) [size z], both with a >= 2b, and "
    <> "at least one is NONZERO (the conclusion is not vacuously true)", ! (zeroQ[cf[0]] && zeroQ[cf[-1]])];
  Print["    first two corrections to eq:E7leading (eps^2 = s, and 1/p = Lambda_0 z/(2s)):"];
  Print["      s * ", InputForm[gauss[cf[0]]], "        (a,b) = (2,0),  a - 2b = 2"];
  Print["      z * ", InputForm[gauss[rr[cf[-1] L0/2]]], "        (a,b) = (2,1),  a - 2b = 0"]],
 {is, 1, Length[sheets]}];
Print["[", tm[], " s] PART 6 done"];

(* ================================================================================================
   PART 7.  Two things the counting does not remove, checked honestly.
   ================================================================================================ *)
Print[""]; Print["===== PART 7: caveats ====="];
Module[{hv = -37/2, exact, num, sr},
 exact = (1/12) 2^hv Sqrt[Pi] Gamma[-hv/2]/Gamma[(1 - hv)/2];
 num = NIntegrate[(2 Cosh[12 vq])^hv, {vq, -Infinity, -1/10, -1/50, 0, 1/50, 1/10, Infinity},
    WorkingPrecision -> 40, PrecisionGoal -> 30, MaxRecursion -> 40];
 check["Pi_0, the tau = 0 period on C12, is exactly (1/12) 2^h Sqrt[Pi] Gamma[-h/2]/Gamma[(1-h)/2]",
  Abs[N[exact, 40] - num] < 10^-20 Abs[num]];
 sr = Normal[Series[Gamma[zz]/Gamma[zz + 1/2] Sqrt[zz], {zz, Infinity, 4}]];
 Print["    Pi_0 / (its leading term) = ", InputForm[sr], "  with zz = -h/2 = -1/z"];
 check["Pi_0's own 1/h series has coefficients INDEPENDENT of s, so it sits exactly on the marginal line a = 2b "
   <> "and contributes pure powers of z with bounded coefficients, as required",
  FreeQ[sr, s] && Coefficient[sr, zz, -1] =!= 0]];
Module[{cross, pt, Vx, dlt},
 cross = Factor[128 V^4 + kap1 - kap2];
 Print["    the two pinch sheets C12 and C4 meet where ", InputForm[cross], " = 0, i.e. V^4 = -c(a+b)/256"];
 pt = {a -> 1, b -> 1, c -> -1/2};
 check["that locus is REAL on part of the C12 cone, namely where c(a+b) < 0: e.g. (a,b,c) = (1,1,-1/2), for which "
   <> "a+b+2c = 1 > 0 so the point is inside the cone", ((-c (a + b)/256) /. pt) > 0];
 Vx = ((-c (a + b)/256) /. pt)^(1/4);
 dlt = N[(144 V^2 + kap1/V^2 /. pt /. V -> Vx) - (6 (a + b + 2 c) /. pt), 10];
 Print["    at (1,1,-1/2): crossing at V = ", N[Vx, 8], ", saddle at V_0 = ", N[Sqrt[(a + b + 2 c)/48 /. pt], 8],
   ",  Lbar_0(V_x) - Lbar_0(V_0) = ", dlt];
 check["the crossing is away from the saddle and Lbar_0 is strictly LARGER there, so its neighbourhood is "
   <> "suppressed by exp(-|p| delta) with delta > 0: harmless in the regime |z| << s in which the z-expansion is "
   <> "claimed, but NOT negligible at |z| ~ s", dlt > 0];
 Print["    (Near the crossing the eps-expansion of the sheet degrades in a window of width ~ s^(1/4).  The"];
 Print["     coefficients Lbar_a themselves stay Laurent polynomials, as PART 2 verified, so no coefficient of"];
 Print["     the expansion blows up; what degrades is the remainder estimate in that window.)"]];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
