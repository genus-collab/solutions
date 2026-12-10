(* ident-lib.wl -- agent w5-ident (E7 large radius, workflow 5, task D6), 8 Oct 2026.
   Shared definitions of ident-a.wls and ident-b.wls: the check framework, file hashes, the audit of final logs, and paths.
   Nothing here writes a file.  ASCII only. *)

$HistoryLength = 0;
idProj = Global`pkgVProj;
idE7D5 = (Global`pkgVSP <> "/e7lr5");
idRoute = idProj <> "/work/route2e7";

(* ---------------- checks (one PASS or FAIL line each; controls are refuted false claims) ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0id = AbsoluteTime[];
tmI[] := "   [" <> ToString[Round[AbsoluteTime[] - T0id, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmI[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed (controls included), ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0id, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------------- hashes ---------------- *)
idHash[f_String] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];

(* ---------------- audit of a final log ----------------
   A log PASSES the audit iff its last non-empty line is exactly "ALL CHECKS PASSED", no line starts with "FAIL" (a failed check or an
   undetected control prints a line beginning with FAIL), and the text does not contain "SOME CHECKS FAILED".  Lines that quote other logs
   are indented in every script of the chain, so they cannot start with FAIL. *)
idLogLines[f_String] := StringTrim[#, "\r"] & /@ StringSplit[Global`pkgImport[f, "Text"], "\n"];
idLogOK[f_String] := Module[{ls, ne},
   If[! Global`pkgFileExistsQ[f], Return[False, Module]];
   ls = idLogLines[f]; ne = Select[ls, StringTrim[#] =!= "" &];
   ne =!= {} && StringTrim[Last[ne]] === "ALL CHECKS PASSED" && ! AnyTrue[ls, StringStartsQ[#, "FAIL"] &] &&
    ! StringContainsQ[StringJoin[Riffle[ls, "\n"]], "SOME CHECKS FAILED"]];
(* the summary counts printed by a log (for the report): the line containing "passed" and "failed" nearest to the end *)
idLogSummary[f_String] := Module[{ls = idLogLines[f], c},
   c = Select[ls, StringContainsQ[#, "passed"] && StringContainsQ[#, "failed"] &];
   If[c === {}, "(no summary line)", StringTrim[Last[c]]]];
