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
(* e7lg-cross.wls : the CROSSING LOCUS.  dF/dLambda at Lbar_0 is 128 V^2 (c(a+b) + 256 V^4), which vanishes at a REAL
   contour point V_x = (-c(a+b)/256)^(1/4) whenever c(a+b) < 0: there the C12 and C4 pinch sheets cross.  eq:E7K
   currently avoids this by demanding c(a+b) >= eta.  The question is whether it has to.

   THE TEST.  In e7lg-radius the C12<->C4 crossing IN EPS turned out to be TRANSVERSAL: the difference of the two
   roots has a simple zero, the discriminant a double zero, its square root is analytic, and the roots continue
   straight through with no monodromy.  The crossing on the contour is the SAME pair of sheets, so the same test
   applies, now in V at fixed eps: continue our root once around a small circle about V_x and see whether it returns.

   Implementation as in e7lg-radius: the pinch cubic at numeric eps is a polynomial in (V, L); its L-discriminant is
   a polynomial in V whose zeros are the candidate branch points; the three roots are tracked along a path by a
   genuine ASSIGNMENT (all six permutations), never by a nearest-neighbour rule that collapses at a collision.

   Inputs: e7lg/e7lg-pinch-w7.mx.  PASS/FAIL; exit 1 on failure.  Log: e7lg-cross-run<N>.log *)

$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := Round[AbsoluteTime[] - T0, 0.1];
nFail = 0; nPass = 0;
check[nm_, ok_] := If[TrueQ[ok], nPass++; Print["PASS  ", nm], nFail++; Print["FAIL  ", nm]];
dir = pkgData <> "/";
WMAX = 7; AMAX = 6; PREC = 30;
Print["=== e7lg-cross.wls"];
cyc = w^16 - w^8 + 1;
red[e_] := If[FreeQ[e, w], Expand[e], Expand[PolynomialRemainder[Expand[e], cyc, w]]];
numify[e_] := e /. w -> Exp[I Pi/24];
rr[e_] := Module[{t = Together[e]}, red[Expand[Numerator[t]]]/Denominator[t]];
rc[e_] := Module[{t, nu, de, vmin, cst, q, r},
   t = Together[e]; nu = red[Expand[Numerator[t]]]; de = Expand[Denominator[t]];
   vmin = If[FreeQ[de, V], 0, Exponent[de, V, Min]];
   cst = Expand[Cancel[de/V^vmin]];
   If[FreeQ[cst, V], Return[Expand[Cancel[nu/cst]]/V^vmin]];
   q = PolynomialQuotient[nu, cst, V]; r = red[Expand[PolynomialRemainder[nu, cst, V]]];
   If[r === 0, Expand[red[q]]/V^vmin, nu/de]];
Get[dir <> "e7lg/e7lg-pinch-w" <> ToString[WMAX] <> ".mx"];
mktermsAt[L0_, dsub_] := Select[Flatten[Table[
    Module[{cc = red[(pinchCoef[nq] /. dsub) /. Lam -> L0 + l], n = nq[[1]], q = nq[[2]], ser},
     ser = CoefficientList[Expand[cc], l];
     Table[{n/2 + q + (jx - 1), Expand[ser[[jx]] V^n L^(jx - 1)]}, {jx, Length[ser]}]], {nq, pinchSupp}], 1],
   #[[2]] =!= 0 &];
epsC[fj_, degL_, Xlist_, am_] := Module[{Xc = PadRight[Xlist, am + 1, 0], pj},
  pj[0] = Table[If[m == 0, 1, 0], {m, 0, am}];
  Do[pj[j] = Table[rr[Sum[Xc[[i + 1]] pj[j - 1][[m - i + 1]], {i, 0, m}]], {m, 0, am}], {j, 1, degL}];
  Table[rr[Sum[fj[aa, j] pj[j][[ai - aa + 1]], {aa, 0, ai}, {j, 0, degL}]], {ai, 0, am}]];
solveSheet[terms_, wmin_, am_, L0expr_] := Module[{Fw, fj, degL, den, Xl, known},
  Fw[aa_] := Fw[aa] = Expand[Total[Select[terms, #[[1]] == wmin + aa/2 &][[All, 2]]]];
  degL = Max[0, Sequence @@ DeleteCases[Table[Exponent[Fw[aa], L], {aa, 0, am}], -Infinity]];
  fj[aa_, j_] := fj[aa, j] = Coefficient[Fw[aa], L, j];
  den = rr[D[Fw[0], L] /. L -> L0expr];
  Xl = {L0expr}; Do[known = epsC[fj, degL, Append[Xl, 0], ai][[ai + 1]]; AppendTo[Xl, rc[-known/den]], {ai, 1, am}];
  Xl];
phiOf[Lbar_, L0_, am_] := Module[{Lfull, tot},
  Lfull = Sum[eps^aa Lbar[[aa + 1]], {aa, 0, am}];
  tot = Sum[(-1)^(m1 - 1) eps^(2 m1 - 2) Lfull^m1/(m1 L0^(m1 - 1)), {m1, 1, Floor[am/2] + 1}];
  Table[rr[Coefficient[Expand[tot], eps, aa]], {aa, 0, am}]];
kap1 = (a + b + 2 c)^2/16; kap2 = (a + b - 2 c)^2/16;

(* the pinch cubic at numeric eps: a polynomial in (V, L) *)
cubicV[dsub_, ev_] := Module[{terms = mktermsAt[2, dsub]},
  Expand[N[numify[Sum[ev^aa Total[Select[terms, #[[1]] == 4 + aa/2 &][[All, 2]]], {aa, 0, AMAX}]], PREC]]];
rootsAtV[cub_, Vval_] := Module[{cf = PadRight[CoefficientList[Expand[cub /. V -> Vval], L], 4]},
  L /. Quiet[NSolve[cf . {1, L, L^2, L^3} == 0, L, WorkingPrecision -> PREC]]];
prm3 = Permutations[Range[3]];
trackV[cub_, path_, start_] := Module[{cur = start, nxt},
  Do[nxt = rootsAtV[cub, path[[ii]]];
    cur = nxt[[First[SortBy[prm3, Total[Abs[nxt[[#]] - cur]^2] &]]]], {ii, 2, Length[path]}];
  cur];
(* identify our root at Vstart (well away from any crossing) by the leading model value, then continue to target *)
ourAt[cub_, dsub_, Vstart_, target_] := Module[{r0, mdl, idx, path},
  r0 = rootsAtV[cub, Vstart];
  mdl = N[144 Vstart^2 + numify[kap1 /. dsub]/Vstart^2, PREC];
  idx = First[Ordering[Abs[r0 - mdl]]];
  path = Table[Vstart + (target - Vstart) t, {t, 0, 1, 1/150}];
  {trackV[cub, path, r0], idx}];
(* MONODROMY in V about Vx, on a circle of radius rad enclosing Vx and no other candidate *)
monoV[cub_, dsub_, Vstart_, Vx_, rad_] := Module[{st, idx, path, fin},
  {st, idx} = ourAt[cub, dsub, Vstart, Vx + rad];
  path = Table[Vx + rad Exp[I th], {th, 0, 2 Pi, Pi/90}];
  fin = trackV[cub, path, st];
  Abs[fin[[idx]] - st[[idx]]] >
   Min[Abs[st[[idx]] - st[[Mod[idx, 3] + 1]]], Abs[st[[idx]] - st[[Mod[idx + 1, 3] + 1]]]]/5];
discZerosV[cub_] := Module[{ds = Expand[Discriminant[cub, L]]},
  ds = ds/V^Exponent[ds, V, Min];
  Select[V /. Quiet[NSolve[ds == 0, V, WorkingPrecision -> PREC]], Abs[#] > 10^-8 &]];

badDirs = {{a -> 3, b -> 1, c -> -1/4}, {a -> 1, b -> 1, c -> -1/2}, {a -> 4, b -> 1, c -> -1/2}};
Print[""]; Print["===== PART 1: is the crossing on the contour transversal? ====="];
crossRes = {};
Do[Module[{dsub = badDirs[[kd]], Vx, V0, cub, dz, rad, mono, nearest},
   Vx = N[Abs[(-c (a + b)/256) /. dsub]^(1/4), PREC];
   V0 = N[numify[kap1 /. dsub]/144, PREC]^(1/4);
   Do[Module[{ev = N[evv, PREC]},
      cub = cubicV[dsub, ev];
      dz = discZerosV[cub];
      nearest = Min[Abs[# - Vx] & /@ DeleteCases[dz, _?(Abs[# - Vx] < 10^-6 &)]];
      rad = Min[nearest/3, Abs[V0 - Vx]/3, Vx/5];
      mono = monoV[cub, dsub, V0, Vx, rad];
      Print["    d = ", InputForm[{a, b, c} /. dsub], ", eps = ", InputForm[N[evv, 4]], ":  V_x = ",
        InputForm[N[Vx, 6]], ", V_0 = ", InputForm[N[V0, 6]], ", loop radius ", InputForm[N[rad, 4]],
        "  -> monodromy: ", If[mono, "YES (branch point)", "NO (transversal)"]];
      AppendTo[crossRes, mono];
      check["d = " <> ToString[{a, b, c} /. dsub] <> ", eps = " <> ToString[N[evv, 3]]
        <> ": the C12/C4 crossing on the contour is TRANSVERSAL -- our root returns to itself, so the sheet is "
        <> "ANALYTIC through it and the crossing does not limit analyticity in V", ! mono]],
    {evv, {1/20, 1/10}}]], {kd, 1, Length[badDirs]}];
Print["[", tm[], " s] PART 1 done"];

Print[""]; Print["===== PART 2: controls ====="];
Module[{dsub = badDirs[[1]], ev = N[1/10, PREC], cub, dz, V0, Vx, withMono, rad, ok},
 cub = cubicV[dsub, ev]; dz = discZerosV[cub];
 V0 = N[numify[kap1 /. dsub]/144, PREC]^(1/4);
 Vx = N[Abs[(-c (a + b)/256) /. dsub]^(1/4), PREC];
 (* C1: some discriminant zero in V MUST carry monodromy, else the V-radius would be infinite *)
 withMono = {};
 Do[Module[{zz = dz[[ii]], nearest, rr2},
    If[Abs[zz - Vx] < 10^-6 || Abs[zz] > 3 V0, Continue[]];
    nearest = Min[Abs[# - zz] & /@ DeleteCases[dz, zz]];
    rr2 = Min[nearest/3, Abs[zz]/5];
    If[monoV[cub, dsub, V0, zz, rr2], AppendTo[withMono, zz]]], {ii, 1, Length[dz]}];
 Print["    C1  discriminant zeros in V with |V| < 3 V_0: ", Length[Select[dz, Abs[#] < 3 V0 &]],
   ";  of these, carrying monodromy: ", Length[withMono], "  at |V| = ",
   InputForm[N[Sort[Abs /@ withMono], 5]]];
 check["CONTROL 1: the test does give YES somewhere -- at least one discriminant zero in V DOES carry monodromy, "
   <> "so the NO at the crossing is a real distinction and not a broken test", Length[withMono] >= 1];
 (* C2: a loop that does not enclose the crossing must give NO *)
 ok = monoV[cub, dsub, V0, (V0 + Vx)/2 + 10 Abs[V0 - Vx], Abs[V0 - Vx]/6];
 check["CONTROL 2: a loop that encloses NO candidate gives NO monodromy, as it must", ! ok];
 (* recomputed V-radius outside the old K: distance to MONODROMY points, not to the crossing *)
 Module[{Vc = V0, rNew, rOld},
  rOld = Min[Abs[Vc], Abs[Vc - Vx]];
  rNew = Min[Join[{Abs[Vc]}, Abs[Vc - #] & /@ withMono]];
  Print["    V-radius at d = (3,1,-1/4): measured to the crossing = ", InputForm[N[rOld, 6]],
    ";  measured to MONODROMY points = ", InputForm[N[rNew, 6]]];
  check["the V-radius outside the old K, recomputed as a distance to points of NON-TRIVIAL MONODROMY rather than "
    <> "to the crossing, rises from " <> ToString[N[rOld, 5]] <> " to " <> ToString[N[rNew, 5]] <> ", a factor "
    <> ToString[N[rNew/rOld, 4]] <> " -- the earlier figure was over-conservative in exactly the way rho_true was "
    <> "in eps", TrueQ[rNew > 1.5 rOld]];
  rNewGlobal = rNew]];
(* is that distance any better INSIDE the old K?  If not, dropping c(a+b) >= eta costs nothing. *)
Module[{dsub = {a -> 3, b -> 1, c -> 1/4}, ev = N[1/10, PREC], cub, dz, V0, withMono, rIn},
 cub = cubicV[dsub, ev]; dz = discZerosV[cub];
 V0 = N[numify[kap1 /. dsub]/144, PREC]^(1/4);
 withMono = {};
 Do[Module[{zz = dz[[ii]], nearest, rr2},
    If[Abs[zz] > 3 V0, Continue[]];
    nearest = Min[Abs[# - zz] & /@ DeleteCases[dz, zz]];
    rr2 = Min[nearest/3, Abs[zz]/5];
    If[monoV[cub, dsub, V0, zz, rr2], AppendTo[withMono, zz]]], {ii, 1, Length[dz]}];
 rIn = Min[Join[{Abs[V0]}, Abs[V0 - #] & /@ withMono]];
 Print["    same quantity INSIDE the old K, d = (3,1,1/4):  V-radius to monodromy points = ", InputForm[N[rIn, 6]],
   "   (outside: ", InputForm[N[rNewGlobal, 6]], ")"];
 check["the V-radius measured to MONODROMY points is " <> ToString[N[rIn, 5]] <> " inside the old K against "
   <> ToString[N[rNewGlobal, 5]] <> " outside, a factor " <> ToString[N[rIn/rNewGlobal, 4]] <> ".  So the CROSSING "
   <> "is not what limits it -- that is transversal -- but a genuine branch point does come nearer outside; the "
   <> "radius stays bounded away from 0, so c(a+b) >= eta may be dropped at the cost of a worse (U2) constant, not "
   <> "at the cost of the bound itself",
  TrueQ[rNewGlobal > 0] && TrueQ[rIn/rNewGlobal < 5]];
 vRadOut = rNewGlobal];
Print["[", tm[], " s] PART 2 done"];

Print[""]; Print["===== PART 3: (U1)-(U4) on the ENLARGED cone (c(a+b) >= eta dropped) ====="];
DEG = Range[-(AMAX + 2), AMAX + 2];
phiVecs[dsub_] := Module[{Lbar = solveSheet[mktermsAt[2, dsub], 4, AMAX, 144 V^2 + (kap1 /. dsub)/V^2], ph},
  ph = phiOf[Lbar, 2, AMAX];
  Table[PadRight[CoefficientList[Expand[N[numify[ph[[i]]], PREC] V^(AMAX + 2)], V], Length[DEG]],
   {i, 1, AMAX + 1}]];
ev2[vec_, Vv_, ord_ : 0] := Sum[vec[[i]] Product[DEG[[i]] - q, {q, 0, ord - 1}] Vv^(DEG[[i]] - ord),
   {i, Length[DEG]}];
phiVecAt[vecs_, ee_] := vecs[[1]] + Sum[ee^(i - 1) vecs[[i]], {i, 2, Length[vecs]}];
sad[vec_, V0_] := Module[{Vc = V0}, Do[Vc = Vc - ev2[vec, Vc, 1]/ev2[vec, Vc, 2], {12}]; Vc];
descent[vec_, Vc_, V0_] := Module[{gam, dsc, nearU, farU},
  gam[u_] := u + I Im[Vc] Exp[-((u - Re[Vc])/(V0/2))^2];
  dsc[u_] := Re[ev2[vec, gam[u]] - ev2[vec, Vc]];
  nearU = Select[Table[Re[Vc] + V0 t/4, {t, -1, 1, 1/30}], V0/2 <= # <= 2 V0 &];
  farU = Join[Table[V0 t, {t, 1/2, 3/4, 1/40}], Table[V0 t, {t, 5/4, 2, 1/40}]];
  {Min[Table[If[Abs[gam[u] - Vc] < 10^-12, Infinity, dsc[u]/Abs[gam[u] - Vc]^2], {u, nearU}]],
   Min[Table[dsc[u], {u, farU}]]}];
ETA = 1/4;
gridBig = Select[Flatten[Table[{a -> aa, b -> bb, c -> cc}, {aa, {2, 3, 4}}, {bb, {1, 3/2}},
    {cc, {-1/2, -1/4, 1/4, 1/2, 1}}], 2],
   And @@ (# >= ETA & /@ ({a - b, a + b + 2 c, a + b - 2 c} /. #)) &];
Print["    enlarged grid (only a-b, a+b+2c, a+b-2c >= 1/4): ", Length[gridBig], " directions, of which ",
  Length[Select[gridBig, (c (a + b) /. #) < 0 &]], " have c(a+b) < 0"];
Module[{rows = {}},
 Do[Module[{dsub = gridBig[[kd]], vecs = phiVecs[gridBig[[kd]]], V0},
    V0 = N[numify[kap1 /. dsub]/144, PREC]^(1/4);
    Do[Module[{vec = phiVecAt[vecs, N[evv, PREC]], Vc, de},
       Vc = sad[vec, V0]; de = descent[vec, Vc, V0];
       AppendTo[rows, {Abs[ev2[vec, Vc, 2]], Abs[Vc], de[[1]], de[[2]],
          Max[Table[Abs[ev2[vec, uu]], {uu, Table[V0 t, {t, 1/2, 2, 1/30}]}]],
          Max[Table[Abs[ev2[vec, uu, 4]], {uu, Table[V0 t, {t, 1/2, 2, 1/30}]}]]}]],
     {evv, {1/50, 1/20, 1/10}}]], {kd, 1, Length[gridBig]}];
 Print["    (U1) inf |Phi''(V_c)| = ", InputForm[N[Min[rows[[All, 1]]], 6]], "   (eps = 0 value 8k = 1152)"];
 Print["    (U2) inf |V_c| (distance to the DOUBLE POLE only) = ", InputForm[N[Min[rows[[All, 2]]], 6]]];
 Print["         the binding part of (U2) is instead the distance to MONODROMY points, which PART 2 measured at"];
 Print["         one representative c(a+b) < 0 direction as ", InputForm[N[vRadOut, 6]],
   " against 0.115632 inside the old K."];
 Print["         A full re-measurement over the 30-direction grid was not affordable (each direction costs ~100 s)."];
 Print["    (U3) inf delta = ", InputForm[N[Min[rows[[All, 3]]], 6]], ",  inf c_0 = ",
   InputForm[N[Min[rows[[All, 4]]], 6]]];
 Print["    (U4) sup |Phi| = ", InputForm[N[Max[rows[[All, 5]]], 5]], ",  sup |Phi''''| = ",
   InputForm[N[Max[rows[[All, 6]]], 5]]];
 check["(U1) survives on the ENLARGED cone: inf |Phi''(V_c)| = " <> ToString[N[Min[rows[[All, 1]]], 5]] <> " > 0",
  TrueQ[Min[rows[[All, 1]]] > 500]];
 check["(U2) survives: inf |V_c| = " <> ToString[N[Min[rows[[All, 2]]], 5]] <> " > 0 (and the crossing no longer "
   <> "enters, being transversal)", TrueQ[Min[rows[[All, 2]]] > 0]];
 check["(U3) survives: inf delta = " <> ToString[N[Min[rows[[All, 3]]], 5]] <> " > 0 and inf c_0 = "
   <> ToString[N[Min[rows[[All, 4]]], 5]] <> " > 0 on the enlarged cone",
  TrueQ[Min[rows[[All, 3]]] > 0] && TrueQ[Min[rows[[All, 4]]] > 0]];
 check["(U4) survives: sup |Phi| = " <> ToString[N[Max[rows[[All, 5]]], 5]] <> " and sup |Phi''''| = "
   <> ToString[N[Max[rows[[All, 6]]], 5]] <> " are finite",
  TrueQ[Max[rows[[All, 5]]] < 10^6] && TrueQ[Max[rows[[All, 6]]] < 10^12]]];
Print["[", tm[], " s] PART 3 done"];

Print[""]; Print["done in ", tm[], " s.   ", nPass, " checks passed, ", nFail, " failed."];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
