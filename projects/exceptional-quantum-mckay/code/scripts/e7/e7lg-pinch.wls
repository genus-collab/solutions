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
(* e7lg-pinch.wls : the PINCH region of the E7 curve at mu = i -- the scaling that resolves the colliding critical
   points of the phase, and hence the first step of the Laplace track.

   THREE REGIONS.  Near mu = i there are two inner scalings, not one.  e7lg-inner.wls treats v ~ s with Lambda = O(1):
   that is where the pole contour's inner piece lives, and where Lambda runs out to its pole.  The critical points of
   the phase Lambda^h live instead at the COARSER scale
        v = Sqrt[s] V,    Lambda = Lambda_0 + s L,    Lambda_0 in {2, -2},
   which is the scaling used here.  Assign weights v -> 1/2, s -> 1, l -> 1; a monomial c_{n,q}(Lambda) v^n s^q
   contributes at weight n/2 + q + j from its l^j coefficient.  The weight-4 part is NOT the degree-4 part in (v,s)
   of e7lg-inner.wls: c_{6,0} and c_{8,0} carry the same pinch weight and must be collected too.

   WHAT IS TESTED.  The phase is h log Lambda = h(log Lambda_0 + s L/Lambda_0 + O(s^2)), so the critical points of the
   phase are the critical points of L along the leading pinch curve, and the eikonal increment of the branch through
   such a point is 2 log(Lambda_c/Lambda_0) = 2 s L_crit/Lambda_0 + O(s^2).  The critical values of L are the roots of
   Res_V(F, dF/dV) where F(V, L) = 0 is the leading pinch equation.  The prediction, from the central characters
   already computed in e7lg-plus2-check.wls, is
        at Lambda_0 = 2:   L_crit in {+-6(a+b+2c)} (branches 1, 1' on C12) and {+-2(a+b-2c)} (3, 3' on C4);
        at Lambda_0 = -2:  -L_crit in {+-3 Sqrt2 (a-b)} (the C6 pair).
   Run 1 had a harness bug (Flatten at level 2 tore apart the {weight, expression} pairs) and printed 317 KB; both are
   fixed here, and the critical values are obtained by a resultant rather than by solving for L(V) in radicals.

   Input: e7lg-inner-trans.m (the (v,s) expansion with Lambda exact, n <= 9, q <= 4), from e7lg-inner.wls.
   PASS/FAIL; exit code 1 on failure. *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
cyc = w^16 - w^8 + 1;
red[e_] := PolynomialRemainder[Expand[e], cyc, w];
zeroQ[e_] := red[Together[e] // Numerator] === 0;
sqrt2 = red[w^6 + w^42];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
dir = pkgData <> "/";
data = Get[dir <> "e7lg/e7lg-inner-trans.m"];
supp = "support" /. Normal[data]; coef = "coef" /. Normal[data];
Print["support in (n, q): ", Length[supp], " entries, n <= ", Max[supp[[All, 1]]], ", q <= ", Max[supp[[All, 2]]]];
check["the cached expansion reaches v^8, which the pinch weight needs", Max[supp[[All, 1]]] >= 8];

expected = <|2 -> {6 (a + b + 2 c), -6 (a + b + 2 c), 2 (a + b - 2 c), -2 (a + b - 2 c)},
   -2 -> {3 sqrt2 (a - b), -3 sqrt2 (a - b)}|>;

Do[Module[{L0 = lam0, terms, wts, wmin, lead, leadE, res, resF, expd, got, sgn},
   Print["=== Lambda_0 = ", L0, "   [", tm[], " s]"];
   terms = Flatten[Table[Module[{c = coef[nq] /. Lam -> L0 + l, n = nq[[1]], q = nq[[2]], ser},
       ser = CoefficientList[Expand[c], l];
       Table[{n/2 + q + (j - 1), Expand[ser[[j]] V^n L^(j - 1)]}, {j, Length[ser]}]], {nq, supp}], 1];
   terms = Select[terms, #[[2]] =!= 0 &];
   wts = Union[terms[[All, 1]]];
   wmin = Min[wts];
   lead = Expand[Total[Select[terms, #[[1]] == wmin &][[All, 2]]]];
   Print["   weights present: ", Take[wts, UpTo[8]], " ...   minimal weight: ", wmin];
   Print["   leading pinch equation F(V, L): degree in L = ", Exponent[lead, L], ", in V = ", Exponent[lead, V],
     ", leaf count ", LeafCount[lead]];
   Print["   F factored: ", Short[Factor[lead], 8]];
   check["Lambda_0 = " <> ToString[L0] <> ": the leading pinch part is nonzero and involves both V and L",
    lead =!= 0 && Exponent[lead, L] >= 1 && Exponent[lead, V] >= 1];
   (* strip factors free of L: they are spurious components (V = 0 and the like) which would make F and F_V share a
      factor and the resultant vanish identically -- as happened at Lambda_0 = -2 in run 3 *)
   leadE = Times @@ (First /@ Select[FactorList[lead], ! FreeQ[First[#], L] &]);
   Print["   essential part (factors involving L): degree in L = ", Exponent[leadE, L], ", in V = ",
     Exponent[leadE, V], ";  discarded L-free factors: ",
     Short[Times @@ (First /@ Select[FactorList[lead], FreeQ[First[#], L] &]), 4]];
   res = Resultant[leadE, D[leadE, V], V];
   resF = Factor[res];
   Print["   critical values: Res_V(F, F_V) factored: ", Short[resF, 10], "   [", tm[], " s]"];
   expd = expected[L0]; sgn = If[L0 == 2, 1, -1];
   got = Table[zeroQ[res /. L -> sgn e], {e, expd}];
   Do[Print["      predicted critical value L = ", InputForm[sgn expd[[k]]], ":  ",
      If[got[[k]], "IS a root of the resultant", "NOT a root"]], {k, Length[expd]}];
   check["Lambda_0 = " <> ToString[L0] <> ": every predicted eikonal increment is a critical value of the pinch "
      <> "normal form", And @@ got];
   check["Lambda_0 = " <> ToString[L0] <> ": the resultant is not identically zero (the test is not vacuous)",
    ! zeroQ[res]]], {lam0, {2, -2}}];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
