(* ::Package:: *)

(* hg-lib.wl -- shared definitions of the higher-genus checks (work/hg, packaged as scripts/hg).
   Loaded by every hg-*.wls with Get[<its own folder> <> "/hg-lib.wl"].

   Conventions (main_E_backup.tex Sections 16-18 and TypeDCRC Section 6):
     hbar = 2 nu/z,  q = Exp[I Pi hbar],  rho = -hbar/2;
     S[y] = Sum_{j>=1} B_{2j} y^(1-2j)/(2j(2j-1)), the Stirling tail of log Gamma(y)  (odd in y);
     tailG[x, y] = Sum_{k>=1} (-1)^(k+1) B_{k+1}(y)/(k(k+1)) x^(-k), the tail of log Gamma(x + y) at large x;
     logDelta[f1, f2] = Sum_{k>=1} (B_{k+1}(f1) + B_{k+1}(f2))/(k(k+1)) (z/nu)^k, Tseng's series of eq:Deltafinal at
       lambda = nu (without the prefactor lambda^(1-f1-f2));
     logDG[{w1, ...}] = -Sum_a S[w_a/z], Givental's normalisation at a fixed point with tangent weights w_a
       (TypeDCRC def:stirling_tail, D_(w1,...) = Exp[logDG]).
   Every tail is a polynomial in z with coefficients in Q(nu) once the truncation orders are matched:
   S to j <= N gives z^(2N-1), tailG and logDelta to k <= K = 2N-1 give z^(2N-1).  Comparisons are exact
   (Together, numerator zero), never numerical, except where a check is marked as a numerical diagnostic.
   Pitfall: under tc-launch.wls the globals args, limit, target, rest, src, tmp, res hold the launcher's values
   (target is the script path, a String): never use these names for definitions in an hg script.              *)

$HistoryLength = 0; T0 = AbsoluteTime[];
nPass = 0; nFail = 0; nCtrl = 0; nCtrlDet = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
(* a control: c is True when the deliberately wrong input WAS detected (the check that must fail did fail) *)
ctrl[l_, c_] := Module[{det = TrueQ[c]}, nCtrl++; If[det, nCtrlDet++; nPass++, nFail++];
   Print[If[det, "PASS  CONTROL: ", "FAIL  CONTROL: "], l]; det];
section[s_] := (Print[""]; Print["=== ", s, "   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"]);
$msgLog = {};
Internal`AddHandler["Message", Function[m, If[TrueQ[Last[m]], AppendTo[$msgLog, ToString[Extract[m, {1, 1}, HoldForm], InputForm]]]]];
finish[name_] := (Print[""]; Print["=== SUMMARY   [t = ", Round[AbsoluteTime[] - T0, 0.1], " s]"];
   Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlDet, " of ", nCtrl, " detected;  run time ",
     Round[AbsoluteTime[] - T0, 0.1], " s"];
   Print["  messages: ", Length[$msgLog], " ", $msgLog];
   If[nFail > 0, Print["SOME CHECKS FAILED"]; Exit[1], Print["ALL CHECKS PASSED"]]);

(* ---- location: the project root is the folder that holds scripts/data/e6/e6-group-data.m ---- *)
hgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
hgDir = StringReplace[StringTrim[DirectoryName[hgScript], RegularExpression["[/\\\\]+$"]], "\\" -> "/"];
hgUp[d_] := StringReplace[StringTrim[ParentDirectory[d], RegularExpression["[/\\\\]+$"]], "\\" -> "/"];
hgRoot = Module[{x = hgDir, n = 0},
   While[n < 8 && ! FileExistsQ[x <> "/scripts/data/e6/e6-group-data.m"], x = hgUp[x]; n++];
   If[FileExistsQ[x <> "/scripts/data/e6/e6-group-data.m"], x, $Failed]];
If[hgRoot === $Failed, Print["FAIL  project root not found above ", hgDir]; Exit[2]];
(* outputs: scripts/out/hg when packaged as scripts/hg, otherwise the out/ folder beside this scripts/ folder *)
hgOut = If[FileNameTake[hgDir] === "hg" && FileNameTake[hgUp[hgDir]] === "scripts", hgRoot <> "/scripts/out/hg", hgUp[hgDir] <> "/out"];
If[! DirectoryQ[hgOut], Quiet[CreateDirectory[hgOut, CreateIntermediateDirectories -> True]]];
hgPath[rel_] := hgRoot <> "/scripts/" <> rel;      (* rel: "data/e6/e6-group-data.m", "e7-iritani/data/..." *)
(* the package's own small data files: scripts/hg/data/<name> when packaged, work/hg/data/<name> in the development layout *)
hgDataFile[name_] := Module[{c = {hgDir <> "/data/" <> name, hgUp[hgDir] <> "/data/" <> name}, f},
   f = SelectFirst[c, FileExistsQ]; If[MissingQ[f], Print["FAIL  data file not found: ", name, " in ", c]; Exit[2]]; f];
hgGet[rel_] := Module[{f = hgPath[rel]}, If[! FileExistsQ[f], Print["FAIL  input not found: ", f]; Exit[2]]; Get[f]];
hgSha[rel_] := IntegerString[FileHash[hgPath[rel], "SHA256"], 16, 64];
Print["[hg] root ", hgRoot, "   out ", hgOut];

(* ---- the series ---- *)
hb = 2 nu/z;
Sfun[y_, N_] := Sum[BernoulliB[2 j]/(2 j (2 j - 1)) y^(1 - 2 j), {j, 1, N}];
tailG[x_, y_, K_] := Sum[(-1)^(k + 1) BernoulliB[k + 1, y]/(k (k + 1)) x^(-k), {k, 1, K}];
logDelta[f1_, f2_, K_] := Sum[(BernoulliB[k + 1, f1] + BernoulliB[k + 1, f2])/(k (k + 1)) (z/nu)^k, {k, 1, K}];
(* the same from eq:qrr, eq:sk directly: s_k = (k-1)!/lambda^k, term s_k B_{k+1}(age) z^k/(k+1)!, lambda = nu *)
logDeltaSk[f1_, f2_, K_] := Sum[((k - 1)!/nu^k) (BernoulliB[k + 1, f1] + BernoulliB[k + 1, f2]) z^k/(k + 1)!, {k, 1, K}];
logDG[ws_List, N_] := -Sum[Sfun[w/z, N], {w, ws}];
isZero[e_] := (Numerator[Together[e]] === 0);
(* the order in z of the first nonzero coefficient of a polynomial expression in z (Infinity if zero) *)
lowOrder[e_] := Module[{t = Together[e], num, cl}, If[Numerator[t] === 0, Infinity,
    num = Numerator[t]; cl = CoefficientList[num, z]; LengthWhile[cl, # === 0 &]]];

(* Laurent polynomials in q: test and exponents *)
laurentQ[e_, v_] := Module[{t = Together[e], d}, d = Denominator[t];
   PolynomialQ[Numerator[t], v] && (d === 1 || (PolynomialQ[d, v] && Exponent[d, v] == Exponent[d, v, Min] && NumericQ[Simplify[d/v^Exponent[d, v]]]))];
expRange[e_, v_] := Module[{t = Together[e], num, den},   (* {min, max} exponent of v in a Laurent polynomial *)
   num = Numerator[t]; den = Denominator[t];
   {Exponent[num, v, Min] - Exponent[den, v], Exponent[num, v] - Exponent[den, v]}];
lowCoef[e_, v_] := Module[{t = Together[e], num, den, m},   (* coefficient of the lowest power of v *)
   num = Numerator[t]; den = Denominator[t]; m = Exponent[num, v, Min];
   Coefficient[num, v, m]/(den/v^Exponent[den, v])];
