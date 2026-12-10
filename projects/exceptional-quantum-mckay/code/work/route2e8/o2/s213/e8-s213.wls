(* [work] location block inserted by the archive builder (4 Oct 2026; see work/README.md): Global`TCWork = the nearest folder above this file that holds TCWORK-ROOT.txt (the work/ folder), Global`TCProj = its parent (the project folder), found from $InputFileName (file read by Get) or else from the first element of $ScriptCommandLine (wolframscript -file, tc-launch.wls); the laptop paths of the original are written as Global`TCWork <> "..." and Global`TCProj <> "..." (work/REWRITES.tsv). *)
Module[{tcC, tcF, tcR = "", tcD, tcP, tcN}, tcC = Select[{If[StringQ[$InputFileName], $InputFileName, ""], If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0 && StringQ[First[$ScriptCommandLine]], First[$ScriptCommandLine], ""]}, # =!= "" &]; Do[tcD = DirectoryName[ExpandFileName[tcF]]; tcN = 0; While[tcR === "" && StringQ[tcD] && tcD =!= "" && tcN++ < 200, If[FileExistsQ[FileNameJoin[{tcD, "TCWORK-ROOT.txt"}]], tcR = tcD, tcP = ParentDirectory[tcD]; tcD = If[tcP === tcD, "", tcP]]]; If[tcR =!= "", Break[]], {tcF, tcC}]; Which[tcR =!= "", Global`TCWork = StringReplace[StringReplace[tcR, "\\" -> "/"], RegularExpression["/+$"] -> ""]; Global`TCProj = StringReplace[ParentDirectory[Global`TCWork], "\\" -> "/"], StringQ[Global`TCWork] && FileExistsQ[FileNameJoin[{Global`TCWork, "TCWORK-ROOT.txt"}]], Null, True, Print["FAIL  [work] cannot locate the work/ folder: no TCWORK-ROOT.txt in any folder above ", tcC, "; this file must lie inside the archived work/ tree"]; Exit[3]]];
(* e8-s213.wls [PROJ [TRACK]] -- E8 Iritani form, Part A, Route 2, O2 step S2.13 (op-slopes / V_0), plan of 13 Oct 2026 (O2 brief, item
   s213).  ASCII only; one kernel; every input read in place, read only, and bound by its full SHA-256 before it is loaded.
   PROJ  = the project folder (default G:/My Drive/Projects/TypeECRC): the S2.11 certified copy-back F = PROJ/cluster/e8-track-final/e8-track-survey
           (results/start.m, results/start-theory.m, results/jobs/assembly.m, the pinned defdata, vt-arith.wl and vtrack-assemble.wls, the anchor
           CODE-SHA256SUMS.txt), op's exact table PROJ/work/route2e8/s0/op/data/e8op-labels.m, the group data PROJ/scripts/data/e8/e8-group-data.m.
   TRACK = the unpack of PROJ/scripts/e8-track.tar.gz (the folder that holds work/route2e8/track/data/e8op-slopes-d.m, op's exact slopes along the
           final d, the defdata's pin); default: the folder inputs/e8-track/e8-track next to the parent of this work tree (the O2 layout).
   WHAT IS CHECKED (statements proved by hand; this script checks them):
   EXACT in Q(zeta120) (polynomials in FormalZ reduced mod Phi_120; complex conjugation = the automorphism zeta -> zeta^-1):
     (E1) op's slopes (e8op-slopes-d.m) = the certified start theory's exact slopes slopesExact (start-theory.m), label by label;
     (E2) the cor:E8crit formula s_b = (Lambda0/2) w^(b) . (M Cinv d) from the group data (wch, Mmat) = the theory's s_b;
     (E3) op's stored gradients (e8op-labels.m, all 60 line points, all 270 walls) equal (Lambda0/2) M^T w^(b) for the wall's label b, and
          grad . (Cinv d) = the theory's s_b: op's gradients give the slopes;
     (E4) every s_b is purely imaginary: s_b + conj(s_b) = 0 (critic C5: not checked exactly anywhere before);
     (E5) within each cluster the s_b are pairwise distinct, hence (E4) their imaginary parts are pairwise distinct (H5 of lem:E8Inorm).
   BALL (the pinned vt-arith.wl, 400 bits): (B1) TRUE CONTAINMENT: the enclosure of the exact s_b lies inside the certified V_b(0) of start.m
     (bSubset; the start theory's LABELS check tested only overlap, critic C1, e8-start-theory.wls:334); (B2) the enclosures of the other
     labels' exact slopes of the cluster are disjoint from V_b(0).
   READING: data files of the certified run and SLOPES through the e8s2 reader (vtrack-assemble.wls lines 166-172, loaded from the pinned file
     after its SHA-256 check); op's file through the same reader with the whitelist extended by exactly Global`qQ; the group data (symbols w, z)
     and vt-arith.wl by Get after their SHA-256 check.
   PASS RULE: every check passed, every control detected, the numbers of checks and controls equal the pinned EXPECTEDCHECKS and
     EXPECTEDCONTROLS, and no kernel message was printed (counted by a Message handler; the counter is tested by one deliberate message at
     the start, which is then excluded from the count).  FAIL-CLOSED OUTPUT: data/e8-s213.m (with "verdict"
     and "script") only on ALL CHECKS PASSED, after the last check; otherwise data/e8-s213.FAILED.m.
   ROUND 2 (O2 fix round, BRIEF-O2-R2.txt; round-1 script, log and output kept in r1/): F0 (combined-s213-orb MINOR-2) only; every check and
     control, its label and its predicate, is unchanged (22 checks, 14 controls).  (a) data/e8-s213.m, data/e8-s213.FAILED.m and
     data/e8-s213*.tmp are removed before the first check; (b) the body runs inside CheckAbort, in TWO blocks (the second block is parsed only
     after the pinned vt-arith.wl is loaded, so that its symbols are not shadowed by Global` ones): any Abort, e.g. a vt-arith contract abort,
     ends in endRun with the verdict ABORTED (data/e8-s213.FAILED.m, SOME CHECKS FAILED, exit 1); (c) a failed check of S0 (inputs) or S1
     (binding) stops the run before the exact and the ball computation.
   ROUND 3 (BRIEF-O2-R3.txt S1, verify2-scripts MINOR-1; round-2 script, log and output kept in r2/): tc-launch's time (or memory) limit
     bypasses CheckAbort on 13.0 and left no failure record.  Now, right after the F0(a) deletion, a PROVISIONAL data/e8-s213.FAILED.m
     (verdict INCOMPLETE, script sha256) is written; only a full pass removes it (after writing data/e8-s213.m), every failing end (endRun,
     also via abortEnd) overwrites it, and any other ending (the launcher's limits, a crash, a kill) leaves it in place.  A pass whose output
     cannot be written or whose provisional record cannot be removed now ends as a failing end (FAILED.m written, no data/e8-s213.m).
     No check or control changed (22 checks, 14 controls). *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[N[Round[AbsoluteTime[] - T0, 1/10]]] <> " s]";
EXPECTEDCHECKS = 22; EXPECTEDCONTROLS = 14;
curStage = "set-up";   (* round 2: the stage in progress, set by section[]; recorded when an Abort ends the run *)
nChk = 0; nChkPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failLabels = {};
nMsg = 0; msgNames = {};
Internal`AddHandler["Message", Function[mh, If[Last[mh] === True, nMsg++; If[Length[msgNames] < 20, AppendTo[msgNames, ToString[Extract[mh, {1, 1}, HoldForm], InputForm]]]]]];
chk[l_String, c_] := Module[{ok = TrueQ[c]}, nChk++; If[ok, nChkPass++, nFail++; AppendTo[failLabels, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_String, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++, nFail++; AppendTo[failLabels, "CONTROL NOT detected: " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (curStage = s; Print[""]; Print["=== ", s, tm[]]);
sfn[x_, n_] := StringReplace[ToString[N[x, n], InputForm], RegularExpression["`[0-9.]*"] -> ""];   (* display only *)
sci[x_] := If[x == 0, "0", Module[{e = Floor[Log10[N[Abs[x]]]]}, ToString[N[Round[N[x]/10^e, 1/100]]] <> "e" <> ToString[e]]];   (* display only *)
sha[f_] :=If[FileExistsQ[f], IntegerString[FileHash[f, "SHA256"], 16, 64], "missing"];
slashes[p_String] := StringReplace[StringReplace[p, "\\" -> "/"], RegularExpression["/+$"] -> ""];
args = Rest[$ScriptCommandLine];
projRoot = slashes[If[Length[args] >= 1, args[[1]], "G:/My Drive/Projects/TypeECRC"]];
trackRoot = slashes[If[Length[args] >= 2, args[[2]], slashes[ParentDirectory[Global`TCProj]] <> "/inputs/e8-track/e8-track"]];
rootDir = <|"PROJ" -> projRoot, "TRACK" -> trackRoot|>;
outDir = Global`TCWork <> "/route2e8/o2/s213/data"; outF = outDir <> "/e8-s213.m"; failF = outDir <> "/e8-s213.FAILED.m";
scriptPath = slashes[ExpandFileName[First[$ScriptCommandLine]]]; scriptSha = sha[scriptPath];
scriptRel = If[StringQ[Global`TCProj] && StringStartsQ[scriptPath, Global`TCProj <> "/", IgnoreCase -> True], StringDrop[scriptPath, StringLength[Global`TCProj] + 1],
   "(not under TCProj) " <> FileNameTake[scriptPath]];
scriptRec = <|"path" -> scriptRel, "sha256" -> scriptSha|>;
hashRes = None; pinSpec = None;
inputsSoFar[] := If[ListQ[hashRes] && ListQ[pinSpec] && Length[hashRes] == Length[pinSpec],
   Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]], "pinned" -> pinSpec[[i, 4]]|>, {i, Length[pinSpec]}],
   "not computed: the run stopped before the inputs were hashed"];
writeOut[data_, f_, reader_] := Module[{tmp = f <> ".tmp", back},
   If[! DirectoryQ[outDir], CreateDirectory[outDir]];
   Block[{$CharacterEncoding = "PrintableASCII"}, Put[data, tmp]];
   back = Quiet[Check[reader[tmp], $Failed]];
   If[AssociationQ[back] && back["verdict"] === data["verdict"], If[FileExistsQ[f], DeleteFile[f]]; RenameFile[tmp, f]; FileExistsQ[f], False]];
outData = <||>;
(* endRun[stage] is the only way the script ends: it freezes the counts, prints the SUMMARY, writes ONE file and exits *)
endRun[stage_] := Module[{pass, verdict, ok, why = {}, during = curStage},
   Which[stage === "ABORTED", AppendTo[why, "an Abort ended the evaluation during " <> ToString[during]], stage =!= "complete", AppendTo[why, "the run stopped at " <> stage]];
   If[nFail > 0, AppendTo[why, ToString[nFail] <> " FAIL line(s)"]];
   If[nCtrlSeen != nCtrl, AppendTo[why, "a control was not detected"]];
   If[nChk != EXPECTEDCHECKS, AppendTo[why, "checks run " <> ToString[nChk] <> " != expected " <> ToString[EXPECTEDCHECKS]]];
   If[nCtrl != EXPECTEDCONTROLS, AppendTo[why, "controls run " <> ToString[nCtrl] <> " != expected " <> ToString[EXPECTEDCONTROLS]]];
   If[nMsg != 0, AppendTo[why, ToString[nMsg] <> " kernel message(s): " <> StringRiffle[msgNames, ", "]]];
   pass = why === {};
   verdict = <|"result" -> Which[pass, "ALL CHECKS PASSED", stage === "ABORTED", "ABORTED", stage =!= "complete", "STOPPED AT " <> ToString[stage], True, "SOME CHECKS FAILED"], "nChecks" -> nChk, "nChecksPassed" -> nChkPass,
     "nChecksExpected" -> EXPECTEDCHECKS, "nFail" -> nFail, "nCtrl" -> nCtrl, "nCtrlSeen" -> nCtrlSeen, "nCtrlExpected" -> EXPECTEDCONTROLS, "kernelMessages" -> nMsg|>;
   section["SUMMARY"];
   Print["SUMMARY  e8-s213: checks ", nChkPass, " of ", nChk, " passed (expected ", EXPECTEDCHECKS, "); controls ", nCtrlSeen, " of ", nCtrl, " detected (expected ",
    EXPECTEDCONTROLS, "); FAIL lines ", nFail, "; kernel messages ", nMsg, "; run time ", N[Round[AbsoluteTime[] - T0, 1/10]], " s"];
   (* round 3: a full pass writes data/e8-s213.m and only then removes the provisional failure record; if either step fails, the run ends below
      as a failing end (the output just written is deleted again) *)
   If[pass,
    ok = writeOut[Join[<|"verdict" -> verdict, "script" -> scriptRec|>, outData], outF, safeGet];
    If[TrueQ[ok],
     Quiet[DeleteFile[failF]];
     If[! FileExistsQ[failF],
      Print["  wrote ", outF, " (sha256 ", sha[outF], "), read back through the e8s2 reader: verdict ", verdict["result"], ", script sha256 ", scriptSha];
      Print["  removed this run's provisional failure record data/e8-s213.FAILED.m after writing data/e8-s213.m (present: ", FileExistsQ[failF], ")"];
      Print["ALL CHECKS PASSED"]; Exit[0]];
     Quiet[DeleteFile[outF]];
     Print["FAIL  the provisional failure record ", failF, " could not be removed: the output just written is deleted again (fail-closed)"];
     AppendTo[why, "the provisional failure record could not be removed after the output was written"],
     Print["FAIL  the output ", outF, " could not be written or read back"];
     AppendTo[why, "the output could not be written or read back"]];
    verdict["result"] = "OUTPUT NOT WRITTEN"];
   (* every ending that does not pass (round 3: also a pass whose output step failed): no data/e8-s213.m remains, and data/e8-s213.FAILED.m,
      the provisional record of F0, is overwritten by the failure record *)
   Print["  not passed: ", StringRiffle[why, "; "]];
   If[FileExistsQ[outF], Quiet[DeleteFile[outF]]]; If[FileExistsQ[outF <> ".tmp"], Quiet[DeleteFile[outF <> ".tmp"]]];
   ok = writeOut[<|"verdict" -> Append[verdict, "failLines" -> failLabels], "why" -> why, "script" -> scriptRec, "inputs" -> inputsSoFar[],
      "stage" -> stage, "stageInProgress" -> during|>, failF, Get];
   Print["  ", If[TrueQ[ok], "wrote " <> failF <> " (sha256 " <> sha[failF] <> ")", "the failure record " <> failF <> " could not be written"],
    ";  data/e8-s213.m NOT written (present: ", FileExistsQ[outF], ")"];
   If[stage === "ABORTED", Print["ABORTED"]];
   Print["SOME CHECKS FAILED"]; Exit[1]];
(* round 2, F0: the earlier outputs of THIS script (only these): data/e8-s213.m, data/e8-s213.FAILED.m, data/e8-s213*.tmp *)
ownOutputs[] := Select[Join[{outF, failF}, If[DirectoryQ[outDir], FileNames["e8-s213*.tmp", outDir], {}]], FileExistsQ];
(* round 2, F0(b): the body below runs inside CheckAbort[block, abortEnd[]] (two blocks, see the header).  ANY Abort (Abort[], a vt-arith
   contract abort, a TimeConstrained or MemoryConstrained abort of the launcher when CheckAbort sees it) ends here: an output of this run and its
   .tmp files are removed (fail-closed), and endRun records the verdict ABORTED in data/e8-s213.FAILED.m, prints SOME CHECKS FAILED and exits 1.
   A second Abort inside this handler still ends with a nonzero exit (2) and no output.  (Round 3: on 13.0 CheckAbort does NOT see the
   launcher's time limit (round-2 demonstration T1); that ending leaves the provisional data/e8-s213.FAILED.m of F0, verdict INCOMPLETE.) *)
abortEnd[] := CheckAbort[
   Print[""]; Print["ABORTED  an Abort ended the evaluation during: ", curStage, "   (F0(b): the run ends in endRun with the verdict ABORTED)"];
   Scan[Quiet[DeleteFile[#]] &, Select[ownOutputs[], # =!= failF &]];
   endRun["ABORTED"],
   Print["ABORTED  a second Abort inside the abort handler: no record written"]; Print["SOME CHECKS FAILED"]; Exit[2]];
(* ===================== THE BODY, BLOCK 1 of 2 (round 2, F0(b): every statement up to the Get of vt-arith.wl runs inside CheckAbort) ===================== *)
CheckAbort[
Print["e8-s213.wls   ", DateString[], ";  ", $Version];
Print["  script sha256 ", scriptSha, "  (", scriptRel, ";  hashed: First[$ScriptCommandLine] = ", scriptPath, ")"];
Print["  PROJ = ", projRoot, ";  TRACK = ", trackRoot, If[Length[args] >= 2, " (argument)", " (default)"], ";  work tree = ", Global`TCWork];
(* round 2, F0(a): after the arguments are parsed and before the first check, remove this script's own earlier outputs (only those) *)
f0Found = ownOutputs[]; Scan[Quiet[DeleteFile[#]] &, f0Found]; f0Left = ownOutputs[];
Print["  F0: before the first check removed ", Length[f0Found], " earlier output file(s) of this script from data/: ",
  If[f0Found === {}, "none present", StringRiffle[FileNameTake /@ f0Found, ", "]], "  (only data/e8-s213.m, data/e8-s213.FAILED.m, data/e8-s213*.tmp are removed)"];
If[f0Left =!= {}, nFail++; AppendTo[failLabels, "F0: an earlier output of this script could not be removed"];
  Print["FAIL  F0: an earlier output of this script could not be removed: ", StringRiffle[FileNameTake /@ f0Left, ", "]]; endRun["F0"]];
(* round 3 (BRIEF-O2-R3 S1): the PROVISIONAL failure record, written right after the F0(a) deletion.  Only a full pass removes it (endRun, after
   writing data/e8-s213.m); every failing end overwrites it; it remains when the run ends in any other way (tc-launch's time or memory limit,
   which CheckAbort does not see on 13.0; a crash; a kill). *)
f0Prov = TrueQ[writeOut[<|"verdict" -> <|"result" -> "INCOMPLETE", "provisional" -> True,
       "note" -> "the provisional failure record of e8-s213.wls (round 3): written at the start of the run; the end of the run replaces it (failure) or removes it (pass); if it remains, the run did not reach its end (time or memory limit of the launcher, crash, kill)"|>,
     "script" -> scriptRec, "started" -> DateString[]|>, failF, Get]];
Print["  F0: provisional failure record data/e8-s213.FAILED.m (verdict INCOMPLETE) written: ", f0Prov, "  (round 3: a full pass removes it, a failing end overwrites it)"];
If[! f0Prov, nFail++; AppendTo[failLabels, "F0: the provisional failure record could not be written"];
  Print["FAIL  F0: the provisional failure record data/e8-s213.FAILED.m could not be written"]; endRun["F0"]];
(* the kernel-message counter of the pass rule, tested: one deliberate printed message must be counted (it is then excluded from the count) *)
s213::selftest = "DELIBERATE test message of the kernel-message counter (expected here; excluded from the count)";
msgTestDelta = Module[{n0 = nMsg, l0 = msgNames, d}, Message[s213::selftest]; d = nMsg - n0; nMsg = n0; msgNames = l0; d];
ctrl["S0: the kernel-message counter of the pass rule counts a printed message (the deliberate test message above; excluded from the count)", msgTestDelta === 1];

(* ================================================================== S0 INPUTS ================================================================== *)
section["S0  INPUTS: SHA-256 pins (a mismatch stops the script); the readers"];
FR = "cluster/e8-track-final/e8-track-survey/";
pinSpec = {
   {"anchor", "PROJ", FR <> "CODE-SHA256SUMS.txt", "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557"},
   {"vtarith", "PROJ", FR <> "work/route2e8/cert8/tracker/vt-arith.wl", "061327625220c84c644ce355010f6c279d99e86114a5c38be5503a0b92859086"},
   {"assembler", "PROJ", FR <> "work/route2e8/cert8/tracker/vtrack-assemble.wls", "9f008af48e7ef3dae54fba7d6412fec50737f582256d285b9d27d16c701cb24f"},
   {"start", "PROJ", FR <> "results/start.m", "e334269711725fedf07a0ce904d647b5d1e069972840e644cb952d016c8d9240"},
   {"theory", "PROJ", FR <> "results/start-theory.m", "1324c1e8581570dbcd1a74837748c1117cfd1f9b9c502a7889648edfb8f2428b"},
   {"assembly", "PROJ", FR <> "results/jobs/assembly.m", "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316"},
   {"defdata", "PROJ", FR <> "work/route2e8/cert8/tracker/data/e8-defdata.m", "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"},
   {"groupdata", "PROJ", "scripts/data/e8/e8-group-data.m", "4a1066735fd39e54663cf6c7b928792e94aa841c0a77190d4e506bbfbc7a6550"},
   {"op", "PROJ", "work/route2e8/s0/op/data/e8op-labels.m", "d06c07e4a814b2ffa228ff8a0917367785496e7bdd74078742e00154ec4fa4c6"},
   {"slopes", "TRACK", "work/route2e8/track/data/e8op-slopes-d.m", "0dd5db81765eea8d79007d0b023d5689c2c4fa59d15452f12b99e38a6c0064c4"}};
pins = Map[{#[[1]], rootDir[#[[2]]] <> "/" <> #[[3]], #[[4]]} &, pinSpec];
fileOf = AssociationThread[pins[[All, 1]] -> pins[[All, 2]]];
hashRes = Table[Append[p, sha[p[[2]]]], {p, pins}];
Do[Print["  ", If[r[[4]] === r[[3]], "ok        ", "MISMATCH  "], r[[3]], "  ", r[[1]], "  ", r[[2]], If[r[[4]] === r[[3]], "", "  (found " <> r[[4]] <> ")"]], {r, hashRes}];
hashFlags[found_List] := Pick[pins[[All, 1]], MapThread[#1 =!= #2 &, {found, pins[[All, 3]]}]];
If[! chk["S0: every one of the " <> ToString[Length[pins]] <> " inputs exists and has its pinned SHA-256", hashFlags[hashRes[[All, 4]]] === {}],
  Print["  S0: STOP -- an input is missing or differs from its pin; nothing is loaded."]; endRun["S0"]];
(* the detection run on altered CONTENT: one byte of start.m changed, the SHA-256 of the altered bytes must be flagged for that file alone *)
Module[{j = 4, ba, lst, k, hOrig, hAlt, flagged},
  ba = ReadByteArray[pins[[j, 2]]]; lst = Normal[ba]; k = Ceiling[Length[lst]/2];
  hOrig = IntegerString[Hash[ba, "SHA256"], 16, 64];
  hAlt = IntegerString[Hash[ByteArray[ReplacePart[lst, k -> BitXor[lst[[k]], 1]]], "SHA256"], 16, 64];
  flagged = hashFlags[ReplacePart[hashRes[[All, 4]], j -> hAlt]];
  ctrl["S0: the pin detection run on ALTERED CONTENT (start.m with byte " <> ToString[k] <> " of " <> ToString[Length[lst]] <> " xor 1; the unaltered bytes reproduce FileHash) flags exactly start.m",
   hOrig === hashRes[[j, 4]] && hAlt =!= hOrig && flagged === {"start"}]];
(* the anchor lists the pinned code and data *)
codeSums = Module[{txt = FromCharacterCode[BinaryReadList[fileOf["anchor"], "Byte"]], lns},
   lns = Select[StringSplit[txt, {"\r\n", "\n"}], StringMatchQ[#, RegularExpression["[0-9a-f]{64} \\*\\./.+"]] &];
   Association[Map[StringDrop[StringSplit[#, " ", 2][[2]], 3] -> StringTake[#, 64] &, lns]]];
needSums = {"work/route2e8/cert8/tracker/vt-arith.wl" -> fileOf["vtarith"], "work/route2e8/cert8/tracker/vtrack-assemble.wls" -> fileOf["assembler"],
   "work/route2e8/cert8/tracker/data/e8-defdata.m" -> fileOf["defdata"], "scripts/data/e8/e8-group-data.m" -> fileOf["groupdata"]};
chk["S0: the anchor CODE-SHA256SUMS.txt (sha256 0e43a0cc...) lists 33 files, among them vt-arith.wl, vtrack-assemble.wls, the defdata and the group data with exactly the SHA-256 found here, and e8-start-theory.wls with 854a5d3c...",
  Length[codeSums] == 33 && AllTrue[needSums, Lookup[codeSums, #[[1]], "absent"] === sha[#[[2]]] &] &&
   Lookup[codeSums, "work/route2e8/cert8/tracker/e8-start-theory.wls", "absent"] === "854a5d3c298fd699bbbd5839923a1b966b6fbc071a2f01341ad2f59232e935c9"];
(* the e8s2 reader: lines 166-172 of the pinned assembler, evaluated as they stand *)
asmLines = StringSplit[FromCharacterCode[BinaryReadList[fileOf["assembler"], "Byte"]], "\n", All];
readerPrefix = {166 -> "safeAllowed = {\"HoldComplete\", \"List\", \"Association\"", 167 -> "safeFull = Map[\"System`\" <> # &, safeAllowed]; safeCodes = Join[{9, 10, 13}, Range[32, 126]];",
   168 -> "safeParse[s0_] := Module[{s = s0, h}, If[! StringQ[s], Return[$Failed, Module]];", 169 -> "   If[! SubsetQ[safeCodes, Union[ToCharacterCode[s]]]",
   170 -> "   h = Quiet[Check[ToExpression[s, InputForm, HoldComplete], $Failed]];", 171 -> "   If[! SubsetQ[safeFull, Union[Cases[h, x_Symbol",
   172 -> "safeGet[f_] := Module[{b = Quiet[Check[BinaryReadList[f, \"Byte\"], $Failed]]}"};
readerLinesOK = Length[asmLines] > 172 && AllTrue[readerPrefix, StringStartsQ[asmLines[[#[[1]]]], #[[2]]] &];
If[readerLinesOK, Scan[ToExpression, {asmLines[[166]], asmLines[[167]], StringRiffle[asmLines[[168 ;; 171]], "\n"], asmLines[[172]]}]];
chk["S0: the e8s2 reader is lines 166-172 of the pinned vtrack-assemble.wls (each line begins as expected), evaluated as they stand: safeAllowed (18 names), safeCodes, safeParse, safeGet defined",
  readerLinesOK && ListQ[safeFull] && Length[safeFull] == 18 && safeCodes === Join[{9, 10, 13}, Range[32, 126]] && Length[DownValues[safeParse]] == 1 && Length[DownValues[safeGet]] == 1];
If[! readerLinesOK, Print["  S0: STOP -- the reader lines are not the expected ones."]; endRun["S0"]];
(* op's files hold the Global symbol qQ: the same reader with the whitelist extended by EXACTLY Global`qQ, used for op's file only *)
opFull = Append[safeFull, "Global`qQ"];
opSafeParse[s_] := Block[{safeFull = opFull}, safeParse[s]];
opSafeGet[f_] := Module[{b = Quiet[Check[BinaryReadList[f, "Byte"], $Failed]]}, If[ListQ[b], opSafeParse[FromCharacterCode[b]], $Failed]];
chk["S0: op's reader = the e8s2 reader with the whitelist extended by exactly one name, Global`qQ", Complement[opFull, safeFull] === {"Global`qQ"} && Length[opFull] == Length[safeFull] + 1 && SubsetQ[opFull, safeFull]];
opText = FromCharacterCode[BinaryReadList[fileOf["op"], "Byte"]];
ctrl["S0: the unextended e8s2 reader refuses op's e8op-labels.m (it holds Global`qQ)", safeGet[fileOf["op"]] === $Failed];
ctrl["S0: op's reader refuses op's text with ONE qQ replaced by qX (any other Global symbol is refused)", opSafeParse[StringReplace[opText, "qQ" -> "qX", 1]] === $Failed];
ctrl["S0: the e8s2 reader refuses a text that is code (an assignment before the data)", safeParse["nChk = 0; <|\"slopes\" -> {}|>"] === $Failed];
stD = safeGet[fileOf["start"]]; thD = safeGet[fileOf["theory"]]; asmD = safeGet[fileOf["assembly"]]; ddD = safeGet[fileOf["defdata"]];
slD = safeGet[fileOf["slopes"]]; opD = opSafeParse[opText];
If[! chk["S0: start.m, start-theory.m, assembly.m, the defdata and op's slopes (e8s2 reader) and op's e8op-labels.m (op's reader) are read as data (associations)",
   AllTrue[{stD, thD, asmD, ddD, slD, opD}, AssociationQ]], Print["  S0: STOP -- a data file was refused by its reader."]; endRun["S0"]];
gd = Get[fileOf["groupdata"]];   (* pinned above; holds the Global symbols w (zeta120) and z, so it is loaded by Get after its SHA-256 check *)
(* round 2, F0(c): everything below relies on S0 (pins, anchor, readers, data): stop if any S0 line failed *)
If[nFail > 0, Print["  S0: STOP (F0(c)) -- ", nFail, " FAIL line(s) in S0; nothing is computed from the inputs."]; endRun["S0"]];

(* ================================================================== S1 BINDING ================================================================== *)
section["S1  the certified files are bound to each other; labels, clusters, d"];
chk["S1: assembly.m is certified on (0, 6], version tracker-v3-e8, link None, synthetic/testOnly/partial False, and its recorded start and theory are the start.m and start-theory.m read here (sha256)",
  asmD["certified"] === True && asmD["range"] === {0, 6} && asmD["version"] === "tracker-v3-e8" && asmD["link"] === None && asmD["synthetic"] === False &&
   asmD["testOnly"] === False && asmD["partial"] === False && asmD["inputs"]["start"] === sha[fileOf["start"]] && asmD["inputs"]["theory"] === sha[fileOf["theory"]]];
chk["S1: start-theory.m: ok, labelsOK, checks {81, 0}, version tracker-v3-e8, bound to this start.m, its manifest has the pinned vt-arith.wl, defdata, group data and e8-start-theory.wls (854a5d3c...), cluster points X'_2, X'_1",
  thD["ok"] === True && thD["labelsOK"] === True && thD["checks"] === {81, 0} && thD["version"] === "tracker-v3-e8" && thD["startSha"] === sha[fileOf["start"]] &&
   thD["manifest"]["vt-arith.wl"] === sha[fileOf["vtarith"]] && thD["manifest"]["defdata"] === sha[fileOf["defdata"]] && thD["manifest"]["groupData"] === sha[fileOf["groupdata"]] &&
   thD["manifest"]["e8-start-theory.wls"] === "854a5d3c298fd699bbbd5839923a1b966b6fbc071a2f01341ad2f59232e935c9" &&
   thD["x0plus"] === {-1/30, 0, -1/10, 0, -1/15, 0, -1/30, 0} && thD["x0minus"] === {0, -1/15, 0, -1/12, 0, -1/20, 0, -1/20}];
ballQ9[b_] := MatchQ[b, {c_, r_} /; ExactNumberQ[c] && MatchQ[r, _Integer | _Rational] && r >= 0];
chk["S1: start.m: tEnd = 1/10000, R = 1/5000, ok, checks {74, 0}, version tracker-v3-e8, nine slope balls V_b(0) {centre, radius} with exact centres and rational radii",
  stD["tEnd"] === 1/10000 && stD["R"] === 1/5000 && stD["ok"] === True && stD["checks"] === {74, 0} && stD["version"] === "tracker-v3-e8" &&
   ListQ[stD["slopes"]] && Length[stD["slopes"]] == 9 && AllTrue[stD["slopes"], ballQ9]];
labels = ddD["labels"]; irrNames = "irrNames" /. gd;
clLabels[L0_] := labels[[First[Select[ddD["clusters"], #["Lambda0"] == L0 &]]["labels"]]];
clPlus = clLabels[2]; clMinus = clLabels[-2];
clusterOf = Association[Join[Thread[clPlus -> 2], Thread[clMinus -> -2]]];
idx = AssociationThread[irrNames -> Range[9]];
chk["S1: the labels {1, 2, 2', 3, 3', 4, 4', 5, 6} are the same in the defdata, the group data, op's slopes and op's columns; clusters (defdata) +2: {1, 3, 3', 4', 5}, -2: {2, 2', 4, 6}, as op's clusterOf in both op files",
  labels === {"1", "2", "2'", "3", "3'", "4", "4'", "5", "6"} && irrNames === labels && slD["labels"] === labels && opD["columns"] === labels &&
   Sort[clPlus] === Sort[{"1", "3", "3'", "4'", "5"}] && Sort[clMinus] === Sort[{"2", "2'", "4", "6"}] &&
   KeySort[Association[opD["clusterOf"]]] === KeySort[clusterOf] && KeySort[Association[slD["clusterOf"]]] === KeySort[clusterOf]];
cart = "Cart" /. gd; cinv = Inverse[cart];
dX = {2, 1, 1, 2, 1, 1, 1, 3}; dRoot = cinv . dX;   (* the final d (x-coordinates) and its root coordinates *)
chk["S1: op's slopes are along the final d = (2,1,1,2,1,1,1,3) (x-coordinates) with root coordinates Cinv d = " <> ToString[dRoot] <> " (the group data's Cart is unimodular)",
  slD["d"] === dX && slD["dRoot"] === dRoot && Det[cart] == 1];
(* round 2, F0(c): the exact (S2) and the ball (S3) computation rely on S1 (the binding of the certified files, start.m's balls, labels, clusters, d) *)
If[nFail > 0, Print["  S1: STOP (F0(c)) -- ", nFail, " FAIL line(s) up to S1; the exact and the ball computation are not run."]; endRun["S1"]];

(* ================================================================== S2 EXACT ================================================================== *)
section["S2  EXACT in Q(zeta120)"];
zz = \[FormalZ]; phi = Cyclotomic[120, zz];
redZ[p_] := PolynomialRemainder[Expand[p], phi, zz];
conjZ[p_] := Module[{cl = CoefficientList[redZ[p], zz]}, redZ[Sum[cl[[l + 1]] zz^Mod[-l, 120], {l, 0, Length[cl] - 1}]]];   (* zeta -> zeta^-1 = complex conjugation *)
thS = Association[thD["slopesExact"]]; slS = Association[slD["slopes"]];
swap33p[a_] := Module[{b = a}, b["3"] = a["3'"]; b["3'"] = a["3"]; b];
eqSlopes[a_, b_] := Sort[Keys[a]] === Sort[labels] && Sort[Keys[b]] === Sort[labels] && AllTrue[labels, redZ[a[#] - b[#]] === 0 &];
chk["(E1) op's exact slopes along d (e8op-slopes-d.m) EQUAL the certified start theory's slopesExact (start-theory.m) for all nine labels, exactly in Q(zeta120)", eqSlopes[slS, thS]];
ctrl["(E1) the same comparison with op's slopes of 3 and 3' exchanged", eqSlopes[swap33p[slS], thS] === False];
wsub = Global`w -> zz;
wchZ = Map[redZ, ("wch" /. gd) /. wsub, {2}]; MZ = Map[redZ, ("Mmat" /. gd) /. wsub, {2}]; wTw = wchZ[[All, 2 ;; 9]];
predSlope[b_, L0_] := redZ[(L0/2) (wTw[[idx[b]]] . (MZ . dRoot))];
formulaOK[sg_] := AllTrue[labels, redZ[predSlope[#, sg clusterOf[#]] - thS[#]] === 0 &];
chk["(E2) cor:E8crit: s_b = (Lambda0/2) w^(b) . (M Cinv d) (group data wch, Mmat; Lambda0 = the cluster of b) equals the theory's s_b for all nine labels, exactly", formulaOK[1]];
ctrl["(E2) the formula with the other cluster's Lambda0 (sign flipped)", formulaOK[-1] === False];
predA = Association[Table[b -> (redZ /@ ((clusterOf[b]/2) (Transpose[MZ] . wTw[[idx[b]]]))), {b, labels}]];
opPts = opD["points"];
gradIdOK[pts_] := ListQ[pts] && Length[pts] == 60 && Sort[#["k"] & /@ pts] === Range[0, 59] &&
   AllTrue[pts, Function[p, Module[{ws = p["walls"]}, p["L0"] === 2 (-1)^p["k"] && Length[ws] == If[p["L0"] == 2, 5, 4] &&
       Sort[#["label"] & /@ ws] === Sort[clLabels[p["L0"]]] &&
       AllTrue[ws, Function[wl, clusterOf[wl["label"]] === p["L0"] && AllTrue[redZ /@ (wl["grad"] - predA[wl["label"]]), # === 0 &]]]]]];
gradSlopeOK[pts_] := AllTrue[pts, Function[p, AllTrue[p["walls"], Function[wl, redZ[wl["grad"] . dRoot - thS[wl["label"]]] === 0]]]];
nWalls = Total[Length[#["walls"]] & /@ opPts];
chk["(E3) op's stored gradients: at all 60 line points (Lambda0 = (-1)^k 2; 5 resp. 4 walls whose labels are the cluster's), every one of the " <> ToString[nWalls] <>
   " walls has grad = (Lambda0/2) M^T w^(b) for its label b, exactly", gradIdOK[opPts] && nWalls == 270];
chk["(E3) op's gradients give the slopes: grad . (Cinv d) = the theory's s_b for every one of the 270 walls, exactly", gradSlopeOK[opPts]];
opPtsBad = opPts; opPtsBad[[1, "walls", 1, "grad"]] = opPtsBad[[1, "walls", 1, "grad"]] + UnitVector[8, 1];
ctrl["(E3) one stored gradient + 1 in its first component (line point k = 0, first wall): the gradient identity", gradIdOK[opPtsBad] === False];
ctrl["(E3) the same altered gradient: the slope identity", gradSlopeOK[opPtsBad] === False];
chk["(E4) the conjugation map zeta -> zeta^-1: conj(zeta) zeta = 1, conj(i) = -i (i = zeta^30), and conj(conj(s_b)) = s_b for the nine slopes",
  redZ[zz conjZ[zz]] === 1 && conjZ[zz^30] === redZ[-zz^30] && AllTrue[labels, conjZ[conjZ[thS[#]]] === redZ[thS[#]] &]];
imagOK[s_] := AllTrue[labels, redZ[s[#] + conjZ[s[#]]] === 0 &];
chk["(E4) every exact slope is PURELY IMAGINARY: s_b + conj(s_b) = 0 in Q(zeta120) for all nine labels (critic C5)", imagOK[thS]];
sReal = thS; sReal["5"] = redZ[thS["5"] + 1];
ctrl["(E4) a real part added to one slope (s_5 + 1)", imagOK[sReal] === False];
distinctOK[s_] := AllTrue[{clPlus, clMinus}, Function[cl, AllTrue[Subsets[cl, {2}], redZ[s[#[[1]]] - s[#[[2]]]] =!= 0 &]]];
chk["(E5) within each cluster the slopes are pairwise distinct (10 pairs over +2, 6 over -2), hence, being purely imaginary, their imaginary parts are pairwise distinct", distinctOK[thS]];
sDup = thS; sDup["3'"] = thS["3"];
ctrl["(E5) the cluster +2 with s_3' replaced by s_3", distinctOK[sDup] === False];
imN = Association[Table[b -> Im[N[Sum[CoefficientList[thS[b], zz][[l + 1]] Exp[2 Pi I l/120], {l, 0, Length[CoefficientList[thS[b], zz]] - 1}], 30]], {b, labels}]];
Print["  INFO the slopes s_b = i y_b, y_b (display only): ", Table[b -> sfn[imN[b], 12], {b, labels}]];
gapPlus = Min[Abs[Differences[Sort[imN /@ clPlus]]]]; gapMinus = Min[Abs[Differences[Sort[imN /@ clMinus]]]];
Print["  INFO least gaps of the imaginary parts within a cluster (display only): +2: ", sfn[gapPlus, 8], ";  -2: ", sfn[gapMinus, 8]];

(* ================================================================== S3 BALL ================================================================== *)
section["S3  BALL (pinned vt-arith.wl, 400 bits): true containment of s_b in V_b(0)"];
Get[fileOf["vtarith"]],
abortEnd[]];   (* round 2, F0(b): the end of block 1 *)
(* ===================== THE BODY, BLOCK 2 of 2 (round 2, F0(b)): parsed only after block 1 has loaded the pinned vt-arith.wl, so bAdd, bScale,
   bCis2Pi, bSubset, bDisjoint and $VTBits below are VTArith` symbols, not Global` ones; it runs inside CheckAbort as block 1 ===================== *)
CheckAbort[
VTArith`$VTBits = 400;
toBall[p_] := Module[{cl = CoefficientList[redZ[p], zz]}, Fold[bAdd, {0, 0}, Table[If[cl[[l + 1]] === 0, {0, 0}, bScale[bCis2Pi[l/120], cl[[l + 1]]]], {l, 0, Length[cl] - 1}]]];
Vlist = stD["slopes"]; Vof = AssociationThread[labels -> Vlist];
chk["(B0) the nine certified V_b(0) of start.m are balls of radius < 10^-30 and pairwise disjoint (max radius " <> sci[Max[Vlist[[All, 2]]]] <> ")",
  Max[Vlist[[All, 2]]] < 10^-30 && AllTrue[Subsets[Range[9], {2}], bDisjoint[Vlist[[#[[1]]]], Vlist[[#[[2]]]]] &]];
ballsOf[s_] := Association[Table[b -> toBall[s[b]], {b, labels}]];
containOK[s_] := Module[{B = ballsOf[s]}, AllTrue[labels, bSubset[B[#], Vof[#]] &]];
sepOK[s_] := Module[{B = ballsOf[s]}, AllTrue[labels, Function[b, AllTrue[DeleteCases[clLabels[clusterOf[b]], b], bDisjoint[B[#], Vof[b]] &]]]];
Sb = ballsOf[thS];
Print["  INFO enclosures of the exact slopes: max radius ", sci[Max[Values[Sb][[All, 2]]]]];
chk["(B1) TRUE CONTAINMENT: for every label b the enclosure of the exact s_b lies inside the certified V_b(0) (bSubset), so s_b is in V_b(0)", containOK[thS]];
chk["(B2) for every label b the enclosures of the exact slopes of the other labels of its cluster are disjoint from V_b(0) (20 + 12 ordered pairs)", sepOK[thS]];
thBalls = Association[thD["slopeBalls"]];
chk["(B3) consistency: the enclosure here and the start theory's recorded enclosure of s_b (start-theory.m slopeBalls, 300 bits) intersect for every label",
  Sort[Keys[thBalls]] === Sort[labels] && AllTrue[Values[thBalls], ballQ9] && AllTrue[labels, ! bDisjoint[Sb[#], thBalls[#]] &]];
ctrl["(B1) containment with the slopes of 3 and 3' exchanged", containOK[swap33p[thS]] === False];
ctrl["(B2) separation with the slopes of 3 and 3' exchanged", sepOK[swap33p[thS]] === False];
sMoved = thS; sMoved["1"] = redZ[thS["1"] + 2 Vof["1"][[2]] zz^30];
ctrl["(B1) s_1 moved off its ball by 2 i r(V_1(0)) (still purely imaginary)", containOK[sMoved] === False];
margins = Association[Table[b -> N[(Abs[Sb[b][[1]] - Vof[b][[1]]] + Sb[b][[2]])/Vof[b][[2]], 10], {b, labels}]];
Print["  INFO fraction of r(V_b(0)) used by the enclosure of s_b, (|c_V - c_S| + r_S)/r_V (containment needs <= 1; display only): ",
  Table[b -> sci[margins[b]], {b, labels}], ";  radii r(V_b(0)): ", Table[b -> sci[Vof[b][[2]]], {b, labels}]];
sepMin = Min[Flatten[Table[Module[{c = Sb[cc][[1]], v = Vof[b][[1]]}, N[Abs[c - v], 10]], {b, labels}, {cc, DeleteCases[clLabels[clusterOf[b]], b]}]]];
Print["  INFO least distance from an exact slope to the centre of another label's V_b(0) in its cluster (display only): ", sfn[sepMin, 10]];
chk["S3: every input still has its pinned SHA-256 at the end of the run", Table[sha[p[[2]]], {p, pins}] === pins[[All, 3]]];

(* ================================================================== OUTPUT ================================================================== *)
outData = <|"item" -> "O2 S2.13 op-slopes / V_0 (e8-s213.wls)",
   "inputs" -> Table[<|"root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i, 4]]|>, {i, Length[pinSpec]}],
   "inputRoots" -> <|"PROJ" -> "the project folder (argument 1)", "TRACK" -> "the unpack of PROJ/scripts/e8-track.tar.gz (argument 2), holding work/route2e8/track/data/e8op-slopes-d.m"|>,
   "d" -> dX, "dRoot" -> dRoot, "labels" -> labels, "clusters" -> <|"plus2" -> clPlus, "minus2" -> clMinus|>,
   "slopesExact" -> Normal[thS], "purelyImaginary" -> True, "distinctInCluster" -> True,
   "imagPartsDisplay" -> Normal[Map[N[#, 20] &, imN]], "leastGapDisplay" -> {N[gapPlus, 20], N[gapMinus, 20]},
   "containmentUsedFractionDisplay" -> Normal[margins],
   "notes" -> {"EXACT: op's slopes (e8op-slopes-d.m) = the theory's slopesExact = (Lambda0/2) w^(b).(M Cinv d) = op's gradients . Cinv d (270 walls)",
     "EXACT: every slope purely imaginary (s + conj s = 0, conj: zeta -> zeta^-1); pairwise distinct within each cluster, hence distinct imaginary parts",
     "BALL: the enclosure of each exact s_b lies inside the certified V_b(0) of start.m (true containment, vt-arith bSubset at 400 bits); the other labels' exact slopes of the cluster lie outside V_b(0)",
     "display values (imagParts, gaps, margins) are numerical, not used by any check"}|>;
endRun["complete"],
abortEnd[]];   (* round 2, F0(b): the end of block 2 *)
