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

(* e6lg-c1diag.wls  (diagnostic for the cluster contour C_1 through mu = 1)
   (a) exact: for the nine weights of the 27 with phase 1, omega, omega^2 at the orbifold point, the linear forms
       ell(omega) . d in the directions d = [-1], [4], [3], [3'], [6], [6'], d3 = [3]+[3'], d6 = [6]+[6'];
       the collision at mu^3 = 1 persists to first order along d iff these vanish.
   (b) exact to all orders along d: the three phase-1 eigenvalues stay equal to 1 along the whole line tau = t d iff
       ell(omega) . d = 0 (the eigenvalue is w^0 e^{t ell.d}); so (a) decides persistence exactly.
   (c) numerically, at tau = delta d: the order of vanishing at mu = 1 of pb = mu^3 Q^[1] and pc = Q. *)

$HistoryLength = 0;
E6DIR = pkgData <> "/e6";
data = Get[E6DIR <> "/e6-group-data.m"];
{Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
redw[e_] := PolynomialRemainder[Expand[e], w^8 - w^4 + 1, w];
refl[i_][v_] := v - (Cart . v)[[i]] UnitVector[6, i];
orbit[v0_] := FixedPoint[Union[#, Flatten[Table[refl[i] /@ #, {i, 6}], 1]] &, {v0}];
fw = Inverse[Cart]; orbs = orbit /@ fw; G1 = orbs[[1]];
dirs = {{"[-1]", UnitVector[6, 1]}, {"[4]", UnitVector[6, 2]}, {"[3]", UnitVector[6, 3]}, {"[3']", UnitVector[6, 4]}, {"[6]", UnitVector[6, 5]},
   {"[6']", UnitVector[6, 6]}, {"d3", UnitVector[6, 3] + UnitVector[6, 4]}, {"d6", UnitVector[6, 5] + UnitVector[6, 6]}};
special = Select[G1, MemberQ[{0, 8, 16}, Mod[-(# . marks), 24]] &];
Print["the nine weights with phase in {1, omega, omega^2} at the orbifold point: phases w^", Mod[-(# . marks), 24] & /@ special];
ellD[c_, d_] := redw[(Cart . c) . (Minv . d)];
Do[Print["  direction ", d[[1]], ":  ell.d for the phase-1 weights ", Table[ellD[c, d[[2]]], {c, Select[special, Mod[-(# . marks), 24] == 0 &]}],
   ";  phase-omega weights (w^8) ", Table[ellD[c, d[[2]]], {c, Select[special, Mod[-(# . marks), 24] == 8 &]}],
   ";  phase-omega^2 weights (w^16) ", Table[ellD[c, d[[2]]], {c, Select[special, Mod[-(# . marks), 24] == 16 &]}]], {d, dirs}];

(* (c) orders of vanishing at mu = 1 numerically *)
Ys = {Y1, Y2, Y3, Y4, Y5, Y6};
q1c = {1, 0, -2 Y1, 3 Y6 + 20, Y1^2 - 2 Y2 - 13 Y5, -(Y6 Y1 + 9 Y1 + Y4), 2 Y3 + 12 Y1 Y5 - 21 Y6 - 150,
   5 Y2 - 10 Y1^2 - Y4 Y1 + 24 Y5 - Y5 Y6, Y5 Y1^2 + 3 Y6 Y1 + 26 Y1 - 13 Y5^2 + Y4 - 2 Y2 Y5,
   6 Y5 Y1 - Y1^3 + 3 Y2 Y1 - 6 Y3 + 3 Y4 Y5 + 48 Y6 + 343, 4 Y5 - 4 Y1^2 - 2 Y5^2 Y1 - Y4 Y1 - 3 Y2 + 3 Y5 Y6,
   2 Y5 Y1^2 - 3 Y6 Y1 - 4 Y1 + 4 Y5^2 + 3 Y4 + Y2 Y5, Y5^3 - 6 Y1 Y5 - 3 Y4 Y5 - 3 Y1 Y2 + 6 Y3 - 48 Y6 - 343,
   13 Y1^2 - Y5^2 Y1 + 2 Y4 Y1 - Y2 - 26 Y5 - 3 Y5 Y6, 10 Y5^2 + Y2 Y5 - 24 Y1 - 5 Y4 + Y1 Y6, -2 Y3 - 12 Y1 Y5 + 21 Y6 + 150,
   Y2 + 9 Y5 + Y5 Y6, -Y5^2 + 13 Y1 + 2 Y4, -3 Y6 - 20, 2 Y5, 0, -1};
Q1sym = Sum[q1c[[k + 1]] mu^k, {k, 0, 21}];
wN = Exp[2 Pi I/24]; prec = 60; MinvN = N[Minv /. w -> wN, prec + 20];
expW[c_, tau_] := N[wN^(-(c . marks)) Exp[(Cart . c) . (MinvN . tau)], prec];
Do[Module[{tau = 10^-6 d[[2]], a, YN, pb, pc, ordAt},
   a = expW[#, tau] & /@ G1; YN = Table[Total[expW[#, tau] & /@ orbs[[i]]], {i, 6}];
   pb = Expand[mu^3 Q1sym /. Thread[Ys -> YN]]; pc = Expand[Times @@ (a - mu)];
   ordAt[p_] := Table[Abs[D[p, {mu, k}] /. mu -> 1], {k, 0, 3}];
   Print["  tau = 1e-6 ", d[[1]], ":  |pb^(k)(1)|, k = 0..3: ", N[ordAt[pb], 3], ";  |pc^(k)(1)|: ", N[ordAt[pc], 3]]], {d, dirs}];
