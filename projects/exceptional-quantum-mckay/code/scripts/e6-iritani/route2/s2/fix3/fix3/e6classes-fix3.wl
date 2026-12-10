(* ::Package:: *)
(* e6classes-fix3.wl -- agent fix3's COPY of route2/s2/classes/e6classes.wl with ONE change (27 Sep 2026):
   with "Level" -> k (k != k0) and "Bends" -> Automatic, E6CPath and E6CTautString now use the canonical bend list SHIFTED BY (k - k0)/2 LIFTS
   (every obstacle j:n -> j:(n + (k - k0)/2)), i.e. the level-k class as defined below (the canonical class translated by i pi (k - k0) in ell).
   The original shifted only the start (nStart) and the far end (kFar), not the bends, so E6CPath[label, t, "Level" -> k] was a path in ANOTHER
   homotopy class (for label 2 at level 3: winding +-1 around 1:0, 3:1, 4:1, 4:4, 5:1, 6:1 against the correct class).  A "Level" with the wrong
   parity now returns <|ok -> False|> instead of failing inside.  An explicit "Bends" list is used as given (no shift), as before.
   Everything else is byte-for-byte the original.
   e6classes.wl -- Route 2, stage 2, agent classes: the canonical thimble class of each of the seven critical values at any t in [5/4, 20],
   built from its bend list and the positions of the obstacles at t (no sequential evolution at use time).

   CONVENTIONS (those of stage 1, route2/thimble/e6thimble.wl and route2/even/even-lib.wl):
   - labels / critical-value indices j = 1..7: {"2", "2''", "2'", "1", "1'", "1''", "3"} (the order of track5.m and route2-track.m);
     the -2 cluster 2, 2'', 2' (levels k0 = 1), the +2 cluster 1, 1', 1'', 3 (level k0 = 0).
   - ell = log Lambda.  The continued logs ell_j(t) start at t0 = 1/1000 from the PRINCIPAL log of Lambda_j(t0) and are continued along the
     tracked values: track5.m (607 steps, t0 .. 3/2) and route2-track.m (its samples with t > 3/2; values identical at 3/2).
   - obstacle j:n = ell_j(t) + 2 pi i n.  Every label uses the same lift labels (unlike stage 1, where the thimble's own value was relabelled).
   - the canonical thimble of label b is the LEVEL-k0 one: it starts at ell_b = ell_jo + 2 pi i nb with nb = the lift of i pi k0 + log((-1)^k0 Lambda(t0))
     (nb = 0 for 2, 1, 1', 1'', 3 and nb = 1 for 2'', 2'), and ends at the far end ef = max(log 50 + max_j Re ell_j, Re ell_b + 1) + i pi k0.
     At t0 the string is straight.  Its class at t is a taut string eb -> bend obstacles -> ef, bends = {{"j:n", side}..}, side = +1 when the
     obstacle lies to the LEFT of the directed string (the rules of E6TTautStep).  A level-k thimble is the canonical one shifted by i pi (k - k0)
     in ell: the same Lambda-path and fibre, so T^(k) = q^(k-k0) T (q = e^{i pi h}) up to the root-sign convention.
   - the critical point: track5's wall root a_j, m_j (a . x' = 2 pi i m) and track5's continuous lift x'_j(t); for t > 3/2 route2-track's lift is
     mapped to track5's by a fixed Weyl element (found once, by search over W(E6), at t = 3/2) -- the lifts are continuous in t, so the map is constant.
   - the branch q of the family at the critical point (a . (x' - xb) = q w + .., Lambda = Lb + w^2 E, E the direction of the first path edge):
     q = principal sqrt(E/c2) at t0 (the definition).  At any t the path is integrated with the principal root and the result is normalised by the
     tail coefficient A = lim a . dX'/d ell at infinity (E6CCanonicalT): the other half of the family is s_a of this one and gives exactly -T and -A,
     and A is a discrete invariant of the continuously carried (class, branch), so A = +A0 (E6CTailA0: 1/3 for 2, 2', 2''; 1/6 for 1, 1', 1''; 1/2
     for 3) selects the continued branch without any sequential computation.  (Checked: the stage-1 thimbles, whose q was continued step by step,
     agree with this choice at every common t.)
   - the canonical bend lists (data/e6classes-data.m, key canon; the same on all of [5/4, 20], certified by c-late.wls / c-validate.wls):
       2  : start 1:0, {4:3 +, 5:0 -, 4:2 +, 5:-1 -, 4:1 +, 5:-1 +}          2'' : start 2:1, {1:0 -, 4:3 +, 5:0 -, 4:2 +, 5:-1 -, 4:1 +, 5:-1 +}
       2' : start 3:1, {1:0 -, 4:3 +, 5:0 -, 4:2 +, 5:-1 -, 4:1 +, 5:-1 +}  1   : start 4:0, {5:-2 +}
       1' : start 5:0, {4:2 +, 5:-1 -, 4:1 +}                               1'' : start 6:0, {1:-1 -, 4:2 +, 5:-1 -, 4:1 +}
       3  : start 7:0, {1:-1 -, 4:2 +, 5:-1 -, 4:1 +}
     (5:-1 occurs twice in the strings of 2, 2', 2'': a hairpin 5:-1 -> 4:1 -> 5:-1 with turn exactly pi; E6CPolyline treats repeated obstacles.)
   - precision: the thimbles were validated at 60 digits up to t = 15/4 (E6CPrecOf = 50 + 10 ceil(t) is the conservative default of the tracking).

   API: E6CInit[] (after Get of this file; it loads e6thimble.wl itself), E6CLabels, E6CInfo[label], E6CPrecOf[t], E6CEllInterp[t], E6CXInterp[t, p],
   E6CPolish[t, p], E6CObsIds[spec, nR], E6CObsPos[ells, ids], E6CStringSpec[label, level], E6CFarEnd[ells, eb, kFar], E6CTautVerts[spec, bends, ells],
   E6CTautStep, E6CEvolve, E6CEvolveAdaptive, E6CPolyline, E6CWinding, E6CSegDist, E6CClearance, E6CBendsAt[label, t], E6CTautString[label, t, opts],
   E6CPath[label, t, opts], E6CTailA0, E6CCanonicalT[label, r].
   USE:  Global`pkgGet[".../e6classes.wl"]; E6CInit[];  path = E6CPath["1''", 3, "Prec" -> 60];  (check path["ok"])
         r = E6TThimble[path["cd"], path["spec"], "EllPath" -> path["verts"], "w1" -> path["w1"], "Tol" -> 10^-22, "M" -> 24];
         T = E6CCanonicalT["1''", r]["T"];   then  Pi_k = sum_b R_kb T_b  with R in the report (c-check.wls). *)

If[! MemberQ[$Packages, "E6Thimble`"],
  Global`pkgGet[Global`pkgSP <> "/route2/thimble/e6thimble.wl"]];

BeginPackage["E6Classes`", {"E6Thimble`"}];

E6CInit::usage = "E6CInit[] loads the tracking data, builds the merged table of critical values and wall points on [1/1000, 20] and the continued logs, and reads data/e6classes-data.m if present. Returns E6CData.";
E6CData::usage = "E6CData: the association set by E6CInit[].";
E6CLabels::usage = "E6CLabels = {\"2\", \"2''\", \"2'\", \"1\", \"1'\", \"1''\", \"3\"} (index j = critical value of track5 / route2-track).";
E6CInfo::usage = "E6CInfo[label] = <|jo, k0, nb, a, m|>.";
E6CPrecOf::usage = "E6CPrecOf[t] = 50 + 10 Ceiling[t] (the working precision of the tracking agent).";
E6CEllInterp::usage = "E6CEllInterp[t] = the seven continued logs ell_j(t) (machine precision) by cubic interpolation of the merged table.";
E6CXInterp::usage = "E6CXInterp[t, p] = the seven wall points (track5 lift) at t by linear interpolation between the bracketing table entries, at precision p (a Newton predictor).";
E6CPolish::usage = "E6CPolish[t, p] = <|L, x, ell (exact continued logs: log of the polished value + the lift nearest to the interpolation), dev (|ell - interpolated|), ok|>: the wall Newton of E6Thimble for all seven critical points at t (exact rational t).";
E6CStringSpec::usage = "E6CStringSpec[label, level] = <|label, jo, nStart, kFar|> (level Automatic = k0).";
E6CObsIds::usage = "E6CObsIds[spec, nR] = the obstacle ids {j, n} (j = 1..7, n in nR) without the start {jo, nStart}.";
E6CObsPos::usage = "E6CObsPos[ells, ids] = the positions ell_j + 2 pi i n.";
E6CFarEnd::usage = "E6CFarEnd[ells, eb, kFar] = max(log 50 + max Re ell_j, Re eb + 1) + i pi kFar.";
E6CTautVerts::usage = "E6CTautVerts[spec, bends, ells] = {eb, bend positions.., ef} (machine).";
E6CTautStep::usage = "E6CTautStep[bends, ids, pO, pN, ebO, ebN, efO, efN] = {bends, events}: the vectorised taut-string step (the rules of E6TTautStep).";
E6CEvolve::usage = "E6CEvolve[spec, bends0, tGrid, opts] evolves the taut string along tGrid (positions from E6CEllInterp); options \"NR\", \"Record\" (times at which the bend list is stored), \"Clearance\" (True: the per-step clearance certificate). Returns <|events, bendsAt, final, cert|>.";
E6CEvolveAdaptive::usage = "E6CEvolveAdaptive[spec, bends0, ta, tb, opts]: the evolution with adaptive steps and the clearance certificate (every step moves obstacles and string by at most Frac times the clearance). Returns <|events, bendsAt (keys: machine times), final, steps, uncertified, minMargin, marginAt, minClear, clearAt, minTurn, turnAt|>.";
E6CSegDist::usage = "E6CSegDist[o, A, B] = distance from the points o (list) to the segment [A, B].";
E6CClearance::usage = "E6CClearance[spec, bends, ells, nR] = <|min -> min distance of an obstacle to a string edge that does not end at it, arg -> which, turns -> the turn of each bend times its side (negative = not taut)|>.";
E6CPolyline::usage = "E6CPolyline[spec, bends, ells, dMax, nR] = <|verts, delta, taut, dObs|>: the integration polyline in the class of the taut string (each bend passed at distance delta on its side).";
E6CWinding::usage = "E6CWinding[loop, o] = the winding number of the closed polygon loop around o.";
E6CBendsAt::usage = "E6CBendsAt[label, t] = the canonical bend list of the label at t >= 5/4 (from data/e6classes-data.m).";
E6CPath::usage = "E6CPath[label, t, opts] = <|spec (for E6TThimble, mode crit), verts, w1, checks ..|>: the canonical thimble path of the label at t. Options \"Bends\" (Automatic = E6CBendsAt, shifted by (k - k0)/2 lifts at \"Level\" k [fix3]), \"Level\" (Automatic = k0), \"Prec\" (Automatic = E6CPrecOf), \"QRef\" (Automatic = the stored table if any, else principal; \"principal\"), \"NR\", \"dMax\", \"h\".  Integrate with E6TThimble[path[\"cd\"], path[\"spec\"], \"EllPath\" -> path[\"verts\"], \"w1\" -> path[\"w1\"], ..] and normalise with E6CCanonicalT.";
E6CTailA0::usage = "E6CTailA0 = <|label -> A0|>: the tail coefficient a . dX'/d ell at infinity of the canonical thimble (its value at t0 = 1/1000 on the principal branch).";
E6CCanonicalT::usage = "E6CCanonicalT[label, r] (r an E6TThimble result) = <|T -> the canonical thimble value (r[T] or -r[T], chosen by the tail coefficient A = +A0), sign|>.";
E6CTautString::usage = "E6CTautString[label, t, opts] = <|bends, ells, taut (the taut string: eb, the bend obstacles, the far end), polyline (E6CPolyline), clearance|> at any t in [5/4, 20] from the canonical bend list and the obstacle positions at t (interpolated continued logs; \"Polish\" -> True: wall-Newton polished).";

Begin["`Private`"];

$scr = Global`pkgSP;
$dir = $scr <> "/route2/s2/classes";
$dataFile = $dir <> "/data/e6classes-data.m"; $qFile = $dir <> "/data/e6classes-qtable.m";
E6CLabels = {"2", "2''", "2'", "1", "1'", "1''", "3"};
SetAttributes[withP, HoldRest];
withP[p_, body_] := Block[{$MinPrecision = p, $MaxPrecision = p}, body];
E6CPrecOf[t_] := 50 + 10 Ceiling[t];
mach[x_] := SetPrecision[x, MachinePrecision];
idStr[{j_, n_}] := ToString[j] <> ":" <> ToString[n];
strId[s_String] := ToExpression[StringSplit[s, ":"]];

(* ------------------------------ the Weyl group (x-coordinates) and the lift maps ------------------------------ *)
weylX[cart_] := Module[{gens = Table[IdentityMatrix[6] - Transpose[{cart[[All, i]]}] . {UnitVector[6, i]}, {i, 6}], seen, frontier, new, it = 0},
   seen = {IdentityMatrix[6]}; frontier = seen;
   While[frontier =!= {} && it < 80, it++;
    new = Complement[Union[Flatten[Table[g . f, {f, frontier}, {g, gens}], 1]], seen]; seen = Union[seen, new]; frontier = new];
   seen];
(* the matrix M (in W) and the integer vector n with M . xR + 2 pi i Cart . n = x5; identity preferred *)
liftMap[x5_, xR_, cart_, W_] := Module[{x5n = N[x5, 30], xRn = N[xR, 30], img, dif, good},
   If[Max[Abs[x5n - xRn]] < 10^-20, Return[{IdentityMatrix[6], {0, 0, 0, 0, 0, 0}}]];
   img = W . xRn;
   dif = Map[Inverse[cart] . (x5n - #)/(2 Pi I) &, img];
   good = Flatten[Position[Map[Max[Abs[# - Round[Re[#]]]] &, dif], _?(# < 10^-20 &)]];
   If[good === {}, Return[$Failed]];
   good = SortBy[good, Total[Abs[Round[Re[dif[[#]]]]]] &];
   {W[[good[[1]]]], Round[Re[dif[[good[[1]]]]]]}];

(* ------------------------------ initialisation: the merged table ------------------------------ *)
E6CInit[] := Module[{tk, tr, s5, sR, cart, W, maps, mapsKey, T, L, X, ellC, dI, a, m, dd, L0, nb, info, cdat, TR, k32, r32},
   If[! AssociationQ[E6Thimble`E6TData], E6TInit[]];
   cart = E6Thimble`E6TData["Cart"];
   tk = Global`pkgGet[$scr <> "/route2/thimble/data/track5.m"];
   tr = Association[Global`pkgGet[$scr <> "/route2/track/route2-track.m"]];
   cdat = Join[If[FileExistsQ[$dataFile], Global`pkgGet[$dataFile], <||>], If[FileExistsQ[$qFile], <|"qTable" -> Global`pkgGet[$qFile]|>, <||>]];
   dd = tk["dd"]; a = tk["crits"][[All, "a"]]; m = tk["crits"][[All, "m"]];
   s5 = tk["steps"];                                                    (* {t, {x'_j}, {Lambda_j}} *)
   sR = Select[tr["samples"], #[[1]] > 3/2 &];                          (* {t, {u_a}, {x'_a}, maxIts} *)
   k32 = SelectFirst[s5, #[[1]] == 3/2 &]; r32 = SelectFirst[tr["samples"], #[[1]] == 3/2 &];
   (* the lift maps route2-track -> track5 (fixed Weyl elements), found at t = 3/2 *)
   maps = Lookup[cdat, "liftMaps", None];
   If[maps === None,
    W = weylX[cart];
    maps = Table[liftMap[k32[[2, j]], r32[[3, j]], cart, W], {j, 7}]];
   X = Join[N[s5[[All, 2]], 40], Table[Table[maps[[j, 1]] . s[[3, j]] + 2 Pi I cart . maps[[j, 2]], {j, 7}], {s, sR}]];
   T = Join[s5[[All, 1]], sR[[All, 1]]];
   L = Join[N[s5[[All, 3]], 40], N[sR[[All, 2]], 40]];
   (* continued logs from the principal ones at t0 *)
   dI = Max[Abs[Im[Log[Rest[L]/Most[L]]]]];
   ellC = FoldList[#1 + Log[#2[[2]]/#2[[1]]] &, Log[L[[1]]], Transpose[{Most[L], Rest[L]}]];
   TR = N[T];
   L0 = L[[1]];
   nb = Table[With[{k0 = If[j <= 3, 1, 0]}, Round[(Im[I Pi k0 + Log[(-1)^k0 L0[[j]]]] - Im[Log[L0[[j]]]])/(2 Pi)]], {j, 7}];
   info = Association[Table[E6CLabels[[j]] -> <|"jo" -> j, "k0" -> If[j <= 3, 1, 0], "nb" -> nb[[j]], "a" -> a[[j]], "m" -> m[[j]]|>, {j, 7}]];
   E6CData = <|"T" -> T, "TR" -> TR, "L" -> L, "X" -> X, "ellC" -> ellC, "maxStepArg" -> dI, "dd" -> dd, "a" -> a, "m" -> m, "info" -> info,
     "liftMaps" -> maps, "junction" -> <|"dL" -> Max[Abs[k32[[3]]/r32[[2]] - 1]], "dX" -> Max[Table[Max[Abs[maps[[j, 1]] . r32[[3, j]] + 2 Pi I cart . maps[[j, 2]] - k32[[2, j]]]], {j, 7}]],
       "wall" -> Max[Table[Abs[a[[j]] . X[[i, j]] - 2 Pi I m[[j]]], {i, Length[s5] + 1, Length[X], 25}, {j, 7}]]|>,
     "ellRe" -> Table[Interpolation[Transpose[{TR, Re[mach[ellC[[All, j]]]]}], InterpolationOrder -> 3], {j, 7}],
     "ellIm" -> Table[Interpolation[Transpose[{TR, Im[mach[ellC[[All, j]]]]}], InterpolationOrder -> 3], {j, 7}],
     "cdat" -> cdat|>;
   E6CData];

E6CInfo[label_] := E6CData["info"][label];
E6CEllInterp[t_?NumericQ] := Table[E6CData["ellRe"][[j]][N[t]] + I E6CData["ellIm"][[j]][N[t]], {j, 7}];
E6CXInterp[t_, p_] := Module[{T = E6CData["T"], i, s},
   i = Max[1, Min[Length[T] - 1, LengthWhile[T, # <= t &]]];
   s = (t - T[[i]])/(T[[i + 1]] - T[[i]]);
   SetPrecision[E6CData["X"][[i]] + s (E6CData["X"][[i + 1]] - E6CData["X"][[i]]), p]];

E6CPolish[t0_, p0_: Automatic] := Module[{t = If[ExactNumberQ[t0], t0, Rationalize[t0, 0]], p, cd, x0, res, L, x, ellI, ells, dev, ok},
   p = If[p0 === Automatic, E6CPrecOf[t], p0];
   cd = E6TCurveData[t, E6CData["dd"], p];
   x0 = E6CXInterp[t, p];
   res = Table[E6TWall[cd, E6CData["a"][[j]], E6CData["m"][[j]], x0[[j]]], {j, 7}];
   ok = AllTrue[res, TrueQ[#["ok"]] &];
   If[! ok, Return[<|"ok" -> False, "fail" -> res[[All, "fail"]], "t" -> t|>]];
   L = res[[All, "Lb"]]; x = res[[All, "x"]];
   ellI = E6CEllInterp[t];
   Module[{lg = withP[p, Log /@ L], nn},
    nn = Table[Round[(Im[ellI[[j]]] - Im[SetPrecision[lg[[j]], MachinePrecision]])/(2 Pi)], {j, 7}];
    ells = withP[p, lg + 2 Pi I nn]];
   dev = Max[Abs[SetPrecision[ells, MachinePrecision] - ellI]];
   <|"ok" -> True, "t" -> t, "prec" -> p, "cd" -> cd, "L" -> L, "x" -> x, "ell" -> ells, "dev" -> dev, "its" -> res[[All, "it"]],
     "xDev" -> Max[Table[Max[Abs[x[[j]] - x0[[j]]]], {j, 7}]]|>];

(* ------------------------------ strings and obstacles ------------------------------ *)
E6CStringSpec[label_, level_: Automatic] := Module[{inf = E6CInfo[label], k},
   k = If[level === Automatic, inf["k0"], level];
   If[OddQ[k - inf["k0"]], Return[$Failed]];
   <|"label" -> label, "jo" -> inf["jo"], "nStart" -> inf["nb"] + (k - inf["k0"])/2, "kFar" -> k, "level" -> k|>];
E6CObsIds[spec_, nR_: Range[-8, 11]] := DeleteCases[Flatten[Table[{j, n}, {j, 7}, {n, nR}], 1], {spec["jo"], spec["nStart"]}];
E6CObsPos[ells_, ids_] := ells[[ids[[All, 1]]]] + 2. Pi I ids[[All, 2]];
E6CFarEnd[ells_, eb_, kFar_] := Max[Log[50.] + Max[Re[mach[ells]]], Re[mach[eb]] + 1] + I Pi kFar;
ebOf[spec_, ells_] := ells[[spec["jo"]]] + 2 Pi I spec["nStart"];
E6CTautVerts[spec_, bends_, ells_] := Module[{e = mach[ells], eb},
   eb = ebOf[spec, e];
   Join[{eb}, If[bends === {}, {}, (e[[#[[1]]]] + 2. Pi I #[[2]]) & /@ (strId /@ bends[[All, 1]])], {E6CFarEnd[e, eb, spec["kFar"]]}]];

cross2[u_, v_] := Im[Conjugate[u] v];
E6CSegDist[o_, A_, B_] := Module[{d = B - A, lam}, lam = Clip[Re[Conjugate[d] (o - A)]/Abs[d]^2, {0, 1}]; Abs[A + lam d - o]];

(* the vectorised taut step: obstacles crossing an edge become bends on the side they came from; bends whose turn changes sign are released *)
E6CTautStep[bends0_, ids_, pO_, pN_, ebO_, ebN_, efO_, efN_] := Module[{bends = bends0, nb = Length[bends0], bIdx, vO, vN, ins = {}, events = {}, changed, v, idS, idx},
   idS = idStr /@ ids; idx = AssociationThread[idS -> Range[Length[ids]]];
   bIdx = If[nb == 0, {}, idx /@ bends[[All, 1]]];
   vO = Join[{ebO}, pO[[bIdx]], {efO}]; vN = Join[{ebN}, pN[[bIdx]], {efN}];
   Do[Module[{A0 = vO[[e]], B0 = vO[[e + 1]], A1 = vN[[e]], B1 = vN[[e + 1]], c0, c1, mask, cand, excl},
      c0 = Im[Conjugate[B0 - A0] (pO - A0)]; c1 = Im[Conjugate[B1 - A1] (pN - A1)];
      mask = Unitize[Sign[c0]] Unitize[Sign[c0] - Sign[c1]];
      cand = Flatten[Position[mask, 1]];
      excl = Join[If[e > 1, {bIdx[[e - 1]]}, {}], If[e <= nb, {bIdx[[e]]}, {}]];
      cand = Complement[cand, excl];
      Do[Module[{tau = c0[[o]]/(c0[[o]] - c1[[o]]), A, B, oo, lam},
        A = A0 + tau (A1 - A0); B = B0 + tau (B1 - B0); oo = pO[[o]] + tau (pN[[o]] - pO[[o]]);
        lam = Re[Conjugate[B - A] (oo - A)]/Abs[B - A]^2;
        If[0 < lam < 1, AppendTo[ins, {e, lam, idS[[o]], Sign[c0[[o]]]}]]], {o, cand}]], {e, nb + 1}];
   ins = SortBy[ins, {-#[[1]], -#[[2]]} &];
   Do[bends = Insert[bends, {in[[3]], in[[4]]}, in[[1]]]; AppendTo[events, {"insert", in[[3]], in[[4]]}], {in, ins}];
   changed = True;
   While[changed, changed = False;
    v = Join[{ebN}, If[bends === {}, {}, pN[[idx /@ bends[[All, 1]]]]], {efN}];
    Do[With[{turn = cross2[v[[k + 1]] - v[[k]], v[[k + 2]] - v[[k + 1]]]},
      If[Sign[turn] == -bends[[k, 2]], AppendTo[events, {"release", bends[[k, 1]], bends[[k, 2]]}]; bends = Delete[bends, k]; changed = True; Break[]]],
     {k, Length[bends]}]];
   {bends, events}];

(* clearance of a taut string: every obstacle against every edge that does not end at it; turns at the bends times their side *)
E6CClearance[spec_, bends_, ells_, nR_: Range[-8, 11]] := Module[{ids = E6CObsIds[spec, nR], p, idS, idx, bIdx, v, nb = Length[bends], best = {Infinity, None}, turns},
   p = E6CObsPos[mach[ells], ids]; idS = idStr /@ ids; idx = AssociationThread[idS -> Range[Length[ids]]];
   bIdx = If[nb == 0, {}, idx /@ bends[[All, 1]]];
   v = E6CTautVerts[spec, bends, ells];
   Do[Module[{excl = Join[If[e > 1, {bIdx[[e - 1]]}, {}], If[e <= nb, {bIdx[[e]]}, {}]], d, keep},
      keep = Complement[Range[Length[ids]], excl];
      d = E6CSegDist[p[[keep]], v[[e]], v[[e + 1]]];
      If[Min[d] < best[[1]], best = {Min[d], {idS[[keep[[First[Ordering[d, 1]]]]]], e}}]], {e, nb + 1}];
   (* a hairpin (the string returns along the same edge, e.g. 5:-1 -> 4:1 -> 5:-1 in the strings of 2, 2', 2'') has turn exactly +-pi: its cross product
      is exactly 0 (no release), and the floating-point quotient may come out as -1 - 0. I; it is reported as +pi *)
   turns = Table[With[{z = (v[[k + 2]] - v[[k + 1]])/(v[[k + 1]] - v[[k]])}, If[Re[z] < 0 && Abs[Im[z]] <= 10^-12 Abs[z], N[Pi], bends[[k, 2]] Arg[z]]], {k, nb}];
   <|"min" -> best[[1]], "arg" -> best[[2]], "turns" -> turns, "minTurn" -> If[nb == 0, Infinity, Min[turns]]|>];

(* the evolution along a grid of times; positions by interpolation; optional clearance certificate:
   in every step the largest displacement of an obstacle plus the largest displacement of a string vertex must stay below the clearance at the step's
   start, so that no obstacle can cross the string inside the step *)
Options[E6CEvolve] = {"NR" -> Range[-8, 11], "Record" -> {}, "Clearance" -> False, "EllFun" -> Automatic};
E6CEvolve[spec_, bends0_, tGrid_, OptionsPattern[]] := Module[{ids = E6CObsIds[spec, OptionValue["NR"]], ellF, bends = bends0, events = {}, rec = <||>, ells, pO, pN, ebO, ebN, efO, efN,
    res, cert = <|"minMargin" -> Infinity, "minClear" -> Infinity, "at" -> None, "minTurn" -> Infinity, "turnAt" -> None|>, recT = OptionValue["Record"], clO},
   ellF = If[OptionValue["EllFun"] === Automatic, E6CEllInterp, OptionValue["EllFun"]];
   ells = ellF[tGrid[[1]]]; pO = E6CObsPos[ells, ids]; ebO = ebOf[spec, ells]; efO = E6CFarEnd[ells, ebO, spec["kFar"]];
   If[MemberQ[recT, tGrid[[1]]], rec[tGrid[[1]]] = bends];
   If[TrueQ[OptionValue["Clearance"]], clO = E6CClearance[spec, bends, ells, OptionValue["NR"]]];
   Do[
    ells = ellF[tGrid[[i]]]; pN = E6CObsPos[ells, ids]; ebN = ebOf[spec, ells]; efN = E6CFarEnd[ells, ebN, spec["kFar"]];
    res = E6CTautStep[bends, ids, pO, pN, ebO, ebN, efO, efN];
    If[TrueQ[OptionValue["Clearance"]],
     Module[{vO = E6CTautVerts[spec, bends, ellF[tGrid[[i - 1]]]], vN = E6CTautVerts[spec, bends, ells], mot, clN},
      mot = Max[Abs[pN - pO]] + Max[Abs[vN - vO]];
      If[clO["min"] - mot < cert["minMargin"], cert["minMargin"] = clO["min"] - mot; cert["at"] = {tGrid[[i - 1]], clO["arg"], clO["min"], mot}];
      clN = E6CClearance[spec, res[[1]], ells, OptionValue["NR"]];
      If[clN["min"] < cert["minClear"], cert["minClear"] = clN["min"]; cert["clearAt"] = {tGrid[[i]], clN["arg"]}];
      If[clN["minTurn"] < cert["minTurn"], cert["minTurn"] = clN["minTurn"]; cert["turnAt"] = tGrid[[i]]];
      clO = clN]];
    If[res[[2]] =!= {}, Do[AppendTo[events, {tGrid[[i]], ev}], {ev, res[[2]]}]];
    bends = res[[1]]; pO = pN; ebO = ebN; efO = efN;
    If[MemberQ[recT, tGrid[[i]]], rec[tGrid[[i]]] = bends], {i, 2, Length[tGrid]}];
   <|"events" -> events, "bendsAt" -> rec, "final" -> bends, "cert" -> cert|>];

(* the ADAPTIVE evolution from ta to tb.  Certificate per step: for every obstacle o and every string edge [A, B] that does not end at o, with d the
   distance of o to the edge at the step's start and lam the foot of the perpendicular, the relative motion
       m = |Delta o - ((1 - lam) Delta A + lam Delta B)| + |Delta B - Delta A| d/|B - A|
   must be at most Frac d (to first order the distance cannot drop to 0 inside the step, so no obstacle crosses the string unseen); a step is halved
   until this holds or dt = dtMin (then it is counted as uncertified).  The relative form matters: obstacles that travel together with a bend
   (1 and 3 coalesce like 4 e^{-t/2}) keep a tiny distance but hardly move relative to it.  Mandatory stops at the record times. *)
idxOf[ids_, bl_] := Module[{a = AssociationThread[(idStr /@ ids) -> Range[Length[ids]]]}, a /@ bl];
pairRatio[vO_, vN_, pO_, pN_, bIdx_] := Module[{nb = Length[bIdx], worst = 0., marg = Infinity, where = None, dmin = Infinity},
   Do[Module[{A = vO[[e]], B = vO[[e + 1]], dA = vN[[e]] - vO[[e]], dB = vN[[e + 1]] - vO[[e + 1]], excl, keep, o, dO, dv, L, lam, d, mp, r},
      excl = Join[If[e > 1, {bIdx[[e - 1]]}, {}], If[e <= nb, {bIdx[[e]]}, {}]];
      keep = Complement[Range[Length[pO]], excl];
      o = pO[[keep]]; dO = pN[[keep]] - o; dv = B - A; L = Abs[dv];
      lam = Clip[Re[Conjugate[dv] (o - A)]/L^2, {0., 1.}];
      d = Abs[o - (A + lam dv)];
      mp = Abs[dO - ((1 - lam) dA + lam dB)] + Abs[dB - dA] d/L;
      r = Max[mp/d];
      If[r > worst, worst = r; where = {e, keep[[First[Ordering[mp/d, -1]]]]}];
      marg = Min[marg, Min[d - mp]]; dmin = Min[dmin, Min[d]]], {e, nb + 1}];
   {worst, marg, where, dmin}];
Options[E6CEvolveAdaptive] = {"NR" -> Range[-8, 11], "Record" -> {}, "dtMax" -> 1/200, "dtMin" -> 10^-7, "MaxSteps" -> 400000, "EllFun" -> Automatic, "Frac" -> 1/2};
E6CEvolveAdaptive[spec_, bends0_, ta_, tb_, OptionsPattern[]] := Module[{ids = E6CObsIds[spec, OptionValue["NR"]], ellF, bends = bends0, events = {}, rec = <||>, t = N[ta],
    ells, ellsN, pO, pN, ebO, ebN, efO, efN, res, cl, clN, dt, tn, mot, vO, vN, stops, nSteps = 0, nUncert = 0, nHalve = 0, minMargin = Infinity, marginAt = None,
    minClear = Infinity, clearAt = None, minTurn = Infinity, turnAt = None, ok = True, fail = "", dtMax = N[OptionValue["dtMax"]], dtMin = N[OptionValue["dtMin"]], frac = N[OptionValue["Frac"]]},
   ellF = If[OptionValue["EllFun"] === Automatic, E6CEllInterp, OptionValue["EllFun"]];
   stops = Sort[Select[N[OptionValue["Record"]], ta < # <= tb &]];
   ells = ellF[t]; pO = E6CObsPos[ells, ids]; ebO = ebOf[spec, ells]; efO = E6CFarEnd[ells, ebO, spec["kFar"]];
   cl = E6CClearance[spec, bends, ells, OptionValue["NR"]];
   If[MemberQ[N[OptionValue["Record"]], t], rec[t] = bends];
   dt = dtMax;
   While[t < N[tb] && ok,
    dt = Min[dt, N[tb] - t, If[stops === {}, Infinity, First[stops] - t]];
    While[True,
     tn = t + dt; ellsN = ellF[tn]; pN = E6CObsPos[ellsN, ids]; ebN = ebOf[spec, ellsN]; efN = E6CFarEnd[ellsN, ebN, spec["kFar"]];
     vO = E6CTautVerts[spec, bends, ells]; vN = E6CTautVerts[spec, bends, ellsN];
     mot = pairRatio[vO, vN, pO, pN, If[bends === {}, {}, idxOf[ids, bends[[All, 1]]]]];
     If[mot[[1]] <= frac || dt <= dtMin, Break[]];
     dt = Max[dt/2, dtMin]; nHalve++];
    If[mot[[1]] > frac, nUncert++];
    If[mot[[2]] < minMargin, minMargin = mot[[2]]; marginAt = {t, mot[[3]], mot[[4]], mot[[1]]}];
    res = E6CTautStep[bends, ids, pO, pN, ebO, ebN, efO, efN];
    If[res[[2]] =!= {}, Do[AppendTo[events, {tn, ev}], {ev, res[[2]]}]];
    bends = res[[1]]; t = tn; ells = ellsN; pO = pN; ebO = ebN; efO = efN;
    clN = E6CClearance[spec, bends, ells, OptionValue["NR"]];
    If[clN["min"] < minClear, minClear = clN["min"]; clearAt = {t, clN["arg"]}];
    If[clN["minTurn"] < minTurn, minTurn = clN["minTurn"]; turnAt = t];
    cl = clN;
    If[stops =!= {} && Abs[t - First[stops]] < 10^-12, rec[First[stops]] = bends; stops = Rest[stops]];
    nSteps++; dt = Min[2 dt, dtMax];
    If[nSteps > OptionValue["MaxSteps"], ok = False; fail = "too many steps"]];
   <|"ok" -> ok, "fail" -> fail, "events" -> events, "bendsAt" -> rec, "final" -> bends, "steps" -> nSteps, "uncertified" -> nUncert, "halvings" -> nHalve,
     "minMargin" -> minMargin, "marginAt" -> marginAt, "minClear" -> minClear, "clearAt" -> clearAt, "minTurn" -> minTurn, "turnAt" -> turnAt|>];

(* the integration polyline (the construction of E6TTautPolyline; delta also keeps a quarter of the distance of a bend obstacle to the edges that
   do not end at it) *)
E6CPolyline[spec_, bends_, ells_, dMax_: 1/10, nR_: Range[-8, 11]] := Module[{ids = E6CObsIds[spec, nR], p, idS, idx, bIdx, v, nb = Length[bends], others, dlt, dB, dO, dBE, pts = {}, eb, dObs},
   p = E6CObsPos[mach[ells], ids]; idS = idStr /@ ids; idx = AssociationThread[idS -> Range[Length[ids]]];
   bIdx = If[nb == 0, {}, idx /@ bends[[All, 1]]];
   v = E6CTautVerts[spec, bends, ells]; eb = v[[1]];
   others = Complement[Range[Length[ids]], bIdx];
   dB = If[nb == 0, Infinity, Min[Table[Min[Abs[Delete[p, bIdx[[k]]] - p[[bIdx[[k]]]]]], {k, nb}]]];
   dO = Min[Table[Min[E6CSegDist[p[[others]], v[[e]], v[[e + 1]]]], {e, nb + 1}]];
   (* a bend obstacle against the edges that do not end at IT (by obstacle, not by bend index: an obstacle can be a bend twice, e.g. 5:-1 in the
      strings of 2, 2', 2'', and the edge between its two visits ends at it) *)
   dBE = If[nb == 0, Infinity, Min[Table[Module[{endObs = Join[If[e > 1, {bIdx[[e - 1]]}, {}], If[e <= nb, {bIdx[[e]]}, {}]], ks},
        ks = Select[Range[nb], ! MemberQ[endObs, bIdx[[#]]] &];
        If[ks === {}, Infinity, Min[E6CSegDist[p[[bIdx[[ks]]]], v[[e]], v[[e + 1]]]]]], {e, nb + 1}]]];
   dlt = Min[dMax, dB/4, dO/4, dBE/4];
   Do[Module[{P = v[[k]], o = v[[k + 1]], Q = v[[k + 2]], s = bends[[k, 2]], din, dout, nrm, um},
      din = (o - P)/Abs[o - P]; dout = (Q - o)/Abs[Q - o]; nrm = -I s;
      um = nrm din + nrm dout; um = If[Abs[um] < 10^-6, din, um/Abs[um]];
      pts = Join[pts, {o + dlt nrm din, o + dlt um, o + dlt nrm dout}]], {k, nb}];
   dObs = Min[Abs[p - eb]];
   <|"verts" -> Append[pts, Last[v]], "delta" -> dlt, "taut" -> v, "dObs" -> dObs, "dB" -> dB, "dO" -> dO, "dBE" -> dBE|>];

E6CWinding[pts_, o_] := Round[Total[Table[Arg[(pts[[Mod[i, Length[pts]] + 1]] - o)/(pts[[i]] - o)], {i, Length[pts]}]]/(2 Pi)];

(* ------------------------------ the canonical bend lists and the path at t ------------------------------ *)
E6CBendsAt[label_, t_] := Module[{c = E6CData["cdat"], pieces},
   If[! KeyExistsQ[c, "canon"], Return[$Failed]];
   pieces = c["canon"][label]["pieces"];                                 (* {{tFrom, tTo, bends}..} *)
   SelectFirst[pieces, #[[1]] <= t <= #[[2]] &, {None, None, $Failed}][[3]]];

(* the branch: with a stored q table (optional) the nearest entry; otherwise the principal root of E/c2.  The canonical branch is FIXED AFTERWARDS by the
   tail: the other half of the family is the reflection s_a of this one, so it gives exactly -T and -A; the canonical T is the one whose tail coefficient
   A (a . dX'/d ell at infinity) equals E6CTailA0 (its value at t0 = 1/1000 on the principal branch, the definition of the branch there).  A is a discrete
   invariant of the continuously carried (class, branch), so this is the continuation in t without any sequential computation. *)
E6CTailA0 = <|"2" -> 1/3, "2''" -> 1/3, "2'" -> 1/3, "1" -> 1/6, "1'" -> 1/6, "1''" -> 1/6, "3" -> 1/2|>;
E6CCanonicalT[label_, r_Association] := Module[{A = r["tail"]["A"], A0 = E6CTailA0[label]},
   Which[A === A0, <|"T" -> r["T"], "sign" -> 1|>, A === -A0, <|"T" -> -r["T"], "sign" -> -1|>, True, <|"T" -> Indeterminate, "sign" -> 0, "A" -> A|>]];
qRefAt[label_, t_] := Module[{tab = Lookup[Lookup[E6CData["cdat"], "qTable", <||>], label, None], i},
   If[tab === None, Return[None]];
   i = First[Ordering[Abs[N[tab[[All, 1]]] - N[t]], 1]]; tab[[i]]];
(* FIX3: the bend list of the level-k string: the canonical (level-k0) list shifted by (k - k0)/2 = nStart - nb lifts; an explicit list is used as given *)
shiftBends[bends_, d_] := If[bends === $Failed || d == 0, bends, Map[{With[{jn = strId[#[[1]]]}, idStr[{jn[[1]], jn[[2]] + d}]], #[[2]]} &, bends]];
levelBends[label_, t_, spec_, bendsOpt_] := If[bendsOpt === Automatic, shiftBends[E6CBendsAt[label, t], spec["nStart"] - E6CInfo[label]["nb"]], bendsOpt];

(* the taut string at t, light version (machine precision, interpolated positions unless Polish -> True) *)
Options[E6CTautString] = {"Bends" -> Automatic, "Level" -> Automatic, "Polish" -> False, "NR" -> Range[-8, 11], "dMax" -> 1/10};
E6CTautString[label_, t0_, OptionsPattern[]] := Module[{t = If[ExactNumberQ[t0], t0, Rationalize[t0, 0]], spec, bends, ells, pol = None},
   spec = E6CStringSpec[label, OptionValue["Level"]];
   If[spec === $Failed, Return[<|"ok" -> False, "fail" -> "the level must have the parity of k0"|>]];
   bends = levelBends[label, t, spec, OptionValue["Bends"]];
   If[bends === $Failed, Return[<|"ok" -> False, "fail" -> "no canonical bend list at this t"|>]];
   If[TrueQ[OptionValue["Polish"]], pol = E6CPolish[t]; If[! TrueQ[pol["ok"]], Return[<|"ok" -> False, "fail" -> "polish"|>]]; ells = mach[pol["ell"]], ells = E6CEllInterp[t]];
   <|"ok" -> True, "t" -> t, "label" -> label, "level" -> spec["level"], "bends" -> bends, "ells" -> ells, "taut" -> E6CTautVerts[spec, bends, ells],
     "polyline" -> E6CPolyline[spec, bends, ells, OptionValue["dMax"], OptionValue["NR"]], "clearance" -> E6CClearance[spec, bends, ells, OptionValue["NR"]],
     "liftDev" -> If[pol === None, None, pol["dev"]]|>];

Options[E6CPath] = {"Bends" -> Automatic, "Level" -> Automatic, "Prec" -> Automatic, "QRef" -> Automatic, "NR" -> Range[-8, 11], "dMax" -> 1/10, "h" -> -1/50 - I, "Polish" -> None};
E6CPath[label_, t0_, OptionsPattern[]] := Module[{t = If[ExactNumberQ[t0], t0, Rationalize[t0, 0]], spec, inf = E6CInfo[label], bends, pol, p, ells, ellsN, jo, pl, eb, ebE, Lb, xb,
    cd, loc, d1, E, qc, q, qr, amb, w1, obsIds, obsP, wn, wLeg, pc, loopP, bIdx, checks = <||>, idS},
   p = If[OptionValue["Prec"] === Automatic, E6CPrecOf[t], OptionValue["Prec"]];
   spec = E6CStringSpec[label, OptionValue["Level"]];
   If[spec === $Failed, Return[<|"ok" -> False, "fail" -> "the level must have the parity of k0"|>]];
   jo = spec["jo"];
   bends = levelBends[label, t, spec, OptionValue["Bends"]];
   If[bends === $Failed, Return[<|"ok" -> False, "fail" -> "no canonical bend list at this t"|>]];
   pol = If[OptionValue["Polish"] === None, E6CPolish[t, p], OptionValue["Polish"]];
   If[! TrueQ[pol["ok"]], Return[<|"ok" -> False, "fail" -> "polish", "pol" -> pol|>]];
   ells = pol["ell"]; ellsN = SetPrecision[ells, MachinePrecision];
   pl = E6CPolyline[spec, bends, ellsN, OptionValue["dMax"], OptionValue["NR"]];
   Lb = pol["L"][[jo]]; xb = pol["x"][[jo]]; cd = pol["cd"];
   ebE = withP[p, ells[[jo]] + 2 Pi I spec["nStart"]];
   loc = E6TLocal[cd, inf["a"], xb];
   d1 = withP[p, SetPrecision[First[pl["verts"]], p] - ebE];
   E = withP[p, Lb d1/Abs[Lb d1]];
   qc = withP[p, Sqrt[E/loc["c2"]]];
   qr = Which[OptionValue["QRef"] === "principal", {t, N[qc/Abs[qc]]}, OptionValue["QRef"] === Automatic, qRefAt[label, t], True, {t, OptionValue["QRef"]}];
   If[qr === None, qr = {t, N[qc/Abs[qc]]}];
   q = If[Abs[N[qc/Abs[qc]] - qr[[2]]] <= Abs[N[-qc/Abs[qc]] - qr[[2]]], qc, -qc];
   amb = Abs[N[q/Abs[q]] - qr[[2]]];
   (* the homotopy checks: the w-leg (Lambda = Lb + s^2 E, s in [0, w1]) + the chord to the first vertex encloses no obstacle; the polyline and the taut
      string enclose no obstacle other than the bend obstacles *)
   w1 = Sqrt[Abs[N[Lb, 30]] Min[Abs[First[pl["verts"]] - mach[ebE]]/2, pl["dObs"]/4, 1/2, Sqrt[pl["delta"]]/2]];
   obsIds = E6CObsIds[spec, OptionValue["NR"]]; obsP = E6CObsPos[ellsN, obsIds]; idS = idStr /@ obsIds;
   wLeg = Module[{pts = Join[Table[N[ebE, 30] + Log[1 + (s w1)^2 N[E, 30]/N[Lb, 30]], {s, 0, 1, 1/400}], {SetPrecision[First[pl["verts"]], 30]}]},
     Max[Abs[Table[E6CWinding[pts, SetPrecision[o, 30]], {o, obsP}]]]];
   bIdx = If[bends === {}, {}, Flatten[Position[idS, #] & /@ bends[[All, 1]]]];
   loopP = Join[{mach[ebE]}, pl["verts"], Rest[Reverse[pl["taut"]]]];
   pc = Max[Append[Abs[Table[E6CWinding[loopP, obsP[[i]]], {i, Complement[Range[Length[obsP]], bIdx]}]], 0]];
   checks = <|"wLegWinding" -> wLeg, "polyWinding" -> pc, "qAmbiguity" -> amb, "qRefT" -> qr[[1]], "liftDev" -> pol["dev"], "delta" -> pl["delta"],
     "dObs" -> pl["dObs"], "wz" -> N[w1^2/Abs[Lb]], "clearance" -> E6CClearance[spec, bends, ellsN, OptionValue["NR"]]|>;
   <|"ok" -> (wLeg == 0 && pc == 0 && amb < 1/2), "t" -> t, "label" -> label, "level" -> spec["level"], "prec" -> p, "bends" -> bends,
     "spec" -> <|"Lb" -> Lb, "a" -> inf["a"], "phi" -> Arg[E], "ellb" -> ebE, "h" -> OptionValue["h"], "mode" -> "crit", "xb" -> xb, "q" -> q|>,
     "verts" -> SetPrecision[pl["verts"], p], "w1" -> SetPrecision[w1, p], "E" -> E, "c2" -> loc["c2"], "dL1" -> loc["dL1"], "cd" -> cd, "checks" -> checks,
     "taut" -> pl["taut"], "Rmax" -> Max[Abs[N[pol["L"]]]]|>];

End[];
EndPackage[];
