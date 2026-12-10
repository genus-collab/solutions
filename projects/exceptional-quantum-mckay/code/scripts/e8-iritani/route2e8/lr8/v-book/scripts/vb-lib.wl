(* vb-lib.wl -- agent v-book (lr8, phase 3, V-c): a THIRD implementation of the E8 large-radius bookkeeping, written without b1's or b2's code.
   Differences from b1 (a port of E7's v-book slot engine) and b2 (closed-form transport):
   - the one-form coefficients c_s of a root at a corner are obtained by LinearSolve of {c_s - c_{s+1} = <gamma, beta_s>, sum c = 0};
   - the transport of a passage is applied as a reduced word of simple reflections s_{beta_r} (bubble sort of the slot permutation),
     and the result is verified against the required coefficient vector at every event;
   - the A3 and A4 rules (P_n and the relabelling rho_n) are evaluated from a2's stored expressions PnExpr and relabelTopExpr
     (e8-corner-integrals.m); A1, A2 are transcribed from a2's text and checked against a2's passRoot expressions;
   - the canonical charts are DERIVED from the identification rule "top label t_k of A_m = bottom label v_{k+2} of A_{m+1}"
     (A1: v+ -> v2, v- -> v3) and the convention T = rho_0(B);
   - the events at a vertex are READ OFF the arc of the path around the obstacle (E7 v-book's vBkSkeletonGeo), and separately from the
     side flags; the two readings are compared.
   Symbols: q = e^{i pi hh}.  Alterations through the association vbAlt (non-vacuity attack). *)

vbAlt = <||>;
alt[key_] := TrueQ[Lookup[vbAlt, key, False]];
vbPair[a_, b_] := a . vbCart . b;
vbS[beta_][g_] := g - vbPair[g, beta] beta;

(* ------------------------------------------------------------- local rules (a2) ------------------------------------------------------------- *)
(* vbRelA3, vbRelA4, vbPnA3, vbPnA4, vbK, vbKin are set by vbLoadA2[a2] *)
vbLoadA2[a2_] := Module[{e3, e4, p3, p4, G},
   G = a2["Gamma"];
   e3 = a2["A3"]["relabelTopExpr"]; e4 = a2["A4"]["relabelTopExpr"];
   p3 = a2["A3"]["PnExpr"]/G["G3"]; p4 = a2["A4"]["PnExpr"]/G["G4"];
   vbRelA3 = Function @@ {{ii, nn}, e3 /. {i -> ii, n -> nn}};
   vbRelA4 = Function @@ {{ii, nn}, e4 /. {i -> ii, n -> nn}};
   vbPnA3 = Function @@ {{ii, nn}, p3 /. {i -> ii, n -> nn}};
   vbPnA4 = Function @@ {{ii, nn}, p4 /. {i -> ii, n -> nn}};
   vbK = <|"A1" -> Simplify[a2["A1"]["K"]/G["G1"]], "A2" -> Simplify[a2["A2"]["K"]/G["G2"]], "A3" -> Simplify[a2["A3"]["K"]/G["G3"]], "A4" -> Simplify[a2["A4"]["K"]/G["G4"]]|>;
   vbKin = <|"A1" -> Simplify[a2["A1"]["Kin"]/G["G1"]], "A2" -> Simplify[a2["A2"]["Kin"]/G["G2"]], "A3" -> Simplify[a2["A3"]["Kin"]/G["G3"]], "A4" -> Simplify[a2["A4"]["Kin"]/G["G4"]]|>;];

(* the TRUE gap-0 relabelling (used to build the charts; never altered) *)
vbRho0[ty_, lab_] := Switch[ty, "A1", If[lab === "L", "+", "-"], "A2", {2, 0, 1}[[lab]], "A3", vbRelA3[lab, 0], "A4", vbRelA4[lab, 0]];

(* rho_n: bottom label -> top label after an upward passage in the gap n *)
vbRho[ty_, n0_, lab_] := Module[{n = n0 + If[alt["relabelShift"], 1, 0]},
   Switch[ty,
    "A1", If[EvenQ[n] || alt["A1noOddRelabel"], If[lab === "L", "+", "-"], If[lab === "L", "-", "+"]],
    "A2", If[alt["A2gap0Relabel"], {2, 0, 1}[[lab]],
      If[lab === 1, Mod[2 - n, 3], If[EvenQ[n], If[lab === 2, Mod[-n, 3], Mod[1 - n, 3]], If[lab === 2, Mod[1 - n, 3], Mod[-n, 3]]]]],
    "A3", Which[KeyExistsQ[vbAlt, "A3family"], Module[{cf = vbAlt["A3family"]},
        If[lab === 1, Mod[3 + cf[[2]] n + cf[[3]], 4], Mod[Mod[lab - 2 + cf[[1]] n, 3] + cf[[2]] n + cf[[3]], 4]]],
      alt["A3gap0Relabel"], vbRelA3[lab, 0], True, vbRelA3[lab, n]],
    "A4", Which[KeyExistsQ[vbAlt, "A4family"], Module[{cf = vbAlt["A4family"]},
        If[lab === 1, Mod[4 + cf[[2]] n + cf[[3]], 5], Mod[Mod[lab - 2 + cf[[1]] n, 4] + cf[[2]] n + cf[[3]], 5]]],
      alt["A4gap0Relabel"], vbRelA4[lab, 0],
      alt["A4relabelSign"], If[lab === 1, Mod[n - 1, 5], Mod[Mod[lab - 2 + n, 4] + n, 5]],
      alt["A4relabelNoDrift"], If[lab === 1, 4, Mod[lab - 2 + n, 4]],
      alt["A4relabelOffBy1"], If[lab === 1, Mod[-n - 1, 5], Mod[Mod[lab - 2 + n, 4] + 1 - n, 5]],
      True, vbRelA4[lab, n]]]];

(* P_n[bottom label] in units G_p *)
vbPn[ty_, n0_, lab_] := Module[{n = n0 + If[alt["passOneLiftHigher"], 1, 0], sg = If[alt["passSign"], -1, 1]},
   sg Switch[ty,
     "A1", q^(2 n) If[lab === "L", -1, 1],
     "A2", q^(2 n) Which[lab === 1, -(1 + q^2), Xor[lab === 2, OddQ[n] && ! alt["A2gap0Sheets"]], q^2, True, 1],
     "A3", Which[lab === 1, vbPnA3[1, n],
       KeyExistsQ[vbAlt, "A3family"], q^(2 n) vbPnA3[Mod[lab - 2 + vbAlt["A3family"][[4]] n, 3] + 2, 0],
       alt["A3gap0Sheets"], q^(2 n) vbPnA3[lab, 0],
       alt["A3sheetDir"], q^(2 n) vbPnA3[Mod[lab - 2 - n, 3] + 2, 0],
       True, vbPnA3[lab, n]],
     "A4", Which[lab === 1, If[alt["A4v1"], -q^(2 n) (q^2 + 1 + q^-2), vbPnA4[1, n]],
       KeyExistsQ[vbAlt, "A4family"], q^(2 n) vbPnA4[Mod[lab - 2 + vbAlt["A4family"][[4]] n, 4] + 2, 0],
       alt["A4gap0Sheets"], q^(2 n) vbPnA4[lab, 0],
       alt["A4sheetDir"], q^(2 n) vbPnA4[Mod[lab - 2 - n, 4] + 2, 0],
       True, vbPnA4[lab, n]]]];

(* ------------------------------------------------------------- corners, charts ------------------------------------------------------------- *)
(* vbC[j]: association per tracker index j; built by the driver.  Keys: name, type, col, betas, level, phase, imLS, reLS, arm, pos *)
vbIdent[lab_, mode_] := Switch[mode,
   "true", Switch[lab, "+", 2, "-", 3, _, lab + 2],
   "swapA1", Switch[lab, "+", 3, "-", 2, _, lab + 2],
   "shift3", Mod[lab + 1, 3] + 2,
   "shift4", Mod[lab + 1, 4] + 2];
vbMakeCharts[opts_ : <||>] := Module[{arms, out = <||>},
   arms = GatherBy[Select[Range[9], vbC[#]["type"] =!= "C" &], vbC[#]["arm"] &];
   Do[Module[{js = SortBy[arm, vbC[#]["pos"] &], B, T, prevT = None},
      Do[Module[{ty = vbC[j]["type"], nm = vbC[j]["name"], mode},
         If[prevT === None, B = If[ListQ[Lookup[opts, nm, None]] && opts[nm][[1]] === "bottom", opts[nm][[2]], {"L", "s"}],
          mode = Lookup[opts, nm, "true"];
          B = Which[mode === "naive", Range[Length[prevT] + 1],
            ListQ[mode] && mode[[1]] === "map", Prepend[mode[[2]] /@ prevT, 1],
            ListQ[mode] && mode[[1]] === "bottom", mode[[2]],
            True, Prepend[vbIdent[#, mode] & /@ prevT, 1]]];
         T = If[TrueQ[Lookup[opts, "useAltRho0", False]], vbRho[ty, 0, #] & /@ B, vbRho0[ty, #] & /@ B];
         If[KeyExistsQ[opts, nm <> "-top"], T = opts[nm <> "-top"][B]];
         out[j] = {B, T}; prevT = T], {j, js}]], {arm, arms}];
   out];

(* one-form coefficients of gamma on the corner's slots: LinearSolve *)
vbCoef[j_, g_] := vbCoef[j, g] = Module[{bs = vbC[j]["betas"], m, mat},   (* memoised: depends only on the corner's simple roots, which never change *)
   m = Length[bs] + 1;
   mat = Append[Table[UnitVector[m, r] - UnitVector[m, r + 1], {r, m - 1}], ConstantArray[1, m]];
   LinearSolve[mat, Append[vbPair[g, #] & /@ bs, 0]]];
(* the root w gamma (w in W_p) whose coefficient vector is c' with c'_{sigma(s)} = c_s, as a reduced word of simple reflections *)
vbPermuteRoot[j_, g_, sigma_] := vbPermuteRoot[j, g, sigma] = Module[{bs = vbC[j]["betas"], m, target, A, gg, idx, c0, cNew},
   m = Length[bs] + 1; target = InversePermutation[sigma]; A = Range[m]; gg = g;
   Do[idx = First[FirstPosition[A, target[[p]]]];
    Do[A[[{r, r + 1}]] = A[[{r + 1, r}]]; gg = vbS[bs[[r]]][gg], {r, idx - 1, p, -1}], {p, m}];
   c0 = vbCoef[j, g]; cNew = vbCoef[j, gg];
   If[cNew =!= c0[[target]], vbErr++; Print["  [vbPermuteRoot] coefficient check FAILED at corner ", vbC[j]["name"]]];
   gg];
vbErr = 0;
vbSigma[j_, n_] := Module[{B, T, ty = vbC[j]["type"], pos},
   {B, T} = vbChart[j];
   pos = Table[FirstPosition[T, vbRho[ty, n, B[[s]]]], {s, Length[B]}];
   If[! FreeQ[pos, Missing], vbErr++; Print["  [vbSigma] relabelling leaves the chart at ", vbC[j]["name"], " gap ", n]; Return[$Failed]];
   pos = First /@ pos;
   If[Sort[pos] =!= Range[Length[B]], vbNonBij++];
   pos];
vbNonBij = 0;
vbUp[j_, n_, g_] := Module[{ty = vbC[j]["type"], B, T, c, val, sig, g2},
   {B, T} = vbChart[j]; c = vbCoef[j, g];
   val = Expand[Sum[c[[s]] vbPn[ty, n, B[[s]]], {s, Length[B]}]];
   sig = vbSigma[j, n];
   g2 = Which[alt["noTransport"], g, Sort[sig] =!= Range[Length[B]], vbForceRoot[j, g, c, sig], True, vbPermuteRoot[j, g, sig]];
   {val, g2}];
(* a non-bijective slot map (only under the crude alteration A4relabelOffBy1): the root with c'_{sigma(s)} = c_s, the unset slot by sum 0 *)
vbForceRoot[j_, g_, c_, sig_] := Module[{bs = vbC[j]["betas"], m, cN, d, Dd},
   m = Length[bs] + 1; cN = ConstantArray[Null, m];
   Do[cN[[sig[[s]]]] = c[[s]], {s, m}];
   cN = cN /. Null -> 0; cN = cN - Total[cN]/m;
   d = cN - c; Dd = Accumulate[d];
   g + Sum[Dd[[r]] bs[[r]], {r, m - 1}]];
vbDown[j_, n_, g_] := Module[{sig, g0, up},
   sig = vbSigma[j, n];
   If[alt["noTransport"], g0 = g, g0 = If[Sort[sig] =!= Range[Length[sig]], vbForceRoot[j, g, vbCoef[j, g], InversePermutation[Ordering[sig]]], vbPermuteRoot[j, g, InversePermutation[sig]]]];
   up = vbUp[j, n, g0];
   If[up[[2]] =!= g && ! alt["noTransport"] && Sort[sig] === Range[Length[sig]], vbErr++; Print["  [vbDown] inversion failed at ", vbC[j]["name"], " gap ", n]];
   {-up[[1]], g0}];
vbSlotRoot[j_, s1_, s2_] := Module[{bs = vbC[j]["betas"]}, If[s1 < s2, Total[bs[[s1 ;; s2 - 1]]], -Total[bs[[s2 ;; s1 - 1]]]]];

(* ------------------------------------------------------------- skeleton ------------------------------------------------------------- *)
vbN[L_] := Table[Round[(Im[L[[j]]] - Pi vbC[j]["phase"] - vbC[j]["imLS"])/(2 Pi)], {j, 9}];
vbNdev[L_] := Table[Module[{x = (Im[L[[j]]] - Pi vbC[j]["phase"] - vbC[j]["imLS"])/(2 Pi)}, Abs[x - Round[x]]], {j, 9}];
vbGapAbove[j_, k_] := If[MemberQ[{"A1", "A3"}, vbC[j]["type"]], k + 1, k];
vbGapBelow[j_, k_] := If[MemberQ[{"A1", "A3"}, vbC[j]["type"]], k, k - 1];
(* crossings of the open edge A -> B with the corner levels (vertical lines Re ell = Re L_j) *)
vbEdgeCross[L_, Nj_, A_, B_, i_, startIsC_] := Module[{lo = Min[Re[A], Re[B]], hi = Max[Re[A], Re[B]], dr = Sign[Re[B - A]], cr = {}},
   Do[If[lo < Re[L[[j]]] < hi,
     Module[{y, f, nB, k},
      y = Im[A] + (Im[B] - Im[A]) (Re[L[[j]]] - Re[A])/(Re[B] - Re[A]);
      f = (y - Im[L[[j]]])/(2 Pi); nB = Floor[f]; k = nB + Nj[[j]];
      If[vbC[j]["type"] === "C",
       AppendTo[cr, <|"type" -> "Ccross", "j" -> j, "x" -> Re[L[[j]]], "insideStart" -> (i == 1 && startIsC), "nBelow" -> nB|>],
       AppendTo[cr, <|"type" -> "pass", "j" -> j, "n" -> If[MemberQ[{"A1", "A3"}, vbC[j]["type"]], k + 1, k],
         "dir" -> If[dr > 0, "up", "down"], "x" -> Re[L[[j]]], "margin" -> 2 Pi Min[f - nB, nB + 1 - f], "vtype" -> "X", "nBelow" -> nB|>]]]], {j, 9}];
   SortBy[cr, dr #["x"] &]];
(* the full skeleton of one string at the continued logs L: both readings of the vertices *)
vbSkeleton[L_, s_, Nj_] := Module[{ids, sides, pts, far, nb, dir, evsG = {}, evsF = {}, startIsC, info = {}},
   ids = Join[{{s["jo"], s["nStart"]}}, s["canon"][[All, 1]]];
   sides = Join[{0}, s["canon"][[All, 2]]];
   far = Log[50] + Max[Re[L]] + I Pi s["k0"];
   pts = Append[(L[[#[[1]]]] + 2 Pi I #[[2]]) & /@ ids, far];
   nb = Length[ids];
   dir = Table[Sign[Re[pts[[i + 1]] - pts[[i]]]], {i, Length[pts] - 1}];
   startIsC = vbC[s["jo"]]["type"] === "C";
   Module[{st = <|"type" -> "start", "j" -> s["jo"], "k" -> s["nStart"] + Nj[[s["jo"]]], "dir" -> If[dir[[1]] > 0, "out", "in"]|>},
    AppendTo[evsG, st]; AppendTo[evsF, st]];
   Do[
    Module[{cr = vbEdgeCross[L, Nj, pts[[i]], pts[[i + 1]], i, startIsC]}, evsG = Join[evsG, cr]; evsF = Join[evsF, cr]];
    If[i + 1 <= nb,
     Module[{id = ids[[i + 1]], j, k, sd = sides[[i + 1]], c = pts[[i + 1]], thIn, thOut, D, hair, ty, ab, be, dIn = dir[[i]], dOut = dir[[i + 1]], crs},
      j = id[[1]]; k = id[[2]] + Nj[[j]]; ty = vbC[j]["type"];
      thIn = Arg[pts[[i]] - c]; thOut = Arg[pts[[i + 2]] - c];
      hair = i + 2 <= nb && ids[[i]] === ids[[i + 2]];
      D = If[hair, 2 Pi sd, If[sd == 1, Mod[thOut - thIn, 2 Pi], -Mod[thIn - thOut, 2 Pi]]];
      AppendTo[info, <|"vertex" -> id, "bend" -> i, "j" -> j, "k" -> k, "side" -> sd, "dIn" -> dIn, "dOut" -> dOut, "D" -> D, "hairpin" -> hair,
        "turnTimesSide" -> If[hair, N[Pi], sd Arg[(pts[[i + 2]] - c)/(c - pts[[i]])]]|>];
      If[ty === "C",
       (* geometric reading *)
       Which[Abs[D] > 3 Pi/2, AppendTo[evsG, <|"type" -> "Cturn", "j" -> j, "k" -> k, "side" -> sd, "vertex" -> id, "hairpin" -> hair|>],
        Abs[D] < Pi/2, Null,
        True, AppendTo[evsG, <|"type" -> "Ccross", "j" -> j, "vertex" -> id, "insideStart" -> False|>]];
       (* flag reading: a vertex on the level of C is a C-turn *)
       AppendTo[evsF, <|"type" -> "Cturn", "j" -> j, "k" -> k, "side" -> sd, "vertex" -> id, "hairpin" -> hair|>],
       ab = vbGapAbove[j, k]; be = vbGapBelow[j, k];
       (* geometric reading: crossings of the arc with theta = pi/2 (above) and 3 pi/2 (below), in the order met *)
       crs = Module[{ms},
         ms = If[D > 0, Range[Ceiling[(thIn - Pi/2)/Pi], Floor[(thIn + D - Pi/2)/Pi]], Reverse[Range[Ceiling[(thIn + D - Pi/2)/Pi], Floor[(thIn - Pi/2)/Pi]]]];
         Table[{If[EvenQ[m], "above", "below"], If[Xor[EvenQ[m], D > 0], "up", "down"]}, {m, ms}]];
       Do[AppendTo[evsG, <|"type" -> "pass", "j" -> j, "n" -> If[crs[[r, 1]] === "above", ab, be], "dir" -> crs[[r, 2]], "vertex" -> id, "k" -> k,
          "pos" -> crs[[r, 1]], "vtype" -> Which[Length[crs] == 2, "U" <> ToString[r], Length[crs] == 1, "P", True, "W" <> ToString[Length[crs]]]|>], {r, Length[crs]}];
       (* flag reading (E7's rule) *)
       If[dIn =!= dOut,
        Module[{first, second},
         {first, second} = Which[dIn > 0 && sd < 0, {{"above", "up"}, {"below", "down"}}, dIn > 0 && sd > 0, {{"below", "up"}, {"above", "down"}},
           dIn < 0 && sd > 0, {{"above", "down"}, {"below", "up"}}, True, {{"below", "down"}, {"above", "up"}}];
         AppendTo[evsF, <|"type" -> "pass", "j" -> j, "n" -> If[first[[1]] === "above", ab, be], "dir" -> first[[2]], "vertex" -> id, "k" -> k, "pos" -> first[[1]], "vtype" -> "U1"|>];
         AppendTo[evsF, <|"type" -> "pass", "j" -> j, "n" -> If[second[[1]] === "above", ab, be], "dir" -> second[[2]], "vertex" -> id, "k" -> k, "pos" -> second[[1]], "vtype" -> "U2"|>]],
        Module[{ps = If[(dIn > 0 && sd > 0) || (dIn < 0 && sd < 0), "below", "above"]},
         AppendTo[evsF, <|"type" -> "pass", "j" -> j, "n" -> If[ps === "above", ab, be], "dir" -> If[dIn > 0, "up", "down"], "vertex" -> id, "k" -> k, "pos" -> ps, "vtype" -> "P"|>]]]]]],
    {i, Length[pts] - 1}];
   <|"geo" -> evsG, "flag" -> evsF, "info" -> info, "pts" -> pts|>];

(* skeleton alterations acting on an event list (vertex rules) *)
vbAlterEvents[evs0_] := Module[{evs = evs0, pos},
   If[alt["passSideSwap"], evs = Map[If[#["type"] === "pass" && Lookup[#, "vtype", ""] === "P",
        Module[{e = #}, e["pos"] = If[e["pos"] === "above", "below", "above"]; e["n"] = If[e["pos"] === "above", vbGapAbove[e["j"], e["k"]], vbGapBelow[e["j"], e["k"]]]; e], #] &, evs]];
   pos = Flatten[Position[evs, e_Association /; Lookup[e, "vtype", ""] === "U1", {1}]];
   Do[Module[{e1 = evs[[p]], e2 = evs[[p + 1]]},
      If[alt["UturnSwap"], {e1["n"], e2["n"]} = {e2["n"], e1["n"]}];
      If[alt["UturnSameGap"], e2["n"] = e1["n"]];
      If[alt["UturnLiftShift"], e1["n"] = e1["n"] + 1; e2["n"] = e2["n"] + 1];
      If[alt["UturnOrder"], {e1, e2} = {e2, e1}];
      evs[[p]] = e1; evs[[p + 1]] = e2], {p, pos}];
   evs];

(* ------------------------------------------------------------- running the rules ------------------------------------------------------------- *)
vbStart[ev_] := Module[{j = ev["j"], c = vbC[ev["j"]], k = ev["k"] + If[alt["startLiftShift"], 1, 0], ty, B, T, va, vb, s1, s2},
   ty = c["type"]; If[ty =!= "C", {B, T} = vbChart[j]];
   Switch[ty,
    "C", {q^(2 k), c["name"], UnitVector[8, 3]},
    "A1", If[ev["dir"] === "in", {q^(2 k) vbKin["A1"], c["col"], c["betas"][[1]]},
      {va, vb} = If[EvenQ[k] || alt["noStartRelabel"], {"+", "-"}, {"-", "+"}];
      {q^(2 k) vbK["A1"], c["col"], vbSlotRoot[j, First[FirstPosition[T, va]], First[FirstPosition[T, vb]]]}],
    _, Module[{m = Length[c["betas"]], inLab, outLab},
      (* lift-0 ends: inward (v1, vb0), outward (t0, t_top); at lift k: tops t_m -> t_{m-k}; small bottoms by the sheet shift *)
      inLab = Switch[ty,
        "A2", If[EvenQ[k] || alt["noStartRelabel"], 2, 3],
        "A3", If[alt["noStartRelabel"], 4, Mod[2 - k + If[alt["A3startNext"], -1, 0], 3] + 2],
        "A4", If[alt["noStartRelabel"], 2, Mod[-k + If[alt["A4startNext"], -1, 0], 4] + 2]];
      outLab = If[alt["noStartRelabel"], {0, m}, {Mod[-k, m + 1], Mod[m - k, m + 1]}];
      If[ev["dir"] === "in",
       {q^(2 k) If[alt["A4KinA3"] && ty === "A4", (q^4 + q^2 + 1 + q^-2), vbKin[ty]], c["col"], vbSlotRoot[j, First[FirstPosition[B, 1]], First[FirstPosition[B, inLab]]]},
       {q^(2 k) vbK[ty], c["col"], vbSlotRoot[j, First[FirstPosition[T, outLab[[1]]]], First[FirstPosition[T, outLab[[2]]]]]}]]]];

vbRun[evs_, eps_ : 1] := Module[{g, row = Table[0, {7}], cp = 0, cm = 0, log = {}, st, before},
   st = vbStart[evs[[1]]];
   g = eps st[[3]];
   Switch[st[[2]], "C+", cp += eps st[[1]], "C-", cm += eps st[[1]], _, row[[st[[2]]]] += eps st[[1]]];
   AppendTo[log, {"start(" <> evs[[1]]["dir"] <> ")", vbC[evs[[1]]["j"]]["name"], evs[[1]]["k"], Expand[eps st[[1]]], g}];
   Do[before = g;
    Switch[ev["type"],
     "pass", Module[{res = If[ev["dir"] === "up", vbUp[ev["j"], ev["n"], g], vbDown[ev["j"], ev["n"], g]], col = vbC[ev["j"]]["col"]},
       row[[col]] += res[[1]]; g = res[[2]];
       AppendTo[log, {Switch[Lookup[ev, "vtype", "X"], "X", "crossing", "P", "pass", "U1" | "U2", "Uturn", _, "other"], vbC[ev["j"]]["name"], ev["n"], ev["dir"], before, res[[1]], g}]],
     "Cturn", Module[{k = ev["k"] + Which[alt["CturnLiftShift"], 1, alt["CturnLiftMinus"], -1, True, 0], v, refl},
       v = If[alt["CturnSign"], 1, -1] vbPair[g, UnitVector[8, 3]] q^(2 k);
       cp += v;
       refl = Which[alt["CturnNoS3"], Identity, alt["CturnWrongNode"], vbS[UnitVector[8, 4]], True, vbS[UnitVector[8, 3]]];
       g = refl[g];
       AppendTo[log, {"Cturn", "C", ev["k"], "", before, Expand[v], g}]],
     "Ccross", If[! TrueQ[ev["insideStart"]], vbErr++; Print["  [vbRun] a passage through the level of C (not inside a start)"]]], {ev, Rest[evs]}];
   <|"row" -> Expand[row], "cplus" -> Expand[cp], "cminus" -> Expand[cm], "gEnd" -> g, "log" -> log|>];
