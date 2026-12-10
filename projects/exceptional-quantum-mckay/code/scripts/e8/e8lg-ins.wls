(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-ins.wls : the first-order insertions of the E8 curve on its simple components, globally and exactly.
   On a simple component C_k (Lambda = s_k (mu^k + mu^-k); the two sheets of Q with mu = nu^2, Lambda = s (nu^15 + nu^-15))
   the insertion of the sector c is iota_c := -(d_c P / d_Lambda P)|_{C_k}, d_c = sum_i LW_ic d_{u_i}.  Expected, as in
   lem:E6OP: iota_c is a Laurent polynomial in mu whose only monomials are mu^{+-n_c}, n_c = k (1 - 2 f_1(c)) (f_1 the
   first age fraction), identically zero when n_c is not an integer.  Then, at each tacnode of two simple sheets
   (e8lg-tac.m), the ODD-PART CONDITION needed for the broken contours (Branch I through the node: C_{k2}-arm to
   C_{k1}-arm; the hairpin over the branch point: both arms on one side): with iota_c(x) = E cosh(n x) + Od sinh(n x)
   along mu = mu0 e^x, the half-line Laplace integrals of the two arms combine into Gamma ratios iff
        Od_{k1}(c)/k1 = Od_{k2}(c)/k2   for every sector c,   i.e.  iota'_{k1}(0)/k1^2 = iota'_{k2}(0)/k2^2 .
   Both are verified exactly over Q(zeta_120).  Controls: the read-offs iota_c(mu0) (2/Lambda0) reproduce the D' read-offs
   at the clean points and the tacnodes (numerically, 15 digits); a wrong sign convention fails them.
   Reads e8-group-data.m, curveE8-op.m, e8lg-op.m, e8lg-coll.m, e8lg-tac.m.  Writes e8lg-ins.m.  Exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"]; od = Get[dataDir <> "/e8lg-op.m"];
cl = Get[dataDir <> "/e8lg-coll.m"]; tacd = Get[dataDir <> "/e8lg-tac.m"];
{LW, wch, cyc, irrNames, classNames} = {"LW", "wch", "cyclotomic", "irrNames", "classNames"} /. gd;
{Pe0, dPe0, dPeVars0, d} = {"Pe", "dPe", "dPeVars", "d"} /. cd0;
{compData, critTable} = {"compData", "critTable"} /. od; res = "res" /. cl; tacnodes = "tacnodes" /. tacd;
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
(* value of a LAURENT polynomial in var at var = w^j (or w^{j} for nu), reduced in Q(zeta_120): substitute, fold the
   exponents modulo 120 (w^120 = 1), reduce modulo the cyclotomic polynomial *)
atW[poly_, var_, j_] := redW[Expand[poly /. var -> w^j] /. w^m_ :> w^Mod[m, 120]];
check["atW handles negative powers: (mu^-3 + mu^3) at mu = w^10 equals w^30 + w^90 reduced", atW[mu^-3 + mu^3, mu, 10] === redW[w^30 + w^90]];
f1 = {1/2, 1/4, 1/3, 1/6, 1/5, 2/5, 1/10, 3/10};                            (* first age fractions of [-1],[4],[3],[6],[5],[5'],[10],[10'] *)
secNames = {"[-1]", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"};
PLam0 = Sum[(-Lam)^e Pe0[[e + 1]], {e, 0, d}];
Du = Table[If[i == 3, -D[PLam0, Lam], Module[{ii = Position[dPeVars0, i][[1, 1]]}, Sum[(-Lam)^e dPe0[[ii, e + 1]], {e, 0, d}]]], {i, 8}];
dcP = Table[Sum[LW[[i, c]] Du[[i]], {i, 8}], {c, 8}];                      (* d_{tau_c} P at tau = 0, polynomials in (mu, Lambda) *)
dLP = D[PLam0, Lam];
(* the simple sheets: {name, k, variable, sheet substitution (Lambda as a Laurent polynomial in the variable), exponent scale}
   exponent scale = the exponent in the variable of the monomial with mu-exponent n: 1 for mu, 2 for nu *)
sheets = Join[Table[{"C" <> ToString["k" /. cd], "k" /. cd, mu, ("s" /. cd) (mu^("k" /. cd) + mu^(-("k" /. cd))), 1}, {cd, Select[compData, ("type" /. #) === "lin" && ("mult" /. #) == 1 &]}],
   {{"Q+", 15/2, nu, nu^15 + nu^-15, 2}, {"Q-", 15/2, nu, -(nu^15 + nu^-15), 2}}];
Print[Length[sheets], " simple sheets: ", sheets[[All, 1]]];
NB = 80;                                                                    (* extra power to clear the negative exponents of the Laurent quotient *)
laurentQuotient[numL_, denL_, var_] := Module[{N0, nP, dP, q, r},
   N0 = -Min[0, Exponent[numL, var, Min], Exponent[denL, var, Min]] + 5;
   nP = Expand[var^(N0 + NB) numL]; dP = Expand[var^N0 denL];
   q = PolynomialQuotient[nP, dP, var]; r = PolynomialRemainder[nP, dP, var];
   {Expand[q var^(-NB)], r}];
insOut = {};
Do[Module[{nm = sh[[1]], k = sh[[2]], var = sh[[3]], sub = sh[[4]], sc = sh[[5]], subP, den, ins = {}, structOK = True, laurOK = True},
   subP[expr_] := Expand[(expr /. Lam -> sub) /. mu -> var^sc];
   den = subP[dLP];
   check[nm <> ": d_Lambda P restricted to the sheet is not identically zero", den =!= 0];
   Do[Module[{num = subP[dcP[[c]]], qr, iota, exps, nc},
      qr = laurentQuotient[-num, den, var];
      laurOK = laurOK && qr[[2]] === 0;
      iota = qr[[1]]; nc = sc k (1 - 2 f1[[c]]);                              (* the expected exponent in the variable *)
      exps = If[iota === 0, {}, Exponent[iota, var, List]];
      structOK = structOK && If[IntegerQ[nc], SubsetQ[{nc, -nc}, exps], iota === 0];
      AppendTo[ins, {c, iota, exps, nc}]], {c, 8}];
   check[nm <> ": every insertion is a Laurent polynomial (exact division, zero remainder)", laurOK];
   check[nm <> ": the only monomials of iota_c are the variable to the powers +-" <> ToString[sc] <> " k (1 - 2 f_1(c)), and iota_c = 0 when that is not an integer", structOK];
   Do[Print["    ", nm, " ", secNames[[e[[1]]]], ": exponents ", e[[3]], " (expected +-", e[[4]], "):  ", istr[e[[2]]]], {e, ins}];
   AppendTo[insOut, {nm, k, var, sub, sc, ins[[All, 2]]}]], {sh, sheets}];
Print["[", tm[], " s] insertions computed"];
(* the read-off check against D': at every entry of e8lg-coll.m on a simple sheet, iota_c(mu0) 2/Lambda0 = the read-off vector *)
readoffOK = True; nChecked = 0;
Do[Module[{j = "j" /. e, L0 = "L0" /. e, k = "k" /. e, s = "s" /. e, ro = "readoff" /. e, nm, sh, vals, j2},
   nm = Which[k == 15/2, If[s == 1, "Q+", "Q-"], True, "C" <> ToString[k]];
   sh = Select[insOut, #[[1]] === nm &];
   If[sh =!= {} && ListQ[ro] && ! MemberQ[{10, 15}, k],
    sh = sh[[1]]; j2 = If[sh[[5]] == 2, j/2, j];                              (* mu0 = w^j; nu0 = w^{j/2} (j is even on Q) *)
    If[IntegerQ[j2],
     vals = Table[N[atW[sh[[6, c]] /. sh[[3]] -> mu, mu, j2] /. w -> Exp[2 Pi I/120], 30] 2/L0, {c, 8}];
     nChecked++;
     If[! VectorQ[vals, NumberQ] || ! TrueQ[Max[Abs[vals - ro]] < 10^-10], readoffOK = False; Print["    read-off mismatch at j=", j, " L0=", L0, " ", nm, ": ", N[vals, 8], " vs ", N[ro, 8]]]]]],
  {e, res}];
Print["  read-offs compared at ", nChecked, " (point, simple sheet) entries of D'"];
check["control: iota_c(mu0) 2/Lambda0 reproduces every D' read-off on the simple sheets (the sign and normalisation conventions agree)", readoffOK && nChecked > 100];
(* the odd-part condition at the 12 tacnodes *)
oddOK = {};
Do[Module[{j = t[[1]], L0 = t[[2]], ks = t[[3]], shs, der, ok},
   shs = Table[Module[{cands = Select[insOut, #[[2]] == kk &], pick},
       (* on Q pick the sheet through (mu0, L0) *)
       pick = Select[cands, Module[{v = #[[4]] /. #[[3]] -> w^If[#[[5]] == 2, j/2, j]}, redW[v - L0] === 0] &];
       pick[[1]]], {kk, ks}];
   (* iota'(0) in the mu-local coordinate x: (mu d/dmu) iota at mu0, or (1/2)(nu d/dnu) iota at nu0 on Q *)
   der = Table[Table[atW[Expand[sh[[3]] D[sh[[6, c]], sh[[3]]]]/sh[[5]], sh[[3]], If[sh[[5]] == 2, j/2, j]], {c, 8}], {sh, shs}];
   ok = And @@ Table[redW[der[[1, c]]/ks[[1]]^2 - der[[2, c]]/ks[[2]]^2] === 0, {c, 8}];
   AppendTo[oddOK, {j, L0, ks, ok}];
   Print["    tacnode j=", j, " L0=", istr[L0], " k=", istr[ks], ":  iota'_{k1}(0)/k1^2 = iota'_{k2}(0)/k2^2 in all eight sectors: ", ok,
     ";  nonzero derivatives on the two sheets: ", Count[der[[1]], x_ /; x =!= 0], ", ", Count[der[[2]], x_ /; x =!= 0]]],
  {t, tacnodes}];
check["the odd-part condition iota'_{k1}(0)/k1^2 = iota'_{k2}(0)/k2^2 holds in every sector at all 12 tacnodes", And @@ oddOK[[All, 4]]];
check["the condition is non-vacuous: at every tacnode some insertion has a nonzero derivative on some sheet",
  And @@ Table[Module[{j = t[[1]], ks = t[[3]], shs, der},
     shs = Table[Select[insOut, #[[2]] == kk && (Module[{v = #[[4]] /. #[[3]] -> w^If[#[[5]] == 2, j/2, j]}, redW[v - t[[2]]] === 0]) &][[1]], {kk, ks}];
     der = Table[Table[atW[Expand[sh[[3]] D[sh[[6, c]], sh[[3]]]]/sh[[5]], sh[[3]], If[sh[[5]] == 2, j/2, j]], {c, 8}], {sh, shs}];
     AnyTrue[Flatten[der], # =!= 0 &]], {t, tacnodes}]];
Put[{"insertions" -> insOut, "note" -> "entries {sheet name, k, variable, Lambda on the sheet, exponent scale, {iota_c for the eight sectors}}; iota_c = -(d_c P / d_Lambda P) on the sheet, Laurent polynomials", "oddOK" -> oddOK},
  outDir <> "/e8lg-ins.m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
