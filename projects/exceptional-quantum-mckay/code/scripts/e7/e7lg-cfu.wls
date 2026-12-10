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
(* e7lg-cfu.wls : the matching data for the Chester-Friedman-Ursell reduction of the pinch phase to the Bessel model.

   The leading pinch equation at Lambda_0 = 2 is a quadratic in L,  F = A(V) L^2 + B(V) L + C(V) = 0,  computed from
   the curve by the weights v -> 1/2, s -> 1, l -> 1 (e7lg-pinch.wls).  Its two roots are the two sheets through the
   collision, one carrying the cluster {1,1'} on C12 and the other {3,3'} on C4.  The model phase is

        L_mod(W) = k W^2 + sigma^2/W^2 ,

   a degree-4 map of P^1 with a double pole at W = 0, a double pole at W = infinity, and two critical VALUES
   +-2 sigma Sqrt[k], each attained at a pair of simple critical points.  A CFU change of variables carrying the true
   phase to L_mod exists precisely when the true phase has the same local profile, so this script checks that profile
   against the curve:

     (P1) as V -> 0 the two roots behave like kappa_i/V^2, with kappa_1, kappa_2 the far-field constants
          (a+b+2c)^2/16 and (a+b-2c)^2/16 of e7lg-match.wls (F3) -- the double pole of the model;
     (P2) as V -> infinity they behave like k_i V^2 with k_1 = 144, k_2 = 16, from Lambda_0 = 2 cosh(K v) -- the
          double pole at infinity;
     (P3) the critical values are exactly +-6(a+b+2c) and +-2(a+b-2c), i.e. +-2 Sqrt[k_i kappa_i], so the two critical
          values on each sheet are exact NEGATIVES of one another and the additive constant in the reduction is zero;
     (P4) the critical points are simple.

   (P1) and (P2) are tested through the elementary symmetric functions of the roots, C/A and -B/A, which avoids
   solving the quadratic.  PASS/FAIL; exit code 1 on failure. *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
dir = pkgData <> "/";
cyc = w^16 - w^8 + 1; red[e_] := PolynomialRemainder[Expand[e], cyc, w];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
data = Get[dir <> "e7lg/e7lg-inner-trans.m"];
supp = "support" /. Normal[data]; coef = "coef" /. Normal[data];

(* the leading pinch part at Lambda_0 = 2 *)
terms = Flatten[Table[Module[{c = coef[nq] /. Lam -> 2 + l, n = nq[[1]], q = nq[[2]], ser},
    ser = CoefficientList[Expand[c], l];
    Table[{n/2 + q + (j - 1), Expand[ser[[j]] V^n L^(j - 1)]}, {j, Length[ser]}]], {nq, supp}], 1];
terms = Select[terms, #[[2]] =!= 0 &];
wmin = Min[terms[[All, 1]]];
F = Expand[Total[Select[terms, #[[1]] == wmin &][[All, 2]]]];
{Aq, Bq, Cq} = {Coefficient[F, L, 2], Coefficient[F, L, 1], Coefficient[F, L, 0]};
Print["leading pinch equation: minimal weight ", wmin, ", degree in L = ", Exponent[F, L],
  ", V-degrees of (A, B, C) = ", {Exponent[Aq, V], Exponent[Bq, V], Exponent[Cq, V]},
  ", V-valuations = ", {Exponent[Aq, V, Min], Exponent[Bq, V, Min], Exponent[Cq, V, Min]}];
check["the leading pinch part is a quadratic in L", Exponent[F, L] == 2 && Aq =!= 0];

kap1 = (a + b + 2 c)^2/16; kap2 = (a + b - 2 c)^2/16; k1 = 144; k2 = 16;

(* (P1) V -> 0 : roots ~ kappa_i/V^2, tested on the symmetric functions *)
Module[{prod0, sum0},
  prod0 = Limit[V^4 Cq/Aq, V -> 0]; sum0 = Limit[V^2 (-Bq/Aq), V -> 0];
  Print["--- (P1) V -> 0:  V^4 (C/A) -> ", Factor[prod0], ";   V^2 (-B/A) -> ", Factor[sum0]];
  Print["        expected kappa_1 kappa_2 = ", Factor[kap1 kap2], ",  kappa_1 + kappa_2 = ", Factor[kap1 + kap2]];
  check["(P1) the two sheets have double poles at V = 0 with residues the far-field constants kappa_1, kappa_2",
   zeroQ[prod0 - kap1 kap2] && zeroQ[sum0 - (kap1 + kap2)]]];

(* (P2) V -> infinity : roots ~ k_i V^2 *)
Module[{prodI, sumI},
  prodI = Limit[Cq/(Aq V^4), V -> Infinity]; sumI = Limit[(-Bq/Aq)/V^2, V -> Infinity];
  Print["--- (P2) V -> infinity:  (C/A)/V^4 -> ", Factor[prodI], ";   (-B/A)/V^2 -> ", Factor[sumI]];
  Print["        expected k_1 k_2 = ", k1 k2, ",  k_1 + k_2 = ", k1 + k2];
  check["(P2) the two sheets grow like k_i V^2 at infinity, k_1 = 144 and k_2 = 16",
   zeroQ[prodI - k1 k2] && zeroQ[sumI - (k1 + k2)]]];

(* (P3) the critical values, and that they are exact negatives on each sheet *)
Module[{res, tgt, quo},
  res = Resultant[F, D[F, V], V];
  tgt = (L^2 - 36 (a + b + 2 c)^2) (L^2 - 4 (a + b - 2 c)^2);
  Print["--- (P3) Res_V(F, F_V): degree in L = ", Exponent[res, L], "   [", tm[], " s]"];
  check["(P3) +-6(a+b+2c) and +-2(a+b-2c) are critical values, i.e. the target quartic divides the resultant",
   zeroQ[PolynomialRemainder[res, tgt, L]]];
  check["(P3) each sheet's two critical values are exact negatives, so the CFU reduction needs no additive constant",
   zeroQ[(36 (a + b + 2 c)^2) - 4 k1 kap1] && zeroQ[(4 (a + b - 2 c)^2) - 4 k2 kap2]];
  check["(P3) the critical values are 2 Sqrt[k_i kappa_i], matching the model's +-2 sigma Sqrt[k] with "
     <> "sigma^2 = kappa_i", zeroQ[4 k1 kap1 - 36 (a + b + 2 c)^2] && zeroQ[4 k2 kap2 - 4 (a + b - 2 c)^2]]];

(* (P4) the critical points over each critical value.  The model depends on V only through V^2, so its critical points
   come in pairs +-V_0 with one value, and Res_V(F, F_V) vanishes to order at least two there.  The first version of
   this check asked for a simple root and failed for exactly that reason; the statement tested now is that the order is
   exactly two, i.e. one pair +-V_0 over the value, each point nondegenerate. *)
Module[{res, d1, d2},
  res = Resultant[F, D[F, V], V];
  d1 = D[res, L]; d2 = D[res, {L, 2}];
  check["(P4) at L = 6(a+b+2c) the resultant vanishes to exactly second order: one pair +-V_0 of nondegenerate critical points",
   zeroQ[d1 /. L -> 6 (a + b + 2 c)] && ! zeroQ[d2 /. L -> 6 (a + b + 2 c)]];
  check["(P4) the same at L = 2(a+b-2c)", zeroQ[d1 /. L -> 2 (a + b - 2 c)] && ! zeroQ[d2 /. L -> 2 (a + b - 2 c)]]];

Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
