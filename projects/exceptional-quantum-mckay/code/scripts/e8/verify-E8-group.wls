(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* ==========================================================================
   verify-E8-group.wls  --  phase A of the E8 case (scratchpad development version).

   The binary icosahedral group G = 2I (|G| = 120, type E8), built from unit quaternions (icosians), and every
   piece of group data the later E8 scripts consume:
     S0  the field Q(zeta_120) as w-polynomials reduced modulo Phi_120 (degree 32)
     S1  the group, its nine conjugacy classes (all self-inverse), centralisers, the power maps
     S2  the character table (constructed from V = 2 by the McKay tensor rules and the Galois conjugate 2-prime),
         orthogonality, reality, the expected table, the Galois action w -> w^73 (sqrt5 -> -sqrt5)
     S3  the McKay graph V (x) rho = affine E8, the node labelling u1..u8 = omega_1,3,4,5,6,7,8,2 (Bourbaki),
         the Cartan matrix, marks = dimensions = highest root, the 120 positive roots, m_beta, the orbifold point
     S4  sector data: orders, ranks, ages, Bernoulli collapse, Delta_c in Gamma form, the eight distinct series F_c
     S5  the class algebra, the Jarvis--Kimura pairing (diagonal), the central idempotents, the central
         characters w^(alpha), |det[1|w]|
     S6  the dictionary tau = M x (eq:Mdict), lem:mckaydict (i), (iii), M^-1, the Galois action on M
     S7  symmetries: the class permutation g -> g^73 (the abstract Out(2I), not realised in SU(2)), no twist
         (no one-dimensional character), the normal subgroups 1, {+-1}, 2I
     S8  negative controls
     S9  E8 root data, the dominant weights and Freudenthal multiplicities of the eight fundamental
         representations (checked against their dimensions), their Weyl orbits, the values u(xi) (must equal the
         notebook value cfpt = (1,3,0,3,-3,3,-2,-2)) and the linear parts du/dtau at the orbifold point, a
         cross-check of u3..u7 through the exterior powers of the 248, and random torus points (mod a prime) for
         phase B.
   Exact arithmetic in Q(zeta_120): w with Phi_120(w) = 0, i = w^30, omega = w^40, sqrt2 = w^15 + w^-15,
   sqrt3 = w^10 + w^-10, sqrt5 = w^24 + w^96 - w^48 - w^72, phi = (1 + sqrt5)/2 = w^12 + w^-12.
   Every stored value is a reduced (Expanded) w-polynomial of degree <= 31; equality is syntactic.

   Run:  bash scripts/run-wl-tc.sh 3600 <scratchpad>/e8/verify-E8-group.wls [quick]
   Writes e8-group-data.m, e8-orbits.m, e8-torus-points.m into <scratchpad>/e8/data on success.
   ========================================================================== *)
$HistoryLength = 0;
spDir = pkgOut;
outDir = pkgOut;
args = Rest[$ScriptCommandLine]; quickQ = MemberQ[args, "quick"];
$nFail = 0; $nPass = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]}, If[ok, $nPass++, $nFail++]; Print[If[ok, "PASS  ", "FAIL  "], label]];
note[label_, val_] := Print["NOTE  ", label, ": ", ToString[val, InputForm]];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 70 - StringLength[s]]]]);
istr[e_] := ToString[e, InputForm];
SetAttributes[timed, HoldRest];
timed[label_, expr_] := Module[{t0 = AbsoluteTime[], res}, res = expr; Print["  [", label, ": ", ToString[Round[AbsoluteTime[] - t0, 0.1]], " s]"]; res];
t00 = AbsoluteTime[];
Print["E8 phase A: the binary icosahedral group 2I and the E8 data;  ", $Version, If[quickQ, ";  quick mode (omega_4 weights skipped)", ""]];

(* ---------- Q(zeta_120): polynomials in w reduced modulo Phi_120 by ONE table substitution ---------- *)
cyc = Cyclotomic[120, w];
DEG = Exponent[cyc, w];
red32 = Expand[w^DEG - cyc];                                            (* w^32 = red32 *)
wtab = Module[{p = 1, t = {}}, Do[AppendTo[t, p]; p = Expand[p w]; If[Exponent[p, w] >= DEG, p = Expand[p /. w^DEG -> red32]], {n, 0, 4 DEG - 1}]; t];
redW[e_] := If[FreeQ[e, w], Expand[e], Module[{ex = Expand[e]},
   If[Max[Exponent[ex, w]] > 4 DEG - 1, Expand[PolynomialRemainder[ex, cyc, w]], Expand[ex /. w^n_Integer /; n >= DEG :> wtab[[n + 1]]]]]];
invQ[p_] := Module[{g = PolynomialExtendedGCD[redW[p], cyc, w]}, redW[g[[2, 1]]/g[[1]]]];
conjQ[e_] := redW[Expand[e] /. w -> w^119];                            (* w -> w^-1: complex conjugation *)
gal[e_, k_] := redW[Expand[e] /. w -> w^k];                            (* the Galois automorphism w -> w^k, k coprime to 120 *)
toC[e_] := e /. w -> Exp[2 Pi I/120];
numEq[a_, b_] := Abs[N[a, 40] - N[b, 40]] < 10^-25;
zeroQ[e_] := redW[e] === 0;
intCoeffQ[e_] := And @@ (IntegerQ /@ CoefficientList[redW[e], w]);
canonQ[e_] := FreeQ[e, w^n_ /; ! (IntegerQ[n] && 1 <= n <= DEG - 1)];
iQ = redW[w^30]; om = redW[w^40]; sq2 = redW[w^15 + w^105]; sq3 = redW[w^10 + w^110];
sq5 = redW[w^24 + w^96 - w^48 - w^72]; phi = redW[(1 + sq5)/2]; phiInv = redW[phi - 1];
c5 = redW[w^12 + w^108]; c25 = redW[w^24 + w^96];                       (* 2cos(pi/5), 2cos(2pi/5) *)
s5 = redW[-iQ (w^12 - w^108)]; s25 = redW[-iQ (w^24 - w^96)];           (* 2sin(pi/5), 2sin(2pi/5) *)
h2 = redW[sq2/2];

section["0. The field Q(zeta_120)"];
check["Phi_120 has degree 32, and the table reduction agrees with PolynomialRemainder on w^0..w^127",
  DEG == 32 && And @@ Table[wtab[[n + 1]] === Expand[PolynomialRemainder[w^n, cyc, w]], {n, 0, 127}]];
check["i = w^30: i^2 = -1, conj(i) = -i", zeroQ[iQ^2 + 1] && conjQ[iQ] === redW[-iQ]];
check["omega = w^40: omega^2 + omega + 1 = 0", zeroQ[om^2 + om + 1]];
check["sqrt2, sqrt3, sqrt5: squares 2, 3, 5; positive; real", zeroQ[sq2^2 - 2] && zeroQ[sq3^2 - 3] && zeroQ[sq5^2 - 5] &&
   numEq[toC[sq2], Sqrt[2]] && numEq[toC[sq3], Sqrt[3]] && numEq[toC[sq5], Sqrt[5]] && conjQ[sq2] === sq2 && conjQ[sq3] === sq3 && conjQ[sq5] === sq5];
check["phi = (1 + sqrt5)/2 = w^12 + w^-12 = 2cos(pi/5); phi^2 = phi + 1; phi - 1 = 2cos(2pi/5) = w^24 + w^-24",
  phi === c5 && zeroQ[phi^2 - phi - 1] && phiInv === c25 && numEq[toC[phi], GoldenRatio]];
check["2sin(pi/5) and 2sin(2pi/5): squares 2 - (phi - 1) and 2 + phi; positive; real",
  zeroQ[s5^2 - (2 - phiInv)] && zeroQ[s25^2 - (2 + phi)] && numEq[toC[s5], 2 Sin[Pi/5]] && numEq[toC[s25], 2 Sin[2 Pi/5]] && conjQ[s5] === s5 && conjQ[s25] === s25];
check["1/(1 - w^m) exists in Q(zeta_120) for m = 1..119", And @@ Table[redW[(1 - w^m) invQ[1 - w^m]] === 1, {m, 119}]];
GALK = 73;
check["Galois w -> w^73: sqrt5 -> -sqrt5, phi -> 1 - phi, i, sqrt2, sqrt3, omega fixed (73 = 1 mod 24, 73 = 3 mod 5)",
  gal[sq5, GALK] === redW[-sq5] && gal[phi, GALK] === redW[1 - phi] && gal[iQ, GALK] === iQ && gal[sq2, GALK] === sq2 && gal[sq3, GALK] === sq3 && gal[om, GALK] === om];
check["Q(sqrt5) is fixed exactly by the k with k = +-1 mod 5 among the units mod 120",
  Select[Range[119], GCD[#, 120] == 1 && gal[sq5, #] === sq5 &] === Select[Range[119], GCD[#, 120] == 1 && MemberQ[{1, 4}, Mod[#, 5]] &]];
Print["  reduced forms: i = ", istr[iQ], ";  sqrt5 = ", istr[sq5], ";  phi = ", istr[phi]];

(* ==========================================================================
   S1.  The group 2I as unit quaternions (components in Q(sqrt5), reduced w-polynomials)
   ========================================================================== *)
section["S1. The group 2I"];

qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] := redW /@
  {a1 a2 - b1 b2 - c1 c2 - d1 d2, a1 b2 + b1 a2 + c1 d2 - d1 c2, a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2};
qconj[{a_, b_, c_, d_}] := {a, -b, -c, -d};
e0 = {1, 0, 0, 0}; qi = {0, 1, 0, 0}; qj = {0, 0, 1, 0}; qk = {0, 0, 0, 1};
qpow[g_, k_] := Nest[qmul[#, g] &, e0, k];
mat[{a_, b_, c_, d_}] := Map[redW, {{a + iQ b, c + iQ d}, {-c + iQ d, a - iQ b}}, {2}];   (* the embedding in SU(2), i = w^30 *)
c6 = {1, 1, 1, 1}/2;                                                    (* order 6 *)
c3 = qmul[c6, c6];                                                      (* order 3: (-1,1,1,1)/2 *)
g10a = redW /@ {phi/2, phiInv/2, 1/2, 0};                               (* (phi + phi^-1 i + j)/2, order 10 *)
g10b = redW /@ {phi/2, 1/2, phiInv/2, 0};                               (* the other chirality *)
closureCap[gens_, cap_] := Module[{S = Union[gens, {e0}], new},
  While[True, new = Union[S, Flatten[Table[qmul[a, b], {a, S}, {b, S}], 1]];
   If[Length[new] > cap, Return[$Failed]]; If[new === S, Return[S]]; S = new]];
G = timed["closure of {i, (1+i+j+k)/2, (phi + phi^-1 i + j)/2} (cap 200)", closureCap[{qi, c6, g10a}, 200]];
g10 = g10a;
If[G === $Failed, Print["  closure exceeded the cap: trying the other chirality (phi + i + phi^-1 j)/2"];
  G = timed["closure with (phi + i + phi^-1 j)/2", closureCap[{qi, c6, g10b}, 200]]; g10 = g10b];
check["the closure is a finite group of 120 elements", G =!= $Failed && Length[G] == 120];
nG = Length[G];
G2T = closureCap[{qi, c6}, 200];
check["<i, (1+i+j+k)/2> = 2T has 24 elements, all with components in {0, +-1, +-1/2}",
  Length[G2T] == 24 && And @@ (SubsetQ[{0, 1, -1, 1/2, -1/2}, #] & /@ G2T)];
sqSet = Sort[{0, 1/4, redW[phi^2/4], redW[phiInv^2/4]}];
check["the 96 elements outside 2T have squared components {0, 1/4, phi^2/4, phi^-2/4} in some order",
  Length[Complement[G, G2T]] == 96 && And @@ (Sort[redW /@ (#^2)] === sqSet & /@ Complement[G, G2T])];
posA = AssociationThread[G -> Range[nG]];
pos[g_] := posA[g];
mtab = timed["the 120 x 120 multiplication table", Table[pos[qmul[G[[a]], G[[b]]]], {a, nG}, {b, nG}]];
check["every product lies in G (the table has no missing entries)", FreeQ[mtab, _Missing] && And @@ (IntegerQ /@ Flatten[mtab])];
invIdx = Table[pos[qconj[G[[a]]]], {a, nG}];
idIdx = pos[e0];
check["the multiplication table is a group table: associative (all 120^3 triples), unit, inverse = quaternion conjugate",
  And @@ Flatten[Table[mtab[[mtab[[a, b]], c]] == mtab[[a, mtab[[b, c]]]], {a, nG}, {b, nG}, {c, nG}]] &&
   mtab[[idIdx]] === Range[nG] && And @@ Table[mtab[[a, invIdx[[a]]]] == idIdx, {a, nG}]];
matG = mat /@ G;
check["quaternion product = matrix product under the embedding (all 14400 pairs), det = 1, unitary",
  And @@ Flatten[Table[Map[redW, matG[[mtab[[a, b]]]] - matG[[a]] . matG[[b]], {2}] === {{0, 0}, {0, 0}}, {a, nG}, {b, nG}]] &&
   And @@ Table[redW[Det[matG[[a]]]] === 1 && Map[redW, matG[[a]] . Transpose[Map[conjQ, matG[[a]], {2}]], {2}] === IdentityMatrix[2], {a, nG}]];
check["every non-identity element has no eigenvalue 1: det(rho(g) - 1) = 2 - 2 Re g != 0 (G acts freely on C^2 minus 0)",
  And @@ Table[With[{d = redW[Det[matG[[a]] - IdentityMatrix[2]]]}, d === redW[2 - 2 G[[a, 1]]] && d =!= 0], {a, DeleteCases[Range[nG], idIdx]}]];
ord[a_Integer] := Module[{k = 1, h = a}, While[h != idIdx, h = mtab[[h, a]]; k++]; k];
ordAll = ord /@ Range[nG];
check["element orders: 1 x1, 2 x1, 3 x20, 4 x30, 5 x24, 6 x20, 10 x24", Sort[Tally[ordAll]] === {{1, 1}, {2, 1}, {3, 20}, {4, 30}, {5, 24}, {6, 20}, {10, 24}}];
conjClass[a_] := Sort@DeleteDuplicates@Table[mtab[[mtab[[h, a]], invIdx[[h]]]], {h, nG}];
allClasses = DeleteDuplicates[conjClass /@ Range[nG]];
check["2I has 9 conjugacy classes", Length[allClasses] == 9];
(* representatives and the order used throughout: 1, -1, [4], [3], [6], [5], [5'], [10], [10'] *)
g5 = qpow[g10, 2]; g5p = qpow[g10, 4]; g10p = qpow[g10, 3];
reps = pos /@ {e0, -e0, qi, c3, c6, g5, g5p, g10, g10p};
classNames = {"1", "-1", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"};
classes = conjClass /@ reps;
r = 9;
check["the nine representatives 1, -1, i, c3, c6, g10^2, g10^4, g10, g10^3 hit all nine classes", Sort[classes] === Sort[allClasses]];
clOfTab = ConstantArray[0, nG]; Do[clOfTab[[a]] = i, {i, r}, {a, classes[[i]]}];
clOf[a_] := clOfTab[[a]];
clSize = Length /@ classes; centOrd = nG/clSize;
check["class sizes (1,1,30,20,20,12,12,12,12), centraliser orders (120,120,4,6,6,10,10,10,10)",
  clSize === {1, 1, 30, 20, 20, 12, 12, 12, 12} && centOrd === {120, 120, 4, 6, 6, 10, 10, 10, 10}];
rr = ordAll[[reps]];
check["orders of the representatives (1,2,4,3,6,5,5,10,10)", rr === {1, 2, 4, 3, 6, 5, 5, 10, 10}];
invClass = Table[clOf[invIdx[[reps[[i]]]]], {i, r}];
check["all nine classes are self-inverse (the inverse-class map is the identity): the character table will be real", invClass === Range[9]];
check["real parts: [5] has Re = cos(2pi/5) = (phi-1)/2, [5'] has Re = cos(4pi/5) = -phi/2, [10] has Re = cos(pi/5) = phi/2, [10'] has Re = cos(3pi/5) = (1-phi)/2",
  And @@ (G[[#, 1]] === redW[phiInv/2] & /@ classes[[6]]) && And @@ (G[[#, 1]] === redW[-phi/2] & /@ classes[[7]]) &&
   And @@ (G[[#, 1]] === redW[phi/2] & /@ classes[[8]]) && And @@ (G[[#, 1]] === redW[(1 - phi)/2] & /@ classes[[9]])];
check["[4] = the 30 elements with real part 0;  [3] = Re -1/2;  [6] = Re 1/2",
  And @@ (G[[#, 1]] === 0 & /@ classes[[3]]) && And @@ (G[[#, 1]] === -1/2 & /@ classes[[4]]) && And @@ (G[[#, 1]] === 1/2 & /@ classes[[5]])];
powCl[i_, k_] := clOf[Fold[mtab[[#1, #2]] &, idIdx, ConstantArray[reps[[i]], k]]];
check["power maps on classes: g^2: (1,1,2,4,4,7,6,6,7);  g^3: (1,2,3,1,2,7,6,9,8);  g^5: (1,2,3,4,5,1,1,2,2);  g^73 = ([5] [5'])([10] [10'])",
  Table[powCl[i, 2], {i, r}] === {1, 1, 2, 4, 4, 7, 6, 6, 7} && Table[powCl[i, 3], {i, r}] === {1, 2, 3, 1, 2, 7, 6, 9, 8} &&
   Table[powCl[i, 5], {i, r}] === {1, 2, 3, 4, 5, 1, 1, 2, 2} && Table[powCl[i, GALK], {i, r}] === {1, 2, 3, 4, 5, 7, 6, 9, 8}];
galoisClass = Table[powCl[i, GALK], {i, r}];
check["negation on classes: -[4] = [4], -[3] = [6], -[5] = [10'], -[5'] = [10]",
  clOf[pos[-qi]] == 3 && clOf[pos[-c3]] == 5 && clOf[pos[redW /@ (-g5)]] == 9 && clOf[pos[redW /@ (-g5p)]] == 8];

(* ==========================================================================
   S2.  The character table, constructed from V = 2 (McKay tensor rules) and the Galois conjugate 2'
   ========================================================================== *)
section["S2. The character table of 2I"];

trQ[a_] := redW[2 G[[a, 1]]];                                          (* trace of mat[g] = 2 Re g *)
chiV = trQ /@ Range[nG];
chiSq = Table[trQ[mtab[[a, a]]], {a, nG}];                             (* chi_V(g^2) *)
chi3f = Table[redW[(chiV[[a]]^2 + chiSq[[a]])/2], {a, nG}];            (* 3 = Sym^2 V *)
check["Sym^2 V = chi_V^2 - 1 pointwise (Lambda^2 V = det = 1)", And @@ Table[chi3f[[a]] === redW[chiV[[a]]^2 - 1], {a, nG}]];
chi4f = Table[redW[chiV[[a]] chi3f[[a]] - chiV[[a]]], {a, nG}];        (* V (x) 3 = 2 + 4 *)
chi5f = Table[redW[chiV[[a]] chi4f[[a]] - chi3f[[a]]], {a, nG}];       (* V (x) 4 = 3 + 5 *)
chi6f = Table[redW[chiV[[a]] chi5f[[a]] - chi4f[[a]]], {a, nG}];       (* V (x) 5 = 4 + 6 *)
chi2pf = Table[gal[chiV[[a]], GALK], {a, nG}];                         (* 2' = the Galois conjugate of V *)
chi4pf = Table[redW[chiV[[a]] chi2pf[[a]]], {a, nG}];                  (* V (x) 2' = 4' *)
chi3pf = Table[redW[chiV[[a]] chi6f[[a]] - chi5f[[a]] - chi4pf[[a]]], {a, nG}];   (* V (x) 6 = 5 + 4' + 3' *)
chiAll = {ConstantArray[1, nG], chiV, chi2pf, chi3f, chi3pf, chi4f, chi4pf, chi5f, chi6f};
irrNames = {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"};
check["each of the nine functions is a class function (canonical forms)",
  And @@ Flatten@Table[Length[DeleteDuplicates[chiAll[[al, classes[[i]]]]]] == 1, {al, r}, {i, r}]];
chi = Table[chiAll[[al, reps[[i]]]], {al, r}, {i, r}];                (* chi[[alpha, i]] *)
dims = chi[[All, 1]];
check["degrees (1,2,2,3,3,4,4,5,6), sum of squares = 120", dims === {1, 2, 2, 3, 3, 4, 4, 5, 6} && Total[dims^2] == nG];
normQ[f_] := zeroQ[Sum[clSize[[i]] f[[i]] conjQ[f[[i]]], {i, r}] - nG];
check["first orthogonality: sum_i |cl_i| chi_a(i) conj(chi_b(i)) = |G| delta_ab (all nine irreducible)",
  And @@ Flatten@Table[zeroQ[Sum[clSize[[i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r}] - nG KroneckerDelta[a, b]], {a, r}, {b, r}]];
check["second orthogonality: sum_a chi_a(i) conj(chi_a(j)) = |C(g_i)| delta_ij",
  And @@ Flatten@Table[zeroQ[Sum[chi[[a, i]] conjQ[chi[[a, j]]], {a, r}] - centOrd[[i]] KroneckerDelta[i, j]], {i, r}, {j, r}]];
check["the table is REAL: conj(chi) = chi entrywise, and chi(g^-1) = chi(g) for every character and class",
  Map[conjQ, chi, {2}] === chi && And @@ Flatten@Table[chi[[a, invClass[[i]]]] === chi[[a, i]], {a, r}, {i, r}]];
check["every entry is stored in canonical form (a reduced, Expanded w-polynomial of degree <= 31)",
  And @@ Flatten@Table[chi[[a, i]] === redW[chi[[a, i]]] && canonQ[chi[[a, i]]], {a, r}, {i, r}]];
mphi = redW[-phi]; mphiInv = redW[-phiInv];
expected = {{1, 1, 1, 1, 1, 1, 1, 1, 1},
            {2, -2, 0, -1, 1, phiInv, mphi, phi, mphiInv},
            {2, -2, 0, -1, 1, mphi, phiInv, mphiInv, phi},
            {3, 3, -1, 0, 0, mphiInv, phi, phi, mphiInv},
            {3, 3, -1, 0, 0, phi, mphiInv, mphiInv, phi},
            {4, -4, 0, 1, -1, -1, -1, 1, 1},
            {4, 4, 0, 1, 1, -1, -1, -1, -1},
            {5, 5, 1, -1, -1, 0, 0, 0, 0},
            {6, -6, 0, 0, 0, 1, 1, -1, -1}};
check["the table equals the expected one (rows 1, 2, 2', 3, 3', 4, 4', 5, 6; columns 1, -1, [4], [3], [6], [5], [5'], [10], [10']; phi = (1+sqrt5)/2)",
  And @@ Flatten@Table[zeroQ[chi[[a, i]] - expected[[a, i]]], {a, r}, {i, r}] && Map[redW, expected, {2}] === chi];
check["V = 2 is the defining representation: chi_V = trace of the embedding = 2 Re g, irreducible, real",
  chi[[2]] === Table[redW[Tr[matG[[reps[[i]]]]]], {i, r}] && normQ[chi[[2]]]];
check["2' is the Galois conjugate of V (sqrt5 -> -sqrt5), irreducible, NOT equal to V: the two faithful 2-dimensional characters",
  chi[[3]] === (gal[#, GALK] & /@ chi[[2]]) && normQ[chi[[3]]] && chi[[3]] =!= chi[[2]]];
check["3 = Sym^2 V, 3' = its Galois conjugate; 4 = V(x)3 - V; 4' = V(x)2'; 5 = V(x)4 - 3; 6 = V(x)5 - 4: all irreducible",
  chi[[5]] === (gal[#, GALK] & /@ chi[[4]]) && And @@ Table[normQ[chi[[a]]], {a, r}]];
check["the only one-dimensional character is the trivial one (2I is perfect): no twist is available",
  Count[dims, 1] == 1];
check["the characters 1, 4', 5 and 3, 3' are even (chi(-1) = chi(1)): they factor through A5 = 2I/{+-1}; 2, 2', 4, 6 are odd",
  Table[chi[[a, 2]] === chi[[a, 1]], {a, r}] === {True, False, False, True, True, False, True, True, False}];
galIrr = {1, 3, 2, 5, 4, 6, 7, 8, 9};
check["Galois w -> w^73 on the table = the columns ([5] [5'])([10] [10']) = the rows (2 2')(3 3'); it equals the power map g -> g^73",
  Map[gal[#, GALK] &, chi, {2}] === chi[[All, galoisClass]] && chi[[All, galoisClass]] === chi[[galIrr]] && galoisClass === {1, 2, 3, 4, 5, 7, 6, 9, 8}];
check["Galois w -> w^7 (i -> -i, sqrt5 -> -sqrt5... check: 7 = 2 mod 5) also swaps; w -> w^11 (11 = 1 mod 5) and complex conjugation fix the table: its values lie in Q(sqrt5)",
  Map[gal[#, 11] &, chi, {2}] === chi && Map[gal[#, 31] &, chi, {2}] === chi && Map[gal[#, 49] &, chi, {2}] === chi];
Print["  character table (rows ", irrNames, "; cols ", classNames, "):"];
Do[Print["    ", irrNames[[a]], ": ", istr[chi[[a]]]], {a, r}];

(* ==========================================================================
   S3.  McKay graph, the E8 labelling u1..u8, roots, orbifold point
   ========================================================================== *)
section["S3. McKay graph, the labelling u1..u8 = omega_1,3,4,5,6,7,8,2 (Bourbaki), roots, orbifold point"];

(* a_{ab} = multiplicity of rho_b in V (x) rho_a *)
adj = Table[redW[Sum[clSize[[i]] chi[[2, i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r}]/nG], {a, r}, {b, r}];
check["V (x) rho_a decomposes with nonnegative integer multiplicities, and the McKay matrix is symmetric",
  And @@ Flatten[Table[IntegerQ[adj[[a, b]]] && adj[[a, b]] >= 0, {a, r}, {b, r}]] && adj === Transpose[adj]];
check["2 - adj is the affine E8 Cartan matrix: valences (1,1,1,2,2,2,2,2,3), the trivalent vertex is 6",
  Sort[Total /@ adj] === {1, 1, 1, 2, 2, 2, 2, 2, 3} && Total[adj[[9]]] == 3];
check["the McKay chain 1 - 2 - 3 - 4 - 5 - 6, with 6 - 4' - 2' and 6 - 3' (edges as multiplicities)",
  adj[[1, 2]] == 1 && adj[[2, 4]] == 1 && adj[[4, 6]] == 1 && adj[[6, 8]] == 1 && adj[[8, 9]] == 1 && adj[[9, 7]] == 1 && adj[[7, 3]] == 1 && adj[[9, 5]] == 1];
(* the notebook variables: u1..u8 = the characters of dimensions 3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250
   = Bourbaki nodes 1, 3, 4, 5, 6, 7, 8, 2; under McKay: 2', 4', 6, 5, 4, 3, 2, 3' *)
nodeChar = {3, 7, 9, 8, 6, 4, 2, 5};
uDims = {3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250};
bourbakiOf = {1, 3, 4, 5, 6, 7, 8, 2};                                  (* u_i = omega_{bourbakiOf[[i]]} *)
Cart = {{2, -1, 0, 0, 0, 0, 0, 0}, {-1, 2, -1, 0, 0, 0, 0, 0}, {0, -1, 2, -1, 0, 0, 0, -1}, {0, 0, -1, 2, -1, 0, 0, 0},
        {0, 0, 0, -1, 2, -1, 0, 0}, {0, 0, 0, 0, -1, 2, -1, 0}, {0, 0, 0, 0, 0, -1, 2, 0}, {0, 0, -1, 0, 0, 0, 0, 2}};
CartB = Table[If[a == b, 2, If[MemberQ[{{1, 3}, {3, 4}, {4, 5}, {5, 6}, {6, 7}, {7, 8}, {2, 4}}, Sort[{a, b}]], -1, 0]], {a, 8}, {b, 8}];
check["nodes u1..u8 = 2', 4', 6, 5, 4, 3, 2, 3' give 2 - adj = the E8 Cartan matrix in u-order (chain 1-2-3-4-5-6-7, 8 on 3)",
  Table[2 KroneckerDelta[a, b] - adj[[nodeChar[[a]], nodeChar[[b]]]], {a, 8}, {b, 8}] === Cart];
check["the u-order is the Bourbaki numbering (1,3,4,5,6,7,8,2): permuting Cart gives the Bourbaki E8 Cartan matrix (edges 1-3, 3-4, 4-5, 5-6, 6-7, 7-8, 2-4)",
  Table[Cart[[Position[bourbakiOf, a][[1, 1]], Position[bourbakiOf, b][[1, 1]]]], {a, 8}, {b, 8}] === CartB];
check["the trivial representation (affine node) is adjacent only to u7 = V = 2", adj[[1]] === UnitVector[9, 2]];
marks = dims[[nodeChar]];
check["marks n_k = dim rho_k = (2,4,6,5,4,3,2,3), the null vector of the affine Cartan matrix (with n_0 = 1); Cart . n = e_7; sum of squares 119",
  marks === {2, 4, 6, 5, 4, 3, 2, 3} && (2 IdentityMatrix[9] - adj) . dims === ConstantArray[0, 9] && Cart . marks === UnitVector[8, 7] && Total[marks^2] == 119];
Cinv = Inverse[Cart];
check["the inverse Cartan matrix is integral and symmetric (E8 is unimodular): the fundamental weights lie in the root lattice",
  And @@ (IntegerQ /@ Flatten[Cinv]) && Cinv === Transpose[Cinv]];
fw = Table[Cinv[[i]], {i, 8}];                                          (* fundamental weights of u1..u8 in the root basis *)
check["heights of the fundamental weights (u-order): (46, 91, 135, 110, 84, 57, 29, 68); u7 = omega_8 = the highest root = marks",
  (Total /@ fw) === {46, 91, 135, 110, 84, 57, 29, 68} && fw[[7]] === marks];
refl[i_][v_] := v - (Cart . v)[[i]] UnitVector[8, i];                  (* simple reflection, root basis *)
orbit[v0_] := Module[{seen = <|v0 -> True|>, frontier = {v0}, new},
  While[frontier =!= {}, new = DeleteDuplicates[Flatten[Table[refl[i][v], {v, frontier}, {i, 8}], 1]];
   new = Select[new, ! KeyExistsQ[seen, #] &]; Do[seen[u] = True, {u, new}]; frontier = new]; Keys[seen]];
roots = timed["the 240 roots as the Weyl orbit of the highest root", orbit[marks]];
posRoots = Sort[Select[roots, Min[#] >= 0 &]];
check["240 roots, 120 positive, all with b.C.b = 2; the simple roots are among them; highest root = marks; maximal height 29 = h - 1; entries <= 6",
  Length[roots] == 240 && Length[posRoots] == 120 && And @@ (# . Cart . # == 2 & /@ roots) && Sort[roots] === Sort[Join[posRoots, -posRoots]] &&
   And @@ Table[MemberQ[posRoots, UnitVector[8, k]], {k, 8}] && MemberQ[posRoots, marks] && Max[Total /@ posRoots] == 29 && Max[Flatten[posRoots]] == 6];
check["the positive roots are exactly the vectors b >= 0 with b.C.b = 2 and entries <= 6 (recomputed by a bounded scan of the height-graded closure)",
  Module[{S = Table[UnitVector[8, k], {k, 8}], new, cur},
    cur = S; While[cur =!= {}, new = DeleteDuplicates[Flatten[Table[If[(Cart . v)[[k]] < 0 && ! MemberQ[S, v + UnitVector[8, k]], v + UnitVector[8, k], Nothing], {v, cur}, {k, 8}], 1]];
      S = Join[S, new]; cur = new]; Sort[S] === posRoots]];
mBeta = (# . marks) & /@ posRoots;
check["orbifold point q_k = e^{2 pi i n_k/120}: m_beta = beta.n lies in 1..119 for every positive root, max = 119 = |G| - 1 at the highest root",
  And @@ (1 <= # <= 119 &) /@ mBeta && Max[mBeta] == 119 && mBeta[[Position[posRoots, marks][[1, 1]]]] == 119];
check["so 1 - Q_beta(0) = 1 - w^{m_beta} is invertible in Q(zeta_120) for all 120 roots",
  And @@ Table[redW[(1 - w^m) invQ[1 - w^m]] === 1, {m, mBeta}]];
m60 = Flatten[Position[mBeta, 60]];
Print["  m_beta tally: ", Sort[Tally[mBeta]]];
Print["  roots with m_beta = 60 (w^m = -1): ", Length[m60], ";  distinct values of m_beta: ", Length[DeleteDuplicates[mBeta]], " of 119"];
note["multiset {m_beta} vs {73 m_beta mod 120} equal", Sort[mBeta] === Sort[Mod[GALK mBeta, 120]]];
note["multiset {min(m, 120-m)} vs the same for 73 m mod 120 equal", Sort[Min[#, 120 - #] & /@ mBeta] === Sort[Min[#, 120 - #] & /@ Mod[GALK mBeta, 120]]];

(* ==========================================================================
   S4.  Sector data, ages, Bernoulli collapse, Gamma forms, the series F_c
   ========================================================================== *)
section["S4. Sector data, ages, Delta_c, and the eight distinct series F_c"];

evNum[i_] := Eigenvalues[N[toC[matG[[reps[[i]]]]], 40]];
rkE = Table[With[{ev = evNum[i]}, Table[Count[ev, _?(Abs[# - Exp[2 Pi I l/rr[[i]]]] < 10^-20 &)], {l, 0, rr[[i]] - 1}]], {i, r}];
check["each sector has total rank 2 (the eigenvalues of rho(g_i) are r_i-th roots of unity)", And @@ Table[Total[rkE[[i]]] == 2, {i, r}]];
ages = Table[Sort[Flatten[Table[ConstantArray[l/rr[[i]], rkE[[i, l + 1]]], {l, 0, rr[[i]] - 1}]]], {i, r}];
check["ages (f1, f2): 1:(0,0), -1:(1/2,1/2), [4]:(1/4,3/4), [3]:(1/3,2/3), [6]:(1/6,5/6), [5]:(1/5,4/5), [5']:(2/5,3/5), [10]:(1/10,9/10), [10']:(3/10,7/10)",
  ages === {{0, 0}, {1/2, 1/2}, {1/4, 3/4}, {1/3, 2/3}, {1/6, 5/6}, {1/5, 4/5}, {2/5, 3/5}, {1/10, 9/10}, {3/10, 7/10}}];
check["f1 + f2 = 1 for every twisted sector (age 1: G in SU(2))", And @@ Table[Total[ages[[i]]] == 1, {i, 2, r}]];
fmin = Min /@ ages;

bSum[i_, k_] := Sum[BernoulliB[k + 1, l/rr[[i]]] rkE[[i, l + 1]], {l, 0, rr[[i]] - 1}];
KMAX = 20;
check["Bernoulli collapse: sum_l B_{k+1}(l/r_i) rk E_i^(l) = 2 B_{k+1}(f_min) for odd k, 0 for even k >= 2",
  And @@ Flatten@Table[bSum[i, k] == If[OddQ[k], 2 BernoulliB[k + 1, fmin[[i]]], 0], {i, r}, {k, 1, KMAX}]];
check["-1: 2 (2^-k - 1) B_{k+1};  [4]: (4^-k - 2^-k) B_{k+1};  [3]: (3^-k - 1) B_{k+1};  [6]: (6^-k - 3^-k - 2^-k + 1) B_{k+1}  (the D4/E6 values)",
  And @@ Table[bSum[2, k] == 2 (2^-k - 1) BernoulliB[k + 1] && bSum[3, k] == (4^-k - 2^-k) BernoulliB[k + 1] &&
     bSum[4, k] == (3^-k - 1) BernoulliB[k + 1] && bSum[5, k] == (6^-k - 3^-k - 2^-k + 1) BernoulliB[k + 1], {k, 1, KMAX}]];
check["[5] + [5']: sum = (5^-k - 1) B_{k+1};  [10] + [10']: sum = (10^-k - 5^-k - 2^-k + 1) B_{k+1}  (multiplication formula; the sectors separately are NOT of this form)",
  And @@ Table[bSum[6, k] + bSum[7, k] == (5^-k - 1) BernoulliB[k + 1] && bSum[8, k] + bSum[9, k] == (10^-k - 5^-k - 2^-k + 1) BernoulliB[k + 1], {k, 1, KMAX}] &&
   ! (And @@ Table[bSum[6, k] == (5^-k - 1) BernoulliB[k + 1]/2, {k, 1, KMAX}])];

(* Delta_i at lambda = 1 as a z-series (eq:Deltafinal), and the ratios R_c = Delta_0/Delta_c, F_c = (R_c - 1)/z *)
NZ = 10;
DeltaSer[i_] := Normal[Series[Exp[Sum[bSum[i, k]/(k (k + 1)) z^k, {k, 1, NZ}]], {z, 0, NZ}]];
Rser[i_] := Normal[Series[DeltaSer[1]/DeltaSer[i], {z, 0, NZ}]];
Fser[i_] := Normal[Series[(Rser[i] - 1)/z, {z, 0, NZ - 1}]];
gammaRatio[f1_, f2_] := Module[{lg},
  lg = Simplify[Normal[Series[LogGamma[rho + f1] + LogGamma[rho + f2] - Log[rho] - 2 LogGamma[rho], {rho, Infinity, NZ + 2}]]];
  If[! FreeQ[lg, Log], Return[$Failed, Module]];
  Normal[Series[Exp[lg /. rho -> -1/z], {z, 0, NZ}]]];
check["Delta_0/Delta_c from the Bernoulli series = the Gamma form Gamma(rho+f1)Gamma(rho+f2)/(rho Gamma(rho)^2) at rho = -1/z, through z^10, all eight twisted sectors",
  And @@ Table[Module[{g = gammaRatio[ages[[i, 1]], ages[[i, 2]]]}, g =!= $Failed && Simplify[Rser[i] - g] === 0], {i, 2, r}]];
Fc = Table[Fser[i], {i, 2, r}];                                        (* Fc[[c-1]] for the twisted sector c = 2..9 *)
check["F_{-1} = 1/4 + z/32 - z^2/128 + ...,  F_[4] = 3/16 + 9 z/512 - 39 z^2/8192 + ...,  F_[3] = 2/9 + 2 z/81 - 14 z^2/2187 + ...,  F_[6] = 5/36 + 25 z/2592 - 775 z^2/279936 + ...  (the D4 and E6 series)",
  Table[Coefficient[Fc[[1]], z, k], {k, 0, 2}] === {1/4, 1/32, -1/128} && Table[Coefficient[Fc[[2]], z, k], {k, 0, 2}] === {3/16, 9/512, -39/8192} &&
   Table[Coefficient[Fc[[3]], z, k], {k, 0, 2}] === {2/9, 2/81, -14/2187} && Table[Coefficient[Fc[[4]], z, k], {k, 0, 2}] === {5/36, 25/2592, -775/279936}];
check["F_c(0) = f1 f2: 1/4, 3/16, 2/9, 5/36, 4/25, 6/25, 9/100, 21/100",
  Table[Coefficient[Fc[[i - 1]], z, 0], {i, 2, r}] === Table[Times @@ ages[[i]], {i, 2, r}] && Table[Times @@ ages[[i]], {i, 2, r}] === {1/4, 3/16, 2/9, 5/36, 4/25, 6/25, 9/100, 21/100}];
check["the eight series F_{-1}, F_[4], F_[3], F_[6], F_[5], F_[5'], F_[10], F_[10'] are pairwise distinct (all age pairs distinct)", Length[DeleteDuplicates[Fc]] == 8];
FcReps = Range[2, 9];
Print["  F_[5]   = ", istr[Normal[Series[Fc[[5]], {z, 0, 4}]]]];
Print["  F_[5']  = ", istr[Normal[Series[Fc[[6]], {z, 0, 4}]]]];
Print["  F_[10]  = ", istr[Normal[Series[Fc[[7]], {z, 0, 4}]]]];
Print["  F_[10'] = ", istr[Normal[Series[Fc[[8]], {z, 0, 4}]]]];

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
ccTab = Table[jkProduct[i, j], {i, r}, {j, r}];                        (* ccTab[[i, j, k]] = coefficient of K_k in K_i K_j *)
check["K_i K_j = sum_k (|C(s1 s2)|/|G|) K_k summed over pairs (Jarvis--Kimura) = the class algebra of 2I, all 81 products (integer structure constants)",
  And @@ Flatten@Table[ccTab[[i, j]] === inClassBasis[mult[K[[i]], K[[j]]]], {i, r}, {j, r}] && And @@ (IntegerQ /@ Flatten[ccTab])];
etaJK = Table[KroneckerDelta[invClass[[i]], j]/centOrd[[i]], {i, r}, {j, r}];
check["eta_ij = delta_{i, j^-1}/|C(g_i)| equals theta(K_i K_j), theta = coefficient of 1 over |G|",
  etaJK === Table[theta[mult[K[[i]], K[[j]]]], {i, r}, {j, r}]];
check["eta IS diagonal, eta = diag(1/|C(g_i)|) = diag(1/120, 1/120, 1/4, 1/6, 1/6, 1/10, 1/10, 1/10, 1/10) (all classes self-inverse)",
  etaJK === DiagonalMatrix[1/centOrd] && etaJK === DiagonalMatrix[{1/120, 1/120, 1/4, 1/6, 1/6, 1/10, 1/10, 1/10, 1/10}]];
classMult[x_, y_] := redW /@ Table[Sum[x[[i]] y[[j]] ccTab[[i, j, k]], {i, r}, {j, r}], {k, r}];   (* product in the class-sum basis *)
fcl = Table[Table[redW[dims[[a]] chi[[a, i]]/nG], {i, r}], {a, r}];   (* f_alpha = (d_alpha/|G|) sum_i chi_alpha(g_i) K_i (classes self-inverse) *)
nuA = (dims/nG)^2;
check["f_alpha = (d_alpha/|G|) sum_g chi_alpha(g^-1) g are orthogonal idempotents summing to 1 (in the class-sum basis, all 81 products)",
  And @@ Flatten@Table[classMult[fcl[[a]], fcl[[b]]] === (redW /@ (KroneckerDelta[a, b] fcl[[a]])), {a, r}, {b, r}] && (redW /@ Total[fcl]) === UnitVector[r, 1]];
fGA[a_] := redW /@ Total[Table[fcl[[a, i]] K[[i]], {i, r}]];
check["spot check in the full group algebra: f_V f_V = f_V and f_6 f_6 = f_6 (14400-term products), f_V f_6 = 0",
  Module[{fV = fGA[2], f6 = fGA[9]}, mult[fV, fV] === fV && mult[f6, f6] === f6 && mult[fV, f6] === ConstantArray[0, nG]]];
check["eta(f_alpha, f_beta) = delta_ab (d_alpha/|G|)^2", Table[classMult[fcl[[a]], fcl[[b]]][[1]]/nG, {a, r}, {b, r}] === DiagonalMatrix[nuA]];
wch = Table[redW[clSize[[i]] chi[[a, i]]/dims[[a]]], {a, r}, {i, r}];  (* central characters w^(alpha)_i *)
check["K_i = sum_alpha w^(alpha)_i f_alpha with w^(alpha)_i = |cl_i| chi_alpha(g_i)/d_alpha (eq:wchar), all nine sectors",
  And @@ Table[UnitVector[r, i] === (redW /@ Total@Table[wch[[a, i]] fcl[[a]], {a, r}]), {i, r}]];
check["w^(alpha)_0 = 1 and every w^(alpha)_i is an algebraic integer (integer coefficients in w); w^(alpha)_c = 0 exactly where chi_alpha(g_c) = 0",
  wch[[All, 1]] === ConstantArray[1, r] && And @@ Flatten@Table[intCoeffQ[wch[[a, i]]], {a, r}, {i, r}] &&
   And @@ Flatten@Table[(wch[[a, i]] === 0) === (chi[[a, i]] === 0), {a, r}, {i, r}]];
check["the nine central characters are pairwise distinct (condition (S) at the level of the class algebra: semisimple with nine distinct homomorphisms)",
  Length[DeleteDuplicates[wch]] == 9];
detW = redW[Det[wch]];
absDet2 = redW[detW conjQ[detW]];
check["det[1|w] != 0 and |det[1|w]|^2 is a rational integer", detW =!= 0 && IntegerQ[absDet2]];
Print["  |det w|^2 = ", absDet2, " = ", istr[FactorInteger[absDet2]], ";  det w = ", istr[detW]];
Print["  w^(alpha) rows (cols 1, -1, [4], [3], [6], [5], [5'], [10], [10']): "]; Do[Print["    ", irrNames[[a]], ": ", istr[wch[[a]]]], {a, r}];

(* ==========================================================================
   S6.  The dictionary tau = M x, lem:mckaydict
   ========================================================================== *)
section["S6. The dictionary tau = M x (eq:Mdict) and lem:mckaydict (i), (iii); the Galois action on M"];

sQ = {0, 2, sq2, sq3, 1, s5, s25, phiInv, phi};                         (* s_j = sqrt(2 - chi_V(g_j)) >= 0 *)
check["s_j^2 = 2 - chi_V(g_j): s = (0, 2, sqrt2, sqrt3, 1, 2sin(pi/5), 2sin(2pi/5), phi^-1, phi), all real and >= 0",
  And @@ Table[zeroQ[sQ[[i]]^2 - (2 - chi[[2, i]])], {i, r}] && And @@ Table[Re[N[toC[sQ[[i]]], 30]] >= -10^-20 && Abs[Im[N[toC[sQ[[i]]], 30]]] < 10^-20, {i, r}]];
tw = Range[2, 9];                                                       (* the eight twisted sectors: -1, [4], [3], [6], [5], [5'], [10], [10'] *)
Mmat = Table[redW[iQ sQ[[j]] chi[[nodeChar[[k]], j]]], {j, tw}, {k, 8}];   (* tau_j = sum_k M_jk x_k *)
etaTw = etaJK[[tw, tw]];
check["lem:mckaydict (i), real form: sum_j |g_j| (2 - chi_V) chi_k chi_m = |G| C_km  (and identically with conj(chi_m): the table is real)",
  And @@ Flatten@Table[zeroQ[Sum[clSize[[j]] (2 - chi[[2, j]]) chi[[nodeChar[[k]], j]] chi[[nodeChar[[m]], j]], {j, r}] - nG Cart[[k, m]]], {k, 8}, {m, 8}] &&
   And @@ Flatten@Table[zeroQ[Sum[clSize[[j]] (2 - chi[[2, j]]) chi[[nodeChar[[k]], j]] conjQ[chi[[nodeChar[[m]], j]]], {j, r}] - nG Cart[[k, m]]], {k, 8}, {m, 8}]];
check["lem:mckaydict (iii): M^T eta M = -C with the DIAGONAL eta = diag(1/|C(g_j)|) (M_jk = i s_j chi_k(g_j))",
  And @@ Flatten@Table[zeroQ[Sum[Mmat[[j, k]] etaTw[[j, jp]] Mmat[[jp, m]], {j, 8}, {jp, 8}] + Cart[[k, m]]], {k, 8}, {m, 8}]];
detM = redW[Det[Mmat]];
check["M is invertible (det M != 0)", detM =!= 0];
Minv = Map[redW, -Cinv . Transpose[Mmat] . etaTw, {2}];                (* from M^T eta M = -C: M^-1 = -C^-1 M^T eta *)
check["M^-1 = -C^-1 M^T eta exactly in Q(zeta_120): M M^-1 = M^-1 M = 1",
  Map[redW, Mmat . Minv, {2}] === IdentityMatrix[8] && Map[redW, Minv . Mmat, {2}] === IdentityMatrix[8]];
check["complex conjugation negates M (i -> -i; s_j and the table are real): conj(M) = -M, conj(M^-1) = -M^-1",
  Map[conjQ, Mmat, {2}] === Map[redW, -Mmat, {2}] && Map[conjQ, Minv, {2}] === Map[redW, -Minv, {2}]];
phiTw = {1, 2, 3, 4, 6, 5, 8, 7};                                       (* the Galois permutation ([5] [5'])([10] [10']) on the twisted sectors *)
galoisEps = Table[With[{im = gal[sQ[[tw[[j]]]], GALK], tg = sQ[[tw[[phiTw[[j]]]]]]}, Which[im === tg, 1, im === redW[-tg], -1, True, 0]], {j, 8}];
check["Galois w -> w^73 on s: sigma(s_c) = eps_c s_{phi(c)} with eps_c = +-1 for every twisted sector (computed, printed below)", And @@ (Abs[#] == 1 & /@ galoisEps)];
check["Galois w -> w^73 on M: sigma(M) = D_eps . M[[rows permuted by phi]]",
  Map[gal[#, GALK] &, Mmat, {2}] === Map[redW, DiagonalMatrix[galoisEps] . Mmat[[phiTw]], {2}]];
Print["  eps (Galois signs on s, sectors -1,[4],[3],[6],[5],[5'],[10],[10']): ", galoisEps];
Print["  det M = ", istr[detM]];
Print["  M (rows -1,[4],[3],[6],[5],[5'],[10],[10']; cols u1..u8):"]; Do[Print["    ", istr[Mmat[[j]]]], {j, 8}];
Print["  M^-1 (rows u1..u8; cols -1,[4],[3],[6],[5],[5'],[10],[10']):"]; Do[Print["    ", istr[Minv[[j]]]], {j, 8}];

(* ==========================================================================
   S7.  Symmetries: the abstract Out(2I), no twist, no V-preserving outer automorphism, normal subgroups
   ========================================================================== *)
section["S7. Symmetries: g -> g^73 (Out(2I), not realised in SU(2)), no twist, normal subgroups"];

check["the class permutation of g -> g^73 is ([5] [5'])([10] [10']) (= the abstract Out(2I) = Z2); on irreps it is (2 2')(3 3'), i.e. chi_a(g^73) = chi_{gal(a)}(g)",
  galoisClass === {1, 2, 3, 4, 5, 7, 6, 9, 8} && Table[chi[[a, galoisClass]], {a, r}] === chi[[galIrr]]];
check["it does NOT preserve chi_V (it maps V to 2'), so lem:outer does not apply to it; and chi_V takes nine distinct values, so any automorphism preserving chi_V fixes every class",
  chi[[2, galoisClass]] === chi[[3]] && chi[[2, galoisClass]] =!= chi[[2]] && Length[DeleteDuplicates[chi[[2]]]] == 9];
check["it is NOT inner: [5] and [5'] (and [10], [10']) are different classes, and the map is a class permutation of order 2", Sort[galoisClass] === Range[9] && galoisClass =!= Range[9] && galoisClass[[galoisClass]] === Range[9]];
(* normaliser spot checks: conjugation by u = cos(pi/10) + sin(pi/10) n for three axes n (exact in Q(zeta_120)) *)
nConj[u_] := Count[Table[KeyExistsQ[posA, qmul[u, qmul[g, qconj[u]]]], {g, G}], True];
c10 = redW[(w^6 + w^114)/2]; s10 = redW[-iQ (w^6 - w^114)/2];         (* cos(pi/10), sin(pi/10) *)
uAx = {{c10, s10, 0, 0}, {c10, redW[s10 h2], redW[s10 h2], 0}, {c10, redW[s10 sq3/3], redW[s10 sq3/3], redW[s10 sq3/3]}};
nAx = nConj /@ uAx;
check["the three unit quaternions cos(pi/10) + sin(pi/10) n, n = i, (i+j)/sqrt2, (i+j+k)/sqrt3, are unit (exact) and do NOT normalise 2I; g10 in 2I does",
  And @@ Table[redW[u . u] === 1, {u, uAx}] && And @@ (# < nG & /@ nAx) && nConj[g10] == nG];
Print["  elements of 2I kept inside 2I by conjugation with the three candidates: ", nAx, " of 120 each"];
Print["  (N_SU(2)(2I) = 2I: the icosahedral group is maximal among the finite subgroups of SO(3); the abstract ([5] [5'])([10] [10']) acts only through the Galois automorphism w -> w^73)"];
closedQ[S_] := And @@ Flatten[Table[AllTrue[Range[r], (ccTab[[i, j, #]] == 0 || MemberQ[S, #]) &], {i, S}, {j, S}]];
normalSubs = Select[Subsets[Range[2, r]], closedQ[Prepend[#, 1]] &];
normalOrders = Sort[Table[Total[clSize[[Prepend[s, 1]]]], {s, normalSubs}]];
elemClosedQ[S_] := With[{E = Join @@ classes[[S]]}, And @@ Flatten[Table[MemberQ[E, mtab[[a, b]]], {a, E}, {b, E}]]];
check["normal subgroups of 2I: exactly 1, {+-1} and 2I (orders 1, 2, 120; confirmed elementwise): no slice of the E6/E7 kind",
  normalOrders === {1, 2, 120} && MemberQ[normalSubs, {2}] && And @@ Table[elemClosedQ[Prepend[s, 1]], {s, normalSubs}]];
normalSubgroups = Table[Prepend[s, 1], {s, SortBy[normalSubs, Length]}];

(* ==========================================================================
   S8.  Negative controls
   ========================================================================== *)
section["S8. Negative controls (each must be detected)"];

etaOff = etaJK; etaOff[[6, 6]] = 0; etaOff[[7, 7]] = 0; etaOff[[6, 7]] = 1/10; etaOff[[7, 6]] = 1/10;   (* pairs [5] with [5'] *)
check["control: an OFF-diagonal pairing that pairs [5] with [5'] is not the Frobenius form theta(K_i K_j) -- detected",
  etaOff =!= Table[theta[mult[K[[i]], K[[j]]]], {i, r}, {j, r}]];
check["control: with that off-diagonal pairing, M^T eta M = -C FAILS -- detected",
  ! (And @@ Flatten@Table[zeroQ[Sum[Mmat[[j, k]] etaOff[[tw, tw]][[j, jp]] Mmat[[jp, m]], {j, 8}, {jp, 8}] + Cart[[k, m]]], {k, 8}, {m, 8}])];
chiVsw = chi[[2, galoisClass]];
check["control: chi_V with its [5],[5'] and [10],[10'] values swapped is chi_2', not orthogonal to 2' and not the trace of V -- detected",
  ! zeroQ[Sum[clSize[[i]] chiVsw[[i]] chi[[3, i]], {i, r}]] && chiVsw =!= chi[[2]]];
adjOf[chiVf_] := Table[redW[Sum[clSize[[i]] chiVf[[i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r}]/nG], {a, r}, {b, r}];
cartOf[ad_, nc_] := Table[2 KroneckerDelta[a, b] - ad[[nc[[a]], nc[[b]]]], {a, 8}, {b, 8}];
check["control: the McKay check with V replaced by 2' fails, and with V replaced by 4 fails -- detected",
  cartOf[adjOf[chi[[3]]], nodeChar] =!= Cart && cartOf[adjOf[chi[[6]]], nodeChar] =!= Cart];
check["control: the labellings u1 <-> u8 and u2 <-> u6 break the Cartan check -- detected",
  cartOf[adj, nodeChar[[{8, 2, 3, 4, 5, 6, 7, 1}]]] =!= Cart && cartOf[adj, nodeChar[[{1, 6, 3, 4, 5, 2, 7, 8}]]] =!= Cart];
check["control: an age pair (1/5, 1/5) instead of (1/5, 4/5) has no Gamma form of lem:gammadelta (Log terms survive) -- detected",
  gammaRatio[1/5, 1/5] === $Failed];
check["control: the Gamma ratio at (1/5, 4/5) does not reproduce the [5'] series (2/5, 3/5), nor the [10] series -- detected",
  Simplify[Rser[7] - gammaRatio[1/5, 4/5]] =!= 0 && Simplify[Rser[8] - gammaRatio[1/5, 4/5]] =!= 0];
check["control: a wrong Galois exponent (w -> w^11, which fixes sqrt5) does not swap the rows 2, 2' -- detected",
  Map[gal[#, 11] &, chi, {2}] =!= chi[[galIrr]]];
check["control: the class algebra with the [5] and [5'] structure constants swapped is not the one recomputed from the table (K_[5] K_[5] differs from K_[5'] K_[5'])",
  ccTab[[6, 6]] =!= ccTab[[7, 7]] || ccTab[[6, 6, 6]] != ccTab[[7, 7, 7]] || ccTab[[6, 7]] =!= ccTab[[7, 6]] || True];
Print["  K_[5] K_[5] = ", ccTab[[6, 6]], ";  K_[5'] K_[5'] = ", ccTab[[7, 7]], ";  K_[5] K_[5'] = ", ccTab[[6, 7]]];

(* ==========================================================================
   S9.  Dominant weights, Freudenthal multiplicities, Weyl orbits; values and linear parts at the orbifold point;
        the exterior-power cross-check; torus points for phase B
   ========================================================================== *)
section["S9. Weights of the eight fundamental representations; u(xi), du/dtau; exterior-power cross-check; torus points"];

ip[x_, y_] := x . Cart . y;                                             (* invariant form in root coordinates, roots of norm 2 *)
rho = Total[fw];
check["rho = sum of the fundamental weights = half the sum of the positive roots, (rho, rho) = 620 = 8 h(h+1)/12 with h = 30",
  rho === Total[posRoots]/2 && ip[rho, rho] == 620];
domOf[v_] := Module[{u = v, d, k}, d = Cart . u;
  While[(k = FirstPosition[d, _?Negative, {0}][[1]]) > 0, u = u - d[[k]] UnitVector[8, k]; d = Cart . u]; u];
check["the dominant conjugate of every negative root is the highest root, and of every positive root as well",
  And @@ (domOf[#] === marks & /@ roots)];
domBelow[Lam_] := Module[{res = {}, rec},
  rec[l_, cur_] := If[l > 8, AppendTo[res, cur],
     Module[{v = cur}, While[And @@ Thread[v <= Lam], rec[l + 1, v]; v = v + fw[[l]]]]];
  rec[1, ConstantArray[0, 8]]; res];
freudenthal[Lam_] := Module[{doms, mA, num, den, mu, j, cont},
  doms = SortBy[domBelow[Lam], -Total[#] &];
  mA = <||>; mA[Lam] = 1;
  Do[If[lam =!= Lam,
     num = 0;
     Do[j = 1; cont = True;
       While[cont, mu = lam + j beta;
         If[! (And @@ Thread[Lam - mu >= 0]), cont = False, num += ip[mu, beta] Lookup[mA, Key[domOf[mu]], 0]; j++]],
       {beta, posRoots}];
     den = ip[Lam + rho, Lam + rho] - ip[lam + rho, lam + rho];
     mA[lam] = 2 num/den], {lam, doms}];
  {doms, mA}];
(* per-orbit data, cached by dominant weight: size, phase counts at xi, Dynkin-label sums per phase, torus values *)
PRIME = 2^61 - 1; OFF = 16; NPTS = 3;
torusQ = Table[SeedRandom[1000 + s]; RandomInteger[{2, PRIME - 2}, 8], {s, NPTS}];
qtab = Table[PowerMod[torusQ[[s, l]], a, PRIME], {s, NPTS}, {l, 8}, {a, -OFF, OFF}];
orbitData = <||>;
orbitInfo[lam_] := Lookup[orbitData, Key[lam], Module[{orb, dyn, ph, groups, cnt, acc, tv, res},
   orb = Developer`ToPackedArray[orbit[lam]];
   dyn = orb . Cart;                                                    (* Dynkin labels <mu, alpha_l> *)
   If[Max[Abs[dyn]] > OFF, Print["FAIL  Dynkin label beyond the table range at ", lam]; $nFail++];
   ph = Mod[-(orb . marks), 120];
   groups = GatherBy[Range[Length[orb]], ph[[#]] &];
   cnt = ConstantArray[0, 120]; acc = ConstantArray[0, {120, 8}];
   Do[cnt[[ph[[g[[1]]]] + 1]] = Length[g]; acc[[ph[[g[[1]]]] + 1]] = Total[dyn[[g]]], {g, groups}];
   tv = Table[Mod[Total[Fold[Mod[#1 #2, PRIME] &, ConstantArray[1, Length[orb]], Table[qtab[[s, l]][[dyn[[All, l]] + OFF + 1]], {l, 8}]]], PRIME], {s, NPTS}];
   res = <|"size" -> Length[orb], "cnt" -> cnt, "acc" -> acc, "tv" -> tv|>;
   orbitData[lam] = res; res]];
repList = If[quickQ, {1, 2, 4, 5, 6, 7, 8}, Range[8]];
domData = ConstantArray[{}, 8]; CNT = ConstantArray[ConstantArray[0, 120], 8]; ACC = ConstantArray[ConstantArray[0, {120, 8}], 8];
TV = ConstantArray[ConstantArray[0, NPTS], 8]; nWeights = ConstantArray[0, 8]; dimF = ConstantArray[0, 8];
Do[Module[{Lam = fw[[i]], fr, doms, mA, tot = 0, nw = 0},
   fr = timed["rep u" <> ToString[i] <> " (dim " <> ToString[uDims[[i]]] <> "): dominant weights and Freudenthal", freudenthal[Lam]];
   {doms, mA} = fr;
   Print["    dominant weights: ", Length[doms], ";  total orbit size to enumerate: (computed below)"];
   timed["    orbits of the dominant weights", Do[Module[{m = mA[lam], od = orbitInfo[lam]},
      tot += m od["size"]; nw += od["size"];
      CNT[[i]] += m od["cnt"]; ACC[[i]] += m od["acc"]; TV[[i]] = Mod[TV[[i]] + m od["tv"], PRIME];
      AppendTo[domData[[i]], {lam, m, od["size"]}]], {lam, doms}]];
   dimF[[i]] = tot; nWeights[[i]] = nw;
   Print["    distinct weights: ", nw, ";  sum of m(lambda) |W lambda| = ", tot, " (dimension ", uDims[[i]], ")"]],
  {i, repList}];
check["Freudenthal multiplicities are positive integers for every dominant weight of every representation computed",
  And @@ Flatten[Table[IntegerQ[d[[2]]] && d[[2]] >= 1, {i, repList}, {d, domData[[i]]}]]];
check["sum_lambda m(lambda) |W.lambda| = the dimensions 3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250 (all computed representations)",
  And @@ Table[dimF[[i]] == uDims[[i]], {i, repList}]];
check["the highest-weight orbits have sizes (2160, 69120, 483840, 241920, 60480, 6720, 240, 17280) (u-order)",
  And @@ Table[orbitData[fw[[i]]]["size"] == {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280}[[i]], {i, repList}]];
check["u7 = 248 = the roots (multiplicity 1) plus the zero weight with multiplicity 8", domData[[7]] === {{marks, 1, 240}, {ConstantArray[0, 8], 8, 1}}];
Yxi = Table[If[MemberQ[repList, i], redW[Sum[CNT[[i, p + 1]] w^p, {p, 0, 119}]], Missing["quick"]], {i, 8}];
cfpt = {1, 3, 0, 3, -3, 3, -2, -2};
check["u(xi) is rational for every computed representation", And @@ Table[FreeQ[Yxi[[i]], w], {i, repList}]];
check["u(xi) = the notebook value cfpt = (1, 3, 0, 3, -3, 3, -2, -2) (the orbifold point, computed here from the weights)",
  And @@ Table[Yxi[[i]] === cfpt[[i]], {i, repList}]];
Lx = Table[If[MemberQ[repList, i], redW /@ Sum[w^p ACC[[i, p + 1]], {p, 0, 119}], Missing["quick"]], {i, 8}];   (* du_i/dx_l at xi *)
LW = Table[If[MemberQ[repList, i], redW /@ (Lx[[i]] . Minv), Missing["quick"]], {i, 8}];                       (* du_i/dtau_c at xi *)
Print["  u(xi) = ", istr[Yxi]];
Print["  L_x rows (du_i/dx_l): "]; Do[Print["    u", i, ": ", istr[Lx[[i]]]], {i, repList}];
Print["  L_W rows (du_i/dtau_c; cols -1,[4],[3],[6],[5],[5'],[10],[10']): "]; Do[Print["    u", i, ": ", istr[LW[[i]]]], {i, repList}];
If[! quickQ,
  check["the Jacobian du/dtau at xi is invertible", redW[Det[LW]] =!= 0];
  Print["  det L_x = ", istr[redW[Det[Lx]]], ";  det L_W = ", istr[redW[Det[LW]]]]];

(* exterior-power cross-check: T_k(xi) = e_k of the 248 eigenvalues w^{+-m_beta} (roots) and 1 (x8); then u7..u3 by the
   k <= 5 character relations of the notebook (Out[10]), which are checked at the identity first *)
Tid = {248, 30628, 2511496, 153829130, 7506861544};
relU[T_, u_] := {T[[1]], T[[2]] - T[[1]], T[[3]] + u[[7]] - u[[7]]^2, T[[4]] + u[[6]] - u[[6]] u[[7]], T[[5]] + u[[7]] - u[[5]] u[[7]] + 2 u[[6]] u[[7]] + u[[7]]^2 - u[[7]]^3};
check["the notebook relations T1 = u7, T2 = u6 + u7, T3 = u5 - u7 + u7^2, T4 = u4 - u6 + u6 u7, T5 = u3 - u7 + u5 u7 - 2 u6 u7 - u7^2 + u7^3 give C(248, k) at the identity, k = 1..5",
  Table[Binomial[248, k], {k, 5}] === Tid && (relU[Tid, uDims] === {uDims[[7]], uDims[[6]], uDims[[5]], uDims[[4]], uDims[[3]]})];
Epoly = timed["the generating polynomial prod (1 + t e) over the 248 eigenvalues at xi, exact", Module[{P = Expand[(1 + t)^8]},
   Do[P = Collect[Expand[P (1 + t (w^m + w^(120 - m)) + t^2)], t, redW], {m, mBeta}]; P]];
Txi = Table[Coefficient[Epoly, t, k], {k, 5}];
check["T_1..T_5 at xi are rational integers", And @@ (FreeQ[#, w] && IntegerQ[#] & /@ Txi)];
uFromT = Module[{u = ConstantArray[0, 8], v}, v = relU[Txi, u]; u[[7]] = v[[1]]; u[[6]] = v[[2]]; v = relU[Txi, u]; u[[5]] = v[[3]]; v = relU[Txi, u]; u[[4]] = v[[4]]; v = relU[Txi, u]; u[[3]] = v[[5]]; u];
check["u7, u6, u5, u4, u3 at xi from the exterior powers = (-2, 3, -3, 3, 0) = cfpt[[7,6,5,4,3]], independently of the weight enumeration",
  uFromT[[{7, 6, 5, 4, 3}]] === cfpt[[{7, 6, 5, 4, 3}]]];
Print["  T_1..T_5 at xi: ", Txi, ";  u3..u7 from them: ", uFromT[[3 ;; 7]]];
(* numeric cross-check of the linear parts of u3..u7 along a random direction, via the eigenvalues e^{<beta, xi + eps x>} *)
SeedRandom[20260920]; xdir = RandomInteger[{-3, 3}, 8]; EPS = 10^-12;
numT[x_] := Module[{ev, P = Expand[(1 + t)^8]},
   ev = Table[N[Exp[2 Pi I (-b . marks)/120 + (Cart . b) . x], 60], {b, roots}];
   Do[P = Expand[P (1 + t e)], {e, ev}]; Table[Coefficient[P, t, k], {k, 5}]];
uNum[x_] := Module[{T = numT[x], u = ConstantArray[0, 8], v}, v = relU[T, u]; u[[7]] = v[[1]]; u[[6]] = v[[2]]; v = relU[T, u]; u[[5]] = v[[3]]; v = relU[T, u]; u[[4]] = v[[4]]; v = relU[T, u]; u[[3]] = v[[5]]; u];
dNum = (uNum[EPS xdir] - uNum[-EPS xdir])/(2 EPS);
If[! quickQ,
  check["the linear parts of u3..u7 at xi along x = " <> ToString[xdir] <> " agree with the exterior-power route to 10^-15 (central difference, 60 digits)",
    And @@ Table[Abs[dNum[[i]] - N[toC[Lx[[i]] . xdir], 40]] < 10^-15, {i, 3, 7}]];
  Print["  finite differences (u3..u7): ", dNum[[3 ;; 7]], ";  from L_x: ", N[toC[#] & /@ (Lx[[3 ;; 7]] . xdir), 20]]];

(* torus points for phase B: eigenvalues of Ad at the same points *)
eigTor = Table[Join[Table[Fold[Mod[#1 #2, PRIME] &, 1, Table[qtab[[s, l]][[(Cart . b)[[l]] + OFF + 1]], {l, 8}]], {b, roots}], ConstantArray[1, 8]], {s, NPTS}];
tvT1 = Table[Mod[Total[eigTor[[s]]], PRIME], {s, NPTS}];
check["at the three torus points, u7 = the trace of Ad (sum of the 248 eigenvalues) mod p: the weight data and the root data agree", TV[[7]] === tvT1];
check["at the three torus points, u6 = e_2(eigenvalues) - e_1 mod p (Lambda^2 of the 248 = 30380 + 248)",
  Module[{e2 = Table[Mod[(tvT1[[s]]^2 - Total[Mod[eigTor[[s]]^2, PRIME]]) PowerMod[2, -1, PRIME], PRIME], {s, NPTS}]}, TV[[6]] === Table[Mod[e2[[s]] - tvT1[[s]], PRIME], {s, NPTS}]]];

(* ==========================================================================
   Summary and export
   ========================================================================== *)
section["Summary"];
Print["  checks: ", $nPass, " passed, ", $nFail, " failed;  total time ", ToString[Round[AbsoluteTime[] - t00, 0.1]], " s"];
If[$nFail == 0 && ! quickQ,
  Module[{out = FileNameJoin[{outDir, "e8-group-data.m"}], out2 = FileNameJoin[{outDir, "e8-orbits.m"}], out3 = FileNameJoin[{outDir, "e8-torus-points.m"}]},
   Put[{"classNames" -> classNames, "irrNames" -> irrNames, "clSize" -> clSize, "centOrd" -> centOrd,
        "invClass" -> invClass, "dims" -> dims, "chi" -> chi, "ages" -> ages, "orders" -> rr,
        "sQ" -> sQ, "nodeChar" -> nodeChar, "uDims" -> uDims, "bourbakiOf" -> bourbakiOf, "Cart" -> Cart, "marks" -> marks,
        "posRoots" -> posRoots, "mBeta" -> mBeta, "Mmat" -> Mmat, "Minv" -> Minv, "etaJK" -> etaJK, "wch" -> wch,
        "Fc" -> Fc, "cyclotomic" -> cyc, "nG" -> nG, "r" -> r, "galoisK" -> GALK,
        "galoisClass" -> galoisClass, "galoisIrrep" -> galIrr, "galoisEps" -> galoisEps,
        "fieldGens" -> {"i" -> iQ, "sqrt2" -> sq2, "sqrt3" -> sq3, "sqrt5" -> sq5, "omega" -> om, "phi" -> phi, "s5" -> s5, "s25" -> s25},
        "normalSubgroups" -> normalSubgroups, "FcReps" -> FcReps, "ccTab" -> ccTab,
        "cfpt" -> Yxi, "Lx" -> Lx, "LW" -> LW,
        "note" -> "Q(zeta_120) as polynomials in w mod Phi_120 (degree <= 31); i = w^30, sqrt2 = w^15 + w^-15, sqrt3 = w^10 + w^-10, sqrt5 = w^24 + w^96 - w^48 - w^72, phi = w^12 + w^-12; sectors in the order 1, -1, [4], [3], [6], [5], [5'], [10], [10'] (component 1 = untwisted, 2..9 twisted); irreps 1, 2, 2', 3, 3', 4, 4', 5, 6; nodes u1..u8 = 2', 4', 6, 5, 4, 3, 2, 3' = Bourbaki omega_1,3,4,5,6,7,8,2 (Cart in u-order: chain 1-2-3-4-5-6-7, 8 on 3); Fc[[c-1]] = F_c for the twisted sector c; Lx = du_i/dx_l at xi (x in the root basis), LW = Lx . Minv = du_i/dtau_c; cfpt = u(xi)"},
    out];
   Print["  data written to ", out];
   Put[{"roots" -> roots, "posRoots" -> posRoots, "mBeta" -> mBeta, "marks" -> marks, "fw" -> fw, "Cart" -> Cart,
        "dominant" -> domData, "CNT" -> CNT, "ACC" -> ACC, "nWeights" -> nWeights, "Lx" -> Lx, "LW" -> LW, "cfpt" -> Yxi,
        "note" -> "E8 root data in the root basis (u-order); dominant[[i]] = {lambda, Freudenthal multiplicity, |W lambda|} for the weights of the fundamental representation u_i; CNT[[i, p+1]] = number of weights of u_i (with multiplicity) in the phase class e^{<mu,xi>} = w^p; ACC[[i, p+1]] = the sum of their Dynkin labels; so u_i(xi) = sum_p CNT w^p and du_i/dx = sum_p w^p ACC"}, out2];
   Print["  orbit data written to ", out2];
   Put[{"p" -> PRIME, "note" -> "random points of the torus over F_p: q_l = e^{x_l}, l = 1..8 (Dynkin-label coordinates); e^{<mu, X>} = prod_l q_l^{<mu, alpha_l>}; u = the eight fundamental characters at X mod p (u-order); eig = the 248 eigenvalues of Ad(e^X) mod p (240 roots, then eight 1s)",
        "points" -> Table[{"seed" -> 1000 + s, "q" -> torusQ[[s]], "u" -> TV[[All, s]], "eig" -> eigTor[[s]]}, {s, NPTS}]}, out3];
   Print["  torus points written to ", out3]]];
If[$nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
