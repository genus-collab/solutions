(* ---- TypeECRC scripts package, folder e6-iritani (Section 16 of main_E_backup.tex: the Iritani form of the CRC for E6).
   This block was inserted by the packer (pack-e6i.pl); the script below it is the original one with the path replacements listed in
   e6-iritani/PACKAGE.txt.  The package is located from this script's own path (the first element of $ScriptCommandLine, under
   "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth folders below scripts/e6-iritani:
     pkgIRoot = scripts/e6-iritani,  pkgRoot = scripts,  pkgProj = the folder that contains scripts/
     pkgData  = scripts/data              the shared data of the package (data/e6/e6-group-data.m)
     pkgSP    = scripts/e6-iritani/data   the inputs, in the folder layout of the original runs: every path that pointed into the scratch
                                           folder of the original runs now starts with pkgSP
     pkgCode  = scripts/e6-iritani        the code (the scripts and the libraries they load), in the same layout
     pkgOut   = scripts/out/e6-iritani    everything this script writes
   Writes (Put, PutAppend, Export, DumpSave, CreateDirectory) go through pkgPut, pkgPutAppend, ...: a target under pkgSP (or pkgData) is
   moved to the same relative path under pkgOut (pkgData: under pkgOut/scripts-data), so the shipped inputs are never overwritten; each
   redirection is printed as a line "[pkg] write -> ...".  Reads (Get, Import) go through pkgGet, pkgImport: a file that THIS run has
   written is read back from pkgOut; pkgGet loads a Wolfram library (.wl, .wls) under pkgSP from its packaged copy under pkgCode when
   there is one (the copy with the same path replacements); everything else is read where it is (Import, FileHash and the like always
   read the shipped, unmodified files).  pkgArgPath[s] reads a file argument relative to pkgSP unless it is an absolute path.  ---- *)
Global`pkgDepth = 3;
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e6-iritani";
If[! DirectoryQ[Global`pkgSP] || ! FileExistsQ[Global`pkgData <> "/e6/e6-group-data.m"],
  Print["FAIL  package data not found (", Global`pkgSP, ", ", Global`pkgData, "/e6/e6-group-data.m)"]; Exit[2]];
If[! DirectoryQ[Global`pkgOut], Quiet[CreateDirectory[Global`pkgOut, CreateIntermediateDirectories -> True]]];
Global`pkgWritten = {};
Global`pkgW[f_String] := Module[{g = StringReplace[f, "\\" -> "/"]}, Which[
    StringStartsQ[g, Global`pkgSP <> "/"], Global`pkgOut <> StringDrop[g, StringLength[Global`pkgSP]],
    StringStartsQ[g, Global`pkgData <> "/"], Global`pkgOut <> "/scripts-data" <> StringDrop[g, StringLength[Global`pkgData]],
    True, f]];
Global`pkgW[f_] := f;
Global`pkgPrep[f_String] := Module[{g = Global`pkgW[f]},
   If[g =!= f, Quiet[CreateDirectory[DirectoryName[g], CreateIntermediateDirectories -> True]]; Print["[pkg] write -> ", g]];
   Global`pkgWritten = Union[Global`pkgWritten, {g}]; g];
Global`pkgPrep[f_] := f;
Global`pkgPut[x___, f_String] := Put[x, Global`pkgPrep[f]];
Global`pkgPut[x___] := Put[x];
Global`pkgPutAppend[x___, f_String] := PutAppend[x, Global`pkgPrep[f]];
Global`pkgPutAppend[x___] := PutAppend[x];
Global`pkgExport[f_String, x___] := Export[Global`pkgPrep[f], x];
Global`pkgExport[x___] := Export[x];
Global`pkgDumpSave[f_String, x___] := DumpSave[Global`pkgPrep[f], x];
Global`pkgDumpSave[x___] := DumpSave[x];
Global`pkgCreateDirectory[f_String, ___] := With[{g = Global`pkgW[f]}, If[DirectoryQ[g], g, CreateDirectory[g, CreateIntermediateDirectories -> True]]];
Global`pkgCreateDirectory[x___] := CreateDirectory[x];
Global`pkgWrittenQ[f_String] := MemberQ[Global`pkgWritten, Global`pkgW[f]];
Global`pkgWrittenQ[_] := False;
Global`pkgCodeOf[f_String] := Module[{g = StringReplace[f, "\\" -> "/"], c},
   If[StringStartsQ[g, Global`pkgSP <> "/"] && StringEndsQ[g, {".wl", ".wls"}],
    c = Global`pkgCode <> StringDrop[g, StringLength[Global`pkgSP]]; If[FileExistsQ[c], c, f], f]];
Global`pkgGet[f_String, o___] := Get[If[Global`pkgWrittenQ[f], Global`pkgW[f], Global`pkgCodeOf[f]], o];
Global`pkgGet[x___] := Get[x];
Global`pkgImport[f_String, o___] := Import[If[Global`pkgWrittenQ[f], Global`pkgW[f], f], o];
Global`pkgImport[x___] := Import[x];
Global`pkgArgPath[s_String] := With[{u = StringTrim[s]}, If[StringStartsQ[u, "/"] || StringMatchQ[u, RegularExpression["^[A-Za-z]:[/\\\\].*"]], u, Global`pkgSP <> "/" <> u]];
Print["[pkg] e6-iritani package: script ", Global`pkgScript, "; inputs ", Global`pkgSP, "; outputs ", Global`pkgOut];
(* ---- end of the package block; the original script follows ---- *)
(* vf6-transport.wls -- agent verify, link F6, part 1: the certified event history -> the canonical classes.
   Own implementation, nothing of the tracker's code is loaded (only e6-def.wl's literal VTDefStrings and the result files).
   A  integrity and tiling of the 31 certified pieces (start + 30 jobs): status, code manifests = tracker-v3 SHA256SUMS, subintervals tile.
   B  boundary continuity (B7), own exact-rational check: overlapping balls of the same label, radius sum < pi, and the root of label b
      (exp of its ball) disjoint from the roots of every other label (exact, pi in rational bounds), in every piece's start and end set.
   C  own re-application of the insert/release rule to the bend lists, in certified time order per string; every recorded bendsBefore,
      every end list and every next start list must be reproduced; lists at 5/4 = VTDefStrings = the classes agent's lists.
   D  INDEPENDENT GEOMETRIC VALIDITY at every piece boundary: with the certified balls of ell_j (interval arithmetic, exact rationals) the
      bend list in force there is a taut string: no obstacle j:n on any closed edge except its own end vertices (B1), and every non-hairpin
      turn has the sign of its side (B2).  This does not use any event record.
   E  composition of the certified event list.
   Controls (each must be DETECTED). *)
t00 = AbsoluteTime[];
SP = Global`pkgSP <> "/";
FO = SP <> "route2/vtrack/final-out/"; TV = SP <> "route2/vtrack/final/trule/tracker-v3/"; OUT = SP <> "route2/links/verify/";
npass = 0; nfail = 0; nctl = 0; nctlDet = 0;
chk[name_, ok_, info_: ""] := (If[TrueQ[ok], npass++; Print["PASS  ", name, "  ", info], nfail++; Print["FAIL  ", name, "  ", info]]; TrueQ[ok]);
ctl[name_, detected_, info_: ""] := (nctl++; If[TrueQ[detected], nctlDet++; Print["CONTROL detected:     ", name, "  ", info], nfail++; Print["FAIL CONTROL NOT detected: ", name, "  ", info]]);
sha[f_] := FileHash[f, "SHA256", All, "HexString"];
tm[] := ToString[Round[AbsoluteTime[] - t00, 0.1]] <> " s";

(* ---------------- inputs ---------------- *)
sums = Association[Map[(StringReplace[#[[2]], StartOfString ~~ "*" -> ""] -> #[[1]]) &, StringSplit /@ Select[ReadList[TV <> "SHA256SUMS.txt", String], StringLength[#] > 64 &]]];
codeFiles = {"vt-arith.wl", "vt-core.wl", "vt-events.wl", "vt-wall.wl", "e6-def.wl", "vtrack-job.wls", "data/e6-coef.m", "vtrack-start.wls", "start-theory.wls"};
chk["A0 tracker-v3 code files on disk = its SHA256SUMS.txt", AllTrue[codeFiles, sha[TV <> #] === sums[#] &], StringTake[sums["vt-events.wl"], 8]];
want = <|"vt-arith.wl" -> sums["vt-arith.wl"], "vt-core.wl" -> sums["vt-core.wl"], "vt-events.wl" -> sums["vt-events.wl"], "vt-wall.wl" -> sums["vt-wall.wl"],
   "DEF" -> sums["e6-def.wl"], "vtrack-job.wls" -> sums["vtrack-job.wls"], "coef" -> sums["data/e6-coef.m"]|>;
chk["A0 the pinned hashes: DEF dc2c1b61, coef 894ab358, vt-events ee8fb94c", StringTake[want["DEF"], 8] === "dc2c1b61" && StringTake[want["coef"], 8] === "894ab358" && StringTake[want["vt-events.wl"], 8] === "ee8fb94c"];
Global`pkgGet[TV <> "e6-def.wl"];                                       (* literal definitions only: VTDefStrings, VTDefLabels *)
labels = VTDefLabels; specs = VTDefStrings;
canon = specs[[All, "canon"]];
st = Global`pkgGet[FO <> "results/start.m"]; th = Global`pkgGet[FO <> "results/start-theory.m"];
jobDirs = Select[FileNames["*", FO <> "results"], DirectoryQ];
jobs = SortBy[Global`pkgGet[# <> "/result.m"] & /@ jobDirs, #["T1"] &];
Print["read ", Length[jobs], " job results  (", tm[], ")"];

(* ---------------- A: integrity and tiling ---------------- *)
okA[js_, s_] := Module[{bad = {}},
   Do[Module[{j = js[[i]], subs},
      If[! (j["status"] === "CERTIFIED" && j["fail"] === None && j["tReached"] === j["T2"]), AppendTo[bad, {i, "status"}]];
      If[KeySort[j["manifest"]] =!= KeySort[want], AppendTo[bad, {i, "manifest"}]];
      If[j["mode"] =!= If[j["T2"] <= 5/4, "evolve", "fixed"], AppendTo[bad, {i, "mode"}]];
      subs = j["subs"];
      If[! (subs[[1, "t"]] === j["T1"] && AllTrue[Range[Length[subs] - 1], subs[[# + 1, "t"]] === subs[[#, "t"]] + subs[[#, "rho"]] &] &&
          subs[[-1, "t"]] + subs[[-1, "rho"]] === j["T2"] && AllTrue[subs[[All, "rho"]], # > 0 &]), AppendTo[bad, {i, "subintervals"}]];
      If[i > 1 && js[[i - 1, "T2"]] =!= j["T1"], AppendTo[bad, {i, "tiling"}]]], {i, Length[js]}];
   If[! (s["ok"] === True && s["checks"] === {50, 0} && s["R"] === 1/500 && s["tEnd"] === 1/1000 && js[[1, "T1"]] === s["tEnd"] && js[[-1, "T2"]] === 6), AppendTo[bad, {0, "start/ends"}]];
   If[! AllTrue[Intersection[Keys[s["manifest"]], Keys[want]], s["manifest"][#] === want[#] &], AppendTo[bad, {0, "start manifest"}]];
   bad];
badA = okA[jobs, st];
chk["A1 31 pieces: start (0, 1/1000] (R = 1/500, 50/0) and 30 jobs CERTIFIED, tiling (0, 6] exactly, subintervals tile each job, evolve iff T2 <= 5/4, code manifests = tracker-v3",
  badA === {} && Length[jobs] == 30, ToString[badA]];
chk["A2 start-theory ok, labelsOK, bound to this start.m (sha256)", th["ok"] === True && th["labelsOK"] === True && th["startSha"] === sha[FO <> "results/start.m"]];
chk["A3 start manifest code = tracker-v3 (vtrack-start.wls, vt-*.wl, DEF, coef)", AllTrue[Intersection[Keys[st["manifest"]], Keys[want]], st["manifest"][#] === want[#] &] &&
   Lookup[st["manifest"], "vtrack-start.wls", sums["vtrack-start.wls"]] === sums["vtrack-start.wls"], ToString[Keys[st["manifest"]]]];
Module[{j2 = jobs}, j2[[7, "status"]] = "FAILED"; ctl["A-c1 a job with status FAILED", okA[j2, st] =!= {}]];
Module[{j2 = jobs}, j2[[3, "subs", 4, "rho"]] = j2[[3, "subs", 4, "rho"]]/2; ctl["A-c2 a gap in the subintervals of one job", okA[j2, st] =!= {}]];
Module[{j2 = jobs}, j2[[12, "manifest", "vt-events.wl"]] = "0000"; ctl["A-c3 another vt-events.wl hash in one job", okA[j2, st] =!= {}]];

(* ---------------- B: boundary continuity (own exact check) ---------------- *)
piLo = 3141592653589793238462643383279/10^30; piHi = piLo + 1/10^30;
chk["B0 rational pi bounds piLo < pi < piHi (60-digit check)", N[Pi - piLo, 60] > 0 && N[piHi - Pi, 60] > 0];
overlapQ[b1_, b2_] := Module[{d = b1[[1]] - b2[[1]]}, Re[d]^2 + Im[d]^2 <= (b1[[2]] + b2[[2]])^2];
(* exp(ball1) and exp(ball2) disjoint: |z - 2 pi i n| > r1 + r2 for every integer n, z = c1 - c2 *)
expDisjointQ[b1_, b2_] := Module[{z = b1[[1]] - b2[[1]], rr = b1[[2]] + b2[[2]], n0},
   n0 = Round[N[Im[z]/(2 Pi), 30]];
   If[Abs[Re[z]] > rr, True,
    AllTrue[Range[n0 - 2, n0 + 2], Function[n, Module[{lo = Im[z] - 2 n piHi, hi = Im[z] - 2 n piLo, m2},
        m2 = If[lo <= 0 <= hi, 0, Min[lo^2, hi^2]]; Re[z]^2 + m2 > rr^2]]]]];
distinctSetQ[bs_] := AllTrue[Subsets[Range[7], {2}], expDisjointQ[bs[[#[[1]]]], bs[[#[[2]]]]] &];
boundaryOK[bE_, bS_] := AllTrue[Range[7], overlapQ[bE[[#]], bS[[#]]] && bE[[#, 2]] + bS[[#, 2]] < piLo &] &&
   AllTrue[Flatten[Table[If[b == c, Nothing, {b, c}], {b, 7}, {c, 7}], 1], expDisjointQ[bE[[#[[1]]]], bS[[#[[2]]]]] &];
bnd = Prepend[Table[{jobs[[i, "T2"]], jobs[[i, "endBalls"]], jobs[[i + 1, "startBalls"]]}, {i, Length[jobs] - 1}], {1/1000, st["endBalls"], jobs[[1, "startBalls"]]}];
bres = boundaryOK[#[[2]], #[[3]]] & /@ bnd;
chk["B1 at all 30 boundaries (1/1000 = start | E01, ..., 23/4): same label overlaps, radius sum < pi, other labels' roots disjoint => same root, same log branch",
  And @@ bres, ToString[Pick[bnd[[All, 1]], bres, False]]];
dres = Join[{distinctSetQ[st["endBalls"]]}, Flatten[{distinctSetQ[#["startBalls"]], distinctSetQ[#["endBalls"]]} & /@ jobs]];
chk["B2 in every piece's start and end set the 7 roots are pairwise distinct (exp-disjoint balls)", And @@ dres, ToString[Count[dres, False]]];
maxR = Max[Flatten[{st["endBalls"][[All, 2]], Table[{j["startBalls"][[All, 2]], j["endBalls"][[All, 2]]}, {j, jobs}]}]];
Print["  largest ball radius at a boundary: ", N[maxR, 3]];
Module[{bS = bnd[[2, 3]]}, bS[[1, 1]] += 2 Pi I; bS[[1, 1]] = Rationalize[N[bS[[1, 1]], 60], 0];
  ctl["B-c1 label 2 moved to the next log branch (+2 pi i) at t = 3/20", ! boundaryOK[bnd[[2, 2]], bS]]];
Module[{bS = bnd[[5, 3]]}, bS[[{1, 4}]] = bS[[{4, 1}]]; ctl["B-c2 labels 2 and 1 swapped at t = 47/100", ! boundaryOK[bnd[[5, 2]], bS]]];
Module[{bS = bnd[[9, 3]]}, bS[[{4, 7}]] = bS[[{7, 4}]]; ctl["B-c3 labels 1 and 3 (same cluster) swapped at t = 21/20", ! boundaryOK[bnd[[9, 2]], bS]]];

(* ---------------- C: own re-application of the rule ---------------- *)
apply1[list_, ev_] := Module[{e = ev["edge"], obs = ev["obstacle"], sd = ev["side"]},
   Switch[ev["type"],
    "insert", If[! (1 <= e <= Length[list] + 1), Return[$Failed]];
     If[MatrixQ[obs] (* a group: obstacles in foot order *), Join[Take[list, e - 1], Transpose[{obs, sd}], Drop[list, e - 1]],
      Join[Take[list, e - 1], {{obs, sd}}, Drop[list, e - 1]]],
    "release", If[! (1 <= ev["bend"] <= Length[list]), Return[$Failed]]; Drop[list, {ev["bend"]}],
    _, $Failed]];
(* chain: returns {problems, lists at each job end} *)
chain[js_, startLists_, canonL_] := Module[{cur = startLists, probs = {}, ends = {}},
   Do[Module[{j = js[[i]], sev},
      If[j["startBends"] =!= cur, AppendTo[probs, {j["T1"], "start lists /= previous end lists"}]; cur = j["startBends"]];
      If[! SubsetQ[{"sameArg", "insert", "release", "farSwitch"}, Union[j["events"][[All, "type"]]]], AppendTo[probs, {j["T1"], "unknown event type"}]];
      sev = Select[j["events"], MemberQ[{"insert", "release"}, #["type"]] &];
      If[j["mode"] === "fixed" && sev =!= {}, AppendTo[probs, {j["T1"], "string event in a fixed piece"}]];
      Do[Module[{lab = labels[[s]], es},
         es = SortBy[Select[sev, #["string"] === lab &], #["tlo"] &];
         If[! AllTrue[Range[Length[es] - 1], es[[#, "thi"]] < es[[# + 1, "tlo"]] &], AppendTo[probs, {j["T1"], lab, "enclosures not ordered"}]];
         Do[If[ev["bendsBefore"] =!= cur[[s]], AppendTo[probs, {j["T1"], lab, "bendsBefore", ev["tlo"]}]];
          cur[[s]] = apply1[cur[[s]], ev];
          If[cur[[s]] === $Failed, AppendTo[probs, {j["T1"], lab, "bad index"}]; Return[]], {ev, es}]], {s, 7}];
      If[j["endBends"] =!= cur, AppendTo[probs, {j["T2"], "end lists /= own re-application"}]];
      AppendTo[ends, {j["T2"], cur}];
      If[j["T2"] === 5/4 && cur =!= canonL, AppendTo[probs, {5/4, "lists at 5/4 /= canonical"}]];
      If[j["mode"] === "fixed" && (j["startBends"] =!= canonL || j["endBends"] =!= canonL), AppendTo[probs, {j["T1"], "fixed piece not canonical"}]]], {i, Length[js]}];
   {probs, ends}];
chk["C0 the start regime ends with straight strings (empty lists) and E01 starts from them ('bends=straight')",
  st["endBends"] === ConstantArray[{}, 7] && jobs[[1, "startBends"]] === ConstantArray[{}, 7] && jobs[[1, "params", "start"]] === "straight"];
{probC, endsC} = chain[jobs, st["endBends"], canon];
chk["C1 own re-application: every bendsBefore, every end list and every next start list reproduced; lists at 5/4 = VTDefStrings; fixed pieces canonical",
  probC === {}, ToString[Short[probC, 4]]];
Module[{cl = Global`pkgGet[SP <> "route2/s2/classes/data/e6classes-data.m"], conv},
  conv[l_] := Map[{ToExpression /@ StringSplit[#[[1]], ":"], #[[2]]} &, l];
  chk["C2 VTDefStrings canonical lists = the classes agent's lists (e6classes-data.m, bends125) for all 7 labels",
   AllTrue[Range[7], conv[cl["canon"][labels[[#]]]["bends125"]] === canon[[#]] &]]];
(* controls on the chain *)
probe[name_, detected_] := Print["PROBE (reported, not counted): ", name, "  -> ", If[TrueQ[detected], "detected", "NOT detected"]];
evIdx[js_, lab_, tl_] := Module[{r = None}, Do[Do[If[KeyExistsQ[js[[i, "events", k]], "string"] && js[[i, "events", k, "string"]] === lab && Abs[N[js[[i, "events", k, "tlo"]] - tl]] < 10^-3, r = {i, k}], {k, Length[js[[i, "events"]]]}], {i, Length[js]}]; r];
ctlChain[name_, js_, cn_: canon] := ctl[name, chain[js, st["endBends"], cn][[1]] =!= {}, ToString[Short[chain[js, st["endBends"], cn][[1]], 1]]];
Module[{j2 = jobs, a = evIdx[jobs, "2''", 0.02544], b = evIdx[jobs, "2''", 0.03148]},
  {j2[[a[[1]], "events", a[[2]], "tlo"]], j2[[b[[1]], "events", b[[2]], "tlo"]]} = {j2[[b[[1]], "events", b[[2]], "tlo"]], j2[[a[[1]], "events", a[[2]], "tlo"]]};
  {j2[[a[[1]], "events", a[[2]], "thi"]], j2[[b[[1]], "events", b[[2]], "thi"]]} = {j2[[b[[1]], "events", b[[2]], "thi"]], j2[[a[[1]], "events", a[[2]], "thi"]]};
  ctlChain["C-c1 string 2'': the inserts 4:1 and 1:0 in swapped order", j2]];
Module[{j2 = jobs, a = evIdx[jobs, "1", 0.7632]}, j2[[a[[1]], "events", a[[2]], "side"]] = -1; ctlChain["C-c2 string 1: insert 5:-2 with the other side", j2]];
Module[{j2 = jobs, a = evIdx[jobs, "1'", 0.06813]}, j2[[a[[1]], "events", a[[2]], "obstacle"]] = {4, 2}; ctlChain["C-c3 string 1': first insert at the lift 4:2 instead of 4:1", j2]];
Module[{j2 = jobs, a = evIdx[jobs, "3", 0.0938]}, j2[[a[[1]], "events"]] = Delete[j2[[a[[1]], "events"]], a[[2]]]; ctlChain["C-c4 string 3: its first insert (4:1) removed", j2]];
Module[{j2 = jobs, a = evIdx[jobs, "2", 0.50193]}, j2[[a[[1]], "events", a[[2]], "obstacle"]] = Reverse[j2[[a[[1]], "events", a[[2]], "obstacle"]]];
  j2[[a[[1]], "events", a[[2]], "side"]] = Reverse[j2[[a[[1]], "events", a[[2]], "side"]]]; ctlChain["C-c5 string 2: the t* group inserted in the reversed foot order", j2]];
Module[{j2 = jobs, a = evIdx[jobs, "1''", 0.4275]}, j2[[a[[1]], "events"]] = Append[j2[[a[[1]], "events"]],
    <|"type" -> "release", "bend" -> 1, "string" -> "1''", "tlo" -> 4276/10000, "thi" -> 4277/10000, "bendsBefore" -> {}|>]; ctlChain["C-c6 string 1'': a spurious release", j2]];
Module[{j2 = jobs}, j2[[6, "startBends", 2, 1, 2]] *= -1; ctlChain["C-c7 job E06 starts from a list with one side flipped", j2]];
Module[{cn = canon}, cn[[6, 2, 2]] *= -1; ctlChain["C-c8 a wrong canonical list (1'': side of 4:2 flipped)", jobs, cn]];

(* ---------------- D: independent geometric validity at every boundary ---------------- *)
l50lo = Floor[N[Log[50], 50] 10^30]/10^30; l50hi = l50lo + 2/10^30;
chk["D0 rational bounds of log 50", N[Log[50] - l50lo, 60] > 0 && N[l50hi - Log[50], 60] > 0];
piI = Interval[{piLo, piHi}];
reI[b_] := Interval[{Re[b[[1]]] - b[[2]], Re[b[[1]]] + b[[2]]}]; imI[b_] := Interval[{Im[b[[1]]] - b[[2]], Im[b[[1]]] + b[[2]]}];
vtx[bs_, {j_, n_}] := {reI[bs[[j]]], imI[bs[[j]]] + 2 n piI};
farV[bs_, k0_] := Module[{res = reI /@ bs}, {Interval[{l50lo, l50hi}] + Interval[{Max[Min /@ res], Max[Max /@ res]}], k0 piI}];
pos[x_] := Min[x] > 0; neg[x_] := Max[x] < 0;
(* validity of one string: returns {ok, nObstacleTests, nTurnTests, problems} *)
validString[bs_, spec_, list_] := Module[{ids, V, nE, probs = {}, nObs = 0, nTurn = 0},
   ids = Join[{{spec["jo"], spec["nStart"]}}, list[[All, 1]], {"F"}];
   V = Join[{vtx[bs, ids[[1]]]}, vtx[bs, #] & /@ list[[All, 1]], {farV[bs, spec["k0"]]}];
   nE = Length[V] - 1;
   Do[Module[{A = V[[e]], B = V[[e + 1]], u, v, lo, hi},
      u = B[[1]] - A[[1]]; v = B[[2]] - A[[2]];
      lo = Min[Min[A[[2]]], Min[B[[2]]]]; hi = Max[Max[A[[2]]], Max[B[[2]]]];
      Do[Module[{nlo = Floor[N[(lo - Max[imI[bs[[j]]]])/(2 Pi)]] - 2, nhi = Ceiling[N[(hi - Min[imI[bs[[j]]]])/(2 Pi)]] + 2},
         Do[If[MemberQ[{ids[[e]], ids[[e + 1]]}, {j, n}], Continue[]];
          Module[{O = vtx[bs, {j, n}], x, y, c, f, fmq},
           nObs++;
           x = O[[1]] - A[[1]]; y = O[[2]] - A[[2]];
           c = y u - x v; f = x u + y v; fmq = (O[[1]] - B[[1]]) u + (O[[2]] - B[[2]]) v;
           If[! (pos[c] || neg[c] || neg[f] || pos[fmq]), AppendTo[probs, {"obstacle on edge", e, {j, n}}]]], {n, nlo, nhi}]], {j, 7}]], {e, nE}];
   Do[Module[{P = V[[k - 1]], W = V[[k]], Nx = V[[k + 1]], T, sd = list[[k - 1, 2]]},
      If[ids[[k - 1]] === ids[[k + 1]], Continue[]];                (* hairpin: turn exactly pi, structural *)
      nTurn++;
      T = (Nx[[2]] - W[[2]]) (W[[1]] - P[[1]]) - (Nx[[1]] - W[[1]]) (W[[2]] - P[[2]]);
      If[! If[sd > 0, pos[T], neg[T]], AppendTo[probs, {"turn", k - 1, ids[[k]], sd}]]], {k, 2, nE}];
   {probs === {}, nObs, nTurn, probs}];
validSet[bs_, lists_] := Table[validString[bs, specs[[s]], lists[[s]]], {s, 7}];
dTimes = Join[{{1/1000, st["endBalls"], st["endBends"], "start end"}},
   Flatten[Table[{{j["T1"], j["startBalls"], j["startBends"], "job start"}, {j["T2"], j["endBalls"], j["endBends"], "job end"}}, {j, jobs}], 1]];
dRes = Table[Module[{r = validSet[d[[2]], d[[3]]]}, {d[[1]], d[[4]], And @@ r[[All, 1]], Total[r[[All, 2]]], Total[r[[All, 3]]], Select[r[[All, 4]], # =!= {} &]}], {d, dTimes}];
Print["  D: ", Length[dTimes], " (time, ball set, list set) triples checked; obstacle tests ", Total[dRes[[All, 4]]], ", turn tests ", Total[dRes[[All, 5]]], "  (", tm[], ")"];
chk["D1 at every piece boundary (61 ball sets, t = 1/1000 .. 6) every recorded bend list is a VALID taut string for the certified balls: no obstacle on a closed edge, every non-hairpin turn has its side's sign",
  And @@ dRes[[All, 3]], ToString[Short[Select[dRes, ! #[[3]] &][[All, {1, 2, 6}]], 3]]];
Module[{bs = jobs[[27, "startBalls"]], l2 = canon},
  l2[[1, 1, 2]] = -1; ctl["D-c1 string 2 at t = 5 with the side of its first bend 4:3 flipped", ! (And @@ validSet[bs, l2][[All, 1]])];
  l2 = canon; l2[[4]] = {{{5, -2}, -1}}; ctl["D-c2 string 1 at t = 5 with the side of 5:-2 flipped", ! (And @@ validSet[bs, l2][[All, 1]])];
  l2 = canon; l2[[5, 2, 1]] = {5, 0}; probe["D-p3 string 1' at t = 5 with bend 5:-1 replaced by the lift 5:0", ! (And @@ validSet[bs, l2][[All, 1]])];
  l2 = canon; l2[[7]] = Delete[l2[[7]], 3]; probe["D-p4 string 3 at t = 5 with its bend 5:-1 removed", ! (And @@ validSet[bs, l2][[All, 1]])]];
Module[{bs = st["endBalls"], l2 = ConstantArray[{}, 7]},
  l2[[5]] = {{{4, 1}, 1}}; ctl["D-c5 string 1' at t = 1/1000 with the bend 4:1 it acquires only at 0.068", ! (And @@ validSet[bs, l2][[All, 1]])]];
Module[{bs = jobs[[1, "endBalls"]], l2 = jobs[[1, "endBends"]]},
  l2[[2]] = Delete[l2[[2]], 1]; probe["D-p6 string 2'' at t = 3/20 without the bend 1:0 inserted at 0.0315", ! (And @@ validSet[bs, l2][[All, 1]])]];

(* ---------------- E: composition ---------------- *)
allEv = Flatten[jobs[[All, "events"]], 1];
cnt = Counts[allEv[[All, "type"]]];
chk["E1 event types: sameArg 19, insert 28 (string records), farSwitch 1, no release", cnt === <|"sameArg" -> 19, "insert" -> 28, "farSwitch" -> 1|> || KeySort[cnt] === KeySort[<|"sameArg" -> 19, "insert" -> 28, "farSwitch" -> 1|>], ToString[cnt]];
grp = Select[allEv, #["type"] === "insert" && MatrixQ[#["obstacle"]] &];
chk["E2 the group inserts: 4 records (strings 2, 2'', 2', 1') at one enclosure, obstacles {4:2, 5:-1} in foot order with sides {+1, -1}, two labels {4, 5}, foot ranges disjoint and increasing inside (0, 1)",
  Length[grp] == 4 && Sort[grp[[All, "string"]]] === Sort[{"2", "2''", "2'", "1'"}] && Length[Union[grp[[All, {"tlo", "thi"}]]]] == 1 &&
   AllTrue[grp, #["obstacle"] === {{4, 2}, {5, -1}} && #["side"] === {1, -1} && Sort[#["twoLabel"]] === {4, 5} && #["feet"][[1, 2]] < #["feet"][[2, 1]] && 0 < #["feet"][[1, 1]] && #["feet"][[2, 2]] < 1 &],
  ToString[{N[grp[[1, "tlo"]], 12], grp[[1, "kInt"]], N[grp[[1, "feet"]], 5]}]];
fs = Select[allEv, #["type"] === "farSwitch" &];
chk["E3 one far-end switch 1 -> 1' (labels 4 -> 5), its enclosure meets the group enclosure", Length[fs] == 1 && fs[[1, "from"]] == 4 && fs[[1, "to"]] == 5 &&
   fs[[1, "tlo"]] <= grp[[1, "thi"]] && grp[[1, "tlo"]] <= fs[[1, "thi"]], ToString[N[fs[[1, {"tlo", "thi"}]], 13]]];
hp = Select[allEv, KeyExistsQ[#, "hairpinAt"] &];
Print["  hairpin inserts: ", {#["string"], #["obstacle"], #["hairpinAt"], N[#["tlo"], 10]} & /@ hp];

Global`pkgPut[<|"probC" -> probC, "endsC" -> endsC, "dRes" -> dRes[[All, {1, 2, 3, 4, 5}]], "boundaries" -> Transpose[{bnd[[All, 1]], bres}], "counts" -> cnt|>, OUT <> "data/vf6-transport.m"];
Print[""]; Print["SUMMARY vf6-transport: ", npass, " PASS, ", nfail, " FAIL; controls detected ", nctlDet, " of ", nctl, "  (", tm[], ")"];
