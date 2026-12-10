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
   verify-E7-Slice2T.wls          THE 2T-SLICE LEMMA FOR TYPE E7

   2T (binary tetrahedral, order 24, type E6) is the normal subgroup of index 2 of 2O (binary octahedral, order 48,
   type E7).  The classes of 2O contained in 2T are 1, -1, [4], [3], [6]; the classes [8], [8'], [4'] are not.  The
   SLICE of the E7 resolution is {tau_[8] = tau_[8'] = tau_[4'] = 0} with sector basis (1_0, 1_[-1], 1_[4], 1_[3],
   1_[6]).  In 2T the classes [3] and [6] of 2O each split in two; the matching locus on the E6 side is
   Fix(sigma) = {tau_[3'] = tau_[3], tau_[6'] = tau_[6]}, and
        iota: 1_0 -> 1_0, 1_[-1] -> 1_[-1], 1_[4] -> 1_[4], 1_[3] -> 1_[3] + 1_[3'], 1_[6] -> 1_[6] + 1_[6'],
   i.e. K^{2O}_[3] = K^{2T}_[3] + K^{2T}_[3'] and K^{2O}_[6] = K^{2T}_[6] + K^{2T}_[6'] on class sums.  Because the two
   components of iota(1_[3]) are equal on Fix(sigma), the OUTPUT convention is the COMMON VALUE of the E6 [3]- and
   [3']-components (equivalently their mean), not their sum; same for [6].

   Both resolutions: eq:cres (Bryan-Gholampour Thm 1, lambda = 1) transported by eq:Mdict,
        C^m_gh = sum_beta A_{g,beta} A_{h,beta} B_{beta,m} K(Q_beta),  C^0_gh = |G| eta_gh,  K(Q) = (1+Q)/(1-Q),
        A = (Cart . beta) . Minv,  B = Mmat . beta,  Q_beta = zeta_{|G|}^{m_beta} e^{-u_beta},  u_beta = A_beta . tau.

   S0  data: both dictionaries satisfy M Minv = 1 and M^T eta M = -Cart; the degree-0 products (the class algebras of
       2O restricted to 2T, and of 2T) agree under iota, including the unit components |G| eta with |G| = 48 and 24.
   S1  the restricted linear forms; the four slice coordinates are parametrised by X_j = exp(i tau_j/c_j) with the
       scalings c determined from the data, not assumed.  Root tables.
   S2  THE PROOF STRUCTURE: the 63 E7 and 36 E6 roots grouped by their restricted data, row by row.
   S3  THE IDENTITY, exactly, as rational functions in the four exponentials, for every (g,h) and every slice output m;
       closure on both sides.
   S4  the cone transfer: idempotent components and ages.
   S5  cross-check to total degree 4 against jop-e7-NJ4.m and jop-e6-NJ6.m (both the cup products and J^OP).
   S6  controls, each of which must be detected.

   Exact arithmetic in Q(zeta_48): w with w^16 = w^8 - 1.  The E6 data lives in Q(zeta_24) (1 - w^4 + w^8) and is
   embedded by w -> w^2.  Identities of rational functions in X1..X4 are tested on the numerator of Together, reduced
   modulo the cyclotomic polynomial.
   Reads e7-group-data.m, e6-group-data.m, jop-e7-NJ4.m, jop-e6-NJ6.m.  PASS/FAIL per check; exit 0 iff all pass; the
   last check fails if any Mathematica message was displayed.
   ========================================================================== *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm]]]]]];
PDIR = pkgData <> "";
E7DIR = PDIR <> "/e7"; E6DIR = PDIR <> "/e6";
SELF = pkgScript;
INPUTS = {E7DIR <> "/e7-group-data.m", E6DIR <> "/e6-group-data.m", E7DIR <> "/jop-e7-NJ4.m", E6DIR <> "/jop-e6-NJ6.m"};
Print["verify-E7-Slice2T.wls   ", $Version, "   ", DateString[]];
Print["  script MD5 ", IntegerString[FileHash[SELF, "MD5"], 16, 32]];
Do[If[! FileExistsQ[f], Print["FAIL  missing input ", f]; Exit[2]];
  Print["  input ", FileNameTake[f], " MD5 ", IntegerString[FileHash[f, "MD5"], 16, 32]], {f, INPUTS}];

cyc = w^16 - w^8 + 1;
red[e_List] := Map[red, e];
red[e_] := PolynomialRemainder[Expand[e], cyc, w];
invQ[p_] := Module[{g = PolynomialExtendedGCD[red[p], cyc, w]}, red[g[[2, 1]]/g[[1]]]];
zeroExact[e_] := red[Expand[Numerator[Together[e]]]] === 0;
K[q_] := (1 + q)/(1 - q);
NW[e_] := Chop[N[e /. w -> Exp[2 Pi I/48], 40], 10^-25];
emb[e_] := red[Expand[e /. w -> w^2]];

(* ============================== S0 ============================== *)
section["S0  data"];
d7 = Get[INPUTS[[1]]]; d6 = Get[INPUTS[[2]]];
{M7, Mi7, C7, pos7, m7, eta7, chi7, sz7, ag7, cn7, mk7} =
  {"Mmat", "Minv", "Cart", "posRoots", "mBeta", "etaJK", "chi", "clSize", "ages", "classNames", "marks"} /. d7;
{M6r, Mi6r, C6, pos6, m6, eta6r, chi6r, sz6, ag6, cn6, mk6} =
  {"Mmat", "Minv", "Cart", "posRoots", "mBeta", "etaJK", "chi", "clSize", "ages", "classNames", "marks"} /. d6;
M6 = emb[M6r]; Mi6 = emb[Mi6r]; chi6 = emb[chi6r]; eta6 = eta6r;
chk["E7 = 2O: classes " <> ToString[cn7] <> ", |G| = " <> ToString[Total[sz7]] <> ", 63 positive roots; M Minv = 1; M^T eta M = -Cart",
  cn7 === {"1", "-1", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"} && Total[sz7] == 48 && Length[pos7] == 63 &&
   ("cyclotomic" /. d7) === 1 - w^8 + w^16 && red[M7 . Mi7] === IdentityMatrix[7] &&
   red[Transpose[M7] . eta7[[2 ;; 8, 2 ;; 8]] . M7 + C7] === ConstantArray[0, {7, 7}]];
chk["E6 = 2T: classes " <> ToString[cn6] <> ", |G| = " <> ToString[Total[sz6]] <> ", 36 positive roots; Q(zeta_24) embeds in Q(zeta_48) by w -> w^2; M Minv = 1; M^T eta M = -Cart",
  cn6 === {"1", "-1", "[4]", "[3]", "[3']", "[6]", "[6']"} && Total[sz6] == 24 && Length[pos6] == 36 &&
   Expand[(1 - w^4 + w^8) /. w -> w^2] === 1 - w^8 + w^16 && red[M6 . Mi6] === IdentityMatrix[6] &&
   red[Transpose[M6] . eta6[[2 ;; 7, 2 ;; 7]] . M6 + C6] === ConstantArray[0, {6, 6}]];
A7 = Table[red[(C7 . b) . Mi7], {b, pos7}];  B7 = Table[red[M7 . b], {b, pos7}];
A6 = Table[red[(C6 . b) . Mi6], {b, pos6}];  B6 = Table[red[M6 . b], {b, pos6}];
(* iota on inputs: E7 slice sector g -> E6 combination vin[[g]] of the six twisted E6 sectors *)
vin = {{1, 0, 0, 0, 0, 0}, {0, 1, 0, 0, 0, 0}, {0, 0, 1, 1, 0, 0}, {0, 0, 0, 0, 1, 1}};
AA7 = Table[red[A7[[r, g]] A7[[r, h]]], {r, 63}, {g, 4}, {h, 4}];
A6i = Table[red[Sum[vin[[g, a]] A6[[r, a]], {a, 6}]], {r, 36}, {g, 4}];
AA6 = Table[red[A6i[[r, g]] A6i[[r, h]]], {r, 36}, {g, 4}, {h, 4}];
(* iota on outputs: the COMMON VALUE of the two split components, i.e. their mean *)
bo6 = Table[red[{B6[[r, 1]], B6[[r, 2]], (B6[[r, 3]] + B6[[r, 4]])/2, (B6[[r, 5]] + B6[[r, 6]])/2}], {r, 36}];
chk["no root of either root system has m_beta = 0 mod its group order, so no K(Q) is evaluated at Q = 1 in degree 0",
  FreeQ[Mod[m7, 48], 0] && FreeQ[Mod[2 m6, 48], 0]];
q07[r_] := With[{ph = red[w^m7[[r]]]}, red[(1 + ph) invQ[1 - ph]]];
q06[r_] := With[{ph = red[w^(2 m6[[r]])]}, red[(1 + ph) invQ[1 - ph]]];
c07 = Table[red[Sum[AA7[[r, g, h]] B7[[r, mm]] q07[r], {r, 63}]], {g, 4}, {h, 4}, {mm, 7}];
c06 = Table[red[Sum[AA6[[r, g, h]] bo6[[r, mm]] q06[r], {r, 36}]], {g, 4}, {h, 4}, {mm, 4}];
u07 = Table[48 eta7[[g + 1, h + 1]], {g, 4}, {h, 4}];
u06 = Table[24 Sum[vin[[g, a]] vin[[h, b]] eta6[[a + 1, b + 1]], {a, 6}, {b, 6}], {g, 4}, {h, 4}];
Print["  degree 0, twisted parts C^m_gh(0) for m = [-1], [4], [3], [6]  (2O on the left, 2T under iota on the right)"];
Do[Print["    ", {cn7[[g + 1]], cn7[[h + 1]]}, "  2O ", c07[[g, h, 1 ;; 4]], "  2T ", c06[[g, h]], "   unit ", u07[[g, h]], " / ", u06[[g, h]]], {g, 4}, {h, g, 4}];
chk["the class algebra of 2O closes on {1, -1, [4], [3], [6]}: the [8], [8'], [4'] components of every degree-0 product of slice sectors vanish",
  Union[Flatten[c07[[All, All, 5 ;; 7]]]] === {0}];
chk["degree 0 agrees under iota: C^m_gh(0) equal for all g,h and all four slice outputs (the mean of the split components on the 2T side), and the unit components 48 eta^{2O} = 24 eta^{2T} = diag(1, 6, 8, 8)",
  c07[[All, All, 1 ;; 4]] === c06 && u07 === u06 && u07 === DiagonalMatrix[{1, 6, 8, 8}]];

(* ============================== S1 ============================== *)
section["S1  the restricted linear forms on the two loci"];
iinv = red[w^36];   (* 1/i, since i = w^12 *)
co7 = Table[red[iinv A7[[r, {1, 2, 3, 4}]]], {r, 63}];
co6 = Table[red[iinv A6i[[r]]], {r, 36}];
chk["u_beta/i is real on both loci (its image under complex conjugation w -> w^-1 equals itself)",
  red[co7 /. w -> w^47] === co7 && red[co6 /. w -> w^47] === co6];
(* the scaling of coordinate j is fixed by the coefficient of smallest modulus occurring in column j, on either side *)
unit = Table[Module[{all = Join[co7[[All, j]], co6[[All, j]]], av, u},
    av = Abs[NW[all]] /. x_ /; x < 10^-12 -> 10^9;
    u = all[[First[Ordering[av, 1]]]]; If[Re[NW[u]] < 0, red[-u], u]], {j, 4}];
cJ = invQ[#] & /@ unit;
Print["  u_beta = i (p1 tau_{-1}/c1 + p2 tau_[4]/c2 + p3 tau_[3]/c3 + p4 tau_[6]/c4) with"];
Print["    units u_j = ", unit];
Print["    c_j = 1/u_j = ", cJ, "  =  ", NW[cJ]];
chk["the scalings determined from the data are c = (c_[-1], c_[4], c_[3], c_[6]) = (24, 4 sqrt2, 2 sqrt3, 6): c1 = 24, c2^2 = 32, c3^2 = 12, c4 = 6",
  cJ[[1]] === 24 && red[cJ[[2]]^2] === 32 && red[cJ[[3]]^2] === 12 && cJ[[4]] === 6 && And @@ (Positive[Re[NW[#]]] & /@ cJ)];
p7 = Table[red[co7[[r, j]] invQ[unit[[j]]]], {r, 63}, {j, 4}];
p6 = Table[red[co6[[r, j]] invQ[unit[[j]]]], {r, 36}, {j, 4}];
chk["with the SAME parametrisation X_j = exp(i tau_j/c_j) on both loci all exponents p are integers (E7 ranges " <>
   ToString[Table[MinMax[p7[[All, j]]], {j, 4}]] <> ", E6 " <> ToString[Table[MinMax[p6[[All, j]]], {j, 4}]] <> ")",
  And @@ (IntegerQ /@ Flatten[p7]) && And @@ (IntegerQ /@ Flatten[p6])];
chk["on the E6 side the exponents of tau_{-1} and tau_[4] are all EVEN, those of tau_[3] and tau_[6] are of both parities: " <>
   ToString[Table[And @@ (EvenQ /@ p6[[All, j]]), {j, 4}]],
  Table[And @@ (EvenQ /@ p6[[All, j]]), {j, 4}] === {True, True, False, False}];
bun = {1/2, red[invQ[red[w^6 + w^42]]], red[invQ[red[w^4 + w^44]]], 1};   (* B/i divided by 2, sqrt2, sqrt3, 1 *)
n7 = Table[red[iinv B7[[r, j]] bun[[j]]], {r, 63}, {j, 4}];
n6 = Table[red[iinv bo6[[r, j]] bun[[j]]], {r, 36}, {j, 4}];
chk["the normalised output factors n = B/(i (2, sqrt2, sqrt3, 1)) are integers on the E7 side and half-integers on the E6 side",
  And @@ (IntegerQ /@ Flatten[n7]) && And @@ (IntegerQ /@ Flatten[2 n6])];
sg[p_] := If[p === {0, 0, 0, 0} || (FirstCase[p, x_ /; x != 0] /. _Missing -> 1) > 0, 1, -1];
f7 = sg /@ p7; f6 = sg /@ p6;                                   (* +1, or -1 if the root must be flipped *)
key7 = Table[Append[f7[[r]] p7[[r]], Mod[f7[[r]] m7[[r]], 48]], {r, 63}];
key6 = Table[Append[f6[[r]] p6[[r]], Mod[f6[[r]] 2 m6[[r]], 48]], {r, 36}];
kk7 = Table[f7[[r]] p7[[r]], {r, 63}]; kk6 = Table[f6[[r]] p6[[r]], {r, 36}];
K7 = Union[kk7]; K6 = Union[kk6];
row7[k_] := Flatten[Position[kk7, k]]; row6[k_] := Flatten[Position[kk6, k]];
Print["  E7 root table, grouped by the canonical key p (after the flip beta -> -beta that makes the first nonzero p positive);"];
Print["  entries {root, phase of zeta_48, n = (B_{-1}/2i, B_[4]/i sqrt2, B_[3]/i sqrt3, B_[6]/i)}"];
Do[Print["    ", k, " (", Length[row7[k]], "):  ", Table[{r, key7[[r, 5]], f7[[r]] n7[[r]]}, {r, row7[k]}]], {k, K7}];
Print["  E6 root table; n uses the COMMON VALUE (mean) of the [3]/[3'] and [6]/[6'] components"];
Do[Print["    ", k, " (", Length[row6[k]], "):  ", Table[{r, key6[[r, 5]], f6[[r]] n6[[r]]}, {r, row6[k]}]], {k, K6}];

(* ============================== S2 ============================== *)
section["S2  the proof structure: the rows"];
chk["K(1/Q) = -K(Q) (orients a root) and K(q) + K(-q) = 2 K(q^2) (the index-2 duplication), as identities of rational functions",
  zeroExact[K[1/q] + K[q]] && zeroExact[K[q] + K[-q] - 2 K[q^2]]];
typ = Table[Which[k === {0, 0, 0, 0}, "zero", MemberQ[K6, k] && MemberQ[K6, 2 k], "AMBIGUOUS",
    MemberQ[K6, k], "direct", MemberQ[K6, 2 k], "doubling", True, "UNMATCHED"], {k, K7}];
mrow[i_] := If[typ[[i]] === "direct", row6[K7[[i]]], If[typ[[i]] === "doubling", row6[2 K7[[i]]], {}]];
Print["  row types found: ", Tally[typ]];
Do[Print["    ", typ[[i]], "  E7 key ", K7[[i]], " (", Length[row7[K7[[i]]]], " roots)  <->  E6 key ",
   If[typ[[i]] === "doubling", 2 K7[[i]], If[typ[[i]] === "direct", K7[[i]], "-"]], " (", Length[mrow[i]], " roots)"], {i, Length[K7]}];
chk["every E7 key is of exactly one type: " <> ToString[Tally[typ]] <> "; no key is both direct and doubling, none is unmatched",
  FreeQ[typ, "AMBIGUOUS"] && FreeQ[typ, "UNMATCHED"] && Sort[Tally[typ]] === Sort[{{"zero", 1}, {"direct", 12}, {"doubling", 12}}]];
chk["the rows partition both root systems: the E7 rows cover all 63 roots, the matched E6 rows cover all 36, each exactly once",
  Sort[Flatten[row7 /@ K7]] === Range[63] && Sort[Flatten[Table[mrow[i], {i, Length[K7]}]]] === Range[36]];
chk["the zero row p = 0 has " <> ToString[Length[row7[{0, 0, 0, 0}]]] <> " E7 roots and no E6 partner; for them A_{g,beta} = 0 for all four slice sectors, so they contribute 0 to every slice structure constant",
  Length[row7[{0, 0, 0, 0}]] == 3 && Union[Flatten[Table[A7[[r, 1 ;; 4]], {r, row7[{0, 0, 0, 0}]}]]] === {0}];
chk["DIRECT rows (12): one E7 root, matched by two E6 roots with the same key and the same phase; the E6 restricted linear form equals the E7 one (A^{2T} o iota = A^{2O}) and each E6 root carries HALF the E7 output, so 1 x n K(Q) = 2 x (n/2) K(Q)",
  And @@ Table[With[{i = Position[typ, "direct"][[j, 1]]},
     With[{e7 = row7[K7[[i]]], e6 = mrow[i]},
      Length[e7] == 1 && Length[e6] == 2 && Union[key6[[e6, 5]]] === {key7[[e7[[1]], 5]]} &&
       And @@ Table[f6[[s]] A6i[[s]] === f7[[e7[[1]]]] A7[[e7[[1]], 1 ;; 4]] &&
          f6[[s]] bo6[[s]] === red[f7[[e7[[1]]]] B7[[e7[[1]], 1 ;; 4]]/2], {s, e6}]]], {j, Count[typ, "direct"]}]];
chk["DOUBLING rows (12): four E7 roots whose phases take two values m and m + 24 (two roots each) with one common output n, matched by ONE E6 root with key 2k, phase 2m and the SAME n; there A^{2T} o iota = 2 A^{2O}, so the E6 quadratic factor is 4 times the E7 one and 2[K(q) + K(-q)] = 4 K(q^2) closes the row",
  And @@ Table[With[{i = Position[typ, "doubling"][[j, 1]]},
     With[{e7 = row7[K7[[i]]], e6 = mrow[i]},
      Length[e7] == 4 && Length[e6] == 1 &&
       With[{phs = key7[[e7, 5]], m0 = Min[key7[[e7, 5]]]},
        Sort[phs - m0] === {0, 0, 24, 24} && Length[Union[Table[f7[[r]] B7[[r, 1 ;; 4]], {r, e7}]]] == 1 &&
         Mod[key6[[e6[[1]], 5]] - 2 m0, 48] == 0 &&
         f6[[e6[[1]]]] A6i[[e6[[1]]]] === red[2 f7[[e7[[1]]]] A7[[e7[[1]], 1 ;; 4]]] &&
         f6[[e6[[1]]]] bo6[[e6[[1]]]] === red[f7[[e7[[1]]]] B7[[e7[[1]], 1 ;; 4]]]]]], {j, Count[typ, "doubling"]}]];
Mon[k_] := w^k[[5]] X1^(-k[[1]]) X2^(-k[[2]]) X3^(-k[[3]]) X4^(-k[[4]]);
t7[r_, g_, h_, mm_] := f7[[r]] red[AA7[[r, g, h]] B7[[r, mm]]] K[Mon[key7[[r]]]];
t6[r_, g_, h_, mm_] := f6[[r]] red[AA6[[r, g, h]] bo6[[r, mm]]] K[Mon[key6[[r]]]];
ghmAll = Flatten[Table[{g, h, mm}, {g, 4}, {h, g, 4}, {mm, 4}], 2];
rowOK = Flatten[Table[zeroExact[Sum[t7[r, gh[[1]], gh[[2]], gh[[3]]], {r, row7[K7[[i]]]}] -
      Sum[t6[r, gh[[1]], gh[[2]], gh[[3]]], {r, mrow[i]}]], {gh, ghmAll}, {i, Length[K7]}]];
chk["ROW BY ROW: for each of the 40 slice structure constants (10 pairs g <= h, 4 outputs) and each of the 25 rows, the E7 and E6 contributions agree exactly as rational functions (" <>
   ToString[Count[rowOK, True]] <> "/" <> ToString[Length[rowOK]] <> ")", And @@ rowOK];

(* ============================== S3 ============================== *)
section["S3  the identity, exactly, for every (g,h) and every slice output"];
merge[pairs_] := DeleteCases[{#[[1, 1]], red[Total[#[[All, 2]]]]} & /@ GatherBy[pairs, First], {_, 0}];
pr7[g_, h_, mm_] := Table[{key7[[r]], f7[[r]] red[AA7[[r, g, h]] B7[[r, mm]]]}, {r, 63}];
pr6[g_, h_, mm_, bb_] := Table[{key6[[r]], f6[[r]] red[AA6[[r, g, h]] bb[[r, mm]]]}, {r, 36}];
expr[pairs_] := Total[Table[e[[2]] K[Mon[e[[1]]]], {e, pairs}]];
diff[g_, h_, mm_] := expr[merge[Join[pr7[g, h, mm], {#[[1]], -#[[2]]} & /@ pr6[g, h, mm, bo6]]]];
cup7[g_, h_, mm_] := expr[merge[pr7[g, h, mm]]];
cup6[g_, h_, mm_, bb_] := expr[merge[pr6[g, h, mm, bb]]];
chk["every surviving term has a nonzero exponent vector p, so no denominator 1 - Q is identically zero",
  And @@ Flatten[Table[#[[1, 1 ;; 4]] =!= {0, 0, 0, 0} & /@ merge[Join[pr7[gh[[1]], gh[[2]], gh[[3]]],
       {#[[1]], -#[[2]]} & /@ pr6[gh[[1]], gh[[2]], gh[[3]], bo6]]], {gh, ghmAll}]]];
idOK = Table[zeroExact[diff @@ gh], {gh, ghmAll}];
Do[If[! idOK[[i]], Print["      MISMATCH at (g,h,m) = ", {cn7[[ghmAll[[i, 1]] + 1]], cn7[[ghmAll[[i, 2]] + 1]], cn7[[ghmAll[[i, 3]] + 1]]}]], {i, Length[idOK]}];
chk["EXACT IDENTITY: for all 10 pairs (g,h) of slice sectors and all 4 slice outputs m, the E7 structure constant on the slice equals the E6 one on Fix(sigma) under iota, as rational functions in X1, X2, X3, X4 over Q(zeta_48) (" <>
   ToString[Count[idOK, True]] <> "/40)", And @@ idOK];
plain[g_, h_, mm_] := Sum[t7[r, g, h, mm], {r, 63}] - Sum[t6[r, g, h, mm], {r, 36}];
Do[With[{tt = AbsoluteTiming[zeroExact[plain @@ gh]]},
   chk["the same identity for (g,h,m) = " <> ToString[cn7[[gh + 1]]] <>
     " without collecting equal denominators first, i.e. Together over all 63 + 36 terms (" <> ToString[Round[tt[[1]], 0.1]] <> " s)", tt[[2]]]],
  {gh, {{2, 3, 4}, {3, 3, 3}, {1, 1, 1}}}];
clo7 = Flatten[Table[zeroExact[cup7[gh[[1]], gh[[2]], mm]], {gh, ghmAll[[All, 1 ;; 2]] // Union}, {mm, 5, 7}]];
chk["closure on the E7 side: the [8], [8'], [4'] components of every product of slice sectors vanish identically (" <>
   ToString[Count[clo7, True]] <> "/" <> ToString[Length[clo7]] <> ")", And @@ clo7];
bsp = Table[{B6[[r, 1]], B6[[r, 2]], B6[[r, 3]], B6[[r, 5]]}, {r, 36}];      (* [3]-component, [6]-component *)
bspP = Table[{B6[[r, 1]], B6[[r, 2]], B6[[r, 4]], B6[[r, 6]]}, {r, 36}];     (* [3']-component, [6']-component *)
clo6 = Flatten[Table[zeroExact[cup6[gh[[1]], gh[[2]], mm, bsp] - cup6[gh[[1]], gh[[2]], mm, bspP]],
    {gh, ghmAll[[All, 1 ;; 2]] // Union}, {mm, 3, 4}]];
chk["closure on the E6 side: on Fix(sigma) the [3']-component of every product equals the [3]-component and the [6']-component equals the [6]-component, so the COMMON VALUE used by iota is well defined (" <>
   ToString[Count[clo6, True]] <> "/" <> ToString[Length[clo6]] <> ")", And @@ clo6];
cloM = Flatten[Table[zeroExact[cup6[gh[[1]], gh[[2]], gh[[3]], bsp] - cup6[gh[[1]], gh[[2]], gh[[3]], bo6]], {gh, ghmAll}]];
chk["consequently the mean used above coincides with the [3]- and [6]-components themselves (" <> ToString[Count[cloM, True]] <> "/40)", And @@ cloM];
nv[c_, x_] := c /. {X1 -> SetPrecision[x[[1]], 60], X2 -> SetPrecision[x[[2]], 60], X3 -> SetPrecision[x[[3]], 60],
    X4 -> SetPrecision[x[[4]], 60], w -> N[Exp[2 Pi I/48], 60]};
nvc = Table[Abs[nv[cup7 @@ gh, {2, 3, 5, 7}] - nv[cup7 @@ gh, {3, 5, 7, 11}]] > 10^-3, {gh, ghmAll}];
chk["non-vacuity: " <> ToString[Count[nvc, True]] <> " of the 40 structure constants take different values at (X1,X2,X3,X4) = (2,3,5,7) and (3,5,7,11), so the identity is not an identity between constants",
  Count[nvc, True] >= 30];

(* ============================== S4 ============================== *)
section["S4  the cone transfer"];
cmp7 = Table[Expand[(v0 chi7[[al, 1]] + vm sz7[[2]] chi7[[al, 2]] + v4 sz7[[3]] chi7[[al, 3]] +
      v3 sz7[[4]] chi7[[al, 4]] + v6 sz7[[5]] chi7[[al, 5]])/chi7[[al, 1]]], {al, 8}];
cmp6 = Table[Expand[red[(v0 chi6[[al, 1]] + vm sz6[[2]] chi6[[al, 2]] + v4 sz6[[3]] chi6[[al, 3]] +
       v3 (sz6[[4]] chi6[[al, 4]] + sz6[[5]] chi6[[al, 5]]) + v6 (sz6[[6]] chi6[[al, 6]] + sz6[[7]] chi6[[al, 7]]))/chi6[[al, 1]]]], {al, 7}];
Print["  2O idempotent components of v0 1_0 + vm 1_{-1} + v4 1_[4] + v3 1_[3] + v6 1_[6]:"];
Print["    ", Tally[cmp7]];
Print["  2T idempotent components of its image under iota:"];
Print["    ", Tally[cmp6]];
chk["the idempotent (irreducible-character) components of a slice vector and of its image under iota are the same five linear forms, with multiplicities (2,2,1,2,1) over the 8 irreps of 2O and (1,1,2,2,1) over the 7 irreps of 2T",
  Sort[Union[cmp7]] === Sort[Union[cmp6]] && Length[Union[cmp7]] == 5 && Total[Tally[cmp7][[All, 2]]] == 8 && Total[Tally[cmp6][[All, 2]]] == 7];
Print["  ages: 2O (1, -1, [4], [3], [6]) = ", ag7[[1 ;; 5]]];
Print["        2T (1, -1, [4], [3], [3'], [6], [6']) = ", ag6];
chk["the ages agree on corresponding sectors: -1 is (1/2,1/2), [4] is (1/4,3/4), [3] and both of [3],[3'] are (1/3,2/3), [6] and both of [6],[6'] are (1/6,5/6), so Delta is the same",
  ag7[[2 ;; 5]] === {{1/2, 1/2}, {1/4, 3/4}, {1/3, 2/3}, {1/6, 5/6}} &&
   ag6 === {{0, 0}, {1/2, 1/2}, {1/4, 3/4}, {1/3, 2/3}, {1/3, 2/3}, {1/6, 5/6}, {1/6, 5/6}}];

(* ============================== S5 ============================== *)
section["S5  cross-check through total degree 4 against the two J^OP pipelines"];
j7 = Get[INPUTS[[3]]]; j6 = Get[INPUTS[[4]]];
TV = {T1, T2, T3, T4};
cutD[e_, d_] := With[{ex = Expand[e /. Thread[TV -> $t TV]]}, Sum[Coefficient[ex, $t, k], {k, 0, d}]];
(* K(z e^{-u}) = (1 + z + z em1) (1/(1-z)) sum_k (z em1/(1-z))^k, em1 = e^{-u} - 1; the k = 0 term is written out
   because the three E7 roots with u_beta = 0 on the slice would otherwise give 0^0 *)
Kser[z_, u_, d_] := Module[{iz = invQ[red[1 - z]], em1, tt, s},
   em1 = Sum[(-u)^n/n!, {n, 1, d}];
   tt = red[z iz] em1;
   s = 1 + Sum[cutD[Expand[tt^k], d], {k, 1, d}];
   cutD[red[Expand[(1 + z + z em1) iz s]], d]];
u7f = Table[red[Sum[A7[[r, g]] TV[[g]], {g, 4}]], {r, 63}];
u6f = Table[red[Sum[A6i[[r, g]] TV[[g]], {g, 4}]], {r, 36}];
D7 = ("NJ" /. j7) - 2; D6 = ("NJ" /. j6) - 2;
Ks7 = Table[Kser[red[w^m7[[r]]], u7f[[r]], D7], {r, 63}];
Ks6 = Table[Kser[red[w^(2 m6[[r]])], u6f[[r]], D6], {r, 36}];
my7 = Table[cutD[red[Expand[Sum[AA7[[r, g, h]] B7[[r, mm]] Ks7[[r]], {r, 63}]]], D7], {g, 4}, {h, 4}, {mm, 7}];
my6 = Table[cutD[red[Expand[Sum[AA6[[r, g, h]] bo6[[r, mm]] Ks6[[r]], {r, 36}]]], D6], {g, 4}, {h, 4}, {mm, 4}];
cu7 = "Cup" /. j7; cu6 = "Cup" /. j6; vr7 = "vars" /. j7; vr6 = "vars" /. j6;
sub7 = Thread[vr7 -> {T1, T2, T3, T4, 0, 0, 0}];
sub6 = Thread[vr6 -> {T1, T2, T3, T3, T4, T4}];
cupS7 = Table[cutD[Expand[cu7[[g + 1, h + 1, mm + 1]] /. sub7], D7], {g, 4}, {h, 4}, {mm, 7}];
cupS6 = Table[cutD[Expand[Sum[vin[[g, a]] vin[[h, b]] cu6[[a + 1, b + 1, {2, 3, 4, 6}[[mm]]]], {a, 6}, {b, 6}] /. sub6], D6], {g, 4}, {h, 4}, {mm, 4}];
cupS6P = Table[cutD[Expand[Sum[vin[[g, a]] vin[[h, b]] cu6[[a + 1, b + 1, {2, 3, 5, 7}[[mm]]]], {a, 6}, {b, 6}] /. sub6], D6], {g, 4}, {h, 4}, {mm, 4}];
Print["  degrees compared: E7 total degree <= ", D7, ", E6 total degree <= ", D6,
  "; nonzero Taylor monomials: E7 ", Total[Length[CoefficientRules[#, TV]] & /@ Flatten[my7]],
  ", E6 ", Total[Length[CoefficientRules[#, TV]] & /@ Flatten[my6]]];
chk["the E7 structure constants computed here from A, B, K agree with Cup of jop-e7-NJ4.m restricted to the slice, for all g, h slice sectors and all 7 twisted outputs, through total degree " <> ToString[D7],
  Expand[my7 - cupS7] === ConstantArray[0, {4, 4, 7}]];
chk["the E6 structure constants computed here agree with Cup of jop-e6-NJ6.m on Fix(sigma) under iota (common value of the split outputs) through total degree " <> ToString[D6] <>
   ", and the [3']- and [6']-components of that Cup agree with the [3]- and [6]-components there",
  Expand[my6 - cupS6] === ConstantArray[0, {4, 4, 4}] && Expand[cupS6 - cupS6P] === ConstantArray[0, {4, 4, 4}]];
chk["consequently the two pipelines' cup products themselves match under iota through total degree " <> ToString[D7],
  Expand[cupS7[[All, All, 1 ;; 4]] - Table[cutD[cupS6[[g, h, mm]], D7], {g, 4}, {h, 4}, {mm, 4}]] === ConstantArray[0, {4, 4, 4}]];
J7 = "J" /. j7; J6 = "J" /. j6;
trunc[e_, d_] := With[{ex = Expand[e /. Thread[{aa, bb, ss, rr} -> $t {aa, bb, ss, rr}]]}, Expand[Sum[Coefficient[ex, $t, k], {k, 0, d}]]];
J7S = trunc[# /. Thread[vr7 -> {aa, bb, ss, rr, 0, 0, 0}], 4] & /@ J7;
J6S = trunc[# /. Thread[vr6 -> {aa, bb, ss, ss, rr, rr}], 4] & /@ J6;
chk["J^OP: the [8], [8'], [4'] components of J^OP of [C^2/2O] vanish on the slice, and on Fix(sigma) J_[3'] = J_[3] and J_[6'] = J_[6] for [C^2/2T] (through total degree 4)",
  J7S[[6 ;; 8]] === {0, 0, 0} && J6S[[5]] === J6S[[4]] && J6S[[7]] === J6S[[6]]];
ncoef = Total[Table[Length[CoefficientRules[Expand[J7S[[c]] z^4], {aa, bb, ss, rr, z}]], {c, 5}]];
chk["J^OP of [C^2/2O] on the slice = J^OP of [C^2/2T] on Fix(sigma), components 0, [-1], [4], [3], [6], through total degree 4 and every power of z (" <>
   ToString[ncoef] <> " nonzero coefficients)", And @@ Table[Expand[J7S[[c]] - J6S[[{1, 2, 3, 4, 6}[[c]]]]] === 0, {c, 5}] && ncoef > 100];

(* ============================== S6 ============================== *)
section["S6  controls (each MUST be detected)"];
scan = {{3, 3, 3}, {3, 3, 1}, {3, 4, 3}, {2, 3, 3}, {4, 4, 4}, {2, 2, 1}, {1, 1, 1}};
detect[f_] := Module[{bad = None}, Do[If[! TrueQ[zeroExact[f @@ gh]], bad = gh; Break[]], {gh, scan}]; bad];
c1 = detect[Function[{g, h, mm}, diff[g, h, mm] + 1]];
chk["CONTROL (a1) one structure constant perturbed by an additive constant 1 -- detected at " <> ToString[c1], c1 =!= None];
B7p = ReplacePart[B7, {1, 3} -> red[B7[[1, 3]] + 1]];
pr7p[g_, h_, mm_] := Table[{key7[[r]], f7[[r]] red[AA7[[r, g, h]] B7p[[r, mm]]]}, {r, 63}];
c2 = detect[Function[{g, h, mm}, expr[merge[Join[pr7p[g, h, mm], {#[[1]], -#[[2]]} & /@ pr6[g, h, mm, bo6]]]]]];
chk["CONTROL (a2) the output factor B of a single E7 root (root 1, sector [3]) shifted by 1 -- detected at " <> ToString[c2], c2 =!= None];
c3 = detect[Function[{g, h, mm}, expr[merge[Join[pr7[g, h, mm],
      {#[[1]], -#[[2]]} & /@ pr6[g, h, mm, Table[red[{bo6[[r, 1]], bo6[[r, 2]], 2 bo6[[r, 3]], 2 bo6[[r, 4]]}], {r, 36}]]]]]]];
chk["CONTROL (b) the iota OUTPUT convention changed from the common value to the SUM of the [3]/[3'] and [6]/[6'] components -- detected at " <> ToString[c3], c3 =!= None];
c4 = detect[Function[{g, h, mm}, expr[merge[Join[Delete[pr7[g, h, mm], 1], {#[[1]], -#[[2]]} & /@ pr6[g, h, mm, bo6]]]]]];
chk["CONTROL (c) one root dropped from the 63 (root 1) -- detected at " <> ToString[c4], c4 =!= None];
key7c = ReplacePart[key7, {1, 5} -> Mod[-key7[[1, 5]], 48]];
c5 = detect[Function[{g, h, mm}, Total[Table[e[[2]] K[Mon[e[[1]]]], {e, merge[Table[{key7c[[r]], f7[[r]] red[AA7[[r, g, h]] B7[[r, mm]]]}, {r, 63}]]}]] -
     cup6[g, h, mm, bo6]]];
chk["CONTROL (d) a wrong phase on one root (zeta_48^m replaced by its conjugate on root 1) -- detected at " <> ToString[c5], c5 =!= None];
c6 = detect[Function[{g, h, mm}, expr[merge[Join[pr7[g, h, mm],
      {#[[1]], -#[[2]]} & /@ Table[{key6[[r]], f6[[r]] red[A6[[r, {1, 2, 3, 5}[[g]]]] A6[[r, {1, 2, 3, 5}[[h]]]] bo6[[r, mm]]]}, {r, 36}]]]]]];
chk["CONTROL (e) the iota INPUT convention changed from 1_[3] + 1_[3'] to 1_[3] alone (and likewise for [6]) -- detected at " <> ToString[c6], c6 =!= None];
c7c = detect[Function[{g, h, mm}, cup7[g, h, mm] - (cup6[g, h, mm, bo6] /. X3 -> X3^2)]];
chk["CONTROL (f) tau_[3] rescaled by 2 on the E6 side only (X3 -> X3^2 there) -- detected at " <> ToString[c7c], c7c =!= None];
chk["CONTROL (g) the duplication formula without its factor 2 is false, and K(q) + K(-q) is not 2 K(q)",
  ! zeroExact[K[q] + K[-q] - K[q^2]] && ! zeroExact[K[q] + K[-q] - 2 K[q]]];
chk["CONTROL (h) exchanging the [3]- and [6]-components of J^OP on the slice breaks S5",
  Expand[J7S[[4]] - J6S[[6]]] =!= 0];

section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
chk["no Mathematica message was displayed during the run (" <> ToString[Length[$msgLog]] <> " recorded: " <> ToString[Union[$msgLog]] <> ")", $msgLog === {}];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
