(* v8r-lib.wl -- agent v-rev4 (lr8d4 = E8 workflow 4, final adversarial review), 17 Oct 2026.
   INDEPENDENT NUMERICAL STRESS TEST of the pointwise local bounds (NOT part of any proof; NUM).  Written from scratch; it shares with the
   agents ONLY the input data (the group data: Cartan matrix and marks; the corner table: the scales M_p) and the majorants AS STORED in the
   data files of record (byte copies in v-rev4/copies).  It does NOT use the Levi forms, the agents' charts, or the code of v-ver / d3-asm.

   THE FIBRE POINT over (t, lambda_C) is computed from the RAW orbit sums only:
     S_i(Q, w) = sum over the W-orbit of omega_i of Q^(omega_i - mu) w^mu   (mu in Dynkin labels, omega_i - mu in root coordinates),
     F_X: S_i = sigma_i := S_i(Q, 1) (i != 3), S_3 = sigma_3 - lambda_C,
   with my own Weyl orbits (breadth-first search over the orbit graph of the eight simple reflections), by Newton's method in x = log w with the
   exact Jacobian dS_i/dx_j = sum mu_j (term), in fixed precision; terms below 10^-(wp + 12) of the target are dropped at each step (the bound of
   the dropped part is recorded).  The START is the leading-order point (base data 1, w3 = 1 + Q3 - lambda_C - Q3/w3, the arm roots of the three
   arm polynomials with base data 1), which differs from the solution by O(delta); the solution is then CHECKED to be the upper-sheet point (the
   arm base data e_k(roots) within 1/100 of 1, |w3 + lambda_C| <= 1.01, the latter from the identity w3 + lambda_C = sigma_3 - (S_3 - w3)).
   ARM COORDINATES (derived here from the W_L-orbits of the end-node weights; HAND): e1 = w1, e2 = Q1 w2/w1, e3 = Q1 Q2 w3/w2 (cubic arm {2,1});
     f1 = w7, f2 = Q7 w6/w7, f3 = Q7 Q6 w5/w6, f4 = Q7 Q6 Q5 w4/w5, f5 = Q7 Q6 Q5 Q4 w3/w4 (quintic arm {4,5,6,7}); g1 = w8, g2 = Q8 w3/w8.
   THE MODEL PARAMETERS from the ROOTS only (roots ordered by decreasing modulus): A1 pairs -r1 r2/(r1 + r2)^2; the A2 parameter of a triple
   normalised by its sum (y^3 - y^2 + al y - be, s = sqrt(1 - 3 al), c = (1 - s)/3, lamEx = (c^2 (1 - 2c) - be)/s^3); the A3 invariant
   -(27/64) I^3/J^2 of the four small quintic roots; for p7 the true critical value lambda_c(t) (the top double root, by my own iteration on the
   raw fibre) and the matching of the five normalised roots with the model roots at lam = lambda lambdaS/lambda_c.  theta_p = Log(lamEx/lambda_p),
   lambda_p = M_p lambda_C. *)
$HistoryLength = 0;
r8proj = (Global`pkgVProj <> "/");
r8lib = StringReplace[DirectoryName[ExpandFileName[First[$ScriptCommandLine]]], "\\" -> "/"];
If[! StringEndsQ[r8lib, "/"], r8lib = r8lib <> "/"];
r8v = StringReplace[Global`pkgParentDirectory[r8lib], "\\" -> "/"] <> "/";
r8cp = r8v <> "copies/";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; r8T0 = AbsoluteTime[];
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
tmS[] := "   [" <> ToString[Round[AbsoluteTime[] - r8T0, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmS[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - r8T0, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
r8sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
sci[x_, k_ : 6] := Which[x === Infinity, "oo", ! NumericQ[x], ToString[x], x == 0, "0",
   True, ToString[ScientificForm[N[x], k, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];

(* ---------------- pinned inputs ---------------- *)
r8pins = <|"group" -> {r8proj <> "scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   "corners" -> {r8proj <> "work/route2e8/lr8/a1/e8-corners.m", "05571af18a3122254aac1aa3c4e5092375e11903f8783c12bef496998495e896"},
   "E2E1" -> {r8cp <> "d3-cub/data/local-E2E1.m", "2b81f274fd2076d9ca2170c722983492612e745b5e09b6b6ebb9fea8540bbc1e"},
   "p1" -> {r8cp <> "d3-cub/data/local-p1.m", "0c43776211f0b2d607cc9ed8158b536ea5d3bb28a4448379b519a659d3aaa407"},
   "p8" -> {r8cp <> "d3-cub/data/local-p8.m", "cb5ea6e5dd2f2f61fe73ccaaa174ebdf3fb63be71b4c14cb83f5344e99a41e8b"},
   "E4E5" -> {r8cp <> "d3-quint/data/local-E4E5.m", "e4ec048c0918247f02e1c4f4aee9535d325c87010067b5795c6debb23479e50a"},
   "E5E6" -> {r8cp <> "d3-quint/data/local-E5E6.m", "cdaa80f713c9e2c0597a4cbcd7cf2dc60beec0ec9aa76455e1199cef93e6ce10"},
   "E6E7" -> {r8cp <> "d3-a3/data/local-E6E7.m", "a8d4ab713e828c76275689ecf5121350269ba4cd397acae529ea2e7f248a356d"},
   "E6E7supp" -> {r8cp <> "d3-a3/data/local-E6E7-supp.m", "eddddeb146bc1179abc08c4c1dac0f6e5041826ec7588373cb865f674c10d434"},
   "p7" -> {r8cp <> "d3-a4/data/local-p7.m", "1fc590898df9a48e0de721a484696bdac0182fffc37ee4a6f794d365479d4d88"},
   "p7top" -> {r8cp <> "d3-a4/data/local-p7-top.m", "acc8a8b39221740603ca5085b87d152bab1c3e6b6aa8d9a07e4305b7d0ad40b7"}|>;
r8inputsOK := AllTrue[Values[r8pins], r8sha[#[[1]]] === #[[2]] &];

(* ---------------- group data and MY Weyl orbits ---------------- *)
r8gd = Global`pkgGet[r8pins["group"][[1]]];
cartE = "Cart" /. r8gd; marksE = "marks" /. r8gd; ddE = {2, 1, 1, 2, 1, 1, 1, 3};
icartE = Inverse[cartE];
r8expectSizes = {2160, 69120, 483840, 241920, 60480, 6720, 240, 17280};
(* s_k(mu) = mu - mu_k alpha_k in Dynkin labels (alpha_k = row k of the Cartan matrix) *)
r8refl[v_, k_] := v - Outer[Times, v[[All, k]], cartE[[k]]];
(* breadth-first search over the orbit graph: the neighbours of BFS layer n lie in layers n - 1, n, n + 1 *)
r8orbit[i_] := Module[{prev = {}, cur = {UnitVector[8, i]}, all, cand, new},
   all = cur;
   While[cur =!= {},
    cand = Union @@ Table[r8refl[cur, k], {k, 8}];
    new = Complement[cand, cur, prev];
    prev = cur; cur = new; all = Join[all, new]];
   Developer`ToPackedArray[all]];
r8orb = Table[r8orbit[i], {i, 8}];
r8R = Table[Developer`ToPackedArray[(ConstantArray[UnitVector[8, i], Length[r8orb[[i]]]] - r8orb[[i]]) . icartE], {i, 8}];  (* omega_i - mu, root coords *)
r8RD = Table[r8R[[i]] . ddE, {i, 8}];                      (* delta-order of Q^(omega_i - mu) *)
r8RM = Table[Mod[r8R[[i]] . marksE, 120], {i, 8}];         (* its phase: Q^m = e^{2 pi i (m.marks)/120} delta^(m.d) *)
r8orbitChecks[] := {Length /@ r8orb === r8expectSizes,
   AllTrue[Range[8], Function[i, Module[{o = Sort[r8orb[[i]]]}, AllTrue[Range[8], Sort[r8refl[r8orb[[i]], #]] === o &]]]],
   AllTrue[Range[8], Length[Union[r8orb[[#]]]] === Length[r8orb[[#]]] &],
   AllTrue[Range[8], VectorQ[Flatten[r8R[[#]]], IntegerQ] && Min[r8R[[#]]] >= 0 &],
   AllTrue[Range[8], Count[r8RD[[#]], 0] === 1 &]};

(* ---------------- the corner scales ---------------- *)
r8corn = Global`pkgGet[r8pins["corners"][[1]]]["corners"];
r8cname = <|"E2E1" -> "E2&E1", "p1" -> "p1", "p8" -> "p8", "E4E5" -> "E4&E5", "E5E6" -> "E5&E6", "E6E7" -> "E6&E7", "p7" -> "p7"|>;
r8Mp = Association[(# -> 1/r8corn[r8cname[#]]["kappaOverKappaC"]) & /@ Keys[r8cname]];
r8Lp = Association[(# -> r8corn[r8cname[#]]["level"]) & /@ Keys[r8cname]];

(* ---------------- numerical environment at time t ---------------- *)
setT[t_, wp_] := Module[{tal, keep, cut},
   r8t = t; r8wp = wp;
   r8logQ = N[2 Pi I marksE/120 - ddE t, wp + 60];
   r8Q = Exp[r8logQ];
   cut = Ceiling[(wp + 40) Log[10]/t];
   r8sigDrop = 0;
   r8sigma = Table[tal = Tally[Transpose[{r8RD[[i]], r8RM[[i]]}]]; keep = Select[tal, #[[1, 1]] <= cut &];
     r8sigDrop = Max[r8sigDrop, N[Total[Select[tal, #[[1, 1]] > cut &][[All, 2]]] Exp[-(cut + 1) t]]];
     Total[(#[[2]] Exp[N[2 Pi I #[[1, 2]]/120 - #[[1, 1]] t, wp + 60]]) & /@ keep], {i, 8}];];
QnumOf[m_] := m /. Qv[j_] :> r8Q[[j]];

(* ---------------- the raw orbit sums and their Jacobian at x = log w (precision pr), with pruning ---------------- *)
(* keep the terms with |term| >= 10^-(wp + 12) max(1, |target_i|)/n_i; returns {S, J (8 x 8), dropped-bound (relative), maxlog10 term};
   also sets r8rest = the sums WITHOUT the top term (the only term with omega_i - mu = 0, i.e. w_i itself), computed directly (no cancellation) *)
rawSJ[x_, targ_, pr_, cand_ : All] := Module[{xm = N[Re[x]], S = {}, J = {}, rest = {}, drop = 0, mxl = -Infinity, lm, thr, mask, sel, terms, n, cf, sc0, dl, ix},
   cf = N[2 Pi I/120, pr];
   Do[n = Length[r8orb[[i]]]; ix = If[cand === All, All, cand[[i]]];
    lm = -N[r8t] r8RD[[i, ix]] + r8orb[[i, ix]] . xm;                      (* natural log of |term|, machine precision *)
    sc0 = Log[Max[1., Abs[N[targ[[i]]]]]];
    thr = sc0 - (r8wp + 12) Log[10.] - Log[N[n]];
    mask = UnitStep[lm - thr];
    sel = Flatten[Position[mask, 1]]; If[ix =!= All, sel = ix[[sel]]];
    dl = Pick[lm, mask, 0];
    drop = Max[drop, If[dl === {}, 0, Length[dl] Exp[Max[dl] - sc0]]];
    mxl = Max[mxl, Max[-N[r8t] r8RD[[i, sel]] + r8orb[[i, sel]] . xm]/Log[10.]];
    terms = Exp[cf r8RM[[i, sel]] - r8t r8RD[[i, sel]] + r8orb[[i, sel]] . x];
    AppendTo[S, Total[terms]]; AppendTo[J, Transpose[r8orb[[i, sel]]] . terms];
    AppendTo[rest, Total[Pick[terms, Positive[r8RD[[i, sel]]]]]], {i, 8}];
   r8rest = rest;
   {S, J, drop, mxl}];
(* candidate index sets: the terms within 30 nats (13 decades) of the pruning threshold at x; a Newton step changes log|term| by far less *)
candIdx[x_, targ_] := Module[{xm = N[Re[x]], lm, sc0, n},
   Table[n = Length[r8orb[[i]]]; lm = -N[r8t] r8RD[[i]] + r8orb[[i]] . xm; sc0 = Log[Max[1., Abs[N[targ[[i]]]]]];
    Flatten[Position[UnitStep[lm - (sc0 - (r8wp + 12) Log[10.] - Log[N[n]] - 30.)], 1]], {i, 8}]];

(* ---------------- the leading-order start (base data 1) ---------------- *)
r8rootsSorted[cf_List, pr_] := Module[{z, sol}, sol = z /. Quiet[NSolve[Sum[cf[[k]] z^(Length[cf] - k), {k, Length[cf]}] == 0, z, WorkingPrecision -> pr], {NSolve::precw}];
   SortBy[sol, -Abs[#] &]];
wFromArms[e_, f_, g_, w3_] := Module[{Q = r8Q},
   {e[[1]], e[[1]] e[[2]]/Q[[1]], w3, f[[1]] f[[2]] f[[3]] f[[4]]/(Q[[7]]^3 Q[[6]]^2 Q[[5]]), f[[1]] f[[2]] f[[3]]/(Q[[7]]^2 Q[[6]]), f[[1]] f[[2]]/Q[[7]], f[[1]], g[[1]]}];
armsFromW[w_] := Module[{Q = r8Q},
   <|"e" -> {w[[1]], Q[[1]] w[[2]]/w[[1]], Q[[1]] Q[[2]] w[[3]]/w[[2]]},
    "f" -> {w[[7]], Q[[7]] w[[6]]/w[[7]], Q[[7]] Q[[6]] w[[5]]/w[[6]], Q[[7]] Q[[6]] Q[[5]] w[[4]]/w[[5]], Q[[7]] Q[[6]] Q[[5]] Q[[4]] w[[3]]/w[[4]]},
    "g" -> {w[[8]], Q[[8]] w[[3]]/w[[8]]}|>];
startX[lC_, pr_] := Module[{Q = SetPrecision[r8Q, pr], w3, e, f, g},
   w3 = 1 + Q[[3]] - lC; Do[w3 = 1 + Q[[3]] - lC - Q[[3]]/w3, {3}];
   e = r8rootsSorted[{1, -1, Q[[1]], -Q[[1]]^2 Q[[2]] w3}, pr];
   f = r8rootsSorted[{1, -1, Q[[7]], -Q[[7]]^2 Q[[6]], Q[[7]]^3 Q[[6]]^2 Q[[5]], -Q[[7]]^4 Q[[6]]^3 Q[[5]]^2 Q[[4]] w3}, pr];
   g = r8rootsSorted[{1, -1, Q[[8]] w3}, pr];
   Log[wFromArms[e, f, g, w3]]];

(* ---------------- Newton on the raw system ---------------- *)
(* precision: wp + (log10 of the largest term, if > 0) + log10 |lambda_C| (for |w3 + lambda_C|) + 15 *)
fibrePoint[lC0_, x00_ : Automatic] := Module[{pr, x, lC, targ, sc, S, J, drop, mxl, F, res, it = 0, dx, xn, resn, lam, ok, w, a, b, base, nodeDev, Sn, cnd, lmAll, targ0},
   pr = r8wp + 15 + Max[0, Ceiling[Log[10, Abs[N[lC0]]]]];
   x = If[x00 === Automatic, startX[SetPrecision[lC0, pr + 40], pr + 40], x00];
   lmAll = Table[-N[r8t] r8RD[[i]] + r8orb[[i]] . N[Re[x]], {i, 8}];
   pr = pr + Max[0, Ceiling[Max[Max /@ lmAll]/Log[10.]]];
   targ0 = N[r8sigma] - {0, 0, N[lC0], 0, 0, 0, 0, 0};
   cnd = Table[Flatten[Position[UnitStep[lmAll[[i]] - (Log[Max[1., Abs[targ0[[i]]]]] - (r8wp + 12) Log[10.] - Log[N[Length[lmAll[[i]]]]] - 30.)], 1]], {i, 8}];
   lmAll = Null;
   Block[{$MinPrecision = pr, $MaxPrecision = pr},
    lC = SetPrecision[lC0, pr]; x = SetPrecision[x, pr];
    targ = SetPrecision[r8sigma, pr] - {0, 0, lC, 0, 0, 0, 0, 0}; sc = Max[1, Abs[#]] & /@ targ;
    {S, J, drop, mxl} = rawSJ[x, targ, pr, cnd]; F = (S - targ)/sc; res = Max[Abs[F]];
    While[res > 10^-(r8wp + 8) && it < 14 && ! (it >= 8 && res > 10^-12),
     dx = LinearSolve[J/sc, -F];
     lam = 1; ok = False;
     While[! ok && lam > 2^-6,
      xn = x + lam dx; {Sn, J, drop, mxl} = rawSJ[xn, targ, pr, cnd]; resn = Max[Abs[(Sn - targ)/sc]];
      If[resn < res || res < 10^-(r8wp + 4), ok = True, lam = lam/2]];
     If[! ok, Break[]];
     x = xn; S = Sn; F = (S - targ)/sc; res = resn; it++];
    w = Exp[x];
    a = armsFromW[w];
    base = {Total[a["e"]], (a["e"][[1]] a["e"][[2]] + a["e"][[1]] a["e"][[3]] + a["e"][[2]] a["e"][[3]])/r8Q[[1]], Total[a["f"]],
      SymmetricPolynomial[2, a["f"]]/r8Q[[7]], SymmetricPolynomial[3, a["f"]]/(r8Q[[7]]^2 r8Q[[6]]), SymmetricPolynomial[4, a["f"]]/(r8Q[[7]]^3 r8Q[[6]]^2 r8Q[[5]]), Total[a["g"]]};
    {S, J, drop, mxl} = rawSJ[x, targ, pr];          (* the final evaluation over the FULL orbits: residual and dropped-term bound of record *)
    res = Max[Abs[(S - targ)/sc]];
    nodeDev = Abs[SetPrecision[r8sigma[[3]], pr] - r8rest[[3]]];     (* = |w3 + lambda_C| at the solution (S_3 = w3 + rest_3 = sigma_3 - lambda_C), no cancellation *)
    <|"x" -> x, "w" -> w, "lC" -> lC, "it" -> it, "res" -> res, "drop" -> drop, "pr" -> pr, "arms" -> a, "base" -> base,
     "baseDev" -> Max[Abs[base - 1]], "nodeDev" -> nodeDev, "upper" -> (Max[Abs[base - 1]] <= 1/100 && nodeDev <= 101/100), "maxlog10" -> mxl|>]];

(* ---------------- the robust solver near walls: Newton in the ARM COEFFICIENTS u = (a1, a2, b1, b2, b3, b4, g, w3) ----------------
   (the elementary symmetric functions of the arm roots, normalised as the arm polynomials mu^3 - a1 mu^2 + Q1 a2 mu - Q1^2 Q2 w3,
   v^5 - b1 v^4 + Q7 b2 v^3 - Q7^2 Q6 b3 v^2 + Q7^3 Q6^2 Q5 b4 v - Q7^4 Q6^3 Q5^2 Q4 w3, mu^2 - g mu + Q8 w3).  S(w(u)) is symmetric in the
   roots of each arm, hence a smooth function of u even where two roots collide (the walls), and it is evaluated from the RAW orbit sums at
   the w built from the roots (any order); the Jacobian by forward differences with step 10^(-pr/2).  Used where the log-w Newton does not
   converge (near a critical value of a corner) and for the p7 critical value. *)
wOfU[u_, pr_] := Module[{Q = r8Q, e, f, g},
   e = r8rootsSorted[{1, -u[[1]], Q[[1]] u[[2]], -Q[[1]]^2 Q[[2]] u[[8]]}, pr];
   f = r8rootsSorted[{1, -u[[3]], Q[[7]] u[[4]], -Q[[7]]^2 Q[[6]] u[[5]], Q[[7]]^3 Q[[6]]^2 Q[[5]] u[[6]], -Q[[7]]^4 Q[[6]]^3 Q[[5]]^2 Q[[4]] u[[8]]}, pr];
   g = r8rootsSorted[{1, -u[[7]], Q[[8]] u[[8]]}, pr];
   wFromArms[e, f, g, u[[8]]]];
fibrePointU[lC0_] := Module[{pr, lC, targ, sc, u, x, w, S, J, drop, mxl, F, res, it = 0, Fu, Jm, h, du, un, Fn, resn, lam, ok, a, base, nodeDev, cnd, lmAll, targ0, w30},
   pr = r8wp + 15 + Max[0, Ceiling[Log[10, Abs[N[lC0]]]]];
   w30 = SetPrecision[1 + r8Q[[3]] - lC0, pr + 40]; Do[w30 = 1 + r8Q[[3]] - lC0 - r8Q[[3]]/w30, {3}];
   u = Join[ConstantArray[SetPrecision[1, pr + 40], 7], {w30}];
   x = Log[wOfU[u, pr + 40]];
   lmAll = Table[-N[r8t] r8RD[[i]] + r8orb[[i]] . N[Re[x]], {i, 8}];
   pr = pr + Max[0, Ceiling[Max[Max /@ lmAll]/Log[10.]]] + 5;
   targ0 = N[r8sigma] - {0, 0, N[lC0], 0, 0, 0, 0, 0};
   cnd = Table[Flatten[Position[UnitStep[lmAll[[i]] - (Log[Max[1., Abs[targ0[[i]]]]] - (r8wp + 12) Log[10.] - Log[N[Length[lmAll[[i]]]]] - 30.)], 1]], {i, 8}];
   lmAll = Null;
   Block[{$MinPrecision = pr, $MaxPrecision = pr},
    lC = SetPrecision[lC0, pr]; u = SetPrecision[u, pr];
    targ = SetPrecision[r8sigma, pr] - {0, 0, lC, 0, 0, 0, 0, 0}; sc = Max[1, Abs[#]] & /@ targ;
    Fu[uu_] := Module[{xx = Log[wOfU[uu, pr]]}, (rawSJ[xx, targ, pr, cnd][[1]] - targ)/sc];
    F = Fu[u]; res = Max[Abs[F]];
    While[res > 10^-(r8wp + 8) && it < 30,
     h = 10^-(Floor[pr/2]) (Max[1, Abs[#]] & /@ u);
     Jm = Transpose[Table[(Fu[u + h[[k]] UnitVector[8, k]] - F)/h[[k]], {k, 8}]];
     du = LinearSolve[Jm, -F];
     lam = 1; ok = False;
     While[! ok && lam > 2^-12, un = u + lam du; Fn = Fu[un]; resn = Max[Abs[Fn]]; If[resn < res, ok = True, lam = lam/2]];
     If[! ok, Break[]];
     u = un; F = Fn; res = resn; it++];
    w = wOfU[u, pr]; x = Log[w];
    a = armsFromW[w];
    base = {Total[a["e"]], SymmetricPolynomial[2, a["e"]]/r8Q[[1]], Total[a["f"]],
      SymmetricPolynomial[2, a["f"]]/r8Q[[7]], SymmetricPolynomial[3, a["f"]]/(r8Q[[7]]^2 r8Q[[6]]), SymmetricPolynomial[4, a["f"]]/(r8Q[[7]]^3 r8Q[[6]]^2 r8Q[[5]]), Total[a["g"]]};
    {S, J, drop, mxl} = rawSJ[x, targ, pr];          (* the final evaluation over the FULL orbits *)
    res = Max[Abs[(S - targ)/sc]];
    nodeDev = Abs[SetPrecision[r8sigma[[3]], pr] - r8rest[[3]]];
    <|"x" -> x, "w" -> w, "lC" -> lC, "it" -> it, "res" -> res, "drop" -> drop, "pr" -> pr, "arms" -> a, "base" -> base, "u" -> u,
     "baseDev" -> Max[Abs[base - 1]], "nodeDev" -> nodeDev, "upper" -> (Max[Abs[base - 1]] <= 1/100 && nodeDev <= 101/100), "maxlog10" -> mxl, "solver" -> "u"|>]];
(* the solver of record: the log-w Newton; if it does not reach the residual 10^-(wp + 4) on the upper sheet, the arm-coefficient Newton *)
fibre[lC0_] := Module[{fp = fibrePoint[lC0]}, If[fp["res"] <= 10^-(r8wp + 4) && TrueQ[fp["upper"]], Append[fp, "solver" -> "x"], fibrePointU[lC0]]];

(* ---------------- the model parameters from the roots ---------------- *)
lamA1[r1_, r2_] := -r1 r2/(r1 + r2)^2;
a2Of[r_List] := Module[{s1 = Total[r], y, al, be, s, c}, y = r/s1; al = y[[1]] y[[2]] + y[[1]] y[[3]] + y[[2]] y[[3]]; be = Times @@ y;
   s = Sqrt[1 - 3 al]; c = (1 - s)/3;
   <|"lamEx" -> (c^2 (1 - 2 c) - be)/s^3, "phi" -> Log[y/(y - c)], "al" -> al, "c" -> c, "s" -> s|>];
a3Of[r_List] := Module[{b = -Total[r], c = SymmetricPolynomial[2, r], dd0 = -SymmetricPolynomial[3, r], e = Times @@ r, I4, J4},
   I4 = 12 e - 3 b dd0 + c^2; J4 = 72 c e + 9 b c dd0 - 27 dd0^2 - 27 e b^2 - 2 c^3; <|"lamEx" -> -(27/64) I4^3/J4^2, "I" -> I4, "J" -> J4|>];
(* the A3 Phi terms: model roots of u^4 - u^3 - lam (lam = lamEx); the matching (of 24) that minimises max_ij |Log((f_i/f_j)/(u_i/u_j))|;
   the cross-ratio of the matched roots is compared with the model's (a Moebius matching exists iff they agree) *)
r8perm4 = Permutations[Range[4]]; r8perm5 = Permutations[Range[5]];
crossR[{a_, b_, c_, dq_}] := ((a - c) (b - dq))/((a - dq) (b - c));
a3Phi[f4_List, lam_] := Module[{u, best = {Infinity}, m, ph},
   u = Module[{z}, z /. NSolve[z^4 - z^3 - lam == 0, z, WorkingPrecision -> Precision[lam]]];
   Do[m = Max[Abs[Flatten[Table[Log[(f4[[i]]/f4[[j]])/(u[[p[[i]]]]/u[[p[[j]]]])], {i, 4}, {j, 4}]]]];
    If[m < best[[1]], best = {m, p}], {p, r8perm4}];
   <|"maxPhi" -> best[[1]], "perm" -> best[[2]], "crossDev" -> Abs[crossR[f4] - crossR[u[[best[[2]]]]]]|>];
(* the A4 Phi terms at p7: v = f/b1 (b1 = sum of the five roots), model roots of u^5 - u^4 + lam; the matching minimising max_i |Log(v_i/u_i)| *)
p7Phi[f_List, lam_] := Module[{v = f/Total[f], u, best = {Infinity}, m, ph, c},
   u = Module[{z}, z /. NSolve[z^5 - z^4 + lam == 0, z, WorkingPrecision -> Precision[lam]]];
   Do[m = Max[Abs[Log[v/u[[p]]]]]; If[m < best[[1]], best = {m, p}], {p, r8perm5}];
   ph = Log[v/u[[best[[2]]]]];
   <|"maxPhi" -> best[[1]], "phi" -> ph, "perm" -> best[[2]]|>];

(* ---------------- p7: the true critical value lambda_c(t) on the RAW fibre ---------------- *)
(* at a fibre point the normalised quintic arm is v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v - bf (v = f/b1); its top double root vS solves
   P'(vS) = 0 near 4/5; the critical value needs bf(lambda) = bfS := the value at vS of v^5 - v^4 + al2 v^3 - al3 v^2 + al4 v: iterate
   lambda_p -> lambda_p bfS/bf (the base data depend on lambda only through O(delta^big)), each step a raw-fibre solve *)
p7crit[] := Module[{Mp = QnumOf[r8Mp["p7"]], lamp, fp, f, b1, al, vv, vS, bf, bfS, it = 0, err = 1, xprev = Automatic},
   lamp = N[256/3125 (1 - (5/4) r8Q[[7]]), r8wp + 30];
   While[err > 10^-(r8wp + 2) && it < 25,
    fp = fibrePointU[lamp/Mp];
    f = fp["arms"]["f"]; b1 = Total[f];
    al = {SymmetricPolynomial[2, f]/b1^2, SymmetricPolynomial[3, f]/b1^3, SymmetricPolynomial[4, f]/b1^4}; bf = Times @@ (f/b1);
    al = SetPrecision[al, r8wp + 30]; bf = SetPrecision[bf, r8wp + 30];
    vS = vv /. FindRoot[5 vv^4 - 4 vv^3 + 3 al[[1]] vv^2 - 2 al[[2]] vv + al[[3]] == 0, {vv, 4/5}, WorkingPrecision -> r8wp + 25];
    bfS = vS^5 - vS^4 + al[[1]] vS^3 - al[[2]] vS^2 + al[[3]] vS;
    err = Abs[bfS/bf - 1]; lamp = lamp bfS/bf; it++];
   <|"lamc" -> lamp, "it" -> it, "err" -> err, "vS" -> vS, "fp" -> fp|>];

(* ---------------- the stored majorants ---------------- *)
r8dat = Association[(# -> Global`pkgGet[r8pins[#][[1]]]) & /@ {"E2E1", "p1", "p8", "E4E5", "E5E6", "E6E7", "E6E7supp", "p7", "p7top"}];
(* the d3-quint DAGs, evaluated by MY evaluator: every head evaluated only inside its domain, +Infinity outside (so a min over branches keeps
   only the valid ones; a sum or product with an invalid part is invalid) *)
r8nI[a_] := NumericQ[a] || a === Infinity;
r8heads = {Global`inv1m[a_?r8nI] :> If[a < 1, 1/(1 - a), Infinity], Global`nlog1m[a_?r8nI] :> If[a < 1, -Log[1 - a], Infinity],
   Global`phiF[a_?r8nI] :> If[a < 1, a/(1 - a), Infinity], Global`invSqrt1m[a_?r8nI] :> If[a < 1, 1/Sqrt[1 - a], Infinity],
   Global`opsInv[a_?r8nI] :> If[a <= 1, 1/(1 + Sqrt[1 - a]), Infinity], Global`sqrtU[a_?r8nI] :> If[a === Infinity, Infinity, Sqrt[a]],
   Global`cbrtU[a_?r8nI] :> If[a === Infinity, Infinity, a^(1/3)], Global`expF[a_?r8nI] :> If[a === Infinity, Infinity, Exp[a]],
   Global`maxF[a__?r8nI] :> Max[a], Global`minF[a__?r8nI] :> Min[a]};
dagEval[dag_, dlv_, yyv_] := Module[{memo = <||>, ev},
   ev[n_] := If[KeyExistsQ[memo, n], memo[n],
     memo[n] = Module[{ex = dag["nodes"][n] /. Global`nd[m_] :> ev[m]},
       ex = (ex /. {Global`dl -> dlv, Global`yy -> yyv}) //. r8heads; If[NumericQ[ex], N[ex, 40], ex]]];
   ev[dag["top"][[1]]]];
fnEval[fn_, y_, dl_] := N[fn[y, dl], 40];
