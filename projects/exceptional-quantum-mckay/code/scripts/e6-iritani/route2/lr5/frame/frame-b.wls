(* ---- TypeECRC scripts package, folder e6-iritani (Section 16 of main_E_backup.tex: the Iritani form of the CRC for E6).
   This block was inserted by the packer (pack-e6i.pl); the script below it is the original one with the path replacements listed in
   e6-iritani/PACKAGE.txt.  The package is located from this script's own path (the first element of $ScriptCommandLine, under
   "wolframscript -file" and under tc-launch.wls alike); the script lies pkgDepth folders below scripts/e6-iritani:
     pkgIRoot = scripts/e6-iritani,  pkgRoot = scripts,  pkgProj = the folder that contains scripts/
     pkgData  = scripts/data              the shared data of the package (data/e6/e6-group-data.m)
     pkgSP    = scripts/e6-iritani/data   the inputs, in the folder layout of the original runs: every path that pointed into the scratch
                                           folder of the original runs now starts with pkgSP
     pkgCode  = scripts/e6-iritani        the code (the scripts and the libraries they load), in the same layout
     pkgOut   = scripts/out/e6-iritani    everything this script writes
   Writes (Put, PutAppend, Export, DumpSave, CreateDirectory) go through pkgPut, pkgPutAppend, ...: a target under pkgSP (or pkgData) is
   moved to the same relative path under pkgOut (pkgData: under pkgOut/scripts-data), so the shipped inputs are never overwritten; each
   redirection is printed as a line "[pkg] write -> ...".  Reads (Get, Import) go through pkgGet, pkgImport: a file that THIS run has
   written is read back from pkgOut; pkgGet loads a Wolfram library (.wl, .wls) under pkgSP from its packaged copy under pkgCode when
   there is one (the copy with the same path replacements); everything else is read where it is (Import, FileHash and the like always
   read the shipped, unmodified files).  pkgArgPath[s] reads a file argument relative to pkgSP unless it is an absolute path.  ---- *)
Global`pkgDepth = 3;
Global`pkgScript = StringReplace[ExpandFileName[First[$ScriptCommandLine]], "\\" -> "/"];
Global`pkgIRoot = StringReplace[Nest[ParentDirectory, StringReplace[DirectoryName[Global`pkgScript], RegularExpression["[/\\\\]+$"] -> ""], Global`pkgDepth], "\\" -> "/"];
Global`pkgRoot = StringReplace[ParentDirectory[Global`pkgIRoot], "\\" -> "/"];
Global`pkgProj = StringReplace[ParentDirectory[Global`pkgRoot], "\\" -> "/"];
Global`pkgData = Global`pkgRoot <> "/data";
Global`pkgSP = Global`pkgIRoot <> "/data";
Global`pkgCode = Global`pkgIRoot;
Global`pkgOut = Global`pkgRoot <> "/out/e6-iritani";
If[! DirectoryQ[Global`pkgSP] || ! FileExistsQ[Global`pkgData <> "/e6/e6-group-data.m"],
  Print["FAIL  package data not found (", Global`pkgSP, ", ", Global`pkgData, "/e6/e6-group-data.m)"]; Exit[2]];
If[! DirectoryQ[Global`pkgOut], Quiet[CreateDirectory[Global`pkgOut, CreateIntermediateDirectories -> True]]];
Global`pkgWritten = {};
Global`pkgW[f_String] := Module[{g = StringReplace[f, "\\" -> "/"]}, Which[
    StringStartsQ[g, Global`pkgSP <> "/"], Global`pkgOut <> StringDrop[g, StringLength[Global`pkgSP]],
    StringStartsQ[g, Global`pkgData <> "/"], Global`pkgOut <> "/scripts-data" <> StringDrop[g, StringLength[Global`pkgData]],
    True, f]];
Global`pkgW[f_] := f;
Global`pkgPrep[f_String] := Module[{g = Global`pkgW[f]},
   If[g =!= f, Quiet[CreateDirectory[DirectoryName[g], CreateIntermediateDirectories -> True]]; Print["[pkg] write -> ", g]];
   Global`pkgWritten = Union[Global`pkgWritten, {g}]; g];
Global`pkgPrep[f_] := f;
Global`pkgPut[x___, f_String] := Put[x, Global`pkgPrep[f]];
Global`pkgPut[x___] := Put[x];
Global`pkgPutAppend[x___, f_String] := PutAppend[x, Global`pkgPrep[f]];
Global`pkgPutAppend[x___] := PutAppend[x];
Global`pkgExport[f_String, x___] := Export[Global`pkgPrep[f], x];
Global`pkgExport[x___] := Export[x];
Global`pkgDumpSave[f_String, x___] := DumpSave[Global`pkgPrep[f], x];
Global`pkgDumpSave[x___] := DumpSave[x];
Global`pkgCreateDirectory[f_String, ___] := With[{g = Global`pkgW[f]}, If[DirectoryQ[g], g, CreateDirectory[g, CreateIntermediateDirectories -> True]]];
Global`pkgCreateDirectory[x___] := CreateDirectory[x];
Global`pkgWrittenQ[f_String] := MemberQ[Global`pkgWritten, Global`pkgW[f]];
Global`pkgWrittenQ[_] := False;
Global`pkgCodeOf[f_String] := Module[{g = StringReplace[f, "\\" -> "/"], c},
   If[StringStartsQ[g, Global`pkgSP <> "/"] && StringEndsQ[g, {".wl", ".wls"}],
    c = Global`pkgCode <> StringDrop[g, StringLength[Global`pkgSP]]; If[FileExistsQ[c], c, f], f]];
Global`pkgGet[f_String, o___] := Get[If[Global`pkgWrittenQ[f], Global`pkgW[f], Global`pkgCodeOf[f]], o];
Global`pkgGet[x___] := Get[x];
Global`pkgImport[f_String, o___] := Import[If[Global`pkgWrittenQ[f], Global`pkgW[f], f], o];
Global`pkgImport[x___] := Import[x];
Global`pkgArgPath[s_String] := With[{u = StringTrim[s]}, If[StringStartsQ[u, "/"] || StringMatchQ[u, RegularExpression["^[A-Za-z]:[/\\\\].*"]], u, Global`pkgSP <> "/" <> u]];
Print["[pkg] e6-iritani package: script ", Global`pkgScript, "; inputs ", Global`pkgSP, "; outputs ", Global`pkgOut];
(* ---- end of the package block; the original script follows ---- *)
(* frame-b.wls (agent frame, item 5, 29 Sep 2026): the Re h = -3/10 example, with REAL thimbles.
   T[1](t; h4), h4 = -3/10 + i/5, t = 8 and 10, computed by frame-thim.wls (agent classes' recipe; data/fthim-1-t<t>-h4.m).
   Shows: (a) the remainder of the leading prediction at h4 is a C-level quantity (relative to kappaC^h), far above the p5 (and p6) columns, so a bound
   on T_b - sum_c M_bc J_c along one ray cannot identify these columns at Re h = -3/10 (CONTROL: identification must fail there);
   (b) the columns with positive margin 1 - |Re h| (ell_c - 38) remain identifiable (their rho decreases from t = 8 to 10);
   (c) the column-by-column form is not sufficient either: M' = M with the p5 entry of row T[1] changed (1 -> 1 + q^4) satisfies the same
   column-by-column bound at h4 (the change is absorbed into the omega column's eps), and fits the thimble exactly as well as M;
   the same change is detected at h1 (cluster data, t = 20).  Tolerances fixed before the first run.  PASS/FAIL, exit 1 on failure. *)
$HistoryLength = 0; T0 = AbsoluteTime[]; tm[] := "   [" <> ToString[Round[AbsoluteTime[] - T0, 0.1]] <> " s]";
nPass = 0; nFail = 0; nCtrl = 0; nCtrlSeen = 0;
chk[l_, c_] := Module[{ok = TrueQ[c]}, If[ok, nPass++, nFail++]; Print[If[ok, "PASS  ", "FAIL  "], l]; ok];
ctrl[l_, detected_] := Module[{ok = TrueQ[detected]}, nCtrl++; If[ok, nCtrlSeen++; nPass++, nFail++]; Print[If[ok, "PASS  CONTROL detected: ", "FAIL  CONTROL NOT detected: "], l]; ok];
section[s_] := (Print[""]; Print["=== ", s, tm[]]);
ts[x_] := ToString[x, InputForm];
e2[x_] := Module[{v = N[Abs[x]]}, Which[! NumericQ[v], "n/a", v == 0, "0", True, Module[{ex = Floor[Log10[v]]}, ToString[NumberForm[v/10.^ex, {3, 2}]] <> "e" <> ToString[ex]]]];
f3[x_] := ToString[NumberForm[N[x], {5, 3}]];
scr = Global`pkgSP;
myDir = scr <> "/route2/lr5/frame";
Print["frame-b.wls  ", DateString[]];
prec = 40;
va = Global`pkgGet[scr <> "/route2/lr/verify/data/v-assemble.m"]; ML = va["Mthimble"]; Rsym = va["R"];
fx = Global`pkgGet[scr <> "/e6i/data/e6lg-fix.m"]; {lamP, lamC} = {"lamP", "lamC"} /. fx;
gd = Global`pkgGet[Global`pkgData <> "/e6/e6-group-data.m"]; marks = "marks" /. gd;
colNames = {"E1^E2", "p1", "E4^E5", "p5", "p6", "1_C", "omega"};
dd = {1, 1, 1, 2, 3, 4}; aXi = -2 Pi I marks/24;
G1 = Gamma[h] Gamma[-2 h]/Gamma[-h]; G2 = Gamma[2 h] Gamma[-3 h]/Gamma[-h]; Gcol = {G1, G2, G1, G2, G1};
coef[Mrow_, c_, hv_] := N[Which[c <= 5, (Mrow[[c]] /. q -> Exp[I Pi hv]) (Gcol[[c]] /. h -> hv)/(2/hv), c == 6, (Mrow[[6]] /. {q -> Exp[I Pi hv], h -> hv})/(2/hv), True, Mrow[[7]] /. q -> Exp[I Pi hv]], prec];
Jf[c_, hv_, tv_] := Module[{x = aXi + tv dd, zv = 2/hv}, N[Which[c <= 5, zv Exp[(hv/2) lamP[[c]] . x], c == 6, zv Exp[(hv/2) lamC . x], True, -x[[3]] Exp[(hv/2) lamC . x]], prec]];
kC[hv_, tv_] := N[Exp[(hv/2) lamC . (aXi + tv dd)], prec];
levels = {39, 41, 40, 46, 42, 38, 38};
h4 = -3/10 + I/5; h1 = -1/50 - I;
row1 = ML[[1]]; row1mod = ReplacePart[row1, 4 -> 1 + q^4];   (* the modified p5 entry of T[1] *)

section["a/b. T[1] at h4 = -3/10 + i/5: remainder versus the column magnitudes"];
dat = Association[Table[tv -> Global`pkgGet[myDir <> "/data/fthim-1-t" <> ToString[tv] <> "-h4.m"], {tv, {8, 10}}]];
chk["the two thimbles are T[1] at h4, t = 8 and 10, with the canonical sign +1", And @@ Table[dat[tv]["label"] === "1" && dat[tv]["h"] === h4 && dat[tv]["sign"] === 1, {tv, {8, 10}}]];
cf = Table[coef[row1, c, h4], {c, 7}];
res = Association[Table[Module[{Jv = Table[Jf[c, h4, tv], {c, 7}], T = dat[tv]["T"], rem},
     rem = T - cf . Jv;
     tv -> <|"T" -> T, "rem" -> rem, "cols" -> Abs[cf Jv]/Abs[kC[h4, tv]], "remRel" -> Abs[rem]/Abs[kC[h4, tv]], "rho" -> Abs[rem]/Abs[cf Jv],
       "quadErr" -> dat[tv]["errEst"]/Abs[T], "dev" -> Abs[rem]/Max[Abs[cf Jv]]|>], {tv, {8, 10}}]];
Do[Print["  t = ", tv, ": |T| / |kappaC^h| = ", e2[Abs[res[tv]["T"]]/Abs[kC[h4, tv]]], ";  |M_1c J_c| / |kappaC^h| for ", colNames, ": ", e2 /@ res[tv]["cols"]];
   Print["     remainder |T - sum M J| / |kappaC^h| = ", e2[res[tv]["remRel"]], " (t e^{-t} = ", e2[tv Exp[-tv]], ");  dev (relative to the largest term) = ", e2[res[tv]["dev"]],
    ";  quadrature error estimate / |T| = ", e2[res[tv]["quadErr"]]];
   Print["     rho_c = |rem| / |M_1c J_c|: ", Table[colNames[[c]] <> " " <> e2[res[tv]["rho"][[c]]], {c, 7}]], {tv, {8, 10}}];
Print["  margins 1 - |Re h4| (ell_c - 38): ", Table[colNames[[c]] <> " " <> f3[1 - 3/10 (levels[[c]] - 38)], {c, 7}]];
Print["  rho_c(10)/rho_c(8): ", Table[colNames[[c]] <> " " <> e2[res[10]["rho"][[c]]/res[8]["rho"][[c]]], {c, 7}],
  ";  predicted (10/8) e^{-2 (1 - |Re h| (ell_c - 38))}: ", Table[colNames[[c]] <> " " <> e2[(10/8) Exp[-2 (1 - 3/10 (levels[[c]] - 38))]], {c, 7}]];
chk["the leading prediction holds at h4 in the sense of a single remainder: dev < 1e-2 at t = 8 and 10 (the remainder is a small C-level quantity)", res[8]["dev"] < 10^-2 && res[10]["dev"] < 10^-2];
chk["the remainder is resolved by the quadrature: quadrature error estimate < 1e-3 |rem| at t = 8 and 10", And @@ Table[res[tv]["quadErr"] Abs[res[tv]["T"]] < 10^-3 Abs[res[tv]["rem"]], {tv, {8, 10}}]];
chk["columns with margin >= 0.4 (E1^E2, E4^E5, 1_C, omega) stay identifiable: rho < 1 and rho(10) < rho(8)",
  And @@ Table[res[10]["rho"][[c]] < 1 && res[10]["rho"][[c]] < res[8]["rho"][[c]], {c, {1, 3, 6, 7}}]];
ctrl["p5 column at Re h = -3/10 (margin -1.4): the identification FAILS -- the remainder exceeds the p5 column (rho > 1) at t = 8 and 10, and rho grows",
  res[8]["rho"][[4]] > 1 && res[10]["rho"][[4]] > 1 && res[10]["rho"][[4]] > res[8]["rho"][[4]]];

section["c. the column-by-column form is not sufficient: M' = M with the p5 entry of T[1] changed 1 -> 1 + q^4"];
Do[Module[{Jv = Table[Jf[c, h4, tv], {c, 7}], cfm = Table[coef[row1mod, c, h4], {c, 7}], T = dat[tv]["T"], r0, r1, epsAbs},
   r0 = Abs[T - cf . Jv]; r1 = Abs[T - cfm . Jv];
   (* the change D J_p5 absorbed into the omega column: eps'_omega - eps_omega = D J_p5 / (M_1,omega J_omega) *)
   epsAbs = Abs[(cfm[[4]] - cf[[4]]) Jv[[4]]]/Abs[cf[[7]] Jv[[7]]];
   Print["  h4, t = ", tv, ": |T - P| = ", e2[r0], ", |T - P'| = ", e2[r1], ", relative difference ", e2[Abs[r1 - r0]/r0], ";  |D J_p5| / |M_1,omega J_omega| = ", e2[epsAbs],
    " versus the bound scale t e^{-t} = ", e2[tv Exp[-tv]]];
   ctrl["h4, t = " <> ToString[tv] <> ": M' is indistinguishable from M (| |T-P'| - |T-P| | < 1e-3 |T-P|), and the change fits inside a column-by-column bound on the omega column (< 1e-3 t e^{-t})",
    Abs[r1 - r0] < 10^-3 r0 && epsAbs < 10^-3 tv Exp[-tv]]], {tv, {8, 10}}];
(* the same change at h1 with the cluster data: detected *)
Module[{rp = Global`pkgGet[scr <> "/route2/prod/main-results/data/e6-ray-periods.m"], perRay, Rnum, T20, Jv, cf1, cfm1, r0, r1},
 perRay = "perRay" /. rp; Rnum = N[Rsym /. q -> Exp[I Pi h1], 60];
 T20 = LinearSolve[Rnum, Table[SelectFirst["samples" /. perRay[[k + 1]], #["t"] == 20 &]["period"], {k, 0, 6}]][[1]];
 Jv = Table[Jf[c, h1, 20], {c, 7}]; cf1 = Table[coef[row1, c, h1], {c, 7}]; cfm1 = Table[coef[row1mod, c, h1], {c, 7}];
 r0 = Abs[T20 - cf1 . Jv]; r1 = Abs[T20 - cfm1 . Jv];
 Print["  h1 (cluster), t = 20: |T - P| = ", e2[r0], ", |T - P'| = ", e2[r1], ", ratio ", e2[r1/r0]];
 chk["h1, t = 20: the same change of the p5 entry is detected: |T - P'| > 10 |T - P|", r1 > 10 r0]];

Global`pkgPut[<|"h4" -> h4, "res" -> res|>, myDir <> "/data/frame-b.m"];
section["SUMMARY"];
Print["  checks: ", nPass, " passed, ", nFail, " failed;  controls: ", nCtrlSeen, " of ", nCtrl, " detected;  run time ", Round[AbsoluteTime[] - T0, 0.1], " s"];
If[nFail == 0 && nCtrlSeen == nCtrl, Print["ALL CHECKS PASSED"]; Exit[0], Print["SOME CHECKS FAILED"]; Exit[1]];
