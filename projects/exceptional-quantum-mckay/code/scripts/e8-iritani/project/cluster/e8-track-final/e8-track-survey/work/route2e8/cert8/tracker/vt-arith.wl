(* ::Package:: *)
(* vt-arith.wl -- VERIFIED ARITHMETIC for the validated tracker (rank-generic; no group data here).

   WHY IT IS RIGOROUS.  Every quantity is an exact number plus an exact error bound; no floating-point number and no built-in
   interval/elementary function of Mathematica enters any bound.  Only exact integer / rational arithmetic is used (GMP, exact
   by definition), and every rounding is done by us with Floor/Round/Ceiling on exact rationals, the discarded part being added
   to the radius.  (Mathematica's own Interval was tested and is NOT used: Sin/Cos of arbitrary-precision intervals failed
   containment in about 1% of random cases, and machine-precision Exp[Interval] returns degenerate intervals; see ivtest3.log.)

   TYPES
   ball   {c, r}: c an exact complex dyadic rational (the centre), r >= 0 an exact dyadic rational; it stands for the closed disc
          |z - c| <= r.  Centres are rounded to $VTBits significant bits, radii rounded UP to 30 bits.
   fgv    {mr, mi, e, r}: a fixed-point Gaussian vector: integer lists mr, mi (same length), a common binary exponent e, and an
          exact rational r >= 0; it stands for every vector z with |z_k - (mr_k + I mi_k) 2^e| <= r for all k.
   tm     the same 4-tuple read as a TAYLOR MODEL on the closed unit disc |s| <= 1: the polynomial P(s) = sum_k (mr_k + I mi_k) 2^e s^k
          (k = 0..n) and the remainder bound r; it stands for every function f analytic on a neighbourhood of the closed disc with
          |f(s) - P(s)| <= r for |s| <= 1.  Norm ||P|| := sum_k (|mr_k| + |mi_k|) 2^e >= max over the disc of |P|.
          Product: (P_A + R_A)(P_B + R_B) = P_A P_B + P_A R_B + P_B R_A + R_A R_B, so r = ||P_A|| r_B + ||P_B|| r_A + r_A r_B,
          plus the truncated coefficients of degree > n (bounded by their l1 norm on the disc) and the rounding of the mantissas.
          Conjugate TM: coefficients conjugated, same r; it encloses f*(s) = conj(f(conj s)), which is analytic and equals
          conj(f(s)) for real s -- so real parts / imaginary parts / |.|^2 of TMs on the real segment are again analytic TMs.
   ELEMENTARY FUNCTIONS of exact arguments by Taylor series in exact rational arithmetic with explicit Lagrange remainders:
          pi by Machin's formula (alternating series, remainder <= first omitted term); exp by halving + series + squaring;
          cos/sin by reduction mod 2 pi (pi ball) + halving + series + double angle; the radius of an argument ball is
          propagated by |cos(x + d) - cos x| <= |d|, |exp(z + d) - exp z| <= |exp z| (e^|d| - 1).

   REVIEW v2 (agent synth, 30 Sep 2026; every change is marked "v2"): contract conditions are now CHECKED and a violation ABORTS the
   script (an Abort ends the whole wolframscript run, so no result file is written; tested in synth/probe/probe1.wls):
     rUp rejects anything but an exact rational >= 0 (the frozen Which fell through on a non-Boolean r == 0); bContains, bDisjoint,
     bSubset reject non-balls (a junk argument used to leave the predicate unevaluated, i.e. neither True nor False); bLogR needs an
     exact positive rational; bExpR an exact real with |x| <= 10^6; bCosSinR a REAL argument (exact or real ball); tmScale an exact
     factor; tmEval an s-ball inside the closed unit disc; tmAddRem a nonnegative increment; tmVar a degree >= 1; tmShiftDiv a TM
     whose constant mantissas are exactly 0 (see there: the Schwarz argument), tmShiftDivGen the unconditional version (remainder 2r);
     tmRecenter with sig = 0 no longer evaluates 0^0.  Centres are rounded to $VTBits bits by bRound (results of bRound only).
   Functions that return $Failed (bInv, bDiv, bPow, bExp, tmLog1p, tmRecenter) are unchanged: every caller in the tracker tests the
   value (=== $Failed, or a TrueQ decision downstream).                                                                        *)

BeginPackage["VTArith`"];

$VTBits::usage = "$VTBits: significant bits kept in ball centres and in fgv/tm mantissas (default 400).";
$VTTailBits::usage = "$VTTailBits: relative tail tolerance (bits) of the exp series in tmExp (default 160).";
bRound::usage = "bRound[{c, r}] rounds the centre to $VTBits bits and the radius up (the discarded part is added to the radius).";
bOf::usage = "bOf[x] = the exact ball {x, 0} (x exact), bOf[x, r].";
bAdd::usage = "bAdd[a, b]"; bSub::usage = "bSub[a, b]"; bNeg::usage = "bNeg[a]"; bMul::usage = "bMul[a, b]"; bInv::usage = "bInv[a]"; bDiv::usage = "bDiv[a, b]";
bScale::usage = "bScale[a, q] = q a for an exact number q."; bSq::usage = "bSq[a]"; bPow::usage = "bPow[a, k] (integer k, by squaring)";
bConj::usage = "bConj[a]"; bRe::usage = "bRe[a] (real ball)"; bIm::usage = "bIm[a] (real ball)";
bAbsUp::usage = "bAbsUp[a] = an exact rational upper bound of |z| over the ball."; bAbsLow::usage = "bAbsLow[a] = an exact rational lower bound of |z| over the ball (>= 0).";
bLowRe::usage = "bLowRe[a] = exact lower bound of Re z."; bUpRe::usage = "bUpRe[a]"; bLowIm::usage = "bLowIm[a]"; bUpIm::usage = "bUpIm[a]";
bSignRe::usage = "bSignRe[a] = 1, -1 if Re z has that sign on the whole ball, else 0."; bSignIm::usage = "bSignIm[a]";
bContains::usage = "bContains[a, x] (x exact): is x in the disc?"; bDisjoint::usage = "bDisjoint[a, b]: are the discs disjoint (certified)?";
bSubset::usage = "bSubset[a, b]: is disc a inside disc b (certified)?";
bUnion::usage = "bUnion[a, b] = a disc containing both.";
bN::usage = "bN[a, d] = the centre as a d-digit number (for printing)."; bRad::usage = "bRad[a] = the radius as a machine number (printing).";
bPi::usage = "bPi[] = a ball containing pi (cached, $VTBits + 64 bits)."; bExpR::usage = "bExpR[x] = ball containing exp(x), x exact real.";
bCosSinR::usage = "bCosSinR[x] = {cos ball, sin ball} for x an exact real or a real ball."; bExp::usage = "bExp[a] = ball containing exp(z) over the complex ball a.";
bCis2Pi::usage = "bCis2Pi[q] = ball containing exp(2 pi i q), q exact rational.";
bLogR::usage = "bLogR[x] = ball containing log(x), x an exact positive rational.";
sqrtUp::usage = "sqrtUp[q] exact rational upper bound of Sqrt[q]"; sqrtLow::usage = "sqrtLow[q] lower bound";
rUp::usage = "rUp[r] rounds a nonnegative exact rational up to 30 significant bits.";
expUpR::usage = "expUpR[x] = an exact rational upper bound of exp(x) for exact real x (via bExpR).";   (* v2: comment corrected *)
fgvFromBalls::usage = "fgvFromBalls[{b1, b2, ..}] = fgv enclosing the list of balls."; fgvFromExact::usage = "fgvFromExact[list] (exact numbers)";
fgvToBalls::usage = "fgvToBalls[v] = list of balls."; fgvBall::usage = "fgvBall[v, k] = ball of the k-th entry.";
fgvMul::usage = "fgvMul[a, b] elementwise product."; fgvMulBall::usage = "fgvMulBall[v, ball]"; fgvAdd::usage = "fgvAdd[a, b] elementwise sum";
fgvTotal::usage = "fgvTotal[v] = ball of the sum of the entries."; fgvDotInt::usage = "fgvDotInt[w, v] = ball of sum_k w_k v_k for an integer list w.";
fgvTake::usage = "fgvTake[v, spec]"; fgvPart::usage = "fgvPart[v, idx] gather entries."; fgvNorm::usage = "fgvNorm[v] normalise mantissas to $VTBits bits.";
fgvMaxAbs::usage = "fgvMaxAbs[v] = exact upper bound of max_k |v_k|."; fgvAbsList::usage = "fgvAbsList[v] = list of exact upper bounds of |v_k| (not including r).";
fgvLength::usage = "fgvLength[v]";
tmConst::usage = "tmConst[ball, n] constant TM of degree n."; tmVar::usage = "tmVar[n] the TM of s."; tmFromBalls::usage = "tmFromBalls[{c0..cn}, r] polynomial with ball coefficients plus remainder r.";
tmAdd::usage = "tmAdd[A, B]"; tmSub::usage = "tmSub[A, B]"; tmNeg::usage = "tmNeg[A]"; tmMul::usage = "tmMul[A, B]"; tmMulBall::usage = "tmMulBall[A, ball]";
tmAddBall::usage = "tmAddBall[A, ball]"; tmScale::usage = "tmScale[A, q] exact q"; tmConj::usage = "tmConj[A]"; tmReP::usage = "tmReP[A] = (A + A*)/2"; tmImP::usage = "tmImP[A] = (A - A*)/(2i)";
tmNorm::usage = "tmNorm[A] = exact upper bound of sup over the unit disc (l1 norm of coefficients + r)."; tmCoef::usage = "tmCoef[A, k] = ball of the k-th coefficient (radius 0; the remainder is separate)";
tmRem::usage = "tmRem[A] = r"; tmDeg::usage = "tmDeg[A]"; tmExp::usage = "tmExp[A, J] exp of a TM (series to J terms with remainder)";
tmEval::usage = "tmEval[A, sBall] = ball containing A(s) for s in the (complex) ball sBall (|s| <= 1 required)."; tmAddRem::usage = "tmAddRem[A, r]";
tmNormTail::usage = "tmNormTail[A] = l1 norm of the coefficients of degree >= 1 (exact upper bound).";
tmPolyN::usage = "tmPolyN[A, d] = the coefficients as d-digit numbers."; tmDrop0::usage = "tmDrop0[A] = the TM minus its constant coefficient.";
tmShiftDiv::usage = "tmShiftDiv[A] = the TM of f(s)/s for the members f of A, for a TM A whose constant mantissas are EXACTLY 0 (checked; abort otherwise); the remainder r is kept, which is valid only if every member has f(0) = 0 (the CALLER proves this): then h = f - P vanishes at 0 and |h(s)/s| <= r on the disc (Schwarz).";   (* v2 *)
tmShiftDivGen::usage = "tmShiftDivGen[A] = a TM of (f(s) - f(0))/s for every member f of A (no condition; remainder 2 r, Schwarz applied to h - h(0)).";   (* v2 *)
tmRecenter::usage = "tmRecenter[A, s0, sig] = the TM of s' -> A(s0 + sig s') (exact rational s0, sig, |s0| + |sig| <= 1).";
tmTruncTo::usage = "tmTruncTo[A, n] truncate the degree to n (dropped part added to r).";
tmLog1p::usage = "tmLog1p[x] = TM of log(1 + x) for a TM x with norm < 1 (principal branch).";

Begin["`Private`"];
$VTBits = 400; $VTTailBits = 160;

(* ------------------------------ exact helpers ------------------------------ *)
expo[0] = -Infinity;
expo[x_Integer] := BitLength[Abs[x]];
expo[x_Rational] := BitLength[Abs[Numerator[x]]] - BitLength[Denominator[x]];
(* v2: the type test comes FIRST (the frozen Which[r == 0, ..] fell through, unevaluated, when r == 0 was not Boolean) *)
rUp[r_] := Which[! MatchQ[r, _Integer | _Rational] || r < 0, (Print["rUp: invalid radius ", Short[r]]; Abort[]), r == 0, 0,
   True, Module[{s = 30 - expo[r]}, Ceiling[r 2^s]/2^s]];
vtFail[what_] := (Print["vt-arith: CONTRACT VIOLATED: ", what]; Abort[]);   (* v2 *)
ballQ[{c_, r_}] := ExactNumberQ[c] && MatchQ[r, _Integer | _Rational] && r >= 0; ballQ[_] := False;   (* v2 *)
rDown[r_] := Which[r <= 0, 0, True, Module[{s = 30 - expo[r]}, Floor[r 2^s]/2^s]];
abs1[c_] := Abs[Re[c]] + Abs[Im[c]];                                   (* >= |c| *)
(* exact integer square root (floor), n >= 0: a numerical guess corrected by exact comparisons *)
isqrt[n_Integer] := Module[{x}, If[n < 2, Return[n]]; x = Floor[Sqrt[N[n, Ceiling[BitLength[n] 0.31] + 20]]];
   While[x^2 > n, x--]; While[(x + 1)^2 <= n, x++]; x];
sqrtLow[q_] := If[q <= 0, 0, Module[{k = Max[0, 40 - Floor[expo[q]/2]]}, isqrt[Floor[q 4^k]]/2^k]];
sqrtUp[q_] := If[q <= 0, 0, Module[{k = Max[0, 40 - Floor[expo[q]/2]], s}, s = isqrt[Ceiling[q 4^k]]; If[s^2 < Ceiling[q 4^k], s + 1, s]/2^k]];
absUpC[c_] := sqrtUp[Re[c]^2 + Im[c]^2]; absLowC[c_] := sqrtLow[Re[c]^2 + Im[c]^2];

bOf[x_] := {x, 0}; bOf[x_, r_] := {x, r};
bRound[{c_, r_}] := Module[{re = Re[c], im = Im[c], e, s, cr, ci},
   e = Max[expo[re], expo[im]];
   If[e === -Infinity, Return[{0, rUp[r]}]];
   s = $VTBits - e;
   cr = Round[re 2^s]/2^s; ci = Round[im 2^s]/2^s;
   {cr + I ci, rUp[r + Abs[re - cr] + Abs[im - ci]]}];
bAdd[{c1_, r1_}, {c2_, r2_}] := bRound[{c1 + c2, r1 + r2}];
bSub[{c1_, r1_}, {c2_, r2_}] := bRound[{c1 - c2, r1 + r2}];
bNeg[{c_, r_}] := {-c, r};
bMul[{c1_, r1_}, {c2_, r2_}] := bRound[{c1 c2, abs1[c1] r2 + abs1[c2] r1 + r1 r2}];
bSq[a_] := bMul[a, a];
bScale[{c_, r_}, q_] := bRound[{q c, Abs[q] r}];
bInv[{c_, r_}] := Module[{lo = Max[Abs[Re[c]], Abs[Im[c]]], ci},
   If[lo <= r, Return[$Failed]];
   ci = 1/c;                                               (* exact *)
   (* |1/(c+d) - 1/c| = |d| / (|c| |c + d|) <= r / (lo (lo - r)) *)
   bRound[{ci, r/(lo (lo - r))}]];
bDiv[a_, b_] := Module[{ib = bInv[b]}, If[ib === $Failed, $Failed, bMul[a, ib]]];
bPow[a_, k_Integer] := Which[k == 0, {1, 0}, k < 0, Module[{ia = bInv[a]}, If[ia === $Failed, $Failed, bPow[ia, -k]]],
   k == 1, a, EvenQ[k], bSq[bPow[a, k/2]], True, bMul[a, bPow[a, k - 1]]];
bConj[{c_, r_}] := {Conjugate[c], r};
bRe[{c_, r_}] := {Re[c], r}; bIm[{c_, r_}] := {Im[c], r};
bAbsUp[{c_, r_}] := absUpC[c] + r;
bAbsLow[{c_, r_}] := Max[0, absLowC[c] - r];
bLowRe[{c_, r_}] := Re[c] - r; bUpRe[{c_, r_}] := Re[c] + r; bLowIm[{c_, r_}] := Im[c] - r; bUpIm[{c_, r_}] := Im[c] + r;
bSignRe[a_] := Which[bLowRe[a] > 0, 1, bUpRe[a] < 0, -1, True, 0];
bSignIm[a_] := Which[bLowIm[a] > 0, 1, bUpIm[a] < 0, -1, True, 0];
(* v2: the predicates refuse non-balls (a junk argument used to leave them unevaluated: neither True nor False) *)
bContains[a_, x_] := If[ballQ[a] && ExactNumberQ[x], Module[{c = a[[1]], r = a[[2]]}, (Re[x - c]^2 + Im[x - c]^2 <= r^2)], vtFail["bContains of a non-ball or an inexact point"]];
bDisjoint[a_, b_] := If[ballQ[a] && ballQ[b], Module[{c1 = a[[1]], r1 = a[[2]], c2 = b[[1]], r2 = b[[2]]}, ((Re[c1 - c2]^2 + Im[c1 - c2]^2) > (r1 + r2)^2)], vtFail["bDisjoint of a non-ball"]];
bSubset[a_, b_] := If[ballQ[a] && ballQ[b], Module[{c1 = a[[1]], r1 = a[[2]], c2 = b[[1]], r2 = b[[2]]}, (r2 >= r1 && (Re[c1 - c2]^2 + Im[c1 - c2]^2) <= (r2 - r1)^2)], vtFail["bSubset of a non-ball"]];
bUnion[{c1_, r1_}, {c2_, r2_}] := {c1, rUp[Max[r1, absUpC[c2 - c1] + r2]]};
bN[{c_, r_}, d_: 20] := N[c, d]; bRad[{c_, r_}] := N[r];

(* ------------------------------ pi ------------------------------ *)
$piCache = <||>;
bPi[] := Lookup[$piCache, $VTBits, $piCache[$VTBits] = Module[{bits = $VTBits + 64, atanInv, s1, s2},
     (* arctan(1/x) = sum_{k>=0} (-1)^k / ((2k+1) x^(2k+1)); alternating, decreasing: |remainder| <= first omitted term *)
     atanInv[x_] := Module[{K = Ceiling[bits/(2 Log2[x])] + 2, s},
       s = Sum[(-1)^k/((2 k + 1) x^(2 k + 1)), {k, 0, K}];
       {s, 1/((2 K + 3) x^(2 K + 3))}];
     s1 = atanInv[5]; s2 = atanInv[239];
     bRound[{16 s1[[1]] - 4 s2[[1]], 16 s1[[2]] + 4 s2[[2]]}]]];

(* ------------------------------ exp, cos, sin of exact reals ------------------------------ *)
(* series of exp(y), |y| <= 1/8, exact rational y: sum_{j<=J} y^j/j! with |remainder| <= |y|^(J+1)/(J+1)! * 2 *)
expSeries[y_] := Module[{J = 1, term = 1, s = 1, ay = Abs[y], bnd},
   bnd = 2^(-$VTBits - 20);
   While[True, term = term y/J; s = s + term; If[Abs[term] ay/(J + 1) 2 <= bnd, Break[]]; J++];
   bRound[{s, rUp[2 Abs[term] ay/(J + 1)]}]];
bExpR[x_] := Module[{k, y, b},
   If[! (MatchQ[x, _Integer | _Rational] && Abs[x] <= 10^6), vtFail["bExpR needs an exact real |x| <= 10^6"]];   (* v2 *)
   If[x == 0, Return[{1, 0}]];
   k = Max[0, expo[x] + 3];                                 (* |x| / 2^k < 1/4 (v2: comment corrected; expSeries needs only |y| <= (J+2)/2) *)
   y = x/2^k;
   b = expSeries[y];
   Do[b = bSq[b], {k}];
   b];
expUpR[x_] := Module[{b = bExpR[x]}, Re[b[[1]]] + b[[2]]];
(* cos/sin of exact z with |z| <= 1/8: alternating series *)
cosSinSeries[z_] := Module[{c = 1, s = z, tc = 1, ts = z, j = 1, bnd = 2^(-$VTBits - 20), az = Abs[z]},
   While[True,
    tc = -tc z^2/((2 j - 1) (2 j)); ts = -ts z^2/((2 j) (2 j + 1)); c = c + tc; s = s + ts;
    If[Abs[tc] az^2 <= bnd && Abs[ts] az^2 <= bnd, Break[]]; j++];
   (* the next terms are bounded by |tc| z^2/((2j+1)(2j+2)) resp. |ts| z^2/((2j+2)(2j+3)), alternating decreasing *)
   {bRound[{c, rUp[Abs[tc] az^2]}], bRound[{s, rUp[Abs[ts] az^2]}]}];
bCosSinR[x_?NumericQ] := bCosSinR[{x, 0}];
bCosSinR[{x_, rx_}] := Module[{pi = bPi[], k, y, m, z, cs, c, s},
   If[! (MatchQ[x, _Integer | _Rational] && MatchQ[rx, _Integer | _Rational] && rx >= 0), vtFail["bCosSinR needs a REAL argument (exact, or a real ball)"]];   (* v2: the 1-Lipschitz radius argument holds on R only *)
   (* y = x - 2 pi k as a real ball *)
   k = Round[x/(2 Re[pi[[1]]])];
   y = bSub[{x, rx}, bScale[pi, 2 k]];
   m = Max[0, expo[Re[y[[1]]]] + 3];
   z = Re[y[[1]]]/2^m;
   cs = cosSinSeries[z]; {c, s} = cs;
   Do[{c, s} = {bSub[bScale[bSq[c], 2], {1, 0}], bScale[bMul[s, c], 2]}, {m}];
   (* the radius of y: |cos(y + d) - cos y| <= |d| *)
   {{c[[1]], rUp[c[[2]] + y[[2]]]}, {s[[1]], rUp[s[[2]] + y[[2]]]}}];
bCis2Pi[q_] := Module[{cs = bCosSinR[bScale[bPi[], 2 q]]}, bRound[{cs[[1, 1]] + I cs[[2, 1]], cs[[1, 2]] + cs[[2, 2]]}]];
(* log of an exact positive rational: log x = k log 2 + 2 atanh(z), z = (y - 1)/(y + 1), y = x/2^k in [1/2, 2), |z| <= 1/3;
   atanh(z) = sum_j z^(2j+1)/(2j+1), remainder <= |z|^(2J+3)/((2J+3)(1 - z^2)); log 2 = 2 atanh(1/3) *)
atanhSeries[z_] := Module[{s = z, term = z, j = 0, z2 = z^2, bnd = 2^(-$VTBits - 20)},
   While[Abs[term] Abs[z2]/(1 - z2) > bnd, j++; term = term z2; s = s + term/(2 j + 1)];
   bRound[{s, rUp[Abs[term z2]/((2 j + 3) (1 - z2))]}]];
$log2Cache = <||>;
bLog2[] := Lookup[$log2Cache, $VTBits, $log2Cache[$VTBits] = bScale[atanhSeries[1/3], 2]];
bLogR[x_] := Module[{k, y},
   If[! (MatchQ[x, _Integer | _Rational] && x > 0), vtFail["bLogR needs an exact positive rational"]];   (* v2: the frozen loop never ended for x <= 0 *)
   If[x == 1, Return[{0, 0}]];
   k = expo[x]; y = x/2^k;                                    (* y in [1/2, 2) up to the expo convention *)
   While[y >= 2, y = y/2; k++]; While[y < 1/2, y = 2 y; k--];
   bAdd[bScale[bLog2[], k], bScale[atanhSeries[(y - 1)/(y + 1)], 2]]];
(* exp of a complex ball {c, r}: exp(c) (1 + D(0, e^r - 1)) *)
bExp[{c_, r_}] := If[r > 1 || Abs[Re[c]] > 10^4, $Failed, bExp0[{c, r}]];   (* a huge radius or real part would make exp astronomically long *)
bExp0[{c_, r_}] := Module[{er = bExpR[Re[c]], cs = bCosSinR[Im[c]], e0, rho},
   e0 = bMul[er, bRound[{cs[[1, 1]] + I cs[[2, 1]], cs[[1, 2]] + cs[[2, 2]]}]];
   If[r == 0, Return[e0]];
   rho = expUpR[r] - 1;
   bRound[{e0[[1]], e0[[2]] + (absUpC[e0[[1]]] + e0[[2]]) rho}]];

(* ------------------------------ fgv: fixed-point Gaussian vectors ------------------------------ *)
fgvLength[{mr_, _, _, _}] := Length[mr];
maxBL[mr_, mi_] := Max[0, Max[BitLength[mr]], Max[BitLength[mi]]];
fgvNorm[{mr_, mi_, e_, r_}] := Module[{s = maxBL[mr, mi] - $VTBits},
   If[s <= 0, Return[{mr, mi, e, rUp[r]}]];
   {BitShiftRight[mr, s], BitShiftRight[mi, s], e + s, rUp[r + 2 2^(e + s)]}];
(* common exponent for a list of exact complex numbers: E = max expo - $VTBits *)
fgvFromExact[{}] := {{}, {}, 0, 0};
fgvFromExact[xs_List] := Module[{E0, re = Re[xs], im = Im[xs], mr, mi, er},
   E0 = Max[expo /@ Join[re, im]];
   If[E0 === -Infinity, Return[{ConstantArray[0, Length[xs]], ConstantArray[0, Length[xs]], 0, 0}]];   (* exact zero (tmAdd/fgvAdd short-circuit on exact zeros, so its exponent never dominates an alignment) *)
   E0 = E0 - $VTBits;
   mr = Round[re 2^-E0]; mi = Round[im 2^-E0];
   er = Max[Abs[re - mr 2^E0] + Abs[im - mi 2^E0]];
   {mr, mi, E0, rUp[er]}];
fgvFromBalls[bs_List] := If[bs === {}, {{}, {}, 0, 0}, Module[{v = fgvFromExact[bs[[All, 1]]]}, {v[[1]], v[[2]], v[[3]], rUp[v[[4]] + Max[bs[[All, 2]]]]}]];
fgvBall[{mr_, mi_, e_, r_}, k_] := {(mr[[k]] + I mi[[k]]) 2^e, r};
fgvToBalls[v_] := Table[fgvBall[v, k], {k, fgvLength[v]}];
fgvPart[{mr_, mi_, e_, r_}, idx_] := {mr[[idx]], mi[[idx]], e, r};
fgvTake[{mr_, mi_, e_, r_}, spec_] := {Take[mr, spec], Take[mi, spec], e, r};
fgvAbsList[{mr_, mi_, e_, r_}] := (Abs[mr] + Abs[mi]) 2^e;
fgvMaxAbs[{mr_, mi_, e_, r_}] := Max[Abs[mr] + Abs[mi]] 2^e + r;
fgvMul[{ar_, ai_, ea_, ra_}, {br_, bi_, eb_, rb_}] := Module[{pr, pi, Ma, Mb},
   pr = ar br - ai bi; pi = ar bi + ai br;
   Ma = Max[Abs[ar] + Abs[ai]] 2^ea; Mb = Max[Abs[br] + Abs[bi]] 2^eb;
   fgvNorm[{pr, pi, ea + eb, Ma rb + Mb ra + ra rb}]];
fgvMulBall[{ar_, ai_, ea_, ra_}, {c_, rc_}] := Module[{cv = fgvFromExact[{c}], br, bi, eb, rb, pr, pi, Ma, Mb},
   br = cv[[1, 1]]; bi = cv[[2, 1]]; eb = cv[[3]]; rb = cv[[4]] + rc;
   pr = ar br - ai bi; pi = ar bi + ai br;
   Ma = Max[Abs[ar] + Abs[ai]] 2^ea; Mb = (Abs[br] + Abs[bi]) 2^eb;
   fgvNorm[{pr, pi, ea + eb, Ma rb + Mb ra + ra rb}]];
align[{ar_, ai_, ea_, ra_}, E_] := If[ea >= E, {ar 2^(ea - E), ai 2^(ea - E), E, ra}, {BitShiftRight[ar, E - ea], BitShiftRight[ai, E - ea], E, ra + 2 2^E}];
fgvAdd[a_, b_] := Module[{E = Max[a[[3]], b[[3]]], A, B},
   If[zeroQ[a], Return[b, Module]]; If[zeroQ[b], Return[a, Module]];
   A = align[a, E]; B = align[b, E];
   fgvNorm[{A[[1]] + B[[1]], A[[2]] + B[[2]], E, A[[4]] + B[[4]]}]];
fgvTotal[{mr_, mi_, e_, r_}] := bRound[{(Total[mr] + I Total[mi]) 2^e, Length[mr] r}];
fgvDotInt[w_, {mr_, mi_, e_, r_}] := bRound[{(w . mr + I w . mi) 2^e, Total[Abs[w]] r}];

(* ------------------------------ tm: Taylor models on the unit disc ------------------------------ *)
tmDeg[{mr_, _, _, _}] := Length[mr] - 1;
tmRem[t_] := t[[4]];
tmConst[{c_, r_}, n_] := Module[{v = fgvFromExact[{c}]}, {PadRight[v[[1]], n + 1], PadRight[v[[2]], n + 1], v[[3]], rUp[v[[4]] + r]}];
tmVar[n_] := If[IntegerQ[n] && n >= 1, {PadRight[{0, 1}, n + 1], ConstantArray[0, n + 1], 0, 0}, vtFail["tmVar needs a degree >= 1"]];   (* v2: tmVar[0] claimed s = 0 *)
tmFromBalls[bs_List, r_] := Module[{v = fgvFromBalls[bs]},
   (* each coefficient error <= v[[4]] (absolute); on the disc the polynomial error <= (n+1) v[[4]] *)
   {v[[1]], v[[2]], v[[3]], rUp[Length[bs] v[[4]] + r]}];
tmCoef[{mr_, mi_, e_, r_}, k_] := {(mr[[k + 1]] + I mi[[k + 1]]) 2^e, 0};
tmNormP[{mr_, mi_, e_, r_}] := Total[Abs[mr] + Abs[mi]] 2^e;
tmNorm[t_] := tmNormP[t] + t[[4]];
tmNormTail[{mr_, mi_, e_, r_}] := Total[Rest[Abs[mr] + Abs[mi]]] 2^e;
tmNormalize[{mr_, mi_, e_, r_}] := Module[{s = maxBL[mr, mi] - $VTBits},
   If[s <= 0, Return[{mr, mi, e, rUp[r]}]];
   (* each coefficient loses < 2 units of 2^(e+s); on the disc at most (n+1) * 2 * 2^(e+s) *)
   {BitShiftRight[mr, s], BitShiftRight[mi, s], e + s, rUp[r + 2 Length[mr] 2^(e + s)]}];
tmAlign[{ar_, ai_, ea_, ra_}, E_] := If[ea >= E, {ar 2^(ea - E), ai 2^(ea - E), E, ra},
   {BitShiftRight[ar, E - ea], BitShiftRight[ai, E - ea], E, ra + 2 Length[ar] 2^E}];
zeroQ[{mr_, mi_, e_, r_}] := r == 0 && AllTrue[mr, # == 0 &] && AllTrue[mi, # == 0 &];
tmAdd[a_, b_] := Module[{E = Max[a[[3]], b[[3]]], A, B},
   If[zeroQ[a], Return[b, Module]]; If[zeroQ[b], Return[a, Module]];
   A = tmAlign[a, E]; B = tmAlign[b, E];
   tmNormalize[{A[[1]] + B[[1]], A[[2]] + B[[2]], E, A[[4]] + B[[4]]}]];
tmNeg[{mr_, mi_, e_, r_}] := {-mr, -mi, e, r};
tmSub[a_, b_] := tmAdd[a, tmNeg[b]];
tmAddRem[{mr_, mi_, e_, r_}, rr_] := If[MatchQ[rr, _Integer | _Rational] && rr >= 0, {mr, mi, e, rUp[r + rr]}, vtFail["tmAddRem needs an exact increment >= 0"]];   (* v2 *)
tmConj[{mr_, mi_, e_, r_}] := {mr, -mi, e, r};
tmReP[a_] := tmScale[tmAdd[a, tmConj[a]], 1/2];
tmImP[a_] := Module[{d = tmSub[a, tmConj[a]]}, (* Im part: (a - conj a)/(2i) = -i (a - conj a)/2, i.e. multiply by -i/2 *) {d[[2]], -d[[1]], d[[3]] - 1, d[[4]]/2}];
conv[a_, b_] := ListConvolve[a, b, {1, -1}, 0];
tmMul[{ar_, ai_, ea_, ra_}, {br_, bi_, eb_, rb_}] := Module[{n = Length[ar] - 1, pr, pi, e = ea + eb, drop, na, nb},
   pr = conv[ar, br] - conv[ai, bi]; pi = conv[ar, bi] + conv[ai, br];
   drop = Total[Abs[Drop[pr, n + 1]] + Abs[Drop[pi, n + 1]]] 2^e;
   na = Total[Abs[ar] + Abs[ai]] 2^ea; nb = Total[Abs[br] + Abs[bi]] 2^eb;
   tmNormalize[{Take[pr, n + 1], Take[pi, n + 1], e, na rb + nb ra + ra rb + drop}]];
tmMulBall[t_, {c_, rc_}] := tmMul[t, tmConst[{c, rc}, tmDeg[t]]];
tmAddBall[t_, b_] := tmAdd[t, tmConst[b, tmDeg[t]]];
tmScale[{mr_, mi_, e_, r_}, q_] /; (ExactNumberQ[q] || vtFail["tmScale needs an exact factor"]) := Module[{qr = Re[q], qi = Im[q], d, nr, ni},   (* v2: an inexact q gave err = 0 *)
   (* exact rational scaling: put q = (qr + i qi) with a common denominator 2^k * odd; multiply mantissas by numerators and
      divide by the odd part with rounding *)
   d = LCM[Denominator[qr], Denominator[qi]];
   nr = qr d; ni = qi d;                                    (* integers *)
   Module[{pr = mr nr - mi ni, pi = mr ni + mi nr, k = IntegerExponent[d, 2], odd, qr2, qi2, err},
    odd = d/2^k;
    qr2 = Round[pr 2^32/odd]; qi2 = Round[pi 2^32/odd];     (* keep 32 extra bits before dividing by the odd part *)
    err = If[odd == 1, 0, Length[mr] 2 2^(e - k - 32)];
    tmNormalize[{qr2, qi2, e - k - 32, absUpC[q] r + err}]]];
(* exp of a TM: exp(c0) * exp(b), b = a - c0.  exp(b) = exp(b/2^k)^(2^k) with ||b/2^k|| < 1/8 (v2: comment corrected); the series of exp(b/2^k) is
   summed to J terms, the tail bounded by x^(J+1)/(J+1)! e^x (x = ||b/2^k||, including the remainder), then squared k times
   (TM products carry all errors).  J is chosen so that the tail is below 2^-$VTTailBits relative. *)
tmExp[a_, J0_: Automatic] := Module[{n = tmDeg[a], c0, b, nb, k, x, J, s, e0, tail},
   c0 = tmCoef[a, 0];
   b = tmSub[a, tmConst[c0, n]];
   nb = tmNorm[b];
   k = If[nb == 0, 0, Max[0, expo[nb] + 4]];
   b = tmScale[b, 1/2^k]; x = tmNorm[b];
   J = If[J0 === Automatic, Module[{j = 1, t = N[x]}, While[t N[x]/(j + 1) > 2.^(-$VTTailBits) && j < 400, j++; t = t N[x]/j]; j + 1], J0];
   (* Horner: 1 + b(1 + b/2(1 + b/3(...))) *)
   s = tmConst[{1, 0}, n];
   Do[s = tmAddBall[tmScale[tmMul[b, s], 1/j], {1, 0}], {j, J, 1, -1}];
   tail = Module[{xu = rUp[x]}, xu^(J + 1)/(J + 1)! expUpR[xu]];      (* rUp[x] >= x: still an upper bound, with small numbers *)
   s = tmAddRem[s, rUp[tail]];
   Do[s = tmMul[s, s], {k}];
   e0 = bExp[c0];
   If[e0 === $Failed, vtFail["tmExp: exp of the constant coefficient failed (|Re c0| > 10^4)"]];   (* v2: was an unevaluated tmMulBall[.., $Failed] *)
   tmMulBall[s, e0]];
(* log(1 + x) for a TM x with ||x|| < 1: sum_{j<=J} (-1)^(j+1) x^j/j, tail <= ||x||^(J+1)/((J+1)(1 - ||x||)) *)
tmLog1p[x_] := Module[{n = tmDeg[x], nx = tmNorm[x], J, s},
   If[nx >= 1, Return[$Failed]];
   If[nx > 15/16, Return[$Failed]];
   J = Max[2, Ceiling[($VTTailBits Log[2.] - Log[1 - N[nx]])/(-Log[N[nx]])] + 2];     (* numeric choice; the tail bound below is exact *)
   (* Horner: x (1 - x (1/2 - x (1/3 - ...))) : s_J = 1/J, s_j = 1/j - x s_{j+1}; result = x s_1 *)
   s = tmConst[{1/J, 0}, n];
   Do[s = tmSub[tmConst[{1/j, 0}, n], tmMul[x, s]], {j, J - 1, 1, -1}];
   tmAddRem[tmMul[x, s], Module[{nu = rUp[nx]}, rUp[nu^(J + 1)/((J + 1) (1 - nu))]]]];
(* evaluation at a ball s with |s| <= 1 (Horner in ball arithmetic) *)
tmEval[{mr_, mi_, e_, r_}, sb_] := Module[{n = Length[mr] - 1, acc},
   If[! (ballQ[sb] && sb[[2]] <= 1 && Re[sb[[1]]]^2 + Im[sb[[1]]]^2 <= (1 - sb[[2]])^2), vtFail["tmEval needs an s-ball inside the closed unit disc"]];   (* v2: the remainder holds only there (exact test |c| + r <= 1) *)
   acc = {(mr[[n + 1]] + I mi[[n + 1]]) 2^e, 0};
   Do[acc = bAdd[bMul[acc, sb], {(mr[[k + 1]] + I mi[[k + 1]]) 2^e, 0}], {k, n - 1, 0, -1}];
   {acc[[1]], rUp[acc[[2]] + r]}];
tmPolyN[{mr_, mi_, e_, r_}, d_: 10] := N[(mr + I mi) 2^e, d];
tmDrop0[{mr_, mi_, e_, r_}] := {ReplacePart[mr, 1 -> 0], ReplacePart[mi, 1 -> 0], e, r};
tmTruncTo[{mr_, mi_, e_, r_}, n_] := If[Length[mr] <= n + 1, {PadRight[mr, n + 1], PadRight[mi, n + 1], e, r},
   {Take[mr, n + 1], Take[mi, n + 1], e, rUp[r + Total[Abs[Drop[mr, n + 1]] + Abs[Drop[mi, n + 1]]] 2^e]}];
(* exact re-centring: coefficients of P(s0 + sig u) in u; exact rational s0, sig; the remainder stays valid when the new disc
   |u| <= 1 maps into the old one (|s0| + |sig| <= 1) *)
tmRecenter[{mr_, mi_, e_, r_}, s0_, sig_] := Module[{n = Length[mr] - 1, c = (mr + I mi), newc},
   If[Abs[s0] + Abs[sig] > 1, Return[$Failed]];
   newc = Table[If[j == 0, 1, sig^j] Sum[c[[k + 1]] Binomial[k, j] If[k == j, 1, s0^(k - j)], {k, j, n}], {j, 0, n}];   (* v2: no 0^0 when sig = 0 *)
   Module[{v = fgvFromExact[newc 2^e]}, {v[[1]], v[[2]], v[[3]], rUp[r + Length[newc] v[[4]]]}]];
(* v2: f/s for the members f of A.  The polynomial part is divided exactly (P(0) = 0 is CHECKED: the constant mantissas must be exactly 0).
   The remainder r is kept: for a member f with f(0) = 0 the function h = f - P is analytic on the disc, |h| <= r and h(0) = 0, so
   |h(s)/s| <= r (Schwarz's lemma applied to h/r).  f(0) = 0 is a property of the functions the CALLER represents and must be proved there
   (vtrack-start: F = log(1 + R s V/L0) vanishes at s = 0).  Without f(0) = 0 use tmShiftDivGen. *)
tmShiftDiv[A : {mr_, mi_, e_, r_}] := If[mr[[1]] === 0 && mi[[1]] === 0, {Append[Rest[mr], 0], Append[Rest[mi], 0], e, r},
   vtFail["tmShiftDiv: the constant mantissa is not exactly 0"]];
(* v2: (f(s) - f(0))/s for every member (no condition): (P - P(0))/s exactly, plus (h - h(0))/s with |h - h(0)| <= 2 r vanishing at 0 *)
tmShiftDivGen[{mr_, mi_, e_, r_}] := {Append[Rest[mr], 0], Append[Rest[mi], 0], e, rUp[2 r]};

End[];
EndPackage[];
