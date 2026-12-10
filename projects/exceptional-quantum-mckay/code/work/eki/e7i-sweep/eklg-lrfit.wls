(* [work] location block inserted by the archive builder (4 Oct 2026; see work/README.md): Global`TCWork = the nearest folder above this file that holds TCWORK-ROOT.txt (the work/ folder), Global`TCProj = its parent (the project folder), found from $InputFileName (file read by Get) or else from the first element of $ScriptCommandLine (wolframscript -file, tc-launch.wls); the laptop paths of the original are written as Global`TCWork <> "..." and Global`TCProj <> "..." (work/REWRITES.tsv).  NON-FATAL variant (fix pass, 4 Oct 2026), used because this file locates its own folder: outside a work/ tree both are set to the non-existent folder /TCWORK-ROOT-NOT-FOUND (a NOTE goes to stderr) and the file continues, as the original did on a machine without the laptop paths. *)
Module[{tcC, tcF, tcR = "", tcD, tcP, tcN}, tcC = Select[{If[StringQ[$InputFileName], $InputFileName, ""], If[ListQ[$ScriptCommandLine] && Length[$ScriptCommandLine] > 0 && StringQ[First[$ScriptCommandLine]], First[$ScriptCommandLine], ""]}, # =!= "" &]; Do[tcD = DirectoryName[ExpandFileName[tcF]]; tcN = 0; While[tcR === "" && StringQ[tcD] && tcD =!= "" && tcN++ < 200, If[FileExistsQ[FileNameJoin[{tcD, "TCWORK-ROOT.txt"}]], tcR = tcD, tcP = ParentDirectory[tcD]; tcD = If[tcP === tcD, "", tcP]]]; If[tcR =!= "", Break[]], {tcF, tcC}]; Which[tcR =!= "", Global`TCWork = StringReplace[StringReplace[tcR, "\\" -> "/"], RegularExpression["/+$"] -> ""]; Global`TCProj = StringReplace[ParentDirectory[Global`TCWork], "\\" -> "/"], StringQ[Global`TCWork] && FileExistsQ[FileNameJoin[{Global`TCWork, "TCWORK-ROOT.txt"}]], Null, True, Global`TCWork = "/TCWORK-ROOT-NOT-FOUND/work"; Global`TCProj = "/TCWORK-ROOT-NOT-FOUND"; WriteString["stderr", "NOTE  [work] no TCWORK-ROOT.txt in any folder above " <> ToString[tcC] <> ": this file locates its own folder and runs outside the archived work/ tree; its former laptop paths (Global`TCWork, Global`TCProj) point to the non-existent folder /TCWORK-ROOT-NOT-FOUND\n"]]];
(* eklg-lrfit.wls : Part A, step A3 (second half) for E6 and E7 -- the fit of the continued ray periods against the large-radius monomials.
   The generalisation of e6lg-lrfit.wls (same method, same checks and controls).
   Arguments: T [tag] [Tmin] [rays] [mMax]
     T      6 or 7
     tag    the label of the continuation files (E6 data/e6lg-lr-k<k><tag>.m, E7 data/e7lg-lr-r<i><tag>.m), default ""
     Tmin   the samples with t >= Tmin are fitted (default two thirds of T)
     rays   E6: the rays k (default 0..6); E7: the ray indices i (default 1..8)
     mMax   the order of the instanton corrections in the extended fit (default 2)
   For each ray the samples Pi(t) along X = xi + t d are fitted by e^{E_p t} (the np isolated fixed points), e^{E_C t} and t e^{E_C t} (the fixed
   curve C: the 1_C and omega_C components), E_p = (h/2) <lambda_p, d>, E_C = (h/2) <lambda_C, d>, lambda_C = 2 omega_c (fixed-point data of
   e<T>lg-fix.m, root coordinates . Dynkin labels): the coefficients are the row of A^{-1} in the basis of the large-radius monomials; the
   instanton corrections are the same functions times e^{-m t}, m = 1..mMax (their coefficients discarded).  Controls: dropping any one
   function, or shifting one exponent by h/2, raises the residual by a large factor. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++];
   Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
sf[x_] := ToString[N[x, 5], InputForm];
spDir = Module[{d = DirectoryName[First[$ScriptCommandLine]]}, If[d === "", Directory[], If[StringEndsQ[d, "/"] || StringEndsQ[d, "\\"], StringDrop[d, -1], d]]];
dataDir = spDir <> "/data";
pkgD = (Global`TCProj <> "/scripts/data");
spRoot = (Global`TCWork);
findData[name_, alts_List] := Module[{c = Select[Prepend[(# <> "/" <> name) & /@ alts, dataDir <> "/" <> name], FileExistsQ]},
   If[c === {}, Print["FAIL  data file not found: ", name]; Exit[2], First[c]]];
args = Rest[$ScriptCommandLine];
argOr[i_, def_] := If[Length[args] >= i && StringTrim[args[[i]]] =!= "", ToExpression[args[[i]]], def];
TT = argOr[1, 7]; tag = If[Length[args] >= 2, StringTrim[args[[2]]], ""]; TminArg = argOr[3, None];
rays = argOr[4, If[TT == 6, Range[0, 6], Range[8]]]; mMax = argOr[5, 2];
If[! (VectorQ[rays, IntegerQ] && IntegerQ[mMax] && mMax >= 0), Print["FAIL  malformed arguments: rays = ", rays, ", mMax = ", mMax]; Exit[2]];
Print["eklg-lrfit.wls   ", DateString[], "   type E", TT, ", tag \"", tag, "\", rays ", rays, ", mMax = ", mMax];
data = Get[findData["e" <> ToString[TT] <> "-group-data.m", {pkgD <> "/e" <> ToString[TT]}]]; {Cart} = {"Cart"} /. data;
fx = Get[findData["e" <> ToString[TT] <> "lg-fix.m", {spRoot <> "/e6i/data", spRoot <> "/eki/data"}]];
{pts, lamP, lamC} = {"pts", "lamP", "lamC"} /. fx; cN = If[TT == 6, 3, "cN" /. fx];
fw = Inverse[Cart]; ptNames = First /@ pts; np = Length[pts]; nF = np + 2;
Print["  fixed points: ", ptNames, ";  lambda_p (root coordinates): ", lamP, ";  lambda_C: ", lamC];
chk["lambda_C = 2 omega_c in root coordinates (c = the trivalent node " <> ToString[cN] <> ")", lamC == 2 fw[[cN]]];
fileOf[k_] := dataDir <> If[TT == 6, "/e6lg-lr-k", "/e7lg-lr-r"] <> ToString[k] <> tag <> ".m";
lrs = Table[Get[fileOf[k]], {k, rays}];
{dd, hV, Tm} = {"dd", "h", "T"} /. lrs[[1]];
chk["all the continuation files have the same direction, h and T", And @@ Table[({"dd", "h", "T"} /. l) == {dd, hV, Tm}, {l, lrs}]];
chk["no continuation reported a failure", And @@ Table[("failure" /. l) === None, {l, lrs}]];
Tmin = If[TminArg === None, 2 Tm/3, TminArg];
Print["  direction dd = ", dd, ", h = ", N[hV, 6], ", T = ", N[Tm], ", fitting the samples with t >= ", N[Tmin]];
Ep = (hV/2) (# . dd) & /@ lamP; EC = (hV/2) (lamC . dd);
Print["  exponents E_p = (h/2) <lambda_p, d>: ", Table[{ptNames[[j]], N[Ep[[j]], 8]}, {j, np}], ";  E_C = ", N[EC, 8], ";  E_p - E_C = h times ", Table[(Ep[[j]] - EC)/hV, {j, np}]];
chk["the " <> ToString[np + 1] <> " exponents are distinct and E_C has the largest real part (the C-monomial dominates for Re h < 0)", Length[Union[Append[Ep, EC]]] == np + 1 && Re[EC] > Max[Re[Ep]]];
basisFns[m_] := Join[Table[With[{e = Ep[[j]] - m}, Function[t, Exp[e t]]], {j, np}], {With[{e = EC - m}, Function[t, Exp[e t]]], With[{e = EC - m}, Function[t, t Exp[e t]]]}];
fitRay[samples_, fns_] := Module[{ts = #["t"] & /@ samples, ys = #["period"] & /@ samples, sc, Phi, c, resid},
   sc = Exp[-Re[EC] ts];
   Phi = Table[sc[[i]] (f[ts[[i]]]), {i, Length[ts]}, {f, fns}]; c = LeastSquares[Phi, sc ys];
   resid = Norm[Phi . c - sc ys]/Norm[sc ys]; {c, resid}];
colNames = Join[ptNames, {"C 1", "C omega"}];
results = {};
Do[Module[{l = lrs[[i]], k = rays[[i]], samples, fns0, fnsX, c0, r0, cX, rX, ctrlDrop, ctrlShift},
   samples = Select["samples" /. l, #["t"] >= Tmin - 10^-9 &];
   Print[""]; Print["  ray ", k, If[TT == 7, " " <> ToString["ray" /. l], ""], ": ", Length[samples], " samples with t in [", N[First[samples]["t"]], ", ", N[Last[samples]["t"]], "]"];
   fns0 = basisFns[0]; {c0, r0} = fitRay[samples, fns0];
   fnsX = Join @@ Table[basisFns[m], {m, 0, mMax}]; {cX, rX} = fitRay[samples, fnsX];
   Print["    plain fit (", nF, " functions): relative residual ", sf[r0], ";  extended fit (", Length[fnsX], " functions, instantons to order ", mMax, "): residual ", sf[rX]];
   Print["    row of A^{-1} (plain):    ", Table[{colNames[[j]], N[c0[[j]], 10]}, {j, nF}]];
   Print["    row of A^{-1} (extended): ", Table[{colNames[[j]], N[cX[[j]], 10]}, {j, nF}]];
   Print["    |plain - extended| per entry: ", sf /@ Abs[c0 - Take[cX, nF]]];
   ctrlDrop = Table[fitRay[samples, Delete[fns0, j]][[2]], {j, nF}];
   ctrlShift = Table[fitRay[samples, ReplacePart[fns0, j -> With[{e = If[j <= np, Ep[[j]], EC] + hV/2}, Function[t, Exp[e t]]]]][[2]], {j, np + 1}];
   Print["    controls: residual with one function dropped ", sf /@ ctrlDrop, ";  with one exponent shifted by h/2 ", sf /@ ctrlShift];
   AppendTo[results, <|"k" -> k, "ray" -> ("ray" /. l), "nSamples" -> Length[samples], "residPlain" -> r0, "residExt" -> rX, "rowPlain" -> c0, "rowExt" -> Take[cX, nF], "ctrlDrop" -> ctrlDrop, "ctrlShift" -> ctrlShift|>]], {i, Length[rays]}];
Print[""];
chk["the extended fit has a residual below 1e-6 on every ray", And @@ (#["residExt"] < 10^-6 & /@ results)];
chk["the extended fit improves on the plain fit on every ray (the instanton corrections are seen)", And @@ (#["residExt"] < #["residPlain"]/10 & /@ results)];
ctrl["dropping any one of the " <> ToString[nF] <> " functions raises the plain residual by a factor > 100 on every ray", And @@ Table[Min[r["ctrlDrop"]] > 100 r["residPlain"], {r, results}]];
ctrl["shifting any one exponent by h/2 raises the plain residual by a factor > 100 on every ray", And @@ Table[Min[r["ctrlShift"]] > 100 r["residPlain"], {r, results}]];
Ainv = #["rowExt"] & /@ results;
If[Length[rays] == nF, Print["  A^{-1} (rows = rays ", rays, ", columns = ", colNames, "): |det| = ", sf[Abs[Det[Ainv]]], ", smallest/largest singular value ", sf[Min[SingularValueList[N[Ainv]]]/Max[SingularValueList[N[Ainv]]]]];
   chk["the fitted A^{-1} is invertible (smallest/largest singular value > 1e-8)", Min[SingularValueList[N[Ainv]]]/Max[SingularValueList[N[Ainv]]] > 10^-8]];
Put[{"type" -> TT, "tag" -> tag, "rays" -> rays, "dd" -> dd, "h" -> hV, "T" -> Tm, "Tmin" -> Tmin, "mMax" -> mMax, "ptNames" -> ptNames, "Ep" -> Ep, "EC" -> EC, "results" -> results, "Ainv" -> Ainv,
   "note" -> "rows of A^{-1} (rays) in the basis {e^{E_p t} (isolated points), e^{E_C t}, t e^{E_C t}} fitted to the continued periods; rowExt from the extended fit with instanton corrections to order mMax"},
  dataDir <> "/e" <> ToString[TT] <> "lg-lrfit" <> tag <> ".m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
