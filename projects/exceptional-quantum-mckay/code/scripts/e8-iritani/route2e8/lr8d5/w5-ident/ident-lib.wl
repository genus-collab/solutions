(* ident-lib.wl -- agent w5-ident (E8 large radius, workflow lr8d5, task D6), 18 Oct 2026.
   Shared definitions of the ident-*.wls scripts: paths (located from the calling script's folder, idDir, which the caller sets from
   First[$ScriptCommandLine] BEFORE loading this file), the check framework (checks and controls counted SEPARATELY), file hashes, the audit
   of final logs, exact rational helpers with outward rounding (the first block verbatim from LR8D4/d3-quint/d3qi-lib.wl, so that loading
   both files gives identical definitions), and a monomial evaluator for majorant Functions at a fixed offset.  Nothing here writes a file.
   ASCII only. *)

$HistoryLength = 0;
idProj = Global`pkgVProj;
idR8 = idProj <> "/work/route2e8";
idLR8D5 = StringReplace[Global`pkgParentDirectory[idDir], "\\" -> "/"];      (* the workflow folder lr8d5 (the parent of this agent's folder) *)
idW = StringReplace[idDir, "\\" -> "/"];

(* ---------------- checks: one PASS or FAIL line each; a control is a false claim that must be refuted ----------------
   The names check / control and the counters idN* are this agent's own, so that loading d3qi-lib.wl (which defines chk, ctrl and its
   own counters) before or after this file changes nothing here.  The counters are initialised only once. *)
If[! IntegerQ[idNChkP], idNChkP = 0; idNChkF = 0; idNCtrl = 0; idNCtrlSeen = 0; T0id = AbsoluteTime[]];
check[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, idNChkP++, idNChkF++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
control[l_, detected_] := Module[{ok = TrueQ[detected]}, idNCtrl++; If[ok, idNCtrlSeen++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
tmI[] := "   [" <> ToString[Round[AbsoluteTime[] - T0id, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
idSection[x_] := (Print[""]; Print["=== ", x, tmI[]]);
idSummaryLine[] := "  PASS lines: " <> ToString[idNChkP + idNCtrlSeen] <> " = " <> ToString[idNChkP] <> " checks + " <> ToString[idNCtrlSeen] <>
   " controls;  failed: " <> ToString[idNChkF + idNCtrl - idNCtrlSeen] <> " (checks " <> ToString[idNChkF] <> ", controls not detected " <>
   ToString[idNCtrl - idNCtrlSeen] <> ");  run time " <> ToString[Round[AbsoluteTime[] - T0id, 0.1]] <> " s;  peak memory " <>
   ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB";
idSummaryExit[] := (idSection["SUMMARY"]; Print[idSummaryLine[]];
   If[idNChkF == 0 && idNCtrlSeen == idNCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
idAllOK[] := (idNChkF == 0 && idNCtrlSeen == idNCtrl);
sciI[x_] := If[x == 0, "0", ToString[ScientificForm[N[x, 20], 6, NumberFormat -> (If[#3 == "", #1, #1 <> "e" <> #3] &)]]];

(* ---------------- hashes ---------------- *)
idHash[f_String] := If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "missing"];

(* ---------------- audit of a final log ----------------
   A log PASSES iff it exists, its last non-empty line is exactly "ALL CHECKS PASSED", and no line starts (in column 1) with one of the
   failure markers: "FAIL" (a failed check or an undetected control), "SOME CHECKS FAILED" (the scripts' verdict line),
   "[tc-launch] HARD TIME LIMIT", "[tc-launch] MEMORY LIMIT" (the launcher's abort lines), "HARD TIME LIMIT".  The markers are tested at the
   start of a line, because the scripts print them there; PASS lines of controls that QUOTE a marker (e.g. "PASS  CONTROL detected: ... a log
   whose last line is SOME CHECKS FAILED") are not failures (version of 18 Oct 2026; the first version also refused any quotation and so
   refused 11 passing logs of record of LR8C1, O2 and LR8D4 whose control descriptions quote the markers: logs/dev/ident-a-run1.log). *)
idFailMarkers = {"FAIL", "SOME CHECKS FAILED", "[tc-launch] HARD TIME LIMIT", "[tc-launch] MEMORY LIMIT", "HARD TIME LIMIT"};
idLogLines[f_String] := Module[{txt = Quiet[Global`pkgImport[f, "Text"]]}, If[StringQ[txt], StringTrim[#, "\r"] & /@ StringSplit[txt, "\n"], {}]];
idLogTextOK[ls_List] := Module[{ne = Select[ls, StringTrim[#] =!= "" &]},
   ne =!= {} && StringTrim[Last[ne]] === "ALL CHECKS PASSED" &&
    ! AnyTrue[ls, Function[ln, AnyTrue[idFailMarkers, StringStartsQ[ln, #] &]]]];
idLogOK[f_String] := Global`pkgFileExistsQ[f] && idLogTextOK[idLogLines[f]];
idLogSummary[f_String] := Module[{ls = idLogLines[f], c},
   c = Select[ls, (StringContainsQ[#, "passed"] || StringContainsQ[#, "PASS lines"]) && StringContainsQ[#, "fail"] &];
   Which[! Global`pkgFileExistsQ[f], "(missing)", c === {}, "(no summary line)", True, StringTake[StringTrim[Last[c]], UpTo[150]]]];

(* ---------------- exact rational helpers with outward rounding (verbatim from d3qi-lib.wl, LR8D4/d3-quint) ---------------- *)
rUp[x_] := Which[x == 0, 0, x < 0, Print["rUp: negative argument ", N[x]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 50]]]}, Ceiling[x 10^(28 - e)]/10^(28 - e)]];
rDown[x_] := Which[x == 0, 0, x < 0, Print["rDown: negative argument ", N[x]]; Abort[],
   True, Module[{e = Floor[Log10[N[x, 50]]]}, Floor[x 10^(28 - e)]/10^(28 - e)]];
isqrtN[n_Integer?NonNegative] := Module[{x, y}, If[n < 2, Return[n, Module]]; x = 2^Ceiling[BitLength[n]/2]; While[True, y = Quotient[x + Quotient[n, x], 2]; If[y >= x, Break[]]; x = y];
   If[! (x^2 <= n < (x + 1)^2), Print["isqrtN self-check failed"]; Abort[]]; x];
icbrtN[n_Integer?NonNegative] := Module[{x, y}, If[n < 8, Return[If[n == 0, 0, 1], Module]]; x = 2^Ceiling[BitLength[n]/3 + 1]; While[True, y = Quotient[2 x + Quotient[n, x^2], 3]; If[y >= x, Break[]]; x = y];
   While[x^3 > n, x--]; While[(x + 1)^3 <= n, x++]; x];
rootScale = 10^30;
sqrtUp[r_] := If[r == 0, 0, (isqrtN[Ceiling[r rootScale^2]] + 1)/rootScale];          (* >= Sqrt[r] *)
sqrtLo[r_] := isqrtN[Floor[r rootScale^2]]/rootScale;                                  (* <= Sqrt[r] *)
cbrtUp[r_] := If[r == 0, 0, (icbrtN[Ceiling[r rootScale^3]] + 1)/rootScale];          (* >= r^(1/3) *)
expLoPos[u_] := expLoPos[u] = Module[{m = 0, v, lo}, If[u == 0, Return[1, Module]]; While[u/2^m > 1/2, m++]; v = u/2^m;
   lo = rDown[Sum[v^j/j!, {j, 0, 40}]]; Do[lo = rDown[lo^2], {m}]; lo];               (* <= e^u, u >= 0 *)
expHiPos[u_] := expHiPos[u] = Module[{m = 0, v, hi}, If[u == 0, Return[1, Module]]; While[u/2^m > 1/2, m++]; v = u/2^m;
   hi = rUp[Sum[v^j/j!, {j, 0, 40}] + 2 v^41/41!]; Do[hi = rUp[hi^2], {m}]; hi];       (* >= e^u, u >= 0 *)
expUp[u_] := If[u >= 0, expHiPos[u], rUp[1/expLoPos[-u]]];                             (* >= e^u *)
expLo[u_] := If[u >= 0, expLoPos[u], rDown[1/expHiPos[-u]]];                           (* <= e^u *)

(* ---------------- further helpers of this agent (exact rationals, outward rounding) ---------------- *)
root4Lo[x_] := sqrtLo[sqrtLo[x]];                       (* <= x^(1/4), x >= 0 rational: sqrt is increasing *)
root4Up[x_] := sqrtUp[sqrtUp[x]];                       (* >= x^(1/4) *)
(* binomial majorants: for |w| <= z < 1, |(1 - w)^(-k) - 1| <= (1 - z)^(-k) - 1 (the series of (1 - w)^(-k), k > 0, has non-negative
   coefficients), and |(1 - w)^(-k)| <= (1 - z)^(-k).  Upper bounds of (1 - z)^(-k) for k = 1/4, 1/2, 5/4, 3/2: *)
inv4Up[z_] := rUp[1/root4Lo[1 - z]];                    (* >= (1 - z)^(-1/4) *)
inv2Up[z_] := rUp[1/sqrtLo[1 - z]];                     (* >= (1 - z)^(-1/2) *)
inv54Up[z_] := rUp[inv4Up[z]^5];                        (* >= (1 - z)^(-5/4) *)
inv32Up[z_] := rUp[inv2Up[z]^3];                        (* >= (1 - z)^(-3/2) *)

(* the monomial evaluator: e(yv, dv) a finite sum of monomials c dv^a yv^b (c >= 0 rational, a, b rational; y = |lambda| = e^{o t},
   delta = e^{-t}).  At the fixed offset o every monomial equals e^{-(a - b o) t}; if a - b o >= 0 for every monomial, then
   sup_{t >= tD} e(e^{o t}, e^{-t}) <= sum c e^{-(a - b o) tD}, bounded above in exact rationals.  Returns $Failed if a coefficient is
   negative or not rational, or a monomial grows with t at this offset. *)
monoTerms[e_] := Module[{ex = Expand[PowerExpand[e]]}, If[ex === 0, {}, If[Head[ex] === Plus, List @@ ex, {ex}]]];
supOff[e_, o_, tD_] := Catch[Module[{ts = monoTerms[e], vals},
    vals = Map[Function[tm, Module[{a = Exponent[tm, dv], b = Exponent[tm, yv], c, r},
        c = Simplify[tm/(dv^a yv^b)];
        If[! (NumericQ[c] && Element[c, Rationals] && c >= 0), Throw[$Failed, "supOff"]];
        r = a - b o;
        If[! (Element[r, Rationals] && r >= 0), Throw[$Failed, "supOff"]];
        rUp[c expUp[-r tD]]]], ts];
    rUp[Total[vals]]], "supOff"];
(* a stored Function[{y, delta}, ...] of a data file applied to the evaluator symbols *)
fnYD[f_Function] := f[yv, dv];
