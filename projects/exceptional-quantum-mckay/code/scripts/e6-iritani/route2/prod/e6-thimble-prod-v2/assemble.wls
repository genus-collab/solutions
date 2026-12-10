(* assemble.wls -- e6-thimble-prod (agent build, 28 Sep 2026): THE ASSEMBLY of the seven ray periods from the canonical thimbles.  Only reads files; runs on
   the cluster after the array (assemble.sbatch) or anywhere on a copy of data/ (a few seconds to a few minutes).
   S1  the tasks: every result data/<name>.m of tasks.tsv, its consistency with its task line (label, t, precision, integrator, sign, complete) and its own
       PASS/FAIL count; the status of every task (done, done-FAIL, ckpt, failed, started, missing).
   S2  R: the fixed decomposition (pt-common.wl) equals agent classes' R (in/classes-c-check.m) exactly, det R = 2 Q^18.
   S3  the cross-checks: every v-lib value T_b(t) equals the E6TThimble value of the same (label, t) to 1e-20 (control: the wrong sign and a factor Q^2
       miss); at the times where v-lib has all seven labels, the seven rays assembled from v-lib alone equal the E6TThimble assembly to 1e-20.
   S4  Pi_k(t) = sum_b R_kb T_b(t) with the Q powers, at every t = 5/4, 3/2, .., 20 where the labels of the row are done.
   S5  references: (a) every T_b(t) against agent classes' values (t <= 4) and, for T[2], agent cost's and thimble-check's Pi_3/Q^2 (t = 5, 15/2, 10, 15, 20),
       to 1e-20; (b) every valid mu-plane sample (in/mu-refs.m: cluster sweep rays 0-3 to t = 5.5, 5.75, 4.75, 5; cluster logs rays 4 to 3.75, 5 and 6 at
       5/4; the local runs to 3/2) against the assembled Pi_k to its own accuracy, max(1e-20, 2 x its halved-panel spread |period/periodHalved - 1|)
       (the file samples are compared with periodHalved, the log samples with the printed period); (c) Pi_3 against agent cost's and thimble-check's
       level-3 values at t = 5, 15/2, 10, 15, 20, to 1e-20.  The sizes |R_kb T_b|/|ref| of the terms are printed (non-vacuity; T[1] is ~1e-7 of Pi_4, Pi_6).
   S6  controls: for every comparison of S5 (b), (c): each nonzero R_kb with the wrong sign, each with its Q power raised by 2, and the whole row times Q^2
       must miss the reference by more than max(1e-12, 1000 x the tolerance).
   S7  output: data/e6-ray-periods.m (the seven rays in the sample format of the e6lg-lr outputs, key perRay, plus R, status and checks), the per-ray files
       data/e6lg-lr-k<k>_r2.m (exactly the e6lg-lr format, for e6lg-lrfit.wls / eklg-lrfit.wls with tag _r2), and the table data/e6-ray-periods-table.txt.
   Arguments: [data directory, default <bundle>/data] [output directory, default = the data directory]
   Verdict: ALL CHECKS PASSED (and complete) / NO CHECK FAILED, BUT RESULTS ARE MISSING (INCOMPLETE) / SOME CHECKS FAILED (exit 1). *)
T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
tcNorm[d_] := If[StringQ[d], StringReplace[StringReplace[d, "\\" -> "/"], RegularExpression["/+$"] -> ""], ""];
tcOK[d_] := d =!= "" && FileExistsQ[d <> "/pt-common.wl"];
Global`$TCRoot = With[{e = tcNorm[Environment["TC_ROOT"]], s = tcNorm[If[Length[$ScriptCommandLine] >= 1, DirectoryName[First[$ScriptCommandLine]], ""]]},
   Which[tcOK[e], e, tcOK[s], s, True, $Failed]];
If[$TCRoot === $Failed, Print["FAIL  the bundle directory was not found"]; Exit[2]];
Get[$TCRoot <> "/pt-common.wl"];
dataDir = tcNorm[argS[1, $TCRoot <> "/data"]]; outDir = tcNorm[argS[2, dataDir]];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
P = 200; qN = ptQ[P]; RN = ptRnum[P];
Print["assemble.wls  ", DateString[], "  data ", dataDir, ", output ", outDir, ", bundle ", $TCRoot, ", ", $Version];

(* ============================== S1  tasks and results ============================== *)
section["S1  the tasks of tasks.tsv and their results"];
tasks = ptTasks[];
statusOf[tk_] := Module[{n = tk["name"]}, Which[
    FileExistsQ[dataDir <> "/" <> n <> ".m"], If[FileExistsQ[dataDir <> "/" <> n <> ".fail"], "done-FAIL", "done"],
    FileExistsQ[dataDir <> "/ckpt-" <> n <> ".m"], "ckpt", FileExistsQ[dataDir <> "/" <> n <> ".fail"], "failed",
    FileExistsQ[$TCRoot <> "/logs/" <> n <> ".log"], "started", True, "missing"]];
st = Association[#["id"] -> statusOf[#] & /@ tasks];
Do[Print["  ", set, ": ", Normal[Counts[Table[st[tk["id"]], {tk, Select[tasks, #["set"] === set &]}]]]], {set, {"main", "cross"}}];
Tmain = AssociationMap[<||> &, ptLabels]; Tcross = AssociationMap[<||> &, ptLabels]; recs = <||>;
badRec = {}; failedTasks = {};
Do[If[StringStartsQ[st[tk["id"]], "done"],
   Module[{d = Quiet[Get[dataDir <> "/" <> tk["name"] <> ".m"]], okRec, integ = If[tk["set"] === "main", "E6TThimble", "v-lib"]},
    okRec = AssociationQ[d] && d["label"] === tk["label"] && d["t"] == tk["t"] && TrueQ[d["complete"]] && NumericQ[d["T"]] && MemberQ[{1, -1}, d["sign"]] &&
      d["integrator"] === integ && d["prec"] == ToExpression[tk["args"][[3]]];
    If[! okRec, AppendTo[badRec, tk["name"]]; Continue[]];
    If[Lookup[d, "checksFailed", 0] > 0 || ! KeyExistsQ[d, "checksFailed"] || st[tk["id"]] === "done-FAIL",
     AppendTo[failedTasks, {tk["name"], Lookup[d, "checksFailed", "no check count (the task did not finish its comparisons)"], Lookup[d, "failList", {}]}]];
    recs[tk["name"]] = d;
    If[tk["set"] === "main", Tmain[tk["label"]][tk["t"]] = d["T"], Tcross[tk["label"]][tk["t"]] = d["T"]]]], {tk, tasks}];
Tmain = KeySort /@ Tmain; Tcross = KeySort /@ Tcross;
nMainDone = Total[Length /@ Tmain]; nCrossDone = Total[Length /@ Tcross];
nMain = Count[tasks, _?(#["set"] === "main" &)]; nCross = Count[tasks, _?(#["set"] === "cross" &)];
Print["  results read: ", nMainDone, " of ", nMain, " E6TThimble values, ", nCrossDone, " of ", nCross, " v-lib values"];
If[badRec =!= {}, Print["  records inconsistent with their task line: ", badRec]];
chk["every result record matches its task line (label, t, precision, integrator, complete, sign +-1)", badRec === {}];
If[failedTasks =!= {}, Print["  tasks with failed checks: "]; Do[Print["    ", f[[1]], ": ", f[[2]], " failed: ", f[[3]]], {f, failedTasks}]];
chk["no completed task reported a failed check (its own PASS/FAIL lines)", failedTasks === {}];
Print["  E6TThimble times per label: ", Table[l -> Length[Tmain[l]], {l, ptLabels}], ";  v-lib: ", Table[l -> Length[Tcross[l]], {l, ptLabels}]];
Module[{tt = Select[Values[recs], #["integrator"] === "E6TThimble" && NumericQ[#["time"]] &]},
  If[tt =!= {}, Print["  E6TThimble kernel time: total ", Round[Total[#["time"] & /@ tt]/3600., 0.1], " h; per label, the largest (s): ",
     Table[l -> Round[Max[Append[#["time"] & /@ Select[tt, #["label"] === l &], 0]]], {l, ptLabels}]]]];

(* ============================== S2  R ============================== *)
section["S2  the fixed decomposition R"];
Print["  R (rows rays 0..6, columns ", ptLabels, "): ", InputForm[ptRsym], ";  det R = ", InputForm[Factor[Det[ptRsym]]]];
Module[{cl = Quiet[Get[tcIn["classes-c-check.m"]]]},
  chk["R equals agent classes' R (in/classes-c-check.m) exactly", AssociationQ[cl] && Expand[cl["R"] - ptRsym] === ConstantArray[0, {7, 7}]]];
chk["det R = 2 Q^18", Expand[Det[ptRsym] - 2 Q^18] === 0];

(* ============================== S3  cross-checks ============================== *)
section["S3  the cross-checks: v-lib against E6TThimble, same label and t (1e-20)"];
crossRes = {};
Do[Do[If[KeyExistsQ[Tmain[l], t],
    Module[{a = Tcross[l][t], b = Tmain[l][t], e}, e = Abs[a/b - 1];
     AppendTo[crossRes, {l, t, e, Abs[-a/b - 1], Abs[qN^2 a/b - 1]}];
     Print["  ", l, ", t = ", ts[t], ": |T_vlib/T_thim - 1| = ", e2[e], ";  |T| = ", e2[Abs[b]]];
     chk["cross-check " <> l <> " at t = " <> ts[t] <> ": v-lib = E6TThimble to 1e-20", e < 10^-20]],
    Print["  ", l, ", t = ", ts[t], ": the E6TThimble value is missing (not compared)"]], {t, Keys[Tcross[l]]}], {l, ptLabels}];
If[crossRes =!= {}, ctrl["the wrong sign and a wrong factor Q^2 on the v-lib value miss the E6TThimble value by more than 1e-6 in every pair (" <> ToString[Length[crossRes]] <> " pairs)",
   AllTrue[crossRes, #[[4]] > 10^-6 && #[[5]] > 10^-6 &]]];
fullV = Select[Union[Flatten[Keys /@ Values[Tcross]]], Function[t, AllTrue[ptLabels, KeyExistsQ[Tcross[#], t] && KeyExistsQ[Tmain[#], t] &]]];
Do[Module[{tv = Table[Tcross[l][t], {l, ptLabels}], tt = Table[Tmain[l][t], {l, ptLabels}], d},
   d = Max[Abs[(RN . tv)/(RN . tt) - 1]];
   Print["  t = ", ts[t], ": the seven rays from v-lib alone against the E6TThimble assembly: max |Pi_vlib/Pi - 1| = ", e2[d]];
   chk["t = " <> ts[t] <> ": the seven rays assembled from v-lib alone equal the E6TThimble assembly to 1e-20", d < 10^-20]], {t, fullV}];

(* ============================== S4  the assembly ============================== *)
section["S4  Pi_k(t) = sum_b R_kb T_b(t) on the grid t = 5/4, 3/2, .., 20"];
grid = Range[5, 80]/4;
need[k_] := Pick[ptLabels, Unitize[Abs[N[RN[[k + 1]]]]], 1];
PiAt[k_, t_, T_: Tmain] := If[AllTrue[need[k], KeyExistsQ[T[#], t] &], Sum[If[N[RN[[k + 1, b]]] == 0, 0, RN[[k + 1, b]] T[ptLabels[[b]]][t]], {b, 7}], Missing[]];
samples = Association[Table[k -> Select[Table[Module[{p = PiAt[k, t], pv = PiAt[k, t, Tcross], cd},
       If[MissingQ[p], Nothing,
        cd = Select[Table[If[KeyExistsQ[Tcross[l], t], Abs[Tcross[l][t]/Tmain[l][t] - 1], Nothing], {l, need[k]}], NumericQ];
        <|"t" -> t, "period" -> p, "labels" -> need[k], "terms" -> Table[l -> RN[[k + 1, First[Flatten[Position[ptLabels, l]]]]] Tmain[l][t], {l, need[k]}],
         "vlibPeriod" -> If[MissingQ[pv], Missing["not all labels have a v-lib value"], pv], "crossDev" -> If[cd === {}, Missing["no cross-check"], Max[cd]],
         "source" -> "route 2: E6TThimble canonical thimbles, e6-thimble-prod"|>]], {t, grid}], AssociationQ], {k, 0, 6}]];
Do[Print["  ray ", k, " (labels ", need[k], "): ", Length[samples[k]], " of ", Length[grid], " samples", If[Length[samples[k]] < Length[grid],
    "; missing t (" <> ToString[Length[grid] - Length[samples[k]]] <> "): " <> ToString[Take[Complement[grid, #["t"] & /@ samples[k]], UpTo[12]], InputForm] <> If[Length[grid] - Length[samples[k]] > 12, " ..", ""], ""]], {k, 0, 6}];
complete = AllTrue[Range[0, 6], Length[samples[#]] == Length[grid] &] && nCrossDone == nCross;

(* ============================== S5  references ============================== *)
section["S5a  single thimbles against agent classes (t <= 4) and, for T[2], Pi_3/Q^2 of agent cost and thimble-check (tolerance max(1e-20, 100 x the reference's tail residue x |tail|/|T|))"];
refCtl = {};
Do[Do[Do[Module[{e = Abs[Tmain[l][t]/r[[2]] - 1], rho = Lookup[recs["th-" <> labTag[l] <> "-t" <> tTag[t]], "tailRatio", 1], tolR},
      tolR = ptRefTol[r[[3]], rho];
      Print["  T_", l, "(", ts[t], ") vs ", r[[1]], ": ", e2[e], " (tolerance ", e2[tolR], ", |tail|/|T| ", e2[rho], ")"];
      chk["T_" <> l <> "(" <> ts[t] <> ") = " <> r[[1]] <> " to " <> e2[tolR], e < tolR];
      AppendTo[refCtl, Abs[-Tmain[l][t]/r[[2]] - 1] > 10^-6 && Abs[qN^2 Tmain[l][t]/r[[2]] - 1] > 10^-6]], {r, ptRefT[l, t]}], {t, Keys[Tmain[l]]}], {l, ptLabels}];
If[refCtl =!= {}, ctrl["the wrong sign and a wrong factor Q^2 miss every single-thimble reference by more than 1e-6 (" <> ToString[Length[refCtl]] <> " comparisons)", And @@ refCtl]];

section["S5b  the assembled rays against the valid mu-plane samples (tolerance max(1e-20, 2 x halved-panel spread))"];
mu = Quiet[Get[tcIn["mu-refs.m"]]]; notYet = {};
If[! ListQ[mu], Print["FAIL  in/mu-refs.m is missing or unreadable"]; nFail++; mu = {}];
cmpList = {};                                                     (* {ray, t, source, ref value, tolerance, deviation} for the controls *)
Do[Module[{k = r["ray"], t = r["t"], smp, p, e, tol, eP},
   smp = SelectFirst[samples[k], #["t"] == t &];
   If[! AssociationQ[smp], If[MemberQ[grid, t], AppendTo[notYet, {k, t}]]; Continue[]];
   p = smp["period"]; e = Abs[p/r["value"] - 1]; tol = Max[10^-20, 2 r["spread"]];
   eP = If[r["kind"] === "file", Abs[p/r["period"] - 1], e];
   Print["  ray ", k, ", t = ", ts[t], ", ", r["source"], ": |Pi/ref - 1| = ", e2[e], If[r["kind"] === "file", " (vs its unhalved period " <> e2[eP] <> ")", " (printed period)"],
    ", its spread ", e2[r["spread"]], ", tolerance ", e2[tol], ";  |terms|/|ref|: ", Table[tm1[[1]] -> e2[Abs[tm1[[2]]/r["value"]]], {tm1, smp["terms"]}]];
   chk["ray " <> ToString[k] <> " at t = " <> ts[t] <> " (" <> r["source"] <> "): the assembled period equals the mu-plane sample to its accuracy " <> e2[tol], e < tol];
   AppendTo[cmpList, {k, t, r["source"], r["value"], tol, e}]], {r, mu}];
Print["  mu-plane comparisons made: ", Length[cmpList], " (rays ", Union[cmpList[[All, 1]]], ")", If[notYet === {}, "", ";  valid mu-plane samples not yet comparable (ray: number): " <> ToString[Normal[Counts[notYet[[All, 1]]]], InputForm]]];

section["S5c  Pi_3 against agent cost's and thimble-check's level-3 values (t = 5, 15/2, 10, 15, 20; the tolerance of S5a)"];
Do[Module[{smp = SelectFirst[samples[3], #["t"] == t &]},
   If[AssociationQ[smp],
    Do[Module[{e = Abs[smp["period"]/r[[2]] - 1], tolR = ptRefTol[r[[3]], Lookup[Lookup[recs, "th-2-t" <> tTag[t], <||>], "tailRatio", 1]]},
      Print["  Pi_3(", ts[t], ") vs ", r[[1]], ": ", e2[e]];
      chk["Pi_3(" <> ts[t] <> ") = " <> r[[1]] <> " to " <> e2[tolR], e < tolR];
      AppendTo[cmpList, {3, t, r[[1]], r[[2]], tolR, e}]], {r, ptPi3Refs[t]}],
    Print["  Pi_3(", ts[t], "): not yet assembled"]]], {t, {5, 15/2, 10, 15, 20}}];

(* ============================== S6  controls on R ============================== *)
section["S6  controls: a wrong sign or a wrong Q power in R misses every reference"];
Do[Module[{rows = Select[cmpList, #[[1]] == k &], misses = {}},
   Do[Module[{t = c[[2]], ref = c[[4]], thr = Max[10^-12, 1000 c[[5]]], smp, p, trm},
      smp = SelectFirst[samples[k], #["t"] == t &]; p = smp["period"]; trm = smp["terms"];
      Do[Module[{x = tq[[2]]},
         AppendTo[misses, {"sign of " <> tq[[1]], Abs[(p - 2 x)/ref - 1], thr}];
         AppendTo[misses, {"Q^2 on " <> tq[[1]], Abs[(p + (qN^2 - 1) x)/ref - 1], thr}]], {tq, trm}];
      AppendTo[misses, {"row times Q^2", Abs[qN^2 p/ref - 1], thr}]], {c, rows}];
   If[misses =!= {},
    Print["  ray ", k, ": ", Length[misses], " wrong-R variants over ", Length[rows], " reference(s); smallest miss per variant: ",
     Normal[Map[e2, GroupBy[misses, First -> (#[[2]] &), Min]]]];
    ctrl["ray " <> ToString[k] <> ": every wrong sign, wrong Q power and the row times Q^2 miss every reference by more than max(1e-12, 1000 x tolerance)",
     AllTrue[misses, #[[2]] > #[[3]] &]]]], {k, 0, 6}];

(* ============================== S7  output ============================== *)
section["S7  output"];
rayData[k_] := {"k" -> k, "dd" -> {1, 1, 1, 2, 3, 4}, "T" -> 20, "h" -> ptH, "t0" -> 5/4, "samples" -> samples[k], "failure" -> None,
   "missing" -> Complement[grid, #["t"] & /@ samples[k]], "labels" -> need[k], "row" -> ptRsym[[k + 1]],
   "note" -> "route 2 ray period Pi_" <> ToString[k] <> "(t) = sum_b R_kb T_b(t) along X = xi + t d (d = {1,1,1,2,3,4}, h = -1/50 - I), T_b the canonical thimbles (E6TThimble, GK 12/25, " <>
     "tol 1e-20, 60/100/140 digits for t <= 10/15/20) of e6-thimble-prod; samples <|t, period, labels, terms, vlibPeriod, crossDev, source|>; the sample format of e6lg-lr (t, period)"};
Put[{"format" -> "e6lg-lr, one entry per ray in perRay", "dd" -> {1, 1, 1, 2, 3, 4}, "h" -> ptH, "T" -> 20, "rays" -> Range[0, 6], "perRay" -> Table[rayData[k], {k, 0, 6}],
   "R" -> ptRsym, "labels" -> ptLabels, "status" -> Normal[Counts[Values[st]]], "complete" -> complete, "checks" -> <|"passed" -> nPass, "failed" -> nFail, "controls" -> nCtrl,
     "controlsDetected" -> nCtrlSeen, "failList" -> failList|>, "date" -> DateString[], "host" -> $MachineName}, outDir <> "/e6-ray-periods.m"];
Do[Put[rayData[k], outDir <> "/e6lg-lr-k" <> ToString[k] <> "_r2.m"], {k, 0, 6}];
(* 12 significant digits, plain scientific notation, for the table *)
sci[x_] := If[x == 0, "0", Module[{v = N[x, 30], ex}, ex = Floor[Log10[Abs[v]]]; ToString[NumberForm[N[v/10^ex], {12, 11}]] <> "e" <> ToString[ex]]];
fmtC[z_] := sci[Re[z]] <> If[Im[z] < 0, " - ", " + "] <> sci[Abs[Im[z]]] <> "*I";
Module[{lines},
  lines = Join[{"# e6-thimble-prod: the ray periods Pi_k(t) (12 significant digits; '-' = not assembled yet). " <> DateString[],
     "# t | Pi_0 | Pi_1 | Pi_2 | Pi_3 | Pi_4 | Pi_5 | Pi_6 | largest v-lib cross-check deviation of the row's labels at t"},
    Table[StringRiffle[Join[{ts[t]}, Table[Module[{s = SelectFirst[samples[k], #["t"] == t &]}, If[AssociationQ[s], fmtC[s["period"]], "-"]], {k, 0, 6}],
       {Module[{c = Select[Flatten[Table[Module[{s = SelectFirst[samples[k], #["t"] == t &]}, If[AssociationQ[s], s["crossDev"], Nothing]], {k, 0, 6}]], NumericQ]}, If[c === {}, "-", e2[Max[c]]]]}], " | "], {t, grid}]];
  Export[outDir <> "/e6-ray-periods-table.txt", StringRiffle[lines, "\n"] <> "\n", "Text"]];
Print["  written: ", outDir, "/e6-ray-periods.m, e6lg-lr-k<0..6>_r2.m, e6-ray-periods-table.txt"];
section["SUMMARY"];
Print["  E6TThimble values ", nMainDone, " of ", nMain, ", v-lib values ", nCrossDone, " of ", nCross, ";  samples per ray ", Table[Length[samples[k]], {k, 0, 6}], " of ", Length[grid]];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected", tm[]];
If[failList =!= {}, Print["  failed: ", failList]];
Which[
 nFail > 0, Print["SOME CHECKS FAILED"]; Exit[1],
 ! complete, Print["NO CHECK FAILED, BUT RESULTS ARE MISSING (INCOMPLETE)"]; Exit[0],
 True, Print["ALL CHECKS PASSED"]; Exit[0]];
