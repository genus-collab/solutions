(* test-minor2.wls TRK=<tracker folder> RES=<result.m,...> FORGED=<the attack's forged two-label rule-T result.m> OPTION=i|none -- synthesis
   S2.10, the PROPOSALS for MINOR-2 of the rule-T review (not applied to the reviewed tree), function-level tests:
   (S1) the two-label group of the events review (III.16: string-5 shape, [1:0, 2:0] O 1:1 and its shift by 5, [1:5, 2:5] O 1:6) through the
        job's VTETranslateScope: option (i) refuses it with the TARGETED reason ("two labels"); without option (i) it is admitted;
   (S2) REGRESSION: every real rule-T group of RES re-run through VTETranslateGroup (as rt-unit (B)) is still accepted (they use three labels);
   (S3) the assembler's translateRuleWhy (the tree's own text): "ok" on every real record; on the forged two-label record "twolabel" with
        option (i), "ok" without it.
   One PASS/FAIL line per check; exit 1 if any failed. *)
$HistoryLength = 0; nP = 0; nF = 0; t00 = AbsoluteTime[];
chk[l_, c_, i_: ""] := (If[TrueQ[c], nP++; Print["PASS  ", l, If[i === "", "", "  [" <> ToString[i] <> "]"]], nF++; Print["FAIL  ", l, If[i === "", "", "  [" <> ToString[i] <> "]"]]]);
opt = Association[Map[Rule @@ StringSplit[#, "=", 2] &, Rest[$ScriptCommandLine]]];
trk = opt["TRK"]; resFiles = StringSplit[opt["RES"], ","]; optI = opt["OPTION"] === "i";
Get[trk <> "e8-def.wl"]; Get[trk <> "vt-events-e8.wl"];
src = Import[trk <> "vtrack-assemble.wls", "Text"];
i1 = First[First[StringPosition[src, "tRel[t_, t0_] :="]]]; i2 = First[First[StringPosition[src, "chk[\"(e) rT: every rule-T group"]]];
Module[{tf = FileNameJoin[{$TemporaryDirectory, "m2-asm-extract-" <> ToString[$ProcessID] <> ".m"}]}, Export[tf, StringTake[src, {i1, i2 - 1}], "Text"]; Get[tf]; DeleteFile[tf]];
Print["test-minor2.wls  OPTION = ", opt["OPTION"], ";  vt-events-e8.wl ", StringTake[FileHash[trk <> "vt-events-e8.wl", "SHA256", All, "HexString"], 16], ", vtrack-assemble.wls ",
  StringTake[FileHash[trk <> "vtrack-assemble.wls", "SHA256", All, "HexString"], 16]];
ins[e_, o_, s_, enc_] := <|"type" -> "insert", "edge" -> e, "obstacle" -> o, "side" -> s, "slo" -> enc[[1]], "shi" -> enc[[2]]|>;
(* S1 *)
Module[{sp = <|"label" -> "x", "jo" -> 8, "nStart" -> 0, "k0" -> 0|>, bb = {{{1, 0}, 1}, {{2, 0}, 1}, {{1, 5}, 1}, {{2, 5}, 1}}, grp, r},
  grp = {ins[2, {1, 1}, -1, {1/3, 1/3 + 2^-50}], ins[4, {1, 6}, -1, {1/3, 1/3 + 2^-50}]};
  r = VTETranslateScope[sp, bb, grp];
  If[optI,
   chk["(S1) option (i): the two-label group (III.16) is REFUSED by T1 with the targeted reason (\"two labels\")", r["ok"] === False && StringContainsQ[r["why"], "two labels"], Lookup[r, "why", ""]],
   chk["(S1) without option (i): the two-label group (III.16) is ADMITTED by T1 (the documented MINOR-2 behaviour)", TrueQ[r["ok"]] && r["shifts"] === {0, 5}]]];
(* S2, S3 *)
nG = 0;
Do[Module[{res = Get[f], tg},
   tg = Select[res["events"], #["type"] === "translateGroup" &];
   Do[Module[{sp = SelectFirst[VTDefStrings, #["label"] === e["string"] &], grpR, rr}, nG++;
      grpR = Table[ins[e["edges"][[i]], e["obstacle"][[i]], e["side"][[i]], e["memberS"][[i]]], {i, e["members"]}];
      rr = VTETranslateGroup[sp, e["bendsBefore"], RotateLeft[grpR, 2]];
      chk["(S2) " <> FileNameTake[f, -2] <> " string " <> e["string"] <> " (" <> ToString[e["members"]] <> " members, labels " <> ToString[Union[Flatten[e["ends"][[All, All, 1]]], e["obstacle"][[All, 1]]]] <>
         "): still accepted by VTETranslateGroup with the recorded result", TrueQ[rr["ok"]] && rr["edges"] === e["edges"] && rr["shifts"] === e["shift"] && rr["sides"] === e["side"]];
      chk["(S3) " <> FileNameTake[f, -2] <> " string " <> e["string"] <> ": translateRuleWhy = \"ok\"", translateRuleWhy[e] === "ok", translateRuleWhy[e]]], {e, tg}]], {f, resFiles}];
Module[{forged = SelectFirst[Get[opt["FORGED"]]["events"], #["type"] === "translateGroup" &], w},
  w = translateRuleWhy[forged];
  Print["  the forged two-label record (attack A-twolabel-rT): string ", forged["string"], ", labels ", Union[Flatten[tTriples[forged][[All, All, 1]]]], ", translateRuleWhy = ", w];
  chk[If[optI, "(S3) option (i): the forged two-label rule-T record is refused by the targeted condition \"twolabel\"", "(S3) without option (i): the forged two-label record passes the rT re-check (\"ok\")"],
   w === If[optI, "twolabel", "ok"], w]];
chk["(S2) the real groups tested", nG >= 18, nG];
Print["=== SUMMARY  test-minor2 (OPTION ", opt["OPTION"], "): checks ", nP, " passed, ", nF, " failed;  ", Round[AbsoluteTime[] - t00, 0.1], " s"];
If[nF == 0, Print["ALL CHECKS PASSED"], Print["SOME CHECKS FAILED"]];
If[nF > 0, Exit[1]];
