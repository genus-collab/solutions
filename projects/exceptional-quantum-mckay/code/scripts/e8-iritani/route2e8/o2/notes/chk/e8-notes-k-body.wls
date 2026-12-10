(* e8-notes-k.wls [PROJ] -- E8 Iritani form, Part A, Route 2, O2 round 2: the NOTES writer's check (14 Oct 2026).  ASCII only; one kernel;
   every input read in place, read only, and bound by its full SHA-256 before it is read.  PROJ = the project folder (default
   G:/My Drive/Projects/TypeECRC); F = PROJ/cluster/e8-track-final/e8-track-survey, the S2.11 certified copy-back.
   WHAT IS CHECKED (statements proved by hand in notes/R-E8-proof.txt, N-3 Steps 8 and 10; this script checks them, it is not the proof):
   (A) EXACT, symbolic (every symbol real; Ft_c - Ft_b and F_b complex through their real and imaginary parts):
     A1  c_K/s - c_50/s = (log K - log 50) Im(Ft_c - Ft_b) identically, where c_K/s := Im[(Ft_c - Ft_b) conj(B_K - A)] and
         B_K - A = log K + Re F_js - F_b (the far end of the straight string with the constant K, A its start);
     A2  for P = A + alpha (B_50 - A) + beta (B_K - A), B_K - A = (B_50 - A) + L with L = log(K/50) real: c_50(P) = beta C, c_K(P) = -alpha C,
         C := Im[(B_K - A) conj(B_50 - A)] = L Im F_b, and c_50(P) c_K(P) = -alpha beta C^2;
     A3  x, y of one strict sign and L >= 0 give x + L y of that sign (both signs), and not without L >= 0.
   (B) the certified start's check (3): the text of the pinned vtrack-start.wls and e8-def.wl, the PASS lines of F/logs/start.log, and the
       exact slopes of the certified start theory:
     B1  check (3) (vtrack-start.wls:169-180) runs over VTDefPairs (e8-def.wl:40: all 36 pairs) and, for a pair in one cluster, requires the
         range of Im(Ft_a - Ft_b) on [0, 1/2] to be of one strict sign; Ft = the FtTM of line 157, the TMs of the cluster branch of check (4)
         (line 190);
     B2  start.log:59-94 are its 36 PASS lines; exactly the 16 same-cluster pairs of the defdata clusters print a range Im(Ft_a - Ft_b) in
         {lo, hi}, each of one strict sign;
     B3  for each of the 16 pairs the exact value at s = 0, Im(Ft_a(0) - Ft_b(0)) = R Im((s_a - s_b)/Lambda0) (R = 1/5000; s = slopesExact of
         start-theory.m at zeta = e^(2 pi i/120); Ft(0) = F'(0) = R V(0)/Lambda0 with V(0) = s), lies in [lo, hi] up to one unit of the last
         printed digit at each end and has its strict sign.
   READING: start-theory.m, the defdata and assembly.m through the e8s2 reader (lines 166-172 of the pinned vtrack-assemble.wls, evaluated
     after its SHA-256 check); the code texts and the log as bytes (never evaluated).
   PASS RULE: every check passed, every control detected, the pinned numbers of checks and controls, no printed kernel message (counted by a
     Message handler, tested by one deliberate message).  FAIL-CLOSED OUTPUT (BRIEF-O2-R2 R4 F0): the stale data/e8-notes-k.m, .FAILED.m and
     .tmp of this script are deleted before the first check; data/e8-notes-k.m is written only on ALL CHECKS PASSED, after the last check;
     otherwise, and on any Abort, data/e8-notes-k.FAILED.m; nonzero exit on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[N[Round[AbsoluteTime[] - T0, 1/10]]] <> " s]";
EXPECTEDCHECKS = 15; EXPECTEDCONTROLS = 9;
nChk = 0; nChkPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failLabels = {};
nMsg = 0; msgNames = {};
Internal`AddHandler["Message", Function[mh, If[Last[mh] === True, nMsg++; If[Length[msgNames] < 20, AppendTo[msgNames, ToString[Extract[mh, {1, 1}, HoldForm], InputForm]]]]]];
chk[l_String, c_] := Module[{ok = TrueQ[c]}, nChk++; If[ok, nChkPass++, nFail++; AppendTo[failLabels, l]]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_String, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++, nFail++; AppendTo[failLabels, "CONTROL NOT detected: " <> l]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sha[f_] := If[FileExistsQ[f], IntegerString[FileHash[f, "SHA256"], 16, 64], "missing"];
slashes[p_String] := StringReplace[StringReplace[p, "\\" -> "/"], RegularExpression["/+$"] -> ""];
args = Rest[$ScriptCommandLine];
If[Length[args] > 1 || (Length[args] == 1 && ! StringQ[args[[1]]]), Print["e8-notes-k: ARGUMENT ERROR: the only argument is PROJ"]; Print["SOME CHECKS FAILED"]; Exit[2]];
projRoot = slashes[If[Length[args] >= 1, args[[1]], "G:/My Drive/Projects/TypeECRC"]];
outDir = Global`TCWork <> "/route2e8/notes/data"; outF = outDir <> "/e8-notes-k.m"; failF = outDir <> "/e8-notes-k.FAILED.m";
scriptPath = slashes[ExpandFileName[First[$ScriptCommandLine]]]; scriptSha = sha[scriptPath];
scriptRel = If[StringQ[Global`TCProj] && StringStartsQ[scriptPath, Global`TCProj <> "/", IgnoreCase -> True], StringDrop[scriptPath, StringLength[Global`TCProj] + 1],
   "(not under TCProj) " <> FileNameTake[scriptPath]];
scriptRec = <|"path" -> scriptRel, "sha256" -> scriptSha|>;
(* F0 (a): before the first check, the stale outputs of THIS script are removed *)
staleOld = If[DirectoryQ[outDir], Select[Join[{outF, failF}, FileNames["e8-notes-k*.tmp", outDir]], FileExistsQ], {}];
Scan[DeleteFile, staleOld];
hashRes = None; pinSpec = None; pins = None; haveReader = False;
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
endRun[stage_] := Module[{pass, verdict, ok, why = {}},
   If[stage =!= "complete", AppendTo[why, "the run stopped at " <> stage]];
   If[nFail > 0, AppendTo[why, ToString[nFail] <> " FAIL line(s)"]];
   If[nCtrlSeen != nCtrl, AppendTo[why, "a control was not detected"]];
   If[nChk != EXPECTEDCHECKS, AppendTo[why, "checks run " <> ToString[nChk] <> " != expected " <> ToString[EXPECTEDCHECKS]]];
   If[nCtrl != EXPECTEDCONTROLS, AppendTo[why, "controls run " <> ToString[nCtrl] <> " != expected " <> ToString[EXPECTEDCONTROLS]]];
   If[nMsg != 0, AppendTo[why, ToString[nMsg] <> " kernel message(s): " <> StringRiffle[msgNames, ", "]]];
   pass = why === {};
   verdict = <|"result" -> Which[pass, "ALL CHECKS PASSED", stage === "S0", "STOPPED AT S0", stage === "ABORTED", "ABORTED", True, "SOME CHECKS FAILED"],
     "nChecks" -> nChk, "nChecksPassed" -> nChkPass, "nChecksExpected" -> EXPECTEDCHECKS, "nFail" -> nFail, "nCtrl" -> nCtrl, "nCtrlSeen" -> nCtrlSeen,
     "nCtrlExpected" -> EXPECTEDCONTROLS, "kernelMessages" -> nMsg|>;
   section["SUMMARY"];
   Print["SUMMARY  e8-notes-k: checks ", nChkPass, " of ", nChk, " passed (expected ", EXPECTEDCHECKS, "); controls ", nCtrlSeen, " of ", nCtrl, " detected (expected ",
    EXPECTEDCONTROLS, "); FAIL lines ", nFail, "; kernel messages ", nMsg, "; stage ", stage, "; run time ", N[Round[AbsoluteTime[] - T0, 1/10]], " s"];
   If[pass,
    ok = writeOut[Join[<|"verdict" -> verdict, "script" -> scriptRec|>, outData], outF, safeGet];
    If[TrueQ[ok], Print["  wrote ", outF, " (sha256 ", sha[outF], "), read back through the e8s2 reader: verdict ", verdict["result"], ", script sha256 ", scriptSha];
     Print["ALL CHECKS PASSED"]; Exit[0],
     Print["FAIL  the output ", outF, " could not be written or read back"]; Print["SOME CHECKS FAILED"]; Exit[1]],
    Print["  not passed: ", StringRiffle[why, "; "]];
    ok = writeOut[<|"verdict" -> Append[verdict, "failLines" -> failLabels], "why" -> why, "script" -> scriptRec, "inputs" -> inputsSoFar[]|>, failF, Get];
    Print["  ", If[TrueQ[ok], "wrote " <> failF <> " (sha256 " <> sha[failF] <> ")", "the failure record " <> failF <> " could not be written"],
     ";  data/e8-notes-k.m NOT written"];
    Print["SOME CHECKS FAILED", If[stage === "ABORTED", " (ABORTED)", ""]]; Exit[1]]];
Print["e8-notes-k.wls   ", DateString[], ";  ", $Version];
Print["  script sha256 ", scriptSha, "  (", scriptRel, ";  hashed: First[$ScriptCommandLine] = ", scriptPath, ")"];
Print["  PROJ = ", projRoot, ";  work tree = ", Global`TCWork];
Print["  F0: the stale outputs of this script removed before the first check: ", If[staleOld === {}, "none were present", StringRiffle[staleOld, ", "]]];
(* F0 (b): any Abort (a vt-arith contract, Abort[], a caught time-limit abort) ends in endRun["ABORTED"]: FAILED.m written, nonzero exit *)
CheckAbort[
 notesk::selftest = "DELIBERATE test message of the kernel-message counter (expected here; excluded from the count)";
 msgTestDelta = Module[{n0 = nMsg, l0 = msgNames, d}, Message[notesk::selftest]; d = nMsg - n0; nMsg = n0; msgNames = l0; d];
 ctrl["S0: the kernel-message counter of the pass rule counts a printed message (the deliberate test message above; excluded from the count)", msgTestDelta === 1];

 (* ================================================================ S0 INPUTS ================================================================ *)
 section["S0  INPUTS: SHA-256 pins (a mismatch stops the script); the e8s2 reader"];
 FR = "cluster/e8-track-final/e8-track-survey/";
 pinSpec = {
   {"anchor", "PROJ", FR <> "CODE-SHA256SUMS.txt", "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557"},
   {"vtstart", "PROJ", FR <> "work/route2e8/cert8/tracker/vtrack-start.wls", "15377ee11ed563b0ed7b96713ca3b573f130c7dba59865bc36dae3a0b70d6ef4"},
   {"edef", "PROJ", FR <> "work/route2e8/cert8/tracker/e8-def.wl", "eb9175cb021ecbcdec2d44895ec6dd72b3036c34f3fbfa56b2d88ebeab4c0938"},
   {"assembler", "PROJ", FR <> "work/route2e8/cert8/tracker/vtrack-assemble.wls", "9f008af48e7ef3dae54fba7d6412fec50737f582256d285b9d27d16c701cb24f"},
   {"defdata", "PROJ", FR <> "work/route2e8/cert8/tracker/data/e8-defdata.m", "cf25a98763f63b085c9d7a9df43bdf903db0d0f27ab0b5aa4384d8722a8518a0"},
   {"theory", "PROJ", FR <> "results/start-theory.m", "1324c1e8581570dbcd1a74837748c1117cfd1f9b9c502a7889648edfb8f2428b"},
   {"assembly", "PROJ", FR <> "results/jobs/assembly.m", "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316"},
   {"startlog", "PROJ", FR <> "logs/start.log", "bc0cad96bcc31c1efffe8e69d49306bacea5db2106dfaf3d002d2567cb49a80a"}};
 pins = Map[{#[[1]], projRoot <> "/" <> #[[3]], #[[4]]} &, pinSpec];
 fileOf = AssociationThread[pins[[All, 1]] -> pins[[All, 2]]];
 hashRes = Table[Append[p, sha[p[[2]]]], {p, pins}];
 Do[Print["  ", If[r[[4]] === r[[3]], "ok        ", "MISMATCH  "], r[[3]], "  ", r[[1]], "  ", r[[2]], If[r[[4]] === r[[3]], "", "  (found " <> r[[4]] <> ")"]], {r, hashRes}];
 hashFlags[found_List] := Pick[pins[[All, 1]], MapThread[#1 =!= #2 &, {found, pins[[All, 3]]}]];
 If[! chk["S0: every one of the " <> ToString[Length[pins]] <> " inputs exists and has its pinned SHA-256", hashFlags[hashRes[[All, 4]]] === {}],
  Print["  S0: STOP -- an input is missing or differs from its pin; nothing is read."]; endRun["S0"]];
 (* the detection run on altered CONTENT: one byte of start.log changed; the SHA-256 of the altered bytes must be flagged for that file alone *)
 Module[{j = 8, ba, lst, k, hOrig, hAlt, flagged},
  ba = ReadByteArray[pins[[j, 2]]]; lst = Normal[ba]; k = Ceiling[Length[lst]/2];
  hOrig = IntegerString[Hash[ba, "SHA256"], 16, 64];
  hAlt = IntegerString[Hash[ByteArray[ReplacePart[lst, k -> BitXor[lst[[k]], 1]]], "SHA256"], 16, 64];
  flagged = hashFlags[ReplacePart[hashRes[[All, 4]], j -> hAlt]];
  ctrl["S0: the pin detection run on ALTERED CONTENT (start.log with byte " <> ToString[k] <> " of " <> ToString[Length[lst]] <> " xor 1; the unaltered bytes reproduce FileHash) flags exactly start.log",
   hOrig === hashRes[[j, 4]] && hAlt =!= hOrig && flagged === {"startlog"}]];
 (* the anchor lists the pinned code and data *)
 codeSums = Module[{txt = FromCharacterCode[BinaryReadList[fileOf["anchor"], "Byte"]], lns},
   lns = Select[StringSplit[txt, {"\r\n", "\n"}], StringMatchQ[#, RegularExpression["[0-9a-f]{64} \\*\\./.+"]] &];
   Association[Map[StringDrop[StringSplit[#, " ", 2][[2]], 3] -> StringTake[#, 64] &, lns]]];
 needSums = {"work/route2e8/cert8/tracker/vtrack-start.wls" -> "vtstart", "work/route2e8/cert8/tracker/e8-def.wl" -> "edef",
   "work/route2e8/cert8/tracker/vtrack-assemble.wls" -> "assembler", "work/route2e8/cert8/tracker/data/e8-defdata.m" -> "defdata"};
 chk["S0: the anchor CODE-SHA256SUMS.txt (sha256 0e43a0cc...) lists 33 files, among them vtrack-start.wls, e8-def.wl, vtrack-assemble.wls and the defdata with exactly the SHA-256 found here",
  Length[codeSums] == 33 && AllTrue[needSums, Lookup[codeSums, #[[1]], "absent"] === sha[fileOf[#[[2]]]] &]];
 (* the e8s2 reader: lines 166-172 of the pinned assembler, evaluated as they stand *)
 asmLines = StringSplit[FromCharacterCode[BinaryReadList[fileOf["assembler"], "Byte"]], "\n", All];
 readerPrefix = {166 -> "safeAllowed = {\"HoldComplete\", \"List\", \"Association\"", 167 -> "safeFull = Map[\"System`\" <> # &, safeAllowed]; safeCodes = Join[{9, 10, 13}, Range[32, 126]];",
   168 -> "safeParse[s0_] := Module[{s = s0, h}, If[! StringQ[s], Return[$Failed, Module]];", 169 -> "   If[! SubsetQ[safeCodes, Union[ToCharacterCode[s]]]",
   170 -> "   h = Quiet[Check[ToExpression[s, InputForm, HoldComplete], $Failed]];", 171 -> "   If[! SubsetQ[safeFull, Union[Cases[h, x_Symbol",
   172 -> "safeGet[f_] := Module[{b = Quiet[Check[BinaryReadList[f, \"Byte\"], $Failed]]}"};
 readerLinesOK = Length[asmLines] > 172 && AllTrue[readerPrefix, StringStartsQ[asmLines[[#[[1]]]], #[[2]]] &];
 If[readerLinesOK, Scan[ToExpression, {asmLines[[166]], asmLines[[167]], StringRiffle[asmLines[[168 ;; 171]], "\n"], asmLines[[172]]}]];
 haveReader = readerLinesOK && Length[DownValues[safeGet]] == 1 && Length[DownValues[safeParse]] == 1;
 If[! chk["S0: the e8s2 reader is lines 166-172 of the pinned vtrack-assemble.wls (each line begins as expected), evaluated as they stand: safeAllowed (18 names), safeCodes, safeParse, safeGet defined",
   haveReader && ListQ[safeFull] && Length[safeFull] == 18 && safeCodes === Join[{9, 10, 13}, Range[32, 126]]],
  Print["  S0: STOP -- the reader lines are not the expected ones."]; endRun["S0"]];
 ctrl["S0: the e8s2 reader refuses a data text holding a Global symbol (its twin with data atoms only is accepted)",
  safeParse["<|\"a\" -> {1, 2/3, noteskEvil}|>"] === $Failed && AssociationQ[safeParse["<|\"a\" -> {1, 2/3, None}|>"]]];
 thD = safeGet[fileOf["theory"]]; ddD = safeGet[fileOf["defdata"]]; asmD = safeGet[fileOf["assembly"]];
 If[! chk["S0: start-theory.m, the defdata and assembly.m are read through the e8s2 reader as data (associations)", AllTrue[{thD, ddD, asmD}, AssociationQ]],
  Print["  S0: STOP -- a data file was refused by the reader."]; endRun["S0"]];
 chk["S0: binding: assembly.m is certified on (0, 6] (version tracker-v3-e8, not partial) and records start-theory.m with the SHA-256 found here; start-theory.m is ok, labelsOK, checks {81, 0}",
  asmD["certified"] === True && asmD["range"] === {0, 6} && asmD["version"] === "tracker-v3-e8" && asmD["partial"] === False && AssociationQ[asmD["inputs"]] &&
   asmD["inputs"]["theory"] === sha[fileOf["theory"]] && thD["ok"] === True && thD["labelsOK"] === True && thD["checks"] === {81, 0}];

 (* ================================================================ A EXACT ALGEBRA ================================================================ *)
 section["A  EXACT symbolic identities of the hand step (N-3 Step 10 and Step 8); every symbol real"];
 ftD = (xc + I yc) - (xb + I yb);      (* Ft_c - Ft_b *)
 fB = xF + I yF;                         (* F_b *)
 bma[lk_] := lk + rjs - fB;              (* B_{K,js} - A = log K + Re F_js - F_b *)
 csK[lk_] := ComplexExpand[Im[ftD Conjugate[bma[lk]]]];
 chk["A1 (EXACT): c_K/s - c_50/s = (log K - log 50) Im(Ft_c - Ft_b) identically, c_K/s := Im[(Ft_c - Ft_b) conj(B_K - A)], B_K - A = log K + Re F_js - F_b",
  Expand[csK[lK] - csK[l50] - (lK - l50) ComplexExpand[Im[ftD]]] === 0];
 ctrl["A1: the same with Re(Ft_c - Ft_b) in place of Im(Ft_c - Ft_b) is NOT an identity",
  Expand[csK[lK] - csK[l50] - (lK - l50) ComplexExpand[Re[ftD]]] =!= 0];
 dd = l50 + rjs - fB; dK = dd + LL;    (* B_50 - A and B_K - A = (B_50 - A) + L, L = log(K/50) *)
 pA = al dd + be dK;                     (* P - A *)
 c50P = ComplexExpand[Im[pA Conjugate[dd]]]; cKP = ComplexExpand[Im[pA Conjugate[dK]]]; cC = ComplexExpand[Im[dK Conjugate[dd]]];
 chk["A2 (EXACT): for P = A + alpha (B_50 - A) + beta (B_K - A), B_K - A = (B_50 - A) + L: c_50(P) = beta C, c_K(P) = -alpha C, C = Im[(B_K - A) conj(B_50 - A)] = L Im F_b, c_50(P) c_K(P) = -alpha beta C^2",
  Expand[c50P - be cC] === 0 && Expand[cKP + al cC] === 0 && Expand[cC - LL yF] === 0 && Expand[c50P cKP + al be cC^2] === 0];
 ctrl["A2: with a vertical shift (B_K - A = (B_50 - A) + i L) the identity C = L Im F_b fails",
  Expand[ComplexExpand[Im[(dd + I LL) Conjugate[dd]]] - LL yF] =!= 0];
 a3 = {Resolve[ForAll[{u1, u2, u3}, u1 > 0 && u2 > 0 && u3 >= 0, u1 + u3 u2 > 0], Reals], Resolve[ForAll[{u1, u2, u3}, u1 < 0 && u2 < 0 && u3 >= 0, u1 + u3 u2 < 0], Reals]};
 chk["A3 (EXACT): x, y of one strict sign and L >= 0 give x + L y of that sign (both signs)", a3 === {True, True}];
 ctrl["A3: without L >= 0 the statement is false", Resolve[ForAll[{u1, u2, u3}, u1 > 0 && u2 > 0, u1 + u3 u2 > 0], Reals] === False];

 (* ================================================================ B CHECK (3) ================================================================ *)
 section["B  the certified start's check (3): the code text, the log lines, the exact values at s = 0"];
 txtLines[f_] := StringReplace[StringSplit[FromCharacterCode[BinaryReadList[f, "Byte"]], "\n", All], "\r" -> ""];
 vsL = txtLines[fileOf["vtstart"]]; edL = txtLines[fileOf["edef"]]; slL = txtLines[fileOf["startlog"]];
 b1want = {157 -> "FtTM[[b]] = tmShiftDiv[F]", 169 -> "(3) same-argument exclusion on s in [0, 1/2]",
   171 -> "sameCl = MemberQ[First[Select[VTDefClusters, MemberQ[#[\"labels\"], a] &]][\"labels\"], b]", 174 -> "If[sameCl,",
   176 -> "h = VTCImTM[tmSub[FtTM[[a]], FtTM[[b]]]]", 177 -> "hr = VTCRange[h, 0, 1/2]; ok = (hr[[1]] > 0 || hr[[2]] < 0)", 180 -> "{pr, VTDefPairs}",
   181 -> "(4) straight strings", 182 -> "l50 = bLogR[50];", 185 -> "BmA = tmAdd[tmAddBall[VTCReTM[FTM[[js]]], l50], tmNeg[FTM[[jo]]]]",
   186 -> "conjB = tmConj[BmA];", 190 -> "c = VTCImTM[tmMul[tmSub[FtTM[[j]], FtTM[[jo]]], conjB]]", 192 -> "rg = VTCRange[c, 0, 1/2];"};
 chk["B1: vtrack-start.wls (pinned): check (3) (lines 169-180) runs over VTDefPairs and for a pair in one cluster requires the range of Im(Ft_a - Ft_b) on [0, 1/2] to be of one strict sign; Ft = FtTM of line 157, the TMs of the cluster branch of check (4) (line 190)",
  Length[vsL] >= 200 && AllTrue[b1want, StringContainsQ[vsL[[#[[1]]]], #[[2]]] &]];
 chk["B1: e8-def.wl (pinned) line 40: VTDefPairs = all 36 pairs {a, b}, a < b, of the nine labels",
  Length[edL] >= 40 && StringContainsQ[edL[[40]], "VTDefPairs = Flatten[Table[{a, b}, {a, 9}, {b, a + 1, 9}], 1];"]];
 labs = ddD["labels"]; clus = ddD["clusters"];
 l0Of = Association[Flatten[Map[Function[cl, Map[labs[[#]] -> cl["Lambda0"] &, cl["labels"]]], clus]]];
 pairRe = RegularExpression["^PASS  no same-argument event on \\(0, R/2\\]: ([^,]+), (\\S+)  (.*)$"];
 rows = Table[StringCases[StringTrim[slL[[i]]], pairRe :> {"$1", "$2", "$3"}], {i, 59, 94}];
 okRows = Length[slL] >= 123 && AllTrue[rows, Length[#] == 1 &];
 prs = If[okRows, rows[[All, 1]], {}];
 chk["B2: start.log:59-94 are 36 PASS lines of check (3), one for each unordered pair of the nine labels; start.log:9 has R = 1/5000 and (0, 1/10000]; start.log:123 has 74 passed, 0 failed",
  okRows && Length[prs] == 36 && Sort[Map[Sort, prs[[All, {1, 2}]]]] === Sort[Map[Sort, Subsets[labs, {2}]]] &&
   StringContainsQ[slL[[9]], "vtrack-start: R = 1/5000, decided (0, 1/10000]"] && StringContainsQ[slL[[123]], "checks passed 74, failed 0"]];
 decRe = "-?[0-9]+\\.[0-9]+";
 rngRe = RegularExpression["^Im\\(Ft_a - Ft_b\\) in \\{(" <> decRe <> "), (" <> decRe <> ")\\}$"];
 absRe = RegularExpression["^\\|Im\\(F_a - F_b\\)\\| < (" <> decRe <> ")$"];
 dec[s_String] := Module[{neg = StringStartsQ[s, "-"], pp}, pp = StringSplit[StringDelete[s, "-"], "."]; If[neg, -1, 1] (FromDigits[pp[[1]]] + FromDigits[pp[[2]]]/10^StringLength[pp[[2]]])];
 ulp[s_String] := 10^-StringLength[Last[StringSplit[s, "."]]];
 rngOf = Association[Map[Function[r, Module[{m = StringCases[r[[3]], rngRe :> {"$1", "$2"}]}, {r[[1]], r[[2]]} -> If[Length[m] == 1, m[[1]], None]]], prs]];
 same16 = Select[Keys[rngOf], rngOf[#] =!= None &];
 cross20 = Select[prs, Length[StringCases[#[[3]], absRe]] == 1 &];
 b2Pred[l0m_] := Sort[Map[Sort, same16]] === Sort[Map[Sort, Select[Subsets[labs, {2}], l0m[#[[1]]] === l0m[#[[2]]] &]]];
 chk["B2: exactly the 16 same-cluster pairs of the defdata clusters ({1, 3, 3', 4', 5} over 2; {2, 2', 4, 6} over -2) print a range Im(Ft_a - Ft_b) in {lo, hi}; the other 20 print |Im(F_a - F_b)| < x",
  Length[same16] == 16 && Length[cross20] == 20 && b2Pred[l0Of] && Sort[Values[l0Of]] === Sort[{2, 2, 2, 2, 2, -2, -2, -2, -2}]];
 ctrl["B2: with the clusters of the labels 3 and 2 exchanged the same-cluster pairs are not the pairs that print a range", ! b2Pred[Join[l0Of, <|"3" -> l0Of["2"], "2" -> l0Of["3"]|>]]];
 chk["B2: each of the 16 printed ranges is of one strict sign (lo <= hi and lo > 0 or hi < 0): check (3) certified Im(Ft_a - Ft_b) sign-definite on [0, 1/2] for every same-cluster pair",
  Length[same16] == 16 && AllTrue[same16, Module[{lo = dec[rngOf[#][[1]]], hi = dec[rngOf[#][[2]]]}, lo <= hi && (lo > 0 || hi < 0)] &]];
 slE = Association[thD["slopesExact"]];
 RR = 1/5000; zv = Exp[2 Pi I/120];
 exact0[slm_, l0m_][pr_] := RR ComplexExpand[Im[(slm[pr[[1]]] - slm[pr[[2]]]) /. \[FormalZ] -> zv]]/l0m[pr[[1]]];
 b3Row[slm_, l0m_][pr_] := Module[{v = exact0[slm, l0m][pr], s1 = rngOf[pr][[1]], s2 = rngOf[pr][[2]], lo, hi, inQ, sgnQ},
   lo = dec[s1]; hi = dec[s2];
   inQ = TrueQ[lo - ulp[s1] <= v] && TrueQ[v <= hi + ulp[s2]];
   sgnQ = If[lo > 0, TrueQ[v > 0], TrueQ[v < 0]];
   {pr, inQ, sgnQ, ToString[N[v, 10]]}];
 b3 = Map[b3Row[slE, l0Of], same16];
 Do[Print["    pair (", r[[1, 1]], ", ", r[[1, 2]], "): certified range {", rngOf[r[[1]]][[1]], ", ", rngOf[r[[1]]][[2]], "}, exact R Im((s_a - s_b)/Lambda0) = ", r[[4]],
   ", inside ", r[[2]], ", same sign ", r[[3]]], {r, b3}];
 chk["B3: for each of the 16 same-cluster pairs (a, b) the exact value at s = 0, Im(Ft_a(0) - Ft_b(0)) = R Im((s_a - s_b)/Lambda0) (R = 1/5000; s = slopesExact of start-theory.m at zeta = e^(2 pi i/120)), lies in the certified range of start.log (one unit of the last printed digit added at each end) and has its strict sign",
  Length[b3] == 16 && AllTrue[b3, #[[2]] && #[[3]] &]];
 ctrl["B3: with the exact slopes of 3 and 3' exchanged some pair leaves its certified range or changes sign",
  ! AllTrue[Map[b3Row[Join[slE, <|"3" -> slE["3'"], "3'" -> slE["3"]|>], l0Of], same16], #[[2]] && #[[3]] &]];
 ctrl["B3: with Lambda0 of the wrong sign all 16 exact values disagree in sign with the certified ranges",
  AllTrue[Map[b3Row[slE, Map[-# &, l0Of]], same16], ! #[[3]] &]];
 chk["S0: every input still has its pinned SHA-256 at the end of the run", AllTrue[pins, sha[#[[2]]] === #[[3]] &]];
 outData = <|"item" -> "O2 notes round 2: machine checks of the hand step N-3 (Step 10, all K >= 50; Step 8) and of the orientation of the start's check (3)",
   "inputs" -> inputsSoFar[],
   "checkThreePairs" -> Map[<|"pair" -> #[[1]], "certifiedRange" -> rngOf[#[[1]]], "exactAtZero" -> #[[4]], "inside" -> #[[2]], "sameSign" -> #[[3]]|> &, b3]|>;
 endRun["complete"],
 endRun["ABORTED"]];
