(* asm-lib.wl : common definitions of the c3-asm scripts (E7 large radius, stage C2-C4 assembly, workflow 3).
   Paths, the check/control bookkeeping, input hashes, canonical forms of the conditions of the two stability implementations,
   and certified rational bounds of pi, log 2, log 3 (alternating / positive series with explicit remainders).
   Never use the symbols s, r, t, Qv as Module locals or pattern names: the C1 data contain Global`s, Global`r, Global`Qv. *)

asmHere = DirectoryName[First[$ScriptCommandLine]];
e7c3 = ParentDirectory[asmHere];
proj = Global`pkgVProj;
lr7 = proj <> "/work/route2e7/lr7";
lr7c1 = proj <> "/work/route2e7/lr7c1";
certDir = proj <> "/cluster/e7-track-final";

(* ---------- checks and controls ---------- *)
nPass = 0; nFail = 0; nCtl = 0; nCtlOk = 0; failNames = {};
check[name_String, cond_] := If[TrueQ[cond], nPass++; Print["PASS  ", name], nFail++; AppendTo[failNames, name]; Print["FAIL  ", name]];
control[name_String, detected_] := (nCtl++; If[TrueQ[detected], nCtlOk++; Print["CONTROL detected   ", name],
     AppendTo[failNames, "control: " <> name]; Print["CONTROL NOT DETECTED   ", name]]);
section[name_String] := Print["\n=== ", name];
info[x__] := Print["  ", x];
asmT0 = AbsoluteTime[];
finish[] := (Print["\n=== SUMMARY   [", Round[AbsoluteTime[] - asmT0, 0.1], " s]"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtlOk, " of ", nCtl, " detected"];
   If[nFail == 0 && nCtlOk == nCtl, Print["ALL CHECKS PASSED"]; Exit[0],
    Print["failed: ", failNames]; Print["SOME CHECKS FAILED"]; Exit[1]]);

(* ---------- hashes ---------- *)
sha[f_String] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
(* a SHA256SUMS.txt of an agent folder: lines "hash *path" or "hash  path" *)
readSums[f_String] := Module[{lines = Select[StringSplit[Global`pkgImport[f, "Text"], "\n"], StringLength[StringTrim[#]] > 0 &]},
   Association[Map[Function[ln, Module[{p = StringSplit[StringTrim[ln], Whitespace, 2]},
        StringReplace[StringReplace[StringTrim[p[[2]]], StartOfString ~~ "*" -> ""], StartOfString ~~ "./" -> ""] -> p[[1]]]], lines]]];
(* a final log: ALL CHECKS PASSED, the expected summary text, and no line that starts with FAIL *)
logOK[text_String, summary_String] := StringContainsQ[text, "ALL CHECKS PASSED"] && StringContainsQ[text, summary] &&
   ! AnyTrue[StringSplit[text, "\n"], StringStartsQ[StringTrim[#], "FAIL"] &];

(* ---------- labels ---------- *)
trk = {"2", "4", "2'", "1", "1'", "2''", "3'", "3"};
idxOf = AssociationThread[trk -> Range[8]];
cornerShort = <|"E21" -> "E2&E1", "E45" -> "E4&E5", "E56" -> "E5&E6", "p1" -> "p1", "p6" -> "p6", "p7" -> "p7", "C+" -> "C+", "C-" -> "C-",
   "E2&E1" -> "E2&E1", "E4&E5" -> "E4&E5", "E5&E6" -> "E5&E6"|>;
(* corner model types (LR7/b section 4): gap convention A1/A3 gap n between the local lifts n-1 and n; A2 gap n between n and n+1 *)
cornerType = <|"p1" -> "A2", "E5&E6" -> "A2", "p6" -> "A3", "p7" -> "A1", "E4&E5" -> "A1", "E2&E1" -> "A1", "C+" -> "C", "C-" -> "C"|>;
gapFromLowerLift[corner_String, kBelow_Integer] := If[cornerType[corner] === "A2", kBelow, kBelow + 1];

(* ---------- canonical forms ---------- *)
(* B1: {"B1", string, edge, {label, n}};  B2: {"B2", string, bend, {label, n}};  A: {"A", {a, b}, "m" | "2pi-|m|"};  B0: {"B0", {a, b}}.
   relations: "c", "f", "f-l", "T", "m", "mu", "Re". *)
relOne[m_String] := Which[
   StringStartsQ[m, "c = Im"], "c", StringStartsQ[m, "f - |B - A|^2"], "f-l", StringStartsQ[m, "f = Re"], "f",
   StringStartsQ[m, "T = Im"], "T", StringStartsQ[m, "m_ab"], "m", StringStartsQ[m, "2 pi - sign"], "mu",
   StringStartsQ[m, "Re(ell_a"], "Re", True, "??" <> m];
relTwo = <|"c" -> "c", "fb" -> "f", "fa" -> "f-l", "T" -> "T", "m" -> "m", "mu" -> "mu", "Re" -> "Re"|>;
lbl[{j_Integer, n_Integer}] := {trk[[j]], n};
keyOne[c_Association] := Switch[c["kind"],
   "B1" | "S3", {"B1", c["string"], c["edge"], lbl[c["obstacle"]]},
   "B2", {"B2", c["string"], c["bend"], lbl[c["at"]]},
   "A", {"A", c["pair"], If[StringContainsQ[c["class"], "2pi side"], "2pi-|m|", "m"]},
   "B0", {"B0", c["pair"]}];
keyTwo[c_Association] := Module[{k = c["key"]}, Switch[k[[1]], "B1", {"B1", k[[2]], k[[3]], k[[6]]}, _, k]];
condOne[c_Association] := {keyOne[c], relOne[c["margin"]]};
condTwo[c_Association] := {keyTwo[c], relTwo[c["relation"]]};

(* ---------- certified rational bounds of constants ---------- *)
(* atan(x), 0 < x < 1, alternating series with decreasing terms: partial sums with an odd last index are lower bounds, even upper *)
atanBounds[x_Rational, kmax_Integer] := Module[{terms = Table[(-1)^k x^(2 k + 1)/(2 k + 1), {k, 0, 2 kmax + 1}]},
   {Total[terms], Total[Most[terms]]}];
piBounds = Module[{a5 = atanBounds[1/5, 30], a239 = atanBounds[1/239, 10]}, {16 a5[[1]] - 4 a239[[2]], 16 a5[[2]] - 4 a239[[1]]}];
(* log((1 + y)/(1 - y)) = 2 atanh(y), 0 < y < 1: positive terms, tail <= y^(2K+3)/((2K+3)(1 - y^2)) *)
atanhLogBounds[y_Rational, kmax_Integer] := Module[{lo = 2 Sum[y^(2 k + 1)/(2 k + 1), {k, 0, kmax}]},
   {lo, lo + 2 y^(2 kmax + 3)/((2 kmax + 3) (1 - y^2))}];
log2Bounds = atanhLogBounds[1/3, 60];
log3Bounds = log2Bounds + atanhLogBounds[1/5, 50];   (* log 3 = log 2 + log(3/2), 3/2 = (1 + 1/5)/(1 - 1/5) *)
(* interval of a*log2 + b*log3 (+ c*log5 not needed) with integer a, b *)
logComboBounds[a_Integer, b_Integer] := Module[{x = {a log2Bounds[[1]], a log2Bounds[[2]]}, y = {b log3Bounds[[1]], b log3Bounds[[2]]}},
   {Min[x] + Min[y], Max[x] + Max[y]}];
