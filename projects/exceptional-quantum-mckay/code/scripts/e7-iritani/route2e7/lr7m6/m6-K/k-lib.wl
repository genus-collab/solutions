(* k-lib.wl -- library of the m6-K scripts (E7 Iritani form, Part K: the Gamma-reflection reductions, the identity at the two ends,
   the framing and McKay isometries, the labelling).  ASCII only.  Read with Get by k-main.wls.
   Symbols:  hh = h = 2 nu/z;  z;  nu;  v = e^{i pi h/2}, so that q = e^{i pi h} = v^2;  w = zeta_48 (Phi_48(w) = 0);  y = zeta_24 (Phi_24(y) = 0).
   Inert heads:  gam[x] = Gamma(x),  harm[x] = H_x = psi(1+x) + EulerGamma,  ep[x] = e^{i pi x}.
   THE MECHANICAL REDUCTION (canonical forms; every rule is a classical identity, valid as an identity of meromorphic functions):
     (G1) Gamma(x) = pi / (sin(pi x) Gamma(1-x))            (reflection), used when the coefficient of hh in x is negative;
     (G2) Gamma(x) = (x-1) Gamma(x-1),  Gamma(x) = Gamma(x+1)/x   (recurrence), used to bring the constant part of x into (0, 1];
     (H1) H_x = H_{-x} + 1/x - pi cot(pi x)                  (from psi(1-y) - psi(y) = pi cot(pi y) and psi(y+1) = psi(y) + 1/y),
          used when the coefficient of hh in x is negative;
     (H2) H_x = H_{x-1} + 1/x,  H_x = H_{x+1} - 1/(x+1)     (recurrence);
   so every Gamma factor becomes gam[a + b hh] with b > 0 and 0 < a <= 1 times sines, and every H becomes harm[a + hh] with 0 < a <= 1
   plus rational and cotangent terms.  A quotient of two expressions is REDUCED when, after these rules, the canonical Gamma factors cancel,
   the coefficient of the canonical harmonic number vanishes, and the rest (sines and cotangents written with e^{i pi x}) is a rational
   function of v with coefficients in Q(zeta_48), free of pi, z, nu and h.  Zero tests: numerator reduced modulo the cyclotomic
   polynomial, denominator checked nonzero modulo it. *)
$HistoryLength = 0;
T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
finish[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
andAll[l_] := And @@ (TrueQ /@ Flatten[{l}]);
sf[x_] := ToString[N[x, 4], InputForm];
PROJ = Global`pkgVProj;
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------- cyclotomic fields ---------- *)
cyc48 = Cyclotomic[48, w]; cyc24 = Cyclotomic[24, y];
red48[p_] := PolynomialRemainder[Expand[p], cyc48, w];
red24[p_] := PolynomialRemainder[Expand[p], cyc24, y];
iToW[e_] := e /. Complex[a_, b_] :> a + b w^12;            (* i = zeta_48^12 *)
iToY[e_] := e /. Complex[a_, b_] :> a + b y^6;             (* i = zeta_24^6 *)
zero48[e_] := Module[{t = Together[iToW[e]]}, If[t === 0, True, red48[Numerator[t]] === 0 && red48[Denominator[t]] =!= 0]];
zero24[e_] := Module[{t = Together[iToY[e]]}, If[t === 0, True, red24[Numerator[t]] === 0 && red24[Denominator[t]] =!= 0]];
nz24[e_] := Module[{t = Together[iToY[e]]}, t =!= 0 && red24[Numerator[t]] =!= 0 && red24[Denominator[t]] =!= 0];     (* certified nonzero *)
gal24[e_, a_] := iToY[e] /. y -> y^a;                        (* the automorphism zeta_24 -> zeta_24^a, a in (Z/24)^x *)
units24 = {1, 5, 7, 11, 13, 17, 19, 23};
(* sqrt2 and i in Q(zeta_24): sqrt2 = zeta_8 + zeta_8^-1 = y^3 + y^21 = y + y^3 - y^5 mod Phi_24 *)
s2Y = y + y^3 - y^5;
toY[e_] := Module[{t = e /. Power[2, r_Rational] /; Denominator[r] == 2 :> 2^(r - 1/2) s2Y}, iToY[t]];
(* elements of Q(zeta_48) whose w-exponents are all even lie in Q(zeta_24): w^(2j) -> y^j *)
wToY[e_] := Module[{t = Expand[e] /. Power[w, n_Integer] :> If[EvenQ[n], y^(n/2), wOdd[n]]}, If[! FreeQ[t, w | wOdd], $Failed, t]];

(* ---------- the mechanical reduction ---------- *)
linParts[x_] := Module[{e = Expand[x], a, b}, b = Coefficient[e, hh, 1]; a = Coefficient[e, hh, 0];
   If[Expand[e - a - b hh] =!= 0 || ! MatchQ[a, _Integer | _Rational] || ! MatchQ[b, _Integer | _Rational], $Failed, {a, b}]];
sinE[x_] := (ep[Expand[x]] - ep[Expand[-x]])/(2 I);
cotE[x_] := I (ep[Expand[x]] + ep[Expand[-x]])/(ep[Expand[x]] - ep[Expand[-x]]);
canonGam[x_] := Module[{ab = linParts[x], a, b},
   If[ab === $Failed, Throw[{False, $Failed, "Gamma argument not of the form a + b h: " <> ToString[x, InputForm]}, "red"]];
   {a, b} = ab;
   Which[b == 0, Throw[{False, $Failed, "Gamma argument independent of h: " <> ToString[x, InputForm]}, "red"],
    b < 0, Pi/(sinE[x] canonGam[1 - x]),
    a > 1, (x - 1) canonGam[x - 1],
    a <= 0, canonGam[x + 1]/x,
    True, gam[Expand[x]]]];
canonHarm[x_] := Module[{ab = linParts[x], a, b},
   If[ab === $Failed, Throw[{False, $Failed, "H argument not of the form a + b h: " <> ToString[x, InputForm]}, "red"]];
   {a, b} = ab;
   Which[b == 0, Throw[{False, $Failed, "H argument independent of h"}, "red"],
    b < 0, canonHarm[-x] + 1/x - Pi cotE[x],
    a > 1, canonHarm[x - 1] + 1/x,
    a <= 0, canonHarm[x + 1] - 1/(x + 1),
    True, harm[Expand[x]]]];
epW[x_] := Module[{ab = linParts[x]},
   If[ab === $Failed, Throw[{False, $Failed, "exponential argument not of the form a + b h: " <> ToString[x, InputForm]}, "red"]];
   If[! IntegerQ[24 ab[[1]]] || ! IntegerQ[2 ab[[2]]], Throw[{False, $Failed, "exponential outside zeta_48^Z v^Z: " <> ToString[x, InputForm]}, "red"]];
   w^Mod[24 ab[[1]], 48] v^(2 ab[[2]])];
convWV[e_] := iToW[e /. ep[x_] :> epW[x]];
canonAll[e_] := e /. {gam[x_] :> canonGam[x], harm[x_] :> canonHarm[x]};
(* reduceRatio[expr, fac]: {True, R} with expr/fac = R(v) in Q(zeta_48)(v) after the rules, or {False, value-or-$Failed, reason} *)
reduceRatio[expr_, fac_] := Catch[Module[{e, f, hs, c1, c0, r1, r0, e2},
    e = canonAll[expr]; f = canonAll[fac];
    hs = Union[Cases[{e, f}, harm[_], Infinity]];
    If[Length[hs] > 1, Throw[{False, $Failed, "more than one canonical harmonic number: " <> ToString[hs, InputForm]}, "red"]];
    If[! FreeQ[f, harm], Throw[{False, $Failed, "harmonic number in the factor"}, "red"]];
    e = e/f;
    If[hs === {}, c1 = 0; c0 = e,
     e2 = e /. hs[[1]] -> HHsym;
     If[Together[D[e2, {HHsym, 2}]] =!= 0, Throw[{False, $Failed, "not linear in the harmonic number"}, "red"]];
     c1 = D[e2, HHsym]; c0 = e2 /. HHsym -> 0];
    r1 = convWV[c1];
    If[! zero48[r1], Throw[{False, $Failed, "the harmonic numbers do not cancel"}, "red"]];
    r0 = Together[convWV[c0]];
    If[! FreeQ[r0, gam | harm | ep | Pi | z | hh | nu], Throw[{False, r0, "not reduced: Gamma, H, pi, z or h remain"}, "red"]];
    {True, r0, "ok"}], "red"];
(* numerical evaluation of the inert forms at nu = 1, z = 2/h0 *)
numAt[e_, h0_, prec_] := N[(e /. {gam -> Gamma, harm -> HarmonicNumber}) /. ep[x_] :> Exp[I Pi x] /. {hh -> h0, z -> 2/h0, nu -> 1}, prec];
flipZ[e_] := e /. {hh -> -hh, z -> -z};       (* z -> -z at fixed nu: h -> -h *)
