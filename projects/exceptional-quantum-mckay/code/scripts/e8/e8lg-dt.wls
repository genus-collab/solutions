(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-dt.wls : the weight-3 inner model at the eight doubled-tangency points of the E8 curve, exactly.
   Points: mu0 = w^j, Lambda0 = 2, where the doubled sheet C15 (Lambda = 2 cosh 15x, x = log(mu/mu0), mu0^15 = -1) is
   tangent to the simple sheet C30 (Lambda = 2 cosh 30x); the census (e8lg-f2) finds five critical points there:
   1 twice, 3 or 3' twice, 4' once.  Family along the straight line u = cfpt + s LW.d in character space (the one-jet
   at tau = 0 depends only on the tangent):  P = P0 + s P1 + s^2 P2 + s^3 P3 + ...,  P_k = (1/k!) sum d^k P0 r...r.
   Weights s ~ L ~ ww = x^2.  The framework (every critical value is a canonical coordinate) forces:
     P1 has no terms of weight < 2 (1, x, x^2, L, x^3, xL), and its weight-2 part is (L - 225 ww)(p01 L + p20 ww);
     P2 has no terms of weight < 1 (P2(pt) = 0 and no x term);  P3(pt) enters at weight 3.
   Inner curve:  G(ww, ll) = R0 (ll - 225 ww)^2 (ll - 900 ww) + (ll - 225 ww)(p01 ll + p20 ww) + qL ll + qw ww + P3,
   R0 = (1/6) d_Lambda^3 P0(pt), qL = d_Lambda P2(pt), qw = the x^2-coefficient of P2(pt).  Predictions:
     (a) G(0, ll) = R0 (ll - w^(4').d)(ll - ls)^2  (the 4' critical point sits at sigma = 0; the double root is a node);
     (b) the critical points at ww != 0 have the slopes w^(1).d and w^(3 or 3').d;
     (c) G_ww != 0 at (0, ls) and at (0, w^(4').d).
   All exact in Q(zeta_120); (a) and the vanishing predictions as identities in the eight sector coordinates d, (b) at
   random rational directions d.  Reads e8-group-data.m, curveE8-op.m, e8-hess.m, e8-cubic.m, e8lg-f2-100000000.m.
   Writes e8lg-dt.m.  PASS/FAIL, controls, exit code 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
gd = Get[dataDir <> "/e8-group-data.m"]; cd0 = Get[dataDir <> "/curveE8-op.m"];
hs = Get[dataDir <> "/e8-hess.m"]; cb = Get[dataDir <> "/e8-cubic.m"]; cs = Get[dataDir <> "/e8lg-f2-100000000.m"];
{LW, wch, cyc, irrNames} = {"LW", "wch", "cyclotomic", "irrNames"} /. gd;
{Pe0, dPe0, dPeVars0, d} = {"Pe", "dPe", "dPeVars", "d"} /. cd0;
H = "H" /. hs; C3 = "C3" /. cb; content = "content" /. cs;
redW[e_] := PolynomialRemainder[Expand[e], cyc, w];
atW[poly_, j_] := Module[{cl = CoefficientList[poly, mu]}, redW[Sum[cl[[k + 1]] w^Mod[k j, 120], {k, 0, Length[cl] - 1}]]];
Th[poly_, a_] := Nest[Expand[mu D[#, mu]] &, poly, a];                      (* (mu d/dmu)^a; the x^a coefficient of Q(mu0 e^x) is Th[Q, a](mu0)/a! *)
Hget[i_, j_] := Module[{p = Select[H, #[[1]] == Min[i, j] && #[[2]] == Max[i, j] &]}, p[[1, 3]]];          (* Lambda0 = +2 *)
Cget[i_, j_, k_] := Module[{t = Sort[{i, j, k}], p}, p = Select[C3, #[[1 ;; 3]] == t &]; p[[1, 4]]];
dv = Array[dd, 8]; rv = LW . dv;
wrow[a_] := wch[[a, 2 ;; 9]];                                              (* central character of branch a over the eight sectors *)
slope[a_] := wrow[a] . dv;                                                  (* w^(alpha).d, the slope at Lambda0 = +2 *)
idx[nm_] := Position[irrNames, nm][[1, 1]];
(* the Lambda-derivatives at Lambda = 2 of P and of D_i = d_{u_i} P (i != 3), and D_3 = -d_Lambda P *)
DL[n_] := Sum[(-1)^n (e!/(e - n)!) (-2)^(e - n) Pe0[[e + 1]], {e, n, d}];
DiL[i_, n_] := If[i == 3, -DL[n + 1], Module[{ii = Position[dPeVars0, i][[1, 1]]}, Sum[(-1)^n (e!/(e - n)!) (-2)^(e - n) dPe0[[ii, e + 1]], {e, n, d}]]];
formZero[f_] := Module[{cl = Flatten[CoefficientList[Expand[f], dv]]}, And @@ (redW[#] === 0 & /@ Select[cl, # =!= 0 &])];
dtPts = Select[content, #[[2]] == 2 && #[[3]] === "double component" && #[[4]] === {{15, 2}, {30, 1}} &];
Print[Length[dtPts], " doubled-tangency points C15^2 + C30 at Lambda0 = 2: j = ", dtPts[[All, 1]]];
check["there are eight of them", Length[dtPts] == 8];
SeedRandom[8]; dirs = Table[RandomInteger[{-9, 9}, 8], {3}];
Print["  rational test directions: ", dirs];
w120 = N[Exp[2 Pi I/120], 40];
out = {};
Do[Module[{j = pt[[1]], br = pt[[5]], b3, R0, P1c, pLL, pLw, pww, p01, p20, P2c, qL, qw, P3, G, fib, l4, quo, disc, ls, okA, okB, okC, res, numsl},
   b3 = First[Select[br, MemberQ[{"3", "3'"}, #] &]];
   Print["  point j=", j, ":  branches ", br, "  (the 3-type branch is ", b3, ")"];
   check["j=" <> ToString[j] <> ": the three sheets pass through the point (P0 and its first two Lambda-derivatives vanish there)",
     atW[DL[0], j] === 0 && atW[DL[1], j] === 0 && atW[DL[2], j] === 0];
   R0 = atW[DL[3], j]/6;
   check["j=" <> ToString[j] <> ": R0 = d_Lambda^3 P0/6 is nonzero at the point", R0 =!= 0];
   (* P1 = sum_i r_i D_i; its coefficient of x^a L^b at the point *)
   P1c[a_, b_] := Sum[rv[[i]] atW[Th[DiL[i, b], a], j], {i, 8}]/(a! b!);
   check["j=" <> ToString[j] <> ": P1 has no terms of weight below 2 (1, x, x^2, L, x^3, xL) as linear forms in d",
     And @@ (formZero[P1c @@ #] & /@ {{0, 0}, {1, 0}, {2, 0}, {0, 1}, {3, 0}, {1, 1}})];
   pLL = P1c[0, 2]; pLw = P1c[2, 1]; pww = P1c[4, 0];
   check["j=" <> ToString[j] <> ": the weight-2 part of P1 is (L - 225 ww)(p01 L + p20 ww): pLw = -pww/225 - 225 pLL as linear forms",
     formZero[pLw + pww/225 + 225 pLL]];
   check["j=" <> ToString[j] <> ": the weight-2 part of P1 is not identically zero", ! formZero[pLL] || ! formZero[pww]];
   p01 = pLL; p20 = -pww/225;
   (* P2: coefficients from the Hessian (Lambda = 2) and its Lambda-derivative -C_{3ij} *)
   P2c[a_, 0] := (1/2) Sum[rv[[i]] rv[[k]] atW[Th[Hget[i, k], a], j], {i, 8}, {k, 8}]/a!;
   P2c[a_, 1] := -(1/2) Sum[rv[[i]] rv[[k]] atW[Th[Cget[3, i, k], a], j], {i, 8}, {k, 8}]/a!;
   check["j=" <> ToString[j] <> ": P2 has no terms of weight below 1 (P2(pt) = 0 and no x term) as quadratic forms in d",
     formZero[P2c[0, 0]] && formZero[P2c[1, 0]]];
   qL = P2c[0, 1]; qw = P2c[2, 0];
   P3 = (1/6) Sum[rv[[i]] rv[[k]] rv[[l]] atW[Cget[i, k, l], j], {i, 8}, {k, 8}, {l, 8}];
   G = R0 (ll - 225 ww)^2 (ll - 900 ww) + (ll - 225 ww) (p01 ll + p20 ww) + qL ll + qw ww + P3;
   (* (a) the sigma = 0 fibre *)
   fib = Expand[G /. ww -> 0]; l4 = slope[idx["4'"]];
   okA = formZero[fib /. ll -> l4];
   quo = PolynomialQuotient[fib, ll - l4, ll];
   disc = Expand[Coefficient[quo, ll, 1]^2 - 4 Coefficient[quo, ll, 2] Coefficient[quo, ll, 0]];
   okA = okA && formZero[disc];
   ls = -Coefficient[quo, ll, 1]/(2 Coefficient[quo, ll, 2]);
   check["j=" <> ToString[j] <> ": (a) G(0, ll) = R0 (ll - w^(4').d)(ll - ls)^2 as an identity in d (the 4' point at sigma = 0, a node at ls)", okA];
   check["j=" <> ToString[j] <> ": control: G(0, ll) does not vanish at ll = w^(5).d (a wrong branch fails (a))", ! formZero[fib /. ll -> slope[idx["5"]]]];
   (* (b) the critical points at ww != 0, at the rational directions: the resultant in ww of G and G_ww has the roots w^(1).d and w^(b3).d *)
   okB = True; okC = True; res = {};
   Do[Module[{Gd = G /. Thread[dv -> dr], Rs, l1, l3, Gw},
      Rs = Resultant[Gd, D[Gd, ww], ww]; Rs = Collect[Rs, ll, redW];
      l1 = redW[slope[idx["1"]] /. Thread[dv -> dr]]; l3 = redW[slope[idx[b3]] /. Thread[dv -> dr]];
      okB = okB && redW[Rs /. ll -> l1] === 0 && redW[Rs /. ll -> l3] === 0;
      Gw = D[Gd, ww];
      okC = okC && redW[Gw /. {ww -> 0, ll -> redW[ls /. Thread[dv -> dr]]}] =!= 0 && redW[Gw /. {ww -> 0, ll -> redW[l4 /. Thread[dv -> dr]]}] =!= 0;
      AppendTo[res, {dr, Exponent[Rs, ll]}]], {dr, dirs}];
   check["j=" <> ToString[j] <> ": (b) at the three rational directions the critical slopes at ww != 0 include w^(1).d and w^(" <> b3 <> ").d exactly", okB];
   check["j=" <> ToString[j] <> ": (c) G_ww is nonzero at the node (0, ls) and at the 4' point (0, w^(4').d) at the three directions", okC];
   (* (d) the inner cubic has a second singular point, so it is reducible: test the line through the sigma = 0 node with
      one of the two asymptotic directions, ll = ls + m ww, m in {225, 900}; then the conic factor, its quadratic part
      (parabola iff a perfect square) and the roots of its discriminant in ll as a polynomial in ww (the branch points of
      sigma = sqrt(ww) on the conic: the sigma-curve is rational iff a root is 0 or infinite or they coincide) *)
   Do[Module[{Gd = G /. Thread[dv -> dr], lsd = redW[ls /. Thread[dv -> dr]], divs, mline, con, quadPart, disc, dcl, dr2, isSq},
      (* the projective cubic is singular at infinity in the direction ll = 225 ww (the weight-2 part of P1 is divisible by
         ll - 225 ww), so a line factor has direction 225 and passes through one of the two points over ww = 0 *)
      divs = Select[{{225, lsd, "ls (the node)"}, {225, redW[l4 /. Thread[dv -> dr]], "w^(4').d (the 4' point)"}, {900, lsd, "ls, direction 900"}},
        Module[{rr = PolynomialRemainder[Gd, ll - #[[2]] - #[[1]] ww, ll]}, And @@ (redW[#] === 0 & /@ Select[Flatten[CoefficientList[Expand[rr], ww]], # =!= 0 &])] &];
      Print["    j=", j, " d=", dr, ": the line ll = c + m ww divides the inner cubic for (m, c) = ", divs[[All, {1, 3}]]];
      If[Length[divs] == 1,
       mline = divs[[1, 1]]; con = PolynomialQuotient[Gd, ll - divs[[1, 2]] - mline ww, ll];
       con = Collect[Expand[con], {ll, ww}, redW];
       quadPart = Sum[Coefficient[Coefficient[con, ll, a], ww, 2 - a] ll^a ww^(2 - a), {a, 0, 2}];
       isSq = redW[Coefficient[quadPart, ll, 1]^2 - 4 Coefficient[quadPart, ll, 2] Coefficient[quadPart, ww, 2]] === 0;
       disc = Collect[Expand[Coefficient[con, ll, 1]^2 - 4 Coefficient[con, ll, 2] Coefficient[con, ll, 0]], ww, redW];
       dcl = CoefficientList[disc, ww];
       dr2 = ww /. NSolve[(disc /. w -> w120) == 0, ww, WorkingPrecision -> 30];
       Print["      conic: quadratic part = ", istr[quadPart /. w -> Exp[2 Pi I/120] // N], ";  a parabola (perfect square): ", isSq,
         ";  discriminant in ll: degree ", Length[dcl] - 1, " in ww, roots ", N[dr2, 8], "  (sigma-curve rational iff a root is 0, infinite or double)"]]],
     {dr, dirs[[1 ;; 1]]}];
   (* numerical picture at the first direction: all critical points of ll on the inner curve, matched to the nine slopes *)
   numsl = Module[{Gd = G /. Thread[dv -> dirs[[1]]] /. w -> w120, sols, sl},
     sols = NSolve[{Gd == 0, D[Gd, ww] == 0}, {ww, ll}, WorkingPrecision -> 40];
     sl = Table[{N[ww /. s, 6], N[ll /. s, 8], Module[{v = Table[N[slope[a] /. Thread[dv -> dirs[[1]]] /. w -> w120, 30], {a, 9}], k}, k = Ordering[Abs[v - (ll /. s)], 1][[1]]; {irrNames[[k]], N[Abs[v[[k]] - (ll /. s)], 3]}]}, {s, sols}];
     sl];
   Print["    critical points (ww, ll) of the inner curve at d = ", dirs[[1]], " with the nearest branch slope: ", numsl];
   Print["    the sigma = 0 fibre: 4' at ll = w^(4').d, node at ls = ", N[ls /. Thread[dv -> dirs[[1]]] /. w -> w120, 8]];
   AppendTo[out, {j, b3, R0, p01, p20, qL, qw, P3, ls}]],
  {pt, dtPts}];
check["control: adding 1 to P3 breaks (a) at the first point",
  Module[{o = out[[1]], fib, l4, quo, disc}, fib = o[[3]] ll^3 + o[[4]] ll^2 + o[[6]] ll + o[[8]] + 1; l4 = slope[idx["4'"]];
   ! formZero[fib /. ll -> l4]]];
Put[{"model" -> out, "note" -> "entries {j, 3-type branch, R0, p01, p20, qL, qw, P3(pt), ls}, forms in dd[1..8] over Q(w); G = R0 (ll - 225 ww)^2 (ll - 900 ww) + (ll - 225 ww)(p01 ll + p20 ww) + qL ll + qw ww + P3"},
  outDir <> "/e8lg-dt.m"];
Print["done in ", tm[], " s"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
