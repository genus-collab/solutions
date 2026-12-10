(* eklg-sidecheck.wls : the summary of the E7 test runs -- every ray continued with the initial detour ABOVE (tag tagA) and BELOW (tag tagB).
   Arguments: [tagA] [tagB] [rays]  (defaults _ta _tb {1,...,8})
   For every ray and side: the state of the run (complete / stopped by a failure / cut at the time limit, with the last checkpoint / missing),
   the FAIL lines of its log, the last sample time; for every ray with both sides available: the agreement of the two periods at the common
   sample times (the two detours give the same cycle, Part B: a strong end-to-end check of the continuation).  The recommended detour side
   per ray (above if its run is clean, else below if clean, else the side that got further, flagged) and the SIDES string for submit.sh.
   PASS/FAIL: the two sides agree to 1e-20 wherever both have samples; every ray has at least one clean side. *)
$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
sf[x_] := ToString[N[x, 3], InputForm];
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data"; logDir = spDir <> "/logs";
args = Rest[$ScriptCommandLine];
argOr[i_, def_] := If[Length[args] >= i && StringTrim[args[[i]]] =!= "", ToExpression[args[[i]]], def];
tagA = If[Length[args] >= 1 && StringTrim[args[[1]]] =!= "", StringTrim[args[[1]]], "_ta"];
tagB = If[Length[args] >= 2 && StringTrim[args[[2]]] =!= "", StringTrim[args[[2]]], "_tb"];
rays = argOr[3, Range[8]];
Print["eklg-sidecheck.wls   ", DateString[], "   above: tag ", tagA, ", below: tag ", tagB, ", rays ", rays];
info[i_, tag_] := Module[{df = dataDir <> "/e7lg-lr-r" <> ToString[i] <> tag <> ".m", cf = dataDir <> "/e7lg-lr-r" <> ToString[i] <> tag <> "-ckpt.m",
    lf = logDir <> "/e7lg-lr-r" <> ToString[i] <> tag <> ".log", st, smp = {}, fails = {}, verdict = "", ray = None},
   If[FileExistsQ[lf], Module[{lines = ReadList[lf, String]},
      fails = Select[lines, StringStartsQ[#, "FAIL"] &];
      verdict = Which[MemberQ[lines, "ALL CHECKS PASSED"], "ALL CHECKS PASSED", MemberQ[lines, "SOME CHECKS FAILED"], "SOME CHECKS FAILED",
        AnyTrue[lines, StringContainsQ[#, "HARD TIME LIMIT"] &], "time limit", True, "no verdict (still running or killed)"]]];
   Which[
    FileExistsQ[df], Module[{d = Get[df]}, smp = "samples" /. d; ray = "ray" /. d;
      st = If[("failure" /. d) === None, "complete", "stopped: " <> StringTake[ToString["failure" /. d], UpTo[110]]]],
    FileExistsQ[cf], Module[{c = Get[cf]}, smp = c["state"][[15]]; st = "incomplete: checkpoint at t = " <> ToString[N[c["state"][[1]], 4]]],
    True, st = "missing"];
   <|"state" -> st, "samples" -> smp, "fails" -> fails, "verdict" -> verdict, "lastT" -> If[smp === {}, None, Last[smp]["t"]], "ray" -> ray,
     "clean" -> (st === "complete" && fails === {})|>];
rows = Table[Module[{a = info[i, tagA], b = info[i, tagB], common, dev, rec},
    common = Select[Table[{sa, SelectFirst[b["samples"], Abs[#["t"] - sa["t"]] < 10^-9 &]}, {sa, a["samples"]}], ! MissingQ[#[[2]]] &];
    dev = If[common === {}, None, Max[Table[Abs[c[[1]]["period"]/c[[2]]["period"] - 1], {c, common}]]];
    rec = Which[a["clean"], {1, "above (clean)"}, b["clean"], {-1, "below (clean)"},
      True, If[Replace[a["lastT"], None -> -1] >= Replace[b["lastT"], None -> -1], {1, "above (NEEDS ATTENTION: no clean side)"}, {-1, "below (NEEDS ATTENTION: no clean side)"}]];
    Print[""];
    Print["  ray ", i, If[a["ray"] =!= None, " " <> ToString[a["ray"]], ""], ":"];
    Do[Module[{x = s[[2]]}, Print["    ", s[[1]], ": ", x["state"], ";  last sample t = ", If[x["lastT"] === None, "-", N[x["lastT"], 4]], ";  log: ", x["verdict"],
        If[x["fails"] === {}, "", ";  FAIL lines: " <> StringRiffle[StringTake[#, UpTo[150]] & /@ Take[x["fails"], UpTo[3]], " | "]]]], {s, {{"above", a}, {"below", b}}}];
    Print["    common samples: ", Length[common], If[dev === None, "", ";  max |period(above)/period(below) - 1| = " <> sf[dev]], ";  recommended side: ", rec[[2]]];
    <|"ray" -> i, "above" -> KeyDrop[a, "samples"], "below" -> KeyDrop[b, "samples"], "nCommon" -> Length[common], "dev" -> dev, "side" -> rec[[1]], "note" -> rec[[2]]|>], {i, rays}];
Print[""];
Do[If[r["dev"] =!= None && r["nCommon"] > 1, chk["ray " <> ToString[r["ray"]] <> ": the two detour sides give the same period at the " <> ToString[r["nCommon"]] <> " common sample times, to 1e-20", r["dev"] < 10^-20]], {r, rows}];
chk["every ray has at least one clean side (a complete run without FAIL lines)", AllTrue[rows, StringFreeQ[#["note"], "NEEDS ATTENTION"] &]];
sides = StringRiffle[ToString /@ (#["side"] & /@ rows), ":"];
Print["  recommended SIDES for submit.sh: ", sides, "   (rays ", rays, ")"];
Put[{"tagA" -> tagA, "tagB" -> tagB, "rays" -> rays, "rows" -> rows, "SIDES" -> sides}, dataDir <> "/e7lg-sidecheck" <> tagA <> tagB <> ".m"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
