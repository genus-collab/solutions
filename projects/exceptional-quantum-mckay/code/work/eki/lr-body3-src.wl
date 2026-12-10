(* ---------- ONE STEP OF THE CONTINUATION ----------
   from (t, polygon vs0, sheets Ls0, singular points with their previous positions for the predictor, the zero statuses zst0) to t + dt.
   ZERO STATUSES (zst: index -> status): none = untested, an obstacle;  "on" = on the contour's sheet: an obstacle;  "off" = TRANSPARENT (on the
   other sheet at the part of the contour nearest to it): not pushed, exempt from the crossing and parity guards, and RE-VERIFIED AT EVERY STEP
   from its current nearest polygon point (the contour may have been deformed around a branch point, where the sheets are exchanged): a zero
   found on the sheet becomes "on" and the step FAILS (the retry treats it as an obstacle).  An untested zero is tested when it comes into
   CONTACT with the contour (within 1.5 x its push clearance).  Statuses are forgotten beyond 4 delta.  A transparent zero limits the step so
   that it moves by less than half its clearance per step (it cannot jump across a finger of the contour).
   GUARDS: every guarded point (branch points, poles, zeros not "off") moved by less than half its distance to the old polygon (crossing guard)
   and stayed on its side of the contour (parity guard).
   Returns {"ok", vs, Ls, bp, nd, logLeft, nObs, nPush, newtonIt, dtNext, zst, limiter} or {"fail", reason, zst}. *)
stepTo[tOld_, dt_, vs0_, Ls0_, bpCur_, bpPrev_, bpPrev2_, ndCur_, ndPrev_, ndPrev2_, dtPrev_, dtPrev2_, logLeftOld_, zst0_] := Module[{tNew = tOld + dt, cv, pred, bpNew, bres, bit, ndNew, npers, vs = vs0, Ls = Ls0, zs, zsOld, poles, cand, obs, obsAll, iter = 0, moved = 0, nPush = 0, U, T1, dOld, disp, dtNext, nb, distZ, zst, offK, gz, guardedZ, limiter, singN, dls, sideBefore, sideAfter, vW, bpp, failZ = None, densePre = None},
   T1 = AbsoluteTime[]; cv = curveAt[tNew]; addT["curve", AbsoluteTime[] - T1];
   pred = Function[{u0, u1, u2}, Module[{v1 = (u0 - u1)/dtPrev, v2 = (u1 - u2)/dtPrev2, a}, a = 2 (v1 - v2)/(dtPrev + dtPrev2); u0 + dt (v1 + (dtPrev/2) a) + dt^2 a/2]];
   T1 = AbsoluteTime[]; {bpNew, ndNew, bres, bit, npers} = newtonAll[cv, pred[bpCur, bpPrev, bpPrev2], pred[ndCur, ndPrev, ndPrev2], 8]; addT["newton", AbsoluteTime[] - T1];
   If[bres > 10^-12, Return[{"fail", "Newton on the singular points of the discriminant did not converge (last step " <> sf[bres] <> ")", zst0}]];
   If[npers > 10^-24, Return[{"fail", "a node no longer persists: |D|/scale = " <> sf[npers], zst0}]];
   If[minDist[bpNew] < 10^-8 || minCross[bpNew, ndNew] < 10^-8 || minDist[ndNew] < 10^-8, Return[{"fail", "two singular points of the discriminant coincide", zst0}]];
   T1 = AbsoluteTime[];
   vW = Join[valW, valW, valW]; zs = Join @@ Table[zeroU[tNew] + 2 Pi I n, {n, -1, 1}]; zsOld = zs - dt vW; nb = Length[bpNew]; poles = Join @@ Table[poleU + 2 Pi I n, {n, -1, 1}];
   bpp = N[Join[bpNew, poles]]; setNodeInfo[ndNew, Join[bpNew, poles]];
   (* statuses are forgotten beyond 4 delta; the crossing guard for the branch points and the non-transparent zeros *)
   distZ = polyDists[N[zs], N[vs0]]; zst = KeySelect[zst0, distZ[[#]] < 4 delta &];
   offK = Keys[Select[zst, # === "off" &]]; guardedZ = Complement[Range[Length[zs]], offK];
   disp = N[Abs[Join[bpNew - bpCur, dt vW[[guardedZ]]]]];
   dOld = polyDists[N[Join[bpCur, zsOld[[guardedZ]]]], N[vs0]];
   If[Or @@ Thread[disp > dOld/2], Module[{w = First[Flatten[Position[Thread[disp > dOld/2], True]]]},
     Return[{"fail", "a singular point moved by more than half its distance to the contour (crossing guard): " <> If[w <= nb, "branch point " <> ToString[N[bpNew[[w]], 6]], "zero " <> ToString[guardedZ[[w - nb]]] <> " at " <> ToString[N[zs[[guardedZ[[w - nb]]]], 6]]] <> ", distance " <> sf[dOld[[w]]] <> ", moved " <> sf[disp[[w]]], zst}]]];
   addT["guard", AbsoluteTime[] - T1];
   T1 = AbsoluteTime[]; Module[{R = rootsList[cv, muOf[vs]]}, Ls = Table[selLog[R[[All, j]], Ls[[j]]], {j, Length[vs]}]]; addT["vertexroots", AbsoluteTime[] - T1];
   T1 = AbsoluteTime[];
   obsAll = Join[bpNew, zs, poles]; singN = N[Join[obsAll, ndNew]];
   (* the obstacles within 3 delta: branch points, poles and the non-transparent zeros; vertices at spacing delta/2 near them *)
   cand = Join[Pick[Join[bpNew, poles], Thread[polyDists[bpp, N[vs]] < 3 delta]], zs[[Select[guardedZ, distZ[[#]] < 3 delta &]]]];
   If[cand =!= {}, Do[vs = insertNear[vs, o, 3 delta], {o, cand}]; If[Length[vs] > Length[Ls], Ls = sheetsAfterInsert[cv, vs, vs0, Ls]]];
   obs = cand;
   (* the side of every obstacle relative to the contour at the previous step (its old position against the old polygon), for the pushes *)
   obsSide = Module[{oldOf = AssociationThread[Join[bpNew, poles, zs], Join[bpCur, poles, zsOld]]}, If[obs === {}, {}, sideOf[N[Lookup[oldOf, obs]], N[vs0]]]];
   dls = Table[clearanceOf[N[o], N[DeleteCases[obs, o]]], {o, obs}];
   (* CONTACT TESTS: an untested zero of the obstacles within 1.5 dl of the polygon *)
   Do[Module[{z = zs[[j]], i, dl, verdict, near},
      i = First[FirstPosition[obs, z]]; dl = dls[[i]];
      If[distZ[[j]] < 1.5 dl,
       If[densePre === None, densePre = trackAlongDense[cv, vs, singN]];
       near = Module[{oth = DeleteCases[obs, z]}, If[oth === {}, {Infinity, None}, Module[{k = First[Ordering[Abs[N[oth] - N[z]], 1]]}, {Abs[N[oth[[k]] - z]], N[oth[[k]], 5]}]]];
       verdict = robustOnSheet[cv, z, vs, densePre, dl];
       Print["    [contact] t = ", N[tNew, 6], ": zero ", j, " at ", N[z, 5], " (distance ", sf[distZ[[j]]], " to the contour, clearance ", sf[dl], ", nearest other obstacle at ", sf[near[[1]]], "): the zero is ", verdict, " the contour's sheet",
         Switch[verdict, "off", " -> transparent", "on", " -> an obstacle", _, " -> kept as an obstacle, to be tested again"], tm[]];
       Which[verdict === "off", zst[j] = "off"; obs = Delete[obs, i]; dls = Table[clearanceOf[N[o], N[DeleteCases[obs, o]]], {o, obs}],
             verdict === "on", zst[j] = "on"]]],
    {j, Select[guardedZ, ! KeyExistsQ[zst, #] && MemberQ[obs, zs[[#]]] &]}];
   offK = Keys[Select[zst, # === "off" &]]; gz = Complement[Range[Length[zs]], offK];
   (* PINCHED obstacles (another obstacle closer than 2 delta): the push clearance dl is below delta, so the vertices within 2 dl of them must be
      spaced at dl/2 *)
   Module[{vsBefore = vs}, Do[If[dls[[i]] < delta, vs = insertNear[vs, obs[[i]], 2 dls[[i]], dls[[i]]/2, 2 dls[[i]]]], {i, Length[obs]}];
    If[Length[vs] > Length[vsBefore], Ls = sheetsAfterInsert[cv, vs, vsBefore, Ls]]];
   addT["insert", AbsoluteTime[] - T1]; T1 = AbsoluteTime[];
   If[obs =!= {},
    While[iter < 8, iter++; moved = 0;
     Do[Module[{vsN, mv}, {vsN, mv} = pushFrom[vs, obs[[i]], dls[[i]], obsSide[[i]]];
        If[mv > 0, Ls = Table[If[vsN[[j]] === vs[[j]], Ls[[j]], retrack[cv, vs[[j]], vsN[[j]], Ls[[j]]]], {j, Length[vs]}]; vs = vsN; moved += mv]], {i, Length[obs]}];
     nPush += moved; If[moved == 0, Break[]]];
    If[moved > 0, Return[{"fail", "the pushes did not settle in 8 rounds (two singular points pinching the contour?)", zst}]]];
   addT["push", AbsoluteTime[] - T1]; T1 = AbsoluteTime[];
   U = Uof[tNew];
   If[Max[Abs[Re[N[Join[obsAll, ndNew]]]]] > U - 5, Return[{"fail", "a singular point approaches the end of the contour: increase the speed bound", zst}]];
   If[Re[Last[vs]] < U, vs[[-1]] = SetPrecision[U, hp]; vs[[1]] = SetPrecision[-U, hp]; Ls[[1]] = leftRoot[cv, vs[[1]]]; Ls[[-1]] = rightRoot[cv, vs[[-1]]]];
   {vs, Ls} = straighten[vs, Ls, N[Join[bpNew, poles, zs[[gz]]]]];
   (* PARITY GUARD: the guarded points are on the same side of the contour as before the step *)
   sideBefore = sideOf[N[Join[bpCur, poles, zsOld[[gz]]]], N[vs0]]; sideAfter = sideOf[N[Join[bpNew, poles, zs[[gz]]]], N[vs]];
   If[sideBefore =!= sideAfter, Module[{w = First[Flatten[Position[MapThread[UnsameQ, {sideBefore, sideAfter}], True]]], np = Length[poles]},
     Return[{"fail", "an obstacle changed side of the contour during the deformation (parity guard): " <> Which[w <= nb, "branch point " <> ToString[N[bpNew[[w]], 6]], w <= nb + np, "pole " <> ToString[N[poles[[w - nb]], 6]], True, "zero " <> ToString[gz[[w - nb - np]]] <> " at " <> ToString[N[zs[[gz[[w - nb - np]]]], 6]]], zst}]]];
   (* RE-VERIFICATION of the transparent zeros on the final polygon of the step *)
   If[offK =!= {}, Module[{dense, othersN = N[Join[bpNew, poles, zs[[gz]]]], nearK},
     (* only the transparent zeros within 2 delta of the new contour need the re-verification: a farther one moves by less than half its
        clearance (< delta/2) per step and is re-verified before it can reach the contour *)
     nearK = Select[offK, polyDists[{N[zs[[#]]]}, N[vs]][[1]] < 2 delta &];
     If[nearK =!= {}, dense = trackAlongDense[cv, vs, singN]];
     Do[Module[{dlz = clearanceOf[N[zs[[j]]], othersN], verdict}, verdict = robustOnSheetAll[cv, zs[[j]], vs, dense, dlz];
        If[verdict =!= "off", zst[j] = "on"; failZ = j;
         Print["    [contact] t = ", N[tNew, 6], ": the transparent zero ", j, " at ", N[zs[[j]], 5], " is now ", verdict, " the contour's sheet at a nearby part of the contour (distance ", sf[polyDists[{N[zs[[j]]]}, N[vs]][[1]]], ", clearance ", sf[dlz], "): it becomes an obstacle and the step is repeated", tm[]]]], {j, nearK}]]];
   If[failZ =!= None, Return[{"fail", "a transparent zero met the contour on its sheet: zero " <> ToString[failZ] <> " at " <> ToString[N[zs[[failZ]], 6]], zst}]];
   (* the next step: for every branch point and non-transparent zero, half its distance to the new polygon over its speed; for every transparent
      zero, half its clearance over its speed *)
   Module[{dNew, obsT, obsSpd, rates, othersN = N[Join[bpNew, poles, zs[[gz]]]]},
    obsT = Join[bpNew, zs[[gz]], zs[[offK]]];
    obsSpd = Join[If[dt > 0, Take[disp, nb]/dt, ConstantArray[0, nb]], Abs[vW[[gz]]], Abs[vW[[offK]]]];
    dNew = Join[polyDists[N[Join[bpNew, zs[[gz]]]], N[vs]], Table[clearanceOf[N[zs[[j]]], othersN], {j, offK}]];
    rates = MapThread[(#1/2)/Max[#2, 10^-3] &, {dNew, obsSpd}];
    dtNext = 0.8 Min[rates];
    limiter = Module[{i = First[Ordering[rates, 1]], o, others, near, ng = Length[gz]},
      o = obsT[[i]]; others = DeleteCases[obs, o]; near = If[others === {}, {Infinity, None}, Module[{k = First[Ordering[Abs[N[others] - N[o]], 1]]}, {Abs[N[others[[k]] - o]], N[others[[k]], 6]}]];
      {Which[i <= nb, "bp", i <= nb + ng, "zero " <> ToString[gz[[i - nb]]] <> " (" <> Lookup[zst, gz[[i - nb]], "untested"] <> ")", True, "transparent zero " <> ToString[offK[[i - nb - ng]]]], N[o, 6], dNew[[i]], obsSpd[[i]], near, Length[obs]}]];
   addT["rest", AbsoluteTime[] - T1];
   {"ok", vs, Ls, bpNew, ndNew, logLeftOf[cv, First[vs], logLeftOld], Length[obs], nPush, bit, dtNext, zst, limiter}];
sampleTimes = DeleteDuplicates[Join[{t0}, Select[Table[j dtSample, {j, 1, Ceiling[Tmax/dtSample]}], # <= Tmax &], {Tmax}]];
tCur = t0; bpCur = bp; bpPrev = bp; bpPrev2 = bp; ndCur = nodeU; ndPrev = nodeU; ndPrev2 = nodeU; dtPrev = 1; dtPrev2 = 1;
polesAll = Join @@ Table[poleU + 2 Pi I n, {n, -1, 1}];
setNodeInfo[nodeU, Join[bp, polesAll]];
vsCur = SetPrecision[mkPolyInit[Uof[t0]], hp];                       (* the initial polygon with the contour half-length of S3 *)
logLeftCur = logLeftOf[cv0, First[vsCur], logL0];
Module[{zs0 = Join @@ Table[zeroU[t0] + 2 Pi I n, {n, -1, 1}], singN, dense, dz, bpp},
  singN = N[Join[bp, zs0, polesAll, nodeU]]; dense = trackAlongDense[cv0, vsCur, singN]; LsCur = dense[[1]];
  Print["  initial polygon of S3: ", Length[vsCur], " vertices, U = ", N[Uof[t0]], ";  right end of the tracked sheet: ", sf[Abs[Last[LsCur]/(cv0["cR"] muOf[Last[vsCur]]^kS) - 1]]];
  (* the zeros in contact with the initial contour (for an odd ray, the zero of the other sheet at the clean point) are tested at once *)
  zstCur = <||>; bpp = N[Join[bp, polesAll]]; dz = polyDists[N[zs0], N[vsCur]];
  Do[Module[{dl = clearanceOf[N[zs0[[j]]], bpp], verdict},
     If[dz[[j]] < 1.5 dl, verdict = robustOnSheet[cv0, zs0[[j]], vsCur, dense, dl];
      Print["  zero ", j, " at ", N[zs0[[j]], 5], " is in contact with the initial contour (distance ", sf[dz[[j]]], "): ", verdict, " the contour's sheet", If[verdict === "off", " -> transparent", ""]];
      Which[verdict === "off", zstCur[j] = "off", verdict === "on", zstCur[j] = "on"]]], {j, Length[zs0]}]];
Print["  initial zero statuses: ", zstCur];
samples = {}; nSteps = 0; nRetry = 0; failure = None; failTally = <||>; maxVerts = Length[vsCur]; maxObs = 0; totPush = 0; totNewton = 0; worstTrack = 0; worstQuad = 0;
dtBase = delta/(2 vMax); dtCap = 1/(2 vMax); dtNextCur = dtBase;
(* CHECKPOINT: after every sample the whole state of the continuation is saved; a run with the same parameters resumes from the last sample
   (a cluster job that hit its time limit is simply submitted again).  The samples before the checkpoint are kept, the later ones recomputed. *)
ckptFile = dataDir <> If[TT == 6, "/e6lg-lr-k" <> ToString[mRay], "/e7lg-lr-r" <> ToString[rayArg]] <> tag <> "-ckpt.m";
ckptKey = {TT, rayArg, dd, Tmax, hV, dtSample, delta, detourSide, hp};
ckptVars := {tCur, vsCur, LsCur, bpCur, bpPrev, bpPrev2, ndCur, ndPrev, ndPrev2, dtPrev, dtPrev2, logLeftCur, zstCur, dtNextCur, samples, nSteps, nRetry, failTally, maxVerts, maxObs, totPush, totNewton, worstTrack, worstQuad};
saveCkpt[] := Put[<|"key" -> ckptKey, "state" -> ckptVars|>, ckptFile];
tResume = t0;
If[FileExistsQ[ckptFile], Module[{ck = Get[ckptFile]},
   If[AssociationQ[ck] && ck["key"] === ckptKey,
    {tCur, vsCur, LsCur, bpCur, bpPrev, bpPrev2, ndCur, ndPrev, ndPrev2, dtPrev, dtPrev2, logLeftCur, zstCur, dtNextCur, samples, nSteps, nRetry, failTally, maxVerts, maxObs, totPush, totNewton, worstTrack, worstQuad} = ck["state"];
    setNodeInfo[ndCur, Join[bpCur, polesAll]]; tResume = tCur;
    Print["  RESUMED from the checkpoint ", ckptFile, " at t = ", N[tCur, 8], " (", Length[samples], " samples, ", nSteps, " steps so far)"],
    Print["  a checkpoint file with other parameters exists (", ckptFile, "): ignored, starting from t0"]]]];
Do[If[tResume > t0 && ts <= tResume + 10^-12, Continue[]]; Module[{tTarget = ts, dt, tries},
   While[tCur < tTarget && failure === None,
    dt = Min[Max[dtBase/64, Min[dtNextCur, dtCap]], 2 dtPrev, tTarget - tCur]; tries = 0;
    While[True,
     Module[{r = stepTo[tCur, dt, vsCur, LsCur, bpCur, bpPrev, bpPrev2, ndCur, ndPrev, ndPrev2, dtPrev, dtPrev2, logLeftCur, zstCur]},
      If[r[[1]] === "ok",
       bpPrev2 = bpPrev; ndPrev2 = ndPrev; dtPrev2 = dtPrev; bpPrev = bpCur; ndPrev = ndCur; dtPrev = dt; {vsCur, LsCur, bpCur, ndCur, logLeftCur} = r[[2 ;; 6]]; tCur = tCur + dt; nSteps++;
       maxVerts = Max[maxVerts, Length[vsCur]]; maxObs = Max[maxObs, r[[7]]]; totPush += r[[8]]; totNewton += r[[9]]; dtNextCur = r[[10]]; zstCur = r[[11]];
       If[Mod[nSteps, 100] == 0, Print["    [progress] step ", nSteps, ", t = ", N[tCur, 6], ", dt = ", sf[dt], ", next dt ", sf[dtNextCur], ", vertices ", Length[vsCur], ", retries ", nRetry, ", zero statuses ", zstCur,
          "; the step is limited by ", r[[12]][[1]], " at ", r[[12]][[2]], " (distance ", sf[r[[12]][[3]]], ", speed ", sf[r[[12]][[4]]], "; nearest other obstacle at ", sf[r[[12]][[5, 1]]], "; ", r[[12]][[6]], " obstacles)", tm[]]]; Break[],
       tries++; nRetry++; dt = dt/2; failTally[r[[2]]] = Lookup[failTally, r[[2]], 0] + 1; If[Length[r] >= 3, zstCur = r[[3]]];
       If[tries > 10, failure = r[[2]] <> " at t = " <> ToString[N[tCur + 2 dt]]; Break[]]]]]];
   If[failure === None,
    Module[{cv = curveAt[tCur], dense, LsAlong, res, resB, res2, consist, rightOK, bumps, zsC, offK, dMin, pp, TS = AbsoluteTime[]},
     setNodeInfo[ndCur, Join[bpCur, polesAll]];
     zsC = Join @@ Table[zeroU[tCur] + 2 Pi I n, {n, -1, 1}]; offK = Keys[Select[zstCur, # === "off" &]];
     quadSingN = Module[{dz = polyDists[N[zsC], N[vsCur]]}, N[Join[bpCur, zsC[[Select[Range[Length[zsC]], ! (MemberQ[offK, #] && dz[[#]] < delta/4) &]]], polesAll, ndCur]]];   (* all zeros except the transparent ones lying on the contour (off the sheet of every nearby part of the contour: the panel rule would otherwise get a zero distance), and the nodes (not singular for the integrand, but the ROOT SELECTION needs Gauss nodes much closer than the node disc) *)
     dense = trackAlongDense[cv, vsCur, N[Join[bpCur, zsC, polesAll, ndCur]]]; LsAlong = dense[[1]];
     consist = Max[MapThread[Abs[#1 - #2]/Max[Abs[#1], 10^-300] &, {LsAlong, LsCur}]];
     pp = periodPoly[cv, vsCur, logLeftCur]; res = {pp[[1]] + tails[Re[Last[vsCur]], logLeftCur, pp[[2]]], pp[[2]], pp[[3]], pp[[4]]};
     resB = periodPolyB[cv, vsCur, LsAlong, logLeftCur, pp[[5]]];
     res2 = Block[{panelScale = 1/2}, periodFull[cv, vsCur, logLeftCur]];
     rightOK = Abs[res[[3]]/(cv["cR"] muOf[Last[vsCur]]^kS) - 1];
     bumps = Max[Abs[Im[N[vsCur]]]];
     dMin = <|"nodes" -> Min[polyDists[N[ndCur], N[vsCur]]], "bp" -> Min[polyDists[N[bpCur], N[vsCur]]], "poles" -> Min[polyDists[N[polesAll], N[vsCur]]],
        "zeros on" -> Min[Append[polyDists[N[zsC[[Complement[Range[Length[zsC]], offK]]]], N[vsCur]], Infinity]], "zeros off" -> If[offK === {}, Infinity, Min[polyDists[N[zsC[[offK]]], N[vsCur]]]]|>;
     worstTrack = Max[worstTrack, Abs[(resB[[1]] + tails[Re[Last[vsCur]], logLeftCur, resB[[2]]])/res[[1]] - 1]]; worstQuad = Max[worstQuad, Abs[res2[[1]]/res[[1]] - 1]];
     If[rightOK > 10^-6, Module[{fromL, fromR, L, bad},
       fromL = ConstantArray[0, Length[vsCur]]; L = leftRoot[cv, First[vsCur]]; fromL[[1]] = L; Do[L = retrack[cv, vsCur[[j - 1]], vsCur[[j]], L, delta/8]; fromL[[j]] = L, {j, 2, Length[vsCur]}];
       fromR = ConstantArray[0, Length[vsCur]]; L = rightRoot[cv, Last[vsCur]]; fromR[[-1]] = L; Do[L = retrack[cv, vsCur[[j + 1]], vsCur[[j]], L, delta/8]; fromR[[j]] = L, {j, Length[vsCur] - 1, 1, -1}];
       bad = Flatten[Position[MapThread[Abs[#1 - #2] > 10^-12 Abs[#1] &, {fromL, fromR}], True]];
       Print["    RIGHT-END FAILURE: tracking from the left and from the right disagree at ", Length[bad], " of ", Length[vsCur], " vertices, indices ", If[bad === {}, {}, {First[bad], Last[bad]}]]]];
     Print["  t = ", N[tCur, 5], ": period = ", N[res[[1]], 18], "  |.| e^{-Re h <omega_c,d> t} = ", sf[Abs[res[[1]]] Exp[-Re[hV] vC tCur]], ";  vertices ", Length[vsCur], ", max |Im u| ", sf[bumps], ", U = ", N[Uof[tCur]],
       ";  right end/(cR mu^k) - 1: ", sf[rightOK], ";  independent tracking: ", resB[[3]], " of ", res[[4]], " Gauss nodes differ", If[resB[[3]] > 0, " (first at " <> ToString[resB[[4]]] <> ")", ""], ", period ratio - 1: ", sf[Abs[(resB[[1]] + tails[Re[Last[vsCur]], logLeftCur, resB[[2]]])/res[[1]] - 1]],
       ";  halved panels: ratio - 1 = ", sf[Abs[res2[[1]]/res[[1]] - 1]], ";  along-polygon vs carried vertex roots ", sf[consist], ";  min distance of the contour to ", Normal[Round[dMin, 10^-6]],
       ";  steps ", nSteps, " (retries ", nRetry, ", Newton iterations ", totNewton, "), pushes ", totPush, ", max obstacles ", maxObs, ", zero statuses ", zstCur, ", tracking refinements ", trackHazards, "+", denseRefine,
       ";  |Re u|/t of the branch points <= ", sf[Max[Abs[Re[bpCur]]]/tCur], ";  next dt ", sf[dtNextCur], ";  sample time ", Round[AbsoluteTime[] - TS, 0.1], " s", tm[]];
     Print["    time per part (s): ", Round[timing, 0.1], ";  retries by reason: ", Merge[KeyValueMap[StringTake[#1, UpTo[60]] -> #2 &, failTally], Total]];
     AppendTo[samples, <|"t" -> tCur, "period" -> res[[1]], "periodB" -> resB[[1]] + tails[Re[Last[vsCur]], logLeftCur, resB[[2]]], "periodHalved" -> res2[[1]], "rightEnd" -> rightOK, "consist" -> consist, "nVert" -> Length[vsCur], "maxIm" -> bumps, "logLeft" -> logLeftCur, "logRight" -> res[[2]], "nodes" -> res[[4]], "bp" -> bpCur, "nodesU" -> ndCur, "statuses" -> zstCur, "minDist" -> dMin, "polygon" -> vsCur|>]; saveCkpt[]]]], {ts, sampleTimes}];
If[failure =!= None, Print["FAIL  the continuation stopped: ", failure]; nFail++];
Print["  continuation done: ", nSteps, " steps, ", nRetry, " retries, max vertices ", maxVerts, ", pushes ", totPush, tm[]];
chk["the continuation reached T = " <> ToString[N[Tmax]] <> " without a failure", failure === None && tCur >= Tmax - 10^-12];
chk["at every sample the tracked root ends on the mu^k root (the contour stays in the class of the ray)", samples =!= {} && Max[#["rightEnd"] & /@ samples] < 10^-6];
chk["at every sample the independent sheet assignment along the polygon (restarted on every segment from the dense tracking) gives the same period to 1e-20", samples =!= {} && worstTrack < 10^-20];
chk["at every sample the quadrature is converged: the adaptive panels and the halved panels agree to 1e-20", samples =!= {} && worstQuad < 10^-20];
Put[{"type" -> TT, "ray" -> {kS, mRay}, "rayIndex" -> rayArg, "k" -> mRay, "dd" -> dd, "T" -> Tmax, "h" -> hV, "delta" -> delta, "t0" -> t0, "vC" -> vC, "hp" -> hp, "detourSide" -> detourSide, "samples" -> samples, "finalPolygon" -> vsCur, "finalBranchPoints" -> bpCur, "finalNodes" -> ndCur, "failure" -> failure,
   "note" -> "continuation of the ray period Pi_k along X = xi + t d (d with Dynkin labels dd, t real): samples = associations t, period (also with the independent sheet assignment and with halved panels), right-end check, along-polygon vs carried vertex roots, vertices, max |Im u|, the continued logs of (-1)^k Lambda at the ends, quadrature nodes, the simple branch points and the nodes (u-plane of the ray), the zero statuses (on/off the contour's sheet), the minimal distances of the contour to the singular points, the polygon"},
  If[TT == 6, dataDir <> "/e6lg-lr-k" <> ToString[mRay] <> tag <> ".m", dataDir <> "/e7lg-lr-r" <> ToString[rayArg] <> tag <> ".m"]];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
