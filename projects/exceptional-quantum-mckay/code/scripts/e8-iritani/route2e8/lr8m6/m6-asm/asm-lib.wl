(* asm-lib.wl -- agent m6-asm (E8 = 2I, Iritani form, workflow 6 = lr8m6: the assembly of the main theorem), 18 Oct 2026.
   Shared definitions of asm-a.wls (EXACT) and asm-b.wls (NUMERICAL SANITY): paths, the check framework (checks and controls counted
   separately; the reducer-refusal checks reported separately), file hashes, SHA256SUMS lists, the audit of final logs, the conversion of
   the input data to common symbols, the field Q(zeta_20) and an exact REDUCER that is independent of m6-K's k8-lib.wl (other identities in
   other forms, the variable q itself instead of q^(1/2), another presentation of the coefficient field).  ASCII only.  Nothing here
   writes a file.  The caller sets asmDir (its own folder, from First[$ScriptCommandLine]) BEFORE loading this file; the project root is
   the optional first argument of the caller (default [PROJECT]); no scratchpad path is written here.

   SYMBOLS.  hh = hbar = 2 nu/z (nu kept symbolic); z is always replaced by 2 nu/hh; q = e^{i pi hh} (an independent symbol);
   et = zeta_20 = e^{i pi/10}, Phi_20(et) = et^8 - et^6 + et^4 - et^2 + 1 = 0; i = et^5; sqrt5 = 4 cos(pi/5) - 1 = 2 (et^2 + et^-2) - 1 =
   -1 + 2 et^2 - 2 et^8 (et^-2 = et^18 = -et^8).  Q(zeta_20) = Q(i, zeta_5) contains Q(sqrt5, i), the field of every coefficient of the
   reduced matrices.  (Development run 1 used -1 + 2 et - 2 et^9 = 4 cos(pi/10) - 1, which is not sqrt5; the field check of S4 caught it.)
   (m6-K used Q(zeta_120) in w with v = q^(1/2), Q(zeta_60) in y, and the radical presentation Q[s5, ii]; K1X used Q(zeta_120) in v.)

   THE REDUCER (redGen, redFull).  For an entry X that should be N times a rational function of q (N = F = pi^2/(z Gamma(-hh)), c(z) or
   F^9), X/N is expanded, grouped by its special part (the product of its Gamma, harmonic-number and trigonometric factors), and each
   special part is transformed only by instances of the exact identities
     (G) Gamma(u) Gamma(s - u) = (pi/sin(pi u)) (1 - u)_{s-1}, s an integer, (x)_n the rising factorial and (x)_{-n} = 1/(x - n)_n
         (reflection DLMF 5.5.3 with the recurrence 5.5.1); every Gamma factor of a special part must pair off, otherwise the part is
         REFUSED and the reduction fails;
     (H) H_x = H_{x-1} + 1/x and H_{-v} = H_v - 1/v + pi cot(pi v), where H_x := psi(1 + x) + gamma (DLMF 5.5.2, 5.5.4); every harmonic
         number is brought to the canonical form H_{b hh}, b > 0;
     (T) e^{i pi (a + b hh)} = et^{10 a} q^b for 10 a and b integral (the trigonometric factors with integral hh-coefficient), and
         1/(sin A sin B) = 2/(cos(A - B) - cos(A + B)) for the sines with half-integral hh-coefficient, paired by a BACKTRACKING search
         (E7 lesson: a greedy pairing can fail where another succeeds) so that every cosine lies in Q(zeta_20): a constant cos(pi a)
         needs 10 a or 3 a integral (cos(pi k/3) is rational), a non-constant one needs 10 a and the hh-coefficient integral.
   redGen returns the reduced expression (a rational function of q, hh, nu, pi and the canonical H's with coefficients in Q(zeta_20)) or
   $Failed (REFUSED); redFull also requires the coefficients of the canonical harmonic numbers to be zero (zero test) and the value to be
   free of hh, nu and pi; it returns an element of Q(zeta_20)(q) or $Failed.
   ZERO TESTS: the numerator is reduced modulo Phi_20 in et (a canonical form, Phi_20 being irreducible over Q(q, hh, pi)) and the
   denominator is checked nonzero.  A CERTIFIED NONZERO is a reduced numerator different from 0 (with a nonzero reduced denominator):
   q = e^{i pi h} and h are algebraically independent over C and pi is transcendental, so a nonzero rational function of q, hh, pi with
   coefficients in Q(zeta_20) is a nonzero meromorphic function of h.  A certified POLE ORDER (gammaPoleOrder) uses that Gamma has simple
   poles exactly at the non-positive integers and no zeros, with the remaining factor evaluated EXACTLY (RootReduce) at the point. *)

$HistoryLength = 0;
asmProj = If[Length[$ScriptCommandLine] >= 2 && StringQ[$ScriptCommandLine[[2]]] && Global`pkgDirectoryQ[$ScriptCommandLine[[2]]],
   StringReplace[$ScriptCommandLine[[2]], "\\" -> "/"], Global`pkgVProj];
asmDirS = StringReplace[asmDir, "\\" -> "/"];
If[StringEndsQ[asmDirS, "/"], asmDirS = StringDrop[asmDirS, -1]];
asmLR8M6 = StringReplace[Global`pkgParentDirectory[asmDirS], "\\" -> "/"];        (* the workflow folder lr8m6 (the parent of this agent's folder) *)
asmRoute = asmProj <> "/work/route2e8";

(* ---------------- checks: one PASS or FAIL line each; a control is a false claim that must be refuted by a CERTIFIED nonzero ------------ *)
If[! IntegerQ[nChkP], nChkP = 0; nChkF = 0; nCtrl = 0; nCtrlSeen = 0; nRefChk = 0; T0asm = AbsoluteTime[]];
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nChkP++, nChkF++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
(* a control: the false claim l is refuted (detected) only through a certified nonzero, a certified pole, an exact inequality of
   integers or sets, or a numerical violation stated with its size (asm-b) *)
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
(* a check of the reducer itself: it must REFUSE an input that does not reduce (reported separately; not a control) *)
refusalChk[l_, refused_] := Module[{ok = TrueQ[refused]}, nRefChk++; If[ok, nChkP++, nChkF++];
   Print[If[ok, "PASS  REDUCER REFUSES (a check of the reducer, not a control): ", "FAIL  REDUCER DID NOT REFUSE: "], l]; ok];
note[x__] := Print["      ", x];
tmA[] := "   [" <> ToString[Round[AbsoluteTime[] - T0asm, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmA[]]);
asmAllOK[] := (nChkF == 0 && nCtrlSeen == nCtrl);
summaryLine[] := "  PASS lines: " <> ToString[nChkP + nCtrlSeen] <> " = " <> ToString[nChkP] <> " checks + " <> ToString[nCtrlSeen] <>
   " controls (of the checks, " <> ToString[nRefChk] <> " are reducer-refusal checks);  failed: " <> ToString[nChkF + nCtrl - nCtrlSeen] <>
   " (checks " <> ToString[nChkF] <> ", controls not detected " <> ToString[nCtrl - nCtrlSeen] <> ");  run time " <>
   ToString[Round[AbsoluteTime[] - T0asm, 0.1]] <> " s;  peak memory " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB";
summaryExit[] := (section["SUMMARY"]; Print[summaryLine[]];
   If[asmAllOK[], Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- hashes, archive lists and the audit of final logs ---------------- *)
asmHash[f_String] := If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];
asmLines[f_String] := Module[{txt = Quiet[Global`pkgImport[f, "Text"]]}, If[StringQ[txt], StringTrim[#, "\r"] & /@ StringSplit[txt, "\n"], {}]];
(* SHA256SUMS lists: "<hash> *./path", "<hash> *path", "<hash>  path" or "<hash>  ./path"; returns <|relative path -> hash|> *)
asmSums[f_String] := Module[{ls = asmLines[f], prs},
   prs = Map[Function[ln, Module[{m = StringCases[ln, RegularExpression["^([0-9a-f]{64})\\s+\\*?(.+)$"] -> {"$1", "$2"}]},
        If[m === {}, Nothing, StringReplace[StringTrim[m[[1, 2]]], StartOfString ~~ "./" -> ""] -> m[[1, 1]]]]], ls];
   Association[prs]];
(* the failure markers are tested at the START of a line, where the scripts and the launcher print them (w5-ident F5) *)
asmFailMarkers = {"FAIL", "SOME CHECKS FAILED", "[tc-launch] HARD TIME LIMIT", "[tc-launch] MEMORY LIMIT", "HARD TIME LIMIT"};
asmNoFailLine[ls_List] := ! AnyTrue[ls, Function[ln, AnyTrue[asmFailMarkers, StringStartsQ[ln, #] &]]];
asmNonEmpty[ls_List] := Select[ls, StringTrim[#] =!= "" &];
(* kinds: "std" = the last non-empty line is exactly ALL CHECKS PASSED; "F" = the certified tracker's assembly (last non-empty line
   "CERTIFIED: (0, 6] (partial assembly: False)"); "SHEET" = the sheet lemma's assembly (the line ALL CHECKS PASSED followed only by the
   line "LEMMA CERTIFIED (both constant sets): ...") *)
asmLogTextOK[ls_List, kind_String] := Module[{ne = asmNonEmpty[ls]},
   ne =!= {} && asmNoFailLine[ls] && Switch[kind,
     "std", StringTrim[Last[ne]] === "ALL CHECKS PASSED",
     "F", StringTrim[Last[ne]] === "CERTIFIED: (0, 6] (partial assembly: False)",
     "SHEET", Length[ne] >= 2 && StringTrim[ne[[-2]]] === "ALL CHECKS PASSED" && StringStartsQ[StringTrim[Last[ne]], "LEMMA CERTIFIED (both constant sets)"],
     _, False]];
asmLogSummary[f_String] := Module[{ls = asmLines[f], c},
   c = Select[ls, (StringContainsQ[#, "passed"] || StringContainsQ[#, "PASS lines"]) && StringContainsQ[#, "fail"] &];
   Which[! Global`pkgFileExistsQ[f], "(missing)", c === {}, "(no summary line)", True, StringTake[StringTrim[Last[c]], UpTo[110]]]];

(* ---------------- conversion of the data to the common symbols ---------------- *)
expToQ[x_] := x /. Power[E, y_] :> With[{c = Together[y/(I Pi hh)]}, If[MatchQ[c, _Integer | _Rational], q^c, Power[E, y]]];
cvF[x_] := expToQ[x /. z -> 2 nu/hh];                (* e8lg-frame.m, B.m BofNuZ, K.m cz: symbols nu, z *)
cvB[x_] := expToQ[(x /. hbar -> hh) /. z -> 2 nu/hh]; (* B.m BofHbarZ, detB: symbols hbar, z *)
cvD[x_] := x /. zz -> 2 nu/hh;                        (* d12.m, e8-M.m, e8lg-k2.m: symbols hh, zz = 2/hh (nu = 1), q; read with z = 2 nu/hh *)
normG[x_] := x /. {Gamma[y_] :> Gamma[Expand[y]], HarmonicNumber[y_] :> HarmonicNumber[Expand[y]]};

(* ---------------- the field Q(zeta_20): the et-form, zero tests, certified nonzeros, Galois action, the Q(q)-form ---------------- *)
phi20 = et^8 - et^6 + et^4 - et^2 + 1;
s5E = -1 + 2 et^2 - 2 et^8;
redE[p_] := Expand[PolynomialRemainder[Expand[p], phi20, et]];
toE[x_] := ((x /. Complex[a_, b_] :> a + b et^5) /. Power[5, r_Rational] /; Denominator[r] == 2 :> 5^Floor[r] s5E);
badHeads = Gamma | HarmonicNumber | Sin | Cos | Tan | Cot | Sec | Csc | Pi | Complex | E;
algFreeQ[x_] := FreeQ[x, badHeads] && FreeQ[x, Power[_Integer | _Rational, _Rational]];
(* zero test in Q(zeta_20)(q, other symbols) *)
zeroQgen[x_] := Module[{t = Together[toE[x]], n, d}, n = redE[Numerator[t]]; d = redE[Denominator[t]]; n === 0 && d =!= 0];
(* the same, and the value must be free of hh, nu and of every transcendental or unconverted algebraic factor *)
zeroQ[x_] := Module[{t = Together[toE[x]]}, algFreeQ[t] && FreeQ[t, hh | nu] && zeroQgen[t]];
(* a certified nonzero rational function of q, hh, nu, pi over Q(zeta_20) (pi allowed as a transcendental constant; no other special function) *)
nonzeroQ[x_] := Module[{t = Together[toE[x]], n, d},
   If[! (FreeQ[t, Gamma | HarmonicNumber | Sin | Cos | Tan | Cot | Sec | Csc | Complex | E] && FreeQ[t, Power[_Integer | _Rational, _Rational]]),
    Return[False, Module]];
   n = redE[Numerator[t]]; d = redE[Denominator[t]]; n =!= 0 && d =!= 0];
galE[x_, k_] := toE[x] /. et -> et^k;                 (* the automorphism zeta_20 -> zeta_20^k, k in (Z/20)^x *)
galFixQ[x_, ks_List] := AllTrue[ks, zeroQgen[toE[x] - galE[x, #]] &];
(* canonical Q(q)-form of an element of Q(zeta_20)(q) that lies in Q(q): multiply numerator and denominator by the product of the
   distinct Galois conjugates of the denominator other than itself (the product of all distinct conjugates is Galois-invariant) *)
toQq[x_] := Module[{t = Together[toE[x]], n, d, cj, nn, dd},
   If[! (algFreeQ[t] && FreeQ[t, hh | nu]), Return[$Failed, Module]];
   n = redE[Numerator[t]]; d = redE[Denominator[t]];
   If[d === 0, Return[$Failed, Module]];
   cj = DeleteCases[DeleteDuplicates[Table[redE[d /. et -> et^k], {k, {3, 7, 9, 11, 13, 17, 19}}]], d];
   nn = redE[n (Times @@ cj)]; dd = redE[d (Times @@ cj)];
   If[FreeQ[{nn, dd}, et] && dd =!= 0, Together[nn/dd], $Failed]];

(* ---------------- the reducer ---------------- *)
affineQ[u_] := Module[{e = Expand[u]},
   PolynomialQ[e, hh] && Exponent[e, hh] <= 1 && MatchQ[e /. hh -> 0, _Integer | _Rational] && MatchQ[Coefficient[e, hh, 1], _Integer | _Rational]];
affAB[u_] := Module[{e = Expand[u]}, {e /. hh -> 0, Coefficient[e, hh, 1]}];
(* (H): canonical harmonic numbers H_{b hh}, b > 0 *)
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
(* (T): trigonometric factors to q and et *)
etPow[n_Integer] := et^Mod[n, 20];
expPi[a_, b_] := If[IntegerQ[10 a] && IntegerQ[b], etPow[10 a] q^b, $Failed];
trigExp[hd_, a_, b_] := Module[{e1 = expPi[a, b], e2 = expPi[-a, -b]},
   If[e1 === $Failed || e2 === $Failed, $Failed,
    Switch[hd, Sin, (e1 - e2)/(2 et^5), Cos, (e1 + e2)/2, Tan, (e1 - e2)/(et^5 (e1 + e2)), Cot, et^5 (e1 + e2)/(e1 - e2),
     Sec, 2/(e1 + e2), Csc, 2 et^5/(e1 - e2), _, $Failed]]];
cosPi[a_, b_] := If[b === 0,
   Which[IntegerQ[10 a], (etPow[10 a] + etPow[-10 a])/2, IntegerQ[3 a], Cos[Pi a], True, $Failed],
   trigExp[Cos, a, b]];
okCos[a_, b_] := If[b === 0, IntegerQ[10 a] || IntegerQ[3 a], IntegerQ[10 a] && IntegerQ[b]];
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
(* the general reduction: Gamma and trigonometric factors removed; the canonical harmonic numbers kept as symbols *)
redGen[x_, norm_] := Module[{r = redEntry[x, norm]}, If[r === $Failed, $Failed, Expand[toE[r]]]];
(* the coefficients of the canonical harmonic numbers of a reduced expression *)
harmCoeffs[r_] := Module[{hs = Union[Cases[r, HarmonicNumber[_], Infinity]]}, Table[hx -> Coefficient[r, hx], {hx, hs}]];
(* the full reduction: the coefficients of the remaining harmonic numbers must vanish; the value must be free of hh, nu, pi *)
redFull[x_, norm_] := Module[{r1 = redGen[x, norm], cH, r0, t0},
   If[r1 === $Failed, Return[$Failed, Module]];
   cH = harmCoeffs[r1][[All, 2]];
   r0 = r1 /. HarmonicNumber[_] -> 0;
   t0 = Together[r0];
   If[redE[Denominator[t0]] === 0, Return[$Failed, Module]];
   t0 = Together[redE[Numerator[t0]]/redE[Denominator[t0]]];
   If[AllTrue[cH, zeroQgen] && algFreeQ[t0] && FreeQ[t0, hh | nu], t0, $Failed]];
redMatrix[m_, norm_] := Table[redFull[m[[i, j]], norm], {i, Length[m]}, {j, Length[m[[1]]]}];
failedCount[m_] := Count[Flatten[m], $Failed];
matZeroQ[m_] := AllTrue[Flatten[m], zeroQ];
countNonzero[m_] := Count[Flatten[Map[nonzeroQ, m, {2}]], True];
lpQ[x_] := Module[{t = Together[x], n, d}, n = Numerator[t]; d = Denominator[t];
   PolynomialQ[n, q] && MatchQ[d, 1 | q | Power[q, _Integer?Positive]] && AllTrue[Flatten[CoefficientList[n, q]], IntegerQ]];

(* ---------------- certified pole orders (for controls whose false claim has a Gamma factor that does not pair) ----------------
   For a single term c prod_i Gamma[a_i + b_i hh]^{e_i} (c free of Gamma) and an exact rational point h0: if c is finite and nonzero at h0
   (exact evaluation with hh -> h0, q -> e^{i pi h0}, nu -> 1, RootReduce), the order of its pole at h0 is sum_i e_i [a_i + b_i h0 in Z_{<=0}]
   (Gamma has simple poles exactly at the non-positive integers and no zeros).  Returns the order, or $Failed if not certified. *)
atPoint[h0_] := {hh -> h0, nu -> 1, q -> Exp[I Pi h0], et -> Exp[I Pi/10]};
gammaPoleOrder[term_, h0_] := Module[{ord = 0, cpart = 1, arg, val, t = toE[term]},
   Do[Which[
      MatchQ[f, Gamma[_]], arg = Expand[f[[1]]] /. hh -> h0; If[IntegerQ[arg] && arg <= 0, ord += 1],
      MatchQ[f, Power[Gamma[_], _Integer]], arg = Expand[f[[1, 1]]] /. hh -> h0; If[IntegerQ[arg] && arg <= 0, ord += f[[2]]],
      True, cpart = cpart f], {f, termFactors[t]}];
   If[! FreeQ[cpart, Gamma | HarmonicNumber], Return[$Failed, Module]];
   cpart = Together[cpart];
   val = {Numerator[cpart], Denominator[cpart]} /. atPoint[h0];
   If[AllTrue[val, NumericQ] && AllTrue[val, Quiet[RootReduce[#]] =!= 0 &], ord, $Failed]];
(* an expression (Gamma functions, rational functions of q, hh, nu, pi over Q(zeta_20)) is finite at h0: every Gamma factor of its numerator
   is off its poles at h0 and the non-Gamma part of its denominator is nonzero at h0 (exact evaluation, RootReduce); a Gamma factor of the
   denominator is finite or has a pole (then the expression vanishes there), never a zero *)
finiteAtQ[x_, h0_] := Module[{t = Together[toE[x]], num, den, gnum, dpoly, v},
   num = Numerator[t]; den = Denominator[t];
   If[! FreeQ[t, HarmonicNumber | Sin | Cos | Tan | Cot | Sec | Csc], Return[False, Module]];
   gnum = Cases[{num}, Gamma[a_] :> (Expand[a] /. hh -> h0), Infinity];
   If[AnyTrue[gnum, IntegerQ[#] && # <= 0 &], Return[False, Module]];
   dpoly = den /. Gamma[_] -> 1;
   v = dpoly /. atPoint[h0];
   NumericQ[v] && Quiet[RootReduce[v]] =!= 0];
