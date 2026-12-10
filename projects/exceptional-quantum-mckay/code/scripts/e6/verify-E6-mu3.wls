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
(* ::Package:: *)

(* ==========================================================================
   verify-E6-mu3.wls   proof of  dQ/dY_3 = -mu^3 Q^[1]  as an identity of polynomials in (mu, Y_1..Y_6)

   Q(mu) = prod_{omega in W(omega_1)} (e^{<omega,X>} - mu) = sum_j (-mu)^j e_{27-j},  e_m = m-th elementary symmetric
   function of the 27 values; Y_i = orbit sums of the fundamental weights (eq:E6Q); Q^[1] = the polynomial of rmk:E6curve.

   The argument.
   (1) Degree bound.  With f(lambda) := <lambda, rho^vee> (the sum of the simple-root coordinates), every W-invariant
       Laurent polynomial whose weights satisfy f <= B lies in span{ Y^a : sum_i a_i f(omega_i) <= B }: an orbit sum
       M_lambda of a dominant lambda = sum a_i omega_i equals Y^a minus orbit sums M_mu of dominant mu < lambda, and
       f(mu) < f(lambda) because f(alpha_i) = 1 (induction on dominance).  The weights of e_m are sums of m distinct
       weights of W(omega_1), so f <= B_m := the sum of the m largest values of f on W(omega_1).
   (2) Unisolvence.  At rational torus points the evaluation matrix of that monomial basis has full column rank modulo a
       prime p, hence over Q; so a polynomial in the span is determined by its values at these points.
   (3) The candidate e_m(Y) (m <= 13), found modulo p and lifted to integers, agrees EXACTLY with e_m at all points, hence
       is e_m.  For m >= 14, e_m(Y) = e_{27-m}(Ybar): the 27 values have product 1, and -W(omega_i) = W(omega_{i*}).
   (4) The identity is then checked as an exact polynomial identity, together with the consequence
       Q(Y_3 -> Y_3 - Lambda) = Q + Lambda mu^3 Q^[1] + Lambda^2 mu^9 (mu^3 - 1)^3.
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm], InputForm]]]]];
E6DIR = pkgData <> "/e6";
Print["verify-E6-mu3.wls   ", DateString[]];

(* ============================== S1 ============================== *)
section["S1  weights, heights, the involution"];
Cart = "Cart" /. Get[E6DIR <> "/e6-group-data.m"];
refl[i_][v_] := v - (Cart . v)[[i]] UnitVector[6, i];
orbit[v0_] := FixedPoint[Union[#, Flatten[Table[refl[i] /@ #, {i, 6}], 1]] &, {v0}];
fw = Inverse[Cart]; orbs = orbit /@ fw; W1 = orbs[[1]];
ht[c_] := Total[c]; fdeg = ht /@ fw;
Ys = {Y1, Y2, Y3, Y4, Y5, Y6};
istar = Table[First[Select[Range[6], Sort[-orbs[[i]]] === Sort[orbs[[#]]] &]], {i, 6}];
Ybar = Ys[[istar]];
chk["orbit sizes (27, 216, 720, 216, 27, 72); the weights of W(omega_1) sum to 0", (Length /@ orbs) == {27, 216, 720, 216, 27, 72} && Total[W1] == {0, 0, 0, 0, 0, 0}];
chk["heights of the fundamental weights f(omega_i) = (8, 15, 21, 15, 8, 11), all positive; f(alpha_i) = 1", fdeg == {8, 15, 21, 15, 8, 11} && (ht /@ IdentityMatrix[6]) == ConstantArray[1, 6]];
chk["-W(omega_i) = W(omega_{i*}) with i* = (5, 4, 3, 2, 1, 6), so Y(-X) = Ybar(X), Ybar = (Y5, Y4, Y3, Y2, Y1, Y6)", istar == {5, 4, 3, 2, 1, 6}];
hs = Sort[ht /@ W1, Greater]; Bm[m_] := Total[Take[hs, m]];
Print["  heights on W(omega_1), decreasing: ", hs];
gen[i_, rem_] := If[i > 6, {{}}, Flatten[Table[Prepend[#, k] & /@ gen[i + 1, rem - k fdeg[[i]]], {k, 0, Floor[rem/fdeg[[i]]]}], 1]];
basis = Table[gen[1, Bm[m]], {m, 0, 13}];
Print["  degree bounds B_m (m = 0..13): ", Bm /@ Range[0, 13], ";  basis sizes: ", Length /@ basis];

(* ============================== S2 ============================== *)
section["S2  e_m(Y) for m <= 13 from exact evaluations, with certified unisolvence"];
SeedRandom[20260915];
vals = {2, 3, 1/2, 1/3, 3/2, 2/3, 5/2, 2/5, 4/3, 3/4, -2, -1/2, -3, 5, 1/5, 5/3, 3/5, 7/2, 2/7, -3/2, 7/3, -4/3};
npts = Max[Length /@ basis] + 40;
pts = RandomChoice[vals, {npts + 5, 6}];
evalPoint[s_] := Module[{mono, xs},
   mono[c_] := Times @@ (s^(Cart . c));
   xs = mono /@ W1;
   {Table[Total[mono /@ orbs[[i]]], {i, 6}], CoefficientList[Expand[Times @@ (1 + tt xs)], tt], xs}];
evs = evalPoint /@ pts;
Print["  ", Length[evs], " rational torus points evaluated"];
pr = NextPrime[10^18];
toMod[r_] := Mod[Numerator[r] PowerMod[Denominator[r], -1, pr], pr];
sym[x_] := If[x > pr/2, x - pr, x];
Esym = <||>; okAll = True; rankInfo = {};
Do[Module[{bas = basis[[m + 1]], V, rhs, Vp, rk, sol, cand, exactOK},
   V = Table[Times @@ (evs[[p, 1]]^a), {p, npts}, {a, bas}];
   rhs = Table[evs[[p, 2, m + 1]], {p, npts}];
   Vp = Map[toMod, V, {2}];
   rk = MatrixRank[Vp, Modulus -> pr];
   sol = LinearSolve[Vp, toMod /@ rhs, Modulus -> pr];
   cand = sym /@ sol;
   exactOK = (V . cand) === rhs;
   AppendTo[rankInfo, {m, Length[bas], rk, exactOK}];
   If[rk =!= Length[bas] || ! exactOK, okAll = False];
   Esym[m] = Expand[cand . (Times @@ (Ys^#) & /@ bas)]], {m, 0, 13}];
Print["  {m, basis size, rank mod p, exact agreement at all ", npts, " points}: ", rankInfo];
chk["for every m <= 13 the evaluation matrix has full column rank modulo p (so over Q) and the integer candidate agrees exactly with e_m at every point; hence the candidate IS e_m(Y)", okAll];
chk["sanity: e_0 = 1, e_1 = Y1 (the 27 is minuscule), and Y3 first occurs in e_3", Esym[0] === 1 && Esym[1] === Y1 && FreeQ[{Esym[1], Esym[2]}, Y3] && ! FreeQ[Esym[3], Y3]];
Print["  e_2 = ", Esym[2], ";  e_3 = ", Esym[3]];

(* ============================== S3 ============================== *)
section["S3  Q(mu; Y) in full, and an independent check at fresh points"];
Efull[n_] := If[n <= 13, Esym[n], Expand[Esym[27 - n] /. Thread[Ys -> Ybar]]];
Qsym = Expand[Sum[(-mu)^j Efull[27 - j], {j, 0, 27}]];
Print["  Q as a polynomial: ", Length[MonomialList[Qsym]], " monomials; degree in Y3: ", Exponent[Qsym, Y3]];
fresh = evs[[npts + 1 ;; npts + 5]];
chk["at 5 fresh torus points (not used in S2) Q(mu; Y(s)) equals prod (x_omega - mu) exactly, as polynomials in mu (this also tests the rule e_m = e_{27-m}(Ybar))",
  AllTrue[fresh, Expand[(Qsym /. Thread[Ys -> #[[1]]]) - Times @@ (#[[3]] - mu)] === 0 &]];
Qwrong = Expand[Sum[(-mu)^j If[27 - j <= 13, Esym[27 - j], Esym[j]], {j, 0, 27}]];
chk["CONTROL: with e_m = e_{27-m}(Y) (no bar) the fresh-point check fails", ! AllTrue[fresh, Expand[(Qwrong /. Thread[Ys -> #[[1]]]) - Times @@ (#[[3]] - mu)] === 0 &]];

(* ============================== S4 ============================== *)
section["S4  the identity dQ/dY_3 = -mu^3 Q^[1]"];
c0to10 = {1, 0, -2 Y1, 3 Y6 + 20, Y1^2 - 2 Y2 - 13 Y5, -(Y1 Y6 + 9 Y1 + Y4), 2 Y3 + 12 Y1 Y5 - 21 Y6 - 150,
   5 Y2 - 10 Y1^2 - Y1 Y4 + 24 Y5 - Y5 Y6, Y1^2 Y5 + 3 Y1 Y6 + 26 Y1 - 13 Y5^2 + Y4 - 2 Y2 Y5,
   6 Y1 Y5 - Y1^3 + 3 Y1 Y2 - 6 Y3 + 3 Y4 Y5 + 48 Y6 + 343, 4 Y5 - 4 Y1^2 - 2 Y1 Y5^2 - Y1 Y4 - 3 Y2 + 3 Y5 Y6};   (* as printed in rmk:E6curve *)
cc[k_] := If[k <= 10, c0to10[[k + 1]], Expand[-(c0to10[[21 - k + 1]] /. Thread[Ys -> Ybar])]];
Q1 = Sum[cc[k] mu^k, {k, 0, 21}];
q1cScripts = {1, 0, -2 Y1, 3 Y6 + 20, Y1^2 - 2 Y2 - 13 Y5, -(Y6 Y1 + 9 Y1 + Y4), 2 Y3 + 12 Y1 Y5 - 21 Y6 - 150,
   5 Y2 - 10 Y1^2 - Y4 Y1 + 24 Y5 - Y5 Y6, Y5 Y1^2 + 3 Y6 Y1 + 26 Y1 - 13 Y5^2 + Y4 - 2 Y2 Y5,
   6 Y5 Y1 - Y1^3 + 3 Y2 Y1 - 6 Y3 + 3 Y4 Y5 + 48 Y6 + 343, 4 Y5 - 4 Y1^2 - 2 Y5^2 Y1 - Y4 Y1 - 3 Y2 + 3 Y5 Y6,
   2 Y5 Y1^2 - 3 Y6 Y1 - 4 Y1 + 4 Y5^2 + 3 Y4 + Y2 Y5, Y5^3 - 6 Y1 Y5 - 3 Y4 Y5 - 3 Y1 Y2 + 6 Y3 - 48 Y6 - 343,
   13 Y1^2 - Y5^2 Y1 + 2 Y4 Y1 - Y2 - 26 Y5 - 3 Y5 Y6, 10 Y5^2 + Y2 Y5 - 24 Y1 - 5 Y4 + Y1 Y6, -2 Y3 - 12 Y1 Y5 + 21 Y6 + 150,
   Y2 + 9 Y5 + Y5 Y6, -Y5^2 + 13 Y1 + 2 Y4, -3 Y6 - 20, 2 Y5, 0, -1};
chk["the polynomial Q^[1] of rmk:E6curve (c_0..c_10 and c_{21-k}(Y) = -c_k(Ybar)) coincides with the one used in the e6lg scripts", Expand[Q1 - Sum[q1cScripts[[k + 1]] mu^k, {k, 0, 21}]] === 0];
chk["THE IDENTITY: dQ/dY_3 + mu^3 Q^[1] = 0 as a polynomial in (mu, Y1, ..., Y6)", Expand[D[Qsym, Y3] + mu^3 Q1] === 0];
chk["Q is quadratic in Y3 with d^2Q/dY_3^2 = 2 mu^9 (mu^3 - 1)^3", Exponent[Qsym, Y3] == 2 && Expand[D[Qsym, {Y3, 2}] - 2 mu^9 (mu^3 - 1)^3] === 0];
chk["CONSEQUENCE: Q(Y3 -> Y3 - Lambda) = Q + Lambda mu^3 Q^[1] + Lambda^2 mu^9 (mu^3 - 1)^3, i.e. the curve eq:E6P is the shifted curve",
  Expand[(Qsym /. Y3 -> Y3 - Lam) - (Qsym + Lam mu^3 Q1 + Lam^2 mu^9 (mu^3 - 1)^3)] === 0];
chk["cross-check with lem:E6OP: at Y = (0,0,-6,0,0,-8), Q = (1-mu^3)^3 (1+mu^6)(1+mu^12) and Q^[1] = (1-mu^3)^5 (1+mu^3+mu^6)",
  With[{s0 = Thread[Ys -> {0, 0, -6, 0, 0, -8}]}, Expand[(Qsym /. s0) - (1 - mu^3)^3 (1 + mu^6) (1 + mu^12)] === 0 &&
    Expand[(Q1 /. s0) - (1 - mu^3)^5 (1 + mu^3 + mu^6)] === 0]];
chk["CONTROL: the expansion printed in the reference (no factor mu^3): dQ/dY_3 + Q^[1] != 0", Expand[D[Qsym, Y3] + Q1] =!= 0];
chk["CONTROL: with c_6 perturbed (2 Y3 -> 3 Y3) the identity fails", Expand[D[Qsym, Y3] + mu^3 (Q1 + Y3 mu^6)] =!= 0];
chk["CONTROL: with the degree bound B_6 - 1 the exact evaluation fit for e_6 fails (the bound is needed)",
  Module[{bas = gen[1, Bm[6] - 1], V, rhs, Vp, sol, cand},
   V = Table[Times @@ (evs[[p, 1]]^a), {p, npts}, {a, bas}]; rhs = Table[evs[[p, 2, 7]], {p, npts}];
   Vp = Map[toMod, V, {2}]; sol = Quiet[LinearSolve[Vp, toMod /@ rhs, Modulus -> pr]];
   If[Head[sol] === LinearSolve || ! VectorQ[sol], True, cand = sym /@ sol; (V . cand) =!= rhs]]];

section["SUMMARY"];
Put[<|"Q" -> Qsym, "Q1" -> Q1, "e" -> Table[Esym[m], {m, 0, 13}]|>, pkgOut <> "/e6-Q-in-Y.m"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Print["  messages: ", Length[$msgLog], " ", StringTake[ToString[DeleteDuplicates[$msgLog]], UpTo[400]]];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
