(* ::Package:: *)
(* vt-core.wl -- the validated tracker core (rank-generic).

   INPUT: the critical-value polynomial D(Lambda; t) = sum_{m=0}^{deg} a_m(t) Lambda^m with a_m(t) = sum_{|M| <= K_m} B_{m,M} e^{M t},
   B_{m,-M} = conj(B_{m,M}), the B's given as balls (coef-assemble.wls).  Its roots are the critical values u_b(t).
   SUBINTERVAL = the complex disc |t - tm| <= rho, parameter s = (t - tm)/rho in the closed unit disc; the DECIDED interval is the
   real segment s in [-1/2, 1/2].  All objects are Taylor models (TM, vt-arith.wl) on the unit s-disc.
   (1) COEFFICIENT TMs: a_m(tm + rho s) = sum_M B_M e^{M tm} sum_j (M rho s)^j/j!: coefficient j = (rho^j/j!) sum_M M^j w_M,
       w_M = B_M e^{M tm}; remainder <= sum_M |w_M| (|M| rho)^(n+1)/(n+1)! e^{|M| rho} (Taylor remainder of the exponential).
   (2) ROOT TMs in the log variable L = log u: g(L, s) = sum_m A_m(s) e^{m L}.  TM-KRAWCZYK: with a polynomial predictor P(s), a
       polynomial preconditioner C(s) (both from non-rigorous series Newton) and the tube U = P + D(0, eps):
         eta = || C g(P) ||,  kappa = || 1 - C g_L(U) ||;  if eta + kappa eps < eps then for EVERY s in the unit disc g(., s) has
       exactly one zero L(s) in the disc |L - P(s)| <= eps, and that zero satisfies |L(s) - P(s)| <= eta + kappa eps (v2: statement
       made precise).  Proof: N(L) = L - C(s) g(L, s) is holomorphic in L; by the mean value inequality on the convex disc
       |N(L1) - N(L2)| <= kappa |L1 - L2|, and |N(L) - P| <= eta + kappa eps < eps, so N maps the disc into itself and is a contraction:
       one fixed point; kappa < 1 gives C g_L != 0, so C != 0 and the fixed points are exactly the zeros of g in the disc.  L is
       analytic in s (holomorphic implicit function theorem, g_L != 0) and u = e^L is a SIMPLE root of D(., t).
       v2 NOTE: P and C are the predictor series ROUNDED by exactTM (remainder dropped); this is legitimate because every enclosure
       (EP, G0, R, EU, GL, K1) is computed for the instance centred on that rounded P and that rounded C, so the test is a test about P, C.
       COUNTING (v2: written out; used by vtrack-job's continuity/distinctness logic): the job certifies the seven tube values pairwise
       distinct modulo 2 pi i (exp-disjoint balls) at ONE point s = -1/2.  Each root branch is simple on the whole disc; the set where two
       continuous branches coincide is open (implicit function theorem at a simple root) and closed, hence empty on the connected disc
       once it misses one point.  D has degree exactly 7 (a_7 = 2916 exactly, K_7 = 0; certified by rigour/coef exact-cert), so the
       seven distinct branches are ALL the roots of D(., t) for every t of the disc.
       e7r (comment only, findings core F2, events F5): for E7 read "eight" for "seven": D has formal degree 8 (nine coefficient lists;
       a_8 = -27648 exactly, K_8 = 0, in the exact coefficient file and its balls), the job certifies the eight tube values (nLab = 8)
       and checks nLab = deg before it starts (vtrack-job.wls, e7r); the exponents are M = step k with step 1/2 (see "e7" below).
   (3) EVENT FUNCTIONS are imaginary parts of analytic TMs, h(s) = Im G(s) on real s, represented by the analytic TM
       H = (G - Gc)/(2i) (Gc = the conjugate TM), which has REAL polynomial coefficients.  With P_H its polynomial and r_H its remainder:
         h(s) in P_H(s) + [-r_H, r_H]  and  |h'(s) - P_H'(s)| <= r_H/(1 - |s|) <= 2 r_H  for s in [-1/2, 1/2]   (Cauchy).
       EXCLUDED on [sa, sb]: the range of P_H over [sa, sb] (re-centred exact polynomial, l1 bound) plus r_H excludes 0.
       UNIQUE ZERO on [sa, sb]: certified opposite signs at sa and sb and P_H' + [-2 r_H, 2 r_H] excluding 0 on [sa, sb]
       (strict monotonicity); the zero is then enclosed by bisection on certified signs.
       v2 PRECONDITIONS (now checked): -1 <= sa <= sb <= 1 (VTCRange), max(|sa|, |sb|) < 1 (VTCDerRange); and the Cauchy term needs H to
       enclose an ANALYTIC function (an analytic TM such as the certified L TMs and TMs derived from them by +, -, *, conj*, Re/Im parts),
       not a pointwise family.                                                                                                    *)

If[! MemberQ[$Packages, "VTArith`"], Global`pkgGet[DirectoryName[$InputFileName] <> "vt-arith.wl"]];

BeginPackage["VTCore`", {"VTArith`"}];
VTCInit::usage = "VTCInit[coefData] stores the coefficient data <|B -> {{B_{m,0..K_m} balls}..}, K -> {K_m}, deg|>.";
VTCData::usage = "VTCData";
VTCCoefTMs::usage = "VTCCoefTMs[tm, rho, n] = {A_0 .. A_deg}: rigorous TMs of a_m(tm + rho s) on the unit disc.";
VTCCoefNum::usage = "VTCCoefNum[t, p] = the coefficients a_m(t) as bignum numbers (centres; non-rigorous, for predictors).";
VTCRootsNum::usage = "VTCRootsNum[t, p] = the roots of D(.; t) (bignum, non-rigorous).";
VTCSeriesNewtonL::usage = "VTCSeriesNewtonL[Aser, L0, n, p] = the series of L = log u of the root near e^L0 (bignum; non-rigorous predictor) and the preconditioner series.";
VTCRootTM::usage = "VTCRootTM[Atm, L0, n, opts] = <|ok, L -> TM of log u on the unit disc, eta, kappa, eps|> (rigorous TM-Krawczyk).";
VTCImTM::usage = "VTCImTM[G] = the analytic TM (G - conj TM)/(2i) (real coefficients; equals Im G on the real segment).";
VTCReTM::usage = "VTCReTM[G] = (G + conj TM)/2.";
VTCRange::usage = "VTCRange[H, sa, sb] = {lo, hi}: exact rational bounds of h = Im-type real TM H on the real segment [sa, sb] (subset of [-1/2, 1/2]).";
VTCDerRange::usage = "VTCDerRange[H, sa, sb] = {lo, hi} bounds of h' on [sa, sb] (Cauchy bound for the remainder derivative).";
VTCSign::usage = "VTCSign[H, s] = certified sign (1, -1, or 0 = undecided) of h at the exact point s.";
VTCDecide::usage = "VTCDecide[H, sa, sb, opts] = <|type -> excluded | zero | undecided, zero -> {slo, shi}, dir -> sign of h' at the zero, pieces|>.";
(* v2: the dead usage VTCNormTail (no definition) is removed *)

Begin["`Private`"];
VTCInit[cd_Association] := (VTCData = cd; cd);

(* ------------------------------ (1) coefficient TMs ------------------------------ *)
(* fgv of the powers E^0 .. E^K by doubling: [1, E], then P ++ E^L P *)
fgvConcat[a_, b_] := Module[{E = Max[a[[3]], b[[3]]], A, B},
   A = VTArith`Private`align[a, E]; B = VTArith`Private`align[b, E];
   fgvNorm[{Join[A[[1]], B[[1]]], Join[A[[2]], B[[2]]], E, Max[A[[4]], B[[4]]]}]];
(* powers [1, E, .., E^K] for |E| <= 1 ONLY (a decreasing sequence: the common exponent is that of 1, so every step multiplies
   well-represented large entries; the last doubling only multiplies the needed part) *)
powFgv[Eb_, K_] := Module[{P = If[K == 0, fgvFromBalls[{{1, 0}}], fgvFromBalls[{{1, 0}, Eb}]], EL = bSq[Eb], L = 2},
   While[L < K + 1, P = fgvConcat[P, fgvMulBall[fgvTake[P, Min[L, K + 1 - L]], EL]]; L = Min[2 L, K + 1]; EL = bSq[EL]];
   P];
(* the B's as fgvs over M = -K..K (B_{-M} = conj B_M), cached per $VTBits *)
bFgv[m_] := Lookup[VTCData, "bf" <> ToString[m] <> "_" <> ToString[$VTBits], Module[{Km = VTCData["K"][[m + 1]], Bm = VTCData["B"][[m + 1]], v},
    v = fgvFromBalls[Join[Reverse[bConj /@ Rest[Bm]], Bm]];
    VTCData["bf" <> ToString[m] <> "_" <> ToString[$VTBits]] = v; v]];
(* e7: exponent STEP: a_m(t) = sum_{k = -K_m..K_m} B_{m,k} e^{step k t}, step = VTCData["step"] (default 1: the E6 files); E7 has step 1/2 (q = e^{t/2}).
   With M = step k every formula below is the E6 one: w_k = B_k e^{step k tm}, coefficient j = (rho^j/j!) sum_k (step k)^j w_k, remainder
   sum_k |w_k| (|step k| rho)^(n+1)/(n+1)! e^{step K_m rho}. *)
VTCCoefTMs[tm_, rho_, n_] := Module[{deg = VTCData["deg"], K = VTCData["K"], st = Lookup[VTCData, "step", 1], Kmax, Ep, Em, res},
   (* v2: the tail bound e^{|M| rho} <= e^{K_m rho} needs rho >= 0; rho < 0 gave an invalid TM (attack X13) *)
   If[! (MatchQ[tm, _Integer | _Rational] && MatchQ[rho, _Integer | _Rational] && rho > 0 && IntegerQ[n] && n >= 1), Print["VTCCoefTMs: tm, rho must be exact, rho > 0, n a positive integer"]; Abort[]];
   Kmax = Max[K];
   If[! MatchQ[st, _Integer | _Rational] || st <= 0, Print["VTCCoefTMs: the exponent step must be an exact positive rational"]; Abort[]];   (* e7 *)
   Ep = bExpR[st tm]; Em = bExpR[-st tm];   (* e7: E = e^{step tm} *)
   res = Table[Module[{Km = K[[m + 1]], Ms, wf, coefs, absw, rem},
      Ms = st Range[-Km, Km];   (* e7: the exponents M = step k *)
      (* w_M = B_M e^{M tm} *)
      (* E^M for M = -Km..Km, built per m (its own common exponent) *)
      Module[{pM = powFgv[Em, Km], pP, pw},
       (* E^M = E^Km E^{-(Km - M)}: the increasing powers from the decreasing ones times the precise scalar e^{Km tm} *)
       pP = fgvMulBall[pM, bExpR[Km st tm]];   (* e7 *) pP = {Reverse[pP[[1]]], Reverse[pP[[2]]], pP[[3]], pP[[4]]};
       pw = fgvConcat[{Reverse[Rest[pM[[1]]]], Reverse[Rest[pM[[2]]]], pM[[3]], pM[[4]]}, pP];
       wf = fgvMul[bFgv[m], pw]];
      coefs = Table[bScale[fgvDotInt[If[j == 0, 1 + 0 Ms, Ms^j], wf], rho^j/j!], {j, 0, n}];
      absw = fgvAbsList[wf] + wf[[4]];
      rem = Total[absw ((Abs[Ms] rho)^(n + 1)/(n + 1)!)] expUpR[Km st rho];      (* e^{|M| rho} <= e^{step K_m rho}  (e7) *)
      tmFromBalls[coefs, rUp[rem]]], {m, 0, deg}];
   res];
VTCCoefNum[t_, p_] := Module[{deg = VTCData["deg"], K = VTCData["K"], B = VTCData["B"], st = Lookup[VTCData, "step", 1]},   (* e7: step *)
   Table[Module[{Km = K[[m + 1]], Bm = N[B[[m + 1, All, 1]], p]}, Bm[[1]] + Sum[Bm[[M + 1]] Exp[st M t] + Conjugate[Bm[[M + 1]]] Exp[-st M t], {M, 1, Km}]], {m, 0, deg}]];
VTCRootsNum[t_, p_] := Module[{c = VTCCoefNum[t, p + 30]}, \[FormalL] /. NSolve[c . \[FormalL]^Range[0, Length[c] - 1] == 0, \[FormalL], WorkingPrecision -> p]];

(* ------------------------------ (2) root TMs ------------------------------ *)
serMul[a_, b_] := Take[ListConvolve[a, b, {1, -1}, 0], Length[a]];
serExp[p_] := Module[{n = Length[p] - 1, e = ConstantArray[0, Length[p]]}, e[[1]] = Exp[p[[1]]];
   Do[e[[k + 1]] = Sum[j p[[j + 1]] e[[k - j + 1]], {j, 1, k}]/k, {k, 1, n}]; e];
serRecip[a_] := Module[{n = Length[a] - 1, r = ConstantArray[0, Length[a]]}, r[[1]] = 1/a[[1]];
   Do[r[[k + 1]] = -Sum[a[[j + 1]] r[[k - j + 1]], {j, 1, k}]/a[[1]], {k, 1, n}]; r];
(* g(L) and g_L(L) as series, from the coefficient series A (list over m of series) *)
gSer[A_, L_] := Module[{E = serExp[L], acc, der, deg = Length[A] - 1},
   acc = A[[deg + 1]]; der = deg A[[deg + 1]];
   Do[acc = serMul[acc, E] + A[[m + 1]]; If[m >= 1, der = serMul[der, E] + m A[[m + 1]]], {m, deg - 1, 0, -1}];
   {acc, serMul[der, E]}];
VTCSeriesNewtonL[A_, L0_, n_, p_] := Block[{$MinPrecision = p, $MaxPrecision = p}, Module[{L = PadRight[{SetPrecision[L0, p]}, n + 1], g, gl, it},
    (* scalar Newton at s = 0 first *)
    Do[Module[{a0 = A[[All, 1]], u = Exp[L[[1]]], f, fu}, f = a0 . u^Range[0, Length[a0] - 1]; fu = (Range[Length[a0] - 1] Rest[a0]) . u^Range[0, Length[a0] - 2];
       L[[1]] = L[[1]] - f/(u fu)], {8}];
    Do[{g, gl} = gSer[A, L]; L = L - serMul[g, serRecip[gl]], {it, 1, Ceiling[Log2[n + 1]] + 3}];
    {g, gl} = gSer[A, L];
    <|"L" -> L, "C" -> serRecip[gl], "gres" -> Max[Abs[g]]|>]];
exactTM[ser_] := tmFromBalls[Map[bRound[{SetPrecision[#, Infinity], 0}] &, ser], 0];
Options[VTCRootTM] = {"Prec" -> 130, "EpsFactor" -> 4};
VTCRootTM[Atm_, L0_, n_, OptionsPattern[]] := Module[{p = OptionValue["Prec"], Aser, pred, P, C, EP, G0, R, eta, eps0, EU, H, GL, K1, kappa, deg = Length[Atm] - 1, ok, eps},
   Aser = Table[N[(Atm[[m + 1, 1]] + I Atm[[m + 1, 2]]) 2^Atm[[m + 1, 3]], p], {m, 0, deg}];
   pred = VTCSeriesNewtonL[Aser, L0, n, p];
   (* a diverged or jumped predictor (poor guess among clustered roots) is a FAILED root, not an exact conversion of huge numbers *)
   If[! VectorQ[pred["L"], NumericQ] || Max[Abs[pred["L"]]] > 10^4 || Abs[pred["L"][[1]] - L0] > 1/2,   (* g scales like e^(deg Re L) (E6: 7, E7: 8; e7r comment): no absolute residual test *)
    Return[<|"ok" -> False, "why" -> "predictor", "L" -> None, "eta" -> Infinity, "kappa" -> Infinity, "eps" -> Infinity, "pred" -> If[VectorQ[pred["L"], NumericQ], N[pred["L"][[1]]], None], "gres" -> pred["gres"]|>, Module]];
   P = exactTM[pred["L"]]; C = exactTM[pred["C"]];
   EP = tmExp[P];
   G0 = Atm[[deg + 1]]; Do[G0 = tmAdd[tmMul[G0, EP], Atm[[m + 1]]], {m, deg - 1, 0, -1}];
   R = tmMul[C, G0]; eta = tmNorm[R];
   eps0 = rUp[OptionValue["EpsFactor"] eta + 2^(-$VTBits + 60)];
   If[eps0 >= 1/16, Return[<|"ok" -> False, "why" -> "eta too large", "L" -> None, "eta" -> N[eta], "kappa" -> Infinity, "eps" -> N[eps0], "pred" -> pred["L"][[1]], "gres" -> pred["gres"]|>, Module]];   (* before exp(eps0) *)
   EU = tmMulBall[EP, {1, expUpR[eps0] - 1}];
   H = tmScale[Atm[[deg + 1]], deg]; Do[H = tmAdd[tmMul[H, EU], tmScale[Atm[[m + 1]], m]], {m, deg - 1, 1, -1}];
   GL = tmMul[H, EU];
   K1 = tmSub[tmConst[{1, 0}, n], tmMul[C, GL]]; kappa = tmNorm[K1];
   ok = (eta + kappa eps0 < eps0) && eps0 < 1/16;     (* the tube must be much narrower than pi: roots are identified modulo 2 pi i *)
   eps = rUp[eta + kappa eps0];
   <|"ok" -> ok, "L" -> If[ok, {P[[1]], P[[2]], P[[3]], eps}, None], "eta" -> N[eta], "kappa" -> N[kappa], "eps" -> N[eps], "pred" -> pred["L"][[1]], "gres" -> pred["gres"]|>];

(* ------------------------------ (3) real event functions ------------------------------ *)
VTCImTM[G_] := tmImP[G];
VTCReTM[G_] := tmReP[G];
(* v2: the unused helper realCoefs is removed *)
(* range of the polynomial part over [sa, sb]: re-centre exactly at c = (sa + sb)/2 with half-width w, then c0 +- sum_{k>=1} |ck| w^k
   (the imaginary parts, zero in exact arithmetic, are added to the radius) *)
polyRange[{mr_, mi_, e_, r_}, sa_, sb_] := Module[{c = (sa + sb)/2, w = (sb - sa)/2, cr = mr 2^e, ci = mi 2^e, n, nr, ni, rad},
   n = Length[cr] - 1;
   nr = Table[Sum[cr[[k + 1]] Binomial[k, j] If[k == j, 1, c^(k - j)], {k, j, n}], {j, 0, n}];
   ni = Table[Sum[ci[[k + 1]] Binomial[k, j] If[k == j, 1, c^(k - j)], {k, j, n}], {j, 0, n}];
   rad = Sum[Abs[nr[[j + 1]]] w^j, {j, 1, n}] + Abs[ni[[1]]] + Sum[Abs[ni[[j + 1]]] w^j, {j, 1, n}];
   {nr[[1]] - rad, nr[[1]] + rad}];
segQ[sa_, sb_] := MatchQ[sa, _Integer | _Rational] && MatchQ[sb, _Integer | _Rational] && -1 <= sa <= sb <= 1;   (* v2 *)
VTCRange[H_, sa_, sb_] := Module[{pr},
   If[! segQ[sa, sb], Print["VTCRange: the segment must satisfy -1 <= sa <= sb <= 1 (exact)"]; Abort[]];   (* v2 *)
   pr = polyRange[H, sa, sb]; {pr[[1]] - H[[4]], pr[[2]] + H[[4]]}];
derTM[{mr_, mi_, e_, r_}] := {Append[Rest[mr] Range[Length[mr] - 1], 0], Append[Rest[mi] Range[Length[mi] - 1], 0], e, 0};
VTCDerRange[H_, sa_, sb_] := Module[{pr, smax = Max[Abs[sa], Abs[sb]], cb},
   If[! (segQ[sa, sb] && Max[Abs[sa], Abs[sb]] < 1), Print["VTCDerRange: the segment must satisfy -1 < sa <= sb < 1 (exact)"]; Abort[]];   (* v2: 1 - max|s| > 0 *)
   pr = polyRange[derTM[H], sa, sb];
   cb = H[[4]]/(1 - smax);                       (* |R'(s)| <= r/(1 - |s|) *)
   {pr[[1]] - cb, pr[[2]] + cb}];
VTCSign[H_, s_] := Module[{rg = VTCRange[H, s, s]}, Which[rg[[1]] > 0, 1, rg[[2]] < 0, -1, True, 0]];
Options[VTCDecide] = {"MaxDepth" -> 10, "ZeroWidth" -> 2^-40};
VTCDecide[H_, sa0_, sb0_, OptionsPattern[]] := Module[{stack = {{sa0, sb0, 0}}, pieces = {}, zeros = {}, undec = {}, zw = OptionValue["ZeroWidth"]},
   While[stack =!= {},
    Module[{sa, sb, d, rg, dr, sgA, sgB},
     {sa, sb, d} = First[stack]; stack = Rest[stack];
     rg = VTCRange[H, sa, sb];
     If[rg[[1]] > 0 || rg[[2]] < 0, AppendTo[pieces, {sa, sb, "excluded", Sign[rg[[1]] + rg[[2]]]}]; Continue[]];
     dr = VTCDerRange[H, sa, sb]; sgA = VTCSign[H, sa]; sgB = VTCSign[H, sb];
     If[(dr[[1]] > 0 || dr[[2]] < 0) && sgA != 0 && sgB != 0,
      If[sgA == sgB, AppendTo[pieces, {sa, sb, "excluded-monotone", sgA}]; Continue[]];
      (* unique zero: bisection on certified signs *)
      Module[{lo = sa, hi = sb, sl = sgA, mid, sm, guard = 0},
       While[hi - lo > zw && guard < 200, guard++; mid = (lo + hi)/2; sm = VTCSign[H, mid];
        If[sm == 0, Break[]]; If[sm == sl, lo = mid, hi = mid]];
       AppendTo[zeros, <|"slo" -> lo, "shi" -> hi, "dir" -> If[dr[[1]] > 0, 1, -1], "piece" -> {sa, sb}|>];
       AppendTo[pieces, {sa, sb, "zero", If[dr[[1]] > 0, 1, -1]}]];
      Continue[]];
     If[d < OptionValue["MaxDepth"], stack = Join[{{sa, (sa + sb)/2, d + 1}, {(sa + sb)/2, sb, d + 1}}, stack],
      AppendTo[undec, {sa, sb}]; AppendTo[pieces, {sa, sb, "undecided", 0}]]]];
   <|"type" -> Which[undec =!= {}, "undecided", zeros =!= {}, "zero", True, "excluded"], "zeros" -> SortBy[zeros, #["slo"] &], "undecided" -> undec,
     "pieces" -> SortBy[pieces, First]|>];

End[];
EndPackage[];
