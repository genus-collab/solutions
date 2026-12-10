(* kr2e8-lib.wl -- agent v-kraw2 (E8 large radius, stage C1, workflow lr8c1, independent confirmation part 2: containment), 15 Oct 2026.
   Adapted from the E7 role's kr2-lib.wl (P/work/route2e7/lr7c1/v-kraw2, sha256 039ac9cb...): the arithmetic is unchanged; the only
   change is the canonical form (section at the end): E8's path phases are multiples of pi/60, so zz = e^{i pi/60}, a primitive 120th root
   of unity, reduced modulo Phi_120 (E7: e^{i pi/24}, Phi_48).

   Exact rational interval arithmetic, written for this check (independent of the tracker's vt-arith.wl, which part 1 used).
   - A real enclosure is iv[lo, hi] with EXACT rationals lo <= hi.  A complex enclosure is a rectangle cx[re, im] of two iv's.
   - Every operation returns an enclosure of the exact result for EVERY choice of the inputs in their enclosures (interval extension).
   - The only rounding is OUTWARD, to the grid 2^-kbits (lower ends rounded down, upper ends rounded up).
   - Transcendental values come only from partial sums with explicit, proved remainder bounds (stated at each function).
   - No machine or arbitrary-precision float enters an enclosure or a decision.
   Also: an evaluator evC of the stored ell1 expressions (exact input -> enclosure), the exact canonical form canonEll1 used to
   compare ell1 expressions symbolically, and the containment / non-containment tests on a square. *)

kbits = 640;
kErr = 2^-(kbits + 20);                  (* every series is truncated with remainder <= kErr (relative for exp) *)
exactRatQ[x_] := MatchQ[Head[x], Integer | Rational];
rdn[x_] := Floor[x 2^kbits]/2^kbits;
rup[x_] := Ceiling[x 2^kbits]/2^kbits;
kr2Throw[msg_, data_] := Throw[{msg, data}, kr2fail];
(* upRat[x]: a short rational >= x (20-bit mantissa, rounded up; exact).  For x = p/q > 0 with e = bitlength(p) - bitlength(q),
   Ceiling[x 2^(20-e)] 2^(e-20) >= x and the relative excess is < 2^-18.  Used only for truncation orders and remainder bounds. *)
upRat[x_?exactRatQ] := If[x <= 0, 0,
   With[{e = IntegerLength[Numerator[x], 2] - IntegerLength[Denominator[x], 2]}, Ceiling[x 2^(20 - e)] 2^(e - 20)]];

(* ---------------- real intervals iv[lo, hi] ---------------- *)
iPt[q_?exactRatQ] := iv[q, q];
iRnd[iv[a_, b_]] := iv[rdn[a], rup[b]];
iAdd[iv[a_, b_], iv[c_, d_]] := iRnd[iv[a + c, b + d]];
iNeg[iv[a_, b_]] := iv[-b, -a];
iSub[x_iv, y_iv] := iAdd[x, iNeg[y]];
iMul[iv[a_, b_], iv[c_, d_]] := With[{p = {a c, a d, b c, b d}}, iRnd[iv[Min[p], Max[p]]]];
iScale[q_?exactRatQ, iv[a_, b_]] := iRnd[If[q >= 0, iv[q a, q b], iv[q b, q a]]];
iLo[iv[a_, _]] := a;
iHi[iv[_, b_]] := b;
iAbsMax[iv[a_, b_]] := Max[Abs[a], Abs[b]];                       (* >= |x| for x in [a, b] *)
iAbsMin[iv[a_, b_]] := If[a <= 0 && 0 <= b, 0, Min[Abs[a], Abs[b]]];  (* <= |x| for x in [a, b] *)
iValidQ[x_] := MatchQ[x, iv[a_, b_] /; exactRatQ[a] && exactRatQ[b] && a <= b];

(* ---------------- complex rectangles cx[re, im] ---------------- *)
cPt[q_] := cx[iPt[Re[q]], iPt[Im[q]]];
cAdd[cx[x1_, y1_], cx[x2_, y2_]] := cx[iAdd[x1, x2], iAdd[y1, y2]];
cNeg[cx[x_, y_]] := cx[iNeg[x], iNeg[y]];
cSub[u_cx, v_cx] := cAdd[u, cNeg[v]];
cMul[cx[x1_, y1_], cx[x2_, y2_]] := cx[iSub[iMul[x1, x2], iMul[y1, y2]], iAdd[iMul[x1, y2], iMul[y1, x2]]];
cScale[q_?exactRatQ, cx[x_, y_]] := cx[iScale[q, x], iScale[q, y]];
cAbsUp[cx[x_, y_]] := iAbsMax[x] + iAbsMax[y];                    (* >= |z| for z in the rectangle *)
cValidQ[z_] := MatchQ[z, cx[u_, v_] /; iValidQ[u] && iValidQ[v]];

(* ---------------- pi: Machin, pi = 16 atan(1/5) - 4 atan(1/239) ----------------
   atan x = sum_k (-1)^k x^(2k+1)/(2k+1) for 0 < x < 1 is alternating with decreasing terms, so
   |atan x - S_n| <= x^(2n+3)/(2n+3), S_n = sum_{k<=n}. *)
atanSmall[x_?exactRatQ] := Module[{n = 0, sum, rem},
   If[!(0 < x <= 1/2), kr2Throw["atanSmall: argument", x]];
   While[x^(2 n + 3)/(2 n + 3) > kErr, n++];
   sum = Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, n}];
   rem = x^(2 n + 3)/(2 n + 3);
   iRnd[iv[sum - rem, sum + rem]]];
piIv = iSub[iScale[16, atanSmall[1/5]], iScale[4, atanSmall[1/239]]];

(* ---------------- exp of a rational ----------------
   For a >= 0 and n + 2 > a: 0 <= e^a - S_n <= a^(n+1)/(n+1)! * (n+2)/(n+2-a), S_n = sum_{k<=n} a^k/k!
   (each later term is at most a/(n+2) times the one before).  The truncation is chosen with remainder <= kErr * T,
   T = max(1, a^m/m!) <= S_n (m = floor a <= n), i.e. relative error <= kErr.  For a < 0: e^a = 1/e^(-a). *)
expPos[a_?exactRatQ] := expPos[a] = Module[{n, sum, rem, tt, m = Floor[a]},
   If[!(a >= 0), kr2Throw["expPos: argument", a]];
   tt = Max[1, a^m/m!];
   n = m + 2;
   While[a^(n + 1)/(n + 1)! (n + 2)/(n + 2 - a) > kErr tt, n++];
   sum = Sum[a^k/k!, {k, 0, n}];
   rem = a^(n + 1)/(n + 1)! (n + 2)/(n + 2 - a);
   iRnd[iv[sum, sum + rem]]];
expRatSeries[a_?exactRatQ] := If[a >= 0, expPos[a], With[{e = expPos[-a]}, iRnd[iv[1/iHi[e], 1/iLo[e]]]]];
(* All exponents met here are multiples of 1/4.  For a = -m/4 (m >= 0 an integer): e^a = (e^{-1/4})^m, by binary powering of the
   enclosure expQ4 of e^{-1/4} (iMul encloses every product); for a = m/4 > 0: e^a = 1/e^{-a}.  Otherwise the series. *)
expQ4 = expRatSeries[-1/4];
quarterPow[m_Integer] := quarterPow[m] = Which[m == 0, iPt[1], m == 1, expQ4,
   EvenQ[m], With[{h = quarterPow[m/2]}, iMul[h, h]], True, iMul[quarterPow[m - 1], expQ4]];
expRat[a_?exactRatQ] := Which[
   IntegerQ[4 a] && a <= 0, quarterPow[-4 a],
   IntegerQ[4 a], With[{e = quarterPow[4 a]}, iRnd[iv[1/iHi[e], 1/iLo[e]]]],
   True, expRatSeries[a]];

(* ---------------- cos, sin of a real interval x with |x| <= 2 ----------------
   Taylor with Lagrange remainder: cos x = sum_{k<=n} (-1)^k x^(2k)/(2k)! + R, |R| <= |x|^(2n+2)/(2n+2)!;
   sin x = sum_{k<=n} (-1)^k x^(2k+1)/(2k+1)! + R, |R| <= |x|^(2n+3)/(2n+3)!.  The polynomial is evaluated in interval
   arithmetic (an enclosure for every x in the interval). *)
cosIv[x_iv] := cosIv[x] = Module[{m = upRat[iAbsMax[x]], n = 1, sum, pw, x2, rem},
   If[!(m <= 2), kr2Throw["cosIv: argument", x]];
   While[m^(2 n + 2)/(2 n + 2)! > kErr, n++];
   x2 = iMul[x, x]; sum = iPt[0]; pw = iPt[1];
   Do[sum = iAdd[sum, iScale[(-1)^k/(2 k)!, pw]]; pw = iMul[pw, x2], {k, 0, n}];
   rem = m^(2 n + 2)/(2 n + 2)!;
   iAdd[sum, iv[-rem, rem]]];
sinIv[x_iv] := sinIv[x] = Module[{m = upRat[iAbsMax[x]], n = 1, sum, pw, x2, rem},
   If[!(m <= 2), kr2Throw["sinIv: argument", x]];
   While[m^(2 n + 3)/(2 n + 3)! > kErr, n++];
   x2 = iMul[x, x]; sum = iPt[0]; pw = x;
   Do[sum = iAdd[sum, iScale[(-1)^k/(2 k + 1)!, pw]]; pw = iMul[pw, x2], {k, 0, n}];
   rem = m^(2 n + 3)/(2 n + 3)!;
   iAdd[sum, iv[-rem, rem]]];

(* ---------------- log of a positive rational ----------------
   log y = 2 atanh((y-1)/(y+1)); atanh z = sum_k z^(2k+1)/(2k+1), |remainder after k <= n| <= |z|^(2n+3)/((2n+3)(1 - z^2)).
   log 2 = 2 atanh(1/3).  For q > 0: q = 2^k y with y in [3/4, 3/2), so |z| <= 1/5. *)
atanhSmall[z_?exactRatQ] := If[z == 0, iPt[0], Module[{n = 0, sum, rem, a = Abs[z]},
   If[!(a <= 1/3), kr2Throw["atanhSmall: argument", z]];
   While[a^(2 n + 3)/((2 n + 3) (1 - a^2)) > kErr, n++];
   sum = Sum[z^(2 k + 1)/(2 k + 1), {k, 0, n}];
   rem = a^(2 n + 3)/((2 n + 3) (1 - a^2));
   iRnd[iv[sum - rem, sum + rem]]]];
log2Iv = iScale[2, atanhSmall[1/3]];
logRat[q_?exactRatQ] := logRat[q] = Module[{k = 0, y = q},
   If[!(q > 0), kr2Throw["logRat: argument", q]];
   While[y >= 3/2, y = y/2; k++];
   While[y < 3/4, y = 2 y; k--];
   iAdd[iScale[k, log2Iv], iScale[2, atanhSmall[(y - 1)/(y + 1)]]]];

(* ---------------- complex exp and the principal Log(1 + z) ----------------
   e^(x + i y) = e^x (cos y + i sin y); e^x is increasing, so e^x in [e^lo, e^hi] for x in [lo, hi].
   For |z| < 1 the principal Log(1 + z) equals sum_{k>=1} (-1)^(k+1) z^k/k (the principal branch is analytic on the disc
   |w - 1| < 1, which lies in Re w > 0, and agrees with the series); with rho >= |z|, rho <= 1/2:
   |sum_{k>n}| <= rho^(n+1)/((n+1)(1 - rho)).  The remainder disc is enclosed in the square [-R, R]^2. *)
cExp[cx[x_iv, y_iv]] := Module[{ex = iv[iLo[expRat[iLo[x]]], iHi[expRat[iHi[x]]]]},
   cx[iMul[ex, cosIv[y]], iMul[ex, sinIv[y]]]];
cLog1p[z_cx] := Module[{rho = upRat[cAbsUp[z]], n = 1, sum, pw, rem},
   If[!(rho <= 1/2), kr2Throw["cLog1p: |z| bound above 1/2", N[rho]]];
   While[rho^(n + 1)/((n + 1) (1 - rho)) > kErr, n++];
   sum = cPt[0]; pw = z;
   Do[sum = cAdd[sum, cScale[(-1)^(k + 1)/k, pw]]; pw = cMul[pw, z], {k, 1, n}];
   rem = rho^(n + 1)/((n + 1) (1 - rho));
   cAdd[sum, cx[iv[-rem, rem], iv[-rem, rem]]]];

(* ---------------- the evaluator: an exact expression (rationals, I, Pi, E^x, Log, +, *, positive integer powers) -> cx ---------
   Log[q] with q an exact positive rational is the real log; any other Log[w] is the principal Log(1 + z), z = w - 1, which is
   accepted only when |z| <= 1/2 is certified (cLog1p).  Anything else is refused (kr2fail). *)
evC[x_] := Which[
   exactRatQ[x], cPt[x],
   Head[x] === Complex && exactRatQ[Re[x]] && exactRatQ[Im[x]], cPt[x],
   x === Pi, cx[piIv, iPt[0]],
   Head[x] === Plus, Fold[cAdd, evC[First[x]], evC /@ Rest[List @@ x]],
   Head[x] === Times, Fold[cMul, evC[First[x]], evC /@ Rest[List @@ x]],
   Head[x] === Power && x[[1]] === E, cExp[evC[x[[2]]]],
   Head[x] === Power && IntegerQ[x[[2]]] && x[[2]] >= 1, With[{b = evC[x[[1]]]}, Nest[cMul[#, b] &, b, x[[2]] - 1]],
   Head[x] === Log && exactRatQ[x[[1]]] && x[[1]] > 0, cx[logRat[x[[1]]], iPt[0]],
   Head[x] === Log && Length[x] == 1, cLog1p[cSub[evC[x[[1]]], cPt[1]]],
   True, kr2Throw["evC: unsupported subexpression", x]];

(* ---------------- exact canonical form of an ell1 expression in the symbol tS ----------------
   E^(i pi a + b tS) -> zz^(60 a mod 120) XX^(-2 b) (zz = e^{i pi/60}, a primitive 120th root of unity; XX = e^{-tS/2}),
   polynomials in zz reduced modulo the cyclotomic polynomial Phi_120(zz) (the minimal polynomial of zz, degree 32);
   Log[q] (q a positive rational) -> sum_p e_p lg[p] (prime factorisation);
   Log[w] (w depending on tS) -> LL[the reduced polynomial of w].
   Two expressions with the same canonical form are the same function of t (sufficient, exact): zz^m depends only on m mod 120, and
   two polynomials in zz with rational coefficients take the same value at zz = e^{i pi/60} iff they agree modulo Phi_120. *)
canonZX[x_] := Module[{xe = Expand[x], a, b, c0},
   a = Coefficient[xe, Pi]/I; b = Coefficient[xe, tS]; c0 = Expand[xe - I a Pi - b tS];
   If[!(c0 === 0 && exactRatQ[a] && IntegerQ[60 a] && exactRatQ[b] && IntegerQ[-2 b] && -2 b >= 0),
    kr2Throw["canonZX: exponent not of the form i pi a + b t", x]];
   zz^Mod[60 a, 120] XX^(-2 b)];
canonPoly[w_] := Module[{p},
   p = Expand[w /. Power[E, x_] :> canonZX[x]];
   If[!(FreeQ[p, E] && FreeQ[p, Pi] && FreeQ[p, tS] && FreeQ[p, Log]), kr2Throw["canonPoly: not a polynomial", w]];
   Expand[PolynomialRemainder[p, Cyclotomic[120, zz], zz]]];
canonEll1[expr_] := Expand[expr /. {
     Log[q_?(exactRatQ[#] && # > 0 &)] :> Total[(#[[2]] lg[#[[1]]]) & /@ FactorInteger[q]],
     Log[w_ /; ! FreeQ[w, tS]] :> LL[canonPoly[w]]}];

(* ---------------- containment of a square in ell1 + 2 pi i N + closed disc(0, E) ----------------
   sq = {{x-, x+}, {y-, y+}} (exact rationals), ell = cx enclosure of ell1_b(t), ei = iv enclosure of E_b(t) with iLo[ei] > 0.
   The disc is convex and the square is the convex hull of its four vertices, so the square lies in the disc iff the four
   vertices do; and for a fixed centre P the supremum of |l - P| over the square is attained at a vertex.
   wOf: for a vertex v, enclosures of Re and Im of v - ell1 - 2 pi i N, for every ell1 in ell and pi in piIv. *)
vertsOf[sq_] := Tuples[{sq[[1]], sq[[2]]}];
wOf[v_, ell_cx, nn_Integer] := {iSub[iPt[v[[1]]], ell[[1]]], iSub[iSub[iPt[v[[2]]], ell[[2]]], iScale[2 nn, piIv]]};
maxSq[{wr_iv, wi_iv}] := iAbsMax[wr]^2 + iAbsMax[wi]^2;
minSq[{wr_iv, wi_iv}] := iAbsMin[wr]^2 + iAbsMin[wi]^2;
midIv[x_iv] := (iLo[x] + iHi[x])/2;
nOf[sq_, ell_cx] := Round[((sq[[2, 1]] + sq[[2, 2]])/2 - midIv[ell[[2]]])/(2 midIv[piIv])];
(* CERTIFIED containment: True only if every vertex v has |v - ell1 - 2 pi i N|^2 <= (lower bound of E)^2. *)
containQ[sq_, ell_cx, ei_iv, nn_Integer] := If[cValidQ[ell] && iValidQ[ei] && iLo[ei] > 0,
   TrueQ[Max[maxSq[wOf[#, ell, nn]] & /@ vertsOf[sq]] <= iLo[ei]^2], $Failed];
(* certified bounds for (sup over the square of |l - ell1 - 2 pi i N| / E)^2 *)
ratioSqBounds[sq_, ell_cx, ei_iv, nn_Integer] := {Max[minSq[wOf[#, ell, nn]] & /@ vertsOf[sq]]/iHi[ei]^2,
   Max[maxSq[wOf[#, ell, nn]] & /@ vertsOf[sq]]/iLo[ei]^2};
(* CERTIFIED non-containment for EVERY lift N: some vertex v lies outside ell1 + 2 pi i N + closed disc(0, E) for all N.
   With del = Im(v - ell1) - 2 pi ns (ns the nearest lift) and |del| <= pi, every other lift is at distance >= 2 pi - pi = pi > E;
   for ns itself the lower bound of the distance exceeds the upper bound of E. *)
nonContainAllQ[sq_, ell_cx, ei_iv] := TrueQ[cValidQ[ell] && iValidQ[ei] && iHi[ei] < iLo[piIv] &&
    AnyTrue[vertsOf[sq], Function[v, Module[{wr, wi0, ns, del},
       wr = iSub[iPt[v[[1]]], ell[[1]]]; wi0 = iSub[iPt[v[[2]]], ell[[2]]];
       ns = Round[midIv[wi0]/(2 midIv[piIv])];
       del = iSub[wi0, iScale[2 ns, piIv]];
       TrueQ[iAbsMax[del] <= iLo[piIv] && iAbsMin[wr]^2 + iAbsMin[del]^2 > iHi[ei]^2]]]]];
