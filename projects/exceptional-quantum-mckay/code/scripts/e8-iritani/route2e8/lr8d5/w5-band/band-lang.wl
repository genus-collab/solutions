(* band-lang.wl -- agent w5-band (E8 large radius, workflow lr8d5, stage D part 2), 18 Oct 2026.
   FOUR NEW HEADS for the monotone majorant language of d3qi-lib.wl (byte copy of LR8D4/d3-quint/d3qi-lib.wl, sha256 5401c42b...), loaded
   AFTER d3qi-lib.wl.  The library file itself is not modified: the new heads are added as MORE SPECIFIC definitions of supB0 (Mathematica
   tries supB0[om3[x_], reg_] before the generic supB0[e_, reg_] of the library).  Each head is a NON-DECREASING function on its domain
   (proofs: band-a.wls A7, exact derivative identities), and its value is bounded upward with outward rounding:
     om3[x]  = 1 - (1 - x)^(1/3)          on [0, 1]   (derivative (1/3)(1 - x)^(-2/3) > 0);   upper bound 1 - cbrtLo(1 - v)
     om3m[x] = (1 - x)^(-1/3) - 1         on [0, 1)   (derivative (1/3)(1 - x)^(-4/3) > 0);   upper bound 1/cbrtLo(1 - v) - 1
     phi3[x] = (1 - (1 - x)^(1/3))/x      on (0, 1], phi3[0] = 1/3 (om3 is convex with om3(0) = 0, so om3(x)/x is non-decreasing)
     nlr[x]  = -log(1 - x)/x              on (0, 1), nlr[0] = 1   (= sum_k x^(k-1)/k, positive coefficients)
   cbrtLo[r] = floor(r^(1/3) 10^30)/10^30 <= r^(1/3) by the exact integer cube root icbrtN of the library.
   Uses: |(1 + w)^(1/3) - 1| <= om3(|w|) (the coefficients of (1 + w)^(1/3) alternate in sign after the constant), |(1 - z)^(-1/3) - 1| <=
   om3m(|z|) (positive coefficients), |Log(1 + r)| <= nlog1m(|r|) = |r| nlr(|r|), om3(x) = x phi3(x).  A head whose argument leaves its domain
   makes the condition fail (failInv), exactly as the library's heads. *)

cbrtLo[r_] := If[r <= 0, 0, icbrtN[Floor[r rootScale^3]]/rootScale];
supB0[om3[x_], reg_] := Module[{v = supB[x, reg]}, If[! (v <= 1), failInv["supB: om3 argument > 1: ", N[v]]]; rUp[1 - cbrtLo[1 - v]]];
supB0[om3m[x_], reg_] := Module[{v = supB[x, reg], c}, If[! (v < 1), failInv["supB: om3m argument not < 1: ", N[v]]];
   c = cbrtLo[1 - v]; If[! (c > 0), failInv["supB: om3m cube root underflow"]]; rUp[1/c - 1]];
supB0[phi3[x_], reg_] := Module[{v = supB[x, reg]}, If[! (v <= 1), failInv["supB: phi3 argument > 1: ", N[v]]];
   If[v == 0, 1/3, rUp[(1 - cbrtLo[1 - v])/v]]];
supB0[nlr[x_], reg_] := Module[{v = supB[x, reg]}, If[! (v < 1), failInv["supB: nlr argument not < 1: ", N[v]]];
   If[v == 0, 1, rUp[nlog1mUp[v]/v]]];
numRules = Join[numRules, {om3[a_] :> 1 - (1 - a)^(1/3), om3m[a_] :> (1 - a)^(-1/3) - 1, phi3[a_] :> If[a == 0, 1/3, (1 - (1 - a)^(1/3))/a],
    nlr[a_] :> If[a == 0, 1, -Log[1 - a]/a]}];
