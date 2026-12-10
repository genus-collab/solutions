(* e8k1-patterns.wls -- bk Stage-0 measurement (9 Oct 2026) for the exact Part K1 of E8 (the analogue of PROJECT/work/route2e7/lr7/p2): the
   number of admissible quotient patterns of the EXHAUSTIVE search of PROJECT/work/eki/eklg-clustersp.wls (S3, mode "all"), i.e. the size of
   the completeness route (ii) of p2, for T = 8, from the exact multiplicities ms(d, rho) of rho in R_d = Sym^d(V) (character inner products in
   Q(zeta_Nw), canonical forms modulo the cyclotomic polynomial of the group data) and the McKay adjacency adj(a, b) = multiplicity of a in V (x) b.
   The conditions of S3: (1) sum_d q(d, rho) = dim rho; (2) q(d, rho) <= ms(d, rho); (3) q(d, a) <= sum_b adj(a, b) q(d - 1, b); q(0, 1) = 1; no
   empty degree; d < Dmax, where R/n vanishes in degree Dmax (12, 18, 30 for T = 6, 7, 8: logs eklg-clustersp-6/7/8.log).  The enumeration is the
   counting form of the S3 recursion.  Regression: T = 7 must give 1013 patterns (eklg-clustersp-7.log; p2 REPORT 3).  T = 8 is capped (leaf
   count and TimeConstrained) and its rate is reported.
   Controls: with condition (3) dropped the T = 7 count changes; with the dimension vector of T = 7 permuted the count changes.
   Reads (read only): scripts/data/e<T>/e<T>-group-data.m, work/eki/data/e<T>lg-frame.m (Nw).  Writes data/e8k1-patterns.m.  Exit 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
PJ = "G:/My Drive/Projects/TypeECRC";
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data";
args = Rest[$ScriptCommandLine];
capLeaves = If[Length[args] >= 1, ToExpression[args[[1]]], 2000000]; capSeconds = If[Length[args] >= 2, ToExpression[args[[2]]], 360];
Print["e8k1-patterns.wls   ", DateString[], "   $Version ", $Version, ";  leaf cap ", capLeaves, ", time cap ", capSeconds, " s"];

(* ---------- the group data: ms(d, a) and adj(a, b) exactly ---------- *)
groupData[TT_] := Module[{gd, irr, clSize, dims, chi, orders, cyc, Nw, nG, ncl, red, conj, chiV, jOf, chiSym, ms, adj, Dmax},
   gd = Get[PJ <> "/scripts/data/e" <> ToString[TT] <> "/e" <> ToString[TT] <> "-group-data.m"];
   {irr, clSize, dims, chi, orders, cyc} = {"irrNames", "clSize", "dims", "chi", "orders", "cyclotomic"} /. gd;
   Nw = "Nw" /. Get[PJ <> "/work/eki/data/e" <> ToString[TT] <> "lg-frame.m"];
   nG = Total[clSize]; ncl = Length[dims]; Dmax = Switch[TT, 6, 12, 7, 18, 8, 30];
   red[e_] := PolynomialRemainder[Expand[e], cyc, w];
   conj[e_] := red[e /. w -> w^(Nw - 1)];
   chiV = chi[[First[Flatten[Position[irr, "2"]]]]];                      (* V = R_1 = the natural representation "2" *)
   jOf = Table[First[Select[Range[0, Nw - 1], red[w^# + w^Mod[-#, Nw] - chiV[[c]]] === 0 && Nw/GCD[#, Nw] == orders[[c]] &]], {c, ncl}];
   chiSym[d_, c_] := red[Sum[w^Mod[jOf[[c]] (d - 2 i), Nw], {i, 0, d}]];
   ms = Table[red[Sum[clSize[[c]] chiSym[d, c] conj[chi[[a, c]]], {c, ncl}]]/nG, {d, 0, Dmax}, {a, ncl}];
   adj = Table[red[Sum[clSize[[c]] chiV[[c]] chi[[b, c]] conj[chi[[a, c]]], {c, ncl}]]/nG, {a, ncl}, {b, ncl}];
   <|"T" -> TT, "irr" -> irr, "dims" -> dims, "nG" -> nG, "ncl" -> ncl, "Dmax" -> Dmax, "Nw" -> Nw, "jOf" -> jOf, "ms" -> ms, "adj" -> adj, "orders" -> orders|>];
checkData[G_] := Module[{ms = G["ms"], adj = G["adj"], dims = G["dims"], ncl = G["ncl"], Dmax = G["Dmax"], TT = G["T"], s = "T = " <> ToString[G["T"]] <> ": "},
   chk[s <> "every multiplicity ms(d, a), d <= " <> ToString[Dmax] <> ", and every adjacency adj(a, b) is a nonnegative integer (the inner products reduce to integers)",
     And @@ (IntegerQ[#] && # >= 0 & /@ Flatten[ms]) && And @@ (IntegerQ[#] && # >= 0 & /@ Flatten[adj])];
   chk[s <> "sum_a dim_a ms(d, a) = d + 1 for d <= " <> ToString[Dmax], And @@ Table[dims . ms[[d + 1]] == d + 1, {d, 0, Dmax}]];
   chk[s <> "the McKay graph of V: adj symmetric, zero diagonal, sum_a dim_a adj(a, b) = 2 dim_b, " <> ToString[TT] <> " edges (affine E_" <> ToString[TT] <> ")",
     adj === Transpose[adj] && Tr[adj] == 0 && And @@ Table[dims . adj[[All, b]] == 2 dims[[b]], {b, ncl}] && Total[Flatten[adj]] == 2 TT];
   chk[s <> "the eigenvalue exponents of V on the classes have the class orders", And @@ Table[G["Nw"]/GCD[G["jOf"][[c]], G["Nw"]] == G["orders"][[c]], {c, ncl}]]];

(* ---------- the counting recursion of S3 ---------- *)
countPatterns[G_, useCond3_, cap_, dimsOverride_: None] := Module[{ms = G["ms"], adj = G["adj"], dims = If[dimsOverride === None, G["dims"], dimsOverride], ncl = G["ncl"], Dmax = G["Dmax"],
    rec, zero},
   gCount = 0; gNodes = 0; gDead = 0; gCapHit = False; zero = ConstantArray[0, ncl];
   rec[d_, prev_, budget_] := Module[{slots, ranges, chv},
     If[Total[budget] == 0, gCount++; If[gCount >= cap, gCapHit = True; Throw[Null, "cap"]]; Return[]];
     If[d >= Dmax, gDead++; Return[]];
     gNodes++;
     slots = Select[Range[ncl], ms[[d + 1, #]] > 0 &];
     ranges = Table[Range[0, Min[ms[[d + 1, a]], budget[[a]], If[useCond3, Sum[adj[[a, b]] prev[[b]], {b, ncl}], Infinity]]], {a, slots}];
     Do[If[Total[ch] > 0, chv = ReplacePart[zero, Thread[slots -> ch]]; rec[d + 1, chv, budget - chv]], {ch, Tuples[ranges]}]];
   Catch[rec[1, UnitVector[ncl, 1], dims - UnitVector[ncl, 1]], "cap"];
   <|"count" -> gCount, "nodes" -> gNodes, "dead" -> gDead, "capHit" -> gCapHit|>];

section["S1  T = 7: the group data and the regression count (1013)"];
G7 = groupData[7]; checkData[G7];
Print["  E7: ms(d, a) for d <= 18 (rows d, columns ", G7["irr"], "):"]; Scan[Print["    ", #] &, G7["ms"]];
t1 = AbsoluteTime[]; r7 = countPatterns[G7, True, 10^7]; t7 = AbsoluteTime[] - t1;
Print["  E7 exhaustive count: ", r7["count"], " patterns, ", r7["nodes"], " recursion nodes, ", r7["dead"], " dead ends, ", Round[t7, 0.01], " s", tm[]];
chk["T = 7: the exhaustive enumeration gives 1013 patterns (eklg-clustersp-7.log; lr7/p2)", r7["count"] == 1013];
r7b = countPatterns[G7, False, 10^7];
ctrl["T = 7 with condition (3) dropped the count changes (" <> ToString[r7b["count"]] <> " instead of 1013)", r7b["count"] != 1013];
r7c = countPatterns[G7, True, 10^7, Reverse[G7["dims"]]];
ctrl["T = 7 with the dimension vector reversed the count changes (" <> ToString[r7c["count"]] <> " instead of 1013)", r7c["count"] != 1013];

section["S2  T = 6: the group data and the count (information)"];
G6 = groupData[6]; checkData[G6];
r6 = countPatterns[G6, True, 10^7];
Print["  E6 exhaustive count: ", r6["count"], " patterns, ", r6["nodes"], " nodes, ", r6["dead"], " dead ends", tm[]];

section["S3  T = 8: the group data and the capped exhaustive count"];
G8 = groupData[8]; checkData[G8];
Print["  E8: ms(d, a) for d <= 30 (rows d, columns ", G8["irr"], "):"]; Scan[Print["    ", #] &, G8["ms"]];
Print["  E8 McKay adjacency: ", G8["adj"]];
cnt = 0; nds = 0; dd = 0; capHit8 = False; tStart = AbsoluteTime[];
res8 = TimeConstrained[countPatterns[G8, True, capLeaves], capSeconds, "TIMEOUT"];
t8 = AbsoluteTime[] - tStart;
If[res8 === "TIMEOUT",
  Print["  E8 count: TIME CAP of ", capSeconds, " s reached: ", gCount, " patterns so far (a lower bound), ", gNodes, " nodes, ", gDead, " dead ends;  rate ", Round[gCount/t8, 0.1], " patterns/s, ", Round[gNodes/t8, 0.1], " nodes/s"],
  Print["  E8 count: ", res8["count"], " patterns", If[res8["capHit"], " (LEAF CAP HIT: a lower bound)", " (complete)"], ", ", res8["nodes"], " nodes, ", res8["dead"], " dead ends, ", Round[t8, 0.1], " s;  rate ", Round[res8["count"]/t8, 0.1], " patterns/s, ", Round[res8["nodes"]/t8, 0.1], " nodes/s"]];
chk["T = 8: the enumeration produced a count (complete, or a lower bound at the leaf or time cap)", (res8 =!= "TIMEOUT" && res8["count"] > 0) || (res8 === "TIMEOUT" && gCount > 0)];
Put[{"E7" -> r7, "E7noCond3" -> r7b, "E6" -> r6, "E8" -> If[res8 === "TIMEOUT", <|"count" -> gCount, "nodes" -> gNodes, "dead" -> gDead, "timeout" -> True|>, res8], "E8seconds" -> t8, "E7seconds" -> t7, "capLeaves" -> capLeaves, "capSeconds" -> capSeconds,
   "msE8" -> G8["ms"], "adjE8" -> G8["adj"], "irrE8" -> G8["irr"], "note" -> "bk Stage-0 measurement e8k1-patterns.wls (9 Oct 2026): the admissible quotient patterns of the exhaustive K1 search"}, dataDir <> "/e8k1-patterns.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
