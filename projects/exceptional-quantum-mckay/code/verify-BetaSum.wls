#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   verify-BetaSum.wls  [N]                             N = 4, 5 or 6 (default 6)

   Machine check of the finite Beta-sum formula for J0 stated in main.tex, Section 11,
   "A finite Beta-sum formula for J0".  The formula is implemented in betasum-formula.wl
   (which reads no files and no J data); this script compares it EXACTLY with J0 computed in
   two independent ways, for every component and every monomial of total degree <= N.

   J0 = J^OP (main.tex Definition def:JOP) is the solution of the quantum differential equation
   of the resolution Y normalised at the orbifold point OP by J0(0) = z 1_0, d_g J0(0) = 1_g.
   Conventions of main_D.tex: basis (1_[a], 1_[b], 1_[ab], 1_[-1], 1_0), coordinates
   x = (x_[a], x_[b], x_[ab], x_[-1]), x_0 = 0, nu = 1, h = hbar = 2/z.

   THE FORMULA (plain text).  Put c = i/(2 sqrt2), h1 = c (x_[b] + x_[ab]), h4 = c (x_[b] - x_[ab]),
   s1 = cosh h1 - 1, s4 = cosh h4 - 1, C = cosh v, binom(h,k) = h(h-1)...(h-k+1)/k!, B = Euler Beta
   function, G = Gamma function.  The four families (= e^{2 pi i h} x row 1 of the comparison matrix B,
   main_D (5.81); its [ab] column equals its [b] column):
     E_a = -2^(h-3/2) sqrt(pi) G(1/2-h)/G(-h),     E_b = -i 2^(h-3/2) sqrt(pi) G(1+h)/G(1/2+h),
     E_m = -2^(h-2) sqrt(pi) G(1/2-h/2)/G(-h/2),    E_0 = -2^(h-2) sqrt(pi) G(1-h/2)/G(1/2-h/2).
   (A) PS[p1,p4,q,r] := e^{2 pi i h} x (coefficient of h1^p1 h4^p4 x_[a]^q x_[-1]^r in the period Pi_1)
       is a FINITE sum of Beta functions:
       p4 odd:  PS = 0.
       p1 even (outer region):
         PS = sum_{k=0}^{p1/2} sum_{n=0}^{p4/2} a_{p1,k} a'_{p4,n}
                sum_{J=0}^{q+r} sum_{j=0}^{J} c^{q,r}_{J,j} Ired[h-J, C^j (C-1)^-k (C+1)^-n],
         a_{p,k} = [h1^p] binom(h,k) (-s1)^k,   a'_{p,n} = [h4^p] binom(h,n) s4^n,
         c^{q,r}_{J,j} = coefficient of x_[a]^q x_[-1]^r E^J C^j in (1 + d2 (2C+sqrt2) E)^h (1 + d3 (2C-sqrt2) E)^h,
           d2 = 2cosh(-3 pi i/4 + u2) + sqrt2,  d3 = 2cosh(-pi i/4 + u3) - sqrt2,
           u2 = c x_[a] + i x_[-1]/4,  u3 = c x_[a] - i x_[-1]/4;
         Ired[a, r] = (1/2) FP int_R (2cosh 2v)^a r(cosh v) dv is a finite sum of the Beta terms
           2^(a-p-3/2) B(p+1/2, -a-p-1/2),   2^(a-2) B(p+1/2, -a/2-p-1/2),   2^(a-2) B(p+1/2, -a/2-p),
           with coefficients the Laurent coefficients of r after the even/odd substitutions
           C = sqrt(1+X^2) (X = sinh v), C = sqrt((1+D)/2), D = sqrt(1+X^2) (X = sinh 2v), D = sqrt(1+Y) (Y = sinh^2 2v).
       p1 odd (inner region):
         PS = sum_j f_j 2^(h-1) B(-j-1/2, h+1),  f_j = coefficient of h1^(p1-1) h4^p4 x_[a]^q x_[-1]^r w^(2j) in
           (G(h1 w)/2)^h ((cosh(h1 w) - cosh h1)/((cosh(h1 w) - 1)(1 - w^-2)))^h (1 + s4/(cosh(h1 w) + 1))^h,
           G(v) = (2cosh v + 2cosh L2)(2cosh v + 2cosh L3),  L2 = -3 pi i/4 + u2,  L3 = -pi i/4 + u3.
   (B) The Gamma recursion reduces every Beta term to (rational function of h) x one family:
         PS = E_a P_a + E_b P_b + E_m P_m + E_0 P_0,   P_a, P_b, P_m, P_0 rational in h.
   (C) Components at m = (p1,p4,q,r):  J^[a] = P_a[m],  J^[-1] = P_m[m],  J^0 = P_0[m],
         J^[b]  = (P_b[m] + (-1)^q P_b[p4,p1,q,r])/2,   J^[ab] = (P_b[m] - (-1)^q P_b[p4,p1,q,r])/2
       (the second terms are row 4 of B, via the reflection Pi_1(x) = e^{-2 pi i h} Pi_4(x')); finally
       z = 2/h and the monomials in (h1, h4) are rewritten in (x_[b], x_[ab]).

   WHAT IS CHECKED (one PASS/FAIL line per check)
     1. betasum-formula.wl with bN = N; target-free structure (copied from b-check.wls Sec. 1): the families
        are e^{2 pi i h} x row 1 of B, every Beta term lies in exactly one family, the region/selection
        rules, and row 1 = row 4 (reflection) for the components [a], [-1], 0.
     2. J0 from Y's QDE: makeJ0 is cut out of verify-JKpullback.wls by text markers (its prologue, helpers
        and Secs 2-5, run in the context JK` with NDEG = N) and converted to main_D conventions by the
        derived and checked dictionary (y = relabelled L x, j(g) = (2,3,4,1), components (3,4,5,2,1),
        lam = nu -> 1).  Copied from the working script jop-direct.wls (Secs 1, 2, 4).
     3. J0 from the Section 7 Birkhoff factorisation (Jcache-MU6.mx): mirror-map inversion and string shift
        of verify-JKpullback.wls Sec. 1, then the same dictionary.  Copied from data-convert.wls (Secs 1-2),
        with the mirror map inverted to degree N (data-convert.wls: 6), which is all J through degree N needs.
     4. the two computations of J0 agree exactly; dictionary controls: wrong dictionaries must disagree,
        S3 relabellings must agree (data-convert.wls Secs 4-5, reference = J0 of step 2).
     5. formula = J0 of step 2 and formula = J0 of step 3, exactly, for all 5 x #{monomials of degree <= N}
        coefficients; per-degree table (b-check.wls Sec. 2).
     6. the same comparison in (h1, h4, x_[a], x_[-1]) coordinates, row 1 and row 4, by hold-out class:
        A = degree <= 4; B = degree 5-6, row 1 on the hyperplane x_[b] = x_[ab] (h4 = 0), already compared
        in p3; C = the rest (C1 row 1 with p4 >= 1; C2, C3 row 4 with the PS argument on/off h4 = 0).
     7. negative controls of the formula (b-check.wls Sec. 4): inner region dropped; principal sheet for
        Pi_1; one Ired term dropped; reflection without x_a -> -x_a; reflection with the inverse phase;
        wrong sign of s4 in R4; (C+1)^-n insertion dropped; R4 dropped in the inner region.  Each must
        produce mismatches (numerical test at h = -3/10 + i/5 with 50 digits).

   RUN   wolframscript -file verify-BetaSum.wls [N]
         Needs betasum-formula.wl, verify-JKpullback.wls and Jcache-MU6.mx in the folder of this script.
         Writes no files.  Prints ALL CHECKS PASSED or "n FAILED"; exit status 0 if all checks pass,
         1 otherwise (2 on a bad argument).
   ========================================================================== *)

$nFail = 0;
check[label_, cond_] := Module[{ok = TrueQ[cond]},
   If[! ok, $nFail++]; Print[If[ok, "PASS  ", "FAIL  "], label]; ok];
section[s_] := (Print[""]; Print["--- ", s, " ", StringRepeat["-", Max[0, 66 - StringLength[s]]]]);
SetAttributes[timed, HoldRest];
timed[label_, expr_] := Module[{t, r}, {t, r} = AbsoluteTiming[expr];
   Print["    [", label, ": ", Round[t, 0.1], " s]"]; r];
istr[e_] := ToString[e, InputForm];
t0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - t0];
pad[x_, w_] := StringPadLeft[ToString[x], w];
prow[l_List] := Print[StringJoin[pad[#, 12] & /@ l]];
finish[] := (Print[""]; Print[StringRepeat["=", 70]]; Print["total time ", tm[], " s"];
   If[$nFail == 0, Print["ALL CHECKS PASSED"], Print[ToString[$nFail], " FAILED"]];
   Print[StringRepeat["=", 70]]; Exit[If[$nFail == 0, 0, 1]]);

NDEG = If[Length[$ScriptCommandLine] > 1, ToExpression[$ScriptCommandLine[[2]]], 6];
If[! MemberQ[{4, 5, 6}, NDEG],
  Print["usage: wolframscript -file verify-BetaSum.wls [N]     (N = 4, 5 or 6; default 6)"]; Exit[2]];
HERE = If[StringQ[$InputFileName] && $InputFileName =!= "", DirectoryName[$InputFileName], Directory[]];
FORMULA = FileNameJoin[{HERE, "betasum-formula.wl"}];
JKFILE = FileNameJoin[{HERE, "verify-JKpullback.wls"}];
CACHE = FileNameJoin[{HERE, "Jcache-MU6.mx"}];
Print["verify-BetaSum.wls: the Beta-sum formula for J0 (main.tex Sec. 11) against J0, all coefficients of total degree <= ", NDEG];
Print["  ", $Version];
If[! check["project files present in " <> HERE <> ": betasum-formula.wl, verify-JKpullback.wls, Jcache-MU6.mx",
    AllTrue[{FORMULA, JKFILE, CACHE}, FileExistsQ]], finish[]];
Print["  SHA256 betasum-formula.wl    ", FileHash[FORMULA, "SHA256", All, "HexString"]];
Print["  SHA256 verify-JKpullback.wls ", FileHash[JKFILE, "SHA256", All, "HexString"]];
Print["  SHA256 Jcache-MU6.mx         ", FileHash[CACHE, "SHA256", All, "HexString"]];

(* ---- common helpers (jop-direct.wls, data-convert.wls); degree = total degree in xv ---- *)
xv = {xa, xb, xab, xm1};                         (* x_[a], x_[b], x_[ab], x_[-1] *)
compNames = {"[a]", "[b]", "[ab]", "[-1]", "0"};
termsOf[e_] := With[{ex = Expand[e]}, Which[ex === 0, {}, Head[ex] === Plus, List @@ ex, True, {ex}]];
cutDeg[e_, d_] := With[{ex = Expand[e /. Thread[xv -> $tt xv]]}, Sum[Coefficient[ex, $tt, p], {p, 0, d}]];
coefOf[e_, ex_] := Module[{t = Expand[e]}, Do[t = Coefficient[t, xv[[i]], ex[[i]]], {i, 4}]; t];
exps = Select[Tuples[Range[0, NDEG], 4], Total[#] <= NDEG &];
coefAssoc[Jc_] := Association[Flatten[Table[{compNames[[c]], ex} -> Collect[coefOf[Jc[[c]], ex], z],
     {c, 5}, {ex, exps}], 1]];
ratTermsQ[e_, vars_] := AllTrue[termsOf[e], MatchQ[# /. Thread[vars -> 1], _Integer | _Rational] &];

(* ========================================================================== *)
section["1. The formula (betasum-formula.wl, bN = N) and its target-free structure"];

bN = NDEG;
timed["Get betasum-formula.wl", Get[FORMULA]];
check["betasum-formula.wl loaded with bN = " <> ToString[NDEG] <> " (ansatzB refuses total degree > bN)",
  bN === NDEG && ansatzB["0", {NDEG + 1, 0, 0, 0}] === $Failed];
(* B = main_D (5.81), copied verbatim from b-check.wls (used only for the target-free check of E) *)
Bx[h_] := Module[{nz = h/2, zz = 2/h}, {
  {-Exp[-4 I Pi nz] Gamma[1/4 - nz] Gamma[3/4 - nz]/(4 Gamma[-2 nz]),
   -I 2^(2 nz - 3/2) Exp[-4 I Pi nz] Cos[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   -I 2^(2 nz - 3/2) Exp[-4 I Pi nz] Cos[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   -Exp[-4 I Pi nz] Gamma[1/2 - nz]^2/(8 Gamma[-2 nz]),
   Sqrt[Pi] 2^(2 nz - 2) Exp[-4 I Pi nz] Gamma[-nz]/(zz Gamma[1/2 - nz])},
  {-I Sqrt[Pi] 2^(2 nz - 1/2) Gamma[2 nz + 1]/((1 + Exp[4 I Pi nz]) Gamma[2 nz + 1/2]), 0, 0,
   -I 4^(nz - 1) Exp[-3 I Pi nz] Gamma[1/2 - nz] Gamma[1 + nz]/Sqrt[Pi],
   4^(nz - 1) Exp[-3 I Pi nz] Gamma[nz + 1/2] Gamma[-nz]/(Sqrt[Pi] zz)},
  {-I Sqrt[Pi] 2^(2 nz - 1/2) Gamma[2 nz + 1]/((1 + Exp[4 I Pi nz]) Gamma[2 nz + 1/2]), 0, 0,
   I 4^(nz - 1) Exp[-I Pi nz] Gamma[1/2 - nz] Gamma[1 + nz]/Sqrt[Pi],
   (-I)^(2 nz) 4^(nz - 1) Gamma[nz + 1/2] Gamma[-nz]/(Sqrt[Pi] zz)},
  {Gamma[1/4 - nz] Gamma[3/4 - nz]/(4 Gamma[-2 nz]),
   -I 2^(2 nz - 3/2) Cos[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   I 2^(2 nz - 3/2) Cos[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   -Gamma[1/2 - nz]^2/(8 Gamma[-2 nz]),
   Sqrt[Pi] 2^(2 nz - 2) Gamma[-nz]/(zz Gamma[1/2 - nz])},
  {Gamma[1/4 - nz] Gamma[3/4 - nz]/(4 Gamma[-2 nz]),
   -2^(2 nz - 3/2) Sin[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   2^(2 nz - 3/2) Sin[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   -Gamma[1/2 - nz]^2/(8 Gamma[-2 nz]),
   Sqrt[Pi] 2^(2 nz - 2) Gamma[-nz]/(zz Gamma[1/2 - nz])}}];

hvs = {-3/10 + I/5, -1/5 - 3 I/10, 2/7 - I/3};
check["E = e^{2 pi i h} x row 1 of B (cols [a],[b],[-1],0), [ab] col = [b] col; row 4 = (-E_a, E_b, -E_b, E_m, E_0) (3 h, 50 digits)",
  And @@ Table[Module[{E1 = N[bErow /. h -> hv, 60], B = N[Bx[hv], 60], ph = N[Exp[2 Pi I hv], 60]},
     Max[Abs[ph B[[1, {1, 2, 3, 4, 5}]] - E1[[{1, 2, 2, 3, 4}]]]] < 10^-50 &&
      Max[Abs[B[[4]] - {-E1[[1]], E1[[2]], -E1[[2]], E1[[3]], E1[[4]]}]] < 10^-50], {hv, hvs}]];
check["the four families are distinct Gamma monomials (bEG pairwise ratios contain bGm)",
  And @@ Flatten[Table[If[i == j, True, ! FreeQ[Together[bEG[[i]]/bEG[[j]]], bGm]], {i, 4}, {j, 4}]]];
check["dR (inner collision factor) has polynomial coefficients in w, even", PolynomialQ[bdR, w] && Expand[bdR - (bdR /. w -> -w)] === 0];
allM = Select[Tuples[Range[0, NDEG], 4], Total[#] <= NDEG &];
evM = Select[allM, EvenQ[#[[2]]] &];
{tpv, pv} = AbsoluteTiming[Association[Table[m -> bPV[m, bCtl0], {m, allM}]]];
Print["family vectors of PS[m] for ", Length[allM], " monomials (", Length[evM], " with even p4): ", Round[tpv], " s"];
check["every Beta term of every PS[m] falls into exactly one row-1 family (no $Failed), coefficients rational in h",
  FreeQ[Values[pv], $Failed | bGm | Gamma | Beta | Pi | Power[2, _?(! FreeQ[#, h] &)]]];
Print["   blocks used: ", Length[DownValues[bBlkV]], ", inner kernels used: ", Length[DownValues[bKinV]]];
check["regions structure: outer (p1 even) only in families a, -1, 0; inner (p1 odd) only in family b; odd p4 -> 0",
  AllTrue[allM, Which[OddQ[#[[2]]], pv[#] === {0, 0, 0, 0}, EvenQ[#[[1]]], pv[#][[2]] === 0, True, pv[#][[{1, 3, 4}]] === {0, 0, 0}] &]];
zeroQ[e_] := Module[{t = Together[e /. h -> 2/z]}, AllTrue[CoefficientList[Expand[Numerator[t]], z], RootReduce[#] === 0 &]];
cons = Table[{c, m, zeroQ[bJh[c, m, bCtl0] - bJh4[c, m]], bJh[c, m, bCtl0] =!= 0}, {c, {"[a]", "[-1]", "0"}}, {m, allM}];
cons = Flatten[cons, 1];
check["TARGET-FREE: row-1 and row-4 (reflection) values of [a], [-1], 0 agree at all " <> ToString[Length[cons]] <>
   " (component, monomial) pairs (" <> ToString[Count[cons, {_, _, _, True}]] <> " nonzero)", And @@ cons[[All, 3]]];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["2. J0 from Y's QDE: makeJ0 of verify-JKpullback.wls, converted to main_D conventions"];

(* ---- main_D-side inputs, copied from jop-direct.wls Secs 1-2 ---- *)
red[e_] := Expand[Expand[e] //. {zeta8^n_Integer /; n >= 4 :> -zeta8^(n - 4),
                                zeta8^n_Integer /; n < 0 :> -zeta8^(n + 4)}];
invQ[p_] := Module[{g = PolynomialExtendedGCD[red[p], zeta8^4 + 1, zeta8]}, red[g[[2, 1]]/g[[1]]]];
iQ = zeta8^2; sq2Q = zeta8 - zeta8^3;
toC[e_] := e /. zeta8 -> Exp[I Pi/4];
canonQ[e_] := FreeQ[e, zeta8^n_ /; ! (IntegerQ[n] && 1 <= n <= 3)];

(* eq:characters_Q8: rows rho_A, rho_2, rho_B, rho_C, rho_0; columns [a], [b], [ab], [-1], [1] *)
chiMain = {{1, -1, -1, 1, 1}, {0, 0, 0, -2, 2}, {-1, 1, -1, 1, 1}, {-1, -1, 1, 1, 1}, {1, 1, 1, 1, 1}};
clSize = {2, 2, 2, 1, 1}; nG = 8;
chiQ = chiMain[[2]];                  (* Q = rho_2, the defining representation *)
dimRep = chiMain[[1 ;; 4, 5]];        (* dim rho_v, nodes v = 1..4: E1<->rho_A, E2<->rho_2, E3<->rho_B, E4<->rho_C *)
check["character table: sum_g |(g)| chi_v(g) chi_w(g) = |G| delta_vw",
  Table[Sum[clSize[[g]] chiMain[[v, g]] chiMain[[w, g]], {g, 5}], {v, 5}, {w, 5}] === nG IdentityMatrix[5]];
check["chi_Q from a = diag(i,-i), b = [[0,1],[-1,0]]: traces of a, b, ab, -1, 1",
  Module[{a = {{I, 0}, {0, -I}}, b = {{0, 1}, {-1, 0}}},
   {Tr[a], Tr[b], Tr[a . b], Tr[-IdentityMatrix[2]], Tr[IdentityMatrix[2]]} === chiQ]];
Gm = Table[KroneckerDelta[i, j] - KroneckerDelta[i, j + 1] + KroneckerDelta[i, 3] KroneckerDelta[j, 4],
   {i, 4}, {j, 4}];
Cmat = Transpose[Gm] . Gm;
check["C = G^T G: node 2 is the central node (E_2 = C, main_D l.2442)",
  Cmat === {{2, -1, 0, 0}, {-1, 2, -1, -1}, {0, -1, 2, 0}, {0, -1, 0, 2}}];
check["McKay labelling eq:McKay_labels_D4: (1/|G|) sum_g |(g)| (2 - chi_Q(g)) chi_v(g) chi_w(g) = C_vw",
  Table[Sum[clSize[[g]] (2 - chiQ[[g]]) chiMain[[v, g]] chiMain[[w, g]], {g, 5}]/nG, {v, 4}, {w, 4}] === Cmat];
posRoots = Select[Tuples[Range[0, 2], 4], # . Cmat . # == 2 &];
check["positive roots = the vectors b >= 0 with b.C.b = 2: 12 of them, highest root (1,2,1,1)",
  Length[posRoots] == 12 && MemberQ[posRoots, {1, 2, 1, 1}]];
check["Q(zeta8): zeta8^4 = -1, i^2 = -1, sqrt2^2 = 2, sqrt2 = +Sqrt[2]",
  red[zeta8^4] === -1 && red[iQ^2] === -1 && red[sq2Q^2] === 2 && FullSimplify[toC[sq2Q] - Sqrt[2]] === 0];
sqrtNonneg[2] = sq2Q; sqrtNonneg[4] = 2;
Dmat = Table[red[clSize[[g]]/nG iQ sqrtNonneg[2 - chiQ[[g]]] chiMain[[v, g]]], {v, 4}, {g, 4}];
h8 = red[iQ invQ[2 sq2Q]];                                         (* i/(2 sqrt2) *)
check["inverse in Q(zeta8): (2 sqrt2) * (2 sqrt2)^-1 = 1, and the result is i/(2 sqrt2)",
  red[2 sq2Q invQ[2 sq2Q]] === 1 && FullSimplify[toC[h8] - I/(2 Sqrt[2])] === 0];
DmatPrinted = {{h8, -h8, -h8, iQ/4}, {0, 0, 0, -iQ/2}, {-h8, h8, -h8, iQ/4}, {-h8, -h8, h8, iQ/4}};
check["eq:BG_D4 as printed = the defining formula (eq:coord_resolution_typeD)",
  red[Flatten[Dmat - DmatPrinted]] === ConstantArray[0, 16]];
tOP = 2 Pi I dimRep/nG; qOP = -tOP;
check["OP: q_OP = -(pi i/4)(1,2,1,1), as printed in main_D", qOP === -(Pi I/4) {1, 2, 1, 1}];
sOP = Inverse[Cmat] . qOP;             (* coroot coordinates of OP *)
Print["  s_OP = ", istr[sOP]];
mOP = Table[((Cmat . b) . sOP)/(-I Pi/4), {b, posRoots}];
check["OP is a regular point: e^{-<beta,s_OP>} = zeta8^m_beta, m_beta = beta.dim integer in 1..7",
  AllTrue[mOP, IntegerQ] && mOP === (# . dimRep & /@ posRoots) && AllTrue[mOP, 1 <= # <= 7 &]];

gCoeffs[r_, d_] := Module[{g0 = invQ[1 - r], gs},
   gs = {g0};
   Do[AppendTo[gs, red[r g0 Sum[gs[[k + 1]]/(n - k)!, {k, 0, n - 1}]]], {n, 1, d}];
   gs];
etaY = Table[Which[i <= 4 && j <= 4, -Cmat[[i, j]], i == 5 && j == 5, 1/(nG nu^2), True, 0], {i, 5}, {j, 5}];
etaXprinted = DiagonalMatrix[{1/4, 1/4, 1/4, 1/8, 1/(8 nu^2)}];      (* eq:eta_D4 *)
buildFrob[Dm_, rfun_, d_] := Module[{Lm, Jac, Kb, wb, cY, T1, T2, cX, etaX, etaXinv, Cup},
  Lm = red[-Inverse[Cmat] . Dm];
  Jac = Table[Which[a <= 4 && b <= 4, Lm[[a, b]], a == 5 && b == 5, 1, True, 0], {a, 5}, {b, 5}];
  wb = Table[red[-(Cmat . b) . (Lm . xv)], {b, posRoots}];         (* <b, s(x) - s_OP> = -w *)
  Kb = Table[With[{gs = gCoeffs[rfun[mOP[[r]]], d]},
      red[-1 + 2 Sum[gs[[n + 1]] wb[[r]]^n, {n, 0, d}]]], {r, Length[posRoots]}];
  cY = Table[If[MemberQ[{i, j, k}, 5],
      With[{rest = Delete[{i, j, k}, FirstPosition[{i, j, k}, 5]]}, etaY[[rest[[1]], rest[[2]]]]],
      red[-nu Sum[With[{cb = Cmat . posRoots[[r]]}, cb[[i]] cb[[j]] cb[[k]]] Kb[[r]], {r, Length[posRoots]}]]],
     {i, 5}, {j, 5}, {k, 5}];
  T1 = Table[red[Sum[Jac[[i, al]] cY[[i, j, k]], {i, 5}]], {al, 5}, {j, 5}, {k, 5}];
  T2 = Table[red[Sum[Jac[[j, be]] T1[[al, j, k]], {j, 5}]], {al, 5}, {be, 5}, {k, 5}];
  cX = Table[red[Sum[Jac[[k, ga]] T2[[al, be, k]], {k, 5}]], {al, 5}, {be, 5}, {ga, 5}];
  etaX = red[Transpose[Jac] . etaY . Jac];
  etaXinv = If[FreeQ[etaX, zeta8], Inverse[etaX], ConstantArray[$Failed, {5, 5}]];
  Cup = Table[red[Sum[cX[[al, be, de]] etaXinv[[de, ga]], {de, 5}]], {al, 5}, {be, 5}, {ga, 5}];
  <|"L" -> Lm, "Jac" -> Jac, "w" -> wb, "coth" -> Kb, "cX" -> cX, "etaX" -> etaX, "Cup" -> Cup|>];
rTrue[m_] := red[zeta8^m];
check["1/(1 - r_beta) exact in Q(zeta8) for all 12 roots",
  AllTrue[mOP, red[(1 - rTrue[#]) invQ[1 - rTrue[#]]] === 1 &]];
frob = timed["Y's structure constants transported to x, through degree " <> ToString[NDEG - 2],
   buildFrob[Dmat, rTrue, NDEG - 2]];
{Lm, cX, etaX} = frob /@ {"L", "cX", "etaX"};
check["transported pairing Jac^T eta_GW Jac = eta_X of eq:eta_D4 = diag(1/4,1/4,1/4,1/8,1/(8 nu^2))",
  red[Flatten[etaX - etaXprinted]] === ConstantArray[0, 25]];

(* ---- makeJ0, cut out of verify-JKpullback.wls (jop-direct.wls Sec. 4, verbatim except: the extracted
   code is evaluated from a string stream instead of a temporary file, and N::meprec warnings of its
   50-digit numerical check are suppressed) ---- *)
src = StringReplace[ReadString[JKFILE], "\r\n" -> "\n"];
cutText[s_, a_, b_] := Module[{pa = StringPosition[s, a, 1], pb},
   If[pa === {}, Return[$Failed, Module]];
   pb = Select[StringPosition[s, b], #[[1]] > pa[[1, 1]] &, 1];
   If[pb === {}, Return[$Failed, Module]];
   StringTake[s, {pa[[1, 1]], pb[[1, 1]] - 1}]];
blocks = {cutText[src, "$nFail = 0;", "NDEG = If["],
   cutText[src, "(* ---- group and root data", "section[\"1."],
   cutText[src, "section[\"2.", "{J0, integ0} = timed"]};
extractOK = FreeQ[blocks, $Failed] && StringContainsQ[blocks[[3]], "makeJ0[c0f_, cup_, Mm_] :="];
If[! check["extracted from verify-JKpullback.wls: prologue, helpers, Secs 2-5 through the makeJ0 definition",
    extractOK], finish[]];
jkCode = blocks[[1]] <> "\nNDEG = " <> ToString[NDEG] <> "; MU = 6; QDEG = NDEG - 2; ZMAX = NDEG + 2;\n" <>
   blocks[[2]] <> "\n" <> blocks[[3]];
Print["  ", StringLength[jkCode], " characters, SHA256 ", Hash[jkCode, "SHA256", "HexString"],
  " (evaluated from memory; no file written)"];
Print["  ---- begin output of the extracted verify-JKpullback.wls code (context JK`) ----"];
jkStream = StringToStream[jkCode];
timed["loading makeJ0 and its inputs",
  Quiet[Block[{$ContextPath = {"System`"}}, Begin["JK`"]; Get[jkStream]; End[]], {N::meprec, General::stop}]];
Close[jkStream];
Print["  ---- end of its output ----"];
If[! check["back in context Global` after loading the extracted code", $Context === "Global`"], finish[]];
check["the extracted code's own checks (its Secs 2-4) all pass", JK`$nFail === 0];
{J0jk, integJK} = timed["makeJ0 through degree " <> ToString[NDEG], JK`makeJ0[JK`cZero, JK`cUpS, JK`Mmat]];
check["makeJ0 reports its QDE data integrable", integJK];

(* the dictionary, derived (jop-direct.wls Sec. 4) *)
classMap = {2, 3, 4, 1};                 (* main_D class g = [a],[b],[ab],[-1]  ->  main.tex twisted index j *)
nodeMap = Table[Module[{cands = Select[Range[4], Function[k,
        Table[JK`chi[[JK`nodeChar[[k]], classMap[[g]] + 1]], {g, 4}] === chiMain[[v, 1 ;; 4]] &&
         JK`chi[[JK`nodeChar[[k]], 1]] === chiMain[[v, 5]]]]},
    If[Length[cands] == 1, First[cands], $Failed]], {v, 4}];
check["dictionary: under j(g) = (2,3,4,1) the class sizes agree, and each main_D node v matches a unique " <>
   "main.tex node k(v) by its character; k = " <> ToString[nodeMap],
  FreeQ[nodeMap, $Failed] && Sort[nodeMap] === Range[4] && JK`clSize[[classMap + 1]] === clSize[[1 ;; 4]]];
check["dictionary: main.tex's orbifold point (its s_OP) is main_D's OP, relabelled",
  (JK`sOP[[nodeMap]] - sOP) === ConstantArray[0, 4]];
(* main.tex's y are the coroot coordinates relative to OP (its Qres = e^{-<beta, s_OP + y>}), so
   y_{k(v)} = (s - s_OP)_v = (L x)_v, L = -C^-1 D.  Then T = M y must reproduce x_g = T_{j(g)}. *)
yOfX = ConstantArray[0, 4]; Do[yOfX[[nodeMap[[v]]]] = red[(Lm . xv)[[v]]], {v, 4}];
Tvec = ConstantArray[0, 4]; Do[Tvec[[classMap[[g]]]] = xv[[g]], {g, 4}];
MmatZ = red[JK`Mmat /. JK`w8 -> zeta8];
check["dictionary: T = M y with y = relabelled L x gives T_{j(g)} = x_g exactly (M P L = permutation)",
  red[MmatZ . yOfX - Tvec] === ConstantArray[0, 4]];
Ymat = Table[Coefficient[yOfX[[a]], xv[[g]]], {a, 4}, {g, 4}];          (* dy/dx *)
check["dictionary: main.tex's pairing -C in y pulls back to the twisted block of eta_X",
  red[Transpose[Ymat] . (-JK`Cart) . Ymat - etaX[[1 ;; 4, 1 ;; 4]]] === ConstantArray[0, {4, 4}]];
cyLow = Table[red[Sum[(JK`cUpS[[a, b, l]] /. {JK`w8 -> zeta8, JK`lam -> nu}) (-JK`Cart[[l, k]]), {l, 4}]],
   {a, 4}, {b, 4}, {k, 4}] /. Thread[JK`yv -> yOfX];
cxJK = Table[red[Sum[Ymat[[a, g]] Ymat[[b, h1]] Ymat[[c, k]] cyLow[[a, b, c]], {a, 4}, {b, 4}, {c, 4}]],
   {g, 4}, {h1, 4}, {k, 4}];
check["structure constants: main.tex's (y-coordinates) pulled back to x = main_D's, degree-" <> ToString[NDEG - 2] <>
   " jets, all 64 twisted three-point functions",
  red[cxJK - Map[cutDeg[#, NDEG - 2] &, cX[[1 ;; 4, 1 ;; 4, 1 ;; 4]], {3}]] === ConstantArray[0, {4, 4, 4}]];
subJK = Join[Thread[JK`yv -> yOfX], {JK`w8 -> zeta8, JK`lam -> nu, JK`z -> z}];
compMap = Append[classMap + 1, 1];       (* main_D component c -> makeJ0's component (1, -1, +-a, +-b, +-ab) *)
Jjk = Table[red[J0jk[[compMap[[c]]]] /. subJK], {c, 5}];
check["makeJ0's J, converted, is canonical in Q(zeta8) and has no JK` symbols left",
  canonQ[Jjk] && FreeQ[Jjk, s_Symbol /; Context[s] === "JK`"]];

J0d = red[Jjk /. nu -> 1];
allowedJd = Join[xv, {z}];
check["J0 (converted, nu = 1) is rational: zeta8-free, every term a rational number times a monomial in x, z",
  FreeQ[J0d, zeta8] && Complement[Union[Cases[J0d, _Symbol, Infinity]], allowedJd] === {} &&
   AllTrue[J0d, ratTermsQ[#, allowedJd] &]];
check["J0 normalisation: J0(0) = z 1_0 and dJ0/dx_g(0) = 1_g",
  Expand[(J0d /. Thread[xv -> 0]) - {0, 0, 0, 0, z}] === ConstantArray[0, 5] &&
   Table[Expand[D[J0d, xv[[g]]] /. Thread[xv -> 0]], {g, 4}] === Table[UnitVector[5, g], {g, 4}]];
j0Data = coefAssoc[J0d];
check["the " <> ToString[Length[j0Data]] <> " coefficients of degree <= " <> ToString[NDEG] <>
   " reassemble J0 exactly (nothing of higher degree)",
  Expand[Table[Sum[j0Data[{compNames[[c]], ex}] Times @@ (xv^ex), {ex, exps}], {c, 5}] - J0d] === ConstantArray[0, 5]];
Print["  nonzero coefficients of J0: ", Count[Values[j0Data], Except[0]], " of ", Length[j0Data]];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["3. J0 from the Section 7 Birkhoff factorisation (Jcache-MU6.mx), converted"];

MU = NDEG;   (* inversion degree; data-convert.wls and verify-JKpullback.wls use MU = 6 (= the degree of the cache).
                J through degree N needs X(T) and tau0 only through degree N; the inversion check below certifies it. *)
(* ---- helpers, verbatim from verify-JKpullback.wls lines 56-63 (as in data-convert.wls) ---- *)
yv = {y1, y2, y3, y4};
cutDeg[e_, vars_, d_] := Total[Select[termsOf[e], Total[Exponent[#, vars]] <= d &]];
degCutV[e_, vars_, d_] :=
  Normal@Series[Expand[e /. Thread[vars -> tq vars]], {tq, 0, d}] /. tq -> 1;

Get[CACHE];
check["JXg loaded: a list of 5 components", ListQ[JXg] && Length[JXg] == 5];
Print["  symbols in JXg: ", Union[Cases[JXg, _Symbol, Infinity]]];
Xv = {XX1, XX2, XX3, XX4};
check["J = z 1_0 + O(z^0)", Coefficient[Expand[JXg], z, 1] == UnitVector[5, 1]];

tauX = Table[Expand[Coefficient[JXg[[i]], z, 0]], {i, 5}];
tv = {T1, T2, T3, T4};
gfun = Table[Expand[tauX[[i + 1]] - Xv[[i]]], {i, 4}];
XofT = timed["mirror map inversion", Module[{sol = tv},
   Do[sol = Table[degCutV[Expand[tv[[i]] - (gfun[[i]] /. Thread[Xv -> sol])], tv, MU], {i, 4}],
     {MU}]; sol]];
check["mirror map inversion correct to total degree " <> ToString[MU],
  degCutV[Expand[(tauX[[2 ;; 5]] /. Thread[Xv -> XofT]) - tv], tv, MU] === ConstantArray[0, 4]];
XofTq = XofT /. Thread[tv -> tq tv];
subDeg[e_, d_] := Normal@Series[e /. Thread[Xv -> XofTq], {tq, 0, d}] /. tq -> 1;
tau0 = subDeg[Expand[tauX[[1]]], MU];
JDEG = NDEG; zmin = 1 - JDEG;
Print["  substituting into z-orders ", zmin, " .. 1 at degree ", JDEG, " ..."];
Jco = timed["substitution X(T)", Table[subDeg[Expand[Coefficient[JXg[[i]], z, k]], JDEG], {i, 5}, {k, zmin, 1}]];
JTco[i_, n_] := degCutV[
   Expand[Sum[(-tau0)^m/m! Jco[[i, n + m - zmin + 1]], {m, 0, 1 - n}]], tv, JDEG];
JT = timed["string shift", Table[Sum[JTco[i, n] z^n, {n, zmin, 1}], {i, 5}]];
check["after the string shift, [z^0] J = (0, T1, T2, T3, T4)",
  degCutV[Expand[Table[Coefficient[Expand[JT[[i]]], z, 0], {i, 5}] - Join[{0}, tv]], tv, JDEG] ===
    ConstantArray[0, 5]];
Print["  mirror map, degree-2 part of T(X) - X (main.tex indices): ",
  istr[Table[cutDeg[gfun[[i]], Xv, 2], {i, 4}]]];
Print["  tau0(T) through degree 2: ", istr[cutDeg[tau0, tv, 2]]];
check["the mirror map is not the identity at degree <= 4 (number of terms of T(X) - X of degree <= 4: " <>
   ToString[Total[Length[termsOf[cutDeg[#, Xv, 4]]] & /@ gfun]] <> ")",
  Total[Length[termsOf[cutDeg[#, Xv, 4]]] & /@ gfun] > 0];
check["the string shift is not trivial at degree <= 4 (terms of tau0 of degree <= 4: " <>
   ToString[Length[termsOf[cutDeg[tau0, tv, 4]]]] <> ")", Length[termsOf[cutDeg[tau0, tv, 4]]] > 0];
allowedJT = Join[tv, {z, lam}];
check["JT involves only T1..T4, z, lam: symbols " <> istr[Union[Cases[JT, _Symbol, Infinity]]],
  Complement[Union[Cases[JT, _Symbol, Infinity]], allowedJT] === {}];
check["JT is rational: every term is a rational number times a monomial in T, z, lam: " <>
   ToString[Total[Length[termsOf[#]] & /@ JT]] <> " terms",
  AllTrue[JT, ratTermsQ[#, allowedJT] &] && FreeQ[JT, _Complex] && FreeQ[JT, Power[_, _Rational]]];
check["homogeneity: JT twisted components depend on (z, lam) only through lam/z, and so does JT^1/lam",
  And @@ Table[FreeQ[Expand[(JT[[i]] /. z -> z lam)/If[i == 1, lam, 1]], lam], {i, 5}]];

(* conversion to main_D conventions (data-convert.wls Sec. 2) *)
compIdx = Append[classMap + 1, 1];       (* main_D component c -> main.tex component index *)
check["component map derived from the class map: " <> istr[compIdx] <> " = (3,4,5,2,1)", compIdx === {3, 4, 5, 2, 1}];
conv[JTin_, cm_, ci_, lv_] := Module[{sub = Table[tv[[cm[[g]]]] -> xv[[g]], {g, 4}]},
   Table[Expand[JTin[[ci[[c]]]] /. sub /. lam -> lv], {c, 5}]];
Jd = conv[JT, classMap, compIdx, 1];
check["converted J involves only x_a, x_b, x_ab, x_m1, z", Complement[Union[Cases[Jd, _Symbol, Infinity]], allowedJd] === {}];
check["converted J is rational (every term a rational number times a monomial)", AllTrue[Jd, ratTermsQ[#, allowedJd] &]];
zordD = Flatten[Table[{Total[Exponent[t, xv]], Exponent[t, z]}, {c, 5}, {t, termsOf[Jd[[c]]]}], 1];
check["total degree <= " <> ToString[NDEG] <> " and z-order >= 1 - degree for every term (" <> ToString[Length[zordD]] <> " terms)",
  AllTrue[zordD, #[[1]] <= NDEG && #[[2]] >= 1 - #[[1]] &]];
check["normalisation: J(0) = z 1_0", Expand[(Jd /. Thread[xv -> 0]) - {0, 0, 0, 0, z}] === ConstantArray[0, 5]];
check["normalisation: dJ/dx_g(0) = 1_g",
  Table[Expand[D[Jd, xv[[g]]] /. Thread[xv -> 0]], {g, 4}] === Table[UnitVector[5, g], {g, 4}]];
secData = coefAssoc[Jd];
check["the " <> ToString[Length[secData]] <> " coefficients reassemble the converted J exactly (nothing outside degree <= " <>
   ToString[NDEG] <> ")",
  Expand[Table[Sum[secData[{compNames[[c]], ex}] Times @@ (xv^ex), {ex, exps}], {c, 5}] - Jd] === ConstantArray[0, 5]];
Print["  nonzero coefficients: ", Count[Values[secData], Except[0]], " of ", Length[secData]];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["4. The two computations of J0 agree; dictionary controls"];

keys = Keys[j0Data];
check["the two coefficient tables have the same " <> ToString[Length[keys]] <> " keys in the same order", Keys[secData] === keys];
degOf[k_] := Total[k[[2]]];
eqQ[a_, b_] := Expand[a - b] === 0;
cmpRow[dat_, d_] := With[{ks = Select[keys, degOf[#] == d &]},
   <|"deg" -> d, "n" -> Length[ks], "equal" -> Count[ks, k_ /; eqQ[dat[k], j0Data[k]]],
     "diff" -> Count[ks, k_ /; ! eqQ[dat[k], j0Data[k]]], "nzJ0" -> Count[ks, k_ /; j0Data[k] =!= 0],
     "nzSec7" -> Count[ks, k_ /; dat[k] =!= 0]|>];
tab = Table[cmpRow[secData, d], {d, 0, NDEG}];
prow[{"deg", "entries", "equal", "different", "nz(J0)", "nz(Sec7)"}];
Do[prow[{r["deg"], r["n"], r["equal"], r["diff"], r["nzJ0"], r["nzSec7"]}], {r, tab}];
Do[check["degree " <> ToString[r["deg"]] <> ": all " <> ToString[r["n"]] <> " coefficients of the Sec. 7 J = J0 of Sec. 2 (" <>
    ToString[r["nzJ0"]] <> " nonzero)", r["diff"] == 0 && r["equal"] == r["n"]], {r, tab}];
check["Sec. 7 J = J0: ALL " <> ToString[Length[keys]] <> " coefficients of degree <= " <> ToString[NDEG] <> " (" <>
   ToString[Total[#["nzJ0"] & /@ tab]] <> " nonzero)", Total[#["diff"] & /@ tab] == 0];

(* controls (data-convert.wls Sec. 5), reference = J0 of Sec. 2 *)
ks4 = Select[keys, degOf[#] <= 4 &];
mis4[Jc_] := Module[{ca = coefAssoc[Jc]}, Count[ks4, k_ /; ! eqQ[ca[k], j0Data[k]]]];
misAll[Jc_] := Module[{ca = coefAssoc[Jc]}, Count[keys, k_ /; ! eqQ[ca[k], j0Data[k]]]];
dctl[label_, Jc_] := With[{m = mis4[Jc]},
   check["negative control " <> label <> ": " <> ToString[m] <> " of " <> ToString[Length[ks4]] <>
     " degree <= 4 coefficients differ", m > 0]];
cmOf[cm_] := {cm, Append[cm + 1, 1]};
dctl["C1 (j(g): [a] <-> [-1] in x and components)", conv[JT, Sequence @@ cmOf[{1, 3, 4, 2}], 1]];
dctl["C2 (j(g) cyclically permuted: (3,4,1,2))", conv[JT, Sequence @@ cmOf[{3, 4, 1, 2}], 1]];
dctl["C3 (x_a <-> x_b in the coordinates only, components unchanged)", conv[JT, {3, 2, 4, 1}, compIdx, 1]];
dctl["C4 (components [a] <-> [b] only, coordinates unchanged)", conv[JT, classMap, {4, 3, 5, 2, 1}, 1]];
dctl["C5 (lam -> -1)", conv[JT, classMap, compIdx, -1]];
(* C6: no mirror-map inversion (X := T), string shift kept.  Tested on degree <= 4 only, so it is computed
   through degree 4 (data-convert.wls: through degree 6; the degree <= 4 part is the same). *)
dC = 4;
tau0NM = degCutV[Expand[tauX[[1]] /. Thread[Xv -> tv]], tv, dC];
JcoNM = Table[degCutV[Expand[Coefficient[JXg[[i]], z, k] /. Thread[Xv -> tv]], tv, dC], {i, 5}, {k, zmin, 1}];
JTNM = Table[Sum[degCutV[Expand[Sum[(-tau0NM)^m/m! JcoNM[[i, n + m - zmin + 1]], {m, 0, 1 - n}]], tv, dC] z^n,
    {n, zmin, 1}], {i, 5}];
dctl["C6 (no mirror-map inversion: X = T)", conv[JTNM, classMap, compIdx, 1]];
(* C7: mirror map kept, no string shift *)
JTNS = Table[Sum[degCutV[Jco[[i, n - zmin + 1]], tv, JDEG] z^n, {n, zmin, 1}], {i, 5}];
dctl["C7 (no string shift)", conv[JTNS, classMap, compIdx, 1]];
(* positive control: S3 relabelling of the order-4 classes in x AND components is a symmetry of J *)
Do[With[{m = misAll[conv[JT, Sequence @@ cmOf[p], 1]]},
   check["positive control (S3 relabelling j = " <> istr[p] <> " in x and components): " <> ToString[m] <>
     " of " <> ToString[Length[keys]] <> " coefficients differ", m == 0]],
  {p, {{3, 4, 2, 1}, {4, 2, 3, 1}, {3, 2, 4, 1}}}];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["5. The formula against both computations of J0, every coefficient of degree <= N, exactly"];

refs = {"J0", "Sec7"};
refData = <|"J0" -> j0Data, "Sec7" -> secData|>;
{tpr, pred} = AbsoluteTiming[Association[Table[k -> ansatzB[k[[1]], k[[2]]], {k, keys}]]];
Print["formula evaluated at all ", Length[keys], " entries: ", Round[tpr], " s"];
check["all formula values are Laurent polynomials in z with RATIONAL coefficients",
  AllTrue[Values[pred], FreeQ[#, Complex | Root | Sqrt[2] | h] && PolynomialQ[Expand[# z^(2 NDEG)], z] &]];
res = Association[Table[ref -> Association[Table[k -> {Expand[pred[k] - refData[ref][k]] === 0,
       zeroQ[pred[k] - refData[ref][k]], refData[ref][k] =!= 0, pred[k] =!= 0}, {k, keys}]], {ref, refs}]];
check["the two exact tests (canonical Expand; RootReduce of the numerator) agree on every entry, both references",
  AllTrue[refs, Function[ref, AllTrue[Values[res[ref]], #[[1]] === #[[2]] &]]]];
Print["J0 = makeJ0 (Sec. 2), Sec7 = Birkhoff factorisation (Sec. 3); nz = nonzero; exact = exact matches"];
prow[{"deg", "entries", "nz(J0)", "nz(Sec7)", "nz(formula)", "exact J0", "exact Sec7"}];
Do[Module[{ks = Select[keys, degOf[#] == d &]},
   prow[{d, Length[ks], Count[ks, k_ /; res["J0"][k][[3]]], Count[ks, k_ /; res["Sec7"][k][[3]]],
     Count[ks, k_ /; res["J0"][k][[4]]], Count[ks, k_ /; res["J0"][k][[2]]], Count[ks, k_ /; res["Sec7"][k][[2]]]}]],
  {d, 0, NDEG}];
prow[{"all", Length[keys], Count[Values[res["J0"]], _?(#[[3]] &)], Count[Values[res["Sec7"]], _?(#[[3]] &)],
   Count[Values[res["J0"]], _?(#[[4]] &)], Count[Values[res["J0"]], _?(#[[2]] &)], Count[Values[res["Sec7"]], _?(#[[2]] &)]}];
Do[Module[{ks = Select[keys, degOf[#] == d &]},
   check["EXACT: degree " <> ToString[d] <> ": all " <> ToString[Length[ks]] <> " coefficients (" <>
     ToString[Count[ks, k_ /; res["J0"][k][[3]]]] <> " nonzero) = formula, for J0 and for the Sec. 7 J",
    AllTrue[refs, Function[ref, AllTrue[ks, res[ref][#][[2]] &]]]]], {d, 0, NDEG}];
check["EXACT: ALL " <> ToString[Length[keys]] <> " coefficients of degree <= " <> ToString[NDEG] <> " (" <>
   ToString[Count[Values[res["J0"]], _?(#[[3]] &)]] <> " nonzero) = formula, for J0 and for the Sec. 7 J",
  AllTrue[refs, Function[ref, AllTrue[Values[res[ref]], #[[2]] &]]]];
(* checker control: a perturbed datum must be detected *)
Module[{k = SelectFirst[Reverse[keys], j0Data[#] =!= 0 &]},
  check["checker control: datum " <> ToString[k] <> " perturbed by z^-2/7 is detected (both references)",
   AllTrue[refs, ! zeroQ[pred[k] - (refData[#][k] + z^-2/7)] &]]];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["6. The comparison in (h1, h4, x_a, x_m1) coordinates, row by row, by hold-out class"];

Jx[ref_, c_] := Jx[ref, c] = Sum[refData[ref][{c, e}] xa^e[[1]] xb^e[[2]] xab^e[[3]] xm^e[[4]], {e, exps}];
Jhp[ref_, c_] := Jhp[ref, c] = Expand[Jx[ref, c] /. {xb -> (H1 + H4)/(2 bcc), xab -> (H1 - H4)/(2 bcc)}];
JhD[ref_, c_, m_] := JhD[ref, c, m] = Module[{e = Jhp[ref, c]}, e = Coefficient[e, H1, m[[1]]]; e = Coefficient[e, H4, m[[2]]];
    e = Coefficient[e, xa, m[[3]]]; Coefficient[e, xm, m[[4]]] /. {H1 -> 0, H4 -> 0, xa -> 0, xm -> 0}];
(* rows: {label, row, m, class, prediction, data}; class: A (deg <= 4), B (deg 5,6 row 1 with p4 = 0: compared before
   in p3), C1 (row 1, p4 >= 1, deg 5,6: off-hyperplane periods), C2 (row 4 J_b - J_ab, PS argument on the
   hyperplane h4 = 0), C3 (row 4 J_b - J_ab, PS argument off the hyperplane) *)
rowsOf[ref_] := Flatten[Table[Module[{P = pv[m], Q = (-1)^m[[3]] pv[bSwap[m]], d = Total[m], cl1, cl4},
     cl1 = Which[d <= 4, "A", m[[2]] == 0, "B", True, "C1"];
     cl4 = Which[d <= 4, "A", m[[1]] == 0, "C2", True, "C3"];
     {{"[a]", 1, m, cl1, P[[1]], JhD[ref, "[a]", m]}, {"b+ab", 1, m, cl1, P[[2]], JhD[ref, "[b]", m] + JhD[ref, "[ab]", m]},
      {"[-1]", 1, m, cl1, P[[3]], JhD[ref, "[-1]", m]}, {"0", 1, m, cl1, P[[4]], JhD[ref, "0", m]},
      {"b-ab", 4, m, cl4, Q[[2]], JhD[ref, "[b]", m] - JhD[ref, "[ab]", m]}}] /. z -> 2/h, {m, allM}], 1];
rows = Association[Table[ref -> rowsOf[ref], {ref, refs}]];
rowsOK = Association[Table[ref -> Table[zeroQ[r[[5]] - r[[6]]], {r, rows[ref]}], {ref, refs}]];
check["both references give the same class labels", rows["J0"][[All, 1 ;; 4]] === rows["Sec7"][[All, 1 ;; 4]]];
Print["A: degree <= 4;  B: degree 5-6, row 1 on the hyperplane x_b = x_ab (h4 = 0), already compared in p3;"];
Print["C = C1 + C2 + C3: C1 row 1 with p4 >= 1;  C2 row 4 (J_b - J_ab), PS argument on h4 = 0;  C3 row 4, PS argument off h4 = 0"];
prow[{"class", "compared", "nz data", "exact J0", "exact Sec7"}];
Do[Module[{sel = Flatten[Position[rows["J0"][[All, 4]], Alternatives @@ cl[[2]]]]},
   prow[{cl[[1]], Length[sel], Count[rows["J0"][[sel, 6]], Except[0]], Count[rowsOK["J0"][[sel]], True],
     Count[rowsOK["Sec7"][[sel]], True]}]],
  {cl, {{"A", {"A"}}, {"B", {"B"}}, {"C1", {"C1"}}, {"C2", {"C2"}}, {"C3", {"C3"}}, {"C", {"C1", "C2", "C3"}}, {"all", {"A", "B", "C1", "C2", "C3"}}}}];
check["EXACT: all " <> ToString[Length[rows["J0"]]] <> " row-1 / row-4 comparisons in (h1,h4,xa,xm) coordinates, both references",
  And @@ rowsOK["J0"] && And @@ rowsOK["Sec7"]];
If[NDEG >= 5, Module[{sel = Flatten[Position[rows["J0"][[All, 4]], "C1" | "C2" | "C3"]]},
   check["HOLD-OUT (degree 5-6, not row-1 identities on h4 = 0): classes C1+C2+C3, " <> ToString[Length[sel]] <> " comparisons, " <>
     ToString[Count[rows["J0"][[sel, 6]], Except[0]]] <> " nonzero, both references",
    And @@ rowsOK["J0"][[sel]] && And @@ rowsOK["Sec7"][[sel]]];
   sel = Flatten[Position[rows["J0"][[All, 4]], "C1" | "C3"]];
   check["HOLD-OUT using periods off h4 = 0 (degree 5-" <> ToString[NDEG] <> "): classes C1+C3, " <>
     ToString[Length[sel]] <> " comparisons, " <> ToString[Count[rows["J0"][[sel, 6]], Except[0]]] <> " nonzero, both references",
    And @@ rowsOK["J0"][[sel]] && And @@ rowsOK["Sec7"][[sel]]]]];
(* x-space entries that depend on new pieces *)
newQ[c_, e_, strict_] := Module[{d = e[[2]] + e[[3]]}, Total[e] >= 5 && AnyTrue[Range[0, d], Function[p1,
      Module[{m = {p1, d - p1, e[[1]], e[[4]]}, x = bXcoef[p1, d - p1, e[[2]], e[[3]]]},
       x =!= 0 && Which[
         MemberQ[{"[a]", "[-1]", "0"}, c], m[[2]] >= 2 && bJh[c, m, bCtl0] =!= 0,
         True, (m[[2]] >= 2 && pv[m][[2]] =!= 0) || (pv[bSwap[m]][[2]] =!= 0 && (! strict || m[[1]] >= 2))]]]]];
If[NDEG >= 5, Module[{nw = Select[keys, newQ[#[[1]], #[[2]], False] &], nw2 = Select[keys, newQ[#[[1]], #[[2]], True] &]},
   Print["x-space entries (deg 5-", NDEG, ") receiving a nonzero contribution from a new piece (C1/C2/C3): ", Length[nw],
     " (nonzero data ", Count[nw, k_ /; j0Data[k] =!= 0], "); from new off-hyperplane periods (C1/C3): ", Length[nw2],
     " (nonzero data ", Count[nw2, k_ /; j0Data[k] =!= 0], ")"];
   check["EXACT on these x-space hold-out entries, both references",
    AllTrue[refs, Function[ref, AllTrue[nw, res[ref][#][[2]] &]]]]]];
Print["   [", tm[], " s]"];

(* ========================================================================== *)
section["7. Negative controls of the formula (each must produce mismatches)"];

Print["numerical test at h = -3/10 + i/5 with 50 digits; a mismatch is a difference > 10^-25"];
hv = -3/10 + I/5;
xRaw[c_, e_, ctl_] := Module[{d = e[[2]] + e[[3]]},
   Sum[Module[{x = bXcoef[p1, d - p1, e[[2]], e[[3]]]}, If[x === 0, 0, x bJh[c, {p1, d - p1, e[[1]], e[[4]]}, ctl]]], {p1, 0, d}]];
misQ[ref_, k_, ctl_] := Abs[(xRaw[k[[1]], k[[2]], ctl] - (refData[ref][k] /. z -> 2/h)) /. h -> N[hv, 50]] > 10^-25;
check["control harness: default controls give 0 numerical mismatches (both references)",
  AllTrue[refs, Function[ref, Count[keys, k_ /; misQ[ref, k, bCtl0]] == 0]]];
ctls = {{"inner region dropped", "inner" -> 0}, {"wrong branch phase (principal sheet for Pi_1)", "sheet" -> 1},
   {"one Ired term dropped (lowest v3 term)", "drop" -> 1}, {"reflection without x_a -> -x_a", "refl" -> 0},
   {"reflection with the inverse phase (Pi_1 = e^{+2 pi i h} Pi_4)", "rphase" -> 1}, {"wrong sign of s4 in R4", "sg4" -> -1},
   {"(C+1)^-n insertion dropped (outer)", "ins" -> 0}, {"R4 dropped in the inner region", "r4in" -> 0}};
Do[Module[{ctl = Append[bCtl0, cc[[2]]], mis, misD},
   mis = Association[Table[ref -> Select[keys, misQ[ref, #, ctl] &], {ref, refs}]];
   misD = Table[Count[mis["J0"], k_ /; Total[k[[2]]] == d], {d, 0, NDEG}];
   Print["   ", cc[[1]], ": mismatches ", Length[mis["J0"]], " of ", Length[keys], " vs J0, ", Length[mis["Sec7"]],
     " vs Sec. 7 J; by degree ", misD];
   check["control detected: " <> cc[[1]], Length[mis["J0"]] > 0 && Length[mis["Sec7"]] > 0];
   If[NDEG >= 5 && MemberQ[{"sg4", "ins", "r4in"}, cc[[2, 1]]],
    check["   ... and detected at degree 5-" <> ToString[NDEG] <> " (off-hyperplane hold-out)", Total[misD[[6 ;;]]] > 0]]],
  {cc, ctls}];
Print["   [", tm[], " s]"];

finish[];
