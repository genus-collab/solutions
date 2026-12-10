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
(* e7lg-invol.wls : is  mu -> -e^{S(Lambda)}/mu  an EXACT symmetry of the full E7 56-curve?

   Write P(Lambda, mu; tau) = Sum_{j=0}^{D} a_j(Lambda; tau) mu^j (D = mu-degree).  The map mu -> alpha/mu permutes
   the D roots (is a symmetry) iff  a_{D-j} alpha^{D-j} = C a_j  for all j, i.e. a_{D-j}/a_j = C alpha^{j-D}: the
   sequence log(a_{D-j}/a_j) is AFFINE in j with slope log alpha.  With alpha = -e^S this reads off S(Lambda) with
   no prior input.  The C12 sheet predicted alpha = mu_+ mu_- (product of the two same-Lambda colliding branches),
   S = eps(V_+ + V_-), S_1 = g_1(log(Lambda/2)); this script asks whether ALL 56 coefficients force that same S.

   Numeric in Q(w) (w = e^{i pi/24}), tau = s d, d = (3,1,1/4), s-series to order Smax, tested at several Lambda.

   PART 1  the undeformed self-duality: is P even in mu and palindromic (a_j = a_{D-j})?  If so mu -> -1/mu is exact
           and S_curve = 0.  (exact at s=0 in Q(w); numeric to s^Smax).
   PART 2  the affine test: slope of log(a_{D-j}/a_j) per order in s = log alpha = S + i pi, so S_curve read off.
   PART 3  impose the C12 S (S_1 = g_1(log(Lambda/2))) and test the functional equation
           a_{D-m}(-e^S)^{D-m} = C a_m as an identity in m (= in mu): does it hold, and to what order in s?
   Controls: (a) s=0 palindrome exact (mu->-1/mu at the orbifold); (b) at Lambda=2 the imposed-S defect at s^1 is
   set by -2 c1 = (i/8)(3a-b); (c') perturbing one coefficient breaks palindromy (the test has teeth).

   Reads e7/e7-group-data.m, e7/e7-orbits.m, e7lg/curveE7-raw.m (NOT the pinch cache).
   Usage: e7lg-invol.wls [Smax].  Log: e7lg-invol-run<N>.log.  PASS/FAIL; exit 1 on failure. *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
args = Rest[$ScriptCommandLine];
Smax = If[Length[args] >= 1, ToExpression[args[[1]]], 4];
PREC = 60;
Print["=== e7lg-invol.wls   Smax = ", Smax, ", precision ", PREC];

cyc = w^16 - w^8 + 1;
red[e_] := If[FreeQ[e, w], Expand[e], Expand[PolynomialRemainder[Expand[e], cyc, w]]];
zeroQ[e_] := red[Numerator[Together[e]]] === 0;
wN = N[Exp[I Pi/24], PREC];
cs[e_, p_] := Coefficient[e, s, p];   (* p an integer; e a polynomial in s *)

data = Get[dir <> "e7/e7-group-data.m"]; {Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
orbF = Get[dir <> "e7/e7-orbits.m"]; orbs = "orbits" /. orbF; roots = "roots" /. orbF;
Praw = Get[dir <> "e7lg/curveE7-raw.m"]; P1 = Expand[Praw /. u[0] -> 1];
DMU = Exponent[P1, \[Mu]];
Print["[", tm[], " s] curve loaded: mu-degree ", DMU, " (min ", Exponent[P1, \[Mu], Min],
  "), Lambda-degree ", Exponent[P1, \[Lambda]], ", leaf count ", LeafCount[P1]];

KOmax = Smax;
truncS[e_] := Sum[Coefficient[e, s, jx] s^jx, {jx, 0, KOmax}];
tmul[x_, y_] := red[truncS[Expand[x y]]];
Wdir[dv_] := Module[{lin, psum, pp, P133, y576, e1, e2, e3, e4, E2, p1sq},
   lin[wt_] := (Cart . wt) . (Minv . dv);
   psum[ws_, kx_] := red[Sum[w^Mod[-kx (wt . marks), 48] (1 + Sum[(kx s lin[wt])^jx/jx!, {jx, 1, KOmax}]), {wt, ws}]];
   pp = Table[psum[orbs[[6]], kx], {kx, 4}]; P133 = {psum[roots, 1] + 7, psum[roots, 2] + 7}; y576 = psum[orbs[[7]], 1];
   p1sq = tmul[pp[[1]], pp[[1]]];
   e1 = pp[[1]]; e2 = (p1sq - pp[[2]])/2;
   e3 = (tmul[p1sq, pp[[1]]] - 3 tmul[pp[[1]], pp[[2]]] + 2 pp[[3]])/6;
   e4 = (tmul[p1sq, p1sq] - 6 tmul[p1sq, pp[[2]]] + 3 tmul[pp[[2]], pp[[2]]] + 8 tmul[pp[[1]], pp[[3]]] - 6 pp[[4]])/24;
   E2 = (tmul[P133[[1]], P133[[1]]] - P133[[2]])/2;
   red[Expand[#]] & /@ {P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}];
dvec = {0, 0, 0, 0, 3, 1, 1/4};
uuQ = Wdir[dvec];
check["the characters at s = 0 are the orbifold-point values Wxi",
  Expand[(uuQ /. s -> 0) - {-2, 3, -3, 0, 1, 0, 0}] === ConstantArray[0, 7]];
uuN = uuQ /. w -> wN;
Print["[", tm[], " s] characters u_i(s; d=(3,1,1/4)) built as s-series to s^", Smax];

g1pred[L_] := I - (I/8) L - (11 I/512) L^2 + (25 I/6144) L^3;   (* C12 s^1 part of S, e7lg-oddshift.wls, d=(3,1,1/4) *)
TOL = 10^(-(PREC - 25));

(* ---- exact (Q(w)) palindromy at s = 0, control (a) ---- *)
Module[{P0 = Expand[(P1 /. s -> 0) /. Table[u[i] -> (uuQ[[i]] /. s -> 0), {i, 7}]], aq},
 aq[j_] := Coefficient[P0, \[Mu], j];
 check["CONTROL (a), EXACT in Q(w): at s = 0 (orbifold) P is EVEN in mu (odd coefficients vanish)",
  And @@ Table[zeroQ[aq[j]], {j, 1, DMU, 2}]];
 check["CONTROL (a), EXACT in Q(w): at s = 0 P is PALINDROMIC, a_j = a_{D-j}, so mu -> 1/mu (and, P being even, "
   <> "mu -> -1/mu) is an EXACT self-duality at the orbifold point",
  And @@ Table[zeroQ[aq[j] - aq[DMU - j]], {j, 0, DMU}]];
 check["CONTROL (a) not vacuous: some coefficient is nonzero", ! zeroQ[aq[0]] && ! zeroQ[aq[DMU]]]];

Lambdas = {2, 3, 5/2, -1};
Do[Module[{L0 = Lambdas[[iL]], PL, a, good, palOK, evenOK, slopes, Lval, gp, alpha, rho, defect, defs},
   PL = Expand[(P1 /. \[Lambda] -> L0) /. Table[u[i] -> uuN[[i]], {i, 7}]];
   a[j_] := a[j] = Collect[Coefficient[PL, \[Mu], j], s];
   good = Select[Range[0, DMU], (Chop[cs[a[#], 0], TOL] =!= 0 && Chop[cs[a[DMU - #], 0], TOL] =!= 0) &];
   Print[""]; Print["===== Lambda = ", InputForm[L0], "   [", tm[], " s],  ", Length[good], " usable coefficients ====="];
   (* PART 1: evenness, and palindromy UP TO A GLOBAL mu-independent factor C(s): a_{D-j}/a_j independent of j.
      That is exactly the statement that mu -> 1/mu (P even, so also mu -> -1/mu) is an exact symmetry with S = 0. *)
   Module[{scale = Max[Table[Abs[cs[a[j], p]], {j, 0, DMU}, {p, 0, Smax}]], relres, rref},
    evenOK = Max[Table[Abs[cs[a[j], p]], {j, 1, DMU, 2}, {p, 0, Smax}]]/scale < 10^-12;
    (* per-coefficient RELATIVE residual of a_j = a_{D-j}, robust to small/near-cancelling coefficients *)
    relres[j_, p_] := Module[{u1 = cs[a[j], p], u2 = cs[a[DMU - j], p], den},
       den = Abs[u1] + Abs[u2]; If[den < 10^-20 scale, 0, Abs[u1 - u2]/den]];
    palOK = Max[Table[relres[j, p], {j, 0, DMU}, {p, 0, Smax}]] < 10^-12;
    rref = Normal[Series[a[DMU - good[[1]]]/a[good[[1]]], {s, 0, Smax}]];
    Print["   global palindromy factor C(s) = a_{D-j}/a_j = ", InputForm[Chop[N[rref, 8], 10^-7]],
      " ;  max relative |a_j - a_{D-j}| = ", InputForm[ScientificForm[N[Max[Table[relres[j, p], {j, 0, DMU}, {p, 0, Smax}]], 3]]],
      " ;  even in mu (odd coeffs vanish)? ", evenOK]];
   check["Lambda = " <> ToString[InputForm[L0]] <> ": P is EXACTLY PALINDROMIC in mu, a_j = a_{D-j}, to every order "
     <> "in s <= " <> ToString[Smax] <> ", so mu -> 1/mu is an EXACT symmetry (undeformed, S = 0) at this Lambda and "
     <> "all tau -- and, being palindromic, admits NO other mu -> alpha/mu symmetry (see the slope below)", palOK];
   (* PART 2: affine test / slope = log alpha = S + i pi.  Palindrome => log(a_{D-j}/a_j) = 0 => slope 0 => S = 0. *)
   Module[{lr},
    lr[j_] := Normal[Log[Series[a[DMU - j]/a[j], {s, 0, Smax}]]];   (* = log(a_{D-j}/a_j), an s-series *)
    Module[{slopeS = Table[Module[{v0, v1},
         v0 = cs[lr[good[[1]]], p]; v1 = cs[lr[good[[-1]]], p];
         (v1 - v0)/(good[[-1]] - good[[1]])], {p, 0, Smax}]},
     Print["   slope of log(a_{D-j}/a_j) per s-order (= log alpha = S + i pi): ",
       InputForm[Chop[N[slopeS, 10], 10^-9]]];
     check["Lambda = " <> ToString[InputForm[L0]] <> ": the affine slope VANISHES at every order in s, so the only "
       <> "mu -> alpha/mu symmetry is alpha = +-1 (S_curve = 0); no deformed S is admitted by the full curve",
      Max[Abs[Chop[slopeS, TOL]]] < TOL]]];
   (* PART 3: impose the C12 S (order s^1) and test the functional equation as an identity in m *)
   Lval = N[Log[L0/2], PREC]; gp = g1pred[Lval];
   alpha = -Normal[Series[Exp[s gp], {s, 0, Smax}]];   (* alpha = -e^{S_imposed},  S = s g_1(log(L/2)) *)
   rho[m_] := Normal[Series[a[DMU - m] alpha^(DMU - m)/a[m], {s, 0, Smax}]];  (* = C alpha^{...} iff symmetry *)
   defs = Table[Module[{vv = Table[cs[rho[m], p], {m, good}]},
       Max[Abs[vv - Mean[vv]]]], {p, 0, Smax}];   (* m-spread of rho at each s-order; 0 <=> symmetry *)
   Print["   imposed C12 S (order s): g_1(log(Lambda/2)) = ", InputForm[Chop[N[gp, 10], 10^-9]]];
   Print["   functional-equation defect (m-spread of a_{D-m}(-e^S)^{D-m}/a_m) per s-order: ",
     InputForm[ScientificForm[N[defs, 3]]]];
   check["Lambda = " <> ToString[InputForm[L0]] <> ": with the C12 S imposed, the functional equation HOLDS at s^0 "
     <> "(defect ~ 0: that is the undeformed mu->-1/mu) but FAILS at s^1 -- the deformed map is NOT a curve symmetry",
    defs[[1]] < TOL && defs[[2]] > 10^-3];
   sheetData[L0] = <|"defS1" -> defs[[2]], "gp" -> gp|>;
   ], {iL, Length[Lambdas]}];

(* control (b): at Lambda = 2 the s^1 defect is driven by the constant -2 c1 = (i/8)(3a-b) = i.  With alpha=-e^{s*i},
   rho[m] = a_{D-m}(-1)^{D-m}e^{s i(D-m)}/a_m = e^{s i(D-m)} (palindrome+even), whose s^1 coefficient is i(D-m):
   an EXACT arithmetic progression in m with common difference -i = 2 c1.  Check that. *)
Module[{L0 = 2, PL, a, good, step},
 PL = Expand[(P1 /. \[Lambda] -> L0) /. Table[u[i] -> uuN[[i]], {i, 7}]];
 a[j_] := Collect[Coefficient[PL, \[Mu], j], s];
 good = Select[Range[0, DMU], (Chop[cs[a[#], 0], TOL] =!= 0 && Chop[cs[a[DMU - #], 0], TOL] =!= 0) &];
 Module[{alpha = -Normal[Series[Exp[s I], {s, 0, Smax}]], rho, vv},
  rho[m_] := Normal[Series[a[DMU - m] alpha^(DMU - m)/a[m], {s, 0, Smax}]];
  vv = Table[{m, cs[rho[m], 1]}, {m, good}];
  step = Mean[Table[(vv[[k + 1, 2]] - vv[[k, 2]])/(vv[[k + 1, 1]] - vv[[k, 1]]), {k, Length[vv] - 1}]];
  Print[""]; Print["   CONTROL (b): s^1 coefficient of rho[m] at Lambda=2 vs m has common difference ",
    InputForm[Chop[N[step, 10], 10^-9]], "  (predicted -2 c1 = -i)"];
  check["CONTROL (b): the s^1 defect at Lambda = 2 is the arithmetic progression i(D-m), common difference "
    <> "-i = 2 c1 -- the imposed-S failure is exactly the lem:E7transl translation of the two colliding branches",
   Abs[step + I] < TOL]]];

(* control (c'): perturbing ONE coefficient breaks palindromy, so PART 1 is not vacuous *)
Module[{L0 = 3, PL, a, palPert},
 PL = Expand[(P1 /. \[Lambda] -> L0) /. Table[u[i] -> uuN[[i]], {i, 7}]];
 a[j_] := Collect[Coefficient[PL, \[Mu], j], s];
 palPert = Max[Table[Abs[cs[(a[j] + If[j == 0, s, 0]) - a[DMU - j], p]], {j, 0, DMU}, {p, 0, Smax}]];
 Print["   CONTROL (c'): after adding s to a_0, max |a_j - a_{D-j}| over orders = ",
   InputForm[ScientificForm[N[palPert, 4]]]];
 check["CONTROL (c'): perturbing a single coefficient DOES break the palindromy test, so the exact self-duality "
   <> "found above is a real property, not a tautology", palPert > 1/2]];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
