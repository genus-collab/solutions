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
(* e7lg-model2.wls CASE : the weighted local model of the E7 56-curve at mu = i, Lambda = L0 + l, along tau = s d.
   v = log(mu/i); weights v -> 1/2, l -> 1, s -> 1.  Every term of weight <= 9/2 is exact (KO = 4 in s, NV = 9 in v,
   degree 3 in Lambda).
   CASE = trans+2 | trans-2 : d = a e_[8] + b e_[8'] + c e_[4'] with a, b, c symbolic, and L0 = +2 | -2;
        = slice+2 | slice-2 : d = e_[4], and L0 = +2 | -2.
   Needs e7lg-taylor-KO4-NV9.mx from e7lg-prep.wls.  Exact in Q(zeta_48)[a, b, c, s, l, v], zeta_48 = w, i = w^12.
   Unlike e7lg-model.wls, the printed layers start at the LOWEST weight actually present (weight 4 at L0 = 2, but weight 3
   at L0 = -2, where only the component C6 passes through the point), and products of series are truncated in s as they
   are formed.  Saves e7lg-model2-CASE.m.
   Checks (PASS/FAIL, exit 1): the characters at s = 0 are those of the orbifold point; the tau = 0 limit of the lowest layer
   is the product of the components through the point, with nothing of lower weight; for trans+2 the weight-4 and 9/2
   layers equal those printed by e7lg-model.wls run 2. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
dir = pkgData <> "/";
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];

args = Rest[$ScriptCommandLine];
cases = {"trans+2", "trans-2", "slice+2", "slice-2"};
If[Length[args] != 1 || ! MemberQ[cases, First[args]], Print["usage: e7lg-model2.wls ", StringRiffle[cases, "|"]]; Exit[2]];
case = First[args];
{dvec, L0} = Switch[case,
   "trans+2", {{0, 0, 0, 0, a, b, c}, 2}, "trans-2", {{0, 0, 0, 0, a, b, c}, -2},
   "slice+2", {{0, 1, 0, 0, 0, 0, 0}, 2}, "slice-2", {{0, 1, 0, 0, 0, 0, 0}, -2}];
transQ = StringStartsQ[case, "trans"];

data = Get[dir <> "e7/e7-group-data.m"]; {Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
orbF = Get[dir <> "e7/e7-orbits.m"]; orbs = "orbits" /. orbF; roots = "roots" /. orbF;
Get[dir <> "e7lg/e7lg-taylor-KO4-NV9.mx"];
{KO, NV, Wxi, Staylor} = taylorData /@ {"KO", "NV", "Wxi", "Staylor"};
Print["[", tm[], " s] data loaded (KO = ", KO, ", NV = ", NV, ")"];

cyc = w^16 - w^8 + 1; red[e_] := Expand[PolynomialRemainder[Expand[e], cyc, w]];
truncS[e_] := Sum[Coefficient[e, s, j] s^j, {j, 0, KO}];
tmul[x_, y_] := red[truncS[Expand[x y]]];
toW[x_] := x /. Complex[p_, q_] :> p + q w^12;

(* the seven fundamental characters along tau = s d, as series in s to order KO (same construction as e7lg-model.wls) *)
Wdir[dv_] := Module[{lin, psum, p, P133, y576, e1, e2, e3, e4, E2, p1sq},
   lin[wt_] := (Cart . wt) . (Minv . dv);
   psum[ws_, k_] := red[Sum[w^Mod[-k (wt . marks), 48] (1 + Sum[(k s lin[wt])^j/j!, {j, 1, KO}]), {wt, ws}]];
   p = Table[psum[orbs[[6]], k], {k, 4}]; P133 = {psum[roots, 1] + 7, psum[roots, 2] + 7}; y576 = psum[orbs[[7]], 1];
   p1sq = tmul[p[[1]], p[[1]]];
   e1 = p[[1]];
   e2 = (p1sq - p[[2]])/2;
   e3 = (tmul[p1sq, p[[1]]] - 3 tmul[p[[1]], p[[2]]] + 2 p[[3]])/6;
   e4 = (tmul[p1sq, p1sq] - 6 tmul[p1sq, p[[2]]] + 3 tmul[p[[2]], p[[2]]] + 8 tmul[p[[1]], p[[3]]] - 6 p[[4]])/24;
   E2 = (tmul[P133[[1]], P133[[1]]] - P133[[2]])/2;
   red[Expand[#]] & /@ {P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}];

uu = Wdir[dvec];
Print["[", tm[], " s] characters along d built"];
check["the characters at s = 0 are those of the orbifold point " <> ToString[Wxi], Expand[(uu /. s -> 0) - Wxi] === ConstantArray[0, 7]];

ddv = Table[dd[i], {i, 7}];
mIdx = Select[Tuples[Range[0, KO], 7], Total[#] <= KO &];
del = uu - Wxi;
pw = Table[NestList[tmul[#, del[[i]]] &, 1, KO], {i, 7}];
dp = Association[Table[kv -> Fold[tmul, 1, DeleteCases[Table[pw[[i, kv[[i]] + 1]], {i, 7}], 1]], {kv, mIdx}]];
Print["[", tm[], " s] products of the increments built"];

Svals = Table[red[Total[Map[toW[#[[2]]] dp[#[[1]]] &, CoefficientRules[Staylor[[j + 1, n + 1]], ddv]]]], {j, 0, 3}, {n, 0, NV}];
Print["[", tm[], " s] S_jn along d built"];

(* P = sum_j lambda^j A_j with lambda = -Lambda = -(L0 + l) *)
Pl = Expand[Sum[(-(L0 + l))^j Sum[Svals[[j + 1, n + 1]] v^n, {n, 0, NV}], {j, 0, 3}]];
terms = CoefficientRules[Pl, {v, l, s}];
wt[e_] := e[[1]]/2 + e[[2]] + e[[3]];
wmin = Min[wt /@ terms[[All, 1]]];
part[x_] := Total[(#[[2]] Times @@ ({v, l, s}^#[[1]])) & /@ Select[terms, wt[#[[1]]] == x &]];
tau0[x_] := If[transQ, x /. {a -> 0, b -> 0, c -> 0}, x /. s -> 0];

Print[""]; Print["=== ", case, ":  d = ", dvec, ",  L0 = ", L0];
Print["  lowest weight present: ", wmin];
Do[If[x <= 9/2, Print["  weight ", x, " layer: ", InputForm[Collect[If[transQ, part[x] /. s -> 1, part[x]], {v, l}, Factor]]]], {x, {wmin, wmin + 1/2, wmin + 1}}];
Print[""];

Which[
  L0 == 2,
  check["tau = 0: nothing below weight 4", And @@ Table[Expand[tau0[part[x]]] === 0, {x, 0, 7/2, 1/2}]];
  check["tau = 0: the weight-4 layer is 256 v^4 (l - 16 v^2)(l - 144 v^2), the components C4 and C12", Expand[tau0[part[4]] - 256 v^4 (l - 16 v^2) (l - 144 v^2)] === 0],
  L0 == -2,
  check["tau = 0: nothing below weight 3", And @@ Table[Expand[tau0[part[x]]] === 0, {x, 0, 5/2, 1/2}]];
  check["tau = 0: the weight-3 layer is 1024 v^4 (l + 36 v^2), the component C6", Expand[tau0[part[3]] - 1024 v^4 (l + 36 v^2)] === 0]];

If[case == "trans+2",
  w4old = (a + b - 2*c)^2*(a + b + 2*c)^2 - 32*(a^2 + 2*a*b + b^2 + 4*c^2)*l*v^2 + (512*(5*a^2 + 10*a*b + 5*b^2 - 16*a*c - 16*b*c + 20*c^2) + 256*l^2)*v^4 - 40960*l*v^6 + 589824*v^8;
  w45old = -1146880*l*v^7 + 16515072*v^9 + v^3*(-896*(a^2 + 2*a*b + b^2 + 4*c^2)*l - 512*(3*a - b)*(a + b - 4*c)*(a + b - c)*w^12) + v^5*(14336*(5*a^2 + 10*a*b + 5*b^2 - 16*a*c - 16*b*c + 20*c^2) + 7168*l^2 + 4096*(3*a - b)*l*w^12) + v*(28*(a + b - 2*c)^2*(a + b + 2*c)^2 - 16*(3*a - b)*(a + b)*c*l*w^12);
  check["regression: the weight-4 layer equals the one printed by e7lg-model.wls run 2", Expand[(part[4] /. s -> 1) - w4old] === 0];
  check["regression: the weight-9/2 layer equals the one printed by e7lg-model.wls run 2", Expand[(part[9/2] /. s -> 1) - w45old] === 0]];

Put[<|"case" -> case, "dvec" -> dvec, "L0" -> L0, "wmin" -> wmin,
   "layers" -> Association[Table[x -> part[x], {x, wmin, 9/2, 1/2}]]|>, pkgOut <> "/e7lg-model2-" <> case <> ".m"];
Print["[", tm[], " s] wrote e7lg-model2-", case, ".m"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
