(* e7lr-corner-lib.wl -- agent a1: the eight corners of E7 at large radius and the exact fixed-point maps for their critical values.
   The maps are the base system of lem:E6Ilevi(b) (E7 form, data/e7-levi.m) together with the double-root condition of the corner arm in the
   chart of the corner (e7lr-charts.wls), written in NORMALISED unknowns of order 1, so that they run unchanged
     (num) on high-precision numbers at X = X(t) (the exact fibre, full R_i), and
     (ser) on truncated power series (SeriesData in s) under the path grading Q_k -> s^{2 d_k} qh[k] (k != 3), Q_3 -> s^2 rh^2, r -> s rh,
           with symbolic qh[k], rh: the coefficient of s^m is the part of weighted degree m (delta = s^2 along the path).
   Isolated corner p (scale weight varpi_p, M_p = Q^{varpi_p - omega_3}): unknowns base = (a1, a2, b3, b2, b1, g) and nu := (1/w3)/M_p (plus the
   auxiliary unknowns of the chart); lambda = Lambda/kappa_p = M_p lambda_C = M_p (sigma_3 - R_3) - 1/nu.
   Node corners C-+ (w3 = r om, om -> +-1): unknowns base, w2, w4, w7, om; lambda = lambda_C = sigma_3 - r om - R_3.
   base order: i = 1, 2, 4, 5, 6, 7 <-> (aS[1], aS[2], bS[3], bS[2], bS[1], gS). *)

lev = Global`pkgGet[a1Dir <> "/data/e7-levi.m"];
g7 = grp["E7"];
fwE = g7["fw"]; CartE = g7["Cart"]; ddE = g7["dd"]; marksE = g7["marks"];
al[k_] := UnitVector[7, k];
baseIdx = {1, 2, 4, 5, 6, 7};
baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};
Rpoly = Table[Expand[lev["R"][[i]] /. W3 -> 1/Uu], {i, 7}];          (* polynomials in Uu = 1/w3 *)
chkPoly = AllTrue[Rpoly, PolynomialQ[#, Join[baseSyms, {Uu}, Array[Qv, 7]]] &];

(* ---------------- the corners ---------------- *)
cornerNames = {"C-", "C+", "E2&E1", "p1", "E4&E5", "E5&E6", "p6", "p7"};
fixData = Global`pkgGet[projDir <> "/work/eki/data/e7lg-fix.m"];
fixNames = ("pts" /. fixData)[[All, 1]];                     (* {E2&E1, p1, E4&E5, E5&E6, p6, p7} *)
lamPf = "lamP" /. fixData; lamCf = "lamC" /. fixData;
varpiOf[nm_] := If[MemberQ[{"C-", "C+"}, nm], lamCf/2, lamPf[[First[Flatten[Position[fixNames, nm]]]]]/2];
cornerInfo = <|
   "C-" -> <|"model" -> "C", "arm" -> "node 3", "root" -> al[3], "rootName" -> "alpha_3", "cornerArm" -> "w3 = r", "puiseux" -> {1, 1}, "sgn" -> 1, "label" -> "4"|>,
   "C+" -> <|"model" -> "C", "arm" -> "node 3", "root" -> al[3], "rootName" -> "alpha_3", "cornerArm" -> "w3 = -r", "puiseux" -> {1, 1}, "sgn" -> -1, "label" -> "1"|>,
   "E2&E1" -> <|"model" -> "A1", "arm" -> {2, 1}, "root" -> al[2], "rootName" -> "alpha_2", "cornerArm" -> "e2 = e3", "puiseux" -> {1, 1/2}, "label" -> "3"|>,
   "p1" -> <|"model" -> "A2", "arm" -> {2, 1}, "root" -> al[1], "rootName" -> "alpha_1", "cornerArm" -> "e1 = e2", "puiseux" -> {1/2, 1/3}, "label" -> "2"|>,
   "E4&E5" -> <|"model" -> "A1", "arm" -> {4, 5, 6}, "root" -> al[4], "rootName" -> "alpha_4", "cornerArm" -> "f3 = f4", "puiseux" -> {1, 1/2}, "label" -> "3'"|>,
   "E5&E6" -> <|"model" -> "A2", "arm" -> {4, 5, 6}, "root" -> al[5], "rootName" -> "alpha_5", "cornerArm" -> "f2 = f3", "puiseux" -> {1/2, 1/3}, "label" -> "2'"|>,
   "p6" -> <|"model" -> "A3", "arm" -> {4, 5, 6}, "root" -> al[6], "rootName" -> "alpha_6", "cornerArm" -> "f1 = f2", "puiseux" -> {1/3, 1/4}, "label" -> "1'"|>,
   "p7" -> <|"model" -> "A1", "arm" -> {7}, "root" -> al[7], "rootName" -> "alpha_7", "cornerArm" -> "g1 = g2", "puiseux" -> {1, 1/2}, "label" -> "2''"|>|>;
(* the label column is the HYPOTHESIS tested numerically against track7 (e7lr-corners-b.wls) *)
lamStarOf[nm_, r_] := Switch[cornerInfo[nm]["model"], "A1", -1/4, "A2", 4/27, "A3", -27/256, "C", (1 - cornerInfo[nm]["sgn"] r)^2];
logLamStarCan[nm_, r_] := Switch[cornerInfo[nm]["model"], "A1", -Log[4] + I Pi, "A2", Log[4/27], "A3", Log[27/256] + I Pi, "C", 2 Log[1 - cornerInfo[nm]["sgn"] r]];
mExpOf[nm_] := varpiOf[nm] - fwE[[3]];                           (* M_p = Q^{mExp} *)
levelOf[nm_] := varpiOf[nm] . ddE;
phaseOf[nm_] := -2 Pi (varpiOf[nm] . marksE)/48;                  (* Im <varpi, xi> *)

(* ---------------- the environment ---------------- *)
(* numeric environment at t: Q, r, sigma, M_p, the R evaluator *)
SofQ1[i_, Qs_] := Total[(Times @@ (Qs^(fwE[[i]] - #))) & /@ g7["orbits"][[i]]];
envNum[t_, p_] := Module[{x = xOf[g7, t, p], Qs, r},
   Qs = Exp[-x]; r = Exp[-x[[3]]/2];
   <|"mode" -> "num", "p" -> p, "t" -> t, "x" -> x, "Q" -> Qs, "r" -> r, "sig" -> Table[SofQ1[i, Qs], {i, 7}],
     "Rfun" -> Function[{base, U}, Table[Rpoly[[i]] /. Join[Thread[baseSyms -> base], {Uu -> U}, Thread[Array[Qv, 7] -> Qs]], {i, 7}]]|>];
(* series environment: precision NN in s; symbolic qh[k], rh; graded R's are pre-truncated per corner *)
gradeQ = Join[Table[Qv[k] -> s^(2 ddE[[k]]) qh[k], {k, {1, 2, 4, 5, 6, 7}}], {Qv[3] -> s^2 rh^2}];
truncPoly[e_, nn_] := Module[{ex = Expand[e]}, Sum[Coefficient[ex, s, k] s^k, {k, 0, nn}]];
serOf[e_, nn_] := truncPoly[e, nn] + O[s]^(nn + 1);
sigTrunc[i_, nn_] := Module[{terms},
   terms = Select[g7["orbits"][[i]], 2 ((fwE[[i]] - #) . ddE) <= nn &];
   Total[(Times @@ (Array[Qv, 7]^(fwE[[i]] - #))) & /@ terms] /. gradeQ];
envSer[nn_, extraSubs_ : {}] := Module[{Qs},
   Qs = Table[If[k == 3, rh^2 s^2, qh[k] s^(2 ddE[[k]])] + O[s]^(nn + 1), {k, 7}];
   <|"mode" -> "ser", "NN" -> nn, "Q" -> Qs, "r" -> rh s + O[s]^(nn + 1),
     "sig" -> Table[serOf[sigTrunc[i, nn] /. extraSubs, nn], {i, 7}]|>];
(* graded, truncated R's for a corner: isolated: Uu -> s^{2(L-102)} Mh nuS; C: Uu -> 1/(s rh omS) *)
RtrIso[nm_, nn_] := Module[{L = levelOf[nm] - 102, Mh},
   Mh = (Times @@ (Array[Qv, 7]^mExpOf[nm])) /. gradeQ /. s -> 1;
   Table[truncPoly[(Rpoly[[i]] /. gradeQ) /. Uu -> s^(2 L) Mh nuS, nn], {i, 7}]];
RtrC[nn_] := Table[truncPoly[(Rpoly[[i]] /. gradeQ) /. Uu -> 1/(s rh omS), nn], {i, 7}];
expandSer[x_] := If[Head[x] === SeriesData, MapAt[Expand, x, 3], x];

(* ---------------- b_+-(alpha), H(alpha) = b_-(alpha)/alpha^2 ---------------- *)
bPlusF[env_, a_] := (9 a - 2 - 2 (1 - 3 a)^(3/2))/27;
Hpoly[kmax_, a_] := (2/27) Sum[Binomial[3/2, k] (-3)^k a^(k - 2), {k, 2, kmax}];
HF[env_, a_] := If[env["mode"] === "num", (9 a - 2 + 2 (1 - 3 a)^(3/2))/(27 a^2), Hpoly[Ceiling[env["NN"]/2] + 3, a]];

(* ---------------- one step of the corner map ---------------- *)
(* state: <|"base" -> {A1, A2, B3, B2, B1, G}, "nu" -> ., "aux" -> <|..|>|> (isolated) or <|"base", "w" -> {w2, w4, w7}, "om" -> .|> (C) *)
Qq[env_, k_] := env["Q"][[k]];
stepIso[nm_, env_, st_, Rf_] := Module[{A1, A2, B3, B2, B1, G, nu = st["nu"], aux = st["aux"], Q1, Q2, Q4, Q5, Q6, Q7, al0, al2, al3, k5, Sp, sigp, vB, mu, bh, alp, v,
    be, nuN, auxN = st["aux"], Rv, baseN},
   {A1, A2, B3, B2, B1, G} = st["base"];
   {Q1, Q2, Q4, Q5, Q6, Q7} = Qq[env, #] & /@ {1, 2, 4, 5, 6, 7};
   Switch[nm,
    "p7", nuN = 4/G^2,
    "E2&E1", al0 = Q1 A2/A1^2; nuN = A1/(A2^2 HF[env, al0]),
    "p1", al0 = Q1 A2/A1^2; nuN = 1/(A1^3 bPlusF[env, al0]),
    "E4&E5", al2 = Q6 B2/B1^2; k5 = Q5 B3 B1/B2^2; sigp = aux["sigp"]; Sp = k5 al2 sigp;
     auxN = <|"sigp" -> 1/(1 - (3/4) k5 sigp + (1/2) k5 sigp Sp)|>;
     nuN = 4 B2/(B3^2 (sigp - (1 - Sp) k5 sigp^3/4)),
    "E5&E6", al2 = Q6 B2/B1^2; k5 = Q5 B3 B1/B2^2; mu = aux["mu"]; bh = aux["bh"]; vB = 1 - al2 mu;
     alp = (k5 - al2 bh/vB)/(vB mu^2);
     auxN = <|"mu" -> (vB^2 - k5 al2 vB + al2^2 bh)/vB^3, "bh" -> vB mu^3 bPlusF[env, alp]|>;
     nuN = B1^2/(B2^3 bh),
    "p6", al2 = Q6 B2/B1^2; al3 = Q6^2 Q5 B3/B1^3; v = aux["v"];
     auxN = <|"v" -> 3/4 + (al3 - 2 al2 v)/(4 v^2)|>;
     be = -(v^4 - v^3 + al2 v^2 - al3 v);
     nuN = 1/(B1^4 be)];
   Rv = Rf[st["base"], nu];
   baseN = env["sig"][[baseIdx]] - Rv[[baseIdx]];
   <|"base" -> baseN, "nu" -> nuN, "aux" -> auxN, "R3" -> Rv[[3]]|>];
stepC[nm_, env_, st_, Rf_] := Module[{A1, A2, B3, B2, B1, G, w2, w4, w7, om = st["om"], r = env["r"], w3, Q1, Q2, Q4, Q5, Q6, Q7, Rv, sgn = cornerInfo[nm]["sgn"]},
   {A1, A2, B3, B2, B1, G} = st["base"]; {w2, w4, w7} = st["w"];
   {Q1, Q2, Q4, Q5, Q6, Q7} = Qq[env, #] & /@ {1, 2, 4, 5, 6, 7};
   w3 = r om;
   Rv = Rf[st["base"], om];
   <|"base" -> env["sig"][[baseIdx]] - Rv[[baseIdx]],
     "w" -> {A2 - Q2 w3 A1/w2 + Q1 Q2^2 w3^2/w2^2, B3 - Q4 B2 w3/w4 + Q4^2 Q5 B1 w3^2/w4^2 - Q4^3 Q5^2 Q6 w3^3/w4^3, G - Q7 w3/w7},
     "om" -> sgn Sqrt[w2 w4 w7], "R3" -> Rv[[3]]|>];
initState[nm_] := Switch[nm,
   "C-" | "C+", <|"base" -> {1, 1, 1, 1, 1, 1}, "w" -> {1, 1, 1}, "om" -> cornerInfo[nm]["sgn"]|>,
   "E4&E5", <|"base" -> {1, 1, 1, 1, 1, 1}, "nu" -> 4, "aux" -> <|"sigp" -> 1|>|>,
   "E5&E6", <|"base" -> {1, 1, 1, 1, 1, 1}, "nu" -> -27/4, "aux" -> <|"mu" -> 1, "bh" -> -4/27|>|>,
   "p6", <|"base" -> {1, 1, 1, 1, 1, 1}, "nu" -> 256/27, "aux" -> <|"v" -> 3/4|>|>,
   _, <|"base" -> {1, 1, 1, 1, 1, 1}, "nu" -> -1/lamStarOf[nm, 0], "aux" -> <||>|>];
(* lambda from a converged state *)
lamOfIso[nm_, env_, st_] := Module[{M = Times @@ (env["Q"]^mExpOf[nm])}, M (env["sig"][[3]] - st["R3"]) - 1/st["nu"]];
lamOfC[env_, st_] := env["sig"][[3]] - env["r"] st["om"] - st["R3"];

(* ---------------- drivers ---------------- *)
(* apply f to every value of a state (lists elementwise, associations valuewise), never inside a SeriesData *)
mapSt[f_, st_] := Association[KeyValueMap[Function[{k, v}, k -> Which[ListQ[v], f /@ v, AssociationQ[v], f /@ v, True, f[v]]], st]];
flatSt[st_] := Flatten[{st["base"], Lookup[st, "nu", {}], Values[Lookup[st, "aux", <||>]], Lookup[st, "w", {}], Lookup[st, "om", {}]}];
(* numeric: iterate to convergence; returns <|"lambda" -> ., "u" -> kappa lambda, "state" -> ., "its" -> ., "dev" -> .|> *)
solveNum[nm_, env_, maxIt_ : 200] := Module[{st = initState[nm], stN, it = 0, dev = 1, isC = MemberQ[{"C-", "C+"}, nm], Rf, M, lam, flat, p = env["p"]},
   st = mapSt[SetPrecision[#, p] &, st];
   If[isC,
    Rf = Function[{base, om}, env["Rfun"][base, 1/(env["r"] om)]],
    M = Times @@ (env["Q"]^mExpOf[nm]); Rf = Function[{base, nu}, env["Rfun"][base, M nu]]];
   While[it < maxIt && dev > 10^-(p - 15),
    stN = If[isC, stepC[nm, env, st, Rf], stepIso[nm, env, st, Rf]];
    dev = Max[Abs[flatSt[stN] - flatSt[st]]];
    st = KeyDrop[stN, "R3"]; it++];
   stN = If[isC, stepC[nm, env, st, Rf], stepIso[nm, env, st, Rf]];
   lam = If[isC, lamOfC[env, stN], lamOfIso[nm, env, stN]];
   <|"lambda" -> lam, "u" -> Exp[varpiOf[nm] . env["x"]] lam, "state" -> stN, "its" -> it, "dev" -> dev|>];
(* series: iterate the map nIt times on SeriesData (each step gains >= 1 order of s) *)
solveSer[nm_, env_, nIt_] := Module[{st = initState[nm], isC = MemberQ[{"C-", "C+"}, nm], Rtr, Rf, nn = env["NN"], lam, toS},
   toS[x_] := If[NumericQ[x], x + O[s]^(nn + 1), x];
   st = mapSt[toS, st];
   If[isC,
    Rtr = RtrC[nn]; Rf = Function[{base, om}, Table[serOf[0, nn] + (Rtr[[i]] /. Join[Thread[baseSyms -> base], {omS -> om}]), {i, 7}]],
    Rtr = RtrIso[nm, nn]; Rf = Function[{base, nu}, Table[serOf[0, nn] + (Rtr[[i]] /. Join[Thread[baseSyms -> base], {nuS -> nu}]), {i, 7}]]];
   Do[st = If[isC, stepC[nm, env, st, Rf], stepIso[nm, env, st, Rf]]; st = mapSt[expandSer, st], {nIt}];
   lam = If[isC, lamOfC[env, st], lamOfIso[nm, env, st]];
   <|"lambda" -> expandSer[lam], "state" -> st|>];

(* ---------------- the fibre at a GIVEN lambda (isolated corners) and the exact chart parameter lamEx ---------------- *)
(* nu = (1/w3)/M_p = 1/(M_p (sigma_3 - R_3) - lambda); the chart unknowns as in e7lr-charts.wls (normalised); theta = log(lamEx/lambda) *)
chartInit[nm_] := Switch[nm, "E2&E1", <|"vB" -> 1|>, "E4&E5", <|"ph" -> 1, "sh" -> 1|>, "E5&E6", <|"mu" -> 1|>, _, <||>];
stepFib[nm_, env_, st_, Rf_, lam_] := Module[{A1, A2, B3, B2, B1, G, nu = st["nu"], ch = st["aux"], Q1, Q2, Q4, Q5, Q6, Q7, M, Rv, al0, be, al2, k5, bt, Sp, bh, vB, mu, chN},
   {A1, A2, B3, B2, B1, G} = st["base"];
   {Q1, Q2, Q4, Q5, Q6, Q7} = Qq[env, #] & /@ {1, 2, 4, 5, 6, 7};
   M = Times @@ (env["Q"]^mExpOf[nm]);
   Rv = Rf[st["base"], nu];
   chN = Switch[nm,
     "E2&E1", al0 = Q1 A2/A1^2; be = Q1^2/(A1^3 nu); <|"vB" -> 1 - (al0 ch["vB"] - be)/ch["vB"]^2|>,
     "E4&E5", al2 = Q6 B2/B1^2; k5 = Q5 B3 B1/B2^2; bt = B2/(B3^2 nu); Sp = k5 al2 ch["sh"];
      <|"ph" -> 1 - bt k5^2 al2/ch["ph"] - (1 - Sp) k5 ch["sh"], "sh" -> (1 - (1 - Sp) bt k5/ch["ph"])/ch["ph"]|>,
     "E5&E6", al2 = Q6 B2/B1^2; k5 = Q5 B3 B1/B2^2; bh = B1^2/(B2^3 nu); vB = 1 - al2 ch["mu"];
      <|"mu" -> (vB^2 - k5 al2 vB + al2^2 bh)/vB^3|>,
     _, ch];
   <|"base" -> env["sig"][[baseIdx]] - Rv[[baseIdx]], "nu" -> 1/(M (env["sig"][[3]] - Rv[[3]]) - lam), "aux" -> chN|>];
lamExOf[nm_, env_, st_] := Module[{A1, A2, B3, B2, B1, G, nu = st["nu"], ch = st["aux"], Q1, Q2, Q4, Q5, Q6, Q7, al0, be, sc, cc, al2, al3, k5, bt, bh, vB, mu, alp, bep, II, JJ},
   {A1, A2, B3, B2, B1, G} = st["base"];
   {Q1, Q2, Q4, Q5, Q6, Q7} = Qq[env, #] & /@ {1, 2, 4, 5, 6, 7};
   Switch[nm,
    "p7", -1/(nu G^2),
    "E2&E1", al0 = Q1 A2/A1^2; be = Q1^2/(A1^3 nu); vB = ch["vB"]; -be vB^3/(al0 vB - be)^2,
    "p1", al0 = Q1 A2/A1^2; be = 1/(A1^3 nu); sc = Sqrt[1 - 3 al0]; cc = (1 - sc)/3; (cc^2 (1 - 2 cc) - be)/sc^3,
    "E4&E5", bt = B2/(B3^2 nu); -bt/(ch["ph"] ch["sh"]^2),
    "E5&E6", al2 = Q6 B2/B1^2; k5 = Q5 B3 B1/B2^2; bh = B1^2/(B2^3 nu); mu = ch["mu"]; vB = 1 - al2 mu;
     alp = (k5 - al2 bh/vB)/(vB mu^2); bep = bh/(vB mu^3); sc = Sqrt[1 - 3 alp]; cc = (1 - sc)/3; (cc^2 (1 - 2 cc) - bep)/sc^3,
    "p6", al2 = Q6 B2/B1^2; al3 = Q6^2 Q5 B3/B1^3; be = 1/(nu B1^4); II = 12 be + al2^2 - 3 al3; JJ = 72 al2 be + 9 al2 al3 - 27 al3^2 - 27 be - 2 al2^3;
     -(27/64) II^3/JJ^2]];
(* numeric: iterate to convergence; series: nIt steps. Returns <|"lamEx" -> ., "theta" -> ., "state" -> .|> *)
fibreAtLam[nm_, env_, lam_, nIt_ : 0] := Module[{st, Rf, Rtr, nn, M, lamEx, it = 0, dev = 1, stN, p, toS},
   st = <|"base" -> {1, 1, 1, 1, 1, 1}, "nu" -> -1/lam, "aux" -> chartInit[nm]|>;
   If[env["mode"] === "num",
    p = env["p"]; st = mapSt[SetPrecision[#, p] &, st];
    M = Times @@ (env["Q"]^mExpOf[nm]); Rf = Function[{base, nu}, env["Rfun"][base, M nu]];
    While[it < 300 && dev > 10^-(p - 15), stN = stepFib[nm, env, st, Rf, lam]; dev = Max[Abs[flatSt[stN] - flatSt[st]]]; st = stN; it++],
    nn = env["NN"]; toS[x_] := If[FreeQ[x, s] && FreeQ[x, SeriesData], x + O[s]^(nn + 1), x]; st = mapSt[toS, st];
    Rtr = RtrIso[nm, nn]; Rf = Function[{base, nu}, Table[serOf[0, nn] + (Rtr[[i]] /. Join[Thread[baseSyms -> base], {nuS -> nu}]), {i, 7}]];
    Do[st = mapSt[expandSer, stepFib[nm, env, st, Rf, lam]], {nIt}]];
   lamEx = lamExOf[nm, env, st];
   <|"lamEx" -> lamEx, "theta" -> If[env["mode"] === "num", Log[lamEx/lam], expandSer[Log[lamEx/lam]]], "state" -> st, "its" -> it|>];
(* the node corner at a GIVEN w3 = W: base, w2, w4, w7; the deviations L = log(w2 w4 w7) - log(sigma_2 sigma_4 sigma_7) and Delta_C *)
fibreAtW[env_, W_, nIt_ : 0] := Module[{st, Rf, nn, it = 0, dev = 1, stN, p, Q1, Q2, Q4, Q5, Q6, Q7, step, Rtr, Lv, dC, Rv},
   {Q1, Q2, Q4, Q5, Q6, Q7} = Qq[env, #] & /@ {1, 2, 4, 5, 6, 7};
   step[stt_] := Module[{A1, A2, B3, B2, B1, G, w2, w4, w7, RR},
     {A1, A2, B3, B2, B1, G} = stt["base"]; {w2, w4, w7} = stt["w"]; RR = Rf[stt["base"]];
     <|"base" -> env["sig"][[baseIdx]] - RR[[baseIdx]],
       "w" -> {A2 - Q2 W A1/w2 + Q1 Q2^2 W^2/w2^2, B3 - Q4 B2 W/w4 + Q4^2 Q5 B1 W^2/w4^2 - Q4^3 Q5^2 Q6 W^3/w4^3, G - Q7 W/w7}|>];
   st = <|"base" -> {1, 1, 1, 1, 1, 1}, "w" -> {1, 1, 1}|>;
   If[env["mode"] === "num",
    p = env["p"]; st = mapSt[SetPrecision[#, p] &, st]; Rf = Function[{base}, env["Rfun"][base, 1/W]];
    While[it < 300 && dev > 10^-(p - 15), stN = step[st]; dev = Max[Abs[Flatten[{stN["base"], stN["w"]}] - Flatten[{st["base"], st["w"]}]]]; st = stN; it++],
    nn = env["NN"]; st = mapSt[# + O[s]^(nn + 1) &, st];
    Rtr = Table[truncPoly[(Rpoly[[i]] /. gradeQ) /. Uu -> 1/W, nn], {i, 7}];
    Rf = Function[{base}, Table[serOf[0, nn] + (Rtr[[i]] /. Thread[baseSyms -> base]), {i, 7}]];
    Do[st = mapSt[expandSer, step[st]], {nIt}]];
   Rv = Rf[st["base"]];
   Lv = Log[(Times @@ st["w"])/(env["sig"][[2]] env["sig"][[4]] env["sig"][[7]])];
   dC = (env["sig"][[3]] - 1 - Qq[env, 3]) - (Rv[[3]] - Qq[env, 3]/W);
   <|"L" -> expandSer[Lv], "DeltaC" -> expandSer[dC], "state" -> st|>];
