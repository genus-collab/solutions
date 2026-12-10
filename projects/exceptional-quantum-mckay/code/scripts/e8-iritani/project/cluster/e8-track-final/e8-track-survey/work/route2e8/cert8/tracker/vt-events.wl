(* ::Package:: *)
(* vt-events.wl -- the certified event conditions (rank-generic), on the decided real segment of one subinterval.
   Input: Ls = the TMs of the continued logs ell_j(t) = L_j(s) (vt-core.wl), all valid on the unit s-disc.

   (A) SAME-ARGUMENT EVENT of the pair (a, b) (definition of the stage-1 track): arg u_a = arg u_b (mod 2 pi), i.e.
       Im(ell_a - ell_b) = 2 pi n for some integer n; the inner value is the one of smaller modulus (Re(ell_a - ell_b) < 0 -> a),
       it lies on the segment [0, u_outer] and u_outer on the outward ray of u_inner.  Direction = sign of d/dt Im(ell_a - ell_b)
       at the zero = the sign of sin(arg u_a - arg u_b) just after the event (the track agent's "direction").
       Certified: EXCLUSION of every n (all integers: only the n with 2 pi n inside the certified range of Im(ell_a - ell_b) can
       vanish), or a UNIQUE ZERO with an enclosed time, a certified direction and |u_a| != |u_b| on the zero enclosure.
       (Distinctness of all critical values on the interval follows: u_a = u_b would force Im(ell_a - ell_b) in 2 pi Z and
       Re(ell_a - ell_b) = 0.)
   (B) TAUT STRINGS (the classes construction): obstacles j:n = ell_j + 2 pi i n (ALL j, ALL n in Z); a string = start vertex
       jo:nStart (not an obstacle for its own string), bend vertices j:n with sides (+1 = obstacle to the LEFT of the directed
       string), and the far end ef = log 50 + max_j Re ell_j + i pi k0.  The bend list is valid while
       (B1) no obstacle lies on any edge (closed segment) other than the edge's own end vertices   [else: INSERT event]
       (B2) at every non-hairpin bend the turn has the sign of its side                               [else: RELEASE event]
       (a hairpin bend, whose two neighbours are the same obstacle, has turn exactly pi and is structural).
       Crossing function of obstacle O and edge [A, B]: c = Im[(O - A) conj(B - A)] (zero iff collinear), foot numerator
       f = Re[(O - A) conj(B - A)], q = |B - A|^2; O is on the closed segment iff c = 0 and 0 <= f <= q.  Excluded on a piece if
       c != 0, or f < 0, or f > q on the whole piece; an insert event = a unique zero of c with 0 < f < q on its enclosure.
       Turn at bend k: T = Im[(V_{k+1} - V_k) conj(V_k - V_{k-1})]; valid iff side T > 0.
       All lifts n in Z are covered: an obstacle whose certified box misses the edge's bounding box cannot touch the edge.
   REVIEW v2 (agent synth, 30 Sep 2026; changes marked "v2"):
     (1) OWN START (item 4's finding, reviewers events/link): the start jo:nStart is an obstacle for every edge that does not end at it
         (edges e >= 2); the first edge still excludes it as one of its own end vertices.
     (2) LIFT ENUMERATION (attack C1): the lifts n with 2 pi n in a certified range [x, y] are enumerated with the pi ball
         (n from Floor[min(x/(2 piLo), x/(2 piHi))] - 1 to Ceiling[max(y/(2 piLo), y/(2 piHi))] + 1); the frozen divisor 6 skipped
         lifts once |x| or |y| exceeded about 133.
     (3) TURN-ZERO DIRECTION (events reviewer defect 3): a zero of the turn T at bend k is a release (cos > 0) or a hairpin passage
         (cos < 0) only if T had the sign of the side BEFORE it (dir = -side).  A zero with dir = side means the bend was NOT taut before
         the zero; it is reported as an event of type "tauten", which the job treats as an invalid bend list unless it is the turn zero
         of a bend the job itself has just inserted (that zero is expected: the new bend's turn equals minus the crossing function).
   REVIEW v3 (agent trule, 1 Oct 2026; changes marked "v3"): the rule for t* = 0.5019292 (Re ell_1 = Re ell_1', labels 4 and 5).
     (4) FAR END (VTEFarSpec, option "Far" of VTEString).  The far end is ef(s) = log 50 + max_j Re L_j(s) + i pi k0.  When the box test
         leaves exactly two candidate labels a, b (every other label's Re box lies below max(lower_a, lower_b)), the maximum is
         max(Re L_a, Re L_b) on the whole segment, and h = Re(L_a - L_b) decides it: VTCDecide certifies either a constant sign of h
         (no zero: the far label is certified unique on the whole segment, "unique by sign") or ONE zero s* in [zlo, zhi] with
         certified signs on both sides ("switch": label m1 on [-1/2, s*], m2 on [s*, 1/2]); anything else (undecided, two or more
         zeros, three or more candidates) is refused.  Only the LAST EDGE (last bend or start -> far end) and the LAST TURN (at the
         last bend) depend on the far end.  In the switch case every other condition is checked on the whole segment, and the last edge
         and last turn are checked with the far end of m1 on [sa, min(sb, zhi)] and with that of m2 on [max(sa, zlo), sb]; so on the
         zero's enclosure [zlo, zhi] both candidate far ends are checked, and there only exclusions are accepted (a last-edge or
         last-turn zero whose enclosure meets [zlo, zhi] is returned as undecided, i.e. refused).
     (5) SIMULTANEOUS INSERTS (VTESimulInsert, called by the job for a first-event group of k >= 2 inserts on ONE edge).  If the
         edge ends A, B and all obstacles O_i are lifts of exactly two labels a (the label of A) and b (checked from the ids), the
         two-label identity (E10) gives c_i = Im[(O_i - A) conj(B - A)] = 2 pi k_i Re(ell_b - ell_a) exactly, with the integer
         k_i = m2 e1 - m1 e2 computed from the ids (B - A = e1 (ell_b - ell_a) + 2 pi i m1, O_i - A = e2 (ell_b - ell_a) + 2 pi i m2).
         Certified: k_i != 0; ONE zero s* of x = Re(L_b - L_a) on the segment (VTCDecide), so every c_i vanishes exactly at s* and only
         there; 0 < f_i and f_i < q on the zero's enclosure (the obstacles lie inside the open edge at s* ), with pairwise disjoint foot
         ranges f_i/q (their order along the edge); side_i = sign(k_i) sign(x before s* ) = the sign of c_i before s*, which
         must agree with the side certified by crossDecide for every event, and every event's enclosure must meet [zlo, zhi].  *)

If[! MemberQ[$Packages, "VTCore`"], Global`pkgGet[DirectoryName[$InputFileName] <> "vt-core.wl"]];
BeginPackage["VTEvents`", {"VTArith`", "VTCore`"}];
VTEPrep::usage = "VTEPrep[Ls, sa, sb] = per-label boxes {reLo, reHi, imLo, imHi} of ell_j over the real segment [sa, sb].";
VTESameArg::usage = "VTESameArg[Ls, boxes, pairs, sa, sb] = <|events -> {..}, undecided -> {..}, nChecked|>.";
VTEString::usage = "VTEString[Ls, boxes, spec, bends, sa, sb, opts] = <|events, undecided, bad, nCross, nTurn, minClear|> for one string (spec = <|jo, nStart, k0|>, bends = {{{j, n}, side}..}); option \"Far\" -> Automatic (v2 box test) or a VTEFarSpec result (v3).";
VTEFarEnd::usage = "VTEFarEnd[Ls, boxes, k0] = TM of the far end or $Failed (max label not unique).";
VTEFarSpec::usage = "VTEFarSpec[Ls, boxes] = the far-end label on the segment [-1/2, 1/2]: <|type -> unique, label, by -> box | sign|>, <|type -> switch, pair, before, after, zlo, zhi, dir|> or <|type -> failed, why|> (v3).";
VTESimulInsert::usage = "VTESimulInsert[Ls, spec, bends, grp, sa, sb] = <|ok -> True, edge, labels, order, sides, k, zero, feet, hull|> or <|ok -> False, why|>: the two-label rule for k >= 2 simultaneous inserts on one edge (v3).";

Begin["`Private`"];
twoPiN[n_] := bScale[bPi[], 2 n];
piLo[] := Re[bPi[][[1]]] - bPi[][[2]]; piHi[] := Re[bPi[][[1]]] + bPi[][[2]];
VTEPrep[Ls_, sa_, sb_] := Table[Module[{re = VTCRange[VTCReTM[L], sa, sb], im = VTCRange[VTCImTM[L], sa, sb]}, {re[[1]], re[[2]], im[[1]], im[[2]]}], {L, Ls}];
obsTM[Ls_, {j_, n_}] := If[n == 0, Ls[[j]], tmAddBall[Ls[[j]], bScale[bPi[], 2 I n]]];
obsBox[boxes_, {j_, n_}] := Module[{b = boxes[[j]]}, {b[[1]], b[[2]], b[[3]] + Min[2 n piLo[], 2 n piHi[]], b[[4]] + Max[2 n piLo[], 2 n piHi[]]}];
(* v2: every integer n with 2 pi n in [x, y] for some pi in the pi ball lies in liftRange[x, y] (x/(2 pi) is monotone in pi) *)
liftRange[x_, y_] := {Floor[Min[x/(2 piLo[]), x/(2 piHi[])]] - 1, Ceiling[Max[y/(2 piLo[]), y/(2 piHi[])]] + 1};

(* ------------------------------ (A) same argument ------------------------------ *)
VTESameArg[Ls_, boxes_, pairs_, sa_, sb_] := Module[{events = {}, undec = {}, nChk = 0},
   Do[Module[{a = pr[[1]], b = pr[[2]], G, H, rg, nlo, nhi},
      G = tmSub[Ls[[a]], Ls[[b]]]; H = VTCImTM[G];
      rg = VTCRange[H, sa, sb];
      {nlo, nhi} = liftRange[rg[[1]], rg[[2]]];   (* v2: was Floor[rg1/6] - 1 .. Ceiling[rg2/6] + 1 *)
      Do[Module[{Hn, dec},
         If[Max[2 n piLo[], 2 n piHi[]] < rg[[1]] || Min[2 n piLo[], 2 n piHi[]] > rg[[2]], Continue[]];
         nChk++;
         Hn = tmAddBall[H, bScale[bPi[], -2 n]];
         dec = VTCDecide[Hn, sa, sb];
         If[dec["type"] === "undecided", AppendTo[undec, <|"pair" -> {a, b}, "n" -> n, "pieces" -> dec["undecided"]|>]];
         Do[Module[{reR = VTCRange[VTCReTM[G], z["slo"], z["shi"]]},
            AppendTo[events, <|"type" -> "sameArg", "pair" -> {a, b}, "n" -> n, "slo" -> z["slo"], "shi" -> z["shi"], "dir" -> z["dir"],
              "inner" -> Which[reR[[2]] < 0, a, reR[[1]] > 0, b, True, 0], "modCert" -> (reR[[2]] < 0 || reR[[1]] > 0)|>]], {z, dec["zeros"]}]],
       {n, nlo, nhi}]], {pr, pairs}];
   <|"events" -> events, "undecided" -> undec, "nChecked" -> nChk|>];

(* ------------------------------ far end ------------------------------ *)
$log50 := $log50 = bLogR[50];
VTEFarEnd[Ls_, boxes_, k0_] := Module[{js = Range[Length[Ls]], best, others},
   best = First[Ordering[boxes[[All, 2]], -1]];
   others = DeleteCases[js, best];
   If[! AllTrue[others, boxes[[#, 2]] < boxes[[best, 1]] &], Return[$Failed]];
   tmAddBall[VTCReTM[Ls[[best]]], bAdd[$log50, bScale[bPi[], I k0]]]];
(* v3: the far-end label on the decided segment [-1/2, 1/2] (see (4) in the header).  Candidates: the labels whose Re box reaches the
   largest lower bound M; every other label j has Re L_j <= hi_j < M <= max over the candidates of Re L, so the maximum over all labels is
   the maximum over the candidates.  One candidate: the v2 box test (same label as VTEFarEnd).  Two candidates a, b: h = Re(L_a - L_b) is
   an analytic Re-part TM (B4), VTCDecide on [-1/2, 1/2] certifies its sign pieces; the pieces tile the segment, so "excluded" with one
   sign = max label certified on the whole segment, one zero = the switch; the signs of the pieces before / after the zero piece are
   checked against the zero's direction (continuity: a sign change needs a zero). *)
VTEFarSpec[Ls_, boxes_] := Module[{nl = Length[Ls], M, cand, a, b, H, dec, sg, z, zp, before, after, okSides},
   M = Max[boxes[[All, 1]]];
   cand = Select[Range[nl], boxes[[#, 2]] >= M &];
   Which[
    Length[cand] == 1, <|"type" -> "unique", "label" -> cand[[1]], "by" -> "box"|>,
    Length[cand] != 2, <|"type" -> "failed", "why" -> "max label not unique (" <> ToString[Length[cand]] <> " candidates " <> ToString[cand] <> ")"|>,
    True,
    {a, b} = cand; H = VTCReTM[tmSub[Ls[[a]], Ls[[b]]]];
    dec = VTCDecide[H, -1/2, 1/2];
    Which[
     dec["type"] === "undecided", <|"type" -> "failed", "why" -> "max label ambiguous between " <> ToString[{a, b}] <> " and no certified zero of Re(L_a - L_b) (undecided)"|>,
     dec["type"] === "excluded",
      sg = Union[dec["pieces"][[All, 4]]];
      If[Length[sg] == 1 && MemberQ[{1, -1}, sg[[1]]], <|"type" -> "unique", "label" -> If[sg[[1]] > 0, a, b], "by" -> "sign", "pair" -> {a, b}|>,
       <|"type" -> "failed", "why" -> "max label ambiguous between " <> ToString[{a, b}] <> ": inconsistent signs " <> ToString[sg]|>],
     dec["type"] === "zero" && Length[dec["zeros"]] == 1,
      z = dec["zeros"][[1]]; zp = z["piece"];
      before = Select[dec["pieces"], #[[2]] <= zp[[1]] &]; after = Select[dec["pieces"], #[[1]] >= zp[[2]] &];
      okSides = Length[before] + Length[after] + 1 == Length[dec["pieces"]] && AllTrue[before, #[[4]] == -z["dir"] &] && AllTrue[after, #[[4]] == z["dir"] &];
      If[! okSides, <|"type" -> "failed", "why" -> "max label switch between " <> ToString[{a, b}] <> ": piece signs inconsistent with the zero"|>,
       (* h = Re(L_a - L_b) increasing (dir = 1): h < 0 before, so b is the maximum before s* and a after *)
       <|"type" -> "switch", "pair" -> {a, b}, "before" -> If[z["dir"] == 1, b, a], "after" -> If[z["dir"] == 1, a, b], "zlo" -> z["slo"], "zhi" -> z["shi"], "dir" -> z["dir"]|>],
     True, <|"type" -> "failed", "why" -> "max label ambiguous between " <> ToString[{a, b}] <> ": " <> ToString[Length[dec["zeros"]]] <> " zeros of Re(L_a - L_b) (one switch is supported)"|>]]];

(* ------------------------------ (B) strings ------------------------------ *)
(* combined crossing decision on [sa, sb] *)
crossDecide[Hc_, F_, FQ_, sa0_, sb0_, maxD_] := Module[{stack = {{sa0, sb0, 0}}, events = {}, undec = {}, minAbs = Infinity},
   While[stack =!= {},
    Module[{sa, sb, d, rc, rf, rq},
     {sa, sb, d} = First[stack]; stack = Rest[stack];
     rc = VTCRange[Hc, sa, sb];
     If[rc[[1]] > 0 || rc[[2]] < 0, minAbs = Min[minAbs, Min[Abs[rc]]]; Continue[]];
     rf = VTCRange[F, sa, sb]; If[rf[[2]] < 0, Continue[]];
     rq = VTCRange[FQ, sa, sb]; If[rq[[1]] > 0, Continue[]];
     Module[{dec = VTCDecide[Hc, sa, sb, "MaxDepth" -> 0]},
      If[dec["type"] === "zero" && Length[dec["zeros"]] == 1,
       Module[{z = dec["zeros"][[1]], zf, zq},
        zf = VTCRange[F, z["slo"], z["shi"]]; zq = VTCRange[FQ, z["slo"], z["shi"]];
        Which[
         zf[[1]] > 0 && zq[[2]] < 0, AppendTo[events, <|"slo" -> z["slo"], "shi" -> z["shi"], "sideBefore" -> -z["dir"]|>]; Continue[],
         zf[[2]] < 0 || zq[[1]] > 0, Continue[],
         True, Null]]]];
     If[d < maxD, stack = Join[{{sa, (sa + sb)/2, d + 1}, {(sa + sb)/2, sb, d + 1}}, stack], AppendTo[undec, {sa, sb}]]]];
   <|"events" -> events, "undecided" -> undec, "minAbs" -> minAbs|>];
Options[VTEString] = {"MaxDepth" -> 8, "NRange" -> 6, "Far" -> Automatic};   (* v3: "Far" *)
(* v3: the v2 body of VTEString, with the far end of a GIVEN label m and a selection of the conditions:
   which = "all" (every edge and turn: the v2 computation), "nonfar" (the edges and turns that do not involve the far end: edges
   1..nb, turns 1..nb-1), "far" (the last edge nb + 1 and the last turn nb).  With m = the v2 label (the maximum upper box bound) and
   which = "all" the computation is the v2 one, operation by operation. *)
stringPart[Ls_, boxes_, spec_, bends_, sa_, sb_, m_, which_, maxD_] := Module[{jo = spec["jo"], ns = spec["nStart"], k0 = spec["k0"], nb = Length[bends], vIds, vTM, vBox,
    ef, events = {}, undec = {}, bad = {}, nCross = 0, nTurn = 0, minClear = Infinity, nlab = Length[Ls], eRange, kRange},
   ef = tmAddBall[VTCReTM[Ls[[m]]], bAdd[$log50, bScale[bPi[], I k0]]];   (* v3: = VTEFarEnd's TM when m is its label *)
   vIds = Join[{{jo, ns}}, bends[[All, 1]], {"far"}];
   vTM = Join[{obsTM[Ls, {jo, ns}]}, obsTM[Ls, #] & /@ bends[[All, 1]], {ef}];
   vBox = Join[{obsBox[boxes, {jo, ns}]}, obsBox[boxes, #] & /@ bends[[All, 1]],
     {Module[{b = boxes[[m]], l50 = $log50}, {b[[1]] + Re[l50[[1]]] - l50[[2]], b[[2]] + Re[l50[[1]]] + l50[[2]], k0 piLo[] - 10^-30, k0 piHi[] + 10^-30}]}];   (* v3: label m *)
   eRange = Switch[which, "all", Range[1, nb + 1], "nonfar", Range[1, nb], "far", {nb + 1}];   (* v3 *)
   kRange = Switch[which, "all", Range[1, nb], "nonfar", Range[1, nb - 1], "far", If[nb >= 1, {nb}, {}]];   (* v3 *)
   (* (B1) crossings *)
   Do[Module[{A = vTM[[e]], B = vTM[[e + 1]], BmA, conjBmA, Q, eb, endIds, cands},
      eb = {Min[vBox[[e, 1]], vBox[[e + 1, 1]]], Max[vBox[[e, 2]], vBox[[e + 1, 2]]], Min[vBox[[e, 3]], vBox[[e + 1, 3]]], Max[vBox[[e, 4]], vBox[[e + 1, 4]]]};
      endIds = Cases[{vIds[[e]], vIds[[e + 1]]}, {_, _}];
      cands = Flatten[Table[Module[{b = boxes[[j]], nlo, nhi},
          {nlo, nhi} = liftRange[eb[[3]] - b[[4]], eb[[4]] - b[[3]]];   (* v2: was the divisor 6 *)
          Table[{j, n}, {n, nlo, nhi}]], {j, nlab}], 1];
      cands = Select[cands, ! MemberQ[endIds, #] &];   (* v2 OWN START: was "# =!= {jo, ns} && ..." (the start excluded from every edge) *)
      cands = Select[cands, Module[{ob = obsBox[boxes, #]}, ! (ob[[2]] < eb[[1]] || ob[[1]] > eb[[2]] || ob[[4]] < eb[[3]] || ob[[3]] > eb[[4]])] &];
      If[cands =!= {},
       BmA = tmSub[B, A]; conjBmA = tmConj[BmA]; Q = VTCReTM[tmMul[BmA, conjBmA]]];
      Do[Module[{O = obsTM[Ls, id], OmA, prod, Hc, F, FQ, dec},
         nCross++;
         OmA = tmSub[O, A]; prod = tmMul[OmA, conjBmA];
         Hc = VTCImTM[prod]; F = VTCReTM[prod]; FQ = tmSub[F, Q];
         dec = crossDecide[Hc, F, FQ, sa, sb, maxD];
         minClear = Min[minClear, dec["minAbs"]];
         Do[AppendTo[events, <|"type" -> "insert", "edge" -> e, "obstacle" -> id, "side" -> ev["sideBefore"], "slo" -> ev["slo"], "shi" -> ev["shi"]|>], {ev, dec["events"]}];
         Do[AppendTo[undec, <|"type" -> "cross", "edge" -> e, "obstacle" -> id, "piece" -> u|>], {u, dec["undecided"]}]], {id, cands}]],
     {e, eRange}];   (* v3: was {e, 1, nb + 1} *)
   (* (B2) turns *)
   Do[If[vIds[[k]] =!= vIds[[k + 2]],
      Module[{T, Dt, prodT, dec, side = bends[[k, 2]]},
       nTurn++;
       prodT = tmMul[tmSub[vTM[[k + 2]], vTM[[k + 1]]], tmConj[tmSub[vTM[[k + 1]], vTM[[k]]]]];
       T = VTCImTM[prodT]; Dt = VTCReTM[prodT];     (* T = |e1||e2| sin(turn), Dt = |e1||e2| cos(turn) *)
       dec = VTCDecide[T, sa, sb, "MaxDepth" -> maxD];
       Do[Which[p[[3]] === "excluded" || p[[3]] === "excluded-monotone", If[p[[4]] != side, AppendTo[bad, <|"bend" -> k, "piece" -> p[[1 ;; 2]], "sign" -> p[[4]]|>]],
         p[[3]] === "undecided", AppendTo[undec, <|"type" -> "turn", "bend" -> k, "piece" -> p[[1 ;; 2]]|>]], {p, dec["pieces"]}];
       (* a zero of T is a RELEASE (straightening) when cos(turn) > 0; when cos(turn) < 0 it is a HAIRPIN passage (turn through pi), which
          coincides with a neighbour of the bend crossing the adjacent edge (the crossing function of that obstacle equals T identically) *)
       Do[Module[{rD = VTCRange[Dt, z["slo"], z["shi"]]},
          Which[
           (* v2: T went from -side to +side: the bend was not taut before this zero *)
           z["dir"] == side, AppendTo[events, <|"type" -> "tauten", "bend" -> k, "obstacle" -> bends[[k, 1]], "side" -> side, "slo" -> z["slo"], "shi" -> z["shi"], "dir" -> z["dir"]|>],
           rD[[1]] > 0, AppendTo[events, <|"type" -> "release", "bend" -> k, "obstacle" -> bends[[k, 1]], "side" -> side, "slo" -> z["slo"], "shi" -> z["shi"], "dir" -> z["dir"]|>],
           rD[[2]] < 0, AppendTo[events, <|"type" -> "hairpin", "bend" -> k, "obstacle" -> bends[[k, 1]], "prevId" -> vIds[[k]], "nextId" -> vIds[[k + 2]], "side" -> side, "slo" -> z["slo"], "shi" -> z["shi"], "dir" -> z["dir"]|>],
           True, AppendTo[undec, <|"type" -> "turn-zero cos undecided", "bend" -> k, "piece" -> {z["slo"], z["shi"]}|>]]], {z, dec["zeros"]}]]],
     {k, kRange}];   (* v3: was {k, 1, nb} *)
   <|"events" -> events, "undecided" -> undec, "bad" -> bad, "nCross" -> nCross, "nTurn" -> nTurn, "minClear" -> minClear|>];
(* v3: in the switch case, a zero of the last edge or of the last turn whose enclosure meets the switch enclosure [zlo, zhi] is refused
   (returned as undecided): on [zlo, zhi] only exclusions are accepted, for both candidate far ends *)
flagSwitch[p_, zlo_, zhi_] := Module[{hit = Select[p["events"], #["slo"] <= zhi && #["shi"] >= zlo &]},
   Join[p, <|"events" -> Select[p["events"], ! (#["slo"] <= zhi && #["shi"] >= zlo) &],
     "undecided" -> Join[p["undecided"], Map[<|"type" -> "far-end switch: a zero of the last edge or last turn meets the switch enclosure", "event" -> KeyTake[#, {"type", "edge", "bend", "obstacle", "slo", "shi"}]|> &, hit]]|>]];
VTEString[Ls_, boxes_, spec_, bends_, sa_, sb_, OptionsPattern[]] := Module[{far = OptionValue["Far"], maxD = OptionValue["MaxDepth"], parts, zlo, zhi,
    failRes = <|"events" -> {}, "bad" -> {}, "nCross" -> 0, "nTurn" -> 0, "minClear" -> 0|>},
   Which[
    far === Automatic,   (* the v2 behaviour: the far end of VTEFarEnd's label (box test), or the v2 failure *)
     If[VTEFarEnd[Ls, boxes, spec["k0"]] === $Failed, Return[Append[failRes, "undecided" -> {"far end: max label not unique"}]]];
     parts = {stringPart[Ls, boxes, spec, bends, sa, sb, First[Ordering[boxes[[All, 2]], -1]], "all", maxD]},
    AssociationQ[far] && far["type"] === "unique",   (* v3: unique far label (by the box test or by the certified sign) *)
     parts = {stringPart[Ls, boxes, spec, bends, sa, sb, far["label"], "all", maxD]},
    AssociationQ[far] && far["type"] === "switch",   (* v3: the far label switches from far["before"] to far["after"] at s* in [zlo, zhi] *)
     {zlo, zhi} = {far["zlo"], far["zhi"]};
     parts = {stringPart[Ls, boxes, spec, bends, sa, sb, far["before"], "nonfar", maxD]};
     If[sa <= Min[sb, zhi], AppendTo[parts, flagSwitch[stringPart[Ls, boxes, spec, bends, sa, Min[sb, zhi], far["before"], "far", maxD], zlo, zhi]]];
     If[Max[sa, zlo] <= sb, AppendTo[parts, flagSwitch[stringPart[Ls, boxes, spec, bends, Max[sa, zlo], sb, far["after"], "far", maxD], zlo, zhi]]],
    True, Return[Append[failRes, "undecided" -> {"far end: " <> If[AssociationQ[far], ToString[Lookup[far, "why", far]], "invalid far specification"]}]]];
   <|"events" -> SortBy[Join @@ parts[[All, "events"]], #["slo"] &], "undecided" -> Join @@ parts[[All, "undecided"]], "bad" -> Join @@ parts[[All, "bad"]],
     "nCross" -> Total[parts[[All, "nCross"]]], "nTurn" -> Total[parts[[All, "nTurn"]]], "minClear" -> N[Min[parts[[All, "minClear"]]]]|>];

(* ------------------------------ v3: simultaneous inserts (two-label rule) ------------------------------ *)
(* grp = the first-event group of VTEString on [sa, sb] for the list bends: k >= 2 events of type insert on ONE edge e (see (5) in the header).
   Every point P among A = vertex e, B = vertex e + 1 and the obstacles O_i is P = ell_a + eps_P (ell_b - ell_a) + 2 pi i n_P with
   eps_P = 0 (label a) or 1 (label b); hence B - A = e1 delta + 2 pi i m1, O_i - A = e2 delta + 2 pi i m2 (delta = ell_b - ell_a) and
   c_i = Im[(O_i - A) conj(B - A)] = 2 pi (m2 e1 - m1 e2) Re(delta) for every t (E10). *)
VTESimulInsert[Ls_, spec_, bends_, grp_, sa_, sb_] := Catch[Module[{vIds, e, idA, idB, obs, labs, a, b, eps, e1, m1, k, X, dec, z, zp, before, after, sides,
    A, B, BmA, conjBmA, Q, rq, feet, ord, hull, fail},
   fail[why_] := Throw[<|"ok" -> False, "why" -> why|>, "vteSimul"];
   If[Length[grp] < 2, fail["fewer than two events"]];
   If[! AllTrue[grp, #["type"] === "insert" &], fail["the group is not made of inserts only: " <> ToString[grp[[All, "type"]]]]];
   If[Length[Union[grp[[All, "edge"]]]] != 1, fail["the inserts are on more than one edge: " <> ToString[grp[[All, "edge"]]]]];
   e = grp[[1, "edge"]];
   vIds = Join[{{spec["jo"], spec["nStart"]}}, bends[[All, 1]], {"far"}];
   If[! (1 <= e <= Length[vIds] - 1), fail["edge index out of range"]];
   idA = vIds[[e]]; idB = vIds[[e + 1]]; obs = grp[[All, "obstacle"]];
   If[! AllTrue[Join[{idA, idB}, obs], MatchQ[#, {_Integer, _Integer}] &], fail["an edge end or an obstacle is not a lift j:n (e.g. the far end): " <> ToString[{idA, idB, obs}]]];
   If[! DuplicateFreeQ[Join[{idA, idB}, obs]], fail["repeated vertex/obstacle ids " <> ToString[{idA, idB, obs}]]];
   labs = Union[Join[{idA, idB}, obs][[All, 1]]];
   If[Length[labs] != 2, fail["the edge ends and obstacles are not lifts of exactly two labels: labels " <> ToString[labs] <> " in " <> ToString[{idA, idB, obs}]]];
   a = idA[[1]]; b = First[DeleteCases[labs, a]];
   eps[id_] := If[id[[1]] === a, 0, 1];
   e1 = eps[idB] - eps[idA]; m1 = idB[[2]] - idA[[2]];
   k = Table[(o[[2]] - idA[[2]]) e1 - m1 (eps[o] - eps[idA]), {o, obs}];   (* c_i = 2 pi k_i Re(ell_b - ell_a), exact integers *)
   If[MemberQ[k, 0], fail["k_i = 0 (obstacle on the line through the edge for all t): " <> ToString[Pick[obs, k, 0]]]];
   (* the one zero s* of x = Re(L_b - L_a) on [sa, sb]; signs of the pieces checked against its direction *)
   X = VTCReTM[tmSub[Ls[[b]], Ls[[a]]]];
   dec = VTCDecide[X, sa, sb];
   If[! (dec["type"] === "zero" && Length[dec["zeros"]] == 1), fail["Re(ell_b - ell_a): no unique certified zero on the segment (" <> dec["type"] <> ", " <> ToString[Length[dec["zeros"]]] <> " zeros)"]];
   z = dec["zeros"][[1]]; zp = z["piece"];
   before = Select[dec["pieces"], #[[2]] <= zp[[1]] &]; after = Select[dec["pieces"], #[[1]] >= zp[[2]] &];
   If[! (Length[before] + Length[after] + 1 == Length[dec["pieces"]] && AllTrue[before, #[[4]] == -z["dir"] &] && AllTrue[after, #[[4]] == z["dir"] &]),
    fail["Re(ell_b - ell_a): piece signs inconsistent with the zero"]];
   sides = Sign[k] (-z["dir"]);    (* sign of c_i on [sa, s* ): sign(k_i) times the sign of x before its zero *)
   (* consistency with crossDecide (both certified): every event's zero enclosure meets [zlo, zhi], and its side is side_i *)
   If[! AllTrue[Range[Length[grp]], grp[[#, "slo"]] <= z["shi"] && grp[[#, "shi"]] >= z["slo"] &], fail["an insert's enclosure misses the zero of Re(ell_b - ell_a)"]];
   If[grp[[All, "side"]] =!= sides, fail["the sides certified by crossDecide " <> ToString[grp[[All, "side"]]] <> " differ from sign(k_i) sign(x before) " <> ToString[sides]]];
   (* feet on the zero's enclosure: 0 < f_i < q, foot ranges f_i/q pairwise disjoint *)
   A = obsTM[Ls, idA]; B = obsTM[Ls, idB];
   BmA = tmSub[B, A]; conjBmA = tmConj[BmA]; Q = VTCReTM[tmMul[BmA, conjBmA]];
   rq = VTCRange[Q, z["slo"], z["shi"]];
   If[! (rq[[1]] > 0), fail["q = |B - A|^2 not certified positive on the zero's enclosure"]];
   feet = Table[Module[{F = VTCReTM[tmMul[tmSub[obsTM[Ls, o], A], conjBmA]], rf, rfq},
      rf = VTCRange[F, z["slo"], z["shi"]]; rfq = VTCRange[tmSub[F, Q], z["slo"], z["shi"]];
      If[! (rf[[1]] > 0 && rfq[[2]] < 0), fail["the foot of " <> ToString[o] <> " is not certified inside (0, q) on the zero's enclosure"]];
      {rf[[1]]/rq[[2]], rf[[2]]/rq[[1]]}], {o, obs}];
   ord = Ordering[feet[[All, 1]]];
   If[! AllTrue[Range[Length[ord] - 1], feet[[ord[[#]], 2]] < feet[[ord[[# + 1]], 1]] &], fail["the foot ranges f_i/q are not pairwise disjoint: " <> ToString[N[feet]]]];
   hull = {Min[grp[[All, "slo"]]], Max[grp[[All, "shi"]]]};
   <|"ok" -> True, "edge" -> e, "labels" -> {a, b}, "order" -> obs[[ord]], "sides" -> sides[[ord]], "k" -> k[[ord]], "zero" -> {z["slo"], z["shi"]}, "dirX" -> z["dir"],
     "feet" -> N[feet[[ord]], 12], "hull" -> hull|>], "vteSimul"];

End[];
EndPackage[];
