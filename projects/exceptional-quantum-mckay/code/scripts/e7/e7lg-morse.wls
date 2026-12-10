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
(* e7lg-morse.wls : the first correction to the pinch model, and the Morse data it leaves.

   With eps = Sqrt[s], the pinch expansion of the curve runs in weights 4, 9/2, 5, ... , i.e. in powers of eps, and
   e7lg-cfu2.wls showed the weight-4 part is EXACTLY the pair of Bessel models.  On the sheet carrying {1,1'},

        L(V; eps) = L_0(V) + eps L_1(V) + O(eps^2),   L_0 = 144 V^2 + kappa_1/V^2,   kappa_1 = (a+b+2c)^2/16,

   with L_1 = -F_{9/2}(V, L_0)/(dF_4/dL)(V, L_0) by implicit differentiation.  Two questions decide what kind of
   normal-form statement is available:

   (Q1) is L_1 ODD in V?  The model is even, and its four critical points fall into two pairs sharing a critical
        value; an odd correction splits each pair at order eps, so the EXACT normal form k W^2 + sigma^2/W^2, which
        forces the pairing, would NOT survive for eps =/= 0.  That is worth knowing rather than assuming: it says the
        Bessel model is the leading-order description, not an exact normal form, and the large-rho regime must be
        handled at a SINGLE saddle.
   (Q2) do the critical points survive as nondegenerate points with analytic dependence on eps?  That is the
        hypothesis of the Morse lemma with parameters, and it needs L_0'' =/= 0 at them, which is 8k = 1152.

   PASS/FAIL; exit code 1 on failure. *)

$HistoryLength = 0; nFail = 0; check[nm_, ok_] := If[TrueQ[ok], Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
cyc = w^16 - w^8 + 1; red[e_] := PolynomialRemainder[Expand[e], cyc, w];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
data = Get[dir <> "e7lg/e7lg-inner-trans.m"];
supp = "support" /. Normal[data]; coef = "coef" /. Normal[data];
terms = Flatten[Table[Module[{c = coef[nq] /. Lam -> 2 + l, n = nq[[1]], q = nq[[2]], ser},
    ser = CoefficientList[Expand[c], l];
    Table[{n/2 + q + (j - 1), Expand[ser[[j]] V^n L^(j - 1)]}, {j, Length[ser]}]], {nq, supp}], 1];
terms = Select[terms, #[[2]] =!= 0 &];
F4 = Expand[Total[Select[terms, #[[1]] == 4 &][[All, 2]]]];
F92 = Expand[Total[Select[terms, #[[1]] == 9/2 &][[All, 2]]]];
Print["weight-4 part: degree in L = ", Exponent[F4, L], ", in V = ", Exponent[F4, V]];
Print["weight-9/2 part: degree in L = ", Exponent[F92, L], ", in V = ", Exponent[F92, V],
  ", V-valuation = ", Exponent[F92, V, Min]];
check["there is a nonzero weight-9/2 correction", F92 =!= 0];

kap = (a + b + 2 c)^2/16; k = 144;
L0 = k V^2 + kap/V^2;
check["L_0 solves the weight-4 equation on the C12 sheet", zeroQ[F4 /. L -> L0]];
L1 = Together[-(F92 /. L -> L0)/(D[F4, L] /. L -> L0)];
Print["L_1(V) = ", Short[Factor[L1], 6]];

(* (Q1) parity of the correction *)
Module[{odd, even},
  odd = zeroQ[(L1 /. V -> -V) + L1]; even = zeroQ[(L1 /. V -> -V) - L1];
  Print["--- (Q1) L_1 is ", If[odd, "ODD", If[even, "EVEN", "NEITHER"]], " in V"];
  check["(Q1) the first correction is odd in V, as it must be, since the half-integer pinch weights carry the odd "
     <> "powers of V (whether it splits the critical pairs is settled by (Q3), and it does not)", odd]];

(* (Q2) Morse data at a critical point of the pair, and the splitting of the pair's two values *)
Module[{V0, L0pp, c0, dplus, dminus},
  V0 = (kap/k)^(1/4);
  L0pp = Simplify[D[L0, {V, 2}] /. V -> V0];
  c0 = Simplify[L0 /. V -> V0];
  Print["--- (Q2) critical point V_0 = (kappa/k)^(1/4), L_0(V_0) = ", Simplify[c0], ", L_0''(V_0) = ", L0pp];
  check["(Q2) L_0''(V_0) = 8k = 1152 =/= 0, so the critical point is Morse and persists analytically in eps",
   zeroQ[L0pp - 8 k]];
  dplus = Simplify[L1 /. V -> V0]; dminus = Simplify[L1 /. V -> -V0];
  Print["      first-order shifts of the pair's two critical values: ", Short[dplus, 4], "   and   ",
    Short[dminus, 4]];
  check["(Q2) the critical values are NOT shifted at order eps: L_1 vanishes at the pair", zeroQ[dplus] && zeroQ[dminus]]];

(* (Q3) why: the correction is an infinitesimal translation *)
Module[{ratio, cc, V0i},
  ratio = Simplify[Together[L1/D[L0, V]]];
  Print["--- (Q3) L_1 / L_0' = ", ratio];
  check["(Q3) L_1 is a constant multiple of L_0', i.e. the first correction is an infinitesimal TRANSLATION "
     <> "V -> V + eps c, so the normal form survives at order eps with the parameters k and sigma unchanged",
   FreeQ[ratio, V] && ! zeroQ[ratio]];
  V0i = I (kap/k)^(1/4);
  check["(Q3) consequently L_1 vanishes at all four critical points, including the pair with L = -2 Sqrt[k kappa]",
   zeroQ[L1 /. V -> V0i] && zeroQ[L1 /. V -> -V0i]]];

Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
