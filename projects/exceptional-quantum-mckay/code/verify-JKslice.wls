#!/usr/bin/env wolframscript
(* ::Package:: *)

(* ==========================================================================
   verify-JKslice.wls      THE LAST GAP OF SECTION 12:  G = 2 F_[a]  ON THE SLICE

   SETTING.  lambda = nu = 1, h = 2/z, varrho = rho = -h/2.  xi = mu + 1/mu, K_i = kappa_i + 1/kappa_i,
   kappa_i = zeta_i e^{<e_i,x>}, zeta = (-1, e^{-3 i pi/4}, e^{-i pi/4}, 1), so at the orbifold point
   K = (-2, -sqrt2, sqrt2, 2).  W = prod_i (xi - K_i)/(xi^2 - 4); in mirror coordinates (eq:Wy)
        W = xi^2 - 2 - y_a xi + y_{-1} + (y_b^2 + y_ab^2 - y_b y_ab xi)/(xi^2 - 4),
   whose polar part is t^2/(xi-2) - s^2/(xi+2) with t = (y_b - y_ab)/2, s = (y_b + y_ab)/2.
   Q = (xi^2-4)^2 W'(xi) is the quintic of critical points.  L_bullet = 2 log(W_bullet/W_bullet(0));
   F_c(z) = (Delta_0/Delta_c - 1)/z with (lem:gammadelta) Delta_0/Delta_c = GR_c :=
   Gamma(rho+f1) Gamma(rho+f2)/(rho Gamma(rho)^2), ages (1/2,1/2) for [-1], (1/4,3/4) for [a],[b],[ab].
   TWO STRIPS (h = 2/z).  The ENDPOINT periods Pi_j = int_{gamma_j} W^h dmu/mu, gamma_j = [0, kappa_j^{-1}]
   (j <= 4), gamma_5 = [0,1], converge for -1 < Re h < 0 (W vanishes at a moving endpoint) and are continued in
   h.  The THIMBLE integrals over the full steepest-descent contours C+ (mu > 0), C- (mu < 0), C0 (mu in i R)
   converge for every Re h < 0.  Every h used below lies in the strip its integral needs.

   WHAT THIS SCRIPT ESTABLISHES.  The input of thm:onereduce(iii) not supplied by thm:allorders is
   eq:onlygap, the two identities
        G := d_{y_a} A(0; z) = 2 F_[a](z)   and   H := d_{y_{-1}} A(0; z) = F_[-1](z)
   at a branch with (w_{-1}, w_a) = (1, 2).  They are established by TWO routes that share no input:
     route 1 (S7)  UNCONDITIONALLY through z^MM (default z^16): the slice transport recursion from the
                   structure constants ALONE (no period, no Gamma function).
     route 2 (S5)  at ALL z-orders UNDER THE ANALYTIC ASSUMPTION (AS) BELOW: on the xi = -2 thimble C-,
                   d_{y_a} log Pi_-(0) = (2/z) GR_[a] and d_{y_{-1}} log Pi_-(0) = (1/z) GR_[-1] exactly in h
                   (S5.2 Beta integrals, S5.3 quadrature); (AS)
                   identifies the Laplace amplitude of Pi_- with A; and the asymptotic expansion of GR_[a] at
                   rho = Infinity gives (2/z)(GR_[a] - 1) = 2 F_[a] (S5.0, lem:gammadelta).  Row 1 of
                   B = main_D.tex (5.81) (S6) evaluates the SAME thimble a second way (2 Pi_1 = C-, exactly);
                   it is a cross-check of route 2, not a third route.
   Route 2 never checks the identification at all orders: that is (AS)(b').  Route 1 checks its consequence
   through z^MM.

   (AS)  THE ANALYTIC ASSUMPTION USED, = assm:analytic of main.tex Section 12.  It is confined to one contour and
         to the slice directions: the corresponding statement on the xi = +-2 contours in the transverse
         directions is false (S8.3).  Let C- be the steepest-descent contour through the saddle xi = -2
         (mu in R_{<0}), restricted to the slice y_b = y_ab = 0 (tau_b = tau_ab = 0).  For (y_a, y_{-1}) in a
         neighbourhood of 0:
         (a') Pi_-(y) = int_{C-} W^{2/z} dmu/mu converges for Re h < 0 and may be differentiated twice under
              the integral sign in (y_a, y_{-1});
         (b') there is A_- in Q[[y]][[z]] such that, as z -> 0 with Re z < 0 (h -> -Infinity),
              Pi_-(y) = c(z) e^{L_-(y)/z} (A_-^{<N}(y;z) + O(z^N)) for every N, A_-^{<N} being the truncation of
              A_- below z^N, uniformly for y in that neighbourhood; and the expansion may be differentiated
              once in y.
         With (a'), the tangential certificate (S4) gives the closed 3x3 slice system for Pi_- (the restricted
         cor:pf; its conclusion is checked numerically at two off-origin slice points and two h in S5.6).  With
         (b'), A_- solves the slice transport system, so by the uniqueness of prop:lines(iii)/thm:compat(ii) it
         is the restriction of A for the branch (w_a, w_{-1}) = (2, 1).  (b') is the standard Laplace statement
         for a nondegenerate saddle with analytic parameter dependence (the saddle stays nondegenerate on
         |y_a| < 4, S3); it is NOT proved or checked here beyond z^MM.
         No other analytic input is needed: the [a],[b],[ab]-jets of the branch xi = 0 vanish by lem:signinv
         alone (S9; main.tex thm:onereduce(i) and cor:branch5); the [-1]-jets come from C- (S5.2) and
         lem:m1line.  With thm:onereduce(iii), which reduces the twenty 1-jets to G and H, thm:lastseries,
         thm:allorders and the algebraic reductions packaged in S9, route 2 gives thm:allorders(a) in all
         y-degrees, modulo (AS).
   Sections:
   (S0) the transcribed group/root/McKay data REPRODUCE KNOWN VALUES: the degree-0 algebra is the class
        algebra of 2D_4 = Q_8; WDVV holds; the degree-0 eikonal has exactly the five character vectors as
        solutions.  (Potentiality is automatic for the form eq:potform and is not a test of the transcription.)
   (S1) the slice {tau_b = tau_ab = 0} = {K_1 = -2, K_4 = 2} = {y_b = y_ab = 0} = {s = t = 0} (locally),
        in both charts; its tangent space is the (e_2,e_3) block, containing d/dtau_a and d/dtau_{-1}.
   (S2) prop:lines: the [b]- and [ab]-components of 1_g * 1_h, g,h in {[a],[-1]}, vanish identically on
        the slice (symbolically); the restricted 3x3 algebra is associative and semisimple with characters
        (w_{-1}, w_a) = (1,2), (1,-2), (-1,0).
   (S3) rmk:transverse: three distinct nondegenerate saddles on |y_a| < 4 (by discriminant); lem:cluster
        off the slice as the control.
   (S4) eq:pfcert holds exactly over Q(kappa_1..kappa_4, mu, z) and RESTRICTS exactly to the slice; the
        pole obstruction at mu = +-1 lives only in the transverse directions e_1, e_4.
   (S5) prop:master on all three contours at y = 0, exactly (S5.2) and by direct quadrature (S5.3); the scope of
        eq:master on xi = +-2 (S5.5); the C- thimble satisfies the closed 3x3 slice system (S5.6).
   (S6) B (5.81) is invertible; q-table; gamma_1 is half the xi = -2 thimble (genuine mu-quadratures).
   (S7) route 1: the slice transport recursion, d_a A(0;z) = 2 F_[a] and d_{-1} A(0;z) = F_[-1] through z^MM;
        branches (-2,1) and (0,-1) as cross-checks; the S0 and S7 transcriptions agree.
   (S8) the transverse behaviour: on xi = +-2 the real contour integral has an increment 2^h I(h) |theta|
        (not differentiable); its two one-sided derivatives are the two cluster characters, and row 5 of B is
        one of them; the non-pinching direction is regular; on xi = 0 no |theta| term.
   (S9) the algebraic reductions after G: lem:signinv (exactly four of sixteen sign patterns), prop:triality(ii)
        (the six permutations of [a],[b],[ab] are symmetries of C), prop:triality(iii) (orbit sizes
        1,1,3,3,3,3,6), the sign bookkeeping of thm:onereduce(ii), and the vanishing branch-5 jets.

   RELATION TO main.tex SECTION 12 (each statement backed by checks below):
     * assm:analytic is (AS) above.  The corresponding statement on the xi = +-2 contours is false in the
       pinching transverse direction: there the real contour integral is Pi(0) + 2^h I(h)|theta| + O(theta^2),
       not differentiable, while differentiation under the integral sign gives 0 (S8.2, S8.3).  cor:pf is
       stated for index pairs whose T_i, T_j have no pole on the contour.
     * prop:master on the xi = +-2 contours: the [a],[-1] entries hold (S5.2).  Transversally, the derivative
       along the non-pinching direction exists and is 0; along the pinching direction only the two ONE-SIDED
       derivatives exist, and they are the two cluster characters (w^(3), w^(4) on xi = +2); row 5 of B is one
       of them (S8.2b).  So eq:master holds there for the two analytic continuations through the pinch, not for
       the real contour integral, whose naive value 0 is their average (rmk:onesided).  On xi = 0 it holds in
       all four directions.
     * rmk:pfstructure: eq:pfcert restricts to s = t = 0 (S4).  What fails is the contour argument, and only
       transversally: Psi_44 has a simple pole at the saddle mu = +1, which D turns into the double pole of
       2z d_{u_4} l_4 -- one obstruction.  On the tangent (e_2,e_3) block all terms are regular.
     * prop:lines, thm:onereduce, thm:lastseries: the closed 3x3 system (and S7) lives on the two-dimensional
       SLICE (tau_a, tau_{-1}).
     * rmk:transverse counts three saddles: in the mu-chart the third is a pair mu_*, 1/mu_* (S3).
     * rmk:verification7: lem:signinv, prop:triality(iii), the S_3-equivariance of C in prop:triality(ii) and
       the sign bookkeeping of thm:onereduce(ii) are packaged in S9; N = 2O and the equivariance of the mirror
       map and of prop:isum are not.

   INPUT.   The script reads no file except itself (to print its own MD5, for provenance).
   OUTPUT.  PASS/FAIL per check; exit code 0 iff every check passes (2 on bad arguments).  No file is
            written.  The last check FAILS if any Mathematica message was displayed during the run.
            Quiet[] is used only on NIntegrate::slwcon/eincr/ncvb, and only for quadratures whose exact value is
            0 (odd integrands: C0's [a]-integral in S5.3, the odd control of S6.2); their values are tested
            against a bound.  Every other quadrature runs unsilenced, so a failure to reach its PrecisionGoal
            would emit a message that the final check catches.  "Evaluated to a number" checks (goodNum) test
            only that a quadrature returned a number at its working precision; ACCURACY is tested only by the
            comparisons with exact values.
   USAGE.   wolframscript -file verify-JKslice.wls [MM] [NH] [PR]
            MM = 16  top z-order of the slice transport recursion of S7 (4 <= MM <= 24);
            NH = 6   number of h values taken from each of the two h-lists of S5.3 and S6 (1 <= NH <= 6);
            PR = 50  working precision of the S5.3 contour quadratures (50 <= PR <= 100).
            The check count and the runtime of a run are printed at its end; the cited log (final-slice.log) prints
            this file's MD5 on its fourth line, so the log can be matched to the exact bytes it was produced by.
            Most of the time is S7 (the MM-independent degree-4 transcription check, then the MM-dependent slice
            expansion) and the quadratures of S5.3, S5.6, S6 and S8.

   TRANSCRIBED DATA (copied, with the source cited at each copy, and then CHECKED against known values):
     S0  chi, dims, clSize, nG, cent, nodeChar, marks, posRoots, Cart: verify-JKpullback.wls l. 45-53;
         Amat: verify-JKallB.wls l. 117; mbeta, pairCB: verify-JKpullback.wls l. 115-116 (eq:cres is
         l. 117-121 there); M, eta of eq:Mdict: verify-JKpullback.wls l. 106-113.
     S3  QstY: verify-JKallB.wls l. 795 (ttY, ssY renamed tt, ss).
     S4  Qres, Fbeta: verify-JKallB.wls l. 174-175; Pv, dLe: l. 185, 193; Rer, RerCF: l. 217-219.
     S6  Bx = main_D.tex (5.81): verify-BetaSum.wls l. 126-147 (identical up to white space and the
         renaming h -> hh, zz -> zw).
     S7  chiMainD, clSizeD, chiQD, dimRep, GmD, CmatD, posRootsD: verify-JKallB.wls l. 566-571;
         Dmat = eq:BG_D4 as printed at verify-JKallB.wls l. 584-585, with h8 of l. 581 (iQ8 = I).
     The S0 and S7 transcriptions are independent; S7.1 checks that they give the same structure
     constants (degree-0 and degree-1 tau-jets, all 64 entries).

   PROVENANCE: assembled from two independently written parts (S0-S4 and S5-S8), then audited for vacuous
   checks; G from S7 agrees coefficient by coefficient with an independently written second implementation.
   ========================================================================== *)

$HistoryLength = 0;
$MaxExtraPrecision = 2000;
T0 = AbsoluteTime[];
fmt[t_] := ToString[NumberForm[N[t], {10, 1}]];
tm[] := fmt[AbsoluteTime[] - T0];
nPass = 0; nFail = 0; failedList = {};
check[msg_, val_] := Module[{ok = TrueQ[val]},
   If[ok, nPass++, nFail++; AppendTo[failedList, msg]]; Print[If[ok, "PASS  ", "FAIL  "], msg]; ok];
(* Numbers in messages: never ScientificForm/NumberForm boxes inside a StringJoin (they garble the log and
   can break the boolean).  numR prints a real as  d.ddde<exp>  built from integers only.            *)
numR[r_] := Module[{a = Abs[r], e, m, s},
   If[a == 0, If[Precision[r] === Infinity || MachineNumberQ[r], "0",
      "0 (to accuracy 1e-" <> ToString[Round[Accuracy[r]]] <> ")"],
    e = Floor[Log10[a]]; m = Round[1000 a/10^e];
    If[m >= 10000, m = Round[m/10]; e = e + 1];
    s = IntegerString[m];
    If[r < 0, "-", ""] <> StringTake[s, 1] <> "." <> StringDrop[s, 1] <> If[e == 0, "", "e" <> ToString[e]]]];
num[x_] := Module[{v = If[Precision[x] === Infinity, N[x, 30], x]},
   Which[! NumericQ[v], "non-numeric " <> ToString[x, InputForm],
    Head[v] === Complex, "(" <> numR[Re[v]] <> If[Im[v] < 0, " - ", " + "] <> numR[Abs[Im[v]]] <> " I)",
    True, numR[v]]];
info[msg_, val_] := Print["      ", msg, " = ", InputForm[val]];
note[msg_] := Print["      ", msg];
istr[e_] := ToString[e, InputForm];
zeroQ[e_] := Module[{t = Together[e]}, TrueQ[t === 0] || TrueQ[Expand[Numerator[t]] === 0]];
(* a numerical result is evidence only if it is actually a number of the expected precision *)
goodNum[x_, p_] := NumericQ[x] && FreeQ[x, NIntegrate | Integrate | Indeterminate | DirectedInfinity] &&
   Precision[x] >= p;
timings = {};
SetAttributes[timed, HoldRest];
timed[label_, expr_] := Module[{t, r}, {t, r} = AbsoluteTiming[expr];
   AppendTo[timings, label -> t]; Print["      [", label, ": ", fmt[t], " s]"]; r];
secLog = {}; secCur = "";
section[s_] := (If[secCur =!= "", AppendTo[secLog, {secCur, nPass, nFail}]]; secCur = s;
   Print[""]; Print["=== ", s, "   [", tm[], " s]"]);
arg[i_, def_] := If[Length[$ScriptCommandLine] > i, ToExpression[$ScriptCommandLine[[i + 1]]], def];

(* ---- message counter: every DISPLAYED message is recorded (Quiet[]ed or Off messages are not) ---- *)
$msgLog = {};
Internal`AddHandler["Message",
  Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm]]]]]];

MM = arg[1, 16]; NH = arg[2, 6]; PR = arg[3, 50];
If[! (IntegerQ[MM] && 4 <= MM <= 24 && IntegerQ[NH] && 1 <= NH <= 6 && IntegerQ[PR] && 50 <= PR <= 100),
  Print["usage: verify-JKslice.wls [4<=MM<=24] [1<=NH<=6] [50<=PR<=100]"]; Exit[2]];
(* the two h-lists.  All have -1 < Re h < 0, the strip of the endpoint periods (the thimbles of S5.3 need only
   Re h < 0).
   hvsQ (contour quadratures, S5.3): Re h <= -3/10, so the tails e^{2 Re h |v|} are resolved.
   hvsB (B = (5.81), S6): avoid the half-integers -- h = -1/2 is a POLE of B (factor 1/(1 + e^{4 i pi nz})). *)
hvsQ = Take[{-1/3, -1/2, -4/5, -2/5 + I/10, -7/10 - I/4, -3/10 + I/5}, NH];
hvsB = Take[{-3/10 + I/5, -1/5 - 3 I/10, -9/20 + 7 I/20, -1/3, -4/5, -1/10 - I/8}, NH];

Print["verify-JKslice.wls: G = 2 F_[a] on the slice tau_b = tau_ab = 0 (the last gap of Section 12)"];
Print["  MM = ", MM, " (z-order of S7), NH = ", NH, " (h values per list), PR = ", PR, " (S5.3 precision)"];
Print["  ", $Version, "   ", DateString[]];
Print["  script ", FileNameTake[$InputFileName], "   MD5 ", IntegerString[FileHash[$InputFileName, "MD5"], 16, 32]];

verifyJKslice::probe = "deliberate message, issued once to show that the message counter works (not an error)";
Quiet[Message[verifyJKslice::probe]]; nMsgQuiet = Length[$msgLog];
Message[verifyJKslice::probe]; nMsgShown = Length[$msgLog];
check["NON-VACUITY of the final no-message check: the counter ignores a Quiet[]ed message (count " <>
   ToString[nMsgQuiet] <> ") and records a displayed one (count " <> ToString[nMsgShown] <> ")",
  nMsgQuiet === 0 && nMsgShown === 1];
$msgLog = {};

(* ============================================================================================
   S0.  TRANSCRIBED DATA, AND THE CHECK THAT THE COPY REPRODUCES KNOWN VALUES
   ============================================================================================ *)
section["S0.  transcribed group / root / McKay data, and its validation"];

(* ---- verify-JKpullback.wls l. 45-53 (verbatim up to white space) ---- *)
chi = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1},
       {1, 1, -1, -1, 1}, {2, -2, 0, 0, 0}};   (* rows chi1..chi5; cols gamma0..gamma4 = 1,-1,+-a,+-b,+-ab *)
dims = chi[[All, 1]]; clSize = {1, 1, 2, 2, 2}; nG = 8; cent = nG/clSize;
nodeChar = {5, 2, 3, 4}; marks = {2, 1, 1, 1};
posRoots = {{1, 0, 0, 0}, {0, 1, 0, 0}, {0, 0, 1, 0}, {0, 0, 0, 1},
            {1, 1, 0, 0}, {1, 0, 1, 0}, {1, 0, 0, 1},
            {1, 1, 1, 0}, {1, 1, 0, 1}, {1, 0, 1, 1},
            {1, 1, 1, 1}, {2, 1, 1, 1}};
Cart = {{2, -1, -1, -1}, {-1, 2, 0, 0}, {-1, 0, 2, 0}, {-1, 0, 0, 2}};   (* D4, central node first *)
(* ---- verify-JKallB.wls l. 117 (verbatim) ---- *)
Amat = {{0, 1, -1, 0}, {1, -1, 0, 0}, {0, 0, 1, -1}, {0, 0, 1, 1}};      (* Amat[[a,i]] = <e_i, alpha_a> *)
(* ---- verify-JKpullback.wls l. 115-116 (verbatim) ---- *)
mbeta[b_] := Sum[b[[k]] marks[[k]], {k, 4}];
pairCB[b_, l_] := Sum[b[[k]] Cart[[k, l]], {k, 4}];
betaE[b_] := b . Amat;                                                   (* verify-JKallB.wls l. 118 *)

check["alpha_1 = e2-e3 (central), alpha_2 = e1-e2, alpha_3 = e3-e4, alpha_4 = e3+e4: Gram = C (D4), " <>
   "and the 12 positive roots in the e-basis are exactly {e_p +- e_q, p < q}",
  Amat . Transpose[Amat] === Cart &&
   Sort[betaE /@ posRoots] === Sort[Join[
      Flatten[Table[UnitVector[4, p] - UnitVector[4, q], {p, 3}, {q, p + 1, 4}], 1],
      Flatten[Table[UnitVector[4, p] + UnitVector[4, q], {p, 3}, {q, p + 1, 4}], 1]]]];
check["character table orthogonal, sum_a d_a^2 = |G| = 8",
  Table[Sum[clSize[[j]] chi[[a, j]] chi[[b, j]], {j, 5}], {a, 5}, {b, 5}] === nG IdentityMatrix[5] &&
   Total[dims^2] === nG];
check["McKay (lem:mckaydict(i)): sum_j |gamma_j|(2 - chi_V(gamma_j)) chi_k chi_m = |G| C_km",
  Table[Sum[clSize[[j]] (2 - chi[[5, j]]) chi[[nodeChar[[k]], j]] chi[[nodeChar[[m]], j]], {j, 5}],
     {k, 4}, {m, 4}] === nG Cart];

(* ---- eq:Mdict, verify-JKpullback.wls l. 106-113, with the tau order ([-1],[a],[b],[ab]) ---- *)
sQ = {2, Sqrt[2], Sqrt[2], Sqrt[2]};                (* s_j = sqrt(2 - chi_V(gamma_j)), j = 1..4 *)
Mmat = Table[I sQ[[j]] chi[[nodeChar[[k]], j + 1]], {j, 4}, {k, 4}];
etaTw = DiagonalMatrix[{1/8, 1/4, 1/4, 1/4}];       (* eta_jj = 1/cent_j = |gamma_j|/|G| *)
Minv = Inverse[Mmat];
check["eq:Mdict: M_{jk} = i s_j chi_k(gamma_j) is invertible and M^T eta M = -C (lem:mckaydict(iii))",
  Det[Mmat] =!= 0 && Simplify[Transpose[Mmat] . etaTw . Mmat + Cart] === ConstantArray[0, {4, 4}]];

(* lambda_beta := i * ((C beta) . M^{-1}), so that   Q^res_beta = e^{i(lambda_beta . tau + pi m_beta/4)}
   and   (1+Q^res)/(1-Q^res) = i cot(theta_beta/2),  theta_beta = lambda_beta.tau + pi m_beta/4.     *)
lamOf[b_] := Simplify[I (Table[pairCB[b, l], {l, 4}] . Minv)];
lamAll = lamOf /@ posRoots;
check["lambda_beta = i (C beta) M^{-1} is REAL, with lambda_{beta,[-1]} rational and " <>
   "lambda_{beta,[a]}, lambda_{beta,[b]}, lambda_{beta,[ab]} in sqrt2 Q (12 x 4 entries)",
  And @@ Flatten[Table[{FreeQ[lamAll[[r, 1]], I | Complex] && Element[lamAll[[r, 1]], Rationals],
      And @@ Table[Element[Simplify[lamAll[[r, c]]/Sqrt[2]], Rationals], {c, 2, 4}]},
     {r, Length[posRoots]}]]];
Print["      m_beta over the 12 positive roots: ", istr[mbeta /@ posRoots]];
Print["      lambda_beta (rows = roots, cols = ([-1],[a],[b],[ab])):"];
Do[Print["        ", istr[betaE[posRoots[[r]]]], "  m = ", mbeta[posRoots[[r]]], "   ",
   istr[Simplify[lamAll[[r]]]]], {r, Length[posRoots]}];

tauv = {tm1, ta, tb, tab};                          (* tau_[-1], tau_[a], tau_[b], tau_[ab] *)
theta[r_] := lamAll[[r]] . tauv + Pi mbeta[posRoots[[r]]]/4;
(* eq:potform: the LOWERED structure constants transported to tau *)
Clow[g_, h_, k_] := Sum[lamAll[[r, g]] lamAll[[r, h]] lamAll[[r, k]] Cot[theta[r]/2],
   {r, Length[posRoots]}];
etaInvD = {8, 4, 4, 4};
Cup[g_, h_, k_] := etaInvD[[k]] Clow[g, h, k];      (* C^{tau,k}_{gh} *)
C0mat = 8 etaTw;                                    (* C^{tau,0}_{gh} *)
note["C^0_gh = 8 eta_tau = diag(1,2,2,2) in the order ([-1],[a],[b],[ab]); validated against the Q_8 class algebra below."];

(* ---- validation 1: the degree-0 algebra is the class algebra of 2D_4 = Q_8 ---- *)
qt = {{{1, 1}, {1, 2}, {1, 3}, {1, 4}}, {{1, 2}, {-1, 1}, {1, 4}, {-1, 3}},
      {{1, 3}, {-1, 4}, {-1, 1}, {1, 2}}, {{1, 4}, {1, 3}, {-1, 2}, {-1, 1}}};
qmul[{s1_, u1_}, {s2_, u2_}] := Module[{p = qt[[u1, u2]]}, {s1 s2 p[[1]], p[[2]]}];
clsQ = {{{1, 1}}, {{-1, 1}}, {{1, 2}, {-1, 2}}, {{1, 3}, {-1, 3}}, {{1, 4}, {-1, 4}}};
repQ = First /@ clsQ;
aClass[g_, h_, m_] := Count[Flatten[Outer[qmul, clsQ[[g]], clsQ[[h]], 1], 1], repQ[[m]]];
check["Q_8 multiplication table: associative, |G| = 8, five classes of sizes (1,1,2,2,2)",
  And @@ Flatten[Table[qmul[qmul[x, y], z3] === qmul[x, qmul[y, z3]],
      {x, Flatten[clsQ, 1]}, {y, Flatten[clsQ, 1]}, {z3, Flatten[clsQ, 1]}]] &&
   Length[Flatten[clsQ, 1]] === 8 && Length /@ clsQ === clSize];
Cup0 = Table[RootReduce[Cup[g, h, k] /. Thread[tauv -> 0]], {g, 4}, {h, 4}, {k, 4}];
classTab = Table[aClass[g + 1, h + 1, k + 1], {g, 4}, {h, 4}, {k, 4}];
class0Tab = Table[aClass[g + 1, h + 1, 1], {g, 4}, {h, 4}];
check["VALIDATION: the transported degree-0 product IS the class algebra of Q_8: " <>
   "C^k_gh(0) = #{(x,y) in gamma_g x gamma_h : x y = z_k} for all 64 twisted entries and all 16 " <>
   "unit entries",
  Cup0 === classTab && C0mat === class0Tab];
Print["      C^k_gh(0), k = [-1],[a],[b],[ab] (rows/cols = ([-1],[a],[b],[ab])):"];
Do[Print["        k = ", k, ": ", istr[Cup0[[All, All, k]]]], {k, 4}];
check["non-vacuity: the degree-0 twisted table is not zero and not diagonal",
  Cup0 =!= ConstantArray[0, {4, 4, 4}] && Count[Flatten[Cup0], _?(# =!= 0 &)] > 4];

(* ---- validation 2: the five character vectors solve the degree-0 eikonal ---- *)
wOf[al_] := Table[clSize[[j + 1]] chi[[al, j + 1]]/dims[[al]], {j, 4}];
wAll = wOf /@ Range[5];
check["w^(alpha) in the order ([-1],[a],[b],[ab]) are (1,2,2,2), (1,2,-2,-2), (1,-2,2,-2), " <>
   "(1,-2,-2,2), (-1,0,0,0), as in eq:wlist",
  wAll === {{1, 2, 2, 2}, {1, 2, -2, -2}, {1, -2, 2, -2}, {1, -2, -2, 2}, {-1, 0, 0, 0}}];
eik0[uu_] := Flatten[Table[uu[[g]] uu[[h]] - C0mat[[g, h]] - Sum[Cup0[[g, h, k]] uu[[k]], {k, 4}],
    {g, 4}, {h, g, 4}]];
sol0 = Solve[Thread[eik0[{U1, U2, U3, U4}] == 0], {U1, U2, U3, U4}];
check["VALIDATION (lem:jet0): the degree-0 eikonal (10 quadrics, 4 unknowns) has EXACTLY FIVE " <>
   "solutions and they are the five character vectors",
  Length[sol0] === 5 && Sort[{U1, U2, U3, U4} /. sol0] === Sort[wAll]];
check["CONTROL: w^(1) + (1,0,0,0) is NOT a solution of the degree-0 eikonal",
  eik0[wAll[[1]] + {1, 0, 0, 0}] =!= ConstantArray[0, 10]];

(* ---- validation 3: WDVV (potentiality is structural) ---- *)
note["POTENTIALITY (prop:hypotheses(i)) is AUTOMATIC for the form eq:potform used here: C_ghk = sum_beta lam_g lam_h"];
note["lam_k cot(theta_beta/2) is totally symmetric and d_l C_ghk = -(1/2) sum_beta lam_l lam_g lam_h lam_k csc^2 is"];
note["symmetric for ANY lam and m.  It is therefore not checked: it cannot test the transcription.  The transcription"];
note["is tested by the class algebra and the eikonal above and by WDVV below."];
fullTab[Cn_] := Table[Which[g <= 4 && h <= 4 && k <= 4, Cn[[g, h, k]],
    g == 5, If[h === k, 1, 0], h == 5, If[g === k, 1, 0],
    k == 5, C0mat[[g, h]], True, 0], {g, 5}, {h, 5}, {k, 5}];
wdvvRes[Cn_] := Module[{CF = fullTab[Cn]},
   Flatten[Table[Sum[CF[[g, h, m]] CF[[m, k, d]], {m, 5}] - Sum[CF[[h, k, m]] CF[[g, m, d]], {m, 5}],
     {g, 4}, {h, 4}, {k, 4}, {d, 5}]]];
nonTriv0 = Count[Flatten[Table[Sum[fullTab[Cup0][[g, h, m]] fullTab[Cup0][[m, k, d]], {m, 5}],
     {g, 4}, {h, 4}, {k, 4}, {d, 5}]], _?(# =!= 0 &)];
nViol0 = Count[wdvvRes[Cup0], Except[0]];
check["VALIDATION (prop:hypotheses(ii), WDVV/associativity) EXACTLY at tau = 0: 320 quadruples, " <>
   ToString[nViol0] <> " violations, " <> ToString[nonTriv0] <> " with a nonzero side",
  nViol0 === 0 && nonTriv0 > 50];
numSub[vals_] := Thread[tauv -> SetPrecision[vals, 60]];
wdvvPts = {{1/5, 2/7, -1/3, 3/11}, {-2/9, 1/4, 3/7, -1/6}};
wdvvNum = Table[Module[{Cn = Table[Cup[g, h, k] /. numSub[pt], {g, 4}, {h, 4}, {k, 4}]},
    {Max[Abs[wdvvRes[Cn]]], Max[Abs[Flatten[Cn]]]}], {pt, wdvvPts}];
check["VALIDATION (WDVV) at two generic points of the FULL four-dimensional tau-space, 60 digits: " <>
   "max residual " <> num[Max[wdvvNum[[All, 1]]]] <> " against max |C| " <>
   num[Min[wdvvNum[[All, 2]]]],
  Max[wdvvNum[[All, 1]]] < 10^-40 && Min[wdvvNum[[All, 2]]] > 1/10];
check["CONTROL: reversing the sign of C^0_ab BREAKS WDVV at tau = 0 (this is what fixes the reading " <>
   "of eq:BGthm1 in rmk:QDEsigns)",
  Module[{CF = fullTab[Cup0]},
   CF = ReplacePart[CF, Flatten[Table[{g, h, 5} -> -C0mat[[g, h]], {g, 4}, {h, 4}], 1]];
   Flatten[Table[Sum[CF[[g, h, m]] CF[[m, k, d]], {m, 5}] - Sum[CF[[h, k, m]] CF[[g, m, d]], {m, 5}],
      {g, 4}, {h, 4}, {k, 4}, {d, 5}]] =!= ConstantArray[0, 320]]];
Cup1 = Table[RootReduce[D[Cup[g, h, k], tauv[[l]]] /. Thread[tauv -> 0]], {l, 4}, {g, 4}, {h, 4}, {k, 4}];
check["VALIDATION: the degree-0 and degree-1 tau-jets of C^k_gh are RATIONAL -- no sqrt2, no zeta_8 " <>
   "(the CRC prediction), although the individual root contributions are not",
  AllTrue[Flatten[Cup0], Element[#, Rationals] &] &&
   AllTrue[Flatten[Cup1], Element[#, Rationals] &] &&
   ! AllTrue[Flatten[Simplify[lamAll]], Element[#, Rationals] &]];

(* ============================================================================================
   S1.  THE SLICE, IN BOTH CHARTS
   ============================================================================================ *)
section["S1.  the slice {tau_b = tau_ab = 0} in both charts"];

(* u_i = <e_i, x> and tau = M x, so u = A^T M^{-1} tau *)
uOfTau = Simplify[Transpose[Amat] . (Minv . tauv)];
Print["      u_i = <e_i,x> in terms of tau ([-1],[a],[b],[ab]):"];
Do[Print["        u_", i, " = ", istr[Simplify[uOfTau[[i]]]]], {i, 4}];
check["u_1 = i (tau_b + tau_ab)/(2 sqrt2) and u_4 = i (tau_b - tau_ab)/(2 sqrt2): both depend ONLY " <>
   "on (tau_b, tau_ab), which is the proof of lem:mirrorA's u_1, u_4 (the lemma's real angles are " <>
   "-i times these)",
  Simplify[uOfTau[[1]] - I (tb + tab)/(2 Sqrt[2])] === 0 &&
   Simplify[uOfTau[[4]] - I (tb - tab)/(2 Sqrt[2])] === 0];
check["u_2 = i (tau_a/(2 sqrt2) + tau_{-1}/4) and u_3 = i (tau_a/(2 sqrt2) - tau_{-1}/4): both " <>
   "depend ONLY on (tau_a, tau_{-1})",
  Simplify[uOfTau[[2]] - I (ta/(2 Sqrt[2]) + tm1/4)] === 0 &&
   Simplify[uOfTau[[3]] - I (ta/(2 Sqrt[2]) - tm1/4)] === 0];

zetaV = {-1, Exp[-3 I Pi/4], Exp[-I Pi/4], 1};
kapOf[uu_] := Table[zetaV[[i]] Exp[uu[[i]]], {i, 4}];
KOf[uu_] := Module[{k = kapOf[uu]}, Table[Simplify[k[[i]] + 1/k[[i]]], {i, 4}]];
Ktau = Simplify[KOf[uOfTau], {ta, tb, tab, tm1} \[Element] Reals];
check["lem:mirrorA VERBATIM: K_1 = -2 cos u_1, K_4 = 2 cos u_4, K_2 = 2 cos theta_2, " <>
   "K_3 = 2 cos theta_3 with u_1 = (tau_b+tau_ab)/(2 sqrt2), u_4 = (tau_b-tau_ab)/(2 sqrt2), " <>
   "theta_2 = 3pi/4 - tau_a/(2 sqrt2) - tau_{-1}/4, theta_3 = pi/4 - tau_a/(2 sqrt2) + tau_{-1}/4",
  Simplify[Ktau - {-2 Cos[(tb + tab)/(2 Sqrt[2])], 2 Cos[3 Pi/4 - ta/(2 Sqrt[2]) - tm1/4],
      2 Cos[Pi/4 - ta/(2 Sqrt[2]) + tm1/4], 2 Cos[(tb - tab)/(2 Sqrt[2])]}] === {0, 0, 0, 0}];
check["K(0) = (-2, -sqrt2, sqrt2, 2) at the orbifold point",
  Simplify[(Ktau /. Thread[tauv -> 0]) - {-2, -Sqrt[2], Sqrt[2], 2}] === {0, 0, 0, 0}];

(* the five descriptions of the slice *)
Kg = {KA, KB, KC, KD};
omPg = Product[2 - Kg[[i]], {i, 4}]/4;
omMg = -Product[2 + Kg[[i]], {i, 4}]/4;
Ng = Product[xi - Kg[[i]], {i, 4}];
Wg = Ng/(xi^2 - 4);
eg = Table[SymmetricPolynomial[m, Kg], {m, 4}];
check["eq:ycoords / eq:Wy: with y_a = e_1, y_{-1} = e_2+6, y_b^2+y_ab^2 = 2(om_+ - om_-), " <>
   "y_b y_ab = -(om_+ + om_-), one has W = xi^2-2-y_a xi+y_{-1} + (y_b^2+y_ab^2-y_b y_ab xi)/(xi^2-4), " <>
   "identically in K_1..K_4, xi",
  zeroQ[Wg - (xi^2 - 2 - eg[[1]] xi + (eg[[2]] + 6) +
     (2 (omPg - omMg) + (omPg + omMg) xi)/(xi^2 - 4))]];
check["eq:Wtt: with t^2 = om_+ and s^2 = -om_-, the polar part is t^2/(xi-2) - s^2/(xi+2)",
  zeroQ[(2 (omPg - omMg) + (omPg + omMg) xi)/(xi^2 - 4) - (omPg/(xi - 2) + omMg/(xi + 2))]];

sliceK = {KA -> -2, KD -> 2};
check["SLICE, chain of equalities (1): {tau_b = tau_ab = 0} = {u_1 = u_4 = 0} = {K_1 = -2, K_4 = +2}; " <>
   "the first because (u_1,u_4) is an INVERTIBLE linear function of (tau_b,tau_ab) alone (det = " <>
   istr[Simplify[Det[Table[Coefficient[Simplify[uOfTau[[i]]], v], {i, {1, 4}}, {v, {tb, tab}}]]]] <>
   "), the second because K_1 = -2 cos u_1, K_4 = 2 cos u_4 are critical at u = 0 with nonzero " <>
   "second derivative, so u = 0 is the only local solution of K_1 = -2, K_4 = +2",
  Simplify[Det[Table[Coefficient[Simplify[uOfTau[[i]]], v], {i, {1, 4}}, {v, {tb, tab}}]]] =!= 0 &&
   Simplify[(Ktau /. {tb -> 0, tab -> 0})[[{1, 4}]] - {-2, 2}] === {0, 0} &&
   (D[-2 Cos[qq], {qq, 2}] /. qq -> 0) === 2 && (D[2 Cos[qq], {qq, 2}] /. qq -> 0) === -2];
omCof = {Cancel[omPg/(2 - KD)], Cancel[omMg/(2 + KA)]};
K0v = Simplify[Ktau /. Thread[tauv -> 0]];
omCof0 = Simplify[omCof /. Thread[Kg -> K0v]];
check["SLICE, chain of equalities (2), BOTH directions, locally at the orbifold point: om_+ = (2-K_4) U_+ and " <>
   "om_- = (2+K_1) U_- with polynomial cofactors U_+ = (2-K_1)(2-K_2)(2-K_3)/4, U_- = -(2+K_2)(2+K_3)(2+K_4)/4, whose " <>
   "values at K(0) of S1 are " <> istr[omCof0] <> " (units), so {K_1 = -2, K_4 = +2} = {om_+ = om_- = 0} near the " <>
   "orbifold point; and since y_b^2+y_ab^2 = 2(om_+ - om_-), y_b y_ab = -(om_+ + om_-), the system y_b^2+y_ab^2 = " <>
   "y_b y_ab = 0 has ONLY the solution y_b = y_ab = 0: {om_+ = om_- = 0} = {y_b = y_ab = 0} = {s = t = 0}",
  PolynomialQ[omCof[[1]], Kg] && PolynomialQ[omCof[[2]], Kg] &&
   zeroQ[omCof[[1]] (2 - KD) - omPg] && zeroQ[omCof[[2]] (2 + KA) - omMg] &&
   FreeQ[omCof0, 0] && Length[omCof0] === 2 &&
   Union[{yb, yab} /. Solve[{yb^2 + yab^2 == 0, yb yab == 0}, {yb, yab}]] === {{0, 0}}];
check["CONTROL: with om_+ = 0 but om_- = -1 (only the xi = +2 cluster unsplit) the same system has NONZERO solutions " <>
   "(y_b, y_ab) = +-(1,1)",
  Union[{yb, yab} /. Solve[{yb^2 + yab^2 == 2 (0 - (-1)), yb yab == -(0 + (-1))}, {yb, yab}]] === {{-1, -1}, {1, 1}}];
check["SLICE: on it (xi^2-4) CANCELS and W = (xi-K_2)(xi-K_3) = xi^2 - y_a xi + (y_{-1} - 2), " <>
   "i.e. y_a = K_2 + K_3 and y_{-1} = K_2 K_3 + 2",
  zeroQ[Together[(Ng /. sliceK)/(xi^2 - 4)] - (xi - KB) (xi - KC)] &&
   zeroQ[(xi - KB) (xi - KC) - (xi^2 - (eg[[1]] /. sliceK) xi + ((eg[[2]] + 6) /. sliceK) - 2)] &&
   Simplify[(eg[[1]] /. sliceK) - (KB + KC)] === 0 &&
   Simplify[((eg[[2]] + 6) /. sliceK) - (KB KC + 2)] === 0];
check["SLICE in tau: y_a = K_2+K_3 = varsigma S_a and y_{-1} = K_2K_3+2 = 2 sin(tau_{-1}/2) + S_a^2/2, " <>
   "the lem:mirrorA formulas with S_b = S_ab = 0",
  Module[{K2 = Ktau[[2]] /. {tb -> 0, tab -> 0}, K3 = Ktau[[3]] /. {tb -> 0, tab -> 0},
     Sa = 2 Sqrt[2] Sin[ta/(2 Sqrt[2])], vs = Cos[tm1/4] + Sin[tm1/4]},
   Simplify[K2 + K3 - vs Sa] === 0 && Simplify[K2 K3 + 2 - (2 Sin[tm1/2] + Sa^2/2)] === 0]];

check["CONTROL: fixing only kappa_4 (K_4 = 2, K_1 free) does NOT reach the slice -- (xi^2-4) does " <>
   "not cancel, om_- =/= 0, and s =/= 0 while t = 0 (the xi=+2 cluster is unsplit but the xi=-2 one " <>
   "is not)",
  zeroQ[omPg /. {KD -> 2}] && ! zeroQ[omMg /. {KD -> 2}] &&
   ! PolynomialQ[Together[(Ng /. {KD -> 2})/(xi^2 - 4)], xi]];
ctlAmat = Amat[[{1, 3, 2, 4}]];     (* the outer nodes 2 and 3 permuted *)
ctlU = Simplify[Transpose[ctlAmat] . (Minv . tauv)];
check["CONTROL: permuting the outer nodes 2 and 3 (alpha_2 <-> alpha_3 in the e-realisation) keeps " <>
   "the Gram matrix equal to C but BREAKS the lem:mirrorA angles: u_1 then depends on tau_a, so " <>
   "{tau_b = tau_ab = 0} is no longer {K_1 = -2}",
  ctlAmat . Transpose[ctlAmat] === Cart &&
   Simplify[ctlU[[1]] - I (tb + tab)/(2 Sqrt[2])] =!= 0 &&
   Coefficient[Simplify[ctlU[[1]]], ta] =!= 0];

(* ---- tangency ---- *)
tangentQ[v_] := (v . Amat)[[1]] === 0 && (v . Amat)[[4]] === 0;   (* v in the alpha-basis *)
check["TANGENCY: alpha_1 and alpha_3 + alpha_4 ARE tangent to the slice " <>
   "(<e_1,.> = <e_4,.> = 0), but alpha_3 and alpha_4 are NOT individually tangent: " <>
   "<e_4,alpha_3> = -1 and <e_4,alpha_4> = +1; alpha_2 is not tangent either (<e_1,alpha_2> = 1)",
  tangentQ[{1, 0, 0, 0}] && tangentQ[{0, 0, 1, 1}] &&
   Amat[[3, 4]] === -1 && Amat[[4, 4]] === 1 && Amat[[2, 1]] === 1 &&
   ! tangentQ[{0, 0, 1, 0}] && ! tangentQ[{0, 0, 0, 1}] && ! tangentQ[{0, 1, 0, 0}]];
check["the tangent space of the slice is exactly the (e_2,e_3) block: span{alpha_1, alpha_3+alpha_4} " <>
   "= span{e_2-e_3, 2 e_3}, so a certificate must be evaluated by BILINEAR extension in (e_2,e_3), " <>
   "not on node pairs",
  {1, 0, 0, 0} . Amat === {0, 1, -1, 0} && {0, 0, 1, 1} . Amat === {0, 0, 2, 0} &&
   MatrixRank[{{1, 0, 0, 0} . Amat, {0, 0, 1, 1} . Amat}] === 2];
check["the [a]- and [-1]-directions are tangent: d/dtau_a and d/dtau_{-1} are combinations of " <>
   "d/du_2 and d/du_3 only (d u_1/d tau_a = d u_4/d tau_a = d u_1/d tau_{-1} = d u_4/d tau_{-1} = 0)",
  Simplify[{D[uOfTau[[1]], ta], D[uOfTau[[4]], ta], D[uOfTau[[1]], tm1], D[uOfTau[[4]], tm1]}] ===
    {0, 0, 0, 0} &&
   Simplify[{D[uOfTau[[2]], ta], D[uOfTau[[3]], ta]}] =!= {0, 0}];

(* ============================================================================================
   S2.  prop:lines
   ============================================================================================ *)
section["S2.  prop:lines: the [b]- and [ab]-components vanish identically on the slice"];

(* exact grouping of the 12 cot terms on the slice tau_b = tau_ab = 0 *)
keyOf[r_] := {Simplify[lamAll[[r, 2]]/Sqrt[2]], lamAll[[r, 1]], Mod[mbeta[posRoots[[r]]], 8]};
negKey[k_] := {-k[[1]], -k[[2]], Mod[-k[[3]], 8]};
canonOf[r_] := Module[{k = keyOf[r], nk},
   nk = negKey[k];
   Which[k === nk, {k, 0}, OrderedQ[{k, nk}], {k, 1}, True, {nk, -1}]];
canons = canonOf /@ Range[Length[posRoots]];
grp = GroupBy[Range[Length[posRoots]], canons[[#, 1]] &];
Print["      groups of roots with the SAME cot argument on the slice (key = {lam_a/sqrt2, lam_{-1}, " <>
  "m mod 8}, sign from cot(-A) = -cot(A) and cot(A+pi) = cot(A)):"];
Do[Print["        ", istr[kk], " -> roots ", istr[betaE[posRoots[[#]]] & /@ grp[kk]],
   "  signs ", istr[canons[[#, 2]] & /@ grp[kk]]], {kk, Keys[grp]}];
check["the zero-key roots (lambda_a = lambda_{-1} = 0, m = 4) have cot(pi/2) = 0 on the slice: " <>
   "they are e_1-e_4 and e_1+e_4",
  Module[{z = Select[Range[Length[posRoots]], canons[[#, 2]] === 0 &]},
   Sort[betaE[posRoots[[#]]] & /@ z] === Sort[{{1, 0, 0, -1}, {1, 0, 0, 1}}] &&
    And @@ Table[Simplify[Cot[theta[r]/2] /. {tb -> 0, tab -> 0}] === 0, {r, z}]]];
grpSum[g_, h_, k_] := Table[Simplify[Sum[canons[[r, 2]] lamAll[[r, g]] lamAll[[r, h]] lamAll[[r, k]],
     {r, grp[kk]}]], {kk, Keys[grp]}];
bbList = Flatten[Table[{g, h, k}, {g, {1, 2}}, {h, {1, 2}}, {k, {3, 4}}], 2];
grpRes = Table[grpSum[gh[[1]], gh[[2]], gh[[3]]], {gh, bbList}];
check["prop:lines, SYMBOLICALLY in (tau_a, tau_{-1}): for every g,h in {[a],[-1]} and every " <>
   "k in {[b],[ab]} the 12 cot terms of C_ghk fall into the groups above, and the coefficient sum " <>
   "VANISHES in every group -- so C_ghk = 0 identically on the slice (8 triples x " <>
   ToString[Length[Keys[grp]]] <> " groups)",
  Flatten[grpRes] === ConstantArray[0, Length[Flatten[grpRes]]]];
check["CONTROL on the grouping machinery itself: for the triple (g,h,k) = ([a],[b],[b]), which is " <>
   "NOT of the prop:lines shape, the same group sums are NOT all zero -- so the vanishing above is " <>
   "a property of the triples, not an artefact of the grouping",
  grpSum[2, 3, 3] =!= ConstantArray[0, Length[Keys[grp]]]];
check["non-vacuity: the INDIVIDUAL root terms are nonzero -- in every one of the 8 triples at least " <>
   "6 of the 12 coefficients lam_g lam_h lam_k are nonzero, so the vanishing is a cancellation, not " <>
   "a term-by-term triviality",
  And @@ Table[Count[Table[Simplify[lamAll[[r, gh[[1]]]] lamAll[[r, gh[[2]]]] lamAll[[r, gh[[3]]]]],
       {r, Length[posRoots]}], _?(# =!= 0 &)] >= 6, {gh, bbList}]];
slice0 = {tb -> 0, tab -> 0};
check["prop:lines, DIRECT symbolic evaluation: Simplify[C^{[b]}_gh] = Simplify[C^{[ab]}_gh] = 0 on " <>
   "the slice for all four (g,h) in {[a],[-1]}^2 (8 series)",
  And @@ Flatten[Table[Simplify[Cup[g, h, k] /. slice0] === 0, {g, {1, 2}}, {h, {1, 2}}, {k, {3, 4}}]]];
ptA = numSub[{1/5, 2/7, 0, 0}];
check["prop:lines, numerical confirmation at (tau_{-1}, tau_a) = (1/5, 2/7) to 60 digits",
  Max[Abs[Flatten[Table[Cup[g, h, k] /. ptA, {g, {1, 2}}, {h, {1, 2}}, {k, {3, 4}}]]]] < 10^-45];
ctlAB = Simplify[Cup[2, 3, 3] /. slice0];
check["CONTROL: the [b]-component of 1_[a] * 1_[b] does NOT vanish on the slice; it is an ODD " <>
   "function of tau_a with value " <> num[Cup[2, 3, 3] /. ptA] <> " at (1/5, 2/7)",
  ctlAB =!= 0 && Abs[Cup[2, 3, 3] /. ptA] > 10^-3 &&
   Simplify[(ctlAB /. ta -> -ta) + ctlAB] === 0];

(* ---- the closed 3x3 subalgebra on the slice ---- *)
idx3 = {0, 1, 2};      (* 0 = unit, 1 = [-1], 2 = [a] *)
mulMat[tt_] := Module[{Cc},
   Cc = Table[If[g === 0 || h === 0, If[g === 0, If[h === k, 1, 0], If[g === k, 1, 0]],
      If[k === 0, C0mat[[g, h]], Cup[g, h, k] /. tt]], {g, idx3}, {h, idx3}, {k, idx3}];
   Table[Table[Cc[[g, h, k]], {k, 3}], {g, 3}, {h, 3}]];
M3[tt_] := Module[{Cc = mulMat[tt]}, Table[Transpose[Cc[[g]]], {g, 3}]];
assocRes[tt_] := Module[{Cc = mulMat[tt], Mg},
   Mg = Table[Transpose[Cc[[g]]], {g, 3}];
   Flatten[Table[Mg[[g]] . Mg[[h]] - Sum[Cc[[g, h, k]] Mg[[k]], {k, 3}], {g, 3}, {h, 3}]]];
note["prop:lines(i): span{1_0, 1_[-1], 1_[a]} is closed on the slice BY the vanishing checked above; commutativity"];
note["and the unit 1_0 are built into mulMat (C is symmetric by eq:potform), so they are not checked separately."];
NS = 4;
(* EXACT Taylor coefficients on the slice.  Each Cot[theta_beta/2] = Cot[pi m_beta/8 + lam_beta.tau/2] is
   expanded term by term at its REGULAR point pi m_beta/8 (m_beta in 1..7), so no numerical zero test is
   ever made.  (Calling Series on the assembled residual instead emits Series::ztest1, "assuming it is
   zero", which must not be silenced in a cited script.)  $s counts the total degree in (tau_a, tau_{-1}). *)
cotSl[r_] := cotSl[r] = Expand[Normal[Series[Cot[Pi mbeta[posRoots[[r]]]/8 + XX/2], {XX, 0, NS}]] /.
     XX -> $s ((lamAll[[r]] . tauv) /. slice0)];
CupSl[g_, h_, k_] := etaInvD[[k]] Sum[lamAll[[r, g]] lamAll[[r, h]] lamAll[[r, k]] cotSl[r], {r, Length[posRoots]}];
(* pert is added to the [-1]-component of 1_[a] * 1_[a] (labels 0 = unit, 1 = [-1], 2 = [a]) *)
mulMatS[pert_] := Table[If[g === 0 || h === 0, If[g === 0, If[h === k, 1, 0], If[g === k, 1, 0]],
     If[k === 0, C0mat[[g, h]], CupSl[g, h, k] + If[{g, h, k} === {2, 2, 1}, pert, 0]]],
    {g, idx3}, {h, idx3}, {k, idx3}];
assocResS[pert_] := Module[{Cc = mulMatS[pert], Mg},
   Mg = Table[Transpose[Cc[[g]]], {g, 3}];
   Flatten[Table[Mg[[g]] . Mg[[h]] - Sum[Cc[[g, h, k]] Mg[[k]], {k, 3}], {g, 3}, {h, 3}]]];
serCoefs[e_] := Module[{p = Expand[e]},
   Flatten[Table[RootReduce[Last /@ CoefficientRules[Coefficient[p, $s, d], {ta, tm1}]], {d, 0, NS}]]];
assocSer = timed["exact Taylor coefficients of the 81 associativity residuals, total degree <= " <> ToString[NS],
   serCoefs /@ assocResS[0]];
assocSerCtl = serCoefs /@ assocResS[$s ta];
check["prop:lines(iii) ASSOCIATIVITY of the restricted algebra, EXACTLY at tau = 0 (81 entries) and " <>
   "as an EXACT Taylor series in (tau_a, tau_{-1}) through total degree " <> ToString[NS] <>
   " (every cot expanded exactly at its regular point; the " <> ToString[Length[Flatten[assocSer]]] <>
   " coefficients that survive Expand all RootReduce to 0)",
  RootReduce[assocRes[Join[slice0, {ta -> 0, tm1 -> 0}]]] === ConstantArray[0, 81] &&
   AllTrue[Flatten[assocSer], # === 0 &]];
check["CONTROL: adding tau_a to the [-1]-component of 1_[a] * 1_[a] makes the same exact Taylor test FAIL (" <>
   ToString[Count[Flatten[assocSerCtl], Except[0]]] <> " nonzero coefficients), so the series test is not vacuous",
  Count[Flatten[assocSerCtl], Except[0]] > 0];
assocPts = {{1/5, 2/7, 0, 0}, {3/8, -1/3, 0, 0}, {-2/9, 1/2, 0, 0}};
check["prop:lines(iii) ASSOCIATIVITY numerically at three generic slice points, 60 digits, against " <>
   "structure constants of size O(1)",
  And @@ Table[Module[{tt = numSub[pt]},
      Max[Abs[assocRes[tt]]] < 10^-45 && Max[Abs[Flatten[mulMat[tt]]]] > 1/10], {pt, assocPts}]];
check["and the FULL five-dimensional algebra is associative at the same three slice points " <>
   "(60 digits): together with the exact closure above this is the symbolic reason the restricted " <>
   "algebra is associative -- a unital subalgebra of an associative algebra",
  And @@ Table[Max[Abs[wdvvRes[Table[Cup[g, h, k] /. numSub[pt], {g, 4}, {h, 4}, {k, 4}]]]] < 10^-45,
     {pt, assocPts}]];
note["prop:lines(iii) POTENTIALITY of the restricted algebra is automatic (see S0) and not checked."];
eik3[uu_] := Flatten[Table[uu[[g]] uu[[h]] - C0mat[[g, h]] - Sum[Cup0[[g, h, k]] uu[[k]], {k, {1, 2}}],
    {g, {1, 2}}, {h, {1, 2}}]];
sol3 = Solve[Thread[eik3[{V1, V2, 0, 0}] == 0], {V1, V2}];
check["prop:lines(iii) SEMISIMPLE at tau = 0 with EXACTLY THREE distinct characters " <>
   "(w_{-1}, w_a) = (1,2), (1,-2), (-1,0) -- so the [a]-eikonal eigenvalues on the slice are " <>
   "+2, -2, 0",
  Length[sol3] === 3 && Sort[{V1, V2} /. sol3] === Sort[{{1, 2}, {1, -2}, {-1, 0}}] &&
   Sort[Last /@ ({V1, V2} /. sol3)] === {-2, 0, 2}];
check["prop:lines(iii) SEMISIMPLE: with Wch the 3x3 matrix of restricted characters (rows alpha, " <>
   "columns (1_0, 1_{-1}, 1_[a])), Wch M_g = diag(w^(alpha)_g) Wch for each of the three " <>
   "multiplication matrices, and det Wch =/= 0: the restricted algebra is C^3",
  Module[{Mg = RootReduce[M3[Join[slice0, {ta -> 0, tm1 -> 0}]]], Wch},
   Wch = {{1, 1, 2}, {1, 1, -2}, {1, -1, 0}};
   Det[Wch] =!= 0 &&
    And @@ Table[RootReduce[Wch . Mg[[g]] - DiagonalMatrix[Wch[[All, g]]] . Wch] ===
       ConstantArray[0, {3, 3}], {g, 3}]]];
check["CONTROL: the same relation FAILS if the [a]-column of the character matrix is permuted " <>
   "(w_a = (2,-2,0) -> (2,0,-2)), so the check does pin the characters",
  Module[{Mg = RootReduce[M3[Join[slice0, {ta -> 0, tm1 -> 0}]]], Wch = {{1, 1, 2}, {1, 1, 0}, {1, -1, -2}}},
   Or @@ Table[RootReduce[Wch . Mg[[g]] - DiagonalMatrix[Wch[[All, g]]] . Wch] =!=
      ConstantArray[0, {3, 3}], {g, 3}]]];

(* ---- the tau_{-1} line ---- *)
line1 = {ta -> 0, tb -> 0, tab -> 0};
check["prop:lines(i) the tau_{-1} line: the [a]-, [b]- and [ab]-components of 1_[-1]*1_[-1] vanish " <>
   "identically, so (Phi, d_{-1}Phi) closes into a 2x2 system",
  And @@ Table[Simplify[Cup[1, 1, k] /. line1] === 0, {k, {2, 3, 4}}]];
check["prop:lines(ii) eq:m1ode EXACTLY: C^0_{-1,-1} = 1 and C^{-1}_{-1,-1} = -2 tan(tau_{-1}/2), so " <>
   "the closed equation is z Phi'' = Phi/z - 2 tan(tau_{-1}/2) Phi'",
  C0mat[[1, 1]] === 1 && Simplify[(Cup[1, 1, 1] /. line1) + 2 Tan[tm1/2]] === 0];
check["prop:lines(iii) the tau_{-1}-line eikonal u^2 = 1 - 2 tan(tau_{-1}/2) u has eigenvalues " <>
   "+1, -1 at the origin",
  RootReduce[Cup[1, 1, 1] /. line1 /. tm1 -> 0] === 0 &&
   Sort[U /. Solve[U^2 == 1 + RootReduce[Cup[1, 1, 1] /. line1 /. tm1 -> 0] U, U]] === {-1, 1}];
check["CONTROL: on the tau_{-1} line C^{-1}_{-1,-1} is NOT constant (it is -2 tan(tau/2), nonzero " <>
   "off the origin), so eq:m1ode is a genuine ODE with a nonconstant coefficient",
  Simplify[(Cup[1, 1, 1] /. line1) /. tm1 -> 1/3] =!= 0];

(* ============================================================================================
   S3.  rmk:transverse AND lem:cluster
   ============================================================================================ *)
section["S3.  rmk:transverse: three distinct nondegenerate saddles in a neighbourhood of y = 0"];

WslV = 2 Cosh[2 vv] - 2 ya Cosh[vv] + ym1;
check["on the slice W = xi^2 - 2 - y_a xi + y_{-1} with xi = 2 cosh v equals " <>
   "mu^2 + mu^{-2} - y_a(mu + 1/mu) + y_{-1} = 2 cosh 2v - 2 y_a cosh v + y_{-1}",
  Simplify[((xi^2 - 2 - ya xi + ym1) /. xi -> 2 Cosh[vv]) - WslV] === 0];
check["rmk:transverse: dW/dv = 2(4 cosh v - y_a) sinh v, so the critical points are v = 0, v = i pi " <>
   "and cosh v = y_a/4",
  Simplify[D[WslV, vv] - 2 (4 Cosh[vv] - ya) Sinh[vv]] === 0];
hess = {Simplify[D[WslV, {vv, 2}] /. vv -> 0], Simplify[D[WslV, {vv, 2}] /. vv -> I Pi],
        Simplify[Expand[(8 (2 Cosh[vv]^2 - 1) - 2 ya Cosh[vv]) /. Cosh[vv] -> ya/4]]};
check["d^2W/dv^2 = (8 - 2 y_a, 8 + 2 y_a, (y_a^2-16)/2) at the three critical points, = (8,8,-8) at " <>
   "y = 0 (and it does not depend on y_{-1})",
  Simplify[hess - {8 - 2 ya, 8 + 2 ya, (ya^2 - 16)/2}] === {0, 0, 0} &&
   (hess /. ya -> 0) === {8, 8, -8} && FreeQ[hess, ym1]];
pc = (cc^2 - 1) (4 cc - ya);
dsc = Discriminant[pc, cc];
prodH = Simplify[Times @@ hess];
check["NEIGHBOURHOOD, by discriminant: the three critical points are the roots of " <>
   "p(c) = (c^2-1)(4c - y_a) in c = cosh v, and Disc_c p = " <> istr[Factor[dsc]] <> ", which " <>
   "vanishes ONLY at y_a = +-4; so they are pairwise distinct on the whole open set |y_a| < 4, an " <>
   "open neighbourhood of y = 0 independent of y_{-1}",
  Factor[dsc] === Factor[4 (16 - ya^2)^2] && Solve[dsc == 0, ya] =!= {} &&
   Sort[ya /. Solve[dsc == 0, ya]] === {-4, -4, 4, 4}];
check["NEIGHBOURHOOD, nondegeneracy: the PRODUCT of the three second derivatives is " <>
   istr[Factor[prodH]] <> ", again vanishing only at y_a = +-4; so all three saddles are " <>
   "nondegenerate on |y_a| < 4",
  Factor[prodH] === Factor[-2 (16 - ya^2)^2] && Sort[ya /. Solve[prodH == 0, ya]] === {-4, -4, 4, 4}];
pc1 = Sort[cc /. Solve[(pc /. ya -> 1) == 0, cc]];
check["non-vacuity: at the sample point y_a = 1 the three second derivatives are " <>
   istr[hess /. ya -> 1] <> ", all nonzero, and the roots of p(c) (solved, not typed) are " <>
   istr[pc1] <> ", pairwise distinct",
  FreeQ[hess /. ya -> 1, 0] && Length[pc1] === 3 && Length[Union[pc1]] === 3];
crv = Simplify[{WslV /. vv -> 0, WslV /. vv -> I Pi,
   Expand[(2 (2 Cosh[vv]^2 - 1) - 2 ya Cosh[vv] + ym1) /. Cosh[vv] -> ya/4]}];
check["the three critical values are (2 - 2 y_a + y_{-1}, 2 + 2 y_a + y_{-1}, -2 - y_a^2/4 + y_{-1}), " <>
   "equal to (2, 2, -2) at y = 0 as in lem:jet0",
  Simplify[crv - {2 - 2 ya + ym1, 2 + 2 ya + ym1, -2 - ya^2/4 + ym1}] === {0, 0, 0} &&
   (crv /. {ya -> 0, ym1 -> 0}) === {2, 2, -2}];
note["NOTE: in the mu-chart the third saddle is a PAIR mu_*, 1/mu_* with mu_* + 1/mu_* = y_a/2,"];
note["exchanged by the involution mu -> 1/mu under which W is invariant; they carry the same"];
note["critical value and the same d^2W/dv^2, which is why rmk:transverse counts three."];
Wlp[m_] := m^2 + m^-2 - ya (m + 1/m) + ym1;          (* the slice W as a Laurent polynomial in mu *)
rtsStar = mu /. Solve[mu + 1/mu == ya/2, mu];
fixInv = Sort[mu /. Solve[mu == 1/mu, mu]];
check["the involution mu -> 1/mu fixes the slice Laurent polynomial W = mu^2 + mu^-2 - y_a(mu + 1/mu) + y_{-1} " <>
   "(which is xi^2 - 2 - y_a xi + y_{-1} at xi = mu + 1/mu); its fixed points are mu = " <> istr[fixInv] <>
   "; the two preimages of xi = y_a/2 (solved) have product 1, so the involution exchanges them, and " <>
   "(difference)^2 = y_a^2/4 - 4 =/= 0 on |y_a| < 4",
  zeroQ[Wlp[1/mu] - Wlp[mu]] && zeroQ[Wlp[mu] - ((xi^2 - 2 - ya xi + ym1) /. xi -> mu + 1/mu)] &&
   fixInv === {-1, 1} && Length[rtsStar] === 2 && Simplify[Times @@ rtsStar] === 1 &&
   Simplify[(rtsStar[[1]] - rtsStar[[2]])^2 - (ya^2/4 - 4)] === 0];
check["CONTROL: adding y_a mu^3 (not a function of xi) breaks the involution invariance",
  ! zeroQ[(Wlp[1/mu] + ya mu^-3) - (Wlp[mu] + ya mu^3)]];
Qgen = Together[(xi^2 - 4)^2 D[Ng/(xi^2 - 4), xi]];     (* the GENERAL quintic, symbolic K_1..K_4 *)
check["in the XI-chart the GENERAL quintic Q = (xi^2-4)^2 W'(xi), a polynomial of degree 5 for symbolic K_i, " <>
   "specialises at K_1 = -2, K_4 = +2 to (xi^2-4)^2 (2 xi - y_a), y_a = K_2 + K_3: xi = +-2 become DOUBLE roots and " <>
   "xi = y_a/2 is simple.  The double roots are the ramification of xi = 2 cosh v, not two saddles: this is " <>
   "exactly the transversality of the coalescence",
  PolynomialQ[Qgen, xi] && Exponent[Qgen, xi] === 5 &&
   Expand[(Qgen /. sliceK) - (xi^2 - 4)^2 (2 xi - (KB + KC))] === 0];
check["CONTROL: with only K_4 = +2 the quintic has a double root at xi = +2 but NOT at xi = -2",
  Module[{q4 = Qgen /. {KD -> 2}},
   zeroQ[q4 /. xi -> 2] && zeroQ[D[q4, xi] /. xi -> 2] &&
    ! (zeroQ[q4 /. xi -> -2] && zeroQ[D[q4, xi] /. xi -> -2])]];

(* ---- CONTROL: lem:cluster, off the slice ---- *)
(* verify-JKallB.wls l. 795 (verbatim, with ttY, ssY renamed tt, ss) *)
QstY[x_] := (2 x - ya) (x^2 - 4)^2 - tt^2 (x + 2)^2 + ss^2 (x - 2)^2;
check["QstY (as transcribed) IS the quintic of eq:Wtt: (xi^2-4)^2 d/dxi [xi^2 - 2 - y_a xi + y_{-1} + t^2/(xi-2) - " <>
   "s^2/(xi+2)] = QstY(xi), identically in (xi, y_a, y_{-1}, s, t)",
  Expand[Together[(xi^2 - 4)^2 D[xi^2 - 2 - ya xi + ym1 + tt^2/(xi - 2) - ss^2/(xi + 2), xi]] - QstY[xi]] === 0];
check["CONTROL: flipping the sign of the t^2 term of eq:Wtt breaks that identity",
  Expand[Together[(xi^2 - 4)^2 D[xi^2 - 2 - ya xi + ym1 - tt^2/(xi - 2) - ss^2/(xi + 2), xi]] - QstY[xi]] =!= 0];
Gw = (4 + w)^2 (4 + 2 w - ya) + ss^2;
check["CONTROL (lem:cluster, eq:S1): off the slice Q(2+w) = w^2 G(w) - t^2 (4+w)^2 with " <>
   "G(w) = (4+w)^2 (4+2w-y_a) + s^2, identically in (w, y_a, s, t); and Q is independent of y_{-1}",
  zeroQ[Expand[QstY[2 + w] - (w^2 Gw - tt^2 (4 + w)^2)]] && FreeQ[QstY[xi], ym1]];
check["CONTROL: substituting w = t sigma turns Q = 0 into sigma^2 G(t sigma) = (4 + t sigma)^2, whose " <>
   "roots at t = 0 are sigma = +- 4/sqrt(G(0)), simple; at y = 0 (s = 0) G(0) = 64 and sigma = +-1/2, " <>
   "so the two clustered roots are w = +- t/2 + O(t^2): the pair at xi = +2 SPLITS for t =/= 0",
  zeroQ[Expand[(QstY[2 + w] /. w -> tt sig) - tt^2 ((sig^2 (Gw /. w -> tt sig)) - (4 + tt sig)^2)]] &&
   Simplify[(Gw /. {w -> 0, ss -> 0, ya -> 0})] === 64 &&
   Sort[sig /. Solve[(sig^2 (Gw /. {w -> 0, ss -> 0, ya -> 0})) == 16, sig]] === {-1/2, 1/2}];
ctlRoots = Sort[Select[xi /. NSolve[(QstY[xi] /. {ya -> 0, ss -> 0, tt -> 1/100}) == 0, xi, 40],
    Abs[# - 2] < 1/10 &]];
check["CONTROL, non-vacuous numerics: at (y_a, s, t) = (0, 0, 1/100) the two roots of Q near xi = 2 " <>
   "are " <> StringRiffle[num /@ ctlRoots, " and "] <> ", split by " <> num[Abs[ctlRoots[[2]] - ctlRoots[[1]]]] <>
   " ~ t; at t = 0 the same root is DOUBLE and there is no splitting",
  Length[ctlRoots] === 2 && Abs[Abs[ctlRoots[[2]] - ctlRoots[[1]]] - 1/100] < 10^-5 &&
   Length[Select[xi /. NSolve[(QstY[xi] /. {ya -> 0, ss -> 0, tt -> 0}) == 0, xi, 40],
      Abs[# - 2] < 1/10 &]] === 2 &&
   Max[Abs[Select[xi /. NSolve[(QstY[xi] /. {ya -> 0, ss -> 0, tt -> 0}) == 0, xi, 40],
        Abs[# - 2] < 1/10 &] - 2]] < 10^-30];

(* ============================================================================================
   S4.  THE CERTIFICATE RESTRICTS  (main.tex rmk:pfstructure)
   ============================================================================================ *)
section["S4.  lem:pfcert / eq:pfcert as an exact identity, and its restriction to the slice"];

kv = {k1, k2, k3, k4};
xiM = mu + 1/mu;
KKm = kv + 1/kv; ggm = kv - 1/kv;
Tm = Table[1/(xiM - KKm[[i]]), {i, 4}];
Nm = Product[xiM - KKm[[i]], {i, 4}];
Wm = Nm/(xiM^2 - 4);
Nxs = Product[xis - KKm[[i]], {i, 4}];
Qxs = Together[(xis^2 - 4)^2 D[Nxs/(xis^2 - 4), xis]];
Qm = Qxs /. xis -> xiM;
lm = Table[-ggm[[i]] Tm[[i]], {i, 4}];
dU[f_, j_] := kv[[j]] D[f, kv[[j]]];                       (* d/du_j = kappa_j d/dkappa_j *)
dUl = Table[dU[lm[[i]], j], {i, 4}, {j, 4}];
(* ---- the eikonal residual in the e-basis, verify-JKallB.wls (verbatim, xi -> mu + 1/mu):
        Qres, Fbeta l. 174-175;  Pv l. 185;  dLe l. 193;  Rer, RerCF l. 217-219 ---- *)
Pv = Table[ggm[[i]] Tm[[i]], {i, 4}];
dLe = Table[-2 Pv[[i]], {i, 4}];
Qres[b_] := Product[kv[[i]]^(-betaE[b][[i]]), {i, 4}];
Fbeta[b_] := (1 + Qres[b])/(1 - Qres[b]);
Rer[i_, j_] := dLe[[i]] dLe[[j]] + nG KroneckerDelta[i, j] -
   Sum[Module[{bE = betaE[b]}, bE[[i]] bE[[j]] Fbeta[b] Sum[bE[[k]] dLe[[k]], {k, 4}]], {b, posRoots}];
RerCF[i_, j_] := 4 KroneckerDelta[i, j] Qm Tm[[i]]/Nm;

rerOK = timed["R_ij = 4 delta_ij Q T_i / N, symbolic in kappa_1..kappa_4 and mu (16 identities)",
   Table[zeroQ[Rer[i, j] - RerCF[i, j]], {i, 4}, {j, 4}]];
check["the eikonal residual of eq:cres in the e-basis has the closed form eq:Rab, " <>
   "R_ij = 4 delta_ij Q(xi)/((xi-K_i) N(xi)) -- 16 identities, symbolic in (kappa, mu); " <>
   "transcribed from verify-JKallB.wls l. 217-219",
  And @@ Flatten[rerOK]];
check["non-vacuity: R_11 is a nonzero rational function of mu (it vanishes only on the critical " <>
   "locus), with " <> ToString[Length[MonomialList[Expand[Numerator[Together[Rer[1, 1]]]], mu]]] <>
   " mu-monomials in its numerator",
  ! zeroQ[Rer[1, 1]] && ! zeroQ[Rer[4, 4]]];

DD[f_] := mu D[f, mu];
Psi[i_, j_] := 2 zC KroneckerDelta[i, j] (mu - 1/mu) Tm[[i]];      (* zC = z, hC = h = 2/z *)
hC = 2/zC;
certRHS[i_, j_] := hC (DD[Wm]/Wm) Psi[i, j] + DD[Psi[i, j]];    (* = W^{-h} D(W^h Psi_ij) *)
certRes[i_, j_] := Rer[i, j] + 2 zC dUl[[i, j]] - certRHS[i, j];
certOK = timed["eq:pfcert, 16 identities over Q(kappa_1..kappa_4, mu, z)",
   Table[zeroQ[certRes[i, j]], {i, 4}, {j, 4}]];
check["eq:pfcert EXACT over Q(kappa_1,..,kappa_4, mu, z): R_ij + 2z d_{u_j} l_i = W^{-h} D(W^h Psi_ij) " <>
   "with Psi_ij = 2z delta_ij (mu - 1/mu) T_i, T_i = 1/(xi-K_i), l_i = -g_i T_i, D = mu d/dmu, " <>
   "h = 2/z -- all four diagonal i and all twelve off-diagonal pairs",
  And @@ Flatten[certOK]];
check["the two halves separately: the z^0 half is eq:Rab (R_ij = h (DW/W) Psi_ij, using " <>
   "(mu-1/mu)^2 = xi^2-4 and W = N/(xi^2-4)), and the z^1 half is D[(mu-1/mu)T_i] = " <>
   "xi T_i - (xi^2-4) T_i^2 = d_{u_i} l_i, the elementary identity (xi-K_i)T_i = 1",
  And @@ Table[zeroQ[Rer[i, i] - hC (DD[Wm]/Wm) Psi[i, i]], {i, 4}] &&
   And @@ Table[zeroQ[DD[(mu - 1/mu) Tm[[i]]] - (xiM Tm[[i]] - (xiM^2 - 4) Tm[[i]]^2)], {i, 4}] &&
   And @@ Table[zeroQ[DD[(mu - 1/mu) Tm[[i]]] - dUl[[i, i]]], {i, 4}] &&
   And @@ Table[zeroQ[dUl[[i, i]] + KKm[[i]] Tm[[i]] + (KKm[[i]]^2 - 4) Tm[[i]]^2], {i, 4}]];
note["d_{u_j} l_i = 0 for i =/= j holds by construction (l_i involves kappa_i only), so the twelve off-diagonal"];
note["identities above say R_ij = 0 for i =/= j, and the certificate is diagonal in the basis e_i."];

(* ---- the restriction ---- *)
slK = {k1 -> -1, k4 -> 1};
check["the restriction kappa_1 = -1, kappa_4 = +1 is a REGULAR specialisation: K_1 = -2, K_4 = +2, " <>
   "g_1 = g_4 = 0, l_1 = l_4 = 0, and no Q^res_beta becomes 1 (so no F_beta blows up) for generic " <>
   "kappa_2, kappa_3",
  Simplify[(KKm /. slK) - {-2, k2 + 1/k2, k3 + 1/k3, 2}] === {0, 0, 0, 0} &&
   Simplify[{ggm[[1]], ggm[[4]]} /. slK] === {0, 0} &&
   Simplify[{lm[[1]], lm[[4]]} /. slK] === {0, 0} &&
   And @@ Table[Simplify[(Qres[b] /. slK) - 1] =!= 0, {b, posRoots}]];
certResSl = timed["eq:pfcert restricted to the slice, 16 identities over Q(kappa_2, kappa_3, mu, z)",
   Table[zeroQ[Together[certRes[i, j] /. slK]], {i, 4}, {j, 4}]];
check["THE CERTIFICATE RESTRICTS: eq:pfcert still holds identically after kappa_1 = -1, kappa_4 = +1, " <>
   "all 16 identities.  (This follows from the general identity because the specialisation is regular, previous " <>
   "check; it is re-verified directly, and would fail if the specialisation hit a pole.  This is main.tex " <>
   "rmk:pfstructure: the identity restricts; what fails is the " <>
   "contour argument, and only in the transverse directions -- see the pole orders below.)",
  And @@ Flatten[certResSl]];

(* ---- pole bookkeeping on the slice ---- *)
(* leading exponent at mu = pt.  A mu-free input is order 0 (or Infinity if it is 0); if Series does not return a
   SeriesData the result is $Failed, so every comparison made with it FAILS (it is never scored as regular). *)
ordAt[e_, pt_] := Module[{t = Together[e], s},
   If[FreeQ[t, mu], Return[If[zeroQ[t], Infinity, 0]]];
   s = Series[t, {mu, pt, 4}];
   If[Head[s] === SeriesData, s[[4]]/s[[6]], $Failed]];
check["CONTROL on ordAt: 1/(mu-1)^2 has order -2 at mu = 1, while Abs[mu-1]^-2 (which Series cannot expand) returns " <>
   "$Failed, not 0",
  ordAt[1/(mu - 1)^2, 1] === -2 && ordAt[Abs[mu - 1]^-2, 1] === $Failed];
slG = Join[slK, {zC -> 1}];
ordTab = Table[{ordAt[Psi[i, i] /. slG, 1], ordAt[2 zC dUl[[i, i]] /. slG, 1],
    ordAt[Rer[i, i] /. slG, 1], ordAt[Psi[i, i] /. slG, -1],
    ordAt[2 zC dUl[[i, i]] /. slG, -1], ordAt[Rer[i, i] /. slG, -1]}, {i, 4}];
Print["      leading mu-exponents on the slice (negative = pole), rows i = 1..4,"];
Print["      columns = (Psi_ii, 2z d_u l_i, R_ii) at mu = +1 then at mu = -1:"];
Do[Print["        i = ", i, ": ", istr[ordTab[[i]]]], {i, 4}];
check["POLE BOOKKEEPING at mu = +1 (the saddle xi = +2) on the slice: Psi_44 has a SIMPLE pole, " <>
   "2z d_{u_4} l_4 = -4z T_4 has a DOUBLE pole, and R_44 is REGULAR",
  ordTab[[4, 1]] === -1 && ordTab[[4, 2]] === -2 && ordTab[[4, 3]] >= 0 &&
   zeroQ[(2 zC dUl[[4, 4]] /. slK) - (-4 zC Tm[[4]] /. slK)]];
check["POLE BOOKKEEPING at mu = -1 (the saddle xi = -2) on the slice, by the same mechanism: " <>
   "Psi_11 simple, 2z d_{u_1} l_1 = +4z T_1 double, R_11 regular",
  ordTab[[1, 4]] === -1 && ordTab[[1, 5]] === -2 && ordTab[[1, 6]] >= 0 &&
   zeroQ[(2 zC dUl[[1, 1]] /. slK) - (4 zC Tm[[1]] /. slK)]];
check["Psi_22 and Psi_33 VANISH at mu = +-1 on the slice (the factor mu - 1/mu vanishes there and " <>
   "T_2, T_3 are finite), and 2z d_{u_2} l_2, 2z d_{u_3} l_3, R_22, R_33 are regular there",
  And @@ Flatten[Table[{ordTab[[i, 1]] >= 1, ordTab[[i, 4]] >= 1, ordTab[[i, 2]] >= 0,
      ordTab[[i, 5]] >= 0, ordTab[[i, 3]] >= 0, ordTab[[i, 6]] >= 0}, {i, {2, 3}}]]];
orbK = {k2 -> Exp[-3 I Pi/4], k3 -> Exp[-I Pi/4]};
polesT = Flatten[Table[mu /. Solve[mu + 1/mu == Simplify[KKm[[i]] /. orbK], mu], {i, {2, 3}}]];
check["at the orbifold point the poles of T_2 and T_3 sit at mu = e^{-+3 i pi/4} and " <>
   "mu = e^{-+ i pi/4}: all four are on the unit circle at arguments +-pi/4, +-3pi/4, hence OFF " <>
   "the three steepest-descent contours mu in R_{>0}, mu in R_{<0}, mu in i R",
  Module[{pl = N[polesT, 40], want},
   want = N[Sort[{-3 Pi/4, -Pi/4, Pi/4, 3 Pi/4}], 40];
   Length[pl] === 4 && Max[Abs[Abs[pl] - 1]] < 10^-30 &&
    Max[Abs[Sort[Arg /@ pl] - want]] < 10^-30 &&
    And @@ Table[Abs[Im[p]] > 10^-20 && Abs[Re[p]] > 10^-20, {p, pl}]]];
note["NOTE (not a check): T_i has its poles at mu = kappa_i^{+-1}, which is where W vanishes; the"];
note["period contour gamma_i = [0, kappa_i^{-1}] of rmk:periods ENDS at one of them.  That is a"];
note["property of the endpoint, not of the interior, and is unrelated to the saddle at mu = +-1."];

(* ---- the bilinear, tangential form ---- *)
bil[Mij_, v_, w_] := Sum[v[[i]] w[[j]] Mij[[i, j]], {i, 4}, {j, 4}];
Rmat = Table[Rer[i, j], {i, 4}, {j, 4}];
Pmat = Table[Psi[i, j], {i, 4}, {j, 4}];
Dmat2 = Table[2 zC dUl[[i, j]], {i, 4}, {j, 4}];
tanV = {{0, 1, -1, 0}, {0, 0, 2, 0}};     (* alpha_1 and alpha_3 + alpha_4, in the e-basis *)
check["BILINEAR EXTENSION, tangential directions: for v, w in span{e_2, e_3} = the tangent space of " <>
   "the slice (spanned by alpha_1 = e2-e3 and alpha_3+alpha_4 = 2 e3), eq:pfcert holds and every " <>
   "one of the three terms is REGULAR at mu = +-1, with Psi(v,w) VANISHING there.  So on the slice " <>
   "the certificate is usable exactly in the [a]- and [-1]-directions",
  And @@ Flatten[Table[
     Module[{v = tanV[[p]], w = tanV[[q]], rr, pp, dd},
      rr = bil[Rmat, v, w] /. slG; pp = bil[Pmat, v, w] /. slG; dd = bil[Dmat2, v, w] /. slG;
      {zeroQ[Together[(bil[Rmat, v, w] + bil[Dmat2, v, w] -
           (hC (DD[Wm]/Wm) bil[Pmat, v, w] + DD[bil[Pmat, v, w]])) /. slK]],
       ordAt[rr, 1] >= 0, ordAt[rr, -1] >= 0, ordAt[dd, 1] >= 0, ordAt[dd, -1] >= 0,
       ordAt[pp, 1] >= 1, ordAt[pp, -1] >= 1}], {p, 2}, {q, 2}]]];
check["CONTRAST, transverse directions: for v = w = e_4 (NOT tangent) Psi has a SIMPLE pole at the saddle mu = +1, " <>
   "and the DOUBLE pole of 2z d_u l there is exactly D of it: 2z d_{u_4} l_4 - D Psi_44 = h (DW/W) Psi_44 - R_44 " <>
   "is REGULAR at mu = +1.  So the transverse obstruction is ONE singularity -- the pole of Psi on the contour, " <>
   "as rmk:pfstructure says -- and it breaks the contour argument, not the identity",
  ordAt[bil[Dmat2, {0, 0, 0, 1}, {0, 0, 0, 1}] /. slG, 1] === -2 &&
   ordAt[bil[Pmat, {0, 0, 0, 1}, {0, 0, 0, 1}] /. slG, 1] === -1 &&
   ordAt[DD[Psi[4, 4]] /. slG, 1] === -2 &&
   ordAt[(2 zC dUl[[4, 4]] - DD[Psi[4, 4]]) /. slG, 1] >= 0];
check["and the same contrast for alpha_3 alone (<e_4,alpha_3> = -1, so alpha_3 is NOT tangent): " <>
   "2z d_u l has a double pole at mu = +1",
  ordAt[bil[Dmat2, Amat[[3]], Amat[[3]]] /. slG, 1] === -2];

(* ---- S4 controls ---- *)
check["CONTROL: scaling Psi by 2 breaks eq:pfcert (all four diagonal i)",
  And @@ Table[! zeroQ[Rer[i, i] + 2 zC dUl[[i, i]] -
       (hC (DD[Wm]/Wm) (2 Psi[i, i]) + DD[2 Psi[i, i]])], {i, 4}]];
check["CONTROL: replacing (mu - 1/mu) by (mu + 1/mu) in Psi breaks eq:pfcert (all four i)",
  And @@ Table[Module[{P2 = 2 zC (mu + 1/mu) Tm[[i]]},
     ! zeroQ[Rer[i, i] + 2 zC dUl[[i, i]] - (hC (DD[Wm]/Wm) P2 + DD[P2])]], {i, 4}]];
check["CONTROL: breaking diagonality -- Psi_ij = 2z (mu-1/mu) T_i for ALL i,j -- breaks the twelve " <>
   "off-diagonal identities (R_ij = 0 and d_{u_j}l_i = 0 there, but the right-hand side is not)",
  And @@ Flatten[Table[If[i === j, True,
      Module[{P2 = 2 zC (mu - 1/mu) Tm[[i]]},
       ! zeroQ[Rer[i, j] + 2 zC dUl[[i, j]] - (hC (DD[Wm]/Wm) P2 + DD[P2])]]], {i, 4}, {j, 4}]]];
check["CONTROL: dropping the second-derivative term 2z d_{u_i} l_i breaks eq:pfcert (all four i)",
  And @@ Table[! zeroQ[Rer[i, i] - certRHS[i, i]], {i, 4}]];
check["CONTROL: Q -> Q + 1 breaks the closed form R_ij = 4 delta_ij Q T_i/N (all four i)",
  And @@ Table[! zeroQ[Rer[i, i] - 4 (Qm + 1) Tm[[i]]/Nm], {i, 4}]];
Nsl2 = (xis - KKm[[2]]) (xis - KKm[[3]]);
check["CONTROL: on the slice one must RESTRICT the identity, not re-derive it.  Replacing N by " <>
   "(xi-K_2)(xi-K_3) in the closed form gives 4 Q T_i/((xi-K_2)(xi-K_3)), which differs from the " <>
   "restricted R_ii by the factor (xi^2-4) and FAILS for all four i",
  And @@ Table[! zeroQ[(Rer[i, i] /. slK) - ((4 Qm Tm[[i]]/(Nsl2 /. xis -> xiM)) /. slK)], {i, 4}] &&
   zeroQ[(Nm /. slK) - (((xiM^2 - 4) (Nsl2 /. xis -> xiM)) /. slK)]];

note[""];
note["CONCLUSION of S4, for rmk:pfstructure.  What the checks above show is:"];
note["  (a) the identity eq:pfcert restricts EXACTLY: setting kappa_1 = -1, kappa_4 = +1 is a regular"];
note["      specialisation of a rational identity, and all 16 scalar identities survive;"];
note["  (b) Psi_44 acquires a SIMPLE pole at the saddle mu = +1 (and Psi_11 at mu = -1), as the remark"];
note["      says; D turns it into the double pole of 2z d_{u_4} l_4 = -4z T_4, while R_44 is regular.  This one"];
note["      singularity on the contour is what breaks the boundary-term argument;"];
note["  (c) and the obstruction is confined to the TRANSVERSE directions e_1, e_4.  The tangent space"];
note["      of the slice is the (e_2,e_3) block, which is where the [a]- and [-1]-directions live, and"];
note["      there Psi VANISHES at mu = +-1, R and 2z d_u l are regular, and the poles of T_2, T_3 lie"];
note["      off all three contours.  So the existing certificate IS usable on the slice in exactly the"];
note["      two directions the 1-jets of thm:onereduce need; no slice-specific certificate is required"];
note["      for them."];

(* ============================================================================================
   S5.  ROUTE 1: prop:master ON THE THREE STEEPEST-DESCENT CONTOURS
   ============================================================================================ *)
section["S5.0  GR_c as an ASYMPTOTIC z-series at rho = Infinity, against the Bernoulli series 1 + z F_c"];
(* S0-S4 ran with $MaxExtraPrecision = 2000 (their 60-digit exact-zero tests).  S5-S8 use the default 50:
   with 2000 the contour quadratures of S5.3 become more than 3 times slower (measured), with no change in
   any result.  A shortfall would show up as N::meprec, which the final no-message check would catch. *)
$MaxExtraPrecision = 50;
ZO = Max[MM, 10] + 1;
gco[c_, k_] := Switch[c, "0", 2 BernoulliB[k + 1]/(k (k + 1)),
   "m1", 2 (2^(-k) - 1) BernoulliB[k + 1]/(k (k + 1)),
   "a", (4^(-k) - 2^(-k)) BernoulliB[k + 1]/(k (k + 1))];
logD[c_] := Sum[gco[c, k] zv^k, {k, 1, ZO + 2}];
Fser[c_] := Normal[Series[(Exp[logD["0"] - logD[c]] - 1)/zv, {zv, 0, ZO}]];
Fa = Fser["a"]; Fm1 = Fser["m1"];
(* the ages are (1/4,3/4) for [a],[b],[ab] and (1/2,1/2) for [-1]  (lem:gammadelta).
   GR_c is expanded ASYMPTOTICALLY at rho = Infinity and only then rho -> -1/z;
   a Taylor expansion at rho = 0 would be wrong. *)
GRser[f1_, f2_] := Normal[Series[Exp[Normal[Series[
      LogGamma[rr + f1] + LogGamma[rr + f2] - Log[rr] - 2 LogGamma[rr], {rr, Infinity, ZO + 1}]] /.
     rr -> -1/zv], {zv, 0, ZO}]];
GRa = GRser[1/4, 3/4]; GRm1 = GRser[1/2, 1/2];
info["F_[a]  z^0..z^3", Normal[Series[Fa, {zv, 0, 3}]]];
info["F_[-1] z^0..z^3", Normal[Series[Fm1, {zv, 0, 3}]]];
check["F_[a], F_[-1] begin 3/16, 1/4 as in rmk:gammadelta(c)",
  (Fa /. zv -> 0) === 3/16 && (Fm1 /. zv -> 0) === 1/4];
check["NON-VACUITY: F_[a] and F_[-1] are nonzero series with " <> ToString[ZO + 1] <> " nonzero coefficients each",
  And @@ Table[Coefficient[Fa, zv, k] =!= 0 && Coefficient[Fm1, zv, k] =!= 0, {k, 0, ZO}]];
check["GR_[a] = 1 + z F_[a] to z^" <> ToString[ZO] <> " (lem:gammadelta reproduced)",
  Normal[Series[GRa - (1 + zv Fa), {zv, 0, ZO}]] === 0];
check["GR_[-1] = 1 + z F_[-1] to z^" <> ToString[ZO],
  Normal[Series[GRm1 - (1 + zv Fm1), {zv, 0, ZO}]] === 0];
check["CONTROL: GR_[a] =!= 1 + z F_[-1]", Normal[Series[GRa - (1 + zv Fm1), {zv, 0, ZO}]] =!= 0];
logCoef[f1_, f2_] := Coefficient[Normal[Series[
     LogGamma[rr + f1] + LogGamma[rr + f2] - Log[rr] - 2 LogGamma[rr], {rr, Infinity, 3}]], Log[rr]];
check["the Log[rho] coefficient of the Stirling combination is f1+f2-1, zero for the true ages (1/4,3/4) and (1/2,1/2)",
  logCoef[1/4, 3/4] === 0 && logCoef[1/2, 1/2] === 0];
check["CONTROL: for the wrong ages (1/4,1/2) it is -1/4, so GR would acquire rho^{-1/4} and not be a z-series",
  logCoef[1/4, 1/2] === -1/4];
(* the exact GR_c, as functions of h *)
GRx[c_, hh_] := Module[{rho = -hh/2}, Switch[c,
   "a", Gamma[rho + 1/4] Gamma[rho + 3/4]/(rho Gamma[rho]^2),
   "m1", Gamma[rho + 1/2]^2/(rho Gamma[rho]^2)]];

section["S5.1  the Beta integral G(s,b) = Int_R (2 cosh c)^{-s} e^{b c} dc, and a NON-VACUOUS quadrature"];
GB[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
check["G(s,0) = Gamma(s/2)^2/(2 Gamma(s)) and G is even in b: exact, symbolic",
  Simplify[GB[ss, 0] - Gamma[ss/2]^2/(2 Gamma[ss])] === 0 && Simplify[GB[ss, bb] - GB[ss, -bb]] === 0];
(* an explicit loop (Table[..., {{s,b}, ...}] is NOT a legal iterator and leaves s, b symbolic);
   every result is tested for being a genuine number *)
gbPairs = {{13/10, 0}, {13/10, 1/2}, {13/10, -1/2}, {17/10, 0}, {17/10, 1/2}, {11/10, 3/10},
   {3/2, 1}, {19/10, 9/10}};
gbOK = True; gbNum = True; gbWorst = 0;
Do[Module[{sv = pr[[1]], bv = pr[[2]], ni, ex, rel},
   ni = NIntegrate[(2 Cosh[c])^(-sv) Exp[bv c], {c, -Infinity, 0, Infinity},
      WorkingPrecision -> 40, PrecisionGoal -> 28, MaxRecursion -> 30];
   ex = N[GB[sv, bv], 40];
   If[! goodNum[ni, 25], gbNum = False; Print["      !! quadrature did not evaluate at ", pr]];
   rel = If[goodNum[ni, 25], Abs[(ni - ex)/ex], 1];
   gbWorst = Max[gbWorst, rel];
   If[! (rel < 10^-25), gbOK = False]], {pr, gbPairs}];
check["NON-VACUITY: all " <> ToString[Length[gbPairs]] <> " quadratures evaluated to numbers (working precision 40; accuracy is tested next)", gbNum];
check["G(s,b) = NIntegrate at all " <> ToString[Length[gbPairs]] <> " (s,b) pairs, worst relative deviation " <> num[gbWorst],
  gbOK && gbNum];
Module[{ni = NIntegrate[(2 Cosh[c])^(-13/10) Exp[c/2], {c, -Infinity, 0, Infinity},
     WorkingPrecision -> 40, PrecisionGoal -> 28]},
  check["CONTROL: the same integral is NOT G(13/10, 6/10) (wrong b), relative gap " <>
    num[Abs[(ni - N[GB[13/10, 6/10], 40])/ni]],
   goodNum[ni, 25] && Abs[(ni - N[GB[13/10, 6/10], 40])/ni] > 10^-3];
  check["CONTROL: it is not G(17/10, 1/2) either (wrong s), relative gap " <>
    num[Abs[(ni - N[GB[17/10, 1/2], 40])/ni]],
   goodNum[ni, 25] && Abs[(ni - N[GB[17/10, 1/2], 40])/ni] > 10^-3]];
admissible[hv_] := Re[-hv] > 0 && Re[1 - hv] > 1/2;   (* G(s,b) converges iff Re s > |Re b| *)
check["G(s,b) converges iff Re s > |Re b|: the three uses below, (s,b) = (-h,0), (1-h,0), (1-h,1/2), are " <>
   "admissible at every h of S5.3 and S6 (" <> ToString[Length[Union[hvsQ, hvsB]]] <> " values, all with -1 < Re h < 0)",
  And @@ Table[admissible[hv] && -1 < Re[hv] < 0, {hv, Union[hvsQ, hvsB]}]];
check["CONTROL: outside the strip (h = 1/10, h = 1/2) the use (s,b) = (-h,0) is NOT admissible",
  ! admissible[1/10] && ! admissible[1/2]];

section["S5.2  prop:master on all THREE steepest-descent contours, exactly"];
(* at y = 0, W_0 = xi^2 - 2; xi = 2 Cosh[v]; the three contours on which arg W_0 is constant *)
W0x[xi_] := xi^2 - 2;
check["xi = 2 Cosh[v]: on v in R, W_0 = 2 Cosh[2v] > 0; on v in i pi + R, W_0 = 2 Cosh[2u] > 0; on v in i pi/2 + R, W_0 = -2 Cosh[2u] < 0.  arg W_0 is constant on each",
  Simplify[W0x[2 Cosh[u]] - 2 Cosh[2 u]] === 0 &&
   Simplify[W0x[2 Cosh[I Pi + u]] - 2 Cosh[2 u]] === 0 &&
   Simplify[W0x[2 Cosh[I Pi/2 + u]] + 2 Cosh[2 u]] === 0];
check["the three critical points of W_0 on those contours are xi = +2, -2, 0, at u = 0",
  Module[{f = 2 Cosh[2 u]}, (D[f, u] /. u -> 0) === 0] &&
   (D[W0x[xi], xi] /. xi -> 0) === 0 && Simplify[2 Cosh[I Pi/2]] === 0];
(* eq:Wy gives the two slice insertions *)
Wy = xi^2 - 2 - ya xi + ym1 + (yb^2 + yab^2 - yb yab xi)/(xi^2 - 4);
check["eq:Wy: d_{y_a}W = -xi and d_{y_{-1}}W = 1 identically, and d_{y_b}W = d_{y_ab}W = 0 AT y = 0 (the polar part is quadratic)",
  Simplify[D[Wy, ya] + xi] === 0 && Simplify[D[Wy, ym1] - 1] === 0 &&
   Simplify[D[Wy, yb] /. {yb -> 0, yab -> 0}] === 0 && Simplify[D[Wy, yab] /. {yb -> 0, yab -> 0}] === 0];
check["with t = (y_b - y_ab)/2, s = (y_b + y_ab)/2 the polar part of eq:Wy is t^2/(xi-2) - s^2/(xi+2)",
  Simplify[(yb^2 + yab^2 - yb yab xi)/(xi^2 - 4) -
     (((yb - yab)/2)^2/(xi - 2) - ((yb + yab)/2)^2/(xi + 2))] === 0];
(* the six exact ratios.  On C0 the (h-1)-power is handled branch-free through W^{h-1} = W^h/W. *)
zz = 2/h;
PiP = GB[-h, 0]/2;                 dm1P = (h/2) GB[1 - h, 0];   daP = -h GB[1 - h, 1/2];
PiM = PiP;                         dm1M = dm1P;                 daM = +h GB[1 - h, 1/2];
(* C0: W = -(2 Cosh 2u), so W^{h-1} = W^h/W = -eps (2 Cosh 2u)^{h-1} with the SAME eps as W^h; eps cancels *)
rat0m1 = Simplify[-h GB[1 - h, 0]/GB[-h, 0]];
rat = {{"C+ (xi=+2)", Simplify[dm1P/PiP], Simplify[daP/PiP]},
       {"C- (xi=-2)", Simplify[dm1M/PiM], Simplify[daM/PiM]},
       {"C0 (xi= 0)", rat0m1, 0}};
check["on C0 the [a]-insertion -xi = -2 I Sinh[u] is ODD in u while W is EVEN, so d_{y_a}Pi = 0 EXACTLY",
  Simplify[(-2 I Sinh[-u]) + (-2 I Sinh[u])] === 0 && Simplify[(2 Cosh[-2 u]) - 2 Cosh[2 u]] === 0];
GRex = {GRx["m1", h], GRx["a", h]};
wbar = {{1, -2}, {1, 2}, {-1, 0}};            (* (w_{-1}, w_a) on C+, C-, C0 *)
pred[w_, GR_] := (w/zz) GR;
Do[Module[{r = rat[[k]], wl = wbar[[k]], e1, e2},
   e1 = FullSimplify[r[[2]] - pred[wl[[1]], GRex[[1]]]];
   e2 = FullSimplify[r[[3]] - pred[wl[[2]], GRex[[2]]]];
   check[r[[1]] <> ": d_{y_{-1}} log Pi(0) = (" <> ToString[wl[[1]]] <> "/z) GR_[-1], EXACTLY", e1 === 0];
   check[r[[1]] <> ": d_{y_a}    log Pi(0) = (" <> ToString[wl[[2]]] <> "/z) GR_[a],  EXACTLY", e2 === 0]], {k, 3}];
check["CONTROL (wrong sign): C+ d_a ratio is NOT (+2/z) GR_[a]", FullSimplify[rat[[1, 3]] - pred[2, GRex[[2]]]] =!= 0];
check["CONTROL (wrong sign): C- d_a ratio is NOT (-2/z) GR_[a]", FullSimplify[rat[[2, 3]] - pred[-2, GRex[[2]]]] =!= 0];
check["CONTROL (wrong sector): C+ d_{-1} ratio is NOT (1/z) GR_[a]", FullSimplify[rat[[1, 2]] - pred[1, GRex[[2]]]] =!= 0];
check["CONTROL (wrong sector): C- d_a ratio is NOT (2/z) GR_[-1]", FullSimplify[rat[[2, 3]] - pred[2, GRex[[1]]]] =!= 0];
check["CONTROL (wrong w): C0 d_{-1} ratio is NOT (+1/z) GR_[-1]", FullSimplify[rat[[3, 2]] - pred[1, GRex[[1]]]] =!= 0];
check["CONTROL (wrong w): C+ d_a ratio is NOT (-1/z) GR_[a]", FullSimplify[rat[[1, 3]] - pred[-1, GRex[[2]]]] =!= 0];
check["NON-VACUITY: the three [a]-ratios are pairwise distinct and only one of them is 0",
  FullSimplify[rat[[1, 3]] - rat[[2, 3]]] =!= 0 && FullSimplify[rat[[1, 3]]] =!= 0 && rat[[3, 3]] === 0];
(* Subtracting the eikonal 1-jet w_c/z (lem:jet0) from the exact ratio (w_c/z) GR_c leaves (w_c/z)(GR_c - 1).
   UNDER (AS) this is d_{y_c} A(0;z) of the thimble's branch; its z-series is the ASYMPTOTIC expansion of GR_c at
   rho = Infinity (S5.0).  The series identities below are lem:gammadelta, checked to z^(ZO-1); lem:gammadelta is
   proved, so they hold at all orders.  The step "ratio - w_c/z IS d_c A" is (AS), and is not checked here. *)
check["C- : (2/z)(GR_[a] - 1) = 2 F_[a] to z^" <> ToString[ZO - 1] <> " (lem:gammadelta).  Under (AS) the left side IS " <>
   "d_{y_a}A(0;z) on the w_a = +2 branch, so this is the identity G = 2 F_[a] of eq:onlygap",
  Normal[Series[(2/zv) (GRa - 1) - 2 Fa, {zv, 0, ZO - 1}]] === 0];
check["C+ : (-2/z)(GR_[a] - 1) = -2 F_[a] (the lem:signinv image, recorded for comparison)",
  Normal[Series[(-2/zv) (GRa - 1) + 2 Fa, {zv, 0, ZO - 1}]] === 0];
check["(1/z)(GR_[-1] - 1) = +F_[-1] (C-, under (AS): the [-1]-jet of the w_{-1} = +1 branches) and " <>
   "(-1/z)(GR_[-1] - 1) = -F_[-1] (C0, recorded for comparison)",
  Normal[Series[(1/zv) (GRm1 - 1) - Fm1, {zv, 0, ZO - 1}]] === 0 &&
   Normal[Series[(-1/zv) (GRm1 - 1) + Fm1, {zv, 0, ZO - 1}]] === 0];
check["CONTROL: C- d_{y_a}A is NOT 2 F_[-1] (wrong sector), and not F_[a] (wrong w)",
  Normal[Series[(2/zv) (GRa - 1) - 2 Fm1, {zv, 0, ZO - 1}]] =!= 0 &&
   Normal[Series[(2/zv) (GRa - 1) - Fa, {zv, 0, ZO - 1}]] =!= 0];

section["S5.3  the ratios by DIRECT quadrature of the contour integrals (no Beta formula used)"];
(* Each contour is parametrised by mu(v), dmu/mu = dv, and W_0 and the [a]-insertion -xi are obtained by
   SUBSTITUTING mu(v) into W_0 = (mu + 1/mu)^2 - 2 and -(mu + 1/mu):  C- : mu = -e^v,  C+ : mu = e^v,  C0 : mu = i e^v.
   Seven quadratures per h.  They carry TWO independent numbers per h: W_0(-mu) = W_0(mu) makes the C+ value and
   [-1]-integrands identical to C-'s (so they are not recomputed) and the C+ [a]-insertion exactly minus C-'s; on
   C0, W_0 = -2 cosh 2v, so W^h = e^{i pi h} |W|^h and the C0 [-1]-ratio is exactly minus C-'s; the C0 [a]-integrand
   is odd.  These relations are checked symbolically below.  The quadratures test the Beta evaluation of the two
   independent ratios, and that C0's [a]-integral is 0.
   Only the C0 [a]-quadrature (exact value 0, so its RELATIVE error estimate cannot converge) is Quiet[]ed, on
   NIntegrate::slwcon/eincr.  Every other quadrature runs unsilenced: a failure to reach PrecisionGoal would emit a
   message, which the final check catches.  The contour is split at v = -6, -1, 0, 1, 6 (needed at complex h). *)
ctrMu = {-Exp[v], Exp[v], I Exp[v]};                                  (* C-, C+, C0 *)
ctrW = Simplify[W0x[# + 1/#], v \[Element] Reals] & /@ ctrMu;
ctrX = Simplify[-(# + 1/#), v \[Element] Reals] & /@ ctrMu;
check["the substituted integrands: W_0 = (2 cosh 2v, 2 cosh 2v, -2 cosh 2v) and -xi = (2 cosh v, -2 cosh v, -2 i sinh v) " <>
   "on (C-, C+, C0): so C+ has the value and [-1]-integrands of C-, its [a]-insertion is minus C-'s, and the C0 " <>
   "[a]-integrand is odd",
  Simplify[TrigToExp[{2 Cosh[2 v], 2 Cosh[2 v], -2 Cosh[2 v]}] - ctrW] === {0, 0, 0} &&
   Simplify[TrigToExp[{2 Cosh[v], -2 Cosh[v], -2 I Sinh[v]}] - ctrX] === {0, 0, 0} && ctrW[[1]] === ctrW[[2]]];
ctr[hv_] := Module[{ipN, ipZ},
  ipN[f_] := NIntegrate[f, {v, -Infinity, -6, -1, 0, 1, 6, Infinity}, WorkingPrecision -> PR,
     PrecisionGoal -> PR - 15, MaxRecursion -> 60];
  ipZ[f_] := Quiet[ipN[f], {NIntegrate::slwcon, NIntegrate::eincr}];
  {ipN[ctrW[[1]]^hv],                                   (* C- value           *)
   ipN[hv ctrW[[1]]^hv/ctrW[[1]]],                      (* C- d_{y_{-1}}      *)
   ipN[hv ctrW[[1]]^hv/ctrW[[1]] ctrX[[1]]],            (* C- d_{y_a}         *)
   ipN[hv ctrW[[2]]^hv/ctrW[[2]] ctrX[[2]]],            (* C+ d_{y_a}         *)
   ipN[ctrW[[3]]^hv],                                   (* C0 value           *)
   ipN[hv ctrW[[3]]^hv/ctrW[[3]]],                      (* C0 d_{y_{-1}}, W^{h-1} = W^h/W, branch-free *)
   ipZ[hv ctrW[[3]]^hv/ctrW[[3]] ctrX[[3]]]}];          (* C0 d_{y_a}, exact value 0 *)
ctrTab = <||>;
Do[Module[{hv = hvsQ[[i]], r, p, dev, allnum},
   r = timed["7 contour quadratures at h = " <> ToString[InputForm[hv]], ctr[hv]]; ctrTab[hv] = r;
   allnum = And @@ (goodNum[#, PR - 5] & /@ r);
   check["h = " <> ToString[InputForm[hv]] <> ": NON-VACUITY -- all 7 contour quadratures evaluated to numbers at " <>
     "working precision " <> ToString[PR] <> " (their accuracy is what the next two checks test)", allnum];
   If[allnum,
    p = N[{pred[1, GRex[[1]]], pred[2, GRex[[2]]], pred[-2, GRex[[2]]], pred[-1, GRex[[1]]]} /. h -> hv, PR];
    dev = Abs[{r[[2]]/r[[1]] - p[[1]], r[[3]]/r[[1]] - p[[2]], r[[4]]/r[[1]] - p[[3]], r[[6]]/r[[5]] - p[[4]]}/p];
    check["h = " <> ToString[InputForm[hv]] <> ": the ratios C-[-1], C-[a], C+[a], C0[-1] match prop:master (TWO " <>
      "independent: C+[a] = -C-[a] and C0[-1] = -C-[-1] exactly), worst relative deviation " <> num[Max[dev]],
     Max[dev] < 10^-20];
    check["h = " <> ToString[InputForm[hv]] <> ": C0's d_{y_a}-ratio is 0 to " <> num[Abs[r[[7]]/r[[5]]]] <>
      " while the C- [a]-ratio has modulus " <> num[Abs[r[[3]]/r[[1]]]],
     Abs[r[[7]]/r[[5]]] < 10^-20 Abs[r[[3]]/r[[1]]] && Abs[r[[3]]/r[[1]]] > 10^-2]]], {i, Length[hvsQ]}];
Module[{hv = hvsQ[[Min[2, Length[hvsQ]]]], r},
  r = ctrTab[hv];
  check["CONTROL: at h = " <> ToString[InputForm[hv]] <> " the C- [a]-ratio is not the wrong sector's (2/z) GR_[-1] (gap " <>
    num[Abs[r[[3]]/r[[1]] - N[pred[2, GRex[[1]]] /. h -> hv, PR]]] <> ")",
   Abs[r[[3]]/r[[1]] - N[pred[2, GRex[[1]]] /. h -> hv, PR]] > 10^-3];
  check["CONTROL: the C0 [-1]-ratio is not the wrong sector's (-1/z) GR_[a] (gap " <>
    num[Abs[r[[6]]/r[[5]] - N[pred[-1, GRex[[2]]] /. h -> hv, PR]]] <> ")",
   Abs[r[[6]]/r[[5]] - N[pred[-1, GRex[[2]]] /. h -> hv, PR]] > 10^-3];
  check["CONTROL (contour sign): the C- [a]-ratio is NOT the C+ prediction (-2/z) GR_[a]; the sign comes from the " <>
    "substitution mu = -e^v, not from a typed-in insertion",
   Abs[r[[3]]/r[[1]] - N[pred[-2, GRex[[2]]] /. h -> hv, PR]] > 10^-2]];

section["S5.4  the eikonal 1-jets from the CRITICAL VALUES, with no integral at all"];
Wl[xs_, yav_, ym1v_] := xs^2 - 2 - yav xs + ym1v;
jetA[xs_] := Simplify[D[2 Log[Wl[xs, ya, 0]/(Wl[xs, ya, 0] /. ya -> 0)], ya] /. ya -> 0];
jetM[xs_] := Simplify[D[2 Log[Wl[xs, 0, ym1]/(Wl[xs, 0, ym1] /. ym1 -> 0)], ym1] /. ym1 -> 0];
crit = {{"xi = -2", -2}, {"xi = +2", 2}, {"xi =  0 branch", ya/2}};
Do[Print["      ", cc[[1]], ": W_sigma = ", InputForm[Simplify[Wl[cc[[2]], ya, 0]]],
    ",  d_{y_a}L = ", InputForm[jetA[cc[[2]]]]], {cc, crit}];
check["W_sigma = 2(1+y_a), 2-2y_a, -2-y_a^2/4 at xi = -2, +2, 0, so d_{y_a}L = +2, -2, 0 exactly (prop:lines(iii))",
  Simplify[Wl[-2, ya, 0] - 2 (1 + ya)] === 0 && Simplify[Wl[2, ya, 0] - (2 - 2 ya)] === 0 &&
   Simplify[Wl[ya/2, ya, 0] - (-2 - ya^2/4)] === 0 &&
   jetA[-2] === 2 && jetA[2] === -2 && Simplify[jetA[ya/2]] === 0];
check["d_{y_{-1}}L = +1, +1, -1 at xi = -2, +2, 0",
  jetM[-2] === 1 && jetM[2] === 1 && jetM[0] === -1];
check["CONTROL: the xi = 0 branch does NOT have d_{y_a}L = -2, and xi = -2 does not have -2",
  Simplify[jetA[ya/2] + 2] =!= 0 && jetA[-2] =!= -2];
check["the saddles stay nondegenerate on the slice: W'' in v is 8-2y_a at v=0, 8+2y_a at v=i pi (rmk:transverse)",
  Module[{Wv = 2 Cosh[2 v] - 2 ya Cosh[v]},
   Simplify[(D[Wv, {v, 2}] /. v -> 0) - (8 - 2 ya)] === 0 &&
    Simplify[(D[Wv, {v, 2}] /. v -> I Pi) - (8 + 2 ya)] === 0]];
check["CONCLUSION of S5.2-S5.4: the branch labels are FORCED -- the xi=-2 contour carries w_a = +2, so under (AS) its d_{y_a}A = 2 F_[a] IS G",
  jetA[-2] === 2 && FullSimplify[rat[[2, 3]] - pred[2, GRex[[2]]]] === 0];

section["S5.5  SCOPE of eq:master on the xi = +-2 contours (resolved against row 5 of B in S8.2b)"];
wch = {{2, 2, 2, 1}, {2, -2, -2, 1}, {-2, 2, -2, 1}, {-2, -2, 2, 1}, {0, 0, 0, -1}};  (* ([a],[b],[ab],[-1]) *)
check["the character vectors in the column order ([a],[b],[ab],[-1]) of B (5.81) used from here on are " <>
   "EXACTLY those of S0 (order ([-1],[a],[b],[ab])), reordered",
  wch === wAll[[All, {2, 3, 4, 1}]]];
check["CONTROL: the reordering ([a],[ab],[b],[-1]) does NOT reproduce them",
  wch =!= wAll[[All, {2, 4, 3, 1}]]];
check["on the xi=+-2 contours the naive [b] and [ab] entries are 0, because d_{y_b}W = d_{y_ab}W = 0 at y = 0",
  Simplify[D[Wy, yb] /. {yb -> 0, yab -> 0}] === 0 && Simplify[D[Wy, yab] /. {yb -> 0, yab -> 0}] === 0];
check["but 0 is NOT w^{(alpha)}_[b] for any alpha <= 4 (those are +-2); it is the CLUSTER AVERAGE (w1+w2)/2 = (2,0,0,1) resp. (w3+w4)/2 = (-2,0,0,1)",
  And @@ Table[wch[[al, 2]] =!= 0, {al, 4}] &&
   (wch[[1]] + wch[[2]])/2 === {2, 0, 0, 1} && (wch[[3]] + wch[[4]])/2 === {-2, 0, 0, 1}];
check["inside a cluster the [a] and [-1] entries AGREE and the [b],[ab] entries differ: the cluster average reads the branch value in exactly the two SLICE directions",
  wch[[1, 1]] === wch[[2, 1]] && wch[[1, 4]] === wch[[2, 4]] && wch[[1, 2]] =!= wch[[2, 2]] &&
   wch[[3, 1]] === wch[[4, 1]] && wch[[3, 4]] === wch[[4, 4]] && wch[[3, 2]] =!= wch[[4, 2]]];
note["RECORD (S8.2b): on xi = +2 the derivative along the NON-pinching transverse direction (d_b + d_ab) exists and"];
note["is 0; along the PINCHING direction (d_b - d_ab) the real contour integral is not differentiable, and its two"];
note["one-sided derivatives are the two cluster values, i.e. (q_[b], q_[ab]) = (2,-2) and (-2,2): the characters w^(3),"];
note["w^(4).  Row 5 of B is one of them.  So eq:master holds on the xi = +-2 contours for the two analytic branches"];
note["through the pinch, not for the real contour integral, whose naive value 0 is their average."];
note["On the xi = 0 contour everything is regular (S8.4) and eq:master holds as printed:"];
check["on the xi = 0 contour the COMPUTED 1-jet vector (q_[a], q_[b], q_[ab], q_[-1]), with q_c = z ratio_c/GR_c from S5.2 " <>
   "and the [b],[ab] insertions d_{y_b}W = d_{y_ab}W = 0 at y = 0, is the character w^(5) of S0, reordered",
  Module[{qa = FullSimplify[zz rat[[3, 3]]/GRex[[2]]], qm = FullSimplify[zz rat[[3, 2]]/GRex[[1]]],
     qb = Simplify[D[Wy, yb] /. {yb -> 0, yab -> 0}], qab = Simplify[D[Wy, yab] /. {yb -> 0, yab -> 0}]},
   {qa, qb, qab, qm} === wAll[[5, {2, 3, 4, 1}]]]];

(* ============================================================================================
   S5.6  (AS)(a') AND ITS CONSEQUENCE: THE C- THIMBLE SOLVES THE CLOSED 3x3 SLICE SYSTEM
   ============================================================================================ *)
section["S5.6  the restricted cor:pf, checked directly: the C- thimble solves the closed 3x3 slice system off the origin"];
(* On the slice, lem:mirrorA (S1) gives K_2, K_3 in closed form, and y_a = K_2 + K_3, y_{-1} = K_2 K_3 + 2 (S1).
   Pi_-(tau) = int_R W^h dv with W obtained by SUBSTITUTING mu = -e^v into W = (mu + 1/mu)^2 - y_a (mu + 1/mu) + y_{-1} - 2.
   Its y-derivatives are taken under the integral sign ((AS)(a')) and converted to tau-derivatives by the chain rule;
   the residual of
        z d_g d_h Pi = C^0_gh Pi/z + sum_{k in {[-1],[a]}} C^k_gh(tau) d_k Pi,     g,h in {[-1],[a]},  z = 2/h,
   is compared with the size of its terms, with the S0 structure constants (their [b],[ab] components vanish on the
   slice, S2, so the transverse derivatives of Pi never enter).  A one-sided difference quotient in tau_a, with no
   differentiation under the integral sign, checks (a') at the same points. *)
K2sl = 2 Cos[3 Pi/4 - ta/(2 Sqrt[2]) - tm1/4]; K3sl = 2 Cos[Pi/4 - ta/(2 Sqrt[2]) + tm1/4];
check["the closed forms of K_2, K_3 used here are those of S1 (lem:mirrorA) on the slice",
  Simplify[{K2sl, K3sl} - (Ktau[[{2, 3}]] /. slice0)] === {0, 0}];
ySl = {K2sl + K3sl, K2sl K3sl + 2};  ttSl = {tm1, ta};
JySl = Table[D[ySl[[c]], ttSl[[g]]], {c, 2}, {g, 2}];
HySl = Table[D[ySl[[c]], ttSl[[g]], ttSl[[k]]], {c, 2}, {g, 2}, {k, 2}];
WmuY[m_, y1_, y2_] := (m + 1/m)^2 - y1 (m + 1/m) + y2 - 2;
WCm = Simplify[WmuY[-Exp[v], YA, YM1], v \[Element] Reals];
insCm = Simplify[{D[WmuY[mu, YA, YM1], YA], D[WmuY[mu, YA, YM1], YM1]} /. mu -> -Exp[v], v \[Element] Reals];
check["on C- the substitution gives W = 2 cosh 2v + 2 y_a cosh v + y_{-1} and the insertions (d_{y_a}W, d_{y_{-1}}W) = (2 cosh v, 1)",
  Simplify[TrigToExp[2 Cosh[2 v] + 2 YA Cosh[v] + YM1] - WCm] === 0 && Simplify[TrigToExp[{2 Cosh[v], 1}] - insCm] === {0, 0}];
iuSl[f_, wp_] := NIntegrate[f, {v, -Infinity, -6, -1, 0, 1, 6, Infinity}, WorkingPrecision -> wp,
   PrecisionGoal -> wp - 13, MaxRecursion -> 40];
slJets[pt_, hv_] := Module[{sub = Thread[ttSl -> pt], yv, Wn, P, Py, Pyy, J, H},
  yv = N[ySl /. sub, 60]; J = N[JySl /. sub, 60]; H = N[HySl /. sub, 60];
  Wn = WCm /. {YA -> yv[[1]], YM1 -> yv[[2]]};
  P = iuSl[Wn^hv, 45];
  Py = Table[hv iuSl[Wn^(hv - 1) insCm[[c]], 45], {c, 2}];
  Pyy = Table[hv (hv - 1) iuSl[Wn^(hv - 2) insCm[[c]] insCm[[d]], 45], {c, 2}, {d, 2}];
  {P, Table[Sum[J[[c, g]] Py[[c]], {c, 2}], {g, 2}],
   Table[Sum[J[[c, g]] J[[d, k]] Pyy[[c, d]], {c, 2}, {d, 2}] + Sum[H[[c, g, k]] Py[[c]], {c, 2}], {g, 2}, {k, 2}],
   yv, Join[{P}, Py, Flatten[Pyy]]}];
slRes[jt_, pt_, zv_, pert_] := Module[{sub = Join[Thread[ttSl -> pt], slice0], Cn, terms},
  Cn = Table[N[Cup[g, h, k] /. sub, 50], {g, 2}, {h, 2}, {k, 2}];
  Cn[[2, 2, 1]] += pert;                                  (* C^{[-1]}_{[a][a]} *)
  terms = Table[{zv jt[[3, g, hh]], C0mat[[g, hh]] jt[[1]]/zv, Sum[Cn[[g, hh, k]] jt[[2, k]], {k, 2}]}, {g, 2}, {hh, 2}];
  Max[Table[Abs[terms[[g, hh, 1]] - terms[[g, hh, 2]] - terms[[g, hh, 3]]]/Max[Abs[terms[[g, hh]]]], {g, 2}, {hh, 2}]]];
Do[Module[{jt, r0, r1, r2, e = 10^-12, Pp, P0, fd, tag},
   tag = "(tau_{-1}, tau_a) = " <> ToString[pt, InputForm] <> ", h = " <> ToString[InputForm[hv]];
   jt = timed["C- slice jets at " <> tag, slJets[pt, hv]];
   check[tag <> ": NON-VACUITY -- the 7 jet quadratures evaluated to numbers, at a slice point with (y_a, y_{-1}) = " <>
     StringRiffle[num /@ jt[[4]], ", "] <> " (off the origin)",
    And @@ (goodNum[#, 40] & /@ jt[[5]]) && Min[Abs[jt[[4]]]] > 10^-2];
   r0 = slRes[jt, pt, 2/hv, 0]; r1 = slRes[jt, pt, 2/hv, 1/10]; r2 = slRes[jt, pt, 1/hv, 0];
   check[tag <> ": the C- thimble SOLVES the closed 3x3 slice system (all three (g,h)), relative residual " <> num[r0],
    r0 < 10^-30];
   check[tag <> ": CONTROL -- with C^{[-1]}_{[a][a]} + 1/10 the residual is " <> num[r1], r1 > 10^-3];
   check[tag <> ": CONTROL -- with z = 1/h instead of 2/h (i.e. W^{1/z}) the residual is " <> num[r2], r2 > 10^-2];
   Pp = Module[{yv = N[ySl /. Thread[ttSl -> pt + {0, e}], 80]}, iuSl[(WCm /. {YA -> yv[[1]], YM1 -> yv[[2]]})^hv, 60]];
   P0 = Module[{yv = N[ySl /. Thread[ttSl -> pt], 80]}, iuSl[(WCm /. {YA -> yv[[1]], YM1 -> yv[[2]]})^hv, 60]];
   fd = Abs[((Pp - P0)/e - jt[[2, 2]])/jt[[2, 2]]];
   check[tag <> ": (a') -- the forward difference quotient of Pi_- in tau_a (step 1e-12, no differentiation under the " <>
     "integral sign) agrees with the insertion value, relative deviation " <> num[fd], fd < 10^-9]],
  {pt, {{1/7, 1/5}, {-1/6, 1/4}}}, {hv, {-1/2, -3/10 + I/5}}];

(* ============================================================================================
   S6.  ROUTE 2: ROW 1 OF B = main_D.tex (5.81)
   ============================================================================================ *)
section["S6.1  B = main_D.tex (5.81): invertible, and the q-table"];
(* B = main_D.tex (5.81), verify-BetaSum.wls l. 126-147, identical up to white space and the renaming
   h -> hh, zz -> zw.  Columns ([a],[b],[ab],[-1],unit); rows = the 1-jets of Pi_1..Pi_5. *)
Bx[hh_] := Module[{nz = hh/2, zw = 2/hh}, {
  {-Exp[-4 I Pi nz] Gamma[1/4 - nz] Gamma[3/4 - nz]/(4 Gamma[-2 nz]),
   -I 2^(2 nz - 3/2) Exp[-4 I Pi nz] Cos[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   -I 2^(2 nz - 3/2) Exp[-4 I Pi nz] Cos[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   -Exp[-4 I Pi nz] Gamma[1/2 - nz]^2/(8 Gamma[-2 nz]),
   Sqrt[Pi] 2^(2 nz - 2) Exp[-4 I Pi nz] Gamma[-nz]/(zw Gamma[1/2 - nz])},
  {-I Sqrt[Pi] 2^(2 nz - 1/2) Gamma[2 nz + 1]/((1 + Exp[4 I Pi nz]) Gamma[2 nz + 1/2]), 0, 0,
   -I 4^(nz - 1) Exp[-3 I Pi nz] Gamma[1/2 - nz] Gamma[1 + nz]/Sqrt[Pi],
   4^(nz - 1) Exp[-3 I Pi nz] Gamma[nz + 1/2] Gamma[-nz]/(Sqrt[Pi] zw)},
  {-I Sqrt[Pi] 2^(2 nz - 1/2) Gamma[2 nz + 1]/((1 + Exp[4 I Pi nz]) Gamma[2 nz + 1/2]), 0, 0,
   I 4^(nz - 1) Exp[-I Pi nz] Gamma[1/2 - nz] Gamma[1 + nz]/Sqrt[Pi],
   (-I)^(2 nz) 4^(nz - 1) Gamma[nz + 1/2] Gamma[-nz]/(Sqrt[Pi] zw)},
  {Gamma[1/4 - nz] Gamma[3/4 - nz]/(4 Gamma[-2 nz]),
   -I 2^(2 nz - 3/2) Cos[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   I 2^(2 nz - 3/2) Cos[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   -Gamma[1/2 - nz]^2/(8 Gamma[-2 nz]),
   Sqrt[Pi] 2^(2 nz - 2) Gamma[-nz]/(zw Gamma[1/2 - nz])},
  {Gamma[1/4 - nz] Gamma[3/4 - nz]/(4 Gamma[-2 nz]),
   -2^(2 nz - 3/2) Sin[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   2^(2 nz - 3/2) Sin[2 Pi nz] Gamma[1/2 - 2 nz] Gamma[2 nz + 1]/Sqrt[Pi],
   -Gamma[1/2 - nz]^2/(8 Gamma[-2 nz]),
   Sqrt[Pi] 2^(2 nz - 2) Gamma[-nz]/(zw Gamma[1/2 - nz])}}];
PB = 60; grOf = {"a", "a", "a", "m1"};
Do[Module[{hv = hvsB[[i]], B, d, sv},
   B = N[Bx[hv], PB]; d = Abs[Det[B]]/Max[Abs[Flatten[B]]]^5; sv = Last[SingularValueList[B]];
   check["h = " <> ToString[InputForm[hv]] <> ": B invertible, scaled |det| = " <> num[d] <>
     ", least singular value = " <> num[sv] <> ", rank " <> ToString[MatrixRank[B, Tolerance -> 10^-30]],
    goodNum[d, 30] && d > 10^-8 && MatrixRank[B, Tolerance -> 10^-30] === 5]], {i, Length[hvsB]}];
QT = Table[Module[{B = N[Bx[hv], PB]},
    Table[B[[j, c]]/(B[[j, 5]] N[GRx[grOf[[c]], hv], PB]), {j, 5}, {c, 4}]], {hv, hvsB}];
check["NON-VACUITY: every entry of the q-table is a finite number at >= 40 digits",
  And @@ (goodNum[#, 40] & /@ Flatten[QT])];
Print["      q[j,c] at h = ", InputForm[hvsB[[Min[3, Length[hvsB]]]]], " (columns [a],[b],[ab],[-1]):"];
Do[Print["        j = ", j, ":  ", StringRiffle[num /@ QT[[Min[3, Length[hvsB]], j]], ",  "]], {j, 5}];
check["q[1,[a]] = 2 and q[1,[-1]] = 1 at all " <> ToString[Length[hvsB]] <> " values of h",
  And @@ Table[Abs[QT[[i, 1, 1]] - 2] < 10^-40 && Abs[QT[[i, 1, 4]] - 1] < 10^-40, {i, Length[hvsB]}]];
check["q[4,*] = (-2,*,*,1) and q[5,*] = w^(4) = (-2,-2,2,1) exactly, a genuine character (its [b],[ab] entries are the " <>
   "ONE-SIDED derivatives of Pi_5 in the pinching direction, S8.2b)",
  And @@ Table[Abs[QT[[i, 4, 1]] + 2] < 10^-40 && Abs[QT[[i, 4, 4]] - 1] < 10^-40 &&
     Max[Abs[QT[[i, 5]] - wch[[4]]]] < 10^-40, {i, Length[hvsB]}]];
check["the [b],[ab] entries of row 1 equal -2 I Cot(pi h), NOT the cluster-average value 0",
  And @@ Table[Abs[QT[[i, 1, 2]] + 2 I Cot[Pi hvsB[[i]]]] < 10^-36 &&
     Abs[QT[[i, 1, 3]] + 2 I Cot[Pi hvsB[[i]]]] < 10^-36 && Abs[QT[[i, 1, 2]]] > 10^-3, {i, Length[hvsB]}]];
check["CONTROL: q[1,*] is not equal to any one of the five characters",
  And @@ Table[! Or @@ Table[Max[Abs[QT[[i, 1]] - wch[[al]]]] < 10^-30, {al, 5}], {i, Length[hvsB]}]];

section["S6.2  gamma_1 = [0,-1] is EXACTLY half the xi = -2 thimble"];
W0mu[mu_] := (mu + 1/mu)^2 - 2;
check["on gamma_1, mu = -e^u (u from -Infinity to 0), SUBSTITUTION gives xi = -2 cosh u, W_0 = 2 cosh 2u > 0 and the " <>
   "[a]-insertion -xi = +2 cosh u: gamma_1 lies in the steepest-descent contour C- through xi = -2",
  Simplify[{(mu + 1/mu) + 2 Cosh[u], W0mu[mu] - 2 Cosh[2 u], -(mu + 1/mu) - 2 Cosh[u]} /. mu -> -Exp[u],
    u \[Element] Reals] === {0, 0, 0}];
check["CONTROL: on mu = +e^u (gamma_5) the same substitution gives xi = +2 cosh u and the insertion -2 cosh u, NOT " <>
   "+2 cosh u: the check above distinguishes gamma_1 from gamma_5",
  Simplify[{(mu + 1/mu) - 2 Cosh[u], -(mu + 1/mu) + 2 Cosh[u]} /. mu -> Exp[u], u \[Element] Reals] === {0, 0} &&
   Simplify[(-(mu + 1/mu) - 2 Cosh[u]) /. mu -> Exp[u], u \[Element] Reals] =!= 0];
note["The involution mu -> 1/mu fixes xi = mu + 1/mu, hence W_0 and both insertions (1 and -xi), by construction."];
check["the involution maps gamma_1 (mu = -e^u, u < 0) onto the rest of C- (mu = -e^{-u}), and its fixed point mu = -1 " <>
   "is the critical point of W_0, with W_0 = 2",
  Simplify[(1/mu /. mu -> -Exp[u]) + Exp[-u]] === 0 &&
   (D[W0mu[mu], mu] /. mu -> -1) === 0 && (W0mu[mu] /. mu -> -1) === 2];
Module[{arg1, arg2},
  arg1 = Table[Arg[N[W0mu[-t], 30]], {t, 1/10, 9/10, 1/10}];               (* gamma_1 = [0,-1] *)
  arg2 = Table[Arg[N[W0mu[t Exp[-3 I Pi/4]], 30]], {t, 1/10, 9/10, 1/10}]; (* gamma_2 = [0,kappa_2^{-1}] *)
  check["NON-VACUITY: arg W_0 is CONSTANT along gamma_1, spread " <> num[Max[arg1] - Min[arg1]] <>
    " over 9 sample points (arg W_0 happens to be constant on gamma_2 as well, so that is NOT used as a control)",
   And @@ (goodNum[#, 20] & /@ Join[arg1, arg2]) && Max[arg1] - Min[arg1] < 10^-20]];
(* the halving, by two DIFFERENT parametrisations; the insertion's invariance under the involution is what it needs *)
itT[f_] := NIntegrate[f, {t, 0, 1}, WorkingPrecision -> 40, PrecisionGoal -> 30, MaxRecursion -> 40];
iuT[f_] := NIntegrate[f, {u, -Infinity, 0, Infinity}, WorkingPrecision -> 40, PrecisionGoal -> 30, MaxRecursion -> 40];
Module[{hv = -1/3, Wu, Xu, Ou, val1, a1, full0, fulla, odd1, oddfull},
  Wu = Simplify[W0mu[-Exp[u]], u \[Element] Reals];
  Xu = Simplify[-(mu + 1/mu) /. mu -> -Exp[u], u \[Element] Reals];
  Ou = Simplify[(mu - 1/mu) /. mu -> -Exp[u], u \[Element] Reals];
  val1 = itT[W0mu[-t]^hv/t];                                   (* gamma_1 as mu = -t, dmu/mu = dt/t *)
  a1 = hv itT[W0mu[-t]^(hv - 1) (-((-t) + 1/(-t)))/t];
  full0 = iuT[Wu^hv];                                          (* all of C- as mu = -e^u, u in R *)
  fulla = hv iuT[Wu^(hv - 1) Xu];
  odd1 = hv itT[W0mu[-t]^(hv - 1) ((-t) - 1/(-t))/t];          (* insertion mu - 1/mu, REVERSED by the involution *)
  (* a vanishing integral (odd integrand): its RELATIVE error estimate cannot converge; the value is tested *)
  oddfull = Quiet[hv iuT[Wu^(hv - 1) Ou], {NIntegrate::slwcon, NIntegrate::eincr, NIntegrate::ncvb}];
  check["NON-VACUITY: the six halving quadratures evaluated to numbers (working precision 40)",
   And @@ (goodNum[#, 35] & /@ {val1, a1, full0, fulla, odd1, oddfull})];
  check["HALVING by two DIFFERENT parametrisations at h = -1/3: gamma_1 as mu = -t, t in (0,1], against all of C- as " <>
    "mu = -e^u, u in R: 2 Pi_1/Pi_- - 1 = " <> num[2 val1/full0 - 1] <> " and 2 d_a Pi_1/d_a Pi_- - 1 = " <> num[2 a1/fulla - 1],
   Abs[2 val1/full0 - 1] < 10^-25 && Abs[2 a1/fulla - 1] < 10^-25];
  check["CONTROL: for the insertion mu - 1/mu, which the involution REVERSES, the halving FAILS: over C- it is 0 (" <>
    num[Abs[oddfull]] <> ") while over gamma_1 it is " <> num[Abs[odd1]],
   Abs[oddfull] < 10^-20 && Abs[odd1] > 10^-2]];

section["S6.3  the [a]- and [-1]-jets of Pi_1 by a genuine mu-quadrature on gamma_1 = [0,-1] (endpoint period: -1 < Re h < 0)"];
gamQ[hv_, sgn_] := gamQ[hv, sgn] = Module[{m = sgn t},       (* gamma = [0, sgn]: mu = sgn t, dmu/mu = dt/t *)
   {itT[W0mu[m]^hv/t], hv itT[W0mu[m]^(hv - 1) (-(m + 1/m))/t], hv itT[W0mu[m]^(hv - 1)/t]}];
Do[Module[{hv = hvsB[[i]], g1, g5, pa, pm, da, dm, d5},
   g1 = gamQ[hv, -1]; g5 = gamQ[hv, 1];
   check["h = " <> ToString[InputForm[hv]] <> ": NON-VACUITY -- the six mu-quadratures on gamma_1 and gamma_5 evaluated " <>
     "to numbers (working precision 40)", And @@ (goodNum[#, 35] & /@ Join[g1, g5])];
   pa = N[pred[2, GRex[[2]]] /. h -> hv, 40]; pm = N[pred[1, GRex[[1]]] /. h -> hv, 40];
   da = Abs[g1[[2]]/g1[[1]]/pa - 1]; dm = Abs[g1[[3]]/g1[[1]]/pm - 1]; d5 = Abs[g5[[2]]/g5[[1]]/pa - 1];
   check["h = " <> ToString[InputForm[hv]] <> ": on gamma_1, d_{y_a} log Pi_1(0) = (2/z) GR_[a] and d_{y_{-1}} log Pi_1(0) = " <>
     "(1/z) GR_[-1], relative deviations " <> num[da] <> ", " <> num[dm], da < 10^-25 && dm < 10^-25];
   check["h = " <> ToString[InputForm[hv]] <> ": CONTROL -- the same mu-quadrature on gamma_5 = [0,1] FAILS the gamma_1 " <>
     "[a]-prediction (relative gap " <> num[d5] <> "; it gives -(2/z) GR_[a])", d5 > 1]], {i, Min[4, Length[hvsB]]}];
Module[{hv = hvsB[[1]], g1 = gamQ[hvsB[[1]], -1]},
  check["CONTROL: the gamma_1 [a]-ratio is not the wrong sector's (2/z) GR_[-1]",
   Abs[g1[[2]]/g1[[1]] - N[pred[2, GRex[[1]]] /. h -> hv, 40]] > 10^-3]];

section["S6.4  row 1 of B, and 2*(row 1) versus the peeling combination T-"];
note["Row 1 of B gives G by the SAME computation as S5.2: q[1,[a]] = 2 (S6.1) is w_a = +2, and (2/z)(GR_[a] - 1) = 2 F_[a]"];
note["is the series identity checked in S5.2 (row 4 has q[4,[a]] = -2, S6.1).  It is a second evaluation of the xi = -2"];
note["thimble, not an independent route: S6.2 shows that 2 Pi_1 IS that thimble."];
Do[Module[{hv = hvsB[[i]], B, p, cc, dev, B0, dB0, dB},
   B = N[Bx[hv], PB]; p = N[Exp[-2 Pi I hv], PB];
   cc = (1 - p) B[[2]] + p (1 - p) B[[3]] + p^2 (1 - p) B[[4]] + p^2 (1 + p) B[[5]];
   dev = Max[Abs[2 B[[1]] - cc]]/Max[Abs[cc]];
   check["h = " <> ToString[InputForm[hv]] <> ": 2*(row 1) and T- are DIFFERENT 1-jets, relative deviation " <> num[dev],
    goodNum[dev, 30] && dev > 10^-10];
   check["h = " <> ToString[InputForm[hv]] <> ": but they agree EXACTLY in the value and in the [a] and [-1] columns",
    Max[Abs[(2 B[[1]] - cc)[[{1, 4, 5}]]]]/Max[Abs[cc]] < 10^-30];
   check["h = " <> ToString[InputForm[hv]] <> ": they differ ONLY in [b],[ab], where T- is exactly 0 and 2*(row 1) is not",
    Max[Abs[cc[[{2, 3}]]]] < 10^-45 && Min[Abs[B[[1, {2, 3}]]]] > 10^-3];
   B0 = B; B0[[1, 2]] = 0; B0[[1, 3]] = 0;
   dB0 = Abs[Det[B0]]/Max[Abs[Flatten[B0]]]^5; dB = Abs[Det[B]]/Max[Abs[Flatten[B]]]^5;
   check["h = " <> ToString[InputForm[hv]] <> ": so B (as printed) is invertible ONLY because of those two entries: with row 1's " <>
     "[b],[ab] entries set to 0, B is singular (scaled |det| " <> num[dB0] <> ", against " <> num[dB] <> " for B)",
    dB0 < 10^-30 && dB > 10^-8]], {i, Min[3, Length[hvsB]]}];

(* ============================================================================================
   S7.  ROUTE 3: THE SLICE TRANSPORT RECURSION FROM THE STRUCTURE CONSTANTS ALONE
   ============================================================================================ *)
section["S7.1  the SLICE TRANSPORT RECURSION from the structure constants alone (no period, no Gamma)"];
(* McKay / root data: verify-JKallB.wls l. 566-571 (verbatim; nG = 8 as in S0) *)
chiMainD = {{1, -1, -1, 1, 1}, {0, 0, 0, -2, 2}, {-1, 1, -1, 1, 1}, {-1, -1, 1, 1, 1}, {1, 1, 1, 1, 1}};
clSizeD = {2, 2, 2, 1, 1};
chiQD = chiMainD[[2]]; dimRep = chiMainD[[1 ;; 4, 5]];
GmD = Table[KroneckerDelta[i, j] - KroneckerDelta[i, j + 1] + KroneckerDelta[i, 3] KroneckerDelta[j, 4], {i, 4}, {j, 4}];
CmatD = Transpose[GmD] . GmD;
posRootsD = Select[Tuples[Range[0, 2], 4], # . CmatD . # == 2 &];
check["transcription check: character table orthogonal, C = G^T G is the D4 Cartan matrix with node 2 central, McKay relation holds, 12 positive roots with highest root (1,2,1,1)",
  Table[Sum[clSizeD[[g]] chiMainD[[v, g]] chiMainD[[w, g]], {g, 5}], {v, 5}, {w, 5}] === nG IdentityMatrix[5] &&
   CmatD === {{2, -1, 0, 0}, {-1, 2, -1, -1}, {0, -1, 2, 0}, {0, -1, 0, 2}} &&
   Table[Sum[clSizeD[[g]] (2 - chiQD[[g]]) chiMainD[[v, g]] chiMainD[[w, g]], {g, 5}]/nG, {v, 4}, {w, 4}] === CmatD &&
   Length[posRootsD] === 12 && MemberQ[posRootsD, {1, 2, 1, 1}]];
(* Dmat = eq:BG_D4 as printed at verify-JKallB.wls l. 584-585, with h8 = i/(2 sqrt2) of l. 581 and iQ8 = I *)
h8 = I/(2 Sqrt[2]);
Dmat = {{h8, -h8, -h8, I/4}, {0, 0, 0, -I/2}, {-h8, h8, -h8, I/4}, {-h8, -h8, h8, I/4}};
check["transcription check: the orbifold point is REGULAR -- m_beta = beta.dimRep lies in 1..7 for all 12 roots, so no cot is singular at tau = 0",
  And @@ Table[1 <= b . dimRep <= 7, {b, posRootsD}]];
lamOfD[b_] := Simplify[-(Transpose[Dmat] . b)/I];       (* l_{beta,al} = I lam ; eq:potform *)
alg[e_] := RootReduce[FunctionExpand[e]];
trunc[e_, d_] := Sum[Coefficient[Expand[e /. {t1 -> sg t1, t2 -> sg t2, t3 -> sg t3, t4 -> sg t4}], sg, p], {p, 0, d}];
hom[e_, d_] := Coefficient[Expand[e /. {t1 -> sg t1, t2 -> sg t2}], sg, d];
(* Cot[theta_beta/2] expanded at the REGULAR point Pi m/8, term by term (no Series::ztest1) *)
cotSer[m_, lin_, d_] := trunc[Expand[Normal[Series[Cot[Pi m/8 + XX/2], {XX, 0, d}]] /. XX -> lin], d];
etaXd = {1/4, 1/4, 1/4, 1/8};
WW = MM + 1;
(* --- (a) the FULL four-variable structure constants at low degree: transcription checks --- *)
tau4 = {t1, t3, t4, t2};      (* tau order in Dmat's columns is ([a],[b],[ab],[-1]) *)
lin4[b_] := Simplify[(b . (Dmat . tau4))/I];
DW = 4;
cot4 = Table[Module[{b = posRootsD[[r]]},
    trunc[Expand[Normal[Series[Cot[Pi (b . dimRep)/8 + XX/2], {XX, 0, DW}]] /. XX -> lin4[b]], DW]],
   {r, Length[posRootsD]}];
lamP = lamOfD /@ posRootsD;
Cfull = timed["the full structure constants to tau-degree " <> ToString[DW],
   Table[Collect[Expand[trunc[-Sum[lamP[[r, al]] lamP[[r, be]] lamP[[r, ga]] cot4[[r]],
       {r, Length[posRootsD]}]/etaXd[[ga]], DW]], {t1, t2, t3, t4}, alg], {al, 4}, {be, 4}, {ga, 4}]];
C0full = Table[8 etaXd[[al]] KroneckerDelta[al, be], {al, 4}, {be, 4}];
C0deg = Table[Cfull[[al, be, ga]] /. {t1 -> 0, t2 -> 0, t3 -> 0, t4 -> 0}, {al, 4}, {be, 4}, {ga, 4}];
(* the class algebra of 2D_4 = Q8: K_[a]^2 = 2 K_1 + 2 K_[-1], K_[a]K_[b] = 2 K_[ab],
   K_[a]K_[-1] = K_[a], K_[-1]^2 = K_1.  Order ([a],[b],[ab],[-1]); the unit column is C^0.  *)
classAlg = {{{0, 0, 0, 2}, {0, 0, 2, 0}, {0, 2, 0, 0}, {1, 0, 0, 0}},
            {{0, 0, 2, 0}, {0, 0, 0, 2}, {2, 0, 0, 0}, {0, 1, 0, 0}},
            {{0, 2, 0, 0}, {2, 0, 0, 0}, {0, 0, 0, 2}, {0, 0, 1, 0}},
            {{1, 0, 0, 0}, {0, 1, 0, 0}, {0, 0, 1, 0}, {0, 0, 0, 0}}};
classUnit = {{2, 0, 0, 0}, {0, 2, 0, 0}, {0, 0, 2, 0}, {0, 0, 0, 1}};
check["transcription check: the DEGREE-0 algebra is exactly the class algebra of 2D_4 (K_a^2 = 2K_1 + 2K_{-1}, K_a K_b = 2 K_ab, K_a K_{-1} = K_a, K_{-1}^2 = K_1)",
  C0deg === classAlg && C0full === classUnit];
Module[{bad = 0, nontriv = 0, CF},
  CF = Table[Which[al <= 4 && be <= 4 && ga <= 4, Cfull[[al, be, ga]],
      al <= 4 && be <= 4 && ga === 5, C0full[[al, be]],
      al === 5, If[be === ga, 1, 0], True, If[al === ga, 1, 0]], {al, 5}, {be, 5}, {ga, 5}];
  Do[With[{lhs = trunc[Expand[Sum[CF[[al, be, mu]] CF[[mu, ga, de]], {mu, 5}]], DW],
           rhs = trunc[Expand[Sum[CF[[be, ga, mu]] CF[[al, mu, de]], {mu, 5}]], DW]},
     If[Collect[Expand[lhs - rhs], {t1, t2, t3, t4}, alg] =!= 0, bad++];
     If[lhs =!= 0, nontriv++]], {al, 4}, {be, 4}, {ga, 4}, {de, 5}];
  check["transcription check: WDVV / associativity through tau-degree " <> ToString[DW] <> ": " <> ToString[bad] <>
    " violations out of " <> ToString[nontriv] <> " of the 320 quadruples with a nonzero side", bad === 0 && nontriv > 100]];
Module[{uu = {ua, ub, uab, um1}, eqs, sols},
  eqs = Flatten[Table[uu[[g]] uu[[h]] - C0full[[g, h]] - Sum[C0deg[[g, h, k]] uu[[k]], {k, 4}], {g, 4}, {h, g, 4}]];
  sols = uu /. Solve[Thread[eqs == 0], uu];
  check["transcription check: the DEGREE-0 eikonal has EXACTLY the five character vectors as solutions",
   Sort[sols] === Sort[wch]];
  check["CONTROL: w^(1) + (0,0,0,1) is not a solution of the degree-0 eikonal",
   (eqs /. Thread[uu -> wch[[1]] + {0, 0, 0, 1}]) =!= ConstantArray[0, Length[eqs]]]];
(* --- cross-check of the two INDEPENDENT transcriptions: S0 (verify-JKpullback.wls + eq:Mdict; tau order
   ([-1],[a],[b],[ab]), variables tm1, ta, tb, tab) against this one (verify-JKallB.wls l. 566-585; order
   ([a],[b],[ab],[-1]), variables t1, t3, t4, t2) --- *)
permD = {2, 3, 4, 1};             (* index here -> index in S0 *)
varS0 = {t2, t1, t3, t4};         (* the variable here of S0's tau_[-1], tau_[a], tau_[b], tau_[ab] *)
zero4 = {t1 -> 0, t2 -> 0, t3 -> 0, t4 -> 0};
jetCmp[sgn_] := Module[{bad0 = 0, bad1 = 0},
   Do[If[RootReduce[(Cfull[[i, j, k]] /. zero4) - Cup0[[permD[[i]], permD[[j]], permD[[k]]]]] =!= 0, bad0++];
    Do[If[RootReduce[(D[Cfull[[i, j, k]], varS0[[l]]] /. zero4) -
          sgn[[l]] Cup1[[l, permD[[i]], permD[[j]], permD[[k]]]]] =!= 0, bad1++], {l, 4}],
    {i, 4}, {j, 4}, {k, 4}];
   {bad0, bad1}];
jcTrue = jetCmp[{1, 1, 1, 1}];
check["CROSS-CHECK of the two independent transcriptions (S0 and S7): the degree-0 AND degree-1 tau-jets of " <>
   "C^k_gh agree entry by entry (64 + 256 rational numbers, " <> ToString[Count[Flatten[Cup1], Except[0]]] <>
   " of the degree-1 ones nonzero): mismatches " <> istr[jcTrue],
  jcTrue === {0, 0} && Count[Flatten[Cup1], Except[0]] > 0];
jcCtl = jetCmp[{1, -1, 1, 1}];
check["CONTROL: identifying tau_[a] with -t1 instead of t1 breaks the degree-1 agreement (" <>
   ToString[jcCtl[[2]]] <> " mismatches)",
  jcCtl[[1]] === 0 && jcCtl[[2]] > 0];
check["prop:lines: on the slice tau_b = tau_ab = 0 the [b] and [ab] components of 1_g * 1_h vanish IDENTICALLY for g,h in {[a],[-1]}",
  Union[Flatten[Table[Collect[Expand[Cfull[[g, h, k]] /. {t3 -> 0, t4 -> 0}], {t1, t2}, alg],
     {g, {1, 4}}, {h, {1, 4}}, {k, {2, 3}}]]] === {0}];
(* --- (b) the closed 3x3 system on the slice, to weight WW --- *)
tauS = {t1, 0, 0, t2};
linS[b_] := Simplify[(b . (Dmat . tauS))/I];
cotS = timed["expanding the slice structure constants to degree " <> ToString[WW],
   Table[Module[{b = posRootsD[[r]]}, cotSer[b . dimRep, linS[b], WW]], {r, Length[posRootsD]}]];
ix = {1, 4}; ttS = {t1, t2};
Cs = timed["assembling C_{gh}^k on the slice",
   Table[Collect[Expand[-Sum[lamP[[r, ix[[g]]]] lamP[[r, ix[[h]]]] lamP[[r, ix[[k]]]] cotS[[r]],
       {r, Length[posRootsD]}]/etaXd[[ix[[k]]]]], {t1, t2}, alg], {g, 2}, {h, 2}, {k, 2}]];
C0s = {{2, 0}, {0, 1}};
csCoefs = Flatten[Table[CoefficientList[Cs[[g, h, k]], {t1, t2}], {g, 2}, {h, 2}, {k, 2}]];
check["the slice structure constants have RATIONAL Taylor coefficients through degree " <> ToString[WW] <> ": each of the " <>
   ToString[Length[csCoefs]] <> " coefficients is an element of Q (no zeta_8, no Sqrt[2], no Root object), as the CRC predicts",
  AllTrue[csCoefs, Element[#, Rationals] &] && Count[csCoefs, Except[0]] > 20];
check["CONTROL: the same test rejects irrational coefficients: alg[Cot[Pi/8]] = 1 + Sqrt[2], and alg[1/Sqrt[2] + 1/Sqrt[3]] " <>
   "(a Root object)",
  ! AllTrue[Append[csCoefs, alg[Cot[Pi/8]]], Element[#, Rationals] &] &&
   ! AllTrue[Append[csCoefs, alg[1/Sqrt[2] + 1/Sqrt[3]]], Element[#, Rationals] &]];
info["C^[a]_{aa} to degree 3", trunc[Cs[[1, 1, 1]], 3]];
info["C^[-1]_{aa} to degree 3", trunc[Cs[[1, 1, 2]], 3]];
info["C^[a]_{a,-1} to degree 3", trunc[Cs[[1, 2, 1]], 3]];
info["C^[-1]_{-1,-1} to degree 3", trunc[Cs[[2, 2, 2]], 3]];
pairsS = {{1, 1}, {1, 2}, {2, 2}};
(* Phi = e^{L/z} A in the closed 3x3 system gives, at order z^{-1}, the eikonal
      u_g u_h = C^0_gh + C^k_gh u_k,
   and at the remaining orders the transport
      sum_k [u_g d_hk + u_h d_gk - C^k_gh] d_kA = -z d_g d_h A - (d_g d_h L) A.
   The 3x2 matrix is over-determined: the third row is a genuine constraint, not a free choice. *)
runRec[Cin_, u0_, Mtop_] := Module[{M0, rows, uu, dudu, Aprev, jet, solveM, bad = 0, ok = True},
  M0 = Table[With[{g = p[[1]], h = p[[2]]},
     Table[u0[[g]] KroneckerDelta[h, k] + u0[[h]] KroneckerDelta[g, k] - (Cin[[g, h, k]] /. {t1 -> 0, t2 -> 0}), {k, 2}]], {p, pairsS}];
  rows = First[Select[{{1, 2}, {1, 3}, {2, 3}}, Det[M0[[#]]] =!= 0 &, 1], $Failed];
  If[rows === $Failed, Return[{$Failed, $Failed, 1, M0}]];
  solveM[rhs_] := Module[{v = LinearSolve[M0[[rows]], rhs[[rows]]], k3},
    k3 = First[Complement[{1, 2, 3}, rows]];
    If[Expand[M0[[k3]] . v - rhs[[k3]]] =!= 0, bad++]; v];
  uu = u0;
  Do[uu = uu + solveM[-hom[#, d] & /@ Table[With[{g = p[[1]], h = p[[2]]},
        Expand[uu[[g]] uu[[h]] - C0s[[g, h]] - Sum[Cin[[g, h, k]] uu[[k]], {k, 2}]]], {p, pairsS}]], {d, 1, WW}];
  dudu = Table[D[uu[[h]], ttS[[g]]], {g, 2}, {h, 2}];
  Aprev = 0; jet = {};
  Do[Module[{Am = If[m === 0, 1, 0], v, mon, cf, dA, sol},
    Do[v = solveM[-hom[#, d] & /@ Table[With[{g = p[[1]], h = p[[2]]},
          Expand[D[Aprev, ttS[[g]], ttS[[h]]] + uu[[g]] D[Am, ttS[[h]]] + uu[[h]] D[Am, ttS[[g]]]
             - Sum[Cin[[g, h, k]] D[Am, ttS[[k]]], {k, 2}] + dudu[[g, h]] Am]], {p, pairsS}]];
      If[d === 0, AppendTo[jet, v]];
      mon = Table[t1^i t2^(d + 1 - i), {i, 0, d + 1}]; cf = Table[Unique["cq"], {Length[mon]}]; dA = cf . mon;
      sol = Solve[Thread[Flatten[CoefficientList[Expand[{D[dA, t1] - v[[1]], D[dA, t2] - v[[2]]}], {t1, t2}]] == 0], cf];
      If[sol === {}, bad++; ok = False; Break[]];
      Am = Expand[Am + (dA /. sol[[1]])], {d, 0, WW - m - 1}];
    Aprev = Am], {m, 0, Mtop}];
  {Sum[jet[[m + 1, 1]] zv^m, {m, 0, Mtop}], Sum[jet[[m + 1, 2]] zv^m, {m, 0, Mtop}], bad, uu}];
res = timed["transport recursion, branch u(0) = (2,1), to z^" <> ToString[MM], runRec[Cs, {2, 1}, MM]];
check["the restricted eikonal at the origin has the three roots (u_a,u_{-1}) = (2,1), (-2,1), (0,-1), i.e. prop:lines(iii)'s eigenvalues 2,-2,0",
  Module[{uu = {ua, um1}, eqs}, eqs = Table[With[{g = p[[1]], h = p[[2]]},
       uu[[g]] uu[[h]] - C0s[[g, h]] - Sum[(Cs[[g, h, k]] /. {t1 -> 0, t2 -> 0}) uu[[k]], {k, 2}]], {p, pairsS}];
    Sort[uu /. Solve[Thread[eqs == 0], uu]] === Sort[{{2, 1}, {-2, 1}, {0, -1}}]]];
check["the recursion is CONSISTENT: the over-determined third equation holds at every step (0 residuals) and every gradient integrates",
  res[[3]] === 0];
info["d_{y_a} A(0;z) from the recursion", res[[1]]];
info["2 F_[a]", Expand[Normal[Series[2 Fa, {zv, 0, MM}]]]];
check["MAIN: d_a A(0;z) from the slice transport recursion = 2 F_[a] through z^" <> ToString[MM] <>
   ", computed from the structure constants alone -- no period, no Gamma function",
  Expand[res[[1]] - Normal[Series[2 Fa, {zv, 0, MM}]]] === 0];
check["the same run also gives d_{-1} A(0;z) = F_[-1] through z^" <> ToString[MM] <> " (thm:onereduce(i), independently)",
  Expand[res[[2]] - Normal[Series[Fm1, {zv, 0, MM}]]] === 0];
check["NON-VACUITY: 2 F_[a] has " <> ToString[MM + 1] <> " nonzero coefficients and is not 2 F_[-1] or 0",
  And @@ Table[Coefficient[res[[1]], zv, k] =!= 0, {k, 0, MM}] &&
   Expand[res[[1]] - Normal[Series[2 Fm1, {zv, 0, MM}]]] =!= 0];
resB = timed["the w_a = -2 branch u(0) = (-2,1)", runRec[Cs, {-2, 1}, Min[MM, 6]]];
check["cross-check: the branch u(0) = (-2,1) gives d_a A = -2 F_[a] and d_{-1}A = +F_[-1] (lem:signinv)",
  resB[[3]] === 0 && Expand[resB[[1]] + Normal[Series[2 Fa, {zv, 0, Min[MM, 6]}]]] === 0 &&
   Expand[resB[[2]] - Normal[Series[Fm1, {zv, 0, Min[MM, 6]}]]] === 0];
res5 = timed["the branch u(0) = (0,-1)", runRec[Cs, {0, -1}, Min[MM, 6]]];
check["cross-check: the branch u(0) = (0,-1) gives d_a A = 0 and d_{-1}A = -F_[-1] (cor:branch5)",
  res5[[3]] === 0 && Expand[res5[[1]]] === 0 &&
   Expand[res5[[2]] + Normal[Series[Fm1, {zv, 0, Min[MM, 6]}]]] === 0];
(* CONTROL: perturb one structure constant *)
Module[{Cc = Cs, rc},
  Cc[[1, 1, 2]] = Cc[[1, 1, 2]] + t1^2;      (* C^{[-1]}_{aa} += t1^2, a degree-2 perturbation *)
  rc = runRec[Cc, {2, 1}, Min[MM, 6]];
  check["CONTROL: perturbing ONE structure constant (C^{[-1]}_{aa} += t1^2) breaks the over-determined system (" <>
    ToString[rc[[3]]] <> " inconsistencies) and the recursion stops agreeing with 2 F_[a]",
   rc[[3]] > 0 && Expand[rc[[1]] - Normal[Series[2 Fa, {zv, 0, Min[MM, 6]}]]] =!= 0]];
Module[{Cc = Cs, rc},
  Cc[[1, 2, 1]] = Cc[[1, 2, 1]] + t2^3/5;    (* C^{[a]}_{a,-1} += t2^3/5 *)
  rc = runRec[Cc, {2, 1}, Min[MM, 6]];
  check["CONTROL: a second, different perturbation (C^{[a]}_{a,-1} += t2^3/5) also destroys the agreement",
   Expand[rc[[1]] - Normal[Series[2 Fa, {zv, 0, Min[MM, 6]}]]] =!= 0]];

section["S7.2  the conclusion"];
note["G = 2 F_[a] is established by TWO routes that share no input:"];
note["  route 1 UNCONDITIONALLY through z^" <> ToString[MM] <> ": the slice transport recursion (S7.1), from the structure"];
note["          constants alone, with no period and no Gamma function;"];
note["  route 2 at ALL orders UNDER (AS): prop:master on the xi = -2 thimble C- (S5.2 exactly, S5.3 by quadrature), with"];
note["          the restricted cor:pf checked at off-origin slice points (S5.6).  Row 1 of B (S6) evaluates the same"];
note["          thimble a second way (2 Pi_1 = C-); it is not a third route."];
note["(AS), as in the header: on the slice y_b = y_ab = 0 and for (y_a, y_{-1}) near 0,"];
note["  (a') Pi_- = int_{C-} W^{2/z} dmu/mu converges for Re h < 0 and may be differentiated twice under the integral"];
note["       sign in (y_a, y_{-1});"];
note["  (b') as z -> 0, Pi_- = c(z) e^{L_-/z} (A_- + O(z^N)) for every N, with A_- in Q[[y]][[z]], uniformly for y near 0,"];
note["       and differentiably once in y."];
note["With thm:onereduce(iii), thm:allorders and S9, route 2 gives thm:allorders(a) in all y-degrees, modulo (AS)."];

(* ============================================================================================
   S8.  THE TRANSVERSE BEHAVIOUR OF THE PERIODS
   ============================================================================================ *)
section["S8.1  the transverse path kappa_4 = e^{i theta} and its eq:Wy dictionary"];
xiv[v_] := 2 Cosh[v];
Wraw[v_, th_] := (xiv[v]^2 - 2) (xiv[v] - 2 Cos[th])/(xiv[v] - 2);
check["deforming only kappa_4 = e^{i theta} keeps K_1 = -2, so (xi+2) still cancels and W = (xi^2-2)(xi - 2 Cos theta)/(xi - 2)",
  Module[{K = {-2, -Sqrt[2], Sqrt[2], 2}, k4},
   k4 = Exp[I th]; Simplify[(k4 + 1/k4) - 2 Cos[th]] === 0 && K[[1]] === -2 &&
    zeroQ[(Product[xi - K[[i]], {i, 3}] (xi - 2 Cos[th]))/(xi^2 - 4) - (xi^2 - 2) (xi - 2 Cos[th])/(xi - 2)]]];
check["in v = Log[mu] this is EXACTLY W = 2 Cosh[2v] (1 + q/Sinh[v/2]^2) with q = Sin[theta/2]^2",
  Simplify[TrigExpand[Wraw[v, th] - 2 Cosh[2 v] (1 + Sin[th/2]^2/Sinh[v/2]^2)]] === 0];
yaP = -4 Sin[th/2]^2; ym1P = 8 Sin[th/2]^2; ybP = 2 Sqrt[2] Sin[th/2]; yabP = -ybP;
check["the eq:Wy dictionary of this path is y_a = -4 Sin[th/2]^2, y_{-1} = 8 Sin[th/2]^2, y_b = -y_ab = 2 Sqrt2 Sin[th/2]",
  Simplify[TrigExpand[Wraw[v, th] -
      (xiv[v]^2 - 2 - yaP xiv[v] + ym1P + (ybP^2 + yabP^2 - ybP yabP xiv[v])/(xiv[v]^2 - 4))]] === 0];
check["CONTROL: dropping the y_{-1} term, or halving y_b, breaks the identity",
  Simplify[TrigExpand[Wraw[v, th] - (xiv[v]^2 - 2 - yaP xiv[v] + (ybP^2 + yabP^2 - ybP yabP xiv[v])/(xiv[v]^2 - 4))]] =!= 0 &&
   Simplify[TrigExpand[Wraw[v, th] - (xiv[v]^2 - 2 - yaP xiv[v] + ym1P +
        ((ybP/2)^2 + (ybP/2)^2 - (ybP/2) (-ybP/2) xiv[v])/(xiv[v]^2 - 4))]] =!= 0];
check["so the path is TANGENT to the transverse plane: y_b = Sqrt2 theta + O(th^3) while y_a, y_{-1} = O(th^2)",
  Normal[Series[ybP, {th, 0, 1}]] === Sqrt[2] th && Normal[Series[yaP, {th, 0, 1}]] === 0 &&
   Normal[Series[ym1P, {th, 0, 1}]] === 0];
check["q = y_b^2/8, so q is a QUADRATIC function of the transverse flat coordinate",
  Simplify[ybP^2/8 - Sin[th/2]^2] === 0];
check["W is EXACTLY even in theta and depends on theta only through q; its zeros mu = e^{+-i theta} pinch the saddle mu = 1 as theta -> 0",
  Simplify[Wraw[v, th] - Wraw[v, -th]] === 0 &&
   Simplify[(Numerator[Together[(xiv[v] - 2 Cos[th]) /. v -> Log[mu]]]) /. mu -> Exp[I th]] === 0];

section["S8.2  the exact local model and the increment 2^h |theta| I(h)"];
base[hv_] := Gamma[-hv/2]^2/(4 Gamma[-hv]);
Ih[hv_] := 2 hv Sqrt[Pi] Gamma[1/2 - hv]/Gamma[1 - hv];
check["Pi(theta = 0) at h = -1 is Pi/4 on the full contour: Int_0^Infinity mu/(mu^4+1) dmu = Pi/4, symbolically, and = base[-1]",
  Simplify[Integrate[mu/(mu^4 + 1), {mu, 0, Infinity}] - Pi/4] === 0 && Simplify[base[-1] - Pi/4] === 0];
Module[{ok = True, nm = True},
  Do[Module[{ni = NIntegrate[(2 Cosh[2 v])^hv, {v, -Infinity, 0, Infinity}, WorkingPrecision -> 40,
       PrecisionGoal -> 28]},
     If[! goodNum[ni, 25], nm = False]; If[! (Abs[ni - N[base[hv], 40]] < 10^-25 Abs[ni]), ok = False]],
   {hv, {-1, -1/2, -3/4, -9/10}}];
  check["NON-VACUITY: base[h] = Gamma(-h/2)^2/(4 Gamma(-h)) matches a genuine quadrature at 4 values of h", ok && nm]];
Module[{ok = True, nm = True},
  Do[Module[{ni = NIntegrate[(1 + s^(-2))^hv - 1, {s, -Infinity, 0, Infinity}, WorkingPrecision -> 40,
       PrecisionGoal -> 25]},
     If[! goodNum[ni, 20], nm = False]; If[! (Abs[ni - N[Ih[hv], 40]] < 10^-20 Abs[ni]), ok = False]],
   {hv, {-1, -1/2, -1/4, -9/10}}];
  check["NON-VACUITY: I(h) = Int_R [(1+s^-2)^h - 1] ds = 2 h Sqrt[Pi] Gamma(1/2-h)/Gamma(1-h), by genuine quadrature at 4 h", ok && nm]];
check["I(-1) = -Pi exactly, so 2^h I(h) = -Pi/2 at h = -1", Simplify[Ih[-1] + Pi] === 0];
check["2^h I(h) =!= 0 for EVERY h with Re h < 0: h =!= 0, Gamma(1/2-h) has no pole and no zero there, 1/Gamma(1-h) =!= 0.  Numeric scan over 21 complex h",
  Module[{vals = Flatten[Table[N[2^hv Ih[hv], 30],
       {hv, Flatten[Table[-r + I im, {r, {1/20, 1/4, 1/2, 3/4, 99/100, 3/2, 5}}, {im, {0, 1/3, -2}}]]}]]},
   And @@ (goodNum[#, 20] & /@ vals) && Min[Abs[vals]] > 10^-6]];
(* memoised: the same increments are reused by the controls of S8.2, S8.4 and S8.5 *)
Dinc[thv_, hv_, prec_] := Dinc[thv, hv, prec] = Module[{q = N[Sin[thv/2]^2, prec], f},
  f[v_] := (2 Cosh[2 v])^hv ((1 + q/Sinh[v/2]^2)^hv - 1);
  2 NIntegrate[f[v], {v, 0, N[Abs[thv], prec]/4, N[Abs[thv], prec], 4 N[Abs[thv], prec], 1, 10, Infinity},
    WorkingPrecision -> prec, PrecisionGoal -> prec - 20, MaxRecursion -> 60]];
thetas = {10^-3, 10^-4, 10^-5};
Do[Module[{hv = hh, prd = N[2^hh Ih[hh], 30], rows},
   rows = timed["3 increment quadratures at h = " <> ToString[InputForm[hh]],
     Table[{tv, Dinc[tv, hv, 60]}, {tv, thetas}]];
   check["h = " <> ToString[InputForm[hh]] <> ": NON-VACUITY -- the 3 increment quadratures evaluated to numbers (working precision 60)",
    And @@ (goodNum[#, 30] & /@ rows[[All, 2]])];
   Do[Print["      h = ", InputForm[hh], "  theta = ", num[r[[1]]], "   D/|theta| = ", num[r[[2]]/r[[1]]],
      "   D/theta^2 = ", num[r[[2]]/r[[1]]^2]], {r, rows}];
   check["h = " <> ToString[InputForm[hh]] <> ": D/|theta| -> 2^h I(h) = " <> num[prd] <> " (relative deviation " <>
     num[Abs[rows[[-1, 2]]/rows[[-1, 1]] - prd]/Abs[prd]] <> "; the coefficient is identified numerically).  D is even " <>
     "in theta because W depends on theta only through q (S8.1); in the flat coordinate the increment is " <>
     "2^{h+1} I(h) sqrt(q) = 2^h I(h) |y_b|/sqrt2: a square root in q = y_b^2/8, i.e. |y_b| in y_b",
    Abs[rows[[-1, 2]]/rows[[-1, 1]] - prd] < 2 10^-3 Abs[prd]];
   check["h = " <> ToString[InputForm[hh]] <> ": D/theta^2 DIVERGES (grows by a factor >= 5 per decade), so the increment is |theta| and not theta^2",
    Abs[rows[[-1, 2]]/rows[[-1, 1]]^2] > 5 Abs[rows[[-2, 2]]/rows[[-2, 1]]^2]]],
 {hh, {-1, -1/2, -3/10 + I/5}}];
check["h = -1: the coefficient is exactly -Pi/2, so Pi = Pi/4 - (Pi/2)|theta| + o(|theta|): CONTINUOUS but NOT DIFFERENTIABLE",
  Abs[Dinc[10^-5, -1, 60]/10^-5 + Pi/2] < 10^-3 (Pi/2)];

section["S8.2b  the ONE-SIDED derivatives in the pinching direction are the cluster characters; row 5 of B is one of them"];
check["EXACT: 2^h I(h)/base(h) = 2 sqrt2 h GR_[a](h), identically in h (FullSimplify): the one-sided derivatives of log Pi " <>
   "along theta at 0^+ and 0^- are +2 sqrt2 h GR_[a] and -2 sqrt2 h GR_[a]",
  FullSimplify[FunctionExpand[2^h Ih[h]/base[h] - 2 Sqrt[2] h GRx["a", h]], -1 < h < 0] === 0];
check["CONTROL: 2^h I(h)/base(h) is NOT 2 sqrt2 h GR_[-1](h) (difference at h = -1/3: " <>
   num[N[(2^h Ih[h]/base[h] - 2 Sqrt[2] h GRx["m1", h]) /. h -> -1/3, 30]] <> ")",
  Abs[N[(2^h Ih[h]/base[h] - 2 Sqrt[2] h GRx["m1", h]) /. h -> -1/3, 30]] > 10^-3];
note["With y_b = -y_ab = sqrt2 theta + O(theta^3) (S8.1), d/dtheta = sqrt2 (d_b - d_ab), so the one-sided values are"];
note["(d_b - d_ab) log Pi = +-(4/z) GR_[a], i.e. (q_[b], q_[ab]) = +-(2,-2) with q_[b] + q_[ab] = 0: the [b],[ab] entries"];
note["of w^(3) and w^(4), the two members of the xi = +2 cluster.  Row 5 of B (gamma_5 = half of C+) is compared below;"];
note["B[j,c]/B[j,unit] = z d_c log Pi_j."];
Do[Module[{B = N[Bx[hv], PB], sB, sS, sP},
   sB = Sqrt[2] (B[[5, 2]] - B[[5, 3]])/B[[5, 5]] (hv/2);      (* d/dtheta log Pi_5 from row 5 of B *)
   sS = (B[[5, 2]] + B[[5, 3]])/B[[5, 5]];
   sP = Dinc[10^-6, hv, 60]/(10^-6 N[base[hv], 60]);            (* theta -> 0^+ slope of log Pi, by quadrature *)
   check["h = " <> ToString[InputForm[hv]] <> ": NON-VACUITY -- the row-5 entries and the theta = 1e-6 increment are numbers",
    goodNum[sB, 30] && goodNum[sP, 30] && NumericQ[sS]];
   check["h = " <> ToString[InputForm[hv]] <> ": row 5 of B gives d/dtheta log Pi_5 = " <> num[sB] <> ", which is MINUS the " <>
     "theta -> 0^+ quadrature slope " <> num[sP] <> " (relative deviation " <> num[Abs[sB + sP]/Abs[sB]] <> ", the O(theta) " <>
     "error): row 5 is the one-sided derivative from theta -> 0^-", Abs[sB + sP] < 10^-4 Abs[sB]];
   check["h = " <> ToString[InputForm[hv]] <> ": CONTROL -- it is NOT the theta -> 0^+ slope (relative gap " <>
     num[Abs[sB - sP]/Abs[sB]] <> "): the two one-sided derivatives differ, so no two-sided derivative exists",
    Abs[sB - sP] > Abs[sB]];
   check["h = " <> ToString[InputForm[hv]] <> ": row 5 of B has d_b + d_ab = 0 (to " <> num[Abs[sS]] <> "), the NON-pinching " <>
     "direction, which is regular (next checks)", Abs[sS] < 10^-40]], {hv, {-3/4, -1/3, -3/10 + I/5}}];
check["the NON-pinching transverse direction on C+ (kappa_1 = -e^{i phi}, i.e. tau_b = tau_ab): W = 2 cosh 2v (1 - q'/cosh^2(v/2)), " <>
   "q' = sin^2(phi/2), EXACTLY; cosh^2(v/2) >= 1 on C+, so the integrand is analytic in q' for |q'| < 1 with a uniform " <>
   "bound and Pi = Pi_0 + O(phi^2)",
  Simplify[TrigExpand[((2 Cosh[v])^2 - 2) (2 Cosh[v] + 2 Cos[ph])/(2 Cosh[v] + 2) -
      2 Cosh[2 v] (1 - Sin[ph/2]^2/Cosh[v/2]^2)]] === 0];
Module[{hv = -1/2, Ds, r},
  Ds[phv_] := Module[{q = N[Sin[phv/2]^2, 50]}, NIntegrate[(2 Cosh[2 v])^hv ((1 - q/Cosh[v/2]^2)^hv - 1),
      {v, -Infinity, 0, Infinity}, WorkingPrecision -> 50, PrecisionGoal -> 30]];
  r = Table[{pv, Ds[pv]}, {pv, {10^-2, 10^-3, 10^-4}}];
  check["NON-VACUITY: the three non-pinching increments evaluated to numbers", And @@ (goodNum[#, 30] & /@ r[[All, 2]])];
  Do[Print["      C+, non-pinching, h = -1/2:  phi = ", num[x[[1]]], "   Ds/phi = ", num[x[[2]]/x[[1]]],
     "   Ds/phi^2 = ", num[x[[2]]/x[[1]]^2]], {x, r}];
  check["C+, non-pinching direction, h = -1/2: Ds/phi -> 0 (factor >= 50 over two decades) and Ds/phi^2 settles (last " <>
    "decade < 1%): the derivative exists and is 0, as row 5 of B says",
   Abs[r[[-1, 2]]/r[[-1, 1]]] < Abs[r[[1, 2]]/r[[1, 1]]]/50 &&
    Abs[r[[-1, 2]]/r[[-1, 1]]^2 - r[[-2, 2]]/r[[-2, 1]]^2] < 10^-2 Abs[r[[-1, 2]]/r[[-1, 1]]^2]]];

section["S8.3  naive differentiation under the integral sign gives identically 0"];
check["d/dtheta of the integrand vanishes identically at theta = 0 for every v =!= 0 (dK_4/dtheta = -2 Sin theta)",
  Simplify[D[Wraw[v, th]^hsym, th] /. th -> 0] === 0];
check["so differentiation under the integral sign returns 0, while the true one-sided derivative is 2^h I(h) =!= 0: it is not permitted here, which is why assm:analytic is confined to C- and the slice directions",
  Abs[N[2^(-1) Ih[-1], 30]] > 1 && Abs[Dinc[10^-5, -1, 60]/10^-5] > 1];

section["S8.4  the THIRD contour (xi = 0, mu on the imaginary axis) has no such term"];
check["on v = i pi/2 + u, |sinh(u/2 + i pi/4)|^2 = |cosh(u/2 + i pi/4)|^2 = (cosh u)/2 >= 1/2 for real u: so BOTH transverse " <>
   "deformations of the C0 integrand, 1 + q/sinh^2(v/2) (kappa_4, S8.1) and 1 - q'/cosh^2(v/2) (kappa_1, the identity of " <>
   "S8.2b at v = i pi/2 + u), are analytic in q, q' for |q|, |q'| < 1/2 with a uniform bound: no sqrt(q) term on C0",
  Simplify[ComplexExpand[Abs[Sinh[u/2 + I Pi/4]]^2] - Cosh[u]/2, u \[Element] Reals] === 0 &&
   Simplify[ComplexExpand[Abs[Cosh[u/2 + I Pi/4]]^2] - Cosh[u]/2, u \[Element] Reals] === 0 &&
   Module[{m = Min[Table[Abs[Sinh[N[u/2 + I Pi/4, 30]]^2], {u, -6, 6, 1/50}]]}, m > 1/10]];
Dinc0[thv_, hv_, prec_] := Module[{q = N[Sin[thv/2]^2, prec], f},
  f[u_] := (2 Cosh[2 u])^hv (((1 + q/Sinh[u/2 + I Pi/4]^2)^hv) - 1);
  NIntegrate[f[u], {u, -Infinity, 0, Infinity}, WorkingPrecision -> prec, PrecisionGoal -> prec - 20]];
Do[Module[{hv = hh, r},
  r = Table[{tv, Dinc0[tv, hv, 50]}, {tv, {10^-2, 10^-3, 10^-4}}];
  check["h = " <> ToString[InputForm[hh]] <> ": NON-VACUITY -- the three xi=0 increment quadratures evaluated to numbers",
   And @@ (goodNum[#, 25] & /@ r[[All, 2]])];
  Do[Print["      xi=0, h = ", InputForm[hh], ":  theta = ", num[x[[1]]], "   D0/|theta| = ", num[x[[2]]/x[[1]]],
     "   D0/theta^2 = ", num[x[[2]]/x[[1]]^2]], {x, r}];
  check["xi = 0, h = " <> ToString[InputForm[hh]] <> ": D0/|theta| -> 0 (falls by a factor >= 25 over two decades) along " <>
    "the kappa_4 path: no |theta| term (numerically; analytically by the bound above)",
   Abs[r[[-1, 2]]/r[[-1, 1]]] < Abs[r[[1, 2]]/r[[1, 1]]]/25];
  check["xi = 0, h = " <> ToString[InputForm[hh]] <> ": D0/theta^2 settles (changes by < 1% over the last decade): the " <>
    "increment is O(theta^2) there",
   Abs[r[[-1, 2]]/r[[-1, 1]]^2 - r[[-2, 2]]/r[[-2, 1]]^2] < 10^-2 Abs[r[[-1, 2]]/r[[-1, 1]]^2]];
  check["CONTROL, h = " <> ToString[InputForm[hh]] <> ": on the xi = +2 contour the same ratio D/theta^2 does NOT settle",
   Abs[Dinc[10^-4, hv, 60]/10^-8 - Dinc[10^-3, hv, 60]/10^-6] > Abs[Dinc[10^-3, hv, 60]/10^-6]]], {hh, {-1/2, -3/4}}];
check["the other transverse direction kappa_1 = -e^{i phi} gives, on the contour through mu = -1, the IDENTICAL local model, hence the identical |phi| increment",
  Simplify[TrigExpand[(((-2 Cosh[u])^2 - 2) ((-2 Cosh[u]) + 2 Cos[ph])/((-2 Cosh[u]) + 2))
      - 2 Cosh[2 u] (1 + Sin[ph/2]^2/Sinh[u/2]^2)]] === 0];
note["RECORD: differentiation under the integral sign FAILS on the two contours through mu = +-1 in the pinching"];
note["transverse direction (S8.2, S8.3); there the real contour integral has two different one-sided derivatives, the"];
note["two cluster characters (S8.2b)."];
note["On xi = 0 there is no such term.  The main chain uses neither: (AS) needs only C- on the slice."];

section["S8.5  NON-VACUITY CONTROL: one-sided difference quotients in a SLICE direction reproduce the exact derivative"];
WslA[v_, yav_] := 2 Cosh[2 v] - 2 yav Cosh[v];
PiA[yav_, hv_, prec_] := NIntegrate[WslA[v, yav]^hv, {v, -Infinity, 0, Infinity},
   WorkingPrecision -> prec, PrecisionGoal -> prec - 15];
Do[Module[{hv = hh, e = 10^-6, a, b, c0, fw, bw, ex, kink = 1/3},
   a = PiA[e, hv, 50]; b = PiA[-e, hv, 50]; c0 = PiA[0, hv, 50];
   fw = (a - c0)/e; bw = (c0 - b)/e;
   ex = -hv N[GB[1 - hv, 1/2], 40];        (* d_{y_a}Pi = -h G(1-h,1/2) on C+, the exact value of S5.2 *)
   check["h = " <> ToString[InputForm[hh]] <> ": NON-VACUITY -- the three slice quadratures evaluated to numbers",
    goodNum[a, 30] && goodNum[b, 30] && goodNum[c0, 30]];
   Print["      h = ", InputForm[hh], "  forward and backward quotients d_{y_a}Pi = ", num[fw], ", ", num[bw], "   exact = ", num[ex]];
   check["h = " <> ToString[InputForm[hh]] <> ": in the SLICE direction y_a BOTH one-sided difference quotients (step 1e-6) " <>
     "reproduce the exact derivative -h G(1-h,1/2), relative deviations " <> num[Abs[fw/ex - 1]] <> ", " <> num[Abs[bw/ex - 1]],
    Abs[fw/ex - 1] < 10^-4 && Abs[bw/ex - 1] < 10^-4];
   check["h = " <> ToString[InputForm[hh]] <> ": CONTROL -- adding a kink (1/3)|y_a| to the same three values makes the " <>
     "one-sided quotients FAIL (they then differ by 2/3), so this check detects non-differentiability",
    Abs[(fw + kink)/ex - 1] > 10^-2 && Abs[(bw - kink)/ex - 1] > 10^-2];
   check["h = " <> ToString[InputForm[hh]] <> ": CONTRAST -- in the TRANSVERSE direction the forward quotient D/theta at " <>
     "theta = 1e-4 is " <> num[Dinc[10^-4, hv, 60]/10^-4] <> ", and the backward one is its negative (D is even in theta)",
    Abs[Dinc[10^-4, hv, 60]/10^-4] > 1/10]], {hh, {-1/2, -3/4}}];

(* ============================================================================================
   S9.  THE ALGEBRAIC REDUCTIONS AFTER G
   ============================================================================================ *)
section["S9.  lem:signinv, prop:triality(ii),(iii) and the sign bookkeeping of thm:onereduce(ii)"];
(* A candidate symmetry (sigma, eps): sigma a permutation of the S0 indices ([-1],[a],[b],[ab]), eps a sign vector,
   T: tau -> tau' with tau'_{sigma(c)} = eps_c tau_c.  If C_{sigma g, sigma h, sigma k}(T tau) = eps_g eps_h eps_k C_ghk(tau)
   (lowered; eta is invariant under these sigma), then Phi(T tau) solves eq:QDEtau whenever Phi does, the branch with
   1-jet w goes to the branch with w'_c = eps_c w_{sigma(c)}, and by uniqueness d_c A_{alpha'}(0) = eps_c d_{sigma(c)} A_alpha(0). *)
ClowSym = Table[Clow[g, h, k], {g, 4}, {h, 4}, {k, 4}];
ClowAt[p_] := N[ClowSym /. Thread[tauv -> SetPrecision[p, 50]], 40];
symPts = {{3/11, -2/7, 1/5, 4/13}, {-1/9, 2/5, -3/10, 1/6}};
isSym[{sg_, ep_}] := And @@ Table[Module[{Tp = ConstantArray[0, 4], C1 = ClowAt[pt], C2},
     Do[Tp[[sg[[c]]]] = ep[[c]] pt[[c]], {c, 4}]; C2 = ClowAt[Tp];
     Max[Flatten[Table[Abs[C2[[sg[[g]], sg[[hh]], sg[[k]]]] - ep[[g]] ep[[hh]] ep[[k]] C1[[g, hh, k]]],
        {g, 4}, {hh, 4}, {k, 4}]]] < 10^-30], {pt, symPts}];
signs16 = Tuples[{1, -1}, 4];
symIdSigns = timed["lem:signinv: the 16 sign patterns at two generic points", Select[signs16, isSym[{{1, 2, 3, 4}, #}] &]];
check["lem:signinv at two generic points of the full tau-space (40 digits): of the 16 sign patterns EXACTLY FOUR are " <>
   "symmetries, and they are the values (chi([-1]), chi([a]), chi([b]), chi([ab])) of the four one-dimensional " <>
   "characters: " <> istr[symIdSigns],
  Sort[symIdSigns] === Sort[chi[[1 ;; 4, 2 ;; 5]]]];
Module[{cnt},
  (* the S7 transcription: index order ([a],[b],[ab],[-1]), variables (t1, t3, t4, t2) *)
  cnt = Table[Module[{s = {sv[[2]], sv[[3]], sv[[4]], sv[[1]]}, sub},
      sub = {t1 -> s[[1]] t1, t3 -> s[[2]] t3, t4 -> s[[3]] t4, t2 -> s[[4]] t2};
      And @@ Flatten[Table[Expand[(Cfull[[g, hh, k]] /. sub) - s[[g]] s[[hh]] s[[k]] Cfull[[g, hh, k]]] === 0,
         {g, 4}, {hh, 4}, {k, 4}]]], {sv, signs16}];
  check["lem:signinv EXACTLY through tau-degree " <> ToString[DW] <> " on the independent S7 transcription: the same four " <>
    "sign patterns, and no other, satisfy C^k_gh(s.tau) = s_g s_h s_k C^k_gh(tau)",
   Sort[Pick[signs16, cnt]] === Sort[chi[[1 ;; 4, 2 ;; 5]]]]];
permsS3 = Prepend[#, 1] & /@ Permutations[{2, 3, 4}];
symS3 = Select[permsS3, isSym[{#, {1, 1, 1, 1}}] &];
check["prop:triality(ii): all six permutations of ([a],[b],[ab]), acting on the tau-indices with no signs, are " <>
   "symmetries of C at the two generic points",
  Length[symS3] === 6];
check["CONTROL: exchanging [-1] with [a] is NOT a symmetry, with any of the 16 sign patterns",
  ! Or @@ Table[isSym[{{2, 1, 3, 4}, ep}], {ep, signs16}]];
grpS9 = Join[Table[{s, {1, 1, 1, 1}}, {s, symS3}], Table[{{1, 2, 3, 4}, e}, {e, symIdSigns}]];
actW[{sg_, ep_}, w_] := Table[ep[[c]] w[[sg[[c]]]], {c, 4}];
idxOfW[w_] := First[FirstPosition[wAll, w]];
check["every one of these ten generators permutes the five character vectors w^(alpha), so it permutes the five branches",
  And @@ Table[Sort[actW[gg, #] & /@ wAll] === Sort[wAll], {gg, grpS9}]];
orbS3[pair_] := Union[Table[{idxOfW[actW[gg, wAll[[pair[[1]]]]]], First[FirstPosition[gg[[1]], pair[[2]]]]},
    {gg, Table[{s, {1, 1, 1, 1}}, {s, symS3}]}]];
orbitsS3 = Union[orbS3 /@ Tuples[{Range[5], Range[4]}]];
check["prop:triality(iii): the twenty pairs (alpha, c) fall into EXACTLY SEVEN S3-orbits, of sizes " <>
   istr[Sort[Length /@ orbitsS3]] <> ", and every orbit contains a pair with c in {[-1],[a]}",
  Length[orbitsS3] === 7 && Sort[Length /@ orbitsS3] === {1, 1, 3, 3, 3, 3, 6} &&
   Total[Length /@ orbitsS3] === 20 && And @@ (MemberQ[#[[All, 2]], 1 | 2] & /@ orbitsS3)];
(* propagate a jet value through the generators: J(alpha', c) = eps_c J(alpha, sigma(c)) *)
propagate[gens_, start_] := Module[{known = <|start[[1]] -> start[[2]]|>, conflict = False, changed = True},
  While[changed && ! conflict, changed = False;
   Do[Module[{al = kv[[1]], c1 = kv[[2]], val = known[kv], w2, al2},
      Do[w2 = actW[gg, wAll[[al]]];
       If[! MemberQ[wAll, w2], conflict = True; Continue[]];
       al2 = idxOfW[w2];
       Do[If[gg[[1]][[c]] === c1,
         With[{key = {al2, c}, nv = gg[[2]][[c]] val},
          If[KeyExistsQ[known, key], If[known[key] =!= nv, conflict = True], known[key] = nv; changed = True]]], {c, 4}],
       {gg, gens}]], {kv, Keys[known]}]];
  {known, conflict}];
propG = propagate[grpS9, {{1, 2}, 1}];
check["thm:onereduce(ii) sign bookkeeping: starting from G = d_[a] A at the branch w^(1) (w_[a] = +2), the symmetries reach " <>
   "EXACTLY the twelve pairs (alpha <= 4, c in {[a],[b],[ab]}), with no conflict, and the jet there is (w^(alpha)_c/2) G -- " <>
   "so, with F_[a] = F_[b] = F_[ab] (equal ages), eq:onejet for all twelve is equivalent to G = 2 F_[a]",
  ! propG[[2]] && Length[propG[[1]]] === 12 && Sort[Keys[propG[[1]]]] === Sort[Tuples[{Range[4], {2, 3, 4}}]] &&
   And @@ KeyValueMap[#2 === wAll[[#1[[1]], #1[[2]]]]/2 &, propG[[1]]]];
check["CONTROL: adding the sign pattern (1,1,-1,1), which is NOT a symmetry, to the generators is detected (conflict)",
  propagate[Append[grpS9, {{1, 2, 3, 4}, {1, 1, -1, 1}}], {{1, 2}, 1}][[2]]];
check["branch 5 (w^(5) = (-1,0,0,0)): for each c in {[a],[b],[ab]} some lem:signinv pattern fixes w^(5) and has s_c = -1, so " <>
   "d_c A_5(0) = -d_c A_5(0) = 0 at ALL orders in z, with no analytic input (this replaces the transverse part of cor:branch5)",
  And @@ Table[Or @@ Table[actW[{{1, 2, 3, 4}, e}, wAll[[5]]] === wAll[[5]] && e[[c]] === -1, {e, symIdSigns}], {c, {2, 3, 4}}]];
check["and every lem:signinv pattern has s_[-1] = +1, so the [-1]-jet of branch 5 is not forced to vanish (it is -F_[-1], " <>
   "thm:onereduce(i), from C- and lem:m1line)",
  And @@ Table[e[[1]] === 1, {e, symIdSigns}]];

(* ============================================================================================
   FINAL: no displayed message, summary, exit code
   ============================================================================================ *)
section["SUMMARY"];
check["no Mathematica message was displayed anywhere in the run (" <> ToString[Length[$msgLog]] <> " recorded" <>
   If[$msgLog === {}, "", ": " <> istr[Tally[$msgLog]]] <> ")",
  $msgLog === {}];
note["G = d_{y_a} A(0;z) = 2 F_[a] and H = d_{y_{-1}} A(0;z) = F_[-1] at the branch (w_{-1}, w_a) = (1, 2):"];
note["  UNCONDITIONALLY through z^" <> ToString[MM] <> ", from the structure constants alone (S7.1);"];
note["  at ALL orders UNDER (AS), from the xi = -2 thimble (S5.2 exactly, S5.3 by quadrature, S5.6 the restricted"];
note["  cor:pf; row 1 of B is the same thimble, S6)."];
note["Relation to main.tex Section 12: assm:analytic = (AS) (its confinement: S8.3), rmk:onesided (S5.5, S8.2b),"];
note["rmk:pfstructure (S4), the slice (S1).  S9 packages lem:signinv, prop:triality(iii) and the S_3-equivariance of C."];
AppendTo[secLog, {secCur, nPass, nFail}];
Print[""];
Print[StringJoin[Table["=", 78]]];
Print["section summary (checks passed / failed):"];
Module[{p0 = 0, f0 = 0},
  Do[Print["   ", StringTake[row[[1]] <> StringJoin[Table[" ", 70]], 66], "  ",
     row[[2]] - p0, " / ", row[[3]] - f0]; p0 = row[[2]]; f0 = row[[3]], {row, secLog}]];
Print["  timings: ", istr[{#[[1]], fmt[#[[2]]]} & /@ timings]];
Print["  MM = ", MM, " (S7 reached z^", MM, "), NH = ", NH, ", PR = ", PR];
Print["  checks: ", nPass, " passed, ", nFail, " failed   [", tm[], " s]"];
If[nFail > 0, Print["  failed checks:"]; Do[Print["    ", ff], {ff, failedList}]];
Print[StringJoin[Table["=", 78]]];
If[nFail === 0, Print["ALL CHECKS PASSED (", nPass, " checks)"], Print[nFail, " CHECK(S) FAILED out of ", nPass + nFail]];
Print[StringJoin[Table["=", 78]]];
Exit[If[nFail === 0, 0, 1]];
