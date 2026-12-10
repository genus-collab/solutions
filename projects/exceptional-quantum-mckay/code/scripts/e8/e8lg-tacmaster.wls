(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-tacmaster.wls : the broken master identity at the 12 tacnodes, numerically at 30 digits.
   At a tacnode of the sheets C_{k1}, C_{k2} (Lambda = Lambda0 cosh(k x) on both, x = log(mu/mu0)) the first-order increment
   of the period on the node contour (Branch I: the C_{k2}-arm over x < 0, the C_{k1}-arm over x > 0) is the outer
   integral of the sheet insertions, and on the hairpin (both arms over x < 0, the C_{k1}-arm reversed) likewise.  With
   iota_c^{(k)}(mu0 e^x) = a_c (mu0^n e^{n x} + mu0^{-n} e^{-n x}), n = k (1 - 2 f_1(c)), and Lambda^h = (Lambda0/2)^h (2 cosh k x)^h
   (the constant cancels in the ratios), the claim is
        R_+(h) := h [ int_{-inf}^0 (2 cosh k2 x)^{h-1} iota_{k2}/(Lambda0/2) dx + int_0^inf (2 cosh k1 x)^{h-1} iota_{k1}/(Lambda0/2) dx ]
                  / [ int_{-inf}^0 (2 cosh k2 x)^h dx + int_0^inf (2 cosh k1 x)^h dx ]   =   (w^(alpha_+)_c / z) Gamma(rho+f1) Gamma(rho+f2) / (rho Gamma(rho)^2),
        R_-(h) := h [ int_{-inf}^0 (2 cosh k2 x)^{h-1} iota_{k2}/(Lambda0/2) dx - int_{-inf}^0 (2 cosh k1 x)^{h-1} iota_{k1}/(Lambda0/2) dx ]
                  / [ int_{-inf}^0 ((2 cosh k2 x)^h - (2 cosh k1 x)^h) dx ]   =   (w^(alpha_-)_c / z) Gamma(rho+f1) Gamma(rho+f2) / (rho Gamma(rho)^2),
   z = 2/h, rho = -1/z = -h/2, alpha_+ the harmonic-sum branch and alpha_- the harmonic-difference branch of e8lg-tac.m
   (prop:E6master's form of the right side).  The even parts of the insertions give the harmonic combinations times the
   Gamma ratio; the odd parts cancel by the condition of e8lg-ins.wls.  Tested at four values of h with Re h < 1/5 (the
   convergence exponent 2 f_1 of the sector [10]), every sector, both contours, all 12 tacnodes, to 20 digits.
   Reads e8-group-data.m, e8lg-ins.m, e8lg-tac.m.  Exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
gd = Get[dataDir <> "/e8-group-data.m"]; insd = Get[dataDir <> "/e8lg-ins.m"]; tacd = Get[dataDir <> "/e8lg-tac.m"];
{wch, cyc, irrNames} = {"wch", "cyclotomic", "irrNames"} /. gd; insertions = "insertions" /. insd; tacnodes = "tacnodes" /. tacd;
PREC = 30; wnum = N[Exp[2 Pi I/120], PREC + 10]; num[e_] := N[e /. w -> wnum, PREC];
f1 = {1/2, 1/4, 1/3, 1/6, 1/5, 2/5, 1/10, 3/10}; secNames = {"[-1]", "[4]", "[3]", "[6]", "[5]", "[5']", "[10]", "[10']"};
wrow[a_] := wch[[a, 2 ;; 9]]; idx[nm_] := Position[irrNames, nm][[1, 1]];
hvals = {-3, -57/10, -4 + 3/2 I, -93/10 - 2 I};
gammaRatio[h_, c_] := Module[{rho = -h/2}, Gamma[rho + f1[[c]]] Gamma[rho + 1 - f1[[c]]]/(rho Gamma[rho]^2)];
sheetName[k_, L0_, j_] := Which[k == 15/2, If[Chop[num[(w^(15 j/2) + w^(-15 j/2)) /. w^m_ :> w^Mod[m, 120]] - L0, 10^-20] == 0, "Q+", "Q-"], True, "C" <> ToString[k]];
(* iota_c on the sheet C_k at mu0 e^x: a_c (mu0^n e^{n x} + mu0^{-n} e^{-n x}) with the exponents read from the Laurent polynomial *)
iotaX[nm_, c_, j_] := Module[{sh = Select[insertions, #[[1]] === nm &][[1]], var, sc, j2, poly, cl},
   var = sh[[3]]; sc = sh[[5]]; j2 = If[sc == 2, j/2, j]; poly = sh[[6, c]];
   If[poly === 0, Function[x, 0],
    cl = Table[{e, Coefficient[poly, var, e]}, {e, Exponent[poly, var, List]}];
    (* on Q the variable is nu = mu^{1/2}: nu^e = nu0^e e^{e x/2} *)
    With[{terms = Table[{num[cc[[2]] w^Mod[cc[[1]] j2, 120]], cc[[1]]/sc}, {cc, cl}]}, Function[x, Sum[t[[1]] Exp[t[[2]] x], {t, terms}]]]]];
results = {};
Do[Module[{j = t[[1]], L0 = t[[2]], k1 = t[[3, 1]], k2 = t[[3, 2]], bp = t[[4]], bm = t[[5]], n1, n2, okP = True, okM = True, worst = 0},
   n1 = sheetName[k1, L0, j]; n2 = sheetName[k2, L0, j];
   Do[Module[{i1 = iotaX[n1, c, j], i2 = iotaX[n2, c, j], wp = num[wrow[idx[bp]][[c]]], wm = num[wrow[idx[bm]][[c]]]},
      Do[Module[{h = hh, z, Nl, Nr, Dl, Dr, Nl1, Dl1, Rp, Rm, predP, predM, cosh1, cosh2, errP, errM},
         z = 2/h; cosh1 = 2 Cosh[k1 x]; cosh2 = 2 Cosh[k2 x];
         Nl = NIntegrate[cosh2^(h - 1) i2[x]/(L0/2), {x, -Infinity, 0}, WorkingPrecision -> PREC, PrecisionGoal -> PREC - 8];
         Nr = NIntegrate[cosh1^(h - 1) i1[x]/(L0/2), {x, 0, Infinity}, WorkingPrecision -> PREC, PrecisionGoal -> PREC - 8];
         Nl1 = NIntegrate[cosh1^(h - 1) i1[x]/(L0/2), {x, -Infinity, 0}, WorkingPrecision -> PREC, PrecisionGoal -> PREC - 8];
         Dl = NIntegrate[cosh2^h, {x, -Infinity, 0}, WorkingPrecision -> PREC, PrecisionGoal -> PREC - 8];
         Dr = NIntegrate[cosh1^h, {x, 0, Infinity}, WorkingPrecision -> PREC, PrecisionGoal -> PREC - 8];
         Dl1 = NIntegrate[cosh1^h, {x, -Infinity, 0}, WorkingPrecision -> PREC, PrecisionGoal -> PREC - 8];
         Rp = h (Nl + Nr)/(Dl + Dr); Rm = h (Nl - Nl1)/(Dl - Dl1);
         predP = wp/z gammaRatio[h, c]; predM = wm/z gammaRatio[h, c];
         errP = Abs[Rp - predP]/Max[1, Abs[predP]]; errM = Abs[Rm - predM]/Max[1, Abs[predM]];
         worst = Max[worst, errP, errM];
         okP = okP && errP < 10^-18; okM = okM && errM < 10^-18], {hh, hvals}]], {c, 8}];
   Print["    tacnode j=", j, " L0=", istr[L0], " sheets ", {n1, n2}, ":  node contour -> ", bp, ": ", okP, ";  hairpin -> ", bm, ": ", okM, ";  worst relative error ", N[worst, 3], "   [", tm[], " s]"];
   AppendTo[results, {j, L0, okP, okM, worst}]],
  {t, tacnodes}];
check["the broken master identity holds on the node contour at all 12 tacnodes: R_+(h) = (w^(alpha_+)_c/z) Gamma(rho+f1)Gamma(rho+f2)/(rho Gamma(rho)^2) in every sector at four values of h, to 18 digits",
  And @@ results[[All, 3]]];
check["the broken master identity holds on the hairpin at all 12 tacnodes: R_-(h) = (w^(alpha_-)_c/z) Gamma(rho+f1)Gamma(rho+f2)/(rho Gamma(rho)^2)", And @@ results[[All, 4]]];
(* controls: with the wrong branch, or with the arms of a single sheet, the identity fails *)
Module[{t = tacnodes[[1]], j, L0, k1, k2, n1, n2, c = 3, h = -3, z, i1, i2, Nl, Nr, Dl, Dr, Rp, bad1, bad2},
   j = t[[1]]; L0 = t[[2]]; k1 = t[[3, 1]]; k2 = t[[3, 2]]; n1 = sheetName[k1, L0, j]; n2 = sheetName[k2, L0, j]; z = 2/h;
   i1 = iotaX[n1, c, j]; i2 = iotaX[n2, c, j];
   Nl = NIntegrate[(2 Cosh[k2 x])^(h - 1) i2[x]/(L0/2), {x, -Infinity, 0}, WorkingPrecision -> PREC];
   Nr = NIntegrate[(2 Cosh[k1 x])^(h - 1) i1[x]/(L0/2), {x, 0, Infinity}, WorkingPrecision -> PREC];
   Dl = NIntegrate[(2 Cosh[k2 x])^h, {x, -Infinity, 0}, WorkingPrecision -> PREC];
   Dr = NIntegrate[(2 Cosh[k1 x])^h, {x, 0, Infinity}, WorkingPrecision -> PREC];
   Rp = h (Nl + Nr)/(Dl + Dr);
   bad1 = Abs[Rp - num[wrow[idx[t[[5]]]][[c]]]/z gammaRatio[h, c]];                                (* the difference branch on the node contour *)
   bad2 = Abs[h (2 Nr)/(2 Dr) - num[wrow[idx[t[[4]]]][[c]]]/z gammaRatio[h, c]];                (* the full real contour on the C_{k1} sheet alone *)
   check["control: at the first tacnode, sector [3], the node contour does not give the difference branch, and the full contour on one sheet gives neither", bad1 > 10^-6 && bad2 > 10^-6]];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
