(* d8asm-lib.wl -- agent d3-asm (E8 large radius, stage D part 1, workflow 4 = lr8d4: the assembly), 17 Oct 2026.
   Shared definitions of the assembly certificate d8asm-a.wls: the check framework (the format of the E7 template E7D4/d3-asm), sha256,
   exact enclosures of e^x and log x for rational x, interval helpers, the verdict of a log file.  Inputs are read by absolute path and
   never written.  No floating-point number enters a decision. *)
$HistoryLength = 0;
projDir = Global`pkgVProj;

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s, " <> ToString[Round[MaxMemoryUsed[]/2.^20]] <> " MB]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s;  max memory ", Round[MaxMemoryUsed[]/2.^20], " MB"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := If[Global`pkgFileExistsQ[f], IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64], "MISSING"];
fmt[x_] := Which[x === Infinity, "oo", x === -Infinity, "-oo", NumericQ[x], ToString[N[x, 8]], True, ToString[x]];
fmtQ[x_] := Which[x === Infinity, "oo", x === -Infinity, "-oo", True, ToString[x, InputForm] <> " (" <> ToString[N[x, 9]] <> ")"];
ivS[{a_, b_}] := "[" <> fmtQ[a] <> ", " <> fmtQ[b] <> "]";

(* ---------------- exact enclosures of e^x and log x, x rational ---------------- *)
(* for 0 <= u <= 1/2: P_K(u) <= e^u <= P_K(u) + 2 u^(K+1)/(K+1)!; squaring m times (E7 d3asm-lib verbatim) *)
expSerLo[u_, k_] := Sum[u^j/j!, {j, 0, k}];
expSerHi[u_, k_] := Sum[u^j/j!, {j, 0, k}] + 2 u^(k + 1)/(k + 1)!;
expEncl[0] = {1, 1};
expEncl[x_?(Element[#, Rationals] && # != 0 &)] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 40},
   While[ax/2^m > 1/2, m++];
   lo = expSerLo[ax/2^m, kk]^(2^m); hi = expSerHi[ax/2^m, kk]^(2^m);
   If[x >= 0, {lo, hi}, {1/hi, 1/lo}]];
(* rational rounding of the enclosure (outward), to keep the numbers small *)
rDn[x_, d_ : 30] := Floor[x 10^d]/10^d;  rUp[x_, d_ : 30] := Ceiling[x 10^d]/10^d;
expLo[x_] := rDn[expEncl[x][[1]]];  expHi[x_] := rUp[expEncl[x][[2]]];
(* log x for rational x > 0: an enclosure {lo, hi} with e^lo <= x <= e^hi, by bisection on rationals with exact exp enclosures *)
logEncl[x_?(Element[#, Rationals] && # > 0 &), steps_ : 60] := Module[{lo, hi, mid},
   lo = -1; While[expHi[lo] > x, lo = 2 lo];
   hi = 1; While[expLo[hi] < x, hi = 2 hi];
   Do[mid = (lo + hi)/2; mid = rUp[mid, 25];
    Which[expHi[mid] <= x, lo = mid, expLo[mid] >= x, hi = mid, True, Break[]], {steps}];
   {lo, hi}];   (* e^lo <= x <= e^hi certified: expHi[lo] <= x and expLo[hi] >= x hold for the returned ends (checked by the caller) *)
logEnclOK[x_, {lo_, hi_}] := expHi[lo] <= x && expLo[hi] >= x;

(* ---------------- intervals of levels (closed, possibly with infinite ends) ---------------- *)
shrink[{a_, b_}, m_] := {If[a === -Infinity, a, a + m], If[b === Infinity, b, b - m]};
capI[ivs__] := {Max[{ivs}[[All, 1]]], Min[{ivs}[[All, 2]]]};
(* the uncovered open intervals of [from, oo) by a union of closed intervals *)
gapsOf[ivs_List, from_] := Module[{s = SortBy[ivs, First], cur = from, out = {}},
   Do[If[x[[1]] > cur, AppendTo[out, {cur, x[[1]]}]]; cur = Max[cur, x[[2]]], {x, s}];
   If[cur < Infinity, AppendTo[out, {cur, Infinity}]]; out];
(* a window {lo, hi, loOpen, hiOpen}: non-empty iff lo < hi, or lo == hi with both ends closed *)
nonEmpty[w_] := w[[1]] < w[[2]] || (w[[1]] == w[[2]] && ! w[[3]] && ! w[[4]]);
capW[ws__] := Module[{l = {ws}, lo, hi, loO, hiO},
   lo = Max[l[[All, 1]]]; hi = Min[l[[All, 2]]];
   loO = AnyTrue[Select[l, #[[1]] == lo &], #[[3]] &]; hiO = AnyTrue[Select[l, #[[2]] == hi &], #[[4]] &];
   {lo, hi, loO, hiO}];
closedW[{a_, b_}] := {a, b, False, False};
openW[a_, b_] := {a, b, True, True};
wS[w_] := If[nonEmpty[w], If[w[[3]], "(", "["] <> fmtQ[w[[1]]] <> ", " <> fmtQ[w[[2]]] <> If[w[[4]], ")", "]"],
   "EMPTY  (" <> fmtQ[w[[1]]] <> " vs " <> fmtQ[w[[2]]] <> ")"];

(* ---------------- the verdict of a log file ---------------- *)
(* column-0 "FAIL" lines are failed checks; indented FAIL lines are printouts inside controls; the last summary line counts *)
logVerdict[f_] := Module[{txt, lines, fails, cs, ct, lastCHK},
   If[! Global`pkgFileExistsQ[f], Return[<|"exists" -> False|>]];
   txt = Global`pkgImport[f, "Text"]; lines = StringSplit[txt, {"\r\n", "\n"}];
   fails = Select[lines, StringStartsQ[#, "FAIL"] &];
   cs = StringCases[txt, "checks: " ~~ p : DigitCharacter .. ~~ " passed, " ~~ q : DigitCharacter .. ~~ " failed" :> {ToExpression[p], ToExpression[q]}];
   ct = StringCases[txt, "controls: " ~~ a : DigitCharacter .. ~~ " of " ~~ b : DigitCharacter .. :> {ToExpression[a], ToExpression[b]}];
   lastCHK = Select[lines, (# === "ALL CHECKS PASSED" || # === "SOME CHECKS FAILED") &];
   <|"exists" -> True, "final" -> If[lastCHK === {}, "none", Last[lastCHK]], "failLines" -> Length[fails],
     "limit" -> StringContainsQ[txt, "HARD TIME LIMIT"] || StringContainsQ[txt, "MEMORY LIMIT reached"],
     "checks" -> If[cs === {}, Missing[], Last[cs]], "controls" -> If[ct === {}, {0, 0}, Last[ct]]|>];
logOK[v_] := TrueQ[v["exists"]] && v["final"] === "ALL CHECKS PASSED" && v["failLines"] == 0 && ! v["limit"] && ListQ[v["checks"]] &&
   v["checks"][[2]] == 0 && v["controls"][[1]] == v["controls"][[2]];

(* ---------------- the sha256 lists of the agents ("<hash> *<path>" or "<hash>  <path>"; comment lines start with #) ---------------- *)
readShaList[f_] := Module[{lines = StringSplit[Global`pkgImport[f, "Text"], {"\r\n", "\n"}]},
   Cases[Map[StringTrim, lines], s_String /; StringMatchQ[s, RegularExpression["[0-9a-f]{64}\\s+\\*?\\S.*"]] :>
     Module[{h = StringTake[s, 64], p = StringTrim[StringDrop[s, 64]]}, {h, StringReplace[p, RegularExpression["^\\*"] -> ""]}]]];
