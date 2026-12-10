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
   verify-E6-SliceD4.wls

   The Q_8 slice of [C^2/2T] and the triality diagonal of [C^2/2D_4].

   Q_8 = 2D_4 is the normal subgroup of the binary tetrahedral group 2T; the classes of 2T meeting Q_8 are 1, -1 and
   [4] = {+-i, +-j, +-k}.  The SLICE of the E6 resolution is {tau_[3] = tau_[3'] = tau_[6] = tau_[6'] = 0}, with basis
   (1_0, 1_[-1], 1_[4]); the TRIALITY DIAGONAL of the D4 resolution is {tau_a = tau_b = tau_ab}, with basis
   (1_0, 1_[-1], E = 1_[a] + 1_[b] + 1_[ab]).  Identification iota: 1_[4] -> E, (tau_{-1}, tau_[4]) -> (tau_{-1}, tau_[4],
   tau_[4], tau_[4]); under the class algebra it is the inclusion K_[4] = K_[a] + K_[b] + K_[ab] of Q_8 class sums.
   Both resolutions: eq:cres (Bryan-Gholampour Thm 1, lambda = 1) transported by eq:Mdict, q_k = e^{2 pi i n_k/|G|}:
        C^m_gh = sum_beta A_{g,beta} A_{h,beta} B_{beta,m} K(Q_beta),  C^0_gh = |G| eta_gh,  K(Q) = (1+Q)/(1-Q).

   S0  data: both dictionaries isometric; the degree-0 products on the two loci are K_[4]^2 = 6 K_0 + 6 K_{-1} + 4 K_[4],
       K_{-1} K_[4] = K_[4], K_{-1}^2 = K_0 on both sides; unit components 1 and 6.
   S1  on both loci u_beta = i (p tau_[4]/2sqrt2 + r tau_{-1}/12) with integers p, r; the root tables.
   S2  the identity BY ROWS: after replacing (beta: p, r, m, B) by (-p, -r, -m, -B) where needed (K(1/Q) = -K(Q)),
       the 36 roots of E6 fall into seven rows by (p, r); three rows are single roots matching a triality orbit of D4
       roots with the same Q; three rows are nine roots whose Q are q, omega q, omega^2 q (three each), matching one D4
       root with Q = q^3 through K(q) + K(omega q) + K(omega^2 q) = 3 K(q^3); the last row has p = r = 0 and contributes 0.
   S3  the identity directly (6 exact identities of rational functions over Q(zeta_24)) and the two closures.
   S4  the cone transfer: 2T idempotent components of a slice vector are (A,A,A,C,C,C,B), the Q_8 ones of its image
       (A,B,B,B,C); the ages of 1, -1, [4] and of 1, -1, [a] agree.
   S5  cross-check through total degree 4 with the E6 pipeline: J^OP of [C^2/2T] from jop-e6-NJ4.m (computed from the
       E6 QDE by jop-e6.wls), restricted to the slice, equals J^OP of the D4 resolution on the triality diagonal
       computed here from the diagonal system, component by component, at every power of z.
   S6  controls.

   Exact arithmetic in Q(zeta_24): w with w^8 = w^4 - 1.  Identities of rational functions in X1 = e^{i tau_[4]/2sqrt2},
   X2 = e^{i tau_{-1}/12} are tested on the numerator of Together (w free) reduced mod w^8 - w^4 + 1; no denominator
   1 - w^j X1^a X2^b (j < 24, or (a,b) =/= 0) vanishes at w = zeta_24.
   Reads: e6-group-data.m and jop-e6-NJ4.m (absolute paths below).  PASS/FAIL per check; exit 0 iff all pass; the last
   check fails if any Mathematica message was displayed.
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm]]]]]];
E6DIR = pkgData <> "/e6";
Print["verify-E6-SliceD4.wls   ", $Version, "   ", DateString[]];
Print["  script MD5 ", IntegerString[FileHash[pkgScript, "MD5"], 16, 32]];
Do[If[! FileExistsQ[FileNameJoin[{E6DIR, f}]], Print["FAIL  missing input ", f]; Exit[2]]; Print["  input ", f, " MD5 ",
   IntegerString[FileHash[FileNameJoin[{E6DIR, f}], "MD5"], 16, 32]], {f, {"e6-group-data.m", "jop-e6-NJ4.m"}}];

cyc = w^8 - w^4 + 1;
red[e_List] := Map[red, e];
red[e_] := PolynomialRemainder[Expand[e], cyc, w];
invQ[p_] := Module[{g = PolynomialExtendedGCD[red[p], cyc, w]}, red[g[[2, 1]]/g[[1]]]];
zeroExact[e_] := red[Expand[Numerator[Together[e]]]] === 0;
sq2 = red[w^3 + w^21]; iQ = red[w^6]; om = red[w^8];
K[q_] := (1 + q)/(1 - q);

(* ============================== S0 ============================== *)
section["S0  data"];
data = Get[FileNameJoin[{E6DIR, "e6-group-data.m"}]];
{MmatE, MinvE, CartE, posE, mE, etaJK, classNames} = {"Mmat", "Minv", "Cart", "posRoots", "mBeta", "etaJK", "classNames"} /. data;
tvE = {t1, t2, t3, t4, t5, t6};      (* tau_{-1}, tau_[4], tau_[3], tau_[3'], tau_[6], tau_[6'] *)
chk["E6: classes in the order 1, -1, [4], [3], [3'], [6], [6']; 36 positive roots; M Minv = 1; M^T eta M = -C",
  Length[classNames] == 7 && Length[posE] == 36 && red[MmatE . MinvE] === IdentityMatrix[6] &&
   red[Transpose[MmatE] . etaJK[[2 ;; 7, 2 ;; 7]] . MmatE + CartE] === ConstantArray[0, {6, 6}]];
chk["E6 pairing on the slice sectors: eta(1_{-1},1_{-1}) = 1/24, eta(1_[4],1_[4]) = 1/4, eta(1_{-1},1_[4]) = 0",
  etaJK[[2, 2]] === 1/24 && etaJK[[3, 3]] === 1/4 && etaJK[[2, 3]] === 0];
chiD = {{1, 1, 1, 1, 1}, {1, 1, 1, -1, -1}, {1, 1, -1, 1, -1}, {1, 1, -1, -1, 1}, {2, -2, 0, 0, 0}};
nodeD = {5, 2, 3, 4}; CartD = {{2, -1, -1, -1}, {-1, 2, 0, 0}, {-1, 0, 2, 0}, {-1, 0, 0, 2}};
MD = Table[red[iQ {2, sq2, sq2, sq2}[[j]] chiD[[nodeD[[k]], j + 1]]], {j, 4}, {k, 4}];
MDi = Module[{d = invQ[red[Det[MD]]]}, Table[red[d (-1)^(a + b) Det[Drop[MD, {b}, {a}]]], {a, 4}, {b, 4}]];
posD = Select[Tuples[Range[0, 3], 4], # . CartD . # == 2 &]; mD = (# . {2, 1, 1, 1}) & /@ posD;
chk["D4: M Minv = 1; M^T eta M = -C with eta = diag(1/8, 1/4, 1/4, 1/4)", red[MD . MDi] === IdentityMatrix[4] &&
   red[Transpose[MD] . DiagonalMatrix[{1/8, 1/4, 1/4, 1/4}] . MD + CartD] === ConstantArray[0, {4, 4}]];
AE = Table[red[(CartE . b) . MinvE], {b, posE}]; BE = Table[red[MmatE . b], {b, posE}];
AD = Table[red[(CartD . b) . MDi], {b, posD}]; BD = Table[red[MD . b], {b, posD}];
vM = {1, 0, 0, 0}; vE = {0, 1, 1, 1};
q0E[r_] := With[{ph = red[w^mE[[r]]]}, red[(1 + ph) invQ[1 - ph]]];
q0D[r_] := With[{ph = red[w^(3 mD[[r]])]}, red[(1 + ph) invQ[1 - ph]]];
cupE0[g_, h_, mm_] := red[Sum[AE[[r, g]] AE[[r, h]] BE[[r, mm]] q0E[r], {r, 36}]];
cupD0[x_, y_, mm_] := red[Sum[Sum[x[[g]] y[[h]] AD[[r, g]] AD[[r, h]], {g, 4}, {h, 4}] BD[[r, mm]] q0D[r], {r, 12}]];
chk["degree 0, E6 slice: 1_[4]*1_[4] = 6 + 6 1_{-1} + 4 1_[4], 1_[-1]*1_[4] = 1_[4], 1_[-1]*1_[-1] = 1 (twisted parts; unit parts |G| eta = 6, 0, 1); no [3],[3'],[6],[6'] part",
  {cupE0[2, 2, 1], cupE0[2, 2, 2], cupE0[1, 2, 1], cupE0[1, 2, 2], cupE0[1, 1, 1], cupE0[1, 1, 2]} === {6, 4, 0, 1, 0, 0} &&
   24 {etaJK[[3, 3]], etaJK[[2, 3]], etaJK[[2, 2]]} === {6, 0, 1} && Union[Flatten[Table[cupE0[g, h, mm], {g, 2}, {h, 2}, {mm, 3, 6}]]] === {0}];
chk["degree 0, D4 diagonal: E*E = 6 + 6 1_{-1} + 4 E, 1_{-1}*E = E, 1_{-1}*1_{-1} = 1 (a-, b-, ab-components equal; unit parts 8 eta = 6, 0, 1)",
  {cupD0[vE, vE, 1], cupD0[vE, vE, 2], cupD0[vM, vE, 1], cupD0[vM, vE, 2], cupD0[vM, vM, 1], cupD0[vM, vM, 2]} === {6, 4, 0, 1, 0, 0} &&
   cupD0[vE, vE, 3] === 4 && cupD0[vE, vE, 4] === 4 && 8 {vE . DiagonalMatrix[{1/8, 1/4, 1/4, 1/4}] . vE, 0, 1/8} === {6, 0, 1}];

(* ============================== S1 ============================== *)
section["S1  the roots on the two loci"];
subE = {t1 -> 12 s, t2 -> 2 sq2 v, t3 -> 0, t4 -> 0, t5 -> 0, t6 -> 0};
subD = {tm1 -> 12 s, ta -> 2 sq2 v, tb -> 2 sq2 v, tab -> 2 sq2 v};
pr[a_, tv_, sub_] := red[w^18 {Coefficient[#, v], Coefficient[#, s]}] &[red[(a . tv) /. sub]];   (* 1/i = w^18 *)
pE = Table[pr[AE[[r]], tvE, subE], {r, 36}]; pD = Table[pr[AD[[r]], {tm1, ta, tb, tab}, subD], {r, 12}];
chk["on both loci u_beta = i (p tau_[4]/2sqrt2 + r tau_{-1}/12) with integers (p, r); for D4 every r is divisible by 3",
  And @@ (MatchQ[#, {_Integer, _Integer}] & /@ Join[pE, pD]) && And @@ (Divisible[#[[2]], 3] & /@ pD)];
nE = Table[red[{BE[[r, 1]] w^18/2, BE[[r, 2]] w^18 invQ[sq2]}], {r, 36}];      (* (B_{-1}/2i, B_[4]/(i sqrt2)) *)
nD = Table[red[{BD[[r, 1]] w^18/2, (BD[[r, 2]] + BD[[r, 3]] + BD[[r, 4]]) w^18 invQ[sq2]/3}], {r, 12}];   (* E-coefficient: mean of a, b, ab *)
chk["the normalised output factors are integers on the E6 side, and on the D4 side the mean over a, b, ab is summed over triality orbits below",
  And @@ (MatchQ[#, {_Integer, _Integer}] & /@ nE)];
(* canonical representative: p > 0, or p = 0 and r >= 0; flipping sends (p, r, m, n) to (-p, -r, -m mod 24, -n) *)
canon[{p_, r_}, m_, n_, mod_] := If[p > 0 || (p == 0 && r >= 0), {{p, r}, Mod[m, mod], n, 1}, {{-p, -r}, Mod[-m, mod], -n, -1}];
cE = Table[canon[pE[[r]], mE[[r]], nE[[r]], 24], {r, 36}];
cD = Table[canon[pD[[r]], 3 mD[[r]], nD[[r]], 24], {r, 12}];
keys = Union[cE[[All, 1]]];
Print["  E6 rows (p, r): roots as (b, phase exponent of zeta_24, n = (B_{-1}/2i, B_[4]/i sqrt2)), after the flip to p > 0 or p = 0 <= r"];
Do[Print["    ", k, ":  ", Table[{posE[[r]], cE[[r, 2]], cE[[r, 3]]}, {r, Flatten[Position[cE[[All, 1]], k]]}]], {k, keys}];
Print["  D4 roots on the diagonal: (b, (p, r), phase exponent, n = (B_{-1}/2i, mean of B_a, B_b, B_ab / i sqrt2))"];
Do[Print["    ", posD[[r]], "  ", cD[[r, 1]], "  ", cD[[r, 2]], "  ", cD[[r, 3]]], {r, 12}];

(* ============================== S2 ============================== *)
section["S2  the identity by rows"];
(* D4 row of an E6 row k = (p, r): single-root rows keep (p, r); nine-root rows are matched to (3p, 3r) *)
rowsE[k_] := Flatten[Position[cE[[All, 1]], k]];
rowsD[k_] := Flatten[Position[cD[[All, 1]], k]];
typ = Table[With[{n = Length[rowsE[k]]}, Which[k === {0, 0}, "zero", n == 1, "single", n == 9, "triple", True, "other"]], {k, keys}];
chk["row types: " <> ToString[Table[{keys[[i]], typ[[i]], Length[rowsE[keys[[i]]]]}, {i, Length[keys]}]] <>
   "; the rows are (0,0) with six roots, three single rows and three rows of nine roots",
  Sort[typ] === Sort[{"zero", "single", "single", "single", "triple", "triple", "triple"}] && Length[rowsE[{0, 0}]] == 6];
dRow[i_] := If[typ[[i]] === "triple", 3 keys[[i]], keys[[i]]];
chk["every D4 root lies in exactly one matched row: the single rows meet a triality orbit of three D4 roots with the same (p, r), the nine-root rows one D4 root with (3p, 3r)",
  Sort[Flatten[Table[rowsD[dRow[i]], {i, Length[keys]}]]] === Range[12] &&
   And @@ Table[Length[rowsD[dRow[i]]] == Switch[typ[[i]], "single", 3, "triple", 1, "zero", 0], {i, Length[keys]}]];
chk["in the (0,0) row the derivative factor vanishes (p = r = 0 means d_[4]u = d_{-1}u = 0), so the row contributes 0",
  And @@ (AE[[#, 1]] === 0 && AE[[#, 2]] === 0 & /@ rowsE[{0, 0}])];
chk["TRIPLICATION: K(q) + K(omega q) + K(omega^2 q) = 3 K(q^3), omega = zeta_24^8, and K(1/q) = -K(q) (identities of rational functions)",
  zeroExact[K[q] + K[om q] + K[red[om^2] q] - 3 K[q^3]] && zeroExact[K[1/q] + K[q]]];
chk["in each nine-root row the phase exponents are m, m + 8, m + 16 (mod 24), three roots each, with a common n; the matched D4 root has phase 3m and n equal to that n",
  And @@ Table[If[typ[[i]] =!= "triple", True,
     With[{ph = cE[[rowsE[keys[[i]]], 2]], ns = cE[[rowsE[keys[[i]]], 3]], d = rowsD[dRow[i]][[1]]},
      With[{m0 = Min[ph]}, Sort[Mod[ph - m0, 24]] === {0, 0, 0, 8, 8, 8, 16, 16, 16} && Length[Union[ns]] == 1 &&
        Mod[cD[[d, 2]] - 3 m0, 24] == 0 && cD[[d, 3]] === First[ns]]]], {i, Length[keys]}]];
chk["in each single row the E6 root and the three D4 roots have the same phase, and the E6 n equals the sum of the D4 n over the orbit",
  And @@ Table[If[typ[[i]] =!= "single", True,
     With[{e = rowsE[keys[[i]]][[1]], ds = rowsD[dRow[i]]},
      Union[cD[[ds, 2]]] === {cE[[e, 2]]} && Total[cD[[ds, 3]]] === cE[[e, 3]]]], {i, Length[keys]}]];
QE[r_] := w^mE[[r]] X1^(-pE[[r, 1]]) X2^(-pE[[r, 2]]);
QD[r_] := w^(3 mD[[r]]) X1^(-pD[[r, 1]]) X2^(-pD[[r, 2]]);
termE[r_, {g_, h_, mm_}] := red[AE[[r, g]] AE[[r, h]] BE[[r, mm]]] K[QE[r]];
termD[r_, {x_, y_, mm_}] := Sum[x[[g]] y[[h]] red[AD[[r, g]] AD[[r, h]]], {g, 4}, {h, 4}] red[BD[[r, mm]]] K[QD[r]];
prods = {{"1_[-1]*1_[-1] -> [-1]", {1, 1, 1}, {vM, vM, 1}}, {"1_[-1]*1_[-1] -> [4]", {1, 1, 2}, {vM, vM, 2}},
   {"1_[4]*1_[-1] -> [-1]", {2, 1, 1}, {vE, vM, 1}}, {"1_[4]*1_[-1] -> [4]", {2, 1, 2}, {vE, vM, 2}},
   {"1_[4]*1_[4] -> [-1]", {2, 2, 1}, {vE, vE, 1}}, {"1_[4]*1_[4] -> [4]", {2, 2, 2}, {vE, vE, 2}}};
grp = Table[zeroExact[Sum[termE[r, p[[2]]], {r, rowsE[keys[[i]]]}] - Sum[termD[r, p[[3]]], {r, rowsD[dRow[i]]}]], {p, prods}, {i, Length[keys]}];
chk["ROW BY ROW: for each of the six structure constants and each of the seven rows the E6 and D4 contributions agree exactly (" <>
   ToString[Count[Flatten[grp], True]] <> "/42)", And @@ Flatten[grp]];

(* ============================== S3 ============================== *)
section["S3  the identity directly, and closure"];
cupE[g_, h_, mm_] := Sum[termE[r, {g, h, mm}], {r, 36}];
cupD[x_, y_, mm_] := Sum[termD[r, {x, y, mm}], {r, 12}];
Do[chk["EXACT: " <> p[[1]] <> " on the E6 slice = on the D4 triality diagonal", zeroExact[cupE @@ p[[2]] - cupD @@ p[[3]]]], {p, prods}];
chk["closure on the E6 slice: the [3],[3'],[6],[6']-components of the slice products vanish identically",
  And @@ Flatten[Table[zeroExact[cupE[g, h, mm]], {g, 2}, {h, 2}, {mm, 3, 6}]]];
chk["closure on the D4 diagonal: the b- and ab-components of the diagonal products equal the a-component identically",
  And @@ Flatten[Table[zeroExact[cupD[x, y, 2] - cupD[x, y, mm]], {x, {vM, vE}}, {y, {vM, vE}}, {mm, 3, 4}]]];
nv[c_, a_, b_] := c /. {X1 -> SetPrecision[a, 60], X2 -> SetPrecision[b, 60], w -> N[Exp[2 Pi I/24], 60]};
chk["non-vacuity: each of the six functions takes different values at (X1,X2) = (2,3) and (3,5)",
  And @@ Table[Abs[nv[cupE @@ p[[2]], 2, 3] - nv[cupE @@ p[[2]], 3, 5]] > 10^-3, {p, prods}]];

(* ============================== S4 ============================== *)
section["S4  the cone transfer"];
chiE = "chi" /. data; szE = "clSize" /. data; dE = "dims" /. data;
compsE = Table[Expand[(v0 chiE[[al, 1]] + vm szE[[2]] chiE[[al, 2]] + v4 szE[[3]] chiE[[al, 3]])/dE[[al]]], {al, 7}];
compsQ = Table[Expand[(v0 chiD[[al, 1]] + vm chiD[[al, 2]] + v4 (2 chiD[[al, 3]] + 2 chiD[[al, 4]] + 2 chiD[[al, 5]]))/chiD[[al, 1]]], {al, 5}];
Print["  2T idempotent components of v0 1_0 + vm 1_{-1} + v4 1_[4]: ", compsE];
Print["  Q_8 idempotent components of v0 1_0 + vm 1_{-1} + v4 E:      ", compsQ];
chk["the two lists contain the same three linear forms: A = v0+vm+6v4, B = v0+vm-2v4, C = v0-vm (2T: A three times, C three times, B once; Q_8: A once, B three times, C once)",
  Sort[Union[compsE]] === Sort[Union[compsQ]] === Sort[{v0 + vm + 6 v4, v0 + vm - 2 v4, v0 - vm}] &&
   Count[compsE, v0 + vm + 6 v4] == 3 && Count[compsE, v0 - vm] == 3 && Count[compsQ, v0 + vm - 2 v4] == 3];
chk["the ages agree: [4] of 2T and [a],[b],[ab] of Q_8 are (1/4,3/4), -1 is (1/2,1/2), so Delta is the same on the corresponding sectors",
  ("ages" /. data)[[2]] === {1/2, 1/2} && Sort[("ages" /. data)[[3]]] === {1/4, 3/4}];

(* ============================== S5 ============================== *)
section["S5  cross-check through total degree 4 against the E6 pipeline (jop-e6-NJ4.m)"];
jd = Get[FileNameJoin[{E6DIR, "jop-e6-NJ4.m"}]];
JE = "J" /. jd; varsE = "vars" /. jd;
DD = 4; QDEG = 2;
tv2 = {t2, t1};                                                  (* tau_[4], tau_{-1} *)
cutDeg[e_, d_] := With[{ex = Expand[e /. Thread[tv2 -> $t tv2]]}, Sum[Coefficient[ex, $t, pp], {pp, 0, d}]];
homDeg[e_, d_] := Coefficient[Expand[e /. Thread[tv2 -> $t tv2]], $t, d];
gCo[r_, d_] := Module[{g0 = invQ[1 - r], gs}, gs = {g0}; Do[AppendTo[gs, red[r g0 Sum[gs[[k + 1]]/(n - k)!, {k, 0, n - 1}]]], {n, 1, d}]; gs];
uDiag = Table[red[AD[[r]] . {t1, t2, t2, t2}], {r, 12}];
KserD[r_] := With[{gs = gCo[red[w^(3 mD[[r]])], QDEG]}, cutDeg[red[-1 + 2 Sum[gs[[n + 1]] If[n == 0, 1, Expand[(-uDiag[[r]])^n]], {n, 0, QDEG}]], QDEG]];
Kd = Table[KserD[r], {r, 12}];
basisV = {vE, vM};                                               (* order ([4] <-> E, [-1]) *)
outIdx = {2, 1};                                                 (* output: E-coefficient = a-component; [-1] *)
Cd = Table[cutDeg[red[Sum[Sum[basisV[[g, i]] basisV[[h, j]] red[AD[[r, i]] AD[[r, j]]], {i, 4}, {j, 4}] red[BD[[r, outIdx[[mm]]]]] Kd[[r]], {r, 12}]], QDEG],
   {g, 2}, {h, 2}, {mm, 2}];
C0d = {{6, 0}, {0, 1}};
chk["the diagonal structure constants have rational Taylor coefficients (no w, no Indeterminate) and are not all zero",
  FreeQ[Cd, w] && FreeQ[Cd, Indeterminate] && Count[Flatten[Cd], Except[0]] > 3];
solveJ[] := Module[{J = <||>, ok = True, H, f},
   J[1] = {1, 0, 0}; J[0] = {0, t2, t1}; Do[J[k] = {0, 0, 0}, {k, -DD, -1}];
   Do[Do[H = Table[cutDeg[C0d[[g, h]] Lookup[J, k + 2, {0, 0, 0}][[c]] + Sum[Cd[[g, h, mm]] D[J[k + 1][[c]], tv2[[mm]]], {mm, 2}], n - 2], {g, 2}, {h, 2}, {c, 3}];
      f = Table[Sum[tv2[[g]] tv2[[h]] homDeg[H[[g, h, c]], n - 2], {g, 2}, {h, 2}]/(n (n - 1)), {c, 3}];
      ok = ok && And @@ Flatten[Table[Expand[D[f[[c]], tv2[[g]], tv2[[h]]] - homDeg[H[[g, h, c]], n - 2]] === 0, {g, 2}, {h, 2}, {c, 3}]];
      J[k] = J[k] + f, {n, 2, DD}], {k, -1, 1 - DD, -1}];
   <|"J" -> J, "ok" -> ok|>];
sol = solveJ[];
chk["the D4 diagonal system integrates at every step", sol["ok"]];
JD = Sum[sol["J"][k] z^k, {k, 1 - DD, 1}];                         (* components (1_0, E, 1_{-1}) *)
JEs = Table[cutDeg[Expand[JE[[c]] /. Thread[varsE -> {t1, t2, 0, 0, 0, 0}]], DD], {c, {1, 3, 2}}];   (* E6 components 0, [4], [-1] *)
nco = Total[Length[CoefficientRules[Expand[z^DD #], {t1, t2, z}]] & /@ JEs];
chk["J^OP of [C^2/2T] on the slice (from jop-e6-NJ4.m) = J^OP of the D4 resolution on the triality diagonal, components 0, [4] <-> E, [-1], through total degree 4, every power of z (" <>
   ToString[nco] <> " nonzero coefficients)", Expand[JEs - JD] === {0, 0, 0} && nco > 20];

(* ============================== S6 ============================== *)
section["S6  controls (each must be detected)"];
chk["CONTROL: tau_{-1} -> -tau_{-1} on the D4 side (X2 -> 1/X2) breaks the identity",
  ! (And @@ Table[zeroExact[cupE @@ p[[2]] - (cupD @@ p[[3]] /. X2 -> 1/X2)], {p, prods}])];
chk["CONTROL: tau_[4] -> 2 tau_[4] on the D4 side (X1 -> X1^2) breaks the identity",
  ! (And @@ Table[zeroExact[cupE @@ p[[2]] - (cupD @@ p[[3]] /. X1 -> X1^2)], {p, prods}])];
chk["CONTROL: the triplication formula without its factor 3 is false", ! zeroExact[K[q] + K[om q] + K[red[om^2] q] - K[q^3]]];
chk["CONTROL: the D4 diagonal with E replaced by 1_[a] alone (no triality sum) does not match",
  ! (And @@ Table[zeroExact[cupE @@ p[[2]] - (cupD[p[[3, 1]] /. {vE -> {0, 1, 0, 0}}, p[[3, 2]] /. {vE -> {0, 1, 0, 0}}, p[[3, 3]]])], {p, prods}])];
chk["CONTROL: the E6 data with the conjugate roots of unity (w^m -> w^-m) do not match",
  ! (And @@ Table[zeroExact[Sum[red[AE[[r, p[[2, 1]]]] AE[[r, p[[2, 2]]]] BE[[r, p[[2, 3]]]]] K[w^Mod[-mE[[r]], 24] X1^(-pE[[r, 1]]) X2^(-pE[[r, 2]])], {r, 36}] -
       cupD @@ p[[3]]], {p, prods}])];
chk["CONTROL: exchanging the [4]- and [-1]-components of J^OP on the slice breaks S5", Expand[JEs[[2]] - JD[[3]]] =!= 0];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
chk["no Mathematica message was displayed during the run (" <> ToString[Length[$msgLog]] <> " recorded)", $msgLog === {}];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
