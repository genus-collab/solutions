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
   verify-E6-group.wls  --  phase E0 of the E6 scale-up.

   The binary tetrahedral group G = 2T (|G| = 24, type E6), built from unit quaternions, and
   every piece of group data the later E6 scripts consume:
     S1  the group, its seven conjugacy classes, inverse classes, centralisers
     S2  the character table (constructed, not typed in), orthogonality, the expected table
     S3  the McKay graph V (x) rho = affine E6, the node labelling of main_D.tex's figure, the
         Cartan matrix, marks = dimensions = highest root, positive roots, the orbifold point
     S4  sector data: orders, ranks rk E^(l), ages (f1, f2) with f1 + f2 = 1, the Bernoulli
         collapse, Delta_c in Bernoulli and Gamma form (lem:gammadelta), the four series F_c
     S5  the class algebra, the Jarvis--Kimura pairing (OFF-diagonal on the inverse pairs), the
         central idempotents with chi(g^-1), the central characters w^(alpha), |det[1|w]|
     S6  the dictionary tau = M x (eq:Mdict), lem:mckaydict (i),(iii) with conjugated characters
     S7  symmetries: the outer Z2 (conjugation by an element of 2O), the Z3 of 1-dim characters,
         the normal subgroups (hence the closed subsystems)
     S8  negative controls
   Exact arithmetic in Q(zeta_24): a symbol w with w^8 - w^4 + 1 = 0, i = w^6, omega = w^8,
   sqrt2 = w^3 + w^-3, sqrt3 = w^2 + w^-2.  Equality is syntactic after reduction.

   Run:  wolframscript -file verify-E6-group.wls
   Writes e6-group-data.m (the data for the later scripts) next to itself on success.
   ========================================================================== *)

$nFail = 0; $nPass = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]},
  If[ok, $nPass++, $nFail++];
  Print[If[ok, "PASS  ", "FAIL  "], label]];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 70 - StringLength[s]]]]);
istr[e_] := ToString[e, InputForm];

(* ---------- Q(zeta_24) ---------- *)
cyc = w^8 - w^4 + 1;
red[e_] := PolynomialRemainder[Expand[e], cyc, w];
invQ[p_] := Module[{g = PolynomialExtendedGCD[red[p], cyc, w]}, red[g[[2, 1]]/g[[1]]]];
conjQ[e_] := red[Expand[e] /. w -> w^23];                   (* w -> w^-1: complex conjugation *)
toC[e_] := e /. w -> Exp[2 Pi I/24];
zeroQ[e_] := red[e] === 0;
intCoeffQ[e_] := And @@ (IntegerQ /@ CoefficientList[red[e], w]);
iQ = red[w^6]; om = red[w^8]; om2 = red[w^16]; sq2 = red[w^3 + w^21]; sq3 = red[w^2 + w^22];

section["0. The field Q(zeta_24)"];
check["Cyclotomic[24, w] = w^8 - w^4 + 1", Cyclotomic[24, w] === cyc];
check["i = w^6: i^2 = -1", zeroQ[iQ^2 + 1]];
check["omega = w^8: omega^2 + omega + 1 = 0, conj(omega) = omega^2", zeroQ[om^2 + om + 1] && conjQ[om] === om2];
check["sqrt2 = w^3 + w^-3: square = 2, positive", zeroQ[sq2^2 - 2] && FullSimplify[toC[sq2] - Sqrt[2]] === 0];
check["sqrt3 = w^2 + w^-2: square = 3, positive", zeroQ[sq3^2 - 3] && FullSimplify[toC[sq3] - Sqrt[3]] === 0];
check["omega = (-1 + i sqrt3)/2", zeroQ[om - (-1 + iQ sq3)/2]];
check["1/(1 - w^m) exists in Q(zeta_24) for m = 1..23", And @@ Table[red[(1 - w^m) invQ[1 - w^m]] === 1, {m, 23}]];

(* ==========================================================================
   S1.  The group 2T as unit quaternions
   ========================================================================== *)
section["S1. The group 2T"];

qmul[{a1_, b1_, c1_, d1_}, {a2_, b2_, c2_, d2_}] :=
  {a1 a2 - b1 b2 - c1 c2 - d1 d2, a1 b2 + b1 a2 + c1 d2 - d1 c2,
   a1 c2 - b1 d2 + c1 a2 + d1 b2, a1 d2 + b1 c2 - c1 b2 + d1 a2};
qconj[{a_, b_, c_, d_}] := {a, -b, -c, -d};
mat[{a_, b_, c_, d_}] := {{a + I b, c + I d}, {-c + I d, a - I b}};      (* the embedding in SU(2) *)
e0 = {1, 0, 0, 0}; qi = {0, 1, 0, 0}; qj = {0, 0, 1, 0}; qk = {0, 0, 0, 1};
c6 = {1, 1, 1, 1}/2;                                                    (* order 6 *)
c3 = qmul[c6, c6];                                                      (* order 3: (-1,1,1,1)/2 *)

closure[gens_] := FixedPoint[Union[#, Flatten[Table[qmul[a, b], {a, #}, {b, #}], 1]] &, Union[gens, {e0}]];
G = closure[{qi, c6}];
nG = Length[G];
explicit = Union[Join[{e0, -e0, qi, -qi, qj, -qj, qk, -qk},
   Flatten[Table[{s0, s1, s2, s3}/2, {s0, {1, -1}}, {s1, {1, -1}}, {s2, {1, -1}}, {s3, {1, -1}}], 3]]];
check["<i, (1+i+j+k)/2> has 24 elements", nG == 24];
check["it is Q8 together with the 16 elements (+-1 +-i +-j +-k)/2", G === explicit];
check["quaternion product = matrix product under the embedding (all 576 pairs), det = 1, unitary",
  And @@ Flatten[Table[Simplify[mat[qmul[a, b]] - mat[a] . mat[b]] === {{0, 0}, {0, 0}}, {a, G}, {b, G}]] &&
   And @@ Table[Simplify[Det[mat[g]]] === 1 && Simplify[mat[g] . ConjugateTranspose[mat[g]]] === IdentityMatrix[2], {g, G}]];
check["every non-identity element has no eigenvalue 1 (G acts freely on C^2 minus 0)",
  And @@ Table[! MemberQ[Eigenvalues[mat[g]], 1], {g, DeleteCases[G, e0]}]];
check["c3 = (-1,1,1,1)/2 = c6^2", c3 === {-1, 1, 1, 1}/2];

pos[g_] := First@First@Position[G, g];
inv[a_Integer] := pos[qconj[G[[a]]]];
ord[g_] := Module[{k = 1, h = g}, While[h =!= e0, h = qmul[h, g]; k++]; k];
check["element orders: 1 x1, 2 x1, 3 x8, 4 x6, 6 x8", Sort[Tally[ord /@ G]] === {{1, 1}, {2, 1}, {3, 8}, {4, 6}, {6, 8}}];

conjClass[a_] := Sort@DeleteDuplicates@Table[pos[qmul[G[[h]], qmul[G[[a]], qconj[G[[h]]]]]], {h, nG}];
allClasses = DeleteDuplicates[conjClass /@ Range[nG]];
check["2T has 7 conjugacy classes", Length[allClasses] == 7];
(* representatives and the order used throughout: 1, -1, [4], [3], [3'], [6], [6'] *)
reps = pos /@ {e0, -e0, qi, c3, qconj[c3], c6, qconj[c6]};
classNames = {"1", "-1", "[4]", "[3]", "[3']", "[6]", "[6']"};
classes = conjClass /@ reps;
r = 7;
check["the seven representatives 1, -1, i, c3, c3^-1, c6, c6^-1 hit all seven classes", Sort[classes] === Sort[allClasses]];
clOf[a_] := First@First@Position[classes, _?(MemberQ[#, a] &)];
clSize = Length /@ classes; centOrd = nG/clSize;
check["class sizes (1,1,6,4,4,4,4), centraliser orders (24,24,4,6,6,6,6)",
  clSize === {1, 1, 6, 4, 4, 4, 4} && centOrd === {24, 24, 4, 6, 6, 6, 6}];
check["orders of the representatives (1,2,4,3,3,6,6)", (ord[G[[#]]] & /@ reps) === {1, 2, 4, 3, 3, 6, 6}];
invClass = Table[clOf[inv[reps[[i]]]], {i, r}];
check["inverse classes: [3] <-> [3'] and [6] <-> [6'] are swapped, the other three are self-inverse",
  invClass === {1, 2, 3, 5, 4, 7, 6}];
check["[6] squares into [3] and [6'] into [3'] (c6^2 = c3, (c6^-1)^2 = c3^-1)",
  clOf[pos[qmul[c6, c6]]] == 4 && clOf[pos[qmul[qconj[c6], qconj[c6]]]] == 5];
check["-[3] = [6'] and -[3'] = [6] (negation swaps the primes)",
  clOf[pos[-c3]] == 7 && clOf[pos[-qconj[c3]]] == 6];
check["[3] = the 4 elements (-1 +- i +- j +- k)/2 with an EVEN number of minus signs among (i,j,k)",
  Sort[G[[classes[[4]]]]] === Sort[{{-1, 1, 1, 1}/2, {-1, 1, -1, -1}/2, {-1, -1, 1, -1}/2, {-1, -1, -1, 1}/2}]];

(* ==========================================================================
   S2.  The character table, constructed
   ========================================================================== *)
section["S2. The character table of 2T"];

Q8 = Select[G, Count[#, 0] == 3 &];
check["Q8 = the eight elements with one nonzero entry, a subgroup of order 8", Length[Q8] == 8 && closure[Q8] === Sort[Q8]];
(* the coset index k(g) in 2T/Q8 = Z3, generated by c3 *)
cosetIdx[g_] := Which[MemberQ[Q8, g], 0, MemberQ[Q8, qmul[qconj[c3], g]], 1,
   MemberQ[Q8, qmul[qconj[c3], qmul[qconj[c3], g]]], 2, True, $Failed];
kIdx = cosetIdx /@ G;
check["2T/Q8 = Z3: every element lies in exactly one coset c3^k Q8, k = 0,1,2, eight per coset",
  FreeQ[kIdx, $Failed] && Sort[Tally[kIdx]] === {{0, 8}, {1, 8}, {2, 8}}];
check["k(gh) = k(g) + k(h) mod 3 for all 576 pairs (the coset map is a homomorphism)",
  And @@ Flatten[Table[Mod[kIdx[[a]] + kIdx[[b]] - kIdx[[pos[qmul[G[[a]], G[[b]]]]]], 3] == 0, {a, nG}, {b, nG}]]];

omPow[k_] := {1, om, om2}[[Mod[k, 3] + 1]];
trQ[g_] := 2 g[[1]];                                                  (* trace of mat[g] *)
chiFun = {
  Function[a, 1],                                                     (* 1     *)
  Function[a, omPow[kIdx[[a]]]],                                      (* 1'    *)
  Function[a, omPow[-kIdx[[a]]]],                                     (* 1''   *)
  Function[a, trQ[G[[a]]]],                                           (* 2 = V *)
  Function[a, red[trQ[G[[a]]] omPow[kIdx[[a]]]]],                     (* 2' = V (x) 1'  *)
  Function[a, red[trQ[G[[a]]] omPow[-kIdx[[a]]]]],                    (* 2'' = V (x) 1'' *)
  Function[a, (trQ[G[[a]]]^2 + trQ[qmul[G[[a]], G[[a]]]])/2]};        (* 3 = Sym^2 V *)
irrNames = {"1", "1'", "1''", "2", "2'", "2''", "3"};
check["each of the seven functions is a class function",
  And @@ Flatten@Table[Length[DeleteDuplicates[red /@ (chiFun[[al]] /@ classes[[i]])]] == 1, {al, r}, {i, r}]];
chi = Table[red[chiFun[[al]][reps[[i]]]], {al, r}, {i, r}];          (* chi[[alpha, i]] *)
dims = chi[[All, 1]];
check["degrees (1,1,1,2,2,2,3), sum of squares = 24", dims === {1, 1, 1, 2, 2, 2, 3} && Total[dims^2] == nG];
check["first orthogonality: sum_i |cl_i| chi_a(i) conj(chi_b(i)) = |G| delta_ab",
  And @@ Flatten@Table[zeroQ[Sum[clSize[[i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r}] - nG KroneckerDelta[a, b]], {a, r}, {b, r}]];
check["second orthogonality: sum_a chi_a(i) conj(chi_a(j)) = |C(g_i)| delta_ij",
  And @@ Flatten@Table[zeroQ[Sum[chi[[a, i]] conjQ[chi[[a, j]]], {a, r}] - centOrd[[i]] KroneckerDelta[i, j]], {i, r}, {j, r}]];
check["chi(g^-1) = conj(chi(g)) for every character and class",
  And @@ Flatten@Table[chi[[a, invClass[[i]]]] === conjQ[chi[[a, i]]], {a, r}, {i, r}]];
expected = {{1, 1, 1, 1, 1, 1, 1},
            {1, 1, 1, om, om2, om2, om},
            {1, 1, 1, om2, om, om, om2},
            {2, -2, 0, -1, -1, 1, 1},
            {2, -2, 0, -om, -om2, om2, om},
            {2, -2, 0, -om2, -om, om, om2},
            {3, 3, -1, 0, 0, 0, 0}};
check["the table equals the expected one (columns 1, -1, [4], [3], [3'], [6], [6']; omega = e^{2 pi i/3})",
  And @@ Flatten@Table[zeroQ[chi[[a, i]] - expected[[a, i]]], {a, r}, {i, r}]];
check["the 1-dim characters take values in mu_3, are trivial on 1, -1, [4] and nontrivial on the four order-3/6 classes",
  And @@ Flatten@Table[zeroQ[chi[[a, i]]^3 - 1], {a, 2, 3}, {i, r}] && chi[[2, 1 ;; 3]] === {1, 1, 1} && NoneTrue[chi[[2, 4 ;; 7]], # === 1 &]];
check["V = 2 is the defining representation: chi_V = trace of the embedding, irreducible, real",
  chi[[4]] === Table[Simplify[Tr[mat[G[[reps[[i]]]]]]], {i, r}] && conjQ /@ chi[[4]] === chi[[4]] &&
   zeroQ[Sum[clSize[[i]] chi[[4, i]]^2, {i, r}] - nG]];
check["chi_3 = Sym^2 chi_V is irreducible and equals chi_V^2 - 1 (the adjoint of SO(3))",
  zeroQ[Sum[clSize[[i]] chi[[7, i]] conjQ[chi[[7, i]]], {i, r}] - nG] && And @@ Table[zeroQ[chi[[7, i]] - chi[[4, i]]^2 + 1], {i, r}]];
Print["  character table (rows ", irrNames, "; cols ", classNames, "):"];
Do[Print["    ", irrNames[[a]], ": ", istr[chi[[a]]]], {a, r}];

(* ==========================================================================
   S3.  McKay graph, E6 labelling, roots, orbifold point
   ========================================================================== *)
section["S3. McKay graph, the E6 labelling of main_D.tex, roots, orbifold point"];

(* a_{ab} = multiplicity of rho_b in V (x) rho_a *)
adj = Table[red[Sum[clSize[[i]] chi[[4, i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r}]/nG], {a, r}, {b, r}];
check["V (x) rho_a decomposes with nonnegative integer multiplicities, and the McKay matrix is symmetric",
  And @@ Flatten[Table[IntegerQ[adj[[a, b]]] && adj[[a, b]] >= 0, {a, r}, {b, r}]] && adj === Transpose[adj]];
check["2 - adj is the affine E6 Cartan matrix: valences (1,1,1,2,2,2,3), the trivalent vertex is 3 = Sym^2 V",
  Sort[Total /@ adj] === {1, 1, 1, 2, 2, 2, 3} && Total[adj[[7]]] == 3];
(* main_D.tex figure: chain E1 - E2 - E3 - E4 - E5, E6 attached to E3, affine node attached to E6 *)
nodeChar = {2, 5, 7, 6, 3, 4};                                        (* E1..E6 = 1', 2', 3, 2'', 1'', 2 *)
Cart = {{2, -1, 0, 0, 0, 0}, {-1, 2, -1, 0, 0, 0}, {0, -1, 2, -1, 0, -1},
        {0, 0, -1, 2, -1, 0}, {0, 0, 0, -1, 2, 0}, {0, 0, -1, 0, 0, 2}};
check["nodes E1..E6 = 1', 2', 3, 2'', 1'', 2 give 2 - adj = the E6 Cartan matrix of the figure (chain 1-2-3-4-5, 6 on 3)",
  Table[2 KroneckerDelta[a, b] - adj[[nodeChar[[a]], nodeChar[[b]]]], {a, 6}, {b, 6}] === Cart];
check["the trivial representation (affine node) is adjacent only to E6 = V", adj[[1]] === {0, 0, 0, 1, 0, 0, 0}];
marks = dims[[nodeChar]];
check["marks n_k = dim rho_k = (1,2,3,2,1,2), the null vector of the affine Cartan matrix (with n_0 = 1)",
  marks === {1, 2, 3, 2, 1, 2} && (2 IdentityMatrix[7] - adj) . dims === ConstantArray[0, 7]];
posRoots = Select[Tuples[Range[0, 3], 6], # . Cart . # == 2 &];
check["36 positive roots b >= 0 with b.C.b = 2; highest root = (1,2,3,2,1,2) = the marks; maximal height 11 = h - 1",
  Length[posRoots] == 36 && MemberQ[posRoots, marks] && Max[Total /@ posRoots] == 11];
mBeta = (# . marks) & /@ posRoots;
check["orbifold point q_k = e^{2 pi i n_k/24}: m_beta = beta.n lies in 1..23 for every positive root (never 0 mod 24), max = 23 = |G| - 1",
  And @@ (1 <= # <= 23 &) /@ mBeta && Max[mBeta] == 23];
check["so 1 - Q^res_beta(0) = 1 - w^{m_beta} is invertible in Q(zeta_24) for all 36 roots",
  And @@ Table[red[(1 - w^m) invQ[1 - w^m]] === 1, {m, mBeta}]];
Print["  m_beta tally: ", Sort[Tally[mBeta]]];

(* ==========================================================================
   S4.  Sector data, ages, Bernoulli collapse, Gamma forms, the series F_c
   ========================================================================== *)
section["S4. Sector data, ages, Delta_c, and the four series F_c"];

rr = Table[ord[G[[reps[[i]]]]], {i, r}];
rkE = Table[Module[{ev = Eigenvalues[mat[G[[reps[[i]]]]]]},
    Table[Count[ev, _?(Simplify[# - Exp[2 Pi I l/rr[[i]]]] == 0 &)], {l, 0, rr[[i]] - 1}]], {i, r}];
check["each sector has total rank 2", And @@ Table[Total[rkE[[i]]] == 2, {i, r}]];
ages = Table[Sort[Flatten[Table[ConstantArray[l/rr[[i]], rkE[[i, l + 1]]], {l, 0, rr[[i]] - 1}]]], {i, r}];
check["ages (f1, f2): 1:(0,0), -1:(1/2,1/2), [4]:(1/4,3/4), [3],[3']:(1/3,2/3), [6],[6']:(1/6,5/6)",
  ages === {{0, 0}, {1/2, 1/2}, {1/4, 3/4}, {1/3, 2/3}, {1/3, 2/3}, {1/6, 5/6}, {1/6, 5/6}}];
check["f1 + f2 = 1 for every twisted sector (age 1: G in SU(2)); A_i = 1 - age = (1,0,0,0,0,0,0)",
  And @@ Table[Total[ages[[i]]] == 1, {i, 2, r}] && Table[1 - Total[ages[[i]]], {i, r}] === {1, 0, 0, 0, 0, 0, 0}];
fmin = Min /@ ages;                                                   (* (0, 1/2, 1/4, 1/3, 1/3, 1/6, 1/6) *)

bSum[i_, k_] := Sum[BernoulliB[k + 1, l/rr[[i]]] rkE[[i, l + 1]], {l, 0, rr[[i]] - 1}];
KMAX = 20;
check["Bernoulli collapse: sum_l B_{k+1}(l/r_i) rk E_i^(l) = B_{k+1}(f1) + B_{k+1}(f2) = 2 B_{k+1}(f_min) for odd k, 0 for even k >= 2",
  And @@ Flatten@Table[bSum[i, k] == If[OddQ[k], 2 BernoulliB[k + 1, fmin[[i]]], 0], {i, r}, {k, 1, KMAX}]];
check["sector 0: sum = 2 B_{k+1};  -1: 2 (2^-k - 1) B_{k+1};  [4]: (4^-k - 2^-k) B_{k+1}  (the D4 values, unchanged)",
  And @@ Table[bSum[1, k] == 2 BernoulliB[k + 1] && bSum[2, k] == 2 (2^-k - 1) BernoulliB[k + 1] &&
     bSum[3, k] == (4^-k - 2^-k) BernoulliB[k + 1], {k, 1, KMAX}]];
check["[3]: sum = (3^-k - 1) B_{k+1};  [6]: sum = (6^-k - 3^-k - 2^-k + 1) B_{k+1}  (Bernoulli multiplication formula, no factor 2)",
  And @@ Table[bSum[4, k] == (3^-k - 1) BernoulliB[k + 1] && bSum[6, k] == (6^-k - 3^-k - 2^-k + 1) BernoulliB[k + 1], {k, 1, KMAX}]];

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
check["Delta_0/Delta_c from the Bernoulli series = the Gamma form Gamma(rho+f1)Gamma(rho+f2)/(rho Gamma(rho)^2) at rho = -1/z, through z^10, all six twisted sectors",
  And @@ Table[Module[{g = gammaRatio[ages[[i, 1]], ages[[i, 2]]]}, g =!= $Failed && Simplify[Rser[i] - g] === 0], {i, 2, r}]];
Fc = Table[Fser[i], {i, 2, r}];
check["F_{-1} = 1/4 + z/32 - z^2/128 + ...  and  F_[4] = 3/16 + 9 z/512 - 39 z^2/8192 + ...  (the D4 series of def:Fc)",
  Table[Coefficient[Fc[[1]], z, k], {k, 0, 2}] === {1/4, 1/32, -1/128} &&
   Table[Coefficient[Fc[[2]], z, k], {k, 0, 2}] === {3/16, 9/512, -39/8192}];
check["F_[3] = F_[3'] and F_[6] = F_[6'] (same ages), and F_{-1}, F_[4], F_[3], F_[6] are four DISTINCT series",
  Fc[[3]] === Fc[[4]] && Fc[[5]] === Fc[[6]] && Length[DeleteDuplicates[{Fc[[1]], Fc[[2]], Fc[[3]], Fc[[5]]}]] == 4];
check["F_c(0) = f1 f2 = f(1 - f): 1/4, 3/16, 2/9, 2/9, 5/36, 5/36",
  Table[Coefficient[Fc[[i - 1]], z, 0], {i, 2, r}] === Table[Times @@ ages[[i]], {i, 2, r}]];
Print["  F_[3] = ", istr[Normal[Series[Fc[[3]], {z, 0, 4}]]]];
Print["  F_[6] = ", istr[Normal[Series[Fc[[5]], {z, 0, 4}]]]];

(* ==========================================================================
   S5.  Class algebra, pairing, idempotents, central characters
   ========================================================================== *)
section["S5. Class algebra Z C[G], the Jarvis--Kimura pairing, idempotents, central characters"];

mult[u_, v_] := Module[{res = ConstantArray[0, nG]},
  Do[If[u[[a]] =!= 0 && v[[b]] =!= 0, res[[pos[qmul[G[[a]], G[[b]]]]]] += u[[a]] v[[b]]], {a, nG}, {b, nG}]; red /@ res];
unitGA = UnitVector[nG, pos[e0]];
theta[u_] := u[[pos[e0]]]/nG;
K = Table[Total[UnitVector[nG, #] & /@ classes[[i]]], {i, r}];
check["class sums are central and K_1 = 1",
  And @@ Flatten@Table[mult[K[[i]], UnitVector[nG, a]] === mult[UnitVector[nG, a], K[[i]]], {i, r}, {a, nG}] && K[[1]] === unitGA];
jkProduct[i_, j_] := Module[{out = ConstantArray[0, r], k},
  Do[k = clOf[pos[qmul[G[[s1]], G[[s2]]]]]; out[[k]] += centOrd[[k]]/nG, {s1, classes[[i]]}, {s2, classes[[j]]}]; out];
inClassBasis[u_] := Table[u[[First[classes[[i]]]]], {i, r}];
check["e_i * e_j = sum (|C(s1 s2)|/|G|) e_[s1 s2] (Jarvis--Kimura) = the class algebra of 2T, all 49 products",
  And @@ Flatten@Table[jkProduct[i, j] === inClassBasis[mult[K[[i]], K[[j]]]], {i, r}, {j, r}]];
etaJK = Table[KroneckerDelta[invClass[[i]], j]/centOrd[[i]], {i, r}, {j, r}];
check["eta_ij = delta_{i, j^-1}/|C(g_i)| equals theta(K_i K_j), theta = coefficient of 1 over |G|",
  etaJK === Table[theta[mult[K[[i]], K[[j]]]], {i, r}, {j, r}]];
check["eta is NOT diagonal: it pairs [3] with [3'] and [6] with [6'] (entries 1/6), the other three sectors with themselves",
  etaJK[[4, 5]] == 1/6 && etaJK[[4, 4]] == 0 && etaJK[[6, 7]] == 1/6 && etaJK[[6, 6]] == 0 &&
   etaJK[[1 ;; 3, 1 ;; 3]] === DiagonalMatrix[{1/24, 1/24, 1/4}]];
f = Table[red /@ ((dims[[a]]/nG) Total@Table[chi[[a, clOf[inv[b]]]] UnitVector[nG, b], {b, nG}]), {a, r}];
nuA = (dims/nG)^2;
check["f_alpha = (d_alpha/|G|) sum_g chi_alpha(g^-1) g are orthogonal idempotents summing to 1",
  And @@ Flatten@Table[mult[f[[a]], f[[b]]] === (red /@ (KroneckerDelta[a, b] f[[a]])), {a, r}, {b, r}] && (red /@ Total[f]) === unitGA];
check["eta(f_alpha, f_beta) = delta_ab (d_alpha/|G|)^2", Table[theta[mult[f[[a]], f[[b]]]], {a, r}, {b, r}] === DiagonalMatrix[nuA]];
wch = Table[red[clSize[[i]] chi[[a, i]]/dims[[a]]], {a, r}, {i, r}];   (* central characters w^(alpha)_i *)
check["1_i = sum_alpha w^(alpha)_i f_alpha with w^(alpha)_i = |cl_i| chi_alpha(g_i)/d_alpha (eq:wchar), all seven sectors",
  And @@ Table[K[[i]] === (red /@ Total@Table[wch[[a, i]] f[[a]], {a, r}]), {i, r}]];
check["w^(alpha)_0 = 1 and every w^(alpha)_i is an algebraic integer (integer coefficients in w)",
  wch[[All, 1]] === ConstantArray[1, r] && And @@ Flatten@Table[intCoeffQ[wch[[a, i]]], {a, r}, {i, r}]];
detW = red[Det[wch]];
absDet2 = red[detW conjQ[detW]];
check["|det[1|w]|^2 = 110592^2 (the matrix of eq:wchar is invertible; 110592 = 2^12 * 27)", absDet2 === 110592^2];
Print["  w^(alpha) rows: "]; Do[Print["    ", irrNames[[a]], ": ", istr[wch[[a]]]], {a, r}];

(* ==========================================================================
   S6.  The dictionary tau = M x, lem:mckaydict
   ========================================================================== *)
section["S6. The dictionary tau = M x (eq:Mdict) and lem:mckaydict (i), (iii) with conjugates"];

sQ = {0, 2, sq2, sq3, sq3, 1, 1};                                     (* s_j = sqrt(2 - chi_V(g_j)) >= 0 *)
check["s_j^2 = 2 - chi_V(g_j): s = (0, 2, sqrt2, sqrt3, sqrt3, 1, 1), all >= 0",
  And @@ Table[zeroQ[sQ[[i]]^2 - (2 - chi[[4, i]])], {i, r}] && And @@ Table[Chop[N[toC[sQ[[i]]], 30]] >= 0, {i, r}]];
tw = Range[2, 7];                                                     (* the six twisted sectors: -1, [4], [3], [3'], [6], [6'] *)
Mmat = Table[red[iQ sQ[[j]] chi[[nodeChar[[k]], j]]], {j, tw}, {k, 6}];   (* tau_j = sum_k M_jk x_k *)
etaTw = etaJK[[tw, tw]];
check["lem:mckaydict (i), with the conjugate: sum_j |g_j| (2 - chi_V) chi_k conj(chi_m) = |G| C_km",
  And @@ Flatten@Table[zeroQ[Sum[clSize[[j]] (2 - chi[[4, j]]) chi[[nodeChar[[k]], j]] conjQ[chi[[nodeChar[[m]], j]]], {j, r}] - nG Cart[[k, m]]], {k, 6}, {m, 6}]];
check["lem:mckaydict (iii): M^T eta M = -C with the OFF-diagonal eta (M_jk = i s_j chi_k(g_j), unconjugated)",
  And @@ Flatten@Table[zeroQ[Sum[Mmat[[j, k]] etaTw[[j, jp]] Mmat[[jp, m]], {j, 6}, {jp, 6}] + Cart[[k, m]]], {k, 6}, {m, 6}]];
detM = red[Det[Mmat]];
check["M is invertible (det M != 0)", detM =!= 0];
cof = Table[red[(-1)^(a + b) Det[Drop[Mmat, {b}, {a}]]], {a, 6}, {b, 6}];   (* adjugate = transposed cofactors *)
Minv = Module[{d = invQ[detM]}, Table[red[d cof[[a, b]]], {a, 6}, {b, 6}]];
check["M^-1 computed exactly in Q(zeta_24) by the adjugate: M M^-1 = M^-1 M = 1",
  Map[red, Mmat . Minv, {2}] === IdentityMatrix[6] && Map[red, Minv . Mmat, {2}] === IdentityMatrix[6]];
check["rows of M for inverse sectors are minus the conjugates of each other: M_{[3'],k} = -conj(M_{[3],k}), M_{[6'],k} = -conj(M_{[6],k})",
  And @@ Table[Mmat[[4, k]] === red[-conjQ[Mmat[[3, k]]]] && Mmat[[6, k]] === red[-conjQ[Mmat[[5, k]]]], {k, 6}]];
Print["  M (rows -1,[4],[3],[3'],[6],[6']; cols E1..E6):"]; Do[Print["    ", istr[Mmat[[j]]]], {j, 6}];

(* ==========================================================================
   S7.  Symmetries: the outer Z2, the Z3, normal subgroups
   ========================================================================== *)
section["S7. Symmetries: the outer automorphism (2O/2T = Z2), the Z3 twist, normal subgroups"];

u8 = {1, 1, 0, 0}/Sqrt[2];                                           (* an element of 2O not in 2T, of order 8 *)
sig[g_] := Simplify[qmul[u8, qmul[g, qconj[u8]]]];
sigG = sig /@ G;
check["conjugation by u = (1+i)/sqrt2 (in 2O, not in 2T) maps 2T onto itself; u^4 = -1",
  Sort[sigG] === G && Simplify[qmul[u8, qmul[u8, qmul[u8, u8]]]] === -e0 && ! MemberQ[G, Simplify[u8]]];
sigCl = Table[clOf[pos[sig[G[[reps[[i]]]]]]], {i, r}];
check["on classes the outer automorphism fixes 1, -1, [4] and swaps [3] <-> [3'], [6] <-> [6']: it coincides with inversion",
  sigCl === {1, 2, 3, 5, 4, 7, 6} && sigCl === invClass];
check["on characters it swaps 1' <-> 1'' and 2' <-> 2'' and fixes 1, 2, 3",
  Table[chi[[a, sigCl]], {a, r}] === chi[[{1, 3, 2, 4, 6, 5, 7}]]];
check["on the E6 nodes it is the diagram flip E1 <-> E5, E2 <-> E4, fixing E3 and E6",
  nodeChar[[{5, 4, 3, 2, 1, 6}]] === {1, 3, 2, 4, 6, 5, 7}[[nodeChar]]];
check["it is NOT inner: no element of 2T conjugates c3 into c3^-1", ! MemberQ[classes[[4]], pos[qconj[c3]]]];
z3 = chi[[2, All]];
check["the Z3 twist s_c = chi'(g_c) is trivial on the Q8 classes (1, -1, [4]) and equals omega^{+-1} on [3],[3'],[6],[6']",
  z3[[1 ;; 3]] === {1, 1, 1} && Sort[red /@ z3[[4 ;; 7]]] === Sort[{om, om2, om2, om}]];
(* normal subgroups = unions of classes containing 1 that are closed under multiplication *)
normalSubs = Select[Subsets[Range[2, r]], Module[{S = Union @@ classes[[Prepend[#, 1]]]},
    And @@ Flatten[Table[MemberQ[S, pos[qmul[G[[a]], G[[b]]]]], {a, S}, {b, S}]]] &];
normalOrders = Sort[Table[Total[clSize[[Prepend[s, 1]]]], {s, normalSubs}]];
check["normal subgroups of 2T: exactly 1, {+-1}, Q8 = 1 u -1 u [4], and 2T (orders 1, 2, 8, 24)",
  normalOrders === {1, 2, 8, 24} && MemberQ[normalSubs, {2, 3}]];
check["hence the only closed subsystems are the tau_{-1} line and the (tau_{-1}, tau_[4]) slice; no proper normal subgroup contains an order-3 or order-6 element",
  ! MemberQ[Flatten[DeleteCases[normalSubs, {2, 3, 4, 5, 6, 7}]], 4] && ! MemberQ[Flatten[DeleteCases[normalSubs, {2, 3, 4, 5, 6, 7}]], 6]];

(* ==========================================================================
   S8.  Negative controls
   ========================================================================== *)
section["S8. Negative controls (each must be detected)"];

etaDiag = DiagonalMatrix[1/centOrd];
check["control: the DIAGONAL pairing delta_ij/|C(g_i)| is not the Frobenius form theta(K_i K_j) -- detected",
  etaDiag =!= Table[theta[mult[K[[i]], K[[j]]]], {i, r}, {j, r}]];
check["control: with the diagonal pairing, M^T eta M = -C FAILS -- detected",
  ! (And @@ Flatten@Table[zeroQ[Sum[Mmat[[j, k]] etaDiag[[tw, tw]][[j, jp]] Mmat[[jp, m]], {j, 6}, {jp, 6}] + Cart[[k, m]]], {k, 6}, {m, 6}])];
check["control: lem:mckaydict (i) WITHOUT the conjugate on chi_m fails for 2T -- detected",
  ! (And @@ Flatten@Table[zeroQ[Sum[clSize[[j]] (2 - chi[[4, j]]) chi[[nodeChar[[k]], j]] chi[[nodeChar[[m]], j]], {j, r}] - nG Cart[[k, m]]], {k, 6}, {m, 6}])];
chiBad = chi; chiBad[[2]] = chi[[3]];                                 (* 1' replaced by its conjugate, 2' kept *)
adjBad = Table[red[Sum[clSize[[i]] chiBad[[4, i]] chiBad[[a, i]] conjQ[chiBad[[b, i]]], {i, r}]/nG], {a, r}, {b, r}];
check["control: one 1-dim character replaced by its conjugate breaks the McKay/E6 Cartan check -- detected",
  Table[2 KroneckerDelta[a, b] - adjBad[[nodeChar[[a]], nodeChar[[b]]]], {a, 6}, {b, 6}] =!= Cart];
nodeBad = nodeChar[[{1, 6, 3, 4, 5, 2}]];                             (* E2 <-> E6 *)
check["control: the labelling E2 <-> E6 swapped breaks the Cartan check -- detected",
  Table[2 KroneckerDelta[a, b] - adj[[nodeBad[[a]], nodeBad[[b]]]], {a, 6}, {b, 6}] =!= Cart];
check["control: an age pair (1/3, 1/3) instead of (1/3, 2/3) has no Gamma form of lem:gammadelta (Log terms survive) -- detected",
  gammaRatio[1/3, 1/3] === $Failed];
check["control: the Gamma ratio at (1/4, 3/4) does not reproduce the [3] series -- detected",
  Simplify[Rser[4] - gammaRatio[1/4, 3/4]] =!= 0];
check["control: the McKay check with V replaced by 2' fails -- detected",
  Module[{adj2 = Table[red[Sum[clSize[[i]] chi[[5, i]] chi[[a, i]] conjQ[chi[[b, i]]], {i, r}]/nG], {a, r}, {b, r}]},
   Table[2 KroneckerDelta[a, b] - adj2[[nodeChar[[a]], nodeChar[[b]]]], {a, 6}, {b, 6}] =!= Cart]];

(* ==========================================================================
   Summary and export
   ========================================================================== *)
section["Summary"];
Print["  checks: ", $nPass, " passed, ", $nFail, " failed"];
If[$nFail == 0,
  Module[{out = FileNameJoin[{pkgOut, "e6-group-data.m"}]},
   Put[{"classNames" -> classNames, "irrNames" -> irrNames, "clSize" -> clSize, "centOrd" -> centOrd,
        "invClass" -> invClass, "dims" -> dims, "chi" -> chi, "ages" -> ages, "orders" -> rr,
        "sQ" -> sQ, "nodeChar" -> nodeChar, "Cart" -> Cart, "marks" -> marks, "posRoots" -> posRoots,
        "mBeta" -> mBeta, "Mmat" -> Mmat, "Minv" -> Minv, "etaJK" -> etaJK, "wch" -> wch,
        "Fc" -> Fc, "cyclotomic" -> cyc,
        "note" -> "Q(zeta_24) as polynomials in w mod w^8 - w^4 + 1; i = w^6, omega = w^8; sectors in the order 1, -1, [4], [3], [3'], [6], [6']; nodes E1..E6 = 1', 2', 3, 2'', 1'', 2"},
    out];
   Print["  data written to ", out]];
  Print["ALL CHECKS PASSED"]; Exit[0],
  Print["SOME CHECKS FAILED"]; Exit[1]];
