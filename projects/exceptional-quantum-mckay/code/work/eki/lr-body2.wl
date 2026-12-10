
(* ============================== S3  the continuation in t ============================== *)
section["S3  the continuation of the contour along the path"];
vZ = Max[Abs[valW]]; Uof[t_] := 40 + (vZ + 2) t;
polyDists[ps0_, vsN0_] := Module[{ps = Developer`ToPackedArray[N[ps0] + 0. I], vsN = Developer`ToPackedArray[N[vsN0] + 0. I], as, bs, ab, pa, s, d, ns, no},
   as = Most[vsN]; bs = Rest[vsN]; ab = bs - as; ns = Length[as]; no = Length[ps];
   pa = ConstantArray[ps, ns] - Transpose[ConstantArray[as, no]];
   s = Clip[Re[Conjugate[ab] pa]/(Max[#, 10^-300] & /@ Abs[ab]^2), {0, 1}]; d = Abs[pa - ab s];
   Min /@ Transpose[d]];
segDistMin[psN_, a_, b_] := If[psN === {}, Infinity, Module[{ab = b - a, s}, s = Clip[Re[(psN - a) Conjugate[ab]]/Max[Abs[ab]^2, 10^-300], {0, 1}]; Min[Abs[psN - (a + s ab)]]]];
nearestPoint[vs_, p_] := Module[{vsN = N[vs], pN = N[p], ds, j, a, b, ab, s},
   ds = Table[segDist[pN, vsN[[i]], vsN[[i + 1]]], {i, Length[vs] - 1}]; j = First[Ordering[ds, 1]];
   a = vs[[j]]; b = vs[[j + 1]]; ab = N[b - a]; s = Clip[Re[(pN - N[a]) Conjugate[ab]]/Max[Abs[ab]^2, 10^-300], {0, 1}];
   {j, a + (b - a) SetPrecision[s, hp]}];
sideOf[ps_, vsN_] := Module[{as = Most[vsN], bs = Rest[vsN], xa, xb, ya, yb, dx, lo, hi},
   xa = Re[as]; xb = Re[bs]; ya = Im[as]; yb = Im[bs]; dx = xb - xa; lo = MapThread[Min, {xa, xb}]; hi = MapThread[Max, {xa, xb}];
   Table[Module[{x = Re[p], y = Im[p], sel, yy}, sel = Boole[Thread[lo <= x]] Boole[Thread[x < hi]]; yy = ya + (yb - ya) (x - xa)/(dx + 10^-300 Boole[Thread[dx == 0]]);
      Mod[Total[sel Boole[Thread[yy > y]]], 2]], {p, ps}]];
insertNear[vs_, p_, reach_, sp_: delta/2, margin_: 4 delta] := Module[{n = Length[vs], pN = N[p], vsN = N[vs], near},
   near = Table[Abs[vsN[[j + 1]] - vsN[[j]]] > sp && segDist[pN, vsN[[j]], vsN[[j + 1]]] < reach, {j, n - 1}];
   If[! (Or @@ near), Return[vs]];
   Join @@ Append[Table[Module[{a = vs[[j]], b = vs[[j + 1]], aN, bN, L, s, s1, s2, np}, If[! near[[j]], {a},
      aN = vsN[[j]]; bN = vsN[[j + 1]]; L = Abs[bN - aN]; s = Clip[Re[(pN - aN) Conjugate[bN - aN]]/L^2, {0, 1}]; s1 = Max[0, s - margin/L]; s2 = Min[1, s + margin/L];
      np = 2 Ceiling[(s2 - s1) L/(2 sp)] + 1;
      Join[{a}, If[s1 > 10^-6, {a + (b - a) SetPrecision[s1, hp]}, {}], Table[a + (b - a) SetPrecision[s1 + (s2 - s1) i/np, hp], {i, 1, np - 1}], If[s2 < 1 - 10^-6, {a + (b - a) SetPrecision[s2, hp]}, {}]]]], {j, n - 1}], {vs[[n]]}]];
(* push the interior vertices within dl of p radially to 1.05 dl -- except where the vertex lies nearly IN LINE with the contour through p (the
   radial direction within 0.3 of the local tangent): a radial push would only slide it along the line, so that an obstacle moving along a
   straight stretch of the contour (a zero of Lambda leaving the ray's special point along the real axis) could never be cleared; there the
   vertex is pushed PERPENDICULAR to the contour, to the side away from the obstacle (sideP = 1: the obstacle lies below the contour, i.e. on
   its right-hand side, as found at the previous step; sideP = 0: above) *)
pushFrom[vs_, p_, dl_, sideP_: None] := Module[{moved = 0, out},
   out = Table[Module[{v = vs[[j]], r, tg, rd, nrm}, r = Abs[N[v - p]];
      Which[r >= dl || j == 1 || j == Length[vs], v,
        sideP =!= None && r >= 10^-12 && (tg = N[vs[[j + 1]] - vs[[j - 1]]]; Abs[tg] > 10^-12) && (tg = tg/Abs[tg]; rd = N[v - p]/r; Abs[Im[rd Conjugate[tg]]] < 0.3),
          moved++; nrm = If[sideP == 1, I tg, -I tg]; SetPrecision[v + 1.05 dl nrm, hp],
        r < 10^-12, moved++; Print["    WARNING: a vertex sits on a singular point at u = ", N[p, 6], "; displaced perpendicular to the contour"];
          Module[{dir = N[vs[[j + 1]] - vs[[j - 1]]]}, If[Abs[dir] < 10^-12, dir = 1.]; SetPrecision[v + I 1.05 dl dir/Abs[dir], hp]],
        True, moved++; SetPrecision[p + (v - p) (1.05 dl/r), hp]]], {j, Length[vs]}];
   {out, moved}];
straighten[vs_, Ls_, obsN_] := Module[{keep = ConstantArray[True, Length[vs]], vsN = N[vs], nf = Nearest[obsN], prev = 1},
   Do[If[segDist[vsN[[j]], vsN[[prev]], vsN[[j + 1]]] < delta/20 && Abs[vsN[[j + 1]] - vsN[[prev]]] < 10 && Abs[First[nf[vsN[[j]], 1]] - vsN[[j]]] > 3 delta, keep[[j]] = False, prev = j], {j, 2, Length[vs] - 1}];
   {Pick[vs, keep], Pick[Ls, keep]}];
retrackChunked[cv_, u1_, u2_, L1_, step_] := Module[{n, L = L1, pts}, If[u1 === u2, Return[L1]]; n = Max[1, Ceiling[Abs[N[u2 - u1]]/(8 step)]];
   pts = Table[u1 + (u2 - u1) i/n, {i, 0, n}]; Do[L = retrack[cv, pts[[i]], pts[[i + 1]], L, step], {i, n}]; L];
sheetsAfterInsert[cv_, vs_, vsOld_, LsOld_] := Module[{asc = AssociationThread[vsOld -> LsOld], L, prevV, prevL},
   prevV = First[vs]; prevL = Lookup[asc, Key[prevV]];
   Table[L = Lookup[asc, Key[v], None]; If[L === None, L = retrack[cv, prevV, v, prevL]]; prevV = v; prevL = L; L, {v, vs}]];
(* THE DENSE TRACKING ALONG THE POLYGON from the canonical left end: sub-steps 1/8 with the geometric predictor on segments farther than 3 delta
   from every singular point, sub-steps 1/128 (and <= r_n/8 near nodes) with the linear predictor, the node rule and the hazard re-tracking
   elsewhere.  Returns {the roots at the vertices, the points, their roots, the index of each vertex in the points}. *)
trackAlongDense[cv_, vs_, singN_] := Module[{vsN = N[vs], nseg, modes, nps, pts, idx, R, niList, n, L, Lp, wPrev = None, nip = 0, roots, geoFlags},
   nseg = Length[vs] - 1;
   modes = Table[segDistMin[singN, vsN[[j]], vsN[[j + 1]]] >= 3 delta, {j, nseg}];
   nps = Table[Module[{len = Abs[vsN[[j + 1]] - vsN[[j]]]}, If[modes[[j]], Max[1, Ceiling[8 len]], Max[8, Ceiling[len/Min[1/128, nodeStepBound[vs[[j]], vs[[j + 1]]]/8]]]]], {j, nseg}];
   pts = Join[{First[vs]}, Join @@ Table[Table[vs[[j]] + (vs[[j + 1]] - vs[[j]]) i/nps[[j]], {i, 1, nps[[j]]}], {j, nseg}]];
   idx = Prepend[1 + Accumulate[nps], 1];
   geoFlags = Join[{False}, Join @@ Table[ConstantArray[modes[[j]], nps[[j]]], {j, nseg}]];
   n = Length[pts]; R = rootsList[cv, muOf[pts]]; niList = nearestNodeIdx /@ N[pts];
   L = leftRoot[cv, First[vs]]; Lp = L; roots = ConstantArray[L, n];
   Do[Module[{Lj, c = R[[All, j]], ni = niList[[j]], geo = geoFlags[[j]], pred, sw = (geoFlags[[j]] =!= geoFlags[[j - 1]]), gap = Abs[N[pts[[j]] - pts[[j - 1]]]]},
      Which[ni > 0 && ni == nip && wPrev =!= None,
         {Lj, wPrev} = selNode[c, pts[[j]], ni, wPrev],
        ni > 0,
         Lj = retrack[cv, pts[[j - 1]], pts[[j]], L, ndInfoR[[ni]]/8]; wPrev = wOfC[c, Lj, pts[[j]], ni],
        geo,
         pred = If[sw, L, L^2/Lp]; Lj = selLog[c, pred];
         If[logDist[Lj, L] > 0.3 logDist[Lj, otherLog[c, Lj]], Lj = retrack[cv, pts[[j - 1]], pts[[j]], L, gap/8]; denseRefine++]; wPrev = None,
        True,
         pred = If[sw, L, 2 L - Lp]; Lj = selLin[c, pred];
         If[Abs[Lj - L] > 0.3 Abs[Lj - otherLin[c, Lj]], Lj = retrack[cv, pts[[j - 1]], pts[[j]], L, gap/8]; denseRefine++]; wPrev = None];
      nip = ni; Lp = L; L = Lj; roots[[j]] = L], {j, 2, n}];
   {roots[[idx]], pts, roots, idx}];
(* THE SHEET TEST of a zero z near the contour: the root carried from the dense tracking to the polygon point q nearest to z, then to z along the
   straight leg and two legs offset by dl/2; the three must agree and none may trigger the tracking safety; z is on the contour's sheet iff the
   root vanishes there (|L| below half the smallest modulus of the other roots at z).  "on", "off" or "ambiguous". *)
robustOnSheetAt[cv_, z_, vs_, dense_, dl_, jq_, q_] := Module[{pts = dense[[2]], roots = dense[[3]], idx = dense[[4]], i0, i1, k, L0, m, other, hz, legs, res, L, dir},
   i0 = idx[[jq]]; i1 = idx[[jq + 1]];
   k = i0 - 1 + First[Ordering[Abs[N[pts[[i0 ;; i1]]] - N[q]], 1]];
   L0 = retrack[cv, pts[[k]], q, roots[[k]], Min[delta/16, dl/8]];
   m = muOf[{z}]; other = otherAtZero[cv, m[[1]]];
   dir = I N[z - q]/Max[Abs[N[z - q]], 10^-30];
   legs = {{q, z}, {q, q + dl dir/2, z + dl dir/2, z}, {q, q - dl dir/2, z - dl dir/2, z}};
   res = Table[hz = trackHazards; L = L0; Do[L = retrackChunked[cv, leg[[l]], leg[[l + 1]], L, dl/8], {l, Length[leg] - 1}]; {If[Abs[L] < other/2, "on", "off"], trackHazards - hz}, {leg, legs}];
   If[Length[Union[res[[All, 1]]]] == 1 && Total[res[[All, 2]]] == 0, res[[1, 1]], "ambiguous"]];
robustOnSheet[cv_, z_, vs_, dense_, dl_] := Module[{jq, q}, {jq, q} = nearestPoint[vs, z]; robustOnSheetAt[cv, z, vs, dense, dl, jq, q]];
robustOnSheetAll[cv_, z_, vs_, dense_, dl_] := Module[{vsN = N[vs], zN = N[z], feet, tested = {}, verdicts = {}},
   feet = Table[Module[{a = vsN[[j]], b = vsN[[j + 1]], ab, s}, ab = b - a; s = Clip[Re[(zN - a) Conjugate[ab]]/Max[Abs[ab]^2, 10^-300], {0, 1}]; {j, a + s ab, Abs[zN - (a + s ab)], s}], {j, Length[vs] - 1}];
   feet = SortBy[Select[feet, #[[3]] < 2 delta &], #[[3]] &];
   Do[If[! (Or @@ Table[Abs[f[[2]] - tq] < dl/2, {tq, tested}]),
      AppendTo[tested, f[[2]]]; AppendTo[verdicts, robustOnSheetAt[cv, z, vs, dense, dl, f[[1]], vs[[f[[1]]]] + (vs[[f[[1]] + 1]] - vs[[f[[1]]]]) SetPrecision[f[[4]], hp]]]], {f, feet}];
   Which[verdicts === {}, robustOnSheet[cv, z, vs, dense, dl], MemberQ[verdicts, "on"], "on", MemberQ[verdicts, "ambiguous"], "ambiguous", True, "off"]];
(* ---------- THE PERIOD ALONG THE POLYGON: adaptive Gauss-Legendre panels of length panelScale x min(1/2, d/2), d the segment's distance to the
   nearest point of quadSingN; panelScale = 1/2 gives the convergence check ---------- *)
quadSingN = {}; panelScale = 1;
quadNodes[vs_] := Module[{vsN = N[vs], nseg = Length[vs] - 1, nodes, wts, first, nps},
   nps = Table[Module[{len = Abs[vsN[[j + 1]] - vsN[[j]]], d, lp}, d = segDistMin[quadSingN, vsN[[j]], vsN[[j + 1]]]; lp = panelScale Min[1/2, Max[d/2, 10^-4]]; Max[1, Ceiling[len/lp]]], {j, nseg}];
   nodes = Join @@ Table[Module[{a = vs[[j]], b = vs[[j + 1]], np = nps[[j]]}, Join @@ Table[a + (b - a) (2 i + 1)/(2 np) + (b - a)/(2 np) gl16[[1]], {i, 0, np - 1}]], {j, nseg}];
   wts = Join @@ Table[Module[{a = vs[[j]], b = vs[[j + 1]], np = nps[[j]]}, Join @@ Table[(b - a)/(2 np) gl16[[2]], {i, 0, np - 1}]], {j, nseg}];
   first = Prepend[1 + 16 Accumulate[nps], 1];
   {nodes, wts, first}];
periodPoly[cv_, vs_, logLeft_] := Module[{nodes, wts, first, R, n, Lprev, Lprev2, lgPrev, lgs, pred, LE, lE, Lsel, niList, nip = 0, wPrev = None, ni, geo},
   {nodes, wts, first} = quadNodes[vs];
   n = Length[nodes]; R = rootsList[cv, muOf[nodes]]; niList = nearestNodeIdx /@ N[nodes];
   Lprev = (-1)^mRay Exp[SetPrecision[logLeft, hp]]; Lprev2 = Lprev; lgPrev = logLeft; lgs = ConstantArray[0, n]; Lsel = ConstantArray[0, n];
   Do[Module[{Lj, l, c = R[[All, j]], gap = If[j > 1, Abs[N[nodes[[j]] - nodes[[j - 1]]]], 0]}, ni = niList[[j]]; geo = gap >= 1/32;
      Which[ni > 0 && ni == nip && wPrev =!= None,
         {Lj, wPrev} = selNode[c, nodes[[j]], ni, wPrev],
        ni > 0,
         Lj = retrack[cv, If[j > 1, nodes[[j - 1]], First[vs]], nodes[[j]], Lprev, ndInfoR[[ni]]/8]; denseRefine++; wPrev = wOfC[c, Lj, nodes[[j]], ni],
        geo,
         pred = Lprev^2/Lprev2; Lj = selLog[c, pred];
         If[logDist[Lj, Lprev] > 0.3 logDist[Lj, otherLog[c, Lj]], Lj = retrack[cv, nodes[[j - 1]], nodes[[j]], Lprev, gap/8]; denseRefine++]; wPrev = None,
        True,
         pred = 2 Lprev - Lprev2; Lj = selLin[c, pred];
         If[j > 1 && Abs[Lj - Lprev] > 0.3 Abs[Lj - otherLin[c, Lj]], Lj = retrack[cv, nodes[[j - 1]], nodes[[j]], Lprev, gap/8]; denseRefine++]; wPrev = None];
      nip = ni;
      l = Log[(-1)^mRay Lj]; l = l + 2 Pi I Round[(Im[lgPrev] - Im[l])/(2 Pi)]; lgs[[j]] = l; Lsel[[j]] = Lj; Lprev2 = Lprev; Lprev = Lj; lgPrev = l], {j, n}];
   LE = retrack[cv, Last[nodes], Last[vs], Lprev, 1/32];
   lE = Log[(-1)^mRay LE]; lE = lE + 2 Pi I Round[(Im[lgPrev] - Im[lE])/(2 Pi)];
   {Exp[I Pi hV mRay] Total[Exp[hV lgs] wts], lE, LE, n, Lsel, nodes}];
periodFull[cv_, vs_, logLeft_] := Module[{pp = periodPoly[cv, vs, logLeft], U = Re[Last[vs]]}, {pp[[1]] + tails[U, logLeft, pp[[2]]], pp[[2]], pp[[3]], pp[[4]]}];
(* the same integral with an INDEPENDENT sheet assignment, restarted on every segment from the dense-tracking root at its start vertex *)
periodPolyB[cv_, vs_, LsV_, logLeft_, LselA_] := Module[{nodes, wts, first, R, n, lgPrev = logLeft, lgs, niList, nDiff = 0, firstDiff = None, LE, lE, Lprev, Lprev2, nip, wPrev, ni, geo},
   {nodes, wts, first} = quadNodes[vs];
   n = Length[nodes]; R = rootsList[cv, muOf[nodes]]; niList = nearestNodeIdx /@ N[nodes]; lgs = ConstantArray[0, n];
   Do[Lprev = LsV[[s]]; Lprev2 = Lprev; nip = 0; wPrev = None;
      Do[Module[{Lj, l, c = R[[All, j]], prevPt = If[j == first[[s]], vs[[s]], nodes[[j - 1]]], gap}, gap = Abs[N[nodes[[j]] - prevPt]]; ni = niList[[j]]; geo = j > first[[s]] && gap >= 1/32;
         Which[ni > 0 && ni == nip && wPrev =!= None,
            {Lj, wPrev} = selNode[c, nodes[[j]], ni, wPrev],
           ni > 0, Lj = retrack[cv, prevPt, nodes[[j]], Lprev, ndInfoR[[ni]]/8]; wPrev = wOfC[c, Lj, nodes[[j]], ni],
           geo, Lj = selLog[c, Lprev^2/Lprev2];
            If[logDist[Lj, Lprev] > 0.3 logDist[Lj, otherLog[c, Lj]], Lj = retrack[cv, prevPt, nodes[[j]], Lprev, gap/8]]; wPrev = None,
           True, Lj = selLin[c, 2 Lprev - Lprev2];
            If[Abs[Lj - Lprev] > 0.3 Abs[Lj - otherLin[c, Lj]], Lj = retrack[cv, prevPt, nodes[[j]], Lprev, gap/8]]; wPrev = None];
         nip = ni;
         If[Abs[Lj - LselA[[j]]] > 10^-12 Max[Abs[Lj], Abs[LselA[[j]]]], nDiff++; If[firstDiff === None, firstDiff = {j, N[nodes[[j]], 8]}]];
         l = Log[(-1)^mRay Lj]; l = l + 2 Pi I Round[(Im[lgPrev] - Im[l])/(2 Pi)]; lgs[[j]] = l; lgPrev = l; Lprev2 = Lprev; Lprev = Lj], {j, first[[s]], first[[s + 1]] - 1}], {s, Length[vs] - 1}];
   LE = retrack[cv, Last[nodes], Last[vs], Lprev, 1/32]; lE = Log[(-1)^mRay LE]; lE = lE + 2 Pi I Round[(Im[lgPrev] - Im[lE])/(2 Pi)];
   {Exp[I Pi hV mRay] Total[Exp[hV lgs] wts], lE, nDiff, firstDiff}];
timing = <||>; addT[key_, dt_] := (timing[key] = Lookup[timing, key, 0] + dt);
clearanceOf[pN_, othersN_] := Min[delta, 0.45 Min[Append[Abs[othersN - pN], Infinity]]];
