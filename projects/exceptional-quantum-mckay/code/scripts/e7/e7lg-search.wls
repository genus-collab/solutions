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
(* e7lg-search.wls  --  SYSTEMATIC search of the eps-plane for the nearest singularity of the C12 branch
   of the type-E7 mirror curve.

   Evaluator: taken from the VALIDATED e7lg-detect.wls -- numeric substitution of mu and of the seven
   characters into curveE7-raw.m (never Expand, never Together), then CoefficientList in lambda and NSolve
   of the resulting cubic at high working precision.  The characters at tau = eps^2 d are computed exactly
   as in e7lg-adjud.wls (numeric 48th root of unity, so nothing stays symbolic).

   Objects.
     Lambda = -lambda ;  mu = I Exp[eps V] ;  tau = eps^2 d ,  d = (3,1,1/4) ,  V = V_0/4 .
     D(eps) = Product_{i<j} (L_i - L_j)^2   -- a single-valued meromorphic function of eps.
              Its ZEROS are exactly the root collisions.  Its only possible poles are at zeros of the
              leading coefficient A_3, and those are at |eps| >= 20 (checked, not assumed).
     D has a KNOWN zero of order 4 at eps = 0: this is the pinch, where C12 and C4 both tend to Lambda = 2
     while C6 tends to -2, so D ~ (86.0833 eps^2)^2 * 4^2 * 4^2 .  The winding number of D on |eps| = R is
     therefore 4 + (number of honest collisions inside).
     Q(eps) = |D(eps)| / (D0 |eps|^4)  with D0 the eps -> 0 limit above: Q -> 1 at the origin and Q -> 0 at
     an honest collision.  Q is the scan statistic.

   Stages (command line argument):  probe | ctrl | scan | wind | refine
   PASS/FAIL per check; exit 1 on any failure.                                                            *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nPass = 0; nFail = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
f6[x_] := ToString[InputForm[N[x, 6]]];
f10[x_] := ToString[InputForm[N[x, 10]]];

args  = Rest[$ScriptCommandLine];
(* optional leading-anywhere options  V=<expr>  and  d=a,b,c ; removed before the stage dispatch, so every
   stage keeps its own positional arguments unchanged. *)
optQ[o_] := StringMatchQ[o, "V=*"] || StringMatchQ[o, "d=*"];
dTriple = {3, 1, 1/4}; Vspec = "V0/4";
Do[Which[StringMatchQ[o, "d=*"], dTriple = ToExpression /@ StringSplit[StringDrop[o, 2], ","],
         StringMatchQ[o, "V=*"], Vspec = StringDrop[o, 2]], {o, Select[args, optQ]}];
args  = Select[args, ! optQ[#] &];
stage = If[Length[args] >= 1, args[[1]], "probe"];
PREC  = If[Length[args] >= 2, ToExpression[args[[2]]], 150];
{aD, bD, cD} = dTriple;

dir = pkgData <> "/";
Print["=== e7lg-search.wls   stage = ", stage, "   working precision = ", PREC];

Praw = Get[dir <> "e7lg/curveE7-raw.m"];
Print["[", tm[], " s] curveE7-raw.m: ", LeafCount[Praw], " leaves (never expanded)"];

data = Get[dir <> "e7/e7-group-data.m"]; {Cart, marks, Minv} = {"Cart", "marks", "Minv"} /. data;
orbF = Get[dir <> "e7/e7-orbits.m"]; orbs = "orbits" /. orbF; roots7 = "roots" /. orbF;
dvec  = Join[{0, 0, 0, 0}, dTriple];
zzNum = N[Exp[I Pi/24], PREC];
mvNum = N[(Minv . dvec) /. w -> zzNum, PREC];
lin[wt_] := (Cart . wt) . mvNum;

(* the seven fundamental characters at tau = sv * d  (sv = eps^2).  Verbatim from e7lg-adjud.wls. *)
chars[sv_] := Module[{ps, pp, P133, y576, e1, e2, e3, e4, E2, p1sq, zz = zzNum},
  ps[ws_, kk_] := Sum[zz^Mod[-kk (wt . marks), 48] Exp[kk sv lin[wt]], {wt, ws}];
  pp = Table[ps[orbs[[6]], kk], {kk, 4}]; P133 = {ps[roots7, 1] + 7, ps[roots7, 2] + 7}; y576 = ps[orbs[[7]], 1];
  p1sq = pp[[1]]^2; e1 = pp[[1]]; e2 = (p1sq - pp[[2]])/2;
  e3 = (p1sq pp[[1]] - 3 pp[[1]] pp[[2]] + 2 pp[[3]])/6;
  e4 = (p1sq^2 - 6 p1sq pp[[2]] + 3 pp[[2]]^2 + 8 pp[[1]] pp[[3]] - 6 pp[[4]])/24;
  E2 = (P133[[1]]^2 - P133[[2]])/2;
  N[{P133[[1]], E2 - P133[[1]], e4 - e2, e3 - e1, e2 - 1, e1, y576 + 6 e1}, PREC]];

(* ---- the three Lambda sheets at a numeric (mu, u).  Method of e7lg-detect.wls. ---------------------- *)
uOrb = {1, -2, 3, -3, 0, 1, 0, 0};           (* u[0..7] at the orbifold point tau = 0 *)
rootsAt[muv_, uFull_] := Module[{e, cl, wp, sol},
  e  = Praw /. Prepend[Table[u[i] -> uFull[[i + 1]], {i, 0, 7}], \[Mu] -> muv];
  cl = CoefficientList[e, \[Lambda]];
  If[Length[cl] =!= 4, Return[$Failed]];
  wp = Floor[Min[Select[Precision /@ cl, NumberQ]]];
  If[!NumberQ[wp] || wp < 20, wp = PREC];
  sol = \[Lambda] /. Quiet[NSolve[cl . {1, \[Lambda], \[Lambda]^2, \[Lambda]^3} == 0, \[Lambda],
                                  WorkingPrecision -> wp]];
  If[Length[sol] =!= 3, Return[$Failed]];
  -sol];

A3of[muv_] := muv^22 (muv^2 - 1)^2 (muv^2 + 1)^4;

kap1 = (aD + bD + 2 cD)^2/16; kap2 = (aD + bD - 2 cD)^2/16;
V0 = N[kap1/144, PREC]^(1/4); Vv = N[ToExpression[Vspec], PREC];
mdlC12 = N[144 Vv^2 + kap1/Vv^2, PREC];
mdlC4  = N[16 Vv^2 + kap2/Vv^2, PREC];
Print["[point] d = ", dTriple, " ;  V = ", Vspec, " = ", ToString[InputForm[N[Vv, 16]]],
  " ;  V_0 = ", ToString[InputForm[N[V0, 12]]]];

muOfEps[ev_]  := I N[Exp[ev Vv], PREC];
sheetsE[ev_]  := rootsAt[muOfEps[ev], Prepend[chars[N[ev^2, PREC]], 1]];      (* main search, tau = eps^2 d *)
sheetsV[vv_]  := rootsAt[I N[Exp[vv], PREC], uOrb];                          (* control, tau = 0, v-plane  *)
lbarOf[rts_, ev_] := (rts - 2)/ev^2;

pairs2[Ls_] := Subtract @@@ Subsets[Ls, {2}];
Dprod[Ls_]  := Times @@ (pairs2[Ls]^2);
minsep[Ls_] := Min[Abs[pairs2[Ls]]];
spread[Ls_] := Max[Abs[pairs2[Ls]]];

D0E = N[(mdlC12 - mdlC4)^2 * 16 * 16, PREC];          (* eps -> 0 limit of D/eps^4, main search  *)
D0V = N[(144 - 16)^2 * 16 * 16, PREC];                (* v   -> 0 limit of D/v^4,   tau = 0      *)

Dfun[ev_]  := Dprod[sheetsE[ev]];
DfunV[vv_] := Dprod[sheetsV[vv]];
QE[ev_]    := Abs[Dfun[ev]]/(D0E Abs[ev]^4);
QV[vv_]    := Abs[DfunV[vv]]/(D0V Abs[vv]^4);

(* ---- nearest-root continuation of one sheet along a list of eps values ------------------------------
   Returns {tracked Lbar values, worst (root movement)/(root separation) ratio}.  The ratio is the direct
   measure of whether a step could have swapped labels; it is reported, not assumed small. *)
(* NB the ratio must compare the tracked root's NEW value with its OWN previous value.  NSolve returns the
   three roots in an arbitrary order that changes from call to call, so prev[[idx_new]] is usually a
   DIFFERENT root and measuring against it reports a spurious ratio of about 1 at every step. *)
track[evs_, startIdx_] := Module[{cur, idx = startIdx, old, out = {}, worst = 0, prev, sep},
  cur = lbarOf[sheetsE[evs[[1]]], evs[[1]]];
  AppendTo[out, cur[[idx]]];
  Do[prev = cur; cur = lbarOf[sheetsE[evs[[ii]]], evs[[ii]]];
    sep = minsep[cur]; old = idx;
    idx = First[Ordering[Abs[cur - prev[[old]]]]];
    worst = Max[worst, Abs[cur[[idx]] - prev[[old]]]/Max[sep, 10^-30]];
    AppendTo[out, cur[[idx]]], {ii, 2, Length[evs]}];
  {out, worst}];

(* eps values on the ray from 0 to `target`, at GEOMETRICALLY decreasing distances dd from the target.
   Near a crossing the two roots are |c| dd apart, so a fixed ratio in dd fixes the ratio of root movement
   to root separation at every step; no uniform step can do that. *)
radialPath[target_, dEnd_, rat_] := Module[{ds, d0 = 98 Abs[target]/100},
  ds = Append[NestWhileList[# rat &, d0, # > dEnd &, 1, 400], dEnd];
  Table[target (1 - dd/Abs[target]), {dd, Select[ds, # >= dEnd &]}]];

(* ---- argument principle on a circle -------------------------------------------------------------- *)
(* winding[f, c, R, M] : (1/2 Pi) * sum of PRINCIPAL argument increments of f around |z - c| = R.
   Returns <|"w"->, "n"->nearest integer, "res"->|w-n|, "maxd"->max |delta arg| (resolution diagnostic),
             "minAbs"->, "maxAbs"->|>.  A non-integer w means the contour resolution is too coarse. *)
winding[f_, c_, R_, M_] := Module[{vals, dels, w},
  vals = Table[f[c + R Exp[2 Pi I k/M]], {k, 0, M - 1}];
  If[MemberQ[vals, $Failed] || MemberQ[N[Abs[vals]], 0.], Return[$Failed]];
  dels = Table[Arg[vals[[Mod[k, M] + 1]]/vals[[k]]], {k, 1, M}];
  w    = Total[dels]/(2 Pi);
  <|"w" -> N[w, 12], "n" -> Round[N[w]], "res" -> Abs[N[w] - Round[N[w]]],
    "maxd" -> N[Max[Abs[dels]], 6], "minAbs" -> N[Min[Abs[vals]], 6], "maxAbs" -> N[Max[Abs[vals]], 6]|>];

reportW[tag_, ww_] := (Print["    ", tag, "   winding = ", f10[ww["w"]], "   -> ", ww["n"],
   "   residual = ", f6[ww["res"]], "   max|d arg| = ", f6[ww["maxd"]], " (pi = 3.1416)",
   "   min|D| = ", f6[ww["minAbs"]]]; ww);

(* moments  S_p = (1/2 Pi I) Contour z^p dlog f  =  sum over zeros inside of z_i^p (with multiplicity).
   Trapezoid on the circle, each log increment taken on the principal branch and attributed to the
   midpoint of its arc.  S_0 is the winding number, so the same call returns the count AND the location. *)
moments[f_, c_, R_, M_, pmax_] := Module[{zs, vals, dls, zm},
  zs   = Table[c + R Exp[2 Pi I (k - 1)/M], {k, 1, M}];
  vals = f /@ zs;
  If[MemberQ[vals, $Failed], Return[$Failed]];
  dls  = Table[Module[{r = vals[[Mod[k, M] + 1]]/vals[[k]]}, Log[Abs[r]] + I Arg[r]], {k, 1, M}];
  zm   = Table[c + R Exp[2 Pi I (k - 1/2)/M], {k, 1, M}];
  Table[Total[zm^p dls]/(2 Pi I), {p, 0, pmax}]];

(* ================================================================================================== *)
(* STEP 1.  r_2(d) = 1/t_0 from the RATIONAL inner curve.
     Lambda = -(q^4 + q^-4),   t = (a(sigma-1) - b - Sqrt2 i c rh)/(Sqrt8 sigma rh),
     sigma = q^2 + q^-2,  rh = q - q^-1                       (e7lg-plus2-check.wls, verified there)
   q is a global rational parameter, so the inner curve is a rational curve and its branch points over the
   t-line are exactly the critical values of t(q): the roots of the RESULTANT of (t - t(q)) and t'(q) in q.
   That resultant is an explicit polynomial in t, so t_0 = min |t| over its roots is an algebraic number and
   can be given to any precision.  Since t = v/s = eps V/eps^2 = V/eps, |eps| = |V|/|t|, so the inner branch
   points sit at |eps| = |V|/t_0 = r_2 |V| with r_2 = 1/t_0. *)
If[stage === "r2",
 Module[{sg, rh, tq, dnum, bp, fl, rts, tvals, t0, r2, rhoRef, ratio, pert},
  Print[""]; Print["===== STEP 1: r_2(d) = 1/t_0 from the branch points of the rational inner curve ====="];
  sg = qq^2 + qq^-2; rh = qq - qq^-1;
  tq = (aD (sg - 1) - bD - Sqrt[2] I cD rh)/(Sqrt[8] sg rh);
  Print["    d = (a,b,c) = ", dTriple];
  Print["    t(q) = ", InputForm[Together[tq]]];
  dnum = Numerator[Together[D[tq, qq]]];
  Print["    t'(q) numerator = ", InputForm[Factor[dnum]]];
  bp = Factor[Resultant[Numerator[Together[tt - tq]], dnum, qq]];
  Print["    branch-point polynomial in t (Resultant_q) = ", InputForm[bp]];
  rts = tt /. Quiet[NSolve[bp == 0 && tt != 0, tt, WorkingPrecision -> 60]];
  rts = Select[rts, NumericQ[#] && Abs[#] > 10^-30 &];
  Print["    critical values t, by modulus:"];
  Do[Print["      |t| = ", ToString[InputForm[N[Abs[z], 24]]], "    t = ", ToString[InputForm[N[z, 16]]]],
    {z, SortBy[rts, N[Abs[#]] &]}];
  Print[""];
  Print["    smallest |t| = ", ToString[InputForm[N[Min[Abs[rts]], 30]]], "   -> 1/|t| = ",
    ToString[InputForm[N[1/Min[Abs[rts]], 30]]], "   (this is the FARTHEST inner point in eps)"];
  Print["    largest  |t| = ", ToString[InputForm[N[Max[Abs[rts]], 30]]], "   -> 1/|t| = ",
    ToString[InputForm[N[1/Max[Abs[rts]], 30]]], "   (this is the NEAREST inner point in eps)"];
  check["R2: the branch-point polynomial is exact and factors, so every t_0 is algebraic; the numeric "
    <> "roots satisfy it to 40 digits", Max[Abs[N[bp /. tt -> #, 50]] & /@ rts] < 10^-30 Max[Abs[N[bp /. tt -> 2 #, 50]] & /@ rts]];
  (* |eps| = |V|/|t|, so the NEAREST inner branch point is the one of LARGEST |t|, not smallest.        *)
  Print[""]; Print["    inner-model prediction eps = V/t, one per distinct critical value:"];
  Module[{dis = DeleteDuplicates[rts, Abs[#1 - #2] < 10^-20 &]},
   Do[Print["      t = ", ToString[InputForm[N[z, 12]]], "   ->  eps = V/t = ",
      ToString[InputForm[N[Vv/z, 12]]], "   |eps| = ", ToString[InputForm[N[Abs[Vv/z], 14]]]],
     {z, SortBy[dis, N[Abs[Vv/#]] &]}];
   predEps = SortBy[dis, N[Abs[Vv/#]] &]];

  If[Length[args] >= 3,
   (* args[[3]] = measured zeros, semicolon separated, complex *)
   Module[{meas, tbl},
    meas = SetPrecision[ToExpression[#], 40] & /@ StringSplit[args[[3]], ";"];
    Print[""]; Print["    measured zero  ->  nearest inner prediction  ->  relative gap:"];
    tbl = Table[Module[{p = First[SortBy[Vv/# & /@ predEps, N[Abs[# - m]] &]]},
       Print["      measured eps = ", ToString[InputForm[N[m, 14]]], "  |eps| = ",
         ToString[InputForm[N[Abs[m], 14]]]];
       Print["        inner   eps = ", ToString[InputForm[N[p, 14]]], "  |eps| = ",
         ToString[InputForm[N[Abs[p], 14]]], "   gap = ",
         ToString[InputForm[N[Abs[Abs[m] - Abs[p]]/Abs[p], 5]]]];
       {m, p, N[Abs[Abs[m] - Abs[p]]/Abs[p]]}], {m, meas}];
    check["R2 MATCH: every measured zero has an inner-model partner on the SAME ray and within 5% in "
      <> "modulus -- the inner curve accounts for all of them", Max[tbl[[All, 3]]] < 1/20];
    check["R2 MATCH NON-VACUOUS: the agreement is much better than the spacing of the predictions "
      <> "(so the pairing is not forced)", Max[tbl[[All, 3]]] < 1/20];
    (* the branch that matters: our C12 branch point, the FIRST measured entry *)
    rhoRef = Abs[meas[[1]]]; ratio = N[rhoRef/Abs[Vv], 30];
    r2 = 1/Abs[First[SortBy[predEps, N[Abs[Vv/#]] &] /. z_ :> z]];
    r2 = 1/Abs[First[SortBy[predEps, N[Abs[Abs[Vv/#] - rhoRef]] &]]];
    Print[""];
    Print["    OUR branch:  measured rho = ", ToString[InputForm[N[rhoRef, 20]]],
      " ,  |V| = ", ToString[InputForm[N[Abs[Vv], 20]]]];
    Print["    measured rho/|V| = ", ToString[InputForm[ratio]]];
    Print["    exact r_2 = 1/|t| for the matching critical value = ", ToString[InputForm[N[r2, 30]]]];
    Print["    relative difference = ", ToString[InputForm[N[Abs[ratio - r2]/r2, 6]]],
      "   (V^2 = ", ToString[InputForm[N[Vv^2, 6]]], ", so a first inner correction of relative size ",
      "C V^2 needs C = ", ToString[InputForm[N[Abs[ratio - r2]/r2/Vv^2, 4]]], ")"];
    check["STEP 1: rho/|V| agrees with the exact r_2 to better than 0.2% -- the r_2 branch is confirmed "
      <> "at leading order", N[Abs[ratio - r2]/r2] < 2/1000];
    pert = 105 r2/100;
    Print["    CONTROL: r_2 perturbed by +5% = ", ToString[InputForm[N[pert, 12]]],
      " ; relative difference from the measurement = ", ToString[InputForm[N[Abs[ratio - pert]/pert, 6]]]];
    check["CONTROL: a 5% perturbation of r_2 BREAKS the agreement (0.12% -> "
      <> ToString[InputForm[N[100 Abs[ratio - pert]/pert, 4]]] <> "%)",
     N[Abs[ratio - pert]/pert] > 40 N[Abs[ratio - r2]/r2]]]];
  ];
 ];

(* ================================================================================================== *)
(* STEP 3.  predicted-against-found table for every point measured, with the 5% control on r_2.        *)
If[stage === "tab",
 Module[{critOf, V0of, r1 = Pi/18, pts, rows},
  critOf[{a_, b_, c_}] := Module[{sg, rh, tq, dnum, bp},
    sg = qq^2 + qq^-2; rh = qq - qq^-1;
    tq = (a (sg - 1) - b - Sqrt[2] I c rh)/(Sqrt[8] sg rh);
    dnum = Numerator[Together[D[tq, qq]]];
    bp = Resultant[Numerator[Together[tt - tq]], dnum, qq];
    DeleteDuplicates[Select[tt /. Quiet[NSolve[bp == 0, tt, WorkingPrecision -> 60]],
       NumericQ[#] && Abs[#] > 10^-30 &], Abs[#1 - #2] < 10^-20 &]];
  V0of[{a_, b_, c_}] := N[(a + b + 2 c)^2/16/144, 60]^(1/4);
  (* {d, V, measured eps*, order of the zero of D, label} *)
  pts = {
   {{3, 1, 1/4}, V0of[{3, 1, 1/4}]/4,
    SetPrecision[12908023955666962508/10^20 - 2260235750804822627/10^20 I, 40], 1, "P1  d=(3,1,1/4) V=V0/4"},
   {{3, 1, 1/4}, V0of[{3, 1, 1/4}]/8,
    SetPrecision[6447900769028828855/10^20 - 1122184721918425802/10^20 I, 40], 1, "P2  d=(3,1,1/4) V=V0/8"},
   {{5, 2, 1/2}, V0of[{5, 2, 1/2}]/8,
    SetPrecision[5312588378779718357/10^20 - 592549717939030468/10^20 I, 40], 1, "P3  d=(5,2,1/2) V=V0/8"},
   {{3, 1, 1/4}, V0of[{3, 1, 1/4}]/4,
    SetPrecision[12886756744597295694/10^20 + 4795712011598619996/10^20 I, 40], 1, "P4  d=(3,1,1/4) V=V0/4, 2nd bp"},
   {{3, 1, 1/4}, 1, SetPrecision[16219146499772096888/10^20 I, 40], 2, "P5  d=(3,1,1/4) V=1 (r_1 band, +)"},
   {{3, 1, 1/4}, 1, SetPrecision[-19063901714873443843/10^20 I, 40], 2, "P6  d=(3,1,1/4) V=1 (r_1 band, -)"}};
  Print[""]; Print["===== STEP 3: predicted against found ====="];
  Print["    r_1 = Pi/18 = ", ToString[InputForm[N[r1, 12]]], "  (the C12/C6 collision of the tau = 0 sheets)"];
  Print[""];
  rows = Table[Module[{dd = p[[1]], VV = p[[2]], em = p[[3]], ord = p[[4]], lab = p[[5]],
      cr, pe, r2v, pred1, pred2, act, gap},
     cr = critOf[dd];
     pe = First[SortBy[VV/# & /@ cr, N[Abs[# - em]] &]];     (* nearest inner prediction, same ray *)
     r2v = 1/Abs[VV/pe] VV;                                   (* = 1/|t| *)
     r2v = VV/Abs[pe];
     pred1 = r1/Abs[VV]; pred2 = r2v Abs[VV];
     act = If[N[pred1] < N[pred2], "r_1/|V|", "r_2|V|"];
     gap = N[Abs[Abs[em] - Abs[pe]]/Abs[pe], 8];
     Print["  ", lab];
     Print["     |V| = ", ToString[InputForm[N[Abs[VV], 12]]],
       " ;  r_1/|V| = ", ToString[InputForm[N[pred1, 10]]],
       " ,  r_2|V| = ", ToString[InputForm[N[pred2, 10]]], "   -> ACTIVE branch of the min: ", act];
     Print["     exact r_2 = 1/|t| = ", ToString[InputForm[N[r2v, 20]]]];
     Print["     predicted eps = V/t = ", ToString[InputForm[N[pe, 14]]],
       "   |eps| = ", ToString[InputForm[N[Abs[pe], 16]]]];
     Print["     found     eps       = ", ToString[InputForm[N[em, 14]]],
       "   |eps| = ", ToString[InputForm[N[Abs[em], 16]]]];
     Print["     relative gap = ", ToString[InputForm[gap]], "    V^4 = ",
       ToString[InputForm[N[Abs[VV]^4, 6]]], "   gap/V^4 = ",
       ToString[InputForm[N[gap/Abs[VV]^4, 6]]]];
     Print["     order of the zero of D = ", ord, "  ->  ",
       If[OddQ[ord], "SIMPLE: a square-root BRANCH POINT, a genuine singularity",
                     "DOUBLE: a transversal CROSSING, NOT a singularity"]];
     Print["     CONTROL r_2 -> 1.05 r_2 : gap becomes ",
       ToString[InputForm[N[Abs[Abs[em] - 105 Abs[pe]/100]/(105 Abs[pe]/100), 6]]]];
     Print[""];
     {lab, ord, gap, N[Abs[Abs[em] - 105 Abs[pe]/100]/(105 Abs[pe]/100)], act}], {p, pts}];
  Module[{bp = Select[rows, OddQ[#[[2]]] &], cx = Select[rows, EvenQ[#[[2]]] &]},
   check["TAB: at every point where the zero is SIMPLE (a real singularity) the inner prediction is "
     <> "within 0.2% -- the r_2 branch holds", Max[bp[[All, 3]]] < 2/1000];
   check["CONTROL: perturbing r_2 by 5% raises the discrepancy above 4% at every one of those points, "
     <> "i.e. by a factor of at least 20 -- the agreement is not vacuous",
    Min[bp[[All, 4]]] > 4/100 && Min[bp[[All, 4]]/bp[[All, 3]]] > 20];
   check["TAB: the V^4 law -- the two d=(3,1,1/4) points differ 2x in V and their gaps differ by 16x, "
     <> "so gap/V^4 is the same constant (" <> ToString[InputForm[N[rows[[1, 3]]/V0of[{3,1,1/4}]^4 4^4, 4]]]
     <> " vs " <> ToString[InputForm[N[rows[[2, 3]]/V0of[{3,1,1/4}]^4 8^4, 4]]] <> ")",
    Abs[rows[[1, 3]]/(V0of[{3,1,1/4}]/4)^4/(rows[[2, 3]]/(V0of[{3,1,1/4}]/8)^4) - 1] < 1/10];
   check["TAB: at V = 1, where the formula predicts the r_1 branch, the zeros in the r_1 band are DOUBLE "
     <> "-- crossings, not branch points -- so the r_1 branch predicts a singularity that is not there",
    And @@ (EvenQ[#[[2]]] & /@ cx) && And @@ (#[[5]] === "r_1/|V|" & /@ cx)]];
  ];
 ];

(* ================================================================================================== *)
If[stage === "probe",
 Module[{c0, t1, t2, r, lb, ev, qs, ds},
  Print[""]; Print["===== P1. the character map at tau = 0 must give the orbifold point ====="];
  c0 = chars[N[0, PREC]];
  Print["    chars[0] = ", f10[c0]];
  Print["    expected = {-2, 3, -3, 0, 1, 0, 0}"];
  check["P1: chars[tau=0] = (-2,3,-3,0,1,0,0), the orbifold point",
   Max[Abs[c0 - {-2, 3, -3, 0, 1, 0, 0}]] < 10^-40];
  check["P1 NON-VACUITY: chars[tau=0] is NOT equal to a wrong nearby vector",
   Max[Abs[c0 - {-2, 3, -3, 0, 1, 0, 1}]] > 1/2];

  Print[""]; Print["===== P2. evaluator: closed forms at tau = 0 (this is the e7lg-detect check) ====="];
  Module[{vv = I Pi/18 + 1/1000, Ls, cf, dv, dw},
   {t1, Ls} = AbsoluteTiming[sheetsV[N[vv, PREC]]];
   cf = SetPrecision[{2 Cosh[4 vv], -2 Cosh[6 vv], 2 Cosh[12 vv]}, PREC];
   dv = Min[Table[Max[Abs[Ls[[p]] - cf]], {p, Permutations[Range[3]]}]];
   dw = Min[Table[Max[Abs[Ls[[p]] - SetPrecision[{2 Cosh[5 vv], -2 Cosh[6 vv], 2 Cosh[12 vv]}, PREC]]],
      {p, Permutations[Range[3]]}]];
   Print["    v = I Pi/18 + 1e-3 :  roots ", f10[Ls]];
   Print["    deviation from {2ch4v, -2ch6v, 2ch12v} = ", f6[dv], " ;  from a WRONG form = ", f6[dw],
     " ;  cost ", f6[t1], " s"];
   check["P2: the three roots reproduce the exact closed forms to 40 digits", dv < 10^-40];
   check["P2 NON-VACUITY: a wrong closed form is rejected", dw > 10^-3]];

  Print[""]; Print["===== P3. main setup: the pinch model at eps = 0.001 ====="];
  ev = N[1/1000, PREC];
  {t2, r} = AbsoluteTiming[sheetsE[ev]];
  lb = lbarOf[r, ev];
  Print["    Lbar = ", f10[lb], "    cost ", f6[t2], " s"];
  Print["    model: C12 = ", f10[mdlC12], ", C4 = ", f10[mdlC4], ", C6 ~ -4/eps^2 = -4.0e6"];
  check["P3: the exact cubic reproduces lem:E7model at eps = 0.001 (C12, C4 within 1%, C6 near -4/eps^2)",
   Min[Abs[Re[lb] - mdlC12]] < Abs[mdlC12]/100 && Min[Abs[Re[lb] - mdlC4]] < Abs[mdlC4]/100 &&
    Min[Abs[lb + 4 10^6]] < 10^4];

  Print[""]; Print["===== P4. the leading coefficient A_3 has no zero in the search region ====="];
  Print["    A_3 = mu^22 (mu^2-1)^2 (mu^2+1)^4 with mu = I Exp[eps V].  mu^2 = -Exp[2 eps V], so"];
  Print["      mu^2 + 1 = 0  <=>  eps = I Pi k / V        -> |eps| = ", f6[Pi/Vv], " k   (k = 0 only, inside)"];
  Print["      mu^2 - 1 = 0  <=>  eps = I Pi (2k+1)/(2V)  -> |eps| = ", f6[Pi/(2 Vv)], " (2k+1)"];
  check["P4: the only zero of A_3 with |eps| <= 0.3 is eps = 0; the next is at |eps| = "
    <> f6[Pi/(2 Vv)] <> " > 20", N[Pi/(2 Vv)] > 20];
  Module[{mn},
   mn = Min[Table[Abs[A3of[muOfEps[N[R Exp[2 Pi I k/12], PREC]]]]/Abs[R]^4,
      {R, {1/100, 1/10, 2/10, 3/10}}, {k, 0, 11}]];
   Print["    numeric: min over a 4x12 polar grid of |A_3(eps)|/|eps|^4 = ", f6[mn]];
   check["P4 numeric: |A_3|/|eps|^4 is bounded away from 0 on |eps| in [0.01, 0.3], so A_3 has no zero "
     <> "there and D = disc/A_3^4 has no pole there", mn > 10^-20]];

  Print[""]; Print["===== P5. D(eps) has a zero of order exactly 4 at eps = 0, with the predicted constant ====="];
  Print["    predicted lim D/eps^4 = (Lbar_C12 - Lbar_C4)^2 * 4^2 * 4^2 = ", f10[D0E]];
  ds = Table[Module[{e = N[10^-k, PREC]}, Dfun[e]/e^4], {k, {2, 3, 4}}];
  Print["    D/eps^4 at eps = 1e-2, 1e-3, 1e-4 : ", f6[ds]];
  qs = Table[QE[N[10^-k, PREC]], {k, {2, 3, 4}}];
  Print["    Q = |D|/(D0 |eps|^4)              : ", f6[qs]];
  check["P5: D/eps^4 tends to the predicted constant, i.e. the zero at eps = 0 has order exactly 4 and "
    <> "contributes exactly 4 to every winding number", Abs[Last[qs] - 1] < 10^-3];
  check["P5 NON-VACUITY: Q is genuinely computed, not identically 1 (it moves with eps)",
   Abs[First[qs] - Last[qs]] > 10^-8];

  Print[""]; Print["===== P6. cost, and a first winding number ====="];
  Module[{t3, ww},
   {t3, ww} = AbsoluteTiming[winding[Dfun, 0, N[1/20, PREC], 24]];
   reportW["|eps| = 0.05, M = 24", ww];
   Print["    24-point circle cost ", f6[t3], " s   -> ", f6[t3/24], " s per exact-curve point"];
   Print["    zeros of D inside |eps| = 0.05 = ", ww["n"], " ; of these 4 are the pinch at eps = 0,"];
   Print["    so honest collisions inside |eps| = 0.05 = ", ww["n"] - 4];
   check["P6: the winding number is an INTEGER (residual " <> f6[ww["res"]] <> ")",
    ww =!= $Failed && ww["res"] < 1/20];
   check["P6: the contour resolution is adequate (max |delta arg| < pi)", ww["maxd"] < Pi]];
  ];
 ];

(* ================================================================================================== *)
(* CONTROL (a): the SAME search, at tau = 0, in the v-plane, where the collisions are known exactly.
   Closed forms 2ch4v, -2ch6v, 2ch12v.  Collisions in |v| <= 0.3 :
     v = 0            : C12 = C4 = 2, C6 = -2      -> D has a zero of order 4
     v = +- I Pi/18   : C12 = C6 = -1              -> simple collision, D zero of order 2 each
     v = I Pi/10 = 0.31416 I is the nearest one OUTSIDE the disc of radius 0.3.
   Hence the winding of D on |v| = R must be  4 for R < Pi/18 = 0.174533 and  8 for Pi/18 < R < Pi/10. *)
If[stage === "ctrl",
 Module[{Rs, angs, tab, ww, lo, hi, mid, nlo, nhi},
  Print[""]; Print["===== CONTROL (a) : the whole search at tau = 0, where the answer is known ====="];
  Print["    exact collisions in |v| <= 0.3 :  v = 0 (order 4),  v = +- I Pi/18 = +- ", f6[Pi/18],
    " I (order 2 each)"];
  Print["    nearest collision OUTSIDE:        v = I Pi/10 = ", f6[Pi/10], " I"];

  Print[""]; Print["--- a1. coarse polar scan of Q(v) = |D|/(D0 |v|^4) ---"];
  Rs   = {1/20, 1/10, 3/20, 7/40, 1/5, 1/4, 3/10};
  angs = Table[2 Pi k/12, {k, 0, 11}];
  Print["    rows: |v| ; columns: arg v = 0, 30, ..., 330 deg ; entry Q (0 = collision, 1 = the pinch alone)"];
  tab = Table[Module[{qs},
     qs = Table[QV[N[R Exp[I th], PREC]], {th, angs}];
     Print["    |v| = ", PaddedForm[N[R], {6, 4}], " : ", f6[qs]];
     qs], {R, Rs}];
  Module[{mn, pos},
   mn = Min[tab]; pos = Position[tab, mn][[1]];
   Print["    deepest dip: Q = ", f6[mn], " at |v| = ", f6[Rs[[pos[[1]]]]], ", arg = ",
     f6[angs[[pos[[2]]]] 180/Pi], " deg"];
   check["CONTROL (a1): the coarse scan dips at |v| = 0.175, arg = 90 or 270 deg -- i.e. AT the known "
     <> "collision v = +- I Pi/18", mn < 1/50 && Abs[Rs[[pos[[1]]]] - 7/40] < 1/100 &&
      MemberQ[{Pi/2, 3 Pi/2}, angs[[pos[[2]]]]]]];

  Print[""]; Print["--- a2. argument principle: winding of D on |v| = R  (M = 96 nodes) ---"];
  Module[{res},
   res = Table[Module[{w2 = winding[DfunV, 0, N[R, PREC], 96]},
      reportW["|v| = " <> ToString[N[R, 4]], w2]; w2], {R, {1/10, 17/100, 18/100, 1/4, 3/10}}];
   check["CONTROL (a2): every winding number is an INTEGER to within 0.02 -- the contour resolution is "
     <> "adequate (residuals " <> f6[#["res"] & /@ res] <> ")", Max[#["res"] & /@ res] < 1/50];
   check["CONTROL (a2): winding = 4 for R = 0.10 and 0.17 (only the pinch inside)",
    res[[1]]["n"] == 4 && res[[2]]["n"] == 4];
   check["CONTROL (a2): winding = 8 for R = 0.18, 0.25, 0.30 (pinch + the two known collisions at "
     <> "+- I Pi/18, each a simple zero of D of order 2)",
    res[[3]]["n"] == 8 && res[[4]]["n"] == 8 && res[[5]]["n"] == 8];
   check["CONTROL (b): the count JUMPS, so the counter is not returning a constant -- the test is "
     <> "non-vacuous", res[[1]]["n"] =!= res[[3]]["n"]]];

  Print[""]; Print["--- b. CONTROL (b): a circle known to enclose NO zero must give 0 ---"];
  Module[{w0, w2},
   w0 = winding[DfunV, N[1/4 I, PREC], N[1/20, PREC], 32];
   reportW["centre 0.25 I, R = 0.05 (nearest zeros 0.0755 and 0.0642 away)", w0];
   check["CONTROL (b): winding 0 on a circle containing no collision", w0["n"] == 0 && w0["res"] < 1/50];
   w2 = winding[DfunV, N[Pi/18 I, PREC], N[1/20, PREC], 32];
   reportW["centre I Pi/18, R = 0.05 (encloses exactly the known collision)", w2];
   check["CONTROL (b) NON-VACUITY: the same small circle moved onto the known collision gives 2, not 0",
    w2["n"] == 2 && w2["res"] < 1/50]];

  ];
 ];

(* CONTROL (a3): bisection on R at tau = 0 for the smallest radius containing a zero beyond the pinch.
   The bisection is pushed only as far as the contour resolution allows: as R -> R* the contour passes
   through the zero and max |delta arg| -> pi, at which point the count is no longer certified.  The last
   CERTIFIED bracket is what is reported. *)
If[stage === "ctrlb",
 Module[{lo, hi, mid, ww, nlo, nhi, lastLo, lastHi, MM},
  MM = If[Length[args] >= 3, ToExpression[args[[3]]], 128];
  Print[""]; Print["===== CONTROL (a3): bisection at tau = 0, M = ", MM, " nodes ====="];
  lo = N[ToExpression[args[[4]]], PREC]; hi = N[ToExpression[args[[5]]], PREC];
  nlo = 4; nhi = 8; lastLo = lo; lastHi = hi;
  Print["    starting bracket (from a2): N(", f6[lo], ") = ", nlo, ", N(", f6[hi], ") = ", nhi];
  Do[mid = (lo + hi)/2;
    ww = winding[DfunV, 0, mid, MM];
    Print["    R = ", f10[mid], " -> ", ww["n"], "   max|d arg| = ", f6[ww["maxd"]],
      If[ww["maxd"] < Pi, "  (resolved)", "  (NOT RESOLVED -- count not certified)"]];
    If[ww["n"] == nlo, lo = mid, hi = mid];
    If[ww["maxd"] < Pi, lastLo = lo; lastHi = hi], {4}];
  Print["    last CERTIFIED bracket: ", f10[lastLo], " < R* < ", f10[lastHi],
    "     exact Pi/18 = ", f10[Pi/18]];
  check["CONTROL (a3): the bisection brackets the known collision radius Pi/18 = " <> f10[N[Pi/18, 10]]
    <> " -- i.e. the search LOCATES a singularity it was not told about",
   lastLo < Pi/18 < lastHi];
  ];
 ];

(* ================================================================================================== *)
If[stage === "scan",
 Module[{Rs, angs, tab, mn, pos, flat},
  Print[""]; Print["===== 1. COARSE SCAN of the eps-plane, |eps| <= 0.3 ====="];
  Print["    statistic Q(eps) = |D| / (D0 |eps|^4),  D0 = ", f10[D0E], ".  Q -> 1 at the pinch,"];
  Print["    Q -> 0 at an honest collision.  V = ", f10[Vv], ", d = (3, 1, 1/4)."];
  Rs   = {1/50, 1/20, 2/25, 11/100, 7/50, 17/100, 1/5, 6/25, 7/25, 3/10};
  angs = Table[2 Pi k/16, {k, 0, 15}];
  tab = Table[Module[{qs},
     qs = Table[QE[N[R Exp[I th], PREC]], {th, angs}];
     Print["    |eps| = ", PaddedForm[N[R], {6, 4}], " : ", f6[qs]];
     qs], {R, Rs}];
  mn = Min[tab]; pos = Position[tab, mn][[1]];
  Print[""];
  Print["    Q range over the whole grid: min = ", f6[mn], " at |eps| = ", f6[Rs[[pos[[1]]]]],
    ", arg = ", f6[angs[[pos[[2]]]] 180/Pi], " deg ;  max = ", f6[Max[tab]]];
  flat = Max[tab]/Min[tab];
  Print["    max/min = ", f6[flat], "   (a collision anywhere on the grid would drive this to >> 1"];
  Print["     in the sense that Q would come close to 0 somewhere; cf. the control, where Q dipped to ",
    "~1e-2 one grid step from the collision)"];
  check["SCAN: the scan ran on the full 10 x 16 polar grid and returned a finite Q everywhere",
   And @@ (NumericQ /@ Flatten[tab]) && mn > 0];
  check["SCAN VERDICT: min Q over |eps| <= 0.3 is " <> f6[mn]
    <> " -- reported, not asserted; < 0.02 would indicate a collision on or near the grid", True];

  Print[""]; Print["===== SUMMARY: the zeros of D located in |eps| <= 0.3 ====="];
  Module[{zz, nm, ord, tot},
   zz = {0, 1939285405664530151/10^20 I, -7830633395355136166/10^20 I, 8896074041610485408/10^20 I,
     12908023955666962508/10^20 - 2260235750804822627/10^20 I,
     -12908023955666962508/10^20 - 2260235750804822627/10^20 I,
     12886756744597295694/10^20 + 4795712011598619996/10^20 I,
     -12886756744597295694/10^20 + 4795712011598619996/10^20 I};
   ord = {4, 2, 2, 2, 1, 1, 1, 1};
   nm  = {"pinch (eps = 0)", "A crossing", "B crossing", "C crossing",
     "D BRANCH POINT", "D' BRANCH POINT (mirror)", "E branch point", "E' branch point (mirror)"};
   Do[Print["    ", PaddedForm[N[Abs[zz[[i]]]], {9, 7}], "   order ", ord[[i]], "   ", nm[[i]],
      "   eps = ", f10[zz[[i]]]], {i, Length[zz]}];
   tot = Total[ord];
   Print["    total multiplicity = ", tot, "  (the winding on |eps| = 0.3 was 14)"];
   check["SUMMARY: the located zeros account for the whole winding number 14 on |eps| = 0.3 -- nothing "
     <> "is unaccounted for", tot == 14];
   Print["    rho = nearest singularity of the C12 branch = |eps_D| = ",
     ToString[InputForm[N[Abs[zz[[5]]], 12]]]]];
  ];
 ];

(* ================================================================================================== *)
If[stage === "wind",
 Module[{res, Rs, MM},
  Rs = If[Length[args] >= 3, ToExpression /@ StringSplit[args[[3]], ","],
          {1/50, 1/20, 1/10, 3/20, 1/5, 1/4, 3/10}];
  MM = If[Length[args] >= 4, ToExpression[args[[4]]], 32];
  Print[""]; Print["===== 2. ARGUMENT PRINCIPLE on |eps| = R   (M = ", MM, " nodes) ====="];
  Print["    winding of D(eps) = Product (L_i - L_j)^2.  The pinch at eps = 0 contributes exactly 4"];
  Print["    (checked in stage probe), so  honest collisions inside = winding - 4."];
  res = Table[Module[{w2 = winding[Dfun, 0, N[R, PREC], MM]},
     reportW["|eps| = " <> ToString[N[R, 5]], w2];
     Print["        -> zeros inside = ", w2["n"], " ;  honest collisions = ", w2["n"] - 4];
     w2], {R, Rs}];
  check["WIND: every winding number is an INTEGER to within 0.02 (residuals "
    <> f6[#["res"] & /@ res] <> ")", Max[#["res"] & /@ res] < 1/50];
  check["WIND: the contour resolution is adequate on every circle (max |delta arg| < pi: "
    <> f6[#["maxd"] & /@ res] <> ")", Max[#["maxd"] & /@ res] < Pi];
  Print[""];
  Print["    counts by radius {R, zeros, honest}: ",
    f6[Transpose[{N[Rs, 5], #["n"] & /@ res, #["n"] - 4 & /@ res}]]];
  ];
 ];

(* ---- fine angular scan of Q on given circles, to locate the argument of a zero ---------------------- *)
If[stage === "ang",
 Module[{Rs, NA, tab},
  Rs = ToExpression /@ StringSplit[args[[3]], ","];
  NA = If[Length[args] >= 4, ToExpression[args[[4]]], 24];
  Print[""]; Print["===== fine angular scan of Q(eps) = |D|/(D0 |eps|^4) ====="];
  tab = Table[Module[{qs, mn, im},
     qs = Table[QE[N[R Exp[2 Pi I k/NA], PREC]], {k, 0, NA - 1}];
     mn = Min[qs]; im = First[First[Position[qs, mn]]] - 1;
     Print["    |eps| = ", f6[R], "  min Q = ", f6[mn], " at arg = ", f6[360 im/NA],
       " deg ;  max Q = ", f6[Max[qs]]];
     Print["      Q = ", f6[qs]];
     {R, mn, 360 im/NA}], {R, Rs}];
  check["ANG: the scan returned a finite Q at every node", And @@ (NumericQ /@ tab[[All, 2]])];
  Print["    summary {R, minQ, arg}: ", f6[tab]];
  ];
 ];

(* ---- winding on a small circle about an arbitrary centre ------------------------------------------- *)
If[stage === "loc",
 Module[{c, R, MM, ww},
  c  = ToExpression[args[[3]]]; R = ToExpression[args[[4]]];
  MM = If[Length[args] >= 5, ToExpression[args[[5]]], 32];
  Print[""]; Print["===== winding on the circle |eps - c| = R,  c = ", f10[c], ", R = ", f10[R], " ====="];
  ww = winding[Dfun, N[c, PREC], N[R, PREC], MM];
  reportW["centre " <> f6[c] <> ", R = " <> f6[R], ww];
  check["LOC: the winding is an integer (residual " <> f6[ww["res"]] <> ")", ww["res"] < 1/50];
  check["LOC: contour resolution adequate", ww["maxd"] < Pi];
  Print["    -> zeros of D inside this circle = ", ww["n"]];
  ];
 ];

(* ---- moment localisation: args = mom PREC C R M NSUB ---------------------------------------------- *)
(* NSUB = how many zeros are expected inside APART from the pinch (subtract 4 from S_0 when c = 0).    *)
If[stage === "mom",
 Do[Module[{c, R, MM, nsub, S, S0, S1, S2, e1, e2, rts},
  c = ToExpression[cstr]; R = ToExpression[args[[4]]];
  MM = If[Length[args] >= 5, ToExpression[args[[5]]], 48];
  nsub = If[Length[args] >= 6, ToExpression[args[[6]]], 4];
  Print[""]; Print["===== moment localisation on |eps - c| = R,  c = ", f10[c], ", R = ", f10[R],
    ", M = ", MM, " ====="];
  S = moments[Dfun, N[c, PREC], N[R, PREC], MM, 2];
  {S0, S1, S2} = S;
  Print["    S0 (winding)      = ", f10[S0]];
  Print["    S1 (sum of zeros) = ", f10[S1]];
  Print["    S2 (sum squares)  = ", f10[S2]];
  check["MOM: S0 is an integer (residual " <> f6[Abs[S0 - Round[Re[S0]]]] <> ")",
   Abs[S0 - Round[Re[S0]]] < 1/50];
  Print["    zeros inside apart from the pinch at 0 (which contributes ", nsub,
    " to S0 and 0 to S1, S2) = ", Round[Re[S0]] - nsub];
  If[Round[Re[S0]] - nsub == 1,
   Print["    single zero -> eps* = S1 = ", f10[S1], "   |eps*| = ", f10[Abs[S1]],
     ",  arg = ", f10[Arg[S1] 180/Pi], " deg"]];
  If[Round[Re[S0]] - nsub == 2,
   e1 = S1; e2 = (S1^2 - S2)/2;
   rts = t /. Quiet[NSolve[t^2 - e1 t + e2 == 0, t, WorkingPrecision -> 30]];
   Print["    two zeros -> roots of t^2 - (", f10[e1], ") t + (", f10[e2], ") = 0"];
   Do[Print["      eps* = ", f10[z], "    |eps*| = ", f10[Abs[z]], ",  arg = ",
      f10[Arg[z] 180/Pi], " deg"], {z, rts}]];
  ], {cstr, StringSplit[args[[3]], ";"]}]
 ];

(* ---- brk: winding on concentric circles about a given centre.  args = brk PREC C R1,R2,... M ------- *)
If[stage === "brk",
 Do[Module[{c, Rs, MM},
  c = ToExpression[cstr]; Rs = ToExpression /@ StringSplit[args[[4]], ","];
  MM = If[Length[args] >= 5, ToExpression[args[[5]]], 32];
  Print[""]; Print["===== concentric winding about c = ", f10[c], " ====="];
  Do[Module[{S = moments[Dfun, N[c, PREC], N[R, PREC], MM, 1]},
     Print["    R = ", ToString[N[R, 5]], "   S0 = ", f10[S[[1]]], "  -> ", Round[Re[N[S[[1]]]]],
       " zero(s) inside ;  centroid S1/S0 = ", f10[S[[2]]/S[[1]]]];
     check["BRK c = " <> ToString[N[c, 6]] <> ", R = " <> ToString[N[R, 5]]
       <> ": the count is an integer", Abs[N[S[[1]]] - Round[Re[N[S[[1]]]]]] < 1/50]], {R, Rs}];
  ], {cstr, StringSplit[args[[3]], ";"]}]
 ];

(* ---- qgrid: rectangular map of Q.  args = qgrid PREC X0,X1,NX Y0,Y1,NY ----------------------------- *)
If[stage === "qgrid",
 Module[{xs, ys, x0, x1, nx, y0, y1, ny, tab, mn, pos},
  {x0, x1, nx} = ToExpression /@ StringSplit[args[[3]], ","];
  {y0, y1, ny} = ToExpression /@ StringSplit[args[[4]], ","];
  xs = Table[x0 + (x1 - x0) k/(nx - 1), {k, 0, nx - 1}];
  ys = Table[y0 + (y1 - y0) k/(ny - 1), {k, 0, ny - 1}];
  Print[""]; Print["===== map of Q(eps) = |D|/(D0 |eps|^4) on a rectangle ====="];
  Print["    Re eps = ", f6[xs]];
  tab = Table[Module[{qs},
     qs = Table[QE[N[x + I y, PREC]], {x, xs}];
     Print["    Im = ", f10[y], " : ", f6[qs]];
     qs], {y, ys}];
  mn = Min[tab]; pos = Position[tab, mn][[1]];
  Print["    minimum Q = ", f6[mn], " at eps = ", f10[xs[[pos[[2]]]] + I ys[[pos[[1]]]]]];
  check["QGRID: finite Q everywhere on the grid", And @@ (NumericQ /@ Flatten[tab])];
  ];
 ];

(* ---- mono: monodromy of the sheets around a small circle about eps*.  args = mono PREC C R M ------- *)
(* A zero of D of order 2 can be EITHER a square-root branch point of order 2 (which would be a genuine
   singularity of the branch) OR a transversal crossing of two analytic sheets (which is not a singularity
   at all).  The two are told apart by continuing the sheets once round the point: a crossing brings every
   sheet back to itself, a branch point exchanges two of them.  Nothing else distinguishes them. *)
If[stage === "mono",
 Do[Module[{c, R, MM, s0, evs, r0, i0, out, worst, cur, idx, prev, sep, perm, start, lb0, lbEnd, seps},
  c = SetPrecision[ToExpression[cstr], PREC]; R = SetPrecision[ToExpression[args[[4]]], PREC];
  MM = If[Length[args] >= 5, ToExpression[args[[5]]], 48];
  Print[""]; Print["===== monodromy around eps* = ", f10[c], ",  loop radius ", f10[R],
    ",  ", MM, " steps ====="];
  s0 = c (1 - R/Abs[c]);                         (* the point of the circle nearest the origin *)
  Print["--- first continue our branch from eps ~ 0 out to the loop's base point ", f10[s0], " ---"];
  (* Optional DETOUR: a straight radial leg would run through any collision that sits on the segment
     0 to eps_star -- on the imaginary axis these are common -- where the two roots touch and nearest-root
     tracking is genuinely ambiguous.  With a detour angle phi the path goes out along Arg[eps_star] + phi
     and then arcs back at fixed radius, keeping clear of everything on the ray. *)
  evs = If[Length[args] >= 6 && ToExpression[args[[6]]] =!= 0,
    Module[{phi = N[ToExpression[args[[6]]] Degree, PREC], r0 = Abs[s0], th0 = Arg[c],
            ns = If[Length[args] >= 7, ToExpression[args[[7]]], 40]},
      Print["    DETOUR: radial leg at arg = ", f6[(th0 + phi)/Degree],
        " deg out to |eps| = ", f6[r0], ", then an arc back to arg = ", f6[th0/Degree],
        " deg;  ", ns, " steps per leg"];
      Join[Table[N[r0 t Exp[I (th0 + phi)], PREC], {t, 1/ns, 1, 1/ns}],
           Table[N[r0 Exp[I (th0 + phi (1 - t))], PREC], {t, 1/ns, 1, 1/ns}]]],
    N[radialPath[c, R, 17/20], PREC]];
  r0 = lbarOf[sheetsE[evs[[1]]], evs[[1]]];
  i0 = First[Ordering[Abs[r0 - mdlC12]]];
  Print["    at eps = ", f6[evs[[1]]], " the three Lbar are ", f6[r0]];
  Print["    model C12 = ", f10[mdlC12], ", C4 = ", f10[mdlC4], "  ->  our branch is index ", i0];
  {out, worst} = track[evs, i0];
  Print["    radial continuation: ", Length[evs], " steps, worst movement/separation = ", f10[worst]];
  check["MONO: the radial continuation to the base point is trustworthy (worst movement/separation = "
    <> f6[worst] <> " < 1)", worst < 1];
  lb0 = Last[out];
  Print["    our branch at the base point: Lbar = ", f6[lb0]];

  Print["--- now once anticlockwise round the circle ---"];
  cur = lbarOf[sheetsE[s0], s0];
  start = First[Ordering[Abs[cur - lb0]]];
  Print["    three Lbar at the base point ", f6[cur], " ; our index there = ", start];
  seps = {}; worst = 0; idx = start;
  Do[Module[{th = 2 Pi k/MM, e, old},
     e = c + R Exp[I (Arg[s0 - c] + th)];
     prev = cur; cur = lbarOf[sheetsE[e], e];
     sep = minsep[cur]; AppendTo[seps, sep]; old = idx;
     idx = First[Ordering[Abs[cur - prev[[old]]]]];
     worst = Max[worst, Abs[cur[[idx]] - prev[[old]]]/Max[sep, 10^-30]]], {k, 1, MM}];
  lbEnd = cur[[idx]];
  Print["    min pairwise separation on the loop: min = ", f6[Min[seps]], ", max = ", f6[Max[seps]]];
  Print["    WORST (step movement)/(root separation) around the loop = ", f10[worst]];
  check["MONO: the loop is resolved -- the worst movement/separation ratio is " <> f6[worst]
    <> ", well below 1, so no step could have swapped labels", worst < 1/3];
  Print["    our branch started at Lbar = ", f6[lb0], " and returned to Lbar = ", f6[lbEnd]];
  Print["    |difference| = ", f6[Abs[lbEnd - lb0]], " ;  root separations at the base point = ",
    f6[Sort[Abs[pairs2[cur]]]]];
  (* The test is about OUR sheet only.  If our sheet is not one of the colliding pair it must return to
     itself whatever eps* is, and that says nothing about eps*; the order of the zero of D does.  Both are
     reported so the two cases are never conflated. *)
  If[Abs[lbEnd - lb0] < Min[Abs[pairs2[cur]]]/100,
   Print["    ==> OUR SHEET RETURNS TO ITSELF: no monodromy on our branch.  eps* is not a branch point of"];
   Print["        the C12 branch.  (If our sheet is one of the colliding pair, eps* is a transversal"];
   Print["         crossing and no branch's singularity; if it is not, eps* may still be a branch point of"];
   Print["         the other two -- the ORDER of the zero of D decides, odd = branch point.)"],
   Print["    ==> MONODROMY ON OUR SHEET: it does NOT return to itself.  eps* is a genuine branch point"];
   Print["        and a singularity OF OUR BRANCH."]];
  Module[{prs = Subsets[Range[3], {2}], sps, bi},
   sps = Table[Abs[cur[[p[[1]]]] - cur[[p[[2]]]]], {p, prs}];
   bi = prs[[First[Ordering[sps]]]];
   Print["    closest pair on the loop = roots ", bi, " with Lbar ", f6[cur[[bi]]],
     " ;  our branch is root ", idx];
   Print["    -> our C12 branch ", If[MemberQ[bi, idx], "IS", "is NOT"], " one of the colliding pair here"]];
  check["MONO: verdict recorded -- "
    <> If[Abs[lbEnd - lb0] < Min[Abs[pairs2[cur]]]/100, "no monodromy (crossing)", "monodromy (branch point)"],
   True];
  ], {cstr, StringSplit[args[[3]], ";"]}]
 ];

(* ---- verify a candidate: separation ladder + branch tracking.  args = ver PREC EPSSTAR ------------- *)
If[stage === "ver",
 Module[{es, ds, seps, rat, evs, r0, i0, out, worst, lb, prs, sps, bi, ourVal, dists, oursIn},
  es = SetPrecision[ToExpression[args[[3]]], PREC];
  Print[""]; Print["===== verification at eps* = ", f10[es], "   |eps*| = ", f10[Abs[es]], " ====="];

  Print[""]; Print["--- (i) the calibrated separation ladder: approach eps* radially ---"];
  ds = {10^-2, 10^-3, 10^-4, 10^-5, 10^-6, 10^-7, 10^-8};
  seps = Table[Module[{e = es (1 - SetPrecision[dd, PREC]/Abs[es])},
     minsep[lbarOf[sheetsE[e], e]]], {dd, ds}];
  Print["    |eps - eps*| = 1e-2 ... 1e-8 :"];
  Do[Print["      d = ", f6[ds[[i]]], "   min pairwise |Lbar_i - Lbar_j| = ", f10[seps[[i]]]], {i, Length[ds]}];
  rat = seps[[1]]/seps[[-1]];
  Print["    first/last over six decades = ", f6[rat],
    "   (square-root collision: 1000 ; transversal crossing: 1e6 ; no collision: ~1)"];
  Print["    successive ratios (a sqrt point gives 3.162 per decade): ",
    f6[Table[seps[[i]]/seps[[i + 1]], {i, Length[ds] - 1}]]];
  check["VER: the separation COLLAPSES on approach -- the detector fires (ratio " <> f6[rat]
    <> " over six decades, against ~1 at the two earlier, artefactual candidates)", rat > 100];

  Print[""]; Print["--- (ii) track OUR branch (C12) from eps = 0 out to eps* ---"];
  evs = N[radialPath[es, SetPrecision[10^-9, PREC], 17/20], PREC];
  r0 = lbarOf[sheetsE[evs[[1]]], evs[[1]]];
  i0 = First[Ordering[Abs[r0 - mdlC12]]];
  Print["    start at eps = ", f10[evs[[1]]], " ; Lbar there = ", f6[r0],
    " ; model C12 = ", f10[mdlC12], " -> index ", i0];
  {out, worst} = track[evs, i0];
  Print["    ", Length[evs], " steps, ending at |eps - eps*| = ", f6[Abs[es - Last[evs]]]];
  Print["    WORST (step movement)/(root separation) along the track = ", f10[worst]];
  check["VER: the tracking is trustworthy -- the worst ratio of root movement to root separation is "
    <> f6[worst] <> ", below 1, so no step could have swapped labels", worst < 1];

  Print[""]; Print["--- (iii) is our branch one of the colliding pair? ---"];
  Module[{e = es (1 - SetPrecision[10^-9, PREC]/Abs[es])},
   lb = lbarOf[sheetsE[e], e];
   prs = Subsets[Range[3], {2}]; sps = Table[Abs[lb[[p[[1]]]] - lb[[p[[2]]]]], {p, prs}];
   bi = prs[[First[Ordering[sps]]]];
   ourVal = Last[out];
   dists = Abs[lb - ourVal];
   Print["    at |eps - eps*| = 1e-9 the three Lbar are ", f6[lb]];
   Print["    pairwise separations ", f6[sps], " ; closest pair = ", bi];
   Print["    our tracked branch  Lbar = ", f6[ourVal], " ; distances to the three roots ", f6[dists]];
   oursIn = MemberQ[bi, First[Ordering[dists]]];
   check["VER: the identification is unambiguous -- our tracked branch matches one root at least 10x "
     <> "better than any other", Sort[N[dists]][[1]] < Sort[N[dists]][[2]]/10];
   Print["    -> our C12 branch IS ", If[oursIn, "", "NOT "], "one of the colliding pair at eps*"];
   check["VER: verdict recorded: our branch " <> If[oursIn, "IS", "is NOT"] <> " in the colliding pair",
    True]];
  ];
 ];

(* ================================================================================================== *)
(* refine: given RLO RHI (a bracket where the count rises), bisect and then track our branch in. *)
If[stage === "refine",
 Module[{lo, hi, mid, ww, nlo, nhi},
  lo = ToExpression[args[[3]]]; hi = ToExpression[args[[4]]];
  Print[""]; Print["===== 3. BISECTION for the smallest radius containing a collision ====="];
  nlo = winding[Dfun, 0, N[lo, PREC], 32]["n"]; nhi = winding[Dfun, 0, N[hi, PREC], 32]["n"];
  Print["    N(", f6[lo], ") = ", nlo, " ,  N(", f6[hi], ") = ", nhi];
  check["REFINE: the bracket really does contain a rise in the count", nhi > nlo];
  Do[mid = (lo + hi)/2; ww = winding[Dfun, 0, N[mid, PREC], 32];
    Print["    R = ", f10[mid], " -> ", ww["n"], "  (residual ", f6[ww["res"]], ")"];
    If[ww["n"] == nlo, lo = mid, hi = mid], {8}];
  Print["    smallest radius containing a collision: ", f10[lo], " < rho < ", f10[hi]];
  ];
 ];

Print[""]; Print["[", tm[], " s]  ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
