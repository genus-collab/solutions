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
   verify-E7-group.wls  --  phase E0 of the E7 scale-up.

   The binary octahedral group G = 2O (|G| = 48, type E7), built from unit quaternions, and every
   piece of group data the later E7 scripts consume:
     S1  the group, its eight conjugacy classes (all self-inverse), centralisers, the power maps
     S2  the character table (constructed, not typed in), orthogonality, reality, the expected
         table, the Galois action w -> w^5, the tensor action of the sign character 1'
     S3  the McKay graph V (x) rho = affine E7, the node labelling of main_D.tex's figure, the
         Cartan matrix, marks = dimensions = highest root, the 63 positive roots, the orbifold point
     S4  sector data: orders, ranks rk E^(l), ages (f1, f2) with f1 + f2 = 1, the Bernoulli
         collapse, Delta_c in Bernoulli and Gamma form (lem:gammadelta), the six distinct series F_c
     S5  the class algebra, the Jarvis--Kimura pairing (DIAGONAL: every class is self-inverse),
         the central idempotents, the central characters w^(alpha), |det[1|w]|
     S6  the dictionary tau = M x (eq:Mdict), lem:mckaydict (i),(iii), M^-1, the Galois action on M
     S7  symmetries: the class permutation g -> g^5 (the abstract Out(2O), NOT realised in SU(2):
         normaliser spot checks), the Z2 twist by the sign character, the normal subgroups (hence
         the closed subsystems)
     S8  negative controls
     S9  the Weyl orbits of the seven fundamental weights of E7 (BFS), the values and the linear
         parts at the orbifold point of the mirror-type systems W, Y, T (phase-class construction,
         checked against the design's rows), written to e7-orbits.m
   Exact arithmetic in Q(zeta_48): a symbol w with w^16 - w^8 + 1 = 0, i = w^12, omega = w^16,
   sqrt2 = w^6 + w^-6, sqrt3 = w^4 + w^-4, 2cos(pi/8) = w^3 + w^-3, 2sin(pi/8) = w^9 + w^-9.
   Every stored value is a reduced (Expand'ed) w-polynomial of degree <= 15; equality is syntactic.

   Run:  wolframscript -file verify-E7-group.wls
   Writes e7-group-data.m (the data for the later scripts) and e7-orbits.m next to itself on success.
   ========================================================================== *)

$nFail = 0; $nPass = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]},
  If[ok, $nPass++, $nFail++];
  Print[If[ok, "PASS  ", "FAIL  "], label]];
note[label_, val_] := Print["NOTE  ", label, ": ", ToString[val, InputForm]];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 70 - StringLength[s]]]]);
istr[e_] := ToString[e, InputForm];
SetAttributes[timed, HoldRest];
timed[label_, expr_] := Module[{t0 = AbsoluteTime[], res}, res = expr; Print["  [", label, ": ", ToString[Round[AbsoluteTime[] - t0, 0.1]], " s]"]; res];
t00 = AbsoluteTime[];
Print["E0: the binary octahedral group 2O and the E7 data;  ", $Version];

(* ---------- Q(zeta_48): polynomials in w reduced by w^16 = w^8 - 1, by ONE table substitution ---------- *)
cyc = w^16 - w^8 + 1;
wtab = Module[{p = 1, t = {}}, Do[AppendTo[t, p]; p = Expand[p w]; If[Exponent[p, w] >= 16, p = Expand[p /. w^16 -> w^8 - 1]], {n, 0, 127}]; t];   (* wtab[[n+1]] = w^n reduced *)
(* Max[...]: redW is also applied to lists (Exponent is Listable); FreeQ short-cuts w-free input *)
redW[e_] := If[FreeQ[e, w], Expand[e], Module[{ex = Expand[e]},
   If[Max[Exponent[ex, w]] > 127, Expand[PolynomialRemainder[ex, cyc, w]], Expand[ex /. w^n_Integer /; n >= 16 :> wtab[[n + 1]]]]]];
invQ[p_] := Module[{g = PolynomialExtendedGCD[redW[p], cyc, w]}, redW[g[[2, 1]]/g[[1]]]];
conjQ[e_] := redW[Expand[e] /. w -> w^47];                  (* w -> w^-1: complex conjugation *)
gal[e_, k_] := redW[Expand[e] /. w -> w^k];                 (* the Galois automorphism w -> w^k, k coprime to 48 *)
toC[e_] := e /. w -> Exp[2 Pi I/48];
numEq[a_, b_] := Abs[N[a, 40] - N[b, 40]] < 10^-25;
zeroQ[e_] := redW[e] === 0;
intCoeffQ[e_] := And @@ (IntegerQ /@ CoefficientList[redW[e], w]);
canonQ[e_] := FreeQ[e, w^n_ /; ! (IntegerQ[n] && 1 <= n <= 15)];
iQ = redW[w^12]; om = redW[w^16]; om2 = redW[w^32]; sq2 = redW[w^6 + w^42]; sq3 = redW[w^4 + w^44];
c8 = redW[w^3 + w^45]; s8 = redW[w^9 + w^39]; h2 = redW[sq2/2];

section["0. The field Q(zeta_48)"];
check["Cyclotomic[48, w] = w^16 - w^8 + 1, and the table reduction agrees with PolynomialRemainder on w^0..w^127",
  Cyclotomic[48, w] === cyc && And @@ Table[wtab[[n + 1]] === Expand[PolynomialRemainder[w^n, cyc, w]], {n, 0, 127}]];
check["i = w^12: i^2 = -1, conj(i) = -i", zeroQ[iQ^2 + 1] && conjQ[iQ] === redW[-iQ]];
check["omega = w^16 (= -1 + w^8): omega^2 + omega + 1 = 0, conj(omega) = omega^2", zeroQ[om^2 + om + 1] && conjQ[om] === om2];
check["sqrt2 = w^6 + w^-6: square = 2, positive, real", zeroQ[sq2^2 - 2] && numEq[toC[sq2], Sqrt[2]] && conjQ[sq2] === sq2];
check["sqrt3 = w^4 + w^-4: square = 3, positive, real", zeroQ[sq3^2 - 3] && numEq[toC[sq3], Sqrt[3]] && conjQ[sq3] === sq3];
check["2cos(pi/8) = w^3 + w^-3, 2sin(pi/8) = w^9 + w^-9: squares 2 + sqrt2, 2 - sqrt2; product sqrt2; positive; real",
  zeroQ[c8^2 - 2 - sq2] && zeroQ[s8^2 - 2 + sq2] && zeroQ[c8 s8 - sq2] && numEq[toC[c8], 2 Cos[Pi/8]] && numEq[toC[s8], 2 Sin[Pi/8]] && conjQ[c8] === c8 && conjQ[s8] === s8];
check["omega = (-1 + i sqrt3)/2", zeroQ[om - (-1 + iQ sq3)/2]];
check["1/(1 - w^m) exists in Q(zeta_48) for m = 1..47", And @@ Table[redW[(1 - w^m) invQ[1 - w^m]] === 1, {m, 47}]];
(* the design text had the signs of the last two images interchanged; the true action (w^15 + w^-15 = 2cos(5pi/8) = -2sin(pi/8),
   w^45 + w^-45 = 2cos(15pi/8) = 2cos(pi/8)) is what the eps signs of S6 are built on *)
check["Galois w -> w^5: sqrt2 -> -sqrt2, sqrt3 -> -sqrt3, i -> i, 2cos(pi/8) -> -2sin(pi/8), 2sin(pi/8) -> +2cos(pi/8), omega -> omega^2",
  gal[sq2, 5] === redW[-sq2] && gal[sq3, 5] === redW[-sq3] && gal[iQ, 5] === iQ && gal[c8, 5] === redW[-s8] && gal[s8, 5] === c8 && gal[om, 5] === om2];
check["Galois w -> w^7: sqrt2 fixed, sqrt3 -> -sqrt3, i -> -i, 2cos(pi/8) -> -2cos(pi/8), 2sin(pi/8) -> -2sin(pi/8)",
  gal[sq2, 7] === sq2 && gal[sq3, 7] === redW[-sq3] && gal[iQ, 7] === redW[-iQ] && gal[c8, 7] === redW[-c8] && gal[s8, 7] === redW[-s8]];
check["Q(sqrt2) is the fixed field of {w -> w^k : k = +-1 mod 8} = {1, 7, 17, 23, 25, 31, 41, 47}",
  Select[Range[47], GCD[#, 48] == 1 && gal[sq2, #] === sq2 &] === {1, 7, 17, 23, 25, 31, 41, 47}];
Print["  reduced forms: i = ", istr[iQ], "; sqrt2 = ", istr[sq2], "; sqrt3 = ", istr[sq3], "; omega = ", istr[om], "; 2cos(pi/8) = ", istr[c8], "; 2sin(pi/8) = ", istr[s8]];

(* ==========================================================================
   S1.  The group 2O as unit quaternions (components in Q(sqrt2), reduced w-polynomials)
   ========================================================================== *)
section["S1. The group 2O"];

qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := redW /@
  {a1 a2 - b1 b2 - c1 c2 - d1 d2, a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2};
qconj[{a_, b_, c_, d_}] := {a, -b, -c, -d};
e0 = {1, 0, 0, 0}; qi = {0, 1, 0, 0}; qj = {0, 0, 1, 0}; qk = {0, 0, 0, 1};
qpow[g_, k_] := Nest[qmul[#, g] &, e0, k];
mat[{a_, b_, c_, d_}] := Map[redW, {{a + iQ b, c + iQ d}, {-c + iQ d, a - iQ b}}, {2}];   (* the embedding in SU(2), i = w^12 *)
c6 = {1, 1, 1, 1}/2;                                                    (* order 6 *)
c3 = qmul[c6, c6];                                                      (* order 3: (-1,1,1,1)/2 *)
u8 = {h2, h2, 0, 0};                                                    (* (1+i)/sqrt2, order 8 *)
g8p = qpow[u8, 3];                                                      (* (-1+i)/sqrt2, order 8, real part -1/sqrt2 *)
g4p = {0, h2, h2, 0};                                                   (* (i+j)/sqrt2, order 4 *)

closure[gens_] := FixedPoint[Union[#, Flatten[Table[qmul[a, b], {a, #}, {b, #}], 1]] &, Union[gens, {e0}]];
G = timed["closure of {i, (1+i+j+k)/2, (1+i)/sqrt2}", closure[{qi, c6, u8}]];
nG = Length[G];
G2T = closure[{qi, c6}];
explicit24 = Union[Join[{e0, -e0, qi, -qi, qj, -qj, qk, -qk},
   Flatten[Table[{s0, s1, s2, s3}/2, {s0, {1, -1}}, {s1, {1, -1}}, {s2, {1, -1}}, {s3, {1, -1}}], 3]]];
rest24 = Union[Flatten[Table[Module[{v = ConstantArray[0, 4]}, v[[p[[1]]]] = redW[s1 h2]; v[[p[[2]]]] = redW[s2 h2]; v],
   {p, Subsets[Range[4], {2}]}, {s1, {1, -1}}, {s2, {1, -1}}], 2]];
check["<i, (1+i+j+k)/2, (1+i)/sqrt2> has 48 elements; <i, (1+i+j+k)/2> = 2T has 24", nG == 48 && Length[G2T] == 24];
check["2O = 2T (Q8 and the 16 elements (+-1 +-i +-j +-k)/2) u the 24 elements (+-a +-b)/sqrt2, a, b two of 1, i, j, k",
  G2T === explicit24 && Length[rest24] == 24 && G === Union[explicit24, rest24]];
posA = AssociationThread[G -> Range[nG]];
pos[g_] := posA[g];
mtab = timed["the 48 x 48 multiplication table", Table[pos[qmul[G[[a]], G[[b]]]], {a, nG}, {b, nG}]];
invIdx = Table[pos[qconj[G[[a]]]], {a, nG}];
idIdx = pos[e0];
check["the multiplication table is a group table: associative (all 48^3 triples), unit, inverse = quaternion conjugate",
  And @@ Flatten[Table[mtab[[mtab[[a, b]], c]] == mtab[[a, mtab[[b, c]]]], {a, nG}, {b, nG}, {c, nG}]] &&
   mtab[[idIdx]] === Range[nG] && And @@ Table[mtab[[a, invIdx[[a]]]] == idIdx, {a, nG}]];
matG = mat /@ G;
check["quaternion product = matrix product under the embedding (all 2304 pairs), det = 1, unitary (conj = w -> w^-1)",
  And @@ Flatten[Table[Map[redW, matG[[mtab[[a, b]]]] - matG[[a]] . matG[[b]], {2}] === {{0, 0}, {0, 0}}, {a, nG}, {b, nG}]] &&
   And @@ Table[redW[Det[matG[[a]]]] === 1 && Map[redW, matG[[a]] . Transpose[Map[conjQ, matG[[a]], {2}]], {2}] === IdentityMatrix[2], {a, nG}]];
check["every non-identity element has no eigenvalue 1: det(rho(g) - 1) = 2 - 2 Re g != 0 (G acts freely on C^2 minus 0)",
  And @@ Table[With[{d = redW[Det[matG[[a]] - IdentityMatrix[2]]]}, d === redW[2 - 2 G[[a, 1]]] && d =!= 0], {a, DeleteCases[Range[nG], idIdx]}]];
check["c3 = (-1,1,1,1)/2 = c6^2;  u8 = (1+i)/sqrt2: u8^2 = i, u8^4 = -1, u8^8 = 1, u8^3 = (-1+i)/sqrt2",
  c3 === {-1, 1, 1, 1}/2 && qpow[u8, 2] === qi && qpow[u8, 4] === -e0 && qpow[u8, 8] === e0 && g8p === {redW[-h2], h2, 0, 0}];

ord[a_Integer] := Module[{k = 1, h = a}, While[h != idIdx, h = mtab[[h, a]]; k++]; k];
ordAll = ord /@ Range[nG];
check["element orders: 1 x1, 2 x1, 3 x8, 4 x18, 6 x8, 8 x12", Sort[Tally[ordAll]] === {{1, 1}, {2, 1}, {3, 8}, {4, 18}, {6, 8}, {8, 12}}];

conjClass[a_] := Sort@DeleteDuplicates@Table[mtab[[mtab[[h, a]], invIdx[[h]]]], {h, nG}];
allClasses = DeleteDuplicates[conjClass /@ Range[nG]];
check["2O has 8 conjugacy classes", Length[allClasses] == 8];
(* representatives and the order used throughout: 1, -1, [4], [3], [6], [8], [8'], [4'] *)
reps = pos /@ {e0, -e0, qi, c3, c6, u8, g8p, g4p};
classNames = {"1", "-1", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"};
classes = conjClass /@ reps;
r = 8;
check["the eight representatives 1, -1, i, c3, c6, (1+i)/sqrt2, (-1+i)/sqrt2, (i+j)/sqrt2 hit all eight classes", Sort[classes] === Sort[allClasses]];
clOfTab = ConstantArray[0, nG]; Do[clOfTab[[a]] = i, {i, r}, {a, classes[[i]]}];
clOf[a_] := clOfTab[[a]];
clSize = Length /@ classes; centOrd = nG/clSize;
check["class sizes (1,1,6,8,8,6,6,12), centraliser orders (48,48,8,6,6,8,8,4)",
  clSize === {1, 1, 6, 8, 8, 6, 6, 12} && centOrd === {48, 48, 8, 6, 6, 8, 8, 4}];
rr = ordAll[[reps]];
check["orders of the representatives (1,2,4,3,6,8,8,4)", rr === {1, 2, 4, 3, 6, 8, 8, 4}];
invClass = Table[clOf[invIdx[[reps[[i]]]]], {i, r}];
check["all eight classes are self-inverse (the inverse-class map is the identity): the character table will be real", invClass === Range[8]];
check["[4] = {+-i, +-j, +-k};  [3] = (-1 +-i +-j +-k)/2;  [6] = (1 +-i +-j +-k)/2",
  Sort[G[[classes[[3]]]]] === Sort[{qi, -qi, qj, -qj, qk, -qk}] &&
   Sort[G[[classes[[4]]]]] === Sort[Flatten[Table[{-1, s1, s2, s3}/2, {s1, {1, -1}}, {s2, {1, -1}}, {s3, {1, -1}}], 2]] &&
   Sort[G[[classes[[5]]]]] === Sort[Flatten[Table[{1, s1, s2, s3}/2, {s1, {1, -1}}, {s2, {1, -1}}, {s3, {1, -1}}], 2]]];
check["[8] = the 6 elements with real part +1/sqrt2;  [8'] = the 6 with real part -1/sqrt2;  [4'] = the 12 elements (+-u +-v)/sqrt2, u != v in {i, j, k}",
  And @@ (G[[#, 1]] === h2 & /@ classes[[6]]) && And @@ (G[[#, 1]] === redW[-h2] & /@ classes[[7]]) &&
   And @@ (G[[#, 1]] === 0 && Count[G[[#]], 0] == 2 & /@ classes[[8]]) && Sort[G[[classes[[8]]]]] === Select[rest24, #[[1]] === 0 &]];
powCl[i_, k_] := clOf[Fold[mtab[[#1, #2]] &, idIdx, ConstantArray[reps[[i]], k]]];
check["power maps on classes: g^2: (1,1,2,4,4,3,3,2);  g^3: (1,2,3,1,2,7,6,8);  g^5 = ([8] [8']);  g^7 = identity",
  Table[powCl[i, 2], {i, r}] === {1, 1, 2, 4, 4, 3, 3, 2} && Table[powCl[i, 3], {i, r}] === {1, 2, 3, 1, 2, 7, 6, 8} &&
   Table[powCl[i, 5], {i, r}] === {1, 2, 3, 4, 5, 7, 6, 8} && Table[powCl[i, 7], {i, r}] === Range[8]];
galois5Class = Table[powCl[i, 5], {i, r}];
check["negation on classes: -[3] = [6], -[8] = [8'], -[4] = [4], -[4'] = [4']",
  clOf[pos[-c3]] == 5 && clOf[pos[redW /@ (-u8)]] == 7 && clOf[pos[-qi]] == 3 && clOf[pos[redW /@ (-g4p)]] == 8];

(* ==========================================================================
   S2.  The character table, constructed
   ========================================================================== *)
section["S2. The character table of 2O"];

Q8 = Select[G, Count[#, 0] == 3 &];
Q8idx = pos /@ Q8;
check["Q8 = the eight elements with one nonzero entry = 1 u -1 u [4], a subgroup",
  Length[Q8] == 8 && Sort[Q8idx] === Sort[Join @@ classes[[{1, 2, 3}]]] && And @@ Flatten[Table[MemberQ[Q8idx, mtab[[a, b]]], {a, Q8idx}, {b, Q8idx}]]];
in2T = Table[MemberQ[G2T, G[[a]]], {a, nG}];
idx2T = Flatten[Position[in2T, True]];
check["2T = Q8 u [3] u [6] (24 elements), a subgroup",
  Sort[idx2T] === Sort[Join @@ classes[[{1, 2, 3, 4, 5}]]] && And @@ Flatten[Table[MemberQ[idx2T, mtab[[a, b]]], {a, idx2T}, {b, idx2T}]]];
sgn = Table[If[in2T[[a]], 1, -1], {a, nG}];
check["the sign of 2O/2T is a homomorphism (all 2304 pairs), -1 exactly on [8], [8'], [4']",
  And @@ Flatten[Table[sgn[[mtab[[a, b]]]] == sgn[[a]] sgn[[b]], {a, nG}, {b, nG}]] && Table[sgn[[reps[[i]]]], {i, r}] === {1, 1, 1, 1, 1, -1, -1, -1}];

(* every value goes through redW (canonical form) before storage: traces 2 g[[1]] with a w-polynomial g[[1]] stay
   unexpanded otherwise (2*(w^2/2 + ...)), and === comparisons fail (probe-1 artefact) *)
trQ[a_] := redW[2 G[[a, 1]]];                                          (* trace of mat[g] = 2 Re g *)
chiV = trQ /@ Range[nG];
chiSq = Table[trQ[mtab[[a, a]]], {a, nG}];                             (* chi_V(g^2) *)
chi3f = Table[redW[(chiV[[a]]^2 + chiSq[[a]])/2], {a, nG}];            (* 3 = Sym^2 V *)
chi3pf = Table[redW[chi3f[[a]] sgn[[a]]], {a, nG}];                    (* 3' = 3 (x) 1' *)
chi2ppf = Table[redW[chi3f[[a]]^2 - 1 - chi3f[[a]] - chi3pf[[a]]], {a, nG}];   (* 2'' from 3 (x) 3 = 1 + 2'' + 3 + 3' *)
chiAll = {ConstantArray[1, nG],                                        (* 1     *)
  sgn,                                                                 (* 1'    *)
  chiV,                                                                (* 2 = V *)
  Table[redW[chiV[[a]] sgn[[a]]], {a, nG}],                            (* 2' = V (x) 1' *)
  chi2ppf,                                                             (* 2''   *)
  chi3f,                                                               (* 3     *)
  chi3pf,                                                              (* 3'    *)
  Table[redW[chiV[[a]] chi2ppf[[a]]], {a, nG}]};                       (* 4 = V (x) 2'' *)
irrNames = {"1", "1'", "2", "2'", "2''", "3", "3'", "4"};
check["each of the eight functions is a class function (canonical forms)",
  And @@ Flatten@Table[Length[DeleteDuplicates[chiAll[[al, classes[[i]]]]]] == 1, {al, r}, {i, r}]];
chi = Table[chiAll[[al, reps[[i]]]], {al, r}, {i, r}];                (* chi[[alpha, i]] *)
dims = chi[[All, 1]];
check["degrees (1,1,2,2,2,3,3,4), sum of squares = 48", dims === {1, 1, 2, 2, 2, 3, 3, 4} && Total[dims^2] == nG];
check["first orthogonality: sum_i |cl_i| chi_a(i) conj(chi_b(i)) = |G| delta_ab",
  And @@ Flatten@Table[zeroQ[Sum[clSize[[i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r}] - nG KroneckerDelta[a, b]], {a, r}, {b, r}]];
check["second orthogonality: sum_a chi_a(i) conj(chi_a(j)) = |C(g_i)| delta_ij",
  And @@ Flatten@Table[zeroQ[Sum[chi[[a, i]] conjQ[chi[[a, j]]], {a, r}] - centOrd[[i]] KroneckerDelta[i, j]], {i, r}, {j, r}]];
check["the table is REAL: conj(chi) = chi entrywise, and chi(g^-1) = chi(g) for every character and class",
  Map[conjQ, chi, {2}] === chi && And @@ Flatten@Table[chi[[a, invClass[[i]]]] === chi[[a, i]], {a, r}, {i, r}]];
check["every entry is stored in canonical form (a reduced, Expand'ed w-polynomial of degree <= 15)",
  And @@ Flatten@Table[chi[[a, i]] === redW[chi[[a, i]]] && canonQ[chi[[a, i]]], {a, r}, {i, r}]];
check["2'' is pulled back from S3 = 2O/Q8: constant on Q8-cosets, equal to 2 exactly on Q8, irreducible",
  And @@ Flatten@Table[chi2ppf[[mtab[[a, q]]]] === chi2ppf[[a]], {a, nG}, {q, Q8idx}] && And @@ Table[chi2ppf[[q]] === 2, {q, Q8idx}] &&
   Count[chi2ppf, 2] == 8 && zeroQ[Sum[clSize[[i]] chi[[5, i]]^2, {i, r}] - nG]];
expected = {{1, 1, 1, 1, 1, 1, 1, 1},
            {1, 1, 1, 1, 1, -1, -1, -1},
            {2, -2, 0, -1, 1, sq2, -sq2, 0},
            {2, -2, 0, -1, 1, -sq2, sq2, 0},
            {2, 2, 2, -1, -1, 0, 0, 0},
            {3, 3, -1, 0, 0, 1, 1, -1},
            {3, 3, -1, 0, 0, -1, -1, 1},
            {4, -4, 0, 1, -1, 0, 0, 0}};
check["the table equals the expected one (rows 1, 1', 2, 2', 2'', 3, 3', 4; columns 1, -1, [4], [3], [6], [8], [8'], [4']; sqrt2 = w^6 + w^-6)",
  And @@ Flatten@Table[zeroQ[chi[[a, i]] - expected[[a, i]]], {a, r}, {i, r}] && Map[redW, expected, {2}] === chi];
check["V = 2 is the defining representation: chi_V = trace of the embedding = 2 Re g, irreducible, real",
  chi[[3]] === Table[redW[Tr[matG[[reps[[i]]]]]], {i, r}] && zeroQ[Sum[clSize[[i]] chi[[3, i]]^2, {i, r}] - nG]];
check["chi_3 = Sym^2 chi_V = chi_V^2 - 1 (the adjoint of SO(3)) is irreducible;  4 = V (x) 2'' is irreducible",
  And @@ Table[zeroQ[chi[[6, i]] - chi[[3, i]]^2 + 1], {i, r}] && zeroQ[Sum[clSize[[i]] chi[[6, i]]^2, {i, r}] - nG] && zeroQ[Sum[clSize[[i]] chi[[8, i]]^2, {i, r}] - nG]];
check["the 1-dim characters are 1 and the sign 1' = (1,1,1,1,1,-1,-1,-1), trivial exactly on 2T", chi[[2]] === {1, 1, 1, 1, 1, -1, -1, -1}];
galP = {1, 2, 3, 4, 5, 7, 6, 8}; galIrr = {1, 2, 4, 3, 5, 6, 7, 8};
check["Galois w -> w^5 on the table = the columns [8], [8'] swapped = the rows 2, 2' swapped;  it equals the power map g -> g^5",
  Map[gal[#, 5] &, chi, {2}] === chi[[All, galP]] && chi[[All, galP]] === chi[[galIrr]] && galP === galois5Class];
check["Galois w -> w^7, w^17, w^25 and complex conjugation fix the table: its values lie in Q(sqrt2)",
  Map[gal[#, 7] &, chi, {2}] === chi && Map[gal[#, 17] &, chi, {2}] === chi && Map[gal[#, 25] &, chi, {2}] === chi];
tensorSign = Table[Position[chi, redW /@ (chi[[a]] chi[[2]])][[1, 1]], {a, r}];
check["rho -> rho (x) 1' permutes the irreducibles as (1 1')(2 2')(3 3'), fixing 2'' and 4 (the affine E7 diagram flip)", tensorSign === {2, 1, 4, 3, 5, 7, 6, 8}];
Print["  character table (rows ", irrNames, "; cols ", classNames, "):"];
Do[Print["    ", irrNames[[a]], ": ", istr[chi[[a]]]], {a, r}];

(* ==========================================================================
   S3.  McKay graph, E7 labelling, roots, orbifold point
   ========================================================================== *)
section["S3. McKay graph, the E7 labelling of main_D.tex, roots, orbifold point"];

(* a_{ab} = multiplicity of rho_b in V (x) rho_a *)
adj = Table[redW[Sum[clSize[[i]] chi[[3, i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r}]/nG], {a, r}, {b, r}];
check["V (x) rho_a decomposes with nonnegative integer multiplicities, and the McKay matrix is symmetric",
  And @@ Flatten[Table[IntegerQ[adj[[a, b]]] && adj[[a, b]] >= 0, {a, r}, {b, r}]] && adj === Transpose[adj]];
check["2 - adj is the affine E7 Cartan matrix: valences (1,1,1,2,2,2,2,3), the trivalent vertex is 4 = V (x) 2''",
  Sort[Total /@ adj] === {1, 1, 1, 2, 2, 2, 2, 3} && Total[adj[[8]]] == 3];
(* main_D.tex figure: chain E1 - E2 - E3 - E4 - E5 - E6, E7 attached to E3, the affine node attached to E1 *)
nodeChar = {3, 6, 8, 7, 4, 2, 5};                                       (* E1..E7 = 2, 3, 4, 3', 2', 1', 2'' *)
Cart = {{2, -1, 0, 0, 0, 0, 0}, {-1, 2, -1, 0, 0, 0, 0}, {0, -1, 2, -1, 0, 0, -1}, {0, 0, -1, 2, -1, 0, 0},
        {0, 0, 0, -1, 2, -1, 0}, {0, 0, 0, 0, -1, 2, 0}, {0, 0, -1, 0, 0, 0, 2}};
check["nodes E1..E7 = 2, 3, 4, 3', 2', 1', 2'' give 2 - adj = the E7 Cartan matrix of the figure (chain 1-2-3-4-5-6, 7 on 3)",
  Table[2 KroneckerDelta[a, b] - adj[[nodeChar[[a]], nodeChar[[b]]]], {a, 7}, {b, 7}] === Cart];
check["the trivial representation (affine node) is adjacent only to E1 = V", adj[[1]] === UnitVector[8, 3]];
marks = dims[[nodeChar]];
check["marks n_k = dim rho_k = (2,3,4,3,2,1,2), the null vector of the affine Cartan matrix (with n_0 = 1); Cart . n = e_1",
  marks === {2, 3, 4, 3, 2, 1, 2} && (2 IdentityMatrix[8] - adj) . dims === ConstantArray[0, 8] && Cart . marks === UnitVector[7, 1]];
posRoots = timed["positive roots from the 78125 tuples", Select[Tuples[Range[0, 4], 7], # . Cart . # == 2 &]];
check["63 positive roots b >= 0 with b.C.b = 2 (= rank h/2, h = 18); highest root = (2,3,4,3,2,1,2) = the marks; maximal height 17 = h - 1; entries <= 4",
  Length[posRoots] == 63 && MemberQ[posRoots, marks] && Max[Total /@ posRoots] == 17 && Max[Flatten[posRoots]] == 4];
mBeta = (# . marks) & /@ posRoots;
check["orbifold point q_k = e^{2 pi i n_k/48}: m_beta = beta.n lies in 1..47 for every positive root (never 0 mod 48), max = 47 = |G| - 1 at the highest root",
  And @@ (1 <= # <= 47 &) /@ mBeta && Max[mBeta] == 47 && mBeta[[Position[posRoots, marks][[1, 1]]]] == 47];
check["so 1 - Q^res_beta(0) = 1 - w^{m_beta} is invertible in Q(zeta_48) for all 63 roots",
  And @@ Table[redW[(1 - w^m) invQ[1 - w^m]] === 1, {m, mBeta}]];
m24 = Flatten[Position[mBeta, 24]];
check["exactly three roots have m_beta = 24 (w^m = -1, K_beta(0) = (1 + w^m)/(1 - w^m) = 0): the staged kbeta non-vacuity must allow m = 24",
  Length[m24] == 3 && And @@ Table[zeroQ[1 + w^m], {m, mBeta[[m24]]}]];
Print["  m_beta tally: ", Sort[Tally[mBeta]]];
Print["  the roots with m_beta = 24: ", istr[posRoots[[m24]]]];
note["multiset {m_beta} vs {5 m_beta mod 48} equal", Sort[mBeta] === Sort[Mod[5 mBeta, 48]]];
note["multiset {min(m, 48-m)} vs the same for 5 m mod 48 (the +-pairs seen by a Weyl element) equal", Sort[Min[#, 48 - #] & /@ mBeta] === Sort[Min[#, 48 - #] & /@ Mod[5 mBeta, 48]]];

(* ==========================================================================
   S4.  Sector data, ages, Bernoulli collapse, Gamma forms, the series F_c
   ========================================================================== *)
section["S4. Sector data, ages, Delta_c, and the six distinct series F_c"];

evNum[i_] := Eigenvalues[N[toC[matG[[reps[[i]]]]], 40]];
rkE = Table[With[{ev = evNum[i]}, Table[Count[ev, _?(Abs[# - Exp[2 Pi I l/rr[[i]]]] < 10^-20 &)], {l, 0, rr[[i]] - 1}]], {i, r}];
check["each sector has total rank 2 (the eigenvalues of rho(g_i) are r_i-th roots of unity)", And @@ Table[Total[rkE[[i]]] == 2, {i, r}]];
ages = Table[Sort[Flatten[Table[ConstantArray[l/rr[[i]], rkE[[i, l + 1]]], {l, 0, rr[[i]] - 1}]]], {i, r}];
check["ages (f1, f2): 1:(0,0), -1:(1/2,1/2), [4]:(1/4,3/4), [3]:(1/3,2/3), [6]:(1/6,5/6), [8]:(1/8,7/8), [8']:(3/8,5/8), [4']:(1/4,3/4)",
  ages === {{0, 0}, {1/2, 1/2}, {1/4, 3/4}, {1/3, 2/3}, {1/6, 5/6}, {1/8, 7/8}, {3/8, 5/8}, {1/4, 3/4}}];
check["f1 + f2 = 1 for every twisted sector (age 1: G in SU(2)); A_i = 1 - age = (1,0,0,0,0,0,0,0)",
  And @@ Table[Total[ages[[i]]] == 1, {i, 2, r}] && Table[1 - Total[ages[[i]]], {i, r}] === {1, 0, 0, 0, 0, 0, 0, 0}];
fmin = Min /@ ages;                                                     (* (0, 1/2, 1/4, 1/3, 1/6, 1/8, 3/8, 1/4) *)

bSum[i_, k_] := Sum[BernoulliB[k + 1, l/rr[[i]]] rkE[[i, l + 1]], {l, 0, rr[[i]] - 1}];
KMAX = 20;
check["Bernoulli collapse: sum_l B_{k+1}(l/r_i) rk E_i^(l) = B_{k+1}(f1) + B_{k+1}(f2) = 2 B_{k+1}(f_min) for odd k, 0 for even k >= 2",
  And @@ Flatten@Table[bSum[i, k] == If[OddQ[k], 2 BernoulliB[k + 1, fmin[[i]]], 0], {i, r}, {k, 1, KMAX}]];
check["sector 0: sum = 2 B_{k+1};  -1: 2 (2^-k - 1) B_{k+1};  [4] and [4']: (4^-k - 2^-k) B_{k+1}  (the D4 values, unchanged)",
  And @@ Table[bSum[1, k] == 2 BernoulliB[k + 1] && bSum[2, k] == 2 (2^-k - 1) BernoulliB[k + 1] &&
     bSum[3, k] == (4^-k - 2^-k) BernoulliB[k + 1] && bSum[8, k] == (4^-k - 2^-k) BernoulliB[k + 1], {k, 1, KMAX}]];
check["[3]: sum = (3^-k - 1) B_{k+1};  [6]: sum = (6^-k - 3^-k - 2^-k + 1) B_{k+1}  (the E6 values, Bernoulli multiplication formula)",
  And @@ Table[bSum[4, k] == (3^-k - 1) BernoulliB[k + 1] && bSum[5, k] == (6^-k - 3^-k - 2^-k + 1) BernoulliB[k + 1], {k, 1, KMAX}]];
check["[8] + [8']: B_{k+1}(1/8) + B_{k+1}(3/8) + B_{k+1}(5/8) + B_{k+1}(7/8) = (8^-k - 4^-k) B_{k+1}  (multiplication formula; the two sectors separately are NOT of this form)",
  And @@ Table[bSum[6, k] + bSum[7, k] == (8^-k - 4^-k) BernoulliB[k + 1], {k, 1, KMAX}] &&
   ! (And @@ Table[bSum[6, k] == (8^-k - 4^-k) BernoulliB[k + 1]/2, {k, 1, KMAX}])];

(* Delta_i at lambda = 1 as a z-series (eq:Deltafinal), and the ratios R_c = Delta_0/Delta_c, F_c = (R_c - 1)/z *)
NZ = 10;
DeltaSer[i_] := Normal[Series[Exp[Sum[bSum[i, k]/(k (k + 1)) z^k, {k, 1, NZ}]], {z, 0, NZ}]];
Rser[i_] := Normal[Series[DeltaSer[1]/DeltaSer[i], {z, 0, NZ}]];
Fser[i_] := Normal[Series[(Rser[i] - 1)/z, {z, 0, NZ - 1}]];
(* the Gamma form, lem:gammadelta: Delta_0/Delta_c = Gamma(rho+f1) Gamma(rho+f2)/(rho Gamma(rho)^2), rho = -1/z,
   as an ASYMPTOTIC series at rho = infinity.  The Log[rho] terms cancel iff f1 + f2 = 1. *)
gammaRatio[f1_, f2_] := Module[{lg},
  lg = Simplify[Normal[Series[LogGamma[rho + f1] + LogGamma[rho + f2] - Log[rho] - 2 LogGamma[rho], {rho, Infinity, NZ + 2}]]];
  If[! FreeQ[lg, Log], Return[$Failed, Module]];
  Normal[Series[Exp[lg /. rho -> -1/z], {z, 0, NZ}]]];
check["Delta_0/Delta_c from the Bernoulli series = the Gamma form Gamma(rho+f1)Gamma(rho+f2)/(rho Gamma(rho)^2) at rho = -1/z, through z^10, all seven twisted sectors (incl. f = 1/8, 3/8)",
  And @@ Table[Module[{g = gammaRatio[ages[[i, 1]], ages[[i, 2]]]}, g =!= $Failed && Simplify[Rser[i] - g] === 0], {i, 2, r}]];
Fc = Table[Fser[i], {i, 2, r}];                                        (* Fc[[c-1]] for the twisted sector c = 2..8 *)
check["F_{-1} = 1/4 + z/32 - z^2/128 + ...  and  F_[4] = 3/16 + 9 z/512 - 39 z^2/8192 + ...  (the D4 series of def:Fc)",
  Table[Coefficient[Fc[[1]], z, k], {k, 0, 2}] === {1/4, 1/32, -1/128} &&
   Table[Coefficient[Fc[[2]], z, k], {k, 0, 2}] === {3/16, 9/512, -39/8192}];
check["F_[3] = 2/9 + 2 z/81 - 14 z^2/2187 + ...  and  F_[6] = 5/36 + 25 z/2592 - 775 z^2/279936 + ...  (the E6 series)",
  Table[Coefficient[Fc[[3]], z, k], {k, 0, 2}] === {2/9, 2/81, -14/2187} &&
   Table[Coefficient[Fc[[4]], z, k], {k, 0, 2}] === {5/36, 25/2592, -775/279936}];
check["F_[8] = 7/64 + 49 z/8192 - 931 z^2/524288 + ...  and  F_[8'] = 15/64 + 225 z/8192 - 3675 z^2/524288 + ...  (probe 1)",
  Table[Coefficient[Fc[[5]], z, k], {k, 0, 2}] === {7/64, 49/8192, -931/524288} &&
   Table[Coefficient[Fc[[6]], z, k], {k, 0, 2}] === {15/64, 225/8192, -3675/524288}];
check["F_[4'] = F_[4] (same ages), and F_{-1}, F_[4], F_[3], F_[6], F_[8], F_[8'] are SIX distinct series",
  Fc[[2]] === Fc[[7]] && Length[DeleteDuplicates[Fc]] == 6 && Length[DeleteDuplicates[Fc[[{1, 2, 3, 4, 5, 6}]]]] == 6];
check["F_c(0) = f1 f2 = f(1 - f): 1/4, 3/16, 2/9, 5/36, 7/64, 15/64, 3/16",
  Table[Coefficient[Fc[[i - 1]], z, 0], {i, 2, r}] === Table[Times @@ ages[[i]], {i, 2, r}] && Table[Times @@ ages[[i]], {i, 2, r}] === {1/4, 3/16, 2/9, 5/36, 7/64, 15/64, 3/16}];
FcReps = {2, 3, 4, 5, 6, 7};
Print["  F_[3]  = ", istr[Normal[Series[Fc[[3]], {z, 0, 4}]]]];
Print["  F_[6]  = ", istr[Normal[Series[Fc[[4]], {z, 0, 4}]]]];
Print["  F_[8]  = ", istr[Normal[Series[Fc[[5]], {z, 0, 4}]]]];
Print["  F_[8'] = ", istr[Normal[Series[Fc[[6]], {z, 0, 4}]]]];

(* ==========================================================================
   S5.  Class algebra, pairing, idempotents, central characters
   ========================================================================== *)
section["S5. Class algebra Z C[G], the Jarvis--Kimura pairing, idempotents, central characters"];

nzIdx[u_] := Flatten[Position[u, Except[0], {1}, Heads -> False]];
mult[u_, v_] := Module[{res = ConstantArray[0, nG]}, Do[res[[mtab[[a, b]]]] += u[[a]] v[[b]], {a, nzIdx[u]}, {b, nzIdx[v]}]; redW /@ res];
unitGA = UnitVector[nG, idIdx];
theta[u_] := u[[idIdx]]/nG;
K = Table[Total[UnitVector[nG, #] & /@ classes[[i]]], {i, r}];
check["class sums are central and K_1 = 1",
  And @@ Flatten@Table[mult[K[[i]], UnitVector[nG, a]] === mult[UnitVector[nG, a], K[[i]]], {i, r}, {a, nG}] && K[[1]] === unitGA];
jkProduct[i_, j_] := Module[{out = ConstantArray[0, r], k},
  Do[k = clOf[mtab[[s1, s2]]]; out[[k]] += centOrd[[k]]/nG, {s1, classes[[i]]}, {s2, classes[[j]]}]; out];
inClassBasis[u_] := Table[u[[First[classes[[i]]]]], {i, r}];
ccTab = Table[jkProduct[i, j], {i, r}, {j, r}];                        (* ccTab[[i, j, k]] = coefficient of e_k in e_i * e_j *)
check["e_i * e_j = sum (|C(s1 s2)|/|G|) e_[s1 s2] (Jarvis--Kimura) = the class algebra of 2O, all 64 products",
  And @@ Flatten@Table[ccTab[[i, j]] === inClassBasis[mult[K[[i]], K[[j]]]], {i, r}, {j, r}]];
etaJK = Table[KroneckerDelta[invClass[[i]], j]/centOrd[[i]], {i, r}, {j, r}];
check["eta_ij = delta_{i, j^-1}/|C(g_i)| equals theta(K_i K_j), theta = coefficient of 1 over |G|",
  etaJK === Table[theta[mult[K[[i]], K[[j]]]], {i, r}, {j, r}]];
check["eta IS diagonal, eta = diag(1/|C(g_i)|) = diag(1/48, 1/48, 1/8, 1/6, 1/6, 1/8, 1/8, 1/4) (all classes self-inverse; unlike E6)",
  etaJK === DiagonalMatrix[1/centOrd] && etaJK === DiagonalMatrix[{1/48, 1/48, 1/8, 1/6, 1/6, 1/8, 1/8, 1/4}]];
check["Q8 slice, degree 0: K_[4] K_[4] = 6 K_1 + 6 K_-1 + 4 K_[4] (class-sum normalisation; for e7-slice.wls) and K_-1 K_-1 = K_1",
  inClassBasis[mult[K[[3]], K[[3]]]] === {6, 6, 4, 0, 0, 0, 0, 0} && inClassBasis[mult[K[[2]], K[[2]]]] === UnitVector[8, 1]];
f = Table[redW /@ ((dims[[a]]/nG) Total@Table[chi[[a, clOf[invIdx[[b]]]]] UnitVector[nG, b], {b, nG}]), {a, r}];
nuA = (dims/nG)^2;
check["f_alpha = (d_alpha/|G|) sum_g chi_alpha(g^-1) g are orthogonal idempotents summing to 1",
  And @@ Flatten@Table[mult[f[[a]], f[[b]]] === (redW /@ (KroneckerDelta[a, b] f[[a]])), {a, r}, {b, r}] && (redW /@ Total[f]) === unitGA];
check["eta(f_alpha, f_beta) = delta_ab (d_alpha/|G|)^2", Table[theta[mult[f[[a]], f[[b]]]], {a, r}, {b, r}] === DiagonalMatrix[nuA]];
wch = Table[redW[clSize[[i]] chi[[a, i]]/dims[[a]]], {a, r}, {i, r}];  (* central characters w^(alpha)_i *)
check["1_i = sum_alpha w^(alpha)_i f_alpha with w^(alpha)_i = |cl_i| chi_alpha(g_i)/d_alpha (eq:wchar), all eight sectors",
  And @@ Table[K[[i]] === (redW /@ Total@Table[wch[[a, i]] f[[a]], {a, r}]), {i, r}]];
check["w^(alpha)_0 = 1 and every w^(alpha)_i is an algebraic integer (integer coefficients in w); w^(alpha)_c = 0 exactly where chi_alpha(g_c) = 0",
  wch[[All, 1]] === ConstantArray[1, r] && And @@ Flatten@Table[intCoeffQ[wch[[a, i]]], {a, r}, {i, r}] &&
   And @@ Flatten@Table[(wch[[a, i]] === 0) === (chi[[a, i]] === 0), {a, r}, {i, r}]];
detW = redW[Det[wch]];
absDet2 = redW[detW conjQ[detW]];
check["det[1|w] != 0 and |det[1|w]|^2 = 56358560858112 (a rational integer; the value found by probe 1, recomputed here)",
  detW =!= 0 && IntegerQ[absDet2] && absDet2 == 56358560858112];
Print["  |det w|^2 = ", absDet2, " = ", istr[FactorInteger[absDet2]], ";  det w = ", istr[detW]];
Print["  w^(alpha) rows: "]; Do[Print["    ", irrNames[[a]], ": ", istr[wch[[a]]]], {a, r}];

(* ==========================================================================
   S6.  The dictionary tau = M x, lem:mckaydict
   ========================================================================== *)
section["S6. The dictionary tau = M x (eq:Mdict) and lem:mckaydict (i), (iii); the Galois action on M"];

sQ = {0, 2, sq2, sq3, 1, s8, c8, sq2};                                  (* s_j = sqrt(2 - chi_V(g_j)) >= 0 *)
check["s_j^2 = 2 - chi_V(g_j): s = (0, 2, sqrt2, sqrt3, 1, 2sin(pi/8), 2cos(pi/8), sqrt2) = (0, 2, sqrt2, sqrt3, 1, sqrt(2-sqrt2), sqrt(2+sqrt2), sqrt2), all >= 0",
  And @@ Table[zeroQ[sQ[[i]]^2 - (2 - chi[[3, i]])], {i, r}] && And @@ Table[Re[N[toC[sQ[[i]]], 30]] >= -10^-20 && Abs[Im[N[toC[sQ[[i]]], 30]]] < 10^-20, {i, r}]];
tw = Range[2, 8];                                                       (* the seven twisted sectors: -1, [4], [3], [6], [8], [8'], [4'] *)
Mmat = Table[redW[iQ sQ[[j]] chi[[nodeChar[[k]], j]]], {j, tw}, {k, 7}];   (* tau_j = sum_k M_jk x_k *)
etaTw = etaJK[[tw, tw]];
check["lem:mckaydict (i), real form: sum_j |g_j| (2 - chi_V) chi_k chi_m = |G| C_km  (and identically with conj(chi_m): the table is real)",
  And @@ Flatten@Table[zeroQ[Sum[clSize[[j]] (2 - chi[[3, j]]) chi[[nodeChar[[k]], j]] chi[[nodeChar[[m]], j]], {j, r}] - nG Cart[[k, m]]], {k, 7}, {m, 7}] &&
   And @@ Flatten@Table[zeroQ[Sum[clSize[[j]] (2 - chi[[3, j]]) chi[[nodeChar[[k]], j]] conjQ[chi[[nodeChar[[m]], j]]], {j, r}] - nG Cart[[k, m]]], {k, 7}, {m, 7}]];
check["lem:mckaydict (iii): M^T eta M = -C with the DIAGONAL eta = diag(1/|C(g_j)|) (M_jk = i s_j chi_k(g_j))",
  And @@ Flatten@Table[zeroQ[Sum[Mmat[[j, k]] etaTw[[j, jp]] Mmat[[jp, m]], {j, 7}, {jp, 7}] + Cart[[k, m]]], {k, 7}, {m, 7}]];
detM = redW[Det[Mmat]];
check["M is invertible (det M != 0)", detM =!= 0];
cof = Table[redW[(-1)^(a + b) Det[Drop[Mmat, {b}, {a}]]], {a, 7}, {b, 7}];   (* adjugate = transposed cofactors *)
Minv = Module[{d = invQ[detM]}, Table[redW[d cof[[a, b]]], {a, 7}, {b, 7}]];
check["M^-1 computed exactly in Q(zeta_48) by the adjugate: M M^-1 = M^-1 M = 1",
  Map[redW, Mmat . Minv, {2}] === IdentityMatrix[7] && Map[redW, Minv . Mmat, {2}] === IdentityMatrix[7]];
check["complex conjugation negates M (i -> -i; s_j and the table are real): conj(M) = -M, conj(M^-1) = -M^-1",
  Map[conjQ, Mmat, {2}] === Map[redW, -Mmat, {2}] && Map[conjQ, Minv, {2}] === Map[redW, -Minv, {2}]];
galoisEps = {1, -1, -1, 1, 1, -1, -1};                                  (* sigma_5(s_c) = eps_c s_{phi(c)} on -1,[4],[3],[6],[8],[8'],[4'] *)
phiTw = {1, 2, 3, 4, 6, 5, 7};                                          (* phi = ([8] [8']) on the twisted sectors *)
check["Galois w -> w^5 on s: sigma_5(s_c) = eps_c s_{phi(c)} with eps = (1,-1,-1,1,1,-1,-1), phi = ([8] [8'])",
  And @@ Table[gal[sQ[[tw[[j]]]], 5] === redW[galoisEps[[j]] sQ[[tw[[phiTw[[j]]]]]]], {j, 7}]];
check["Galois w -> w^5 on M: sigma_5(M) = D_eps . M[[rows [8] <-> [8']]]  (row form; NOT a column permutation of M)",
  Map[gal[#, 5] &, Mmat, {2}] === Map[redW, DiagonalMatrix[galoisEps] . Mmat[[phiTw]], {2}]];
d7 = {-1, -1, 1, -1, 1, 1, -1};
check["Galois w -> w^7 on M (sqrt2 fixed, i -> -i, sqrt3, 2cos(pi/8), 2sin(pi/8) negated): sigma_7(M) = D_7 M, D_7 = diag(-1,-1,1,-1,1,1,-1)",
  Map[gal[#, 7] &, Mmat, {2}] === Map[redW, DiagonalMatrix[d7] . Mmat, {2}]];
Print["  det M = ", istr[detM]];
Print["  M (rows -1,[4],[3],[6],[8],[8'],[4']; cols E1..E7):"]; Do[Print["    ", istr[Mmat[[j]]]], {j, 7}];
Print["  M^-1 (rows E1..E7; cols -1,[4],[3],[6],[8],[8'],[4']):"]; Do[Print["    ", istr[Minv[[j]]]], {j, 7}];

(* ==========================================================================
   S7.  Symmetries: the abstract Out(2O), the normaliser, the Z2 twist, normal subgroups
   ========================================================================== *)
section["S7. Symmetries: g -> g^5 (Out(2O), not realised in SU(2)), the Z2 twist, normal subgroups"];

galois5Irrep = galIrr;
check["the class permutation of g -> g^5 is ([8] [8']) (= the abstract Out(2O) = Z2); on irreps it is (2 2'), i.e. chi_a(g^5) = chi_{gal(a)}(g)",
  galois5Class === {1, 2, 3, 4, 5, 7, 6, 8} && Table[chi[[a, galois5Class]], {a, r}] === chi[[galois5Irrep]] && galois5Irrep === {1, 2, 4, 3, 5, 6, 7, 8}];
check["it is NOT inner: no element of 2O conjugates (1+i)/sqrt2 into (-1+i)/sqrt2 (they lie in different classes)", ! MemberQ[classes[[6]], pos[g8p]]];
(* normaliser spot checks: conjugation by u = cos(pi/8) + sin(pi/8) n (exact in Q(zeta_48)) for three axes n *)
nConj[u_] := Count[Table[KeyExistsQ[posA, qmul[u, qmul[g, qconj[u]]]], {g, G}], True];
uAx = {{redW[c8/2], redW[s8/2], 0, 0}, {redW[c8/2], redW[s8 h2/2], redW[s8 h2/2], 0}, {redW[c8/2], redW[s8 sq3/6], redW[s8 sq3/6], redW[s8 sq3/6]}};
nAx = nConj /@ uAx;
check["the three unit quaternions cos(pi/8) + sin(pi/8) n, n = i, (i+j)/sqrt2, (i+j+k)/sqrt3, are unit (exact) and do NOT normalise 2O (each maps some element outside 2O); u8 in 2O does",
  And @@ Table[redW[u . u] === 1, {u, uAx}] && And @@ (# < 48 & /@ nAx) && nConj[u8] == 48];
Print["  elements of 2O kept inside 2O by conjugation with the three candidates: ", nAx, " of 48 each"];
Print["  (N_SU(2)(2O) = 2O: the octahedral group is maximal among the finite subgroups of SO(3), so no outer automorphism of 2O is realised by SU(2)-conjugation; the abstract ([8] [8']) acts on the E1 data only through the Galois automorphism w -> w^5)"];
z2 = Table[If[chi[[2, i]] === 1, 0, 1], {i, r}];
check["the Z2 twist s_c = chi_1'(g_c) is +1 on the 2T classes (1, -1, [4], [3], [6]) and -1 on [8], [8'], [4']: grades z2 = (0,0,0,0,0,1,1,1)",
  z2 === {0, 0, 0, 0, 0, 1, 1, 1} && chi[[2]] === (-1)^z2];
(* normal subgroups = unions of classes containing 1 that are closed under multiplication (class algebra; then confirmed elementwise) *)
closedQ[S_] := And @@ Flatten[Table[AllTrue[Range[r], (ccTab[[i, j, #]] == 0 || MemberQ[S, #]) &], {i, S}, {j, S}]];
normalSubs = Select[Subsets[Range[2, r]], closedQ[Prepend[#, 1]] &];
normalOrders = Sort[Table[Total[clSize[[Prepend[s, 1]]]], {s, normalSubs}]];
elemClosedQ[S_] := With[{E = Join @@ classes[[S]]}, And @@ Flatten[Table[MemberQ[E, mtab[[a, b]]], {a, E}, {b, E}]]];
check["normal subgroups of 2O: exactly 1, {+-1}, Q8 = 1 u -1 u [4], 2T = Q8 u [3] u [6], and 2O (orders 1, 2, 8, 24, 48; confirmed elementwise)",
  normalOrders === {1, 2, 8, 24, 48} && MemberQ[normalSubs, {2}] && MemberQ[normalSubs, {2, 3}] && MemberQ[normalSubs, {2, 3, 4, 5}] &&
   And @@ Table[elemClosedQ[Prepend[s, 1]], {s, normalSubs}]];
check["hence the closed subsystems: the tau_{-1} line, the Q8 slice (tau_{-1}, tau_[4]) and the 2T slice (tau_{-1}, tau_[4], tau_[3], tau_[6]); no proper normal subgroup meets [8], [8'], [4']",
  ! MemberQ[Flatten[DeleteCases[normalSubs, {2, 3, 4, 5, 6, 7, 8}]], 6 | 7 | 8]];
normalSubgroups = Table[Prepend[s, 1], {s, SortBy[normalSubs, Length]}];

(* ==========================================================================
   S8.  Negative controls
   ========================================================================== *)
section["S8. Negative controls (each must be detected)"];

etaOff = etaJK; etaOff[[6, 6]] = 0; etaOff[[7, 7]] = 0; etaOff[[6, 7]] = 1/8; etaOff[[7, 6]] = 1/8;   (* pairs [8] with [8'] *)
check["control: an OFF-diagonal pairing that pairs [8] with [8'] (the E6 pattern) is not the Frobenius form theta(K_i K_j) -- detected",
  etaOff =!= Table[theta[mult[K[[i]], K[[j]]]], {i, r}, {j, r}]];
check["control: with that off-diagonal pairing, M^T eta M = -C FAILS -- detected",
  ! (And @@ Flatten@Table[zeroQ[Sum[Mmat[[j, k]] etaOff[[tw, tw]][[j, jp]] Mmat[[jp, m]], {j, 7}, {jp, 7}] + Cart[[k, m]]], {k, 7}, {m, 7}])];
chi2sw = chi[[3, galP]];                                                (* chi_2 with its [8], [8'] values swapped (= chi_2') *)
check["control: chi_2 with its [8], [8'] values swapped is no longer orthogonal to chi_2' (it has become chi_2') and is not the trace of V -- detected",
  ! zeroQ[Sum[clSize[[i]] chi2sw[[i]] chi[[4, i]], {i, r}]] && chi2sw =!= chi[[3]]];
adjOf[chiV_] := Table[redW[Sum[clSize[[i]] chiV[[i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r}]/nG], {a, r}, {b, r}];
cartOf[ad_, nc_] := Table[2 KroneckerDelta[a, b] - ad[[nc[[a]], nc[[b]]]], {a, 7}, {b, 7}];
check["control: the McKay check with V replaced by 2' fails, and with V replaced by 2'' fails -- detected",
  cartOf[adjOf[chi[[4]]], nodeChar] =!= Cart && cartOf[adjOf[chi[[5]]], nodeChar] =!= Cart];
check["control: the labellings E2 <-> E7 and E1 <-> E5 break the Cartan check -- detected",
  cartOf[adj, nodeChar[[{1, 7, 3, 4, 5, 6, 2}]]] =!= Cart && cartOf[adj, nodeChar[[{5, 2, 3, 4, 1, 6, 7}]]] =!= Cart];
check["control: the sign character with its value on [4'] flipped to +1 is not a homomorphism -- detected",
  Module[{sb = sgn}, sb[[classes[[8]]]] = 1; ! (And @@ Flatten[Table[sb[[mtab[[a, b]]]] == sb[[a]] sb[[b]], {a, nG}, {b, nG}]])]];
check["control: an age pair (1/8, 1/8) instead of (1/8, 7/8) has no Gamma form of lem:gammadelta (Log terms survive) -- detected",
  gammaRatio[1/8, 1/8] === $Failed];
check["control: the Gamma ratio at (1/8, 7/8) does not reproduce the [8'] series (3/8, 5/8), nor the [4] series -- detected",
  Simplify[Rser[7] - gammaRatio[1/8, 7/8]] =!= 0 && Simplify[Rser[3] - gammaRatio[1/8, 7/8]] =!= 0];
check["control: sigma_5(M) is NOT M with rows [8], [8'] swapped without the signs eps, nor M itself -- detected",
  Map[gal[#, 5] &, Mmat, {2}] =!= Mmat[[phiTw]] && Map[gal[#, 5] &, Mmat, {2}] =!= Mmat];

(* ==========================================================================
   S9.  Weyl orbits, values and linear parts at the orbifold point (mirror-type data)
   ========================================================================== *)
section["S9. Weyl orbits of the fundamental weights; values and linear parts of W, Y, T at the orbifold point"];

refl[i_][v_] := v - (Cart . v)[[i]] UnitVector[7, i];                  (* simple reflection, root basis *)
orbit[v0_] := Module[{seen = <|v0 -> True|>, frontier = {v0}, new},
  While[frontier =!= {}, new = DeleteDuplicates[Flatten[Table[refl[i][v], {v, frontier}, {i, 7}], 1]];
   new = Select[new, ! KeyExistsQ[seen, #] &]; Do[seen[u] = True, {u, new}]; frontier = new]; Keys[seen]];
Cinv = Inverse[Cart]; fw = Table[Cinv[[i]], {i, 7}];                   (* fundamental weights in the root basis *)
orbs = timed["the seven Weyl orbits by BFS", Table[orbit[fw[[i]]], {i, 7}]];
orbitSizes = Length /@ orbs;
check["Weyl orbit sizes of omega_E1..E7 = (126, 2016, 10080, 4032, 756, 56, 576)", orbitSizes === {126, 2016, 10080, 4032, 756, 56, 576}];
roots = orbs[[1]];
check["omega_E1 = the highest root = marks; its orbit = the 126 roots = posRoots u -posRoots", fw[[1]] === marks && Sort[roots] === Sort[Join[posRoots, -posRoots]]];
cn[c_] := c . marks;
check["<mu, xi> is integral: c.n is an integer for every weight of all seven orbits (denominators of the root coordinates <= 2)",
  AllTrue[Flatten[Map[cn, orbs, {2}]], IntegerQ] && Max[Denominator[Flatten[orbs]]] == 2 && (cn /@ posRoots) === mBeta];
(* value and linear part at the orbifold point of S_{R,k}(x) = sum_mu w^{-k c.n} exp(k <mu, x>) by phase classes:
   degree-1 part in x = sum_p w^p acc_p . x with acc_p = sum_{mu in class p} k (Cart . c) (integer Dynkin labels); then x = Minv tau *)
phaseSum[ws_, k_] := Module[{cnt = ConstantArray[0, 48], acc = ConstantArray[0, {48, 7}], ph},
  Do[ph = Mod[-k cn[c], 48]; cnt[[ph + 1]]++; acc[[ph + 1]] += k (Cart . c), {c, ws}];
  {redW[Sum[cnt[[p + 1]] w^p, {p, 0, 47}]], Table[redW[Sum[acc[[p + 1, l]] w^p, {p, 0, 47}]], {l, 7}]}];
valLin[ws_, k_] := With[{vl = phaseSum[ws, k]}, {vl[[1]], redW /@ (vl[[2]] . Minv)}];   (* {value, linear part in tau (row over -1,[4],[3],[6],[8],[8'],[4'])} *)
Ys = timed["values and linear parts of the seven orbit sums", Table[valLin[orbs[[i]], 1], {i, 7}]];
Yxi = Ys[[All, 1]]; LY = Ys[[All, 2]];
check["Y_i(xi) = (-9, -16, -14, 0, 28, 0, 0) (orbit sums of omega_E1..E7 at the orbifold point; rational)", Yxi === {-9, -16, -14, 0, 28, 0, 0}];
LYexp = {{0, 0, 0, 1, 0, 0, 0}, {0, -7, 1, 17, 0, 0, 0}, {1, -2, -16, 16, 0, 0, 0}, {0, 0, 0, 0, 1, 1, 11}, {0, 1, 0, -8, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -8, 0, 1}};
check["linear parts L_Y of the seven orbit sums = the design's rows (rational), det L_Y = -1", LY === LYexp && Det[LY] == -1];
p56 = Table[valLin[orbs[[6]], k], {k, 4}];                             (* p_k(56) *)
P133 = Table[With[{vl = valLin[roots, k]}, {vl[[1]] + 7, vl[[2]]}], {k, 2}];   (* P_k(133) = roots + 7 zero weights *)
y576 = valLin[orbs[[7]], 1];
check["p_k(56)(xi) = (0, -4, 0, 12), k = 1..4;  P_k(133)(xi) = (-2, 2), k = 1, 2;  Y_576(xi) = 0",
  p56[[All, 1]] === {0, -4, 0, 12} && P133[[All, 1]] === {-2, 2} && y576[[1]] === 0];
lin[f_, vars_, vals_, lins_] := redW /@ Sum[(D[f, vars[[i]]] /. Thread[vars -> vals]) lins[[i]], {i, Length[vars]}];
val[f_, vars_, vals_] := redW[f /. Thread[vars -> vals]];
e2f = (q1^2 - q2)/2; e3f = (q1^3 - 3 q1 q2 + 2 q3)/6; e4f = (q1^4 - 6 q1^2 q2 + 3 q2^2 + 8 q1 q3 - 6 q4)/24;
qv = {q1, q2, q3, q4}; pv = p56[[All, 1]]; pl = p56[[All, 2]];
Wsys = {{P133[[1, 1]], P133[[1, 2]]},                                                                        (* W1 = 133 *)
  {val[e2f - q1, qv[[1 ;; 2]], P133[[All, 1]]], lin[e2f - q1, qv[[1 ;; 2]], P133[[All, 1]], P133[[All, 2]]]},   (* W2 = 8645 *)
  {val[e4f - e2f, qv, pv], lin[e4f - e2f, qv, pv, pl]},                                                      (* W3 = 365750 *)
  {val[e3f - q1, qv, pv], lin[e3f - q1, qv, pv, pl]},                                                        (* W4 = 27664 *)
  {val[e2f - 1, qv, pv], lin[e2f, qv, pv, pl]},                                                              (* W5 = 1539 *)
  {pv[[1]], pl[[1]]},                                                                                        (* W6 = 56 *)
  {redW[y576[[1]] + 6 pv[[1]]], redW /@ (y576[[2]] + 6 pl[[1]])}};                                          (* W7 = 912 = 576-orbit + 6 x 56 *)
Wxi = Wsys[[All, 1]]; LW = Wsys[[All, 2]];
LWexp = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3}, {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
check["W system (133, 8645, 365750, 27664, 1539, 56, 912 = E1..E7): W(xi) = (-2, 3, -3, 0, 1, 0, 0)", Wxi === {-2, 3, -3, 0, 1, 0, 0}];
check["linear parts L_W = the design's rows (rational), det L_W = -1 (unimodular)", LW === LWexp && Det[LW] == -1];
check["control: W7 := W_56 W_133 instead of the 912 makes the W linear part SINGULAR -- detected",
  Module[{Lf = LW}, Lf[[7]] = redW /@ (Wxi[[6]] LW[[1]] + Wxi[[1]] LW[[6]]); redW[Det[Lf]] === 0]];
Wvars = Table[WW[i], {i, 7}];
Tf = {WW[1] + 2, -WW[1]^2 + 26 WW[1] + 6 WW[2] + 12 WW[5] + 26,
  3 WW[1]^2 + 2 WW[1] (WW[5] + 8) + 3 WW[6]^2 + 3 WW[6] WW[7] + 2 WW[2] + WW[3] + 7 WW[5] + 14,
  5 WW[6]^3 + 24 (6 WW[1] - WW[5] + 21) WW[6] + 96 WW[4] + 288 WW[7], -WW[6]^2 + 8 WW[1] + 4 WW[5] + 12, WW[6], 2 WW[6] + WW[7]};   (* EnDuality.nb, RANK = 7, W_0 = 1 *)
Txi = Table[val[Tf[[A]], Wvars, Wxi], {A, 7}]; LT = Table[lin[Tf[[A]], Wvars, Wxi, LW], {A, 7}];
check["T system (EnDuality.nb RANK = 7 flat coordinates, W_0 = 1): T(xi) = (0,0,0,0,0,0,0), no shift needed", Txi === ConstantArray[0, 7]];
Tlin = Table[Module[{nz = Flatten[Position[LT[[A]], Except[0], {1}, Heads -> False]]}, If[Length[nz] == 1, nz[[1]] + 1, 0]], {A, 7}];
Tfac = Table[If[Tlin[[A]] > 0, LT[[A, Tlin[[A]] - 1]], 0], {A, 7}];
check["linear parts of T1..T7 are MONOMIAL: tau_[6], 6 tau_[3], tau_-1, 96 tau_[8'], 4 tau_[4], tau_[8], tau_[4'] (sectors (5,4,2,7,3,6,8)), det L_T = -2304",
  Tlin === {5, 4, 2, 7, 3, 6, 8} && Tfac === {1, 6, 1, 96, 4, 1, 1} && Det[LT] == -2304];
note["fallback Yres = {Y126, Y2016, Y756, Y56, Y576, W27664, W365750}: det of its linear part", redW[Det[Join[LY[[{1, 2, 5, 6, 7}]], {LW[[4]], LW[[3]]}]]]];
note["rejected Yres' = {Y126, Y2016, Y756, Y56, Y576, p2(56), p3(56)}: det of its linear part (singular per the design)", redW[Det[Join[LY[[{1, 2, 5, 6, 7}]], {pl[[2]], pl[[3]]}]]]];
Print["  L_W rows (W1..W7; cols tau_-1,[4],[3],[6],[8],[8'],[4']): ", istr[LW]];
Print["  L_T rows: ", istr[LT]];
Print["  L_Y rows: ", istr[LY]];

(* ==========================================================================
   Summary and export
   ========================================================================== *)
section["Summary"];
Print["  checks: ", $nPass, " passed, ", $nFail, " failed;  total time ", ToString[Round[AbsoluteTime[] - t00, 0.1]], " s"];
If[$nFail == 0,
  Module[{out = FileNameJoin[{pkgOut, "e7-group-data.m"}], out2 = FileNameJoin[{pkgOut, "e7-orbits.m"}]},
   Put[{"classNames" -> classNames, "irrNames" -> irrNames, "clSize" -> clSize, "centOrd" -> centOrd,
        "invClass" -> invClass, "dims" -> dims, "chi" -> chi, "ages" -> ages, "orders" -> rr,
        "sQ" -> sQ, "nodeChar" -> nodeChar, "Cart" -> Cart, "marks" -> marks, "posRoots" -> posRoots,
        "mBeta" -> mBeta, "Mmat" -> Mmat, "Minv" -> Minv, "etaJK" -> etaJK, "wch" -> wch,
        "Fc" -> Fc, "cyclotomic" -> cyc,
        "nG" -> nG, "r" -> r, "z2" -> z2, "signIrrep" -> 2, "tensorSign" -> tensorSign,
        "galois5Class" -> galois5Class, "galois5Irrep" -> galois5Irrep, "galoisEps" -> galoisEps,
        "fieldGens" -> {"i" -> iQ, "sqrt2" -> sq2, "sqrt3" -> sq3, "omega" -> om, "cos8" -> c8, "sin8" -> s8},
        "normalSubgroups" -> normalSubgroups, "sliceQ8" -> {2, 3}, "slice2T" -> {2, 3, 4, 5}, "FcReps" -> FcReps,
        "orbitSizes" -> orbitSizes, "Wxi" -> Wxi, "Txi" -> Txi, "Yxi" -> Yxi, "Tlin" -> Tlin, "Tfac" -> Tfac,
        "note" -> "Q(zeta_48) as polynomials in w mod w^16 - w^8 + 1 (degree <= 15); i = w^12, sqrt2 = w^6 + w^-6, sqrt3 = w^4 + w^-4, omega = w^16, 2cos(pi/8) = w^3 + w^-3, 2sin(pi/8) = w^9 + w^-9; sectors in the order 1, -1, [4], [3], [6], [8], [8'], [4'] (component 1 = untwisted, 2..8 twisted); irreps 1, 1', 2, 2', 2'', 3, 3', 4; nodes E1..E7 = 2, 3, 4, 3', 2', 1', 2'' (main_D.tex chain 1-2-3-4-5-6, 7 on 3); Fc[[c-1]] = F_c for the twisted sector c; Tlin/Tfac: T_A = Tfac_A tau_{Tlin_A} + O(tau^2)"},
    out];
   Print["  data written to ", out];
   Put[{"roots" -> roots, "orbits" -> orbs, "dynkin" -> Map[Cart . # &, orbs, {2}], "orbitSizes" -> orbitSizes, "marks" -> marks,
        "note" -> "E7 Weyl orbits of the fundamental weights omega_E1..E7 (root-basis coordinates, denominators <= 2) and the same as Dynkin labels Cart . c; roots = the 126 roots = orbit of omega_E1 = marks; phases at the orbifold point e^{<mu,xi>} = w^{-c.marks}"}, out2];
   Print["  orbits written to ", out2]];
  Print["ALL CHECKS PASSED"]; Exit[0],
  Print["SOME CHECKS FAILED"]; Exit[1]];
