(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-asv.wls : thm:E8clean, part 2 of 2 -- the E8 version of e7lg-asv7.wls for the SIXTEEN clean contours of C30
   (branches 2 and 2'), from the passes of e8lg-asv0.wls (data/e8lg-asv0.m).

   CONVENTIONS.  Lambda = -lambda; P(mu, Lambda; u) = sum_{e=0}^{9} A_e(mu; u) Lambda^e, u = cfpt + v, v = Delta Y.
   At tau = 0:  P = -mu^106 V(mu) prod (Lambda - Lambda_j), V = (1+mu)^2 (1+mu+mu^2)^3 Phi_5^5, the nine sheets
   C5 (-), C6 (+), C10 (+, twice), C15 (-, twice), Q+, Q- (k = 15/2), C30 (+):  Lambda = s (mu^k + mu^-k).
   The clean points: mu0 = w^j, w = e^{2 pi i/120}, j = 2, 14, 22, 26, 34, 38, 46, 58, 62, 74, 82, 86, 94, 98, 106, 118,
   all on C30 at Lambda0 = -2 (30 j = 60 mod 120, so Lambda_* = -2 cosh(30 u) on mu = mu0 e^u), branch 2 or 2'.
   Strip Sigma = {|Im u| < delta}, delta = pi/360 (30 delta = pi/12, as k delta = pi/12 in E7).

   WHAT IS ESTABLISHED (the facts of the proof of thm:E6analyticV, with explicit constants, at all sixteen points):
     S0  exact structure: A_9 = -mu^106 V, u-independent; the reflection; the tau = 0 factorisation; the windows and
         l^1 constants of the tau-dependent parts by order (from e8lg-asv0.wls).
     S1  (F1)  |A_9| >= c_a max(e^{106x}, e^{134x}) on Sigma, c_a > 0 explicit: A_9 is zero-free there.
     S2  (F2)  m_a cosh(30x) <= |Lambda_*| <= 2 cosh(30x) and |Lambda_* - Lambda_j| >= d_j cosh(30x) for the eight
         other sheets (the separation is governed by the larger parameter, here always 30).
     S3  (F3)  |Delta A_e| <= sum_m S_e^{(m)} |v|^m max(e^{nu x}, e^{nu' x}); Rouche with F = prod (1 - kappa_j/20),
         rho = 2E/(F prod D_j), E = sum_e 1.2^e |Delta A_e| |Lambda_*|^e / |A_9|:
         eta := rho/|Lambda_*| <= B(|v|, x) := sum_{m,e} K_{m,e} |v|^m e^{-gamma_{m,e}|x|}, gamma >= 0 (the exponents
         close; uniform boundedness on the strip is what the argument needs), and eta <= 1/20 for |v|_inf <= r_v.
         Numerics at the sample points of e8lg-asv0.wls: the sheet root is inside the Rouche disc, the other eight roots
         outside, eta_Rouche is below the closed-form bound, and eta is linear in |v|.
     S4  the critical point: S''(0;0) = 900 exactly; the other eight sheets carry different values there (clean);
         u_c(tau0) persists, unique by the discrete argument principle (the winding number of S' on a 720-point grid of
         the circle |u| = pi/120, the sheet tracked continuously; control: winding number 0 on a circle without the
         critical point), S''(u_c(tau0); tau0) ~ 900.
     S5  the Laplace data: the read-off 2 iota_c(mu0)/Lambda0 = w_c EXACTLY in Q(zeta_120) in all eight sectors and
         through the period numerically; Pi/(leading term) extrapolates to 1 at tau0; and, with the exact
         tau-derivative of the curve at tau0 taken under the integral sign,
         d_c log Pi = h d_c S(u_c) - (1/2) d_c log S''(u_c) + O(1/h).
   Every control must be DETECTED.  PASS/FAIL, exit code 1 on any failure.
   Argument: optional list of the j's treated in S4-S5, e.g. {2,14}; default all sixteen (S0-S3 always treat all). *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[mm, If[TrueQ[Last[mm]], AppendTo[$msgLog, ToString[Extract[mm, {1, 1}, HoldForm], InputForm]]]]];
safeN[r_] := If[NumericQ[r], r, Print["  !!  a quadrature returned a non-number -- the check that uses it will FAIL"]; $Failed];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
istr[e_] := ToString[e, InputForm];
Print["e8lg-asv.wls   ", DateString[]];
args = Rest[$ScriptCommandLine];

prec = 150; hp = 100; wp = 30;
(* hp: working precision of the tau0 machinery (S4, S5). The coefficient lists of the curve at u0 cancel by about 40 digits
   in the Horner sums (the monomials cfpt^M reach 10^40), so hp = 60 left the sheet function with 10-23 digits on the
   circle |u| = pi/120 at j = 22 (diagnostic run of 2026-09-22); hp = 100 leaves about 60. *)
deltaStrip = Pi/360; kS = 30; L0 = -2;
secN = {"[-1]", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"};
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"]; od = Get[dataDir <> "/e8lg-op.m"];
insd = Get[dataDir <> "/e8lg-ins.m"]; a0 = Get[dataDir <> "/e8lg-asv0.m"];
{LW, wch, cyc, irrNames, cfpt} = {"LW", "wch", "cyclotomic", "irrNames", "cfpt"} /. gd;
{Pe0, dPe0, dPeVars0, d, Ad} = {"Pe", "dPe", "dPeVars", "d", "Ad"} /. cd0;
critTable = "critTable" /. od;
{windows, row1, rouche, tau0, v0, curveAt0, derivsAt0, A0lists, scInv} = {"windows", "row1", "rouche", "tau0", "v0", "curveAt0", "derivsAt0", "A0lists", "scInv"} /. a0;
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
atW[poly_, var_, j_] := redW[Expand[poly /. var -> w^j] /. w^m_ :> w^Mod[m, 120]];
toC[e_] := N[e /. w -> Exp[2 Pi I/120], prec];
ins30 = Select["insertions" /. insd, #[[1]] === "C30" &][[1]];
chk["the C30 insertion record has k = 30, variable mu, Lambda = mu^30 + mu^-30 and eight Laurent polynomials", ins30[[2]] == 30 && ins30[[3]] === mu && Expand[ins30[[4]] - mu^30 - mu^-30] === 0 && Length[ins30[[6]]] == 8];
iota = ins30[[6]];
clean = Select[critTable, ("kind" /. #) === "simple" &];
cleanJ = Sort["j" /. clean];
chk["sixteen clean points, all on C30 at Lambda0 = -2, eight of branch 2 and eight of branch 2', at j = 2,14,22,26,34,38,46,58,62,74,82,86,94,98,106,118, all with 30 j = 60 mod 120",
  Length[clean] == 16 && And @@ (("k" /. #) == 30 && ("L0" /. #) == -2 & /@ clean) && Sort[Tally["branch" /. clean]] === {{"2", 8}, {"2'", 8}} &&
   cleanJ === {2, 14, 22, 26, 34, 38, 46, 58, 62, 74, 82, 86, 94, 98, 106, 118} && And @@ (Mod[30 #, 120] == 60 & /@ cleanJ)];
onlyJ = If[args === {} || First[args] === "" || First[args] === "all", cleanJ, ToExpression[First[args]]];
Print["S4-S5 treated at j = ", onlyJ];
ctrs = Association[Table[Module[{c = Select[clean, ("j" /. #) == j &][[1]], a},
    a = Position[irrNames, "branch" /. c][[1, 1]];
    j -> <|"j" -> j, "th" -> 2 Pi j/120, "br" -> ("branch" /. c), "a" -> a, "wz" -> wch[[a, 2 ;; 9]], "w" -> toC[wch[[a, 2 ;; 9]]],
      "lab" -> "j = " <> ToString[j] <> " (branch " <> ("branch" /. c) <> ")"|>], {j, cleanJ}]];
others = {{5, -1}, {6, 1}, {10, 1}, {10, 1}, {15, -1}, {15, -1}, {15/2, 1}, {15/2, -1}};
lamOf[{kk_, ss_}, th_, uu_] := ss (Exp[I kk th + kk uu] + Exp[-I kk th - kk uu]);

(* ============================== S0 ============================== *)
section["S0  the curve, its tau = 0 factorisation, and the windows of the tau-dependence"];
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
V = (1 + mu)^2 (1 + mu + mu^2)^3 (1 + mu + mu^2 + mu^3 + mu^4)^5;
A9 = -Ad;
chk["A_9 = -mu^106 (1+mu)^2 (1+mu+mu^2)^3 Phi_5^5 exactly (u-independent by Phase B), and it is the Lambda^9 coefficient of P at tau = 0",
  Expand[A9 + mu^106 V] === 0 && Expand[Coefficient[PLam0, Lam, 9] - A9] === 0];
chk["the reflection mu^240 P(Lambda, 1/mu) = P(Lambda, mu) at tau = 0", Expand[mu^240 (PLam0 /. mu -> 1/mu) - PLam0] === 0];
Ffac = (1 + Lam mu^5 + mu^10) (1 - Lam mu^6 + mu^12) (1 - Lam mu^10 + mu^20)^2 (1 + Lam mu^15 + mu^30)^2 (1 + 2 mu^15 - Lam^2 mu^15 + mu^30) (1 - Lam mu^30 + mu^60);
chk["at tau = 0:  P = V . C5 C6 C10^2 C15^2 Q C30 exactly, with C_k: 1 - s_k Lambda mu^k + mu^{2k} (s = -,+,+,-,+ for k = 5,6,10,15,30) and Q: (1+mu^15)^2 - Lambda^2 mu^15",
  Expand[PLam0 - Expand[V Ffac]] === 0];
chk["on every sheet Lambda = s (mu^k + mu^-k) solves its factor, and Q's two sheets are +-(mu^{15/2} + mu^{-15/2})",
  And @@ Table[Expand[(1 - p[[2]] Lam mu^p[[1]] + mu^(2 p[[1]])) /. Lam -> p[[2]] (mu^p[[1]] + mu^-p[[1]])] === 0, {p, {{5, -1}, {6, 1}, {10, 1}, {15, -1}, {30, 1}}}] &&
   Expand[((1 + 2 mu^15 - Lam^2 mu^15 + mu^30) /. Lam -> (nu^15 + nu^-15)) /. mu -> nu^2] === 0];
chk["on the sixteen contours Lambda_* = mu^30 + mu^-30 = -2 cosh(30 u) exactly, and the eight other sheets are s (mu^k + mu^-k)",
  And @@ Table[Simplify[lamOf[{30, 1}, ctrs[j]["th"], uu] + 2 Cosh[30 uu]] === 0, {j, cleanJ}]];
chk["the coefficient lists of e8lg-asv0.m reproduce the curve at tau = 0 (A_e = (-1)^e P_e)",
  And @@ Table[A0lists[[e + 1]] === (-1)^e PadRight[CoefficientList[Pe0[[e + 1]], mu], 241], {e, 0, d}]];
Print["  the tau-dependent parts by order m in v (m = 4: the row bound for the order >= 4 remainder), e = 0..8:"];
winOf[m_, e_] := Select[windows, #[[1]] == m && #[[2]] == e &][[1]];
Do[Print["    m = ", m, ":  {e, [nu, nu'], S} = ", Table[{e, {winOf[m, e][[3]], winOf[m, e][[4]]}, ScientificForm[N[winOf[m, e][[5]], 4]]}, {e, 0, 8}]], {m, 4}];
chk["for e = 9 every part vanishes (A_9 is u-independent at all orders)", And @@ Table[winOf[m, 9][[5]] == 0, {m, 4}]];
Print["  cancellation seen by the exact first-order tables: row bound of order 1 / exact S_e^{(1)}, e = 0..8: ", Table[ScientificForm[N[row1[[e + 1, 4]]/winOf[1, e][[5]], 3]], {e, 0, 8}]];

(* ============================== S1  (F1) ============================== *)
section["S1  (F1)  |A_9| >= c_a max(e^{106x}, e^{134x}) on the strip |Im u| <= pi/360"];
chk["exact lemma: for r >= 0, -1 <= g <= c and 0 <= c <= 1:  r^2 - 2 r g + 1 >= (1 - c)(r^2 + 1)   (so |mu - zeta|^2 >= (1 - c_zeta)(rho^2 + 1), rho = |mu|, "
   <> "c_zeta := max(0, max cos(arg mu - arg zeta)) over the strip; with the 28 roots of V, |V| >= c_a (rho^2+1)^14 >= c_a max(1, rho^28))",
  Resolve[ForAll[{r, g, c}, r >= 0 && -1 <= g && g <= c && 0 <= c && c <= 1, r^2 - 2 r g + 1 >= (1 - c) (r^2 + 1)], Reals]];
ctrl["the lemma FAILS without c >= 0 (for c < 0 the right-hand side exceeds the left at r = 1, g = c)",
  ! TrueQ[Resolve[ForAll[{r, g, c}, r >= 0 && -1 <= g && g <= c && c <= 1, r^2 - 2 r g + 1 >= (1 - c) (r^2 + 1)], Reals]]];
zetas = {{Pi, 2}, {2 Pi/3, 3}, {-2 Pi/3, 3}, {2 Pi/5, 5}, {4 Pi/5, 5}, {-2 Pi/5, 5}, {-4 Pi/5, 5}};
chk["the 28 roots of V with multiplicity are -1 (2), e^{+-2 pi i/3} (3 each), e^{2 pi i a/5}, a = 1..4 (5 each)   (coefficients reduced as algebraic numbers)",
  And @@ (RootReduce[#] === 0 & /@ CoefficientList[Expand[V - Product[(mu - Exp[I z[[1]]])^z[[2]], {z, zetas}]], mu]) && Total[zetas[[All, 2]]] == 28];
sf[x_] := ToString[N[x, 4], InputForm];
caOf[j_] := caOf[j] = Module[{th = 2 Pi j/120, cms},
   cms = Table[MaxValue[{Cos[th + y - z[[1]]], -deltaStrip <= y <= deltaStrip}, y], {z, zetas}];
   {Times @@ Table[(1 - Max[cms[[i]], 0])^(zetas[[i, 2]]/2), {i, 7}], Max[cms]}];
a9f[mm_] := -mm^106 (1 + mm)^2 (1 + mm + mm^2)^3 (1 + mm + mm^2 + mm^3 + mm^4)^5;
grid = Flatten[Table[{x, y}, {x, -4, 4, 1/20}, {y, {-deltaStrip, -deltaStrip/2, 0, deltaStrip/2, deltaStrip}}], 1];
ratF1 = Association[];
Do[Module[{ca, cmx, rat},
   {ca, cmx} = caOf[j];
   rat = Min[Table[Module[{mm = N[Exp[I ctrs[j]["th"] + g[[1]] + I g[[2]]], 40]}, Abs[a9f[mm]]/(ca Max[Exp[106 g[[1]]], Exp[134 g[[1]]]])], {g, grid}]];
   ratF1[j] = rat;
   Print["  ", ctrs[j]["lab"], ":  max cos over the strip = ", N[cmx, 6], ";  c_a = ", sf[ca], ";  min ratio |A_9|/bound on the 805 grid points = ", sf[rat]]], {j, cleanJ}];
chk["(F1) at all sixteen points: the strip avoids the 28 roots (max cos < 1, so c_a > 0) and |A_9| >= c_a max(e^{106x}, e^{134x}) at all 805 grid points "
   <> "(the constants are crude near the roots of V, by a factor up to 2.4 x 10^5 at the points nearest a fifth root of unity, but positive: only positivity enters)",
  And @@ Table[caOf[j][[2]] < 1 && caOf[j][[1]] > 0 && ratF1[j] >= 1, {j, cleanJ}]];
Module[{jmax, jmin},
  jmax = First[SortBy[cleanJ, -N[caOf[#][[1]], 30] &]]; jmin = First[SortBy[cleanJ, N[caOf[#][[1]], 30] &]];   (* numeric keys: the constants are exact symbolic reals *)
  ctrl["the constant c_a = " <> sf[caOf[jmax][[1]]] <> " of j = " <> ToString[jmax] <> " FAILS at j = " <> ToString[jmin]
     <> ", whose constant is " <> sf[caOf[jmin][[1]]] <> ": the strips are genuinely different",
   jmax =!= jmin && Min[Table[Module[{mm = N[Exp[I ctrs[jmin]["th"] + x], 40]}, Abs[a9f[mm]]/(caOf[jmax][[1]] Max[Exp[106 x], Exp[134 x]])], {x, -2, 2, 1/10}]] < 1]];

(* ============================== S2  (F2) ============================== *)
section["S2  (F2)  the separation of the C30 sheet from the eight other roots, uniformly along the contour"];
chk["identity for mu = e^{i t + x + i y} and n > 0:  mu^n + mu^-n = 2 cos(n t + n y) cosh(n x) + 2 i sin(n t + n y) sinh(n x), i.e. Re = 2 cos cosh and Im = 2 sin sinh for real t, x, y   (exactly as an exponential identity for symbolic n, and at 20 random real points to 30 digits for n = 1..30 and 15/2)",
  (* mu^n means e^{n(i t + x + i y)}: for n = 15/2 this is the sheet variable nu = mu^{1/2} of the double cover Q, not the principal power *)
  Module[{ep = Exp[n (I tt + xx + I yy)], em = Exp[-n (I tt + xx + I yy)]},
     ExpandAll[TrigToExp[2 Cos[n tt + n yy] Cosh[n xx] + 2 I Sin[n tt + n yy] Sinh[n xx]] - ep - em] === 0] &&
   Module[{pts = BlockRandom[SeedRandom[4242]; Table[RandomReal[{-3, 3}, 3, WorkingPrecision -> 40], {20}]]},
    And @@ Flatten[Table[Module[{ep = Exp[n (I p[[1]] + p[[2]] + I p[[3]])], em = Exp[-n (I p[[1]] + p[[2]] + I p[[3]])]},
       Abs[ep + em - 2 Cos[n p[[1]] + n p[[3]]] Cosh[n p[[2]]] - 2 I Sin[n p[[1]] + n p[[3]]] Sinh[n p[[2]]]] < 10^-30 Abs[ep + em]],
      {n, Join[Range[30], {15/2}]}, {p, pts}]]]];
rng[kk_, ss_, th_] := {MinValue[{2 ss Cos[kk th + kk y], -deltaStrip <= y <= deltaStrip}, y], MaxValue[{2 ss Cos[kk th + kk y], -deltaStrip <= y <= deltaStrip}, y]};
sepOf[j_] := sepOf[j] = Module[{th = ctrs[j]["th"], amn, amx, aM, aX, res},
   {amn, amx} = rng[30, 1, th];
   aM = If[amn > 0, amn, If[amx < 0, -amx, 0]]; aX = Max[Abs[amn], Abs[amx]];
   res = Table[Module[{bmn, bmx, bM, bX, cand},
      {bmn, bmx} = rng[o[[1]], o[[2]], th];
      bM = If[bmn > 0, bmn, If[bmx < 0, -bmx, 0]]; bX = Max[Abs[bmn], Abs[bmx]];
      cand = {};
      If[aM > bX, AppendTo[cand, {aM - bX, 30, "|a|min - |b|max"}]];
      If[(amx < 0 && bmn > 0) || (bmx < 0 && amn > 0), AppendTo[cand, {aM, 30, "opposite signs"}]];
      If[cand === {}, {0, 30, "NONE"}, First[SortBy[cand, -#[[1]] &]]]], {o, others}];
   <|"ma" -> aM, "sep" -> res|>];
Do[Module[{sd = sepOf[j], ok, kap},
   Print["  ", ctrs[j]["lab"], ":  m_a = ", N[sd["ma"], 7], " <= |Lambda_*|/cosh(30x) <= 2;  d_j (sheet {k, s}: constant, rule):"];
   Do[Print["      ", others[[i]], ":  ", N[sd["sep"][[i, 1]], 6], "  [", sd["sep"][[i, 3]], "]"], {i, 8}];
   kap = Table[2/sd["sep"][[i, 1]], {i, 8}];
   Print["      max kappa_j = sup|Lambda_*|/D_j = ", N[Max[kap], 5], ";  F := prod (1 - kappa_j/20) = ", N[Product[1 - kap[[i]]/20, {i, 8}], 6]];
   ok = And @@ Flatten[Table[Module[{uu = N[g[[1]] + I g[[2]], 40], xx = g[[1]], Ls},
        Ls = lamOf[{30, 1}, ctrs[j]["th"], uu];
        Join[{Abs[Ls] >= sd["ma"] Cosh[30 xx] (1 - 10^-25), Abs[Ls] <= 2 Cosh[30 xx] (1 + 10^-25), Abs[Ls + 2 Cosh[30 uu]] < 10^-25 Abs[Ls]},
         Table[Abs[Ls - lamOf[others[[i]], ctrs[j]["th"], uu]] >= sd["sep"][[i, 1]] Cosh[30 xx] (1 - 10^-25), {i, 8}]]], {g, grid}]];
   chk["  (F2) j = " <> ToString[j] <> ":  every d_j > 1/10 (so kappa_j < 20 and F > 0), |Lambda_*| in [m_a cosh 30x, 2 cosh 30x], Lambda_* = -2 cosh(30u), and the eight separation bounds hold at all 805 grid points",
    And @@ Table[sd["sep"][[i, 1]] > 1/10, {i, 8}] && ok]], {j, cleanJ}];
Module[{pairs, strong, weak},
   pairs = Flatten[Table[{j, i, sepOf[j]["sep"][[i, 1]]}, {j, cleanJ}, {i, 8}], 1];
   strong = First[SortBy[pairs, -N[#[[3]], 30] &]]; weak = First[SortBy[pairs, N[#[[3]], 30] &]];
   ctrl["the strongest separation constant " <> ToString[N[strong[[3]], 5]] <> " (j = " <> ToString[strong[[1]]] <> ", sheet " <> ToString[others[[strong[[2]]]]]
      <> ") FAILS as a bound for the weakest pair (j = " <> ToString[weak[[1]]] <> ", sheet " <> ToString[others[[weak[[2]]]]] <> ", constant " <> ToString[N[weak[[3]], 5]] <> ")",
    Min[Table[Module[{uu = N[x + I deltaStrip, 40]}, Abs[lamOf[{30, 1}, ctrs[weak[[1]]]["th"], uu] - lamOf[others[[weak[[2]]]], ctrs[weak[[1]]]["th"], uu]]/(strong[[3]] Cosh[30 x])], {x, -1, 1, 1/40}]] < 1]];

(* ============================== S3  (F3) + Rouche ============================== *)
section["S3  (F3) and the Rouche estimate:  eta <= B(|v|, x) = sum_{m,e} K_{m,e} |v|^m e^{-gamma_{m,e}|x|}, and eta <= 1/20 for |v| <= r_v"];
Theta = 30 + 8 30;
gam[m_, e_] := If[winOf[m, e][[5]] == 0, 1000, Min[404 - winOf[m, e][[4]] - 30 e, winOf[m, e][[3]] + 164 - 30 e]];   (* an absent part imposes nothing *)
Print["  Theta := k + sum K_j = ", Theta, ";  the exponents gamma_{m,e} = min(404 - nu' - 30e, nu + 164 - 30e), m = 1..4, e = 0..8:"];
Do[Print["    m = ", m, ": ", Table[gam[m, e], {e, 0, 8}]], {m, 4}];
chk["the exponents close: gamma_{m,e} >= 0 for every order m and every e (A_9's window [106,134] against the sheet growth e^{30|x|} and the eight separations)",
  And @@ Flatten[Table[gam[m, e] >= 0, {m, 4}, {e, 0, 8}]]];
Print["  orders and e with gamma = 0 (no decay in |x|, uniform boundedness only): ", Select[Flatten[Table[{m, e}, {m, 4}, {e, 0, 8}], 1], gam[#[[1]], #[[2]]] == 0 &]];
KRtab = Association[Table[j -> Module[{sd = sepOf[j], F, Kme, Km, rv},
     F = N[Product[1 - (2/sd["sep"][[i, 1]])/20, {i, 8}], 30];
     Kme = N[Table[2^(10 - e) (12/5)^e winOf[m, e][[5]]/(F sd["ma"] caOf[j][[1]] Product[sd["sep"][[i, 1]], {i, 8}]), {m, 4}, {e, 0, 8}], 30];
     Km = Total /@ Kme;
     rv = Module[{lo = N[0, 30], hi = N[1, 30], mid}, If[Sum[Km[[m]], {m, 4}] <= 1/20, 1,
        Do[mid = (lo + hi)/2; If[Sum[Km[[m]] mid^m, {m, 4}] <= 1/20, lo = mid, hi = mid], {400}]; lo]];
     <|"F" -> F, "Kme" -> Kme, "Km" -> Km, "rv" -> rv|>], {j, cleanJ}]];
Bfun[j_, nv_, x_] := Sum[KRtab[j]["Kme"][[m, e + 1]] nv^m Exp[-gam[m, e] Abs[x]], {m, 4}, {e, 0, 8}];
Do[Print["  ", ctrs[j]["lab"], ":  F = ", N[KRtab[j]["F"], 5], ";  K^{(m)} = ", ScientificForm[N[KRtab[j]["Km"], 4]],
   ";  eta <= 1/20 for |v|_inf <= r_v = ", ScientificForm[N[KRtab[j]["rv"], 4]]], {j, cleanJ}];
chk["every r_v is positive (the neighbourhood U of thm:E8clean, in the character coordinates Delta Y = v)", And @@ Table[KRtab[j]["rv"] > 0, {j, cleanJ}]];
Print["  smallest r_v over the sixteen points: ", ScientificForm[N[Min[Table[KRtab[j]["rv"], {j, cleanJ}]], 4]]];

polyH[cl_, mm_] := Fold[#1 mm + #2 &, 0, Reverse[cl]];
dpolyH[cl_, mm_] := polyH[Table[kk cl[[kk + 1]], {kk, 1, Length[cl] - 1}], mm];
cl0N = N[A0lists, prec];
clN[lists_] := N[lists, prec];
pEval[ae_, L_] := Fold[#1 L + #2 &, 0, Reverse[ae]];
dpEval[ae_, L_] := Fold[#1 L + #2 &, 0, Reverse[Table[e ae[[e + 1]], {e, 1, Length[ae] - 1}]]];
sheetN[ae_, Lstart_] := Module[{L = Lstart}, Do[L = L - pEval[ae, L]/dpEval[ae, L], {8}]; L];
residN[ae_, L_] := Abs[pEval[ae, L]]/(Abs[Last[ae]] Abs[L]^9);
allRoots[ae_] := LL /. NSolve[Sum[SetPrecision[ae[[e + 1]], 60] LL^e, {e, 0, 9}] == 0, LL, WorkingPrecision -> 60];
sampleN = Table[{s[[1]], s[[2]], Max[Abs[N[s[[3]], 30]]], clN[s[[4]]]}, {s, rouche}];         (* {direction, 1/s, |v|_inf, lists} *)
Print["  Rouche samples: (direction, 1/s, |v|_inf) = ", {#[[1]], #[[2]], ScientificForm[N[#[[3]], 3]]} & /@ sampleN];
rouStats[j_, samp_] := Module[{th = ctrs[j]["th"], F = KRtab[j]["F"], cl = samp[[4]], nv = samp[[3]]},
   Flatten[Table[Module[{uu = SetPrecision[x + I y, prec], mm, Ls, Ds, ae0, ae, dA, Ee, etaT, Lr, etaA, rts, oth, Bv},
      mm = Exp[I th + uu]; Ls = mm^30 + mm^-30;
      Ds = Table[Abs[Ls - lamOf[o, th, uu]], {o, others}];
      ae0 = Table[polyH[cl0N[[e + 1]], mm], {e, 0, 9}]; ae = Table[polyH[cl[[e + 1]], mm], {e, 0, 9}];
      dA = Abs[ae - ae0];
      Ee = Sum[(6/5)^e dA[[e + 1]] Abs[Ls]^e, {e, 0, 8}]/Abs[ae0[[10]]];
      etaT = 2 Ee/(F Abs[Ls] Times @@ Ds);
      Lr = sheetN[ae, Ls]; etaA = Abs[Lr/Ls - 1];
      rts = allRoots[ae]; oth = Rest[SortBy[rts, Abs[# - Lr] &]];
      Bv = Bfun[j, nv, x];
      (* the Rouche conclusions are asserted only where its hypothesis eta_Rouche < 1/20 holds: there the sheet root lies in the disc of radius
         eta |Lambda_*|, the other eight roots are OUTSIDE that disc (the closed form guarantees only D_j/rho >= 10 d_j, i.e. 1.58 for C5),
         Newton from Lambda_* converges to it (residual < 1e-40) and it is the nearest root of P; at the coarser scales, where eta_Rouche > 1/20
         at some points, only the closed-form bound eta_Rouche <= B is asserted. Entry 9: the smallest ratio (distance of another root)/rho *)
      {etaT, etaA, etaT/Bv, If[etaT < 1/20, etaA <= etaT, True], If[etaT < 1/20, Min[Abs[oth/Ls - 1]] > etaT, True],
       If[etaT < 1/20, residN[ae, Lr] < 10^-40, True], If[etaT < 1/20, Abs[First[SortBy[rts, Abs[# - Lr] &]] - Lr]/Abs[Ls] < 10^-30, True], etaT < 1/20,
       If[etaT < 1/20, Min[Abs[oth/Ls - 1]]/etaT, Infinity]}],
     {x, -4, 4, 1/4}, {y, {-deltaStrip, 0, deltaStrip}}], 1]];
maxEta = Association[]; nRou = Association[];
Do[Module[{st, mx, sm, bad},
   st = Table[rouStats[j, samp], {samp, sampleN}];
   mx = Table[Max[st[[i]][[All, 1]]], {i, Length[sampleN]}];
   Do[maxEta[{j, sampleN[[i, 1]], sampleN[[i, 2]]}] = mx[[i]]; nRou[{j, sampleN[[i, 1]], sampleN[[i, 2]]}] = Count[st[[i]][[All, 8]], True], {i, Length[sampleN]}];
   Do[Print["  ", ctrs[j]["lab"], ",  direction ", sampleN[[i, 1]], ", |v| = ", sf[sampleN[[i, 3]]], ":  max eta_Rouche = ", sf[mx[[i]]],
      ";  max |Lambda/Lambda_* - 1| = ", sf[Max[st[[i]][[All, 2]]]], ";  max eta/B = ", sf[Max[st[[i]][[All, 3]]]],
      ";  points with eta_Rouche < 1/20: ", Count[st[[i]][[All, 8]], True], " of ", Length[st[[i]]], ";  min (other root distance)/rho there: ", sf[Min[st[[i]][[All, 9]]]]], {i, Length[sampleN]}];
   bad = Table[Count[st[[i]][[All, q]], False], {i, Length[sampleN]}, {q, 4, 7}];
   If[Max[bad] > 0, Print["    failures per sample of the conditions {root inside, others outside, residual, nearest}: ", bad]];
   chk["  (F3)/Rouche j = " <> ToString[j] <> ":  at 99 points x 8 samples eta_Rouche <= B(|v|, x) (the closed-form bound holds), and wherever eta_Rouche < 1/20 the sheet root is inside the "
     <> "Rouche disc (|Lambda/Lambda_* - 1| <= eta_Rouche), the other eight roots are outside it, Newton from Lambda_* converges to it (relative residual < 1e-40) and it is the nearest root of P",
    And @@ Flatten[Table[{Max[st[[i]][[All, 3]]] <= 1, And @@ st[[i]][[All, 4]], And @@ st[[i]][[All, 5]], And @@ st[[i]][[All, 6]], And @@ st[[i]][[All, 7]]}, {i, Length[sampleN]}]]];
   sm = Select[Range[Length[sampleN]], sampleN[[#, 2]] == Max[scInv] &];
   chk["  (F3)/Rouche j = " <> ToString[j] <> ":  at the smallest scale 1/s = " <> ToString[Max[scInv]] <> " eta_Rouche < 1/20 at every point of the strip for both directions (so the assertions above are made at all 99 points there)",
    And @@ Table[mx[[i]] < 1/20, {i, sm}]]], {j, cleanJ}];
ctrl["at the coarsest scale 1/s = " <> ToString[Min[scInv]] <> " eta_Rouche exceeds 1/20 somewhere (the Rouche hypothesis genuinely depends on the scale)",
  Or @@ Flatten[Table[maxEta[{j, gi, Min[scInv]}] > 1/20, {j, cleanJ}, {gi, {1, 2}}]]];
Module[{pairs, pf, ok = True, lin = {}, linF = {}},
   pairs = Select[Flatten[Table[{a, b}, {a, scInv}, {b, scInv}], 1], #[[2]] == 10 #[[1]] &];
   pf = Last[SortBy[pairs, First]];                                                        (* the finest decade pair *)
   Do[Module[{r = maxEta[{j, gi, p[[1]]}]/maxEta[{j, gi, p[[2]]}]}, AppendTo[lin, r]; If[p === pf, AppendTo[linF, r]; ok = ok && Abs[r - 10] < 1/10]], {j, cleanJ}, {gi, {1, 2}}, {p, pairs}];
   Print["  linearity in |v|: max eta(s)/max eta(s/10) over all points and directions: in [", N[Min[lin], 5], ", ", N[Max[lin], 5], "] over all decade pairs (the coarsest pair, |v| ~ 1e-3, shows the second-order terms at the ends of the strip), in [",
     N[Min[linF], 5], ", ", N[Max[linF], 5], "] for the finest pair 1/s = ", pf, "  (expected 10)"];
   chk["eta_Rouche is LINEAR in |v| at all sixteen points: for the finest decade pair of scales the ratio of the maxima is 10 to 1%", pairs =!= {} && linF =!= {} && ok]];
ctrl["the sheet is NOT selected automatically: Newton started from the neighbouring root Lambda_5 at mu = mu0 converges to that root, not to the sheet (|Lambda/Lambda_* - 1| > 1/10)",
  Module[{j = First[cleanJ], samp = First[sampleN], mm, ae, Ls, Lo, Lr},
   mm = Exp[I ctrs[j]["th"]]; ae = Table[polyH[samp[[4]][[e + 1]], mm], {e, 0, 9}]; Ls = mm^30 + mm^-30; Lo = lamOf[{5, -1}, ctrs[j]["th"], 0];
   Lr = sheetN[ae, Lo]; Abs[Lr/Ls - 1] > 1/10]];

(* ============================== tau-dependent machinery at tau0 ============================== *)
clT = clN[curveAt0];
d3lists = Table[If[e < 9, -(e + 1) curveAt0[[e + 2]], 0 curveAt0[[1]]], {e, 0, 9}];                     (* d_{u3} P = -d_Lambda P *)
duLists = Table[If[i == 3, d3lists, Select[derivsAt0, #[[1]] == i &][[1, 2]]], {i, 8}];
dcLists = Table[clN[Sum[LW[[i, c]] duLists[[i]], {i, 8}]], {c, 8}];                                     (* d_{tau_c} P at u0, exact then numeric *)
Print["  tau0 = ", tau0, ",  |tau0| = ", N[Max[Abs[tau0]], 4], ";  v0 = LW.tau0, |v0| = ", N[Max[Abs[v0]], 4]];
aeAt[cl_, mm_] := Table[polyH[cl[[e + 1]], mm], {e, 0, 9}];
Sfun[j_, uu_?NumericQ] := Module[{mm = Exp[I ctrs[j]["th"] + SetPrecision[uu, hp]], Ls}, Ls = mm^30 + mm^-30; Log[-sheetN[aeAt[clT, mm], Ls]]];
Spfun[j_, uu_?NumericQ] := Module[{mm = Exp[I ctrs[j]["th"] + SetPrecision[uu, hp]], Ls, ae, L, dL},
   Ls = mm^30 + mm^-30; ae = aeAt[clT, mm]; L = sheetN[ae, Ls];
   dL = -Sum[dpolyH[clT[[e + 1]], mm] L^e, {e, 0, 9}]/dpEval[ae, L];
   mm dL/L];
Sppfun[j_, uu_] := Module[{dd = 10^-20}, (Spfun[j, uu + dd] - Spfun[j, uu - dd])/(2 dd)];
Spppfun[j_, uu_] := Module[{dd = 10^-12}, (Spfun[j, uu + dd] - 2 Spfun[j, uu] + Spfun[j, uu - dd])/dd^2];
dcS[j_, c_, uu_?NumericQ] := Module[{mm = Exp[I ctrs[j]["th"] + SetPrecision[uu, hp]], Ls, ae, L, dcL},
   Ls = mm^30 + mm^-30; ae = aeAt[clT, mm]; L = sheetN[ae, Ls];
   dcL = -pEval[aeAt[dcLists[[c]], mm], L]/dpEval[ae, L];
   dcL/L];
dcSp[j_, c_, uu_] := Module[{dd = 10^-15}, (dcS[j, c, uu + dd] - dcS[j, c, uu - dd])/(2 dd)];
dcSpp[j_, c_, uu_] := Module[{dd = 10^-12}, (dcS[j, c, uu + dd] - 2 dcS[j, c, uu] + dcS[j, c, uu - dd])/dd^2];
ucrit[j_] := ucrit[j] = uu /. FindRoot[Spfun[j, uu] == 0, {uu, 0}, WorkingPrecision -> 45, AccuracyGoal -> 30, PrecisionGoal -> 30];
Uhalf = 1/8;
(* the Laplace integrals at tau0 are taken on [Re u_c - UhL, Re u_c + UhL] with UhL = 1/14: there |e^{h(S - S(u_c))}| < e^{-58} for |h| >= 40
   (S - S(u_c) ~ log cosh(30 u) ~ 1.46 at u = 1/14), so the truncation is below the 14-digit precision goal by 40 digits;
   the contour of the theorem is the whole real line, on which the integrand decays like e^{-30|h||u|} *)
UhL = 1/14;
PiN[j_, h_] := PiN[j, h] = Module[{uc = ucrit[j], Sc, f},
   Sc = Sfun[j, uc];
   f[uu_?NumericQ] := Exp[h (Sfun[j, uu] - Sc)];
   safeN[Quiet[NIntegrate[f[uu], {uu, Re[uc] - UhL, Re[uc], Re[uc] + UhL}, WorkingPrecision -> wp, PrecisionGoal -> 14, AccuracyGoal -> 20, MaxRecursion -> 20], {NIntegrate::precw, NIntegrate::slwcon}]]];
PiD[j_, c_, h_] := PiD[j, c, h] = Module[{uc = ucrit[j], Sc, f},
   Sc = Sfun[j, uc];
   f[uu_?NumericQ] := h dcS[j, c, uu] Exp[h (Sfun[j, uu] - Sc)];
   safeN[Quiet[NIntegrate[f[uu], {uu, Re[uc] - UhL, Re[uc], Re[uc] + UhL}, WorkingPrecision -> wp, PrecisionGoal -> 14, AccuracyGoal -> 20, MaxRecursion -> 20], {NIntegrate::precw, NIntegrate::slwcon}]]];
extrapN[vals_, hv_] := Module[{n = Length[hv]}, If[! And @@ (NumericQ /@ vals), $Failed, First[LinearSolve[Table[hv[[i]]^-(jj - 1), {i, n}, {jj, n}], vals]]]];
(* the number of zeros of S' in |u| < R by the DISCRETE argument principle: S' is evaluated on NG equally spaced points of the
   circle (no finite differences), the sheet being tracked CONTINUOUSLY around the circle (Newton from the previous point's
   root), and the winding number is the sum of the argument increments between neighbours, each of which must be small
   (< pi/4) for the sum to be the winding number. Diagnostics: the closure of the tracked root after one turn, its
   separation from the other eight roots of P along the circle, the Newton residual, and the difference between the
   tracked root and a fresh Newton start from Lambda_*(u; 0). *)
nzeros[j_, taui_, R_, NG_: 720] := Module[{th = ctrs[j]["th"], us, Lprev = None, Lfirst = None, spv, seps = {}, resid = {}, fdiff = {}, incs, W, clos, mmEnd, aeEnd},
   us = Table[R Exp[2 Pi I q/NG], {q, 0, NG - 1}];
   spv = Table[Module[{uu = us[[k]], mm, ae, Ls, L1, L2, rts, dL},
      If[taui == 0, 30 Tanh[30 uu],
       mm = Exp[I th + SetPrecision[uu, hp]]; Ls = mm^30 + mm^-30; ae = aeAt[clT, mm];
       (* the previous root is re-padded to precision hp before the Newton step: significance arithmetic never lets a Newton step shrink the
          inherited error bound, so a chain of tracked roots would lose about 7 digits of TRACKED precision per point (the values stay accurate);
          the residual < 1e-40, the closure and the comparison with the fresh start below verify the tracked root independently *)
       L1 = sheetN[ae, Ls]; L2 = If[Lprev === None, L1, sheetN[ae, SetPrecision[Lprev, hp]]]; Lprev = L2; If[Lfirst === None, Lfirst = L2];
       rts = allRoots[ae]; AppendTo[seps, Sort[Abs[rts - L2]][[2]]]; AppendTo[resid, residN[ae, L2]]; AppendTo[fdiff, Abs[L1 - L2]];
       dL = -Sum[dpolyH[clT[[e + 1]], mm] L2^e, {e, 0, 9}]/dpEval[ae, L2];
       mm dL/L2]], {k, NG}];
   clos = If[taui == 0, 0, mmEnd = Exp[I th + SetPrecision[us[[1]], hp]]; aeEnd = aeAt[clT, mmEnd]; Abs[sheetN[aeEnd, SetPrecision[Lprev, hp]] - Lfirst]];
   incs = Table[Arg[spv[[Mod[k, NG] + 1]]/spv[[k]]], {k, NG}];
   W = Total[incs]/(2 Pi);
   <|"W" -> W, "maxInc" -> Max[Abs[incs]], "minSp" -> Min[Abs[spv]], "minSep" -> If[seps === {}, None, Min[seps]], "maxResid" -> If[resid === {}, None, Max[resid]],
     "maxFresh" -> If[fdiff === {}, None, Max[fdiff]], "closure" -> clos, "minPrec" -> Min[Precision /@ spv]|>];
zstr[x_] := If[x === None, "-", If[TrueQ[x == 0], "0", ToString[N[x, 3], InputForm]]];
smallQ[x_, a_] := NumericQ[x] && (TrueQ[Abs[x] < 10^-a] || (TrueQ[x == 0] && Accuracy[x] >= a));    (* |x| < 10^-a, or a zero certified to a digits *)

(* ============================== S4 ============================== *)
section["S4  the critical point at tau = 0, its cleanness, and its persistence in tau"];
chk["at tau = 0 on every clean contour S = log(2 cosh(30 u)), with S'(0) = 0 and S''(0) = 900 exactly",
  (D[Log[2 Cosh[30 uu]], uu] /. uu -> 0) === 0 && (D[Log[2 Cosh[30 uu]], {uu, 2}] /. uu -> 0) === 900];
Do[Module[{vals, gap, uc, s2, nz0, nz1, R = N[Pi/120, 30]},
   vals = N[Join[{lamOf[{30, 1}, ctrs[j]["th"], 0]}, Table[lamOf[o, ctrs[j]["th"], 0], {o, others}]], 40];
   gap = Min[Table[Abs[vals[[1]] - vals[[i]]], {i, 2, 9}]];
   Print["  ", ctrs[j]["lab"], ":  Lambda_* = ", N[vals[[1]], 6], ";  the eight other sheet values at u = 0: ", N[vals[[2 ;;]], 6], ";  min gap = ", N[gap, 6]];
   chk["  j = " <> ToString[j] <> ":  CLEAN -- no other sheet passes through the critical point (min gap >= 1/10; the doubled sheets count once each here)", gap >= 1/10];
   If[MemberQ[onlyJ, j],
    nz0 = nzeros[j, 0, R]; uc = ucrit[j]; s2 = Sppfun[j, uc]; nz1 = nzeros[j, 1, R];
    Print["      u_c(tau0) = ", N[uc, 10], ";  S''(u_c(tau0); tau0) = ", N[s2, 12], "  (S''(0;0) = 900);  winding number of S' on |u| = pi/120 (720-point grid): ",
      N[nz0["W"], 12], " at tau = 0, ", N[nz1["W"], 12], " at tau0;  max |arg increment| ", zstr[nz1["maxInc"]], ";  min |S'| ", zstr[nz1["minSp"]], "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"];
    Print["      the tracked sheet on the circle at tau0:  closure after one turn ", zstr[nz1["closure"]], ";  min separation from the other eight roots ", zstr[nz1["minSep"]],
      ";  max Newton residual ", zstr[nz1["maxResid"]], ";  max |tracked - fresh Newton from Lambda_*(u;0)| ", zstr[nz1["maxFresh"]], ";  min precision of S' ", zstr[nz1["minPrec"]], " digits"];
    (* an approximate zero 0``a certifies |x| <= 10^-a: the closure and the residual are accepted below 1e-25 either as numbers or as zeros of
       accuracy >= 25 (at the points of smallest c_a the sheet function keeps only ~32 digits at hp = 100, so 1e-40 cannot be certified there) *)
    chk["  j = " <> ToString[j] <> ":  the critical point persists -- S' has EXACTLY ONE zero in |u| < pi/120 at tau = 0 and at tau0 (winding number 1 to 1e-8, argument increments < pi/4, "
      <> "the tracked sheet closes up to 1e-25, stays > 1/20 from the other roots with relative residual < 1e-25, both to the available accuracy), u_c(tau0) = O(|tau0|), and S''(u_c(tau0); tau0) is within 10% of 900",
     Abs[nz0["W"] - 1] < 10^-8 && Abs[nz1["W"] - 1] < 10^-8 && nz0["maxInc"] < Pi/4 && nz1["maxInc"] < Pi/4 && smallQ[nz1["closure"], 25] && nz1["minSep"] > 1/20 &&
      smallQ[nz1["maxResid"], 25] && Abs[uc] < 1/100 && Abs[s2/900 - 1] < 1/10]]], {j, cleanJ}];
ctrl["the winding number is NOT trivially 1: on the circle |u - 1/20| = pi/120, which contains neither the critical point nor a pole of S', S'(u; tau0) has winding number 0 at j = " <> ToString[First[onlyJ]],
  Module[{j = First[onlyJ], R = N[Pi/120, 30], NG = 720, th, us, spv, incs},
   th = ctrs[j]["th"]; us = Table[1/20 + R Exp[2 Pi I q/NG], {q, 0, NG - 1}];
   spv = Table[Spfun[j, us[[k]]], {k, NG}];
   incs = Table[Arg[spv[[Mod[k, NG] + 1]]/spv[[k]]], {k, NG}];
   Abs[Total[incs]/(2 Pi)] < 10^-8 && Max[Abs[incs]] < Pi/4]];

(* ============================== S5 ============================== *)
section["S5  the read-off in all eight directions, and the Laplace expansion with its tau-derivative"];
Do[Module[{ok, a = ctrs[j]["a"]},
   ok = Table[redW[-atW[iota[[c]], mu, j] - wch[[a, c + 1]]] === 0, {c, 8}];
   chk["  read-off j = " <> ToString[j] <> ", EXACTLY in Q(zeta_120):  2 iota_c(mu0)/Lambda0 = -iota_c(w^j) equals w^(" <> ctrs[j]["br"] <> ") in all eight sectors", And @@ ok]], {j, cleanJ}];
ctrl["the same exact test against the WRONG branch fails: at j = 2 the read-off is not w^(2'), and at j = 14 it is not w^(2)",
  ! (And @@ Table[redW[-atW[iota[[c]], mu, 2] - wch[[3, c + 1]]] === 0, {c, 8}]) && ! (And @@ Table[redW[-atW[iota[[c]], mu, 14] - wch[[2, c + 1]]] === 0, {c, 8}])];
theta = 1/5;
hsOf = N[Table[-kk Exp[I theta], {kk, {40, 80, 160}}], 60];
hsRO = N[Table[-kk Exp[I theta], {kk, {40, 80, 160, 320}}], 60];
Do[Module[{th = ctrs[j]["th"], nh = Length[hsRO], dens, rows, ctlw, ctlrow},
   dens = Table[With[{hh = hsRO[[i]]}, safeN[Quiet[NIntegrate[Cosh[30 uu]^hh, {uu, -Uhalf, 0, Uhalf}, WorkingPrecision -> 60, PrecisionGoal -> 30, AccuracyGoal -> 40, MaxRecursion -> 30], {NIntegrate::precw, NIntegrate::slwcon}]]], {i, nh}];
   rows = Table[Module[{fc, vals},
      fc[uu_?NumericQ] := (iota[[c]] /. mu -> Exp[I th + SetPrecision[uu, 80]])/(-2 Cosh[30 SetPrecision[uu, 80]]);
      vals = Table[With[{hh = hsRO[[i]]}, 2 safeN[Quiet[NIntegrate[Cosh[30 uu]^hh fc[uu], {uu, -Uhalf, 0, Uhalf}, WorkingPrecision -> 60, PrecisionGoal -> 30, AccuracyGoal -> 40, MaxRecursion -> 30], {NIntegrate::precw, NIntegrate::slwcon}]]/dens[[i]]], {i, nh}];
      {extrapN[vals, hsRO], N[ctrs[j]["w"][[c]], 20]}], {c, 8}];
   Print["  ", ctrs[j]["lab"], ":  2 lim (1/h) d_c log Pi  vs  w_c  (", nh, "-term fit from |h| = ", Round[Abs[hsRO]], "):   [", Round[AbsoluteTime[] - T0, 0.1], " s]"];
   Do[Print["      ", secN[[c]], "   ", N[rows[[c, 1]], 12], "   vs   ", N[rows[[c, 2]], 12], "     |diff| = ", N[Abs[rows[[c, 1]] - rows[[c, 2]]], 3]], {c, 8}];
   chk["  read-off through the PERIOD, j = " <> ToString[j] <> ":  2 lim_{h -> inf} (1/h) d_c log Pi = w_c in all eight directions (agreement to 1e-8)",
    And @@ (NumericQ /@ rows[[All, 1]]) && Max[Table[Abs[rows[[c, 1]] - rows[[c, 2]]], {c, 8}]] < 10^-8];
   ctlw = toC[wch[[If[ctrs[j]["a"] == 2, 3, 2], 2 ;; 9]]];
   ctlrow = Max[Table[Abs[rows[[c, 1]] - ctlw[[c]]], {c, 8}]];
   ctrl["  j = " <> ToString[j] <> ":  the extrapolated read-off does NOT match the other branch's w-vector (max mismatch " <> ToString[N[ctlrow, 4]] <> " > 1)", NumericQ[ctlrow] && ctlrow > 1]], {j, onlyJ}];

Do[Module[{uc, s2, s3, ratios, rInf, rWrong, rows},
   uc = ucrit[j]; s2 = Sppfun[j, uc]; s3 = Spppfun[j, uc];
   ratios = Table[PiN[j, h]/Sqrt[2 Pi/(-h s2)], {h, hsOf}];
   rInf = extrapN[ratios, hsOf];
   rWrong = extrapN[Table[PiN[j, h]/Sqrt[2 Pi/(-h 900)], {h, hsOf}], hsOf];
   Print["  ", ctrs[j]["lab"], ":  Laplace ratios at |h| = ", Round[Abs[hsOf]], " : ", N[ratios, 10], ";  extrapolated ", N[rInf, 10], ";  with S''(0;0) = 900 instead: ", N[rWrong, 10], "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"];
   chk["  Laplace j = " <> ToString[j] <> ":  Pi / (e^{h S(u_c)} sqrt(2 pi/(-h S''(u_c)))) extrapolates to 1 (to 1e-6)", NumericQ[rInf] && Abs[rInf - 1] < 10^-6];
   (* the control replaces S''(u_c(tau0); tau0) by its tau = 0 value 900: the ratio then misses 1 by half the relative change of S'',
      about 1e-4 here (S'' = 900.16); the check's tolerance is 1e-6, so the control must be detected at 1e-5 *)
   ctrl["  Laplace j = " <> ToString[j] <> ":  with S''(0;0) = 900 in place of S''(u_c(tau0); tau0) = " <> ToString[N[s2, 7]] <> " the extrapolated ratio differs from 1 by "
     <> ToString[N[Abs[rWrong - 1], 4]] <> " (> 1e-5, ten times the check's tolerance)",
    NumericQ[rWrong] && Abs[rWrong - 1] > 10^-5];
   rows = Table[Module[{dS, dS0, dSp, dSpp, duc, dPref, Dh, DhW},
      dS = dcS[j, c, uc]; dS0 = dcS[j, c, 0]; dSp = dcSp[j, c, uc]; dSpp = dcSpp[j, c, uc];
      duc = -dSp/s2;
      dPref = -(1/2) (dSpp + s3 duc)/s2;                                   (* -(1/2) d/dtau_c log S''(u_c(tau); tau) *)
      (* d_c log Pi_N = <h d_c S>_h - h d_c S(u_c), the derivative taken under the integral sign *)
      Dh = Table[PiD[j, c, h]/PiN[j, h] - h dS, {h, hsOf}];
      DhW = Table[Dh[[i]] + hsOf[[i]] (dS - dS0), {i, 3}];
      {Abs[extrapN[Dh, hsOf] - dPref], Abs[extrapN[DhW, hsOf] - dPref], N[extrapN[Dh, hsOf], 8], N[dPref, 8]}], {c, 8}];
   Print["      d_c log Pi - h d_c S(u_c)  extrapolated  vs  -(1/2) d_c log S''(u_c(tau); tau):"];
   Do[Print["      ", secN[[c]], "   ", rows[[c, 3]], "   vs   ", rows[[c, 4]], "     |diff| = ", N[rows[[c, 1]], 3]], {c, 8}];
   chk["  differentiability j = " <> ToString[j] <> ":  in all eight directions d_c log Pi = h d_c S(u_c) - (1/2) d_c log S''(u_c) + O(1/h)  (extrapolated agreement to 1e-4)",
    NumericQ[Max[rows[[All, 1]]]] && Max[rows[[All, 1]]] < 10^-4];
   ctrl["  differentiability j = " <> ToString[j] <> ":  with d_c S taken at u = 0 instead of u_c(tau0) the h-linear term does not cancel (max mismatch " <> ToString[N[Max[rows[[All, 2]]], 4]] <> " > 1e-2)",
    NumericQ[Max[rows[[All, 2]]]] && Max[rows[[All, 2]]] > 10^-2]], {j, onlyJ}];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Print["  messages: ", Length[$msgLog], " ", StringTake[ToString[DeleteDuplicates[$msgLog]], UpTo[600]]];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
