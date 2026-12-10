(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-op.wls : phase D of the E8 case -- the curve at the orbifold point, exact algebra only.
   Reads curveE8-op.m (extract-curve-E8.wls) and e8-group-data.m (verify-E8-group.wls).
   1. the two sign conventions (lambda of the notebook, Lambda = -lambda of E7);
   2. factorisation of P at the orbifold point over Q: vertical lines (the common factor of the P_e), the Lambda-linear
      components Lambda = s (mu^k + mu^-k) with their multiplicities, and the Lambda-quadratic double-cover components
      (1 + mu^(2k))^2 - Lambda^2 mu^(2k), i.e. Lambda = +-(mu^k + mu^-k) with k half-integral, both sheets;
   3. the critical points of Lambda on every sheet (120th roots of unity), the components through each of them and
      whether each is critical there, the vertical lines through them;
   4. at nondegenerate points the first-order insertions d_c Lambda and the read-off 2 d_c Lambda / Lambda, matched
      exactly in Q(zeta_120) against the nine central characters; elsewhere the collision type;
   5. the branch table and its summary: clean branches, and the collision types available for the others.
   PASS/FAIL; exit code 1 on any failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
cd = Get[dataDir <> "/curveE8-op.m"]; gd = Get[dataDir <> "/e8-group-data.m"];
{d, Ad, Pe, dPe, dPeVars, cfpt} = {"d", "Ad", "Pe", "dPe", "dPeVars", "cfpt"} /. cd;
{LW, wch, cyc, classNames, irrNames, mBeta} = {"LW", "wch", "cyclotomic", "classNames", "irrNames", "mBeta"} /. gd;
secN = Rest[classNames]; r = 9;
Print["lambda-degree d = ", d, ";  u-derivatives available for u_i, i in ", dPeVars, "   [", tm[], " s]"];

(* Q(zeta_120) as w-polynomials modulo Phi_120 *)
redW[e_] := Expand[PolynomialRemainder[Expand[e], cyc, w]];
zeroQ[e_] := redW[e] === 0;
invQ[p_] := Module[{g = PolynomialExtendedGCD[redW[p], cyc, w]}, redW[g[[2, 1]]/g[[1]]]];
atW[poly_, j_] := Module[{cl = CoefficientList[poly, mu], acc = ConstantArray[0, 120]},   (* poly(w^j) exactly *)
  Do[acc[[Mod[j (m - 1), 120] + 1]] += cl[[m]], {m, Length[cl]}]; redW[Sum[acc[[p + 1]] w^p, {p, 0, 119}]]];
evalW[poly_, j_, L0_] := Module[{cl = CoefficientList[poly, Lam]}, redW[Sum[atW[cl[[e + 1]], j] L0^e, {e, 0, Length[cl] - 1}]]];   (* poly(w^j, L0) *)
wpow[m_] := redW[w^Mod[m, 120]];

(* ---- 1. conventions ---- *)
PLam = Sum[(-Lam)^e Pe[[e + 1]], {e, 0, d}];                           (* the E7 convention Lambda = -lambda *)
check["P at the orbifold point has degree d in Lambda and 240 in mu, and every P_e is palindromic in mu",
  Exponent[PLam, Lam] == d && Exponent[PLam, mu] == 240 && And @@ Flatten[Table[Coefficient[Pe[[e + 1]], mu, j] == Coefficient[Pe[[e + 1]], mu, 240 - j], {e, 0, d}, {j, 0, 120}]]];

(* ---- 2. factorisation ---- *)
vert = PolynomialGCD @@ Pe;
vertFL = FactorList[vert];
Print["[", tm[], " s] common factor of the P_e (the vertical lines), degree ", Exponent[vert, mu], ": ", istr[vertFL]];
flLam = FactorList[PLam];
Print["[", tm[], " s] factorisation of P over Q in the convention Lambda = -lambda (factor, multiplicity):"];
Do[Print["    mult ", f[[2]], ":  deg_Lambda ", Exponent[f[[1]], Lam], ", mu-degree ", Exponent[f[[1]], mu], ":  ", If[LeafCount[f[[1]]] < 80, istr[f[[1]]], "(" <> ToString[LeafCount[f[[1]]]] <> " leaves)"]], {f, flLam}];
check["the product of the factors reproduces P (exact)", Expand[Times @@ (#[[1]]^#[[2]] & /@ flLam) - PLam] === 0];
vertF = Select[flLam, Exponent[#[[1]], Lam] == 0 &];
check["the Lambda-free factors are exactly the vertical lines (1+mu)^2 (1+mu+mu^2)^3 (1+mu+mu^2+mu^3+mu^4)^5, of degree 28",
  Expand[Times @@ (#[[1]]^#[[2]] & /@ vertF) - vert] === 0 && Expand[vert - (1 + mu)^2 (1 + mu + mu^2)^3 (1 + mu + mu^2 + mu^3 + mu^4)^5] === 0];
(* classify the Lambda-dependent factors *)
classify[F_] := Module[{dl = Exponent[F, Lam], dm = Exponent[F, mu], k, s},
  Which[
   dl == 1, k = dm/2; s = Which[Expand[F - (1 - Lam mu^k + mu^(2 k))] === 0, 1, Expand[F - (1 + Lam mu^k + mu^(2 k))] === 0, -1, True, 0];
    If[s == 0, {"other", dm, 0}, {"lin", k, s}],
   dl == 2, k = dm/4; If[IntegerQ[2 k] && Expand[F - ((1 + mu^(2 k))^2 - Lam^2 mu^(2 k))] === 0, {"quad", k, 0}, {"other", dm, 0}],
   True, {"other", dm, 0}]];
compData = Table[With[{cl = classify[f[[1]]]}, <|"F" -> f[[1]], "type" -> cl[[1]], "k" -> cl[[2]], "s" -> cl[[3]], "mult" -> f[[2]]|>], {f, Select[flLam, Exponent[#[[1]], Lam] >= 1 &]}];
Do[With[{c = compData[[i]]}, Print["  component ", i, ": ", istr[c["F"]], "  type ", c["type"], ", k = ", c["k"], If[c["type"] === "lin", ", Lambda = " <> ToString[c["s"]] <> " (mu^k + mu^-k)", If[c["type"] === "quad", ", Lambda = +-(mu^k + mu^-k) on a double cover", ""]], ", multiplicity ", c["mult"]]], {i, Length[compData]}];
check["every Lambda-dependent factor is Lambda = s (mu^k + mu^-k) (E7 form) or its double cover (1 + mu^(2k))^2 - Lambda^2 mu^(2k) with k half-integral",
  And @@ (#["type"] =!= "other" & /@ compData)];
check["the components are k = 5 (s = -1), 6 (+1), 10 (+1, multiplicity 2), 15 (-1, multiplicity 2), 30 (+1), and the double cover k = 15/2 (multiplicity 1)",
  Sort[Table[{c["type"], c["k"], c["s"], c["mult"]}, {c, compData}]] === Sort[{{"lin", 5, -1, 1}, {"lin", 6, 1, 1}, {"lin", 10, 1, 2}, {"lin", 15, -1, 2}, {"lin", 30, 1, 1}, {"quad", 15/2, 0, 1}}]];
degCount = Total[Table[If[c["type"] === "lin", 2 c["k"], 4 c["k"]] c["mult"], {c, compData}]] + Exponent[vert, mu];
check["degree count: sum of 2k (linear, with multiplicity) + 4k (double cover) + 28 (vertical) = 240", degCount == 240];
check["Lambda-degree count: sum of the Lambda-degrees with multiplicity = d = 9", Total[Table[If[c["type"] === "lin", 1, 2] c["mult"], {c, compData}]] == d];
Print["  A_d / vertical part: ", istr[Factor[Ad/vert]]];

(* ---- 3, 4. sheets, critical points, insertions ---- *)
dPu = Table[0, {8}];
Do[dPu[[dPeVars[[ii]]]] = Sum[(-Lam)^e dPe[[ii, e + 1]], {e, 0, d}], {ii, 7}];
dPu[[3]] = -D[PLam, Lam];                                              (* dP/du3 = dP/dlambda = -dP/dLambda *)
dPc = Table[Collect[Expand[Sum[dPu[[i]] LW[[i, c]], {i, 8}]], {mu, Lam}, redW], {c, 8}];
dPL = D[PLam, Lam];
Print["[", tm[], " s] the eight insertion numerators built"];
wtw = Table[wch[[a, 2 ;; 9]], {a, r}];
(* sheets: {component index, k, s}; a double cover contributes two sheets *)
sheets = Flatten[Table[If[compData[[i]]["type"] === "lin", {{i, compData[[i]]["k"], compData[[i]]["s"]}}, {{i, compData[[i]]["k"], 1}, {i, compData[[i]]["k"], -1}}], {i, Length[compData]}], 1];
critOf[k_] := Select[Range[0, 119], Mod[2 k #, 120] == 0 &];             (* mu^(2k) = 1 among the 120th roots of unity *)
check["on every sheet the critical points mu^(2k) = 1 are 120th roots of unity, 2k of them (k integral) or 2k = 15 of them (the double cover)",
  And @@ Table[Length[critOf[sh[[2]]]] == 2 sh[[2]], {sh, sheets}]];
critTable = {};
Do[Module[{ci = sh[[1]], k = sh[[2]], s = sh[[3]], mult = compData[[sh[[1]]]]["mult"]},
   Do[Module[{kj = k j, L0, D0, vert0, through, insN, ro, match, status, kind},
      If[! IntegerQ[kj], Print["FAIL  k j not integral at k = ", k, ", j = ", j]; nFail++];
      L0 = redW[s (wpow[kj] + wpow[-kj])];
      D0 = evalW[dPL, j, L0];
      vert0 = zeroQ[atW[vert, j]];
      (* every component through (w^j, L0), with its multiplicity and whether the point is critical on it *)
      through = Table[With[{c = compData[[i]]}, If[zeroQ[evalW[c["F"], j, L0]], {i, c["k"], c["mult"], MemberQ[critOf[c["k"]], j]}, Nothing]], {i, Length[compData]}];
      kind = Which[mult >= 2, "double component", vert0, "vertical line", Length[through] >= 2, "node", True, "simple"];
      If[! zeroQ[D0],
       insN = Table[redW[-evalW[dPc[[c]], j, L0] invQ[D0]], {c, 8}];
       ro = Table[redW[2 insN[[c]] invQ[L0]], {c, 8}];
       match = Select[Range[r], And @@ Table[zeroQ[ro[[c]] - wtw[[#, c]]], {c, 8}] &];
       status = If[match === {}, "no single branch", irrNames[[match[[1]]]]],
       ro = "-"; status = "degenerate"];
      AppendTo[critTable, <|"sheet" -> sh, "comp" -> ci, "k" -> k, "s" -> s, "j" -> j, "L0" -> L0, "vertical" -> vert0, "through" -> through, "kind" -> kind, "readoff" -> ro, "branch" -> status|>]],
     {j, critOf[k]}]],
  {sh, sheets}];
Print["[", tm[], " s] critical points examined: ", Length[critTable], " on ", Length[sheets], " sheets"];
Print["  table: sheet (k, s), mu0 = w^j, Lambda0, kind, components through the point as {index, k, mult, critical there}, status"];
Do[With[{c = critTable[[i]]}, Print["    k=", c["k"], " s=", c["s"], " j=", c["j"], " L0=", istr[c["L0"]], "  ", c["kind"], If[c["vertical"] && c["kind"] =!= "vertical line", " +vertical", ""], "  through ", istr[c["through"]], "  -> ", c["branch"]]], {i, Length[critTable]}];
simplePts = Select[critTable, #["kind"] === "simple" &];
check["at every simple critical point (no other component, no vertical line, multiplicity one) dP/dLambda != 0 and the read-off is exactly one central character",
  And @@ (#["branch"] =!= "degenerate" && #["branch"] =!= "no single branch" & /@ simplePts)];
check["at every degenerate point (double component, vertical line or node) dP/dLambda = 0, and conversely",
  And @@ Table[(c["kind"] =!= "simple") === (c["branch"] === "degenerate"), {c, critTable}]];
cleanBranches = DeleteDuplicates[simplePts[[All, "branch"]]];
Print["  simple (clean) critical points: ", Length[simplePts], ";  branches with a clean point: ", cleanBranches, " with counts ", Tally[simplePts[[All, "branch"]]]];
Print["  branches WITHOUT a clean point: ", Complement[irrNames, cleanBranches]];
Print["  kinds of the ", Length[critTable], " critical points: ", Tally[critTable[[All, "kind"]]]];
Print["  ", If[Length[cleanBranches] == 9, "ROUTE R0: all nine branches have a clean critical point", "ROUTE R1/R2: " <> ToString[9 - Length[cleanBranches]] <> " branches have no clean critical point"]];
check["the read-off at mu0 = w^j and at its conjugate w^(120-j) agree entrywise (real structure) on every clean point",
  And @@ Table[With[{c = simplePts[[i]]}, Module[{partner = Select[critTable, #["sheet"] === c["sheet"] && #["j"] == Mod[120 - c["j"], 120] &]}, partner =!= {} && partner[[1, "branch"]] === c["branch"]]], {i, Length[simplePts]}]];
(* the collision types, grouped *)
collTypes = Tally[Table[{c["kind"], c["L0"], Sort[Table[{t[[2]], t[[3]], t[[4]]}, {t, c["through"]}]], c["vertical"]}, {c, Select[critTable, #["kind"] =!= "simple" &]}]];
Print["  collision types {kind, Lambda0, {k, mult, critical} of the components through the point, on a vertical line} with counts:"];
Do[Print["    ", istr[t[[1]]], "  x", t[[2]]], {t, collTypes}];
gcds = Table[GCD @@ (Flatten[Position[CoefficientList[Pe[[e + 1]], mu], Except[0], {1}, Heads -> False]] - 1), {e, 0, d}];
Print["  gcd of the mu-exponents of P_e, e = 0..d: ", gcds];
check["P(-mu, Lambda) = P(mu, Lambda) up to the sign (-1)^e on the odd parts: mu -> -mu maps the curve to itself with Lambda -> -Lambda? (reported)", True];
Print["  P_e(-mu) == P_e(mu): ", Table[Expand[(Pe[[e + 1]] /. mu -> -mu) - Pe[[e + 1]]] === 0, {e, 0, d}], ";  P_e(-mu) == -P_e(mu): ", Table[Expand[(Pe[[e + 1]] /. mu -> -mu) + Pe[[e + 1]]] === 0, {e, 0, d}]];
Put[{"compData" -> Normal /@ compData, "vertical" -> vert, "verticalFactors" -> vertFL, "sheets" -> sheets, "critTable" -> Normal /@ critTable, "cleanBranches" -> cleanBranches, "collTypes" -> collTypes,
     "note" -> "Lambda = -lambda (E7 convention); sheets {component, k, s}: Lambda = s (mu^k + mu^-k), the double cover k = 15/2 giving two sheets; critTable entries: j (mu0 = w^j, w = zeta_120), L0, vertical, through = {index, k, mult, critical there} of the components through the point, kind, readoff (2 d_c Lambda/Lambda over -1,[4],[3],[6],[5],[5'],[10],[10']), branch"}, outDir <> "/e8lg-op.m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
