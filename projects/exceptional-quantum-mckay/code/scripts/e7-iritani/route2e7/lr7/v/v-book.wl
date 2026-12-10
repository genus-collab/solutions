(* v-book.wl -- agent v: an independent implementation of the E7 large-radius bookkeeping (tasks 3 and 4).
   Written from the definitions (def:E6Ichart/def:E6Ievents transferred, b's canonical chart of REPORT section 2, a2's local integrals),
   in a SLOT formulation that does not use b's transport tables:
     a corner p acts on m consecutive slots of one arm (simple roots beta_1..beta_{m-1} between consecutive slots); the model one-form of
     a root gamma is sum_s c_s dlog(slot s), c_s - c_{s+1} = <gamma, beta_s>, sum c_s = 0;
     the canonical chart gives a bottom label B(s) and a top label T(s) to each slot;
     an upward passage in the gap n has the value sum_s c_s P_n[B(s)] (units G_p kappa_p^h) and carries the slot s to
     pi_n(s) = T^{-1}(rho_n(B(s))), rho_n = a2's relabelling; the new root has c'_{pi_n(s)} = c_s (gamma' = gamma + sum_i D_i beta_i,
     D_i = partial sums of c' - c);
     a downward passage is the inverse; a C-turn adds -<gamma, alpha3> q^{2k} to c+ and maps gamma to s3 gamma.
   The skeleton (crossings, gaps, vertex types) is derived here from the bend lists and the critical values of a given time.
   Every rule can be altered through the association vAlt (for the non-vacuity attack of task 4).  Symbols: qq = q. *)

vBkCart = vCart;
vBkPair[a_, b_] := a . vBkCart . b;
vBkS[i_][g_] := g - vBkPair[g, UnitVector[7, i]] UnitVector[7, i];
vAlt = <||>;        (* alterations: keys below; empty = the rules as stated *)
alt[key_] := TrueQ[Lookup[vAlt, key, False]];

(* ---------------------------------------------------------------- corners (tracker index j -> corner) ---------------------------------------------------------------- *)
(* tracker order: 2 (p1), 4 (C-), 2' (E5&E6), 1 (C+), 1' (p6), 2'' (p7), 3' (E4&E5), 3 (E2&E1); the assignment is re-derived numerically in v-thim-run (arm kinds) *)
vBkCorner = <|
   1 -> <|"name" -> "p1", "type" -> "A2", "col" -> 2, "level" -> 105, "phase" -> -47/8, "imLS" -> 0, "beta" -> {UnitVector[7, 1], UnitVector[7, 2]}|>,
   2 -> <|"name" -> "C-", "type" -> "C", "level" -> 102, "phase" -> -67/12, "imLS" -> 0|>,
   3 -> <|"name" -> "E5&E6", "type" -> "A2", "col" -> 4, "level" -> 110, "phase" -> -47/8, "imLS" -> 0, "beta" -> {UnitVector[7, 5], UnitVector[7, 4]}|>,
   4 -> <|"name" -> "C+", "type" -> "C", "level" -> 102, "phase" -> -67/12, "imLS" -> 0|>,
   5 -> <|"name" -> "p6", "type" -> "A3", "col" -> 5, "level" -> 122, "phase" -> -6, "imLS" -> Pi, "beta" -> {UnitVector[7, 6], UnitVector[7, 5], UnitVector[7, 4]}|>,
   6 -> <|"name" -> "p7", "type" -> "A1", "col" -> 6, "level" -> 107, "phase" -> -17/3, "imLS" -> Pi, "beta" -> {UnitVector[7, 7]}|>,
   7 -> <|"name" -> "E4&E5", "type" -> "A1", "col" -> 3, "level" -> 104, "phase" -> -137/24, "imLS" -> Pi, "beta" -> {UnitVector[7, 4]}|>,
   8 -> <|"name" -> "E2&E1", "type" -> "A1", "col" -> 1, "level" -> 103, "phase" -> -137/24, "imLS" -> Pi, "beta" -> {UnitVector[7, 2]}|>|>;
(* canonical charts: bottom and top labels of the corner's slots (in slot order) *)
vBkChart[j_] := Switch[vBkCorner[j]["type"],
   "A1", {{"L", "s"}, {"+", "-"}},
   "A2", {{1, 2, 3}, {2, 0, 1}},
   "A3", If[alt["naiveP6Chart"], {{1, 2, 3, 4}, {0, 1, 2, 3}}, {{1, 4, 2, 3}, {0, 3, 1, 2}}]];

(* a2's local data (Laurent polynomials in qq, units G_p): P_n[bottom label] and rho_n(bottom label) = top label *)
vBkP0[type_] := Switch[type,
   "A1", <|"L" -> -1, "s" -> 1|>,
   "A2", <|1 -> -(1 + qq^2), 2 -> qq^2, 3 -> 1|>,
   "A3", <|1 -> -(qq^2 + 1 + qq^-2), 2 -> qq^2, 3 -> 1, 4 -> qq^-2|>];
vBkPn[type_, n0_, lab_] := Module[{n = n0 + If[alt["passOneLiftHigher"], 1, 0], P0 = vBkP0[type], sg = If[alt["passSign"], -1, 1]},
   sg qq^(2 n) Switch[type,
     "A1", P0[lab],
     "A2", If[lab === 1, P0[1], If[EvenQ[n] || alt["A2gap0Sheets"], P0[lab], P0[5 - lab]]],
     "A3", If[lab === 1, P0[1], If[alt["A3gap0Sheets"], P0[lab], If[alt["A3sheetDir"], P0[Mod[lab - 2 - n, 3] + 2], P0[Mod[lab - 2 + n, 3] + 2]]]]]];
vBkRho[type_, n0_, lab_] := Module[{n = n0 + If[alt["relabelShift"], 1, 0]},
   Switch[type,
    "A1", If[EvenQ[n] || alt["A1noOddRelabel"], If[lab === "L", "+", "-"], If[lab === "L", "-", "+"]],
    "A2", If[alt["A2gap0Relabel"], {2, 0, 1}[[lab]],
      If[lab === 1, Mod[2 - n, 3], If[EvenQ[n], If[lab === 2, Mod[-n, 3], Mod[1 - n, 3]], If[lab === 2, Mod[1 - n, 3], Mod[-n, 3]]]]],
    "A3", If[alt["A3gap0Relabel"], If[lab === 1, 0, lab - 1],
      If[lab === 1, Mod[-n, 4], If[alt["A3relabelOffBy1"], Mod[Mod[lab - 2 + n, 3] - n, 4], Mod[Mod[lab - 2 + n, 3] + 1 - n, 4]]]]]];

(* one-form coefficients of gamma on the corner's slots *)
vBkCoef[j_, g_] := Module[{bs = vBkCorner[j]["beta"], m, pr, c1, c},
   m = Length[bs] + 1; pr = vBkPair[g, #] & /@ bs;
   c1 = Sum[(m - i) pr[[i]], {i, m - 1}]/m;
   c = FoldList[#1 - #2 &, c1, pr];
   c];
vBkFromCoef[j_, g_, cNew_] := Module[{bs = vBkCorner[j]["beta"], c = vBkCoef[j, g], d, D},
   d = cNew - c; D = Accumulate[d];
   g + Sum[D[[i]] bs[[i]], {i, Length[bs]}]];
(* upward passage in gap n: {value, new root} *)
vBkUp[j_, n_, g_] := Module[{ty = vBkCorner[j]["type"], ch = vBkChart[j], B, T, c, val, pi, cNew},
   {B, T} = ch; c = vBkCoef[j, g];
   val = Sum[c[[s]] vBkPn[ty, n, B[[s]]], {s, Length[B]}];
   If[alt["A3valueLiftShift"] && ty === "A3", val = qq^2 val];
   pi = Table[First[FirstPosition[T, vBkRho[ty, n, B[[s]]]]], {s, Length[B]}];
   cNew = Table[0, {Length[B]}]; Do[cNew[[pi[[s]]]] = c[[s]], {s, Length[B]}];
   If[alt["noTransport"], cNew = c];
   {Expand[val], vBkFromCoef[j, g, cNew]}];
(* downward passage in gap n: find gamma0 with up(gamma0) = g *)
vBkDown[j_, n_, g_] := Module[{ty = vBkCorner[j]["type"], ch = vBkChart[j], B, T, c, pi, c0, g0, up},
   {B, T} = ch; c = vBkCoef[j, g];
   pi = Table[First[FirstPosition[T, vBkRho[ty, n, B[[s]]]]], {s, Length[B]}];
   c0 = Table[c[[pi[[s]]]], {s, Length[B]}];
   If[alt["noTransport"], c0 = c];
   g0 = vBkFromCoef[j, g, c0];
   up = vBkUp[j, n, g0];
   If[up[[2]] =!= g && ! alt["noTransport"], Print["  [vBkDown] inversion failed at corner ", j, " gap ", n]];
   {Expand[-up[[1]]], g0}];

(* ---------------------------------------------------------------- the skeleton ---------------------------------------------------------------- *)
(* L = the eight continued logs (tracker order) at time t; N_j = lift offsets (derived from L) *)
vBkN[L_] := Table[Module[{c = vBkCorner[j]}, Round[(Im[L[[j]]] - Pi c["phase"] - c["imLS"])/(2 Pi)]], {j, 8}];
vBkNdev[L_] := Table[Module[{c = vBkCorner[j]}, (Im[L[[j]]] - Pi c["phase"] - c["imLS"])/(2 Pi) - Round[(Im[L[[j]]] - Pi c["phase"] - c["imLS"])/(2 Pi)]], {j, 8}];
vBkGapOf[j_, k_] := If[vBkCorner[j]["type"] === "A2", k, k + 1];          (* gap between the local lifts k and k+1 *)
vBkSkeleton[L_, s_, Nj_] := Module[{ids, sides, pts, far, edges, evs = {}, nb, dir, ptN},
   ids = Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]]];
   sides = Join[{0}, s["canon"][[All, 2]]];
   far = Log[50] + Max[Re[L]] + I Pi s["k0"];
   pts = Append[(L[[#[[1]]]] + 2 Pi I #[[2]]) & /@ ids, far];
   nb = Length[ids];
   dir = Table[Sign[Re[pts[[i + 1]] - pts[[i]]]], {i, Length[pts] - 1}];
   (* start *)
   AppendTo[evs, <|"type" -> "start", "j" -> s["jo"], "k" -> s["nStart"] + Nj[[s["jo"]]], "dir" -> If[dir[[1]] > 0, "out", "in"]|>];
   Do[
    (* crossings of edge i *)
    Module[{A = pts[[i]], B = pts[[i + 1]], lo, hi, cr = {}},
     lo = Min[Re[A], Re[B]]; hi = Max[Re[A], Re[B]];
     Do[If[lo < Re[L[[j]]] < hi,
        Module[{y = Im[A] + (Im[B] - Im[A]) (Re[L[[j]]] - Re[A])/(Re[B] - Re[A]), nB, k, f},
         f = (y - Im[L[[j]]])/(2 Pi); nB = Floor[f]; k = nB + Nj[[j]];
         If[vBkCorner[j]["type"] === "C",
          If[! (i == 1 && vBkCorner[s["jo"]]["type"] === "C"), AppendTo[cr, <|"type" -> "Ccross", "j" -> j, "x" -> Re[L[[j]]]|>]],
          AppendTo[cr, <|"type" -> "pass", "j" -> j, "n" -> vBkGapOf[j, k], "dir" -> If[dir[[i]] > 0, "up", "down"], "x" -> Re[L[[j]]],
            "margin" -> N[2 Pi Min[f - nB, nB + 1 - f]], "vertex" -> None|>]]]], {j, 8}];
     cr = SortBy[cr, dir[[i]] #["x"] &];
     evs = Join[evs, cr]];
    (* the vertex at the end of edge i (if a bend) *)
    If[i + 1 <= nb,
     Module[{id = ids[[i + 1]], j, k, sd = sides[[i + 1]], dIn = dir[[i]], dOut = dir[[i + 1]], ty, above, below, hair},
      j = id[[1]]; k = id[[2]] + Nj[[j]]; ty = vBkCorner[j]["type"];
      hair = i + 2 <= nb && ids[[i]] === ids[[i + 2]];
      If[ty === "C", AppendTo[evs, <|"type" -> "Cturn", "j" -> j, "k" -> k, "side" -> sd, "vertex" -> id, "bend" -> i, "hairpin" -> hair|>],
       above = If[ty === "A2", k, k + 1]; below = If[ty === "A2", k - 1, k];
       If[dIn =!= dOut,
        Module[{first, second},
         {first, second} = Which[
           dIn > 0 && sd < 0, {{above, "up"}, {below, "down"}},
           dIn > 0 && sd > 0, {{below, "up"}, {above, "down"}},
           dIn < 0 && sd > 0, {{above, "down"}, {below, "up"}},
           True, {{below, "down"}, {above, "up"}}];
         If[alt["UturnSwap"], {first, second} = {{second[[1]], first[[2]]}, {first[[1]], second[[2]]}}];      (* the other orientation around the obstacle *)
         If[alt["UturnOrder"], {first, second} = {second, first}];                                           (* the reverse order: also a symmetry *)
         If[alt["UturnSameGap"], second = {first[[1]], second[[2]]}];                                        (* no turn around the obstacle *)
         If[alt["UturnLiftShift"], first = {first[[1]] + 1, first[[2]]}; second = {second[[1]] + 1, second[[2]]}];   (* one lift higher *)
         AppendTo[evs, <|"type" -> "pass", "j" -> j, "n" -> first[[1]], "dir" -> first[[2]], "vertex" -> id, "bend" -> i, "vtype" -> "U1", "side" -> sd|>];
         AppendTo[evs, <|"type" -> "pass", "j" -> j, "n" -> second[[1]], "dir" -> second[[2]], "vertex" -> id, "bend" -> i, "vtype" -> "U2", "side" -> sd|>]],
        AppendTo[evs, <|"type" -> "pass", "j" -> j, "n" -> If[Xor[(dIn > 0 && sd > 0) || (dIn < 0 && sd < 0), alt["passSideSwap"]], below, above],
          "dir" -> If[dIn > 0, "up", "down"], "vertex" -> id, "bend" -> i, "vtype" -> "P", "side" -> sd|>]]]]],
    {i, Length[pts] - 1}];
   evs];

(* ---------------------------------------------------------------- the skeleton read off the path gamma_eps itself ----------------------------------------------------
   vBkSkeletonGeo: the same as vBkSkeleton for the start and the edges, but the events at a vertex are READ OFF the arc of gamma_eps (def:E6Istring):
   the arc around the obstacle c from theta_in = arg(V_{j-1} - c) by the signed angle Delta (side +1: Mod[theta_out - theta_in, 2 pi], side -1:
   -Mod[theta_in - theta_out, 2 pi], a hairpin +-2 pi) crosses the level (the vertical line through c) at theta = pi/2 (above c) and 3 pi/2 (below c),
   in the order met; each crossing is a passage in the gap above or below, leftward ("down") if theta passes pi/2 increasing or 3 pi/2 decreasing.
   At a C obstacle: |Delta| > 3 pi/2 is a C-turn, |Delta| < pi/2 no event, anything else a passage through the level of C (flagged). *)
vBkSkeletonGeo[L_, s_, Nj_] := Module[{ids, sides, pts, far, evs = {}, nb, dir},
   ids = Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]]];
   sides = Join[{0}, s["canon"][[All, 2]]];
   far = Log[50] + Max[Re[L]] + I Pi s["k0"];
   pts = N[Append[(L[[#[[1]]]] + 2 Pi I #[[2]]) & /@ ids, far], 30];
   nb = Length[ids];
   dir = Table[Sign[Re[pts[[i + 1]] - pts[[i]]]], {i, Length[pts] - 1}];
   AppendTo[evs, <|"type" -> "start", "j" -> s["jo"], "k" -> s["nStart"] + Nj[[s["jo"]]], "dir" -> If[dir[[1]] > 0, "out", "in"]|>];
   Do[
    Module[{A = pts[[i]], B = pts[[i + 1]], lo, hi, cr = {}},
     lo = Min[Re[A], Re[B]]; hi = Max[Re[A], Re[B]];
     Do[If[lo < Re[L[[j]]] < hi,
        Module[{y = Im[A] + (Im[B] - Im[A]) (Re[L[[j]]] - Re[A])/(Re[B] - Re[A]), nB, k, f},
         f = (y - Im[L[[j]]])/(2 Pi); nB = Floor[f]; k = nB + Nj[[j]];
         If[vBkCorner[j]["type"] === "C",
          If[! (i == 1 && vBkCorner[s["jo"]]["type"] === "C"), AppendTo[cr, <|"type" -> "Ccross", "j" -> j, "x" -> Re[L[[j]]]|>]],
          AppendTo[cr, <|"type" -> "pass", "j" -> j, "n" -> vBkGapOf[j, k], "dir" -> If[dir[[i]] > 0, "up", "down"], "x" -> Re[L[[j]]], "vertex" -> None|>]]]], {j, 8}];
     cr = SortBy[cr, dir[[i]] #["x"] &];
     evs = Join[evs, cr]];
    If[i + 1 <= nb,
     Module[{id = ids[[i + 1]], j, k, sd = sides[[i + 1]], c = pts[[i + 1]], thIn, thOut, D, hair, crossings, ty, above, below},
      j = id[[1]]; k = id[[2]] + Nj[[j]]; ty = vBkCorner[j]["type"];
      thIn = Arg[pts[[i]] - c]; thOut = Arg[pts[[i + 2]] - c];
      hair = i + 2 <= nb && ids[[i]] === ids[[i + 2]];
      D = If[hair, 2 Pi sd, If[sd == 1, Mod[thOut - thIn, 2 Pi], -Mod[thIn - thOut, 2 Pi]]];
      If[ty === "C",
       Which[Abs[D] > 3 Pi/2, AppendTo[evs, <|"type" -> "Cturn", "j" -> j, "k" -> k, "side" -> sd, "vertex" -> id, "bend" -> i, "hairpin" -> hair|>],
        Abs[D] < Pi/2, Null,
        True, AppendTo[evs, <|"type" -> "Ccross", "j" -> j, "vertex" -> id, "bend" -> i|>]],
       above = If[ty === "A2", k, k + 1]; below = If[ty === "A2", k - 1, k];
       (* the crossings of the arc theta in [thIn, thIn + D] with theta = pi/2 + m pi, in the order met *)
       crossings = Module[{ms, th},
         ms = If[D > 0, Range[Ceiling[(thIn - Pi/2)/Pi], Floor[(thIn + D - Pi/2)/Pi]], Reverse[Range[Ceiling[(thIn + D - Pi/2)/Pi], Floor[(thIn - Pi/2)/Pi]]]];
         Table[th = Pi/2 + m Pi; {If[EvenQ[m], "above", "below"], If[Xor[EvenQ[m], D > 0], "up", "down"]}, {m, ms}]];
       Do[AppendTo[evs, <|"type" -> "pass", "j" -> j, "n" -> If[cr[[1]] === "above", above, below], "dir" -> cr[[2]], "vertex" -> id, "bend" -> i,
          "vtype" -> Which[Length[crossings] == 2, "U" <> ToString[First[FirstPosition[crossings, cr]]], Length[crossings] == 1, "P", True, "X"], "side" -> sd|>], {cr, crossings}]]]],
    {i, Length[pts] - 1}];
   evs];

(* ---------------------------------------------------------------- running the rules ---------------------------------------------------------------- *)
(* starts: {value (Laurent, units G_p or K_C+-), column ("C+", "C-" or the corner column), root} *)
vBkStart[ev_] := Module[{j = ev["j"], c = vBkCorner[ev["j"]], k = ev["k"] + If[alt["startLiftShift"], 1, 0], B, T, pos, root, val, col},
   Switch[c["type"],
    "C", {qq^(2 k), If[c["name"] === "C+", "C+", "C-"], UnitVector[7, 3]},
    "A1", If[ev["dir"] === "in", {qq^(2 k) (qq^2 + 1), c["col"], c["beta"][[1]]}, {qq^(2 k) (qq^2 - 1), c["col"], If[OddQ[k] && ! alt["noStartRelabel"], -c["beta"][[1]], c["beta"][[1]]]}],
    "A2", {B, T} = vBkChart[j];
     If[ev["dir"] === "in",
      Module[{vb = If[EvenQ[k] || alt["noStartRelabel"], 2, 3], s1 = First[FirstPosition[B, 1]], s2},
       s2 = First[FirstPosition[B, vb]];
       {qq^(2 k) (qq^2 + 1 + qq^-2), c["col"], vBkSlotRoot[j, s1, s2]}],
      Module[{va = Mod[-k, 3], vb = Mod[2 - k, 3], s1, s2},
       If[alt["noStartRelabel"], {va, vb} = {0, 2}];
       s1 = First[FirstPosition[T, va]]; s2 = First[FirstPosition[T, vb]];
       {qq^(2 k) (qq^2 - qq^-2), c["col"], vBkSlotRoot[j, s1, s2]}]],
    "A3", {B, T} = vBkChart[j];
     If[ev["dir"] === "in",
      Module[{vb = If[alt["noStartRelabel"], 4, Mod[2 - k, 3] + 2], s1 = First[FirstPosition[B, 1]], s2},
       s2 = First[FirstPosition[B, vb]];
       {qq^(2 k) (qq^4 + qq^2 + 1 + qq^-2), c["col"], vBkSlotRoot[j, s1, s2]}],
      Module[{va = Mod[-k, 4], vb = Mod[3 - k, 4], s1, s2},
       s1 = First[FirstPosition[T, va]]; s2 = First[FirstPosition[T, vb]];
       {qq^(2 k) (qq^4 - qq^-2), c["col"], vBkSlotRoot[j, s1, s2]}]]]];
(* the root with e^{root} = slot s1 / slot s2 *)
vBkSlotRoot[j_, s1_, s2_] := Module[{bs = vBkCorner[j]["beta"]}, If[s1 < s2, Total[bs[[s1 ;; s2 - 1]]], -Total[bs[[s2 ;; s1 - 1]]]]];

(* run one string: returns <|row (6 corner columns), cplus, cminus, final root, event log|> *)
vBkRun[evs_, eps_ : 1] := Module[{g, row = Table[0, {6}], cp = 0, cm = 0, log = {}, st},
   st = vBkStart[evs[[1]]];
   g = eps st[[3]];
   Switch[st[[2]], "C+", cp += eps st[[1]], "C-", cm += eps st[[1]], _, row[[st[[2]]]] += eps st[[1]]];
   AppendTo[log, {"start", vBkCorner[evs[[1]]["j"]]["name"], evs[[1]]["k"], evs[[1]]["dir"], Expand[eps st[[1]]], g}];
   Do[Switch[ev["type"],
     "pass", Module[{res = If[ev["dir"] === "up", vBkUp[ev["j"], ev["n"], g], vBkDown[ev["j"], ev["n"], g]], col = vBkCorner[ev["j"]]["col"]},
       row[[col]] += res[[1]];
       AppendTo[log, {If[ev["vertex"] === None, "crossing", Lookup[ev, "vtype", "?"]], vBkCorner[ev["j"]]["name"], ev["n"], ev["dir"], res[[1]], g}];
       g = res[[2]]],
     "Cturn", Module[{k = ev["k"] + If[alt["CturnLiftShift"], 1, 0], v},
       v = If[alt["CturnSign"], 1, -1] vBkPair[g, UnitVector[7, 3]] qq^(2 k);
       cp += v;
       AppendTo[log, {"Cturn", ev["k"], ev["side"], Expand[v], g}];
       If[! alt["CturnNoS3"], g = vBkS[3][g]]],
     "Ccross", AppendTo[log, {"Ccross!", ev["j"]}]], {ev, Rest[evs]}];
   <|"row" -> Expand[row], "cplus" -> Expand[cp], "cminus" -> Expand[cm], "gEnd" -> g, "log" -> log|>];
