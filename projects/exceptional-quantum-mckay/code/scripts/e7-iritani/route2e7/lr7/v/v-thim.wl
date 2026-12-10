(* v-thim.wl -- agent v: a Lambda-plane thimble integrator for E7 at LARGE t, on the exact fibre in the Levi chart (v-fib.wl).
   Written from scratch for the verification (task 2); it uses no bookkeeping rule.  The thimble of label b along a string sigma
   (def:E6Istring, transferred): T_b[sigma] = int e^{h ell} <a, dX'>, X' the continuous lift from a critical point over u_b, a the root
   vanishing there, the sign of a fixed by a POSITIVE tail coefficient; the path gamma_eps follows the polygon, turns around each bend on a
   circle |ell - V_j| = rho_j (counterclockwise for side +1, clockwise for -1, once around for a hairpin), and runs horizontally from the
   far end to +infinity.
   Implementation.  The state is continued node by node: V by Newton (v-fib.wl), the nine arm roots by Newton from linear predictions,
   y = log w from continued logs; the integrand is e^{h ell} gamma.Cart.dy/dell.  Near a C critical point the represented point may be
   replaced by its reflection s_beta X' (beta the root nearest to its wall, beta_3 = +-1) together with gamma -> s_beta gamma; this leaves
   <gamma, dX'> unchanged and keeps |w3| >= |r|/1.5 (the chart region).  Quadrature: Gauss-Legendre (32 nodes) on panels chosen a priori
   so that every obstacle (any lift of any critical value) has Bernstein parameter >= rhoT; the start piece in u with ell = V0 + u^2 dir;
   the tail beyond ell_end = F + Lend analytically, -A e^{h ell_end}/h, A = gamma_3/12. *)

SetAttributes[vWithP, HoldRest];
vWithP[p_, body_] := Block[{$MinPrecision = p, $MaxPrecision = p}, body];
vGL[n_, p_] := vGL[n, p] = Module[{r = NIntegrate`GaussRuleData[n, p]}, {r[[1]], r[[2]]}];

(* ---------------------------------------------------------------- critical points ---------------------------------------------------------------- *)
(* all roots of a coefficient list (highest first), by eigenvalues of the companion matrix at precision p *)
vAllRoots[c_, p_] := Module[{n = Length[c] - 1, cm},
   cm = Table[0, {n}, {n}];
   Do[cm[[1, k]] = -c[[k + 1]]/c[[1]], {k, n}];
   Do[cm[[k, k - 1]] = 1, {k, 2, n}];
   Eigenvalues[N[cm, p]]];
(* polish all roots of each arm by Newton; returns {e1,e2,e3,f1,..,f4,g1,g2} sorted by modulus (descending) within each arm *)
vRootsAt[td_, V_, p_] := Module[{cs = vArmCoef[td, V], out = {}},
   Do[Module[{r0 = vAllRoots[cs[[a]], p], r},
      r = vRootNewton[cs[[a]], #, 10^-(p - 5), 60][[1]] & /@ r0;
      out = Join[out, SortBy[r, -Abs[#] &]]], {a, 3}];
   out];

(* arm corner: Newton on (lamC, mu) for a double root of arm a *)
vCritArm[td_, a_, lam0_, p_] := Module[{lam = lam0, V, J, ok, its, st, cs, rts, mu, it = 0, Vl, cD, F1, F2, d11, d12, d21, d22, det, dl, dm, conv = False, V0},
   V0 = td["sigma"]; V0[[3]] = -lam0 + V0[[3]];
   {V, J, ok, its, st} = vNewton[td, V0, lam, 60];
   cs = vArmCoef[td, V];
   rts = vAllRoots[cs[[a]], p];
   mu = Module[{pr = Subsets[Range[Length[rts]], {2}], best}, best = First[SortBy[pr, Abs[rts[[#[[1]]]] - rts[[#[[2]]]]]/Abs[rts[[#[[1]]]]] &]]; Mean[rts[[best]]]];
   While[it < 40,
    {V, J, ok, its, st} = vNewton[td, V, lam, 20];
    cs = vArmCoef[td, V];
    Vl = -LinearSolve[J, UnitVector[7, 3]];
    cD = vArmCoefD[td, Vl][[a]];
    F1 = vHorner[cs[[a]], mu]; F2 = vHorner[vPolyD[cs[[a]]], mu];
    d11 = vHorner[vPolyD[cs[[a]]], mu]; d12 = vHorner[cD, mu];
    d21 = vHorner[vPolyD[vPolyD[cs[[a]]]], mu]; d22 = vHorner[vPolyD[cD], mu];
    det = d11 d22 - d12 d21;
    dm = (-F1 d22 + F2 d12)/det; dl = (-F2 d11 + F1 d21)/det;
    mu += dm; lam += dl; it++;
    If[Abs[dl] <= 10^-(p - 8) Abs[lam] && Abs[dm] <= 10^-(p - 8) Abs[mu], conv = True; Break[]]];
   {V, J, ok, its, st} = vNewton[td, V, lam, 20];
   <|"lam" -> lam, "V" -> V, "mu" -> mu, "conv" -> conv, "its" -> it, "arm" -> a|>];

(* C corner: lamC as a function of w3 (sub-system for the other six unknowns) and the fold dlam/dw3 = 0 *)
vSub = {1, 2, 4, 5, 6, 7};
vLamOfW3[td_, w3_, Vg_] := Module[{V = Vg, R, G, E, Js, dV, it = 0, Vs, lam, dVs, dlam},
   V[[3]] = w3;
   While[it < 40,
    {R, G} = vRG[td["mon"], V];
    E = (V + R - td["sigma"])[[vSub]];
    Js = (IdentityMatrix[7] + G)[[vSub, vSub]];
    dV = LinearSolve[Js, -E];
    V[[vSub]] += dV; it++;
    If[Max[Abs[dV]] < 10^-(td["prec"] - 4), Break[]]];
   {R, G} = vRG[td["mon"], V];
   lam = td["sigma"][[3]] - w3 - R[[3]];
   Js = (IdentityMatrix[7] + G)[[vSub, vSub]];
   dVs = -LinearSolve[Js, G[[vSub, 3]]];
   dlam = -1 - G[[3, 3]] - G[[3, vSub]] . dVs;
   {lam, dlam, V}];
vCritC[td_, w30_, p_] := Module[{w3 = w30, wPrev, D, Dprev, V, lam, it = 0, conv = False, eps, k2, l1, l2},
   V = td["sigma"];
   {lam, D, V} = vLamOfW3[td, w3, V];
   wPrev = w3 (1 + 10^-6); {lam, Dprev, V} = vLamOfW3[td, wPrev, V];
   {lam, D, V} = vLamOfW3[td, w3, V];
   While[it < 60,
    Module[{wn = w3 - D (w3 - wPrev)/(D - Dprev)},
     wPrev = w3; Dprev = D; w3 = wn];
    {lam, D, V} = vLamOfW3[td, w3, V]; it++;
    If[Abs[w3 - wPrev] <= 10^-(p - 8) Abs[w3], conv = True; Break[]]];
   eps = 10^-(p/3) Abs[w3];
   l1 = vLamOfW3[td, w3 + eps, V][[2]]; l2 = vLamOfW3[td, w3 - eps, V][[2]];
   k2 = (l1 - l2)/(4 eps);
   <|"lam" -> lam, "V" -> V, "w3" -> w3, "conv" -> conv, "its" -> it, "kappa2" -> k2, "D" -> D|>];

(* ---------------------------------------------------------------- the state ---------------------------------------------------------------- *)
vYofL[td_, L_] := Module[{x = td["x"]}, {L[[1]], L[[1]] + L[[2]] + x[[1]], L[[3]], L[[4]] + L[[5]] + L[[6]] + 2 x[[6]] + x[[5]], L[[4]] + L[[5]] + x[[6]], L[[4]], L[[7]]}];
vLofY[td_, y_] := Module[{x = td["x"]}, {y[[1]], y[[2]] - y[[1]] - x[[1]], y[[3]], y[[6]], y[[5]] - y[[6]] - x[[6]], y[[4]] - y[[5]] - x[[5]] - x[[6]], y[[7]]}];
vRootsOfY[td_, y_] := Module[{Q = td["Q"]},
   {Exp[y[[1]]], Q[[1]] Exp[y[[2]] - y[[1]]], Q[[1]] Q[[2]] Exp[y[[3]] - y[[2]]],
    Exp[y[[6]]], Q[[6]] Exp[y[[5]] - y[[6]]], Q[[6]] Q[[5]] Exp[y[[4]] - y[[5]]], Q[[6]] Q[[5]] Q[[4]] Exp[y[[3]] - y[[4]]],
    Exp[y[[7]]], Q[[7]] Exp[y[[3]] - y[[7]]]}];
vVofRoots[td_, mu_, w3_] := Module[{Q = td["Q"], e = mu[[1 ;; 3]], f = mu[[4 ;; 7]], g = mu[[8 ;; 9]]},
   {Total[e], (e[[1]] e[[2]] + e[[1]] e[[3]] + e[[2]] e[[3]])/Q[[1]], w3,
    (f[[1]] f[[2]] f[[3]] + f[[1]] f[[2]] f[[4]] + f[[1]] f[[3]] f[[4]] + f[[2]] f[[3]] f[[4]])/(Q[[6]]^2 Q[[5]]),
    (f[[1]] f[[2]] + f[[1]] f[[3]] + f[[1]] f[[4]] + f[[2]] f[[3]] + f[[2]] f[[4]] + f[[3]] f[[4]])/Q[[6]], Total[f], Total[g]}];
(* derivatives at a solved point *)
vDerivs[td_, V_, J_, lam_, mu_] := Module[{Vp, cs, csd, mup, yp},
   Vp = -LinearSolve[J, UnitVector[7, 3]] lam;
   cs = vArmCoef[td, V]; csd = vArmCoefD[td, Vp];
   mup = Table[-vHorner[csd[[vArmOfSlot[[k]]]], mu[[k]]]/vHorner[vPolyD[cs[[vArmOfSlot[[k]]]]], mu[[k]]], {k, 9}];
   yp = {mup[[1]]/mu[[1]], mup[[1]]/mu[[1]] + mup[[2]]/mu[[2]], Vp[[3]]/V[[3]], mup[[4]]/mu[[4]] + mup[[5]]/mu[[5]] + mup[[6]]/mu[[6]],
     mup[[4]]/mu[[4]] + mup[[5]]/mu[[5]], mup[[4]]/mu[[4]], mup[[8]]/mu[[8]]};
   {Vp, mup, yp}];
vMakeState[td_, ell_, lam_, V_, J_, mu_, L_, gam_] := Module[{Vp, mup, yp},
   {Vp, mup, yp} = vDerivs[td, V, J, lam, mu];
   <|"ell" -> ell, "lam" -> lam, "V" -> V, "Vp" -> Vp, "mu" -> mu, "mup" -> mup, "L" -> L, "y" -> vYofL[td, L], "yp" -> yp, "gam" -> gam|>];

(* one step: from st to (ellN, lamN), predictor increment dPred (an increment of ell) *)
vStep[td_, st_, ellN_, lamN_, dPred_] := Module[{p = td["prec"], Vpr, V, J, ok, its, stp, cs, muP, muN, okR, dist, Ln, rat},
   Vpr = st["V"] + st["Vp"] dPred;
   {V, J, ok, its, stp} = vNewton[td, Vpr, lamN, 10];
   If[! ok, Return[{$Failed, "newton"}]];
   cs = vArmCoef[td, V];
   muP = st["mu"] + st["mup"] dPred;
   muN = Table[vRootNewton[cs[[vArmOfSlot[[k]]]], muP[[k]], 10^-(p - 5), 30], {k, 9}];
   If[! AllTrue[muN[[All, 3]], TrueQ], Return[{$Failed, "root newton"}]];
   muN = muN[[All, 1]];
   (* each root must be the root nearest to its prediction, by a margin *)
   okR = AllTrue[Range[9], Function[k, Module[{same = Select[Range[9], vArmOfSlot[[#]] == vArmOfSlot[[k]] && # != k &]},
        Abs[muN[[k]] - muP[[k]]] < (1/3) Min[Abs[muN[[k]] - muN[[#]]] & /@ same]]]];
   If[! okR, Return[{$Failed, "root tracking"}]];
   rat = {muN[[1]]/st["mu"][[1]], muN[[2]]/st["mu"][[2]], V[[3]]/st["V"][[3]], muN[[4]]/st["mu"][[4]], muN[[5]]/st["mu"][[5]], muN[[6]]/st["mu"][[6]], muN[[8]]/st["mu"][[8]]};
   If[Max[Abs[Arg[rat]]] > 1, Return[{$Failed, "log jump"}]];
   Ln = st["L"] + Log[rat];
   {vMakeState[td, ellN, lamN, V, J, muN, Ln, st["gam"]], "ok"}];

(* reflection of the represented point near a C critical point (see the header) *)
vMaybeSwitch[td_, st_] := Module[{p = td["prec"], w3 = st["V"][[3]], xp, cand, dists, ord, b, m, z, yN, gN, muN, VN, V, J, ok, its, stp, LN, w3N},
   If[Abs[w3] >= Abs[td["r"]]/(3/2), Return[{st, None}]];
   xp = td["x"] + vCart . st["y"];
   cand = Select[vPosR, #[[3]] != 0 &];
   dists = Table[Module[{xb = b0 . xp}, Abs[xb - 2 Pi I Round[Im[xb]/(2 Pi)]]], {b0, cand}];
   ord = Ordering[dists];
   b = cand[[ord[[1]]]];
   m = Round[Im[b . xp]/(2 Pi)]; z = b . xp - 2 Pi I m;
   yN = st["y"] - z b;
   w3N = Exp[yN[[3]]];
   If[Abs[w3N] <= Abs[w3] || dists[[ord[[2]]]] < 3 dists[[ord[[1]]]], Return[{st, {"refused", N[dists[[ord[[1 ;; 2]]]], 6], N[Abs[w3N/w3], 6]}}]];
   gN = vRefl[b, st["gam"]];
   muN = vRootsOfY[td, yN];
   VN = vVofRoots[td, muN, w3N];
   {V, J, ok, its, stp} = vNewton[td, VN, st["lam"], 10];
   If[! ok, Return[{st, {"newton failed after reflection"}}]];
   muN = Table[vRootNewton[vArmCoef[td, V][[vArmOfSlot[[k]]]], muN[[k]], 10^-(p - 5), 30][[1]], {k, 9}];
   LN = vLofY[td, yN];
   {vMakeState[td, st["ell"], st["lam"], V, J, muN, LN, gN], {"switched", b, N[Abs[V - VN] // Max, 6], N[Abs[w3N/w3], 6]}}];

(* ---------------------------------------------------------------- path pieces and panels ---------------------------------------------------------------- *)
vBern[sig_, a_, b_] := Module[{z = (2 sig - a - b)/(b - a), w}, w = z + Sqrt[z - 1] Sqrt[z + 1]; Max[Abs[w], 1/Abs[w]]];
vPanels[s0_, s1_, sigs_, rhoT_, Lmax_] := Module[{a = N[s0], e = N[s1], pans = {}, L, lo, hi, okQ, guard = 0},
   okQ[aa_, bb_] := If[sigs === {}, True, Min[vBern[#, aa, bb] & /@ sigs] >= rhoT];
   While[a < e - 10^-12 Max[1, Abs[e]] && guard++ < 100000,
    hi = Min[e - a, Lmax];
    If[okQ[a, a + hi], L = hi,
     lo = 0.;
     Do[With[{mid = (lo + hi)/2}, If[okQ[a, a + mid], lo = mid, hi = mid]], {50}];
     L = lo];
    If[L <= 10^-14, Return[$Failed]];
    AppendTo[pans, {a, If[a + L >= e - 10^-12 Max[1, Abs[e]], e, a + L]}]; a = pans[[-1, 2]]];
   pans];
(* piece geometry: param -> ell, d ell/d param; and the map of an obstacle into the param plane *)
vPieceEll[pc_, s_] := Switch[pc[[1]],
   "u", pc[[2]] + s^2 pc[[3]],
   "seg", pc[[2]] + s pc[[4]],
   "arc", pc[[2]] + pc[[3]] Exp[I (pc[[4]] + pc[[5]] s)],
   "ray", pc[[2]] + s];
vPieceDEll[pc_, s_] := Switch[pc[[1]],
   "u", 2 s pc[[3]],
   "seg", pc[[4]],
   "arc", I pc[[5]] pc[[3]] Exp[I (pc[[4]] + pc[[5]] s)],
   "ray", 1];
vPieceRange[pc_] := Switch[pc[[1]], "u", {0, pc[[4]]}, "seg", {0, pc[[5]]}, "arc", {0, pc[[6]]}, "ray", {0, pc[[3]]}];
vPieceSings[pc_, obs_] := Module[{o = N[obs]}, Switch[pc[[1]],
    "u", Flatten[Table[If[Abs[s - N[pc[[2]]]] < 10^-9, {}, With[{r = Sqrt[(s - N[pc[[2]]])/N[pc[[3]]]]}, {r, -r}]], {s, o}]],
    "seg", (o - N[pc[[2]]])/N[pc[[4]]],
    "arc", Flatten[Table[If[Abs[s - N[pc[[2]]]] < 10^-9, {}, Table[((-I Log[(s - N[pc[[2]]])/N[pc[[3]]]] + 2 Pi k) - N[pc[[4]]])/N[pc[[5]]], {k, -2, 2}]], {s, o}]],
    "ray", o - N[pc[[2]]]]];

(* build the pieces of a string.  verts = {V0, B1, ..., Br, F} (complex, high precision), sides = {s1, .., sr}, rhos = {rho1, .., rhor},
   s1u = length of the u-piece (ell distance), Lend = length of the final ray *)
vBuildPieces[verts_, sides_, rhos_, s1u_, Lend_] := Module[{r = Length[sides], pcs = {}, V0 = verts[[1]], F = verts[[-1]], dir, entry, exit, th, P, Qp, dth},
   (* first edge *)
   dir = (verts[[2]] - V0)/Abs[verts[[2]] - V0];
   AppendTo[pcs, {"u", V0, dir, Sqrt[s1u]}];
   P = V0 + s1u dir;
   Do[Module[{c = verts[[j + 1]], prev = verts[[j]], next = verts[[j + 2]], rho = rhos[[j]], thIn, thOut, hair, d, sd = sides[[j]]},
      entry = c + rho (prev - c)/Abs[prev - c];
      AppendTo[pcs, {"seg", P, entry, (entry - P)/Abs[entry - P], Abs[entry - P]}];
      thIn = Arg[prev - c]; thOut = Arg[next - c];
      hair = Abs[prev - next] < 10^-20;
      d = If[hair, 2 Pi, If[sd == 1, Mod[thOut - thIn, 2 Pi], Mod[thIn - thOut, 2 Pi]]];
      If[d == 0, d = 2 Pi];
      AppendTo[pcs, {"arc", c, rho, thIn, sd, d}];
      P = c + rho (next - c)/Abs[next - c]], {j, r}];
   AppendTo[pcs, {"seg", P, F, (F - P)/Abs[F - P], Abs[F - P]}];
   AppendTo[pcs, {"ray", F, Lend}];
   pcs];

(* integrate along the pieces.  st0 = the state at the first node of the u-piece is produced by startFn[u] (a function returning a state at
   param u of the u-piece).  hs = list of h.  Returns <|T (list over hs), diag|>. *)
Options[vIntegrate] = {"RhoT" -> 2.6, "NGL" -> 32, "Lmax" -> 30, "Verbose" -> False, "MaxDepth" -> 14};
vIntegrate[td_, pcs_, obs_, startFn_, hs_, OptionsPattern[]] := Module[{p = td["prec"], gl, st, acc, pieceVals = {}, nodes = 0, nPan = 0, nSub = 0, switches = {}, fail = None,
    rhoT = OptionValue["RhoT"], ngl = OptionValue["NGL"], maxD = OptionValue["MaxDepth"], first = True, advanceTo, tail, Aend, lastIntegrand, panelsInfo = {}, hsP},
   gl = vGL[ngl, p]; hsP = SetPrecision[hs, p];
   (* advance st to param s on piece pc, subdividing on failure *)
   advanceTo[pc_, sFrom_, sTo_, depth_] := Module[{ellN, lamN, dPred, res, sm},
     ellN = vPieceEll[pc, sTo];
     lamN = If[pc[[1]] === "u", td["lamStart"] Exp[sTo^2 pc[[3]]], Exp[ellN - td["LkC"]]];
     dPred = vPieceDEll[pc, sFrom] (sTo - sFrom);
     res = vStep[td, st, ellN, lamN, dPred];
     If[res[[1]] =!= $Failed, st = res[[1]]; Module[{sw = vMaybeSwitch[td, st]}, st = sw[[1]]; If[sw[[2]] =!= None, AppendTo[switches, {N[ellN, 12], sw[[2]]}]]]; True,
      If[depth >= maxD, fail = {"step failed", res[[2]], pc[[1]], N[sFrom], N[sTo]}; False,
       nSub++; sm = (sFrom + sTo)/2;
       advanceTo[pc, sFrom, sm, depth + 1] && advanceTo[pc, sm, sTo, depth + 1]]]];
   acc = Table[0, {Length[hs]}];
   Do[Module[{pc = pcs[[ip]], rng, sigs, pans, pv = Table[0, {Length[hs]}], sCur},
      If[fail =!= None, Break[]];
      rng = vPieceRange[pc];
      sigs = vPieceSings[pc, obs];
      pans = vPanels[N[rng[[1]]], N[rng[[2]]], sigs, rhoT, OptionValue["Lmax"]];
      If[pans === $Failed, fail = {"panels", ip}; Break[]];
      nPan += Length[pans]; AppendTo[panelsInfo, {pc[[1]], Length[pans]}];
      sCur = SetPrecision[rng[[1]], p];
      Do[Module[{a = SetPrecision[pan[[1]], p], b = SetPrecision[pan[[2]], p], sN},
         If[pan === Last[pans], b = SetPrecision[rng[[2]], p]];
         Do[sN = a + (b - a) gl[[1, k]];
          If[first, st = startFn[sN]; first = False, If[! advanceTo[pc, sCur, sN, 0], Break[]]];
          sCur = sN; nodes++;
          lastIntegrand = (st["gam"] . vCart . st["yp"]);
          pv += (b - a) gl[[2, k]] Exp[hsP st["ell"]] lastIntegrand vPieceDEll[pc, sN], {k, ngl}];
         If[fail =!= None, Break[]]], {pan, pans}];
      If[fail =!= None, Break[]];
      (* move to the end of the piece *)
      If[! advanceTo[pc, sCur, SetPrecision[rng[[2]], p], 0], Break[]];
      acc += pv; AppendTo[pieceVals, {pc[[1]], pv}]], {ip, Length[pcs]}];
   If[fail =!= None, Return[<|"ok" -> False, "fail" -> fail, "nodes" -> nodes, "switches" -> switches|>]];
   Aend = st["gam"][[3]]/12;
   tail = -Aend Exp[hsP st["ell"]]/hsP;
   <|"ok" -> True, "Traw" -> acc + tail, "tail" -> tail, "Aend" -> Aend, "Ameas" -> lastIntegrand, "gamEnd" -> st["gam"], "ellEnd" -> st["ell"],
     "nodes" -> nodes, "panels" -> nPan, "panelsInfo" -> panelsInfo, "subdiv" -> nSub, "switches" -> switches, "pieceVals" -> pieceVals|>];
