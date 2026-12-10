(* d3asm-lib.wl -- agent d3-asm (E7 large radius, stage D part 1, workflow 4: the assembly), 7 Oct 2026.
   Shared definitions: the check framework, input paths, exact exponential enclosures, the Levi form and the orbit sums
   (for the numerical cross-check only).  Inputs are read by absolute path and never written. *)
$HistoryLength = 0;
projDir = Global`pkgVProj;
lr7Dir = projDir <> "/work/route2e7/lr7";

(* ---------------- checks ---------------- *)
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
T0lib = AbsoluteTime[];
tmL[] := "   [" <> ToString[Round[AbsoluteTime[] - T0lib, 0.1]] <> " s]";
section[x_] := (Print[""]; Print["=== ", x, tmL[]]);
summaryExit[] := (section["SUMMARY"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ",
    Round[AbsoluteTime[] - T0lib, 0.1], " s"];
   If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]]);
sha[f_] := IntegerString[Global`pkgFileHash[f, "SHA256"], 16, 64];
fmt[x_] := Which[x === Infinity, "oo", x === -Infinity, "-oo", True, ToString[N[x, 8]]];
fmtQ[x_] := Which[x === Infinity, "oo", x === -Infinity, "-oo", True, ToString[x, InputForm] <> " (" <> ToString[N[x, 9]] <> ")"];

(* ---------------- exact enclosures of e^x, x rational ---------------- *)
(* for 0 <= u <= 1/2: P_K(u) <= e^u <= P_K(u) + 2 u^(K+1)/(K+1)!; squaring m times *)
expSerLo[u_, k_] := Sum[u^j/j!, {j, 0, k}];
expSerHi[u_, k_] := Sum[u^j/j!, {j, 0, k}] + 2 u^(k + 1)/(k + 1)!;
expEncl[x_?(Element[#, Rationals] &)] := Module[{ax = Abs[x], m = 0, lo, hi, kk = 40},
   While[ax/2^m > 1/2, m++];
   lo = expSerLo[ax/2^m, kk]^(2^m); hi = expSerHi[ax/2^m, kk]^(2^m);
   If[x >= 0, {lo, hi}, {1/hi, 1/lo}]];
(* x <= e^c and x >= e^c certified *)
leExpQ[x_, c_] := x <= expEncl[c][[1]];
geExpQ[x_, c_] := x >= expEncl[c][[2]];

(* ---------------- group data, Levi form, orbit sums (numerical cross-check) ---------------- *)
loadLevi[] := Module[{},
   gdE7 = Global`pkgGet[projDir <> "/scripts/data/e7/e7-group-data.m"];
   CartE = "Cart" /. gdE7; marksE = "marks" /. gdE7; fwE = Inverse[CartE];
   ddE = {1, 1, 1, 2, 3, 4, 5}; QQ = Array[Qv, 7];
   levE = Global`pkgGet[lr7Dir <> "/a1/data/e7-levi.m"];
   RR = Expand[levE["R"] /. gradeTag -> 1];
   baseSyms = {aS[1], aS[2], bS[3], bS[2], bS[1], gS};
   eqIdx = {1, 2, 4, 5, 6, 7};
   RW = Expand[RR /. W3 -> 1/Ww];
   orbsE = "orbits" /. Global`pkgGet[projDir <> "/scripts/data/e7/e7-orbits.m"];
   sigE = Table[Expand[Total[(Times @@ (QQ^(fwE[[i]] - #))) & /@ orbsE[[i]]]], {i, 7}];];
