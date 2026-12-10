(* rep-lib.wl -- agent w5-rep (E7 large radius, workflow 5, stage D part 2), 7 Oct 2026.
   Shared definitions for rep-a.wls (the canonical representatives and their machine-checked facts) and rep-b.wls (the certified
   inequalities: obstacle distances from the split lines, the deviation bounds of the positions for t >= 8, and the constants of MAJOR-1).
   Conventions (LR7/b, LR7C23, LR7D4): Y := Im ell / pi; levels L := Re ell / t; regions 0..7 = C, E2&E1, E4&E5, p1, p7, E5&E6, band, p6;
   lines 0..6 = S0, S1, S2, S3, S4, 113, 116 (line j separates region j and region j + 1).  The symbols S0, .., S4 are the split points
   (chosen later, inside the windows).  Heights of runs: A1 and A3 gap n: phase + 2n; A2 gap n: phase + 2n + 1; a critical value (start or
   C-turn lift) {lead, label}: lead = y_label + 2n, true height lead + Im(psi + theta)/pi.
   Exact rational arithmetic in every decision; no floating-point number decides anything. *)

proj = Global`pkgVProj;
lr7 = proj <> "/work/route2e7/lr7";
lr7c1 = proj <> "/work/route2e7/lr7c1";
lr7c23 = proj <> "/work/route2e7/lr7c23";
lr7d4 = proj <> "/work/route2e7/lr7d4";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; T0lib = AbsoluteTime[];
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, d_] := Module[{ok = TrueQ[d]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, "   [", Round[AbsoluteTime[] - T0lib, 0.1], " s]"]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
nd[x_, k_: 6] := ToString[NumberForm[N[x, 20], k]];
sci[x_] := Module[{v = N[Abs[x], 20], ex}, If[v == 0, "0", ex = Floor[Log10[v]];
    If[x < 0, "-", ""] <> ToString[NumberForm[v/10^ex, {4, 3}]] <> "e" <> ToString[ex]]];

(* ---------------- inputs ---------------- *)
fType = lr7c23 <> "/c3-asm/data/asm-type.m";
fAsm = lr7c23 <> "/c3-asm/data/asm.m";
fLink = lr7c23 <> "/c2-link/data/link.m";
fStab2 = lr7c23 <> "/c3-two/data/stab-two.m";
fEnc = lr7c1 <> "/c1-asm/data/e7-enclosures-compact-t5.m";
fBook = lr7 <> "/b/data/b-book-a.m";
fCorn = lr7 <> "/a1/e7-corners.m";
fLocC = lr7d4 <> "/d3-node/data/local-C.m";
fLocB = lr7d4 <> "/d3-node/data/local-base.m";
fGrp = proj <> "/scripts/data/e7/e7-group-data.m";
inputFiles = {fType, fAsm, fLink, fStab2, fEnc, fBook, fCorn, fLocC, fLocB, fGrp};
expectedSha = <|fType -> None, fAsm -> None, fLink -> "74aff590292dc2f7f6682ed2b004a7cea7d0a4efd914e63a371703acf450e742",
   fLocC -> "955bbaa55a83460ee2a9b1aa48d6ec2d94319920b87468975d661ede3c09a125",
   fLocB -> "a2c3de093a424cd34570c7e2b0b6b0a116a005fe0a21e70025a2aa286907148e"|>;
at = Global`pkgGet[fType]; asm = Global`pkgGet[fAsm]; lk = Global`pkgGet[fLink]; st2 = Global`pkgGet[fStab2]; enc = Global`pkgGet[fEnc]; bk = Global`pkgGet[fBook]; cornTab = Global`pkgGet[fCorn];
locC = Global`pkgGet[fLocC]; locB = Global`pkgGet[fLocB]; grp = Global`pkgGet[fGrp];
Cart = "Cart" /. grp; dimsIrr = "dims" /. grp; irrNames = "irrNames" /. grp;
labels = {"1", "1'", "2", "2'", "2''", "3", "3'", "4"};          (* R(q)'s column order, as LR7/b *)
dimOf = AssociationThread[irrNames -> dimsIrr];

(* ---------------- certified elementary constants ---------------- *)
expLow[x_, n_] := Sum[x^k/k!, {k, 0, n}];                              (* <= e^x for x >= 0 *)
atanhLow[x_, n_] := Sum[x^(2 k + 1)/(2 k + 1), {k, 0, n}];            (* 0 < x < 1 *)
atanhUp[x_, n_] := atanhLow[x, n] + x^(2 n + 3)/((2 n + 3) (1 - x^2));
atanAlt[x_, n_] := Sum[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, n}];      (* n even: upper bound, n odd: lower bound, 0 < x < 1 *)
rDown[x_, d_] := Floor[x 10^d]/10^d; rUp[x_, d_] := Ceiling[x 10^d]/10^d;
piLow = rDown[16 atanAlt[1/5, 21] - 4 atanAlt[1/239, 6], 15];
piUp = rUp[16 atanAlt[1/5, 20] - 4 atanAlt[1/239, 7], 15];
log2Low = rDown[2 atanhLow[1/3, 30], 15]; log2Up = rUp[2 atanhUp[1/3, 30], 15];
log32Low = rDown[2 atanhLow[1/5, 25], 15]; log32Up = rUp[2 atanhUp[1/5, 25], 15];       (* log(3/2) *)
log3Low = log2Low + log32Low; log3Up = log2Up + log32Up;
logBox = <|"log4" -> {2 log2Low, 2 log2Up}, "log27/4" -> {3 log3Low - 2 log2Up, 3 log3Up - 2 log2Low},
   "log256/27" -> {8 log2Low - 3 log3Up, 8 log2Up - 3 log3Low}|>;
sqrt2Up = 14142136/10^7; sqrt6Low = 24494897/10^7;
sinPi12Low = (sqrt6Low - sqrt2Up)/4;                                   (* sin(pi/12) = (sqrt 6 - sqrt 2)/4 *)
s8 = 18317/1000000;                                                    (* >= e^{-4} = e^{-t/2} at t = 8, certified in the scripts *)

(* ---------------- corners, labels, regions ---------------- *)
cornerNames = {"C", "E2&E1", "E4&E5", "p1", "p7", "E5&E6", "p6"};
cLevel = <|"C" -> 102, "E2&E1" -> 103, "E4&E5" -> 104, "p1" -> 105, "p7" -> 107, "E5&E6" -> 110, "p6" -> 122|>;
cType = <|"C" -> "C", "E2&E1" -> "A1", "E4&E5" -> "A1", "p1" -> "A2", "p7" -> "A1", "E5&E6" -> "A2", "p6" -> "A3"|>;
cPhase = <|"C" -> -67/12, "E2&E1" -> -137/24, "E4&E5" -> -137/24, "p1" -> -47/8, "p7" -> -17/3, "E5&E6" -> -47/8, "p6" -> -6|>;
cArg = <|"C" -> 0, "E2&E1" -> 1, "E4&E5" -> 1, "p1" -> 0, "p7" -> 1, "E5&E6" -> 0, "p6" -> 1|>;   (* arg(lambda*_p)/pi of log lambda*_can *)
cRegion = <|"C" -> 0, "E2&E1" -> 1, "E4&E5" -> 2, "p1" -> 3, "p7" -> 4, "E5&E6" -> 5, "p6" -> 7|>;
cWp = <|"C" -> {3}, "E2&E1" -> {2}, "E4&E5" -> {4}, "p1" -> {1, 2}, "p7" -> {7}, "E5&E6" -> {5, 4}, "p6" -> {6, 5, 4}|>;
cPuiseux = <|"C" -> {1, 1}, "E2&E1" -> {1, 1/2}, "E4&E5" -> {1, 1/2}, "p1" -> {1/2, 1/3}, "p7" -> {1, 1/2}, "E5&E6" -> {1/2, 1/3}, "p6" -> {1/3, 1/4}|>;
labelCorner = <|"1" -> "C", "4" -> "C", "3" -> "E2&E1", "3'" -> "E4&E5", "2" -> "p1", "2''" -> "p7", "2'" -> "E5&E6", "1'" -> "p6"|>;
cLabels = <|"C" -> {"1", "4"}, "E2&E1" -> {"3"}, "E4&E5" -> {"3'"}, "p1" -> {"2"}, "p7" -> {"2''"}, "E5&E6" -> {"2'"}, "p6" -> {"1'"}|>;
cornerOf[c_String] := If[MemberQ[{"C+", "C-"}, c], "C", c];
regionName = {"C", "E2&E1", "E4&E5", "p1", "p7", "E5&E6", "band", "p6"};
rName[R_] := regionName[[R + 1]];
regionCorner[R_] := If[R == 6, None, regionName[[R + 1]]];
lineSym = {Global`S0, Global`S1, Global`S2, Global`S3, Global`S4, 113, 116};
lineOf[j_] := lineSym[[j + 1]];                                         (* j = 0 .. 6 *)
regionLo[R_] := If[R == 0, -Infinity, lineOf[R - 1]];
regionHi[R_] := If[R == 7, Infinity, lineOf[R]];
(* the admissible windows of LR7D4/d3-asm section 3.3 (exact) and the two handover windows *)
windowsD3 = <|"S0" -> {"closed", 102 + 1/4, 102 + 7/12}, "S1" -> {"open-closed", 103, 103 + 11/16}, "S2" -> {"open", 104, 105},
   "S3" -> {"open", 105, 107}, "S4" -> {"open", 107, 110}|>;
handoverD3 = <|"cubic E2&E1 -> p1" -> {103 + 7/64, 103 + 11/16}, "quartic E4&E5 -> E5&E6 (Tier S)" -> {104 + 5/32, 106 + 43/64},
   "quartic E5&E6 -> band" -> 113, "quartic band -> p6" -> 116|>;
yOf = lk["y"]; NOf = lk["N"]; lOf = asm["l"];        (* positions: ell_b = L t + l_b + i pi y_b + psi_b + theta_b *)

(* ---------------- heights ---------------- *)
gapY[c_, n_] := cPhase[c] + 2 n + If[cType[c] === "A2", 1, 0];
critY[b_, n_] := {yOf[b] + 2 n, b};                                    (* {lead, label}: the true height adds Im(psi_b + theta_b)/pi *)
exactY[y_] := {y, None};
yLead[Y_] := Y[[1]];

(* ---------------- the deviation bounds dbar_b >= sup_{t >= 8} |psi_b + theta_b| ---------------- *)
Ups[x_] := x/(1 - x);
(* triangle inequality term by term: every term of c_b along the path is (rational) x (unit-modulus exponential) x s^k *)
cbarPoly[b_] := Module[{e = Expand[enc["cAlongPathS"][b]], terms},
   terms = If[Head[e] === Plus, List @@ e, {e}];
   Expand[Total[Table[Module[{k = Exponent[tm, Global`s], cf}, cf = tm/Global`s^k; Abs[cf] Global`s^k], {tm, terms}]]]];
EpolyOf[b_] := enc["Epoly"][b];
dbarAt[b_, sv_] := Module[{cb = cbarPoly[b] /. Global`s -> sv, Ev = EpolyOf[b] /. Global`s -> sv},
   Ups[cb] + If[labelCorner[b] === "C", 2 Ups[sv], 0] + Ev];
dbarUp[b_] := rUp[dbarAt[b, s8], 12];

(* ---------------- distances of the obstacles from the bounding lines of their region ---------------- *)
(* l_b <= 0 for every label; |l_b| enclosed by the certified logarithms *)
lAbsBox = <|"1" -> {0, 0}, "4" -> {0, 0}, "3" -> logBox["log4"], "3'" -> logBox["log4"], "2''" -> logBox["log4"],
   "2" -> logBox["log27/4"], "2'" -> logBox["log27/4"], "1'" -> logBox["log256/27"]|>;
(* line S below the corner level: Re ell_b - S t >= (L_p - S) t - |l_b| - dbar_b;  line S above: S t - Re ell_b >= (S - L_p) t + |l_b| - dbar_b *)
distLo[b_, S_, tt_] := (cLevel[labelCorner[b]] - S) tt - lAbsBox[b][[2]] - dbarUp[b];
distHi[b_, S_, tt_] := (S - cLevel[labelCorner[b]]) tt + lAbsBox[b][[1]] - dbarUp[b];
distanceTable[] := Flatten[Table[Module[{R = cRegion[c]},
     Table[{If[R > 0, <|"corner" -> c, "label" -> b, "side" -> "lo", "lineIndex" -> R - 1, "line" -> lineOf[R - 1],
         "bound" -> distLo[b, lineOf[R - 1], Global`t]|>, Nothing],
       If[R < 7, <|"corner" -> c, "label" -> b, "side" -> "hi", "lineIndex" -> R, "line" -> lineOf[R],
         "bound" -> distHi[b, lineOf[R], Global`t]|>, Nothing]}, {b, cLabels[c]}]], {c, cornerNames}]];

(* ---------------- events from the certified type (asm-type.m) ---------------- *)
gapBelow[c_, k_] := If[cType[c] === "A2", k - 1, k];
gapAbove[c_, k_] := If[cType[c] === "A2", k, k + 1];
gapOnSide[c_, k_, side_, d_] := If[side d == 1, gapBelow[c, k], gapAbove[c, k]];   (* side d = 1: the obstacle lies above the string *)
otherGap[c_, k_, g_] := If[g == gapBelow[c, k], gapAbove[c, k], gapBelow[c, k]];
vertexEvents[v_] := Switch[v["type"],
   "Cturn", {<|"kind" -> "cturn", "corner" -> "C", "k" -> v["k"], "dir" -> 0, "id" -> v["id"], "side" -> v["side"], "cw" -> v["cw"],
      "hairpin" -> v["hairpin"], "dIn" -> v["dIn"], "dOut" -> v["dOut"]|>},
   "Uturn", Module[{g1 = gapOnSide[v["corner"], v["k"], v["side"], v["dIn"]]},
     {<|"kind" -> "uturn1", "corner" -> v["corner"], "gap" -> g1, "dir" -> v["dIn"], "id" -> v["id"], "side" -> v["side"], "k" -> v["k"],
        "hairpin" -> v["hairpin"]|>,
      <|"kind" -> "uturn2", "corner" -> v["corner"], "gap" -> otherGap[v["corner"], v["k"], g1], "dir" -> v["dOut"], "id" -> v["id"],
        "side" -> v["side"], "k" -> v["k"], "hairpin" -> v["hairpin"]|>}],
   "pass", {<|"kind" -> "pass", "corner" -> v["corner"], "gap" -> gapOnSide[v["corner"], v["k"], v["side"], v["dIn"]], "dir" -> v["dIn"],
      "id" -> v["id"], "side" -> v["side"], "k" -> v["k"]|>},
   _, {<|"kind" -> "UNKNOWN"|>}];
evFromType[b_, typeAssoc_] := Module[{ty = typeAssoc[b], st, edges, verts, evs = {}},
   st = ty["start"]; edges = ty["edges"]; verts = ty["verts"];
   AppendTo[evs, <|"kind" -> "start", "corner" -> cornerOf[st["corner"]], "cornerRaw" -> st["corner"], "k" -> st["k"],
      "dir" -> If[st["dir"] === "out", 1, -1], "id" -> st["id"]|>];
   Do[Do[AppendTo[evs, <|"kind" -> "cross", "corner" -> cr["corner"], "gap" -> cr["gap"], "dir" -> edges[[i]]["dir"],
        "label" -> cr["label"], "nBelow" -> cr["nBelow"]|>], {cr, edges[[i]]["crossings"]}];
    If[i <= Length[verts], evs = Join[evs, vertexEvents[verts[[i]]]]], {i, Length[edges]}];
   MapIndexed[Append[#1, "i" -> First[#2]] &, evs]];
(* the event lists of LR7/b (b-book-a.m): {kind, corner, n or k, dir or unit, root before (or eps), value, root after} *)
bkKey[e_] := Switch[e[[1]],
   "start(out)", {"start", cornerOf[e[[2]]], e[[3]], 1},
   "start(in)", {"start", cornerOf[e[[2]]], e[[3]], -1},
   "cross", {"cross", e[[2]], e[[3]], If[e[[4]] === "up", 1, -1]},
   "Uturn", {"uturn", e[[2]], e[[3]], If[e[[4]] === "up", 1, -1]},
   "pass", {"pass", e[[2]], e[[3]], If[e[[4]] === "up", 1, -1]},
   "Cturn" | "Cturn(cw)", {"cturn", "C", e[[3]], 0},
   _, {"UNKNOWN"}];
myKey[e_] := {Switch[e["kind"], "uturn1" | "uturn2", "uturn", _, e["kind"]], e["corner"], If[KeyExistsQ[e, "gap"], e["gap"], e["k"]], e["dir"]};
attachBook[evs_, b_] := Module[{be = bk["events"][b]},
   Table[Module[{e = evs[[i]], x = be[[i]]},
     Join[e, <|"rootBefore" -> If[e["kind"] === "start", None, x[[5]]], "rootAfter" -> x[[7]], "value" -> x[[6]],
       "unit" -> Which[e["kind"] === "cturn", "K_C+ kappa_C^h",
         e["kind"] === "start" && e["corner"] === "C", If[b === "1", "K_C+ kappa_C^h", "K_C- kappa_C^h"],
         True, "G_p kappa_p^h (" <> e["corner"] <> ")"], "cwBook" -> (x[[1]] === "Cturn(cw)")|>]], {i, Length[evs]}]];

(* ---------------- regions and heights of the events ---------------- *)
evRegion[e_] := cRegion[e["corner"]];
evY[e_, b_] := Switch[e["kind"],
   "start", critY[b, e["id"][[2]]],
   "cturn", critY["1", e["id"][[2]]],
   _, exactY[gapY[e["corner"], e["gap"]]]];

(* ---------------- the canonical representative ---------------- *)
(* items in path order: segments <|"item" -> "seg", "kind", "region", ...|> and crossings <|"item" -> "cross", "lineIndex", "line", "Y",
   "dir", "root", "lower", "upper"|>.  Rules (def. of Gamma*_b, section 2 of the report):
     start: run from the critical value to the boundary of its region in its direction (C starts: outward to S0);
     passage (crossing, U-turn half, pass): run across the region on the centre line of its gap, in its direction (p6 upward: to +oo);
     C-turn: the run folded onto the horizontal ray from the lift (1, k) of u_1, from S0 to the critical value and back;
     consecutive events in adjacent regions: vertical segment on the separating line, assigned to the LOWER region; the crossing is at
       the height of the event in the upper region;
     consecutive events at E5&E6 and p6 (the band between): the run of the E5&E6 event continued across the band at its height, and the
       vertical segment on the line 116, both assigned to the band; crossings on 113 (E5&E6 height) and on 116 (p6 height);
     a U-turn (two consecutive passages at one corner): vertical segment on the far line of the region in the direction of the first
       passage, assigned to the region of the corner (at p6 upward: joined at Re ell = +oo, no finite segment). *)
buildRep[b_, evs_] := Catch[Module[{items = {}, n = Length[evs], e, e2, R, R2, Y1, Y2, g},
   Do[e = evs[[i]]; R = evRegion[e];
    Switch[e["kind"],
     "start", AppendTo[items, <|"item" -> "seg", "kind" -> "startRun", "region" -> R, "from" -> "crit",
        "to" -> If[e["dir"] == 1, regionHi[R], regionLo[R]], "Y" -> evY[e, b], "event" -> i, "dir" -> e["dir"]|>],
     "cturn", AppendTo[items, <|"item" -> "seg", "kind" -> "fold", "region" -> 0, "from" -> lineOf[0], "to" -> "crit",
        "Y" -> evY[e, b], "event" -> i, "cw" -> e["cw"]|>],
     _, AppendTo[items, <|"item" -> "seg", "kind" -> "run", "region" -> R, "from" -> If[e["dir"] == 1, regionLo[R], regionHi[R]],
        "to" -> If[e["dir"] == 1, regionHi[R], regionLo[R]], "Y" -> evY[e, b], "event" -> i, "dir" -> e["dir"]|>]];
    If[i < n,
     e2 = evs[[i + 1]]; R2 = evRegion[e2]; Y1 = evY[e, b]; Y2 = evY[e2, b]; g = e["rootAfter"];
     If[g =!= e2["rootBefore"], Throw[{"root mismatch between events", b, i}]];
     Which[
      R2 == R,
       If[! (e["kind"] === "uturn1" && e2["kind"] === "uturn2" && e["id"] === e2["id"]), Throw[{"same region without a U-turn", b, i}]];
       With[{ln = If[e["dir"] == 1, regionHi[R], regionLo[R]]},
        AppendTo[items, If[ln === Infinity,
          <|"item" -> "seg", "kind" -> "atInfinity", "region" -> R, "Y1" -> Y1, "Y2" -> Y2, "root" -> g|>,
          <|"item" -> "seg", "kind" -> "vert", "role" -> "U-turn", "region" -> R, "line" -> ln, "Y1" -> Y1, "Y2" -> Y2, "root" -> g|>]]],
      Abs[R2 - R] == 1,
       With[{j = Min[R, R2], up = R2 > R},
        If[up,
         AppendTo[items, <|"item" -> "seg", "kind" -> "vert", "role" -> "step", "region" -> j, "line" -> lineOf[j], "Y1" -> Y1, "Y2" -> Y2,
           "root" -> g|>];
         AppendTo[items, <|"item" -> "cross", "lineIndex" -> j, "line" -> lineOf[j], "Y" -> Y2, "dir" -> 1, "root" -> g, "lower" -> j,
           "upper" -> j + 1|>],
         AppendTo[items, <|"item" -> "cross", "lineIndex" -> j, "line" -> lineOf[j], "Y" -> Y1, "dir" -> -1, "root" -> g, "lower" -> j,
           "upper" -> j + 1|>];
         AppendTo[items, <|"item" -> "seg", "kind" -> "vert", "role" -> "step", "region" -> j, "line" -> lineOf[j], "Y1" -> Y1, "Y2" -> Y2,
           "root" -> g|>]]],
      Sort[{R, R2}] === {5, 7},
       If[R == 5,
        AppendTo[items, <|"item" -> "cross", "lineIndex" -> 5, "line" -> 113, "Y" -> Y1, "dir" -> 1, "root" -> g, "lower" -> 5, "upper" -> 6|>];
        AppendTo[items, <|"item" -> "seg", "kind" -> "bandRun", "region" -> 6, "from" -> 113, "to" -> 116, "Y" -> Y1, "root" -> g, "dir" -> 1|>];
        AppendTo[items, <|"item" -> "seg", "kind" -> "vert", "role" -> "band", "region" -> 6, "line" -> 116, "Y1" -> Y1, "Y2" -> Y2, "root" -> g|>];
        AppendTo[items, <|"item" -> "cross", "lineIndex" -> 6, "line" -> 116, "Y" -> Y2, "dir" -> 1, "root" -> g, "lower" -> 6, "upper" -> 7|>],
        AppendTo[items, <|"item" -> "cross", "lineIndex" -> 6, "line" -> 116, "Y" -> Y1, "dir" -> -1, "root" -> g, "lower" -> 6, "upper" -> 7|>];
        AppendTo[items, <|"item" -> "seg", "kind" -> "vert", "role" -> "band", "region" -> 6, "line" -> 116, "Y1" -> Y1, "Y2" -> Y2, "root" -> g|>];
        AppendTo[items, <|"item" -> "seg", "kind" -> "bandRun", "region" -> 6, "from" -> 116, "to" -> 113, "Y" -> Y2, "root" -> g, "dir" -> -1|>];
        AppendTo[items, <|"item" -> "cross", "lineIndex" -> 5, "line" -> 113, "Y" -> Y2, "dir" -> -1, "root" -> g, "lower" -> 5, "upper" -> 6|>]],
      True, Throw[{"non-adjacent events", b, i, R, R2}]]],
    {i, n}];
   (* the last event: an upward run in the region of p6 to +oo *)
   If[! (evs[[n]]["kind"] === "pass" && evs[[n]]["corner"] === "p6" && evs[[n]]["dir"] == 1), Throw[{"last event is not an upward pass at p6", b}]];
   items]];
(* pieces: maximal lists of segments between crossings *)
piecesOf[items_] := Module[{pcs = {}, cur = {}, crossIdx = 0, entry = "start", segs, ev},
   Do[If[it["item"] === "cross", crossIdx++;
      AppendTo[pcs, <|"segments" -> cur, "entry" -> entry, "exit" -> crossIdx|>]; cur = {}; entry = crossIdx,
      AppendTo[cur, it]], {it, items}];
   AppendTo[pcs, <|"segments" -> cur, "entry" -> entry, "exit" -> "infinity"|>];
   Table[Module[{p = pcs[[j]], regs},
     regs = Union[#["region"] & /@ p["segments"]];
     ev = Cases[#["event"] & /@ p["segments"], _Integer];
     Join[p, <|"index" -> j, "regions" -> regs, "region" -> If[Length[regs] == 1, First[regs], "INCONSISTENT"], "events" -> ev|>]],
    {j, Length[pcs]}]];
crossingsOf[items_] := MapIndexed[Append[#1, "index" -> First[#2]] &, Select[items, #["item"] === "cross" &]];

(* ---------------- tropical slopes of the canonical chart (velocities d log x/d ell per annulus) ---------------- *)
alpha[k_] := UnitVector[7, k];
pr[g_, be_] := g . Cart . be;
coefForm[g_] := {g[[3]]/12, pr[g, (2 alpha[1] + alpha[2])/3], pr[g, (alpha[1] + 2 alpha[2])/3], pr[g, (3 alpha[6] + 2 alpha[5] + alpha[4])/4],
   pr[g, (alpha[6] + 2 alpha[5] + alpha[4])/2], pr[g, (alpha[6] + 2 alpha[5] + 3 alpha[4])/4], pr[g, alpha[7]]/2};
vE[L_] := Which[L < 103, {0, 0, 1}, L < 105, {0, 1/2, 1/2}, True, {1/3, 1/3, 1/3}];
vF[L_] := Which[L < 104, {0, 0, 0, 1}, L < 110, {0, 0, 1/2, 1/2}, L < 122, {0, 1/3, 1/3, 1/3}, True, {1/4, 1/4, 1/4, 1/4}];
vG[L_] := If[L < 107, {0, 1}, {1/2, 1/2}];
slopeAt[g_, L_] := Module[{c = coefForm[g], e = vE[L], f = vF[L], gg = vG[L]},
   c[[1]] 1 + c[[2]] (e[[1]] - e[[2]]) + c[[3]] (e[[2]] - e[[3]]) + c[[4]] (f[[1]] - f[[2]]) + c[[5]] (f[[2]] - f[[3]]) +
    c[[6]] (f[[3]] - f[[4]]) + c[[7]] (gg[[1]] - gg[[2]])];
cornerLevels = {102, 103, 104, 105, 107, 110, 122};
regionCornerBelow[R_] := If[R == 6, "E5&E6", regionCorner[R]];     (* the corner level at or below the lower region of a line *)
regionCornerAbove[R_] := If[R == 6, "p6", regionCorner[R]];        (* the corner level at or above the upper region of a line *)
crossingSlope[cr_] := slopeAt[cr["root"], (cLevel[regionCornerBelow[cr["lower"]]] + cLevel[regionCornerAbove[cr["upper"]]])/2];
(* the W_p-invariant projection (orthogonal for the Cartan form) *)
projInv[g_, c_] := Module[{sr = alpha /@ cWp[c], cc, xs},
   xs = Array[cc, Length[sr]];
   g - (xs /. First[Solve[Table[pr[g - xs . sr, sr[[j]]] == 0, {j, Length[sr]}], xs]]) . sr];

(* ---------------- MAJOR-1: the constants of the C-ray argument, as exact rationals at s = sv (all increasing in s) ---------------- *)
KDelta = locC["thetaBound"]["KDelta"]; Keta = locC["criticalPoints"]["Keta"];
maj1[sv_] := Module[{eta, j0, e0, a0, phiMax, sinLow, rho1, e1, d1sq, rB = 3/10},
   eta = KDelta sv^2;                                  (* |Delta_C|/|r| <= eta on the whole chart *)
   j0 = (Keta sv^2)^2/(1 - Keta sv^2);                 (* |J(zeta_sigma) - 2 sigma| <= j0 *)
   e0 = j0 + eta;                                      (* |c_0 - 2 sigma| <= e0 *)
   a0 = 2 sv + sv^2 + sv e0;                           (* |lambda*_sigma - 1| <= a0 *)
   phiMax = 2 (22/7)/3 a0;                             (* |arg lambda*_sigma| <= arcsin(a0) <= (2 pi/3) a0 for a0 <= 1/2 *)
   sinLow = sinPi12Low - phiMax;                       (* sin(beta) >= sin(pi/12 - phiMax) >= sin(pi/12) - phiMax *)
   rho1 = 2 (e0 + eta)/sinLow;
   e1 = e0 + rho1;
   d1sq = 2 (e1 + eta);
   <|"s" -> sv, "eta" -> eta, "j0" -> j0, "e0" -> e0, "a0" -> a0, "phiMax" -> phiMax, "sinLow" -> sinLow, "rho1" -> rho1, "e1" -> e1,
    "d1sq" -> d1sq, "rB" -> rB,
    "condA0" -> (a0 <= 1/2),
    "condPhi" -> (sinLow > 0),
    "condOuter" -> (1 - 256 sv^6 - 16 sv^2 (3 + sv^2) - 16 KDelta sv^5 > 0),
    "condRho2" -> ((1 - a0)/sv >= rho1),
    "condFar" -> (e1 + eta < 1/2),
    "condDisc" -> (d1sq <= rB^2),
    "condRoucheB" -> (rB^2/(1 + rB) - e1 > eta),
    "condRoucheDeriv" -> ((5/2) KDelta sv^2 < (rB (2 - rB))/(1 + rB)^2),
    "condCauchyDisc" -> (1 - rB - 2/5 > 1/4),
    "condModelInside" -> (16 sv^2 (3 + sv^2) + 16 sv^3 < 1)|>];
