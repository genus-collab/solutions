(* jet-quad.wl -- m6-jet (lr8m6): the integrand on the branch continued numerically from Lambda_B, the Newton iteration, the root margins and the
   ray quadrature (formerly section (E) of jet-lib.wl; moved here so that changes to it do not touch the data steps upts.wls, curve-pts.wls,
   num0.wls).  Loaded by jet.wls after jet-lib.wl.  ASCII only.
   - evalCoef: palindromic evaluation a_e(mu)/mu^120 = c_e[0] + sum_{n=1}^{120} c_e[n] (mu^n + mu^-n), c_e[n] = A_e[120 + n] (the ten lists are
     palindromic for every u: curve-pts.wls checks it at the two points).
   - newtonFP: Newton from Lambda_B at FIXED precision hp, stopping at |dLambda| <= 10^-(hp - 40) |Lambda| (attainable: about 30 digits are lost to
     cancellation in the degree-240 coefficients; the E7 lesson of m6B-jet run 1), cap 40 iterations, the count recorded.
   - marginAt (machine precision) and marginAtP (prec digits): the relative distance min_j |Lambda_j/Lambda - 1| of the followed root Lambda from the
     other eight roots of the fibre: deflate f(t) = sum_e a_e t^e by (t - Lambda) (synthetic division), scale g(Lambda s), eigenvalues of the companion
     matrix.  The machine routine locates the minimum along a path; the margin of record is marginAtP at 40 digits at the minimising node.
     HISTORY: jet.wls run b-1 (logs/jet-b-1.log) validated the machine routine against the exact tau = 0 roots and failed on ray 18 by 2.4e-6 > 1e-6
     (the EXACTLY DOUBLE roots Lambda_10, Lambda_15 of the tau = 0 fibre; logs/diag-margin-1.log: 40 digits give 1e-24); run c-1 (logs/jet-c-1.log)
     validated the 40-digit routine and failed on ray 49 at u = 0 (0.130 against the exact 0.134, General::ovfl): there the tau = 0 fibre has a
     DOUBLE ROOT AT Lambda = 0 (Lambda_15 = 0), the two lowest scaled coefficients are noise of size 1e-120 relative, and the arbitrary-precision
     eigensolver broke down on these noise entries.  Fix: entries below 1e-80 relative (the accuracy of the deflated coefficients) are set to exact
     0 and the others are set to precision prec; the machine routine already clipped (below 1e-280) and gave 0.134.
   - quadRay: composite Gauss-Legendre on the panels of jet-lib.wl (D), the integrand e^{i pi h m} exp(h Log((-1)^m Lambda)) at wp + 10 digits. *)
coefMat[lists_] := Table[lists[[e + 1, 121 ;; 241]], {e, 0, 9}];
evalCoef[cm_, muv_] := Module[{pw = FoldList[Times, muv, ConstantArray[muv, 119]], pwi},
   pwi = FoldList[Times, 1/muv, ConstantArray[1/muv, 119]];
   cm . Join[{1}, pw + pwi]];
newtonFP[a_, L0_, hp_] := Module[{L = SetPrecision[L0, hp], aa = SetPrecision[a, hp], ad, f, fp, dL = 1, it = 0, cvg = False},
   ad = Rest[aa] Range[9];
   While[it < 40, f = Fold[#1 L + #2 &, 0, Reverse[aa]]; fp = Fold[#1 L + #2 &, 0, Reverse[ad]]; dL = f/fp; L = SetPrecision[L - dL, hp]; it++;
    If[Abs[dL] <= 10^-(hp - 40) Abs[L], cvg = True; Break[]]];
   {L, it, cvg}];
companion[c_] := Module[{n = Length[c] - 1, cm, mon},
   mon = c[[1 ;; n]]/c[[n + 1]];
   cm = ConstantArray[0. + 0. I, {n, n}]; Do[cm[[i + 1, i]] = 1., {i, n - 1}]; cm[[All, n]] = -mon; cm];
(* returns {min_j |s_j - 1| over the deflated roots, |s - 1| for the root of f nearest to 1 (consistency figure), relative deflation remainder} *)
marginAt[a_, L_] := Module[{b = ConstantArray[0, 9], r, sc, mx, cn, rts, rtsF, scF},
   b[[9]] = a[[10]]; Do[b[[k]] = a[[k + 1]] + L b[[k + 1]], {k, 8, 1, -1}];
   r = a[[1]] + L b[[1]];
   sc = Table[b[[k + 1]] L^k, {k, 0, 8}]; mx = Max[Abs[sc]];
   cn = N[Table[If[Abs[sc[[k]]]/mx < 10^-280, 0, sc[[k]]/mx], {k, 9}]];
   rts = Eigenvalues[companion[cn]];
   scF = Table[a[[k + 1]] L^k, {k, 0, 9}]; scF = N[Table[If[Abs[scF[[k]]]/Max[Abs[scF]] < 10^-280, 0, scF[[k]]/Max[Abs[scF]]], {k, 10}]];
   rtsF = Eigenvalues[companion[scF]];
   {Min[Abs[rts - 1]], Min[Abs[rtsF - 1]], N[Abs[r]/(Max[Abs[Table[a[[k + 1]] L^k, {k, 0, 9}]]])]}];
marginAtP[a_, L_, prec_] := Module[{b = ConstantArray[0, 9], sc, mx, cmx, mon},
   b[[9]] = a[[10]]; Do[b[[k]] = a[[k + 1]] + L b[[k + 1]], {k, 8, 1, -1}];
   sc = Table[b[[k + 1]] L^k, {k, 0, 8}]; mx = Max[Abs[sc]];
   sc = Table[If[Abs[sc[[k]]]/mx < 10^-80, 0, SetPrecision[sc[[k]]/mx, prec]], {k, 9}];
   mon = sc[[1 ;; 8]]/sc[[9]];
   cmx = ConstantArray[0, {8, 8}]; Do[cmx[[i + 1, i]] = 1, {i, 7}]; cmx[[All, 8]] = -mon; cmx = SetPrecision[cmx, prec];
   Min[Abs[Eigenvalues[cmx] - 1]]];
(* one ray quadrature on the curve with coefficient matrix cm, or (cm = "explicit") with Lambda_B exactly; returns the integral and diagnostics *)
quadRay[m_, cm_, h_, mesh_, n_, hp_, wp_, withMargin_ : True] := Module[{phB = N[Exp[I Pi h m], wp + 10], sg = (-1)^m, muS = N[Exp[I Pi m/30], hp + 20],
    xw = glRule[n, hp + 20], tot = 0, maxIt = 0, allCvg = True, minPrecA = Infinity, maxRel = 0, minMarg = Infinity, maxNear = 0, maxDefl = 0, nNodes = 0, hN = N[h, wp + 10], vAt,
    argMin = {}, uMin = Null},
   vAt[uu_] := Module[{muv = muS Exp[SetPrecision[uu, hp + 20]], LB, a, nw, L, mg},
     LB = muv^30 + muv^-30; nNodes++;
     If[cm === "explicit", L = SetPrecision[LB, hp],
      a = evalCoef[cm, muv]; minPrecA = Min[minPrecA, Min[Precision /@ a]];
      nw = newtonFP[a, LB, hp]; L = nw[[1]]; maxIt = Max[maxIt, nw[[2]]]; If[! nw[[3]], allCvg = False];
      maxRel = Max[maxRel, Abs[L/LB - 1]];
      If[withMargin, mg = marginAt[SetPrecision[a, hp], L];
       If[mg[[1]] < minMarg, minMarg = mg[[1]]; argMin = {SetPrecision[a, hp], L}; uMin = uu];
       maxNear = Max[maxNear, mg[[2]]]; maxDefl = Max[maxDefl, mg[[3]]]]];
     phB Exp[hN Log[SetPrecision[sg L, wp + 10]]]];
   Do[Module[{pan = mesh[[q]], typ, a, b, ts, us, wts},
      {typ, a, b} = pan; ts = a + (b - a) xw[[1]];
      us = If[typ === "line", ts, rDet Exp[I ts]];
      wts = If[typ === "line", (b - a) xw[[2]], (b - a) xw[[2]] I us];
      tot += (vAt /@ us) . wts], {q, Length[mesh]}];
   <|"value" -> tot, "maxIt" -> maxIt, "allConverged" -> allCvg, "minPrecCoef" -> minPrecA, "maxRelLB" -> maxRel,
     "minMargin" -> If[argMin === {}, minMarg, marginAtP[argMin[[1]], argMin[[2]], 40]], "minMarginMachine" -> minMarg, "uMinMargin" -> uMin,
     "maxNearRootDev" -> maxNear, "maxDeflRem" -> maxDefl, "nodes" -> nNodes|>];
