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
(* e7lg-cfu2.wls : is the CFU change of variables the IDENTITY at leading order?

   e7lg-cfu.wls established that the leading pinch equation F(V,L) = A L^2 + B L + C at Lambda_0 = 2 has
   A, B, C of V-degrees {4, 6, 8} and V-valuations {4, 2, 0}, with
        V^4 C/A -> kappa_1 kappa_2,   V^2 (-B/A) -> kappa_1 + kappa_2   as V -> 0,
        C/(A V^4) -> k_1 k_2 = 2304,  (-B/A)/V^2 -> k_1 + k_2 = 160     as V -> infinity,
   and critical values +-2 Sqrt[k_i kappa_i].  Those are exactly the invariants of the product of the two model
   equations V^2 L - k_i V^4 - kappa_i, i = 1, 2, whose product has the same degrees and valuations.  So the natural
   conjecture is that the leading pinch curve IS the union of the two Bessel models, in the pinch coordinate V itself:

        (CFU0)   F(V, L)  =  const . (V^2 L - 144 V^4 - kappa_1) (V^2 L - 16 V^4 - kappa_2),
        kappa_1 = (a+b+2c)^2/16,  kappa_2 = (a+b-2c)^2/16 ,

   in which case no change of variables is needed at leading order and the reduction to the model is the identity.
   This script tests (CFU0) as an exact polynomial identity, and replaces the mis-specified simplicity check (P4) of
   e7lg-cfu.wls: the resultant necessarily has a DOUBLE root at each critical value, because each value is attained at
   the pair +-V_0, which is the model's own signature; the right test is that the critical points are Morse points of
   L on the sheet, i.e. L'' =/= 0 there.  PASS/FAIL; exit code 1 on failure. *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
dir = pkgData <> "/";
cyc = w^16 - w^8 + 1; red[e_] := PolynomialRemainder[Expand[e], cyc, w];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
data = Get[dir <> "e7lg/e7lg-inner-trans.m"];
supp = "support" /. Normal[data]; coef = "coef" /. Normal[data];
terms = Flatten[Table[Module[{c = coef[nq] /. Lam -> 2 + l, n = nq[[1]], q = nq[[2]], ser},
    ser = CoefficientList[Expand[c], l];
    Table[{n/2 + q + (j - 1), Expand[ser[[j]] V^n L^(j - 1)]}, {j, Length[ser]}]], {nq, supp}], 1];
terms = Select[terms, #[[2]] =!= 0 &];
F = Expand[Total[Select[terms, #[[1]] == Min[terms[[All, 1]]] &][[All, 2]]]];
kap1 = (a + b + 2 c)^2/16; kap2 = (a + b - 2 c)^2/16; k1 = 144; k2 = 16;
cst = Simplify[Coefficient[F, L, 2]/V^4];
Print["the constant: A/V^4 = ", cst, "   (free of V: ", FreeQ[Simplify[cst], V], ")"];
G = Expand[cst (V^2 L - k1 V^4 - kap1) (V^2 L - k2 V^4 - kap2)];
Print["F - G has ", Length[MonomialList[Expand[F - G]]], " monomials"];
check["(CFU0) the leading pinch equation IS the product of the two Bessel models, exactly", zeroQ[F - G]];

(* the Morse property, correctly formulated, on each model sheet *)
Do[Module[{k = kk[[1]], kap = kk[[2]], nm = kk[[3]], Lv, crit, vals, sec},
   Lv = k V^2 + kap/V^2;
   crit = V /. Solve[D[Lv, V] == 0, V];
   vals = Simplify[Lv /. V -> #] & /@ crit;
   sec = Simplify[D[Lv, {V, 2}] /. V -> #] & /@ crit;
   Print["--- sheet ", nm, ":  critical points V^4 = kappa/k;  values ", Union[Simplify[vals]],
     ";  L'' there = ", Union[Simplify[sec]]];
   check[nm <> ": the critical values are +-2 Sqrt[k kappa], attained at the pair +-V_0 (hence the double root of "
      <> "the resultant)", zeroQ[Times @@ (vals^2 - 4 k kap)]];
   check[nm <> ": the critical points are Morse, L'' = 8k =/= 0", And @@ (zeroQ[# - 8 k] & /@ sec)]],
  {kk, {{k1, kap1, "C12"}, {k2, kap2, "C4"}}}];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
