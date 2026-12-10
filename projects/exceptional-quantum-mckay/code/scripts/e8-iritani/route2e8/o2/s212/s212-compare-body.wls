(* s212-compare.wls [PROJ [O2]] msha=<sha256 of logs/s212-run-manifest.txt> : E8 Iritani form, Part A, Route 2, O2 item s212 = S2.12 LOCAL
   HALF (plan agreed 13 Oct 2026; O2/BRIEF-O2.txt, THE ITEMS; round 2: O2/BRIEF-O2-R2.txt, fixes M1, M2, M3, F0 of combined-s212).  ASCII only.
   One kernel.  Run by s212-run.sh after its phase 1 (the reruns of the anchored code in a COPY of F, the tampered copies, the text screen, the
   feet control, the driver checks); this script judges them, one PASS or FAIL line per check.
   PROJ = the project folder (default G:/My Drive/Projects/TypeECRC), read only: F = PROJ/cluster/e8-track-final/e8-track-survey, the
          copy-back of the S2.11 certified run (anchor = sha256 of F/CODE-SHA256SUMS.txt = 0e43a0cc...).  F's files are read IN PLACE.
   O2   = the O2 folder (default: the parent of Global`TCProj): O2/b-s212/F-copy (the copy, with rerun/start-theory.m and the regenerated
          results/jobs/assembly.m), O2/b-s212/tamper-t1|t2|t3/jobs (the tampered job results and their assemblies), O2/b-s212/screen-ctl,
          O2/b-s212/feet-ctl, O2/inputs/s211rec/fix/s2/screen.pl (SCREEN).
   msha = the SHA-256 of the run manifest logs/s212-run-manifest.txt written by s212-run.sh (phase 2): it lists the SHA-256 of every file this
          script reads from the driver's phase 1, of the driver's log logs/s212-run.log, of s212-run.sh and of tamper.pl; each is checked
          before it is read.
   F0 (round 2)  after the arguments are parsed and before the first check, data/s212-compare.m, data/s212-compare.FAILED.m and every
              data/s212-compare*.tmp are deleted (only those) and the deletion is printed; the whole body runs inside CheckAbort, so that any
              Abort ends in endRun with the verdict ABORTED (data/s212-compare.FAILED.m, SOME CHECKS FAILED, nonzero exit); tc-launch's own time
              limit is NOT caught by CheckAbort (F0 demonstration D4 of round 2: exit 124, no record), so the body also runs under this script's
              TimeConstrained with tc-launch's limit minus 15 s, whose expiry ends in endRun with the verdict ABORTED too; a failed integrity
              check that the later steps rely on (S0 pins and manifest; S1 code hashes and the reader) stops the script there (endRun).
   S0 INPUTS  every input bound by its FULL SHA-256 before it is read (F's files, the driver s212-run.sh and tamper.pl by the pins below, the
              driver's files by the manifest); a mismatch stops the script (STOPPED AT S0).
   S1 COPY AND READER  the 33 anchored files of F/CODE-SHA256SUMS.txt have their hashes in F and in the COPY; every file of F/results but
              jobs/assembly.m has a byte-identical copy in COPY/results; the e8s2 reader is taken from its EXACT lines in the pinned
              vtrack-assemble.wls (lines 166-172: safeAllowed, safeFull, safeParse, safeGet; sha256 9f008af4...) and evaluated; every data
              file below is read through it (never Get).
   S2 THEORY RERUN  e8-start-theory.wls of the COPY on COPY/results/start.m: its log (81 PASS lines = F's in order, the START path of the
              LABELS line normalised; its 26 built-in controls = F's, in order; no FAIL; no kernel message; round 2 [M2-1]: its tc-launch header
              names START and out in the COPY, its LABELS line the COPY's start.m, and no Stanage path appears) and its output against
              F/results/start-theory.m KEY BY KEY (round 2 [M1]: SameQ AND the exact text ToString[value, InputForm]).  IGNORED FIELD
              (documented machine field, the only one): "start", written by e8-start-theory.wls:345 as opt["START"], the command-line path of the
              START file; its content is bound by "startSha", which is compared.  A check shows that with no field ignored exactly {"start"}
              differs.  BYTE LEVEL (independent of the reader): the rerun file has CR LF line ends (Put on Windows); read with LF it equals F's
              file byte for byte before the key "start" and from the key "startSha" on.  Round 2 [M3-1]: every value of the "manifest" key
              equals the sha256 of the corresponding file in the COPY and its CODE-SHA256SUMS.txt entry.
   S3 ASSEMBLY RERUN  vtrack-assemble.wls of the COPY exactly as F/asm.sbatch (it rewrote COPY/results/jobs/assembly.m): its log (234 PASS
              lines = F's in order, 54 built-in controls refused = F's, the summary 180/0 and 54 of 54, CERTIFIED: (0, 6] (partial
              assembly: False), no FAIL, no kernel message; round 2 [M2-2]: its tc-launch header names the COPY's start.m, jobs and theory, no
              Stanage path but the one echo of start.m's recorded params, vtrack-assemble.wls:236, equal to F's line) and the regenerated assembly.m against F/results/jobs/assembly.m KEY BY KEY (SameQ and InputForm text) with NO field
              ignored (assembly.m holds no time or machine field: vtrack-assemble.wls:602-607; job files by relative name).  BYTE LEVEL: the
              regenerated file has CR LF line ends; read with LF its SHA-256 is F's 8451084f... (the LF hash is calibrated on F's own file).
              Round 2 [M3-2], [M3-3]: every value of assembly.m's "manifest" equals the sha256 of the file in the COPY and its CODE-SHA256SUMS
              entry; every input hash ("inputs": start, theory, the 24 jobs) equals the sha256 of the file in the COPY (and F's in place).
              One predicate (sameKey) serves the key checks and the comparator's controls; one (logVerdict) the assembler runs of S3 and S4.
   S4 ONE ALTERED BYTE  three copies of the 24 job results with one byte altered (tamper.pl), each bound to F's original by the SHA-256
              recorded in F's assembly.m: t1 a non-ASCII byte (the reader must refuse the file, the assembler must end NOT CERTIFIED
              with its reader FAIL line, certified -> False); t2 the ASCII digit of "tReached" of fx-05 (the assembler must refuse it:
              its chain check (b), NOT CERTIFIED, certified -> False); t3 the last ASCII digit of a ball numerator of fx-05 (about 1e-110,
              below the ball radii; the comparator must flag the regenerated assembly.m: its recorded input hash of fx-05 changes; the
              assembler's own verdict on t3 is INFORMATION: the assembler is not a byte-integrity check, the recorded hashes are).
   S5 SCREEN  screen.pl (sha256 e997e8e2...) over every file of F/results (53, in place), of COPY/results after the reruns plus
              COPY/rerun/start-theory.m (54): all pass; controls: the t1 file (non-ASCII) and a copy of the rerun theory output with one
              blank turned into a backslash must fail.
   S6 THE DRIVER (round 2 [M2-4])  logs/s212-run.log (bound by the manifest) names this PROJ, O2 and COPY, records step 0 and step 1 as OK, has no
              STOP and no FAIL line, and ends "s212-run.sh: ALL CHECKS PASSED"; s212-run.sh and tamper.pl are pinned in S0 and recorded.
   CONTROLS of the comparator itself: one exact slope changed by 1, one slope ball radius changed by 2^-1000, one same-argument tlo changed
              by 2^-200, one recorded input hash changed: each must be refused by the key predicate and flagged at its key; the byte-level
              predicates must refuse the one-backslash copy of the rerun theory output (S2) and the t3 assembly.m (S3).  Round 2: the feet
              control (one feet Real changed in its last printed digit) must be refused by the KEY predicate itself [M1-C1] (and by the byte
              predicate [M1-C2]); F's own Stanage logs in place of the rerun logs must be refused [M2-C1, M2-C2]; a driver log not ending ALL
              CHECKS PASSED, or naming another copy, must be refused [M2-C3, M2-C4]; one recorded hash altered (theory manifest, assembly
              manifest, assembly inputs) and one key mapped to a wrong file must be refused [M3-C1..C4].
   PASS RULE  every check passed, every control detected, the pinned numbers of checks and controls, and zero kernel messages ($MessageList).
   OUTPUT (fail-closed)  data/s212-compare.m only on ALL CHECKS PASSED, after the last check, with "verdict" (counts) and "script" (sha256 of
              First[$ScriptCommandLine]); otherwise data/s212-compare.FAILED.m.  Inputs recorded by root + relative path + sha256. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; secs[] := ToString[NumberForm[N[Round[AbsoluteTime[] - T0, 1/10]], {Infinity, 1}]]; tm[] := "   [" <> secs[] <> " s]";
nChkExpected = 84; nCtrlExpected = 24;   (* the pinned numbers of checks (non-control PASS lines) and controls (round 1: 70 and 14) *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0; failLabels = {}; ctlNames = {}; curSection = "the start (before F0)";
chk[l_, c_, inf_: ""] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++; AppendTo[failLabels, ToString[l]]];
   Print[If[ok, "PASS  ", "FAIL  "], l, If[inf === "", "", "  [" <> ToString[inf] <> "]"]]; ok];
ctrl[l_, detected_, inf_: ""] := Module[{ok = TrueQ[detected]}, nCtrl++; AppendTo[ctlNames, <|"control" -> ToString[l], "detected" -> ok|>];
   If[ok, nCtrlSeen++; nPass++, nFail++; AppendTo[failLabels, "CONTROL NOT detected: " <> ToString[l]]];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l, If[inf === "", "", "  [" <> ToString[inf] <> "]"]]; ok];
info[x__] := Print["  INFO  ", x];
section[s_] := (curSection = ToString[s]; Print[""]; Print["=== ", s, tm[]]);
sha[f_] := If[FileExistsQ[f], IntegerString[FileHash[f, "SHA256"], 16, 64], "missing"];
slashes[p_String] := StringReplace[StringReplace[p, "\\" -> "/"], RegularExpression["/+$"] -> ""];
ifm[x_] := ToString[x, InputForm];
flipHex[h_String] := StringReplacePart[h, If[StringTake[h, 1] === "0", "1", "0"], {1, 1}];   (* one hex digit of a recorded hash changed *)
(* text of a file: its bytes as Latin-1 characters (no decoding), CR LF -> LF; lines *)
textOf[f_] := Module[{b = Quiet[Check[BinaryReadList[f, "Byte"], $Failed]]}, If[ListQ[b], StringReplace[FromCharacterCode[b], "\r\n" -> "\n"], ""]];
linesOf[f_] := StringSplit[textOf[f], "\n"];
lastNonEmpty[ls_] := SelectFirst[Reverse[ls], StringTrim[#] =!= "" &, ""];
msgLines[ls_] := Select[ls, StringMatchQ[#, RegularExpression["^[A-Za-z$][A-Za-z0-9$`]*::[A-Za-z0-9$]+:.*"]] &];
(* ---------------- the fail-closed end ---------------- *)
writeOut[data_, f_] := Module[{tmp = f <> ".tmp", back},
   If[! DirectoryQ[outDir], CreateDirectory[outDir]];
   Block[{$CharacterEncoding = "PrintableASCII"}, Put[data, tmp]]; back = Quiet[Check[Get[tmp], $Failed]];
   If[AssociationQ[back] && back["verdict"] === data["verdict"], If[FileExistsQ[f], DeleteFile[f]]; RenameFile[tmp, f]; FileExistsQ[f], False]];
inputsRec[] := If[ListQ[pinSpec] && ListQ[hashRes] && Length[pinSpec] == Length[hashRes],
   Table[<|"name" -> pinSpec[[i, 1]], "root" -> pinSpec[[i, 2]], "path" -> pinSpec[[i, 3]], "sha256" -> hashRes[[i]], "pinned" -> pinSpec[[i, 4]]|>, {i, Length[pinSpec]}],
   "not computed: the run stopped before the inputs were hashed"];
(* endRun[stage]: stage "complete" (the end of the body), "S0" / "S1" / "F0" (a stop after a failed integrity check: STOPPED AT <stage>), or
   "ABORTED" (an Abort reached the top level of the body: the CheckAbort below; or the body's time budget expired: the TimeConstrained below;
   round 2, F0 (b); abortWhy says which) *)
abortWhy = "an Abort reached the top level of the body";
endRun[stage_] := Module[{nChk = nPass - nCtrlSeen, nMsg = Length[$MessageList], pass, verdict, ok, why = {}, vf},
   If[stage === "ABORTED", AppendTo[why, "ABORTED: " <> abortWhy <> " during the section " <> curSection],
    If[stage =!= "complete", AppendTo[why, "stopped at " <> ToString[stage]]]];
   If[nFail > 0, AppendTo[why, ToString[nFail] <> " FAIL line(s)"]];
   If[nCtrlSeen != nCtrl, AppendTo[why, "controls detected " <> ToString[nCtrlSeen] <> " of " <> ToString[nCtrl]]];
   If[stage === "complete" && nChk != nChkExpected, AppendTo[why, "checks passed " <> ToString[nChk] <> ", pinned " <> ToString[nChkExpected]]];
   If[stage === "complete" && nCtrl != nCtrlExpected, AppendTo[why, "controls " <> ToString[nCtrl] <> ", pinned " <> ToString[nCtrlExpected]]];
   If[nMsg > 0, AppendTo[why, ToString[nMsg] <> " kernel message(s)"]];
   pass = why === {};
   verdict = <|"result" -> Which[pass, "ALL CHECKS PASSED", stage === "ABORTED", "ABORTED", stage =!= "complete", "STOPPED AT " <> ToString[stage], True, "SOME CHECKS FAILED"],
     "nChecksPassed" -> nChk, "nFail" -> nFail, "nCtrl" -> nCtrl, "nCtrlDetected" -> nCtrlSeen, "nChecksPinned" -> nChkExpected, "nCtrlPinned" -> nCtrlExpected, "kernelMessages" -> nMsg|>;
   section["SUMMARY"];
   Print["SUMMARY  s212-compare: checks ", nChk, " passed (pinned ", nChkExpected, "), ", nFail, " failed;  controls ", nCtrlSeen, " of ", nCtrl, " detected (pinned ",
     nCtrlExpected, ");  kernel messages ", nMsg, ";  ", secs[], " s", If[pass, "", ";  NOT PASSED: " <> StringRiffle[why, "; "]]];
   If[nMsg > 0, Print["  kernel messages: ", ifm[$MessageList]]];
   If[pass,
    ok = writeOut[Join[<|"verdict" -> verdict, "script" -> scriptRec|>, outData], outF];
    If[TrueQ[ok], Print["  wrote " <> outRel <> " (sha256 " <> sha[outF] <> ")"]; Print["ALL CHECKS PASSED"]; Exit[0]];
    (* round 2: the output could not be written: no output, and the failure record *)
    Print["  FAIL  the output could not be written (read-back)"]; If[FileExistsQ[outF], DeleteFile[outF]];
    vf = verdict; vf["result"] = "SOME CHECKS FAILED";
    ok = writeOut[<|"verdict" -> vf, "why" -> {"the output could not be written (read-back)"}, "script" -> scriptRec, "inputs" -> inputsRec[]|>, failF];
    Print["  ", If[TrueQ[ok], "wrote " <> failRel <> " (sha256 " <> sha[failF] <> ")", "the failure record could not be written"]];
    Print["SOME CHECKS FAILED"]; Exit[1],
    (* not passed.  F0 (a) removed any earlier output at the start, so an output present now was written by THIS run before an Abort *)
    If[FileExistsQ[outF], DeleteFile[outF]; Print["  removed " <> outRel <> " (written by this run before the Abort)"]];
    vf = verdict; vf["failLines"] = failLabels;
    ok = writeOut[<|"verdict" -> vf, "why" -> why, "script" -> scriptRec, "inputs" -> inputsRec[]|>, failF];
    Print["  ", If[TrueQ[ok], "wrote " <> failRel <> " (sha256 " <> sha[failF] <> ")", "the failure record could not be written"], ";  ", outRel, " NOT written"];
    If[stage === "ABORTED", Print["ABORTED"]];
    Print["SOME CHECKS FAILED"]; Exit[1]]];

(* ---------------- arguments, roots, the script record ---------------- *)
args = Rest[$ScriptCommandLine];
posArgs = Select[args, ! StringContainsQ[#, "="] &]; kv = Association[Map[Rule @@ StringSplit[#, "=", 2] &, Select[args, StringContainsQ[#, "="] &]]];
projRoot = slashes[If[Length[posArgs] >= 1, posArgs[[1]], "G:/My Drive/Projects/TypeECRC"]];
o2Root = slashes[If[Length[posArgs] >= 2, posArgs[[2]], ParentDirectory[Global`TCProj]]];
msha = Lookup[kv, "msha", "none given"];
rootDir = <|"PROJ" -> projRoot, "O2" -> o2Root, "TCWork" -> Global`TCWork|>;
fp[root_, rel_] := rootDir[root] <> "/" <> rel;
fRel = "cluster/e8-track-final/e8-track-survey"; fF[rel_] := fp["PROJ", fRel <> "/" <> rel];
cRel = "b-s212/F-copy"; fC[rel_] := fp["O2", cRel <> "/" <> rel];
logRel = "route2e8/o2/s212/logs"; fL[n_] := fp["TCWork", logRel <> "/" <> n];
outDir = Global`TCWork <> "/route2e8/o2/s212/data"; outF = outDir <> "/s212-compare.m"; failF = outDir <> "/s212-compare.FAILED.m";
outRel = "TCWork:route2e8/o2/s212/data/s212-compare.m"; failRel = "TCWork:route2e8/o2/s212/data/s212-compare.FAILED.m";
scriptPath = slashes[ExpandFileName[First[$ScriptCommandLine]]]; scriptSha = sha[scriptPath];
scriptRel = If[StringStartsQ[scriptPath, Global`TCWork <> "/", IgnoreCase -> True], "TCWork:" <> StringDrop[scriptPath, StringLength[Global`TCWork] + 1], "(not under TCWork) " <> FileNameTake[scriptPath]];
scriptRec = <|"path" -> scriptRel, "sha256" -> scriptSha|>;
pinSpec = None; hashRes = None; outData = <||>;
Print["s212-compare.wls   ", DateString[], ";  ", $Version];
Print["  script sha256 ", scriptSha, "  (", scriptRel, "; tc-launch evaluates a temporary copy, the hash is of First[$ScriptCommandLine])"];
Print["  PROJ = ", projRoot, ";  O2 = ", o2Root, ";  TCWork = ", Global`TCWork, ";  msha = ", msha];

(* ============================================ THE BODY: every Abort inside it ends in endRun["ABORTED"] (round 2, F0 (b)) ============================================
   tc-launch's own TimeConstrained (the LIMIT of the runner) is not caught by CheckAbort (F0 demonstration D4); so the body also runs under this
   script's TimeConstrained, with a budget of tc-launch's limit (its Global`limit) minus 15 s and the time used so far, whose expiry ends in
   endRun["ABORTED"] too (the 15 s leave endRun time to write the failure record before tc-launch's limit) *)
tcLimit = If[NumericQ[Global`limit] && Global`limit > 0, Global`limit, None];
budget = If[tcLimit === None, 10^6, Max[5, N[tcLimit] - 15 - (AbsoluteTime[] - T0)]];
Print["  F0 (b): the body runs inside CheckAbort and inside TimeConstrained with a budget of ", Round[budget], " s (tc-launch's limit ", tcLimit,
  " s minus 15 s and the time used so far)"];
TimeConstrained[
CheckAbort[
(
(* ====================================================================== F0 (a) ====================================================================== *)
section["F0  THE STALE OUTPUTS OF THIS SCRIPT (deleted before the first check; round 2)"];
staleList[] := If[DirectoryQ[outDir], Join[Select[{outF, failF}, FileExistsQ], Map[slashes, FileNames["s212-compare*.tmp", outDir]]], {}];
staleF = staleList[];
Scan[DeleteFile, staleF];
Print["  F0: deleted the stale outputs of this script before the first check: ", If[staleF === {}, "none present", StringRiffle[Map["data/" <> FileNameTake[#] &, staleF], ", "]],
  "  (only data/s212-compare.m, data/s212-compare.FAILED.m, data/s212-compare*.tmp)"];
chk["F0-1: no output of this script is present before the first check (data/s212-compare.m, data/s212-compare.FAILED.m, data/s212-compare*.tmp)", staleList[] === {},
  ToString[Length[staleF]] <> " deleted"];
If[staleList[] =!= {}, Print["  F0: STOP -- a stale output could not be deleted."]; endRun["F0"]];

(* ====================================================================== S0 ====================================================================== *)
section["S0  INPUTS: SHA-256 pins (a mismatch stops the script)"];
pinFixed = {
   {"F anchor CODE-SHA256SUMS.txt", "PROJ", fRel <> "/CODE-SHA256SUMS.txt", "0e43a0cc9d0b36a7469fb20c6d1e14a5a8f02d64b91b33226ed6e266bd290557"},
   {"F results/start.m", "PROJ", fRel <> "/results/start.m", "e334269711725fedf07a0ce904d647b5d1e069972840e644cb952d016c8d9240"},
   {"F results/start-theory.m", "PROJ", fRel <> "/results/start-theory.m", "1324c1e8581570dbcd1a74837748c1117cfd1f9b9c502a7889648edfb8f2428b"},
   {"F results/jobs/assembly.m", "PROJ", fRel <> "/results/jobs/assembly.m", "8451084f11d5fe5465a0cfdcb054682b2a445e426de3ae7b5bf324ea5fdae316"},
   {"F results/VERDICT.txt", "PROJ", fRel <> "/results/VERDICT.txt", "cbe5ce7ecb49eb1a1a93626a7fbaea111e0aaee2307e081d1c781c8cc9f85c55"},
   {"F results/final-anchor.txt", "PROJ", fRel <> "/results/final-anchor.txt", "c326176082fa7b89a8087464e0eab3ff5b462a2d000aafef4ffeee100a5aa146"},
   {"F vtrack-assemble.wls (the e8s2 reader)", "PROJ", fRel <> "/work/route2e8/cert8/tracker/vtrack-assemble.wls", "9f008af48e7ef3dae54fba7d6412fec50737f582256d285b9d27d16c701cb24f"},
   {"F e8-start-theory.wls", "PROJ", fRel <> "/work/route2e8/cert8/tracker/e8-start-theory.wls", "854a5d3c298fd699bbbd5839923a1b966b6fbc071a2f01341ad2f59232e935c9"},
   {"F logs/start-theory.log", "PROJ", fRel <> "/logs/start-theory.log", "a8966e0ec07a5eb9130acf80c11d5a5cd056d0c67582a95a1c87be93c2211870"},
   {"F logs/assemble.log", "PROJ", fRel <> "/logs/assemble.log", "5f05c7ddb0102a44a4277369b48a4b33425506c31f905d5bb375fd7534907d05"},
   {"SCREEN screen.pl", "O2", "inputs/s211rec/fix/s2/screen.pl", "e997e8e27371aa5e7ec34c29ad8818e277913c40fc12e804a5c73822b3d91ebf"},
   {"the run manifest of s212-run.sh", "TCWork", logRel <> "/s212-run-manifest.txt", msha},
   {"[M2-5] the driver s212-run.sh (round 2)", "TCWork", "route2e8/o2/s212/s212-run.sh", "e1cc1526a1f895452b39dd7bbaee34a5330ca4680e44724f88d367d7d7e66476"},
   {"[M2-6] tamper.pl, the one-byte tool of the driver (round 2)", "TCWork", "route2e8/o2/s212/tamper.pl", "62b87f4ffa1dd3f76af051ac0f2fa5a28766a42c0c1079d3799cbe17f24bdbf0"}};
manExpected = Join[Map["O2:" <> # &, {cRel <> "/rerun/start-theory.m", cRel <> "/results/jobs/assembly.m", cRel <> "/results/start.m", cRel <> "/results/start-theory.m",
      "b-s212/tamper-t1/jobs/ev-03/result.m", "b-s212/tamper-t2/jobs/fx-05/result.m", "b-s212/tamper-t3/jobs/fx-05/result.m",
      "b-s212/tamper-t1/jobs/assembly.m", "b-s212/tamper-t2/jobs/assembly.m", "b-s212/tamper-t3/jobs/assembly.m", "b-s212/screen-ctl/start-theory-bs.m",
      "b-s212/feet-ctl/assembly-feet.m"}],
   Map["TCWork:" <> logRel <> "/" <> # &, {"theory-rerun.log", "assemble-rerun.log", "assemble-tamper-t1.log", "assemble-tamper-t2.log", "assemble-tamper-t3.log",
      "screen-F.txt", "screen-F.list", "screen-copy.txt", "screen-copy.list", "screen-ctl-t1.txt", "screen-ctl-bs.txt", "screen-info-t23.txt", "s212-tamper.txt", "s212-runs.txt",
      "s212-run.log"}],
   {"TCWork:route2e8/o2/s212/s212-run.sh", "TCWork:route2e8/o2/s212/tamper.pl"}];
hashFixed = Table[sha[fp[p[[2]], p[[3]]]], {p, pinFixed}];
Do[chk["S0: " <> pinFixed[[i, 1]] <> " (" <> pinFixed[[i, 2]] <> ":" <> pinFixed[[i, 3]] <> ") has the pinned sha256 " <> StringTake[pinFixed[[i, 4]], UpTo[8]] <> "...",
   hashFixed[[i]] === pinFixed[[i, 4]], hashFixed[[i]]], {i, Length[pinFixed]}];
pinSpec = pinFixed; hashRes = hashFixed;
If[hashFixed =!= pinFixed[[All, 4]], Print["  S0: STOP -- a pinned input differs; nothing else is read."]; endRun["S0"]];
(* the manifest: lines "<sha256>  ROOT:relative path"; it must list exactly the expected files *)
manLines = Select[linesOf[fp["TCWork", logRel <> "/s212-run-manifest.txt"]], StringTrim[#] =!= "" &];
manParsed = Map[StringCases[#, RegularExpression["^([0-9a-f]{64})  (O2|TCWork):(.+)$"] :> {"$1", "$2", "$3"}] &, manLines];
manOK = AllTrue[manParsed, Length[#] == 1 &] && Sort[Map[#[[1, 2]] <> ":" <> #[[1, 3]] &, manParsed]] === Sort[manExpected];
chk["S0: the run manifest lists exactly the " <> ToString[Length[manExpected]] <> " files of the driver (phase 1 outputs, the feet control, logs/s212-run.log, s212-run.sh, tamper.pl; each as sha256  ROOT:path)", manOK, ToString[Length[manLines]] <> " lines"];
If[! manOK, Print["  S0: STOP -- the manifest is not the expected list."]; endRun["S0"]];
manEntries = Map[{"driver file " <> #[[1, 3]], #[[1, 2]], #[[1, 3]], #[[1, 1]]} &, manParsed];
hashMan = Table[sha[fp[e[[2]], e[[3]]]], {e, manEntries}];
pinSpec = Join[pinFixed, manEntries]; hashRes = Join[hashFixed, hashMan];
chk["S0: every file of the manifest has the sha256 the manifest records (" <> ToString[Length[manEntries]] <> " files)", hashMan === manEntries[[All, 4]],
  ToString[Pick[manEntries[[All, 3]], MapThread[SameQ, {hashMan, manEntries[[All, 4]]}], False]]];
If[hashMan =!= manEntries[[All, 4]], Print["  S0: STOP -- a driver file changed after the driver hashed it."]; endRun["S0"]];
chk["S0: F/results/final-anchor.txt holds the anchor, and VERDICT.txt reads CERTIFIED (0, 6] with the anchor = ANCHOR",
  StringTrim[textOf[fF["results/final-anchor.txt"]]] === pinFixed[[1, 4]] &&
   StringContainsQ[textOf[fF["results/VERDICT.txt"]], "VERDICT: CERTIFIED (0, 6]"] && StringContainsQ[textOf[fF["results/VERDICT.txt"]], pinFixed[[1, 4]] <> " = ANCHOR"]];

(* ====================================================================== S1 ====================================================================== *)
section["S1  THE COPY OF F AND THE e8s2 READER"];
codeLines = Select[linesOf[fF["CODE-SHA256SUMS.txt"]], StringTrim[#] =!= "" &];
codeParsed = Map[StringCases[#, RegularExpression["^([0-9a-f]{64}) \\*\\./(.+)$"] :> {"$1", "$2"}] &, codeLines];
codeOK = Length[codeLines] == 33 && AllTrue[codeParsed, Length[#] == 1 &];
codeInF = If[codeOK, Table[sha[fF[c[[1, 2]]]] === c[[1, 1]], {c, codeParsed}], {False}];
codeInC = If[codeOK, Table[sha[fC[c[[1, 2]]]] === c[[1, 1]], {c, codeParsed}], {False}];
codeS1 = chk["S1: the 33 anchored files of F/CODE-SHA256SUMS.txt have their recorded sha256 in F (in place) and in the COPY (the code that was rerun)",
  codeOK && AllTrue[codeInF, TrueQ] && AllTrue[codeInC, TrueQ], ToString[Count[codeInF, True]] <> " in F, " <> ToString[Count[codeInC, True]] <> " in COPY"];
If[! TrueQ[codeS1], Print["  S1: STOP -- the code of F or of the COPY is not the anchored code (F0 (c))."]; endRun["S1"]];
codeAssoc = Association[Map[#[[1, 2]] -> #[[1, 1]] &, codeParsed]];   (* relative path -> the anchored sha256 (round 2, M3) *)
relFiles[dir_] := Sort[Map[StringDrop[slashes[#], StringLength[slashes[dir]] + 1] &, Select[FileNames["*", dir, Infinity], ! DirectoryQ[#] &]]];
resF = relFiles[fF["results"]]; resC = relFiles[fC["results"]];
sameRes = Table[r -> (sha[fF["results/" <> r]] === sha[fC["results/" <> r]]), {r, resF}];
chk["S1: F/results holds 53 files; the COPY's results/ the same names; every one but jobs/assembly.m (regenerated by step 3) is byte-identical to F's (sha256)",
  Length[resF] == 53 && resC === resF && AllTrue[DeleteCases[sameRes, "jobs/assembly.m" -> _], TrueQ[Last[#]] &],
  ToString[Length[resF]] <> " files; differing: " <> ToString[Select[sameRes, ! TrueQ[Last[#]] &][[All, 1]]]];
info["results/jobs of F: ", Length[Select[FileNames["*", fF["results/jobs"]], DirectoryQ]], " task directories, files ", ToString[Select[FileNames["*", fF["results/jobs"]], ! DirectoryQ[#] &] // Map[FileNameTake]]];
(* the e8s2 reader: its EXACT lines 166-172 of the pinned vtrack-assemble.wls (sha256 checked in S0), evaluated as they stand *)
asmLines = linesOf[fF["work/route2e8/cert8/tracker/vtrack-assemble.wls"]];
rdr = If[Length[asmLines] >= 172, asmLines[[166 ;; 172]], {}];
rdrOK = Length[rdr] == 7 && StringStartsQ[rdr[[1]], "safeAllowed = {\"HoldComplete\", "] && StringStartsQ[rdr[[2]], "safeFull = Map[\"System`\" <> # &, safeAllowed]; safeCodes = "] &&
   StringStartsQ[rdr[[3]], "safeParse[s0_] := Module[{s = s0, h}, "] && StringStartsQ[rdr[[7]], "safeGet[f_] := Module[{b = Quiet[Check[BinaryReadList[f, \"Byte\"], $Failed]]}, "] &&
   Count[asmLines, l_ /; StringStartsQ[l, "safeParse[s0_] := "]] == 1 && Count[asmLines, l_ /; StringStartsQ[l, "safeGet[f_] := "]] == 1;
chk["S1: lines 166-172 of the pinned vtrack-assemble.wls are the e8s2 reader (safeAllowed, safeFull/safeCodes, safeParse on lines 168-171, safeGet; each defined once in the file)", rdrOK];
If[! TrueQ[rdrOK], Print["  S1: STOP -- the reader lines are not the e8s2 reader; nothing is read (F0 (c))."]; endRun["S1"]];
If[rdrOK, ToExpression[StringRiffle[rdr, "\n"]]];
rdrDef = chk["S1: the reader lines evaluated: safeParse and safeGet are defined, safeAllowed has the 18 names of the pinned file", DownValues[safeParse] =!= {} && DownValues[safeGet] =!= {} && Length[safeAllowed] == 18];
If[! TrueQ[rdrDef], Print["  S1: STOP -- the reader is not defined; nothing is read (F0 (c))."]; endRun["S1"]];
ctrl["S1: the loaded reader refuses a data text holding the Global symbol qQ (only System` data heads and atoms pass)", safeParse["<|\"R\" -> 2 qQ^210|>"] === $Failed];
ctrl["S1: the loaded reader refuses a data text holding one non-ASCII byte (0xB5)", safeParse[FromCharacterCode[Join[ToCharacterCode["<|\"a\" -> 1"], {181}, ToCharacterCode["|>"]]]] === $Failed];

(* ====================================================================== S2 ====================================================================== *)
section["S2  THE START THEORY RERUN (e8-start-theory.wls of the COPY on COPY/results/start.m) AGAINST F/results/start-theory.m"];
(* round 2 (M1): two values are the same only if they are SameQ AND have the same exact text ToString[value, InputForm] (SameQ alone identifies
   approximate Reals within its tolerance, e.g. the `12. feet of assembly.m; their InputForm text is exact, digit for digit) *)
diffPaths[a_, b_, path_] := Which[a === b && ifm[a] === ifm[b], {},
   AssociationQ[a] && AssociationQ[b], If[Keys[a] =!= Keys[b], {{path, "keys"}}, Join @@ Table[diffPaths[a[k], b[k], Append[path, k]], {k, Keys[a]}]],
   ListQ[a] && ListQ[b], If[Length[a] =!= Length[b], {{path, "length"}}, Join @@ Table[diffPaths[a[[i]], b[[i]], Append[path, i]], {i, Length[a]}]],
   True, {{path, "value"}}];
(* THE predicate of the key-by-key checks (S2, S3); the comparator's controls call the same predicate.  Round 2 (M1): SameQ AND InputForm text *)
sameKey[a_, b_, k_] := With[{x = Lookup[a, k, Missing["absent"]], y = Lookup[b, k, Missing["absent in F"]]}, x === y && ifm[x] === ifm[y]];
(* byte level, independent of the reader: every line end of a file CR LF (Put on Windows) and no other CR; the SHA-256 of the text with CR LF
   read as LF (calibrated below on F's own LF file: it must give the file's own hash); a Put text split around one key *)
crlfOnly[f_] := Module[{b = BinaryReadList[f, "Byte"]}, Count[b, 10] > 0 && Count[b, 13] == Count[b, 10] && Count[Partition[b, 2, 1], {13, 10}] == Count[b, 10]];
lfSha[f_] := IntegerString[Hash[ByteArray[ToCharacterCode[textOf[f]]], "SHA256"], 16, 64];
aroundKey[t_String, key_, next_] := Module[{a = "\"" <> key <> "\" -> ", b = "\"" <> next <> "\" -> "},
   If[StringCount[t, a] == 1 && StringCount[t, b] == 1, {StringTake[t, StringPosition[t, a][[1, 1]] - 1], StringDrop[t, StringPosition[t, b][[1, 1]] - 1]}, {$Failed, $Failed}]];
thF = safeGet[fF["results/start-theory.m"]]; thR = safeGet[fC["rerun/start-theory.m"]];
keysTh = {"x0plus", "x0minus", "slopesExact", "slopeBalls", "stabiliser", "checks", "ok", "labelsOK", "start", "startSha", "manifest", "version"};
ignoreTh = {"start"};
chk["S2: F's start-theory.m and the rerun output are read as Associations by the e8s2 reader, with the same 12 keys in the same order", AssociationQ[thF] && AssociationQ[thR] && Keys[thF] === keysTh && Keys[thR] === keysTh,
  If[AssociationQ[thR], ToString[Keys[thR]], "not read"]];
If[! (AssociationQ[thF] && AssociationQ[thR]), thF = <||>; thR = <|"x" -> 1|>];
Do[chk["S2: key " <> k <> ": the rerun value is IDENTICAL to F's (SameQ and the exact InputForm text)", sameKey[thR, thF, k],
   ToString[Length[diffPaths[Lookup[thR, k, Missing[]], Lookup[thF, k, None], {k}]]] <> " differing leaves"], {k, DeleteCases[keysTh, Alternatives @@ ignoreTh]}];
thDiff = diffPaths[thR, thF, {}];
chk["S2: with NO field ignored, the differing paths (SameQ and InputForm text) are exactly {start} (the documented machine field: e8-start-theory.wls:345 writes \"start\" -> opt[\"START\"], the command-line path; its file is bound by startSha)",
  thDiff === {{{"start"}, "value"}} && ! sameKey[thR, thF, "start"], ifm[thDiff]];
chk["S2 [M1-1]: the whole rerun record without the ignored key start has the same InputForm text as F's (exact, Reals included)",
  ifm[KeyDrop[thR, ignoreTh]] === ifm[KeyDrop[thF, ignoreTh]] && KeyDrop[thR, ignoreTh] =!= <||>, ToString[StringLength[ifm[KeyDrop[thR, ignoreTh]]]] <> " characters"];
chk["S2: the ignored field: F's start is the Stanage path ending /e8-track-survey/results/start.m, the rerun's is O2/" <> cRel <> "/results/start.m (the driver's argument)",
  StringQ[thF["start"]] && StringEndsQ[thF["start"], "/e8-track-survey/results/start.m"] && thR["start"] === fC["results/start.m"]];
chk["S2: the rerun's own record: checks {81, 0}, ok True, labelsOK True, startSha = the pinned start.m e3342697..., version tracker-v3-e8, stabiliser {32, 16}",
  thR["checks"] === {81, 0} && thR["ok"] === True && thR["labelsOK"] === True && thR["startSha"] === pinFixed[[2, 4]] && thR["version"] === "tracker-v3-e8" && thR["stabiliser"] === {32, 16}];
(* round 2 (M3): every value of the theory output's manifest against the file of the COPY and its CODE-SHA256SUMS.txt entry; key -> file as the
   anchored e8-start-theory.wls:83-87 defines them ($dir = the tracker folder; TCProj = the COPY, TCWork = COPY/work) *)
trk = "work/route2e8/cert8/tracker/";
thMap = <|"e8-start-theory.wls" -> trk <> "e8-start-theory.wls", "vt-arith.wl" -> trk <> "vt-arith.wl", "groupData" -> trk <> "data/e8-group-data.m",
   "orbits" -> "scripts/data/e8/e8-orbits.m", "exactCoef" -> "work/route2e8/cert8/data/e8-coef.m", "defdata" -> trk <> "data/e8-defdata.m",
   "weights" -> "work/route2e8/coef/e8weights.wl", "groupDataScripts" -> "scripts/data/e8/e8-group-data.m"|>;
(* THE predicate of M3 (its controls call it too): the keys of a recorded manifest whose value is not the sha256 of the mapped file of the COPY or
   not its CODE-SHA256SUMS.txt entry ({} = all bound) *)
manBad[rec_, map_] := Which[! AssociationQ[rec], {"not an Association"}, Keys[rec] =!= Keys[map], {"keys " <> ifm[Keys[rec]]},
   True, Select[Keys[map], ! (StringQ[rec[#]] && rec[#] === sha[fC[map[#]]] && rec[#] === Lookup[codeAssoc, map[#], "no CODE-SHA256SUMS entry"]) &]];
mbThR = manBad[Lookup[thR, "manifest", None], thMap]; mbThF = manBad[Lookup[thF, "manifest", None], thMap];
chk["S2 [M3-1]: every value of the theory output's manifest (8 keys, e8-start-theory.wls:83-87) equals the sha256 of the corresponding file in the COPY and its CODE-SHA256SUMS.txt entry (the rerun output and F's start-theory.m)",
  mbThR === {} && mbThF === {}, "rerun " <> ifm[mbThR] <> ", F " <> ifm[mbThF]];
Module[{m = Lookup[thR, "manifest", <||>]}, If[AssociationQ[m] && KeyExistsQ[m, "defdata"], m["defdata"] = flipHex[m["defdata"]]];
  ctrl["S2 [M3-C1]: the M3 predicate refuses the rerun theory manifest with the recorded hash of defdata altered in one hex digit (flagged at defdata only)", manBad[m, thMap] === {"defdata"}, ifm[manBad[m, thMap]]]];
ctrl["S2 [M3-C2]: the M3 predicate refuses the rerun theory manifest checked with the key orbits mapped to a wrong file (scripts/data/e8/e8-group-data.m): the hash is taken from the mapped file",
  manBad[Lookup[thR, "manifest", None], ReplacePart[thMap, Key["orbits"] -> "scripts/data/e8/e8-group-data.m"]] === {"orbits"},
  ifm[manBad[Lookup[thR, "manifest", None], ReplacePart[thMap, Key["orbits"] -> "scripts/data/e8/e8-group-data.m"]]]];
(* THE byte-level predicate of S2 (its control below calls it too) *)
bytesThOK[f_] := Module[{p = aroundKey[textOf[f], "start", "startSha"], q = aroundKey[textOf[fF["results/start-theory.m"]], "start", "startSha"]},
   crlfOnly[f] && FreeQ[BinaryReadList[fF["results/start-theory.m"], "Byte"], 13] && FreeQ[p, $Failed] && p === q];
Module[{pR2 = aroundKey[textOf[fC["rerun/start-theory.m"]], "start", "startSha"]},
  chk["S2 bytes (independent of the reader): the rerun output has CR LF line ends (Put on Windows) and, read with LF, is byte-identical to F's LF file before the key \"start\" and from the key \"startSha\" on (only the bytes of the start field differ)",
   bytesThOK[fC["rerun/start-theory.m"]],
   "prefix " <> ToString[StringLength[pR2[[1]]]] <> " and suffix " <> ToString[StringLength[pR2[[2]]]] <> " characters"]];
info["slope balls: bit-identical (SameQ and InputForm text) on 13.0 here and 13.2.1 on Stanage: ", sameKey[thR, thF, "slopeBalls"], ";  the rerun file is byte-identical to F's as it stands: ",
  sha[fC["rerun/start-theory.m"]] === pinFixed[[3, 4]], " (not expected: CR LF line ends, and the start path)"];
lgR = linesOf[fL["theory-rerun.log"]]; lgF = linesOf[fF["logs/start-theory.log"]];
pF = Select[lgF, StringStartsQ[#, "PASS  "] &]; cF = Select[lgF, StringStartsQ[#, "PASS  CONTROL (must be False): "] &];
normTh[l_] := StringReplace[l, "of every label (" ~~ Shortest[__] ~~ ") contains" -> "of every label (<START>) contains"];
(* the three log predicates of round 1, as functions of the log's lines (unchanged; the M2 control applies them to F's own log) *)
thSumOK[ls_] := AnyTrue[ls, StringStartsQ[#, "checks passed 81, failed 0;"] &] && Select[ls, StringStartsQ[#, "FAIL"] &] === {} && msgLines[ls] === {};
thCtlOf[ls_] := Select[ls, StringStartsQ[#, "PASS  CONTROL (must be False): "] &]; thPassOf[ls_] := Select[ls, StringStartsQ[#, "PASS  "] &];
thCtlOK[ls_] := Length[thCtlOf[ls]] == 26 && thCtlOf[ls] === cF;
thPassOK[ls_] := Length[thPassOf[ls]] == 81 && Map[normTh, thPassOf[ls]] === Map[normTh, pF];
pR = thPassOf[lgR]; cR = thCtlOf[lgR];
chk["S2 log: the rerun log reads checks passed 81, failed 0, has no FAIL line and no kernel message line", thSumOK[lgR],
  SelectFirst[lgR, StringStartsQ[#, "checks passed"] &, "no summary line"]];
chk["S2 log: its 26 built-in controls are refused (PASS  CONTROL (must be False)), the same 26 lines in the same order as F/logs/start-theory.log", thCtlOK[lgR],
  ToString[Length[cR]] <> " rerun, " <> ToString[Length[cF]] <> " F"];
chk["S2 log: its 81 PASS lines equal F's, in order (the START path of the LABELS line normalised)", thPassOK[lgR],
  ToString[Length[pR]] <> " rerun, " <> ToString[Length[pF]] <> " F"];
(* round 2 (M2): THE provenance predicates (their controls apply them to F's own Stanage logs) *)
copyStart = fC["results/start.m"]; copyOut = fC["rerun/start-theory.m"]; copyTheory = fC["results/start-theory.m"];
noStanage[ls_] := NoneTrue[ls, StringContainsQ[#, "/users/"] || StringContainsQ[#, "/mnt/"] &];   (* Stanage: /users/<user>/..., /mnt/parscratch; case-sensitive (the desktop's is C:/Users/) *)
thHeader = "[tc-launch] running e8-start-theory.wls with args {START=" <> copyStart <> ", out=" <> copyOut <> "} under a hard limit of 540 s";
failedParts[a_] := Keys[Select[a, ! TrueQ[#] &]];   (* the named parts of a predicate that fail (the controls print them) *)
provThParts[ls_] := <|"first line = the desktop tc-launch header on the COPY" -> (Length[ls] > 0 && ls[[1]] === thHeader),
   "one LABELS line naming the COPY's start.m" -> (Count[ls, l_String /; StringStartsQ[l, "PASS  LABELS: "] && StringContainsQ[l, "(" <> copyStart <> ")"]] == 1),
   "no Stanage path" -> noStanage[ls]|>;
provTh[ls_] := AllTrue[Values[provThParts[ls]], TrueQ];
chk["S2 [M2-1]: provenance: the rerun theory log was run on the COPY by the desktop runner (its first line is the tc-launch header with START=COPY/results/start.m, out=COPY/rerun/start-theory.m, limit 540 s; the LABELS line names the COPY's start.m; no Stanage path /users/ or /mnt/)",
  provTh[lgR], StringTake[If[Length[lgR] > 0, lgR[[1]], "empty log"], UpTo[120]]];
Print["  the 26 built-in controls of the theory rerun, each refused (as logged):"]; Do[Print["    ", StringDrop[c, 6]], {c, cR}];
info["theory rerun time: ", SelectFirst[lgR, StringStartsQ[#, "checks passed"] &, "?"], "  (Stanage: ", SelectFirst[lgF, StringStartsQ[#, "checks passed"] &, "?"], ")"];
ctrl["S2 [M2-C1]: F's own Stanage logs/start-theory.log presented as the rerun log (the manifest regenerated, so its hash checks pass) is refused: it passes the three round-1 log checks (summary, 26 controls, 81 PASS lines) and the provenance check [M2-1] refuses it",
  thSumOK[lgF] && thCtlOK[lgF] && thPassOK[lgF] && ! provTh[lgF], "round-1 log checks on F's log: " <> ifm[{thSumOK[lgF], thCtlOK[lgF], thPassOK[lgF]}] <> "; provenance " <> ifm[provTh[lgF]] <>
   ", failing: " <> ifm[failedParts[provThParts[lgF]]]];
(* controls of the comparator: a changed value must be refused by the key-by-key predicate and flagged at its key *)
Module[{t = thR}, t["slopesExact"] = Replace[t["slopesExact"], ("5" -> p_) :> ("5" -> p + 1), {1}];
  ctrl["S2: the comparator refuses the rerun theory with the exact slope of label 5 changed by +1 (sameKey False at slopesExact; flagged there)",
   ! sameKey[t, thF, "slopesExact"] && MemberQ[diffPaths[t, thF, {}][[All, 1, 1]], "slopesExact"]]];
Module[{t = thR}, t["slopeBalls"] = Replace[t["slopeBalls"], ("1" -> {c_, r_}) :> ("1" -> {c, r + 2^-1000}), {1}];
  ctrl["S2: the comparator refuses the rerun theory with the slope-ball radius of label 1 changed by 2^-1000 (sameKey False at slopeBalls; exact comparison, no tolerance)",
   ! sameKey[t, thF, "slopeBalls"] && MemberQ[diffPaths[t, thF, {}][[All, 1, 1]], "slopeBalls"]]];
ctrl["S2: the byte-level predicate refuses the copy of the rerun output with one blank turned into a backslash (screen-ctl/start-theory-bs.m; CR LF kept, the change lies after the key startSha)",
  ! bytesThOK[fp["O2", "b-s212/screen-ctl/start-theory-bs.m"]] && crlfOnly[fp["O2", "b-s212/screen-ctl/start-theory-bs.m"]]];

(* ====================================================================== S3 ====================================================================== *)
section["S3  THE ASSEMBLY RERUN (vtrack-assemble.wls of the COPY, as F/asm.sbatch) AGAINST F/results/jobs/assembly.m"];
(* THE predicate of an assembler run, used for the rerun (S3) and for the tampered runs (S4): its log and its assembly.m (read by the reader) *)
logVerdict[logF_, asmF_] := Module[{ls = linesOf[logF], a = safeGet[asmF]},
   <|"last" -> StringTrim[lastNonEmpty[ls]], "fails" -> Select[ls, StringStartsQ[#, "FAIL"] &], "summary" -> SelectFirst[ls, StringStartsQ[#, "summary:"] &, "none"],
    "certified" -> If[AssociationQ[a], a["certified"], "assembly.m not read"], "asm" -> a, "msgs" -> msgLines[ls], "lines" -> ls|>];
asF = safeGet[fF["results/jobs/assembly.m"]]; asR = safeGet[fC["results/jobs/assembly.m"]];
keysAs = {"certified", "checks", "controls", "manifest", "range", "pieces", "sameArg", "strings", "bendsAt", "link", "theory", "farSwitch", "inputs", "synthetic", "testOnly", "partial", "version"};
chk["S3: F's assembly.m and the regenerated one are read as Associations by the e8s2 reader, with the same 17 keys in the same order", AssociationQ[asF] && AssociationQ[asR] && Keys[asF] === keysAs && Keys[asR] === keysAs,
  If[AssociationQ[asR], ToString[Keys[asR]], "not read"]];
If[! (AssociationQ[asF] && AssociationQ[asR]), asF = <||>; asR = <|"x" -> 1|>];
Do[chk["S3: key " <> k <> ": the regenerated value is IDENTICAL to F's (SameQ and the exact InputForm text; Reals digit for digit)", sameKey[asR, asF, k],
   ToString[Length[diffPaths[Lookup[asR, k, Missing[]], Lookup[asF, k, None], {k}]]] <> " differing leaves"], {k, keysAs}];
asDiff = diffPaths[asR, asF, {}];
chk["S3: with NO field ignored, the regenerated assembly.m equals F's (SameQ and InputForm text; assembly.m holds no time or machine field: vtrack-assemble.wls:602-607)", asDiff === {}, ifm[Take[asDiff, UpTo[5]]]];
chk["S3 [M1-2]: the whole regenerated assembly.m has the same InputForm text as F's (exact, the 176 feet Reals included)", ifm[asR] === ifm[asF] && asR =!= <||>,
  ToString[StringLength[ifm[asR]]] <> " characters"];
rPosAs = Position[asF, _Real];
chk["S3 [M1-3]: where the approximate numbers are: start-theory.m (F's and the rerun) holds no Real; F's assembly.m holds 176 Reals, all under strings, each in a feet field, and the regenerated one has them at the same positions (so the InputForm text is what makes the key checks exact)",
  Position[thF, _Real] === {} && Position[thR, _Real] === {} && Length[rPosAs] == 176 && Union[rPosAs[[All, 1]]] === {Key["strings"]} && AllTrue[rPosAs, MemberQ[#, Key["feet"]] &] &&
   Position[asR, _Real] === rPosAs, ToString[Length[rPosAs]] <> " Reals"];
jobShaF = Table[{StringDrop[r, 5], sha[fF["results/" <> r]]}, {r, Select[resF, StringMatchQ[#, "jobs/" ~~ __ ~~ "/result.m"] &]}];
chk["S3: the regenerated record: certified True, checks {180, 0}, controls {54, 54}, range {0, 6}, partial/synthetic/testOnly False, link None, version tracker-v3-e8; inputs: start = e3342697..., theory = 1324c1e8..., jobs = the 24 result.m of F by name and sha256",
  asR["certified"] === True && asR["checks"] === {180, 0} && asR["controls"] === {54, 54} && asR["range"] === {0, 6} && asR["partial"] === False && asR["synthetic"] === False &&
   asR["testOnly"] === False && asR["link"] === None && asR["version"] === "tracker-v3-e8" && asR["inputs"]["start"] === pinFixed[[2, 4]] && asR["inputs"]["theory"] === pinFixed[[3, 4]] &&
   Length[jobShaF] == 24 && asR["inputs"]["jobs"] === jobShaF];
(* round 2 (M3): assembly.m's manifest (key -> file as vtrack-assemble.wls:149-152 and 192-196 define them, $dir = the tracker folder, DEF = args[[1]]
   = e8-def.wl) and its input-hash record against the files of the COPY *)
asMap = <|"vt-arith.wl" -> trk <> "vt-arith.wl", "vt-core.wl" -> trk <> "vt-core.wl", "vt-events.wl" -> trk <> "vt-events.wl", "vt-wall.wl" -> trk <> "vt-wall.wl",
   "DEF" -> trk <> "e8-def.wl", "vtrack-job.wls" -> trk <> "vtrack-job.wls", "vtrack-start.wls" -> trk <> "vtrack-start.wls", "e8-start-theory.wls" -> trk <> "e8-start-theory.wls",
   "coef" -> trk <> "data/e8-coef.m", "groupData" -> trk <> "data/e8-group-data.m", "trackEvents" -> trk <> "data/e8-defdata.m", "defdata" -> trk <> "data/e8-defdata.m",
   "vtrack-assemble.wls" -> trk <> "vtrack-assemble.wls", "vt-events-e8.wl" -> trk <> "vt-events-e8.wl"|>;
mbAsR = manBad[Lookup[asR, "manifest", None], asMap]; mbAsF = manBad[Lookup[asF, "manifest", None], asMap];
chk["S3 [M3-2]: every value of assembly.m's manifest (14 keys, vtrack-assemble.wls:149-152, 192-196) equals the sha256 of the corresponding file in the COPY and its CODE-SHA256SUMS.txt entry (the regenerated assembly.m and F's)",
  mbAsR === {} && mbAsF === {}, "regenerated " <> ifm[mbAsR] <> ", F " <> ifm[mbAsF]];
jobNamesC = Map[StringDrop[#, 5] &, Select[resC, StringMatchQ[#, "jobs/" ~~ __ ~~ "/result.m"] &]];
(* THE predicate of the input-hash record (its control calls it too): the entries whose hash is not the sha256 of the file in the COPY (and of F's
   file in place, and the S0 pin for start and theory) ({} = all bound) *)
inBad[rec_] := Module[{bad = {}},
   If[! AssociationQ[rec] || Keys[rec] =!= {"start", "theory", "jobs"}, Return[{"keys"}, Module]];
   If[! (rec["start"] === sha[fC["results/start.m"]] && rec["start"] === pinFixed[[2, 4]]), AppendTo[bad, "start"]];
   If[! (rec["theory"] === sha[fC["results/start-theory.m"]] && rec["theory"] === pinFixed[[3, 4]]), AppendTo[bad, "theory"]];
   If[! (ListQ[rec["jobs"]] && Length[jobNamesC] == 24 && AllTrue[rec["jobs"], MatchQ[#, {_String, _String}] &] && rec["jobs"][[All, 1]] === jobNamesC), AppendTo[bad, "jobs: names"],
    Do[If[! (j[[2]] === sha[fC["results/jobs/" <> j[[1]]]] && j[[2]] === sha[fF["results/jobs/" <> j[[1]]]]), AppendTo[bad, "jobs/" <> j[[1]]]], {j, rec["jobs"]}]];
   bad];
ibR = inBad[Lookup[asR, "inputs", None]]; ibF = inBad[Lookup[asF, "inputs", None]];
chk["S3 [M3-3]: every input hash recorded in assembly.m (inputs: start, theory, the 24 jobs) equals the sha256 of the file in the COPY (and of F's file in place; start and theory = the S0 pins), and the startSha of both theory records is the sha256 of COPY/results/start.m (the regenerated assembly.m and F's)",
  ibR === {} && ibF === {} && Lookup[Lookup[asR, "theory", <||>], "startSha", None] === sha[fC["results/start.m"]] && Lookup[thR, "startSha", None] === sha[fC["results/start.m"]],
  "regenerated " <> ifm[ibR] <> ", F " <> ifm[ibF]];
Module[{m = Lookup[asR, "manifest", <||>]}, If[AssociationQ[m] && KeyExistsQ[m, "vt-core.wl"], m["vt-core.wl"] = flipHex[m["vt-core.wl"]]];
  ctrl["S3 [M3-C3]: the M3 predicate refuses the regenerated assembly manifest with the recorded hash of vt-core.wl altered in one hex digit (flagged at vt-core.wl only)", manBad[m, asMap] === {"vt-core.wl"}, ifm[manBad[m, asMap]]]];
Module[{r = Lookup[asR, "inputs", <||>], j}, If[AssociationQ[r] && ListQ[r["jobs"]] && Length[r["jobs"]] >= 12, j = r["jobs"]; j[[12, 2]] = flipHex[j[[12, 2]]]; r["jobs"] = j];
  ctrl["S3 [M3-C4]: the input-hash predicate refuses the regenerated inputs record with the recorded hash of fx-05/result.m altered in one hex digit (flagged at jobs/fx-05/result.m only)", inBad[r] === {"jobs/fx-05/result.m"}, ifm[inBad[r]]]];
(* THE byte-level predicate of S3 (its control in S4 calls it too) *)
bytesAsOK[f_] := crlfOnly[f] && lfSha[fF["results/jobs/assembly.m"]] === pinFixed[[4, 4]] && lfSha[f] === pinFixed[[4, 4]];
chk["S3 bytes (independent of the reader): the regenerated assembly.m has CR LF line ends (Put on Windows) and, read with LF, has the sha256 8451084f... of F's assembly.m, i.e. it is byte-identical up to the line ends (the LF hash calibrated on F's own LF file)",
  bytesAsOK[fC["results/jobs/assembly.m"]],
  lfSha[fC["results/jobs/assembly.m"]]];
(* round 2 (M1): the feet control file, one feet Real changed in its LAST printed digit (tamper.pl ft); bytes: exactly one digit, just before its precision mark *)
ftF = fp["O2", "b-s212/feet-ctl/assembly-feet.m"];
byteDiff[a_, b_] := Module[{x = BinaryReadList[a, "Byte"], y = BinaryReadList[b, "Byte"], d},
   If[Length[x] =!= Length[y], {"length", Length[x], Length[y]}, d = Flatten[Position[x - y, v_ /; v != 0, {1}, Heads -> False]]; Table[{p - 1, x[[p]], y[[p]]}, {p, d}]]];
ftDiff = byteDiff[fC["results/jobs/assembly.m"], ftF];
ftCtx = If[MatchQ[ftDiff, {{_Integer, _, _}}], Module[{b = BinaryReadList[ftF, "Byte"], p = ftDiff[[1, 1]] + 1}, FromCharacterCode[b[[Max[1, p - 60] ;; Min[Length[b], p + 5]]]]], ""];
chk["S3 [M1-4]: the feet control file is the regenerated assembly.m with EXACTLY ONE byte changed, an ASCII digit d -> d + 1 mod 10 that is the last printed digit of the first feet Real (followed by its precision mark `12.); CR LF kept",
  MatchQ[ftDiff, {{_Integer, a_ /; 48 <= a <= 57, b_ /; 48 <= b <= 57}}] && Mod[ftDiff[[1, 3]] - ftDiff[[1, 2]], 10] == 1 && StringEndsQ[ftCtx, "`12.,"] &&
   StringContainsQ[ftCtx, "\"feet\" -> {{"] && crlfOnly[ftF], ifm[ftDiff]];
asFt = safeGet[ftF]; ftPaths = If[AssociationQ[asFt], diffPaths[asFt, asF, {}], {{{"unread"}, "value"}}];
info["the feet control read by the reader: SameQ alone sees the change: ", If[AssociationQ[asFt], ! SameQ[asFt["strings"], asF["strings"]], "unread"],
  " (False = SameQ is blind to it);  the differing paths (SameQ and InputForm text): ", ifm[ftPaths]];
ctrl["S3 [M1-C1]: the KEY comparison itself (sameKey: SameQ and InputForm text) refuses the feet control at the key strings, and exactly one path differs, a feet Real (strings/.../feet/...)",
  AssociationQ[asFt] && ! sameKey[asFt, asF, "strings"] && AllTrue[DeleteCases[keysAs, "strings"], sameKey[asFt, asF, #] &] && Length[ftPaths] == 1 &&
   First[ftPaths[[1, 1]]] === "strings" && MemberQ[ftPaths[[1, 1]], "feet"] && ftPaths[[1, 2]] === "value", ifm[ftPaths]];
ctrl["S3 [M1-C2]: the byte-level predicate of S3 also refuses the feet control (CR LF kept)", ! bytesAsOK[ftF] && crlfOnly[ftF], "LF sha256 " <> lfSha[ftF]];
vR = logVerdict[fL["assemble-rerun.log"], fC["results/jobs/assembly.m"]]; laF = linesOf[fF["logs/assemble.log"]];
qF = Select[laF, StringStartsQ[#, "PASS  "] &]; kF = Select[laF, StringStartsQ[#, "PASS  CONTROL refused: "] &];
(* the three log predicates of round 1, as functions (unchanged; the M2 control applies them to F's own log) *)
asSumOK[v_] := StringStartsQ[v["summary"], "summary: checks passed 180, failed 0; controls refused 54 of 54;"] && v["last"] === "CERTIFIED: (0, 6] (partial assembly: False)" &&
   v["fails"] === {} && v["msgs"] === {} && v["certified"] === True;
asCtlOf[ls_] := Select[ls, StringStartsQ[#, "PASS  CONTROL refused: "] &]; asPassOf[ls_] := Select[ls, StringStartsQ[#, "PASS  "] &];
asCtlOK[ls_] := Length[asCtlOf[ls]] == 54 && asCtlOf[ls] === kF; asPassOK[ls_] := Length[asPassOf[ls]] == 234 && asPassOf[ls] === qF;
qR = asPassOf[vR["lines"]]; kR = asCtlOf[vR["lines"]];
chk["S3 log: summary: checks passed 180, failed 0; controls refused 54 of 54; last line CERTIFIED: (0, 6] (partial assembly: False); no FAIL line; no kernel message line",
  asSumOK[vR], vR["summary"]];
chk["S3 log: its 54 built-in controls are refused (PASS  CONTROL refused), the same 54 lines in the same order as F/logs/assemble.log", asCtlOK[vR["lines"]],
  ToString[Length[kR]] <> " rerun, " <> ToString[Length[kF]] <> " F"];
chk["S3 log: its 234 PASS lines (180 checks + 54 controls) equal F's, in order", asPassOK[vR["lines"]], ToString[Length[qR]] <> " rerun, " <> ToString[Length[qF]] <> " F"];
(* round 2 (M2): THE provenance predicate of an assembler log (the rerun, the tampered runs; its control applies it to F's own log).  An assembler
   log holds ONE Stanage path that is data, not a path of the run: the check line "(a) start regime parameters" prints the "params" record of the
   certified start.m (vtrack-assemble.wls:236-237), whose "coef" is the coefficient path of the Stanage start run (vtrack-start.wls:205).  That
   line must be exactly F's line (it is one of the 234 PASS lines) and occur once; no other line may hold a Stanage path *)
asEcho = SelectFirst[laF, StringStartsQ[#, "PASS  (a) start regime parameters n = "] &, "none"];
noStanageAs[ls_] := StringContainsQ[asEcho, "/users/"] && Count[ls, asEcho] == 1 && noStanage[DeleteCases[ls, asEcho]];
provAsParts[ls_, jobsDir_] := <|"first line = the desktop tc-launch header on the COPY" ->
     (Length[ls] > 0 && ls[[1]] === "[tc-launch] running vtrack-assemble.wls with args {e8-def.wl, " <> copyStart <> ", " <> jobsDir <> ", T0=6, theory=" <> copyTheory <> "} under a hard limit of 540 s"),
   "no Stanage path but the params echo" -> noStanageAs[ls]|>;
provAs[ls_, jobsDir_] := AllTrue[Values[provAsParts[ls, jobsDir]], TrueQ];
chk["S3 [M2-2]: provenance: the assembly rerun log was run on the COPY by the desktop runner exactly as F/asm.sbatch (its first line is the tc-launch header with e8-def.wl, COPY/results/start.m, COPY/results/jobs, T0=6, theory=COPY/results/start-theory.m, limit 540 s; no Stanage path but the one echo of start.m's recorded params, equal to F's line)",
  provAs[vR["lines"], fC["results/jobs"]], StringTake[If[Length[vR["lines"]] > 0, vR["lines"][[1]], "empty log"], UpTo[120]]];
chk["S3 [M2-3]: provenance: each of the three tampered assembly logs was run on its own tampered jobs folder O2/b-s212/tamper-t1|t2|t3/jobs with the COPY's start.m and theory (tc-launch header, limit 540 s; no Stanage path but the params echo)",
  AllTrue[{"t1", "t2", "t3"}, provAs[linesOf[fL["assemble-tamper-" <> # <> ".log"]], fp["O2", "b-s212/tamper-" <> # <> "/jobs"]] &]];
Print["  the 54 built-in controls of the assembly rerun, each refused (as logged):"]; Do[Print["    ", StringDrop[c, 6]], {c, kR}];
info["assembly rerun: ", vR["summary"], "  (Stanage: ", SelectFirst[laF, StringStartsQ[#, "summary:"] &, "?"], ")"];
Module[{vF = logVerdict[fF["logs/assemble.log"], fF["results/jobs/assembly.m"]]},
  ctrl["S3 [M2-C2]: F's own Stanage logs/assemble.log presented as the rerun log (the manifest regenerated, so its hash checks pass) is refused: it passes the three round-1 log checks (summary/last line/certified, 54 controls, 234 PASS lines) and the provenance check [M2-2] refuses it",
   asSumOK[vF] && asCtlOK[laF] && asPassOK[laF] && ! provAs[laF, fC["results/jobs"]], "round-1 log checks on F's log: " <> ifm[{asSumOK[vF], asCtlOK[laF], asPassOK[laF]}] <> "; provenance " <> ifm[provAs[laF, fC["results/jobs"]]] <>
    ", failing: " <> ifm[failedParts[provAsParts[laF, fC["results/jobs"]]]]]];
Module[{t = asR, e}, e = t["sameArg"][[1]]; e["tlo"] = e["tlo"] + 2^-200; t["sameArg"] = ReplacePart[t["sameArg"], 1 -> e];
  ctrl["S3: the comparator refuses the regenerated assembly with the first same-argument enclosure's tlo changed by 2^-200 (sameKey False at sameArg; flagged at sameArg/1/tlo)",
   ! sameKey[t, asF, "sameArg"] && MemberQ[diffPaths[t, asF, {}][[All, 1]], {"sameArg", 1, "tlo"}]]];
Module[{t = asR, inp, j3}, inp = t["inputs"]; j3 = inp["jobs"][[3]];
  j3[[2]] = StringReplacePart[j3[[2]], If[StringTake[j3[[2]], 1] === "0", "1", "0"], {1, 1}]; inp["jobs"] = ReplacePart[inp["jobs"], 3 -> j3]; t["inputs"] = inp;
  ctrl["S3: the comparator refuses the regenerated assembly with the recorded sha256 of one job file (ev-02) changed in one hex digit (sameKey False at inputs; flagged at inputs/jobs/3)",
   ! sameKey[t, asF, "inputs"] && MemberQ[diffPaths[t, asF, {}][[All, 1]], {"inputs", "jobs", 3, 2}]]];

(* ====================================================================== S4 ====================================================================== *)
section["S4  ONE ALTERED BYTE IN A COPIED RESULT FILE (tamper.pl; each tampered copy against F's original, bound by F's assembly.m)"];
recSha[name_] := SelectFirst[Lookup[asF, "inputs", <||>]["jobs"], First[#] === name &, {name, "none"}][[2]];
tamp = <|"t1" -> "ev-03/result.m", "t2" -> "fx-05/result.m", "t3" -> "fx-05/result.m"|>;
tFile[t_] := fp["O2", "b-s212/tamper-" <> t <> "/jobs/" <> tamp[t]];
tDiff = Association[Table[t -> byteDiff[fF["results/jobs/" <> tamp[t]], tFile[t]], {t, Keys[tamp]}]];
tamperTxt = linesOf[fL["s212-tamper.txt"]];
Print["  tamper.pl (as logged):"]; Do[Print["    ", l], {l, tamperTxt}];
chk["S4: F's originals ev-03/result.m and fx-05/result.m (read in place) have the sha256 recorded in F's assembly.m",
  sha[fF["results/jobs/ev-03/result.m"]] === recSha["ev-03/result.m"] && sha[fF["results/jobs/fx-05/result.m"]] === recSha["fx-05/result.m"]];
chk["S4 t1: the tampered copy of ev-03/result.m differs from F's in EXACTLY ONE byte, a digit turned into the non-ASCII byte 0xB5",
  MatchQ[tDiff["t1"], {{_Integer, d_ /; 48 <= d <= 57, 181}}], ifm[tDiff["t1"]]];
chk["S4 t2: the tampered copy of fx-05/result.m differs from F's in EXACTLY ONE byte, the tReached digit 3 -> 4 (ASCII; the file stays plain data and passes the reader)",
  MatchQ[tDiff["t2"], {{_Integer, 51, 52}}] && AssociationQ[safeGet[tFile["t2"]]] && safeGet[tFile["t2"]]["tReached"] === 4, ifm[tDiff["t2"]]];
chk["S4 t3: the tampered copy of fx-05/result.m differs from F's in EXACTLY ONE byte, an ASCII digit d -> d + 1 mod 10 (it stays plain data and passes the reader)",
  MatchQ[tDiff["t3"], {{_Integer, a_ /; 48 <= a <= 57, b_ /; 48 <= b <= 57}}] && Mod[tDiff["t3"][[1, 3]] - tDiff["t3"][[1, 2]], 10] == 1 && AssociationQ[safeGet[tFile["t3"]]], ifm[tDiff["t3"]]];
av = Association[Table[t -> logVerdict[fL["assemble-tamper-" <> t <> ".log"], fp["O2", "b-s212/tamper-" <> t <> "/jobs/assembly.m"]], {t, Keys[tamp]}]];   (* the predicate of S3 *)
Do[info["assembly of the tampered jobs ", t, ": ", av[t]["summary"], ";  last line ", av[t]["last"], ";  assembly.m certified -> ", av[t]["certified"], ";  ",
   Length[av[t]["fails"]], " FAIL line(s), first: ", If[av[t]["fails"] === {}, "-", StringTake[First[av[t]["fails"]], UpTo[150]]]], {t, Keys[tamp]}];
chk["S4: the three tampered assemblies ran to their end (summary line, assembly.m written and read by the reader) with no kernel message line",
  AllTrue[Keys[tamp], av[#]["summary"] =!= "none" && AssociationQ[av[#]["asm"]] && av[#]["msgs"] === {} &]];
ctrl["S4 t1: the e8s2 reader refuses the copy of ev-03/result.m with one non-ASCII byte", safeGet[tFile["t1"]] === $Failed];
ctrl["S4 t1: the assembler refuses the jobs with that file: FAIL (a) attack N3 (every job result file is plain data), NOT CERTIFIED, assembly.m certified -> False",
  av["t1"]["last"] === "NOT CERTIFIED" && av["t1"]["certified"] === False && AnyTrue[av["t1"]["fails"], StringStartsQ[#, "FAIL  (a) attack N3: every job result file is plain data"] &]];
ctrl["S4 t2: the assembler refuses the jobs with the tReached digit of fx-05 changed: FAIL (b) job [11/4, 3] (chain), NOT CERTIFIED, assembly.m certified -> False",
  av["t2"]["last"] === "NOT CERTIFIED" && av["t2"]["certified"] === False && AnyTrue[av["t2"]["fails"], StringStartsQ[#, "FAIL  (b) job [11/4, 3] fixed: the certified subintervals chain exactly"] &]];
t3Diff = If[AssociationQ[av["t3"]["asm"]], diffPaths[av["t3"]["asm"], asF, {}], {{{"unread"}, "value"}}];
ctrl["S4 t3: the comparator refuses the assembly.m regenerated from the jobs with one ball digit of fx-05 changed (sameKey False at inputs): its recorded input sha256 of fx-05/result.m (inputs/jobs/12) differs from F's",
  ! sameKey[av["t3"]["asm"], asF, "inputs"] && MemberQ[t3Diff[[All, 1]], {"inputs", "jobs", 12, 2}] && asF["inputs"]["jobs"][[12, 1]] === "fx-05/result.m", ifm[t3Diff]];
ctrl["S4 t3: the byte-level predicate of S3 refuses the assembly.m regenerated from the t3 jobs (CR LF, one recorded hash differs)",
  ! bytesAsOK[fp["O2", "b-s212/tamper-t3/jobs/assembly.m"]] && crlfOnly[fp["O2", "b-s212/tamper-t3/jobs/assembly.m"]]];
info["t3 (information, not a control): the assembler's own verdict on the jobs with one ball digit changed by about 1e-110 relative: ", av["t3"]["last"],
  ";  the differing paths of its assembly.m against F's: ", ifm[t3Diff], "  (the assembler is not a byte-integrity check: the recorded input hashes are)"];

(* ====================================================================== S5 ====================================================================== *)
section["S5  SCREEN (screen.pl, the perl text screen of the e8s2 reader) OVER EVERY FILE OF results/"];
scr[f_] := Module[{l = Select[linesOf[f], StringStartsQ[#, "screen: "] &]},
   If[Length[l] == 1, Flatten[StringCases[l[[1]], "screen: " ~~ a : DigitCharacter .. ~~ " files, " ~~ b : DigitCharacter .. ~~ " pass the text screen (1)-(2), " ~~ c : DigitCharacter .. ~~ " fail" ~~ r___ :>
       {ToExpression[a], ToExpression[b], ToExpression[c], r}], 1], {}]];
listOf[f_] := Map[StringReplace[#, StartOfString ~~ "./" -> ""] &, Select[linesOf[f], StringTrim[#] =!= "" &]];
sF = scr[fL["screen-F.txt"]]; sC = scr[fL["screen-copy.txt"]]; s1 = scr[fL["screen-ctl-t1.txt"]]; sB = scr[fL["screen-ctl-bs.txt"]]; s23 = scr[fL["screen-info-t23.txt"]];
chk["S5: screen.pl ran over EVERY file of F/results (the list = the 53 files of F/results, in place): 53 files, 53 pass, 0 fail",
  Sort[listOf[fL["screen-F.list"]]] === resF && MatchQ[sF, {53, 53, 0, _}], ifm[sF]];
chk["S5: screen.pl ran over every file of the COPY's results/ after the reruns (the regenerated assembly.m included) and the rerun theory output: 54 files, 54 pass, 0 fail",
  Sort[listOf[fL["screen-copy.list"]]] === Sort[Append[resC, "../rerun/start-theory.m"]] && MatchQ[sC, {54, 54, 0, _}], ifm[sC]];
bsDiff = byteDiff[fC["rerun/start-theory.m"], fp["O2", "b-s212/screen-ctl/start-theory-bs.m"]];
chk["S5: the backslash control file is the rerun theory output with EXACTLY ONE byte changed, a blank (0x20) turned into a backslash (0x5C)", MatchQ[bsDiff, {{_Integer, 32, 92}}], ifm[bsDiff]];
ctrl["S5: screen.pl refuses the t1 copy of ev-03/result.m (one non-ASCII byte): 1 file, 0 pass, 1 fail (nonascii 1)", MatchQ[s1, {1, 0, 1, " (nonascii 1)"}], ifm[s1]];
ctrl["S5: screen.pl refuses the rerun theory output with one blank turned into a backslash: 1 file, 0 pass, 1 fail (backslash 1)", MatchQ[sB, {1, 0, 1, " (backslash 1)"}], ifm[sB]];
info["screen.pl over the t2 and t3 copies (ASCII digit changes): ", ifm[s23], "  (the screen is a syntax screen of the reader, not an integrity check)"];
info["driver runs (s212-runs.txt): ", StringRiffle[Select[linesOf[fL["s212-runs.txt"]], StringTrim[#] =!= "" &], ";  "]];

(* ====================================================================== S6 ====================================================================== *)
section["S6  THE DRIVER (round 2, M2): logs/s212-run.log (bound by the manifest), s212-run.sh and tamper.pl (pinned in S0)"];
drvLines = linesOf[fL["s212-run.log"]]; copyDir = fp["O2", cRel];
(* THE predicate of the driver log (its controls call it too) *)
drvParts[ls_, cdir_] := <|
   "first line names this PROJ, O2 and COPY" -> (Length[ls] > 2 && StringStartsQ[ls[[1]], "s212-run.sh  "] && StringEndsQ[ls[[1]], ";  PROJ=" <> projRoot <> ";  O2=" <> o2Root <> ";  COPY=" <> cdir]),
   "F0 line" -> AnyTrue[ls, StringStartsQ[#, "F0: removed the stale files of an earlier run:"] && StringEndsQ[#, "; none is left"] &],
   "step 0 anchor" -> MemberQ[ls, "step 0: anchor of F = " <> pinFixed[[1, 4]] <> " (OK)"], "step 0 33 of 33 in F" -> MemberQ[ls, "step 0: sha256sum -c in F: 33 of 33 OK"],
   "step 0 SCREEN" -> MemberQ[ls, "step 0: screen.pl sha256 = " <> pinFixed[[11, 4]] <> " (OK)"],
   "step 1" -> AnyTrue[ls, StringStartsQ[#, "step 1: COPY made; diff -r F COPY empty; sha256sum -c in COPY: 33 of 33 OK; "] &],
   "driver checks 20 passed, 0 failed" -> MemberQ[ls, "driver checks: 20 passed, 0 failed"],
   "no STOP or FAIL line" -> NoneTrue[ls, StringStartsQ[#, "STOP"] || StringStartsQ[#, "  FAIL  "] &],
   "last line s212-run.sh: ALL CHECKS PASSED" -> (StringTrim[lastNonEmpty[ls]] === "s212-run.sh: ALL CHECKS PASSED")|>;
drvOK[ls_, cdir_] := AllTrue[Values[drvParts[ls, cdir]], TrueQ];
chk["S6 [M2-4]: the driver's log logs/s212-run.log names this PROJ, O2 and COPY = O2/" <> cRel <> ", records F0 (stale files removed), step 0 (the anchor, 33 of 33 in F, SCREEN) and step 1 (diff empty, 33 of 33 in the COPY) as OK, all 20 driver checks passed, no STOP or FAIL line, and its last line is s212-run.sh: ALL CHECKS PASSED",
  drvOK[drvLines, copyDir], StringTrim[lastNonEmpty[drvLines]] <> "; failing: " <> ifm[failedParts[drvParts[drvLines, copyDir]]]];
Module[{ls = If[Length[drvLines] > 2, Append[Most[drvLines], "s212-run.sh: SOME CHECKS FAILED"], {}]},
  ctrl["S6 [M2-C3]: the driver-log predicate refuses the driver log with its last line replaced by s212-run.sh: SOME CHECKS FAILED",
   ! drvOK[ls, copyDir] && Length[drvLines] > 2, "failing: " <> ifm[failedParts[drvParts[ls, copyDir]]]]];
ctrl["S6 [M2-C4]: the driver-log predicate refuses the driver log as the record of another copy (the reviewer's mirror O2/combined-s212/atk/o2m/" <> cRel <> ")",
  ! drvOK[drvLines, o2Root <> "/combined-s212/atk/o2m/" <> cRel] && Length[drvLines] > 2, "failing: " <> ifm[failedParts[drvParts[drvLines, o2Root <> "/combined-s212/atk/o2m/" <> cRel]]]];
info["the driver: s212-run.sh sha256 ", hashFixed[[13]], ";  tamper.pl sha256 ", hashFixed[[14]], ";  logs/s212-run.log sha256 ", sha[fL["s212-run.log"]], " (in the manifest)"];

(* ====================================================================== the results ====================================================================== *)
outData = <|"item" -> "s212 (S2.12 local half): the anchored start theory and assembly rerun in a copy of F on the desktop, compared key by key with F's results; SCREEN over results/",
   "round" -> "2 (O2/BRIEF-O2-R2.txt: M1 InputForm key comparison, M2 provenance and the driver bound, M3 recorded hashes against the copy, F0)",
   "F" -> <|"root" -> "PROJ", "path" -> fRel, "anchor" -> pinFixed[[1, 4]]|>, "copy" -> <|"root" -> "O2", "path" -> cRel|>,
   "mathematica" -> $Version,
   "keyPredicate" -> "SameQ and ToString[value, InputForm] (exact text; Reals digit for digit)",
   "theory" -> <|"output" -> <|"root" -> "O2", "path" -> cRel <> "/rerun/start-theory.m", "sha256" -> sha[fC["rerun/start-theory.m"]]|>,
     "keysCompared" -> DeleteCases[keysTh, Alternatives @@ ignoreTh], "identicalKeys" -> AllTrue[DeleteCases[keysTh, Alternatives @@ ignoreTh], sameKey[thR, thF, #] &],
     "ignored" -> {<|"key" -> "start", "why" -> "machine field: e8-start-theory.wls:345 writes \"start\" -> opt[\"START\"], the command-line path of the START file; the file is bound by startSha (compared)",
        "F" -> "the Stanage path .../e8-track-survey/results/start.m", "rerun" -> "O2:" <> cRel <> "/results/start.m"|>},
     "slopeBallsBitIdentical" -> sameKey[thR, thF, "slopeBalls"], "bytesIdenticalToF" -> (sha[fC["rerun/start-theory.m"]] === pinFixed[[3, 4]]),
     "lfBytesIdenticalOutsideStartField" -> bytesThOK[fC["rerun/start-theory.m"]],
     "manifestBoundToCopy" -> (mbThR === {} && mbThF === {}), "provenance" -> provTh[lgR],
     "logPASS" -> Length[pR], "builtInControlsRefused" -> Length[cR]|>,
   "assembly" -> <|"output" -> <|"root" -> "O2", "path" -> cRel <> "/results/jobs/assembly.m", "sha256" -> sha[fC["results/jobs/assembly.m"]]|>,
     "keysCompared" -> keysAs, "identicalKeys" -> AllTrue[keysAs, sameKey[asR, asF, #] &], "wholeTextIdentical" -> (ifm[asR] === ifm[asF]), "ignored" -> {},
     "bytesIdenticalToF" -> (sha[fC["results/jobs/assembly.m"]] === pinFixed[[4, 4]]), "lfBytesIdenticalToF" -> bytesAsOK[fC["results/jobs/assembly.m"]],
     "reals" -> Length[rPosAs], "manifestBoundToCopy" -> (mbAsR === {} && mbAsF === {}), "inputsBoundToCopy" -> (ibR === {} && ibF === {}),
     "provenance" -> provAs[vR["lines"], fC["results/jobs"]],
     "logPASS" -> Length[qR], "builtInControlsRefused" -> Length[kR]|>,
   "feetControl" -> <|"file" -> "O2:b-s212/feet-ctl/assembly-feet.m", "byte" -> ftDiff, "differingPaths" -> ftPaths,
     "sameQAloneSeesIt" -> If[AssociationQ[asFt], ! SameQ[asFt["strings"], asF["strings"]], "unread"]|>,
   "tampered" -> Association[Table[t -> <|"file" -> "O2:b-s212/tamper-" <> t <> "/jobs/" <> tamp[t], "byte" -> tDiff[t], "assemblerLast" -> av[t]["last"],
        "certified" -> av[t]["certified"]|>, {t, Keys[tamp]}]],
   "screen" -> <|"F" -> sF, "copy" -> sC, "ctlT1" -> s1, "ctlBackslash" -> sB, "infoT2T3" -> s23|>,
   "driver" -> <|"root" -> "TCWork", "path" -> "route2e8/o2/s212/s212-run.sh", "sha256" -> hashFixed[[13]]|>,
   "tamperTool" -> <|"root" -> "TCWork", "path" -> "route2e8/o2/s212/tamper.pl", "sha256" -> hashFixed[[14]]|>,
   "driverLog" -> <|"root" -> "TCWork", "path" -> logRel <> "/s212-run.log", "sha256" -> sha[fL["s212-run.log"]], "lastLine" -> StringTrim[lastNonEmpty[drvLines]]|>,
   "controls" -> ctlNames, "inputs" -> inputsRec[]|>;
endRun["complete"];
),
CheckAbort[endRun["ABORTED"], (Print["ABORTED (a second Abort inside endRun)"]; Print["SOME CHECKS FAILED"]; Exit[1])]],
budget,
(abortWhy = "the time budget of the body (tc-launch's limit minus 15 s) expired"; CheckAbort[endRun["ABORTED"], (Print["ABORTED (an Abort inside endRun)"]; Print["SOME CHECKS FAILED"]; Exit[1])])];
