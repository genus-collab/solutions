(* e7k1x-lib.wl : common definitions for the P2 scripts (E7 = binary octahedral 2O, Part K1 over the EXACT field K = Q(zeta_8) = Q(i, sqrt2)).
   Read by e7k1x-build.wls, e7k1x-charts.wls, e7k1x-analyse.wls (Get by absolute path).  ASCII only.
   FIELD.  An element of K is stored as a polynomial in the symbol zet (zet = e^{i pi/4}) with rational coefficients and zet-degree <= 3,
   obtained by the reduction rd (zet^4 = -1).  Since zet^4 + 1 is irreducible over Q, Q[zet]/(zet^4+1) = K and the reduced polynomial is a
   canonical form: an element is zero iff its reduced form is the expression 0 (no numerical or Simplify-based zero test anywhere).
   i = zet^2, sqrt2 = zet - zet^3, 1/sqrt2 = (zet - zet^3)/2.  Inverse: extended gcd with zet^4 + 1.
   K4 FORMAT (for fast sums of matrices): a K-matrix M = M0 + M1 zet + M2 zet^2 + M3 zet^3 is stored as {M0, M1, M2, M3} (rational matrices).
   PARAMETERS.  Entries of K(t) (t a parameter of a solution family) are rational functions; zero test: the numerator, as a polynomial in
   zet and t over Q, reduces to 0 modulo zet^4 + 1 (canonical in Q[zet, t]/(zet^4 + 1) = K[t]). *)
PROJ = Global`pkgVProj;
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; T0 = AbsoluteTime[];
tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
finish[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
hardFail[msg_] := (Print["FAIL  ", msg]; Print["SOME CHECKS FAILED"]; Exit[1]);
andAll[l_] := And @@ Flatten[{l}];                                    (* And over a nested list: flatten first (13.0 pitfall) *)

(* ---------- K = Q(zet) ---------- *)
rd[e_] := Expand[Expand[e] /. Power[zet, n_Integer?(# >= 4 &)] :> (-1)^Quotient[n, 4] zet^Mod[n, 4]];
ratQ[c_] := MatchQ[c, _Integer | _Rational];
kElemQ[e_] := Module[{x = Expand[e]}, x === 0 || (PolynomialQ[x, zet] && Exponent[x, zet] <= 3 && andAll[ratQ /@ CoefficientList[x, zet]])];
finv[x_] := Module[{y = rd[x], g}, If[y === 0, Print["finv: division by zero"]; Abort[]];
   g = PolynomialExtendedGCD[y, zet^4 + 1, zet];                       (* {d, {a, b}} with a y + b (zet^4 + 1) = d, d a nonzero rational *)
   If[! ratQ[g[[1]]] || g[[1]] == 0, Print["finv: bad gcd ", g[[1]]]; Abort[]];
   rd[g[[2, 1]]/g[[1]]]];
ztR[e_] := e === 0;                                                   (* zero test for entries that are already reduced *)
ztK[e_] := rd[e] === 0;
ztT[e_] := rd[Numerator[Together[e]]] === 0;                          (* zero test in K(t) *)
nrmT[e_] := Module[{tg = Together[e]}, rd[Numerator[tg]]/rd[Denominator[tg]]];
cjK[e_] := rd[e /. zet -> -zet^3];                                    (* complex conjugation: zet -> zet^-1 = -zet^3 *)
galK[e_, k_] := rd[e /. zet -> zet^k];                                (* the Galois automorphism zet -> zet^k, k odd *)
s2K = zet - zet^3; iK = zet^2; is2K = (zet - zet^3)/2;
(* from Mathematica algebraic numbers (I, Sqrt[2], (-1)^(k/4)) to the reduced form; $Failed if the number is not visibly in K *)
toK[x_] := Module[{y, tg}, y = x /. {Power[-1, r_Rational] /; IntegerQ[4 r] :> zet^Mod[4 r, 8]} /. {Complex[a_, b_] :> a + b zet^2} /.
     {Power[2, r_Rational] /; Denominator[r] == 2 :> 2^(r - 1/2) (zet - zet^3)};
   tg = Together[y];
   If[! (PolynomialQ[Numerator[tg], zet] && PolynomialQ[Denominator[tg], zet] && andAll[ratQ /@ CoefficientList[Numerator[tg], zet]] && andAll[ratQ /@ CoefficientList[Denominator[tg], zet]]), Return[$Failed]];
   rd[rd[Numerator[tg]] finv[Denominator[tg]]]];
fromK[e_] := e /. zet -> (1 + I)/Sqrt[2];                              (* to Mathematica's algebraic numbers (for Solve) *)
toW48[e_, cyc_] := PolynomialRemainder[Expand[e /. zet -> w^6], cyc, w];   (* into Q(zeta_48) = Q(w), w = zeta_48, reduced mod Phi_48 *)

(* ---------- K4 format ---------- *)
toK4[M_] := Module[{A = Map[PadRight[CoefficientList[rd[#], zet], 4] &, M, {ArrayDepth[M]}]}, Transpose[A, RotateLeft[Range[ArrayDepth[M] + 1]]]];
fromK4[A_] := A[[1]] + zet A[[2]] + zet^2 A[[3]] + zet^3 A[[4]];
scal4[e_] := PadRight[CoefficientList[rd[e], zet], 4];
(* product of a scalar c = {c0, c1, c2, c3} with a K4 array A *)
mulS4[c_, A_] := Module[{out = ConstantArray[0 A[[1]], 4]},
   Do[If[c[[i + 1]] =!= 0, Do[Module[{k = i + j, s = 1}, If[k >= 4, k -= 4; s = -1]; out[[k + 1]] += s c[[i + 1]] A[[j + 1]]], {j, 0, 3}]], {i, 0, 3}]; out];
(* product of two K4 matrices *)
dot4[A_, B_] := Module[{out = ConstantArray[0 (A[[1]] . B[[1]]), 4]},
   Do[Module[{k = i + j, s = 1}, If[k >= 4, k -= 4; s = -1]; out[[k + 1]] += s (A[[i + 1]] . B[[j + 1]])], {i, 0, 3}, {j, 0, 3}]; out];

(* ---------- linear algebra over K and K(t) ---------- *)
rrefF[M_, zt_, inv_, nrm_] := Module[{A, nr, nc, r = 1, piv = {}, p},
   If[M === {} || M[[1]] === {}, Return[{{}, {}}]];
   A = Map[nrm, M, {2}]; {nr, nc} = Dimensions[A];
   Do[If[r > nr, Break[]];
    p = SelectFirst[Range[r, nr], ! zt[A[[#, c]]] &, Missing[]];
    If[! MissingQ[p],
     A[[{r, p}]] = A[[{p, r}]]; A[[r]] = Map[nrm, A[[r]] inv[A[[r, c]]]];
     Do[If[i != r && ! zt[A[[i, c]]], A[[i]] = Map[nrm, A[[i]] - A[[i, c]] A[[r]]]], {i, nr}];
     AppendTo[piv, c]; r++], {c, nc}];
   {A[[1 ;; Length[piv]]], piv}];
rrefK[M_] := rrefF[M, ztR, finv, rd];
rrefT[M_] := rrefF[M, ztT, 1/# &, nrmT];
rkK[M_] := If[M === {} || M[[1]] === {}, 0, Length[rrefK[M][[2]]]];
rkT[M_] := If[M === {} || M[[1]] === {}, 0, Length[rrefT[M][[2]]]];
nullK[M_] := Module[{R, piv, nc, free}, If[M === {}, Return[{}]]; {R, piv} = rrefK[M]; nc = Length[M[[1]]]; free = Complement[Range[nc], piv];
   Table[Module[{v = ConstantArray[0, nc]}, v[[f]] = 1; Do[v[[piv[[i]]]] = rd[-R[[i, f]]], {i, Length[piv]}]; v], {f, free}]];
(* trace of T (columns = images, monomial coordinates) on the T-stable row space W *)
trOn[W_, T_] := Module[{R, piv}, If[W === {}, Return[0]]; {R, piv} = rrefK[W]; If[piv === {}, 0, rd[Tr[rd[(R . Transpose[T])[[All, piv]]]]]]];

(* incremental echelon basis {rows, pivots} (each row 1 at its pivot and 0 at the pivots of the earlier rows): reduce v by the rows in order;
   returns {new basis, True} if v was independent (and adds it), {basis, False} otherwise *)
echAdd[{rows_, pivs_}, v_, zt_, nrm_, inv_] := Module[{x = Map[nrm, v], p},
   Do[If[! zt[x[[pivs[[i]]]]], x = Map[nrm, x - x[[pivs[[i]]]] rows[[i]]]], {i, Length[rows]}];
   p = SelectFirst[Range[Length[x]], ! zt[x[[#]]] &, 0];
   If[p == 0, {{rows, pivs}, False}, x = Map[nrm, x inv[x[[p]]]]; {{Append[rows, x], Append[pivs, p]}, True}]];

(* ---------- polynomials in t over K: remainder, gcd ---------- *)
polyRemK[a_, b_, t_] := Module[{r = rd[a], db = Exponent[b, t], lb = finv[Coefficient[b, t, Exponent[b, t]]], dr},
   While[r =!= 0 && (dr = Exponent[r, t]) >= db, r = rd[r - Coefficient[r, t, dr] lb t^(dr - db) b]]; r];
gcdK[a_, b_, t_] := Module[{x = rd[a], y = rd[b], r}, While[y =!= 0, r = polyRemK[x, y, t]; x = y; y = r];
   If[x === 0, 0, rd[x finv[Coefficient[x, t, Exponent[x, t]]]]]];
gcdListK[l_, t_] := Fold[gcdK[#1, #2, t] &, 0, l];
(* the degree of the map P^1 -> P^N, t -> [P_0(t) : ... : P_N(t)], P_j in K[t] not all zero: max deg P_j - deg gcd *)
mapDegK[l_, t_] := Module[{nz = DeleteCases[rd /@ l, 0], g}, If[nz === {}, Return[$Failed]]; g = gcdListK[nz, t];
   Max[Exponent[#, t] & /@ nz] - Exponent[g, t]];
(* rationalise the denominator of an element of K(t): multiply by the three Galois conjugates of the denominator (norm in Q[t]) *)
ratDen[e_] := Module[{tg = Together[e], nu, de, cj}, nu = rd[Numerator[tg]]; de = rd[Denominator[tg]];
   cj = rd[(de /. zet -> zet^3) (de /. zet -> -zet) (de /. zet -> -zet^3)]; {rd[nu cj], rd[de cj]}];
