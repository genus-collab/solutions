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
(* e7lg-inner.wls : the inner model of the E7 56-curve at mu = i, exact in Lambda.
   tau = s d, d = a e_[8] + b e_[8'] + c e_[4'] (a, b, c symbolic), v = log(mu/i).  P(Lambda, i e^v; s d) is expanded in (v, s)
   with Lambda kept exact (P is cubic in Lambda); every monomial v^n s^q with n <= 9, q <= 4 is exact (e7lg-taylor-KO4-NV9.mx).
   Prints the support (Newton diagram) in (n, q) for n + q <= 6, and the coefficients of total degree 4 and 5, factored.
   Checks (PASS/FAIL, exit 1): characters at s = 0; the tau = 0 coefficient of v^4 is 64 (2 - Lambda)^2 (2 + Lambda);
   nothing of total degree < 4; re-expanding at Lambda = -2 + l and 2 + l reproduces the layers saved by e7lg-model2.wls.
   Saves e7lg-inner-trans.m. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
dir = pkgData <> "/";
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];

dvec = {0, 0, 0, 0, a, b, c};
data = Get[dir <> "e7/e7-group-data.m"]; {Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
orbF = Get[dir <> "e7/e7-orbits.m"]; orbs = "orbits" /. orbF; roots = "roots" /. orbF;
Get[dir <> "e7lg/e7lg-taylor-KO4-NV9.mx"];
{KO, NV, Wxi, Staylor} = taylorData /@ {"KO", "NV", "Wxi", "Staylor"};

cyc = w^16 - w^8 + 1; red[e_] := Expand[PolynomialRemainder[Expand[e], cyc, w]];
truncS[e_] := Sum[Coefficient[e, s, j] s^j, {j, 0, KO}];
tmul[x_, y_] := red[truncS[Expand[x y]]];
toW[x_] := x /. Complex[p_, q_] :> p + q w^12;
Wdir[dv_] := Module[{lin, psum, p, P133, y576, e1, e2, e3, e4, E2, p1sq},
   lin[wt_] := (Cart . wt) . (Minv . dv);
   psum[ws_, k_] := red[Sum[w^Mod[-k (wt . marks), 48] (1 + Sum[(k s lin[wt])^j/j!, {j, 1, KO}]), {wt, ws}]];
   p = Table[psum[orbs[[6]], k], {k, 4}]; P133 = {psum[roots, 1] + 7, psum[roots, 2] + 7}; y576 = psum[orbs[[7]], 1];
   p1sq = tmul[p[[1]], p[[1]]];
   e1 = p[[1]]; e2 = (p1sq - p[[2]])/2;
   e3 = (tmul[p1sq, p[[1]]] - 3 tmul[p[[1]], p[[2]]] + 2 p[[3]])/6;
   e4 = (tmul[p1sq, p1sq] - 6 tmul[p1sq, p[[2]]] + 3 tmul[p[[2]], p[[2]]] + 8 tmul[p[[1]], p[[3]]] - 6 p[[4]])/24;
   E2 = (tmul[P133[[1]], P133[[1]]] - P133[[2]])/2;
   red[Expand[#]] & /@ {P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}];

uu = Wdir[dvec];
check["the characters at s = 0 are those of the orbifold point", Expand[(uu /. s -> 0) - Wxi] === ConstantArray[0, 7]];
ddv = Table[dd[i], {i, 7}];
mIdx = Select[Tuples[Range[0, KO], 7], Total[#] <= KO &];
del = uu - Wxi;
pw = Table[NestList[tmul[#, del[[i]]] &, 1, KO], {i, 7}];
dp = Association[Table[kv -> Fold[tmul, 1, DeleteCases[Table[pw[[i, kv[[i]] + 1]], {i, 7}], 1]], {kv, mIdx}]];
Svals = Table[red[Total[Map[toW[#[[2]]] dp[#[[1]]] &, CoefficientRules[Staylor[[j + 1, n + 1]], ddv]]]], {j, 0, 3}, {n, 0, NV}];
Print["[", tm[], " s] S_jn along d built"];

(* P = sum_j lambda^j A_j with lambda = -Lam *)
coef[n_, q_] := red[Sum[(-Lam)^j Coefficient[Svals[[j + 1, n + 1]], s, q], {j, 0, 3}]];
supp = Select[Flatten[Table[{n, q}, {n, 0, NV}, {q, 0, KO}], 1], coef @@ # =!= 0 &];
Print["support in (n, q) with n + q <= 6: ", Select[supp, Total[#] <= 6 &]];
check["nothing of total degree < 4 in (v, s)", Select[supp, Total[#] < 4 &] === {}];
check["tau = 0: the coefficient of v^4 is 64 (2 - Lambda)^2 (2 + Lambda)", Expand[coef[4, 0] - 64 (2 - Lam)^2 (2 + Lam)] === 0];

gauss[x_] := If[FreeQ[x /. w^12 -> I, w], Factor[x /. w^12 -> I, GaussianIntegers -> True], x];
Print[""]; Print["=== total degree 4 (the inner model), coefficients of v^n s^q:"];
Do[If[Total[nq] == 4, Print["  v^", nq[[1]], " s^", nq[[2]], ":  ", InputForm[gauss[coef @@ nq]]]], {nq, supp}];
Print["=== total degree 5, coefficients of v^n s^q:"];
Do[If[Total[nq] == 5, Print["  v^", nq[[1]], " s^", nq[[2]], ":  ", InputForm[gauss[coef @@ nq]]]], {nq, supp}];

(* the inner model along the three transverse axes, t = v/s *)
inner = Sum[If[Total[nq] == 4, coef @@ nq t^nq[[1]], 0], {nq, supp}];
Print[""]; Print["=== the inner polynomial P_in/s^4 in t = v/s, along single axes (exact in Lambda):"];
Do[Print["  ", ax[[1]], ":  ", InputForm[gauss[inner /. ax[[2]]]]],
  {ax, {{"[8]  (a=1,b=c=0)", {a -> 1, b -> 0, c -> 0}}, {"[8'] (b=1,a=c=0)", {a -> 0, b -> 1, c -> 0}}, {"[4'] (c=1,a=b=0)", {a -> 0, b -> 0, c -> 1}}}}];

(* cross-check against the weighted layers saved by e7lg-model2.wls *)
Do[Module[{L0 = cs[[1]], saved = Get[dir <> "e7lg/e7lg-model2-" <> cs[[2]] <> ".m"], Pl, terms, wt, part},
   Pl = Expand[Sum[If[Total[nq] <= 9, coef @@ nq v^nq[[1]] s^nq[[2]], 0], {nq, supp}] /. Lam -> L0 + l];
   terms = CoefficientRules[Pl, {v, l, s}];
   wt[e_] := e[[1]]/2 + e[[2]] + e[[3]];
   part[x_] := Total[(#[[2]] Times @@ ({v, l, s}^#[[1]])) & /@ Select[terms, wt[#[[1]]] == x &]];
   check["re-expansion at Lambda = " <> ToString[L0] <> " + l reproduces the saved layers of weight " <> ToString[saved["wmin"]] <> " to 9/2",
    And @@ Table[Expand[part[x] - saved["layers"][x]] === 0, {x, saved["wmin"], 9/2, 1/2}]]],
  {cs, {{-2, "trans-2"}, {2, "trans+2"}}}];

Put[<|"dvec" -> dvec, "support" -> supp, "coef" -> Association[Table[nq -> coef @@ nq, {nq, supp}]]|>, pkgOut <> "/e7lg-inner-trans.m"];   (* regenerated into out/; the shipped copy is data/e7lg/e7lg-inner-trans.m *)
Print["[", tm[], " s] wrote e7lg-inner-trans.m"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
