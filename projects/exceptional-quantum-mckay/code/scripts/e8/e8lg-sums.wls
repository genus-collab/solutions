(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-sums.wls : the branch SETS at the collision points of the E8 curve, from the first-order sums.
   At a point where m sheets (counted with multiplicity) meet, all tangent (all critical), the first-order deformation
   determines only the sum of the m slopes: writing the local curve as prod_i (t - f_i(s)) = tau Q(s, t) + O(tau^2),
   the coefficient of t^(m-1) in Q(0, t) is the sum of the slopes, and also the sum of the sheet-wise limits
   b_i(0) = lim P1|_i / d_Lambda P0|_i.  So  sum over the sheets through the point of (read-off) = sum over the
   branches there of w^(alpha), where a doubled sheet contributes its pair sum.  This script forms these sums from
   e8lg-coll.m (numeric read-offs, 20 digits) and matches them against all subset sums of the nine central characters
   of the right cardinality.  PASS/FAIL; exit code 1 on failure. *)
$HistoryLength = 0;
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
gd = Get[dataDir <> "/e8-group-data.m"]; cl = Get[dataDir <> "/e8lg-coll.m"];
{wch, irrNames} = {"wch", "irrNames"} /. gd; res = "res" /. cl; r = 9;
wnum = N[Table[wch[[a, 2 ;; 9]], {a, r}] /. w -> Exp[2 Pi I/120], 30];
(* group the entries by the point (j, L0) *)
pts = GatherBy[res, {"j" /. #, "L0" /. #} &];
Print[Length[pts], " distinct points (j, Lambda0) carrying ", Length[res], " sheet entries"];
subsetSums[m_] := Table[{S, Total[wnum[[S]]]}, {S, Subsets[Range[r], {m}]}];
out = {};
Do[Module[{j = "j" /. p[[1]], L0 = "L0" /. p[[1]], kinds, ms, m, tot, cands, S, entries, statuses},
   entries = p; ms = Table[If[("kind" /. e) === "double component" || MemberQ[{10, 15}, "k" /. e], 2, 1], {e, entries}];
   m = Total[ms];
   statuses = Table["status" /. e, {e, entries}];
   If[MemberQ[statuses, "POLE"] || MemberQ[statuses, "TIMEOUT"] || AnyTrue[Table["readoff" /. e, {e, entries}], # === "-" &],
    AppendTo[out, {j, L0, m, "no finite sum", {}}],
    tot = Total[Table["readoff" /. e, {e, entries}]];
    cands = Select[subsetSums[m], Max[Abs[#[[2]] - tot]] < 10^-8 &];
    AppendTo[out, {j, L0, m, If[Length[cands] == 1, irrNames[[cands[[1, 1]]]], If[cands === {}, "NO SUBSET", "AMBIGUOUS " <> ToString[Length[cands]]]], Table["k" /. e, {e, entries}]}]]],
  {p, pts}];
out = SortBy[out, {#[[2]], #[[1]]} &];
Print["  point (j, Lambda0): number of branches m = sheets with multiplicity; the branch set from the first-order sum; the sheets (k) through the point"];
Do[Print["    j=", o[[1]], " L0=", istr[o[[2]]], "  m=", o[[3]], "  ", istr[o[[4]]], "  sheets k = ", o[[5]]], {o, out}];
check["at every point the first-order sum equals the sum of the central characters of exactly one set of m branches, m = the number of sheets with multiplicity",
  And @@ (ListQ[#[[4]]] & /@ out)];
check["the two points over mu = 1 carry {1, 3, 3', 4', 5} (Lambda0 = 2) and {2, 2', 4, 6} (Lambda0 = -2)",
  With[{p1 = Select[out, #[[1]] == 0 && #[[2]] == 2 &], p2 = Select[out, #[[1]] == 0 && #[[2]] == -2 &]},
   Length[p1] == 1 && Length[p2] == 1 && Sort[p1[[1, 4]]] === Sort[{"1", "3", "3'", "4'", "5"}] && Sort[p2[[1, 4]]] === Sort[{"2", "2'", "4", "6"}]]];
(* the branch map by point kind: for each branch, the points (j, L0, m, branch set) *)
Print["  branch map from the sets:"];
Do[Module[{where = Select[out, ListQ[#[[4]]] && MemberQ[#[[4]], nm] &]},
   Print["    ", nm, ": ", Length[where], " points;  m-values ", Tally[where[[All, 3]]], ";  points with m = 2: ", istr[Select[where, #[[3]] == 2 &][[All, {1, 2, 4}]]]]], {nm, irrNames}];
twoSheet = Select[out, #[[3]] == 2 && ListQ[#[[4]]] &];
Print["  the m = 2 points (two simple sheets, a tacnode): ", Length[twoSheet]];
Do[Print["    j=", o[[1]], " L0=", istr[o[[2]]], "  pair ", o[[4]], "  sheets k = ", o[[5]]], {o, twoSheet}];
covered2 = DeleteDuplicates[Flatten[twoSheet[[All, 4]]]];
Print["  branches occurring at some tacnode of two simple sheets: ", covered2, ";  not: ", Complement[irrNames, covered2]];
Put[{"sets" -> out, "note" -> "branch sets at the collision points from the first-order sums; entries {j, Lambda0, m, set or verdict, sheets k}"}, outDir <> "/e8lg-sums.m"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
