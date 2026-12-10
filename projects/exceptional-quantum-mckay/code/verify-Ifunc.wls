#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   verify-Ifunc.wls

   Validation of the CCIT topological-type construction of the twisted
   I-function (arXiv math/0702234, Def. 4.3, Thm 4.6, Sec. 6), and the
   obstruction to extending it to non-abelian G.

   For BG we have d = 0 and rho^(j) = 0 (no H^2), so CCIT's

       N_theta^(j) = <rho^(j),d> - f_{i_1}^(j) - ... - f_{i_{n-1}}^(j) + f_{ibar_n}^(j)

   reduces to a sum of age-fractions over the markings.  Writing
   alpha_j(k) = sum_i f_i^(j) k_i, the modification factor becomes

       M_k(z) = prod_j prod_{b in [0,alpha_j), <b> = <alpha_j>} (lambda_j - b z)

   and the I-function is

       I(x,z) = z sum_k  M_k(z)/z^|k| * prod_i x_i^{k_i}/k_i! * 1_{output sector}.

   Run:  wolframscript -file verify-Ifunc.wls
   ========================================================================== *)

$MaxExtraPrecision = 200;
$nFail = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]},
  If[! ok, $nFail++];
  Print[If[ok, "PASS  ", "FAIL  "], label]];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 62 - StringLength[s]]]]);

(* the b-values occurring in the modification factor: <alpha>, <alpha>+1, ... < alpha *)
bList[alpha_] := If[alpha <= 0, {},
  Table[FractionalPart[alpha] + l, {l, 0, Floor[alpha] - 1}]];

(* one branch's contribution *)
branchFactor[alpha_, lam_, z_] := Product[lam - b z, {b, bList[alpha]}];

(* ==========================================================================
   1.  Sanity of the b-list against CCIT eq. (22)'s explicit product
   ========================================================================== *)
section["1. b-list matches CCIT eq. (22) product form"];

check["bList[alpha] = {<a>, <a>+1, ..., <a>+floor(a)-1}",
  And @@ Table[
    bList[al] === Table[FractionalPart[al] + l, {l, 0, Floor[al] - 1}],
    {al, {0, 1/3, 2/3, 1, 4/3, 7/3, 2, 5/2, 11/4, 3}}]];
check["branchFactor reproduces prod_{l=0}^{floor(a)-1}(lambda-(<a>+l)z)",
  And @@ Table[
    Simplify[branchFactor[al, lam, zz] -
      Product[lam - (FractionalPart[al] + l) zz, {l, 0, Floor[al] - 1}]] === 0,
    {al, {0, 1/3, 4/3, 7/3, 11/4, 3}}]];

(* ==========================================================================
   2.  [C^2/Z_n]: alpha_j = sum_i f_i^(j) k_i reproduces CCIT's a(k), b(k)
   ========================================================================== *)
section["2. [C^2/Z_n]: alpha_j from age-fractions equals CCIT's a(k), b(k)"];

(* E = rho_1 + rho_{n-1}; age fractions of the two line bundles at sector i *)
fA[n_, i_] := FractionalPart[i/n];        (* branch rho_1     *)
fB[n_, i_] := Mod[-i/n, 1];               (* branch rho_{n-1}; Mod not FractionalPart -- FractionalPart[-1/3] = -1/3 *)

ccitA[n_, k_] := Sum[(n - i) k[[i + 1]]/n, {i, 1, n - 1}];   (* CCIT a(k) *)
ccitB[n_, k_] := Sum[i k[[i + 1]]/n, {i, 1, n - 1}];         (* CCIT b(k) *)

SeedRandom[20260909];
testKs[n_] := Join[
   {Table[0, {n}]},
   Table[RandomInteger[{0, 5}, n], {12}]];

check["alpha from f^(rho_1) equals CCIT b(k), for n = 2..7",
  And @@ Flatten@Table[
    Sum[fA[n, i] k[[i + 1]], {i, 0, n - 1}] == ccitB[n, k],
    {n, 2, 7}, {k, testKs[n]}]];
check["alpha from f^(rho_{n-1}) equals CCIT a(k), for n = 2..7",
  And @@ Flatten@Table[
    Sum[fB[n, i] k[[i + 1]], {i, 0, n - 1}] == ccitA[n, k],
    {n, 2, 7}, {k, testKs[n]}]];
check["the two branches sum to the number of twisted markings (age 1 per twisted marking)",
  And @@ Flatten@Table[
    Sum[(fA[n, i] + fB[n, i]) k[[i + 1]], {i, 0, n - 1}] == Sum[k[[i + 1]], {i, 1, n - 1}],
    {n, 2, 7}, {k, testKs[n]}]];

(* ==========================================================================
   3.  [C^3/Z_3]: reproduce CCIT's tau^1  (the decisive, convention-free check)
   ========================================================================== *)
section["3. [C^3/Z_3]: reproduce CCIT's mirror map tau^1"];

(* weights (1,1,1): all three branches have f_i = <i/3>.  Set x_0 = x_2 = 0,
   CY case so the non-equivariant limit lambda_j -> 0 exists. *)
KMAX = 22;
alpha3[k1_] := k1/3;
M3[k1_, z_] := Product[(0 - b z)^3, {b, bList[alpha3[k1]]}];

(* the unit_{1/3} component of I: k1 = 1 mod 3 *)
Icomp = Sum[
   If[Mod[k1, 3] == 1,
     zz * M3[k1, zz]/zz^k1 * x^k1/k1!,
     0],
   {k1, 0, KMAX}];

ccitTau1 = Sum[(-1)^(3 k) x^(3 k + 1)/(3 k + 1)! (Gamma[k + 1/3]/Gamma[1/3])^3,
   {k, 0, Floor[(KMAX - 1)/3]}];

check["the unit_{1/3} component of I is z-free (a z^0 term, i.e. part of tau)",
  FreeQ[Simplify[Icomp], zz]];
check["it equals CCIT's tau^1 = sum (-1)^{3k} x^{3k+1}/(3k+1)! (Gamma(k+1/3)/Gamma(1/3))^3",
  Module[{cA, cB},
   cA = Table[Simplify[Coefficient[Expand[Icomp], x, m]], {m, 0, KMAX}];
   cB = Table[Simplify[Coefficient[Expand[FunctionExpand[ccitTau1]], x, m]], {m, 0, KMAX}];
   Simplify[cA - cB] === ConstantArray[0, KMAX + 1]]];

Print["  I coefficients : ", Table[Simplify[Coefficient[Expand[Icomp], x, m]], {m, 1, 11}]];
Print["  CCIT tau^1     : ",
  Table[Simplify[Coefficient[Expand[FunctionExpand[ccitTau1]], x, m]], {m, 1, 11}]];

(* ==========================================================================
   4.  The branch labelling must be a CHARACTER of G -- and for Q_8 there is none
   ========================================================================== *)
section["4. Obstruction: the branches are line bundles, i.e. characters of G"];

(* A line bundle on BG is a 1-dimensional representation, i.e. a character
   chi: G -> C^*.  Its age fractions f_i = f(g_i) then satisfy
   f(gh) = f(g) + f(h)  mod 1.   Test whether Q_8 admits a labelling of the
   sector eigenvalue-fractions of E by such an additive function. *)

id2 = IdentityMatrix[2]; al = {{I, 0}, {0, -I}}; be = {{0, 1}, {-1, 0}}; alb = al . be;
Gelts = {id2, -id2, al, -al, be, -be, alb, -alb}; nG = 8;
pos[g_] := First@First@Position[Gelts, g];

(* eigenvalue fractions of E at each of the five class representatives *)
reps = {id2, -id2, al, be, alb};
fracsOf[g_] := Sort[Table[Mod[Arg[ev]/(2 Pi), 1], {ev, Eigenvalues[g]}]];
sectorFracs = fracsOf /@ reps;

check["sector eigenvalue-fraction multisets are {0,0},{1/2,1/2},{1/4,3/4} x 3",
  Simplify[sectorFracs - {{0, 0}, {1/2, 1/2}, {1/4, 3/4}, {1/4, 3/4}, {1/4, 3/4}}] ===
    ConstantArray[{0, 0}, 5]];

(* a labelling picks one fraction from each sector's multiset; additivity must hold
   on the relations of Q_8, e.g. alpha * beta = alpha.beta *)
labellings = Tuples[{{1/4, 3/4}, {1/4, 3/4}, {1/4, 3/4}}];
additiveQ[{fa_, fb_, fab_}] := Mod[fa + fb - fab, 1] == 0;

check["NO choice of branch at the three order-4 sectors is additive (f(a)+f(b) = f(ab) mod 1)",
  ! Or @@ (additiveQ /@ labellings)];
Print["  labelling {f(a),f(b),f(ab)} -> f(a)+f(b) mod 1  vs  required f(ab):"];
Do[Print["    ", InputForm[lab], "  ->  ", InputForm[Mod[lab[[1]] + lab[[2]], 1]],
         "   vs   ", InputForm[lab[[3]]]], {lab, labellings}];

check["by contrast Z/n IS additive: f_i = <i/n> satisfies f_i + f_j = f_{i+j} mod 1",
  And @@ Flatten@Table[Mod[fA[n, i] + fA[n, j] - fA[n, Mod[i + j, n]], 1] == 0,
    {n, 2, 7}, {i, 0, n - 1}, {j, 0, n - 1}]];

(* the underlying reason: rho_E is irreducible, hence not a sum of characters *)
chiE = Table[Tr[g], {g, reps}];
clSize = {1, 1, 2, 2, 2};
check["rho_E is irreducible, so E is not a direct sum of line bundles",
  Total[clSize chiE Conjugate[chiE]] == nG];

(* sharper and more direct: a branch would be a character chi with chi(g) an
   eigenvalue of rho_E(g).  The four 1-dim characters of Q_8 take values in
   {+-1} (fractions 0, 1/2); rho_E(alpha) has eigenvalues +-i (fractions 1/4, 3/4). *)
oneDimVals = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1}, {1, 1, -1, -1, 1}};
check["every 1-dim character of Q_8 takes values in {+-1}, i.e. fractions in {0,1/2}",
  And @@ Flatten[Map[MemberQ[{0, 1/2}, Mod[Arg[#]/(2 Pi), 1]] &, oneDimVals, {2}]]];
check["no 1-dim character is a branch: at alpha its value is never an eigenvalue of rho_E(alpha)",
  And @@ Table[! MemberQ[Eigenvalues[al], ch[[3]]], {ch, oneDimVals}]];
Print["  eigenvalue fractions of rho_E(alpha) = ", InputForm[fracsOf[al]],
      "   vs 1-dim character fractions {0, 1/2}"];

(* ==========================================================================
   5.  Frobenius formula for the topological-type coefficients H_{k,i}
   ========================================================================== *)
section["5. H_{k,i} is the genus-0 G-Hurwitz number (Frobenius formula)"];

conj[g_] := Sort@DeleteDuplicates@
   Table[pos[Gelts[[h]] . g . Inverse[Gelts[[h]]]], {h, nG}];
classes = conj /@ reps;
clOf[a_] := First@First@Position[classes, _?(MemberQ[#, a] &)];
chiTab = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1},
          {1, 1, -1, -1, 1}, {2, -2, 0, 0, 0}};
dims = chiTab[[All, 1]];
invIdx[i_] := clOf[pos[Inverse[Gelts[[First[classes[[i]]]]]]]];

Hform[k_, i_] := (1/nG) Sum[
   dims[[a]] chiTab[[a, invIdx[i]]] *
     Product[If[k[[j]] == 0, 1, (clSize[[j]] chiTab[[a, j]]/dims[[a]])^k[[j]]], {j, 1, 5}],
   {a, 1, 5}];

(* Brute force.  NB Frobenius counts tuples whose product equals a FIXED element
   g_i of gamma_i -- not tuples whose product merely lands in the class.  *)
Hbrute[k_, i_] := Module[{pattern, tuples, target},
  pattern = Flatten[Table[ConstantArray[j, k[[j]]], {j, 1, 5}]];
  tuples = Tuples[classes[[#]] & /@ pattern];
  target = reps[[i]];
  Count[tuples, t_ /; Fold[#1 . Gelts[[#2]] &, id2, t] === target]];

smallKs = Select[Tuples[Range[0, 2], 5], 1 <= Total[#] <= 4 &];
smallKs = RandomSample[smallKs, Min[25, Length[smallKs]]];

check["H_{k,i} from Frobenius = #{tuples with product = fixed g_i}, 25 random k, all i",
  And @@ Flatten@Table[Hform[k, i] == Hbrute[k, i], {k, smallKs}, {i, 1, 5}]];

check["for abelian G the analogous coefficient is a delta function (one output sector per k)",
  Module[{n = 4, HZ, res},
   HZ[k_, i_] := (1/n) Sum[
      Exp[-2 Pi I a i/n] Product[Exp[2 Pi I a j/n]^k[[j + 1]], {j, 0, n - 1}],
      {a, 0, n - 1}] // Simplify;
   res = Table[Count[Table[Chop[N[HZ[k, i]]], {i, 0, n - 1}], x_ /; Abs[x] > 10^-8],
      {k, Table[RandomInteger[{0, 3}, n], {10}]}];
   res == ConstantArray[1, Length[res]]]];

(* ==========================================================================
   Summary
   ========================================================================== *)
Print[""];
Print[StringRepeat["=", 70]];
If[$nFail == 0, Print["ALL CHECKS PASSED"], Print[ToString[$nFail], " CHECK(S) FAILED"]];
Print[StringRepeat["=", 70]];
Exit[If[$nFail == 0, 0, 1]];
