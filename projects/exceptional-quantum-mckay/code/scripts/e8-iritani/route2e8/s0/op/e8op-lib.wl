(* e8op-lib.wl -- common exact machinery for the E8 orbifold-point scripts (Stage 0 agent op, 9 Oct 2026).
   READ-ONLY inputs (never copied): PJ/scripts/data/e8/e8-group-data.m (Cart, marks, posRoots in root coordinates, irrNames, dims,
   wch = central characters, Mmat/Minv = the dictionary, LW = du/dtau, Lx = du/dx, cfpt = u(xi)), and the user's weight files
   PJ/roots/Weights248.dat, Weights3875.dat, Weights147250.dat (rows: Dynkin labels in the project node order, multiplicity).
   Arithmetic: Q(zeta_NC), elements = polynomials in zz reduced mod Cyclotomic[NC, zz]; Laurent polynomials in EE = e^s with such
   coefficients; the group data's symbol w = zeta_120 = zz^(NC/120).
   Coordinates: torus points X in q-coordinates q_l = <alpha_l, X>/(2 pi i) (rational at torsion points); directions V in x-coordinates
   V_l = <alpha_l, V>; roots and weights in root coordinates c (c = Cinv . DynkinLabels), so that <omega, X> = 2 pi i c.q and <omega, V> = c.V.
   The fundamental characters u_1..u_8 (dimensions 3875, 6696000, 6899079264, 146325270, 2450240, 30380, 248, 147250) are the
   E8Char.nb polynomials in the power sums {p1..p5 of the 248, p1, p2 of the 3875, p1 of the 147250} (work/roots/chars/e8torus.wl,
   checked there against the user's data: chk1-decode.log). *)
If[! ValueQ[NC], NC = 120];
zz = \[FormalZ]; EE = \[FormalE]; phi = Cyclotomic[NC, zz];
redZ[p_] := PolynomialRemainder[Expand[p], phi, zz];
redL[p_] := Module[{pe = Expand[p]}, If[FreeQ[pe, EE], redZ[pe], Collect[pe, EE, redZ]]];
mulL[a_, b_] := redL[Expand[a b]];
numZ[p_] := N[p /. zz -> Exp[2 Pi I/NC], 20];
numL[p_, e_] := N[p /. {zz -> Exp[2 Pi I/NC], EE -> e}, 20];
wsub = Global`w -> zz^(NC/120);
PJ = Global`pkgVProj;
gd = Global`pkgGet[PJ <> "/scripts/data/e8/e8-group-data.m"];
{cart, marks, pos, irrNames, dims, cfpt, nodeChar, classNames, ages} = {"Cart", "marks", "posRoots", "irrNames", "dims", "cfpt", "nodeChar", "classNames", "ages"} /. gd;
wchZ = Map[redZ, ("wch" /. gd) /. wsub, {2}];       (* 9 irreps (irrNames order) x 9 classes (classNames order; column 1 = untwisted) *)
MZ = Map[redZ, ("Mmat" /. gd) /. wsub, {2}];        (* 8 twisted sectors x 8 nodes *)
MinvZ = Map[redZ, ("Minv" /. gd) /. wsub, {2}];
LWmat = "LW" /. gd;                                  (* du/dtau at xi, integer *)
LxZ = Map[redZ, ("Lx" /. gd) /. wsub, {2}];         (* du/dx at xi, x = root coordinates of X - xi (e8-orbits.m: sum_p w^p ACC) *)
roots = Join[pos, -pos]; cinv = Inverse[cart];
mB[c_] := c . marks;                                 (* m_beta = sum b_k n_k; e^{<beta, xi>} = zeta120^(-m_beta) *)
qxi = -marks/120;                                    (* the orbifold point in q-coordinates *)
dimOf = AssociationThread[irrNames -> dims];
twNames = classNames[[2 ;; 9]];
(* ---------------- the weight systems ---------------- *)
wrows[name_] := Global`pkgImport[PJ <> "/roots/" <> name, "Table"];
loadWeights[] := Module[{r248, r38, r147, conv, cw},
   {r248, r38, r147} = wrows /@ {"Weights248.dat", "Weights3875.dat", "Weights147250.dat"};
   conv[rows_] := (cw = rows[[All, 1 ;; 8]] . cinv;
     If[! MatrixQ[cw, IntegerQ], Print["FAIL  weight file: non-integral root coordinates"]; Abort[]];
     {Developer`ToPackedArray[cw], Developer`ToPackedArray[rows[[All, 9]]]});
   WS = conv /@ {r248, r38, r147}; WS];
psSpec = {{1, 1}, {1, 2}, {1, 3}, {1, 4}, {1, 5}, {2, 1}, {2, 2}, {3, 1}};   (* {weight system, power} for the eight power-sum variables *)
lp[ex_, ee_, mult_] := Module[{grp = GroupBy[Transpose[{ex, ee, mult}], (#[[{1, 2}]] &) -> Last, Total]},
   redL[Total[KeyValueMap[#2 zz^#1[[1]] EE^#1[[2]] &, grp]]]];
expoCheck[q_] := Module[{ok = True}, Do[If[! VectorQ[NC (WS[[i, 1]] . q), IntegerQ], ok = False], {i, 3}]; ok];
(* the eight power sums along the line X = (point q) + s V as Laurent polynomials in EE = e^s over Z[zeta_NC] *)
sumsAt[q_, vx_] := Table[With[{ws = WS[[sp[[1]]]], n = sp[[2]]}, Module[{base = NC (ws[[1]] . q), bb = ws[[1]] . vx},
     If[! VectorQ[base, IntegerQ], Print["FAIL  non-integral exponents at q = ", q]; Abort[]];
     lp[Mod[n base, NC], n bb, ws[[2]]]]], {sp, psSpec}];
(* r-th derivative (r = 1, 2) of the power sums along the direction V (x-coordinates) at the point q: sum mult (n <omega, V>)^r e^{n <omega, X>} *)
dsumsAt[q_, V_, r_] := Table[With[{ws = WS[[sp[[1]]]], n = sp[[2]]}, Module[{base = NC (ws[[1]] . q), pv = n (ws[[1]] . V)},
     If[! VectorQ[base, IntegerQ], Print["FAIL  non-integral exponents at q = ", q]; Abort[]];
     lp[Mod[n base, NC], 0 pv, ws[[2]] pv^r]]], {sp, psSpec}];
(* ---------------- the E8Char.nb formulas (verbatim from work/roots/chars/e8torus.wl, E8TrFundFormulas) ---------------- *)
E8TrFundFormulas[trp_] := {
   trp[1, 1],
   trp[1, 1] + (1/2)*(trp[1, 1]^2 - trp[1, 2]) - trp[1, 1]*trp[7, 1] + trp[8, 1],
   (1/120)*(-20*trp[7, 1]^4 + trp[7, 1]^5 - 10*trp[7, 1]^3*(-12 + trp[7, 2]) - 20*trp[7, 2]*trp[7, 3] +
      20*trp[7, 1]^2*(-12 + 3*trp[7, 2] + trp[7, 3]) + 5*trp[7, 1]*(24 - 24*trp[7, 2] + 3*trp[7, 2]^2 - 8*trp[7, 3] - 6*trp[7, 4]) +
      24*trp[7, 5]),
   (1/24)*(-12*trp[7, 1]^3 + trp[7, 1]^4 - 6*trp[7, 1]^2*(-6 + trp[7, 2]) + 4*trp[7, 1]*(-6 + 3*trp[7, 2] + 2*trp[7, 3]) +
      3*(-4*trp[7, 2] + trp[7, 2]^2 - 2*trp[7, 4])),
   (1/6)*(-6*trp[7, 1]^2 + trp[7, 1]^3 - 3*trp[7, 1]*(-2 + trp[7, 2]) + 2*trp[7, 3]),
   (1/2)*(-2*trp[7, 1] + trp[7, 1]^2 - trp[7, 2]),
   trp[7, 1],
   trp[8, 1]};
pvars = {ta1, ta2, ta3, ta4, ta5, tb1, tb2, tc1};
trpToVar[k_, n_] := Which[k == 7, {ta1, ta2, ta3, ta4, ta5}[[n]], k == 1, {tb1, tb2}[[n]], k == 8 && n == 1, tc1];
fPoly = E8TrFundFormulas[trpToVar];
gPoly = D[fPoly, {pvars}];
(* evaluate a polynomial in pvars at Laurent polynomials S (reduction after every product) *)
evalPolyLP[poly_, S_] := Module[{rules = CoefficientRules[Expand[poly], pvars], maxe, pw, res},
   If[rules === {}, Return[0]];
   maxe = Max /@ Transpose[rules[[All, 1]]];
   pw = Table[NestList[mulL[#, S[[j]]] &, 1, maxe[[j]]], {j, 8}];
   res = Total[Table[r[[2]] Fold[mulL, 1, Table[pw[[j, r[[1, j]] + 1]], {j, 8}]], {r, rules}]];
   redL[res]];
charsFromSums[S_] := evalPolyLP[#, S] & /@ fPoly;
gradFromSums[S_] := Map[evalPolyLP[#, S] &, gPoly, {2}];     (* du_i/dp_j, 8 x 8 *)
(* ---------------- exact linear algebra over Q(zeta_NC) ---------------- *)
invZ[p_] := Module[{pr = redZ[p], g, r, s}, If[pr === 0, Print["FAIL  invZ of zero"]; Abort[]];
   {g, {r, s}} = PolynomialExtendedGCD[pr, phi, zz]; redZ[r/g]];
invMatZ[M0_] := Module[{n = Length[M0], A = Map[redZ, M0, {2}], B = IdentityMatrix[Length[M0]], piv, f},
   Do[piv = SelectFirst[Range[k, n], A[[#, k]] =!= 0 &]; If[! IntegerQ[piv], Return[$Failed, Module]];
    {A[[k]], A[[piv]]} = {A[[piv]], A[[k]]}; {B[[k]], B[[piv]]} = {B[[piv]], B[[k]]};
    f = invZ[A[[k, k]]]; A[[k]] = redZ /@ (f A[[k]]); B[[k]] = redZ /@ (f B[[k]]);
    Do[If[i != k && A[[i, k]] =!= 0, f = A[[i, k]]; A[[i]] = redZ /@ (A[[i]] - f A[[k]]); B[[i]] = redZ /@ (B[[i]] - f B[[k]])], {i, n}], {k, n}];
   B];
(* ---------------- group-ring arrays Z[x]/(x^NC - 1) x E-exponents in [-OFF, OFF] (exact products of many monomial factors) ---------------- *)
OFF = 270; nE = 2 OFF + 1;
grZero[] := ConstantArray[0, {nE, NC}];
grOne[] := Module[{a = grZero[]}, a[[OFF + 1, 1]] = 1; a];
grMono[arr_, b_, k_] := RotateRight[arr, {b, Mod[k, NC]}];          (* times E^b zeta^k; no wrap in E while |degree| <= OFF *)
grRed[arr_] := Module[{zp = zz^Range[0, NC - 1]}, Table[redZ[arr[[e]] . zp], {e, nE}]];   (* reduced coefficient of E^(e - OFF - 1) *)
sRefl[beta_][x_] := x - (x . cart . beta) beta;
(* bookkeeping *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  " <> info]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
finish[] := (Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]]);
myDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
