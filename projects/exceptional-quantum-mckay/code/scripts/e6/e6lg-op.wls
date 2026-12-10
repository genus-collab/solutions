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
   e6lg-op.wls   (step 2 of the E6 period route: first-order data at the orbifold point)

   At the orbifold point the curve P = Q + Lambda mu^3 Q^[1] + Lambda^2 mu^9 (mu^3-1)^3 is
   -mu^9 (1-mu^3)^3 (Lambda - Lambda_A)(Lambda - Lambda_B),  Lambda_A = -(t + 1/t),  Lambda_B = t^2 + t^-2,  t = mu^3.
   On a component K the first-order insertion in the direction tau_c is  iota_K[c] = d_{tau_c} Lambda_K = -d_c P / d_Lambda P,
   with d_c P = d_c Q + Lambda_K mu^3 d_c Q^[1] at tau = 0 and d_Lambda P = mu^9 (mu^3-1)^3 (Lambda_K - Lambda_K').

   S1  exact d_c Q, d_c Y_i, d_c Q^[1] at the orbifold point (X = x + xi, x = Minv tau), over Q(zeta_24)[mu].
   S2  iota_A[c], iota_B[c]: exact division; the denominators that survive (poles at mu^3 = 1, mu^3 = -1, mu^3 = e^{+-i pi/3}).
   S3  Beta-integral read-off.  On the steepest-descent ray through a critical point mu_0 of Lambda_K
       (Lambda_K = s 2 cosh(N u), mu = mu_0 e^u, N = 6 on B, 3 on A), a Laurent-polynomial insertion sum_n c_n mu^n gives
         d_c Pi / Pi = -(1/s) sum_n c_n mu_0^n Gamma(rho + (1+n/N)/2) Gamma(rho + (1-n/N)/2) / Gamma(rho)^2 ,
       and the master identity  d_c Pi/Pi = (w_c/z) Gamma(rho+f1)Gamma(rho+f2)/(rho Gamma(rho)^2)  holds iff every monomial with
       c_n mu_0^n != 0 has |n|/N = 1 - 2 f1(c) and (1/s) sum_n c_n mu_0^n = w_c.  For each critical point this prints the vector
       of predicted w_c (or the offending monomials) and compares it with the seven central-character vectors.
   Exploratory: PASS/FAIL marks only internal consistency checks.
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm], InputForm]]]]];
E6DIR = pkgData <> "/e6";
SGN = If[Length[$ScriptCommandLine] >= 2, ToExpression[$ScriptCommandLine[[2]]], 1];   (* +1: X = x + xi;  -1: X = -(x + xi) *)
Print["e6lg-op.wls   ", DateString[], "   convention X = ", If[SGN == 1, "x + xi", "-(x + xi)"]];

data = Get[E6DIR <> "/e6-group-data.m"];
{irrNames, classNames, clSize, dims, chi, nodeChar, Cart, marks, posR, mB, M, Minv} =
  {"irrNames", "classNames", "clSize", "dims", "chi", "nodeChar", "Cart", "marks", "posRoots", "mBeta", "Mmat", "Minv"} /. data;
cyc = w^8 - w^4 + 1;
redw[e_] := PolynomialRemainder[Expand[e], cyc, w];
redwL[e_] := Map[redw, e];
wN = Exp[2 Pi I/24];
toC[e_] := Expand[e /. w -> wN];
refl[i_][v_] := v - (Cart . v)[[i]] UnitVector[6, i];
orbit[v0_] := FixedPoint[Union[#, Flatten[Table[refl[i] /@ #, {i, 6}], 1]] &, {v0}];
fw = Inverse[Cart]; orbs = orbit /@ fw; G1 = orbs[[1]];
Ys = {Y1, Y2, Y3, Y4, Y5, Y6};
q1c = {1, 0, -2 Y1, 3 Y6 + 20, Y1^2 - 2 Y2 - 13 Y5, -(Y6 Y1 + 9 Y1 + Y4), 2 Y3 + 12 Y1 Y5 - 21 Y6 - 150,
   5 Y2 - 10 Y1^2 - Y4 Y1 + 24 Y5 - Y5 Y6, Y5 Y1^2 + 3 Y6 Y1 + 26 Y1 - 13 Y5^2 + Y4 - 2 Y2 Y5,
   6 Y5 Y1 - Y1^3 + 3 Y2 Y1 - 6 Y3 + 3 Y4 Y5 + 48 Y6 + 343, 4 Y5 - 4 Y1^2 - 2 Y5^2 Y1 - Y4 Y1 - 3 Y2 + 3 Y5 Y6,
   2 Y5 Y1^2 - 3 Y6 Y1 - 4 Y1 + 4 Y5^2 + 3 Y4 + Y2 Y5, Y5^3 - 6 Y1 Y5 - 3 Y4 Y5 - 3 Y1 Y2 + 6 Y3 - 48 Y6 - 343,
   13 Y1^2 - Y5^2 Y1 + 2 Y4 Y1 - Y2 - 26 Y5 - 3 Y5 Y6, 10 Y5^2 + Y2 Y5 - 24 Y1 - 5 Y4 + Y1 Y6, -2 Y3 - 12 Y1 Y5 + 21 Y6 + 150,
   Y2 + 9 Y5 + Y5 Y6, -Y5^2 + 13 Y1 + 2 Y4, -3 Y6 - 20, 2 Y5, 0, -1};
Q1sym = Sum[q1c[[k + 1]] mu^k, {k, 0, 21}];

(* ============================== S1 ============================== *)
section["S1  first-order data at the orbifold point"];
phase[c_] := w^Mod[-SGN (c . marks), 24];                                  (* e^{SGN <omega, xi>} *)
ell[c_, g_] := redw[SGN Sum[(Cart . c)[[k]] Minv[[k, g]], {k, 6}]];      (* d/dtau_g of SGN <omega, x> *)
YOP = Table[redw[Total[phase /@ orbs[[i]]]], {i, 6}];
QOP = Fold[redw[#1 (phase[#2] - mu)] &, 1, G1];
chk["Y(OP) = (0,0,-6,0,0,-8) and Q(OP) = (1-mu^3)^3 (1+mu^6)(1+mu^12) in this convention", YOP === {0, 0, -6, 0, 0, -8} && Expand[QOP - (1 - mu^3)^3 (1 + mu^6) (1 + mu^12)] === 0];
dQ = Table[redw[Sum[ell[G1[[j]], g] phase[G1[[j]]] PolynomialQuotient[QOP, phase[G1[[j]]] - mu, mu], {j, 27}]], {g, 6}];
chk["d_c Q is exact: sum_omega ell_c(omega) a_omega Q/(a_omega - mu) with exact polynomial division (remainders vanish)",
  And @@ Table[redw[PolynomialRemainder[QOP, phase[G1[[j]]] - mu, mu]] === 0, {j, 27}]];
dY = Table[redw[Sum[ell[c, g] phase[c], {c, orbs[[i]]}]], {i, 6}, {g, 6}];
dQ1 = Table[redw[Sum[(D[Q1sym, Ys[[i]]] /. Thread[Ys -> YOP]) dY[[i, g]], {i, 6}]], {g, 6}];
Print["  d_c Y_i at the orbifold point (rows Y_1..Y_6, columns tau_-1,[4],[3],[3'],[6],[6']), numerically:"];
Do[Print["    ", N[toC[dY[[i]]], 5]], {i, 6}];

(* ============================== S2 ============================== *)
section["S2  the insertions iota_A[c], iota_B[c] as rational functions of mu"];
tt = mu^3;
denB = Expand[tt^2 (tt - 1)^3 (1 + tt)^2 (1 - tt + tt^2)];                (* iota_B = -numB/denB *)
denA = Expand[tt (tt - 1)^3 (1 + tt)^2 (1 - tt + tt^2)];                  (* iota_A = +numA/denA *)
numB = Table[redw[tt dQ[[g]] + (1 + tt^4) dQ1[[g]]], {g, 6}];
numA = Table[redw[dQ[[g]] - (1 + tt^2) dQ1[[g]]], {g, 6}];
(* strip common factors: divide by mu, (mu^3-1), (mu^3+1), (mu^6 - mu^3 + 1) as far as possible *)
stripFactors[num_, facs_] := Module[{n = num, rem, cnt = <||>},
   Do[cnt[f] = 0; While[n =!= 0 && redw[PolynomialRemainder[n, f, mu]] === 0 && cnt[f] < 12, n = redw[PolynomialQuotient[n, f, mu]]; cnt[f]++], {f, facs}];
   {n, cnt}];
facs = {mu, mu^3 - 1, mu^3 + 1, mu^6 - mu^3 + 1};
insB = Table[Module[{s = stripFactors[numB[[g]], facs]}, s], {g, 6}];
insA = Table[Module[{s = stripFactors[numA[[g]], facs]}, s], {g, 6}];
dirName = {"[-1]", "[4]", "[3]", "[3']", "[6]", "[6']"};
Do[Print["  B, direction ", dirName[[g]], ": numerator divisible by mu^", insB[[g, 2]][mu], " (mu^3-1)^", insB[[g, 2]][mu^3 - 1], " (mu^3+1)^", insB[[g, 2]][mu^3 + 1],
   " (mu^6-mu^3+1)^", insB[[g, 2]][mu^6 - mu^3 + 1], ";  the denominator needs mu^6 (mu^3-1)^3 (mu^3+1)^2 (mu^6-mu^3+1)^1"], {g, 6}];
Do[Print["  A, direction ", dirName[[g]], ": numerator divisible by mu^", insA[[g, 2]][mu], " (mu^3-1)^", insA[[g, 2]][mu^3 - 1], " (mu^3+1)^", insA[[g, 2]][mu^3 + 1],
   " (mu^6-mu^3+1)^", insA[[g, 2]][mu^6 - mu^3 + 1], ";  the denominator needs mu^3 (mu^3-1)^3 (mu^3+1)^2 (mu^6-mu^3+1)^1"], {g, 6}];
(* Laurent form of iota where the division is exact *)
laurent[num_, cnt_, needMu_] := Module[{ok, q},
   ok = cnt[mu^3 - 1] >= 3 && cnt[mu^3 + 1] >= 2 && cnt[mu^6 - mu^3 + 1] >= 1;
   If[! ok, Return[$Failed]];
   q = num (mu^3 - 1)^(cnt[mu^3 - 1] - 3) (mu^3 + 1)^(cnt[mu^3 + 1] - 2) (mu^6 - mu^3 + 1)^(cnt[mu^6 - mu^3 + 1] - 1) mu^(cnt[mu] - needMu);
   redw[Expand[q]]];
iotaB = Table[With[{l = laurent[insB[[g, 1]], insB[[g, 2]], 6]}, If[l === $Failed, $Failed, redw[Expand[-l]]]], {g, 6}];
iotaA = Table[With[{l = laurent[insA[[g, 1]], insA[[g, 2]], 3]}, If[l === $Failed, $Failed, l]], {g, 6}];
Do[Print["  iota_B[", dirName[[g]], "] = ", If[iotaB[[g]] === $Failed, "(not a Laurent polynomial)", N[Collect[toC[iotaB[[g]]], mu], 6]]], {g, 6}];
Do[Print["  iota_A[", dirName[[g]], "] = ", If[iotaA[[g]] === $Failed, "(not a Laurent polynomial)", N[Collect[toC[iotaA[[g]]], mu], 6]]], {g, 6}];

(* ============================== S3 ============================== *)
section["S3  Beta-integral read-off at every critical point"];
wch = Table[redw[clSize[[i]] chi[[al, i]]/dims[[al]]], {al, 7}, {i, 2, 7}];   (* w^(alpha)_c, c = [-1],[4],[3],[3'],[6],[6'] *)
fage = {1/2, 1/4, 1/3, 1/3, 1/6, 1/6};                                     (* f1 of the sector *)
readOff[iota_, nn_, mu0_, s_] := Module[{terms},
   If[iota === $Failed, Return["pole"]];
   terms = CoefficientRules[Expand[iota mu^40], mu] /. ({e_} -> co_) :> {e - 40, co};
   terms = Select[terms, Abs[N[toC[#[[2]]] mu0^#[[1]], 30]] > 10^-20 &];
   {terms, Total[toC[#[[2]]] mu0^#[[1]] & /@ terms]/s}];
wchN = N[toC[wch], 20];
critPts = Join[Table[{"B", Exp[2 Pi I k/12], k}, {k, 0, 11}], Table[{"A", Exp[2 Pi I k/6], k}, {k, 0, 5}]];
readTable = <||>;
Do[Module[{K = cp[[1]], mu0 = cp[[2]], nn = If[cp[[1]] == "B", 6, 3], s, lam0, rows, wvec, okAges, matches, pairs},
   lam0 = If[K == "B", mu0^6 + mu0^-6, -(mu0^3 + mu0^-3)];
   s = Round[Re[lam0]/2];
   rows = Table[readOff[If[K == "B", iotaB[[g]], iotaA[[g]]], nn, mu0, s], {g, 6}];
   If[MemberQ[rows, "pole"],
    Print["  ", K, " at mu0 = exp(2 pi i ", cp[[3]], "/", If[K == "B", 12, 6], "), Lambda0 = ", s 2, ": an insertion has a pole there (special point)"];
    readTable[{K, cp[[3]]}] = "pole",
    okAges = And @@ Table[AllTrue[rows[[g, 1]], Abs[#[[1]]]/nn == 1 - 2 fage[[g]] &], {g, 6}];
    wvec = N[rows[[All, 2]], 20];
    matches = Select[Range[7], Max[Abs[wchN[[#]] - wvec]] < 10^-12 &];
    pairs = Select[Subsets[Range[7], {2}], Max[Abs[(wchN[[#[[1]]]] + wchN[[#[[2]]]])/2 - wvec]] < 10^-12 &];
    readTable[{K, cp[[3]]}] = <|"ok" -> okAges, "w" -> wvec, "single" -> matches, "pair" -> pairs, "s" -> s|>;
    Print["  ", K, " at mu0 = exp(2 pi i ", cp[[3]], "/", If[K == "B", 12, 6], "), Lambda0 = ", s 2, ": ages ", If[okAges, "right", "WRONG"],
     ";  w_pred = ", Chop[N[wvec, 5], 10^-10], ";  single character: ", If[matches === {}, "none", irrNames[[matches]]],
     ";  average of two: ", If[pairs === {}, "none", Map[irrNames[[#]] &, pairs]]]]], {cp, critPts}];
chk["V (irrep 2) at mu0 = +i and -i on B: ages right in all six directions and w_pred = w^(V) = (-1, 0, -2, -2, 2, 2)",
  And @@ Table[With[{r = readTable[{"B", k}]}, AssociationQ[r] && r["ok"] && r["single"] === {4}], {k, {3, 9}}]];
chk["2' and 2'' at the other four points with mu0^6 = -1 on B: ages right and single characters, each 2-dim character exactly twice",
  Module[{sing = Table[readTable[{"B", k}], {k, {1, 5, 7, 11}}]},
   AllTrue[sing, AssociationQ[#] && #["ok"] && Length[#["single"]] == 1 &] && Sort[Flatten[#["single"] & /@ sing]] === {5, 5, 6, 6}]];
chk["at mu0^3 = 1 on B (mu0 = 1, omega, omega^2): ages right and w_pred is the average of two distinct one-dimensional characters, all three pairs occurring",
  Module[{cl = Table[readTable[{"B", k}], {k, {0, 4, 8}}]},
   AllTrue[cl, AssociationQ[#] && #["ok"] && #["single"] === {} && Length[#["pair"]] == 1 && SubsetQ[{1, 2, 3}, First[#["pair"]]] &] &&
    Sort[First[#["pair"]] & /@ cl] === {{1, 2}, {1, 3}, {2, 3}}]];
Module[{cl = Table[{k, readTable[{"B", k}]}, {k, {0, 4, 8}}], comb, wcomb},
  (* the combination of the three cluster contours that isolates the trivial branch: sum of the two containing 1 minus the one not containing it *)
  comb = Table[If[MemberQ[First[c[[2]]["pair"]], 1], 1, -1], {c, cl}];
  wcomb = Sum[comb[[i]] cl[[i, 2]]["w"], {i, 3}];
  Print["  combination of the cluster contours mu0 = 1, omega, omega^2 with coefficients ", comb, " (values at y = 0 all equal by mu -> omega mu): w_pred = ", Chop[N[wcomb, 5], 10^-10]];
  chk["that combination has w_pred = w^(1) = (1, 6, 4, 4, 4, 4) in all six directions (at the level of the naive derivatives at y = 0)", Max[Abs[wcomb - wchN[[1]]]] < 10^-12]];
(* the sigma-symmetric directions d3 = 1_[3] + 1_[3'], d6 = 1_[6] + 1_[6'] on the cluster {1', 1''} at mu0 = 1: both members have the same w_d *)
Module[{r = readTable[{"B", 0}], w1p = wchN[[2]], w1pp = wchN[[3]], w1 = wchN[[1]]},
  Print["  cluster at mu0 = 1 on B: w_pred(d3) = ", Chop[N[r["w"][[3]] + r["w"][[4]], 6], 10^-10], ", w_pred(d6) = ", Chop[N[r["w"][[5]] + r["w"][[6]], 6], 10^-10],
   ";  1': (", Chop[N[w1p[[3]] + w1p[[4]], 6], 10^-10], ", ", Chop[N[w1p[[5]] + w1p[[6]], 6], 10^-10], "),  1'': (", Chop[N[w1pp[[3]] + w1pp[[4]], 6], 10^-10], ", ",
   Chop[N[w1pp[[5]] + w1pp[[6]], 6], 10^-10], ")"];
  chk["on the cluster {1', 1''} at mu0 = 1 the sigma-symmetric directions d3 = [3]+[3'], d6 = [6]+[6'] do not separate the members: w^(1')_d = w^(1'')_d = w_pred(d) = -4 for both d",
   Abs[w1p[[3]] + w1p[[4]] - (w1pp[[3]] + w1pp[[4]])] < 10^-12 && Abs[w1p[[5]] + w1p[[6]] - (w1pp[[5]] + w1pp[[6]])] < 10^-12 &&
    Abs[r["w"][[3]] + r["w"][[4]] - (w1p[[3]] + w1p[[4]])] < 10^-12 && Abs[r["w"][[5]] + r["w"][[6]] - (w1p[[5]] + w1p[[6]])] < 10^-12 &&
    Abs[w1p[[3]] + w1p[[4]] + 4] < 10^-12 && Abs[w1p[[5]] + w1p[[6]] + 4] < 10^-12];
  chk["and they are transverse for the other two B-clusters (at mu0 = omega, omega^2 the members 1 and 1'' (resp. 1') differ along d3): w^(1)_d3 = 8 != -4",
   Abs[w1[[3]] + w1[[4]] - 8] < 10^-12]];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
Print["  messages: ", Length[$msgLog], " ", StringTake[ToString[DeleteDuplicates[$msgLog]], UpTo[400]]];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
