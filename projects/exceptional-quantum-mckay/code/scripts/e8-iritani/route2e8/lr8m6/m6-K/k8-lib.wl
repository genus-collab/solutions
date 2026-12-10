(* k8-lib.wl -- library of the m6-K scripts (E8 = 2I, Iritani form, workflow 6, Part K: the Gamma-reflection reductions, the identity at
   the two ends, determinants and exceptional sets, the framing and McKay isometries, the labelling, K0).  ASCII only.  Read with Get.
   Symbols:  hh = h = 2 nu/z;  z;  nu;  v = e^{i pi h/2}, so that q = e^{i pi h} = v^2;
             w = zeta_120 (Phi_120(w) = 0);  y = zeta_60 (Phi_60(y) = 0), embedded by y -> w^2;
             the radical representation of Q(sqrt5, i): s5 (s5^2 = 5), ii (ii^2 = -1).
   Inert heads:  gam[x] = Gamma(x),  harm[x] = H_x = psi(1+x) + EulerGamma,  ep[x] = e^{i pi x}.
   THE MECHANICAL REDUCTION (canonical forms; every rule is a classical identity of meromorphic functions):
     (G1) Gamma(x) = pi / (sin(pi x) Gamma(1-x))            (reflection), used when the coefficient of hh in x is negative;
     (G2) Gamma(x) = (x-1) Gamma(x-1),  Gamma(x) = Gamma(x+1)/x   (recurrence), used to bring the constant part of x into (0, 1];
     (H1) H_x = H_{-x} + 1/x - pi cot(pi x)                  (from psi(1-y) - psi(y) = pi cot(pi y) and psi(y+1) = psi(y) + 1/y),
          used when the coefficient of hh in x is negative;
     (H2) H_x = H_{x-1} + 1/x,  H_x = H_{x+1} - 1/(x+1)     (recurrence);
   so every Gamma factor becomes gam[a + b hh] with b > 0 and 0 < a <= 1 times sines, and every H becomes harm[a + b hh] with b > 0 and
   0 < a <= 1 plus rational and cotangent terms.  A quotient of two expressions is REDUCED when, after these rules, the canonical Gamma
   factors cancel, the coefficient of the canonical harmonic number vanishes (certified zero), and the rest (sines and cotangents written
   with e^{i pi x}) is a rational function of v with coefficients in Q(zeta_120), free of pi, z, nu and h.  A part that does not reduce is
   REFUSED (returned with its reason), never dropped.
   Zero tests: numerator reduced modulo the cyclotomic polynomial (or modulo s5^2 - 5, ii^2 + 1), denominator checked nonzero.
   A CERTIFIED NONZERO: numerator and denominator both nonzero after the reduction. *)
$HistoryLength = 0;
T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nChk = 0; nChkFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nChk++, nChkFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
allOK[] := nChkFail == 0 && nCtrlSeen == nCtrl;
finish[] := (section["SUMMARY"];
   Print["  PASS lines: ", nChk + nCtrlSeen, " = ", nChk, " checks + ", nCtrlSeen, " controls;  FAIL lines: ", nChkFail + (nCtrl - nCtrlSeen),
     " (checks failed: ", nChkFail, ", controls not detected: ", nCtrl - nCtrlSeen, ");  controls detected: ", nCtrlSeen, " of ", nCtrl,
     ";  run time ", Round[AbsoluteTime[] - T0, 0.1], " s;  MaxMemoryUsed ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[allOK[], Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
andAll[l_] := And @@ (TrueQ /@ Flatten[{l}]);
sf[x_] := ToString[N[x, 4], InputForm];
PROJ = Global`pkgVProj;
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------- input binding: every input bound by its full sha256 and checked at the start ---------- *)
(* bindInputs[{{key, path, expectedSha}, ...}]: prints and checks every hash; returns the association key -> {path, sha} *)
bindInputs[lst_] := Module[{res = {}, ok = True, hsh},
   Do[hsh = If[Global`pkgFileExistsQ[e[[2]]], sha[e[[2]]], "MISSING"];
     Print["  ", e[[1]], ": ", e[[2]], "   sha256 ", hsh, If[hsh === e[[3]], "  (as bound)", "  MISMATCH: expected " <> e[[3]]]];
     If[hsh =!= e[[3]], ok = False]; AppendTo[res, e[[1]] -> {e[[2]], hsh}], {e, lst}];
   chk["every input file exists and has the sha256 to which it is bound (" <> ToString[Length[lst]] <> " files)", ok];
   ctrl["the binding test is not vacuous: the file " <> lst[[1, 1]] <> " does not have the sha256 bound to " <> lst[[2, 1]],
     sha[lst[[1, 2]]] =!= lst[[2, 3]]];
   Association[res]];

(* ---------- fields ---------- *)
cycW = Cyclotomic[120, w]; cycY = Cyclotomic[60, y];
redW[p_] := PolynomialRemainder[Expand[p], cycW, w];
redY[p_] := PolynomialRemainder[Expand[p], cycY, y];
iToW[e_] := e /. Complex[a_, b_] :> a + b w^30;            (* i = zeta_120^30 *)
iToY[e_] := e /. Complex[a_, b_] :> a + b y^15;            (* i = zeta_60^15 *)
zeroW[e_] := Module[{t = Together[iToW[e]]}, If[t === 0, True, redW[Numerator[t]] === 0 && redW[Denominator[t]] =!= 0]];
zeroY[e_] := Module[{t = Together[iToY[e]]}, If[t === 0, True, redY[Numerator[t]] === 0 && redY[Denominator[t]] =!= 0]];
nzW[e_] := Module[{t = Together[iToW[e]]}, t =!= 0 && redW[Numerator[t]] =!= 0 && redW[Denominator[t]] =!= 0];
nzY[e_] := Module[{t = Together[iToY[e]]}, t =!= 0 && redY[Numerator[t]] =!= 0 && redY[Denominator[t]] =!= 0];
galY[e_, a_] := iToY[e] /. y -> y^a;                        (* the automorphism zeta_60 -> zeta_60^a, a in (Z/60)^x *)
(* a CERTIFIED NONZERO of a rational function of q over Q(zeta_60) by EXACT evaluation at a rational point q0 where it is defined:
   f(q0) != 0 (exact, reduced mod Phi_60) implies f != 0; a pole at q0 makes the test return False (never a false certificate) *)
nzAtQ[e_, q0_] := Module[{val = Quiet[Together[iToY[e /. q -> q0]]]},
   FreeQ[val, ComplexInfinity | Indeterminate | DirectedInfinity | Overflow | q] && val =!= 0 && redY[Numerator[val]] =!= 0 && redY[Denominator[val]] =!= 0];
nzAtV[e_, v0_] := Module[{val = Quiet[Together[iToW[e /. v -> v0]]]},
   FreeQ[val, ComplexInfinity | Indeterminate | DirectedInfinity | Overflow | v] && val =!= 0 && redW[Numerator[val]] =!= 0 && redW[Denominator[val]] =!= 0];
units60 = Select[Range[59], CoprimeQ[#, 60] &];
fixS5 = Select[units60, MemberQ[{1, 4}, Mod[#, 5]] &];       (* the subgroup fixing sqrt5 (Legendre symbol (a/5) = 1) *)
fixI = Select[units60, Mod[#, 4] == 1 &];                   (* the subgroup fixing i = zeta_60^15 *)
(* sqrt5 in the cyclotomic fields (checked in the scripts): sqrt5 = 1 + 2 (zeta_5 + zeta_5^-1), zeta_5 = zeta_60^12 = zeta_120^24 *)
s5Y = redY[1 + 2 (y^12 + y^48)];
s5W = redW[1 + 2 (w^24 + w^96)];
toY[e_] := Module[{t = e /. Power[5, r_Rational] /; Denominator[r] == 2 :> 5^(r - 1/2) s5Y}, iToY[t]];
toW[e_] := Module[{t = e /. Power[5, r_Rational] /; Denominator[r] == 2 :> 5^(r - 1/2) s5W}, iToW[t]];
(* the radical representation Q(sqrt5, i) = Q[s5, ii]/(s5^2 - 5, ii^2 + 1) *)
toS[e_] := (e /. Power[5, r_Rational] /; Denominator[r] == 2 :> 5^(r - 1/2) s5) /. Complex[a_, b_] :> a + b ii;
redS[p_] := Expand[Expand[p] /. {Power[s5, n_Integer] /; n >= 2 :> 5^Quotient[n, 2] s5^Mod[n, 2], Power[ii, n_Integer] /; n >= 2 :> (-1)^Quotient[n, 2] ii^Mod[n, 2]}];
redSfull[p_] := FixedPoint[redS, p];
zeroS[e_] := Module[{t = Together[toS[e]]}, If[t === 0, True, redSfull[Numerator[t]] === 0 && redSfull[Denominator[t]] =!= 0]];
nzS[e_] := Module[{t = Together[toS[e]]}, t =!= 0 && redSfull[Numerator[t]] =!= 0 && redSfull[Denominator[t]] =!= 0];
(* elements of Q(zeta_120) whose w-exponents are all even lie in Q(zeta_60): w^(2j) -> y^j *)
wToY[e_] := Module[{t = Expand[redW[e]] /. Power[w, n_Integer] :> If[EvenQ[n], y^(n/2), wOdd[n]]}, t = t /. w -> wOdd[1]; If[! FreeQ[t, wOdd], $Failed, t]];
yToW[e_] := e /. y -> w^2;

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
   If[! IntegerQ[60 ab[[1]]] || ! IntegerQ[2 ab[[2]]], Throw[{False, $Failed, "exponential outside zeta_120^Z v^Z: " <> ToString[x, InputForm]}, "red"]];
   w^Mod[60 ab[[1]], 120] v^(2 ab[[2]])];
convWV[e_] := iToW[e /. ep[x_] :> epW[x]];
canonAll[e_] := e /. {gam[x_] :> canonGam[x], harm[x_] :> canonHarm[x]};
(* reduceRatio[expr, fac]: {True, R, "ok"} with expr/fac = R(v) in Q(zeta_120)(v) after the rules, or {False, value-or-$Failed, reason} *)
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
    If[! FreeQ[r1, gam | harm | ep | Pi | z | hh | nu], Throw[{False, $Failed, "the coefficient of the harmonic number is not reduced"}, "red"]];
    If[! zeroW[r1], Throw[{False, $Failed, "the harmonic numbers do not cancel"}, "red"]];
    r0 = Together[convWV[c0]];
    If[! FreeQ[r0, gam | harm | ep | Pi | z | hh | nu], Throw[{False, r0, "not reduced: Gamma, H, pi, z or h remain"}, "red"]];
    {True, r0, "ok"}], "red"];
(* numerical evaluation of the inert forms at nu = 1, z = 2/h0 *)
numAt[e_, h0_, prec_] := N[(e /. {gam -> Gamma, harm -> HarmonicNumber}) /. ep[x_] :> Exp[I Pi x] /. {hh -> h0, z -> 2/h0, nu -> 1}, prec];
flipZ[e_] := e /. {hh -> -hh, z -> -z};       (* z -> -z at fixed nu: h -> -h, q -> 1/q *)
relErrRows[a_, b_] := Max[Table[Max[Abs[a[[i]] - b[[i]]]]/Max[Abs[a[[i]]]], {i, Length[a]}]];     (* relative to the scale of each row *)
relErr[a_, b_] := Max[Abs[Flatten[{a - b}]]]/Max[Abs[Flatten[{a}]]];
laurentZ[e_] := Module[{tt = Together[e]}, PolynomialQ[Numerator[tt], q] && MatchQ[Denominator[tt], 1 | q | q^_Integer] && And @@ (IntegerQ /@ CoefficientList[Numerator[tt], q])];
(* fail-closed writing of a data file of record: <name>.m only if every check passed and every control was detected, else <name>.FAILED.m *)
writeRecord[dir_, name_, data_] := Module[{good = dir <> "/" <> name <> ".m", bad = dir <> "/" <> name <> ".FAILED.m"},
   If[allOK[], Global`pkgPut[data, good]; Print["  written ", good, tm[]]; good, Global`pkgPut[data, bad]; Print["  NOT written (a check failed): ", good, "; wrote ", bad]; bad]];
