(* [work] location block inserted by the archive builder (4 Oct 2026; see work/README.md): Global`TCWork = the nearest folder above this file that holds TCWORK-ROOT.txt (the work/ folder), Global`TCProj = its parent (the project folder), found from $InputFileName (file read by Get) or else from the first element of $ScriptCommandLine (wolframscript -file, tc-launch.wls); the laptop paths of the original are written as Global`TCWork <> "..." and Global`TCProj <> "..." (work/REWRITES.tsv). *)
Module[{tcC, tcF, tcR = "", tcD, tcP, tcN}, tcC = Select[{If[StringQ[$InputFileName], $InputFileName, ""], If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0 && StringQ[First[$ScriptCommandLine]], First[$ScriptCommandLine], ""]}, # =!= "" &]; Do[tcD = DirectoryName[ExpandFileName[tcF]]; tcN = 0; While[tcR === "" && StringQ[tcD] && tcD =!= "" && tcN++ < 200, If[FileExistsQ[FileNameJoin[{tcD, "TCWORK-ROOT.txt"}]], tcR = tcD, tcP = ParentDirectory[tcD]; tcD = If[tcP === tcD, "", tcP]]]; If[tcR =!= "", Break[]], {tcF, tcC}]; Which[tcR =!= "", Global`TCWork = StringReplace[StringReplace[tcR, "\\" -> "/"], RegularExpression["/+$"] -> ""]; Global`TCProj = StringReplace[ParentDirectory[Global`TCWork], "\\" -> "/"], StringQ[Global`TCWork] && FileExistsQ[FileNameJoin[{Global`TCWork, "TCWORK-ROOT.txt"}]], Null, True, Print["FAIL  [work] cannot locate the work/ folder: no TCWORK-ROOT.txt in any folder above ", tcC, "; this file must lie inside the archived work/ tree"]; Exit[3]]];
(* e7lr-probe.wls : exploratory facts about the E7 curve along X = xi + t d, for the port of the continuation (no verdicts beyond sanity checks) *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
sf[x_] := ToString[N[x, 5], InputForm];
pk = (Global`TCProj <> "/scripts/data");
data = Get[pk <> "/e7/e7-group-data.m"]; {Cart, marks, Minv, Mmat, WxiD} = {"Cart", "marks", "Minv", "Mmat", "Wxi"} /. data;
orbF = Get[pk <> "/e7/e7-orbits.m"]; orbs = "orbits" /. orbF; roots = "roots" /. orbF;
Print["orbit sizes ", Length /@ orbs, ", roots ", Length[roots], ", marks ", marks, ", Wxi (group data) ", WxiD];
fx = Get[(Global`TCWork <> "/eki/data/e7lg-fix.m")];
{lamP, lamC, cN, pts} = {"lamP", "lamC", "cN", "pts"} /. fx;
Print["fixed points ", First /@ pts, "; cN = ", cN, "; lamP (root coords) ", lamP, "; lamC ", lamC];
hp = 60; wN = Exp[2 Pi I/48];
W56 = orbs[[6]]; W576 = orbs[[7]];
ph[ws_] := N[wN^(-(# . marks)) & /@ ws, hp];
uOf[t_, dd_] := Module[{ex, p, P133, y576, e1, e2, e3, e4, E2},
   ex[ws_, k_] := Total[ph[ws]^k Exp[k SetPrecision[t, hp] ((# . dd) & /@ ws)]];
   p = Table[ex[W56, k], {k, 4}]; P133 = {ex[roots, 1] + 7, ex[roots, 2] + 7}; y576 = ex[W576, 1];
   e1 = p[[1]]; e2 = (p[[1]]^2 - p[[2]])/2; e3 = (p[[1]]^3 - 3 p[[1]] p[[2]] + 2 p[[3]])/6;
   e4 = (p[[1]]^4 - 6 p[[1]]^2 p[[2]] + 3 p[[2]]^2 + 8 p[[1]] p[[3]] - 6 p[[4]])/24; E2 = (P133[[1]]^2 - P133[[2]])/2;
   {P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}];
dd0 = {1, 1, 1, 1, 1, 1, 1};
Print["u(xi) = ", Chop[N[uOf[0, dd0], 20], 10^-30], "  (expected {-2, 3, -3, 0, 1, 0, 0})"];
raw = Get[pk <> "/e7lg/curveE7-raw.m"];
PL = Expand[(raw /. u[0] -> 1) /. \[Lambda] -> -Lam /. \[Mu] -> mu]; uS = Table[u[i], {i, 7}];
cfPol = Table[CoefficientList[Coefficient[PL, Lam, j], mu], {j, 0, 3}];
Print["mu-degrees of A_0..A_3: ", Length /@ cfPol - 1, tm[]];
lowI = Table[First[Flatten[Position[cfPol[[j]], _?(# =!= 0 &), {1}, 1, Heads -> False]]] - 1, {j, 4}]; highI = Length /@ cfPol - 1;
Print["ord_0 of A_j: ", lowI, ";  deg A_j: ", highI];
Print["lowest coefficients (as polynomials in u): ", Table[cfPol[[j, lowI[[j]] + 1]], {j, 4}]];
Print["highest coefficients: ", Table[cfPol[[j, highI[[j]] + 1]], {j, 4}]];
Print["A_3 = ", Factor[Coefficient[PL, Lam, 3]]];
(* A_0 against the product over the 56 weights at t = 3/10 *)
Module[{dd = {1, 2, 1, 3, 1, 2, 1}, t = 3/10, uv, a0, prod, vals, r},
  uv = uOf[t, dd]; a0 = cfPol[[1]] /. Thread[uS -> uv];
  vals = ph[W56] Exp[SetPrecision[t, hp] ((# . dd) & /@ W56)];
  prod = CoefficientList[Expand[Times @@ (mu - vals)], mu];
  r = a0/prod; Print["A_0 / prod(mu - e^<omega,X>) coefficientwise: min ", sf[Min[Abs[r]]], ", max ", sf[Max[Abs[r]]], ", first ", N[r[[1]], 10]]];
(* the discriminant at t0 *)
discCoef[cfs_] := Module[{a = cfs[[4]], b = cfs[[3]], c = cfs[[2]], d = cfs[[1]], cv},
   cv[x_, y_] := PadRight[ListConvolve[x, y, {1, -1}, 0], 230];
   18 cv[cv[a, b], cv[c, d]] - 4 cv[cv[b, b], cv[b, d]] + cv[cv[b, b], cv[c, c]] - 4 cv[cv[a, c], cv[c, c]] - 27 cv[cv[a, a], cv[d, d]]];
Do[Module[{dd = {1, 1, 1, 1, 1, 1, 1}, uv, cfs, dl, low, rts, nz, pairs},
   uv = uOf[t0, dd]; cfs = Table[N[cfPol[[j]] /. Thread[uS -> uv], hp], {j, 4}];
   dl = discCoef[cfs]; dl = Chop[dl, 10^-(hp - 15)];
   low = First[Flatten[Position[dl, _?(# != 0 &), {1}, 1, Heads -> False]]]; dl = Drop[dl, low - 1];
   While[Last[dl] == 0, dl = Most[dl]];
   Print["t0 = ", N[t0], ": discriminant degree ", Length[dl] - 1, " after removing mu^", low - 1, tm[]];
   rts = mu /. NSolve[Fold[#1 mu + #2 &, 0, Reverse[dl]] == 0, mu, WorkingPrecision -> 50];
   Print["  ", Length[rts], " roots", tm[]];
   pairs = Table[Count[Abs[rts - r], x_ /; x < 10^-10] - 1, {r, rts}];
   Print["  multiplicity census (number of other roots within 1e-10): ", Tally[pairs]];
   Print["  |mu| of the roots: min ", sf[Min[Abs[rts]]], ", max ", sf[Max[Abs[rts]]]];
   Print["  roots within 1e-10 of each other, grouped (|mu|, arg mu in degrees): ", Take[Union[Table[If[pairs[[i]] > 0, {Round[Abs[rts[[i]]], 10^-6], Round[180 Arg[rts[[i]]]/Pi, 10^-3], pairs[[i]] + 1}, Nothing], {i, Length[rts]}]], UpTo[80]]]],
  {t0, {10^-3, 10^-1}}];
(* candidate directions: the exponents <lambda_p, d> (root coordinates . Dynkin labels) *)
Do[Module[{ex = Join[lamP . dd, {lamC . dd}]}, Print["dd = ", dd, ": <lambda_p, d> = ", ex, ", distinct: ", DuplicateFreeQ[ex], ", sorted gaps ", Differences[Sort[ex]]]],
  {dd, {{1, 1, 1, 1, 1, 1, 1}, {1, 1, 1, 2, 3, 4, 5}, {1, 2, 1, 1, 1, 2, 3}, {1, 1, 1, 2, 3, 4, 1}, {2, 1, 1, 1, 2, 3, 4}, {1, 1, 2, 3, 1, 1, 2}}}];
Print["done", tm[]];
