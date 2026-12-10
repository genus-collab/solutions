(* ---------- node-aware root tracking (set at every step by setNodeInfo; empty until then) ---------- *)
ndInfoN = {}; ndInfoHP = {}; ndInfoR = {};
setNodeInfo[nds_, others_] := (ndInfoHP = SetPrecision[nds, hp]; ndInfoN = N[nds];
   ndInfoR = Table[Min[delta, 0.45 Min[Join[Abs[DeleteCases[ndInfoN, c] - c], Abs[N[others] - c]]]], {c, ndInfoN}]);
nearestNodeIdx[uN_] := If[ndInfoN === {}, 0, Module[{i = First[Ordering[Abs[ndInfoN - uN], 1]]}, If[Abs[uN - ndInfoN[[i]]] < ndInfoR[[i]], i, 0]]];
segDist[p_, a_, b_] := Module[{ab = b - a, s}, s = Clip[Re[(p - a) Conjugate[ab]]/Max[Abs[ab]^2, 10^-300], {0, 1}]; Abs[p - (a + s ab)]];
nodeStepBound[u1_, u2_] := If[ndInfoN === {}, Infinity, Module[{a = N[u1], b = N[u2], ds}, ds = Table[segDist[ndInfoN[[i]], a, b] - ndInfoR[[i]], {i, Length[ndInfoN]}];
   Min[Append[Pick[ndInfoR, Thread[ds < 0]], Infinity]]]];
(* w = (L - L')/(u - u_n), L' the partner (nearest other) root: analytic and nonvanishing in the node disc; the candidate whose w continues wPrev *)
wOfC[c_, L_, u_, ni_] := (L - otherLin[c, L])/(u - ndInfoHP[[ni]]);
selNode[c_, u_, ni_, wPrev_] := Module[{ws = Table[wOfC[c, c[[s]], u, ni], {s, Length[c]}], s0}, s0 = First[Ordering[Abs[ws - wPrev], 1]]; {c[[s0]], ws[[s0]]}];
(* tracking of the root along a straight path from u1 (root L1) to u2, in sub-steps <= step (and <= r_n/8 inside the disc of a node), with the
   geometric prediction L^2/L_previous on coarse sub-steps (step >= 1/8), the linear prediction 2L - L_previous on fine ones, and the continuity of
   w inside the node discs.  SAFETY (outside the node discs): a sub-step on which the chosen root moves by more than 3/10 of its distance to the
   nearest other root is not trusted: the whole stretch is re-tracked with half the sub-step (up to six halvings). *)
trackHazards = 0;
retrack[cv_, u1_, u2_, L1_, step0_: delta/4, depth_: 0] := Module[{n, us, R, L = L1, Lp = L1, pred, geo, Lo, other, ok = True, ni, nip = 0, wPrev = None, step, c},
   If[u1 === u2, Return[L1]]; step = Min[step0, nodeStepBound[u1, u2]/8]; geo = (step >= 1/8);
   n = Max[1, Ceiling[Abs[N[u2 - u1]]/step]];
   us = Table[u1 + (u2 - u1) i/n, {i, 1, n}]; R = rootsList[cv, muOf[us]];
   Do[Lo = L; ni = nearestNodeIdx[N[us[[j]]]]; c = R[[All, j]];
      If[ni > 0 && ni == nip && wPrev =!= None,
        {L, wPrev} = selNode[c, us[[j]], ni, wPrev],
        If[geo, pred = L^2/Lp; L = selLog[c, pred], pred = 2 L - Lp; L = selLin[c, pred]];
        wPrev = If[ni > 0, wOfC[c, L, us[[j]], ni], None]];
      nip = ni; Lp = Lo;
      If[ni == 0 && If[geo, logDist[L, Lo] > 0.3 logDist[L, otherLog[c, L]], Abs[L - Lo] > 0.3 Abs[L - otherLin[c, L]]], ok = False; Break[]], {j, n}];
   If[! ok && depth < 6, retrack[cv, u1, u2, L1, step/2, depth + 1], If[! ok, trackHazards++]; L]];
trackAlong[cv_, vs_] := Module[{L = leftRoot[cv, First[vs]], out}, out = {L};
   Do[L = retrack[cv, vs[[j - 1]], vs[[j]], L, delta/2]; AppendTo[out, L], {j, 2, Length[vs]}]; out];
(* ---------- the closed forms of Part B ---------- *)
Gf[s_, b_] := Gamma[(s + b)/2] Gamma[(s - b)/2]/(2 Gamma[s]);
P0cl = Exp[I Pi hV mRay] Gf[-hV, 0]/kS;
nSec = Length[iotaRay];
dPicl[c_] := hV Exp[I Pi (hV - 1) mRay] Sum[toC[tt[[2]]] Exp[I Pi tt[[1]] mRay/kS] Gf[1 - hV, tt[[1]]/kS], {tt, iotaRay[[c]]}]/kS;
predDtOf[dR_] := Sum[(MN . dR)[[c]] dPicl[c], {c, nSec}];        (* d/dt Pi at t = 0 along d: tau = M x, x = t d (root coordinates) *)
predDt = predDtOf[dRoot];

(* ============================== S1  the curve and the singular points at the start ============================== *)
section["S1  the curve along the path and the singular points of the integrand at the start"];
If[TT == 7,
  chk["the characters at t = 0 are those of the orbifold point, u(xi) = (-2, 3, -3, 0, 1, 0, 0), to 1e-40", Max[Abs[uOf7[0] - {-2, 3, -3, 0, 1, 0, 0}]] < 10^-40];
  Module[{cv = curveAt[3/10], a0, pr}, a0 = N[cfPol[[1]] /. Thread[uS -> uOf7[3/10]], hp]; pr = CoefficientList[Expand[Times @@ (mu - cv["a"])], mu];
   chk["A_0(mu; u(X)) = prod over the 56 weights of (mu - e^{<omega,X>}) at t = 3/10, coefficientwise to 1e-40 relative", Length[a0] == Length[pr] && Max[Abs[a0 - pr]/(Abs[pr] + 1)] < 10^-40]];
  Module[{lo = Table[First[Flatten[Position[cfPol[[j]], _?(# =!= 0 &), {1}, 1, Heads -> False]]], {j, 4}], hi = Length /@ cfPol},
   chk["the extreme coefficients of A_0..A_3 are u-independent: (1, -1, 1, -1) at mu^(0, 4, 10, 22) and at mu^(56, 52, 46, 34), so on C_k the root is ~ mu^-k and ~ mu^k with constant 1 at the two ends, for every t",
     lo - 1 == {0, 4, 10, 22} && hi - 1 == {56, 52, 46, 34} && Table[cfPol[[j, lo[[j]]]], {j, 4}] === {1, -1, 1, -1} && Table[cfPol[[j, hi[[j]]]], {j, 4}] === {1, -1, 1, -1}]];
  chk["A_3 = -mu^22 (mu-1)^2 (mu+1)^2 (mu^2+1)^4, independent of u (the poles of Lambda at mu^4 = 1 are fixed)", Expand[Coefficient[PL, Lam, 3] + mu^22 (mu - 1)^2 (mu + 1)^2 (mu^2 + 1)^4] === 0];
  Module[{cv = curveAt[1/10], ms, R, res}, ms = muOf[{-3/2, -1/3 + I/10, 1/5 - I/7, 7/5}]; R = rootsList[cv, ms];
   res = Max[Table[Abs[horner[A3list, ms[[i]]] R[[s, i]]^3 + horner[cv["A2"], ms[[i]]] R[[s, i]]^2 + horner[cv["A1"], ms[[i]]] R[[s, i]] + pcList[cv, {ms[[i]]}][[1]]]/
        (Abs[horner[A3list, ms[[i]]] R[[s, i]]^3] + Abs[pcList[cv, {ms[[i]]}][[1]]]), {s, 3}, {i, 4}]];
   chk["the Aberth-Ehrlich roots solve the cubic at four test points to 1e-40 relative (" <> ToString[aberthIt] <> " iterations, 50 digits)", res < 10^-40];
   ctrl["a perturbed root does not solve the cubic", Module[{i = 1, s = 1, z}, z = R[[s, i]] (1 + 10^-20); Abs[horner[A3list, ms[[i]]] z^3 + horner[cv["A2"], ms[[i]]] z^2 + horner[cv["A1"], ms[[i]]] z + pcList[cv, {ms[[i]]}][[1]]]/(Abs[horner[A3list, ms[[i]]] z^3] + Abs[pcList[cv, {ms[[i]]}][[1]]]) > 10^-30]]]];
t0 = 10^-3;
cv0 = curveAt[t0];
rtsInit = Module[{dl = discCoefInit[cv0], rts},
   rts = mu /. NSolve[Fold[#1 mu + #2 &, 0, Reverse[dl]] == 0, mu, WorkingPrecision -> 50];
   Table[Module[{u = Log[r] - I Pi mRay/kS}, u - 2 Pi I Round[Im[u]/(2 Pi)]], {r, rts}]];
Print["  the discriminant at t0 = 1e-3 has ", Length[rtsInit], " nonzero roots", tm[]];
{nodeInit, bpInit, badClusters} = Module[{rem = rtsInit, nodes = {}, simple = {}, bad = 0},
   While[rem =!= {}, Module[{u = First[rem], rest = Rest[rem], near}, near = Select[rest, Abs[# - u] < 10^-10 &];
     Which[near === {}, AppendTo[simple, u]; rem = rest,
       Length[near] == 1, AppendTo[nodes, (u + First[near])/2]; rem = DeleteCases[rest, First[near]],
       True, bad++; AppendTo[nodes, Mean[Prepend[near, u]]]; rem = Complement[rest, near]]]];
   {nodes, simple, bad}];
Print["  classification at t0: ", Length[nodeInit], " nodes (double roots) and ", Length[bpInit], " simple branch points; clusters of more than two: ", badClusters];
newtonBP[cv_, us_, itmax_: 12] := Module[{u = SetPrecision[us, hp], m, d, step, it = 0, res = Infinity},
   While[it < itmax && res > 10^-40, m = muOf[u]; d = discAll[cv, m]; step = d[[1]]/(m d[[2]]); u = SetPrecision[u - step, hp]; res = Max[Abs[step]]; it++];
   {u, res, it}];
newtonNodes[cv_, cs_, itmax_: 12] := Module[{c = SetPrecision[cs, hp], m, d, du, duu, step, it = 0, res = Infinity, persist},
   While[it < itmax && res > 10^-40, m = muOf[c]; d = discAll[cv, m]; du = m d[[2]]; duu = m d[[2]] + m^2 d[[3]]; step = du/duu; c = SetPrecision[c - step, hp]; res = Max[Abs[step]]; it++];
   m = muOf[c]; d = discAll[cv, m]; persist = Max[Abs[d[[1]]]/d[[4]]];
   {c, res, it, persist}];
newtonAll[cv_, us_, cs_, itmax_: 12] := Module[{u = SetPrecision[us, hpN], c = SetPrecision[cs, hpN], nb = Length[us], m, d, mc, du, duu, stepU, stepC, it = 0, res = Infinity, persist = 0},
   While[it < itmax && res > 10^-14, m = muOfN[Join[u, c]]; d = discAll[cv, m]; mc = Drop[m, nb];
     stepU = Take[d[[1]], nb]/(Take[m, nb] Take[d[[2]], nb]);
     du = mc Drop[d[[2]], nb]; duu = du + mc^2 Drop[d[[3]], nb]; stepC = du/duu;
     u = SetPrecision[u - stepU, hpN]; c = SetPrecision[c - stepC, hpN]; res = Max[Abs[Join[stepU, stepC]]]; persist = Max[Abs[Drop[d[[1]], nb]]/Drop[d[[4]], nb]]; it++];
   {u, c, res, it, persist}];
minDist[us_] := Module[{v = N[us]}, If[Length[v] < 2, Infinity, Min[Table[Abs[v[[i]] - v[[j]]], {i, Length[v]}, {j, i + 1, Length[v]}]]]];
minCross[us_, vs_] := Module[{a = N[us], b = N[vs]}, If[a === {} || b === {}, Infinity, Min[Table[Abs[x - y], {x, a}, {y, b}]]]];
{bp, bpRes, bpIt} = newtonBP[cv0, bpInit];
{nodeU, ndRes, ndIt, ndPersist} = newtonNodes[cv0, nodeInit];
Print["  simple branch points polished: last step ", sf[bpRes], " after ", bpIt, " iterations, min distance ", sf[minDist[bp]], ";  nodes polished: last step ", sf[ndRes], ", |D|/scale at the nodes <= ", sf[ndPersist], ";  min distance node-branch point ", sf[minCross[nodeU, bp]], tm[]];
deg[u_] := Round[Mod[180 (Im[u] + Pi mRay/kS)/Pi, 360, -180], 0.01];
Print["  nodes at arg mu (degrees), Re u: ", Sort[Table[{deg[u], Round[Re[u], 10^-5]}, {u, nodeU}]]];
Print["  simple branch points at arg mu (degrees), Re u: ", Sort[Table[{deg[u], Round[Re[u], 10^-5]}, {u, bp}]]];
chk["the discriminant at t0: every nonzero root is a simple branch point or one of a pair (a node; no larger clusters), " <> If[TT == 6, "fifteen nodes and twelve simple branch points (as in e6lg-lr.wls), ", "2 x nodes + simple = 168, "] <> "the nodes persisting (|D|/scale < 1e-30) and everything polished to 1e-40",
  If[TT == 6, Length[nodeU] == 15 && Length[bp] == 12, 2 Length[nodeU] + Length[bp] == 168] && badClusters == 0 && bpRes < 10^-40 && ndRes < 10^-40 && ndPersist < 10^-30];
chk["the simple branch points are distinct (min distance > 1e-8) and away from the nodes (> 1e-8)", minDist[bp] > 10^-8 && minCross[nodeU, bp] > 10^-8];
zeroU[t_] := Table[Module[{u = SetPrecision[Log[phW[[j]]] + t valW[[j]] - I Pi mRay/kS, hp]}, u - 2 Pi I Round[Im[u]/(2 Pi)]], {j, nWt}];
poleU = Table[Module[{u = I a - I Pi mRay/kS}, u - 2 Pi I Round[Im[u]/(2 Pi)]], {a, poleArgs}];
Print["  Im u of the ", nWt, " zeros of Lambda (constant along the path), in units of pi/", Nw/2, ": ", Sort[Round[Im[zeroU[0]]/(2 Pi/Nw)]], ";  poles at ", Round[Im[poleU]/(2 Pi/Nw)]];
Print["  zeros on the ray Im u = 0 at t = 0: ", Count[Im[zeroU[0]], y_ /; Abs[y] < 10^-10]];
Uof[t_] := 40 + vMax t;          (* the S2 checks need U >= 40: for t != 0 the ends of the sheet carry relative corrections O(u_56 mu) = O(t e^-U) (u_56(xi) = 0), which enter the t-derivative; e6lg-lr.wls used 15 here *)
mkPolyInit[U_] := If[special, Join[{-U, -r0}, Table[r0 Exp[I detourSide phi], {phi, Pi - Pi/12, Pi/12, -Pi/12}], {r0, U}], {-U, -1, 0, 1, U}];
polyV = SetPrecision[mkPolyInit[Uof[t0]], hp];
Print["  initial polygon: ", Length[polyV], " vertices from -U to U, U = ", N[Uof[t0]], If[special, ", with the semicircle of radius " <> ToString[r0, InputForm] <> " " <> If[detourSide == 1, "above", "below"] <> " u = 0", ""]];
If[special, Module[{ins = Select[bp, Abs[#] < r0 &], nin = Select[nodeU, Abs[#] < r0 &], clr = Min[Abs[Abs[N[Join[bp, nodeU]]] - r0]]},
   Print["  inside |u| < r0: ", Length[ins], " simple branch points (max |u| = ", sf[If[ins === {}, 0, Max[Abs[ins]]]], ") and ", Length[nin], " nodes (max |u| = ", sf[If[nin === {}, 0, Max[Abs[nin]]]], ");  min distance of a branch point or node from the circle |u| = r0: ", sf[clr]];
   chk["the detour circle |u| = r0 keeps a clearance of r0/10 from every branch point and node (the nodes inside are harmless: two smooth branches crossing)", clr > r0/10]]];
polyL = trackAlong[cv0, polyV];
Print["  sheet along the initial polygon at t0: right-end root/(cR mu^k) - 1 = ", sf[Abs[Last[polyL]/(cv0["cR"] muOf[Last[polyV]]^kS) - 1]], tm[]];

(* ============================== S2  the period along a polygon ============================== *)
section["S2  the period integral along the polygon: the closed form at t = 0 and the 1-jet of Part B"];
gl16 = Module[{n = 16, xs}, xs = x /. NSolve[LegendreP[n, x] == 0, x, WorkingPrecision -> 50]; {xs, 2/((1 - xs^2) (D[LegendreP[n, x], x] /. x -> xs)^2)}];
(* the integral of Lambda^h du along the polygon vs, panels 1/8, the root tracked sequentially (linear prediction) and the log of (-1)^m Lambda
   continued from logLeft; returns {integral, log at the end point U, Lambda there, number of nodes} *)
panelLen = 1/8;
periodPoly0[cv_, vs_, logLeft_] := Module[{segs, nodes, wts, m, R, n, Lprev, Lprev2, lgPrev, lgs, pred, LE, lE},
   segs = Join @@ Table[Module[{a = vs[[j]], b = vs[[j + 1]], np}, np = Max[1, Ceiling[Abs[N[b - a]]/panelLen]]; Table[{a + (b - a) i/np, a + (b - a) (i + 1)/np}, {i, 0, np - 1}]], {j, Length[vs] - 1}];
   nodes = Join @@ Table[(s[[1]] + s[[2]])/2 + (s[[2]] - s[[1]])/2 gl16[[1]], {s, segs}];
   wts = Join @@ Table[(s[[2]] - s[[1]])/2 gl16[[2]], {s, segs}];
   n = Length[nodes]; m = muOf[nodes]; R = rootsList[cv, m];
   Lprev = (-1)^mRay Exp[SetPrecision[logLeft, hp]]; Lprev2 = Lprev; lgPrev = logLeft; lgs = ConstantArray[0, n];
   Do[Module[{Lj, l, c = R[[All, j]]}, pred = 2 Lprev - Lprev2; Lj = selLin[c, pred];
      If[j > 1 && Abs[Lj - Lprev] > 0.3 Abs[Lj - otherLin[c, Lj]], Lj = retrack[cv, nodes[[j - 1]], nodes[[j]], Lprev, Abs[N[nodes[[j]] - nodes[[j - 1]]]]/8]; denseRefine++];
      l = Log[(-1)^mRay Lj]; l = l + 2 Pi I Round[(Im[lgPrev] - Im[l])/(2 Pi)]; lgs[[j]] = l; Lprev2 = Lprev; Lprev = Lj; lgPrev = l], {j, n}];
   LE = retrack[cv, Last[nodes], Last[vs], Lprev, 1/32];
   lE = Log[(-1)^mRay LE]; lE = lE + 2 Pi I Round[(Im[lgPrev] - Im[lE])/(2 Pi)];
   {Exp[I Pi hV mRay] Total[Exp[hV lgs] wts], lE, LE, n}];
denseRefine = 0;
tails[U_, logLeft_, logRight_] := Exp[I Pi hV mRay] Exp[kS hV U]/(-kS hV) (Exp[hV (logLeft - kS U)] + Exp[hV (logRight - kS U)]);
periodFull0[cv_, vs_, logLeft_] := Module[{pp = periodPoly0[cv, vs, logLeft], U = Re[Last[vs]]}, {pp[[1]] + tails[U, logLeft, pp[[2]]], pp[[2]], pp[[3]], pp[[4]]}];
logLeftOf[cv_, u_, prevLog_] := Module[{l = Log[(-1)^mRay leftRoot[cv, u]]}, If[prevLog === None, l, l + 2 Pi I Round[(Im[prevLog] - Im[l])/(2 Pi)]]];
cvZ = curveAt[0]; logL0 = logLeftOf[cvZ, First[polyV], None];
chk["at t = 0 the left-end log((-1)^m Lambda) is real (the principal branch of 2 cosh(k U))", Abs[Im[logL0]] < 10^-30];
res0 = periodFull0[cvZ, polyV, logL0];
Print["  t = 0: period along the polygon + tails = ", N[res0[[1]], 20], ";  closed form = ", N[P0cl, 20], ";  |ratio - 1| = ", sf[Abs[res0[[1]]/P0cl - 1]], ";  ", res0[[4]], " quadrature nodes", tm[]];
chk["at t = 0 the Gauss-Legendre period along the (detoured) ray with the analytic tails equals the closed form e^{i pi h m} G(-h,0)/k to 1e-20", Abs[res0[[1]]/P0cl - 1] < 10^-20];
chk["at t = 0 the tracked root ends on the mu^k root", Abs[res0[[3]]/(cvZ["cR"] muOf[Last[polyV]]^kS) - 1] < 10^-6];
Module[{ep = 10^-7, cp, cm, rp, rm, cd, alts, devs}, cp = curveAt[ep]; cm = curveAt[-ep];
  rp = periodFull0[cp, polyV, logLeftOf[cp, First[polyV], logL0]]; rm = periodFull0[cm, polyV, logLeftOf[cm, First[polyV], logL0]];
  cd = (rp[[1]] - rm[[1]])/(2 ep);
  Print["  d/dt Pi at t = 0: central difference ", N[cd, 15], ";  closed-form 1-jet along d: ", N[predDt, 15], ";  |ratio - 1| = ", sf[Abs[cd/predDt - 1]], tm[]];
  chk["the t-derivative of the ray period at t = 0 (central difference along the initial contour) equals the directional derivative of the closed-form 1-jet of Part B along d, to 1e-8", Abs[cd/predDt - 1] < 10^-8];
  alts = {RotateLeft[dd], dd + UnitVector[rk, 1], dd + UnitVector[rk, 3], dd + UnitVector[rk, rk]};
  devs = Table[Abs[cd/predDtOf[fw . a] - 1], {a, alts}];
  Print["  |central difference / 1-jet along other directions - 1| for the Dynkin labels ", alts, ": ", sf /@ devs];
  ctrl["the 1-jet along other directions differs from the central difference by more than 1e-4 for at least one of the four alternatives (the derivative check is non-vacuous)", Count[devs, x_ /; x > 10^-4] >= 1]];
