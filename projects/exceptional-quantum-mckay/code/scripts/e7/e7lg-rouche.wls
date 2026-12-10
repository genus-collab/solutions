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
(* e7lg-rouche.wls -- explicit ROUCHE lower bound on the radius of analyticity in eps of the three collision
   sheets C12, C4 (Lambda_0 = +2) and C6 (Lambda_0 = -2) of the type-E7 mirror curve, uniformly on the pinch
   window W = [V_0/2, 2 V_0] and on the 18 directions of K used in e7lg-unif run 4.

   EVALUATOR.  The validated one of e7lg-detect.wls / e7lg-search.wls: numeric substitution into curveE7-raw.m
   (never Expand, never Together), CoefficientList in lambda.  It is applied here in two stages for speed: the
   seven characters u(eps^2 d) are substituted first (Plus auto-collects the monomials in mu and lambda, leaving a
   4 x 57 numeric coefficient matrix), and mu = I Exp[eps V] afterwards, so every V and both signs +-eps come free.
   Stage "limit" checks the two-stage form against the one-stage original.

   OBJECTS.  Lambda = -lambda,  mu = I Exp[eps V],  tau = eps^2 d,  Lambda = Lambda_0 + eps^2 Phi.
     F(Phi; eps,V,d) := eps^(-2 wmin) P(Lambda_0 + eps^2 Phi, I Exp[eps V]; eps^2 d),  wmin = 4 (L0 = 2), 3 (L0 = -2).
     F is a cubic in Phi with coefficients f_j = eps^(2j - 2wmin) b_j,  b_j = sum_k cl_k (-1)^k C(k,j) L0^(k-j),
     cl_k the lambda-coefficients of P.  F is entire in eps and F(., eps = 0) = F_0 is the model
        L0 = +2 : F_0 = 256 V^4 (Phi - Phi12)(Phi - Phi4),  Phi12 = 144 V^2 + j1/V^2,  Phi4 = 16 V^2 + j2/V^2,
                  j1 = (a+b+2c)^2/16,  j2 = (a+b-2c)^2/16,  sep = Phi12 - Phi4 = 128 V^2 + c(a+b)/(2 V^2)
        L0 = -2 : F_0 = 1024 V^4 (Phi - Phi6),  Phi6 = -36 V^2 - (a-b)^2/(8 V^2)
                  [the task wrote the Phi-free factor as 128 V; stage "limit" finds 128 V^2 -- see model[]].
     G := F - F_0 (entire, G(eps = 0) = 0).  Circle: centre the model root of our sheet, radius r
     (r = sep/2 at L0 = 2, r = |Phi6|/2 at L0 = -2).  m := min over the circle of |F_0|
     (= 64 V^4 sep^2 at L0 = 2, = 1024 V^4 r at L0 = -2).  M_G(R) := max over |eps| = R and Phi on the circle of |G|.
     SCHWARZ: |G(eps)| <= (|eps|/R) M_G(R) for |eps| <= R.
     ROUCHE: exactly one (simple) root of F in the disc, hence our sheet analytic, for
              |eps| < R_eff(R) := min(R, R m / M_G(R)).
     The cap at R is forced -- Schwarz says nothing outside the disc it is applied on.  R m/M_G(R) is
     non-increasing in R (maximum principle for G/eps), so the best grid value is a lower bound on the fixed point
     Rstar = Rstar m / M_G(Rstar), which is the optimum.  Both R m/M_G(R) (uncapped) and R_eff are reported.

   SAMPLING.  The Phi-circle maximum of the cubic G is EXACT (critical points of |G|^2 on the circle, degree-6
   polynomial), floored by 64 samples.  The eps-circle maximum is over NN equispaced samples (NN = 16 at the
   reference point, 24 in the window), with a doubling check reported.

   STAGES:  limit | ref | window FROM TO | summary.     PASS/FAIL per check; exit 1 on any failure.          *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nPass = 0; nFail = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
f6[x_] := ToString[InputForm[N[x, 6]]];
f10[x_] := ToString[InputForm[N[x, 10]]];
f16[x_] := ToString[InputForm[N[x, 16]]];

args = Rest[$ScriptCommandLine];
stage = If[Length[args] >= 1, args[[1]], "limit"];
PREC = If[stage === "limit", 150, 80];
dir = pkgData <> "/";
Print["=== e7lg-rouche.wls   stage = ", stage, "   args = ", Rest[args], "   working precision = ", PREC];

Praw = Get[dir <> "e7lg/curveE7-raw.m"];
Print["[", tm[], " s] curveE7-raw.m: ", LeafCount[Praw], " leaves (never expanded)"];
data = Get[dir <> "e7/e7-group-data.m"]; {Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
orbF = Get[dir <> "e7/e7-orbits.m"]; orbs = "orbits" /. orbF; roots7 = "roots" /. orbF;
zzNum = N[Exp[I Pi/24], PREC];
mvOf[dT_] := N[(Minv . Join[{0, 0, 0, 0}, dT]) /. w -> zzNum, PREC];

(* the seven fundamental characters at tau = sv d.  Verbatim from e7lg-search.wls / e7lg-adjud.wls, the
   direction entering through mv = mvOf[d]. *)
chars[sv_, mv_] := Module[{ps, pp, P133, y576, e1, e2, e3, e4, E2, p1sq, zz = zzNum, lin},
  lin[wt_] := (Cart . wt) . mv;
  ps[ws_, kk_] := Sum[zz^Mod[-kk (wt . marks), 48] Exp[kk sv lin[wt]], {wt, ws}];
  pp = Table[ps[orbs[[6]], kk], {kk, 4}]; P133 = {ps[roots7, 1] + 7, ps[roots7, 2] + 7}; y576 = ps[orbs[[7]], 1];
  p1sq = pp[[1]]^2; e1 = pp[[1]]; e2 = (p1sq - pp[[2]])/2;
  e3 = (p1sq pp[[1]] - 3 pp[[1]] pp[[2]] + 2 pp[[3]])/6;
  e4 = (p1sq^2 - 6 p1sq pp[[2]] + 3 pp[[2]]^2 + 8 pp[[1]] pp[[3]] - 6 pp[[4]])/24;
  E2 = (P133[[1]]^2 - P133[[2]])/2;
  N[{P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}, PREC]];
uOf[ev_, mv_] := Prepend[chars[N[ev^2, PREC], mv], 1];

(* ---- evaluators ------------------------------------------------------------------------------------ *)
(* ONE-STAGE (the validated original): numeric mu and u together, CoefficientList in lambda -> {cl_0..cl_3} *)
cubic1[muv_, uFull_] := Module[{e, cl},
  e = Praw /. Prepend[Table[u[i] -> uFull[[i + 1]], {i, 0, 7}], \[Mu] -> muv];
  cl = CoefficientList[e, \[Lambda]];
  If[Length[cl] =!= 4, $Failed, cl]];
(* TWO-STAGE: u first -> 4 x 57 numeric matrix in (lambda, mu); then mu by a dot product *)
coefMat[uFull_] := Module[{e, cm},
  e = Praw /. Table[u[i] -> uFull[[i + 1]], {i, 0, 7}];
  cm = CoefficientList[e, {\[Lambda], \[Mu]}];
  If[Length[cm] =!= 4, Return[$Failed]];
  PadRight[#, 57] & /@ cm];
cubic2[cm_, muv_] := cm . Table[muv^n, {n, 0, 56}];

(* Phi-coefficients f_0..f_3 of F = eps^(-2 wmin) P(lambda = -(L0 + eps^2 Phi)) from the lambda-coefficients *)
Fcoefs[cl_, L0_, wmin_, ev_] :=
  Table[ev^(2 j - 2 wmin) Sum[cl[[k + 1]] (-1)^k Binomial[k, j] L0^(k - j), {k, j, 3}], {j, 0, 3}];

(* ---- sheets, model, circle ------------------------------------------------------------------------- *)
sheets = <|
  "C12" -> <|"L0" -> 2, "wmin" -> 4, "kp" -> 144, "jOf" -> Function[{a, b, c}, (a + b + 2 c)^2/16]|>,
  "C4"  -> <|"L0" -> 2, "wmin" -> 4, "kp" -> 16,  "jOf" -> Function[{a, b, c}, (a + b - 2 c)^2/16]|>,
  "C6"  -> <|"L0" -> -2, "wmin" -> 3, "kp" -> -36, "jOf" -> Function[{a, b, c}, -(a - b)^2/8]|>|>;
sheetNames = {"C12", "C4", "C6"};
V0of[nm_, dT_] := N[(sheets[nm]["jOf"] @@ dT)/sheets[nm]["kp"], PREC]^(1/4);

(* model F_0 (Phi-coefficient list), circle centre c and radius r = rfac * sep (L0 = 2) or rfac * |Phi6| (L0 = -2),
   and m = min over the circle of |F_0| (exact for these circles) *)
model[nm_, Vv_, dT_, rfac_: 1/2] := Module[{a, b, c, j1, j2, P12, P4, sep, P6, r, cc, oth, L0 = sheets[nm]["L0"]},
  {a, b, c} = dT; j1 = (a + b + 2 c)^2/16; j2 = (a + b - 2 c)^2/16;
  If[L0 == 2,
    P12 = 144 Vv^2 + j1/Vv^2; P4 = 16 Vv^2 + j2/Vv^2; sep = P12 - P4; r = rfac sep;
    {cc, oth} = If[nm === "C12", {P12, P4}, {P4, P12}];
    <|"F0" -> {256 Vv^4 P12 P4, -256 Vv^4 (P12 + P4), 256 Vv^4, 0}, "c" -> cc, "r" -> r,
      "m" -> 256 Vv^4 r (sep - r), "sep" -> sep, "other" -> oth|>,
    (* The task statement wrote the Phi-free factor as 128 V, i.e. F_0 = 1024 V^3 (Phi - Phi6).  Stage "limit"
       finds the eps -> 0 limit of F to be 1024 V^4 (Phi - Phi6): the Phi-free factor is 128 V^2 (a factor
       V^3 Phi would be a weight-2.5 term, below the weight-3 floor at Lambda_0 = -2).  The root is unchanged;
       only the normalisation, hence m, differs.  The corrected model is used and its limit is certified. *)
    P6 = -36 Vv^2 - (a - b)^2/(8 Vv^2); r = rfac Abs[P6];
    <|"F0" -> {-1024 Vv^4 P6, 1024 Vv^4, 0, 0}, "c" -> P6, "r" -> r, "m" -> 1024 Abs[Vv]^4 r,
      "sep" -> None, "other" -> None|>]];
numMin[md_] := Min[Table[Abs[md["F0"] . Table[(md["c"] + md["r"] Exp[2 Pi I k/720])^j, {j, 0, 3}]], {k, 0, 719}]];

(* coefficients in z of g(c + r z) for a cubic g given by its Phi-coefficients *)
shiftScale[g_, c_, r_] := Table[Sum[g[[j + 1]] Binomial[j, mm] c^(j - mm) r^mm, {j, mm, 3}], {mm, 0, 3}];
zSamp = N[Table[Exp[2 Pi I k/64], {k, 0, 63}], PREC];
(* EXACT maximum of |h(z)| over |z| = 1 for a cubic h: critical points of |h|^2 (a degree-6 self-inversive
   polynomial, located at machine precision -- the value is stationary there so that costs nothing), evaluated
   at full precision, floored by 64 equispaced samples. *)
zSampPows = Table[{1, z, z^2, z^3}, {z, zSamp}];
(* roots of c0 + c1 z + ... + cn z^n with machine coefficients, by the companion matrix *)
polyRoots[c_] := Module[{cc = c, n, M},
  If[Max[Abs[cc]] == 0., Return[{}]];
  cc = cc/Max[Abs[cc]];
  While[Length[cc] > 1 && Abs[Last[cc]] < 10^-13, cc = Most[cc]];
  n = Length[cc] - 1; If[n < 1, Return[{}]];
  M = Table[If[j == i - 1, 1., 0.], {i, n}, {j, n}];
  M[[All, n]] = -Most[cc]/Last[cc];
  Eigenvalues[M]];
maxCircle[h_] := Module[{hn = N[h], a, cp, cands},
  a[mm_] := Sum[hn[[j + 1]] Conjugate[hn[[j - mm + 1]]], {j, Max[0, mm], Min[3, 3 + mm]}];
  cp = Table[mm a[mm], {mm, -3, 3}];
  cands = Select[polyRoots[cp], Abs[Abs[#] - 1] < 10^-4 &];
  Max[Join[Abs[zSampPows . h], Abs[h . {1, #, #^2, #^3}] & /@ (SetPrecision[#/Abs[#], PREC] & /@ cands)]]];

(* ---- M_G on the circle |eps| = R for a list of targets {nm, V} at direction dT, NN samples (even) -------
   Sample -eps shares eps^2 with +eps, so one character substitution serves two samples and every target.    *)
MGcircle[R_, NN_, dT_, targets_, rfac_: 1/2, phase_: 0] := Module[{mv = mvOf[dT], mx, cm, ek, uv, mds, L0s, wms},
  mds = model[#[[1]], #[[2]], dT, rfac] & /@ targets;
  L0s = sheets[#[[1]]]["L0"] & /@ targets; wms = sheets[#[[1]]]["wmin"] & /@ targets;
  mx = Table[0, {Length[targets]}];
  Do[ek = N[R Exp[2 Pi I (k + phase)/NN], PREC];
     uv = uOf[ek, mv]; cm = coefMat[uv];
     If[cm === $Failed, Print["coefMat FAILED at eps = ", f6[ek]]; Exit[2]];
     Do[Module[{ev = sg ek, Vv = targets[[it, 2]], md = mds[[it]], cl, fc, gc, hz, v},
        cl = cubic2[cm, I Exp[ev Vv]];
        fc = Fcoefs[cl, L0s[[it]], wms[[it]], ev];
        gc = fc - md["F0"];
        hz = shiftScale[gc, md["c"], md["r"]];
        v = maxCircle[hz];
        If[v > mx[[it]], mx[[it]] = v]],
       {it, Length[targets]}, {sg, {1, -1}}],
     {k, 0, NN/2 - 1}];
  mx];

(* F at one eps (two-stage evaluator), its three Phi-roots, and the count inside the disc *)
FcAt[nm_, ev_, Vv_, dT_] := Module[{cm = coefMat[uOf[ev, mvOf[dT]]], cl},
  cl = cubic2[cm, I Exp[ev Vv]];
  Fcoefs[cl, sheets[nm]["L0"], sheets[nm]["wmin"], ev]];
rootsPhi[fc_] := ph /. Quiet[NSolve[fc . {1, ph, ph^2, ph^3} == 0, ph, WorkingPrecision -> Max[30, PREC - 20]]];
countIn[rts_, c_, r_] := Count[rts, z_ /; Abs[z - c] < r];
(* max over the circle of |G| and of |G| - |F_0| at one eps *)
GonCircle[nm_, ev_, Vv_, dT_, rfac_: 1/2] := Module[{md = model[nm, Vv, dT, rfac], fc, gc, hz, hF, mxG, mxDiff, zs},
  fc = FcAt[nm, ev, Vv, dT]; gc = fc - md["F0"];
  hz = shiftScale[gc, md["c"], md["r"]]; hF = shiftScale[md["F0"], md["c"], md["r"]];
  mxG = maxCircle[hz];
  zs = N[Table[Exp[2 Pi I k/720], {k, 0, 719}], PREC];
  mxDiff = Max[Table[Abs[hz . Table[z^j, {j, 0, 3}]] - Abs[hF . Table[z^j, {j, 0, 3}]], {z, zs}]];
  {mxG, mxDiff, md}];

(* the compact subcone K and the 18 directions of e7lg-unif run 4 *)
gridK = Flatten[Table[{aa, bb, cc}, {aa, {2, 3, 4}}, {bb, {1, 3/2}}, {cc, {1/4, 1/2, 1}}], 2];
inK[{a_, b_, c_}] := And @@ (# >= 1/4 & /@ {a - b, a + b + 2 c, a + b - 2 c, c (a + b)});
dref = {3, 1, 1/4};
rhoRef = 131044171213/10^12;                                  (* known radius at the C12 reference point *)
epsStar = SetPrecision[12908023955666962508/10^20 - 2260235750804822627/10^20 I, PREC];

(* ================================================================================================== *)
If[stage === "limit",
 Module[{pts, epsL = {10^-2, 10^-3, 10^-4, 10^-5}, mv = mvOf[dref], t1, t2, cmA, cmB, cl1, cl2, rel, uv, tt},
  Print[""]; Print["===== L0. directions and evaluator consistency ====="];
  check["the 18 grid directions all lie in K = {a-b, a+b+2c, a+b-2c, c(a+b) >= 1/4}",
   Length[gridK] == 18 && And @@ (inK /@ gridK)];
  check["the reference direction (3,1,1/4) is grid direction 7", gridK[[7]] === dref];
  uv = uOf[N[1/100, PREC], mv];
  {t1, cmA} = AbsoluteTiming[coefMat[uv]];
  {t2, cl1} = AbsoluteTiming[cubic1[I Exp[N[1/100, PREC] V0of["C12", dref]], uv]];
  cl2 = cubic2[cmA, I Exp[N[1/100, PREC] V0of["C12", dref]]];
  rel = Max[Abs[cl1 - cl2]/Abs[cl1]];
  Print["    one-stage cubic  = ", f10[cl1]];
  Print["    two-stage cubic  = ", f10[cl2], "   max rel diff = ", f6[rel]];
  Print["    cost: two-stage matrix ", Round[t1, 0.01], " s (PREC ", PREC, "),  one-stage ", Round[t2, 0.01], " s"];
  check["L0: the two-stage evaluator reproduces the one-stage validated evaluator to 1e-40", rel < 10^-40];
  check["L0: the coefficient matrix is 4 x 57 and its cubic has a nonzero leading coefficient",
   Dimensions[cmA] === {4, 57} && cl2[[4]] != 0];
  {tt, cmB} = AbsoluteTiming[coefMat[SetPrecision[uv, 80]]];
  Print["    cost of one character substitution at 80 digits: ", Round[tt, 0.01], " s"];
  Print["    two-stage cubic at 80 digits vs 150: max rel diff = ",
    f6[Max[Abs[cubic2[cmB, I Exp[N[1/100, 80] V0of["C12", dref]]] - cl2]/Abs[cl2]]]];

  (* the eps -> 0 limits, sheet by sheet *)
  pts = {{"C12", "V = V_0", 1}, {"C12", "V = V_0/4 (reference)", 1/4}, {"C4", "V = V_0", 1}, {"C6", "V = V_0", 1}};
  Do[Module[{nm = p[[1]], Vv, md, tab, devs, ratios, slopes, ext, extdev, wrongdev, wmin, L0, fcs, rts, b0s},
    nm = p[[1]]; L0 = sheets[nm]["L0"]; wmin = sheets[nm]["wmin"];
    Vv = V0of[nm, dref] p[[3]];
    md = model[nm, Vv, dref];
    Print[""]; Print["===== L1. ", nm, " at d = (3,1,1/4), ", p[[2]], " = ", f10[Vv], " :  F -> F_0 as eps -> 0 ====="];
    Print["    model F_0 coefficients {f_0, f_1, f_2, f_3} = ", f10[md["F0"]]];
    Print["    model root(s): centre = ", f10[md["c"]], If[md["other"] === None, "", "  other = " <> f10[md["other"]]],
      "   r = ", f10[md["r"]], "   m = ", f10[md["m"]]];
    fcs = Table[Module[{ev = N[e, PREC], cl},
       cl = cubic1[I Exp[ev Vv], uOf[ev, mv]];
       {Fcoefs[cl, L0, wmin, ev], Table[Sum[cl[[k + 1]] (-1)^k Binomial[k, j] L0^(k - j), {k, j, 3}], {j, 0, 3}]}],
      {e, epsL}];
    Do[Print["    eps = ", f6[epsL[[i]]], " :  F coefficients = ", f10[fcs[[i, 1]]]], {i, Length[epsL]}];
    devs = Table[Max[Abs[fcs[[i, 1]] - md["F0"]]]/Max[Abs[md["F0"]]], {i, Length[epsL]}];
    ratios = Table[devs[[i]]/devs[[i + 1]], {i, Length[epsL] - 1}];
    Print["    relative deviation from the model: ", f6[devs], "   ratios per decade: ", f6[ratios]];
    slopes = Table[Table[Log10[Abs[fcs[[i, 2, j + 1]]]/Abs[fcs[[i + 1, 2, j + 1]]]], {j, 0, 3}], {i, 2, Length[epsL] - 1}];
    Print["    power of eps in b_j = eps^(2 wmin - 2 j) f_j : log10 slopes {b_0,b_1,b_2,b_3} per decade = ", f6[slopes],
      "   (expected >= ", 2 wmin - 2 Range[0, 3], ", equality where f_j(0) != 0)"];
    ext = (10 fcs[[4, 1]] - fcs[[3, 1]])/9;
    extdev = Max[Abs[ext - md["F0"]]]/Max[Abs[md["F0"]]];
    Print["    Richardson extrapolation from eps = 1e-4, 1e-5 (linear correction removed): rel dev = ", f6[extdev]];
    wrongdev = Max[Abs[fcs[[4, 1]] - (200/256) md["F0"]]]/Max[Abs[md["F0"]]];
    If[nm === "C6",
     Print["    C6 normalisation: extrapolated f_1(0) = ", f10[ext[[2]]], "   1024 V^3 (task's 128 V factor) = ", f10[1024 Vv^3],
       "   1024 V^4 (128 V^2 factor) = ", f10[1024 Vv^4], "   ratio f_1(0)/(1024 V^3) = ", f10[ext[[2]]/(1024 Vv^3)], " = V ?  V = ", f10[Vv]];
     Print["    C6 root from the limit: -f_0(0)/f_1(0) = ", f10[-ext[[1]]/ext[[2]]], "   model Phi6 = ", f10[md["c"]]];
     check["C6: the eps -> 0 limit of F is 1024 V^4 (Phi - Phi6), NOT 1024 V^3 (Phi - Phi6): the ratio f_1(0)/(1024 V^3) equals V to 1e-7",
      Abs[ext[[2]]/(1024 Vv^3)/Vv - 1] < 10^-7];
     check["C6: the model root Phi6 = -36 V^2 - (a-b)^2/(8 V^2) is confirmed by the limit to 1e-7",
      Abs[-ext[[1]]/ext[[2]]/md["c"] - 1] < 10^-7]];
    check[nm <> " " <> p[[2]] <> ": F(eps) -> F_0 -- relative deviation " <> f6[devs[[4]]] <> " at eps = 1e-5, decreasing "
      <> "by >= 5x per decade (so F is O(1): the power eps^(-" <> ToString[2 wmin] <> ") is right and the model is the limit)",
     devs[[4]] < 10^-3 && And @@ (# > 5 & /@ ratios)];
    check[nm <> " " <> p[[2]] <> ": the extrapolated limit agrees with the model to 1e-7", extdev < 10^-7];
    check[nm <> " " <> p[[2]] <> " NON-VACUOUS: a wrong prefactor (200 for 256) is rejected, deviation " <> f6[wrongdev],
     wrongdev > 1/20];
    If[nm === "C12" && p[[3]] == 1/4,
     rts = rootsPhi[fcs[[2, 1]]];
     Print["    roots of F at eps = 1e-3 (compare e7lg-search probe: 216.824 + 2.811 I, 130.747 - 1.706 I, -4.0e6): ", f10[rts]];
     check["reference point: the roots of F at eps = 1e-3 reproduce the e7lg-search probe values",
      Min[Abs[rts - (216823932570569914668/10^18 + 28107137590984566202/10^19 I)]] < 10^-6 &&
      Min[Abs[rts - (130747348238649345757/10^18 - 17057334265338821227/10^19 I)]] < 10^-6];
     Print["    O(eps) drift of the C12 root: (root(1e-3) - Phi12)/1e-3 = ",
       f6[(First[SortBy[rts, Abs[# - md["c"]] &]] - md["c"])/10^-3], "  vs r = sep/2 = ", f6[md["r"]]]]],
   {p, pts}];
  ];
 ];

(* ================================================================================================== *)
If[stage === "ref",
 Module[{nm = "C12", V0, Vv, md, m, mnum, Rgrid, NN = 16, rows, ib, Rb, MGb, Reff, Runc, MG32, cnt, rts, fc, sep,
   ws, mW, mTrue, rowsW, ibW, RbW, ReffW, gd, mxHalf},
  V0 = V0of[nm, dref]; Vv = V0/4; md = model[nm, Vv, dref]; m = md["m"]; sep = md["sep"];
  Print[""]; Print["===== R1. reference point: C12, d = (3,1,1/4), V = V_0/4 ====="];
  Print["    V_0 = ", f10[V0], "   V = ", f10[Vv], "   Phi12 = ", f10[md["c"]], "   Phi4 = ", f10[md["other"]],
    "   sep = ", f10[sep], "   r = sep/2 = ", f10[md["r"]]];
  mnum = numMin[md];
  Print["    m = 64 V^4 sep^2 = ", f10[m], "   numeric min of |F_0| over 720 circle points = ", f10[mnum]];
  check["R1: min |F_0| on the circle is 64 V^4 sep^2 (numeric agreement to 1e-8)", Abs[mnum/m - 1] < 10^-8];
  Rgrid = {1/200, 11/2000, 1/100, 1/50, 1/20, 1/10, 3/20, 1/5, 3/10};
  Print["    M_G(R) from ", NN, " equispaced samples on |eps| = R; Phi-circle maximum exact.  Grid extended below 0.02:"];
  Print["    R m/M_G(R) is non-increasing, so the optimum is the fixed point R = R m/M_G(R), which sits near 0.005 here."];
  rows = Table[Module[{MG, t},
     {t, MG} = AbsoluteTiming[MGcircle[R, NN, dref, {{nm, Vv}}][[1]]];
     Print["    R = ", f6[R], "   M_G(R) = ", f10[MG], "   M_G/R = ", f10[MG/R], "   R m/M_G = ", f10[R m/MG],
       "   R_eff = min(R, R m/M_G) = ", f10[Min[R, R m/MG]], "   [", Round[t, 0.1], " s]"];
     {R, MG, R m/MG, Min[R, R m/MG]}], {R, Rgrid}];
  check["R1: M_G(R)/R is non-decreasing in R (maximum principle for G/eps; a numerical consistency check)",
   And @@ Table[rows[[i + 1, 2]]/rows[[i + 1, 1]] >= (1 - 10^-6) rows[[i, 2]]/rows[[i, 1]], {i, Length[rows] - 1}]];
  ib = First[Ordering[rows[[All, 4]], -1]]; Rb = rows[[ib, 1]]; MGb = rows[[ib, 2]]; Reff = rows[[ib, 4]]; Runc = rows[[ib, 3]];
  Print[""]; Print["    BEST: R = ", f6[Rb], "   R_bound (uncapped R m/M_G) = ", f10[Runc], "   R_eff = ", f10[Reff]];
  (* sampling check: the same number of samples on a grid rotated by HALF a step shares no point with the original *)
  MG32 = MGcircle[Rb, NN, dref, {{nm, Vv}}, 1/2, 1/2][[1]];
  Print["    sampling check at R = ", f6[Rb], ": M_G from ", NN, " samples rotated by half a step = ", f10[MG32],
    "   rel change = ", f6[MG32/MGb - 1], "   (the first sample grid has its maximum at a sample; this one has none in common)"];
  check["R1: a half-step-rotated eps-sample grid changes M_G by less than 2e-3 (sampling error of the eps-circle maximum)",
   Abs[MG32/MGb - 1] < 2 10^-3];

  Print[""]; Print["===== CONTROL (a): the known radius rho = ", f10[rhoRef], " at this point ====="];
  Print["    R_eff = ", f10[Reff], "   rho/R_eff = ", f10[rhoRef/Reff], "   (uncapped: rho/(R m/M_G) = ", f10[rhoRef/Runc], ")"];
  check["CONTROL (a): R_eff <= rho -- a Rouche bound above the true radius is impossible", Reff <= rhoRef];
  check["CONTROL (a): every grid value of R m/M_G(R) is <= rho as well (it must be: M_G(R)/R >= m/rho for R >= rho)",
   And @@ (#[[3]] <= rhoRef & /@ Select[rows, #[[1]] >= rhoRef &]) || Length[Select[rows, #[[1]] >= rhoRef &]] == 0];

  Print[""]; Print["===== CONTROL (b): direct root counts in the Phi-disc ====="];
  cnt = Table[Module[{ev = N[9/10 Reff Exp[I th], PREC], rr},
     rr = rootsPhi[FcAt[nm, ev, Vv, dref]];
     {th, countIn[rr, md["c"], md["r"]], Min[Abs[rr - md["c"]]]/md["r"]}], {th, Join[{Arg[epsStar]}, Range[0, 7] Pi/4]}];
  Print["    |eps| = 0.9 R_eff = ", f6[9/10 Reff], " on 9 rays (arg eps*, then 0..315 deg): {arg, count, nearest-root distance / r} = "];
  Do[Print["      ", f6[c[[1]] 180/Pi], " deg :  count = ", c[[2]], "   dist/r = ", f6[c[[3]]]], {c, cnt}];
  check["CONTROL (b): exactly ONE root of F in the disc at |eps| = 0.9 R_eff on all 9 rays", And @@ (#[[2]] == 1 & /@ cnt)];
  rts = rootsPhi[FcAt[nm, epsStar, Vv, dref]];
  Print["    at the given branch point eps* = ", f16[epsStar], " (known to ~10 digits) the three roots are ", f10[rts]];
  Print["      min pairwise separation = ", f6[Min[Abs[Subtract @@@ Subsets[rts, {2}]]]],
    "   count in the disc = ", countIn[rts, md["c"], md["r"]], "   distance of the nearest pair from the centre / r = ",
    f6[Abs[First[SortBy[rts, Abs[# - md["c"]] &]] - md["c"]]/md["r"]]];
  (* refine: the zero of the discriminant of F (a simple zero at a square-root branch point), secant from eps* *)
  Module[{disc3, discAt, e0, e1, e2, d0, d1, rtsB, sepB},
   disc3[{a0_, a1_, a2_, a3_}] := 18 a3 a2 a1 a0 - 4 a2^3 a0 + a2^2 a1^2 - 4 a3 a1^3 - 27 a3^2 a0^2;
   discAt[ev_] := disc3[FcAt[nm, ev, Vv, dref]];
   e0 = epsStar; e1 = epsStar (1 + 10^-6); d0 = discAt[e0]; d1 = discAt[e1];
   Print["    secant on the discriminant of F:  |disc(eps*)| = ", f6[Abs[d0]], "   |disc(eps*(1+1e-6))| = ", f6[Abs[d1]]];
   (* superlinear convergence: once disc is zero to working accuracy (0.x10^-n) the update would divide by zero *)
   Do[If[d1 == 0 || (d1 - d0) == 0, Break[]];
      e2 = e1 - d1 (e1 - e0)/(d1 - d0); e0 = e1; d0 = d1; e1 = e2; d1 = discAt[e1];
      Print["      step ", it, ":  eps = ", f16[e1], "   |disc| = ", f6[Abs[d1]], "   accuracy of disc = ", Round[Accuracy[d1]]], {it, 8}];
   rtsB = rootsPhi[FcAt[nm, e1, Vv, dref]]; sepB = Min[Abs[Subtract @@@ Subsets[rtsB, {2}]]];
   Print["    refined zero of the discriminant of F (secant from eps*): eps_bp = ", f16[e1], "   |eps_bp - eps*| = ", f6[Abs[e1 - epsStar]]];
   Print["      |eps_bp| = ", f16[Abs[e1]], "   rho (given) = ", f16[rhoRef], "   | |eps_bp| - rho | = ", f6[Abs[Abs[e1] - rhoRef]],
     "   |disc| there = ", f6[Abs[d1]]];
   Print["      roots at eps_bp: ", f10[rtsB], "   min separation = ", f6[sepB], "   count in the disc = ", countIn[rtsB, md["c"], md["r"]]];
   check["CONTROL (b): the evaluator sees the branch point -- the discriminant of F vanishes within 1e-8 of the given eps*, "
     <> "|eps_bp| = rho to 1e-9, and two roots of F coincide there (separation < 1e-4)",
    Abs[e1 - epsStar] < 10^-8 && Abs[Abs[e1] - rhoRef] < 10^-9 && sepB < 10^-4]];
  Print["    along the ray through eps*: t = |eps|/rho, count in the disc, distance of the nearest root from the centre / r"];
  gd = Table[Module[{ev = N[t epsStar, PREC], rr},
     rr = rootsPhi[FcAt[nm, ev, Vv, dref]];
     Print["      t = ", f6[t], "  |eps| = ", f6[t Abs[epsStar]], "  count = ", countIn[rr, md["c"], md["r"]],
       "  dist/r = ", f6[Min[Abs[rr - md["c"]]]/md["r"]], "  roots = ", f6[rr]];
     {t, countIn[rr, md["c"], md["r"]]}], {t, {1/20, 1/10, 1/5, 3/10, 1/2, 3/4, 9/10, 1, 11/10, 5/4}}];
  Print["    beyond rho (t = 1.1, 1.25) the counts are ", gd[[-2 ;;, 2]], " -- reported, not asserted"];

  Print[""]; Print["===== CONTROL (c): deliberately WRONG separation -- circle radius sep/4, m kept at 64 V^4 sep^2 ====="];
  mW = 64 Vv^4 sep^2; mTrue = model[nm, Vv, dref, 1/4]["m"];
  Print["    circle radius sep/4 = ", f10[sep/4], "   m used (wrong) = ", f10[mW], "   true min |F_0| on that circle = 48 V^4 sep^2 = ",
    f10[mTrue], "   numeric = ", f10[numMin[model[nm, Vv, dref, 1/4]]]];
  rowsW = Table[Module[{MG = MGcircle[R, NN, dref, {{nm, Vv}}, 1/4][[1]]},
     Print["    R = ", f6[R], "   M_G'(R) = ", f10[MG], "   wrong R_eff = ", f10[Min[R, R mW/MG]], "   correct R_eff for this circle = ", f10[Min[R, R mTrue/MG]]];
     {R, MG, Min[R, R mW/MG], Min[R, R mTrue/MG]}], {R, Rgrid}];
  ibW = First[Ordering[rowsW[[All, 3]], -1]]; RbW = rowsW[[ibW, 1]]; ReffW = rowsW[[ibW, 3]];
  Print["    wrong bound = ", f10[ReffW], " (R = ", f6[RbW], ")   vs the correct bound for the sep/4 circle = ", f10[Max[rowsW[[All, 4]]]],
    "   and the sep/2 bound = ", f10[Reff]];
  ws = Table[Module[{ev = N[99/100 ReffW Exp[I th], PREC], rr, g},
     rr = rootsPhi[FcAt[nm, ev, Vv, dref]]; g = GonCircle[nm, ev, Vv, dref, 1/4];
     {th, countIn[rr, md["c"], sep/4], Min[Abs[rr - md["c"]]]/(sep/4), g[[1]], g[[2]]}],
    {th, Join[{Arg[epsStar]}, Range[0, 7] Pi/4]}];
  Print["    at |eps| = 0.99 x wrong bound = ", f6[99/100 ReffW], ": {arg, count in the sep/4 disc, dist/r, max|G|, max(|G| - |F_0|)}"];
  Do[Print["      ", f6[c[[1]] 180/Pi], " deg :  count = ", c[[2]], "   dist/r = ", f6[c[[3]]], "   max|G| = ", f6[c[[4]]],
      "   max(|G|-|F_0|) = ", f6[c[[5]]], If[c[[5]] > 0, "  <- Rouche hypothesis VIOLATED", ""]], {c, ws}];
  (* (c) as first specified cannot fire: on the sep/4 circle the wrong m exceeds the true minimum by only 4/3, which the
     bound's conservatism (a factor 20 to 50) absorbs.  It is kept as a consistency statement; (c') below, on the sep/8
     circle, is the control. *)
  check["consistency (not a control): with the wrong m on the sep/4 circle the root count in the disc is still 1 on every ray, the factor 4/3 being absorbed by the conservatism of the bound; (c') is the control",
   And @@ (#[[2]] === 1 & /@ ws)];
  check["consistency (not a control): and the Rouche hypothesis |G| < |F_0| still holds on every ray there",
   And @@ (#[[5]] <= 0 & /@ ws)];
  check["CONTROL (c): the wrong bound exceeds the correct bound for the same circle by the factor 4/3 (up to the cap)",
   ReffW > Max[rowsW[[All, 4]]]];
  Print["    where does the count in the sep/4 disc actually flip?  {|eps| / wrong bound, count} along three rays:"];
  Do[Module[{res},
     res = Table[Module[{ev = N[ReffW s Exp[I th], PREC], rr}, rr = rootsPhi[FcAt[nm, ev, Vv, dref]];
        {N[s], countIn[rr, md["c"], sep/4]}], {s, {1, 5/4, 3/2, 7/4, 2, 5/2}}];
     Print["      ray ", f6[th 180/Pi], " deg: ", res]], {th, {Arg[epsStar], 0, Pi/2}}];
  Print[""]; Print["===== CONTROL (c'): the same wrong m = 64 V^4 sep^2 on a circle of radius sep/8 (true min |F_0| = 28 V^4 sep^2) ====="];
  Module[{mTrue8 = model[nm, Vv, dref, 1/8]["m"], rowsW8, ibW8, ReffW8, ws8},
   Print["    circle radius sep/8 = ", f10[sep/8], "   m used (wrong) = ", f10[mW], "   true = ", f10[mTrue8],
     "   numeric = ", f10[numMin[model[nm, Vv, dref, 1/8]]]];
   rowsW8 = Table[Module[{MG = MGcircle[R, NN, dref, {{nm, Vv}}, 1/8][[1]]},
      Print["    R = ", f6[R], "   M_G''(R) = ", f10[MG], "   wrong R_eff = ", f10[Min[R, R mW/MG]], "   correct R_eff for this circle = ", f10[Min[R, R mTrue8/MG]]];
      {R, MG, Min[R, R mW/MG], Min[R, R mTrue8/MG]}], {R, Rgrid}];
   ibW8 = First[Ordering[rowsW8[[All, 3]], -1]]; ReffW8 = rowsW8[[ibW8, 3]];
   Print["    wrong bound = ", f10[ReffW8], " (R = ", f6[rowsW8[[ibW8, 1]]], ")   correct bound for the sep/8 circle = ", f10[Max[rowsW8[[All, 4]]]]];
   ws8 = Table[Module[{ev = N[99/100 ReffW8 Exp[I th], PREC], rr, g},
      rr = rootsPhi[FcAt[nm, ev, Vv, dref]]; g = GonCircle[nm, ev, Vv, dref, 1/8];
      {th, countIn[rr, md["c"], sep/8], Min[Abs[rr - md["c"]]]/(sep/8), g[[1]], g[[2]]}],
     {th, Join[{Arg[epsStar]}, Range[0, 7] Pi/4]}];
   Print["    at |eps| = 0.99 x wrong bound = ", f6[99/100 ReffW8], ": {arg, count in the sep/8 disc, dist/r, max|G|, max(|G| - |F_0|)}"];
   Do[Print["      ", f6[c[[1]] 180/Pi], " deg :  count = ", c[[2]], "   dist/r = ", f6[c[[3]]], "   max|G| = ", f6[c[[4]]],
       "   max(|G|-|F_0|) = ", f6[c[[5]]], If[c[[5]] > 0, "  <- Rouche hypothesis VIOLATED", ""]], {c, ws8}];
   check["CONTROL (c') FIRES: with the same wrong m on the sep/8 circle the root count inside the wrong bound is NOT 1 on some ray -- "
     <> "the wrong m certifies analyticity where the sheet has already left the disc", Or @@ (#[[2]] =!= 1 & /@ ws8)];
   check["CONTROL (c'): and the Rouche hypothesis |G| < |F_0| is violated on the circle there", Or @@ (#[[5]] > 0 & /@ ws8)]];

  Print[""]; Print["===== CONTROL (d): the Schwarz factor is not vacuous ====="];
  mxHalf = MGcircle[Reff/2, NN, dref, {{nm, Vv}}][[1]];
  Print["    max |G| on |eps| = R_eff/2 = ", f6[Reff/2], " is ", f10[mxHalf], "   vs (1/2) M_G(R_best) = ", f10[MGb/2],
    "   and vs the Schwarz value (R_eff/2)/R_best M_G = ", f10[Reff/(2 Rb) MGb], "   (m = ", f10[m], ")"];
  check["CONTROL (d): max|G| on |eps| = R_eff/2 is below (1/2) M_G(R_best)", mxHalf < MGb/2];
  check["CONTROL (d): and below the Schwarz value (R_eff/2)/R M_G(R) -- Schwarz is an honest upper bound here", mxHalf <= Reff/(2 Rb) MGb];
  Print[""]; Print["===== SUMMARY (reference point C12, V = V_0/4, d = (3,1,1/4)) ====="];
  Print["    best R = ", f6[Rb], "   M_G = ", f10[MGb], "   m = ", f10[m], "   R m/M_G = ", f10[Runc], "   R_eff = ", f10[Reff],
    "   rho = ", f10[rhoRef], "   rho/R_eff = ", f10[rhoRef/Reff]];
  ];
 ];

(* ================================================================================================== *)
If[stage === "window",
 (* R grid: a first pass with {0.05, 0.1, 0.15, 0.2, 0.3} (log e7lg-rouche-window-1-9-coarse.log) found every winner at
    0.05, often capped (M_G(0.05) < m), i.e. the fixed point R = R m/M_G(R) lies between 0.005 and 0.15 in the window,
    and a 24-vs-48-sample check showed the eps-circle maximum undersampled at R = 0.2, 0.3.  Hence a ratio-1.5 grid
    on [0.0075, 0.18] and 32 samples. *)
 Module[{from, to, Rgrid = {3/400, 11/1000, 17/1000, 1/40, 37/1000, 11/200, 2/25, 3/25, 9/50}, NN = 32, kfr = Range[-4, 4],
   rows = {}, file, tD},
  {from, to} = ToExpression /@ args[[2 ;; 3]];
  file = pkgOut <> "/e7lg-rouche-window-" <> ToString[from] <> "-" <> ToString[to] <> ".m";
  Print[""]; Print["===== W. window W = [V_0/2, 2 V_0], 9 points V = V_0 2^(k/4), k = -4..4; R grid ", f6[Rgrid],
    "; ", NN, " eps samples; directions ", from, "..", to, " of 18 ====="];
  Do[Module[{dT = gridK[[kd]], targets, mds},
    targets = Flatten[Table[{nm, V0of[nm, dT] 2^(kk/4)}, {nm, sheetNames}, {kk, kfr}], 1];
    mds = model[#[[1]], #[[2]], dT] & /@ targets;
    tD = AbsoluteTime[];
    Do[Module[{mx = MGcircle[R, NN, dT, targets]},
       Do[AppendTo[rows, {targets[[it, 1]], dT, kfr[[Mod[it - 1, 9] + 1]], targets[[it, 2]], R, mds[[it]]["m"], mx[[it]],
           Min[R, R mds[[it]]["m"]/mx[[it]]], R mds[[it]]["m"]/mx[[it]]}], {it, Length[targets]}]],
      {R, Rgrid}];
    Print["--- direction ", kd, "  d = ", dT, "   [", Round[AbsoluteTime[] - tD, 0.1], " s]"];
    Do[Module[{sel = Select[rows, #[[1]] === nm && #[[2]] === dT &], best},
       best = Table[Max[Select[sel, #[[3]] == kk &][[All, 8]]], {kk, kfr}];
       Print["    ", nm, "  V_0 = ", f6[V0of[nm, dT]], "  best R_eff over R, per V-level k = -4..4: ", f6[best],
         "   inf = ", f6[Min[best]]]], {nm, sheetNames}]],
   {kd, from, to}];
  Put[rows, file];
  Print["[", tm[], " s] ", Length[rows], " rows written to ", file];
  check["W: every M_G is a finite positive number and every R_eff is positive",
   And @@ (NumericQ[#[[7]]] && #[[7]] > 0 && #[[8]] > 0 & /@ rows)];
  If[from == 1,
   Print[""]; Print["===== W-dbl. doubling check at direction 1, R = 0.12 and 0.025, V = V_0/2 and 2 V_0: 32 vs 64 samples ====="];
   Do[Module[{dT = gridK[[1]], targets, a24, a48},
      targets = Flatten[Table[{nm, V0of[nm, dT] 2^(kk/4)}, {nm, sheetNames}, {kk, {-4, 4}}], 1];
      a24 = MGcircle[R, 32, dT, targets]; a48 = MGcircle[R, 64, dT, targets];
      Print["    R = ", f6[R], "  targets ", targets[[All, 1]], " k = ", {-4, 4, -4, 4, -4, 4}, "  M_G(32) = ", f6[a24],
        "  rel change with 64 = ", f6[a48/a24 - 1]];
      check["W-dbl: at R = " <> f6[R] <> " doubling the eps samples (32 -> 64) changes M_G by < 2e-3 everywhere",
       Max[Abs[a48/a24 - 1]] < 2 10^-3]],
     {R, {3/25, 1/40}}]];
  ];
 ];

(* ================================================================================================== *)
If[stage === "dbg",
 Module[{nm = "C12", Vv, mv = mvOf[dref], uv, cm, cl, fc, terms, d0, e1, fc1, d1},
  Vv = V0of[nm, dref]/4;
  uv = uOf[epsStar, mv]; Print["u precisions: ", Precision /@ uv];
  cm = coefMat[uv]; Print["coefficient-matrix precisions (min per row): ", Min[Select[Precision /@ #, NumberQ]] & /@ cm];
  cl = cubic2[cm, I Exp[epsStar Vv]]; Print["cl = ", InputForm[cl]]; Print["cl precisions: ", Precision /@ cl];
  fc = Fcoefs[cl, 2, 4, epsStar]; Print["fc = ", InputForm[fc]]; Print["fc precisions: ", Precision /@ fc];
  terms = {18 fc[[4]] fc[[3]] fc[[2]] fc[[1]], -4 fc[[3]]^3 fc[[1]], fc[[3]]^2 fc[[2]]^2, -4 fc[[4]] fc[[2]]^3, -27 fc[[4]]^2 fc[[1]]^2};
  Print["disc terms = ", InputForm[terms]];
  d0 = Total[terms]; Print["disc = ", InputForm[d0], "  precision ", Precision[d0], "  accuracy ", Accuracy[d0]];
  e1 = epsStar (1 + 10^-6); fc1 = FcAt[nm, e1, Vv, dref];
  d1 = 18 fc1[[4]] fc1[[3]] fc1[[2]] fc1[[1]] - 4 fc1[[3]]^3 fc1[[1]] + fc1[[3]]^2 fc1[[2]]^2 - 4 fc1[[4]] fc1[[2]]^3 - 27 fc1[[4]]^2 fc1[[1]]^2;
  Print["disc at eps*(1+1e-6) = ", InputForm[d1], "  d1 - d0 = ", InputForm[d1 - d0]];
  Print["roots at eps*: ", InputForm[rootsPhi[fc]]];
  ];
 ];

(* ================================================================================================== *)
If[stage === "summary",
 Module[{files, rows, kfr = Range[-4, 4], dirs, tab},
  files = FileNames[pkgOut <> "/e7lg-rouche-window-*.m"];
  rows = Flatten[Get /@ files, 1];
  dirs = DeleteDuplicates[rows[[All, 2]]];
  Print[""]; Print["===== S. summary over ", Length[files], " window file(s): ", Length[rows], " rows, ", Length[dirs], " directions ====="];
  check["S: all 18 directions are covered", Length[dirs] == 18 && Sort[dirs] === Sort[gridK]];
  Do[Module[{sel = Select[rows, #[[1]] === nm &], best, inf, at, byk, byR, sup},
    (* best over R for each (d, V) *)
    best = Table[Module[{s = Select[sel, #[[2]] === dT && #[[3]] == kk &], ib},
        ib = First[Ordering[s[[All, 8]], -1]]; {dT, kk, s[[ib, 4]], s[[ib, 5]], s[[ib, 8]], s[[ib, 9]], s[[ib, 6]], s[[ib, 7]]}],
       {dT, dirs}, {kk, kfr}];
    best = Flatten[best, 1];
    inf = Min[best[[All, 5]]]; at = First[Select[best, #[[5]] == inf &]];
    Print[""]; Print["--- ", nm, " : R_eff = max over R of min(R, R m/M_G(R)) on the 18 x 9 grid"];
    Print["    INFIMUM of R_eff = ", f10[inf], "   at d = ", at[[1]], ", V = V_0 2^(", at[[2]], "/4) = ", f6[at[[3]]],
      ", optimal R = ", f6[at[[4]]], "   (uncapped R m/M_G there = ", f6[at[[6]]], ", m = ", f6[at[[7]]], ", M_G = ", f6[at[[8]]], ")"];
    byk = Table[Min[Select[best, #[[2]] == kk &][[All, 5]]], {kk, kfr}];
    Print["    inf over d of R_eff per V-level k = -4..4 (V = V_0 2^(k/4)): ", f6[byk]];
    byR = Tally[best[[All, 4]]];
    Print["    optimal R across the grid (R, how often): ", byR];
    sup = Max[best[[All, 5]]];
    Print["    sup of R_eff over the grid = ", f6[sup], "   inf of the uncapped R m/M_G at the optimal R = ", f6[Min[best[[All, 6]]]]];
    check[nm <> ": the infimum of R_eff over the window x K grid is positive: " <> f10[inf], inf > 0]],
   {nm, sheetNames}];
  ];
 ];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
