(* e7-R.wls -- exact R_E7, STEP 6: R recomputed from the CERTIFIED files of the final run (E7 analogue of E6's links/F6/f6-R.wls).
   Inputs: the final run's copy-back PROJECT/cluster/e7-track-final (results/start.m, results/start-theory.m, results/jobs/*/result.m,
   results/jobs/assembly.m, results/VERDICT.txt, the pinned e7-defdata.m), Step 1's exact table work/route2e7/rE7/data/e7-orb.m, op7's R.
   (0) INTEGRITY: the assembly is certified on (0, 6] and records the sha256 of the start, the theory and the 25 job results: each file present
       has exactly that hash; the verdict reads CERTIFIED (0, 6]; the definitions data are the pinned file.
   (1) HEIGHT INDICES: kStart(b) := sigma_{jo(b)} + 2 nStart(b) (sigma from the certified start, nStart from the definitions) equals the basis
       height index k0(b) (0 over +2, 1 over -2) for all eight labels.
   (2) CLASS REPLAY (an implementation independent of the assembler's): from the straight strings at t = 1/10000 (the start's end lists), apply the
       certified string events of every task in time order (single inserts at position `edge`, group inserts in foot order from `edge`, releases of the bend at position `bend`); every
       event's recorded bendsBefore must equal the replayed list; every task must start from and end with the replayed lists; at t = 5/4 the lists
       must be the canonical lists of the definitions data; the fixed tasks on [5/4, 6] carry no string event.  So, by the taut-string lemma, the
       continued class of the straight string S_b is the canonical class for t in [5/4, 6].
   (3) R: R[(k,m), b(beta)] = m_beta sign<beta, v> q^(m - kStart(b)) from Step 1's exact table and the certified kStart; equal to Step 1's R and to
       op7's R (64 entries); det R = 16 q^22.  R involves only labels and height indices, not bend lists: it is a class invariant (independent of the
       far-end constant 50, which fixes only the representatives).
   CONTROLS (each must be detected): a side flipped in one insert record; one insert record removed; two labels' sigma exchanged; two strings'
   canonical lists exchanged; Step 1's table with omega^+ data (m_beta negated). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_, info_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l, If[info === "", "", "  " <> info]]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
PJ = Global`TCProj; WK = Global`TCWork;
sha[f_] := FileHash[f, "SHA256", All, "HexString"];
Print["e7-R.wls   ", DateString[]];
FR = PJ <> "/cluster/e7-track-final/";
asm = Get[FR <> "results/jobs/assembly.m"]; st = Get[FR <> "results/start.m"];
ddF = FR <> "work/route2e7/cert7/tracker/data/e7-defdata.m"; defd = Get[ddF];
jobNames = asm["inputs"]["jobs"][[All, 1]];
(* ---------------- (0) integrity ---------------- *)
chk["(0) the final assembly is certified on (0, 6] (version tracker-v3-e7r)", TrueQ[asm["certified"]] && asm["range"] === {0, 6} && asm["version"] === "tracker-v3-e7r"];
chk["(0) the start, the start theory and the 25 job results present have exactly the sha256 the assembly recorded",
  sha[FR <> "results/start.m"] === asm["inputs"]["start"] && sha[FR <> "results/start-theory.m"] === asm["inputs"]["theory"] && Length[jobNames] == 25 &&
   AllTrue[asm["inputs"]["jobs"], sha[FR <> "results/jobs/" <> #[[1]]] === #[[2]] &]];
chk["(0) results/VERDICT.txt reads 'VERDICT: CERTIFIED (0, 6]'", StringStartsQ[Import[FR <> "results/VERDICT.txt", "Text"], "VERDICT: CERTIFIED (0, 6]"]];
chk["(0) the definitions data are the pinned e7-defdata.m (sha256 371b13bb...)", sha[ddF] === "371b13bba8e72a6203bb413d71cd13dd907ed57434aef8f1b88810c5417d65f0"];
labT = defd["labels"]; strings = defd["strings"]; canon = strings[[All, "canon"]];
cluster = AssociationThread[labT -> (If[MemberQ[{"2", "4", "2'"}, #], -2, 2] & /@ labT)];
k0Of[b_] := If[cluster[b] == 2, 0, 1];
(* ---------------- (1) height indices ---------------- *)
kStartOf[sig_] := AssociationThread[labT -> Table[sig[[sp["jo"]]] + 2 sp["nStart"], {sp, strings}]];
kStart = kStartOf[st["sigma"]];
chk["(1) kStart(b) = sigma_jo + 2 nStart(b) = k0(b) (0 over +2, 1 over -2) for all eight labels (sigma from the certified start)",
  AllTrue[labT, kStart[#] == k0Of[#] &], ToString[Normal[kStart]]];
chk["(1) the strings' recorded k0 are the basis height indices", AllTrue[strings, #["k0"] == k0Of[#["label"]] &]];
(* ---------------- (2) the class replay ---------------- *)
jobs = SortBy[Table[Get[FR <> "results/jobs/" <> nm], {nm, jobNames}], #["T1"] &];
replay[jobsIn_, start_] := Module[{cur = start, ok = True, why = {}, nEv = 0, nExp = 0, nGrp = 0, nRel = 0, at54 = None, fixedEvents = 0},
   Do[Module[{sev},
     If[j["startBends"] =!= cur, ok = False; AppendTo[why, {"start lists of the task at T1 = " <> ToString[j["T1"]]}]];
     sev = SortBy[Select[j["events"], MemberQ[{"insert", "release"}, #["type"]] &], {#["tlo"], #["thi"]} &];
     If[j["mode"] === "fixed" && sev =!= {}, fixedEvents += Length[sev]];
     Do[Module[{s = Position[labT, e["string"]][[1, 1]], bl},
        bl = cur[[s]];
        If[e["bendsBefore"] =!= bl, ok = False; AppendTo[why, {"bendsBefore", e["string"], N[e["tlo"], 8]}]];
        Which[
         e["type"] === "insert" && ListQ[e["obstacle"]] && ListQ[e["obstacle"][[1]]],
          nGrp++; nEv++; nExp += Length[e["obstacle"]];
          bl = Join[Take[bl, e["edge"] - 1], Transpose[{e["obstacle"], e["side"]}], Drop[bl, e["edge"] - 1]],
         e["type"] === "insert",
          nEv++; nExp++; bl = Join[Take[bl, e["edge"] - 1], {{e["obstacle"], e["side"]}}, Drop[bl, e["edge"] - 1]],
         e["type"] === "release",
          nEv++; nExp++; nRel++;
          If[! (1 <= e["bend"] <= Length[bl] && bl[[e["bend"]]] === {e["obstacle"], e["side"]}), ok = False; AppendTo[why, {"release record does not match the bend", e["string"], N[e["tlo"], 8]}]];
          bl = Delete[bl, e["bend"]],
         True, ok = False; AppendTo[why, {"unhandled event type", e["type"]}]];
        cur[[s]] = bl], {e, sev}];
     If[j["endBends"] =!= cur, ok = False; AppendTo[why, {"end lists of the task ending at T2 = " <> ToString[j["T2"]]}]];
     If[j["T2"] === 5/4, at54 = cur]], {j, jobsIn}];
   <|"ok" -> ok, "why" -> why, "nEv" -> nEv, "nExp" -> nExp, "nGrp" -> nGrp, "nRel" -> nRel, "at54" -> at54, "end" -> cur, "fixedEvents" -> fixedEvents|>];
chk["(2) the start piece ends with the straight strings (empty lists) at t = 1/10000", st["endBends"] === ConstantArray[{}, 8] && st["tEnd"] === 1/10000];
chk["(2) the tasks tile [1/10000, 6]: consecutive T2 = T1", jobs[[1, "T1"]] === 1/10000 && jobs[[-1, "T2"]] === 6 && AllTrue[Range[24], jobs[[#, "T2"]] === jobs[[# + 1, "T1"]] &]];
rp = replay[jobs, st["endBends"]];
chk["(2) THE REPLAY: every event's bendsBefore, every task's start and end lists agree with the replayed lists", TrueQ[rp["ok"]], ToString[Take[rp["why"], UpTo[3]]]];
chk["(2) 61 string-event records (60 inserts, 7 of them group inserts, and 1 release), 72 events with the groups expanded", rp["nEv"] == 61 && rp["nExp"] == 72 && rp["nGrp"] == 7 && rp["nRel"] == 1,
  ToString[{rp["nEv"], rp["nExp"], rp["nGrp"], rp["nRel"]}]];
chk["(2) at t = 5/4 the replayed lists are the canonical lists of the definitions data", rp["at54"] === canon];
chk["(2) the fixed tasks on [5/4, 6] carry no string event, and the lists at t = 6 are the canonical lists", rp["fixedEvents"] == 0 && rp["end"] === canon];
farSw = Flatten[Select[#["events"], #["type"] === "farSwitch" &] & /@ jobs];
chk["(2) one far-end switch, from label " <> If[farSw === {}, "?", labT[[farSw[[1, "from"]]]]] <> " to " <> If[farSw === {}, "?", labT[[farSw[[1, "to"]]]]] <> " (it changes no class)",
  Length[farSw] == 1 && labT[[farSw[[1, "from"]]]] === "1" && labT[[farSw[[1, "to"]]]] === "1'"];
(* ---------------- (3) R ---------------- *)
orb = Get[WK <> "/route2e7/rE7/data/e7-orb.m"]; tab = orb["table"]; cols = orb["columns"];
Rfrom[tabIn_, kSt_] := Table[Module[{row = AssociationThread[cols -> ConstantArray[0, 8]]},
     Do[If[r["mb"][[l]] != 0, row[r["labels"][[l]]] += r["mb"][[l]] Sign[r["pv"][[l]]] Global`qQ^(r["m"] - kSt[r["labels"][[l]]])], {l, Length[r["posS"]]}];
     Values[row]], {r, tabIn}];
Rcert = Rfrom[tab, kStart];
op7 = Get[WK <> "/route2e7/op7/route2e7-op.m"];
chk["(3) the rows are Part B's chosen rays in order and the columns op7's", tab[[All, "k"]] === orb["chosen"][[All, 1]] && tab[[All, "m"]] === orb["chosen"][[All, 2]] && cols === op7["Rcolumns"]];
chk["(3) R from the certified height indices EQUALS Step 1's R and op7's R (64 entries)", Expand[Rcert - orb["R"]] === ConstantArray[0, {8, 8}] && Expand[Rcert - op7["R"]] === ConstantArray[0, {8, 8}]];
chk["(3) det R = 16 q^22", Expand[Factor[Det[Rcert]] - 16 Global`qQ^22] === 0];
Print["  R (qQ = q = e^{i pi h}; rows ", orb["chosen"], ", columns ", cols, "):"]; Do[Print["    ", InputForm[r]], {r, Rcert}];
(* ---------------- controls ---------------- *)
flipJobs = Module[{js = jobs, i = Position[jobs[[All, "T1"]], 1/1000][[1, 1]], evs, p},
   evs = js[[i, "events"]]; p = FirstPosition[evs, e_ /; e["type"] === "insert" && ! ListQ[e["obstacle"][[1]]], None, {1}][[1]];
   evs[[p, "side"]] = -evs[[p, "side"]]; js[[i, "events"]] = evs; js];
ctrl["a side flipped in one insert record of the task [1/1000, 1/4]: the replay fails", ! TrueQ[replay[flipJobs, st["endBends"]]["ok"]]];
dropJobs = Module[{js = jobs, i = Position[jobs[[All, "T1"]], 1/1000][[1, 1]], evs, p},
   evs = js[[i, "events"]]; p = FirstPosition[evs, e_ /; e["type"] === "insert", None, {1}][[1]];
   js[[i, "events"]] = Delete[evs, p]; js];
ctrl["one insert record removed: the replay fails", ! TrueQ[replay[dropJobs, st["endBends"]]["ok"]]];
ctrl["the sigma of labels 2 and 4 exchanged: some kStart differs from k0 (and R changes)",
  Module[{sg = st["sigma"]}, sg[[{1, 2}]] = sg[[{2, 1}]]; Module[{ks = kStartOf[sg]}, ! AllTrue[labT, ks[#] == k0Of[#] &] && Expand[Rfrom[tab, ks] - op7["R"]] =!= ConstantArray[0, {8, 8}]]]];
ctrl["the canonical lists of strings 2 and 4 exchanged (3' and 3 would be vacuous: their lists coincide): the lists at 5/4 differ", canon[[1]] =!= canon[[2]] && rp["at54"] =!= canon[[{2, 1, 3, 4, 5, 6, 7, 8}]]];
ctrl["Step 1's table with m_beta negated (the omega^+ data): R differs", Module[{t2 = Map[Append[#, "mb" -> -#["mb"]] &, tab]}, Expand[Rfrom[t2, kStart] - op7["R"]] =!= ConstantArray[0, {8, 8}]]];
Put[<|"note" -> "e7-R.wls: R_E7 from the certified files of the final run (Step 6)", "R" -> Rcert, "kStart" -> kStart, "replay" -> KeyDrop[rp, {"at54", "end"}],
   "assemblySha" -> sha[FR <> "results/jobs/assembly.m"], "checks" -> {nPass, nFail}|>, WK <> "/route2e7/rE7/data/e7-R.m"];
Print[""]; Print["=== SUMMARY", tm[]]; Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]; Exit[1]];
