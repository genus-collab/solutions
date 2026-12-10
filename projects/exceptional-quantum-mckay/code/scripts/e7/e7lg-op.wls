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
(* e7lg-op.wls : the E7 spectral curve at the orbifold point -- exact algebra only.
   u[i] = characters of the fundamental representations at nodes E1..E7 (133, 8645, 365750, 27664, 1539, 56, 912);
   at the orbifold point u = W(xi) = (-2, 3, -3, 0, 1, 0, 0) and du/dtau = L_W (verify-E7-group.wls S9).
   1. how lambda enters (shift of u[3], the trivalent node);  2. factorisation of P at the orbifold point;
   3. exact insertions d_c lambda on the lambda-linear components;  4. critical points and the read-off 2 d_c lambda/lambda. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
tm[] := Round[AbsoluteTime[] - T0, 0.1];
dir = pkgData <> "/";
P = Get[dir <> "e7lg/curveE7-raw.m"]; lam = \[Lambda]; mu = \[Mu];
P1 = Expand[P /. u[0] -> 1];
A = Table[Coefficient[P1, lam, j], {j, 0, 3}];
Print["[", tm[], " s] A_3 = ", Factor[A[[4]]]];
Print["  d A_2/d u[3] divided by A_3: ", Factor[D[A[[3]], u[3]]/A[[4]]], ";  d A_2/d u[k]/A_3 for k != 3: ",
  Table[Factor[D[A[[3]], u[k]]/A[[4]]], {k, {1, 2, 4, 5, 6, 7}}]];
shiftOK = Expand[D[P1, lam] + D[P1, u[3]]] === 0;
Print["  P1(lambda, u) = P1(0, u[3] -> u[3] - lambda) exactly (d_lambda P1 + d_u3 P1 = 0): ", shiftOK];
Print["  coefficient of mu^52 at lambda = 0: ", Coefficient[A[[1]], mu, 52]];

Wxi = {-2, 3, -3, 0, 1, 0, 0};
LW = {{0, 0, 0, 1, 0, 0, 0}, {0, -2, 1, -1, 0, 0, 0}, {1, 1, -2, 2, 0, 0, 0}, {0, 0, 0, 0, 4, 1, -3}, {0, 1, 0, -2, 0, 0, 0}, {0, 0, 0, 0, 1, 0, 0}, {0, 0, 0, 0, -2, 0, 1}};
secN = {"[-1]", "[4]", "[3]", "[6]", "[8]", "[8']", "[4']"};
sub0 = Thread[Table[u[i], {i, 7}] -> Wxi];
P0 = Expand[P1 /. sub0];
Print["[", tm[], " s] P at the orbifold point: degrees (lambda, mu) = ", {Exponent[P0, lam], Exponent[P0, mu]}];
fl = FactorList[P0];
Print["  factors over Q (factor, multiplicity):"];
Do[Print["    mult ", f[[2]], ":  deg_lambda ", Exponent[f[[1]], lam], ", mu-range ", {Exponent[f[[1]], mu, Min], Exponent[f[[1]], mu]}, ":  ", Short[f[[1]], 12]], {f, fl}];
Q0 = Factor[P0 /. lam -> 0];
Print["  Q at the orbifold point: ", Q0];

(* insertions *)
dP = Table[Expand[Sum[(D[P1, u[i]] /. sub0) LW[[i, c]], {i, 7}]], {c, 7}];
dPl = D[P0, lam];
lin = Select[fl, Exponent[#[[1]], lam] == 1 &];
Print["[", tm[], " s] lambda-linear components: ", Length[lin]];
comps = Table[Module[{f = lam /. First[Solve[F[[1]] == 0, lam]]}, {F, Together[f]}], {F, lin}];
wch = {{1, 1, 6, 8, 8, 6, 6, 12}, {1, 1, 6, 8, 8, -6, -6, -12}, {1, -1, 0, -4, 4, 3 Sqrt[2], -3 Sqrt[2], 0}, {1, -1, 0, -4, 4, -3 Sqrt[2], 3 Sqrt[2], 0},
   {1, 1, 6, -4, -4, 0, 0, 0}, {1, 1, -2, 0, 0, 2, 2, -4}, {1, 1, -2, 0, 0, -2, -2, 4}, {1, -1, 0, 2, -2, 0, 0, 0}};
irr = {"1", "1'", "V", "V'", "2''", "3", "3'", "4"};
Do[Module[{F = comps[[j, 1]], f = comps[[j, 2]], ins, cps},
   Print["  component ", j, ":  lambda = ", f];
   ins = Table[Factor[Together[(-dP[[c]]/dPl) /. lam -> f]], {c, 7}];
   Do[Print["      d_", secN[[c]], " lambda = ", ins[[c]]], {c, 7}];
   cps = mu /. Solve[Numerator[Together[D[f, mu]]] == 0, mu];
   Print["      ", Length[cps], " critical points"];
   Do[Module[{m0 = cp, lv, ro, match},
      lv = f /. mu -> m0;
      If[TrueQ[Simplify[lv == 0]] || ! FreeQ[lv, ComplexInfinity], Print["        mu0 = ", m0, ": value 0 or pole, skipped"],
       ro = Table[Simplify[2 (ins[[c]] /. mu -> m0)/lv], {c, 7}];
       match = Select[Range[8], Max[Abs[N[ro - wch[[#, 2 ;; 8]], 30]]] < 10^-20 &];
       Print["        mu0 = ", m0, ",  lambda0 = ", Simplify[lv], ",  read-off 2 d lambda/lambda = ", ro, ",  branch: ", If[match === {}, "none (cluster/average)", irr[[match]]]]]],
    {cp, cps}]], {j, Length[comps]}];
Print["done in ", tm[], " s"];
