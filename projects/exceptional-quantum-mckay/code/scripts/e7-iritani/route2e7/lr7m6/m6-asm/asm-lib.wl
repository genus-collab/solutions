(* asm-lib.wl -- agent m6-asm (E7 Iritani form, workflow 6: the assembly of the main theorem), 8 Oct 2026.
   Shared definitions of asm-a.wls and asm-b.wls: the check framework, file hashes, the audit of final logs, the conversion of the
   input data to common symbols, and an exact reducer.  ASCII only.  Nothing here writes a file.

   SYMBOLS.  hh = hbar = 2 nu/z; nu = the equivariant parameter, kept symbolic; z is always replaced by 2 nu/hh; q = e^{i pi hh}
   (an independent symbol); zt = zeta_8 = e^{i pi/4}, with zt^4 = -1, i = zt^2, sqrt2 = zt - zt^3.

   THE REDUCER (redFull).  For an entry X that should be N times a rational function of q (N = F = pi^2/(z Gamma(-hbar)), or c(z),
   or F^8), it multiplies X by 1/N, expands, groups the terms by their special part (the product of the Gamma, harmonic-number and
   trigonometric factors), and applies to each special part only instances of the exact identities
     (G)  Gamma(u) Gamma(s - u) = (pi/sin(pi u)) (1 - u)_{s-1}, s an integer, (x)_n the rising factorial and (x)_{-n} = 1/(x - n)_n
          (reflection DLMF 5.5.3 with the recurrence 5.5.1);
     (H)  H_x = H_{x-1} + 1/x and H_{-v} = H_v - 1/v + pi cot(pi v), where H_x := psi(1 + x) + gamma (DLMF 5.5.2, 5.5.4);
     (T)  sin A sin B = (cos(A - B) - cos(A + B))/2, and e^{i pi (a + b hh)} = zt^{4a} q^b for integers b and 4a.
   Every Gamma factor of a special part must pair off under (G), otherwise the part is REFUSED and the reduction fails; harmonic
   numbers are brought to the arguments b hh (b > 0) under (H), and their coefficients must vanish; trigonometric factors with
   half-integer hh-coefficient must pair off under (T).  The result must be a rational function of q with coefficients in
   Q(zeta_8), free of hh, nu, pi; zero tests reduce the numerator modulo Phi_8(zt) = zt^4 + 1 with the denominator nonzero. *)

$HistoryLength = 0;
asmProj = Global`pkgVProj;
asmE7M6 = (Global`pkgVSP <> "/e7lr6");
asmRoute = asmProj <> "/work/route2e7";

(* ---------------- checks: one PASS or FAIL line each; a control is a false claim that must be refuted ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
note[x__] := Print["      ", x];
T0asm = AbsoluteTime[];
tmA[] := "   [" <> ToString[Round[AbsoluteTime[] - T0asm, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmA[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed (controls included), ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl,
    " detected;  run time ", Round[AbsoluteTime[] - T0asm, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- hashes and the audit of final logs ----------------
   A log passes iff its last non-empty line is exactly ALL CHECKS PASSED, no line starts with FAIL, and the text does not contain
   SOME CHECKS FAILED (the convention of every script of the chain; ident-lib.wl of w5-ident uses the same rule). *)
asmHash[f_String] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
asmLogLines[f_String] := StringTrim[#, "\r"] & /@ StringSplit[Global`pkgImport[f, "Text"], "\n"];
asmLogOK[f_String] := Module[{ls, ne},
   If[! Global`pkgFileExistsQ[f], Return[False, Module]];
   ls = asmLogLines[f]; ne = Select[ls, StringTrim[#] =!= "" &];
   ne =!= {} && StringTrim[Last[ne]] === "ALL CHECKS PASSED" && ! AnyTrue[ls, StringStartsQ[#, "FAIL"] &] &&
    ! StringContainsQ[StringJoin[Riffle[ls, "\n"]], "SOME CHECKS FAILED"]];
asmLogSummary[f_String] := Module[{ls = asmLogLines[f], c},
   c = Select[ls, StringContainsQ[#, "passed"] && StringContainsQ[#, "failed"] &];
   If[c === {}, "(no summary line)", StringTrim[Last[c]]]];

(* ---------------- conversion of the data to the common symbols ---------------- *)
expToQ[x_] := x /. Power[E, y_] :> With[{c = Together[y/(I Pi hh)]}, If[MatchQ[c, _Integer | _Rational], q^c, Power[E, y]]];
cvF[x_] := expToQ[x /. z -> 2 nu/hh];                (* frame data and B.m BofNuZ: symbols nu, z *)
cvB[x_] := expToQ[(x /. hbar -> hh) /. z -> 2 nu/hh]; (* B.m BofHbarZ: symbols hbar, z *)
cvD[x_] := x /. zz -> 2 nu/hh;                        (* d12.m and e7lg-k2.m: symbols hh, zz, q *)
normG[x_] := x /. {Gamma[y_] :> Gamma[Expand[y]], HarmonicNumber[y_] :> HarmonicNumber[Expand[y]]};

(* ---------------- Q(zeta_8): the zt-form, zero tests, the Q(q)-form ---------------- *)
phi8 = zt^4 + 1;
toW[x_] := (x /. Complex[a_, b_] :> a + b zt^2) /. Power[2, r_Rational] :> 2^Floor[r] (zt - zt^3)^(2 (r - Floor[r]));
redW[p_] := Expand[PolynomialRemainder[Expand[p], phi8, zt]];
badHeads = Gamma | HarmonicNumber | Sin | Cos | Tan | Cot | Sec | Csc | E | Pi | Complex;
algFreeQ[x_] := FreeQ[x, badHeads] && FreeQ[x, Power[_Integer | _Rational, _Rational]];
(* zero test in Q(zeta_8)(q, other symbols): numerator reduced modulo Phi_8, denominator nonzero modulo Phi_8 *)
zeroQgen[x_] := Module[{t = Together[toW[x]], n, d},
   n = redW[Numerator[t]]; d = redW[Denominator[t]]; n === 0 && d =!= 0];
(* the same, and the value must be free of hh, nu and of every transcendental or unconverted algebraic factor *)
zeroQ[x_] := Module[{t = Together[toW[x]]}, algFreeQ[t] && FreeQ[t, hh | nu] && zeroQgen[t]];
(* canonical Q(q)-form of an element of Q(zeta_8)(q) that lies in Q(q): multiply by the three conjugates of the denominator *)
toQq[x_] := Module[{t = Together[toW[x]], n, d, cj, nn, dd},
   If[! (algFreeQ[t] && FreeQ[t, hh | nu]), Return[$Failed, Module]];
   n = Numerator[t]; d = Denominator[t];
   cj = Times @@ Table[d /. zt -> zt^k, {k, {3, 5, 7}}];
   nn = redW[n cj]; dd = redW[d cj];
   If[FreeQ[{nn, dd}, zt] && dd =!= 0, Together[nn/dd], $Failed]];

(* ---------------- the reducer ---------------- *)
affineQ[u_] := Module[{e = Expand[u]},
   PolynomialQ[e, hh] && Exponent[e, hh] <= 1 && MatchQ[e /. hh -> 0, _Integer | _Rational] && MatchQ[Coefficient[e, hh, 1], _Integer | _Rational]];
affAB[u_] := Module[{e = Expand[u]}, {e /. hh -> 0, Coefficient[e, hh, 1]}];
(* (H): canonical harmonic numbers *)
canonH[x_] := Module[{a, b},
   If[! affineQ[x], Return[HarmonicNumber[x], Module]];
   {a, b} = affAB[x];
   Which[
    b == 0, HarmonicNumber[x],
    b > 0 && IntegerQ[a],
     If[a >= 0, HarmonicNumber[b hh] + Sum[1/(b hh + j), {j, 1, a}], HarmonicNumber[b hh] - Sum[1/(b hh - j), {j, 0, -a - 1}]],
    b > 0, HarmonicNumber[x],
    True, With[{v = Expand[-x]}, canonH[v] - 1/v + Pi Cot[Pi v]]]];
termFactors[t_] := If[Head[t] === Times, List @@ t, {t}];
termList[e_] := If[Head[e] === Plus, List @@ e, {e}];
specialQ[f_] := ! FreeQ[f, Gamma | HarmonicNumber | Sin | Cos | Tan | Cot | Sec | Csc];
splitTerm[t_] := Module[{c = 1, s = 1}, Do[If[specialQ[f], s = s f, c = c f], {f, termFactors[t]}]; {c, s}];
(* (G): pair the Gamma factors of one special part *)
pairGammas[t_] := Module[{gl = {}, rest = 1, res, u, s, j, found, n1, poch, ok = True},
   Do[Which[
      MatchQ[f, Gamma[_]], AppendTo[gl, Expand[f[[1]]]],
      MatchQ[f, Power[Gamma[_], _Integer?Positive]], gl = Join[gl, ConstantArray[Expand[f[[1, 1]]], f[[2]]]],
      MatchQ[f, Power[Gamma[_], _]], ok = False,
      True, rest = rest f], {f, termFactors[t]}];
   If[! ok, Return[$Failed, Module]];
   res = rest;
   While[ok && gl =!= {},
    u = First[gl]; gl = Rest[gl]; found = 0;
    Do[If[IntegerQ[Expand[u + gl[[j]]]], found = j; Break[]], {j, Length[gl]}];
    If[found == 0, ok = False,
     s = Expand[u + gl[[found]]]; gl = Delete[gl, found]; n1 = s - 1;
     poch = If[n1 >= 0, Product[1 - u + k, {k, 0, n1 - 1}], 1/Product[1 - u + n1 + k, {k, 0, -n1 - 1}]];
     res = res Pi poch/Sin[Pi u]]];
   If[ok, res, $Failed]];
(* (T): trigonometric factors to q *)
expPi[a_, b_] := If[IntegerQ[4 a] && IntegerQ[b], zt^(4 a) q^b, $Failed];
trigExp[hd_, a_, b_] := Module[{e1 = expPi[a, b], e2 = expPi[-a, -b]},
   If[e1 === $Failed || e2 === $Failed, $Failed,
    Switch[hd, Sin, (e1 - e2)/(2 zt^2), Cos, (e1 + e2)/2, Tan, (e1 - e2)/(zt^2 (e1 + e2)), Cot, zt^2 (e1 + e2)/(e1 - e2),
     Sec, 2/(e1 + e2), Csc, 2 zt^2/(e1 - e2), _, $Failed]]];
cosPi[a_, b_] := If[b === 0, Cos[Pi a], trigExp[Cos, a, b]];
(* two half-integer sines may be paired under (T) when cos(pi(u1 - u2)) and cos(pi(u1 + u2)) stay in Q(zeta_8): for a constant
   argument a this needs 4a or 3a integral (cos(pi a) in Q(sqrt2)), for a nonconstant one 4a integral (e^{i pi a} a power of zt).
   A pairing of the whole list is found by backtracking (run 1 paired greedily and could leave Q(zeta_8); see the REPORT). *)
okCos[a_, b_] := If[b === 0, IntegerQ[4 a] || IntegerQ[3 a], IntegerQ[4 a] && IntegerQ[b]];
okPair[u1_, u2_] := okCos[u1[[1]] - u2[[1]], u1[[2]] - u2[[2]]] && okCos[u1[[1]] + u2[[1]], u1[[2]] + u2[[2]]];
matchHalf[lst_List] := Module[{j, rec},
   If[lst === {}, Return[{}, Module]];
   Do[If[okPair[First[lst], lst[[j]]],
     rec = matchHalf[Delete[Rest[lst], j - 1]];
     If[rec =!= $Failed, Return[Prepend[rec, {First[lst], lst[[j]]}], Module]]], {j, 2, Length[lst]}];
   $Failed];
trigToQ[t_] := Module[{rest = 1, half = {}, ok = True, hd, x, e, a, b, val, u1, u2, c1, c2, pr},
   Do[Which[
      MatchQ[f, (Sin | Cos | Tan | Cot | Sec | Csc)[_]] || MatchQ[f, Power[(Sin | Cos | Tan | Cot | Sec | Csc)[_], _Integer]],
       If[Head[f] === Power, hd = Head[f[[1]]]; x = f[[1, 1]]; e = f[[2]], hd = Head[f]; x = f[[1]]; e = 1];
       If[! affineQ[x/Pi], ok = False,
        {a, b} = affAB[x/Pi];
        Which[
         IntegerQ[b], val = trigExp[hd, a, b]; If[val === $Failed, ok = False, rest = rest val^e],
         IntegerQ[2 b] && hd === Csc && e > 0, half = Join[half, ConstantArray[{a, b}, e]],
         IntegerQ[2 b] && hd === Sin && e < 0, half = Join[half, ConstantArray[{a, b}, -e]],
         True, ok = False]],
      True, rest = rest f], {f, termFactors[t]}];
   If[! ok || OddQ[Length[half]], Return[$Failed, Module]];
   pr = matchHalf[half];
   If[pr === $Failed, Return[$Failed, Module]];
   Do[u1 = pp[[1]]; u2 = pp[[2]];
    c1 = cosPi[u1[[1]] - u2[[1]], u1[[2]] - u2[[2]]]; c2 = cosPi[u1[[1]] + u2[[1]], u1[[2]] + u2[[2]]];
    If[c1 === $Failed || c2 === $Failed, ok = False, rest = rest 2/(c1 - c2)], {pp, pr}];
   If[ok, rest, $Failed]];
reduceSpecial[sp_] := Module[{g = pairGammas[sp], r = 0, o, okS = True},
   If[g === $Failed, Return[$Failed, Module]];
   Do[o = trigToQ[tt]; If[o === $Failed, okS = False; Break[]]; r = r + o, {tt, termList[Expand[g]]}];
   If[okS, r, $Failed]];
redEntry[x_, norm_] := Module[{e, assoc = <||>, res = 0, out, cs, okR = True},
   e = Expand[(x norm) /. HarmonicNumber[y_] :> canonH[y]];
   Do[cs = splitTerm[tt]; assoc[cs[[2]]] = Lookup[assoc, Key[cs[[2]]], 0] + cs[[1]], {tt, termList[e]}];
   Do[out = reduceSpecial[sp]; If[out === $Failed, okR = False; Break[]]; res = res + assoc[sp] out, {sp, Keys[assoc]}];
   If[okR, res, $Failed]];
(* the full reduction: the coefficients of the remaining harmonic numbers must vanish; the value must be free of hh, nu, pi *)
redFull[x_, norm_] := Module[{r = redEntry[x, norm], r1, hs, cH, r0, t0},
   If[r === $Failed, Return[$Failed, Module]];
   r1 = Expand[toW[r]];
   hs = Union[Cases[r1, HarmonicNumber[_], Infinity]];
   cH = Table[Coefficient[r1, hx], {hx, hs}];
   r0 = r1 /. HarmonicNumber[_] -> 0;
   t0 = Together[r0];
   If[redW[Denominator[t0]] === 0, Return[$Failed, Module]];
   t0 = Together[redW[Numerator[t0]]/redW[Denominator[t0]]];
   If[AllTrue[cH, zeroQgen] && algFreeQ[t0] && FreeQ[t0, hh | nu], t0, $Failed]];
redMatrix[m_, norm_] := Table[redFull[m[[i, j]], norm], {i, Length[m]}, {j, Length[m[[1]]]}];
failedCount[m_] := Count[Flatten[m], $Failed];
matZeroQ[m_] := AllTrue[Flatten[m], zeroQ];
lpQ[x_] := Module[{t = Together[x], n, d}, n = Numerator[t]; d = Denominator[t];
   PolynomialQ[n, q] && MatchQ[d, 1 | q | Power[q, _Integer?Positive]] && AllTrue[Flatten[CoefficientList[n, q]], IntegerQ]];
