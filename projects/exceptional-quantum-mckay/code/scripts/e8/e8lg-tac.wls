(* ---- TypeECRC scripts package: locate this script, the shared data folder and the output folder from the
   script's own path, so that it runs from any checkout and any working directory.  The first element of
   $ScriptCommandLine is the script path both under "wolframscript -file" and under tc-launch.wls. ---- *)
pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
pkgRoot = StringReplace[ParentDirectory[DirectoryName[pkgScript]], "\\" -> "/"];
pkgData = pkgRoot <> "/data";
pkgOut = pkgRoot <> "/out";
If[! DirectoryQ[pkgData], Print["FAIL  data folder not found: ", pkgData]; Exit[2]];
If[! DirectoryQ[pkgOut], CreateDirectory[pkgOut]];

(* e8lg-tac.wls : the branch content of the two-sheet tacnodes of the E8 curve, from the first-order sheet-wise limits.
   Framework input (the discriminant argument of lem:E6shift, valid verbatim for E8): every critical point of Lambda on the
   curve has its critical value among the nine canonical coordinates, which are the nine roots of P(1, Lambda; tau) = 0.
   Local model at a tacnode of two simple sheets C_{k1}, C_{k2} (both critical at (mu0, Lambda0), a_i = -s k_i^2 in the
   coordinate x = log(mu/mu0)): (L - a1 x^2)(L - a2 x^2) = tau (gamma L + delta x^2) + tau^2 p2 + ..., with
   gamma = b1 + b2, delta = -(a2 b1 + a1 b2) in terms of the sheet-wise limits b_i (the read-offs of e8lg-coll).
   The two critical points at x = O(tau) have slopes summing to gamma; gamma is not a pair sum of central characters, so
   by the framework they cannot both be critical points: they are a node (p2 = -gamma^2/4).  The four critical points
   at x = O(sqrt tau) then come in two pairs with the slopes
        ell_+ = (k2 b1 + k1 b2)/(k2 + k1),   ell_- = (k2 b1 - k1 b2)/(k2 - k1),
   and these must be central characters.  This script computes ell_+- at each of the 12 tacnodes and matches them.
   It also prints the sheet data at every other collision point for the local analysis.  Exit code 1 on failure. *)
$HistoryLength = 0;
spDir = pkgOut;
dataDir = pkgData <> "/e8"; outDir = pkgOut;
nFail = 0; check[name_, ok_] := If[TrueQ[ok], Print["PASS  ", name], nFail++; Print["FAIL  ", name]];
istr[e_] := ToString[e, InputForm];
gd = Get[dataDir <> "/e8-group-data.m"]; cl = Get[dataDir <> "/e8lg-coll.m"];
{wch, irrNames} = {"wch", "irrNames"} /. gd; res = "res" /. cl; r = 9;
wnum = N[Table[wch[[a, 2 ;; 9]], {a, r}] /. w -> Exp[2 Pi I/120], 30];
Print["central characters (rows 1..9 = ", irrNames, "; columns [-1],[4],[3],[6],[5],[5'],[10],[10']):"];
Do[Print["  ", irrNames[[a]], ": ", N[wnum[[a]], 6]], {a, r}];
matchW[v_] := Module[{d = Table[Max[Abs[v - wnum[[a]]]], {a, r}], p}, p = Position[d, x_ /; x < 10^-12];
   If[Length[p] == 1, irrNames[[p[[1, 1]]]], "NONE (nearest " <> irrNames[[Ordering[d, 1][[1]]]] <> " at " <> ToString[Min[d]] <> ")"]];
pts = GatherBy[res, {"j" /. #, "L0" /. #} &];
pts = SortBy[pts, {"L0" /. #[[1]], "j" /. #[[1]]} &];
Print[Length[pts], " distinct points"];
tacOut = {}; other = {};
Do[Module[{j = "j" /. p[[1]], L0 = "L0" /. p[[1]], kind = "kind" /. p[[1]], thr = "through" /. p[[1]], vert = "vertical" /. p[[1]],
    ks, mults, bs, sheetsSimple, m},
   ks = Table["k" /. e, {e, p}]; bs = Table["readoff" /. e, {e, p}];
   mults = Table[Module[{t = Select[thr, #[[2]] == ("k" /. e) &]}, If[t === {}, 1, t[[1, 3]]]], {e, p}];
   sheetsSimple = Length[p] == 2 && mults === {1, 1} && ! TrueQ[vert];
   If[sheetsSimple,
    Module[{k1 = ks[[1]], k2 = ks[[2]], b1 = bs[[1]], b2 = bs[[2]], lp, lm},
     lp = (k2 b1 + k1 b2)/(k2 + k1); lm = (k2 b1 - k1 b2)/(k2 - k1);
     AppendTo[tacOut, {j, L0, {k1, k2}, matchW[lp], matchW[lm], N[lp, 8], N[lm, 8], N[b1 + b2, 8]}]],
    AppendTo[other, {j, L0, kind, vert, Transpose[{ks, mults, Map[N[#, 6] &, bs]}], thr}]]],
  {p, pts}];
Print["\nTACNODES OF TWO SIMPLE SHEETS (", Length[tacOut], "):  j, Lambda0, {k1,k2}, branch(ell_+), branch(ell_-), ell_+, ell_-, and the sum b1+b2 (not a pair sum)"];
Do[Print["  j=", t[[1]], " L0=", istr[t[[2]]], " k=", istr[t[[3]]], ":  ell_+ -> ", t[[4]], ",  ell_- -> ", t[[5]]], {t, tacOut}];
Do[Print["     j=", t[[1]], ": ell_+ = ", t[[6]], "\n           ell_- = ", t[[7]], "\n           b1+b2 = ", t[[8]]], {t, tacOut}];
check["there are 12 tacnodes of two simple sheets", Length[tacOut] == 12];
check["at every tacnode both ell_+ and ell_- are central characters", And @@ (StringFreeQ[#[[4]], "NONE"] && StringFreeQ[#[[5]], "NONE"] & /@ tacOut)];
check["at the four C6-C30 tacnodes (Lambda0 = -2) the branches are {4, 6}", And @@ (Sort[{#[[4]], #[[5]]}] === Sort[{"4", "6"}] & /@ Select[tacOut, #[[2]] == -2 &])];
Print["  branches at the eight Q-C30 tacnodes (Lambda0 = +2): ", Tally[Sort[{#[[4]], #[[5]]}] & /@ Select[tacOut, #[[2]] == 2 &]]];
(* the node: the two x = O(tau) critical points of the model have the common slope (b1 + b2)/2; if the node resolved,
   they would be genuine critical points with this slope, which must then be a central character (lem:E8disc); it is not *)
check["at no tacnode is the node slope (b1 + b2)/2 a central character (so the node cannot resolve: it persists to all orders)",
  And @@ (Module[{s = #[[8]]/2}, ! AnyTrue[Range[r], Max[Abs[wnum[[#]] - s]] < 10^-8 &]] & /@ tacOut)];
(* control: the naive pinned-point formula (the sum b1 + b2 as a pair) fails at every tacnode *)
pairSums = Flatten[Table[{{a, b}, wnum[[a]] + wnum[[b]]}, {a, r}, {b, a, r}], 1];
check["control: at no tacnode is b1 + b2 a pair sum of central characters (the pinned-point model is wrong there)",
  And @@ (Module[{s = #[[8]]}, ! AnyTrue[pairSums, Max[Abs[#[[2]] - s]] < 10^-6 &]] & /@ tacOut)];
Print["\nOTHER COLLISION POINTS (", Length[other], "):  j, Lambda0, kind, vertical?, sheets {k, multiplicity, read-off}"];
Do[Print["  j=", o[[1]], " L0=", istr[o[[2]]], "  ", o[[3]], If[TrueQ[o[[4]]], " (vertical line)", ""], "  sheets: ", istr[o[[5]][[All, {1, 2}]]]];
   Do[Print["      k=", istr[s[[1]]], " x", s[[2]], ": ", s[[3]]], {s, o[[5]]}], {o, other}];
Put[{"tacnodes" -> tacOut, "note" -> "entries {j, Lambda0, {k1,k2}, branch of ell_+, branch of ell_-, ell_+, ell_-, b1+b2}; ell_+- = (k2 b1 +- k1 b2)/(k2 +- k1)"},
  outDir <> "/e8lg-tac.m"];
Print[If[nFail == 0, "ALL CHECKS PASSED", ToString[nFail] <> " CHECK(S) FAILED"]];
Exit[If[nFail == 0, 0, 1]];
