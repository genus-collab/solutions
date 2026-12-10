(* rev-ustruct.wls -- coef reviewer, E7 rigour review (6 Oct 2026).  EXACT checks of the written arguments behind the E7 exact coefficient
   file (work/route2e7/cert7/data/e7-coef.m), independent of the modular pipeline:
   (A) the characters u_i of the recipe (track7, e7coef-lib.wl) are Z-unitriangular: u_i = S(omega_i) + sum_{mu < omega_i} c_mu S(mu) with
       c_mu >= 0 integers and sum of the coefficients = dim_i.  Hence Z[P]^W = Z[u_1..u_7] (Bourbaki VI.3.4), Disc lies in Z[u] (integrality),
       |u_i(X)| <= dim_i on the compact torus, and the q-exponents 2<w,d> of u_i lie in [-2<omega_i,d>, 2<omega_i,d>].  Newton identities of
       the recipe checked symbolically; the weight expansions checked against the recipe numerically at a random point.
   (B) an independent enumeration of S = {kappa dominant : 2 rho - kappa in Q+} and of the exponent bounds Kb_m; max n_3 = 8.
   (C) lem:E7shift re-run exactly; the curve P(mu, 0; u) of curveE7-raw.m equals prod_56 (mu - e^w) at random F_p points of the torus
       (p ~ 2^62), u by the recipe: Schwartz-Zippel evidence (not a proof) that the user's curve is the characteristic polynomial of the 56
       in track7's characters.
   (D) an exact rational upper bound of ||V^-1||_inf (V = (zeta96^(j l)), j the 32 units, l < 32) from the Gram matrix G = V* V (Ramanujan sums).
   (E) the coefficient bound re-derived in exact rational arithmetic: Rouche at |Lambda| = 3/10, |mu| = 9; |a_m| <= (2 + 2*81)^63 (10/3)^m,
       |a_0| <= 2^126; coordinates <= max_m bound_m * ||V^-1||_inf; and 2 x bound + 1 < product of the 22 primes of the file.
   Every test that could be vacuous has a control that must fail. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
endRun[] := (Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
norm[s_] := StringReplace[s, "\\" -> "/"];
self = norm[ExpandFileName[First[$ScriptCommandLine]]];
work = norm[DirectoryName[self]]; nUp = 0;
While[! FileExistsQ[work <> "/TCWORK-ROOT.txt"] && nUp < 20, work = norm[ParentDirectory[work]]; nUp++];
work = StringReplace[work, RegularExpression["/+$"] -> ""];
If[! FileExistsQ[work <> "/TCWORK-ROOT.txt"], Print["FAIL  cannot locate the review tree (no TCWORK-ROOT.txt above ", self, ")"]; Exit[3]];
root = norm[ParentDirectory[work]];
Print["rev-ustruct.wls   ", DateString[], ";  tree ", root];

gd = Get[root <> "/scripts/data/e7/e7-group-data.m"]; orbF = Get[root <> "/scripts/data/e7/e7-orbits.m"];
{Cart, marks, posRoots} = {"Cart", "marks", "posRoots"} /. gd;
roots = "roots" /. orbF; orbs = "orbits" /. orbF; W56 = orbs[[6]]; W576 = orbs[[7]];
Cinv = Inverse[Cart]; dd = {1, 1, 1, 2, 3, 4, 5}; dims = {133, 8645, 365750, 27664, 1539, 56, 912};
zero7 = ConstantArray[0, 7];
chk["data: 126 roots (63 positive), 56 and 576 weights, Cart symmetric", Length[roots] == 126 && Length[posRoots] == 63 && Length[W56] == 56 && Length[W576] == 576 && Cart === Transpose[Cart]];

(* ================= (A) structure of the characters u_i ================= *)
(* Laurent polynomials in Z[P] as Associations: key = 2 x (root coordinates) (an integer vector) -> integer coefficient *)
cnt[list_] := Counts[2 list];
eSub[ws_, k_] := Counts[Total[2 ws[[#]]] & /@ Subsets[Range[Length[ws]], {k}]];
addL[a_, b_] := Select[Merge[{a, b}, Total], # != 0 &];
subL[a_, b_] := Select[Merge[{a, -b}, Total], # != 0 &];
adjSlots = Join[roots, ConstantArray[zero7, 7]];                    (* the 133 weights of the adjoint (7 zero weights) *)
e1 = cnt[W56]; e2 = eSub[W56, 2]; e3 = eSub[W56, 3]; e4 = eSub[W56, 4];
adj = cnt[adjSlots]; lam2adj = eSub[adjSlots, 2];
unit0 = <|2 zero7 -> 1|>;
(* the recipe: u = {P1, (P1^2 - P2)/2 - P1, e4 - e2, e3 - e1, e2 - 1, e1, y + 6 e1}; (P1^2 - P2)/2 = e_2 of the 133-multiset *)
U = {adj, subL[lam2adj, adj], subL[e4, e2], subL[e3, e1], subL[e2, unit0], e1, addL[cnt[W576], 6 e1]};
Print["  weight expansions built", tm[], ";  number of distinct weights of u_1..u_7: ", Length /@ U];
Module[{v = Array[xx, 6], pp},
  pp = Table[Total[v^k], {k, 4}];
  chk["(A) the Newton identities of the recipe: (p1^2-p2)/2, (p1^3-3p1p2+2p3)/6, (p1^4-6p1^2p2+3p2^2+8p1p3-6p4)/24 are e2, e3, e4 (6 symbolic variables)",
   Expand[(pp[[1]]^2 - pp[[2]])/2 - SymmetricPolynomial[2, v]] === 0 && Expand[(pp[[1]]^3 - 3 pp[[1]] pp[[2]] + 2 pp[[3]])/6 - SymmetricPolynomial[3, v]] === 0 &&
   Expand[(pp[[1]]^4 - 6 pp[[1]]^2 pp[[2]] + 3 pp[[2]]^2 + 8 pp[[1]] pp[[3]] - 6 pp[[4]])/24 - SymmetricPolynomial[4, v]] === 0]];
(* the expansions against the recipe at a random complex point (40 digits) *)
Module[{x, E, uRec, uExp, prec = 40},
  SeedRandom[7]; x = N[RandomReal[{-1/2, 1/2}, 7, WorkingPrecision -> 50] + I RandomReal[{-3, 3}, 7, WorkingPrecision -> 50], prec];
  E = Exp[N[Join[W56, roots, W576], prec] . x];
  uRec = Module[{E56 = E[[1 ;; 56]], ER = E[[57 ;; 182]], E576 = E[[183 ;; 758]], p1, p2, p3, p4, P1, P2, y, f2, f3, f4},
    p1 = Total[E56]; p2 = Total[E56^2]; p3 = Total[E56^3]; p4 = Total[E56^4]; P1 = Total[ER] + 7; P2 = Total[ER^2] + 7; y = Total[E576];
    f2 = (p1^2 - p2)/2; f3 = (p1^3 - 3 p1 p2 + 2 p3)/6; f4 = (p1^4 - 6 p1^2 p2 + 3 p2^2 + 8 p1 p3 - 6 p4)/24;
    {P1, (P1^2 - P2)/2 - P1, f4 - f2, f3 - p1, f2 - 1, p1, y + 6 p1}];
  uExp = Table[Total[Values[U[[i]]] Exp[(Keys[U[[i]]]/2) . x]], {i, 7}];
  chk["(A) the weight expansions equal the recipe's u at a random complex point (relative 1e-25)", Max[Abs[uRec - uExp]/Abs[uRec]] < 10^-25]];
fwKey = Table[2 Cinv[[All, i]], {i, 7}];
domQ[key_] := AllTrue[Cart . key, # >= 0 &];
leqQ[mu_, lam_] := AllTrue[(lam - mu)/2, IntegerQ[#] && # >= 0 &];
unitriQ[ui_, i_] := Lookup[ui, Key[fwKey[[i]]], 0] == 1 && AllTrue[Select[Keys[ui], domQ], leqQ[#, fwKey[[i]]] &];
Do[Module[{ui = U[[i]], vals, doms},
   vals = Values[ui]; doms = Select[Keys[ui], domQ];
   chk["(A) u_" <> ToString[i] <> ": every weight coefficient is a positive integer and they sum to dim = " <> ToString[dims[[i]]], AllTrue[vals, IntegerQ[#] && # > 0 &] && Total[vals] == dims[[i]]];
   chk["(A) u_" <> ToString[i] <> ": coefficient of omega_" <> ToString[i] <> " is 1 and all " <> ToString[Length[doms]] <> " dominant weights are <= omega_" <> ToString[i] <> " (unitriangular)", unitriQ[ui, i]];
   chk["(A) u_" <> ToString[i] <> ": the q-exponents 2<w,d> of its weights fill exactly [-" <> ToString[fwKey[[i]] . dd] <> ", " <> ToString[fwKey[[i]] . dd] <> "] = +-2<omega_i,d>",
    Max[Keys[ui] . dd] == fwKey[[i]] . dd && Min[Keys[ui] . dd] == -fwKey[[i]] . dd]], {i, 7}];
ctrl["(A) u_3 tested against omega_4 (wrong highest weight) fails the unitriangularity test", ! unitriQ[U[[3]], 4]];
ctrl["(A) the virtual character e1 - e2 has a negative coefficient (the positivity test can fail)", ! AllTrue[Values[subL[e1, e2]], # > 0 &]];
Print["  part (A) done", tm[]];

(* ================= (B) independent enumeration of S and Kb_m ================= *)
rho2 = Total[posRoots]; cols = Transpose[Cinv]; omegaD = cols . dd;
chk["(B) 2 rho has Dynkin labels (2,..,2) and every entry of the inverse Cartan matrix is positive (the label box is a valid necessary condition)",
  Cart . rho2 === ConstantArray[2, 7] && Min[Cinv] > 0];
cntP = 0; maxA3 = 0;
rec2[i_, a_, slack_] := If[i == 0, cntP++; maxA3 = Max[maxA3, a[[3]]]; If[AllTrue[slack, IntegerQ], Sow[a]],
   Do[rec2[i - 1, ReplacePart[a, i -> k], slack - k cols[[i]]], {k, 0, Floor[Min[slack/cols[[i]]]]}]];
Slist = Reap[rec2[7, zero7, rho2]][[2]]; Slist = If[Slist === {}, {}, First[Slist]];
Kb2 = Table[Max[(# - m UnitVector[7, 3]) . omegaD & /@ Select[Slist, #[[3]] >= m &]], {m, 0, 8}];
Print["  |P'| = ", cntP, ";  |S| = ", Length[Slist], ";  max n_3 over P' = ", maxA3, ";  Kb_m = ", Kb2, tm[]];
chk["(B) independent enumeration (labels 7 -> 1): |P'| = 105951, |S| = 54573, max n_3 = 8, Kb = {855,753,651,548,444,339,232,122,0} (= e7-bound.m)",
  cntP == 105951 && Length[Slist] == 54573 && maxA3 == 8 && Kb2 === {855, 753, 651, 548, 444, 339, 232, 122, 0} && Kb2 === Get[work <> "/route2e7/cert7/data/e7-bound.m"]["Kb"]];
ctrl["(B) the same bounds with the moving coordinate n_4 instead of n_3 differ (the comparison is sensitive to the moving coordinate)",
  Table[Max[(# - m UnitVector[7, 4]) . omegaD & /@ Select[Slist, #[[4]] >= m &]], {m, 0, 8}] =!= Kb2];

(* ================= (C) the curve as the characteristic polynomial of the 56 ================= *)
raw = Get[root <> "/scripts/data/e7lg/curveE7-raw.m"];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu];
chk["(C) lem:E7shift re-run exactly: P(mu, Lambda; u) = P(mu, 0; u_3 -> u_3 - Lambda)", Expand[PL - ((PL /. Lam -> 0) /. u[3] -> u[3] - Lam)] === 0];
P0c = CoefficientList[PL /. Lam -> 0, mu];
chk["(C) P(mu, 0; u) is monic of degree 56 in mu", Length[P0c] == 57 && P0c[[57]] === 1];
CW2 = 2 Join[W56, roots, W576];
uRecipeModp[E_, p_] := Module[{E56 = E[[1 ;; 56]], ER = E[[57 ;; 182]], E576 = E[[183 ;; 758]], p1, p2, p3, p4, P1, P2, y, f2, f3, f4,
    i2 = PowerMod[2, -1, p], i6 = PowerMod[6, -1, p], i24 = PowerMod[24, -1, p]},
   p1 = Mod[Total[E56], p]; p2 = Mod[Total[PowerMod[E56, 2, p]], p]; p3 = Mod[Total[PowerMod[E56, 3, p]], p]; p4 = Mod[Total[PowerMod[E56, 4, p]], p];
   P1 = Mod[Total[ER] + 7, p]; P2 = Mod[Total[PowerMod[ER, 2, p]] + 7, p]; y = Mod[Total[E576], p];
   f2 = Mod[(p1^2 - p2) i2, p]; f3 = Mod[(p1^3 - 3 p1 p2 + 2 p3) i6, p]; f4 = Mod[(p1^4 - 6 p1^2 p2 + 3 p2^2 + 8 p1 p3 - 6 p4) i24, p];
   Mod[{P1, (P1^2 - P2) i2 - P1, f4 - f2, f3 - p1, f2 - 1, p1, y + 6 p1}, p]];
charPolyModp[E56_, p_] := Fold[Mod[Join[{0}, #1] - #2 Join[#1, {0}], p] &, {1}, E56];
curveAt[uv_, p_] := Mod[P0c /. u[i_] :> uv[[i]], p];
EofY[y_, p_] := Mod[Times @@@ (PowerMod[y, #, p] & /@ CW2), p];
SeedRandom[20261006]; pC = NextPrime[2^62 + RandomInteger[2^50]];
ys = Table[RandomInteger[{2, pC - 2}, 7], {4}];
resC = Table[Module[{E = EofY[y, pC], uv}, uv = uRecipeModp[E, pC]; {curveAt[uv, pC] === charPolyModp[E[[1 ;; 56]], pC], uv, E}], {y, ys}];
chk["(C) at 4 random points of the torus over F_p (p = " <> ToString[pC] <> "): P(mu, 0; u(X)) = prod_56 (mu - e^w(X)), all 57 coefficients", AllTrue[resC[[All, 1]], TrueQ]];
ctrl["(C) with u_3 and u_4 exchanged the identity fails", curveAt[resC[[1, 2]][[{1, 2, 4, 3, 5, 6, 7}]], pC] =!= charPolyModp[resC[[1, 3]][[1 ;; 56]], pC]];
ctrl["(C) the curve at point 1 against the eigenvalues of point 2 fails", curveAt[resC[[1, 2]], pC] =!= charPolyModp[resC[[2, 3]][[1 ;; 56]], pC]];
(* Schwartz-Zippel degree: y-exponent bound per coordinate j for both sides *)
Module[{h, Hcurve, Hchar, Dtot, mons},
  h = Table[Max[Abs[Keys[U[[i]]][[All, j]]]], {i, 7}, {j, 7}];             (* max |exponent of y_j| over the weights of u_i *)
  mons = Flatten[Table[CoefficientRules[P0c[[k + 1]], Table[u[i], {i, 7}]][[All, 1]], {k, 0, 56}], 1];
  Hcurve = Table[Max[(# . h[[All, j]]) & /@ mons], {j, 7}];
  Hchar = Table[56 Max[Abs[2 W56[[All, j]]]], {j, 7}];
  Dtot = Total[2 Max[Hcurve[[#]], Hchar[[#]]] & /@ Range[7]];
  Print["  Schwartz-Zippel: total degree of the cleared difference <= ", Dtot, ";  probability that a nonzero difference vanishes at all 4 points <= 2^",
   N[4 Log2[Dtot/(pC - 1)], 5]]];
Print["  part (C) done", tm[]];

(* ================= (D) exact bound of ||V^-1||_inf ================= *)
units = Select[Range[95], CoprimeQ[#, 96] &];
ramSum[n_] := Module[{g = GCD[n, 96]}, Total[(MoebiusMu[96/#] #) & /@ Divisors[g]]];
chk["(D) the Ramanujan sums c_96(n) equal sum over the 32 units of zeta96^(j n) for n = 0..95 (60-digit cross-check of the formula)",
  Max[Table[Abs[ramSum[n] - Total[N[Exp[2 Pi I units n/96], 60]]], {n, 0, 95}]] < 10^-40];
Gm = Table[ramSum[l2 - l1], {l1, 0, 31}, {l2, 0, 31}];
chk["(D) the Gram matrix G = V* V (exact integers) is invertible", Det[Gm] != 0];
Gi = Inverse[Gm];
nVcrude = 32 Max[Total /@ Abs[Gi]];
nVnum = Module[{Vn = N[Table[Exp[2 Pi I j l/96], {j, units}, {l, 0, 31}], 60]}, Max[Total /@ Abs[Inverse[Vn]]]];
Print["  ||V^-1||_inf: e7-bound.wls (60-digit floating point) ", N[nVnum, 10], ";  exact rigorous upper bound 32 max_l sum_l' |G^-1_{l l'}| = ", nVcrude, " = ", N[nVcrude, 10]];
chk["(D) the floating-point value is below the exact bound (consistency), and the exact bound is < 2^8", nVnum <= nVcrude && nVcrude < 2^8];

(* ================= (E) the coefficient bound in exact rational arithmetic ================= *)
terms = CoefficientRules[PL, Join[{mu, Lam}, Table[u[i], {i, 7}]]];
S2 = ConstantArray[0, {4, 57}];
Do[Module[{e = tr[[1]], c = tr[[2]]}, S2[[e[[2]] + 1, 56 - e[[1]] + 1]] += Abs[c] Times @@ (dims^e[[3 ;; 9]])], {tr, terms}];
bnd = Get[work <> "/route2e7/cert7/data/e7-bound.m"];
chk["(E) the coefficient sums S[j,k] (sum |c| prod dim_i^n_i over the monomials Lambda^j mu^(56-k)) recomputed equal e7-bound.m", S2 === bnd["Sjk"]];
Rr = 3/10; rr = 9;
rouRHS[r_] := Sum[Rr^j S2[[j + 1, k + 1]] r^(56 - k), {j, 1, 3}, {k, 0, 56}];
chk["(E) Rouche, exact rationals: (9 - 1)^56 > sum_{j=1..3} (3/10)^j sum_k S[j,k] 9^(56-k)  (log2 LHS " <> ToString[N[56 Log2[8], 6]] <> ", log2 RHS " <> ToString[N[Log2[rouRHS[9]], 6]] <> ")",
  (rr - 1)^56 > rouRHS[rr]];
ctrl["(E) Rouche at |mu| = 2 fails", ! ((2 - 1)^56 > rouRHS[2])];
bm = Table[If[m == 0, 2^126, (2 + 2 rr^2)^63/Rr^m], {m, 0, 8}];
ex = Get[work <> "/route2e7/cert7/data/e7-coef.m"]; primes22 = ex["primes"];
Bc = Max[bm] nVcrude;
Print["  exact bounds log2 |a_m| <= ", N[Log2[bm], 6], ";  coordinate bound 2^", N[Log2[Bc], 8], " (e7-bound.wls: 2^", N[bnd["coordBitsLog2"], 8], ");  product of the primes 2^", N[Log2[Times @@ primes22], 8]];
chk["(E) the 22 primes of the file are distinct primes and 2 x (exact coordinate bound) + 1 < their product (exact integers)",
  Length[primes22] == 22 && DuplicateFreeQ[primes22] && AllTrue[primes22, PrimeQ] && 2 Bc + 1 < Times @@ primes22];
chk["(E) the largest coordinate of the file (2^" <> ToString[N[Log2[Max[Abs[Flatten[ex["coords"]]]]], 6]] <> ") is below the exact bound", Max[Abs[Flatten[ex["coords"]]]] < Bc];
endRun[];
